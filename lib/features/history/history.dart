import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final String borrowedEndpoint =
      'https://my-json-server.typicode.com/Ikennot04/librarysystem/borrowedBooks';
  final String usersEndpoint =
      'https://my-json-server.typicode.com/Ikennot04/librarysystem/users';
  final String booksEndpoint =
      'https://my-json-server.typicode.com/Ikennot04/librarysystem/books';

  List<Map<String, dynamic>> borrowedBooks = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBorrowedBooks();
  }

  Future<void> _loadBorrowedBooks() async {
    try {
      final borrowedRes = await http.get(Uri.parse(borrowedEndpoint));
      final usersRes = await http.get(Uri.parse(usersEndpoint));
      final booksRes = await http.get(Uri.parse(booksEndpoint));

      if (borrowedRes.statusCode == 200 &&
          usersRes.statusCode == 200 &&
          booksRes.statusCode == 200) {
        final borrowed = jsonDecode(borrowedRes.body);
        final users = jsonDecode(usersRes.body);
        final books = jsonDecode(booksRes.body);

        if (borrowed is List && users is List && books is List) {
          final usersMap = {
            for (var u in users)
              if (u is Map && u['id'] != null)
                u['id']: u['name'] ?? 'User'
          };

          final booksMap = {
            for (var b in books)
              if (b is Map && b['id'] != null)
                b['id']: {
                  'title': b['title'] ?? 'Book',
                  'imageUrl': b['imageUrl'] ?? '',
                }
          };

          borrowedBooks = borrowed.map<Map<String, dynamic>>((b) {
            final bookData = booksMap[b['bookId']] ?? {};
            return {
              'title': bookData['title'] ?? 'Unknown Book',
              'imageUrl': bookData['imageUrl'] ?? '',
              'user': usersMap[b['userId']] ?? 'Unknown User',
              'borrowDate': b['borrowDate'] ?? '',
              'returnDate': b['returnDate'] ?? '',
              'status': b['status'] ?? 'borrowed',
            };
          }).toList();
        }
      }
    } catch (e) {
      debugPrint('Error loading borrowed books: $e');
    }

    setState(() => isLoading = false);
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'returned':
        return Colors.green.shade600;
      case 'overdue':
        return Colors.red.shade600;
      default:
        return Colors.orange.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    final safeList = borrowedBooks ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text(
          'Borrow History',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color.fromARGB(221, 245, 243, 243),
        elevation: 2,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.black87),
            )
          : safeList.isEmpty
              ? const Center(
                  child: Text(
                    'No transactions found.',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                )
              : ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  itemCount: safeList.length,
                  itemBuilder: (context, index) {
                    final item = safeList[index];
                    final color = _getStatusColor(item['status']);

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.15),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            item['imageUrl'] ?? '',
                            height: 60,
                            width: 45,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.broken_image, size: 40),
                          ),
                        ),
                        title: Text(
                          item['title'],
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 16),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6.0),
                          child: Text(
                            '${item['user']}\n📅 Borrowed: ${item['borrowDate']}\n📆 Return: ${item['returnDate']}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                              height: 1.3,
                            ),
                          ),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: color, width: 1),
                          ),
                          child: Text(
                            item['status'].toString().toUpperCase(),
                            style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.w600,
                                fontSize: 12),
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
