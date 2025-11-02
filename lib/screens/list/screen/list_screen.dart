import 'package:collaboration_list/utils/app_color.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../firebase/services/firestore_service.dart';
import '../../../models/list_item.dart';

class ListScreen extends StatefulWidget {
  const ListScreen({super.key});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  String? _listId;

  @override
  void initState() {
    super.initState();
    _initializeListId();
  }

  Future<void> _initializeListId() async {
    final user = FirebaseAuth.instance.currentUser!;
    final userDoc =
    await FirebaseFirestore.instance.collection('users').doc(user.uid).get();

    setState(() {
      _listId = userDoc.data()?['listId'] ?? user.uid;
    });
  }

  Future<void> _addItem() async {
    if (_listId == null) return;

    final title = _titleController.text.trim();
    final quantityText = _quantityController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an item name')),
      );
      return;
    }

    final quantity = int.tryParse(quantityText) ?? 1;

    try {
      await _firestoreService.addItem(
        listId: _listId!,
        title: title,
        quantity: quantity,
      );

      _titleController.clear();
      _quantityController.clear();
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Item added successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _deleteItem(String itemId) async {
    if (_listId == null) return;
    try {
      await _firestoreService.deleteItem(_listId!, itemId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Item deleted'),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _toggleComplete(ListItem item) async {
    if (_listId == null) return;
    try {
      await _firestoreService.toggleComplete(
        _listId!,
        item.id,
        !item.completed,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _deleteAllItems() async {
    if (_listId == null) return;
    try {
      final items = await _firestoreService.streamListItems(_listId!).first;
      for (final item in items) {
        await _firestoreService.deleteItem(_listId!, item.id);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All items deleted'),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  void _showAddDialog() {
    _quantityController.text = '1';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Add New Item',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Item Name',
                hintText: 'e.g., Milk, Bread',
                prefixIcon: const Icon(Icons.shopping_cart),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _quantityController,
              decoration: InputDecoration(
                labelText: 'Quantity',
                prefixIcon: const Icon(Icons.numbers),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              _titleController.clear();
              _quantityController.clear();
              Navigator.of(context).pop();
            },
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColor.greyColor),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.maincolor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: _addItem,
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAllDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Delete All Items',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
        ),
        content: const Text(
          'Are you sure you want to delete all items? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: Navigator.of(context).pop,
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              _deleteAllItems();
              Navigator.of(context).pop();
            },
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_listId == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColor.maincolor),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColor.maincolor.withOpacity(0.05),
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: AppColor.whiteColor,
        elevation: 2,
        title: const Text(
          'Shopping List',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColor.blackColor,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _showDeleteAllDialog,
            icon: const Icon(
              Icons.delete_sweep_rounded,
              color: Colors.red,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColor.maincolor,
        onPressed: _showAddDialog,
        icon: const Icon(Icons.add_rounded, color: AppColor.whiteColor),
        label: const Text(
          'Add Item',
          style: TextStyle(color: AppColor.whiteColor),
        ),
      ),
      body: StreamBuilder<List<ListItem>>(
        stream: _firestoreService.streamListItems(_listId!),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColor.maincolor),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 60, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                ],
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 80,
                    color: AppColor.greyColor.withOpacity(.4),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No items yet!',
                    style: TextStyle(
                      fontSize: 18,
                      color: AppColor.greyColor.withOpacity(.6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap the + button to add items',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColor.greyColor.withOpacity(.5),
                    ),
                  ),
                ],
              ),
            );
          }

          final items = snapshot.data!;
          final completedCount = items.where((i) => i.completed).length;

          return Column(
            children: [
              if (items.isNotEmpty)
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColor.whiteColor,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Progress',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.greyColor.withOpacity(.6),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$completedCount / ${items.length} items',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      CircularProgressIndicator(
                        value: items.isEmpty ? 0 : completedCount / items.length,
                        backgroundColor: AppColor.greyColor.withOpacity(.3),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColor.maincolor,
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Dismissible(
                      key: Key(item.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      onDismissed: (_) => _deleteItem(item.id),
                      child: Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: IconButton(
                            icon: Icon(
                              item.completed
                                  ? Icons.check_circle
                                  : Icons.circle_outlined,
                              color: item.completed
                                  ? Colors.green
                                  : AppColor.greyColor,
                              size: 28,
                            ),
                            onPressed: () => _toggleComplete(item),
                          ),
                          title: Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              decoration: item.completed
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: item.completed
                                  ? AppColor.greyColor
                                  : AppColor.blackColor,
                            ),
                          ),
                          subtitle: item.quantity > 1
                              ? Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'Quantity: ${item.quantity}',
                              style: TextStyle(
                                fontSize: 13,
                                color:
                                AppColor.greyColor.withOpacity(.6),
                              ),
                            ),
                          )
                              : null,
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            onPressed: () => _deleteItem(item.id),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
