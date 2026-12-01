import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

class User {
  final int id;
  final String email;
  final String firstName;
  final String lastName;
  final String avatar;

  const User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.avatar,
  });

  factory User.fromJson(Map<String, dynamic> user) {
    return User(
      id: user['id'] as int,
      email: user['email'] as String,
      firstName: user['first_name'] as String,
      lastName: user['last_name'] as String,
      avatar: user['avatar'] as String,
    );
  }
}

class UserCreate {
  final String? id;
  final String name;
  final String job;
  final String? createdAt;

  const UserCreate({
    this.id,
    required this.name,
    required this.job,
    this.createdAt,
  });

  Map<String, dynamic> toMap() => {'name': name, 'job': job};

  factory UserCreate.fromJson(Map<String, dynamic> data) {
    return UserCreate(
      id: data['id']?.toString(),
      name: data['name'] as String,
      job: data['job'] as String,
      createdAt: _formatJakartaTime(data['createdAt'] as String),
    );
  }

  @override
  String toString() {
    return 'User={id=$id, name=$name, job=$job, createdAt=$createdAt}';
  }
}

String _formatJakartaTime(String timestamp) {
  final jakarta = tz.getLocation('Asia/Jakarta');
  final time = tz.TZDateTime.from(DateTime.parse(timestamp), jakarta);
  return '${DateFormat('dd/MM/yyyy HH:mm:ss').format(time)} WIB';
}
