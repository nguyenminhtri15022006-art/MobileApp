import 'package:material_ui/material_ui.dart';
import '../theme/spa_colors.dart';
import '../theme/spa_spacing.dart';
import '../theme/spa_typography.dart';

class SpaFilterChipItem<T> {
  const SpaFilterChipItem({
    required this.value,
    required this.label,
    this.count,
  });

  final T value;
  final String label;
  final int? count;
}

class SpaFilterChips<T> extends StatelessWidget {
  const SpaFilterChips({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelected,
    this.padding = const EdgeInsets.symmetric(horizontal: SpaSpacing.pagePadding),
  });

  final List<SpaFilterChipItem<T>> items;
  final T selected;
  final ValueChanged<T> onSelected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _ChipPill(
              label: items[i].count != null
                  ? '${items[i].label} (${items[i].count})'
                  : items[i].label,
              isSelected: items[i].value == selected,
              onTap: () => onSelected(items[i].value),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChipPill extends StatelessWidget {
  const _ChipPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          gradient: isSelected ? SpaColors.goldButtonGradient : null,
          color: isSelected ? null : SpaColors.cardSurface,
          borderRadius: BorderRadius.circular(SpaSpacing.radiusPill),
          border: Border.all(
            color: isSelected ? SpaColors.goldDeep : SpaColors.goldBorder,
            width: 0.9,
          ),
        ),
        child: Text(
          label,
          style: SpaTypography.label.copyWith(
            color: isSelected ? SpaColors.textOnGold : SpaColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class SpaSegmentedTabs<T> extends StatelessWidget {
  const SpaSegmentedTabs({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelected,
  });

  final List<SpaFilterChipItem<T>> items;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: SpaColors.surfaceWarm,
        borderRadius: BorderRadius.circular(SpaSpacing.radiusMd),
        border: Border.all(color: SpaColors.goldBorder, width: 0.9),
      ),
      child: Row(
        children: items.map((item) {
          final isSelected = item.value == selected;
          final label =
              item.count != null ? '${item.label} (${item.count})' : item.label;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelected(item.value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                decoration: BoxDecoration(
                  gradient: isSelected ? SpaColors.goldButtonGradient : null,
                  borderRadius: BorderRadius.circular(SpaSpacing.radiusSm),
                ),
                alignment: Alignment.center,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpaTypography.label.copyWith(
                    color:
                        isSelected ? SpaColors.textOnGold : SpaColors.textSecondary,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
