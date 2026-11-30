package org.ajsa.cdtr.web;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.Map;

import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import org.ajsa.cdtr.dao.PersonnelDao;
import org.ajsa.cdtr.dao.TravelDao;
import org.ajsa.cdtr.model.SessionUser;
import org.apache.commons.io.IOUtils;
import org.apache.log4j.Logger;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller
@RequestMapping("/travel")
public class TravelController {

    private static final Logger log = Logger.getLogger(TravelController.class);

    @Autowired
    private TravelDao travelDao;

    @Autowired
    private PersonnelDao personnelDao;

    @Value("${CDTR_UPLOAD_DIR}")
    private String uploadDir;

    @RequestMapping(value = "/new", method = RequestMethod.GET)
    public String form() {
        return "travel-form";
    }

    @RequestMapping(method = RequestMethod.POST)
    public String submit(@RequestParam("country") String country,
                         @RequestParam("city") String city,
                         @RequestParam("departOn") String departOn,
                         @RequestParam("returnOn") String returnOn,
                         @RequestParam("travelType") String travelType,
                         @RequestParam("purpose") String purpose,
                         @RequestParam(value = "contacts", required = false) String contacts,
                         @RequestParam(value = "itinerary", required = false) MultipartFile itinerary,
                         HttpSession session, Model model, RedirectAttributes flash) throws IOException {
        SessionUser user = (SessionUser) session.getAttribute("user");
        if (user.getPersonnelId() == null) {
            throw new Forbidden();
        }
        if (country.trim().isEmpty() || city.trim().isEmpty() || departOn.isEmpty() || returnOn.isEmpty() || purpose.trim().isEmpty()) {
            model.addAttribute("error", "Destination, dates and purpose are required.");
            return "travel-form";
        }
        if (returnOn.compareTo(departOn) < 0) {
            model.addAttribute("error", "The return date cannot be before the departure date.");
            return "travel-form";
        }

        String ref = travelDao.nextRef();
        String attachmentName = null;
        String attachmentPath = null;
        if (itinerary != null && !itinerary.isEmpty()) {
            attachmentName = itinerary.getOriginalFilename();
            File target = new File(uploadDir, ref + "_" + attachmentName);
            itinerary.transferTo(target);
            attachmentPath = target.getPath();
            log.info("Stored itinerary for " + ref + " at " + attachmentPath);
        }

        int id = travelDao.insert(ref, user.getPersonnelId(), country, city, departOn, returnOn, travelType,
                purpose, contacts, attachmentName, attachmentPath);
        personnelDao.audit(user.getUid(), "TRAVEL_SUBMIT", "ref=" + ref + " destination=" + country);
        flash.addFlashAttribute("message", "Travel notification " + ref + " submitted to your line manager.");
        return "redirect:/travel/" + id;
    }

    @RequestMapping(value = "/{id}", method = RequestMethod.GET)
    public String view(@PathVariable("id") int id, HttpSession session, Model model) {
        SessionUser user = (SessionUser) session.getAttribute("user");
        Map<String, Object> t = load(id, user);
        model.addAttribute("t", t);
        model.addAttribute("canDecide", "PENDING".equals(t.get("status")) && canDecide(t, user));
        return "travel-view";
    }

    @RequestMapping(value = "/{id}/itinerary", method = RequestMethod.GET)
    public void itinerary(@PathVariable("id") int id, HttpSession session, HttpServletResponse response) throws IOException {
        SessionUser user = (SessionUser) session.getAttribute("user");
        Map<String, Object> t = load(id, user);
        if (t.get("attachment_path") == null) {
            throw new NotFound();
        }
        File file = new File((String) t.get("attachment_path"));
        response.setContentType("application/octet-stream");
        response.setHeader("Content-Disposition", "attachment; filename=\"" + t.get("attachment_name") + "\"");
        InputStream in = new FileInputStream(file);
        try {
            IOUtils.copy(in, response.getOutputStream());
        } finally {
            in.close();
        }
    }

    @RequestMapping(value = "/{id}/decision", method = RequestMethod.POST)
    public String decide(@PathVariable("id") int id,
                         @RequestParam("decision") String decision,
                         @RequestParam(value = "comment", required = false) String comment,
                         HttpSession session, RedirectAttributes flash) {
        SessionUser user = (SessionUser) session.getAttribute("user");
        Map<String, Object> t = load(id, user);
        if (!canDecide(t, user)) {
            throw new Forbidden();
        }
        String status = "approve".equals(decision) ? "APPROVED" : "REJECTED";
        travelDao.decide(id, status, user.getUid(), comment);
        personnelDao.audit(user.getUid(), "TRAVEL_DECISION", "ref=" + t.get("ref") + " decision=" + status);
        flash.addFlashAttribute("message", "Notification " + t.get("ref") + " " + status.toLowerCase() + ".");
        return "redirect:/approvals";
    }

    private Map<String, Object> load(int id, SessionUser user) {
        Map<String, Object> t = travelDao.findById(id);
        if (t == null) {
            throw new NotFound();
        }
        boolean owner = user.getUid().equals(t.get("uid"));
        if (!owner && !user.isManager() && !user.isVetting()) {
            throw new Forbidden();
        }
        return t;
    }

    private boolean canDecide(Map<String, Object> t, SessionUser user) {
        return user.isVetting() || (user.isManager() && user.getUid().equals(t.get("manager_uid")));
    }
}
