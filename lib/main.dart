
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

const emerald = Color(0xFF009B72);
const darkGreen = Color(0xFF006B50);
const backgroundDark = Color(0xFF071510);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VayroApp());
}

// ==========================================
// MAIN APP
// ==========================================

class VayroApp extends StatelessWidget {
  const VayroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VAYRO Driver',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: emerald,
        ),
      ),
      home: const VayroSplashScreen(),
    );
  }
}

// ==========================================
// SPLASH SCREEN
// ==========================================

class VayroSplashScreen extends StatefulWidget {
  const VayroSplashScreen({super.key});

  @override
  State<VayroSplashScreen> createState() =>
      _VayroSplashScreenState();
}

class _VayroSplashScreenState
    extends State<VayroSplashScreen> {
  double opacity = 0;
  double logoSize = 65;

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        opacity = 1;
        logoSize = 105;
      });
    });

    Future.delayed(const Duration(milliseconds: 2500), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const DriverHome(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundDark,
      body: Center(
        child: AnimatedOpacity(
          opacity: opacity,
          duration: const Duration(milliseconds: 900),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutBack,
                width: logoSize,
                height: logoSize,
                decoration: BoxDecoration(
                  color: emerald,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: emerald.withOpacity(0.4),
                      blurRadius: 30,
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    'V',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 65,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                'VAYRO',
                style: TextStyle(
                  color: Color(0xFF00C896),
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 8,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'DRIVER PARTNER',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 55),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  color: Color(0xFF00C896),
                  strokeWidth: 3,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Mempersiapkan perjalanan Anda...',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// DRIVER HOME
// ==========================================

class DriverHome extends StatefulWidget {
  const DriverHome({super.key});

  @override
  State<DriverHome> createState() => _DriverHomeState();
}

class _DriverHomeState extends State<DriverHome> {
  bool online = false;
  bool autoAccept = false;
  bool loadingLocation = false;

  int selectedTab = 0;
  int trips = 0;

  double balance = 0;

  LatLng driverLocation =
      const LatLng(-6.2088, 106.8456);

  final MapController mapController = MapController();

  StreamSubscription<Position>? positionStream;

  @override
  void initState() {
    super.initState();
    getLocation();
  }

  // ========================================
  // GPS
  // ========================================

  Future<void> getLocation() async {
    setState(() => loadingLocation = true);

    try {
      bool enabled =
          await Geolocator.isLocationServiceEnabled();

      if (!enabled) {
        if (mounted) {
          setState(() => loadingLocation = false);
        }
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
        if (mounted) {
          setState(() => loadingLocation = false);
        }
        return;
      }

      Position position =
          await Geolocator.getCurrentPosition();

      if (!mounted) return;

      setState(() {
        driverLocation = LatLng(
          position.latitude,
          position.longitude,
        );
        loadingLocation = false;
      });

      mapController.move(driverLocation, 16);

      await positionStream?.cancel();

      positionStream = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      ).listen((Position p) {
        if (!mounted) return;

        setState(() {
          driverLocation = LatLng(
            p.latitude,
            p.longitude,
          );
        });
      });
    } catch (e) {
      if (mounted) {
        setState(() => loadingLocation = false);
      }
    }
  }

  // ========================================
  // ONLINE / OFFLINE
  // ========================================

  void toggleOnline() {
    setState(() {
      online = !online;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          online
              ? 'Kamu sekarang ONLINE'
              : 'Kamu sekarang OFFLINE',
        ),
        backgroundColor: online ? emerald : Colors.black87,
      ),
    );
  }

  @override
  void dispose() {
    positionStream?.cancel();
    mapController.dispose();
    super.dispose();
  }

  // ========================================
  // MAIN SCREEN
  // ========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: selectedTab == 0
          ? buildMapHome()
          : selectedTab == 4
              ? buildProfile()
              : buildOtherPage(),
    );
  }

  // ========================================
  // GPS MAP DASHBOARD
  // ========================================

  Widget buildMapHome() {
    return Stack(
      children: [
        Positioned.fill(
          child: FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: driverLocation,
              initialZoom: 15,
              minZoom: 4,
              maxZoom: 19,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.vayro.driver',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: driverLocation,
                    width: 55,
                    height: 55,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: emerald,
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
                        color: emerald,
                        size: 30,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // TOP MENU
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                roundButton(
                  Icons.menu,
                  () => setState(() => selectedTab = 4),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.notifications_none,
                    color: darkGreen,
                  ),
                ),
              ],
            ),
          ),
        ),

        // MAP CONTROLS
        Positioned(
          right: 16,
          top: 115,
          child: Column(
            children: [
              roundButton(
                Icons.my_location,
                getLocation,
              ),
              const SizedBox(height: 12),
              roundButton(
                Icons.refresh,
                () => mapController.move(
                  driverLocation,
                  16,
                ),
              ),
            ],
          ),
        ),

        // BOTTOM DASHBOARD
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: toggleOnline,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: online ? emerald : Colors.black87,
                      borderRadius: BorderRadius.circular(40),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          online
                              ? Icons.toggle_on
                              : Icons.power_settings_new,
                          color: Colors.white,
                          size: 27,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          online
                              ? 'Kamu Online'
                              : 'Masuk Online',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: infoCard(
                          'Saldo',
                          'Rp ${balance.toStringAsFixed(0)}',
                          Icons.account_balance_wallet_outlined,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: infoCard(
                          'Notifikasi',
                          'Tidak ada pesan',
                          Icons.notifications_none,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                Container(
                  margin: const EdgeInsets.fromLTRB(
                    14, 0, 14, 12,
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceAround,
                    children: [
                      navItem(
                        Icons.directions_car,
                        'Buat\nPerjalanan',
                        1,
                      ),
                      navItem(
                        Icons.favorite,
                        'Tempat\nFavorit',
                        2,
                      ),
                      navItem(
                        Icons.history,
                        'Perjalanan\nSaya',
                        3,
                      ),
                      navItem(
                        Icons.bolt,
                        'Terima\nOtomatis',
                        5,
                      ),
                      navItem(
                        Icons.tune,
                        'Pengaturan',
                        4,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        if (loadingLocation)
          const Positioned(
            top: 90,
            left: 0,
            right: 0,
            child: Center(
              child: Chip(
                label: Text('Mengambil lokasi GPS...'),
              ),
            ),
          ),
      ],
    );
  }

  // ========================================
  // BUTTONS AND CARDS
  // ========================================

  Widget roundButton(
    IconData icon,
    VoidCallback action,
  ) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 4,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: action,
        child: SizedBox(
          width: 52,
          height: 52,
          child: Icon(icon, size: 27),
        ),
      ),
    );
  }

  Widget infoCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      height: 88,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 7,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: emerald, size: 18),
              const SizedBox(width: 7),
              Text(
                title,
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget navItem(
    IconData icon,
    String title,
    int tab,
  ) {
    return InkWell(
      onTap: () {
        if (tab == 5) {
          setState(() {
            autoAccept = !autoAccept;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                autoAccept
                    ? 'Terima otomatis aktif (simulasi)'
                    : 'Terima otomatis nonaktif',
              ),
            ),
          );
        } else {
          setState(() => selectedTab = tab);
        }
      },
      child: SizedBox(
        width: 65,
        child: Column(
          children: [
            Icon(
              icon,
              color: tab == selectedTab
                  ? darkGreen
                  : emerald,
              size: 25,
            ),
            const SizedBox(height: 5),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  // ========================================
  // DRIVER PROFILE
  // ========================================

  Widget buildProfile() {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Row(
            children: [
              roundButton(
                Icons.arrow_back,
                () => setState(() => selectedTab = 0),
              ),
              const Spacer(),
              const Icon(
                Icons.notifications_none,
                size: 28,
              ),
              const SizedBox(width: 18),
              const Icon(Icons.settings, size: 28),
            ],
          ),

          const SizedBox(height: 35),

          const Row(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: emerald,
                child: Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 38,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Driver VAYRO',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Icon(Icons.chevron_right),
            ],
          ),

          const SizedBox(height: 35),

          Row(
            children: [
              profileShortcut(
                Icons.account_balance_wallet,
                'Dompet\npengemudi',
              ),
              profileShortcut(
                Icons.workspace_premium,
                'Skema bonus',
              ),
              pr
