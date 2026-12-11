import 'package:flutter/material.dart';
import 'package:listku/screens/shopping_detail_screen.dart';
import 'package:listku/services/currency_formatter.dart';
import 'package:listku/utils/app_colors.dart';
import 'package:listku/widgets/empty_state.dart';

class ShoppingListsScreen extends StatefulWidget {
  const ShoppingListsScreen({super.key});

  @override
  State<ShoppingListsScreen> createState() => _ShoppingListsScreenState();
}

class _ShoppingListsScreenState extends State<ShoppingListsScreen> {
  bool _sortNewestFirst = true;

  final List<Map<String, dynamic>> _sampleLists = [
    {
      'id': 1,
      'name': 'Belanja Mingguan',
      'createdAt': DateTime.now(),
      'boughtCount': 2,
      'totalCount': 3,
      'estimatedTotal': 139000,
    },
    {
      'id': 2,
      'name': 'Belanja Kebutuhan Dapur',
      'createdAt': DateTime.now().subtract(const Duration(days: 1)),
      'boughtCount': 2,
      'totalCount': 4,
      'estimatedTotal': 80000,
    },
    {
      'id': 3,
      'name': 'Belanja Dadakan',
      'createdAt': DateTime.now().subtract(const Duration(days: 2)),
      'boughtCount': 0,
      'totalCount': 3,
      'estimatedTotal': 50000,
    },
  ];

  List<Map<String, dynamic>> get _sortedLists {
    final copy = List<Map<String, dynamic>>.from(_sampleLists);
    copy.sort((a, b) {
      final dateA = a['createdAt'] as DateTime;
      final dateB = b['createdAt'] as DateTime;
      return _sortNewestFirst ? dateB.compareTo(dateA) : dateA.compareTo(dateB);
    });
    return copy;
  }

  Future<void> _showListFormDialog({Map<String, dynamic>? existing}) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _ListNameDialog(
        initialName: existing != null ? existing['name'] as String : '',
        isEdit: existing != null,
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      if (existing != null) {
        existing['name'] = result;
      } else {
        _sampleLists.add({
          'id': DateTime.now().millisecondsSinceEpoch,
          'name': result,
          'createdAt': DateTime.now(),
          'boughtCount': 0,
          'totalCount': 0,
          'estimatedTotal': 0,
        });
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          existing != null
              ? 'Nama daftar berhasil diperbarui.'
              : 'Daftar "$result" berhasil ditambahkan.',
        ),
      ),
    );
  }

  Future<void> _confirmDelete(Map<String, dynamic> listItem) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Daftar Belanja?'),
        content: Text(
          'Daftar "${listItem['name']}" beserta seluruh barang di dalamnya akan dihapus.',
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

    if (confirm == true && mounted) {
      setState(() {
        _sampleLists.removeWhere((item) => item['id'] == listItem['id']);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Daftar "${listItem['name']}" dihapus.')),
      );
    }
  }

  void _markAsDone(Map<String, dynamic> listItem) {
    setState(() {
      _sampleLists.removeWhere((item) => item['id'] == listItem['id']);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Daftar "${listItem['name']}" ditandai selesai.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lists = _sortedLists;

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
      body: lists.isEmpty
          ? EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Belum Ada Daftar Belanja',
              subtitle:
                  'Buat daftar belanja pertamamu agar kebutuhan harian lebih teratur.',
              actionLabel: 'Buat Daftar Belanja',
              onAction: () => _showListFormDialog(),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: lists.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = lists[index];
                final String name = item['name'] as String;
                final DateTime createdAt = item['createdAt'] as DateTime;
                final int bought = item['boughtCount'] as int;
                final int total = item['totalCount'] as int;
                final int estimated = item['estimatedTotal'] as int;
                final double progress = total == 0 ? 0 : bought / total;

                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ShoppingDetailScreen(
                            listName: name,
                            createdAt: createdAt,
                          ),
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
                              Expanded(
                                child: Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    _showListFormDialog(existing: item);
                                  } else if (value == 'done') {
                                    _markAsDone(item);
                                  } else if (value == 'delete') {
                                    _confirmDelete(item);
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
                                      style: TextStyle(color: AppColors.danger),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Text(
                            'Dibuat: ${CurrencyFormatter.formatDate(createdAt)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 6,
                              backgroundColor: AppColors.primaryLight,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '$bought dari $total barang dibeli',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                CurrencyFormatter.formatRupiah(estimated),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryDark,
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showListFormDialog(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Buat Daftar'),
      ),
    );
  }
}

class _ListNameDialog extends StatefulWidget {
  final String initialName;
  final bool isEdit;

  const _ListNameDialog({
    required this.initialName,
    required this.isEdit,
  });

  @override
  State<_ListNameDialog> createState() => _ListNameDialogState();
}

class _ListNameDialogState extends State<_ListNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context, _controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.isEdit ? 'Ubah Nama Daftar' : 'Buat Daftar Belanja',
      ),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Nama Daftar Belanja',
            hintText: 'Contoh: Belanja Mingguan',
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Nama daftar belanja tidak boleh kosong';
            }
            return null;
          },
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}