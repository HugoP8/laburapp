import 'package:flutter/material.dart';
import '../models/job.dart';

class JobFilterSheet extends StatefulWidget {
  final JobCategory? selectedCategory;
  final String? selectedLocation;
  final Function(JobCategory?, String?) onApplyFilters;

  const JobFilterSheet({
    super.key,
    this.selectedCategory,
    this.selectedLocation,
    required this.onApplyFilters,
  });

  @override
  State<JobFilterSheet> createState() => _JobFilterSheetState();
}

class _JobFilterSheetState extends State<JobFilterSheet> {
  JobCategory? _selectedCategory;
  final _locationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.selectedCategory;
    _locationController.text = widget.selectedLocation ?? '';
  }

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Filtros',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: _clearFilters,
                child: const Text('Limpiar'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Categoría',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: JobCategory.values.map((category) {
              return FilterChip(
                label: Text(_getCategoryName(category)),
                selected: _selectedCategory == category,
                onSelected: (selected) {
                  setState(() {
                    _selectedCategory = selected ? category : null;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          const Text(
            'Ubicación',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _locationController,
            decoration: const InputDecoration(
              hintText: 'Ej: CDMX, Roma Norte...',
              prefixIcon: Icon(Icons.location_on),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _applyFilters,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1976D2),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'Aplicar Filtros',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _clearFilters() {
    setState(() {
      _selectedCategory = null;
      _locationController.clear();
    });
  }

  void _applyFilters() {
    final location = _locationController.text.trim().isEmpty
        ? null
        : _locationController.text.trim();

    widget.onApplyFilters(_selectedCategory, location);
    Navigator.of(context).pop();
  }

  String _getCategoryName(JobCategory category) {
    switch (category) {
      case JobCategory.construccion:
        return 'Construcción';
      case JobCategory.limpieza:
        return 'Limpieza';
      case JobCategory.jardineria:
        return 'Jardinería';
      case JobCategory.plomeria:
        return 'Plomería';
      case JobCategory.electricidad:
        return 'Electricidad';
      case JobCategory.pintura:
        return 'Pintura';
      case JobCategory.carpinteria:
        return 'Carpintería';
      case JobCategory.mecanica:
        return 'Mecánica';
      case JobCategory.delivery:
        return 'Delivery';
      case JobCategory.cuidado:
        return 'Cuidado';
      case JobCategory.cocina:
        return 'Cocina';
      case JobCategory.seguridad:
        return 'Seguridad';
      case JobCategory.tecnologia:
        return 'Tecnología';
      case JobCategory.otros:
        return 'Otros';
    }
  }
}