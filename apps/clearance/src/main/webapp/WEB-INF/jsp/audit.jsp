<%@ include file="/WEB-INF/jsp/_header.jspf" %>
<h1>Audit log (last 25 entries)</h1>
<table class="list">
  <tr><th>When</th><th>Actor</th><th>Action</th><th>Detail</th></tr>
  <c:forEach var="e" items="${entries}">
  <tr>
    <td>${e.at}</td>
    <td>${e.actor}</td>
    <td>${e.action}</td>
    <td>${e.detail}</td>
  </tr>
  </c:forEach>
</table>
<%@ include file="/WEB-INF/jsp/_footer.jspf" %>
