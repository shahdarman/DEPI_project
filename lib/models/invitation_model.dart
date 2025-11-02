import 'package:cloud_firestore/cloud_firestore.dart';

class InvitationModel {
  final String id;
  final String senderId;
  final String senderEmail;
  final String receiverEmail;
  final String listId;
  final String status;
  final Timestamp createdAt;

  InvitationModel({
    required this.id,
    required this.senderId,
    required this.senderEmail,
    required this.receiverEmail,
    required this.listId,
    required this.status,
    required this.createdAt,
  });

  factory InvitationModel.fromMap(Map<String, dynamic> map, String documentId) {
    return InvitationModel(
      id: documentId,
      senderId: map['senderId'] ?? '',
      senderEmail: map['senderEmail'] ?? '',
      receiverEmail: map['receiverEmail'] ?? '',
      listId: map['listId'] ?? '',
      status: map['status'] ?? 'pending',
      createdAt: map['createdAt'] as Timestamp? ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderEmail': senderEmail,
      'receiverEmail': receiverEmail,
      'listId': listId,
      'status': status,
      'createdAt': createdAt,
    };
  }

  InvitationModel copyWith({
    String? id,
    String? senderId,
    String? senderEmail,
    String? receiverEmail,
    String? listId,
    String? status,
    Timestamp? createdAt,
  }) {
    return InvitationModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      senderEmail: senderEmail ?? this.senderEmail,
      receiverEmail: receiverEmail ?? this.receiverEmail,
      listId: listId ?? this.listId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}