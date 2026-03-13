import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/app_theme.dart';

class OddEvenPrimeScreen extends StatefulWidget {
  const OddEvenPrimeScreen({super.key});

  @override
  State<OddEvenPrimeScreen> createState() => _OddEvenPrimeScreenState();
}

class _OddEvenPrimeScreenState extends State<OddEvenPrimeScreen> {
  final _inputCtrl = TextEditingController();

  bool _hasChecked = false;
  int? _number;
  bool _isEven = false;
  bool _isPrime = false;
  String? _errorInput;

  static const int _maxDigits = 15;

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  bool _checkPrime(int n) {
    if (n < 2) return false;
    if (n == 2) return true;
    if (n % 2 == 0) return false;
    for (int i = 3; i * i <= n; i += 2) {
      if (n % i == 0) return false;
    }
    return true;
  }

  String? _validateInput(String value) {
    // 1. Tidak boleh kosong
    if (value.trim().isEmpty) {
      return 'Bilangan tidak boleh kosong';
    }

    // 2. Harus berupa angka (bilangan bulat)
    final parsed = int.tryParse(value);
    if (parsed == null) {
      return 'Input harus berupa angka (bilangan bulat)';
    }

    // 3. Maksimal 15 digit
    final digitsOnly = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.length > _maxDigits) {
      return 'Bilangan maksimal $_maxDigits digit';
    }

    return null;
  }

  void _check() {
    FocusScope.of(context).unfocus();
    final err = _validateInput(_inputCtrl.text);
    setState(() => _errorInput = err);
    if (err != null) return;

    final val = int.parse(_inputCtrl.text);
    setState(() {
      _number = val;
      _isEven = val % 2 == 0;
      _isPrime = _checkPrime(val);
      _hasChecked = true;
    });
  }

  void _reset() {
    setState(() {
      _inputCtrl.clear();
      _hasChecked = false;
      _number = null;
      _errorInput = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cek Bilangan'),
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
                  color: const Color(0xFFBEDDC8).withOpacity(0.4),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFBEDDC8)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFBEDDC8),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.tag_rounded,
                          color: Color(0xFF7BAE8C), size: 24),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Cek Bilangan',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                                fontSize: 15)),
                        Text('Ganjil/Genap & Prima',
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
                  color: const Color(0xFFBEDDC8).withOpacity(0.3),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFBEDDC8)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        size: 16, color: Color(0xFF7BAE8C)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Ketentuan: Input harus berupa angka bulat, tidak boleh kosong, maks. $_maxDigits digit.',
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
                keyboardType:
                    const TextInputType.numberWithOptions(signed: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^-?\d*')),
                  // Batasi hanya digit (0-9) maksimal 15, tanda minus tidak dihitung
                  TextInputFormatter.withFunction((oldValue, newValue) {
                    final digits =
                        newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
                    if (digits.length > 15) return oldValue;
                    return newValue;
                  }),
                ],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _check(),
                onChanged: (_) {
                  if (_errorInput != null) setState(() => _errorInput = null);
                },
                decoration: InputDecoration(
                  labelText: 'Masukkan Bilangan',
                  hintText: 'Contoh: 17',
                  prefixIcon: const Icon(Icons.pin_outlined),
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
                      onPressed: _check,
                      icon: const Icon(Icons.search_rounded, size: 18),
                      label: const Text('Cek Bilangan'),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7BAE8C)),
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
              if (_hasChecked && _number != null) ...[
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: const Color(0xFF7BAE8C).withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Column(
        children: [
          const Text('Hasil untuk bilangan',
              style:
                  TextStyle(fontSize: 13, color: AppColors.textMuted)),
          Text(
            '$_number',
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildResultChip(
                  label: _isEven ? 'GENAP' : 'GANJIL',
                  icon: _isEven
                      ? Icons.fiber_manual_record_rounded
                      : Icons.more_horiz_rounded,
                  color: _isEven
                      ? AppColors.primary
                      : const Color(0xFFAE8B6B),
                  description: _isEven
                      ? 'Habis dibagi 2'
                      : 'Tidak habis dibagi 2',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildResultChip(
                  label: _isPrime ? 'PRIMA' : 'BUKAN PRIMA',
                  icon: _isPrime
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  color: _isPrime
                      ? const Color(0xFF7BAE8C)
                      : AppColors.textMuted,
                  description: _isPrime
                      ? 'Hanya bisa dibagi 1 dan dirinya sendiri'
                      : _number! < 2
                          ? 'Kurang dari 2'
                          : 'Memiliki faktor lain',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultChip({
    required String label,
    required IconData icon,
    required Color color,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        // ignore: deprecated_member_use
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        // ignore: deprecated_member_use
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: color, fontSize: 13)),
          const SizedBox(height: 4),
          Text(description,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}