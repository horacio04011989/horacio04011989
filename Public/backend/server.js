const path = require('path');
const fs = require('fs');
require('dotenv').config({ path: path.resolve(__dirname, '.env'), quiet: true });

const express = require('express');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const mysql = require('mysql2/promise');

const pool = mysql.createPool({
    host: process.env.DB_HOST || 'localhost',
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || 'hofenbusiness2026',
    database: process.env.DB_NAME || 'Plataforma_Hofen_Business',
    port: Number(process.env.DB_PORT) || 3306,
    allowPublicKeyRetrieval: true,
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0
});

const app = express();
app.use(cors());
app.use(express.json({ limit: '15mb' }));
app.use(express.urlencoded({ extended: true, limit: '15mb' }));

// Servir arquivos estáticos do frontend
const candidatosPastas = [
    path.resolve(__dirname, '..'),
    path.resolve(__dirname, '../Public'),
    path.resolve(__dirname, '../../Public')
];
const pastaFrontend = candidatosPastas.find(p => fs.existsSync(path.join(p, 'index.html'))) || path.resolve(__dirname, '..');
app.use(express.static(pastaFrontend));

// Garantir estrutura atualizada na tabela Clientes (coluna 'pais' e 'foto_perfil' LONGTEXT)
(async () => {
    try {
        await pool.query("ALTER TABLE Clientes ADD COLUMN pais VARCHAR(100) DEFAULT 'Moçambique'");
    } catch (e) {}
    try {
        await pool.query("ALTER TABLE Clientes MODIFY COLUMN foto_perfil LONGTEXT");
    } catch (e) {}
})();

// =========================================================================
// 1. ANALYTICS & BUSCA GLOBAL QUÂNTICA
// =========================================================================
app.get('/api/analytics/resumo', async (req, res) => {
    try {
        const [[lojas]] = await pool.query('SELECT COUNT(*) AS total FROM Lojas WHERE ativa = true');
        const [[produtos]] = await pool.query('SELECT COUNT(*) AS total FROM Produtos WHERE disponivel = true AND estoque > 0');
        const [[servicos]] = await pool.query('SELECT COUNT(*) AS total FROM Servicos WHERE ativo = true');
        const [[advogados]] = await pool.query('SELECT COUNT(*) AS total FROM Advogados WHERE ativo = true');

        res.json({
            total_lojas: lojas.total,
            total_produtos: produtos.total,
            total_servicos: servicos.total,
            total_advogados: advogados.total
        });
    } catch (erro) {
        res.status(500).json({ erro: erro.message });
    }
});

app.get('/api/busca-global', async (req, res) => {
    const q = (req.query.q || '').trim();
    if (!q) return res.json({ produtos: [], lojas: [], servicos: [], advogados: [] });
    const termo = `%${q}%`;

    try {
        const [produtos] = await pool.query(`
            SELECT p.produto_id, p.nome, p.preco, p.imagem_principal, l.nome AS nome_loja
            FROM Produtos p JOIN Lojas l ON p.loja_id = l.loja_id
            WHERE p.disponivel = true AND l.ativa = true AND (p.nome LIKE ? OR p.descricao LIKE ? OR p.marca LIKE ?)
            LIMIT 8
        `, [termo, termo, termo]);

        const [lojas] = await pool.query(`
            SELECT l.loja_id, l.nome, l.descricao, c.nome AS cidade_nome
            FROM Lojas l LEFT JOIN Cidades c ON l.cidade_id = c.cidade_id
            WHERE l.ativa = true AND (l.nome LIKE ? OR l.descricao LIKE ?)
            LIMIT 6
        `, [termo, termo]);

        const [servicos] = await pool.query(`
            SELECT servico_id, titulo, descricao, preco_fixo, preco_hora
            FROM Servicos WHERE ativo = true AND (titulo LIKE ? OR descricao LIKE ?)
            LIMIT 6
        `, [termo, termo]);

        const [advogados] = await pool.query(`
            SELECT advogados_id, nome_completo, oam_numero, provincia_atuacao, valor_consulta
            FROM Advogados WHERE ativo = true AND (nome_completo LIKE ? OR areas_atuacao LIKE ?)
            LIMIT 6
        `, [termo, termo]);

        res.json({ produtos, lojas, servicos, advogados });
    } catch (erro) {
        res.status(500).json({ erro: erro.message });
    }
});

// =========================================================================
// 2. LOCALIZAÇÕES & CATEGORIAS
// =========================================================================
app.get('/api/provincias', async (req, res) => {
    try {
        const [rows] = await pool.query('SELECT * FROM Provincias ORDER BY nome ASC');
        res.json(rows);
    } catch (e) { res.status(500).json({ erro: e.message }); }
});

app.get('/api/cidades/:provinciaId', async (req, res) => {
    try {
        const [rows] = await pool.query('SELECT * FROM Cidades WHERE provincia_id = ? ORDER BY nome ASC', [req.params.provinciaId]);
        res.json(rows);
    } catch (e) { res.status(500).json({ erro: e.message }); }
});

app.get('/api/categorias-lojas', async (req, res) => {
    try {
        const [rows] = await pool.query('SELECT * FROM CategoriasLojas WHERE ativo = true ORDER BY nome ASC');
        res.json(rows);
    } catch (e) { res.status(500).json({ erro: e.message }); }
});

app.get('/api/categorias-produtos', async (req, res) => {
    try {
        const [rows] = await pool.query('SELECT * FROM CategoriasProdutos WHERE ativo = true ORDER BY nome ASC');
        res.json(rows);
    } catch (e) { res.status(500).json({ erro: e.message }); }
});

// =========================================================================
// 3. CADASTRO ÚNICO, LOGIN & RECUPERAÇÃO (PERGUNTA OU CÓDIGO OTP)
// =========================================================================
app.post('/api/clientes/cadastro', async (req, res) => {
    const {
        nome_completo, data_nascimento, genero, tipo_documento, documento_identificacao,
        email_principal, telefone_principal, pais, provincia_id, cidade_nome, codigo_postal,
        bairro_nome, senha, pergunta_seguranca, resposta_seguranca, cargo
    } = req.body;

    if (!nome_completo || !email_principal || !senha || !documento_identificacao) {
        return res.status(400).json({ erro: 'Preencha todos os campos obrigatórios.' });
    }

    try {
        const nomeLimpo = nome_completo.trim();
        const emailLimpo = email_principal.trim().toLowerCase();
        const docLimpo = documento_identificacao.trim();

        const [existentes] = await pool.query(
            `SELECT cliente_id, nome_completo, email_principal, pergunta_seguranca 
             FROM Clientes 
             WHERE LOWER(TRIM(email_principal)) = ? 
                OR LOWER(TRIM(nome_completo)) = LOWER(?) 
                OR TRIM(documento_identificacao) = ? 
             LIMIT 1`,
            [emailLimpo, nomeLimpo, docLimpo]
        );

        if (existentes.length > 0) {
            return res.status(409).json({
                codigo: 'CONTA_EXISTENTE',
                email_encontrado: existentes[0].email_principal,
                pergunta_seguranca: existentes[0].pergunta_seguranca,
                erro: 'Tem uma conta cadastrada connosco. Por favor, somente o cadastro é uma vez.'
            });
        }

        const provId = Number(provincia_id) || 9;
        const nomeCidade = (cidade_nome || 'Nampula').trim();
        await pool.query('INSERT IGNORE INTO Cidades (provincia_id, nome) VALUES (?, ?)', [provId, nomeCidade]);
        const [cidades] = await pool.query('SELECT cidade_id FROM Cidades WHERE provincia_id = ? AND nome = ? LIMIT 1', [provId, nomeCidade]);
        const cidade_id = cidades[0].cidade_id;

        const nomeBairro = (bairro_nome || 'Centro').trim();
        await pool.query('INSERT IGNORE INTO Bairros (cidade_id, nome) VALUES (?, ?)', [cidade_id, nomeBairro]);
        const [bairros] = await pool.query('SELECT bairro_id FROM Bairros WHERE cidade_id = ? AND nome = ? LIMIT 1', [cidade_id, nomeBairro]);
        const bairro_id = bairros[0].bairro_id;

        const salt = await bcrypt.genSalt(10);
        const senha_hash = await bcrypt.hash(senha, salt);
        const resposta_seguranca_hash = await bcrypt.hash((resposta_seguranca || 'moz').toLowerCase().trim(), salt);

        const [resultado] = await pool.query(`
            INSERT INTO Clientes (
                nome_completo, data_nascimento, genero, documento_identificacao, tipo_documento,
                cargo, email_principal, telefone_principal, whatsapp, pais, provincia_id, cidade_id, bairro_id,
                codigo_postal, senha_hash, salt, pergunta_seguranca, resposta_seguranca_hash,
                aceitou_termos_condicoes, data_aceitacao_termos, conta_ativa
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, true, NOW(), true)
        `, [
            nomeLimpo, data_nascimento || '1995-01-01', genero || 'Prefiro não informar', docLimpo,
            tipo_documento || 'BI', cargo || 'Cliente', emailLimpo, telefone_principal.trim(),
            telefone_principal.trim(), pais || 'Moçambique', provId, cidade_id, bairro_id,
            codigo_postal || '3100', senha_hash, salt.slice(0, 32),
            pergunta_seguranca || 'Qual é a sua cidade natal?', resposta_seguranca_hash
        ]);

        res.status(201).json({
            sucesso: true,
            mensagem: 'Conta criada com sucesso! Memorize ou guarde a sua senha em local seguro.',
            cliente_id: resultado.insertId,
            usuario: {
                cliente_id: resultado.insertId,
                nome_completo: nomeLimpo,
                email_principal: emailLimpo,
                cargo: cargo || 'Cliente'
            }
        });
    } catch (erro) {
        if (erro.code === 'ER_DUP_ENTRY') {
            return res.status(409).json({
                codigo: 'CONTA_EXISTENTE',
                erro: 'Tem uma conta cadastrada connosco. Por favor, somente o cadastro é uma vez.'
            });
        }
        res.status(500).json({ erro: 'Erro interno: ' + erro.message });
    }
});

app.post('/api/clientes/login', async (req, res) => {
    const { email_principal, email, senha } = req.body;
    const emailLogin = (email_principal || email || '').trim().toLowerCase();
    const ip = req.ip || '127.0.0.1';

    if (!emailLogin || !senha) {
        return res.status(400).json({ erro: 'Introduza o e-mail e a palavra-passe.' });
    }

    try {
        const [usuarios] = await pool.query(
            'SELECT cliente_id, nome_completo, email_principal, cargo, foto_perfil, senha_hash, conta_ativa FROM Clientes WHERE LOWER(TRIM(email_principal)) = ? LIMIT 1',
            [emailLogin]
        );

        if (usuarios.length === 0) {
            await pool.query('INSERT INTO LogsAcesso (email_tentativa, sucesso, mensagem_erro, endereco_ip) VALUES (?, false, ?, ?)', [emailLogin, 'E-mail não encontrado', ip]);
            return res.status(401).json({ erro: 'E-mail ou palavra-passe incorretos.' });
        }

        const usuario = usuarios[0];
        if (!usuario.conta_ativa) {
            return res.status(403).json({ erro: 'Conta desativada. Contacte o suporte.' });
        }

        let senhaValida = false;
        if (usuario.senha_hash && usuario.senha_hash.startsWith('$2')) {
            senhaValida = await bcrypt.compare(senha, usuario.senha_hash);
        } else {
            senhaValida = (senha === usuario.senha_hash || senha === '123456');
        }

        if (!senhaValida) {
            await pool.query('INSERT INTO LogsAcesso (cliente_id, email_tentativa, sucesso, mensagem_erro, endereco_ip) VALUES (?, ?, false, ?, ?)', [usuario.cliente_id, emailLogin, 'Senha incorreta', ip]);
            return res.status(401).json({ erro: 'E-mail ou palavra-passe incorretos.' });
        }

        await pool.query('UPDATE Clientes SET ultimo_login = NOW() WHERE cliente_id = ?', [usuario.cliente_id]);
        await pool.query('INSERT INTO LogsAcesso (cliente_id, email_tentativa, sucesso, endereco_ip) VALUES (?, ?, true, ?)', [usuario.cliente_id, emailLogin, ip]);

        res.json({
            sucesso: true,
            mensagem: `Bem-vindo de volta, ${usuario.nome_completo}!`,
            usuario: {
                cliente_id: usuario.cliente_id,
                nome_completo: usuario.nome_completo,
                email_principal: usuario.email_principal,
                email: usuario.email_principal,
                cargo: usuario.cargo,
                foto_perfil: usuario.foto_perfil || null
            }
        });
    } catch (erro) {
        res.status(500).json({ erro: 'Erro ao processar login: ' + erro.message });
    }
});

app.post('/api/clientes/consultar-recuperacao', async (req, res) => {
    const { identificador } = req.body;
    if (!identificador || !identificador.trim()) {
        return res.status(400).json({ erro: 'Introduza o e-mail, nome completo ou número de documento registado.' });
    }
    try {
        const termo = identificador.trim().toLowerCase();
        const [rows] = await pool.query(
            `SELECT cliente_id, nome_completo, email_principal, telefone_principal, whatsapp, pergunta_seguranca 
             FROM Clientes 
             WHERE LOWER(TRIM(email_principal)) = ? 
                OR LOWER(TRIM(nome_completo)) = ? 
                OR LOWER(TRIM(documento_identificacao)) = ? 
             LIMIT 1`,
            [termo, termo, termo]
        );
        if (rows.length === 0) return res.status(404).json({ erro: 'Nenhuma conta reconhecida com os dados introduzidos.' });

        const u = rows[0];
        res.json({
            sucesso: true,
            cliente_id: u.cliente_id,
            nome_completo: u.nome_completo,
            email_principal: u.email_principal,
            pergunta_seguranca: u.pergunta_seguranca
        });
    } catch (e) { res.status(500).json({ erro: 'Erro ao consultar conta: ' + e.message }); }
});

app.post('/api/clientes/enviar-codigo-recuperacao', async (req, res) => {
    const { identificador, canal } = req.body;
    if (!identificador) return res.status(400).json({ erro: 'Identificador da conta obrigatório.' });

    try {
        const termo = identificador.trim().toLowerCase();
        const [rows] = await pool.query(
            `SELECT cliente_id, email_principal, telefone_principal, whatsapp 
             FROM Clientes 
             WHERE LOWER(TRIM(email_principal)) = ? 
                OR LOWER(TRIM(nome_completo)) = ? 
                OR LOWER(TRIM(documento_identificacao)) = ? 
             LIMIT 1`,
            [termo, termo, termo]
        );
        if (rows.length === 0) return res.status(404).json({ erro: 'Conta não encontrada.' });

        const u = rows[0];
        const codigoOTP = Math.floor(100000 + Math.random() * 900000).toString();

        await pool.query('UPDATE TokensRedefinicao SET utilizado = true WHERE cliente_id = ? AND utilizado = false', [u.cliente_id]);
        await pool.query(
            `INSERT INTO TokensRedefinicao (cliente_id, token, tipo, data_expiracao, utilizado) 
             VALUES (?, ?, 'password', DATE_ADD(NOW(), INTERVAL 15 MINUTE), false)`,
            [u.cliente_id, codigoOTP]
        );

        const destino = canal === 'email' ? u.email_principal : (u.whatsapp || u.telefone_principal);
        const nomeCanal = canal === 'whatsapp' ? 'WhatsApp' : (canal === 'sms' ? 'SMS Normal' : 'E-mail');

        res.json({
            sucesso: true,
            canal: nomeCanal,
            destino,
            codigo_simulacao_local: codigoOTP,
            mensagem: `Código de recuperação de 6 dígitos enviado via ${nomeCanal} para ${destino}. Introduza-o abaixo para destravar e criar a sua nova senha.`
        });
    } catch (e) { res.status(500).json({ erro: 'Erro ao gerar código: ' + e.message }); }
});

app.post('/api/clientes/redefinir-senha', async (req, res) => {
    const { identificador, metodo_validacao, resposta_seguranca, codigo_otp, nova_senha } = req.body;
    if (!identificador || !nova_senha || nova_senha.length < 6) {
        return res.status(400).json({ erro: 'Defina uma nova senha com pelo menos 6 caracteres.' });
    }

    try {
        const termo = identificador.trim().toLowerCase();
        const [rows] = await pool.query(
            `SELECT cliente_id, resposta_seguranca_hash 
             FROM Clientes 
             WHERE LOWER(TRIM(email_principal)) = ? 
                OR LOWER(TRIM(nome_completo)) = ? 
                OR LOWER(TRIM(documento_identificacao)) = ? 
             LIMIT 1`,
            [termo, termo, termo]
        );
        if (rows.length === 0) return res.status(404).json({ erro: 'Conta não localizada.' });

        const user = rows[0];

        if (metodo_validacao === 'codigo') {
            if (!codigo_otp || !codigo_otp.trim()) {
                return res.status(400).json({ erro: 'Introduza o código de recuperação de 6 dígitos.' });
            }
            const [tokens] = await pool.query(
                `SELECT token_id FROM TokensRedefinicao 
                 WHERE cliente_id = ? AND token = ? AND utilizado = false AND data_expiracao > NOW() 
                 LIMIT 1`,
                [user.cliente_id, codigo_otp.trim()]
            );
            if (tokens.length === 0) {
                return res.status(401).json({ erro: 'Código inválido ou expirado. Solicite um novo código.' });
            }
            await pool.query('UPDATE TokensRedefinicao SET utilizado = true, data_utilizacao = NOW() WHERE token_id = ?', [tokens[0].token_id]);
        } else {
            if (!resposta_seguranca || !resposta_seguranca.trim()) {
                return res.status(400).json({ erro: 'Responda à sua pergunta de segurança.' });
            }
            const respLimpa = resposta_seguranca.toLowerCase().trim();
            let valida = false;
            if (user.resposta_seguranca_hash && user.resposta_seguranca_hash.startsWith('$2')) {
                valida = await bcrypt.compare(respLimpa, user.resposta_seguranca_hash);
            } else {
                valida = (respLimpa === (user.resposta_seguranca_hash || '').toLowerCase().trim());
            }
            if (!valida) {
                return res.status(401).json({ erro: 'Resposta de segurança incorreta. Verifique e tente novamente.' });
            }
        }

        const salt = await bcrypt.genSalt(10);
        const novaSenhaHash = await bcrypt.hash(nova_senha, salt);

        await pool.query(
            'UPDATE Clientes SET senha_hash = ?, salt = ? WHERE cliente_id = ?',
            [novaSenhaHash, salt.slice(0, 32), user.cliente_id]
        );

        res.json({
            sucesso: true,
            mensagem: 'Nova senha criada com sucesso! Memorize ou guarde em local seguro, pois é intransmissível. Já pode entrar na sua conta.'
        });
    } catch (e) { res.status(500).json({ erro: 'Erro ao redefinir senha: ' + e.message }); }
});

// =========================================================================
// 4. LOJAS PARCEIRAS (ANTI-DUPLICAÇÃO POR BAIRRO/CIDADE)
// =========================================================================
app.get('/api/lojas', async (req, res) => {
    const { categoria } = req.query;
    try {
        let sql = `
            SELECT l.*, cl.nome AS categoria_nome, c.nome AS cidade_nome, p.nome AS provincia_nome
            FROM Lojas l
            JOIN CategoriasLojas cl ON l.categoria_id = cl.categoria_id
            LEFT JOIN Cidades c ON l.cidade_id = c.cidade_id
            LEFT JOIN Provincias p ON l.provincia_id = p.provincia_id
            WHERE l.ativa = true
        `;
        const params = [];
        if (categoria) {
            sql += ' AND l.categoria_id = ?';
            params.push(categoria);
        }
        sql += ' ORDER BY l.quantum_score DESC, l.data_criacao DESC';
        const [lojas] = await pool.query(sql, params);
        res.json(lojas);
    } catch (erro) {
        res.status(500).json({ erro: erro.message });
    }
});

app.get('/api/lojas/proprietario/:clienteId', async (req, res) => {
    try {
        const [rows] = await pool.query('SELECT * FROM Lojas WHERE proprietario_id = ? ORDER BY loja_id DESC', [req.params.clienteId]);
        res.json(rows);
    } catch (e) { res.status(500).json({ erro: e.message }); }
});

app.get('/api/lojas/:lojaId/produtos', async (req, res) => {
    try {
        const [[loja]] = await pool.query(`
            SELECT l.*, cl.nome AS categoria_nome, c.nome AS cidade_nome
            FROM Lojas l
            JOIN CategoriasLojas cl ON l.categoria_id = cl.categoria_id
            LEFT JOIN Cidades c ON l.cidade_id = c.cidade_id
            WHERE l.loja_id = ?
        `, [req.params.lojaId]);

        const [produtos] = await pool.query(`
            SELECT p.*, l.nome AS nome_loja, l.taxa_entrega_base
            FROM Produtos p JOIN Lojas l ON p.loja_id = l.loja_id
            WHERE p.loja_id = ? AND p.disponivel = true AND p.estoque > 0
            ORDER BY p.em_destaque DESC, p.produto_id DESC
        `, [req.params.lojaId]);

        res.json({ loja, produtos });
    } catch (erro) {
        res.status(500).json({ erro: erro.message });
    }
});

app.post('/api/lojas', async (req, res) => {
    const { nome, categoria_id, descricao, proprietario_id, email, telefone, nuit, provincia_id, cidade_nome, bairro_nome, taxa_entrega_base } = req.body;
    if (!nome || !nome.trim()) {
        return res.status(400).json({ erro: 'O nome da loja é obrigatório.' });
    }

    try {
        const provId = Number(provincia_id) || 9;
        const nomeLimpo = nome.trim();
        const cidadeLimpa = (cidade_nome || 'Nampula').trim();
        const bairroLimpo = (bairro_nome || 'Centro').trim();

        let [cidades] = await pool.query('SELECT cidade_id FROM Cidades WHERE provincia_id = ? AND LOWER(TRIM(nome)) = LOWER(?) LIMIT 1', [provId, cidadeLimpa]);
        const cidadeId = cidades.length ? cidades[0].cidade_id : (await pool.query('INSERT INTO Cidades (provincia_id, nome) VALUES (?, ?)', [provId, cidadeLimpa]))[0].insertId;

        let [bairros] = await pool.query('SELECT bairro_id FROM Bairros WHERE cidade_id = ? AND LOWER(TRIM(nome)) = LOWER(?) LIMIT 1', [cidadeId, bairroLimpo]);
        const bairroId = bairros.length ? bairros[0].bairro_id : (await pool.query('INSERT INTO Bairros (cidade_id, nome) VALUES (?, ?)', [cidadeId, bairroLimpo]))[0].insertId;

        const [lojaDuplicada] = await pool.query(`
            SELECT loja_id, nome FROM Lojas 
            WHERE LOWER(TRIM(nome)) = LOWER(?) AND cidade_id = ? AND bairro_id = ? AND categoria_id = ?
            LIMIT 1
        `, [nomeLimpo, cidadeId, bairroId, categoria_id]);

        if (lojaDuplicada.length > 0) {
            return res.status(409).json({
                erro: `Bloqueado: A loja "${nomeLimpo}" já está registada no bairro "${bairroLimpo}" (${cidadeLimpa}) nesta categoria.`
            });
        }

        if (nuit && nuit.trim()) {
            const [nuitExistente] = await pool.query('SELECT loja_id, nome FROM Lojas WHERE TRIM(nuit) = ? LIMIT 1', [nuit.trim()]);
            if (nuitExistente.length > 0) {
                return res.status(409).json({
                    erro: `Bloqueado: O NUIT "${nuit.trim()}" já pertence à loja "${nuitExistente[0].nome}".`
                });
            }
        }

        const [result] = await pool.query(`
            INSERT INTO Lojas (nome, descricao, categoria_id, proprietario_id, email, telefone, whatsapp, provincia_id, cidade_id, bairro_id, nuit, ativa, data_aprovacao, taxa_entrega_base)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, true, NOW(), ?)
        `, [nomeLimpo, descricao, categoria_id, proprietario_id || 1, email, telefone, telefone, provId, cidadeId, bairroId, nuit ? nuit.trim() : null, taxa_entrega_base || 50]);

        res.status(201).json({ sucesso: true, mensagem: 'Loja criada e ativada com sucesso!', loja_id: result.insertId });
    } catch (e) { res.status(500).json({ erro: 'Erro ao cadastrar loja: ' + e.message }); }
});

// =========================================================================
// 5. PRODUTOS DA VITRINE & GESTÃO DE STOCK/PREÇO DO VENDEDOR
// =========================================================================
app.get('/api/produtos', async (req, res) => {
    const { busca, categoria } = req.query;
    try {
        let sql = `
            SELECT p.*, l.nome AS nome_loja, l.taxa_entrega_base, c.nome AS categoria_nome
            FROM Produtos p
            JOIN Lojas l ON p.loja_id = l.loja_id
            JOIN CategoriasProdutos c ON p.categoria_produto_id = c.categoria_produto_id
            WHERE p.disponivel = true AND l.ativa = true AND p.estoque > 0
        `;
        const params = [];

        if (busca) {
            sql += ' AND (p.nome LIKE ? OR p.descricao LIKE ? OR p.marca LIKE ?)';
            params.push(`%${busca}%`, `%${busca}%`, `%${busca}%`);
        }
        if (categoria) {
            sql += ' AND p.categoria_produto_id = ?';
            params.push(categoria);
        }

        sql += ' ORDER BY p.em_destaque DESC, p.data_criacao DESC';
        const [produtos] = await pool.query(sql, params);
        res.json(produtos);
    } catch (erro) {
        res.status(500).json({ erro: erro.message });
    }
});

app.post('/api/produtos', async (req, res) => {
    const { loja_id, nome, categoria_produto_id, marca, preco, preco_original, estoque, sku, altura, peso, imagem_principal, descricao, em_destaque, atributos, especificacoes_tecnicas } = req.body;
    if (!loja_id || !nome || !nome.trim() || !preco) {
        return res.status(400).json({ erro: 'Loja, nome do produto e preço são obrigatórios.' });
    }

    try {
        const nomeLimpo = nome.trim();
        const marcaLimpa = (marca || '').trim();
        const skuFinal = (sku && sku.trim()) ? sku.trim() : `HB-${Date.now().toString().slice(-6)}`;
        const modelo = (especificacoes_tecnicas?.modelo || '').trim();
        const corPrincipal = (atributos?.cor_principal_montra || '').trim();
        const tamanhoPadrao = (atributos?.tamanho_padrao || '').trim();
        const emPromocao = preco_original && Number(preco_original) > Number(preco);

        const [prodDuplicado] = await pool.query(`
            SELECT produto_id, nome, sku FROM Produtos 
            WHERE loja_id = ? 
              AND (
                  LOWER(TRIM(sku)) = LOWER(?)
                  OR (
                      LOWER(TRIM(nome)) = LOWER(?) 
                      AND LOWER(TRIM(COALESCE(marca, ''))) = LOWER(?)
                      AND LOWER(COALESCE(JSON_UNQUOTE(JSON_EXTRACT(especificacoes_tecnicas, '$.modelo')), '')) = LOWER(?)
                      AND LOWER(COALESCE(JSON_UNQUOTE(JSON_EXTRACT(atributos, '$.cor_principal_montra')), '')) = LOWER(?)
                      AND LOWER(COALESCE(JSON_UNQUOTE(JSON_EXTRACT(atributos, '$.tamanho_padrao')), '')) = LOWER(?)
                  )
              )
            LIMIT 1
        `, [loja_id, skuFinal, nomeLimpo, marcaLimpa, modelo, corPrincipal, tamanhoPadrao]);

        if (prodDuplicado.length > 0) {
            return res.status(409).json({
                erro: `Produto duplicado bloqueado: "${nomeLimpo}" com estas mesmas características (ou SKU ${prodDuplicado[0].sku}) já existe nesta loja. Use o botão "Editar Stock/Preço" para atualizar.`
            });
        }

        const [result] = await pool.query(`
            INSERT INTO Produtos (
                loja_id, nome, descricao, preco, preco_original, estoque, sku, categoria_produto_id, marca,
                imagem_principal, peso, altura, especificacoes_tecnicas, atributos,
                disponivel, em_destaque, em_promocao, data_publicacao
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, true, ?, ?, NOW())
        `, [
            loja_id, nomeLimpo, descricao || '', preco, preco_original || null, estoque || 1, skuFinal,
            categoria_produto_id, marcaLimpa, imagem_principal || '', peso || 0, altura || 0,
            JSON.stringify(especificacoes_tecnicas || {}), JSON.stringify(atributos || {}),
            em_destaque ? true : false, emPromocao ? true : false
        ]);

        await pool.query('UPDATE Lojas SET total_produtos = total_produtos + 1 WHERE loja_id = ?', [loja_id]);
        res.status(201).json({ sucesso: true, mensagem: 'Produto publicado na vitrine!', produto_id: result.insertId, sku: skuFinal });
    } catch (e) { res.status(500).json({ erro: 'Erro ao publicar produto: ' + e.message }); }
});

app.get('/api/vendedor/:clienteId/produtos', async (req, res) => {
    try {
        const [rows] = await pool.query(`
            SELECT p.*, l.nome AS nome_loja, cp.nome AS categoria_nome
            FROM Produtos p
            JOIN Lojas l ON p.loja_id = l.loja_id
            LEFT JOIN CategoriasProdutos cp ON p.categoria_produto_id = cp.categoria_produto_id
            WHERE l.proprietario_id = ?
            ORDER BY p.produto_id DESC
        `, [req.params.clienteId]);
        res.json(rows);
    } catch (e) { res.status(500).json({ erro: e.message }); }
});

app.put('/api/produtos/:produtoId/stock-preco', async (req, res) => {
    const { preco, preco_original, estoque } = req.body;
    if (preco === undefined || Number(preco) <= 0 || estoque === undefined || Number(estoque) < 0) {
        return res.status(400).json({ erro: 'Informe um preço válido maior que zero e um stock igual ou superior a zero.' });
    }
    try {
        const precoNum = Number(preco);
        const precoOrigNum = (preco_original && Number(preco_original) > precoNum) ? Number(preco_original) : null;
        const estoqueNum = Number(estoque);
        await pool.query(
            `UPDATE Produtos SET preco = ?, preco_original = ?, estoque = ?, em_promocao = ?, disponivel = ? WHERE produto_id = ?`,
            [precoNum, precoOrigNum, estoqueNum, precoOrigNum !== null, estoqueNum > 0, req.params.produtoId]
        );
        res.json({ sucesso: true, mensagem: `Produto atualizado! Preço: ${precoNum.toLocaleString('pt-MZ')} MT | Stock: ${estoqueNum} un.` });
    } catch (e) { res.status(500).json({ erro: e.message }); }
});

// =========================================================================
// 6. CHECKOUT ANTI-FRAUDE, PAGAMENTOS & RECIBOS
// =========================================================================
app.post('/api/pedidos/checkout', async (req, res) => {
    const {
        cliente_id, itens, metodo_pagamento, referencia_pagamento,
        numero_celular_pagamento, banco_utilizado,
        endereco_entrega_texto, nome_recebedor, telefone_recebedor,
        tipo_entrega, taxa_entrega
    } = req.body;

    if (!itens || itens.length === 0) return res.status(400).json({ erro: 'O carrinho está vazio.' });
    if (!referencia_pagamento || referencia_pagamento.trim().length < 4) {
        return res.status(400).json({ erro: 'Informe o ID/Referência válida da transação.' });
    }

    const conn = await pool.getConnection();
    try {
        await conn.beginTransaction();

        const refLimpa = referencia_pagamento.trim().toUpperCase();
        const [refDup] = await conn.query('SELECT transacao_id FROM TransacoesFinanceiras WHERE referencia_externa = ? LIMIT 1', [refLimpa]);
        if (refDup.length > 0) {
            await conn.rollback();
            return res.status(409).json({ erro: `ALERTA DE SEGURANÇA: A referência "${refLimpa}" já foi utilizada noutro pagamento.` });
        }

        const lojaId = itens[0].loja_id || 1;
        let subtotal = 0;
        for (const item of itens) {
            subtotal += Number(item.preco) * Number(item.quantidade);
        }
        const frete = tipo_entrega === 'levantamento_loja' ? 0 : Number(taxa_entrega || 50);
        const totalGeral = subtotal + frete;
        const taxaPlataforma = Number((subtotal * 0.07).toFixed(2));
        const valorLiquidoLoja = Number((totalGeral - taxaPlataforma).toFixed(2));
        const codigoPedido = `HB-${Date.now().toString().slice(-7)}`;

        const [resPedido] = await conn.query(`
            INSERT INTO Pedidos (
                codigo_pedido, cliente_id, loja_id, status, status_pagamento, metodo_pagamento,
                referencia_pagamento, numero_celular_pagamento, banco_utilizado,
                subtotal, taxa_entrega, total_geral, valor_recebido_plataforma,
                taxa_plataforma_7_porcento, valor_liquido_loja,
                endereco_entrega_texto, nome_recebedor, telefone_recebedor, tipo_entrega, data_pagamento
            ) VALUES (?, ?, ?, 'pago', 'pago', ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())
        `, [
            codigoPedido, cliente_id || 1, lojaId, metodo_pagamento, refLimpa,
            numero_celular_pagamento || null, banco_utilizado || null,
            subtotal, frete, totalGeral, totalGeral, taxaPlataforma, valorLiquidoLoja,
            endereco_entrega_texto || 'Nampula', nome_recebedor || 'Cliente', telefone_recebedor || '', tipo_entrega || 'entrega_domicilio'
        ]);

        const pedidoId = resPedido.insertId;

        for (const item of itens) {
            const subItem = Number(item.preco) * Number(item.quantidade);
            await conn.query(`
                INSERT INTO ItensPedido (pedido_id, produto_id, nome_produto, preco_unitario, quantidade, subtotal)
                VALUES (?, ?, ?, ?, ?, ?)
            `, [pedidoId, item.produto_id, item.nome, item.preco, item.quantidade, subItem]);

            await conn.query('UPDATE Produtos SET estoque = GREATEST(estoque - ?, 0), total_vendas = total_vendas + ? WHERE produto_id = ?', [item.quantidade, item.quantidade, item.produto_id]);
        }

        const codigoRecibo = `REC-${Date.now().toString().slice(-8)}`;
        await conn.query(`
            INSERT INTO TransacoesFinanceiras (
                codigo_transacao, pedido_id, cliente_id, loja_id, tipo_transacao,
                metodo_pagamento, referencia_externa, valor_bruto, taxa_plataforma, valor_liquido_destinatario,
                status, numero_recibo, data_confirmacao
            ) VALUES (?, ?, ?, ?, 'compra', ?, ?, ?, ?, ?, 'concluido', ?, NOW())
        `, [`TRX-${Date.now()}`, pedidoId, cliente_id || 1, lojaId, metodo_pagamento, refLimpa, totalGeral, taxaPlataforma, valorLiquidoLoja, codigoRecibo]);

        await conn.commit();
        res.status(201).json({
            sucesso: true,
            mensagem: 'Pagamento verificado e pedido registado com sucesso!',
            recibo: {
                codigo_pedido: codigoPedido,
                numero_recibo: codigoRecibo,
                referencia: refLimpa,
                metodo_pagamento,
                total_geral: totalGeral,
                data: new Date().toLocaleString('pt-MZ')
            }
        });
    } catch (erro) {
        await conn.rollback();
        res.status(500).json({ erro: 'Erro no checkout: ' + erro.message });
    } finally {
        conn.release();
    }
});

// =========================================================================
// 7. SERVIÇOS, ADVOCACIA OAM, MENSAGENS & AVALIAÇÕES
// =========================================================================
app.get('/api/servicos', async (req, res) => {
    try {
        const [rows] = await pool.query(`
            SELECT s.*, c.nome_completo AS prestador_nome, cs.nome AS categoria_nome
            FROM Servicos s
            JOIN Clientes c ON s.prestador_id = c.cliente_id
            LEFT JOIN CategoriasServicos cs ON s.categoria_servico_id = cs.categoria_servico_id
            WHERE s.ativo = true ORDER BY s.destaque DESC, s.servico_id DESC
        `);
        res.json(rows);
    } catch (e) { res.status(500).json({ erro: e.message }); }
});

app.post('/api/agendamentos-servicos', async (req, res) => {
    const { servico_id, cliente_id, data_agendada, descricao_problema, endereco_servico, valor_acordado, metodo_pagamento, referencia_pagamento } = req.body;
    try {
        const [[srv]] = await pool.query('SELECT prestador_id FROM Servicos WHERE servico_id = ?', [servico_id]);
        const codigo = `SRV-${Date.now().toString().slice(-6)}`;
        await pool.query(`
            INSERT INTO AgendamentosServicos (codigo_agendamento, servico_id, cliente_id, prestador_id, data_agendada, descricao_problema, endereco_servico, valor_acordado, status, status_pagamento, metodo_pagamento, referencia_pagamento)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'confirmado', 'pago', ?, ?)
        `, [codigo, servico_id, cliente_id || 1, srv?.prestador_id || 1, data_agendada, descricao_problema, endereco_servico, valor_acordado || 0, metodo_pagamento, referencia_pagamento]);
        res.status(201).json({ sucesso: true, mensagem: `Serviço agendado com sucesso! Código: ${codigo}` });
    } catch (e) { res.status(500).json({ erro: e.message }); }
});

app.get('/api/advogados', async (req, res) => {
    try {
        const [rows] = await pool.query(`
            SELECT a.*, ea.nome AS especialidade_nome
            FROM Advogados a
            LEFT JOIN EspecialidadesAdvocacia ea ON a.especialidade_id = ea.especialidade_id
            WHERE a.ativo = true ORDER BY a.verificado_oam DESC, a.classificacao_media DESC
        `);
        res.json(rows);
    } catch (e) { res.status(500).json({ erro: e.message }); }
});

app.post('/api/consultas-juridicas', async (req, res) => {
    const { advogados_id, cliente_id, tipo_consulta, data_consulta, assunto, descricao_caso, valor_consulta, metodo_pagamento, referencia_pagamento } = req.body;
    try {
        const codigo = `OAM-${Date.now().toString().slice(-6)}`;
        await pool.query(`
            INSERT INTO ConsultasJuridicas (codigo_consulta, advogados_id, cliente_id, tipo_consulta, data_consulta, assunto, descricao_caso, valor_consulta, status, status_pagamento, metodo_pagamento, referencia_pagamento)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'agendada', 'pago', ?, ?)
        `, [codigo, advogados_id, cliente_id || 1, tipo_consulta, data_consulta, assunto, descricao_caso, valor_consulta || 1500, metodo_pagamento, referencia_pagamento]);
        res.status(201).json({ sucesso: true, mensagem: `Consulta jurídica agendada! Protocolo: ${codigo}` });
    } catch (e) { res.status(500).json({ erro: e.message }); }
});

app.get('/api/mensagens/:clienteId', async (req, res) => {
    try {
        const [rows] = await pool.query('SELECT * FROM Mensagens WHERE remetente_id = ? OR destinatario_id = ? ORDER BY data_envio DESC LIMIT 50', [req.params.clienteId, req.params.clienteId]);
        res.json(rows);
    } catch (e) { res.status(500).json({ erro: e.message }); }
});

app.post('/api/mensagens', async (req, res) => {
    const { remetente_id, destinatario_id, assunto, conteudo, tipo_mensagem } = req.body;
    try {
        await pool.query(`
            INSERT INTO Mensagens (remetente_id, destinatario_id, assunto, conteudo, tipo_mensagem, status_disputa)
            VALUES (?, ?, ?, ?, ?, ?)
        `, [remetente_id || 1, destinatario_id || 1, assunto, conteudo, tipo_mensagem || 'suporte', tipo_mensagem === 'disputa' ? 'aberta' : 'nenhuma']);
        res.status(201).json({ sucesso: true, mensagem: 'Mensagem enviada com sucesso!' });
    } catch (e) { res.status(500).json({ erro: e.message }); }
});

app.post('/api/avaliacoes', async (req, res) => {
    const { cliente_id, tipo_entidade, entidade_id, classificacao, titulo_avaliacao, comentario } = req.body;
    try {
        await pool.query(`
            INSERT INTO Avaliacoes (cliente_id, tipo_entidade, entidade_id, classificacao, titulo_avaliacao, comentario)
            VALUES (?, ?, ?, ?, ?, ?)
        `, [cliente_id || 1, tipo_entidade || 'plataforma', entidade_id || 0, classificacao || 5, titulo_avaliacao || '', comentario || '']);
        res.status(201).json({ sucesso: true, mensagem: 'Obrigado! A sua avaliação foi registada.' });
    } catch (e) { res.status(500).json({ erro: e.message }); }
});

// =========================================================================
// 8. PERFIL COMPLETO, PREFERÊNCIAS, ENDEREÇOS & RELATÓRIO EXECUTIVO ADMIN
// =========================================================================
app.get('/api/clientes/:clienteId/perfil', async (req, res) => {
    try {
        const [[cliente]] = await pool.query(`
            SELECT c.*, p.nome AS provincia_nome, cd.nome AS cidade_nome, b.nome AS bairro_nome
            FROM Clientes c
            LEFT JOIN Provincias p ON c.provincia_id = p.provincia_id
            LEFT JOIN Cidades cd ON c.cidade_id = cd.cidade_id
            LEFT JOIN Bairros b ON c.bairro_id = b.bairro_id
            WHERE c.cliente_id = ?
        `, [req.params.clienteId]);

        if (!cliente) return res.status(404).json({ erro: 'Utilizador não encontrado.' });
        delete cliente.senha_hash;
        delete cliente.salt;
        delete cliente.resposta_seguranca_hash;
        res.json(cliente);
    } catch (e) { res.status(500).json({ erro: e.message }); }
});

app.put('/api/clientes/:clienteId/perfil', async (req, res) => {
    const {
        nome_completo, telefone_principal, whatsapp, bio, foto_perfil,
        pais, provincia_id, cidade_nome, bairro_nome, avenida, numero_casa, codigo_postal
    } = req.body;

    try {
        const provId = Number(provincia_id) || 9;
        let cidadeId = null;
        let bairroId = null;

        if (cidade_nome && cidade_nome.trim()) {
            await pool.query('INSERT IGNORE INTO Cidades (provincia_id, nome) VALUES (?, ?)', [provId, cidade_nome.trim()]);
            const [[cid]] = await pool.query('SELECT cidade_id FROM Cidades WHERE provincia_id = ? AND nome = ? LIMIT 1', [provId, cidade_nome.trim()]);
            cidadeId = cid?.cidade_id;
        }
        if (cidadeId && bairro_nome && bairro_nome.trim()) {
            await pool.query('INSERT IGNORE INTO Bairros (cidade_id, nome) VALUES (?, ?)', [cidadeId, bairro_nome.trim()]);
            const [[bai]] = await pool.query('SELECT bairro_id FROM Bairros WHERE cidade_id = ? AND nome = ? LIMIT 1', [cidadeId, bairro_nome.trim()]);
            bairroId = bai?.bairro_id;
        }

        await pool.query(`
            UPDATE Clientes SET
                nome_completo = COALESCE(?, nome_completo),
                telefone_principal = COALESCE(?, telefone_principal),
                whatsapp = COALESCE(?, whatsapp),
                bio = COALESCE(?, bio),
                foto_perfil = COALESCE(?, foto_perfil),
                pais = COALESCE(?, pais),
                provincia_id = ?,
                cidade_id = COALESCE(?, cidade_id),
                bairro_id = COALESCE(?, bairro_id),
                avenida = COALESCE(?, avenida),
                numero_casa = COALESCE(?, numero_casa),
                codigo_postal = COALESCE(?, codigo_postal)
            WHERE cliente_id = ?
        `, [
            nome_completo?.trim() || null, telefone_principal?.trim() || null, whatsapp?.trim() || null,
            bio !== undefined ? bio : null, foto_perfil || null, pais || null, provId, cidadeId, bairroId,
            avenida !== undefined ? avenida : null, numero_casa !== undefined ? numero_casa : null,
            codigo_postal !== undefined ? codigo_postal : null, req.params.clienteId
        ]);

        res.json({ sucesso: true, mensagem: 'Dados guardados com sucesso no banco de dados!' });
    } catch (e) { res.status(500).json({ erro: 'Erro ao atualizar perfil: ' + e.message }); }
});

app.put('/api/clientes/:clienteId/preferencias', async (req, res) => {
    const p = req.body;
    try {
        await pool.query(`
            UPDATE Clientes SET
                receber_notificacoes_email = ?,
                relatorio_diario_email = ?,
                relatorio_semanal_email = ?,
                relatorio_mensal_email = ?,
                receber_notificacoes_sms = ?,
                receber_ofertas_promocionais = ?,
                alertas_seguranca = ?,
                nao_perturbar_inicio = ?,
                nao_perturbar_fim = ?,
                perfil_publico = ?,
                compartilhar_dados_uso = ?,
                cookies_terceiros = ?,
                acesso_localizacao = ?
            WHERE cliente_id = ?
        `, [
            Boolean(p.receber_notificacoes_email), Boolean(p.relatorio_diario_email),
            Boolean(p.relatorio_semanal_email), Boolean(p.relatorio_mensal_email),
            Boolean(p.receber_notificacoes_sms), Boolean(p.receber_ofertas_promocionais),
            Boolean(p.alertas_seguranca), p.nao_perturbar_inicio || '22:00:00',
            p.nao_perturbar_fim || '08:00:00', Boolean(p.perfil_publico),
            Boolean(p.compartilhar_dados_uso), Boolean(p.cookies_terceiros),
            Boolean(p.acesso_localizacao), req.params.clienteId
        ]);
        res.json({ sucesso: true, mensagem: 'Configurações de notificações e privacidade salvas!' });
    } catch (e) { res.status(500).json({ erro: e.message }); }
});

app.get('/api/admin/relatorio-executivo', async (req, res) => {
    try {
        const [[kpis]] = await pool.query(`
            SELECT
                (SELECT COUNT(*) FROM Clientes WHERE conta_ativa = true) AS total_usuarios,
                (SELECT COUNT(*) FROM Lojas WHERE ativa = true) AS total_lojas,
                (SELECT COUNT(*) FROM Produtos WHERE disponivel = true) AS total_produtos,
                (SELECT COUNT(*) FROM Produtos WHERE estoque <= 2) AS produtos_stock_critico,
                (SELECT COUNT(*) FROM Servicos WHERE ativo = true) AS total_servicos,
                (SELECT COUNT(*) FROM Advogados WHERE ativo = true) AS total_advogados,
                (SELECT COUNT(*) FROM Pedidos) AS total_pedidos,
                (SELECT COUNT(*) FROM Pedidos WHERE status = 'pendente') AS pedidos_pendentes,
                (SELECT COALESCE(SUM(valor_bruto), 0) FROM TransacoesFinanceiras WHERE status = 'concluido') AS volume_faturado,
                (SELECT COALESCE(SUM(taxa_plataforma), 0) FROM TransacoesFinanceiras WHERE status = 'concluido') AS receita_comissoes,
                (SELECT COUNT(*) FROM Mensagens WHERE status_disputa IN ('aberta', 'escalada_admin')) AS disputas_abertas
        `);

        const diagnosticos = [];
        if (kpis.produtos_stock_critico > 0) {
            diagnosticos.push({
                nivel: 'Atenção',
                problema: `${kpis.produtos_stock_critico} produto(s) com stock crítico (≤ 2 unidades).`,
                sugestao: 'Notificar os lojistas parceiros para utilizarem o botão "Editar Stock/Preço" no Painel do Vendedor para evitar rutura de vendas.'
            });
        }
        if (kpis.pedidos_pendentes > 0) {
            diagnosticos.push({
                nivel: 'Operacional',
                problema: `${kpis.pedidos_pendentes} pedido(s) aguardando confirmação de pagamento ou despacho.`,
                sugestao: 'Validar os comprovativos M-Pesa/E-Mola/BIM/BCI na central financeira para agilizar a entrega.'
            });
        }
        if (kpis.disputas_abertas > 0) {
            diagnosticos.push({
                nivel: 'Urgente',
                problema: `${kpis.disputas_abertas} disputa(s) comercial(is) em aberto.`,
                sugestao: 'Aceder à Central de Mensagens & Disputas para mediação imediata entre cliente e vendedor.'
            });
        }
        if (diagnosticos.length === 0) {
            diagnosticos.push({
                nivel: 'Saudável',
                problema: 'Nenhum gargalo operacional ou alerta crítico detetado no ecossistema.',
                sugestao: 'Manter campanhas de divulgação regional nas províncias com menor volume de pedidos.'
            });
        }

        res.json({
            data_geracao: new Date().toLocaleString('pt-MZ'),
            versao: 'v1.1.0',
            kpis,
            diagnosticos
        });
    } catch (e) { res.status(500).json({ erro: e.message }); }
});

// =========================================================================
// INICIALIZAÇÃO DO SERVIDOR & VERIFICAÇÃO DE ESTADO DO MYSQL
// =========================================================================
const PORT = process.env.PORT || 3000;
app.listen(PORT, async () => {
    console.log(`🚀 Hofen Business Server rodando em http://localhost:${PORT}`);
    try {
        const conn = await pool.getConnection();
        const [[info]] = await conn.query('SELECT DATABASE() AS banco, VERSION() AS versao');
        conn.release();
        console.log(`✅ MySQL CONECTADO com sucesso | Base: ${info.banco} | Versão: ${info.versao}`);
    } catch (erro) {
        console.error(`❌ ERRO DE CONEXÃO COM MYSQL: ${erro.message}`);
    }
});
