import 'package:flutter/material.dart';
import '../../theme/faculty_theme.dart';

class ParticipantRow extends StatelessWidget {
  final String studentName;
  final String institutionalEmail;
  final bool isChecked;
  final ValueChanged<bool?>? onToggle;

  const ParticipantRow({
    super.key,
    required this.studentName,
    required this.institutionalEmail,
    required this.isChecked,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? FacultyTheme.darkOrange : FacultyTheme.primaryNavy;

    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      activeColor: accent,
      checkColor: isDark ? const Color(0xFF141414) : Colors.white,
      value: isChecked,
      onChanged: onToggle,
      title: Text(
        studentName,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        institutionalEmail,
        style: const TextStyle(fontSize: 12),
      ),
      secondary: CircleAvatar(
        backgroundColor: accent.withValues(alpha: 0.14),
        child: Text(
          studentName.isNotEmpty ? studentName[0].toUpperCase() : '?',
          style: TextStyle(color: accent, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}