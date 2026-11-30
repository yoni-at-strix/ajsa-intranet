<?php
require_once __DIR__ . '/inc/auth.php';

$error = null;
$next = isset($_REQUEST['next']) ? $_REQUEST['next'] : BASE_URL . '/index.php';

if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $username = trim($_POST['username']);
    $password = $_POST['password'];
    $user = directory_login($username, $password);
    if ($user) {
        $_SESSION['user'] = $user;
        header('Location: ' . $next);
        exit;
    }
    $error = 'Sign-in failed for ' . $username . '. Check your directory username and password.';
}

$page_title = 'Sign in';
include __DIR__ . '/inc/header.php';
?>
<div class="loginbox">
  <h1>Sign in</h1>
  <?php if ($error) { ?><div class="error"><?php echo h($error); ?></div><?php } ?>
  <form method="post" action="login.php" class="std">
    <input type="hidden" name="next" value="<?php echo h($next); ?>">
    <label for="username">Directory username</label>
    <input type="text" id="username" name="username" autofocus>
    <label for="password">Password</label>
    <input type="password" id="password" name="password">
    <p><input type="submit" value="Sign in"></p>
  </form>
  <p class="muted">Use the same account as your workstation. Password resets: ICT Service Desk, ext. 4400.</p>
</div>
<?php include __DIR__ . '/inc/footer.php'; ?>
