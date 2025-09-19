import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/job.dart';
import '../../providers/job_provider.dart';
import '../../utils/helpers.dart';
import '../../widgets/job_card.dart';

class JobsByCategoryScreen extends StatefulWidget {
  final JobCategory? initialCategory;

  const JobsByCategoryScreen({super.key, this.initialCategory});

  @override
  State<JobsByCategoryScreen> createState() => _JobsByCategoryScreenState();
}

class _JobsByCategoryScreenState extends State<JobsByCategoryScreen> {
  JobCategory? selectedCategory;
  String searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    selectedCategory = widget.initialCategory;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<JobProvider>(context, listen: false).loadJobs();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(selectedCategory != null
          ? 'Trabajos de ${Helpers.getCategoryDisplayName(selectedCategory!)}'
          : 'Trabajos por Categoría'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Buscar trabajos...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),
          ),

          // Category Filter Chips
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: JobCategory.values.length,
              itemBuilder: (context, index) {
                final category = JobCategory.values[index];
                final isSelected = selectedCategory == category;

                return Container(
                  margin: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(Helpers.getCategoryDisplayName(category)),
                    selected: isSelected,
                    backgroundColor: Helpers.getCategoryColor(category).withOpacity(0.1),
                    selectedColor: Helpers.getCategoryColor(category),
                    onSelected: (selected) {
                      setState(() {
                        selectedCategory = selected ? category : null;
                      });
                    },
                    avatar: isSelected
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : null,
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // Jobs List
          Expanded(
            child: Consumer<JobProvider>(
              builder: (context, jobProvider, child) {
                if (jobProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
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
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Filter jobs by category and search query
                final filteredJobs = jobProvider.jobs.where((job) {
                  // Category filter
                  if (selectedCategory != null && job.category != selectedCategory) {
                    return false;
                  }

                  // Search filter
                  if (searchQuery.isNotEmpty) {
                    final query = searchQuery.toLowerCase();
                    return job.title.toLowerCase().contains(query) ||
                           job.description.toLowerCase().contains(query) ||
                           job.location.toLowerCase().contains(query) ||
                           Helpers.getCategoryDisplayName(job.category).toLowerCase().contains(query);
                  }

                  return true;
                }).toList();

                if (filteredJobs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No se encontraron trabajos',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        if (selectedCategory != null || searchQuery.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Intenta cambiar los filtros',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                // Group jobs by category for better organization
                final groupedJobs = <JobCategory, List<Job>>{};
                for (final job in filteredJobs) {
                  groupedJobs.putIfAbsent(job.category, () => []).add(job);
                }

                return RefreshIndicator(
                  onRefresh: () => jobProvider.loadJobs(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: selectedCategory != null
                      ? filteredJobs.length
                      : groupedJobs.keys.length,
                    itemBuilder: (context, index) {
                      if (selectedCategory != null) {
                        // Show individual jobs when category is selected
                        return JobCard(job: filteredJobs[index]);
                      } else {
                        // Show grouped by category when no specific category selected
                        final category = groupedJobs.keys.elementAt(index);
                        final categoryJobs = groupedJobs[category]!;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Row(
                                children: [
                                  Container(
                                    width: 4,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: Helpers.getCategoryColor(category),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    Helpers.getCategoryDisplayName(category),
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Helpers.getCategoryColor(category),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Helpers.getCategoryColor(category).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '${categoryJobs.length}',
                                      style: TextStyle(
                                        color: Helpers.getCategoryColor(category),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ...categoryJobs.map((job) => JobCard(job: job)),
                            const SizedBox(height: 16),
                          ],
                        );
                      }
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCategorySelector(context),
        child: const Icon(Icons.filter_list),
        tooltip: 'Filtrar por categoría',
      ),
    );
  }

  void _showCategorySelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filtrar por Categoría',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                // "All categories" chip
                FilterChip(
                  label: const Text('Todas las categorías'),
                  selected: selectedCategory == null,
                  onSelected: (selected) {
                    setState(() {
                      selectedCategory = null;
                    });
                    Navigator.pop(context);
                  },
                ),
                // Category chips
                ...JobCategory.values.map((category) {
                  final isSelected = selectedCategory == category;
                  return FilterChip(
                    label: Text(Helpers.getCategoryDisplayName(category)),
                    selected: isSelected,
                    backgroundColor: Helpers.getCategoryColor(category).withOpacity(0.1),
                    selectedColor: Helpers.getCategoryColor(category),
                    onSelected: (selected) {
                      setState(() {
                        selectedCategory = selected ? category : null;
                      });
                      Navigator.pop(context);
                    },
                  );
                }),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}