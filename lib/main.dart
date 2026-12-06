
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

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
      debugShowCheckedModeBanner: false,
      title: 'VAYRO Driver',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00A86B),
        ),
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
  State<VayroSplashScreen> createState() =>
      _VayroSplashScreenState();
}

class _VayroSplashScreenState
    extends State<VayroSplashScreen>
    with TickerProviderStateMixin {

  late AnimationController _introController;
  late AnimationController _pulseController;

  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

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
      end: 1.0,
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

    Future.delayed(
      const Duration(milliseconds: 3500),
      () {
        if (!mounted) return;

        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (
              context,
              animation,
              secondaryAnimation,
            ) => const DriverHomePage(),

            transitionsBuilder: (
              context,
              animation,
              secondaryAnimation,
              child,
            ) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },

            transitionDuration:
                const Duration(milliseconds: 700),
          ),
        );
      },
    );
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
                            12 + (_pulseController.value * 25);

                        return Container(
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00D69A)
                                    .withOpacity(
                                  0.12 +
                                      (_pulseController.value * 0.20),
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
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Color(0xFF00D69A),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'MENYIAPKAN PERJALANAN...',
                style: TextStyle(
                  color: Color(0xFF00D69A),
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
  State<DriverHomePage> createState() =>
      _DriverHomePageState();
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
  // GPS LOCATION
  // ====================================================

  Future<void> _getLocation() async {

    if (_loadingLocation) return;

    setState(() {
      _loadingLocation = true;
    });

    try {

      bool serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        _showMessage(
          'Aktifkan GPS HP terlebih dahulu',
        );
        return;
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission =
            await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showMessage(
          'Izin lokasi belum diberikan',
        );
        return;
      }

      Position position =
          await Geolocator.getCurrentPosition(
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

      _showMessage(
        'Lokasi gagal diperoleh. Periksa GPS.',
      );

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
        backgroundColor: const Color(0xFF052B21),
      ),
    );
  }

  // ====================================================
  // MAP BUTTON
  // ====================================================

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
                      color: Color(0xFF00A86B),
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

      options: MapOptions(
        initialCenter: _defaultLocation,
        initialZoom: 14,
        minZoom: 3,
        maxZoom: 19,

        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all,
        ),
      ),

      children: [

        // CARTO VOYAGER MAP

        TileLayer(
          urlTemplate:
              'https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png',

          userAgentPackageName: 'com.vayro.driver',
          maxZoom: 19,
        ),

        // DRIVER LOCATION MARKER

        MarkerLayer(
          markers: [

            Marker(
              point: _currentLocation,
              width: 54,
              height: 54,

              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF00A86B),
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

        // MAP ATTRIBUTION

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

                color: _isOnline
                    ? const Color(0xFF00D69A)
                    : Colors.white70,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================
  // DRIVER WELCOME CARD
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
                color: Color(0xFF00A86B),
              ),

              const SizedBox(width: 10),

              const Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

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
                backgroundColor: _isOnline
                    ? Colors.red
                    : const Color(0xFF00A86B),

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
            children: List.generate(
              items.length,
              (index) {

                final selected =
                    _selectedIndex == index;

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
                      mainAxisAlignment:
                          MainAxisAlignment.center,

                      children: [

                        Icon(
                          items[index],

                          color: selected
                              ? const Color(0xFF00A86B)
                              : Colors.grey,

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

                            color: selected
                                ? const Color(0xFF00A86B)
                                : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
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

          // FULL SCREEN MAP

          Positioned.fill(
            child: _buildMap(),
          ),

          // TOP HEADER AND BOTTOM CARD

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),

              child: Column(
                children: [

                  // HEADER

                  _buildHeader(),

                  const Spacer(),

                  // MAP CONTROLS

                  Align(
                    alignment: Alignment.centerRight,

                    child: Column(
                      children: [

                        _mapButton(
                          icon: Icons.add,

                          onTap: () {
                            final camera =
                                _mapController.camera;

                 
