# Hora da Chamada UFAM: aplicativo

App em Flutter para registro de presença em sala com PIN. Versão alpha. A API fica em [chamada-backend](https://github.com/hora-da-chamada/chamada-backend).

## Funcionalidades
- **Professor:** abre e encerra chamadas, vê e copia o PIN e consulta os presentes
- **Aluno:** vê as chamadas abertas e registra presença com o PIN
- Login com JWT e sessão em armazenamento seguro

O cadastro de aluno ainda não tem tela no app; ele é feito pela API (`POST /usuarios`).

## Tecnologias
Flutter, Dart, `http`, `flutter_secure_storage` e GitHub Actions.

## Como executar
Requer o Flutter SDK e o backend em execução.

```bash
flutter pub get
flutter run
```

Por padrão, a API é `http://localhost:8080` (web) ou `http://10.0.2.2:8080` (emulador Android). Em um celular físico:

```bash
flutter run --dart-define=API_BASE_URL=http://IP_DO_COMPUTADOR:8080
```

## Rotas usadas
| Método | Rota | Finalidade |
|---|---|---|
| POST | `/auth/login` | entrar |
| GET | `/sessoes/ativas` | listar chamadas abertas |
| GET | `/sessoes/minhas` | listar chamadas do professor |
| POST | `/sessoes` | abrir chamada |
| PUT | `/sessoes/{id}/encerrar` | encerrar chamada |
| GET | `/sessoes/{id}/presencas` | listar presentes |
| POST | `/presencas` | registrar presença |

## Estrutura
```text
lib/
├── core/network/   # URL da API e erros
├── models/         # usuário, sessão e presença
├── screens/        # login, painel e chamada do professor
├── services/       # comunicação com a API e sessão
└── main.dart
```

## Qualidade e build
```bash
flutter analyze
flutter test
flutter build apk --release
```
