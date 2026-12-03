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
