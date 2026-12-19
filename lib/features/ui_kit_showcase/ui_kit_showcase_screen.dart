import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_spacing.dart';
import '../../core/theme/spa_typography.dart';
import '../../core/widgets/spa_attendance_card.dart';
import '../../core/widgets/spa_before_after_card.dart';
import '../../core/widgets/spa_button.dart';
import '../../core/widgets/spa_card.dart';
import '../../core/widgets/spa_date_picker.dart';
import '../../core/widgets/spa_empty_state.dart';
import '../../core/widgets/spa_filter_chips.dart';
import '../../core/widgets/spa_kpi_card.dart';
import '../../core/widgets/spa_lotus_motif.dart';
import '../../core/widgets/spa_mobile_shell.dart';
import '../../core/widgets/spa_status_badge.dart';
import '../../core/widgets/spa_text_field.dart';
import '../../core/widgets/spa_timeline_tile.dart';

/// Màn Showcase để kiểm duyệt toàn bộ Design System & UI Kit vàng–kem Spa Bảo Thy
class UiKitShowcaseScreen extends StatefulWidget {
  const UiKitShowcaseScreen({super.key});

  @override
  State<UiKitShowcaseScreen> createState() => _UiKitShowcaseScreenState();
}

class _UiKitShowcaseScreenState extends State<UiKitShowcaseScreen> {
  String _chip = 'all';
  String _seg = 'single';
  SpaDateSelection _dateSelection = SpaDateSelection(
    isRange: false,
    startDate: DateTime(2026, 12, 17),
    endDate: DateTime(2026, 12, 17),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'UI Kit · Spa Bảo Thy',
              subtitle: 'Hệ thiết kế vàng–kem · Be Vietnam Pro · 390×844dp',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  const _SectionHeading('1. Bảng màu chuẩn (Không dùng xanh)'),
                  SpaCard(
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: const [
                        _ColorSwatch('Vàng chính', '#C58A22', SpaColors.goldPrimary),
                        _ColorSwatch('Vàng đậm', '#9A610F', SpaColors.goldDeep),
                        _ColorSwatch('Vàng nhạt', '#F6DEAB', SpaColors.goldSoft),
                        _ColorSwatch('Nền kem', '#FFF9EF', SpaColors.backgroundCream),
                        _ColorSwatch('Nền thẻ', '#FFFCF7', SpaColors.cardSurface),
                        _ColorSwatch('Chữ chính', '#30231D', SpaColors.textPrimary),
                        _ColorSwatch('Chữ phụ', '#705D50', SpaColors.textSecondary),
                        _ColorSwatch('Lỗi (Đỏ)', '#C63D2F', SpaColors.error),
                        _ColorSwatch('Cảnh báo', '#D97706', SpaColors.warning),
                        _ColorSwatch('Trung tính', '#6E655F', SpaColors.neutral),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _SectionHeading('2. Thang chữ (Be Vietnam Pro)'),
                  const SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tiêu đề màn hình · 20sp Bold',
                            style: SpaTypography.screenTitle),
                        SizedBox(height: 6),
                        Text('Tiêu đề mục · 16sp Bold',
                            style: SpaTypography.sectionTitle),
                        SizedBox(height: 6),
                        Text('Nội dung chính · 13.5sp Regular — Spa Bảo Thy',
                            style: SpaTypography.body),
                        SizedBox(height: 6),
                        Text('Nhãn phụ · 11–12sp Medium',
                            style: SpaTypography.caption),
                        SizedBox(height: 6),
                        Text('18.400.000đ · 22sp ExtraBold',
                            style: SpaTypography.kpiValue),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _SectionHeading('3. Trạng thái & Nút bấm'),
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            SpaStatusBadge(
                                label: 'Đang làm', tone: SpaBadgeTone.active, showDot: true),
                            SpaStatusBadge(
                                label: 'Sắp đến', tone: SpaBadgeTone.warning),
                            SpaStatusBadge(
                                label: 'Thiếu giờ ra', tone: SpaBadgeTone.error),
                            SpaStatusBadge(
                                label: 'Chỉ xem', tone: SpaBadgeTone.neutral),
                            SpaStatusBadge(
                                label: 'Đã duyệt', tone: SpaBadgeTone.solidGold),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SpaButton(
                          label: 'Nút chính (#9A610F Gradient)',
                          icon: Icons.check_rounded,
                          onPressed: () {},
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: SpaButton(
                                label: 'Nút phụ',
                                variant: SpaButtonVariant.secondary,
                                compact: true,
                                onPressed: () {},
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: SpaButton(
                                label: 'Xóa / Từ chối',
                                variant: SpaButtonVariant.danger,
                                compact: true,
                                onPressed: () {},
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _SectionHeading('4. Thẻ Chấm công & KPI Trang chủ'),
                  SpaAttendanceCard(
                    shiftName: 'Ca 1',
                    shiftHours: '08:30 – 14:00',
                    checkInText: 'Vào 08:29',
                    statusLabel: 'Đang làm',
                    statusTone: SpaBadgeTone.active,
                    actionLabel: 'Ra ca',
                    actionIcon: Icons.logout_rounded,
                    onAction: () {},
                    onHistoryTap: () {},
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      SpaKpiCard(
                        icon: Icons.calendar_today_rounded,
                        label: 'Lịch hẹn hôm nay',
                        value: '6',
                        onTap: () {},
                      ),
                      const SizedBox(width: 8),
                      SpaKpiCard(
                        icon: Icons.groups_outlined,
                        label: 'Khách sắp đến',
                        value: '2',
                        onTap: () {},
                      ),
                      const SizedBox(width: 8),
                      SpaKpiCard(
                        icon: Icons.schedule_rounded,
                        label: 'Đang phục vụ',
                        value: '1',
                        onTap: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const _SectionHeading('5. Bộ lọc, Chọn ngày/Khoảng ngày & Input'),
                  SpaSegmentedTabs<String>(
                    items: const [
                      SpaFilterChipItem(value: 'single', label: 'Đang áp dụng'),
                      SpaFilterChipItem(value: 'history', label: 'Lịch sử đề xuất'),
                    ],
                    selected: _seg,
                    onSelected: (v) => setState(() => _seg = v),
                  ),
                  const SizedBox(height: 10),
                  SpaFilterChips<String>(
                    padding: EdgeInsets.zero,
                    items: const [
                      SpaFilterChipItem(value: 'all', label: 'Tất cả', count: 12),
                      SpaFilterChipItem(value: 'pending', label: 'Chờ duyệt', count: 2),
                      SpaFilterChipItem(value: 'warn', label: 'Cần kiểm tra', count: 1),
                    ],
                    selected: _chip,
                    onSelected: (v) => setState(() => _chip = v),
                  ),
                  const SizedBox(height: 10),
                  SpaCard(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Thời gian lọc: ${_dateSelection.displayLabel}',
                                style: SpaTypography.bodyMedium,
                              ),
                            ),
                            SpaButton(
                              label: 'Chọn ngày',
                              variant: SpaButtonVariant.secondary,
                              compact: true,
                              expand: false,
                              icon: Icons.date_range_rounded,
                              onPressed: () async {
                                final picked = await showSpaDateSelectionSheet(
                                  context: context,
                                  initial: _dateSelection,
                                );
                                if (picked != null) {
                                  setState(() => _dateSelection = picked);
                                }
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const SpaTextField(
                          label: 'Lý do điều chỉnh',
                          requiredField: true,
                          hintText: 'Nhập lý do bắt buộc...',
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _SectionHeading('6. Component Trước–Sau, Lịch sử & Timeline'),
                  const SpaPolicyHistoryCard(
                    code: 'TL-006',
                    title: 'Lương chức vụ · Kỹ thuật viên',
                    subtitle: 'CN Quận 3 · 6 nhân viên áp dụng',
                    beforeValue: '60.000đ/giờ',
                    afterValue: '65.000đ/giờ',
                    effectiveDateLabel: '01/01/2027',
                    proposerLabel: 'QL Mai Anh',
                    statusLabel: 'Chờ chủ duyệt',
                    statusTone: SpaBadgeTone.warning,
                  ),
                  const SizedBox(height: 10),
                  const SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            SpaLotusIcon(size: 18, filled: true),
                            SizedBox(width: 6),
                            Text('Công việc được giao',
                                style: SpaTypography.cardTitle),
                          ],
                        ),
                        SizedBox(height: 6),
                        SpaTaskTimelineTile(
                          timeLabel: '10:00',
                          title: 'Đón khách Chị Mai',
                          statusLabel: 'Sắp đến',
                          statusTone: SpaBadgeTone.warning,
                          isFirst: true,
                        ),
                        SpaTaskTimelineTile(
                          timeLabel: '10:30',
                          title: 'Xác nhận cọc Chị An',
                          statusLabel: 'Đang làm',
                          statusTone: SpaBadgeTone.solidGold,
                          isLast: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const SpaNoticeBanner(
                    title: 'Thông báo nghiệp vụ',
                    message:
                        'Toàn bộ 70+ màn hình sẽ tái sử dụng đúng bộ UI Kit này để đảm bảo đồng bộ tuyệt đối.',
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: SpaTypography.sectionTitle),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch(this.name, this.hex, this.color);

  final String name;
  final String hex;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 98,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: SpaColors.goldBorder),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpaTypography.micro.copyWith(color: SpaColors.textPrimary),
                ),
                Text(hex, style: SpaTypography.micro.copyWith(fontSize: 9.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
