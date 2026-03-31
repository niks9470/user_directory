import '../../domain/entities/user.dart';

abstract class UserState {}

class UserInitial extends UserState {}

class UserLoading extends UserState {}

class UserLoaded extends UserState {
  final List<User> displayedUsers;
  final bool hasMore;
  final bool isFromCache;

  UserLoaded({
    required this.displayedUsers,
    required this.hasMore,
    this.isFromCache = false,
  });
}

class UserError extends UserState {
  final String message;

  UserError(this.message);
}

class UserEmpty extends UserState {}
