-- Grupo Z
-- Elementos: Miguel Duarte a22506369 | Tiago Costa a22504146
-- Trabalho prático BD26 - Sistema de Gestão Documental (SGD)
-- Etapa 1 e 2

USE ULHT_DB26
GO

-- E1.5 / E1.6 - DDL E constraints --
-- Recetor dos documentos --
CREATE TABLE canal_rececao (
    id INT IDENTITY(1,1) PRIMARY KEY,
    nome VARCHAR(50) NOT NULL UNIQUE,
    suporte VARCHAR(12) NOT NULL CHECK (suporte IN ('Físico', 'Eletrónico'))
);
GO

-- Tipo de documento --
CREATE TABLE tipo_documento (
    id INT IDENTITY(1,1) PRIMARY KEY,
    nome VARCHAR(60) NOT NULL UNIQUE
);
GO

-- Processos --
CREATE TABLE processo (
    id INT IDENTITY(1,1) PRIMARY KEY,
    nome VARCHAR(80) NOT NULL,
    descricao VARCHAR(255) NOT NULL,
    id_tipo INT NOT NULL,
    CONSTRAINT fk_processo_tipo FOREIGN KEY (id_tipo) REFERENCES tipo_documento (id)
);
GO

-- Unidade Orgânica --
CREATE TABLE unidade_organica (
    id INT IDENTITY(1,1) PRIMARY KEY,
    nome VARCHAR(80) NOT NULL UNIQUE,
    id_uo_superior INT NULL,
    CONSTRAINT fk_unidade_organica FOREIGN KEY (id_uo_superior) REFERENCES unidade_organica (id)
);
GO

-- Utilizador --
CREATE TABLE utilizador (
    id INT IDENTITY(1,1) PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    telemovel VARCHAR(15) NOT NULL,
    cargo VARCHAR(60) NOT NULL,
    id_uo INT NOT NULL,
    id_superior INT NULL,
    CONSTRAINT fk_utilizador_uo FOREIGN KEY (id_uo) REFERENCES unidade_organica (id),
    CONSTRAINT fk_utilizador_superior FOREIGN KEY (id_superior) REFERENCES utilizador (id)
);
GO

-- Estado do documento --
CREATE TABLE estado (
    id INT IDENTITY(1,1) PRIMARY KEY,
    nome VARCHAR(40) NOT NULL UNIQUE
);
GO

-- Ação dos intervenientes --
CREATE TABLE acao (
    id INT IDENTITY(1,1) PRIMARY KEY,
    nome VARCHAR(60) NOT NULL UNIQUE
);
GO

-- Documento --
CREATE TABLE documento (
    id INT IDENTITY(1,1) PRIMARY KEY,
    descricao VARCHAR(255) NOT NULL,
    data_criacao DATE NOT NULL
        CONSTRAINT df_data_criacao DEFAULT '2020-01-01'
        CONSTRAINT ck_data_criacao CHECK (data_criacao = '2020-01-01'),
    data_insercao DATETIME NOT NULL
        CONSTRAINT df_data_insercao DEFAULT GETDATE(),
    id_canal INT NOT NULL,
    id_tipo INT NOT NULL,
    id_processo INT NOT NULL,
    id_uo INT NOT NULL,
    id_estado INT NOT NULL,
    CONSTRAINT fk_documento_canal FOREIGN KEY (id_canal) REFERENCES canal_rececao (id),
    CONSTRAINT fk_documento_tipo FOREIGN KEY (id_tipo) REFERENCES tipo_documento (id),
    CONSTRAINT fk_documento_processo FOREIGN KEY (id_processo) REFERENCES processo (id),
    CONSTRAINT fk_documento_uo FOREIGN KEY (id_uo) REFERENCES unidade_organica (id),
    CONSTRAINT fk_documento_estado FOREIGN KEY (id_estado) REFERENCES estado (id)
);
GO


-- Fatura --
CREATE TABLE fatura (
    numero_doc INT PRIMARY KEY,
    nipc_vendedor CHAR(9) NOT NULL CHECK (LEN(nipc_vendedor) = 9 AND nipc_vendedor NOT LIKE '%[^0-9]%'),
    nif_comprador CHAR(9) NOT NULL CHECK (LEN(nif_comprador) = 9 AND nif_comprador NOT LIKE '%[^0-9]%'),
    data_fatura DATE NOT NULL,
    valor_total DECIMAL(12,2) NOT NULL CHECK (valor_total > 0),
    CONSTRAINT fk_fatura_nr_doc FOREIGN KEY (numero_doc) REFERENCES documento (id)
);
GO

-- Certidao --
CREATE TABLE certidao (
    numero_doc INT PRIMARY KEY,
    nome_certidao VARCHAR(100) NOT NULL,
    data_expiracao DATE NOT NULL,
    CONSTRAINT fk_certidao_nr_doc FOREIGN KEY (numero_doc) REFERENCES documento (id)
);
GO

-- Arquivo físico --
CREATE TABLE arq_fisico (
    id INT IDENTITY(1,1) PRIMARY KEY,
    referencia_catalogo VARCHAR(30) NOT NULL UNIQUE,
    localizacao VARCHAR(100) NOT NULL,
    data_arq DATE NOT NULL,
    id_doc INT NOT NULL UNIQUE,
    CONSTRAINT fk_id_doc FOREIGN KEY (id_doc) REFERENCES documento (id)
);
GO

-- Regra de encaminhamento --
CREATE TABLE regra_envio (
    id INT IDENTITY(1,1) PRIMARY KEY,
    tipo_envio VARCHAR(12) NOT NULL CHECK (tipo_envio IN ('Cópia', 'Notificação')),
    prazo_dias INT NULL CHECK (prazo_dias > 0),
    valor_min DECIMAL(12,2) NULL CHECK (valor_min > 0),
    id_processo INT NOT NULL,
    id_uo_destino INT NOT NULL,
    id_acao INT NOT NULL,
    CONSTRAINT fk_id_processo FOREIGN KEY (id_processo) REFERENCES processo (id),
    CONSTRAINT fk_id_uo FOREIGN KEY (id_uo_destino) REFERENCES unidade_organica (id),
    CONSTRAINT fk_id_acao FOREIGN KEY (id_acao) REFERENCES acao (id)
);
GO

-- Histórico de estados --
CREATE TABLE hist_estado (
    id INT IDENTITY(1,1) PRIMARY KEY,
    data_hora DATETIME NOT NULL DEFAULT GETDATE(),
    observacao VARCHAR(255) NULL,
    id_doc INT NOT NULL,
    id_estado INT NOT NULL,
    id_utilizador INT NOT NULL,
    CONSTRAINT fk_hist_id_doc FOREIGN KEY (id_doc) REFERENCES documento (id),
    CONSTRAINT fk_id_estado FOREIGN KEY (id_estado) REFERENCES estado (id),
    CONSTRAINT fk_id_utilizador FOREIGN KEY (id_utilizador) REFERENCES utilizador (id)
);
GO

-- Notificação --
CREATE TABLE notificacao (
    id INT IDENTITY(1,1) PRIMARY KEY,
    meio VARCHAR(5) NOT NULL CHECK (meio IN ('Email', 'SMS')),
    mensagem VARCHAR(255) NOT NULL,
    data_envio DATETIME NOT NULL DEFAULT GETDATE(),
    id_hist INT NOT NULL,
    id_user_destino INT NOT NULL,
    CONSTRAINT fk_hist FOREIGN KEY (id_hist) REFERENCES hist_estado (id),
    CONSTRAINT fk_id_user FOREIGN KEY (id_user_destino) REFERENCES utilizador (id)
);
GO

SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'dbo' ORDER BY TABLE_NAME


-- E2 - Dados --
-- ids: 1 Email | 2 Correio | 3 Portal Web | 4 Fax
INSERT INTO canal_rececao (nome, suporte)
VALUES ('Email', 'Eletrónico'),
       ('Correio', 'Físico'),
       ('Portal Web', 'Eletrónico'),
       ('Fax', 'Físico')

-- E2.1 - 8 tipos de documento --
-- ids: 1 Fatura | 2 Certidão | 3 Nota Informativa | 4 Inf. Suporte à Gestão
--      5 Contrato | 6 Requerimento | 7 Ofício | 8 Relatório
INSERT INTO tipo_documento (nome)
VALUES ('Fatura'),
       ('Certidão'),
       ('Nota Informativa'),
       ('Informação de Suporte à Gestão'),
       ('Contrato'),
       ('Requerimento'),
       ('Ofício'),
       ('Relatório')

-- E2.2 - 6 estados --
-- ids: 1 Registado | 2 Catalogado | 3 Classificado | 4 Encaminhado | 5 Validado | 6 Arquivado
INSERT INTO estado (nome)
VALUES ('Registado'),
       ('Catalogado'),
       ('Classificado'),
       ('Encaminhado'),
       ('Validado'),
       ('Arquivado')

-- Ações dos intervenientes --
-- ids: 1 Validar | 2 Tomar conhecimento | 3 Autorizar pagamento
INSERT INTO acao (nome)
VALUES ('Validar'),
       ('Tomar conhecimento'),
       ('Autorizar pagamento')

-- Processos de tratamento: um por tipo --
INSERT INTO processo (nome, descricao, id_tipo)
VALUES ('Validação de fatura', 'Validação pelo responsável da UO; acima de 5000 euros também pela Direção Financeira', 1),
       ('Registo de certidão', 'Registo e controlo da data de expiração', 2),
       ('Divulgação de nota informativa', 'Envio para conhecimento das UO destinatárias', 3),
       ('Análise de informação de gestão', 'Análise pela direção da UO destinatária', 4),
       ('Aprovação de contrato', 'Validação jurídica e aprovação pela direção', 5),
       ('Despacho de requerimento', 'Análise e decisão sobre o pedido', 6),
       ('Resposta a ofício', 'Tratamento e resposta a ofício externo', 7),
       ('Arquivo de relatório', 'Registo e arquivo de relatório', 8)

-- E2.3 - 8 Unidades Orgânicas --
-- A Direção Geral é inserida primeiro (topo da hierarquia, id 1)
INSERT INTO unidade_organica (nome, id_uo_superior)
VALUES ('Direção Geral', NULL)   

-- Restantes (id 2 até id 8, por ordem)
INSERT INTO unidade_organica (nome, id_uo_superior)
VALUES ('Direção Financeira', 1),
       ('Contabilidade', 2),
       ('Tesouraria', 2),
       ('Recursos Humanos', 1),
       ('Secretariado', 1),
       ('Informática', 1),
       ('Jurídico', 1)

-- E2.4 - 15 utilizadores --
-- Inseridos por níveis da hierarquia: cada superior tem de existir antes dos subordinados.
-- Nível 1: Diretora Geral
INSERT INTO utilizador (nome, email, telemovel, cargo, id_uo, id_superior)
VALUES ('Ana Ribeiro', 'ana.ribeiro@sgd.pt', '912000001', 'Diretora Geral', 1, NULL)            -- id 1

-- Nível 2: responsáveis que reportam à Diretora Geral
INSERT INTO utilizador (nome, email, telemovel, cargo, id_uo, id_superior)
VALUES ('Bruno Matos', 'bruno.matos@sgd.pt', '912000002', 'Diretor Financeiro', 2, 1),            -- id 2
       ('Rita Lopes', 'rita.lopes@sgd.pt', '912000003', 'Diretora de Recursos Humanos', 5, 1),    -- id 3
       ('Carla Nunes', 'carla.nunes@sgd.pt', '912000004', 'Chefe de Secretariado', 6, 1),         -- id 4
       ('Diogo Pires', 'diogo.pires@sgd.pt', '912000005', 'Diretor de Informática', 7, 1),        -- id 5
       ('Helena Faria', 'helena.faria@sgd.pt', '912000006', 'Diretora Jurídica', 8, 1)            -- id 6

-- Nível 3: responsáveis que reportam ao Diretor Financeiro
INSERT INTO utilizador (nome, email, telemovel, cargo, id_uo, id_superior)
VALUES ('João Teixeira', 'joao.teixeira@sgd.pt', '912000007', 'Chefe de Contabilidade', 3, 2),    -- id 7
       ('Marta Sousa', 'marta.sousa@sgd.pt', '912000008', 'Tesoureira', 4, 2)                     -- id 8

-- Nível 4: técnicos
INSERT INTO utilizador (nome, email, telemovel, cargo, id_uo, id_superior)
VALUES ('Pedro Alves', 'pedro.alves@sgd.pt', '912000009', 'Técnico de Contabilidade', 3, 7),      -- id 9
       ('Sofia Rocha', 'sofia.rocha@sgd.pt', '912000010', 'Técnica de Tesouraria', 4, 8),         -- id 10
       ('Tiago Gomes', 'tiago.gomes@sgd.pt', '912000011', 'Técnico de Recursos Humanos', 5, 3),   -- id 11
       ('Inês Carvalho', 'ines.carvalho@sgd.pt', '912000012', 'Administrativa', 6, 4),            -- id 12
       ('Luís Martins', 'luis.martins@sgd.pt', '912000013', 'Administrativo', 6, 4),              -- id 13
       ('Nuno Ferreira', 'nuno.ferreira@sgd.pt', '912000014', 'Técnico de Informática', 7, 5),    -- id 14
       ('Beatriz Costa', 'beatriz.costa@sgd.pt', '912000015', 'Jurista', 8, 6)                    -- id 15

-- E2.5 - 12 documentos --
-- data_criacao e data_insercao não são indicadas, ficam com os DEFAULT
-- a) há 1 documento de cada tipo (docs 1 a 8)
-- b) os documentos estão em 6 estados diferentes
-- c) 3 documentos com o workflow terminado: docs 1, 3 e 8 (Arquivado)
-- d) 3 documentos no mesmo estado não inicial: docs 4, 7 e 9 (Encaminhado)
INSERT INTO documento (descricao, id_canal, id_tipo, id_processo, id_uo, id_estado)
VALUES ('Fatura de material de escritório', 1, 1, 1, 7, 6),                      -- doc 1  Arquivado
       ('Certidão permanente do registo comercial', 3, 2, 2, 8, 5),              -- doc 2  Validado
       ('Nota informativa sobre o horário de Natal', 1, 3, 3, 5, 6),             -- doc 3  Arquivado
       ('Relatório mensal de custos por departamento', 3, 4, 4, 2, 4),           -- doc 4  Encaminhado
       ('Contrato de manutenção dos servidores', 2, 5, 5, 7, 3),                 -- doc 5  Classificado
       ('Requerimento de marcação de férias', 3, 6, 6, 5, 2),                    -- doc 6  Catalogado
       ('Ofício da Autoridade Tributária', 2, 7, 7, 2, 4),                       -- doc 7  Encaminhado
       ('Relatório anual de atividades', 1, 8, 8, 1, 6),                         -- doc 8  Arquivado
       ('Fatura de equipamento informático', 1, 1, 1, 7, 4),                     -- doc 9  Encaminhado (> 5000 euros)
       ('Fatura de serviços de limpeza', 4, 1, 1, 6, 1),                         -- doc 10 Registado
       ('Certidão de não dívida à Segurança Social', 3, 2, 2, 8, 1),             -- doc 11 Registado
       ('Nota informativa sobre a manutenção da rede', 1, 3, 3, 7, 2)            -- doc 12 Catalogado

-- E2.6 - Faturas --
INSERT INTO fatura (numero_doc, nipc_vendedor, nif_comprador, data_fatura, valor_total)
VALUES (1, '503456789', '509876543', '2026-11-28', 1250.00),
       (9, '501234567', '509876543', '2026-12-01', 7500.00),   -- acima do limite de 5000: dupla validação
       (10, '507654321', '509876543', '2026-12-02', 320.50)

-- E2.7 - Certidões --
INSERT INTO certidao (numero_doc, nome_certidao, data_expiracao)
VALUES (2, 'Certidão Permanente do Registo Comercial', '2027-06-30'),
       (11, 'Certidão de Não Dívida à Segurança Social', '2027-03-31')

-- E2.8 - Regras de encaminhamento --
INSERT INTO regra_envio (tipo_envio, prazo_dias, valor_min, id_processo, id_uo_destino, id_acao)
VALUES ('Notificação', NULL, NULL, 1, 3, 2),        -- fatura: Contabilidade toma conhecimento
       ('Notificação', NULL, NULL, 1, 4, 2),        -- fatura: Tesouraria toma conhecimento
       ('Cópia', NULL, 5000.00, 1, 2, 1),           -- fatura > 5000: Direção Financeira valida, sem prazo
       ('Notificação', NULL, NULL, 1, 4, 3),        -- fatura: Tesouraria recebe autorização de pagamento
       ('Cópia', 7, NULL, 5, 8, 1),                 -- contrato: Jurídico valida em 7 dias
       ('Notificação', NULL, NULL, 3, 5, 2)         -- nota informativa: RH toma conhecimento

-- Arquivo físico: documentos que chegaram em papel (Correio ou Fax) --
INSERT INTO arq_fisico (referencia_catalogo, localizacao, data_arq, id_doc)
VALUES ('ARQ-2026-0001', 'Arquivo Central - Estante A, Prateleira 1', '2026-12-06', 5),
       ('ARQ-2026-0002', 'Arquivo Central - Estante A, Prateleira 2', '2026-12-06', 7),
       ('ARQ-2026-0003', 'Arquivo Central - Estante A, Prateleira 3', '2026-12-06', 10)

-- Histórico de estados --
INSERT INTO hist_estado (data_hora, observacao, id_doc, id_estado, id_utilizador)
VALUES
    -- doc 1 (fatura, Informática) -> hist 1 a 6
    (DATEADD(MINUTE, 0, GETDATE()),  'Documento recebido por email', 1, 1, 12),
    (DATEADD(MINUTE, 10, GETDATE()), 'Catalogado como fatura', 1, 2, 12),
    (DATEADD(MINUTE, 20, GETDATE()), 'Classificado para Informática', 1, 3, 12),
    (DATEADD(MINUTE, 30, GETDATE()), 'Encaminhado segundo as regras do processo', 1, 4, 13),
    (DATEADD(MINUTE, 40, GETDATE()), 'Validado pelo responsável da UO', 1, 5, 5),
    (DATEADD(MINUTE, 50, GETDATE()), 'Arquivado após pagamento', 1, 6, 13),
    -- doc 2 (certidão, Jurídico) -> hist 7 a 11
    (DATEADD(MINUTE, 0, GETDATE()),  'Documento recebido pelo portal', 2, 1, 12),
    (DATEADD(MINUTE, 10, GETDATE()), 'Catalogado como certidão', 2, 2, 12),
    (DATEADD(MINUTE, 20, GETDATE()), 'Classificado para Jurídico', 2, 3, 12),
    (DATEADD(MINUTE, 30, GETDATE()), 'Encaminhado para validação', 2, 4, 13),
    (DATEADD(MINUTE, 40, GETDATE()), 'Validado pela Diretora Jurídica', 2, 5, 6),
    -- doc 3 (nota informativa, RH) -> hist 12 a 16
    (DATEADD(MINUTE, 0, GETDATE()),  'Documento recebido por email', 3, 1, 13),
    (DATEADD(MINUTE, 10, GETDATE()), 'Catalogado como nota informativa', 3, 2, 13),
    (DATEADD(MINUTE, 20, GETDATE()), 'Classificado para Recursos Humanos', 3, 3, 13),
    (DATEADD(MINUTE, 30, GETDATE()), 'Encaminhado para conhecimento', 3, 4, 13),
    (DATEADD(MINUTE, 40, GETDATE()), 'Arquivado (meramente informativo)', 3, 6, 13),
    -- doc 4 (informação de gestão, Direção Financeira) -> hist 17 a 20
    (DATEADD(MINUTE, 0, GETDATE()),  'Documento recebido pelo portal', 4, 1, 12),
    (DATEADD(MINUTE, 10, GETDATE()), 'Catalogado', 4, 2, 12),
    (DATEADD(MINUTE, 20, GETDATE()), 'Classificado para Direção Financeira', 4, 3, 12),
    (DATEADD(MINUTE, 30, GETDATE()), 'Encaminhado para análise', 4, 4, 12),
    -- doc 5 (contrato, Informática) -> hist 21 a 23
    (DATEADD(MINUTE, 0, GETDATE()),  'Documento recebido por correio e digitalizado', 5, 1, 13),
    (DATEADD(MINUTE, 10, GETDATE()), 'Catalogado como contrato', 5, 2, 13),
    (DATEADD(MINUTE, 20, GETDATE()), 'Classificado para Informática', 5, 3, 13),
    -- doc 6 (requerimento, RH) -> hist 24 a 25
    (DATEADD(MINUTE, 0, GETDATE()),  'Documento recebido pelo portal', 6, 1, 12),
    (DATEADD(MINUTE, 10, GETDATE()), 'Catalogado como requerimento', 6, 2, 12),
    -- doc 7 (ofício, Direção Financeira) -> hist 26 a 29
    (DATEADD(MINUTE, 0, GETDATE()),  'Documento recebido por correio e digitalizado', 7, 1, 13),
    (DATEADD(MINUTE, 10, GETDATE()), 'Catalogado como ofício', 7, 2, 13),
    (DATEADD(MINUTE, 20, GETDATE()), 'Classificado para Direção Financeira', 7, 3, 13),
    (DATEADD(MINUTE, 30, GETDATE()), 'Encaminhado para resposta', 7, 4, 13),
    -- doc 8 (relatório, Direção Geral) -> hist 30 a 35
    (DATEADD(MINUTE, 0, GETDATE()),  'Documento recebido por email', 8, 1, 12),
    (DATEADD(MINUTE, 10, GETDATE()), 'Catalogado como relatório', 8, 2, 12),
    (DATEADD(MINUTE, 20, GETDATE()), 'Classificado para Direção Geral', 8, 3, 12),
    (DATEADD(MINUTE, 30, GETDATE()), 'Encaminhado para validação', 8, 4, 12),
    (DATEADD(MINUTE, 40, GETDATE()), 'Validado pela Diretora Geral', 8, 5, 1),
    (DATEADD(MINUTE, 50, GETDATE()), 'Arquivado', 8, 6, 12),
    -- doc 9 (fatura > 5000, Informática) -> hist 36 a 39
    (DATEADD(MINUTE, 0, GETDATE()),  'Documento recebido por email', 9, 1, 12),
    (DATEADD(MINUTE, 10, GETDATE()), 'Catalogado como fatura', 9, 2, 12),
    (DATEADD(MINUTE, 20, GETDATE()), 'Classificado para Informática', 9, 3, 12),
    (DATEADD(MINUTE, 30, GETDATE()), 'Encaminhado: valor acima de 5000, requer dupla validação', 9, 4, 13),
    -- doc 10 (fatura, Secretariado) -> hist 40
    (DATEADD(MINUTE, 0, GETDATE()),  'Documento recebido por fax e digitalizado', 10, 1, 13),
    -- doc 11 (certidão, Jurídico) -> hist 41
    (DATEADD(MINUTE, 0, GETDATE()),  'Documento recebido pelo portal', 11, 1, 12),
    -- doc 12 (nota informativa, Informática) -> hist 42 a 43
    (DATEADD(MINUTE, 0, GETDATE()),  'Documento recebido por email', 12, 1, 12),
    (DATEADD(MINUTE, 10, GETDATE()), 'Catalogado como nota informativa', 12, 2, 12)

-- Notificações associadas a ações (mudanças de estado) --
INSERT INTO notificacao (meio, mensagem, id_hist, id_user_destino)
VALUES
    -- hist 4: doc 1 encaminhado
    ('Email', 'Fatura 1 para validar no prazo de 7 dias', 4, 5),
    ('Email', 'Fatura 1 para conhecimento da Contabilidade', 4, 7),
    ('SMS',   'Fatura 1 para conhecimento da Tesouraria', 4, 8),
    -- hist 5: doc 1 validado
    ('Email', 'Fatura 1 validada: pagamento autorizado', 5, 8),
    -- hist 10: doc 2 encaminhado
    ('Email', 'Certidão 2 para validar', 10, 6),
    -- hist 15: doc 3 encaminhado
    ('Email', 'Nota informativa 3 para conhecimento', 15, 3),
    -- hist 39: doc 9 encaminhado (dupla validação)
    ('Email', 'Fatura 9 para validar no prazo de 7 dias', 39, 5),
    ('Email', 'Fatura 9 acima de 5000 euros: requer validação da Direção Financeira', 39, 2),
    ('SMS',   'Fatura 9 para conhecimento da Contabilidade', 39, 7)
GO

SELECT 'tipos' AS tabela, COUNT(*) AS total FROM tipo_documento
UNION ALL SELECT 'estados', COUNT(*) FROM estado
UNION ALL SELECT 'UO', COUNT(*) FROM unidade_organica
UNION ALL SELECT 'utilizadores', COUNT(*) FROM utilizador
UNION ALL SELECT 'documentos', COUNT(*) FROM documento
UNION ALL SELECT 'historico', COUNT(*) FROM hist_estado
UNION ALL SELECT 'notificacoes', COUNT(*) FROM notificacao


-- E3 - Listagens --

-- E3.1 - Todos os documentos de uma UO, com o respetivo estado --
-- UO escolhida: Informática --
SELECT d.id, d.descricao, td.nome AS tipo, e.nome AS estado, uo.nome AS unidade_organica
FROM documento d
JOIN tipo_documento td ON td.id = d.id_tipo
JOIN estado e ON e.id = d.id_estado
JOIN unidade_organica uo ON uo.id = d.id_uo
WHERE uo.nome = 'Informática'
ORDER BY d.id

-- E3.2 - Todos os documentos num determinado estado, com a respetiva UO --
-- Estado escolhido: Encaminhado --
SELECT d.id, d.descricao, e.nome AS estado, uo.nome AS unidade_organica
FROM documento d
JOIN estado e ON e.id = d.id_estado
JOIN unidade_organica uo ON uo.id = d.id_uo
WHERE e.nome = 'Encaminhado'
ORDER BY d.id

-- E3.3 - Workflow completo de um documento --
-- Documento escolhido: 1 (fatura com o workflow terminado) --
SELECT d.descricao, e.nome AS estado, h.data_hora, u.nome AS utilizador, h.observacao
FROM hist_estado h
JOIN documento d ON d.id = h.id_doc
JOIN estado e ON e.id = h.id_estado
JOIN utilizador u ON u.id = h.id_utilizador
WHERE h.id_doc = 1
ORDER BY h.data_hora, h.id;

-- E3.4 - Todos os documentos que entraram num determinado dia --
SELECT d.id, d.descricao, d.data_insercao
FROM documento d
WHERE YEAR(d.data_insercao)  = YEAR(GETDATE())
  AND MONTH(d.data_insercao) = MONTH(GETDATE())
  AND DAY(d.data_insercao)   = DAY(GETDATE())
ORDER BY d.id

-- E3.5 - Documentos que entraram num determinado dia, com o estado atual e a UO --
SELECT d.id, d.descricao, d.data_insercao, e.nome AS estado_atual, uo.nome AS unidade_organica
FROM documento d
JOIN estado e ON e.id = d.id_estado
JOIN unidade_organica uo ON uo.id = d.id_uo
WHERE YEAR(d.data_insercao)  = YEAR(GETDATE())
  AND MONTH(d.data_insercao) = MONTH(GETDATE())
  AND DAY(d.data_insercao)   = DAY(GETDATE())
ORDER BY d.id

-- E3.6 - Todas as notificações associadas a um documento --
-- A notificação liga-se ao documento através do histórico --
-- Documento escolhido: 1 --
SELECT d.descricao, e.nome AS acao_estado, n.meio, n.mensagem, n.data_envio, u.nome AS destinatario
FROM notificacao n
JOIN hist_estado h ON h.id = n.id_hist
JOIN documento d ON d.id = h.id_doc
JOIN estado e ON e.id = h.id_estado
JOIN utilizador u ON u.id = n.id_user_destino
WHERE h.id_doc = 1
ORDER BY n.data_envio, n.id

-- E3.7 - Todas as notificações associadas a uma ação (mudança de estado) --
-- Ação escolhida: encaminhamento do documento 9 (fatura acima de 5000 euros) --
SELECT d.descricao, e.nome AS acao_estado, h.data_hora, n.meio, n.mensagem, u.nome AS destinatario
FROM notificacao n
JOIN hist_estado h ON h.id = n.id_hist
JOIN documento d ON d.id = h.id_doc
JOIN estado e ON e.id = h.id_estado
JOIN utilizador u ON u.id = n.id_user_destino
WHERE h.id_doc = 9 AND e.nome = 'Encaminhado'
ORDER BY n.id
GO