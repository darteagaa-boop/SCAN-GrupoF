using System;
using System.Configuration;
using System.Data;
using Microsoft.Data.SqlClient;

namespace SCAN.AccesoDatos
{
    /// <summary>
    /// Clase base de acceso a datos. Todas las clases CAD heredan de ella.
    /// Guarda la conexión a SQL Server y ejecuta consultas parametrizadas.
    /// Autores: Marcillo, Arteaga, Barrionuevo y Calle (sesión conjunta).
    /// </summary>
    public abstract class ConexionBD
    {
        private readonly string _cadenaConexion;

        /// <summary>
        /// Lee la cadena de conexión "SCAN" del archivo App.config.
        /// La cadena usa autenticación de Windows, sin usuario ni contraseña.
        /// </summary>
        protected ConexionBD()
        {
            ConnectionStringSettings configuracion = ConfigurationManager.ConnectionStrings["SCAN"];
            if (configuracion == null || string.IsNullOrWhiteSpace(configuracion.ConnectionString))
            {
                throw new InvalidOperationException("No se encontró la cadena de conexión SCAN en App.config.");
            }
            _cadenaConexion = configuracion.ConnectionString;
        }

        /// <summary>
        /// Constructor para las pruebas unitarias, que reciben otra cadena de conexión.
        /// </summary>
        /// <param name="cadenaConexion">Cadena de conexión a usar.</param>
        protected ConexionBD(string cadenaConexion)
        {
            if (string.IsNullOrWhiteSpace(cadenaConexion))
            {
                throw new ArgumentException("La cadena de conexión no puede estar vacía.", nameof(cadenaConexion));
            }
            _cadenaConexion = cadenaConexion;
        }

        /// <summary>
        /// Crea una conexión nueva, todavía cerrada.
        /// Quien la usa debe abrirla dentro de un bloque using.
        /// </summary>
        /// <returns>Conexión a la base de datos SCAN.</returns>
        protected SqlConnection ObtenerConexion()
        {
            return new SqlConnection(_cadenaConexion);
        }

        /// <summary>
        /// Ejecuta INSERT, UPDATE o DELETE.
        /// </summary>
        /// <param name="sql">Consulta con parámetros, por ejemplo @identificacion.</param>
        /// <param name="parametros">Valores de los parámetros.</param>
        /// <returns>Número de filas afectadas.</returns>
        protected int EjecutarComando(string sql, SqlParameter[] parametros)
        {
            using (SqlConnection conexion = ObtenerConexion())
            using (SqlCommand comando = CrearComando(conexion, sql, parametros))
            {
                conexion.Open();
                return comando.ExecuteNonQuery();
            }
        }

        /// <summary>
        /// Ejecuta un SELECT y devuelve todas las filas.
        /// </summary>
        /// <param name="sql">Consulta con parámetros.</param>
        /// <param name="parametros">Valores de los parámetros.</param>
        /// <returns>Tabla con el resultado de la consulta.</returns>
        protected DataTable EjecutarConsulta(string sql, SqlParameter[] parametros)
        {
            DataTable tabla = new DataTable();
            using (SqlConnection conexion = ObtenerConexion())
            using (SqlCommand comando = CrearComando(conexion, sql, parametros))
            using (SqlDataAdapter adaptador = new SqlDataAdapter(comando))
            {
                adaptador.Fill(tabla);
            }
            return tabla;
        }

        /// <summary>
        /// Ejecuta una consulta que devuelve un solo valor,
        /// por ejemplo SELECT COUNT(*) o el Id generado con SCOPE_IDENTITY().
        /// </summary>
        /// <param name="sql">Consulta con parámetros.</param>
        /// <param name="parametros">Valores de los parámetros.</param>
        /// <returns>Primer valor de la primera fila, o null si no hay filas.</returns>
        protected object EjecutarEscalar(string sql, SqlParameter[] parametros)
        {
            using (SqlConnection conexion = ObtenerConexion())
            using (SqlCommand comando = CrearComando(conexion, sql, parametros))
            {
                conexion.Open();
                object valor = comando.ExecuteScalar();
                return valor == DBNull.Value ? null : valor;
            }
        }

        /// <summary>
        /// Prepara el comando con sus parámetros. Nunca une textos para armar la consulta.
        /// </summary>
        private static SqlCommand CrearComando(SqlConnection conexion, string sql, SqlParameter[] parametros)
        {
            SqlCommand comando = new SqlCommand(sql, conexion);
            comando.CommandType = CommandType.Text;
            if (parametros != null)
            {
                foreach (SqlParameter parametro in parametros)
                {
                    parametro.Value ??= DBNull.Value;
                    comando.Parameters.Add(parametro);
                }
            }
            return comando;
        }
    }
}
