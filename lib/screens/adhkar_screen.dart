import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/adhkar_models.dart';
import '../models/quran_models.dart';
import '../state/app_controller.dart';

class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key, required this.controller});
  final AppController controller;

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  int _tab = 0; // 0 = Adhkar, 1 = Sabha
  AdhkarCategory _category = AdhkarCategory.morning;
  final Map<String, int> _counts = {};

  @override
  Widget build(BuildContext context) {
    final p = widget.controller.palette;
    final items =
        adhkarCatalog.where((i) => i.category == _category).toList();

    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        title: const Text('الأذكار والسبحة'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(
                  value: 0,
                  label: Text('الأذكار'),
                  icon: Icon(Icons.auto_awesome_rounded),
                ),
                ButtonSegment(
                  value: 1,
                  label: Text('السبحة الإلكترونية'),
                  icon: Icon(Icons.touch_app_rounded),
                ),
              ],
              selected: {_tab},
              onSelectionChanged: (s) => setState(() => _tab = s.first),
            ),
          ),
          Expanded(
            child: _tab == 0
                ? Column(
                    children: [
                      SizedBox(
                        height: 44,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: AdhkarCategory.values.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (_, idx) {
                            final cat = AdhkarCategory.values[idx];
                            final selected = cat == _category;
                            return ChoiceChip(
                              label: Text(cat.titleAr),
                              selected: selected,
                              onSelected: (_) =>
                                  setState(() => _category = cat),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                          itemCount: items.length,
                          itemBuilder: (_, idx) {
                            final item = items[idx];
                            final current = _counts[item.id] ?? 0;
                            final done = current >= item.targetCount;
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              color: done
                                  ? p.primaryContainer.withValues(alpha: 0.45)
                                  : p.surface,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () {
                                  if (done) return;
                                  HapticFeedback.lightImpact();
                                  setState(() {
                                    _counts[item.id] = current + 1;
                                  });
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.titleAr,
                                              style: TextStyle(
                                                fontWeight: FontWeight.w700,
                                                color: p.primary,
                                                fontSize: 14.5,
                                              ),
                                            ),
                                          ),
                                          if (current > 0)
                                            IconButton(
                                              icon: const Icon(
                                                  Icons.refresh_rounded,
                                                  size: 18),
                                              onPressed: () => setState(
                                                () => _counts[item.id] = 0,
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        item.textAr,
                                        textAlign: TextAlign.right,
                                        style: TextStyle(
                                          fontFamily: 'Amiri',
                                          fontSize: 19,
                                          height: 1.85,
                                          color: p.onBackground,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.sourceAr,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: p.onSurfaceVariant,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: done
                                                  ? p.primary
                                                  : p.primaryContainer,
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                            child: Text(
                                              '${toArabicDigits(current)} / ${toArabicDigits(item.targetCount)}',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w700,
                                                color: done
                                                    ? p.onPrimary
                                                    : p.onPrimaryContainer,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  )
                : _SabhaView(controller: widget.controller),
          ),
        ],
      ),
    );
  }
}

class _SabhaView extends StatelessWidget {
  const _SabhaView({required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    final phrase = controller.currentTasbeehPhrase;
    final count = controller.tasbeehCount;
    final progress = (count % phrase.defaultTarget) / phrase.defaultTarget;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
      child: Column(
        children: [
          DropdownButtonFormField<String>(
            initialValue: phrase.id,
            decoration: InputDecoration(
              labelText: 'اختر الذكر',
              filled: true,
              fillColor: p.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            items: tasbeehPhrases
                .map((e) => DropdownMenuItem(
                      value: e.id,
                      child: Text(e.textAr, overflow: TextOverflow.ellipsis),
                    ))
                .toList(),
            onChanged: (v) {
              if (v != null) controller.selectTasbeehPhrase(v);
            },
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              controller.incrementTasbeeh();
            },
            child: SizedBox(
              width: 230,
              height: 230,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 230,
                    height: 230,
                    child: CircularProgressIndicator(
                      value: progress == 0 && count > 0 ? 1 : progress,
                      strokeWidth: 10,
                      backgroundColor: p.outline.withValues(alpha: 0.25),
                      valueColor: AlwaysStoppedAnimation(p.primary),
                    ),
                  ),
                  Container(
                    width: 192,
                    height: 192,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: p.primary,
                      boxShadow: [
                        BoxShadow(
                          color: p.primary.withValues(alpha: 0.35),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          toArabicDigits(count),
                          style: TextStyle(
                            fontSize: 50,
                            fontWeight: FontWeight.w700,
                            color: p.onPrimary,
                          ),
                        ),
                        Text(
                          'اضغط للتسبيح',
                          style: TextStyle(
                            fontSize: 13,
                            color: p.onPrimary.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'الهدف: ${toArabicDigits(phrase.defaultTarget)} • الدورات المكتملة: ${toArabicDigits(count ~/ phrase.defaultTarget)}',
            style: TextStyle(color: p.onSurfaceVariant, fontSize: 13),
          ),
          const Spacer(),
          OutlinedButton.icon(
            onPressed: controller.resetTasbeeh,
            icon: const Icon(Icons.restart_alt_rounded),
            label: const Text('تصفير العداد'),
          ),
        ],
      ),
    );
  }
}
