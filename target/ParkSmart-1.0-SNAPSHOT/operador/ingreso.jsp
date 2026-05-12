<%@page contentType="text/html;charset=UTF-8"%>
<%@page import="com.nisacasa.parksmart.Vehiculo"%>
<%
    String __ctx    = request.getContextPath();
    String errorMsg = (String)  request.getAttribute("error");
    String mensaje  = (String)  request.getAttribute("mensaje");
    Vehiculo v      = (Vehiculo) request.getAttribute("vehiculo");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>ParkSmart — Ingreso Normal</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="<%= __ctx %>/css/parksmart.css" rel="stylesheet">
</head>
<body>
<%@ include file="/WEB-INF/includes/navbar.jsp" %>
<div class="container py-4" style="max-width:600px">
    <h2 class="mb-1"><i class="bi bi-car-front me-2 text-primary"></i>Ingreso Normal</h2>
    <p class="text-secondary mb-4">Inserta el vehículo <strong>al final</strong> de la lista — RF1</p>

    <% if (errorMsg != null) { %>
    <div class="alert alert-danger"><i class="bi bi-exclamation-triangle-fill me-1"></i><%= errorMsg %></div>
    <% } %>

    <% if (mensaje != null) { %>
    <div class="alert alert-success">
        <i class="bi bi-check-circle-fill me-1"></i><%= mensaje %>
        <% if (v != null) { %>
        <div class="mt-2 small">
            <strong>Placa:</strong> <%= v.getPlaca() %> &nbsp;|&nbsp;
            <strong>Tipo:</strong> <%= v.getTipoLabel() %> &nbsp;|&nbsp;
            <strong>Espacio:</strong> <%= v.getEspacioAsignado() %> &nbsp;|&nbsp;
            <strong>Ingreso:</strong> <%= v.getHoraIngresoFormateada() %>
        </div>
        <% } %>
    </div>
    <% } %>

    <div class="card bg-secondary bg-opacity-10 border-secondary">
        <div class="card-body">
            <form method="post" action="<%= __ctx %>/operador/vehiculo">
                <input type="hidden" name="action" value="normal">
                <div class="mb-3">
                    <label class="form-label">Placa <span class="text-danger">*</span></label>
                    <input type="text" name="placa" class="form-control text-uppercase"
                           placeholder="Ej: ABC123" maxlength="10" required
                           style="text-transform:uppercase">
                </div>
                <div class="mb-3">
                    <label class="form-label">Tipo de Vehículo <span class="text-danger">*</span></label>
                    <select name="tipo" class="form-select" required>
                        <option value="">-- Seleccionar --</option>
                        <option value="CARRO">Carro</option>
                        <option value="MOTO">Moto</option>
                        <option value="CAMIONETA">Camioneta</option>
                    </select>
                </div>
                <div class="mb-3">
                    <label class="form-label">Propietario</label>
                    <input type="text" name="propietario" class="form-control" placeholder="Nombre (opcional)">
                </div>
                <div class="mb-4">
                    <label class="form-label">Espacio Asignado</label>
                    <input type="text" name="espacio" class="form-control" placeholder="Ej: A-12">
                </div>
                <div class="d-flex gap-2">
                    <button type="submit" class="btn btn-primary">
                        <i class="bi bi-plus-circle me-1"></i>Registrar Ingreso
                    </button>
                    <a href="<%= __ctx %>/operador/dashboard" class="btn btn-outline-secondary">Cancelar</a>
                </div>
            </form>
        </div>
    </div>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
    document.querySelector('[name="placa"]').addEventListener('input', function(){
        this.value = this.value.toUpperCase();
    });
</script>
</body>
</html>
