package Servlet;

import com.nisacasa.parksmart.GestionarParqueadero;
import com.nisacasa.parksmart.Usuario;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

/** Registro público — crea cuentas de OPERADOR sin sesión activa */
@WebServlet(name = "sv_registro", urlPatterns = {"/registro"})
public class sv_registro extends HttpServlet {

    GestionarParqueadero gestionar;

    @Override
    public void init() throws ServletException {
        gestionar = (GestionarParqueadero)
                getServletContext().getAttribute(GestionarParqueadero.CTX_KEY);
    }

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/registro.jsp").forward(request, response);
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
        String username  = request.getParameter("username");
        String nombre    = request.getParameter("nombre");
        String password  = request.getParameter("password");
        String password2 = request.getParameter("password2");

        if (username == null || username.trim().length() < 3) {
            request.setAttribute("error", "El usuario debe tener al menos 3 caracteres.");
            request.getRequestDispatcher("/registro.jsp").forward(request, response);
            return;
        }
        if (nombre == null || nombre.trim().isEmpty()) {
            request.setAttribute("error", "El nombre completo es obligatorio.");
            request.getRequestDispatcher("/registro.jsp").forward(request, response);
            return;
        }
        if (password == null || password.length() < 4) {
            request.setAttribute("error", "La contraseña debe tener al menos 4 caracteres.");
            request.getRequestDispatcher("/registro.jsp").forward(request, response);
            return;
        }
        if (!password.equals(password2)) {
            request.setAttribute("error", "Las contraseñas no coinciden.");
            request.getRequestDispatcher("/registro.jsp").forward(request, response);
            return;
        }

        boolean creado = gestionar.crearUsuario(username.trim(), password,
                Usuario.Rol.OPERADOR, nombre.trim());

        if (!creado) {
            request.setAttribute("error", "El usuario '" + username.trim() + "' ya existe. Elige otro.");
            request.getRequestDispatcher("/registro.jsp").forward(request, response);
            return;
        }

        Usuario nuevo = gestionar.autenticar(username.trim(), password);
        if (nuevo != null) {
            HttpSession session = request.getSession(true);
            session.setMaxInactiveInterval(-1);
            session.setAttribute("usuario", nuevo);
            response.sendRedirect(request.getContextPath() + "/operador/dashboard");
        } else {
            response.sendRedirect(request.getContextPath() + "/login?registrado=1");
        }
    }
}
