import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'config/app_roles.dart';
import 'config/app_settings.dart';
import 'firebase_options.dart';
import 'models/app_notification.dart';
import 'models/event_item.dart';
import 'theme/faculty_theme.dart';
import 'ui/molecules/notification_bell_button.dart';
import 'ui/pages/admin_events_page.dart';
import 'ui/pages/admin_reports_page.dart';
import 'ui/pages/create_event_page.dart';
import 'ui/pages/events_feed_page.dart';
import 'ui/pages/login_page.dart';
import 'ui/pages/profile_page.dart';
import 'ui/templates/main_nav_template.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const FacultyEventsApp());
}

class FacultyEventsApp extends StatefulWidget {
  const FacultyEventsApp({super.key});

  @override
  State<FacultyEventsApp> createState() => _FacultyEventsAppState();
}

class _FacultyEventsAppState extends State<FacultyEventsApp> {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final AppSettings _settings = AppSettings.instance;

  bool _isLoggedIn = false;
  bool _isAdmin = false;
  String _userEmail = '';
  int _currentTabIndex = 0;

  Map<String, int> _userStrikes = {};
  List<EventItem> _events = [];
  List<ReportItem> _reports = [];
  List<AppNotification> _notifications = [];

  StreamSubscription? _eventsSub;
  StreamSubscription? _reportsSub;
  StreamSubscription? _notifsSub;
  StreamSubscription? _usersSub;

  bool get _isCreator => AppRoles.isCreator(_userEmail);

  @override
  void initState() {
    super.initState();
    _listenToFirestore();
  }

  @override
  void dispose() {
    _eventsSub?.cancel();
    _reportsSub?.cancel();
    _notifsSub?.cancel();
    _usersSub?.cancel();
    super.dispose();
  }

  void _listenToFirestore() {
    _eventsSub = _db.collection('events').snapshots().listen((snapshot) {
      setState(() {
        _events = snapshot.docs
            .map((doc) => EventItem.fromFirestore(doc.id, doc.data(), _userEmail))
            .toList();
      });
    });

    _reportsSub = _db
        .collection('reports')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      setState(() {
        _reports = snapshot.docs
            .map((doc) => ReportItem.fromFirestore(doc.id, doc.data()))
            .toList();
      });
    });

    _notifsSub = _db
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      setState(() {
        _notifications = snapshot.docs
            .map((doc) => AppNotification.fromFirestore(doc.id, doc.data()))
            .toList();
      });
    });

    _usersSub = _db.collection('users').snapshots().listen((snapshot) {
      setState(() {
        _userStrikes = {
          for (final doc in snapshot.docs)
            doc.id: (doc.data()['strikes'] as int?) ?? 0,
        };
      });
    });
  }

  bool _isTechnicalIssue(ReportItem r) {
    final cat = r.category.toLowerCase();
    return r.reportedEmail.isEmpty || cat.contains('tehnic') || cat == 'altele';
  }

  List<ReportItem> get _visibleReports {
    if (_isCreator) return _reports;
    return _reports.where((r) => !_isTechnicalIssue(r)).toList();
  }

  List<String> get _knownEmails {
    final emails = <String>{
      ..._userStrikes.keys,
      ..._events.map((e) => e.creatorEmail).where((e) => e.isNotEmpty),
      for (final ev in _events) ...ev.participants.map((p) => p.email),
    };
    return emails.toList()..sort();
  }

  List<AppNotification> get _visibleNotifications {
    if (_isAdmin) {
      return _notifications.where((n) {
        if (!n.forAdmin) return false;
        if (n.type == 'tech_report') {
          return _isCreator;
        }
        return true;
      }).toList();
    }
    return _notifications
        .where((n) =>
            !n.forAdmin && (n.targetEmail == null || n.targetEmail == _userEmail))
        .toList();
  }

  Future<void> _toggleJoin(EventItem event) async {
    if (event.isCompleted) return;
    final updatedParticipants = List<ParticipantEntry>.from(event.participants);

    if (event.isJoined) {
      updatedParticipants.removeWhere((p) => p.email == _userEmail);
    } else if (updatedParticipants.length < event.maxParticipants) {
      final displayName = _userEmail.split('@').first.replaceAll('.', ' ');
      updatedParticipants.add(
        ParticipantEntry(
          name: displayName.toUpperCase(),
          email: _userEmail,
          isPresent: false,
        ),
      );
    }

    await _db.collection('events').doc(event.id).update({
      'participants': updatedParticipants.map((p) => p.toMap()).toList(),
      'currentParticipants': updatedParticipants.length,
    });
  }

  Future<void> _toggleStudentSelfCheckIn(EventItem event) async {
    if (event.isCompleted) return;
    final updatedParticipants = event.participants.map((p) {
      if (p.email == _userEmail) {
        return ParticipantEntry(
          name: p.name,
          email: p.email,
          isPresent: !p.isPresent,
        );
      }
      return p;
    }).toList();

    await _db.collection('events').doc(event.id).update({
      'participants': updatedParticipants.map((p) => p.toMap()).toList(),
    });
  }

  Future<void> _addEvent(EventItem newEvent) async {
    await _db.collection('events').add(newEvent.toMap());

    if (newEvent.isPending) {
      await _db.collection('notifications').add(
            AppNotification(
              id: '',
              title: 'Cerere nouă de eveniment',
              message: '„${newEvent.title}” a fost trimis spre aprobare.',
              type: 'event_pending',
              forAdmin: true,
              createdAt: DateTime.now(),
            ).toMap(),
          );
    } else if (newEvent.isApproved) {
      await _db.collection('notifications').add(
            AppNotification(
              id: '',
              title: 'Eveniment nou disponibil!',
              message: 'A fost publicat evenimentul „${newEvent.title}”.',
              type: 'event_new',
              forAdmin: false,
              targetEmail: null,
              createdAt: DateTime.now(),
            ).toMap(),
          );
    }
  }

  Future<void> _approveEvent(EventItem event) async {
    await _db.collection('events').doc(event.id).update({'status': 'approved'});

    if (event.creatorEmail.isNotEmpty) {
      await _db.collection('notifications').add(
            AppNotification(
              id: '',
              title: 'Eveniment aprobat!',
              message:
                  'Propunerea ta „${event.title}” a fost aprobată și publicată.',
              type: 'event_status',
              forAdmin: false,
              targetEmail: event.creatorEmail,
              createdAt: DateTime.now(),
            ).toMap(),
          );
    }

    await _db.collection('notifications').add(
          AppNotification(
            id: '',
            title: 'Eveniment nou în listă!',
            message: '„${event.title}” este acum deschis pentru înscrieri.',
            type: 'event_new',
            forAdmin: false,
            targetEmail: null,
            createdAt: DateTime.now(),
          ).toMap(),
        );
  }

  Future<void> _rejectEvent(EventItem event) async {
    await _db.collection('events').doc(event.id).update({'status': 'rejected'});

    if (event.creatorEmail.isNotEmpty) {
      await _db.collection('notifications').add(
            AppNotification(
              id: '',
              title: 'Eveniment respins',
              message:
                  'Propunerea ta „${event.title}” nu a fost aprobată de administratori.',
              type: 'event_status',
              forAdmin: false,
              targetEmail: event.creatorEmail,
              createdAt: DateTime.now(),
            ).toMap(),
          );
    }
  }

  Future<void> _completeEvent(EventItem event) async {
    await _db.collection('events').doc(event.id).update({
      'isCompleted': true,
      'participants': event.participants.map((p) => p.toMap()).toList(),
    });

    for (final participant in event.participants) {
      await _db.collection('notifications').add(
            AppNotification(
              id: '',
              title: 'Eveniment încheiat',
              message: participant.isPresent
                  ? 'Evenimentul „${event.title}” s-a încheiat. Prezența ta a fost confirmată ✓.'
                  : 'Evenimentul „${event.title}” s-a încheiat. Ai fost înregistrat ca absent.',
              type: 'event_status',
              forAdmin: false,
              targetEmail: participant.email,
              createdAt: DateTime.now(),
            ).toMap(),
          );
    }
  }

  Future<void> _submitReport(
      String reportedEmail, String category, String description) async {
    final isTech = reportedEmail.isEmpty;

    await _db.collection('reports').add(
          ReportItem(
            id: '',
            reporterEmail: _userEmail,
            reportedEmail: reportedEmail,
            category: category,
            description: description,
            createdAt: DateTime.now(),
          ).toMap(),
        );

    await _db.collection('notifications').add(
          AppNotification(
            id: '',
            title: !isTech
                ? 'Raport nou împotriva $reportedEmail'
                : 'Sesizare tehnică: $category',
            message: '$category — apasă pentru a verifica.',
            type: isTech ? 'tech_report' : 'report',
            forAdmin: true,
            createdAt: DateTime.now(),
          ).toMap(),
        );
  }

  Future<void> _approveStrike(ReportItem report) async {
    await _db
        .collection('reports')
        .doc(report.id)
        .update({'status': 'strike_given'});

    final currentStrikes = (_userStrikes[report.reportedEmail] ?? 0) + 1;
    await _db.collection('users').doc(report.reportedEmail).set(
      {'strikes': currentStrikes},
      SetOptions(merge: true),
    );

    await _db.collection('notifications').add(
          AppNotification(
            id: '',
            title: 'Ai primit o abatere ($currentStrikes/3)',
            message: currentStrikes >= 3
                ? 'Motiv: ${report.category}. Ai acumulat 3 abateri, iar accesul la evenimente a fost suspendat.'
                : 'Motiv: ${report.category} (${report.description}). La 3 abateri contul va fi suspendat.',
            type: 'strike_decision',
            forAdmin: false,
            targetEmail: report.reportedEmail,
            createdAt: DateTime.now(),
          ).toMap(),
        );

    await _db.collection('notifications').add(
          AppNotification(
            id: '',
            title: 'Raportul tău a fost validat',
            message:
                'Un administrator a analizat raportul tău împotriva ${report.reportedEmail} și a acordat o abatere.',
            type: 'event_status',
            forAdmin: false,
            targetEmail: report.reporterEmail,
            createdAt: DateTime.now(),
          ).toMap(),
        );
  }

  Future<void> _dismissReport(ReportItem report) async {
    await _db
        .collection('reports')
        .doc(report.id)
        .update({'status': 'dismissed'});

    await _db.collection('notifications').add(
          AppNotification(
            id: '',
            title: report.reportedEmail.isNotEmpty
                ? 'Raport respins de administrator'
                : 'Sesizarea tehnică a fost rezolvată',
            message: report.reportedEmail.isNotEmpty
                ? 'Raportul tău împotriva ${report.reportedEmail} a fost analizat și considerat nefondat. Nu s-au acordat abateri.'
                : 'Sesizarea ta (${report.category}) a fost verificată și rezolvată de echipa tehnică.',
            type: 'event_status',
            forAdmin: false,
            targetEmail: report.reporterEmail,
            createdAt: DateTime.now(),
          ).toMap(),
        );
  }

  void _openAdminReportsPage() {
    if (!_isAdmin) return;
    _navKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => StatefulBuilder(
          builder: (ctx, setPageState) => AdminReportsPage(
            reports: _visibleReports,
            userStrikes: _userStrikes,
            onApproveStrike: (rep) async {
              await _approveStrike(rep);
              setPageState(() {});
            },
            onDismissReport: (rep) async {
              await _dismissReport(rep);
              setPageState(() {});
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settings,
      builder: (context, _) {
        final pendingReports = _visibleReports.where((r) => r.isPending).length;

        final bellButton = NotificationBellButton(
          notifications: _visibleNotifications,
          pendingReportsCount: pendingReports,
          isAdmin: _isAdmin,
          onMarkRead: (notif) {
            _db.collection('notifications').doc(notif.id).update({'isRead': true});
          },
          onNavigateToAdminEvents: () {
            if (_isAdmin) {
              setState(() => _currentTabIndex = 2);
            }
          },
          onOpenReportsPage: _openAdminReportsPage,
        );

        return MaterialApp(
          navigatorKey: _navKey,
          debugShowCheckedModeBanner: false,
          title: _settings.tr('Evenimente Facultate', 'Faculty Events'),
          locale: Locale(_settings.languageCode),
          themeMode: _settings.themeMode,
          theme: FacultyTheme.lightTheme,
          darkTheme: FacultyTheme.darkTheme,
          home: _isLoggedIn
              ? MainNavTemplate(
                  isAdmin: _isAdmin,
                  currentIndex: _currentTabIndex,
                  onTabChanged: (idx) => setState(() => _currentTabIndex = idx),
                  pages: [
                    EventsFeedPage(
                      userEmail: _userEmail,
                      events: _events,
                      onToggleJoin: _toggleJoin,
                      onStudentSelfCheckIn: _toggleStudentSelfCheckIn,
                      notificationBell: bellButton,
                    ),
                    CreateEventPage(
                      userEmail: _userEmail,
                      isAdmin: _isAdmin,
                      myEvents: _events,
                      onAddEvent: _addEvent,
                      onCompleteEvent: _completeEvent,
                    ),
                    if (_isAdmin)
                      AdminEventsPage(
                        events: _events,
                        onApproveEvent: _approveEvent,
                        onRejectEvent: _rejectEvent,
                        onCompleteEvent: _completeEvent,
                      ),
                    ProfilePage(
                      userEmail: _userEmail,
                      isAdmin: _isAdmin,
                      strikesCount: _userStrikes[_userEmail] ?? 0,
                      knownEmails: _knownEmails,
                      notificationBell: bellButton,
                      onSubmitReport: _submitReport,
                      onLogout: () => setState(() {
                        _isLoggedIn = false;
                        _isAdmin = false;
                        _userEmail = '';
                        _currentTabIndex = 0;
                      }),
                    ),
                  ],
                )
              : LoginPage(
                  onLoginSuccess: (email, _) async {
                    final normalizedEmail = email.trim().toLowerCase();
                    final effectiveAdmin = AppRoles.hasAdminPanel(normalizedEmail);
                    final effectiveCreator = AppRoles.isCreator(normalizedEmail);

                    await _db.collection('users').doc(normalizedEmail).set(
                      {
                        'email': normalizedEmail,
                        'isAdmin': effectiveAdmin,
                        'isCreator': effectiveCreator,
                      },
                      SetOptions(merge: true),
                    );
                    setState(() {
                      _isLoggedIn = true;
                      _userEmail = normalizedEmail;
                      _isAdmin = effectiveAdmin;
                      _currentTabIndex = 0;
                      _events = _events
                          .map((e) => EventItem.fromFirestore(
                              e.id, e.toMap(), normalizedEmail))
                          .toList();
                    });
                  },
                ),
        );
      },
    );
  }
}