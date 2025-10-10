class Book {
  String title;
  String author;
  String isbn;
  String category;
  String status;
  String? imageUrl; // optional cover image URL

  Book({
    required this.title,
    required this.author,
    required this.isbn,
    required this.category,
    required this.status,
    this.imageUrl,
  });
}
