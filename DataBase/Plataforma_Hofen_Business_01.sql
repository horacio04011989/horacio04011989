-- =================================================================================
-- SCRIPT COMPLETO DO BANCO DE DADOS - PLATAFORMA "HOFEN BUSINESS" (MOÇAMBIQUE)
-- Versão atualizada e blindada contra erros de execução e conflitos de dados
-- =================================================================================

CREATE DATABASE IF NOT EXISTS Plataforma_Hofen_Businesstaxas 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE Plataforma_Hofen_Business;

-- -----------------------------------------------------
-- 1. TABELAS DE LOCALIZAÇÃO (MOÇAMBIQUE)
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Provincias (
    provincia_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    codigo VARCHAR(10) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS Cidades (
    cidade_id INT AUTO_INCREMENT PRIMARY KEY,
    provincia_id INT NOT NULL,
    nome VARCHAR(100) NOT NULL,
    codigo_postal VARCHAR(20),
    
    FOREIGN KEY (provincia_id) REFERENCES Provincias(provincia_id),
    UNIQUE KEY uk_cidade_provincia (provincia_id, nome)
);

CREATE TABLE IF NOT EXISTS Bairros (
    bairro_id INT AUTO_INCREMENT PRIMARY KEY,
    cidade_id INT NOT NULL,
    nome VARCHAR(100) NOT NULL,
    
    FOREIGN KEY (cidade_id) REFERENCES Cidades(cidade_id),
    UNIQUE KEY uk_bairro_cidade (cidade_id, nome)
);

-- -----------------------------------------------------
-- 2. TABELA `Clientes` (PERFIL SEGURO COMPLETO)
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Clientes (
    cliente_id INT AUTO_INCREMENT PRIMARY KEY,
    -- Informações Pessoais
    nome_completo VARCHAR(255) NOT NULL,
    data_nascimento DATE NOT NULL,
    genero ENUM('Masculino', 'Feminino', 'Outro', 'Prefiro não informar') NOT NULL,
    documento_identificacao VARCHAR(50) NOT NULL UNIQUE,
    tipo_documento ENUM('BI', 'Passaporte', 'DIRE', 'Carta de Condução', 'Outro') NOT NULL DEFAULT 'BI',
    cargo ENUM('Cliente', 'Vendedor', 'Empresa', 'Administrador') NOT NULL DEFAULT 'Cliente',
    bio TEXT,
    foto_perfil VARCHAR(255),
    
    -- Informações de Contacto
    codigo_pais VARCHAR(10) DEFAULT '+258',
    email_principal VARCHAR(255) NOT NULL UNIQUE,
    email_alternativo VARCHAR(255),
    telefone_principal VARCHAR(20) NOT NULL,
    whatsapp VARCHAR(20),
    telefone_alternativo VARCHAR(20),
    
    -- Endereço Completo
    pais VARCHAR(100) DEFAULT 'Moçambique',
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
    
    -- Preferências da Conta & Notificações
    receber_notificacoes_email BOOLEAN DEFAULT true,
    relatorio_diario_email BOOLEAN DEFAULT true,
    relatorio_semanal_email BOOLEAN DEFAULT true,
    relatorio_mensal_email BOOLEAN DEFAULT false,
    receber_notificacoes_sms BOOLEAN DEFAULT false,
    autenticacao_2fatores BOOLEAN DEFAULT false,
    receber_ofertas_promocionais BOOLEAN DEFAULT true,
    alertas_seguranca BOOLEAN DEFAULT true,
    nao_perturbar_inicio TIME DEFAULT '22:00:00',
    nao_perturbar_fim TIME DEFAULT '08:00:00',
    
    -- Privacidade & Termos
    perfil_publico BOOLEAN DEFAULT true,
    compartilhar_dados_uso BOOLEAN DEFAULT true,
    cookies_terceiros BOOLEAN DEFAULT false,
    acesso_localizacao BOOLEAN DEFAULT false,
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
    
    FOREIGN KEY (provincia_id) REFERENCES Provincias(provincia_id),
    FOREIGN KEY (cidade_id) REFERENCES Cidades(cidade_id),
    FOREIGN KEY (bairro_id) REFERENCES Bairros(bairro_id),
    
    INDEX idx_email (email_principal),
    INDEX idx_telefone (telefone_principal),
    INDEX idx_documento (documento_identificacao),
    INDEX idx_nome (nome_completo),
    INDEX idx_cargo (cargo),
    INDEX idx_status_conta (conta_ativa, conta_verificada),
    INDEX idx_data_criacao (data_criacao)
);

-- -----------------------------------------------------
-- 3. CATEGORIAS E LOJAS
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
    
    -- Informações de Registo (Moçambique - NUIT / Alvará)
    nuit VARCHAR(50) UNIQUE,
    alvara_funcionamento VARCHAR(100),
    data_registo TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_aprovacao DATETIME,
    aprovada_por INT,
    
    -- Status & Metaverso
    ativa BOOLEAN DEFAULT false,
    motivo_inativacao TEXT,
    showroom_vr_url VARCHAR(500),
    suporta_ar BOOLEAN DEFAULT false,
    
    -- Avaliação & Scores
    classificacao_media DECIMAL(3,2) DEFAULT 0,
    quantum_score DECIMAL(3,1) DEFAULT 9.0,
    total_avaliacoes INT DEFAULT 0,
    
    -- Configurações
    tempo_medio_preparacao INT, -- em minutos
    taxa_entrega_base DECIMAL(10, 2) DEFAULT 50.00,
    pedido_minimo DECIMAL(10, 2) DEFAULT 0.00,
    
    -- Estatísticas de vendas
    total_vendas INT DEFAULT 0,
    total_faturado DECIMAL(15, 2) DEFAULT 0,
    total_produtos INT DEFAULT 0,
    total_pedidos_30dias INT DEFAULT 0,
    total_faturado_30dias DECIMAL(15, 2) DEFAULT 0,
    
    horario_funcionamento TEXT,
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
    INDEX idx_quantum (quantum_score)
);

-- -----------------------------------------------------
-- 4. CATEGORIAS E PRODUTOS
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
    
    -- Imagens & Modelos 3D/AR
    imagem_principal VARCHAR(255),
    imagens_adicionais TEXT,
    modelo_3d_ar VARCHAR(255),
    
    -- Especificações
    especificacoes_tecnicas TEXT,
    atributos TEXT,
    
    -- Dimensões e peso
    peso DECIMAL(8, 2),
    altura DECIMAL(8, 2),
    largura DECIMAL(8, 2),
    comprimento DECIMAL(8, 2),
    
    -- Status
    disponivel BOOLEAN DEFAULT true,
    em_destaque BOOLEAN DEFAULT false,
    em_promocao BOOLEAN DEFAULT false,
    permite_entrega BOOLEAN DEFAULT true,
    
    -- Avaliação & Estatísticas (Corrigido para compatibilidade com Triggers)
    classificacao_media DECIMAL(3,2) DEFAULT 0,
    total_avaliacoes INT DEFAULT 0,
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
    INDEX idx_disponivel (disponivel),
    INDEX idx_loja_disponivel (loja_id, disponivel),
    INDEX idx_destaque (em_destaque),
    INDEX idx_nome (nome),
    FULLTEXT INDEX idx_nome_descricao (nome, descricao)
);

CREATE TABLE IF NOT EXISTS VariacoesProduto (
    variacao_id INT AUTO_INCREMENT PRIMARY KEY,
    produto_id INT NOT NULL,
    nome_variacao VARCHAR(100) NOT NULL,
    valor_variacao VARCHAR(100) NOT NULL,
    sku VARCHAR(100),
    preco_adicional DECIMAL(10, 2) DEFAULT 0,
    estoque INT DEFAULT 0,
    imagem_variacao VARCHAR(255),
    
    FOREIGN KEY (produto_id) REFERENCES Produtos(produto_id),
    
    INDEX idx_produto (produto_id),
    UNIQUE INDEX uk_produto_variacao (produto_id, nome_variacao, valor_variacao)
);

-- -----------------------------------------------------
-- 5. SERVIÇOS E AGENDAMENTOS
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

CREATE TABLE IF NOT EXISTS Servicos (
    servico_id INT AUTO_INCREMENT PRIMARY KEY,
    categoria_servico_id INT NOT NULL,
    prestador_id INT NOT NULL,
    titulo VARCHAR(255) NOT NULL,
    descricao TEXT NOT NULL,
    preco_hora DECIMAL(10, 2),
    preco_fixo DECIMAL(10, 2),
    duracao_estimada INT,
    unidade_duracao ENUM('minutos', 'horas', 'dias') DEFAULT 'minutos',
    
    areas_cobertura TEXT,
    raio_cobertura INT,
    
    experiencia_anos INT,
    certificacoes TEXT,
    habilidades TEXT,
    
    disponibilidade TEXT,
    tempo_resposta INT,
    
    ativo BOOLEAN DEFAULT true,
    destacado BOOLEAN DEFAULT false,
    
    classificacao_media DECIMAL(3,2) DEFAULT 0,
    total_avaliacoes INT DEFAULT 0,
    total_contratacoes INT DEFAULT 0,
    
    requisitos_cliente TEXT,
    fornece_materiais BOOLEAN DEFAULT false,
    
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (categoria_servico_id) REFERENCES CategoriasServicos(categoria_servico_id),
    FOREIGN KEY (prestador_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_categoria (categoria_servico_id),
    INDEX idx_prestador (prestador_id),
    INDEX idx_categoria_preco (categoria_servico_id, preco_hora),
    INDEX idx_classificacao (classificacao_media),
    INDEX idx_ativo (ativo),
    FULLTEXT INDEX idx_titulo_descricao (titulo, descricao)
);

-- -----------------------------------------------------
-- 6. ADVOCACIA (ORDEM DOS ADVOGADOS DE MOÇAMBIQUE - OAM)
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

CREATE TABLE IF NOT EXISTS Advogados (
    advogado_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL UNIQUE,
    oam_numero VARCHAR(50) NOT NULL UNIQUE,
    provincia_atuacao VARCHAR(100) NOT NULL,
    experiencia_anos INT,
    especialidade_principal_id INT,
    
    areas_atuacao TEXT,
    formacao_academica TEXT,
    especializacoes TEXT,
    universidade VARCHAR(255),
    ano_formatura YEAR,
    idiomas TEXT,
    
    escritorio_nome VARCHAR(255),
    escritorio_endereco TEXT,
    telefone_escritorio VARCHAR(20),
    email_profissional VARCHAR(255),
    website VARCHAR(255),
    
    valor_consulta DECIMAL(10, 2),
    aceita_planos BOOLEAN DEFAULT false,
    formas_pagamento TEXT,
    disponibilidade TEXT,
    
    verificado BOOLEAN DEFAULT false,
    ativo BOOLEAN DEFAULT true,
    
    classificacao_media DECIMAL(3,2) DEFAULT 0,
    total_avaliacoes INT DEFAULT 0,
    total_consultas INT DEFAULT 0,
    casos_resolvidos INT DEFAULT 0,
    tempo_resposta INT,
    
    data_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_verificacao DATETIME,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (especialidade_principal_id) REFERENCES EspecialidadesAdvocacia(especialidade_id),
    
    INDEX idx_especialidade (especialidade_principal_id),
    INDEX idx_oam (oam_numero),
    INDEX idx_verificado (verificado, ativo),
    INDEX idx_classificacao (classificacao_media)
);

-- -----------------------------------------------------
-- 7. ENTREGA, PAGAMENTOS E PEDIDOS
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS MetodosEntrega (
    metodo_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    descricao TEXT,
    prazo_entrega_min INT,
    prazo_entrega_max INT,
    custo DECIMAL(10, 2) NOT NULL,
    custo_gratuito_acima DECIMAL(10, 2),
    ativo BOOLEAN DEFAULT true,
    regioes_atendidas TEXT,
    restricoes_peso DECIMAL(8, 2),
    restricoes_dimensoes TEXT,
    
    INDEX idx_ativo (ativo)
);

CREATE TABLE IF NOT EXISTS MetodosPagamento (
    metodo_pagamento_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    codigo_gateway VARCHAR(50) UNIQUE, -- Ex: 'mpesa', 'emola', 'bim'
    conta_recebimento VARCHAR(100),    -- Ex: '844196260', '869838106', '228588164'
    descricao TEXT,
    tipo ENUM('carteira_movel', 'cartao', 'digital', 'transferencia', 'dinheiro') NOT NULL,
    ativo BOOLEAN DEFAULT true,
    taxas TEXT,
    configuracoes TEXT,
    ordem_exibicao INT DEFAULT 0,
    
    INDEX idx_ativo (ativo),
    INDEX idx_tipo (tipo),
    INDEX idx_ordem (ordem_exibicao)
);

CREATE TABLE IF NOT EXISTS Pedidos (
    pedido_id INT AUTO_INCREMENT PRIMARY KEY,
    codigo_pedido VARCHAR(20) NOT NULL UNIQUE,
    cliente_id INT NOT NULL,
    loja_id INT NOT NULL,
    
    status ENUM('pendente', 'confirmado', 'preparando', 'pronto', 'em_entrega', 'entregue', 'cancelado', 'reembolsado') NOT NULL DEFAULT 'pendente',
    data_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    data_status DATETIME,
    
    subtotal DECIMAL(12, 2) NOT NULL,
    taxa_entrega DECIMAL(10, 2) DEFAULT 0,
    desconto DECIMAL(10, 2) DEFAULT 0,
    total DECIMAL(12, 2) NOT NULL,
    
    tipo_entrega ENUM('entrega', 'retirada') NOT NULL,
    metodo_entrega_id INT,
    endereco_entrega TEXT,
    data_estimada_entrega DATETIME,
    data_entrega DATETIME,
    
    data_estimada_retirada DATETIME,
    data_retirada DATETIME,
    
    metodo_pagamento_id INT,
    status_pagamento ENUM('pendente', 'processando', 'aprovado', 'falhou', 'reembolsado', 'estornado') DEFAULT 'pendente',
    data_pagamento DATETIME,
    id_transacao VARCHAR(255),
    dados_pagamento TEXT,
    
    observacoes_cliente TEXT,
    observacoes_loja TEXT,
    
    avaliacao INT CHECK (avaliacao BETWEEN 1 AND 5),
    comentario_avaliacao TEXT,
    data_avaliacao DATETIME,
    
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (loja_id) REFERENCES Lojas(loja_id),
    FOREIGN KEY (metodo_entrega_id) REFERENCES MetodosEntrega(metodo_id),
    FOREIGN KEY (metodo_pagamento_id) REFERENCES MetodosPagamento(metodo_pagamento_id),
    
    INDEX idx_cliente_data (cliente_id, data_pedido),
    INDEX idx_loja (loja_id),
    INDEX idx_status (status),
    INDEX idx_codigo (codigo_pedido),
    INDEX idx_status_pagamento (status_pagamento)
);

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
-- 8. AGENDAMENTOS DE SERVIÇOS E CONSULTAS JURÍDICAS
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS AgendamentosServicos (
    agendamento_id INT AUTO_INCREMENT PRIMARY KEY,
    codigo_agendamento VARCHAR(20) NOT NULL UNIQUE,
    cliente_id INT NOT NULL,
    servico_id INT NOT NULL,
    prestador_id INT NOT NULL,
    
    data_agendamento DATETIME NOT NULL,
    duracao_estimada INT,
    data_conclusao DATETIME,
    
    status ENUM('pendente', 'confirmado', 'em_andamento', 'concluido', 'cancelado', 'reagendado') DEFAULT 'pendente',
    data_status DATETIME,
    
    tipo_local ENUM('local_cliente', 'local_prestador', 'online') NOT NULL,
    endereco_prestacao TEXT,
    link_videoconferencia VARCHAR(500),
    
    valor_servico DECIMAL(10, 2) NOT NULL,
    taxa_deslocamento DECIMAL(10, 2) DEFAULT 0,
    desconto DECIMAL(10, 2) DEFAULT 0,
    valor_total DECIMAL(10, 2) NOT NULL,
    
    status_pagamento ENUM('pendente', 'processando', 'aprovado', 'falhou', 'reembolsado') DEFAULT 'pendente',
    data_pagamento DATETIME,
    
    observacoes_cliente TEXT,
    observacoes_prestador TEXT,
    requisitos_especiais TEXT,
    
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
    INDEX idx_status (status)
);

CREATE TABLE IF NOT EXISTS ConsultasAdvocacia (
    consulta_id INT AUTO_INCREMENT PRIMARY KEY,
    codigo_consulta VARCHAR(20) NOT NULL UNIQUE,
    cliente_id INT NOT NULL,
    advogado_id INT NOT NULL,
    
    data_consulta DATETIME NOT NULL,
    duracao INT DEFAULT 60,
    data_conclusao DATETIME,
    
    tipo_consulta ENUM('presencial', 'online', 'telefonica') NOT NULL,
    status ENUM('pendente', 'confirmada', 'em_andamento', 'concluida', 'cancelada', 'reagendada') DEFAULT 'pendente',
    data_status DATETIME,
    
    endereco_consulta TEXT,
    link_videoconferencia VARCHAR(500),
    telefone_contato VARCHAR(20),
    
    valor_consulta DECIMAL(10, 2) NOT NULL,
    taxa_adicional DECIMAL(10, 2) DEFAULT 0,
    desconto DECIMAL(10, 2) DEFAULT 0,
    valor_total DECIMAL(10, 2) NOT NULL,
    
    status_pagamento ENUM('pendente', 'processando', 'aprovado', 'falhou', 'reembolsado') DEFAULT 'pendente',
    data_pagamento DATETIME,
    
    descricao_caso TEXT,
    documentos_anexos TEXT,
    area_direito VARCHAR(100),
    urgencia ENUM('baixa', 'media', 'alta') DEFAULT 'media',
    
    resumo_consulta TEXT,
    proximos_passos TEXT,
    data_proxima_sessao DATETIME,
    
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
    INDEX idx_status (status)
);

-- -----------------------------------------------------
-- 9. AVALIAÇÕES, FEEDBACK DA PLATAFORMA, CUPONS E FAVORITOS
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Avaliacoes (
    avaliacao_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    tipo_entidade ENUM('loja', 'produto', 'servico', 'advogado', 'plataforma') NOT NULL,
    entidade_id INT NOT NULL DEFAULT 0,
    tipo_feedback ENUM('elogio', 'sugestao', 'critica', 'avaliacao_item') DEFAULT 'avaliacao_item',
    permite_contato BOOLEAN DEFAULT false,
    
    classificacao INT NOT NULL CHECK (classificacao BETWEEN 1 AND 5),
    titulo_avaliacao VARCHAR(255),
    comentario TEXT,
    
    anonima BOOLEAN DEFAULT false,
    recomendacao ENUM('sim', 'nao') DEFAULT 'sim',
    
    verificada BOOLEAN DEFAULT false,
    ativa BOOLEAN DEFAULT true,
    motivo_remocao TEXT,
    
    resposta TEXT,
    data_resposta DATETIME,
    
    data_avaliacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    
    UNIQUE KEY uk_avaliacao_unica (cliente_id, tipo_entidade, entidade_id),
    INDEX idx_entidade (tipo_entidade, entidade_id, data_avaliacao),
    INDEX idx_cliente (cliente_id),
    INDEX idx_ativa (ativa),
    FULLTEXT INDEX idx_comentario (comentario, titulo_avaliacao)
);

CREATE TABLE IF NOT EXISTS CuponsPromocionais (
    cupom_id INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(50) NOT NULL UNIQUE,
    descricao TEXT,
    tipo_desconto ENUM('percentual', 'valor_fixo') NOT NULL,
    valor_desconto DECIMAL(10, 2) NOT NULL,
    
    valor_minimo_pedido DECIMAL(10, 2) DEFAULT 0,
    valor_maximo_desconto DECIMAL(10, 2),
    usos_maximos INT DEFAULT 1,
    usos_por_cliente INT DEFAULT 1,
    usos_atuais INT DEFAULT 0,
    
    data_validade_inicio DATETIME,
    data_validade_fim DATETIME NOT NULL,
    
    aplicavel_categorias TEXT,
    aplicavel_lojas TEXT,
    aplicavel_produtos TEXT,
    aplicavel_servicos TEXT,
    aplicavel_clientes TEXT,
    
    ativo BOOLEAN DEFAULT true,
    exclusivo BOOLEAN DEFAULT false,
    acumulavel BOOLEAN DEFAULT false,
    
    total_desconto_concedido DECIMAL(15, 2) DEFAULT 0,
    total_pedidos INT DEFAULT 0,
    
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    criado_por INT,
    
    FOREIGN KEY (criado_por) REFERENCES Clientes(cliente_id),
    
    INDEX idx_codigo (codigo),
    INDEX idx_validade (data_validade_fim),
    INDEX idx_ativo (ativo)
);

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
    INDEX idx_cupom (cupom_id)
);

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
    INDEX idx_cliente (cliente_id)
);

-- -----------------------------------------------------
-- 10. COMUNICAÇÃO, TRANSAÇÕES E SEGURANÇA
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Mensagens (
    mensagem_id INT AUTO_INCREMENT PRIMARY KEY,
    remetente_id INT NOT NULL,
    destinatario_id INT NOT NULL,
    
    assunto VARCHAR(255),
    conteudo TEXT NOT NULL,
    tipo ENUM('texto', 'sistema', 'notificacao') DEFAULT 'texto',
    
    relacionamento_id INT,
    tipo_relacionamento ENUM('pedido', 'servico', 'advocacia', 'geral'),
    
    lida BOOLEAN DEFAULT false,
    data_leitura DATETIME,
    arquivada BOOLEAN DEFAULT false,
    anexos TEXT,
    
    data_envio TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (remetente_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (destinatario_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_remetente (remetente_id),
    INDEX idx_destinatario (destinatario_id),
    INDEX idx_relacionamento (tipo_relacionamento, relacionamento_id, data_envio),
    FULLTEXT INDEX idx_conteudo (conteudo, assunto)
);

CREATE TABLE IF NOT EXISTS Notificacoes (
    notificacao_id INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT NOT NULL,
    
    titulo VARCHAR(255) NOT NULL,
    conteudo TEXT NOT NULL,
    tipo ENUM('email', 'sms', 'sistema', 'push') NOT NULL,
    categoria ENUM('pedido', 'servico', 'advocacia', 'promocao', 'sistema', 'seguranca') DEFAULT 'sistema',
    
    lida BOOLEAN DEFAULT false,
    data_leitura DATETIME,
    enviada BOOLEAN DEFAULT false,
    data_envio DATETIME,
    
    url_acao VARCHAR(500),
    acao_texto VARCHAR(100),
    prioridade ENUM('baixa', 'media', 'alta', 'urgente') DEFAULT 'media',
    
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (usuario_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_usuario_envio (usuario_id, enviada, data_criacao),
    INDEX idx_lida (lida)
);

CREATE TABLE IF NOT EXISTS TransacoesFinanceiras (
    transacao_id INT AUTO_INCREMENT PRIMARY KEY,
    referencia_id INT NOT NULL,
    tipo_referencia ENUM('pedido', 'servico', 'advocacia', 'recarga', 'reembolso') NOT NULL,
    cliente_id INT NOT NULL,
    loja_id INT,
    prestador_id INT,
    advogado_id INT,
    
    valor_bruto DECIMAL(12, 2) NOT NULL,
    taxa_plataforma DECIMAL(10, 2) DEFAULT 0,
    valor_liquido DECIMAL(12, 2) NOT NULL,
    moeda VARCHAR(3) DEFAULT 'MZN',
    
    metodo_pagamento_id INT,
    dados_pagamento TEXT,
    
    status ENUM('pendente', 'processando', 'concluido', 'falhou', 'reembolsado', 'estornado', 'contestado') DEFAULT 'pendente',
    data_status DATETIME,
    
    gateway_pagamento VARCHAR(100),
    id_transacao_gateway VARCHAR(255),
    dados_transacao TEXT,
    
    data_reembolso DATETIME,
    motivo_reembolso TEXT,
    descricao TEXT,
    metadata TEXT,
    
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (loja_id) REFERENCES Lojas(loja_id),
    FOREIGN KEY (prestador_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (advogado_id) REFERENCES Advogados(advogado_id),
    FOREIGN KEY (metodo_pagamento_id) REFERENCES MetodosPagamento(metodo_pagamento_id),
    
    INDEX idx_cliente (cliente_id),
    INDEX idx_status_data (status, data_criacao),
    INDEX idx_referencia (tipo_referencia, referencia_id)
);

CREATE TABLE IF NOT EXISTS HistoricoAuditoria (
    auditoria_id INT AUTO_INCREMENT PRIMARY KEY,
    tabela_afetada VARCHAR(100) NOT NULL,
    registro_id INT NOT NULL,
    acao ENUM('INSERT', 'UPDATE', 'DELETE', 'LOGIN', 'LOGOUT', 'ACCESS') NOT NULL,
    
    dados_anteriores TEXT,
    dados_novos TEXT,
    diferencas TEXT,
    
    usuario_id INT,
    ip_address VARCHAR(45),
    user_agent TEXT,
    dispositivo VARCHAR(255),
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    severidade ENUM('info', 'warning', 'error', 'critical') DEFAULT 'info',
    
    data_alteracao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (usuario_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_tabela (tabela_afetada),
    INDEX idx_data (data_alteracao),
    INDEX idx_usuario (usuario_id)
);

CREATE TABLE IF NOT EXISTS LogsAcesso (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT,
    email_tentativa VARCHAR(255),
    sucesso BOOLEAN DEFAULT false,
    codigo_erro VARCHAR(100),
    mensagem_erro TEXT,
    endereco_ip VARCHAR(45) NOT NULL,
    user_agent TEXT,
    dispositivo VARCHAR(255),
    navegador VARCHAR(100),
    sistema_operacional VARCHAR(100),
    pais VARCHAR(100),
    cidade VARCHAR(100),
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    tipo_acesso ENUM('login', 'logout', 'token', 'password_reset') DEFAULT 'login',
    data_tentativa TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_cliente (cliente_id),
    INDEX idx_data (data_tentativa)
);

CREATE TABLE IF NOT EXISTS TokensRedefinicao (
    token_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    token VARCHAR(255) NOT NULL UNIQUE,
    tipo ENUM('password', 'email', 'account_activation') DEFAULT 'password',
    data_expiracao TIMESTAMP NOT NULL,
    utilizado BOOLEAN DEFAULT false,
    data_utilizacao DATETIME,
    endereco_ip VARCHAR(45),
    user_agent TEXT,
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_token (token),
    INDEX idx_expiracao (data_expiracao)
);

CREATE TABLE IF NOT EXISTS Sessoes (
    sessao_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    token_sessao VARCHAR(255) NOT NULL UNIQUE,
    endereco_ip VARCHAR(45),
    user_agent TEXT,
    dispositivo VARCHAR(255),
    navegador VARCHAR(100),
    sistema_operacional VARCHAR(100),
    pais VARCHAR(100),
    cidade VARCHAR(100),
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    ativa BOOLEAN DEFAULT true,
    data_expiracao TIMESTAMP NOT NULL,
    data_encerramento DATETIME,
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_cliente (cliente_id),
    INDEX idx_token (token_sessao),
    INDEX idx_ativa (ativa)
);

-- -----------------------------------------------------
-- 11. TRIGGERS BLINDADOS (COM DROP IF EXISTS)
-- -----------------------------------------------------
DROP TRIGGER IF EXISTS after_avaliacao_insert;
DROP TRIGGER IF EXISTS after_avaliacao_update;
DROP TRIGGER IF EXISTS after_pedido_entregue;
DROP TRIGGER IF EXISTS before_pedido_insert;

DELIMITER //

CREATE TRIGGER after_avaliacao_insert
AFTER INSERT ON Avaliacoes
FOR EACH ROW
BEGIN
    IF NEW.tipo_entidade = 'loja' THEN
        UPDATE Lojas 
        SET classificacao_media = COALESCE((
            SELECT AVG(classificacao) FROM Avaliacoes 
            WHERE tipo_entidade = 'loja' AND entidade_id = NEW.entidade_id AND ativa = true
        ), 0),
        total_avaliacoes = (
            SELECT COUNT(*) FROM Avaliacoes 
            WHERE tipo_entidade = 'loja' AND entidade_id = NEW.entidade_id AND ativa = true
        )
        WHERE loja_id = NEW.entidade_id;
        
    ELSEIF NEW.tipo_entidade = 'produto' THEN
        UPDATE Produtos 
        SET classificacao_media = COALESCE((
            SELECT AVG(classificacao) FROM Avaliacoes 
            WHERE tipo_entidade = 'produto' AND entidade_id = NEW.entidade_id AND ativa = true
        ), 0),
        total_avaliacoes = (
            SELECT COUNT(*) FROM Avaliacoes 
            WHERE tipo_entidade = 'produto' AND entidade_id = NEW.entidade_id AND ativa = true
        )
        WHERE produto_id = NEW.entidade_id;
        
    ELSEIF NEW.tipo_entidade = 'servico' THEN
        UPDATE Servicos 
        SET classificacao_media = COALESCE((
            SELECT AVG(classificacao) FROM Avaliacoes 
            WHERE tipo_entidade = 'servico' AND entidade_id = NEW.entidade_id AND ativa = true
        ), 0),
        total_avaliacoes = (
            SELECT COUNT(*) FROM Avaliacoes 
            WHERE tipo_entidade = 'servico' AND entidade_id = NEW.entidade_id AND ativa = true
        )
        WHERE servico_id = NEW.entidade_id;
        
    ELSEIF NEW.tipo_entidade = 'advogado' THEN
        UPDATE Advogados 
        SET classificacao_media = COALESCE((
            SELECT AVG(classificacao) FROM Avaliacoes 
            WHERE tipo_entidade = 'advogado' AND entidade_id = NEW.entidade_id AND ativa = true
        ), 0),
        total_avaliacoes = (
            SELECT COUNT(*) FROM Avaliacoes 
            WHERE tipo_entidade = 'advogado' AND entidade_id = NEW.entidade_id AND ativa = true
        )
        WHERE advogado_id = NEW.entidade_id;
    END IF;
END//

CREATE TRIGGER after_avaliacao_update
AFTER UPDATE ON Avaliacoes
FOR EACH ROW
BEGIN
    IF NEW.tipo_entidade = 'loja' THEN
        UPDATE Lojas 
        SET classificacao_media = COALESCE((
            SELECT AVG(classificacao) FROM Avaliacoes 
            WHERE tipo_entidade = 'loja' AND entidade_id = NEW.entidade_id AND ativa = true
        ), 0),
        total_avaliacoes = (
            SELECT COUNT(*) FROM Avaliacoes 
            WHERE tipo_entidade = 'loja' AND entidade_id = NEW.entidade_id AND ativa = true
        )
        WHERE loja_id = NEW.entidade_id;
    ELSEIF NEW.tipo_entidade = 'produto' THEN
        UPDATE Produtos 
        SET classificacao_media = COALESCE((
            SELECT AVG(classificacao) FROM Avaliacoes 
            WHERE tipo_entidade = 'produto' AND entidade_id = NEW.entidade_id AND ativa = true
        ), 0),
        total_avaliacoes = (
            SELECT COUNT(*) FROM Avaliacoes 
            WHERE tipo_entidade = 'produto' AND entidade_id = NEW.entidade_id AND ativa = true
        )
        WHERE produto_id = NEW.entidade_id;
    ELSEIF NEW.tipo_entidade = 'servico' THEN
        UPDATE Servicos 
        SET classificacao_media = COALESCE((
            SELECT AVG(classificacao) FROM Avaliacoes 
            WHERE tipo_entidade = 'servico' AND entidade_id = NEW.entidade_id AND ativa = true
        ), 0),
        total_avaliacoes = (
            SELECT COUNT(*) FROM Avaliacoes 
            WHERE tipo_entidade = 'servico' AND entidade_id = NEW.entidade_id AND ativa = true
        )
        WHERE servico_id = NEW.entidade_id;
    ELSEIF NEW.tipo_entidade = 'advogado' THEN
        UPDATE Advogados 
        SET classificacao_media = COALESCE((
            SELECT AVG(classificacao) FROM Avaliacoes 
            WHERE tipo_entidade = 'advogado' AND entidade_id = NEW.entidade_id AND ativa = true
        ), 0),
        total_avaliacoes = (
            SELECT COUNT(*) FROM Avaliacoes 
            WHERE tipo_entidade = 'advogado' AND entidade_id = NEW.entidade_id AND ativa = true
        )
        WHERE advogado_id = NEW.entidade_id;
    END IF;
END//

CREATE TRIGGER after_pedido_entregue
AFTER UPDATE ON Pedidos
FOR EACH ROW
BEGIN
    IF OLD.status != 'entregue' AND NEW.status = 'entregue' THEN
        UPDATE Produtos p
        JOIN ItensPedido ip ON p.produto_id = ip.produto_id
        SET p.estoque = GREATEST(0, p.estoque - ip.quantidade),
            p.vendas = p.vendas + ip.quantidade
        WHERE ip.pedido_id = NEW.pedido_id;
        
        UPDATE VariacoesProduto vp
        JOIN ItensPedido ip ON vp.variacao_id = ip.variacao_id
        SET vp.estoque = GREATEST(0, vp.estoque - ip.quantidade)
        WHERE ip.pedido_id = NEW.pedido_id AND ip.variacao_id IS NOT NULL;
        
        UPDATE Lojas l
        SET l.total_vendas = l.total_vendas + 1,
            l.total_faturado = l.total_faturado + NEW.total
        WHERE l.loja_id = NEW.loja_id;
    END IF;
END//

CREATE TRIGGER before_pedido_insert
BEFORE INSERT ON Pedidos
FOR EACH ROW
BEGIN
    IF NEW.codigo_pedido IS NULL OR NEW.codigo_pedido = '' THEN
        SET NEW.codigo_pedido = CONCAT('PED', DATE_FORMAT(NOW(), '%Y%m%d'), LPAD(FLOOR(RAND() * 10000), 4, '0'));
    END IF;
END//

DELIMITER ;

-- -----------------------------------------------------
-- 12. PROCEDURES E FUNÇÕES (COM DROP IF EXISTS)
-- -----------------------------------------------------
DROP PROCEDURE IF EXISTS RelatorioVendasPorPeriodo;
DROP PROCEDURE IF EXISTS AtualizarEstatisticasLojas;
DROP FUNCTION IF EXISTS VerificarEmailExistente;
DROP PROCEDURE IF EXISTS ObterEstatisticasCliente;
DROP PROCEDURE IF EXISTS BuscarProdutos;
DROP PROCEDURE IF EXISTS RegistrarLogAPI;

DELIMITER //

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

CREATE FUNCTION VerificarEmailExistente(email_param VARCHAR(255))
RETURNS BOOLEAN
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE email_count INT;
    SELECT COUNT(*) INTO email_count FROM Clientes WHERE email_principal = email_param;
    RETURN email_count > 0;
END//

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
        SET @query = CONCAT(@query, ' AND (p.nome LIKE ''%', REPLACE(search_term, '''', ''''''), '%'' OR p.descricao LIKE ''%', REPLACE(search_term, '''', ''''''), '%'')');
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

-- -----------------------------------------------------
-- 13. VIEWS ÚTEIS (COM CREATE OR REPLACE)
-- -----------------------------------------------------
CREATE OR REPLACE VIEW View_Lojas_Completas AS
SELECT 
    l.loja_id,
    l.nome as nome_loja,
    l.descricao,
    c.nome as categoria,
    l.classificacao_media,
    l.quantum_score,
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

CREATE OR REPLACE VIEW View_Servicos_Completos AS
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

CREATE OR REPLACE VIEW View_Vendas_Por_Categoria AS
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

CREATE OR REPLACE VIEW View_Performance_Lojas AS
SELECT 
    l.loja_id,
    l.nome as nome_loja,
    c.nome as categoria,
    COUNT(DISTINCT p.pedido_id) as total_pedidos,
    COALESCE(SUM(ip.quantidade), 0) as total_itens_vendidos,
    COALESCE(SUM(ip.subtotal), 0) as valor_total_vendas,
    l.classificacao_media,
    l.quantum_score,
    l.total_avaliacoes,
    DATEDIFF(NOW(), l.data_registo) as dias_operacao,
    ROUND(COUNT(DISTINCT p.pedido_id) / GREATEST(DATEDIFF(NOW(), l.data_registo), 1), 2) as pedidos_por_dia
FROM Lojas l
JOIN CategoriasLojas c ON l.categoria_id = c.categoria_id
LEFT JOIN Produtos pr ON l.loja_id = pr.loja_id
LEFT JOIN ItensPedido ip ON pr.produto_id = ip.produto_id
LEFT JOIN Pedidos p ON ip.pedido_id = p.pedido_id AND p.status = 'entregue'
GROUP BY l.loja_id;

CREATE OR REPLACE VIEW View_Clientes_Ativos AS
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
-- 14. INSERÇÃO DE DADOS INICIAIS (COM INSERT IGNORE)
-- -----------------------------------------------------
INSERT IGNORE INTO Provincias (nome, codigo) VALUES
('Maputo Província', 'MPTP'),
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

INSERT IGNORE INTO CategoriasLojas (nome, descricao, icone, ordem_exibicao, quantidade_lojas) VALUES
('Moda & Vestuário', 'Roupas, calçados e acessórios fashion', 'shopping-bag', 1, 135),
('Eletrônicos', 'Dispositivos eletrônicos e tecnologia', 'smartphone', 2, 260),
('Eletrodomésticos', 'Aparelhos eletrodomésticos para casa', 'home', 3, 29),
('Casa & Decoração', 'Móveis e artigos para decoração', 'heart', 4, 70),
('Alimentação', 'Supermercados, mercearias e produtos alimentares', 'shopping-cart', 5, 65),
('Restaurantes', 'Estabelecimentos de alimentação', 'utensils', 6, 65),
('Saúde & Beleza', 'Cosméticos, produtos de beleza e farmácia', 'heartbeat', 7, 101),
('Esportes', 'Artigos esportivos e equipamentos', 'dumbbell', 8, 96),
('Livros & Educação', 'Livrarias e material educacional', 'book', 9, 100),
('Automotivo', 'Peças e acessórios para automóveis', 'car', 10, 47),
('Pet Shop', 'Produtos e serviços para animais de estimação', 'paw', 11, 16),
('Joias & Acessórios', 'Jóias, relógios e acessórios finos', 'gem', 12, 150),
('Motorizadas', 'Motos, scooters e acessórios', 'motorcycle', 13, 20),
('Outros', 'Diversos produtos e serviços comerciais', 'box', 14, 0);

INSERT IGNORE INTO CategoriasServicos (nome, descricao, icone, ordem_exibicao) VALUES
('Salão de Beleza', 'Cortes, penteados e tratamentos estéticos', 'scissors', 1),
('Reparos Domésticos', 'Serviços de elétrica, encanamento, pintura e construção', 'tools', 2),
('Aulas Particulares', 'Aulas de reforço em diversas disciplinas', 'book-open', 3),
('Distribuição e Entrega', 'Serviços de transporte e entrega de mercadorias', 'truck', 4),
('Serviços de TI', 'Suporte técnico e desenvolvimento', 'monitor', 5),
('Limpeza', 'Serviços de limpeza residencial e comercial', 'home', 6),
('Eventos', 'Organização e serviços para eventos', 'calendar', 7),
('Saúde', 'Serviços de saúde e bem-estar', 'heart', 8),
('Consultoria', 'Serviços de consultoria profissional', 'briefcase', 9),
('Automotivo', 'Serviços mecânicos e automotivos', 'car', 10);

INSERT IGNORE INTO EspecialidadesAdvocacia (nome, descricao, icone, ordem_exibicao) VALUES
('Direito Civil', 'Direito das obrigações, contratos e responsabilidade civil', 'balance-scale', 1),
('Direito Penal', 'Defesa criminal e processo penal', 'gavel', 2),
('Direito Trabalhista', 'Relações de trabalho e direito do trabalho', 'briefcase', 3),
('Direito Familiar', 'Divórcio, guarda de filhos e direito de família', 'heart', 4),
('Direito Imobiliário', 'Questões relacionadas a propriedade e transações imobiliárias', 'home', 5),
('Direito Comercial', 'Direito empresarial e comercial', 'building', 6),
('Direito Tributário', 'Questões fiscais e tributárias', 'calculator', 7),
('Direito Administrativo', 'Direito público e administrativo', 'landmark', 8),
('Direito do Consumidor', 'Proteção aos direitos do consumidor', 'shopping-cart', 9),
('Direito Digital', 'Leis de tecnologia e internet', 'laptop', 10),
('Direito Internacional', 'Questões jurídicas internacionais', 'globe', 11),
('Direito Ambiental', 'Leis ambientais e sustentabilidade', 'leaf', 12),
('Direito da Saúde', 'Questões jurídicas na área da saúde', 'heartbeat', 13),
('Direito Sucessório', 'Heranças e testamentos', 'file-contract', 14);

INSERT IGNORE INTO MetodosEntrega (nome, descricao, prazo_entrega_min, prazo_entrega_max, custo, custo_gratuito_acima, ativo) VALUES
('Entrega Padrão', 'Entrega em domicílio dentro de 3-5 dias úteis', 3, 5, 50.00, 1500.00, true),
('Entrega Expressa', 'Entrega urgente em 1-2 dias úteis', 1, 2, 150.00, 3000.00, true),
('Retirada na Loja', 'Cliente retira o pedido na loja física', 0, 0, 0.00, 0.00, true),
('Entrega no Mesmo Dia', 'Entrega no mesmo dia para pedidos feitos até meio-dia', 0, 1, 250.00, 5000.00, true);

INSERT IGNORE INTO MetodosPagamento (nome, codigo_gateway, conta_recebimento, descricao, tipo, ativo, ordem_exibicao) VALUES
('M-Pesa', 'mpesa', '844196260', 'Pague com M-Pesa Vodacom Moçambique', 'carteira_movel', true, 1),
('E-Mola', 'emola', '869838106', 'Pague com E-Mola Movitel Moçambique', 'carteira_movel', true, 2),
('Millennium BIM', 'bim', '228588164', 'Transferência ou depósito Millennium BIM', 'transferencia', true, 3),
('Cartão de Crédito / Débito', 'cartao', NULL, 'Pague com cartão Visa ou Mastercard', 'cartao', true, 4),
('Dinheiro na Entrega', 'dinheiro', NULL, 'Pague em Meticais (MT) no ato da entrega', 'dinheiro', true, 5);

-- -----------------------------------------------------
-- 15. EVENTOS AGENDADOS PARA MANUTENÇÃO
-- -----------------------------------------------------
DROP EVENT IF EXISTS LimparTokensExpirados;
DROP EVENT IF EXISTS AtualizarEstatisticasDiarias;

DELIMITER //

CREATE EVENT LimparTokensExpirados
ON SCHEDULE EVERY 1 HOUR
DO
BEGIN
    DELETE FROM TokensRedefinicao 
    WHERE data_expiracao < NOW() OR utilizado = true;
    
    DELETE FROM Sessoes 
    WHERE data_expiracao < NOW() OR ativa = false;
END//

CREATE EVENT AtualizarEstatisticasDiarias
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP
DO
BEGIN
    CALL AtualizarEstatisticasLojas();
    
    UPDATE Categorias
-- Lojas c
SET quantidade_lojas = (
SELECT COUNT(*)
FROM Lojas l
WHERE l.categoria_id = c.categoria_id
AND l.ativa = true
);
END//
DELIMITER ;
-- Mensagem de conclusão
SELECT 'Banco de dados Plataforma Hofen Business criado com sucesso!' as Status;