package Servlet;

import com.nisacasa.parksmart.GestionarParqueadero;
import com.nisacasa.parksmart.Vehiculo;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

/** RF1 — Ingreso normal (insertarAlFinal) | RF2 — Ingreso prioritario (insertarAlInicio) */
@WebServlet(name = "sv_ingreso", urlPatterns = {"/operador/vehiculo"})
public class sv_ingreso extends HttpServlet {

    GestionarParqueadero gestionar;

    @Override
    public void init() throws ServletException {
        gestionar = (GestionarParqueadero)
                getServletContext().getAttribute(GestionarParqueadero.CTX_KEY);
    }

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if ("prioritario".equals(action)) {
            request.getRequestDispatcher("/operador/ingreso-prioritario.jsp").forward(request, response);
        } else {
            request.getRequestDispatcher("/operador/ingreso.jsp").forward(request, response);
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
        request.setCharacterEncoding("UTF-8");
        String action      = request.getParameter("action");
        String placa       = request.getParameter("placa");
        String tipoStr     = request.getParameter("tipo");
        String propietario = request.getParameter("propietario");
        String espacio     = request.getParameter("espacio");

        if (placa == null || placa.trim().isEmpty() || tipoStr == null) {
            request.setAttribute("error", "Placa y tipo de vehículo son obligatorios.");
            processRequest(request, response);
            return;
        }

        Vehiculo.Tipo tipo;
        try {
            tipo = Vehiculo.Tipo.valueOf(tipoStr.toUpperCase());
        } catch (IllegalArgumentException e) {
            request.setAttribute("error", "Tipo de vehículo inválido.");
            processRequest(request, response);
            return;
        }

        try {
            Vehiculo v;
            if ("prioritario".equals(action)) {
                String motivo = request.getParameter("motivo");
                v = gestionar.registrarIngresoPrioritario(placa, tipo, propietario, espacio, motivo);
                request.setAttribute("mensaje", "Vehículo prioritario registrado. Turno #" + v.getNumeroTurno());
                request.setAttribute("vehiculo", v);
                request.getRequestDispatcher("/operador/ingreso-prioritario.jsp").forward(request, response);
            } else {
                v = gestionar.registrarIngresoNormal(placa, tipo, propietario, espacio);
                request.setAttribute("mensaje", "Vehículo registrado. Turno #" + v.getNumeroTurno());
                request.setAttribute("vehiculo", v);
                request.getRequestDispatcher("/operador/ingreso.jsp").forward(request, response);
            }
        } catch (Exception e) {
            request.setAttribute("error", e.getMessage());
            processRequest(request, response);
        }
    }
}
