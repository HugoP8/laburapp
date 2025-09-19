import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/job_provider.dart';
import '../../models/job.dart';
import '../../widgets/job_card.dart';
import '../../widgets/job_filter_sheet.dart';
import 'jobs_by_category_screen.dart';

class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  JobCategory? _selectedCategory;
  String? _selectedLocation;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trabajos Disponibles'),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.category),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const JobsByCategoryScreen(),
                ),
              );
            },
            tooltip: 'Ver por categoría',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterSheet,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _refreshJobs(),
        child: Consumer<JobProvider>(
          builder: (context, jobProvider, child) {
            if (jobProvider.isLoading && jobProvider.jobs.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (jobProvider.error != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      jobProvider.error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _refreshJobs,
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              );
            }

            if (jobProvider.jobs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.work_off,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No hay trabajos disponibles',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Revisa más tarde o ajusta los filtros',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                if (_selectedCategory != null || _selectedLocation != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.blue[50],
                    child: Row(
                      children: [
                        const Icon(Icons.filter_list, color: Color(0xFF1976D2)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _getFilterText(),
                            style: const TextStyle(
                              color: Color(0xFF1976D2),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _clearFilters,
                          child: const Text('Limpiar'),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: jobProvider.jobs.length,
                    itemBuilder: (context, index) {
                      final job = jobProvider.jobs[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: JobCard(job: job),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _refreshJobs() async {
    final jobProvider = Provider.of<JobProvider>(context, listen: false);
    await jobProvider.loadJobs(
      category: _selectedCategory,
      location: _selectedLocation,
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => JobFilterSheet(
        selectedCategory: _selectedCategory,
        selectedLocation: _selectedLocation,
        onApplyFilters: (category, location) {
          setState(() {
            _selectedCategory = category;
            _selectedLocation = location;
          });
          _refreshJobs();
        },
      ),
    );
  }

  void _clearFilters() {
    setState(() {
      _selectedCategory = null;
      _selectedLocation = null;
    });
    _refreshJobs();
  }

  String _getFilterText() {
    List<String> filters = [];

    if (_selectedCategory != null) {
      filters.add(_getCategoryName(_selectedCategory!));
    }

    if (_selectedLocation != null && _selectedLocation!.isNotEmpty) {
      filters.add(_selectedLocation!);
    }

    return 'Filtros: ${filters.join(', ')}';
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