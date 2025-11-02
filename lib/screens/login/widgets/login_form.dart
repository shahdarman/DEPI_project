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
import '../../reset_password/screen/reset_screen.dart';
import '../../sign_up/screen/signup_screen.dart';
import '../../Home/screen/home_screen.dart';

class LoginForm extends StatelessWidget {
  LoginForm({super.key});

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
      current is AuthFailure || current is AuthSuccess,
      listener: (context, state) async {
        if (state is AuthFailure) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        }

        if (state is AuthSuccess) {

          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Login Successfully"),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 1),
            ),
          );

          await Future.delayed(const Duration(seconds: 1));

          if (context.mounted) {

            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const HomeScreen()),
                  (route) => false,
            );
          }
        }
      },
      child: _buildLoginForm(context),
    );
  }

  Widget _buildLoginForm(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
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
                      AppStrings.signin,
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
                        AppStrings.subtitlesignin,
                        style: const TextStyle(
                          color: AppColor.textColor,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 60),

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
                    const SizedBox(height: 30),

                    CustomTextField(
                      hideInput: true,
                      prefixIcon: Icons.lock_rounded,
                      controller: _passwordController,
                      hintText: AppStrings.password,
                      keyBoardType: TextInputType.visiblePassword,
                      validator: (input) {
                        return AppValidator.validate(
                          input: input!,
                          type: ValidationType.password,
                        );
                      },
                    ),
                    const SizedBox(height: 10),

                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          PushNavigation().navigation(
                            context: context,
                            screen: const ResetScreen(),
                          );
                        },
                        child: Text(
                          AppStrings.forgetpassword,
                          style: const TextStyle(color: AppColor.textColor),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    CustomButton(
                      width: 295,
                      height: 50,
                      onTap: () {
                        if (_formKey.currentState!.validate()) {
                          context.read<AuthCubit>().login(
                            _emailController.text.trim(),
                            _passwordController.text.trim(),
                          );
                        }
                      },
                      buttonText: state is AuthLoading
                          ? "Loading..."
                          : AppStrings.signin,
                    ),

                    const SizedBox(height: 10),
                    AppText(
                      text: AppStrings.donthaveaccount,
                      boldText: AppStrings.signup,
                      onTap: () {
                        PushNavigation().navigation(
                          context: context,
                          screen: const SignupScreen(),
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
