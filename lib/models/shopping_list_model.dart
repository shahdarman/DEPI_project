import 'package:cloud_firestore/cloud_firestore.dart';

class ShoppingList {
  final String id;
  final String ownerId;
  final String title;
  final List<String> members;
  final Timestamp createdAt;
  final Timestamp? updatedAt;

  ShoppingList({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.members,
    required this.createdAt,
    this.updatedAt,
  });

  factory ShoppingList.fromMap(Map<String, dynamic> map, String documentId) {
    return ShoppingList(
      id: documentId,
      ownerId: map['ownerId'] as String,
      title: map['title'] as String? ?? 'My Shopping List',
      members: List<String>.from(map['members'] ?? []),
      createdAt: map['createdAt'] as Timestamp? ?? Timestamp.now(),
      updatedAt: map['updatedAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'title': title,
      'members': members,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  ShoppingList copyWith({
    String? id,
    String? ownerId,
    String? title,
    List<String>? members,
    Timestamp? createdAt,
    Timestamp? updatedAt,
  }) {
    return ShoppingList(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      title: title ?? this.title,
      members: members ?? this.members,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}