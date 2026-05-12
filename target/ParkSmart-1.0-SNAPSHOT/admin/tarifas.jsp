<%@page contentType="text/html;charset=UTF-8"%>
<%@page import="java.util.Map"%>
<%
    String __ctx     = request.getContextPath();
    String errorMsg  = (String) request.getAttribute("error");
    String exitoMsg  = (String) request.getAttribute("exito");
    Map<String,Double> tarifas = (Map<String,Double>) request.getAttribute("tarifas");
    int capacidad = request.getAttribute("capacidad") != null ? (Integer) request.getAttribute("capacidad") : 50;

    // Helper para leer tarifa, devuelve entero sin decimales
    long tCarro     = tarifas != null && tarifas.get("tarifa.carro") != null      ? tarifas.get("tarifa.carro").longValue()     : 3000;
    long tMoto      = tarifas != null && tarifas.get("tarifa.moto") != null       ? tarifas.get("tarifa.moto").longValue()      : 1500;
    long tCamioneta = tarifas != null && tarifas.get("tarifa.camioneta") != null  ? tarifas.get("tarifa.camioneta").longValue() : 4000;
    long minCarro   = tarifas != null && tarifas.get("tarifa.minimo.carro") != null     ? tarifas.get("tarifa.minimo.carro").longValue()     : 1500;
    long minMoto    = tarifas != null && tarifas.get("tarifa.minimo.moto") != null      ? tarifas.get("tarifa.minimo.moto").longValue()      : 1000;
    long minCamion  = tarifas != null && tarifas.get("tarifa.minimo.camioneta") != null ? tarifas.get("tarifa.minimo.camioneta").longValue() : 2000;
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>ParkSmart — Configurar Tarifas</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="<%= __ctx %>/css/parksmart.css" rel="stylesheet">
</head>
<body>
<%@ include file="/WEB-INF/includes/navbar.jsp" %>
<div class="container py-4" style="max-width:700px">
    <h2 class="mb-1"><i class="bi bi-currency-dollar me-2 text-danger"></i>Configurar Tarifas</h2>
    <p class="text-secondary mb-4">RF8 — Tarifas en pesos por hora. Cambios se guardan en archivo.</p>

    <% if (errorMsg != null) { %>
    <div class="alert alert-danger"><i class="bi bi-exclamation-triangle-fill me-1"></i><%= errorMsg %></div>
    <% } %>
    <% if (exitoMsg != null) { %>
    <div class="alert alert-success"><i class="bi bi-check-circle-fill me-1"></i><%= exitoMsg %></div>
    <% } %>

    <form method="post" action="<%= __ctx %>/admin/tarifas">
        <div class="card bg-secondary bg-opacity-10 border-secondary mb-4">
            <div class="card-header"><h5 class="mb-0">Tarifas por Hora</h5></div>
            <div class="card-body">
                <div class="row g-3">
                    <div class="col-md-4">
                        <label class="form-label"><i class="bi bi-car-front text-primary me-1"></i>Carro ($/hr)</label>
                        <input type="number" name="tarifa_carro" class="form-control"
                               value="<%= tCarro %>" min="0" required>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label"><i class="bi bi-bicycle text-success me-1"></i>Moto ($/hr)</label>
                        <input type="number" name="tarifa_moto" class="form-control"
                               value="<%= tMoto %>" min="0" required>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label"><i class="bi bi-truck text-warning me-1"></i>Camioneta ($/hr)</label>
                        <input type="number" name="tarifa_camioneta" class="form-control"
                               value="<%= tCamioneta %>" min="0" required>
                    </div>
                </div>
            </div>
        </div>

        <div class="card bg-secondary bg-opacity-10 border-secondary mb-4">
            <div class="card-header"><h5 class="mb-0">Tarifas Mínimas</h5></div>
            <div class="card-body">
                <div class="row g-3">
                    <div class="col-md-4">
                        <label class="form-label">Mínimo Carro ($)</label>
                        <input type="number" name="min_carro" class="form-control"
                               value="<%= minCarro %>" min="0" required>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label">Mínimo Moto ($)</label>
                        <input type="number" name="min_moto" class="form-control"
                               value="<%= minMoto %>" min="0" required>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label">Mínimo Camioneta ($)</label>
                        <input type="number" name="min_camioneta" class="form-control"
                               value="<%= minCamion %>" min="0" required>
                    </div>
                </div>
            </div>
        </div>

        <div class="card bg-secondary bg-opacity-10 border-secondary mb-4">
            <div class="card-header"><h5 class="mb-0">Capacidad del Parqueadero</h5></div>
            <div class="card-body">
                <div class="col-md-4">
                    <label class="form-label">Número máximo de espacios</label>
                    <input type="number" name="capacidad" class="form-control"
                           value="<%= capacidad %>" min="1" max="1000" required>
                </div>
            </div>
        </div>

        <button type="submit" class="btn btn-danger">
            <i class="bi bi-save me-1"></i>Guardar Tarifas
        </button>
        <a href="<%= __ctx %>/admin/dashboard" class="btn btn-outline-secondary ms-2">Cancelar</a>
    </form>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
