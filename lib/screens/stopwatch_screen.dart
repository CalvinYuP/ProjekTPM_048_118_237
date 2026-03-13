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
  int _milliseconds = 89999999;
  bool _isRunning = false;

  // Lap data: list of {lapNumber, lapTime (ms dari lap sebelumnya), totalTime (ms kumulatif)}
  final List<Map<String, dynamic>> _laps = [];
  int _lastLapMs = 0; // waktu kumulatif saat lap terakhir dicatat

  final ScrollController _lapScrollCtrl = ScrollController();

  @override
  void dispose() {
    _timer?.cancel();
    _lapScrollCtrl.dispose();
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
      _milliseconds = 359999999;
      _laps.clear();
      _lastLapMs = 0;
    });
  }

  void _recordLap() {
    if (!_isRunning) return;
    final lapTime = _milliseconds - _lastLapMs;
    setState(() {
      _laps.insert(0, {
        'lapNumber': _laps.length + 1,
        'lapTime': lapTime,
        'totalTime': _milliseconds,
      });
      _lastLapMs = _milliseconds;
    });
    // Scroll ke atas untuk tampilkan lap terbaru
    if (_lapScrollCtrl.hasClients) {
      _lapScrollCtrl.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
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

  // Cari lap tercepat & terlambat untuk highlight
  int? get _fastestLapIndex {
    if (_laps.length < 2) return null;
    int minIdx = 0;
    for (int i = 1; i < _laps.length; i++) {
      if ((_laps[i]['lapTime'] as int) < (_laps[minIdx]['lapTime'] as int)) {
        minIdx = i;
      }
    }
    return minIdx;
  }

  int? get _slowestLapIndex {
    if (_laps.length < 2) return null;
    int maxIdx = 0;
    for (int i = 1; i < _laps.length; i++) {
      if ((_laps[i]['lapTime'] as int) > (_laps[maxIdx]['lapTime'] as int)) {
        maxIdx = i;
      }
    }
    return maxIdx;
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
        child: Column(
          children: [
            // ── Bagian atas: timer + tombol ──
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Column(
                children: [
                  // Tampilan waktu utama - lingkaran
                  Center(
                    child: Container(
                      width: 210,
                      height: 210,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            // ignore: deprecated_member_use
                            color: const Color(0xFFAE8B6B).withOpacity(0.2),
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
                            size: 24,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _formatTime(_milliseconds),
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: _isRunning
                                  ? const Color(0xFFAE8B6B)
                                  : AppColors.textDark,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 4),
                          // Tampilkan waktu lap berjalan jika ada lap
                          if (_laps.isNotEmpty)
                            Text(
                              'Lap ${_laps.length + 1}: ${_formatTime(_milliseconds - _lastLapMs)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: _isRunning
                                    ? const Color(0xFFAE8B6B)
                                    : AppColors.textMuted,
                              ),
                            )
                          else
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
                  const SizedBox(height: 28),

                  // Tombol kontrol: Reset | Start/Stop | Lap
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Reset
                      _buildControlButton(
                        icon: Icons.refresh_rounded,
                        label: 'Reset',
                        color: AppColors.textMuted,
                        // ignore: deprecated_member_use
                        bgColor: AppColors.textMuted.withOpacity(0.1),
                        onTap: _reset,
                      ),

                      // Start / Stop (tombol utama)
                      GestureDetector(
                        onTap: _isRunning ? _stop : _start,
                        child: Container(
                          width: 72,
                          height: 72,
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
                            size: 36,
                          ),
                        ),
                      ),

                      // Lap
                      _buildControlButton(
                        icon: Icons.flag_rounded,
                        label: 'Lap',
                        color: _isRunning
                            ? const Color(0xFF7BAE8C)
                            : AppColors.textMuted,
                        bgColor: _isRunning
                            // ignore: deprecated_member_use
                            ? const Color(0xFF7BAE8C).withOpacity(0.15)
                            // ignore: deprecated_member_use
                            : AppColors.textMuted.withOpacity(0.1),
                        onTap: _recordLap,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Info strip: Jam | Menit | Detik | Mili
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildInfoItem('Jam',
                            (_milliseconds ~/ 3600000).toString().padLeft(2, '0')),
                        _buildDivider(),
                        _buildInfoItem(
                            'Menit',
                            ((_milliseconds % 3600000) ~/ 60000)
                                .toString()
                                .padLeft(2, '0')),
                        _buildDivider(),
                        _buildInfoItem(
                            'Detik',
                            ((_milliseconds % 60000) ~/ 1000)
                                .toString()
                                .padLeft(2, '0')),
                        _buildDivider(),
                        _buildInfoItem(
                            'Mili',
                            ((_milliseconds % 1000) ~/ 10)
                                .toString()
                                .padLeft(2, '0')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),

            // ── Bagian bawah: daftar lap (scrollable) ──
            if (_laps.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Catatan Lap  (${_laps.length})',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    Row(
                      children: [
                        _buildLegendDot(
                            const Color(0xFF7BAE8C), 'Tercepat'),
                        const SizedBox(width: 10),
                        _buildLegendDot(AppColors.error, 'Terlambat'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Header kolom
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    SizedBox(
                      width: 52,
                      child: Text('Lap',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMuted)),
                    ),
                    Expanded(
                      child: Text('Waktu Lap',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMuted)),
                    ),
                    Text('Total',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted)),
                  ],
                ),
              ),
              const SizedBox(height: 4),

              // List lap
              Expanded(
                child: ListView.builder(
                  controller: _lapScrollCtrl,
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  itemCount: _laps.length,
                  itemBuilder: (context, index) {
                    final lap = _laps[index];
                    final lapNum = lap['lapNumber'] as int;
                    final lapTime = lap['lapTime'] as int;
                    final totalTime = lap['totalTime'] as int;

                    final isFastest = index == _fastestLapIndex;
                    final isSlowest = index == _slowestLapIndex;

                    Color? rowColor;
                    Color textColor = AppColors.textDark;
                    if (isFastest) {
                      // ignore: deprecated_member_use
                      rowColor = const Color(0xFF7BAE8C).withOpacity(0.08);
                      textColor = const Color(0xFF7BAE8C);
                    } else if (isSlowest) {
                      // ignore: deprecated_member_use
                      rowColor = AppColors.error.withOpacity(0.07);
                      textColor = AppColors.error;
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: rowColor ?? Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isFastest
                              // ignore: deprecated_member_use
                              ? const Color(0xFF7BAE8C).withOpacity(0.3)
                              : isSlowest
                                  // ignore: deprecated_member_use
                                  ? AppColors.error.withOpacity(0.25)
                                  // ignore: deprecated_member_use
                                  : AppColors.primaryLight.withOpacity(0.5),
                        ),
                      ),
                      child: Row(
                        children: [
                          // Nomor lap + badge
                          SizedBox(
                            width: 52,
                            child: Row(
                              children: [
                                Container(
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    // ignore: deprecated_member_use
                                    color: textColor.withOpacity(0.12),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '$lapNum',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: textColor,
                                      ),
                                    ),
                                  ),
                                ),
                                if (isFastest || isSlowest) ...[
                                  const SizedBox(width: 4),
                                  Icon(
                                    isFastest
                                        ? Icons.arrow_upward_rounded
                                        : Icons.arrow_downward_rounded,
                                    size: 13,
                                    color: textColor,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          // Waktu lap
                          Expanded(
                            child: Text(
                              _formatTime(lapTime),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isFastest || isSlowest
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: textColor,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ],
                              ),
                            ),
                          ),
                          // Total waktu
                          Text(
                            _formatTime(totalTime),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                              fontFeatures: [
                                FontFeature.tabularFigures()
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ] else ...[
              // Placeholder saat belum ada lap
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.flag_outlined,
                          // ignore: deprecated_member_use
                          size: 40, color: AppColors.textMuted.withOpacity(0.4)),
                      const SizedBox(height: 10),
                      Text(
                        'Belum ada catatan lap',
                        style: TextStyle(
                          fontSize: 13,
                          // ignore: deprecated_member_use
                          color: AppColors.textMuted.withOpacity(0.6),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tekan tombol Lap saat stopwatch berjalan',
                        style: TextStyle(
                          fontSize: 11,
                          // ignore: deprecated_member_use
                          color: AppColors.textMuted.withOpacity(0.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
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
            decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(fontSize: 12, color: color)),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark)),
        Text(label,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
      ],
    );
  }

  Widget _buildDivider() =>
      Container(height: 28, width: 1, color: AppColors.primaryLight);

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label,
            style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
      ],
    );
  }
}