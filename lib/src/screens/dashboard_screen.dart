import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../services/api_client.dart';
import '../services/authority_manager.dart';
import '../services/mesh_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.api});
  final ApiClient api;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _currentTime = '';
  bool _isOnline = true;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _checkUserRole();
    // Update time every second
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        _updateTime();
        return true;
      }
      return false;
    });
  }

  Future<void> _checkUserRole() async {
    // Check if user is admin using AuthorityManager
    final isAdmin = await AuthorityManager.isAdmin();
    setState(() {
      _isAdmin = isAdmin;
    });
    
    // Mesh network is already initialized during login, just check status
    print('Dashboard loaded - User is ${isAdmin ? "admin" : "user"} with mesh network ready');
  }

  void _updateTime() {
    setState(() {
      _currentTime = DateTime.now().toString().substring(11, 19);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flood Safety Portal'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _currentTime,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  DateTime.now().toString().substring(0, 10),
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          if (_isAdmin)
            IconButton(
              icon: const Icon(Icons.person),
              onPressed: _switchToUserMode,
              tooltip: 'Switch to User Mode',
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              widget.api.authToken = null;
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue[600]!, Colors.blue[800]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isAdmin ? 'Welcome to Pravha Admin Panel' : 'Welcome to Pravha',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isAdmin 
                        ? 'Monitor and manage emergency SOS requests from citizens via mesh network'
                        : 'Stay informed about flood conditions and emergency resources in your area',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                  if (_isAdmin) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.green),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.wifi, color: Colors.green, size: 16),
                          const SizedBox(width: 4),
                          const Text(
                            'Mesh Network Active',
                            style: TextStyle(
                              color: Colors.green,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _isOnline ? Colors.green : Colors.red,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _isOnline ? Icons.wifi : Icons.wifi_off,
                              size: 16,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _isOnline ? 'Online' : 'Offline',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Emergency Actions Section
            const Text(
              '🚨 Emergency Actions',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            
            Row(
              children: [
                Expanded(
                  child: _buildEmergencyButton(
                    '🏥 Find Shelters',
                    Colors.green,
                    () => Navigator.pushNamed(context, '/shelters'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildEmergencyButton(
                    '🛡️ Safety Guide',
                    Colors.orange,
                    () => Navigator.pushNamed(context, '/precautions'),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            Row(
              children: [
                Expanded(
                  child: _buildEmergencyButton(
                    '🗺️ GIS Map',
                    Colors.blue,
                    () => Navigator.pushNamed(context, '/gis'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildEmergencyButton(
                    '🆘 Send SOS',
                    Colors.red,
                    () => Navigator.pushNamed(context, '/sos'),
                  ),
                ),
              ],
            ),
            
            if (_isAdmin) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildEmergencyButton(
                      '🆘 SOS Management',
                      Colors.red,
                      () => Navigator.pushNamed(context, '/admin_sos'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildEmergencyButton(
                      '🗺️ GIS Mapping',
                      Colors.blue,
                      () => Navigator.pushNamed(context, '/gis'),
                    ),
                  ),
                ],
              ),
            ],
            
            const SizedBox(height: 24),
            
            // Quick Access Section
            const Text(
              'Quick Access',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
              children: [
                _buildDashboardTile(
                  context,
                  'Alerts',
                  Icons.warning,
                  Colors.red,
                  '/alerts',
                ),
                if (_isAdmin)
                  _buildDashboardTile(
                    context,
                    'Mesh Network',
                    Icons.wifi,
                    const Color(0xFF3B82F6),
                    '/mesh_dashboard',
                  )
                else
                  _buildDashboardTile(
                    context,
                    'Emergency Kit',
                    Icons.medical_services,
                    Colors.green,
                    '/precautions',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyButton(String text, Color color, VoidCallback onTap) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Center(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardTile(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    String route,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }


  Future<void> _switchToUserMode() async {
    try {
      await AuthorityManager.switchToUser();
      setState(() {
        _isAdmin = false;
      });
      
      // Reinitialize mesh network for user
      await MeshService.initialize();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Switched to user mode - Basic mesh network functionality'),
          backgroundColor: Colors.blue,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to switch to user mode: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}