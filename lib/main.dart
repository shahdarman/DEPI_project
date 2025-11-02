import 'package:collaboration_list/firebase/services/invitations/invitation_cubit.dart';
import 'package:collaboration_list/onboarding/onboarding.dart';
import 'package:collaboration_list/screens/Home/screen/home_screen.dart';
import 'package:collaboration_list/screens/login/screens/login_screen.dart';
import 'package:collaboration_list/utils/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase/services/auth_cubit.dart';
import 'firebase/services/auth_state.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  var prefs = SharedPreferences.getInstance();
  final bool isOnBoardingShown = await prefs.then(
    (value) => value.getBool('OnBoardingShown') ?? false,
  );
  runApp(MyApp(isOnBoardingShown: isOnBoardingShown));
}

class MyApp extends StatelessWidget {
  final bool isOnBoardingShown;

  const MyApp({super.key, required this.isOnBoardingShown});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()..checkUserStatus()),
        BlocProvider(create: (_) => InvitationCubit()),
      ],
      child: MaterialApp(
        title: 'Collaboration List',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: AppColor.maincolor),
          useMaterial3: true,
        ),
        home: isOnBoardingShown ? const AuthGate() : const Onboarding(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state is AuthLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (state is AuthSuccess) {
          return const HomeScreen();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}
