import 'package:collaboration_list/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../firebase/services/auth_cubit.dart';
import '../../../firebase/services/auth_state.dart';
import '../../../utils/app_color.dart';
import '../../../utils/navigation/navigation.dart';
import '../../../utils/validator/app_validator.dart';
import '../../../utils/widgets/custom_text.dart';
import '../../../utils/widgets/custom_text_button.dart';
import '../../../utils/widgets/custom_text_field.dart';
import '../../login/screens/login_screen.dart';

class ResetForm extends StatelessWidget {
  ResetForm({super.key});

  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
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
          context.read<AuthCubit>().emit(AuthInitial());
        }

        if (state is AuthSuccess) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Password updated successfully"),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );

          await Future.delayed(const Duration(seconds: 1));

          if (context.mounted) {
            PushNavigation().navigation(
              context: context,
              screen: LoginScreen(),
            );
          }

          context.read<AuthCubit>().emit(AuthInitial());
        }
      },
      builder: (context, state) {
        return Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Center(
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      Text(
                        AppStrings.resetPassword,
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: AppColor.textColor,
                        ),
                      ),
                      const SizedBox(height: 50),
                      CustomTextField(
                        hideInput: true,
                        controller: _passwordController,
                        hintText: AppStrings.password,
                        keyBoardType: TextInputType.visiblePassword,
                        prefixIcon: Icons.lock_rounded,
                        validator: (input) {
                          return AppValidator.validate(
                            input: input!,
                            type: ValidationType.password,
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      CustomTextField(
                        hideInput: true,
                        controller: _confirmPasswordController,
                        hintText: AppStrings.confirmpassword,
                        keyBoardType: TextInputType.visiblePassword,
                        prefixIcon: Icons.lock_rounded,
                        validator: (value) {
                          return AppValidator.validate(
                            input: value!,
                            type: ValidationType.confirmpassword,
                            otherValue: _passwordController.text,
                          );
                        },
                      ),
                      const SizedBox(height: 30),
                      CustomButton(
                        width: 300,
                        height: 50,
                        buttonText:
                        state is AuthLoading ? "Loading..." : AppStrings.resetText,
                        onTap: () {
                          if (_formKey.currentState!.validate()) {
                            context.read<AuthCubit>().updatePassword(
                              _passwordController.text.trim(),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
