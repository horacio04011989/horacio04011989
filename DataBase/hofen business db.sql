-- Arquivo de script para criar o banco de dados da plataforma de e-commerce "Hofen Business".
-- Este script inclui a criação das tabelas, chaves primárias e chaves estrangeiras.

-- Cria o banco de dados 'hofen_business_db' se ele ainda não existir.
CREATE DATABASE IF NOT EXISTS hofen_business_db 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

-- Seleciona o banco de dados para que as próximas operações sejam aplicadas a ele.
USE hofen_business_db;

-- --------------------------------------------------metodosentregametodosentregametodosentregaprodutosprodutospedidos---
-- Tabela para armazenar províncias/distritos
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Provincias (
    provincia_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    codigo VARCHAR(10) NOT NULL UNIQUE
);

-- -----------------------------------------------------
-- Tabela para armazenar cidades/distritos
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Cidades (
    cidade_id INT AUTO_INCREMENT PRIMARY KEY,
    provincia_id INT NOT NULL,
    nome VARCHAR(100) NOT NULL,
    codigo_postal VARCHAR(20),
    
    FOREIGN KEY (provincia_id) REFERENCES Provincias(provincia_id),
    UNIQUE KEY uk_cidade_provincia (provincia_id, nome)
);

-- -----------------------------------------------------
-- Tabela para armazenar bairros
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Bairros (
    bairro_id INT AUTO_INCREMENT PRIMARY KEY,
    cidade_id INT NOT NULL,
    nome VARCHAR(100) NOT NULL,
    
    FOREIGN KEY (cidade_id) REFERENCES Cidades(cidade_id),
    UNIQUE KEY uk_bairro_cidade (cidade_id, nome)
);

-- -----------------------------------------------------
-- Tabela `Clientes` - PERFIL SEGURO COMPLETO
-- Armazena dados completos dos usuários (clientes) da plataforma.
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Clientes (
    cliente_id INT AUTO_INCREMENT PRIMARY KEY,
    -- Informações Pessoais
    nome_completo VARCHAR(255) NOT NULL,
    data_nascimento DATE NOT NULL,
    genero ENUM('Masculino', 'Feminino', 'Outro', 'Prefiro não informar') NOT NULL,
    documento_identificacao VARCHAR(50) NOT NULL UNIQUE,
    tipo_documento ENUM('BI', 'Passaporte', 'Carta de Condução', 'Outro') NOT NULL,
    
    -- Informações de Contacto
    email_principal VARCHAR(255) NOT NULL UNIQUE,
    email_alternativo VARCHAR(255),
    telefone_principal VARCHAR(20) NOT NULL,
    telefone_alternativo VARCHAR(20),
    
    -- Endereço Completo
    provincia_id INT NOT NULL,
    cidade_id INT NOT NULL,
    bairro_id INT NOT NULL,
    avenida VARCHAR(150),
    rua VARCHAR(150),
    numero_casa VARCHAR(50),
    complemento TEXT,
    codigo_postal VARCHAR(20),
    
    -- Informações de Segurança
    senha_hash VARCHAR(255) NOT NULL,
    salt VARCHAR(32) NOT NULL,
    pin_seguranca VARCHAR(6),
    pergunta_seguranca TEXT NOT NULL,
    resposta_seguranca_hash VARCHAR(255) NOT NULL,
    
    -- Preferências da Conta
    receber_notificacoes_email BOOLEAN DEFAULT true,
    receber_notificacoes_sms BOOLEAN DEFAULT false,
    autenticacao_2fatores BOOLEAN DEFAULT false,
    receber_ofertas_promocionais BOOLEAN DEFAULT true,
    aceitou_termos_condicoes BOOLEAN DEFAULT false,
    data_aceitacao_termos DATETIME,
    
    -- Status da conta
    conta_verificada BOOLEAN DEFAULT false,
    data_verificacao DATETIME,
    conta_ativa BOOLEAN DEFAULT true,
    
    -- Timestamps
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    ultimo_login DATETIME,
    
    -- Chaves estrangeiras para endereço
    FOREIGN KEY (provincia_id) REFERENCES Provincias(provincia_id),
    FOREIGN KEY (cidade_id) REFERENCES Cidades(cidade_id),
    FOREIGN KEY (bairro_id) REFERENCES Bairros(bairro_id),
    
    -- Índices
    INDEX idx_email (email_principal),
    INDEX idx_telefone (telefone_principal),
    INDEX idx_documento (documento_identificacao),
    INDEX idx_nome (nome_completo),
    INDEX idx_data_nascimento (data_nascimento),
    INDEX idx_status_conta (conta_ativa, conta_verificada)
);

-- -----------------------------------------------------
-- Tabela `CategoriasLojas`
-- Categorias das lojas disponíveis na plataforma
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS CategoriasLojas (
    categoria_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    descricao TEXT,
    icone VARCHAR(100),
    ordem_exibicao INT DEFAULT 0,
    ativa BOOLEAN DEFAULT true,
    quantidade_lojas INT DEFAULT 0,
    
    INDEX idx_ordem (ordem_exibicao),
    INDEX idx_ativa (ativa)
);

-- -----------------------------------------------------
-- Tabela `Lojas`
-- Armazena informações das lojas parceiras
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Lojas (
    loja_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(255) NOT NULL,
    descricao TEXT,
    categoria_id INT NOT NULL,
    proprietario_id INT NOT NULL,
    
    -- Contacto da Loja
    email VARCHAR(255) NOT NULL,
    telefone VARCHAR(20) NOT NULL,
    whatsapp VARCHAR(20),
    website VARCHAR(255),
    
    -- Endereço Físico da Loja
    provincia_id INT NOT NULL,
    cidade_id INT NOT NULL,
    bairro_id INT NOT NULL,
    avenida VARCHAR(150),
    rua VARCHAR(150),
    numero VARCHAR(50),
    complemento TEXT,
    codigo_postal VARCHAR(20),
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    
    -- Informações de Registo
    nif VARCHAR(50) UNIQUE,
    alvara_funcionamento VARCHAR(100),
    data_registo TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_aprovacao DATETIME,
    aprovada_por INT,
    
    -- Status
    ativa BOOLEAN DEFAULT false,
    motivo_inativacao TEXT,
    
    -- Avaliação
    classificacao_media DECIMAL(3,2) DEFAULT 0,
    total_avaliacoes INT DEFAULT 0,
    
    -- Configurações
    tempo_medio_preparacao INT, -- em minutos
    taxa_entrega_base DECIMAL(10, 2) DEFAULT 0,
    pedido_minimo DECIMAL(10, 2) DEFAULT 0,
    
    -- Estatísticas de vendas (adicionadas para compatibilidade com triggers)
    total_vendas INT DEFAULT 0,
    total_faturado DECIMAL(15, 2) DEFAULT 0,
    total_produtos INT DEFAULT 0,
    total_pedidos_30dias INT DEFAULT 0,
    total_faturado_30dias DECIMAL(15, 2) DEFAULT 0,
    
    -- Horário de funcionamento (alterado de JSON para TEXT)
    horario_funcionamento TEXT,
    
    -- Redes sociais (alterado de JSON para TEXT)
    redes_sociais TEXT,
    
    FOREIGN KEY (categoria_id) REFERENCES CategoriasLojas(categoria_id),
    FOREIGN KEY (proprietario_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (provincia_id) REFERENCES Provincias(provincia_id),
    FOREIGN KEY (cidade_id) REFERENCES Cidades(cidade_id),
    FOREIGN KEY (bairro_id) REFERENCES Bairros(bairro_id),
    FOREIGN KEY (aprovada_por) REFERENCES Clientes(cliente_id),
    
    INDEX idx_categoria (categoria_id),
    INDEX idx_status (ativa, aprovada_por),
    INDEX idx_localizacao (provincia_id, cidade_id),
    INDEX idx_classificacao (classificacao_media),
    INDEX idx_coordenadas (latitude, longitude)
);

-- -----------------------------------------------------
-- Tabela `CategoriasProdutos`
-- Categorias de produtos
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS CategoriasProdutos (
    categoria_produto_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    descricao TEXT,
    categoria_pai_id INT,
    icone VARCHAR(100),
    ordem_exibicao INT DEFAULT 0,
    ativa BOOLEAN DEFAULT true,
    
    FOREIGN KEY (categoria_pai_id) REFERENCES CategoriasProdutos(categoria_produto_id),
    
    INDEX idx_ordem (ordem_exibicao),
    INDEX idx_ativa (ativa)
);

-- -----------------------------------------------------
-- Tabela `Produtos`
-- Armazena informações detalhadas sobre os produtos disponíveis.
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Produtos (
    produto_id INT AUTO_INCREMENT PRIMARY KEY,
    loja_id INT NOT NULL,
    nome VARCHAR(255) NOT NULL,
    descricao TEXT,
    preco DECIMAL(10, 2) NOT NULL,
    preco_original DECIMAL(10, 2),
    custo DECIMAL(10, 2),
    estoque INT NOT NULL DEFAULT 0,
    estoque_minimo INT DEFAULT 0,
    sku VARCHAR(100) NOT NULL,
    categoria_produto_id INT NOT NULL,
    marca VARCHAR(100),
    
    -- Imagens (será armazenado o caminho para as imagens)
    imagem_principal VARCHAR(255),
    imagens_adicionais TEXT, -- Alterado de JSON para TEXT
    
    -- Especificações (alterado de JSON para TEXT)
    especificacoes_tecnicas TEXT,
    atributos TEXT, -- Cor, tamanho, etc. Alterado de JSON para TEXT
    
    -- Dimensões e peso
    peso DECIMAL(8, 2), -- em kg
    altura DECIMAL(8, 2), -- em cm
    largura DECIMAL(8, 2), -- em cm
    comprimento DECIMAL(8, 2), -- em cm
    
    -- Status
    disponivel BOOLEAN DEFAULT true,
    em_destaque BOOLEAN DEFAULT false,
    em_promocao BOOLEAN DEFAULT false,
    permite_entrega BOOLEAN DEFAULT true,
    
    -- Estatísticas
    visualizacoes INT DEFAULT 0,
    vendas INT DEFAULT 0,
    
    -- Timestamps
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    data_publicacao DATETIME,
    
    FOREIGN KEY (loja_id) REFERENCES Lojas(loja_id),
    FOREIGN KEY (categoria_produto_id) REFERENCES CategoriasProdutos(categoria_produto_id),
    
    UNIQUE KEY uk_loja_sku (loja_id, sku),
    INDEX idx_loja (loja_id),
    INDEX idx_categoria (categoria_produto_id),
    INDEX idx_preco (preco),
    INDEX idx_sku (sku),
    INDEX idx_disponivel (disponivel),
    INDEX idx_destaque (em_destaque),
    INDEX idx_nome (nome),
    FULLTEXT INDEX idx_nome_descricao (nome, descricao)
);

-- -----------------------------------------------------
-- Tabela `VariacoesProduto`
-- Variações de produtos (tamanho, cor, etc.)
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS VariacoesProduto (
    variacao_id INT AUTO_INCREMENT PRIMARY KEY,
    produto_id INT NOT NULL,
    nome_variacao VARCHAR(100) NOT NULL, -- Ex: "Tamanho", "Cor"
    valor_variacao VARCHAR(100) NOT NULL, -- Ex: "P", "M", "Azul", "Vermelho"
    sku VARCHAR(100),
    preco_adicional DECIMAL(10, 2) DEFAULT 0,
    estoque INT DEFAULT 0,
    imagem_variacao VARCHAR(255),
    
    FOREIGN KEY (produto_id) REFERENCES Produtos(produto_id),
    
    INDEX idx_produto (produto_id),
    UNIQUE INDEX uk_produto_variacao (produto_id, nome_variacao, valor_variacao)
);

-- -----------------------------------------------------
-- Tabela `CategoriasServicos`
-- Categorias de serviços disponíveis
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS CategoriasServicos (
    categoria_servico_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    descricao TEXT,
    icone VARCHAR(100),
    ordem_exibicao INT DEFAULT 0,
    ativa BOOLEAN DEFAULT true,
    
    INDEX idx_ordem (ordem_exibicao),
    INDEX idx_ativa (ativa)
);

-- -----------------------------------------------------
-- Tabela `Servicos`
-- Armazena informações sobre serviços oferecidos
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Servicos (
    servico_id INT AUTO_INCREMENT PRIMARY KEY,
    categoria_servico_id INT NOT NULL,
    prestador_id INT NOT NULL,
    titulo VARCHAR(255) NOT NULL,
    descricao TEXT NOT NULL,
    preco_hora DECIMAL(10, 2),
    preco_fixo DECIMAL(10, 2),
    duracao_estimada INT, -- em minutos
    unidade_duracao ENUM('minutos', 'horas', 'dias') DEFAULT 'minutos',
    
    -- Área de Cobertura (alterado de JSON para TEXT)
    areas_cobertura TEXT,
    raio_cobertura INT, -- em km
    
    -- Qualificações
    experiencia_anos INT,
    certificacoes TEXT,
    habilidades TEXT,
    
    -- Disponibilidade (alterado de JSON para TEXT)
    disponibilidade TEXT,
    tempo_resposta INT, -- em horas
    
    -- Status
    ativo BOOLEAN DEFAULT true,
    destacado BOOLEAN DEFAULT false,
    
    -- Avaliação
    classificacao_media DECIMAL(3,2) DEFAULT 0,
    total_avaliacoes INT DEFAULT 0,
    total_contratacoes INT DEFAULT 0,
    
    -- Requisitos
    requisitos_cliente TEXT,
    fornece_materiais BOOLEAN DEFAULT false,
    
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (categoria_servico_id) REFERENCES CategoriasServicos(categoria_servico_id),
    FOREIGN KEY (prestador_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_categoria (categoria_servico_id),
    INDEX idx_prestador (prestador_id),
    INDEX idx_preco (preco_fixo, preco_hora),
    INDEX idx_classificacao (classificacao_media),
    INDEX idx_ativo (ativo),
    FULLTEXT INDEX idx_titulo_descricao (titulo, descricao)
);

-- -----------------------------------------------------
-- Tabela `EspecialidadesAdvocacia`
-- Áreas de especialização em advocacia
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS EspecialidadesAdvocacia (
    especialidade_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    descricao TEXT,
    icone VARCHAR(100),
    ordem_exibicao INT DEFAULT 0,
    ativa BOOLEAN DEFAULT true,
    
    INDEX idx_ordem (ordem_exibicao),
    INDEX idx_ativa (ativa)
);

-- -----------------------------------------------------
-- Tabela `Advogados`
-- Cadastro de advogados e suas especialidades
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Advogados (
    advogado_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL UNIQUE,
    oab_numero VARCHAR(50) NOT NULL UNIQUE,
    oab_uf VARCHAR(2) NOT NULL,
    experiencia_anos INT,
    especialidade_principal_id INT,
    
    -- Áreas de Atuação (alterado de JSON para TEXT)
    areas_atuacao TEXT,
    
    -- Informações Profissionais
    formacao_academica TEXT,
    especializacoes TEXT,
    universidade VARCHAR(255),
    ano_formatura YEAR,
    
    -- Idiomas (alterado de JSON para TEXT)
    idiomas TEXT,
    
    -- Contacto Profissional
    escritorio_nome VARCHAR(255),
    escritorio_endereco TEXT,
    telefone_escritorio VARCHAR(20),
    email_profissional VARCHAR(255),
    website VARCHAR(255),
    
    -- Honorários
    valor_consulta DECIMAL(10, 2),
    aceita_planos BOOLEAN DEFAULT false,
    
    -- Formas de pagamento (alterado de JSON para TEXT)
    formas_pagamento TEXT,
    
    -- Disponibilidade (alterado de JSON para TEXT)
    disponibilidade TEXT,
    
    -- Status
    verificado BOOLEAN DEFAULT false,
    ativo BOOLEAN DEFAULT true,
    
    -- Avaliação
    classificacao_media DECIMAL(3,2) DEFAULT 0,
    total_avaliacoes INT DEFAULT 0,
    total_consultas INT DEFAULT 0,
    
    -- Estatísticas
    casos_resolvidos INT DEFAULT 0,
    tempo_resposta INT, -- em horas
    
    data_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_verificacao DATETIME,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (especialidade_principal_id) REFERENCES EspecialidadesAdvocacia(especialidade_id),
    
    INDEX idx_especialidade (especialidade_principal_id),
    INDEX idx_oab (oab_numero, oab_uf),
    INDEX idx_verificado (verificado, ativo),
    INDEX idx_classificacao (classificacao_media),
    INDEX idx_experiencia (experiencia_anos)
);

-- -----------------------------------------------------
-- Tabela `MetodosEntrega`
-- Métodos de entrega disponíveis
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS MetodosEntrega (
    metodo_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    descricao TEXT,
    prazo_entrega_min INT, -- em dias
    prazo_entrega_max INT, -- em dias
    custo DECIMAL(10, 2) NOT NULL,
    custo_gratuito_acima DECIMAL(10, 2),
    ativo BOOLEAN DEFAULT true,
    
    -- Regiões atendidas (alterado de JSON para TEXT)
    regioes_atendidas TEXT,
    restricoes_peso DECIMAL(8, 2), -- em kg
    
    -- Restrições de dimensões (alterado de JSON para TEXT)
    restricoes_dimensoes TEXT,
    
    INDEX idx_ativo (ativo),
    INDEX idx_custo (custo)
);

-- -----------------------------------------------------
-- Tabela `MetodosPagamento`
-- Métodos de pagamento disponíveis
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS MetodosPagamento (
    metodo_pagamento_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    descricao TEXT,
    tipo ENUM('cartao', 'digital', 'transferencia', 'dinheiro') NOT NULL,
    ativo BOOLEAN DEFAULT true,
    
    -- Taxas (alterado de JSON para TEXT)
    taxas TEXT,
    
    -- Configurações (alterado de JSON para TEXT)
    configuracoes TEXT,
    ordem_exibicao INT DEFAULT 0,
    
    INDEX idx_ativo (ativo),
    INDEX idx_tipo (tipo),
    INDEX idx_ordem (ordem_exibicao)
);

-- -----------------------------------------------------
-- Tabela `Pedidos`
-- Armazena os dados de cada compra realizada.
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Pedidos (
    pedido_id INT AUTO_INCREMENT PRIMARY KEY,
    codigo_pedido VARCHAR(20) NOT NULL UNIQUE,
    cliente_id INT NOT NULL,
    loja_id INT NOT NULL,
    
    -- Status do pedido
    status ENUM('pendente', 'confirmado', 'preparando', 'pronto', 'em_entrega', 'entregue', 'cancelado', 'reembolsado') NOT NULL DEFAULT 'pendente',
    data_pedido DATETIME NOT NULL,
    data_status DATETIME,
    
    -- Valores
    subtotal DECIMAL(12, 2) NOT NULL,
    taxa_entrega DECIMAL(10, 2) DEFAULT 0,
    desconto DECIMAL(10, 2) DEFAULT 0,
    total DECIMAL(12, 2) NOT NULL,
    
    -- Informações de Entrega
    tipo_entrega ENUM('entrega', 'retirada') NOT NULL,
    metodo_entrega_id INT,
    
    -- Endereço de entrega (alterado de JSON para TEXT)
    endereco_entrega TEXT,
    data_estimada_entrega DATETIME,
    data_entrega DATETIME,
    
    -- Informações de Retirada
    data_estimada_retirada DATETIME,
    data_retirada DATETIME,
    
    -- Informações de Pagamento
    metodo_pagamento_id INT,
    status_pagamento ENUM('pendente', 'processando', 'aprovado', 'falhou', 'reembolsado', 'estornado') DEFAULT 'pendente',
    data_pagamento DATETIME,
    id_transacao VARCHAR(255),
    
    -- Dados de pagamento (alterado de JSON para TEXT)
    dados_pagamento TEXT,
    
    -- Observações
    observacoes_cliente TEXT,
    observacoes_loja TEXT,
    
    -- Avaliação
    avaliacao INT CHECK (avaliacao BETWEEN 1 AND 5),
    comentario_avaliacao TEXT,
    data_avaliacao DATETIME,
    
    -- Timestamps
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (loja_id) REFERENCES Lojas(loja_id),
    FOREIGN KEY (metodo_entrega_id) REFERENCES MetodosEntrega(metodo_id),
    FOREIGN KEY (metodo_pagamento_id) REFERENCES MetodosPagamento(metodo_pagamento_id),
    
    INDEX idx_cliente (cliente_id),
    INDEX idx_loja (loja_id),
    INDEX idx_status (status),
    INDEX idx_data (data_pedido),
    INDEX idx_codigo (codigo_pedido),
    INDEX idx_status_pagamento (status_pagamento)
);

-- -----------------------------------------------------
-- Tabela `ItensPedido`
-- Tabela de junção que conecta `Pedidos` e `Produtos`.
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS ItensPedido (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    pedido_id INT NOT NULL,
    produto_id INT NOT NULL,
    variacao_id INT,
    quantidade INT NOT NULL CHECK (quantidade > 0),
    preco_unitario DECIMAL(10, 2) NOT NULL,
    desconto_unitario DECIMAL(10, 2) DEFAULT 0,
    subtotal DECIMAL(12, 2) NOT NULL,
    observacoes TEXT,
    
    FOREIGN KEY (pedido_id) REFERENCES Pedidos(pedido_id),
    FOREIGN KEY (produto_id) REFERENCES Produtos(produto_id),
    FOREIGN KEY (variacao_id) REFERENCES VariacoesProduto(variacao_id),
    
    INDEX idx_pedido (pedido_id),
    INDEX idx_produto (produto_id)
);

-- -----------------------------------------------------
-- Tabela `AgendamentosServicos`
-- Agendamento de serviços
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS AgendamentosServicos (
    agendamento_id INT AUTO_INCREMENT PRIMARY KEY,
    codigo_agendamento VARCHAR(20) NOT NULL UNIQUE,
    cliente_id INT NOT NULL,
    servico_id INT NOT NULL,
    prestador_id INT NOT NULL,
    
    -- Datas e horários
    data_agendamento DATETIME NOT NULL,
    duracao_estimada INT, -- em minutos
    data_conclusao DATETIME,
    
    -- Status
    status ENUM('pendente', 'confirmado', 'em_andamento', 'concluido', 'cancelado', 'reagendado') DEFAULT 'pendente',
    data_status DATETIME,
    
    -- Localização
    tipo_local ENUM('local_cliente', 'local_prestador', 'online') NOT NULL,
    
    -- Endereço de prestação (alterado de JSON para TEXT)
    endereco_prestacao TEXT,
    link_videoconferencia VARCHAR(500),
    
    -- Valores
    valor_servico DECIMAL(10, 2) NOT NULL,
    taxa_deslocamento DECIMAL(10, 2) DEFAULT 0,
    desconto DECIMAL(10, 2) DEFAULT 0,
    valor_total DECIMAL(10, 2) NOT NULL,
    
    -- Pagamento
    status_pagamento ENUM('pendente', 'processando', 'aprovado', 'falhou', 'reembolsado') DEFAULT 'pendente',
    data_pagamento DATETIME,
    
    -- Informações adicionais
    observacoes_cliente TEXT,
    observacoes_prestador TEXT,
    requisitos_especiais TEXT,
    
    -- Avaliação
    avaliacao_cliente INT CHECK (avaliacao_cliente BETWEEN 1 AND 5),
    comentario_cliente TEXT,
    avaliacao_prestador INT CHECK (avaliacao_prestador BETWEEN 1 AND 5),
    comentario_prestador TEXT,
    data_avaliacao DATETIME,
    
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (servico_id) REFERENCES Servicos(servico_id),
    FOREIGN KEY (prestador_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_cliente (cliente_id),
    INDEX idx_prestador (prestador_id),
    INDEX idx_data (data_agendamento),
    INDEX idx_status (status),
    INDEX idx_codigo (codigo_agendamento)
);

-- -----------------------------------------------------
-- Tabela `ConsultasAdvocacia`
-- Agendamento de consultas com advogados
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS ConsultasAdvocacia (
    consulta_id INT AUTO_INCREMENT PRIMARY KEY,
    codigo_consulta VARCHAR(20) NOT NULL UNIQUE,
    cliente_id INT NOT NULL,
    advogado_id INT NOT NULL,
    
    -- Datas e horários
    data_consulta DATETIME NOT NULL,
    duracao INT DEFAULT 60, -- em minutos
    data_conclusao DATETIME,
    
    -- Tipo de consulta
    tipo_consulta ENUM('presencial', 'online', 'telefonica') NOT NULL,
    
    -- Status
    status ENUM('pendente', 'confirmada', 'em_andamento', 'concluida', 'cancelada', 'reagendada') DEFAULT 'pendente',
    data_status DATETIME,
    
    -- Localização
    -- Endereço de consulta (alterado de JSON para TEXT)
    endereco_consulta TEXT,
    link_videoconferencia VARCHAR(500),
    telefone_contato VARCHAR(20),
    
    -- Valores
    valor_consulta DECIMAL(10, 2) NOT NULL,
    taxa_adicional DECIMAL(10, 2) DEFAULT 0,
    desconto DECIMAL(10, 2) DEFAULT 0,
    valor_total DECIMAL(10, 2) NOT NULL,
    
    -- Pagamento
    status_pagamento ENUM('pendente', 'processando', 'aprovado', 'falhou', 'reembolsado') DEFAULT 'pendente',
    data_pagamento DATETIME,
    
    -- Informações do caso
    descricao_caso TEXT,
    
    -- Documentos anexos (alterado de JSON para TEXT)
    documentos_anexos TEXT,
    area_direito VARCHAR(100),
    urgencia ENUM('baixa', 'media', 'alta') DEFAULT 'media',
    
    -- Resultado da consulta
    resumo_consulta TEXT,
    proximos_passos TEXT,
    data_proxima_sessao DATETIME,
    
    -- Avaliação
    avaliacao_cliente INT CHECK (avaliacao_cliente BETWEEN 1 AND 5),
    comentario_cliente TEXT,
    avaliacao_advogado INT CHECK (avaliacao_advogado BETWEEN 1 AND 5),
    comentario_advogado TEXT,
    data_avaliacao DATETIME,
    
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (advogado_id) REFERENCES Advogados(advogado_id),
    
    INDEX idx_cliente (cliente_id),
    INDEX idx_advogado (advogado_id),
    INDEX idx_data (data_consulta),
    INDEX idx_status (status),
    INDEX idx_codigo (codigo_consulta)
);

-- -----------------------------------------------------
-- Tabela `Avaliacoes`
-- Sistema de avaliações para lojas, produtos e serviços
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Avaliacoes (
    avaliacao_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    -- Pode avaliar diferentes tipos de entidades
    tipo_entidade ENUM('loja', 'produto', 'servico', 'advogado') NOT NULL,
    entidade_id INT NOT NULL,
    
    -- Avaliação
    classificacao INT NOT NULL CHECK (classificacao BETWEEN 1 AND 5),
    titulo_avaliacao VARCHAR(255),
    comentario TEXT,
    
    -- Metadados
    anonima BOOLEAN DEFAULT false,
    recomendacao ENUM('sim', 'nao') DEFAULT 'sim',
    
    -- Status
    verificada BOOLEAN DEFAULT false,
    ativa BOOLEAN DEFAULT true,
    motivo_remocao TEXT,
    
    -- Resposta da entidade avaliada
    resposta TEXT,
    data_resposta DATETIME,
    
    data_avaliacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    
    UNIQUE KEY uk_avaliacao_unica (cliente_id, tipo_entidade, entidade_id),
    INDEX idx_entidade (tipo_entidade, entidade_id),
    INDEX idx_cliente (cliente_id),
    INDEX idx_data (data_avaliacao),
    INDEX idx_classificacao (classificacao),
    INDEX idx_ativa (ativa),
    FULLTEXT INDEX idx_comentario (comentario, titulo_avaliacao)
);

-- -----------------------------------------------------
-- Tabela `CuponsPromocionais`
-- Gerenciamento de cupons de desconto e promoções
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS CuponsPromocionais (
    cupom_id INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(50) NOT NULL UNIQUE,
    descricao TEXT,
    tipo_desconto ENUM('percentual', 'valor_fixo') NOT NULL,
    valor_desconto DECIMAL(10, 2) NOT NULL,
    
    -- Limites and restrições
    valor_minimo_pedido DECIMAL(10, 2) DEFAULT 0,
    valor_maximo_desconto DECIMAL(10, 2),
    usos_maximos INT DEFAULT 1,
    usos_por_cliente INT DEFAULT 1,
    usos_atuais INT DEFAULT 0,
    
    -- Validade
    data_validade_inicio DATETIME,
    data_validade_fim DATETIME NOT NULL,
    
    -- Aplicabilidade (alterado de JSON para TEXT)
    aplicavel_categorias TEXT,
    aplicavel_lojas TEXT,
    aplicavel_produtos TEXT,
    aplicavel_servicos TEXT,
    aplicavel_clientes TEXT, -- IDs de clientes específicos
    
    -- Status
    ativo BOOLEAN DEFAULT true,
    exclusivo BOOLEAN DEFAULT false,
    acumulavel BOOLEAN DEFAULT false,
    
    -- Estatísticas
    total_desconto_concedido DECIMAL(15, 2) DEFAULT 0,
    total_pedidos INT DEFAULT 0,
    
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    criado_por INT,
    
    FOREIGN KEY (criado_por) REFERENCES Clientes(cliente_id),
    
    INDEX idx_codigo (codigo),
    INDEX idx_validade (data_validade_fim),
    INDEX idx_ativo (ativo),
    INDEX idx_tipo (tipo_desconto)
);

-- -----------------------------------------------------
-- Tabela `CuponsUtilizados`
-- Registro de uso de cupons
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS CuponsUtilizados (
    uso_id INT AUTO_INCREMENT PRIMARY KEY,
    cupom_id INT NOT NULL,
    cliente_id INT NOT NULL,
    pedido_id INT,
    agendamento_id INT,
    consulta_id INT,
    
    valor_desconto DECIMAL(10, 2) NOT NULL,
    valor_pedido DECIMAL(12, 2) NOT NULL,
    
    data_uso TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cupom_id) REFERENCES CuponsPromocionais(cupom_id),
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (pedido_id) REFERENCES Pedidos(pedido_id),
    FOREIGN KEY (agendamento_id) REFERENCES AgendamentosServicos(agendamento_id),
    FOREIGN KEY (consulta_id) REFERENCES ConsultasAdvocacia(consulta_id),
    
    INDEX idx_cliente (cliente_id),
    INDEX idx_cupom (cupom_id),
    INDEX idx_data (data_uso),
    INDEX idx_pedido (pedido_id)
);

-- -----------------------------------------------------
-- Tabela `Favoritos`
-- Produtos e serviços favoritos dos usuários
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Favoritos (
    favorito_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    produto_id INT,
    servico_id INT,
    loja_id INT,
    advogado_id INT,
    
    data_adicao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_remocao DATETIME,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (produto_id) REFERENCES Produtos(produto_id),
    FOREIGN KEY (servico_id) REFERENCES Servicos(servico_id),
    FOREIGN KEY (loja_id) REFERENCES Lojas(loja_id),
    FOREIGN KEY (advogado_id) REFERENCES Advogados(advogado_id),
    
    UNIQUE KEY uk_favorito_unico (cliente_id, produto_id, servico_id, loja_id, advogado_id),
    INDEX idx_cliente (cliente_id),
    INDEX idx_produto (produto_id),
    INDEX idx_servico (servico_id),
    INDEX idx_loja (loja_id),
    INDEX idx_advogado (advogado_id)
);

-- -----------------------------------------------------
-- Tabela `Mensagens`
-- Mensagens entre usuários and lojas/prestadores
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Mensagens (
    mensagem_id INT AUTO_INCREMENT PRIMARY KEY,
    remetente_id INT NOT NULL,
    destinatario_id INT NOT NULL,
    
    -- Conteúdo
    assunto VARCHAR(255),
    conteudo TEXT NOT NULL,
    tipo ENUM('texto', 'sistema', 'notificacao') DEFAULT 'texto',
    
    -- Relacionamento
    relacionamento_id INT,
    tipo_relacionamento ENUM('pedido', 'servico', 'advocacia', 'geral'),
    
    -- Status
    lida BOOLEAN DEFAULT false,
    data_leitura DATETIME,
    arquivada BOOLEAN DEFAULT false,
    
    -- Anexos (alterado de JSON para TEXT)
    anexos TEXT,
    
    data_envio TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (remetente_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (destinatario_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_remetente (remetente_id),
    INDEX idx_destinatario (destinatario_id),
    INDEX idx_relacionamento (tipo_relacionamento, relacionamento_id),
    INDEX idx_data_envio (data_envio),
    INDEX idx_lida (lida),
    FULLTEXT INDEX idx_conteudo (conteudo, assunto)
);

-- -----------------------------------------------------
-- Tabela `Notificacoes`
-- Notificações do sistema para usuários
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Notificacoes (
    notificacao_id INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT NOT NULL,
    
    -- Conteúdo
    titulo VARCHAR(255) NOT NULL,
    conteudo TEXT NOT NULL,
    tipo ENUM('email', 'sms', 'sistema', 'push') NOT NULL,
    categoria ENUM('pedido', 'servico', 'advocacia', 'promocao', 'sistema', 'seguranca') DEFAULT 'sistema',
    
    -- Status
    lida BOOLEAN DEFAULT false,
    data_leitura DATETIME,
    enviada BOOLEAN DEFAULT false,
    data_envio DATETIME,
    
    -- Ação
    url_acao VARCHAR(500),
    acao_texto VARCHAR(100),
    
    -- Prioridade
    prioridade ENUM('baixa', 'media', 'alta', 'urgente') DEFAULT 'media',
    
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (usuario_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_usuario (usuario_id),
    INDEX idx_tipo (tipo),
    INDEX idx_lida (lida),
    INDEX idx_categoria (categoria),
    INDEX idx_prioridade (prioridade),
    INDEX idx_data_criacao (data_criacao)
);

-- -----------------------------------------------------
-- Tabela `TransacoesFinanceiras`
-- Registro de todas as transações financeiras
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS TransacoesFinanceiras (
    transacao_id INT AUTO_INCREMENT PRIMARY KEY,
    referencia_id INT NOT NULL,
    tipo_referencia ENUM('pedido', 'servico', 'advocacia', 'recarga', 'reembolso') NOT NULL,
    cliente_id INT NOT NULL,
    loja_id INT,
    prestador_id INT,
    advogado_id INT,
    
    -- Valores
    valor_bruto DECIMAL(12, 2) NOT NULL,
    taxa_plataforma DECIMAL(10, 2) DEFAULT 0,
    valor_liquido DECIMAL(12, 2) NOT NULL,
    moeda VARCHAR(3) DEFAULT 'BRL',
    
    -- Método de pagamento
    metodo_pagamento_id INT,
    
    -- Dados de pagamento (alterado de JSON para TEXT)
    dados_pagamento TEXT,
    
    -- Status
    status ENUM('pendente', 'processando', 'concluido', 'falhou', 'reembolsado', 'estornado', 'contestado') DEFAULT 'pendente',
    data_status DATETIME,
    
    -- Gateway de pagamento
    gateway_pagamento VARCHAR(100),
    id_transacao_gateway VARCHAR(255),
    
    -- Dados da transação (alterado de JSON para TEXT)
    dados_transacao TEXT,
    
    -- Informações de reembolso
    data_reembolso DATETIME,
    motivo_reembolso TEXT,
    
    -- Metadados
    descricao TEXT,
    
    -- Metadata (alterado de JSON para TEXT)
    metadata TEXT,
    
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (loja_id) REFERENCES Lojas(loja_id),
    FOREIGN KEY (prestador_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (advogado_id) REFERENCES Advogados(advogado_id),
    FOREIGN KEY (metodo_pagamento_id) REFERENCES MetodosPagamento(metodo_pagamento_id),
    
    INDEX idx_cliente (cliente_id),
    INDEX idx_status (status),
    INDEX idx_data (data_criacao),
    INDEX idx_referencia (tipo_referencia, referencia_id),
    INDEX idx_gateway (gateway_pagamento, id_transacao_gateway)
);

-- -----------------------------------------------------
-- Tabela `HistoricoAuditoria`
-- Registro de alterações importantes no sistema
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS HistoricoAuditoria (
    auditoria_id INT AUTO_INCREMENT PRIMARY KEY,
    tabela_afetada VARCHAR(100) NOT NULL,
    registro_id INT NOT NULL,
    acao ENUM('INSERT', 'UPDATE', 'DELETE', 'LOGIN', 'LOGOUT', 'ACCESS') NOT NULL,
    
    -- Dados (alterado de JSON para TEXT)
    dados_anteriores TEXT,
    dados_novos TEXT,
    diferencas TEXT,
    
    -- Usuário e contexto
    usuario_id INT NOT NULL,
    ip_address VARCHAR(45),
    user_agent TEXT,
    dispositivo VARCHAR(255),
    
    -- Localização
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    
    -- Severidade
    severidade ENUM('info', 'warning', 'error', 'critical') DEFAULT 'info',
    
    data_alteracao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (usuario_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_tabela (tabela_afetada),
    INDEX idx_data (data_alteracao),
    INDEX idx_usuario (usuario_id),
    INDEX idx_acao (acao),
    INDEX idx_severidade (severidade)
);

-- -----------------------------------------------------
-- Tabela `LogsAcesso`
-- Registro de acessos e tentativas de login
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS LogsAcesso (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT,
    email_tentativa VARCHAR(255),
    
    -- Resultado
    sucesso BOOLEAN DEFAULT false,
    codigo_erro VARCHAR(100),
    mensagem_erro TEXT,
    
    -- Contexto
    endereco_ip VARCHAR(45) NOT NULL,
    user_agent TEXT,
    dispositivo VARCHAR(255),
    navegador VARCHAR(100),
    sistema_operacional VARCHAR(100),
    
    -- Localização
    pais VARCHAR(100),
    cidade VARCHAR(100),
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    
    -- Tipo de acesso
    tipo_acesso ENUM('login', 'logout', 'token', 'password_reset') DEFAULT 'login',
    
    data_tentativa TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_cliente (cliente_id),
    INDEX idx_sucesso (sucesso),
    INDEX idx_data (data_tentativa),
    INDEX idx_ip (endereco_ip),
    INDEX idx_email (email_tentativa)
);

-- -----------------------------------------------------
-- Tabela `TokensRedefinicao`
-- Tokens para redefinição de senha
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS TokensRedefinicao (
    token_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    token VARCHAR(255) NOT NULL UNIQUE,
    tipo ENUM('password', 'email', 'account_activation') DEFAULT 'password',
    
    -- Validade
    data_expiracao TIMESTAMP NOT NULL,
    utilizado BOOLEAN DEFAULT false,
    data_utilizacao DATETIME,
    
    -- Contexto
    endereco_ip VARCHAR(45),
    user_agent TEXT,
    
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_token (token),
    INDEX idx_expiracao (data_expiracao),
    INDEX idx_cliente_tipo (cliente_id, tipo),
    INDEX idx_utilizado (utilizado)
);

-- -----------------------------------------------------
-- Tabela `Sessoes`
-- Sessões de usuários ativos
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Sessoes (
    sessao_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    token_sessao VARCHAR(255) NOT NULL UNIQUE,
    
    -- Contexto
    endereco_ip VARCHAR(45),
    user_agent TEXT,
    dispositivo VARCHAR(255),
    navegador VARCHAR(100),
    sistema_operacional VARCHAR(100),
    
    -- Localização
    pais VARCHAR(100),
    cidade VARCHAR(100),
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    
    -- Status
    ativa BOOLEAN DEFAULT true,
    data_expiracao TIMESTAMP NOT NULL,
    data_encerramento DATETIME,
    
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_cliente (cliente_id),
    INDEX idx_token (token_sessao),
    INDEX idx_ativa (ativa),
    INDEX idx_expiracao (data_expiracao)
);

-- -----------------------------------------------------
-- PROCEDURES E TRIGGERS PARA MANUTENÇÃO
-- -----------------------------------------------------
DELIMITER //

-- Trigger para atualizar avaliações
CREATE TRIGGER after_avaliacao_insert
AFTER INSERT ON Avaliacoes
FOR EACH ROW
BEGIN
    IF NEW.tipo_entidade = 'loja' THEN
        UPDATE Lojas 
        SET classificacao_media = (
            SELECT AVG(classificacao) 
            FROM Avaliacoes 
            WHERE tipo_entidade = 'loja' AND entidade_id = NEW.entidade_id AND ativa = true
        ),
        total_avaliacoes = (
            SELECT COUNT(*) 
            FROM Avaliacoes 
            WHERE tipo_entidade = 'loja' AND entidade_id = NEW.entidade_id AND ativa = true
        )
        WHERE loja_id = NEW.entidade_id;
        
    ELSEIF NEW.tipo_entidade = 'produto' THEN
        UPDATE Produtos 
        SET classificacao_media = (
            SELECT AVG(classificacao) 
            FROM Avaliacoes 
            WHERE tipo_entidade = 'produto' AND entidade_id = NEW.entidade_id AND ativa = true
        ),
        total_avaliacoes = (
            SELECT COUNT(*) 
            FROM Avaliacoes 
            WHERE tipo_entidade = 'produto' AND entidade_id = NEW.entidade_id AND ativa = true
        )
        WHERE produto_id = NEW.entidade_id;
        
    ELSEIF NEW.tipo_entidade = 'servico' THEN
        UPDATE Servicos 
        SET classificacao_media = (
            SELECT AVG(classificacao) 
            FROM Avaliacoes 
            WHERE tipo_entidade = 'servico' AND entidade_id = NEW.entidade_id AND ativa = true
        ),
        total_avaliacoes = (
            SELECT COUNT(*) 
            FROM Avaliacoes 
            WHERE tipo_entidade = 'servico' AND entidade_id = NEW.entidade_id AND ativa = true
        )
        WHERE servico_id = NEW.entidade_id;
        
    ELSEIF NEW.tipo_entidade = 'advogado' THEN
        UPDATE Advogados 
        SET classificacao_media = (
            SELECT AVG(classificacao) 
            FROM Avaliacoes 
            WHERE tipo_entidade = 'advogado' AND entidade_id = NEW.entidade_id AND ativa = true
        ),
        total_avaliacoes = (
            SELECT COUNT(*) 
            FROM Avaliacoes 
            WHERE tipo_entidade = 'advogado' AND entidade_id = NEW.entidade_id AND ativa = true
        )
        WHERE advogado_id = NEW.entidade_id;
    END IF;
END//

-- Trigger para atualizar estoque após pedido
CREATE TRIGGER after_pedido_entregue
AFTER UPDATE ON Pedidos
FOR EACH ROW
BEGIN
    IF OLD.status != 'entregue' AND NEW.status = 'entregue' THEN
        -- Atualizar estoque dos produtos
        UPDATE Produtos p
        JOIN ItensPedido ip ON p.produto_id = ip.produto_id
        SET p.estoque = p.estoque - ip.quantidade,
            p.vendas = p.vendas + ip.quantidade
        WHERE ip.pedido_id = NEW.pedido_id;
        
        -- Atualizar estoque de variações se aplicável
        UPDATE VariacoesProduto vp
        JOIN ItensPedido ip ON vp.variacao_id = ip.variacao_id
        SET vp.estoque = vp.estoque - ip.quantidade
        WHERE ip.pedido_id = NEW.pedido_id AND ip.variacao_id IS NOT NULL;
        
        -- Atualizar estatísticas da loja
        UPDATE Lojas l
        SET l.total_vendas = l.total_vendas + 1,
            l.total_faturado = l.total_faturado + NEW.total
        WHERE l.loja_id = NEW.loja_id;
    END IF;
END//

-- Trigger para gerar código único do pedido
CREATE TRIGGER before_pedido_insert
BEFORE INSERT ON Pedidos
FOR EACH ROW
BEGIN
    IF NEW.codigo_pedido IS NULL THEN
        SET NEW.codigo_pedido = CONCAT('PED', DATE_FORMAT(NOW(), '%Y%m%d'), LPAD(FLOOR(RAND() * 10000), 4, '0'));
    END IF;
END//

-- Procedure para gerar relatório de vendas
CREATE PROCEDURE RelatorioVendasPorPeriodo(
    IN data_inicio DATE, 
    IN data_fim DATE,
    IN loja_id_param INT
)
BEGIN
    SELECT 
        DATE(p.data_pedido) as data,
        COUNT(*) as total_pedidos,
        SUM(p.total) as valor_total,
        AVG(p.total) as valor_medio,
        SUM(p.taxa_entrega) as total_taxa_entrega,
        SUM(p.desconto) as total_desconto
    FROM Pedidos p
    WHERE DATE(p.data_pedido) BETWEEN data_inicio AND data_fim
    AND (loja_id_param IS NULL OR p.loja_id = loja_id_param)
    AND p.status NOT IN ('cancelado', 'reembolsado')
    GROUP BY DATE(p.data_pedido)
    ORDER BY data;
END//

-- Procedure para atualizar estatísticas de lojas
CREATE PROCEDURE AtualizarEstatisticasLojas()
BEGIN
    UPDATE Lojas l
    LEFT JOIN (
        SELECT loja_id, COUNT(*) as total_produtos
        FROM Produtos
        WHERE disponivel = true
        GROUP BY loja_id
    ) p ON l.loja_id = p.loja_id
    LEFT JOIN (
        SELECT loja_id, COUNT(*) as total_pedidos, SUM(total) as total_faturado
        FROM Pedidos
        WHERE status = 'entregue'
        AND data_pedido >= DATE_SUB(NOW(), INTERVAL 30 DAY)
        GROUP BY loja_id
    ) ped ON l.loja_id = ped.loja_id
    SET l.total_produtos = COALESCE(p.total_produtos, 0),
        l.total_pedidos_30dias = COALESCE(ped.total_pedidos, 0),
        l.total_faturado_30dias = COALESCE(ped.total_faturado, 0);
END//

DELIMITER ;

-- -----------------------------------------------------
-- VIEWS ÚTEIS
-- -----------------------------------------------------
CREATE VIEW View_Lojas_Completas AS
SELECT 
    l.loja_id,
    l.nome as nome_loja,
    l.descricao,
    c.nome as categoria,
    l.classificacao_media,
    l.total_avaliacoes,
    p.nome as provincia,
    cd.nome as cidade,
    b.nome as bairro,
    l.ativa,
    l.total_produtos,
    l.total_pedidos_30dias,
    l.total_faturado_30dias
FROM Lojas l
JOIN CategoriasLojas c ON l.categoria_id = c.categoria_id
JOIN Provincias p ON l.provincia_id = p.provincia_id
JOIN Cidades cd ON l.cidade_id = cd.cidade_id
JOIN Bairros b ON l.bairro_id = b.bairro_id;

CREATE VIEW View_Servicos_Completos AS
SELECT 
    s.servico_id,
    s.titulo,
    s.descricao,
    cs.nome as categoria,
    s.preco_hora,
    s.preco_fixo,
    s.classificacao_media,
    s.total_avaliacoes,
    c.nome_completo as prestador,
    p.nome as provincia,
    cd.nome as cidade
FROM Servicos s
JOIN CategoriasServicos cs ON s.categoria_servico_id = cs.categoria_servico_id
JOIN Clientes c ON s.prestador_id = c.cliente_id
JOIN Provincias p ON c.provincia_id = p.provincia_id
JOIN Cidades cd ON c.cidade_id = cd.cidade_id;

CREATE VIEW View_Vendas_Por_Categoria AS
SELECT 
    c.nome as categoria,
    COUNT(DISTINCT p.pedido_id) as total_pedidos,
    SUM(ip.quantidade) as total_itens,
    SUM(ip.subtotal) as valor_total,
    AVG(ip.subtotal) as valor_medio_pedido
FROM Pedidos p
JOIN ItensPedido ip ON p.pedido_id = ip.pedido_id
JOIN Produtos pr ON ip.produto_id = pr.produto_id
JOIN Lojas l ON pr.loja_id = l.loja_id
JOIN CategoriasLojas c ON l.categoria_id = c.categoria_id
WHERE p.status = 'entregue'
GROUP BY c.categoria_id;

CREATE VIEW View_Performance_Lojas AS
SELECT 
    l.loja_id,
    l.nome as nome_loja,
    c.nome as categoria,
    COUNT(DISTINCT p.pedido_id) as total_pedidos,
    SUM(ip.quantidade) as total_itens_vendidos,
    SUM(ip.subtotal) as valor_total_vendas,
    l.classificacao_media,
    l.total_avaliacoes,
    DATEDIFF(NOW(), l.data_registo) as dias_operacao,
    ROUND(COUNT(DISTINCT p.pedido_id) / GREATEST(DATEDIFF(NOW(), l.data_registo), 1), 2) as pedidos_por_dia
FROM Lojas l
JOIN CategoriasLojas c ON l.categoria_id = c.categoria_id
LEFT JOIN Produtos pr ON l.loja_id = pr.loja_id
LEFT JOIN ItensPedido ip ON pr.produto_id = ip.produto_id
LEFT JOIN Pedidos p ON ip.pedido_id = p.pedido_id AND p.status = 'entregue'
GROUP BY l.loja_id;

CREATE VIEW View_Clientes_Ativos AS
SELECT 
    c.cliente_id,
    c.nome_completo,
    c.email_principal,
    p.nome as provincia,
    cd.nome as cidade,
    COUNT(DISTINCT ped.pedido_id) as total_pedidos,
    COUNT(DISTINCT ag.agendamento_id) as total_agendamentos,
    COUNT(DISTINCT cons.consulta_id) as total_consultas,
    COALESCE(SUM(ped.total), 0) as total_gasto,
    MAX(ped.data_pedido) as ultimo_pedido
FROM Clientes c
JOIN Provincias p ON c.provincia_id = p.provincia_id
JOIN Cidades cd ON c.cidade_id = cd.cidade_id
LEFT JOIN Pedidos ped ON c.cliente_id = ped.cliente_id AND ped.status = 'entregue'
LEFT JOIN AgendamentosServicos ag ON c.cliente_id = ag.cliente_id AND ag.status = 'concluido'
LEFT JOIN ConsultasAdvocacia cons ON c.cliente_id = cons.cliente_id AND cons.status = 'concluida'
WHERE c.conta_ativa = true
GROUP BY c.cliente_id;

-- -----------------------------------------------------
-- ÍNDICES ADICIONAIS PARA OTIMIZAÇÃO
-- -----------------------------------------------------
CREATE INDEX idx_produtos_nome ON Produtos(nome);
CREATE INDEX idx_produtos_preco ON Produtos(preco);
CREATE INDEX idx_clientes_nome ON Clientes(nome_completo);
CREATE INDEX idx_pedidos_status ON Pedidos(status);
CREATE INDEX idx_servicos_categoria ON Servicos(categoria_servico_id);
CREATE INDEX idx_advogados_especialidade ON Advogados(especialidade_principal_id);
CREATE INDEX idx_pedidos_cliente_data ON Pedidos(cliente_id, data_pedido);
CREATE INDEX idx_produtos_loja_disponivel ON Produtos(loja_id, disponivel);
CREATE INDEX idx_servicos_categoria_preco ON Servicos(categoria_servico_id, preco_hora);
CREATE INDEX idx_clientes_data_criacao ON Clientes(data_criacao);
CREATE INDEX idx_avaliacoes_entidade ON Avaliacoes(tipo_entidade, entidade_id, data_avaliacao);
CREATE INDEX idx_transacoes_status_data ON TransacoesFinanceiras(status, data_criacao);
CREATE INDEX idx_notificacoes_usuario_envio ON Notificacoes(usuario_id, enviada, data_criacao);
CREATE INDEX idx_mensagens_relacionamento ON Mensagens(tipo_relacionamento, relacionamento_id, data_envio);

-- -----------------------------------------------------
-- INSERÇÃO DADOS INICIAIS - PROVÍNCIAS
-- -----------------------------------------------------
INSERT INTO Provincias (nome, codigo) VALUES
('Maputo Provincia', 'MPTP'),
('Maputo Cidade', 'MPTC'),
('Gaza', 'GZ'),
('Inhambane', 'INBN'),
('Manica', 'MNC'),
('Sofala', 'SFL'),
('Tete', 'TTE'),
('Zambézia', 'ZBZ'),
('Nampula', 'NPL'),
('Niassa', 'NAS'),
('Cabo Delgado', 'CGD');

-- -----------------------------------------------------
-- INSERÇÃO DADOS INICIAIS - CATEGORIAS DE LOJAS
-- -----------------------------------------------------
INSERT INTO CategoriasLojas (nome, descricao, icone, ordem_exibicao, quantidade_lojas) VALUES
('Moda & Vestuário', 'Roupas, calçados and acessórios fashion', 'shopping-bag', 1, 135),
('Eletrônicos', 'Dispositivos eletrônicos and tecnologia', 'smartphone', 2, 85),
('Eletrodomésticos', 'Aparelhos eletrodomésticos para casa', 'home', 3, 29),
('Casa & Decoração', 'Móveis and artigos para decoração', 'heart', 4, 70),
('Alimentação', 'Supermercados, mercearias and produtos alimentares', 'shopping-cart', 5, 65),
('Restaurantes', 'Estabelecimentos de alimentação', 'utensils', 6, 65),
('Saúde & Beleza', 'Cosméticos, produtos de beleza and farmácia', 'heartbeat', 7, 52),
('Esportes', 'Artigos esportivos and equipamentos', 'dumbbell', 8, 40),
('Livros & Educação', 'Livrarias and material educacional', 'book', 9, 28),
('Automotivo', 'Peças and acessórios para automóveis', 'car', 10, 28),
('Pet Shop', 'Produtos and serviços para animais de estimação', 'paw', 11, 16),
('Joias & Acessórios', 'Jóias, relógios and acessórios finos', 'gem', 12, 15),
('Motorizadas', 'Motos, scooters and acessórios', 'motorcycle', 13, 20);

-- -----------------------------------------------------
-- INSERÇÃO DADOS INICIAIS - CATEGORIAS DE SERVIÇOS
-- -----------------------------------------------------
INSERT INTO CategoriasServicos (nome, descricao, icone, ordem_exibicao) VALUES
('Salão de Beleza', 'Cortes, penteados and tratamentos estéticos', 'scissors', 1),
('Reparos Domésticos', 'Serviços de elétrica, encanamento, pintura and construção', 'tools', 2),
('Aulas Particulares', 'Aulas de reforço em diversas disciplinas', 'book-open', 3),
('Distribuição and Entrega', 'Serviços de transporte and entrega de mercadorias', 'truck', 4),
('Serviços de TI', 'Suporte técnico and desenvolvimento', 'monitor', 5),
('Limpeza', 'Serviços de limpeza residencial and comercial', 'home', 6),
('Eventos', 'Organização and serviços para eventos', 'calendar', 7),
('Saúde', 'Serviços de saúde and bem-estar', 'heart', 8),
('Consultoria', 'Serviços de consultoria profissional', 'briefcase', 9),
('Automotivo', 'Serviços mecânicos and automotivos', 'car', 10);

-- -----------------------------------------------------
-- INSERÇÃO DADOS INICIAIS - ESPECIALIDADES ADVOCACIA
-- -----------------------------------------------------
INSERT INTO EspecialidadesAdvocacia (nome, descricao, icone, ordem_exibicao) VALUES
('Direito Civil', 'Direito das obrigações, contratos and responsabilidade civil', 'balance-scale', 1),
('Direito Penal', 'Defesa criminal and processo penal', 'gavel', 2),
('Direito Trabalhista', 'Relações de trabalho and direito do trabalho', 'briefcase', 3),
('Direito Familiar', 'Divórcio, guarda de filhos and direito de família', 'heart', 4),
('Direito Imobiliário', 'Questões relacionadas a propriedade and transações imobiliárias', 'home', 5),
('Direito Comercial', 'Direito empresarial and comercial', 'building', 6),
('Direito Tributário', 'Questões fiscais and tributárias', 'calculator', 7),
('Direito Administrativo', 'Direito público and administrativo', 'landmark', 8),
('Direito do Consumidor', 'Proteção aos direitos do consumidor', 'shopping-cart', 9),
('Direito Digital', 'Leis de tecnologia and internet', 'laptop', 10),
('Direito Internacional', 'Questões jurídicas internacionais', 'globe', 11),
('Direito Ambiental', 'Leis ambientais and sustentabilidade', 'leaf', 12),
('Direito da Saúde', 'Questões jurídicas na área da saúde', 'heartbeat', 13),
('Direito Sucessório', 'Heranças and testamentos', 'file-contract', 14);

-- -----------------------------------------------------
-- INSERÇÃO DADOS INICIAIS - MÉTODOS DE ENTREGA
-- -----------------------------------------------------
INSERT INTO MetodosEntrega (nome, descricao, prazo_entrega_min, prazo_entrega_max, custo, custo_gratuito_acima, ativo) VALUES
('Entrega Padrão', 'Entrega em domicílio dentro de 3-5 dias úteis', 3, 5, 5.99, 50.00, true),
('Entrega Expressa', 'Entrega urgente em 1-2 dias úteis', 1, 2, 12.99, 100.00, true),
('Retirada na Loja', 'Cliente retira o pedido na loja física', 0, 0, 0.00, 0.00, true),
('Entrega no Mesmo Dia', 'Entrega no mesmo dia para pedidos feitos até meio-dia', 0, 1, 19.99, 150.00, true);

-- -----------------------------------------------------
-- INSERÇÃO DADOS INICIAIS - MÉTODOS DE PAGAMENTO
-- -----------------------------------------------------
INSERT INTO MetodosPagamento (nome, descricao, tipo, ativo, ordem_exibicao) VALUES
('Cartão de Crédito', 'Pague com cartão de crédito', 'cartao', true, 1),
('Cartão de Débito', 'Pague com cartão de débito', 'cartao', true, 2),
('MB Way', 'Pague com MB Way', 'digital', true, 3),
('Transferência Bancária', 'Pague por transferência bancária', 'transferencia', true, 4),
('Dinheiro', 'Pague em dinheiro na entrega', 'dinheiro', true, 5),
('PayPal', 'Pague com PayPal', 'digital', true, 6);

-- -----------------------------------------------------
-- EVENTOS AGENDADOS PARA MANUTENÇÃO
-- -----------------------------------------------------
DELIMITER //

CREATE EVENT IF NOT EXISTS LimparTokensExpirados
ON SCHEDULE EVERY 1 HOUR
DO
BEGIN
    DELETE FROM TokensRedefinicao 
    WHERE data_expiracao < NOW() OR utilizado = true;
    
    DELETE FROM Sessoes 
    WHERE data_expiracao < NOW() OR ativa = false;
END//

CREATE EVENT IF NOT EXISTS AtualizarEstatisticasDiarias
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP
DO
BEGIN
    CALL AtualizarEstatisticasLojas();
    
    -- Atualizar contadores de categorias
    UPDATE CategoriasLojas c
    SET quantidade_lojas = (
        SELECT COUNT(*) 
        FROM Lojas l 
        WHERE l.categoria_id = c.categoria_id 
        AND l.ativa = true
    );
END//

DELIMITER ;

-- -----------------------------------------------------
-- CONFIGURAÇÃO DE PRIVILEGIOS (EXEMPLO)
-- -----------------------------------------------------
-- CREATE USER 'hofen_user'@'localhost' IDENTIFIED BY 'senha_segura';
-- GRANT SELECT, INSERT, UPDATE, DELETE ON hofen_business_db.* TO 'hofen_user'@'localhost';
-- GRANT EXECUTE ON PROCEDURE hofen_business_db.* TO 'hofen_user'@'localhost';
-- FLUSH PRIVILEGES;

-- -----------------------------------------------------
-- COMENTÁRIOS DAS TABELAS PARA DOCUMENTAÇÃO
-- -----------------------------------------------------
ALTER TABLE Clientes COMMENT = 'Tabela de clientes com perfil seguro completo';
ALTER TABLE Lojas COMMENT = 'Lojas parceiras da plataforma';
ALTER TABLE Produtos COMMENT = 'Produtos disponíveis para venda';
ALTER TABLE Pedidos COMMENT = 'Pedidos de compra realizados';
ALTER TABLE Servicos COMMENT = 'Serviços oferecidos na plataforma';
ALTER TABLE Advogados COMMENT = 'Advogados cadastrados na plataforma';

-- -----------------------------------------------------
-- FUNÇÕES E PROCEDURES ADICIONAIS PARA NODE.JS
-- -----------------------------------------------------
DELIMITER //

-- Função para verificar se um email já está em uso
CREATE FUNCTION VerificarEmailExistente(email_param VARCHAR(255))
RETURNS BOOLEAN
DETERMINISTIC
BEGIN
    DECLARE email_count INT;
    SELECT COUNT(*) INTO email_count FROM Clientes WHERE email_principal = email_param;
    RETURN email_count > 0;
END//

-- Função para obter estatísticas do cliente
CREATE PROCEDURE ObterEstatisticasCliente(IN cliente_id_param INT)
BEGIN
    SELECT 
        c.cliente_id,
        c.nome_completo,
        COUNT(DISTINCT p.pedido_id) as total_pedidos,
        COUNT(DISTINCT a.agendamento_id) as total_agendamentos,
        COUNT(DISTINCT co.consulta_id) as total_consultas,
        COALESCE(SUM(p.total), 0) as total_gasto,
        COUNT(DISTINCT f.favorito_id) as total_favoritos
    FROM Clientes c
    LEFT JOIN Pedidos p ON c.cliente_id = p.cliente_id AND p.status = 'entregue'
    LEFT JOIN AgendamentosServicos a ON c.cliente_id = a.cliente_id AND a.status = 'concluido'
    LEFT JOIN ConsultasAdvocacia co ON c.cliente_id = co.cliente_id AND co.status = 'concluida'
    LEFT JOIN Favoritos f ON c.cliente_id = f.cliente_id
    WHERE c.cliente_id = cliente_id_param
    GROUP BY c.cliente_id;
END//

-- Função para buscar produtos por filtros (para API)
CREATE PROCEDURE BuscarProdutos(
    IN search_term VARCHAR(255),
    IN categoria_id_param INT,
    IN loja_id_param INT,
    IN preco_min DECIMAL(10,2),
    IN preco_max DECIMAL(10,2),
    IN offset_param INT,
    IN limit_param INT
)
BEGIN
    SET @query = '
        SELECT 
            p.produto_id,
            p.nome,
            p.descricao,
            p.preco,
            p.preco_original,
            p.imagem_principal,
            p.classificacao_media,
            p.total_avaliacoes,
            l.nome as nome_loja,
            l.loja_id,
            c.nome as categoria
        FROM Produtos p
        JOIN Lojas l ON p.loja_id = l.loja_id
        JOIN CategoriasProdutos c ON p.categoria_produto_id = c.categoria_produto_id
        WHERE p.disponivel = true AND l.ativa = true
    ';
    
    IF search_term IS NOT NULL AND search_term != '' THEN
        SET @query = CONCAT(@query, ' AND (p.nome LIKE ''%', search_term, '%'' OR p.descricao LIKE ''%', search_term, '%'')');
    END IF;
    
    IF categoria_id_param IS NOT NULL THEN
        SET @query = CONCAT(@query, ' AND p.categoria_produto_id = ', categoria_id_param);
    END IF;
    
    IF loja_id_param IS NOT NULL THEN
        SET @query = CONCAT(@query, ' AND p.loja_id = ', loja_id_param);
    END IF;
    
    IF preco_min IS NOT NULL THEN
        SET @query = CONCAT(@query, ' AND p.preco >= ', preco_min);
    END IF;
    
    IF preco_max IS NOT NULL THEN
        SET @query = CONCAT(@query, ' AND p.preco <= ', preco_max);
    END IF;
    
    SET @query = CONCAT(@query, ' ORDER BY p.em_destaque DESC, p.data_criacao DESC');
    
    IF limit_param IS NOT NULL THEN
        SET @query = CONCAT(@query, ' LIMIT ', limit_param);
        IF offset_param IS NOT NULL THEN
            SET @query = CONCAT(@query, ' OFFSET ', offset_param);
        END IF;
    END IF;
    
    PREPARE stmt FROM @query;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END//

-- Função para registrar logs de API (útil para debugging)
CREATE PROCEDURE RegistrarLogAPI(
    IN endpoint VARCHAR(255),
    IN metodo VARCHAR(10),
    IN status_code INT,
    IN cliente_id_param INT,
    IN tempo_execucao INT,
    IN user_agent TEXT,
    IN ip_address VARCHAR(45)
)
BEGIN
    INSERT INTO HistoricoAuditoria (
        tabela_afetada, 
        registro_id, 
        acao, 
        dados_novos, 
        usuario_id, 
        ip_address, 
        user_agent,
        severidade
    ) VALUES (
        'API',
        0,
        'ACCESS',
        CONCAT('{"endpoint": "', endpoint, '", "metodo": "', metodo, '", "status_code": ', status_code, ', "tempo_execucao": ', tempo_execucao, '}'),
        cliente_id_param,
        ip_address,
        user_agent,
        CASE 
            WHEN status_code >= 400 THEN 'error'
            ELSE 'info'
        END
    );
END//

DELIMITER ;

-- Mensagem de conclusão
SELECT 'Banco de dados Hofen Business criado com sucesso!' as Status;