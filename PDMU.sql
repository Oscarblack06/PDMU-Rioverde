create database Pentathlon_SubZona_Rioverde;
use Pentathlon_SubZona_Rioverde;

#drop database Pentathlon_SubZona_Rioverde;

-- 1. TABLAS INDEPENDIENTES (Catálogos)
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

-- 2. TABLA CENTRAL (Personal)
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

-- 3. TABLAS DEPENDIENTES (Referencian a Personal)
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

-- aqui es la creacion de usuarios con privilegios--

-- 1. Usuario Comandante (Control Total del Sistema)
CREATE USER 'comandante_pentathlon'@'localhost' IDENTIFIED BY 'Mando_2026_Total';
GRANT ALL PRIVILEGES ON mi_base_datos.* TO 'comandante_pentathlon'@'localhost' WITH GRANT OPTION;

-- 2. Usuario Encargado de Cuerpo (Gestión de Personal y Salud)
-- Se le otorgan permisos para ver y editar Personal, Documentos y Medica
CREATE USER 'encargado_cuerpo'@'localhost' IDENTIFIED BY 'Cuerpo_Pass_Pentathlon';

-- Privilegios sobre la tabla principal y catálogos
CREATE USER 'comandante_rioverde'@'localhost' IDENTIFIED BY 'MandoPentathlon2026';
GRANT ALL PRIVILEGES ON Pentathlon_SubZona_Rioverde.* TO 'comandante_rioverde'@'localhost';

-- Encargado de Cuerpo: Gestión operativa y médica
CREATE USER 'encargado_cuerpo'@'localhost' IDENTIFIED BY 'CuerpoPassRioverde';
GRANT SELECT, INSERT, UPDATE ON Pentathlon_SubZona_Rioverde.Personal TO 'encargado_cuerpo'@'localhost';
GRANT SELECT, INSERT, UPDATE ON Pentathlon_SubZona_Rioverde.Medica TO 'encargado_cuerpo'@'localhost';
GRANT SELECT, INSERT, UPDATE ON Pentathlon_SubZona_Rioverde.Documentos TO 'encargado_cuerpo'@'localhost';
GRANT SELECT ON Pentathlon_SubZona_Rioverde.Grado TO 'encargado_cuerpo'@'localhost';
GRANT SELECT ON Pentathlon_SubZona_Rioverde.Corporacion TO 'encargado_cuerpo'@'localhost';

FLUSH PRIVILEGES;


-- 5. PROGRAMACIÓN DE LÓGICA (Procedimientos y Triggers)

DROP PROCEDURE IF EXISTS sp_AltaRecluta;
DELIMITER //
CREATE PROCEDURE sp_AltaRecluta(
    IN p_nombre VARCHAR(50), 
    IN p_paterno VARCHAR(50), 
    IN p_materno VARCHAR(50),
    IN p_nss VARCHAR(20),
    IN p_matricula VARCHAR(50)
)
BEGIN
    INSERT INTO Personal (nombre, apellido_paterno, apellido_materno) 
    VALUES (p_nombre, p_paterno, p_materno);
    
    SET @ultimo_id = LAST_INSERT_ID();
    
    INSERT INTO Medica (idPersonal_FK, nss) VALUES (@ultimo_id, p_nss);
    INSERT INTO Matricula (idPersonal_FK, codigo_matricula) VALUES (@ultimo_id, p_matricula);
END //
DELIMITER ;


-- CORRECCIÓN DE TRIGGER (Cambio de Grado)

DROP TRIGGER IF EXISTS tr_LogCambioGrado;
DELIMITER //
CREATE TRIGGER tr_LogCambioGrado
AFTER UPDATE ON Personal
FOR EACH ROW
BEGIN
    IF OLD.idClases_FK <> NEW.idClases_FK THEN
        -- Aquí iría la lógica de auditoría
        SET @cambio = 1; 
    END IF;
END //
DELIMITER ;