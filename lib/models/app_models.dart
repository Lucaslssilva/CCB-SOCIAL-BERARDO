class CursoModel {
  final String id;
  final String nome;
  final String nomeCurto;
  final String professor;
  final String sobre;
  final String diasAulas;
  final String horario;
  final String cargaHoraria;
  final int totalVagas;
  final String dataInicio;
  final String localAulas;
  final String icone; // 'magic', 'robot', 'language', 'store', 'cut'
  final int alunosMatriculados;

  const CursoModel({
    required this.id,
    required this.nome,
    required this.nomeCurto,
    required this.professor,
    this.sobre =
        'Aprenda técnicas de tranças afro, cuidados com o cabelo e práticas para iniciar sua atuação profissional.',
    this.diasAulas = 'Terças e quintas-feiras',
    this.horario = '14h às 16h',
    this.cargaHoraria = '40 horas',
    this.totalVagas = 20,
    this.dataInicio = '10/08/2026',
    this.localAulas = 'CCB Social Berardo',
    required this.icone,
    required this.alunosMatriculados,
  });

  int get vagasDisponiveis => (totalVagas - alunosMatriculados) > 0
      ? (totalVagas - alunosMatriculados)
      : 0;

  String get professorSemPrefixo =>
      professor.replaceFirst(RegExp(r'^Prof\.?\s*', caseSensitive: false), '');

  CursoModel copyWith({
    String? id,
    String? nome,
    String? nomeCurto,
    String? professor,
    String? sobre,
    String? diasAulas,
    String? horario,
    String? cargaHoraria,
    int? totalVagas,
    String? dataInicio,
    String? localAulas,
    String? icone,
    int? alunosMatriculados,
  }) {
    return CursoModel(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      nomeCurto: nomeCurto ?? this.nomeCurto,
      professor: professor ?? this.professor,
      sobre: sobre ?? this.sobre,
      diasAulas: diasAulas ?? this.diasAulas,
      horario: horario ?? this.horario,
      cargaHoraria: cargaHoraria ?? this.cargaHoraria,
      totalVagas: totalVagas ?? this.totalVagas,
      dataInicio: dataInicio ?? this.dataInicio,
      localAulas: localAulas ?? this.localAulas,
      icone: icone ?? this.icone,
      alunosMatriculados: alunosMatriculados ?? this.alunosMatriculados,
    );
  }

  factory CursoModel.fromMap(Map<String, dynamic> map) {
    return CursoModel(
      id: map['id']?.toString() ?? '',
      nome: map['nome']?.toString() ?? '',
      nomeCurto: map['nome_curto']?.toString() ?? map['nome']?.toString() ?? '',
      professor: map['professor']?.toString() ?? '',
      sobre: map['sobre']?.toString() ??
          'Aprenda técnicas de tranças afro, cuidados com o cabelo e práticas para iniciar sua atuação profissional.',
      diasAulas: map['dias_aulas']?.toString() ?? 'Terças e quintas-feiras',
      horario: map['horario']?.toString() ?? '14h às 16h',
      cargaHoraria: map['carga_horaria']?.toString() ?? '40 horas',
      totalVagas: (map['total_vagas'] is int)
          ? map['total_vagas'] as int
          : int.tryParse(map['total_vagas']?.toString() ?? '20') ?? 20,
      dataInicio: map['data_inicio']?.toString() ?? '10/08/2026',
      localAulas: map['local_aulas']?.toString() ?? 'CCB Social Berardo',
      icone: map['icone']?.toString() ?? 'magic',
      alunosMatriculados: (map['alunos_matriculados'] is int)
          ? map['alunos_matriculados'] as int
          : int.tryParse(map['alunos_matriculados']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'nome_curto': nomeCurto,
      'professor': professor,
      'sobre': sobre,
      'dias_aulas': diasAulas,
      'horario': horario,
      'carga_horaria': cargaHoraria,
      'total_vagas': totalVagas,
      'data_inicio': dataInicio,
      'local_aulas': localAulas,
      'icone': icone,
      'alunos_matriculados': alunosMatriculados,
    };
  }
}

/// Membro da composição familiar da Ficha Socioeconômica SCFV
class MembroFamiliarModel {
  final String nome;
  final String parentesco;
  final int idade;
  final String escolaridade;
  final String ocupacao;
  final double rendaMensal;

  const MembroFamiliarModel({
    required this.nome,
    required this.parentesco,
    required this.idade,
    required this.escolaridade,
    required this.ocupacao,
    required this.rendaMensal,
  });

  factory MembroFamiliarModel.fromMap(Map<String, dynamic> map) {
    return MembroFamiliarModel(
      nome: map['nome']?.toString() ?? '',
      parentesco: map['parentesco']?.toString() ?? 'Familiar',
      idade: int.tryParse(map['idade']?.toString() ?? '30') ?? 30,
      escolaridade: map['escolaridade']?.toString() ?? 'Ensino Médio',
      ocupacao: map['ocupacao']?.toString() ?? 'Autônomo(a)',
      rendaMensal:
          double.tryParse(map['renda_mensal']?.toString() ?? '0') ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() => {
        'nome': nome,
        'parentesco': parentesco,
        'idade': idade,
        'escolaridade': escolaridade,
        'ocupacao': ocupacao,
        'renda_mensal': rendaMensal,
      };
}

/// Modelo completo do Jovem (Figma CadÚnico Social + Ficha Socioeconômica SCFV)
class JovemModel {
  final String id;
  final String nomeCompleto;
  final String dataNascimento;
  final int idade;
  final String etnia; // Cor/Raça
  final String genero;
  final String cpfBeneficiario;
  final String endereco;
  final String cep;
  final String bairro;

  // Escolaridade e camisa (Ficha SCFV)
  final String escola;
  final String serie;
  final String horarioEscolar;
  final String turnoEscolar;
  final String tamanhoCamisa;

  // Filiação, Responsável e Documentos (NIS, RG, CPF)
  final String filiacao;
  final String responsavelFamiliar;
  final String grauParentesco;
  final String telefone;
  final String telefoneSecundario;
  final String nis;
  final String rgResponsavel;
  final String cpfResponsavel;

  // Saúde e Projetos Sociais (Ficha SCFV)
  final bool fezCursoAnterior;
  final String qualCursoAnterior;
  final String ondeCursoAnterior;
  final bool problemaSaude;
  final String qualProblemaSaude;
  final bool possuiDeficiencia;
  final String qualDeficiencia;
  final bool usoMedicacaoControlada;
  final String qualMedicacao;
  final bool acompanhamentoMedico;
  final String qualAcompanhamento;

  // Composição Familiar & Moradia
  final int pessoasNaCasa;
  final int qtdAdultos;
  final int qtdCriancas;
  final int qtdAdolescentes;
  final int qtdIdosos;
  final String tipoMoradia; // 'Casa Própria', 'Casa Alugada', 'Casa Cedida'
  final double rendaFamiliar;
  final bool beneficiarioProgramaSocial;
  final String qualProgramaSocial;
  final double valorProgramaSocial;
  final List<MembroFamiliarModel> composicaoFamiliar;
  final String observacoes;
  final bool autorizaUsoImagem;

  // Cursos, Cestas Básicas (Contagem), Foto de Perfil & Anexos
  final String cursoNome;
  final bool incluirFilaCesta;
  final String statusCesta; // 'Entregue' ou 'Aguardando'
  final int cestasRecebidas;
  final String avatarAsset;
  final List<String> anexos;
  final bool statusAtivo;

  const JovemModel({
    required this.id,
    required this.nomeCompleto,
    required this.dataNascimento,
    required this.idade,
    required this.etnia,
    required this.genero,
    this.cpfBeneficiario = '142.859.304-12',
    this.endereco = 'Rua da Comunidade Berardo, 124',
    this.cep = '50720-000',
    required this.bairro,
    this.escola = 'Escola Estadual Berardo',
    this.serie = '2º Ano Ensino Médio',
    this.horarioEscolar = '07h30 às 12h00',
    this.turnoEscolar = 'Manhã',
    this.tamanhoCamisa = 'M',
    this.filiacao = 'Maria Clara dos Santos',
    required this.responsavelFamiliar,
    this.grauParentesco = 'Mãe',
    required this.telefone,
    this.telefoneSecundario = '(81) 98611-2233',
    this.nis = '204.85934.72-1',
    this.rgResponsavel = '8.452.910 SDS/PE',
    this.cpfResponsavel = '084.512.964-77',
    this.fezCursoAnterior = false,
    this.qualCursoAnterior = '',
    this.ondeCursoAnterior = '',
    this.problemaSaude = false,
    this.qualProblemaSaude = '',
    this.possuiDeficiencia = false,
    this.qualDeficiencia = '',
    this.usoMedicacaoControlada = false,
    this.qualMedicacao = '',
    this.acompanhamentoMedico = false,
    this.qualAcompanhamento = '',
    required this.pessoasNaCasa,
    this.qtdAdultos = 2,
    this.qtdCriancas = 1,
    this.qtdAdolescentes = 1,
    this.qtdIdosos = 0,
    this.tipoMoradia = 'Casa Alugada',
    required this.rendaFamiliar,
    this.beneficiarioProgramaSocial = true,
    this.qualProgramaSocial = 'Bolsa Família',
    this.valorProgramaSocial = 600,
    this.composicaoFamiliar = const [],
    this.observacoes = 'Família acompanhada pelo SCFV da unidade CCB Social Berardo.',
    this.autorizaUsoImagem = true,
    required this.cursoNome,
    required this.incluirFilaCesta,
    required this.statusCesta,
    this.cestasRecebidas = 3,
    required this.avatarAsset,
    this.anexos = const [
      'RG_CPF_Responsavel.pdf',
      'Folha_Resumo_CadUnico_NIS.pdf',
      'Comprovante_Residencia_Berardo.jpg',
    ],
    this.statusAtivo = true,
  });

  String get cursoTagCurta {
    final lower = cursoNome.toLowerCase();
    if (lower.contains('trança')) return 'Trança afro';
    if (lower.contains('robótica')) return 'Robótica';
    if (lower.contains('inglês')) return 'Inglês';
    if (lower.contains('barbearia')) return 'Barbearia';
    if (lower.contains('mercado')) return 'Mercado';
    return cursoNome;
  }

  String get rendaFormatada => 'R\$ ${rendaFamiliar.toInt()}';

  JovemModel copyWith({
    String? id,
    String? nomeCompleto,
    String? dataNascimento,
    int? idade,
    String? etnia,
    String? genero,
    String? cpfBeneficiario,
    String? endereco,
    String? cep,
    String? bairro,
    String? escola,
    String? serie,
    String? horarioEscolar,
    String? turnoEscolar,
    String? tamanhoCamisa,
    String? filiacao,
    String? responsavelFamiliar,
    String? grauParentesco,
    String? telefone,
    String? telefoneSecundario,
    String? nis,
    String? rgResponsavel,
    String? cpfResponsavel,
    bool? fezCursoAnterior,
    String? qualCursoAnterior,
    String? ondeCursoAnterior,
    bool? problemaSaude,
    String? qualProblemaSaude,
    bool? possuiDeficiencia,
    String? qualDeficiencia,
    bool? usoMedicacaoControlada,
    String? qualMedicacao,
    bool? acompanhamentoMedico,
    String? qualAcompanhamento,
    int? pessoasNaCasa,
    int? qtdAdultos,
    int? qtdCriancas,
    int? qtdAdolescentes,
    int? qtdIdosos,
    String? tipoMoradia,
    double? rendaFamiliar,
    bool? beneficiarioProgramaSocial,
    String? qualProgramaSocial,
    double? valorProgramaSocial,
    List<MembroFamiliarModel>? composicaoFamiliar,
    String? observacoes,
    bool? autorizaUsoImagem,
    String? cursoNome,
    bool? incluirFilaCesta,
    String? statusCesta,
    int? cestasRecebidas,
    String? avatarAsset,
    List<String>? anexos,
    bool? statusAtivo,
  }) {
    return JovemModel(
      id: id ?? this.id,
      nomeCompleto: nomeCompleto ?? this.nomeCompleto,
      dataNascimento: dataNascimento ?? this.dataNascimento,
      idade: idade ?? this.idade,
      etnia: etnia ?? this.etnia,
      genero: genero ?? this.genero,
      cpfBeneficiario: cpfBeneficiario ?? this.cpfBeneficiario,
      endereco: endereco ?? this.endereco,
      cep: cep ?? this.cep,
      bairro: bairro ?? this.bairro,
      escola: escola ?? this.escola,
      serie: serie ?? this.serie,
      horarioEscolar: horarioEscolar ?? this.horarioEscolar,
      turnoEscolar: turnoEscolar ?? this.turnoEscolar,
      tamanhoCamisa: tamanhoCamisa ?? this.tamanhoCamisa,
      filiacao: filiacao ?? this.filiacao,
      responsavelFamiliar: responsavelFamiliar ?? this.responsavelFamiliar,
      grauParentesco: grauParentesco ?? this.grauParentesco,
      telefone: telefone ?? this.telefone,
      telefoneSecundario: telefoneSecundario ?? this.telefoneSecundario,
      nis: nis ?? this.nis,
      rgResponsavel: rgResponsavel ?? this.rgResponsavel,
      cpfResponsavel: cpfResponsavel ?? this.cpfResponsavel,
      fezCursoAnterior: fezCursoAnterior ?? this.fezCursoAnterior,
      qualCursoAnterior: qualCursoAnterior ?? this.qualCursoAnterior,
      ondeCursoAnterior: ondeCursoAnterior ?? this.ondeCursoAnterior,
      problemaSaude: problemaSaude ?? this.problemaSaude,
      qualProblemaSaude: qualProblemaSaude ?? this.qualProblemaSaude,
      possuiDeficiencia: possuiDeficiencia ?? this.possuiDeficiencia,
      qualDeficiencia: qualDeficiencia ?? this.qualDeficiencia,
      usoMedicacaoControlada:
          usoMedicacaoControlada ?? this.usoMedicacaoControlada,
      qualMedicacao: qualMedicacao ?? this.qualMedicacao,
      acompanhamentoMedico: acompanhamentoMedico ?? this.acompanhamentoMedico,
      qualAcompanhamento: qualAcompanhamento ?? this.qualAcompanhamento,
      pessoasNaCasa: pessoasNaCasa ?? this.pessoasNaCasa,
      qtdAdultos: qtdAdultos ?? this.qtdAdultos,
      qtdCriancas: qtdCriancas ?? this.qtdCriancas,
      qtdAdolescentes: qtdAdolescentes ?? this.qtdAdolescentes,
      qtdIdosos: qtdIdosos ?? this.qtdIdosos,
      tipoMoradia: tipoMoradia ?? this.tipoMoradia,
      rendaFamiliar: rendaFamiliar ?? this.rendaFamiliar,
      beneficiarioProgramaSocial:
          beneficiarioProgramaSocial ?? this.beneficiarioProgramaSocial,
      qualProgramaSocial: qualProgramaSocial ?? this.qualProgramaSocial,
      valorProgramaSocial: valorProgramaSocial ?? this.valorProgramaSocial,
      composicaoFamiliar: composicaoFamiliar ?? this.composicaoFamiliar,
      observacoes: observacoes ?? this.observacoes,
      autorizaUsoImagem: autorizaUsoImagem ?? this.autorizaUsoImagem,
      cursoNome: cursoNome ?? this.cursoNome,
      incluirFilaCesta: incluirFilaCesta ?? this.incluirFilaCesta,
      statusCesta: statusCesta ?? this.statusCesta,
      cestasRecebidas: cestasRecebidas ?? this.cestasRecebidas,
      avatarAsset: avatarAsset ?? this.avatarAsset,
      anexos: anexos ?? this.anexos,
      statusAtivo: statusAtivo ?? this.statusAtivo,
    );
  }

  factory JovemModel.fromMap(Map<String, dynamic> map) {
    final anexosRaw = map['anexos'];
    List<String> anexosParsed = [
      'RG_CPF_Responsavel.pdf',
      'Folha_Resumo_CadUnico_NIS.pdf',
      'Comprovante_Residencia_Berardo.jpg',
    ];
    if (anexosRaw is List) {
      anexosParsed = anexosRaw.map((e) => e.toString()).toList();
    }

    final compRaw = map['composicao_familiar_json'];
    List<MembroFamiliarModel> compParsed = [];
    if (compRaw is List) {
      compParsed = compRaw
          .map((e) => MembroFamiliarModel.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    }

    return JovemModel(
      id: map['id']?.toString() ?? '',
      nomeCompleto: map['nome_completo']?.toString() ?? '',
      dataNascimento: map['data_nascimento']?.toString() ?? '14/05/2009',
      idade: (map['idade'] is int)
          ? map['idade'] as int
          : int.tryParse(map['idade']?.toString() ?? '17') ?? 17,
      etnia: map['etnia']?.toString() ?? 'Parda',
      genero: map['genero']?.toString() ?? 'Feminino',
      cpfBeneficiario:
          map['cpf_beneficiario']?.toString() ?? '142.859.304-12',
      endereco:
          map['endereco']?.toString() ?? 'Rua da Comunidade Berardo, 124',
      cep: map['cep']?.toString() ?? '50720-000',
      bairro: map['bairro']?.toString() ?? 'Berardo',
      escola: map['escola']?.toString() ?? 'Escola Estadual Berardo',
      serie: map['serie']?.toString() ?? '2º Ano Ensino Médio',
      horarioEscolar: map['horario_escolar']?.toString() ?? '07h30 às 12h00',
      turnoEscolar: map['turno_escolar']?.toString() ?? 'Manhã',
      tamanhoCamisa: map['tamanho_camisa']?.toString() ?? 'M',
      filiacao: map['filiacao']?.toString() ??
          map['responsavel_familiar']?.toString() ??
          '',
      responsavelFamiliar: map['responsavel_familiar']?.toString() ?? '',
      grauParentesco: map['grau_parentesco']?.toString() ?? 'Mãe',
      telefone: map['telefone']?.toString() ?? '(81) 98888-7777',
      telefoneSecundario:
          map['telefone_secundario']?.toString() ?? '(81) 98611-2233',
      nis: map['nis']?.toString() ?? '204.85934.72-1',
      rgResponsavel: map['rg_responsavel']?.toString() ?? '8.452.910 SDS/PE',
      cpfResponsavel: map['cpf_responsavel']?.toString() ?? '084.512.964-77',
      fezCursoAnterior: map['fez_curso_anterior'] == true,
      qualCursoAnterior: map['qual_curso_anterior']?.toString() ?? '',
      ondeCursoAnterior: map['onde_curso_anterior']?.toString() ?? '',
      problemaSaude: map['problema_saude'] == true,
      qualProblemaSaude: map['qual_problema_saude']?.toString() ?? '',
      possuiDeficiencia: map['possui_deficiencia'] == true,
      qualDeficiencia: map['qual_deficiencia']?.toString() ?? '',
      usoMedicacaoControlada: map['uso_medicacao_controlada'] == true,
      qualMedicacao: map['qual_medicacao']?.toString() ?? '',
      acompanhamentoMedico: map['acompanhamento_medico'] == true,
      qualAcompanhamento: map['qual_acompanhamento']?.toString() ?? '',
      pessoasNaCasa: (map['pessoas_na_casa'] is int)
          ? map['pessoas_na_casa'] as int
          : int.tryParse(map['pessoas_na_casa']?.toString() ?? '4') ?? 4,
      qtdAdultos: int.tryParse(map['qtd_adultos']?.toString() ?? '2') ?? 2,
      qtdCriancas: int.tryParse(map['qtd_criancas']?.toString() ?? '1') ?? 1,
      qtdAdolescentes:
          int.tryParse(map['qtd_adolescentes']?.toString() ?? '1') ?? 1,
      qtdIdosos: int.tryParse(map['qtd_idosos']?.toString() ?? '0') ?? 0,
      tipoMoradia: map['tipo_moradia']?.toString() ?? 'Casa Alugada',
      rendaFamiliar: (map['renda_familiar'] is num)
          ? (map['renda_familiar'] as num).toDouble()
          : double.tryParse(map['renda_familiar']?.toString() ?? '750') ?? 750,
      beneficiarioProgramaSocial:
          map['beneficiario_programa_social'] == null
              ? true
              : (map['beneficiario_programa_social'] == true),
      qualProgramaSocial:
          map['qual_programa_social']?.toString() ?? 'Bolsa Família',
      valorProgramaSocial:
          double.tryParse(map['valor_programa_social']?.toString() ?? '600') ??
              600,
      composicaoFamiliar: compParsed,
      observacoes: map['observacoes']?.toString() ??
          'Família acompanhada pelo SCFV da unidade CCB Social Berardo.',
      autorizaUsoImagem: map['autoriza_uso_imagem'] == null
          ? true
          : (map['autoriza_uso_imagem'] == true),
      cursoNome: map['curso_nome']?.toString() ?? 'Curso de Trança Afro',
      incluirFilaCesta: map['incluir_fila_cesta'] == null
          ? true
          : (map['incluir_fila_cesta'] == true),
      statusCesta: map['status_cesta']?.toString() ?? 'Entregue',
      cestasRecebidas: (map['cestas_recebidas'] is int)
          ? map['cestas_recebidas'] as int
          : int.tryParse(map['cestas_recebidas']?.toString() ?? '3') ?? 3,
      avatarAsset:
          map['avatar_asset']?.toString() ?? 'assets/images/avatar_ana.png',
      anexos: anexosParsed,
      statusAtivo:
          map['status_ativo'] == null ? true : (map['status_ativo'] == true),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome_completo': nomeCompleto,
      'data_nascimento': dataNascimento,
      'idade': idade,
      'etnia': etnia,
      'genero': genero,
      'cpf_beneficiario': cpfBeneficiario,
      'endereco': endereco,
      'cep': cep,
      'bairro': bairro,
      'escola': escola,
      'serie': serie,
      'horario_escolar': horarioEscolar,
      'turno_escolar': turnoEscolar,
      'tamanho_camisa': tamanhoCamisa,
      'filiacao': filiacao,
      'responsavel_familiar': responsavelFamiliar,
      'grau_parentesco': grauParentesco,
      'telefone': telefone,
      'telefone_secundario': telefoneSecundario,
      'nis': nis,
      'rg_responsavel': rgResponsavel,
      'cpf_responsavel': cpfResponsavel,
      'fez_curso_anterior': fezCursoAnterior,
      'qual_curso_anterior': qualCursoAnterior,
      'onde_curso_anterior': ondeCursoAnterior,
      'problema_saude': problemaSaude,
      'qual_problema_saude': qualProblemaSaude,
      'possui_deficiencia': possuiDeficiencia,
      'qual_deficiencia': qualDeficiencia,
      'uso_medicacao_controlada': usoMedicacaoControlada,
      'qual_medicacao': qualMedicacao,
      'acompanhamento_medico': acompanhamentoMedico,
      'qual_acompanhamento': qualAcompanhamento,
      'pessoas_na_casa': pessoasNaCasa,
      'qtd_adultos': qtdAdultos,
      'qtd_criancas': qtdCriancas,
      'qtd_adolescentes': qtdAdolescentes,
      'qtd_idosos': qtdIdosos,
      'tipo_moradia': tipoMoradia,
      'renda_familiar': rendaFamiliar,
      'beneficiario_programa_social': beneficiarioProgramaSocial,
      'qual_programa_social': qualProgramaSocial,
      'valor_programa_social': valorProgramaSocial,
      'composicao_familiar_json':
          composicaoFamiliar.map((e) => e.toMap()).toList(),
      'observacoes': observacoes,
      'autoriza_uso_imagem': autorizaUsoImagem,
      'curso_nome': cursoNome,
      'incluir_fila_cesta': incluirFilaCesta,
      'status_cesta': statusCesta,
      'cestas_recebidas': cestasRecebidas,
      'avatar_asset': avatarAsset,
      'anexos': anexos,
      'status_ativo': statusAtivo,
    };
  }
}

class CestaBasicaModel {
  final String id;
  final String? jovemId;
  final String responsavelNome;
  final String jovemNome;
  final String nis;
  final int pessoasNaCasa;
  final String status; // 'Entregue' ou 'Aguardando'
  final int totalEntregues; // Contagem de cestas entregues à família
  final String dataUltimaEntrega;
  final String proximaEntrega;
  final String localRetirada;
  final String observacoes;

  const CestaBasicaModel({
    required this.id,
    this.jovemId,
    required this.responsavelNome,
    required this.jovemNome,
    this.nis = '204.85934.72-1',
    required this.pessoasNaCasa,
    required this.status,
    this.totalEntregues = 3,
    this.dataUltimaEntrega = '10/11/2026',
    this.proximaEntrega = '10/12/2026',
    this.localRetirada = 'CCB Social Berardo',
    this.observacoes = 'Cesta básica padrão + kit higiene familiar.',
  });

  bool get isEntregue => status.toLowerCase() == 'entregue';

  CestaBasicaModel copyWith({
    String? id,
    String? jovemId,
    String? responsavelNome,
    String? jovemNome,
    String? nis,
    int? pessoasNaCasa,
    String? status,
    int? totalEntregues,
    String? dataUltimaEntrega,
    String? proximaEntrega,
    String? localRetirada,
    String? observacoes,
  }) {
    return CestaBasicaModel(
      id: id ?? this.id,
      jovemId: jovemId ?? this.jovemId,
      responsavelNome: responsavelNome ?? this.responsavelNome,
      jovemNome: jovemNome ?? this.jovemNome,
      nis: nis ?? this.nis,
      pessoasNaCasa: pessoasNaCasa ?? this.pessoasNaCasa,
      status: status ?? this.status,
      totalEntregues: totalEntregues ?? this.totalEntregues,
      dataUltimaEntrega: dataUltimaEntrega ?? this.dataUltimaEntrega,
      proximaEntrega: proximaEntrega ?? this.proximaEntrega,
      localRetirada: localRetirada ?? this.localRetirada,
      observacoes: observacoes ?? this.observacoes,
    );
  }

  factory CestaBasicaModel.fromMap(Map<String, dynamic> map) {
    return CestaBasicaModel(
      id: map['id']?.toString() ?? '',
      jovemId: map['jovem_id']?.toString(),
      responsavelNome: map['responsavel_nome']?.toString() ?? '',
      jovemNome: map['jovem_nome']?.toString() ?? '',
      nis: map['nis']?.toString() ?? '204.85934.72-1',
      pessoasNaCasa: (map['pessoas_na_casa'] is int)
          ? map['pessoas_na_casa'] as int
          : int.tryParse(map['pessoas_na_casa']?.toString() ?? '4') ?? 4,
      status: map['status']?.toString() ?? 'Aguardando',
      totalEntregues: (map['total_entregues'] is int)
          ? map['total_entregues'] as int
          : int.tryParse(map['total_entregues']?.toString() ?? '3') ?? 3,
      dataUltimaEntrega:
          map['data_ultima_entrega']?.toString() ?? '10/11/2026',
      proximaEntrega: map['proxima_entrega']?.toString() ?? '10/12/2026',
      localRetirada: map['local_retirada']?.toString() ?? 'CCB Social Berardo',
      observacoes: map['observacoes']?.toString() ??
          'Cesta básica padrão + kit higiene familiar.',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'jovem_id': jovemId,
      'responsavel_nome': responsavelNome,
      'jovem_nome': jovemNome,
      'nis': nis,
      'pessoas_na_casa': pessoasNaCasa,
      'status': status,
      'total_entregues': totalEntregues,
      'data_ultima_entrega': dataUltimaEntrega,
      'proxima_entrega': proximaEntrega,
      'local_retirada': localRetirada,
      'observacoes': observacoes,
    };
  }
}
