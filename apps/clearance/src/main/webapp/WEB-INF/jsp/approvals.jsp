<%@ include file="/WEB-INF/jsp/_header.jspf" %>
<h1>Travel notifications awaiting decision</h1>

<table class="list">
  <tr><th>Ref</th><th>Traveller</th><th>Unit</th><th>Destination</th><th>Depart</th><th>Return</th><th>Type</th><th>Submitted</th></tr>
  <c:forEach var="t" items="${pending}">
  <tr>
    <td><a href="${ctx}/travel/${t.id}">${t.ref}</a></td>
    <td>${t.rank_title} ${t.full_name}</td>
    <td>${t.unit}</td>
    <td><c:out value="${t.destination_city}"/>, <c:out value="${t.destination_country}"/></td>
    <td>${t.depart_on}</td>
    <td>${t.return_on}</td>
    <td>${t.travel_type}</td>
    <td>${t.submitted_at}</td>
  </tr>
  </c:forEach>
  <c:if test="${empty pending}"><tr><td colspan="8">Nothing awaiting your decision.</td></tr></c:if>
</table>

<h2>Recent decisions</h2>
<table class="list">
  <tr><th>Ref</th><th>Traveller</th><th>Destination</th><th>Decision</th><th>By</th><th>On</th></tr>
  <c:forEach var="t" items="${recent}">
  <tr>
    <td><a href="${ctx}/travel/${t.id}">${t.ref}</a></td>
    <td>${t.rank_title} ${t.full_name}</td>
    <td><c:out value="${t.destination_country}"/></td>
    <td><span class="status status-${t.status}">${t.status}</span></td>
    <td>${t.decided_by}</td>
    <td>${t.decided_at}</td>
  </tr>
  </c:forEach>
</table>
<%@ include file="/WEB-INF/jsp/_footer.jspf" %>
