import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() => runApp(const MyApp());

// ─── WARNA ───────────────────────────────────────────────────────────────────
const Color kNavy  = Color(0xFF0D2137);
const Color kTeal  = Color(0xFF00B4A6);
const Color kGold  = Color(0xFFF5A623);
const Color kRed   = Color(0xFFE53935);
const Color kGreen = Color(0xFF2E7D32);
const Color kBg    = Color(0xFFF0F4F8);

// Ganti ke 10.0.2.2 jika pakai emulator Android
const String baseUrl = "http://localhost:3000";

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sekolah App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: kNavy),
        useMaterial3: true,
        scaffoldBackgroundColor: kBg,
      ),
      home: const LoginPage(),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  LOGIN PAGE
// ══════════════════════════════════════════════════════════════════════════════
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with SingleTickerProviderStateMixin {
  int _roleIndex = 0;
  late TabController _tabCtrl;

  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _nisCtrl      = TextEditingController();
  final _siswaPwCtrl  = TextEditingController();

  bool _loading = false;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _tabCtrl.addListener(() => setState(() => _roleIndex = _tabCtrl.index));
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _nisCtrl.dispose();
    _siswaPwCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() => _loading = true);
    try {
      final isGuru = _roleIndex == 0;
      final url  = isGuru ? "$baseUrl/auth/login-guru" : "$baseUrl/auth/login-siswa";
      final body = isGuru
          ? {'email': _emailCtrl.text.trim(), 'password': _passwordCtrl.text}
          : {'nis': _nisCtrl.text.trim(),     'password': _siswaPwCtrl.text};

      final res = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      if (!mounted) return;

      if (res.statusCode == 200) {
        final data = json.decode(res.body) as Map<String, dynamic>;
        final user = data['user'] as Map<String, dynamic>;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => data['role'] == 'guru'
                ? GuruDashboard(guru: user)
                // ✅ FIX: SiswaDashboard hanya butuh satu parameter 'user'
                : SiswaDashboard(user: user),
          ),
        );
      } else {
        final msg = (json.decode(res.body) as Map)['message'] ?? 'Login gagal';
        _showError(msg.toString());
      }
    } catch (e) {
      _showError("Koneksi error: $e");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg), backgroundColor: kRed));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Gradient latar atas
          Container(
            height: MediaQuery.of(context).size.height * 0.48,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [kNavy, Color(0xFF1A4A6E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Lingkaran dekorasi
          Positioned(top: -60, right: -60,
            child: Container(width: 220, height: 220,
              decoration: BoxDecoration(shape: BoxShape.circle,
                color: kTeal.withOpacity(0.15)))),
          Positioned(top: 80, left: -40,
            child: Container(width: 140, height: 140,
              decoration: BoxDecoration(shape: BoxShape.circle,
                color: kGold.withOpacity(0.12)))),

          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  const Icon(Icons.school_rounded, size: 56, color: Colors.white),
                  const SizedBox(height: 12),
                  const Text('Sekolah App',
                    style: TextStyle(color: Colors.white, fontSize: 28,
                        fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                  const SizedBox(height: 4),
                  Text('Sistem Pencatatan Siswa',
                    style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13)),
                  const SizedBox(height: 36),

                  // Kartu login
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [BoxShadow(color: kNavy.withOpacity(0.18),
                            blurRadius: 30, offset: const Offset(0, 10))],
                      ),
                      child: Column(
                        children: [
                          // Tab Guru / Siswa
                          Container(
                            margin: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                                color: kBg, borderRadius: BorderRadius.circular(14)),
                            child: TabBar(
                              controller: _tabCtrl,
                              indicator: BoxDecoration(
                                  color: kNavy, borderRadius: BorderRadius.circular(12)),
                              indicatorSize: TabBarIndicatorSize.tab,
                              labelColor: Colors.white,
                              unselectedLabelColor: kNavy,
                              dividerColor: Colors.transparent,
                              labelStyle: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14),
                              tabs: const [
                                Tab(child: Row(mainAxisAlignment: MainAxisAlignment.center,
                                    children: [Icon(Icons.person_pin, size: 18),
                                      SizedBox(width: 6), Text('Guru')])),
                                Tab(child: Row(mainAxisAlignment: MainAxisAlignment.center,
                                    children: [Icon(Icons.face_retouching_natural, size: 18),
                                      SizedBox(width: 6), Text('Siswa')])),
                              ],
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              child: _roleIndex == 0
                                  ? _buildGuruForm()
                                  : _buildSiswaForm(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Info akun default
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: kTeal.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kTeal.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(Icons.info_outline, size: 15, color: kTeal),
                          const SizedBox(width: 6),
                          const Text('Akun Default',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        ]),
                        const SizedBox(height: 6),
                        const Text(
                          'Guru  → email: guru@sekolah.com | pw: guru123\n'
                          'Siswa → NIS: 12345            | pw: 1234',
                          style: TextStyle(fontSize: 12, height: 1.7)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuruForm() => Column(
    key: const ValueKey('guru'),
    children: [
      _loginField(_emailCtrl, 'Email Guru', Icons.email_outlined, obscure: false),
      const SizedBox(height: 14),
      _loginField(_passwordCtrl, 'Password', Icons.lock_outline,
          obscure: _obscure,
          suffix: IconButton(
            icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility,
                size: 18, color: Colors.grey),
            onPressed: () => setState(() => _obscure = !_obscure),
          )),
      const SizedBox(height: 20),
      _loginButton(),
    ],
  );

  Widget _buildSiswaForm() => Column(
    key: const ValueKey('siswa'),
    children: [
      _loginField(_nisCtrl, 'Nomor Induk Siswa (NIS)', Icons.badge_outlined, obscure: false),
      const SizedBox(height: 14),
      _loginField(_siswaPwCtrl, 'Password', Icons.lock_outline,
          obscure: _obscure,
          suffix: IconButton(
            icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility,
                size: 18, color: Colors.grey),
            onPressed: () => setState(() => _obscure = !_obscure),
          )),
      const SizedBox(height: 20),
      _loginButton(),
    ],
  );

  Widget _loginField(TextEditingController ctrl, String label, IconData icon,
      {required bool obscure, Widget? suffix}) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: kNavy, size: 20),
        suffixIcon: suffix,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: kTeal, width: 2)),
        labelStyle: const TextStyle(fontSize: 13),
        filled: true,
        fillColor: kBg,
      ),
    );
  }

  Widget _loginButton() => SizedBox(
    width: double.infinity,
    height: 50,
    child: ElevatedButton(
      onPressed: _loading ? null : _login,
      style: ElevatedButton.styleFrom(
        backgroundColor: kNavy,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 3,
      ),
      child: _loading
          ? const SizedBox(width: 22, height: 22,
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
          : Text(
              _roleIndex == 0 ? 'Masuk sebagai Guru' : 'Masuk sebagai Siswa',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
    ),
  );
}

// ══════════════════════════════════════════════════════════════════════════════
//  SISWA DASHBOARD
// ══════════════════════════════════════════════════════════════════════════════

// ✅ FIX: Constructor bersih — hanya satu parameter 'user'
class SiswaDashboard extends StatefulWidget {
  final Map<String, dynamic> user;
  const SiswaDashboard({super.key, required this.user});
  @override
  State<SiswaDashboard> createState() => _SiswaDashboardState();
}

class _SiswaDashboardState extends State<SiswaDashboard> {
  List _catatan        = [];
  bool _loading        = true;
  int  _totalPrestasi  = 0;
  int  _totalPelanggaran = 0;

  @override
  void initState() { super.initState(); _fetchCatatan(); }

  Future<void> _fetchCatatan() async {
    setState(() => _loading = true);
    try {
      final id  = widget.user['id'];
      final res = await http.get(Uri.parse("$baseUrl/catatan/siswa/$id"));
      if (res.statusCode == 200) {
        final data = json.decode(res.body) as List;
        int prestasi = 0, pelanggaran = 0;
        for (final c in data) {
          final poin = _toInt(c['poin']);
          if (c['tipe'] == 'prestasi') prestasi   += poin;
          else                          pelanggaran += poin;
        }
        setState(() {
          _catatan          = data;
          _totalPrestasi    = prestasi;
          _totalPelanggaran = pelanggaran;
        });
      }
    } catch (e) {
      _msg("Gagal memuat data: $e", true);
    } finally {
      setState(() => _loading = false);
    }
  }

  void _msg(String m, [bool err = false]) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(m), backgroundColor: err ? kRed : kGreen));
  }

  int get _skorBersih => _totalPrestasi - _totalPelanggaran;

  @override
  Widget build(BuildContext context) {
    // ✅ FIX: Ambil dari widget.user dengan null-safety
    final nama  = (widget.user['nama']  as String?) ?? 'Siswa';
    final kelas = (widget.user['kelas'] as String?) ?? '-';

    return Scaffold(
      backgroundColor: kBg,
      body: RefreshIndicator(
        onRefresh: _fetchCatatan,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              backgroundColor: kNavy,
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  onPressed: () => Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (_) => const LoginPage())),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [kNavy, Color(0xFF1A4A6E)],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            CircleAvatar(
                              radius: 28, backgroundColor: kTeal,
                              child: Text(nama[0].toUpperCase(),
                                style: const TextStyle(color: Colors.white,
                                    fontSize: 24, fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(width: 14),
                            Column(crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Halo, ${nama.split(' ')[0]}! 👋',
                                  style: const TextStyle(color: Colors.white,
                                      fontSize: 18, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: kTeal.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(20)),
                                  child: Text(kelas,
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 12)),
                                ),
                              ]),
                          ]),
                          const SizedBox(height: 20),
                          Row(children: [
                            const Text('Skor Kamu:',
                                style: TextStyle(color: Colors.white70, fontSize: 13)),
                            const SizedBox(width: 10),
                            Text(
                              _loading ? '...'
                                  : (_skorBersih >= 0
                                      ? '+$_skorBersih'
                                      : '$_skorBersih'),
                              style: TextStyle(
                                color: _skorBersih >= 0 ? kGold : Colors.red.shade300,
                                fontSize: 32, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 6),
                            const Text('poin',
                                style: TextStyle(color: Colors.white54, fontSize: 13)),
                          ]),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Kartu ringkasan
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Row(children: [
                  Expanded(child: _StatCard(label: 'Total Prestasi',
                      value: '+$_totalPrestasi',
                      icon: Icons.emoji_events_rounded, color: kGreen,
                      bg: Colors.green.shade50)),
                  const SizedBox(width: 12),
                  Expanded(child: _StatCard(label: 'Total Pelanggaran',
                      value: '-$_totalPelanggaran',
                      icon: Icons.warning_amber_rounded, color: kRed,
                      bg: Colors.red.shade50)),
                ]),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: Row(children: [
                  Container(width: 4, height: 18, color: kTeal,
                      margin: const EdgeInsets.only(right: 8)),
                  const Text('Riwayat Catatan',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,
                        color: kNavy)),
                ]),
              ),
            ),

            _loading
                ? const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()))
                : _catatan.isEmpty
                    ? SliverFillRemaining(child: _buildEmpty('Belum ada catatan'))
                    : SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (ctx, i) => _SiswaCatatanCard(catatan: _catatan[i]),
                            childCount: _catatan.length,
                          ),
                        ),
                      ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

class _SiswaCatatanCard extends StatelessWidget {
  final Map catatan;
  const _SiswaCatatanCard({required this.catatan});
  @override
  Widget build(BuildContext context) {
    final isPelanggaran = catatan['tipe'] == 'pelanggaran';
    final color = isPelanggaran ? kRed : kGreen;
    final tanggal = catatan['tanggal']?.toString().substring(0, 10) ?? '-';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
            blurRadius: 8, offset: const Offset(0, 2))],
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.12),
          child: Icon(isPelanggaran ? Icons.warning_amber_rounded : Icons.star_rounded,
              color: color, size: 22),
        ),
        title: Text(catatan['jenis_nama'] ?? '-',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(tanggal,
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
          child: Text(
            '${isPelanggaran ? "-" : "+"}${catatan['poin']}',
            style: const TextStyle(color: Colors.white,
                fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  GURU DASHBOARD
// ══════════════════════════════════════════════════════════════════════════════
class GuruDashboard extends StatefulWidget {
  final Map<String, dynamic> guru;
  const GuruDashboard({super.key, required this.guru});
  @override
  State<GuruDashboard> createState() => _GuruDashboardState();
}

class _GuruDashboardState extends State<GuruDashboard> {
  int _navIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const _GuruOverviewPage(),
      const SiswaPage(),
      const CatatanPage(),
    ];
  }

  final _titles = ['Dashboard Guru', 'Data Siswa', 'Catatan Siswa'];

  @override
  Widget build(BuildContext context) {
    final namaParts = (widget.guru['nama'] as String? ?? 'G').split('');
    final inisial   = namaParts.isNotEmpty ? namaParts[0] : 'G';
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(children: [
          const Icon(Icons.person_pin, size: 20),
          const SizedBox(width: 8),
          Text(_titles[_navIndex],
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        ]),
        actions: [
          CircleAvatar(
            radius: 16, backgroundColor: kTeal,
            child: Text(inisial,
              style: const TextStyle(color: Colors.white,
                  fontWeight: FontWeight.bold, fontSize: 14)),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.logout, size: 20),
            onPressed: () => Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const LoginPage())),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: IndexedStack(index: _navIndex, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (i) => setState(() => _navIndex = i),
        backgroundColor: Colors.white,
        indicatorColor: kNavy.withOpacity(0.12),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard, color: kNavy), label: 'Overview'),
          NavigationDestination(icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people, color: kNavy), label: 'Siswa'),
          NavigationDestination(icon: Icon(Icons.note_alt_outlined),
              selectedIcon: Icon(Icons.note_alt, color: kNavy), label: 'Catatan'),
        ],
      ),
    );
  }
}

// ── Overview Guru ─────────────────────────────────────────────────────────────
class _GuruOverviewPage extends StatefulWidget {
  const _GuruOverviewPage();
  @override
  State<_GuruOverviewPage> createState() => _GuruOverviewPageState();
}

int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) {
    try { return int.parse(value); }
    catch (e) { return 0; }
  }
  if (value is num) return value.toInt();
  return 0;
}

class _GuruOverviewPageState extends State<_GuruOverviewPage> {
  List _statistik = [];
  bool _loading   = true;

  @override
  void initState() { super.initState(); _fetch(); }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final res = await http.get(Uri.parse("$baseUrl/siswa/statistik"));
      if (res.statusCode == 200) {
        setState(() => _statistik = json.decode(res.body) as List);
      }
    } catch (e) { debugPrint("Overview error: $e"); }
    finally { setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final totalSiswa      = _statistik.length;
    final totalPrestasi   = _statistik.fold<int>(0,
        (s, e) => s + _toInt(e['total_prestasi']));
    final totalPelanggaran= _statistik.fold<int>(0,
        (s, e) => s + _toInt(e['total_pelanggaran']));

    final Map<String, int> kelasCounts = {};
    for (final s in _statistik) {
      final k = (s['kelas'] as String?) ?? '-';
      kelasCounts[k] = (kelasCounts[k] ?? 0) + 1;
    }

    return RefreshIndicator(
      onRefresh: _fetch,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: _StatCard(label: 'Total Siswa', value: '$totalSiswa',
                icon: Icons.people, color: kNavy, bg: const Color(0xFFE8EEF5))),
            const SizedBox(width: 10),
            Expanded(child: _StatCard(label: 'Total Kelas',
                value: '${kelasCounts.length}', icon: Icons.class_,
                color: kTeal, bg: const Color(0xFFE0F7F6))),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _StatCard(label: 'Poin Prestasi',
                value: '+$totalPrestasi', icon: Icons.emoji_events,
                color: kGreen, bg: Colors.green.shade50)),
            const SizedBox(width: 10),
            Expanded(child: _StatCard(label: 'Poin Pelanggaran',
                value: '-$totalPelanggaran', icon: Icons.warning_amber,
                color: kRed, bg: Colors.red.shade50)),
          ]),

          const SizedBox(height: 20),
          _sectionTitle('Distribusi Kelas'),
          const SizedBox(height: 10),
          ...kelasCounts.entries.map((e) =>
              _KelasBar(kelas: e.key, count: e.value, total: totalSiswa)),

          const SizedBox(height: 20),
          _sectionTitle('Ranking Siswa 🏆'),
          const SizedBox(height: 10),
          ..._statistik.asMap().entries.map((entry) =>
              _RankingCard(rank: entry.key + 1, siswa: entry.value)),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }

  Widget _sectionTitle(String t) => Row(children: [
    Container(width: 4, height: 18, color: kTeal,
        margin: const EdgeInsets.only(right: 8)),
    Text(t, style: const TextStyle(fontSize: 15,
        fontWeight: FontWeight.bold, color: kNavy)),
  ]);
}

class _KelasBar extends StatelessWidget {
  final String kelas;
  final int count, total;
  const _KelasBar({required this.kelas, required this.count, required this.total});
  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : count / total;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(kelas, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          Text('$count siswa', style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ]),
        const SizedBox(height: 8),
        ClipRRect(borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: pct, backgroundColor: kBg,
              color: kNavy, minHeight: 6)),
      ]),
    );
  }
}

class _RankingCard extends StatelessWidget {
  final int rank;
  final Map siswa;
  const _RankingCard({required this.rank, required this.siswa});
  @override
  Widget build(BuildContext context) {
    final skor       = _toInt(siswa['skor_bersih']);
    final isPositive = skor >= 0;
    Color medalColor = Colors.grey;
    if (rank == 1) medalColor = kGold;
    if (rank == 2) medalColor = Colors.blueGrey.shade400;
    if (rank == 3) medalColor = Colors.brown.shade400;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
        border: rank <= 3
            ? Border.all(color: medalColor.withOpacity(0.4), width: 1.5)
            : null,
      ),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
              color: rank <= 3 ? medalColor : Colors.grey.shade200,
              shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(
            rank <= 3 ? ['🥇', '🥈', '🥉'][rank - 1] : '$rank',
            style: TextStyle(fontSize: rank <= 3 ? 16 : 13,
                fontWeight: FontWeight.bold,
                color: rank <= 3 ? Colors.white : Colors.grey.shade600),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text((siswa['nama'] as String?) ?? '-',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            Text((siswa['kelas'] as String?) ?? '-',
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${isPositive ? "+" : ""}$skor poin',
            style: TextStyle(fontWeight: FontWeight.bold,
                color: isPositive ? kGreen : kRed, fontSize: 14)),
          Text('${(siswa['total_catatan'] as num?)?.toInt() ?? 0} catatan',
            style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ]),
      ]),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  PAGE: SISWA CRUD (GURU)
// ══════════════════════════════════════════════════════════════════════════════
class SiswaPage extends StatefulWidget {
  const SiswaPage({super.key});
  @override
  State<SiswaPage> createState() => _SiswaPageState();
}

class _SiswaPageState extends State<SiswaPage> {
  List _siswa = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _fetch(); }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final res = await http.get(Uri.parse("$baseUrl/siswa"));
      if (res.statusCode == 200)
        setState(() => _siswa = json.decode(res.body) as List);
    } catch (e) { _msg("Gagal memuat: $e", true); }
    finally { setState(() => _loading = false); }
  }

  Future<void> _tambah(String nama, String kelas, String nis) async {
    try {
      final res = await http.post(Uri.parse("$baseUrl/siswa"),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'nama': nama, 'kelas': kelas, 'nis': nis}));
      if (res.statusCode == 200) { _msg("Siswa ditambahkan!"); _fetch(); }
    } catch (e) { _msg("Error: $e", true); }
  }

  Future<void> _edit(int id, String nama, String kelas, String nis) async {
    try {
      final res = await http.put(Uri.parse("$baseUrl/siswa/$id"),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'nama': nama, 'kelas': kelas, 'nis': nis}));
      if (res.statusCode == 200) { _msg("Siswa diperbarui!"); _fetch(); }
    } catch (e) { _msg("Error: $e", true); }
  }

  Future<void> _hapus(int id) async {
    try {
      final res = await http.delete(Uri.parse("$baseUrl/siswa/$id"));
      if (res.statusCode == 200) { _msg("Siswa dihapus!"); _fetch(); }
    } catch (e) { _msg("Error: $e", true); }
  }

  void _msg(String m, [bool err = false]) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(m), backgroundColor: err ? kRed : kGreen));
  }

  void _openDialog({Map? siswa}) {
    final namaCtrl  = TextEditingController(text: siswa?['nama']  ?? '');
    final kelasCtrl = TextEditingController(text: siswa?['kelas'] ?? '');
    final nisCtrl   = TextEditingController(text: siswa?['nis']   ?? '');
    final isEdit    = siswa != null;

    showDialog(context: context, builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(isEdit ? 'Edit Siswa' : 'Tambah Siswa',
          style: const TextStyle(fontWeight: FontWeight.bold)),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min,
        children: [
          _field(namaCtrl,  'Nama Lengkap', Icons.person),
          const SizedBox(height: 12),
          _field(kelasCtrl, 'Kelas',        Icons.class_),
          const SizedBox(height: 12),
          _field(nisCtrl,   'NIS',          Icons.badge),
        ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: kNavy, foregroundColor: Colors.white),
          onPressed: () {
            if (namaCtrl.text.isEmpty || kelasCtrl.text.isEmpty || nisCtrl.text.isEmpty) {
              _msg("Semua field wajib diisi!", true); return;
            }
            Navigator.pop(ctx);
            if (isEdit) _edit(siswa['id'] as int, namaCtrl.text, kelasCtrl.text, nisCtrl.text);
            else        _tambah(namaCtrl.text, kelasCtrl.text, nisCtrl.text);
          },
          child: Text(isEdit ? 'Simpan' : 'Tambah'),
        ),
      ],
    ));
  }

  void _confirmHapus(int id, String nama) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Hapus Siswa?', style: TextStyle(fontWeight: FontWeight.bold)),
      content: Text('Yakin hapus "$nama"?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: kRed, foregroundColor: Colors.white),
          onPressed: () { Navigator.pop(ctx); _hapus(id); },
          child: const Text('Hapus'),
        ),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _siswa.isEmpty
              ? _buildEmpty('Belum ada data siswa')
              : RefreshIndicator(
                  onRefresh: _fetch,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _siswa.length,
                    itemBuilder: (ctx, i) {
                      final s = _siswa[i];
                      return _SiswaCard(
                        siswa: s,
                        onEdit:   () => _openDialog(siswa: s),
                        onDelete: () => _confirmHapus(s['id'] as int, s['nama'] as String),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openDialog(),
        backgroundColor: kNavy, foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add),
        label: const Text('Tambah Siswa'),
      ),
    );
  }
}

class _SiswaCard extends StatelessWidget {
  final Map siswa;
  final VoidCallback onEdit, onDelete;
  const _SiswaCard({required this.siswa, required this.onEdit, required this.onDelete});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
              blurRadius: 8, offset: const Offset(0, 2))]),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(backgroundColor: kNavy,
          child: Text(((siswa['nama'] as String?) ?? 'S')[0].toUpperCase(),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
        title: Text((siswa['nama'] as String?) ?? '-',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 3),
          Row(children: [const Icon(Icons.class_, size: 12, color: Colors.grey),
            const SizedBox(width: 4),
            Text((siswa['kelas'] as String?) ?? '-', style: const TextStyle(fontSize: 12))]),
          Row(children: [const Icon(Icons.badge, size: 12, color: Colors.grey),
            const SizedBox(width: 4),
            Text('NIS: ${(siswa['nis'] as String?) ?? '-'}', style: const TextStyle(fontSize: 12))]),
        ]),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(icon: const Icon(Icons.edit_outlined, color: kNavy, size: 20),
              onPressed: onEdit),
          IconButton(icon: const Icon(Icons.delete_outline, color: kRed, size: 20),
              onPressed: onDelete),
        ]),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  PAGE: CATATAN CRUD (GURU)
// ══════════════════════════════════════════════════════════════════════════════
class CatatanPage extends StatefulWidget {
  const CatatanPage({super.key});
  @override
  State<CatatanPage> createState() => _CatatanPageState();
}

class _CatatanPageState extends State<CatatanPage> with SingleTickerProviderStateMixin {
  List _catatan = [], _siswa = [], _jenis = [];
  bool _loading = true;
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _tabCtrl.addListener(() => setState(() {}));
    _fetch();
  }

  @override
  void dispose() { _tabCtrl.dispose(); super.dispose(); }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final r = await Future.wait([
        http.get(Uri.parse("$baseUrl/catatan")),
        http.get(Uri.parse("$baseUrl/siswa")),
        http.get(Uri.parse("$baseUrl/jenis_catatan")),
      ]);
      setState(() {
        _catatan = json.decode(r[0].body) as List;
        _siswa   = json.decode(r[1].body) as List;
        _jenis   = json.decode(r[2].body) as List;
      });
    } catch (e) { _msg("Error: $e", true); }
    finally { setState(() => _loading = false); }
  }

  Future<void> _tambah(Map<String, dynamic> b) async {
    try {
      final res = await http.post(Uri.parse("$baseUrl/catatan"),
          headers: {'Content-Type': 'application/json'}, body: json.encode(b));
      if (res.statusCode == 200) { _msg("Catatan ditambahkan!"); _fetch(); }
    } catch (e) { _msg("Error: $e", true); }
  }

  Future<void> _edit(int id, Map<String, dynamic> b) async {
    try {
      final res = await http.put(Uri.parse("$baseUrl/catatan/$id"),
          headers: {'Content-Type': 'application/json'}, body: json.encode(b));
      if (res.statusCode == 200) { _msg("Catatan diperbarui!"); _fetch(); }
    } catch (e) { _msg("Error: $e", true); }
  }

  Future<void> _hapus(int id) async {
    try {
      final res = await http.delete(Uri.parse("$baseUrl/catatan/$id"));
      if (res.statusCode == 200) { _msg("Catatan dihapus!"); _fetch(); }
    } catch (e) { _msg("Error: $e", true); }
  }

  void _msg(String m, [bool err = false]) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(m), backgroundColor: err ? kRed : kGreen));
  }

  void _openDialog({Map? catatan}) {
    final tipe       = _tabCtrl.index == 0 ? 'pelanggaran' : 'prestasi';
    final jenisByTipe = _jenis.where((j) => j['tipe'] == tipe).toList();

    String? selSiswa = catatan != null
        ? _siswa.firstWhere((s) => s['nama'] == catatan['nama_siswa'],
            orElse: () => _siswa.isNotEmpty ? _siswa[0] : {})['id']?.toString()
        : null;
    String? selJenis = catatan != null
        ? _jenis.firstWhere((j) => j['nama'] == catatan['jenis_nama'],
            orElse: () => jenisByTipe.isNotEmpty ? jenisByTipe[0] : {})['id_jenis']?.toString()
        : null;

    final tglCtrl = TextEditingController(
        text: catatan?['tanggal'] != null
            ? catatan!['tanggal'].toString().substring(0, 10)
            : DateTime.now().toString().substring(0, 10));
    final ketCtrl = TextEditingController(text: (catatan?['keterangan'] ?? '') as String);
    final isEdit  = catatan != null;

    showDialog(context: context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDlg) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(isEdit ? 'Edit Catatan'
            : 'Tambah ${tipe == 'pelanggaran' ? 'Pelanggaran' : 'Prestasi'}',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          _dropdownField('Pilih Siswa', selSiswa,
            _siswa.map<DropdownMenuItem<String>>((s) => DropdownMenuItem(
                value: s['id'].toString(), child: Text(s['nama'] as String))).toList(),
            (v) => setDlg(() => selSiswa = v)),
          const SizedBox(height: 12),
          _dropdownField('Pilih Jenis', selJenis,
            jenisByTipe.map<DropdownMenuItem<String>>((j) => DropdownMenuItem(
                value: j['id_jenis'].toString(),
                child: Text('${j['nama']} (${j['poin']}p)'))).toList(),
            (v) => setDlg(() => selJenis = v)),
          const SizedBox(height: 12),
          _field(tglCtrl, 'Tanggal (YYYY-MM-DD)', Icons.calendar_today),
          const SizedBox(height: 12),
          _field(ketCtrl, 'Keterangan (opsional)', Icons.notes, maxLines: 3),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: kNavy, foregroundColor: Colors.white),
            onPressed: () {
              if (selSiswa == null || selJenis == null || tglCtrl.text.isEmpty) {
                _msg("Siswa, jenis, dan tanggal wajib diisi!", true); return;
              }
              Navigator.pop(ctx);
              final body = {
                'id_siswa': int.parse(selSiswa!),
                'id_jenis': int.parse(selJenis!),
                'tanggal' : tglCtrl.text,
                'keterangan': ketCtrl.text,
              };
              if (isEdit) _edit((catatan!['id_catatan'] as int), body);
              else        _tambah(body);
            },
            child: Text(isEdit ? 'Simpan' : 'Tambah'),
          ),
        ],
      ),
    ));
  }

  void _confirmHapus(int id, String nama) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Hapus Catatan?', style: TextStyle(fontWeight: FontWeight.bold)),
      content: Text('Yakin hapus catatan milik "$nama"?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: kRed, foregroundColor: Colors.white),
          onPressed: () { Navigator.pop(ctx); _hapus(id); },
          child: const Text('Hapus'),
        ),
      ],
    ));
  }

  List get _pelanggaran => _catatan.where((c) => c['tipe'] == 'pelanggaran').toList();
  List get _prestasi    => _catatan.where((c) => c['tipe'] == 'prestasi').toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Column(children: [
        Container(color: kNavy,
          child: TabBar(controller: _tabCtrl,
            indicatorColor: kGold, indicatorWeight: 3,
            labelColor: Colors.white, unselectedLabelColor: Colors.white60,
            tabs: const [Tab(text: '⚠️  Pelanggaran'), Tab(text: '🏆  Prestasi')])),
        Expanded(child: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(controller: _tabCtrl, children: [
              _buildList(_pelanggaran), _buildList(_prestasi)])),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openDialog(),
        backgroundColor: _tabCtrl.index == 0 ? kRed : kGreen,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(_tabCtrl.index == 0 ? 'Tambah Pelanggaran' : 'Tambah Prestasi'),
      ),
    );
  }

  Widget _buildList(List data) {
    if (data.isEmpty) return _buildEmpty('Belum ada catatan');
    return RefreshIndicator(onRefresh: _fetch,
      child: ListView.builder(padding: const EdgeInsets.all(16),
        itemCount: data.length,
        itemBuilder: (ctx, i) {
          final c = data[i];
          return _CatatanCard(catatan: c,
            onEdit:   () => _openDialog(catatan: c),
            onDelete: () => _confirmHapus(c['id_catatan'] as int,
                c['nama_siswa'] as String));
        }));
  }
}

class _CatatanCard extends StatelessWidget {
  final Map catatan;
  final VoidCallback onEdit, onDelete;
  const _CatatanCard({required this.catatan, required this.onEdit, required this.onDelete});
  @override
  Widget build(BuildContext context) {
    final isPelanggaran = catatan['tipe'] == 'pelanggaran';
    final color = isPelanggaran ? kRed : kGreen;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
              blurRadius: 8, offset: const Offset(0, 2))],
          border: Border(left: BorderSide(color: color, width: 4))),
      child: Padding(padding: const EdgeInsets.all(12),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(isPelanggaran ? Icons.warning_amber_rounded : Icons.emoji_events,
                    color: color, size: 16),
                const SizedBox(width: 5),
                Expanded(child: Text((catatan['jenis_nama'] ?? '-') as String,
                    style: TextStyle(fontWeight: FontWeight.bold,
                        color: color, fontSize: 13))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: color,
                      borderRadius: BorderRadius.circular(20)),
                  child: Text('${isPelanggaran ? '-' : '+'}${_toInt(catatan['poin'])}p',
                    style: const TextStyle(color: Colors.white,
                        fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ]),
              const SizedBox(height: 6),
              Row(children: [
                const Icon(Icons.person, size: 13, color: Colors.grey),
                const SizedBox(width: 4),
                Text((catatan['nama_siswa'] ?? '-') as String,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(width: 8),
                Text('· ${catatan['kelas'] ?? ''}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ]),
              const SizedBox(height: 3),
              Row(children: [
                const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
                const SizedBox(width: 4),
                Text(catatan['tanggal']?.toString().substring(0, 10) ?? '-',
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ]),
              if (((catatan['keterangan'] ?? '') as String).isNotEmpty) ...[
                const SizedBox(height: 3),
                Text((catatan['keterangan'] as String?) ?? '',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                    maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ])),
          Column(children: [
            IconButton(icon: const Icon(Icons.edit_outlined, color: kNavy, size: 18),
                onPressed: onEdit),
            IconButton(icon: const Icon(Icons.delete_outline, color: kRed, size: 18),
                onPressed: onDelete),
          ]),
        ])),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  SHARED WIDGETS & HELPERS
// ══════════════════════════════════════════════════════════════════════════════
class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color, bg;
  const _StatCard({required this.label, required this.value,
      required this.icon, required this.color, required this.bg});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
              blurRadius: 8, offset: const Offset(0, 2))]),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withOpacity(0.15),
              shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 20)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: TextStyle(fontWeight: FontWeight.bold,
                fontSize: 18, color: color)),
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ])),
      ]),
    );
  }
}

Widget _field(TextEditingController ctrl, String label, IconData icon,
    {int maxLines = 1}) {
  return TextFormField(
    controller: ctrl,
    maxLines: maxLines,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 18, color: kNavy),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: kTeal, width: 2)),
      filled: true, fillColor: kBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      labelStyle: const TextStyle(fontSize: 13),
    ),
  );
}

Widget _dropdownField(String hint, String? value,
    List<DropdownMenuItem<String>> items, ValueChanged<String?> onChanged) {
  return DropdownButtonFormField<String>(
    isExpanded: true,
    hint: Text(hint, style: const TextStyle(fontSize: 13)),
    value: value,
    items: items,
    onChanged: onChanged,
    decoration: InputDecoration(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: kTeal, width: 2)),
      filled: true, fillColor: kBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
  );
}

Widget _buildEmpty(String msg) => Center(
  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Icon(Icons.inbox_outlined, size: 64, color: Colors.grey.shade400),
    const SizedBox(height: 12),
    Text(msg, style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
  ]),
);