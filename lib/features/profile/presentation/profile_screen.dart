import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../data/providers/local_state.dart';
import '../../../shared/widgets/klik_ui.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(localStateProvider).requireValue;
    final results = data['results'] as Map;
    final count = (data['joined'] as List).length;
    final role = (data['role'] as String? ?? 'pemain').toLowerCase();
    final isAdmin = role == 'admin';
    final isOwner = role == 'pemilik';

    return KPage(
      title: 'Profil',
      actions: [
        IconButton(
          tooltip: 'Pengaturan',
          onPressed: () => context.push('/settings'),
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
      children: [
        KCard(
          child: Column(
            children: [
              UserAvatar(
                name: data['name'] as String? ?? 'Pemain',
                avatarUrl: data['avatarUrl'] as String?,
                size: 80,
              ),
              const SizedBox(height: 14),
              Text(
                data['name'] as String,
                style: textStyle(24, weight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isAdmin
                      ? Colors.red.shade100
                      : isOwner
                          ? Colors.purple.shade100
                          : Colors.teal.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isAdmin
                          ? Icons.admin_panel_settings
                          : isOwner
                              ? Icons.stadium
                              : Icons.sports_soccer,
                      size: 14,
                      color: isAdmin
                          ? Colors.red.shade800
                          : isOwner
                              ? Colors.purple.shade800
                              : Colors.teal.shade800,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isAdmin
                          ? 'Pengelola / Admin'
                          : isOwner
                              ? 'Pemilik Lapangan'
                              : 'Pemain',
                      style: textStyle(
                        12,
                        weight: FontWeight.w700,
                        color: isAdmin
                            ? Colors.red.shade800
                            : isOwner
                                ? Colors.purple.shade800
                                : Colors.teal.shade800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${data['city']}\n${data['sport']} • ${data['level']}',
                textAlign: TextAlign.center,
                style: textStyle(13, color: secondary(context)),
              ),
              const SizedBox(height: 16),
              KButton(
                'Edit profil',
                secondary: true,
                onPressed: () => context.push('/edit-profile'),
              ),
            ],
          ),
        ),
        if (isAdmin)
          KCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.admin_panel_settings, color: Colors.redAccent),
                    const SizedBox(width: 8),
                    Text(
                      'Hak Akses: Pengelola / Admin',
                      style: textStyle(15, weight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Kelola data pengguna, agenda, squad & blok komunitas, serta pantau laporan statistik.',
                  style: textStyle(12, color: secondary(context)),
                ),
                const SizedBox(height: 12),
                KButton(
                  'Buka Panel Pengelola / Admin',
                  onPressed: () => context.push('/admin'),
                ),
              ],
            ),
          ),
        if (isOwner)
          KCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.stadium, color: Colors.deepPurple),
                    const SizedBox(width: 8),
                    Text(
                      'Hak Akses: Pemilik Lapangan',
                      style: textStyle(15, weight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Kelola ketersediaan lapangan, slot jadwal, dan konfirmasi booking yang masuk dari pemain.',
                  style: textStyle(12, color: secondary(context)),
                ),
                const SizedBox(height: 12),
                KButton(
                  'Buka Dashboard Pemilik',
                  onPressed: () => context.push('/owner-dashboard'),
                ),
              ],
            ),
          ),
        KCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Skor kepercayaan',
                style: textStyle(16, weight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                'Belum tersedia',
                style: textStyle(24, weight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'Dihitung dari kehadiran dan hasil terverifikasi. Tidak ada skor buatan pada mode uji coba.',
                style: textStyle(12, color: secondary(context)),
              ),
            ],
          ),
        ),
        Row(
          children: [
            Expanded(child: _Stat('Kegiatan', '$count', 'Tergabung lokal')),
            const SizedBox(width: 12),
            Expanded(
              child: _Stat('Hasil', '${results.length}', 'Menunggu lawan'),
            ),
          ],
        ),
        KButton(
          'Lihat Papan Peringkat',
          secondary: true,
          onPressed: () => context.push('/leaderboard'),
        ),
        KButton(
          'Riwayat pertandingan',
          secondary: true,
          onPressed: () => context.go('/matches'),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.title, this.value, this.detail);
  final String title, value, detail;
  @override
  Widget build(BuildContext context) => KCard(
    padding: 12,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: textStyle(12, color: secondary(context))),
        const SizedBox(height: 8),
        Text(value, style: textStyle(26, weight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(detail, style: textStyle(10, color: secondary(context))),
      ],
    ),
  );
}
