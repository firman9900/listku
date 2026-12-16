import 'package:flutter/material.dart';
import 'package:listku/models/shopping_list.dart';
import 'package:listku/providers/shopping_provider.dart';
import 'package:listku/services/currency_formatter.dart';
import 'package:listku/utils/app_colors.dart';
import 'package:listku/widgets/empty_state.dart';
import 'package:listku/widgets/error_state.dart';
import 'package:listku/widgets/spending_chart_card.dart';
import 'package:provider/provider.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  String _scope = 'Semua'; // Semua | Aktif | Selesai

  List<ShoppingList> _listsForScope(ShoppingProvider provider) {
    if (_scope == 'Aktif') return provider.activeLists;
    if (_scope == 'Selesai') return provider.completedLists;
    return provider.allLists;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShoppingProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistik Belanja'),
      ),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(ShoppingProvider provider) {
    if (provider.isLoading && provider.allLists.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && provider.allLists.isEmpty) {
      return ErrorState(
        message: provider.errorMessage!,
        onRetry: provider.loadData,
      );
    }

    if (provider.allLists.isEmpty) {
      return RefreshIndicator(
        onRefresh: provider.loadData,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: const EmptyState(
                icon: Icons.pie_chart_outline_rounded,
                title: 'Belum Ada Data Statistik',
                subtitle:
                    'Buat daftar belanja dan tandai barang yang sudah dibeli untuk melihat grafik pengeluaran di sini.',
              ),
            ),
          ),
        ),
      );
    }

    final scopedLists = _listsForScope(provider);
    final categoryTotals = provider.categorySpendingForLists(scopedLists);
    final totalActual = provider.actualTotalForLists(scopedLists);
    final totalEstimatedBought =
        provider.estimatedTotalForBoughtItems(scopedLists);
    final difference = totalEstimatedBought - totalActual;

    final sortedCategories = categoryTotals.entries
        .where((e) => e.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      children: [
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildScopeChip('Semua', 'Semua Daftar'),
                const SizedBox(width: 8),
                _buildScopeChip('Aktif', 'Sedang Berjalan'),
                const SizedBox(width: 8),
                _buildScopeChip('Selesai', 'Riwayat Selesai'),
              ],
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: provider.loadData,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _MetricTile(
                        label: 'Estimasi (Dibeli)',
                        value: CurrencyFormatter.formatRupiah(
                          totalEstimatedBought,
                        ),
                        icon: Icons.calculate_outlined,
                        color: const Color(0xFF0284C7),
                        bgColor: const Color(0xFFE0F2FE),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MetricTile(
                        label: difference >= 0 ? 'Lebih Hemat' : 'Lebih Boros',
                        value: CurrencyFormatter.formatRupiah(difference.abs()),
                        icon: difference >= 0
                            ? Icons.savings_outlined
                            : Icons.trending_up_rounded,
                        color: difference >= 0
                            ? AppColors.success
                            : AppColors.danger,
                        bgColor: difference >= 0
                            ? AppColors.primaryLight
                            : AppColors.dangerLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SpendingChartCard(
                  categoryTotals: categoryTotals,
                  totalSpent: totalActual,
                  listCount: scopedLists.length,
                ),
                if (sortedCategories.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                      boxShadow: AppColors.softShadow,
                    ),
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Kategori Pengeluaran Terbesar',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...sortedCategories.take(3).map((entry) {
                          final double share =
                              totalActual == 0 ? 0 : entry.value / totalActual;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      entry.key,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      CurrencyFormatter.formatRupiah(
                                        entry.value,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryDark,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: share,
                                    minHeight: 7,
                                    backgroundColor: AppColors.primaryLight,
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                      AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScopeChip(String value, String label) {
    final selected = _scope == value;
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: selected,
      selectedColor: AppColors.primaryLight,
      onSelected: (_) {
        setState(() {
          _scope = value;
        });
      },
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color bgColor;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.softShadow,
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
