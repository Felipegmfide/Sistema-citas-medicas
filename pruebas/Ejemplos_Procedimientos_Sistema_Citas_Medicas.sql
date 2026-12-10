SET SERVEROUTPUT ON
SAVEPOINT ejemplos;
-- ==========================================
-- SISTEMA DE CITAS MEDICAS
-- SEGUNDO AVANCE - PROCEDIMIENTOS
-- PROCEDIMIENTO 1: ACTUALIZAR ESTADO CITA
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 1

BEGIN
    PD_ACTUALIZAR_ESTADO_CITA(1, 'CONFIRMADA');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_CITA, ESTADO
FROM CITA
WHERE ID_CITA = 1;

-- ==========================================
-- PROCEDIMIENTO 2: ACTUALIZAR ESTADO PAGO
-- ==========================================


-- PD_ACTUALIZAR_ESTADO_PAGO se instala con el CRUD de pagos.


-- PRUEBA DEL PROCEDIMIENTO 2

BEGIN
    PD_ACTUALIZAR_ESTADO_PAGO(1, 'PAGADO');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_PAGO, MONTO, ESTADO
FROM PAGO
WHERE ID_PAGO = 1;

-- ==========================================
-- PROCEDIMIENTO 3: ACTUALIZAR TELEFONO PACIENTE
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 3

BEGIN
    PD_ACTUALIZAR_TELEFONO_PACIENTE(1, '88887777');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_PACIENTE, NOMBRE, TELEFONO
FROM PACIENTE
WHERE ID_PACIENTE = 1;

-- ==========================================
-- PROCEDIMIENTO 4: ACTUALIZAR TELEFONO MEDICO
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 4

BEGIN
    PD_ACTUALIZAR_TELEFONO_MEDICO(1, '88886666');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_MEDICO, NOMBRE, TELEFONO
FROM MEDICO
WHERE ID_MEDICO = 1;

-- ==========================================
-- PROCEDIMIENTO 5: ACTUALIZAR ESTADO PACIENTE
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 5

BEGIN
    PD_ACTUALIZAR_ESTADO_PACIENTE(1, 'ACTIVO');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_PACIENTE, NOMBRE, ESTADO
FROM PACIENTE
WHERE ID_PACIENTE = 1;

-- ==========================================
-- PROCEDIMIENTO 6: ACTUALIZAR ESTADO MEDICO
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 6

BEGIN
    PD_ACTUALIZAR_ESTADO_MEDICO(1, 'ACTIVO');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_MEDICO, NOMBRE, ESTADO
FROM MEDICO
WHERE ID_MEDICO = 1;

-- ==========================================
-- PROCEDIMIENTO 7: ACTUALIZAR NOMBRE ESPECIALIDAD
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 7

BEGIN
    PD_ACTUALIZAR_NOMBRE_ESPECIALIDAD(1, 'Medicina General');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_ESPECIALIDAD, NOMBRE
FROM ESPECIALIDAD
WHERE ID_ESPECIALIDAD = 1;

-- ==========================================
-- PROCEDIMIENTO 8: ACTUALIZAR DESCRIPCION ESPECIALIDAD
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 8

BEGIN
    PD_ACTUALIZAR_DESCRIPCION_ESPECIALIDAD(1, 'Atencion medica general');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_ESPECIALIDAD, NOMBRE, DESCRIPCION
FROM ESPECIALIDAD
WHERE ID_ESPECIALIDAD = 1;

-- ==========================================
-- PROCEDIMIENTO 9: ACTUALIZAR ESTADO ESPECIALIDAD
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 9

BEGIN
    PD_ACTUALIZAR_ESTADO_ESPECIALIDAD(1, 'ACTIVO');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_ESPECIALIDAD, NOMBRE, ESTADO
FROM ESPECIALIDAD
WHERE ID_ESPECIALIDAD = 1;

-- ==========================================
-- PROCEDIMIENTO 10: ACTUALIZAR ESTADO USUARIO
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 10

BEGIN
    PD_ACTUALIZAR_ESTADO_USUARIO(1, 'ACTIVO');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_USUARIO, CORREO, ESTADO
FROM USUARIO
WHERE ID_USUARIO = 1;

-- ==========================================
-- PROCEDIMIENTO 11: ACTUALIZAR ESTADO ROL
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 11

BEGIN
    PD_ACTUALIZAR_ESTADO_ROL(1, 'ACTIVO');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_ROL, NOMBRE, ESTADO
FROM ROL
WHERE ID_ROL = 1;

-- ==========================================
-- PROCEDIMIENTO 12: ACTUALIZAR NOMBRE ROL
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 12

BEGIN
    PD_ACTUALIZAR_NOMBRE_ROL(1, 'ADMINISTRADOR');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_ROL, NOMBRE, ESTADO
FROM ROL
WHERE ID_ROL = 1;

-- ==========================================
-- PROCEDIMIENTO 13: ACTUALIZAR DESCRIPCION ROL
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 13

BEGIN
    PD_ACTUALIZAR_DESCRIPCION_ROL(1, 'Administrador del sistema');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_ROL, NOMBRE, DESCRIPCION
FROM ROL
WHERE ID_ROL = 1;

-- ==========================================
-- PROCEDIMIENTO 14: ACTUALIZAR ESTADO HORARIO
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 14

BEGIN
    PD_ACTUALIZAR_ESTADO_HORARIO(1, 'ACTIVO');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_HORARIO, ID_MEDICO, DIA_SEMANA, ESTADO
FROM HORARIO
WHERE ID_HORARIO = 1;

-- ==========================================
-- PROCEDIMIENTO 15: ACTUALIZAR HORA INICIO HORARIO
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 15

BEGIN
    PD_ACTUALIZAR_HORA_INICIO_HORARIO(1, '08:00');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_HORARIO, ID_MEDICO, DIA_SEMANA, HORA_INICIO
FROM HORARIO
WHERE ID_HORARIO = 1;

-- ==========================================
-- PROCEDIMIENTO 16: ACTUALIZAR HORA FIN HORARIO
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 16

BEGIN
    PD_ACTUALIZAR_HORA_FIN_HORARIO(1, '17:00');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_HORARIO, ID_MEDICO, DIA_SEMANA, HORA_INICIO, HORA_FIN
FROM HORARIO
WHERE ID_HORARIO = 1;

-- ==========================================
-- PROCEDIMIENTO 17: ACTUALIZAR DIA SEMANA HORARIO
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 17

BEGIN
    PD_ACTUALIZAR_DIA_SEMANA_HORARIO(1, 'LUNES');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_HORARIO, ID_MEDICO, DIA_SEMANA, HORA_INICIO, HORA_FIN
FROM HORARIO
WHERE ID_HORARIO = 1;

-- ==========================================
-- PROCEDIMIENTO 18: ACTUALIZAR ESTADO NOTIFICACION
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 18

BEGIN
    PD_ACTUALIZAR_ESTADO_NOTIFICACION(1, 'ENVIADA');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_NOTIFICACION, ID_CITA, MENSAJE, ESTADO
FROM NOTIFICACION
WHERE ID_NOTIFICACION = 1;

-- ==========================================
-- PROCEDIMIENTO 19: ACTUALIZAR MENSAJE NOTIFICACION
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 19

BEGIN
    PD_ACTUALIZAR_MENSAJE_NOTIFICACION(1, 'Recordatorio de cita medica confirmada');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_NOTIFICACION, ID_CITA, MENSAJE, ESTADO
FROM NOTIFICACION
WHERE ID_NOTIFICACION = 1;

-- ==========================================
-- PROCEDIMIENTO 20: ACTUALIZAR MONTO PAGO
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 20

BEGIN
    PD_ACTUALIZAR_MONTO_PAGO(1, 25000);
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_PAGO, ID_CITA, MONTO, ESTADO
FROM PAGO
WHERE ID_PAGO = 1;

-- ==========================================
-- PROCEDIMIENTO 21: ACTUALIZAR METODO DE PAGO
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 21

BEGIN
    PD_ACTUALIZAR_METODO_PAGO(1, 'TARJETA');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_PAGO, ID_CITA, MONTO, METODO_PAGO, ESTADO
FROM PAGO
WHERE ID_PAGO = 1;

-- ==========================================
-- PROCEDIMIENTO 22: ACTUALIZAR CORREO MEDICO
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 22

BEGIN
    PD_ACTUALIZAR_CORREO_MEDICO(1, 'medico1@hospital.com');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_MEDICO, NOMBRE, CORREO
FROM MEDICO
WHERE ID_MEDICO = 1;

-- ==========================================
-- PROCEDIMIENTO 23: ACTUALIZAR DIRECCION PACIENTE
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 23

BEGIN
    PD_ACTUALIZAR_DIRECCION_PACIENTE(1, 'Cartago, Costa Rica');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_PACIENTE, NOMBRE, DIRECCION
FROM PACIENTE
WHERE ID_PACIENTE = 1;

-- ==========================================
-- PROCEDIMIENTO 24: ACTUALIZAR NOMBRE PACIENTE
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 24

BEGIN
    PD_ACTUALIZAR_NOMBRE_PACIENTE(1, 'Cecilia');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_PACIENTE, NOMBRE, TELEFONO
FROM PACIENTE
WHERE ID_PACIENTE = 1;

-- ==========================================
-- PROCEDIMIENTO 25: ACTUALIZAR IDENTIFICACION PACIENTE
-- ==========================================



-- PRUEBA DEL PROCEDIMIENTO 25

BEGIN
    PD_ACTUALIZAR_IDENTIFICACION_PACIENTE(1, '123456789');
END;
/

-- VERIFICAR EL CAMBIO
SELECT ID_PACIENTE, NOMBRE, IDENTIFICACION
FROM PACIENTE
WHERE ID_PACIENTE = 1;

-- ============================================================================
-- CRUD COMPLETO: PACIENTE, MEDICO Y ESPECIALIDAD
-- ============================================================================

-- ==========================================
-- PACIENTE: INSERTAR
-- ==========================================


-- ==========================================
-- PACIENTE: CONSULTAR
-- ==========================================


-- ==========================================
-- PACIENTE: ACTUALIZAR
-- ==========================================


-- ==========================================
-- PACIENTE: ELIMINAR
-- ==========================================


-- ==========================================
-- MEDICO: INSERTAR
-- ==========================================


-- ==========================================
-- MEDICO: CONSULTAR
-- ==========================================


-- ==========================================
-- MEDICO: ACTUALIZAR
-- ==========================================


-- ==========================================
-- MEDICO: ELIMINAR
-- ==========================================


-- ==========================================
-- ESPECIALIDAD: INSERTAR
-- ==========================================


-- ==========================================
-- ESPECIALIDAD: CONSULTAR
-- ==========================================


-- ==========================================
-- ESPECIALIDAD: ACTUALIZAR
-- ==========================================


-- ==========================================
-- ESPECIALIDAD: ELIMINAR
-- ==========================================

ROLLBACK TO ejemplos;
