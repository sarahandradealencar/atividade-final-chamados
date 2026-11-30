CREATE DATABASE IF NOT EXISTS chamados CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE chamados;
CREATE TABLE users (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 nome VARCHAR(120) NOT NULL,
 email VARCHAR(254) NOT NULL UNIQUE,
 password_hash VARCHAR(255) NOT NULL,
 perfil ENUM('funcionario','administrador') NOT NULL DEFAULT 'funcionario',
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;
CREATE TABLE tickets (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 user_id BIGINT UNSIGNED NOT NULL,
 titulo VARCHAR(160) NOT NULL,
 descricao TEXT NOT NULL,
 categoria ENUM('hardware','software','rede','outros') NOT NULL,
 prioridade ENUM('baixa','media','alta') NOT NULL DEFAULT 'media',
 status ENUM('pendente','em_atendimento','resolvido') NOT NULL DEFAULT 'pendente',
 resposta TEXT NULL,
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 CONSTRAINT fk_tickets_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
 INDEX idx_tickets_status_created (status, created_at), INDEX idx_tickets_user_created (user_id, created_at)
) ENGINE=InnoDB;
