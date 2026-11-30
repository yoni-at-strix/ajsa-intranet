package org.ajsa.cdtr.web;

import javax.servlet.http.HttpSession;

import org.ajsa.cdtr.dao.PersonnelDao;
import org.ajsa.cdtr.dao.TravelDao;
import org.ajsa.cdtr.model.SessionUser;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.RequestMapping;

@Controller
public class HomeController {

    @Autowired
    private PersonnelDao personnelDao;

    @Autowired
    private TravelDao travelDao;

    @RequestMapping("/home")
    public String home(HttpSession session, Model model) {
        SessionUser user = (SessionUser) session.getAttribute("user");
        if (user.getPersonnelId() != null) {
            model.addAttribute("person", personnelDao.findById(user.getPersonnelId()));
            model.addAttribute("travel", travelDao.forPersonnel(user.getPersonnelId()));
        }
        if (user.isVetting()) {
            model.addAttribute("pendingCount", travelDao.pendingAll().size());
        } else if (user.isManager()) {
            model.addAttribute("pendingCount", travelDao.pendingForManager(user.getUid()).size());
        }
        return "home";
    }
}
