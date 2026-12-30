const express = require('express');
const mysql = require('mysql2');
const cors = require('cors');

const app = express();
app.use(cors()); // Permite que a página web comunique com este servidor
app.use(express.json()); // Permite ler dados enviados em formato JSON

// 1. Configuração da ligação ao MySQL
const banco = mysql.createConnection({
    host: 'localhost',
    user: 'root',
    password: 'Hofenbusiness2026', // <-- COLOCA A TUA SENHA DO MYSQL AQUI
    database: 'Plataforma_Hofen_Business_01'
});

// 2. Testar a ligação
banco.connect((erro) => {
    if (erro) {
        console.error('Erro ao ligar ao MySQL:', erro);
        return;
    }
    console.log('Sucesso: Conectado ao banco de dados MySQL!');
});

// 3. Rota que recebe os dados da página web e guarda no banco
app.post('/cadastrar', (req, res) => {
    const { nome, email } = req.body;
    const sql = 'INSERT INTO utilizadores (nome, email) VALUES (?, ?)';
    
    banco.query(sql, [nome, email], (erro, resultado) => {
        if (erro) {
            console.error(erro);
            return res.status(500).json({ mensagem: 'Erro ao guardar no banco.' });
        }
        res.json({ mensagem: 'Dados guardados com sucesso!' });
    });
});

// 4. Ligar o servidor na porta 3306
app.listen(3306, () => {
    console.log('Servidor a correr em http://localhost:3306');
});
