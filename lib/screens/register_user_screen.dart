import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/input_formatters.dart';
import 'main_shell_screen.dart';

/// Tela de Cadastro de Usuário ("Crie sua conta" - node 136:19) redesenhada e calibrada
/// para que TODO o formulário, o botão laranja "Criar minha conta" e o link "Já tem uma conta? Entrar"
/// fiquem 100% visíveis na tela sem cortar nada embaixo!
class RegisterUserScreen extends StatefulWidget {
  const RegisterUserScreen({super.key});

  @override
  State<RegisterUserScreen> createState() => _RegisterUserScreenState();
}

class _RegisterUserScreenState extends State<RegisterUserScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _passFocus = FocusNode();
  final _confirmFocus = FocusNode();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _acceptTerms = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    for (final node in [
      _nameFocus,
      _emailFocus,
      _phoneFocus,
      _passFocus,
      _confirmFocus,
    ]) {
      node.addListener(() => setState(() {}));
    }
    _passwordController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _passFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aceite os Termos de uso para continuar.'),
        ),
      );
      return;
    }

    if (_passwordController.text.isNotEmpty &&
        _confirmPasswordController.text.isNotEmpty &&
        _passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('As senhas digitadas não conferem.')),
      );
      return;
    }

    setState(() => _submitting = true);
    final nome = _nameController.text.trim().isEmpty
        ? 'Assistente Social'
        : _nameController.text.trim();
    final email = _emailController.text.trim().isEmpty
        ? 'assistente@ccbsocial.org.br'
        : _emailController.text.trim();

    await AppState.instance.signUp(
      nomeCompleto: nome,
      email: email,
      telefone: _phoneController.text.trim().isEmpty
          ? '(81) 99888-7766'
          : _phoneController.text.trim(),
      password: _passwordController.text.isEmpty
          ? '12345678'
          : _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainShellScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final isDark = AppTheme.isDark;
        final senhaAtual = _passwordController.text;
        final tem8Chars = senhaAtual.length >= 8;

        return Scaffold(
          backgroundColor: AppTheme.scaffoldBg,
          body: SafeArea(
            top: false,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  // CABEÇALHO COMPACTO E ELEGANTE (node 136:20 do Figma)
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 224,
                        decoration: BoxDecoration(
                          gradient: AppTheme.headerGradient,
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(32),
                            bottomRight: Radius.circular(32),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primaryBlue.withOpacity(0.24),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: SafeArea(
                          bottom: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Linha 1: Logo CCB Social à esquerda (igual ao Figma!) + Botão Voltar à direita
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      width: 186,
                                      height: 52,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.white,
                                        borderRadius: BorderRadius.circular(18),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.14),
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Image.asset(
                                        'assets/images/logo_ccb.png',
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => Navigator.of(context).pop(),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.18),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color:
                                                Colors.white.withOpacity(0.24),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.arrow_back_ios_new_rounded,
                                              color: Colors.white,
                                              size: 12,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Voltar',
                                              style: AppTheme.label(
                                                color: Colors.white,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  'Crie sua conta',
                                  style: AppTheme.h1(
                                    color: AppTheme.white,
                                    fontSize: 25,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Faça parte do CCB Social Berardo.',
                                  style: AppTheme.body(
                                    color: Colors.white.withOpacity(0.92),
                                    fontSize: 13.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Card do Formulário de Cadastro (todos os 5 campos do Figma + botão laranja 100% visível!)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 192, 20, 0),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                          decoration: BoxDecoration(
                            color: AppTheme.cardBg,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: isDark
                                  ? AppTheme.borderColor
                                  : AppTheme.slate200,
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black
                                    .withOpacity(isDark ? 0.35 : 0.08),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 1. Nome completo
                              Text(
                                'Nome completo',
                                style: AppTheme.label(fontSize: 12),
                              ),
                              const SizedBox(height: 5),
                              _ModernRegisterInput(
                                controller: _nameController,
                                focusNode: _nameFocus,
                                hintText: 'Como você se chama?',
                                prefixIcon: Icons.person_outline_rounded,
                              ),
                              const SizedBox(height: 11),

                              // 2. E-mail
                              Text(
                                'E-mail',
                                style: AppTheme.label(fontSize: 12),
                              ),
                              const SizedBox(height: 5),
                              _ModernRegisterInput(
                                controller: _emailController,
                                focusNode: _emailFocus,
                                hintText: 'seunome@exemplo.com',
                                prefixIcon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                              ),
                              const SizedBox(height: 11),

                              // 3. Telefone / WhatsApp
                              Text(
                                'Telefone / WhatsApp',
                                style: AppTheme.label(fontSize: 12),
                              ),
                              const SizedBox(height: 5),
                              _ModernRegisterInput(
                                controller: _phoneController,
                                focusNode: _phoneFocus,
                                hintText: '(81) 99999-9999',
                                prefixIcon: Icons.phone_outlined,
                                keyboardType: TextInputType.phone,
                                inputFormatters: [CcbMaskFormatter.telefone()],
                              ),
                              const SizedBox(height: 11),

                              // 4. Senha
                              Text(
                                'Senha',
                                style: AppTheme.label(fontSize: 12),
                              ),
                              const SizedBox(height: 5),
                              _ModernRegisterInput(
                                controller: _passwordController,
                                focusNode: _passFocus,
                                hintText: 'Crie uma senha',
                                prefixIcon: Icons.lock_outline_rounded,
                                obscureText: _obscurePassword,
                                suffix: GestureDetector(
                                  onTap: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        size: 16,
                                        color: AppTheme.primaryTeal,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        _obscurePassword
                                            ? 'Mostrar'
                                            : 'Ocultar',
                                        style: AppTheme.label(
                                          color: AppTheme.primaryTeal,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    tem8Chars
                                        ? Icons.check_circle_rounded
                                        : Icons.info_outline_rounded,
                                    size: 13,
                                    color: tem8Chars
                                        ? AppTheme.successGreen
                                        : AppTheme.textSecondary,
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(
                                      'Use pelo menos 8 caracteres, letras e números.',
                                      style: AppTheme.body(
                                        color: tem8Chars
                                            ? AppTheme.successGreen
                                            : AppTheme.textSecondary,
                                        fontSize: 10.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // 5. Confirmar senha
                              Text(
                                'Confirmar senha',
                                style: AppTheme.label(fontSize: 12),
                              ),
                              const SizedBox(height: 5),
                              _ModernRegisterInput(
                                controller: _confirmPasswordController,
                                focusNode: _confirmFocus,
                                hintText: 'Repita sua senha',
                                prefixIcon: Icons.verified_user_outlined,
                                obscureText: _obscureConfirm,
                                suffix: GestureDetector(
                                  onTap: () => setState(
                                    () => _obscureConfirm = !_obscureConfirm,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _obscureConfirm
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        size: 16,
                                        color: AppTheme.primaryTeal,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        _obscureConfirm ? 'Mostrar' : 'Ocultar',
                                        style: AppTheme.label(
                                          color: AppTheme.primaryTeal,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 12),

                              // Aceite dos termos
                              GestureDetector(
                                onTap: () => setState(
                                  () => _acceptTerms = !_acceptTerms,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 18,
                                      height: 18,
                                      decoration: BoxDecoration(
                                        color: _acceptTerms
                                            ? AppTheme.primaryTeal
                                            : AppTheme.cardBg,
                                        borderRadius: BorderRadius.circular(5),
                                        border: Border.all(
                                          color: _acceptTerms
                                              ? AppTheme.primaryTeal
                                              : AppTheme.slate500,
                                        ),
                                      ),
                                      child: _acceptTerms
                                          ? const Icon(
                                              Icons.check_rounded,
                                              size: 13,
                                              color: AppTheme.white,
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: RichText(
                                        text: TextSpan(
                                          style: AppTheme.body(
                                            color: AppTheme.textSecondary,
                                            fontSize: 11.5,
                                          ),
                                          children: [
                                            const TextSpan(
                                              text: 'Li e aceito os ',
                                            ),
                                            TextSpan(
                                              text: 'Termos de uso',
                                              style: AppTheme.label(
                                                color: AppTheme.primaryTeal,
                                                fontSize: 11.5,
                                              ),
                                            ),
                                            const TextSpan(text: ' e a '),
                                            TextSpan(
                                              text: 'Política de privacidade',
                                              style: AppTheme.label(
                                                color: AppTheme.primaryTeal,
                                                fontSize: 11.5,
                                              ),
                                            ),
                                            const TextSpan(text: '.'),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 16),

                              // BOTÃO LARANJA "Criar minha conta" — 100% VISÍVEL NA TELA!
                              Container(
                                width: double.infinity,
                                height: 48,
                                decoration: BoxDecoration(
                                  gradient: AppTheme.orangeButtonGradient,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.primaryOrange
                                          .withOpacity(0.32),
                                      blurRadius: 14,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    onTap: _submitting ? null : _handleSignUp,
                                    child: Center(
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            _submitting
                                                ? 'Criando conta...'
                                                : 'Criar minha conta',
                                            style: AppTheme.h3(
                                              color: AppTheme.white,
                                              fontSize: 14.5,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          const Icon(
                                            Icons.arrow_forward_rounded,
                                            color: AppTheme.white,
                                            size: 18,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Já tem uma conta? Entrar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Já tem uma conta? ',
                        style: AppTheme.body(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Text(
                          'Entrar',
                          style: AppTheme.label(
                            color: AppTheme.primaryTeal,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      'CCB Social Berardo • Cuidando da comunidade',
                      style: AppTheme.body(
                        color: AppTheme.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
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
}

class _ModernRegisterInput extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hintText;
  final IconData prefixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? suffix;

  const _ModernRegisterInput({
    required this.controller,
    this.focusNode,
    required this.hintText,
    required this.prefixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.inputFormatters,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    final isFocused = focusNode?.hasFocus ?? false;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: 43,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: isFocused ? AppTheme.cardBg : AppTheme.inputBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isFocused ? AppTheme.primaryTeal : AppTheme.inputBorderColor,
          width: isFocused ? 1.8 : 1.0,
        ),
      ),
      child: Row(
        children: [
          Icon(
            prefixIcon,
            size: 18,
            color: isFocused ? AppTheme.primaryTeal : AppTheme.textSecondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              obscureText: obscureText,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              style: AppTheme.body(
                color: AppTheme.textPrimary,
                fontSize: 13.5,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: AppTheme.body(
                  color: AppTheme.textSecondary.withOpacity(0.75),
                  fontSize: 13,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (suffix != null) suffix!,
        ],
      ),
    );
  }
}
