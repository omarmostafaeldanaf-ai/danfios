import 'package:flutter/material.dart';
import '../models/quran_models.dart';
import '../theme/app_theme.dart';

class QuranFontWeightSelector extends StatelessWidget {
  const QuranFontWeightSelector({
    super.key,
    required this.selectedWeight,
    required this.onSelectWeight,
    required this.palette,
  });

  final QuranFontWeight selectedWeight;
  final ValueChanged<QuranFontWeight> onSelectWeight;
  final AlDanafPalette palette;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: QuranFontWeight.values.map((weight) {
        final selected = weight == selectedWeight;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => onSelectWeight(weight),
              child: Container(
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? palette.primary : palette.surfaceContainer,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected
                        ? palette.primary
                        : palette.outline.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  weight.labelAr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? palette.onPrimary : palette.onBackground,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
