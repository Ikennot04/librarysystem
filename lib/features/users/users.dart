import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'usercontroller.dart';
import 'usermodel.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final controller = UserController();
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      await controller.fetchUsers();
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showAddUserDialog() {
    final nameCtl = TextEditingController();
    final emailCtl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add User'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtl, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: emailCtl, decoration: const InputDecoration(labelText: 'Email')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (nameCtl.text.isEmpty || emailCtl.text.isEmpty) return;

              setState(() {
                controller.addUser(nameCtl.text, emailCtl.text);
              });

              Navigator.of(context).pop();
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

  void _showEditUserDialog(String id, String currentName, String currentEmail) {
    final nameCtl = TextEditingController(text: currentName);
    final emailCtl = TextEditingController(text: currentEmail);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit User'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtl, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: emailCtl, decoration: const InputDecoration(labelText: 'Email')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                controller.editUser(id, nameCtl.text, emailCtl.text);
              });
              Navigator.of(context).pop();
            },
            child: const Text('Save'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showQrDialog(String data) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('User QR Code'),
        content: QrImageView(
          data: data,
          version: QrVersions.auto,
          size: 200.0,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Library Members'), actions: [
        IconButton(onPressed: _loadUsers, icon: const Icon(Icons.refresh))
      ]),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : (errorMessage != null)
                ? Center(child: Text(errorMessage!))
                : Column(
                    children: [
                      ElevatedButton.icon(
                        onPressed: _showAddUserDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('Add User'),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 255, 253, 253)),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: controller.users.isEmpty
                            ? const Center(child: Text('No users found'))
                            : ListView.builder(
                                itemCount: controller.users.length,
                                itemBuilder: (context, index) {
                                  final user = controller.users[index];
                                  return Card(
                                    margin: const EdgeInsets.symmetric(vertical: 8),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(user.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              const Icon(Icons.email, size: 16),
                                              const SizedBox(width: 6),
                                              Text(user.email),
                                            ],
                                          ),
                                          Row(
                                            children: [
                                              const Icon(Icons.calendar_today, size: 16),
                                              const SizedBox(width: 6),
                                              Text('Member since: ${user.memberSince}'),
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              ElevatedButton.icon(
                                                onPressed: () => _showEditUserDialog(user.id, user.name, user.email),
                                                icon: const Icon(Icons.edit, size: 16),
                                                label: const Text('Edit'),
                                                style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 233, 236, 238)),
                                              ),
                                              Row(
                                                children: [
                                                  IconButton(
                                                    icon: const Icon(Icons.qr_code),
                                                    onPressed: () => _showQrDialog(user.qrData),
                                                  ),
                                                  IconButton(
                                                    icon: const Icon(Icons.delete),
                                                    onPressed: () {
                                                      setState(() {
                                                        controller.deleteUser(user.id);
                                                      });
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
      ),
    );
  }
}
