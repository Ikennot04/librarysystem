import './bookmodel.dart';

class BookController {
  final List<Book> books = [
    Book(
      title: "To Kill a Mockingbird",
      author: "Harper Lee",
      isbn: "978-0-06-112008-4",
      category: "Fiction",
      status: "available",
      imageUrl: "https://picsum.photos/seed/mockingbird/200/300",
    ),
    Book(
      title: "1984",
      author: "George Orwell",
      isbn: "978-0-452-28423-4",
      category: "Fiction",
      status: "available",
      imageUrl: "https://picsum.photos/seed/1984/200/300",
    ),
    Book(
      title: "The Great Gatsby",
      author: "F. Scott Fitzgerald",
      isbn: "978-0-7432-7356-5",
      category: "Fiction",
      status: "borrowed",
      imageUrl: "https://picsum.photos/seed/gatsby/200/300",
    ),
  ];

  // Add a book. If isbn is null/empty generate one using the current timestamp (automatic QR id).
  void addBook(String title, String author, String? isbn, String category, String status, String? imageUrl) {
    final generatedIsbn = (isbn != null && isbn.isNotEmpty)
        ? isbn
        : 'QR-${DateTime.now().millisecondsSinceEpoch}';

    books.add(
      Book(
        title: title,
        author: author,
        isbn: generatedIsbn,
        category: category,
        status: status,
        imageUrl: imageUrl,
      ),
    );
  }

  void deleteBook(Book book) {
    books.remove(book);
  }
}
