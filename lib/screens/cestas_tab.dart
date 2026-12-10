import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/app_models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/input_formatters.dart';
import '../widgets/ccb_common_widgets.dart';

/// Tela "Cestas basicas" (node 3:9 do Figma) + Tela de Controle e Contagem de Cestas Básicas.
/// Suporta Modo Escuro, SafeArea completa e todos os elementos clicáveis:
/// - Clicar no card abre "Controle e Contagem de Cestas da Família"
/// - Clicar no badge "Entregue/Aguardando" alterna o status e atualiza a contagem
/// - Na tela de detalhes, clicar no jovem abre a ficha completa do jovem!
class CestasTab extends StatelessWidget {
  const CestasTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    if (state.cestaEmDetalhes != null) {
      return CestaDetalhesView(cesta: state.cestaEmDetalhes!);
    }

    final totalEntreguesMes =
        state.cestas.fold<int>(0, (acc, c) => acc + c.totalEntregues);
    final aguardandoCount = state.cestas.where((c) => !c.isEntregue).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(19, 20, 19, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.shopping_basket_rounded,
                color: AppTheme.primaryTeal.withOpacity(0.9),
                size: 28,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Filas de Cestas Básicas',
                  style: AppTheme.h2(
                    color: AppTheme.textPrimary,
                    fontSize: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Resumo rápido de Contagem de Cestas
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.borderColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.inventory_rounded,
                        size: 16,
                        color: AppTheme.primaryTeal,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Contagem: $totalEntreguesMes cestas',
                          style: AppTheme.label(fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Fila: $aguardandoCount aguardando',
                  style: AppTheme.caption(
                    color: AppTheme.primaryOrange,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          ...state.cestas.map(
            (cesta) => Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: _CestaCard(
                cesta: cesta,
                onCardTap: () => state.abrirDetalhesCesta(cesta),
                onStatusChanged: (novo) =>
                    state.definirStatusCesta(cesta, novo),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Botão para adicionar nova família na fila de Cestas Básicas
          CcbOrangeButton(
            label: 'Incluir Família na Fila de Cestas',
            icon: Icons.add_shopping_cart_rounded,
            textColor: AppTheme.slate900,
            height: 46,
            onPressed: () => _showAdicionarFamiliaFilaModal(context),
          ),
        ],
      ),
    );
  }

  void _showAdicionarFamiliaFilaModal(BuildContext context) {
    final respCtrl = TextEditingController();
    final jovemCtrl = TextEditingController();
    final nisCtrl = TextEditingController(text: '204.99120.45-8');
    final pessoasCtrl = TextEditingController(text: '4');
    String status = 'Aguardando';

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
                      'Incluir Família na Fila de Cestas',
                      style: AppTheme.h2(fontSize: 18),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Nome do Responsável Familiar *',
                      style: AppTheme.label(fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    _modalInput(respCtrl, 'Ex: Maria das Dores'),
                    const SizedBox(height: 10),
                    Text(
                      'Nome do Jovem Vinculado *',
                      style: AppTheme.label(fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    _modalInput(jovemCtrl, 'Ex: Lucas Gabriel'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Nº do NIS',
                                style: AppTheme.label(fontSize: 12),
                              ),
                              const SizedBox(height: 4),
                              _modalInput(
                                nisCtrl,
                                '204.85934.72-1',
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
                              Text(
                                'Pessoas na Casa',
                                style: AppTheme.label(fontSize: 12),
                              ),
                              const SizedBox(height: 4),
                              _modalInput(
                                pessoasCtrl,
                                '4',
                                keyboardType: TextInputType.number,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    CcbOrangeButton(
                      label: 'Salvar na Fila de Cestas',
                      icon: Icons.check_circle_outline_rounded,
                      textColor: AppTheme.slate900,
                      onPressed: () async {
                        if (respCtrl.text.trim().isEmpty) return;
                        await AppState.instance.adicionarNovaCestaManual(
                          responsavelNome: respCtrl.text.trim(),
                          jovemNome: jovemCtrl.text.trim().isEmpty
                              ? 'Jovem SCFV Berardo'
                              : jovemCtrl.text.trim(),
                          nis: nisCtrl.text.trim(),
                          pessoasNaCasa:
                              int.tryParse(pessoasCtrl.text.trim()) ?? 4,
                          status: status,
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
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

  Widget _modalInput(
    TextEditingController ctrl,
    String hint, {
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.inputBorderColor),
      ),
      child: Center(
        child: TextField(
          controller: ctrl,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          style: AppTheme.body(fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTheme.body(
              color: AppTheme.textSecondary,
              fontSize: 13,
            ),
            border: InputBorder.none,
            isDense: true,
          ),
        ),
      ),
    );
  }
}

class _CestaCard extends StatelessWidget {
  final CestaBasicaModel cesta;
  final VoidCallback onCardTap;
  final ValueChanged<String> onStatusChanged;

  const _CestaCard({
    required this.cesta,
    required this.onCardTap,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.cardBg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onCardTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 84),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderColor),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppTheme.primaryOrangeLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.inventory_2_rounded,
                  color: AppTheme.primaryOrange,
                  size: 17,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cesta.responsavelNome,
                      style: AppTheme.h3(fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Jovem: ${cesta.jovemNome} (${cesta.pessoasNaCasa}\npessoas na casa) • ${cesta.totalEntregues}ª cesta',
                      style: AppTheme.caption(
                        color: AppTheme.textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              CcbStatusCestaBadge(
                status: cesta.status,
                fontSize: 11,
                onChanged: onStatusChanged,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CestaDetalhesView extends StatelessWidget {
  final CestaBasicaModel cesta;

  const CestaDetalhesView({
    super.key,
    required this.cesta,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final entregue = cesta.isEntregue;

    final jovemVinculado = state.jovens.where((j) {
      return j.id == cesta.jovemId ||
          j.nomeCompleto.toLowerCase() == cesta.jovemNome.toLowerCase() ||
          j.responsavelFamiliar.toLowerCase() ==
              cesta.responsavelNome.toLowerCase();
    }).firstOrNull;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: state.fecharDetalhesCesta,
            child: Text(
              '‹  Filas de Cestas Básicas',
              style: AppTheme.label(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'Controle e Contagem de Cestas',
            style: AppTheme.h1(
              color: AppTheme.textPrimary,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Histórico de entregas e acompanhamento nutricional da família.',
            style: AppTheme.body(
              color: AppTheme.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 20),

          // Card 1: Família Beneficiária & NIS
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
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryOrangeLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.shopping_basket_rounded,
                        color: AppTheme.primaryOrange,
                        size: 20,
                      ),
                    ),
                    CcbStatusCestaBadge(
                      status: cesta.status,
                      onChanged: (novo) =>
                          state.definirStatusCesta(cesta, novo),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  cesta.responsavelNome,
                  style: AppTheme.h2(fontSize: 19),
                ),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: jovemVinculado != null
                      ? () => state.abrirDetalhesJovem(jovemVinculado)
                      : null,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Jovem vinculado(a): ${cesta.jovemNome}',
                          style: AppTheme.body(
                            color: jovemVinculado != null
                                ? AppTheme.primaryTeal
                                : AppTheme.textSecondary,
                            fontSize: 13,
                            fontWeight: jovemVinculado != null
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                      if (jovemVinculado != null)
                        Text(
                          'Ver jovem →',
                          style: AppTheme.label(
                            color: AppTheme.primaryTeal,
                            fontSize: 11,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlueLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'NIS Familiar: ${cesta.nis}  •  ${cesta.pessoasNaCasa} moradores',
                    style: AppTheme.label(
                      color: AppTheme.primaryBlue,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Card 2: Contagem de Cestas Básicas Entregues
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
                  'Contagem de Cestas da Família',
                  style: AppTheme.h2(
                    color: AppTheme.primaryTeal,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${cesta.totalEntregues}',
                          style: AppTheme.h1(
                            color: AppTheme.textPrimary,
                            fontSize: 32,
                          ),
                        ),
                        Text(
                          'Cestas entregues no total',
                          style: AppTheme.body(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton.filledTonal(
                          onPressed: () {
                            if (cesta.totalEntregues > 0) {
                              state.atualizarContagemCesta(
                                cesta: cesta,
                                novaContagem: cesta.totalEntregues - 1,
                              );
                            }
                          },
                          icon: const Icon(Icons.remove_rounded),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          style: IconButton.styleFrom(
                            backgroundColor: AppTheme.primaryTeal,
                          ),
                          onPressed: () {
                            state.atualizarContagemCesta(
                              cesta: cesta,
                              novaContagem: cesta.totalEntregues + 1,
                              novoStatus: 'Entregue',
                            );
                          },
                          icon: const Icon(
                            Icons.add_rounded,
                            color: AppTheme.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  height: 1,
                  width: double.infinity,
                  color: AppTheme.borderColor,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Última entrega',
                            style: AppTheme.body(
                              color: AppTheme.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            cesta.dataUltimaEntrega,
                            style: AppTheme.label(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Próxima previsão',
                            style: AppTheme.body(
                              color: AppTheme.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            cesta.proximaEntrega,
                            style: AppTheme.label(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Unidade de retirada: ${cesta.localRetirada}',
                  style: AppTheme.body(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          CcbOrangeButton(
            label: entregue
                ? 'Marcar como Aguardando Próxima Cesta'
                : 'Registrar Entrega de Cesta (+1 na Contagem)',
            textColor: AppTheme.slate900,
            height: 48,
            onPressed: () async {
              await state.alternarStatusCesta(cesta);
            },
          ),
          const SizedBox(height: 12),
          // Botão para emitir Comprovante / Recibo de Entrega da Cesta Básica
          Center(
            child: TextButton.icon(
              onPressed: () => _showReciboCestaDialog(context, cesta),
              icon: const Icon(
                Icons.receipt_long_rounded,
                color: AppTheme.primaryTeal,
                size: 18,
              ),
              label: Text(
                'Visualizar Comprovante / Recibo de Entrega',
                style: AppTheme.label(
                  color: AppTheme.primaryTeal,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          Center(
            child: TextButton.icon(
              onPressed: () async {
                final ok = await showConfirmarExclusaoDialog(
                  context,
                  titulo: 'Remover família da fila?',
                  mensagem:
                      'Tem certeza que deseja remover ${cesta.responsavelNome} da fila de Cestas Básicas?',
                  textoConfirmar: 'Remover',
                );
                if (ok) {
                  await state.excluirCesta(cesta);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: AppTheme.primaryTeal,
                        content: Text('Família removida da fila de cestas.'),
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
                'Remover família da fila',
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

  void _showReciboCestaDialog(BuildContext context, CestaBasicaModel c) {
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
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      color: AppTheme.successGreen,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Recibo de Entrega — Cesta Básica CCB Social',
                        style: AppTheme.h2(fontSize: 16),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Text(
                  'Responsável Recebedor(a): ${c.responsavelNome}',
                  style: AppTheme.label(fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  'Jovem Beneficiário(a) SCFV: ${c.jovemNome}',
                  style: AppTheme.body(fontSize: 12.5),
                ),
                const SizedBox(height: 6),
                Text(
                  'Nº do NIS (CadÚnico): ${c.nis} • Moradores: ${c.pessoasNaCasa}',
                  style: AppTheme.body(fontSize: 12.5),
                ),
                const SizedBox(height: 6),
                Text(
                  'Contagem acumulada: ${c.totalEntregues}ª Cesta Básica entregue',
                  style: AppTheme.label(
                    color: AppTheme.primaryTeal,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Data do registro: ${c.dataUltimaEntrega} • Unidade: ${c.localRetirada}',
                  style: AppTheme.caption(fontSize: 11.5),
                ),
                const SizedBox(height: 18),
                CcbOrangeButton(
                  label: 'Confirmar Comprovante de Entrega',
                  icon: Icons.check_rounded,
                  textColor: AppTheme.slate900,
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
