import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user.dart';
import '../../models/job.dart';
import '../../models/specialty.dart';
import '../../providers/auth_provider.dart';
import '../../utils/helpers.dart';
import '../../models/message.dart';
import '../../services/messaging_service.dart';
import 'worker_profile_screen.dart';
import '../messaging/chat_screen.dart';

class WorkersDirectoryScreen extends StatefulWidget {
  const WorkersDirectoryScreen({super.key});

  @override
  State<WorkersDirectoryScreen> createState() => _WorkersDirectoryScreenState();
}

class _WorkersDirectoryScreenState extends State<WorkersDirectoryScreen> {
  JobCategory? selectedCategory;
  String searchQuery = '';
  final _searchController = TextEditingController();
  final MessagingService _messagingService = MessagingService();
  List<User> _mockWorkers = [];

  @override
  void initState() {
    super.initState();
    _loadMockWorkers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadMockWorkers() {
    // Mock data for workers with specialties
    _mockWorkers = [
      User(
        id: 'worker_1',
        name: 'Carlos Mendoza',
        email: 'carlos@example.com',
        phone: '+52 55 1234 5678',
        userType: UserType.worker,
        location: 'Ciudad de México',
        bio: 'Pintor profesional con 10 años de experiencia. Especializado en obra fina y decoración.',
        rating: 4.8,
        completedJobs: 45,
        isVerified: true,
        joinedAt: DateTime.now().subtract(const Duration(days: 365)),
        specialties: [
          Specialty(
            id: 'spec_1',
            name: 'Pintura Residencial',
            description: 'Pintura de interiores y exteriores para casas',
            category: JobCategory.pintura,
            skills: ['Pintura con rodillo', 'Pintura con brocha', 'Texturizados'],
            hourlyRate: 150.0,
            dailyRate: 1200.0,
            portfolio: 'https://example.com/portfolio',
            certifications: ['Curso de Pintura Profesional'],
          ),
          Specialty(
            id: 'spec_2',
            name: 'Obra Fina',
            description: 'Acabados de alta calidad y detalles decorativos',
            category: JobCategory.pintura,
            skills: ['Estuco', 'Marmoleado', 'Pintura artística'],
            hourlyRate: 200.0,
            dailyRate: 1600.0,
          ),
        ],
      ),
      User(
        id: 'worker_2',
        name: 'Ana García',
        email: 'ana@example.com',
        phone: '+52 55 9876 5432',
        userType: UserType.worker,
        location: 'Guadalajara',
        bio: 'Plomera certificada con experiencia en instalaciones residenciales y comerciales.',
        rating: 4.9,
        completedJobs: 38,
        isVerified: true,
        joinedAt: DateTime.now().subtract(const Duration(days: 200)),
        specialties: [
          Specialty(
            id: 'spec_3',
            name: 'Instalaciones Hidráulicas',
            description: 'Instalación y reparación de tuberías y conexiones',
            category: JobCategory.plomeria,
            skills: ['Soldadura', 'PVC', 'Cobre', 'Detección de fugas'],
            hourlyRate: 180.0,
            dailyRate: 1440.0,
            certifications: ['Certificación en Plomería'],
          ),
        ],
      ),
      User(
        id: 'worker_3',
        name: 'Roberto Silva',
        email: 'roberto@example.com',
        phone: '+52 55 5555 1234',
        userType: UserType.worker,
        location: 'Monterrey',
        bio: 'Electricista industrial con especialización en sistemas de alta tensión.',
        rating: 4.7,
        completedJobs: 62,
        isVerified: true,
        joinedAt: DateTime.now().subtract(const Duration(days: 500)),
        specialties: [
          Specialty(
            id: 'spec_4',
            name: 'Instalaciones Eléctricas',
            description: 'Instalación eléctrica residencial y comercial',
            category: JobCategory.electricidad,
            skills: ['Cableado', 'Tableros', 'Contactos', 'Iluminación'],
            hourlyRate: 170.0,
            dailyRate: 1360.0,
          ),
          Specialty(
            id: 'spec_5',
            name: 'Sistemas Industriales',
            description: 'Mantenimiento de sistemas eléctricos industriales',
            category: JobCategory.electricidad,
            skills: ['Motores', 'Transformadores', 'Control industrial'],
            hourlyRate: 250.0,
            dailyRate: 2000.0,
            certifications: ['Certificación en Electricidad Industrial'],
          ),
        ],
      ),
      User(
        id: 'worker_4',
        name: 'María López',
        email: 'maria@example.com',
        phone: '+52 55 7777 8888',
        userType: UserType.worker,
        location: 'Puebla',
        bio: 'Jardinera paisajista especializada en diseño de jardines y mantenimiento.',
        rating: 4.6,
        completedJobs: 28,
        isVerified: false,
        joinedAt: DateTime.now().subtract(const Duration(days: 120)),
        specialties: [
          Specialty(
            id: 'spec_6',
            name: 'Diseño de Jardines',
            description: 'Creación y diseño de espacios verdes',
            category: JobCategory.jardineria,
            skills: ['Diseño paisajístico', 'Plantas ornamentales', 'Riego'],
            hourlyRate: 120.0,
            dailyRate: 960.0,
          ),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Directorio de Trabajadores'),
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
                hintText: 'Buscar trabajadores o especialidades...',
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

          // Workers List
          Expanded(
            child: _buildWorkersList(),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkersList() {
    // Filter workers by category and search query
    final filteredWorkers = _mockWorkers.where((worker) {
      // Category filter
      if (selectedCategory != null) {
        final hasSpecialtyInCategory = worker.specialties.any(
          (specialty) => specialty.category == selectedCategory,
        );
        if (!hasSpecialtyInCategory) return false;
      }

      // Search filter
      if (searchQuery.isNotEmpty) {
        final query = searchQuery.toLowerCase();
        final matchesName = worker.name.toLowerCase().contains(query);
        final matchesBio = worker.bio?.toLowerCase().contains(query) ?? false;
        final matchesLocation = worker.location?.toLowerCase().contains(query) ?? false;
        final matchesSpecialty = worker.specialties.any((specialty) =>
            specialty.name.toLowerCase().contains(query) ||
            specialty.description.toLowerCase().contains(query) ||
            specialty.skills.any((skill) => skill.toLowerCase().contains(query)));

        if (!matchesName && !matchesBio && !matchesLocation && !matchesSpecialty) {
          return false;
        }
      }

      return true;
    }).toList();

    if (filteredWorkers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_search,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No se encontraron trabajadores',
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

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: filteredWorkers.length,
      itemBuilder: (context, index) {
        final worker = filteredWorkers[index];
        return _buildWorkerCard(worker);
      },
    );
  }

  Widget _buildWorkerCard(User worker) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _navigateToWorkerProfile(worker),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Profile Avatar
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: Text(
                      worker.name.substring(0, 1).toUpperCase(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Worker Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                worker.name,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (worker.isVerified)
                              const Icon(
                                Icons.verified,
                                color: Colors.blue,
                                size: 20,
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        if (worker.location != null)
                          Row(
                            children: [
                              Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                              const SizedBox(width: 4),
                              Text(
                                worker.location!,
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Row(
                              children: Helpers.buildStarRating(worker.rating, size: 16),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              Helpers.formatRating(worker.rating),
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Text(
                              '${worker.completedJobs} trabajos',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              if (worker.bio != null) ...[
                const SizedBox(height: 12),
                Text(
                  worker.bio!,
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              // Specialties
              if (worker.specialties.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: worker.specialties.take(3).map((specialty) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Helpers.getCategoryColor(specialty.category).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Helpers.getCategoryColor(specialty.category).withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        specialty.name,
                        style: TextStyle(
                          color: Helpers.getCategoryColor(specialty.category),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (worker.specialties.length > 3)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '+${worker.specialties.length - 3} especialidades más',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],

              // Hourly Rate (if available)
              if (worker.specialties.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.attach_money, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      'Desde ${Helpers.formatCurrency(_getMinHourlyRate(worker))} por hora',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],

              // Contact Button
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _contactWorker(worker),
                      icon: const Icon(Icons.message),
                      label: const Text('Contactar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: () => _navigateToWorkerProfile(worker),
                    child: const Text('Ver Perfil'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _getMinHourlyRate(User worker) {
    if (worker.specialties.isEmpty) return 0;
    final rates = worker.specialties
        .where((s) => s.hourlyRate != null)
        .map((s) => s.hourlyRate!)
        .toList();
    if (rates.isEmpty) return 0;
    return rates.reduce((min, rate) => rate < min ? rate : min);
  }

  void _contactWorker(User worker) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUser = authProvider.currentUser;

    if (currentUser == null) {
      Helpers.showSnackBar(
        context,
        'Debes iniciar sesión para contactar trabajadores',
        isError: true,
      );
      return;
    }

    if (currentUser.id == worker.id) {
      Helpers.showSnackBar(
        context,
        'No puedes contactarte a ti mismo',
        isError: true,
      );
      return;
    }

    try {
      // Create or get existing conversation
      final conversationId = await _messagingService.createConversation(
        participant1Id: currentUser.id,
        participant1Name: currentUser.name,
        participant2Id: worker.id,
        participant2Name: worker.name,
      );

      // Create a temporary conversation object for navigation
      final conversation = Conversation(
        id: conversationId,
        participant1Id: currentUser.id,
        participant1Name: currentUser.name,
        participant2Id: worker.id,
        participant2Name: worker.name,
        lastMessageAt: DateTime.now(),
      );

      // Navigate to chat screen
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ChatScreen(conversation: conversation),
        ),
      );
    } catch (e) {
      Helpers.showSnackBar(
        context,
        'Error al crear la conversación',
        isError: true,
      );
    }
  }

  void _navigateToWorkerProfile(User worker) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => WorkerProfileScreen(worker: worker),
      ),
    );
  }
}