import '../config/api_config.dart';

class Race {
  final int id;
  final String nom;
  final String description;
  final String dateEvent;
  final int prix;
  final double latitude;
  final double longitude;
  final String contactNom;
  final String contactEmail;
  final String photoUrl;
  final String createdAt;
  final String updatedAt;

  Race({
    required this.id,
    required this.nom,
    required this.description,
    required this.dateEvent,
    required this.prix,
    required this.latitude,
    required this.longitude,
    required this.contactNom,
    required this.contactEmail,
    required this.photoUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Race.fromJson(Map<String, dynamic> json) {
    final rawPhoto = (json['photo_url'] ?? '') as String;
    return Race(
      id: (json['id'] ?? 0) as int,
      nom: (json['nom'] ?? '') as String,
      description: (json['description'] ?? '') as String,
      dateEvent: (json['date_event'] ?? '') as String,
      prix: (json['prix'] ?? 0) as int,
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
      contactNom: (json['contact_nom'] ?? '') as String,
      contactEmail: (json['contact_email'] ?? '') as String,
      photoUrl: _normalizePhotoUrl(rawPhoto),
      createdAt: (json['created_at'] ?? '') as String,
      updatedAt: (json['updated_at'] ?? '') as String,
    );
  }

  static String _normalizePhotoUrl(String raw) {
    if (raw.isEmpty) return '';

    // If API returned a relative path, prefix with baseUrl.
    if (raw.startsWith('/')) {
      return '${ApiConfig.baseUrl}${raw}';
    }
    if (raw.startsWith('uploads/')) {
      return '${ApiConfig.baseUrl}/$raw';
    }

    // If API returned localhost in container, rewrite to mobile baseUrl.
    try {
      final uri = Uri.parse(raw);
      if (uri.host == 'localhost' ||
          uri.host == '127.0.0.1' ||
          uri.host == '0.0.0.0') {
        final path = uri.path;
        return '${ApiConfig.baseUrl}$path';
      }
    } catch (_) {}

    return raw;
  }
}

class RacePage {
  final List<Race> races;
  final int page;
  final int limit;
  final bool hasMore;
  final int total;

  RacePage({
    required this.races,
    required this.page,
    required this.limit,
    required this.hasMore,
    required this.total,
  });
}
