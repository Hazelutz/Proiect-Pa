import 'package:flutter/material.dart';
import '../../config/app_settings.dart';
import '../../models/event_item.dart';
import '../../theme/faculty_theme.dart';
import '../atoms/atoms.dart';
import '../organisms/organisms.dart';
import 'attendance_page.dart';

class CreateEventPage extends StatelessWidget {
  final String userEmail;
  final bool isAdmin;
  final List<EventItem> myEvents;
  final void Function(EventItem newEvent) onAddEvent;
  final void Function(EventItem event) onCompleteEvent;

  const CreateEventPage({
    super.key,
    required this.userEmail,
    required this.isAdmin,
    required this.myEvents,
    required this.onAddEvent,
    required this.onCompleteEvent,
  });

  void _openAttendance(BuildContext context, EventItem event) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AttendancePage(
          event: event,
          isAdmin: isAdmin,
          onCompleteEvent: () => onCompleteEvent(event),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppSettings.instance;
    final studentCreatedEvents =
        myEvents.where((e) => e.creatorEmail == userEmail).toList();

    return Scaffold(
      appBar: FacultyAppBar(
        title: isAdmin
            ? s.tr('Publică Eveniment', 'Publish Event')
            : s.tr('Organizează Eveniment', 'Organize Event'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CreateEventForm(
            onSubmit: (newEvent) {
              final created = EventItem(
                id: newEvent.id,
                title: newEvent.title,
                category: newEvent.category,
                date: newEvent.date,
                location: newEvent.location,
                description: newEvent.description,
                eventLink: newEvent.eventLink,
                organizers: newEvent.organizers,
                maxParticipants: newEvent.maxParticipants,
                coverIcon: newEvent.coverIcon,
                posterBase64: newEvent.posterBase64,
                creatorEmail: userEmail,
                status: isAdmin ? 'approved' : 'pending',
              );
              onAddEvent(created);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isAdmin
                        ? s.tr(
                            'Evenimentul a fost publicat direct în feed.',
                            'The event has been published directly to the feed.',
                          )
                        : s.tr(
                            'Cererea a fost adăugată și așteaptă aprobarea adminului.',
                            'Your request has been submitted and awaits admin approval.',
                          ),
                  ),
                ),
              );
            },
          ),
          if (!isAdmin) ...[
            const SizedBox(height: 28),
            SectionTitle(
              title: s.tr(
                'Evenimentele propuse de mine (${studentCreatedEvents.length})',
                'Events proposed by me (${studentCreatedEvents.length})',
              ),
            ),
            if (studentCreatedEvents.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  s.tr(
                    'Nu ai propus încă niciun eveniment.',
                    'You haven\'t proposed any events yet.',
                  ),
                ),
              )
            else
              ...studentCreatedEvents.map((event) {
                final String statusText;
                final Color statusColor;
                if (event.isApproved) {
                  statusText = event.isCompleted
                      ? s.tr('Încheiat (Vezi lista)', 'Ended (View list)')
                      : s.tr('Aprobat (Prezență / Încheie)', 'Approved (Attendance / End)');
                  statusColor = event.isCompleted ? Colors.grey.shade600 : Colors.green.shade600;
                } else if (event.isRejected) {
                  statusText = s.tr('Respins', 'Rejected');
                  statusColor = Colors.red.shade600;
                } else {
                  statusText = s.tr('În așteptare', 'Pending');
                  statusColor = FacultyTheme.accentGold;
                }

                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    onTap: event.isApproved ? () => _openAttendance(context, event) : null,
                    title: Text(event.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${s.translateCategory(event.category)} • ${event.date}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        StatusBadge(text: statusText, color: statusColor),
                        if (event.isApproved) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right),
                        ],
                      ],
                    ),
                  ),
                );
              }),
          ],
        ],
      ),
    );
  }
}