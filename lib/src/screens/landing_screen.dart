import 'package:flutter/material.dart';
import 'dart:math' as math;

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> with TickerProviderStateMixin {
  late AnimationController _waveController;
  late AnimationController _statsController;
  late AnimationController _featureController;
  
  int _currentFeature = 0;
  int _livesSaved = 0;
  int _alertsSent = 0;
  int _coverage = 0;
  double _accuracy = 0.0;

  final List<Map<String, dynamic>> _features = [
    {
      'icon': '🤖',
      'title': 'AI-Powered Prediction',
      'description': 'Advanced machine learning models predict flood risks with 86.5% accuracy up to 48 hours in advance',
      'color': const Color(0xFF3B82F6),
    },
    {
      'icon': '🚨',
      'title': 'Real-time Alerts',
      'description': 'Instant multi-channel notifications via SMS, email, and mobile push notifications',
      'color': const Color(0xFFEF4444),
    },
    {
      'icon': '🗺️',
      'title': 'GIS Mapping',
      'description': 'Interactive maps showing flood zones, evacuation routes, and real-time sensor data',
      'color': const Color(0xFF10B981),
    },
    {
      'icon': '🏥',
      'title': 'Emergency Response',
      'description': 'Automated coordination with emergency services and evacuation center management',
      'color': const Color(0xFFF59E0B),
    },
  ];

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();
    
    _statsController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _featureController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();

    _featureController.addListener(() {
      setState(() {
        _currentFeature = (_featureController.value * _features.length).floor() % _features.length;
      });
    });

    _animateStats();
  }

  void _animateStats() async {
    await Future.delayed(const Duration(milliseconds: 1000));
    _statsController.forward();
    
    _statsController.addListener(() {
      setState(() {
        _livesSaved = (12500 * _statsController.value).round();
        _alertsSent = (45000 * _statsController.value).round();
        _coverage = (95 * _statsController.value).round();
        _accuracy = (86.5 * _statsController.value);
      });
    });
  }

  @override
  void dispose() {
    _waveController.dispose();
    _statsController.dispose();
    _featureController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0ea5e9),
              Color(0xFF0284c7),
              Color(0xFF0369a1),
              Color(0xFF075985),
              Color(0xFF0c4a6e),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // Animated background waves
            _buildAnimatedWaves(),
            // Main content
            SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    _buildHeroSection(),
                    const SizedBox(height: 60),
                    _buildFeaturesSection(),
                    const SizedBox(height: 60),
                    _buildImpactSection(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedWaves() {
    return AnimatedBuilder(
      animation: _waveController,
      builder: (context, child) {
        return Stack(
          children: [
            // Wave 1
            Positioned(
              top: -100 + (50 * math.sin(_waveController.value * 2 * math.pi)),
              left: -100 + (30 * math.cos(_waveController.value * 2 * math.pi)),
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
            ),
            // Wave 2
            Positioned(
              top: 100 + (40 * math.sin(_waveController.value * 2 * math.pi + math.pi)),
              right: -150 + (20 * math.cos(_waveController.value * 2 * math.pi)),
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),
            // Wave 3
            Positioned(
              bottom: -100 + (60 * math.sin(_waveController.value * 2 * math.pi + math.pi / 2)),
              left: -80 + (40 * math.cos(_waveController.value * 2 * math.pi)),
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.1),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeroSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        children: [
          // Main title
          const Text(
            'Pravha',
            style: TextStyle(
              color: Colors.white,
              fontSize: 48,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'AI-Powered Flood Management',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w500,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Advanced machine learning models predict flood risks with 86.5% accuracy up to 48 hours in advance, saving lives through early warning and efficient emergency response coordination.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              height: 1.6,
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          // Action buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/signup'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 8,
                  ),
                  child: const Text(
                    'Get Started',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/login'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Colors.white, width: 2),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Sign In',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          // Stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('${_livesSaved.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}+', 'Lives Saved'),
              _buildStatItem('$_coverage%', 'Area Coverage'),
              _buildStatItem('${_accuracy.toStringAsFixed(1)}%', 'Prediction Accuracy'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturesSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'Powerful Features',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Comprehensive flood management tools for citizens and government agencies',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF6B7280),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          SizedBox(
            height: 200,
            child: PageView.builder(
              itemCount: _features.length,
              onPageChanged: (index) {
                setState(() {
                  _currentFeature = index;
                });
              },
              itemBuilder: (context, index) {
                final feature = _features[index];
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: _currentFeature == index 
                        ? Border.all(color: feature['color'], width: 2)
                        : null,
                  ),
                  child: Column(
                    children: [
                      Text(
                        feature['icon'],
                        style: const TextStyle(fontSize: 48),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        feature['title'],
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1F2937),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        feature['description'],
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _features.length,
              (index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _currentFeature == index 
                      ? const Color(0xFF3B82F6)
                      : Colors.grey.withOpacity(0.3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImpactSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1F2937), Color(0xFF374151)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            'Making a Real Impact',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Pravha has been deployed across multiple regions, providing critical flood management capabilities that have saved thousands of lives and prevented millions in property damage.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildImpactStat('${_alertsSent.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}+', 'Alerts Sent'),
              _buildImpactStat('₹2.5Cr+', 'Damage Prevented'),
              _buildImpactStat('24-48hrs', 'Early Warning'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImpactStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF3B82F6),
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}


