import 'package:flutter/material.dart';
import 'package:listku/models/shopping_list.dart';
import 'package:listku/providers/shopping_provider.dart';
import 'package:listku/screens/shopping_detail_screen.dart';
import 'package:listku/services/currency_formatter.dart';
import 'package:listku/utils/app_colors.dart';
import 'package:listku/widgets/empty_state.dart';
import 'package:listku/widgets/error_state.dart';
import 'package:provider/provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _sortNewestFirst = true;

  Future<void> _confirmDeleteHistory(ShoppingList list) async {
    if (list.id == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Riwayat Belanja?'),
        content: Text(
          'Riwayat "${list.name}" beserta seluruh barang di dalamnya akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;
    final provider = context.read<ShoppingProvider>();
    final ok = await provider.deleteShoppingList(list.id!);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Riwayat "${list.name}" dihapus.'
              : (provider.errorMessage ?? 'Gagal menghapus riwayat.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShoppingProvider>();
    final sorted = List<ShoppingList>.from(provider.completedLists)
      ..sort((a, b) => _sortNewestFirst
          ? b.createdAt.compareTo(a.createdAt)
          : a.createdAt.compareTo(b.createdAt));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Belanja'),
        actions: [
          IconButton(
            tooltip: _sortNewestFirst ? 'Urutkan: Terlama' : 'Urutkan: Terbaru',
            onPressed: () {
              setState(() {
                _sortNewestFirst = !_sortNewestFirst;
              });
            },
            icon: const Icon(Icons.sort_rounded),
          ),
        ],
      ),
      body: _buildBody(provider, sorted),
    );
  }

  Widget _buildBody(ShoppingProvider provider, List<ShoppingList> sorted) {
    if (provider.isLoading && sorted.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && sorted.isEmpty) {
      return ErrorState(
        message: provider.errorMessage!,
        onRetry: provider.loadData,
      );
    }

    if (sorted.isEmpty) {
      return const EmptyState(
        icon: Icons.history_rounded,
        title: 'Belum Ada Riwayat Belanja',
        subtitle:
            'Daftar belanja yang kamu tandai selesai akan tersimpan di sini.',
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadData,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: sorted.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final history = sorted[index];
          final listId = history.id ?? 0;
          final itemCount = provider.itemCountForList(listId);
          final actualTotal = provider.actualTotalForList(listId);

          return Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ShoppingDetailScreen(shoppingList: history),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.task_alt_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            history.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${CurrencyFormatter.formatDate(history.createdAt)} • $itemCount barang',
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
                          CurrencyFormatter.formatRupiah(actualTotal),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Selesai',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'delete') {
                          _confirmDeleteHistory(history);
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(
                            'Hapus Riwayat',
                            style: TextStyle(color: AppColors.danger),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
