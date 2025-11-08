# GitHub Followverso - Flutter Mobile App

Aplicação mobile desenvolvida em Flutter para comparar as listas de following e followers de um perfil do GitHub.

<img src="" />

## Requisitos

- Flutter SDK 3.0.0 ou superior
- Android Studio / Xcode (para emuladores)
- Dart SDK incluído no Flutter

## Instalação

1. Certifique-se de ter o Flutter instalado:
```bash
flutter --version
```

2. Entre na pasta do projeto:
```bash
cd flutter
```

3. Instale as dependências:
```bash
flutter pub get
```

## Como executar

### Android
```bash
flutter run
```

### iOS (apenas em macOS)
```bash
flutter run
```

### Web (preview)
```bash
flutter run -d chrome
```

## Estrutura do projeto

```
lib/
├── main.dart                 # Ponto de entrada e configuração do tema
├── models/
│   └── github_user.dart     # Modelo de dados do usuário
├── services/
│   └── github_service.dart  # Lógica de comunicação com API do GitHub
├── pages/
│   └── home_page.dart       # Página principal
└── widgets/
    └── user_list_item.dart  # Widget customizado para exibir usuários
```

## Funcionalidades

- 📱 Interface mobile moderna e responsiva
- 🌙 Tema escuro (estilo GitHub)
- 🔐 Suporte a autenticação via Personal Access Token
- 📊 Duas abas com resultados:
  - Seguidores que você não segue de volta
  - Pessoas que você segue mas não te seguem
- 🖼️ Avatar dos usuários exibidos
- 🔗 Link direto para perfis do GitHub
- ⚡ Requisições paginadas e otimizadas
- 🛡️ Tratamento completo de erros

## Gerar APK (Android)

```bash
flutter build apk --release
```

O APK estará em: `build/app/outputs/flutter-apk/app-release.apk`

## Gerar IPA (iOS)

```bash
flutter build ios --release
```

## Limitações da API do GitHub

- Sem token: 60 requisições por hora
- Com token: 5000 requisições por hora

Recomenda-se gerar um token em https://github.com/settings/tokens

## Permissões necessárias

### Android
- Internet (já configurado)

### iOS
- Internet (já configurado)

## Licença

Livre para uso pessoal e educacional.
