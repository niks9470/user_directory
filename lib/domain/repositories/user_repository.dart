import '../entities/user.dart';

abstract class UserRepository {
  /// Fetches users from remote and caches them locally on success.
  Future<List<User>> getUsers();

  /// Returns locally cached users, or null if no cache exists.
  Future<List<User>?> getCachedUsers();
}
