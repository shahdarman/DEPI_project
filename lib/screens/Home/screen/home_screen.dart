import 'package:collaboration_list/firebase/services/auth_cubit.dart';
import 'package:collaboration_list/screens/Invitation/screen/invitation_screen.dart';
import 'package:collaboration_list/screens/Profile/screen/profile_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../firebase/services/auth_state.dart';
import '../../../firebase/services/invitations/invitation_cubit.dart';
import '../../../utils/app_color.dart';
import '../../../utils/widgets/custom_text_button.dart';
import '../../list/screen/list_screen.dart';
import '../widgets/categories_widget.dart';
import '../widgets/offers_widget.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/shared_family_cart_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomePage(onProfileTap: profileScreenIndex),
      BlocProvider(
        create: (context) => InvitationCubit()..fetchPendingInvitations(),
        child: const InvitationScreen(),
      ),
      const ListScreen(),
      const ProfileScreen(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
  void profileScreenIndex(){
    setState(() {
      _selectedIndex = 3;
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: SafeArea(child: _pages[_selectedIndex]),
      bottomNavigationBar: Container(
        height: 70,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavIcon(Icons.other_houses_outlined, 0),
              _buildNavIcon(CupertinoIcons.group, 1),
              _buildNavIcon(CupertinoIcons.cart, 2),
              _buildNavIcon(CupertinoIcons.person, 3),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildNavIcon(IconData icon, int index) {
    final bool isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        width: isSelected ? 60 : 50,
        height: isSelected ? 60 : 50,
        decoration: BoxDecoration(
          color: isSelected ? AppColor.maincolor : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: isSelected ? 28 : 22,
          color: isSelected ? AppColor.whiteColor : AppColor.blackColor,
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  final VoidCallback onProfileTap;
  const HomePage({super.key, required this.onProfileTap});

  void _showFeatureDialog(BuildContext context) {
    final messages = [
      "More categories and offers will be available soon!",
      "We're working on expanding your shopping experience.",
      "Stay tuned! New features are on the way.",
      "Soon you'll be able to explore more curated lists.",
    ];
    final message = (messages..shuffle()).first;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Coming Soon"),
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
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        String username = "Username";
        if (state is AuthSuccess && state.userData != null) {
          username = state.userData!['username'] ?? "Username";
        }

        return Scaffold(
          backgroundColor: AppColor.maincolor.withOpacity(0.05),
          endDrawer: Drawer(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  SizedBox(height: 40),
                  Text(
                    "Notifications",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 20),
                  Text(
                    "Notification features are coming soon! You'll be able to receive alerts when your family updates the shopping list.",
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
          appBar: AppBar(
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: AppColor.maincolor,
                child: IconButton(
                  onPressed: onProfileTap,
                  icon: const Icon(Icons.person, color: Colors.white),
                ),
              ),
            ),
            title: Text(
              username,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColor.blackColor,
              ),
            ),
            actions: [
              Builder(
                builder: (context) => IconButton(
                  onPressed: () => Scaffold.of(context).openEndDrawer(),
                  icon: Icon(
                    Icons.notifications_none,
                    size: 28,
                    color: AppColor.blackColor.withOpacity(0.7),
                  ),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 25, 24, 0),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SearchBarWidget(),
                    const SizedBox(height: 10),
                    const CategoriesWidget(),
                    const SizedBox(height: 10),
                    const OffersWidget(),
                    const SizedBox(height: 10),
                    const SharedFamilyCartWidget(),
                    const SizedBox(height: 15),
                    CustomButton(
                      onTap: () => _showFeatureDialog(context),
                      buttonText: "See All",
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
