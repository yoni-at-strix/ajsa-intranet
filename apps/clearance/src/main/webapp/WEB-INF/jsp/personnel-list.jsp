<%@ include file="/WEB-INF/jsp/_header.jspf" %>
<h1>Clearance register</h1>

<form method="get" action="${ctx}/personnel" class="filters">
  Name / service no. <input type="text" name="q" value="<c:out value='${q}'/>">
  Unit
  <select name="unit">
    <option value="">All</option>
    <c:forEach var="u" items="${units}"><option <c:if test="${u == unit}">selected</c:if>>${u}</option></c:forEach>
  </select>
  Level
  <select name="level">
    <option value="">All</option>
    <c:forEach var="l" items="${levels}"><option <c:if test="${l == level}">selected</c:if>>${l}</option></c:forEach>
  </select>
  Status
  <select name="status">
    <option value="">All</option>
    <c:forEach var="s" items="${statuses}"><option <c:if test="${s == status}">selected</c:if>>${s}</option></c:forEach>
  </select>
  <input type="submit" value="Search">
  <a href="${ctx}/personnel/export?q=<c:out value='${q}'/>&amp;unit=<c:out value='${unit}'/>&amp;level=<c:out value='${level}'/>&amp;status=<c:out value='${status}'/>">Export CSV</a>
</form>

<c:if test="${not empty q}"><p>Search results for &quot;${q}&quot;</p></c:if>

<table class="list">
  <tr>
    <th><a href="?sort=p.service_number">Service no.</a></th>
    <th><a href="?sort=p.full_name">Name</a></th>
    <th>Rank</th>
    <th><a href="?sort=p.unit">Unit</a></th>
    <th>Nat.</th>
    <th><a href="?sort=c.level">Level</a></th>
    <th>Status</th>
    <th><a href="?sort=c.expires_on">Expires</a></th>
  </tr>
  <c:forEach var="p" items="${rows}">
  <tr>
    <td><a href="${ctx}/personnel/${p.id}">${p.service_number}</a></td>
    <td>${p.full_name}</td>
    <td>${p.rank_title}</td>
    <td>${p.unit}</td>
    <td>${p.nationality}</td>
    <td>${p.level}</td>
    <td><span class="status status-${p.clearance_status}">${p.clearance_status}</span></td>
    <td>${p.expires_on}</td>
  </tr>
  </c:forEach>
  <c:if test="${empty rows}"><tr><td colspan="8">No personnel match the search.</td></tr></c:if>
</table>
<%@ include file="/WEB-INF/jsp/_footer.jspf" %>
