package Servlet;

import com.nisacasa.parksmart.GestionarParqueadero;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

/** RF6 — Consultar historial de salidas (listarAtras: cola → cabeza, más recientes primero) */
@WebServlet(name = "sv_historial", urlPatterns = {"/operador/historial", "/admin/historial"})
public class sv_historial extends HttpServlet {

    GestionarParqueadero gestionar;

    @Override
    public void init() throws ServletException {
        gestionar = (GestionarParqueadero)
                getServletContext().getAttribute(GestionarParqueadero.CTX_KEY);
    }

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("historial",      gestionar.listarRecientes());
        request.setAttribute("totalHistorial", gestionar.getHistorial().size());
        request.getRequestDispatcher("/operador/historial.jsp").forward(request, response);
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
