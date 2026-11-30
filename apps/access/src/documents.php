<?php
require_once __DIR__ . '/inc/auth.php';
require_login();
$user = current_user();
$error = null;

if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    require_security();
    if (trim($_POST['ref']) == '' || trim($_POST['title']) == '' || !isset($_FILES['file']) || $_FILES['file']['error'] != UPLOAD_ERR_OK) {
        $error = 'Reference, title and file are required.';
    } else {
        $name = basename($_FILES['file']['name']);
        $ext = strtolower(pathinfo($name, PATHINFO_EXTENSION));
        if (!in_array($ext, $ALLOWED_UPLOADS)) {
            $error = 'File type not allowed.';
        } else {
            move_uploaded_file($_FILES['file']['tmp_name'], REGISTER_DIR . '/' . $name);
            db_query("INSERT INTO documents (ref, title, marking, owner_unit, filename, uploaded_by, created_at)
                      VALUES ('" . esc($_POST['ref']) . "', '" . esc($_POST['title']) . "', '" . esc($_POST['marking']) . "',
                      '" . esc($user['unit']) . "', '" . esc($name) . "', '" . esc($user['uid']) . "', NOW())");
            flash('Document ' . $_POST['ref'] . ' added to the register.');
            header('Location: documents.php');
            exit;
        }
    }
}

$docs = db_all("SELECT * FROM documents ORDER BY ref");

$page_title = 'Document register';
include __DIR__ . '/inc/header.php';
?>
<h1>Security document register</h1>
<?php if ($error) { ?><div class="error"><?php echo h($error); ?></div><?php } ?>

<table class="list">
  <tr><th>Ref</th><th>Title</th><th>Marking</th><th>Owner</th><th>Registered</th><th></th></tr>
  <?php foreach ($docs as $d) { ?>
  <tr>
    <td><?php echo h($d['ref']); ?></td>
    <td><?php echo h($d['title']); ?></td>
    <td><?php echo h($d['marking']); ?></td>
    <td><?php echo h($d['owner_unit']); ?></td>
    <td><?php echo h(substr($d['created_at'], 0, 10)); ?></td>
    <td><a href="download.php?file=<?php echo urlencode($d['filename']); ?>">Download</a></td>
  </tr>
  <?php } ?>
</table>

<?php if (is_security()) { ?>
<h2>Register a document</h2>
<form method="post" action="documents.php" enctype="multipart/form-data" class="std">
  <label>Reference</label>
  <input type="text" name="ref">
  <label>Title</label>
  <input type="text" name="title">
  <label>Marking</label>
  <select name="marking">
    <?php foreach ($MARKINGS as $m) { ?><option><?php echo h($m); ?></option><?php } ?>
  </select>
  <label>File</label>
  <input type="file" name="file">
  <p><input type="submit" value="Add to register"></p>
</form>
<?php } ?>
<?php include __DIR__ . '/inc/footer.php'; ?>
