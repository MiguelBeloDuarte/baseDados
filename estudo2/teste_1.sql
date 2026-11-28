-- Aluno: Miguel Duarte
-- Numero: 22506369
-- Turma: 01
-- Horário: 27/11/2026, 19h
-- Caso de estudo: Traduções

USE ULHT_DB26
GO

--- Q1 ---
CREATE SCHEMA [22506369]
GO

CREATE TABLE [22506369].livro (
    isbn CHAR(13) PRIMARY KEY CHECK(LEN(isbn) = 13),
    titulo VARCHAR(120) NOT NULL,
    autor VARCHAR(120) NOT NULL,
    data_publicacao DATE NOT NULL
);
GO

CREATE TABLE [22506369].tradutor (
    id INT IDENTITY(1,1) PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    nacionalidade VARCHAR(60) NOT NULL
);
GO

CREATE TABLE [22506369].traducao (
    id INT IDENTITY(1,1) PRIMARY KEY,
    isbn CHAR(13) NOT NULL,
    id_tradutor INT NOT NULL,
    idioma VARCHAR(60) NOT NULL,
    CONSTRAINT fk_isbn FOREIGN KEY (isbn) REFERENCES [22506369].livro (isbn),
    CONSTRAINT fk_id_tradutor FOREIGN KEY (id_tradutor) REFERENCES [22506369].tradutor (id)
);
GO

SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = '22506369'

--- Q2 ---
INSERT INTO [22506369].livro (isbn, titulo, autor, data_publicacao)
VALUES ('9874810000010', 'A Raposa', 'José Matos', '1985-03-12'),
    ('9874810000011', 'A Lebre', 'Paulo Duarte', '2000-05-13'),
    ('9874810000012', 'A Tartaruga', 'Francisco Soares', '1930-12-30')

INSERT INTO [22506369].tradutor (nome, nacionalidade)
VALUES ('João Sousa', 'Português'),
    ('Thomas Karlson', 'Sueco')

INSERT INTO [22506369].traducao (isbn, id_tradutor, idioma)
VALUES ('9874810000010', 1, 'Francês'),
    ('9874810000011', 1, 'Francês'),
    ('9874810000011', 1, 'Espanhol'),
    ('9874810000011', 2, 'Inglês'),
    ('9874810000011', 2, 'Sueco')

SELECT * FROM [22506369].livro
SELECT * FROM [22506369].tradutor
SELECT * FROM [22506369].traducao

SELECT tr.nome, t.idioma
FROM [22506369].traducao t
JOIN [22506369].tradutor tr ON tr.id = t.id_tradutor
WHERE t.isbn = '9874810000011'

SELECT l.isbn, l.titulo
FROM [22506369].livro l
LEFT JOIN [22506369].traducao t ON t.isbn = l.isbn
WHERE t.isbn IS NULL

--- Q3 ---
ALTER TABLE [22506369].traducao ADD data_traducao DATE NULL
GO

UPDATE [22506369].traducao SET data_traducao = '2005-01-10' WHERE id = 1
UPDATE [22506369].traducao SET data_traducao = '2003-09-20' WHERE id = 2
UPDATE [22506369].traducao SET data_traducao = '2001-11-30' WHERE id = 3
UPDATE [22506369].traducao SET data_traducao = '2001-03-15' WHERE id = 4
UPDATE [22506369].traducao SET data_traducao = '2002-10-01' WHERE id = 5

ALTER TABLE [22506369].traducao ALTER COLUMN data_traducao DATE NOT NULL
GO

CREATE FUNCTION [22506369].fn_data_publicacao (@isbn CHAR(13))
RETURNS DATE
AS
BEGIN
    RETURN (SELECT data_publicacao FROM [22506369].livro WHERE isbn = @isbn)
END;
GO

ALTER TABLE [22506369].traducao
ADD CONSTRAINT ck_traducao_data CHECK (data_traducao >= [22506369].fn_data_publicacao (isbn))
GO

SELECT * FROM [22506369].traducao

SELECT tr.nome, t.idioma, t.data_traducao
FROM [22506369].traducao t
JOIN [22506369].tradutor tr ON tr.id = t.id_tradutor
WHERE t.isbn = '9874810000011'

SELECT l.titulo, l.autor, l.data_publicacao
FROM [22506369].livro l
WHERE isbn = '9874810000011'

--- Q4 ---
ALTER TABLE [22506369].traducao DROP CONSTRAINT fk_isbn

ALTER TABLE [22506369].traducao
ADD CONSTRAINT fk_isbn FOREIGN KEY (isbn) REFERENCES [22506369].livro (isbn)
    ON UPDATE CASCADE

UPDATE [22506369].livro SET isbn = '9874810000013' WHERE isbn = '9874810000011'

SELECT tr.nome, t.idioma, t.data_traducao
FROM [22506369].traducao t
JOIN [22506369].tradutor tr ON tr.id = t.id_tradutor
WHERE t.isbn = '9874810000013'

--- Q5 ---
ALTER TABLE [22506369].traducao DROP CONSTRAINT fk_isbn

ALTER TABLE [22506369].traducao
ADD CONSTRAINT fk_isbn FOREIGN KEY (isbn) REFERENCES [22506369].livro (isbn)
    ON UPDATE CASCADE ON DELETE CASCADE

BEGIN TRY
    IF NOT EXISTS (SELECT 1 FROM [22506369].livro WHERE isbn = '9874810000010')
        PRINT 'Erro: o livro indicado não existe.'
    ELSE
    BEGIN
        DELETE FROM [22506369].livro WHERE isbn = '9874810000010'
        PRINT 'Livro apagado com sucesso.'
    END
END TRY
BEGIN CATCH 
    PRINT 'Erro: não foi possível apagar o livro. ' + ERROR_MESSAGE()
END CATCH

SELECT * FROM [22506369].traducao

--- Q6 ---
BEGIN TRY
    BEGIN TRANSACTION
        INSERT INTO [22506369].livro (isbn, titulo, autor, data_publicacao)
        VALUES ('9874810000014', 'O Peixe', 'Ana João', '2001-05-23')

        INSERT INTO [22506369].traducao (isbn, id_tradutor, idioma, data_traducao)
        VALUES ('9874810000014', 1, 'Espanhol', '2004-05-23'),
            ('9874810000014', 2, 'Inglês', '2002-07-24')
    COMMIT TRANSACTION
    PRINT 'Livro e traduções inseridos com sucesso.'
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION
    PRINT 'Erro: o livro não foi inserido, nenhuma alteração foi aplicada. ' + ERROR_MESSAGE()
END CATCH

SELECT tr.nome, t.idioma, t.data_traducao
FROM [22506369].traducao t
JOIN [22506369].tradutor tr ON tr.id = t.id_tradutor
WHERE t.isbn = '9874810000014'

SELECT l.titulo, l.autor, l.data_publicacao
FROM [22506369].livro l
WHERE l.isbn = '9874810000014'

--- Q7 ---
BEGIN TRY
    EXEC('DELETE FROM [22506369].traducao; DELETE FROM [22506369].livro; DELETE FROM [22506369].tradutor;')
    PRINT 'Todos os dados foram apagados.'
END TRY
BEGIN CATCH
    PRINT 'Erro: não foi possível apagar os dados. ' + ERROR_MESSAGE()
END CATCH

--- Q8 ---
DROP TABLE [22506369].traducao
DROP TABLE [22506369].livro
DROP TABLE [22506369].tradutor
DROP FUNCTION [22506369].fn_data_publicacao
GO
DROP SCHEMA [22506369]