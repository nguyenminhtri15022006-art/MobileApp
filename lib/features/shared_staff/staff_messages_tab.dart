import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_spacing.dart';
import '../../core/theme/spa_typography.dart';
import '../../core/utils/spa_formatters.dart';
import '../../core/widgets/spa_card.dart';
import '../../core/widgets/spa_confirm_sheet.dart';
import '../../core/widgets/spa_empty_state.dart';
import '../../core/widgets/spa_filter_chips.dart';
import '../../core/widgets/spa_mobile_shell.dart';
import '../../core/widgets/spa_status_badge.dart';
import '../../state/spa_app_state.dart';

/// B07 – Tin nhắn nội bộ (theo TinNhan.png, chuyển sang hệ vàng–kem)
class StaffMessagesTab extends StatefulWidget {
  const StaffMessagesTab({super.key});

  @override
  State<StaffMessagesTab> createState() => _StaffMessagesTabState();
}

class _StaffMessagesTabState extends State<StaffMessagesTab> {
  String _filter = 'all';
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final user = state.currentUser!;
    final convs = state.myConversations;

    final filtered = convs.where((c) {
      if (_filter == 'unread' && c.unreadCount == 0) return false;
      if (_filter == 'group' && !c.isGroup) return false;
      if (_search.trim().isNotEmpty) {
        final q = SpaFormatters.normalizeSearch(_search);
        return SpaFormatters.normalizeSearch(c.title).contains(q);
      }
      return true;
    }).toList();

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SpaSpacing.pagePadding,
              12,
              SpaSpacing.pagePadding,
              8,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tin nhắn nội bộ',
                        style: SpaTypography.screenTitle,
                      ),
                      Text(
                        '${user.fullName} · ${state.branchNameById(user.branchId)}',
                        style: SpaTypography.caption,
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () => _openNewChatPicker(context),
                  style: IconButton.styleFrom(
                    backgroundColor: SpaColors.goldTint,
                    foregroundColor: SpaColors.goldDeep,
                  ),
                  icon: const Icon(Icons.edit_square, size: 20),
                  tooltip: 'Tin nhắn mới',
                ),
              ],
            ),
          ),
          Padding(
            padding: SpaSpacing.pageHorizontal,
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              style: SpaTypography.body,
              decoration: const InputDecoration(
                hintText: 'Tìm cuộc trò chuyện...',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 19,
                  color: SpaColors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SpaFilterChips<String>(
            items: [
              SpaFilterChipItem(
                  value: 'all', label: 'Tất cả', count: convs.length),
              SpaFilterChipItem(
                value: 'unread',
                label: 'Chưa đọc',
                count: convs.where((c) => c.unreadCount > 0).length,
              ),
              SpaFilterChipItem(
                value: 'group',
                label: 'Nhóm',
                count: convs.where((c) => c.isGroup).length,
              ),
            ],
            selected: _filter,
            onSelected: (v) => setState(() => _filter = v),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: filtered.isEmpty
                ? const SpaEmptyState(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: 'Không có cuộc trò chuyện',
                    description: 'Chọn biểu tượng góc trên để bắt đầu trao đổi.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      SpaSpacing.pagePadding,
                      2,
                      SpaSpacing.pagePadding,
                      20,
                    ),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, idx) {
                      final conv = filtered[idx];
                      final last = conv.lastMessage;
                      return SpaCard(
                        padding: const EdgeInsets.all(12),
                        onTap: () {
                          state.markConversationRead(conv.id);
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  _ChatDetailScreen(conversationId: conv.id),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: conv.isGroup
                                  ? SpaColors.goldSoft
                                  : SpaColors.goldTint,
                              child: Text(
                                conv.initials,
                                style: SpaTypography.cardTitle.copyWith(
                                  color: SpaColors.goldDeep,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          conv.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: SpaTypography.cardTitle,
                                        ),
                                      ),
                                      if (last != null)
                                        Text(
                                          SpaFormatters.time(last.sentAt),
                                          style: SpaTypography.micro,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          last != null
                                              ? (conv.isGroup
                                                  ? '${last.senderName}: ${last.text}'
                                                  : last.text)
                                              : conv.subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: SpaTypography.bodySecondary,
                                        ),
                                      ),
                                      if (conv.unreadCount > 0) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6.5,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: SpaColors.error,
                                            borderRadius:
                                                BorderRadius.circular(99),
                                          ),
                                          child: Text(
                                            '${conv.unreadCount}',
                                            style: const TextStyle(
                                              fontFamily:
                                                  SpaTypography.fontFamily,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _openNewChatPicker(BuildContext context) {
    final state = SpaAppScope.of(context);
    final current = state.currentUser!;
    final peers = state.staffInCurrentScope
        .where((s) => s.id != current.id)
        .toList();

    showSpaBottomSheet<void>(
      context: context,
      title: 'Tin nhắn mới',
      subtitle: 'Nhân sự thuộc phạm vi ${state.branchNameById(current.branchId)}',
      child: Column(
        children: peers.map((peer) {
          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: SpaColors.goldTint,
              child: Text(
                peer.initials,
                style: SpaTypography.label.copyWith(color: SpaColors.goldDeep),
              ),
            ),
            title: Text(peer.fullName, style: SpaTypography.cardTitle),
            subtitle: Text(
              '${peer.position} · ${state.branchNameById(peer.branchId)}',
              style: SpaTypography.caption,
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              final conv = state.openDirectChat(peer);
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => _ChatDetailScreen(conversationId: conv.id),
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }
}

class _ChatDetailScreen extends StatefulWidget {
  const _ChatDetailScreen({required this.conversationId});

  final String conversationId;

  @override
  State<_ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<_ChatDetailScreen> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _send() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    SpaAppScope.of(context).sendMessage(widget.conversationId, text);
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final user = state.currentUser!;
    final conv = state.myConversations
        .firstWhere((c) => c.id == widget.conversationId);

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(title: conv.title, subtitle: conv.subtitle),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: SpaNoticeBanner(
                message:
                    'Tin nhắn chỉ hỗ trợ trao đổi nội bộ, không thay thế quyết định duyệt hay xác nhận hoàn thành (CH02 / NT51).',
              ),
            ),
            Expanded(
              child: conv.messages.isEmpty
                  ? const SpaEmptyState(
                      icon: Icons.forum_outlined,
                      title: 'Bắt đầu cuộc trò chuyện',
                      description: 'Gửi tin nhắn đầu tiên để trao đổi công việc.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                      itemCount: conv.messages.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, idx) {
                        final m = conv.messages[idx];
                        final isMine = m.senderId == user.id;
                        return Align(
                          alignment: isMine
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 280),
                            child: Column(
                              crossAxisAlignment: isMine
                                  ? CrossAxisAlignment.end
                                  : CrossAxisAlignment.start,
                              children: [
                                if (!isMine && conv.isGroup)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 3),
                                    child: Text(
                                      m.senderName,
                                      style: SpaTypography.micro.copyWith(
                                        color: SpaColors.goldDeep,
                                      ),
                                    ),
                                  ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 9,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: isMine
                                        ? SpaColors.goldButtonGradient
                                        : null,
                                    color: isMine ? null : SpaColors.cardSurface,
                                    borderRadius: BorderRadius.circular(14),
                                    border: isMine
                                        ? null
                                        : Border.all(
                                            color: SpaColors.goldBorder,
                                          ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        m.text,
                                        style: SpaTypography.body.copyWith(
                                          color: isMine
                                              ? SpaColors.textOnGold
                                              : SpaColors.textPrimary,
                                        ),
                                      ),
                                      if (m.sourceCardTitle != null) ...[
                                        const SizedBox(height: 8),
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: SpaColors.backgroundCream,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: Border.all(
                                              color: SpaColors.goldBorder,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.receipt_long_rounded,
                                                size: 16,
                                                color: SpaColors.goldDeep,
                                              ),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      m.sourceCardTitle!,
                                                      style: SpaTypography.label,
                                                    ),
                                                    Text(
                                                      m.sourceCardSubtitle ?? '',
                                                      style:
                                                          SpaTypography.micro,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SpaStatusBadge(
                                                label: 'Nguồn',
                                                tone: SpaBadgeTone.neutral,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  SpaFormatters.time(m.sentAt),
                                  style: SpaTypography.micro,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              decoration: const BoxDecoration(
                color: SpaColors.cardSurface,
                border: Border(top: BorderSide(color: SpaColors.divider)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      style: SpaTypography.body,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Nhập tin nhắn...',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _send,
                    style: IconButton.styleFrom(
                      backgroundColor: SpaColors.goldDeep,
                      foregroundColor: SpaColors.textOnGold,
                    ),
                    icon: const Icon(Icons.send_rounded, size: 19),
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
