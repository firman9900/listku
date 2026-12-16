import 'package:flutter/material.dart';
import 'package:listku/models/shopping_item.dart';
import 'package:listku/models/shopping_list.dart';
import 'package:listku/providers/shopping_provider.dart';
import 'package:listku/screens/add_item_screen.dart';
import 'package:listku/services/currency_formatter.dart';
import 'package:listku/utils/app_colors.dart';
import 'package:listku/utils/app_constants.dart';
import 'package:listku/widgets/empty_state.dart';
import 'package:listku/widgets/error_state.dart';
import 'package:listku/widgets/shopping_item_card.dart';
import 'package:provider/provider.dart';

class ShoppingDetailScreen extends StatefulWidget {
  final ShoppingList shoppingList;

  const ShoppingDetailScreen({
    super.key,
    required this.shoppingList,
  });

  @override
  State<ShoppingDetailScreen> createState() => _ShoppingDetailScreenState();
}

class _ShoppingDetailScreenState extends State<ShoppingDetailScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'Semua';
  String _statusFilter = 'Semua'; // Semua | Belum | Sudah

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ShoppingItem> _filterItems(List<ShoppingItem> items) {
    return items.where((item) {
      final matchesSearch = _searchQuery.isEmpty ||
          item.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory =
          _selectedCategory == 'Semua' || item.category == _selectedCategory;
      final matchesStatus = _statusFilter == 'Semua' ||
          (_statusFilter == 'Sudah' && item.isBought) ||
          (_statusFilter == 'Belum' && !item.isBought);
      return matchesSearch && matchesCategory && matchesStatus;
    }).toList();
  }

  Future<void> _openAddOrEditItem({
    required int listId,
    ShoppingItem? existing,
  }) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddItemScreen(
          listId: listId,
          initialItem: existing,
        ),
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing != null
                ? 'Barang berhasil diperbarui.'
                : 'Barang berhasil ditambahkan.',
          ),
        ),
      );
    }
  }

  Future<void> _toggleBought(ShoppingItem item) async {
    final provider = context.read<ShoppingProvider>();

    if (item.isBought) {
      final ok = await provider.toggleItemBought(item, isBought: false);
      if (!mounted) return;
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              provider.errorMessage ?? 'Gagal mengubah status barang.',
            ),
          ),
        );
      }
      return;
    }

    final actualPrice = await showDialog<int>(
      context: context,
      builder: (_) => _ActualPriceDialog(
        itemName: item.name,
        initialPrice:
            item.actualPrice > 0 ? item.actualPrice : item.estimatedPrice,
      ),
    );

    if (actualPrice == null || !mounted) return;
    final ok = await provider.toggleItemBought(
      item,
      isBought: true,
      actualPrice: actualPrice,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? '"${item.name}" ditandai sudah dibeli.'
              : (provider.errorMessage ?? 'Gagal menyimpan harga aktual.'),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(ShoppingItem item) async {
    if (item.id == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Barang?'),
        content: Text('Barang "${item.name}" akan dihapus dari daftar ini.'),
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
    final ok = await provider.deleteShoppingItem(item.id!);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Barang "${item.name}" dihapus.'
              : (provider.errorMessage ?? 'Gagal menghapus barang.'),
        ),
      ),
    );
  }

  Future<void> _confirmCompleteList(ShoppingList list) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Selesaikan Daftar Belanja?'),
        content: Text(
          'Daftar "${list.name}" akan ditandai selesai dan dipindahkan ke Riwayat.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Tandai Selesai'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;
    final provider = context.read<ShoppingProvider>();
    final ok = await provider.markListAsCompleted(list);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Daftar "${list.name}" selesai & dipindahkan ke Riwayat.'
              : (provider.errorMessage ?? 'Gagal menyelesaikan daftar.'),
        ),
      ),
    );
    if (ok) {
      Navigator.pop(context);
    }
  }

  void _showItemDetailSheet(ShoppingItem item) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              item.name,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 14),
            _DetailRow('Kategori', item.category),
            _DetailRow('Jumlah', '${item.formattedQuantity} ${item.unit}'),
            _DetailRow(
              'Estimasi Satuan',
              CurrencyFormatter.formatRupiah(item.estimatedPrice),
            ),
            _DetailRow(
              'Subtotal Estimasi',
              CurrencyFormatter.formatRupiah(item.estimatedSubtotal),
            ),
            _DetailRow(
              'Status',
              item.isBought ? 'Sudah Dibeli' : 'Belum Dibeli',
            ),
            if (item.isBought) ...[
              _DetailRow(
                'Harga Aktual Satuan',
                CurrencyFormatter.formatRupiah(item.actualPrice),
              ),
              _DetailRow(
                'Subtotal Aktual',
                CurrencyFormatter.formatRupiah(item.actualSubtotal),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShoppingProvider>();
    final listId = widget.shoppingList.id ?? 0;
    final currentList = provider.getListById(listId) ?? widget.shoppingList;
    final isReadOnly = currentList.isCompleted;

    final items = provider.itemsForList(listId);
    final filtered = _filterItems(items);
    final totalEstimated = provider.estimatedTotalForList(listId);
    final totalActual = provider.actualTotalForList(listId);
    final boughtCount = provider.boughtCountForList(listId);
    final unboughtCount = items.length - boughtCount;
    final remaining = totalEstimated - totalActual;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(currentList.name, style: const TextStyle(fontSize: 18)),
            Text(
              CurrencyFormatter.formatDate(currentList.createdAt),
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        actions: [
          if (!isReadOnly)
            IconButton(
              tooltip: 'Tandai Daftar Selesai',
              onPressed: () => _confirmCompleteList(currentList),
              icon: const Icon(Icons.task_alt_rounded, color: AppColors.primary),
            ),
        ],
      ),
      body: _buildBody(
        provider: provider,
        listId: listId,
        isReadOnly: isReadOnly,
        items: items,
        filtered: filtered,
        totalEstimated: totalEstimated,
        totalActual: totalActual,
        boughtCount: boughtCount,
        unboughtCount: unboughtCount,
        remaining: remaining,
      ),
      floatingActionButton: isReadOnly
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openAddOrEditItem(listId: listId),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah Barang'),
            ),
    );
  }

  Widget _buildBody({
    required ShoppingProvider provider,
    required int listId,
    required bool isReadOnly,
    required List<ShoppingItem> items,
    required List<ShoppingItem> filtered,
    required int totalEstimated,
    required int totalActual,
    required int boughtCount,
    required int unboughtCount,
    required int remaining,
  }) {
    if (provider.isLoading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && items.isEmpty) {
      return ErrorState(
        message: provider.errorMessage!,
        onRetry: provider.loadData,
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
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: AppColors.softShadow,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _CostMetric(
                          label: 'Total Estimasi',
                          value: CurrencyFormatter.formatRupiah(
                            totalEstimated,
                          ),
                        ),
                        _CostMetric(
                          label: 'Pengeluaran Aktual',
                          value: CurrencyFormatter.formatRupiah(totalActual),
                          alignEnd: true,
                        ),
                      ],
                    ),
                    Divider(
                      height: 20,
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: remaining < 0
                                ? AppColors.danger
                                : Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Sisa Anggaran: ${CurrencyFormatter.formatRupiah(remaining)}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Text(
                          '$boughtCount dibeli • $unboughtCount belum',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFFD5EEDB),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Cari nama barang...',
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
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildStatusChip('Semua', 'Semua'),
                    const SizedBox(width: 6),
                    _buildStatusChip('Belum', 'Belum Dibeli'),
                    const SizedBox(width: 6),
                    _buildStatusChip('Sudah', 'Sudah Dibeli'),
                    const SizedBox(width: 10),
                    DropdownButton<String>(
                      value: _selectedCategory,
                      underline: const SizedBox.shrink(),
                      items: ['Semua', ...AppConstants.categories]
                          .map(
                            (cat) => DropdownMenuItem(
                              value: cat,
                              child: Text(
                                cat == 'Semua' ? 'Semua Kategori' : cat,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedCategory = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: provider.loadData,
            child: filtered.isEmpty
                ? LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: EmptyState(
                          icon: Icons.shopping_cart_outlined,
                          title: items.isEmpty
                              ? 'Belum Ada Barang'
                              : 'Barang Tidak Ditemukan',
                          subtitle: items.isEmpty
                              ? 'Tambahkan barang kebutuhan belanjamu ke dalam daftar ini.'
                              : 'Coba ubah kata kunci pencarian atau filter.',
                          actionLabel: items.isEmpty && !isReadOnly
                              ? 'Tambah Barang'
                              : (items.isNotEmpty ? 'Reset Filter' : null),
                          actionIcon: items.isEmpty
                              ? Icons.add_rounded
                              : Icons.refresh_rounded,
                          onAction: items.isEmpty && !isReadOnly
                              ? () => _openAddOrEditItem(listId: listId)
                              : (items.isNotEmpty
                                  ? () {
                                      _searchController.clear();
                                      setState(() {
                                        _searchQuery = '';
                                        _selectedCategory = 'Semua';
                                        _statusFilter = 'Semua';
                                      });
                                    }
                                  : null),
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return ShoppingItemCard(
                        item: item,
                        isReadOnly: isReadOnly,
                        onTap: () => _showItemDetailSheet(item),
                        onToggleBought: () => _toggleBought(item),
                        onEdit: () => _openAddOrEditItem(
                          listId: listId,
                          existing: item,
                        ),
                        onDelete: () => _confirmDelete(item),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(String value, String label) {
    final selected = _statusFilter == value;
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: selected,
      selectedColor: AppColors.primaryLight,
      onSelected: (_) {
        setState(() {
          _statusFilter = value;
        });
      },
    );
  }
}

class _CostMetric extends StatelessWidget {
  final String label;
  final String value;
  final bool alignEnd;

  const _CostMetric({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFFD5EEDB)),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActualPriceDialog extends StatefulWidget {
  final String itemName;
  final int initialPrice;

  const _ActualPriceDialog({
    required this.itemName,
    required this.initialPrice,
  });

  @override
  State<_ActualPriceDialog> createState() => _ActualPriceDialogState();
}

class _ActualPriceDialogState extends State<_ActualPriceDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialPrice > 0 ? '${widget.initialPrice}' : '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context, int.parse(_controller.text.trim()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Harga Aktual Satuan'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Masukkan harga aktual per satuan untuk "${widget.itemName}":',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Harga Aktual (Rp)',
                hintText: 'Contoh: 15000',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Harga aktual wajib diisi';
                }
                final parsed = int.tryParse(value.trim());
                if (parsed == null || parsed < 0) {
                  return 'Harga tidak boleh negatif';
                }
                return null;
              },
              onFieldSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Tandai Dibeli'),
        ),
      ],
    );
  }
}
