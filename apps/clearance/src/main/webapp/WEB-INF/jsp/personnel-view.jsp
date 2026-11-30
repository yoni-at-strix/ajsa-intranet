<%@ include file="/WEB-INF/jsp/_header.jspf" %>
<h1>${person.rank_title} ${person.full_name}</h1>

<table class="detail">
  <tr><th>Service number</th><td>${person.service_number}</td></tr>
  <tr><th>Directory account</th><td>${person.uid}</td></tr>
  <tr><th>Unit</th><td>${person.unit}</td></tr>
  <tr><th>Nationality</th><td>${person.nationality}</td></tr>
  <tr><th>Date of birth</th><td>${person.date_of_birth}</td></tr>
  <tr><th>Passport number</th><td>${person.passport_no}</td></tr>
  <tr><th>E-mail</th><td>${person.email}</td></tr>
  <tr><th>Line manager</th><td>${person.manager_uid}</td></tr>
  <tr><th>Vetting reference</th><td>${person.vetting_ref}</td></tr>
  <tr><th>Granted</th><td>${person.granted_on}</td></tr>
  <tr><th>Last updated</th><td>${person.updated_at} by ${person.updated_by}</td></tr>
</table>

<h2>Clearance</h2>
<form method="post" action="${ctx}/personnel/${person.id}/clearance" class="form">
  <label>Level</label>
  <select name="level">
    <c:forEach var="l" items="${levels}"><option <c:if test="${l == person.level}">selected</c:if>>${l}</option></c:forEach>
  </select>
  <label>Status</label>
  <select name="status">
    <c:forEach var="s" items="${statuses}"><option <c:if test="${s == person.clearance_status}">selected</c:if>>${s}</option></c:forEach>
  </select>
  <label>Expires on</label>
  <input type="date" name="expiresOn" value="${person.expires_on}">
  <label>Vetting notes</label>
  <textarea name="notes">${person.notes}</textarea>
  <p><input type="submit" value="Save clearance record"></p>
</form>

<h2>Travel notifications</h2>
<table class="list">
  <tr><th>Ref</th><th>Destination</th><th>Depart</th><th>Return</th><th>Type</th><th>Status</th></tr>
  <c:forEach var="t" items="${travel}">
  <tr>
    <td><a href="${ctx}/travel/${t.id}">${t.ref}</a></td>
    <td><c:out value="${t.destination_city}"/>, <c:out value="${t.destination_country}"/></td>
    <td>${t.depart_on}</td>
    <td>${t.return_on}</td>
    <td>${t.travel_type}</td>
    <td><span class="status status-${t.status}">${t.status}</span></td>
  </tr>
  </c:forEach>
  <c:if test="${empty travel}"><tr><td colspan="6">No travel notified.</td></tr></c:if>
</table>
<p><a href="${ctx}/personnel">&laquo; Back to register</a></p>
<%@ include file="/WEB-INF/jsp/_footer.jspf" %>
