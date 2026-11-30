package org.ajsa.cdtr.web;

import javax.servlet.http.HttpSession;

import org.ajsa.cdtr.dao.TravelDao;
import org.ajsa.cdtr.model.SessionUser;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.RequestMapping;

@Controller
public class ApprovalController {

    @Autowired
    private TravelDao travelDao;

    @RequestMapping("/approvals")
    public String approvals(HttpSession session, Model model) {
        SessionUser user = (SessionUser) session.getAttribute("user");
        if (!user.isManager() && !user.isVetting()) {
            throw new Forbidden();
        }
        if (user.isVetting()) {
            model.addAttribute("pending", travelDao.pendingAll());
        } else {
            model.addAttribute("pending", travelDao.pendingForManager(user.getUid()));
        }
        model.addAttribute("recent", travelDao.recentDecisions());
        return "approvals";
    }
}
