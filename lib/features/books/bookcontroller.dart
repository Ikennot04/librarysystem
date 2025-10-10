import './bookmodel.dart';

class BookController {
  final List<Book> books = [
    Book(
      title: "To Kill a Mockingbird",
      author: "Harper Lee",
      isbn: "978-0-06-112008-4",
      category: "Fiction",
      status: "available",
    ),
    Book(
      title: "1984",
      author: "George Orwell",
      isbn: "978-0-452-28423-4",
      category: "Fiction",
      status: "available",
    ),
    Book(
      title: "The Great Gatsby",
      author: "F. Scott Fitzgerald",
      isbn: "978-0-7432-7356-5",
      category: "Fiction",
      status: "borrowed",
    ),
  ];

  void addBook([String? title, String? author, String? isbn, String? category, String? status]) {
    books.add(
      Book(
        title: title ?? "New Book ${books.length + 1}",
        author: author ?? "Unknown",
        isbn: isbn ?? "ISBN-${DateTime.now().millisecondsSinceEpoch}",
        category: category ?? "Fiction",
        status: status ?? "available",
      ),
    );
  }

  void deleteBook(Book book) {
    books.remove(book);
  }
}
