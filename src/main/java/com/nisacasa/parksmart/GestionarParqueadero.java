package com.nisacasa.parksmart;

import java.nio.file.Path;
import java.nio.file.Paths;
import java.time.LocalDateTime;
import java.util.*;

/**
 * Clase central del sistema ParkSmart.
 * Contiene TODOS los datos y TODA la lógica de negocio del parqueadero.
 * Los servlets son puentes delgados que solo llaman métodos de esta clase.
 *
 * Patrón del profe: equivalente a GestionarPokemon en Pokedesk.
 */
public class GestionarParqueadero {

    public static final String CTX_KEY = "gestionar";

    private final ListaDobleEnlazada<Vehiculo> listaActivos;
    private final List<Vehiculo> historial;
    private final List<Usuario> usuarios;
    private final Map<String, Double> tarifas;
    private int contadorTurno;
    private int capacidadMaxima;
    private String dataDir;
    private java.nio.file.Path historialTxtPath;

    private static final String FILE_ACTIVOS  = "vehiculos_activos.csv";
    private static final String FILE_HISTORIAL = "historial.csv";
    private static final String FILE_TARIFAS   = "tarifas.properties";
    private static final String FILE_USUARIOS  = "usuarios.txt";

    public GestionarParqueadero() {
        this.listaActivos  = new ListaDobleEnlazada<>();
        this.historial     = new ArrayList<>();
        this.usuarios      = new ArrayList<>();
        this.tarifas       = new LinkedHashMap<>();
        this.contadorTurno = 1;
        this.capacidadMaxima = 50;
    }

    // ─── Inicialización y persistencia ──────────────────────────────────────

    public void cargarDesdeArchivos(String dir) {
        this.dataDir = dir;
        Path d = Paths.get(dir);
        ArchivoUtil.crearDirectorioSiNoExiste(d);

        Map<String, Double> t = ArchivoUtil.leerTarifas(d.resolve(FILE_TARIFAS));
        tarifas.clear();
        tarifas.putAll(t);
        if (tarifas.containsKey("capacidad.maxima")) {
            capacidadMaxima = tarifas.get("capacidad.maxima").intValue();
        }
        if (tarifas.isEmpty()) setTarifasDefecto();

        List<Usuario> u = ArchivoUtil.leerUsuarios(d.resolve(FILE_USUARIOS));
        usuarios.clear();
        usuarios.addAll(u);
        if (usuarios.isEmpty()) {
            usuarios.add(new Usuario("admin", "admin123", Usuario.Rol.ADMIN, "Administrador"));
            System.out.println("[ParkSmart] usuarios.txt vacío; creado admin/admin123 por defecto.");
        }

        List<Vehiculo> hist = ArchivoUtil.leerHistorial(d.resolve(FILE_HISTORIAL));
        historial.clear();
        historial.addAll(hist);

        List<Vehiculo> activos = ArchivoUtil.leerVehiculos(d.resolve(FILE_ACTIVOS));
        while (!listaActivos.isEmpty()) listaActivos.eliminarInicio();
        for (Vehiculo v : activos) listaActivos.insertarAlFinal(v);

        for (Vehiculo v : activos) {
            if (v.getNumeroTurno() >= contadorTurno) contadorTurno = v.getNumeroTurno() + 1;
        }
        for (Vehiculo v : hist) {
            if (v.getNumeroTurno() >= contadorTurno) contadorTurno = v.getNumeroTurno() + 1;
        }
    }

    public void persistir() {
        if (dataDir == null) return;
        Path d = Paths.get(dataDir);
        ArchivoUtil.guardarVehiculos(d.resolve(FILE_ACTIVOS), listaActivos.listarAdelante());
        ArchivoUtil.guardarHistorial(d.resolve(FILE_HISTORIAL), historial);
        ArchivoUtil.guardarTarifas(d.resolve(FILE_TARIFAS), tarifas);
        ArchivoUtil.guardarUsuarios(d.resolve(FILE_USUARIOS), usuarios);
    }

    public void setHistorialTxtPath(java.nio.file.Path path) {
        this.historialTxtPath = path;
    }

    // ─── RF1: Ingreso normal (insertarAlFinal) ───────────────────────────────

    public Vehiculo registrarIngresoNormal(String placa, Vehiculo.Tipo tipo,
                                           String propietario, String espacio) {
        validarIngreso(placa);
        Vehiculo v = new Vehiculo(placa, tipo, propietario, espacio, false, null);
        v.setNumeroTurno(contadorTurno++);
        listaActivos.insertarAlFinal(v);
        persistir();
        ArchivoUtil.agregarLineaHistorialTxt(historialTxtPath, v, "INGRESO");
        return v;
    }

    // ─── RF2: Ingreso prioritario (insertarAlInicio) ─────────────────────────

    public Vehiculo registrarIngresoPrioritario(String placa, Vehiculo.Tipo tipo,
                                                String propietario, String espacio,
                                                String motivo) {
        validarIngreso(placa);
        Vehiculo v = new Vehiculo(placa, tipo, propietario, espacio, true, motivo);
        v.setNumeroTurno(contadorTurno++);
        listaActivos.insertarAlInicio(v);
        persistir();
        ArchivoUtil.agregarLineaHistorialTxt(historialTxtPath, v, "INGRESO");
        return v;
    }

    // ─── RF3: Salida del primer vehículo (eliminarInicio) ────────────────────

    public Vehiculo registrarSalidaPrimero(String metodoPago) {
        if (listaActivos.isEmpty()) return null;
        Vehiculo v = listaActivos.eliminarInicio();
        finalizarSalida(v, metodoPago);
        return v;
    }

    // ─── RF4: Salida del último vehículo (eliminarFinal) ─────────────────────

    public Vehiculo registrarSalidaUltimo(String metodoPago) {
        if (listaActivos.isEmpty()) return null;
        Vehiculo v = listaActivos.eliminarFinal();
        finalizarSalida(v, metodoPago);
        return v;
    }

    private void finalizarSalida(Vehiculo v, String metodoPago) {
        v.setHoraSalida(LocalDateTime.now());
        v.setMetodoPago(metodoPago);
        v.setValorCobrado(calcularCobro(v));
        historial.add(v);
        persistir();
        ArchivoUtil.agregarLineaHistorialTxt(historialTxtPath, v, "SALIDA");
    }

    // ─── RF5: Listar activos (listarAdelante) ────────────────────────────────

    public List<Vehiculo> listarActivos() {
        return listaActivos.listarAdelante();
    }

    // ─── RF6: Listar historial reciente (listarAtras) ────────────────────────

    public List<Vehiculo> listarRecientes() {
        List<Vehiculo> resultado = new ArrayList<>(historial);
        Collections.reverse(resultado);
        return resultado;
    }

    // ─── Salida por placa (cualquier vehículo) ───────────────────────────────

    public Vehiculo registrarSalidaPorPlaca(String placa, String metodoPago) {
        String p = placa.toUpperCase().trim();
        Vehiculo v = listaActivos.eliminarPorPredicado(veh -> veh.getPlaca().equals(p));
        if (v != null) finalizarSalida(v, metodoPago);
        return v;
    }

    // ─── Editar vehículo ─────────────────────────────────────────────────────

    public boolean actualizarVehiculo(String placaOriginal, String nuevaPlaca,
                                      Vehiculo.Tipo tipo, String propietario,
                                      String espacio, boolean esPrioritario, String motivo) {
        String po = placaOriginal.toUpperCase().trim();
        String pn = nuevaPlaca.toUpperCase().trim();
        Vehiculo v = listaActivos.buscar(veh -> veh.getPlaca().equals(po));
        if (v == null) return false;
        if (!pn.equals(po)) {
            if (listaActivos.buscar(veh -> veh.getPlaca().equals(pn)) != null) return false;
        }
        v.setPlaca(pn);
        v.setTipo(tipo);
        v.setPropietario(propietario);
        v.setEspacioAsignado(espacio);
        v.setEsPrioritario(esPrioritario);
        v.setMotivoPrioridad(esPrioritario ? motivo : null);
        persistir();
        return true;
    }

    public boolean eliminarTurnoPorPlaca(String placa) {
        String p = placa.toUpperCase().trim();
        Vehiculo v = listaActivos.eliminarPorPredicado(veh -> veh.getPlaca().equals(p));
        if (v != null) { persistir(); return true; }
        return false;
    }

    // ─── RF7: Buscar por placa ────────────────────────────────────────────────

    public Vehiculo buscarPorPlaca(String placa) {
        if (placa == null) return null;
        String p = placa.toUpperCase().trim();
        return listaActivos.buscar(v -> v.getPlaca().equals(p));
    }

    // ─── RF8: Tarifas ─────────────────────────────────────────────────────────

    public void actualizarTarifas(double tCarro, double tMoto, double tCamioneta,
                                   double minCarro, double minMoto, double minCamioneta,
                                   int capacidad) {
        tarifas.put("tarifa.carro", tCarro);
        tarifas.put("tarifa.moto", tMoto);
        tarifas.put("tarifa.camioneta", tCamioneta);
        tarifas.put("tarifa.minimo.carro", minCarro);
        tarifas.put("tarifa.minimo.moto", minMoto);
        tarifas.put("tarifa.minimo.camioneta", minCamioneta);
        tarifas.put("capacidad.maxima", (double) capacidad);
        this.capacidadMaxima = capacidad;
        persistir();
    }

    // ─── RF9: Historial ───────────────────────────────────────────────────────

    public List<Vehiculo> getHistorial() {
        return Collections.unmodifiableList(historial);
    }

    public String getDataDir() { return dataDir; }

    // ─── RF10: Autenticación ──────────────────────────────────────────────────

    public Usuario autenticar(String username, String password) {
        String user = username != null ? username.toLowerCase().trim() : "";
        for (Usuario u : usuarios) {
            if (u.getUsername().equals(user) && u.verificarPassword(password)) return u;
        }
        return null;
    }

    public List<Usuario> listarUsuarios() {
        return Collections.unmodifiableList(usuarios);
    }

    public boolean crearUsuario(String username, String password, Usuario.Rol rol, String nombre) {
        String user = username.toLowerCase().trim();
        for (Usuario u : usuarios) {
            if (u.getUsername().equals(user)) return false;
        }
        usuarios.add(new Usuario(user, password, rol, nombre));
        persistir();
        return true;
    }

    public boolean eliminarUsuario(String username) {
        String user = username.toLowerCase().trim();
        boolean ok = usuarios.removeIf(u -> u.getUsername().equals(user));
        if (ok) persistir();
        return ok;
    }

    // ─── Cálculo de cobro ─────────────────────────────────────────────────────

    public double calcularCobro(Vehiculo v) {
        long horas = v.getHorasEstadia();
        String tipoKey = "tarifa." + v.getTipo().name().toLowerCase();
        String minKey  = "tarifa.minimo." + v.getTipo().name().toLowerCase();
        double tarifaHora = tarifas.getOrDefault(tipoKey, 3000.0);
        double tarifaMin  = tarifas.getOrDefault(minKey,  1500.0);
        return Math.max(horas * tarifaHora, tarifaMin);
    }

    // ─── Getters de estado ────────────────────────────────────────────────────

    public int getVehiculosActivos()            { return listaActivos.getTamanio(); }
    public int getCapacidadMaxima()             { return capacidadMaxima; }
    public Map<String, Double> getTarifas()     { return Collections.unmodifiableMap(tarifas); }
    public Vehiculo getPrimero()                { return listaActivos.verPrimero(); }
    public Vehiculo getUltimo()                 { return listaActivos.verUltimo(); }
    public boolean hayEspacio()                 { return listaActivos.getTamanio() < capacidadMaxima; }

    // ─── Privado ──────────────────────────────────────────────────────────────

    private void validarIngreso(String placa) {
        if (!hayEspacio())
            throw new IllegalStateException("El parqueadero está lleno (cap: " + capacidadMaxima + ")");
        String p = placa.toUpperCase().trim();
        if (listaActivos.buscar(v -> v.getPlaca().equals(p)) != null)
            throw new IllegalArgumentException("El vehículo " + p + " ya está en el parqueadero.");
    }

    private void setTarifasDefecto() {
        tarifas.put("tarifa.carro", 3000.0);
        tarifas.put("tarifa.moto", 1500.0);
        tarifas.put("tarifa.camioneta", 4000.0);
        tarifas.put("tarifa.minimo.carro", 1500.0);
        tarifas.put("tarifa.minimo.moto", 1000.0);
        tarifas.put("tarifa.minimo.camioneta", 2000.0);
        tarifas.put("capacidad.maxima", 50.0);
    }
}
