import 'package:flutter/material.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/ccb_common_widgets.dart';

/// Tela de Relatórios & Indicadores Socioeconômicos SCFV (CCB Social Berardo).
/// Com margens internas amplas e botões sem estouro de texto em nenhuma largura de celular.
class RelatoriosScfvView extends StatelessWidget {
  const RelatoriosScfvView({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final jovens = state.jovens;
    final cursos = state.cursos;
    final cestas = state.cestas;

    final totalMatriculados =
        cursos.fold<int>(0, (acc, c) => acc + c.alunosMatriculados);
    final totalVagas = cursos.fold<int>(0, (acc, c) => acc + c.totalVagas);
    final taxaOcupacao =
        totalVagas > 0 ? ((totalMatriculados / totalVagas) * 100).round() : 0;

    final totalCestasAcumuladas =
        cestas.fold<int>(0, (acc, c) => acc + c.totalEntregues);
    final familiasEntregues = cestas.where((c) => c.isEntregue).length;
    final familiasAguardando = cestas.where((c) => !c.isEntregue).length;

    final casaAlugada = jovens
        .where((j) => j.tipoMoradia.toLowerCase().contains('alugada'))
        .length;
    final casaPropria = jovens
        .where((j) => j.tipoMoradia.toLowerCase().contains('própria'))
        .length;
    final casaCedida = jovens
        .where((j) => j.tipoMoradia.toLowerCase().contains('cedida'))
        .length;

    final comBolsaFamilia =
        jovens.where((j) => j.beneficiarioProgramaSocial).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Topo: ‹ Início
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: state.fecharRelatoriosView,
                child: Row(
                  children: [
                    const Icon(
                      Icons.chevron_left_rounded,
                      color: AppTheme.primaryTeal,
                      size: 20,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Início',
                      style: AppTheme.label(
                        color: AppTheme.primaryTeal,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryTealLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Referência: Nov/2026',
                  style: AppTheme.caption(
                    color: AppTheme.primaryTealDark,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Text(
            'Relatórios & Indicadores SCFV',
            style: AppTheme.h1(
              color: AppTheme.textPrimary,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Balanço consolidado de impacto social da unidade CCB Social Berardo.',
            style: AppTheme.body(
              color: AppTheme.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),

          // Card 1: Resumo Geral de Impacto
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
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
                  '1. Indicadores Gerais da Unidade',
                  style: AppTheme.h2(
                    color: AppTheme.primaryTeal,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _ReportMetricBox(
                        label: 'Jovens Atendidos',
                        value: '${state.totalJovensAtendidos}',
                        detail: '+12% no mês',
                        color: AppTheme.primaryTeal,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ReportMetricBox(
                        label: 'Famílias CadÚnico',
                        value: '${state.totalFamilias}',
                        detail: '$comBolsaFamilia c/ Bolsa Família',
                        color: AppTheme.successGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _ReportMetricBox(
                        label: 'Ocupação Cursos',
                        value: '$taxaOcupacao%',
                        detail: '$totalMatriculados de $totalVagas vagas',
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ReportMetricBox(
                        label: 'Cestas Entregues',
                        value: '${state.totalCestasEntregues}',
                        detail: '$totalCestasAcumuladas nos núcleos',
                        color: AppTheme.primaryOrange,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Card 2: Ocupação por Curso Profissionalizante
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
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
                  '2. Matrículas por Curso Profissionalizante',
                  style: AppTheme.h2(
                    color: AppTheme.primaryTeal,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 14),
                ...cursos.map((c) {
                  final pct = c.totalVagas > 0
                      ? (c.alunosMatriculados / c.totalVagas).clamp(0.0, 1.0)
                      : 0.0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: GestureDetector(
                      onTap: () => state.abrirDetalhesCurso(c),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  c.nome,
                                  style: AppTheme.label(fontSize: 12.5),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${c.alunosMatriculados}/${c.totalVagas} (${(pct * 100).round()}%)',
                                style: AppTheme.caption(
                                  color: AppTheme.primaryTeal,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: pct,
                              minHeight: 8,
                              backgroundColor: AppTheme.inputBg,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppTheme.primaryTeal,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Card 3: Perfil Socioeconômico e Moradia (SCFV)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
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
                  '3. Perfil de Moradia & Segurança Alimentar',
                  style: AppTheme.h2(
                    color: AppTheme.primaryTeal,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 14),
                _DistributionRow(
                  label: 'Casa Alugada',
                  count: casaAlugada,
                  total: jovens.length,
                  color: AppTheme.primaryOrange,
                ),
                const SizedBox(height: 10),
                _DistributionRow(
                  label: 'Casa Própria',
                  count: casaPropria,
                  total: jovens.length,
                  color: AppTheme.successGreen,
                ),
                const SizedBox(height: 10),
                _DistributionRow(
                  label: 'Casa Cedida',
                  count: casaCedida,
                  total: jovens.length,
                  color: AppTheme.primaryBlue,
                ),
                const SizedBox(height: 14),
                Container(
                  height: 1,
                  width: double.infinity,
                  color: AppTheme.borderColor,
                ),
                const SizedBox(height: 12),
                // Disposto com espaçamento confortável sem encostar na borda direita
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.inputBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Ciclo de Cestas Atual:',
                        style: AppTheme.body(fontSize: 12),
                      ),
                      Text(
                        '$familiasEntregues entregues • $familiasAguardando na fila',
                        style: AppTheme.label(
                          color: AppTheme.primaryTeal,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          CcbOrangeButton(
            label: 'Exportar Boletim Mensal SCFV (PDF)',
            icon: Icons.picture_as_pdf_rounded,
            textColor: AppTheme.slate900,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  backgroundColor: AppTheme.primaryTeal,
                  content: Text(
                    'Boletim Mensal SCFV — CCB Social Berardo gerado e pronto para envio!',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ReportMetricBox extends StatelessWidget {
  final String label;
  final String value;
  final String detail;
  final Color color;

  const _ReportMetricBox({
    required this.label,
    required this.value,
    required this.detail,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTheme.caption(fontSize: 10),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTheme.h1(color: color, fontSize: 22),
              maxLines: 1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            detail,
            style: AppTheme.caption(
              color: AppTheme.textSecondary,
              fontSize: 10,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _DistributionRow extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final Color color;

  const _DistributionRow({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? (count / total).clamp(0.0, 1.0) : 0.0;
    return Row(
      children: [
        SizedBox(
          width: 86,
          child: Text(
            label,
            style: AppTheme.label(fontSize: 12),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 8,
              backgroundColor: AppTheme.inputBg,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 58,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              '$count (${(pct * 100).round()}%)',
              style: AppTheme.caption(fontSize: 11),
              textAlign: TextAlign.right,
              maxLines: 1,
            ),
          ),
        ),
      ],
    );
  }
}
