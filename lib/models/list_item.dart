import 'package:cloud_firestore/cloud_firestore.dart';

class ListItem {
  final String id;
  final String listId;
  final String title;
  final int quantity;
  final bool completed;
  final Timestamp createdAt;
  final Timestamp? updatedAt;

  ListItem({
    required this.id,
    required this.listId,
    required this.title,
    this.quantity = 1,
    required this.completed,
    required this.createdAt,
    this.updatedAt,
  });

  factory ListItem.fromMap(Map<String, dynamic> map, String documentId) {
    return ListItem(
      id: documentId,
      listId: map['listId'] as String,
      title: map['title'] as String,
      quantity: map['quantity'] as int? ?? 1,
      completed: map['completed'] as bool? ?? false,
      createdAt: map['createdAt'] as Timestamp? ?? Timestamp.now(),
      updatedAt: map['updatedAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'listId': listId,
      'title': title,
      'quantity': quantity,
      'completed': completed,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  ListItem copyWith({
    String? id,
    String? listId,
    String? title,
    int? quantity,
    bool? completed,
    Timestamp? createdAt,
    Timestamp? updatedAt,
  }) {
    return ListItem(
      id: id ?? this.id,
      listId: listId ?? this.listId,
      title: title ?? this.title,
      quantity: quantity ?? this.quantity,
      completed: completed ?? this.completed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}