package Servlet;

import com.nisacasa.parksmart.GestionarParqueadero;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

/** Dashboard — redirige al panel correcto según rol */
@WebServlet(name = "sv_dashboard", urlPatterns = {"/operador/dashboard", "/admin/dashboard"})
public class sv_dashboard extends HttpServlet {

    GestionarParqueadero gestionar;

    @Override
    public void init() throws ServletException {
        gestionar = (GestionarParqueadero)
                getServletContext().getAttribute(GestionarParqueadero.CTX_KEY);
    }

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("totalActivos",   gestionar.getVehiculosActivos());
        request.setAttribute("capacidad",      gestionar.getCapacidadMaxima());
        request.setAttribute("totalHistorial", gestionar.getHistorial().size());
        request.setAttribute("hayEspacio",     gestionar.hayEspacio());

        String uri = request.getRequestURI();
        if (uri.contains("/admin/")) {
            request.getRequestDispatcher("/admin/dashboard.jsp").forward(request, response);
        } else {
            request.getRequestDispatcher("/operador/dashboard.jsp").forward(request, response);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }
}
