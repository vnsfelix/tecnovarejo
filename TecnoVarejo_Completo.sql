CREATE DATABASE tecnovarejo_projeto CHARACTER SET utf8mb4;
USE tecnovarejo_projeto;
CREATE TABLE cliente (
 id_cliente INT AUTO_INCREMENT PRIMARY KEY, nome VARCHAR(120) NOT NULL,
 cpf_cnpj VARCHAR(18) NOT NULL UNIQUE, email VARCHAR(150) UNIQUE,
 telefone VARCHAR(20) NOT NULL, numero VARCHAR(15), complemento VARCHAR(60), cidade VARCHAR(80), cep VARCHAR(9)
) ENGINE=InnoDB;
CREATE TABLE fornecedor (
 id_fornecedor INT AUTO_INCREMENT PRIMARY KEY, nome_fantasia VARCHAR(150), cnpj VARCHAR(18) NOT NULL UNIQUE,
 contato_nome VARCHAR(120), email VARCHAR(150) UNIQUE, telefone VARCHAR(20) NOT NULL, endereco VARCHAR(180)
) ENGINE=InnoDB;
CREATE TABLE categoria (
 id_categoria INT AUTO_INCREMENT PRIMARY KEY, nome VARCHAR(80) NOT NULL UNIQUE,
 descricao VARCHAR(250), situacao VARCHAR(15) NOT NULL DEFAULT 'Ativa'
) ENGINE=InnoDB;
CREATE TABLE produto (
 id_produto INT AUTO_INCREMENT PRIMARY KEY, sku VARCHAR(30) NOT NULL UNIQUE, nome VARCHAR(150) NOT NULL,
 descricao TEXT, marca VARCHAR(80), preco_venda DECIMAL(10,2) NOT NULL CHECK (preco_venda >= 0),
 custo_unitario DECIMAL(10,2) CHECK (custo_unitario >= 0), id_categoria INT NOT NULL, id_fornecedor INT NOT NULL,
 situacao VARCHAR(15) NOT NULL DEFAULT 'Ativo',
 FOREIGN KEY (id_categoria) REFERENCES categoria(id_categoria), FOREIGN KEY (id_fornecedor) REFERENCES fornecedor(id_fornecedor)
) ENGINE=InnoDB;
CREATE TABLE estoque (
 id_estoque INT AUTO_INCREMENT PRIMARY KEY, id_produto INT NOT NULL UNIQUE,
 quantidade_atual INT NOT NULL CHECK (quantidade_atual >= 0), localizacao VARCHAR(60),
 FOREIGN KEY (id_produto) REFERENCES produto(id_produto)
) ENGINE=InnoDB;
CREATE TABLE vendedor (
 id_vendedor INT AUTO_INCREMENT PRIMARY KEY, nome VARCHAR(120) NOT NULL, cpf VARCHAR(14) NOT NULL UNIQUE,
 email VARCHAR(150) UNIQUE, telefone VARCHAR(20), data_admissao DATE
) ENGINE=InnoDB;
CREATE TABLE usuario (
 id_usuario INT AUTO_INCREMENT PRIMARY KEY, nome VARCHAR(120) NOT NULL, login VARCHAR(60) NOT NULL UNIQUE,
 email VARCHAR(150) NOT NULL UNIQUE, senha_hash VARCHAR(255) NOT NULL,
 perfil VARCHAR(25) NOT NULL, situacao VARCHAR(15) NOT NULL DEFAULT 'Ativo'
) ENGINE=InnoDB;
CREATE TABLE pedido (
 id_pedido INT AUTO_INCREMENT PRIMARY KEY, data_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 id_cliente INT NOT NULL, id_vendedor INT, id_usuario_criacao INT NOT NULL,
 status_pedido VARCHAR(20) NOT NULL DEFAULT 'Aberto', valor_produtos DECIMAL(10,2) NOT NULL DEFAULT 0,
 valor_desconto DECIMAL(10,2) NOT NULL DEFAULT 0, valor_frete DECIMAL(10,2) NOT NULL DEFAULT 0,
 valor_total DECIMAL(10,2) NOT NULL DEFAULT 0, observacao TEXT,
 FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente), FOREIGN KEY (id_vendedor) REFERENCES vendedor(id_vendedor),
 FOREIGN KEY (id_usuario_criacao) REFERENCES usuario(id_usuario),
 CHECK (valor_produtos >= 0 AND valor_desconto >= 0 AND valor_frete >= 0 AND valor_total >= 0)
) ENGINE=InnoDB;
CREATE TABLE item_pedido (
 id_item_pedido INT AUTO_INCREMENT PRIMARY KEY, id_pedido INT NOT NULL, id_produto INT NOT NULL,
 quantidade INT NOT NULL CHECK (quantidade > 0),
 -- A trigger preenche o preco e o subtotal nas novas vendas.
 preco_unitario DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (preco_unitario >= 0),
 desconto_item DECIMAL(10,2) NOT NULL DEFAULT 0, subtotal DECIMAL(10,2) NOT NULL DEFAULT 0,
 CHECK (desconto_item >= 0 AND desconto_item <= quantidade * preco_unitario),
 CHECK (subtotal = quantidade * preco_unitario - desconto_item),
 FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido), FOREIGN KEY (id_produto) REFERENCES produto(id_produto)
) ENGINE=InnoDB;
CREATE TABLE pagamento (
 id_pagamento INT AUTO_INCREMENT PRIMARY KEY, id_pedido INT NOT NULL, data_pagamento DATETIME,
 valor DECIMAL(10,2) NOT NULL CHECK (valor > 0), metodo VARCHAR(25) NOT NULL,
 status_pagamento VARCHAR(20) NOT NULL, parcelas TINYINT CHECK (parcelas > 0),
 FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido)
) ENGINE=InnoDB;

-- 02_dados_teste.sql
USE tecnovarejo_projeto;
-- Dados ficticios para teste
INSERT INTO cliente (nome,cpf_cnpj,email,telefone,cidade) VALUES
('Cliente Ana','TESTE-C001','ana@example.invalid','000000001','Guarulhos'),('Cliente Bruno','TESTE-C002','bruno@example.invalid','000000002','Guarulhos'),('Cliente Carla','TESTE-C003',NULL,'000000003','Sao Paulo'),('Cliente Diego','TESTE-C004','diego@example.invalid','000000004','Sao Paulo');
INSERT INTO fornecedor (nome_fantasia,cnpj,email,telefone) VALUES
('Fornecedor Alfa','TESTE-F001','alfa@example.invalid','000000011'),('Fornecedor Beta','TESTE-F002','beta@example.invalid','000000012'),('Fornecedor Gama','TESTE-F003','gama@example.invalid','000000013');
INSERT INTO categoria (nome,descricao) VALUES ('Perifericos','Acessorios de computador'),('Hardware','Componentes'),('Monitores','Telas'),('Redes','Conectividade');
INSERT INTO produto (sku,nome,preco_venda,custo_unitario,id_categoria,id_fornecedor) VALUES
('TV001','Mouse',120,70,1,1),('TV002','Teclado',250,150,1,1),('TV003','Headset',180,100,1,2),('TV004','SSD',350,220,2,2),('TV005','Memoria RAM',300,190,2,2),('TV006','Monitor',900,600,3,3),('TV007','Roteador',200,120,4,3),('TV008','Mousepad',80,40,1,1);
INSERT INTO estoque (id_produto,quantidade_atual,localizacao) VALUES (1,20,'A1'),(2,12,'A2'),(3,8,'A3'),(4,15,'B1'),(5,10,'B2'),(6,4,'C1'),(7,0,'D1'),(8,30,'A4');
INSERT INTO vendedor (nome,cpf,email,data_admissao) VALUES ('Vendedor A','TESTE-V001','va@example.invalid','2026-01-10'),('Vendedor B','TESTE-V002','vb@example.invalid','2026-02-01');
INSERT INTO usuario (nome,login,email,senha_hash,perfil) VALUES ('Admin teste','admin_teste','admin@example.invalid','SEM_AUTENTICACAO_DEMO','Administrador'),('Vendedor teste','vendedor_teste','vendedor@example.invalid','SEM_AUTENTICACAO_DEMO','Vendedor');
INSERT INTO pedido (data_pedido,id_cliente,id_vendedor,id_usuario_criacao,status_pedido,valor_produtos,valor_total) VALUES
('2026-11-01 10:00:00',1,1,2,'Pago',490,490),('2026-11-02 11:00:00',2,2,2,'Pago',350,350),('2026-11-03 14:00:00',1,1,2,'Pago',900,900),('2026-11-04 15:00:00',3,NULL,1,'Aberto',80,80);
INSERT INTO item_pedido (id_pedido,id_produto,quantidade,preco_unitario,subtotal) VALUES (1,1,2,120,240),(1,2,1,250,250),(2,4,1,350,350),(3,6,1,900,900),(4,8,1,80,80);
INSERT INTO pagamento (id_pedido,data_pagamento,valor,metodo,status_pagamento,parcelas) VALUES (1,'2026-11-01 10:01:00',290,'Pix','Aprovado',1),(1,'2026-11-01 10:02:00',200,'Cartao','Aprovado',2),(2,'2026-11-02 11:01:00',350,'Pix','Aprovado',1),(3,'2026-11-03 14:01:00',900,'Cartao','Aprovado',3),(4,NULL,80,'Boleto','Pendente',1);
-- Estoque inicial representa o saldo atual apos os pedidos historicos.

-- 03_consultas_basicas.sql
USE tecnovarejo_projeto;
-- Cadastros e pedidos
SELECT * FROM cliente;
SELECT * FROM fornecedor;
SELECT * FROM produto;
SELECT * FROM pedido;
-- Produtos dentro de uma faixa de preco e ativos
SELECT nome, preco_venda FROM produto WHERE preco_venda BETWEEN 100 AND 400 AND situacao = 'Ativo' ORDER BY preco_venda DESC;
-- Busca por nome e contatos ausentes
SELECT nome FROM produto WHERE nome LIKE '%Mouse%';
SELECT nome FROM cliente WHERE email IS NULL;
-- Simulacao de desconto, sem alterar dados
SELECT nome, ROUND(preco_venda * 0.90,2) AS preco_com_desconto FROM produto;
SELECT UPPER(nome) AS cliente, CONCAT(nome,' - ',cidade) AS identificacao FROM cliente;
SELECT id_pedido, DATE_FORMAT(data_pedido,'%d/%m/%Y') AS data_formatada FROM pedido;
-- Demonstracao de INSERT, UPDATE e DELETE: veja o bloco comentado T02 no script 10.

-- 04_agregacoes.sql
USE tecnovarejo_projeto;
-- Quantos clientes existem?
SELECT COUNT(*) AS total_clientes FROM cliente;
-- Quanto foi efetivamente recebido?
SELECT SUM(valor) AS total_recebido FROM pagamento WHERE status_pagamento = 'Aprovado';
-- Faixa e media dos precos
SELECT ROUND(AVG(preco_venda),2) AS media, MIN(preco_venda) AS menor, MAX(preco_venda) AS maior FROM produto;
-- Quantos produtos por categoria?
SELECT id_categoria, COUNT(*) AS quantidade FROM produto GROUP BY id_categoria;
-- Categorias com mais de um produto
SELECT id_categoria, COUNT(*) AS quantidade FROM produto GROUP BY id_categoria HAVING COUNT(*) > 1;
-- Recebimentos por mes
SELECT YEAR(data_pagamento) AS ano, MONTH(data_pagamento) AS mes, SUM(valor) AS total FROM pagamento WHERE status_pagamento='Aprovado' GROUP BY YEAR(data_pagamento), MONTH(data_pagamento);

-- 05_consultas_avancadas.sql
USE tecnovarejo_projeto;
-- 1. Identificar cliente e vendedor de cada pedido
SELECT p.id_pedido,c.nome AS cliente,v.nome AS vendedor FROM pedido p INNER JOIN cliente c ON p.id_cliente=c.id_cliente LEFT JOIN vendedor v ON p.id_vendedor=v.id_vendedor;
-- 2. Clientes sem nenhum pedido
SELECT c.nome FROM cliente c LEFT JOIN pedido p ON c.id_cliente=p.id_cliente WHERE p.id_pedido IS NULL;
-- 3. Todos os fornecedores, inclusive sem produtos
SELECT f.nome_fantasia,p.nome AS produto FROM produto p RIGHT JOIN fornecedor f ON p.id_fornecedor=f.id_fornecedor;
-- 4. Lista unificada de emails de contato, sem duplicidades
SELECT email FROM cliente WHERE email IS NOT NULL UNION SELECT email FROM fornecedor WHERE email IS NOT NULL;
-- 5. Produtos em categorias com mais de um produto
SELECT nome,preco_venda FROM produto WHERE id_categoria IN (SELECT id_categoria FROM produto GROUP BY id_categoria HAVING COUNT(*)>1);
-- 6. Clientes que ja fizeram pedidos
SELECT c.nome FROM cliente c WHERE EXISTS (SELECT 1 FROM pedido p WHERE p.id_cliente=c.id_cliente);
-- 7. Produtos ausentes de todos os itens de pedido
SELECT p.nome FROM produto p WHERE NOT EXISTS (SELECT 1 FROM item_pedido i WHERE i.id_produto=p.id_produto);

-- 06_views.sql
USE tecnovarejo_projeto;
-- Catalogo com categoria
CREATE VIEW vw_produtos_categorias AS SELECT p.id_produto,p.nome AS produto,p.preco_venda,c.nome AS categoria FROM produto p INNER JOIN categoria c ON p.id_categoria=c.id_categoria;
-- Pedidos associados aos clientes
CREATE VIEW vw_pedidos_clientes AS SELECT p.id_pedido,p.data_pedido,c.nome AS cliente,p.status_pedido,p.valor_total FROM pedido p INNER JOIN cliente c ON p.id_cliente=c.id_cliente;
-- Consulte as duas views no teste T06 do script 10.

-- 07_procedure_function.sql
USE tecnovarejo_projeto;
DELIMITER //
-- Recebe ID de cliente e lista seus pedidos; rejeita ID inexistente
CREATE PROCEDURE listar_pedidos_cliente(IN p_id_cliente INT)
BEGIN
 IF p_id_cliente IS NULL OR NOT EXISTS (SELECT 1 FROM cliente WHERE id_cliente=p_id_cliente) THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Cliente inexistente';
 END IF;
 SELECT id_pedido,data_pedido,status_pedido,valor_total FROM pedido WHERE id_cliente=p_id_cliente;
END //
-- Calcula o valor bruto (quantidade x preco), antes do desconto no item.
CREATE FUNCTION calcular_subtotal(p_quantidade INT,p_preco DECIMAL(10,2))
RETURNS DECIMAL(20,2) DETERMINISTIC
BEGIN
 IF p_quantidade IS NULL OR p_preco IS NULL OR p_quantidade < 0 OR p_preco < 0 THEN
  RETURN NULL;
 END IF;
 RETURN ROUND(p_quantidade*p_preco,2);
END //
DELIMITER ;
-- Exemplos de chamada e casos-limite: T07 e T08 no script 10.

-- 08_triggers.sql
USE tecnovarejo_projeto;
DELIMITER //
-- Baixa o estoque ao inserir item e salva o preco da venda
CREATE TRIGGER trg_reservar_estoque BEFORE INSERT ON item_pedido FOR EACH ROW
BEGIN
 DECLARE v_preco DECIMAL(10,2);
 IF NOT EXISTS (SELECT 1 FROM pedido WHERE id_pedido=NEW.id_pedido AND status_pedido='Aberto') THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Pedido inexistente ou nao aberto';
 END IF;
 IF NEW.quantidade IS NULL OR NEW.quantidade <= 0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Quantidade invalida';
 END IF;
 IF NOT EXISTS (SELECT 1 FROM estoque WHERE id_produto=NEW.id_produto AND quantidade_atual>=NEW.quantidade) THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Estoque insuficiente ou inexistente';
 END IF;
 SELECT preco_venda INTO v_preco FROM produto WHERE id_produto=NEW.id_produto;
 SET NEW.preco_unitario=v_preco;
 SET NEW.subtotal=NEW.quantidade*v_preco-NEW.desconto_item;

 -- O CHECK do estoque tambem impede saldo negativo no UPDATE efetivo.
 UPDATE estoque SET quantidade_atual=quantidade_atual-NEW.quantidade
 WHERE id_produto=NEW.id_produto;
END //
-- Atualiza os totais do pedido apos a inclusao do item.
CREATE TRIGGER trg_total_pedido AFTER INSERT ON item_pedido FOR EACH ROW
BEGIN
 UPDATE pedido SET valor_total=valor_produtos+NEW.subtotal-valor_desconto+valor_frete,
 valor_produtos=valor_produtos+NEW.subtotal WHERE id_pedido=NEW.id_pedido;
END //
DELIMITER ;
-- Teste da trigger esta no T09 do script 10