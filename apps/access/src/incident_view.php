<?php
require_once __DIR__ . '/inc/auth.php';
require_login();
$user = current_user();

$id = intval($_GET['id']);
$r = db_one("SELECT i.*, s.code AS site_code, s.name AS site_name FROM incidents i JOIN sites s ON s.id = i.site_id WHERE i.id = $id");
if (!$r) {
    http_response_code(404);
    die('Incident not found.');
}

if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    if (isset($_POST['comment']) && trim($_POST['comment']) != '') {
        db_query("INSERT INTO incident_comments (incident_id, author_uid, author_name, body, created_at)
                  VALUES ($id, '" . esc($user['uid']) . "', '" . esc($user['name']) . "', '" . esc($_POST['comment']) . "', NOW())");
        flash('Comment added.');
    }
    if (isset($_POST['status']) && is_security()) {
        db_query("UPDATE incidents SET status = '" . esc($_POST['status']) . "', assigned_to = '" . esc($_POST['assigned_to']) . "' WHERE id = $id");
        flash('Incident updated.');
    }
    header('Location: incident_view.php?id=' . $id);
    exit;
}

$comments = db_all("SELECT * FROM incident_comments WHERE incident_id = $id ORDER BY created_at");

$page_title = $r['ref'];
include __DIR__ . '/inc/header.php';
?>
<h1>Incident <?php echo h($r['ref']); ?> <?php echo status_badge($r['status']); ?></h1>

<table class="detail">
  <tr><th>Summary</th><td><?php echo h($r['summary']); ?></td></tr>
  <tr><th>Category</th><td><?php echo h(isset($INCIDENT_CATEGORIES[$r['category']]) ? $INCIDENT_CATEGORIES[$r['category']] : $r['category']); ?></td></tr>
  <tr><th>Site</th><td><?php echo h($r['site_code'] . ' - ' . $r['site_name']); ?></td></tr>
  <tr><th>Occurred</th><td><?php echo h($r['occurred_at']); ?></td></tr>
  <tr><th>Severity</th><td><?php echo h($r['severity']); ?></td></tr>
  <tr><th>Description</th><td><?php echo nl2br(h($r['description'])); ?></td></tr>
  <tr><th>Reported by</th><td><?php echo h($r['reporter_name']); ?> on <?php echo h($r['created_at']); ?></td></tr>
  <tr><th>Assigned to</th><td><?php echo h($r['assigned_to']); ?></td></tr>
  <?php if ($r['attachment']) { ?>
  <tr><th>Attachment</th><td><a href="uploads/<?php echo h($r['attachment']); ?>"><?php echo h($r['attachment']); ?></a></td></tr>
  <?php } ?>
</table>

<h2>Notes</h2>
<?php foreach ($comments as $c) { ?>
<div class="comment">
  <div class="meta"><?php echo h($c['author_name']); ?> &middot; <?php echo h($c['created_at']); ?></div>
  <?php echo nl2br($c['body']); ?>
</div>
<?php } ?>
<?php if (!$comments) { ?><p class="muted">No notes yet.</p><?php } ?>

<form method="post" action="incident_view.php?id=<?php echo $id; ?>" class="std">
  <label>Add a note</label>
  <textarea name="comment"></textarea>
  <?php if (is_security()) { ?>
  <label>Status</label>
  <select name="status">
    <?php foreach (array('OPEN', 'UNDER_REVIEW', 'CLOSED') as $s) { ?>
    <option value="<?php echo $s; ?>" <?php if ($r['status'] == $s) echo 'selected'; ?>><?php echo str_replace('_', ' ', $s); ?></option>
    <?php } ?>
  </select>
  <label>Assigned to (username)</label>
  <input type="text" name="assigned_to" value="<?php echo h($r['assigned_to']); ?>">
  <?php } ?>
  <p><input type="submit" value="Save"></p>
</form>

<p><a href="incidents.php">&laquo; Back to incidents</a></p>
<?php include __DIR__ . '/inc/footer.php'; ?>
