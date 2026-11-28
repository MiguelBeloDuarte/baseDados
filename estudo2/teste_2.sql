-- Aluno: Miguel Duarte
-- Numero: 22506369
-- Turma: 01
-- Horário: 27/11/2026, 23h
-- Caso de estudo: Formações

USE ULHT_DB26
GO

--- Q1 ---
CREATE SCHEMA [22506369]

CREATE TABLE [22506369].cursos (
    codigo CHAR(8) PRIMARY KEY CHECK (LEN(codigo) = 8),
    nome VARCHAR(60) NOT NULL,
    data_inicio DATE NOT NULL
);
GO

CREATE TABLE [22506369].formandos (
    id INT IDENTITY(1,1) PRIMARY KEY,
    nome VARCHAR(60) NOT NULL,
    email VARCHAR(60) NOT NULL
);
GO

CREATE TABLE [22506369].inscricoes (
    id INT IDENTITY(1,1) PRIMARY KEY,
    codigo_curso CHAR(8) NOT NULL,
    id_formando INT NOT NULL,
    modalidade VARCHAR(60) NOT NULL CHECK (modalidade IN ('Presencial', 'Online')),
    CONSTRAINT fk_codigo_curso FOREIGN KEY (codigo_curso) REFERENCES [22506369].cursos (codigo),
    CONSTRAINT fk_id_formando FOREIGN KEY (id_formando) REFERENCES [22506369].formandos (id)
);
GO

SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = '22506369'

--- Q2 ---
INSERT INTO [22506369].cursos (codigo, nome, data_inicio)
VALUES ('48480010', 'Engenharia Infromática', '2026-09-15'),
    ('48480011', 'Medicina', '2026-09-12'),
    ('48480012', 'Direito', '2026-09-16')

INSERT INTO [22506369].formandos (nome, email)
VALUES ('Maria João', 'mariajoao@gmail.com'),
    ('Jorge Miguel', 'jorgemiguel@gmail.com'),
    ('Miguel Santos', 'miguelsantos@gmail.com'),
    ('Duarte Pacheco', 'duartepacheco@gmail.com')

INSERT INTO [22506369].inscricoes (codigo_curso, id_formando, modalidade)
VALUES ('48480010', 1, 'Online'),
    ('48480010', 2, 'Online'),
    ('48480011', 1, 'Presencial'),
    ('48480011', 2, 'Presencial'),
    ('48480011', 3, 'Presencial')

SELECT * FROM [22506369].cursos
SELECT * FROM [22506369].formandos
SELECT * FROM [22506369].inscricoes

SELECT f.nome, i.modalidade
FROM [22506369].inscricoes i
JOIN [22506369].formandos f ON f.id = i.id_formando
WHERE i.codigo_curso = '48480011'

SELECT c.codigo, c.nome
FROM [22506369].cursos c
LEFT JOIN [22506369].inscricoes i ON i.codigo_curso = c.codigo
WHERE i.id IS NULL

SELECT f.nome, f.email
FROM [22506369].formandos f
LEFT JOIN [22506369].inscricoes i ON i.id_formando = f.id
WHERE i.id IS NULL

--- Q3 ---
ALTER TABLE [22506369].inscricoes ADD data_inscricao DATE NULL
GO

UPDATE [22506369].inscricoes SET data_inscricao = '2026-07-10' WHERE id = 1
UPDATE [22506369].inscricoes SET data_inscricao = '2026-06-20' WHERE id = 2
UPDATE [22506369].inscricoes SET data_inscricao = '2026-07-10' WHERE id = 3
UPDATE [22506369].inscricoes SET data_inscricao = '2026-06-20' WHERE id = 4
UPDATE [22506369].inscricoes SET data_inscricao = '2026-06-23' WHERE id = 5

ALTER TABLE [22506369].inscricoes ALTER COLUMN data_inscricao DATE NOT NULL
GO

CREATE FUNCTION [22506369].fn_data_inicio (@codigo CHAR(8))
RETURNS DATE
AS
BEGIN
    RETURN (SELECT data_inicio FROM [22506369].cursos WHERE codigo = @codigo)
END;
GO

ALTER TABLE [22506369].inscricoes
ADD CONSTRAINT ck_inscricao_data CHECK (data_inscricao <= ([22506369].fn_data_inicio (codigo_curso)))
GO

SELECT * FROM [22506369].inscricoes

SELECT c.nome, f.nome, c.data_inicio, i.data_inscricao
FROM [22506369].inscricoes i
JOIN [22506369].cursos c ON c.codigo = i.codigo_curso
JOIN [22506369].formandos f ON f.id = i.id_formando

--- Q4 ---
ALTER TABLE [22506369].inscricoes DROP CONSTRAINT fk_codigo_curso

ALTER TABLE [22506369].inscricoes
ADD CONSTRAINT fk_codigo_curso FOREIGN KEY (codigo_curso) REFERENCES [22506369].cursos (codigo)
    ON UPDATE CASCADE

UPDATE [22506369].cursos SET codigo = '48480013' WHERE codigo = '48480011'

SELECT c.nome, f.nome, c.data_inicio, i.data_inscricao
FROM [22506369].inscricoes i
JOIN [22506369].cursos c ON c.codigo = i.codigo_curso
JOIN [22506369].formandos f ON f.id = i.id_formando
WHERE i.codigo_curso = '48480013'

--- Q5 ---
ALTER TABLE [22506369].inscricoes DROP CONSTRAINT fk_id_formando

ALTER TABLE [22506369].inscricoes
ADD CONSTRAINT fk_id_formando FOREIGN KEY (id_formando) REFERENCES [22506369].formandos (id)
    ON DELETE CASCADE

BEGIN TRY
    IF NOT EXISTS (SELECT 1 FROM [22506369].formandos WHERE id = 1)
        PRINT 'Erro: o formando não existe'
    ELSE
    BEGIN
        DELETE FROM [22506369].formandos WHERE id = 1
        PRINT 'Formando apagado com sucesso.'
    END
END TRY
BEGIN CATCH
    PRINT 'Erro: não foi possível apagar o formando. ' + ERROR_MESSAGE()
END CATCH

SELECT * FROM [22506369].inscricoes

--- Q6 ---
BEGIN TRY
    BEGIN TRANSACTION
        INSERT INTO [22506369].cursos (codigo, nome, data_inicio)
        VALUES ('48480014', 'Artes', '2026-09-14')

        INSERT INTO [22506369].inscricoes (codigo_curso, id_formando, modalidade, data_inscricao)
        VALUES ('48480014', 2, 'Presencial', '2026-06-20'),
            ('48480014', 3, 'Presencial', '2026-06-23'),
            ('48480014', 4, 'Presencial', '2026-07-04')
    COMMIT TRANSACTION
    PRINT 'Cursos e inscrições inseridos com sucesso.'
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION
    PRINT 'Erro: o curso não foi inserido, nenhuma alteração aplicada. ' + ERROR_MESSAGE()
END CATCH

SELECT c.nome, f.nome, c.data_inicio, i.data_inscricao
FROM [22506369].inscricoes i
JOIN [22506369].cursos c ON c.codigo = i.codigo_curso
JOIN [22506369].formandos f ON f.id = i.id_formando
WHERE i.codigo_curso = '48480014'

--- Q7 ---
BEGIN TRY
    EXEC('DELETE FROM [22506369].inscricoes; DELETE FROM [22506369].cursos; DELETE FROM [22506369].formandos;')
    PRINT 'Todos os dados foram apagados.'
END TRY
BEGIN CATCH
    PRINT 'Erro: não foi possível apagar os dados. ' + ERROR_MESSAGE()
END CATCH

SELECT * FROM [22506369].cursos
SELECT * FROM [22506369].formandos
SELECT * FROM [22506369].inscricoes

--- Q8 ---
DROP TABLE [22506369].inscricoes
DROP TABLE [22506369].cursos
DROP TABLE [22506369].formandos
DROP FUNCTION [22506369].fn_data_inicio
GO
DROP SCHEMA [22506369]