package org.ajsa.cdtr.ws;

import java.io.IOException;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletContext;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.xml.bind.DatatypeConverter;

import org.ajsa.cdtr.service.DirectoryService;
import org.springframework.web.context.support.WebApplicationContextUtils;

/** HTTP Basic sign-in with a directory service account for the web service endpoints. */
public class ServiceAuthFilter implements Filter {

    private ServletContext servletContext;

    public void init(FilterConfig config) throws ServletException {
        this.servletContext = config.getServletContext();
    }

    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain) throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        // The service description is published for integrators.
        if ("GET".equals(request.getMethod())) {
            chain.doFilter(req, res);
            return;
        }

        String header = request.getHeader("Authorization");
        if (header != null && header.startsWith("Basic ")) {
            String decoded = new String(DatatypeConverter.parseBase64Binary(header.substring(6)), "UTF-8");
            int colon = decoded.indexOf(':');
            if (colon > 0) {
                DirectoryService directory = WebApplicationContextUtils
                        .getRequiredWebApplicationContext(servletContext).getBean(DirectoryService.class);
                if (directory.authenticateService(decoded.substring(0, colon), decoded.substring(colon + 1))) {
                    chain.doFilter(req, res);
                    return;
                }
            }
        }
        response.setHeader("WWW-Authenticate", "Basic realm=\"AJSA CDTR services\"");
        response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
    }

    public void destroy() {
    }
}
