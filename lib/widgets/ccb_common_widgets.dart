import 'dart:convert';
import 'package:flutter/material.dart';
import '../screens/login_screen.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

/// Cabeçalho superior CCB Social Berardo fiel ao Figma:
/// - Sem badges de banco de dados
/// - Botão Lua/Sol: Alterna entre Modo Escuro e Modo Claro em tempo real!
/// - Botão Sino: Abre a Central de Notificações interativa (clicar na notificação leva para a tela correspondente!)
/// - Botão Perfil: Abre o Painel do Assistente Social (editar perfil, estatísticas da unidade e botão Sair/Logout)
class CcbHeader extends StatelessWidget {
  final VoidCallback? onProfileTap;

  const CcbHeader({
    super.key,
    this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final isDark = state.isDarkMode;
    final unread = state.notificacoesNaoLidas;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppTheme.headerGradient,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(AppTheme.radiusHeaderBottom),
          bottomRight: Radius.circular(AppTheme.radiusHeaderBottom),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Linha superior: Logo CCB Social Berardo + Botão Modo Escuro + Botão Notificações
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: GestureDetector(
                      onTap: () => state.setTabIndex(0),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 200),
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Image.asset(
                            'assets/images/logo_ccb.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Botão Modo Escuro / Modo Claro funcional
                      GestureDetector(
                        onTap: () async {
                          await state.toggleDarkMode();
                        },
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppTheme.white.withOpacity(0.22),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isDark
                                ? Icons.light_mode_rounded
                                : Icons.dark_mode_rounded,
                            color: isDark
                                ? AppTheme.warningAmber
                                : Colors.black87,
                            size: 19,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Botão Sino de Notificações funcional
                      GestureDetector(
                        onTap: () => _showNotificationsSheet(context),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppTheme.white.withOpacity(0.22),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Icon(
                                Icons.notifications_rounded,
                                color: isDark ? AppTheme.white : Colors.black87,
                                size: 19,
                              ),
                              if (unread > 0)
                                Positioned(
                                  top: 7,
                                  right: 7,
                                  child: Container(
                                    width: 7,
                                    height: 7,
                                    decoration: const BoxDecoration(
                                      color: AppTheme.primaryOrange,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Linha inferior: Saudação "Olá, Assistente Social!" + Ícone de perfil clicável
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Olá, ${state.usuarioNome}!',
                          style: AppTheme.h1(
                            color: AppTheme.white,
                            fontSize: 23,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'CCB Social Berardo',
                          style: AppTheme.label(
                            color: AppTheme.white,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: onProfileTap ?? () => _showProfileSheet(context),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: Colors.black,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        color: AppTheme.primaryTeal,
                        size: 30,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNotificationsSheet(BuildContext context) {
    final state = AppState.instance;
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
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.notifications_active_rounded,
                          color: AppTheme.primaryOrange,
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Notificações CCB Social',
                          style: AppTheme.h2(fontSize: 18),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () {
                        state.marcarTodasNotificacoesComoLidas();
                        Navigator.pop(ctx);
                      },
                      child: Text(
                        'Marcar lidas',
                        style: AppTheme.label(
                          color: AppTheme.primaryTeal,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...state.notificacoes.take(5).map((notif) {
                  IconData icone = Icons.assignment_ind_rounded;
                  Color cor = AppTheme.primaryTeal;
                  Color bg = AppTheme.primaryTealLight;
                  if (notif.tipo == 'cesta') {
                    icone = Icons.shopping_basket_rounded;
                    cor = AppTheme.primaryOrange;
                    bg = AppTheme.primaryOrangeLight;
                  } else if (notif.tipo == 'curso') {
                    icone = Icons.school_rounded;
                    cor = AppTheme.primaryBlue;
                    bg = AppTheme.primaryBlueLight;
                  }

                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      state.marcarNotificacaoComoLida(notif.id);
                      Navigator.pop(ctx);
                      if (notif.tipo == 'cesta') {
                        state.setTabIndex(4);
                      } else if (notif.tipo == 'curso') {
                        state.setTabIndex(3);
                      } else {
                        state.setTabIndex(1);
                      }
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: notif.lida
                            ? AppTheme.inputBg.withOpacity(0.5)
                            : AppTheme.inputBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.borderColor),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(icone, color: cor, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        notif.titulo,
                                        style: AppTheme.h3(fontSize: 13),
                                      ),
                                    ),
                                    if (!notif.lida)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AppTheme.primaryOrange,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  notif.descricao,
                                  style: AppTheme.body(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  notif.horario,
                                  style: AppTheme.caption(
                                    color: AppTheme.primaryTeal,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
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
        );
      },
    );
  }

  void _showProfileSheet(BuildContext context) {
    final state = AppState.instance;
    final nomeCtrl = TextEditingController(text: state.usuarioNome);
    final emailCtrl = TextEditingController(text: state.usuarioEmail);
    final telCtrl = TextEditingController(text: state.usuarioTelefone);
    final cargoCtrl = TextEditingController(text: state.usuarioCargo);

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
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: const BoxDecoration(
                          color: Colors.black,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person_rounded,
                          color: AppTheme.primaryTeal,
                          size: 36,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.usuarioNome,
                              style: AppTheme.h2(fontSize: 18),
                            ),
                            Text(
                              state.usuarioUnidade,
                              style: AppTheme.body(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Switch rápido de Modo Escuro dentro do Perfil
                      IconButton(
                        tooltip: 'Alternar Modo Escuro',
                        onPressed: () {
                          state.toggleDarkMode();
                          Navigator.pop(ctx);
                        },
                        icon: Icon(
                          state.isDarkMode
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                          color: AppTheme.primaryTeal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Nome de Exibição', style: AppTheme.label(fontSize: 12)),
                  const SizedBox(height: 6),
                  _buildModalField(nomeCtrl, 'Ex: Assistente Social'),
                  const SizedBox(height: 10),
                  Text(
                    'Cargo / Registro Profissional',
                    style: AppTheme.label(fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  _buildModalField(cargoCtrl, 'Assistente Social • CRESS/PE'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'E-mail Institucional',
                              style: AppTheme.label(fontSize: 12),
                            ),
                            const SizedBox(height: 6),
                            _buildModalField(
                              emailCtrl,
                              'assistente@ccbsocial.org.br',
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
                              'Telefone / Ramal',
                              style: AppTheme.label(fontSize: 12),
                            ),
                            const SizedBox(height: 6),
                            _buildModalField(telCtrl, '(81) 99888-7766'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  CcbOrangeButton(
                    label: 'Salvar Dados do Perfil',
                    icon: Icons.check_circle_outline_rounded,
                    textColor: AppTheme.slate900,
                    onPressed: () async {
                      await state.atualizarPerfilUsuario(
                        nome: nomeCtrl.text,
                        email: emailCtrl.text,
                        telefone: telCtrl.text,
                        cargo: cargoCtrl.text,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                          (route) => false,
                        );
                      },
                      icon: const Icon(
                        Icons.logout_rounded,
                        size: 18,
                        color: AppTheme.navRed,
                      ),
                      label: Text(
                        'Sair da conta (Voltar ao Login)',
                        style: AppTheme.label(
                          color: AppTheme.navRed,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildModalField(TextEditingController ctrl, String hint) {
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

/// Barra de navegação inferior com SafeArea dinâmica para NUNCA ficar embaixo
/// dos botões virtuais do Android (Voltar, Home, Recentes).
class CcbBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CcbBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;

    return Container(
      padding: EdgeInsets.only(bottom: bottomPadding > 0 ? bottomPadding : 6),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        border: Border(
          top: BorderSide(color: AppTheme.borderColor, width: 1.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        height: 72,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavBarItem(
              icon: Icons.pie_chart_rounded,
              label: 'Início',
              isSelected: currentIndex == 0,
              onTap: () => onTap(0),
            ),
            _NavBarItem(
              icon: Icons.groups_rounded,
              label: 'Jovens',
              isSelected: currentIndex == 1,
              onTap: () => onTap(1),
            ),
            _CenterRegisterNavItem(
              isSelected: currentIndex == 2,
              onTap: () => onTap(2),
            ),
            _NavBarItem(
              icon: Icons.school_rounded,
              label: 'Cursos',
              isSelected: currentIndex == 3,
              onTap: () => onTap(3),
            ),
            _NavBarItem(
              icon: Icons.shopping_basket_rounded,
              label: 'Cestas',
              isSelected: currentIndex == 4,
              onTap: () => onTap(4),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        isSelected ? AppTheme.primaryTeal : AppTheme.textSecondary;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(
                horizontal: isSelected ? 14 : 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.primaryTeal.withOpacity(0.13)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: AnimatedScale(
                scale: isSelected ? 1.08 : 1.0,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: Icon(icon, color: color, size: 23),
              ),
            ),
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  style: AppTheme.body(
                    color: color,
                    fontSize: 11.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterRegisterNavItem extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;

  const _CenterRegisterNavItem({
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.12 : 1.0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppTheme.navRed,
                  shape: BoxShape.circle,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppTheme.navRed.withOpacity(0.4),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: AppTheme.white,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(height: 3),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  style: AppTheme.body(
                    color: isSelected
                        ? AppTheme.primaryTeal
                        : AppTheme.textPrimary,
                    fontSize: 11.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                  ),
                  child: const Text(
                    'Cadastrar',
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Botão primário com gradiente laranja (#FF6B35 -> #FF8800).
class CcbOrangeButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color textColor;
  final double height;

  const CcbOrangeButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.textColor = AppTheme.white,
    this.height = 46,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        gradient: AppTheme.orangeButtonGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: textColor, size: 18),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      label,
                      style: AppTheme.h3(
                        color: textColor,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Diálogo padrão de confirmação antes de excluir ou remover um registro.
Future<bool> showConfirmarExclusaoDialog(
  BuildContext context, {
  required String titulo,
  required String mensagem,
  String textoConfirmar = 'Excluir',
}) async {
  final confirmado = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        backgroundColor: AppTheme.cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppTheme.borderColor),
        ),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppTheme.navRed.withOpacity(0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: AppTheme.navRed,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                titulo,
                style: AppTheme.h2(fontSize: 16.5),
              ),
            ),
          ],
        ),
        content: Text(
          mensagem,
          style: AppTheme.body(
            color: AppTheme.textSecondary,
            fontSize: 13,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Cancelar',
              style: AppTheme.label(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.navRed,
              foregroundColor: AppTheme.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              textoConfirmar,
              style: AppTheme.label(
                color: AppTheme.white,
                fontSize: 13,
              ),
            ),
          ),
        ],
      );
    },
  );
  return confirmado ?? false;
}

/// Badge de status da cesta básica CLICÁVEL.
/// Ao tocar, abre um seletor com: Entregue • Em andamento • Aguardando.
class CcbStatusCestaBadge extends StatelessWidget {
  final String status;
  final ValueChanged<String> onChanged;
  final double fontSize;

  const CcbStatusCestaBadge({
    super.key,
    required this.status,
    required this.onChanged,
    this.fontSize = 11.5,
  });

  static const opcoes = ['Entregue', 'Em andamento', 'Aguardando'];

  static Color corFundo(String s) {
    switch (s.toLowerCase()) {
      case 'entregue':
        return AppTheme.primaryTeal;
      case 'em andamento':
        return AppTheme.primaryOrange;
      default:
        return AppTheme.primaryBlue;
    }
  }

  static IconData icone(String s) {
    switch (s.toLowerCase()) {
      case 'entregue':
        return Icons.check_circle_rounded;
      case 'em andamento':
        return Icons.local_shipping_rounded;
      default:
        return Icons.schedule_rounded;
    }
  }

  void _abrirSeletor(BuildContext context) {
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
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Alterar status da cesta',
                  style: AppTheme.h2(fontSize: 17),
                ),
                const SizedBox(height: 4),
                Text(
                  'Ao marcar como "Entregue", a contagem de cestas soma +1.',
                  style: AppTheme.caption(fontSize: 11.5),
                ),
                const SizedBox(height: 14),
                ...opcoes.map((op) {
                  final atual = op.toLowerCase() == status.toLowerCase();
                  final cor = corFundo(op);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        Navigator.pop(ctx);
                        if (!atual) onChanged(op);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          color: atual
                              ? cor.withOpacity(0.14)
                              : AppTheme.inputBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: atual ? cor : AppTheme.borderColor,
                            width: atual ? 1.6 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(icone(op), color: cor, size: 22),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                op,
                                style: AppTheme.h3(fontSize: 14),
                              ),
                            ),
                            if (atual)
                              Icon(Icons.check_rounded, color: cor, size: 20),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cor = corFundo(status);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _abrirSeletor(context),
        child: Container(
          height: 28,
          padding: const EdgeInsets.only(left: 10, right: 6),
          decoration: BoxDecoration(
            color: cor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icone(status), size: 13, color: AppTheme.white),
              const SizedBox(width: 4),
              Text(
                status,
                style: AppTheme.caption(
                  color: AppTheme.white,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Icon(
                Icons.arrow_drop_down_rounded,
                size: 18,
                color: AppTheme.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Renderiza um avatar de beneficiário que pode ser:
/// - Uma foto enviada da Galeria ou Câmera (salva em Data URL base64 `data:image/...;base64,...`)
/// - Uma URL HTTP/HTTPS
/// - Um asset local (`assets/images/...`)
/// - Ou um avatar padrão com ícone de pessoa (`default_avatar`)
class CcbAvatarImage extends StatelessWidget {
  final String avatarSource;
  final double size;
  final double borderRadius;

  const CcbAvatarImage({
    super.key,
    required this.avatarSource,
    this.size = 40,
    this.borderRadius = 10,
  });

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (avatarSource.startsWith('data:image')) {
      try {
        final commaIdx = avatarSource.indexOf(',');
        final base64Part =
            commaIdx != -1 ? avatarSource.substring(commaIdx + 1) : avatarSource;
        final bytes = base64Decode(base64Part);
        child = Image.memory(
          bytes,
          width: size,
          height: size,
          fit: BoxFit.cover,
        );
      } catch (_) {
        child = _buildDefaultPlaceholder();
      }
    } else if (avatarSource.startsWith('http://') ||
        avatarSource.startsWith('https://')) {
      child = Image.network(
        avatarSource,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildDefaultPlaceholder(),
      );
    } else if (avatarSource.startsWith('assets/')) {
      child = Image.asset(
        avatarSource,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildDefaultPlaceholder(),
      );
    } else {
      child = _buildDefaultPlaceholder();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: size,
        height: size,
        child: child,
      ),
    );
  }

  Widget _buildDefaultPlaceholder() {
    return Container(
      width: size,
      height: size,
      color: AppTheme.primaryTealLight,
      alignment: Alignment.center,
      child: Icon(
        Icons.person_rounded,
        color: AppTheme.primaryTeal,
        size: size * 0.56,
      ),
    );
  }
}
