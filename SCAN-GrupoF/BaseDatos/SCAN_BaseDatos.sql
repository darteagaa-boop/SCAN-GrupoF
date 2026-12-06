/* ================================================================
   SCAN - Sistema de Control de Asistencia y Notas
   Script de creación de la base de datos (artefacto A-13)
   Motor: SQL Server 2025, autenticación de Windows
   Elaboran: Arteaga y Calle. Revisan: Marcillo y Barrionuevo
   Ejecutar completo en SQL Server Management Studio (F5)
   ================================================================ */

-- 1. Crear la base de datos
IF DB_ID(N'SCAN') IS NULL
    CREATE DATABASE SCAN;
GO
USE SCAN;
GO

-- 2. Eliminar las tablas si ya existen (orden inverso por las claves foráneas)
DROP TABLE IF EXISTS dbo.ResultadoFinal;
DROP TABLE IF EXISTS dbo.Asistencia;
DROP TABLE IF EXISTS dbo.NotaParcial;
DROP TABLE IF EXISTS dbo.Parcial;
DROP TABLE IF EXISTS dbo.Estudiante;
DROP TABLE IF EXISTS dbo.Materia;
GO

-- 3. Crear las tablas
-- Datos de la materia del docente usuario y reglas de aprobación.
CREATE TABLE dbo.Materia (
    IdMateria             INT IDENTITY(1,1)   NOT NULL,
    Nombre                NVARCHAR(100)       NOT NULL,
    Periodo               NVARCHAR(20)        NOT NULL,
    TotalClases           INT                 NOT NULL,
    NotaMinimaAprobacion  DECIMAL(4,2)        NOT NULL CONSTRAINT DF_Materia_NotaMinimaAprobacion DEFAULT (7.00),
    AsistenciaMinima      DECIMAL(5,2)        NOT NULL CONSTRAINT DF_Materia_AsistenciaMinima DEFAULT (70.00),
    CONSTRAINT PK_Materia PRIMARY KEY (IdMateria),
    CONSTRAINT CK_Materia_TotalClases CHECK (TotalClases > 0),
    CONSTRAINT CK_Materia_NotaMinimaAprobacion CHECK (NotaMinimaAprobacion BETWEEN 0 AND 10),
    CONSTRAINT CK_Materia_AsistenciaMinima CHECK (AsistenciaMinima BETWEEN 0 AND 100)
);
GO

-- Estudiantes inscritos en la materia.
CREATE TABLE dbo.Estudiante (
    IdEstudiante          INT IDENTITY(1,1)   NOT NULL,
    IdMateria             INT                 NOT NULL,
    Identificacion        NVARCHAR(13)        NOT NULL,
    Nombres               NVARCHAR(60)        NOT NULL,
    Apellidos             NVARCHAR(60)        NOT NULL,
    FechaRegistro         DATETIME2(0)        NOT NULL CONSTRAINT DF_Estudiante_FechaRegistro DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Estudiante PRIMARY KEY (IdEstudiante),
    CONSTRAINT FK_Estudiante_Materia FOREIGN KEY (IdMateria) REFERENCES dbo.Materia (IdMateria),
    CONSTRAINT UQ_Estudiante_Materia_Identificacion UNIQUE (IdMateria, Identificacion)
);
GO

-- Parciales de la materia con su peso en la nota final.
CREATE TABLE dbo.Parcial (
    IdParcial             INT IDENTITY(1,1)   NOT NULL,
    IdMateria             INT                 NOT NULL,
    Numero                TINYINT             NOT NULL,
    Descripcion           NVARCHAR(50)        NOT NULL,
    Peso                  DECIMAL(5,2)        NOT NULL,
    CONSTRAINT PK_Parcial PRIMARY KEY (IdParcial),
    CONSTRAINT FK_Parcial_Materia FOREIGN KEY (IdMateria) REFERENCES dbo.Materia (IdMateria),
    CONSTRAINT UQ_Parcial_Materia_Numero UNIQUE (IdMateria, Numero),
    CONSTRAINT CK_Parcial_Numero CHECK (Numero > 0),
    CONSTRAINT CK_Parcial_Peso CHECK (Peso > 0 AND Peso <= 100)
);
GO

-- Nota de cada estudiante en cada parcial.
CREATE TABLE dbo.NotaParcial (
    IdNota                INT IDENTITY(1,1)   NOT NULL,
    IdEstudiante          INT                 NOT NULL,
    IdParcial             INT                 NOT NULL,
    Nota                  DECIMAL(4,2)        NOT NULL,
    FechaRegistro         DATETIME2(0)        NOT NULL CONSTRAINT DF_NotaParcial_FechaRegistro DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_NotaParcial PRIMARY KEY (IdNota),
    CONSTRAINT FK_NotaParcial_Estudiante FOREIGN KEY (IdEstudiante) REFERENCES dbo.Estudiante (IdEstudiante),
    CONSTRAINT FK_NotaParcial_Parcial FOREIGN KEY (IdParcial) REFERENCES dbo.Parcial (IdParcial),
    CONSTRAINT UQ_NotaParcial_Estudiante_Parcial UNIQUE (IdEstudiante, IdParcial),
    CONSTRAINT CK_NotaParcial_Nota CHECK (Nota BETWEEN 0 AND 10)
);
GO

-- Asistencia acumulada de cada estudiante.
CREATE TABLE dbo.Asistencia (
    IdAsistencia          INT IDENTITY(1,1)   NOT NULL,
    IdEstudiante          INT                 NOT NULL,
    ClasesAsistidas       INT                 NULL,
    Porcentaje            DECIMAL(5,2)        NOT NULL,
    FechaRegistro         DATETIME2(0)        NOT NULL CONSTRAINT DF_Asistencia_FechaRegistro DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Asistencia PRIMARY KEY (IdAsistencia),
    CONSTRAINT FK_Asistencia_Estudiante FOREIGN KEY (IdEstudiante) REFERENCES dbo.Estudiante (IdEstudiante),
    CONSTRAINT UQ_Asistencia_Estudiante UNIQUE (IdEstudiante),
    CONSTRAINT CK_Asistencia_ClasesAsistidas CHECK (ClasesAsistidas >= 0),
    CONSTRAINT CK_Asistencia_Porcentaje CHECK (Porcentaje BETWEEN 0 AND 100)
);
GO

-- Nota final y estado calculados para cada estudiante.
CREATE TABLE dbo.ResultadoFinal (
    IdResultado           INT IDENTITY(1,1)   NOT NULL,
    IdEstudiante          INT                 NOT NULL,
    NotaFinal             DECIMAL(4,2)        NOT NULL,
    PorcentajeAsistencia  DECIMAL(5,2)        NOT NULL,
    Estado                NVARCHAR(10)        NOT NULL,
    FechaCalculo          DATETIME2(0)        NOT NULL CONSTRAINT DF_ResultadoFinal_FechaCalculo DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_ResultadoFinal PRIMARY KEY (IdResultado),
    CONSTRAINT FK_ResultadoFinal_Estudiante FOREIGN KEY (IdEstudiante) REFERENCES dbo.Estudiante (IdEstudiante),
    CONSTRAINT UQ_ResultadoFinal_Estudiante UNIQUE (IdEstudiante),
    CONSTRAINT CK_ResultadoFinal_NotaFinal CHECK (NotaFinal BETWEEN 0 AND 10),
    CONSTRAINT CK_ResultadoFinal_PorcentajeAsistencia CHECK (PorcentajeAsistencia BETWEEN 0 AND 100),
    CONSTRAINT CK_ResultadoFinal_Estado CHECK (Estado IN (N'Aprobado', N'Supletorio', N'Reprobado'))
);
GO

-- 4. Datos de prueba
-- Cubren los casos de las pruebas de sensibilidad del formulario FPA-SCAN-01.
INSERT INTO dbo.Materia (Nombre, Periodo, TotalClases, NotaMinimaAprobacion, AsistenciaMinima)
VALUES (N'Programación I', N'2026-2S', 40, 7.00, 70.00);

INSERT INTO dbo.Parcial (IdMateria, Numero, Descripcion, Peso)
VALUES (1, 1, N'Primer parcial', 50.00),
       (1, 2, N'Segundo parcial', 50.00);

INSERT INTO dbo.Estudiante (IdMateria, Identificacion, Nombres, Apellidos)
VALUES (1, N'1250000001', N'Ana María', N'Bravo Cedeño'),
       (1, N'1250000002', N'Luis Andrés', N'Cevallos Mora'),
       (1, N'1250000003', N'Carla Daniela', N'Zambrano Vera'),
       (1, N'1250000004', N'Jorge Iván', N'Macías León'),
       (1, N'1250000005', N'María José', N'Loor Pinargote'),
       (1, N'1250000006', N'Pedro Pablo', N'Vélez Anchundia'),
       (1, N'1250000007', N'Sofía Elena', N'Mendoza Cruz'),
       (1, N'1250000008', N'Diego Alonso', N'Párraga Solís');

INSERT INTO dbo.NotaParcial (IdEstudiante, IdParcial, Nota)
VALUES (1, 1, 8.50),
       (1, 2, 9.00),
       (2, 1, 6.00),
       (2, 2, 6.50),
       (3, 1, 9.00),
       (3, 2, 9.00),
       (4, 1, 7.00),
       (4, 2, 7.00),
       (5, 1, 7.00),
       (5, 2, 6.99),
       (6, 1, 9.00),
       (6, 2, 9.00),
       (7, 1, 10.00),
       (7, 2, 4.00),
       (8, 1, 8.00);

INSERT INTO dbo.Asistencia (IdEstudiante, ClasesAsistidas, Porcentaje)
VALUES (1, 36, 90.00),
       (2, 34, 85.00),
       (3, 27, 67.50),
       (4, 28, 70.00),
       (5, 30, 75.00),
       (6, NULL, 69.90),
       (7, 40, 100.00),
       (8, 32, 80.00);
GO

-- Casos de prueba de los datos anteriores
--   Estudiante 1. Aprobado normal
--   Estudiante 2. Supletorio
--   Estudiante 3. Reprobado por asistencia (67,5 %) con buenas notas
--   Estudiante 4. Límite exacto, nota 7,00 y asistencia 70 %
--   Estudiante 5. Truncamiento, 6,995 queda 6,99 y va a supletorio
--   Estudiante 6. Porcentaje ingresado directamente, 69,9 % reprueba
--   Estudiante 7. Límites 0 a 10, promedio 7,00 aprueba
--   Estudiante 8. Sin la nota del segundo parcial, datos incompletos

-- 5. Verificación de la estructura (evidencia de la base de datos implementada, A-19)
SELECT t.name AS Tabla, COUNT(c.column_id) AS Columnas
FROM sys.tables t JOIN sys.columns c ON c.object_id = t.object_id
GROUP BY t.name ORDER BY t.name;

SELECT OBJECT_NAME(parent_object_id) AS Tabla, name AS Restriccion, type_desc AS Tipo
FROM sys.objects
WHERE type IN ('PK', 'F', 'UQ', 'C', 'D')
ORDER BY Tabla, Tipo;
GO

-- 6. Resultados esperados de los datos de prueba
-- Sirven para comparar con lo que calcula el sistema (pruebas PU-05, PU-06, PSN-02 a PSN-05).
-- ROUND(valor, 2, 1) trunca a dos decimales, igual que el sistema.
WITH Calculo AS (
    SELECT e.IdEstudiante, e.Apellidos, e.Nombres,
           COUNT(n.IdNota) AS NotasRegistradas,
           (SELECT COUNT(*) FROM dbo.Parcial p2 WHERE p2.IdMateria = e.IdMateria) AS ParcialesMateria,
           ROUND(SUM(n.Nota * p.Peso) / 100.0, 2, 1) AS NotaFinal,
           a.Porcentaje, m.NotaMinimaAprobacion, m.AsistenciaMinima
    FROM dbo.Estudiante e
    JOIN dbo.Materia m ON m.IdMateria = e.IdMateria
    LEFT JOIN dbo.NotaParcial n ON n.IdEstudiante = e.IdEstudiante
    LEFT JOIN dbo.Parcial p ON p.IdParcial = n.IdParcial
    LEFT JOIN dbo.Asistencia a ON a.IdEstudiante = e.IdEstudiante
    GROUP BY e.IdEstudiante, e.IdMateria, e.Apellidos, e.Nombres, a.Porcentaje, m.NotaMinimaAprobacion, m.AsistenciaMinima
)
SELECT IdEstudiante, Apellidos, Nombres, NotaFinal, Porcentaje,
       CASE WHEN NotasRegistradas < ParcialesMateria OR Porcentaje IS NULL THEN N'Datos incompletos'
            WHEN Porcentaje < AsistenciaMinima THEN N'Reprobado'
            WHEN NotaFinal >= NotaMinimaAprobacion THEN N'Aprobado'
            ELSE N'Supletorio' END AS EstadoEsperado
FROM Calculo ORDER BY IdEstudiante;
GO

-- 7. Permisos mínimos (opcional, prueba PSE-06)
-- Reemplazar EQUIPO\usuario por la cuenta de Windows del docente usuario y quitar los guiones.
-- CREATE LOGIN [EQUIPO\usuario] FROM WINDOWS;
-- CREATE USER [EQUIPO\usuario] FOR LOGIN [EQUIPO\usuario];
-- ALTER ROLE db_datareader ADD MEMBER [EQUIPO\usuario];
-- ALTER ROLE db_datawriter ADD MEMBER [EQUIPO\usuario];
