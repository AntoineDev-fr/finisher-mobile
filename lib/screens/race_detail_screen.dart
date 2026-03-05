import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/race_service.dart';
import '../models/race.dart';
import '../widgets/app_loader.dart';
import '../widgets/app_error.dart';
import '../theme/app_theme.dart';

class RaceDetailScreen extends StatelessWidget {
  final int raceId;

  const RaceDetailScreen({super.key, required this.raceId});

  @override
  Widget build(BuildContext context) {
    final raceService = context.read<RaceService>();

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(title: const Text('Détail de la course')),
      body: FutureBuilder<Race>(
        future: raceService.getRace(raceId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const AppLoader(message: 'Chargement...');
          }
          if (snapshot.hasError) {
            return AppError(message: snapshot.error.toString());
          }

          final race = snapshot.data!;
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero image
                SizedBox(
                  height: 240,
                  width: double.infinity,
                  child: race.photoUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: race.photoUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: AppTheme.border,
                            child: const Center(
                              child: CircularProgressIndicator(color: AppTheme.primary),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: AppTheme.border,
                            child: const Center(
                              child: Icon(Icons.image_not_supported, color: AppTheme.textMuted, size: 40),
                            ),
                          ),
                        )
                      : Container(
                          color: AppTheme.border,
                          child: const Center(
                            child: Icon(Icons.photo, color: AppTheme.textMuted, size: 40),
                          ),
                        ),
                ),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        race.nom.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.navy,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 48,
                        height: 3,
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Description card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.cardSurface,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          race.description,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.textPrimary,
                            height: 1.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Info section
                      const Text(
                        'INFORMATIONS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.cardSurface,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _infoRow(Icons.calendar_today_outlined, 'Date', race.dateEvent, isFirst: true),
                            _divider(),
                            _infoRow(Icons.euro_outlined, 'Prix', '${race.prix} €'),
                            _divider(),
                            _infoRow(Icons.location_on_outlined, 'Latitude', race.latitude.toString()),
                            _divider(),
                            _infoRow(Icons.location_on_outlined, 'Longitude', race.longitude.toString()),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Contact section
                      const Text(
                        'CONTACT',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.cardSurface,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _infoRow(Icons.person_outline, 'Nom', race.contactNom, isFirst: true),
                            _divider(),
                            _infoRow(Icons.email_outlined, 'Email', race.contactEmail, isLast: true),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _divider() => const Divider(height: 1, thickness: 1, color: AppTheme.border, indent: 48);

  Widget _infoRow(
    IconData icon,
    String label,
    String value, {
    bool isFirst = false,
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, isFirst ? 12 : 10, 16, isLast ? 12 : 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppTheme.primary),
          const SizedBox(width: 12),
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
