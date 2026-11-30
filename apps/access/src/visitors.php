<?php
require_once __DIR__ . '/inc/auth.php';
require_login();
$user = current_user();

$q      = isset($_GET['q']) ? trim($_GET['q']) : '';
$status = isset($_GET['status']) ? $_GET['status'] : '';
$site   = isset($_GET['site']) ? $_GET['site'] : '';
$sort   = isset($_GET['sort']) ? $_GET['sort'] : 'visit_from';
$dir    = (isset($_GET['dir']) && $_GET['dir'] == 'asc') ? 'ASC' : 'DESC';

$where = array('1=1');
if (!is_security()) {
    $where[] = "v.requester_uid = '" . esc($user['uid']) . "'";
}
if ($q != '') {
    $where[] = "(v.visitor_name LIKE '%" . esc($q) . "%' OR v.visitor_org LIKE '%" . esc($q) . "%' OR v.ref LIKE '%" . esc($q) . "%')";
}
if ($status != '') {
    $where[] = "v.status = '" . esc($status) . "'";
}
if ($site != '') {
    $where[] = "v.site_id = " . $site;
}

$sql = "SELECT v.*, s.code AS site_code, s.name AS site_name
        FROM visitor_requests v JOIN sites s ON s.id = v.site_id
        WHERE " . implode(' AND ', $where) . "
        ORDER BY " . esc($sort) . " $dir";
$rows = db_all($sql);
$sites = db_all("SELECT id, code, name FROM sites WHERE active = 1 ORDER BY code");

function sort_link($col, $label)
{
    global $sort, $dir, $q, $status, $site;
    $next = ($sort == $col && $dir == 'ASC') ? 'desc' : 'asc';
    $qs = http_build_query(array('q' => $q, 'status' => $status, 'site' => $site, 'sort' => $col, 'dir' => $next));
    return '<a href="visitors.php?' . h($qs) . '">' . $label . '</a>';
}

$page_title = 'Visitor passes';
include __DIR__ . '/inc/header.php';
?>
<h1>Visitor passes</h1>

<form method="get" action="visitors.php" class="filters">
  Search <input type="text" name="q" value="<?php echo h($q); ?>" placeholder="name, organisation or ref">
  Status
  <select name="status">
    <option value="">All</option>
    <?php foreach (array('PENDING', 'APPROVED', 'DENIED') as $s) { ?>
    <option value="<?php echo $s; ?>" <?php if ($status == $s) echo 'selected'; ?>><?php echo ucfirst(strtolower($s)); ?></option>
    <?php } ?>
  </select>
  Site
  <select name="site">
    <option value="">All</option>
    <?php foreach ($sites as $s) { ?>
    <option value="<?php echo $s['id']; ?>" <?php if ($site == $s['id']) echo 'selected'; ?>><?php echo h($s['code']); ?></option>
    <?php } ?>
  </select>
  <input type="submit" value="Filter">
  <a class="btn alt" href="visitor_new.php">New request</a>
</form>

<?php if ($q != '') { ?><p>Results for &quot;<?php echo $q; ?>&quot;: <?php echo count($rows); ?> found.</p><?php } ?>

<table class="list">
  <tr>
    <th><?php echo sort_link('ref', 'Ref'); ?></th>
    <th><?php echo sort_link('visitor_name', 'Visitor'); ?></th>
    <th><?php echo sort_link('visitor_org', 'Organisation'); ?></th>
    <th>Nationality</th>
    <th>Site</th>
    <th><?php echo sort_link('visit_from', 'From'); ?></th>
    <th>To</th>
    <th>Requested by</th>
    <th><?php echo sort_link('status', 'Status'); ?></th>
  </tr>
  <?php foreach ($rows as $r) { ?>
  <tr>
    <td><a href="visitor_view.php?id=<?php echo $r['id']; ?>"><?php echo h($r['ref']); ?></a></td>
    <td><?php echo h($r['visitor_name']); ?></td>
    <td><?php echo h($r['visitor_org']); ?></td>
    <td><?php echo h($r['visitor_nationality']); ?></td>
    <td title="<?php echo h($r['site_name']); ?>"><?php echo h($r['site_code']); ?></td>
    <td><?php echo h($r['visit_from']); ?></td>
    <td><?php echo h($r['visit_to']); ?></td>
    <td><?php echo h($r['requester_name']); ?></td>
    <td><?php echo status_badge($r['status']); ?></td>
  </tr>
  <?php } ?>
  <?php if (!$rows) { ?><tr><td colspan="9">No visitor pass requests found.</td></tr><?php } ?>
</table>
<?php include __DIR__ . '/inc/footer.php'; ?>
