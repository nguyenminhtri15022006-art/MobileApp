import 'package:material_ui/material_ui.dart';
import '../../../core/theme/spa_colors.dart';
import '../../../core/theme/spa_spacing.dart';
import '../../../core/theme/spa_typography.dart';
import '../../../core/widgets/spa_card.dart';
import '../../../core/widgets/spa_empty_state.dart';
import '../../../core/widgets/spa_mobile_shell.dart';
import '../../../core/widgets/spa_status_badge.dart';
import '../../../models/spa_models.dart';
import '../../../state/spa_app_state.dart';

/// QL13 – Chi nhánh được phân công (chinhanh.png — chế độ Chỉ xem thông tin, khóa 1 chi nhánh)
class ManagerBranchInfoScreen extends StatelessWidget {
  const ManagerBranchInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branch = state.currentBranch ?? state.branches.first;

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Chi nhánh được phân công',
              subtitle: 'Điều hành > Chi nhánh',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  SpaCard(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            _ManagerBranchDetailScreen(branch: branch),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                branch.name,
                                style: SpaTypography.sectionTitle,
                              ),
                            ),
                            SpaStatusBadge(
                              label: branch.isActive
                                  ? 'Đang hoạt động'
                                  : 'Tạm dừng',
                              tone: branch.isActive
                                  ? SpaBadgeTone.active
                                  : SpaBadgeTone.neutral,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(branch.address, style: SpaTypography.bodySecondary),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const SpaStatusBadge(
                              label: 'Chi nhánh tôi quản lý',
                              tone: SpaBadgeTone.solidGold,
                            ),
                            const Spacer(),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 19,
                              color: SpaColors.textSecondary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SpaNoticeBanner(
                    message:
                        'Dữ liệu điều hành, nhân sự, kho, báo cáo và công việc chỉ thuộc ${branch.name}. Quản lý không có quyền chuyển sang chi nhánh khác (QD19/QL13).',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManagerBranchDetailScreen extends StatelessWidget {
  const _ManagerBranchDetailScreen({required this.branch});
  final BranchModel branch;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Thông tin chi nhánh',
              trailing: SpaStatusBadge(
                label: 'Chỉ xem thông tin',
                tone: SpaBadgeTone.neutral,
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Row('Mã chi nhánh', branch.code),
                        _Row('Tên chi nhánh', branch.name),
                        _Row(
                          'Trạng thái',
                          branch.isActive ? 'Đang hoạt động' : 'Tạm dừng',
                        ),
                        _Row('Địa chỉ', branch.address),
                        _Row('Số điện thoại', branch.phone),
                        _Row('Thời gian hoạt động', branch.openHours),
                        _Row(
                          'Phòng & giường',
                          '${branch.washBeds} giường gội · ${branch.massageBeds} giường massage',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const SpaNoticeBanner(
                    message:
                        'Quyền điều hành gắn cố định với chi nhánh được phân công. Chỉnh sửa cấu hình chi nhánh thuộc quyền Chủ Spa.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.k, this.v);
  final String k;
  final String v;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 128,
            child: Text(k, style: SpaTypography.bodySecondary),
          ),
          Expanded(
            child: Text(
              v,
              textAlign: TextAlign.right,
              style: SpaTypography.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
