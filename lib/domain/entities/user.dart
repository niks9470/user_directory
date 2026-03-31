import 'address.dart';

class User {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String website;
  final Address address;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.website,
    required this.address,
  });
}
