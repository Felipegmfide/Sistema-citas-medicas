# Sistema de citas médicas

Sistema web Spring Boot para gestionar citas médicas con Oracle PL/SQL. El panel permite operar sobre las 11 tablas y consultar la integración y el diccionario de datos.

## Descargar y ejecutar con la base del equipo

1. Descargue el proyecto desde **Code → Download ZIP** en GitHub y extráigalo, o clone el repositorio con `git clone https://github.com/Felipegmfide/Sistema-citas-medicas.git`.
2. Tenga un JDK 21 instalado y compruebe que `java -version` funcione. Maven Wrapper descarga Maven y las dependencias en el primer arranque.
3. Solicite al responsable de Oracle el wallet y el acceso al esquema del equipo por un canal privado. Extraiga el wallet en su equipo y compruebe que la conexión funciona en SQL Developer. Se requiere el esquema con las tablas y los procedimientos ya instalados. Para la base compartida, basta con usar el esquema existente.
4. Abra PowerShell en `citas-medicas` y ejecute `powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Iniciar-CitasMedicas.ps1`. Si Windows señala que el script descargado está bloqueado, ejecute `Unblock-File -LiteralPath .\Iniciar-CitasMedicas.ps1` e intente de nuevo. Escriba la ruta de la carpeta extraída del wallet y la contraseña que usa en SQL Developer. Si el usuario o el servicio difieren de los valores del equipo, indique `-UsuarioOracle` y `-Servicio` al ejecutar el script. La sección **Conexión manual** muestra los comandos equivalentes.
5. Cuando la terminal muestre `Started CitasMedicasApplication`, abra [el panel local](http://localhost:8080). En **Resumen** pruebe la conexión y la integración. Con los datos de demostración, la integración debe indicar que se consultaron las 11 tablas.

El repositorio contiene el código y los scripts. El acceso a Oracle se entrega por separado a cada integrante autorizado. Cada instancia del panel se ejecuta en su propia PC. Si los integrantes usan el mismo esquema, verán los cambios guardados por los demás.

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

## Conexión manual

Abra PowerShell en `citas-medicas`. Ajuste la ruta de la carpeta extraída del wallet y use el alias y el usuario de su conexión en SQL Developer.

```powershell
$env:TNS_ADMIN = 'C:/Oracle/Wallet_BaseDatosFidelitas'
$env:DB_URL = 'jdbc:oracle:thin:@basedatosfidelitas_high'
$env:DB_USER = 'SISTEMA_CITAS_MEDICAS'
$clave = Read-Host 'Contraseña de Oracle' -AsSecureString
$env:DB_PASSWORD = [System.Net.NetworkCredential]::new('', $clave).Password
.\mvnw.cmd spring-boot:run
```

Ajuste las rutas y los valores al esquema instalado. Para Oracle XE local también se puede usar la URL `jdbc:oracle:thin:@localhost:1521/XEPDB1`. Mantenga el wallet y la contraseña fuera de Git.

Abra `http://localhost:8080`. En **Resumen** están las pruebas de conexión e integración. La navegación abre formularios y listas para las 11 tablas. Los cambios usan los procedimientos y paquetes existentes. Las consultas de funciones y el cursor de especialidad están en **Objetos PL/SQL**. En **Diccionario de datos** se pueden consultar columnas y restricciones de cada tabla.

Para la defensa, use registros de prueba. Puede mostrar un alta, una edición y una eliminación en una tabla sin dependencias como Especialidades. Para Citas se puede mostrar la cancelación y luego el cambio en Historial. Las reglas de Oracle determinan cuándo se permite una eliminación física.

El panel está pensado para la defensa desde la misma PC. De forma predeterminada, el servidor escucha en `127.0.0.1` y las escrituras conservan la protección CSRF de Spring Security.
