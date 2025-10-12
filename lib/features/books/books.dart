import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart'; // <-- Add this to pubspec.yaml
import './bookcontroller.dart';
import './bookmodel.dart';

class BooksPage extends StatefulWidget {
  const BooksPage({super.key});

  @override
  State<BooksPage> createState() => _BooksPageState();
}

class _BooksPageState extends State<BooksPage> {
  final controller = BookController();
  List<Book> books = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      final result = await controller.fetchBooks();
      setState(() {
        books = result;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        title: const Text('Books Inventory'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadBooks,
            tooltip: 'Refresh from server',
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : errorMessage != null
                ? Center(child: Text(errorMessage!))
                : ListView.builder(
                    itemCount: books.length,
                    itemBuilder: (context, index) {
                      final book = books[index];
                      return _buildBookCard(book);
                    },
                  ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddBookDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  // ---------- Book Card UI ----------
  Widget _buildBookCard(Book book) {
    final isAvailable = book.status == 'available';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover image
            Container(
              width: 84,
              height: 110,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey.shade200,
                image: book.imageUrl != null
                    ? DecorationImage(
                        image: NetworkImage(book.imageUrl!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: book.imageUrl == null
                  ? const Center(
                      child: Icon(Icons.book, size: 36, color: Colors.grey))
                  : null,
            ),
            const SizedBox(width: 12),
            // Info column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(book.title,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isAvailable
                              ? Colors.green.shade100
                              : Colors.red.shade100,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          book.status,
                          style: TextStyle(
                            color: isAvailable ? Colors.green : Colors.red,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(book.author, style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 8),
                  Text('ISBN: ${book.isbn}', style: const TextStyle(color: Colors.grey)),
                  Text('Category: ${book.category}',
                      style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showQrDialog(book),
                          icon: const Icon(Icons.qr_code_2, size: 18),
                          label: const Text("QR Code"),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.black87),
                        onPressed: () {},
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            controller.deleteBook(book);
                            books = controller.books;
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- ADD BOOK FORM ----------
  void _showAddBookDialog() {
    final titleCtl = TextEditingController();
    final authorCtl = TextEditingController();
    final isbnCtl = TextEditingController(); // optional
    final categoryCtl = TextEditingController();
    final coverCtl = TextEditingController(); // new: cover image url
    String status = 'available';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add New Book'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                  controller: titleCtl,
                  decoration: const InputDecoration(labelText: 'Title')),
              TextField(
                  controller: authorCtl,
                  decoration: const InputDecoration(labelText: 'Author')),
              // ISBN optional: if left blank controller will generate one automatically
              TextField(
                  controller: isbnCtl,
                  decoration:
                      const InputDecoration(labelText: 'ISBN (optional)')),
              TextField(
                  controller: categoryCtl,
                  decoration: const InputDecoration(labelText: 'Category')),
              TextField(
                  controller: coverCtl,
                  decoration: const InputDecoration(
                      labelText: 'Cover image URL (optional)')),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: const [
                  DropdownMenuItem(value: 'available', child: Text('Available')),
                  DropdownMenuItem(value: 'borrowed', child: Text('Borrowed')),
                ],
                onChanged: (value) => status = value ?? 'available',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (titleCtl.text.isEmpty || authorCtl.text.isEmpty) return;

              setState(() {
                controller.addBook(
                  titleCtl.text,
                  authorCtl.text,
                  isbnCtl.text.isNotEmpty ? isbnCtl.text : null,
                  categoryCtl.text,
                  status,
                  coverCtl.text.isNotEmpty ? coverCtl.text : null,
                );
                books = controller.books;
              });

              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('New book added!')),
              );
            },
            child: const Text('Add'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  // ---------- QR DIALOG ----------
  void _showQrDialog(Book book) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(book.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // fixed box prevents intrinsic layout issues in web
            SizedBox(
              width: 220,
              height: 220,
              child: Center(
                child: QrImageView(
                  data: book.isbn, // automatic QR content from the book's isbn
                  size: 200.0,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text('ISBN: ${book.isbn}', style: const TextStyle(color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
