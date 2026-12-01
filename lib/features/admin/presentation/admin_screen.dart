import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/providers/local_state.dart';
import '../../../shared/widgets/klik_ui.dart';
import '../../auth/logic/session_provider.dart';

class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _loading = true;
  String? _error;

  Map<String, dynamic>? _stats;
  List<Map<String, dynamic>> _users = [];
  String _userSearchQuery = '';
  String _userRoleFilter = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadAdminData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAdminData() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final client = ref.read(authApiClientProvider);
      final stats = await client.getAdminStats();
      final users = await client.getAdminUsers();
      if (mounted) {
        setState(() {
          _stats = stats;
          _users = users;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Gagal memuat data admin: $e';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel Pengelola / Admin'),
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              )
            : IconButton(
                icon: const Icon(Icons.sports_soccer),
                tooltip: 'Lihat Tampilan Pemain',
                onPressed: () => context.go('/'),
              ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Segarkan data',
            onPressed: _loadAdminData,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar Akun Admin',
            onPressed: () async {
              final ok = await confirmAction(
                context,
                'Keluar Akun?',
                'Apakah kamu ingin keluar dari akun Admin?',
              );
              if (ok) {
                ref.read(authApiClientProvider).logout();
                ref.read(sessionProvider.notifier).state = null;
                await ref.read(localStateProvider.notifier).change((j) => j['onboarded'] = false);
                if (context.mounted) context.go('/welcome');
              }
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: accent,
          labelColor: accent,
          tabs: const [
            Tab(text: 'Statistik & Laporan', icon: Icon(Icons.analytics_outlined)),
            Tab(text: 'Kelola Pengguna', icon: Icon(Icons.people_alt_outlined)),
            Tab(text: 'Blok & Squad', icon: Icon(Icons.groups_outlined)),
            Tab(text: 'Kelola Agenda', icon: Icon(Icons.event_note_outlined)),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        KButton('Coba Lagi', onPressed: _loadAdminData),
                      ],
                    ),
                  ),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildStatsTab(),
                    _buildUsersTab(),
                    _buildCommunitiesAndSquadsTab(),
                    _buildAgendasTab(),
                  ],
                ),
    );
  }

  // ════════════════════════════════════════════════════════════
  // UC-15: Lihat Laporan & Statistik
  // ════════════════════════════════════════════════════════════
  Widget _buildStatsTab() {
    final stats = _stats ?? {};
    final totalUsers = stats['totalUsers'] ?? _users.length;
    final totalActivities = stats['totalActivities'] ?? 0;
    final totalVenues = stats['totalVenues'] ?? 0;
    final totalBookings = stats['totalBookings'] ?? 0;
    final totalRevenue = stats['totalRevenue'] ?? 0;
    final confirmedBookings = stats['confirmedBookings'] ?? 0;
    final usersByRole = (stats['usersByRole'] as Map?) ?? {};
    final activitiesBySport = (stats['activitiesBySport'] as Map?) ?? {};

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Laporan & Ringkasan Sistem (UC-15)',
          style: textStyle(18, weight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Statistik menyeluruh ekosistem KLIK, pengguna, agenda, dan transaksi.',
          style: textStyle(12, color: secondary(context)),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                title: 'Total Pengguna',
                value: '$totalUsers',
                icon: Icons.people,
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                title: 'Total Agenda',
                value: '$totalActivities',
                icon: Icons.event,
                color: Colors.orange,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                title: 'Total Lapangan',
                value: '$totalVenues',
                icon: Icons.stadium,
                color: Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                title: 'Total Booking',
                value: '$totalBookings',
                subtitle: '$confirmedBookings disetujui',
                icon: Icons.confirmation_number,
                color: Colors.purple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _MetricCard(
          title: 'Total Pembayaran Masuk (QRIS)',
          value: rupiah(totalRevenue is num ? totalRevenue.toInt() : 0),
          subtitle: '${stats['paidCheckouts'] ?? 0} transaksi berhasil',
          icon: Icons.payments,
          color: accent,
        ),
        const SizedBox(height: 20),
        Text(
          'Distribusi Pengguna Berdasarkan Peran',
          style: textStyle(15, weight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        KCard(
          child: Column(
            children: [
              _RoleRow('Pemain / Pengguna', usersByRole['pemain'] ?? 0, Colors.teal),
              const Divider(height: 16),
              _RoleRow('Pemilik Lapangan', usersByRole['pemilik'] ?? 0, Colors.deepPurple),
              const Divider(height: 16),
              _RoleRow('Pengelola / Admin', usersByRole['admin'] ?? 0, Colors.redAccent),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Aktivitas Berdasarkan Cabang Olahraga',
          style: textStyle(15, weight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        KCard(
          child: Column(
            children: [
              for (final sport in sports) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Text(sport, style: textStyle(13, weight: FontWeight.w600)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${activitiesBySport[sport] ?? 0} agenda',
                          style: textStyle(11, weight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                if (sport != sports.last) const Divider(height: 12),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ════════════════════════════════════════════════════════════
  // UC-12: Kelola Data Pengguna & Ubah Peran
  // ════════════════════════════════════════════════════════════
  Widget _buildUsersTab() {
    final filteredUsers = _users.where((u) {
      final name = (u['displayName'] as String? ?? '').toLowerCase();
      final email = (u['email'] as String? ?? '').toLowerCase();
      final city = (u['city'] as String? ?? '').toLowerCase();
      final role = (u['role'] as String? ?? 'pemain').toLowerCase();
      final q = _userSearchQuery.toLowerCase();
      final matchQuery = name.contains(q) || email.contains(q) || city.contains(q);
      final matchRole = _userRoleFilter == 'all' || role == _userRoleFilter;
      return matchQuery && matchRole;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Cari pengguna berdasarkan nama, email, kota...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            onChanged: (v) => setState(() => _userSearchQuery = v),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              _buildFilterChip('all', 'Semua (${_users.length})'),
              const SizedBox(width: 6),
              _buildFilterChip(
                'pemain',
                'Pemain (${_users.where((u) => (u['role'] as String? ?? 'pemain').toLowerCase() == 'pemain').length})',
              ),
              const SizedBox(width: 6),
              _buildFilterChip(
                'pemilik',
                'Pemilik (${_users.where((u) => (u['role'] as String? ?? '').toLowerCase() == 'pemilik').length})',
              ),
              const SizedBox(width: 6),
              _buildFilterChip(
                'admin',
                'Admin (${_users.where((u) => (u['role'] as String? ?? '').toLowerCase() == 'admin').length})',
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              Text(
                'Menampilkan ${filteredUsers.length} pengguna',
                style: textStyle(12, color: secondary(context)),
              ),
            ],
          ),
        ),
        Expanded(
          child: filteredUsers.isEmpty
              ? Center(
                  child: Text(
                    'Tidak ada pengguna ditemukan.',
                    style: textStyle(14, color: secondary(context)),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredUsers.length,
                  itemBuilder: (context, index) {
                    final user = filteredUsers[index];
                    final rawUserId = user['id'];
                    final userId = rawUserId is num
                        ? rawUserId.toInt()
                        : int.tryParse(rawUserId?.toString() ?? '');
                    final role = user['role'] as String? ?? 'pemain';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: KCard(
                        padding: 14,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                UserAvatar(
                                  name: user['displayName'] as String? ?? 'Pemain',
                                  size: 44,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user['displayName'] as String? ?? 'Pemain',
                                        style: textStyle(15, weight: FontWeight.w700),
                                      ),
                                      Text(
                                        '${user['email']} • ${user['city'] ?? '-'}',
                                        style: textStyle(12, color: secondary(context)),
                                      ),
                                    ],
                                  ),
                                ),
                                _RolePill(
                                  role,
                                  onTap: userId == null
                                      ? null
                                      : () => _showChangeRoleDialog(user),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              alignment: WrapAlignment.end,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                Text(
                                  'ID Akun: #$userId',
                                  style: textStyle(11, color: secondary(context)),
                                ),
                                OutlinedButton.icon(
                                  icon: const Icon(Icons.manage_accounts, size: 16, color: accent),
                                  label: Text(
                                    'Ubah Peran',
                                    style: textStyle(12, color: accent, weight: FontWeight.w700),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: accent),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: userId == null
                                      ? null
                                      : () => _showChangeRoleDialog(user),
                                ),
                                OutlinedButton.icon(
                                  icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                                  label: Text(
                                    'Hapus',
                                    style: textStyle(12, color: Colors.red),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Colors.red),
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: userId == null
                                      ? null
                                      : () async {
                                    final confirm = await confirmAction(
                                      context,
                                      'Hapus Pengguna?',
                                      'Yakin ingin menghapus ${user['displayName']}? Aksi ini permanen.',
                                    );
                                    if (confirm) {
                                      try {
                                        await ref
                                            .read(authApiClientProvider)
                                            .deleteAdminUser(userId);
                                        _loadAdminData();
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('Pengguna berhasil dihapus.'),
                                            ),
                                          );
                                        }
                                      } catch (e) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text('Gagal: $e'),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                        }
                                      }
                                    }
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String key, String label) {
    final selected = _userRoleFilter == key;
    return ChoiceChip(
      label: Text(
        label,
        style: textStyle(
          11,
          weight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? Colors.white : secondary(context),
        ),
      ),
      selected: selected,
      selectedColor: accent,
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      onSelected: (_) => setState(() => _userRoleFilter = key),
    );
  }

  Future<void> _showChangeRoleDialog(Map<String, dynamic> user) async {
    final rawUserId = user['id'];
    final userId = rawUserId is num
        ? rawUserId.toInt()
        : int.tryParse(rawUserId?.toString() ?? '');
    if (userId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ID pengguna tidak valid.')),
        );
      }
      return;
    }
    final currentRole = (user['role'] as String? ?? 'pemain').toLowerCase();
    String selectedRole = currentRole;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Row(
                children: [
                  const Icon(Icons.manage_accounts, color: accent),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('Ubah Peran Pengguna'),
                  ),
                ],
              ),
              content: SizedBox(
                width: 440,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Theme.of(context).dividerColor),
                        ),
                        child: Row(
                          children: [
                            UserAvatar(
                              name: user['displayName'] as String? ?? 'Pemain',
                              size: 40,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user['displayName'] as String? ?? 'Pemain',
                                    style: textStyle(14, weight: FontWeight.w700),
                                  ),
                                  Text(
                                    '${user['email']}',
                                    style: textStyle(12, color: secondary(context)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Pilih peran baru untuk pengguna:',
                        style: textStyle(13, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      _buildRoleDialogTile(
                        roleKey: 'pemain',
                        title: 'Pemain / Pengguna',
                        description: 'Mencari rekan, booking lapangan, ikuti room/event mabar & turnamen tanding.',
                        color: Colors.teal,
                        icon: Icons.sports_soccer,
                        isSelected: selectedRole == 'pemain',
                        onTap: () => setDialogState(() => selectedRole = 'pemain'),
                      ),
                      const SizedBox(height: 8),
                      _buildRoleDialogTile(
                        roleKey: 'pemilik',
                        title: 'Pemilik Lapangan',
                        description: 'Mengelola ketersediaan lapangan/venue dan meninjau/konfirmasi booking masuk dari pemain.',
                        color: Colors.purple,
                        icon: Icons.stadium,
                        isSelected: selectedRole == 'pemilik',
                        onTap: () => setDialogState(() => selectedRole = 'pemilik'),
                      ),
                      const SizedBox(height: 8),
                      _buildRoleDialogTile(
                        roleKey: 'admin',
                        title: 'Pengelola / Admin',
                        description: 'Akses penuh: kelola data seluruh pengguna, pantau laporan analitik, agenda, dan blok komunitas.',
                        color: Colors.red,
                        icon: Icons.admin_panel_settings,
                        isSelected: selectedRole == 'admin',
                        onTap: () => setDialogState(() => selectedRole = 'admin'),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    if (selectedRole == currentRole) {
                      Navigator.pop(dialogCtx);
                      return;
                    }
                    Navigator.pop(dialogCtx);
                    final sm = ScaffoldMessenger.of(context);
                    try {
                      final savedRole = await ref
                          .read(authApiClientProvider)
                          .updateAdminUserRole(userId, selectedRole);
                      final userIndex = _users.indexWhere((u) {
                      final rawId = u['id'];
                      final id = rawId is num
                          ? rawId.toInt()
                          : int.tryParse(rawId?.toString() ?? '');
                      return id == userId;
                    });
                      if (userIndex >= 0 && mounted) {
                        setState(() => _users[userIndex]['role'] = savedRole);
                      }
                      if (mounted) {
                        sm.showSnackBar(
                          SnackBar(
                            content: Text(
                              'Peran ${user['displayName']} berhasil diubah menjadi ${selectedRole.toUpperCase()}.',
                            ),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                      await _loadAdminData();
                    } catch (e) {
                      if (mounted) {
                        sm.showSnackBar(
                          SnackBar(
                            content: Text('Gagal mengubah peran: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                  child: const Text('Simpan Peran'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildRoleDialogTile({
    required String roleKey,
    required String title,
    required String description,
    required Color color,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.1) : null,
          border: Border.all(
            color: isSelected ? color : Theme.of(context).dividerColor,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(title, style: textStyle(13, weight: FontWeight.w700)),
                      const Spacer(),
                      if (isSelected)
                        Icon(Icons.check_circle, color: color, size: 18),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: textStyle(11, color: secondary(context)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════
  // UC-13: Kelola Blok & Squad
  // ════════════════════════════════════════════════════════════
  Widget _buildCommunitiesAndSquadsTab() {
    final localData = ref.watch(localStateProvider).asData?.value ?? {};
    final rankedMatches = (localData['rankedMatches'] as Map?) ?? {};
    final stats = _stats ?? {};
    final commStats = (stats['communityMembers'] as Map?) ?? {};

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Kelola Blok Komunitas (7 Cabang Olahraga)',
          style: textStyle(16, weight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Daftar blok komunitas tempat para pemain berjejaring dan bergabung.',
          style: textStyle(12, color: secondary(context)),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < sports.length; i++) ...[
          KCard(
            padding: 12,
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: FigmaIcon(sportIcons[i], color: accent),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Komunitas ${sports[i]}',
                        style: textStyle(14, weight: FontWeight.w700),
                      ),
                      Text(
                        '${commStats[sports[i]] ?? 0} anggota terdaftar',
                        style: textStyle(12, color: secondary(context)),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.chat_bubble_outline, size: 16),
                  label: const Text('Buka Chat'),
                  onPressed: () => context.push('/community-chat/${Uri.encodeComponent(sports[i])}'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 20),
        Text(
          'Kelola Squad / Tim Pertandingan Terdaftar',
          style: textStyle(16, weight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Squad yang terdaftar pada pertandingan berperingkat (Ranked).',
          style: textStyle(12, color: secondary(context)),
        ),
        const SizedBox(height: 12),
        if (rankedMatches.isEmpty)
          const KCard(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: Text('Belum ada squad pertandingan terdaftar.'),
              ),
            ),
          )
        else
          for (final entry in rankedMatches.entries) ...[
            Builder(builder: (context) {
              final match = entry.value as Map;
              final teamA = match['teamA'] as Map?;
              final teamB = match['teamB'] as Map?;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: KCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pertandingan: ${entry.key}',
                        style: textStyle(12, color: secondary(context)),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  teamA?['name'] ?? 'Tim A',
                                  style: textStyle(14, weight: FontWeight.w700),
                                ),
                                Text(
                                  'Kapten: ${teamA?['captainName'] ?? '-'}',
                                  style: textStyle(11, color: secondary(context)),
                                ),
                              ],
                            ),
                          ),
                          Text(' VS ', style: textStyle(12, weight: FontWeight.w800, color: accent)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  teamB?['name'] ?? 'Menunggu Tim B',
                                  style: textStyle(14, weight: FontWeight.w700),
                                ),
                                Text(
                                  teamB != null ? 'Kapten: ${teamB['captainName'] ?? '-'}' : '-',
                                  style: textStyle(11, color: secondary(context)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
      ],
    );
  }

  // ════════════════════════════════════════════════════════════
  // UC-14: Kelola Agenda
  // ════════════════════════════════════════════════════════════
  Widget _buildAgendasTab() {
    final localData = ref.watch(localStateProvider).asData?.value ?? {};
    final activities = (localData['activities'] as List?) ?? [];

    return activities.isEmpty
        ? Center(
            child: Text(
              'Belum ada agenda.',
              style: textStyle(14, color: secondary(context)),
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: activities.length,
            itemBuilder: (context, index) {
              final act = activities[index] as Map;
              final actId = act['id'] as String;
              final title = act['title'] as String? ?? 'Agenda';
              final venue = act['venue'] as String? ?? '-';
              final sport = act['sport'] as String? ?? '-';
              final mode = act['mode'] as String? ?? 'Kasual';
              final price = act['price'] as int? ?? 0;
              final occupied = act['occupied'] as int? ?? 0;
              final capacity = act['capacity'] as int? ?? 0;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: KCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: mode == 'Berperingkat' ? Colors.amber.withValues(alpha: 0.2) : Colors.blue.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              mode,
                              style: textStyle(11, weight: FontWeight.w700, color: mode == 'Berperingkat' ? Colors.orange.shade800 : Colors.blue.shade800),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(sport, style: textStyle(12, color: secondary(context))),
                          const Spacer(),
                          Text(
                            price > 0 ? rupiah(price) : 'Gratis',
                            style: textStyle(13, weight: FontWeight.w700, color: accent),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(title, style: textStyle(16, weight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(
                        'Lokasi: $venue • Peserta: $occupied/$capacity',
                        style: textStyle(12, color: secondary(context)),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton.icon(
                            icon: const Icon(Icons.visibility_outlined, size: 16),
                            label: const Text('Detail'),
                            onPressed: () => context.push('/activity/$actId'),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                            label: Text('Hapus Agenda', style: textStyle(12, color: Colors.red)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.red),
                            ),
                            onPressed: () async {
                              final ok = await confirmAction(
                                context,
                                'Hapus Agenda?',
                                'Agenda "$title" akan dihapus secara permanen dari server.',
                              );
                              if (ok) {
                                try {
                                  await ref
                                      .read(authApiClientProvider)
                                      .deleteAdminActivity(actId);
                                  await ref.read(localStateProvider.notifier).refreshSync();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Agenda berhasil dihapus.')),
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Gagal: $e'), backgroundColor: Colors.red),
                                    );
                                  }
                                }
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    required this.color,
  });

  final String title, value;
  final String? subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return KCard(
      padding: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: textStyle(11, color: secondary(context)),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: textStyle(20, weight: FontWeight.w800),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: textStyle(10, color: secondary(context)),
            ),
          ],
        ],
      ),
    );
  }
}

class _RoleRow extends StatelessWidget {
  const _RoleRow(this.label, this.count, this.color);
  final String label;
  final dynamic count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label, style: textStyle(13, weight: FontWeight.w600)),
        const Spacer(),
        Text('$count pengguna', style: textStyle(13, weight: FontWeight.w700)),
      ],
    );
  }
}

class _RolePill extends StatelessWidget {
  const _RolePill(this.role, {this.onTap});
  final String role;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String text;
    IconData icon;
    switch (role.toLowerCase()) {
      case 'admin':
        bg = Colors.red.shade100;
        fg = Colors.red.shade800;
        text = 'Admin';
        icon = Icons.admin_panel_settings;
        break;
      case 'pemilik':
        bg = Colors.purple.shade100;
        fg = Colors.purple.shade800;
        text = 'Pemilik Lapangan';
        icon = Icons.stadium;
        break;
      default:
        bg = Colors.teal.shade100;
        fg = Colors.teal.shade800;
        text = 'Pemain';
        icon = Icons.sports_soccer;
        break;
    }
    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(
            text,
            style: textStyle(11, weight: FontWeight.w700, color: fg),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 4),
            Icon(Icons.edit, size: 11, color: fg),
          ],
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: content,
      );
    }
    return content;
  }
}
