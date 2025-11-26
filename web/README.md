# GitHub Followverso - Versão Web

Aplicação web desenvolvida em HTML, CSS e JavaScript para comparar as listas de following e followers de um perfil do GitHub.

<img src="https://i.ibb.co/p6G9WhG8/followverso-website.png" />

---

## Requisitos

- Navegador moderno (Chrome, Firefox, Edge, Safari)
- Conexão com a internet

---

## Instalação e uso

1. Entre na pasta `web` do projeto.
2. Abra o arquivo `index.html` em seu navegador.

Não é necessário instalar dependências ou servidores locais. Basta abrir o arquivo ou executar um `Live Server`(marketplace VS)!

---

## Como usar

1. Cole o link do perfil do GitHub que deseja analisar.
2. (Opcional) Insira um Personal Access Token do GitHub para evitar limites de requisições.
   - Gere seu token em: https://github.com/settings/tokens
   - Não é necessário selecionar escopos/permissões.
3. Clique em "Comparar" e aguarde os resultados.
4. Navegue entre as duas abas:
   - **Seguidores que você não segue**: Lista de pessoas que seguem o perfil, mas não são seguidas de volta.
   - **Seguindo que não te seguem**: Lista de pessoas que o perfil segue, mas que não seguem de volta.

---

## Características

- Interface moderna, responsiva e escura (estilo GitHub)
- Suporte a autenticação via token
- Busca paginada automática (suporta milhares de seguidores/seguindo)
- Animações e navegação por abas
- Tratamento de erros completo
- Não requer instalação

---

## Limitações da API do GitHub

- Sem token: 60 requisições por hora
- Com token: 5000 requisições por hora