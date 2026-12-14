import 'package:flutter/material.dart';
import 'package:listku/models/shopping_item.dart';
import 'package:listku/providers/shopping_provider.dart';
import 'package:listku/services/currency_formatter.dart';
import 'package:listku/utils/app_colors.dart';
import 'package:listku/utils/app_constants.dart';
import 'package:provider/provider.dart';

class AddItemScreen extends StatefulWidget {
  final int listId;
  final ShoppingItem? initialItem;

  const AddItemScreen({
    super.key,
    required this.listId,
    this.initialItem,
  });

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  late final TextEditingController _priceController;

  String? _selectedCategory;
  String _selectedUnit = AppConstants.units.first;
  bool _isSaving = false;

  bool get _isEdit => widget.initialItem != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.initialItem;
    _nameController = TextEditingController(
      text: existing?.name ?? '',
    );
    _quantityController = TextEditingController(
      text: existing != null ? existing.formattedQuantity : '1',
    );
    _priceController = TextEditingController(
      text: existing != null ? '${existing.estimatedPrice}' : '',
    );
    _selectedCategory = existing?.category;
    _selectedUnit = existing?.unit ?? AppConstants.units.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  int get _estimatedSubtotal {
    final qty =
        double.tryParse(_quantityController.text.replaceAll(',', '.')) ?? 0;
    final price = int.tryParse(_priceController.text.trim()) ?? 0;
    if (qty <= 0 || price < 0) return 0;
    return (qty * price).round();
  }

  Future<void> _saveItem() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    final quantity =
        double.parse(_quantityController.text.trim().replaceAll(',', '.'));
    final estimatedPrice = int.parse(_priceController.text.trim());
    final existing = widget.initialItem;
    final provider = context.read<ShoppingProvider>();

    final bool success;
    if (existing != null) {
      final updated = existing.copyWith(
        name: _nameController.text.trim(),
        category: _selectedCategory!,
        quantity: quantity,
        unit: _selectedUnit,
        estimatedPrice: estimatedPrice,
      );
      success = await provider.updateShoppingItem(updated);
    } else {
      final newItem = ShoppingItem(
        listId: widget.listId,
        name: _nameController.text.trim(),
        category: _selectedCategory!,
        quantity: quantity,
        unit: _selectedUnit,
        estimatedPrice: estimatedPrice,
      );
      success = await provider.addShoppingItem(newItem);
    }

    if (!mounted) return;
    setState(() {
      _isSaving = false;
    });

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Gagal menyimpan barang.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Barang' : 'Tambah Barang'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama Barang *',
                  hintText: 'Contoh: Beras Pandan Wangi',
                  prefixIcon: Icon(Icons.shopping_bag_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama barang tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Kategori Belanja *',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                hint: const Text('Pilih kategori'),
                items: AppConstants.categories
                    .map(
                      (cat) => DropdownMenuItem(
                        value: cat,
                        child: Text(cat),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Kategori wajib dipilih';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _quantityController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Jumlah *',
                        hintText: 'Contoh: 2',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Jumlah wajib diisi';
                        }
                        final parsed = double.tryParse(
                          value.trim().replaceAll(',', '.'),
                        );
                        if (parsed == null || parsed <= 0) {
                          return 'Harus > 0';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedUnit,
                      decoration: const InputDecoration(
                        labelText: 'Satuan *',
                      ),
                      items: AppConstants.units
                          .map(
                            (unit) => DropdownMenuItem(
                              value: unit,
                              child: Text(unit),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedUnit = value;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Estimasi Harga Satuan (Rp) *',
                  hintText: 'Contoh: 15000',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Harga estimasi wajib diisi';
                  }
                  final parsed = int.tryParse(value.trim());
                  if (parsed == null || parsed < 0) {
                    return 'Harga tidak boleh negatif';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              Card(
                color: AppColors.primaryLight,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Subtotal Estimasi',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.formatRupiah(_estimatedSubtotal),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              FilledButton.icon(
                onPressed: _isSaving ? null : _saveItem,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_rounded),
                label: Text(
                  _isSaving
                      ? 'Menyimpan...'
                      : (_isEdit ? 'Simpan Perubahan' : 'Tambahkan Barang'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
