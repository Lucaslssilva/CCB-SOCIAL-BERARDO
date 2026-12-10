# CCB Social Berardo

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=flat-square&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-APK-3DDC84?style=flat-square&logo=android&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-PostgreSQL-3ECF8E?style=flat-square&logo=supabase&logoColor=white)

Aplicativo móvel desenvolvido em **Flutter** para a gestão socioassistencial da unidade **CCB Social Berardo**, baseado no protótipo do Figma e integrado à **Ficha de Cadastro Socioeconômico (SCFV / CadÚnico Social)**, controle de **Cursos Profissionalizantes** e distribuição de **Cestas Básicas**.

---

## Principais Funcionalidades

- **Tema Claro e Escuro (Dark Mode)** com alternância em tempo real no cabeçalho.
- **Central de Notificações** interativa com atalhos diretos para cada módulo.
- **Layout 100% Responsivo** adaptado para diferentes resoluções Android (proteção de escala de fonte do sistema, cards com altura flexível e textos limitados nos blocos).
- **Transições Suaves** entre abas e telas internas.
- **Foto de Perfil via Câmera ou Galeria** (`image_picker`) para os beneficiários.
- **Máscaras Automáticas nos Formulários** para CPF, Telefone/WhatsApp, CEP, Data e NIS.
- **Exclusão com Diálogo de Confirmação** em Jovens, Cursos e Cestas Básicas.
- **Arquitetura Híbrida de Dados**: pronto para sincronização na nuvem com **Supabase (PostgreSQL)** e com fallback local (`SharedPreferences`) pré-populado para uso imediato e offline.

---

## Telas e Módulos Implementados

| Módulo | Descrição | Arquivo |
| :--- | :--- | :--- |
| **Splash Animada** | Abertura animada com a identidade visual da CCB Social Berardo. | [`lib/screens/splash_screen.dart`](./lib/screens/splash_screen.dart) |
| **Login & Cadastro Profissional** | Autenticação da equipe social e criação de conta institucional. | [`lib/screens/login_screen.dart`](./lib/screens/login_screen.dart) / [`lib/screens/register_user_screen.dart`](./lib/screens/register_user_screen.dart) |
| **Início (Dashboard)** | Cards de indicadores (**Jovens Atendidos**, **Cestas Entregues**, **Cursos Ativos**, **Famílias**), acesso aos relatórios, filtro por curso e cadastros recentes. | [`lib/screens/inicio_tab.dart`](./lib/screens/inicio_tab.dart) |
| **Jovens** | Busca por nome, curso, NIS ou bairro + filtros interativos (`Todos`, `Nome`, `Curso`, `Bairro`, `Renda`). | [`lib/screens/jovens_tab.dart`](./lib/screens/jovens_tab.dart) |
| **Detalhes do Jovem & Prontuário** | Dados completos do beneficiário, ficha SCFV, anexos, histórico de evolução/visitas domiciliares, status da cesta, edição e exclusão com confirmação. | [`lib/screens/jovem_detalhes_view.dart`](./lib/screens/jovem_detalhes_view.dart) |
| **Cadastro Socioeconômico (SCFV)** | Ficha completa do jovem com foto de perfil (câmera/galeria), documentos (CPF/RG/NIS), escolaridade, saúde, composição familiar, moradia, contagem de cestas, anexos e termo de imagem. | [`lib/screens/cadastro_tab.dart`](./lib/screens/cadastro_tab.dart) |
| **Famílias (CadÚnico Social)** | Agrupamento por núcleo familiar (Responsável + NIS), filtros de moradia/benefício, detalhes do núcleo e **formulário exclusivo de Prontuário Familiar**. | [`lib/screens/familias_view.dart`](./lib/screens/familias_view.dart) |
| **Cursos Profissionalizantes** | Busca por nome/professor (sem diferenciar acentos), detalhes da turma, lista de alunos matriculados, **Chamada & Frequência (Diário de Classe)**, criação, edição (pelo ícone de lápis) e exclusão. | [`lib/screens/cursos_tab.dart`](./lib/screens/cursos_tab.dart) |
| **Cestas Básicas** | Fila de entregas, contagem acumulada, **badge de status clicável** (`Entregue`, `Em andamento`, `Aguardando`), recibo/comprovante de entrega, inclusão de família e remoção da fila. | [`lib/screens/cestas_tab.dart`](./lib/screens/cestas_tab.dart) |
| **Relatórios & Indicadores SCFV** | Balanço consolidado de matrículas, ocupação das turmas, perfil de moradia, ciclo de cestas e exportação de boletim mensal. | [`lib/screens/relatorios_scfv_view.dart`](./lib/screens/relatorios_scfv_view.dart) |

---

## Estrutura do Projeto

```text
├── android/                        # Configurações Android (Manifest, permissões, ícones CCB)
├── assets/
│   └── images/                     # Logo oficial e avatares iniciais
├── lib/
│   ├── main.dart                   # Ponto de entrada, tema e clamp de responsividade
│   ├── models/
│   │   └── app_models.dart         # Modelos: Curso, Jovem, MembroFamiliar, CestaBasica
│   ├── screens/                    # Todas as telas e abas do aplicativo
│   ├── services/
│   │   ├── app_state.dart          # Gerenciamento de estado e persistência híbrida
│   │   └── supabase_config.dart    # Configuração de conexão com Supabase
│   ├── theme/
│   │   └── app_theme.dart          # Tokens de cores (Light/Dark) e tipografia
│   ├── utils/
│   │   └── input_formatters.dart   # Máscaras de CPF, Telefone, CEP, Data e NIS
│   └── widgets/
│       └── ccb_common_widgets.dart # Cabeçalho, barra inferior, botões, badges e modais
├── supabase/
│   └── schema.sql                  # Script PostgreSQL (tabelas, triggers, RLS e seed)
└── pubspec.yaml                    # Dependências Flutter
```

---

## Banco de Dados (Supabase / PostgreSQL)

O projeto foi estruturado em modelo **híbrido**:

1. **Nuvem — Supabase (PostgreSQL):**
   - Schema completo em [`supabase/schema.sql`](./supabase/schema.sql) contendo as tabelas `perfis`, `cursos`, `jovens` e `cestas_basicas`, além de políticas de segurança (RLS) e trigger de criação automática de perfil.
2. **Offline / Fallback — `SharedPreferences`:**
   - Caso as credenciais do Supabase não estejam configuradas, o aplicativo opera normalmente em modo local com dados iniciais pré-carregados, persistindo todas as criações, edições e exclusões no aparelho.

### Como conectar ao Supabase (opcional)
1. Crie um projeto no [Supabase](https://supabase.com/).
2. No **SQL Editor**, execute o conteúdo do arquivo [`supabase/schema.sql`](./supabase/schema.sql).
3. Informe sua `SUPABASE_URL` e `SUPABASE_ANON_KEY` via `--dart-define` ao rodar/compilar ou diretamente em [`lib/services/supabase_config.dart`](./lib/services/supabase_config.dart).

---

## Como Executar Localmente

### Pré-requisitos
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.2+)
- Android Studio / Android SDK (para emulador ou geração do APK) ou Google Chrome (para preview web)

### Instalação e Execução

```bash
# 1. Clone o repositório
git clone https://github.com/Lucaslssilva/CCB-SOCIAL-BERARDO.git
cd CCB-SOCIAL-BERARDO

# 2. Instale as dependências
flutter pub get

# 3. Execute no dispositivo Android conectado
flutter run

# Ou rode o preview mobile no navegador (Chrome)
flutter run -d chrome --web-port 8090
```

### Gerar APK de Release (Android)

```bash
flutter build apk --release
```

O APK compilado será gerado em:
`build/app/outputs/flutter-apk/app-release.apk`

---

## Tecnologias Utilizadas

- **Flutter & Dart**
- **Supabase Flutter** (`supabase_flutter`) — Backend e banco PostgreSQL
- **Shared Preferences** (`shared_preferences`) — Persistência local
- **Image Picker** (`image_picker`) — Captura via câmera e galeria
- **Google Fonts** (`google_fonts`) — Tipografia (*Outfit* e *Plus Jakarta Sans*)
- **Intl** (`intl`) — Formatação de datas e valores
