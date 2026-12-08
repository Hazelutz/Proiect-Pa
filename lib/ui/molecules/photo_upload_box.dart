import 'package:flutter/material.dart';
import '../../config/app_settings.dart';
import '../../theme/faculty_theme.dart';

class PhotoUploadBox extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const PhotoUploadBox({
    super.key,
    this.title,
    this.subtitle,
    this.icon = Icons.add_photo_alternate_outlined,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final s = AppSettings.instance;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? FacultyTheme.darkOrange : FacultyTheme.primaryNavy;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? FacultyTheme.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? FacultyTheme.darkBorder : Colors.grey.shade400,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 36, color: accent),
            const SizedBox(height: 8),
            Text(
              title ?? s.tr('Încarcă afișul evenimentului', 'Upload event poster'),
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w600, color: accent),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle ?? s.tr('Format JPG sau PNG (opțional)', 'JPG or PNG format (optional)'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}