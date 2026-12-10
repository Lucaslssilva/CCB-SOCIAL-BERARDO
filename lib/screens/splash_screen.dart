import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

/// Tela de Splash animada que faz a transição suave entre os quadros
/// "Splash - Início" (logo 110x31) e "Splash - Final" (logo 260x75) do Figma
/// sobre o fundo azul #2B4C7E.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    // Inicia em "Splash - Início" (110x31) e anima para "Splash - Final" (260x75)
    Timer(const Duration(milliseconds: 450), () {
      if (mounted) {
        setState(() {
          _expanded = true;
        });
      }
    });

    // Após exibir o Splash Final, navega para a tela de Login
    Timer(const Duration(milliseconds: 2400), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 450),
            pageBuilder: (_, __, ___) => const LoginScreen(),
            transitionsBuilder: (_, animation, __, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBlue,
      body: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutBack,
          width: _expanded ? 260 : 110,
          height: _expanded ? 75 : 31,
          padding: EdgeInsets.symmetric(
            horizontal: _expanded ? 12 : 6,
            vertical: _expanded ? 6 : 2,
          ),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 700),
            opacity: _expanded ? 1.0 : 0.35,
            child: Image.asset(
              'assets/images/logo_ccb.png',
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}

