<%@page contentType="text/html;charset=UTF-8"%>
<%@page import="com.nisacasa.parksmart.Vehiculo"%>
<%
    String __ctx     = request.getContextPath();
    String errorMsg  = (String) request.getAttribute("error");
    Vehiculo v       = (Vehiculo) request.getAttribute("vehiculo");
    String tipo      = v != null ? v.getTipo().name() : "";
    String motivo    = v != null && v.getMotivoPrioridad() != null ? v.getMotivoPrioridad() : "";
    boolean prior    = v != null && v.isEsPrioritario();
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>ParkSmart — Editar Turno</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
  <link href="<%= __ctx %>/css/parksmart.css" rel="stylesheet">
</head>
<body>
<%@ include file="/WEB-INF/includes/navbar.jsp" %>

<div class="ps-page" style="max-width:600px">
  <div class="mb-4">
    <a href="<%= __ctx %>/operador/consulta"
       style="color:var(--text-secondary);text-decoration:none;font-size:.85rem;">
      <i class="bi bi-arrow-left me-1"></i>Volver a activos
    </a>
    <h1 class="ps-page-title mt-2 mb-0">
      <i class="bi bi-pencil-square me-2"></i>Editar Turno
    </h1>
    <% if (v != null) { %>
    <p class="ps-page-sub">
      Turno #<%= v.getNumeroTurno() %> ·
      Ingresó: <%= v.getHoraIngresoFormateada() %>
    </p>
    <% } %>
  </div>

  <% if (errorMsg != null) { %>
  <div class="alert alert-danger mb-3">
    <i class="bi bi-exclamation-triangle-fill me-1"></i><%= errorMsg %>
  </div>
  <% } %>

  <!-- ─── Formulario de edición ─── -->
  <div class="ps-form-card mb-4">
    <form method="post" action="<%= __ctx %>/operador/editar" id="formEditar">
      <input type="hidden" name="accion" value="actualizar">
      <input type="hidden" name="placaOriginal" value="<%= v != null ? v.getPlaca() : "" %>">

      <div class="mb-3">
        <label class="form-label">Placa</label>
        <input type="text" name="placa" class="form-control text-uppercase"
               value="<%= v != null ? v.getPlaca() : "" %>" maxlength="15" required
               oninput="this.value=this.value.toUpperCase()">
      </div>

      <div class="mb-3">
        <label class="form-label">Tipo de Vehículo</label>
        <select name="tipo" class="form-select" required>
          <option value="CARRO"     <%= "CARRO".equals(tipo)     ? "selected" : "" %>>Carro</option>
          <option value="MOTO"      <%= "MOTO".equals(tipo)      ? "selected" : "" %>>Moto</option>
          <option value="CAMIONETA" <%= "CAMIONETA".equals(tipo) ? "selected" : "" %>>Camioneta</option>
        </select>
      </div>

      <div class="mb-3">
        <label class="form-label">Propietario</label>
        <input type="text" name="propietario" class="form-control"
               value="<%= v != null && v.getPropietario() != null ? v.getPropietario() : "" %>"
               placeholder="Nombre (opcional)">
      </div>

      <div class="mb-3">
        <label class="form-label">Espacio Asignado</label>
        <input type="text" name="espacio" class="form-control"
               value="<%= v != null && v.getEspacioAsignado() != null ? v.getEspacioAsignado() : "" %>"
               placeholder="Ej: A-12">
      </div>

      <div class="mb-3">
        <div class="form-check form-switch">
          <input class="form-check-input" type="checkbox" id="chkPrioritario"
                 name="esPrioritario" onchange="toggleMotivo(this)"
                 <%= prior ? "checked" : "" %>>
          <label class="form-check-label" for="chkPrioritario"
                 style="color:var(--text-secondary);">
            Vehículo prioritario
          </label>
        </div>
      </div>

      <div class="mb-4" id="divMotivo" style="<%= prior ? "" : "display:none" %>">
        <label class="form-label">Motivo de Prioridad</label>
        <select name="motivo" class="form-select">
          <option value="">-- Seleccionar --</option>
          <option value="Emergencia médica" <%= "Emergencia médica".equals(motivo) ? "selected" : "" %>>Emergencia médica</option>
          <option value="Ambulancia"        <%= "Ambulancia".equals(motivo)        ? "selected" : "" %>>Ambulancia</option>
          <option value="VIP"               <%= "VIP".equals(motivo)               ? "selected" : "" %>>VIP</option>
          <option value="Autoridad"         <%= "Autoridad".equals(motivo)         ? "selected" : "" %>>Autoridad</option>
          <option value="Discapacidad"      <%= "Discapacidad".equals(motivo)      ? "selected" : "" %>>Discapacidad</option>
          <option value="Otro"              <%= "Otro".equals(motivo)              ? "selected" : "" %>>Otro</option>
        </select>
      </div>

      <div class="d-flex gap-2">
        <button type="submit" class="btn btn-primary">
          <i class="bi bi-check-lg me-1"></i>Guardar cambios
        </button>
        <a href="<%= __ctx %>/operador/consulta" class="btn btn-outline-secondary">Cancelar</a>
      </div>
    </form>
  </div>

  <!-- ─── Registrar Salida desde aquí ─── -->
  <div class="ps-card" style="border-color:rgba(245,158,11,.3);">
    <div class="ps-card__header" style="color:#fcd34d;">
      <i class="bi bi-arrow-right-circle-fill"></i> Registrar Salida
    </div>
    <div style="padding:1rem 1.5rem;">
      <p style="font-size:.85rem;color:var(--text-secondary);margin-bottom:1rem;">
        Registra la salida de este vehículo, calcula el cobro y lo mueve al historial.
      </p>
      <form method="post" action="<%= __ctx %>/operador/editar"
            onsubmit="return confirm('¿Confirmar salida de <%= v != null ? v.getPlaca() : "" %>?')">
        <input type="hidden" name="accion" value="salida">
        <input type="hidden" name="placaOriginal" value="<%= v != null ? v.getPlaca() : "" %>">
        <div class="d-flex gap-2 align-items-center">
          <select name="metodoPago" class="form-select form-select-sm" style="max-width:160px;">
            <option value="EFECTIVO">Efectivo</option>
            <option value="TARJETA">Tarjeta</option>
            <option value="TRANSFERENCIA">Transferencia</option>
          </select>
          <button type="submit" class="btn btn-warning btn-sm">
            <i class="bi bi-arrow-right-circle me-1"></i>Registrar Salida
          </button>
        </div>
      </form>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
  function toggleMotivo(chk) {
    document.getElementById('divMotivo').style.display = chk.checked ? '' : 'none';
  }
</script>
</body>
</html>
