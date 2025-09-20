-- Arquivo de script para criar o banco de dados da plataforma de e-commerce "Hofen Business".
-- Este script inclui a criação das tabelas, chaves primárias e chaves estrangeiras.

-- Cria o banco de dados 'hofen_business_db' se ele ainda não existir.
CREATE DATABASE IF NOT EXISTS hofen_business_db;

-- Seleciona o banco de dados para que as próximas operações sejam aplicadas a ele.
USE hofen_business_db;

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
    provincia VARCHAR(100) NOT NULL,
    cidade_distrito VARCHAR(100) NOT NULL,
    bairro VARCHAR(100) NOT NULL,
    codigo_postal VARCHAR(20),
    avenida VARCHAR(150),
    rua VARCHAR(150),
    numero_casa VARCHAR(50),
    complemento TEXT,
    
    -- Informações de Segurança
    senha_hash VARCHAR(255) NOT NULL,
    pin_segurança VARCHAR(6),
    pergunta_seguranca TEXT NOT NULL,
    resposta_seguranca_hash VARCHAR(255) NOT NULL,
    
    -- Preferências da Conta
    receber_notificacoes_email BOOLEAN DEFAULT true,
    receber_notificacoes_sms BOOLEAN DEFAULT false,
    autenticacao_2fatores BOOLEAN DEFAULT false,
    receber_ofertas_promocionais BOOLEAN DEFAULT true,
    aceitou_termos_condicoes BOOLEAN DEFAULT false,
    data_aceitacao_termos DATETIME,
    
    -- Timestamps
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Índices
    INDEX idx_email (email_principal),
    INDEX idx_telefone (telefone_principal),
    INDEX idx_cidade (cidade_distrito),
    INDEX idx_provincia (provincia)
);

-- -----------------------------------------------------
-- Tabela `CategoriasLojas`
-- Categorias das lojas disponíveis na plataforma
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS CategoriasLojas (
    categoria_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    descricao TEXT,
    quantidade_lojas INT DEFAULT 0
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
    
    -- Endereço Físico da Loja
    provincia VARCHAR(100) NOT NULL,
    cidade_distrito VARCHAR(100) NOT NULL,
    bairro VARCHAR(100) NOT NULL,
    endereco_fisico TEXT NOT NULL,
    
    -- Informações de Registo
    nif VARCHAR(50) UNIQUE,
    alvara_funcionamento VARCHAR(100),
    data_registo TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ativa BOOLEAN DEFAULT true,
    
    -- Avaliação
    classificacao_media DECIMAL(3,2) DEFAULT 0,
    total_avaliacoes INT DEFAULT 0,
    
    FOREIGN KEY (categoria_id) REFERENCES CategoriasLojas(categoria_id),
    FOREIGN KEY (proprietario_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_categoria (categoria_id),
    INDEX idx_provincia (provincia),
    INDEX idx_cidade (cidade_distrito)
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
    estoque INT NOT NULL DEFAULT 0,
    sku VARCHAR(100),
    categoria_produto VARCHAR(100),
    marca VARCHAR(100),
    -- Imagens (será armazenado o caminho para as imagens)
    imagem_principal VARCHAR(255),
    imagens_adicionais JSON,
    
    -- Especificações
    especificacoes_tecnicas JSON,
    
    -- Status
    disponivel BOOLEAN DEFAULT true,
    em_destaque BOOLEAN DEFAULT false,
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (loja_id) REFERENCES Lojas(loja_id),
    
    INDEX idx_loja (loja_id),
    INDEX idx_categoria (categoria_produto),
    INDEX idx_preco (preco),
    INDEX idx_sku (sku)
);

-- -----------------------------------------------------
-- Tabela `VariacoesProduto`
-- Variações de produtos (tamanho, cor, etc.)
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS VariacoesProduto (
    variacao_id INT AUTO_INCREMENT PRIMARY KEY,
    produto_id INT NOT NULL,
    tipo_variacao VARCHAR(100) NOT NULL, -- Ex: "Tamanho", "Cor"
    valor_variacao VARCHAR(100) NOT NULL, -- Ex: "P", "M", "Azul", "Vermelho"
    sku VARCHAR(100),
    preco_adicional DECIMAL(10, 2) DEFAULT 0,
    estoque INT DEFAULT 0,
    
    FOREIGN KEY (produto_id) REFERENCES Produtos(produto_id),
    
    INDEX idx_produto (produto_id),
    UNIQUE INDEX uk_produto_variacao (produto_id, tipo_variacao, valor_variacao)
);

-- -----------------------------------------------------
-- Tabela `CategoriasServicos`
-- Categorias de serviços disponíveis
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS CategoriasServicos (
    categoria_servico_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    descricao TEXT,
    icone VARCHAR(100)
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
    duracao_estimada VARCHAR(50),
    -- Área de Cobertura
    areas_cobertura JSON,
    
    -- Qualificações
    experiencia_anos INT,
    certificacoes TEXT,
    
    -- Disponibilidade
    disponibilidade JSON,
    
    -- Avaliação
    classificacao_media DECIMAL(3,2) DEFAULT 0,
    total_avaliacoes INT DEFAULT 0,
    
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (categoria_servico_id) REFERENCES CategoriasServicos(categoria_servico_id),
    FOREIGN KEY (prestador_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_categoria (categoria_servico_id),
    INDEX idx_prestador (prestador_id)
);

-- -----------------------------------------------------
-- Tabela `EspecialidadesAdvocacia`
-- Áreas de especialização em advocacia
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS EspecialidadesAdvocacia (
    especialidade_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    descricao TEXT
);

-- -----------------------------------------------------
-- Tabela `Advogados`
-- Cadastro de advogados e suas especialidades
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Advogados (
    advogado_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL UNIQUE,
    oab_numero VARCHAR(50) NOT NULL UNIQUE,
    experiencia_anos INT,
    especialidade_principal_id INT,
    
    -- Áreas de Atuação
    areas_atuacao JSON,
    
    -- Informações Profissionais
    formacao_academica TEXT,
    especializacoes TEXT,
    
    -- Contacto Profissional
    escritorio_nome VARCHAR(255),
    escritorio_endereco TEXT,
    telefone_escritorio VARCHAR(20),
    email_profissional VARCHAR(255),
    
    -- Honorários
    valor_consulta DECIMAL(10, 2),
    aceita_planos BOOLEAN DEFAULT false,
    
    -- Avaliação
    classificacao_media DECIMAL(3,2) DEFAULT 0,
    total_avaliacoes INT DEFAULT 0,
    
    data_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    verificado BOOLEAN DEFAULT false,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (especialidade_principal_id) REFERENCES EspecialidadesAdvocacia(especialidade_id),
    
    INDEX idx_especialidade (especialidade_principal_id),
    INDEX idx_oab (oab_numero)
);

-- -----------------------------------------------------
-- Tabela `MetodosEntrega`
-- Métodos de entrega disponíveis
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS MetodosEntrega (
    metodo_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    descricao TEXT,
    prazo_entrega VARCHAR(100),
    custo DECIMAL(10, 2) NOT NULL,
    custo_gratuito_acima DECIMAL(10, 2),
    ativo BOOLEAN DEFAULT true,
    regioes_atendidas JSON,
    
    INDEX idx_ativo (ativo)
);

-- -----------------------------------------------------
-- Tabela `Pedidos`
-- Armazena os dados de cada compra realizada.
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Pedidos (
    pedido_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    loja_id INT NOT NULL,
    data_pedido DATETIME NOT NULL,
    status ENUM('pendente', 'confirmado', 'processando', 'enviado', 'entregue', 'cancelado') NOT NULL DEFAULT 'pendente',
    total DECIMAL(12, 2) NOT NULL,
    
    -- Informações de Entrega
    endereco_entrega JSON,
    metodo_entrega_id INT,
    custo_entrega DECIMAL(10, 2) DEFAULT 0,
    data_estimada_entrega DATE,
    
    -- Informações de Pagamento
    metodo_pagamento VARCHAR(100),
    status_pagamento ENUM('pendente', 'processando', 'aprovado', 'falhou', 'reembolsado') DEFAULT 'pendente',
    data_pagamento DATETIME,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (loja_id) REFERENCES Lojas(loja_id),
    FOREIGN KEY (metodo_entrega_id) REFERENCES MetodosEntrega(metodo_id),
    
    INDEX idx_cliente (cliente_id),
    INDEX idx_loja (loja_id),
    INDEX idx_data (data_pedido),
    INDEX idx_status (status)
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
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10, 2) NOT NULL,
    subtotal DECIMAL(12, 2) NOT NULL,
    
    FOREIGN KEY (pedido_id) REFERENCES Pedidos(pedido_id),
    FOREIGN KEY (produto_id) REFERENCES Produtos(produto_id),
    FOREIGN KEY (variacao_id) REFERENCES VariacoesProduto(variacao_id),
    
    INDEX idx_pedido (pedido_id)
);

-- -----------------------------------------------------
-- Tabela `AgendamentosServicos`
-- Agendamento de serviços
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS AgendamentosServicos (
    agendamento_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    servico_id INT NOT NULL,
    prestador_id INT NOT NULL,
    data_agendamento DATETIME NOT NULL,
    duracao_estimada INT, -- em minutos
    status ENUM('pendente', 'confirmado', 'concluido', 'cancelado', 'reagendado') DEFAULT 'pendente',
    endereco_prestacao JSON,
    observacoes TEXT,
    valor_total DECIMAL(10, 2) NOT NULL,
    
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (servico_id) REFERENCES Servicos(servico_id),
    FOREIGN KEY (prestador_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_cliente (cliente_id),
    INDEX idx_prestador (prestador_id),
    INDEX idx_data (data_agendamento)
);

-- -----------------------------------------------------
-- Tabela `ConsultasAdvocacia`
-- Agendamento de consultas com advogados
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS ConsultasAdvocacia (
    consulta_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    advogado_id INT NOT NULL,
    data_consulta DATETIME NOT NULL,
    tipo_consulta ENUM('presencial', 'online', 'telefonica') NOT NULL,
    duracao INT DEFAULT 60, -- em minutos
    status ENUM('pendente', 'confirmada', 'concluida', 'cancelada') DEFAULT 'pendente',
    valor_consulta DECIMAL(10, 2) NOT NULL,
    descricao_caso TEXT,
    
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (advogado_id) REFERENCES Advogados(advogado_id),
    
    INDEX idx_cliente (cliente_id),
    INDEX idx_advogado (advogado_id),
    INDEX idx_data (data_consulta)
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
    classificacao INT NOT NULL CHECK (classificacao BETWEEN 1 AND 5),
    comentario TEXT,
    data_avaliacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    anonima BOOLEAN DEFAULT false,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_entidade (tipo_entidade, entidade_id),
    INDEX idx_cliente (cliente_id),
    INDEX idx_data (data_avaliacao)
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
    valor_minimo_pedido DECIMAL(10, 2) DEFAULT 0,
    usos_maximos INT DEFAULT 1,
    usos_atuais INT DEFAULT 0,
    data_validade_inicio DATE,
    data_validade_fim DATE NOT NULL,
    ativo BOOLEAN DEFAULT true,
    aplicavel_categorias JSON, -- Categorias onde o cupom pode ser aplicado
    aplicavel_lojas JSON, -- Lojas onde o cupom pode ser aplicado
    
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_codigo (codigo),
    INDEX idx_validade (data_validade_fim),
    INDEX idx_ativo (ativo)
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
    data_uso TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cupom_id) REFERENCES CuponsPromocionais(cupom_id),
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (pedido_id) REFERENCES Pedidos(pedido_id),
    
    INDEX idx_cliente (cliente_id),
    INDEX idx_cupom (cupom_id)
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
    data_adicao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (produto_id) REFERENCES Produtos(produto_id),
    FOREIGN KEY (servico_id) REFERENCES Servicos(servico_id),
    FOREIGN KEY (loja_id) REFERENCES Lojas(loja_id),
    
    INDEX idx_cliente (cliente_id),
    CONSTRAINT chk_favorito_tipo CHECK (
        (produto_id IS NOT NULL AND servico_id IS NULL AND loja_id IS NULL) OR
        (produto_id IS NULL AND servico_id IS NOT NULL AND loja_id IS NULL) OR
        (produto_id IS NULL AND servico_id IS NULL AND loja_id IS NOT NULL)
    )
);

-- -----------------------------------------------------
-- Tabela `Mensagens`
-- Mensagens entre usuários e lojas/prestadores
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Mensagens (
    mensagem_id INT AUTO_INCREMENT PRIMARY KEY,
    remetente_id INT NOT NULL,
    destinatario_id INT NOT NULL,
    assunto VARCHAR(255),
    conteudo TEXT NOT NULL,
    lida BOOLEAN DEFAULT false,
    relacionamento_id INT, -- ID do pedido, serviço ou consulta relacionada
    tipo_relacionamento ENUM('pedido', 'servico', 'advocacia', 'geral'),
    
    data_envio TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_remetente (remetente_id),
    INDEX idx_destinatario (destinatario_id),
    INDEX idx_relacionamento (tipo_relacionamento, relacionamento_id)
);

-- -----------------------------------------------------
-- Tabela `Notificacoes`
-- Notificações do sistema para usuários
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Notificacoes (
    notificacao_id INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT NOT NULL,
    titulo VARCHAR(255) NOT NULL,
    conteudo TEXT NOT NULL,
    tipo ENUM('email', 'sms', 'sistema') NOT NULL,
    lida BOOLEAN DEFAULT false,
    url_acao VARCHAR(500),
    
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_leitura DATETIME,
    
    FOREIGN KEY (usuario_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_usuario (usuario_id),
    INDEX idx_tipo (tipo),
    INDEX idx_lida (lida)
);

-- -----------------------------------------------------
-- Tabela `TransacoesFinanceiras`
-- Registro de todas as transações financeiras
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS TransacoesFinanceiras (
    transacao_id INT AUTO_INCREMENT PRIMARY KEY,
    referencia_id INT NOT NULL, -- ID do pedido, agendamento ou consulta
    tipo_referencia ENUM('pedido', 'servico', 'advocacia') NOT NULL,
    cliente_id INT NOT NULL,
    valor DECIMAL(12, 2) NOT NULL,
    metodo_pagamento VARCHAR(100) NOT NULL,
    status ENUM('pendente', 'processando', 'concluido', 'falhou', 'reembolsado') DEFAULT 'pendente',
    gateway_pagamento VARCHAR(100),
    id_transacao_gateway VARCHAR(255),
    dados_transacao JSON,
    
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_cliente (cliente_id),
    INDEX idx_status (status),
    INDEX idx_data (data_criacao)
);

-- -----------------------------------------------------
-- Tabela `HistoricoAuditoria`
-- Registro de alterações importantes no sistema
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS HistoricoAuditoria (
    auditoria_id INT AUTO_INCREMENT PRIMARY KEY,
    tabela_afetada VARCHAR(100) NOT NULL,
    registro_id INT NOT NULL,
    acao ENUM('INSERT', 'UPDATE', 'DELETE') NOT NULL,
    dados_anteriores JSON,
    dados_novos JSON,
    usuario_id INT NOT NULL,
    data_alteracao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ip_address VARCHAR(45),
    
    INDEX idx_tabela (tabela_afetada),
    INDEX idx_data (data_alteracao),
    INDEX idx_usuario (usuario_id)
);

-- -----------------------------------------------------
-- Tabela `LogsAcesso`
-- Registro de acessos e tentativas de login
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS LogsAcesso (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT,
    email_tentativa VARCHAR(255),
    sucesso BOOLEAN DEFAULT false,
    endereco_ip VARCHAR(45),
    user_agent TEXT,
    data_tentativa TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_cliente (cliente_id),
    INDEX idx_sucesso (sucesso),
    INDEX idx_data (data_tentativa)
);

-- -----------------------------------------------------
-- Tabela `TokensRedefinicao`
-- Tokens para redefinição de senha
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS TokensRedefinicao (
    token_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    token VARCHAR(255) NOT NULL UNIQUE,
    data_expiracao TIMESTAMP NOT NULL,
    utilizado BOOLEAN DEFAULT false,
    
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    
    INDEX idx_token (token),
    INDEX idx_expiracao (data_expiracao)
);

-- -----------------------------------------------------
-- INSERÇÃO DADOS INICIAIS - CATEGORIAS DE LOJAS
-- -----------------------------------------------------
INSERT INTO CategoriasLojas (nome, descricao, quantidade_lojas) VALUES
('Moda & Vestuário', 'Roupas, calçados e acessórios fashion', 135),
('Eletrônicos', 'Dispositivos eletrônicos e tecnologia', 85),
('Eletrodomésticos', 'Aparelhos eletrodomésticos para casa', 29),
('Casa & Decoração', 'Móveis e artigos para decoração', 70),
('Alimentação', 'Supermercados, mercearias e produtos alimentares', 65),
('Restaurantes', 'Estabelecimentos de alimentação', 65),
('Saúde & Beleza', 'Cosméticos, produtos de beleza e farmácia', 52),
('Esportes', 'Artigos esportivos e equipamentos', 40),
('Livros e Educação', 'Livrarias e material educacional', 28),
('Automotivo', 'Peças e acessórios para automóveis', 28),
('Pet Shop', 'Produtos e serviços para animais de estimação', 16),
('Joias & Acessórios', 'Jóias, relógios e acessórios finos', 15),
('Motorizadas', 'Motos, scooters e acessórios', 20);

-- -----------------------------------------------------
-- INSERÇÃO DADOS INICIAIS - CATEGORIAS DE SERVIÇOS
-- -----------------------------------------------------
INSERT INTO CategoriasServicos (nome, descricao, icone) VALUES
('Salão de Beleza', 'Cortes, penteados e tratamentos estéticos', 'scissors'),
('Reparos Domésticos', 'Serviços de elétrica, encanamento, pintura e construção', 'tools'),
('Aulas Particulares', 'Aulas de reforço em diversas disciplinas', 'book-open'),
('Distribuição e Entrega', 'Serviços de transporte e entrega de mercadorias', 'truck'),
('Serviços de TI', 'Suporte técnico e desenvolvimento', 'monitor'),
('Limpeza', 'Serviços de limpeza residencial e comercial', 'home'),
('Eventos', 'Organização e serviços para eventos', 'calendar'),
('Saúde', 'Serviços de saúde e bem-estar', 'heart'),
('Consultoria', 'Serviços de consultoria profissional', 'briefcase'),
('Automotivo', 'Serviços mecânicos e automotivos', 'car');

-- -----------------------------------------------------
-- INSERÇÃO DADOS INICIAIS - ESPECIALIDADES ADVOCACIA
-- -----------------------------------------------------
INSERT INTO EspecialidadesAdvocacia (nome, descricao) VALUES
('Direito Civil', 'Direito das obrigações, contratos e responsabilidade civil'),
('Direito Penal', 'Defesa criminal e processo penal'),
('Direito Trabalhista', 'Relações de trabalho e direito do trabalho'),
('Direito Familiar', 'Divórcio, guarda de filhos e direito de família'),
('Direito Imobiliário', 'Questões relacionadas a propriedade e transações imobiliárias'),
('Direito Comercial', 'Direito empresarial e comercial'),
('Direito Tributário', 'Questões fiscais e tributárias'),
('Direito Administrativo', 'Direito público e administrativo'),
('Direito do Consumidor', 'Proteção aos direitos do consumidor'),
('Direito Digital', 'Leis de tecnologia e internet'),
('Direito Internacional', 'Questões jurídicas internacionais'),
('Direito Ambiental', 'Leis ambientais e sustentabilidade'),
('Direito da Saúde', 'Questões jurídicas na área da saúde'),
('Direito Sucessório', 'Heranças e testamentos');

-- -----------------------------------------------------
-- INSERÇÃO DADOS INICIAIS - MÉTODOS DE ENTREGA
-- -----------------------------------------------------
INSERT INTO MetodosEntrega (nome, descricao, prazo_entrega, custo, custo_gratuito_acima, ativo) VALUES
('Entrega Padrão', 'Entrega em domicílio dentro de 3-5 dias úteis', '3-5 dias úteis', 5.99, 50.00, true),
('Entrega Expressa', 'Entrega urgente em 1-2 dias úteis', '1-2 dias úteis', 12.99, 100.00, true),
('Retirada na Loja', 'Cliente retira o pedido na loja física', 'Imediato', 0.00, 0.00, true),
('Entrega no Mesmo Dia', 'Entrega no mesmo dia para pedidos feitos até meio-dia', 'No mesmo dia', 19.99, 150.00, true);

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
            WHERE tipo_entidade = 'loja' AND entidade_id = NEW.entidade_id
        ),
        total_avaliacoes = (
            SELECT COUNT(*) 
            FROM Avaliacoes 
            WHERE tipo_entidade = 'loja' AND entidade_id = NEW.entidade_id
        )
        WHERE loja_id = NEW.entidade_id;
        
    ELSEIF NEW.tipo_entidade = 'servico' THEN
        UPDATE Servicos 
        SET classificacao_media = (
            SELECT AVG(classificacao) 
            FROM Avaliacoes 
            WHERE tipo_entidade = 'servico' AND entidade_id = NEW.entidade_id
        ),
        total_avaliacoes = (
            SELECT COUNT(*) 
            FROM Avaliacoes 
            WHERE tipo_entidade = 'servico' AND entidade_id = NEW.entidade_id
        )
        WHERE servico_id = NEW.entidade_id;
        
    ELSEIF NEW.tipo_entidade = 'advogado' THEN
        UPDATE Advogados 
        SET classificacao_media = (
            SELECT AVG(classificacao) 
            FROM Avaliacoes 
            WHERE tipo_entidade = 'advogado' AND entidade_id = NEW.entidade_id
        ),
        total_avaliacoes = (
            SELECT COUNT(*) 
            FROM Avaliacoes 
            WHERE tipo_entidade = 'advogado' AND entidade_id = NEW.entidade_id
        )
        WHERE advogado_id = NEW.entidade_id;
    END IF;
END//

-- Trigger para atualizar estoque após pedido
CREATE TRIGGER after_pedido_concluido
AFTER UPDATE ON Pedidos
FOR EACH ROW
BEGIN
    IF OLD.status != 'entregue' AND NEW.status = 'entregue' THEN
        UPDATE Produtos p
        JOIN ItensPedido ip ON p.produto_id = ip.produto_id
        SET p.estoque = p.estoque - ip.quantidade
        WHERE ip.pedido_id = NEW.pedido_id;
        
        -- Atualizar estoque de variações se aplicável
        UPDATE VariacoesProduto vp
        JOIN ItensPedido ip ON vp.variacao_id = ip.variacao_id
        SET vp.estoque = vp.estoque - ip.quantidade
        WHERE ip.pedido_id = NEW.pedido_id AND ip.variacao_id IS NOT NULL;
    END IF;
END//

-- Procedure para gerar relatório de vendas
CREATE PROCEDURE RelatorioVendasPorPeriodo(IN data_inicio DATE, IN data_fim DATE)
BEGIN
    SELECT 
        DATE(p.data_pedido) as data,
        COUNT(*) as total_pedidos,
        SUM(p.total) as valor_total,
        AVG(p.total) as valor_medio
    FROM Pedidos p
    WHERE DATE(p.data_pedido) BETWEEN data_inicio AND data_fim
    GROUP BY DATE(p.data_pedido)
    ORDER BY data;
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
    l.provincia,
    l.cidade_distrito,
    l.bairro,
    l.ativa,
    COUNT(p.produto_id) as total_produtos
FROM Lojas l
JOIN CategoriasLojas c ON l.categoria_id = c.categoria_id
LEFT JOIN Produtos p ON l.loja_id = p.loja_id
GROUP BY l.loja_id;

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
    c.cidade_distrito
FROM Servicos s
JOIN CategoriasServicos cs ON s.categoria_servico_id = cs.categoria_servico_id
JOIN Clientes c ON s.prestador_id = c.cliente_id;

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
    l.total_avaliacoes
FROM Lojas l
JOIN CategoriasLojas c ON l.categoria_id = c.categoria_id
LEFT JOIN Produtos pr ON l.loja_id = pr.loja_id
LEFT JOIN ItensPedido ip ON pr.produto_id = ip.produto_id
LEFT JOIN Pedidos p ON ip.pedido_id = p.pedido_id
GROUP BY l.loja_id;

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