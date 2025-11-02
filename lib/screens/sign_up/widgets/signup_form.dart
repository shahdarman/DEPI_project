import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../firebase/services/auth_cubit.dart';
import '../../../firebase/services/auth_state.dart';
import '../../../utils/app_color.dart';
import '../../../utils/app_strings.dart';
import '../../../utils/navigation/navigation.dart';
import '../../../utils/validator/app_validator.dart';
import '../../../utils/widgets/custom_text.dart';
import '../../../utils/widgets/custom_text_button.dart';
import '../../../utils/widgets/custom_text_field.dart';
import '../../login/screens/login_screen.dart';

class SignupForm extends StatelessWidget {
  SignupForm({super.key});

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmpasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) async {
        if (state is AuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
        if (state is SignupSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Signup Successful! You can now login."),
              backgroundColor: Colors.green,
            ),
          );

          await Future.delayed(const Duration(seconds: 1));

          if (context.mounted) {
            PushNavigation().navigation(
              context: context,
              screen: const LoginScreen(),
            );
          }
        }
      },
      builder: (context, state) {
        return Align(
          alignment: Alignment.center,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Text(
                      AppStrings.signup,
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: AppColor.textColor,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 70),
                      child: Text(
                        AppStrings.subtitlesignup,
                        style: const TextStyle(
                          color: AppColor.textColor,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Username
                    CustomTextField(
                      controller: _usernameController,
                      prefixIcon: Icons.person,
                      hintText: AppStrings.username,
                      keyBoardType: TextInputType.name,
                      validator: (input) {
                        return AppValidator.validate(
                          input: input!,
                          type: ValidationType.fullname,
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // Email
                    CustomTextField(
                      controller: _emailController,
                      prefixIcon: Icons.email_rounded,
                      hintText: AppStrings.email,
                      keyBoardType: TextInputType.emailAddress,
                      validator: (input) {
                        return AppValidator.validate(
                          input: input!,
                          type: ValidationType.email,
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // Password
                    CustomTextField(
                      hideInput: true,
                      controller: _passwordController,
                      prefixIcon: Icons.lock_rounded,
                      hintText: AppStrings.password,
                      keyBoardType: TextInputType.visiblePassword,
                      validator: (input) {
                        return AppValidator.validate(
                          input: input!,
                          type: ValidationType.password,
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // Confirm Password
                    CustomTextField(
                      hideInput: true,
                      controller: _confirmpasswordController,
                      prefixIcon: Icons.lock_outline,
                      hintText: AppStrings.confirmpassword,
                      keyBoardType: TextInputType.visiblePassword,
                      validator: (input) {
                        return AppValidator.validate(
                          input: input!,
                          type: ValidationType.confirmpassword,
                          otherValue: _passwordController.text,
                        );
                      },
                    ),
                    const SizedBox(height: 30),

                    // Sign Up Button
                    CustomButton(
                      width: 295,
                      height: 50,
                      onTap: () {
                        if (_formKey.currentState!.validate()) {
                          context.read<AuthCubit>().signup(
                            _emailController.text.trim(),
                            _passwordController.text.trim(),
                            _usernameController.text.trim(),
                          );
                        }
                      },
                      buttonText: state is AuthLoading
                          ? "Loading..."
                          : AppStrings.signup,
                    ),

                    const SizedBox(height: 10),
                    AppText(
                      text: AppStrings.alreadyhaveaccount,
                      boldText: AppStrings.signin,
                      onTap: () {
                        PushNavigation().navigation(
                          context: context,
                          screen: const LoginScreen(),
                        );
                      },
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
