package com.nisacasa.parksmart;

import javax.servlet.ServletContext;
import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

/**
 * Listener del ciclo de vida de la aplicación.
 * Inicializa GestionarParqueadero al arrancar y persiste datos al apagar.
 * Registrado solo en web.xml (sin @WebListener para evitar doble-registro).
 */
public class AppContextListener implements ServletContextListener {

    private static final String DATA_DIR;

    static {
        String os = System.getProperty("os.name", "").toLowerCase();
        DATA_DIR = (os.contains("win") || os.contains("mac"))
                ? System.getProperty("user.home") + java.io.File.separator + "ParkSmartData"
                : "/tmp/parksmart";
    }

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        ServletContext ctx = sce.getServletContext();
        ctx.log("[ParkSmart] Inicializando. Data dir: " + DATA_DIR);

        copiarSemilla(ctx, "WEB-INF/data/usuarios.txt",       DATA_DIR + "/usuarios.txt");
        copiarSemilla(ctx, "WEB-INF/data/tarifas.properties", DATA_DIR + "/tarifas.properties");

        GestionarParqueadero gestionar = new GestionarParqueadero();
        gestionar.cargarDesdeArchivos(DATA_DIR);

        Path raiz = encontrarRaizProyecto(ctx);
        if (raiz != null) {
            Path historialTxt = raiz.resolve("historial.txt");
            gestionar.setHistorialTxtPath(historialTxt);
            ctx.log("[ParkSmart] historial.txt → " + historialTxt.toAbsolutePath());
        } else {
            gestionar.setHistorialTxtPath(Paths.get(DATA_DIR, "historial.txt"));
            ctx.log("[ParkSmart] historial.txt → " + DATA_DIR + "/historial.txt");
        }

        ctx.setAttribute(GestionarParqueadero.CTX_KEY, gestionar);
        ctx.log("[ParkSmart] Sistema listo. Usuarios: " + gestionar.listarUsuarios().size());
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        GestionarParqueadero gestionar = (GestionarParqueadero)
                sce.getServletContext().getAttribute(GestionarParqueadero.CTX_KEY);
        if (gestionar != null) {
            gestionar.persistir();
            sce.getServletContext().log("[ParkSmart] Estado final persistido.");
        }
    }

    private void copiarSemilla(ServletContext ctx, String recurso, String destino) {
        try (InputStream is = ctx.getResourceAsStream("/" + recurso)) {
            if (is != null) ArchivoUtil.copiarRecursoSiNoExiste(is, Paths.get(destino));
        } catch (Exception e) {
            ctx.log("[ParkSmart] Error copiando semilla " + recurso + ": " + e.getMessage());
        }
    }

    private Path encontrarRaizProyecto(ServletContext ctx) {
        String webRoot = ctx.getRealPath("/");
        if (webRoot == null) return null;
        Path p = Paths.get(webRoot);
        for (int i = 0; i < 6; i++) {
            p = p.getParent();
            if (p == null) break;
            if (Files.exists(p.resolve("pom.xml"))) return p;
        }
        return null;
    }
}
