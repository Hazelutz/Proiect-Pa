import 'package:flutter/material.dart';
import '../../config/app_settings.dart';
import '../../models/app_notification.dart';
import '../../theme/faculty_theme.dart';
import '../atoms/atoms.dart';
import '../organisms/organisms.dart';

class AdminReportsPage extends StatelessWidget {
  final List<ReportItem> reports;
  final Map<String, int> userStrikes;
  final void Function(ReportItem report) onApproveStrike;
  final void Function(ReportItem report) onDismissReport;

  const AdminReportsPage({
    super.key,
    required this.reports,
    required this.userStrikes,
    required this.onApproveStrike,
    required this.onDismissReport,
  });

  @override
  Widget build(BuildContext context) {
    final s = AppSettings.instance;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pendingReports = reports.where((r) => r.isPending).toList();
    final resolvedReports = reports.where((r) => !r.isPending).toList();

    return Scaffold(
      appBar: FacultyAppBar(
        title: s.tr('Rapoarte și Abateri', 'Reports & Strikes'),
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
                      s.tr('Rapoarte de analizat', 'Reports to review'),
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.tr(
                        '${pendingReports.length} sesizări în așteptare',
                        '${pendingReports.length} pending reports',
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const Icon(
                  Icons.gavel_outlined,
                  color: FacultyTheme.darkOrange,
                  size: 32,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionTitle(
            title: s.tr(
              'Sesizări în așteptare (${pendingReports.length})',
              'Pending reports (${pendingReports.length})',
            ),
          ),
          if (pendingReports.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                s.tr(
                  'Nu există rapoarte noi de verificat.',
                  'No new reports to review.',
                ),
              ),
            )
          else
            ...pendingReports.map((report) {
              final hasTargetUser = report.reportedEmail.isNotEmpty;
              final currentStrikes =
                  hasTargetUser ? (userStrikes[report.reportedEmail] ?? 0) : 0;

              return Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: isDark ? FacultyTheme.darkBorder : Colors.grey.shade300,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          StatusBadge(
                            text: report.category,
                            color: hasTargetUser
                                ? Colors.red.shade600
                                : FacultyTheme.darkOrange,
                          ),
                          if (hasTargetUser)
                            Text(
                              s.tr(
                                'Abateri actuale: $currentStrikes/3',
                                'Current strikes: $currentStrikes/3',
                              ),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (hasTargetUser) ...[
                        Text(
                          s.tr(
                            'Utilizator raportat: ${report.reportedEmail}',
                            'Reported user: ${report.reportedEmail}',
                          ),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 2),
                      ],
                      Text(
                        s.tr(
                          'Raportat de: ${report.reporterEmail}',
                          'Reported by: ${report.reporterEmail}',
                        ),
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isDark ? FacultyTheme.darkSurface : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          report.description,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (hasTargetUser)
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.shade700,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () => onApproveStrike(report),
                                icon: const Icon(Icons.warning_amber_rounded, size: 18),
                                label: Text(s.tr('Acordă abatere (+1)', 'Issue strike (+1)')),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => onDismissReport(report),
                                icon: const Icon(Icons.close, size: 18),
                                label: Text(s.tr('Respinge', 'Dismiss')),
                              ),
                            ),
                          ],
                        )
                      else
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: FacultyTheme.darkOrange,
                              foregroundColor: const Color(0xFF141414),
                            ),
                            onPressed: () => onDismissReport(report),
                            icon: const Icon(Icons.check_circle_outline, size: 18),
                            label: Text(
                              s.tr(
                                'Marchează ca rezolvată',
                                'Mark as resolved',
                              ),
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
          if (resolvedReports.isNotEmpty) ...[
            const SizedBox(height: 20),
            SectionTitle(
              title: s.tr(
                'Istoric sesizări (${resolvedReports.length})',
                'Reports history (${resolvedReports.length})',
              ),
            ),
            ...resolvedReports.map((report) {
              final gaveStrike = report.status == 'strike_given';
              final hasTargetUser = report.reportedEmail.isNotEmpty;
              return Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(
                    hasTargetUser ? report.reportedEmail : report.category,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    hasTargetUser ? report.category : report.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: StatusBadge(
                    text: gaveStrike
                        ? s.tr('Abatere acordată', 'Strike issued')
                        : (hasTargetUser
                            ? s.tr('Respins', 'Dismissed')
                            : s.tr('Rezolvată', 'Resolved')),
                    color: gaveStrike ? Colors.red.shade600 : Colors.green.shade600,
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