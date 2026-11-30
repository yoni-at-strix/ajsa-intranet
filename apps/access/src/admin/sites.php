<?php
require_once dirname(__DIR__) . '/inc/auth.php';
require_login();
if (!has_role('admins')) {
    http_response_code(403);
    die('Administrators only.');
}

if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    if (isset($_POST['toggle'])) {
        db_query("UPDATE sites SET active = 1 - active WHERE id = " . intval($_POST['toggle']));
    } elseif (trim($_POST['code']) != '' && trim($_POST['name']) != '') {
        db_query("INSERT INTO sites (code, name, location, guardroom_ext) VALUES
                  ('" . esc($_POST['code']) . "', '" . esc($_POST['name']) . "', '" . esc($_POST['location']) . "', '" . esc($_POST['guardroom_ext']) . "')");
        flash('Site added.');
    }
    header('Location: sites.php');
    exit;
}

$sites = db_all("SELECT * FROM sites ORDER BY code");
$page_title = 'Sites';
include dirname(__DIR__) . '/inc/header.php';
?>
<h1>Sites</h1>
<table class="list">
  <tr><th>Code</th><th>Name</th><th>Location</th><th>Guardroom ext.</th><th>Active</th><th></th></tr>
  <?php foreach ($sites as $s) { ?>
  <tr>
    <td><?php echo h($s['code']); ?></td>
    <td><?php echo h($s['name']); ?></td>
    <td><?php echo h($s['location']); ?></td>
    <td><?php echo h($s['guardroom_ext']); ?></td>
    <td><?php echo $s['active'] ? 'Yes' : 'No'; ?></td>
    <td>
      <form method="post" action="sites.php" style="margin:0">
        <button type="submit" name="toggle" value="<?php echo $s['id']; ?>"><?php echo $s['active'] ? 'Deactivate' : 'Activate'; ?></button>
      </form>
    </td>
  </tr>
  <?php } ?>
</table>

<h2>Add a site</h2>
<form method="post" action="sites.php" class="std">
  <label>Code</label><input type="text" name="code">
  <label>Name</label><input type="text" name="name">
  <label>Location</label><input type="text" name="location">
  <label>Guardroom extension</label><input type="text" name="guardroom_ext">
  <p><input type="submit" value="Add site"></p>
</form>
<?php include dirname(__DIR__) . '/inc/footer.php'; ?>
