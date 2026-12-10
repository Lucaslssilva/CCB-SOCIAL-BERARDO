import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Gerenciador de conexão com o Supabase (PostgreSQL).
///
/// Você pode preencher suas credenciais diretamente nas constantes abaixo
/// OU configurar dentro do próprio aplicativo clicando no ícone de nuvem/configuração
/// no cabeçalho do app!
class SupabaseConfig {
  static const String defaultSupabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );
  static const String defaultSupabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static const String _prefUrlKey = 'ccb_supabase_url';
  static const String _prefAnonKey = 'ccb_supabase_anon_key';

  static bool _isInitialized = false;
  static String _currentUrl = defaultSupabaseUrl;
  static String _currentAnonKey = defaultSupabaseAnonKey;

  static bool get isConnected => _isInitialized;
  static String get currentUrl => _currentUrl;
  static String get currentAnonKey => _currentAnonKey;

  static SupabaseClient? get client =>
      _isInitialized ? Supabase.instance.client : null;

  /// Inicializa o Supabase na abertura do app caso haja URL e Anon Key configuradas.
  static Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedUrl = prefs.getString(_prefUrlKey)?.trim() ?? '';
      final savedKey = prefs.getString(_prefAnonKey)?.trim() ?? '';

      _currentUrl = savedUrl.isNotEmpty ? savedUrl : defaultSupabaseUrl;
      _currentAnonKey =
          savedKey.isNotEmpty ? savedKey : defaultSupabaseAnonKey;

      if (_currentUrl.isNotEmpty &&
          _currentAnonKey.isNotEmpty &&
          _currentUrl.startsWith('http')) {
        await Supabase.initialize(
          url: _currentUrl,
          anonKey: _currentAnonKey,
        );
        _isInitialized = true;
      }
    } catch (_) {
      _isInitialized = false;
    }
  }

  /// Salva novas credenciais do Supabase em tempo de execução.
  static Future<bool> saveCredentials({
    required String url,
    required String anonKey,
  }) async {
    final cleanUrl = url.trim();
    final cleanKey = anonKey.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefUrlKey, cleanUrl);
    await prefs.setString(_prefAnonKey, cleanKey);

    _currentUrl = cleanUrl;
    _currentAnonKey = cleanKey;

    if (cleanUrl.isEmpty || cleanKey.isEmpty) {
      _isInitialized = false;
      return false;
    }

    if (!_isInitialized) {
      try {
        await Supabase.initialize(
          url: cleanUrl,
          anonKey: cleanKey,
        );
        _isInitialized = true;
        return true;
      } catch (_) {
        _isInitialized = false;
        return false;
      }
    }
    return true;
  }
}

