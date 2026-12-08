class AppRoles {
  /// Lista prestabilită de creatori ai aplicației (singurii care văd problemele tehnice)
  static const List<String> creatorEmails = [
    'catrinel.burlacu@student.unitbv.ro',
    'andrei.popescu@unitbv.ro',
    'elena.ionescu@unitbv.ro',
    'mihai.dumitrescu@unitbv.ro',
  ];

  static bool isCreator(String email) {
    return creatorEmails.contains(email.trim().toLowerCase());
  }

  /// Un utilizator are panou de administrare dacă este profesor (@unitbv.ro) SAU unul dintre creatori
  static bool hasAdminPanel(String email) {
    final normalized = email.trim().toLowerCase();
    return isCreator(normalized) || normalized.endsWith('@unitbv.ro');
  }
}