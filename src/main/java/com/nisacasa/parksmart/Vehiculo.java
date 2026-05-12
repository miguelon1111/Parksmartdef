package com.nisacasa.parksmart;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/**
 * Representa un vehículo dentro del sistema ParkSmart.
 */
public class Vehiculo {

    public enum Tipo { CARRO, MOTO, CAMIONETA }

    private static final DateTimeFormatter FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    private String placa;
    private Tipo tipo;
    private String propietario;
    private String espacioAsignado;
    private LocalDateTime horaIngreso;
    private boolean esPrioritario;
    private String motivoPrioridad;
    private int numeroTurno;
    private String metodoPago;
    private LocalDateTime horaSalida;
    private double valorCobrado;

    public Vehiculo() {}

    public Vehiculo(String placa, Tipo tipo, String propietario, String espacioAsignado,
                    boolean esPrioritario, String motivoPrioridad) {
        this.placa = placa.toUpperCase().trim();
        this.tipo = tipo;
        this.propietario = propietario;
        this.espacioAsignado = espacioAsignado;
        this.esPrioritario = esPrioritario;
        this.motivoPrioridad = motivoPrioridad;
        this.horaIngreso = LocalDateTime.now();
    }

    public String toCSV() {
        return String.join(",",
                placa, tipo.name(), safe(propietario), safe(espacioAsignado),
                horaIngreso != null ? horaIngreso.format(FMT) : "",
                String.valueOf(esPrioritario), safe(motivoPrioridad),
                String.valueOf(numeroTurno), safe(metodoPago),
                horaSalida != null ? horaSalida.format(FMT) : "",
                String.valueOf(valorCobrado)
        );
    }

    public static Vehiculo fromCSV(String linea) {
        if (linea == null || linea.trim().isEmpty() || linea.startsWith("#")) return null;
        String sep = linea.contains(",") ? "," : "\\|";
        String[] p = linea.split(sep, -1);
        if (p.length < 11) return null;
        try {
            Vehiculo v = new Vehiculo();
            v.placa           = p[0].trim();
            v.tipo            = Tipo.valueOf(p[1].trim());
            v.propietario     = p[2].trim();
            v.espacioAsignado = p[3].trim();
            v.horaIngreso     = p[4].trim().isEmpty() ? null : LocalDateTime.parse(p[4].trim(), FMT);
            v.esPrioritario   = Boolean.parseBoolean(p[5].trim());
            v.motivoPrioridad = p[6].trim();
            v.numeroTurno     = parseInt(p[7].trim());
            v.metodoPago      = p[8].trim();
            v.horaSalida      = p[9].trim().isEmpty() ? null : LocalDateTime.parse(p[9].trim(), FMT);
            v.valorCobrado    = parseDouble(p[10].trim());
            return v;
        } catch (Exception e) {
            System.err.println("[Vehiculo] Error CSV: " + linea);
            return null;
        }
    }

    public long getMinutosEstadia() {
        LocalDateTime fin = horaSalida != null ? horaSalida : LocalDateTime.now();
        return java.time.Duration.between(horaIngreso, fin).toMinutes();
    }

    public long getHorasEstadia() {
        return Math.max(1, (long) Math.ceil(getMinutosEstadia() / 60.0));
    }

    public String getTipoLabel() {
        switch (tipo) {
            case CARRO: return "Carro";
            case MOTO: return "Moto";
            case CAMIONETA: return "Camioneta";
            default: return tipo.name();
        }
    }

    private static String safe(String s) { return s != null ? s : ""; }
    private static int parseInt(String s) { try { return Integer.parseInt(s); } catch (Exception e) { return 0; } }
    private static double parseDouble(String s) { try { return Double.parseDouble(s); } catch (Exception e) { return 0.0; } }

    // Getters y Setters
    public String getPlaca() { return placa; }
    public void setPlaca(String placa) { this.placa = placa != null ? placa.toUpperCase().trim() : null; }
    public Tipo getTipo() { return tipo; }
    public void setTipo(Tipo tipo) { this.tipo = tipo; }
    public String getPropietario() { return propietario; }
    public void setPropietario(String propietario) { this.propietario = propietario; }
    public String getEspacioAsignado() { return espacioAsignado; }
    public void setEspacioAsignado(String esp) { this.espacioAsignado = esp; }
    public LocalDateTime getHoraIngreso() { return horaIngreso; }
    public void setHoraIngreso(LocalDateTime h) { this.horaIngreso = h; }
    public String getHoraIngresoFormateada() { return horaIngreso != null ? horaIngreso.format(FMT) : "-"; }
    public boolean isEsPrioritario() { return esPrioritario; }
    public void setEsPrioritario(boolean b) { this.esPrioritario = b; }
    public String getMotivoPrioridad() { return motivoPrioridad; }
    public void setMotivoPrioridad(String m) { this.motivoPrioridad = m; }
    public int getNumeroTurno() { return numeroTurno; }
    public void setNumeroTurno(int n) { this.numeroTurno = n; }
    public String getMetodoPago() { return metodoPago; }
    public void setMetodoPago(String m) { this.metodoPago = m; }
    public LocalDateTime getHoraSalida() { return horaSalida; }
    public void setHoraSalida(LocalDateTime h) { this.horaSalida = h; }
    public String getHoraSalidaFormateada() { return horaSalida != null ? horaSalida.format(FMT) : "-"; }
    public double getValorCobrado() { return valorCobrado; }
    public void setValorCobrado(double v) { this.valorCobrado = v; }
}
