class Book {
  const Book({
    required this.title,
    required this.author,
    required this.coverImageUrl,
    this.price = 299,
  });

  final String title;
  final String author;
  final String coverImageUrl;
  final double price;
}
