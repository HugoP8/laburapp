import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user.dart';
import '../../models/specialty.dart';
import '../../models/message.dart';
import '../../providers/auth_provider.dart';
import '../../services/messaging_service.dart';
import '../../utils/helpers.dart';
import '../messaging/chat_screen.dart';

class WorkerProfileScreen extends StatefulWidget {
  final User worker;

  const WorkerProfileScreen({super.key, required this.worker});

  @override
  State<WorkerProfileScreen> createState() => _WorkerProfileScreenState();
}

class _WorkerProfileScreenState extends State<WorkerProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final MessagingService _messagingService = MessagingService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 280,
              pinned: true,
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              flexibleSpace: FlexibleSpaceBar(
                background: _buildHeader(),
              ),
              bottom: TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                tabs: const [
                  Tab(icon: Icon(Icons.info), text: 'Información'),
                  Tab(icon: Icon(Icons.work), text: 'Especialidades'),
                  Tab(icon: Icon(Icons.star), text: 'Reseñas'),
                ],
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildInfoTab(),
            _buildSpecialtiesTab(),
            _buildReviewsTab(),
          ],
        ),
      ),
      bottomNavigationBar: _buildContactBar(),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withOpacity(0.8),
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 40), // Space for app bar
              // Profile Image
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.white,
                child: Text(
                  widget.worker.name.substring(0, 1).toUpperCase(),
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Name and Verification
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.worker.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  if (widget.worker.isVerified) ...[
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.verified,
                      color: Colors.blue,
                      size: 24,
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 8),

              // Location
              if (widget.worker.location != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.location_on, color: Colors.white70, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      widget.worker.location!,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),

              const SizedBox(height: 16),

              // Stats Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatItem(
                    widget.worker.completedJobs.toString(),
                    'Trabajos',
                    Icons.work,
                  ),
                  _buildStatItem(
                    Helpers.formatRating(widget.worker.rating),
                    'Calificación',
                    Icons.star,
                  ),
                  _buildStatItem(
                    widget.worker.specialties.length.toString(),
                    'Especialidades',
                    Icons.build,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bio Section
          if (widget.worker.bio != null) ...[
            _buildSectionTitle('Acerca de mí'),
            const SizedBox(height: 8),
            Text(
              widget.worker.bio!,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 24),
          ],

          // Contact Information
          _buildSectionTitle('Información de Contacto'),
          const SizedBox(height: 16),
          _buildInfoRow(Icons.email, 'Email', widget.worker.email),
          _buildInfoRow(Icons.phone, 'Teléfono', widget.worker.phone),
          if (widget.worker.location != null)
            _buildInfoRow(Icons.location_on, 'Ubicación', widget.worker.location!),

          const SizedBox(height: 24),

          // Member Since
          _buildSectionTitle('Miembro desde'),
          const SizedBox(height: 8),
          Text(
            Helpers.formatDate(widget.worker.joinedAt),
            style: const TextStyle(fontSize: 16),
          ),

          const SizedBox(height: 24),

          // Verification Status
          _buildSectionTitle('Estado de Verificación'),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                widget.worker.isVerified ? Icons.verified : Icons.info,
                color: widget.worker.isVerified ? Colors.green : Colors.orange,
              ),
              const SizedBox(width: 8),
              Text(
                widget.worker.isVerified
                  ? 'Perfil verificado'
                  : 'Perfil no verificado',
                style: TextStyle(
                  color: widget.worker.isVerified ? Colors.green : Colors.orange,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSpecialtiesTab() {
    if (widget.worker.specialties.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.work_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No hay especialidades registradas',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.worker.specialties.length,
      itemBuilder: (context, index) {
        final specialty = widget.worker.specialties[index];
        return _buildSpecialtyCard(specialty);
      },
    );
  }

  Widget _buildSpecialtyCard(Specialty specialty) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Specialty Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Helpers.getCategoryColor(specialty.category).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.build,
                    color: Helpers.getCategoryColor(specialty.category),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        specialty.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        Helpers.getCategoryDisplayName(specialty.category),
                        style: TextStyle(
                          color: Helpers.getCategoryColor(specialty.category),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!specialty.isAvailable)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'No disponible',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 12),

            // Description
            Text(
              specialty.description,
              style: TextStyle(color: Colors.grey[600]),
            ),

            const SizedBox(height: 16),

            // Skills
            if (specialty.skills.isNotEmpty) ...[
              Text(
                'Habilidades:',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: specialty.skills.map((skill) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      skill,
                      style: const TextStyle(fontSize: 12),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],

            // Rates
            Row(
              children: [
                if (specialty.hourlyRate != null) ...[
                  Icon(Icons.schedule, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    '${Helpers.formatCurrency(specialty.hourlyRate!)}/hora',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                if (specialty.hourlyRate != null && specialty.dailyRate != null)
                  const SizedBox(width: 16),
                if (specialty.dailyRate != null) ...[
                  Icon(Icons.today, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    '${Helpers.formatCurrency(specialty.dailyRate!)}/día',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),

            // Certifications
            if (specialty.certifications.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Certificaciones:',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              ...specialty.certifications.map((cert) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(Icons.verified, size: 16, color: Colors.green[600]),
                    const SizedBox(width: 8),
                    Expanded(child: Text(cert)),
                  ],
                ),
              )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReviewsTab() {
    // Mock reviews for demonstration
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildReviewCard(
          'María González',
          5.0,
          'Excelente trabajo, muy profesional y puntual. Recomendado al 100%.',
          DateTime.now().subtract(const Duration(days: 15)),
        ),
        _buildReviewCard(
          'Carlos Ruiz',
          4.0,
          'Buen trabajo, llegó a tiempo y terminó según lo acordado.',
          DateTime.now().subtract(const Duration(days: 30)),
        ),
        _buildReviewCard(
          'Ana Pérez',
          5.0,
          'Increíble atención al detalle. El trabajo quedó perfecto.',
          DateTime.now().subtract(const Duration(days: 45)),
        ),
      ],
    );
  }

  Widget _buildReviewCard(String reviewerName, double rating, String comment, DateTime date) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Text(
                    reviewerName.substring(0, 1).toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reviewerName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Row(
                        children: [
                          Row(children: Helpers.buildStarRating(rating, size: 14)),
                          const SizedBox(width: 8),
                          Text(
                            Helpers.formatTimeAgo(date),
                            style: TextStyle(color: Colors.grey[600], fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(comment),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _makePhoneCall(),
              icon: const Icon(Icons.phone),
              label: const Text('Llamar'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _sendMessage(),
              icon: const Icon(Icons.message),
              label: const Text('Mensaje'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _makePhoneCall() {
    Helpers.showSnackBar(
      context,
      'Función de llamada en desarrollo',
    );
  }

  void _sendMessage() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUser = authProvider.currentUser;

    if (currentUser == null) {
      Helpers.showSnackBar(
        context,
        'Debes iniciar sesión para enviar mensajes',
        isError: true,
      );
      return;
    }

    if (currentUser.id == widget.worker.id) {
      Helpers.showSnackBar(
        context,
        'No puedes enviarte mensajes a ti mismo',
        isError: true,
      );
      return;
    }

    try {
      // Create or get existing conversation
      final conversationId = await _messagingService.createConversation(
        participant1Id: currentUser.id,
        participant1Name: currentUser.name,
        participant2Id: widget.worker.id,
        participant2Name: widget.worker.name,
      );

      // Create a temporary conversation object for navigation
      final conversation = Conversation(
        id: conversationId,
        participant1Id: currentUser.id,
        participant1Name: currentUser.name,
        participant2Id: widget.worker.id,
        participant2Name: widget.worker.name,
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
}