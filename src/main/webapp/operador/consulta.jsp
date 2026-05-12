<%@page contentType="text/html;charset=UTF-8"%>
<%@page import="com.nisacasa.parksmart.Vehiculo"%>
<%@page import="java.util.List"%>
<%
    String __ctx = request.getContextPath();
    List<Vehiculo> vehiculos   = (List<Vehiculo>) request.getAttribute("vehiculos");
    String filtroTipo          = (String)  request.getAttribute("filtroTipo");
    int totalActivos           = request.getAttribute("totalActivos") != null ? (Integer) request.getAttribute("totalActivos") : 0;
    int capacidad              = request.getAttribute("capacidad")    != null ? (Integer) request.getAttribute("capacidad")    : 50;
    String flash               = (String) session.getAttribute("flash");
    if (flash != null) session.removeAttribute("flash");
    String errorMsg            = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>ParkSmart — Vehículos Activos</title>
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
        <i class="bi bi-table me-2"></i>Vehículos Activos
      </h1>
      <p class="ps-page-sub">
        RF5 — Recorrido cabeza &rarr; cola ·
        <strong><%= totalActivos %></strong> / <%= capacidad %> espacios
      </p>
    </div>
    <div class="d-flex gap-2">
      <a href="<%= __ctx %>/operador/vehiculo"
         class="btn btn-primary btn-sm d-flex align-items-center gap-1">
        <i class="bi bi-plus-lg"></i> Nuevo ingreso
      </a>
    </div>
  </div>

  <% if (flash != null) { %>
  <div class="alert alert-success mb-3">
    <i class="bi bi-check-circle-fill me-1"></i><%= flash %>
  </div>
  <% } %>

  <% if (errorMsg != null) { %>
  <div class="alert alert-danger mb-3">
    <i class="bi bi-exclamation-triangle-fill me-1"></i><%= errorMsg %>
  </div>
  <% } %>

  <!-- Filtro por tipo -->
  <form method="get" action="<%= __ctx %>/operador/consulta" class="d-flex gap-2 mb-4">
    <select name="tipo" class="form-select form-select-sm" style="max-width:200px">
      <option value="TODOS">Todos los tipos</option>
      <option value="CARRO"     <%= "CARRO".equals(filtroTipo)     ? "selected" : "" %>>Carro</option>
      <option value="MOTO"      <%= "MOTO".equals(filtroTipo)      ? "selected" : "" %>>Moto</option>
      <option value="CAMIONETA" <%= "CAMIONETA".equals(filtroTipo) ? "selected" : "" %>>Camioneta</option>
    </select>
    <button type="submit" class="btn btn-outline-secondary btn-sm">Filtrar</button>
  </form>

  <% if (vehiculos == null || vehiculos.isEmpty()) { %>
  <div class="alert alert-info">
    <i class="bi bi-info-circle me-1"></i>No hay vehículos activos
    <% if (filtroTipo != null && !filtroTipo.isEmpty() && !"TODOS".equals(filtroTipo)) { %>
      del tipo seleccionado
    <% } %>.
  </div>
  <% } else { %>
  <div class="ps-card">
    <div class="table-responsive">
      <table class="ps-table">
        <thead>
          <tr>
            <th>#</th>
            <th>Placa</th>
            <th>Tipo</th>
            <th>Propietario</th>
            <th>Espacio</th>
            <th>Ingreso</th>
            <th>Estadía</th>
            <th>Turno</th>
            <th>Estado</th>
            <th>Acciones</th>
          </tr>
        </thead>
        <tbody>
          <% int rowNum = 0; for (Vehiculo v : vehiculos) { rowNum++; %>
          <tr>
            <td style="color:var(--text-muted)"><%= rowNum %></td>
            <td style="font-weight:700;color:var(--text-primary)"><%= v.getPlaca() %></td>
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
            <td><%= (v.getEspacioAsignado() != null && !v.getEspacioAsignado().isEmpty()) ? v.getEspacioAsignado() : "-" %></td>
            <td style="font-size:.8rem"><%= v.getHoraIngresoFormateada() %></td>
            <td><span class="ps-pill ps-pill--blue"><%= v.getMinutosEstadia() %> min</span></td>
            <td style="color:var(--text-secondary)">#<%= v.getNumeroTurno() %></td>
            <td>
              <% if (v.isEsPrioritario()) { %>
                <span class="ps-pill ps-pill--red">PRIORITARIO</span>
              <% } else { %>
                <span class="ps-pill ps-pill--green">Normal</span>
              <% } %>
            </td>
            <td>
              <div class="d-flex gap-1 align-items-center flex-wrap">
                <a href="<%= __ctx %>/operador/editar?placa=<%= v.getPlaca() %>"
                   class="btn btn-sm"
                   style="background:rgba(59,130,246,.15);color:#93c5fd;border:1px solid rgba(59,130,246,.3);padding:.25rem .55rem;"
                   title="Editar turno">
                  <i class="bi bi-pencil"></i>
                </a>
                <form method="post" action="<%= __ctx %>/operador/editar"
                      class="d-flex gap-1 align-items-center"
                      onsubmit="return confirm('¿Registrar salida de <%= v.getPlaca() %>?')">
                  <input type="hidden" name="accion" value="salida">
                  <input type="hidden" name="placaOriginal" value="<%= v.getPlaca() %>">
                  <select name="metodoPago"
                          class="form-select form-select-sm"
                          style="width:100px;font-size:.75rem;padding:.15rem .3rem;background:var(--bg-elevated);color:var(--text-secondary);border:1px solid var(--border-soft);">
                    <option value="EFECTIVO">Efectivo</option>
                    <option value="TARJETA">Tarjeta</option>
                    <option value="TRANSFERENCIA">Transfer.</option>
                  </select>
                  <button type="submit" class="btn btn-sm"
                          style="background:rgba(245,158,11,.15);color:#fcd34d;border:1px solid rgba(245,158,11,.3);padding:.25rem .55rem;white-space:nowrap;"
                          title="Registrar salida">
                    <i class="bi bi-arrow-right-circle"></i>
                  </button>
                </form>
              </div>
            </td>
          </tr>
          <% } %>
        </tbody>
      </table>
    </div>
  </div>
  <% } %>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
