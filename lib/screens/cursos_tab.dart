import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/ccb_common_widgets.dart';

/// Módulo completo de Cursos com as 4 telas do Figma + Lista de Alunos da Turma:
/// 1. Lista de Cursos ("Cursos" - node 3:8) — tanto o card quanto o ícone da turma abrem "Curso — Sobre"
/// 2. Detalhes do Curso ("Curso — Sobre" - node 144:82) — exibe todas as informações, alunos matriculados clicáveis, inscrição de jovem e botão Editar curso
/// 3. Adicionar Curso ("Adicionar curso" - node 144:16)
/// 4. Editar Curso ("Editar curso" - node 144:49)
class CursosTab extends StatelessWidget {
  const CursosTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    switch (state.cursoSubScreen) {
      case CursoSubScreen.sobre:
        final curso = state.cursoSelecionado ?? state.cursos.first;
        return CursoSobreView(curso: curso);
      case CursoSubScreen.adicionar:
        return const CursoFormView(isEdicao: false);
      case CursoSubScreen.editar:
        return CursoFormView(
          isEdicao: true,
          cursoInicial: state.cursoSelecionado ?? state.cursos.first,
        );
      case CursoSubScreen.chamada:
        final curso = state.cursoSelecionado ?? state.cursos.first;
        return CursoChamadaView(curso: curso);
      case CursoSubScreen.lista:
        return _CursosListView();
    }
  }
}

class _CursosListView extends StatefulWidget {
  @override
  State<_CursosListView> createState() => _CursosListViewState();
}

class _CursosListViewState extends State<_CursosListView> {
  final _buscaCtrl = TextEditingController();
  String _busca = '';

  @override
  void dispose() {
    _buscaCtrl.dispose();
    super.dispose();
  }

  String _normalizar(String s) {
    const com = 'áàâãäéèêëíìîïóòôõöúùûüçÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ';
    const sem = 'aaaaaeeeeiiiiooooouuuucAAAAAEEEEIIIIOOOOOUUUUC';
    final buf = StringBuffer();
    for (final ch in s.split('')) {
      final i = com.indexOf(ch);
      buf.write(i >= 0 ? sem[i] : ch);
    }
    return buf.toString().toLowerCase().trim();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final termo = _normalizar(_busca);
    final cursosFiltrados = termo.isEmpty
        ? state.cursos
        : state.cursos
            .where((c) =>
                _normalizar(c.nome).contains(termo) ||
                _normalizar(c.professor).contains(termo))
            .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(19, 20, 19, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.book_rounded,
                color: AppTheme.primaryTeal,
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Cursos Profissionalizantes CCB',
                  style: AppTheme.h2(
                    color: AppTheme.textPrimary,
                    fontSize: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Barra de busca de curso por nome
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderColor),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search_rounded,
                  size: 19,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _buscaCtrl,
                    onChanged: (v) => setState(() => _busca = v),
                    style: AppTheme.body(
                      color: AppTheme.textPrimary,
                      fontSize: 13,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Buscar curso por nome ou professor...',
                      hintStyle: AppTheme.caption(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
                if (_busca.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      _buscaCtrl.clear();
                      setState(() => _busca = '');
                    },
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: AppTheme.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            termo.isEmpty
                ? '${state.cursos.length} cursos disponíveis'
                : '${cursosFiltrados.length} resultado(s) para "$_busca"',
            style: AppTheme.caption(
              color: AppTheme.textSecondary,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 12),

          if (cursosFiltrados.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              margin: const EdgeInsets.only(bottom: 13),
              decoration: BoxDecoration(
                color: AppTheme.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.borderColor),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.search_off_rounded,
                    color: AppTheme.primaryTeal,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Nenhum curso encontrado.',
                    style: AppTheme.body(color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ),

          // Cards dos Cursos
          ...cursosFiltrados.map(
            (curso) => Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: _CursoCard(
                curso: curso,
                onTap: () => state.abrirDetalhesCurso(curso),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Botão "Adicionar curso"
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: CcbOrangeButton(
              label: 'Adicionar curso',
              icon: Icons.add_circle_outline_rounded,
              height: 44,
              onPressed: state.abrirAdicionarCurso,
            ),
          ),
        ],
      ),
    );
  }
}

class _CursoCard extends StatelessWidget {
  final CursoModel curso;
  final VoidCallback onTap;

  const _CursoCard({
    required this.curso,
    required this.onTap,
  });

  IconData _resolveCourseIcon(String key) {
    switch (key) {
      case 'magic':
        return Icons.auto_fix_high_rounded;
      case 'robot':
        return Icons.smart_toy_rounded;
      case 'language':
        return Icons.translate_rounded;
      case 'store':
        return Icons.storefront_rounded;
      case 'cut':
        return Icons.content_cut_rounded;
      default:
        return Icons.school_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 82),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          // Clicar no ícone, nome ou detalhes do curso abre a tela de Informações ("Curso — Sobre")
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryTealLight,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      _resolveCourseIcon(curso.icone),
                      color: AppTheme.primaryTeal,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          curso.nome,
                          style: AppTheme.h3(fontSize: 14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                curso.professor,
                                style: AppTheme.caption(
                                  color: AppTheme.textSecondary,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 4,
                              height: 4,
                              decoration: BoxDecoration(
                                color: AppTheme.textSecondary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${curso.alunosMatriculados} Alunos',
                              style: AppTheme.caption(
                                color: AppTheme.textSecondary,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Botão do Lápis: Único botão na lista que abre "Editar curso"
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => AppState.instance.abrirEditarCurso(curso),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppTheme.primaryTealLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.edit_outlined,
                color: AppTheme.primaryTealDark,
                size: 17,
              ),
            ),
          ),
          const SizedBox(width: 6),
          // Seta: Abre as informações do curso ("Curso — Sobre")
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppTheme.primaryBlueLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.chevron_right_rounded,
                color: AppTheme.primaryBlue,
                size: 19,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tela "Curso — Sobre" (Detalhes do curso - node 144:82) fiel ao Figma +
/// Lista clicável dos jovens matriculados na turma!
class CursoSobreView extends StatelessWidget {
  final CursoModel curso;

  const CursoSobreView({
    super.key,
    required this.curso,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final alunosDaTurma = state.alunosDoCurso(curso);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ‹ Cursos
          GestureDetector(
            onTap: state.voltarParaListaCursos,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.chevron_left_rounded,
                  size: 18,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: 2),
                Text(
                  'Cursos',
                  style: AppTheme.label(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Título da página
          Text(
            'Detalhes do curso',
            style: AppTheme.h1(
              color: AppTheme.textPrimary,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Informações e acompanhamento da turma.',
            style: AppTheme.body(
              color: AppTheme.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 20),

          // Card 1: Resumo do curso (node 144:227)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderColor),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.school_rounded,
                  color: AppTheme.textSecondary,
                  size: 26,
                ),
                const SizedBox(height: 12),
                Text(
                  curso.nome,
                  style: AppTheme.h2(fontSize: 20),
                ),
                const SizedBox(height: 8),
                Text(
                  curso.professor,
                  style: AppTheme.body(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryTealLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Inscrições abertas',
                        style: AppTheme.label(
                          color: const Color(0xFF11616B),
                          fontSize: 12,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => state.setTabIndex(2),
                        child: Text(
                          'Matricular jovem →',
                          style: AppTheme.label(
                            color: AppTheme.primaryBlue,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Card 2: Sobre o curso (node 144:234)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderColor),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sobre o curso',
                  style: AppTheme.h2(
                    color: AppTheme.primaryTeal,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  curso.sobre,
                  style: AppTheme.body(fontSize: 14),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Card 3: Programação (node 144:237)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderColor),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Programação',
                  style: AppTheme.h2(
                    color: AppTheme.primaryTeal,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 14),
                _ProgItem(label: 'Dias das aulas', value: curso.diasAulas),
                const SizedBox(height: 12),
                _ProgItem(label: 'Horário', value: curso.horario),
                const SizedBox(height: 12),
                _ProgItem(label: 'Carga horária', value: curso.cargaHoraria),
                const SizedBox(height: 12),
                _ProgItem(label: 'Início', value: curso.dataInicio),
                const SizedBox(height: 12),
                _ProgItem(label: 'Local', value: curso.localAulas),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Card 4: Alunos e vagas (node 144:254) + Lista clicável dos jovens da turma
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderColor),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Alunos e vagas',
                  style: AppTheme.h2(
                    color: AppTheme.primaryTeal,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${curso.alunosMatriculados}',
                            style: AppTheme.h1(
                              color: AppTheme.textPrimary,
                              fontSize: 22,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Matriculados',
                            style: AppTheme.body(
                              color: AppTheme.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${curso.totalVagas}',
                            style: AppTheme.h1(
                              color: AppTheme.textPrimary,
                              fontSize: 22,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Total de vagas',
                            style: AppTheme.body(
                              color: AppTheme.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${curso.vagasDisponiveis}',
                            style: AppTheme.h1(
                              color: AppTheme.textPrimary,
                              fontSize: 22,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Disponíveis',
                            style: AppTheme.body(
                              color: AppTheme.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '${curso.alunosMatriculados} de ${curso.totalVagas} vagas preenchidas',
                  style: AppTheme.body(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                  ),
                ),
                if (alunosDaTurma.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    height: 1,
                    width: double.infinity,
                    color: AppTheme.borderColor,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Jovens cadastrados nesta turma (toque para abrir ficha):',
                    style: AppTheme.label(fontSize: 11),
                  ),
                  const SizedBox(height: 8),
                  ...alunosDaTurma.map((j) {
                    return InkWell(
                      onTap: () => state.abrirDetalhesJovem(j),
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            CcbAvatarImage(
                              avatarSource: j.avatarAsset,
                              size: 32,
                              borderRadius: 8,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    j.nomeCompleto,
                                    style: AppTheme.label(fontSize: 12.5),
                                  ),
                                  Text(
                                    'NIS: ${j.nis} • ${j.bairro}',
                                    style: AppTheme.caption(fontSize: 10),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: AppTheme.primaryTeal,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Botão Chamada & Frequência da Turma
          Container(
            width: double.infinity,
            height: 46,
            decoration: BoxDecoration(
              color: AppTheme.primaryTealLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.primaryTeal),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => state.abrirChamadaCurso(curso),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.fact_check_rounded,
                            color: AppTheme.primaryTealDark,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Fazer Chamada & Frequência da Turma',
                            style: AppTheme.h3(
                              color: AppTheme.primaryTealDark,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: TextButton.icon(
              onPressed: () async {
                final ok = await showConfirmarExclusaoDialog(
                  context,
                  titulo: 'Excluir curso?',
                  mensagem:
                      'Tem certeza que deseja excluir "${curso.nome}"? A turma será removida da lista de cursos ativos.',
                );
                if (ok) {
                  await state.excluirCurso(curso);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: AppTheme.primaryTeal,
                        content: Text('Curso excluído com sucesso.'),
                      ),
                    );
                  }
                }
              },
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppTheme.navRed,
                size: 18,
              ),
              label: Text(
                'Excluir curso',
                style: AppTheme.label(
                  color: AppTheme.navRed,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgItem extends StatelessWidget {
  final String label;
  final String value;

  const _ProgItem({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.body(
            color: AppTheme.textSecondary,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTheme.label(fontSize: 14),
        ),
      ],
    );
  }
}

/// Telas "Adicionar curso" (node 144:16) e "Editar curso" (node 144:49) fiéis ao Figma.
class CursoFormView extends StatefulWidget {
  final bool isEdicao;
  final CursoModel? cursoInicial;

  const CursoFormView({
    super.key,
    required this.isEdicao,
    this.cursoInicial,
  });

  @override
  State<CursoFormView> createState() => _CursoFormViewState();
}

class _CursoFormViewState extends State<CursoFormView> {
  late final TextEditingController _nomeCtrl;
  late final TextEditingController _profCtrl;
  late final TextEditingController _sobreCtrl;
  late final TextEditingController _diasCtrl;
  late final TextEditingController _horarioCtrl;
  late final TextEditingController _cargaCtrl;
  late final TextEditingController _vagasCtrl;
  late final TextEditingController _inicioCtrl;
  late final TextEditingController _localCtrl;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    final c = widget.cursoInicial;
    _nomeCtrl = TextEditingController(text: c?.nome ?? '');
    _profCtrl = TextEditingController(text: c?.professorSemPrefixo ?? '');
    _sobreCtrl = TextEditingController(text: c?.sobre ?? '');
    _diasCtrl = TextEditingController(text: c?.diasAulas ?? '');
    _horarioCtrl = TextEditingController(text: c?.horario ?? '');
    _cargaCtrl = TextEditingController(text: c?.cargaHoraria ?? '');
    _vagasCtrl =
        TextEditingController(text: c != null ? '${c.totalVagas}' : '');
    _inicioCtrl = TextEditingController(text: c?.dataInicio ?? '');
    _localCtrl = TextEditingController(text: c?.localAulas ?? '');
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _profCtrl.dispose();
    _sobreCtrl.dispose();
    _diasCtrl.dispose();
    _horarioCtrl.dispose();
    _cargaCtrl.dispose();
    _vagasCtrl.dispose();
    _inicioCtrl.dispose();
    _localCtrl.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (_nomeCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe o nome do curso.')),
      );
      return;
    }

    setState(() => _salvando = true);

    await AppState.instance.salvarCursoCompleto(
      idExistente: widget.isEdicao ? widget.cursoInicial?.id : null,
      nome: _nomeCtrl.text.trim(),
      professor: _profCtrl.text.trim().isEmpty
          ? 'Carla Nunes'
          : _profCtrl.text.trim(),
      sobre: _sobreCtrl.text.trim().isEmpty
          ? 'Aprenda técnicas práticas e conhecimentos fundamentais para iniciar sua atuação profissional.'
          : _sobreCtrl.text.trim(),
      diasAulas: _diasCtrl.text.trim().isEmpty
          ? 'Terças e quintas-feiras'
          : _diasCtrl.text.trim(),
      horario: _horarioCtrl.text.trim().isEmpty
          ? '14h às 16h'
          : _horarioCtrl.text.trim(),
      cargaHoraria: _cargaCtrl.text.trim().isEmpty
          ? '40 horas'
          : _cargaCtrl.text.trim(),
      totalVagas: int.tryParse(_vagasCtrl.text.trim()) ?? 20,
      dataInicio: _inicioCtrl.text.trim().isEmpty
          ? '10/08/2026'
          : _inicioCtrl.text.trim(),
      localAulas: _localCtrl.text.trim().isEmpty
          ? 'CCB Social Berardo'
          : _localCtrl.text.trim(),
    );

    if (!mounted) return;
    setState(() => _salvando = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppTheme.primaryTeal,
        content: Text(
          widget.isEdicao
              ? 'Curso atualizado com sucesso!'
              : 'Novo curso adicionado com sucesso!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final c = widget.cursoInicial;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: state.voltarParaListaCursos,
            child: Text(
              '‹  Cursos',
              style: AppTheme.label(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 16),

          Text(
            widget.isEdicao ? 'Editar curso' : 'Adicionar curso',
            style: AppTheme.h1(
              color: AppTheme.textPrimary,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.isEdicao
                ? 'Atualize as informações do curso.'
                : 'Cadastre uma nova oportunidade para os jovens.',
            style: AppTheme.body(
              color: AppTheme.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 20),

          // Card 1: Dados do curso
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderColor),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dados do curso',
                  style: AppTheme.h2(
                    color: AppTheme.primaryTeal,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 14),
                _CursoField(
                  label: 'Nome do curso *',
                  controller: _nomeCtrl,
                  hintText: 'Ex.: Curso de Trança Afro',
                ),
                const SizedBox(height: 14),
                _CursoField(
                  label: 'Professor(a) responsável *',
                  controller: _profCtrl,
                  hintText: 'Nome do professor ou professora',
                ),
                const SizedBox(height: 14),
                _CursoField(
                  label: 'Sobre o curso *',
                  controller: _sobreCtrl,
                  hintText:
                      'Descreva o objetivo do curso e o que os alunos vão aprender.',
                  maxLines: 3,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Card 2: Turma e programação
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderColor),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Turma e programação',
                  style: AppTheme.h2(
                    color: AppTheme.primaryTeal,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 14),
                _CursoField(
                  label: 'Dias das aulas *',
                  controller: _diasCtrl,
                  hintText: 'Ex.: Terças e quintas-feiras',
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _CursoField(
                        label: 'Horário *',
                        controller: _horarioCtrl,
                        hintText: 'Ex.: 14h às 16h',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _CursoField(
                        label: 'Carga horária *',
                        controller: _cargaCtrl,
                        hintText: 'Ex.: 40 horas',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _CursoField(
                        label: 'Total de vagas *',
                        controller: _vagasCtrl,
                        hintText: 'Ex.: 20',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _CursoField(
                        label: 'Data de início *',
                        controller: _inicioCtrl,
                        hintText: 'dd/mm/aaaa',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _CursoField(
                  label: 'Local das aulas *',
                  controller: _localCtrl,
                  hintText: 'Ex.: CCB Social Berardo',
                ),
                const SizedBox(height: 12),
                Text(
                  widget.isEdicao && c != null
                      ? '${c.alunosMatriculados} alunos matriculados • ${c.vagasDisponiveis} vagas disponíveis'
                      : '* Campos obrigatórios',
                  style: AppTheme.body(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          CcbOrangeButton(
            label: _salvando
                ? 'Salvando...'
                : (widget.isEdicao ? 'Salvar alterações' : 'Adicionar curso'),
            textColor: AppTheme.slate900,
            height: 46,
            onPressed: _salvando ? null : _salvar,
          ),
          const SizedBox(height: 12),
          Center(
            child: GestureDetector(
              onTap: state.voltarParaListaCursos,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  'Cancelar',
                  style: AppTheme.label(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CursoField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hintText;
  final int maxLines;
  final TextInputType? keyboardType;

  const _CursoField({
    required this.label,
    required this.controller,
    required this.hintText,
    this.maxLines = 1,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.label(fontSize: 11),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.inputBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.inputBorderColor),
          ),
          child: TextField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            style: AppTheme.body(fontSize: 13),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: AppTheme.body(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    );
  }
}

/// Tela de Chamada & Frequência da Turma (SCFV / Cursos Profissionalizantes CCB)
/// Permite marcar Presença / Falta dos alunos matriculados na turma e salvar o diário de aula.
class CursoChamadaView extends StatelessWidget {
  final CursoModel curso;

  const CursoChamadaView({
    super.key,
    required this.curso,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final alunos = state.alunosDoCurso(curso);
    final todosJovens = alunos.isNotEmpty ? alunos : state.jovens;
    final presentesCount = todosJovens
        .where((j) => state.isJovemPresente(curso.id, j.id))
        .length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => state.abrirDetalhesCurso(curso),
            child: Text(
              '‹  Voltar para ${curso.nome}',
              style: AppTheme.label(
                color: AppTheme.primaryTeal,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Chamada & Frequência',
            style: AppTheme.h1(
              color: AppTheme.textPrimary,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${curso.nome} • ${curso.professor} (${curso.horario})',
            style: AppTheme.body(
              color: AppTheme.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),

          // Resumo da Chamada de Hoje
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderColor),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Diário de Classe • Hoje',
                      style: AppTheme.h3(fontSize: 14),
                    ),
                    Text(
                      'Local: ${curso.localAulas}',
                      style: AppTheme.caption(fontSize: 11),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryTealLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$presentesCount / ${todosJovens.length} Presentes',
                    style: AppTheme.label(
                      color: AppTheme.primaryTealDark,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Lista de Alunos com Switch de Presença / Falta
          ...todosJovens.map((j) {
            final presente = state.isJovemPresente(curso.id, j.id);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.borderColor),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Row(
                children: [
                  CcbAvatarImage(
                    avatarSource: j.avatarAsset,
                    size: 40,
                    borderRadius: 10,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          j.nomeCompleto,
                          style: AppTheme.h3(fontSize: 13.5),
                        ),
                        Text(
                          'NIS: ${j.nis} • Camisa: ${j.tamanhoCamisa}',
                          style: AppTheme.caption(fontSize: 10.5),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => state.alternarPresencaJovem(curso.id, j.id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: presente
                            ? AppTheme.successGreen.withOpacity(0.15)
                            : AppTheme.navRed.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: presente
                              ? AppTheme.successGreen
                              : AppTheme.navRed,
                        ),
                      ),
                      child: Text(
                        presente ? 'Presente ✓' : 'Falta ✕',
                        style: AppTheme.label(
                          color: presente
                              ? AppTheme.successGreen
                              : AppTheme.navRed,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 16),

          CcbOrangeButton(
            label: 'Salvar Frequência da Turma no SCFV',
            icon: Icons.check_circle_outline_rounded,
            textColor: AppTheme.slate900,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: AppTheme.primaryTeal,
                  content: Text(
                    'Frequência de ${curso.nome} registrada ($presentesCount presentes)!',
                  ),
                ),
              );
              state.abrirDetalhesCurso(curso);
            },
          ),
        ],
      ),
    );
  }
}
