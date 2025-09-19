import 'package:email_validator/email_validator.dart';
import '../constants/app_constants.dart';

class Validators {
  // Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'El correo electrónico es requerido';
    }
    if (!EmailValidator.validate(value)) {
      return 'Ingresa un correo electrónico válido';
    }
    return null;
  }

  // Password validation
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'La contraseña es requerida';
    }
    if (value.length < AppConstants.minPasswordLength) {
      return 'La contraseña debe tener al menos ${AppConstants.minPasswordLength} caracteres';
    }
    if (value.length > AppConstants.maxPasswordLength) {
      return 'La contraseña debe tener máximo ${AppConstants.maxPasswordLength} caracteres';
    }
    return null;
  }

  // Name validation
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'El nombre es requerido';
    }
    if (value.length < AppConstants.minNameLength) {
      return 'El nombre debe tener al menos ${AppConstants.minNameLength} caracteres';
    }
    if (value.length > AppConstants.maxNameLength) {
      return 'El nombre debe tener máximo ${AppConstants.maxNameLength} caracteres';
    }
    if (!RegExp(r'^[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+$').hasMatch(value)) {
      return 'El nombre solo puede contener letras y espacios';
    }
    return null;
  }

  // Phone validation
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'El teléfono es requerido';
    }
    // Remove all non-digit characters
    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length < 10) {
      return 'El teléfono debe tener al menos 10 dígitos';
    }
    if (digitsOnly.length > 15) {
      return 'El teléfono debe tener máximo 15 dígitos';
    }
    return null;
  }

  // Generic required field validation
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName es requerido';
    }
    return null;
  }

  // Description validation
  static String? validateDescription(String? value) {
    if (value == null || value.isEmpty) {
      return 'La descripción es requerida';
    }
    if (value.length > AppConstants.maxDescriptionLength) {
      return 'La descripción debe tener máximo ${AppConstants.maxDescriptionLength} caracteres';
    }
    return null;
  }

  // Message validation
  static String? validateMessage(String? value) {
    if (value == null || value.isEmpty) {
      return 'El mensaje es requerido';
    }
    if (value.length > AppConstants.maxMessageLength) {
      return 'El mensaje debe tener máximo ${AppConstants.maxMessageLength} caracteres';
    }
    return null;
  }

  // Salary validation
  static String? validateSalary(String? value) {
    if (value == null || value.isEmpty) {
      return 'El salario es requerido';
    }
    final salary = double.tryParse(value);
    if (salary == null) {
      return 'Ingresa un salario válido';
    }
    if (salary <= 0) {
      return 'El salario debe ser mayor a 0';
    }
    if (salary > 1000000) {
      return 'El salario parece demasiado alto';
    }
    return null;
  }

  // Title validation
  static String? validateTitle(String? value) {
    if (value == null || value.isEmpty) {
      return 'El título es requerido';
    }
    if (value.length < 5) {
      return 'El título debe tener al menos 5 caracteres';
    }
    if (value.length > 100) {
      return 'El título debe tener máximo 100 caracteres';
    }
    return null;
  }

  // Location validation
  static String? validateLocation(String? value) {
    if (value == null || value.isEmpty) {
      return 'La ubicación es requerida';
    }
    if (value.length < 3) {
      return 'La ubicación debe tener al menos 3 caracteres';
    }
    if (value.length > 100) {
      return 'La ubicación debe tener máximo 100 caracteres';
    }
    return null;
  }

  // Password confirmation validation
  static String? validatePasswordConfirmation(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Confirma tu contraseña';
    }
    if (value != password) {
      return 'Las contraseñas no coinciden';
    }
    return null;
  }

  // URL validation
  static String? validateUrl(String? value) {
    if (value == null || value.isEmpty) {
      return null; // URL is optional
    }
    try {
      Uri.parse(value);
      if (!value.startsWith('http://') && !value.startsWith('https://')) {
        return 'La URL debe comenzar con http:// o https://';
      }
      return null;
    } catch (e) {
      return 'Ingresa una URL válida';
    }
  }

  // Date validation (for deadlines)
  static String? validateDate(DateTime? value) {
    if (value == null) {
      return 'La fecha es requerida';
    }
    if (value.isBefore(DateTime.now())) {
      return 'La fecha debe ser en el futuro';
    }
    if (value.isAfter(DateTime.now().add(const Duration(days: 365)))) {
      return 'La fecha no puede ser mayor a un año';
    }
    return null;
  }

  // Age validation
  static String? validateAge(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Age is optional
    }
    final age = int.tryParse(value);
    if (age == null) {
      return 'Ingresa una edad válida';
    }
    if (age < 16) {
      return 'Debes tener al menos 16 años';
    }
    if (age > 100) {
      return 'La edad parece incorrecta';
    }
    return null;
  }

  // Clean phone number (remove formatting)
  static String cleanPhoneNumber(String phone) {
    return phone.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');
  }

  // Format phone number for display
  static String formatPhoneNumber(String phone) {
    final cleaned = cleanPhoneNumber(phone);
    if (cleaned.length == 10) {
      return '(${cleaned.substring(0, 3)}) ${cleaned.substring(3, 6)}-${cleaned.substring(6)}';
    }
    return phone;
  }

  // Check if string contains only numbers
  static bool isNumeric(String? value) {
    if (value == null || value.isEmpty) return false;
    return double.tryParse(value) != null;
  }

  // Check if string is a valid decimal
  static bool isValidDecimal(String? value) {
    if (value == null || value.isEmpty) return false;
    return RegExp(r'^\d+\.?\d*$').hasMatch(value);
  }
}