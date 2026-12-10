import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/ccb_common_widgets.dart';

/// Tela "Jovem — Detalhes de Ana Clara" (node 135:14 do Figma)
/// - 100% compatível com Modo Claro e Modo Escuro (textos sempre nítidos!)
/// - Clicar no badge de Cesta ("Entregue" / "Aguardando") alterna o status imediatamente!
/// - Clicar em "Ver curso" abre a tela "Curso — Sobre" daquele curso específico!
class JovemDetalhesView extends StatelessWidget {
  final JovemModel jovem;

  const JovemDetalhesView({
    super.key,
    required this.jovem,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    // Busca sempre a versão mais atualizada do jovem no state
    final jovemAtual = state.jovens
            .where((j) => j.id == jovem.id)
            .firstOrNull ??
        jovem;

    final cursoObj = state.cursos.where((c) {
      return c.nome.toLowerCase() == jovemAtual.cursoNome.toLowerCase() ||
          jovemAtual.cursoNome
              .toLowerCase()
              .contains(c.nomeCurto.toLowerCase());
    }).firstOrNull;
    final nomeProfessor = cursoObj?.professor ?? 'Prof. Carla Nunes';
    final isEntregue = jovemAtual.statusCesta.toLowerCase() == 'entregue';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Barra superior: "< Jovens" e "Detalhes do cadastro"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: state.fecharDetalhesJovem,
                child: Row(
                  children: [
                    Icon(
                      Icons.chevron_left_rounded,
                      color: AppTheme.textPrimary,
                      size: 20,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Jovens',
                      style: AppTheme.label(
                        color: AppTheme.textPrimary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'Detalhes do cadastro',
                style: AppTheme.body(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Card 1: Resumo da jovem + Foto de Perfil + Etnia + NIS
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderColor),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: CcbAvatarImage(
                    avatarSource: jovemAtual.avatarAsset,
                    size: 64,
                    borderRadius: 16,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        jovemAtual.nomeCompleto,
                        style: AppTheme.h2(
                          color: AppTheme.textPrimary,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${jovemAtual.idade} anos  •  ${jovemAtual.bairro}',
                        style: AppTheme.body(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryTealLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              jovemAtual.etnia,
                              style: AppTheme.label(
                                color: AppTheme.slate900,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryBlueLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'NIS: ${jovemAtual.nis}',
                              style: AppTheme.label(
                                color: AppTheme.primaryBlue,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Card 2: Família & renda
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
                  'Família & renda',
                  style: AppTheme.h2(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 1,
                  width: double.infinity,
                  color: AppTheme.borderColor,
                ),
                const SizedBox(height: 12),
                Text(
                  'Responsável familiar (${jovemAtual.grauParentesco})',
                  style: AppTheme.body(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  jovemAtual.responsavelFamiliar,
                  style: AppTheme.label(
                    color: AppTheme.textPrimary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Renda familiar',
                            style: AppTheme.body(
                              color: AppTheme.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            jovemAtual.rendaFormatada,
                            style: AppTheme.h2(
                              color: AppTheme.textPrimary,
                              fontSize: 18,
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
                            'Pessoas na casa',
                            style: AppTheme.body(
                              color: AppTheme.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${jovemAtual.pessoasNaCasa} pessoas',
                            style: AppTheme.h2(
                              color: AppTheme.textPrimary,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Card 3: Curso vinculado — clicar no card ou em "Ver curso" abre os detalhes do curso específico!
          GestureDetector(
            onTap: () {
              if (cursoObj != null) {
                state.abrirDetalhesCurso(cursoObj);
              } else {
                state.setTabIndex(3);
              }
            },
            child: Container(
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.school_rounded,
                            color: AppTheme.primaryTeal,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Curso vinculado',
                            style: AppTheme.h3(
                              color: AppTheme.textPrimary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Ver curso →',
                        style: AppTheme.label(
                          color: AppTheme.primaryTeal,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    jovemAtual.cursoNome,
                    style: AppTheme.label(
                      color: AppTheme.textPrimary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    nomeProfessor,
                    style: AppTheme.body(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Card 4: Cesta básica — clicar no badge "Entregue / Aguardando" ALTERA O STATUS IMEDIATAMENTE!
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.shopping_basket_rounded,
                          color: AppTheme.primaryOrange,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Cesta básica',
                          style: AppTheme.h3(
                            color: AppTheme.textPrimary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    // Clicar no badge abre o seletor: Entregue • Em andamento • Aguardando
                    CcbStatusCestaBadge(
                      status: jovemAtual.statusCesta,
                      fontSize: 11,
                      onChanged: (novo) async {
                        await state.definirStatusCestaDoJovem(jovemAtual, novo);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              duration: const Duration(seconds: 1),
                              backgroundColor: AppTheme.primaryTeal,
                              content: Text(
                                'Status da cesta alterado para $novo!',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  jovemAtual.responsavelFamiliar,
                  style: AppTheme.label(
                    color: AppTheme.textPrimary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Benefício · ${jovemAtual.pessoasNaCasa} pessoas · Contagem: ${jovemAtual.cestasRecebidas} cestas',
                        style: AppTheme.body(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () =>
                          state.alternarStatusCestaDoJovem(jovemAtual),
                      child: Text(
                        'Alterar status',
                        style: AppTheme.caption(
                          color: AppTheme.primaryTeal,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Card 5: Ficha Socioeconômica SCFV & Anexos de Documentos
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.assignment_ind_rounded,
                          color: AppTheme.primaryTeal,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Ficha SCFV, NIS & Anexos',
                          style: AppTheme.h3(
                            color: AppTheme.textPrimary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => _showFichaScfvModal(context, jovemAtual),
                      child: Text(
                        'Ver ficha completa',
                        style: AppTheme.label(
                          color: AppTheme.primaryTeal,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'NIS: ${jovemAtual.nis}  •  CPF Resp.: ${jovemAtual.cpfResponsavel}',
                  style: AppTheme.body(
                    color: AppTheme.textPrimary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Escola: ${jovemAtual.escola} (${jovemAtual.serie} - ${jovemAtual.turnoEscolar})  •  Camisa: ${jovemAtual.tamanhoCamisa}',
                  style: AppTheme.body(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Moradia: ${jovemAtual.tipoMoradia}  •  Programa: ${jovemAtual.qualProgramaSocial} (R\$ ${jovemAtual.valorProgramaSocial.toInt()})',
                  style: AppTheme.body(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Anexos do Cadastro (${jovemAtual.anexos.length}):',
                  style: AppTheme.label(
                    color: AppTheme.textPrimary,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: jovemAtual.anexos.map((arq) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.inputBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.borderColor),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.attach_file_rounded,
                            size: 12,
                            color: AppTheme.primaryTeal,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            arq,
                            style: AppTheme.caption(
                              color: AppTheme.textPrimary,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Card 6: Prontuário de Acompanhamento Social SCFV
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.history_edu_rounded,
                          color: AppTheme.primaryTeal,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Prontuário & Evolução Social',
                          style: AppTheme.h3(
                            color: AppTheme.textPrimary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => _showNovaEvolucaoModal(context, jovemAtual),
                      child: Text(
                        '+ Registrar visita',
                        style: AppTheme.label(
                          color: AppTheme.primaryTeal,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...state.evolucoesDoJovem(jovemAtual.id).map((ev) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.inputBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              ev.tipo,
                              style: AppTheme.label(
                                color: AppTheme.primaryTeal,
                                fontSize: 11.5,
                              ),
                            ),
                            Text(
                              ev.data,
                              style: AppTheme.caption(fontSize: 10),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ev.relato,
                          style: AppTheme.body(
                            color: AppTheme.textPrimary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Botão Editar cadastro
          CcbOrangeButton(
            label: 'Editar cadastro',
            textColor: AppTheme.white,
            height: 48,
            onPressed: () => state.iniciarEdicaoJovem(jovemAtual),
          ),
          const SizedBox(height: 10),
          Center(
            child: TextButton.icon(
              onPressed: () async {
                final ok = await showConfirmarExclusaoDialog(
                  context,
                  titulo: 'Excluir cadastro?',
                  mensagem:
                      'Tem certeza que deseja excluir o cadastro de ${jovemAtual.nomeCompleto}? Essa ação não pode ser desfeita.',
                );
                if (ok) {
                  await state.excluirJovem(jovemAtual);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: AppTheme.primaryTeal,
                        content: Text('Cadastro excluído com sucesso.'),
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
                'Excluir cadastro do jovem',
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

  void _showFichaScfvModal(BuildContext context, JovemModel j) {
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
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.85,
            maxChildSize: 0.95,
            builder: (_, controller) {
              return ListView(
                controller: controller,
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    'CADASTRO SOCIOECONÔMICO - SCFV',
                    style: AppTheme.h2(
                      color: AppTheme.primaryTeal,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Ficha Oficial do Beneficiário — CCB Social Berardo',
                    style: AppTheme.body(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  Divider(height: 24, color: AppTheme.borderColor),
                  _FichaRow('NOME DO BENEFICIÁRIO(A)', j.nomeCompleto),
                  _FichaRow(
                    'DATA NASC. / IDADE',
                    '${j.dataNascimento} (${j.idade} anos)',
                  ),
                  _FichaRow('GÊNERO / COR (ETNIA)', '${j.genero} • ${j.etnia}'),
                  _FichaRow('CPF DO BENEFICIÁRIO', j.cpfBeneficiario),
                  _FichaRow(
                    'ENDEREÇO / CEP / BAIRRO',
                    '${j.endereco} • CEP ${j.cep} • ${j.bairro}',
                  ),
                  _FichaRow('ESCOLA / SÉRIE', '${j.escola} • ${j.serie}'),
                  _FichaRow(
                    'TURNO / HORÁRIO / CAMISA',
                    '${j.turnoEscolar} (${j.horarioEscolar}) • Camisa ${j.tamanhoCamisa}',
                  ),
                  Divider(height: 24, color: AppTheme.borderColor),
                  _FichaRow('FILIAÇÃO', j.filiacao),
                  _FichaRow(
                    'RESPONSÁVEL / PARENTESCO',
                    '${j.responsavelFamiliar} (${j.grauParentesco})',
                  ),
                  _FichaRow(
                    'FONES',
                    '${j.telefone} ${j.telefoneSecundario.isNotEmpty ? " / ${j.telefoneSecundario}" : ""}',
                  ),
                  _FichaRow('NIS (CADÚNICO)', j.nis),
                  _FichaRow(
                    'RG / CPF RESPONSÁVEL',
                    'RG: ${j.rgResponsavel} • CPF: ${j.cpfResponsavel}',
                  ),
                  Divider(height: 24, color: AppTheme.borderColor),
                  _FichaRow(
                    'JÁ FEZ CURSO / PROJETO SOCIAL?',
                    j.fezCursoAnterior
                        ? 'Sim — ${j.qualCursoAnterior} (${j.ondeCursoAnterior})'
                        : 'Não',
                  ),
                  _FichaRow(
                    'PROBLEMA DE SAÚDE?',
                    j.problemaSaude ? 'Sim — ${j.qualProblemaSaude}' : 'Não',
                  ),
                  _FichaRow(
                    'DEFICIÊNCIA / TRANSTORNO?',
                    j.possuiDeficiencia ? 'Sim — ${j.qualDeficiencia}' : 'Não',
                  ),
                  _FichaRow(
                    'MEDICAÇÃO CONTROLADA?',
                    j.usoMedicacaoControlada
                        ? 'Sim — ${j.qualMedicacao}'
                        : 'Não',
                  ),
                  _FichaRow(
                    'ACOMPANHAMENTO MÉDICO?',
                    j.acompanhamentoMedico
                        ? 'Sim — ${j.qualAcompanhamento}'
                        : 'Não',
                  ),
                  Divider(height: 24, color: AppTheme.borderColor),
                  _FichaRow(
                    'COMPOSIÇÃO DA CASA',
                    '${j.pessoasNaCasa} moradores (Adultos: ${j.qtdAdultos}, Crianças: ${j.qtdCriancas}, Adolesc.: ${j.qtdAdolescentes}, Idosos: ${j.qtdIdosos})',
                  ),
                  _FichaRow('SITUAÇÃO DA MORADIA', j.tipoMoradia),
                  _FichaRow('RENDA FAMILIAR MENSAL', j.rendaFormatada),
                  _FichaRow(
                    'PROGRAMA SOCIAL',
                    j.beneficiarioProgramaSocial
                        ? 'Sim — ${j.qualProgramaSocial} (R\$ ${j.valorProgramaSocial.toInt()})'
                        : 'Não',
                  ),
                  _FichaRow(
                    'CONTAGEM DE CESTAS BÁSICAS',
                    '${j.cestasRecebidas} cestas recebidas (${j.statusCesta})',
                  ),
                  _FichaRow('OBSERVAÇÕES', j.observacoes),
                  _FichaRow(
                    'TERMO DE USO DE IMAGEM (RECIFE 2026)',
                    j.autorizaUsoImagem
                        ? 'Autorizado pelo Responsável Familiar'
                        : 'Pendente',
                  ),
                  const SizedBox(height: 16),
                  CcbOrangeButton(
                    label: 'Editar Ficha Completa SCFV',
                    textColor: AppTheme.white,
                    onPressed: () {
                      Navigator.pop(ctx);
                      AppState.instance.iniciarEdicaoJovem(j);
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              );
            },
          ),
        );
      },
    );
  }

  void _showNovaEvolucaoModal(BuildContext context, JovemModel j) {
    final relatoCtrl = TextEditingController();
    String tipoSelecionado = 'Visita Domiciliar';
    const tipos = [
      'Visita Domiciliar',
      'Atendimento Social SCFV',
      'Encaminhamento CRAS / CREAS',
      'Acompanhamento Escolar',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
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
                      'Registrar Atendimento / Visita Social',
                      style: AppTheme.h2(fontSize: 17),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Beneficiário(a): ${j.nomeCompleto} • NIS: ${j.nis}',
                      style: AppTheme.caption(fontSize: 11.5),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: tipos.map((t) {
                        final sel = tipoSelecionado == t;
                        return GestureDetector(
                          onTap: () => setModalState(() => tipoSelecionado = t),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: sel
                                  ? AppTheme.primaryTeal
                                  : AppTheme.inputBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: sel
                                    ? AppTheme.primaryTeal
                                    : AppTheme.borderColor,
                              ),
                            ),
                            child: Text(
                              t,
                              style: AppTheme.caption(
                                color: sel
                                    ? AppTheme.white
                                    : AppTheme.textPrimary,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.inputBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.inputBorderColor),
                      ),
                      child: TextField(
                        controller: relatoCtrl,
                        maxLines: 3,
                        style: AppTheme.body(fontSize: 13),
                        decoration: InputDecoration(
                          hintText:
                              'Descreva o parecer técnico da visita domiciliar ou atendimento...',
                          hintStyle: AppTheme.body(
                            color: AppTheme.textSecondary,
                            fontSize: 12.5,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    CcbOrangeButton(
                      label: 'Salvar no Prontuário SCFV',
                      icon: Icons.save_rounded,
                      textColor: AppTheme.white,
                      onPressed: () {
                        final texto = relatoCtrl.text.trim().isEmpty
                            ? 'Acompanhamento técnico realizado pela equipe do CCB Social Berardo.'
                            : relatoCtrl.text.trim();
                        AppState.instance.adicionarEvolucaoJovem(
                          jovemId: j.id,
                          tipo: tipoSelecionado,
                          relato: texto,
                        );
                        Navigator.pop(ctx);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _FichaRow extends StatelessWidget {
  final String label;
  final String value;

  const _FichaRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTheme.caption(
              color: AppTheme.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value.isEmpty ? '—' : value,
            style: AppTheme.label(
              color: AppTheme.textPrimary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
