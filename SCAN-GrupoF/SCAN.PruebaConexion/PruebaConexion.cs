using System;
using SCAN.AccesoDatos;

namespace SCAN.PruebaConexion
{
    /// <summary>
    /// Prueba rápida de la clase base ConexionBD: cuenta los estudiantes de la base SCAN.
    /// Debe mostrar 8 si el script se ejecutó completo.
    /// </summary>
    internal class PruebaConexion : ConexionBD
    {
        public int ContarEstudiantes()
        {
            object total = EjecutarEscalar("SELECT COUNT(*) FROM dbo.Estudiante", null);
            return Convert.ToInt32(total);
        }
    }

    internal static class Program
    {
        static void Main()
        {
            PruebaConexion prueba = new PruebaConexion();
            Console.WriteLine("Estudiantes en la base SCAN: " + prueba.ContarEstudiantes());
            Console.ReadLine();
        }
    }
}
