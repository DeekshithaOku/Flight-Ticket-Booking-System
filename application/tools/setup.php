<?php
declare(strict_types=1);
if (PHP_SAPI !== 'cli') exit('Run from Terminal.');
require __DIR__.'/../app/db.php';
try {
 if (!extension_loaded('pdo_pgsql')) throw new RuntimeException('PHP requires pdo_pgsql.');
 $c=settings(); $name=$c['database'];
 if (!preg_match('/^cs331_group20_phase3(?:_[a-z0-9]+)?$/D',$name))
     throw new RuntimeException('Use a dedicated database named cs331_group20_phase3 (or that name plus _suffix).');
 $admin=connect_db('postgres');
 if (!run_sql($admin,'SELECT 1 FROM pg_database WHERE datname = ?',[$name])->fetchColumn()) {
    $admin->exec('CREATE DATABASE "'.$name.'"');
 }
 $db=connect_db();
 if ($db->query("SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='public' AND table_type='BASE TABLE'")->fetchColumn() > 0)
     throw new RuntimeException('The application database already contains tables. Nothing was overwritten. Start the app, or choose a new dedicated database name.');
 $db->beginTransaction();
 foreach (['01_tables.sql','02_seed.sql','03_normalize.sql','04_constraints.sql'] as $file) {
    $db->exec(file_get_contents(__DIR__.'/../sql/'.$file)); echo 'Loaded '.$file.PHP_EOL;
 }
 $db->commit();
 echo 'Ready: '.$name.' (11 tables, 60 seeded rows).'.PHP_EOL;
 echo 'Start: php -S localhost:8000 -t public'.PHP_EOL;
} catch (Throwable $e) {
 if (isset($db) && $db->inTransaction()) $db->rollBack();
 fwrite(STDERR,'Setup stopped: '.$e->getMessage().PHP_EOL); exit(1);
}
