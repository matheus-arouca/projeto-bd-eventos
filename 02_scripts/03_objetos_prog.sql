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
