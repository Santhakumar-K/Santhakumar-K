import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../navigation/app_router.dart';
import '../theme/app_colors.dart';
import '../widgets/animated_primary_button.dart';
import '../widgets/lablink_logo.dart';
import '../widgets/loading/animated_dots.dart';
import '../widgets/toast/lablink_toast.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController(text: 'researcher@lablink.io');
  final _passwordController = TextEditingController();
  bool _isSubmitting = false;
  bool _rememberDevice = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    await Future<void>.delayed(const Duration(milliseconds: 1300));

    if (!mounted) return;
    LabLinkToast.show(context, message: 'Welcome back to LabLink');
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    Navigator.of(context).pushReplacementNamed(AppRouter.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: SizedBox(
          height: 64,
          child: Hero(
            tag: 'lablink-logo',
            child: LabLinkLogo(
              size: 72,
              showTitle: false,
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF010817), Color(0xFF031B3B)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lab-grade security meets elegant onboarding.',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                )
                    .animate()
                    .fadeIn(duration: 600.ms)
                    .slideY(begin: 0.3, end: 0, curve: Curves.easeOutCubic),
                const SizedBox(height: 8),
                Text(
                  'Sign in to orchestrate experiments, devices, and insights across your LabLink network.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white70,
                      ),
                ).animate(delay: 120.ms).fadeIn(duration: 500.ms),
                const SizedBox(height: 24),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutCubic,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 35,
                        offset: Offset(0, 20),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Work email',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Passphrase',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Remember secure session'),
                        value: _rememberDevice,
                        onChanged: (value) {
                          setState(() => _rememberDevice = value);
                        },
                        activeColor: AppColors.teal,
                      ),
                      const SizedBox(height: 12),
                      AnimatedPrimaryButton(
                        label: 'Enter LabLink',
                        icon: Icons.arrow_forward,
                        isLoading: _isSubmitting,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 12),
                      if (_isSubmitting)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            AnimatedDots(),
                            SizedBox(width: 12),
                            Text('Verifying encrypted session...'),
                          ],
                        ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: 500.ms)
                    .slideY(begin: 0.2, end: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
