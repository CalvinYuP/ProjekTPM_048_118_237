import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/app_theme.dart';

class PyramidScreen extends StatefulWidget {
  const PyramidScreen({super.key});

  @override
  State<PyramidScreen> createState() => _PyramidScreenState();
}

class _PyramidScreenState extends State<PyramidScreen> {
  final _alasCtrl = TextEditingController();
  final _tinggiCtrl = TextEditingController();

  double? _luasPermukaan;
  double? _volume;
  bool _hasCalculated = false;

  String? _errorAlas;
  String? _errorTinggi;

  static const int _maxDigits = 15;

  @override
  void dispose() {
    _alasCtrl.dispose();
    _tinggiCtrl.dispose();
    super.dispose();
  }

  String? _validateField(String value, String fieldName) {
    // 1. Tidak boleh kosong
    if (value.trim().isEmpty) {
      return '$fieldName tidak boleh kosong';
    }

    // 2. Harus berupa angka valid
    final parsed = double.tryParse(value);
    if (parsed == null) {
      return '$fieldName harus berupa angka yang valid';
    }

    // 3. Harus lebih dari 0
    if (parsed <= 0) {
      return '$fieldName harus lebih dari 0';
    }

    // 4. Maksimal 15 digit
    final digitsOnly = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.length > _maxDigits) {
      return '$fieldName maksimal $_maxDigits digit';
    }

    return null;
  }

  void _calculate() {
    FocusScope.of(context).unfocus();

    final errAlas = _validateField(_alasCtrl.text, 'Luas Alas');
    final errTinggi = _validateField(_tinggiCtrl.text, 'Tinggi');

    setState(() {
      _errorAlas = errAlas;
      _errorTinggi = errTinggi;
    });

    if (errAlas != null || errTinggi != null) return;

    final luasAlas = double.parse(_alasCtrl.text);
    final tinggi = double.parse(_tinggiCtrl.text);

    final s = sqrt(luasAlas);
    final l = sqrt(pow(s / 2, 2) + pow(tinggi, 2));
    final luasSelimut = 4 * 0.5 * s * l;
    final luasPermukaan = luasAlas + luasSelimut;
    final volume = (1 / 3) * luasAlas * tinggi;

    setState(() {
      _luasPermukaan = luasPermukaan;
      _volume = volume;
      _hasCalculated = true;
    });
  }

  void _reset() {
    setState(() {
      _alasCtrl.clear();
      _tinggiCtrl.clear();
      _luasPermukaan = null;
      _volume = null;
      _hasCalculated = false;
      _errorAlas = null;
      _errorTinggi = null;
    });
  }

  String _formatNum(double val) {
    if (val == val.truncateToDouble()) return val.toInt().toString();
    return val.toStringAsFixed(4);
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String suffix,
    String? errorText,
    TextInputAction textInputAction = TextInputAction.next,
    VoidCallback? onSubmitted,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType:
          const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
        // Batasi hanya digit (0-9) maksimal 15, titik desimal tidak dihitung
        TextInputFormatter.withFunction((oldValue, newValue) {
          final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
          if (digits.length > 15) return oldValue;
          return newValue;
        }),
      ],
      textInputAction: textInputAction,
      onSubmitted: onSubmitted != null ? (_) => onSubmitted() : null,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixText: suffix,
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
        title: const Text('Kalkulator Piramida'),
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
                  color: const Color(0xFFAEC5DD).withOpacity(0.4),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFAEC5DD)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFAEC5DD),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.change_history_rounded,
                          color: Color(0xFF6B8FAE), size: 24),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Piramida Persegi',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                                fontSize: 15)),
                        Text('Luas Permukaan & Volume',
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
                  color: const Color(0xFFAEC5DD).withOpacity(0.25),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFAEC5DD)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        size: 16, color: Color(0xFF6B8FAE)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Ketentuan: Input harus berupa angka positif, tidak boleh kosong, maks. $_maxDigits digit.',
                        style: TextStyle(
                            fontSize: 11.5, color: AppColors.textDark),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Rumus info
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  // ignore: deprecated_member_use
                  color: AppColors.primaryLight.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.primaryLight),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Rumus yang digunakan:',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark)),
                    SizedBox(height: 4),
                    Text(
                      '• Volume = ⅓ × Luas Alas × Tinggi\n'
                      '• Luas Permukaan = Luas Alas + Luas Selimut\n'
                      '• Luas Selimut = 4 × ½ × s × l\n'
                      '  (s = sisi alas, l = apotema sisi)',
                      style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                          height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Input Luas Alas
              _buildInputField(
                controller: _alasCtrl,
                label: 'Luas Alas',
                hint: 'Contoh: 100',
                icon: Icons.square_outlined,
                suffix: 'satuan²',
                errorText: _errorAlas,
                textInputAction: TextInputAction.next,
                onChanged: (_) {
                  if (_errorAlas != null) setState(() => _errorAlas = null);
                },
              ),
              const SizedBox(height: 16),

              // Input Tinggi
              _buildInputField(
                controller: _tinggiCtrl,
                label: 'Tinggi Piramida',
                hint: 'Contoh: 12',
                icon: Icons.height_rounded,
                suffix: 'satuan',
                errorText: _errorTinggi,
                textInputAction: TextInputAction.done,
                onSubmitted: _calculate,
                onChanged: (_) {
                  if (_errorTinggi != null) setState(() => _errorTinggi = null);
                },
              ),
              const SizedBox(height: 20),

              // Tombol
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _calculate,
                      icon: const Icon(Icons.functions_rounded, size: 18),
                      label: const Text('Hitung'),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6B8FAE)),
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
              if (_hasCalculated) ...[
                const SizedBox(height: 24),
                _buildResults(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResults() {
    final luasAlas = double.parse(_alasCtrl.text);
    final tinggi = double.parse(_tinggiCtrl.text);
    final s = sqrt(luasAlas);
    final l = sqrt(pow(s / 2, 2) + pow(tinggi, 2));

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildResultCard(
                label: 'Luas Permukaan',
                value: _formatNum(_luasPermukaan!),
                unit: 'satuan²',
                icon: Icons.open_with_rounded,
                color: const Color(0xFF6B8FAE),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildResultCard(
                label: 'Volume',
                value: _formatNum(_volume!),
                unit: 'satuan³',
                icon: Icons.view_in_ar_rounded,
                color: const Color(0xFFAE8B6B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                  // ignore: deprecated_member_use
                  color: AppColors.primary.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Detail Perhitungan',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                      fontSize: 13)),
              const SizedBox(height: 8),
              _buildDetailRow('Luas Alas', '${_formatNum(luasAlas)} satuan²'),
              _buildDetailRow('Tinggi', '${_formatNum(tinggi)} satuan'),
              _buildDetailRow('Sisi Alas (s)', '${_formatNum(s)} satuan'),
              _buildDetailRow('Apotema Sisi (l)', '${_formatNum(l)} satuan'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResultCard({
    required String label,
    required String value,
    required String unit,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              // ignore: deprecated_member_use
              color: color.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              // ignore: deprecated_member_use
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 8),
          Text(label,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color)),
          Text(unit,
              style:
                  const TextStyle(fontSize: 11, color: AppColors.textMuted)),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style:
                  const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          Text(value,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textDark)),
        ],
      ),
    );
  }
}