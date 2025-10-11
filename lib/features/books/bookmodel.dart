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

  // JSON serialization for persistence
  Map<String, dynamic> toJson() => {
        'title': title,
        'author': author,
        'isbn': isbn,
        'category': category,
        'status': status,
        'imageUrl': imageUrl,
      };

  factory Book.fromJson(Map<String, dynamic> json) => Book(
        title: json['title'] as String? ?? '',
        author: json['author'] as String? ?? '',
        isbn: json['isbn'] as String? ?? '',
        category: json['category'] as String? ?? '',
        status: json['status'] as String? ?? 'available',
        imageUrl: json['imageUrl'] as String?,
      );
}
