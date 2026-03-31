import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../sources/local/user_local_datasource.dart';
import '../sources/remote/user_remote_datasource.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remoteDataSource;
  final UserLocalDataSource localDataSource;

  UserRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<List<User>> getUsers() async {
    final users = await remoteDataSource.getUsers();
    await localDataSource.cacheUsers(users);
    return users;
  }

  @override
  Future<List<User>?> getCachedUsers() async {
    return localDataSource.getCachedUsers();
  }
}
