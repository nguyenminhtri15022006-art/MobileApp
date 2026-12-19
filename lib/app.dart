import 'package:material_ui/material_ui.dart';
import 'core/theme/spa_colors.dart';
import 'core/theme/spa_theme.dart';
import 'core/theme/spa_typography.dart';
import 'core/widgets/spa_bottom_nav.dart';
import 'core/widgets/spa_mobile_shell.dart';
import 'features/auth/auth_sub_screens.dart';
import 'features/auth/login_screen.dart';
import 'features/customer/customer_bookings_tab.dart';
import 'features/customer/customer_explore_tab.dart';
import 'features/manager/manager_operations_tab.dart';
import 'features/owner/owner_approvals_tab.dart';
import 'features/owner/owner_management_tab.dart';
import 'features/owner/owner_revenue_tab.dart';
import 'features/receptionist/receptionist_booking_tab.dart';
import 'features/shared_staff/staff_home_tab.dart';
import 'features/shared_staff/staff_messages_tab.dart';
import 'features/shared_staff/staff_profile_tab.dart';
import 'features/shared_staff/staff_tasks_tab.dart';
import 'features/technician/technician_services_tab.dart';
import 'features/ui_kit_showcase/ui_kit_showcase_screen.dart';
import 'models/spa_models.dart';
import 'state/spa_app_state.dart';

class SpaBaoThyApp extends StatefulWidget {
  const SpaBaoThyApp({super.key});

  @override
  State<SpaBaoThyApp> createState() => _SpaBaoThyAppState();
}

class _SpaBaoThyAppState extends State<SpaBaoThyApp> {
  final SpaAppState _appState = SpaAppState();
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SpaAppScope(
      state: _appState,
      child: MaterialApp(
        title: 'Spa Bảo Thy',
        debugShowCheckedModeBanner: false,
        theme: SpaTheme.lightTheme,
        navigatorKey: _navKey,
        builder: (context, child) {
          return AnimatedBuilder(
            animation: _appState,
            builder: (context, _) {
              return Material(
                color: SpaColors.backgroundCream,
                child: SpaResponsiveFrame(
                  demoToolbar: _DemoRoleToolbar(
                    state: _appState,
                    onOpenUiKit: () {
                      _navKey.currentState?.push(
                        MaterialPageRoute<void>(
                          builder: (_) => const UiKitShowcaseScreen(),
                        ),
                      );
                    },
                  ),
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
          );
        },
        home: const _RootGate(),
      ),
    );
  }
}

class _RootGate extends StatelessWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final user = state.currentUser;

    if (user == null) {
      return const LoginScreen();
    }

    // Nhân viên dùng mật khẩu tạm lần đầu bắt buộc đổi mật khẩu (TC01/TC05)
    if (user.requiresPasswordChange) {
      return ChangePasswordScreen(
        key: ValueKey('force_pw_${user.id}_${state.sessionVersion}'),
        isForcedFirstLogin: true,
      );
    }

    return _RoleMainShell(
      key: ValueKey('shell_${user.id}_${state.sessionVersion}'),
      role: user.role,
    );
  }
}

class _RoleMainShell extends StatefulWidget {
  const _RoleMainShell({super.key, required this.role});

  final UserRole role;

  @override
  State<_RoleMainShell> createState() => _RoleMainShellState();
}

class _RoleMainShellState extends State<_RoleMainShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final unreadMsg = state.unreadMessageCount;

    if (widget.role.isStaffWithSharedHome) {
      final middleNav = switch (widget.role) {
        UserRole.receptionist => const SpaNavItem(
            label: 'Đặt lịch',
            icon: Icons.event_note_outlined,
            activeIcon: Icons.event_note_rounded,
          ),
        UserRole.technician => const SpaNavItem(
            label: 'Lượt phục vụ',
            icon: Icons.spa_outlined,
            activeIcon: Icons.spa_rounded,
          ),
        _ => const SpaNavItem(
            label: 'Điều hành',
            icon: Icons.admin_panel_settings_outlined,
            activeIcon: Icons.admin_panel_settings_rounded,
          ),
      };

      final middleScreen = switch (widget.role) {
        UserRole.receptionist => const ReceptionistBookingTab(),
        UserRole.technician => const TechnicianServicesTab(),
        _ => const ManagerOperationsTab(),
      };

      final pages = [
        StaffHomeTab(
          onOpenMiddleTab: () => setState(() => _tabIndex = 2),
          onOpenTasksTab: () => setState(() => _tabIndex = 1),
        ),
        const StaffTasksTab(),
        middleScreen,
        const StaffMessagesTab(),
        const StaffProfileTab(),
      ];

      return Scaffold(
        backgroundColor: SpaColors.backgroundCream,
        body: IndexedStack(index: _tabIndex, children: pages),
        bottomNavigationBar: SpaBottomNavBar(
          currentIndex: _tabIndex,
          onTap: (i) => setState(() => _tabIndex = i),
          items: [
            const SpaNavItem(
              label: 'Trang chủ',
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
            ),
            const SpaNavItem(
              label: 'Tác vụ',
              icon: Icons.grid_view_outlined,
              activeIcon: Icons.grid_view_rounded,
            ),
            middleNav,
            SpaNavItem(
              label: 'Tin nhắn',
              icon: Icons.chat_bubble_outline_rounded,
              activeIcon: Icons.chat_bubble_rounded,
              badgeCount: unreadMsg,
            ),
            const SpaNavItem(
              label: 'Cá nhân',
              icon: Icons.person_outline_rounded,
              activeIcon: Icons.person_rounded,
            ),
          ],
        ),
      );
    }

    if (widget.role == UserRole.owner) {
      final pendingCount = state.proposals
              .where((p) => p.status == RequestStatus.pending)
              .length +
          state.scopedBills.where((b) => b.isDeleted && !b.ownerVerified).length;

      final pages = [
        const OwnerRevenueTab(),
        const OwnerApprovalsTab(),
        OwnerManagementTab(
          onJumpToApprovals: () => setState(() => _tabIndex = 1),
        ),
        const StaffMessagesTab(),
        const StaffProfileTab(),
      ];

      return Scaffold(
        backgroundColor: SpaColors.backgroundCream,
        body: IndexedStack(index: _tabIndex, children: pages),
        bottomNavigationBar: SpaBottomNavBar(
          currentIndex: _tabIndex,
          onTap: (i) => setState(() => _tabIndex = i),
          items: [
            const SpaNavItem(
              label: 'Doanh thu',
              icon: Icons.bar_chart_outlined,
              activeIcon: Icons.bar_chart_rounded,
            ),
            SpaNavItem(
              label: 'Cần duyệt',
              icon: Icons.fact_check_outlined,
              activeIcon: Icons.fact_check_rounded,
              badgeCount: pendingCount,
            ),
            const SpaNavItem(
              label: 'Quản lý',
              icon: Icons.dashboard_customize_outlined,
              activeIcon: Icons.dashboard_customize_rounded,
            ),
            SpaNavItem(
              label: 'Tin nhắn',
              icon: Icons.chat_bubble_outline_rounded,
              activeIcon: Icons.chat_bubble_rounded,
              badgeCount: unreadMsg,
            ),
            const SpaNavItem(
              label: 'Cá nhân',
              icon: Icons.person_outline_rounded,
              activeIcon: Icons.person_rounded,
            ),
          ],
        ),
      );
    }

    // Khách hàng (3 tab hoàn chỉnh: Khám phá · Lịch hẹn · Cá nhân — KH01–KH04)
    final pages = [
      CustomerExploreTab(
        onBookedSuccess: () => setState(() => _tabIndex = 1),
      ),
      const CustomerBookingsTab(),
      const StaffProfileTab(),
    ];

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: IndexedStack(
        index: _tabIndex.clamp(0, pages.length - 1),
        children: pages,
      ),
      bottomNavigationBar: SpaBottomNavBar(
        currentIndex: _tabIndex.clamp(0, pages.length - 1),
        onTap: (i) => setState(() => _tabIndex = i),
        items: const [
          SpaNavItem(
            label: 'Khám phá',
            icon: Icons.spa_outlined,
            activeIcon: Icons.spa_rounded,
          ),
          SpaNavItem(
            label: 'Lịch hẹn',
            icon: Icons.calendar_month_outlined,
            activeIcon: Icons.calendar_month_rounded,
          ),
          SpaNavItem(
            label: 'Cá nhân',
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
          ),
        ],
      ),
    );
  }
}

/// Thanh Demo Role Switcher gọn ở trên cùng (B.7: chuyển nhanh 5 vai trò + Reset dữ liệu mẫu)
class _DemoRoleToolbar extends StatelessWidget {
  const _DemoRoleToolbar({
    required this.state,
    required this.onOpenUiKit,
  });

  final SpaAppState state;
  final VoidCallback onOpenUiKit;

  @override
  Widget build(BuildContext context) {
    final currentRole = state.currentUser?.role;
    return SafeArea(
      bottom: false,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: const BoxDecoration(
          color: SpaColors.textPrimary,
          border: Border(
            bottom: BorderSide(color: SpaColors.goldDeep, width: 1),
          ),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Text(
                'DEMO FE:',
                style: SpaTypography.micro.copyWith(
                  color: SpaColors.goldSoft,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              for (final role in UserRole.values) ...[
                _RolePill(
                  label: role.shortLabel,
                  active: currentRole == role,
                  onTap: () => state.switchDemoRole(role),
                ),
                const SizedBox(width: 6),
              ],
              _RolePill(
                label: 'UI Kit',
                active: false,
                onTap: onOpenUiKit,
              ),
              const SizedBox(width: 6),
              _RolePill(
                label: 'Reset',
                active: false,
                onTap: state.resetDemoData,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RolePill extends StatelessWidget {
  const _RolePill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: active ? SpaColors.goldPrimary : const Color(0xFF47362D),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          style: SpaTypography.micro.copyWith(
            color: SpaColors.textOnGold,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
