-- CASO 1: LISTADO DE CLIENTES
SELECT
    LTRIM(TO_CHAR(c.numrun, '99G999G999')) || '-' || c.dvrun
        AS "RUT Cliente",
        
    INITCAP(c.pnombre || ' ' || c.appaterno)
        AS "Nombre Cliente",
        
    UPPER(po.nombre_prof_ofic)
        AS "Profesión Cliente",
        
    TO_CHAR(c.fecha_inscripcion, 'DD-MM-YYYY')
        AS "Fecha de Inscripción",
        
    INITCAP(c.direccion)
        AS "Dirección Cliente"
        
FROM    cliente c
        JOIN profesion_oficio po
             ON po.cod_prof_ofic        = c.cod_prof_ofic
        JOIN tipo_cliente tc
             ON tc.cod_tipo_cliente     = c.cod_tipo_cliente

-- RESTRICCIONES             
WHERE   UPPER(tc.nombre_tipo_cliente) = 'TRABAJADORES DEPENDIENTES'     -- Sólo trabajadores dependientes
  AND   UPPER(po.nombre_prof_ofic) IN ('CONTADOR','VENDEDOR')           -- Profesiones requeridas
  AND   EXTRACT(YEAR FROM c.fecha_inscripcion) >
        ( SELECT ROUND(AVG(EXTRACT(YEAR FROM c2.fecha_inscripcion)))
          FROM cliente c2 )
          
ORDER BY c.numrun ASC, c.dvrun ASC;

-- CASO 2: AUMENTO DE CRÉDITO
CREATE TABLE clientes_cupos_compra AS
SELECT
    LTRIM(TO_CHAR(c.numrun, '99G999G999')) || '-' || c.dvrun
        AS "RUT Cliente",
    
    -- Edad del cliente    
    TRUNC(
        MONTHS_BETWEEN(TRUNC(SYSDATE), c.fecha_nacimiento) / 12
    )   AS EDAD,
    
    -- Cupo disponible para compra
    TO_CHAR(
        ROUND(NVL(t.cupo_disp_compra, 0)),
        'L9G999G999G990'
    )   AS CUPO_DISPONIBLE_COMPRA,
    
    UPPER(tc.nombre_tipo_cliente)
        AS TIPO_CLIENTE
        
FROM    cliente c
        JOIN tarjeta_cliente t
             ON t.numrun                = c.numrun
        JOIN tipo_cliente tc
             ON tc.cod_tipo_cliente     = c.cod_tipo_cliente

-- Cupo disponible actual > máximo cupo disponible del año anterior             
WHERE NVL(t.cupo_disp_compra, 0) >=
      (
        SELECT MAX(NVL(t2.cupo_disp_compra, 0))
        FROM   tarjeta_cliente t2
        WHERE  EXTRACT(YEAR FROM t2.fecha_solic_tarjeta)
               = EXTRACT(YEAR FROM SYSDATE) - 1
      )

ORDER BY EDAD ASC;

SELECT * FROM clientes_cupos_compra;