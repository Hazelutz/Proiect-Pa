import 'package:flutter/material.dart';
import '../../config/app_settings.dart';
import '../../theme/faculty_theme.dart';
import '../atoms/atoms.dart';

class LoginPage extends StatefulWidget {
  final void Function(String email, bool isAdmin) onLoginSuccess;

  const LoginPage({super.key, required this.onLoginSuccess});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _authError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitLogin() {
    final s = AppSettings.instance;
    setState(() => _authError = null);
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim().toLowerCase();
    final isStudent = email.endsWith('@student.unitbv.ro');
    final isAdmin = email.endsWith('@unitbv.ro');

    if (!isStudent && !isAdmin) {
      setState(() {
        _authError = s.tr(
          'Acces permis doar cu e-mail instituțional (@student.unitbv.ro sau @unitbv.ro).',
          'Access allowed only with institutional e-mail (@student.unitbv.ro or @unitbv.ro).',
        );
      });
      return;
    }

    widget.onLoginSuccess(email, isAdmin);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppSettings.instance;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? FacultyTheme.darkOrange : FacultyTheme.primaryNavy;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: UnitbvEmblem(size: 84)),
                  const SizedBox(height: 16),
                  Text(
                    s.tr('UNITBV Evenimente', 'UNITBV Events'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.tr(
                      'Universitatea Transilvania din Brașov\nAutentificare cu contul instituțional',
                      'Transilvania University of Brașov\nSign in with your institutional account',
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 28),
                  FacultyInput(
                    controller: _emailController,
                    label: s.tr('E-mail instituțional', 'Institutional e-mail'),
                    hint: 'nume.prenume@student.unitbv.ro',
                    icon: Icons.alternate_email,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? s.tr('Introdu adresa de e-mail.', 'Enter your e-mail address.')
                        : null,
                  ),
                  const SizedBox(height: 14),
                  FacultyInput(
                    controller: _passwordController,
                    label: s.tr('Parolă', 'Password'),
                    hint: '••••••••',
                    icon: Icons.lock_outline,
                    obscureText: true,
                    validator: (v) => (v == null || v.length < 4)
                        ? s.tr('Parola trebuie să aibă minim 4 caractere.', 'Password must be at least 4 characters.')
                        : null,
                  ),
                  if (_authError != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _authError!,
                        style: TextStyle(
                          color: isDark ? Colors.red.shade300 : Colors.red.shade800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FacultyButton(
                    label: s.tr('Intră în cont', 'Sign in'),
                    icon: Icons.login,
                    onPressed: _submitLogin,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}