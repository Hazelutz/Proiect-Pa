import 'package:flutter/material.dart';
import '../../config/app_settings.dart';
import '../../theme/faculty_theme.dart';
import '../atoms/atoms.dart';

class AccountDisciplineCard extends StatelessWidget {
  final int strikesCount;

  const AccountDisciplineCard({super.key, required this.strikesCount});

  @override
  Widget build(BuildContext context) {
    final s = AppSettings.instance;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSuspended = strikesCount >= 3;
    final statusColor = isSuspended
        ? Colors.red.shade600
        : (strikesCount > 0 ? FacultyTheme.darkOrange : Colors.green.shade600);

    return Card(
      elevation: 0,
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  s.tr('Status conduită cont', 'Account conduct status'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                StatusBadge(
                  text: s.tr('$strikesCount / 3 abateri', '$strikesCount / 3 strikes'),
                  color: statusColor,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              isSuspended
                  ? s.tr(
                      'Contul tău este suspendat temporar din cauza acumulării a 3 abateri.',
                      'Your account is temporarily suspended due to accumulating 3 strikes.',
                    )
                  : s.tr(
                      'Participă la evenimentele la care te înscrii și respectă regulamentul. La 3 abateri contul se suspendă.',
                      'Attend the events you register for and follow the rules. 3 strikes lead to account suspension.',
                    ),
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}