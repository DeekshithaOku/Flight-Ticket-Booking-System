<?php
return [
 'classes'=>['How many tickets are in each travel class?',
  'SELECT Class, COUNT(*) AS ticket_count FROM Ticket GROUP BY Class ORDER BY Class'],
 'staffed'=>['Which flights have at least two assigned staff members?',
  'SELECT Flight_Number, COUNT(*) AS staff_count FROM Flight_Staff GROUP BY Flight_Number HAVING COUNT(*) >= 2 ORDER BY Flight_Number'],
 'all'=>['Which staff members earn more than every staff member employed by Airline 1?',
  'SELECT Employee_ID, Name, Salary FROM Staff WHERE Salary > ALL (SELECT Salary FROM Staff WHERE Airline_ID = 1) ORDER BY Salary DESC, Employee_ID'],
 'in'=>['Which passengers have booked at least one Business class ticket?',
  "SELECT Passenger_ID, Name FROM Passenger WHERE Passenger_ID IN (SELECT Passenger_ID FROM Ticket WHERE Class = 'Business') ORDER BY Passenger_ID"]
];
