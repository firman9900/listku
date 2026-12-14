import 'package:flutter/material.dart';
import 'package:listku/screens/add_item_screen.dart';
import 'package:listku/services/currency_formatter.dart';
import 'package:listku/utils/app_colors.dart';
import 'package:listku/utils/app_constants.dart';
import 'package:listku/widgets/empty_state.dart';
import 'package:listku/widgets/shopping_item_card.dart';

class ShoppingDetailScreen extends StatefulWidget {
  final String listName;
  final DateTime createdAt;
  final bool isReadOnly;
  final List<Map<String, dynamic>>? initialItems;

  const ShoppingDetailScreen({
    super.key,
    required this.listName,
    required this.createdAt,
    this.isReadOnly = false,
    this.initialItems,
  });

  @override
  State<ShoppingDetailScreen> createState() => _ShoppingDetailScreenState();
}

class _ShoppingDetailScreenState extends State<ShoppingDetailScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'Semua';
  String _statusFilter = 'Semua'; // Semua | Belum | Sudah

  late final List<Map<String, dynamic>> _items;

  @override
  void initState() {
    super.initState();
    _items = widget.initialItems != null
        ? widget.initialItems!
            .map((e) => Map<String, dynamic>.from(e))
            .toList()
        : [
            {
              'id': 1,
              'name': 'Beras Premium 5 Kg',
              'category': 'Makanan dan Minuman',
              'quantity': 1.0,
              'unit': 'Pack',
              'estimatedPrice': 75000,
              'actualPrice': 73000,
              'isBought': true,
            },
            {
              'id': 2,
              'name': 'Minyak Goreng',
              'category': 'Kebutuhan Dapur',
              'quantity': 2.0,
              'unit': 'Liter',
              'estimatedPrice': 18000,
              'actualPrice': 0,
              'isBought': false,
            },
            {
              'id': 3,
              'name': 'Sabun Mandi Cair',
              'category': 'Perlengkapan Mandi',
              'quantity': 1.0,
              'unit': 'Botol',
              'estimatedPrice': 28000,
              'actualPrice': 28000,
              'isBought': true,
            },
          ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _totalEstimated {
    return _items.fold(0, (sum, item) {
      final qty = (item['quantity'] as num).toDouble();
      final price = item['estimatedPrice'] as int;
      return sum + (qty * price).round();
    });
  }

  int get _totalActual {
    return _items.fold(0, (sum, item) {
      if (item['isBought'] != true) return sum;
      final qty = (item['quantity'] as num).toDouble();
      final price = item['actualPrice'] as int;
      return sum + (qty * price).round();
    });
  }

  int get _boughtCount =>
      _items.where((item) => item['isBought'] == true).length;

  int get _unboughtCount => _items.length - _boughtCount;

  List<Map<String, dynamic>> get _filteredItems {
    return _items.where((item) {
      final name = (item['name'] as String).toLowerCase();
      final matchesSearch =
          _searchQuery.isEmpty || name.contains(_searchQuery.toLowerCase());
      final matchesCategory =
          _selectedCategory == 'Semua' || item['category'] == _selectedCategory;
      final isBought = item['isBought'] as bool;
      final matchesStatus = _statusFilter == 'Semua' ||
          (_statusFilter == 'Sudah' && isBought) ||
          (_statusFilter == 'Belum' && !isBought);
      return matchesSearch && matchesCategory && matchesStatus;
    }).toList();
  }

  Future<void> _openAddOrEditItem({Map<String, dynamic>? existing}) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => AddItemScreen(initialItem: existing),
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      if (existing != null) {
        final idx = _items.indexWhere((e) => e['id'] == existing['id']);
        if (idx != -1) _items[idx] = result;
      } else {
        _items.add(result);
      }
    });
  }

  Future<void> _toggleBought(Map<String, dynamic> item) async {
    final currentlyBought = item['isBought'] as bool;
    if (currentlyBought) {
      setState(() {
        item['isBought'] = false;
      });
      return;
    }

    final actualPrice = await showDialog<int>(
      context: context,
      builder: (_) => _ActualPriceDialog(
        itemName: item['name'] as String,
        initialPrice: (item['actualPrice'] as int) > 0
            ? item['actualPrice'] as int
            : item['estimatedPrice'] as int,
      ),
    );

    if (actualPrice == null || !mounted) return;
    setState(() {
      item['actualPrice'] = actualPrice;
      item['isBought'] = true;
    });
  }

  Future<void> _confirmDelete(Map<String, dynamic> item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Barang?'),
        content: Text('Barang "${item['name']}" akan dihapus dari daftar ini.'),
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

    if (confirm == true && mounted) {
      setState(() {
        _items.removeWhere((e) => e['id'] == item['id']);
      });
    }
  }

  void _showItemDetailSheet(Map<String, dynamic> item) {
    final qty = (item['quantity'] as num).toDouble();
    final estPrice = item['estimatedPrice'] as int;
    final actPrice = item['actualPrice'] as int;
    final isBought = item['isBought'] as bool;

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item['name'] as String,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            _DetailRow('Kategori', item['category'] as String),
            _DetailRow(
              'Jumlah',
              '${AppConstants.formatQuantity(qty)} ${item['unit']}',
            ),
            _DetailRow(
              'Estimasi Satuan',
              CurrencyFormatter.formatRupiah(estPrice),
            ),
            _DetailRow(
              'Subtotal Estimasi',
              CurrencyFormatter.formatRupiah((qty * estPrice).round()),
            ),
            _DetailRow(
              'Status',
              isBought ? 'Sudah Dibeli' : 'Belum Dibeli',
            ),
            if (isBought) ...[
              _DetailRow(
                'Harga Aktual Satuan',
                CurrencyFormatter.formatRupiah(actPrice),
              ),
              _DetailRow(
                'Subtotal Aktual',
                CurrencyFormatter.formatRupiah((qty * actPrice).round()),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;
    final remaining = _totalEstimated - _totalActual;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.listName, style: const TextStyle(fontSize: 18)),
            Text(
              CurrencyFormatter.formatDate(widget.createdAt),
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
            child: Column(
              children: [
                Card(
                  color: AppColors.primaryLight,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _CostMetric(
                              label: 'Total Estimasi',
                              value: CurrencyFormatter.formatRupiah(
                                _totalEstimated,
                              ),
                            ),
                            _CostMetric(
                              label: 'Pengeluaran Aktual',
                              value: CurrencyFormatter.formatRupiah(
                                _totalActual,
                              ),
                              alignEnd: true,
                            ),
                          ],
                        ),
                        const Divider(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Sisa Anggaran: ${CurrencyFormatter.formatRupiah(remaining)}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: remaining < 0
                                    ? AppColors.danger
                                    : AppColors.primaryDark,
                              ),
                            ),
                            Text(
                              '$_boughtCount dibeli • $_unboughtCount belum',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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
            child: filtered.isEmpty
                ? EmptyState(
                    icon: Icons.shopping_cart_outlined,
                    title: _items.isEmpty
                        ? 'Belum Ada Barang'
                        : 'Barang Tidak Ditemukan',
                    subtitle: _items.isEmpty
                        ? 'Tambahkan barang kebutuhan belanjamu ke dalam daftar ini.'
                        : 'Coba ubah kata kunci pencarian atau filter.',
                    actionLabel:
                        _items.isEmpty && !widget.isReadOnly ? 'Tambah Barang' : null,
                    onAction: _items.isEmpty && !widget.isReadOnly
                        ? () => _openAddOrEditItem()
                        : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return ShoppingItemCard(
                        item: item,
                        isReadOnly: widget.isReadOnly,
                        onTap: () => _showItemDetailSheet(item),
                        onToggleBought: () => _toggleBought(item),
                        onEdit: () => _openAddOrEditItem(existing: item),
                        onDelete: () => _confirmDelete(item),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: widget.isReadOnly
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openAddOrEditItem(),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah Barang'),
            ),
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
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryDark,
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
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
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
    _controller = TextEditingController(text: '${widget.initialPrice}');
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