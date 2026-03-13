import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/app_theme.dart';

class MathScreen extends StatefulWidget {
  const MathScreen({super.key});

  @override
  State<MathScreen> createState() => _MathScreenState();
}

class _MathScreenState extends State<MathScreen> {
  final _num1Ctrl = TextEditingController();
  final _num2Ctrl = TextEditingController();

  double? _result;
  String _operation = '';
  bool _hasCalculated = false;

  String? _errorNum1;
  String? _errorNum2;

  static const int _maxDigits = 15;

  @override
  void dispose() {
    _num1Ctrl.dispose();
    _num2Ctrl.dispose();
    super.dispose();
  }

  String? _validateField(String value, String fieldName) {
    if (value.trim().isEmpty) {
      return '$fieldName tidak boleh kosong';
    }
    final parsed = double.tryParse(value);
    if (parsed == null) {
      return '$fieldName harus berupa angka yang valid';
    }
    final digitsOnly = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.length > _maxDigits) {
      return '$fieldName maksimal $_maxDigits digit angka';
    }
    return null;
  }

  void _calculate(String op) {
    FocusScope.of(context).unfocus();
    final err1 = _validateField(_num1Ctrl.text, 'Angka Pertama');
    final err2 = _validateField(_num2Ctrl.text, 'Angka Kedua');
    setState(() {
      _errorNum1 = err1;
      _errorNum2 = err2;
    });
    if (err1 != null || err2 != null) return;

    final n1 = double.parse(_num1Ctrl.text);
    final n2 = double.parse(_num2Ctrl.text);
    setState(() {
      _operation = op;
      _hasCalculated = true;
      _result = op == '+' ? n1 + n2 : n1 - n2;
    });
  }

  void _reset() {
    setState(() {
      _num1Ctrl.clear();
      _num2Ctrl.clear();
      _result = null;
      _operation = '';
      _hasCalculated = false;
      _errorNum1 = null;
      _errorNum2 = null;
    });
  }

  String _formatNumber(double val) {
    if (val == val.truncateToDouble()) return val.toInt().toString();
    return val.toStringAsFixed(2);
  }

  Widget _buildNumberField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? errorText,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType:
          const TextInputType.numberWithOptions(decimal: true, signed: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*')),
        // Batasi hanya digit (0-9) maksimal 15, tanda minus & titik tidak dihitung
        TextInputFormatter.withFunction((oldValue, newValue) {
          final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
          if (digits.length > 15) return oldValue;
          return newValue;
        }),
      ],
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        errorText: errorText,
        errorMaxLines: 2,
        enabledBorder: errorText != null
            ? OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.error, width: 1.5),
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalkulator Matematika'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  // ignore: deprecated_member_use
                  color: AppColors.primaryLight.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primaryLight),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.calculate_rounded,
                          color: AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Kalkulator Dasar',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                                fontSize: 15)),
                        Text('Penjumlahan & Pengurangan',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.textMuted)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Info ketentuan input
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  // ignore: deprecated_member_use
                  color: AppColors.primaryLight.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.primaryLight),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        size: 16, color: AppColors.primary),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Ketentuan: Input harus berupa angka, tidak boleh kosong, maks. $_maxDigits digit.',
                        style: TextStyle(
                            fontSize: 11.5, color: AppColors.textDark),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Input Angka 1
              _buildNumberField(
                controller: _num1Ctrl,
                label: 'Angka Pertama',
                hint: 'Contoh: 12345',
                icon: Icons.looks_one_rounded,
                errorText: _errorNum1,
                onChanged: (_) {
                  if (_errorNum1 != null) setState(() => _errorNum1 = null);
                },
              ),
              const SizedBox(height: 16),

              // Input Angka 2
              _buildNumberField(
                controller: _num2Ctrl,
                label: 'Angka Kedua',
                hint: 'Contoh: 678',
                icon: Icons.looks_two_rounded,
                errorText: _errorNum2,
                onChanged: (_) {
                  if (_errorNum2 != null) setState(() => _errorNum2 = null);
                },
              ),
              const SizedBox(height: 24),

              // Tombol Operasi
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _calculate('+'),
                      icon: const Icon(Icons.add_rounded, size: 20),
                      label: const Text('Tambah'),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secondary),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _calculate('-'),
                      icon: const Icon(Icons.remove_rounded, size: 20),
                      label: const Text('Kurang'),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Tombol Reset
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Reset'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textMuted,
                    side: BorderSide(
                        // ignore: deprecated_member_use
                        color: AppColors.textMuted.withOpacity(0.4)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),

              // Hasil
              if (_hasCalculated && _result != null) ...[
                const SizedBox(height: 24),
                _buildResultCard(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    final n1 = double.tryParse(_num1Ctrl.text) ?? 0;
    final n2 = double.tryParse(_num2Ctrl.text) ?? 0;
    final opText = _operation == '+' ? 'Penjumlahan' : 'Pengurangan';
    final opIcon =
        _operation == '+' ? Icons.add_rounded : Icons.remove_rounded;
    final opColor =
        _operation == '+' ? AppColors.secondary : AppColors.accent;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              // ignore: deprecated_member_use
              color: opColor.withOpacity(0.2),
              blurRadius: 12,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(opIcon, color: opColor, size: 18),
              const SizedBox(width: 6),
              Text('Hasil $opText',
                  style:
                      const TextStyle(color: AppColors.textMuted, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${_formatNumber(n1)} $_operation ${_formatNumber(n2)} =',
            style: const TextStyle(fontSize: 16, color: AppColors.textDark),
          ),
          const SizedBox(height: 8),
          Text(
            _formatNumber(_result!),
            style: TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.bold,
              // ignore: deprecated_member_use
              color: opColor.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }
}