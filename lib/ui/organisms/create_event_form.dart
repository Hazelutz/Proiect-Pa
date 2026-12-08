import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../config/app_settings.dart';
import '../../models/event_item.dart';
import '../../theme/faculty_theme.dart';
import '../atoms/atoms.dart';
import '../molecules/molecules.dart';

class CreateEventForm extends StatefulWidget {
  final void Function(EventItem newEvent) onSubmit;

  const CreateEventForm({super.key, required this.onSubmit});

  @override
  State<CreateEventForm> createState() => _CreateEventFormState();
}

class _CreateEventFormState extends State<CreateEventForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _customCategoryController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _linkController = TextEditingController();
  final _organizerInputController = TextEditingController();
  final _maxParticipantsController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  String _selectedCategory = 'Șah';
  String? _posterBase64;
  String? _selectedFileName;
  final List<String> _organizers = [];

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  final List<String> _categories = [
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

  final Map<String, Map<String, List<String>>> _universityLocations = {
    'Corp A (Colina Universității - Șt. Economice / Mecanică / Tehnologică)': {
      'Parter': ['AP1', 'AP2', 'AP3', 'Amfiteatrul AP'],
      'Etaj 1': ['AI1', 'AI2', 'AI3', 'Amfiteatrul AI'],
      'Etaj 2': ['AII1', 'AII2', 'AII3', 'AII4'],
      'Etaj 3': ['AIII1', 'AIII2', 'AIII3', 'AIII4'],
      'Etaj 4': ['AIV1', 'AIV2', 'AIV3'],
      'Etaj 5': ['AV1', 'AV2', 'AV3'],
      'Etaj 6': ['AVI1', 'AVI2', 'AVI3'],
      'Etaj 7': ['AVII1', 'Centrul de Asistență Redactare Academice', 'Sală Cercetare'],
    },
    'Corp B (Colina Universității)': {
      'Demisol': ['BD1', 'BD2', 'Atelier Mecanic B'],
      'Parter': ['BP1', 'BP2', 'BP3'],
      'Etaj 1': ['BI1', 'BI2', 'BI3', 'BI4'],
      'Etaj 2': ['BII1', 'BII2', 'BII3', 'BII4'],
      'Etaj 3': ['BIII1', 'BIII2', 'BIII3'],
    },
    'Corp C (Colina Universității)': {
      'Demisol': ['CD1', 'CD2', 'Laborator Tehnologic C'],
      'Parter': ['CP1', 'CP2', 'CP3', 'CP4'],
      'Etaj 1': ['CI1', 'CI2', 'CI3', 'CI4'],
      'Etaj 2': ['CII1', 'CII2', 'CII3', 'CII4'],
      'Etaj 3': ['CIII1', 'CIII2', 'CIII3'],
    },
    'Corp D (Colina Universității)': {
      'Demisol': ['DD1', 'DD2', 'Laborator D'],
      'Parter': ['DP1', 'DP2', 'DP3'],
      'Etaj 1': ['DI1', 'DI2', 'DI3', 'DI4'],
      'Etaj 2': ['DII1', 'DII2', 'DII3'],
      'Etaj 3': ['DIII1', 'DIII2', 'DIII3'],
    },
    'Corp F (Colina Universității - Gimnastică & Fitness)': {
      'Parter': ['SG (Sala Gimnastică)', 'SG 1', 'SF (Sala Fitness)'],
    },
    'Corp G (Colina Universității - Laboratoare)': {
      'Parter': ['GP1', 'GP2', 'Atelier G'],
      'Etaj 1': ['GI1', 'GI2', 'GI3'],
      'Etaj 2': ['GII1', 'GII2'],
    },
    'Corp H (Colina Universității - Laboratoare)': {
      'Parter': ['HP1', 'HP2', 'Atelier H'],
      'Etaj 1': ['HI1', 'HI2', 'HI3'],
      'Etaj 2': ['HII1', 'HII2'],
    },
    'Corp I (Colina Universității - Laboratoare)': {
      'Parter': ['IP1', 'IP2', 'Atelier I'],
      'Etaj 1': ['II1', 'II2', 'II3'],
      'Etaj 2': ['III1', 'III2'],
    },
    'Corp L (Colina Universității)': {
      'Demisol': ['LD1', 'LD2', 'Laborator L'],
      'Parter': ['LP1', 'LP2', 'LP3'],
      'Etaj 1': ['LI1', 'LI2', 'LI3', 'LI4'],
      'Etaj 2': ['LII1', 'LII2', 'LII3', 'LII4'],
      'Etaj 3': ['LIII1', 'LIII2', 'LIII3', 'LIII4', 'LIII5'],
    },
    'Corp Q (Colina Universității - Săli de Sport)': {
      'Parter': ['SCol 1 (Sala mică)', 'SCol 2 (Sala mare cu parchet)'],
    },
    'Corp Z (Colina Universității / Muzică)': {
      'Parter': ['Sala Festivă Z', 'ZP1', 'ZP2'],
      'Etaj 1': ['ZI1', 'ZI2', 'ZI3'],
      'Etaj 2': ['ZII1', 'ZII2'],
    },
    'Rectorat (B-dul Eroilor nr. 29)': {
      'Parter': ['Sala de Consiliu', 'Foaier Rectorat'],
      'Etaj 1': ['Sala Senatului', 'Sala Protocol'],
    },
    'Aula Universității / Centrul de Conferințe (B-dul Iuliu Maniu nr. 41A)': {
      'Parter': ['Aula Mare (450 locuri)', 'Foaier Aula'],
      'Etaj 1': [
        'Sala Conferințe 1',
        'Sala Conferințe 2',
        'Sala Conferințe 3',
        'Sala Conferințe 4',
        'Sala Conferințe 5',
        'Sala Conferințe 6',
        'Sala Conferințe 7',
        'Sala Conferințe 8',
      ],
    },
    'Corp J (Str. Turnului nr. 5 - Medicină / Kinetoterapie)': {
      'Parter': ['JP1', 'JP2', 'LKT (Laborator Kinetoterapie)'],
      'Etaj 1': ['JI1', 'JI2', 'JI3'],
      'Etaj 2': ['JII1', 'JII2'],
    },
    'Corp K (Str. Nicolae Bălcescu nr. 56 - Medicină)': {
      'Parter': ['KP1', 'KP2', 'KP3', 'KP6'],
      'Etaj 1': ['KI1', 'KI2', 'KI3', 'KI4'],
      'Etaj 2': ['KII1', 'KII2', 'KII3'],
    },
    'Corp N (Str. Politehnicii nr. 1 - IESC / Electrică & Calculatoare)': {
      'Parter': ['NP1', 'NP2', 'NP3', 'Amfiteatrul NP'],
      'Etaj 1': ['NI1', 'NI2', 'NI3', 'NI4', 'NI5'],
      'Etaj 2': ['NII1', 'NII2', 'NII3', 'NII4', 'NII5'],
      'Etaj 3': ['NIII1', 'NIII2', 'NIII3', 'NIII4'],
    },
    'Corp P (B-dul Iuliu Maniu nr. 50 - Matematică și Informatică)': {
      'Demisol': ['PD1', 'PD2'],
      'Parter': ['PP1', 'PP2', 'PP3', 'Amfiteatrul PP'],
      'Etaj 1': ['PI1', 'PI2', 'PI3', 'PI4'],
      'Etaj 2': ['PII0', 'PII1', 'PII2', 'PII3'],
      'Etaj 3': ['PIII1', 'PIII2'],
    },
    'Corp R (Str. Castelului nr. 148 - Design de Produs / Șt. Materialelor)': {
      'Parter': ['RP1', 'RP2', 'Atelier Design R'],
      'Etaj 1': ['RI1', 'RI2', 'RI3'],
      'Etaj 2': ['RII1', 'RII2', 'RII3'],
      'Etaj 3': ['RIII1', 'RIII2'],
    },
    'Corp S (Șirul Ludwig van Beethoven nr. 1 - Construcții / Silvicultură)': {
      'Demisol': ['SD1', 'Laborator Rezistența Materialelor'],
      'Parter': ['SP1', 'SP2', 'Amfiteatrul SP'],
      'Etaj 1': ['SI1', 'SI2', 'SI3'],
      'Etaj 2': ['SII1', 'SII2', 'Sală Proiectare'],
      'Etaj 3': ['SIII1', 'SIII2'],
    },
    'Corp T (B-dul Eroilor nr. 25 - Litere / Sociologie)': {
      'Demisol': ['TD1', 'TD2'],
      'Parter': ['TP1', 'TP2', 'TP14 (Centrul de Scriere Academică)'],
      'Etaj 1': ['TI1', 'TI2', 'TI3', 'TI4'],
      'Etaj 2': ['TII1', 'TII2', 'TII7 (Lab. Multimedia)'],
      'Mansardă': ['TM1', 'TM2'],
    },
    'Corp V (Str. Mihai Viteazu nr. 5 - Institutul Confucius)': {
      'Demisol': ['VD1', 'VD2'],
      'Parter': ['VP1', 'VP2', 'Institutul Confucius'],
      'Etaj 1': ['VI1', 'VI2', 'VI3'],
      'Etaj 2': ['VII1', 'VII2', 'VII3'],
      'Etaj 3': ['VIII1', 'VIII2', 'VIII3'],
      'Etaj 4': ['VIV1', 'VIV2', 'VIV3', 'VIV4', 'VIV5', 'VIV6', 'VIV7', 'VIV8'],
    },
    'Corp W (Str. Universității nr. 36)': {
      'Parter': ['WP1', 'WP2'],
      'Etaj 1': ['WI1', 'WI2'],
      'Etaj 2': ['WII1', 'WII2'],
    },
  };

  late String _selectedBuilding;
  late String _selectedFloor;
  late String _selectedRoom;

  @override
  void initState() {
    super.initState();
    _selectedBuilding = _universityLocations.keys.first;
    _selectedFloor = _universityLocations[_selectedBuilding]!.keys.first;
    _selectedRoom = _universityLocations[_selectedBuilding]![_selectedFloor]!.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _customCategoryController.dispose();
    _descriptionController.dispose();
    _linkController.dispose();
    _organizerInputController.dispose();
    _maxParticipantsController.dispose();
    super.dispose();
  }

  IconData _iconForCategory(String category) {
    switch (category) {
      case 'Șah':
        return Icons.extension;
      case 'Boardgames':
        return Icons.casino;
      case 'Workshop':
        return Icons.code;
      case 'Conferințe':
        return Icons.mic;
      case 'Turnee':
        return Icons.emoji_events;
      case 'Sport':
        return Icons.sports_soccer;
      case 'Petreceri':
        return Icons.celebration;
      case 'Voluntariat':
        return Icons.volunteer_activism;
      case 'Cultură & Artă':
        return Icons.palette;
      default:
        return Icons.event;
    }
  }

  void _addOrganizer() {
    final value = _organizerInputController.text.trim();
    if (value.isEmpty) return;
    if (!_organizers.contains(value)) {
      setState(() {
        _organizers.add(value);
      });
    }
    _organizerInputController.clear();
  }

  Future<void> _pickPosterImage() async {
    final s = AppSettings.instance;
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 900,
      maxHeight: 900,
      imageQuality: 70,
    );

    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    if (bytes.length > 700 * 1024) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            s.tr(
              'Imaginea este prea mare. Alege o poză mai mică.',
              'Image is too large. Please choose a smaller photo.',
            ),
          ),
        ),
      );
      return;
    }

    setState(() {
      _posterBase64 = base64Encode(bytes);
      _selectedFileName = picked.name;
    });
  }

  Future<void> _pickDateAndTime() async {
    final s = AppSettings.instance;
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: DateTime(now.year + 2),
      helpText: s.tr('Selectează ziua, luna și anul', 'Select day, month and year'),
    );

    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 18, minute: 0),
      helpText: s.tr('Selectează ora evenimentului', 'Select event time'),
    );

    if (pickedTime == null || !mounted) return;

    setState(() {
      _selectedDate = pickedDate;
      _selectedTime = pickedTime;
    });
  }

  String _formatDateTime() {
    final s = AppSettings.instance;
    if (_selectedDate == null || _selectedTime == null) {
      return s.tr('Alege data și ora', 'Pick date & time');
    }
    const months = [
      'Ian',
      'Feb',
      'Mar',
      'Apr',
      'Mai',
      'Iun',
      'Iul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final d = _selectedDate!;
    final t = _selectedTime!;
    final hourStr = t.hour.toString().padLeft(2, '0');
    final minStr = t.minute.toString().padLeft(2, '0');
    return '${d.day} ${months[d.month - 1]} ${d.year} • $hourStr:$minStr';
  }

  void _handleSubmit() {
    final s = AppSettings.instance;
    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            s.tr(
              'Te rog să selectezi data și ora evenimentului.',
              'Please select the event date and time.',
            ),
          ),
        ),
      );
      return;
    }

    final pendingOrg = _organizerInputController.text.trim();
    if (pendingOrg.isNotEmpty && !_organizers.contains(pendingOrg)) {
      _organizers.add(pendingOrg);
    }

    if (_formKey.currentState!.validate()) {
      final formattedLocation = '$_selectedBuilding, $_selectedFloor, $_selectedRoom';
      final finalCategory = _selectedCategory == 'Altele'
          ? _customCategoryController.text.trim()
          : _selectedCategory;

      final newEvent = EventItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        category: finalCategory,
        date: _formatDateTime(),
        location: formattedLocation,
        description: _descriptionController.text.trim(),
        eventLink: _linkController.text.trim(),
        organizers: List<String>.from(_organizers),
        maxParticipants: int.parse(_maxParticipantsController.text.trim()),
        coverIcon: _iconForCategory(finalCategory),
        posterBase64: _posterBase64,
        status: 'pending',
      );

      widget.onSubmit(newEvent);

      _titleController.clear();
      _customCategoryController.clear();
      _descriptionController.clear();
      _linkController.clear();
      _organizerInputController.clear();
      _maxParticipantsController.clear();
      setState(() {
        _selectedCategory = 'Șah';
        _selectedDate = null;
        _selectedTime = null;
        _posterBase64 = null;
        _selectedFileName = null;
        _organizers.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppSettings.instance;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? FacultyTheme.darkOrange : FacultyTheme.primaryNavy;
    final availableFloors = _universityLocations[_selectedBuilding]!.keys.toList();
    final availableRooms = _universityLocations[_selectedBuilding]![_selectedFloor]!;
    final hasPhoto = _posterBase64 != null;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(title: s.tr('Propune un eveniment nou', 'Propose a new event')),
          FacultyInput(
            controller: _titleController,
            label: s.tr('Titlul evenimentului', 'Event title'),
            hint: s.tr('Ex: Seară de Boardgames & Șah', 'Ex: Boardgames & Chess Night'),
            icon: Icons.title,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? s.tr('Introdu titlul evenimentului.', 'Enter the event title.')
                : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _selectedCategory,
            decoration: InputDecoration(
              labelText: s.tr('Categorie', 'Category'),
              prefixIcon: const Icon(Icons.category_outlined),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            items: _categories
                .map(
                  (cat) => DropdownMenuItem(
                    value: cat,
                    child: Text(s.translateCategory(cat)),
                  ),
                )
                .toList(),
            onChanged: (val) {
              if (val != null) setState(() => _selectedCategory = val);
            },
          ),
          if (_selectedCategory == 'Altele') ...[
            const SizedBox(height: 12),
            FacultyInput(
              controller: _customCategoryController,
              label: s.tr('Specifică categoria', 'Specify category'),
              hint: s.tr(
                'Ex: Seară de film, Hackathon, Club de lectură...',
                'Ex: Movie night, Hackathon, Book club...',
              ),
              icon: Icons.edit_outlined,
              validator: (v) => (_selectedCategory == 'Altele' && (v == null || v.trim().isEmpty))
                  ? s.tr('Te rog să introduci numele categoriei.', 'Please enter a category name.')
                  : null,
            ),
          ],
          const SizedBox(height: 12),
          InkWell(
            onTap: _pickDateAndTime,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: s.tr('Data și ora', 'Date & time'),
                prefixIcon: const Icon(Icons.calendar_today_outlined),
                suffixIcon: const Icon(Icons.access_time),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                _formatDateTime(),
                style: TextStyle(
                  fontSize: 15,
                  color: _selectedDate == null
                      ? Colors.grey.shade500
                      : (isDark ? Colors.white : Colors.black87),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          FacultyInput(
            controller: _maxParticipantsController,
            label: s.tr('Max. participanți (1 - 100)', 'Max. participants (1 - 100)'),
            hint: s.tr('Ex: 30 (maxim 100)', 'Ex: 30 (max 100)'),
            icon: Icons.people_outline,
            validator: (v) {
              final n = int.tryParse((v ?? '').trim());
              if (n == null || n < 1) {
                return s.tr('Introdu un număr valid (minim 1).', 'Enter a valid number (min 1).');
              }
              if (n > 100) {
                return s.tr(
                  'Numărul maxim permis este 100 de participanți.',
                  'Maximum allowed is 100 participants.',
                );
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _selectedBuilding,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: s.tr('Corp universitar', 'University building'),
              prefixIcon: const Icon(Icons.apartment_outlined),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            items: _universityLocations.keys
                .map(
                  (building) => DropdownMenuItem(
                    value: building,
                    child: Text(building, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (val) {
              if (val != null) {
                setState(() {
                  _selectedBuilding = val;
                  _selectedFloor = _universityLocations[_selectedBuilding]!.keys.first;
                  _selectedRoom =
                      _universityLocations[_selectedBuilding]![_selectedFloor]!.first;
                });
              }
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedFloor,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: s.tr('Etaj', 'Floor'),
                    prefixIcon: const Icon(Icons.layers_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: availableFloors
                      .map((floor) => DropdownMenuItem(value: floor, child: Text(floor)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedFloor = val;
                        _selectedRoom =
                            _universityLocations[_selectedBuilding]![_selectedFloor]!.first;
                      });
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedRoom,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: s.tr('Sală', 'Room'),
                    prefixIcon: const Icon(Icons.meeting_room_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: availableRooms
                      .map(
                        (room) => DropdownMenuItem(
                          value: room,
                          child: Text(room, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedRoom = val);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _descriptionController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: s.tr('Descrierea evenimentului', 'Event description'),
              hintText: s.tr(
                'Detalii despre program, reguli, premii sau ce trebuie să aducă participanții...',
                'Details about schedule, rules, prizes, or what participants should bring...',
              ),
              prefixIcon: const Padding(
                padding: EdgeInsets.only(bottom: 40),
                child: Icon(Icons.description_outlined),
              ),
              alignLabelWithHint: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? s.tr('Adaugă o scurtă descriere a evenimentului.', 'Add a short event description.')
                : null,
          ),
          const SizedBox(height: 16),

          // Secțiune Link & Organizatori
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? FacultyTheme.darkCard : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? FacultyTheme.darkBorder : Colors.grey.shade300,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.group_add_outlined, size: 18, color: accent),
                    const SizedBox(width: 8),
                    Text(
                      s.tr('Link și organizatori (opțional)', 'Link & organizers (optional)'),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _linkController,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    labelText: s.tr(
                      'Link util (formular, grup, regulament)',
                      'Useful link (form, group, rules)',
                    ),
                    hintText: 'https://...',
                    prefixIcon: const Icon(Icons.link),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _organizerInputController,
                        onSubmitted: (_) => _addOrganizer(),
                        decoration: InputDecoration(
                          labelText: s.tr('Adaugă organizator', 'Add organizer'),
                          hintText: s.tr('Nume sau e-mail UNITBV', 'Name or UNITBV e-mail'),
                          prefixIcon: const Icon(Icons.person_add_alt_1_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: isDark ? const Color(0xFF141414) : Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _addOrganizer,
                      child: const Icon(Icons.add),
                    ),
                  ],
                ),
                if (_organizers.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _organizers
                        .map(
                          (org) => Chip(
                            label: Text(org, style: const TextStyle(fontSize: 12)),
                            backgroundColor: accent.withValues(alpha: 0.14),
                            deleteIcon: const Icon(Icons.close, size: 16),
                            onDeleted: () {
                              setState(() => _organizers.remove(org));
                            },
                          ),
                        )
                        .toList(),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 12),
          PhotoUploadBox(
            title: hasPhoto
                ? s.tr(
                    'Afiș selectat: ${_selectedFileName ?? 'imagine.jpg'}',
                    'Selected poster: ${_selectedFileName ?? 'image.jpg'}',
                  )
                : s.tr('Încarcă afișul evenimentului', 'Upload event poster'),
            subtitle: hasPhoto
                ? s.tr('Apasă din nou pentru a alege altă imagine', 'Tap again to choose another image')
                : s.tr('Format JPG sau PNG (opțional)', 'JPG or PNG format (optional)'),
            icon: hasPhoto ? Icons.check_circle_outline : Icons.add_photo_alternate_outlined,
            onTap: _pickPosterImage,
          ),
          if (hasPhoto) ...[
            const SizedBox(height: 10),
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    base64Decode(_posterBase64!),
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.black54,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.close, size: 18, color: Colors.white),
                      onPressed: () => setState(() {
                        _posterBase64 = null;
                        _selectedFileName = null;
                      }),
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          FacultyButton(
            label: s.tr('Trimite cererea spre aprobare', 'Submit event for approval'),
            icon: Icons.send,
            onPressed: _handleSubmit,
          ),
        ],
      ),
    );
  }
}