import 'package:flutter/material.dart';
import '../../theme/faculty_theme.dart';

class CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark ? FacultyTheme.darkOrange : FacultyTheme.primaryNavy;
    final inactiveBg = isDark ? FacultyTheme.darkCard : Colors.white;
    final inactiveBorder = isDark ? FacultyTheme.darkBorder : Colors.grey.shade300;
    final inactiveText = isDark ? const Color(0xFFD1D5DB) : Colors.black87;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: activeColor,
      backgroundColor: inactiveBg,
      checkmarkColor: isDark ? const Color(0xFF141414) : Colors.white,
      labelStyle: TextStyle(
        color: isSelected
            ? (isDark ? const Color(0xFF141414) : Colors.white)
            : inactiveText,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
      ),
      side: BorderSide(
        color: isSelected ? activeColor : inactiveBorder,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}