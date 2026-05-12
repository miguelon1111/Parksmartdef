package com.nisacasa.parksmart;

import javax.servlet.*;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * Filtro de autenticación y autorización.
 *  - /operador/*  → requiere sesión con cualquier rol
 *  - /admin/*     → requiere sesión con rol ADMIN
 * Sin @WebFilter — registrado solo en web.xml para evitar doble-registro.
 */
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest  req  = (HttpServletRequest)  request;
        HttpServletResponse resp = (HttpServletResponse) response;
        HttpSession session = req.getSession(false);

        Usuario usuario = (session != null) ? (Usuario) session.getAttribute("usuario") : null;

        if (usuario == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String uri     = req.getRequestURI();
        String ctxPath = req.getContextPath();
        if (uri.startsWith(ctxPath + "/admin/") && !usuario.isAdmin()) {
            resp.sendRedirect(ctxPath + "/operador/dashboard");
            return;
        }

        chain.doFilter(request, response);
    }

    @Override public void init(FilterConfig fc) {}
    @Override public void destroy() {}
}
