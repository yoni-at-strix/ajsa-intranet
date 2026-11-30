package org.ajsa.cdtr.service;

import java.util.Hashtable;

import javax.naming.AuthenticationException;
import javax.naming.Context;
import javax.naming.NamingEnumeration;
import javax.naming.NamingException;
import javax.naming.directory.Attribute;
import javax.naming.directory.Attributes;
import javax.naming.directory.DirContext;
import javax.naming.directory.InitialDirContext;
import javax.naming.directory.SearchControls;
import javax.naming.directory.SearchResult;

import org.ajsa.cdtr.model.SessionUser;
import org.apache.log4j.Logger;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

/** Sign-in against the agency directory (OpenLDAP). */
@Service
public class DirectoryService {

    private static final Logger log = Logger.getLogger(DirectoryService.class);

    private static final String BASE = "dc=ajsa,dc=int";
    private static final String PEOPLE = "ou=people," + BASE;
    private static final String GROUPS = "ou=groups," + BASE;
    private static final String SERVICES = "ou=services," + BASE;

    @Value("${CDTR_LDAP_URL}")
    private String url;

    @Value("${CDTR_LDAP_BIND_DN}")
    private String bindDn;

    @Value("${CDTR_LDAP_BIND_PASSWORD}")
    private String bindPassword;

    private DirContext connect(String dn, String password) throws NamingException {
        Hashtable<String, String> env = new Hashtable<String, String>();
        env.put(Context.INITIAL_CONTEXT_FACTORY, "com.sun.jndi.ldap.LdapCtxFactory");
        env.put(Context.PROVIDER_URL, url);
        env.put(Context.SECURITY_AUTHENTICATION, "simple");
        env.put(Context.SECURITY_PRINCIPAL, dn);
        env.put(Context.SECURITY_CREDENTIALS, password);
        env.put("com.sun.jndi.ldap.connect.timeout", "5000");
        return new InitialDirContext(env);
    }

    public SessionUser authenticate(String username, String password) {
        if (username == null || password == null || username.trim().isEmpty() || password.isEmpty()) {
            return null;
        }
        DirContext ctx = null;
        try {
            ctx = connect(bindDn, bindPassword);
            SearchControls sc = new SearchControls();
            sc.setSearchScope(SearchControls.SUBTREE_SCOPE);

            NamingEnumeration<SearchResult> people = ctx.search(PEOPLE, "(uid=" + username.trim() + ")", sc);
            if (!people.hasMore()) {
                log.info("Sign-in failed, unknown user " + username);
                return null;
            }
            SearchResult entry = people.next();
            String dn = entry.getNameInNamespace();
            Attributes attrs = entry.getAttributes();

            try {
                connect(dn, password).close();
            } catch (AuthenticationException e) {
                log.info("Sign-in failed, bad password for " + username);
                return null;
            }

            SessionUser user = new SessionUser();
            user.setDn(dn);
            user.setUid(value(attrs, "uid"));
            user.setFullName(value(attrs, "cn"));
            user.setTitle(value(attrs, "title"));
            user.setUnit(value(attrs, "ou"));

            NamingEnumeration<SearchResult> groups = ctx.search(GROUPS, "(uniqueMember=" + dn + ")", sc);
            while (groups.hasMore()) {
                user.getGroups().add(value(groups.next().getAttributes(), "cn"));
            }
            log.info("Sign-in " + user.getUid() + " groups=" + user.getGroups());
            return user;
        } catch (NamingException e) {
            log.error("Directory error during sign-in of " + username, e);
            return null;
        } finally {
            close(ctx);
        }
    }

    /** Used by the web service endpoint for calling systems. */
    public boolean authenticateService(String account, String password) {
        if (account == null || password == null || account.isEmpty() || password.isEmpty()) {
            return false;
        }
        try {
            connect("uid=" + account + "," + SERVICES, password).close();
            return true;
        } catch (NamingException e) {
            log.warn("Service account sign-in failed for " + account + ": " + e.getMessage());
            return false;
        }
    }

    private static String value(Attributes attrs, String name) throws NamingException {
        Attribute a = attrs.get(name);
        return a == null ? "" : String.valueOf(a.get());
    }

    private static void close(DirContext ctx) {
        if (ctx != null) {
            try {
                ctx.close();
            } catch (NamingException ignored) {
                // nothing to do
            }
        }
    }
}
