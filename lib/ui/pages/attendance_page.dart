import 'package:flutter/material.dart';
import '../../config/app_settings.dart';
import '../../models/event_item.dart';
import '../../theme/faculty_theme.dart';
import '../atoms/atoms.dart';
import '../molecules/molecules.dart';
import '../organisms/organisms.dart';

class AttendancePage extends StatefulWidget {
  final EventItem event;
  final bool isAdmin;
  final VoidCallback? onCompleteEvent;

  const AttendancePage({
    super.key,
    required this.event,
    required this.isAdmin,
    this.onCompleteEvent,
  });

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  void _confirmAndCompleteEvent() {
    final s = AppSettings.instance;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? FacultyTheme.darkOrange : FacultyTheme.primaryNavy;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.tr('Încheie evenimentul?', 'End event?')),
        content: Text(
          s.tr(
            'După încheierea evenimentului, studenții nu își mai pot modifica prezența, iar evenimentul va fi mutat în arhiva de evenimente anterioare.',
            'Once ended, students can no longer change their attendance and the event will move to past events.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.tr('Anulează', 'Cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: isDark ? const Color(0xFF141414) : Colors.white,
            ),
            onPressed: () {
              setState(() {
                widget.event.isCompleted = true;
              });
              widget.onCompleteEvent?.call();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    s.tr(
                      'Evenimentul a fost marcat ca încheiat!',
                      'The event has been marked as ended!',
                    ),
                  ),
                ),
              );
            },
            child: Text(s.tr('Da, încheie evenimentul', 'Yes, end event')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppSettings.instance;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final participants = widget.event.participants;
    final presentCount = participants.where((p) => p.isPresent).length;
    final isCompleted = widget.event.isCompleted;

    return Scaffold(
      appBar: FacultyAppBar(
        title: s.tr('Prezență: ${widget.event.title}', 'Attendance: ${widget.event.title}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? FacultyTheme.darkCard : FacultyTheme.primaryNavy,
              borderRadius: BorderRadius.circular(14),
              border: isDark ? Border.all(color: FacultyTheme.darkBorder) : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCompleted
                          ? s.tr('Eveniment încheiat', 'Event ended')
                          : s.tr('Prezență confirmată', 'Confirmed attendance'),
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.tr(
                        '$presentCount / ${participants.length} studenți prezenți',
                        '$presentCount / ${participants.length} students present',
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Icon(
                  isCompleted ? Icons.lock_clock : Icons.fact_check_outlined,
                  color: isDark ? FacultyTheme.darkOrange : FacultyTheme.accentGold,
                  size: 32,
                ),
              ],
            ),
          ),
          if (!isCompleted) ...[
            const SizedBox(height: 12),
            FacultyButton(
              label: s.tr('Încheie evenimentul', 'End event'),
              icon: Icons.event_available,
              onPressed: _confirmAndCompleteEvent,
            ),
            const SizedBox(height: 6),
            Text(
              s.tr(
                'Poți modifica manual prezența studenților până la încheierea evenimentului.',
                'You can manually update student attendance until the event ends.',
              ),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
          const SizedBox(height: 18),
          SectionTitle(
            title: s.tr(
              'Listă participanți înscriși (${participants.length})',
              'Registered participants (${participants.length})',
            ),
          ),
          if (participants.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                s.tr(
                  'Nu există studenți înscriși momentan.',
                  'No registered students yet.',
                ),
              ),
            )
          else
            ...participants.map(
              (person) => Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isDark ? FacultyTheme.darkBorder : Colors.grey.shade300,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ParticipantRow(
                    studentName: person.name,
                    institutionalEmail: person.email,
                    isChecked: person.isPresent,
                    onToggle: !isCompleted
                        ? (val) {
                            setState(() => person.isPresent = val ?? false);
                          }
                        : null,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}