import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../config/theme/app_colors.dart';
import '../config/theme/app_text_style.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/bloc/auth_event.dart';
import '../features/auth/presentation/bloc/auth_state.dart';
import '../shared/widget/app_button.dart';
import '../shared/widget/brand_mark.dart';
import 'demo_backend.dart';

/// Replaces sign-in, registration and PIN entry in the demo, which never asks
/// for personal data.
class DemoSignInPage extends StatelessWidget {
  const DemoSignInPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Authenticated) context.go('/');
      },
      child: Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(title: const Text('Sign in')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const BrandMark(),
              const SizedBox(height: 32),
              Text(
                'The demo has one sample account. There is no phone number or PIN to enter.',
                style: AppTextStyle.body,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              AppButton(
                text: 'Continue as Demo Traveller',
                variant: AppButtonVariant.action,
                onPressed: () => context
                    .read<AuthBloc>()
                    .add(const LoggedIn(phoneNumber: DemoBackend.demoPhone, password: '')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
