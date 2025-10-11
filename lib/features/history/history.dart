import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  static const _storageKey = 'library_history_v1';

  // persisted users list
  List<Map<String, dynamic>> users = [
    {
      'name': 'Alice Johnson',
      'email': 'alice@example.com',
      'borrows': 1,
      'returns': 0,
      'currentlyBorrowed': [
        {'title': 'The Great Gatsby', 'date': '2025-10-01'}
      ],
    },
    {
      'name': 'Bob Smith',
      'email': 'bob@example.com',
      'borrows': 0,
      'returns': 0,
      'currentlyBorrowed': [],
    },
  ];

  int? expandedIndex;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_storageKey);
    if (jsonStr != null) {
      try {
        final decoded = jsonDecode(jsonStr) as List<dynamic>;
        users = decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      } catch (_) {
        // keep defaults on error
      }
    } else {
      // persist defaults on first run
      await _save();
    }
    setState(() {});
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(users));
  }

  Future<void> _addBorrowDialog(int userIndex) async {
    final titleCtl = TextEditingController();
    final result = await showDialog<String?>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Borrowed Book'),
        content: TextField(
          controller: titleCtl,
          decoration: const InputDecoration(labelText: 'Book Title'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, titleCtl.text.trim()), child: const Text('Add')),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      final date = DateTime.now().toIso8601String().split('T').first;
      setState(() {
        users[userIndex]['currentlyBorrowed'].add({'title': result, 'date': date});
        users[userIndex]['borrows'] = (users[userIndex]['borrows'] as int) + 1;
      });
      await _save();
    }
  }

  Future<void> _returnBook(int userIndex, int bookIndex) async {
    setState(() {
      users[userIndex]['currentlyBorrowed'].removeAt(bookIndex);
      users[userIndex]['returns'] = (users[userIndex]['returns'] as int) + 1;
    });
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Library Manager',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text(
                'Track books and borrowing with QR codes',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 20),

              const Text(
                'User Statistics',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 10),

              ...users.asMap().entries.map((entry) {
                final index = entry.key;
                final user = entry.value;
                final isExpanded = expandedIndex == index;
                final currentlyBorrowed = List<Map<String, dynamic>>.from(user['currentlyBorrowed'] as List);

                return GestureDetector(
                  onTap: () {
                    setState(() => expandedIndex = isExpanded ? null : index);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isExpanded ? Colors.black : Colors.grey.shade300,
                        width: 1.2,
                      ),
                      boxShadow: [
                        if (isExpanded)
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // User Info
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user['name'] as String,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(user['email'] as String, style: const TextStyle(color: Colors.grey)),
                              ],
                            ),
                            Icon(isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: Colors.grey),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Stats
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildStat('Total Borrows', user['borrows'] as int),
                            _buildStat('Total Returns', user['returns'] as int),
                            _buildStat('Currently Borrowed', currentlyBorrowed.length),
                          ],
                        ),

                        if (isExpanded) ...[
                          const SizedBox(height: 16),
                          const Divider(),
                          const Text('Borrowed Books:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 8),
                          if (currentlyBorrowed.isNotEmpty)
                            ...currentlyBorrowed.asMap().entries.map((bEntry) {
                              final bIndex = bEntry.key;
                              final book = bEntry.value;
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  children: [
                                    const Icon(Icons.book, size: 20, color: Colors.black54),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(book['title'] as String, style: const TextStyle(fontWeight: FontWeight.w500)),
                                          Text('Borrowed: ${book['date']}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.undo, color: Colors.green),
                                      tooltip: 'Return',
                                      onPressed: () => _returnBook(index, bIndex),
                                    ),
                                  ],
                                ),
                              );
                            }).toList()
                          else
                            const Text('No borrowed books.', style: TextStyle(color: Colors.grey)),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              ElevatedButton.icon(
                                onPressed: () => _addBorrowDialog(index),
                                icon: const Icon(Icons.add),
                                label: const Text('Add Borrow'),
                              ),
                              const SizedBox(width: 8),
                              TextButton(
                                onPressed: () async {
                                  // quick action: mark all borrowed as returned
                                  if (currentlyBorrowed.isEmpty) return;
                                  setState(() {
                                    users[index]['returns'] = (users[index]['returns'] as int) + currentlyBorrowed.length;
                                    users[index]['currentlyBorrowed'] = [];
                                  });
                                  await _save();
                                },
                                child: const Text('Return All'),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }).toList(),

              const SizedBox(height: 20),

              const Text('Transaction History', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                value: 'All Users',
                items: [
                  const DropdownMenuItem(value: 'All Users', child: Text('All Users')),
                  ...users.map((u) => DropdownMenuItem(value: u['name'] as String, child: Text(u['name'] as String))),
                ],
                decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12)),
                onChanged: (value) {},
              ),
              const SizedBox(height: 16),

              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                child: ListTile(
                  leading: const Icon(Icons.book, color: Colors.black54),
                  title: const Text('The Great Gatsby'),
                  subtitle: const Text('Alice Johnson\n2025-10-01'),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(20)),
                    child: const Text('Borrowed', style: TextStyle(color: Colors.white, fontSize: 12)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String label, int value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        const SizedBox(height: 4),
        Text('$value', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      ],
    );
  }
}
