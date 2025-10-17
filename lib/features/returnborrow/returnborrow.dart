import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:http/http.dart' as http;

class ReturnBorrowPage extends StatefulWidget {
  const ReturnBorrowPage({super.key});

  @override
  State<ReturnBorrowPage> createState() => _ReturnBorrowPageState();
}

class _ReturnBorrowPageState extends State<ReturnBorrowPage> {
  String? scannedCode;
  bool isLoading = true;

  final String booksEndpoint =
      'https://my-json-server.typicode.com/Ikennot04/librarysystem/books';
  final String usersEndpoint =
      'https://my-json-server.typicode.com/Ikennot04/librarysystem/users';

  List<Map<String, dynamic>> books = [];
  List<Map<String, dynamic>> users = [];

  Map<String, dynamic>? selectedBook;
  Map<String, dynamic>? selectedUser;

  @override
  void initState() {
    super.initState();
    _fetchRemoteData();
  }

  Future<void> _fetchRemoteData() async {
    setState(() => isLoading = true);
    try {
      final bRes = await http.get(Uri.parse(booksEndpoint));
      final uRes = await http.get(Uri.parse(usersEndpoint));

      if (bRes.statusCode == 200) {
        final decoded = jsonDecode(bRes.body);
        if (decoded is List) {
          books = decoded.map<Map<String, dynamic>>((e) {
            final m = (e is Map) ? Map<String, dynamic>.from(e) : <String, dynamic>{};
            return {
              'id': (m['id'] ?? '').toString(),
              'title': (m['title'] ?? m['name'] ?? 'Untitled').toString(),
              'status': (m['status'] ?? 'available').toString().toLowerCase(),
              'isbn': (m['isbn'] ?? '').toString(),
              'imageUrl': (m['imageUrl'] ?? m['cover'] ?? '').toString(),
              'qrData': (m['qrData'] ?? '').toString(),
              'qrCodeUrl': (m['qrCodeUrl'] ?? '').toString(),
            };
          }).toList();
        }
      }

      if (uRes.statusCode == 200) {
        final decoded = jsonDecode(uRes.body);
        if (decoded is List) {
          users = decoded.map<Map<String, dynamic>>((e) {
            final m = (e is Map) ? Map<String, dynamic>.from(e) : <String, dynamic>{};
            return {
              'id': (m['id'] ?? '').toString(),
              'name': (m['name'] ?? m['email'] ?? 'Unnamed').toString(),
              'email': (m['email'] ?? '').toString(),
            };
          }).toList();
        }
      }
    } catch (_) {
      // ignore network errors here - keep lists as-is
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _openQrScanner() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const QrScannerPage()),
    );

    if (result != null && result is String) {
      setState(() => scannedCode = result);
      final match = _findBookByCode(result.trim());
      if (match != null) {
        // show popup card with book info and choice
        await showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(match['title'] ?? 'Book'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if ((match['imageUrl'] ?? '').toString().isNotEmpty)
                  Image.network(match['imageUrl'], height: 100, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                const SizedBox(height: 8),
                Text('ID: ${match['id']}'),
                if ((match['isbn'] ?? '').toString().isNotEmpty) Text('ISBN: ${match['isbn']}'),
                const SizedBox(height: 8),
                Text('Current status: ${match['status']?.toString().toUpperCase() ?? 'UNKNOWN'}'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context, 'borrow');
                },
                child: const Text('Borrow'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context, 'return');
                },
                child: const Text('Return'),
              ),
            ],
          ),
        ).then((choice) {
          if (choice == 'borrow') {
            _processTransaction(match, true);
          } else if (choice == 'return') {
            _processTransaction(match, false);
          }
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No matching book found for scanned QR.')));
      }
    }
  }

  Map<String, dynamic>? _findBookByCode(String code) {
    for (final b in books) {
      final id = (b['id'] ?? '').toString();
      final isbn = (b['isbn'] ?? '').toString();
      final qrData = (b['qrData'] ?? '').toString();
      final qrCodeUrl = (b['qrCodeUrl'] ?? '').toString();

      if (id.isNotEmpty && (id == code || id.contains(code) || code.contains(id))) return b;
      if (isbn.isNotEmpty && (isbn == code || isbn.contains(code) || code.contains(isbn))) return b;
      if (qrData.isNotEmpty && (qrData == code || qrData.contains(code) || code.contains(qrData))) return b;
      if (qrCodeUrl.isNotEmpty) {
        final uri = Uri.tryParse(qrCodeUrl);
        final dataParam = uri?.queryParameters['data'] ?? '';
        if (dataParam.isNotEmpty && (dataParam == code || dataParam.contains(code) || code.contains(dataParam))) return b;
        if (qrCodeUrl.contains(code) || code.contains(qrCodeUrl)) return b;
      }
    }
    return null;
  }

  void _processTransaction(Map<String, dynamic> book, bool borrow) {
    setState(() {
      book['status'] = borrow ? 'borrowed' : 'available';
      // also update local list
      final idx = books.indexWhere((b) => b['id'] == book['id']);
      if (idx != -1) books[idx] = book;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(borrow ? "Borrowed '${book['title']}'" : "Returned '${book['title']}'")),
    );
  }

  void _handleAction() {
    if (selectedBook == null || selectedUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select both user and book.")));
      return;
    }
    final isBorrowing = (selectedBook!['status'] ?? '').toString().toLowerCase() != 'borrowed';
    _processTransaction(selectedBook!, isBorrowing);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Return / Borrow"),
        backgroundColor: const Color.fromARGB(255, 241, 241, 241),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: isLoading ? null : _openQrScanner,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchRemoteData,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Select User:", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButton<Map<String, dynamic>>(
                    value: selectedUser,
                    hint: const Text("Choose user"),
                    isExpanded: true,
                    onChanged: (v) => setState(() => selectedUser = v),
                    items: users.map((u) {
                      return DropdownMenuItem(value: u, child: Text(u['name'] ?? u['email'] ?? 'User'));
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text("Select Book:", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButton<Map<String, dynamic>>(
                    value: selectedBook,
                    hint: const Text("Choose book"),
                    isExpanded: true,
                    onChanged: (v) => setState(() => selectedBook = v),
                    items: books.map((b) {
                      return DropdownMenuItem(
                        value: b,
                        child: Text("${b['title']} (${(b['status'] ?? '').toString().toUpperCase()})"),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: _handleAction,
                      icon: const Icon(Icons.check),
                      label: const Text("Apply"),
                    ),
                  ),
                  if (scannedCode != null) ...[
                    const SizedBox(height: 16),
                    Text("Last scanned: $scannedCode", style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ],
              ),
      ),
    );
  }
}

class QrScannerPage extends StatefulWidget {
  const QrScannerPage({super.key});

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage> {
  final MobileScannerController _controller = MobileScannerController();
  bool _hasScanned = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) async {
    // defensive: barcode list may be empty on some platforms / frames
    if (capture.barcodes.isEmpty) return;

    final barcode = capture.barcodes.first;
    final String? code = barcode.rawValue;

    if (code == null) return;
    if (_hasScanned) return;

    _hasScanned = true;

    try {
      // stop camera first to avoid "already playing" / double navigation issues on web
      await _controller.stop();
    } catch (_) {}

    // return scanned code to caller
    if (mounted) Navigator.pop(context, code);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan QR Code")),
      body: MobileScanner(
        controller: _controller,
        // optional tuning:
        // detectionSpeed: DetectionSpeed.noDuplicates,
        // facing: CameraFacing.back,
        onDetect: _onDetect,
      ),
    );
  }
}
