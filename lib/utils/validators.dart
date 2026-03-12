class PasswordValidator {
  static String? validate(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password tidak boleh kosong';
    }
    if (value.length < 8) {
      return 'Password minimal 8 karakter';
    }
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password harus mengandung huruf kapital';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Password harus mengandung angka';
    }
    if (!RegExp(r'[!@#$%^&*()_+\-=\[\]{};:"\\|,.<>\/?]').hasMatch(value)) {
      return 'Password harus mengandung simbol (!@#\$%^&* dll)';
    }
    return null;
  }

  static List<Map<String, dynamic>> getRequirements(String password) {
    return [
      {
        'text': 'Minimal 8 karakter',
        'met': password.length >= 8,
      },
      {
        'text': 'Mengandung huruf kapital (A-Z)',
        'met': RegExp(r'[A-Z]').hasMatch(password),
      },
      {
        'text': 'Mengandung angka (0-9)',
        'met': RegExp(r'[0-9]').hasMatch(password),
      },
      {
        'text': 'Mengandung simbol (!@#\$%^&*...)',
        'met': RegExp(r'[!@#$%^&*()_+\-=\[\]{};:"\\|,.<>\/?]')
            .hasMatch(password),
      },
    ];
  }
}