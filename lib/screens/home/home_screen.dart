import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/job_provider.dart';
import '../../models/user.dart';
import '../jobs/jobs_screen.dart';
import '../jobs/my_jobs_screen.dart';
import '../profile/profile_screen.dart';
import '../jobs/create_job_screen.dart';
import '../workers/workers_directory_screen.dart';
import '../messaging/conversations_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<JobProvider>(context, listen: false).loadJobs();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final List<Widget> pages = [
      const JobsScreen(),
      const WorkersDirectoryScreen(),
      const ConversationsScreen(),
      if (user.userType == UserType.employer || user.userType == UserType.both)
        const MyJobsScreen(),
      const ProfileScreen(),
    ];

    final List<BottomNavigationBarItem> bottomNavItems = [
      const BottomNavigationBarItem(
        icon: Icon(Icons.work),
        label: 'Trabajos',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.people),
        label: 'Trabajadores',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.message),
        label: 'Mensajes',
      ),
      if (user.userType == UserType.employer || user.userType == UserType.both)
        const BottomNavigationBarItem(
          icon: Icon(Icons.business_center),
          label: 'Mis Trabajos',
        ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.person),
        label: 'Perfil',
      ),
    ];

    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF1976D2),
        unselectedItemColor: Colors.grey,
        items: bottomNavItems,
      ),
      floatingActionButton: _shouldShowFAB(user)
          ? FloatingActionButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const CreateJobScreen(),
                  ),
                );
              },
              backgroundColor: const Color(0xFF1976D2),
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  bool _shouldShowFAB(User user) {
    if (user.userType == UserType.worker) return false;

    if (user.userType == UserType.employer) return true;

    if (user.userType == UserType.both) {
      // Show FAB on "Mis Trabajos" tab (index 3 now with the new Workers and Messages tabs)
      return _currentIndex == 3;
    }

    return false;
  }
}