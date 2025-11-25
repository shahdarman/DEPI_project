import 'package:collaboration_list/utils/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../firebase/services/invitations/invitation_cubit.dart';
import '../../../firebase/services/invitations/invitation_state.dart';

class InvitationScreen extends StatelessWidget {
  const InvitationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUserEmail = FirebaseAuth.instance.currentUser?.email ?? '';

    return Scaffold(
      backgroundColor: AppColor.maincolor.withOpacity(0.05),
      appBar: AppBar(
        title: const Text(
          'Invitations',
          style: TextStyle(
            color: AppColor.blackColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColor.whiteColor,
        elevation: 2,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColor.blackColor),
      ),
      body: BlocBuilder<InvitationCubit, InvitationState>(
        builder: (context, state) {
          if (state is InvitationLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColor.maincolor),
            );
          } else if (state is InvitationLoaded) {
            if (state.invitations.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.inbox, size: 80, color: AppColor.greyColor),
                    SizedBox(height: 16),
                    Text(
                      "No Invitations Found",
                      style: TextStyle(
                        fontSize: 18,
                        color: AppColor.greyColor,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.invitations.length,
              itemBuilder: (context, index) {
                final invite = state.invitations[index];

                return Card(
                  color: AppColor.whiteColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColor.maincolor.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.mail_outline,
                        color: AppColor.maincolor,
                      ),
                    ),
                    title: Text(
                      invite.senderEmail,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        "wants to share their shopping list with you",
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                    trailing: invite.status == 'pending'
                        ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 28,
                          ),
                          onPressed: () {
                            context
                                .read<InvitationCubit>()
                                .acceptInvitation(invite.id);
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.cancel,
                            color: Colors.red,
                            size: 28,
                          ),
                          onPressed: () {
                            context
                                .read<InvitationCubit>()
                                .rejectInvitation(invite.id);
                          },
                        ),
                      ],
                    )
                        : Icon(
                      invite.status == 'accepted'
                          ? Icons.check_circle
                          : Icons.cancel,
                      color: invite.status == 'accepted'
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                );
              },
            );
          } else if (state is InvitationError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 60, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading invitations',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            );
          } else {
            return const Center(child: Text("No Data"));
          }
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColor.maincolor,
        onPressed: () {
          _showInviteDialog(context, currentUserEmail);
        },
        icon: const Icon(Icons.person_add, color: AppColor.whiteColor),
        label: const Text(
          'Invite',
          style: TextStyle(color: AppColor.whiteColor),
        ),
      ),
    );
  }

  void _showInviteDialog(BuildContext parentContext, String currentUserEmail) {
    showDialog(
      context: parentContext,
      barrierDismissible: false,
      builder: (dialogContext) {
        final TextEditingController emailController = TextEditingController();
        bool isLoading = false;
        String? errorMessage;

        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text(
              'Invite Someone',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  enabled: !isLoading,
                  decoration: InputDecoration(
                    hintText: 'Enter email address',
                    prefixIcon: const Icon(Icons.email_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColor.maincolor,
                        width: 2,
                      ),
                    ),
                    errorText: errorMessage,
                    errorMaxLines: 2,
                  ),
                  onChanged: (value) {
                    if (errorMessage != null) {
                      setState(() => errorMessage = null);
                    }
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  'They will be able to view and edit your shopping list',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: isLoading ? null : () => Navigator.pop(dialogContext),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    color: isLoading ? Colors.grey : AppColor.greyColor,
                  ),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.maincolor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: isLoading
                    ? null
                    : () async {
                  final email = emailController.text.trim();

                  if (email.isEmpty) {
                    setState(() => errorMessage = 'Please enter an email');
                    return;
                  }

                  if (email == currentUserEmail) {
                    setState(() => errorMessage = 'Cannot invite yourself');
                    return;
                  }

                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                      .hasMatch(email)) {
                    setState(() => errorMessage = 'Invalid email format');
                    return;
                  }

                  setState(() {
                    isLoading = true;
                    errorMessage = null;
                  });

                  try {
                    await parentContext
                        .read<InvitationCubit>()
                        .sendInvitation(email);

                    await Future.delayed(const Duration(milliseconds: 1000));

                    if (!parentContext.mounted) return;

                    final currentState =
                        parentContext.read<InvitationCubit>().state;

                    print('Current state after send: $currentState');

                    if (currentState is InvitationError) {
                      setState(() {
                        isLoading = false;
                        final msg = currentState.message;

                        if (msg.contains('المستخدم غير موجود') ||
                            msg.contains('not found')) {
                          errorMessage = 'User not found';
                        } else if (msg.contains('يوجد دعوة معلقة') ||
                            msg.contains('already')) {
                          errorMessage = 'Invitation already sent';
                        } else if (msg.contains('لا يمكنك دعوة نفسك')) {
                          errorMessage = 'Cannot invite yourself';
                        } else {
                          errorMessage = msg.replaceAll('Exception:', '').trim();
                        }
                      });
                    } else if (currentState is InvitationSent ||
                        currentState is InvitationLoaded) {
                      // ✅ نجح
                      if (dialogContext.mounted) {
                        Navigator.pop(dialogContext);
                      }

                      if (parentContext.mounted) {
                        ScaffoldMessenger.of(parentContext).showSnackBar(
                          const SnackBar(
                            content: Text('Invitation sent successfully!'),
                            backgroundColor: Colors.green,
                            duration: Duration(seconds: 2),
                          ),
                        );
                      }
                    } else {
                      setState(() {
                        isLoading = false;
                        errorMessage = 'Something went wrong';
                      });
                    }
                  } catch (e) {
                    print('Catch block error: $e'); // Debug
                    setState(() {
                      isLoading = false;
                      final errorText = e.toString();

                      if (errorText.contains('المستخدم غير موجود') ||
                          errorText.contains('not found')) {
                        errorMessage = 'User not found';
                      } else if (errorText.contains('يوجد دعوة معلقة') ||
                          errorText.contains('already')) {
                        errorMessage = 'Invitation already sent';
                      } else {
                        errorMessage = 'Failed to send invitation';
                      }
                    });
                  }
                },
                child: isLoading
                    ? const SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Text('Send Invitation'),
              ),
            ],
          ),
        );
      },
    );
  }
}