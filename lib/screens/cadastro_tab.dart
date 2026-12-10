import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../models/app_models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/input_formatters.dart';
import '../widgets/ccb_common_widgets.dart';

/// Tela "Cadastro" (node 3:7 do Figma) + Ficha de Cadastro Socioeconômico (SCFV) completa!
/// Inclui:
/// - Foto de Perfil (com seletor de foto)
/// - 1. Dados do Jovem / Beneficiário (Nome, Data de Nascimento, Etnia/Cor, Gênero, CPF, Telefone, Endereço, CEP, Bairro, Escola, Série, Turno, Horário, Tamanho da Camisa)
/// - 2. Família, Responsável & Documentos (Filiação, Responsável, Parentesco, NIS, RG, CPF, Nº de Pessoas, Adultos/Crianças/Adolescentes/Idosos, Tipo de Moradia, Renda Familiar, Programa Social e Composição Familiar)
/// - 3. Saúde & Projetos Sociais (SCFV - Cursos anteriores, Problema de saúde, Deficiência/transtorno, Medicação controlada, Acompanhamento médico)
/// - 4. Cursos, Cestas Básicas (Contagem), Anexos de Documentos & Termo de Uso de Imagem
class CadastroTab extends StatefulWidget {
  final JovemModel? jovemParaEditar;

  const CadastroTab({
    super.key,
    this.jovemParaEditar,
  });

  @override
  State<CadastroTab> createState() => _CadastroTabState();
}

class _CadastroTabState extends State<CadastroTab> {
  // 1. Dados do Beneficiário
  final _nomeJovemCtrl = TextEditingController();
  final _dataNascCtrl = TextEditingController();
  final _cpfBeneficiarioCtrl = TextEditingController();
  final _telefoneCtrl = TextEditingController();
  final _telefone2Ctrl = TextEditingController();
  final _enderecoCtrl = TextEditingController();
  final _cepCtrl = TextEditingController();
  final _bairroCtrl = TextEditingController();

  // Escolaridade e Camisa (SCFV)
  final _escolaCtrl = TextEditingController();
  final _serieCtrl = TextEditingController();
  final _horarioEscolarCtrl = TextEditingController();
  String _turnoEscolar = 'Manhã';
  String _tamanhoCamisa = 'M';

  // 2. Família, Responsável & NIS
  final _filiacaoCtrl = TextEditingController();
  final _responsavelCtrl = TextEditingController();
  String _grauParentesco = 'Mãe';
  final _nisCtrl = TextEditingController();
  final _rgRespCtrl = TextEditingController();
  final _cpfRespCtrl = TextEditingController();

  // Composição Familiar & Moradia
  final _pessoasCasaCtrl = TextEditingController(text: '4');
  final _qtdAdultosCtrl = TextEditingController(text: '2');
  final _qtdCriancasCtrl = TextEditingController(text: '1');
  final _qtdAdolescentesCtrl = TextEditingController(text: '1');
  final _qtdIdososCtrl = TextEditingController(text: '0');
  String _tipoMoradia = 'Casa Alugada';
  final _rendaCtrl = TextEditingController();
  bool _beneficiarioProgSocial = true;
  final _qualProgSocialCtrl = TextEditingController(text: 'Bolsa Família');
  final _valorProgSocialCtrl = TextEditingController(text: '600');
  List<MembroFamiliarModel> _membrosFamilia = [];

  // 3. Saúde e Projetos Sociais (SCFV)
  bool _fezCursoAnterior = false;
  final _qualCursoAntCtrl = TextEditingController();
  final _ondeCursoAntCtrl = TextEditingController();
  bool _problemaSaude = false;
  final _qualProbSaudeCtrl = TextEditingController();
  bool _possuiDeficiencia = false;
  final _qualDeficienciaCtrl = TextEditingController();
  bool _usoMedicacao = false;
  final _qualMedicacaoCtrl = TextEditingController();
  bool _acompanhamentoMedico = false;
  final _qualAcompCtrl = TextEditingController();
  final _observacoesCtrl = TextEditingController();
  bool _autorizaImagem = true;

  // 4. Foto de Perfil, Anexos, Curso e Contagem de Cestas
  String _avatarSelecionado = 'default_avatar';
  final ImagePicker _imagePicker = ImagePicker();
  List<String> _anexos = [
    'RG_CPF_Responsavel.pdf',
    'Folha_Resumo_CadUnico_NIS.pdf',
    'Comprovante_Residencia.jpg',
  ];
  String _etnia = 'Parda';
  String _genero = 'Feminino';
  String _cursoSelecionado = 'Curso de Trança Afro';
  bool _incluirCesta = true;
  int _cestasRecebidas = 1;
  bool _salvando = false;

  static const List<String> _etnias = [
    'Parda',
    'Preta',
    'Branca',
    'Indígena',
    'Amarela',
  ];

  static const List<String> _generos = [
    'Feminino',
    'Masculino',
    'Não-binário',
    'Outro',
  ];

  static const List<String> _turnos = ['Manhã', 'Tarde', 'Noite', 'Integral'];
  static const List<String> _camisas = ['PP', 'P', 'M', 'G', 'GG', 'XG'];
  static const List<String> _parentescos = [
    'Mãe',
    'Pai',
    'Avó/Avô',
    'Tia/Tio',
    'Irmã/Irmão',
    'Responsável Legal',
  ];
  static const List<String> _moradias = [
    'Casa Própria',
    'Casa Alugada',
    'Casa Cedida',
  ];

  @override
  void initState() {
    super.initState();
    _preencherSeEdicao(widget.jovemParaEditar);
  }

  @override
  void didUpdateWidget(covariant CadastroTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.jovemParaEditar?.id != widget.jovemParaEditar?.id) {
      _preencherSeEdicao(widget.jovemParaEditar);
    }
  }

  void _preencherSeEdicao(JovemModel? j) {
    if (j != null) {
      _nomeJovemCtrl.text = j.nomeCompleto;
      _dataNascCtrl.text = j.dataNascimento;
      _cpfBeneficiarioCtrl.text = j.cpfBeneficiario;
      _etnia = _etnias.contains(j.etnia) ? j.etnia : 'Parda';
      _genero = _generos.contains(j.genero) ? j.genero : 'Feminino';
      _telefoneCtrl.text = j.telefone;
      _telefone2Ctrl.text = j.telefoneSecundario;
      _enderecoCtrl.text = j.endereco;
      _cepCtrl.text = j.cep;
      _bairroCtrl.text = j.bairro;
      _escolaCtrl.text = j.escola;
      _serieCtrl.text = j.serie;
      _horarioEscolarCtrl.text = j.horarioEscolar;
      _turnoEscolar =
          _turnos.contains(j.turnoEscolar) ? j.turnoEscolar : 'Manhã';
      _tamanhoCamisa =
          _camisas.contains(j.tamanhoCamisa) ? j.tamanhoCamisa : 'M';
      _filiacaoCtrl.text = j.filiacao;
      _responsavelCtrl.text = j.responsavelFamiliar;
      _grauParentesco = _parentescos.contains(j.grauParentesco)
          ? j.grauParentesco
          : 'Mãe';
      _nisCtrl.text = j.nis;
      _rgRespCtrl.text = j.rgResponsavel;
      _cpfRespCtrl.text = j.cpfResponsavel;
      _pessoasCasaCtrl.text = j.pessoasNaCasa.toString();
      _qtdAdultosCtrl.text = j.qtdAdultos.toString();
      _qtdCriancasCtrl.text = j.qtdCriancas.toString();
      _qtdAdolescentesCtrl.text = j.qtdAdolescentes.toString();
      _qtdIdososCtrl.text = j.qtdIdosos.toString();
      _tipoMoradia =
          _moradias.contains(j.tipoMoradia) ? j.tipoMoradia : 'Casa Alugada';
      _rendaCtrl.text = j.rendaFamiliar.toInt().toString();
      _beneficiarioProgSocial = j.beneficiarioProgramaSocial;
      _qualProgSocialCtrl.text = j.qualProgramaSocial;
      _valorProgSocialCtrl.text = j.valorProgramaSocial.toInt().toString();
      _membrosFamilia = List<MembroFamiliarModel>.from(j.composicaoFamiliar);
      _fezCursoAnterior = j.fezCursoAnterior;
      _qualCursoAntCtrl.text = j.qualCursoAnterior;
      _ondeCursoAntCtrl.text = j.ondeCursoAnterior;
      _problemaSaude = j.problemaSaude;
      _qualProbSaudeCtrl.text = j.qualProblemaSaude;
      _possuiDeficiencia = j.possuiDeficiencia;
      _qualDeficienciaCtrl.text = j.qualDeficiencia;
      _usoMedicacao = j.usoMedicacaoControlada;
      _qualMedicacaoCtrl.text = j.qualMedicacao;
      _acompanhamentoMedico = j.acompanhamentoMedico;
      _qualAcompCtrl.text = j.qualAcompanhamento;
      _observacoesCtrl.text = j.observacoes;
      _autorizaImagem = j.autorizaUsoImagem;
      _cursoSelecionado = j.cursoNome;
      _incluirCesta = j.incluirFilaCesta;
      _cestasRecebidas = j.cestasRecebidas;
      _avatarSelecionado = j.avatarAsset;
      _anexos = List<String>.from(j.anexos);
    } else {
      _nomeJovemCtrl.clear();
      _dataNascCtrl.clear();
      _cpfBeneficiarioCtrl.clear();
      _telefoneCtrl.clear();
      _telefone2Ctrl.clear();
      _enderecoCtrl.clear();
      _cepCtrl.clear();
      _bairroCtrl.clear();
      _escolaCtrl.clear();
      _serieCtrl.clear();
      _horarioEscolarCtrl.clear();
      _filiacaoCtrl.clear();
      _responsavelCtrl.clear();
      _nisCtrl.clear();
      _rgRespCtrl.clear();
      _cpfRespCtrl.clear();
      _pessoasCasaCtrl.text = '4';
      _qtdAdultosCtrl.text = '2';
      _qtdCriancasCtrl.text = '1';
      _qtdAdolescentesCtrl.text = '1';
      _qtdIdososCtrl.text = '0';
      _rendaCtrl.clear();
      _observacoesCtrl.clear();
      _etnia = 'Parda';
      _genero = 'Feminino';
      _cursoSelecionado = 'Curso de Trança Afro';
      _incluirCesta = true;
      _cestasRecebidas = 1;
      _avatarSelecionado = 'default_avatar';
      _anexos = [
        'RG_CPF_Responsavel.pdf',
        'Folha_Resumo_CadUnico_NIS.pdf',
      ];
      _membrosFamilia = [];
    }
  }

  Future<void> _selecionarData() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2009, 5, 14),
      firstDate: DateTime(1980),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      final d = picked.day.toString().padLeft(2, '0');
      final m = picked.month.toString().padLeft(2, '0');
      final y = picked.year.toString();
      setState(() {
        _dataNascCtrl.text = '$d/$m/$y';
      });
    }
  }

  void _adicionarMembroFamiliarDialog() {
    final nomeCtrl = TextEditingController();
    final parentescoCtrl = TextEditingController(text: 'Irmão(ã)');
    final idadeCtrl = TextEditingController(text: '12');
    final escCtrl = TextEditingController(text: 'Ensino Fundamental');
    final ocupCtrl = TextEditingController(text: 'Estudante');
    final rendaMembroCtrl = TextEditingController(text: '0');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Adicionar Membro da Composição Familiar',
                style: AppTheme.h2(fontSize: 16),
              ),
              const SizedBox(height: 12),
              _FieldLabel('Nome Completo'),
              const SizedBox(height: 4),
              _FormTextField(
                controller: nomeCtrl,
                hintText: 'Ex: Pedro Henrique dos Santos',
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FieldLabel('Parentesco'),
                        const SizedBox(height: 4),
                        _FormTextField(
                          controller: parentescoCtrl,
                          hintText: 'Irmão',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FieldLabel('Idade'),
                        const SizedBox(height: 4),
                        _FormTextField(
                          controller: idadeCtrl,
                          hintText: '12',
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FieldLabel('Escolaridade'),
                        const SizedBox(height: 4),
                        _FormTextField(
                          controller: escCtrl,
                          hintText: 'Fundamental',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FieldLabel('Ocupação'),
                        const SizedBox(height: 4),
                        _FormTextField(
                          controller: ocupCtrl,
                          hintText: 'Estudante',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _FieldLabel('Renda Mensal (R\$)'),
              const SizedBox(height: 4),
              _FormTextField(
                controller: rendaMembroCtrl,
                hintText: '0',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 14),
              CcbOrangeButton(
                label: 'Incluir Familiar na Ficha SCFV',
                icon: Icons.group_add_rounded,
                onPressed: () {
                  if (nomeCtrl.text.trim().isEmpty) return;
                  setState(() {
                    _membrosFamilia.add(
                      MembroFamiliarModel(
                        nome: nomeCtrl.text.trim(),
                        parentesco: parentescoCtrl.text.trim(),
                        idade: int.tryParse(idadeCtrl.text.trim()) ?? 15,
                        escolaridade: escCtrl.text.trim(),
                        ocupacao: ocupCtrl.text.trim(),
                        rendaMensal:
                            double.tryParse(rendaMembroCtrl.text.trim()) ?? 0,
                      ),
                    );
                  });
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
          ),
        );
      },
    );
  }

  void _adicionarAnexoDialog() {
    final arqCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Anexar Documento à Ficha SCFV',
                style: AppTheme.h2(fontSize: 16),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _QuickAttachmentChip(
                    label: 'Folha Resumo NIS.pdf',
                    onTap: () {
                      setState(() => _anexos.add('Folha_Resumo_NIS.pdf'));
                      Navigator.pop(ctx);
                    },
                  ),
                  _QuickAttachmentChip(
                    label: 'Certidão / RG Beneficiário.pdf',
                    onTap: () {
                      setState(
                          () => _anexos.add('Certidao_RG_Beneficiario.pdf'));
                      Navigator.pop(ctx);
                    },
                  ),
                  _QuickAttachmentChip(
                    label: 'Declaração Escolar SCFV.pdf',
                    onTap: () {
                      setState(
                          () => _anexos.add('Declaracao_Escolar_SCFV.pdf'));
                      Navigator.pop(ctx);
                    },
                  ),
                  _QuickAttachmentChip(
                    label: 'Laudo / Receita Médica.pdf',
                    onTap: () {
                      setState(() => _anexos.add('Laudo_Receita_Medica.pdf'));
                      Navigator.pop(ctx);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _FieldLabel('Ou digite o nome do arquivo/documento:'),
              const SizedBox(height: 4),
              _FormTextField(
                controller: arqCtrl,
                hintText: 'Ex: Comprovante_Bolsa_Familia.pdf',
              ),
              const SizedBox(height: 14),
              CcbOrangeButton(
                label: 'Anexar Documento',
                icon: Icons.attach_file_rounded,
                onPressed: () {
                  final txt = arqCtrl.text.trim().isEmpty
                      ? 'Documento_SCFV_${_anexos.length + 1}.pdf'
                      : arqCtrl.text.trim();
                  setState(() => _anexos.add(txt));
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
          ),
        );
      },
    );
  }

  Future<void> _salvarCadastro() async {
    final nome = _nomeJovemCtrl.text.trim();
    if (nome.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, informe o Nome Completo do Jovem.'),
        ),
      );
      return;
    }

    setState(() => _salvando = true);

    final isEdicao = widget.jovemParaEditar != null;
    final id = widget.jovemParaEditar?.id ??
        DateTime.now().millisecondsSinceEpoch.toString();

    final novoJovem = JovemModel(
      id: id,
      nomeCompleto: nome,
      dataNascimento: _dataNascCtrl.text.trim().isEmpty
          ? '14/05/2009'
          : _dataNascCtrl.text.trim(),
      idade: 17,
      etnia: _etnia,
      genero: _genero,
      cpfBeneficiario: _cpfBeneficiarioCtrl.text.trim().isEmpty
          ? '142.859.304-12'
          : _cpfBeneficiarioCtrl.text.trim(),
      endereco: _enderecoCtrl.text.trim().isEmpty
          ? 'Rua Comunidade do Berardo, 124'
          : _enderecoCtrl.text.trim(),
      cep: _cepCtrl.text.trim().isEmpty ? '50720-000' : _cepCtrl.text.trim(),
      bairro: _bairroCtrl.text.trim().isEmpty
          ? 'Berardo'
          : _bairroCtrl.text.trim(),
      escola: _escolaCtrl.text.trim().isEmpty
          ? 'E.E. Padre Machado'
          : _escolaCtrl.text.trim(),
      serie: _serieCtrl.text.trim().isEmpty
          ? '2º Ano Ensino Médio'
          : _serieCtrl.text.trim(),
      horarioEscolar: _horarioEscolarCtrl.text.trim().isEmpty
          ? '07h30 às 12h00'
          : _horarioEscolarCtrl.text.trim(),
      turnoEscolar: _turnoEscolar,
      tamanhoCamisa: _tamanhoCamisa,
      filiacao: _filiacaoCtrl.text.trim().isEmpty
          ? (_responsavelCtrl.text.trim().isEmpty
              ? 'Maria das Dores dos Santos'
              : _responsavelCtrl.text.trim())
          : _filiacaoCtrl.text.trim(),
      responsavelFamiliar: _responsavelCtrl.text.trim().isEmpty
          ? 'Maria das Dores dos Santos'
          : _responsavelCtrl.text.trim(),
      grauParentesco: _grauParentesco,
      telefone: _telefoneCtrl.text.trim().isEmpty
          ? '(81) 98888-7777'
          : _telefoneCtrl.text.trim(),
      telefoneSecundario: _telefone2Ctrl.text.trim(),
      nis: _nisCtrl.text.trim().isEmpty
          ? '204.85934.72-1'
          : _nisCtrl.text.trim(),
      rgResponsavel: _rgRespCtrl.text.trim().isEmpty
          ? '6.842.190 SDS/PE'
          : _rgRespCtrl.text.trim(),
      cpfResponsavel: _cpfRespCtrl.text.trim().isEmpty
          ? '054.321.894-02'
          : _cpfRespCtrl.text.trim(),
      fezCursoAnterior: _fezCursoAnterior,
      qualCursoAnterior: _qualCursoAntCtrl.text.trim(),
      ondeCursoAnterior: _ondeCursoAntCtrl.text.trim(),
      problemaSaude: _problemaSaude,
      qualProblemaSaude: _qualProbSaudeCtrl.text.trim(),
      possuiDeficiencia: _possuiDeficiencia,
      qualDeficiencia: _qualDeficienciaCtrl.text.trim(),
      usoMedicacaoControlada: _usoMedicacao,
      qualMedicacao: _qualMedicacaoCtrl.text.trim(),
      acompanhamentoMedico: _acompanhamentoMedico,
      qualAcompanhamento: _qualAcompCtrl.text.trim(),
      pessoasNaCasa: int.tryParse(_pessoasCasaCtrl.text.trim()) ?? 4,
      qtdAdultos: int.tryParse(_qtdAdultosCtrl.text.trim()) ?? 2,
      qtdCriancas: int.tryParse(_qtdCriancasCtrl.text.trim()) ?? 1,
      qtdAdolescentes: int.tryParse(_qtdAdolescentesCtrl.text.trim()) ?? 1,
      qtdIdosos: int.tryParse(_qtdIdososCtrl.text.trim()) ?? 0,
      tipoMoradia: _tipoMoradia,
      rendaFamiliar:
          double.tryParse(_rendaCtrl.text.trim().replaceAll(',', '.')) ?? 850.0,
      beneficiarioProgramaSocial: _beneficiarioProgSocial,
      qualProgramaSocial: _qualProgSocialCtrl.text.trim(),
      valorProgramaSocial:
          double.tryParse(_valorProgSocialCtrl.text.trim()) ?? 600.0,
      composicaoFamiliar: _membrosFamilia,
      observacoes: _observacoesCtrl.text.trim(),
      autorizaUsoImagem: _autorizaImagem,
      cursoNome: _cursoSelecionado,
      incluirFilaCesta: _incluirCesta,
      statusCesta: widget.jovemParaEditar?.statusCesta ?? 'Aguardando',
      cestasRecebidas: _cestasRecebidas,
      avatarAsset: _avatarSelecionado,
      anexos: _anexos,
      statusAtivo: true,
    );

    final salvo = await AppState.instance.salvarJovemCompleto(
      novoJovem,
      isNovo: !isEdicao,
    );

    if (!mounted) return;
    setState(() => _salvando = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppTheme.primaryTeal,
        content: Text('Ficha Socioeconômica SCFV / CadÚnico salva com sucesso!'),
      ),
    );

    AppState.instance.abrirDetalhesJovem(salvo);
  }

  @override
  Widget build(BuildContext context) {
    final cursosDisponiveis =
        AppState.instance.cursos.map((c) => c.nome).toList();
    if (!cursosDisponiveis.contains(_cursoSelecionado)) {
      cursosDisponiveis.insert(0, _cursoSelecionado);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      child: Column(
        children: [
          // Cabeçalho da Ficha SCFV + Seletor de Foto de Perfil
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
              children: [
                GestureDetector(
                  onTap: _mostrarSeletorFotoPerfil,
                  child: Stack(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppTheme.primaryTeal,
                            width: 2,
                          ),
                        ),
                        child: CcbAvatarImage(
                          avatarSource: _avatarSelecionado,
                          size: 64,
                          borderRadius: 14,
                        ),
                      ),
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppTheme.primaryOrange,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            size: 13,
                            color: AppTheme.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryTealLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'FICHA DE CADASTRO SOCIOECONÔMICO - SCFV',
                          style: AppTheme.caption(
                            color: AppTheme.primaryTealDark,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.jovemParaEditar != null
                            ? 'Editar Ficha de ${widget.jovemParaEditar!.nomeCompleto}'
                            : 'Novo Cadastro CadÚnico & SCFV',
                        style: AppTheme.h3(fontSize: 14),
                      ),
                      const SizedBox(height: 2),
                      GestureDetector(
                        onTap: _mostrarSeletorFotoPerfil,
                        child: Text(
                          'Toque na foto para alterar a Foto de Perfil',
                          style: AppTheme.caption(
                            color: AppTheme.primaryTeal,
                            fontSize: 10.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // BLOCO 1: 1. Dados do Jovem / Beneficiário(a) (Figma + SCFV)
          _SectionCard(
            icon: Icons.person_add_alt_1_rounded,
            title: '1. Dados do Jovem (Beneficiário SCFV)',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FieldLabel('Nome Completo do Jovem *'),
                const SizedBox(height: 4),
                _FormTextField(
                  controller: _nomeJovemCtrl,
                  hintText: 'Ex: Ana Clara dos Santos',
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Data de Nascimento'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _dataNascCtrl,
                            hintText: 'dd/mm/aaaa',
                            keyboardType: TextInputType.number,
                            inputFormatters: [CcbMaskFormatter.data()],
                            suffixIcon: Icons.calendar_today_outlined,
                            onSuffixTap: _selecionarData,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Etnia/Raça (Cor)'),
                          const SizedBox(height: 4),
                          _FormDropdown(
                            value: _etnia,
                            items: _etnias,
                            onChanged: (v) {
                              if (v != null) setState(() => _etnia = v);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Gênero'),
                          const SizedBox(height: 4),
                          _FormDropdown(
                            value: _genero,
                            items: _generos,
                            onChanged: (v) {
                              if (v != null) setState(() => _genero = v);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Telefone/WhatsApp'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _telefoneCtrl,
                            hintText: '(81) 98888-7777',
                            keyboardType: TextInputType.phone,
                            inputFormatters: [CcbMaskFormatter.telefone()],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('CPF do Beneficiário'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _cpfBeneficiarioCtrl,
                            hintText: '000.000.000-00',
                            keyboardType: TextInputType.number,
                            inputFormatters: [CcbMaskFormatter.cpf()],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Tamanho da Camisa'),
                          const SizedBox(height: 4),
                          _FormDropdown(
                            value: _tamanhoCamisa,
                            items: _camisas,
                            onChanged: (v) {
                              if (v != null) setState(() => _tamanhoCamisa = v);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Endereço Completo'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _enderecoCtrl,
                            hintText: 'Rua, Nº, Complemento',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('CEP'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _cepCtrl,
                            hintText: '50720-000',
                            keyboardType: TextInputType.number,
                            inputFormatters: [CcbMaskFormatter.cep()],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Escola'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _escolaCtrl,
                            hintText: 'Nome da Escola',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Série'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _serieCtrl,
                            hintText: 'Ex: 9º Ano / 2º EM',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Turno Escolar'),
                          const SizedBox(height: 4),
                          _FormDropdown(
                            value: _turnoEscolar,
                            items: _turnos,
                            onChanged: (v) {
                              if (v != null) setState(() => _turnoEscolar = v);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Horário Escolar'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _horarioEscolarCtrl,
                            hintText: '07h30 às 12h00',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // BLOCO 2: 2. Família, Responsável, NIS & Renda (Figma + SCFV)
          _SectionCard(
            icon: Icons.family_restroom_rounded,
            title: '2. Família, NIS & Composição Familiar',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FieldLabel('Filiação (Mãe / Pai)'),
                const SizedBox(height: 4),
                _FormTextField(
                  controller: _filiacaoCtrl,
                  hintText: 'Ex: Maria Clara dos Santos e José Carlos',
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Nome do Responsável Familiar *'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _responsavelCtrl,
                            hintText: 'Ex: Maria das Dores dos Santos',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Parentesco'),
                          const SizedBox(height: 4),
                          _FormDropdown(
                            value: _grauParentesco,
                            items: _parentescos,
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _grauParentesco = v);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // NIS + RG + CPF do Responsável
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Nº do NIS (CadÚnico) *'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _nisCtrl,
                            hintText: 'Ex: 204.85934.72-1',
                            keyboardType: TextInputType.number,
                            inputFormatters: [CcbMaskFormatter.nis()],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('RG do Responsável'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _rgRespCtrl,
                            hintText: '0.000.000 SDS/PE',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('CPF do Responsável'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _cpfRespCtrl,
                            hintText: '000.000.000-00',
                            keyboardType: TextInputType.number,
                            inputFormatters: [CcbMaskFormatter.cpf()],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Fone Secundário'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _telefone2Ctrl,
                            hintText: '(81) 98611-2233',
                            keyboardType: TextInputType.phone,
                            inputFormatters: [CcbMaskFormatter.telefone()],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Nº de Pessoas na Casa'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _pessoasCasaCtrl,
                            hintText: '4',
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Renda Familiar (R\$)'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _rendaCtrl,
                            hintText: 'Ex: 850',
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Quantidade de Adultos, Crianças, Adolescentes, Idosos (Ficha SCFV)
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Adultos'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _qtdAdultosCtrl,
                            hintText: '2',
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Crianças'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _qtdCriancasCtrl,
                            hintText: '1',
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Adolesc.'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _qtdAdolescentesCtrl,
                            hintText: '1',
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Idosos'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _qtdIdososCtrl,
                            hintText: '0',
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Situação da Moradia'),
                          const SizedBox(height: 4),
                          _FormDropdown(
                            value: _tipoMoradia,
                            items: _moradias,
                            onChanged: (v) {
                              if (v != null) setState(() => _tipoMoradia = v);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Bairro / Comunidade'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _bairroCtrl,
                            hintText: 'Ex: Berardo, Coque...',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Programa Social
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Programa Social (Qual?)'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _qualProgSocialCtrl,
                            hintText: 'Ex: Bolsa Família / BPC',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel('Valor Benefício (R\$)'),
                          const SizedBox(height: 4),
                          _FormTextField(
                            controller: _valorProgSocialCtrl,
                            hintText: '600',
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Tabela de Membros da Composição Familiar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _FieldLabel(
                      'Membros da Composição Familiar (${_membrosFamilia.length})',
                    ),
                    GestureDetector(
                      onTap: _adicionarMembroFamiliarDialog,
                      child: Text(
                        '+ Adicionar familiar',
                        style: AppTheme.label(
                          color: AppTheme.primaryTeal,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_membrosFamilia.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  ..._membrosFamilia.asMap().entries.map((entry) {
                    final m = entry.value;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.slate100,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.slate200),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${m.nome} • ${m.parentesco} (${m.idade}a) • ${m.ocupacao} • R\$ ${m.rendaMensal.toInt()}',
                              style: AppTheme.body(fontSize: 11),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => setState(
                              () => _membrosFamilia.removeAt(entry.key),
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: AppTheme.slate500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),

          const SizedBox(height: 12),

          // BLOCO 3: Sobre o Beneficiário & Saúde (Ficha SCFV)
          _SectionCard(
            icon: Icons.medical_information_rounded,
            title: '3. Saúde & Histórico Social (SCFV)',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ScfvToggleQuestion(
                  question: 'Já fez algum curso ou Projeto Social?',
                  value: _fezCursoAnterior,
                  onChanged: (v) => setState(() => _fezCursoAnterior = v),
                  detailController: _qualCursoAntCtrl,
                  detailHint: 'Qual curso/projeto e onde realizou?',
                ),
                const SizedBox(height: 8),
                _ScfvToggleQuestion(
                  question: 'Tem algum problema de saúde?',
                  value: _problemaSaude,
                  onChanged: (v) => setState(() => _problemaSaude = v),
                  detailController: _qualProbSaudeCtrl,
                  detailHint: 'Qual problema de saúde?',
                ),
                const SizedBox(height: 8),
                _ScfvToggleQuestion(
                  question: 'Possui alguma deficiência ou transtorno?',
                  value: _possuiDeficiencia,
                  onChanged: (v) => setState(() => _possuiDeficiencia = v),
                  detailController: _qualDeficienciaCtrl,
                  detailHint: 'Qual deficiência ou transtorno?',
                ),
                const SizedBox(height: 8),
                _ScfvToggleQuestion(
                  question: 'Faz ou fez uso de medicação controlada?',
                  value: _usoMedicacao,
                  onChanged: (v) => setState(() => _usoMedicacao = v),
                  detailController: _qualMedicacaoCtrl,
                  detailHint: 'Qual medicação controlada?',
                ),
                const SizedBox(height: 8),
                _ScfvToggleQuestion(
                  question: 'Faz ou fez algum acompanhamento médico?',
                  value: _acompanhamentoMedico,
                  onChanged: (v) => setState(() => _acompanhamentoMedico = v),
                  detailController: _qualAcompCtrl,
                  detailHint: 'Qual especialidade/acompanhamento?',
                ),
                const SizedBox(height: 10),
                _FieldLabel('Observações / Informações complementares'),
                const SizedBox(height: 4),
                _FormTextField(
                  controller: _observacoesCtrl,
                  hintText: 'Anotações técnicas do Assistente Social...',
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // BLOCO 4: 3. Cursos, Benefícios, Contagem de Cestas & Anexos
          _SectionCard(
            icon: Icons.school_rounded,
            title: '4. Cursos, Cestas Básicas & Anexos',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FieldLabel('Curso Solicitado'),
                const SizedBox(height: 4),
                _FormDropdown(
                  value: _cursoSelecionado,
                  items: cursosDisponiveis,
                  onChanged: (v) {
                    if (v != null) setState(() => _cursoSelecionado = v);
                  },
                ),
                const SizedBox(height: 12),

                // Checkbox laranja "Incluir Família na Fila da Cesta Básica" + Contagem de Cestas
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _incluirCesta = !_incluirCesta),
                        child: Row(
                          children: [
                            Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: _incluirCesta
                                    ? AppTheme.primaryOrange
                                    : AppTheme.white,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: _incluirCesta
                                      ? AppTheme.primaryOrange
                                      : AppTheme.slate300,
                                ),
                              ),
                              child: _incluirCesta
                                  ? const Icon(
                                      Icons.check_rounded,
                                      size: 14,
                                      color: AppTheme.white,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Incluir Família na Fila da Cesta Básica',
                                style: AppTheme.label(
                                  color: AppTheme.textPrimary,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Contador de Cestas Recebidas
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryOrangeLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.slate200),
                      ),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              if (_cestasRecebidas > 0) {
                                setState(() => _cestasRecebidas--);
                              }
                            },
                            child: const Icon(
                              Icons.remove_circle_outline,
                              size: 16,
                              color: AppTheme.primaryOrange,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '$_cestasRecebidas cestas',
                            style: AppTheme.label(
                              color: AppTheme.slate900,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => setState(() => _cestasRecebidas++),
                            child: const Icon(
                              Icons.add_circle_outline,
                              size: 16,
                              color: AppTheme.primaryOrange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Anexos de Documentos (RG, CPF, NIS, Comprovante)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _FieldLabel('Anexos de Documentos (${_anexos.length})'),
                    GestureDetector(
                      onTap: _adicionarAnexoDialog,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.attach_file_rounded,
                            size: 14,
                            color: AppTheme.primaryTeal,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            'Adicionar anexo',
                            style: AppTheme.label(
                              color: AppTheme.primaryTeal,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _anexos.asMap().entries.map((entry) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBlueLight,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.slate200),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.description_outlined,
                            size: 13,
                            color: AppTheme.primaryBlue,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            entry.value,
                            style: AppTheme.caption(
                              color: AppTheme.slate900,
                              fontSize: 10,
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => setState(
                              () => _anexos.removeAt(entry.key),
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 13,
                              color: AppTheme.slate500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 12),

                // Autorização de uso de imagem (Termo da Ficha SCFV Recife 2026)
                GestureDetector(
                  onTap: () =>
                      setState(() => _autorizaImagem = !_autorizaImagem),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        margin: const EdgeInsets.only(top: 2),
                        decoration: BoxDecoration(
                          color: _autorizaImagem
                              ? AppTheme.primaryTeal
                              : AppTheme.white,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppTheme.primaryTeal),
                        ),
                        child: _autorizaImagem
                            ? const Icon(
                                Icons.check,
                                size: 12,
                                color: AppTheme.white,
                              )
                            : null,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Autorizo o uso de imagem, áudio e vídeo do beneficiário inscrito para divulgação institucional da CCB SOCIAL (Recife, 2026).',
                          style: AppTheme.caption(
                            color: AppTheme.slate500,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),
                CcbOrangeButton(
                  label: _salvando
                      ? 'Salvando...'
                      : 'Salvar CadÚnico Social',
                  icon: Icons.save_rounded,
                  height: 44,
                  onPressed: _salvando ? null : _salvarCadastro,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selecionarImagemDispositivo(
    BuildContext sheetContext,
    ImageSource source,
  ) async {
    Navigator.pop(sheetContext);
    try {
      final XFile? picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 82,
      );
      if (picked != null && mounted) {
        final bytes = await picked.readAsBytes();
        final b64 = base64Encode(bytes);
        setState(() {
          _avatarSelecionado = 'data:image/jpeg;base64,$b64';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppTheme.primaryTeal,
            content: Text('Foto de perfil atualizada com sucesso!'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            source == ImageSource.camera
                ? 'Não foi possível abrir a câmera neste dispositivo. Tente escolher da galeria.'
                : 'Não foi possível carregar a imagem selecionada.',
          ),
        ),
      );
    }
  }

  void _mostrarSeletorFotoPerfil() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryTealLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.add_a_photo_rounded,
                        color: AppTheme.primaryTeal,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Foto de Perfil do Beneficiário',
                            style: AppTheme.h2(fontSize: 16.5),
                          ),
                          Text(
                            'Escolha uma imagem do dispositivo ou tire uma foto',
                            style: AppTheme.caption(fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Opção 1: Tirar uma foto agora (Câmera)
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () =>
                      _selecionarImagemDispositivo(ctx, ImageSource.camera),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.inputBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.borderColor),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryOrangeLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.photo_camera_rounded,
                            color: AppTheme.primaryOrange,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tirar uma foto agora',
                                style: AppTheme.h3(fontSize: 14),
                              ),
                              Text(
                                'Usar a câmera do celular ou webcam',
                                style: AppTheme.caption(fontSize: 11.5),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: AppTheme.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Opção 2: Escolher da Galeria / Arquivos
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () =>
                      _selecionarImagemDispositivo(ctx, ImageSource.gallery),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.inputBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.borderColor),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryTealLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.photo_library_rounded,
                            color: AppTheme.primaryTeal,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Escolher da galeria / arquivos',
                                style: AppTheme.h3(fontSize: 14),
                              ),
                              Text(
                                'Selecionar imagem salva no celular ou PC',
                                style: AppTheme.caption(fontSize: 11.5),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: AppTheme.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),

                if (_avatarSelecionado != 'default_avatar') ...[
                  const SizedBox(height: 10),
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      setState(() => _avatarSelecionado = 'default_avatar');
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.inputBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.borderColor),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.delete_outline_rounded,
                            color: AppTheme.navRed,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Remover foto atual',
                            style: AppTheme.label(
                              color: AppTheme.navRed,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ScfvToggleQuestion extends StatelessWidget {
  final String question;
  final bool value;
  final ValueChanged<bool> onChanged;
  final TextEditingController detailController;
  final String detailHint;

  const _ScfvToggleQuestion({
    required this.question,
    required this.value,
    required this.onChanged,
    required this.detailController,
    required this.detailHint,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                question,
                style: AppTheme.label(
                  color: AppTheme.textPrimary,
                  fontSize: 11,
                ),
              ),
            ),
            Row(
              children: [
                _SimNaoChip(
                  label: 'Sim',
                  selected: value,
                  onTap: () => onChanged(true),
                ),
                const SizedBox(width: 6),
                _SimNaoChip(
                  label: 'Não',
                  selected: !value,
                  onTap: () => onChanged(false),
                ),
              ],
            ),
          ],
        ),
        if (value) ...[
          const SizedBox(height: 6),
          _FormTextField(
            controller: detailController,
            hintText: detailHint,
          ),
        ],
      ],
    );
  }
}

class _SimNaoChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SimNaoChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryTeal : AppTheme.slate100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppTheme.primaryTeal : AppTheme.slate300,
          ),
        ),
        child: Text(
          label,
          style: AppTheme.caption(
            color: selected ? AppTheme.white : AppTheme.slate500,
            fontSize: 10,
          ),
        ),
      ),
    );
  }
}

class _QuickAttachmentChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickAttachmentChip({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.primaryTealLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          '+ $label',
          style: AppTheme.caption(
            color: AppTheme.primaryTealDark,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.primaryTeal, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AppTheme.h2(
                    color: AppTheme.primaryTeal,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 1,
            width: double.infinity,
            color: AppTheme.slate200,
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTheme.label(color: AppTheme.textPrimary, fontSize: 11),
    );
  }
}

class _FormTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;

  const _FormTextField({
    required this.controller,
    required this.hintText,
    this.keyboardType,
    this.inputFormatters,
    this.suffixIcon,
    this.onSuffixTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.inputBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.inputBorderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              style: AppTheme.body(color: AppTheme.textPrimary, fontSize: 13),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: AppTheme.body(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (suffixIcon != null)
            GestureDetector(
              onTap: onSuffixTap,
              child: Icon(
                suffixIcon,
                size: 14,
                color: AppTheme.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

class _FormDropdown extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _FormDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.inputBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.inputBorderColor),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: AppTheme.cardBg,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: AppTheme.textPrimary,
          ),
          style: AppTheme.body(color: AppTheme.textPrimary, fontSize: 13),
          items: items
              .map(
                (item) => DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    style: AppTheme.body(
                      color: AppTheme.textPrimary,
                      fontSize: 13,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
