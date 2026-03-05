import 'dart:convert';
import '../models/race.dart';
import '../services/api_client.dart';

class RaceService {
  final ApiClient apiClient;

  RaceService(this.apiClient);

  Future<RacePage> getRaces({required int page, required int limit}) async {
    final res = await apiClient.get('/api/races', query: {
      'page': page.toString(),
      'limit': limit.toString(),
    });

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final list = (data['data'] as List<dynamic>? ?? [])
          .map((e) => Race.fromJson(e as Map<String, dynamic>))
          .toList();

      return RacePage(
        races: list,
        page: (data['page'] ?? page) as int,
        limit: (data['limit'] ?? limit) as int,
        hasMore: (data['hasMore'] ?? false) as bool,
        total: (data['total'] ?? 0) as int,
      );
    }

    throw ApiException('Failed to load races (${res.statusCode}).', statusCode: res.statusCode);
  }

  Future<Race> getRace(int id) async {
    final res = await apiClient.get('/api/races/$id');

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return Race.fromJson(data);
    }

    throw ApiException('Race not found (${res.statusCode}).', statusCode: res.statusCode);
  }

  Future<Race> createRace({
    required String nom,
    required String description,
    required String dateEvent,
    required int prix,
    required double latitude,
    required double longitude,
    required String contactNom,
    required String contactEmail,
    required String photoPath,
  }) async {
    final fields = <String, String>{
      'nom': nom,
      'description': description,
      'date_event': dateEvent,
      'prix': prix.toString(),
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'contact_nom': contactNom,
      'contact_email': contactEmail,
    };

    final res = await apiClient.multipart(
      '/api/races',
      fields: fields,
      fileField: 'photo',
      filePath: photoPath,
    );

    final body = await res.stream.bytesToString();
    if (res.statusCode == 201) {
      final data = jsonDecode(body) as Map<String, dynamic>;
      return Race.fromJson(data);
    }

    throw ApiException('Create failed (${res.statusCode}).', statusCode: res.statusCode);
  }
}
