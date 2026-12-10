import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/ccb_common_widgets.dart';

/// Tela "Início" (node 3:5) fiel ao protótipo do Figma.
/// Todos os cards, chips de filtro, botão VerTodos e jovens recentes são clicáveis e interativos.
class InicioTab extends StatelessWidget {
  const InicioTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final filtroAtual = state.filtroCursoInicio;

    final jovensFiltrados = state.jovens.where((j) {
      if (filtroAtual == 'Todos') return true;
      final c = j.cursoNome.toLowerCase();
      if (filtroAtual == 'Tranças Afro') return c.contains('trança');
      if (filtroAtual == 'Robótica') return c.contains('robótica');
      if (filtroAtual == 'Inglês') return c.contains('inglês');
      if (filtroAtual == 'Barbearia') return c.contains('barbearia');
      if (filtroAtual == 'Mercado') return c.contains('mercado');
      return c.contains(filtroAtual.toLowerCase());
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(23, 20, 23, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Grade 2x2 de Cards de Métricas (todos clicáveis!)
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  title: 'JOVENS ATENDIDOS',
                  value: _formatMilhar(state.totalJovensAtendidos),
                  subtitle: '+12% este mês',
                  subtitleColor: AppTheme.successGreen,
                  showUpArrow: true,
                  icon: Icons.school_rounded,
                  iconColor: AppTheme.primaryTeal,
                  iconBgColor: AppTheme.primaryTealLight,
                  onTap: () => state.setTabIndex(1),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _MetricCard(
                  title: 'CESTAS ENTREGUES',
                  value: '${state.totalCestasEntregues}',
                  subtitle: 'Fila ativa: ${state.filaAtivaCestas}',
                  subtitleColor: AppTheme.textSecondary,
                  icon: Icons.inventory_2_rounded,
                  iconColor: AppTheme.primaryOrange,
                  iconBgColor: AppTheme.primaryOrangeLight,
                  onTap: () => state.setTabIndex(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  title: 'CURSOS ATIVOS',
                  value: '${state.totalTurmasAtivas} Turmas',
                  valueFontSize: 18,
                  subtitle: 'Trança, Robótica, etc',
                  subtitleColor: AppTheme.successGreen,
                  icon: Icons.menu_book_rounded,
                  iconColor: AppTheme.primaryBlue,
                  iconBgColor: AppTheme.primaryBlueLight,
                  onTap: () => state.setTabIndex(3),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _MetricCard(
                  title: 'FAMÍLIAS',
                  value: '${state.totalFamilias}',
                  subtitle: 'CadÚnico Social',
                  subtitleColor: AppTheme.textSecondary,
                  icon: Icons.family_restroom_rounded,
                  iconColor: AppTheme.successGreen,
                  iconBgColor: AppTheme.primaryTealLight,
                  onTap: state.abrirFamiliasView,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Banner clicável para abrir a tela de Relatórios & Indicadores SCFV
          GestureDetector(
            onTap: state.abrirRelatoriosView,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: AppTheme.cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.borderColor),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryTealLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.analytics_rounded,
                      color: AppTheme.primaryTeal,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Relatórios & Indicadores SCFV',
                          style: AppTheme.h3(fontSize: 13),
                        ),
                        Text(
                          'Ver gráficos de matrículas, moradia e cestas básicas',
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
          ),

          const SizedBox(height: 20),

          // Seção "Filtrar por Curso" + "VerTodos"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.tune_rounded,
                    color: AppTheme.primaryTeal,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Filtrar por Curso',
                    style: AppTheme.h3(fontSize: 14),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => state.setTabIndex(3),
                child: Text(
                  'VerTodos',
                  style: AppTheme.label(
                    color: AppTheme.primaryTeal,
                    fontSize: 14,
                  ).copyWith(
                    decoration: TextDecoration.underline,
                    decorationColor: AppTheme.primaryTeal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Chips horizontais de curso: Todos | Tranças Afro | Robótica | Inglês | Barbearia | Mercado
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _CourseFilterChip(
                  label: 'Todos',
                  isSelected: filtroAtual == 'Todos',
                  onTap: () => state.setFiltroCursoInicio('Todos'),
                ),
                const SizedBox(width: 8),
                _CourseFilterChip(
                  label: 'Tranças Afro',
                  icon: Icons.auto_fix_high_rounded,
                  isSelected: filtroAtual == 'Tranças Afro',
                  onTap: () => state.setFiltroCursoInicio('Tranças Afro'),
                ),
                const SizedBox(width: 8),
                _CourseFilterChip(
                  label: 'Robótica',
                  icon: Icons.smart_toy_outlined,
                  isSelected: filtroAtual == 'Robótica',
                  onTap: () => state.setFiltroCursoInicio('Robótica'),
                ),
                const SizedBox(width: 8),
                _CourseFilterChip(
                  label: 'Inglês',
                  icon: Icons.translate_rounded,
                  isSelected: filtroAtual == 'Inglês',
                  onTap: () => state.setFiltroCursoInicio('Inglês'),
                ),
                const SizedBox(width: 8),
                _CourseFilterChip(
                  label: 'Barbearia',
                  icon: Icons.content_cut_rounded,
                  isSelected: filtroAtual == 'Barbearia',
                  onTap: () => state.setFiltroCursoInicio('Barbearia'),
                ),
                const SizedBox(width: 8),
                _CourseFilterChip(
                  label: 'Mercado',
                  icon: Icons.storefront_rounded,
                  isSelected: filtroAtual == 'Mercado',
                  onTap: () => state.setFiltroCursoInicio('Mercado'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Título "Cadastros Recentes"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.groups_rounded,
                    color: AppTheme.primaryTeal.withOpacity(0.85),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Cadastros Recentes (${jovensFiltrados.length})',
                    style: AppTheme.h3(fontSize: 14),
                  ),
                ],
              ),
              if (filtroAtual != 'Todos')
                GestureDetector(
                  onTap: () => state.setFiltroCursoInicio('Todos'),
                  child: Text(
                    'Limpar filtro',
                    style: AppTheme.caption(
                      color: AppTheme.primaryOrange,
                      fontSize: 11,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          if (jovensFiltrados.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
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
                    'Nenhum jovem matriculado em "$filtroAtual" ainda.',
                    style: AppTheme.body(color: AppTheme.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...jovensFiltrados.map(
              (jovem) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _RecentJovemCard(
                  jovem: jovem,
                  onTap: () => state.abrirDetalhesJovem(jovem),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _formatMilhar(int valor) {
    final s = valor.toString();
    if (s.length <= 3) return s;
    return '${s.substring(0, s.length - 3)}.${s.substring(s.length - 3)}';
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final double valueFontSize;
  final String subtitle;
  final Color subtitleColor;
  final bool showUpArrow;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final VoidCallback onTap;

  const _MetricCard({
    required this.title,
    required this.value,
    this.valueFontSize = 24,
    required this.subtitle,
    required this.subtitleColor,
    this.showUpArrow = false,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 108),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderColor),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppTheme.caption(
                      color: AppTheme.textSecondary,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(icon, color: iconColor, size: 17),
                ),
              ],
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: AppTheme.h1(
                  color: AppTheme.textPrimary,
                  fontSize: valueFontSize,
                ),
                maxLines: 1,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                if (showUpArrow) ...[
                  const Icon(
                    Icons.arrow_upward_rounded,
                    size: 11,
                    color: AppTheme.successGreen,
                  ),
                  const SizedBox(width: 2),
                ],
                Expanded(
                  child: Text(
                    subtitle,
                    style: AppTheme.caption(
                      color: subtitleColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CourseFilterChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _CourseFilterChip({
    required this.label,
    this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryTeal : AppTheme.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primaryTeal : AppTheme.borderColor,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 13,
                color: isSelected ? AppTheme.white : AppTheme.textSecondary,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: AppTheme.caption(
                color: isSelected ? AppTheme.white : AppTheme.textSecondary,
                fontSize: 10.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentJovemCard extends StatelessWidget {
  final JovemModel jovem;
  final VoidCallback onTap;

  const _RecentJovemCard({
    required this.jovem,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
            SizedBox(
              width: 48,
              height: 48,
              child: Stack(
                children: [
                  CcbAvatarImage(
                    avatarSource: jovem.avatarAsset,
                    size: 40,
                    borderRadius: 10,
                  ),
                  Positioned(
                    right: 2,
                    bottom: 2,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: jovem.statusAtivo
                            ? AppTheme.successGreen
                            : AppTheme.warningAmber,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    jovem.nomeCompleto,
                    style: AppTheme.h3(fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(
                        Icons.cake_outlined,
                        size: 12,
                        color: AppTheme.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${jovem.idade} anos',
                        style: AppTheme.body(
                          color: AppTheme.textSecondary,
                          fontSize: 10.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppTheme.textSecondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.location_on_outlined,
                        size: 12,
                        color: AppTheme.textSecondary,
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          jovem.bairro,
                          style: AppTheme.body(
                            color: AppTheme.textSecondary,
                            fontSize: 10.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppTheme.primaryBlueLight,
                borderRadius: BorderRadius.circular(5),
              ),
              child: const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppTheme.slate900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
