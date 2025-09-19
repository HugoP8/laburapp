import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_constants.dart';
import '../models/job.dart';
import '../models/user.dart';
import '../models/application.dart';

class Helpers {
  // Date formatting utilities
  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  static String formatDateTime(DateTime dateTime) {
    return DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
  }

  static String formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 7) {
      return formatDate(dateTime);
    } else if (difference.inDays > 0) {
      return 'Hace ${difference.inDays} ${difference.inDays == 1 ? 'día' : 'días'}';
    } else if (difference.inHours > 0) {
      return 'Hace ${difference.inHours} ${difference.inHours == 1 ? 'hora' : 'horas'}';
    } else if (difference.inMinutes > 0) {
      return 'Hace ${difference.inMinutes} ${difference.inMinutes == 1 ? 'minuto' : 'minutos'}';
    } else {
      return 'Hace un momento';
    }
  }

  static String formatDeadline(DateTime deadline) {
    final now = DateTime.now();
    final difference = deadline.difference(now);

    if (difference.inDays > 0) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'día' : 'días'} restantes';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hora' : 'horas'} restantes';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minuto' : 'minutos'} restantes';
    } else {
      return 'Vencido';
    }
  }

  // Currency formatting
  static String formatCurrency(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'es_MX',
      symbol: '\$',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  static String formatSalary(double salary, SalaryType salaryType) {
    final formattedAmount = formatCurrency(salary);
    final typeText = AppConstants.salaryTypeNames[salaryType.name] ?? '';
    return '$formattedAmount $typeText';
  }

  // Display name helpers
  static String getCategoryDisplayName(JobCategory category) {
    return AppConstants.categoryNames[category.name] ?? category.name;
  }

  static String getSalaryTypeDisplayName(SalaryType salaryType) {
    return AppConstants.salaryTypeNames[salaryType.name] ?? salaryType.name;
  }

  static String getJobTypeDisplayName(JobType jobType) {
    return AppConstants.jobTypeNames[jobType.name] ?? jobType.name;
  }

  static String getUserTypeDisplayName(UserType userType) {
    return AppConstants.userTypeNames[userType.name] ?? userType.name;
  }

  static String getApplicationStatusDisplayName(ApplicationStatus status) {
    return AppConstants.applicationStatusNames[status.name] ?? status.name;
  }

  static String getJobStatusDisplayName(JobStatus status) {
    return AppConstants.jobStatusNames[status.name] ?? status.name;
  }

  // Color helpers
  static Color getCategoryColor(JobCategory category) {
    final colorValue = AppConstants.categoryColors[category.name];
    return colorValue != null ? Color(colorValue) : Colors.grey;
  }

  static Color getApplicationStatusColor(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.pending:
        return Colors.orange;
      case ApplicationStatus.accepted:
        return Colors.green;
      case ApplicationStatus.rejected:
        return Colors.red;
      case ApplicationStatus.completed:
        return Colors.blue;
    }
  }

  static Color getJobStatusColor(JobStatus status) {
    switch (status) {
      case JobStatus.active:
        return Colors.green;
      case JobStatus.paused:
        return Colors.orange;
      case JobStatus.completed:
        return Colors.blue;
      case JobStatus.cancelled:
        return Colors.red;
    }
  }

  // Navigation helpers
  static void showSnackBar(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  static void showErrorDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  static Future<bool?> showConfirmDialog(
    BuildContext context,
    String title,
    String message, {
    String confirmText = 'Confirmar',
    String cancelText = 'Cancelar',
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelText),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmText),
          ),
        ],
      ),
    );
  }

  // Validation helpers
  static bool isDeadlineValid(DateTime? deadline) {
    if (deadline == null) return true;
    return deadline.isAfter(DateTime.now());
  }

  static bool isJobActive(Job job) {
    return job.status == JobStatus.active && isDeadlineValid(job.deadline);
  }

  static bool canApplyToJob(Job job, String? currentUserId) {
    if (currentUserId == null || currentUserId == job.employerId) {
      return false;
    }
    return isJobActive(job);
  }

  // File size helpers
  static String formatFileSize(int bytes) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    final i = (bytes.bitLength - 1) ~/ 10;
    return '${(bytes / (1 << (i * 10))).toStringAsFixed(1)} ${suffixes[i]}';
  }

  static bool isFileSizeValid(int bytes) {
    return bytes <= AppConstants.maxImageSizeKB * 1024;
  }

  // Search helpers
  static bool matchesSearchQuery(String text, String query) {
    if (query.isEmpty) return true;
    return text.toLowerCase().contains(query.toLowerCase());
  }

  static List<Job> filterJobs(
    List<Job> jobs, {
    String? searchQuery,
    JobCategory? category,
    String? location,
    JobType? jobType,
    bool? isUrgent,
  }) {
    return jobs.where((job) {
      // Search query filter
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final matchesTitle = matchesSearchQuery(job.title, searchQuery);
        final matchesDescription = matchesSearchQuery(job.description, searchQuery);
        final matchesLocation = matchesSearchQuery(job.location, searchQuery);
        if (!matchesTitle && !matchesDescription && !matchesLocation) {
          return false;
        }
      }

      // Category filter
      if (category != null && job.category != category) {
        return false;
      }

      // Location filter
      if (location != null && location.isNotEmpty) {
        if (!matchesSearchQuery(job.location, location)) {
          return false;
        }
      }

      // Job type filter
      if (jobType != null && job.jobType != jobType) {
        return false;
      }

      // Urgent filter
      if (isUrgent != null && job.isUrgent != isUrgent) {
        return false;
      }

      return true;
    }).toList();
  }

  // Rating helpers
  static String formatRating(double? rating) {
    if (rating == null) return 'Sin calificar';
    return rating.toStringAsFixed(1);
  }

  static List<Widget> buildStarRating(double? rating, {double size = 16}) {
    final stars = <Widget>[];
    final fullStars = (rating ?? 0).floor();
    final hasHalfStar = (rating ?? 0) - fullStars >= 0.5;

    for (int i = 0; i < 5; i++) {
      if (i < fullStars) {
        stars.add(Icon(Icons.star, color: Colors.amber, size: size));
      } else if (i == fullStars && hasHalfStar) {
        stars.add(Icon(Icons.star_half, color: Colors.amber, size: size));
      } else {
        stars.add(Icon(Icons.star_border, color: Colors.grey, size: size));
      }
    }

    return stars;
  }

  // Distance helpers
  static String formatDistance(double distance) {
    if (distance < 1) {
      return '${(distance * 1000).round()} m';
    } else {
      return '${distance.toStringAsFixed(1)} km';
    }
  }

  // Phone helpers
  static void makePhoneCall(String phoneNumber) {
    // This would integrate with url_launcher in a real app
    // For now, just show the phone number
  }

  static void sendSMS(String phoneNumber, String message) {
    // This would integrate with url_launcher in a real app
    // For now, just show the phone number and message
  }

  // Debug helpers
  static void debugLog(String message) {
    debugPrint('[LaburApp] $message');
  }

  // Network helpers
  static bool isNetworkError(dynamic error) {
    return error.toString().contains('SocketException') ||
        error.toString().contains('HandshakeException') ||
        error.toString().contains('TimeoutException');
  }

  static String getErrorMessage(dynamic error) {
    if (isNetworkError(error)) {
      return AppConstants.networkError;
    }
    return error.toString().isNotEmpty ? error.toString() : AppConstants.unknownError;
  }

  // Theme helpers
  static ThemeData getAppTheme() {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1976D2),
        brightness: Brightness.light,
      ),
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
          ),
        ),
      ),
    );
  }
}