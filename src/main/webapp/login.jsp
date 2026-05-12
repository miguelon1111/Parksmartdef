<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>ParkSmart — Iniciar sesión</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
  <link href="<%= request.getContextPath() %>/css/parksmart.css" rel="stylesheet">
</head>
<body>
<div class="ps-auth-wrap">
  <div class="ps-auth-card">
    <!-- Logo -->
    <div class="text-center mb-4">
      <div class="ps-auth-logo"><i class="bi bi-p-circle-fill text-white"></i></div>
      <h1 style="font-size:1.4rem;font-weight:700;color:var(--text-primary);letter-spacing:-.3px;">ParkSmart</h1>
      <p style="font-size:.82rem;color:var(--text-secondary);margin-top:.2rem;">Sistema de Gestión de Parqueadero</p>
    </div>

    <% if ("1".equals(request.getParameter("registrado"))) { %>
    <div class="alert alert-success mb-3">
      <i class="bi bi-check-circle-fill me-1"></i>Cuenta creada. Ahora puedes ingresar.
    </div>
    <% } %>
    <% if (request.getAttribute("error") != null) { %>
    <div class="alert alert-danger mb-3">
      <i class="bi bi-exclamation-triangle-fill me-1"></i><%= request.getAttribute("error") %>
    </div>
    <% } %>

    <form method="post" action="<%= request.getContextPath() %>/login">
      <div class="mb-3">
        <label class="form-label">Usuario</label>
        <div class="input-group">
          <span class="input-group-text"><i class="bi bi-person"></i></span>
          <input type="text" name="username" class="form-control"
                 placeholder="Nombre de usuario" required autofocus>
        </div>
      </div>
      <div class="mb-4">
        <label class="form-label">Contraseña</label>
        <div class="input-group">
          <span class="input-group-text"><i class="bi bi-lock"></i></span>
          <input type="password" name="password" class="form-control"
                 placeholder="Contraseña" required>
        </div>
      </div>
      <button type="submit" class="btn btn-primary w-100 mb-3" style="height:40px;">
        <i class="bi bi-box-arrow-in-right me-1"></i>Iniciar sesión
      </button>
      <div class="text-center" style="font-size:.82rem;">
        <a href="<%= request.getContextPath() %>/registro"
           style="color:var(--text-secondary);text-decoration:none;">
          ¿No tienes cuenta?
          <span style="color:var(--blue);">Regístrate como operador</span>
        </a>
      </div>
    </form>

    <div class="ps-divider"></div>
    <div class="ps-hint">
      <div style="font-size:.75rem;font-weight:600;color:var(--text-muted);margin-bottom:.4rem;letter-spacing:.06em;">ACCESO POR DEFECTO</div>
      <div class="d-flex justify-content-between align-items-center">
        <span style="color:var(--text-secondary);font-size:.82rem;">Administrador</span>
        <div class="d-flex gap-2">
          <code>admin</code>
          <span style="color:var(--text-muted);">/</span>
          <code>admin123</code>
        </div>
      </div>
    </div>
  </div>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
