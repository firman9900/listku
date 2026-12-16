import 'package:flutter/material.dart';
import 'package:listku/models/shopping_list.dart';
import 'package:listku/providers/shopping_provider.dart';
import 'package:listku/screens/shopping_detail_screen.dart';
import 'package:listku/services/currency_formatter.dart';
import 'package:listku/utils/app_colors.dart';
import 'package:listku/widgets/empty_state.dart';
import 'package:listku/widgets/error_state.dart';
import 'package:listku/widgets/list_form_dialog.dart';
import 'package:provider/provider.dart';

class ShoppingListsScreen extends StatefulWidget {
  const ShoppingListsScreen({super.key});

  @override
  State<ShoppingListsScreen> createState() => _ShoppingListsScreenState();
}

class _ShoppingListsScreenState extends State<ShoppingListsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _sortNewestFirst = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showListFormDialog({ShoppingList? existing}) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => ListFormDialog(
        initialName: existing?.name ?? '',
        isEdit: existing != null,
      ),
    );

    if (result == null || !mounted) return;
    final provider = context.read<ShoppingProvider>();

    bool success;
    if (existing != null) {
      success = await provider.updateShoppingListName(existing, result);
    } else {
      success = await provider.addShoppingList(result);
    }

    if (!mounted) return;
    if (existing == null && success && provider.activeLists.isNotEmpty) {
      final createdList = provider.activeLists.first;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Daftar "$result" dibuat. Silakan tambah barang.'),
        ),
      );
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ShoppingDetailScreen(shoppingList: createdList),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? (existing != null
                  ? 'Nama daftar berhasil diperbarui.'
                  : 'Daftar "$result" berhasil ditambahkan.')
              : (provider.errorMessage ?? 'Gagal menyimpan daftar.'),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(ShoppingList list) async {
    if (list.id == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Daftar Belanja?'),
        content: Text(
          'Daftar "${list.name}" beserta seluruh barang di dalamnya akan dihapus permanen.',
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
    final success =
        await context.read<ShoppingProvider>().deleteShoppingList(list.id!);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Daftar "${list.name}" dihapus.'
              : 'Gagal menghapus daftar.',
        ),
      ),
    );
  }

  Future<void> _markAsDone(ShoppingList list) async {
    final success =
        await context.read<ShoppingProvider>().markListAsCompleted(list);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Daftar "${list.name}" selesai & dipindahkan ke Riwayat.'
              : 'Gagal menandai daftar selesai.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShoppingProvider>();
    final allActive = provider.activeLists;

    final filteredLists = allActive.where((list) {
      return _searchQuery.isEmpty ||
          list.name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList()
      ..sort((a, b) => _sortNewestFirst
          ? b.createdAt.compareTo(a.createdAt)
          : a.createdAt.compareTo(b.createdAt));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Belanja'),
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
      body: _buildBody(provider, allActive, filteredLists),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showListFormDialog(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Buat Daftar'),
      ),
    );
  }

  Widget _buildBody(
    ShoppingProvider provider,
    List<ShoppingList> allActive,
    List<ShoppingList> lists,
  ) {
    if (provider.isLoading && allActive.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && allActive.isEmpty) {
      return ErrorState(
        message: provider.errorMessage!,
        onRetry: provider.loadData,
      );
    }

    if (allActive.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'Belum Ada Daftar Belanja',
        subtitle:
            'Buat daftar belanja pertamamu agar kebutuhan harian lebih teratur.',
        actionLabel: 'Buat Daftar Belanja',
        onAction: () => _showListFormDialog(),
      );
    }

    return Column(
      children: [
        Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Cari nama daftar belanja...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: provider.loadData,
            child: lists.isEmpty
                ? LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: EmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'Daftar Tidak Ditemukan',
                          subtitle:
                              'Tidak ada daftar belanja aktif dengan nama "$_searchQuery".',
                          actionLabel: 'Reset Pencarian',
                          actionIcon: Icons.refresh_rounded,
                          onAction: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                    itemCount: lists.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final list = lists[index];
                      final listId = list.id ?? 0;
                      final bought = provider.boughtCountForList(listId);
                      final total = provider.itemCountForList(listId);
                      final estimated = provider.estimatedTotalForList(listId);
                      final double progress = total == 0 ? 0 : bought / total;
                      final int percent = (progress * 100).round();

                      return Container(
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryLight,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        child: const Icon(
                                          Icons.shopping_bag_outlined,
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
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              CurrencyFormatter.formatDate(
                                                list.createdAt,
                                              ),
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      PopupMenuButton<String>(
                                        onSelected: (value) {
                                          if (value == 'edit') {
                                            _showListFormDialog(existing: list);
                                          } else if (value == 'done') {
                                            _markAsDone(list);
                                          } else if (value == 'delete') {
                                            _confirmDelete(list);
                                          }
                                        },
                                        itemBuilder: (context) => const [
                                          PopupMenuItem(
                                            value: 'edit',
                                            child: Text('Ubah Nama'),
                                          ),
                                          PopupMenuItem(
                                            value: 'done',
                                            child: Text('Tandai Selesai'),
                                          ),
                                          PopupMenuItem(
                                            value: 'delete',
                                            child: Text(
                                              'Hapus Daftar',
                                              style: TextStyle(
                                                color: AppColors.danger,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          child: LinearProgressIndicator(
                                            value: progress,
                                            minHeight: 7,
                                            backgroundColor:
                                                AppColors.primaryLight,
                                            valueColor:
                                                const AlwaysStoppedAnimation<
                                                    Color>(AppColors.primary),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        '$percent%',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primaryDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '$bought dari $total barang dibeli',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryLight,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          CurrencyFormatter.formatRupiah(
                                            estimated,
                                          ),
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primaryDark,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
