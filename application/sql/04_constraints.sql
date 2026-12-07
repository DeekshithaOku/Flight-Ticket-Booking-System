
--CONSTRAINT 1: STAFF-AIRLINE CONSISTENCY
CREATE OR REPLACE FUNCTION check_existing_assignments()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_TABLE_NAME = 'staff' THEN
        IF EXISTS (
            SELECT 1
            FROM Flight_Staff FS
            JOIN Flight F
              ON FS.Flight_Number = F.Flight_Number
            WHERE FS.Employee_ID = NEW.Employee_ID
              AND F.Airline_ID <> NEW.Airline_ID
        ) THEN
            RAISE EXCEPTION
            'Staff airline change conflicts with assigned flights';
        END IF;

    ELSIF TG_TABLE_NAME = 'flight' THEN
        IF EXISTS (
            SELECT 1
            FROM Flight_Staff FS
            JOIN Staff S
              ON FS.Employee_ID = S.Employee_ID
            WHERE FS.Flight_Number = NEW.Flight_Number
              AND S.Airline_ID <> NEW.Airline_ID
        ) THEN
            RAISE EXCEPTION
            'Flight airline change conflicts with assigned staff';
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION check_staff_airline()
RETURNS TRIGGER AS $$
DECLARE
    staff_airline INT;
    flight_airline INT;
BEGIN
    SELECT Airline_ID INTO staff_airline
    FROM Staff
    WHERE Employee_ID = NEW.Employee_ID;

    SELECT Airline_ID INTO flight_airline
    FROM Flight
    WHERE Flight_Number = NEW.Flight_Number;

    IF staff_airline <> flight_airline THEN
        RAISE EXCEPTION
        'Staff and Flight must belong to the same airline';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_staff_airline_update
BEFORE UPDATE OF Airline_ID ON Staff
FOR EACH ROW
EXECUTE FUNCTION check_existing_assignments();

CREATE TRIGGER trg_flight_airline_update
BEFORE UPDATE OF Airline_ID ON Flight
FOR EACH ROW
EXECUTE FUNCTION check_existing_assignments();

CREATE TRIGGER trg_check_staff_airline
BEFORE INSERT OR UPDATE ON Flight_Staff
FOR EACH ROW
EXECUTE FUNCTION check_staff_airline();


-- CONSTRAINT 2: AIRCRAFT SEATING CAPACITY

CREATE OR REPLACE FUNCTION check_ticket_capacity()
RETURNS TRIGGER AS $$
DECLARE
    max_capacity INT;
    booked_tickets INT;
BEGIN
    SELECT A.Seating_Capacity INTO max_capacity
    FROM Flight F
    JOIN Aircraft A
        ON F.Aircraft_ID = A.Aircraft_ID
    WHERE F.Flight_Number = NEW.Flight_Number;

    SELECT COUNT(*) INTO booked_tickets
    FROM Ticket
    WHERE Flight_Number = NEW.Flight_Number
      AND Ticket_Number <> NEW.Ticket_Number;

    IF booked_tickets >= max_capacity THEN
        RAISE EXCEPTION
            'Aircraft seating capacity exceeded';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION check_aircraft_capacity_change()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_TABLE_NAME = 'aircraft' THEN
        IF EXISTS (
            SELECT 1
            FROM Flight F
            JOIN Ticket T
                ON F.Flight_Number = T.Flight_Number
            WHERE F.Aircraft_ID = NEW.Aircraft_ID
            GROUP BY F.Flight_Number
            HAVING COUNT(*) > NEW.Seating_Capacity
        ) THEN
            RAISE EXCEPTION
                'Aircraft capacity is less than existing bookings';
        END IF;

    ELSIF TG_TABLE_NAME = 'flight' THEN
        IF (
            SELECT COUNT(*)
            FROM Ticket
            WHERE Flight_Number = NEW.Flight_Number
        ) > (
            SELECT Seating_Capacity
            FROM Aircraft
            WHERE Aircraft_ID = NEW.Aircraft_ID
        ) THEN
            RAISE EXCEPTION
                'New aircraft cannot accommodate existing bookings';
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_ticket_capacity
BEFORE INSERT OR UPDATE ON Ticket
FOR EACH ROW
EXECUTE FUNCTION check_ticket_capacity();

-- Protect aircraft capacity updates
CREATE TRIGGER trg_aircraft_capacity_update
BEFORE UPDATE OF Seating_Capacity ON Aircraft
FOR EACH ROW
EXECUTE FUNCTION check_aircraft_capacity_change();

-- Protect changes to a flight's aircraft
CREATE TRIGGER trg_flight_aircraft_update
BEFORE UPDATE OF Aircraft_ID ON Flight
FOR EACH ROW
EXECUTE FUNCTION check_aircraft_capacity_change();


-- CONSTRAINT 3: AIRCRAFT SCHEDULING CONFLICTS

CREATE OR REPLACE FUNCTION check_aircraft_schedule()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Flight F
        WHERE F.Aircraft_ID = NEW.Aircraft_ID
          AND F.Flight_Number <> NEW.Flight_Number
          AND F.Departure_Time < NEW.Arrival_Time
          AND NEW.Departure_Time < F.Arrival_Time
    ) THEN
        RAISE EXCEPTION
            'Aircraft is already assigned to an overlapping flight';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_aircraft_schedule
BEFORE INSERT OR UPDATE OF
    Aircraft_ID, Departure_Time, Arrival_Time
ON Flight
FOR EACH ROW
EXECUTE FUNCTION check_aircraft_schedule();


-- CONSTRAINT 4: MINIMUM STAFF PER FLIGHT

CREATE OR REPLACE FUNCTION check_minimum_flight_staff()
RETURNS TRIGGER AS $$
DECLARE
    target_flight VARCHAR(20);
BEGIN
    IF TG_TABLE_NAME = 'flight' THEN
        target_flight := NEW.Flight_Number;
    ELSE
        target_flight := OLD.Flight_Number;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM Flight
        WHERE Flight_Number = target_flight
    )
    AND NOT EXISTS (
        SELECT 1
        FROM Flight_Staff
        WHERE Flight_Number = target_flight
    ) THEN
        RAISE EXCEPTION
            'Every flight must have at least one assigned staff member';
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;


-- Check new or modified flights
CREATE CONSTRAINT TRIGGER trg_minimum_flight_staff
AFTER INSERT OR UPDATE ON Flight
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION check_minimum_flight_staff();


-- Check removed or reassigned staff
CREATE CONSTRAINT TRIGGER trg_minimum_staff_removal
AFTER DELETE OR UPDATE ON Flight_Staff
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION check_minimum_flight_staff();



