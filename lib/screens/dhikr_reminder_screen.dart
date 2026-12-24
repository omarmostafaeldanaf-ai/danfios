import 'package:flutter/material.dart';
import '../models/dhikr_reminder_models.dart';
import '../models/quran_models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/islamic_ornaments.dart';

class DhikrReminderScreen extends StatefulWidget {
  const DhikrReminderScreen({super.key, required this.controller});
  final AppController controller;

  @override
  State<DhikrReminderScreen> createState() => _DhikrReminderScreenState();
}

class _DhikrReminderScreenState extends State<DhikrReminderScreen> {
  DhikrReminderCategory _category = DhikrReminderCategory.all;
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final p = c.palette;
        final phrases = c.allDhikrReminderPhrases.where((ph) {
          if (_category != DhikrReminderCategory.all &&
              ph.category != _category) {
            return false;
          }
          if (_search.trim().isNotEmpty) {
            final q = normalizeArabicForSearch(_search.trim());
            return normalizeArabicForSearch('${ph.shortTitleAr} ${ph.textAr}')
                .contains(q);
          }
          return true;
        }).toList();

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: p.background,
            appBar: AppBar(title: const Text('تذكير الأذكار الدوري')),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('تفعيل التذكير الدوري بالأذكار',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(c.dhikrReminderEnabled
                              ? 'كل ${toArabicDigits(c.dhikrReminderInterval)} دقيقة'
                              : 'متوقف حالياً'),
                          value: c.dhikrReminderEnabled,
                          onChanged: (v) async {
                            if (v) await c.notifications.requestPermissions();
                            await c.updateDhikrReminder(enabled: v);
                          },
                        ),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('ساعات الهدوء الليلية'),
                          subtitle: Text(
                              'من ${toArabicDigits(c.dhikrQuietStartHour)}:٠٠ إلى ${toArabicDigits(c.dhikrQuietEndHour)}:٠٠'),
                          value: c.dhikrQuietEnabled,
                          onChanged: (v) =>
                              c.updateDhikrReminder(quietEnabled: v),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _buildIntervalCard(c, p),
                const SizedBox(height: 12),
                _buildModeCard(c, p),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'مكتبة الأذكار (${toArabicDigits(c.dhikrReminderPhraseIds.length)} مختار)',
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: p.onBackground,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _showAddCustomDialog(context, c),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('إضافة ذكر خاص'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: 'ابحث في الأذكار...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: p.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: DhikrReminderCategory.values.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, idx) {
                      final cat = DhikrReminderCategory.values[idx];
                      return ChoiceChip(
                        label: Text(cat.labelAr),
                        selected: cat == _category,
                        onSelected: (_) => setState(() => _category = cat),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                for (final ph in phrases) _buildPhraseTile(c, ph, p),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildIntervalCard(AppController c, AlDanafPalette p) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'الفاصل الزمني: ${toArabicDigits(c.dhikrReminderInterval)} دقيقة',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ...dhikrIntervalPresets.map((preset) {
                  return ChoiceChip(
                    label: Text(preset.labelAr),
                    selected: c.dhikrReminderInterval == preset.minutes,
                    onSelected: (_) =>
                        c.updateDhikrReminder(intervalMinutes: preset.minutes),
                  );
                }),
                ActionChip(
                  avatar: const Icon(Icons.edit_rounded, size: 16),
                  label: const Text('تخصيص بالدقائق'),
                  onPressed: () async {
                    final ctrl = TextEditingController(
                      text: '${c.dhikrReminderInterval}',
                    );
                    final mins = await showDialog<int>(
                      context: context,
                      builder: (ctx) => Directionality(
                        textDirection: TextDirection.rtl,
                        child: AlertDialog(
                          title: const Text('تحديد الفاصل الزمني'),
                          content: TextField(
                            controller: ctrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'عدد الدقائق (مثال: 15)',
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('إلغاء'),
                            ),
                            FilledButton(
                              onPressed: () {
                                final v = int.tryParse(ctrl.text.trim());
                                if (v != null && v >= 1 && v <= 1440) {
                                  Navigator.pop(ctx, v);
                                }
                              },
                              child: const Text('حفظ'),
                            ),
                          ],
                        ),
                      ),
                    );
                    if (mins != null) {
                      await c.updateDhikrReminder(intervalMinutes: mins);
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeCard(AppController c, AlDanafPalette p) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('نظام التذكير',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SegmentedButton<DhikrReminderMode>(
              segments: DhikrReminderMode.values
                  .map((m) => ButtonSegment(value: m, label: Text(m.labelAr)))
                  .toList(),
              selected: {c.dhikrReminderMode},
              onSelectionChanged: (s) =>
                  c.updateDhikrReminder(mode: s.first),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhraseTile(
      AppController c, DhikrReminderPhrase ph, AlDanafPalette p) {
    final selected = c.dhikrReminderPhraseIds.contains(ph.id);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Checkbox(
          value: selected,
          onChanged: (v) {
            final next = List<String>.from(c.dhikrReminderPhraseIds);
            if (v == true) {
              if (!next.contains(ph.id)) next.add(ph.id);
            } else {
              next.remove(ph.id);
            }
            c.updateDhikrReminder(phraseIds: next);
          },
        ),
        title: Text(ph.shortTitleAr,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(ph.textAr, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (ph.hasSheikhAudio)
              IconButton(
                onPressed: () => c.playDhikrPhrase(ph),
                icon: Icon(Icons.volume_up_rounded, color: p.primary),
              ),
            if (ph.isCustom)
              IconButton(
                onPressed: () => c.removeCustomDhikrPhrase(ph.id),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
          ],
        ),
      ),
    );
  }

  void _showAddCustomDialog(BuildContext context, AppController c) {
    final titleCtrl = TextEditingController();
    final textCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إضافة ذكر خاص'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'عنوان مختصر'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: textCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'نص الذكر'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            PillButton(
              text: 'حفظ',
              onClick: () {
                if (textCtrl.text.trim().isNotEmpty) {
                  c.addCustomDhikrPhrase(titleCtrl.text, textCtrl.text);
                }
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }
}
