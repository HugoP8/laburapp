import 'package:flutter/foundation.dart';
import '../models/job.dart';
import '../models/application.dart';
import '../services/job_service.dart';
import '../utils/error_handler.dart';

class JobProvider with ChangeNotifier {
  List<Job> _jobs = [];
  List<Job> _myJobs = [];
  List<JobApplication> _applications = [];
  bool _isLoading = false;
  String? _error;

  List<Job> get jobs => _jobs;
  List<Job> get myJobs => _myJobs;
  List<JobApplication> get applications => _applications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final JobService _jobService = JobService();

  Future<void> loadJobs({
    JobCategory? category,
    String? location,
    double? maxDistance,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    await ErrorHandler.handleAsyncOperation(
      () async {
        _jobs = await _jobService.getJobs(
          category: category,
          location: location,
          maxDistance: maxDistance,
        );
      },
      context: 'JobProvider.loadJobs',
      onError: (error) {
        _error = error.message;
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadMyJobs(String userId) async {
    _isLoading = true;
    notifyListeners();

    await ErrorHandler.handleAsyncOperation(
      () async {
        _myJobs = await _jobService.getMyJobs(userId);
      },
      context: 'JobProvider.loadMyJobs',
      onError: (error) {
        _error = error.message;
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createJob(Job job) async {
    _isLoading = true;
    notifyListeners();

    final result = await ErrorHandler.handleAsyncOperation(
      () async {
        final createdJob = await _jobService.createJob(job);
        if (createdJob != null) {
          _myJobs.insert(0, createdJob);
          // Also add to main jobs list if it's not filtered
          _jobs.insert(0, createdJob);
          return true;
        } else {
          throw ValidationException('Error al crear trabajo');
        }
      },
      context: 'JobProvider.createJob',
      defaultValue: false,
      onError: (error) {
        _error = error.message;
      },
    );

    _isLoading = false;
    notifyListeners();
    return result ?? false;
  }

  Future<bool> applyToJob(String jobId, String message, double? proposedSalary) async {
    final result = await ErrorHandler.handleAsyncOperation(
      () async {
        final success = await _jobService.applyToJob(jobId, message, proposedSalary);
        if (success) {
          _updateJobApplicationCount(jobId);
          return true;
        } else {
          throw ValidationException('Error al aplicar al trabajo');
        }
      },
      context: 'JobProvider.applyToJob',
      defaultValue: false,
      onError: (error) {
        _error = error.message;
        notifyListeners();
      },
    );

    return result ?? false;
  }

  Future<void> loadApplications(String jobId) async {
    await ErrorHandler.handleAsyncOperation(
      () async {
        _applications = await _jobService.getApplications(jobId);
        notifyListeners();
      },
      context: 'JobProvider.loadApplications',
      onError: (error) {
        _error = error.message;
        notifyListeners();
      },
    );
  }

  Future<bool> respondToApplication(String applicationId, ApplicationStatus status, String? message) async {
    final result = await ErrorHandler.handleAsyncOperation(
      () async {
        final success = await _jobService.respondToApplication(applicationId, status, message);
        if (success) {
          _updateApplicationStatus(applicationId, status, message);
          return true;
        } else {
          throw ValidationException('Error al responder aplicación');
        }
      },
      context: 'JobProvider.respondToApplication',
      defaultValue: false,
      onError: (error) {
        _error = error.message;
        notifyListeners();
      },
    );

    return result ?? false;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Helper methods
  void _updateJobApplicationCount(String jobId) {
    final jobIndex = _jobs.indexWhere((job) => job.id == jobId);
    if (jobIndex != -1) {
      final job = _jobs[jobIndex];
      _jobs[jobIndex] = Job(
        id: job.id,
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
        createdAt: job.createdAt,
        deadline: job.deadline,
        status: job.status,
        images: job.images,
        applicationsCount: job.applicationsCount + 1,
        isUrgent: job.isUrgent,
      );
      notifyListeners();
    }
  }

  void _updateApplicationStatus(String applicationId, ApplicationStatus status, String? message) {
    final appIndex = _applications.indexWhere((app) => app.id == applicationId);
    if (appIndex != -1) {
      final app = _applications[appIndex];
      _applications[appIndex] = JobApplication(
        id: app.id,
        jobId: app.jobId,
        workerId: app.workerId,
        workerName: app.workerName,
        workerImage: app.workerImage,
        message: app.message,
        proposedSalary: app.proposedSalary,
        appliedAt: app.appliedAt,
        status: status,
        employerMessage: message,
        respondedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  // Search and filter methods
  void searchJobs(String query) {
    // This would implement search functionality
    // For now, just clear error and refresh
    clearError();
    notifyListeners();
  }

  void filterJobs({
    JobCategory? category,
    String? location,
    JobType? jobType,
    bool? isUrgent,
  }) {
    // This would implement filtering
    // For now, just reload with filters
    loadJobs(
      category: category,
      location: location,
    );
  }

  // Get filtered jobs list
  List<Job> getFilteredJobs({
    String? searchQuery,
    JobCategory? category,
    String? location,
    JobType? jobType,
    bool? isUrgent,
  }) {
    return _jobs.where((job) {
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final query = searchQuery.toLowerCase();
        if (!job.title.toLowerCase().contains(query) &&
            !job.description.toLowerCase().contains(query) &&
            !job.location.toLowerCase().contains(query)) {
          return false;
        }
      }

      if (category != null && job.category != category) {
        return false;
      }

      if (location != null && location.isNotEmpty) {
        if (!job.location.toLowerCase().contains(location.toLowerCase())) {
          return false;
        }
      }

      if (jobType != null && job.jobType != jobType) {
        return false;
      }

      if (isUrgent != null && job.isUrgent != isUrgent) {
        return false;
      }

      return true;
    }).toList();
  }
}