<?php
require_once __DIR__ . '/inc/auth.php';
require_login();

$file = isset($_GET['file']) ? $_GET['file'] : '';
$path = REGISTER_DIR . '/' . $file;

if ($file == '' || !is_file($path)) {
    http_response_code(404);
    die('Document not found in the register.');
}

header('Content-Type: application/octet-stream');
header('Content-Disposition: attachment; filename="' . basename($path) . '"');
header('Content-Length: ' . filesize($path));
readfile($path);
