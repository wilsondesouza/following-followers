# GitHub Followverso  - Versão Desktop (Python)

Aplicação desktop desenvolvida em Python para comparar as listas de following e followers de um perfil do GitHub.

<img src="https://i.ibb.co/kg6XMmhC/followverso-desktop.png" />

---

## Requisitos

- Python 3.8 ou superior
- Bibliotecas necessárias (instalar via pip)

---

## Instalação

1. Instale as dependências:

```bash
pip install customtkinter requests
```

ou use o arquivo requirements.txt:

```bash
pip install -r requirements.txt
```

---

## Como usar

1. Execute a aplicação:

```bash
python app.py
```

2. Cole o link do perfil do GitHub que deseja analisar.

3. (Opcional) Insira um Personal Access Token do GitHub para evitar limites de requisições.
   - Gere seu token em: https://github.com/settings/tokens
   - Não é necessário selecionar escopos/permissões.

4. Clique em "Comparar" e aguarde os resultados.

5. Navegue entre as duas abas:
   - **Seguidores que você não segue**: Lista de pessoas que seguem o perfil, mas não são seguidas de volta.
   - **Seguindo que não te seguem**: Lista de pessoas que o perfil segue, mas que não seguem de volta.

---

## Gerar executável (opcional)

Para criar um executável stand-alone, use PyInstaller:

```bash
pip install pyinstaller
pyinstaller --noconfirm --onefile --name "GitHub Followverso" --windowed --add-data "caminho/para/customtkinter" --icon="caminho/para/image.ico" "app.py"
```

O executável estará na pasta `dist/`.

---

## Características

- Interface moderna e escura (estilo GitHub)
- Suporte a autenticação via token
- Busca paginada automática (suporta milhares de seguidores/seguindo)
- Interface responsiva e animada
- Tratamento de erros completo
- Multi-threading para não travar a interface durante buscas

---

## Limitações da API do GitHub

- Sem token: 60 requisições por hora
- Com token: 5000 requisições por hora