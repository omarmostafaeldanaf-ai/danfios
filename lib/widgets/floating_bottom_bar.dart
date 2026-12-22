import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FloatingNavItem {
  const FloatingNavItem(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class AlDanafBottomBar extends StatelessWidget {
  const AlDanafBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.palette,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final AlDanafPalette palette;

  static const List<FloatingNavItem> items = [
    FloatingNavItem('الرئيسية', Icons.home_outlined, Icons.home_rounded),
    FloatingNavItem('المصحف', Icons.menu_book_outlined, Icons.menu_book_rounded),
    FloatingNavItem('الصلاة', Icons.access_time_outlined, Icons.access_time_filled),
    FloatingNavItem('الأذكار', Icons.auto_awesome_outlined, Icons.auto_awesome),
    FloatingNavItem('الإذاعة', Icons.radio_outlined, Icons.radio_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: Container(
          height: 66,
          decoration: BoxDecoration(
            color: palette.surface.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: palette.outline.withValues(alpha: 0.45)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: palette.isDark ? 0.45 : 0.12),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(items.length, (idx) {
              final item = items[idx];
              final selected = idx == currentIndex;
              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => onTap(idx),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? palette.primaryContainer
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          selected ? item.selectedIcon : item.icon,
                          size: 22,
                          color: selected
                              ? palette.onPrimaryContainer
                              : palette.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected
                              ? palette.primary
                              : palette.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
