
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Color primary = const Color(0xFF6750A4);
  final Color background = const Color(0xFFF8F7FC);

  final TextEditingController searchController =
      TextEditingController();

  List<Map<String, dynamic>> contacts = [];

  String searchQuery = '';
  bool showFavoritesOnly = false;
  bool isLoading = true;

  User? get currentUser => FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    loadContacts();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadContacts() async {
    setState(() => isLoading = true);

    try {
      final result = await ApiService.getContacts();

      if (!mounted) return;

      setState(() {
        contacts = result
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading contacts: $e')),
      );
    }
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
  }

  Future<void> showContactDialog({
    String? documentId,
    Map<String, dynamic>? contact,
  }) async {
    final nameController = TextEditingController(
      text: contact?['nom'] ?? '',
    );

    final phoneController = TextEditingController(
      text: contact?['telephone'] ?? '',
    );

    final emailController = TextEditingController(
      text: contact?['email'] ?? '',
    );

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(
            documentId == null ? 'Add New Contact' : 'Edit Contact',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _dialogField(
                    nameController,
                    'Full Name',
                    Icons.person_outline,
                  ),
                  const SizedBox(height: 14),
                  _dialogField(
                    phoneController,
                    'Phone Number',
                    Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      final phone = value?.trim() ?? '';
                      if (phone.isEmpty) {
                        return 'This field is required';
                      }
                      if (!RegExp(r'^[0-9]{8}$').hasMatch(phone)) {
                        return 'Enter a valid 8-digit phone number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  _dialogField(
                    emailController,
                    'Email Address',
                    Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    requiredField: false,
                    validator: (value) {
                      final email = value?.trim() ?? '';
                      if (email.isEmpty) return null;
                      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                          .hasMatch(email)) {
                        return 'Enter a valid email address';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final data = {
                  'nom': nameController.text.trim(),
                  'prenom': contact?['prenom'] ?? '',
                  'telephone': phoneController.text.trim(),
                  'email': emailController.text.trim(),
                  'adresse': contact?['adresse'] ?? '',
                  'photoUrl': contact?['photoUrl'],
                  'favori': contact?['favori'] ?? false,
                };

                try {
                  if (documentId == null) {
                    await ApiService.createContact(data);
                  } else {
                    await ApiService.updateContact(
                      documentId,
                      data,
                    );
                  }

                  if (!dialogContext.mounted) return;

                  Navigator.pop(dialogContext);
                  await loadContacts();
                } catch (e) {
                  if (!dialogContext.mounted) return;

                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              child: Text(documentId == null ? 'Add Contact' : 'Save'),
            ),
          ],
        );
      },
    );

    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
  }

  Widget _dialogField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
    bool requiredField = true,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: primary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
        ),
      ),
      validator: validator ??
          (value) {
            if (requiredField &&
                (value == null || value.trim().isEmpty)) {
              return 'This field is required';
            }
            return null;
          },
    );
  }

  Future<void> deleteContact(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete contact'),
        content: const Text('Are you sure you want to delete this contact?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await ApiService.deleteContact(id);
      await loadContacts();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete contact: $e')),
      );
    }
  }

  Future<void> toggleFavorite(
    Map<String, dynamic> contact,
  ) async {
    final id = contact['id'].toString();

    final updatedData = {
      'nom': contact['nom'] ?? '',
      'prenom': contact['prenom'] ?? '',
      'telephone': contact['telephone'] ?? '',
      'email': contact['email'] ?? '',
      'adresse': contact['adresse'] ?? '',
      'photoUrl': contact['photoUrl'],
      'favori': !(contact['favori'] == true),
    };

    try {
      await ApiService.updateContact(id, updatedData);
      await loadContacts();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating favorite: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please sign in again.')),
      );
    }

    final filteredContacts = contacts.where((contact) {
      final name = (contact['nom'] ?? '').toString().toLowerCase();
      final phone =
          (contact['telephone'] ?? '').toString().toLowerCase();
      final email =
          (contact['email'] ?? '').toString().toLowerCase();

      final matchesSearch =
          name.contains(searchQuery) ||
          phone.contains(searchQuery) ||
          email.contains(searchQuery);

      final isFavorite = contact['favori'] == true;

      return matchesSearch &&
          (!showFavoritesOnly || isFavorite);
    }).toList();

    final favoriteCount =
        contacts.where((c) => c['favori'] == true).length;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        title: Row(
          children: [
            Icon(Icons.contacts_rounded, color: primary, size: 30),
            const SizedBox(width: 10),
            const Text(
              'Contactly',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: loadContacts,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: logout,
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showContactDialog(),
        backgroundColor: primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Contact'),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, ${user.displayName ?? 'User'} 👋',
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Manage your connections in one place.',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 22),

                  Row(
                    children: [
                      Expanded(
                        child: _statCard(
                          'Total Contacts',
                          '${contacts.length}',
                          Icons.people_alt_outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _statCard(
                          'Favorites',
                          '$favoriteCount',
                          Icons.favorite_outline,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  TextField(
                    controller: searchController,
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value.toLowerCase();
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search contacts...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                searchController.clear();
                                setState(() => searchQuery = '');
                              },
                              icon: const Icon(Icons.close),
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'My Contacts',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          setState(() {
                            showFavoritesOnly = !showFavoritesOnly;
                          });
                        },
                        icon: Icon(
                          showFavoritesOnly
                              ? Icons.favorite
                              : Icons.favorite_border,
                          size: 18,
                        ),
                        label: Text(
                          showFavoritesOnly ? 'All' : 'Favorites',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : filteredContacts.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.contact_page_outlined,
                                size: 65,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                contacts.isEmpty
                                    ? 'No contacts yet'
                                    : 'No matching contacts',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                contacts.isEmpty
                                    ? 'Tap Add Contact to get started.'
                                    : 'Try another search.',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(
                            20, 0, 20, 90,
                          ),
                          itemCount: filteredContacts.length,
                          itemBuilder: (context, index) {
                            final data = filteredContacts[index];

                            final id = data['id'].toString();
                            final name = data['nom'] ?? 'Unknown';
                            final phone = data['telephone'] ?? '';
                            final email = data['email'] ?? '';
                            final favorite = data['favori'] == true;

                            return Card(
                              color: Colors.white,
                              elevation: 0,
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                                side: BorderSide(
                                  color: Colors.grey.shade200,
                                ),
                              ),
                              child: ListTile(
                                contentPadding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                leading: CircleAvatar(
                                  radius: 25,
                                  backgroundColor:
                                      primary.withValues(alpha: 0.12),
                                  child: Text(
                                    name.toString().isNotEmpty
                                        ? name.toString()[0].toUpperCase()
                                        : '?',
                                    style: TextStyle(
                                      color: primary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 5),
                                    Text('📞 $phone'),
                                    if (email.toString().isNotEmpty)
                                      Text('✉️ $email'),
                                  ],
                                ),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      showContactDialog(
                                        documentId: id,
                                        contact: data,
                                      );
                                    } else if (value == 'delete') {
                                      deleteContact(id);
                                    } else if (value == 'favorite') {
                                      toggleFavorite(data);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    PopupMenuItem(
                                      value: 'favorite',
                                      child: Text(
                                        favorite
                                            ? 'Remove Favorite'
                                            : 'Add Favorite',
                                      ),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Delete'),
                                    ),
                                  ],
                                ),
                                onTap: () => showContactDialog(
                                  documentId: id,
                                  contact: data,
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

  Widget _statCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white70, size: 25),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
