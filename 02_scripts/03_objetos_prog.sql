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
