package org.ajsa.cdtr.ws;

import java.sql.Date;
import java.util.Map;

import javax.annotation.Resource;
import javax.jws.WebMethod;
import javax.jws.WebParam;
import javax.jws.WebService;
import javax.servlet.ServletContext;
import javax.xml.ws.WebServiceContext;
import javax.xml.ws.handler.MessageContext;

import org.ajsa.cdtr.dao.PersonnelDao;
import org.apache.log4j.Logger;
import org.springframework.web.context.support.WebApplicationContextUtils;

/**
 * Personnel lookup for other agency systems (first consumer: Exercise Logistics Portal).
 * Callers sign in with a service account, see ServiceAuthFilter.
 */
@WebService(serviceName = "PersonnelService", portName = "PersonnelPort",
            targetNamespace = "http://cdtr.ajsa.int/personnel")
public class PersonnelServiceImpl {

    private static final Logger log = Logger.getLogger(PersonnelServiceImpl.class);

    @Resource
    private WebServiceContext context;

    private PersonnelDao dao() {
        ServletContext sc = (ServletContext) context.getMessageContext().get(MessageContext.SERVLET_CONTEXT);
        return WebApplicationContextUtils.getRequiredWebApplicationContext(sc).getBean(PersonnelDao.class);
    }

    @WebMethod(operationName = "GetPersonnelRecord")
    public PersonnelRecord getPersonnelRecord(@WebParam(name = "staffId") String staffId) {
        PersonnelRecord rec = new PersonnelRecord();
        rec.staffId = staffId;
        Map<String, Object> row = dao().findByUid(staffId);
        if (row == null) {
            log.info("GetPersonnelRecord: no record for " + staffId);
            rec.found = false;
            return rec;
        }
        rec.found = true;
        rec.serviceNumber = (String) row.get("service_number");
        rec.fullName = (String) row.get("full_name");
        rec.rank = (String) row.get("rank_title");
        rec.unit = (String) row.get("unit");
        rec.nationality = (String) row.get("nationality");
        rec.email = (String) row.get("email");
        rec.clearanceLevel = (String) row.get("level");
        rec.clearanceStatus = (String) row.get("clearance_status");
        Date expires = (Date) row.get("expires_on");
        rec.clearanceExpires = expires == null ? null : expires.toString();
        rec.clearanceValid = "ACTIVE".equals(rec.clearanceStatus)
                && expires != null && !expires.before(new java.util.Date());
        return rec;
    }
}
