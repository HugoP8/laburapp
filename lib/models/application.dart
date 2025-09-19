class JobApplication {
  final String id;
  final String jobId;
  final String workerId;
  final String workerName;
  final String? workerImage;
  final String message;
  final double? proposedSalary;
  final DateTime appliedAt;
  final ApplicationStatus status;
  final String? employerMessage;
  final DateTime? respondedAt;

  JobApplication({
    required this.id,
    required this.jobId,
    required this.workerId,
    required this.workerName,
    this.workerImage,
    required this.message,
    this.proposedSalary,
    required this.appliedAt,
    this.status = ApplicationStatus.pending,
    this.employerMessage,
    this.respondedAt,
  });

  factory JobApplication.fromJson(Map<String, dynamic> json) {
    return JobApplication(
      id: json['id'],
      jobId: json['job_id'],
      workerId: json['worker_id'],
      workerName: json['worker_name'],
      workerImage: json['worker_image'],
      message: json['message'],
      proposedSalary: json['proposed_salary']?.toDouble(),
      appliedAt: DateTime.parse(json['applied_at']),
      status: ApplicationStatus.values.firstWhere(
        (e) => e.toString() == 'ApplicationStatus.${json['status']}',
      ),
      employerMessage: json['employer_message'],
      respondedAt: json['responded_at'] != null
          ? DateTime.parse(json['responded_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'job_id': jobId,
      'worker_id': workerId,
      'worker_name': workerName,
      'worker_image': workerImage,
      'message': message,
      'proposed_salary': proposedSalary,
      'applied_at': appliedAt.toIso8601String(),
      'status': status.toString().split('.').last,
      'employer_message': employerMessage,
      'responded_at': respondedAt?.toIso8601String(),
    };
  }
}

enum ApplicationStatus {
  pending,
  accepted,
  rejected,
  completed,
}