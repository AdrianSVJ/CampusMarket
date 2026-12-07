final class PublicSeller {
  const PublicSeller({
    required this.id,
    required this.fullName,
    required this.university,
    this.avatarUrl,
  });

  final String id;
  final String fullName;
  final String university;
  final Uri? avatarUrl;
}

final class Profile {
  const Profile({
    required this.id,
    required this.fullName,
    required this.university,
    this.avatarUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String fullName;
  final String university;
  final Uri? avatarUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
}
