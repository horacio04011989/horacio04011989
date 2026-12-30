-- Arquivo de script para criar o banco de dados da plataforma de e-commerce "Hofen Business".
-- Este script inclui a criação das tabelas, chaves primárias e chaves estrangeiras.

-- Cria o banco de dados 'hofen_business_db' se ele ainda não existir.
CREATE DATABASE IF NOT EXISTS hofen_business_db;

-- Seleciona o banco de dados para que as próximas operações sejam aplicadas a ele.
USE hofen_business_db;

-- -----------------------------------------------------
-- Tabela `Clientes`
-- Armazena dados dos usuários (clientes) da plataforma.
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Clientes (
    cliente_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    senha VARCHAR(255) NOT NULL,
    endereco TEXT
);

-- -----------------------------------------------------
-- Tabela `Produtos`
-- Armazena informações detalhadas sobre os produtos disponíveis.
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Produtos (
    produto_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(255) NOT NULL,
    descricao TEXT,
    preco DECIMAL(10, 2) NOT NULL,
    estoque INT NOT NULL
);

-- -----------------------------------------------------
-- Tabela `Pedidos`
-- Armazena os dados de cada compra realizada.
-- Possui uma chave estrangeira para a tabela `Clientes`.
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Pedidos (
    pedido_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    data_pedido DATETIME NOT NULL,
    status VARCHAR(50) NOT NULL,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id)
);

-- -----------------------------------------------------
-- Tabela `ItensPedido`
-- Tabela de junção que conecta `Pedidos` e `Produtos`.
-- Armazena quais produtos estão em cada pedido e a quantidade.
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS ItensPedido (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    pedido_id INT NOT NULL,
    produto_id INT NOT NULL,
    quantidade INT NOT NULL,
    
    FOREIGN KEY (pedido_id) REFERENCES Pedidos(pedido_id),
    FOREIGN KEY (produto_id) REFERENCES Produtos(produto_id)
);
