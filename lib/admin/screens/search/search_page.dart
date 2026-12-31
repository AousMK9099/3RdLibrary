import 'package:flutter/material.dart';
import '../../../core/app_state.dart';
import '../../../core/categories.dart';
import '../../strings/strings.dart';
import '../books/book_details_page.dart';
import '../../widgets/widgets.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  final Set<String> _tags = {};

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => AppScope.of(context).addRecent(_controller.text);

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final searching = _controller.text.trim().isNotEmpty || _tags.isNotEmpty;
    final results = state.searchBooksByTags(_controller.text, _tags);
    final label = [..._tags, if (_controller.text.trim().isNotEmpty) _controller.text.trim()]
        .join(' ');

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        PageTitle(context.tr('search_tab')),
        // ----- rounded search bar with selected tags inside -----
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border.all(
                  color: scheme.primary.withValues(alpha: 0.35), width: 1.4),
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.1),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_tags.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Wrap(
                            spacing: 6,
                            children: [
                              for (final t in _tags)
                                InputChip(
                                  label: Text(context.trCat(t)),
                                  visualDensity: VisualDensity.compact,
                                  onDeleted: () => setState(() => _tags.remove(t)),
                                ),
                            ],
                          ),
                        ),
                      TextField(
                        controller: _controller,
                        onChanged: (_) => setState(() {}),
                        onSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          hintText: context.tr('search_hint'),
                          border: InputBorder.none,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(icon: const Icon(Icons.search), onPressed: _submit),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Divider(height: 1),
        // ----- recent -----
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(context.tr('recent'),
              style: Theme.of(context).textTheme.titleMedium),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: state.recentSearches.isEmpty
              ? Text(context.tr('no_recent'),
                  style: Theme.of(context).textTheme.bodySmall)
              : Wrap(
                  spacing: 8,
                  children: [
                    for (final r in state.recentSearches)
                      ActionChip(
                        label: Text(r),
                        onPressed: () => setState(() => _controller.text = r),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 8),
        const Divider(height: 1),
        // ----- tags (categories) -----
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text(context.tr('tags'),
              style: Theme.of(context).textTheme.titleMedium),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in bookTags)
                _TagChip(
                  label: context.trCat(c),
                  selected: _tags.contains(c),
                  onTap: () => setState(() {
                    _tags.contains(c) ? _tags.remove(c) : _tags.add(c);
                  }),
                ),
            ],
          ),
        ),
        if (searching) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text('${context.tr('searching_for')}: $label',
                style: Theme.of(context).textTheme.bodySmall),
          ),
          if (results.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(child: Text(context.tr('no_books'))),
            ),
          for (final b in results)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Material(
                color: cardFill(context),
                borderRadius: BorderRadius.circular(12),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  leading: const Icon(Icons.book),
                  title: Text(b.name),
                  subtitle: Text('${b.author} • ${context.trCat(b.category)}'),
                  trailing: Text(b.price.toStringAsFixed(2)),
                  onTap: () {
                    _submit();
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => BookDetailsPage(bookId: b.id)));
                  },
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TagChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected
          ? scheme.primaryContainer
          : scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(18),
      elevation: 2,
      shadowColor: scheme.primary.withValues(alpha: 0.16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 7, 5, 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label),
              const SizedBox(width: 4),
              CircleAvatar(
                radius: 9,
                backgroundColor:
                    selected ? scheme.primary : scheme.onSurfaceVariant,
                child: Icon(selected ? Icons.check : Icons.add,
                    size: 14, color: scheme.surface),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
