import 'package:material_ui/material_ui.dart';
import '../../../core/theme/spa_colors.dart';
import '../../../core/theme/spa_spacing.dart';
import '../../../core/theme/spa_typography.dart';
import '../../../core/utils/spa_formatters.dart';
import '../../../core/widgets/spa_button.dart';
import '../../../core/widgets/spa_card.dart';
import '../../../core/widgets/spa_date_picker.dart';
import '../../../core/widgets/spa_empty_state.dart';
import '../../../core/widgets/spa_filter_chips.dart';
import '../../../core/widgets/spa_kpi_card.dart';
import '../../../core/widgets/spa_mobile_shell.dart';
import '../../../core/widgets/spa_status_badge.dart';
import '../../../state/spa_app_state.dart';

/// QL12 (1/4) – Hiệu suất phục vụ: Tổng quan | Theo KTV | Theo dịch vụ
/// Tham chiếu bố cục: hieusuatnv.png, hieusuatdv.png (hệ vàng–kem)
class ServicePerformanceScreen extends StatefulWidget {
  const ServicePerformanceScreen({super.key});

  @override
  State<ServicePerformanceScreen> createState() =>
      _ServicePerformanceScreenState();
}

class _ServicePerformanceScreenState extends State<ServicePerformanceScreen> {
  int _tab = 0; // 0: Tổng quan, 1: Theo KTV, 2: Theo dịch vụ
  String _search = '';
  SpaDateSelection _range = SpaDateSelection(
    isRange: true,
    startDate: DateTime(2026, 12, 1),
    endDate: DateTime(2026, 12, 17),
  );

  static const _serviceStats = [
    ('Gội đầu dưỡng sinh', 53, 48, 5, 91, 3, 1, 1),
    ('Massage toàn thân', 40, 36, 4, 90, 2, 1, 1),
    ('Massage cổ vai gáy', 27, 24, 3, 89, 2, 1, 0),
  ];

  static const _ktvStats = [
    ('Mai Linh', 'KTV', 4.9, 26, 24, 2, 92, 18, 0),
    ('Hoàng Anh', 'KTV', 4.8, 22, 20, 2, 91, 14, 0),
    ('Thu An', 'KTV', 4.9, 20, 19, 1, 95, 15, 0),
  ];

  static const _weekBars = [
    ('11/12', 14),
    ('12/12', 18),
    ('13/12', 20),
    ('14/12', 15),
    ('15/12', 13),
    ('16/12', 16),
    ('17/12', 12),
  ];

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(state.currentUser!.branchId);

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Hiệu suất phục vụ',
              subtitle: '$branchName · ${_range.displayLabel}',
              trailing: IconButton(
                onPressed: () async {
                  final picked = await showSpaDateSelectionSheet(
                    context: context,
                    initial: _range,
                  );
                  if (picked != null) setState(() => _range = picked);
                },
                icon: const Icon(
                  Icons.date_range_rounded,
                  color: SpaColors.goldDeep,
                ),
                visualDensity: VisualDensity.compact,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: SpaSegmentedTabs<int>(
                items: const [
                  SpaFilterChipItem(value: 0, label: 'Tổng quan'),
                  SpaFilterChipItem(value: 1, label: 'Theo KTV'),
                  SpaFilterChipItem(value: 2, label: 'Theo dịch vụ'),
                ],
                selected: _tab,
                onSelected: (v) => setState(() {
                  _tab = v;
                  _search = '';
                }),
              ),
            ),
            Expanded(
              child: switch (_tab) {
                0 => _buildOverview(context),
                1 => _buildByKtv(context),
                _ => _buildByService(context),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverview(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      children: [
        Row(
          children: const [
            SpaKpiCard(
              icon: Icons.event_note_outlined,
              label: 'Theo lịch',
              value: '120',
            ),
            SizedBox(width: 8),
            SpaKpiCard(
              icon: Icons.check_circle_outline_rounded,
              label: 'Hoàn thành',
              value: '108',
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: const [
            SpaKpiCard(
              icon: Icons.cancel_outlined,
              label: 'Huỷ',
              value: '12',
              valueColor: SpaColors.error,
            ),
            SizedBox(width: 8),
            SpaKpiCard(
              icon: Icons.percent_rounded,
              label: 'Tỷ lệ HT',
              value: '90%',
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Biểu đồ cột 7 ngày (vàng–kem thay xanh)
        SpaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Lượt hoàn thành trong 7 ngày gần nhất',
                style: SpaTypography.cardTitle,
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 126,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: _weekBars.map((b) {
                    final ratio = b.$2 / 22.0;
                    return Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text('${b.$2}', style: SpaTypography.micro),
                          const SizedBox(height: 4),
                          Container(
                            height: 82 * ratio,
                            width: 20,
                            decoration: BoxDecoration(
                              gradient: SpaColors.goldButtonGradient,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(b.$1, style: SpaTypography.micro),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SpaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Theo dịch vụ (Hoàn thành)',
                  style: SpaTypography.sectionTitle),
              const SizedBox(height: 8),
              for (final s in _serviceStats)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Expanded(child: Text(s.$1, style: SpaTypography.bodyMedium)),
                      Text(
                        '${s.$3} lượt (${s.$5}%)',
                        style: SpaTypography.cardTitle
                            .copyWith(color: SpaColors.goldDeep),
                      ),
                    ],
                  ),
                ),
              const Divider(height: 16),
              Row(
                children: const [
                  Expanded(
                    child: Text('Tổng cộng', style: SpaTypography.cardTitle),
                  ),
                  Text('108 / 120 lượt (90%)', style: SpaTypography.cardTitle),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const SpaNoticeBanner(
          message:
              'Tỷ lệ hoàn thành = 108 / 120 lượt theo lịch · Cần xem lại: 3 phản ánh khách hàng.',
        ),
      ],
    );
  }

  Widget _buildByKtv(BuildContext context) {
    final list = _ktvStats.where((k) {
      if (_search.trim().isEmpty) return true;
      return SpaFormatters.normalizeSearch(k.$1)
          .contains(SpaFormatters.normalizeSearch(_search));
    }).toList();

    return Column(
      children: [
        Padding(
          padding: SpaSpacing.pageHorizontal,
          child: TextField(
            onChanged: (v) => setState(() => _search = v),
            style: SpaTypography.body,
            decoration: const InputDecoration(
              hintText: 'Tìm nhân viên KTV...',
              prefixIcon: Icon(Icons.search_rounded, size: 18),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
            itemCount: list.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, idx) {
              if (idx == list.length) {
                return const SpaNoticeBanner(
                  message: 'Khách huỷ không mặc định là lỗi KTV (hieusuatnv.png).',
                );
              }
              final k = list[idx];
              return SpaCard(
                onTap: () => _openKtvDetail(context, k),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('${k.$1} · ${k.$2}',
                                  style: SpaTypography.cardTitle),
                              const SizedBox(width: 6),
                              Text(
                                '★ ${k.$3}',
                                style: SpaTypography.caption
                                    .copyWith(color: SpaColors.goldDeep),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${k.$4} theo lịch · ${k.$5} hoàn thành · ${k.$6} khách huỷ',
                            style: SpaTypography.caption,
                          ),
                        ],
                      ),
                    ),
                    SpaStatusBadge(
                      label: '${k.$7}%',
                      tone: SpaBadgeTone.active,
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: SpaColors.textSecondary,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _openKtvDetail(
    BuildContext context,
    (String, String, double, int, int, int, int, int, int) k,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: SpaColors.backgroundCream,
          body: SafeArea(
            child: Column(
              children: [
                SpaSubHeader(
                  title: 'Chi tiết KTV · ${k.$1}',
                  subtitle: _range.displayLabel,
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                    children: [
                      Row(
                        children: [
                          SpaKpiCard(
                            icon: Icons.event_note_outlined,
                            label: 'Theo lịch',
                            value: '${k.$4}',
                          ),
                          const SizedBox(width: 8),
                          SpaKpiCard(
                            icon: Icons.check_circle_outline,
                            label: 'Hoàn thành',
                            value: '${k.$5}',
                          ),
                          const SizedBox(width: 8),
                          SpaKpiCard(
                            icon: Icons.percent_rounded,
                            label: 'Tỷ lệ HT',
                            value: '${k.$7}%',
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SpaCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('Dịch vụ đã làm',
                                style: SpaTypography.sectionTitle),
                            SizedBox(height: 8),
                            _StatLine('Gội đầu dưỡng sinh', '12 lượt'),
                            _StatLine('Massage toàn thân', '8 lượt'),
                            _StatLine('Massage cổ vai gáy', '4 lượt'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SpaCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Chất lượng phục vụ',
                                style: SpaTypography.sectionTitle),
                            const SizedBox(height: 8),
                            _StatLine('Đánh giá TB', '${k.$3}/5 (${k.$8} đánh giá)'),
                            _StatLine('Phản ánh đã xác minh', '${k.$9}'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      SpaButton(
                        label: 'Xem danh sách lượt (${k.$4})',
                        onPressed: () => _openTurnsList(context, k.$1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildByService(BuildContext context) {
    final list = _serviceStats.where((s) {
      if (_search.trim().isEmpty) return true;
      return SpaFormatters.normalizeSearch(s.$1)
          .contains(SpaFormatters.normalizeSearch(_search));
    }).toList();

    return Column(
      children: [
        Padding(
          padding: SpaSpacing.pageHorizontal,
          child: TextField(
            onChanged: (v) => setState(() => _search = v),
            style: SpaTypography.body,
            decoration: const InputDecoration(
              hintText: 'Tìm dịch vụ...',
              prefixIcon: Icon(Icons.search_rounded, size: 18),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
            itemCount: list.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, idx) {
              if (idx == list.length) {
                return const SpaNoticeBanner(
                  message: 'Tổng kết: 108 hoàn thành / 120 lượt theo lịch.',
                );
              }
              final s = list[idx];
              return SpaCard(
                onTap: () => _openServiceDetail(context, s),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.$1, style: SpaTypography.cardTitle),
                          Text(
                            '${s.$2} lượt theo lịch · ${s.$3} hoàn thành · ${s.$4} huỷ',
                            style: SpaTypography.caption,
                          ),
                        ],
                      ),
                    ),
                    SpaStatusBadge(
                      label: '${s.$5}%',
                      tone: SpaBadgeTone.active,
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: SpaColors.textSecondary,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _openServiceDetail(
    BuildContext context,
    (String, int, int, int, int, int, int, int) s,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: SpaColors.backgroundCream,
          body: SafeArea(
            child: Column(
              children: [
                SpaSubHeader(
                  title: 'Chi tiết · ${s.$1}',
                  subtitle: _range.displayLabel,
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                    children: [
                      Row(
                        children: [
                          SpaKpiCard(
                            icon: Icons.event_note_outlined,
                            label: 'Theo lịch',
                            value: '${s.$2}',
                          ),
                          const SizedBox(width: 8),
                          SpaKpiCard(
                            icon: Icons.check_circle_outline,
                            label: 'Hoàn thành',
                            value: '${s.$3}',
                          ),
                          const SizedBox(width: 8),
                          SpaKpiCard(
                            icon: Icons.cancel_outlined,
                            label: 'Huỷ',
                            value: '${s.$4}',
                            valueColor: SpaColors.error,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SpaCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Lý do huỷ',
                                style: SpaTypography.sectionTitle),
                            const SizedBox(height: 8),
                            _StatLine('Khách huỷ', '${s.$6}'),
                            _StatLine('Khách không đến', '${s.$7}'),
                            _StatLine('Spa huỷ', '${s.$8}'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      const SpaCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Nhân viên phục vụ',
                                style: SpaTypography.sectionTitle),
                            SizedBox(height: 8),
                            _StatLine('Mai Linh', '12 lượt'),
                            _StatLine('Hoàng Anh', '10 lượt'),
                            _StatLine('Thu An', '8 lượt'),
                            _StatLine('KTV khác', '18 lượt'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      SpaButton(
                        label: 'Xem danh sách lượt (${s.$2})',
                        onPressed: () => _openTurnsList(context, s.$1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openTurnsList(BuildContext context, String filterLabel) {
    final turns = const [
      ('#PV1024', 'Nguyễn Thu An', '16/12 10:30', 'Mai Linh', 'Hoàn thành', true),
      ('#PV1018', 'Chị Minh Châu', '15/12 14:00', 'Hoàng Anh', 'Hoàn thành', true),
      ('#PV1009', 'Chị Hải Yến', '14/12 16:00', 'Khách huỷ trước 3h', 'Khách huỷ', false),
    ];

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: SpaColors.backgroundCream,
          body: SafeArea(
            child: Column(
              children: [
                SpaSubHeader(
                  title: 'Danh sách lượt · $filterLabel',
                  subtitle: _range.displayLabel,
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                    itemCount: turns.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final t = turns[idx];
                      return SpaCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${t.$1} · ${t.$2}',
                                      style: SpaTypography.cardTitle),
                                  Text('${t.$3} · ${t.$4}',
                                      style: SpaTypography.caption),
                                ],
                              ),
                            ),
                            SpaStatusBadge(
                              label: t.$5,
                              tone: t.$6
                                  ? SpaBadgeTone.solidGold
                                  : SpaBadgeTone.error,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatLine extends StatelessWidget {
  const _StatLine(this.k, this.v);
  final String k;
  final String v;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(k, style: SpaTypography.bodySecondary)),
          Text(v, style: SpaTypography.bodyMedium),
        ],
      ),
    );
  }
}
