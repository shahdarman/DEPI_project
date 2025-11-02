import 'package:collaboration_list/firebase/services/auth_cubit.dart';
import 'package:collaboration_list/screens/login/screens/login_screen.dart';
import 'package:collaboration_list/utils/widgets/custom_profile_button.dart';
import 'package:collaboration_list/utils/widgets/custom_text_button.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../firebase/services/auth_state.dart';
import '../../../utils/app_color.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}
void showFeatureDialog(BuildContext context, String title, String message) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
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

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        String username = "Username";
        if (state is AuthSuccess && state.userData != null) {
          username = state.userData!['username']??"Username";
        }
        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 25),
                    const Text(
                      "Profile",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: 130,
                      height: 130,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            AppColor.maincolor,
                            AppColor.maincolor.withOpacity(0.7),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColor.maincolor.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 70,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      username,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 25),
                    CustomProfileButton(
                      icon: Icons.notifications,
                      buttonText: "Notifications",
                      backgroundColor: Color(0xffbfffea),
                      onTap: () {
                        showFeatureDialog(
                          context,
                          "Notifications",
                          "Stay updated with real-time alerts when someone adds or modifies items in your shared shopping list. This feature is coming soon!",
                        );
                      },
                    ),
                    CustomProfileButton(
                      icon: Icons.palette_outlined,
                      buttonText: "Appearance",
                      backgroundColor: Color(0xffcfc5fd),
                      onTap: () {
                        showFeatureDialog(
                          context,
                          "Appearance",
                          "Customize your app with light and dark themes to suit your style. Theme switching will be available in future updates.",
                        );
                      },

                    ),
                    CustomProfileButton(
                      icon: Icons.language,
                      buttonText: "Language",
                      backgroundColor: Color(0xffddf270),
                      onTap: () {
                        showFeatureDialog(
                          context,
                          "Language",
                          "Support for multiple languages is on the way! Soon you'll be able to use the app in your preferred language.",
                        );
                      },

                    ),
                    CustomProfileButton(
                      icon: Icons.question_mark_outlined,
                      buttonText: "Help",
                      backgroundColor: Color(0xffdec5fd),
                      onTap: () {
                        showFeatureDialog(
                          context,
                          "Help",
                          "Need assistance? A help center with FAQs and tutorials will be added soon to guide you through every feature.",
                        );
                      },

                    ),
                    CustomProfileButton(
                      icon: CupertinoIcons.exclamationmark,
                      buttonText: "About",
                      backgroundColor: Colors.pinkAccent.withOpacity(0.15),
                      onTap: () {
                        showFeatureDialog(
                          context,
                          "About",
                          "This app is designed to make collaborative shopping simple and fun. More features are coming to enhance your experience!",
                        );
                      },

                    ),
                    CustomButton(
                      buttonColor: Colors.red.shade600,
                      textColor: AppColor.whiteColor,
                      onTap: () async {
                        await BlocProvider.of<AuthCubit>(context).logout();
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                        );
                      },
                      buttonText: "Log Out",
                      width: double.infinity,
                      height: 50,
                      fontWeight: FontWeight.bold,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
