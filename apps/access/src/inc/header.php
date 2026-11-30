<?php
$__user = current_user();
$__flash = flash();
?>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title><?php echo isset($page_title) ? h($page_title) . ' - ' : ''; ?>AJSA Site Access &amp; Security Incident Desk</title>
<link rel="stylesheet" href="<?php echo BASE_URL; ?>/css/desk.css">
</head>
<body>
<div class="marking">AJSA RESTRICTED</div>
<div class="topbar">
  <div class="brand">
    <span class="org">Allied Joint Support Agency</span>
    <span class="app">Site Access &amp; Security Incident Desk</span>
  </div>
  <?php if ($__user) { ?>
  <div class="who">
    <?php echo h($__user['title'] . ' ' . $__user['name']); ?> &middot; <?php echo h($__user['unit']); ?>
    &middot; <a href="<?php echo BASE_URL; ?>/logout.php">Sign out</a>
  </div>
  <?php } ?>
</div>
<?php if ($__user) { ?>
<div class="nav">
  <a href="<?php echo BASE_URL; ?>/index.php">Home</a>
  <a href="<?php echo BASE_URL; ?>/visitors.php">Visitor passes</a>
  <a href="<?php echo BASE_URL; ?>/incidents.php">Incidents</a>
  <a href="<?php echo BASE_URL; ?>/documents.php">Document register</a>
  <?php if (has_role('admins')) { ?>
  <a href="<?php echo BASE_URL; ?>/admin/sites.php">Sites</a>
  <?php } ?>
</div>
<?php } ?>
<div class="content">
<?php if ($__flash) { ?><div class="flash"><?php echo h($__flash); ?></div><?php } ?>
