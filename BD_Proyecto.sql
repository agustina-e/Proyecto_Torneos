/*
    SISTEMA DE GESTION DE TORNEOS
    Base de datos: BD_Proyecto

    Script idempotente: si la base, tablas, restricciones o datos de prueba
    ya existen, no intenta crearlos nuevamente.
*/

USE [master];
GO

IF DB_ID(N'BD_Proyecto') IS NULL
BEGIN
    EXEC(N'CREATE DATABASE [BD_Proyecto]');
END;
GO

USE [BD_Proyecto];
GO

/* =====================================================
   1. TABLAS: se crean solamente si no existen
   ===================================================== */

IF OBJECT_ID(N'dbo.Equipos', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Equipos
    (
        IdEquipo INT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_Equipos PRIMARY KEY,
        NombreEquipo VARCHAR(100) NOT NULL,
        Categoria VARCHAR(50) NOT NULL,
        CantidadJugadores INT NOT NULL,
        CONSTRAINT UQ_Equipos_NombreEquipo UNIQUE (NombreEquipo)
    );
END;
GO

IF OBJECT_ID(N'dbo.Jugadores', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Jugadores
    (
        IdJugador INT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_Jugadores PRIMARY KEY,
        Nombre VARCHAR(50) NOT NULL,
        Apellido VARCHAR(50) NOT NULL,
        Edad INT NOT NULL,
        Dni VARCHAR(8) NOT NULL,
        IdEquipo INT NOT NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.Usuarios', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Usuarios
    (
        IdUsuario INT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_Usuarios PRIMARY KEY,
        Usuario VARCHAR(50) NOT NULL,
        Contrasena VARCHAR(100) NOT NULL,
        Rol VARCHAR(20) NOT NULL,
        PrimerIngreso BIT NOT NULL
            CONSTRAINT DF_Usuarios_PrimerIngreso DEFAULT (1),
        Nombre VARCHAR(50) NOT NULL,
        Apellido VARCHAR(50) NOT NULL,
        Dni VARCHAR(8) NOT NULL,
        Telefono VARCHAR(10) NOT NULL,
        Email VARCHAR(100) NOT NULL,
        Genero VARCHAR(20) NOT NULL,
        FechaNacimiento DATE NULL
    );
END;
GO

/* Compatibilidad con bases creadas por una versión anterior del script. */
IF COL_LENGTH(N'dbo.Usuarios', N'FechaNacimiento') IS NULL
BEGIN
    ALTER TABLE dbo.Usuarios ADD FechaNacimiento DATE NULL;
END;
GO

/* =====================================================
   2. RESTRICCIONES: se agregan solo si faltan
   ===================================================== */

IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes AS i
    WHERE i.object_id = OBJECT_ID(N'dbo.Equipos')
      AND i.is_unique = 1
      AND i.is_hypothetical = 0
      AND EXISTS
      (
          SELECT 1
          FROM sys.index_columns AS ic
          INNER JOIN sys.columns AS c
              ON c.object_id = ic.object_id
             AND c.column_id = ic.column_id
          WHERE ic.object_id = i.object_id
            AND ic.index_id = i.index_id
            AND ic.key_ordinal = 1
            AND c.name = N'NombreEquipo'
      )
      AND 1 =
      (
          SELECT COUNT(*)
          FROM sys.index_columns AS ic2
          WHERE ic2.object_id = i.object_id
            AND ic2.index_id = i.index_id
            AND ic2.key_ordinal > 0
      )
)
BEGIN
    ALTER TABLE dbo.Equipos
        ADD CONSTRAINT UQ_Equipos_NombreEquipo UNIQUE (NombreEquipo);
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes AS i
    WHERE i.object_id = OBJECT_ID(N'dbo.Usuarios')
      AND i.is_unique = 1 AND i.is_hypothetical = 0
      AND EXISTS
      (
          SELECT 1 FROM sys.index_columns AS ic
          INNER JOIN sys.columns AS c
              ON c.object_id = ic.object_id AND c.column_id = ic.column_id
          WHERE ic.object_id = i.object_id AND ic.index_id = i.index_id
            AND ic.key_ordinal = 1 AND c.name = N'Dni'
      )
      AND 1 =
      (
          SELECT COUNT(*) FROM sys.index_columns AS ic2
          WHERE ic2.object_id = i.object_id AND ic2.index_id = i.index_id
            AND ic2.key_ordinal > 0
      )
)
BEGIN
    ALTER TABLE dbo.Usuarios
        ADD CONSTRAINT UQ_Usuarios_Dni UNIQUE (Dni);
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes AS i
    WHERE i.object_id = OBJECT_ID(N'dbo.Usuarios')
      AND i.is_unique = 1 AND i.is_hypothetical = 0
      AND EXISTS
      (
          SELECT 1 FROM sys.index_columns AS ic
          INNER JOIN sys.columns AS c
              ON c.object_id = ic.object_id AND c.column_id = ic.column_id
          WHERE ic.object_id = i.object_id AND ic.index_id = i.index_id
            AND ic.key_ordinal = 1 AND c.name = N'Usuario'
      )
      AND 1 =
      (
          SELECT COUNT(*) FROM sys.index_columns AS ic2
          WHERE ic2.object_id = i.object_id AND ic2.index_id = i.index_id
            AND ic2.key_ordinal > 0
      )
)
BEGIN
    ALTER TABLE dbo.Usuarios
        ADD CONSTRAINT UQ_Usuarios_Usuario UNIQUE (Usuario);
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.default_constraints AS dc
    INNER JOIN sys.columns AS c
        ON c.object_id = dc.parent_object_id
       AND c.column_id = dc.parent_column_id
    WHERE dc.parent_object_id = OBJECT_ID(N'dbo.Usuarios')
      AND c.name = N'PrimerIngreso'
)
BEGIN
    ALTER TABLE dbo.Usuarios
        ADD CONSTRAINT DF_Usuarios_PrimerIngreso DEFAULT (1) FOR PrimerIngreso;
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.foreign_keys AS fk
    INNER JOIN sys.foreign_key_columns AS fkc
        ON fkc.constraint_object_id = fk.object_id
    INNER JOIN sys.columns AS pc
        ON pc.object_id = fkc.parent_object_id
       AND pc.column_id = fkc.parent_column_id
    INNER JOIN sys.columns AS rc
        ON rc.object_id = fkc.referenced_object_id
       AND rc.column_id = fkc.referenced_column_id
    WHERE fk.parent_object_id = OBJECT_ID(N'dbo.Jugadores')
      AND fk.referenced_object_id = OBJECT_ID(N'dbo.Equipos')
      AND pc.name = N'IdEquipo'
      AND rc.name = N'IdEquipo'
)
BEGIN
    ALTER TABLE dbo.Jugadores WITH CHECK
        ADD CONSTRAINT FK_Jugadores_Equipos
        FOREIGN KEY (IdEquipo)
        REFERENCES dbo.Equipos (IdEquipo)
        ON DELETE CASCADE;
END;
GO

/* =====================================================
   3. DATOS DE PRUEBA: insertar solo si no existen
   Se conservan los identificadores del script original.
   ===================================================== */

SET IDENTITY_INSERT dbo.Equipos ON;

IF NOT EXISTS (SELECT 1 FROM dbo.Equipos WHERE IdEquipo = 2 OR NombreEquipo = 'boca')
BEGIN
    INSERT INTO dbo.Equipos (IdEquipo, NombreEquipo, Categoria, CantidadJugadores)
    VALUES (2, 'boca', 'Sub-17', 5);
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Equipos WHERE IdEquipo = 3 OR NombreEquipo = 'river')
BEGIN
    INSERT INTO dbo.Equipos (IdEquipo, NombreEquipo, Categoria, CantidadJugadores)
    VALUES (3, 'river', 'Sub-15', 5);
END;

SET IDENTITY_INSERT dbo.Equipos OFF;
GO

SET IDENTITY_INSERT dbo.Jugadores ON;

IF EXISTS (SELECT 1 FROM dbo.Equipos WHERE IdEquipo = 2 AND NombreEquipo = 'boca')
   AND NOT EXISTS (SELECT 1 FROM dbo.Jugadores WHERE IdJugador = 6 OR Dni = '11111111')
    INSERT INTO dbo.Jugadores (IdJugador, Nombre, Apellido, Edad, Dni, IdEquipo)
    VALUES (6, 'agus', 'espi', 18, '11111111', 2);

IF EXISTS (SELECT 1 FROM dbo.Equipos WHERE IdEquipo = 2 AND NombreEquipo = 'boca')
   AND NOT EXISTS (SELECT 1 FROM dbo.Jugadores WHERE IdJugador = 7 OR Dni = '22222222')
    INSERT INTO dbo.Jugadores (IdJugador, Nombre, Apellido, Edad, Dni, IdEquipo)
    VALUES (7, 'zoe', 'avalla', 20, '22222222', 2);

IF EXISTS (SELECT 1 FROM dbo.Equipos WHERE IdEquipo = 2 AND NombreEquipo = 'boca')
   AND NOT EXISTS (SELECT 1 FROM dbo.Jugadores WHERE IdJugador = 8 OR Dni = '33333333')
    INSERT INTO dbo.Jugadores (IdJugador, Nombre, Apellido, Edad, Dni, IdEquipo)
    VALUES (8, 'luna', 'nose', 21, '33333333', 2);

IF EXISTS (SELECT 1 FROM dbo.Equipos WHERE IdEquipo = 2 AND NombreEquipo = 'boca')
   AND NOT EXISTS (SELECT 1 FROM dbo.Jugadores WHERE IdJugador = 9 OR Dni = '44444444')
    INSERT INTO dbo.Jugadores (IdJugador, Nombre, Apellido, Edad, Dni, IdEquipo)
    VALUES (9, 'cyn', 'aguero', 25, '44444444', 2);

IF EXISTS (SELECT 1 FROM dbo.Equipos WHERE IdEquipo = 2 AND NombreEquipo = 'boca')
   AND NOT EXISTS (SELECT 1 FROM dbo.Jugadores WHERE IdJugador = 10 OR Dni = '55555555')
    INSERT INTO dbo.Jugadores (IdJugador, Nombre, Apellido, Edad, Dni, IdEquipo)
    VALUES (10, 'luca', 'nosee', 22, '55555555', 2);

IF EXISTS (SELECT 1 FROM dbo.Equipos WHERE IdEquipo = 3 AND NombreEquipo = 'river')
   AND NOT EXISTS (SELECT 1 FROM dbo.Jugadores WHERE IdJugador = 11 OR Dni = '41234567')
    INSERT INTO dbo.Jugadores (IdJugador, Nombre, Apellido, Edad, Dni, IdEquipo)
    VALUES (11, 'Carlos', 'Gómez', 24, '41234567', 3);

IF EXISTS (SELECT 1 FROM dbo.Equipos WHERE IdEquipo = 3 AND NombreEquipo = 'river')
   AND NOT EXISTS (SELECT 1 FROM dbo.Jugadores WHERE IdJugador = 12 OR Dni = '38987654')
    INSERT INTO dbo.Jugadores (IdJugador, Nombre, Apellido, Edad, Dni, IdEquipo)
    VALUES (12, 'María', 'Fernández', 30, '38987654', 3);

IF EXISTS (SELECT 1 FROM dbo.Equipos WHERE IdEquipo = 3 AND NombreEquipo = 'river')
   AND NOT EXISTS (SELECT 1 FROM dbo.Jugadores WHERE IdJugador = 13 OR Dni = '43555444')
    INSERT INTO dbo.Jugadores (IdJugador, Nombre, Apellido, Edad, Dni, IdEquipo)
    VALUES (13, 'Lucía', 'Martínez', 21, '43555444', 3);

IF EXISTS (SELECT 1 FROM dbo.Equipos WHERE IdEquipo = 3 AND NombreEquipo = 'river')
   AND NOT EXISTS (SELECT 1 FROM dbo.Jugadores WHERE IdJugador = 14 OR Dni = '39111222')
    INSERT INTO dbo.Jugadores (IdJugador, Nombre, Apellido, Edad, Dni, IdEquipo)
    VALUES (14, 'Martín', 'Rodríguez', 27, '39111222', 3);

IF EXISTS (SELECT 1 FROM dbo.Equipos WHERE IdEquipo = 3 AND NombreEquipo = 'river')
   AND NOT EXISTS (SELECT 1 FROM dbo.Jugadores WHERE IdJugador = 15 OR Dni = '40888999')
    INSERT INTO dbo.Jugadores (IdJugador, Nombre, Apellido, Edad, Dni, IdEquipo)
    VALUES (15, 'Sofía', 'López', 25, '40888999', 3);

SET IDENTITY_INSERT dbo.Jugadores OFF;
GO

SET IDENTITY_INSERT dbo.Usuarios ON;

IF NOT EXISTS (SELECT 1 FROM dbo.Usuarios WHERE IdUsuario = 1 OR Usuario = 'admin001' OR Dni = '11111111')
BEGIN
    INSERT INTO dbo.Usuarios
        (IdUsuario, Usuario, Contrasena, Rol, PrimerIngreso, Nombre, Apellido, Dni, Telefono, Email, Genero, FechaNacimiento)
    VALUES
        (1, 'admin001', 'admin123', 'Administrador', 0, 'Ana', 'Administrador', '11111111', '1111111111', 'admin@liga.com', 'Femenino', NULL);
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Usuarios WHERE IdUsuario = 2 OR Usuario = 'jperez123' OR Dni = '22222222')
BEGIN
    INSERT INTO dbo.Usuarios
        (IdUsuario, Usuario, Contrasena, Rol, PrimerIngreso, Nombre, Apellido, Dni, Telefono, Email, Genero, FechaNacimiento)
    VALUES
        (2, 'jperez123', '4211', 'General', 1, 'Juan', 'Perez', '22222222', '2222222222', 'jperez@liga.com', 'Masculino', NULL);
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Usuarios WHERE IdUsuario = 4 OR Usuario = 'cgomez555' OR Dni = '33444555')
BEGIN
    INSERT INTO dbo.Usuarios
        (IdUsuario, Usuario, Contrasena, Rol, PrimerIngreso, Nombre, Apellido, Dni, Telefono, Email, Genero, FechaNacimiento)
    VALUES
        (4, 'cgomez555', 'messi123', 'General', 0, 'carlos', 'gomez', '33444555', '1159102922', 'carlos@test.com', 'Masculino', NULL);
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Usuarios WHERE IdUsuario = 5 OR Usuario = 'caguero539' OR Dni = '45570539')
BEGIN
    INSERT INTO dbo.Usuarios
        (IdUsuario, Usuario, Contrasena, Rol, PrimerIngreso, Nombre, Apellido, Dni, Telefono, Email, Genero, FechaNacimiento)
    VALUES
        (5, 'caguero539', '4211', 'General', 0, 'cynthia', 'aguero', '45570539', '1159102939', 'cynthiaaguero.dev@gmail.com', 'Femenino', NULL);
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Usuarios WHERE IdUsuario = 6 OR Usuario = 'ldelgado777' OR Dni = '45999777')
BEGIN
    INSERT INTO dbo.Usuarios
        (IdUsuario, Usuario, Contrasena, Rol, PrimerIngreso, Nombre, Apellido, Dni, Telefono, Email, Genero, FechaNacimiento)
    VALUES
        (6, 'ldelgado777', '5555', 'Administrador', 0, 'Luna', 'Delgado', '45999777', '1234576566', 'hola@gmail.com', 'Femenino', NULL);
END;

SET IDENTITY_INSERT dbo.Usuarios OFF;
GO

/* =====================================================
   4. STORED PROCEDURES
   CREATE OR ALTER crea cada procedimiento si no existe y
   actualiza su definición si ya existe. No genera duplicados.
   ===================================================== */

/* 4.1. Listar equipos para el panel de administración. */
CREATE OR ALTER PROCEDURE dbo.sp_Equipos_Listar
AS
BEGIN
    SET NOCOUNT ON;

    SELECT IdEquipo, NombreEquipo, Categoria, CantidadJugadores
    FROM dbo.Equipos
    ORDER BY NombreEquipo;
END;
GO

/* 4.2. Eliminar un equipo. La FK elimina sus jugadores asociados. */
CREATE OR ALTER PROCEDURE dbo.sp_Equipos_Eliminar
    @IdEquipo INT,
    @Eliminado BIT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Eliminado = 0;

    DELETE FROM dbo.Equipos
    WHERE IdEquipo = @IdEquipo;

    IF @@ROWCOUNT > 0
        SET @Eliminado = 1;
END;
GO

/* 4.3. Validar credenciales y devolver rol y estado de primer ingreso. */
CREATE OR ALTER PROCEDURE dbo.sp_Usuarios_ValidarLogin
    @Usuario VARCHAR(50),
    @Contrasena VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Rol, PrimerIngreso
    FROM dbo.Usuarios
    WHERE Usuario = @Usuario
      AND Contrasena COLLATE Latin1_General_100_CS_AS =
          @Contrasena COLLATE Latin1_General_100_CS_AS;
END;
GO

/* 4.4. Registrar usuario y generar un nombre de usuario único. */
CREATE OR ALTER PROCEDURE dbo.sp_Usuarios_Registrar
    @UsuarioBase VARCHAR(50),
    @Contrasena VARCHAR(100),
    @Rol VARCHAR(20),
    @Nombre VARCHAR(50),
    @Apellido VARCHAR(50),
    @Dni VARCHAR(8),
    @Telefono VARCHAR(10),
    @Email VARCHAR(100),
    @Genero VARCHAR(20),
    @FechaNacimiento DATE,
    @UsuarioGenerado VARCHAR(50) OUTPUT,
    @Resultado INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    SET @UsuarioGenerado = NULL;
    SET @Resultado = -1;

    IF EXISTS (SELECT 1 FROM dbo.Usuarios WHERE Dni = @Dni)
    BEGIN
        SET @Resultado = 1; -- DNI ya registrado
        RETURN;
    END;

    DECLARE @Sufijo INT = 2;
    DECLARE @TextoSufijo VARCHAR(12);

    SET @UsuarioGenerado = @UsuarioBase;

    WHILE EXISTS
    (
        SELECT 1
        FROM dbo.Usuarios
        WHERE Usuario = @UsuarioGenerado
    )
    BEGIN
        SET @TextoSufijo = '_' + CONVERT(VARCHAR(10), @Sufijo);
        SET @UsuarioGenerado =
            LEFT(@UsuarioBase, 50 - LEN(@TextoSufijo)) + @TextoSufijo;
        SET @Sufijo = @Sufijo + 1;
    END;

    INSERT INTO dbo.Usuarios
    (
        Usuario, Contrasena, Rol, PrimerIngreso,
        Nombre, Apellido, Dni, Telefono, Email, Genero, FechaNacimiento
    )
    VALUES
    (
        @UsuarioGenerado, @Contrasena, @Rol, 1,
        @Nombre, @Apellido, @Dni, @Telefono, @Email, @Genero, @FechaNacimiento
    );

    SET @Resultado = 0; -- Registro correcto
END;
GO

/* 4.5. Obtener los datos del perfil para completar el formulario. */
CREATE OR ALTER PROCEDURE dbo.sp_Usuarios_ObtenerPerfil
    @Usuario VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Nombre, Apellido, Dni, Telefono, Email,
           Genero, Rol, FechaNacimiento
    FROM dbo.Usuarios
    WHERE Usuario = @Usuario;
END;
GO

/* 4.6. Actualizar los datos editables del perfil. */
CREATE OR ALTER PROCEDURE dbo.sp_Usuarios_ActualizarPerfil
    @Nombre VARCHAR(50),
    @Apellido VARCHAR(50),
    @Telefono VARCHAR(10),
    @Email VARCHAR(100),
    @Genero VARCHAR(20),
    @Usuario VARCHAR(50),
    @FechaNacimiento DATE,
    @Actualizado BIT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Actualizado = 0;

    UPDATE dbo.Usuarios
    SET Nombre = @Nombre,
        Apellido = @Apellido,
        Telefono = @Telefono,
        Email = @Email,
        Genero = @Genero,
        FechaNacimiento = @FechaNacimiento
    WHERE Usuario = @Usuario;

    IF @@ROWCOUNT > 0
        SET @Actualizado = 1;
END;
GO

PRINT 'BD_Proyecto verificada. Las tablas y los datos existentes se conservaron.';
GO
