
-- TABLE 1: Airline
-- using the official names, thats why different format like "Airlines", "Air Lines", "Airways", etc

INSERT INTO Airline (Airline_ID, Airline_Name)
VALUES
(1, 'United Airlines'),
(2, 'Delta Air Lines'),
(3, 'Emirates'),
(4, 'British Airways'),
(5, 'Air India');

-- TABLE 2: Airport
INSERT INTO Airport (Airport_Code, City, Country)
VALUES
('EWR', 'Newark', 'USA'),
('JFK', 'New York', 'USA'),
('DXB', 'Dubai', 'UAE'),
('LHR', 'London', 'UK'),
('DEL', 'New Delhi', 'India');

-- TABLE 3: Aircraft

INSERT INTO Aircraft (Aircraft_ID, Model, Seating_Capacity, Manufacturer)
VALUES
(101, 'Boeing 737-700', 126, 'Boeing'),
(102, 'Airbus A320', 180, 'Airbus'),
(103, 'Boeing 787-9', 290, 'Boeing'),
(104, 'Airbus A350-900', 300, 'Airbus'),
(105, 'Boeing 777-300ER', 350, 'Boeing');


-- TABLE 4: Passenger
INSERT INTO Passenger (Passenger_ID, Passport_Number, Name, Date_of_Birth, Nationality, Phone, Email)
VALUES
(1001, 'P12345678', 'John Doe', '1988-05-12', 'American', '2015550101', 'john.doe@email.com'),
(1002, 'P23456789', 'Lohitha Kalepu', '2006-01-09', 'Indian', '+919876543210', 'lohithakalepu@email.com'),
(1003, 'P34567890', 'Olivia Dean', '2004-02-14', 'British', '+442079460123', 'olivia@email.com'),
(1004, 'P45678901', 'Muhammad Ali', '1999-11-30', 'Egyptian', '+971501234567', 'ali@email.com'),
(1005, 'P56789012', 'Mark Lee', '2005-04-19', 'Canadian', '+14165550105', 'mark.lee@email.com');


-- TABLE 5: Flight
INSERT INTO Flight (Flight_Number, Airline_ID, Aircraft_ID, Departure_Airport, Arrival_Airport, Departure_Time, Arrival_Time)
VALUES
('UA101', 1, 101, 'EWR', 'JFK', '2026-12-01 08:00:00', '2026-12-01 09:00:00'),
('DL202', 2, 102, 'JFK', 'EWR', '2026-12-02 10:00:00', '2026-12-02 11:00:00'),
('EK203', 3, 103, 'DXB', 'JFK', '2026-12-03 02:00:00', '2026-12-03 16:00:00'),
('BA204', 4, 104, 'LHR', 'EWR', '2026-12-04 09:00:00', '2026-12-04 17:00:00'),
('AI205', 5, 105, 'DEL', 'JFK', '2026-12-05 01:00:00', '2026-12-05 16:00:00');


-- TABLE 6: Staff
INSERT INTO Staff (Employee_ID, Airline_ID, Name, Position, Salary)
VALUES
(201, 1, 'Tony Stark', 'Pilot', 145000.00),
(202, 2, 'Mitchell Starc', 'Pilot', 152000.00),
(203, 3, 'Kyrie Irving', 'Pilot', 160000.00),
(204, 4, 'Lamar Jackson', 'Pilot', 148000.00),
(205, 5, 'Nick Jonas', 'Pilot', 135000.00),
(206, 1, 'Priyanka Chopra', 'Cabin Crew', 65000.00),
(207, 2, 'Travis Scott', 'Cabin Crew', 67000.00),
(208, 3, 'Fatima Ali', 'Cabin Crew', 72000.00),
(209, 4, 'Justin Bieber', 'Cabin Crew', 69000.00),
(210, 5, 'Alex Cosani', 'Cabin Crew', 62000.00);

-- TABLE 7: Flight_Staff
INSERT INTO Flight_Staff (Flight_Number, Employee_ID)
VALUES
('UA101', 201),
('UA101', 206),
('DL202', 202),
('DL202', 207),
('EK203', 203),
('EK203', 208),
('BA204', 204),
('BA204', 209),
('AI205', 205),
('AI205', 210);


-- TABLE 8: Ticket
INSERT INTO Ticket (Ticket_Number, Passenger_ID, Flight_Number, Booking_Date, Seat_Number, Class)
VALUES
(3001, 1001, 'UA101', '2026-11-05', '12A', 'Economy'),
(3002, 1002, 'AI205', '2026-11-06', '3A', 'Business'),
(3003, 1003, 'BA204', '2026-11-07', '15C', 'Economy'),
(3004, 1004, 'EK203', '2026-11-08', '2A', 'First'),
(3005, 1005, 'DL202', '2026-11-09', '18B', 'Economy');


-- TABLE 9: Payment
INSERT INTO Payment (Payment_ID, Ticket_Number, Payment_Date, Amount, Payment_Method)
VALUES
(4001, 3001, '2026-11-05', 250.00, 'Credit Card'),
(4002, 3002, '2026-11-06', 1850.00, 'Debit Card'),
(4003, 3003, '2026-11-07', 720.00, 'Credit Card'),
(4004, 3004, '2026-11-08', 4200.00, 'Wallet'),
(4005, 3005, '2026-11-09', 310.00, 'Debit Card');


-- TABLE 10: Ticket_Change
INSERT INTO Ticket_Change (Change_ID, Ticket_Number, Change_Date, Change_Type, Updated_Status)
VALUES
(5001, 3001, '2026-11-10', 'Rescheduling', 'Rescheduled'),
(5002, 3002, '2026-11-11', 'Cancellation', 'Cancelled'),
(5003, 3003, '2026-11-12', 'Rescheduling', 'Rescheduled'),
(5004, 3004, '2026-11-13', 'Cancellation', 'Cancelled'),
(5005, 3005, '2026-11-14', 'Rescheduling', 'Rescheduled');



