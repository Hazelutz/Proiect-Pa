import 'package:flutter/material.dart';

class ParticipantEntry {
  final String name;
  final String email;
  bool isPresent;

  ParticipantEntry({
    required this.name,
    required this.email,
    this.isPresent = false,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'isPresent': isPresent,
      };

  factory ParticipantEntry.fromMap(Map<String, dynamic> map) {
    return ParticipantEntry(
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      isPresent: map['isPresent'] ?? false,
    );
  }
}

class EventItem {
  final String id;
  final String title;
  final String category;
  final String date;
  final String location;
  final String description;
  final String eventLink;
  final List<String> organizers;
  final int maxParticipants;
  int currentParticipants;
  final IconData coverIcon;
  final String? posterBase64;
  final String creatorEmail;
  String status;
  bool isCompleted;
  bool isJoined;
  final List<ParticipantEntry> participants;

  EventItem({
    required this.id,
    required this.title,
    required this.category,
    required this.date,
    required this.location,
    this.description = '',
    this.eventLink = '',
    List<String>? organizers,
    required this.maxParticipants,
    this.currentParticipants = 0,
    required this.coverIcon,
    this.posterBase64,
    this.creatorEmail = '',
    this.status = 'pending',
    this.isCompleted = false,
    this.isJoined = false,
    List<ParticipantEntry>? participants,
  })  : organizers = organizers ?? [],
        participants = participants ?? [];

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';

  static IconData _iconForCategory(String cat) {
    switch (cat) {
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

  Map<String, dynamic> toMap() => {
        'title': title,
        'category': category,
        'date': date,
        'location': location,
        'description': description,
        'eventLink': eventLink,
        'organizers': organizers,
        'maxParticipants': maxParticipants,
        'currentParticipants': participants.length,
        'posterBase64': posterBase64,
        'creatorEmail': creatorEmail,
        'status': status,
        'isCompleted': isCompleted,
        'participants': participants.map((p) => p.toMap()).toList(),
      };

  factory EventItem.fromFirestore(
      String docId, Map<String, dynamic> map, String currentUserEmail) {
    final rawList = (map['participants'] as List<dynamic>?) ?? [];
    final parsedParticipants = rawList
        .map((item) => ParticipantEntry.fromMap(Map<String, dynamic>.from(item)))
        .toList();

    final rawOrganizers = (map['organizers'] as List<dynamic>?) ?? [];
    final parsedOrganizers = rawOrganizers.map((e) => e.toString()).toList();

    final joined = parsedParticipants.any((p) => p.email == currentUserEmail);

    return EventItem(
      id: docId,
      title: map['title'] ?? '',
      category: map['category'] ?? 'Altele',
      date: map['date'] ?? '',
      location: map['location'] ?? '',
      description: map['description'] ?? '',
      eventLink: map['eventLink'] ?? '',
      organizers: parsedOrganizers,
      maxParticipants: map['maxParticipants'] ?? 100,
      currentParticipants: parsedParticipants.length,
      coverIcon: _iconForCategory(map['category'] ?? ''),
      posterBase64: map['posterBase64'],
      creatorEmail: map['creatorEmail'] ?? '',
      status: map['status'] ?? 'pending',
      isCompleted: map['isCompleted'] ?? false,
      isJoined: joined,
      participants: parsedParticipants,
    );
  }
}