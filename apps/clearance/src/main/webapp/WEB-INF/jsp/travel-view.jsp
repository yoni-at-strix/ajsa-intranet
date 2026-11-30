<%@ include file="/WEB-INF/jsp/_header.jspf" %>
<h1>Travel notification ${t.ref} <span class="status status-${t.status}">${t.status}</span></h1>

<table class="detail">
  <tr><th>Traveller</th><td>${t.rank_title} ${t.full_name} (${t.service_number})</td></tr>
  <tr><th>Unit</th><td>${t.unit}</td></tr>
  <tr><th>Destination</th><td>${t.destination_city}, ${t.destination_country}</td></tr>
  <tr><th>Dates</th><td>${t.depart_on} to ${t.return_on}</td></tr>
  <tr><th>Type</th><td>${t.travel_type}</td></tr>
  <tr><th>Purpose</th><td>${t.purpose}</td></tr>
  <tr><th>Foreign contacts</th><td>${t.foreign_contacts}</td></tr>
  <tr><th>Itinerary</th>
      <td>
        <c:choose>
          <c:when test="${not empty t.attachment_name}"><a href="${ctx}/travel/${t.id}/itinerary"><c:out value="${t.attachment_name}"/></a></c:when>
          <c:otherwise>None attached</c:otherwise>
        </c:choose>
      </td></tr>
  <tr><th>Submitted</th><td>${t.submitted_at}</td></tr>
  <c:if test="${not empty t.decided_by}">
  <tr><th>Decision</th><td>${t.status} by ${t.decided_by} on ${t.decided_at}</td></tr>
  <tr><th>Comment</th><td>${t.decision_comment}</td></tr>
  </c:if>
</table>

<c:if test="${canDecide}">
<h2>Decision</h2>
<form method="post" action="${ctx}/travel/${t.id}/decision" class="form">
  <label>Comment / conditions</label>
  <textarea name="comment"></textarea>
  <p>
    <button type="submit" name="decision" value="approve">Approve</button>
    <button type="submit" name="decision" value="reject" class="reject">Reject</button>
  </p>
</form>
</c:if>

<p><a href="${ctx}/home">&laquo; Back</a></p>
<%@ include file="/WEB-INF/jsp/_footer.jspf" %>
