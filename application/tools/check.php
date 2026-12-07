<?php
require __DIR__.'/../app/db.php';
try {
 $db=connect_db();
 echo 'Database: '.$db->query('SELECT current_database()')->fetchColumn().PHP_EOL;
 echo 'PostgreSQL: '.$db->query('SHOW server_version')->fetchColumn().PHP_EOL;
 echo 'PHP: '.PHP_VERSION.PHP_EOL;
 echo 'Aircraft models: '.$db->query('SELECT COUNT(*) FROM Aircraft_Model')->fetchColumn().PHP_EOL;
 echo 'Connection ready.'.PHP_EOL;
} catch (Throwable $e) { fwrite(STDERR,$e->getMessage().PHP_EOL); exit(1); }
