import 'dart:async';
import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class StopwatchScreen extends StatefulWidget {
  const StopwatchScreen({super.key});

  @override
  State<StopwatchScreen> createState() => _StopwatchScreenState();
}

class _StopwatchScreenState extends State<StopwatchScreen> {
  Timer? _timer;
  int _milliseconds = 0;
  bool _isRunning = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    if (_isRunning) return;
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(milliseconds: 10), (_) {
      setState(() => _milliseconds += 10);
    });
  }

  void _stop() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _milliseconds = 0;
    });
  }

  String _formatTime(int ms) {
    final hours = ms ~/ 3600000;
    final minutes = (ms % 3600000) ~/ 60000;
    final seconds = (ms % 60000) ~/ 1000;
    final centiseconds = (ms % 1000) ~/ 10;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}.'
          '${centiseconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}.'
        '${centiseconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stopwatch'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            _stop();
            Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Tampilan waktu - lingkaran besar
              Center(
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFAE8B6B)
                            // ignore: deprecated_member_use
                            .withOpacity(0.2),
                        blurRadius: 24,
                        offset: const Offset(0, 6),
                      ),
                    ],
                    border: Border.all(
                      color: _isRunning
                          ? const Color(0xFFAE8B6B)
                          : AppColors.primaryLight,
                      width: 3,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.timer_rounded,
                        color: _isRunning
                            ? const Color(0xFFAE8B6B)
                            : AppColors.textMuted,
                        size: 28,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _formatTime(_milliseconds),
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: _isRunning
                              ? const Color(0xFFAE8B6B)
                              : AppColors.textDark,
                          fontFeatures: const [
                            FontFeature.tabularFigures()
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _isRunning ? 'Berjalan...' : 'Siap',
                        style: TextStyle(
                          fontSize: 13,
                          color: _isRunning
                              ? const Color(0xFFAE8B6B)
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 48),

              // Tombol kontrol
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Reset
                  _buildControlButton(
                    icon: Icons.refresh_rounded,
                    label: 'Reset',
                    color: AppColors.textMuted,
                    bgColor:
                        // ignore: deprecated_member_use
                        AppColors.textMuted.withOpacity(0.1),
                    onTap: _reset,
                  ),

                  // Start / Stop (tombol utama)
                  GestureDetector(
                    onTap: _isRunning ? _stop : _start,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: _isRunning
                            ? AppColors.error
                            : const Color(0xFFAE8B6B),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: (_isRunning
                                    ? AppColors.error
                                    : const Color(0xFFAE8B6B))
                                // ignore: deprecated_member_use
                                .withOpacity(0.35),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        _isRunning
                            ? Icons.stop_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                  ),

                  // Placeholder untuk simetri
                  _buildControlButton(
                    icon: Icons.flag_rounded,
                    label: 'Status',
                    color: _isRunning
                        ? const Color(0xFF7BAE8C)
                        : AppColors.textMuted,
                    bgColor: _isRunning
                        // ignore: deprecated_member_use
                        ? const Color(0xFF7BAE8C).withOpacity(0.1)
                        // ignore: deprecated_member_use
                        : AppColors.textMuted.withOpacity(0.1),
                    onTap: () {},
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Info status
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceAround,
                  children: [
                    _buildInfoItem(
                      'Jam',
                      (_milliseconds ~/ 3600000)
                          .toString()
                          .padLeft(2, '0'),
                    ),
                    _buildDivider(),
                    _buildInfoItem(
                      'Menit',
                      ((_milliseconds % 3600000) ~/ 60000)
                          .toString()
                          .padLeft(2, '0'),
                    ),
                    _buildDivider(),
                    _buildInfoItem(
                      'Detik',
                      ((_milliseconds % 60000) ~/ 1000)
                          .toString()
                          .padLeft(2, '0'),
                    ),
                    _buildDivider(),
                    _buildInfoItem(
                      'Mili',
                      ((_milliseconds % 1000) ~/ 10)
                          .toString()
                          .padLeft(2, '0'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 30,
      width: 1,
      color: AppColors.primaryLight,
    );
  }
}