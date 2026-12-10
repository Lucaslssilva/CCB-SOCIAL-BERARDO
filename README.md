# CCB Social Berardo — App Flutter + Supabase (PostgreSQL)

Aplicativo móvel completo em **Flutter** desenvolvido fielmente a partir do protótipo do Figma (**CCB-ONG / CCB Social Berardo**) e integrado à **Ficha de Cadastro Socioeconômico - SCFV** e ao **Supabase (PostgreSQL)**.

---

## 📦 Onde está o seu `.apk` pronto para instalar?

O arquivo APK já foi compilado e salvo diretamente na raiz da sua pasta:
- **[`ccb-social-berardo.apk`](./ccb-social-berardo.apk)** (e também em `build/app/outputs/flutter-apk/app-release.apk`).
- Basta enviar esse arquivo `ccb-social-berardo.apk` para qualquer celular Android (via WhatsApp, Google Drive ou cabo USB) e tocar nele para instalar!

---

## 📱 Todas as Telas Implementadas (Figma + Ficha SCFV + Telas Adicionais)

1. **Splash Animada (`Splash - Início` → `Splash - Final`)**: Transição animada do logotipo oficial sobre o fundo `#2B4C7E` ([splash_screen.dart](./lib/screens/splash_screen.dart)).
2. **Login (`Login`)**: Autenticação via Supabase Auth (com modo híbrido local imediato para apresentação) ([login_screen.dart](./lib/screens/login_screen.dart)).
3. **Cadastro de Usuário (`Cadastro de usuário`)**: Criação de conta para Assistente Social ([register_user_screen.dart](./lib/screens/register_user_screen.dart)).
4. **Início (`Inicio`)**:
   - Cards de indicadores em tempo real (**Jovens Atendidos**, **Cestas Entregues** com soma automática da contagem de cestas, **Cursos Ativos** e **Famílias**).
   - Filtro por curso e lista de **Cadastros Recentes** ([inicio_tab.dart](./lib/screens/inicio_tab.dart)).
5. **Jovens (`Jovens`)**:
   - Busca por Nome, Curso, Etnia ou Bairro + filtros rápidos (`Todos`, `Nome`, `Etnia`, `Curso`, `Bairro`, `Renda`).
   - Cards com **Foto de Perfil**, Responsável, Renda, Tag do Curso, Tag de Etnia e **Tag do NIS** ([jovens_tab.dart](./lib/screens/jovens_tab.dart)).
6. **Detalhes do Jovem (`Jovem — Detalhes de Ana Clara`) + Ficha SCFV Completa**:
   - Card de resumo com **Foto de Perfil**, Idade, Bairro, Etnia e **NIS**.
   - Card **Família & renda** (Responsável, Grau de parentesco, Renda familiar e Pessoas na casa).
   - Card **Curso vinculado** com botão `Ver curso` (que abre a tela **Curso — Sobre**).
   - Card **Cesta básica** com status (`Entregue` / `Aguardando`) e **Contagem de Cestas Entregues**.
   - Card **Ficha SCFV, NIS & Anexos** com lista de documentos anexados e botão **`Ver ficha completa`** (abre a Ficha Socioeconômica SCFV oficial inteira) + botão **`Editar cadastro`** ([jovem_detalhes_view.dart](./lib/screens/jovem_detalhes_view.dart)).
7. **Ficha de Cadastro Socioeconômico - SCFV / CadÚnico Social (`Cadastro` + Edição)**:
   - **Foto de Perfil** com seletor interativo ao tocar na câmera.
   - **1. Dados do Jovem (Beneficiário SCFV)**: Nome Completo, Data de Nascimento, Etnia/Cor, Gênero, Telefone/WhatsApp, CPF do Beneficiário, Tamanho da Camisa, Endereço Completo, CEP, Escola, Série, Turno e Horário Escolar.
   - **2. Família, NIS & Composição Familiar**: Filiação, Nome do Responsável, Grau de Parentesco, **Nº do NIS (CadÚnico)**, RG e CPF do Responsável, Fone Secundário, Nº de Pessoas na Casa, Renda Familiar, Quantidade de **Adultos, Crianças, Adolescentes e Idosos**, Situação da Moradia (*Casa Própria, Alugada ou Cedida*), Bairro/Comunidade, Programa Social + Valor e **Tabela de Membros da Composição Familiar** (`+ Adicionar familiar`).
   - **3. Saúde & Histórico Social (SCFV)**: Perguntas `Sim/Não` com campo `Qual?/Onde?` para Curso/Projeto social anterior, Problema de saúde, Deficiência/transtorno, Medicação controlada, Acompanhamento médico e Observações.
   - **4. Cursos, Cestas Básicas (Contagem) & Anexos**: Curso Solicitado, checkbox `Incluir Família na Fila da Cesta Básica`, **Contador de Cestas Recebidas (`- / +`)**, **Anexos de Documentos** (`+ Adicionar anexo`) e **Termo de Autorização de Uso de Imagem (Recife, 2026)** ([cadastro_tab.dart](./lib/screens/cadastro_tab.dart)).
8. **Cursos Profissionalizantes CCB (`Cursos` + `Curso — Sobre` + `Adicionar curso` + `Editar curso`)**:
   - **Lista de Cursos (`Cursos`)**: Lista todas as turmas e permite abrir cada curso ou clicar em `Adicionar/editar curso`.
   - **Detalhes do Curso (`Curso — Sobre`)**: Card de resumo com badge `Inscrições abertas`, `Sobre o curso`, `Programação` (*Dias das aulas, Horário, Carga horária, Início, Local*), `Alunos e vagas` (*Matriculados, Total de vagas, Disponíveis*) e botão `Editar curso`.
   - **Adicionar Curso (`Adicionar curso`)** e **Editar Curso (`Editar curso`)**: Telas completas idênticas ao Figma ([cursos_tab.dart](./lib/screens/cursos_tab.dart)).
9. **Filas de Cestas Básicas (`Cestas basicas`) + Tela de Controle e Contagem de Cestas**:
   - Barra de resumo com a **Contagem acumulada de cestas entregues** e famílias aguardando na fila.
   - Ao tocar no status do card, alterna entre `Entregue` e `Aguardando` incrementando a contagem; ao tocar no card da família, abre a tela **Controle e Contagem de Cestas** com NIS Familiar, contador `+ / -` de cestas entregues, data da última entrega e próxima previsão ([cestas_tab.dart](./lib/screens/cestas_tab.dart)).

---

## 🗄️ Banco de Dados Supabase (PostgreSQL)

O script completo com todas as colunas do Figma + Ficha SCFV + NIS + Anexos + Contagem de Cestas está em [`supabase/schema.sql`](./supabase/schema.sql).
