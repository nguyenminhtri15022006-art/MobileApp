import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_typography.dart';
import '../../core/widgets/spa_card.dart';
import '../../core/widgets/spa_lotus_motif.dart';
import '../../core/widgets/spa_status_badge.dart';
import '../../models/spa_models.dart';
import '../../state/spa_app_state.dart';
import 'owner_catalog_branch_inventory_screens.dart';
import 'owner_finance_audit_screens.dart';
import 'owner_people_screens.dart';

/// CS05 – Tab Quản lý toàn hệ thống của Chủ Spa (quanly.png — 7 nhóm chức năng đa chi nhánh)
class OwnerManagementTab extends StatelessWidget {
  const OwnerManagementTab({super.key, this.onJumpToApprovals});

  final VoidCallback? onJumpToApprovals;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final pendingTotal = state.proposals
            .where((p) => p.status == RequestStatus.pending)
            .length +
        state.scopedBills.where((b) => b.isDeleted && !b.ownerVerified).length;

    return SpaWarmWaveBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          children: [
            // Header thương hiệu OWNER
            Row(
              children: [
                const SpaBrandLogo(compact: true),
                Container(
                  height: 24,
                  width: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  color: SpaColors.goldPrimary.withValues(alpha: 0.45),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quản lý',
                        style: SpaTypography.screenTitle.copyWith(fontSize: 19),
                      ),
                      Text(
                        'OWNER · Toàn bộ chi nhánh (${state.branches.length})',
                        style: SpaTypography.caption.copyWith(
                          color: SpaColors.goldDeep,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Banner Hôm nay • X việc cần xem (quanly.png)
            SpaCard(
              onTap: onJumpToApprovals,
              color: SpaColors.surfaceWarm,
              borderColor: SpaColors.goldPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      gradient: SpaColors.goldButtonGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.notifications_active_outlined,
                      color: SpaColors.textOnGold,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Hôm nay · $pendingTotal việc cần duyệt / kiểm tra',
                      style: SpaTypography.cardTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: SpaColors.goldDeep,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            _OwnerHubTile(
              icon: Icons.people_outline_rounded,
              title: 'Nhân sự',
              subtitle:
                  '${state.staffInCurrentScope.length} nhân viên toàn spa · hồ sơ & lịch sử thay đổi',
              onTap: () => _push(context, const OwnerStaffManagementScreen()),
            ),
            const SizedBox(height: 8),
            _OwnerHubTile(
              icon: Icons.groups_outlined,
              title: 'Khách hàng',
              subtitle:
                  '${state.customers.length} khách hàng · VIP, thành viên & lịch sử',
              onTap: () => _push(context, const OwnerCustomersScreen()),
            ),
            const SizedBox(height: 8),
            _OwnerHubTile(
              icon: Icons.spa_outlined,
              title: 'Dịch vụ',
              subtitle:
                  '${state.ownerServiceMetas.length} dịch vụ · thêm mới, +15p dọn & lịch sử giá',
              onTap: () => _push(context, const OwnerServicesScreen()),
            ),
            const SizedBox(height: 8),
            _OwnerHubTile(
              icon: Icons.inventory_2_outlined,
              title: 'Kho & cung ứng',
              subtitle: 'Tồn kho đa chi nhánh, nhập kho trực tiếp & lịch sử',
              onTap: () => _push(context, const OwnerInventoryScreen()),
            ),
            const SizedBox(height: 8),
            _OwnerHubTile(
              icon: Icons.account_balance_outlined,
              title: 'Tài chính & thuế',
              subtitle: 'Đối soát ca đa chi nhánh, chứng từ & thông tin thuế',
              onTap: () => _push(context, const OwnerFinanceTaxScreen()),
            ),
            const SizedBox(height: 8),
            _OwnerHubTile(
              icon: Icons.storefront_outlined,
              title: 'Chi nhánh',
              subtitle:
                  '${state.branches.length} chi nhánh · mở bán & thiết lập phòng/giường',
              onTap: () => _push(context, const OwnerBranchesScreen()),
            ),
            const SizedBox(height: 8),
            _OwnerHubTile(
              icon: Icons.fact_check_outlined,
              title: 'Nhật ký quản lý',
              subtitle: 'Lịch sử thao tác toàn spa (lọc chi nhánh & ngày)',
              badgeCount: state.unreadAuditLogCount,
              onTap: () => _push(context, const OwnerAuditLogScreen()),
            ),
          ],
        ),
      ),
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }
}

class _OwnerHubTile extends StatelessWidget {
  const _OwnerHubTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SpaCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: SpaColors.goldTint,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: SpaColors.goldDeep, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: SpaTypography.cardTitle),
                Text(
                  subtitle,
                  style: SpaTypography.caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (badgeCount > 0) ...[
            SpaStatusBadge(label: '$badgeCount', tone: SpaBadgeTone.error),
            const SizedBox(width: 4),
          ],
          const Icon(
            Icons.chevron_right_rounded,
            color: SpaColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
