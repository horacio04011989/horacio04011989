const OPCOES_PAISES_HTML = `
    <option value="">Selecione o país</option>
    <optgroup label="🌍 África">
        <option value="MZ" selected>🇲🇿 Moçambique</option>
        <option value="ZA">🇿🇦 África do Sul</option>
        <option value="AO">🇦🇴 Angola</option>
        <option value="DZ">🇩🇿 Argélia</option>
        <option value="BJ">🇧🇯 Benin</option>
        <option value="BW">🇧🇼 Botsuana</option>
        <option value="BF">🇧🇫 Burkina Faso</option>
        <option value="BI">🇧🇮 Burundi</option>
        <option value="CV">🇨🇻 Cabo Verde</option>
        <option value="CM">🇨🇲 Camarões</option>
        <option value="TD">🇹🇩 Chade</option>
        <option value="KM">🇰🇲 Comores</option>
        <option value="CG">🇨🇬 Congo</option>
        <option value="CD">🇨🇩 Congo RD</option>
        <option value="CI">🇨🇮 Costa do Marfim</option>
        <option value="DJ">🇩🇯 Djibuti</option>
        <option value="EG">🇪🇬 Egito</option>
        <option value="ER">🇪🇷 Eritreia</option>
        <option value="SZ">🇸🇿 Suazilândia</option>
        <option value="ET">🇪🇹 Etiópia</option>
        <option value="GA">🇬🇦 Gabão</option>
        <option value="GM">🇬🇲 Gâmbia</option>
        <option value="GH">🇬🇭 Gana</option>
        <option value="GN">🇬🇳 Guiné</option>
        <option value="GW">🇬🇼 Guiné-Bissau</option>
        <option value="GQ">🇬🇶 Guiné Equatorial</option>
        <option value="LS">🇱🇸 Lesoto</option>
        <option value="LR">🇱🇷 Libéria</option>
        <option value="LY">🇱🇾 Líbia</option>
        <option value="MG">🇲🇬 Madagascar</option>
        <option value="MW">🇲🇼 Malawi</option>
        <option value="ML">🇲🇱 Mali</option>
        <option value="MA">🇲🇦 Marrocos</option>
        <option value="MU">🇲🇺 Maurício</option>
        <option value="MR">🇲🇷 Mauritânia</option>
        <option value="NA">🇳🇦 Namíbia</option>
        <option value="NE">🇳🇪 Níger</option>
        <option value="NG">🇳🇬 Nigéria</option>
        <option value="KE">🇰🇪 Quênia</option>
        <option value="RW">🇷🇼 Ruanda</option>
        <option value="ST">🇸🇹 São Tomé e Príncipe</option>
        <option value="SN">🇸🇳 Senegal</option>
        <option value="SC">🇸🇨 Seicheles</option>
        <option value="SL">🇸🇱 Serra Leoa</option>
        <option value="SO">🇸🇴 Somália</option>
        <option value="SD">🇸🇩 Sudão</option>
        <option value="SS">🇸🇸 Sudão do Sul</option>
        <option value="TZ">🇹🇿 Tanzânia</option>
        <option value="TG">🇹🇬 Togo</option>
        <option value="TN">🇹🇳 Tunísia</option>
        <option value="UG">🇺🇬 Uganda</option>
        <option value="ZM">🇿🇲 Zâmbia</option>
        <option value="ZW">🇿🇼 Zimbábue</option>
    </optgroup>
    <optgroup label="🌎 América">
        <option value="AR">🇦🇷 Argentina</option>
        <option value="BS">🇧🇸 Bahamas</option>
        <option value="BB">🇧🇧 Barbados</option>
        <option value="BZ">🇧🇿 Belize</option>
        <option value="BO">🇧🇴 Bolívia</option>
        <option value="BR">🇧🇷 Brasil</option>
        <option value="CA">🇨🇦 Canadá</option>
        <option value="CL">🇨🇱 Chile</option>
        <option value="CO">🇨🇴 Colômbia</option>
        <option value="CR">🇨🇷 Costa Rica</option>
        <option value="CU">🇨🇺 Cuba</option>
        <option value="DM">🇩🇲 Dominica</option>
        <option value="SV">🇸🇻 El Salvador</option>
        <option value="EC">🇪🇨 Equador</option>
        <option value="US">🇺🇸 Estados Unidos</option>
        <option value="GD">🇬🇩 Granada</option>
        <option value="GT">🇬🇹 Guatemala</option>
        <option value="GY">🇬🇾 Guiana</option>
        <option value="GF">🇬🇫 Guiana Francesa</option>
        <option value="HT">🇭🇹 Haiti</option>
        <option value="HN">🇭🇳 Honduras</option>
        <option value="JM">🇯🇲 Jamaica</option>
        <option value="MX">🇲🇽 México</option>
        <option value="NI">🇳🇮 Nicarágua</option>
        <option value="PA">🇵🇦 Panamá</option>
        <option value="PY">🇵🇾 Paraguai</option>
        <option value="PE">🇵🇪 Peru</option>
        <option value="DO">🇩🇴 República Dominicana</option>
        <option value="KN">🇰🇳 São Cristóvão e Nevis</option>
        <option value="LC">🇱🇨 Santa Lúcia</option>
        <option value="VC">🇻🇨 São Vicente e Granadinas</option>
        <option value="SR">🇸🇷 Suriname</option>
        <option value="TT">🇹🇹 Trinidad e Tobago</option>
        <option value="UY">🇺🇾 Uruguai</option>
        <option value="VE">🇻🇪 Venezuela</option>
    </optgroup>
    <optgroup label="🌍 Europa">
        <option value="PT">🇵🇹 Portugal</option>
        <option value="AL">🇦🇱 Albânia</option>
        <option value="DE">🇩🇪 Alemanha</option>
        <option value="AD">🇦🇩 Andorra</option>
        <option value="AT">🇦🇹 Áustria</option>
        <option value="BE">🇧🇪 Bélgica</option>
        <option value="BY">🇧🇾 Bielorrússia</option>
        <option value="BA">🇧🇦 Bósnia e Herzegovina</option>
        <option value="BG">🇧🇬 Bulgária</option>
        <option value="CY">🇨🇾 Chipre</option>
        <option value="HR">🇭🇷 Croácia</option>
        <option value="DK">🇩🇰 Dinamarca</option>
        <option value="SK">🇸🇰 Eslováquia</option>
        <option value="SI">🇸🇮 Eslovênia</option>
        <option value="ES">🇪🇸 Espanha</option>
        <option value="EE">🇪🇪 Estônia</option>
        <option value="FI">🇫🇮 Finlândia</option>
        <option value="FR">🇫🇷 França</option>
        <option value="GR">🇬🇷 Grécia</option>
        <option value="HU">🇭🇺 Hungria</option>
        <option value="IE">🇮🇪 Irlanda</option>
        <option value="IS">🇮🇸 Islândia</option>
        <option value="IT">🇮🇹 Itália</option>
        <option value="LV">🇱🇻 Letônia</option>
        <option value="LI">🇱🇮 Liechtenstein</option>
        <option value="LT">🇱🇹 Lituânia</option>
        <option value="LU">🇱🇺 Luxemburgo</option>
        <option value="MK">🇲🇰 Macedônia do Norte</option>
        <option value="MT">🇲🇹 Malta</option>
        <option value="MD">🇲🇩 Moldávia</option>
        <option value="MC">🇲🇨 Mônaco</option>
        <option value="ME">🇲🇪 Montenegro</option>
        <option value="NO">🇳🇴 Noruega</option>
        <option value="NL">🇳🇱 Países Baixos</option>
        <option value="PL">🇵🇱 Polônia</option>
        <option value="GB">🇬🇧 Reino Unido</option>
        <option value="CZ">🇨🇿 República Tcheca</option>
        <option value="RO">🇷🇴 Romênia</option>
        <option value="RU">🇷🇺 Rússia</option>
        <option value="SM">🇸🇲 San Marino</option>
        <option value="RS">🇷🇸 Sérvia</option>
        <option value="SE">🇸🇪 Suécia</option>
        <option value="CH">🇨🇭 Suíça</option>
        <option value="UA">🇺🇦 Ucrânia</option>
        <option value="VA">🇻🇦 Vaticano</option>
    </optgroup>
    <optgroup label="🌏 Ásia">
        <option value="AF">🇦🇫 Afeganistão</option>
        <option value="SA">🇸🇦 Arábia Saudita</option>
        <option value="AM">🇦🇲 Armênia</option>
        <option value="AZ">🇦🇿 Azerbaijão</option>
        <option value="BH">🇧🇭 Bahrein</option>
        <option value="BD">🇧🇩 Bangladesh</option>
        <option value="BT">🇧🇹 Butão</option>
        <option value="BN">🇧🇳 Brunei</option>
        <option value="KH">🇰🇭 Camboja</option>
        <option value="QA">🇶🇦 Catar</option>
        <option value="KZ">🇰🇿 Cazaquistão</option>
        <option value="CN">🇨🇳 China</option>
        <option value="KP">🇰🇵 Coreia do Norte</option>
        <option value="KR">🇰🇷 Coreia do Sul</option>
        <option value="AE">🇦🇪 Emirados Árabes Unidos</option>
        <option value="PH">🇵🇭 Filipinas</option>
        <option value="GE">🇬🇪 Geórgia</option>
        <option value="YE">🇾🇪 Iêmen</option>
        <option value="IN">🇮🇳 Índia</option>
        <option value="ID">🇮🇩 Indonésia</option>
        <option value="IR">🇮🇷 Irã</option>
        <option value="IQ">🇮🇶 Iraque</option>
        <option value="IL">🇮🇱 Israel</option>
        <option value="JP">🇯🇵 Japão</option>
        <option value="JO">🇯🇴 Jordânia</option>
        <option value="KG">🇰🇬 Quirguistão</option>
        <option value="KW">🇰🇼 Kuwait</option>
        <option value="LA">🇱🇦 Laos</option>
        <option value="LB">🇱🇧 Líbano</option>
        <option value="MY">🇲🇾 Malásia</option>
        <option value="MV">🇲🇻 Maldivas</option>
        <option value="MM">🇲🇲 Myanmar</option>
        <option value="MN">🇲🇳 Mongólia</option>
        <option value="NP">🇳🇵 Nepal</option>
        <option value="OM">🇴🇲 Omã</option>
        <option value="PK">🇵🇰 Paquistão</option>
        <option value="SG">🇸🇬 Singapura</option>
        <option value="SY">🇸🇾 Síria</option>
        <option value="LK">🇱🇰 Sri Lanka</option>
        <option value="TJ">🇹🇯 Tadjiquistão</option>
        <option value="TH">🇹🇭 Tailândia</option>
        <option value="TL">🇹🇱 Timor-Leste</option>
        <option value="TM">🇹🇲 Turcomenistão</option>
        <option value="TR">🇹🇷 Turquia</option>
        <option value="UZ">🇺🇿 Uzbequistão</option>
        <option value="VN">🇻🇳 Vietnã</option>
    </optgroup>
    <optgroup label="🌏 Oceania">
        <option value="AU">🇦🇺 Austrália</option>
        <option value="FJ">🇫🇯 Fiji</option>
        <option value="SB">🇸🇧 Ilhas Salomão</option>
        <option value="MH">🇲🇭 Ilhas Marshall</option>
        <option value="KI">🇰🇮 Kiribati</option>
        <option value="FM">🇫🇲 Micronésia</option>
        <option value="NR">🇳🇷 Nauru</option>
        <option value="NZ">🇳🇿 Nova Zelândia</option>
        <option value="PW">🇵🇼 Palau</option>
        <option value="PG">🇵🇬 Papua-Nova Guiné</option>
        <option value="WS">🇼🇸 Samoa</option>
        <option value="TO">🇹🇴 Tonga</option>
        <option value="TV">🇹🇻 Tuvalu</option>
        <option value="VU">🇻🇺 Vanuatu</option>
    </optgroup>
`;

const CODIGOS_POSTAIS_MZ = {
    'Maputo Cidade': '1100', 'Maputo Província': '1114', 'Gaza': '1200', 'Inhambane': '1300',
    'Sofala': '2100', 'Manica': '2200', 'Tete': '2300', 'Zambézia': '2400',
    'Nampula': '3100', 'Cabo Delgado': '3200', 'Niassa': '3300', 'Nacala Porto': '3105',
    'Matola': '1114', 'Beira': '2100', 'Chimoio': '2200', 'Quelimane': '2400',
    'Pemba': '3200', 'Lichinga': '3300', 'Xai-Xai': '1200', 'Vilankulo': '1304'
};

const DIVISOES_INTERNACIONAIS = {
    'ZA': {
        'Gauteng': { cidades: ['Joanesburgo', 'Pretória', 'Sandton'], cp: '2000' },
        'Western Cape': { cidades: ['Cidade do Cabo', 'Stellenbosch'], cp: '8001' },
        'KwaZulu-Natal': { cidades: ['Durban', 'Pietermaritzburg'], cp: '4001' }
    },
    'PT': {
        'Lisboa': { cidades: ['Lisboa', 'Sintra', 'Cascais'], cp: '1000-001' },
        'Porto': { cidades: ['Porto', 'Vila Nova de Gaia'], cp: '4000-001' }
    },
    'AO': { 'Luanda': { cidades: ['Luanda', 'Viana', 'Belas'], cp: '1000' } },
    'BR': { 'São Paulo': { cidades: ['São Paulo', 'Campinas'], cp: '01000-000' } }
};

async function inicializarSeletorLocalizacao({ idPais, idProvincia, idCidade, idCaixaPostal, provinciaPadrao = 'Nampula' }) {
    const elPais = document.getElementById(idPais);
    const elProv = document.getElementById(idProvincia);
    const elCid = document.getElementById(idCidade);
    const elCp = idCaixaPostal ? document.getElementById(idCaixaPostal) : null;
    if (!elPais || !elProv || !elCid) return;

    if (elPais.options.length <= 1) elPais.innerHTML = OPCOES_PAISES_HTML;
    const apiBase = (typeof API_URL !== 'undefined') ? API_URL : 'http://localhost:3000/api';
    let provinciasMZ = [];

    try {
        const res = await fetch(`${apiBase}/provincias`);
        provinciasMZ = await res.json();
    } catch (e) {}

    async function atualizarProvincias() {
        const pais = elPais.value;
        elProv.innerHTML = '';
        elCid.innerHTML = '';

        if (pais === 'MZ') {
            provinciasMZ.forEach(p => {
                const selected = (p.nome === provinciaPadrao || p.codigo === 'NPL') ? 'selected' : '';
                elProv.innerHTML += `<option value="${p.provincia_id}" data-nome="${p.nome}" ${selected}>${p.nome}</option>`;
            });
            await atualizarCidades();
        } else if (DIVISOES_INTERNACIONAIS[pais]) {
            Object.keys(DIVISOES_INTERNACIONAIS[pais]).forEach(provNome => {
                elProv.innerHTML += `<option value="9" data-nome="${provNome}">${provNome}</option>`;
            });
            await atualizarCidades();
        } else {
            elProv.innerHTML = '<option value="9" data-nome="Geral">Província / Estado Geral</option>';
            elCid.innerHTML = '<option value="Capital">Capital / Centro</option>';
            if (elCp) elCp.value = '0000';
        }
    }

    async function atualizarCidades() {
        const pais = elPais.value;
        const optProv = elProv.options[elProv.selectedIndex];
        const provId = elProv.value;
        const provNome = optProv ? (optProv.getAttribute('data-nome') || optProv.textContent) : '';
        elCid.innerHTML = '';

        if (pais === 'MZ' && provId) {
            try {
                const res = await fetch(`${apiBase}/cidades/${provId}`);
                const cidades = await res.json();
                if (Array.isArray(cidades) && cidades.length > 0) {
                    cidades.forEach(c => { elCid.innerHTML += `<option value="${c.nome}">${c.nome}</option>`; });
                } else {
                    elCid.innerHTML = `<option value="${provNome}">${provNome}</option>`;
                }
            } catch (e) {
                elCid.innerHTML = `<option value="${provNome}">${provNome}</option>`;
            }
            if (elCp) elCp.value = CODIGOS_POSTAIS_MZ[elCid.value] || CODIGOS_POSTAIS_MZ[provNome] || '3100';
        } else if (DIVISOES_INTERNACIONAIS[pais] && DIVISOES_INTERNACIONAIS[pais][provNome]) {
            const info = DIVISOES_INTERNACIONAIS[pais][provNome];
            info.cidades.forEach(c => { elCid.innerHTML += `<option value="${c}">${c}</option>`; });
            if (elCp) elCp.value = info.cp;
        }
    }

    elPais.addEventListener('change', atualizarProvincias);
    elProv.addEventListener('change', atualizarCidades);
    elCid.addEventListener('change', () => {
        if (elPais.value === 'MZ' && elCp) {
            const optProv = elProv.options[elProv.selectedIndex];
            const provNome = optProv ? optProv.getAttribute('data-nome') : '';
            elCp.value = CODIGOS_POSTAIS_MZ[elCid.value] || CODIGOS_POSTAIS_MZ[provNome] || elCp.value;
        }
    });

    await atualizarProvincias();
}
