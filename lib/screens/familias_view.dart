import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/app_models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/input_formatters.dart';
import '../widgets/ccb_common_widgets.dart';

/// Modelo agrupado de cada Núcleo Familiar do CadÚnico Social (540 Famílias).
class FamiliaNucleoModel {
  final String responsavelNome;
  final String nis;
  final String rg;
  final String cpf;
  final String grauParentesco;
  final String telefone;
  final String endereco;
  final String bairro;
  final String tipoMoradia;
  final int pessoasNaCasa;
  final int qtdAdultos;
  final int qtdCriancas;
  final int qtdAdolescentes;
  final int qtdIdosos;
  final double rendaFamiliar;
  final bool beneficiarioProgramaSocial;
  final String qualProgramaSocial;
  final double valorProgramaSocial;
  final int totalCestasRecebidas;
  final String statusCesta;
  final List<JovemModel> jovensVinculados;

  const FamiliaNucleoModel({
    required this.responsavelNome,
    required this.nis,
    required this.rg,
    required this.cpf,
    required this.grauParentesco,
    required this.telefone,
    required this.endereco,
    required this.bairro,
    required this.tipoMoradia,
    required this.pessoasNaCasa,
    required this.qtdAdultos,
    required this.qtdCriancas,
    required this.qtdAdolescentes,
    required this.qtdIdosos,
    required this.rendaFamiliar,
    required this.beneficiarioProgramaSocial,
    required this.qualProgramaSocial,
    required this.valorProgramaSocial,
    required this.totalCestasRecebidas,
    required this.statusCesta,
    required this.jovensVinculados,
  });

  double get rendaPerCapita =>
      pessoasNaCasa > 0 ? (rendaFamiliar / pessoasNaCasa) : rendaFamiliar;
}

/// Tela dedicada "Famílias — CadÚnico Social" acionada ao clicar no card
/// "FAMÍLIAS / 540 / CadÚnico Social" da tela Início.
///
/// Diferencia-se completamente da tela de Jovens:
/// - Agrupa por Núcleo Familiar (Responsável Familiar + NIS)
/// - Mostra indicadores socioeconômicos das famílias (Renda per capita, Tipo de Moradia: Casa Própria/Alugada/Cedida, Bolsa Família)
/// - Permite filtrar por Situação de Moradia ou Status de Benefício
/// - Ao clicar em uma família, abre a Ficha do Núcleo Familiar (com todos os jovens daquela mãe/pai, composição da casa, NIS, cestas e atalho para editar ou ver cada jovem).
class FamiliasView extends StatefulWidget {
  const FamiliasView({super.key});

  @override
  State<FamiliasView> createState() => _FamiliasViewState();
}

class _FamiliasViewState extends State<FamiliasView> {
  String _busca = '';
  String _filtroMoradia = 'Todas'; // Todas, Casa Alugada, Casa Própria, Casa Cedida, Bolsa Família
  FamiliaNucleoModel? _familiaSelecionada;
  bool _cadastrandoNovaFamilia = false;

  List<FamiliaNucleoModel> _agruparFamilias(List<JovemModel> jovens) {
    final Map<String, List<JovemModel>> grupos = {};
    for (final j in jovens) {
      final chave = j.responsavelFamiliar.trim().toLowerCase();
      grupos.putIfAbsent(chave, () => []).add(j);
    }

    return grupos.entries.map((entry) {
      final listaJovens = entry.value;
      final principal = listaJovens.first;
      final somaCestas = listaJovens
          .map((e) => e.cestasRecebidas)
          .reduce((a, b) => a > b ? a : b);

      return FamiliaNucleoModel(
        responsavelNome: principal.responsavelFamiliar,
        nis: principal.nis,
        rg: principal.rgResponsavel,
        cpf: principal.cpfResponsavel,
        grauParentesco: principal.grauParentesco,
        telefone: principal.telefone,
        endereco: principal.endereco,
        bairro: principal.bairro,
        tipoMoradia: principal.tipoMoradia,
        pessoasNaCasa: principal.pessoasNaCasa,
        qtdAdultos: principal.qtdAdultos,
        qtdCriancas: principal.qtdCriancas,
        qtdAdolescentes: listaJovens.length > principal.qtdAdolescentes
            ? listaJovens.length
            : principal.qtdAdolescentes,
        qtdIdosos: principal.qtdIdosos,
        rendaFamiliar: principal.rendaFamiliar,
        beneficiarioProgramaSocial: principal.beneficiarioProgramaSocial,
        qualProgramaSocial: principal.qualProgramaSocial,
        valorProgramaSocial: principal.valorProgramaSocial,
        totalCestasRecebidas: somaCestas,
        statusCesta: principal.statusCesta,
        jovensVinculados: listaJovens,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final todasFamilias = _agruparFamilias(state.jovens);

    if (_cadastrandoNovaFamilia) {
      return _NovaFamiliaFormView(
        onVoltar: () => setState(() => _cadastrandoNovaFamilia = false),
      );
    }

    if (_familiaSelecionada != null) {
      return _FamiliaDetalhesView(
        familia: _familiaSelecionada!,
        onVoltar: () => setState(() => _familiaSelecionada = null),
      );
    }

    final filtradas = todasFamilias.where((f) {
      if (_busca.trim().isNotEmpty) {
        final q = _busca.trim().toLowerCase();
        final matchResp = f.responsavelNome.toLowerCase().contains(q);
        final matchNis = f.nis.toLowerCase().contains(q);
        final matchBairro = f.bairro.toLowerCase().contains(q);
        final matchJovem = f.jovensVinculados
            .any((j) => j.nomeCompleto.toLowerCase().contains(q));
        if (!matchResp && !matchNis && !matchBairro && !matchJovem) {
          return false;
        }
      }

      if (_filtroMoradia == 'Casa Alugada') {
        return f.tipoMoradia.toLowerCase().contains('alugada');
      } else if (_filtroMoradia == 'Casa Própria') {
        return f.tipoMoradia.toLowerCase().contains('própria');
      } else if (_filtroMoradia == 'Casa Cedida') {
        return f.tipoMoradia.toLowerCase().contains('cedida');
      } else if (_filtroMoradia == 'Bolsa Família') {
        return f.beneficiarioProgramaSocial;
      }
      return true;
    }).toList();

    final totalMoradores =
        todasFamilias.fold<int>(0, (acc, f) => acc + f.pessoasNaCasa);
    final mediaRenda = todasFamilias.isEmpty
        ? 0
        : (todasFamilias.fold<double>(0, (acc, f) => acc + f.rendaFamiliar) /
                todasFamilias.length)
            .round();

    const filtros = [
      'Todas',
      'Bolsa Família',
      'Casa Alugada',
      'Casa Própria',
      'Casa Cedida',
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Topo: ‹ Início  |  CadÚnico Social
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: state.fecharFamiliasView,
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
                  '${state.totalFamilias} Famílias Cadastradas',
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
            'Famílias • CadÚnico Social',
            style: AppTheme.h1(
              color: AppTheme.textPrimary,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Acompanhamento socioeconômico dos núcleos familiares, NIS, moradia e composição familiar (SCFV).',
            style: AppTheme.body(
              color: AppTheme.textSecondary,
              fontSize: 12.5,
            ),
          ),

          const SizedBox(height: 16),

          // Painel resumo socioeconômico das Famílias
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
                Expanded(
                  child: _MiniStat(
                    label: 'Núcleos ativos',
                    value: '${todasFamilias.length} famílias',
                    icon: Icons.family_restroom_rounded,
                    color: AppTheme.successGreen,
                  ),
                ),
                Container(
                  width: 1,
                  height: 36,
                  color: AppTheme.borderColor,
                ),
                Expanded(
                  child: _MiniStat(
                    label: 'Pessoas assistidas',
                    value: '$totalMoradores moradores',
                    icon: Icons.people_alt_rounded,
                    color: AppTheme.primaryTeal,
                  ),
                ),
                Container(
                  width: 1,
                  height: 36,
                  color: AppTheme.borderColor,
                ),
                Expanded(
                  child: _MiniStat(
                    label: 'Renda média',
                    value: 'R\$ $mediaRenda',
                    icon: Icons.account_balance_wallet_rounded,
                    color: AppTheme.primaryOrange,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Barra de busca por Responsável, NIS ou Bairro
          Container(
            height: 40,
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
                  size: 18,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    onChanged: (v) => setState(() => _busca = v),
                    style: AppTheme.body(fontSize: 12),
                    decoration: InputDecoration(
                      hintText:
                          'Buscar por Responsável Familiar, NIS ou Bairro...',
                      hintStyle: AppTheme.caption(
                        color: AppTheme.textSecondary,
                        fontSize: 11,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Filtros de Moradia / Programa Social
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: filtros.map((f) {
                final selected = _filtroMoradia == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _filtroMoradia = f),
                    child: Container(
                      height: 28,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color:
                            selected ? AppTheme.primaryTeal : AppTheme.cardBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected
                              ? AppTheme.primaryTeal
                              : AppTheme.borderColor,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        f,
                        style: AppTheme.caption(
                          color: selected
                              ? AppTheme.white
                              : AppTheme.textSecondary,
                          fontSize: 10.5,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 16),

          // Lista de Cards de Núcleos Familiares
          ...filtradas.map(
            (familia) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _FamiliaCard(
                familia: familia,
                onTap: () => setState(() => _familiaSelecionada = familia),
              ),
            ),
          ),

          const SizedBox(height: 8),
          CcbOrangeButton(
            label: 'Cadastrar Nova Família (Prontuário Familiar)',
            icon: Icons.family_restroom_rounded,
            textColor: AppTheme.slate900,
            onPressed: () => setState(() => _cadastrandoNovaFamilia = true),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: AppTheme.label(fontSize: 12),
            textAlign: TextAlign.center,
            maxLines: 1,
          ),
        ),
        Text(
          label,
          style: AppTheme.caption(fontSize: 9.5),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _FamiliaCard extends StatelessWidget {
  final FamiliaNucleoModel familia;
  final VoidCallback onTap;

  const _FamiliaCard({
    required this.familia,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final nomesJovens =
        familia.jovensVinculados.map((j) => j.nomeCompleto).join(', ');

    return Material(
      color: AppTheme.cardBg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderColor),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryTealLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.family_restroom_rounded,
                      color: AppTheme.primaryTeal,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Família de ${familia.responsavelNome}',
                          style: AppTheme.h3(fontSize: 14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'NIS: ${familia.nis}  •  Bairro: ${familia.bairro}',
                          style: AppTheme.caption(
                            color: AppTheme.textSecondary,
                            fontSize: 10.5,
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
                      color: AppTheme.primaryBlueLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${familia.pessoasNaCasa} pessoas',
                      style: AppTheme.label(
                        color: AppTheme.primaryBlue,
                        fontSize: 10.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                height: 1,
                width: double.infinity,
                color: AppTheme.borderColor,
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Jovens (${familia.jovensVinculados.length}): $nomesJovens',
                      style: AppTheme.body(
                        color: AppTheme.textSecondary,
                        fontSize: 11.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'R\$ ${familia.rendaFamiliar.toInt()}/mês',
                    style: AppTheme.label(
                      color: AppTheme.primaryTeal,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _TagBadge(
                    icon: Icons.home_work_outlined,
                    text: familia.tipoMoradia,
                    bgColor: AppTheme.inputBg,
                    textColor: AppTheme.textPrimary,
                  ),
                  if (familia.beneficiarioProgramaSocial)
                    _TagBadge(
                      icon: Icons.verified_user_outlined,
                      text:
                          '${familia.qualProgramaSocial} (R\$ ${familia.valorProgramaSocial.toInt()})',
                      bgColor: AppTheme.primaryTealLight,
                      textColor: AppTheme.primaryTealDark,
                    ),
                  _TagBadge(
                    icon: Icons.shopping_basket_outlined,
                    text:
                        '${familia.totalCestasRecebidas} cestas (${familia.statusCesta})',
                    bgColor: AppTheme.primaryOrangeLight,
                    textColor: AppTheme.primaryOrange,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TagBadge extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color bgColor;
  final Color textColor;

  const _TagBadge({
    required this.icon,
    required this.text,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: textColor),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppTheme.caption(
              color: textColor,
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Sub-tela de Detalhes do Núcleo Familiar (ao clicar em uma família na lista).
class _FamiliaDetalhesView extends StatelessWidget {
  final FamiliaNucleoModel familia;
  final VoidCallback onVoltar;

  const _FamiliaDetalhesView({
    required this.familia,
    required this.onVoltar,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onVoltar,
            child: Row(
              children: [
                const Icon(
                  Icons.chevron_left_rounded,
                  color: AppTheme.primaryTeal,
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text(
                  'Voltar para Famílias',
                  style: AppTheme.label(
                    color: AppTheme.primaryTeal,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Card 1: Identificação do Responsável Familiar & NIS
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
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryTealLight,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.family_restroom_rounded,
                        color: AppTheme.primaryTeal,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            familia.responsavelNome,
                            style: AppTheme.h2(fontSize: 18),
                          ),
                          Text(
                            'Responsável Familiar (${familia.grauParentesco}) • ${familia.bairro}',
                            style: AppTheme.body(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  height: 1,
                  width: double.infinity,
                  color: AppTheme.borderColor,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _InfoItem(
                        label: 'Nº do NIS (CadÚnico)',
                        value: familia.nis,
                      ),
                    ),
                    Expanded(
                      child: _InfoItem(
                        label: 'CPF do Responsável',
                        value: familia.cpf,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _InfoItem(
                        label: 'RG do Responsável',
                        value: familia.rg,
                      ),
                    ),
                    Expanded(
                      child: _InfoItem(
                        label: 'Telefone / WhatsApp',
                        value: familia.telefone,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _InfoItem(
                  label: 'Endereço da Família',
                  value: '${familia.endereco} — ${familia.bairro}',
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Card 2: Composição da Casa & Renda Familiar (Ficha SCFV)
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
                  'Composição Familiar & Moradia (SCFV)',
                  style: AppTheme.h2(
                    color: AppTheme.primaryTeal,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _InfoItem(
                        label: 'Situação da Moradia',
                        value: familia.tipoMoradia,
                      ),
                    ),
                    Expanded(
                      child: _InfoItem(
                        label: 'Total na Residência',
                        value: '${familia.pessoasNaCasa} moradores',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _InfoItem(
                        label: 'Adultos / Idosos',
                        value:
                            '${familia.qtdAdultos} adultos • ${familia.qtdIdosos} idosos',
                      ),
                    ),
                    Expanded(
                      child: _InfoItem(
                        label: 'Crianças / Adolesc.',
                        value:
                            '${familia.qtdCriancas} crianças • ${familia.qtdAdolescentes} adolesc.',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _InfoItem(
                        label: 'Renda Familiar Mensal',
                        value: 'R\$ ${familia.rendaFamiliar.toInt()}',
                      ),
                    ),
                    Expanded(
                      child: _InfoItem(
                        label: 'Renda Per Capita',
                        value: 'R\$ ${familia.rendaPerCapita.round()}/pessoa',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _InfoItem(
                  label: 'Programa Social Governamental',
                  value: familia.beneficiarioProgramaSocial
                      ? '${familia.qualProgramaSocial} (R\$ ${familia.valorProgramaSocial.toInt()}/mês)'
                      : 'Não possui',
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Card 3: Jovens desta Família inscritos no CCB Social Berardo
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
                  'Jovens Vinculados a esta Família (${familia.jovensVinculados.length})',
                  style: AppTheme.h2(
                    color: AppTheme.primaryTeal,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 12),
                ...familia.jovensVinculados.map((jovem) {
                  return InkWell(
                    onTap: () => state.abrirDetalhesJovem(jovem),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.inputBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.borderColor),
                      ),
                      child: Row(
                        children: [
                          CcbAvatarImage(
                            avatarSource: jovem.avatarAsset,
                            size: 42,
                            borderRadius: 10,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  jovem.nomeCompleto,
                                  style: AppTheme.h3(fontSize: 13.5),
                                ),
                                Text(
                                  '${jovem.idade} anos • Curso: ${jovem.cursoNome}',
                                  style: AppTheme.caption(fontSize: 10.5),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppTheme.primaryTeal,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                child: CcbOrangeButton(
                  label: 'Ver Cestas da Família',
                  icon: Icons.shopping_basket_rounded,
                  textColor: AppTheme.slate900,
                  onPressed: () {
                    final cestaObj = state.cestas
                        .where(
                          (c) =>
                              c.responsavelNome.toLowerCase() ==
                              familia.responsavelNome.toLowerCase(),
                        )
                        .firstOrNull;
                    if (cestaObj != null) {
                      state.abrirDetalhesCesta(cestaObj);
                    } else {
                      state.setTabIndex(4);
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final String label;
  final String value;

  const _InfoItem({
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
          style: AppTheme.caption(
            color: AppTheme.textSecondary,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value.isEmpty ? '—' : value,
          style: AppTheme.label(fontSize: 12.5),
        ),
      ],
    );
  }
}

/// Formulário EXCLUSIVO de Cadastro de Família (Prontuário Familiar CadÚnico Social).
/// Diferente do formulário de Cadastro do Jovem (que foca no adolescente, escola, curso e camisa),
/// este formulário foca no NÚCLEO FAMILIAR:
/// 1. Titular / Responsável Familiar (Nome da Mãe/Pai, NIS Familiar, CPF, RG, Parentesco, Telefone)
/// 2. Domicílio & Condições de Moradia (Endereço, CEP, Bairro, Situação da Moradia: Própria/Alugada/Cedida, Nº de Cômodos, Saneamento)
/// 3. Composição Familiar & Renda (Qtd. Adultos, Crianças, Adolescentes, Idosos, Renda Familiar, Bolsa Família/BPC, Lista de Dependentes)
/// 4. Segurança Alimentar (Inclusão imediata na Fila de Cestas Básicas + Contagem inicial).
class _NovaFamiliaFormView extends StatefulWidget {
  final VoidCallback onVoltar;

  const _NovaFamiliaFormView({required this.onVoltar});

  @override
  State<_NovaFamiliaFormView> createState() => _NovaFamiliaFormViewState();
}

class _NovaFamiliaFormViewState extends State<_NovaFamiliaFormView> {
  final _respNomeCtrl = TextEditingController();
  final _nisFamiliarCtrl = TextEditingController();
  final _cpfRespCtrl = TextEditingController();
  final _rgRespCtrl = TextEditingController();
  final _telefoneCtrl = TextEditingController();
  final _enderecoCtrl = TextEditingController();
  final _cepCtrl = TextEditingController(text: '50720-000');
  final _bairroCtrl = TextEditingController(text: 'Berardo');
  final _comodosCtrl = TextEditingController(text: '4');
  final _dependentePrincipalCtrl = TextEditingController();

  final _adultosCtrl = TextEditingController(text: '2');
  final _criancasCtrl = TextEditingController(text: '1');
  final _adolescentesCtrl = TextEditingController(text: '1');
  final _idososCtrl = TextEditingController(text: '0');
  final _rendaCtrl = TextEditingController(text: '750');
  final _valorBeneficioCtrl = TextEditingController(text: '600');
  final _obsFamiliarCtrl = TextEditingController();

  String _parentesco = 'Mãe (Titular)';
  String _tipoMoradia = 'Casa Alugada';
  String _programaSocial = 'Bolsa Família';
  bool _incluirCesta = true;
  String _prioridadeCesta = 'Alta Prioridade';
  bool _salvando = false;

  static const List<String> _parentescos = [
    'Mãe (Titular)',
    'Pai (Titular)',
    'Avó / Avô',
    'Tia / Tio',
    'Responsável Legal',
  ];

  static const List<String> _moradias = [
    'Casa Alugada',
    'Casa Própria',
    'Casa Cedida',
  ];

  static const List<String> _programas = [
    'Bolsa Família',
    'BPC / LOAS',
    'Auxílio Gás + Bolsa Família',
    'Nenhum benefício ativo',
  ];

  static const List<String> _prioridades = [
    'Alta Prioridade',
    'Prioridade Regular',
    'Emergencial (Vulnerabilidade)',
  ];

  @override
  void dispose() {
    _respNomeCtrl.dispose();
    _nisFamiliarCtrl.dispose();
    _cpfRespCtrl.dispose();
    _rgRespCtrl.dispose();
    _telefoneCtrl.dispose();
    _enderecoCtrl.dispose();
    _cepCtrl.dispose();
    _bairroCtrl.dispose();
    _comodosCtrl.dispose();
    _dependentePrincipalCtrl.dispose();
    _adultosCtrl.dispose();
    _criancasCtrl.dispose();
    _adolescentesCtrl.dispose();
    _idososCtrl.dispose();
    _rendaCtrl.dispose();
    _valorBeneficioCtrl.dispose();
    _obsFamiliarCtrl.dispose();
    super.dispose();
  }

  Future<void> _salvarProntuarioFamiliar() async {
    final resp = _respNomeCtrl.text.trim();
    if (resp.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informe o nome do(a) Responsável Familiar (Titular).'),
        ),
      );
      return;
    }

    setState(() => _salvando = true);

    final adultos = int.tryParse(_adultosCtrl.text.trim()) ?? 2;
    final criancas = int.tryParse(_criancasCtrl.text.trim()) ?? 1;
    final adolesc = int.tryParse(_adolescentesCtrl.text.trim()) ?? 1;
    final idosos = int.tryParse(_idososCtrl.text.trim()) ?? 0;
    final totalMoradores = (adultos + criancas + adolesc + idosos) > 0
        ? (adultos + criancas + adolesc + idosos)
        : 4;

    final dependenteNome = _dependentePrincipalCtrl.text.trim().isEmpty
        ? 'Dependente de $resp'
        : _dependentePrincipalCtrl.text.trim();
    final nis = _nisFamiliarCtrl.text.trim().isEmpty
        ? '206.74185.90-2'
        : _nisFamiliarCtrl.text.trim();

    final novoRegistroFamiliar = JovemModel(
      id: 'fam_${DateTime.now().millisecondsSinceEpoch}',
      nomeCompleto: dependenteNome,
      dataNascimento: '10/06/2010',
      idade: 16,
      etnia: 'Parda',
      genero: 'Feminino',
      endereco: _enderecoCtrl.text.trim().isEmpty
          ? 'Rua da Comunidade Berardo, S/N'
          : _enderecoCtrl.text.trim(),
      cep: _cepCtrl.text.trim(),
      bairro: _bairroCtrl.text.trim().isEmpty
          ? 'Berardo'
          : _bairroCtrl.text.trim(),
      responsavelFamiliar: resp,
      grauParentesco: _parentesco.split(' ').first,
      telefone: _telefoneCtrl.text.trim().isEmpty
          ? '(81) 98877-6655'
          : _telefoneCtrl.text.trim(),
      nis: nis,
      rgResponsavel: _rgRespCtrl.text.trim().isEmpty
          ? '7.512.309 SDS/PE'
          : _rgRespCtrl.text.trim(),
      cpfResponsavel: _cpfRespCtrl.text.trim().isEmpty
          ? '072.819.454-11'
          : _cpfRespCtrl.text.trim(),
      pessoasNaCasa: totalMoradores,
      qtdAdultos: adultos,
      qtdCriancas: criancas,
      qtdAdolescentes: adolesc,
      qtdIdosos: idosos,
      tipoMoradia: _tipoMoradia,
      rendaFamiliar: double.tryParse(_rendaCtrl.text.trim()) ?? 750,
      beneficiarioProgramaSocial: _programaSocial != 'Nenhum benefício ativo',
      qualProgramaSocial: _programaSocial,
      valorProgramaSocial:
          double.tryParse(_valorBeneficioCtrl.text.trim()) ?? 600,
      observacoes:
          'Prontuário Familiar CadÚnico • Cômodos: ${_comodosCtrl.text} • Prioridade Cesta: $_prioridadeCesta. ${_obsFamiliarCtrl.text}',
      cursoNome: 'Curso de Trança Afro',
      incluirFilaCesta: _incluirCesta,
      statusCesta: 'Aguardando',
      cestasRecebidas: 1,
      avatarAsset: 'assets/images/avatar_carla.png',
    );

    await AppState.instance.salvarJovemCompleto(
      novoRegistroFamiliar,
      isNovo: true,
    );

    if (!mounted) return;
    setState(() => _salvando = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppTheme.primaryTeal,
        content: Text(
          'Prontuário da Família de $resp cadastrado no CadÚnico Social!',
        ),
      ),
    );

    widget.onVoltar();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: widget.onVoltar,
            child: Row(
              children: [
                const Icon(
                  Icons.chevron_left_rounded,
                  color: AppTheme.primaryTeal,
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text(
                  'Voltar para Lista de Famílias',
                  style: AppTheme.label(
                    color: AppTheme.primaryTeal,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Cabeçalho distintivo do Prontuário Familiar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.primaryTeal.withOpacity(0.5)),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryTealLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.home_work_rounded,
                    color: AppTheme.primaryTeal,
                    size: 26,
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
                          color: AppTheme.primaryOrangeLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'PRONTUÁRIO FAMILIAR • CADÚNICO SOCIAL',
                          style: AppTheme.caption(
                            color: AppTheme.primaryOrange,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Cadastro de Núcleo Familiar',
                        style: AppTheme.h2(fontSize: 17),
                      ),
                      Text(
                        'Focado no Responsável Familiar, Domicílio, Renda e Segurança Alimentar.',
                        style: AppTheme.caption(fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // SEÇÃO 1: Titular / Responsável Familiar
          _FamCard(
            icon: Icons.badge_rounded,
            title: '1. Titular / Responsável Familiar (RF)',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FamLabel('Nome Completo do(a) Responsável Familiar *'),
                const SizedBox(height: 5),
                _FamInput(
                  controller: _respNomeCtrl,
                  hint: 'Ex: Maria das Dores dos Santos',
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FamLabel('NIS Familiar (CadÚnico) *'),
                          const SizedBox(height: 5),
                          _FamInput(
                            controller: _nisFamiliarCtrl,
                            hint: '204.85934.72-1',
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
                          _FamLabel('Vínculo Familiar'),
                          const SizedBox(height: 5),
                          _FamDropdown(
                            value: _parentesco,
                            items: _parentescos,
                            onChanged: (v) {
                              if (v != null) setState(() => _parentesco = v);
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
                          _FamLabel('CPF do Titular'),
                          const SizedBox(height: 5),
                          _FamInput(
                            controller: _cpfRespCtrl,
                            hint: '000.000.000-00',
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
                          _FamLabel('RG / Órgão Emissor'),
                          const SizedBox(height: 5),
                          _FamInput(
                            controller: _rgRespCtrl,
                            hint: '0.000.000 SDS/PE',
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
                          _FamLabel('Telefone / WhatsApp da Família'),
                          const SizedBox(height: 5),
                          _FamInput(
                            controller: _telefoneCtrl,
                            hint: '(81) 98888-7777',
                            keyboardType: TextInputType.phone,
                            inputFormatters: [CcbMaskFormatter.telefone()],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FamLabel('Jovem / Dependente Vinculado'),
                          const SizedBox(height: 5),
                          _FamInput(
                            controller: _dependentePrincipalCtrl,
                            hint: 'Nome do filho(a)/jovem',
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

          // SEÇÃO 2: Domicílio & Condições de Habitabilidade
          _FamCard(
            icon: Icons.house_rounded,
            title: '2. Domicílio & Condições de Moradia',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FamLabel('Endereço Residencial Completo'),
                const SizedBox(height: 5),
                _FamInput(
                  controller: _enderecoCtrl,
                  hint: 'Rua, Número, Beco/Travessa, Referência',
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FamLabel('Comunidade / Bairro'),
                          const SizedBox(height: 5),
                          _FamInput(
                            controller: _bairroCtrl,
                            hint: 'Berardo',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FamLabel('CEP'),
                          const SizedBox(height: 5),
                          _FamInput(
                            controller: _cepCtrl,
                            hint: '50720-000',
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
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FamLabel('Situação da Moradia (SCFV)'),
                          const SizedBox(height: 5),
                          _FamDropdown(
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
                          _FamLabel('Nº Cômodos'),
                          const SizedBox(height: 5),
                          _FamInput(
                            controller: _comodosCtrl,
                            hint: '4',
                            keyboardType: TextInputType.number,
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

          // SEÇÃO 3: Composição Familiar, Renda & Benefícios Sociais
          _FamCard(
            icon: Icons.groups_rounded,
            title: '3. Composição Familiar & Renda Mensal',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FamLabel('Quantidade de Moradores por Faixa Etária'),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FamLabel('Adultos'),
                          const SizedBox(height: 4),
                          _FamInput(
                            controller: _adultosCtrl,
                            hint: '2',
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
                          _FamLabel('Crianças'),
                          const SizedBox(height: 4),
                          _FamInput(
                            controller: _criancasCtrl,
                            hint: '1',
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
                          _FamLabel('Adolesc.'),
                          const SizedBox(height: 4),
                          _FamInput(
                            controller: _adolescentesCtrl,
                            hint: '1',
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
                          _FamLabel('Idosos'),
                          const SizedBox(height: 4),
                          _FamInput(
                            controller: _idososCtrl,
                            hint: '0',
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
                          _FamLabel('Renda Familiar Total (R\$)'),
                          const SizedBox(height: 5),
                          _FamInput(
                            controller: _rendaCtrl,
                            hint: '750',
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FamLabel('Valor Programa Social (R\$)'),
                          const SizedBox(height: 5),
                          _FamInput(
                            controller: _valorBeneficioCtrl,
                            hint: '600',
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _FamLabel('Programa Social Governamental'),
                const SizedBox(height: 5),
                _FamDropdown(
                  value: _programaSocial,
                  items: _programas,
                  onChanged: (v) {
                    if (v != null) setState(() => _programaSocial = v);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // SEÇÃO 4: Segurança Alimentar & Cesta Básica
          _FamCard(
            icon: Icons.shopping_basket_rounded,
            title: '4. Segurança Alimentar & Cesta Básica',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FamLabel('Classificação de Prioridade para Cesta Básica'),
                const SizedBox(height: 5),
                _FamDropdown(
                  value: _prioridadeCesta,
                  items: _prioridades,
                  onChanged: (v) {
                    if (v != null) setState(() => _prioridadeCesta = v);
                  },
                ),
                const SizedBox(height: 10),
                _FamLabel('Parecer Social sobre a Família'),
                const SizedBox(height: 5),
                _FamInput(
                  controller: _obsFamiliarCtrl,
                  hint: 'Observações da visita domiciliar ou vulnerabilidade...',
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => setState(() => _incluirCesta = !_incluirCesta),
                  child: Row(
                    children: [
                      Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: _incluirCesta
                              ? AppTheme.primaryOrange
                              : AppTheme.cardBg,
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: _incluirCesta
                                ? AppTheme.primaryOrange
                                : AppTheme.inputBorderColor,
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
                          'Habilitar Família na Fila Mensal de Cestas Básicas',
                          style: AppTheme.label(fontSize: 11.5),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                CcbOrangeButton(
                  label: _salvando
                      ? 'Salvando Prontuário...'
                      : 'Salvar Prontuário Familiar CadÚnico',
                  icon: Icons.save_rounded,
                  textColor: AppTheme.white,
                  onPressed: _salvando ? null : _salvarProntuarioFamiliar,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FamCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;

  const _FamCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
            children: [
              Icon(icon, color: AppTheme.primaryTeal, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AppTheme.h2(
                    color: AppTheme.primaryTeal,
                    fontSize: 14.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 1,
            width: double.infinity,
            color: AppTheme.borderColor,
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _FamLabel extends StatelessWidget {
  final String text;
  const _FamLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTheme.label(color: AppTheme.textPrimary, fontSize: 11),
    );
  }
}

class _FamInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  const _FamInput({
    required this.controller,
    required this.hint,
    this.keyboardType,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.inputBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.inputBorderColor),
      ),
      child: Center(
        child: TextField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          style: AppTheme.body(color: AppTheme.textPrimary, fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTheme.body(
              color: AppTheme.textSecondary,
              fontSize: 12.5,
            ),
            border: InputBorder.none,
            isDense: true,
          ),
        ),
      ),
    );
  }
}

class _FamDropdown extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _FamDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.inputBg,
        borderRadius: BorderRadius.circular(14),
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
                (e) => DropdownMenuItem(
                  value: e,
                  child: Text(
                    e,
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

