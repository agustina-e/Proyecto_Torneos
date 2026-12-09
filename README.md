=================================================================
PROYECTO: SISTEMA DE GESTIÓN DE TORNEOS
=================================================================

REQUISITOS PREVIOS
- Windows.
- Visual Studio 2022.
- .NET 8 SDK.
- SQL Server.
- SQL Server Management Studio (SSMS).

=================================================================
1. CONFIGURACIÓN DE LA BASE DE DATOS
=================================================================

1. Abrir SQL Server Management Studio y conectarse a la instancia local.
2. Abrir el archivo BD_Proyecto.sql, ubicado en la carpeta raíz
   Proyecto_Formulario.
3. Ejecutar el script con F5.

El script:
- Crea BD_Proyecto solamente si todavía no existe.
- Crea las tablas Equipos, Jugadores y Usuarios solamente si faltan.
- Agrega las restricciones que no estén presentes.
- Inserta los datos de prueba solamente si todavía no existen.
- Crea o actualiza los Stored Procedures incluidos.

El script está preparado para volver a ejecutarse sin intentar crear
nuevamente las tablas existentes ni duplicar los datos de prueba.
Los Stored Procedures se definen mediante CREATE OR ALTER PROCEDURE:
si no existen se crean y, si existen, se actualiza su definición.

Existe una copia del script en BaseDeDatos/Script_BD_Proyecto.sql.
Ambos archivos deben mantenerse sincronizados. Para la instalación,
se recomienda ejecutar el script ubicado en la raíz del proyecto.

=================================================================
2. CONFIGURACIÓN DE LA CONEXIÓN
=================================================================

La cadena de conexión se encuentra en:
Proyecto_Formulario/Datos/Conexion.cs

Cadena utilizada:
Server=.;Database=BD_Proyecto;Integrated Security=True;TrustServerCertificate=True;

Server=. indica la instancia predeterminada de SQL Server del equipo.
Si se utiliza una instancia con nombre, modificar Server con el nombre
que corresponda. Por ejemplo:
Server=.\SQLEXPRESS;Database=BD_Proyecto;Integrated Security=True;TrustServerCertificate=True;

La aplicación utiliza autenticación integrada de Windows. El usuario
de Windows que ejecuta la aplicación debe tener permisos sobre la base.

=================================================================
3. CREDENCIALES DE PRUEBA
=================================================================

Rol             Usuario       Contraseña   Primer ingreso
Administrador   admin001      admin123     No
General         jperez123     4211         Sí
General         cgomez555     messi123     No
General         caguero539    4211         No
Administrador   ldelgado777   5555         No

El usuario jperez123 tiene PrimerIngreso activo y debe cambiar la
contraseña al ingresar por primera vez.

Código de recuperación de contraseña: 1234.
Está definido como constante CODIGO_RECUPERACION en
Formularios/frmRecuperarContrasena.cs.

=================================================================
4. STORED PROCEDURES
=================================================================

Los procedimientos almacenados se encuentran definidos en ambos
scripts SQL y se utilizan desde formularios mediante ADO.NET.

- dbo.sp_Equipos_Listar: consulta los equipos para el panel administrador.
- dbo.sp_Equipos_Eliminar: elimina un equipo por su identificador.
- dbo.sp_Usuarios_ValidarLogin: valida usuario y contraseña y devuelve
  el rol y el indicador de primer ingreso.
- dbo.sp_Usuarios_Registrar: registra un usuario, controla DNI duplicado
  y genera un nombre de usuario único.
- dbo.sp_Usuarios_ObtenerPerfil: recupera los datos del perfil.
- dbo.sp_Usuarios_ActualizarPerfil: actualiza los datos editables del perfil.

Otras operaciones del sistema continúan utilizando consultas SQL
parametrizadas desde C# y una transacción ADO.NET para el alta de equipos
junto con sus jugadores.

=================================================================
5. INTEGRANTES
=================================================================

- Cynthia Aguero
- Agustina Espinoza
- Zoe Avellaneda
- Luna Delgado

=================================================================
