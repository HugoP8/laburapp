import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/job.dart';
import '../models/application.dart';

class JobService {
  static const String baseUrl = 'https://api.laburapp.com';

  List<Job> _mockJobs = [
    Job(
      id: '1',
      title: 'Plomero para reparación urgente',
      description: 'Necesito un plomero con experiencia para reparar una tubería rota en mi casa. Es urgente.',
      employerId: '2',
      employerName: 'María González',
      category: JobCategory.plomeria,
      salary: 500.0,
      salaryType: SalaryType.por_proyecto,
      location: 'Colonia Roma, CDMX',
      latitude: 19.4149,
      longitude: -99.1623,
      jobType: JobType.emergencia,
      requirements: ['Experiencia mínima 2 años', 'Herramientas propias'],
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      deadline: DateTime.now().add(const Duration(days: 1)),
      isUrgent: true,
    ),
    Job(
      id: '2',
      title: 'Pintor para casa completa',
      description: 'Busco pintor profesional para pintar una casa de 120m². Trabajo de calidad.',
      employerId: '3',
      employerName: 'Carlos Ruiz',
      category: JobCategory.pintura,
      salary: 15000.0,
      salaryType: SalaryType.por_proyecto,
      location: 'Satelite, Estado de México',
      latitude: 19.5077,
      longitude: -99.2395,
      jobType: JobType.proyecto,
      requirements: ['Portfolio de trabajos', 'Referencias'],
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      deadline: DateTime.now().add(const Duration(days: 7)),
    ),
    Job(
      id: '3',
      title: 'Limpieza de oficinas',
      description: 'Empresa busca personal de limpieza para oficinas corporativas. Horario flexible.',
      employerId: '4',
      employerName: 'Empresa CleanCorp',
      category: JobCategory.limpieza,
      salary: 250.0,
      salaryType: SalaryType.por_dia,
      location: 'Polanco, CDMX',
      latitude: 19.4367,
      longitude: -99.1904,
      jobType: JobType.tiempo_completo,
      requirements: ['Disponibilidad de lunes a viernes', 'Experiencia en limpieza'],
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
  ];

  Future<List<Job>> getJobs({
    JobCategory? category,
    String? location,
    double? maxDistance,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    List<Job> filteredJobs = List.from(_mockJobs);

    if (category != null) {
      filteredJobs = filteredJobs.where((job) => job.category == category).toList();
    }

    if (location != null && location.isNotEmpty) {
      filteredJobs = filteredJobs.where((job) =>
          job.location.toLowerCase().contains(location.toLowerCase())).toList();
    }

    filteredJobs.sort((a, b) {
      if (a.isUrgent && !b.isUrgent) return -1;
      if (!a.isUrgent && b.isUrgent) return 1;
      return b.createdAt.compareTo(a.createdAt);
    });

    return filteredJobs;
  }

  Future<List<Job>> getMyJobs(String userId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    return _mockJobs.where((job) => job.employerId == userId).toList();
  }

  Future<Job?> createJob(Job job) async {
    await Future.delayed(const Duration(milliseconds: 800));

    final newJob = Job(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: job.title,
      description: job.description,
      employerId: job.employerId,
      employerName: job.employerName,
      category: job.category,
      salary: job.salary,
      salaryType: job.salaryType,
      location: job.location,
      latitude: job.latitude,
      longitude: job.longitude,
      jobType: job.jobType,
      requirements: job.requirements,
      createdAt: DateTime.now(),
      deadline: job.deadline,
      status: JobStatus.active,
      images: job.images,
      isUrgent: job.isUrgent,
    );

    _mockJobs.insert(0, newJob);
    return newJob;
  }

  Future<bool> applyToJob(String jobId, String message, double? proposedSalary) async {
    await Future.delayed(const Duration(milliseconds: 500));

    return true;
  }

  Future<List<JobApplication>> getApplications(String jobId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    return [
      JobApplication(
        id: '1',
        jobId: jobId,
        workerId: 'worker1',
        workerName: 'Juan Pérez',
        message: 'Tengo 5 años de experiencia en plomería. Puedo ir hoy mismo.',
        proposedSalary: 450.0,
        appliedAt: DateTime.now().subtract(const Duration(hours: 1)),
        status: ApplicationStatus.pending,
      ),
      JobApplication(
        id: '2',
        jobId: jobId,
        workerId: 'worker2',
        workerName: 'Ana López',
        message: 'Soy plomera certificada con todas las herramientas necesarias.',
        appliedAt: DateTime.now().subtract(const Duration(minutes: 30)),
        status: ApplicationStatus.pending,
      ),
    ];
  }

  Future<bool> respondToApplication(String applicationId, ApplicationStatus status, String? message) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return true;
  }
}