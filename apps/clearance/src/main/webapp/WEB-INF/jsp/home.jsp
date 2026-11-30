<%@ include file="/WEB-INF/jsp/_header.jspf" %>
<h1>My record</h1>

<c:if test="${not empty pendingCount and pendingCount > 0}">
  <div class="message">You have ${pendingCount} travel notification(s) awaiting decision. <a href="${ctx}/approvals">Open approvals</a></div>
</c:if>

<c:choose>
<c:when test="${empty person}">
  <p>No personnel record is linked to your directory account. Contact the Vetting Section.</p>
</c:when>
<c:otherwise>
<h2>Personnel security clearance</h2>
<table class="detail">
  <tr><th>Name</th><td>${person.rank_title} ${person.full_name}</td></tr>
  <tr><th>Service number</th><td>${person.service_number}</td></tr>
  <tr><th>Unit</th><td>${person.unit}</td></tr>
  <tr><th>Clearance level</th><td><strong>${person.level}</strong></td></tr>
  <tr><th>Status</th><td><span class="status status-${person.clearance_status}">${person.clearance_status}</span></td></tr>
  <tr><th>Granted</th><td>${person.granted_on}</td></tr>
  <tr><th>Expires</th><td>${person.expires_on}</td></tr>
  <tr><th>Vetting reference</th><td>${person.vetting_ref}</td></tr>
</table>

<h2>My travel notifications</h2>
<p><a class="button" href="${ctx}/travel/new">Notify foreign travel</a></p>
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
</c:otherwise>
</c:choose>
<%@ include file="/WEB-INF/jsp/_footer.jspf" %>
