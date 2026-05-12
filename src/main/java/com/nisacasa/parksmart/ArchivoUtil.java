package com.nisacasa.parksmart;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;

/**
 * Utilidades estáticas de lectura/escritura de archivos CSV y properties.
 * Separado de GestionarParqueadero para no mezclar I/O con lógica de negocio.
 */
public class ArchivoUtil {

    private static final DateTimeFormatter FMT_DT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    // ─── Vehículos activos ───────────────────────────────────────────────────

    public static List<Vehiculo> leerVehiculos(Path archivo) {
        List<Vehiculo> lista = new ArrayList<>();
        if (!Files.exists(archivo)) return lista;
        try (BufferedReader br = Files.newBufferedReader(archivo, StandardCharsets.UTF_8)) {
            String linea;
            while ((linea = br.readLine()) != null) {
                linea = linea.trim();
                if (linea.isEmpty() || linea.startsWith("#")) continue;
                Vehiculo v = Vehiculo.fromCSV(linea);
                if (v != null) lista.add(v);
            }
        } catch (IOException e) {
            System.err.println("[ArchivoUtil] Error leyendo vehículos: " + e.getMessage());
        }
        return lista;
    }

    public static void guardarVehiculos(Path archivo, List<Vehiculo> vehiculos) {
        try {
            crearDirectorioSiNoExiste(archivo.getParent());
            try (BufferedWriter bw = Files.newBufferedWriter(archivo, StandardCharsets.UTF_8,
                    StandardOpenOption.CREATE, StandardOpenOption.TRUNCATE_EXISTING)) {
                bw.write("# ParkSmart - Vehículos Activos");
                bw.newLine();
                bw.write("# placa,tipo,propietario,espacio,horaIngreso,esPrioritario,motivo,turno,metodoPago,horaSalida,valorCobrado");
                bw.newLine();
                for (Vehiculo v : vehiculos) {
                    bw.write(v.toCSV());
                    bw.newLine();
                }
            }
        } catch (IOException e) {
            System.err.println("[ArchivoUtil] Error guardando vehículos: " + e.getMessage());
        }
    }

    // ─── Historial ───────────────────────────────────────────────────────────

    public static List<Vehiculo> leerHistorial(Path archivo) {
        return leerVehiculos(archivo);
    }

    public static void guardarHistorial(Path archivo, List<Vehiculo> historial) {
        guardarVehiculos(archivo, historial);
    }

    // ─── Tarifas ─────────────────────────────────────────────────────────────

    public static Map<String, Double> leerTarifas(Path archivo) {
        Map<String, Double> tarifas = new LinkedHashMap<>();
        if (!Files.exists(archivo)) return tarifas;
        try (BufferedReader br = Files.newBufferedReader(archivo, StandardCharsets.UTF_8)) {
            String linea;
            while ((linea = br.readLine()) != null) {
                linea = linea.trim();
                if (linea.isEmpty() || linea.startsWith("#")) continue;
                String[] p = linea.split("=", 2);
                if (p.length == 2) {
                    try { tarifas.put(p[0].trim(), Double.parseDouble(p[1].trim())); }
                    catch (NumberFormatException ignored) {}
                }
            }
        } catch (IOException e) {
            System.err.println("[ArchivoUtil] Error leyendo tarifas: " + e.getMessage());
        }
        return tarifas;
    }

    public static void guardarTarifas(Path archivo, Map<String, Double> tarifas) {
        try {
            crearDirectorioSiNoExiste(archivo.getParent());
            try (BufferedWriter bw = Files.newBufferedWriter(archivo, StandardCharsets.UTF_8,
                    StandardOpenOption.CREATE, StandardOpenOption.TRUNCATE_EXISTING)) {
                for (Map.Entry<String, Double> e : tarifas.entrySet()) {
                    bw.write(e.getKey() + "=" + e.getValue());
                    bw.newLine();
                }
            }
        } catch (IOException e) {
            System.err.println("[ArchivoUtil] Error guardando tarifas: " + e.getMessage());
        }
    }

    // ─── Usuarios ────────────────────────────────────────────────────────────

    public static List<Usuario> leerUsuarios(Path archivo) {
        List<Usuario> lista = new ArrayList<>();
        if (!Files.exists(archivo)) return lista;
        try (BufferedReader br = Files.newBufferedReader(archivo, StandardCharsets.UTF_8)) {
            String linea;
            while ((linea = br.readLine()) != null) {
                linea = linea.trim();
                if (linea.isEmpty() || linea.startsWith("#")) continue;
                Usuario u = Usuario.fromLine(linea);
                if (u != null) lista.add(u);
            }
        } catch (IOException e) {
            System.err.println("[ArchivoUtil] Error leyendo usuarios: " + e.getMessage());
        }
        return lista;
    }

    public static void guardarUsuarios(Path archivo, List<Usuario> usuarios) {
        try {
            crearDirectorioSiNoExiste(archivo.getParent());
            try (BufferedWriter bw = Files.newBufferedWriter(archivo, StandardCharsets.UTF_8,
                    StandardOpenOption.CREATE, StandardOpenOption.TRUNCATE_EXISTING)) {
                for (Usuario u : usuarios) {
                    bw.write(u.toLine());
                    bw.newLine();
                }
            }
        } catch (IOException e) {
            System.err.println("[ArchivoUtil] Error guardando usuarios: " + e.getMessage());
        }
    }

    // ─── Historial.txt (línea por operación) ─────────────────────────────────

    /**
     * Añade una línea CSV al historial.txt cada vez que hay un ingreso o salida.
     * Cabecera: fecha_hora,operacion,turno,placa,tipo,propietario,estadia_min,cobro,pago,prioridad
     */
    public static void agregarLineaHistorialTxt(Path archivo, Vehiculo v, String tipo) {
        if (archivo == null) return;
        try {
            crearDirectorioSiNoExiste(archivo.getParent());
            boolean esNuevo = !Files.exists(archivo);
            try (BufferedWriter bw = Files.newBufferedWriter(archivo, StandardCharsets.UTF_8,
                    StandardOpenOption.CREATE, StandardOpenOption.APPEND)) {
                if (esNuevo) {
                    bw.write("fecha_hora,operacion,turno,placa,tipo,propietario,estadia_min,cobro,pago,prioridad");
                    bw.newLine();
                }
                String ts = LocalDateTime.now().format(FMT_DT);
                String prioridad = v.isEsPrioritario()
                        ? "PRIORITARIO-" + (v.getMotivoPrioridad() != null ? v.getMotivoPrioridad() : "")
                        : "Normal";
                if ("INGRESO".equals(tipo)) {
                    bw.write(String.join(",", ts, "INGRESO",
                            String.valueOf(v.getNumeroTurno()), v.getPlaca(), v.getTipo().name(),
                            v.getPropietario() != null ? v.getPropietario() : "",
                            "", "", "", prioridad));
                } else {
                    bw.write(String.join(",", ts, "SALIDA",
                            String.valueOf(v.getNumeroTurno()), v.getPlaca(), v.getTipo().name(),
                            v.getPropietario() != null ? v.getPropietario() : "",
                            String.valueOf(v.getMinutosEstadia()),
                            String.format("%.0f", v.getValorCobrado()),
                            v.getMetodoPago() != null ? v.getMetodoPago() : "",
                            prioridad));
                }
                bw.newLine();
            }
        } catch (IOException e) {
            System.err.println("[ArchivoUtil] Error escribiendo historial.txt: " + e.getMessage());
        }
    }

    // ─── Utilidades ──────────────────────────────────────────────────────────

    public static void crearDirectorioSiNoExiste(Path dir) {
        if (dir != null && !Files.exists(dir)) {
            try { Files.createDirectories(dir); }
            catch (IOException e) { System.err.println("[ArchivoUtil] Error creando dir: " + e.getMessage()); }
        }
    }

    public static void copiarRecursoSiNoExiste(InputStream origen, Path destino) {
        if (Files.exists(destino)) return;
        try {
            crearDirectorioSiNoExiste(destino.getParent());
            Files.copy(origen, destino, StandardCopyOption.REPLACE_EXISTING);
        } catch (IOException e) {
            System.err.println("[ArchivoUtil] Error copiando a " + destino + ": " + e.getMessage());
        }
    }
}
