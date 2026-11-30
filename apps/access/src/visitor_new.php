<?php
require_once __DIR__ . '/inc/auth.php';
require_login();
$user = current_user();
$sites = db_all("SELECT id, code, name FROM sites WHERE active = 1 ORDER BY code");
$error = null;

if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $required = array('visitor_name', 'visitor_org', 'visitor_nationality', 'id_document_no', 'site_id', 'visit_from', 'visit_to', 'purpose', 'host_name');
    foreach ($required as $f) {
        if (!isset($_POST[$f]) || trim($_POST[$f]) == '') {
            $error = 'Please complete all required fields.';
        }
    }
    if (!$error && $_POST['visit_to'] < $_POST['visit_from']) {
        $error = 'The end of the visit cannot be before the start.';
    }
    if (!$error) {
        $ref = next_ref('visitor_requests', 'VP');
        $escort = isset($_POST['escort_required']) ? 1 : 0;
        $sql = "INSERT INTO visitor_requests
                (ref, requester_uid, requester_name, visitor_name, visitor_org, visitor_nationality, id_document_no,
                 site_id, visit_from, visit_to, purpose, areas, escort_required, host_name, status, created_at)
                VALUES ('$ref', '" . esc($user['uid']) . "', '" . esc($user['name']) . "',
                 '" . esc($_POST['visitor_name']) . "', '" . esc($_POST['visitor_org']) . "', '" . esc($_POST['visitor_nationality']) . "',
                 '" . esc($_POST['id_document_no']) . "', " . intval($_POST['site_id']) . ",
                 '" . esc($_POST['visit_from']) . "', '" . esc($_POST['visit_to']) . "',
                 '" . esc($_POST['purpose']) . "', '" . esc($_POST['areas']) . "', $escort,
                 '" . esc($_POST['host_name']) . "', 'PENDING', NOW())";
        db_query($sql);
        $id = db_insert_id();
        flash("Visitor pass request $ref submitted to the HQ Security Office.");
        header('Location: visitor_view.php?id=' . $id);
        exit;
    }
}

function old($f, $default = '')
{
    return isset($_POST[$f]) ? h($_POST[$f]) : h($default);
}

$page_title = 'Request a visitor pass';
include __DIR__ . '/inc/header.php';
?>
<h1>Request a visitor pass</h1>
<?php if ($error) { ?><div class="error"><?php echo h($error); ?></div><?php } ?>
<p class="muted">Requests must reach the Security Office at least five working days before the visit (SOP-SEC-014).</p>

<form method="post" action="visitor_new.php" class="std">
  <label>Visitor full name *</label>
  <input type="text" name="visitor_name" value="<?php echo old('visitor_name'); ?>">
  <label>Organisation *</label>
  <input type="text" name="visitor_org" value="<?php echo old('visitor_org'); ?>">
  <label>Nationality *</label>
  <input type="text" name="visitor_nationality" value="<?php echo old('visitor_nationality'); ?>">
  <label>Passport or ID document number *</label>
  <input type="text" name="id_document_no" value="<?php echo old('id_document_no'); ?>">
  <label>Site *</label>
  <select name="site_id">
    <?php foreach ($sites as $s) { ?>
    <option value="<?php echo $s['id']; ?>"><?php echo h($s['code'] . ' - ' . $s['name']); ?></option>
    <?php } ?>
  </select>
  <label>Visit from *</label>
  <input type="date" name="visit_from" value="<?php echo old('visit_from'); ?>">
  <label>Visit to *</label>
  <input type="date" name="visit_to" value="<?php echo old('visit_to'); ?>">
  <label>Purpose of visit *</label>
  <textarea name="purpose"><?php echo old('purpose'); ?></textarea>
  <label>Areas to be accessed</label>
  <input type="text" name="areas" value="<?php echo old('areas'); ?>">
  <label>Host (AJSA staff member) *</label>
  <input type="text" name="host_name" value="<?php echo old('host_name', $user['name']); ?>">
  <label><input type="checkbox" name="escort_required" value="1" checked> Escort required</label>
  <p><input type="submit" value="Submit request"> <a class="btn alt" href="visitors.php">Cancel</a></p>
</form>
<?php include __DIR__ . '/inc/footer.php'; ?>
