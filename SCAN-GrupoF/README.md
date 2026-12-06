# SCAN, Sistema de Control de Asistencia y Notas

Proyecto del Grupo F para la asignatura Verificación y Validación de Software de la Universidad Técnica Estatal de Quevedo. Docente Ing. Portilla Olvera Gilberto Elias.

SCAN es una aplicación de escritorio para un solo docente y una materia. Registra estudiantes, notas parciales y asistencia, calcula la nota final truncada a dos decimales y determina si cada estudiante aprueba, va a supletorio o reprueba.

## Integrantes

| Integrante | Módulo |
|---|---|
| Marcillo Ponce Alberto Jeanpool | Estudiantes |
| Arteaga Alava Danela Dayana | Notas parciales y menú principal |
| Barrionuevo Fuentes Carlos Daniel | Asistencia y consulta de resultados |
| Calle Delgado Kamila Annabella | Cálculo de la nota final y del estado |

## Tecnologías

C# con .NET 10, SQL Server 2025 (LocalDB) con autenticación de Windows y Visual Studio.

## Contenido del repositorio

| Carpeta o archivo | Contenido |
|---|---|
| `BaseDatos/SCAN_BaseDatos.sql` | Script que crea la base SCAN, sus seis tablas y los datos de prueba |
| `BaseDatos/SCAN.bak` | Respaldo de la base de datos implementada |
| `SCAN.PruebaConexion/ConexionBD.cs` | Clase base de acceso a datos que heredan todas las clases CAD |
| `SCAN.PruebaConexion/PruebaConexion.cs` | Prueba que cuenta los estudiantes de la base |
| `SCAN.PruebaConexion/App.config` | Cadena de conexión con autenticación de Windows |
| `SCAN.slnx` | Solución de Visual Studio |

## Cómo ejecutar

1. Abrir SQL Server Management Studio y conectarse a `(localdb)\MSSQLLocalDB` con autenticación de Windows.
2. Ejecutar completo el archivo `BaseDatos/SCAN_BaseDatos.sql` con F5. También se puede restaurar `BaseDatos/SCAN.bak`.
3. Abrir `SCAN.slnx` en Visual Studio y ejecutar el proyecto SCAN.PruebaConexion.
4. La consola debe mostrar `Estudiantes en la base SCAN: 8`.

Si se usa una instancia de SQL Server instalada en lugar de LocalDB, hay que cambiar `Server` en `App.config` por `.` o por `localhost\SQLEXPRESS`.

## Estado

Primer avance. Están terminados los artefactos de análisis y diseño, la base de datos implementada y la clase base de acceso a datos. La programación de los módulos empieza el 07/12/2026.
