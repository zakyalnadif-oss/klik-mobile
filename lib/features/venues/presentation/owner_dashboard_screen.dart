import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../data/providers/local_state.dart';
import '../../../shared/widgets/klik_ui.dart';
import '../../auth/logic/session_provider.dart';

class OwnerDashboardScreen extends ConsumerStatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  ConsumerState<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends ConsumerState<OwnerDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _loading = true;
  String? _error;

  List<Map<String, dynamic>> _venues = [];
  List<Map<String, dynamic>> _bookings = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadOwnerData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadOwnerData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final client = ref.read(authApiClientProvider);
      final venues = await client.getOwnerVenues();
      final bookings = await client.getOwnerBookings();
      if (mounted) {
        setState(() {
          _venues = venues;
          _bookings = bookings;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Gagal memuat data pemilik lapangan: $e';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Pemilik Lapangan'),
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
            tooltip: 'Segarkan',
            onPressed: _loadOwnerData,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar Akun Pemilik',
            onPressed: () async {
              final ok = await confirmAction(
                context,
                'Keluar Akun?',
                'Apakah kamu ingin keluar dari akun Pemilik Lapangan?',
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
          indicatorColor: accent,
          labelColor: accent,
          tabs: const [
            Tab(text: 'Booking Masuk', icon: Icon(Icons.inbox_outlined)),
            Tab(text: 'Lapangan Saya', icon: Icon(Icons.stadium_outlined)),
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
                        KButton('Coba Lagi', onPressed: _loadOwnerData),
                      ],
                    ),
                  ),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildBookingsTab(),
                    _buildVenuesTab(),
                  ],
                ),
    );
  }

  Widget _buildBookingsTab() {
    if (_bookings.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.inbox, size: 64, color: secondary(context)),
              const SizedBox(height: 16),
              Text(
                'Belum Ada Booking Masuk',
                style: textStyle(18, weight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                'Permintaan booking lapangan oleh pemain akan muncul di sini untuk dikonfirmasi.',
                textAlign: TextAlign.center,
                style: textStyle(13, color: secondary(context)),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _bookings.length,
      itemBuilder: (context, index) {
        final b = _bookings[index];
        final bookingId = b['id'] as int;
        final venueName = b['venueName'] as String? ?? 'Lapangan';
        final customerName = b['customerName'] as String? ?? 'Pelanggan';
        final sport = b['sport'] as String? ?? 'Olahraga';
        final status = b['status'] as String? ?? 'pending';
        final startsAt = DateTime.tryParse(b['startsAt'] as String? ?? '')?.toLocal();

        Color statusBg;
        Color statusFg;
        String statusLabel;
        switch (status) {
          case 'confirmed':
            statusBg = Colors.green.shade100;
            statusFg = Colors.green.shade800;
            statusLabel = 'Dikonfirmasi';
            break;
          case 'rejected':
            statusBg = Colors.red.shade100;
            statusFg = Colors.red.shade800;
            statusLabel = 'Ditolak';
            break;
          default:
            statusBg = Colors.amber.shade100;
            statusFg = Colors.orange.shade800;
            statusLabel = 'Menunggu';
            break;
        }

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
                        color: statusBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        statusLabel,
                        style: textStyle(11, weight: FontWeight.w700, color: statusFg),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(sport, style: textStyle(12, color: secondary(context))),
                    const Spacer(),
                    if (startsAt != null)
                      Text(
                        '${startsAt.day}/${startsAt.month} ${startsAt.hour.toString().padLeft(2, '0')}:${startsAt.minute.toString().padLeft(2, '0')}',
                        style: textStyle(12, color: secondary(context)),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(venueName, style: textStyle(16, weight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('Pemesan: $customerName', style: textStyle(13)),
                if (b['notes'] != null && (b['notes'] as String).isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text('Catatan: ${b['notes']}', style: textStyle(12, color: secondary(context))),
                ],
                if (status == 'pending') ...[
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                        ),
                        onPressed: () async {
                          try {
                            await ref.read(authApiClientProvider).updateOwnerBookingStatus(bookingId, 'rejected');
                            _loadOwnerData();
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Gagal: $e')),
                              );
                            }
                          }
                        },
                        child: const Text('Tolak'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () async {
                          try {
                            await ref.read(authApiClientProvider).updateOwnerBookingStatus(bookingId, 'confirmed');
                            _loadOwnerData();
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Gagal: $e')),
                              );
                            }
                          }
                        },
                        child: const Text('Konfirmasi'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildVenuesTab() {
    final allVenues = ref.watch(localStateProvider).asData?.value['venues'] as List? ?? [];
    final displayVenues = _venues.isNotEmpty ? _venues : allVenues.cast<Map<String, dynamic>>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Text(
              'Kelola Lapangan / Venue',
              style: textStyle(16, weight: FontWeight.w700),
            ),
            const Spacer(),
            Text(
              '${displayVenues.length} Lapangan',
              style: textStyle(12, color: secondary(context)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final v in displayVenues) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: KCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.stadium, color: accent, size: 24),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              v['name'] as String? ?? 'Lapangan',
                              style: textStyle(15, weight: FontWeight.w700),
                            ),
                            Text(
                              '${v['sport'] ?? 'Olahraga'} • ${v['address'] ?? '-'}',
                              style: textStyle(12, color: secondary(context)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (v['description'] != null && (v['description'] as String).isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      v['description'] as String,
                      style: textStyle(12, color: secondary(context)),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton.icon(
                        icon: const Icon(Icons.calendar_month, size: 16),
                        label: const Text('Jadwal & Ketersediaan'),
                        onPressed: () => context.push('/venue/${Uri.encodeComponent(v['name'] as String? ?? '')}'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
