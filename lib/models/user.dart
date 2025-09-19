import 'specialty.dart';

class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? profileImageUrl;
  final UserType userType;
  final String? location;
  final String? bio;
  final double? rating;
  final int completedJobs;
  final bool isVerified;
  final DateTime joinedAt;
  final bool isActive;
  final List<Specialty> specialties;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.profileImageUrl,
    required this.userType,
    this.location,
    this.bio,
    this.rating,
    this.completedJobs = 0,
    this.isVerified = false,
    required this.joinedAt,
    this.isActive = true,
    this.specialties = const [],
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      profileImageUrl: json['profile_image_url'],
      userType: UserType.values.firstWhere(
        (e) => e.toString() == 'UserType.${json['user_type']}',
      ),
      location: json['location'],
      bio: json['bio'],
      rating: json['rating']?.toDouble(),
      completedJobs: json['completed_jobs'] ?? 0,
      isVerified: json['is_verified'] ?? false,
      joinedAt: DateTime.parse(json['joined_at']),
      isActive: json['is_active'] ?? true,
      specialties: (json['specialties'] as List<dynamic>?)
          ?.map((s) => Specialty.fromJson(s))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'profile_image_url': profileImageUrl,
      'user_type': userType.toString().split('.').last,
      'location': location,
      'bio': bio,
      'rating': rating,
      'completed_jobs': completedJobs,
      'is_verified': isVerified,
      'joined_at': joinedAt.toIso8601String(),
      'is_active': isActive,
      'specialties': specialties.map((s) => s.toJson()).toList(),
    };
  }
}

enum UserType {
  worker,
  employer,
  both,
}