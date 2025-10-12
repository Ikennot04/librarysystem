import 'dart:convert';
import 'package:http/http.dart' as http;
import './bookmodel.dart';

class BookController {
  final List<Book> books = [];

  // remote endpoint (read-only fake REST)
  final String endpoint =
      'https://my-json-server.typicode.com/Ikennot04/librarysystem/books';

  /// Fetch books from remote JSON server and populate `books`.
  /// Always returns a non-null list (possibly empty) and never assigns null.
  Future<List<Book>> fetchBooks() async {
    final res = await http.get(Uri.parse(endpoint));
    if (res.statusCode == 200) {
      final decoded = json.decode(res.body);
      if (decoded is List) {
        final List<Book> fetched = decoded
            .map((e) => Book.fromJson(e as Map<String, dynamic>))
            .toList();
        books
          ..clear()
          ..addAll(fetched);
        return books;
      } else {
        // sometimes the endpoint might return a map with a "data" field
        // try to handle that gracefully
        if (decoded is Map && decoded['data'] is List) {
          final List<Book> fetched = (decoded['data'] as List)
              .map((e) => Book.fromJson(e as Map<String, dynamic>))
              .toList();
          books
            ..clear()
            ..addAll(fetched);
          return books;
        }
        // Unexpected structure: return empty list rather than null
        books.clear();
        return books;
      }
    } else {
      // on error return current list (could be empty) and throw to let callers handle
      throw Exception('Failed to load books (${res.statusCode})');
    }
  }

  /// Add a book locally. If isbn is null/empty generate one using timestamp.
  void addBook(String title, String author, String? isbn, String category,
      String status, String? imageUrl) {
    final generatedIsbn = (isbn != null && isbn.isNotEmpty)
        ? isbn
        : 'QR-${DateTime.now().millisecondsSinceEpoch}';

    final book = Book(
      title: title,
      author: author,
      isbn: generatedIsbn,
      category: category,
      status: status,
      imageUrl: imageUrl,
    );

    books.add(book);
  }

  void deleteBook(Book book) {
    books.remove(book);
  }
}
