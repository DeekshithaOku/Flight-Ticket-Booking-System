<?php
require __DIR__.'/../app/db.php';
$db=connect_db();
$reports=require __DIR__.'/../app/reports.php';
foreach($reports as $key=>$report) { $db->query($report[1])->fetchAll(); echo "PASS query $key\n"; }
$tables=['Airline','Airport','Aircraft_Model','Aircraft','Passenger','Flight','Staff','Flight_Staff','Ticket','Payment','Ticket_Change'];
foreach($tables as $table) { $db->query('SELECT * FROM '.$table)->fetchAll(); echo "PASS table $table\n"; }
echo "15 read-only checks passed.\n";
