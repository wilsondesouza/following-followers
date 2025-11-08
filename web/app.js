const form = document.getElementById('githubForm');
const errorDiv = document.getElementById('error');
const resultsDiv = document.getElementById('results');
const tab1 = document.getElementById('tab1');
const tab2 = document.getElementById('tab2');
const tabContent1 = document.getElementById('tabContent1');
const tabContent2 = document.getElementById('tabContent2');

function extractUsername(url) {
    try {
        const u = new URL(url);
        if (u.hostname !== 'github.com') return null;
        const parts = u.pathname.split('/').filter(Boolean);
        return parts[0] || null;
    } catch {
        return null;
    }
}

async function fetchAll(url, token) {
    let results = [];
    let page = 1;
    while (true) {
        const headers = token ? { 'Authorization': `token ${token}` } : {};
        const res = await fetch(url + `?per_page=100&page=${page}`, { headers });
        if (res.status === 401) throw new Error('Token inválido. Verifique e tente novamente.');
        if (res.status === 403) throw new Error('Limite de requisições atingido. Use um token pessoal para continuar.');
        if (!res.ok) throw new Error('Erro ao buscar dados da API do GitHub.');
        const data = await res.json();
        if (!Array.isArray(data) || data.length === 0) break;
        results = results.concat(data);
        if (data.length < 100) break;
        page++;
    }
    return results;
}

function showLoading() {
    tabContent1.innerHTML = tabContent2.innerHTML =
        '<div class="loading"><span class="loading-spinner"></span>Buscando dados...</div>';
}

function fadeTabContent(tabContent) {
    tabContent.style.animation = 'none';
    // Força reflow para reiniciar animação
    void tabContent.offsetWidth;
    tabContent.style.animation = '';
}

form.onsubmit = async (e) => {
    e.preventDefault();
    errorDiv.textContent = '';
    resultsDiv.style.display = 'none';
    tabContent1.innerHTML = '';
    tabContent2.innerHTML = '';
    const url = document.getElementById('profileUrl').value.trim();
    const token = document.getElementById('token').value.trim();
    const username = extractUsername(url);
    if (!username) {
        errorDiv.textContent = 'URL inválida. Use o formato https://github.com/usuario';
        return;
    }
    try {
        form.querySelector('button').disabled = true;
        showLoading();
        resultsDiv.style.display = 'block';
        // Busca followers e following
        const [followers, following] = await Promise.all([
            fetchAll(`https://api.github.com/users/${username}/followers`, token),
            fetchAll(`https://api.github.com/users/${username}/following`, token)
        ]);
        const followersSet = new Set(followers.map(u => u.login));
        const followingSet = new Set(following.map(u => u.login));
        // Seguidores que você não segue
        const notFollowedBack = followers.filter(u => !followingSet.has(u.login));
        // Seguindo que não te seguem
        const notFollowingBack = following.filter(u => !followersSet.has(u.login));
        tabContent1.innerHTML = notFollowedBack.length ?
            `<ul>${notFollowedBack.map(u => `<li><a href=\"https://github.com/${u.login}\" target=\"_blank\">${u.login}</a></li>`).join('')}</ul>` :
            '<p>Nenhum usuário encontrado.</p>';
        tabContent2.innerHTML = notFollowingBack.length ?
            `<ul>${notFollowingBack.map(u => `<li><a href=\"https://github.com/${u.login}\" target=\"_blank\">${u.login}</a></li>`).join('')}</ul>` :
            '<p>Nenhum usuário encontrado.</p>';
        fadeTabContent(tabContent1);
        fadeTabContent(tabContent2);
    } catch (err) {
        errorDiv.textContent = err.message || 'Erro desconhecido.';
        tabContent1.innerHTML = tabContent2.innerHTML = '';
    } finally {
        form.querySelector('button').disabled = false;
    }
};

tab1.onclick = () => {
    tab1.classList.add('active');
    tab2.classList.remove('active');
    tabContent1.style.display = '';
    tabContent2.style.display = 'none';
    fadeTabContent(tabContent1);
};
tab2.onclick = () => {
    tab2.classList.add('active');
    tab1.classList.remove('active');
    tabContent2.style.display = '';
    tabContent1.style.display = 'none';
    fadeTabContent(tabContent2);
};
