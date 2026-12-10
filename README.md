# Sistema de citas médicas

Proyecto de Oracle PL/SQL con una aplicación web Spring Boot para verificar la conexión y la ejecución de objetos de base de datos.

| Integrante | Tablas | Implementación |
| --- | --- | --- |
| 1 | PACIENTE, MEDICO, ESPECIALIDAD | `PKG_CRUD_PACIENTE`, `PKG_CRUD_MEDICO` y `PKG_CRUD_ESPECIALIDAD` |
| 2 | HORARIO, MEDICO_ESPECIALIDAD, NOTIFICACION | `PKG_CRUD_HORARIO`, `PKG_CRUD_MEDICO_ESPECIALIDAD` y `PKG_CRUD_NOTIFICACION` |
| 3 | CITA, HISTORIAL_CITA, PAGO | `CRUD_Citas_Historial__Pagos.sql` y el trigger de historial |
| 4 | USUARIO, ROL | `CRUD_Usuarios_Roles.sql`, configuración JDBC e integración desde Spring Boot |

## Instalar en Oracle SQL Developer

1. Conéctese como propietario del esquema. Para un esquema de prueba vacío llamado `SISTEMA_CITAS_MEDICAS`, primero ejecute el export `SISTEMA_CITAS_MEDICAS.sql` con F5. Si las tablas y secuencias ya existen, continúe con el paso siguiente.
2. Abra `Instalar_Entrega_Final.sql` desde la carpeta del proyecto y ejecútelo con F5. Verifique que la consulta de `USER_ERRORS` esté vacía. Si Oracle detecta duplicados al crear los índices únicos, revise y corrija los datos existentes antes de volver a ejecutar el instalador.
3. En una sesión de pruebas sin cambios pendientes y con autocommit desactivado, ejecute `pruebas/Pruebas_Entrega_Final.sql` con F5. En una ejecución exitosa aparecerá `OK: CRUD de las 11 tablas, validaciones e integracion PL/SQL.` El bloque revierte sus cambios. Las secuencias avanzan aunque se reviertan las filas.
4. Ejecute `pruebas/Verificar_Diccionario_Datos.sql` para comprobar las 11 tablas, sus columnas, tipos, llaves, restricciones e índices de la entrega. El PDF conserva el modelo original y el script muestra el esquema instalado.

En una operación normal de cancelación se utiliza `PD_CANCELAR_CITA` y el trigger registra la transición. La eliminación física requiere una cita cancelada sin dependencias. Para usuarios, los procedimientos reciben el hash de la contraseña ya calculado por el llamador.

Los archivos `pruebas/Ejemplos_*.sql` conservan los ejercicios de avances anteriores. Algunos requieren los registros de ejemplo del export. Para la evidencia final, guarde las capturas o la salida real de los pasos 2 a 4 en `pruebas/evidencias/`.

## Ejecutar la aplicación

Con Java 21, abra PowerShell en `citas-medicas`. Defina la conexión en esa sesión y ejecute:

```powershell
$env:DB_URL = 'jdbc:oracle:thin:@localhost:1521/XEPDB1'
$env:DB_USER = 'SISTEMA_CITAS_MEDICAS'
$env:DB_PASSWORD = Read-Host 'Contrasena Oracle' -MaskInput
.\mvnw.cmd spring-boot:run
```

Para Oracle Autonomous Database, use la URL JDBC Thin del alias de su wallet, por ejemplo `jdbc:oracle:thin:@mi_servicio_high?TNS_ADMIN=C:/Oracle/wallet`. Use el usuario de ese esquema y mantenga el wallet y la contraseña fuera de Git.

En `http://localhost:8080/api/conexion` verifique que el estado sea `CONECTADO`. En `http://localhost:8080/api/integracion` verifique `VERIFICADO` y `tablasConsultadas: 11` con datos de prueba de citas y pagos. En un esquema vacío, la respuesta indica cuántas consultas pudo ejecutar. Guarde ambas respuestas como evidencia de integración.
