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





