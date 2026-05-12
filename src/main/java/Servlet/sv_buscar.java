package Servlet;

import com.nisacasa.parksmart.GestionarParqueadero;
import com.nisacasa.parksmart.Vehiculo;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

/** RF7 — Buscar vehículo por placa */
@WebServlet(name = "sv_buscar", urlPatterns = {"/operador/buscar"})
public class sv_buscar extends HttpServlet {

    GestionarParqueadero gestionar;

    @Override
    public void init() throws ServletException {
        gestionar = (GestionarParqueadero)
                getServletContext().getAttribute(GestionarParqueadero.CTX_KEY);
    }

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/operador/buscar.jsp").forward(request, response);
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
        String placa = request.getParameter("placa");

        if (placa == null || placa.trim().isEmpty()) {
            request.setAttribute("error", "Ingresa una placa para buscar.");
            processRequest(request, response);
            return;
        }

        Vehiculo resultado = gestionar.buscarPorPlaca(placa);

        request.setAttribute("placa", placa.toUpperCase().trim());
        if (resultado != null) {
            request.setAttribute("vehiculo",        resultado);
            request.setAttribute("valorAcumulado",  gestionar.calcularCobro(resultado));
        } else {
            request.setAttribute("noEncontrado", true);
        }
        request.getRequestDispatcher("/operador/buscar.jsp").forward(request, response);
    }
}
