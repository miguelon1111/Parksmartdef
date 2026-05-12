package com.nisacasa.parksmart;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

/**
 * Representa un usuario del sistema con rol ADMIN u OPERADOR.
 */
public class Usuario {

    public enum Rol { ADMIN, OPERADOR }

    private String username;
    private String passwordHash;
    private Rol rol;
    private String nombre;

    public Usuario() {}

    public Usuario(String username, String passwordPlano, Rol rol, String nombre) {
        this.username = username.toLowerCase().trim();
        this.passwordHash = hashSHA256(passwordPlano);
        this.rol = rol;
        this.nombre = nombre;
    }

    public boolean verificarPassword(String passwordPlano) {
        return passwordHash.equals(hashSHA256(passwordPlano));
    }

    public String toLine() {
        return username + "|" + passwordHash + "|" + rol.name() + "|" + (nombre != null ? nombre : "");
    }

    public static Usuario fromLine(String linea) {
        if (linea == null || linea.trim().isEmpty() || linea.startsWith("#")) return null;
        String[] p = linea.split("\\|", -1);
        if (p.length < 4) return null;
        Usuario u = new Usuario();
        u.username     = p[0].trim();
        u.passwordHash = p[1].trim();
        u.rol          = Rol.valueOf(p[2].trim());
        u.nombre       = p[3].trim();
        return u;
    }

    public static String hashSHA256(String texto) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] bytes = md.digest(texto.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte b : bytes) sb.append(String.format("%02x", b));
            return sb.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("SHA-256 no disponible", e);
        }
    }

    public boolean isAdmin() { return rol == Rol.ADMIN; }

    public String getUsername() { return username; }
    public void setUsername(String u) { this.username = u; }
    public String getPasswordHash() { return passwordHash; }
    public void setPasswordHash(String h) { this.passwordHash = h; }
    public Rol getRol() { return rol; }
    public void setRol(Rol r) { this.rol = r; }
    public String getNombre() { return nombre; }
    public void setNombre(String n) { this.nombre = n; }
    public String getRolLabel() { return rol == Rol.ADMIN ? "Administrador" : "Operador"; }
}
