import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

void main() {
  runApp(const MyApp());
}

// Simple models for Book, User, and Transaction
class Book {
  final String id;
  final String title;
  bool isBorrowed;

  Book({required this.id, required this.title, this.isBorrowed = false});
}

class User {
  final String id;
  final String name;
  List<Transaction> history = [];

  User({required this.id, required this.name});
}

class Transaction {
  final String bookId;
  final String action; // "borrow" or "return"
  final DateTime date;

  Transaction({required this.bookId, required this.action, required this.date});
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Library System',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const LibraryHomePage(),
    );
  }
}

class LibraryHomePage extends StatefulWidget {
  const LibraryHomePage({super.key});

  @override
  State<LibraryHomePage> createState() => _LibraryHomePageState();
}

class _LibraryHomePageState extends State<LibraryHomePage> {
  // Sample data
  List<Book> books = [
    Book(id: 'B001', title: 'Flutter for Beginners'),
    Book(id: 'B002', title: 'Dart in Action'),
    Book(id: 'B003', title: 'Effective Programming'),
  ];

  User user = User(id: 'U001', name: 'John Doe');

  void borrowBook(Book book) {
    if (!book.isBorrowed) {
      setState(() {
        book.isBorrowed = true;
        user.history.add(Transaction(
          bookId: book.id,
          action: 'borrow',
          date: DateTime.now(),
        ));
      });
    }
  }

  void returnBook(Book book) {
    if (book.isBorrowed) {
      setState(() {
        book.isBorrowed = false;
        user.history.add(Transaction(
          bookId: book.id,
          action: 'return',
          date: DateTime.now(),
        ));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Library System'),
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Text('Welcome, ${user.name}', style: const TextStyle(fontSize: 18)),
          const Divider(),
          const Text('Books:', style: TextStyle(fontWeight: FontWeight.bold)),
          Expanded(
            child: ListView.builder(
              itemCount: books.length,
              itemBuilder: (context, idx) {
                final book = books[idx];
                return Card(
                  child: ListTile(
                    title: Text(book.title),
                    subtitle: Text('ID: ${book.id}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.qr_code),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: Text('QR for ${book.title}'),
                                content: QrImageView(
                                  data: book.id,
                                  version: QrVersions.auto,
                                  size: 150.0,
                                ),
                              ),
                            );
                          },
                        ),
                        book.isBorrowed
                            ? IconButton(
                                icon: const Icon(Icons.undo, color: Colors.green),
                                tooltip: 'Return',
                                onPressed: () => returnBook(book),
                              )
                            : IconButton(
                                icon: const Icon(Icons.shopping_cart, color: Colors.red),
                                tooltip: 'Borrow',
                                onPressed: () => borrowBook(book),
                              ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(),
          const Text('Your History:', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(
            height: 120,
            child: ListView(
              children: user.history.reversed.map((t) {
                final bookTitle = books.firstWhere((b) => b.id == t.bookId).title;
                return ListTile(
                  dense: true,
                  title: Text('$bookTitle (${t.bookId})'),
                  subtitle: Text('${t.action.toUpperCase()} at ${t.date}'),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
