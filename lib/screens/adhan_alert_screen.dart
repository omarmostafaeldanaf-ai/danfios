import 'package:flutter/material.dart';
import '../state/app_controller.dart';

class AdhanAlertScreen extends StatefulWidget {
  const AdhanAlertScreen({
    super.key,
    required this.controller,
    required this.prayerNameAr,
  });

  final AppController controller;
  final String prayerNameAr;

  @override
  State<AdhanAlertScreen> createState() => _AdhanAlertScreenState();
}

class _AdhanAlertScreenState extends State<AdhanAlertScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.controller.previewAdhan(widget.controller.selectedSheikh);
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sheikh = widget.controller.selectedSheikh;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/images/img_adhan_background.jpg',
                fit: BoxFit.cover),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.72),
                    Colors.black.withValues(alpha: 0.85),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(height: 12),
                    Column(
                      children: [
                        ScaleTransition(
                          scale: Tween(begin: 0.92, end: 1.08).animate(_pulse),
                          child: Container(
                            width: 92,
                            height: 92,
                            decoration: BoxDecoration(
                              color: const Color(0xFFD4AF37)
                                  .withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: const Color(0xFFD4AF37), width: 2),
                            ),
                            child: const Icon(Icons.notifications_active_rounded,
                                color: Color(0xFFFFE082), size: 44),
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'حان الآن موعد صلاة ${widget.prayerNameAr}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'بصوت ${sheikh.nameAr}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color(0xFFFFE082),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white54),
                              minimumSize: const Size(0, 52),
                              shape: const StadiumBorder(),
                            ),
                            onPressed: () => widget.controller.stopAudio(),
                            icon: const Icon(Icons.volume_off_rounded),
                            label: const Text('كتم الصوت'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFD4AF37),
                              foregroundColor: const Color(0xFF1F1606),
                              minimumSize: const Size(0, 52),
                              shape: const StadiumBorder(),
                            ),
                            onPressed: () {
                              widget.controller.stopAudio();
                              Navigator.pop(context);
                            },
                            icon: const Icon(Icons.close_rounded),
                            label: const Text('إغلاق التنبيه'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
