import 'dart:async';
import 'package:flutter/material.dart';
import '../models/quran_models.dart';
import '../models/radio_models.dart';
import '../state/app_controller.dart';

class VintageRadioConsoleCard extends StatefulWidget {
  const VintageRadioConsoleCard({
    super.key,
    required this.controller,
    required this.stations,
  });

  final AppController controller;
  final List<RadioStation> stations;

  @override
  State<VintageRadioConsoleCard> createState() =>
      _VintageRadioConsoleCardState();
}

class _VintageRadioConsoleCardState extends State<VintageRadioConsoleCard> {
  Timer? _sleepTimer;
  int? _sleepMinutesLeft;

  void _setSleepTimer(int? minutes) {
    _sleepTimer?.cancel();
    if (minutes == null) {
      setState(() => _sleepMinutesLeft = null);
      return;
    }
    setState(() => _sleepMinutesLeft = minutes);
    _sleepTimer = Timer.periodic(const Duration(minutes: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      final next = (_sleepMinutesLeft ?? 1) - 1;
      if (next <= 0) {
        t.cancel();
        widget.controller.stopAudio();
        setState(() => _sleepMinutesLeft = null);
      } else {
        setState(() => _sleepMinutesLeft = next);
      }
    });
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final active = c.activeRadioStation ?? widget.stations.first;
    final idx = widget.stations.indexWhere((s) => s.id == active.id);
    final isFav = c.favoriteRadioIds.contains(active.id);
    final isPlaying = c.audio.activeKind == 'radio' && c.isAudioPlaying;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3E2716), Color(0xFF26170C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD4AF37).withValues(alpha: 0.55)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.radio_rounded, color: Color(0xFFF5D77F)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  active.nameAr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFFF6DC),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => c.toggleFavoriteRadio(active.id),
                icon: Icon(
                  isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: const Color(0xFFF5D77F),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF14110B),
              borderRadius: BorderRadius.circular(14),
              border:
                  Border.all(color: const Color(0xFFD4AF37).withValues(alpha: 0.4)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text('88', style: TextStyle(color: Color(0xFFD9C382), fontSize: 11)),
                    Text('92', style: TextStyle(color: Color(0xFFD9C382), fontSize: 11)),
                    Text('98.2 FM',
                        style: TextStyle(
                            color: Color(0xFFFFE082),
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                    Text('102', style: TextStyle(color: Color(0xFFD9C382), fontSize: 11)),
                    Text('106', style: TextStyle(color: Color(0xFFD9C382), fontSize: 11)),
                  ],
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: widget.stations.isEmpty
                      ? 0.5
                      : ((idx < 0 ? 0 : idx) + 1) / widget.stations.length,
                  minHeight: 4,
                  backgroundColor: Colors.white12,
                  color: const Color(0xFFE5BD52),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: widget.stations.isEmpty
                    ? null
                    : () {
                        final prev =
                            (idx <= 0 ? widget.stations.length - 1 : idx - 1);
                        c.playRadio(widget.stations[prev]);
                      },
                icon: const Icon(Icons.skip_next_rounded,
                    color: Colors.white, size: 30),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: const Color(0xFF1F1606),
                  shape: const StadiumBorder(),
                ),
                onPressed: () {
                  if (c.audio.activeKind == 'radio') {
                    c.audio.togglePlayPause();
                  } else {
                    c.playRadio(active);
                  }
                },
                icon: Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                label: Text(isPlaying ? 'إيقاف مؤقت' : 'تشغيل البث'),
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: widget.stations.isEmpty
                    ? null
                    : () {
                        final next = (idx + 1) % widget.stations.length;
                        c.playRadio(widget.stations[next]);
                      },
                icon: const Icon(Icons.skip_previous_rounded,
                    color: Colors.white, size: 30),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              for (final mins in [15, 30, 60])
                ChoiceChip(
                  label: Text('${toArabicDigits(mins)} د'),
                  selected: _sleepMinutesLeft == mins,
                  onSelected: (sel) => _setSleepTimer(sel ? mins : null),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
