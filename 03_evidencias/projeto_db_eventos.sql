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
DML - 02_dml_carga.sql


INSERT dos valores para cada tabela
cada tabela com 10 registros 

*/





INSERT INTO organizador
(nome_razao_social, tipo_pessoa, cpf_cnpj, email, telefone)
VALUES
('Eventos Alpha','PJ','11111111000101','alpha@email.com','11911111111'),
('Eventos Beta','PJ','22222222000102','beta@email.com','11922222222'),
('Eventos Gamma','PJ','33333333000103','gamma@email.com','11933333333'),
('Eventos Delta','PJ','44444444000104','delta@email.com','11944444444'),
('Eventos Sigma','PJ','55555555000105','sigma@email.com','11955555555'),
('Joao Silva','PF','11111111111','joao@email.com','11966666666'),
('Maria Souza','PF','22222222222','maria@email.com','11977777777'),
('Carlos Lima','PF','33333333333','carlos@email.com','11988888888'),
('Ana Costa','PF','44444444444','ana@email.com','11999999999'),
('Pedro Santos','PF','55555555555','pedro@email.com','11912345678');


INSERT INTO local
(id_organizador, nome_local, capacidade_maxima, logradouro, numero, bairro, cidade, estado, cep)
VALUES
(1,'Espaco Alpha',500,'Rua A','100','Centro','Sao Paulo','SP','01000-000'),
(2,'Arena Beta',1000,'Rua B','200','Centro','Sao Paulo','SP','02000-000'),
(3,'Centro Gamma',800,'Rua C','300','Centro','Campinas','SP','03000-000'),
(4,'Sala Delta',300,'Rua D','400','Jardins','Sao Paulo','SP','04000-000'),
(5,'Teatro Sigma',600,'Rua E','500','Centro','Santos','SP','05000-000'),
(6,'Auditorio 1',250,'Rua F','600','Vila Nova','Mogi','SP','06000-000'),
(7,'Auditorio 2',250,'Rua G','700','Vila Nova','Mogi','SP','07000-000'),
(8,'Casa Eventos',350,'Rua H','800','Centro','Suzano','SP','08000-000'),
(9,'Espaco Premium',1200,'Rua I','900','Centro','Guarulhos','SP','09000-000'),
(10,'Centro Convenções',2000,'Rua J','1000','Centro','Sorocaba','SP','10000-000');

INSERT INTO status (descricao)
VALUES
('Criado'),
('Publicado'),
('Cancelado'),
('Encerrado'),
('Pendente'),
('Aguardando Pagamento'),
('Pago'),
('Processando'),
('Confirmado'),
('Finalizado');

INSERT INTO participante
(nome_completo, cpf, email, telefone)
VALUES
('Lucas Martins','11111111101','lucas@email.com','11911110001'),
('Julia Costa','11111111102','julia@email.com','11911110002'),
('Bruno Lima','11111111103','bruno@email.com','11911110003'),
('Fernanda Alves','11111111104','fernanda@email.com','11911110004'),
('Ricardo Souza','11111111105','ricardo@email.com','11911110005'),
('Amanda Silva','11111111106','amanda@email.com','11911110006'),
('Thiago Santos','11111111107','thiago@email.com','11911110007'),
('Patricia Gomes','11111111108','patricia@email.com','11911110008'),
('Gabriel Rocha','11111111109','gabriel@email.com','11911110009'),
('Camila Ferreira','11111111110','camila@email.com','11911110010');

INSERT INTO evento
(id_organizador, id_local, id_status, titulo, descricao, categoria,
 data_hora_inicio, data_hora_termino)
VALUES
(1,1,2,'Tech Summit','Tecnologia','Tecnologia','2025-06-01 09:00:00','2025-06-01 18:00:00'),
(2,2,2,'Music Fest','Musica','Show','2025-06-05 18:00:00','2025-06-05 23:00:00'),
(3,3,2,'Feira Negocios','Empresas','Negocios','2025-06-10 08:00:00','2025-06-10 17:00:00'),
(4,4,2,'Workshop IA','Inteligencia Artificial','Tecnologia','2025-06-12 09:00:00','2025-06-12 12:00:00'),
(5,5,2,'Congresso Medico','Saude','Saude','2025-06-15 08:00:00','2025-06-15 18:00:00'),
(6,6,2,'Palestra Carreira','Empregabilidade','Educacao','2025-06-18 19:00:00','2025-06-18 22:00:00'),
(7,7,2,'Startup Day','Inovacao','Negocios','2025-06-20 08:00:00','2025-06-20 17:00:00'),
(8,8,2,'Hackathon','Programacao','Tecnologia','2025-06-22 08:00:00','2025-06-23 20:00:00'),
(9,9,2,'Feira Gamer','Games','Entretenimento','2025-06-25 10:00:00','2025-06-25 22:00:00'),
(10,10,2,'Expo Business','Corporativo','Negocios','2025-06-30 08:00:00','2025-06-30 18:00:00');

INSERT INTO pedido
(id_participante, id_status, taxa_servico, valor_total)
VALUES
(1,7,10,110),
(2,7,10,110),
(3,7,10,110),
(4,7,10,110),
(5,7,10,110),
(6,7,10,110),
(7,7,10,110),
(8,7,10,110),
(9,7,10,110),
(10,7,10,110);

INSERT INTO lote
(id_evento, nome_lote, preco_unitario, qtd_total, qtd_disponivel,
 data_inicio_venda, data_fim_venda)
VALUES
(1,'lote pista',100,100,90,'2025-05-01','2025-05-31'),
(2,'lote pista',100,100,85,'2025-05-01','2025-06-04'),
(3,'lote pista',100,100,80,'2025-05-01','2025-06-09'),
(4,'lote vip',150,100,95,'2025-05-01','2025-06-11'),
(5,'lote vip',150,100,70,'2025-05-01','2025-06-14'),
(6,'lote vip',150,100,60,'2025-05-01','2025-06-17'),
(7,'meia entrada',50,100,75,'2025-05-01','2025-06-19'),
(8,'meia entrada',50,100,55,'2025-05-01','2025-06-21'),
(9,'meia entrada',50,100,50,'2025-05-01','2025-06-24'),
(10,'meia entrada',50,100,40,'2025-05-01','2025-06-29');


INSERT INTO item_pedido
(id_pedido, id_lote, quantidade, preco_unitario_venda)
VALUES
(1,1,1,100),
(2,2,1,120),
(3,3,1,80),
(4,4,1,60),
(5,5,1,150),
(6,6,1,50),
(7,7,1,90),
(8,8,1,130),
(9,9,1,110),
(10,10,1,200);

INSERT INTO pagamento
(id_pedido, metodo, data_hora_confirmacao, valor_liquidado)
VALUES
(1,'PIX',NOW(),110),
(2,'PIX',NOW(),110),
(3,'CARTAO',NOW(),110),
(4,'CARTAO',NOW(),110),
(5,'BOLETO',NOW(),110),
(6,'PIX',NOW(),110),
(7,'PIX',NOW(),110),
(8,'CARTAO',NOW(),110),
(9,'BOLETO',NOW(),110),
(10,'PIX',NOW(),110);


INSERT INTO log_alteracao_preco
(id_lote, usuario_responsavel, valor_antigo, valor_novo)
VALUES
(1,'admin',80,100),
(2,'admin',100,120),
(3,'admin',70,80),
(4,'admin',50,60),
(5,'admin',120,150),
(6,'admin',40,50),
(7,'admin',70,90),
(8,'admin',100,130),
(9,'admin',90,110),
(10,'admin',180,200);
-- =========================================
-- VIEWS
-- =========================================

-- VIEW 1: RESUMO FINANCEIRO DOS EVENTOS

CREATE OR REPLACE VIEW vw_resumo_financeiro_eventos AS
SELECT
    e.id_evento,
    e.titulo AS evento,
    o.nome_razao_social AS organizador,

    COALESCE(SUM(ip.quantidade), 0) AS total_ingressos_vendidos,

    COALESCE(SUM(
        ip.quantidade * ip.preco_unitario_venda
    ), 0) AS receita_bruta,

    COALESCE(SUM(
        ip.quantidade * ip.preco_unitario_venda
    ), 0) -
    COALESCE(SUM(
        p.taxa_servico
    ), 0) AS receita_liquida

FROM evento e

INNER JOIN organizador o
    ON e.id_organizador = o.id_organizador

LEFT JOIN lote l
    ON e.id_evento = l.id_evento

LEFT JOIN item_pedido ip
    ON l.id_lote = ip.id_lote

LEFT JOIN pedido p
    ON ip.id_pedido = p.id_pedido

GROUP BY
    e.id_evento,
    e.titulo,
    o.nome_razao_social;


-- VIEW 2: DETALHES DOS INGRESSOS DOS PARTICIPANTES

CREATE OR REPLACE VIEW vw_detalhe_ingressos_participante AS
SELECT
    pa.id_participante,
    pa.nome_completo AS participante,
    pa.cpf,
    pa.email,

    e.titulo AS evento,

    l.nome_lote AS lote,
    ip.quantidade,
    ip.preco_unitario_venda,

    pe.id_pedido,
    s.descricao AS status_pedido

FROM participante pa

INNER JOIN pedido pe
    ON pa.id_participante = pe.id_participante

INNER JOIN item_pedido ip
    ON pe.id_pedido = ip.id_pedido

INNER JOIN lote l
    ON ip.id_lote = l.id_lote

INNER JOIN evento e
    ON l.id_evento = e.id_evento

INNER JOIN status s
    ON pe.id_status = s.id_status;


-- =========================================
-- FUNCTIONS
-- =========================================

DELIMITER $$

-- FUNCTION 1: CALCULAR TAXA DE SERVICO

CREATE FUNCTION fn_calcular_taxa_servico(
    valor_base DECIMAL(10,2)
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN

    DECLARE taxa DECIMAL(10,2);

    IF valor_base <= 200 THEN
        SET taxa = valor_base * 0.10;
    ELSE
        SET taxa = valor_base * 0.08;
    END IF;

    RETURN taxa;

END$$


-- FUNCTION 2: CALCULAR LOTACAO DO EVENTO

CREATE FUNCTION fn_lotacao_percentual_evento(
    id_evento INT
)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN

    DECLARE total_vendidos INT DEFAULT 0;
    DECLARE capacidade INT DEFAULT 0;
    DECLARE percentual DECIMAL(10,2);

    SELECT capacidade_maxima
    INTO capacidade
    FROM local
    INNER JOIN evento
        ON local.id_local = evento.id_local
    WHERE evento.id_evento = id_evento;

    SELECT COALESCE(SUM(item_pedido.quantidade), 0)
    INTO total_vendidos
    FROM item_pedido
    INNER JOIN lote
        ON item_pedido.id_lote = lote.id_lote
    INNER JOIN evento
        ON lote.id_evento = evento.id_evento
    WHERE evento.id_evento = id_evento;

    IF capacidade IS NULL OR capacidade = 0 THEN
        SET percentual = 0;
    ELSE
        SET percentual =
            (total_vendidos / capacidade) * 100;
    END IF;

    RETURN percentual;

END$$

DELIMITER ;


-- =========================================
-- TESTES DAS VIEWS E FUNCTIONS
-- =========================================

-- Testar View 1
SELECT * FROM vw_resumo_financeiro_eventos;

-- Testar View 2
SELECT * FROM vw_detalhe_ingressos_participante;

-- Testar Function 1
SELECT fn_calcular_taxa_servico(150.00) AS taxa;

SELECT fn_calcular_taxa_servico(300.00) AS taxa;

-- Testar Function 2
SELECT fn_lotacao_percentual_evento(1) AS percentual_ocupacao;
USE sistema_eventos;

DELIMITER $$

-- Dá baixa no estoque automaticamente quando um item é inserido.
CREATE TRIGGER trg_atualizar_estoque_apos_venda
AFTER INSERT ON item_pedido
FOR EACH ROW
BEGIN
    UPDATE lote
    SET qtd_disponivel = qtd_disponivel - NEW.quantidade
    WHERE id_lote = NEW.id_lote AND qtd_disponivel >= NEW.quantidade;

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Estoque insuficiente.';
    END IF;
END$$

-- OLD tem o preço anterior, NEW tem o novo e a tabela já preenche a data do log.
CREATE TRIGGER trg_auditoria_preco_lote
AFTER UPDATE ON lote
FOR EACH ROW
BEGIN
    IF OLD.preco_unitario <> NEW.preco_unitario THEN
        INSERT INTO log_alteracao_preco
            (id_lote, usuario_responsavel, valor_antigo, valor_novo)
        VALUES
            (NEW.id_lote, LEFT(USER(), 100), OLD.preco_unitario, NEW.preco_unitario);
    END IF;
END$$

CREATE PROCEDURE sp_registrar_item_pedido(
    IN p_id_pedido INT, IN p_id_lote INT, IN p_quantidade INT
)
BEGIN
    DECLARE v_status VARCHAR(50);
    DECLARE v_preco DECIMAL(10,2);
    DECLARE v_estoque INT;
    DECLARE v_subtotal DECIMAL(30,2);
    DECLARE v_taxa DECIMAL(10,2);

    -- Se der erro, desfaz a inclusão do item e a baixa no estoque.
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- FOR UPDATE mantém o pedido e o lote bloqueados até o fim da compra.
    SELECT (SELECT descricao FROM status WHERE id_status = p.id_status)
    INTO v_status
    FROM pedido AS p
    WHERE p.id_pedido = p_id_pedido
    FOR UPDATE;

    IF v_status IS NULL OR v_status NOT IN ('Pendente', 'Aguardando Pagamento') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pedido inexistente ou fora do status de compra.';
    END IF;

    SELECT preco_unitario, qtd_disponivel INTO v_preco, v_estoque
    FROM lote
    WHERE id_lote = p_id_lote
      AND NOW() BETWEEN data_inicio_venda AND data_fim_venda
    FOR UPDATE;

    IF v_preco IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lote inexistente ou fora do prazo de venda.';
    END IF;

    IF p_quantidade IS NULL OR p_quantidade <= 0 OR p_quantidade > v_estoque THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantidade inválida ou estoque insuficiente.';
    END IF;

    INSERT INTO item_pedido (id_pedido, id_lote, quantidade, preco_unitario_venda)
    VALUES (p_id_pedido, p_id_lote, p_quantidade, v_preco);

    -- Soma pelo preço salvo em cada item e usa a function de taxa do grupo.
    SELECT SUM(quantidade * preco_unitario_venda) INTO v_subtotal
    FROM item_pedido WHERE id_pedido = p_id_pedido;

    SET v_taxa = fn_calcular_taxa_servico(v_subtotal);

    UPDATE pedido SET taxa_servico = v_taxa, valor_total = v_subtotal + v_taxa
    WHERE id_pedido = p_id_pedido;

    COMMIT;
END$$

CREATE PROCEDURE sp_cancelar_pedido(IN p_id_pedido INT)
BEGIN
    DECLARE v_status VARCHAR(50);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT (SELECT descricao FROM status WHERE id_status = p.id_status)
    INTO v_status
    FROM pedido AS p
    WHERE p.id_pedido = p_id_pedido
    FOR UPDATE;

    -- Bloqueia um segundo cancelamento para evitar devolver ingressos em dobro.
    IF v_status IS NULL OR v_status IN ('Cancelado', 'Estornado') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pedido inexistente, cancelado ou estornado.';
    END IF;

    -- Soma por lote porque um pedido pode ter várias linhas do mesmo lote.
    UPDATE lote AS l
    JOIN (
        SELECT id_lote, SUM(quantidade) AS quantidade
        FROM item_pedido WHERE id_pedido = p_id_pedido
        GROUP BY id_lote
    ) AS itens ON itens.id_lote = l.id_lote
    SET l.qtd_disponivel = l.qtd_disponivel + itens.quantidade;

    UPDATE pedido
    SET id_status = (SELECT id_status FROM status WHERE descricao = 'Cancelado')
    WHERE id_pedido = p_id_pedido;

    COMMIT;
END$$

DELIMITER ;

/*
	04_dql_consultas.sql
    
Elaborar 5 consultas analiticas comentadas (informando o objetivo de cada comsulta)
que utilizem obrigatoriamente:

	-INNER JOIN 
	-LEFT JOIN
	-Função de agregação (COUNT, SUM, AVG)
    - ORDER BY 

*/


-- Liste o título do evento, o nome do organizador e a data de início do evento.
-- Ordene os resultados pela data de início em ordem crescente.

USE sistema_eventos;

SELECT 
	e.titulo,
    o.nome_razao_social,
    e.data_hora_inicio
FROM evento as e
INNER JOIN organizador as o
ON e.id_evento = o.id_organizador
ORDER BY 3 ASC;

-- Mostre o nome completo do participante, o número do pedido e o valor total do pedido.
--  Ordene pelo valor total do maior para o menor.

SELECT
	part.nome_completo,
    pedi.id_pedido,
    pedi.valor_total
FROM participante as part
INNER JOIN pedido as pedi
ON part.id_participante = pedi.id_pedido

ORDER BY 3 DESC;



-- Mostre cada pedido e quanto ele arrecadou 


SELECT
    e.titulo,
    COALESCE(SUM(l.preco_unitario * l.qtd_total), 0) AS valor_arrecadado
FROM evento e
LEFT JOIN lote l
    ON e.id_evento = l.id_evento
GROUP BY
    e.id_evento,
    e.titulo
ORDER BY
    valor_arrecadado DESC;



/*
Para cada evento, mostre:

Título do evento
Nome do organizador
Quantidade de lotes cadastrados
Média do preço dos lotes

Ordene pela média de preço dos lotes (maior para menor).

*/

SELECT 
	even.titulo,
    orga.nome_razao_social,
    AVG(lot.preco_unitario) as media_valor
FROM evento as even
INNER JOIN organizador as orga
INNER JOIN lote as lot

GROUP BY orga.nome_razao_social, even.titulo;


-- Liste todos os participantes, valor total gasto e metodo de pagamento

SELECT 
	part.nome_completo,
    paga.valor_liquidado,
    paga.metodo
    
FROM participante as part
LEFT JOIN pagamento as paga
ON part.id_participante = paga.id_pagamento;





