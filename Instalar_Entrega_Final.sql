-- Ejecutar como script (F5) desde la carpeta del repositorio.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SET SERVEROUTPUT ON
@@Restricciones_Entrega_Final.sql
@@Funciones_Sistema_Citas_Medicas.sql
@@Vistas_Sistema_Citas_Medicas.sql
@@Paquetes_Sistema_Citas_Medicas.sql
@@Triggers_Sistema_Citas_Medicas.sql
@@CRUD_Citas_Historial__Pagos.sql
@@CRUD_Usuarios_Roles.sql
@@Procedimientos_Sistema_Citas_Medicas.sql
@@Integracion_Sistema_Citas_Medicas.sql

SELECT NAME, TYPE, LINE, POSITION, TEXT
FROM USER_ERRORS
WHERE ATTRIBUTE = 'ERROR'
  AND REGEXP_LIKE(NAME, '^(PD_|PKG_CRUD_|F_|TR_|V_)')
ORDER BY NAME, TYPE, SEQUENCE;

DECLARE
    V_ERRORES NUMBER;
BEGIN
    SELECT COUNT(*) INTO V_ERRORES FROM USER_ERRORS
    WHERE ATTRIBUTE = 'ERROR'
      AND REGEXP_LIKE(NAME, '^(PD_|PKG_CRUD_|F_|TR_|V_)');
    IF V_ERRORES > 0 THEN
        RAISE_APPLICATION_ERROR(-20290, 'Revise los errores de compilacion anteriores.');
    END IF;
END;
/
