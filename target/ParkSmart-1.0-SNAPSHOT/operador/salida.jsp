<%@page contentType="text/html;charset=UTF-8"%>
<%@page import="com.nisacasa.parksmart.Vehiculo"%>
<%
    String __ctx        = request.getContextPath();
    String errorMsg     = (String)  request.getAttribute("error");
    Vehiculo comprobante = (Vehiculo) request.getAttribute("comprobante");
    Vehiculo primero    = (Vehiculo) request.getAttribute("primero");
    Vehiculo ultimo     = (Vehiculo) request.getAttribute("ultimo");
    boolean hayVehiculos = Boolean.TRUE.equals(request.getAttribute("hayVehiculos"));
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>ParkSmart — Registrar Salida</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="<%= __ctx %>/css/parksmart.css" rel="stylesheet">
</head>
<body>
<%@ include file="/WEB-INF/includes/navbar.jsp" %>
<div class="container py-4">
    <h2 class="mb-1"><i class="bi bi-box-arrow-right me-2 text-warning"></i>Registrar Salida</h2>
    <p class="text-secondary mb-4">Eliminar inicio (RF3) o Eliminar final (RF4)</p>

    <% if (errorMsg != null) { %>
    <div class="alert alert-danger"><i class="bi bi-exclamation-triangle-fill me-1"></i><%= errorMsg %></div>
    <% } %>

    <% if (comprobante != null) { %>
    <div class="alert alert-success border-success">
        <h5 class="alert-heading"><i class="bi bi-receipt me-1"></i>Comprobante de Salida</h5>
        <hr>
        <div class="row g-2">
            <div class="col-sm-4"><strong>Placa:</strong> <%= comprobante.getPlaca() %></div>
            <div class="col-sm-4"><strong>Tipo:</strong> <%= comprobante.getTipoLabel() %></div>
            <div class="col-sm-4"><strong>Turno:</strong> #<%= comprobante.getNumeroTurno() %></div>
            <div class="col-sm-4"><strong>Ingreso:</strong> <%= comprobante.getHoraIngresoFormateada() %></div>
            <div class="col-sm-4"><strong>Salida:</strong> <%= comprobante.getHoraSalidaFormateada() %></div>
            <div class="col-sm-4"><strong>Estadía:</strong> <%= comprobante.getMinutosEstadia() %> min</div>
            <div class="col-sm-4"><strong>Pago:</strong> <%= comprobante.getMetodoPago() %></div>
            <div class="col-sm-8">
                <strong>Total a cobrar:</strong>
                <span class="fs-5 fw-bold text-success">
                    $<%= String.format("%,.0f", comprobante.getValorCobrado()) %>
                </span>
            </div>
        </div>
    </div>
    <% } %>

    <% if (!hayVehiculos) { %>
    <div class="alert alert-info">
        <i class="bi bi-info-circle me-1"></i>No hay vehículos en el parqueadero actualmente.
    </div>
    <% } else { %>
    <div class="row g-4">
        <!-- RF3: Eliminar inicio (primer vehículo) -->
        <div class="col-md-6">
            <div class="card border-warning bg-warning bg-opacity-10 h-100">
                <div class="card-header border-warning bg-warning bg-opacity-25">
                    <h5 class="mb-0"><i class="bi bi-skip-start-fill me-1"></i>Primer Vehículo
                        <span class="badge bg-warning text-dark ms-2">RF3</span>
                    </h5>
                </div>
                <div class="card-body">
                    <% if (primero != null) { %>
                    <div class="mb-3">
                        <span class="fs-4 fw-bold"><%= primero.getPlaca() %></span>
                        <% if (primero.isEsPrioritario()) { %>
                        <span class="badge bg-danger ms-1">PRIORITARIO</span>
                        <% } %>
                        <div class="text-secondary small mt-1">
                            <%= primero.getTipoLabel() %> &nbsp;·&nbsp; Turno #<%= primero.getNumeroTurno() %>
                        </div>
                        <div class="text-secondary small">Ingresó: <%= primero.getHoraIngresoFormateada() %></div>
                        <div class="text-secondary small">Estadía: <%= primero.getMinutosEstadia() %> min</div>
                    </div>
                    <form method="post" action="<%= __ctx %>/operador/salida"
                          onsubmit="return confirm('¿Confirmar salida del primer vehículo (<%= primero.getPlaca() %>)?')">
                        <input type="hidden" name="accion" value="primero">
                        <div class="mb-3">
                            <label class="form-label small">Método de pago</label>
                            <select name="metodoPago" class="form-select form-select-sm">
                                <option value="EFECTIVO">Efectivo</option>
                                <option value="TARJETA">Tarjeta</option>
                                <option value="TRANSFERENCIA">Transferencia</option>
                            </select>
                        </div>
                        <button type="submit" class="btn btn-warning w-100">
                            <i class="bi bi-box-arrow-right me-1"></i>Registrar Salida
                        </button>
                    </form>
                    <% } %>
                </div>
            </div>
        </div>

        <!-- RF4: Eliminar final (último vehículo) -->
        <div class="col-md-6">
            <div class="card border-info bg-info bg-opacity-10 h-100">
                <div class="card-header border-info bg-info bg-opacity-25">
                    <h5 class="mb-0"><i class="bi bi-skip-end-fill me-1"></i>Último Vehículo
                        <span class="badge bg-info text-dark ms-2">RF4</span>
                    </h5>
                </div>
                <div class="card-body">
                    <% if (ultimo != null) { %>
                    <div class="mb-3">
                        <span class="fs-4 fw-bold"><%= ultimo.getPlaca() %></span>
                        <% if (ultimo.isEsPrioritario()) { %>
                        <span class="badge bg-danger ms-1">PRIORITARIO</span>
                        <% } %>
                        <div class="text-secondary small mt-1">
                            <%= ultimo.getTipoLabel() %> &nbsp;·&nbsp; Turno #<%= ultimo.getNumeroTurno() %>
                        </div>
                        <div class="text-secondary small">Ingresó: <%= ultimo.getHoraIngresoFormateada() %></div>
                        <div class="text-secondary small">Estadía: <%= ultimo.getMinutosEstadia() %> min</div>
                    </div>
                    <form method="post" action="<%= __ctx %>/operador/salida"
                          onsubmit="return confirm('¿Confirmar salida del último vehículo (<%= ultimo.getPlaca() %>)?')">
                        <input type="hidden" name="accion" value="ultimo">
                        <div class="mb-3">
                            <label class="form-label small">Método de pago</label>
                            <select name="metodoPago" class="form-select form-select-sm">
                                <option value="EFECTIVO">Efectivo</option>
                                <option value="TARJETA">Tarjeta</option>
                                <option value="TRANSFERENCIA">Transferencia</option>
                            </select>
                        </div>
                        <button type="submit" class="btn btn-info w-100">
                            <i class="bi bi-box-arrow-right me-1"></i>Registrar Salida
                        </button>
                    </form>
                    <% } %>
                </div>
            </div>
        </div>
    </div>
    <% } %>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
