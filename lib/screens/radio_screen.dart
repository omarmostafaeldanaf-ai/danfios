import 'package:flutter/material.dart';
import '../models/quran_models.dart';
import '../models/radio_models.dart';
import '../state/app_controller.dart';
import '../widgets/vintage_radio_console.dart';

class RadioScreen extends StatefulWidget {
  const RadioScreen({super.key, required this.controller});
  final AppController controller;

  @override
  State<RadioScreen> createState() => _RadioScreenState();
}

class _RadioScreenState extends State<RadioScreen> {
  RadioCategory _category = RadioCategory.all;
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final p = c.palette;
        final stations = builtinRadioStations.where((s) {
          if (_category == RadioCategory.favorites &&
              !c.favoriteRadioIds.contains(s.id)) {
            return false;
          }
          if (_category == RadioCategory.general &&
              s.category != RadioCategory.general) {
            return false;
          }
          if (_category == RadioCategory.reciters &&
              s.category != RadioCategory.reciters) {
            return false;
          }
          if (_search.trim().isNotEmpty) {
            final q = normalizeArabicForSearch(_search.trim());
            return normalizeArabicForSearch('${s.nameAr} ${s.subtitleAr}')
                .contains(q);
          }
          return true;
        }).toList();

        return Scaffold(
          backgroundColor: p.background,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
              children: [
                Text(
                  'إذاعة القرآن الكريم',
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: p.onBackground,
                  ),
                ),
                const SizedBox(height: 10),
                VintageRadioConsoleCard(
                  controller: c,
                  stations: builtinRadioStations,
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: 'ابحث عن إذاعة أو قارئ...',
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
                    itemCount: RadioCategory.values.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, idx) {
                      final cat = RadioCategory.values[idx];
                      final label = cat == RadioCategory.favorites
                          ? '${cat.labelAr} (${toArabicDigits(c.favoriteRadioIds.length)})'
                          : cat.labelAr;
                      return ChoiceChip(
                        label: Text(label),
                        selected: cat == _category,
                        onSelected: (_) => setState(() => _category = cat),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                for (final st in stations)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: Icon(
                        c.audio.activeKind == 'radio' &&
                                c.audio.activeId == st.id &&
                                c.isAudioPlaying
                            ? Icons.graphic_eq_rounded
                            : Icons.radio_rounded,
                        color: p.primary,
                      ),
                      title: Text(st.nameAr,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(st.subtitleAr,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      trailing: IconButton(
                        onPressed: () => c.toggleFavoriteRadio(st.id),
                        icon: Icon(
                          c.favoriteRadioIds.contains(st.id)
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: p.tertiary,
                        ),
                      ),
                      onTap: () => c.playRadio(st),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
