import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/races_provider.dart';
import '../state/auth_provider.dart';
import '../widgets/race_card.dart';
import '../widgets/app_loader.dart';
import '../widgets/app_error.dart';
import '../theme/app_theme.dart';
import 'race_detail_screen.dart';
import 'race_create_screen.dart';
import 'login_screen.dart';

class RacesListScreen extends StatefulWidget {
  final bool isAdmin;

  const RacesListScreen({super.key, this.isAdmin = false});

  @override
  State<RacesListScreen> createState() => _RacesListScreenState();
}

class _RacesListScreenState extends State<RacesListScreen> {
  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    final racesProvider = context.read<RacesProvider>();
    if (racesProvider.races.isEmpty) {
      racesProvider.refresh();
    }
    _controller.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_controller.hasClients) return;
    final max = _controller.position.maxScrollExtent;
    final current = _controller.position.pixels;
    if (max == 0) return;
    if (current / max >= 0.8) {
      context.read<RacesProvider>().loadMore();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openCreate() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      if (!mounted || !auth.isAuthenticated) return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RaceCreateScreen()),
    );
    if (mounted) {
      context.read<RacesProvider>().refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: Text(widget.isAdmin ? 'Admin — Courses' : 'Courses'),
        actions: [
          if (widget.isAdmin)
            Consumer<AuthProvider>(
              builder: (context, auth, _) {
                return TextButton.icon(
                  onPressed: () => auth.logout(),
                  icon: const Icon(Icons.logout, size: 18, color: Colors.white),
                  label: const Text(
                    'Déconnexion',
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                );
              },
            ),
        ],
      ),
      floatingActionButton: widget.isAdmin
          ? FloatingActionButton.extended(
              onPressed: _openCreate,
              icon: const Icon(Icons.add),
              label: const Text(
                'Nouvelle course',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            )
          : null,
      body: Consumer<RacesProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.races.isEmpty) {
            return const AppLoader(message: 'Chargement des courses...');
          }

          if (provider.error != null && provider.races.isEmpty) {
            return AppError(
              message: provider.error!,
              onRetry: provider.refresh,
            );
          }

          return RefreshIndicator(
            color: AppTheme.primary,
            onRefresh: provider.refresh,
            child: ListView.builder(
              controller: _controller,
              padding: const EdgeInsets.only(top: 8, bottom: 80),
              itemCount: provider.races.length + 1,
              itemBuilder: (context, index) {
                if (index < provider.races.length) {
                  final race = provider.races[index];
                  return RaceCard(
                    race: race,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RaceDetailScreen(raceId: race.id),
                      ),
                    ),
                  );
                }

                if (provider.isLoadingMore) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: CircularProgressIndicator(color: AppTheme.primary),
                    ),
                  );
                }

                if (!provider.hasMore) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: Text(
                        'Aucune autre course.',
                        style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                      ),
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          );
        },
      ),
    );
  }
}
