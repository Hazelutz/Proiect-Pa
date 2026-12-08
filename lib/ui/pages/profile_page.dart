import 'package:flutter/material.dart';
import '../../config/app_roles.dart';
import '../../config/app_settings.dart';
import '../../theme/faculty_theme.dart';
import '../atoms/atoms.dart';
import '../organisms/organisms.dart';

class ProfilePage extends StatefulWidget {
  final String userEmail;
  final bool isAdmin;
  final int strikesCount;
  final List<String> knownEmails;
  final VoidCallback onLogout;
  final Widget? notificationBell;
  final void Function(String reportedEmail, String category, String description) onSubmitReport;

  const ProfilePage({
    super.key,
    required this.userEmail,
    required this.isAdmin,
    required this.strikesCount,
    required this.knownEmails,
    required this.onLogout,
    this.notificationBell,
    required this.onSubmitReport,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AppSettings _settings = AppSettings.instance;
  late String _displayName;
  String _facultyDetails = 'Facultatea IESC • UNITBV';
  bool _notificationsEnabled = true;
  bool _reminderBeforeEvent = true;

  @override
  void initState() {
    super.initState();
    _displayName = _initialNameFromEmail(widget.userEmail);
  }

  String _initialNameFromEmail(String email) {
    if (email.trim().toLowerCase() == 'catrinel.burlacu@student.unitbv.ro') {
      return 'Burlacu Catrinel';
    }
    final prefix = email.split('@').first;
    final parts = prefix.split('.');
    return parts
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase() + p.substring(1))
        .join(' ');
  }

  void _showEditProfileDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? FacultyTheme.darkOrange : FacultyTheme.primaryNavy;
    final nameController = TextEditingController(text: _displayName);
    final detailsController = TextEditingController(text: _facultyDetails);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          _settings.tr('Editează profilul', 'Edit profile'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: _settings.tr('Nume complet', 'Full name'),
                prefixIcon: const Icon(Icons.person_outline),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: detailsController,
              decoration: InputDecoration(
                labelText: _settings.tr('Facultate / Departament', 'Faculty / Department'),
                prefixIcon: const Icon(Icons.school_outlined),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_settings.tr('Anulează', 'Cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: isDark ? const Color(0xFF141414) : Colors.white,
            ),
            onPressed: () {
              final newName = nameController.text.trim();
              if (newName.isNotEmpty) {
                setState(() {
                  _displayName = newName;
                  _facultyDetails = detailsController.text.trim();
                });
              }
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _settings.tr('Profilul a fost actualizat!', 'Profile updated!'),
                  ),
                ),
              );
            },
            child: Text(_settings.tr('Salvează', 'Save')),
          ),
        ],
      ),
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final accent = isDark ? FacultyTheme.darkOrange : FacultyTheme.primaryNavy;

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            title: Row(
              children: [
                Icon(Icons.settings_outlined, color: accent),
                const SizedBox(width: 8),
                Text(
                  _settings.tr('Setări cont', 'Account settings'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _settings.tr('Limbă aplicație', 'App language'),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment<String>(
                          value: 'ro',
                          label: Text('Română'),
                          icon: Icon(Icons.language, size: 16),
                        ),
                        ButtonSegment<String>(
                          value: 'en',
                          label: Text('English'),
                          icon: Icon(Icons.translate, size: 16),
                        ),
                      ],
                      selected: {_settings.languageCode},
                      onSelectionChanged: (selection) {
                        _settings.setLanguage(selection.first);
                        setDialogState(() {});
                        setState(() {});
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _settings.tr('Tematică', 'Theme'),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: [
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.light,
                          label: Text(_settings.tr('Light (Albastru)', 'Light (Blue)')),
                          icon: const Icon(Icons.light_mode_outlined, size: 16),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.dark,
                          label: Text(_settings.tr('Dark (Portocaliu)', 'Dark (Orange)')),
                          icon: const Icon(Icons.dark_mode_outlined, size: 16),
                        ),
                      ],
                      selected: {_settings.themeMode},
                      onSelectionChanged: (selection) {
                        _settings.setThemeMode(selection.first);
                        setDialogState(() {});
                        setState(() {});
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: accent,
                    title: Text(
                      _settings.tr('Notificări evenimente noi', 'New event notifications'),
                      style: const TextStyle(fontSize: 14),
                    ),
                    subtitle: Text(
                      _settings.tr(
                        'Primește alerte când se aprobă evenimente',
                        'Get alerts when events are approved',
                      ),
                      style: const TextStyle(fontSize: 12),
                    ),
                    value: _notificationsEnabled,
                    onChanged: (val) {
                      setDialogState(() => _notificationsEnabled = val);
                      setState(() => _notificationsEnabled = val);
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: accent,
                    title: Text(
                      _settings.tr('Memento prezență', 'Attendance reminder'),
                      style: const TextStyle(fontSize: 14),
                    ),
                    subtitle: Text(
                      _settings.tr(
                        'Notificare cu 30 min înainte de începere',
                        'Notify 30 min before event starts',
                      ),
                      style: const TextStyle(fontSize: 12),
                    ),
                    value: _reminderBeforeEvent,
                    onChanged: (val) {
                      setDialogState(() => _reminderBeforeEvent = val);
                      setState(() => _reminderBeforeEvent = val);
                    },
                  ),
                ],
              ),
            ),
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: isDark ? const Color(0xFF141414) : Colors.white,
                ),
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  _settings.tr('Gata', 'Done'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showRulesDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? FacultyTheme.darkOrange : FacultyTheme.primaryNavy;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            Icon(Icons.gavel_outlined, color: accent),
            const SizedBox(width: 8),
            Text(
              _settings.tr('Regulament Platformă', 'Platform Rules'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _settings.tr('1. Autentificare instituțională', '1. Institutional authentication'),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                _settings.tr(
                  'Accesul este permis exclusiv cu adresa oficială @student.unitbv.ro sau @unitbv.ro.',
                  'Access is allowed exclusively with an official @student.unitbv.ro or @unitbv.ro address.',
                ),
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              Text(
                _settings.tr('2. Propunerea și aprobarea evenimentelor', '2. Event proposals & approval'),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                _settings.tr(
                  'Evenimentele propuse de studenți au capacitatea maximă de 100 de participanți și devin publice doar după validarea unui administrator.',
                  'Student-proposed events have a maximum capacity of 100 participants and become public only after admin approval.',
                ),
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              Text(
                _settings.tr('3. Înscriere și confirmarea prezenței', '3. Registration & attendance check-in'),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                _settings.tr(
                  'Studenții își pot confirma prezența pe durata evenimentului, însă administratorii au dreptul de a verifica și modifica statusul până la încheierea oficială a acestuia.',
                  'Students can confirm attendance during the event, while admins may verify and update status until the event officially ends.',
                ),
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              Text(
                _settings.tr('4. Conduită, raportări și abateri', '4. Conduct, reports & strikes'),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                _settings.tr(
                  '• Înscrierea repetată fără participare, precum și propunerea de evenimente vulgare sau manifestarea unui comportament vulgar atrag acordarea de abateri.\n'
                  '• La acumularea a 3 abateri, contul va fi suspendat pentru o perioadă de timp determinată.\n'
                  '• Dacă un organizator sau un administrator raportează un cont pentru nereguli, accesul la evenimente va fi suspendat timp de o lună sau mai mult, în funcție de gravitatea situației.',
                  '• Repeated no-shows, inappropriate event proposals, or abusive behavior will result in account strikes.\n'
                  '• Accumulating 3 strikes suspends the account for a fixed period.\n'
                  '• If an organizer or admin reports an account for misconduct, event access will be suspended for one month or longer depending on severity.',
                ),
                style: const TextStyle(fontSize: 13, height: 1.35),
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: isDark ? const Color(0xFF141414) : Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              _settings.tr('Am înțeles', 'Got it'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  void _showReportProblemDialog() {
    String selectedCategory = 'Comportament vulgar / Abatere';
    final selectableEmails = widget.knownEmails
        .where((e) => e != widget.userEmail)
        .toList();
    String selectedEmailOption = selectableEmails.isNotEmpty
        ? selectableEmails.first
        : 'Alt e-mail...';
    final customEmailController = TextEditingController();
    final descriptionController = TextEditingController();

    final List<String> reportCategories = [
      'Comportament vulgar / Abatere',
      'Eveniment neconform',
      'Neprezentare repetată',
      'Problemă tehnică în aplicație',
      'Altele',
    ];

    String trReportCat(String cat) {
      if (!_settings.isEnglish) return cat;
      switch (cat) {
        case 'Comportament vulgar / Abatere':
          return 'Abusive behavior / Misconduct';
        case 'Eveniment neconform':
          return 'Inappropriate event';
        case 'Neprezentare repetată':
          return 'Repeated no-shows';
        case 'Problemă tehnică în aplicație':
          return 'Technical issue in app';
        case 'Altele':
          return 'Other';
        default:
          return cat;
      }
    }

    final List<String> emailOptions = [
      ...selectableEmails,
      'Alt e-mail...',
    ];

    bool requiresTargetEmail(String category) {
      return category != 'Problemă tehnică în aplicație' && category != 'Altele';
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final showEmailFields = requiresTargetEmail(selectedCategory);

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            title: Row(
              children: [
                Icon(Icons.report_problem_outlined, color: Colors.red.shade400),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _settings.tr('Raportează o problemă', 'Report a problem'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategory,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: _settings.tr('Tipul problemei', 'Issue type'),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: reportCategories
                        .map(
                          (cat) => DropdownMenuItem(
                            value: cat,
                            child: Text(trReportCat(cat), overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedCategory = val);
                      }
                    },
                  ),
                  if (showEmailFields) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedEmailOption,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: _settings.tr('Selectează e-mailul vizat', 'Select target e-mail'),
                        prefixIcon: const Icon(Icons.alternate_email),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: emailOptions
                          .map(
                            (mail) => DropdownMenuItem(
                              value: mail,
                              child: Text(
                                mail == 'Alt e-mail...'
                                    ? _settings.tr('Alt e-mail...', 'Other e-mail...')
                                    : mail,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => selectedEmailOption = val);
                        }
                      },
                    ),
                    if (selectedEmailOption == 'Alt e-mail...') ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: customEmailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: _settings.tr('Introdu e-mailul instituțional', 'Enter institutional e-mail'),
                          hintText: 'nume.prenume@student.unitbv.ro',
                          prefixIcon: const Icon(Icons.mail_outline),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: descriptionController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: _settings.tr('Descrierea situației', 'Description'),
                      hintText: showEmailFields
                          ? _settings.tr('Explică pe scurt motivul raportării...', 'Briefly explain the reason...')
                          : _settings.tr('Descrie problema întâmpinată...', 'Describe the issue...'),
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(_settings.tr('Anulează', 'Cancel')),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  final text = descriptionController.text.trim();
                  String targetEmail = '';

                  if (showEmailFields) {
                    targetEmail = selectedEmailOption == 'Alt e-mail...'
                        ? customEmailController.text.trim().toLowerCase()
                        : selectedEmailOption;

                    if (targetEmail.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            _settings.tr(
                              'Te rog să selectezi sau să introduci un e-mail.',
                              'Please select or enter an e-mail address.',
                            ),
                          ),
                        ),
                      );
                      return;
                    }
                  }

                  if (text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          _settings.tr(
                            'Te rog să descrii problema înainte de trimitere.',
                            'Please describe the issue before submitting.',
                          ),
                        ),
                      ),
                    );
                    return;
                  }

                  widget.onSubmitReport(targetEmail, selectedCategory, text);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        targetEmail.isNotEmpty
                            ? _settings.tr(
                                'Raportul împotriva $targetEmail a fost trimis administratorilor.',
                                'Report against $targetEmail has been sent to admins.',
                              )
                            : _settings.tr(
                                'Sesizarea ($selectedCategory) a fost trimisă echipei tehnice.',
                                'Report ($selectedCategory) has been sent to the technical team.',
                              ),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.send, size: 16),
                label: Text(_settings.tr('Trimite raportul', 'Submit report')),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveColor =
        iconColor ?? (isDark ? FacultyTheme.darkOrange : FacultyTheme.primaryNavy);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isDark ? FacultyTheme.darkBorder : Colors.grey.shade300,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: CircleAvatar(
          backgroundColor: effectiveColor.withValues(alpha: 0.14),
          child: Icon(icon, color: effectiveColor),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCreator = AppRoles.isCreator(widget.userEmail);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? FacultyTheme.darkOrange : FacultyTheme.primaryNavy;
    final roleSubtitle = isCreator
        ? 'Admin Creator'
        : (widget.isAdmin
            ? _settings.tr('Cadru Didactic / Admin', 'Faculty / Admin')
            : 'Student');

    return Scaffold(
      appBar: FacultyAppBar(
        title: widget.isAdmin
            ? _settings.tr('Profil Administrator', 'Admin Profile')
            : _settings.tr('Profil Student', 'Student Profile'),
        actions: [
          if (widget.notificationBell != null) widget.notificationBell!,
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: widget.isAdmin
                      ? (isDark ? FacultyTheme.darkOrange : FacultyTheme.accentGold)
                      : accent,
                  child: Icon(
                    widget.isAdmin ? Icons.admin_panel_settings : Icons.person,
                    size: 42,
                    color: isDark ? const Color(0xFF141414) : Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _displayName,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: _showEditProfileDialog,
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(Icons.edit, size: 18, color: accent),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '$roleSubtitle • $_facultyDetails',
                  style: TextStyle(
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.userEmail,
                  style: TextStyle(
                    color: isDark ? Colors.grey.shade500 : Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 10),
                StatusBadge(
                  text: isCreator
                      ? _settings.tr('Admin Creator • Acces complet', 'Admin Creator • Full access')
                      : (widget.isAdmin
                          ? _settings.tr('Drepturi de administrare active', 'Admin privileges active')
                          : (widget.strikesCount >= 3
                              ? _settings.tr(
                                  'Cont suspendat (${widget.strikesCount}/3 abateri)',
                                  'Account suspended (${widget.strikesCount}/3 strikes)',
                                )
                              : _settings.tr(
                                  'E-mail instituțional confirmat',
                                  'Institutional e-mail verified',
                                ))),
                  color: widget.isAdmin
                      ? (isDark ? FacultyTheme.darkOrange : FacultyTheme.accentGold)
                      : (widget.strikesCount >= 3 ? Colors.red.shade600 : Colors.green.shade600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          if (widget.isAdmin)
            Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: isDark ? FacultyTheme.darkBorder : Colors.grey.shade300,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCreator
                          ? _settings.tr('Permisiuni Admin Creator', 'Admin Creator Permissions')
                          : _settings.tr('Permisiuni Administrator', 'Administrator Permissions'),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isCreator
                          ? _settings.tr(
                              'Poți aproba sau respinge evenimentele, gestiona prezența, acorda abateri și vizualiza problemele tehnice raportate în aplicație.',
                              'You can approve or reject events, manage attendance, issue strikes, and view technical issues reported in the app.',
                            )
                          : _settings.tr(
                              'Poți aproba sau respinge evenimentele propuse de studenți, gestiona prezența și acorda abateri din panoul de rapoarte.',
                              'You can approve or reject student-proposed events, manage attendance, and issue strikes from the reports panel.',
                            ),
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? Colors.grey.shade300 : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            AccountDisciplineCard(strikesCount: widget.strikesCount),
            const SizedBox(height: 16),
          ],

          _buildMenuTile(
            icon: Icons.edit_outlined,
            title: _settings.tr('Editează profilul', 'Edit profile'),
            subtitle: _settings.tr(
              'Modifică numele afișat și facultatea',
              'Update display name and faculty',
            ),
            onTap: _showEditProfileDialog,
          ),
          _buildMenuTile(
            icon: Icons.settings_outlined,
            title: _settings.tr('Setări', 'Settings'),
            subtitle: _settings.tr(
              'Limbă (${_settings.isEnglish ? 'English' : 'Română'}) • Temă (${_settings.isDark ? 'Dark' : 'Light'})',
              'Language (${_settings.isEnglish ? 'English' : 'Română'}) • Theme (${_settings.isDark ? 'Dark' : 'Light'})',
            ),
            onTap: _showSettingsDialog,
          ),
          _buildMenuTile(
            icon: Icons.gavel_outlined,
            title: _settings.tr('Regulament', 'Rules'),
            subtitle: _settings.tr(
              'Termeni de participare și organizare evenimente',
              'Terms for attending and organizing events',
            ),
            onTap: _showRulesDialog,
          ),
          _buildMenuTile(
            icon: Icons.report_problem_outlined,
            title: _settings.tr('Raportează o problemă', 'Report a problem'),
            subtitle: _settings.tr(
              'Semnalează un utilizator sau o problemă',
              'Report a user or an application issue',
            ),
            iconColor: Colors.red.shade400,
            onTap: _showReportProblemDialog,
          ),

          const SizedBox(height: 16),
          FacultyButton(
            label: _settings.tr('Deconectare', 'Log out'),
            icon: Icons.logout,
            isOutlined: true,
            onPressed: widget.onLogout,
          ),
        ],
      ),
    );
  }
}