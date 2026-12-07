<?php
declare(strict_types=1);
session_start();
require __DIR__.'/../app/db.php';
require __DIR__.'/../app/actions.php';
$reports=require __DIR__.'/../app/reports.php';
function e($v): string { return htmlspecialchars((string)($v ?? ''),ENT_QUOTES,'UTF-8'); }
function table_rows(array $rows): void {
 if(!$rows) { echo '<p>No matching records.</p>'; return; }
 echo '<div class="scroll"><table><thead><tr>';
 foreach(array_keys($rows[0]) as $k) echo '<th>'.e(str_replace('_',' ',$k)).'</th>';
 echo '</tr></thead><tbody>';
 foreach($rows as $row) { echo '<tr>'; foreach($row as $v) echo '<td>'.e($v ?? '—').'</td>'; echo '</tr>'; }
 echo '</tbody></table></div><p class="muted">'.count($rows).' record(s)</p>';
}
function field(string $name,string $label,string $type='text',bool $required=true,string $value=''): void {
 echo '<label>'.e($label).'<input name="'.e($name).'" type="'.e($type).'" value="'.e($value).'" '.($required?'required':'').($type==='number'?' min="1" max="2147483647" step="1"':'').'></label>';
}
function form_start(string $action): void { echo '<form method="post"><input type="hidden" name="csrf" value="'.e($_SESSION['csrf']).'"><input type="hidden" name="action" value="'.e($action).'">'; }
function form_end(string $label): void { echo '<button>'.e($label).'</button></form>'; }
$_SESSION['csrf'] ??= bin2hex(random_bytes(32));
$pages=['tables'=>'Tables','operations'=>'Available operations','queries'=>'Queries','constraints'=>'Constraints'];
$bookingPages=['flights'=>'Flights','passengers'=>'Passengers','bookings'=>'Bookings'];
$pages=$bookingPages+$pages;
$page=$_GET['page'] ?? 'flights'; if(!isset($pages[$page])) $page='tables';
$booking=isset($bookingPages[$page]);
$db=null; $error=null; 
try {
 $db=connect_db();
 if($_SERVER['REQUEST_METHOD']==='POST') {
  if(!hash_equals($_SESSION['csrf'],(string)($_POST['csrf']??''))) throw new RuntimeException('The form expired. Reload and try again.');
  if(isset($bookingPages[$page])) {
   $allowed=['passengers'=>['add_passenger','update_contact'],'bookings'=>['add_ticket','update_seat','delete_ticket'],'flights'=>[]];
   $action=input('action'); if(!in_array($action,$allowed[$page],true)) throw new RuntimeException('Choose a listed action.');
   $db->beginTransaction(); $notice=mutate($db,$action); $db->commit();
   $_SESSION['notice']=$notice; header('Location: /?page='.$page); exit;
  }
  else throw new RuntimeException('Choose a listed action.');
 }
} catch(Throwable $ex) { if($db && $db->inTransaction()) $db->rollBack(); $error=friendly_error($ex); }
?><!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Flight Ticket Booking System</title><link rel="stylesheet" href="style.css"></head><body>
<header><div class="wrap"><p class="eyebrow">CS331 · Section 101 · Group 20</p><h1>Flight Ticket Booking System</h1><nav aria-label="Main"><a class="<?=$booking?'active':''?>" href="/?page=flights">Booking system</a><a class="<?=!$booking?'active':''?>" href="/?page=tables">Database details</a></nav></div></header>
<main class="wrap"><nav class="subnav" aria-label="Sections"><?php foreach(($booking?$bookingPages:array_diff_key($pages,$bookingPages)) as $k=>$label): ?><a class="<?=$page===$k?'active':''?>" href="/?page=<?=e($k)?>"><?=e($label)?></a><?php endforeach ?></nav>
<?php if(isset($_SESSION['notice'])): ?><p class="notice" role="status"><?=e($_SESSION['notice'])?></p><?php unset($_SESSION['notice']);endif ?>
<?php if(!$booking): ?><h2><?=e($pages[$page])?></h2><?php endif ?>
<?php if($error): ?><p class="error" role="alert"><?=e($error)?></p><?php endif ?>
<?php if($db) try { if($booking): require __DIR__.'/../app/booking_views.php'; elseif($page==='tables'):
 $tables=['Airline'=>'Airline_ID','Airport'=>'Airport_Code','Aircraft_Model'=>'Model','Aircraft'=>'Aircraft_ID','Passenger'=>'Passenger_ID','Flight'=>'Flight_Number','Staff'=>'Employee_ID','Flight_Staff'=>'Flight_Number, Employee_ID','Ticket'=>'Ticket_Number','Payment'=>'Payment_ID','Ticket_Change'=>'Change_ID'];
 $t=$_GET['table']??'Airline'; if(!isset($tables[$t])) throw new RuntimeException('Choose a listed table.'); ?>
<form method="get"><input type="hidden" name="page" value="tables"><label>Table<select name="table"><?php foreach($tables as $name=>$pk): ?><option <?=$name===$t?'selected':''?>><?=e($name)?></option><?php endforeach ?></select></label><button>View table</button></form>
<?php $sql='SELECT * FROM '.$t.' ORDER BY '.$tables[$t]; ?><pre><?=e($sql)?>;</pre><?php table_rows($db->query($sql)->fetchAll()); ?>
<?php elseif($page==='queries'): ?>
<p>The four Phase II questions and their SQL statements.</p>
<ol class="reference-list"><?php foreach($reports as [$question,$sql]): ?><li><h3><?=e($question)?></h3><pre><?=e($sql)?>;</pre></li><?php endforeach ?></ol>
<?php elseif($page==='operations'): ?>
<p>These actions are available in the Booking system. Successful changes are saved.</p>
<ul class="reference-list">
<li><strong>Search flights — SELECT:</strong> view flights and filter by departure and arrival airport in Flights.</li>
<li><strong>View passengers and bookings — SELECT:</strong> view passenger records and filter bookings by passenger ID.</li>
<li><strong>Add passenger — INSERT:</strong> register a passenger in Passengers.</li>
<li><strong>Update contact information — UPDATE:</strong> change a passenger’s phone and email in Passengers. Blank values clear those fields.</li>
<li><strong>Create ticket — INSERT:</strong> book a flight for an existing passenger in Bookings, using an available seat.</li>
<li><strong>Change seat — UPDATE:</strong> update an existing ticket’s seat in Bookings.</li>
<li><strong>Delete ticket — DELETE:</strong> remove a ticket after confirmation in Bookings. Tickets referenced by payment or change records cannot be deleted.</li>
</ul>
<?php elseif($page==='constraints'): ?>
<p>These rules are defined in the supplied SQL schema and constraint scripts. PostgreSQL enforces them when records change.</p>
<ul class="reference-list">
<li><strong>Primary keys:</strong> each table has a unique, non-null identifier. Flight_Staff uses the combination of Flight_Number and Employee_ID.</li>
<li><strong>Foreign keys:</strong> referenced airlines, airports, aircraft, models, passengers, flights, staff, and tickets must exist. Referenced records cannot be deleted while dependent rows remain.</li>
<li><strong>Required fields — NOT NULL:</strong> mandatory values such as names, flight details, booking details, and payment details cannot be null. Optional passenger fields may be null.</li>
<li><strong>Unique passport:</strong> non-null passenger passport numbers cannot repeat.</li>
<li><strong>Unique seat:</strong> a flight and seat combination cannot be booked twice.</li>
<li><strong>One payment per ticket:</strong> Payment.Ticket_Number must be unique.</li>
<li><strong>Positive capacity:</strong> aircraft seating capacity must be greater than zero.</li>
<li><strong>Nonnegative values:</strong> staff salaries and payment amounts cannot be negative.</li>
<li><strong>Flight route and times:</strong> departure and arrival airports must differ; arrival must be later than departure.</li>
<li><strong>Allowed ticket classes:</strong> Economy, Business, or First.</li>
<li><strong>Allowed payment methods:</strong> Credit Card, Debit Card, or Wallet.</li>
<li><strong>Allowed change types:</strong> Cancellation or Rescheduling.</li>
<li><strong>Staff airline:</strong> assigned staff must belong to the flight’s airline. Airline changes must preserve valid assignments.</li>
<li><strong>Booking capacity:</strong> ticket counts cannot exceed aircraft capacity. Capacity reductions and aircraft reassignment must also preserve this rule.</li>
<li><strong>Aircraft schedule:</strong> the same aircraft cannot have overlapping flights.</li>
<li><strong>Minimum staff:</strong> every flight must have at least one assigned staff member. This deferred rule is checked at transaction completion.</li>
</ul>
<?php endif; } catch(Throwable $ex) { echo '<p class="error" role="alert">'.e($ex->getMessage()).'</p>'; } ?>
</main><footer class="wrap">Deekshitha Oku · Lohitha Kalepu · Abduallah Dayja</footer></body></html>
