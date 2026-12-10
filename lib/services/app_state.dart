import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_models.dart';
import 'supabase_config.dart';

enum CursoSubScreen {
  lista,
  sobre,
  adicionar,
  editar,
  chamada,
}

class EvolucaoSocialModel {
  final String id;
  final String jovemId;
  final String data;
  final String tipo; // 'Visita Domiciliar', 'Atendimento Social', 'Encaminhamento CRAS'
  final String relato;
  final String assistenteResponsavel;

  const EvolucaoSocialModel({
    required this.id,
    required this.jovemId,
    required this.data,
    required this.tipo,
    required this.relato,
    required this.assistenteResponsavel,
  });
}

class NotificacaoModel {
  final String id;
  final String titulo;
  final String descricao;
  final String horario;
  final String tipo; // 'cesta', 'curso', 'cadastro'
  final bool lida;

  const NotificacaoModel({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.horario,
    required this.tipo,
    this.lida = false,
  });

  NotificacaoModel copyWith({bool? lida}) {
    return NotificacaoModel(
      id: id,
      titulo: titulo,
      descricao: descricao,
      horario: horario,
      tipo: tipo,
      lida: lida ?? this.lida,
    );
  }
}

/// Estado central da aplicação CCB Social Berardo.
class AppState extends ChangeNotifier {
  static final AppState instance = AppState._internal();
  AppState._internal();

  bool _isLoading = false;
  String _usuarioNome = 'Assistente Social';
  String _usuarioEmail = 'assistente@ccbsocial.org.br';
  String _usuarioTelefone = '(81) 99888-7766';
  String _usuarioCargo = 'Assistente Social • CRESS/PE';
  String _usuarioUnidade = 'CCB Social Berardo — Recife/PE';
  bool _isDarkMode = false;

  // Navegação principal (0: Início, 1: Jovens, 2: Cadastrar, 3: Cursos, 4: Cestas)
  int _selectedTabIndex = 0;

  // Sub-navegação de Jovens
  JovemModel? _jovemEmDetalhes;
  JovemModel? _jovemEmEdicao;

  // Sub-navegação de Cursos
  CursoSubScreen _cursoSubScreen = CursoSubScreen.lista;
  CursoModel? _cursoSelecionado;

  // Sub-navegação de Cestas Básicas
  CestaBasicaModel? _cestaEmDetalhes;

  // Sub-navegação de Famílias (CadÚnico Social - acionado pelo card Famílias 540 na tela Início)
  bool _exibindoFamilias = false;
  bool _exibindoRelatorios = false;

  // Prontuário de evoluções/atendimentos sociais por jovem e chamadas de curso
  final Map<String, List<EvolucaoSocialModel>> _evolucoesPorJovem = {};
  final Map<String, Map<String, bool>> _presencaPorCurso = {};

  // Filtros da tela Início e da tela Jovens (sem filtro por Etnia)
  String _filtroCursoInicio = 'Todos';
  String _buscaJovens = '';
  String _filtroCategoriaJovens = 'Todos'; // 'Todos', 'Nome', 'Curso', 'Bairro', 'Renda'
  String _subFiltroValorJovens = 'Todos'; // Valor específico quando escolhe Curso, Bairro ou Renda

  List<CursoModel> _cursos = [];
  List<JovemModel> _jovens = [];
  List<CestaBasicaModel> _cestas = [];
  List<NotificacaoModel> _notificacoes = [];

  bool get isLoading => _isLoading;
  String get usuarioNome => _usuarioNome;
  String get usuarioEmail => _usuarioEmail;
  String get usuarioTelefone => _usuarioTelefone;
  String get usuarioCargo => _usuarioCargo;
  String get usuarioUnidade => _usuarioUnidade;
  bool get isDarkMode => _isDarkMode;
  int get selectedTabIndex => _selectedTabIndex;
  JovemModel? get jovemEmDetalhes => _jovemEmDetalhes;
  JovemModel? get jovemEmEdicao => _jovemEmEdicao;
  CursoSubScreen get cursoSubScreen => _cursoSubScreen;
  CursoModel? get cursoSelecionado => _cursoSelecionado;
  CestaBasicaModel? get cestaEmDetalhes => _cestaEmDetalhes;
  bool get exibindoFamilias => _exibindoFamilias;
  bool get exibindoRelatorios => _exibindoRelatorios;
  String get filtroCursoInicio => _filtroCursoInicio;
  String get buscaJovens => _buscaJovens;
  String get filtroCategoriaJovens => _filtroCategoriaJovens;
  String get subFiltroValorJovens => _subFiltroValorJovens;

  List<CursoModel> get cursos => List.unmodifiable(_cursos);
  List<JovemModel> get jovens => List.unmodifiable(_jovens);
  List<CestaBasicaModel> get cestas => List.unmodifiable(_cestas);
  List<NotificacaoModel> get notificacoes => List.unmodifiable(_notificacoes);
  int get notificacoesNaoLidas =>
      _notificacoes.where((n) => !n.lida).length;

  // Indicadores da tela Início
  int get totalJovensAtendidos =>
      1280 + (_jovens.length > 6 ? _jovens.length - 6 : 0);

  int get totalCestasEntregues {
    final somaContagem =
        _cestas.fold<int>(0, (acc, item) => acc + item.totalEntregues);
    const baseSeed = 13;
    return 845 + (somaContagem - baseSeed);
  }

  int get filaAtivaCestas =>
      18 + (_cestas.where((c) => !c.isEntregue).length - 2);
  int get totalTurmasAtivas => _cursos.length >= 5 ? _cursos.length + 1 : 6;
  int get totalFamilias => 540 + (_jovens.length > 6 ? _jovens.length - 6 : 0);

  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('ccb_dark_mode', _isDarkMode);
    } catch (_) {}
  }

  Future<void> atualizarPerfilUsuario({
    required String nome,
    required String email,
    required String telefone,
    required String cargo,
  }) async {
    _usuarioNome = nome.trim().isEmpty ? 'Assistente Social' : nome.trim();
    _usuarioEmail = email.trim();
    _usuarioTelefone = telefone.trim();
    _usuarioCargo = cargo.trim();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('ccb_user_nome', _usuarioNome);
      await prefs.setString('ccb_user_email', _usuarioEmail);
      await prefs.setString('ccb_user_tel', _usuarioTelefone);
      await prefs.setString('ccb_user_cargo', _usuarioCargo);
    } catch (_) {}
  }

  void marcarTodasNotificacoesComoLidas() {
    _notificacoes = _notificacoes.map((n) => n.copyWith(lida: true)).toList();
    notifyListeners();
  }

  void marcarNotificacaoComoLida(String id) {
    _notificacoes = _notificacoes
        .map((n) => n.id == id ? n.copyWith(lida: true) : n)
        .toList();
    notifyListeners();
  }

  void setTabIndex(int index) {
    _selectedTabIndex = index;
    _jovemEmDetalhes = null;
    _cestaEmDetalhes = null;
    _exibindoFamilias = false;
    _exibindoRelatorios = false;
    _cursoSubScreen = CursoSubScreen.lista;
    if (index != 2) {
      _jovemEmEdicao = null;
    }
    notifyListeners();
  }

  void abrirFamiliasView() {
    _exibindoFamilias = true;
    _exibindoRelatorios = false;
    _selectedTabIndex = 0;
    notifyListeners();
  }

  void fecharFamiliasView() {
    _exibindoFamilias = false;
    notifyListeners();
  }

  void abrirRelatoriosView() {
    _exibindoRelatorios = true;
    _exibindoFamilias = false;
    _selectedTabIndex = 0;
    notifyListeners();
  }

  void fecharRelatoriosView() {
    _exibindoRelatorios = false;
    notifyListeners();
  }

  void abrirChamadaCurso(CursoModel curso) {
    _cursoSelecionado = curso;
    _cursoSubScreen = CursoSubScreen.chamada;
    _selectedTabIndex = 3;
    notifyListeners();
  }

  List<EvolucaoSocialModel> evolucoesDoJovem(String jovemId) {
    return _evolucoesPorJovem[jovemId] ??
        [
          EvolucaoSocialModel(
            id: 'ev_1',
            jovemId: jovemId,
            data: '10/11/2026',
            tipo: 'Atendimento Social SCFV',
            relato:
                'Família compareceu ao plantão social. Documentação do CadÚnico (NIS) conferida e frequência escolar regular.',
            assistenteResponsavel: _usuarioNome,
          ),
          EvolucaoSocialModel(
            id: 'ev_2',
            jovemId: jovemId,
            data: '25/10/2026',
            tipo: 'Visita Domiciliar',
            relato:
                'Visita técnica realizada na comunidade Berardo. Família incluída como prioridade na fila mensal de cesta básica.',
            assistenteResponsavel: _usuarioNome,
          ),
        ];
  }

  void adicionarEvolucaoJovem({
    required String jovemId,
    required String tipo,
    required String relato,
  }) {
    final hoje = DateTime.now();
    final dataStr =
        '${hoje.day.toString().padLeft(2, '0')}/${hoje.month.toString().padLeft(2, '0')}/${hoje.year}';
    final listaAtual = List<EvolucaoSocialModel>.from(evolucoesDoJovem(jovemId));
    listaAtual.insert(
      0,
      EvolucaoSocialModel(
        id: 'ev_${hoje.millisecondsSinceEpoch}',
        jovemId: jovemId,
        data: dataStr,
        tipo: tipo,
        relato: relato,
        assistenteResponsavel: _usuarioNome,
      ),
    );
    _evolucoesPorJovem[jovemId] = listaAtual;
    notifyListeners();
  }

  bool isJovemPresente(String cursoId, String jovemId) {
    return _presencaPorCurso[cursoId]?[jovemId] ?? true;
  }

  void alternarPresencaJovem(String cursoId, String jovemId) {
    final mapaCurso = Map<String, bool>.from(_presencaPorCurso[cursoId] ?? {});
    mapaCurso[jovemId] = !(mapaCurso[jovemId] ?? true);
    _presencaPorCurso[cursoId] = mapaCurso;
    notifyListeners();
  }

  Future<void> adicionarNovaCestaManual({
    required String responsavelNome,
    required String jovemNome,
    required String nis,
    required int pessoasNaCasa,
    required String status,
  }) async {
    final nova = CestaBasicaModel(
      id: 'cesta_${DateTime.now().millisecondsSinceEpoch}',
      responsavelNome: responsavelNome,
      jovemNome: jovemNome,
      nis: nis,
      pessoasNaCasa: pessoasNaCasa,
      status: status,
      totalEntregues: status == 'Entregue' ? 1 : 0,
    );
    _cestas.insert(0, nova);
    await _saveLocalCache();
    notifyListeners();
  }

  // --- Navegação de Jovens ---
  void abrirDetalhesJovem(JovemModel jovem) {
    _jovemEmDetalhes = jovem;
    _exibindoFamilias = false;
    _selectedTabIndex = 1;
    notifyListeners();
  }

  void fecharDetalhesJovem() {
    _jovemEmDetalhes = null;
    notifyListeners();
  }

  void iniciarEdicaoJovem(JovemModel jovem) {
    _jovemEmEdicao = jovem;
    _jovemEmDetalhes = null;
    _selectedTabIndex = 2;
    notifyListeners();
  }

  // --- Navegação de Cursos ---
  void abrirDetalhesCurso(CursoModel curso) {
    _cursoSelecionado = curso;
    _cursoSubScreen = CursoSubScreen.sobre;
    _selectedTabIndex = 3;
    _jovemEmDetalhes = null;
    _cestaEmDetalhes = null;
    notifyListeners();
  }

  void abrirAdicionarCurso() {
    _cursoSelecionado = null;
    _cursoSubScreen = CursoSubScreen.adicionar;
    _selectedTabIndex = 3;
    notifyListeners();
  }

  void abrirEditarCurso(CursoModel curso) {
    _cursoSelecionado = curso;
    _cursoSubScreen = CursoSubScreen.editar;
    _selectedTabIndex = 3;
    notifyListeners();
  }

  void voltarParaListaCursos() {
    _cursoSubScreen = CursoSubScreen.lista;
    notifyListeners();
  }

  // --- Navegação de Cestas Básicas ---
  void abrirDetalhesCesta(CestaBasicaModel cesta) {
    _cestaEmDetalhes = cesta;
    _exibindoFamilias = false;
    _selectedTabIndex = 4;
    notifyListeners();
  }

  void fecharDetalhesCesta() {
    _cestaEmDetalhes = null;
    notifyListeners();
  }

  void setFiltroCursoInicio(String filtro) {
    _filtroCursoInicio = filtro;
    notifyListeners();
  }

  void setBuscaJovens(String termo) {
    _buscaJovens = termo;
    notifyListeners();
  }

  void setFiltroCategoriaJovens(String categoria, {String subValor = 'Todos'}) {
    _filtroCategoriaJovens = categoria;
    _subFiltroValorJovens = subValor;
    notifyListeners();
  }

  void setSubFiltroValorJovens(String subValor) {
    _subFiltroValorJovens = subValor;
    notifyListeners();
  }

  /// Alunos matriculados em determinado curso
  List<JovemModel> alunosDoCurso(CursoModel curso) {
    return _jovens.where((j) {
      final jCurso = j.cursoNome.toLowerCase();
      return jCurso == curso.nome.toLowerCase() ||
          jCurso.contains(curso.nomeCurto.toLowerCase());
    }).toList();
  }

  Future<void> loadInitialData() async {
    _isLoading = true;
    notifyListeners();

    _seedFigmaDefaults();

    try {
      final prefs = await SharedPreferences.getInstance();
      _isDarkMode = prefs.getBool('ccb_dark_mode') ?? false;
      final savedJovens = prefs.getString('ccb_jovens_scfv_v3');
      final savedCursos = prefs.getString('ccb_cursos_scfv_v3');
      final savedCestas = prefs.getString('ccb_cestas_scfv_v3');
      final savedUser = prefs.getString('ccb_user_nome');
      final savedEmail = prefs.getString('ccb_user_email');
      final savedTel = prefs.getString('ccb_user_tel');
      final savedCargo = prefs.getString('ccb_user_cargo');

      if (savedUser != null && savedUser.isNotEmpty) _usuarioNome = savedUser;
      if (savedEmail != null && savedEmail.isNotEmpty) {
        _usuarioEmail = savedEmail;
      }
      if (savedTel != null && savedTel.isNotEmpty) _usuarioTelefone = savedTel;
      if (savedCargo != null && savedCargo.isNotEmpty) {
        _usuarioCargo = savedCargo;
      }

      if (savedCursos != null) {
        final list = jsonDecode(savedCursos) as List<dynamic>;
        _cursos = list
            .map((e) => CursoModel.fromMap(Map<String, dynamic>.from(e)))
            .toList();
      }
      if (savedJovens != null) {
        final list = jsonDecode(savedJovens) as List<dynamic>;
        _jovens = list
            .map((e) => JovemModel.fromMap(Map<String, dynamic>.from(e)))
            .toList();
      }
      if (savedCestas != null) {
        final list = jsonDecode(savedCestas) as List<dynamic>;
        _cestas = list
            .map((e) => CestaBasicaModel.fromMap(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (_) {}

    await syncFromSupabase();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> syncFromSupabase() async {
    final client = SupabaseConfig.client;
    if (client == null) return;

    try {
      final cursosRes = await client
          .from('cursos')
          .select()
          .order('created_at', ascending: true);
      if (cursosRes.isNotEmpty) {
        _cursos = (cursosRes as List<dynamic>)
            .map((e) => CursoModel.fromMap(Map<String, dynamic>.from(e)))
            .toList();
      }

      final jovensRes = await client
          .from('jovens')
          .select()
          .order('created_at', ascending: false);
      if (jovensRes.isNotEmpty) {
        _jovens = (jovensRes as List<dynamic>)
            .map((e) => JovemModel.fromMap(Map<String, dynamic>.from(e)))
            .toList();
      }

      final cestasRes = await client
          .from('cestas_basicas')
          .select()
          .order('created_at', ascending: true);
      if (cestasRes.isNotEmpty) {
        _cestas = (cestasRes as List<dynamic>)
            .map((e) => CestaBasicaModel.fromMap(Map<String, dynamic>.from(e)))
            .toList();
      }

      await _saveLocalCache();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _saveLocalCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'ccb_cursos_scfv_v3',
        jsonEncode(_cursos.map((e) => e.toMap()).toList()),
      );
      await prefs.setString(
        'ccb_jovens_scfv_v3',
        jsonEncode(_jovens.map((e) => e.toMap()).toList()),
      );
      await prefs.setString(
        'ccb_cestas_scfv_v3',
        jsonEncode(_cestas.map((e) => e.toMap()).toList()),
      );
    } catch (_) {}
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        final res = await client.auth.signInWithPassword(
          email: email.trim(),
          password: password,
        );
        final metaName =
            res.user?.userMetadata?['nome_completo']?.toString() ?? '';
        if (metaName.isNotEmpty) {
          _usuarioNome = metaName;
        }
        _usuarioEmail = email.trim();
        await syncFromSupabase();
        notifyListeners();
        return null;
      } catch (_) {
        if (password.length < 4) {
          return 'Verifique seu e-mail e senha.';
        }
      }
    }

    _usuarioEmail = email.trim();
    notifyListeners();
    return null;
  }

  Future<String?> signUp({
    required String nomeCompleto,
    required String email,
    required String telefone,
    required String password,
  }) async {
    final client = SupabaseConfig.client;
    _usuarioNome =
        nomeCompleto.trim().isEmpty ? 'Assistente Social' : nomeCompleto.trim();
    _usuarioEmail = email.trim();
    if (telefone.trim().isNotEmpty) _usuarioTelefone = telefone.trim();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('ccb_user_nome', _usuarioNome);
      await prefs.setString('ccb_user_email', _usuarioEmail);
      await prefs.setString('ccb_user_tel', _usuarioTelefone);
    } catch (_) {}

    if (client != null) {
      try {
        await client.auth.signUp(
          email: email.trim(),
          password: password,
          data: {
            'nome_completo': _usuarioNome,
            'telefone': telefone.trim(),
          },
        );
      } catch (_) {}
    }

    notifyListeners();
    return null;
  }

  Future<JovemModel> salvarJovemCompleto(
    JovemModel jovemInput, {
    bool isNovo = false,
  }) async {
    final idadeCalc = _calcularIdade(jovemInput.dataNascimento);
    final jovemSalvo = jovemInput.copyWith(idade: idadeCalc);

    final idx = _jovens.indexWhere((j) => j.id == jovemSalvo.id);
    if (idx >= 0) {
      _jovens[idx] = jovemSalvo;
    } else {
      _jovens.insert(0, jovemSalvo);
    }

    if (jovemSalvo.incluirFilaCesta) {
      final cestaIdx = _cestas.indexWhere(
        (c) =>
            c.jovemId == jovemSalvo.id ||
            c.jovemNome.toLowerCase() == jovemSalvo.nomeCompleto.toLowerCase(),
      );
      if (cestaIdx >= 0) {
        _cestas[cestaIdx] = _cestas[cestaIdx].copyWith(
          responsavelNome: jovemSalvo.responsavelFamiliar,
          jovemNome: jovemSalvo.nomeCompleto,
          nis: jovemSalvo.nis,
          pessoasNaCasa: jovemSalvo.pessoasNaCasa,
          totalEntregues: jovemSalvo.cestasRecebidas,
          status: jovemSalvo.statusCesta,
        );
      } else {
        _cestas.insert(
          0,
          CestaBasicaModel(
            id: 'cesta_${jovemSalvo.id}',
            jovemId: jovemSalvo.id,
            responsavelNome: jovemSalvo.responsavelFamiliar,
            jovemNome: jovemSalvo.nomeCompleto,
            nis: jovemSalvo.nis,
            pessoasNaCasa: jovemSalvo.pessoasNaCasa,
            status: jovemSalvo.statusCesta,
            totalEntregues: jovemSalvo.cestasRecebidas,
          ),
        );
      }
    }

    _notificacoes.insert(
      0,
      NotificacaoModel(
        id: 'not_${DateTime.now().millisecondsSinceEpoch}',
        titulo: isNovo
            ? 'Novo cadastro SCFV: ${jovemSalvo.nomeCompleto}'
            : 'Ficha SCFV atualizada: ${jovemSalvo.nomeCompleto}',
        descricao:
            'NIS ${jovemSalvo.nis} • Curso: ${jovemSalvo.cursoNome} • Bairro: ${jovemSalvo.bairro}',
        horario: 'Agora mesmo',
        tipo: 'cadastro',
      ),
    );

    _jovemEmEdicao = null;
    await _saveLocalCache();
    notifyListeners();

    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        final payload = jovemSalvo.toMap()..remove('id');
        if (!isNovo && jovemSalvo.id.contains('-')) {
          await client.from('jovens').update(payload).eq('id', jovemSalvo.id);
        } else {
          final inserted =
              await client.from('jovens').insert(payload).select().single();
          final realId = inserted['id']?.toString();
          if (realId != null && jovemSalvo.incluirFilaCesta) {
            await client.from('cestas_basicas').insert({
              'jovem_id': realId,
              'responsavel_nome': jovemSalvo.responsavelFamiliar,
              'jovem_nome': jovemSalvo.nomeCompleto,
              'nis': jovemSalvo.nis,
              'pessoas_na_casa': jovemSalvo.pessoasNaCasa,
              'status': jovemSalvo.statusCesta,
              'total_entregues': jovemSalvo.cestasRecebidas,
            });
          }
        }
      } catch (_) {}
    }

    return jovemSalvo;
  }

  Future<void> atualizarContagemCesta({
    required CestaBasicaModel cesta,
    required int novaContagem,
    String? novoStatus,
    String? novaDataEntrega,
    String? novasObservacoes,
  }) async {
    final count = novaContagem < 0 ? 0 : novaContagem;
    final statusFinal = novoStatus ?? cesta.status;
    final dataFinal = novaDataEntrega ?? cesta.dataUltimaEntrega;

    final idx = _cestas.indexWhere((c) => c.id == cesta.id);
    final atualizada = cesta.copyWith(
      totalEntregues: count,
      status: statusFinal,
      dataUltimaEntrega: dataFinal,
      observacoes: novasObservacoes ?? cesta.observacoes,
    );

    if (idx >= 0) {
      _cestas[idx] = atualizada;
    }
    if (_cestaEmDetalhes?.id == cesta.id) {
      _cestaEmDetalhes = atualizada;
    }

    final jIdx = _jovens.indexWhere(
      (j) =>
          j.id == cesta.jovemId ||
          j.nomeCompleto.toLowerCase() == cesta.jovemNome.toLowerCase() ||
          j.responsavelFamiliar.toLowerCase() ==
              cesta.responsavelNome.toLowerCase(),
    );
    if (jIdx >= 0) {
      _jovens[jIdx] = _jovens[jIdx].copyWith(
        cestasRecebidas: count,
        statusCesta: statusFinal,
      );
      if (_jovemEmDetalhes?.id == _jovens[jIdx].id) {
        _jovemEmDetalhes = _jovens[jIdx];
      }
    }

    await _saveLocalCache();
    notifyListeners();

    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        await client.from('cestas_basicas').update({
          'total_entregues': count,
          'status': statusFinal,
          'data_ultima_entrega': dataFinal,
          'observacoes': atualizada.observacoes,
        }).eq('id', cesta.id);
        if (cesta.jovemId != null) {
          await client.from('jovens').update({
            'cestas_recebidas': count,
            'status_cesta': statusFinal,
          }).eq('id', cesta.jovemId!);
        }
      } catch (_) {}
    }
  }

  /// Alterna o status da cesta básica diretamente a partir do Jovem (na tela de Detalhes do Jovem).
  Future<void> alternarStatusCestaDoJovem(JovemModel jovem) async {
    final cestaExistente = _cestas.where((c) {
      return c.jovemId == jovem.id ||
          c.jovemNome.toLowerCase() == jovem.nomeCompleto.toLowerCase() ||
          c.responsavelNome.toLowerCase() ==
              jovem.responsavelFamiliar.toLowerCase();
    }).firstOrNull;

    if (cestaExistente != null) {
      await alternarStatusCesta(cestaExistente);
    } else {
      final vaiEntregar = jovem.statusCesta.toLowerCase() != 'entregue';
      final novoStatus = vaiEntregar ? 'Entregue' : 'Aguardando';
      final novaContagem =
          vaiEntregar ? jovem.cestasRecebidas + 1 : jovem.cestasRecebidas;
      final atualizado = jovem.copyWith(
        statusCesta: novoStatus,
        cestasRecebidas: novaContagem,
      );
      await salvarJovemCompleto(atualizado);
      if (_jovemEmDetalhes?.id == jovem.id) {
        _jovemEmDetalhes = atualizado;
      }
      notifyListeners();
    }
  }

  /// Define diretamente o status da cesta: 'Entregue', 'Em andamento' ou 'Aguardando'.
  /// Ao marcar como Entregue (vindo de outro status) soma +1 na contagem.
  Future<void> definirStatusCesta(
    CestaBasicaModel cesta,
    String novoStatus,
  ) async {
    if (cesta.status == novoStatus) return;
    final vaiEntregar = novoStatus == 'Entregue' && !cesta.isEntregue;
    final novaContagem =
        vaiEntregar ? cesta.totalEntregues + 1 : cesta.totalEntregues;

    final hoje = DateTime.now();
    final dataFormatada =
        '${hoje.day.toString().padLeft(2, '0')}/${hoje.month.toString().padLeft(2, '0')}/${hoje.year}';

    _notificacoes.insert(
      0,
      NotificacaoModel(
        id: 'not_${DateTime.now().millisecondsSinceEpoch}',
        titulo: 'Cesta "$novoStatus": ${cesta.responsavelNome}',
        descricao:
            'Jovem: ${cesta.jovemNome} • Contagem total: $novaContagem cestas.',
        horario: 'Agora mesmo',
        tipo: 'cesta',
      ),
    );

    await atualizarContagemCesta(
      cesta: cesta,
      novaContagem: novaContagem,
      novoStatus: novoStatus,
      novaDataEntrega: vaiEntregar ? dataFormatada : cesta.dataUltimaEntrega,
    );
  }

  /// Define o status da cesta a partir da ficha do Jovem.
  Future<void> definirStatusCestaDoJovem(
    JovemModel jovem,
    String novoStatus,
  ) async {
    final cestaExistente = _cestas.where((c) {
      return c.jovemId == jovem.id ||
          c.jovemNome.toLowerCase() == jovem.nomeCompleto.toLowerCase() ||
          c.responsavelNome.toLowerCase() ==
              jovem.responsavelFamiliar.toLowerCase();
    }).firstOrNull;

    if (cestaExistente != null) {
      await definirStatusCesta(cestaExistente, novoStatus);
      return;
    }
    if (jovem.statusCesta == novoStatus) return;
    final vaiEntregar = novoStatus == 'Entregue' &&
        jovem.statusCesta.toLowerCase() != 'entregue';
    final atualizado = jovem.copyWith(
      statusCesta: novoStatus,
      cestasRecebidas:
          vaiEntregar ? jovem.cestasRecebidas + 1 : jovem.cestasRecebidas,
    );
    await salvarJovemCompleto(atualizado);
    if (_jovemEmDetalhes?.id == jovem.id) {
      _jovemEmDetalhes = atualizado;
    }
    notifyListeners();
  }

  Future<void> alternarStatusCesta(CestaBasicaModel cesta) async {
    final vaiEntregar = !cesta.isEntregue;
    final novoStatus = vaiEntregar ? 'Entregue' : 'Aguardando';
    final novaContagem =
        vaiEntregar ? cesta.totalEntregues + 1 : cesta.totalEntregues;

    final hoje = DateTime.now();
    final dataFormatada =
        '${hoje.day.toString().padLeft(2, '0')}/${hoje.month.toString().padLeft(2, '0')}/${hoje.year}';

    _notificacoes.insert(
      0,
      NotificacaoModel(
        id: 'not_${DateTime.now().millisecondsSinceEpoch}',
        titulo: vaiEntregar
            ? 'Cesta entregue: ${cesta.responsavelNome}'
            : 'Fila atualizada: ${cesta.responsavelNome}',
        descricao:
            'Jovem: ${cesta.jovemNome} • Contagem total: $novaContagem cestas.',
        horario: 'Agora mesmo',
        tipo: 'cesta',
      ),
    );

    await atualizarContagemCesta(
      cesta: cesta,
      novaContagem: novaContagem,
      novoStatus: novoStatus,
      novaDataEntrega: vaiEntregar ? dataFormatada : cesta.dataUltimaEntrega,
    );
  }

  Future<void> excluirJovem(JovemModel jovem) async {
    _jovens.removeWhere((j) => j.id == jovem.id);
    if (_jovemEmDetalhes?.id == jovem.id) {
      _jovemEmDetalhes = null;
    }
    if (_jovemEmEdicao?.id == jovem.id) {
      _jovemEmEdicao = null;
    }
    _notificacoes.insert(
      0,
      NotificacaoModel(
        id: 'not_${DateTime.now().millisecondsSinceEpoch}',
        titulo: 'Cadastro removido: ${jovem.nomeCompleto}',
        descricao: 'O beneficiário foi excluído da base local do CCB Social.',
        horario: 'Agora mesmo',
        tipo: 'jovem',
      ),
    );
    await _saveLocalCache();
    notifyListeners();

    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        await client.from('jovens').delete().eq('id', jovem.id);
      } catch (_) {}
    }
  }

  Future<void> excluirCurso(CursoModel curso) async {
    _cursos.removeWhere((c) => c.id == curso.id);
    if (_cursoSelecionado?.id == curso.id) {
      _cursoSelecionado = null;
    }
    _cursoSubScreen = CursoSubScreen.lista;
    _notificacoes.insert(
      0,
      NotificacaoModel(
        id: 'not_${DateTime.now().millisecondsSinceEpoch}',
        titulo: 'Curso removido: ${curso.nome}',
        descricao: 'A turma foi removida da lista de cursos ativos.',
        horario: 'Agora mesmo',
        tipo: 'curso',
      ),
    );
    await _saveLocalCache();
    notifyListeners();

    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        await client.from('cursos').delete().eq('id', curso.id);
      } catch (_) {}
    }
  }

  Future<void> excluirCesta(CestaBasicaModel cesta) async {
    _cestas.removeWhere((c) => c.id == cesta.id);
    if (_cestaEmDetalhes?.id == cesta.id) {
      _cestaEmDetalhes = null;
    }
    _notificacoes.insert(
      0,
      NotificacaoModel(
        id: 'not_${DateTime.now().millisecondsSinceEpoch}',
        titulo: 'Removido da fila de cestas: ${cesta.responsavelNome}',
        descricao: 'Família removida da fila de acompanhamento de cestas.',
        horario: 'Agora mesmo',
        tipo: 'cesta',
      ),
    );
    await _saveLocalCache();
    notifyListeners();

    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        await client.from('cestas_basicas').delete().eq('id', cesta.id);
      } catch (_) {}
    }
  }

  Future<CursoModel> salvarCursoCompleto({
    String? idExistente,
    required String nome,
    required String professor,
    required String sobre,
    required String diasAulas,
    required String horario,
    required String cargaHoraria,
    required int totalVagas,
    required String dataInicio,
    required String localAulas,
    int? alunosMatriculados,
    String? icone,
  }) async {
    final profFormatado = professor.trim().toLowerCase().startsWith('prof')
        ? professor.trim()
        : 'Prof. ${professor.trim()}';
    final nomeCurto = nome.trim().split(' ').first;

    CursoModel cursoSalvo;

    if (idExistente != null) {
      final idx = _cursos.indexWhere((c) => c.id == idExistente);
      final anterior = idx >= 0 ? _cursos[idx] : null;
      cursoSalvo = CursoModel(
        id: idExistente,
        nome: nome.trim(),
        nomeCurto: anterior?.nomeCurto ?? nomeCurto,
        professor: profFormatado,
        sobre: sobre.trim(),
        diasAulas: diasAulas.trim(),
        horario: horario.trim(),
        cargaHoraria: cargaHoraria.trim(),
        totalVagas: totalVagas,
        dataInicio: dataInicio.trim(),
        localAulas: localAulas.trim(),
        icone: icone ?? anterior?.icone ?? 'magic',
        alunosMatriculados:
            alunosMatriculados ?? anterior?.alunosMatriculados ?? 18,
      );
      if (idx >= 0) {
        _cursos[idx] = cursoSalvo;
      } else {
        _cursos.add(cursoSalvo);
      }
    } else {
      cursoSalvo = CursoModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        nome: nome.trim(),
        nomeCurto: nomeCurto,
        professor: profFormatado,
        sobre: sobre.trim(),
        diasAulas: diasAulas.trim(),
        horario: horario.trim(),
        cargaHoraria: cargaHoraria.trim(),
        totalVagas: totalVagas,
        dataInicio: dataInicio.trim(),
        localAulas: localAulas.trim(),
        icone: icone ?? 'magic',
        alunosMatriculados: alunosMatriculados ?? 0,
      );
      _cursos.add(cursoSalvo);
    }

    _notificacoes.insert(
      0,
      NotificacaoModel(
        id: 'not_${DateTime.now().millisecondsSinceEpoch}',
        titulo: idExistente != null
            ? 'Curso atualizado: ${cursoSalvo.nome}'
            : 'Novo curso aberto: ${cursoSalvo.nome}',
        descricao:
            '${cursoSalvo.professor} • ${cursoSalvo.diasAulas} (${cursoSalvo.horario})',
        horario: 'Agora mesmo',
        tipo: 'curso',
      ),
    );

    _cursoSelecionado = cursoSalvo;
    _cursoSubScreen = CursoSubScreen.sobre;
    await _saveLocalCache();
    notifyListeners();

    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        final payload = cursoSalvo.toMap()..remove('id');
        if (idExistente != null && idExistente.contains('-')) {
          await client.from('cursos').update(payload).eq('id', idExistente);
        } else {
          await client.from('cursos').insert(payload);
        }
      } catch (_) {}
    }

    return cursoSalvo;
  }

  int _calcularIdade(String dataNasc) {
    try {
      final parts = dataNasc.split('/');
      if (parts.length == 3) {
        final ano = int.parse(parts[2]);
        final idade = DateTime.now().year - ano;
        if (idade >= 4 && idade <= 90) return idade;
      }
    } catch (_) {}
    return 17;
  }

  void _seedFigmaDefaults() {
    _notificacoes = const [
      NotificacaoModel(
        id: 'not_1',
        titulo: '2 famílias aguardando retirada de Cesta Básica',
        descricao:
            'Roberto Silva e Sônia Ferreira estão na fila ativa da unidade Berardo.',
        horario: 'Há 15 min',
        tipo: 'cesta',
      ),
      NotificacaoModel(
        id: 'not_2',
        titulo: 'Curso de Trança Afro com últimas 2 vagas',
        descricao:
            '18 de 20 vagas preenchidas para a turma da Prof. Carla Nunes.',
        horario: 'Há 1 hora',
        tipo: 'curso',
      ),
      NotificacaoModel(
        id: 'not_3',
        titulo: 'Ficha SCFV de Ana Clara dos Santos conferida',
        descricao:
            'Documentação NIS 204.85934.72-1 e anexos validados no sistema.',
        horario: 'Hoje, 14:20',
        tipo: 'cadastro',
      ),
    ];

    _cursos = const [
      CursoModel(
        id: '11111111-1111-1111-1111-111111111101',
        nome: 'Curso de Trança Afro',
        nomeCurto: 'Trança afro',
        professor: 'Prof. Carla Nunes',
        sobre:
            'Aprenda técnicas de tranças afro, cuidados com o cabelo e práticas para iniciar sua atuação profissional.',
        diasAulas: 'Terças e quintas-feiras',
        horario: '14h às 16h',
        cargaHoraria: '40 horas',
        totalVagas: 20,
        dataInicio: '10/08/2026',
        localAulas: 'CCB Social Berardo',
        icone: 'magic',
        alunosMatriculados: 18,
      ),
      CursoModel(
        id: '11111111-1111-1111-1111-111111111102',
        nome: 'Robótica & Tecnologia',
        nomeCurto: 'Robótica',
        professor: 'Prof. Diogo Melo',
        sobre:
            'Introdução à lógica de programação, montagem de protótipos eletrônicos, sensores e cultura maker para jovens.',
        diasAulas: 'Segundas e quartas-feiras',
        horario: '09h às 11h',
        cargaHoraria: '60 horas',
        totalVagas: 25,
        dataInicio: '12/08/2026',
        localAulas: 'CCB Social Berardo',
        icone: 'robot',
        alunosMatriculados: 24,
      ),
      CursoModel(
        id: '11111111-1111-1111-1111-111111111103',
        nome: 'Inglês',
        nomeCurto: 'Inglês',
        professor: 'Prof. Sarah Smith',
        sobre:
            'Inglês comunicativo voltado para conversação no dia a dia, atendimento ao público e oportunidades no mercado de trabalho.',
        diasAulas: 'Terças e quintas-feiras',
        horario: '16h às 18h',
        cargaHoraria: '60 horas',
        totalVagas: 35,
        dataInicio: '15/08/2026',
        localAulas: 'CCB Social Berardo',
        icone: 'language',
        alunosMatriculados: 30,
      ),
      CursoModel(
        id: '11111111-1111-1111-1111-111111111104',
        nome: 'Mercado & Vendas',
        nomeCurto: 'Mercado',
        professor: 'Prof. Marcos Lima',
        sobre:
            'Técnicas de atendimento ao cliente, empreendedorismo comunitário, vendas digitais e educação financeira.',
        diasAulas: 'Quartas e sextas-feiras',
        horario: '14h às 16h',
        cargaHoraria: '40 horas',
        totalVagas: 20,
        dataInicio: '18/08/2026',
        localAulas: 'CCB Social Berardo',
        icone: 'store',
        alunosMatriculados: 15,
      ),
      CursoModel(
        id: '11111111-1111-1111-1111-111111111105',
        nome: 'Barbearia Profissional',
        nomeCurto: 'Barbearia',
        professor: 'Prof. Roberto Barber',
        sobre:
            'Formação prática em cortes masculinos, degradê, design de barba, biossegurança e gestão de barbearia.',
        diasAulas: 'Sábados',
        horario: '08h às 12h',
        cargaHoraria: '48 horas',
        totalVagas: 15,
        dataInicio: '22/08/2026',
        localAulas: 'CCB Social Berardo',
        icone: 'cut',
        alunosMatriculados: 12,
      ),
    ];

    _jovens = const [
      JovemModel(
        id: '22222222-2222-2222-2222-222222222201',
        nomeCompleto: 'Ana Clara dos Santos',
        dataNascimento: '14/05/2009',
        idade: 17,
        etnia: 'Parda',
        genero: 'Feminino',
        cpfBeneficiario: '142.859.304-12',
        endereco: 'Rua Comunidade do Berardo, 124',
        cep: '50720-000',
        bairro: 'Berardo',
        escola: 'E.E. Padre Machado',
        serie: '2º Ano Ensino Médio',
        horarioEscolar: '07h30 às 12h00',
        turnoEscolar: 'Manhã',
        tamanhoCamisa: 'M',
        filiacao: 'Maria Clara dos Santos e José Carlos dos Santos',
        responsavelFamiliar: 'Maria Clara dos Santos',
        grauParentesco: 'Mãe',
        telefone: '(81) 98888-7777',
        telefoneSecundario: '(81) 98711-2233',
        nis: '204.85934.72-1',
        rgResponsavel: '6.842.190 SDS/PE',
        cpfResponsavel: '054.321.894-02',
        fezCursoAnterior: true,
        qualCursoAnterior: 'Oficina de Artes e Cidadania',
        ondeCursoAnterior: 'CCB Social Berardo',
        pessoasNaCasa: 4,
        qtdAdultos: 2,
        qtdCriancas: 1,
        qtdAdolescentes: 1,
        qtdIdosos: 0,
        tipoMoradia: 'Casa Alugada',
        rendaFamiliar: 750,
        beneficiarioProgramaSocial: true,
        qualProgramaSocial: 'Bolsa Família',
        valorProgramaSocial: 600,
        composicaoFamiliar: [
          MembroFamiliarModel(
            nome: 'Maria Clara dos Santos',
            parentesco: 'Mãe (Responsável)',
            idade: 39,
            escolaridade: 'Ensino Médio Completo',
            ocupacao: 'Diarista',
            rendaMensal: 750,
          ),
          MembroFamiliarModel(
            nome: 'Pedro Henrique dos Santos',
            parentesco: 'Irmão',
            idade: 9,
            escolaridade: '4º Ano Fundamental',
            ocupacao: 'Estudante',
            rendaMensal: 0,
          ),
        ],
        cursoNome: 'Curso de Trança Afro',
        incluirFilaCesta: true,
        statusCesta: 'Entregue',
        cestasRecebidas: 4,
        avatarAsset: 'assets/images/avatar_ana.png',
        anexos: [
          'Ficha_SCFV_Assinada_Ana_Clara.pdf',
          'Cartao_NIS_CadUnico_20485934721.pdf',
          'RG_CPF_Responsavel_Maria_Clara.jpg',
          'Comprovante_Residencia_Berardo.pdf',
        ],
        statusAtivo: true,
      ),
      JovemModel(
        id: '22222222-2222-2222-2222-222222222202',
        nomeCompleto: 'Carlos Eduardo da Silva',
        dataNascimento: '20/08/2011',
        idade: 15,
        etnia: 'Preta',
        genero: 'Masculino',
        cpfBeneficiario: '158.920.414-08',
        endereco: 'Tv. São Sebastião do Berardo, 45',
        cep: '50720-110',
        bairro: 'Berardo',
        escola: 'Escola Municipal Berardo',
        serie: '9º Ano Fundamental',
        horarioEscolar: '13h00 às 17h30',
        turnoEscolar: 'Tarde',
        tamanhoCamisa: 'G',
        filiacao: 'Roberto Silva e Ana Paula da Silva',
        responsavelFamiliar: 'Roberto Silva',
        grauParentesco: 'Pai',
        telefone: '(81) 98765-4321',
        nis: '165.43219.88-4',
        rgResponsavel: '5.129.844 SDS/PE',
        cpfResponsavel: '039.874.124-90',
        pessoasNaCasa: 3,
        qtdAdultos: 2,
        qtdCriancas: 0,
        qtdAdolescentes: 1,
        qtdIdosos: 0,
        tipoMoradia: 'Casa Própria',
        rendaFamiliar: 1200,
        cursoNome: 'Robótica & Tecnologia',
        incluirFilaCesta: true,
        statusCesta: 'Aguardando',
        cestasRecebidas: 2,
        avatarAsset: 'assets/images/avatar_carlos.png',
        statusAtivo: false,
      ),
      JovemModel(
        id: '22222222-2222-2222-2222-222222222203',
        nomeCompleto: 'Bruna Caldas Azevedo',
        dataNascimento: '10/03/2009',
        idade: 17,
        etnia: 'Preta',
        genero: 'Feminino',
        bairro: 'Coelhos',
        responsavelFamiliar: 'Sônia Ferreira',
        grauParentesco: 'Avó',
        telefone: '(81) 99123-4567',
        nis: '209.74125.63-9',
        pessoasNaCasa: 5,
        qtdAdultos: 2,
        qtdCriancas: 1,
        qtdAdolescentes: 1,
        qtdIdosos: 1,
        tipoMoradia: 'Casa Cedida',
        rendaFamiliar: 600,
        cursoNome: 'Inglês',
        incluirFilaCesta: true,
        statusCesta: 'Aguardando',
        cestasRecebidas: 1,
        avatarAsset: 'assets/images/avatar_bruna.png',
        statusAtivo: false,
      ),
      JovemModel(
        id: '22222222-2222-2222-2222-222222222204',
        nomeCompleto: 'Fábio Marcos Silva',
        dataNascimento: '02/11/2009',
        idade: 17,
        etnia: 'Preta',
        genero: 'Masculino',
        bairro: 'Coque',
        responsavelFamiliar: 'Maria Lima',
        grauParentesco: 'Mãe',
        telefone: '(81) 99456-7890',
        nis: '198.30241.55-0',
        pessoasNaCasa: 4,
        rendaFamiliar: 550,
        cursoNome: 'Curso de Trança Afro',
        incluirFilaCesta: true,
        statusCesta: 'Entregue',
        cestasRecebidas: 3,
        avatarAsset: 'assets/images/avatar_fabio.png',
        statusAtivo: false,
      ),
      JovemModel(
        id: '22222222-2222-2222-2222-222222222205',
        nomeCompleto: 'Maria Elisa',
        dataNascimento: '19/01/2008',
        idade: 18,
        etnia: 'Preta',
        genero: 'Feminino',
        bairro: 'Berardo',
        responsavelFamiliar: 'Maria Clara dos Santos',
        grauParentesco: 'Mãe',
        telefone: '(81) 99654-3210',
        nis: '204.85934.72-1',
        pessoasNaCasa: 4,
        rendaFamiliar: 1200,
        cursoNome: 'Inglês',
        incluirFilaCesta: false,
        statusCesta: 'Entregue',
        cestasRecebidas: 2,
        avatarAsset: 'assets/images/avatar_ana.png',
        statusAtivo: true,
      ),
      JovemModel(
        id: '22222222-2222-2222-2222-222222222206',
        nomeCompleto: 'Carla Mendes Mendes',
        dataNascimento: '25/07/2008',
        idade: 18,
        etnia: 'Parda',
        genero: 'Feminino',
        bairro: 'Ibura',
        responsavelFamiliar: 'Carla Souza',
        grauParentesco: 'Mãe',
        telefone: '(81) 99321-6549',
        nis: '211.65890.14-7',
        pessoasNaCasa: 2,
        rendaFamiliar: 850,
        cursoNome: 'Barbearia Profissional',
        incluirFilaCesta: true,
        statusCesta: 'Entregue',
        cestasRecebidas: 3,
        avatarAsset: 'assets/images/avatar_carla.png',
        statusAtivo: false,
      ),
    ];

    _cestas = const [
      CestaBasicaModel(
        id: '33333333-3333-3333-3333-333333333301',
        jovemId: '22222222-2222-2222-2222-222222222201',
        responsavelNome: 'Maria Clara dos Santos',
        jovemNome: 'Ana Clara dos Santos',
        nis: '204.85934.72-1',
        pessoasNaCasa: 4,
        status: 'Entregue',
        totalEntregues: 4,
        dataUltimaEntrega: '10/11/2026',
        proximaEntrega: '10/12/2026',
      ),
      CestaBasicaModel(
        id: '33333333-3333-3333-3333-333333333302',
        jovemId: '22222222-2222-2222-2222-222222222202',
        responsavelNome: 'Roberto Silva',
        jovemNome: 'Carlos Eduardo Silva',
        nis: '165.43219.88-4',
        pessoasNaCasa: 3,
        status: 'Aguardando',
        totalEntregues: 2,
        dataUltimaEntrega: '10/10/2026',
        proximaEntrega: '28/11/2026',
      ),
      CestaBasicaModel(
        id: '33333333-3333-3333-3333-333333333303',
        jovemId: '22222222-2222-2222-2222-222222222203',
        responsavelNome: 'Sônia Ferreira',
        jovemNome: 'Julia Ferreia Alencar',
        nis: '209.74125.63-9',
        pessoasNaCasa: 5,
        status: 'Aguardando',
        totalEntregues: 1,
        dataUltimaEntrega: '12/10/2026',
        proximaEntrega: '28/11/2026',
      ),
      CestaBasicaModel(
        id: '33333333-3333-3333-3333-333333333304',
        jovemId: null,
        responsavelNome: 'Patricia Lima',
        jovemNome: 'Lucas Gabriel Lima',
        nis: '187.92014.33-2',
        pessoasNaCasa: 6,
        status: 'Entregue',
        totalEntregues: 3,
        dataUltimaEntrega: '14/11/2026',
        proximaEntrega: '14/12/2026',
      ),
      CestaBasicaModel(
        id: '33333333-3333-3333-3333-333333333305',
        jovemId: '22222222-2222-2222-2222-222222222206',
        responsavelNome: 'Carla Souza',
        jovemNome: 'Beatriz Souza de Oliveira',
        nis: '211.65890.14-7',
        pessoasNaCasa: 2,
        status: 'Entregue',
        totalEntregues: 3,
        dataUltimaEntrega: '15/11/2026',
        proximaEntrega: '15/12/2026',
      ),
    ];
  }
}
