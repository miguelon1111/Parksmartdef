package Servlet;

import com.nisacasa.parksmart.GestionarParqueadero;
import com.nisacasa.parksmart.Vehiculo;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

/** RF3 — Salida del primer vehículo (eliminarInicio) | RF4 — Salida del último (eliminarFinal) */
@WebServlet(name = "sv_salida", urlPatterns = {"/operador/salida"})
public class sv_salida extends HttpServlet {

    GestionarParqueadero gestionar;

    @Override
    public void init() throws ServletException {
        gestionar = (GestionarParqueadero)
                getServletContext().getAttribute(GestionarParqueadero.CTX_KEY);
    }

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("primero",      gestionar.getPrimero());
        request.setAttribute("ultimo",       gestionar.getUltimo());
        request.setAttribute("hayVehiculos", !gestionar.listarActivos().isEmpty());
        request.getRequestDispatcher("/operador/salida.jsp").forward(request, response);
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
        String accion     = request.getParameter("accion");
        String metodoPago = request.getParameter("metodoPago");
        if (metodoPago == null || metodoPago.trim().isEmpty()) metodoPago = "EFECTIVO";

        Vehiculo salida = null;
        String errorMsg = null;

        try {
            if ("primero".equals(accion)) {
                salida = gestionar.registrarSalidaPrimero(metodoPago);
            } else if ("ultimo".equals(accion)) {
                salida = gestionar.registrarSalidaUltimo(metodoPago);
            }
            if (salida == null) errorMsg = "No hay vehículos en el parqueadero.";
        } catch (Exception e) {
            errorMsg = e.getMessage();
        }

        if (errorMsg != null) {
            request.setAttribute("error", errorMsg);
        } else {
            request.setAttribute("comprobante", salida);
        }
        processRequest(request, response);
    }
}
