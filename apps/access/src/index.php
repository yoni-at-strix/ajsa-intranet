<?php
require_once __DIR__ . '/inc/auth.php';
require_login();
$user = current_user();
$uid = esc($user['uid']);

$my_passes = db_one("SELECT COUNT(*) AS n FROM visitor_requests WHERE requester_uid = '$uid'");
$my_pending = db_one("SELECT COUNT(*) AS n FROM visitor_requests WHERE requester_uid = '$uid' AND status = 'PENDING'");
$my_incidents = db_one("SELECT COUNT(*) AS n FROM incidents WHERE reporter_uid = '$uid'");

$queue = array();
$open_incidents = array();
if (is_security()) {
    $queue = db_all("SELECT v.*, s.code AS site_code FROM visitor_requests v JOIN sites s ON s.id = v.site_id WHERE v.status = 'PENDING' ORDER BY v.visit_from");
    $open_incidents = db_all("SELECT i.*, s.code AS site_code FROM incidents i JOIN sites s ON s.id = i.site_id WHERE i.status <> 'CLOSED' ORDER BY i.created_at DESC");
}

$upcoming = db_all("SELECT v.*, s.code AS site_code FROM visitor_requests v JOIN sites s ON s.id = v.site_id
                    WHERE v.requester_uid = '$uid' ORDER BY v.visit_from DESC LIMIT 5");

$page_title = 'Home';
include __DIR__ . '/inc/header.php';
?>
<h1>Welcome, <?php echo h($user['name']); ?></h1>

<div class="tiles">
  <div class="tile"><div class="n"><?php echo $my_passes['n']; ?></div>Visitor passes requested</div>
  <div class="tile"><div class="n"><?php echo $my_pending['n']; ?></div>Awaiting Security Office decision</div>
  <div class="tile"><div class="n"><?php echo $my_incidents['n']; ?></div>Incidents reported by you</div>
</div>

<p>
  <a class="btn" href="visitor_new.php">Request a visitor pass</a>
  <a class="btn" href="incident_new.php">Report a security incident</a>
</p>

<?php if (is_security()) { ?>
<h2>Security Office queue: visitor passes awaiting decision</h2>
<table class="list">
  <tr><th>Ref</th><th>Visitor</th><th>Organisation</th><th>Site</th><th>Visit</th><th>Requested by</th></tr>
  <?php foreach ($queue as $r) { ?>
  <tr>
    <td><a href="visitor_view.php?id=<?php echo $r['id']; ?>"><?php echo h($r['ref']); ?></a></td>
    <td><?php echo h($r['visitor_name']); ?></td>
    <td><?php echo h($r['visitor_org']); ?></td>
    <td><?php echo h($r['site_code']); ?></td>
    <td><?php echo h($r['visit_from']); ?></td>
    <td><?php echo h($r['requester_name']); ?></td>
  </tr>
  <?php } ?>
  <?php if (!$queue) { ?><tr><td colspan="6">Nothing awaiting decision.</td></tr><?php } ?>
</table>

<h2>Open incidents</h2>
<table class="list">
  <tr><th>Ref</th><th>Summary</th><th>Site</th><th>Severity</th><th>Status</th></tr>
  <?php foreach ($open_incidents as $r) { ?>
  <tr>
    <td><a href="incident_view.php?id=<?php echo $r['id']; ?>"><?php echo h($r['ref']); ?></a></td>
    <td><?php echo h($r['summary']); ?></td>
    <td><?php echo h($r['site_code']); ?></td>
    <td><?php echo h($r['severity']); ?></td>
    <td><?php echo status_badge($r['status']); ?></td>
  </tr>
  <?php } ?>
</table>
<?php } ?>

<h2>Your recent visitor pass requests</h2>
<table class="list">
  <tr><th>Ref</th><th>Visitor</th><th>Site</th><th>Visit</th><th>Status</th></tr>
  <?php foreach ($upcoming as $r) { ?>
  <tr>
    <td><a href="visitor_view.php?id=<?php echo $r['id']; ?>"><?php echo h($r['ref']); ?></a></td>
    <td><?php echo h($r['visitor_name']); ?></td>
    <td><?php echo h($r['site_code']); ?></td>
    <td><?php echo h($r['visit_from']); ?></td>
    <td><?php echo status_badge($r['status']); ?></td>
  </tr>
  <?php } ?>
  <?php if (!$upcoming) { ?><tr><td colspan="5">You have not requested any visitor passes.</td></tr><?php } ?>
</table>
<?php include __DIR__ . '/inc/footer.php'; ?>
