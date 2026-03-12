import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/app_theme.dart';

class DigitCountScreen extends StatefulWidget {
  const DigitCountScreen({super.key});

  @override
  State<DigitCountScreen> createState() => _DigitCountScreenState();
}

class _DigitCountScreenState extends State<DigitCountScreen> {
  final _inputCtrl = TextEditingController();

  int? _totalDigits;
  bool _hasCalculated = false;
  String _inputSnapshot = '';
  String? _errorInput;

  static const int _maxDigits = 15;

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  String? _validateInput(String value) {
    // 1. Tidak boleh kosong
    if (value.trim().isEmpty) {
      return 'Input tidak boleh kosong';
    }

    // 2. Harus berupa angka (digit 0-9 saja, boleh lebih dari satu)
    if (!RegExp(r'^\d+$').hasMatch(value.trim())) {
      return 'Input harus berupa angka (hanya digit 0-9)';
    }

    // 3. Maksimal 15 digit
    final digitsOnly = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.length > _maxDigits) {
      return 'Input maksimal $_maxDigits digit';
    }

    return null;
  }

  void _calculate() {
    FocusScope.of(context).unfocus();
    final err = _validateInput(_inputCtrl.text);
    setState(() => _errorInput = err);
    if (err != null) return;

    final text = _inputCtrl.text.trim();
    final digitsOnly = text.replaceAll(RegExp(r'[^0-9]'), '');

    setState(() {
      _totalDigits = digitsOnly.length;
      _hasCalculated = true;
      _inputSnapshot = text;
    });
  }

  void _reset() {
    setState(() {
      _inputCtrl.clear();
      _totalDigits = null;
      _hasCalculated = false;
      _inputSnapshot = '';
      _errorInput = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hitung Digit Angka'),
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
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  // ignore: deprecated_member_use
                  color: const Color(0xFFDDBEDD).withOpacity(0.4),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFDDBEDD)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDDBEDD),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.format_list_numbered_rounded,
                          color: Color(0xFFB07BAE), size: 24),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total Digit Angka',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                                fontSize: 15)),
                        Text('Hitung jumlah digit yang diinput',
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
                  color: const Color(0xFFDDBEDD).withOpacity(0.25),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFDDBEDD)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        size: 16, color: Color(0xFFB07BAE)),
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

              // Input
              TextField(
                controller: _inputCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(15),
                ],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _calculate(),
                onChanged: (_) {
                  if (_errorInput != null) setState(() => _errorInput = null);
                },
                decoration: InputDecoration(
                  labelText: 'Masukkan Angka',
                  hintText: 'Contoh: 123456789',
                  prefixIcon: const Icon(Icons.input_rounded),
                  errorText: _errorInput,
                  errorMaxLines: 2,
                  enabledBorder: _errorInput != null
                      ? OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: AppColors.error, width: 1.5),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 20),

              // Tombol
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _calculate,
                      icon: const Icon(Icons.calculate_rounded, size: 18),
                      label: const Text('Hitung'),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFB07BAE)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Reset'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textMuted,
                      side: BorderSide(
                          // ignore: deprecated_member_use
                          color: AppColors.textMuted.withOpacity(0.4)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                    ),
                  ),
                ],
              ),

              // Hasil
              if (_hasCalculated && _totalDigits != null) ...[
                const SizedBox(height: 24),
                _buildResult(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResult() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: const Color(0xFFB07BAE).withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.format_list_numbered_rounded,
              color: Color(0xFFB07BAE), size: 32),
          const SizedBox(height: 8),
          Text(
            'Input: "$_inputSnapshot"',
            style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
          const SizedBox(height: 8),
          const Text('Total Digit Angka',
              style: TextStyle(fontSize: 14, color: AppColors.textDark)),
          const SizedBox(height: 4),
          Text(
            '$_totalDigits',
            style: const TextStyle(
              fontSize: 56,
              fontWeight: FontWeight.bold,
              color: Color(0xFFB07BAE),
            ),
          ),
          const Text('digit',
              style: TextStyle(fontSize: 16, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}