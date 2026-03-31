CREATE DATABASE Pentathlon_SubZona_Rioverde;
USE Pentathlon_SubZona_Rioverde;

-- ==========================================================
-- 1. TABLAS DE CATÁLOGOS (Independientes)
-- ==========================================================

CREATE TABLE Grado (
    idClases INT PRIMARY KEY AUTO_INCREMENT,
    grado VARCHAR(100) NOT NULL,
    descripcion TEXT
);

CREATE TABLE Corporacion (
    idCuerpo INT PRIMARY KEY AUTO_INCREMENT,
    cuerpo VARCHAR(100) NOT NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================================
-- 2. TABLA CENTRAL (Personal)
-- ==========================================================

CREATE TABLE Personal (
    idPersonal INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(50) NOT NULL,
    apellido_paterno VARCHAR(50) NOT NULL,
    apellido_materno VARCHAR(50),
    fecha_nacimiento DATE,
    reclutamiento DATE,
    domicilio TEXT,
    telefono_celular VARCHAR(15),
    idClases_FK INT,
    idCuerpo_FK INT,
    CONSTRAINT fk_grado_personal FOREIGN KEY (idClases_FK) REFERENCES Grado(idClases),
    CONSTRAINT fk_corp_personal FOREIGN KEY (idCuerpo_FK) REFERENCES Corporacion(idCuerpo)
);

-- ==========================================================
-- 3. SISTEMA DE LOGIN Y ROLES (Lo que faltaba)
-- ==========================================================

CREATE TABLE Usuarios (
    idUsuario INT PRIMARY KEY AUTO_INCREMENT,
    idPersonal_FK INT NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL, -- Para guardar contraseñas cifradas
    rol ENUM('Comandante', 'Oficial', 'Instruccion', 'Consulta') DEFAULT 'Consulta',
    estado ENUM('Activo', 'Inactivo') DEFAULT 'Activo',
    ultimo_acceso DATETIME,
    CONSTRAINT fk_usuario_personal FOREIGN KEY (idPersonal_FK) REFERENCES Personal(idPersonal) ON DELETE CASCADE
);

-- ==========================================================
-- 4. TABLAS DE EXPEDIENTE (Dependientes de Personal)
-- ==========================================================

CREATE TABLE Medica (
    idMedica INT PRIMARY KEY AUTO_INCREMENT,
    idPersonal_FK INT NOT NULL,
    nss VARCHAR(20),
    hospital_afiliado VARCHAR(150),
    tipo_sangre VARCHAR(5),
    enfermedades_cronicas TEXT,
    alergias TEXT,
    medicacion_permanente TEXT,
    cirugias_recientes TEXT,
    contacto_emergencia_nombre VARCHAR(150),
    parentesco VARCHAR(50),
    tel_emergencia VARCHAR(20),
    CONSTRAINT fk_personal_medica FOREIGN KEY (idPersonal_FK) REFERENCES Personal(idPersonal)
);

CREATE TABLE Matricula (
    idMatricula INT PRIMARY KEY AUTO_INCREMENT,
    idPersonal_FK INT NOT NULL,
    codigo_matricula VARCHAR(50) NOT NULL UNIQUE,
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_personal_matricula FOREIGN KEY (idPersonal_FK) REFERENCES Personal(idPersonal)
);

CREATE TABLE Documentos (
    idDocumento INT PRIMARY KEY AUTO_INCREMENT,
    idPersonal_FK INT NOT NULL,
    acta_nacimiento_path VARCHAR(255),
    curp_path VARCHAR(255),
    ine_path VARCHAR(255),
    observaciones TEXT,
    ultima_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_personal_documentos FOREIGN KEY (idPersonal_FK) REFERENCES Personal(idPersonal)
);

-- ==========================================================
-- 5. AUDITORÍA (Para rastrear cambios)
-- ==========================================================

CREATE TABLE Bitacora_Cambios (
    idBitacora INT PRIMARY KEY AUTO_INCREMENT,
    idPersonal_FK INT,
    campo_modificado VARCHAR(50),
    valor_anterior VARCHAR(100),
    valor_nuevo VARCHAR(100),
    fecha_cambio TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //

-- Procedimiento mejorado para incluir creación de usuario básico
CREATE PROCEDURE sp_AltaCompletaRecluta(
    IN p_nombre VARCHAR(50), 
    IN p_paterno VARCHAR(50), 
    IN p_materno VARCHAR(50),
    IN p_nss VARCHAR(20),
    IN p_matricula VARCHAR(50),
    IN p_user VARCHAR(50),
    IN p_pass VARCHAR(255)
)
BEGIN
    INSERT INTO Personal (nombre, apellido_paterno, apellido_materno) 
    VALUES (p_nombre, p_paterno, p_materno);
    
    SET @ultimo_id = LAST_INSERT_ID();
    
    INSERT INTO Medica (idPersonal_FK, nss) VALUES (@ultimo_id, p_nss);
    INSERT INTO Matricula (idPersonal_FK, codigo_matricula) VALUES (@ultimo_id, p_matricula);
    -- Crea su usuario de acceso automáticamente
    INSERT INTO Usuarios (idPersonal_FK, username, password_hash) VALUES (@ultimo_id, p_user, p_pass);
END //

-- Trigger de Auditoría Real
CREATE TRIGGER tr_LogCambioGrado
AFTER UPDATE ON Personal
FOR EACH ROW
BEGIN
    IF OLD.idClases_FK <> NEW.idClases_FK THEN
        INSERT INTO Bitacora_Cambios (idPersonal_FK, campo_modificado, valor_anterior, valor_nuevo)
        VALUES (NEW.idPersonal, 'Grado (idClases)', OLD.idClases_FK, NEW.idClases_FK);
    END IF;
END //

DELIMITER ;