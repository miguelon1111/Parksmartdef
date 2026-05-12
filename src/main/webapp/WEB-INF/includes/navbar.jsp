<%
    // __ctx ya está declarado por el JSP que incluye este archivo
    com.nisacasa.parksmart.Usuario __u =
        (com.nisacasa.parksmart.Usuario) session.getAttribute("usuario");
    boolean __isAdmin = (__u != null && __u.isAdmin());
    String __uri = request.getRequestURI();
    // helper to mark active link
    java.util.function.Function<String,String> active = path ->
        __uri.contains(path) ? " active" : "";
%>
<nav class="ps-navbar navbar navbar-expand-lg">
  <div class="container-fluid">
    <a class="navbar-brand d-flex align-items-center gap-2" href="<%= __ctx + (__isAdmin ? "/admin/dashboard" : "/operador/dashboard") %>">
      <span style="width:28px;height:28px;background:linear-gradient(135deg,#3b82f6,#6366f1);border-radius:8px;display:flex;align-items:center;justify-content:center;font-size:.8rem;font-weight:800;color:#fff;">P</span>
      ParkSmart
    </a>

    <button class="navbar-toggler border-0" type="button" data-bs-toggle="collapse" data-bs-target="#psNav"
            style="color:var(--text-secondary)">
      <i class="bi bi-list fs-5"></i>
    </button>

    <div class="collapse navbar-collapse" id="psNav">
      <ul class="navbar-nav me-auto gap-1">
        <% if (__isAdmin) { %>
        <li class="nav-item">
          <a class="nav-link<%= active.apply("/admin/dashboard") %>" href="<%= __ctx %>/admin/dashboard">
            <i class="bi bi-grid-1x2 me-1"></i>Dashboard
          </a>
        </li>
        <li class="nav-item">
          <a class="nav-link<%= active.apply("/operador/vehiculo") %>" href="<%= __ctx %>/operador/vehiculo">
            <i class="bi bi-car-front me-1"></i>Ingresos
          </a>
        </li>
        <li class="nav-item">
          <a class="nav-link<%= active.apply("/operador/salida") %>" href="<%= __ctx %>/operador/salida">
            <i class="bi bi-arrow-right-circle me-1"></i>Salidas
          </a>
        </li>
        <li class="nav-item">
          <a class="nav-link<%= active.apply("/operador/consulta") %>" href="<%= __ctx %>/operador/consulta">
            <i class="bi bi-table me-1"></i>Activos
          </a>
        </li>
        <li class="nav-item">
          <a class="nav-link<%= active.apply("/operador/buscar") %>" href="<%= __ctx %>/operador/buscar">
            <i class="bi bi-search me-1"></i>Buscar
          </a>
        </li>
        <li class="nav-item dropdown">
          <a class="nav-link dropdown-toggle" href="#" data-bs-toggle="dropdown">
            <i class="bi bi-sliders me-1"></i>Administrar
          </a>
          <ul class="dropdown-menu">
            <li><a class="dropdown-item" href="<%= __ctx %>/admin/tarifas">
              <i class="bi bi-currency-dollar me-2"></i>Tarifas
            </a></li>
            <li><a class="dropdown-item" href="<%= __ctx %>/admin/historial">
              <i class="bi bi-clock-history me-2"></i>Historial
            </a></li>
            <li><a class="dropdown-item" href="<%= __ctx %>/admin/usuarios">
              <i class="bi bi-people me-2"></i>Usuarios
            </a></li>
          </ul>
        </li>
        <% } else { %>
        <li class="nav-item">
          <a class="nav-link<%= active.apply("/operador/dashboard") %>" href="<%= __ctx %>/operador/dashboard">
            <i class="bi bi-grid-1x2 me-1"></i>Dashboard
          </a>
        </li>
        <li class="nav-item">
          <a class="nav-link<%= active.apply("/operador/vehiculo") %>" href="<%= __ctx %>/operador/vehiculo">
            <i class="bi bi-car-front me-1"></i>Ingreso Normal
          </a>
        </li>
        <li class="nav-item">
          <a class="nav-link" href="<%= __ctx %>/operador/vehiculo?action=prioritario">
            <i class="bi bi-lightning me-1"></i>Prioritario
          </a>
        </li>
        <li class="nav-item">
          <a class="nav-link<%= active.apply("/operador/salida") %>" href="<%= __ctx %>/operador/salida">
            <i class="bi bi-arrow-right-circle me-1"></i>Salidas
          </a>
        </li>
        <li class="nav-item">
          <a class="nav-link<%= active.apply("/operador/consulta") %>" href="<%= __ctx %>/operador/consulta">
            <i class="bi bi-table me-1"></i>Activos
          </a>
        </li>
        <li class="nav-item">
          <a class="nav-link<%= active.apply("/operador/buscar") %>" href="<%= __ctx %>/operador/buscar">
            <i class="bi bi-search me-1"></i>Buscar
          </a>
        </li>
        <% } %>
      </ul>

      <div class="d-flex align-items-center gap-2 ms-2">
        <span class="ps-badge-role <%= __isAdmin ? "ps-badge-admin" : "ps-badge-operador" %>">
          <%= __isAdmin ? "Admin" : "Operador" %>
        </span>
        <span style="font-size:.82rem;color:var(--text-secondary);max-width:120px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">
          <%= __u != null ? __u.getNombre() : "" %>
        </span>
        <a href="<%= __ctx %>/logout"
           class="btn btn-outline-secondary btn-sm d-flex align-items-center gap-1"
           style="height:30px;padding:.2rem .7rem;">
          <i class="bi bi-box-arrow-right" style="font-size:.8rem;"></i>
          <span style="font-size:.78rem;">Salir</span>
        </a>
      </div>
    </div>
  </div>
</nav>
