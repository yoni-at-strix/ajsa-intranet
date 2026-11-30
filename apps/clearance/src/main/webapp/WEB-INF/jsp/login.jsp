<%@ include file="/WEB-INF/jsp/_header.jspf" %>
<div class="loginbox">
  <h1>Sign in</h1>
  <form method="post" action="${ctx}/login">
    <input type="hidden" name="next" value="<c:out value='${next}'/>">
    <label for="username">Directory username</label>
    <input type="text" id="username" name="username" autofocus>
    <label for="password">Password</label>
    <input type="password" id="password" name="password">
    <p><input type="submit" value="Sign in"></p>
  </form>
  <p class="note">This register holds personal data of agency staff. Access is logged.</p>
</div>
<%@ include file="/WEB-INF/jsp/_footer.jspf" %>
