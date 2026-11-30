<?php
require_once __DIR__ . '/inc/auth.php';
require_login();
$user = current_user();

$category = isset($_GET['category']) ? $_GET['category'] : '';
$status   = isset($_GET['status']) ? $_GET['status'] : '';

$where = array('1=1');
if (!is_security()) {
    $where[] = "i.reporter_uid = '" . esc($user['uid']) . "'";
}
if ($category != '') {
    $where[] = "i.category = '" . esc($category) . "'";
}
if ($status != '') {
    $where[] = "i.status = '" . esc($status) . "'";
}

$rows = db_all("SELECT i.*, s.code AS site_code FROM incidents i JOIN sites s ON s.id = i.site_id
                WHERE " . implode(' AND ', $where) . " ORDER BY i.created_at DESC");

$page_title = 'Incidents';
include __DIR__ . '/inc/header.php';
?>
<h1>Security incidents</h1>

<form method="get" action="incidents.php" class="filters">
  Category
  <select name="category">
    <option value="">All</option>
    <?php foreach ($INCIDENT_CATEGORIES as $k => $label) { ?>
    <option value="<?php echo $k; ?>" <?php if ($category == $k) echo 'selected'; ?>><?php echo h($label); ?></option>
    <?php } ?>
  </select>
  Status
  <select name="status">
    <option value="">All</option>
    <?php foreach (array('OPEN', 'UNDER_REVIEW', 'CLOSED') as $s) { ?>
    <option value="<?php echo $s; ?>" <?php if ($status == $s) echo 'selected'; ?>><?php echo str_replace('_', ' ', $s); ?></option>
    <?php } ?>
  </select>
  <input type="submit" value="Filter">
  <a class="btn alt" href="incident_new.php">Report an incident</a>
</form>

<table class="list">
  <tr><th>Ref</th><th>Occurred</th><th>Category</th><th>Summary</th><th>Site</th><th>Severity</th><th>Reported by</th><th>Status</th></tr>
  <?php foreach ($rows as $r) { ?>
  <tr>
    <td><a href="incident_view.php?id=<?php echo $r['id']; ?>"><?php echo h($r['ref']); ?></a></td>
    <td><?php echo h($r['occurred_at']); ?></td>
    <td><?php echo h(isset($INCIDENT_CATEGORIES[$r['category']]) ? $INCIDENT_CATEGORIES[$r['category']] : $r['category']); ?></td>
    <td><?php echo h($r['summary']); ?></td>
    <td><?php echo h($r['site_code']); ?></td>
    <td><?php echo h($r['severity']); ?></td>
    <td><?php echo h($r['reporter_name']); ?></td>
    <td><?php echo status_badge($r['status']); ?></td>
  </tr>
  <?php } ?>
  <?php if (!$rows) { ?><tr><td colspan="8">No incidents found.</td></tr><?php } ?>
</table>
<?php include __DIR__ . '/inc/footer.php'; ?>
