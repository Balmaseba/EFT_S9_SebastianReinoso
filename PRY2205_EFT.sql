---------------------------------------------
-- EVALUACION FINAL TRANSVERSAL
-- CONSULTA DE BASES DE DATOS - SEMANA 9
-- SEBASTIÁN REINOSO ORTEGA
---------------------------------------------
---------------------------------------------
-- CASO 1: ESTRATEGIA DE SEGURIDAD
---------------------------------------------
-- Usuario ejecutor: ADMIN
SHOW USER;
-- Creacion del usuario propietario
CREATE USER PRY2205_EFT
IDENTIFIED BY "OtuitiMeao12026"
DEFAULT TABLESPACE DATA
TEMPORARY TABLESPACE TEMP
QUOTA 10M ON DATA;

-- Creacion del usuario desarrollador
CREATE USER PRY2205_EFT_DES
IDENTIFIED BY "OtuitiMeao22026"
DEFAULT TABLESPACE DATA
TEMPORARY TABLESPACE TEMP
QUOTA 10M ON DATA;

-- Creacion del usuario de consulta
CREATE USER PRY2205_EFT_CON
IDENTIFIED BY "OtuitiMeao32026"
DEFAULT TABLESPACE DATA
TEMPORARY TABLESPACE TEMP
QUOTA 10M ON DATA;

-- Verificamos la creacion de los usuarios
SELECT username, default_tablespace, temporary_tablespace, account_status
FROM dba_users
WHERE username IN ('PRY2205_EFT', 'PRY2205_EFT_DES', 'PRY2205_EFT_CON')
ORDER BY username;

-- Verificamos las cuotas asignadas
SELECT username, tablespace_name, max_bytes / 1024 /1024 AS "CUOTA_MB"
FROM dba_ts_quotas
WHERE username IN ('PRY2205_EFT', 'PRY2205_EFT_DES', 'PRY2205_EFT_CON')
ORDER BY username;

-- Asignacion de privilegios de sistema

-- Privilegios del usuario propietario
GRANT CREATE SESSION,
    CREATE TABLE,
    CREATE VIEW,
    CREATE SEQUENCE,
    CREATE SYNONYM,
    CREATE PUBLIC SYNONYM
TO PRY2205_EFT;

-- Privilegios del usuario desarrollador
GRANT CREATE SESSION,
    CREATE TABLE,
    CREATE SEQUENCE,
    CREATE TRIGGER
TO PRY2205_EFT_DES;

-- Privilegios del usuario de consulta
GRANT CREATE SESSION
TO PRY2205_EFT_CON;

-- Verificamos los privilegios de sistema
SELECT grantee, privilege, admin_option
FROM dba_sys_privs
WHERE grantee IN ('PRY2205_EFT', 'PRY2205_EFT_DES', 'PRY2205_EFT_CON')
ORDER BY grantee, privilege;

-- Creacion de roles
CREATE ROLE PRY2205_ROL_D;
CREATE ROLE PRY2205_ROL_C;

-- Asignacion de roles a los usuarios
GRANT PRY2205_ROL_D TO PRY2205_EFT_DES;
GRANT PRY2205_ROL_C TO PRY2205_EFT_CON;
--
--
-- Verificamos los roles asignados
SELECT grantee, granted_role, admin_option,default_role
FROM dba_role_privs
WHERE grantee IN ('PRY2205_EFT_DES', 'PRY2205_EFT_CON')
AND granted_role IN ('PRY2205_ROL_D', 'PRY2205_ROL_C')
ORDER BY grantee;

-- Verificamos el perfil de seguridad
SELECT username, profile
FROM dba_users
WHERE username IN ('PRY2205_EFT', 'PRY2205_EFT_DES', 'PRY2205_EFT_CON')
ORDER BY username;

SELECT profile, resource_name, limit
FROM dba_profiles
WHERE profile = 'DEFAULT'
AND resource_name = 'PASSWORD_VERIFY_FUNCTION';

-- Creacion y poblado de tablas

-- Usuario ejecutor: PRY2205_EFT

SHOW USER;

-- Se ejecuta el script de creacion y poblado de tablas proporcionado para la actividad
-- Verificamos las tablas creadas
SELECT table_name
FROM user_tables
ORDER BY table_name;

-- Verificamos la cantidad de tablas
SELECT COUNT(*) AS "TOTAL_TABLAS"
FROM user_tables;

-- Creacion de sinonimos
-- Creamos sinonimos publicos

CREATE PUBLIC SYNONYM syn_eft_cliente
FOR PRY2205_EFT.cliente;

CREATE PUBLIC SYNONYM syn_eft_tarjeta
FOR PRY2205_EFT.tarjeta_cliente;

CREATE PUBLIC SYNONYM syn_eft_cuota
FOR PRY2205_EFT.cuota_transac_tarjeta_cliente;

CREATE PUBLIC SYNONYM syn_eft_pago
FOR PRY2205_EFT.pago_mensual_tarjeta_cliente;

CREATE PUBLIC SYNONYM syn_eft_cobro
FOR PRY2205_EFT.cobro_mensual_tarjeta;

-- Creamos sinonimos privados
CREATE SYNONYM syn_eft_tipo_cliente
FOR tipo_cliente;

CREATE SYNONYM syn_eft_profesion
FOR profesion_oficio;

CREATE SYNONYM syn_eft_comuna
FOR comuna;

CREATE SYNONYM syn_eft_region
FOR region;
--
--
--
-- Verificamos los sinonimos creados
SELECT owner, synonym_name, table_owner, table_name
FROM all_synonyms
WHERE synonym_name LIKE 'SYN_EFT_%'
AND table_owner = 'PRY2205_EFT'
ORDER BY owner, synonym_name;
                  

-- Privilegios de objeto

-- Usuario ejecutor: PRY2205_EFT
SHOW USER;

-- Asignamos privilegios al rol desarrollador
GRANT SELECT ON cliente
TO PRY2205_ROL_D;

GRANT SELECT ON tarjeta_cliente
TO PRY2205_ROL_D;

GRANT SELECT ON cuota_transac_tarjeta_cliente
TO PRY2205_ROL_D;

GRANT SELECT ON pago_mensual_tarjeta_cliente
TO PRY2205_ROL_D;

GRANT SELECT, INSERT ON cobro_mensual_tarjeta
TO PRY2205_ROL_D;

-- Asignamos privilegios al rol de consulta
GRANT SELECT ON cobro_mensual_tarjeta
TO PRY2205_EFT_DES
WITH GRANT OPTION;

-- Verificamos los privilegios de objeto concedidos
SELECT grantee, table_name, privilege, grantable
FROM user_tab_privs_made
WHERE grantee IN ('PRY2205_ROL_D', 'PRY2205_ROL_C')
ORDER BY grantee, table_name, privilege;

--
--
--
-- Pruebas de seguridad y acceso
-- Usuario ejectutor: PRY2205_EFT
SHOW USER;
-- Verificamos el acceso mediante sinonimos privados
SELECT COUNT (*) AS "TOTAL_TIPOS_CLIENTE"
FROM syn_eft_tipo_cliente;

SELECT COUNT(*) AS "TOTAL_PROFESIONES"
FROM syn_eft_profesion;

-- Usuario ejecutor: PRY2205_EFT_DES
SHOW USER;
-- Verificamos el acceso mediante sinonimos publicos
SELECT COUNT(*) AS "TOTAL_CLIENTES"
FROM syn_eft_cliente;

SELECT COUNT(*) AS "TOTAL_TARJETAS"
FROM syn_eft_tarjeta;

SELECT COUNT(*) AS "TOTAL_CUOTAS"
FROM syn_eft_cuota;

SELECT COUNT (*) AS "TOTAL_PAGOS"
FROM syn_eft_pago;

SELECT COUNT(*) AS "TOTAL_COBROS"
FROM syn_eft_cobro;

-- Usuario ejecutor: PRY2205_EFT_CON
SHOW USER;
-- Verificamos el acceso al informe de cobros
SELECT COUNT(*) AS "TOTAL_COBROS"
FROM syn_eft_cobro;

-- Prueba de acceso no autorizado
-- Resultado esperado: ORA-00942

/*
SELECT COUNT (*)
FROM syn_eft_cliente;
*/

--------------------------------------------------
-- CASO 2: INFORME DE COBRO MENSUAL
--------------------------------------------------
-- Usuario ejecutor: PRY2205_EFT_DES
SHOW USER;

-- Liberamos cualquier valor anterior del parametro
UNDEFINE meses_retroceso

-- Parametrizacion del perioodo de proceso
SELECT SYSDATE AS "FECHA_ACTUAL", ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -&&meses_retroceso) AS "INICIO_PERIODO",
    LAST_DAY(ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -&meses_retroceso)) AS "FIN_PERIODO",
    TO_NUMBER(TO_CHAR(ADD_MONTHS(SYSDATE, -&meses_retroceso), 'YYYYMM')) AS "FECHA_PROCESO"
FROM dual;

-- Verificamos que no existan cobros para el periodo
SELECT COUNT(*) AS "TOTAL_COBROS_EXISTENTES"
FROM syn_eft_cobro
WHERE fecha_proceso = TO_NUMBER(TO_CHAR(
    ADD_MONTHS(SYSDATE, -&meses_retroceso), 'YYYYMM'));

-- Construimos el informe de cobro mensual
INSERT INTO syn_eft_cobro(fecha_proceso, nro_tarjeta, run_cliente, nombre_cliente, cupo_total_asignado, cupo_disponible_antes_pago,
                        valor_pago_mes, saldo_pago_mes_ant, valor_total_pagar_mes, cupo_disponible_dp_pago, fecha_ultimo_pago)
SELECT TO_NUMBER(TO_CHAR(ADD_MONTHS(SYSDATE, -&meses_retroceso), 'YYYYMM')) AS "FECHA_PROCESO",
    tc.nro_tarjeta AS "NRO_TARJETA",
    TO_CHAR(c.numrun, 'FM99G999G999', 'NLS_NUMERIC_CHARACTERS='',.''') || '-' || UPPER(c.dvrun) AS "RUN_CLIENTE",
    INITCAP(TRIM(c.pnombre || NVL2(c.snombre, ' ' || c.snombre, '') || ' ' || c.appaterno || NVL2(c.apmaterno, ' ' || c.apmaterno, ''))) AS "NOMBRE_CLIENTE",
    tc.cupo_compra + tc.cupo_super_avance AS "CUPO_TOTAL_ASIGNADO",
    tc.cupo_disp_compra + tc.cupo_disp_sp_avance AS "CUPO_DISPONIBLE_ANTES_PAGO",
    cm.valor_pago_mes AS "VALOR_PAGO_MES",
    NVL(sa.saldo_pago_mes_ant, 0) AS "SALDO_PAGO_MES_ANT",
    cm.valor_pago_mes + NVL(sa.saldo_pago_mes_ant,0) AS "VALOR_TOTAL_PAGAR_MES",
    tc.cupo_disp_compra + tc.cupo_disp_sp_avance + cm.valor_pago_mes AS "CUPO_DISPONIBLE_DP_PAGO",
    (SELECT MAX(p.fecha_pago)
    FROM syn_eft_pago p
    WHERE p.nro_tarjeta = tc.nro_tarjeta
    AND p.fecha_pago < ADD_MONTHS(TRUNC(SYSDATE, 'MM'), 1 -&meses_retroceso)) AS "FECHA_ULTIMO_PAGO"
    
FROM syn_eft_cliente c
JOIN syn_eft_tarjeta tc
ON(c.numrun = tc.numrun)

-- Agrupamos las cuotas correspondientes al periodo    
JOIN(SELECT ct.nro_tarjeta, SUM(ct.valor_cuota) AS valor_pago_mes
    FROM syn_eft_cuota ct
    WHERE ct.fecha_venc_cuota >= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -&meses_retroceso)
    AND ct.fecha_venc_cuota < ADD_MONTHS(TRUNC(SYSDATE, 'MM'), 1 - &meses_retroceso)
    GROUP BY ct.nro_tarjeta) cm
    ON(tc.nro_tarjeta = cm.nro_tarjeta)

-- Incorporamos los saldos pendientes    
LEFT JOIN (SELECT p.nro_tarjeta, SUM(p.saldo_por_pagar) AS saldo_pago_mes_ant
            FROM syn_eft_pago p
            WHERE p.anno_mes_pago < TO_NUMBER(TO_CHAR(ADD_MONTHS(SYSDATE, -&meses_retroceso), 'YYYYMM'))
            GROUP BY p.nro_tarjeta) sa
ON (tc.nro_tarjeta = sa.nro_tarjeta)

-- Evitamos duplicar cobros del mismo periodo y tarjeta
WHERE NOT EXISTS (
    SELECT 1
    FROM syn_eft_cobro cb
    WHERE cb.nro_tarjeta = tc.nro_tarjeta
    AND cb.fecha_proceso = TO_NUMBER(
        TO_CHAR(ADD_MONTHS(SYSDATE, -&meses_retroceso), 'YYYYMM')
    )
)

ORDER BY "FECHA_PROCESO", tc.nro_tarjeta;

-- Verificamos los registros almacenados
SELECT COUNT(*) AS "TOTAL_COBROS",
    COUNT(DISTINCT nro_tarjeta) AS "TOTAL_TARJETAS",
    SUM(valor_pago_mes) AS "TOTAL_CUOTAS_MES",
    SUM(saldo_pago_mes_ant) AS "TOTAL_SALDO_ANTERIOR",
    SUM(valor_total_pagar_mes) AS "TOTAL_A_PAGAR"
FROM syn_eft_cobro
WHERE fecha_proceso = TO_NUMBER(TO_CHAR(ADD_MONTHS(SYSDATE, -&meses_retroceso), 'YYYYMM'));

-- Verificamos la integridad de los datos almacenados
SELECT MAX(LENGTH(nombre_cliente)) AS "LONGITUD_MAX_NOMBRE",
    COUNT(*) - COUNT(fecha_ultimo_pago) AS "FECHAS_NULAS"
FROM syn_eft_cobro
WHERE fecha_proceso = TO_NUMBER(TO_CHAR(ADD_MONTHS(SYSDATE, -&meses_retroceso), 'YYYYMM'));

-- Confirmamos los registros almacenados
COMMIT;

-- Usuario ejecutor: PRY2205_EFT_DES
SHOW USER;

-- Concedemos acceso a la consulta del informe
GRANT SELECT ON syn_eft_cobro
TO PRY2205_ROL_C;

-- Usuario ejecutor: PRY2205_EFT_CON
SHOW USER;

-- Consultamos el informe de cobro mensual
SELECT *
FROM syn_eft_cobro
ORDER BY fecha_proceso, nro_tarjeta;

-- Verificamos los totales del informe
SELECT fecha_proceso, COUNT(*) AS "TOTAL_COBROS",
    SUM(valor_total_pagar_mes) AS "TOTAL_A_PAGAR"
FROM syn_eft_cobro
GROUP BY fecha_proceso
ORDER BY fecha_proceso;

-----------------------------------------------------
-- CASO 3: OPTIMIZACION
-----------------------------------------------------
-- Creacion de la vista
-- Usuario ejecutor: PRY2205_EFT
SHOW USER;

-- Construimos la consulta integrada a la vista
CREATE OR REPLACE VIEW VW_INFO_CLIENTE_COMPLETA AS
SELECT ROW_NUMBER() OVER (ORDER BY c.numrun) AS "CORRELATIVO",
    TO_CHAR(c.numrun, 'FM99G999G999', 'NLS_NUMERIC_CHARACTERS='',.''') || '-' || UPPER(c.dvrun) AS "RUN_CLIENTE",
    INITCAP(c.pnombre || ' ' || c.appaterno) AS "NOMBRE_CLIENTE",
    INITCAP(t.nombre_tipo_cliente) AS "TIPO_CLIENTE",
    INITCAP(p.nombre_prof_ofic) AS "PROFESION_OFICIO",
    INITCAP(co.nombre_comuna) AS "COMUNA",
    INITCAP(r.nombre_region) AS "REGION",
    CASE
        WHEN c.cod_tipo_cliente BETWEEN 10 AND 20
            THEN 'ALTO INGRESO'
        WHEN c.cod_tipo_cliente = 30
            THEN 'MEDIO INGRESO'
        ELSE 'BAJO INGRESO'
    END AS "NIVEL_INGRESO",
    ta.nro_tarjeta AS "NRO_TARJETA"
FROM syn_eft_cliente c
JOIN syn_eft_tipo_cliente t
ON(c.cod_tipo_cliente = t.cod_tipo_cliente)
JOIN syn_eft_profesion p
ON(c.cod_prof_ofic = p.cod_prof_ofic)
JOIN syn_eft_comuna co
ON(c.cod_region = co.cod_region
    AND c.cod_provincia = co.cod_provincia
    AND c.cod_comuna = co.cod_comuna)
JOIN syn_eft_region r
ON(c.cod_region = r.cod_region)
JOIN(SELECT tc.numrun, MIN(tc.nro_tarjeta) AS nro_tarjeta
    FROM syn_eft_tarjeta tc
    GROUP BY tc.numrun) ta
ON(c.numrun = ta.numrun)
ORDER BY "CORRELATIVO" ASC
WITH READ ONLY;

-- Verificamos la creacion de la vista
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name = 'VW_INFO_CLIENTE_COMPLETA';

-- Verificamos que la vista sea de solo lectura
SELECT view_name, read_only
FROM user_views
WHERE view_name = 'VW_INFO_CLIENTE_COMPLETA';

-- Verificamos los registros y el correlativo
SELECT COUNT(*) AS "TOTAL_CLIENTES",
    COUNT(DISTINCT run_cliente) AS "CLIENTES_UNICOS",
    COUNT(DISTINCT nro_tarjeta) AS "TARJETAS_UNICAS",
    MIN(correlativo) AS "CORRELATIVO_MINIMO",
    MAX(correlativo) AS "CORRELATIVO_MAXIMO"
FROM VW_INFO_CLIENTE_COMPLETA;

-- Verificamos la clasificacion de ingresos
SELECT nivel_ingreso,
    COUNT(*) AS "TOTAL_CLIENTES"
FROM VW_INFO_CLIENTE_COMPLETA
GROUP BY nivel_ingreso
ORDER BY nivel_ingreso;

-- Consultamos la informacion completa de los clientes
SELECT *
FROM VW_INFO_CLIENTE_COMPLETA
ORDER BY correlativo ASC;

-- Concedemos acceso a la vista al usuario de consulta
GRANT SELECT ON VW_INFO_CLIENTE_COMPLETA
TO PRY2205_EFT_CON;
/*
-- Verificamos el privilegio concedido
SELECT grantee, table_name, privilege, grantable
FROM user_tab_privs_made
WHERE table_name = 'VW_INFO_CLIENTE_COMPLETA'
AND grantee = 'PRY2205_EFT_CON';

-- Usuario ejecutor: PRY2205_EFT_CON
SHOW USER;

-- Verificamos el acceso a la vista
SELECT *
FROM PRY2205_EFT.VW_INFO_CLIENTE_COMPLETA
ORDER BY correlativo ASC;

-- Verificamos la cantidad de registros disponibles
SELECT COUNT(*) AS "TOTAL_CLIENTES"
FROM PRY2205_EFT.VW_INFO_CLIENTE_COMPLETA;

-- Optimizacion mediante indices
-- Usuario ejecutor: PRY2205_EFT
SHOW USER;

-- Concedemos acceso a la vista al usuario de consulta
GRANT SELECT ON VW_INFO_CLIENTE_COMPLETA
TO PRY2205_EFT_CON;
*/

-- Verificamos el privilegio concedido
SELECT grantee, table_name, privilege, grantable
FROM user_tab_privs_made
WHERE table_name = 'VW_INFO_CLIENTE_COMPLETA'
AND grantee = 'PRY2205_EFT_CON';

-- Usuario ejecutor: PRY2205_EFT_CON
SHOW USER;

-- Verificamos el acceso a la vista
SELECT *
FROM PRY2205_EFT.VW_INFO_CLIENTE_COMPLETA
ORDER BY correlativo ASC;

-- Verificamos la cantidad de registros disponibles
SELECT COUNT(*) AS "TOTAL_CLIENTES"
FROM PRY2205_EFT.VW_INFO_CLIENTE_COMPLETA;

-- Creacion de indices
-- Usuario ejecutor: PRY2205_EFT
SHOW USER;

-- Analizamos los indices existentes
SELECT table_name,
    index_name,
    index_type,
    uniqueness,
    status
FROM user_indexes
WHERE table_name IN ('CLIENTE',
                     'TARJETA_CLIENTE',
                     'TIPO_CLIENTE',
                     'PROFESION_OFICIO',
                     'COMUNA',
                     'REGION')
ORDER BY table_name, index_name;

-- Analizamos las columnas de los indices existentes
SELECT table_name,
    index_name,
    column_name,
    column_position
FROM user_ind_columns
WHERE table_name IN ('CLIENTE',
                     'TARJETA_CLIENTE',
                     'TIPO_CLIENTE',
                     'PROFESION_OFICIO',
                     'COMUNA',
                     'REGION')
ORDER BY table_name, index_name, column_position;

-- Obtenemos el plan de ejecucion antes de la optimizacion
EXPLAIN PLAN SET STATEMENT_ID = 'EFT_ANTES'
FOR
SELECT *
FROM VW_INFO_CLIENTE_COMPLETA
ORDER BY correlativo ASC;

-- Mostramos el plan de ejecucion original
SELECT *
FROM TABLE(DBMS_XPLAN.DISPLAY(
    'PLAN_TABLE',
    'EFT_ANTES',
    'TYPICAL'
));

/*
-- Creamos un indice compeusto para optimizar la agrupacion de tarjetas por cliente
CREATE INDEX idx_ef_tarjeta_numrun
ON tarjeta_cliente(numrun, nro_tarjeta);

-- Verificamos la creacion del indice
SELECT table_name, index_name, index_type, uniqueness, status
FROM user_indexes
WHERE index_name = 'IDX_EFT_NUMRUN';

-- Verificamos las columnas del indice
SELECT index_name, column_name, column_position
FROM user_ind_columns
WHERE index_name = 'IDS_EFT_TARJETA_NUMRUN'
ORDER BY column_position;

-- Corregimos el nombre del indice
ALTER INDEX idx_ef_tarjeta_numrun
RENAME TO idx_eft_tarjeta_numrun;
*/

-- Creamos un indice compuesto para optimizar la agrupacion de tarjetas por cliente
CREATE INDEX idx_eft_tarjeta_numrun
ON tarjeta_cliente(numrun, nro_tarjeta);

-- Obtenemos el plan de ejecucion despues de la opti
EXPLAIN PLAN SET STATEMENT_ID = 'EFT_DESPUES'
FOR SELECT * 
FROM VW_INFO_CLIENTE_COMPLETA
ORDER BY correlativo ASC;

-- Mostramos el nuevo plan de ejecucion
SELECT *
FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', 'EFT_DESPUES', 'TYPICAL'));

-- Verificamos la integridad de los resultados despues de la optimizacion
SELECT COUNT(*) AS "TOTAL_CLIENTES",
    COUNT(DISTINCT run_cliente) AS "CLIENTES_UNICOS",
    COUNT(DISTINCT nro_tarjeta) AS "TARJETAS_UNICAS",
    MIN(correlativo) AS "CORRELATIVO_MINIMO",
    MAX(correlativo) AS "CORRELATIVO_MAXIMO"
FROM VW_INFO_CLIENTE_COMPLETA;

-- Verificamos la creacion del indice
SELECT table_name,
    index_name,
    index_type,
    uniqueness,
    status
FROM user_indexes
WHERE index_name = 'IDX_EFT_TARJETA_NUMRUN';

-- Verificamos las columnas del indice
SELECT index_name,
    column_name,
    column_position
FROM user_ind_columns
WHERE index_name = 'IDX_EFT_TARJETA_NUMRUN'
ORDER BY column_position;

/*
-- ANALISIS DE LA OPTIMIZACION--
Antes de crear el indie, el plan de ejecucion tenia un costo de 14
y realizaba un TABLE ACCESS FULL sobre TARJETA_CLIENTE

Se creo un indice compuesto sobre las columnas NUMRUN y NRO_TARJETA,
usadas en la agrupacion de tarjetas y la relacion con los clientes.

Despues de la optimizacion, Oracle utiliza INDEX FULL SCAN sobre 
IDX_TARJETA_NUMRUN, reduciendo el costo de 14 a 12, reduciendolo en 
alrededor de 14%.

Luego, se pudo verificar que la optimizacion mantiene los datos correctamente.
*/
