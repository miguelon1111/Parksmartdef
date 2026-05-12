<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>ParkSmart — Crear cuenta</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
  <link href="<%= request.getContextPath() %>/css/parksmart.css" rel="stylesheet">
</head>
<body>
<div class="ps-auth-wrap">
  <div class="ps-auth-card" style="max-width:460px;">
    <div class="text-center mb-4">
      <div class="ps-auth-logo"><i class="bi bi-person-plus-fill text-white"></i></div>
      <h1 style="font-size:1.3rem;font-weight:700;color:var(--text-primary);letter-spacing:-.3px;">Crear cuenta de Operador</h1>
      <p style="font-size:.8rem;color:var(--text-secondary);margin-top:.2rem;">
        Las cuentas Admin las crea el administrador del sistema.
      </p>
    </div>

    <% if (request.getAttribute("error") != null) { %>
    <div class="alert alert-danger mb-3">
      <i class="bi bi-exclamation-triangle-fill me-1"></i><%= request.getAttribute("error") %>
    </div>
    <% } %>

    <form method="post" action="<%= request.getContextPath() %>/registro">
      <div class="mb-3">
        <label class="form-label">Nombre de usuario</label>
        <div class="input-group">
          <span class="input-group-text"><i class="bi bi-at"></i></span>
          <input type="text" name="username" class="form-control"
                 placeholder="ej: operador1" minlength="3" required autofocus>
        </div>
      </div>
      <div class="mb-3">
        <label class="form-label">Nombre completo</label>
        <div class="input-group">
          <span class="input-group-text"><i class="bi bi-person"></i></span>
          <input type="text" name="nombre" class="form-control"
                 placeholder="Juan Pérez" required>
        </div>
      </div>
      <div class="mb-3">
        <label class="form-label">Contraseña</label>
        <div class="input-group">
          <span class="input-group-text"><i class="bi bi-lock"></i></span>
          <input type="password" name="password" class="form-control"
                 placeholder="Mínimo 4 caracteres" minlength="4" required>
        </div>
      </div>
      <div class="mb-4">
        <label class="form-label">Confirmar contraseña</label>
        <div class="input-group">
          <span class="input-group-text"><i class="bi bi-lock-fill"></i></span>
          <input type="password" name="password2" class="form-control"
                 placeholder="Repetir contraseña" minlength="4" required>
        </div>
      </div>
      <button type="submit" class="btn btn-primary w-100 mb-3" style="height:40px;">
        <i class="bi bi-person-plus-fill me-1"></i>Crear cuenta
      </button>
      <div class="text-center" style="font-size:.82rem;">
        <a href="<%= request.getContextPath() %>/login"
           style="color:var(--text-secondary);text-decoration:none;">
          <i class="bi bi-arrow-left me-1"></i>
          Ya tengo cuenta — <span style="color:var(--blue);">Iniciar sesión</span>
        </a>
      </div>
    </form>
  </div>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
