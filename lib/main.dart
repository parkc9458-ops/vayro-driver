
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VayroApp());
}

const green = Color(0xFF00B879);
const dark = Color(0xFF10201A);
const background = Color(0xFFF3F6F4);

class VayroApp extends StatelessWidget {
  const VayroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VAYRO Driver',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        scaffoldBackgroundColor: background,
      ),
      home: const SplashPage(),
    );
  }
}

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
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const DriverPage(),
        ),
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
              width: 85,
              height: 85,
              decoration: BoxDecoration(
                color: green,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Center(
                child: Text(
                  'V',
                  style: TextStyle(
                    fontSize: 60,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'VAYRO',
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 5,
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
            const SizedBox(height: 35),
            const CircularProgressIndicator(color: green),
          ],
        ),
      ),
    );
  }
}

class DriverPage extends StatefulWidget {
  const DriverPage({super.key});

  @override
  State<DriverPage> createState() => _DriverPageState();
}

class _DriverPageState extends State<DriverPage> {
  int selectedIndex = 0;
  bool online = false;
  bool locating = false;

  double balance = 0;
  int trips = 0;

  final MapController mapController = MapController();

  LatLng driverLocation = const LatLng(-6.2088, 106.8456);

  @override
  void dispose() {
    mapController.dispose();
    super.dispose();
  }

  Future<void> locateDriver() async {
    setState(() => locating = true);

    try {
      final enabled = await Geolocator.isLocationServiceEnabled();

      if (!enabled) {
        throw Exception('Silakan aktifkan GPS HP.');
      }

      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Izin lokasi belum diberikan.');
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      final location = LatLng(
        position.latitude,
        position.longitude,
      );

      setState(() => driverLocation = location);
      mapController.move(location, 16);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => locating = false);
    }
  }

  void changeOnline() {
    setState(() => online = !online);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          online ? 'Mode online demo aktif' : 'Mode offline aktif',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Container(
              width: 37,
              height: 37,
              decoration: BoxDecoration(
                color: green,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.bolt,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'VAYRO',
              style: TextStyle(
                color: dark,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: () {},
              icon: const Icon(
                Icons.notifications_none,
                color: dark,
              ),
            ),
          ],
        ),
      ),

      body: IndexedStack(
        index: selectedIndex,
        children: [
          homePage(),
          emptyPage(
            Icons.receipt_long,
            'Belum Ada Pesanan',
            'Pesanan yang masuk akan tampil di sini.',
          ),
          emptyPage(
            Icons.history,
            'Riwayat Perjalanan',
            'Riwayat perjalanan akan tampil di sini.',
          ),
          profilePage(),
        ],
      ),

      // NAVIGASI DI BAWAH
      bottomNavigationBar: NavigationBar(
        height: 70,
        backgroundColor: Colors.white,
        indicatorColor: green.withValues(alpha: 0.15),
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: green),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long, color: green),
            label: 'Pesanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            selectedIcon: Icon(Icons.history, color: green),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: green),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget homePage() {
    return Column(
      children: [
        // PETA
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: FlutterMap(
                  mapController: mapController,
                  options: MapOptions(
                    initialCenter: driverLocation,
                    initialZoom: 14,
                    minZoom: 3,
                    maxZoom: 19,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.vayro.driver',
                      maxZoom: 19,
                      errorTileCallback: (tile, error, stackTrace) {
                        debugPrint('Map error: $error');
                      },
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: driverLocation,
                          width: 55,
                          height: 55,
                          child: Container(
                            decoration: BoxDecoration(
                              color: green,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 3,
                              ),
                            ),
                            child: const Icon(
                              Icons.motorcycle,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ),
                      ],
                    ),
                    RichAttributionWidget(
                      attributions: [
                        TextSourceAttribution(
                          'OpenStreetMap contributors',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // STATUS ONLINE
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 12,
                        color: online ? green : Colors.grey,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          online ? 'Anda sedang online' : 'Anda sedang offline',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        online ? 'AKTIF' : 'OFFLINE',
                        style: TextStyle(
                          color: online ? green : Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // GPS BUTTON
              Positioned(
                right: 15,
                bottom: 15,
                child: FloatingActionButton(
                  heroTag: 'locationButton',
                  backgroundColor: Colors.white,
                  onPressed: locating ? null : locateDriver,
                  child: locating
                      ? const CircularProgressIndicator(color: green)
                      : const Icon(
                          Icons.my_location,
                          color: green,
                        ),
                ),
              ),
            ],
          ),
        ),

        // PANEL DRIVER
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(22),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Dashboard Driver',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 13),
              Row(
                children: [
                  Expanded(
                    child: statCard(
                      'Saldo VAYRO',
                      'Rp ${balance.toStringAsFixed(0)}',
                      Icons.account_balance_wallet,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: statCard(
                      'Perjalanan',
                      '$trips',
                      Icons.motorcycle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: changeOnline,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: online ? Colors.red : green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: Text(
                    online ? 'BERHENTI ONLINE' : 'MULAI MENERIMA PESANAN',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget statCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: green),
          const SizedBox(height: 7),
          Text(
            title,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget emptyPage(IconData icon, String title, String subtitle) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 65, color: green),
          const SizedBox(height: 15),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget profilePage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const SizedBox(height: 20),
        const CircleAvatar(
          radius: 42,
          backgroundColor: Color(0xFFDDF5EA),
          child: Icon(Icons.person, size: 48, color: green),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'Driver VAYRO',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 21,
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
        profileItem(Icons.person_outline, 'Data Diri'),
        profileItem(Icons.motorcycle, 'Kendaraan'),
        profileItem(Icons.account_balance_wallet, 'Dompet VAYRO'),
        profileItem(Icons.help_outline, 'Pusat Bantuan'),
        profileItem(Icons.settings, 'Pengaturan'),
      ],
    );
  }

  Widget profileItem(IconData icon, String title) {
    return Card(
      elevation: 0,
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: green),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$title masih dalam pengembangan'),
            ),
          );
        },
      ),
    );
  }
}
