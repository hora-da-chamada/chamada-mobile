# Hora da Chamada UFAM: aplicativo

App em Flutter para registro de presença em sala com PIN. Versão alfa. A API fica em
[chamada-backend](https://github.com/hora-da-chamada/chamada-backend).

## Funcionalidades

**Professor**
- Abre e encerra chamadas, vê e copia o PIN e acompanha os presentes (atualização a cada 10 segundos)
- Consulta o histórico de chamadas encerradas e a lista de presentes de cada uma
- Exporta os presentes em CSV (separador `;`, abre no Excel) e compartilha pelo celular
- Cria contas de outros professores

**Aluno**
- Cria a própria conta, vê as chamadas abertas e registra presença com o PIN

**Geral:** login com JWT, sessão guardada em armazenamento seguro e validada ao abrir o app.

## Tecnologias

Flutter, Dart, `http`, `flutter_secure_storage`, `share_plus` e GitHub Actions.

## Como executar

Requer o Flutter SDK. Por padrão, o app usa a API de produção (Render), definida em
`lib/core/network/api_config.dart`. Para usar outra, passe `API_BASE_URL`
(com `https://` ou `http://`, sem barra no final):

```bash
flutter pub get
flutter run                                                          # API de produção
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080          # emulador Android + API local
flutter run --dart-define=API_BASE_URL=http://IP_DO_COMPUTADOR:8080  # celular + API local
flutter run -d web-server --web-port=3000                            # navegador, em http://localhost:3000
```

No navegador, a API precisa aceitar a origem do app (variável `CORS_ORIGINS` do backend;
por padrão, qualquer porta de `localhost`). HTTP puro só é aceito em builds de debug;
o APK de release usa apenas HTTPS.

## Rotas usadas

| Método | Rota | Finalidade |
|---|---|---|
| POST | `/auth/login` | entrar |
| GET | `/auth/me` | validar a sessão salva ao abrir o app |
| POST | `/usuarios` | cadastrar aluno |
| POST | `/usuarios/professores` | cadastrar professor (exige token de professor) |
| GET | `/sessoes/ativas` | listar chamadas abertas (aluno) |
| GET | `/sessoes/minhas` | listar chamadas abertas do professor, com PIN |
| GET | `/sessoes/historico` | listar chamadas encerradas do professor |
| POST | `/sessoes` | abrir chamada |
| PUT | `/sessoes/{id}/encerrar` | encerrar chamada |
| GET | `/sessoes/{id}/presencas` | listar presentes |
| POST | `/presencas` | registrar presença |

## Estrutura

```text
lib/
├── core/
│   ├── export/     # geração e compartilhamento do CSV
│   └── network/    # URL da API, erros e timeout
├── models/         # usuário, sessão e presença
├── screens/        # início, login, cadastro, painel, chamada e histórico
├── services/       # comunicação com a API e sessão
└── main.dart
```

## Qualidade e build

```bash
flutter analyze
flutter test
flutter build apk --release --dart-define=API_BASE_URL=https://SUA-API.onrender.com
```

## APK pelo GitHub Actions

O workflow `Flutter CI` roda análise e testes em todo push e pull request. Em push na `main`
(ou manualmente, em *Actions → Flutter CI → Run workflow*), ele também gera o APK.

1. Em *Settings → Secrets and variables → Actions → Variables*, crie a variável
   `API_BASE_URL` com a URL pública da API (`https://...`, sem barra no final).
2. Ao fim da execução, baixe o artefato `app-release` (um zip com o `.apk`).

O APK é assinado com a chave de debug, o que serve para testes mas não para a Play Store.

## Limitações conhecidas (alfa)

- O primeiro acesso depois de um tempo parado pode levar mais de 1 minuto (plano gratuito da API).
- Não há recuperação nem troca de senha.
- Qualquer professor pode criar outros professores.
- O PIN tem 4 dígitos e fica fixo durante a chamada.
- O app guarda nome, e-mail, matrícula e token no dispositivo.
- A exportação em CSV é pensada para o celular; no navegador de computador o compartilhamento é limitado.
- Nome e ícone do app ainda são os padrões do Flutter.