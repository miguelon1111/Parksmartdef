package Servlet;

import com.nisacasa.parksmart.GestionarParqueadero;
import com.nisacasa.parksmart.Vehiculo;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

/** Editar turno activo o registrar salida desde la tabla de activos */
@WebServlet(name = "sv_editarVehiculo", urlPatterns = {"/operador/editar"})
public class sv_editarVehiculo extends HttpServlet {

    GestionarParqueadero gestionar;

    @Override
    public void init() throws ServletException {
        gestionar = (GestionarParqueadero)
                getServletContext().getAttribute(GestionarParqueadero.CTX_KEY);
    }

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/operador/editar.jsp").forward(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String placa = request.getParameter("placa");
        if (placa == null || placa.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/operador/consulta");
            return;
        }

        Vehiculo v = gestionar.buscarPorPlaca(placa);
        if (v == null) {
            request.setAttribute("error", "No se encontró vehículo activo con placa: " + placa.toUpperCase());
            request.setAttribute("vehiculos",    gestionar.listarActivos());
            request.setAttribute("totalActivos", gestionar.getVehiculosActivos());
            request.setAttribute("capacidad",    gestionar.getCapacidadMaxima());
            request.getRequestDispatcher("/operador/consulta.jsp").forward(request, response);
            return;
        }

        request.setAttribute("vehiculo", v);
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String accion        = request.getParameter("accion");
        String placaOriginal = request.getParameter("placaOriginal");

        // ── Registrar salida por placa ────────────────────────────────────────
        if ("salida".equals(accion)) {
            String metodoPago = request.getParameter("metodoPago");
            if (metodoPago == null || metodoPago.trim().isEmpty()) metodoPago = "EFECTIVO";
            Vehiculo salida = gestionar.registrarSalidaPorPlaca(placaOriginal, metodoPago);
            String msg = (salida != null)
                    ? "Salida registrada: " + salida.getPlaca()
                      + " — $" + String.format("%.0f", salida.getValorCobrado())
                      + " (" + salida.getMetodoPago() + ")"
                    : "No se pudo registrar la salida.";
            request.getSession().setAttribute("flash", msg);
            response.sendRedirect(request.getContextPath() + "/operador/consulta");
            return;
        }

        // ── Eliminar turno sin cobro ──────────────────────────────────────────
        if ("eliminar".equals(accion)) {
            boolean ok = gestionar.eliminarTurnoPorPlaca(placaOriginal);
            String msg = ok
                    ? "Turno de " + placaOriginal.toUpperCase() + " eliminado."
                    : "No se pudo eliminar el turno.";
            request.getSession().setAttribute("flash", msg);
            response.sendRedirect(request.getContextPath() + "/operador/consulta");
            return;
        }

        // ── Actualizar turno ──────────────────────────────────────────────────
        String nuevaPlaca   = request.getParameter("placa");
        String tipoStr      = request.getParameter("tipo");
        String propietario  = request.getParameter("propietario");
        String espacio      = request.getParameter("espacio");
        boolean prioritario = "on".equals(request.getParameter("esPrioritario"));
        String motivo       = request.getParameter("motivo");

        if (nuevaPlaca == null || nuevaPlaca.trim().isEmpty() || tipoStr == null) {
            request.setAttribute("error", "Placa y tipo son obligatorios.");
            request.setAttribute("vehiculo", gestionar.buscarPorPlaca(placaOriginal));
            processRequest(request, response);
            return;
        }

        Vehiculo.Tipo tipo;
        try {
            tipo = Vehiculo.Tipo.valueOf(tipoStr.toUpperCase());
        } catch (IllegalArgumentException e) {
            request.setAttribute("error", "Tipo de vehículo inválido.");
            request.setAttribute("vehiculo", gestionar.buscarPorPlaca(placaOriginal));
            processRequest(request, response);
            return;
        }

        boolean ok = gestionar.actualizarVehiculo(
                placaOriginal, nuevaPlaca, tipo, propietario, espacio, prioritario, motivo);

        if (!ok) {
            request.setAttribute("error", "No se pudo actualizar. La placa podría estar en uso.");
            Vehiculo v = gestionar.buscarPorPlaca(placaOriginal);
            if (v == null) v = gestionar.buscarPorPlaca(nuevaPlaca);
            request.setAttribute("vehiculo", v);
            processRequest(request, response);
            return;
        }

        request.getSession().setAttribute("flash", "Turno actualizado correctamente.");
        response.sendRedirect(request.getContextPath() + "/operador/consulta");
    }
}
