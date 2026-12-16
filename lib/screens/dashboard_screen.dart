import 'package:flutter/material.dart';
import 'package:listku/providers/shopping_provider.dart';
import 'package:listku/screens/shopping_detail_screen.dart';
import 'package:listku/services/currency_formatter.dart';
import 'package:listku/utils/app_colors.dart';
import 'package:listku/widgets/dashboard_sky_background.dart';
import 'package:listku/widgets/error_state.dart';
import 'package:listku/widgets/list_form_dialog.dart';
import 'package:listku/widgets/summary_card.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback onOpenListsTab;
  final DateTime? currentTime;

  const DashboardScreen({
    super.key,
    required this.onOpenListsTab,
    this.currentTime,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  TimeAtmosphere? _previewOverride;

  TimeAtmosphere get _currentAtmosphere {
    if (_previewOverride != null) return _previewOverride!;
    final now = widget.currentTime ?? DateTime.now();
    return TimeAtmosphere.fromHour(now.hour);
  }

  void _cycleAtmospherePreview() {
    setState(() {
      if (_previewOverride == null) {
        _previewOverride = _currentAtmosphere == TimeAtmosphere.night
            ? TimeAtmosphere.day
            : TimeAtmosphere.night;
      } else if (_previewOverride == TimeAtmosphere.day) {
        _previewOverride = TimeAtmosphere.evening;
      } else if (_previewOverride == TimeAtmosphere.evening) {
        _previewOverride = TimeAtmosphere.night;
      } else {
        _previewOverride = null;
      }
    });
  }

  Future<void> _createNewList(BuildContext context) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const ListFormDialog(),
    );
    if (name == null || !context.mounted) return;

    final provider = context.read<ShoppingProvider>();
    final success = await provider.addShoppingList(name);
    if (!context.mounted) return;

    if (success && provider.activeLists.isNotEmpty) {
      final createdList = provider.activeLists.first;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Daftar "$name" dibuat. Silakan tambah barang.')),
      );
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ShoppingDetailScreen(shoppingList: createdList),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.errorMessage ?? 'Gagal membuat daftar belanja.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShoppingProvider>();
    final atmosphere = _currentAtmosphere;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.shopping_bag_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            const Text('ListKu'),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.offline_bolt_rounded,
                    size: 14,
                    color: AppColors.primaryDark,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    CurrencyFormatter.formatDate(
                      widget.currentTime ?? DateTime.now(),
                    ),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: _buildBody(context, provider, atmosphere),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ShoppingProvider provider,
    TimeAtmosphere atmosphere,
  ) {
    if (provider.isLoading && provider.activeLists.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && provider.activeLists.isEmpty) {
      return ErrorState(
        message: provider.errorMessage!,
        onRetry: provider.loadData,
      );
    }

    final totalLists = provider.totalActiveListsCount;
    final totalItems = provider.totalActiveItemsCount;
    final boughtItems = provider.boughtActiveItemsCount;
    final unboughtItems = provider.unboughtActiveItemsCount;
    final totalEstimated = provider.totalActiveEstimatedCost;
    final double progress = totalItems == 0 ? 0 : boughtItems / totalItems;
    final int progressPercent = (progress * 100).round();
    final recentLists = provider.activeLists.take(3).toList();

    return RefreshIndicator(
      onRefresh: provider.loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    atmosphere.greeting,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
                Tooltip(
                  message: 'Ketuk untuk pratinjau suasana siang/malam',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: _cycleAtmospherePreview,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: atmosphere.badgeBackground,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color:
                              atmosphere.badgeForeground.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            atmosphere.icon,
                            size: 15,
                            color: atmosphere.badgeForeground,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            atmosphere.label,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: atmosphere.badgeForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Kelola anggaran & catatan belanja harianmu dengan rapi.',
              style: TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 18),

            AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: atmosphere.cardShadow,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: atmosphere.skyGradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: DashboardSkyBackground(atmosphere: atmosphere),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Estimasi Total Belanja Aktif',
                                  style: TextStyle(
                                    color: Color(0xFFD5EEDB),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '$progressPercent% selesai',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              CurrencyFormatter.formatRupiah(totalEstimated),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.6,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Progres Belanja',
                                  style: TextStyle(
                                    color: Color(0xFFD5EEDB),
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  '$boughtItems dari $totalItems barang dibeli',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 8,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.22),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: () => _createNewList(context),
                                icon: const Icon(
                                  Icons.add_circle_outline_rounded,
                                ),
                                label: const Text('Buat Daftar Belanja Baru'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppColors.primaryDark,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    title: 'Total Daftar',
                    value: '$totalLists',
                    icon: Icons.receipt_long_rounded,
                    iconColor: AppColors.primary,
                    iconBgColor: AppColors.primaryLight,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SummaryCard(
                    title: 'Total Barang',
                    value: '$totalItems',
                    icon: Icons.inventory_2_outlined,
                    iconColor: const Color(0xFF0284C7),
                    iconBgColor: const Color(0xFFE0F2FE),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    title: 'Sudah Dibeli',
                    value: '$boughtItems',
                    icon: Icons.check_circle_outline_rounded,
                    iconColor: AppColors.success,
                    iconBgColor: AppColors.primaryLight,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SummaryCard(
                    title: 'Belum Dibeli',
                    value: '$unboughtItems',
                    icon: Icons.pending_actions_rounded,
                    iconColor: AppColors.warning,
                    iconBgColor: AppColors.warningLight,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daftar Belanja Terbaru',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.2,
                  ),
                ),
                TextButton.icon(
                  onPressed: widget.onOpenListsTab,
                  icon: const Text(
                    'Lihat Semua',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  label: const Icon(Icons.arrow_forward_ios_rounded, size: 13),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (recentLists.isEmpty)
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppColors.softShadow,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(
                          Icons.receipt_long_outlined,
                          size: 32,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Belum ada daftar belanja aktif.',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Tekan tombol "Buat Daftar Belanja Baru" di atas untuk memulai.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Cara Pakai Cepat:',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryDark,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              '1. Buat daftar (Harian / Mingguan / Bulanan)\n'
                              '2. Tambah barang yang mau dibeli\n'
                              '3. Centang barang & isi harga asli saat di toko',
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...recentLists.map((list) {
                final listId = list.id ?? 0;
                final bought = provider.boughtCountForList(listId);
                final total = provider.itemCountForList(listId);
                final estimate = provider.estimatedTotalForList(listId);
                final double listProgress = total == 0 ? 0 : bought / total;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                      boxShadow: AppColors.softShadow,
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ShoppingDetailScreen(shoppingList: list),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(11),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryLight,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: const Icon(
                                      Icons.shopping_cart_outlined,
                                      color: AppColors.primary,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          list.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${CurrencyFormatter.formatDate(list.createdAt)} • $bought/$total barang',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        CurrencyFormatter.formatRupiah(
                                          estimate,
                                        ),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                          color: AppColors.primaryDark,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        size: 18,
                                        color: AppColors.textSecondary,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: listProgress,
                                  minHeight: 5,
                                  backgroundColor: AppColors.primaryLight,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                    AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
