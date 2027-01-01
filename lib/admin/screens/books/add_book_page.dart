import 'package:flutter/material.dart';

import '../../../core/app_state.dart';
import '../../../core/categories.dart';
import '../../strings/strings.dart';
import '../../../core/models.dart';

// Used for both adding a new book and editing an existing one.
class AddBookPage extends StatefulWidget {
  final Book? book;
  const AddBookPage({super.key, this.book});

  @override
  State<AddBookPage> createState() => _AddBookPageState();
}

class _AddBookPageState extends State<AddBookPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _category;
  late final TextEditingController _authorname;
  late final TextEditingController _quantity;
  late final TextEditingController _price;
  late final TextEditingController _briefdescription;

  @override
  void initState() {
    super.initState();
    final b = widget.book;
    _name = TextEditingController(text: b?.name ?? '');
    _category = TextEditingController(text: b?.category ?? '');
    _authorname = TextEditingController(text: b?.author ?? '');
    _quantity = TextEditingController(text: b != null ? '${b.quantity}' : '');
    _price = TextEditingController(text: b != null ? '${b.price}' : '');
    _briefdescription = TextEditingController(text: b?.description ?? '');
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _category,
      _authorname,
      _quantity,
      _price,
      _briefdescription,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? context.tr('required') : null;

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final state = AppScope.of(context);
    final quantity = int.parse(_quantity.text.trim());
    final price = double.parse(_price.text.trim());

    final b = widget.book;
    if (b == null) {
      state.addBook(
        name: _name.text.trim(),
        category: _category.text.trim(),
        author: _authorname.text.trim(),
        quantity: quantity,
        price: price,
        description: _briefdescription.text.trim(),
      );
    } else {
      b.name = _name.text.trim();
      b.category = _category.text.trim();
      b.author = _authorname.text.trim();
      b.quantity = quantity;
      b.price = price;
      b.description = _briefdescription.text.trim();
      state.updateBook(b);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.book != null;

    InputDecoration deco(String key, IconData icon) => InputDecoration(
      labelText: context.tr(key),
      prefixIcon: Icon(icon),
      border: const OutlineInputBorder(),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr(isEdit ? 'edit_book' : 'add_book')),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: deco('book_name', Icons.book),
              validator: _required,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _category,
              decoration: deco('category', Icons.category),
              validator: _required,
            ),
            ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final c in bookTags)
                    ActionChip(
                      label: Text(context.trCat(c)),
                      onPressed: () => setState(() => _category.text = c),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              controller: _authorname,
              decoration: deco('author', Icons.person),
              validator: _required,
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _quantity,
                    keyboardType: TextInputType.number,
                    decoration: deco('quantity', Icons.inventory_2),
                    validator: (v) {
                      if (_required(v) != null) return context.tr('required');
                      final n = int.tryParse(v!.trim());
                      return (n == null || n < 0)
                          ? context.tr('invalid_number')
                          : null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: deco('price', Icons.attach_money),
                    validator: (v) {
                      if (_required(v) != null) return context.tr('required');
                      final n = double.tryParse(v!.trim());
                      return (n == null || n < 0)
                          ? context.tr('invalid_number')
                          : null;
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: _briefdescription,
              maxLines: 4,
              decoration: deco('description', Icons.notes),
              validator: _required,
            ),
            SizedBox(height: 24),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: _save,
                icon: Icon(Icons.save),
                label: Text(context.tr('save')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
