# Hora da Chamada UFAM — Aplicativo Mobile

Aplicativo mobile desenvolvido em Flutter para gerenciamento de chamadas e registro de presença de alunos.

## Tecnologias

- Flutter e Dart
- HTTP para comunicação com a API
- Flutter Secure Storage para armazenamento local da sessão
- Spring Boot como backend
- JWT para autenticação

## Estrutura principal

```text
lib/
├── core/
│   └── network/
│       └── api_config.dart
├── models/
│   ├── sessao_chamada_model.dart
│   └── usuario_model.dart
├── screens/
│   ├── dashboard_screen.dart
│   └── login_screen.dart
├── services/
│   ├── presenca_service.dart
│   ├── sessao_chamada_service.dart
│   ├── session_service.dart
│   └── usuario_service.dart
└── main.dart
```

## Configuração do ambiente

Pré-requisitos:

- Flutter SDK instalado;
- Dart SDK compatível com a versão do Flutter;
- Backend Hora da Chamada em execução.

Instale as dependências:

```bash
flutter pub get
```

## Configuração da API

A URL do backend é configurada em `lib/core/network/api_config.dart`.

Valores padrão para desenvolvimento:

| Ambiente | URL |
|---|---|
| Flutter Web | `http://localhost:8080` |
| Emulador Android | `http://10.0.2.2:8080` |

Para utilizar um dispositivo físico, informe o IP da máquina que executa o backend:

```bash
flutter run --dart-define=API_BASE_URL=http://IP_DO_COMPUTADOR:8080
```

Substitua `IP_DO_COMPUTADOR` pelo endereço IP correto da máquina.

## Autenticação

O login é realizado pelo endpoint:

```http
POST /auth/login
```

O aplicativo recebe um token JWT e os dados do usuário. O token é utilizado nas requisições autenticadas através do cabeçalho:

```http
Authorization: Bearer TOKEN_JWT
```

A sessão do usuário é armazenada localmente com Flutter Secure Storage.

## Integração com a API

| Método | Endpoint | Finalidade |
|---|---|---|
| POST | `/auth/login` | Autenticar usuário |
| GET | `/sessoes/ativas` | Listar sessões ativas | 
| POST | `/presencas` | Registrar presença |

A listagem de sessões recebe uma resposta paginada do backend.

O identificador de usuário e de sessão utiliza UUID, representado como `String` no aplicativo.

## Executar o aplicativo

```bash
flutter run
```

Para verificar problemas estáticos:

```bash
flutter analyze
```

## Gerar versão de produção

Para Android:

```bash
flutter build apk --release
```

Para Web:

```bash
flutter build web --release
```

## Backend

O backend é mantido em um repositório separado e utiliza Spring Boot, Spring Security com JWT e PostgreSQL.

Consulte a documentação do repositório backend para instruções de instalação, variáveis de ambiente e endpoints.
    