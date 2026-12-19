import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_spacing.dart';
import '../../core/theme/spa_typography.dart';
import '../../core/utils/spa_formatters.dart';
import '../../core/widgets/spa_before_after_card.dart';
import '../../core/widgets/spa_card.dart';
import '../../core/widgets/spa_empty_state.dart';
import '../../core/widgets/spa_kpi_card.dart';
import '../../core/widgets/spa_lotus_motif.dart';
import '../../core/widgets/spa_status_badge.dart';
import '../../models/spa_models.dart';
import '../../state/spa_app_state.dart';

/// Khung xem trước có dữ liệu thật từ Store cho các tab chuyên biệt theo vai trò
/// (Sẽ mở rộng đầy đủ luồng con ở đợt 2 sau khi bạn duyệt nền giao diện)

class ReceptionistBookingPreviewTab extends StatelessWidget {
  const ReceptionistBookingPreviewTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final bookings = state.scopedBookings;
    final bills = state.scopedBills;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.all(SpaSpacing.pagePadding),
        children: [
          const Text('Đặt lịch · Lễ tân', style: SpaTypography.screenTitle),
          const SizedBox(height: 2),
          Text(
            'CN Quận 3 · Dịch vụ · Lịch hẹn · Bill · Phiếu chốt ca',
            style: SpaTypography.caption,
          ),
          const SizedBox(height: 12),
          const SpaNoticeBanner(
            title: 'Đợt 1 đã sẵn sàng dữ liệu nền',
            message:
                'Sau khi bạn duyệt giao diện & UI Kit vàng–kem, mình sẽ dựng đầy đủ toàn bộ luồng LT01–LT08 (Đặt dịch vụ/Combo/Liệu trình, Check-in, Hoàn thành thay KTV, Bill & Xóa bill, Phiếu chốt ca).',
          ),
          const SizedBox(height: 12),
          Text('Lịch hẹn hôm nay (${bookings.length})',
              style: SpaTypography.sectionTitle),
          const SizedBox(height: 8),
          for (final b in bookings)
            SpaCard(
              margin: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${b.customerName} · ${b.code}',
                          style: SpaTypography.cardTitle,
                        ),
                      ),
                      SpaStatusBadge(
                        label: b.statusLabel,
                        tone: b.needsDispatch
                            ? SpaBadgeTone.error
                            : b.statusLabel == 'Đang phục vụ'
                                ? SpaBadgeTone.solidGold
                                : SpaBadgeTone.warning,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${b.serviceName} · ${SpaFormatters.time(b.startTime)} (${b.durationMinutes}p)',
                    style: SpaTypography.bodyMedium,
                  ),
                  Text(
                    '${b.roomBed} · KTV ${b.technicianName} · Cọc ${SpaFormatters.vnd(b.depositPaid)}',
                    style: SpaTypography.caption,
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text('Hóa đơn & Bill đã xóa (${bills.length})',
              style: SpaTypography.sectionTitle),
          const SizedBox(height: 8),
          for (final bill in bills)
            SpaCard(
              margin: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${bill.code} · ${bill.customerName}',
                            style: SpaTypography.cardTitle),
                        Text(bill.serviceSummary, style: SpaTypography.caption),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        SpaFormatters.vnd(bill.netTotal),
                        style: SpaTypography.cardTitle.copyWith(
                          color: bill.isDeleted
                              ? SpaColors.error
                              : SpaColors.goldDeep,
                        ),
                      ),
                      const SizedBox(height: 3),
                      SpaStatusBadge(
                        label: bill.isDeleted
                            ? 'Đã xóa (đối soát)'
                            : bill.isPaid
                                ? 'Đã thanh toán'
                                : 'Chờ thanh toán',
                        tone: bill.isDeleted
                            ? SpaBadgeTone.error
                            : bill.isPaid
                                ? SpaBadgeTone.solidGold
                                : SpaBadgeTone.warning,
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class TechnicianServicesPreviewTab extends StatelessWidget {
  const TechnicianServicesPreviewTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final turns = state.scopedBookings;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.all(SpaSpacing.pagePadding),
        children: [
          const Text('Lượt phục vụ · KTV', style: SpaTypography.screenTitle),
          const SizedBox(height: 2),
          const Text(
            'KTV xem lượt được phân công và báo Lễ tân ghi bắt đầu/hoàn thành (QD08)',
            style: SpaTypography.caption,
          ),
          const SizedBox(height: 12),
          const SpaNoticeBanner(
            message:
                'Theo QD08, KTV không tự bấm hoàn thành dịch vụ trên app — chỉ xem lượt được giao và liên hệ Lễ tân.',
          ),
          const SizedBox(height: 12),
          for (final t in turns)
            SpaCard(
              margin: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(t.serviceName, style: SpaTypography.cardTitle),
                      ),
                      SpaStatusBadge(
                        label: t.statusLabel,
                        tone: t.statusLabel == 'Đang phục vụ'
                            ? SpaBadgeTone.solidGold
                            : SpaBadgeTone.warning,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Khách: ${t.customerName} · ${SpaFormatters.time(t.startTime)} (${t.durationMinutes} phút)',
                    style: SpaTypography.bodyMedium,
                  ),
                  Text('Phòng/giường: ${t.roomBed}', style: SpaTypography.caption),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class ManagerOperationsPreviewTab extends StatelessWidget {
  const ManagerOperationsPreviewTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(state.currentUser!.branchId);
    final lowStock =
        state.scopedInventory.where((i) => i.isBelowThreshold).length;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.all(SpaSpacing.pagePadding),
        children: [
          Text('Điều hành · $branchName', style: SpaTypography.screenTitle),
          const SizedBox(height: 2),
          const Text(
            'Khóa chặt phạm vi 1 chi nhánh được phân quyền (QD19/QL01)',
            style: SpaTypography.caption,
          ),
          const SizedBox(height: 12),
          SpaCard(
            color: SpaColors.surfaceWarm,
            elevated: false,
            child: Row(
              children: [
                const Icon(Icons.notifications_active_outlined,
                    color: SpaColors.goldDeep, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Hôm nay · ${state.branchPendingRequests.length} yêu cầu NV · $lowStock mặt hàng dưới ngưỡng',
                    style: SpaTypography.cardTitle,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          for (final group in const [
            ('Nhân sự & ca làm', 'Danh sách NV · Xếp ca (Ca 1/Ca 2/Ca phát sinh) · Bảng công'),
            ('Công việc', 'Danh sách mẫu công việc · Giao việc tự động'),
            ('Cần xử lý', 'Duyệt yêu cầu NV · Ngoại lệ lịch Lễ tân chuyển'),
            ('Phục vụ', 'Lượt cần điều phối · Tình trạng phòng/giường · Lịch trong ngày'),
            ('Kho', 'Tồn kho · Đặt hàng · Lịch sử · Kiểm kê cuối ca (tách riêng)'),
            ('Lương & chính sách', '5 nhóm đề xuất gửi Chủ Spa duyệt (không lưu trực tiếp)'),
            ('Báo cáo vận hành', 'Hiệu suất · Nhân sự & công · Đối soát ca · Nhật ký CN'),
          ])
            SpaCard(
              margin: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const SpaLotusIcon(size: 18, filled: true),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(group.$1, style: SpaTypography.cardTitle),
                        Text(group.$2, style: SpaTypography.caption),
                      ],
                    ),
                  ),
                  const SpaStatusBadge(
                    label: 'Đợt 2',
                    tone: SpaBadgeTone.neutral,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class OwnerPreviewTab extends StatelessWidget {
  const OwnerPreviewTab({super.key, required this.tabIndex});
  final int tabIndex; // 0: Doanh thu, 1: Cần duyệt, 2: Quản lý

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final pendingProposals =
        state.proposals.where((p) => p.status == RequestStatus.pending).toList();
    final deletedBills = state.scopedBills.where((b) => b.isDeleted).toList();
    final netRevenue = state.scopedBills
        .where((b) => !b.isDeleted && b.isPaid)
        .fold<int>(0, (sum, b) => sum + b.netTotal);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.all(SpaSpacing.pagePadding),
        children: [
          Row(
            children: [
              const SpaBrandLogo(compact: true),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tabIndex == 0
                          ? 'Doanh thu · Chủ Spa'
                          : tabIndex == 1
                              ? 'Cần duyệt & Cần kiểm tra'
                              : 'Quản lý toàn hệ thống',
                      style: SpaTypography.screenTitle,
                    ),
                    const Text(
                      'OWNER · Phạm vi toàn bộ chi nhánh (CN Quận 3, CN Thủ Đức)',
                      style: SpaTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (tabIndex == 0) ...[
            SpaCard(
              color: SpaColors.surfaceWarm,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Doanh thu thuần hợp lệ (bill đã xóa = 0đ)',
                      style: SpaTypography.caption),
                  const SizedBox(height: 4),
                  Text(
                    SpaFormatters.vnd(netRevenue),
                    style: SpaTypography.kpiValue.copyWith(fontSize: 24),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                SpaKpiCard(
                  icon: Icons.storefront_outlined,
                  label: 'Chi nhánh',
                  value: '${state.branches.length}',
                ),
                const SizedBox(width: 8),
                SpaKpiCard(
                  icon: Icons.pending_actions_rounded,
                  label: 'Chờ duyệt',
                  value: '${pendingProposals.length}',
                ),
                const SizedBox(width: 8),
                SpaKpiCard(
                  icon: Icons.fact_check_outlined,
                  label: 'Cần kiểm tra',
                  value: '${deletedBills.length}',
                  valueColor: SpaColors.error,
                ),
              ],
            ),
          ] else if (tabIndex == 1) ...[
            Text('Chờ duyệt (${pendingProposals.length})',
                style: SpaTypography.sectionTitle),
            const SizedBox(height: 8),
            for (final p in pendingProposals)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SpaPolicyHistoryCard(
                  code: p.code,
                  title: p.title,
                  subtitle: '${p.category} · ${state.branchNameById(p.branchId)}',
                  beforeValue: p.beforeValue,
                  afterValue: p.afterValue,
                  effectiveDateLabel: p.effectiveDateLabel,
                  proposerLabel: p.proposerName,
                  statusLabel: p.status.label,
                  statusTone: SpaBadgeTone.warning,
                ),
              ),
            const SizedBox(height: 8),
            Text('Cần kiểm tra — Bill đã xóa (${deletedBills.length})',
                style: SpaTypography.sectionTitle),
            const SizedBox(height: 8),
            for (final b in deletedBills)
              SpaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${b.code} · ${SpaFormatters.vnd(b.netTotal)}',
                            style: SpaTypography.cardTitle,
                          ),
                        ),
                        const SpaStatusBadge(
                          label: 'Cần kiểm tra',
                          tone: SpaBadgeTone.error,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('Người xóa: ${b.deletedBy}', style: SpaTypography.caption),
                    Text('Lý do: ${b.deleteReason}',
                        style: SpaTypography.bodySecondary),
                  ],
                ),
              ),
          ] else ...[
            for (final hub in const [
              'Nhân sự toàn spa',
              'Khách hàng · VIP & Thành viên',
              'Danh mục dịch vụ & lịch sử',
              'Kho & Phiếu nhập thực tế',
              'Tài chính, đối soát & Thuế',
              'Chi nhánh & Phòng/giường',
              'Nhật ký quản lý đa chi nhánh',
            ])
              SpaCard(
                margin: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const SpaLotusIcon(size: 18, filled: true),
                    const SizedBox(width: 10),
                    Expanded(child: Text(hub, style: SpaTypography.cardTitle)),
                    const SpaStatusBadge(
                      label: 'Đợt 2',
                      tone: SpaBadgeTone.neutral,
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class CustomerPreviewTab extends StatelessWidget {
  const CustomerPreviewTab({super.key, required this.tabIndex});
  final int tabIndex; // 0: Khám phá, 1: Lịch của tôi

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final services = state.services;
    final bookings = state.scopedBookings;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.all(SpaSpacing.pagePadding),
        children: [
          Row(
            children: [
              const SpaBrandLogo(compact: true),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tabIndex == 0 ? 'Khám phá Spa Bảo Thy' : 'Lịch hẹn của tôi',
                      style: SpaTypography.screenTitle,
                    ),
                    Text(
                      'Xin chào, ${state.currentUser!.fullName} (KH01–KH04)',
                      style: SpaTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (tabIndex == 0) ...[
            const SpaNoticeBanner(
              message:
                  'Đặt online giữ chỗ 10 phút · Cọc 30% giá sau giảm · Hủy trước ≥ 2 giờ hoàn 80% cọc (QD07/QD09).',
            ),
            const SizedBox(height: 12),
            for (final s in services)
              SpaCard(
                margin: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: SpaColors.goldTint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: SpaLotusIcon(size: 22, filled: true),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.name, style: SpaTypography.cardTitle),
                          Text(
                            '${s.durationMinutes} phút (+${s.cleanupMinutes}p dọn) · ${s.category}',
                            style: SpaTypography.caption,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      SpaFormatters.vnd(s.price),
                      style: SpaTypography.cardTitle.copyWith(
                        color: SpaColors.goldDeep,
                      ),
                    ),
                  ],
                ),
              ),
          ] else ...[
            for (final b in bookings.take(2))
              SpaCard(
                margin: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(b.serviceName, style: SpaTypography.cardTitle),
                        ),
                        SpaStatusBadge(
                          label: b.statusLabel,
                          tone: SpaBadgeTone.active,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${SpaFormatters.dateTime(b.startTime)} · ${state.branchNameById(b.branchId)}',
                      style: SpaTypography.caption,
                    ),
                    Text(
                      'Giá chụp: ${SpaFormatters.vnd(b.priceSnapshot)} · Đã cọc: ${SpaFormatters.vnd(b.depositPaid)}',
                      style: SpaTypography.bodySecondary,
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
