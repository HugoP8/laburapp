class Job {
  final String id;
  final String title;
  final String description;
  final String employerId;
  final String employerName;
  final JobCategory category;
  final double? salary;
  final SalaryType salaryType;
  final String location;
  final double? latitude;
  final double? longitude;
  final JobType jobType;
  final List<String> requirements;
  final DateTime createdAt;
  final DateTime? deadline;
  final JobStatus status;
  final List<String> images;
  final int applicationsCount;
  final bool isUrgent;

  Job({
    required this.id,
    required this.title,
    required this.description,
    required this.employerId,
    required this.employerName,
    required this.category,
    this.salary,
    required this.salaryType,
    required this.location,
    this.latitude,
    this.longitude,
    required this.jobType,
    this.requirements = const [],
    required this.createdAt,
    this.deadline,
    this.status = JobStatus.active,
    this.images = const [],
    this.applicationsCount = 0,
    this.isUrgent = false,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      employerId: json['employer_id'],
      employerName: json['employer_name'],
      category: JobCategory.values.firstWhere(
        (e) => e.toString() == 'JobCategory.${json['category']}',
      ),
      salary: json['salary']?.toDouble(),
      salaryType: SalaryType.values.firstWhere(
        (e) => e.toString() == 'SalaryType.${json['salary_type']}',
      ),
      location: json['location'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      jobType: JobType.values.firstWhere(
        (e) => e.toString() == 'JobType.${json['job_type']}',
      ),
      requirements: List<String>.from(json['requirements'] ?? []),
      createdAt: DateTime.parse(json['created_at']),
      deadline: json['deadline'] != null ? DateTime.parse(json['deadline']) : null,
      status: JobStatus.values.firstWhere(
        (e) => e.toString() == 'JobStatus.${json['status']}',
      ),
      images: List<String>.from(json['images'] ?? []),
      applicationsCount: json['applications_count'] ?? 0,
      isUrgent: json['is_urgent'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'employer_id': employerId,
      'employer_name': employerName,
      'category': category.toString().split('.').last,
      'salary': salary,
      'salary_type': salaryType.toString().split('.').last,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'job_type': jobType.toString().split('.').last,
      'requirements': requirements,
      'created_at': createdAt.toIso8601String(),
      'deadline': deadline?.toIso8601String(),
      'status': status.toString().split('.').last,
      'images': images,
      'applications_count': applicationsCount,
      'is_urgent': isUrgent,
    };
  }
}

enum JobCategory {
  construccion,
  limpieza,
  jardineria,
  plomeria,
  electricidad,
  pintura,
  carpinteria,
  mecanica,
  delivery,
  cuidado,
  cocina,
  seguridad,
  tecnologia,
  otros,
}

enum SalaryType {
  por_hora,
  por_dia,
  por_proyecto,
  mensual,
  a_convenir,
}

enum JobType {
  tiempo_completo,
  medio_tiempo,
  por_horas,
  proyecto,
  emergencia,
}

enum JobStatus {
  active,
  paused,
  completed,
  cancelled,
}