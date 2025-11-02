import '../../../models/invitation_model.dart';

abstract class InvitationState {}

class InvitationInitial extends InvitationState {}

class InvitationLoading extends InvitationState {}

class InvitationLoaded extends InvitationState {
  final List<InvitationModel> invitations;
  InvitationLoaded(this.invitations);
}

class InvitationSent extends InvitationState {}

class InvitationError extends InvitationState {
  final String message;
  InvitationError(this.message);
}