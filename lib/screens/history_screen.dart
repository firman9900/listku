import 'package:flutter/material.dart';
import 'package:listku/screens/shopping_detail_screen.dart';
import 'package:listku/services/currency_formatter.dart';
import 'package:listku/utils/app_colors.dart';
import 'package:listku/widgets/empty_state.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _sortNewestFirst = true;

  final List<Map<String, dynamic>> _sampleHistory = [
    {
      'name': 'Belanja Bulanan November',
      'date': DateTime.now().subtract(const Duration(days: 5)),
      'itemCount': 2,
      'actualTotal': 115000,
      'items': [
        {
          'id': 101,
          'name': 'Gula Pasir 1 Kg',
          'category': 'Kebutuhan Dapur',
          'quantity': 2.0,
          'unit': 'Kg',
          'estimatedPrice': 17000,
          'actualPrice': 17500,
          'isBought': true,
        },
        {
          'id': 102,
          'name': 'Deterjen Cair',
          'category': 'Kebutuhan Rumah',
          'quantity': 2.0,
          'unit': 'Botol',
          'estimatedPrice': 42000,
          'actualPrice': 40000,
          'isBought': true,
        },
      ],
    },
    {
      'name': 'Belanja Kebutuhan Kos',
      'date': DateTime.now().subtract(const Duration(days: 12)),
      'itemCount': 1,
      'actualTotal': 35000,
      'items': [
        {
          'id': 103,
          'name': 'Air Mineral Galon',
          'category': 'Makanan dan Minuman',
          'quantity': 1.0,
          'unit': 'Botol',
          'estimatedPrice': 35000,
          'actualPrice': 35000,
          'isBought': true,
        },
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    final sorted = List<Map<String, dynamic>>.from(_sampleHistory)
      ..sort((a, b) {
        final dateA = a['date'] as DateTime;
        final dateB = b['date'] as DateTime;
        return _sortNewestFirst
            ? dateB.compareTo(dateA)
            : dateA.compareTo(dateB);
      });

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
      body: sorted.isEmpty
          ? const EmptyState(
              icon: Icons.history_rounded,
              title: 'Belum Ada Riwayat Belanja',
              subtitle:
                  'Daftar belanja yang kamu tandai selesai akan tersimpan di sini.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: sorted.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final history = sorted[index];
                final name = history['name'] as String;
                final date = history['date'] as DateTime;
                final itemCount = history['itemCount'] as int;
                final actualTotal = history['actualTotal'] as int;
                final items =
                    history['items'] as List<Map<String, dynamic>>;

                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ShoppingDetailScreen(
                            listName: name,
                            createdAt: date,
                            isReadOnly: true,
                            initialItems: items,
                          ),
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
                                  name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${CurrencyFormatter.formatDate(date)} • $itemCount barang',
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