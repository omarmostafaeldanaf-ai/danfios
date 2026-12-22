import 'package:flutter/material.dart';
import '../models/radio_models.dart';
import '../state/app_controller.dart';

class RadioScreen extends StatefulWidget {
  const RadioScreen({super.key, required this.controller});
  final AppController controller;

  @override
  State<RadioScreen> createState() => _RadioScreenState();
}

class _RadioScreenState extends State<RadioScreen> {
  RadioCategory _category = RadioCategory.all;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = c.palette;
    final active = c.activeRadioStation;

    final filtered = builtinRadioStations.where((s) {
      switch (_category) {
        case RadioCategory.all:
          return true;
        case RadioCategory.favorites:
          return c.favoriteRadioIds.contains(s.id);
        case RadioCategory.general:
        case RadioCategory.reciters:
          return s.category == _category;
      }
    }).toList();

    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(title: const Text('إذاعة القرآن الكريم')),
      body: Column(
        children: [
          // Player Console
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [p.primary, p.secondary],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.radio_rounded, color: p.onPrimary, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            active?.nameAr ?? 'اختر إذاعة للبدء',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: p.onPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            c.isAudioBuffering
                                ? 'جاري الاتصال بالبث…'
                                : (c.isAudioPlaying && active != null
                                    ? 'يبث مباشرة الآن'
                                    : 'متوقف'),
                            style: TextStyle(
                              fontSize: 12,
                              color: p.onPrimary.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (active != null)
                      IconButton(
                        icon: Icon(
                          c.isAudioPlaying
                              ? Icons.stop_circle_rounded
                              : Icons.play_circle_fill_rounded,
                          color: p.onPrimary,
                          size: 42,
                        ),
                        onPressed: () => c.isAudioPlaying
                            ? c.stopAudio()
                            : c.playRadio(active),
                      ),
                  ],
                ),
                if (c.audioError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    c.audioError!,
                    style: const TextStyle(color: Colors.amberAccent, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),

          // Category chips
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: RadioCategory.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final cat = RadioCategory.values[idx];
                return ChoiceChip(
                  label: Text(cat.labelAr),
                  selected: _category == cat,
                  onSelected: (_) => setState(() => _category = cat),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      'لا توجد إذاعات في المفضلة بعد',
                      style: TextStyle(color: p.onSurfaceVariant),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: filtered.length,
                    itemBuilder: (_, idx) {
                      final st = filtered[idx];
                      final isFav = c.favoriteRadioIds.contains(st.id);
                      final isCurrent = active?.id == st.id && c.isAudioPlaying;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        color: isCurrent ? p.primaryContainer : p.surface,
                        child: ListTile(
                          leading: IconButton(
                            icon: Icon(
                              isFav
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: isFav ? Colors.redAccent : p.onSurfaceVariant,
                            ),
                            onPressed: () => c.toggleFavoriteRadio(st.id),
                          ),
                          title: Text(
                            st.nameAr,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: isCurrent
                                  ? p.onPrimaryContainer
                                  : p.onBackground,
                            ),
                          ),
                          subtitle: Text(
                            st.subtitleAr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: isCurrent
                                  ? p.onPrimaryContainer.withValues(alpha: 0.8)
                                  : p.onSurfaceVariant,
                            ),
                          ),
                          trailing: Icon(
                            isCurrent
                                ? Icons.graphic_eq_rounded
                                : Icons.play_arrow_rounded,
                            color: isCurrent ? p.onPrimaryContainer : p.primary,
                          ),
                          onTap: () => c.playRadio(st),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
