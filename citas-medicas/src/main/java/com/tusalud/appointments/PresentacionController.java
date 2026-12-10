package com.tusalud.appointments;

import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.sql.Types;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import javax.sql.DataSource;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.web.csrf.CsrfToken;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/proyecto")
public class PresentacionController {
    private final DataSource dataSource;
    private final BCryptPasswordEncoder contrasenas = new BCryptPasswordEncoder();

    public PresentacionController(DataSource dataSource) {
        this.dataSource = dataSource;
    }

    @GetMapping("/csrf")
    public Map<String, String> csrf(CsrfToken token) {
        return Map.of("cabecera", token.getHeaderName(), "token", token.getToken());
    }

    @GetMapping("/registros/{tabla}")
    public Map<String, Object> listar(@PathVariable CatalogoCrud tabla,
            @RequestParam(defaultValue = "0") int pagina) throws SQLException {
        if (pagina < 0 || pagina > 100000) throw new IllegalArgumentException("Página inválida.");
        String sql = "SELECT " + String.join(", ", tabla.columnas) + " FROM " + tabla
            + " ORDER BY " + String.join(", ", tabla.claves) + " OFFSET ? ROWS FETCH NEXT 51 ROWS ONLY";
        try (Connection conn = dataSource.getConnection(); var stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, pagina * 50);
            try (ResultSet rs = stmt.executeQuery()) {
                var filas = filas(rs);
                return Map.of("columnas", tabla.columnas, "claves", tabla.claves,
                    "filas", filas.size() > 50 ? filas.subList(0, 50) : filas, "hayMas", filas.size() > 50);
            }
        }
    }

    @PostMapping("/registros/{tabla}")
    public Map<String, String> crear(@PathVariable CatalogoCrud tabla, @RequestBody Cambio cambio)
            throws SQLException {
        return ejecutar(tabla.insertar, cambio);
    }

    @PutMapping("/registros/{tabla}")
    public Map<String, String> actualizar(@PathVariable CatalogoCrud tabla, @RequestBody Cambio cambio)
            throws SQLException {
        return ejecutar(tabla.actualizar, cambio);
    }

    @PostMapping("/registros/{tabla}/eliminar")
    public Map<String, String> eliminar(@PathVariable CatalogoCrud tabla, @RequestBody Cambio cambio)
            throws SQLException {
        return ejecutar(tabla.eliminar, cambio);
    }

    @PostMapping("/citas/cancelar")
    public Map<String, String> cancelar(@RequestBody Cambio cambio) throws SQLException {
        return ejecutar("PD_CANCELAR_CITA $ID_CITA", cambio);
    }

    @PostMapping("/pagos/estado")
    public Map<String, String> estadoPago(@RequestBody Cambio cambio) throws SQLException {
        return ejecutar("PD_ACTUALIZAR_ESTADO_PAGO $ID_PAGO ESTADO", cambio);
    }

    @PostMapping("/citas/estado")
    public Map<String, String> estadoCita(@RequestBody Cambio cambio) throws SQLException {
        String estado = cambio.datos().get("ESTADO");
        if (!List.of("CONFIRMADA", "FINALIZADA").contains(estado == null ? "" : estado)) {
            throw new IllegalArgumentException("Elige un estado válido.");
        }
        try (Connection conn = dataSource.getConnection()) {
            conn.setAutoCommit(false);
            try (var stmt = conn.prepareStatement("SELECT ESTADO FROM CITA WHERE ID_CITA = ? FOR UPDATE")) {
                stmt.setLong(1, id(cambio.claves().get("ID_CITA")));
                try (ResultSet rs = stmt.executeQuery()) {
                    if (!rs.next() || !List.of("PENDIENTE", "CONFIRMADA").contains(rs.getString(1))) {
                        throw new IllegalArgumentException("La cita debe estar pendiente o confirmada.");
                    }
                }
                llamar(conn, "PD_ACTUALIZAR_ESTADO_CITA $ID_CITA ESTADO", cambio);
                conn.commit();
            } catch (SQLException | RuntimeException ex) {
                conn.rollback();
                throw ex;
            }
        }
        return Map.of("mensaje", "Estado actualizado.");
    }

    @GetMapping("/diccionario/{tabla}")
    public Map<String, Object> diccionario(@PathVariable CatalogoCrud tabla) throws SQLException {
        try (Connection conn = dataSource.getConnection()) {
            return Map.of(
                "columnas", consultar(conn, """
                    SELECT column_name AS columna,
                           CASE WHEN data_type IN ('VARCHAR2', 'CHAR') THEN data_type || '(' || char_length || ')'
                                WHEN data_type = 'NUMBER' AND data_precision IS NOT NULL
                                THEN data_type || '(' || data_precision || ',' || data_scale || ')'
                                ELSE data_type END AS tipo,
                           nullable AS admite_nulos
                    FROM user_tab_columns WHERE table_name = ? ORDER BY column_id
                    """, tabla.name()),
                "restricciones", consultar(conn, """
                    SELECT c.constraint_name AS nombre, c.constraint_type AS tipo,
                           k.column_name AS columna, r.table_name AS referencia,
                           c.search_condition_vc AS condicion, c.status AS estado
                    FROM user_constraints c
                    LEFT JOIN user_cons_columns k ON k.constraint_name = c.constraint_name
                    LEFT JOIN user_constraints r ON r.constraint_name = c.r_constraint_name
                                                AND r.owner = c.r_owner
                    WHERE c.table_name = ? ORDER BY c.constraint_type, c.constraint_name, k.position
                    """, tabla.name()));
        }
    }

    @GetMapping("/objetos")
    public Map<String, Object> objetos() throws SQLException {
        try (Connection conn = dataSource.getConnection(); var stmt = conn.prepareStatement("""
                SELECT object_type AS tipo, object_name AS nombre, status AS estado
                FROM user_objects
                WHERE object_type IN ('PROCEDURE', 'FUNCTION', 'PACKAGE', 'PACKAGE BODY', 'TRIGGER', 'SEQUENCE', 'VIEW')
                ORDER BY object_type, object_name
                """); ResultSet rs = stmt.executeQuery()) {
            return Map.of("objetos", filas(rs));
        }
    }

    @GetMapping("/cursores/{id}")
    public Map<String, Object> cursor(@PathVariable long id) throws SQLException {
        try (Connection conn = dataSource.getConnection();
             CallableStatement call = conn.prepareCall("{ call PKG_CRUD_ESPECIALIDAD.CONSULTAR(?, ?) }")) {
            call.setLong(1, id);
            call.registerOutParameter(2, Types.REF_CURSOR);
            call.execute();
            try (ResultSet rs = (ResultSet) call.getObject(2)) {
                return Map.of("filas", filas(rs));
            }
        }
    }

    private Map<String, String> ejecutar(String operacion, Cambio cambio) throws SQLException {
        try (Connection conn = dataSource.getConnection()) {
            conn.setAutoCommit(false);
            try {
                llamar(conn, operacion, cambio);
                conn.commit();
            } catch (SQLException | RuntimeException ex) {
                conn.rollback();
                throw ex;
            }
        }
        return Map.of("mensaje", "Operación completada.");
    }

    private void llamar(Connection conn, String operacion, Cambio cambio) throws SQLException {
        String[] partes = operacion.split(" ");
        String parametros = String.join(", ", Collections.nCopies(partes.length - 1, "?"));
        try (CallableStatement call = conn.prepareCall("{ call " + partes[0] + "(" + parametros + ") }")) {
            for (int i = 1; i < partes.length; i++) {
                String campo = partes[i];
                if (campo.equals("!")) {
                    call.registerOutParameter(i, Types.NUMERIC);
                } else if (campo.startsWith("@")) {
                    try (var stmt = conn.createStatement();
                         var rs = stmt.executeQuery("SELECT " + campo.substring(1) + ".NEXTVAL FROM DUAL")) {
                        rs.next();
                        call.setLong(i, rs.getLong(1));
                    }
                } else if (campo.equals("#")) {
                    call.setString(i, hash(conn, cambio));
                } else if (campo.startsWith("$")) {
                    call.setLong(i, id(cambio.claves().get(campo.substring(1))));
                } else {
                    asignar(call, i, campo, cambio.datos().get(campo));
                }
            }
            call.execute();
        }
    }

    private String hash(Connection conn, Cambio cambio) throws SQLException {
        String texto = cambio.datos().get("CONTRASENA");
        if (texto != null && !texto.isBlank()) {
            int bytes = texto.getBytes(StandardCharsets.UTF_8).length;
            if (texto.length() < 8 || bytes > 72) {
                throw new IllegalArgumentException("La contraseña debe tener al menos 8 caracteres y hasta 72 bytes.");
            }
            return contrasenas.encode(texto);
        }
        String usuario = cambio.claves().get("ID_USUARIO");
        if (usuario == null) throw new IllegalArgumentException("La contraseña es obligatoria.");
        try (var stmt = conn.prepareStatement("SELECT CONTRASENA FROM USUARIO WHERE ID_USUARIO = ? FOR UPDATE")) {
            stmt.setLong(1, id(usuario));
            try (var rs = stmt.executeQuery()) {
                if (!rs.next()) throw new IllegalArgumentException("El usuario no existe.");
                return rs.getString(1);
            }
        }
    }

    private static long id(String valor) {
        if (valor == null || !valor.matches("[0-9]{1,10}") || Long.parseLong(valor) == 0) {
            throw new IllegalArgumentException("Selecciona un identificador válido.");
        }
        return Long.parseLong(valor);
    }

    private static void asignar(CallableStatement call, int i, String campo, String valor) throws SQLException {
        if (campo.startsWith("ID_")) {
            call.setLong(i, id(valor));
        } else if (campo.startsWith("FECHA_")) {
            if (valor == null || valor.isBlank()) {
                call.setNull(i, Types.DATE);
            } else {
                LocalDateTime fecha = valor.length() == 10
                    ? LocalDate.parse(valor).atStartOfDay() : LocalDateTime.parse(valor);
                call.setTimestamp(i, Timestamp.valueOf(fecha));
            }
        } else if (campo.equals("MONTO")) {
            if (valor == null || valor.isBlank()) throw new IllegalArgumentException("Ingresa el monto.");
            call.setBigDecimal(i, new BigDecimal(valor));
        } else {
            call.setString(i, valor);
        }
    }

    private static List<Map<String, Object>> consultar(Connection conn, String sql, String valor)
            throws SQLException {
        try (var stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, valor);
            try (var rs = stmt.executeQuery()) {
                return filas(rs);
            }
        }
    }

    private static List<Map<String, Object>> filas(ResultSet rs) throws SQLException {
        var resultado = new ArrayList<Map<String, Object>>();
        var meta = rs.getMetaData();
        while (rs.next()) {
            var fila = new LinkedHashMap<String, Object>();
            for (int i = 1; i <= meta.getColumnCount(); i++) {
                int tipo = meta.getColumnType(i);
                Object valor;
                if (tipo == Types.DATE || tipo == Types.TIMESTAMP) {
                    Timestamp fecha = rs.getTimestamp(i);
                    valor = fecha == null ? null : fecha.toLocalDateTime().toString();
                } else {
                    valor = rs.getObject(i);
                }
                fila.put(meta.getColumnLabel(i), valor);
            }
            resultado.add(fila);
        }
        return resultado;
    }

    @ExceptionHandler({IllegalArgumentException.class, java.time.DateTimeException.class})
    public ResponseEntity<Map<String, String>> entradaInvalida(RuntimeException ex) {
        String mensaje = ex instanceof java.time.DateTimeException || ex instanceof NumberFormatException
            ? "Revisa el formato de los números y las fechas." : ex.getMessage();
        return ResponseEntity.badRequest().body(Map.of("error", mensaje));
    }

    @ExceptionHandler(SQLException.class)
    public ResponseEntity<Map<String, String>> errorOracle(SQLException ex) {
        int codigo = ex.getErrorCode();
        String mensaje = switch (codigo) {
            case 1 -> "Ya existe un registro con esos datos o ese horario.";
            case 2291 -> "El registro relacionado no existe.";
            case 2292 -> "El registro tiene dependencias que debes resolver primero.";
            case 1400, 12899, 2290 -> "Revisa los campos obligatorios, sus longitudes y los valores permitidos.";
            default -> codigo >= 20000 && codigo <= 20999
                ? ex.getMessage().lines().findFirst().orElse("Oracle rechazó el cambio.")
                : "No se pudo completar la operación en Oracle. Código: " + codigo + ".";
        };
        return ResponseEntity.status(HttpStatus.CONFLICT).body(Map.of("error", mensaje));
    }

    public record Cambio(Map<String, String> claves, Map<String, String> datos) {
        public Cambio {
            claves = claves == null ? Map.of() : claves;
            datos = datos == null ? Map.of() : datos;
        }
    }
}
