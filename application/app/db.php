<?php
declare(strict_types=1);
function settings(): array {
    $c = ['host'=>'localhost','port'=>5432,'database'=>'cs331_group20_phase3',
          'user'=>getenv('PGUSER') ?: (getenv('USER') ?: 'deekshitha'),
          'password'=>getenv('PGPASSWORD') ?: ''];
    $local = __DIR__.'/../config.local.php';
    if (is_file($local)) $c = array_replace($c, require $local);
    return $c;
}
function connect_db(?string $database=null): PDO {
    $c=settings();
    return new PDO('pgsql:host='.$c['host'].';port='.$c['port'].';dbname='.($database ?? $c['database']),
        $c['user'],$c['password'],[PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE=>PDO::FETCH_ASSOC, PDO::ATTR_EMULATE_PREPARES=>false]);
}
function run_sql(PDO $db,string $sql,array $params=[]): PDOStatement {
    $stmt=$db->prepare($sql); $stmt->execute($params); return $stmt;
}
