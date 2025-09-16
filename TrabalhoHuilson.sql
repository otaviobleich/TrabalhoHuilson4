// Otavio Bleich,
// Charles Teixeira,
// Eduardo Colella,
// João Pedro Sartor,
// João Gabriel Dalla Costa


-- Tabela para armazenar os dados dos clientes.
CREATE TABLE Cliente (
    -- 'SERIAL' cria uma coluna de número inteiro que se autoincrementa a cada novo registro.
    -- 'PRIMARY KEY' define esta coluna como o identificador único para cada cliente.
    id_cliente SERIAL PRIMARY KEY,
    -- 'VARCHAR(100)' cria uma coluna de texto com tamanho máximo de 100 caracteres.
    -- 'NOT NULL' significa que esta coluna não pode ficar vazia.
    nome_cliente VARCHAR(100) NOT NULL
);

-- Tabela para armazenar os dados dos profissionais.
CREATE TABLE Profissional (
    id_profissional SERIAL PRIMARY KEY,
    nome_profissional VARCHAR(100) NOT NULL
);

-- Tabela para catalogar os tipos de serviço oferecidos.
CREATE TABLE TipoServico (
    id_tipo_servico SERIAL PRIMARY KEY,
    descricao_servico VARCHAR(100) NOT NULL
);

-- Tabela principal que conecta as outras tabelas.
-- Ela representa o serviço prestado, usando chaves estrangeiras para se referir
-- ao cliente, profissional e tipo de serviço, conforme solicitado na questão.
CREATE TABLE Servico (
    id_servico SERIAL PRIMARY KEY,
    id_cliente INT,
    id_profissional INT,
    id_tipo_servico INT,
    -- 'TIMESTAMP' é usado para armazenar data e hora juntas.
    data_inicio TIMESTAMP NOT NULL,
    data_finalizacao TIMESTAMP,
    -- 'DECIMAL(10, 2)' é um tipo de número ideal para dinheiro, com 10 dígitos no total e 2 casas decimais.
    valor_pago DECIMAL(10, 2),

    -- As 'FOREIGN KEY' (Chaves Estrangeiras) criam um vínculo entre as tabelas.
    -- Elas garantem que um 'id_cliente' na tabela Servico DEVE existir na tabela Cliente.
    -- Isso mantém a integridade e a consistência dos dados.
    FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente),
    FOREIGN KEY (id_profissional) REFERENCES Profissional(id_profissional),
    FOREIGN KEY (id_tipo_servico) REFERENCES TipoServico(id_tipo_servico)
);


-- =====================================================================
-- 2. INSERÇÃO DE DADOS DE EXEMPLO
-- =====================================================================
-- Agora que as tabelas estão criadas, inserimos alguns dados fictícios
-- para que nossa consulta de relatório tenha o que mostrar.

-- Inserindo alguns clientes na tabela Cliente.
INSERT INTO Cliente (nome_cliente) VALUES
('Ana Paula'),
('Bruno Costa'),
('Carlos Silva');

-- Inserindo profissionais.
INSERT INTO Profissional (nome_profissional) VALUES
('João Martins'),
('Maria Oliveira');

-- Inserindo os tipos de serviço disponíveis.
INSERT INTO TipoServico (descricao_servico) VALUES
('Corte de Cabelo'),
('Manicure e Pedicure'),
('Limpeza de Pele');

-- Inserindo registros de serviços prestados.
-- Note que criamos registros para o dia '2025-09-16' (que queremos no relatório)
-- e também para um dia diferente, para provar que nosso filtro funciona.
INSERT INTO Servico (id_cliente, id_profissional, id_tipo_servico, data_inicio, data_finalizacao, valor_pago) VALUES
-- Serviços do dia 2025-09-16 (estes devem aparecer no relatório)
(1, 1, 1, '2025-09-16 09:00:00', '2025-09-16 09:45:00', 50.00),
(2, 2, 2, '2025-09-16 10:15:00', '2025-09-16 11:30:00', 75.50),
(3, 1, 3, '2025-09-16 14:00:00', '2025-09-16 15:00:00', 120.00),
-- Serviço de outro dia (este NÃO deve aparecer no relatório)
(1, 2, 2, '2025-09-17 11:00:00', '2025-09-17 12:15:00', 75.50);


-- =====================================================================
-- 3. CONSULTA SQL PARA GERAR O RELATÓRIO (SOLUÇÃO DA QUESTÃO)
-- =====================================================================
-- Esta é a consulta final que resolve o problema proposto.

-- A cláusula 'SELECT' especifica quais colunas queremos ver no resultado.
-- Usamos 'tabela.coluna' para pegar a coluna da tabela certa (ex: c.nome_cliente).
-- Usamos 'AS "Nome amigável"' para renomear as colunas no relatório final.
SELECT
    ts.descricao_servico AS "Tipo do Serviço",
    p.nome_profissional AS "Nome do Profissional",
    c.nome_cliente AS "Nome do Cliente",
    s.valor_pago AS "Valor Pago",
    s.data_finalizacao AS "Data de Finalização"
-- A cláusula 'FROM' indica a tabela principal da nossa consulta.
-- 'Servico s' significa "da tabela Servico, que chamaremos de 's' para encurtar".
FROM
    Servico s
-- A cláusula 'JOIN' é usada para combinar informações de tabelas diferentes.
-- 'JOIN Cliente c ON s.id_cliente = c.id_cliente' significa:
-- "Para cada linha em 'Servico', encontre a linha correspondente em 'Cliente'
-- onde os IDs de cliente são iguais".
JOIN
    Cliente c ON s.id_cliente = c.id_cliente
JOIN
    Profissional p ON s.id_profissional = p.id_profissional
JOIN
    TipoServico ts ON s.id_tipo_servico = ts.id_tipo_servico
-- A cláusula 'WHERE' é o filtro. Ela define as condições para que uma linha
-- apareça no resultado final.
WHERE
    -- 'CAST(s.data_inicio AS DATE)' converte o campo de data e hora para conter apenas a data.
    -- Isso permite comparar o dia do serviço com a data desejada, ignorando o horário.
    -- Altere a data '2025-09-16' para qualquer data que desejar consultar.
    CAST(s.data_inicio AS DATE) = '2025-09-16';