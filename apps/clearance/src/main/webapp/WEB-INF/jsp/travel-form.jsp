<%@ include file="/WEB-INF/jsp/_header.jspf" %>
<h1>Notify foreign travel</h1>
<p class="note">Notifications are required at least 14 days before departure (Security Instruction 12). Your line manager decides the notification.</p>

<form method="post" action="${ctx}/travel" enctype="multipart/form-data" class="form">
  <label>Destination country *</label>
  <input type="text" name="country" value="<c:out value='${param.country}'/>">
  <label>City / region *</label>
  <input type="text" name="city" value="<c:out value='${param.city}'/>">
  <label>Departure date *</label>
  <input type="date" name="departOn" value="<c:out value='${param.departOn}'/>">
  <label>Return date *</label>
  <input type="date" name="returnOn" value="<c:out value='${param.returnOn}'/>">
  <label>Type of travel</label>
  <select name="travelType">
    <option value="PRIVATE">Private</option>
    <option value="DUTY">Duty</option>
  </select>
  <label>Purpose *</label>
  <textarea name="purpose"><c:out value="${param.purpose}"/></textarea>
  <label>Foreign contacts expected (names, organisations)</label>
  <textarea name="contacts"><c:out value="${param.contacts}"/></textarea>
  <label>Itinerary or booking confirmation</label>
  <input type="file" name="itinerary">
  <p><input type="submit" value="Submit notification"> <a href="${ctx}/home">Cancel</a></p>
</form>
<%@ include file="/WEB-INF/jsp/_footer.jspf" %>
