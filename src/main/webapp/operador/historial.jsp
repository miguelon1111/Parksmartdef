<%@page contentType="text/html;charset=UTF-8"%>
<%@page import="com.nisacasa.parksmart.Vehiculo"%>
<%@page import="java.util.List"%>
<%
    String __ctx = request.getContextPath();
    List<Vehiculo> historial  = (List<Vehiculo>) request.getAttribute("historial");
    int totalHistorial        = request.getAttribute("totalHistorial") != null ? (Integer) request.getAttribute("totalHistorial") : 0;
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>ParkSmart — Historial</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
  <link href="<%= __ctx %>/css/parksmart.css" rel="stylesheet">
</head>
<body>
<%@ include file="/WEB-INF/includes/navbar.jsp" %>

<div class="ps-page">
  <div class="d-flex align-items-start justify-content-between mb-4 flex-wrap gap-3">
    <div>
      <h1 class="ps-page-title">
        <i class="bi bi-clock-history me-2"></i>Historial de Salidas
      </h1>
      <p class="ps-page-sub">
        RF6 — Recorrido cola &rarr; cabeza · más recientes primero ·
        <strong><%= totalHistorial %></strong> vehículo(s) atendido(s)
      </p>
    </div>
    <a href="<%= __ctx %>/operador/vehiculo"
       class="btn btn-primary btn-sm d-flex align-items-center gap-1">
      <i class="bi bi-plus-lg"></i> Nuevo ingreso
    </a>
  </div>

  <% if (historial == null || historial.isEmpty()) { %>
  <div class="alert alert-info">
    <i class="bi bi-info-circle me-1"></i>
    Aún no hay vehículos que hayan salido. El historial se llena
    automáticamente cuando se registra una salida.
  </div>
  <% } else { %>
  <div class="ps-card">
    <div class="table-responsive">
      <table class="ps-table">
        <thead>
          <tr>
            <th>#</th>
            <th>Turno</th>
            <th>Placa</th>
            <th>Tipo</th>
            <th>Propietario</th>
            <th>Ingreso</th>
            <th>Salida</th>
            <th>Estadía</th>
            <th>Valor cobrado</th>
            <th>Pago</th>
            <th>Estado</th>
          </tr>
        </thead>
        <tbody>
          <% int rowNum = 0; for (Vehiculo v : historial) { rowNum++; %>
          <tr>
            <td style="color:var(--text-muted)"><%= rowNum %></td>
            <td style="color:var(--text-secondary)">#<%= v.getNumeroTurno() %></td>
            <td style="font-weight:600;color:var(--text-primary)"><%= v.getPlaca() %></td>
            <td>
              <% if (v.getTipo() == Vehiculo.Tipo.CARRO) { %>
                <i class="bi bi-car-front" style="color:var(--blue)"></i>
              <% } else if (v.getTipo() == Vehiculo.Tipo.MOTO) { %>
                <i class="bi bi-bicycle" style="color:var(--green)"></i>
              <% } else { %>
                <i class="bi bi-truck" style="color:var(--amber)"></i>
              <% } %>
              <%= v.getTipoLabel() %>
            </td>
            <td><%= (v.getPropietario() != null && !v.getPropietario().isEmpty()) ? v.getPropietario() : "-" %></td>
            <td style="font-size:.8rem"><%= v.getHoraIngresoFormateada() %></td>
            <td style="font-size:.8rem"><%= v.getHoraSalidaFormateada() %></td>
            <td><span class="ps-pill ps-pill--blue"><%= v.getMinutosEstadia() %> min</span></td>
            <td style="font-weight:700;color:#6ee7b7;">
              $<%= String.format("%,.0f", v.getValorCobrado()) %>
            </td>
            <td>
              <span class="ps-pill <%= "TARJETA".equals(v.getMetodoPago()) ? "ps-pill--purple" : "ps-pill--green" %>">
                <%= v.getMetodoPago() %>
              </span>
            </td>
            <td>
              <% if (v.isEsPrioritario()) { %>
                <span class="ps-pill ps-pill--red">PRIOR.</span>
              <% } else { %>
                <span class="ps-pill ps-pill--cyan">Normal</span>
              <% } %>
            </td>
          </tr>
          <% } %>
        </tbody>
      </table>
    </div>
  </div>

  <div class="alert alert-info mt-4" style="font-size:.82rem;">
    <i class="bi bi-file-text me-1"></i>
    Cada operación también queda guardada automáticamente en
    <strong>historial.txt</strong> en la raíz del proyecto
    (visible desde NetBeans &rarr; pestaña <em>Files</em>).
  </div>
  <% } %>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
