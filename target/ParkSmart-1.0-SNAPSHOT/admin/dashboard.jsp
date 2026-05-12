<%@page contentType="text/html;charset=UTF-8"%>
<%@page import="com.nisacasa.parksmart.Usuario"%>
<%
    String __ctx = request.getContextPath();
    int totalActivos   = request.getAttribute("totalActivos")   != null ? (Integer) request.getAttribute("totalActivos")   : 0;
    int capacidad      = request.getAttribute("capacidad")      != null ? (Integer) request.getAttribute("capacidad")      : 50;
    int totalHistorial = request.getAttribute("totalHistorial") != null ? (Integer) request.getAttribute("totalHistorial") : 0;
    int espaciosLibres = capacidad - totalActivos;
    int pct = capacidad > 0 ? (int) Math.round((totalActivos * 100.0) / capacidad) : 0;
    String barColor = pct >= 90 ? "#ef4444" : pct >= 70 ? "#f59e0b" : "#10b981";
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>ParkSmart — Admin</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
  <link href="<%= __ctx %>/css/parksmart.css" rel="stylesheet">
</head>
<body>
<%@ include file="/WEB-INF/includes/navbar.jsp" %>

<div class="ps-page">
  <!-- Header -->
  <div class="d-flex align-items-start justify-content-between mb-4 flex-wrap gap-3">
    <div>
      <h1 class="ps-page-title">Panel de Administrador</h1>
      <p class="ps-page-sub">Control total del sistema · ParkSmart</p>
    </div>
    <div class="d-flex gap-2">
      <a href="<%= __ctx %>/operador/vehiculo"
         class="btn btn-primary btn-sm d-flex align-items-center gap-1">
        <i class="bi bi-plus-lg"></i> Nuevo ingreso
      </a>
      <a href="<%= __ctx %>/admin/historial"
         class="btn btn-outline-secondary btn-sm d-flex align-items-center gap-1">
        <i class="bi bi-clock-history"></i> Historial
      </a>
    </div>
  </div>

  <!-- Stats row -->
  <div class="row g-3 mb-4">
    <div class="col-6 col-lg-3">
      <div class="ps-stat ps-stat--blue">
        <div class="ps-stat__icon"><i class="bi bi-car-front-fill"></i></div>
        <div class="ps-stat__value"><%= totalActivos %></div>
        <div class="ps-stat__label">Vehículos activos</div>
      </div>
    </div>
    <div class="col-6 col-lg-3">
      <div class="ps-stat ps-stat--green">
        <div class="ps-stat__icon"><i class="bi bi-p-square-fill"></i></div>
        <div class="ps-stat__value"><%= espaciosLibres %></div>
        <div class="ps-stat__label">Espacios libres</div>
      </div>
    </div>
    <div class="col-6 col-lg-3">
      <div class="ps-stat ps-stat--amber">
        <div class="ps-stat__icon"><i class="bi bi-grid-3x3-gap-fill"></i></div>
        <div class="ps-stat__value"><%= capacidad %></div>
        <div class="ps-stat__label">Capacidad</div>
      </div>
    </div>
    <div class="col-6 col-lg-3">
      <div class="ps-stat ps-stat--purple">
        <div class="ps-stat__icon"><i class="bi bi-clock-history"></i></div>
        <div class="ps-stat__value"><%= totalHistorial %></div>
        <div class="ps-stat__label">Total atendidos</div>
      </div>
    </div>
  </div>

  <!-- Capacity bar -->
  <div class="ps-capacity mb-5">
    <div class="d-flex justify-content-between align-items-center mb-1">
      <span style="font-size:.82rem;font-weight:600;color:var(--text-secondary);">Ocupación del parqueadero</span>
      <span style="font-size:.82rem;color:var(--text-secondary);"><%= totalActivos %> / <%= capacidad %></span>
    </div>
    <div class="ps-capacity__bar">
      <div class="ps-capacity__fill" style="width:<%= pct %>%;background:<%= barColor %>;"></div>
    </div>
    <div style="font-size:.72rem;color:var(--text-muted);margin-top:.4rem;"><%= pct %>% ocupado</div>
  </div>

  <!-- Módulos: Operaciones -->
  <p class="ps-section-label">Operaciones</p>
  <div class="row g-3 mb-4">
    <div class="col-6 col-md-3">
      <a href="<%= __ctx %>/operador/vehiculo" class="ps-action ps-action--blue">
        <div class="ps-action__icon"><i class="bi bi-car-front"></i></div>
        <div class="ps-action__title">Ingreso Normal</div>
        <div class="ps-action__sub">Insertar al final</div>
        <span class="ps-action__tag tag-blue">RF1</span>
      </a>
    </div>
    <div class="col-6 col-md-3">
      <a href="<%= __ctx %>/operador/vehiculo?action=prioritario" class="ps-action ps-action--red">
        <div class="ps-action__icon"><i class="bi bi-lightning-fill"></i></div>
        <div class="ps-action__title">Prioritario</div>
        <div class="ps-action__sub">Insertar al inicio</div>
        <span class="ps-action__tag tag-red">RF2</span>
      </a>
    </div>
    <div class="col-6 col-md-3">
      <a href="<%= __ctx %>/operador/salida" class="ps-action ps-action--amber">
        <div class="ps-action__icon"><i class="bi bi-arrow-right-circle-fill"></i></div>
        <div class="ps-action__title">Salidas</div>
        <div class="ps-action__sub">Eliminar inicio / final</div>
        <span class="ps-action__tag tag-amber">RF3 / RF4</span>
      </a>
    </div>
    <div class="col-6 col-md-3">
      <a href="<%= __ctx %>/operador/consulta" class="ps-action ps-action--cyan">
        <div class="ps-action__icon"><i class="bi bi-table"></i></div>
        <div class="ps-action__title">Ver Activos</div>
        <div class="ps-action__sub">Listar adelante</div>
        <span class="ps-action__tag tag-cyan">RF5</span>
      </a>
    </div>
    <div class="col-6 col-md-3">
      <a href="<%= __ctx %>/operador/buscar" class="ps-action ps-action--green">
        <div class="ps-action__icon"><i class="bi bi-search"></i></div>
        <div class="ps-action__title">Buscar Placa</div>
        <div class="ps-action__sub">Búsqueda lineal</div>
        <span class="ps-action__tag tag-green">RF7</span>
      </a>
    </div>
    <div class="col-6 col-md-3">
      <a href="<%= __ctx %>/admin/historial" class="ps-action ps-action--purple">
        <div class="ps-action__icon"><i class="bi bi-arrow-left-right"></i></div>
        <div class="ps-action__title">Historial</div>
        <div class="ps-action__sub">Listar atrás</div>
        <span class="ps-action__tag tag-purple">RF6</span>
      </a>
    </div>
  </div>

  <!-- Módulos: Administración -->
  <p class="ps-section-label">Administración</p>
  <div class="row g-3">
    <div class="col-6 col-md-4">
      <a href="<%= __ctx %>/admin/tarifas" class="ps-action ps-action--pink">
        <div class="ps-action__icon"><i class="bi bi-currency-dollar"></i></div>
        <div class="ps-action__title">Configurar Tarifas</div>
        <div class="ps-action__sub">Precios por hora · tarifas mínimas · capacidad</div>
        <span class="ps-action__tag tag-pink">RF8 · Persistencia</span>
      </a>
    </div>
    <div class="col-6 col-md-4">
      <a href="<%= __ctx %>/admin/historial" class="ps-action ps-action--cyan">
        <div class="ps-action__icon"><i class="bi bi-clock-history"></i></div>
        <div class="ps-action__title">Historial de Salidas</div>
        <div class="ps-action__sub">Ver operaciones · guardado auto en historial.txt</div>
        <span class="ps-action__tag tag-cyan">RF6 · Persistencia TXT</span>
      </a>
    </div>
    <div class="col-6 col-md-4">
      <a href="<%= __ctx %>/admin/usuarios" class="ps-action ps-action--purple">
        <div class="ps-action__icon"><i class="bi bi-people"></i></div>
        <div class="ps-action__title">Gestión de Usuarios</div>
        <div class="ps-action__sub">Crear y administrar accesos al sistema</div>
        <span class="ps-action__tag tag-purple">RF10 · Roles</span>
      </a>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
