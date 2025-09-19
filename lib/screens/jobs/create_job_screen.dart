import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../../providers/auth_provider.dart';
import '../../providers/job_provider.dart';
import '../../models/job.dart';
import '../../utils/validators.dart';
import '../../utils/helpers.dart';
import '../../utils/image_service.dart';
import '../../utils/location_service.dart';
import '../../constants/app_constants.dart';

class CreateJobScreen extends StatefulWidget {
  const CreateJobScreen({super.key});

  @override
  State<CreateJobScreen> createState() => _CreateJobScreenState();
}

class _CreateJobScreenState extends State<CreateJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _salaryController = TextEditingController();
  final _requirementsController = TextEditingController();

  JobCategory _selectedCategory = JobCategory.otros;
  SalaryType _selectedSalaryType = SalaryType.a_convenir;
  JobType _selectedJobType = JobType.proyecto;
  bool _isUrgent = false;
  DateTime? _deadline;
  List<File> _selectedImages = [];
  bool _isLoadingLocation = false;
  double? _latitude;
  double? _longitude;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _salaryController.dispose();
    _requirementsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear Trabajo'),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Título del trabajo *',
                  hintText: 'Ej: Plomero para reparación urgente',
                  border: OutlineInputBorder(),
                ),
                validator: Validators.validateTitle,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción *',
                  hintText: 'Describe detalladamente el trabajo a realizar...',
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
                validator: Validators.validateDescription,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<JobCategory>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Categoría *',
                  border: OutlineInputBorder(),
                ),
                items: JobCategory.values.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(_getCategoryName(category)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  labelText: 'Ubicación *',
                  hintText: 'Ej: Colonia Roma, CDMX',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.location_on),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_isLoadingLocation)
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      else
                        IconButton(
                          icon: const Icon(Icons.my_location),
                          onPressed: _getCurrentLocation,
                          tooltip: 'Usar ubicación actual',
                        ),
                    ],
                  ),
                ),
                validator: Validators.validateLocation,
                onChanged: _searchLocation,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<JobType>(
                value: _selectedJobType,
                decoration: const InputDecoration(
                  labelText: 'Tipo de trabajo *',
                  border: OutlineInputBorder(),
                ),
                items: JobType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(_getJobTypeName(type)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedJobType = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<SalaryType>(
                value: _selectedSalaryType,
                decoration: const InputDecoration(
                  labelText: 'Tipo de pago *',
                  border: OutlineInputBorder(),
                ),
                items: SalaryType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(_getSalaryTypeName(type)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedSalaryType = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              if (_selectedSalaryType != SalaryType.a_convenir)
                TextFormField(
                  controller: _salaryController,
                  decoration: InputDecoration(
                    labelText: 'Salario',
                    hintText: 'Cantidad en pesos',
                    border: const OutlineInputBorder(),
                    prefixText: '\$ ',
                    suffixText: _getSalaryTypeName(_selectedSalaryType),
                  ),
                  keyboardType: TextInputType.number,
                  validator: _selectedSalaryType != SalaryType.a_convenir
                      ? Validators.validateSalary
                      : null,
                ),
              if (_selectedSalaryType != SalaryType.a_convenir)
                const SizedBox(height: 16),
              TextFormField(
                controller: _requirementsController,
                decoration: const InputDecoration(
                  labelText: 'Requisitos (opcional)',
                  hintText: 'Ej: Experiencia mínima 2 años, Herramientas propias',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _selectDeadline(),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fecha límite (opcional)',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _deadline != null
                        ? '${_deadline!.day}/${_deadline!.month}/${_deadline!.year}'
                        : 'Seleccionar fecha',
                    style: TextStyle(
                      color: _deadline != null ? null : Colors.grey[600],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Images section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.photo_library, color: Color(0xFF1976D2)),
                          const SizedBox(width: 8),
                          Text(
                            'Imágenes (opcional)',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Agrega hasta 5 imágenes para mostrar el trabajo',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _showImageOptions,
                          icon: const Icon(Icons.add_a_photo),
                          label: Text(_selectedImages.isEmpty
                              ? 'Agregar imágenes'
                              : 'Cambiar imágenes (${_selectedImages.length}/5)'),
                        ),
                      ),
                      _buildImagePreview(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              CheckboxListTile(
                title: const Text('Es urgente'),
                subtitle: const Text('Se mostrará con prioridad'),
                value: _isUrgent,
                onChanged: (value) {
                  setState(() {
                    _isUrgent = value ?? false;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: Consumer<JobProvider>(
                  builder: (context, jobProvider, child) {
                    return ElevatedButton(
                      onPressed: jobProvider.isLoading ? null : _createJob,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1976D2),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: jobProvider.isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'Publicar Trabajo',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectDeadline() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _deadline = picked;
      });
    }
  }

  Future<void> _createJob() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user == null) return;

    final salaryText = _salaryController.text.trim();
    double? salary;
    if (salaryText.isNotEmpty) {
      salary = double.tryParse(salaryText);
    }

    final requirementsText = _requirementsController.text.trim();
    List<String> requirements = [];
    if (requirementsText.isNotEmpty) {
      requirements = requirementsText
          .split(',')
          .map((req) => req.trim())
          .where((req) => req.isNotEmpty)
          .toList();
    }

    // Convert images to paths for storage
    List<String> imagePaths = [];
    for (final image in _selectedImages) {
      // In a real app, you would upload these to a server
      // For now, we'll just store the local paths
      imagePaths.add(image.path);
    }

    final job = Job(
      id: '',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      employerId: user.id,
      employerName: user.name,
      category: _selectedCategory,
      salary: salary,
      salaryType: _selectedSalaryType,
      location: _locationController.text.trim(),
      latitude: _latitude,
      longitude: _longitude,
      jobType: _selectedJobType,
      requirements: requirements,
      createdAt: DateTime.now(),
      deadline: _deadline,
      images: imagePaths,
      isUrgent: _isUrgent,
    );

    final jobProvider = Provider.of<JobProvider>(context, listen: false);
    final success = await jobProvider.createJob(job);

    if (mounted) {
      if (success) {
        Helpers.showSnackBar(
          context,
          AppConstants.jobCreated,
        );
        Navigator.of(context).pop();
      } else {
        Helpers.showSnackBar(
          context,
          jobProvider.error ?? 'Error al publicar el trabajo',
          isError: true,
        );
      }
    }
  }

  String _getCategoryName(JobCategory category) {
    return Helpers.getCategoryDisplayName(category);
  }

  String _getJobTypeName(JobType jobType) {
    return Helpers.getJobTypeDisplayName(jobType);
  }

  String _getSalaryTypeName(SalaryType salaryType) {
    return Helpers.getSalaryTypeDisplayName(salaryType);
  }

  // Image handling methods
  Future<void> _pickImages() async {
    try {
      final images = await ImageService.pickMultipleImages(
        maxImages: 5,
        maxWidth: 800,
        maxHeight: 600,
        imageQuality: 80,
      );

      setState(() {
        _selectedImages = images;
      });

      if (images.isNotEmpty) {
        Helpers.showSnackBar(
          context,
          '${images.length} imagen(es) seleccionada(s)',
        );
      }
    } catch (e) {
      Helpers.showSnackBar(
        context,
        'Error al seleccionar imágenes: $e',
        isError: true,
      );
    }
  }

  Future<void> _takePhoto() async {
    try {
      final image = await ImageService.takePhotoWithCamera(
        maxWidth: 800,
        maxHeight: 600,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _selectedImages.add(image);
        });

        Helpers.showSnackBar(
          context,
          'Foto agregada correctamente',
        );
      }
    } catch (e) {
      Helpers.showSnackBar(
        context,
        'Error al tomar foto: $e',
        isError: true,
      );
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  // Location handling methods
  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      final position = await LocationService.getCurrentPosition();
      if (position != null) {
        final address = await LocationService.getAddressFromCoordinates(
          position.latitude,
          position.longitude,
        );

        setState(() {
          _latitude = position.latitude;
          _longitude = position.longitude;
          if (address != null) {
            _locationController.text = address;
          }
        });

        Helpers.showSnackBar(
          context,
          'Ubicación obtenida correctamente',
        );
      } else {
        Helpers.showSnackBar(
          context,
          'No se pudo obtener la ubicación',
          isError: true,
        );
      }
    } catch (e) {
      Helpers.showSnackBar(
        context,
        'Error al obtener ubicación: $e',
        isError: true,
      );
    } finally {
      setState(() {
        _isLoadingLocation = false;
      });
    }
  }

  Future<void> _searchLocation(String address) async {
    if (address.isEmpty) return;

    try {
      final locations = await LocationService.getCoordinatesFromAddress(address);
      if (locations.isNotEmpty) {
        final location = locations.first;
        setState(() {
          _latitude = location.latitude;
          _longitude = location.longitude;
        });
      }
    } catch (e) {
      Helpers.debugLog('Error searching location: $e');
    }
  }

  // Image selection dialog
  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Agregar Imágenes',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Seleccionar de galería'),
              onTap: () {
                Navigator.pop(context);
                _pickImages();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Tomar foto'),
              onTap: () {
                Navigator.pop(context);
                _takePhoto();
              },
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
          ],
        ),
      ),
    );
  }

  // Build image preview widget
  Widget _buildImagePreview() {
    if (_selectedImages.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          'Imágenes (${_selectedImages.length}/5)',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _selectedImages.length,
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.only(right: 8),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        _selectedImages[index],
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => _removeImage(index),
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(4),
                          child: const Icon(
                            Icons.close,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}