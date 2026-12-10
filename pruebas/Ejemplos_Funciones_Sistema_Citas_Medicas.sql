SET SERVEROUTPUT ON
SAVEPOINT ejemplos;
-- ==========================================
-- SISTEMA DE CITAS MEDICAS
-- SEGUNDO AVANCE - FUNCIONES
-- FUNCION 1: TOTAL DE CITAS POR PACIENTE
-- ==========================================



-- PRUEBA DE LA FUNCION 1

SELECT F_TOTAL_CITAS_PACIENTE(1) AS TOTAL_CITAS
FROM DUAL;

-- ==========================================
-- FUNCION 2: TOTAL DE CITAS POR MEDICO
-- ==========================================



-- PRUEBA DE LA FUNCION 2

SELECT F_TOTAL_CITAS_MEDICO(1) AS TOTAL_CITAS_MEDICO
FROM DUAL;

-- ==========================================
-- FUNCION 3: OBTENER MONTO DE UN PAGO
-- ==========================================



-- PRUEBA DE LA FUNCION 3

SELECT F_OBTENER_MONTO_PAGO(1) AS MONTO_PAGO
FROM DUAL;

-- ==========================================
-- FUNCION 4: OBTENER ESTADO DE UNA CITA
-- ==========================================



-- PRUEBA DE LA FUNCION 4

SELECT F_OBTENER_ESTADO_CITA(1) AS ESTADO_CITA
FROM DUAL;

-- ==========================================
-- FUNCION 5: OBTENER NOMBRE DE PACIENTE
-- ==========================================



-- PRUEBA DE LA FUNCION 5

SELECT F_OBTENER_NOMBRE_PACIENTE(1) AS NOMBRE_PACIENTE
FROM DUAL;

-- ==========================================
-- FUNCION 6: OBTENER NOMBRE DE MEDICO
-- ==========================================



-- PRUEBA DE LA FUNCION 6

SELECT F_OBTENER_NOMBRE_MEDICO(1) AS NOMBRE_MEDICO
FROM DUAL;

-- ==========================================
-- FUNCION 7: OBTENER NOMBRE DE ESPECIALIDAD
-- ==========================================



-- PRUEBA DE LA FUNCION 7

SELECT F_OBTENER_NOMBRE_ESPECIALIDAD(1) AS NOMBRE_ESPECIALIDAD
FROM DUAL;

-- ==========================================
-- FUNCION 8: OBTENER ESTADO DE UN PAGO
-- ==========================================



-- PRUEBA DE LA FUNCION 8

SELECT F_OBTENER_ESTADO_PAGO(1) AS ESTADO_PAGO
FROM DUAL;

-- ==========================================
-- FUNCION 9: OBTENER ESTADO DE UN PACIENTE
-- ==========================================



-- PRUEBA DE LA FUNCION 9

SELECT F_OBTENER_ESTADO_PACIENTE(1) AS ESTADO_PACIENTE
FROM DUAL;

-- ==========================================
-- FUNCION 10: OBTENER ESTADO DE UN MEDICO
-- ==========================================



-- PRUEBA DE LA FUNCION 10

SELECT F_OBTENER_ESTADO_MEDICO(1) AS ESTADO_MEDICO
FROM DUAL;

-- ==========================================
-- FUNCION 11: OBTENER ESTADO DE ESPECIALIDAD
-- ==========================================



-- PRUEBA DE LA FUNCION 11

SELECT F_OBTENER_ESTADO_ESPECIALIDAD(1) AS ESTADO_ESPECIALIDAD
FROM DUAL;

-- ==========================================
-- FUNCION 12: OBTENER ESTADO DE HORARIO
-- ==========================================



-- PRUEBA DE LA FUNCION 12

SELECT F_OBTENER_ESTADO_HORARIO(1) AS ESTADO_HORARIO
FROM DUAL;

-- ==========================================
-- FUNCION 13: OBTENER ESTADO DE USUARIO
-- ==========================================



-- PRUEBA DE LA FUNCION 13

SELECT F_OBTENER_ESTADO_USUARIO(1) AS ESTADO_USUARIO
FROM DUAL;

-- ==========================================
-- FUNCION 14: OBTENER TELEFONO DE PACIENTE
-- ==========================================



-- PRUEBA DE LA FUNCION 14

SELECT F_OBTENER_TELEFONO_PACIENTE(1) AS TELEFONO_PACIENTE
FROM DUAL;

-- ==========================================
-- FUNCION 15: OBTENER TELEFONO DE MEDICO
-- ==========================================



-- PRUEBA DE LA FUNCION 15

SELECT F_OBTENER_TELEFONO_MEDICO(1) AS TELEFONO_MEDICO
FROM DUAL;
ROLLBACK TO ejemplos;
