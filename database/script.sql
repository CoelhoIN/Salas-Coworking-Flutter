-- Sistema de Agendamento de Salas Coworking
-- Banco de dados SQLite

PRAGMA foreign_keys = ON;


-- =========================
-- TABELA SALA
-- =========================

CREATE TABLE sala (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nome TEXT NOT NULL COLLATE NOCASE UNIQUE
);


-- =========================
-- TABELA AGENDAMENTO
-- =========================

CREATE TABLE agendamento (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    sala_id INTEGER NOT NULL,
    data_hora_inicio TEXT NOT NULL,
    data_hora_fim TEXT NOT NULL,

    FOREIGN KEY (sala_id)
        REFERENCES sala(id)
        ON DELETE RESTRICT,

    CHECK (data_hora_fim > data_hora_inicio)
);


-- =========================
-- TABELA LOG_OPERACAO
-- =========================

CREATE TABLE log_operacao (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    tabela TEXT NOT NULL,
    operacao TEXT NOT NULL,
    data_hora TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);


-- =========================
-- VALIDAR SOBREPOSICAO DE AGENDAMENTOS
-- =========================

CREATE TRIGGER validar_sobreposicao_insert
BEFORE INSERT ON agendamento
BEGIN

    SELECT RAISE(ABORT, 'Já existe um agendamento para essa sala neste período.')
    WHERE EXISTS (
        SELECT 1
        FROM agendamento
        WHERE sala_id = NEW.sala_id
        AND NEW.data_hora_inicio < data_hora_fim
        AND NEW.data_hora_fim > data_hora_inicio
    );

END;


CREATE TRIGGER validar_sobreposicao_update
BEFORE UPDATE ON agendamento
BEGIN

    SELECT RAISE(ABORT, 'Já existe um agendamento para essa sala neste período.')
    WHERE EXISTS (
        SELECT 1
        FROM agendamento
        WHERE sala_id = NEW.sala_id
        AND NEW.data_hora_inicio < data_hora_fim
        AND NEW.data_hora_fim > data_hora_inicio
        AND id <> NEW.id
    );

END;


-- =========================
-- BLOQUEAR EXCLUSAO DE SALA COM AGENDAMENTO FUTURO
-- =========================

CREATE TRIGGER bloquear_exclusao_sala
BEFORE DELETE ON sala
BEGIN

    SELECT RAISE(ABORT, 'Não é possível excluir sala com agendamentos futuros.')
    WHERE EXISTS (
        SELECT 1
        FROM agendamento
        WHERE sala_id = OLD.id
         AND datetime(replace(data_hora_fim,'T',' ')) > datetime('now','localtime')
    );

END;


-- =========================
-- LOG DA TABELA SALA
-- =========================

CREATE TRIGGER log_insert_sala
AFTER INSERT ON sala
BEGIN
    INSERT INTO log_operacao (tabela, operacao)
    VALUES ('sala', 'INSERT');
END;


CREATE TRIGGER log_update_sala
AFTER UPDATE ON sala
BEGIN
    INSERT INTO log_operacao (tabela, operacao)
    VALUES ('sala', 'UPDATE');
END;


CREATE TRIGGER log_delete_sala
AFTER DELETE ON sala
BEGIN
    INSERT INTO log_operacao (tabela, operacao)
    VALUES ('sala', 'DELETE');
END;


-- =========================
-- LOG DA TABELA AGENDAMENTO
-- =========================

CREATE TRIGGER log_insert_agendamento
AFTER INSERT ON agendamento
BEGIN
    INSERT INTO log_operacao (tabela, operacao)
    VALUES ('agendamento', 'INSERT');
END;


CREATE TRIGGER log_update_agendamento
AFTER UPDATE ON agendamento
BEGIN
    INSERT INTO log_operacao (tabela, operacao)
    VALUES ('agendamento', 'UPDATE');
END;


CREATE TRIGGER log_delete_agendamento
AFTER DELETE ON agendamento
BEGIN
    INSERT INTO log_operacao (tabela, operacao)
    VALUES ('agendamento', 'DELETE');
END;
