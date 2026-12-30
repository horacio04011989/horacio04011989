-- =================================================================================
-- SCRIPT COMPLETO DO BANCO DE DADOS - PLATAFORMA "HOFEN BUSINESS" (MOÇAMBIQUE)
-- Versão 100% compatível com MySQL 8.0+ e blindada contra duplicação e burlas
-- =================================================================================

CREATE DATABASE IF NOT EXISTS Plataforma_Hofen_Business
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
    nome_completo VARCHAR(255) NOT NULL,
    data_nascimento DATE NOT NULL,
    genero ENUM('Masculino', 'Feminino', 'Outro', 'Prefiro não informar') NOT NULL,
    documento_identificacao VARCHAR(50) NOT NULL UNIQUE,
    tipo_documento ENUM('BI', 'Passaporte', 'DIRE', 'Carta de Condução', 'Outro') NOT NULL DEFAULT 'BI',
    cargo ENUM('Cliente', 'Vendedor', 'Empresa', 'Administrador') NOT NULL DEFAULT 'Cliente',
    bio TEXT,
    foto_perfil VARCHAR(255),
    
    codigo_pais VARCHAR(10) DEFAULT '+258',
    email_principal VARCHAR(255) NOT NULL UNIQUE,
    email_alternativo VARCHAR(255),
    telefone_principal VARCHAR(20) NOT NULL,
    whatsapp VARCHAR(20),
    telefone_alternativo VARCHAR(20),
    
    pais VARCHAR(100) DEFAULT 'Moçambique',
    provincia_id INT NOT NULL,
    cidade_id INT NOT NULL,
    bairro_id INT NOT NULL,
    avenida VARCHAR(150),
    rua VARCHAR(150),
    numero_casa VARCHAR(50),
    complemento TEXT,
    codigo_postal VARCHAR(20),
    
    senha_hash VARCHAR(255) NOT NULL,
    salt VARCHAR(32) NOT NULL,
    pin_seguranca VARCHAR(6),
    pergunta_seguranca TEXT NOT NULL,
    resposta_seguranca_hash VARCHAR(255) NOT NULL,
    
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
    
    perfil_publico BOOLEAN DEFAULT true,
    compartilhar_dados_uso BOOLEAN DEFAULT true,
    cookies_terceiros BOOLEAN DEFAULT false,
    acesso_localizacao BOOLEAN DEFAULT false,
    aceitou_termos_condicoes BOOLEAN DEFAULT false,
    data_aceitacao_termos DATETIME,
    
    conta_verificada BOOLEAN DEFAULT false,
    data_verificacao DATETIME,
    conta_ativa BOOLEAN DEFAULT true,
    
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
    
    email VARCHAR(255) NOT NULL,
    telefone VARCHAR(20) NOT NULL,
    whatsapp VARCHAR(20),
    website VARCHAR(255),
    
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
    
    nuit VARCHAR(50) UNIQUE,
    alvara_funcionamento VARCHAR(100),
    data_registo TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_aprovacao DATETIME,
    aprovada_por INT,
    
    ativa BOOLEAN DEFAULT false,
    motivo_inativacao TEXT,
    showroom_vr_url VARCHAR(500),
    suporta_ar BOOLEAN DEFAULT false,
    
    classificacao_media DECIMAL(3,2) DEFAULT 0,
    quantum_score DECIMAL(3,1) DEFAULT 9.0,
    total_avaliacoes INT DEFAULT 0,
    
    tempo_medio_preparacao INT,
    taxa_entrega_base DECIMAL(10, 2) DEFAULT 50.00,
    pedido_minimo DECIMAL(10, 2) DEFAULT 0.00,
    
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
    
    imagem_principal VARCHAR(255),
    imagens_adicionais TEXT,
    modelo_3d_ar VARCHAR(255),
    
    especificacoes_tecnicas TEXT,
    atributos TEXT,
    
    peso DECIMAL(8, 2),
    altura DECIMAL(8, 2),
    largura DECIMAL(8, 2),
    comprimento DECIMAL(8, 2),
    
    disponivel BOOLEAN DEFAULT true,
    em_destaque BOOLEAN DEFAULT false,
    em_promocao BOOLEAN DEFAULT false,
    permite_entrega BOOLEAN DEFAULT true,
    
    classificacao_media DECIMAL(3,2) DEFAULT 0,
    total_avaliacoes INT DEFAULT 0,
    visualizacoes INT DEFAULT 0,
    vendas INT DEFAULT 0,
    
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
    codigo_gateway VARCHAR(50) UNIQUE,
    conta_recebimento VARCHAR(100),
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
-- 10. COMUNICAÇÃO, TRANSAÇÕES (COM TRAVAS ANTI-BURLA) E SEGURANÇA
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
    
    -- Campos de Auditoria, Entidade/Referência Bancária e Travas Anti-Burlas
    gateway_pagamento VARCHAR(100),
    entidade_pagamento VARCHAR(20),
    referencia_pagamento VARCHAR(30) UNIQUE,
    numero_recibo VARCHAR(30) UNIQUE,
    id_transacao_gateway VARCHAR(191) UNIQUE,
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
USE Plataforma_Hofen_Business;

-- 1. Garantir localizações base (Nampula e Maputo)
INSERT IGNORE INTO Cidades (provincia_id, nome) VALUES 
((SELECT provincia_id FROM Provincias WHERE codigo = 'NPL'), 'Nampula'),
((SELECT provincia_id FROM Provincias WHERE codigo = 'MPTC'), 'Maputo');

INSERT IGNORE INTO Bairros (cidade_id, nome) VALUES 
((SELECT cidade_id FROM Cidades WHERE nome = 'Nampula' LIMIT 1), 'Bairro Central'),
((SELECT cidade_id FROM Cidades WHERE nome = 'Nampula' LIMIT 1), 'Muatala'),
((SELECT cidade_id FROM Cidades WHERE nome = 'Maputo' LIMIT 1), 'Polana Cimento');

-- 2. Garantir Categorias de Produtos
INSERT IGNORE INTO CategoriasProdutos (nome, descricao, icone, ordem_exibicao, ativa) VALUES
('Smartphones & Eletrônicos', 'Telemóveis, computadores e gadgets', 'smartphone', 1, true),
('Moda & Vestuário', 'Roupas, calçados e acessórios', 'shopping-bag', 2, true),
('Eletrodomésticos & Casa', 'Equipamentos para lar e decoração', 'home', 3, true),
('Alimentação & Mercearia', 'Produtos alimentares e bebidas', 'shopping-cart', 4, true),
('Saúde & Beleza', 'Cosméticos e cuidados pessoais', 'heartbeat', 5, true),
('Automotivo & Motorizadas', 'Peças, acessórios e motorizadas', 'car', 6, true);

-- 3. Cadastrar 6 Lojas Parceiras Reais (Nampula & Maputo)
INSERT IGNORE INTO Lojas (
    nome, descricao, categoria_id, proprietario_id, email, telefone, whatsapp,
    provincia_id, cidade_id, bairro_id, avenida, nuit, ativa, data_aprovacao,
    classificacao_media, quantum_score, taxa_entrega_base
) VALUES
('Hofen Tech Nampula', 'Loja oficial de tecnologia, smartphones e informática em Nampula.', 2, 1, 'tech@hofenbusiness.com', '844196260', '844196260',
 (SELECT provincia_id FROM Provincias WHERE codigo='NPL'), (SELECT cidade_id FROM Cidades WHERE nome='Nampula' LIMIT 1), (SELECT bairro_id FROM Bairros WHERE nome='Bairro Central' LIMIT 1),
 'Av. Eduardo Mondlane, 1234', '400123456', true, NOW(), 4.9, 9.8, 50.00),

('Boutique Elegance Moz', 'Moda feminina, masculina e calçados de alta qualidade.', 1, 1, 'moda@hofenbusiness.com', '869838106', '869838106',
 (SELECT provincia_id FROM Provincias WHERE codigo='NPL'), (SELECT cidade_id FROM Cidades WHERE nome='Nampula' LIMIT 1), (SELECT bairro_id FROM Bairros WHERE nome='Bairro Central' LIMIT 1),
 'Av. Paulo Samuel Kankhomba', '400987651', true, NOW(), 4.8, 9.6, 50.00),

('Casa & Conforto Nampula', 'Eletrodomésticos, móveis e decoração moderna para o seu lar.', 3, 1, 'casa@hofenbusiness.com', '844196260', '844196260',
 (SELECT provincia_id FROM Provincias WHERE codigo='NPL'), (SELECT cidade_id FROM Cidades WHERE nome='Nampula' LIMIT 1), (SELECT bairro_id FROM Bairros WHERE nome='Muatala' LIMIT 1),
 'Av. do Trabalho', '400555111', true, NOW(), 4.7, 9.5, 100.00),

('Supermercado Norte Fresco', 'Mercearia completa, produtos frescos e entregas rápidas.', 4, 1, 'nortefresco@hofenbusiness.com', '869838106', '869838106',
 (SELECT provincia_id FROM Provincias WHERE codigo='NPL'), (SELECT cidade_id FROM Cidades WHERE nome='Nampula' LIMIT 1), (SELECT bairro_id FROM Bairros WHERE nome='Bairro Central' LIMIT 1),
 'Rua dos Continuadores', '400333222', true, NOW(), 4.6, 9.4, 50.00),

('Nampula Auto & Moto Parts', 'Motorizadas, capacetes, óleos e peças originais.', 10, 1, 'automoto@hofenbusiness.com', '844196260', '844196260',
 (SELECT provincia_id FROM Provincias WHERE codigo='NPL'), (SELECT cidade_id FROM Cidades WHERE nome='Nampula' LIMIT 1), (SELECT bairro_id FROM Bairros WHERE nome='Muatala' LIMIT 1),
 'EN1 - Saída para Nacala', '400777888', true, NOW(), 4.8, 9.7, 80.00),

('Beleza Natural Moçambique', 'Cosméticos naturais, perfumes e cuidados com a pele.', 7, 1, 'beleza@hofenbusiness.com', '869838106', '869838106',
 (SELECT provincia_id FROM Provincias WHERE codigo='MPTC'), (SELECT cidade_id FROM Cidades WHERE nome='Maputo' LIMIT 1), (SELECT bairro_id FROM Bairros WHERE nome='Polana Cimento' LIMIT 1),
 'Av. Julius Nyerere', '400444999', true, NOW(), 4.9, 9.8, 70.00);

-- 4. Cadastrar 12 Produtos Distribuídos pelas Lojas (imagem_principal vazia para você apontar a pasta local depois)
INSERT IGNORE INTO Produtos (
    loja_id, nome, descricao, preco, preco_original, estoque, sku, categoria_produto_id, marca,
    imagem_principal, peso, altura, especificacoes_tecnicas, atributos, disponivel, em_destaque, em_promocao
) VALUES
((SELECT loja_id FROM Lojas WHERE nome='Hofen Tech Nampula' LIMIT 1), 'Samsung Galaxy S24 Ultra 5G', 'Smartphone topo de gama com S-Pen e câmara 200MP.', 78500.00, 84000.00, 15, 'HB-TECH-001', 1, 'Samsung',
 '', 0.23, 16.2, '{"tipo_produto":"Smartphone","modelo":"SM-S928B","serie_lancamento":"Série S24 / 2024","uso":"Profissional e Fotografia","tipo_material":"Titânio","estilo":"Executivo","publico_alvo":"Adultos","genero":"Unissexo","capacidades":"512GB / 12GB RAM","proporcao":"19.5:9","resolucao":"3120x1440 QHD+"}',
 '{"cor_principal_montra":"Cinza / Prata","cores_disponiveis":["Preto","Cinza / Prata","Dourado"],"tamanho_padrao":"6.8 pol","tamanhos_disponiveis":["6.8 pol"]}', true, true, true),

((SELECT loja_id FROM Lojas WHERE nome='Hofen Tech Nampula' LIMIT 1), 'Laptop HP ProBook 450 G10', 'Portátil empresarial rápido com processador Intel Core i7.', 54000.00, 59500.00, 8, 'HB-TECH-002', 1, 'HP',
 '', 1.79, 2.0, '{"tipo_produto":"Computador Portátil","modelo":"ProBook 450 G10","serie_lancamento":"G10 / 2024","uso":"Escritório e Engenharia","tipo_material":"Alumínio","estilo":"Corporativo","publico_alvo":"Empresas","genero":"Unissexo","capacidades":"1TB SSD / 16GB RAM","proporcao":"16:9","resolucao":"1920x1080 Full HD"}',
 '{"cor_principal_montra":"Cinza / Prata","cores_disponiveis":["Cinza / Prata"],"tamanho_padrao":"15.6 pol","tamanhos_disponiveis":["15.6 pol"]}', true, true, true),

((SELECT loja_id FROM Lojas WHERE nome='Hofen Tech Nampula' LIMIT 1), 'Auscultadores Sony WH-1000XM5', 'Cancelamento de ruído ativo e bateria de 30 horas.', 19500.00, NULL, 20, 'HB-TECH-003', 1, 'Sony',
 '', 0.25, 20.0, '{"tipo_produto":"Áudio Bluetooth","modelo":"WH-1000XM5","serie_lancamento":"XM5","uso":"Viagens e Estúdio","tipo_material":"Polímero e Couro Sintético","estilo":"Moderno","publico_alvo":"Todos","genero":"Unissexo","capacidades":"30h Bateria","proporcao":"N/A","resolucao":"Hi-Res Audio"}',
 '{"cor_principal_montra":"Preto","cores_disponiveis":["Preto","Branco"],"tamanho_padrao":"Ajustável","tamanhos_disponiveis":["Único"]}', true, false, false),

((SELECT loja_id FROM Lojas WHERE nome='Boutique Elegance Moz' LIMIT 1), 'Vestido Executivo Capulana Chic', 'Corte moderno combinando tecido social e capulana moçambicana.', 3200.00, 3800.00, 25, 'HB-MODA-001', 2, 'Hofen Couture',
 '', 0.45, 110.0, '{"tipo_produto":"Vestido Social","modelo":"Capulana Executive","serie_lancamento":"Coleção Nampula 2026","uso":"Trabalho e Eventos","tipo_material":"Algodão Premium e Capulana","estilo":"Afro-Chic","publico_alvo":"Adultos","genero":"Feminino","capacidades":"N/A","proporcao":"Ajustado","resolucao":"N/A"}',
 '{"cor_principal_montra":"Azul","cores_disponiveis":["Azul","Vermelho","Dourado"],"tamanho_padrao":"M","tamanhos_disponiveis":["S","M","L","XL"]}', true, true, true),

((SELECT loja_id FROM Lojas WHERE nome='Boutique Elegance Moz' LIMIT 1), 'Fato Masculino Slim Fit', 'Conjunto blazer e calça de alfaiataria para executivos.', 7500.00, 8900.00, 12, 'HB-MODA-002', 2, 'Milano Moz',
 '', 1.20, 175.0, '{"tipo_produto":"Fato Completo","modelo":"Slim Executive","serie_lancamento":"2026","uso":"Formal e Negócios","tipo_material":"Poliviscose Italiana","estilo":"Clássico","publico_alvo":"Adultos","genero":"Masculino","capacidades":"N/A","proporcao":"Slim Fit","resolucao":"N/A"}',
 '{"cor_principal_montra":"Preto","cores_disponiveis":["Preto","Azul","Cinza / Prata"],"tamanho_padrao":"L","tamanhos_disponiveis":["M","L","XL","XXL"]}', true, false, true),

((SELECT loja_id FROM Lojas WHERE nome='Boutique Elegance Moz' LIMIT 1), 'Ténis Desportivos Air Runner', 'Amortecimento leve ideal para corrida e caminhada.', 4100.00, NULL, 30, 'HB-MODA-003', 2, 'Nike',
 '', 0.65, 12.0, '{"tipo_produto":"Calçado Desportivo","modelo":"Air Runner Pro","serie_lancamento":"2025","uso":"Desporto e Casual","tipo_material":"Malha Respirável","estilo":"Desportivo","publico_alvo":"Jovens e Adultos","genero":"Unissexo","capacidades":"N/A","proporcao":"Padrão","resolucao":"N/A"}',
 '{"cor_principal_montra":"Branco","cores_disponiveis":["Branco","Preto","Vermelho"],"tamanho_padrao":"42","tamanhos_disponiveis":["38","40","42"]}', true, true, false),

((SELECT loja_id FROM Lojas WHERE nome='Casa & Conforto Nampula' LIMIT 1), 'Geleira Combinada Hisense 320L', 'Eficiência energética A+ com dispensador de água.', 28900.00, 32000.00, 6, 'HB-CASA-001', 3, 'Hisense',
 '', 58.00, 185.0, '{"tipo_produto":"Eletrodoméstico","modelo":"RD-42WC","serie_lancamento":"Inverter 2025","uso":"Doméstico","tipo_material":"Aço Inox","estilo":"Moderno","publico_alvo":"Famílias","genero":"Não Aplicável","capacidades":"320 Litros","proporcao":"Vertical","resolucao":"Painel LED"}',
 '{"cor_principal_montra":"Cinza / Prata","cores_disponiveis":["Cinza / Prata","Branco"],"tamanho_padrao":"320L","tamanhos_disponiveis":["Único"]}', true, true, true),

((SELECT loja_id FROM Lojas WHERE nome='Casa & Conforto Nampula' LIMIT 1), 'Ar Condicionado Split 12000 BTU', 'Refrigeração rápida com modo económico para o clima de Nampula.', 21500.00, NULL, 10, 'HB-CASA-002', 3, 'LG',
 '', 32.00, 30.0, '{"tipo_produto":"Climatização","modelo":"Dual Inverter 12K","serie_lancamento":"2025","uso":"Residencial e Escritório","tipo_material":"ABS e Cobre","estilo":"Minimalista","publico_alvo":"Todos","genero":"Não Aplicável","capacidades":"12.000 BTU","proporcao":"Split","resolucao":"Display Digital"}',
 '{"cor_principal_montra":"Branco","cores_disponiveis":["Branco"],"tamanho_padrao":"12000 BTU","tamanhos_disponiveis":["Único"]}', true, false, false),

((SELECT loja_id FROM Lojas WHERE nome='Supermercado Norte Fresco' LIMIT 1), 'Cesta Básica Familiar Moçambique', 'Arroz 25kg, óleo 5L, açúcar 5kg, farinha de milho 10kg e feijão.', 4650.00, 5100.00, 50, 'HB-ALIM-001', 4, 'Norte Fresco',
 '', 46.00, 45.0, '{"tipo_produto":"Cabaz Alimentar","modelo":"Cabaz Família","serie_lancamento":"Mensal","uso":"Alimentação","tipo_material":"Produtos Nacionais","estilo":"Essencial","publico_alvo":"Famílias","genero":"Não Aplicável","capacidades":"46 kg Total","proporcao":"Caixa Grande","resolucao":"N/A"}',
 '{"cor_principal_montra":"Verde","cores_disponiveis":["Verde"],"tamanho_padrao":"Família","tamanhos_disponiveis":["Único"]}', true, true, true),

((SELECT loja_id FROM Lojas WHERE nome='Nampula Auto & Moto Parts' LIMIT 1), 'Motorizada Lifan 150cc', 'Motorizada económica e resistente para cidade e distrito.', 69000.00, 74000.00, 5, 'HB-MOTO-001', 6, 'Lifan',
 '', 115.00, 112.0, '{"tipo_produto":"Motorizada","modelo":"LF150-2E","serie_lancamento":"2026","uso":"Transporte Urbano e Rural","tipo_material":"Aço Reforçado","estilo":"Utilitário","publico_alvo":"Adultos","genero":"Unissexo","capacidades":"150cc / Tanque 12L","proporcao":"2 Lugares","resolucao":"Painel Analógico/Digital"}',
 '{"cor_principal_montra":"Vermelho","cores_disponiveis":["Vermelho","Preto","Azul"],"tamanho_padrao":"150cc","tamanhos_disponiveis":["Único"]}', true, true, true),

((SELECT loja_id FROM Lojas WHERE nome='Nampula Auto & Moto Parts' LIMIT 1), 'Capacete Integral Certificado', 'Proteção reforçada com viseira anti-risco.', 2400.00, NULL, 18, 'HB-MOTO-002', 6, 'LS2',
 '', 1.40, 28.0, '{"tipo_produto":"Acessório Moto","modelo":"Stream Evo","serie_lancamento":"2025","uso":"Segurança Viária","tipo_material":"Policarbonato","estilo":"Desportivo","publico_alvo":"Adultos","genero":"Unissexo","capacidades":"N/A","proporcao":"Integral","resolucao":"Viseira Transparente"}',
 '{"cor_principal_montra":"Preto","cores_disponiveis":["Preto","Azul","Vermelho"],"tamanho_padrao":"L","tamanhos_disponiveis":["M","L","XL"]}', true, false, false),

((SELECT loja_id FROM Lojas WHERE nome='Beleza Natural Moçambique' LIMIT 1), 'Kit Óleo de Coco & Manteiga de Karité', 'Hidratação profunda 100% orgânica produzida em Moçambique.', 1350.00, 1600.00, 40, 'HB-BEL-001', 5, 'Natura Moz',
 '', 0.80, 18.0, '{"tipo_produto":"Cosmético Natural","modelo":"Kit Orgânico","serie_lancamento":"Eco 2026","uso":"Cuidados Diários","tipo_material":"Extratos Naturais","estilo":"Eco-Friendly","publico_alvo":"Todos","genero":"Unissexo","capacidades":"2x 250ml","proporcao":"Frascos","resolucao":"N/A"}',
 '{"cor_principal_montra":"Verde","cores_disponiveis":["Verde","Branco"],"tamanho_padrao":"500ml","tamanhos_disponiveis":["Único"]}', true, true, true);

-- 5. Cadastrar Serviços Profissionais Reais
INSERT IGNORE INTO Servicos (
    categoria_servico_id, prestador_id, titulo, descricao, preco_hora, preco_fixo,
    duracao_estimada, unidade_duracao, areas_cobertura, experiencia_anos, habilidades, ativo, destacado
) VALUES
(2, 1, 'Instalação Elétrica e Manutenção Residencial', 'Montagem de quadros elétricos, tomadas, iluminação LED e diagnóstico de curto-circuitos em Nampula.', 600.00, 1500.00, 120, 'minutos', 'Nampula Cidade (Central, Muatala, Napipine)', 6, 'Eletricidade Baixa Tensão, Painéis Solares, Iluminação', true, true),
(5, 1, 'Desenvolvimento de Sites, Sistemas e Suporte TI', 'Criação de lojas virtuais, manutenção de computadores e redes empresariais.', 1000.00, 5000.00, 2, 'horas', 'Todo Moçambique (Remoto e Presencial em Nampula)', 8, 'Web Design, Bancos de Dados, Redes, Segurança Digital', true, true),
(4, 1, 'Transporte de Carga e Entregas Expressas Nampula', 'Entrega segura de encomendas, eletrodomésticos e mudanças dentro da cidade e distritos.', NULL, 800.00, 60, 'minutos', 'Nampula Cidade, Nacala, Monapo', 5, 'Logística Rápida, Cargas Frágeis', true, false);

-- 6. Cadastrar Advogados OAM (Incluindo o Advogado da Empresa citado nos Dados Legais)
INSERT IGNORE INTO Advogados (
    cliente_id, oam_numero, provincia_atuacao, experiencia_anos, especialidade_principal_id,
    areas_atuacao, universidade, ano_formatura, escritorio_nome, escritorio_endereco,
    telefone_escritorio, email_profissional, valor_consulta, verificado, ativo
) VALUES
(1, 'OAM-1234/2015', 'Nampula', 11, 6,
 'Direito Comercial, Constituição de Sociedades, Contratos e Direito do Trabalho',
 'Universidade Eduardo Mondlane (UEM)', 2014, 'Nhantumbo & Hofen Consultoria Jurídica',
 'Avenida Eduardo Mondlane, nº 1234, 3º Andar, Cidade de Nampula',
 '844196260', 'juridico@hofenbusiness.co.mz', 2500.00, true, true);

-- 7. Inserir Notificações Iniciais (Para testar o Sino de Notificações)
INSERT INTO Notificacoes (usuario_id, titulo, conteudo, tipo, categoria, url_acao, acao_texto, prioridade) VALUES
(1, 'Bem-vindo à Hofen Business v1.1.0!', 'Explore as 6 lojas parceiras cadastradas em Nampula e Maputo com pagamentos M-Pesa, E-Mola, BIM e BCI.', 'sistema', 'sistema', 'lojas.html', 'Explorar Lojas', 'alta'),
(1, 'Novos Produtos na Vitrine', '12 produtos foram publicados nas lojas Hofen Tech, Boutique Elegance e Casa & Conforto.', 'sistema', 'promocao', 'vitrine.html', 'Ver Vitrine', 'media'),
(1, 'Painel Administrativo Ativo', 'Verifique as transações financeiras e lojas pendentes na aba Definições.', 'sistema', 'seguranca', 'definicoes.html', 'Abrir Painel', 'alta');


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
('M-Pesa (Vodacom)', 'mpesa', '844196260', 'Pagamento móvel instantâneo via M-Pesa', 'carteira_movel', true, 1),
('E-Mola (Movitel)', 'emola', '869838106', 'Pagamento móvel instantâneo via E-Mola', 'carteira_movel', true, 2),
('Millennium BIM', 'bim', '228588164', 'Transferência bancária / Smart IZI Millennium BIM', 'transferencia', true, 3),
('BCI (Banco Comercial e de Investimentos)', 'bci', '13245738110001', 'Transferência bancária / BCI dAqui', 'transferencia', true, 4),
('Cartão de Débito / Crédito', 'cartao', 'POS-ONLINE', 'Visa, Mastercard ou Ponto 24', 'cartao', true, 5),
('Dinheiro na Entrega', 'dinheiro', 'PAGAMENTO-ATO-ENTREGA', 'Pague em Meticais (MT) ao receber', 'dinheiro', true, 6);

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS TransacoesFinanceiras;
SET FOREIGN_KEY_CHECKS = 1;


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
    entidade_pagamento VARCHAR(20),
    referencia_pagamento VARCHAR(30) UNIQUE,
    numero_recibo VARCHAR(30) UNIQUE,
    id_transacao_gateway VARCHAR(191) UNIQUE,
    dados_transacao TEXT,
    
    data_reembolso DATETIME,
    motivo_reembolso TEXT,
    descricao TEXT,
    metadata TEXT,
    
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (loja_id) REFERENCES Lojas(loja_id),
    
    INDEX idx_cliente (cliente_id),
    INDEX idx_status_data (status, data_criacao),
    INDEX idx_referencia (tipo_referencia, referencia_id)
);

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
    
    UPDATE CategoriasLojas c
    SET quantidade_lojas = (
        SELECT COUNT(*) 
        FROM Lojas l 
        WHERE l.categoria_id = c.categoria_id 
        AND l.ativa = true
    );
END//

DELIMITER ;

SET SQL_SAFE_UPDATES = 0;

-- Garantir as 11 Províncias
INSERT IGNORE INTO Provincias (nome, codigo, regiao) VALUES
('Maputo Cidade', 'MPTC', 'Sul'),
('Maputo Província', 'MPTP', 'Sul'),
('Gaza', 'GAZ', 'Sul'),
('Inhambane', 'INH', 'Sul'),
('Sofala', 'SOF', 'Centro'),
('Manica', 'MAN', 'Centro'),
('Tete', 'TET', 'Centro'),
('Zambézia', 'ZAM', 'Centro'),
('Nampula', 'NPL', 'Norte'),
('Cabo Delgado', 'CBD', 'Norte'),
('Niassa', 'NIA', 'Norte');

-- 1. NAMPULA (23 Distritos / Cidades)
INSERT IGNORE INTO Cidades (provincia_id, nome)
SELECT provincia_id, d.nome FROM Provincias CROSS JOIN (
    SELECT 'Nampula (Cidade)' AS nome UNION ALL SELECT 'Nacala Porto' UNION ALL SELECT 'Nacala-a-Velha' UNION ALL
    SELECT 'Angoche' UNION ALL SELECT 'Monapo' UNION ALL SELECT 'Ilha de Moçambique' UNION ALL
    SELECT 'Meconta' UNION ALL SELECT 'Muecate' UNION ALL SELECT 'Mecubúri' UNION ALL
    SELECT 'Murrupula' UNION ALL SELECT 'Mogovolas' UNION ALL SELECT 'Moma' UNION ALL
    SELECT 'Larde' UNION ALL SELECT 'Liúpo' UNION ALL SELECT 'Mogincual' UNION ALL
    SELECT 'Mossuril' UNION ALL SELECT 'Memba' UNION ALL SELECT 'Eráti (Namapa)' UNION ALL
    SELECT 'Nacarôa' UNION ALL SELECT 'Lalaua' UNION ALL SELECT 'Ribáuè' UNION ALL
    SELECT 'Malema' UNION ALL SELECT 'Rapale'
) d WHERE Provincias.codigo = 'NPL';

-- 2. CABO DELGADO (17 Distritos / Cidades)
INSERT IGNORE INTO Cidades (provincia_id, nome)
SELECT provincia_id, d.nome FROM Provincias CROSS JOIN (
    SELECT 'Pemba' AS nome UNION ALL SELECT 'Montepuez' UNION ALL SELECT 'Chiúre' UNION ALL
    SELECT 'Mocímboa da Praia' UNION ALL SELECT 'Palma' UNION ALL SELECT 'Mueda' UNION ALL
    SELECT 'Macomia' UNION ALL SELECT 'Ancuabe' UNION ALL SELECT 'Balama' UNION ALL
    SELECT 'Namuno' UNION ALL SELECT 'Metuge' UNION ALL SELECT 'Mecúfi' UNION ALL
    SELECT 'Quissanga' UNION ALL SELECT 'Ibo' UNION ALL SELECT 'Meluco' UNION ALL
    SELECT 'Muidumbe' UNION ALL SELECT 'Nangade'
) d WHERE Provincias.codigo = 'CBD';

-- 3. NIASSA (16 Distritos / Cidades)
INSERT IGNORE INTO Cidades (provincia_id, nome)
SELECT provincia_id, d.nome FROM Provincias CROSS JOIN (
    SELECT 'Lichinga' AS nome UNION ALL SELECT 'Cuamba' UNION ALL SELECT 'Mandimba' UNION ALL
    SELECT 'Marrupa' UNION ALL SELECT 'Mecanhelas' UNION ALL SELECT 'Metangula (Lago)' UNION ALL
    SELECT 'Sanga' UNION ALL SELECT 'Mavago' UNION ALL SELECT 'Muembe' UNION ALL
    SELECT 'Majune' UNION ALL SELECT 'Ngauma' UNION ALL SELECT 'Nipepe' UNION ALL
    SELECT 'Maúa' UNION ALL SELECT 'Metarica' UNION ALL SELECT 'Mecula' UNION ALL
    SELECT 'Chimbunila'
) d WHERE Provincias.codigo = 'NIA';

-- 4. ZAMBÉZIA (22 Distritos / Cidades)
INSERT IGNORE INTO Cidades (provincia_id, nome)
SELECT provincia_id, d.nome FROM Provincias CROSS JOIN (
    SELECT 'Quelimane' AS nome UNION ALL SELECT 'Gurué' UNION ALL SELECT 'Mocuba' UNION ALL
    SELECT 'Milange' UNION ALL SELECT 'Alto Molócuè' UNION ALL SELECT 'Morrumbala' UNION ALL
    SELECT 'Maganja da Costa' UNION ALL SELECT 'Pebane' UNION ALL SELECT 'Ile' UNION ALL
    SELECT 'Lugela' UNION ALL SELECT 'Namacurra' UNION ALL SELECT 'Nicoadala' UNION ALL
    SELECT 'Inhassunge' UNION ALL SELECT 'Chinde' UNION ALL SELECT 'Luabo' UNION ALL
    SELECT 'Mopeia' UNION ALL SELECT 'Namarroi' UNION ALL SELECT 'Gilé' UNION ALL
    SELECT 'Mulevala' UNION ALL SELECT 'Derre' UNION ALL SELECT 'Molumbo' UNION ALL
    SELECT 'Mocubela'
) d WHERE Provincias.codigo = 'ZAM';

-- 5. TETE (15 Distritos / Cidades)
INSERT IGNORE INTO Cidades (provincia_id, nome)
SELECT provincia_id, d.nome FROM Provincias CROSS JOIN (
    SELECT 'Tete (Cidade)' AS nome UNION ALL SELECT 'Moatize' UNION ALL SELECT 'Cahora-Bassa (Songo)' UNION ALL
    SELECT 'Angónia (Ulongué)' UNION ALL SELECT 'Mutarara' UNION ALL SELECT 'Changara' UNION ALL
    SELECT 'Mágoè' UNION ALL SELECT 'Zumbo' UNION ALL SELECT 'Marávia' UNION ALL
    SELECT 'Chifunde' UNION ALL SELECT 'Macanga' UNION ALL SELECT 'Tsangano' UNION ALL
    SELECT 'Chiuta' UNION ALL SELECT 'Dôa' UNION ALL SELECT 'Marara'
) d WHERE Provincias.codigo = 'TET';

-- 6. MANICA (12 Distritos / Cidades)
INSERT IGNORE INTO Cidades (provincia_id, nome)
SELECT provincia_id, d.nome FROM Provincias CROSS JOIN (
    SELECT 'Chimoio' AS nome UNION ALL SELECT 'Gondola' UNION ALL SELECT 'Manica (Vila)' UNION ALL
    SELECT 'Catandica (Báruè)' UNION ALL SELECT 'Sussundenga' UNION ALL SELECT 'Mossurize (Espungabera)' UNION ALL
    SELECT 'Machaze' UNION ALL SELECT 'Guro' UNION ALL SELECT 'Tambara' UNION ALL
    SELECT 'Macossa' UNION ALL SELECT 'Vanduzi' UNION ALL SELECT 'Macate'
) d WHERE Provincias.codigo = 'MAN';

-- 7. SOFALA (13 Distritos / Cidades)
INSERT IGNORE INTO Cidades (provincia_id, nome)
SELECT provincia_id, d.nome FROM Provincias CROSS JOIN (
    SELECT 'Beira' AS nome UNION ALL SELECT 'Dondo' UNION ALL SELECT 'Nhamatanda' UNION ALL
    SELECT 'Gorongosa' UNION ALL SELECT 'Búzi' UNION ALL SELECT 'Marromeu' UNION ALL
    SELECT 'Caia' UNION ALL SELECT 'Chemba' UNION ALL SELECT 'Maringué' UNION ALL
    SELECT 'Cheringoma (Inhaminga)' UNION ALL SELECT 'Muanza' UNION ALL SELECT 'Chibabava' UNION ALL
    SELECT 'Machanga'
) d WHERE Provincias.codigo = 'SOF';

-- 8. INHAMBANE (14 Distritos / Cidades)
INSERT IGNORE INTO Cidades (provincia_id, nome)
SELECT provincia_id, d.nome FROM Provincias CROSS JOIN (
    SELECT 'Inhambane (Cidade)' AS nome UNION ALL SELECT 'Maxixe' UNION ALL SELECT 'Vilankulo' UNION ALL
    SELECT 'Massinga' UNION ALL SELECT 'Morrumbene' UNION ALL SELECT 'Homoíne' UNION ALL
    SELECT 'Jangamo' UNION ALL SELECT 'Inharrime' UNION ALL SELECT 'Zavala (Quissico)' UNION ALL
    SELECT 'Panda' UNION ALL SELECT 'Funhalouro' UNION ALL SELECT 'Mabote' UNION ALL
    SELECT 'Govuro (Nova Mambone)' UNION ALL SELECT 'Inhassoro'
) d WHERE Provincias.codigo = 'INH';

-- 9. GAZA (14 Distritos / Cidades)
INSERT IGNORE INTO Cidades (provincia_id, nome)
SELECT provincia_id, d.nome FROM Provincias CROSS JOIN (
    SELECT 'Xai-Xai' AS nome UNION ALL SELECT 'Chókwe' UNION ALL SELECT 'Chibuto' UNION ALL
    SELECT 'Bilene (Macia)' UNION ALL SELECT 'Manjacaze' UNION ALL SELECT 'Guijá (Caniçado)' UNION ALL
    SELECT 'Mabalane' UNION ALL SELECT 'Massingir' UNION ALL SELECT 'Chicualacuala' UNION ALL
    SELECT 'Chigubo' UNION ALL SELECT 'Massangena' UNION ALL SELECT 'Limpopo' UNION ALL
    SELECT 'Chongoene' UNION ALL SELECT 'Mapai'
) d WHERE Provincias.codigo = 'GAZ';

-- 10. MAPUTO PROVÍNCIA (8 Distritos / Cidades)
INSERT IGNORE INTO Cidades (provincia_id, nome)
SELECT provincia_id, d.nome FROM Provincias CROSS JOIN (
    SELECT 'Matola' AS nome UNION ALL SELECT 'Marracuene' UNION ALL SELECT 'Boane' UNION ALL
    SELECT 'Manhiça' UNION ALL SELECT 'Namaacha' UNION ALL SELECT 'Moamba' UNION ALL
    SELECT 'Magude' UNION ALL SELECT 'Matutuíne (Bela Vista)'
) d WHERE Provincias.codigo = 'MPTP';

-- 11. MAPUTO CIDADE (7 Distritos Municipais)
INSERT IGNORE INTO Cidades (provincia_id, nome)
SELECT provincia_id, d.nome FROM Provincias CROSS JOIN (
    SELECT 'Maputo - KaMpfumo' AS nome UNION ALL SELECT 'Maputo - Nlhamankulu' UNION ALL
    SELECT 'Maputo - KaMaxaquene' UNION ALL SELECT 'Maputo - KaMavota' UNION ALL
    SELECT 'Maputo - KaMubukwana' UNION ALL SELECT 'Maputo - KaTembe' UNION ALL
    SELECT 'Maputo - KaNyaka'
) d WHERE Provincias.codigo = 'MPTC';

SET SQL_SAFE_UPDATES = 1;

-- Conferir o total inserido agora:
SELECT p.nome AS Provincia, COUNT(c.cidade_id) AS Total_Cidades_Distritos
FROM Provincias p
LEFT JOIN Cidades c ON p.provincia_id = c.provincia_id
GROUP BY p.provincia_id, p.nome
ORDER BY p.provincia_id;


SELECT 'Banco de dados Plataforma_Hofen_Business criado e blindado com sucesso!' as Status;
