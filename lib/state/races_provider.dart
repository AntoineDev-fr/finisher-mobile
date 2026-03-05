import 'package:flutter/foundation.dart';
import '../models/race.dart';
import '../services/race_service.dart';

class RacesProvider extends ChangeNotifier {
  final RaceService raceService;

  List<Race> _races = [];
  int _page = 1;
  final int _limit = 20;
  bool _hasMore = true;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;

  RacesProvider({required this.raceService});

  List<Race> get races => _races;
  bool get hasMore => _hasMore;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;

  Future<void> refresh() async {
    _page = 1;
    _hasMore = true;
    _races = [];
    _error = null;
    await _loadPage(initial: true);
  }

  Future<void> loadMore() async {
    if (!_hasMore || _isLoadingMore || _isLoading) return;
    _isLoadingMore = true;
    notifyListeners();
    await _loadPage(initial: false);
    _isLoadingMore = false;
    notifyListeners();
  }

  Future<void> _loadPage({required bool initial}) async {
    if (initial) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      final pageData = await raceService.getRaces(page: _page, limit: _limit);
      if (initial) {
        _races = pageData.races;
      } else {
        _races.addAll(pageData.races);
      }
      _hasMore = pageData.hasMore;
      _page = _page + 1;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      if (initial) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void reset() {
    _races = [];
    _page = 1;
    _hasMore = true;
    _isLoading = false;
    _isLoadingMore = false;
    _error = null;
    notifyListeners();
  }
}
