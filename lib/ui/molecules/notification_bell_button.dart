import 'package:flutter/material.dart';
import '../../config/app_settings.dart';
import '../../models/app_notification.dart';
import '../../theme/faculty_theme.dart';

class NotificationBellButton extends StatelessWidget {
  final List<AppNotification> notifications;
  final int pendingReportsCount;
  final bool isAdmin;
  final void Function(AppNotification notif) onMarkRead;
  final VoidCallback? onNavigateToAdminEvents;
  final VoidCallback? onOpenReportsPage;

  const NotificationBellButton({
    super.key,
    required this.notifications,
    this.pendingReportsCount = 0,
    required this.isAdmin,
    required this.onMarkRead,
    this.onNavigateToAdminEvents,
    this.onOpenReportsPage,
  });

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'event_pending':
        return Icons.pending_actions;
      case 'event_status':
        return Icons.event_available;
      case 'event_new':
        return Icons.celebration;
      case 'report':
      case 'tech_report':
        return Icons.report_problem;
      case 'strike_decision':
        return Icons.gavel;
      default:
        return Icons.notifications;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'event_pending':
        return FacultyTheme.accentGold;
      case 'event_status':
      case 'event_new':
        return Colors.green.shade600;
      case 'report':
      case 'tech_report':
      case 'strike_decision':
        return Colors.red.shade600;
      default:
        return FacultyTheme.primaryNavy;
    }
  }

  void _openNotificationsDialog(BuildContext context) {
    final s = AppSettings.instance;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? FacultyTheme.darkOrange : FacultyTheme.primaryNavy;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Row(
            children: [
              Icon(Icons.notifications_active_outlined, color: accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s.tr('Notificări', 'Notifications'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
              if (isAdmin && onOpenReportsPage != null)
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    onOpenReportsPage!();
                  },
                  icon: Icon(Icons.gavel, size: 16, color: Colors.red.shade400),
                  label: Text(
                    s.tr('Rapoarte ($pendingReportsCount)', 'Reports ($pendingReportsCount)'),
                    style: TextStyle(color: Colors.red.shade400, fontSize: 12),
                  ),
                ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: notifications.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      s.tr('Nu ai notificări noi.', 'No new notifications.'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: notifications.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final n = notifications[index];
                      final color = _colorForType(n.type);
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                        tileColor: n.isRead
                            ? null
                            : accent.withValues(alpha: 0.08),
                        leading: CircleAvatar(
                          backgroundColor: color.withValues(alpha: 0.14),
                          child: Icon(_iconForType(n.type), color: color, size: 20),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                n.title,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: n.isRead ? FontWeight.w500 : FontWeight.bold,
                                ),
                              ),
                            ),
                            Text(
                              _formatTime(n.createdAt),
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                          ],
                        ),
                        subtitle: Text(n.message, style: const TextStyle(fontSize: 12)),
                        onTap: () {
                          onMarkRead(n);
                          setDialogState(() => n.isRead = true);
                          if ((n.type == 'report' || n.type == 'tech_report') &&
                              isAdmin &&
                              onOpenReportsPage != null) {
                            Navigator.pop(ctx);
                            onOpenReportsPage!();
                          } else if (n.type == 'event_pending' &&
                              isAdmin &&
                              onNavigateToAdminEvents != null) {
                            Navigator.pop(ctx);
                            onNavigateToAdminEvents!();
                          }
                        },
                      );
                    },
                  ),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: isDark ? const Color(0xFF141414) : Colors.white,
              ),
              onPressed: () => Navigator.pop(ctx),
              child: Text(s.tr('Închide', 'Close')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppSettings.instance;
    final unreadCount = notifications.where((n) => !n.isRead).length;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isAdmin && onOpenReportsPage != null)
          Stack(
            children: [
              IconButton(
                tooltip: s.tr('Rapoarte și abateri', 'Reports & strikes'),
                icon: const Icon(Icons.report_problem_outlined, color: Colors.white),
                onPressed: onOpenReportsPage,
              ),
              if (pendingReportsCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$pendingReportsCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        Stack(
          children: [
            IconButton(
              tooltip: s.tr('Notificări', 'Notifications'),
              icon: const Icon(Icons.notifications_outlined, color: Colors.white),
              onPressed: () => _openNotificationsDialog(context),
            ),
            if (unreadCount > 0)
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: FacultyTheme.darkOrange,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$unreadCount',
                    style: const TextStyle(
                      color: Color(0xFF141414),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}