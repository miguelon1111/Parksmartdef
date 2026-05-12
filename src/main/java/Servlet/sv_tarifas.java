package Servlet;

import com.nisacasa.parksmart.GestionarParqueadero;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

/** RF8 — Configurar tarifas del parqueadero (solo ADMIN) */
@WebServlet(name = "sv_tarifas", urlPatterns = {"/admin/tarifas"})
public class sv_tarifas extends HttpServlet {

    GestionarParqueadero gestionar;

    @Override
    public void init() throws ServletException {
        gestionar = (GestionarParqueadero)
                getServletContext().getAttribute(GestionarParqueadero.CTX_KEY);
    }

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("tarifas",   gestionar.getTarifas());
        request.setAttribute("capacidad", gestionar.getCapacidadMaxima());
        request.getRequestDispatcher("/admin/tarifas.jsp").forward(request, response);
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
        try {
            double tCarro       = parseDouble(request.getParameter("tarifa_carro"), 3000);
            double tMoto        = parseDouble(request.getParameter("tarifa_moto"),  1500);
            double tCamioneta   = parseDouble(request.getParameter("tarifa_camioneta"), 4000);
            double minCarro     = parseDouble(request.getParameter("min_carro"),    1500);
            double minMoto      = parseDouble(request.getParameter("min_moto"),     1000);
            double minCamioneta = parseDouble(request.getParameter("min_camioneta"), 2000);
            int    capacidad    = parseInt(request.getParameter("capacidad"), 50);

            gestionar.actualizarTarifas(tCarro, tMoto, tCamioneta,
                    minCarro, minMoto, minCamioneta, capacidad);

            request.setAttribute("exito", "Tarifas actualizadas correctamente.");
        } catch (Exception e) {
            request.setAttribute("error", "Error al actualizar tarifas: " + e.getMessage());
        }
        processRequest(request, response);
    }

    private double parseDouble(String s, double def) {
        try { return Double.parseDouble(s); } catch (Exception e) { return def; }
    }
    private int parseInt(String s, int def) {
        try { return Integer.parseInt(s); } catch (Exception e) { return def; }
    }
}
