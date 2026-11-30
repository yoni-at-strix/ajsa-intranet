package org.ajsa.cdtr.web;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import java.util.Map;

import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import org.ajsa.cdtr.dao.PersonnelDao;
import org.ajsa.cdtr.dao.TravelDao;
import org.ajsa.cdtr.model.SessionUser;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

/** Clearance register screens for the Vetting Section. */
@Controller
@RequestMapping("/personnel")
public class PersonnelController {

    private static final String[] LEVELS = {"AJSA RESTRICTED", "AJSA CONFIDENTIAL", "AJSA SECRET"};
    private static final String[] STATUSES = {"ACTIVE", "EXPIRED", "SUSPENDED", "WITHDRAWN"};

    @Autowired
    private PersonnelDao personnelDao;

    @Autowired
    private TravelDao travelDao;

    private SessionUser vetting(HttpSession session) {
        SessionUser user = (SessionUser) session.getAttribute("user");
        if (!user.isVetting()) {
            throw new Forbidden();
        }
        return user;
    }

    @RequestMapping(method = RequestMethod.GET)
    public String list(@RequestParam(value = "q", required = false) String q,
                       @RequestParam(value = "unit", required = false) String unit,
                       @RequestParam(value = "level", required = false) String level,
                       @RequestParam(value = "status", required = false) String status,
                       @RequestParam(value = "sort", required = false) String sort,
                       HttpSession session, Model model) {
        vetting(session);
        model.addAttribute("rows", personnelDao.search(q, unit, level, status, sort));
        model.addAttribute("units", personnelDao.units());
        model.addAttribute("levels", LEVELS);
        model.addAttribute("statuses", STATUSES);
        model.addAttribute("q", q);
        model.addAttribute("unit", unit);
        model.addAttribute("level", level);
        model.addAttribute("status", status);
        return "personnel-list";
    }

    @RequestMapping(value = "/export", method = RequestMethod.GET)
    public void export(@RequestParam(value = "q", required = false) String q,
                       @RequestParam(value = "unit", required = false) String unit,
                       @RequestParam(value = "level", required = false) String level,
                       @RequestParam(value = "status", required = false) String status,
                       HttpSession session, HttpServletResponse response) throws IOException {
        SessionUser user = vetting(session);
        List<Map<String, Object>> rows = personnelDao.search(q, unit, level, status, null);
        personnelDao.audit(user.getUid(), "REGISTER_EXPORT", "rows=" + rows.size());
        response.setContentType("text/csv; charset=UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename=\"clearance-register.csv\"");
        PrintWriter out = response.getWriter();
        out.println("service_number,name,rank,unit,nationality,level,status,granted_on,expires_on,vetting_ref");
        for (Map<String, Object> r : rows) {
            out.println(r.get("service_number") + "," + r.get("full_name") + "," + r.get("rank_title") + ","
                    + r.get("unit") + "," + r.get("nationality") + "," + r.get("level") + "," + r.get("clearance_status") + ","
                    + r.get("granted_on") + "," + r.get("expires_on") + "," + r.get("vetting_ref"));
        }
    }

    @RequestMapping(value = "/{id}", method = RequestMethod.GET)
    public String view(@PathVariable("id") int id, HttpSession session, Model model) {
        vetting(session);
        Map<String, Object> person = personnelDao.findById(id);
        if (person == null) {
            throw new NotFound();
        }
        model.addAttribute("person", person);
        model.addAttribute("travel", travelDao.forPersonnel(id));
        model.addAttribute("levels", LEVELS);
        model.addAttribute("statuses", STATUSES);
        return "personnel-view";
    }

    @RequestMapping(value = "/{id}/clearance", method = RequestMethod.POST)
    public String update(@PathVariable("id") int id,
                         @RequestParam("level") String level,
                         @RequestParam("expiresOn") String expiresOn,
                         @RequestParam("status") String status,
                         @RequestParam(value = "notes", required = false) String notes,
                         HttpSession session, RedirectAttributes flash) {
        SessionUser user = vetting(session);
        personnelDao.updateClearance(id, level, expiresOn, status, notes, user.getUid());
        personnelDao.audit(user.getUid(), "CLEARANCE_UPDATE", "personnel=" + id + " status=" + status + " level=" + level);
        flash.addFlashAttribute("message", "Clearance record updated.");
        return "redirect:/personnel/" + id;
    }

    @RequestMapping(value = "/audit", method = RequestMethod.GET)
    public String audit(HttpSession session, Model model) {
        vetting(session);
        model.addAttribute("entries", personnelDao.recentAudit());
        return "audit";
    }
}
