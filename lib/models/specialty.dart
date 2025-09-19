import 'job.dart';

class Specialty {
  final String id;
  final String name;
  final String description;
  final JobCategory category;
  final List<String> skills;
  final double? hourlyRate;
  final double? dailyRate;
  final bool isAvailable;
  final String? portfolio; // URL to portfolio/examples
  final List<String> certifications;

  Specialty({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.skills,
    this.hourlyRate,
    this.dailyRate,
    this.isAvailable = true,
    this.portfolio,
    this.certifications = const [],
  });

  factory Specialty.fromJson(Map<String, dynamic> json) {
    return Specialty(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      category: JobCategory.values.firstWhere(
        (e) => e.toString() == 'JobCategory.${json['category']}',
      ),
      skills: List<String>.from(json['skills']),
      hourlyRate: json['hourly_rate']?.toDouble(),
      dailyRate: json['daily_rate']?.toDouble(),
      isAvailable: json['is_available'] ?? true,
      portfolio: json['portfolio'],
      certifications: List<String>.from(json['certifications'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category.toString().split('.').last,
      'skills': skills,
      'hourly_rate': hourlyRate,
      'daily_rate': dailyRate,
      'is_available': isAvailable,
      'portfolio': portfolio,
      'certifications': certifications,
    };
  }
}