
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const VayroDriverApp());
}

const Color vayroGreen = Color(0xFF00B879);
const Color vayroDark = Color(0xFF101A17);
const Color vayroBackground = Color(0xFFF4F7F5);

class VayroDriverApp extends StatelessWidget {
  const VayroDriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VAYRO Driver',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: vayroBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: vayroGreen,
          primary: vayroGreen,
        ),
        fontFamily: 'Roboto',
      ),
      home: const SplashPage(),
    );
  }
}

// SPLASH SCREEN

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
          builder: (_) => const DriverHomePage(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: vayroDark,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: vayroGreen,
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Center(
                child: Text(
                  'V',
                  style: TextStyle(
                    fontSize:  sixtyFive,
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
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 35),
            const SizedBox(
              width: 25,
              height: 25,
              child: CircularProgressIndicator(
                color: vayroGreen,
                strokeWidth: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const double sixtyFive = 65;

// MAIN DRIVER PAGE

class DriverHomePage extends StatefulWidget {
  const DriverHomePage({super.key});

  @override
  State<DriverHomePage> createState() => _DriverHomePageState();
}

class _DriverHomePageState extends State<DriverHomePage> {
  int selectedIndex = 0;

  bool isOnline = false;
  bool isLoadingLocation = false;

  double balance = 0;
  int totalTrips = 0;

  final MapController mapController = MapController();

  LatLng currentLocation = const LatLng(
    -6.2088,
    106.8456,
  );

  final List<String> pageTitles = [
    'Beranda',
    'Pesanan',
    'Riwayat',
    'Profil',
  ];

  Future<void> getCurrentLocation() async {
    setState(() {
      isLoadingLocation = true;
    });

    try {
      bool serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception('Aktifkan GPS terlebih dahulu');
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Izin lokasi belum diberikan');
      }

      Position position =
          await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      final newLocation = LatLng(
        position.latitude,
        position.longitude,
      );

      setState(() {
        currentLocation = newLocation;
      });

      mapController.move(newLocation, 16);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoadingLocation = false;
        });
      }
    }
  }

  void toggleOnline() {
    setState(() {
      isOnline = !isOnline;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isOnline
              ? 'Mode online demo aktif'
              : 'Mode offline aktif',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: vayroGreen,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.bolt,
                color: Colors.white,
                size: 25,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'VAYRO',
              style: TextStyle(
                color: vayroDark,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: getCurrentLocation,
              icon: const Icon(
                Icons.my_location,
                color: vayroGreen,
              ),
            ),
            IconButton(
              onPressed: () {},
              icon: const Icon(
                Icons.notifications_none,
                color: vayroDark,
              ),
            ),
          ],
        ),
      ),

      // HALAMAN BERDASARKAN MENU

      body: IndexedStack(
        index: selectedIndex,
        children: [
          buildHomePage(),
          buildOrdersPage(),
          buildHistoryPage(),
          buildProfilePage(),
        ],
      ),

      // NAVIGASI SELALU DI BAGIAN BAWAH

      bottomNavigationBar: NavigationBar(
        height: 70,
        backgroundColor: Colors.white,
        indicatorColor: vayroGreen.withValues(alpha: 0.15),
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(
              Icons.home,
              color: vayroGreen,
            ),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(
              Icons.receipt_long,
              color: vayroGreen,
            ),
            label: 'Pesanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            selectedIcon: Icon(
              Icons.history,
              color: vayroGreen,
            ),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(
              Icons.person,
              color: vayroGreen,
            ),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  // BERANDA

  Widget buildHomePage() {
    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              FlutterMap(
                mapController: mapController,
                options: MapOptions(
                  initialCenter: currentLocation,
                  initialZoom: 14,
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
                        point: currentLocation,
                        width: 55,
                        height: 55,
                        child: const Icon(
                          Icons.location_on,
                          color: vayroGreen,
                          size: 45,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              Positioned(
                top: 12,
                left: 15,
                right: 15,
                child: Card(
                  elevation: 3,
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Row(
                      children: [
                        Icon(
                          Icons.circle,
                          color: isOnline
                              ? vayroGreen
                              : Colors.grey,
                          size: 13,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isOnline
                                ? 'Anda sedang online'
                                : 'Anda sedang offline',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          isOnline ? 'AKTIF' : 'NONAKTIF',
                          style: TextStyle(
                            color: isOnline
                                ? vayroGreen
                                : Colors.grey,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Positioned(
                right: 15,
                bottom: 15,
                child: FloatingActionButton(
                  heroTag: 'gps',
                  mini: true,
                  backgroundColor: Colors.white,
                  onPressed: getCurrentLocation,
                  child: isLoadingLocation
                      ? const CircularProgressIndicator(
                          color: vayroGreen,
                          strokeWidth: 2,
                        )
                      : const Icon(
                          Icons.my_location,
                          color: vayroGreen,
                        ),
                ),
              ),
            ],
          ),
        ),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(22),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Selamat datang, Driver VAYRO!',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    child: infoCard(
                      'Saldo',
                      'Rp ${balance.toStringAsFixed(0)}',
                      Icons.account_balance_wallet,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: infoCard(
                      'Perjalanan',
                      '$totalTrips',
                      Icons.motorcycle,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: toggleOnline,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isOnline ? Colors.red : vayroGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    isOnline
                        ? 'MATIKAN MODE ONLINE'
                        : 'MULAI MENERIMA PESANAN',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 5),
            ],
          ),
        ),
      ],
    );
  }

  Widget infoCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: vayroBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: vayroGreen,
            size: 22,
          ),
          const SizedBox(height: 8),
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
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  // PESANAN

  Widget buildOrdersPage() {
    return emptyPage(
      Icons.receipt_long,
      'Belum Ada Pesanan',
      'Pesanan penumpang akan tampil di sini.',
    );
  }

  // RIWAYAT

  Widget buildHistoryPage() {
    return emptyPage(
      Icons.history,
      'Belum Ada Riwayat',
      'Perjalanan yang selesai akan tampil di sini.',
    );
  }

  // PROFIL

  Widget buildProfilePage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const SizedBox(height: 15),
        Center(
          child: CircleAvatar(
            radius: 45,
            backgroundColor: vayroGreen.withValues(alpha: 0.15),
            child: const Icon(
              Icons.person,
              size: 50,
              color: vayroGreen,
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'Driver VAYRO',
            style: TextStyle(
              fontSize: 20,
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

        profileItem(Icons.person_outline, 'Data Diri'),
        profileItem(Icons.motorcycle, 'Kendaraan'),
        profileItem(Icons.account_balance_wallet, 'Dompet VAYRO'),
        profileItem(Icons.help_outline, 'Pusat Bantuan'),
        profileItem(Icons.settings, 'Pengaturan'),
        profileItem(Icons.logout, 'Keluar'),
      ],
    );
  }

  Widget profileItem(
    IconData icon,
    String title,
  ) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        leading: Icon(
          icon,
          color: vayroGreen,
        ),
        title: Text(title),
        trailing: const Icon(
          Icons.chevron_right,
          color: Colors.grey,
        ),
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

  Widget emptyPage(
    IconData icon,
    String title,
    String description,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 65,
              color: vayroGreen,
            ),
            const SizedBox(height: 15),
            Text(
              title,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
