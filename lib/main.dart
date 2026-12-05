
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

const Color green = Color(0xFF009B72);
const Color dark = Color(0xFF071510);
const Color bg = Color(0xFFF4F7F5);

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
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
      ),
      home: const SplashPage(),
    );
  }
}

// SPLASH

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: dark,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 95,
              height: 95,
              decoration: BoxDecoration(
                color: green,
                borderRadius: BorderRadius.circular(26),
              ),
              child: const Center(
                child: Text(
                  'V',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 66,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'VAYRO',
              style: TextStyle(
                color: Color(0xFF00C896),
                fontSize: 34,
                fontWeight: FontWeight.w900,
                letterSpacing: 7,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'DRIVER PARTNER',
              style: TextStyle(
                color: Colors.white70,
                letterSpacing: 3,
              ),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(color: green),
          ],
        ),
      ),
    );
  }
}

// HOME

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final MapController mapController = MapController();

  LatLng location = const LatLng(-6.2088, 106.8456);

  StreamSubscription<Position>? gpsSubscription;

  bool online = false;
  bool gpsLoading = false;
  bool autoAccept = false;

  int page = 0;
  int tripCount = 0;

  double balance = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getGps();
    });
  }

  Future<void> getGps() async {
    if (!mounted) return;
    setState(() => gpsLoading = true);

    try {
      final service =
          await Geolocator.isLocationServiceEnabled();

      if (!service) {
        showMessage('Silakan aktifkan GPS HP kamu');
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

      final position = await Geolocator.getCurrentPosition();

      if (!mounted) return;

      final newLocation = LatLng(
        position.latitude,
        position.longitude,
      );

      setState(() => location = newLocation);

      mapController.move(newLocation, 16);

      await gpsSubscription?.cancel();

      gpsSubscription = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      ).listen((position) {
        if (!mounted) return;

        setState(() {
          location = LatLng(
            position.latitude,
            position.longitude,
          );
        });
      });
    } catch (_) {
      showMessage('GPS belum dapat digunakan');
    } finally {
      if (mounted) {
        setState(() => gpsLoading = false);
      }
    }
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    gpsSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (page == 4) return profilePage();
    if (page == 1) return simplePage('Perjalanan');
    if (page == 2) return simplePage('Tempat Favorit');
    if (page == 3) return simplePage('Riwayat Perjalanan');

    return dashboard();
  }

  // DASHBOARD

  Widget dashboard() {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: mapController,
              options: MapOptions(
                initialCenter: location,
                initialZoom: 14,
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
                      point: location,
                      width: 48,
                      height: 48,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: green,
                            width: 3,
                          ),
                        ),
                        child: const Icon(
                          Icons.navigation,
                          color: green,
                          size: 27,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // HEADER

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  headerButton(Icons.menu, () {
                    setState(() => page = 4);
                  }),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: const Text(
                      'VAYRO',
                      style: TextStyle(
                        color: green,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  const Spacer(),
                  headerButton(
                    Icons.notifications_none,
                    () => showMessage('Belum ada notifikasi'),
                  ),
                ],
              ),
            ),
          ),

          // GPS BUTTON

          Positioned(
            top: 105,
            right: 15,
            child: headerButton(Icons.my_location, getGps),
          ),

          // BOTTOM PANEL

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(26),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 15,
                      offset: Offset(0, -3),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.black12,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),

                    const SizedBox(height: 15),

                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          setState(() => online = !online);
                          showMessage(
                            online
                                ? 'Kamu sekarang ONLINE'
                                : 'Kamu sekarang OFFLINE',
                          );
                        },
                        icon: Icon(
                          online
                              ? Icons.toggle_on
                              : Icons.power_settings_new,
                          color: Colors.white,
                        ),
                        label: Text(
                          online ? 'KAMU ONLINE' : 'MASUK ONLINE',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              online ? green : dark,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(17),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 13),

                    Row(
                      children: [
                        Expanded(
                          child: statisticCard(
                            'Saldo',
                            'Rp ${balance.toStringAsFixed(0)}',
                            Icons.account_balance_wallet,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: statisticCard(
                            'Perjalanan',
                            '$tripCount trip',
                            Icons.directions_car,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        menuItem(Icons.home, 'Beranda', 0),
                        menuItem(Icons.route, 'Perjalanan', 1),
                        menuItem(Icons.favorite, 'Favorit', 2),
                        menuItem(Icons.history, 'Riwayat', 3),
                        menuItem(Icons.person, 'Profil', 4),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (gpsLoading)
            const Positioned(
              top: 85,
              left: 0,
              right: 0,
              child: Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(10),
                    child: Text('Mengambil lokasi GPS...'),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget headerButton(IconData icon, VoidCallback action) {
    return Material(
      color: Colors.white,
      elevation: 3,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: action,
        child: SizedBox(
          width: 46,
          height: 46,
          child: Icon(icon, color: dark),
        ),
      ),
    );
  }

  Widget statisticCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(icon, color: green, size: 23),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget menuItem(IconData icon, String title, int index) {
    return InkWell(
      onTap: () => setState(() => page = index),
      child: SizedBox(
        width: 60,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 23,
              color: page == index ? green : Colors.grey,
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 10,
                color: page == index ? green : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // PROFILE

  Widget profilePage() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Pengemudi'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => setState(() => page = 0),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 15),
          const CircleAvatar(
            radius: 43,
            backgroundColor: green,
            child: Icon(
              Icons.person,
              size: 50,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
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
          profileTile(Icons.wallet, 'Dompet Pengemudi'),
          profileTile(Icons.workspace_premium, 'Skema Bonus'),
          profileTile(Icons.motorcycle, 'Kendaraan'),
          profileTile(Icons.history, 'Riwayat Perjalanan'),
          profileTile(Icons.description, 'Dokumen Pengemudi'),
          profileTile(Icons.support_agent, 'Pusat Bantuan'),
          profileTile(Icons.school, 'VAYRO Academy'),
          profileTile(Icons.settings, 'Pengaturan'),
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

  Widget profileTile(IconData icon, String title) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: green),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => showMessage('$title (prototype)'),
      ),
    );
  }

  // OTHER PAGES

  Widget simplePage(String title) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => setState(() => page = 0),
        ),
      ),
      body: Center(
        child: Text(
          '$title VAYRO',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
