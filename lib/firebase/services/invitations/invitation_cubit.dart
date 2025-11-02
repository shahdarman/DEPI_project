import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../firestore_service.dart';
import 'invitation_state.dart';

class InvitationCubit extends Cubit<InvitationState> {
  InvitationCubit() : super(InvitationInitial());

  final FirestoreService _firestoreService = FirestoreService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  void fetchPendingInvitations() {
    final userEmail = _auth.currentUser?.email;

    if (userEmail == null) {
      emit(InvitationError('You are not signed in'));
      return;
    }

    emit(InvitationLoading());

    _firestoreService.streamPendingInvitations(userEmail).listen(
          (invitations) {
        emit(InvitationLoaded(invitations));
      },
      onError: (error) {
        print('Error in fetchPendingInvitations: $error');
        emit(InvitationError(error.toString()));
      },
    );
  }

  /// إرسال دعوة
  Future<void> sendInvitation(String receiverEmail) async {
    try {

      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw Exception('You are not signed in');
      }

      if (currentUser.email == receiverEmail) {
        throw Exception('You cannot invite yourself!');
      }

      print('Sending invitation to: $receiverEmail');

      await _firestoreService.sendInvitation(
        senderId: currentUser.uid,
        senderEmail: currentUser.email!,
        receiverEmail: receiverEmail,
      );

      print('Invitation sent successfully');

      emit(InvitationSent());

      await Future.delayed(const Duration(milliseconds: 500));
      fetchPendingInvitations();

    } catch (e) {
      print('Error in sendInvitation: $e');

      emit(InvitationError(e.toString()));

    }
  }

  Future<void> acceptInvitation(String invitationId) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) throw Exception('You are not signed in');

      print('Accepting invitation: $invitationId');
      await _firestoreService.acceptInvitation(invitationId, userId);

      print('Invitation accepted successfully');
      fetchPendingInvitations();
    } catch (e) {
      print('Error in acceptInvitation: $e');
      emit(InvitationError(e.toString()));
    }
  }

  Future<void> rejectInvitation(String invitationId) async {
    try {
      print('Rejecting invitation: $invitationId');
      await _firestoreService.rejectInvitation(invitationId);

      print('Invitation rejected successfully');
      fetchPendingInvitations();
    } catch (e) {
      print('Error in rejectInvitation: $e');
      emit(InvitationError(e.toString()));
    }
  }
}