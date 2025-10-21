import 'package:flutter/material.dart';
import 'dart:async';
import '../models/disaster_alert.dart';
import '../services/mesh_service.dart';
import '../services/authority_manager.dart';

class MeshDashboardScreen extends StatefulWidget {
  const MeshDashboardScreen({super.key});

  @override
  State<MeshDashboardScreen> createState() => _MeshDashboardScreenState();
}

class _MeshDashboardScreenState extends State<MeshDashboardScreen> {
  late StreamSubscription<DisasterAlert> _alertSubscription;
  List<DisasterAlert> _recentAlerts = [];
  Map<String, dynamic> _meshStats = {};
  List<String> _meshLogs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeMesh();
    _loadMeshData();
  }

  @override
  void dispose() {
    _alertSubscription.cancel();
    super.dispose();
  }

  Future<void> _initializeMesh() async {
    try {
      await MeshService.initialize();
      _alertSubscription = MeshService.alertStream.listen(_onAlertReceived);
      await _loadMeshData();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to initialize mesh: $e')),
        );
      }
    }
  }

  Future<void> _loadMeshData() async {
    setState(() => _isLoading = true);
    
    try {
      final stats = await MeshService.getMeshStatistics();
      final logs = await MeshService.getMeshLogs(limit: 20);
      
      setState(() {
        _meshStats = stats;
        _meshLogs = logs;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load mesh data: $e')),
        );
      }
    }
  }

  void _onAlertReceived(DisasterAlert alert) {
    setState(() {
      _recentAlerts.insert(0, alert);
      // Keep only last 10 alerts
      if (_recentAlerts.length > 10) {
        _recentAlerts = _recentAlerts.take(10).toList();
      }
    });
    
    // Show notification
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('New ${alert.levelOfRisk.name} alert received'),
        backgroundColor: _getRiskColor(alert.levelOfRisk),
        action: SnackBarAction(
          label: 'View',
          textColor: Colors.white,
          onPressed: () => _showAlertDetails(alert),
        ),
      ),
    );
  }

  Color _getRiskColor(RiskLevel level) {
    switch (level) {
      case RiskLevel.low:
        return Colors.green;
      case RiskLevel.medium:
        return Colors.orange;
      case RiskLevel.high:
        return Colors.red;
      case RiskLevel.critical:
        return Colors.red.shade900;
    }
  }

  void _showAlertDetails(DisasterAlert alert) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Alert Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ID: ${alert.alertId}'),
            Text('Risk Level: ${alert.levelOfRisk.name.toUpperCase()}'),
            Text('Location: ${alert.latitude.toStringAsFixed(4)}, ${alert.longitude.toStringAsFixed(4)}'),
            Text('Radius: ${alert.radiusMeters.toStringAsFixed(0)}m'),
            if (alert.message != null) Text('Message: ${alert.message}'),
            Text('From: ${alert.senderAuthority.name}'),
            Text('Time: ${DateTime.fromMillisecondsSinceEpoch(alert.receivedAtMillis)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mesh Network Dashboard'),
        backgroundColor: const Color(0xFF3B82F6),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMeshData,
          ),
          IconButton(
            icon: const Icon(Icons.clear_all),
            onPressed: _clearLogs,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMeshStatusCard(),
                  const SizedBox(height: 16),
                  _buildStatisticsCard(),
                  const SizedBox(height: 16),
                  _buildRecentAlertsCard(),
                  const SizedBox(height: 16),
                  _buildMeshLogsCard(),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _sendTestAlert,
        icon: const Icon(Icons.send),
        label: const Text('Send Test Alert'),
        backgroundColor: const Color(0xFF3B82F6),
      ),
    );
  }

  Widget _buildMeshStatusCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.wifi,
                  color: _meshStats['connectedDevices'] > 0 
                      ? Colors.green 
                      : Colors.orange,
                ),
                const SizedBox(width: 8),
                Text(
                  'Mesh Network Status',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _meshStats['status'] ?? 'Unknown',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: _meshStats['connectedDevices'] > 0 
                    ? Colors.green 
                    : Colors.orange,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text('Device: ${_meshStats['deviceName'] ?? 'Unknown'}'),
            Text('Advertising: ${_meshStats['isAdvertising'] ? 'Active' : 'Inactive'}'),
            Text('Discovery: ${_meshStats['isDiscovering'] ? 'Active' : 'Inactive'}'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Network Statistics',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  'Connected',
                  '${_meshStats['connectedDevices'] ?? 0}',
                  Icons.devices,
                  Colors.blue,
                ),
                _buildStatItem(
                  'Discovered',
                  '${_meshStats['discoveredDevices'] ?? 0}',
                  Icons.search,
                  Colors.orange,
                ),
                _buildStatItem(
                  'Alerts',
                  '${_meshStats['totalAlerts'] ?? 0}',
                  Icons.warning,
                  Colors.red,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildRecentAlertsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Alerts',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (_recentAlerts.isNotEmpty)
                  TextButton(
                    onPressed: () => _showAllAlerts(),
                    child: const Text('View All'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (_recentAlerts.isEmpty)
              const Text('No recent alerts')
            else
              ..._recentAlerts.take(3).map((alert) => _buildAlertItem(alert)),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertItem(DisasterAlert alert) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getRiskColor(alert.levelOfRisk),
          child: Icon(
            Icons.warning,
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text('${alert.levelOfRisk.name.toUpperCase()} Alert'),
        subtitle: Text(
          '${alert.latitude.toStringAsFixed(2)}, ${alert.longitude.toStringAsFixed(2)}',
        ),
        trailing: Text(
          _formatTime(alert.receivedAtMillis),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        onTap: () => _showAlertDetails(alert),
      ),
    );
  }

  Widget _buildMeshLogsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Mesh Activity Logs',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextButton(
                  onPressed: () => _showAllLogs(),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_meshLogs.isEmpty)
              const Text('No activity logs')
            else
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListView.builder(
                  itemCount: _meshLogs.length,
                  itemBuilder: (context, index) {
                    final log = _meshLogs[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      child: Text(
                        log,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontFamily: 'monospace',
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatTime(int milliseconds) {
    final now = DateTime.now();
    final alertTime = DateTime.fromMillisecondsSinceEpoch(milliseconds);
    final difference = now.difference(alertTime);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  void _showAllAlerts() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('All Recent Alerts'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: ListView.builder(
            itemCount: _recentAlerts.length,
            itemBuilder: (context, index) {
              final alert = _recentAlerts[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getRiskColor(alert.levelOfRisk),
                  child: Icon(Icons.warning, color: Colors.white),
                ),
                title: Text('${alert.levelOfRisk.name.toUpperCase()} Alert'),
                subtitle: Text(alert.message ?? 'No message'),
                trailing: Text(_formatTime(alert.receivedAtMillis)),
                onTap: () {
                  Navigator.pop(context);
                  _showAlertDetails(alert);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAllLogs() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mesh Activity Logs'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: ListView.builder(
            itemCount: _meshLogs.length,
            itemBuilder: (context, index) {
              final log = _meshLogs[index];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  log,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _sendTestAlert() {
    final alert = DisasterAlert(
      alertId: 'test-${DateTime.now().millisecondsSinceEpoch}',
      latitude: 37.7749, // San Francisco
      longitude: -122.4194,
      radiusMeters: 1000,
      levelOfRisk: RiskLevel.medium,
      message: 'Test alert from mesh dashboard',
      receivedAtMillis: DateTime.now().millisecondsSinceEpoch,
      senderAuthority: Authority.admin,
      targetAuthority: Authority.all,
    );

    MeshService.sendAlert(alert).then((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Test alert sent to mesh network')),
      );
    }).catchError((e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send test alert: $e')),
      );
    });
  }

  void _clearLogs() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Logs'),
        content: const Text('Are you sure you want to clear all mesh logs?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              MeshService.clearLogs().then((_) {
                _loadMeshData();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Logs cleared')),
                );
              });
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}
