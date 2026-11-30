<?php
require_once __DIR__ . '/config.php';

$db = @mysqli_connect(DB_HOST, DB_USER, DB_PASS, DB_NAME);
if (!$db) {
    die('Database connection failed: ' . mysqli_connect_error());
}
mysqli_set_charset($db, 'utf8');

function esc($value)
{
    global $db;
    return mysqli_real_escape_string($db, $value);
}

function db_query($sql)
{
    global $db;
    $res = mysqli_query($db, $sql);
    if ($res === false) {
        die('Query failed: ' . mysqli_error($db) . '<br><pre>' . $sql . '</pre>');
    }
    return $res;
}

function db_all($sql)
{
    $res = db_query($sql);
    $rows = array();
    while ($row = mysqli_fetch_assoc($res)) {
        $rows[] = $row;
    }
    return $rows;
}

function db_one($sql)
{
    $res = db_query($sql);
    return mysqli_fetch_assoc($res);
}

function db_insert_id()
{
    global $db;
    return mysqli_insert_id($db);
}

// Next running reference for a table, e.g. VP-2026-1431
function next_ref($table, $prefix)
{
    $year = date('Y');
    $row = db_one("SELECT ref FROM $table WHERE ref LIKE '$prefix-$year-%' ORDER BY id DESC LIMIT 1");
    $n = 1;
    if ($row) {
        $parts = explode('-', $row['ref']);
        $n = intval(end($parts)) + 1;
    }
    return sprintf('%s-%s-%04d', $prefix, $year, $n);
}
