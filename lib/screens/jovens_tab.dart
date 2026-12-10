import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/ccb_common_widgets.dart';

/// Tela "Jovens" (node 3:6) com sistema de filtros 100% funcional, intuitivo e visualmente claro:
/// - Sem filtro por etnia
/// - Ao clicar em "Todos": mostra todos os jovens
/// - Ao clicar em "Nome": alterna ordenação A→Z e Z→A imediatamente com indicador visual
/// - Ao clicar em "Curso": já filtra imediatamente pelo primeiro curso ("Trança afro") e permite trocar de curso nos sub-chips
/// - Ao clicar em "Bairro": já filtra imediatamente pelo bairro ("Berardo") e permite trocar de bairro nos sub-chips
/// - Ao clicar em "Renda": já filtra imediatamente por faixa ("Até R$ 600") ou ordena por menor renda
class JovensTab extends StatelessWidget {
  const JovensTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final busca = state.buscaJovens.trim().toLowerCase();
    final categoria = state.filtroCategoriaJovens;
    final subValor = state.subFiltroValorJovens;

    // 1. Filtra pela barra de busca
    List<JovemModel> lista = state.jovens.where((j) {
      if (busca.isEmpty) return true;
      return j.nomeCompleto.toLowerCase().contains(busca) ||
          j.responsavelFamiliar.toLowerCase().contains(busca) ||
          j.cursoNome.toLowerCase().contains(busca) ||
          j.bairro.toLowerCase().contains(busca) ||
          j.nis.toLowerCase().contains(busca);
    }).toList();

    // 2. Aplica o filtro e ordenação de cada categoria selecionada
    if (categoria == 'Nome') {
      if (subValor == 'Z → A') {
        lista.sort((a, b) => b.nomeCompleto.compareTo(a.nomeCompleto));
      } else {
        lista.sort((a, b) => a.nomeCompleto.compareTo(b.nomeCompleto));
      }
    } else if (categoria == 'Curso') {
      if (subValor != 'Todos os cursos') {
        lista = lista.where((j) {
          final c = j.cursoNome.toLowerCase();
          final tag = j.cursoTagCurta.toLowerCase();
          final target = subValor.toLowerCase();
          return c.contains(target) || tag == target;
        }).toList();
      } else {
        lista.sort((a, b) => a.cursoNome.compareTo(b.cursoNome));
      }
    } else if (categoria == 'Bairro') {
      if (subValor != 'Todos os bairros') {
        lista = lista
            .where((j) => j.bairro.toLowerCase() == subValor.toLowerCase())
            .toList();
      } else {
        lista.sort((a, b) => a.bairro.compareTo(b.bairro));
      }
    } else if (categoria == 'Renda') {
      if (subValor == 'Até R\$ 600') {
        lista = lista.where((j) => j.rendaFamiliar <= 600).toList();
      } else if (subValor == 'R\$ 601 a R\$ 900') {
        lista = lista
            .where((j) => j.rendaFamiliar > 600 && j.rendaFamiliar <= 900)
            .toList();
      } else if (subValor == 'Acima de R\$ 900') {
        lista = lista.where((j) => j.rendaFamiliar > 900).toList();
      }
      lista.sort((a, b) => a.rendaFamiliar.compareTo(b.rendaFamiliar));
    }

    const categorias = ['Todos', 'Nome', 'Curso', 'Bairro', 'Renda'];

    List<String> subOpcoes = [];
    if (categoria == 'Nome') {
      subOpcoes = ['A → Z', 'Z → A'];
    } else if (categoria == 'Curso') {
      subOpcoes = [
        'Trança afro',
        'Robótica',
        'Inglês',
        'Barbearia',
        'Mercado',
        'Todos os cursos',
      ];
    } else if (categoria == 'Bairro') {
      final bairrosUnicos =
          state.jovens.map((j) => j.bairro).toSet().toList()..sort();
      subOpcoes = [...bairrosUnicos, 'Todos os bairros'];
    } else if (categoria == 'Renda') {
      subOpcoes = [
        'Até R\$ 600',
        'R\$ 601 a R\$ 900',
        'Acima de R\$ 900',
        'Menor → Maior',
      ];
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Barra de busca arredondada
          Container(
            height: 42,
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
                    onChanged: state.setBuscaJovens,
                    style: AppTheme.body(
                      color: AppTheme.textPrimary,
                      fontSize: 12.5,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Buscar por Nome, Curso, NIS ou Bairro...',
                      hintStyle: AppTheme.caption(
                        color: AppTheme.textSecondary,
                        fontSize: 11.5,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
                if (busca.isNotEmpty)
                  GestureDetector(
                    onTap: () => state.setBuscaJovens(''),
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: AppTheme.textSecondary,
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Chips principais de filtro: Todos | Nome | Curso | Bairro | Renda
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: categorias.map((cat) {
                final selected = categoria == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      // Ao clicar em um filtro, já aplica imediatamente uma opção real para a lista mudar na hora!
                      String defaultSub = 'Todos';
                      if (cat == 'Nome') {
                        defaultSub = (categoria == 'Nome' && subValor == 'A → Z')
                            ? 'Z → A'
                            : 'A → Z';
                      } else if (cat == 'Curso') {
                        defaultSub = 'Trança afro';
                      } else if (cat == 'Bairro') {
                        defaultSub = 'Berardo';
                      } else if (cat == 'Renda') {
                        defaultSub = 'Até R\$ 600';
                      }
                      state.setFiltroCategoriaJovens(cat, subValor: defaultSub);
                    },
                    child: Container(
                      height: 30,
                      padding: const EdgeInsets.symmetric(horizontal: 15),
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
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            cat,
                            style: AppTheme.caption(
                              color: selected
                                  ? AppTheme.white
                                  : AppTheme.textPrimary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (cat != 'Todos') ...[
                            const SizedBox(width: 3),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 14,
                              color: selected
                                  ? AppTheme.white
                                  : AppTheme.textSecondary,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Sub-chips interativos quando o usuário escolhe Nome, Curso, Bairro ou Renda
          if (subOpcoes.isNotEmpty) ...[
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: subOpcoes.map((op) {
                  final isSubSelected = subValor == op;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: GestureDetector(
                      onTap: () => state.setSubFiltroValorJovens(op),
                      child: Container(
                        height: 26,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: isSubSelected
                              ? AppTheme.primaryOrange
                              : AppTheme.inputBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSubSelected
                                ? AppTheme.primaryOrange
                                : AppTheme.borderColor,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          op,
                          style: AppTheme.caption(
                            color: isSubSelected
                                ? AppTheme.white
                                : AppTheme.textPrimary,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          const SizedBox(height: 14),

          // Indicador de resultados encontrados + botão limpar filtro
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  categoria == 'Todos'
                      ? 'Exibindo todos os ${lista.length} jovens'
                      : 'Filtro: $categoria ($subValor) • ${lista.length} resultado(s)',
                  style: AppTheme.caption(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (categoria != 'Todos' || busca.isNotEmpty) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    state.setBuscaJovens('');
                    state.setFiltroCategoriaJovens('Todos');
                  },
                  child: Text(
                    'Limpar filtro',
                    style: AppTheme.label(
                      color: AppTheme.primaryOrange,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ],
          ),

          const SizedBox(height: 12),

          if (lista.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.borderColor),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.person_search_rounded,
                    color: AppTheme.primaryTeal,
                    size: 36,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Nenhum jovem encontrado para "$subValor".',
                    style: AppTheme.body(color: AppTheme.textSecondary),
                  ),
                ],
              ),
            )
          else
            ...lista.map(
              (jovem) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _JovemListCard(
                  jovem: jovem,
                  onTap: () => state.abrirDetalhesJovem(jovem),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _JovemListCard extends StatelessWidget {
  final JovemModel jovem;
  final VoidCallback onTap;

  const _JovemListCard({
    required this.jovem,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 88),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                      decoration: const BoxDecoration(
                        color: AppTheme.successGreen,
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
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    jovem.nomeCompleto,
                    style: AppTheme.h3(
                      color: AppTheme.textPrimary,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Resp: ${jovem.responsavelFamiliar}',
                          style: AppTheme.body(
                            color: AppTheme.textSecondary,
                            fontSize: 10,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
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
                      Text(
                        jovem.rendaFormatada,
                        style: AppTheme.body(
                          color: AppTheme.textSecondary,
                          fontSize: 10,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 5,
                    runSpacing: 4,
                    children: [
                      // Tag do Curso clicável -> abre detalhes daquele curso específico!
                      GestureDetector(
                        onTap: () {
                          final cursoObj = state.cursos
                              .where(
                                (c) =>
                                    c.nome.toLowerCase() ==
                                        jovem.cursoNome.toLowerCase() ||
                                    jovem.cursoNome
                                        .toLowerCase()
                                        .contains(c.nomeCurto.toLowerCase()),
                              )
                              .firstOrNull;
                          if (cursoObj != null) {
                            state.abrirDetalhesCurso(cursoObj);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryTealLight,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            jovem.cursoTagCurta,
                            style: AppTheme.caption(
                              color: AppTheme.primaryBlue,
                              fontSize: 8.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      // Tag do Bairro clicável -> filtra por aquele bairro!
                      GestureDetector(
                        onTap: () => state.setFiltroCategoriaJovens(
                          'Bairro',
                          subValor: jovem.bairro,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.inputBg,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppTheme.borderColor),
                          ),
                          child: Text(
                            jovem.bairro,
                            style: AppTheme.caption(
                              color: AppTheme.textPrimary,
                              fontSize: 8.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryBlueLight,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'NIS: ${jovem.nis}',
                          style: AppTheme.caption(
                            color: AppTheme.primaryBlue,
                            fontSize: 8.0,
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
            GestureDetector(
              onTap: onTap,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlueLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.badge_rounded,
                  size: 16,
                  color: AppTheme.slate900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
