import 'package:flutter/material.dart';

class HorizontalBookList extends StatefulWidget {
  const HorizontalBookList({
    super.key,
    required this.title,
    required this.books,
    required this.cardSlotWidth,
  });

  final String title;
  final List<Widget> books;
  final double cardSlotWidth;

  @override
  State<HorizontalBookList> createState() => _HorizontalBookListState();
}

class _HorizontalBookListState extends State<HorizontalBookList> {
  final ScrollController _scrollController = ScrollController();
  bool _hasOverflow = true;
  bool _isAtEnd = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateScrollIndicator);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_updateScrollIndicator)
      ..dispose();
    super.dispose();
  }

  void _updateScrollIndicator([ScrollMetrics? metrics]) {
    if (metrics == null &&
        (!_scrollController.hasClients ||
            !_scrollController.position.hasContentDimensions)) {
      return;
    }

    final position = metrics ?? _scrollController.position;
    final hasOverflow = position.maxScrollExtent > 0;
    final isAtEnd =
        hasOverflow && position.pixels >= position.maxScrollExtent - 1;

    if (hasOverflow != _hasOverflow || isAtEnd != _isAtEnd) {
      setState(() {
        _hasOverflow = hasOverflow;
        _isAtEnd = isAtEnd;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 250,
          child: Stack(
            children: [
              NotificationListener<ScrollMetricsNotification>(
                onNotification: (notification) {
                  _updateScrollIndicator(notification.metrics);
                  return false;
                },
                child: ListView.builder(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.books.length,
                  itemBuilder: (context, index) {
                    return SizedBox(
                      width: widget.cardSlotWidth,
                      child: widget.books[index],
                    );
                  },
                ),
              ),
              if (_hasOverflow)
                PositionedDirectional(
                  start: _isAtEnd ? 8 : null,
                  end: _isAtEnd ? null : 8,
                  top: 0,
                  bottom: 0,
                  child: IgnorePointer(
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.surface.withValues(alpha: 0.85),
                          shape: BoxShape.circle,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            _isAtEnd ? Icons.arrow_back : Icons.arrow_forward,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
