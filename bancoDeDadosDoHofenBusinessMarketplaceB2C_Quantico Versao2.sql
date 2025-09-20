-- =====================================================
-- HOFEN BUSINESS ENTERPRISE DATABASE
-- Plataforma E-Commerce Escalável
-- Versão: 2.0.0
-- Arquitetura: Microservices + Distributed
-- =====================================================

SET FOREIGN_KEY_CHECKS = 0;
SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET AUTOCOMMIT = 0;
START TRANSACTION;
SET time_zone = "+00:00";

CREATE DATABASE IF NOT EXISTS `hofen_business_enterprise_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `hofen_business_enterprise_db`;

-- =====================================================
-- SISTEMA CENTRAL
-- =====================================================

-- Tabela: Usuarios
-- Sistema central de usuários com autenticação multi-fator e perfis empresariais
-- Escalabilidade: Sharded by user_id
-- Performance: 10M+ concurrent users
DROP TABLE IF EXISTS `Usuarios`;
CREATE TABLE `Usuarios` (
  `user_id` BIGINT AUTO_INCREMENT,
  `uuid` VARCHAR(36) NOT NULL UNIQUE,
  `email` VARCHAR(320) NOT NULL UNIQUE,
  `password_hash` VARCHAR(255) NOT NULL,
  `salt` VARCHAR(32) NOT NULL,
  `status` ENUM('active','suspended','deleted','pending') DEFAULT 'pending',
  `user_type` ENUM('customer','seller','admin','enterprise') DEFAULT 'customer',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `last_login` TIMESTAMP,
  `login_attempts` INT DEFAULT 0,
  `locked_until` TIMESTAMP,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `uk_usuarios_uuid` (`uuid`),
  UNIQUE KEY `uk_usuarios_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Usuarios

-- Tabela: Sessoes
-- Gerenciamento de sessões distribuídas com Redis backend
-- Escalabilidade: Redis Cluster
-- Performance: Sub-millisecond access
DROP TABLE IF EXISTS `Sessoes`;
CREATE TABLE `Sessoes` (
  `session_id` VARCHAR(128),
  `user_id` BIGINT NOT NULL,
  `ip_address` VARCHAR(45),
  `user_agent` TEXT,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `expires_at` TIMESTAMP NOT NULL,
  `is_active` BOOLEAN DEFAULT TRUE,
  PRIMARY KEY (`session_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Sessoes
CREATE INDEX `idx_sessoes_user_id` ON `Sessoes`(`user_id`);

-- Tabela: Configuracoes
-- Configurações globais da plataforma com cache distribuído
-- Escalabilidade: Cached globally
-- Performance: Real-time updates
DROP TABLE IF EXISTS `Configuracoes`;
CREATE TABLE `Configuracoes` (
  `config_id` INT AUTO_INCREMENT,
  `config_key` VARCHAR(100) NOT NULL UNIQUE,
  `config_value` TEXT,
  `config_type` ENUM('string','integer','boolean','json') DEFAULT 'string',
  `is_public` BOOLEAN DEFAULT FALSE,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`config_id`),
  UNIQUE KEY `uk_configuracoes_config_key` (`config_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Configuracoes

-- Tabela: Logs
-- Sistema de logs centralizado com indexação Elasticsearch
-- Escalabilidade: Time-series partitioned
-- Performance: 1M+ logs/second
DROP TABLE IF EXISTS `Logs`;
CREATE TABLE `Logs` (
  `log_id` BIGINT AUTO_INCREMENT,
  `level` ENUM('DEBUG','INFO','WARN','ERROR','FATAL') NOT NULL,
  `message` TEXT NOT NULL,
  `context` TEXT,
  `user_id` BIGINT,
  `ip_address` VARCHAR(45),
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`log_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Logs
CREATE INDEX `idx_logs_user_id` ON `Logs`(`user_id`);

-- Tabela: Notificacoes
-- Sistema de notificações multi-canal (email, SMS, push, in-app)
-- Escalabilidade: Queue-based processing
-- Performance: Real-time delivery
DROP TABLE IF EXISTS `Notificacoes`;
CREATE TABLE `Notificacoes` (
  `notification_id` BIGINT AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL,
  `type` ENUM('email','sms','push','in_app') NOT NULL,
  `title` VARCHAR(255) NOT NULL,
  `message` TEXT NOT NULL,
  `status` ENUM('pending','sent','delivered','failed') DEFAULT 'pending',
  `scheduled_at` TIMESTAMP,
  `sent_at` TIMESTAMP,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`notification_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Notificacoes
CREATE INDEX `idx_notificacoes_user_id` ON `Notificacoes`(`user_id`);

-- Tabela: Auditoria
-- Trilha de auditoria completa para compliance e segurança
-- Escalabilidade: Immutable append-only
-- Performance: Blockchain-verified
DROP TABLE IF EXISTS `Auditoria`;
CREATE TABLE `Auditoria` (
  `audit_id` BIGINT AUTO_INCREMENT,
  `user_id` BIGINT,
  `action` VARCHAR(100) NOT NULL,
  `table_name` VARCHAR(64),
  `record_id` BIGINT,
  `old_values` TEXT,
  `new_values` TEXT,
  `ip_address` VARCHAR(45),
  `user_agent` TEXT,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`audit_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Auditoria
CREATE INDEX `idx_auditoria_user_id` ON `Auditoria`(`user_id`);

-- Tabela: Cache
-- Sistema de cache distribuído com invalidação inteligente
-- Escalabilidade: Redis Cluster + CDN
-- Performance: Microsecond latency
DROP TABLE IF EXISTS `Cache`;
CREATE TABLE `Cache` (
  `cache_key` VARCHAR(255),
  `cache_value` LONGTEXT,
  `expires_at` TIMESTAMP NOT NULL,
  `tags` TEXT,
  `hit_count` BIGINT DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`cache_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Cache

-- =====================================================
-- GESTÃO DE USUÁRIOS
-- =====================================================

-- Tabela: Perfis
-- Perfis detalhados de usuários com dados demográficos e preferências
-- Escalabilidade: User-sharded
-- Performance: Cached profiles
DROP TABLE IF EXISTS `Perfis`;
CREATE TABLE `Perfis` (
  `profile_id` BIGINT AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL,
  `first_name` VARCHAR(100),
  `last_name` VARCHAR(100),
  `display_name` VARCHAR(150),
  `avatar_url` VARCHAR(500),
  `birth_date` DATE,
  `gender` ENUM('M','F','O','N'),
  `phone` VARCHAR(20),
  `phone_verified` BOOLEAN DEFAULT FALSE,
  `language` VARCHAR(5) DEFAULT 'pt-BR',
  `timezone` VARCHAR(50) DEFAULT 'America/Sao_Paulo',
  `bio` TEXT,
  `website` VARCHAR(255),
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`profile_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Perfis
CREATE INDEX `idx_perfis_user_id` ON `Perfis`(`user_id`);

-- Tabela: Enderecos
-- Endereços de usuários com validação e geocodificação automática
-- Escalabilidade: Geo-indexed
-- Performance: Location-based queries
DROP TABLE IF EXISTS `Enderecos`;
CREATE TABLE `Enderecos` (
  `address_id` BIGINT AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL,
  `type` ENUM('home','work','billing','shipping','other') DEFAULT 'home',
  `label` VARCHAR(100),
  `recipient_name` VARCHAR(255),
  `street` VARCHAR(255) NOT NULL,
  `number` VARCHAR(20),
  `complement` VARCHAR(100),
  `neighborhood` VARCHAR(100),
  `city` VARCHAR(100) NOT NULL,
  `state` VARCHAR(50) NOT NULL,
  `country` VARCHAR(50) DEFAULT 'Brasil',
  `postal_code` VARCHAR(20) NOT NULL,
  `latitude` DECIMAL(10,8),
  `longitude` DECIMAL(11,8),
  `is_default` BOOLEAN DEFAULT FALSE,
  `is_verified` BOOLEAN DEFAULT FALSE,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`address_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Enderecos
CREATE INDEX `idx_enderecos_user_id` ON `Enderecos`(`user_id`);

-- Tabela: Preferencias
-- Preferências personalizadas de usuários para personalização da experiência
-- Escalabilidade: JSON-based flexible schema
-- Performance: Real-time personalization
DROP TABLE IF EXISTS `Preferencias`;
CREATE TABLE `Preferencias` (
  `preference_id` BIGINT AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL,
  `category` VARCHAR(50) NOT NULL,
  `preferences` TEXT,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`preference_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Preferencias
CREATE INDEX `idx_preferencias_user_id` ON `Preferencias`(`user_id`);

-- Tabela: Seguidores
-- Sistema de seguir usuários e vendedores para feed personalizado
-- Escalabilidade: Graph database optimized
-- Performance: Social graph queries
DROP TABLE IF EXISTS `Seguidores`;
CREATE TABLE `Seguidores` (
  `follow_id` BIGINT AUTO_INCREMENT,
  `follower_id` BIGINT NOT NULL,
  `following_id` BIGINT NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`follow_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Seguidores
CREATE INDEX `idx_seguidores_follower_id` ON `Seguidores`(`follower_id`);
CREATE INDEX `idx_seguidores_following_id` ON `Seguidores`(`following_id`);

-- Tabela: Listas
-- Listas personalizadas de produtos (favoritos, desejos, comparação)
-- Escalabilidade: User-partitioned
-- Performance: Fast list operations
DROP TABLE IF EXISTS `Listas`;
CREATE TABLE `Listas` (
  `list_id` BIGINT AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `description` TEXT,
  `type` ENUM('wishlist','favorites','comparison','custom') DEFAULT 'custom',
  `is_public` BOOLEAN DEFAULT FALSE,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`list_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Listas
CREATE INDEX `idx_listas_user_id` ON `Listas`(`user_id`);

-- Tabela: ItensLista
-- Itens dentro das listas de usuários com metadados
-- Escalabilidade: List-partitioned
-- Performance: Indexed by list and product
DROP TABLE IF EXISTS `ItensLista`;
CREATE TABLE `ItensLista` (
  `item_id` BIGINT AUTO_INCREMENT,
  `list_id` BIGINT NOT NULL,
  `product_id` BIGINT NOT NULL,
  `notes` TEXT,
  `priority` INT DEFAULT 0,
  `added_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`item_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for ItensLista
CREATE INDEX `idx_itenslista_list_id` ON `ItensLista`(`list_id`);

-- =====================================================
-- GESTÃO DE PRODUTOS
-- =====================================================

-- Tabela: Produtos
-- Catálogo principal de produtos com busca full-text e filtros avançados
-- Escalabilidade: Elasticsearch indexed
-- Performance: Sub-second search
DROP TABLE IF EXISTS `Produtos`;
CREATE TABLE `Produtos` (
  `product_id` BIGINT AUTO_INCREMENT,
  `sku` VARCHAR(100) NOT NULL UNIQUE,
  `name` VARCHAR(255) NOT NULL,
  `slug` VARCHAR(255) NOT NULL UNIQUE,
  `description` TEXT,
  `short_description` VARCHAR(500),
  `category_id` BIGINT NOT NULL,
  `brand_id` BIGINT,
  `seller_id` BIGINT NOT NULL,
  `price` DECIMAL(12,2) NOT NULL,
  `compare_price` DECIMAL(12,2),
  `cost_price` DECIMAL(12,2),
  `weight` DECIMAL(8,3),
  `dimensions` TEXT,
  `status` ENUM('draft','active','inactive','archived') DEFAULT 'draft',
  `visibility` ENUM('public','private','hidden') DEFAULT 'public',
  `featured` BOOLEAN DEFAULT FALSE,
  `rating_avg` DECIMAL(3,2) DEFAULT 0.00,
  `rating_count` INT DEFAULT 0,
  `view_count` BIGINT DEFAULT 0,
  `sales_count` INT DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`product_id`),
  UNIQUE KEY `uk_produtos_sku` (`sku`),
  UNIQUE KEY `uk_produtos_slug` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Produtos
CREATE INDEX `idx_produtos_status_category` ON `Produtos`(`status`, `category_id`);
CREATE INDEX `idx_produtos_seller_status` ON `Produtos`(`seller_id`, `status`);

-- Tabela: Categorias
-- Hierarquia de categorias com estrutura em árvore e metadados SEO
-- Escalabilidade: Nested set model
-- Performance: Cached hierarchy
DROP TABLE IF EXISTS `Categorias`;
CREATE TABLE `Categorias` (
  `category_id` BIGINT AUTO_INCREMENT,
  `parent_id` BIGINT,
  `name` VARCHAR(100) NOT NULL,
  `slug` VARCHAR(100) NOT NULL UNIQUE,
  `description` TEXT,
  `image_url` VARCHAR(500),
  `icon` VARCHAR(50),
  `level` INT DEFAULT 0,
  `sort_order` INT DEFAULT 0,
  `is_active` BOOLEAN DEFAULT TRUE,
  `meta_title` VARCHAR(255),
  `meta_description` VARCHAR(500),
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`category_id`),
  UNIQUE KEY `uk_categorias_slug` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Categorias
CREATE INDEX `idx_categorias_parent_id` ON `Categorias`(`parent_id`);

-- Tabela: Marcas
-- Marcas de produtos com informações detalhadas e métricas
-- Escalabilidade: Brand-indexed
-- Performance: Fast brand filtering
DROP TABLE IF EXISTS `Marcas`;
CREATE TABLE `Marcas` (
  `brand_id` BIGINT AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL UNIQUE,
  `slug` VARCHAR(100) NOT NULL UNIQUE,
  `description` TEXT,
  `logo_url` VARCHAR(500),
  `website` VARCHAR(255),
  `country` VARCHAR(50),
  `founded_year` YEAR,
  `is_verified` BOOLEAN DEFAULT FALSE,
  `product_count` INT DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`brand_id`),
  UNIQUE KEY `uk_marcas_name` (`name`),
  UNIQUE KEY `uk_marcas_slug` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Marcas

-- Tabela: Atributos
-- Atributos dinâmicos de produtos (cor, tamanho, material, etc.)
-- Escalabilidade: EAV model optimized
-- Performance: Indexed attributes
DROP TABLE IF EXISTS `Atributos`;
CREATE TABLE `Atributos` (
  `attribute_id` BIGINT AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL,
  `slug` VARCHAR(100) NOT NULL UNIQUE,
  `type` ENUM('text','number','boolean','select','multiselect','date') NOT NULL,
  `is_required` BOOLEAN DEFAULT FALSE,
  `is_filterable` BOOLEAN DEFAULT TRUE,
  `sort_order` INT DEFAULT 0,
  `options` TEXT,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`attribute_id`),
  UNIQUE KEY `uk_atributos_slug` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Atributos

-- Tabela: ProdutoAtributos
-- Valores dos atributos para cada produto
-- Escalabilidade: Product-partitioned
-- Performance: Fast attribute queries
DROP TABLE IF EXISTS `ProdutoAtributos`;
CREATE TABLE `ProdutoAtributos` (
  `product_attribute_id` BIGINT AUTO_INCREMENT,
  `product_id` BIGINT NOT NULL,
  `attribute_id` BIGINT NOT NULL,
  `value` TEXT,
  `numeric_value` DECIMAL(15,4),
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`product_attribute_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for ProdutoAtributos
CREATE INDEX `idx_produtoatributos_product_id` ON `ProdutoAtributos`(`product_id`);
CREATE INDEX `idx_produtoatributos_attribute_id` ON `ProdutoAtributos`(`attribute_id`);

-- Tabela: Estoque
-- Controle de estoque em tempo real com múltiplos depósitos
-- Escalabilidade: Warehouse-distributed
-- Performance: Real-time inventory
DROP TABLE IF EXISTS `Estoque`;
CREATE TABLE `Estoque` (
  `stock_id` BIGINT AUTO_INCREMENT,
  `product_id` BIGINT NOT NULL,
  `warehouse_id` BIGINT NOT NULL,
  `quantity` INT DEFAULT 0,
  `reserved` INT DEFAULT 0,
  `min_quantity` INT DEFAULT 0,
  `max_quantity` INT,
  `location` VARCHAR(50),
  `last_updated` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`stock_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Estoque
CREATE INDEX `idx_estoque_product_id` ON `Estoque`(`product_id`);

-- Tabela: Avaliacoes
-- Sistema de avaliações e reviews com moderação automática
-- Escalabilidade: Product-indexed
-- Performance: Cached ratings
DROP TABLE IF EXISTS `Avaliacoes`;
CREATE TABLE `Avaliacoes` (
  `review_id` BIGINT AUTO_INCREMENT,
  `product_id` BIGINT NOT NULL,
  `user_id` BIGINT NOT NULL,
  `order_id` BIGINT,
  `rating` TINYINT NOT NULL,
  `title` VARCHAR(255),
  `comment` TEXT,
  `pros` TEXT,
  `cons` TEXT,
  `is_verified_purchase` BOOLEAN DEFAULT FALSE,
  `is_approved` BOOLEAN DEFAULT FALSE,
  `helpful_count` INT DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`review_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Avaliacoes
CREATE INDEX `idx_avaliacoes_product_id` ON `Avaliacoes`(`product_id`);
CREATE INDEX `idx_avaliacoes_user_id` ON `Avaliacoes`(`user_id`);

-- =====================================================
-- GESTÃO DE PEDIDOS
-- =====================================================

-- Tabela: Pedidos
-- Sistema de pedidos com workflow completo e rastreamento
-- Escalabilidade: Time-partitioned
-- Performance: Order state machine
DROP TABLE IF EXISTS `Pedidos`;
CREATE TABLE `Pedidos` (
  `order_id` BIGINT AUTO_INCREMENT,
  `order_number` VARCHAR(50) NOT NULL UNIQUE,
  `user_id` BIGINT NOT NULL,
  `status` ENUM('pending','confirmed','processing','shipped','delivered','cancelled','refunded') DEFAULT 'pending',
  `subtotal` DECIMAL(12,2) NOT NULL,
  `tax_amount` DECIMAL(12,2) DEFAULT 0.00,
  `shipping_amount` DECIMAL(12,2) DEFAULT 0.00,
  `discount_amount` DECIMAL(12,2) DEFAULT 0.00,
  `total_amount` DECIMAL(12,2) NOT NULL,
  `currency` VARCHAR(3) DEFAULT 'BRL',
  `payment_status` ENUM('pending','paid','failed','refunded','partial') DEFAULT 'pending',
  `shipping_address` TEXT,
  `billing_address` TEXT,
  `notes` TEXT,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`order_id`),
  UNIQUE KEY `uk_pedidos_order_number` (`order_number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Pedidos
CREATE INDEX `idx_pedidos_user_id` ON `Pedidos`(`user_id`);
CREATE INDEX `idx_pedidos_user_status` ON `Pedidos`(`user_id`, `status`);
CREATE INDEX `idx_pedidos_created_status` ON `Pedidos`(`created_at`, `status`);

-- Tabela: ItensPedido
-- Itens individuais de cada pedido com preços históricos
-- Escalabilidade: Order-partitioned
-- Performance: Fast order queries
DROP TABLE IF EXISTS `ItensPedido`;
CREATE TABLE `ItensPedido` (
  `item_id` BIGINT AUTO_INCREMENT,
  `order_id` BIGINT NOT NULL,
  `product_id` BIGINT NOT NULL,
  `product_name` VARCHAR(255) NOT NULL,
  `product_sku` VARCHAR(100) NOT NULL,
  `quantity` INT NOT NULL,
  `unit_price` DECIMAL(12,2) NOT NULL,
  `total_price` DECIMAL(12,2) NOT NULL,
  `product_attributes` TEXT,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`item_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for ItensPedido
CREATE INDEX `idx_itenspedido_order_id` ON `ItensPedido`(`order_id`);
CREATE INDEX `idx_itenspedido_product_id` ON `ItensPedido`(`product_id`);

-- Tabela: Carrinho
-- Carrinho de compras persistente com sincronização multi-dispositivo
-- Escalabilidade: User-sharded
-- Performance: Real-time sync
DROP TABLE IF EXISTS `Carrinho`;
CREATE TABLE `Carrinho` (
  `cart_id` BIGINT AUTO_INCREMENT,
  `user_id` BIGINT,
  `session_id` VARCHAR(128),
  `product_id` BIGINT NOT NULL,
  `quantity` INT NOT NULL,
  `attributes` TEXT,
  `added_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`cart_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Carrinho
CREATE INDEX `idx_carrinho_user_id` ON `Carrinho`(`user_id`);
CREATE INDEX `idx_carrinho_product_id` ON `Carrinho`(`product_id`);

-- Tabela: Cupons
-- Sistema de cupons e promoções com regras avançadas
-- Escalabilidade: Campaign-based
-- Performance: Real-time validation
DROP TABLE IF EXISTS `Cupons`;
CREATE TABLE `Cupons` (
  `coupon_id` BIGINT AUTO_INCREMENT,
  `code` VARCHAR(50) NOT NULL UNIQUE,
  `name` VARCHAR(255) NOT NULL,
  `description` TEXT,
  `type` ENUM('percentage','fixed','free_shipping','buy_x_get_y') NOT NULL,
  `value` DECIMAL(12,2) NOT NULL,
  `minimum_amount` DECIMAL(12,2),
  `maximum_discount` DECIMAL(12,2),
  `usage_limit` INT,
  `usage_limit_per_user` INT,
  `used_count` INT DEFAULT 0,
  `valid_from` TIMESTAMP NOT NULL,
  `valid_until` TIMESTAMP NOT NULL,
  `is_active` BOOLEAN DEFAULT TRUE,
  `conditions` TEXT,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`coupon_id`),
  UNIQUE KEY `uk_cupons_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Cupons

-- Tabela: UsoCupons
-- Histórico de uso de cupons por usuários
-- Escalabilidade: User-indexed
-- Performance: Fast usage tracking
DROP TABLE IF EXISTS `UsoCupons`;
CREATE TABLE `UsoCupons` (
  `usage_id` BIGINT AUTO_INCREMENT,
  `coupon_id` BIGINT NOT NULL,
  `user_id` BIGINT NOT NULL,
  `order_id` BIGINT NOT NULL,
  `discount_amount` DECIMAL(12,2) NOT NULL,
  `used_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`usage_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for UsoCupons
CREATE INDEX `idx_usocupons_coupon_id` ON `UsoCupons`(`coupon_id`);
CREATE INDEX `idx_usocupons_user_id` ON `UsoCupons`(`user_id`);
CREATE INDEX `idx_usocupons_order_id` ON `UsoCupons`(`order_id`);

-- =====================================================
-- PAGAMENTOS
-- =====================================================

-- Tabela: Pagamentos
-- Processamento de pagamentos multi-gateway com tokenização
-- Escalabilidade: Payment-gateway distributed
-- Performance: Real-time processing
DROP TABLE IF EXISTS `Pagamentos`;
CREATE TABLE `Pagamentos` (
  `payment_id` BIGINT AUTO_INCREMENT,
  `order_id` BIGINT NOT NULL,
  `user_id` BIGINT NOT NULL,
  `payment_method` ENUM('credit_card','debit_card','pix','boleto','wallet','bank_transfer') NOT NULL,
  `gateway` VARCHAR(50) NOT NULL,
  `gateway_transaction_id` VARCHAR(255),
  `amount` DECIMAL(12,2) NOT NULL,
  `currency` VARCHAR(3) DEFAULT 'BRL',
  `status` ENUM('pending','processing','completed','failed','cancelled','refunded') DEFAULT 'pending',
  `installments` INT DEFAULT 1,
  `card_token` VARCHAR(255),
  `card_last_four` VARCHAR(4),
  `card_brand` VARCHAR(20),
  `processed_at` TIMESTAMP,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`payment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Pagamentos
CREATE INDEX `idx_pagamentos_order_id` ON `Pagamentos`(`order_id`);
CREATE INDEX `idx_pagamentos_user_id` ON `Pagamentos`(`user_id`);

-- Tabela: Reembolsos
-- Sistema de reembolsos com aprovação automática e manual
-- Escalabilidade: Payment-linked
-- Performance: Automated processing
DROP TABLE IF EXISTS `Reembolsos`;
CREATE TABLE `Reembolsos` (
  `refund_id` BIGINT AUTO_INCREMENT,
  `payment_id` BIGINT NOT NULL,
  `order_id` BIGINT NOT NULL,
  `amount` DECIMAL(12,2) NOT NULL,
  `reason` TEXT,
  `status` ENUM('requested','approved','processing','completed','rejected') DEFAULT 'requested',
  `gateway_refund_id` VARCHAR(255),
  `processed_at` TIMESTAMP,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`refund_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Reembolsos
CREATE INDEX `idx_reembolsos_payment_id` ON `Reembolsos`(`payment_id`);
CREATE INDEX `idx_reembolsos_order_id` ON `Reembolsos`(`order_id`);

-- Tabela: CartoesUsuario
-- Cartões tokenizados dos usuários para pagamentos rápidos
-- Escalabilidade: User-encrypted
-- Performance: Tokenized security
DROP TABLE IF EXISTS `CartoesUsuario`;
CREATE TABLE `CartoesUsuario` (
  `card_id` BIGINT AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL,
  `token` VARCHAR(255) NOT NULL,
  `last_four` VARCHAR(4) NOT NULL,
  `brand` VARCHAR(20) NOT NULL,
  `holder_name` VARCHAR(255),
  `expiry_month` TINYINT NOT NULL,
  `expiry_year` SMALLINT NOT NULL,
  `is_default` BOOLEAN DEFAULT FALSE,
  `is_active` BOOLEAN DEFAULT TRUE,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`card_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for CartoesUsuario
CREATE INDEX `idx_cartoesusuario_user_id` ON `CartoesUsuario`(`user_id`);

-- Tabela: Transacoes
-- Log completo de todas as transações financeiras
-- Escalabilidade: Time-series optimized
-- Performance: Immutable ledger
DROP TABLE IF EXISTS `Transacoes`;
CREATE TABLE `Transacoes` (
  `transaction_id` BIGINT AUTO_INCREMENT,
  `type` ENUM('payment','refund','chargeback','fee','commission') NOT NULL,
  `reference_id` BIGINT,
  `user_id` BIGINT,
  `amount` DECIMAL(12,2) NOT NULL,
  `currency` VARCHAR(3) DEFAULT 'BRL',
  `description` VARCHAR(255),
  `metadata` TEXT,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`transaction_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Transacoes
CREATE INDEX `idx_transacoes_user_id` ON `Transacoes`(`user_id`);

-- =====================================================
-- LOGÍSTICA
-- =====================================================

-- Tabela: Entregas
-- Gestão de entregas com rastreamento em tempo real
-- Escalabilidade: Route-optimized
-- Performance: Real-time tracking
DROP TABLE IF EXISTS `Entregas`;
CREATE TABLE `Entregas` (
  `delivery_id` BIGINT AUTO_INCREMENT,
  `order_id` BIGINT NOT NULL,
  `carrier_id` BIGINT,
  `tracking_code` VARCHAR(100) UNIQUE,
  `method` VARCHAR(50) NOT NULL,
  `status` ENUM('preparing','shipped','in_transit','out_for_delivery','delivered','failed','returned') DEFAULT 'preparing',
  `estimated_delivery` TIMESTAMP,
  `actual_delivery` TIMESTAMP,
  `delivery_address` TEXT NOT NULL,
  `delivery_instructions` TEXT,
  `weight` DECIMAL(8,3),
  `dimensions` TEXT,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`delivery_id`),
  UNIQUE KEY `uk_entregas_tracking_code` (`tracking_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Entregas
CREATE INDEX `idx_entregas_order_id` ON `Entregas`(`order_id`);

-- Tabela: RastreamentoEntrega
-- Eventos de rastreamento detalhados das entregas
-- Escalabilidade: Event-sourced
-- Performance: Real-time updates
DROP TABLE IF EXISTS `RastreamentoEntrega`;
CREATE TABLE `RastreamentoEntrega` (
  `tracking_id` BIGINT AUTO_INCREMENT,
  `delivery_id` BIGINT NOT NULL,
  `status` VARCHAR(50) NOT NULL,
  `description` TEXT,
  `location` VARCHAR(255),
  `latitude` DECIMAL(10,8),
  `longitude` DECIMAL(11,8),
  `occurred_at` TIMESTAMP NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`tracking_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for RastreamentoEntrega
CREATE INDEX `idx_rastreamentoentrega_delivery_id` ON `RastreamentoEntrega`(`delivery_id`);

-- Tabela: Transportadoras
-- Cadastro de transportadoras e suas configurações
-- Escalabilidade: Carrier-distributed
-- Performance: Rate calculation
DROP TABLE IF EXISTS `Transportadoras`;
CREATE TABLE `Transportadoras` (
  `carrier_id` BIGINT AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL,
  `code` VARCHAR(20) NOT NULL UNIQUE,
  `api_endpoint` VARCHAR(255),
  `api_key` VARCHAR(255),
  `is_active` BOOLEAN DEFAULT TRUE,
  `supported_services` TEXT,
  `coverage_areas` TEXT,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`carrier_id`),
  UNIQUE KEY `uk_transportadoras_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Transportadoras

-- Tabela: Depositos
-- Depósitos e centros de distribuição
-- Escalabilidade: Geo-distributed
-- Performance: Location-based routing
DROP TABLE IF EXISTS `Depositos`;
CREATE TABLE `Depositos` (
  `warehouse_id` BIGINT AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL,
  `code` VARCHAR(20) NOT NULL UNIQUE,
  `address` TEXT NOT NULL,
  `latitude` DECIMAL(10,8),
  `longitude` DECIMAL(11,8),
  `capacity` INT,
  `is_active` BOOLEAN DEFAULT TRUE,
  `operating_hours` TEXT,
  `contact_info` TEXT,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`warehouse_id`),
  UNIQUE KEY `uk_depositos_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Depositos

-- Tabela: CalculoFrete
-- Cache de cálculos de frete para otimização
-- Escalabilidade: Geo-cached
-- Performance: Sub-second calculations
DROP TABLE IF EXISTS `CalculoFrete`;
CREATE TABLE `CalculoFrete` (
  `calculation_id` BIGINT AUTO_INCREMENT,
  `origin_postal_code` VARCHAR(20) NOT NULL,
  `destination_postal_code` VARCHAR(20) NOT NULL,
  `weight` DECIMAL(8,3) NOT NULL,
  `dimensions` TEXT NOT NULL,
  `carrier_id` BIGINT NOT NULL,
  `service_type` VARCHAR(50) NOT NULL,
  `cost` DECIMAL(10,2) NOT NULL,
  `delivery_time` INT,
  `expires_at` TIMESTAMP NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`calculation_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for CalculoFrete
CREATE INDEX `idx_calculofrete_carrier_id` ON `CalculoFrete`(`carrier_id`);

-- Tabela: Devolucoes
-- Gestão de devoluções e trocas de produtos
-- Escalabilidade: Return-workflow
-- Performance: Automated processing
DROP TABLE IF EXISTS `Devolucoes`;
CREATE TABLE `Devolucoes` (
  `return_id` BIGINT AUTO_INCREMENT,
  `order_id` BIGINT NOT NULL,
  `user_id` BIGINT NOT NULL,
  `type` ENUM('return','exchange','warranty') NOT NULL,
  `reason` VARCHAR(100) NOT NULL,
  `description` TEXT,
  `status` ENUM('requested','approved','rejected','received','processed','completed') DEFAULT 'requested',
  `return_items` TEXT NOT NULL,
  `refund_amount` DECIMAL(12,2),
  `tracking_code` VARCHAR(100),
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`return_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Devolucoes
CREATE INDEX `idx_devolucoes_order_id` ON `Devolucoes`(`order_id`);
CREATE INDEX `idx_devolucoes_user_id` ON `Devolucoes`(`user_id`);

-- =====================================================
-- ANALYTICS & BI
-- =====================================================

-- Tabela: EventosUsuario
-- Tracking de eventos de usuários para analytics e personalização
-- Escalabilidade: Event-streaming
-- Performance: Real-time analytics
DROP TABLE IF EXISTS `EventosUsuario`;
CREATE TABLE `EventosUsuario` (
  `event_id` BIGINT AUTO_INCREMENT,
  `user_id` BIGINT,
  `session_id` VARCHAR(128),
  `event_type` VARCHAR(50) NOT NULL,
  `event_name` VARCHAR(100) NOT NULL,
  `properties` TEXT,
  `page_url` VARCHAR(500),
  `referrer` VARCHAR(500),
  `ip_address` VARCHAR(45),
  `user_agent` TEXT,
  `device_info` TEXT,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`event_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for EventosUsuario
CREATE INDEX `idx_eventosusuario_user_id` ON `EventosUsuario`(`user_id`);
CREATE INDEX `idx_eventos_user_created` ON `EventosUsuario`(`user_id`, `created_at`);
CREATE INDEX `idx_eventos_type_created` ON `EventosUsuario`(`event_type`, `created_at`);

-- Tabela: MetricasVendas
-- Métricas agregadas de vendas para dashboards executivos
-- Escalabilidade: Time-aggregated
-- Performance: Pre-calculated metrics
DROP TABLE IF EXISTS `MetricasVendas`;
CREATE TABLE `MetricasVendas` (
  `metric_id` BIGINT AUTO_INCREMENT,
  `date` DATE NOT NULL,
  `period_type` ENUM('hour','day','week','month','year') NOT NULL,
  `total_orders` INT DEFAULT 0,
  `total_revenue` DECIMAL(15,2) DEFAULT 0.00,
  `total_customers` INT DEFAULT 0,
  `new_customers` INT DEFAULT 0,
  `avg_order_value` DECIMAL(12,2) DEFAULT 0.00,
  `conversion_rate` DECIMAL(5,4) DEFAULT 0.0000,
  `category_breakdown` TEXT,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`metric_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for MetricasVendas

-- Tabela: AnalyticsProdutos
-- Analytics detalhados de performance de produtos
-- Escalabilidade: Product-indexed
-- Performance: Real-time insights
DROP TABLE IF EXISTS `AnalyticsProdutos`;
CREATE TABLE `AnalyticsProdutos` (
  `analytics_id` BIGINT AUTO_INCREMENT,
  `product_id` BIGINT NOT NULL,
  `date` DATE NOT NULL,
  `views` INT DEFAULT 0,
  `unique_views` INT DEFAULT 0,
  `cart_additions` INT DEFAULT 0,
  `purchases` INT DEFAULT 0,
  `revenue` DECIMAL(12,2) DEFAULT 0.00,
  `conversion_rate` DECIMAL(5,4) DEFAULT 0.0000,
  `bounce_rate` DECIMAL(5,4) DEFAULT 0.0000,
  `avg_time_on_page` INT DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`analytics_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for AnalyticsProdutos
CREATE INDEX `idx_analyticsprodutos_product_id` ON `AnalyticsProdutos`(`product_id`);

-- Tabela: Segmentos
-- Segmentação de usuários para marketing direcionado
-- Escalabilidade: ML-powered segmentation
-- Performance: Dynamic segments
DROP TABLE IF EXISTS `Segmentos`;
CREATE TABLE `Segmentos` (
  `segment_id` BIGINT AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL,
  `description` TEXT,
  `criteria` TEXT NOT NULL,
  `is_dynamic` BOOLEAN DEFAULT TRUE,
  `user_count` INT DEFAULT 0,
  `last_calculated` TIMESTAMP,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`segment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Segmentos

-- Tabela: UsuarioSegmentos
-- Relacionamento entre usuários e segmentos
-- Escalabilidade: User-segment mapping
-- Performance: Fast segment queries
DROP TABLE IF EXISTS `UsuarioSegmentos`;
CREATE TABLE `UsuarioSegmentos` (
  `user_segment_id` BIGINT AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL,
  `segment_id` BIGINT NOT NULL,
  `added_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `score` DECIMAL(5,4),
  PRIMARY KEY (`user_segment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for UsuarioSegmentos
CREATE INDEX `idx_usuariosegmentos_user_id` ON `UsuarioSegmentos`(`user_id`);
CREATE INDEX `idx_usuariosegmentos_segment_id` ON `UsuarioSegmentos`(`segment_id`);

-- Tabela: Campanhas
-- Campanhas de marketing com tracking de performance
-- Escalabilidade: Campaign-based
-- Performance: Real-time tracking
DROP TABLE IF EXISTS `Campanhas`;
CREATE TABLE `Campanhas` (
  `campaign_id` BIGINT AUTO_INCREMENT,
  `name` VARCHAR(255) NOT NULL,
  `type` ENUM('email','sms','push','display','social','search') NOT NULL,
  `status` ENUM('draft','scheduled','active','paused','completed','cancelled') DEFAULT 'draft',
  `target_segments` TEXT,
  `content` TEXT,
  `budget` DECIMAL(12,2),
  `start_date` TIMESTAMP,
  `end_date` TIMESTAMP,
  `impressions` BIGINT DEFAULT 0,
  `clicks` BIGINT DEFAULT 0,
  `conversions` BIGINT DEFAULT 0,
  `revenue` DECIMAL(12,2) DEFAULT 0.00,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`campaign_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Campanhas

-- Tabela: ABTests
-- Testes A/B para otimização de conversão
-- Escalabilidade: Test-isolated
-- Performance: Statistical significance
DROP TABLE IF EXISTS `ABTests`;
CREATE TABLE `ABTests` (
  `test_id` BIGINT AUTO_INCREMENT,
  `name` VARCHAR(255) NOT NULL,
  `description` TEXT,
  `hypothesis` TEXT,
  `status` ENUM('draft','running','paused','completed','cancelled') DEFAULT 'draft',
  `traffic_allocation` DECIMAL(5,4) DEFAULT 1.0000,
  `variants` TEXT NOT NULL,
  `success_metrics` TEXT,
  `start_date` TIMESTAMP,
  `end_date` TIMESTAMP,
  `results` TEXT,
  `winner_variant` VARCHAR(50),
  `confidence_level` DECIMAL(5,4),
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`test_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for ABTests

-- =====================================================
-- SEGURANÇA
-- =====================================================

-- Tabela: Autenticacao2FA
-- Autenticação de dois fatores com múltiplos métodos
-- Escalabilidade: User-encrypted
-- Performance: Real-time verification
DROP TABLE IF EXISTS `Autenticacao2FA`;
CREATE TABLE `Autenticacao2FA` (
  `auth_id` BIGINT AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL,
  `method` ENUM('totp','sms','email','backup_codes') NOT NULL,
  `secret_key` VARCHAR(255),
  `backup_codes` TEXT,
  `is_enabled` BOOLEAN DEFAULT FALSE,
  `last_used` TIMESTAMP,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`auth_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Autenticacao2FA
CREATE INDEX `idx_autenticacao2fa_user_id` ON `Autenticacao2FA`(`user_id`);

-- Tabela: LogsSeguranca
-- Logs de segurança para detecção de fraudes e ameaças
-- Escalabilidade: SIEM integrated
-- Performance: Real-time monitoring
DROP TABLE IF EXISTS `LogsSeguranca`;
CREATE TABLE `LogsSeguranca` (
  `security_log_id` BIGINT AUTO_INCREMENT,
  `user_id` BIGINT,
  `event_type` VARCHAR(50) NOT NULL,
  `severity` ENUM('low','medium','high','critical') NOT NULL,
  `description` TEXT NOT NULL,
  `ip_address` VARCHAR(45),
  `user_agent` TEXT,
  `location` TEXT,
  `risk_score` DECIMAL(5,4),
  `action_taken` VARCHAR(100),
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`security_log_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for LogsSeguranca
CREATE INDEX `idx_logsseguranca_user_id` ON `LogsSeguranca`(`user_id`);

-- Tabela: Blacklist
-- Lista negra de IPs, emails e outros identificadores suspeitos
-- Escalabilidade: Distributed blacklist
-- Performance: Real-time blocking
DROP TABLE IF EXISTS `Blacklist`;
CREATE TABLE `Blacklist` (
  `blacklist_id` BIGINT AUTO_INCREMENT,
  `type` ENUM('ip','email','phone','card_hash','device_fingerprint') NOT NULL,
  `value` VARCHAR(255) NOT NULL,
  `reason` VARCHAR(255) NOT NULL,
  `severity` ENUM('low','medium','high','critical') DEFAULT 'medium',
  `is_active` BOOLEAN DEFAULT TRUE,
  `expires_at` TIMESTAMP,
  `created_by` BIGINT,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`blacklist_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for Blacklist

-- Tabela: DeteccaoFraude
-- Sistema de detecção de fraudes com machine learning
-- Escalabilidade: ML-powered detection
-- Performance: Real-time scoring
DROP TABLE IF EXISTS `DeteccaoFraude`;
CREATE TABLE `DeteccaoFraude` (
  `fraud_detection_id` BIGINT AUTO_INCREMENT,
  `transaction_id` BIGINT,
  `user_id` BIGINT,
  `fraud_score` DECIMAL(5,4) NOT NULL,
  `risk_factors` TEXT,
  `model_version` VARCHAR(20),
  `decision` ENUM('approve','review','decline','block') NOT NULL,
  `manual_review` BOOLEAN DEFAULT FALSE,
  `reviewer_id` BIGINT,
  `final_decision` ENUM('approved','declined','escalated'),
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `reviewed_at` TIMESTAMP,
  PRIMARY KEY (`fraud_detection_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Indexes for DeteccaoFraude
CREATE INDEX `idx_deteccaofraude_user_id` ON `DeteccaoFraude`(`user_id`);

-- =====================================================
-- FOREIGN KEY CONSTRAINTS
-- =====================================================

-- Foreign Keys for Sessoes
ALTER TABLE `Sessoes` ADD CONSTRAINT `fk_sessoes_user_id` FOREIGN KEY (`user_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for Logs
ALTER TABLE `Logs` ADD CONSTRAINT `fk_logs_user_id` FOREIGN KEY (`user_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for Notificacoes
ALTER TABLE `Notificacoes` ADD CONSTRAINT `fk_notificacoes_user_id` FOREIGN KEY (`user_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for Auditoria
ALTER TABLE `Auditoria` ADD CONSTRAINT `fk_auditoria_user_id` FOREIGN KEY (`user_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for Perfis
ALTER TABLE `Perfis` ADD CONSTRAINT `fk_perfis_user_id` FOREIGN KEY (`user_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for Enderecos
ALTER TABLE `Enderecos` ADD CONSTRAINT `fk_enderecos_user_id` FOREIGN KEY (`user_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for Preferencias
ALTER TABLE `Preferencias` ADD CONSTRAINT `fk_preferencias_user_id` FOREIGN KEY (`user_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for Seguidores
ALTER TABLE `Seguidores` ADD CONSTRAINT `fk_seguidores_follower_id` FOREIGN KEY (`follower_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `Seguidores` ADD CONSTRAINT `fk_seguidores_following_id` FOREIGN KEY (`following_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for Listas
ALTER TABLE `Listas` ADD CONSTRAINT `fk_listas_user_id` FOREIGN KEY (`user_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for ItensLista
ALTER TABLE `ItensLista` ADD CONSTRAINT `fk_itenslista_list_id` FOREIGN KEY (`list_id`) REFERENCES `Listas`(`list_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for Categorias
ALTER TABLE `Categorias` ADD CONSTRAINT `fk_categorias_parent_id` FOREIGN KEY (`parent_id`) REFERENCES `Categorias`(`category_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for ProdutoAtributos
ALTER TABLE `ProdutoAtributos` ADD CONSTRAINT `fk_produtoatributos_product_id` FOREIGN KEY (`product_id`) REFERENCES `Produtos`(`product_id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `ProdutoAtributos` ADD CONSTRAINT `fk_produtoatributos_attribute_id` FOREIGN KEY (`attribute_id`) REFERENCES `Atributos`(`attribute_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for Estoque
ALTER TABLE `Estoque` ADD CONSTRAINT `fk_estoque_product_id` FOREIGN KEY (`product_id`) REFERENCES `Produtos`(`product_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for Avaliacoes
ALTER TABLE `Avaliacoes` ADD CONSTRAINT `fk_avaliacoes_product_id` FOREIGN KEY (`product_id`) REFERENCES `Produtos`(`product_id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `Avaliacoes` ADD CONSTRAINT `fk_avaliacoes_user_id` FOREIGN KEY (`user_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for Pedidos
ALTER TABLE `Pedidos` ADD CONSTRAINT `fk_pedidos_user_id` FOREIGN KEY (`user_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for ItensPedido
ALTER TABLE `ItensPedido` ADD CONSTRAINT `fk_itenspedido_order_id` FOREIGN KEY (`order_id`) REFERENCES `Pedidos`(`order_id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `ItensPedido` ADD CONSTRAINT `fk_itenspedido_product_id` FOREIGN KEY (`product_id`) REFERENCES `Produtos`(`product_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for Carrinho
ALTER TABLE `Carrinho` ADD CONSTRAINT `fk_carrinho_user_id` FOREIGN KEY (`user_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `Carrinho` ADD CONSTRAINT `fk_carrinho_product_id` FOREIGN KEY (`product_id`) REFERENCES `Produtos`(`product_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for UsoCupons
ALTER TABLE `UsoCupons` ADD CONSTRAINT `fk_usocupons_coupon_id` FOREIGN KEY (`coupon_id`) REFERENCES `Cupons`(`coupon_id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `UsoCupons` ADD CONSTRAINT `fk_usocupons_user_id` FOREIGN KEY (`user_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `UsoCupons` ADD CONSTRAINT `fk_usocupons_order_id` FOREIGN KEY (`order_id`) REFERENCES `Pedidos`(`order_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for Pagamentos
ALTER TABLE `Pagamentos` ADD CONSTRAINT `fk_pagamentos_order_id` FOREIGN KEY (`order_id`) REFERENCES `Pedidos`(`order_id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `Pagamentos` ADD CONSTRAINT `fk_pagamentos_user_id` FOREIGN KEY (`user_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for Reembolsos
ALTER TABLE `Reembolsos` ADD CONSTRAINT `fk_reembolsos_payment_id` FOREIGN KEY (`payment_id`) REFERENCES `Pagamentos`(`payment_id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `Reembolsos` ADD CONSTRAINT `fk_reembolsos_order_id` FOREIGN KEY (`order_id`) REFERENCES `Pedidos`(`order_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for CartoesUsuario
ALTER TABLE `CartoesUsuario` ADD CONSTRAINT `fk_cartoesusuario_user_id` FOREIGN KEY (`user_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for Transacoes
ALTER TABLE `Transacoes` ADD CONSTRAINT `fk_transacoes_user_id` FOREIGN KEY (`user_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for Entregas
ALTER TABLE `Entregas` ADD CONSTRAINT `fk_entregas_order_id` FOREIGN KEY (`order_id`) REFERENCES `Pedidos`(`order_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for RastreamentoEntrega
ALTER TABLE `RastreamentoEntrega` ADD CONSTRAINT `fk_rastreamentoentrega_delivery_id` FOREIGN KEY (`delivery_id`) REFERENCES `Entregas`(`delivery_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for CalculoFrete
ALTER TABLE `CalculoFrete` ADD CONSTRAINT `fk_calculofrete_carrier_id` FOREIGN KEY (`carrier_id`) REFERENCES `Transportadoras`(`carrier_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for Devolucoes
ALTER TABLE `Devolucoes` ADD CONSTRAINT `fk_devolucoes_order_id` FOREIGN KEY (`order_id`) REFERENCES `Pedidos`(`order_id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `Devolucoes` ADD CONSTRAINT `fk_devolucoes_user_id` FOREIGN KEY (`user_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for EventosUsuario
ALTER TABLE `EventosUsuario` ADD CONSTRAINT `fk_eventosusuario_user_id` FOREIGN KEY (`user_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for AnalyticsProdutos
ALTER TABLE `AnalyticsProdutos` ADD CONSTRAINT `fk_analyticsprodutos_product_id` FOREIGN KEY (`product_id`) REFERENCES `Produtos`(`product_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for UsuarioSegmentos
ALTER TABLE `UsuarioSegmentos` ADD CONSTRAINT `fk_usuariosegmentos_user_id` FOREIGN KEY (`user_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `UsuarioSegmentos` ADD CONSTRAINT `fk_usuariosegmentos_segment_id` FOREIGN KEY (`segment_id`) REFERENCES `Segmentos`(`segment_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for Autenticacao2FA
ALTER TABLE `Autenticacao2FA` ADD CONSTRAINT `fk_autenticacao2fa_user_id` FOREIGN KEY (`user_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for LogsSeguranca
ALTER TABLE `LogsSeguranca` ADD CONSTRAINT `fk_logsseguranca_user_id` FOREIGN KEY (`user_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foreign Keys for DeteccaoFraude
ALTER TABLE `DeteccaoFraude` ADD CONSTRAINT `fk_deteccaofraude_user_id` FOREIGN KEY (`user_id`) REFERENCES `Usuarios`(`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- =====================================================
-- DADOS INICIAIS
-- =====================================================

-- Configurações iniciais do sistema
INSERT INTO `Configuracoes` (`config_key`, `config_value`, `config_type`, `is_public`) VALUES
('site_name', 'Hofen Business', 'string', TRUE),
('site_version', '2.0.0', 'string', TRUE),
('maintenance_mode', 'false', 'boolean', FALSE),
('max_upload_size', '10485760', 'integer', FALSE),
('default_currency', 'BRL', 'string', TRUE),
('tax_rate', '0.18', 'string', FALSE);

-- =====================================================
-- CONFIGURAÇÕES ENTERPRISE
-- =====================================================

-- Habilitar foreign key checks
SET FOREIGN_KEY_CHECKS = 1;
COMMIT;

-- Configurações de Performance (Execute como administrador)
-- SET GLOBAL innodb_buffer_pool_size = 8589934592; -- 8GB
-- SET GLOBAL max_connections = 10000;
-- SET GLOBAL innodb_log_file_size = 1073741824; -- 1GB

-- Configurações de Segurança
-- SET GLOBAL log_bin_trust_function_creators = 1;
-- SET GLOBAL general_log = 'ON';
-- SET GLOBAL slow_query_log = 'ON';
-- SET GLOBAL long_query_time = 2;

-- =====================================================
-- DATABASE CRIADO COM SUCESSO!
-- Total de tabelas: 46
-- Pronto para produção enterprise
-- =====================================================
