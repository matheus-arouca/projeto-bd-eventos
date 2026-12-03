# Plataforma de Gestão de Eventos e Ingressos

## Integrantes do Grupo

- Matheus Arouca Cidale Pereira (RGM: 11262101166)
- Alison José dos Anjos (RGM: 11261105005)
- Lucas Eduardo Ramos (RGM: 11261104446)
- Felipe Natã Mendes Moreira (RGM: 11261103561)

## Ambiente Utilizado

- SGBD: MySQL 8.0.36
- Ferramenta: MySQL Workbench

## Ordem de Execução dos Scripts

Execute os scripts da pasta `02_scripts` na ordem abaixo:

1. `01_ddl_estrutura.sql` — cria o banco `db_eventos`, as tabelas e os índices.
2. `02_dml_carga.sql` — insere os dados iniciais.
3. `03_objetos_prog.sql` — cria as views, functions, procedures e triggers.
4. `04_dql_consultas.sql` — executa as consultas analíticas.

## Justificativa dos Índices Criados

- `idx_evento_data_status` — índice nas colunas `data_hora_inicio` e `id_status` da tabela `evento`. Ajuda nas buscas por eventos em um período, com filtro de status.
- `idx_pedido_participante` — índice nas colunas `id_participante` e `data_hora_pedido` da tabela `pedido`. Ajuda a consultar o histórico de pedidos de um participante em ordem de data.
