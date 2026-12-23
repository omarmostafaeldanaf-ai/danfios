import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/prayer_models.dart';
import '../models/quran_models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/islamic_ornaments.dart';
import 'adhan_alert_screen.dart';

class AdhanScreen extends StatefulWidget {
  const AdhanScreen({super.key, required this.controller});
  final AppController controller;

  @override
  State<AdhanScreen> createState() => _AdhanScreenState();
}

class _AdhanScreenState extends State<AdhanScreen> {
  bool _notifGranted = false;
  bool _locGranted = false;
  int _testCountdown = 0;
  Timer? _testTimer;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final n = await Permission.notification.isGranted;
    final l = await Permission.locationWhenInUse.isGranted;
    if (mounted) {
      setState(() {
        _notifGranted = n;
        _locGranted = l;
      });
    }
  }

  Future<void> _requestMissingPermissions() async {
    await widget.controller.notifications.requestPermissions();
    if (!_locGranted) {
      await Permission.locationWhenInUse.request();
    }
    await _checkPermissions();
  }

  void _start10SecTest() {
    _testTimer?.cancel();
    setState(() => _testCountdown = 10);
    widget.controller.notifications.scheduleDelayedTestAdhan(
      seconds: 10,
      sheikhName: widget.controller.selectedSheikh.nameAr,
    );
    _testTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_testCountdown <= 1) {
        t.cancel();
        setState(() => _testCountdown = 0);
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => AdhanAlertScreen(
              controller: widget.controller,
              prayerNameAr: 'تجربة الأذان',
            ),
          ),
        );
      } else {
        setState(() => _testCountdown -= 1);
      }
    });
  }

  @override
  void dispose() {
    _testTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final p = c.palette;
        return Scaffold(
          backgroundColor: p.background,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
              children: [
                Text(
                  'مواقيت الصلاة والأذان',
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: p.onBackground,
                  ),
                ),
                const SizedBox(height: 12),
                _buildLocationCard(context, c, p),
                const SizedBox(height: 12),
                _buildPermissionsCard(p),
                const SizedBox(height: 12),
                _buildTestAdhanCard(context, c, p),
                const SizedBox(height: 12),
                _buildPrayersCard(c, p),
                const SizedBox(height: 12),
                _buildSheikhsCard(c, p),
                const SizedBox(height: 12),
                _buildCalculationCard(c, p),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLocationCard(
      BuildContext context, AppController c, AlDanafPalette p) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.location_on_rounded, color: p.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    c.cityName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: p.onBackground,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: PillButton(
                    text: c.isLocating ? 'جاري التحديد...' : 'تحديث GPS',
                    icon: Icons.my_location_rounded,
                    enabled: !c.isLocating,
                    onClick: () async {
                      final err = await c.updateLocationFromGps();
                      if (err != null && context.mounted) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(err)));
                      }
                      await _checkPermissions();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedPillButton(
                    text: 'اختيار مدينة',
                    icon: Icons.location_city_rounded,
                    onClick: () => _showCityPicker(context, c),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionsCard(AlDanafPalette p) {
    final allOk = _notifGranted && _locGranted;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'صلاحيات الأذان والتنبيهات',
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: p.onBackground,
              ),
            ),
            const SizedBox(height: 8),
            _permRow('صلاحية الإشعارات', _notifGranted, p),
            _permRow('صلاحية الموقع (GPS)', _locGranted, p),
            if (Platform.isIOS)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'على iPhone: تأكد من السماح بالإشعارات والأصوات في الإعدادات ليصلك نداء الأذان على شاشة القفل.',
                  style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
                ),
              ),
            if (!allOk) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: PillButton(
                  text: 'تفعيل الصلاحيات الناقصة الآن',
                  icon: Icons.verified_user_rounded,
                  onClick: _requestMissingPermissions,
                ),
              ),
            ],
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: openAppSettings,
                child: const Text('فتح إعدادات التطبيق في النظام'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _permRow(String label, bool ok, AlDanafPalette p) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle_rounded : Icons.error_outline_rounded,
            size: 18,
            color: ok ? const Color(0xFF15803D) : const Color(0xFFB45309),
          ),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(color: p.onBackground)),
          const Spacer(),
          Text(
            ok ? 'مفعّلة' : 'مطلوبة',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: ok ? const Color(0xFF15803D) : const Color(0xFFB45309),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestAdhanCard(
      BuildContext context, AppController c, AlDanafPalette p) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('شاشة الأذان الكاملة عند التنبيه'),
              value: c.fullScreenAdhanEnabled,
              onChanged: (v) => c.setFullScreenAdhanEnabled(v),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: PillButton(
                    text: 'تجربة الآذان الآن',
                    icon: Icons.notifications_active_rounded,
                    onClick: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AdhanAlertScreen(
                          controller: c,
                          prayerNameAr: 'الظهر (تجربة)',
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedPillButton(
                    text: _testCountdown > 0
                        ? 'بعد ${toArabicDigits(_testCountdown)} ث'
                        : 'اختبار بعد ١٠ ثوانٍ',
                    icon: Icons.timer_rounded,
                    onClick: _testCountdown > 0 ? () {} : _start10SecTest,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrayersCard(AppController c, AlDanafPalette p) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'مواقيت اليوم',
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: p.onBackground,
              ),
            ),
            const SizedBox(height: 8),
            for (final entry in c.todayPrayers)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  entry.type.nameAr,
                  style: TextStyle(
                    fontWeight: entry.isNext ? FontWeight.bold : FontWeight.w600,
                    color: entry.isNext ? p.primary : p.onBackground,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      entry.formatted12h(),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: entry.isNext ? p.primary : p.onBackground,
                      ),
                    ),
                    if (entry.type.isAdhanPrayer)
                      Switch.adaptive(
                        value: c.enabledAdhanPrayers.contains(entry.type.id),
                        onChanged: (_) => c.toggleAdhanPrayer(entry.type.id),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSheikhsCard(AppController c, AlDanafPalette p) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'اختيار صوت المؤذن',
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: p.onBackground,
              ),
            ),
            const SizedBox(height: 8),
            for (final s in famousSheikhs)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  s.id == c.selectedSheikhId
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: p.primary,
                ),
                title: Text(s.nameAr,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(s.subtitleAr,
                    style: TextStyle(fontSize: 12, color: p.onSurfaceVariant)),
                trailing: IconButton(
                  onPressed: () => c.previewAdhan(s),
                  icon: Icon(
                    c.audio.activeKind == 'adhan' &&
                            c.audio.activeId == s.id &&
                            c.isAudioPlaying
                        ? Icons.stop_circle_rounded
                        : Icons.play_circle_fill_rounded,
                    color: p.primary,
                    size: 30,
                  ),
                ),
                onTap: () => c.setSelectedSheikh(s.id),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalculationCard(AppController c, AlDanafPalette p) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'طريقة الحساب والمذهب',
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: p.onBackground,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<CalculationMethod>(
              initialValue: c.calcMethod,
              decoration: const InputDecoration(
                labelText: 'طريقة الحساب',
                border: OutlineInputBorder(),
              ),
              items: CalculationMethod.values
                  .map((m) => DropdownMenuItem(
                        value: m,
                        child: Text(m.nameAr, overflow: TextOverflow.ellipsis),
                      ))
                  .toList(),
              onChanged: (m) {
                if (m != null) c.setCalculationMethod(m);
              },
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<Madhab>(
              initialValue: c.madhab,
              decoration: const InputDecoration(
                labelText: 'المذهب (صلاة العصر)',
                border: OutlineInputBorder(),
              ),
              items: Madhab.values
                  .map((m) => DropdownMenuItem(
                        value: m,
                        child: Text(m.nameAr, overflow: TextOverflow.ellipsis),
                      ))
                  .toList(),
              onChanged: (m) {
                if (m != null) c.setMadhab(m);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCityPicker(BuildContext context, AppController c) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: presetCities.length,
          itemBuilder: (_, idx) {
            final city = presetCities[idx];
            return ListTile(
              title: Text(city.nameAr),
              onTap: () {
                c.setCity(city);
                Navigator.pop(ctx);
              },
            );
          },
        ),
      ),
    );
  }
}
