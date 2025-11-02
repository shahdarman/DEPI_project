import 'package:flutter/material.dart';

class CategoriesWidget extends StatelessWidget {
  const CategoriesWidget({super.key});

  void _showFeatureDialog(BuildContext context) {
    final messages = [
      "Soon you'll be able to browse and manage a wider range of shopping categories.",
      "We're working on personalized category suggestions based on your shopping habits.",
      "Category filtering and sorting features are coming soon!",
      "Stay tuned for smarter category organization and sharing options.",
    ];
    final message = (messages..shuffle()).first;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Categories – Coming Soon"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Categories",
              style: TextStyle(fontSize: 20, color: Colors.black),
            ),
            TextButton(
              onPressed: () => _showFeatureDialog(context),
              child: const Text(
                "See All",
                style: TextStyle(fontSize: 20, color: Colors.black),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: const [
                _CategoryChip("Fruits & Vegetables"),
                SizedBox(width: 10),
                _CategoryChip("Bakery"),
                SizedBox(width: 10),
                _CategoryChip("Meat & Poultry"),
                SizedBox(width: 10),
                _CategoryChip("Seafood"),
                SizedBox(width: 10),
                _CategoryChip("Canned Goods"),
                SizedBox(width: 10),
                _CategoryChip("Cleaning Supplies"),
                SizedBox(width: 10),
                _CategoryChip("Dairy & Cheese"),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;

  const _CategoryChip(this.label);

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      backgroundColor: Colors.grey.shade100,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}
