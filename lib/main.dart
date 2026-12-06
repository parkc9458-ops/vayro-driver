import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

const green = Color(0xFF073B2B);
const green2 = Color(0xFF0B6548);
const mint = Color(0xFFB9F2D2);
const bg = Color(0xFFF3F7F4);

void main() => runApp(const VayroApp());

class VayroApp extends StatelessWidget {
  const VayroApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'VAYRO Driver', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: green),
      scaffoldBackgroundColor: bg),
    home: const SplashPage(),
  );
}

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override State<SplashPage> createState() => _SplashPageState();
}
class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late final AnimationController anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..forward();
  @override void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 2300), () {
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainShell()));
    });
  }
  @override void dispose() { anim.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(
    backgroundColor: green,
    body: Center(child: FadeTransition(opacity: CurvedAnimation(parent: anim, curve: Curves.easeIn),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 112, height: 112, padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
          child: Image.asset('assets/images/vayro_logo.png', fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Center(child: Text('V', style: TextStyle(fontSize: 70, fontWeight: FontWeight.w900, color: green)))),
        ),
        const SizedBox(height: 22),
        const Text('VAYRO', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: 7)),
        const SizedBox(height: 6),
        const Text('DRIVER PARTNER', style: TextStyle(color: mint, letterSpacing: 3, fontSize: 11)),
        const SizedBox(height: 42),
        const SizedBox(width: 25, height: 25, child: CircularProgressIndicator(strokeWidth: 2.5, color: mint)),
      ]),
    )),
  );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override State<MainShell> createState() => _MainShellState();
}
class _MainShellState extends State<MainShell> {
  int tab = 0;
  @override Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(index: tab, children: const [DashboardPage(), EarningsPage(), HistoryPage(), ProfilePage()]),
    bottomNavigationBar: NavigationBar(
      height: 72, selectedIndex: tab, backgroundColor: Colors.white, indicatorColor: mint,
      onDestinationSelected: (v) => setState(() => tab = v),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Beranda'),
        NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Pendapatan'),
        NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Riwayat'),
        NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
      ],
    ),
  );
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override State<DashboardPage> createState() => _DashboardPageState();
}
class _DashboardPageState extends State<DashboardPage> {
  GoogleMapController? map;
  bool online = false, locating = false;
  LatLng current = const LatLng(-6.2000, 106.8166);
  String locationLabel = 'Jakarta, Indonesia';

  void toast(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  Future<void> locate() async {
    setState(() => locating = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) { toast('Aktifkan GPS terlebih dahulu.'); return; }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        toast('Izin lokasi diperlukan.'); return;
      }
      final p = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));
      current = LatLng(p.latitude, p.longitude);
      if (!mounted) return;
      setState(() => locationLabel = 'Lokasi terkini Anda');
      await map?.animateCamera(CameraUpdate.newLatLngZoom(current, 16));
    } catch (_) { toast('Gagal mengambil lokasi. Periksa GPS dan izin aplikasi.'); }
    finally { if (mounted) setState(() => locating = false); }
  }

  @override Widget build(BuildContext context) => SafeArea(bottom: false, child: Column(children: [
    Container(color: green, padding: const EdgeInsets.fromLTRB(18, 11, 18, 16), child: Row(children: [
      Container(width: 43, height: 43, padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13)),
        child: Image.asset('assets/images/vayro_logo.png', errorBuilder: (_, __, ___) => const Center(child: Text('V', style: TextStyle(color: green, fontWeight: FontWeight.w900, fontSize: 27))))),
      const SizedBox(width: 12),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('VAYRO DRIVER', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        SizedBox(height: 3), Text('Selamat bekerja, Partner!', style: TextStyle(color: mint, fontSize: 11)),
      ])),
      IconButton(onPressed: () => toast('Belum ada notifikasi baru.'), icon: const Icon(Icons.notifications_none, color: Colors.white)),
    ])),
    Expanded(child: Stack(children: [
      GoogleMap(
        initialCameraPosition: CameraPosition(target: current, zoom: 13.5),
        onMapCreated: (c) => map = c,
        myLocationEnabled: false, myLocationButtonEnabled: false,
        zoomControlsEnabled: false, mapToolbarEnabled: false,
        markers: {Marker(markerId: const MarkerId('driver'), position: current, infoWindow: const InfoWindow(title: 'Lokasi Anda'))},
      ),
      Positioned(top: 13, left: 15, right: 15, child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(.10), blurRadius: 15, offset: const Offset(0, 4))]),
        child: Row(children: [
          CircleAvatar(radius: 20, backgroundColor: online ? const Color(0xFFE4F8EC) : const Color(0xFFF0F2F1),
            child: Icon(Icons.power_settings_new, color: online ? Colors.green : Colors.grey)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(online ? 'Anda sedang ONLINE' : 'Anda sedang OFFLINE', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
            Text(online ? 'Siap menerima pesanan' : 'Aktifkan untuk mulai menerima order', style: const TextStyle(fontSize: 10, color: Colors.black54)),
          ])),
          Switch(value: online, activeColor: green2, onChanged: (v) => setState(() => online = v)),
        ]),
      )),
      Positioned(right: 15, top: 105, child: FloatingActionButton.small(
        heroTag: 'gps', backgroundColor: Colors.white, foregroundColor: green, onPressed: locating ? null : locate,
        child: locating ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.my_location))),
      Positioned(left: 14, right: 14, bottom: 14, child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(.12), blurRadius: 20, offset: const Offset(0, 5))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const Expanded(child: Text('Ringkasan hari ini', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15))),
            TextButton(onPressed: () => toast('Statistik tersedia setelah akun terhubung.'), child: const Text('Detail'))]),
          Row(children: [
            metric(Icons.payments_outlined, 'Pendapatan', 'Rp0'),
            const SizedBox(width: 8), metric(Icons.local_shipping_outlined, 'Pesanan', '0'),
            const SizedBox(width: 8), metric(Icons.star_outline, 'Rating', '—'),
          ]),
          const SizedBox(height: 12),
          Row(children: [const Icon(Icons.location_on_outlined, color: green2, size: 17), const SizedBox(width: 5),
            Expanded(child: Text(locationLabel, style: const TextStyle(color: Colors.black54, fontSize: 10), overflow: TextOverflow.ellipsis))]),
          const SizedBox(height: 11),
          SizedBox(width: double.infinity, height: 46, child: FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: online ? const Color(0xFF9B352D) : green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
            onPressed: () => setState(() => online = !online),
            icon: Icon(online ? Icons.pause_circle_outline : Icons.play_circle_outline),
            label: Text(online ? 'Berhenti menerima pesanan' : 'Mulai menerima pesanan'),
          )),
        ]),
      )),
    ])),
  ]));
}

Widget metric(IconData icon, String label, String value) => Expanded(child: Container(
  padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFF2F7F3), borderRadius: BorderRadius.circular(13)),
  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Icon(icon, color: green2, size: 18), const SizedBox(height: 7),
    Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
    Text(label, style: const TextStyle(fontSize: 9, color: Colors.black54)),
  ]),
));

class EarningsPage extends StatelessWidget {
  const EarningsPage({super.key});
  @override Widget build(BuildContext context) => page('Pendapatan', [
    balanceCard('Total pendapatan hari ini', 'Rp0'),
    const SizedBox(height: 14),
    const Row(children: [Expanded(child: InfoTile('Minggu ini', 'Rp0', Icons.date_range)),
      SizedBox(width: 10), Expanded(child: InfoTile('Bulan ini', 'Rp0', Icons.calendar_month))]),
    const SizedBox(height: 20), empty(Icons.account_balance_wallet_outlined, 'Belum ada pendapatan', 'Pendapatan muncul setelah pesanan selesai.'),
  ]);
}
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});
  @override Widget build(BuildContext context) => page('Riwayat Pesanan', [
    const Row(children: [Expanded(child: InfoTile('Selesai', '0', Icons.check_circle_outline)),
      SizedBox(width: 10), Expanded(child: InfoTile('Dibatalkan', '0', Icons.cancel_outlined))]),
    const SizedBox(height: 18), empty(Icons.receipt_long_outlined, 'Belum ada riwayat', 'Pesanan yang selesai akan tercatat di sini.'),
  ]);
}
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override Widget build(BuildContext context) => page('Profil Driver', [
    Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: green, borderRadius: BorderRadius.circular(20)),
      child: const Row(children: [
        CircleAvatar(radius: 29, backgroundColor: Colors.white, child: Icon(Icons.person, color: green, size: 34)),
        SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Driver VAYRO', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)),
          SizedBox(height: 4), Text('ID Driver: Belum terhubung', style: TextStyle(color: mint, fontSize: 11)),
        ])), Icon(Icons.verified_user_outlined, color: mint),
      ])),
    const SizedBox(height: 16),
    profileItem(Icons.person_outline, 'Data pribadi'), profileItem(Icons.two_wheeler, 'Kendaraan'),
    profileItem(Icons.description_outlined, 'Dokumen driver'), profileItem(Icons.support_agent, 'Pusat bantuan'),
    profileItem(Icons.settings_outlined, 'Pengaturan'), profileItem(Icons.logout, 'Keluar'),
    const SizedBox(height: 12), const Center(child: Text('VAYRO Driver • Versi 1.0.0', style: TextStyle(color: Colors.black45, fontSize: 11))),
  ]);
}

Widget page(String title, List<Widget> children) => SafeArea(child: Column(children: [
  Container(width: double.infinity, color: green, padding: const EdgeInsets.all(19),
    child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900))),
  Expanded(child: ListView(padding: const EdgeInsets.all(17), children: children)),
]));
Widget balanceCard(String title, String value) => Container(padding: const EdgeInsets.all(20),
  decoration: BoxDecoration(gradient: const LinearGradient(colors: [green, green2]), borderRadius: BorderRadius.circular(20)),
  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(color: mint, fontSize: 12)), const SizedBox(height: 8),
    Text(value, style: const TextStyle(color: Colors.white, fontSize: 29, fontWeight: FontWeight.w900)),
    const SizedBox(height: 12), const Text('Ringkasan akun driver', style: TextStyle(color: Colors.white70, fontSize: 11)),
  ]));
class InfoTile extends StatelessWidget {
  final String title, value; final IconData icon;
  const InfoTile(this.title, this.value, this.icon, {super.key});
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: green2), const SizedBox(height: 10),
      Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
      Text(title, style: const TextStyle(color: Colors.black54, fontSize: 11)),
    ]));
}
Widget empty(IconData icon, String title, String desc) => Container(padding: const EdgeInsets.all(28),
  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17)),
  child: Column(children: [Icon(icon, color: green2, size: 40), const SizedBox(height: 10),
    Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
    const SizedBox(height: 6), Text(desc, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54, fontSize: 11)),
  ]));
Widget profileItem(IconData icon, String title) => Container(margin: const EdgeInsets.only(bottom: 9),
  padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
  child: Row(children: [Icon(icon, color: green2), const SizedBox(width: 12),
    Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700))),
    const Icon(Icons.chevron_right, color: Colors.black38)]));
