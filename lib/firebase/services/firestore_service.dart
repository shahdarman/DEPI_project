import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rxdart/rxdart.dart';
import '../../models/invitation_model.dart';
import '../../models/list_item.dart';
import '../../models/shopping_list_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirestoreService _instance = FirestoreService._internal();
  FirestoreService._internal();
  factory FirestoreService() => _instance;

  // إنشاء list جديدة عند التسجيل (doc ID تلقائي)
  Future<ShoppingList> createUserList(String userId, String username) async {
    final now = Timestamp.now();
    final docRef = _db.collection('shopping_lists').doc(userId); // 👈 استخدم uid كمفتاح

    final listData = {
      'ownerId': userId,
      'title': "$username's Shopping List",
      'members': [userId],
      'createdAt': now,
      'updatedAt': null,
    };

    await docRef.set(listData);

    // 👇 احفظ الـ listId في users/{uid}
    await _db.collection('users').doc(userId).set({
      'listId': userId,
    }, SetOptions(merge: true));

    return ShoppingList.fromMap(listData, docRef.id);
  }

  // Stream لقائمة المستخدم بناءً على الـ listId الموجود في users/{uid}
  Stream<ShoppingList?> streamUserList(String userId) {
    final userStream = _db.collection('users').doc(userId).snapshots();

    return userStream.switchMap((userSnap) {
      if (!userSnap.exists || userSnap.data() == null) {
        return Stream.value(null);
      }

      final listId = userSnap.data()!['listId'] as String?;
      if (listId == null) return Stream.value(null);

      return _db.collection('shopping_lists').doc(listId).snapshots().map((listSnap) {
        if (!listSnap.exists) return null;
        return ShoppingList.fromMap(listSnap.data()!, listSnap.id);
      });
    });
  }

  // Stream لجميع القوائم اللي المستخدم عضو فيها
  Stream<List<ShoppingList>> streamAllUserLists(String userId) {
    return _db
        .collection('shopping_lists')
        .where('members', arrayContains: userId)
        .snapshots()
        .map((snap) =>
        snap.docs.map((d) => ShoppingList.fromMap(d.data(), d.id)).toList());
  }

  Future<void> updateListTitle(String listId, String newTitle) async {
    await _db.collection('shopping_lists').doc(listId).update({
      'title': newTitle,
      'updatedAt': Timestamp.now(),
    });
  }

  // دالة عادية لإضافة عنصر عند معرفة listId (تُبقى backward-compatible)
  Future<ListItem> addItem({
    required String listId,
    required String title,
    int quantity = 1,
  }) async {
    final now = Timestamp.now();
    final itemData = {
      'listId': listId,
      'title': title,
      'quantity': quantity,
      'completed': false,
      'createdAt': now,
      'updatedAt': null,
    };

    final docRef = await _db
        .collection('shopping_lists')
        .doc(listId)
        .collection('items')
        .add(itemData);

    final snap = await docRef.get();
    return ListItem.fromMap(snap.data()!, snap.id);
  }

  // مريح: دالة تضيف عنصر للمستخدم مباشرة (تأخذ userId، تجيب listId داخليًا ثم تضيف العنصر)
  Future<ListItem> addItemForUser({
    required String userId,
    required String title,
    int quantity = 1,
  }) async {
    final userDoc = await _db.collection('users').doc(userId).get();
    final listId = userDoc.data()?['listId'] as String?;
    if (listId == null) {
      throw Exception('لم يتم العثور على قائمة للمستخدم.');
    }
    return addItem(listId: listId, title: title, quantity: quantity);
  }

  Stream<List<ListItem>> streamListItems(String listId) {
    return _db
        .collection('shopping_lists')
        .doc(listId)
        .collection('items')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snap) =>
        snap.docs.map((d) => ListItem.fromMap(d.data(), d.id)).toList());
  }

  Future<void> updateItem(String listId, ListItem item) async {
    await _db
        .collection('shopping_lists')
        .doc(listId)
        .collection('items')
        .doc(item.id)
        .update({
      'title': item.title,
      'quantity': item.quantity,
      'completed': item.completed,
      'updatedAt': Timestamp.now(),
    });
  }

  Future<void> deleteItem(String listId, String itemId) async {
    await _db
        .collection('shopping_lists')
        .doc(listId)
        .collection('items')
        .doc(itemId)
        .delete();
  }

  Future<void> toggleComplete(String listId, String itemId, bool value) async {
    await _db
        .collection('shopping_lists')
        .doc(listId)
        .collection('items')
        .doc(itemId)
        .update({
      'completed': value,
      'updatedAt': Timestamp.now(),
    });
  }

  // إرسال الدعوة مع الـ listId الحقيقي للمرسل
  Future<void> sendInvitation({
    required String senderId,
    required String senderEmail,
    required String receiverEmail,
  }) async {
    try {
      final senderDoc = await _db.collection('users').doc(senderId).get();
      final senderListId = senderDoc.data()?['listId'] as String?;
      if (senderListId == null) {
        throw Exception('المُرسل لا يملك قائمة حالية.');
      }

      final receiverQuery = await _db
          .collection('users')
          .where('email', isEqualTo: receiverEmail)
          .limit(1)
          .get();

      if (receiverQuery.docs.isEmpty) {
        throw Exception('المستخدم غير موجود');
      }

      final existingInvite = await _db
          .collection('invitations')
          .where('senderId', isEqualTo: senderId)
          .where('receiverEmail', isEqualTo: receiverEmail)
          .where('status', isEqualTo: 'pending')
          .limit(1)
          .get();

      if (existingInvite.docs.isNotEmpty) {
        throw Exception('يوجد دعوة معلقة بالفعل لهذا المستخدم');
      }

      await _db.collection('invitations').add({
        'senderId': senderId,
        'senderEmail': senderEmail,
        'receiverEmail': receiverEmail,
        'listId': senderListId,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<InvitationModel>> streamPendingInvitations(String userEmail) {
    return _db
        .collection('invitations')
        .where('receiverEmail', isEqualTo: userEmail)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snap) =>
        snap.docs.map((d) => InvitationModel.fromMap(d.data(), d.id)).toList());
  }

  // قبول الدعوة: 1) حدّث users/{userId}.listId  2) أضف العضو للمصفوفة members  3) حدّث الدعوة
  Future<void> acceptInvitation(String invitationId, String userId) async {
    final invitationRef = _db.collection('invitations').doc(invitationId);
    final userRef = _db.collection('users').doc(userId);

    await _db.runTransaction((transaction) async {
      final invitationSnap = await transaction.get(invitationRef);
      if (!invitationSnap.exists) {
        throw Exception('الدعوة غير موجودة');
      }

      final data = invitationSnap.data()!;
      final listId = data['listId'] as String;

      // تحديث listId عند المستخدم الذي قبل
      transaction.update(userRef, {'listId': listId});

      // إضافة المستخدم للمصفوفة members في الـ shopping_lists
      final listRef = _db.collection('shopping_lists').doc(listId);
      transaction.update(listRef, {
        'members': FieldValue.arrayUnion([userId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // تحديث حالة الدعوة
      transaction.update(invitationRef, {
        'status': 'accepted',
        'acceptedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> rejectInvitation(String invitationId) async {
    await _db.collection('invitations').doc(invitationId).update({
      'status': 'rejected',
    });
  }

  Future<void> removeMember(String listId, String memberId) async {
    await _db.collection('shopping_lists').doc(listId).update({
      'members': FieldValue.arrayRemove([memberId]),
      'updatedAt': Timestamp.now(),
    });
  }
}
