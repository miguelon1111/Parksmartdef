package Servlet;

import com.nisacasa.parksmart.GestionarParqueadero;
import com.nisacasa.parksmart.Usuario;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

/** RF10+ — Gestión de usuarios (crear, listar, eliminar) — solo ADMIN */
@WebServlet(name = "sv_usuarios", urlPatterns = {"/admin/usuarios"})
public class sv_usuarios extends HttpServlet {

    GestionarParqueadero gestionar;

    @Override
    public void init() throws ServletException {
        gestionar = (GestionarParqueadero)
                getServletContext().getAttribute(GestionarParqueadero.CTX_KEY);
    }

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("usuarios", gestionar.listarUsuarios());
        request.getRequestDispatcher("/admin/usuarios.jsp").forward(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String accion = request.getParameter("accion");

        HttpSession session = request.getSession(false);
        Usuario usuarioActual = (session != null) ? (Usuario) session.getAttribute("usuario") : null;

        if ("crear".equals(accion)) {
            String username  = request.getParameter("username");
            String password  = request.getParameter("password");
            String password2 = request.getParameter("password2");
            String rolStr    = request.getParameter("rol");
            String nombre    = request.getParameter("nombre");

            if (username == null || username.trim().isEmpty()) {
                request.setAttribute("error", "El nombre de usuario es obligatorio.");
            } else if (password == null || password.length() < 4) {
                request.setAttribute("error", "La contraseña debe tener al menos 4 caracteres.");
            } else if (!password.equals(password2)) {
                request.setAttribute("error", "Las contraseñas no coinciden.");
            } else {
                Usuario.Rol rol;
                try { rol = Usuario.Rol.valueOf(rolStr); } catch (Exception e) { rol = Usuario.Rol.OPERADOR; }
                boolean creado = gestionar.crearUsuario(username, password, rol, nombre);
                if (creado) {
                    request.setAttribute("exito", "Usuario '" + username + "' creado correctamente.");
                } else {
                    request.setAttribute("error", "El usuario '" + username + "' ya existe.");
                }
            }

        } else if ("eliminar".equals(accion)) {
            String username = request.getParameter("username");
            if (usuarioActual != null && usuarioActual.getUsername().equals(username)) {
                request.setAttribute("error", "No puedes eliminar tu propia cuenta.");
            } else {
                boolean eliminado = gestionar.eliminarUsuario(username);
                if (eliminado) {
                    request.setAttribute("exito", "Usuario eliminado.");
                } else {
                    request.setAttribute("error", "No se encontró el usuario.");
                }
            }
        }

        processRequest(request, response);
    }
}
