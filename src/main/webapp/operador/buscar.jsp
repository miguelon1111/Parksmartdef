<%@page contentType="text/html;charset=UTF-8"%>
<%@page import="com.nisacasa.parksmart.Vehiculo"%>
<%
    String __ctx       = request.getContextPath();
    String errorMsg    = (String)  request.getAttribute("error");
    String placa       = (String)  request.getAttribute("placa");
    Vehiculo vehiculo  = (Vehiculo) request.getAttribute("vehiculo");
    boolean noEncontrado = Boolean.TRUE.equals(request.getAttribute("noEncontrado"));
    Object valorAcum   = request.getAttribute("valorAcumulado");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>ParkSmart — Buscar Vehículo</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="<%= __ctx %>/css/parksmart.css" rel="stylesheet">
</head>
<body>
<%@ include file="/WEB-INF/includes/navbar.jsp" %>
<div class="container py-4" style="max-width:600px">
    <h2 class="mb-1"><i class="bi bi-search me-2 text-success"></i>Buscar Vehículo</h2>
    <p class="text-secondary mb-4">Búsqueda lineal en la lista doblemente enlazada — RF7</p>

    <form method="post" action="<%= __ctx %>/operador/buscar" class="mb-4">
        <div class="input-group">
            <input type="text" name="placa" class="form-control text-uppercase"
                   placeholder="Ingresa la placa" value="<%= placa != null ? placa : "" %>"
                   maxlength="15" required autofocus>
            <button type="submit" class="btn btn-success">
                <i class="bi bi-search"></i> Buscar
            </button>
        </div>
    </form>

    <% if (errorMsg != null) { %>
    <div class="alert alert-danger"><i class="bi bi-exclamation-triangle-fill me-1"></i><%= errorMsg %></div>
    <% } %>

    <% if (noEncontrado) { %>
    <div class="alert alert-warning">
        <i class="bi bi-search me-1"></i>No se encontró ningún vehículo activo con placa
        <strong><%= placa %></strong>.
    </div>
    <% } %>

    <% if (vehiculo != null) { %>
    <div class="card border-success bg-success bg-opacity-10">
        <div class="card-header border-success bg-success bg-opacity-25">
            <h5 class="mb-0">
                <i class="bi bi-check-circle-fill me-1 text-success"></i>
                Vehículo encontrado
                <% if (vehiculo.isEsPrioritario()) { %>
                <span class="badge bg-danger ms-1">PRIORITARIO</span>
                <% } %>
            </h5>
        </div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-sm-6">
                    <div class="text-secondary small">Placa</div>
                    <div class="fs-4 fw-bold"><%= vehiculo.getPlaca() %></div>
                </div>
                <div class="col-sm-6">
                    <div class="text-secondary small">Turno</div>
                    <div class="fs-5">#<%= vehiculo.getNumeroTurno() %></div>
                </div>
                <div class="col-sm-6">
                    <div class="text-secondary small">Tipo</div>
                    <div><%= vehiculo.getTipoLabel() %></div>
                </div>
                <div class="col-sm-6">
                    <div class="text-secondary small">Propietario</div>
                    <div><%= (vehiculo.getPropietario() != null && !vehiculo.getPropietario().isEmpty()) ? vehiculo.getPropietario() : "-" %></div>
                </div>
                <div class="col-sm-6">
                    <div class="text-secondary small">Espacio</div>
                    <div><%= (vehiculo.getEspacioAsignado() != null && !vehiculo.getEspacioAsignado().isEmpty()) ? vehiculo.getEspacioAsignado() : "-" %></div>
                </div>
                <div class="col-sm-6">
                    <div class="text-secondary small">Hora de Ingreso</div>
                    <div><%= vehiculo.getHoraIngresoFormateada() %></div>
                </div>
                <div class="col-sm-6">
                    <div class="text-secondary small">Estadía actual</div>
                    <div><span class="badge bg-secondary fs-6"><%= vehiculo.getMinutosEstadia() %> minutos</span></div>
                </div>
                <div class="col-sm-6">
                    <div class="text-secondary small">Valor acumulado</div>
                    <div class="fs-5 fw-bold text-warning">$<%= valorAcum != null ? String.format("%.0f", (double)(Double) valorAcum) : "0" %></div>
                </div>
                <% if (vehiculo.isEsPrioritario()) { %>
                <div class="col-12">
                    <div class="text-secondary small">Motivo de prioridad</div>
                    <div><%= vehiculo.getMotivoPrioridad() %></div>
                </div>
                <% } %>
            </div>
        </div>
    </div>
    <% } %>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
    document.querySelector('[name="placa"]').addEventListener('input', function(){
        this.value = this.value.toUpperCase();
    });
</script>
</body>
</html>
