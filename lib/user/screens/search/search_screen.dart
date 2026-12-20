import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../models/book.dart';
import 'search_results_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    this.searchResults = const [],
  });

  final List<Book> searchResults;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const List<String> _availableTags = [
    'Fiction',
    'Fantasy',
    'Romance',
    'Mystery',
    'Science Fiction',
    'History',
    'Biography',
    'Children',
  ];

  final TextEditingController _searchController = TextEditingController();
  final List<String> _recentSearches = [];
  final List<String> _selectedTags = [];

  String _searchQuery = '';

  void _updateSearch(String _) {
    setState(() {
      _searchQuery = _buildSearchQuery();
    });
  }

  String _buildSearchQuery() {
    return [
      ..._selectedTags,
      _searchController.text.trim(),
    ].where((part) => part.isNotEmpty).join(' ');
  }

  void _submitSearch() {
    final query = _buildSearchQuery();
    if (query.isEmpty) return;

    setState(() {
      _recentSearches.remove(query);
      _recentSearches.insert(0, query);
      _searchQuery = query;
    });

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => SearchResultsScreen(
          query: query,
          books: widget.searchResults,
        ),
      ),
    );
  }

  void _loadRecentSearch(String query) {
    setState(() {
      _selectedTags.clear();
      _searchController.text = query;
      _searchController.selection = TextSelection.collapsed(
        offset: query.length,
      );
      _searchQuery = query;
    });
  }

  void _toggleTag(String tag) {
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        _selectedTags.add(tag);
      }
      _searchQuery = _buildSearchQuery();
    });
  }

  void _removeSelectedTag(String tag) {
    setState(() {
      _selectedTags.remove(tag);
      _searchQuery = _buildSearchQuery();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pillColor = theme.colorScheme.surfaceContainerHighest;
    final strings = AppStrings.of(context);

    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    constraints: const BoxConstraints(minHeight: 50),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      border: Border.all(
                        color: theme.colorScheme.primary.withValues(
                          alpha: 0.35,
                        ),
                        width: 1.4,
                      ),
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.1,
                          ),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (_selectedTags.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Wrap(
                                    spacing: 4,
                                    runSpacing: 2,
                                    children: _selectedTags
                                        .map(
                                          (tag) => InputChip(
                                            label: Text(
                                              strings.category(tag),
                                            ),
                                            onDeleted: () =>
                                                _removeSelectedTag(tag),
                                            visualDensity:
                                                VisualDensity.compact,
                                            materialTapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),
                              TextField(
                                controller: _searchController,
                                onChanged: _updateSearch,
                                onSubmitted: (_) => _submitSearch(),
                                textInputAction: TextInputAction.search,
                                decoration: InputDecoration(
                                  hintText: strings.text('Search'),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: strings.text('Search'),
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.search, size: 28),
                          onPressed: _submitSearch,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 6),
                    child: Text(
                      strings.text('Recent'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  if (_recentSearches.isEmpty)
                    Text(
                      strings.text('No recent searches'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _recentSearches
                          .map(
                            (query) => ActionChip(
                              label: Text(query),
                              backgroundColor: pillColor,
                              side: BorderSide.none,
                              elevation: 2,
                              shadowColor: theme.colorScheme.primary.withValues(
                                alpha: 0.16,
                              ),
                              visualDensity: VisualDensity.compact,
                              onPressed: () => _loadRecentSearch(query),
                            ),
                          )
                          .toList(),
                    ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 4),
                    child: Text(
                      strings.text('Tags'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _availableTags.map((tag) {
                      final isSelected = _selectedTags.contains(tag);
                      return _TagPill(
                        label: strings.category(tag),
                        selected: isSelected,
                        color: isSelected
                            ? theme.colorScheme.primaryContainer
                            : pillColor,
                        onTap: () => _toggleTag(tag),
                      );
                    }).toList(),
                  ),
                  if (_searchQuery.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      strings.searchingFor(_searchQuery),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final badgeColor = selected
        ? colorScheme.primary
        : colorScheme.onSurfaceVariant;

    return Material(
      color: color,
      borderRadius: BorderRadius.circular(18),
      elevation: 2,
      shadowColor: Theme.of(context).colorScheme.primary.withValues(
        alpha: 0.16,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 7, 5, 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label),
              const SizedBox(width: 4),
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: badgeColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  selected ? Icons.check : Icons.add,
                  size: 14,
                  color: colorScheme.surface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
