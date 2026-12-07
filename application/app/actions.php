<?php
function input(string $name): string { return trim((string)($_POST[$name] ?? '')); }
function required_value(string $name): string { $v=input($name); if($v==='') throw new InvalidArgumentException('Please fill in '.$name.'.'); return $v; }
function positive_id(string $name): int { $v=required_value($name); if(!ctype_digit($v)||(float)$v<1||(float)$v>2147483647) throw new InvalidArgumentException('Enter a positive integer for '.$name.'.'); return (int)$v; }
function mutate(PDO $db,string $action): string {
 switch($action) {
 case 'add_passenger':
 run_sql($db,'INSERT INTO Passenger (Passenger_ID, Passport_Number, Name, Date_of_Birth, Nationality, Phone, Email) VALUES (?, ?, ?, ?, ?, ?, ?)',[positive_id('passenger_id'),input('passport')?:null,required_value('name'),required_value('birthdate'),input('nationality')?:null,input('phone')?:null,input('email')?:null]); return 'Passenger added.';
 case 'update_contact':
 $s=run_sql($db,'UPDATE Passenger SET Phone = ?, Email = ? WHERE Passenger_ID = ?',[input('phone')?:null,input('email')?:null,positive_id('passenger_id')]); $message='Contact information updated.'; break;
 case 'add_ticket':
 run_sql($db,'INSERT INTO Ticket (Ticket_Number, Passenger_ID, Flight_Number, Booking_Date, Seat_Number, Class) VALUES (?, ?, ?, ?, ?, ?)',[positive_id('ticket_number'),positive_id('passenger_id'),required_value('flight_number'),required_value('booking_date'),strtoupper(required_value('seat_number')),required_value('class')]); return 'Ticket added.';
 case 'update_seat':
 $s=run_sql($db,'UPDATE Ticket SET Seat_Number = ? WHERE Ticket_Number = ?',[strtoupper(required_value('seat_number')),positive_id('ticket_number')]); $message='Seat updated.'; break;
 case 'delete_ticket':
 if(input('confirm')!=='yes') throw new InvalidArgumentException('Confirm ticket deletion.');
 $s=run_sql($db,'DELETE FROM Ticket WHERE Ticket_Number = ?',[positive_id('ticket_number')]); $message='Ticket deleted.'; break;
 default: throw new InvalidArgumentException('Choose a listed action.');
 }
 if(!$s->rowCount()) throw new InvalidArgumentException('Record not found.'); return $message;
}
function friendly_error(Throwable $e): string {
 if($e instanceof PDOException) {
 $state=$e->errorInfo[0]??$e->getCode();
 if($state==='23505') return 'That ID, passport number, or flight/seat combination already exists. Nothing was saved.';
 if($state==='23503') return 'A referenced record is missing, or this ticket has payment/change history and cannot be deleted. Nothing was saved.';
 if($state==='23514') return 'A value violates a database rule. Check the class, dates, amount, or capacity. Nothing was saved.';
 if(in_array($state,['22007','22008'],true)) return 'Enter a valid date. Nothing was saved.';
 }
 return $e->getMessage();
}
