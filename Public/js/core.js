const API_URL = 'http://localhost:3000/api';

function obterUsuarioSessao() {
    try {
        return JSON.parse(localStorage.getItem('hofen_usuario')) || null;
    } catch (e) {
        return null;
    }
}

function obterCarrinho() {
    try {
        return JSON.parse(localStorage.getItem('hofen_carrinho')) || [];
    } catch (e) {
        return [];
    }
}

function salvarCarrinho(carrinho) {
    localStorage.setItem('hofen_carrinho', JSON.stringify(carrinho));
    atualizarBadgeCarrinho();
}

function atualizarBadgeCarrinho() {
    const badge = document.getElementById('hb-cart-badge');
    if (!badge) return;
    const totalItens = obterCarrinho().reduce((acc, item) => acc + Number(item.quantidade || 1), 0);
    badge.textContent = totalItens;
    badge.style.display = totalItens > 0 ? 'inline-block' : 'none';
}

function executarBuscaGlobalHeader() {
    const inp = document.getElementById('hb-global-search');
    if (!inp) return;
    const termo = inp.value.trim();
    if (!termo) return;
    window.location.href = `index.html?q=${encodeURIComponent(termo)}`;
}

function renderizarLayoutUnificado(paginaAtiva) {
    const usuario = obterUsuarioSessao();
    const logoSalva = localStorage.getItem('hofen_logo_url');

    const logoHtml = logoSalva
        ? `<img src="${logoSalva}" alt="Hofen Business" style="height:36px; width:auto; border-radius:8px; object-fit:contain;">`
        : `<div class="hb-logo-badge">HB</div>`;

    const avatarHtml = (usuario && usuario.foto_perfil)
        ? `<img src="${usuario.foto_perfil}" alt="Perfil" style="width:26px; height:26px; border-radius:50%; object-fit:cover; border:1.5px solid #00f0ff; vertical-align:middle;">`
        : `<span>👤</span>`;

    const linkConta = usuario
        ? `<a href="definicoes.html" class="hb-nav-item ${paginaAtiva === 'definicoes' ? 'active' : ''}" style="display:inline-flex; align-items:center; gap:6px;">${avatarHtml} ${usuario.nome_completo.split(' ')[0]}</a>`
        : `<a href="auth.html" class="hb-nav-item ${paginaAtiva === 'conta' ? 'active' : ''}">🔐 Entrar / Registar</a>`;

    const headerEl = document.getElementById('hb-header-placeholder');
    if (headerEl) {
        headerEl.innerHTML = `
            <header class="hb-header">
                <div class="hb-header-inner">
                    <a href="index.html" class="hb-logo">
                        ${logoHtml}
                        <div>
                            <span class="hb-logo-title">Hofen <strong>Business</strong></span>
                            <span class="hb-logo-sub">Ecossistema Digital B2C/B2B</span>
                        </div>
                    </a>

                    <div class="hb-search-box">
                        <input type="text" id="hb-global-search" placeholder="Pesquisar produtos, lojas, serviços ou advogados..." onkeydown="if(event.key==='Enter') executarBuscaGlobalHeader()">
                        <button type="button" onclick="executarBuscaGlobalHeader()">🔍</button>
                    </div>

                    <nav class="hb-nav">
                        <a href="index.html" class="hb-nav-item ${paginaAtiva === 'inicio' ? 'active' : ''}">Início</a>
                        <a href="vitrine.html" class="hb-nav-item ${paginaAtiva === 'vitrine' ? 'active' : ''}">
                            Vitrine <span id="hb-cart-badge" class="hb-badge" style="display:none;">0</span>
                        </a>
                        <a href="lojas.html" class="hb-nav-item ${paginaAtiva === 'lojas' ? 'active' : ''}">Lojas</a>
                        <a href="servicos.html" class="hb-nav-item ${paginaAtiva === 'servicos' ? 'active' : ''}">Serviços</a>
                        <a href="advocacia.html" class="hb-nav-item ${paginaAtiva === 'advocacia' ? 'active' : ''}">Advocacia</a>
                        <a href="vendedor.html" class="hb-nav-item ${paginaAtiva === 'vendedor' ? 'active' : ''}">Vendedor</a>
                        <a href="mensagens.html" class="hb-nav-item ${paginaAtiva === 'mensagens' ? 'active' : ''}">Mensagens</a>
                        ${linkConta}
                        <a href="definicoes.html" class="hb-nav-item ${paginaAtiva === 'definicoes' ? 'active' : ''}" title="Definições & Privacidade">⚙️</a>
                    </nav>
                </div>
            </header>
        `;
    }

    const footerEl = document.getElementById('hb-footer-placeholder');
    if (footerEl) {
        footerEl.innerHTML = `
            <footer class="hb-footer">
                <div class="hb-footer-inner">
                    <div class="hb-footer-col">
                        <h4>Hofen Business, Limitada</h4>
                        <p>Plataforma integrada de comércio eletrónico, serviços técnicos e consultoria jurídica OAM em Moçambique.</p>
                        <p style="font-size:12px; opacity:0.8;">Av. Eduardo Mondlane, nº 1234, Nampula • NUIT: 400123456</p>
                    </div>
                    <div class="hb-footer-col">
                        <h4>Ecossistema</h4>
                        <a href="vitrine.html">Vitrine & Carrinho</a>
                        <a href="lojas.html">Lojas Parceiras</a>
                        <a href="servicos.html">Serviços Profissionais</a>
                        <a href="advocacia.html">Advocacia OAM</a>
                    </div>
                    <div class="hb-footer-col">
                        <h4>Conta & Legal</h4>
                        <a href="auth.html">Acesso & Conta Única</a>
                        <a href="vendedor.html">Painel do Vendedor</a>
                        <a href="definicoes.html">Privacidade & Informações Legais</a>
                        <a href="mensagens.html">Suporte & Mediação</a>
                    </div>
                </div>
                <div class="hb-footer-bottom">
                    © ${new Date().getFullYear()} Hofen Business, Limitada • Todos os direitos reservados • Nampula, Moçambique
                </div>
            </footer>
        `;
    }

    atualizarBadgeCarrinho();
}
