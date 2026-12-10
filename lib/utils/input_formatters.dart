import 'package:flutter/services.dart';

/// Formatador genérico de máscara numérica (sem dependências externas).
/// Usa `#` como placeholder para dígitos.
class CcbMaskFormatter extends TextInputFormatter {
  final String mask;

  CcbMaskFormatter(this.mask);

  /// CPF: 000.000.000-00
  static TextInputFormatter cpf() => CcbMaskFormatter('###.###.###-##');

  /// Telefone celular/WhatsApp: (00) 00000-0000 (adapta 10 ou 11 dígitos)
  static TextInputFormatter telefone() => _TelefoneMaskFormatter();

  /// CEP: 00000-000
  static TextInputFormatter cep() => CcbMaskFormatter('#####-###');

  /// Data: dd/mm/aaaa
  static TextInputFormatter data() => CcbMaskFormatter('##/##/####');

  /// NIS (CadÚnico): 000.00000.00-0
  static TextInputFormatter nis() => CcbMaskFormatter('###.#####.##-#');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final formatted = _applyMask(digits, mask);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  static String _applyMask(String digits, String mask) {
    final buf = StringBuffer();
    int digitIdx = 0;
    for (int i = 0; i < mask.length && digitIdx < digits.length; i++) {
      if (mask[i] == '#') {
        buf.write(digits[digitIdx++]);
      } else {
        buf.write(mask[i]);
      }
    }
    return buf.toString();
  }
}

class _TelefoneMaskFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final mask = digits.length <= 10 ? '(##) ####-####' : '(##) #####-####';
    final formatted = CcbMaskFormatter._applyMask(digits, mask);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
