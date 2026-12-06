
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

const Color vayroGreen = Color(0xFF00A86B);
const Color vayroDark = Color(0xFF052B21);
const Color vayroGlow = Color(0xFF00D69A);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VayroDriverApp());
}

// ======================================================
// APP
// ======================================================

class VayroDriverApp extends StatelessWidget {
  const VayroDriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VAYRO Driver',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: vayroGreen),
      ),
      home: const VayroSplashScreen(),
    );
  }
}

// ======================================================
// SPLASH SCREEN
// ======================================================

class VayroSplashScreen extends StatefulWidget {
  const VayroSplashScreen({super.key});

  @override
  State<VayroSplashScreen> createState() => _VayroSplashScreenState();
}

class _VayroSplashScreenState extends State<VayroSplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _pulseController;

  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _introController,
      curve: Curves.easeIn,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.65,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: Curves.elasticOut,
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: Curves.easeOutCubic,
      ),
    );

    _introController.forward();
    _pulseController.repeat(reverse: true);

    Future.delayed(const Duration(milliseconds: 3500), () {
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, animation, secondaryAnimation) =>
              const DriverHomePage(),
          transitionsBuilder:
              (_, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 700),
        ),
      );
    });
  }

  @override
  void dispose() {
    _introController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF031C16),
              Color(0xFF052B21),
              Color(0xFF010B09),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        final glow =
                            12.0 + (_pulseController.value * 25.0);

                        return Container(
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: vayroGlow.withOpacity(
                                  0.12 + (_pulseController.value * 0.20),
                                ),
                                blurRadius: glow,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: child,
                        );
                      },
                      child: Image.asset(
                        'assets/images/vayro_logo.png',
                        width: 310,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 55),
              const SizedBox(
                width: 27,
                height: 27,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(vayroGlow),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'MENYIAPKAN PERJALANAN...',
                style: TextStyle(
                  color: vayroGlow,
                  fontSize: 10,
                  letterSpacing: 2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================================================
// DRIVER HOME PAGE
// ======================================================

class DriverHomePage extends StatefulWidget {
  const DriverHomePage({super.key});

  @override
  State<DriverHomePage> createState() => _DriverHomePageState();
}

class _DriverHomePageState extends State<DriverHomePage> {
  final MapController _mapController = MapController();

  static const LatLng _defaultLocation =
      LatLng(-6.200000, 106.816666);

  LatLng _currentLocation = _defaultLocation;

  bool _isOnline = false;
  bool _loadingLocation = false;
  int _selectedIndex = 0;

  // ====================================================
  // GPS
  // ====================================================

  Future<void> _getLocation() async {
    if (_loadingLocation) return;

    setState(() {
      _loadingLocation = true;
    });

    try {
      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        _showMessage('Aktifkan GPS HP terlebih dahulu');
        return;
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showMessage('Izin lokasi belum diberikan');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final location = LatLng(
        position.latitude,
        position.longitude,
      );

      if (!mounted) return;

      setState(() {
        _currentLocation = location;
      });

      _mapController.move(location, 16);
    } catch (e) {
      _showMessage('Lokasi gagal diperoleh. Periksa GPS.');
    } finally {
      if (mounted) {
        setState(() {
          _loadingLocation = false;
        });
      }
    }
  }

  // ====================================================
  // MESSAGE
  // ====================================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: vayroDark,
      ),
    );
  }

  // ====================================================
  // MAP CONTROLS
  // ====================================================

  void _zoomIn() {
    final camera = _mapController.camera;
    final double newZoom =
        (camera.zoom + 1).clamp(3.0, 19.0).toDouble();

    _mapController.move(camera.center, newZoom);
  }

  void _zoomOut() {
    final camera = _mapController.camera;
    final double newZoom =
        (camera.zoom - 1).clamp(3.0, 19.0).toDouble();

    _mapController.move(camera.center, newZoom);
  }

  Widget _mapButton({
    required IconData icon,
    required VoidCallback onTap,
    bool loading = false,
  }) {
    return Material(
      color: Colors.white,
      elevation: 4,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: loading ? null : onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: loading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: vayroGreen,
                    ),
                  )
                : Icon(
                    icon,
                    color: Colors.black87,
                    size: 25,
                  ),
          ),
        ),
      ),
    );
  }

  // ====================================================
  // MAP
  // ====================================================

  Widget _buildMap() {
    return FlutterMap(
      mapController: _mapController,
      options: const MapOptions(
        initialCenter: _defaultLocation,
        initialZoom: 14,
        minZoom: 3,
        maxZoom: 19,
        interactionOptions: InteractionOptions(
          flags: InteractiveFlag.all,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate:
              'https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.vayro.driver',
          maxZoom: 19,
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: _currentLocation,
              width: 54,
              height: 54,
              child: Container(
                decoration: BoxDecoration(
                  color: vayroGreen,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 4,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.navigation,
                  color: Colors.white,
                  size: 25,
                ),
              ),
            ),
          ],
        ),
        RichAttributionWidget(
          attributions: [
            TextSourceAttribution(
              '© OpenStreetMap contributors © CARTO',
            ),
          ],
        ),
      ],
    );
  }

  // ====================================================
  // HEADER
  // ====================================================

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF052B21),
            Color(0xFF031A15),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Image.asset(
              'assets/images/vayro_logo.png',
              height: 45,
              alignment: Alignment.centerLeft,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: _isOnline
                  ? Colors.green.withOpacity(0.18)
                  : Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _isOnline ? 'ONLINE' : 'OFFLINE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: _isOnline ? vayroGlow : Colors.white70,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================
  // WELCOME CARD
  // ====================================================

  Widget _buildWelcomeCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_circle,
                size: 38,
                color: vayroGreen,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selamat datang, Driver!',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Siap menerima perjalanan?',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  _isOnline = !_isOnline;
                });

                _showMessage(
                  _isOnline
                      ? 'Mode online demo aktif'
                      : 'Mode offline aktif',
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    _isOnline ? Colors.red : vayroGreen,
                foregroundColor: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                _isOnline
                    ? 'BERHENTI MENERIMA ORDER'
                    : 'MULAI MENERIMA ORDER',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================
  // BOTTOM NAVIGATION
  // ====================================================

  Widget _buildBottomNavigation() {
    final items = [
      Icons.home_rounded,
      Icons.receipt_long_rounded,
      Icons.account_balance_wallet_rounded,
      Icons.person_rounded,
    ];

    final labels = [
      'Beranda',
      'Aktivitas',
      'Saldo',
      'Profil',
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 65,
          child: Row(
            children: List.generate(items.length, (index) {
              final selected = _selectedIndex == index;

              return Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedIndex = index;
                    });

                    if (index != 0) {
                      _showMessage(
                        '${labels[index]} belum terhubung ke server',
                      );
                    }
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        items[index],
                        color: selected ? vayroGreen : Colors.grey,
                        size: 24,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        labels[index],
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: selected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: selected ? vayroGreen : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  // ====================================================
  // MAIN BUILD
  // ====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: _buildMap(),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildHeader(),
                  const Spacer(),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Column(
                      children: [
                        _mapButton(
                          icon: Icons.add,
                          onTap: _zoomIn,
                        ),
                        const SizedBox(height: 9),
                        _mapButton(
                          icon: Icons.remove,
                          onTap: _zoomOut,
                        ),
                        const SizedBox(height: 9),
                        _mapButton(
                          icon: Icons.my_location,
                          onTap: _getLocation,
                          loading: _loadingLocation,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildWelcomeCard(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }
}
