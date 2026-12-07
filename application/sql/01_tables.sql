
-- Table 1: Airline
CREATE TABLE Airline (
    Airline_ID INT PRIMARY KEY,
    Airline_Name VARCHAR(100) NOT NULL
);


-- Table 2: Airport
CREATE TABLE Airport (
    Airport_Code VARCHAR(10) PRIMARY KEY,
    City VARCHAR(100) NOT NULL,
    Country VARCHAR(100) NOT NULL
);

-- Table 3: Aircraft
CREATE TABLE Aircraft (
    Aircraft_ID INT PRIMARY KEY,
    Model VARCHAR(100) NOT NULL,
    Seating_Capacity INT NOT NULL
        CHECK (Seating_Capacity > 0),
    Manufacturer VARCHAR(100) NOT NULL
);

-- Table 4: Passenger
CREATE TABLE Passenger (
    Passenger_ID INT PRIMARY KEY,
    Passport_Number VARCHAR(30) UNIQUE,
    Name VARCHAR(100) NOT NULL,
    Date_of_Birth DATE NOT NULL,
    Nationality VARCHAR(100),
    Phone VARCHAR(20),
    Email VARCHAR(150)
);


-- Table 5: Flight
CREATE TABLE Flight (
    Flight_Number VARCHAR(20) PRIMARY KEY,
    Airline_ID INT NOT NULL,
    Aircraft_ID INT NOT NULL,
    Departure_Airport VARCHAR(10) NOT NULL,
    Arrival_Airport VARCHAR(10) NOT NULL,
    Departure_Time TIMESTAMP NOT NULL,
    Arrival_Time TIMESTAMP NOT NULL,

    FOREIGN KEY (Airline_ID)
        REFERENCES Airline(Airline_ID),

    FOREIGN KEY (Aircraft_ID)
        REFERENCES Aircraft(Aircraft_ID),

    FOREIGN KEY (Departure_Airport)
        REFERENCES Airport(Airport_Code),

    FOREIGN KEY (Arrival_Airport)
        REFERENCES Airport(Airport_Code),

    CHECK (Departure_Airport <> Arrival_Airport),
    CHECK (Arrival_Time > Departure_Time)
);


-- Table 6: Staff
CREATE TABLE Staff (
    Employee_ID INT PRIMARY KEY,
    Airline_ID INT NOT NULL,
    Name VARCHAR(100) NOT NULL,
    Position VARCHAR(50) NOT NULL,
    Salary DECIMAL(10,2) NOT NULL,

    FOREIGN KEY (Airline_ID)
        REFERENCES Airline(Airline_ID),

    CHECK (Salary >= 0)
);

-- Table 7: Flight_Staff
CREATE TABLE Flight_Staff (
    Flight_Number VARCHAR(20) NOT NULL,
    Employee_ID INT NOT NULL,

    PRIMARY KEY (Flight_Number, Employee_ID),

    FOREIGN KEY (Flight_Number)
        REFERENCES Flight(Flight_Number),

    FOREIGN KEY (Employee_ID)
        REFERENCES Staff(Employee_ID)
);


-- Table 8: Ticket
CREATE TABLE Ticket (
    Ticket_Number INT PRIMARY KEY,
    Passenger_ID INT NOT NULL,
    Flight_Number VARCHAR(20) NOT NULL,
    Booking_Date DATE NOT NULL,
    Seat_Number VARCHAR(10) NOT NULL,
    Class VARCHAR(20) NOT NULL,

    FOREIGN KEY (Passenger_ID)
        REFERENCES Passenger(Passenger_ID),

    FOREIGN KEY (Flight_Number)
        REFERENCES Flight(Flight_Number),

    UNIQUE (Flight_Number, Seat_Number),

    CHECK (Class IN ('Economy', 'Business', 'First'))
);

-- Table 9: Payment
CREATE TABLE Payment (
    Payment_ID INT PRIMARY KEY,
    Ticket_Number INT NOT NULL UNIQUE,
    Payment_Date DATE NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    Payment_Method VARCHAR(20) NOT NULL,

    FOREIGN KEY (Ticket_Number)
        REFERENCES Ticket(Ticket_Number),

    CHECK (Amount >= 0),

    CHECK (Payment_Method IN (
        'Credit Card',
        'Debit Card',
        'Wallet'
    ))
);

-- Table 10: Ticket_Change
CREATE TABLE Ticket_Change (
    Change_ID INT PRIMARY KEY,
    Ticket_Number INT NOT NULL,
    Change_Date DATE NOT NULL,
    Change_Type VARCHAR(20) NOT NULL,
    Updated_Status VARCHAR(30) NOT NULL,

    FOREIGN KEY (Ticket_Number)
        REFERENCES Ticket(Ticket_Number),

    CHECK (Change_Type IN (
        'Cancellation',
        'Rescheduling'
    ))
);

-- Derived Attribute: Flight Duration

CREATE VIEW Flight_With_Duration AS
SELECT
    Flight_Number,
    Airline_ID,
    Aircraft_ID,
    Departure_Airport,
    Arrival_Airport,
    Departure_Time,
    Arrival_Time,
    Arrival_Time - Departure_Time AS Flight_Duration
FROM Flight;

