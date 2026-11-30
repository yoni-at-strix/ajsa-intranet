<?php
require_once __DIR__ . '/inc/auth.php';
$_SESSION = array();
session_destroy();
header('Location: ' . BASE_URL . '/login.php');
