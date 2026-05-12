package Servlet;

import com.nisacasa.parksmart.GestionarParqueadero;
import com.nisacasa.parksmart.Vehiculo;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;
import java.util.stream.Collectors;

/** RF5 — Consultar vehículos activos (listarAdelante: cabeza → cola) */
@WebServlet(name = "sv_consulta", urlPatterns = {"/operador/consulta"})
public class sv_consulta extends HttpServlet {

    GestionarParqueadero gestionar;

    @Override
    public void init() throws ServletException {
        gestionar = (GestionarParqueadero)
                getServletContext().getAttribute(GestionarParqueadero.CTX_KEY);
    }

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Vehiculo> activos = gestionar.listarActivos();

        String filtroTipo = request.getParameter("tipo");
        if (filtroTipo != null && !filtroTipo.trim().isEmpty() && !"TODOS".equals(filtroTipo)) {
            try {
                Vehiculo.Tipo tipo = Vehiculo.Tipo.valueOf(filtroTipo.toUpperCase());
                activos = activos.stream()
                        .filter(v -> v.getTipo() == tipo)
                        .collect(Collectors.toList());
            } catch (IllegalArgumentException ignored) {}
        }

        request.setAttribute("vehiculos",    activos);
        request.setAttribute("filtroTipo",   filtroTipo);
        request.setAttribute("totalActivos", gestionar.getVehiculosActivos());
        request.setAttribute("capacidad",    gestionar.getCapacidadMaxima());
        request.getRequestDispatcher("/operador/consulta.jsp").forward(request, response);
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
