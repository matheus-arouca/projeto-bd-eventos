/*
	3.2	ETAPA - Script SQL Fundamentais

DDL - 01_DDL_estrutura.sql

Criação do banco de dados e de todas as tabelas com tipos de dados organizados
*/


CREATE DATABASE db_eventos;
USE db_eventos;

-- ORGANIZADOR
CREATE TABLE organizador (
    id_organizador INT AUTO_INCREMENT PRIMARY KEY,
    nome_razao_social VARCHAR(150) NOT NULL,
    tipo_pessoa ENUM('PF','PJ') NOT NULL,
    cpf_cnpj VARCHAR(18) NOT NULL,
    email VARCHAR(100) NOT NULL,
    telefone VARCHAR(20),

    CONSTRAINT uk_organizador_cpf_cnpj UNIQUE (cpf_cnpj)
);

-- LOCAL
CREATE TABLE local (
    id_local INT AUTO_INCREMENT PRIMARY KEY,
    id_organizador INT NOT NULL,
    nome_local VARCHAR(100) NOT NULL,
    capacidade_maxima INT NOT NULL,
    logradouro VARCHAR(150),
    numero VARCHAR(10),
    complemento VARCHAR(100),
    bairro VARCHAR(100),
    cidade VARCHAR(100),
    estado CHAR(2),
    cep VARCHAR(9),

    CONSTRAINT fk_local_organizador
        FOREIGN KEY (id_organizador)
        REFERENCES organizador(id_organizador),

    CONSTRAINT chk_capacidade
        CHECK (capacidade_maxima > 0)
);

-- STATUS
CREATE TABLE status (
    id_status INT AUTO_INCREMENT PRIMARY KEY,
    descricao VARCHAR(50) NOT NULL
);

-- EVENTO
CREATE TABLE evento (
    id_evento INT AUTO_INCREMENT PRIMARY KEY,
    id_organizador INT NOT NULL,
    id_local INT NOT NULL,
    id_status INT NOT NULL,

    titulo VARCHAR(150) NOT NULL,
    descricao TEXT,
    categoria VARCHAR(50),

    data_hora_inicio DATETIME NOT NULL,
    data_hora_termino DATETIME NOT NULL,

    CONSTRAINT fk_evento_organizador
        FOREIGN KEY (id_organizador)
        REFERENCES organizador(id_organizador),

    CONSTRAINT fk_evento_local
        FOREIGN KEY (id_local)
        REFERENCES local(id_local),

    CONSTRAINT fk_evento_status
        FOREIGN KEY (id_status)
        REFERENCES status(id_status),

    CONSTRAINT chk_datas_evento
        CHECK (data_hora_termino > data_hora_inicio)
);

-- PARTICIPANTE
CREATE TABLE participante (
    id_participante INT AUTO_INCREMENT PRIMARY KEY,
    nome_completo VARCHAR(150) NOT NULL,
    cpf CHAR(11) NOT NULL,
    email VARCHAR(100) NOT NULL,
    telefone VARCHAR(20),

    CONSTRAINT uk_participante_cpf UNIQUE (cpf),
    CONSTRAINT uk_participante_email UNIQUE (email)
);

-- PEDIDO
CREATE TABLE pedido (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_participante INT NOT NULL,
    id_status INT NOT NULL,

    data_hora_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    taxa_servico DECIMAL(10,2) DEFAULT 0,
    valor_total DECIMAL(10,2) DEFAULT 0,

    CONSTRAINT fk_pedido_participante
        FOREIGN KEY (id_participante)
        REFERENCES participante(id_participante),

    CONSTRAINT fk_pedido_status
        FOREIGN KEY (id_status)
        REFERENCES status(id_status),

    CONSTRAINT chk_taxa_servico
        CHECK (taxa_servico >= 0),

    CONSTRAINT chk_valor_total
        CHECK (valor_total >= 0)
);

-- LOTE
CREATE TABLE lote (
    id_lote INT AUTO_INCREMENT PRIMARY KEY,
    id_evento INT NOT NULL,

    nome_lote VARCHAR(100) NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,

    qtd_total INT NOT NULL,
    qtd_disponivel INT NOT NULL,

    data_inicio_venda DATETIME NOT NULL,
    data_fim_venda DATETIME NOT NULL,

    CONSTRAINT fk_lote_evento
        FOREIGN KEY (id_evento)
        REFERENCES evento(id_evento),

    CONSTRAINT chk_preco_lote
        CHECK (preco_unitario >= 0),

    CONSTRAINT chk_qtd_total
        CHECK (qtd_total > 0),

    CONSTRAINT chk_qtd_disponivel
        CHECK (qtd_disponivel >= 0),

    CONSTRAINT chk_datas_venda
        CHECK (data_fim_venda > data_inicio_venda)
);

-- LOG ALTERAÇÃO PREÇO
CREATE TABLE log_alteracao_preco (
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    id_lote INT NOT NULL,

    usuario_responsavel VARCHAR(100) NOT NULL,
    data_hora_alteracao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    valor_antigo DECIMAL(10,2) NOT NULL,
    valor_novo DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_log_lote
        FOREIGN KEY (id_lote)
        REFERENCES lote(id_lote)
);

-- ITEM PEDIDO
CREATE TABLE item_pedido (
    id_item_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_lote INT NOT NULL,

    quantidade INT NOT NULL,
    preco_unitario_venda DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_item_pedido
        FOREIGN KEY (id_pedido)
        REFERENCES pedido(id_pedido),

    CONSTRAINT fk_item_lote
        FOREIGN KEY (id_lote)
        REFERENCES lote(id_lote),

    CONSTRAINT chk_quantidade
        CHECK (quantidade > 0),

    CONSTRAINT chk_preco_venda
        CHECK (preco_unitario_venda >= 0)
);

-- PAGAMENTO
CREATE TABLE pagamento (
    id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL UNIQUE,

    metodo VARCHAR(50) NOT NULL,
    data_hora_confirmacao DATETIME,
    valor_liquidado DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_pagamento_pedido
        FOREIGN KEY (id_pedido)
        REFERENCES pedido(id_pedido),

    CONSTRAINT chk_valor_liquidado
        CHECK (valor_liquidado >= 0)
);
/*
