-- =========================================================
-- Projeto: Banco de Dados - E-commerce inspirado na Magazine Luiza
-- Descrição: Simulação de uma loja virtual de produtos.
-- Autores: Bernardo Silva, Bruno dos Santos e Matheus da Silva
-- Data: 08/12/2026
-- =========================================================

CREATE DATABASE IF NOT EXISTS ecommerce_magalu
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE ecommerce_magalu;

-- Para um novo teste, as tabelas são removidas na ordem correta.
DROP VIEW IF EXISTS vw_resumo_pedidos_clientes;
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS avaliacoes;
DROP TABLE IF EXISTS pagamentos;
DROP TABLE IF EXISTS itens_pedido;
DROP TABLE IF EXISTS pedidos;
DROP TABLE IF EXISTS produtos;
DROP TABLE IF EXISTS categorias;
DROP TABLE IF EXISTS enderecos;
DROP TABLE IF EXISTS clientes;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. CLIENTES
CREATE TABLE clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    telefone VARCHAR(20),
    senha_hash VARCHAR(255) NOT NULL,
    data_cadastro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ativo BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

-- Em produção, a senha nunca deve ser salva em texto puro.
-- O campo senha_hash deve receber um hash seguro, por exemplo bcrypt
-- (preferencialmente gerado pela aplicação, com salt individual).

-- 2. ENDERECOS
CREATE TABLE enderecos (
    id_endereco INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    cep CHAR(9) NOT NULL,
    logradouro VARCHAR(120) NOT NULL,
    numero VARCHAR(10) NOT NULL,
    complemento VARCHAR(60),
    bairro VARCHAR(60) NOT NULL,
    cidade VARCHAR(60) NOT NULL,
    estado CHAR(2) NOT NULL,
    tipo_endereco ENUM('Residencial', 'Comercial', 'Outro') NOT NULL DEFAULT 'Residencial',
    CONSTRAINT fk_enderecos_clientes
        FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 3. CATEGORIAS
CREATE TABLE categorias (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(60) NOT NULL UNIQUE,
    descricao VARCHAR(255),
    ativa BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

-- 4. PRODUTOS
CREATE TABLE produtos (
    id_produto INT AUTO_INCREMENT PRIMARY KEY,
    id_categoria INT NOT NULL,
    nome VARCHAR(120) NOT NULL,
    descricao TEXT,
    preco DECIMAL(10,2) NOT NULL,
    estoque INT NOT NULL DEFAULT 0,
    marca VARCHAR(60),
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_produtos_preco CHECK (preco > 0),
    CONSTRAINT chk_produtos_estoque CHECK (estoque >= 0),
    CONSTRAINT fk_produtos_categorias
        FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_produtos_nome (nome),
    INDEX idx_produtos_categoria (id_categoria)
) ENGINE=InnoDB;

-- 5. PEDIDOS
CREATE TABLE pedidos (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_endereco INT NOT NULL,
    data_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status ENUM('Pendente', 'Pago', 'Enviado', 'Entregue', 'Cancelado') NOT NULL DEFAULT 'Pendente',
    valor_total DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT chk_pedidos_valor CHECK (valor_total >= 0),
    CONSTRAINT fk_pedidos_clientes
        FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_pedidos_enderecos
        FOREIGN KEY (id_endereco) REFERENCES enderecos(id_endereco)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_pedidos_data (data_pedido),
    INDEX idx_pedidos_status (status)
) ENGINE=InnoDB;

-- 6. ITENS_PEDIDO
-- Esta tabela resolve o relacionamento N:M entre pedidos e produtos.
CREATE TABLE itens_pedido (
    id_item INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    CONSTRAINT chk_itens_quantidade CHECK (quantidade > 0),
    CONSTRAINT chk_itens_preco CHECK (preco_unitario > 0),
    CONSTRAINT uq_item_pedido_produto UNIQUE (id_pedido, id_produto),
    CONSTRAINT fk_itens_pedidos
        FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_itens_produtos
        FOREIGN KEY (id_produto) REFERENCES produtos(id_produto)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 7. PAGAMENTOS
CREATE TABLE pagamentos (
    id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL UNIQUE,
    forma_pagamento ENUM('Pix', 'Cartao de credito', 'Cartao de debito', 'Boleto') NOT NULL,
    status_pagamento ENUM('Aguardando', 'Aprovado', 'Recusado', 'Estornado') NOT NULL DEFAULT 'Aguardando',
    valor DECIMAL(10,2) NOT NULL,
    data_pagamento DATETIME,
    codigo_transacao VARCHAR(80) UNIQUE,
    CONSTRAINT chk_pagamentos_valor CHECK (valor > 0),
    CONSTRAINT fk_pagamentos_pedidos
        FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 8. AVALIACOES
CREATE TABLE avaliacoes (
    id_avaliacao INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_produto INT NOT NULL,
    nota TINYINT NOT NULL,
    comentario VARCHAR(500),
    data_avaliacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_avaliacoes_nota CHECK (nota BETWEEN 1 AND 5),
    CONSTRAINT uq_avaliacao_cliente_produto UNIQUE (id_cliente, id_produto),
    CONSTRAINT fk_avaliacoes_clientes
        FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_avaliacoes_produtos
        FOREIGN KEY (id_produto) REFERENCES produtos(id_produto)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

INSERT INTO clientes (nome, email, telefone, senha_hash) VALUES
('Ana Souza', 'ana.souza@email.com', '(21) 98811-1001', '$2y$12$exemploHashNaoUtilizavel000000000000000000000000000000'),
('Carlos Lima', 'carlos.lima@email.com', '(21) 98811-1002', '$2y$12$exemploHashNaoUtilizavel000000000000000000000000000000'),
('Mariana Alves', 'mariana.alves@email.com', '(11) 97722-2001', '$2y$12$exemploHashNaoUtilizavel000000000000000000000000000000'),
('Pedro Costa', 'pedro.costa@email.com', '(31) 96633-3001', '$2y$12$exemploHashNaoUtilizavel000000000000000000000000000000'),
('Julia Martins', 'julia.martins@email.com', '(41) 95544-4001', '$2y$12$exemploHashNaoUtilizavel000000000000000000000000000000');

INSERT INTO enderecos
(id_cliente, cep, logradouro, numero, complemento, bairro, cidade, estado, tipo_endereco) VALUES
(1, '20010-000', 'Rua Primeiro de Março', '100', 'Apto 302', 'Centro', 'Rio de Janeiro', 'RJ', 'Residencial'),
(2, '22040-002', 'Rua Barata Ribeiro', '250', NULL, 'Copacabana', 'Rio de Janeiro', 'RJ', 'Residencial'),
(3, '01310-100', 'Avenida Paulista', '900', 'Apto 81', 'Bela Vista', 'São Paulo', 'SP', 'Residencial'),
(4, '30130-110', 'Rua da Bahia', '500', NULL, 'Centro', 'Belo Horizonte', 'MG', 'Comercial'),
(5, '80010-000', 'Rua XV de Novembro', '75', 'Casa 2', 'Centro', 'Curitiba', 'PR', 'Residencial');

INSERT INTO categorias (nome, descricao) VALUES
('Celulares', 'Smartphones e acessórios para celular'),
('Informática', 'Notebooks, computadores e periféricos'),
('Eletrodomésticos', 'Produtos para casa e cozinha'),
('TV e Áudio', 'Televisores, caixas de som e equipamentos de áudio'),
('Games', 'Consoles, controles e jogos');

INSERT INTO produtos (id_categoria, nome, descricao, preco, estoque, marca) VALUES
(1, 'Smartphone Galaxy A55', 'Smartphone com tela AMOLED e 128 GB.', 1899.90, 18, 'Samsung'),
(2, 'Notebook IdeaPad 1', 'Notebook para estudos e tarefas do dia a dia.', 2799.00, 10, 'Lenovo'),
(3, 'Air Fryer 4L', 'Fritadeira elétrica sem óleo com capacidade de 4 litros.', 349.90, 25, 'Mondial'),
(4, 'Smart TV 50 polegadas', 'Televisor 4K com acesso a aplicativos de streaming.', 2199.00, 8, 'TCL'),
(5, 'Controle sem fio', 'Controle sem fio compatível com console da linha atual.', 299.90, 30, 'Sony');

INSERT INTO pedidos (id_cliente, id_endereco, data_pedido, status, valor_total) VALUES
(1, 1, '2026-11-20 10:15:00', 'Entregue', 1899.90),
(2, 2, '2026-11-22 14:30:00', 'Enviado', 3148.90),
(3, 3, '2026-11-25 09:20:00', 'Pago', 349.90),
(4, 4, '2026-11-28 16:45:00', 'Pendente', 2199.00),
(5, 5, '2026-12-01 11:10:00', 'Entregue', 599.80);

INSERT INTO itens_pedido (id_pedido, id_produto, quantidade, preco_unitario) VALUES
(1, 1, 1, 1899.90),
(2, 2, 1, 2799.00),
(2, 3, 1, 349.90),
(3, 3, 1, 349.90),
(4, 4, 1, 2199.00),
(5, 5, 2, 299.90);

INSERT INTO pagamentos
(id_pedido, forma_pagamento, status_pagamento, valor, data_pagamento, codigo_transacao) VALUES
(1, 'Pix', 'Aprovado', 1899.90, '2026-11-20 10:17:00', 'TXN-2026-0001'),
(2, 'Cartao de credito', 'Aprovado', 3148.90, '2026-11-22 14:35:00', 'TXN-2026-0002'),
(3, 'Pix', 'Aprovado', 349.90, '2026-11-25 09:22:00', 'TXN-2026-0003'),
(4, 'Boleto', 'Aguardando', 2199.00, NULL, 'TXN-2026-0004'),
(5, 'Cartao de debito', 'Aprovado', 599.80, '2026-12-01 11:12:00', 'TXN-2026-0005');

INSERT INTO avaliacoes (id_cliente, id_produto, nota, comentario, data_avaliacao) VALUES
(1, 1, 5, 'Produto muito bom e chegou dentro do prazo.', '2026-11-27 13:00:00'),
(2, 2, 4, 'Atendeu bem às minhas necessidades.', '2026-11-29 15:30:00'),
(3, 3, 5, 'Fácil de usar e simples de limpar.', '2026-11-30 10:00:00'),
(4, 4, 4, 'Boa qualidade de imagem.', '2026-12-02 18:20:00'),
(5, 5, 5, 'Funcionou perfeitamente.', '2026-12-03 12:10:00');

-- =========================================================
-- CONSULTAS SQL (SELECT)
-- =========================================================

-- 1. Lista os pedidos com o nome do cliente.
SELECT p.id_pedido, c.nome AS cliente, p.data_pedido, p.status, p.valor_total
FROM pedidos p
INNER JOIN clientes c ON c.id_cliente = p.id_cliente
ORDER BY p.data_pedido DESC;

-- 2. Mostra quanto cada cliente já gastou em pedidos não cancelados.
SELECT c.nome, SUM(p.valor_total) AS total_gasto
FROM clientes c
INNER JOIN pedidos p ON p.id_cliente = c.id_cliente
WHERE p.status <> 'Cancelado'
GROUP BY c.id_cliente, c.nome
ORDER BY total_gasto DESC;

-- 3. Mostra as categorias que possuem mais de um produto cadastrado.
SELECT cat.nome AS categoria, COUNT(pr.id_produto) AS quantidade_produtos
FROM categorias cat
LEFT JOIN produtos pr ON pr.id_categoria = cat.id_categoria
GROUP BY cat.id_categoria, cat.nome
HAVING COUNT(pr.id_produto) > 0
ORDER BY quantidade_produtos DESC;

-- 4. Lista os produtos com estoque baixo (até 10 unidades).
SELECT nome, estoque, preco
FROM produtos
WHERE estoque <= 10
ORDER BY estoque ASC, nome ASC;

-- 5. Calcula a média das notas recebidas por produto.
SELECT pr.nome AS produto, AVG(av.nota) AS media_avaliacao,
       COUNT(av.id_avaliacao) AS total_avaliacoes
FROM produtos pr
INNER JOIN avaliacoes av ON av.id_produto = pr.id_produto
GROUP BY pr.id_produto, pr.nome
ORDER BY media_avaliacao DESC;

-- 6. Exibe os itens de cada pedido e o subtotal de cada item.
SELECT p.id_pedido, pr.nome AS produto, ip.quantidade,
       ip.preco_unitario, (ip.quantidade * ip.preco_unitario) AS subtotal
FROM itens_pedido ip
INNER JOIN pedidos p ON p.id_pedido = ip.id_pedido
INNER JOIN produtos pr ON pr.id_produto = ip.id_produto
ORDER BY p.id_pedido, pr.nome;

CREATE VIEW vw_resumo_pedidos_clientes AS
SELECT
    c.id_cliente,
    c.nome AS cliente,
    c.email,
    COUNT(DISTINCT p.id_pedido) AS quantidade_pedidos,
    COALESCE(SUM(CASE WHEN p.status <> 'Cancelado' THEN p.valor_total ELSE 0 END), 0) AS valor_em_compras,
    MAX(p.data_pedido) AS data_ultimo_pedido
FROM clientes c
LEFT JOIN pedidos p ON p.id_cliente = c.id_cliente
GROUP BY c.id_cliente, c.nome, c.email;

SELECT * FROM vw_resumo_pedidos_clientes
ORDER BY valor_em_compras DESC;
