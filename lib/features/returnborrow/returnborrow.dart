import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ReturnBorrowPage extends StatefulWidget {
  const ReturnBorrowPage({super.key});

  @override
  State<ReturnBorrowPage> createState() => _ReturnBorrowPageState();
}

class _ReturnBorrowPageState extends State<ReturnBorrowPage> {
  String? scannedCode;
  bool isBorrowing = true; // toggle between borrow/return

  // Sample book and user data
  List<Map<String, dynamic>> books = [
    {"id": "B001", "title": "Clean Code", "status": "Available"},
    {"id": "B002", "title": "Flutter in Action", "status": "Borrowed"},
    {"id": "B003", "title": "Algorithms Unlocked", "status": "Available"},
  ];

  List<Map<String, dynamic>> users = [
    {"id": "U001", "name": "Kent Flores"},
    {"id": "U002", "name": "Maria Dela Cruz"},
  ];

  Map<String, dynamic>? selectedBook;
  Map<String, dynamic>? selectedUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Return / Borrow Page"),
        backgroundColor: const Color.fromARGB(255, 241, 241, 241),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: _openQrScanner,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Select Transaction Type:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ToggleButtons(
              isSelected: [isBorrowing, !isBorrowing],
              onPressed: (index) {
                setState(() => isBorrowing = index == 0);
              },
              children: const [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text("Borrow"),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text("Return"),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              "Select User:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            DropdownButton<Map<String, dynamic>>(
              value: selectedUser,
              hint: const Text("Choose user"),
              isExpanded: true,
              onChanged: (value) => setState(() => selectedUser = value),
              items: users.map((user) {
                return DropdownMenuItem(
                  value: user,
                  child: Text(user["name"]),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text(
              "Select Book:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            DropdownButton<Map<String, dynamic>>(
              value: selectedBook,
              hint: const Text("Choose book"),
              isExpanded: true,
              onChanged: (value) => setState(() => selectedBook = value),
              items: books.map((book) {
                return DropdownMenuItem(
                  value: book,
                  child: Text("${book["title"]} (${book["status"]})"),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Center(
              child: ElevatedButton.icon(
                onPressed: _handleAction,
                icon: const Icon(Icons.check),
                label: Text(isBorrowing ? "Borrow Book" : "Return Book"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 230, 231, 231),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (scannedCode != null)
              Text(
                "Scanned QR: $scannedCode",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
          ],
        ),
      ),
    );
  }

  void _handleAction() {
    if (selectedBook == null || selectedUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select both user and book.")),
      );
      return;
    }

    setState(() {
      selectedBook!["status"] = isBorrowing ? "Borrowed" : "Available";
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isBorrowing
              ? "${selectedUser!["name"]} borrowed ${selectedBook!["title"]}"
              : "${selectedUser!["name"]} returned ${selectedBook!["title"]}",
        ),
      ),
    );
  }

  Future<void> _openQrScanner() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const QrScannerPage()),
    );

    if (result != null && result is String) {
      setState(() => scannedCode = result);

      // Example: auto-select book if the QR code matches book ID
      final match = books.firstWhere(
        (b) => b["id"] == result,
        orElse: () => {},
      );

      if (match.isNotEmpty) {
        setState(() => selectedBook = match);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Book matched: ${match["title"]}")),
        );
      }
    }
  }
}

class QrScannerPage extends StatelessWidget {
  const QrScannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan QR Code")),
      body: MobileScanner(
        controller: MobileScannerController(),
        onDetect: (capture) {
          final barcode = capture.barcodes.first;
          final String? code = barcode.rawValue;
          if (code != null) {
            Navigator.pop(context, code);
          }
        },
      ),
    );
  }
}
