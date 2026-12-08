import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/app_settings.dart';
import '../../models/event_item.dart';
import '../../theme/faculty_theme.dart';
import '../atoms/atoms.dart';
import '../organisms/organisms.dart';

class EventsFeedPage extends StatefulWidget {
  final String userEmail;
  final List<EventItem> events;
  final void Function(EventItem event) onToggleJoin;
  final void Function(EventItem event) onStudentSelfCheckIn;
  final Widget? notificationBell;

  const EventsFeedPage({
    super.key,
    required this.userEmail,
    required this.events,
    required this.onToggleJoin,
    required this.onStudentSelfCheckIn,
    this.notificationBell,
  });

  @override
  State<EventsFeedPage> createState() => _EventsFeedPageState();
}

class _EventsFeedPageState extends State<EventsFeedPage> {
  String _selectedCategory = 'Toate';
  bool _showPreviousEvents = false;
  final List<String> _categories = [
    'Toate',
    'Șah',
    'Boardgames',
    'Workshop',
    'Conferințe',
    'Turnee',
    'Sport',
    'Petreceri',
    'Voluntariat',
    'Cultură & Artă',
    'Altele',
  ];

  void _showEventDetailsDialog(BuildContext context, EventItem initialEvent) {
    final s = AppSettings.instance;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? FacultyTheme.darkOrange : FacultyTheme.primaryNavy;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final event = widget.events.where((e) => e.id == initialEvent.id).firstOrNull ?? initialEvent;
            final me = event.participants.where((p) => p.email == widget.userEmail).firstOrNull;
            final amIPresent = me?.isPresent ?? false;

            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: accent.withValues(alpha: 0.14),
                          child: Icon(event.coverIcon, color: accent),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                event.title,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                s.translateCategory(event.category),
                                style: TextStyle(
                                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close, color: Colors.grey),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined, size: 16, color: Colors.grey),
                        const SizedBox(width: 8),
                        Text(event.date),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 16, color: Colors.grey),
                        const SizedBox(width: 8),
                        Expanded(child: Text(event.location)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.people_outline, size: 16, color: Colors.grey),
                        const SizedBox(width: 8),
                        Text(
                          s.tr(
                            '${event.currentParticipants} / ${event.maxParticipants} participanți',
                            '${event.currentParticipants} / ${event.maxParticipants} participants',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (event.isCompleted)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? FacultyTheme.darkSurface : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          !event.isJoined
                              ? s.tr('Eveniment încheiat • Nu ai fost înscris', 'Event ended • You were not registered')
                              : (amIPresent
                                  ? s.tr('Eveniment încheiat • Prezența ta a fost înregistrată ✓', 'Event ended • Your attendance was recorded ✓')
                                  : s.tr('Eveniment încheiat • Ai fost marcat absent', 'Event ended • You were marked absent')),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      )
                    else if (!event.isJoined)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? FacultyTheme.darkSurface : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          s.tr(
                            'Înscrie-te la eveniment pentru a-ți putea confirma prezența.',
                            'Join the event to confirm your attendance.',
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? Colors.grey.shade300 : Colors.black87,
                          ),
                        ),
                      )
                    else
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: amIPresent ? Colors.green.shade600 : accent,
                          foregroundColor: amIPresent
                              ? Colors.white
                              : (isDark ? const Color(0xFF141414) : Colors.white),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          widget.onStudentSelfCheckIn(event);
                          setDialogState(() {
                            if (me != null) {
                              me.isPresent = !me.isPresent;
                            }
                          });
                        },
                        icon: Icon(amIPresent ? Icons.check_circle : Icons.how_to_reg),
                        label: Text(
                          amIPresent
                              ? s.tr('Prezență confirmată (Apasă pentru anulare)', 'Attendance confirmed (Tap to cancel)')
                              : s.tr('Confirmă prezența mea la eveniment', 'Confirm my attendance'),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    if (event.description.trim().isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(Icons.description_outlined, size: 16, color: accent),
                          const SizedBox(width: 6),
                          Text(
                            s.tr('Descriere eveniment', 'Event description'),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        event.description,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: isDark ? Colors.grey.shade300 : Colors.black87,
                          height: 1.4,
                        ),
                      ),
                    ],
                    if (event.eventLink.trim().isNotEmpty) ...[
                      const SizedBox(height: 14),
                      InkWell(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: event.eventLink.trim()));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                s.tr('Linkul a fost copiat în clipboard!', 'Link copied to clipboard!'),
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: accent.withValues(alpha: 0.35)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.link, size: 18, color: accent),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  event.eventLink.trim(),
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: accent,
                                    decoration: TextDecoration.underline,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(Icons.copy, size: 16, color: accent),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (event.organizers.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Icon(Icons.groups_outlined, size: 16, color: accent),
                          const SizedBox(width: 6),
                          Text(
                            s.tr('Organizatori', 'Organizers'),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: event.organizers
                            .map(
                              (org) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: isDark ? FacultyTheme.darkSurface : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isDark ? FacultyTheme.darkBorder : Colors.grey.shade300,
                                  ),
                                ),
                                child: Text(
                                  org,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppSettings.instance;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? FacultyTheme.darkOrange : FacultyTheme.primaryNavy;

    final standardCategories =
        _categories.where((c) => c != 'Toate' && c != 'Altele').toSet();

    final matchingCategoryEvents = widget.events.where((e) {
      if (!e.isApproved) return false;
      if (_selectedCategory == 'Toate') return true;
      if (_selectedCategory == 'Altele') {
        return !standardCategories.contains(e.category);
      }
      return e.category == _selectedCategory;
    }).toList();

    final activeEvents = matchingCategoryEvents.where((e) => !e.isCompleted).toList();
    final completedEvents = matchingCategoryEvents.where((e) => e.isCompleted).toList();

    return Scaffold(
      appBar: FacultyAppBar(
        title: s.tr('Evenimente Studențești', 'Student Events'),
        actions: [
          if (widget.notificationBell != null) widget.notificationBell!,
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories
                  .map(
                    (cat) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: CategoryChip(
                        label: s.translateCategory(cat),
                        isSelected: _selectedCategory == cat,
                        onTap: () => setState(() => _selectedCategory = cat),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),
          SectionTitle(
            title: s.tr(
              'Evenimente active (${activeEvents.length})',
              'Active events (${activeEvents.length})',
            ),
          ),
          if (activeEvents.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  s.tr(
                    'Nu există evenimente active în această categorie.',
                    'No active events in this category.',
                  ),
                ),
              ),
            )
          else
            ...activeEvents.map(
              (event) => GestureDetector(
                onTap: () => _showEventDetailsDialog(context, event),
                child: EventCard(
                  event: event,
                  onToggleJoin: () => widget.onToggleJoin(event),
                ),
              ),
            ),
          if (completedEvents.isNotEmpty) ...[
            const SizedBox(height: 20),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: accent,
                side: BorderSide(color: accent.withValues(alpha: 0.5)),
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                setState(() => _showPreviousEvents = !_showPreviousEvents);
              },
              icon: const Icon(Icons.history),
              label: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    s.tr(
                      'Evenimente anterioare (${completedEvents.length})',
                      'Past events (${completedEvents.length})',
                    ),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    _showPreviousEvents ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    size: 20,
                  ),
                ],
              ),
            ),
            if (_showPreviousEvents) ...[
              const SizedBox(height: 14),
              ...completedEvents.map(
                (event) => Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 10),
                  color: isDark ? FacultyTheme.darkCard : Colors.grey.shade100,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: isDark ? FacultyTheme.darkBorder : Colors.grey.shade300,
                    ),
                  ),
                  child: ListTile(
                    onTap: () => _showEventDetailsDialog(context, event),
                    leading: CircleAvatar(
                      backgroundColor: isDark ? FacultyTheme.darkSurface : Colors.grey.shade300,
                      child: Icon(
                        event.coverIcon,
                        color: isDark ? FacultyTheme.darkOrange : Colors.grey.shade700,
                      ),
                    ),
                    title: Text(
                      event.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      s.tr(
                        '${s.translateCategory(event.category)} • ${event.date}\n${event.currentParticipants}/${event.maxParticipants} participanți',
                        '${s.translateCategory(event.category)} • ${event.date}\n${event.currentParticipants}/${event.maxParticipants} participants',
                      ),
                      style: const TextStyle(fontSize: 12),
                    ),
                    isThreeLine: true,
                    trailing: StatusBadge(
                      text: s.tr('Încheiat', 'Ended'),
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}