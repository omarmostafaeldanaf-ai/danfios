import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/adhan_screen.dart';
import 'screens/adhkar_screen.dart';
import 'screens/home_screen.dart';
import 'screens/quran_screen.dart';
import 'screens/radio_screen.dart';
import 'services/audio_service.dart';
import 'services/hadith_repository.dart';
import 'services/mushaf_page_cache_service.dart';
import 'services/notification_service.dart';
import 'services/offline_recitation_repository.dart';
import 'services/quran_repository.dart';
import 'services/settings_service.dart';
import 'services/tafsir_repository.dart';
import 'state/app_controller.dart';
import 'widgets/floating_bottom_bar.dart';
import 'widgets/mushaf_font_setup_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController(
    settings: SettingsService(),
    quranRepo: QuranRepository(),
    mushafCache: MushafPageCacheService(),
    tafsirRepo: TafsirRepository(),
    hadithRepo: HadithRepository(),
    offlineRepo: OfflineRecitationRepository(),
    audio: AudioService(),
    notifications: NotificationService(),
  );
  controller.init();
  runApp(AlDanafApp(controller: controller));
}

class AlDanafApp extends StatefulWidget {
  const AlDanafApp({super.key, required this.controller});
  final AppController controller;

  @override
  State<AlDanafApp> createState() => _AlDanafAppState();
}

class _AlDanafAppState extends State<AlDanafApp> {
  bool _skippedFontSetup = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListenableBuilder(
      listenable: Listenable.merge([c, c.mushafCache]),
      builder: (context, _) {
        final palette = c.palette;
        return MaterialApp(
          title: 'الدنف',
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: palette.toThemeData(),
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: !c.isReady
                ? Scaffold(
                    backgroundColor: palette.background,
                    body: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'الدنف',
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                              color: palette.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          CircularProgressIndicator(color: palette.primary),
                        ],
                      ),
                    ),
                  )
                : (!c.mushafCache.state.isComplete && !_skippedFontSetup)
                    ? MushafFontSetupScreen(
                        cacheService: c.mushafCache,
                        palette: palette,
                        autoStartOnOpen: true,
                        onContinueToApp: () =>
                            setState(() => _skippedFontSetup = true),
                      )
                    : _MainShell(controller: c),
          ),
        );
      },
    );
  }
}

class _MainShell extends StatefulWidget {
  const _MainShell({required this.controller});
  final AppController controller;

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _tabIndex = 0;
  int? _quranTargetPage;

  void _openQuranPage(int page) {
    setState(() {
      _quranTargetPage = page;
      _tabIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _tabIndex,
        children: [
          HomeScreen(
            controller: c,
            onNavigateTab: (i) => setState(() => _tabIndex = i),
            onOpenQuranPage: _openQuranPage,
          ),
          QuranScreen(
            controller: c,
            initialPage: _quranTargetPage,
            onBackHome: () => setState(() => _tabIndex = 0),
          ),
          AdhanScreen(controller: c),
          AdhkarScreen(controller: c),
          RadioScreen(controller: c),
        ],
      ),
      bottomNavigationBar: _tabIndex == 1
          ? null
          : AlDanafBottomBar(
              currentIndex: _tabIndex,
              onTap: (i) => setState(() => _tabIndex = i),
              palette: c.palette,
            ),
    );
  }
}
