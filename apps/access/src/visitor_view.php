<?php
require_once __DIR__ . '/inc/auth.php';
require_login();
$user = current_user();

$id = $_GET['id'];
$r = db_one("SELECT v.*, s.code AS site_code, s.name AS site_name, s.guardroom_ext
             FROM visitor_requests v JOIN sites s ON s.id = v.site_id WHERE v.id = " . intval($id));
if (!$r) {
    http_response_code(404);
    die('Visitor pass request not found.');
}

if ($_SERVER['REQUEST_METHOD'] == 'POST' && isset($_POST['decision'])) {
    require_security();
    $decision = $_POST['decision'] == 'approve' ? 'APPROVED' : 'DENIED';
    db_query("UPDATE visitor_requests SET status = '$decision', decided_by = '" . esc($user['uid']) . "',
              decided_at = NOW(), decision_note = '" . esc($_POST['decision_note']) . "' WHERE id = " . intval($id));
    flash('Request ' . $r['ref'] . ' ' . strtolower($decision) . '.');
    header('Location: visitor_view.php?id=' . intval($id));
    exit;
}

$page_title = $r['ref'];
include __DIR__ . '/inc/header.php';
?>
<h1>Visitor pass request <?php echo h($r['ref']); ?> <?php echo status_badge($r['status']); ?></h1>

<table class="detail">
  <tr><th>Visitor</th><td><?php echo h($r['visitor_name']); ?></td></tr>
  <tr><th>Organisation</th><td><?php echo h($r['visitor_org']); ?></td></tr>
  <tr><th>Nationality</th><td><?php echo h($r['visitor_nationality']); ?></td></tr>
  <tr><th>Passport / ID number</th><td><?php echo h($r['id_document_no']); ?></td></tr>
  <tr><th>Site</th><td><?php echo h($r['site_code'] . ' - ' . $r['site_name']); ?> (guardroom ext. <?php echo h($r['guardroom_ext']); ?>)</td></tr>
  <tr><th>Visit</th><td><?php echo h($r['visit_from']); ?> to <?php echo h($r['visit_to']); ?></td></tr>
  <tr><th>Purpose</th><td><?php echo nl2br(h($r['purpose'])); ?></td></tr>
  <tr><th>Areas</th><td><?php echo h($r['areas']); ?></td></tr>
  <tr><th>Escort required</th><td><?php echo $r['escort_required'] ? 'Yes' : 'No'; ?></td></tr>
  <tr><th>Host</th><td><?php echo h($r['host_name']); ?></td></tr>
  <tr><th>Requested by</th><td><?php echo h($r['requester_name']); ?> on <?php echo h($r['created_at']); ?></td></tr>
  <?php if ($r['decided_by']) { ?>
  <tr><th>Decision</th><td><?php echo h($r['status']); ?> by <?php echo h($r['decided_by']); ?> on <?php echo h($r['decided_at']); ?></td></tr>
  <tr><th>Security Office note</th><td><?php echo nl2br($r['decision_note']); ?></td></tr>
  <?php } ?>
</table>

<?php if (is_security() && $r['status'] == 'PENDING') { ?>
<h2>Security Office decision</h2>
<form method="post" action="visitor_view.php?id=<?php echo intval($id); ?>" class="std">
  <label>Note to requester</label>
  <textarea name="decision_note"></textarea>
  <p>
    <button type="submit" name="decision" value="approve">Approve</button>
    <button type="submit" name="decision" value="deny" class="btn deny">Deny</button>
  </p>
</form>
<?php } ?>

<p><a href="visitors.php">&laquo; Back to visitor passes</a></p>
<?php include __DIR__ . '/inc/footer.php'; ?>
