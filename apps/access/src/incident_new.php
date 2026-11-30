<?php
require_once __DIR__ . '/inc/auth.php';
require_login();
$user = current_user();
$sites = db_all("SELECT id, code, name FROM sites WHERE active = 1 ORDER BY code");
$error = null;

if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    if (trim($_POST['summary']) == '' || trim($_POST['description']) == '' || trim($_POST['occurred_at']) == '') {
        $error = 'Summary, description and time of occurrence are required.';
    }
    if (!$error) {
        $attachment = save_upload('attachment');
        $ref = next_ref('incidents', 'INC');
        $occurred = str_replace('T', ' ', $_POST['occurred_at']);
        $sql = "INSERT INTO incidents (ref, reporter_uid, reporter_name, category, site_id, occurred_at, summary, description, attachment, severity, status, created_at)
                VALUES ('$ref', '" . esc($user['uid']) . "', '" . esc($user['name']) . "', '" . esc($_POST['category']) . "',
                " . intval($_POST['site_id']) . ", '" . esc($occurred) . "', '" . esc($_POST['summary']) . "',
                '" . esc($_POST['description']) . "', " . ($attachment ? "'" . esc($attachment) . "'" : 'NULL') . ",
                '" . esc($_POST['severity']) . "', 'OPEN', NOW())";
        db_query($sql);
        $id = db_insert_id();
        flash("Incident $ref reported. The HQ Security Office has been notified.");
        header('Location: incident_view.php?id=' . $id);
        exit;
    }
}

$page_title = 'Report an incident';
include __DIR__ . '/inc/header.php';
?>
<h1>Report a security incident</h1>
<?php if ($error) { ?><div class="error"><?php echo h($error); ?></div><?php } ?>
<p class="muted">For anything requiring an immediate response call the guardroom. This form is for the record.</p>

<form method="post" action="incident_new.php" enctype="multipart/form-data" class="std">
  <label>Category</label>
  <select name="category">
    <?php foreach ($INCIDENT_CATEGORIES as $k => $label) { ?>
    <option value="<?php echo $k; ?>"><?php echo h($label); ?></option>
    <?php } ?>
  </select>
  <label>Site</label>
  <select name="site_id">
    <?php foreach ($sites as $s) { ?>
    <option value="<?php echo $s['id']; ?>"><?php echo h($s['code'] . ' - ' . $s['name']); ?></option>
    <?php } ?>
  </select>
  <label>Date and time of occurrence *</label>
  <input type="datetime-local" name="occurred_at">
  <label>Severity</label>
  <select name="severity">
    <option value="LOW">Low</option>
    <option value="MEDIUM">Medium</option>
    <option value="HIGH">High</option>
  </select>
  <label>Summary *</label>
  <input type="text" name="summary" maxlength="200">
  <label>Description *</label>
  <textarea name="description"></textarea>
  <label>Attachment (photo or scanned statement)</label>
  <input type="file" name="attachment">
  <p><input type="submit" value="Submit report"> <a class="btn alt" href="incidents.php">Cancel</a></p>
</form>
<?php include __DIR__ . '/inc/footer.php'; ?>
