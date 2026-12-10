import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/splash_screen.dart';
import 'services/app_state.dart';
import 'services/supabase_config.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  await SupabaseConfig.initialize();
  await AppState.instance.loadInitialData();

  runApp(const CcbSocialApp());
}

/// Permite rolar qualquer tela tanto com o dedo (celular), quanto com a rodinha
/// do mouse ou clicando e arrastando com o mouse no PC!
class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

class CcbSocialApp extends StatelessWidget {
  const CcbSocialApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return MaterialApp(
          title: 'CCB Social Berardo',
          debugShowCheckedModeBanner: false,
          scrollBehavior: AppScrollBehavior(),
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: state.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            // Limita o fator de escala de fonte do sistema Android para que textos
            // nunca estourem blocos, cards ou botões em celulares com fonte grande.
            final safeScaler = mq.textScaler.clamp(
              minScaleFactor: 0.85,
              maxScaleFactor: 1.05,
            );
            // Quando aberto no PC/Navegador (tela larga), exibe dentro de um frame de celular (430px)
            if (mq.size.width > 520) {
              return Container(
                color: const Color(0xFF0F172A),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Container(
                  width: 430,
                  height: mq.size.height > 932 ? 932 : mq.size.height - 32,
                  decoration: BoxDecoration(
                    color: AppTheme.scaffoldBg,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.18),
                      width: 4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.45),
                        blurRadius: 32,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: MediaQuery(
                      data: mq.copyWith(
                        textScaler: safeScaler,
                        size: Size(
                          430,
                          mq.size.height > 932 ? 932 : mq.size.height - 32,
                        ),
                      ),
                      child: child ?? const SizedBox.shrink(),
                    ),
                  ),
                ),
              );
            }
            return MediaQuery(
              data: mq.copyWith(textScaler: safeScaler),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: const SplashScreen(),
        );
      },
    );
  }
}
