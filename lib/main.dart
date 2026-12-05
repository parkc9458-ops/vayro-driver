
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

const emerald = Color(0xFF009B72);
const darkGreen = Color(0xFF006B50);
const darkBackground = Color(0xFF071510);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VayroApp());
}

class VayroApp extends StatelessWidget {
  const VayroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VAYRO Driver',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: emerald),
        scaffoldBackgroundColor: const Color(0xFFF5F7F6),
      ),
      home: const SplashScreen(),
    );
  }
}

// SPLASH SCREEN

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 2), () {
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
      backgroundColor: darkBackground,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: emerald,
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Center(
                child: Text(
                  'V',
                  style: TextStyle(
                    fontSize: 70,
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'VAYRO',
              style: TextStyle(
                fontSize: 36,
                color: Color(0xFF00C896),
                fontWeight: FontWeight.w900,
                letterSpacing: 7,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'DRIVER PARTNER',
              style: TextStyle(
                color: Colors.white70,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 45),
            const CircularProgressIndicator(color: emerald),
            const SizedBox(height: 18),
            const Text(
              'Mempersiapkan perjalanan...',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}

// DRIVER HOME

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

  double balance = 0;

  LatLng driverLocation = const LatLng(-6.2088, 106.8456);

  final MapController mapController = MapController();

  StreamSubscription<Position>? positionStream;

  @override
  void initState() {
    super.initState();
    getLocation();
  }

  // GPS LOCATION

  Future<void> getLocation() async {
    if (mounted) {
      setState(() => loadingLocation = true);
    }

    try {
      bool serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        showMessage('Aktifkan GPS terlebih dahulu');
        return;
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        showMessage('Izin lokasi belum diberikan');
        return;
      }

      Position position =
          await Geolocator.getCurrentPosition();

      if (!mounted) return;

      final newLocation = LatLng(
        position.latitude,
        position.longitude,
      );

      setState(() {
        driverLocation = newLocation;
      });

      mapController.move(newLocation, 16);

      await positionStream?.cancel();

      positionStream = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      ).listen((position) {
        if (!mounted) return;

        setState(() {
          driverLocation = LatLng(
            position.latitude,
            position.longitude,
          );
        });
      });
    } catch (e) {
      showMessage('Tidak dapat mengambil lokasi GPS');
    } finally {
      if (mounted) {
        setState(() => loadingLocation = false);
      }
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // ONLINE BUTTON

  void toggleOnline() {
    setState(() {
      online = !online;
    });

    showMessage(
      online ? 'Kamu sekarang ONLINE' : 'Kamu sekarang OFFLINE',
    );
  }

  @override
  void dispose() {
    positionStream?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (selectedTab == 4) return buildProfile();
    if (selectedTab == 1) return buildSimplePage('Buat Perjalanan');
    if (selectedTab == 2) return buildSimplePage('Tempat Favorit');
    if (selectedTab == 3) return buildSimplePage('Riwayat Perjalanan');

    return buildMapHome();
  }

  // MAP DASHBOARD

  Widget buildMapHome() {
    return Scaffold(
      body: Stack(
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

          // TOP BAR

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  roundButton(
                    Icons.menu,
                    () {
                      setState(() => selectedTab = 4);
                    },
                  ),
                  Container(
                    padding: const EdgeInsets.all(13),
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

          // GPS BUTTON

          Positioned(
            right: 16,
            top: 110,
            child: roundButton(
              Icons.my_location,
              getLocation,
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
                        horizontal: 30,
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
                            online ? 'Kamu Online' : 'Masuk Online',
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

                  const SizedBox(height: 16),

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
                            Icons.account_balance_wallet,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: infoCard(
                            'Status',
                            online ? 'Siap menerima order' : 'Sedang offline',
                            Icons.circle,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        navItem(Icons.directions_car, 'Perjalanan', 1),
                        navItem(Icons.favorite, 'Favorit', 2),
                        navItem(Icons.history, 'Riwayat', 3),
                        navItem(Icons.bolt, 'Otomatis', 5),
                        navItem(Icons.person, 'Profil', 4),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),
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
      ),
    );
  }

  // ROUND BUTTON

  Widget roundButton(IconData icon, VoidCallback action) {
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
          child: Icon(icon, size: 26),
        ),
      ),
    );
  }

  // INFO CARD

  Widget infoCard(String title, String value, IconData icon) {
    return Container(
      height: 88,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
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
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // NAVIGATION ITEM

  Widget navItem(IconData icon, String title, int tab) {
    return InkWell(
      onTap: () {
        if (tab == 5) {
          setState(() => autoAccept = !autoAccept);
          showMessage(
            autoAccept
                ? 'Terima otomatis aktif (simulasi)'
                : 'Terima otomatis nonaktif',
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
              color: selectedTab == tab ? darkGreen : emerald,
              size: 24,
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

  // PROFILE PAGE

  Widget buildProfile() {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profil Pengemudi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            setState(() => selectedTab = 0);
          },
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 15),
          const CircleAvatar(
            radius: 45,
            backgroundColor: emerald,
            child: Icon(
              Icons.person,
              color: Colors.white,
              size: 55,
            ),
          ),
          const SizedBox(height: 15),
          const Center(
            child: Text(
              'Driver VAYRO',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Center(
            child: Text(
              'Mitra Pengemudi',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 25),

          profileTile(
            Icons.account_balance_wallet,
            'Dompet Pengemudi',
            'Rp ${balance.toStringAsFixed(0)}',
          ),
          profileTile(
            Icons.workspace_premium,
            'Skema Bonus',
            'Lihat bonus pengemudi',
          ),
          profileTile(
            Icons.directions_car,
            'Kendaraan',
            'Motor / Mobil',
          ),
          profileTile(
            Icons.history,
            'Riwayat Perjalanan',
            'Lihat aktivitas perjalanan',
          ),
          profileTile(
            Icons.description,
            'Dokumen Pengemudi',
            'Data dan dokumen',
          ),
          profileTile(
            Icons.support_agent,
            'Pusat Bantuan',
            'Hubungi layanan bantuan',
          ),
          profileTile(
            Icons.school,
            'VAYRO Academy',
            'Panduan mitra pengemudi',
          ),
          profileTile(
            Icons.settings,
            'Pengaturan',
            'Pengaturan akun aplikasi',
          ),
          const SizedBox(height: 20),
          const Center(
            child: Text(
              'VAYRO DRIVER v1.0.0',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  Widget profileTile(
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        leading: Icon(icon, color: emerald),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          showMessage('$title (fitur prototype)');
        },
      ),
    );
  }

  // OTHER PAGES

  Widget buildSimplePage(String title) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            setState(() => selectedTab = 0);
          },
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.directions_car,
              color: emerald,
              size: 65,
            ),
            const SizedBox(height: 15),
            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Fitur akan tersedia pada pengembangan berikutnya.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

