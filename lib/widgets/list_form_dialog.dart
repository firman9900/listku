import 'package:flutter/material.dart';
import 'package:listku/utils/app_colors.dart';

class ListFormDialog extends StatefulWidget {
  final String initialName;
  final bool isEdit;

  const ListFormDialog({
    super.key,
    this.initialName = '',
    this.isEdit = false,
  });

  @override
  State<ListFormDialog> createState() => _ListFormDialogState();
}

class _ListFormDialogState extends State<ListFormDialog> {
  static const List<String> _presetOptions = [
    'Belanja Harian',
    'Belanja Mingguan',
    'Belanja Bulanan',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;
  String? _selectedPreset;

  @override
  void initState() {
    super.initState();
    if (widget.isEdit) {
      _controller = TextEditingController(text: widget.initialName);
    } else {
      final initial = widget.initialName.isNotEmpty
          ? widget.initialName
          : _presetOptions.first;
      _controller = TextEditingController(text: initial);
      _selectedPreset = _presetOptions.contains(initial) ? initial : null;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectPreset(String option) {
    setState(() {
      _selectedPreset = option;
      _controller.text = option;
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: option.length),
      );
    });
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!widget.isEdit) ...[
                const Text(
                  'Pilih kategori daftar:',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _presetOptions.map((option) {
                    final isSelected = _selectedPreset == option;
                    return ChoiceChip(
                      label: Text(option),
                      selected: isSelected,
                      selectedColor: AppColors.primaryLight,
                      labelStyle: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.normal,
                        color: isSelected
                            ? AppColors.primaryDark
                            : AppColors.textPrimary,
                      ),
                      onSelected: (_) => _selectPreset(option),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
              ],
              TextFormField(
                controller: _controller,
                autofocus: widget.isEdit,
                textCapitalization: TextCapitalization.words,
                onChanged: (value) {
                  final trimmed = value.trim();
                  setState(() {
                    _selectedPreset =
                        _presetOptions.contains(trimmed) ? trimmed : null;
                  });
                },
                decoration: InputDecoration(
                  labelText: 'Nama Daftar Belanja',
                  hintText: 'Contoh: Belanja Mingguan',
                  suffixIcon: _controller.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Hapus teks',
                          onPressed: () {
                            _controller.clear();
                            setState(() {
                              _selectedPreset = null;
                            });
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                        )
                      : null,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama daftar belanja tidak boleh kosong';
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _submit(),
              ),
            ],
          ),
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
