import 'dart:convert';
import 'package:flutter/material.dart';
import '../../config/app_settings.dart';
import '../../models/event_item.dart';
import '../../theme/faculty_theme.dart';
import '../atoms/atoms.dart';
import '../molecules/molecules.dart';

class EventCard extends StatelessWidget {
  final EventItem event;
  final VoidCallback onToggleJoin;

  const EventCard({
    super.key,
    required this.event,
    required this.onToggleJoin,
  });

  @override
  Widget build(BuildContext context) {
    final s = AppSettings.instance;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isFull = event.currentParticipants >= event.maxParticipants && !event.isJoined;
    final hasPoster = event.posterBase64 != null && event.posterBase64!.isNotEmpty;

    final accent = isDark ? FacultyTheme.darkOrange : FacultyTheme.primaryNavy;
    final bannerBg = isDark
        ? FacultyTheme.darkSurface
        : FacultyTheme.primaryNavy.withValues(alpha: 0.08);
    final badgeBg = isDark ? FacultyTheme.darkCard : Colors.white;
    final badgeText = isDark ? FacultyTheme.darkOrange : FacultyTheme.primaryNavy;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark ? FacultyTheme.darkBorder : Colors.grey.shade300,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              if (hasPoster)
                Image.memory(
                  base64Decode(event.posterBase64!),
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _defaultIconBanner(bannerBg, accent),
                )
              else
                _defaultIconBanner(bannerBg, accent),
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(20),
                    border: isDark ? Border.all(color: FacultyTheme.darkBorder) : null,
                  ),
                  child: Text(
                    s.translateCategory(event.category),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: badgeText,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                EventMetaRow(icon: Icons.calendar_today_outlined, text: event.date),
                const SizedBox(height: 4),
                EventMetaRow(icon: Icons.location_on_outlined, text: event.location),
                const SizedBox(height: 4),
                EventMetaRow(
                  icon: Icons.people_outline,
                  text: s.tr(
                    '${event.currentParticipants} / ${event.maxParticipants} locuri ocupate',
                    '${event.currentParticipants} / ${event.maxParticipants} spots taken',
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FacultyButton(
                    label: event.isJoined
                        ? s.tr('Înscris (Anulează)', 'Joined (Cancel)')
                        : (isFull
                            ? s.tr('Locuri epuizate', 'Event full')
                            : s.tr('Înscrie-te la eveniment', 'Join event')),
                    icon: event.isJoined ? Icons.check_circle : Icons.how_to_reg,
                    isOutlined: event.isJoined,
                    onPressed: isFull ? null : onToggleJoin,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _defaultIconBanner(Color bg, Color iconColor) {
    return Container(
      height: 110,
      width: double.infinity,
      color: bg,
      child: Center(
        child: Icon(event.coverIcon, size: 48, color: iconColor),
      ),
    );
  }
}