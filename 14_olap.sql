/* =====================================================================
   14_olap.sql | DataSalud La Libertad | CIIN1021P
   Operaciones OLAP sobre el esquema dw (1.6.3).
   ===================================================================== */
USE DataSalud_LaLibertad_Final;
GO
-- E.1 ROLL-UP / DRILL-DOWN: Anio -> Trimestre -> Mes
-- nivel: 0 = detalle por mes, 1 = subtotal trimestre, 3 = subtotal anio, 7 = total general
SELECT t.anio, t.trimestre, t.mes,
       SUM(f.cantidad_dosis) AS dosis,
       GROUPING_ID(t.anio, t.trimestre, t.mes) AS nivel
FROM dw.Fact_Vacunacion_DW f
JOIN dw.Dim_Tiempo t ON t.id_tiempo = f.id_tiempo
GROUP BY ROLLUP (t.anio, t.trimestre, t.mes)
ORDER BY t.anio, t.trimestre, t.mes;
GO
-- E.2 SLICE & DICE: fabricante y anio fijos, cruzado por grupo etario y tipo de dosis
SELECT p.grupo_etario, v.dosis_aplicada, SUM(f.cantidad_dosis) AS dosis
FROM dw.Fact_Vacunacion_DW f
JOIN dw.Dim_Tiempo t         ON t.id_tiempo = f.id_tiempo
JOIN dw.Dim_Vacuna v         ON v.sk_vacuna = f.sk_vacuna
JOIN dw.Dim_Perfil_Paciente p ON p.sk_perfil = f.sk_perfil
WHERE v.fabricante_abrev = 'PFIZER'   -- slice 1: fabricante
  AND t.anio = 2022                   -- slice 2: anio (ajustar)
GROUP BY p.grupo_etario, v.dosis_aplicada
ORDER BY p.grupo_etario, dosis DESC;
GO
-- E.4 TIEMPOS EN SQL SERVER (comparacion con Spark, 1.7.3). Ejecutar 5 veces.
DBCC DROPCLEANBUFFERS;  -- solo en entorno de pruebas
SET STATISTICS TIME ON;
-- Q-A: agregacion por establecimiento y grupo etario
SELECT establecimiento, grupo_etario, COUNT_BIG(*) AS dosis
FROM dbo.Fact_Vacunacion
GROUP BY establecimiento, grupo_etario;
-- Q-B: dosis de marzo de 2022 (esperado 46 527)
SELECT COUNT_BIG(*) AS dosis_marzo_2022
FROM dbo.Fact_Vacunacion
WHERE fecha_vacunacion >= '2022-03-01' AND fecha_vacunacion < '2022-04-01';
SET STATISTICS TIME OFF;
-- Filas validas, para cuadrar con el DataFrame de Spark
SELECT COUNT_BIG(*) AS filas_validas FROM dbo.Fact_Vacunacion;
GO
