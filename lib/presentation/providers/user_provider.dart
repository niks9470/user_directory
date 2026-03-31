import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../states/user_state.dart';

class UserProvider extends ChangeNotifier {
  final UserRepository repository;

  UserState _state = UserInitial();
  List<User> _allUsers = [];
  List<User> _filteredUsers = [];
  String _searchQuery = '';
  int _currentBatchEnd = AppConstants.pageSize;
  bool _isFromCache = false;
  bool _isLoadingMore = false;
  Timer? _debounceTimer;

  UserProvider({required this.repository});

  UserState get state => _state;
  bool get isLoadingMore => _isLoadingMore;
  String get searchQuery => _searchQuery;

  Future<void> fetchUsers() async {
    _state = UserLoading();
    notifyListeners();

    try {
      _allUsers = await repository.getUsers();
      _isFromCache = false;
      _resetAndApply();
    } catch (e, stackTrace) {
      print('[UserProvider] fetchUsers error: $e');
      print('[UserProvider] stackTrace: $stackTrace');
      final cached = await repository.getCachedUsers();
      if (cached != null && cached.isNotEmpty) {
        print('[UserProvider] Falling back to cache (${cached.length} users)');
        _allUsers = cached;
        _isFromCache = true;
        _resetAndApply();
      } else {
        print('[UserProvider] No cache available. Showing error state.');
        _state = UserError(_friendlyError(e));
      }
    }

    notifyListeners();
  }

  void onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(
      const Duration(milliseconds: AppConstants.searchDebounceMs),
      () {
        _searchQuery = query.trim();
        _currentBatchEnd = AppConstants.pageSize;
        _applyFilter();
        notifyListeners();
      },
    );
  }

  Future<void> loadMore() async {
    if (_isLoadingMore) return;
    final current = _state;
    if (current is UserLoaded && !current.hasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    // Brief delay for smooth UX
    await Future.delayed(const Duration(milliseconds: 300));

    _currentBatchEnd += AppConstants.pageSize;
    _applyFilter();
    _isLoadingMore = false;
    notifyListeners();
  }

  void _resetAndApply() {
    _searchQuery = '';
    _currentBatchEnd = AppConstants.pageSize;
    _applyFilter();
  }

  void _applyFilter() {
    if (_searchQuery.isEmpty) {
      _filteredUsers = List.from(_allUsers);
    } else {
      _filteredUsers = _allUsers
          .where((u) =>
              u.name.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    if (_filteredUsers.isEmpty) {
      _state = UserEmpty();
      return;
    }

    final end = _currentBatchEnd.clamp(0, _filteredUsers.length);
    _state = UserLoaded(
      displayedUsers: _filteredUsers.sublist(0, end),
      hasMore: _currentBatchEnd < _filteredUsers.length,
      isFromCache: _isFromCache,
    );
  }

  String _friendlyError(Object e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('socketexception') || msg.contains('failed host lookup')) {
      return 'No internet connection. Please check your network.';
    } else if (msg.contains('timeout')) {
      return 'Request timed out. Please try again.';
    }
    return 'Failed to fetch users. Please try again.';
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
