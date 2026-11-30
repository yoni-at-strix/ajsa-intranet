package org.ajsa.cdtr.web;

import java.util.Map;

import javax.servlet.http.HttpSession;

import org.ajsa.cdtr.dao.PersonnelDao;
import org.ajsa.cdtr.model.SessionUser;
import org.ajsa.cdtr.service.DirectoryService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;

@Controller
public class LoginController {

    @Autowired
    private DirectoryService directory;

    @Autowired
    private PersonnelDao personnelDao;

    @RequestMapping(value = "/login", method = RequestMethod.GET)
    public String form(@RequestParam(value = "next", required = false) String next, Model model) {
        model.addAttribute("next", next);
        return "login";
    }

    @RequestMapping(value = "/login", method = RequestMethod.POST)
    public String login(@RequestParam("username") String username,
                        @RequestParam("password") String password,
                        @RequestParam(value = "next", required = false) String next,
                        HttpSession session, Model model) {
        SessionUser user = directory.authenticate(username, password);
        if (user == null) {
            model.addAttribute("error", "Sign-in failed for " + username + ". Check your directory username and password.");
            model.addAttribute("next", next);
            return "login";
        }
        Map<String, Object> person = personnelDao.findByUid(user.getUid());
        if (person != null) {
            user.setPersonnelId(((Number) person.get("id")).intValue());
        }
        session.setAttribute("user", user);
        if (next != null && !next.isEmpty()) {
            return "redirect:" + next;
        }
        return "redirect:/home";
    }

    @RequestMapping("/logout")
    public String logout(HttpSession session) {
        session.invalidate();
        return "redirect:/login";
    }

    @RequestMapping("/")
    public String root() {
        return "redirect:/home";
    }
}
