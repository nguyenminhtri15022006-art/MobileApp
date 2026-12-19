import 'package:material_ui/material_ui.dart';
import '../theme/spa_colors.dart';
import '../theme/spa_spacing.dart';
import '../theme/spa_typography.dart';
import '../utils/spa_formatters.dart';
import 'spa_button.dart';
import 'spa_confirm_sheet.dart';
import 'spa_filter_chips.dart';

/// Kết quả bộ chọn thời gian dùng chung (Một ngày hoặc Khoảng ngày - QD19/QD23)
class SpaDateSelection {
  const SpaDateSelection({
    required this.isRange,
    required this.startDate,
    required this.endDate,
  });

  final bool isRange;
  final DateTime startDate;
  final DateTime endDate;

  String get displayLabel {
    if (!isRange ||
        (startDate.year == endDate.year &&
            startDate.month == endDate.month &&
            startDate.day == endDate.day)) {
      return SpaFormatters.date(startDate);
    }
    return '${SpaFormatters.dateShort(startDate)} – ${SpaFormatters.date(endDate)}';
  }
}

Future<SpaDateSelection?> showSpaDateSelectionSheet({
  required BuildContext context,
  required SpaDateSelection initial,
}) {
  return showSpaBottomSheet<SpaDateSelection>(
    context: context,
    title: 'Chọn thời gian',
    subtitle: 'Chọn một ngày hoặc khoảng từ ngày đến ngày',
    child: _SpaDateSelectionBody(initial: initial),
  );
}

class _SpaDateSelectionBody extends StatefulWidget {
  const _SpaDateSelectionBody({required this.initial});

  final SpaDateSelection initial;

  @override
  State<_SpaDateSelectionBody> createState() => _SpaDateSelectionBodyState();
}

class _SpaDateSelectionBodyState extends State<_SpaDateSelectionBody> {
  late bool _isRange;
  late DateTime _start;
  late DateTime _end;
  String? _error;

  @override
  void initState() {
    super.initState();
    _isRange = widget.initial.isRange;
    _start = widget.initial.startDate;
    _end = widget.initial.endDate;
  }

  Future<void> _pickDate(bool isStart) async {
    final current = isStart ? _start : _end;
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2028, 12, 31),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: SpaColors.goldDeep,
              onPrimary: SpaColors.textOnGold,
              surface: SpaColors.cardSurface,
              onSurface: SpaColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked == null) return;
    setState(() {
      _error = null;
      if (isStart) {
        _start = picked;
        if (!_isRange || _end.isBefore(_start)) {
          _end = picked;
        }
      } else {
        _end = picked;
      }
    });
  }

  void _apply() {
    if (_isRange && _end.isBefore(_start)) {
      setState(() {
        _error = 'Ngày kết thúc không được trước ngày bắt đầu.';
      });
      return;
    }
    Navigator.of(context).pop(
      SpaDateSelection(
        isRange: _isRange,
        startDate: _start,
        endDate: _isRange ? _end : _start,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SpaSegmentedTabs<bool>(
          items: const [
            SpaFilterChipItem(value: false, label: 'Một ngày'),
            SpaFilterChipItem(value: true, label: 'Khoảng ngày'),
          ],
          selected: _isRange,
          onSelected: (v) => setState(() {
            _isRange = v;
            _error = null;
          }),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _DatePickTile(
                label: _isRange ? 'Từ ngày' : 'Ngày chọn',
                value: SpaFormatters.date(_start),
                onTap: () => _pickDate(true),
              ),
            ),
            if (_isRange) ...[
              const SizedBox(width: 10),
              Expanded(
                child: _DatePickTile(
                  label: 'Đến ngày',
                  value: SpaFormatters.date(_end),
                  onTap: () => _pickDate(false),
                ),
              ),
            ],
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(
            _error!,
            style: SpaTypography.caption.copyWith(color: SpaColors.error),
          ),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: SpaButton(
                label: 'Hủy',
                variant: SpaButtonVariant.secondary,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SpaButton(
                label: 'Áp dụng',
                onPressed: _apply,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DatePickTile extends StatelessWidget {
  const _DatePickTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(SpaSpacing.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: SpaColors.backgroundCream,
          borderRadius: BorderRadius.circular(SpaSpacing.radiusMd),
          border: Border.all(color: SpaColors.goldBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: SpaTypography.caption),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 15,
                  color: SpaColors.goldDeep,
                ),
                const SizedBox(width: 6),
                Text(value, style: SpaTypography.bodyMedium),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
