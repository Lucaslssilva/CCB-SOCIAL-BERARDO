import 'package:flutter/material.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/ccb_common_widgets.dart';
import 'cadastro_tab.dart';
import 'cestas_tab.dart';
import 'cursos_tab.dart';
import 'familias_view.dart';
import 'inicio_tab.dart';
import 'jovem_detalhes_view.dart';
import 'jovens_tab.dart';
import 'relatorios_scfv_view.dart';

/// Estrutura principal com o cabeçalho CCB Social Berardo, área de conteúdo
/// (Início, Jovens / Detalhes do Jovem, Cadastro, Cursos e Cestas Básicas)
/// e barra de navegação inferior fixa.
class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return PopScope(
          canPop: state.jovemEmDetalhes == null &&
              state.cestaEmDetalhes == null &&
              !state.exibindoFamilias &&
              !state.exibindoRelatorios &&
              state.cursoSubScreen == CursoSubScreen.lista &&
              state.selectedTabIndex == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            if (state.jovemEmDetalhes != null) {
              state.fecharDetalhesJovem();
            } else if (state.cestaEmDetalhes != null) {
              state.fecharDetalhesCesta();
            } else if (state.exibindoFamilias) {
              state.fecharFamiliasView();
            } else if (state.exibindoRelatorios) {
              state.fecharRelatoriosView();
            } else if (state.cursoSubScreen != CursoSubScreen.lista) {
              state.voltarParaListaCursos();
            } else if (state.selectedTabIndex != 0) {
              state.setTabIndex(0);
            }
          },
          child: Scaffold(
            backgroundColor: AppTheme.scaffoldBg,
            body: Column(
              key: ValueKey('shell_theme_${state.isDarkMode}'),
              children: [
                CcbHeader(key: ValueKey('header_${state.isDarkMode}')),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    reverseDuration: const Duration(milliseconds: 160),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      final slide = Tween<Offset>(
                        begin: const Offset(0.0, 0.025),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutCubic,
                        ),
                      );
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: slide,
                          child: child,
                        ),
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey(_currentViewKey(state)),
                      child: _buildCurrentBody(state),
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: CcbBottomNavBar(
              currentIndex: state.selectedTabIndex,
              onTap: state.setTabIndex,
            ),
          ),
        );
      },
    );
  }

  String _currentViewKey(AppState state) {
    final theme = state.isDarkMode ? 'dark' : 'light';
    if (state.jovemEmDetalhes != null) {
      return 'jovem_${state.jovemEmDetalhes!.id}_$theme';
    }
    if (state.exibindoFamilias) {
      return 'familias_$theme';
    }
    if (state.exibindoRelatorios) {
      return 'relatorios_$theme';
    }
    if (state.selectedTabIndex == 3) {
      return 'tab_3_${state.cursoSubScreen.name}_${state.cursoSelecionado?.id ?? ''}_$theme';
    }
    if (state.selectedTabIndex == 4 && state.cestaEmDetalhes != null) {
      return 'tab_4_cesta_${state.cestaEmDetalhes!.id}_$theme';
    }
    return 'tab_${state.selectedTabIndex}_$theme';
  }

  // IMPORTANTE: as telas NÃO podem ser `const`, senão o Flutter reaproveita a
  // instância antiga e não redesenha quando um filtro/estado muda.
  Widget _buildCurrentBody(AppState state) {
    if (state.jovemEmDetalhes != null) {
      return JovemDetalhesView(jovem: state.jovemEmDetalhes!);
    }
    if (state.exibindoFamilias) {
      // ignore: prefer_const_constructors
      return FamiliasView();
    }
    if (state.exibindoRelatorios) {
      // ignore: prefer_const_constructors
      return RelatoriosScfvView();
    }

    switch (state.selectedTabIndex) {
      case 0:
        // ignore: prefer_const_constructors
        return InicioTab();
      case 1:
        // ignore: prefer_const_constructors
        return JovensTab();
      case 2:
        return CadastroTab(jovemParaEditar: state.jovemEmEdicao);
      case 3:
        // ignore: prefer_const_constructors
        return CursosTab();
      case 4:
        // ignore: prefer_const_constructors
        return CestasTab();
      default:
        // ignore: prefer_const_constructors
        return InicioTab();
    }
  }
}

