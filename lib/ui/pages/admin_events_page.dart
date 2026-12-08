import 'dart:convert';
import 'package:flutter/material.dart';
import '../../config/app_settings.dart';
import '../../models/event_item.dart';
import '../../theme/faculty_theme.dart';
import '../atoms/atoms.dart';
import '../organisms/organisms.dart';
import 'attendance_page.dart';

class AdminEventsPage extends StatelessWidget {
  final List<EventItem> events;
  final void Function(EventItem event) onApproveEvent;
  final void Function(EventItem event) onRejectEvent;
  final void Function(EventItem event) onCompleteEvent;

  const AdminEventsPage({
    super.key,
    required this.events,
    required this.onApproveEvent,
    required this.onRejectEvent,
    required this.onCompleteEvent,
  });

  void _openAttendance(BuildContext context, EventItem event) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AttendancePage(
          event: event,
          isAdmin: true,
          onCompleteEvent: () => onCompleteEvent(event),
        ),
      ),
    );
  }

  void _showFullPoster(BuildContext context, String base64Image, String title) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            InteractiveViewer(
              child: Center(
                child: Image.memory(
                  base64Decode(base64Image),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
            ),
            Positioned(
              bottom: 12,
              left: 12,
              right: 12,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  shadows: [Shadow(blurRadius: 4, color: Colors.black)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statBox(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 13)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppSettings.instance;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pendingEvents = events.where((e) => e.isPending).toList();
    final activeApprovedEvents =
        events.where((e) => e.isApproved && !e.isCompleted).toList();
    final completedEvents =
        events.where((e) => e.isApproved && e.isCompleted).toList();
    final rejectedEvents = events.where((e) => e.isRejected).toList();

    return Scaffold(
      appBar: FacultyAppBar(title: s.tr('Panou Administrare', 'Admin Panel')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? FacultyTheme.darkCard : FacultyTheme.primaryNavy,
              borderRadius: BorderRadius.circular(12),
              border: isDark ? Border.all(color: FacultyTheme.darkBorder) : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _statBox(
                  s.tr('În așteptare', 'Pending'),
                  '${pendingEvents.length}',
                  isDark ? FacultyTheme.darkOrange : FacultyTheme.accentGold,
                ),
                _statBox(
                  s.tr('Active', 'Active'),
                  '${activeApprovedEvents.length}',
                  Colors.greenAccent,
                ),
                _statBox(
                  s.tr('Încheiate', 'Ended'),
                  '${completedEvents.length}',
                  Colors.white70,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SectionTitle(
            title: s.tr(
              'Cereri în așteptare (${pendingEvents.length})',
              'Pending requests (${pendingEvents.length})',
            ),
          ),
          if (pendingEvents.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                s.tr('Nu există cereri noi de aprobat.', 'No new requests to approve.'),
              ),
            )
          else
            ...pendingEvents.map((event) {
              final hasPoster =
                  event.posterBase64 != null && event.posterBase64!.isNotEmpty;

              return Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 12),
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isDark ? FacultyTheme.darkBorder : Colors.grey.shade300,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hasPoster)
                      GestureDetector(
                        onTap: () => _showFullPoster(
                            context, event.posterBase64!, event.title),
                        child: Stack(
                          children: [
                            Image.memory(
                              base64Decode(event.posterBase64!),
                              height: 160,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                            ),
                            Positioned(
                              bottom: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.zoom_in,
                                        color: Colors.white, size: 15),
                                    const SizedBox(width: 4),
                                    Text(
                                      s.tr('Vezi afișul', 'View poster'),
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.title,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          Text(
                              '${s.translateCategory(event.category)} • ${event.date} • ${event.location}'),
                          if (event.description.trim().isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              event.description,
                              style: TextStyle(
                                fontSize: 13,
                                color: isDark ? Colors.grey.shade300 : Colors.black87,
                              ),
                            ),
                          ],
                          if (event.creatorEmail.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              s.tr(
                                'Propus de: ${event.creatorEmail}',
                                'Proposed by: ${event.creatorEmail}',
                              ),
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade500),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green.shade700,
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: () => onApproveEvent(event),
                                  icon: const Icon(Icons.check, size: 18),
                                  label: Text(s.tr('Aprobă', 'Approve')),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.red.shade400,
                                  ),
                                  onPressed: () => onRejectEvent(event),
                                  icon: const Icon(Icons.close, size: 18),
                                  label: Text(s.tr('Respinge', 'Reject')),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          const SizedBox(height: 20),
          SectionTitle(
            title: s.tr(
              'Evenimente active (${activeApprovedEvents.length})',
              'Active events (${activeApprovedEvents.length})',
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              s.tr(
                'Apasă pe un eveniment pentru a gestiona lista de prezență sau a-l încheia.',
                'Tap an event to manage attendance or end it.',
              ),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
          if (activeApprovedEvents.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                s.tr('Nu există evenimente active.', 'No active events.'),
              ),
            )
          else
            ...activeApprovedEvents.map(
              (event) => Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  onTap: () => _openAttendance(context, event),
                  title: Text(event.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    s.tr(
                      '${s.translateCategory(event.category)} • ${event.currentParticipants}/${event.maxParticipants} locuri',
                      '${s.translateCategory(event.category)} • ${event.currentParticipants}/${event.maxParticipants} spots',
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StatusBadge(
                        text: s.tr('Activ', 'Active'),
                        color: Colors.green.shade600,
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 20),
          SectionTitle(
            title: s.tr(
              'Evenimente încheiate (${completedEvents.length})',
              'Ended events (${completedEvents.length})',
            ),
          ),
          if (completedEvents.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                s.tr('Nu există evenimente încheiate.', 'No ended events.'),
              ),
            )
          else
            ...completedEvents.map(
              (event) => Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  onTap: () => _openAttendance(context, event),
                  title: Text(event.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    s.tr(
                      '${s.translateCategory(event.category)} • ${event.currentParticipants}/${event.maxParticipants} participanți',
                      '${s.translateCategory(event.category)} • ${event.currentParticipants}/${event.maxParticipants} participants',
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StatusBadge(
                        text: s.tr('Încheiat', 'Ended'),
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 20),
          SectionTitle(
            title: s.tr(
              'Evenimente respinse (${rejectedEvents.length})',
              'Rejected events (${rejectedEvents.length})',
            ),
          ),
          if (rejectedEvents.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                s.tr('Nu există evenimente respinse.', 'No rejected events.'),
              ),
            )
          else
            ...rejectedEvents.map(
              (event) => Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(event.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${s.translateCategory(event.category)} • ${event.date}'),
                  trailing: StatusBadge(
                    text: s.tr('Respins', 'Rejected'),
                    color: Colors.red.shade600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}