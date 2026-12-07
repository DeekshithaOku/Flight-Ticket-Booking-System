-- Supplementary Phase III report queries; not extra application screens.

-- What model, manufacturer, and seating capacity does each aircraft have?
SELECT A.Aircraft_ID, A.Model, M.Manufacturer, A.Seating_Capacity FROM Aircraft A JOIN Aircraft_Model M ON A.Model = M.Model ORDER BY A.Aircraft_ID;

-- What is the calculated duration of each flight?
SELECT Flight_Number, Departure_Time, Arrival_Time, Flight_Duration FROM Flight_With_Duration ORDER BY Flight_Number;

-- Which airlines operate the flights and which cities do they connect?
SELECT F.Flight_Number, A.Airline_Name, D.City AS departure_city, R.City AS arrival_city FROM Flight F JOIN Airline A ON F.Airline_ID = A.Airline_ID JOIN Airport D ON F.Departure_Airport = D.Airport_Code JOIN Airport R ON F.Arrival_Airport = R.Airport_Code ORDER BY F.Flight_Number;

-- Which tickets have no payment record?
SELECT T.Ticket_Number, P.Name, T.Flight_Number FROM Ticket T JOIN Passenger P ON T.Passenger_ID = P.Passenger_ID WHERE NOT EXISTS (SELECT 1 FROM Payment M WHERE M.Ticket_Number = T.Ticket_Number) ORDER BY T.Ticket_Number;

-- What is the total recorded payment amount for each airline?
SELECT A.Airline_Name, SUM(P.Amount) AS total_paid FROM Airline A JOIN Flight F ON A.Airline_ID = F.Airline_ID JOIN Ticket T ON F.Flight_Number = T.Flight_Number JOIN Payment P ON T.Ticket_Number = P.Ticket_Number GROUP BY A.Airline_ID, A.Airline_Name ORDER BY A.Airline_Name;

-- What cancellation and rescheduling history is recorded for each ticket?
SELECT C.Change_ID, C.Ticket_Number, P.Name, C.Change_Date, C.Change_Type, C.Updated_Status FROM Ticket_Change C JOIN Ticket T ON C.Ticket_Number = T.Ticket_Number JOIN Passenger P ON T.Passenger_ID = P.Passenger_ID ORDER BY C.Change_Date, C.Change_ID;

