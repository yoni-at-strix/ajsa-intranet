<?php
require_once __DIR__ . '/db.php';

session_start();

function h($s)
{
    return htmlspecialchars($s, ENT_QUOTES, 'UTF-8');
}

function current_user()
{
    return isset($_SESSION['user']) ? $_SESSION['user'] : null;
}

function has_role($role)
{
    $u = current_user();
    return $u && in_array($role, $u['groups']);
}

function is_security()
{
    return has_role('security-officers') || has_role('admins');
}

function require_login()
{
    if (!current_user()) {
        header('Location: ' . BASE_URL . '/login.php?next=' . urlencode($_SERVER['REQUEST_URI']));
        exit;
    }
}

function require_security()
{
    require_login();
    if (!is_security()) {
        http_response_code(403);
        die('You are not authorised to view this page.');
    }
}

function flash($msg = null)
{
    if ($msg !== null) {
        $_SESSION['flash'] = $msg;
        return null;
    }
    $m = isset($_SESSION['flash']) ? $_SESSION['flash'] : null;
    unset($_SESSION['flash']);
    return $m;
}

// Authenticates against the agency directory. Returns the user array or false.
function directory_login($username, $password)
{
    if ($username == '' || $password == '') {
        return false;
    }
    $conn = ldap_connect(LDAP_HOST, 389);
    ldap_set_option($conn, LDAP_OPT_PROTOCOL_VERSION, 3);
    ldap_set_option($conn, LDAP_OPT_REFERRALS, 0);

    if (!@ldap_bind($conn, LDAP_BIND_DN, LDAP_BIND_PASS)) {
        error_log('SASID: directory service bind failed: ' . ldap_error($conn));
        return false;
    }

    $res = ldap_search($conn, LDAP_PEOPLE, '(uid=' . $username . ')', array('uid', 'cn', 'mail', 'ou', 'title', 'employeeNumber'));
    $entries = ldap_get_entries($conn, $res);
    if ($entries['count'] < 1) {
        return false;
    }
    $entry = $entries[0];
    $dn = $entry['dn'];

    if (!@ldap_bind($conn, $dn, $password)) {
        return false;
    }

    // back to the service account to read group membership
    ldap_bind($conn, LDAP_BIND_DN, LDAP_BIND_PASS);
    $groups = array();
    $gres = ldap_search($conn, LDAP_GROUPS, '(uniqueMember=' . $dn . ')', array('cn'));
    $gentries = ldap_get_entries($conn, $gres);
    for ($i = 0; $i < $gentries['count']; $i++) {
        $groups[] = $gentries[$i]['cn'][0];
    }
    ldap_close($conn);

    return array(
        'uid'    => $entry['uid'][0],
        'name'   => $entry['cn'][0],
        'mail'   => isset($entry['mail'][0]) ? $entry['mail'][0] : '',
        'unit'   => isset($entry['ou'][0]) ? $entry['ou'][0] : '',
        'title'  => isset($entry['title'][0]) ? $entry['title'][0] : '',
        'number' => isset($entry['employeenumber'][0]) ? $entry['employeenumber'][0] : '',
        'groups' => $groups,
    );
}

function save_upload($field)
{
    global $ALLOWED_UPLOADS;
    if (!isset($_FILES[$field]) || $_FILES[$field]['error'] == UPLOAD_ERR_NO_FILE) {
        return null;
    }
    if ($_FILES[$field]['error'] != UPLOAD_ERR_OK) {
        die('Upload failed (error ' . $_FILES[$field]['error'] . ')');
    }
    $name = basename($_FILES[$field]['name']);
    $ext = strtolower(pathinfo($name, PATHINFO_EXTENSION));
    if (!in_array($ext, $ALLOWED_UPLOADS)) {
        die('File type not allowed. Allowed types: ' . implode(', ', $ALLOWED_UPLOADS));
    }
    $stored = date('YmdHis') . '_' . preg_replace('/[^A-Za-z0-9._-]/', '_', $name);
    if (!move_uploaded_file($_FILES[$field]['tmp_name'], UPLOAD_DIR . '/' . $stored)) {
        die('Could not store uploaded file.');
    }
    return $stored;
}

function status_badge($status)
{
    $cls = strtolower(str_replace('_', '-', $status));
    return '<span class="badge badge-' . $cls . '">' . h(str_replace('_', ' ', $status)) . '</span>';
}
