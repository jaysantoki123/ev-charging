import 'package:flutter/material.dart';
import '../theme/kinetic_design_system.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KineticColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: KineticColors.brandGreen),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'VoltNetwork',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 22.0,
            fontWeight: FontWeight.w800,
            color: KineticColors.brandGreen,
            letterSpacing: -0.3,
          ),
        ),
        centerTitle: false,
        titleSpacing: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24.0),
              
              // Title
              const Text(
                'Reset Password',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 28.0,
                  fontWeight: FontWeight.w800,
                  color: KineticColors.onSurface,
                  letterSpacing: -0.5,
                ),
              ),
              
              const SizedBox(height: 8.0),
              
              // Subtitle
              const Text(
                'Create a new, strong password for your account.',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15.0,
                  color: KineticColors.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              
              const SizedBox(height: 32.0),
              
              // New Password Label
              const Text(
                'NEW PASSWORD',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.0,
                  fontWeight: FontWeight.w700,
                  color: KineticColors.onSurfaceVariant,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8.0),
              
              // New Password Input
              TextFormField(
                controller: _newPasswordController,
                obscureText: _obscureNewPassword,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.0,
                  color: KineticColors.onSurface,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: '••••••••',
                  hintStyle: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 20.0,
                    color: KineticColors.outline,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 16.0,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: const BorderSide(
                      color: KineticColors.surfaceVariant,
                      width: 1.0,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: const BorderSide(
                      color: KineticColors.primary,
                      width: 1.5,
                    ),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureNewPassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: KineticColors.onSurfaceVariant,
                      size: 20.0,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureNewPassword = !_obscureNewPassword;
                      });
                    },
                  ),
                ),
              ),
              
              const SizedBox(height: 16.0),
              
              // Strength bar
              Container(
                height: 4.0,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: KineticColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(2.0),
                ),
              ),
              
              const SizedBox(height: 16.0),
              
              // Rules
              Row(
                children: [
                  const Icon(
                    Icons.radio_button_unchecked,
                    size: 18,
                    color: KineticColors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8.0),
                  const Text(
                    'At least 8 characters',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14.0,
                      color: KineticColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8.0),
              Row(
                children: [
                  const Icon(
                    Icons.radio_button_unchecked,
                    size: 18,
                    color: KineticColors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8.0),
                  const Text(
                    'Mixed letters, numbers & symbols',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14.0,
                      color: KineticColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24.0),
              
              // Confirm Password Label
              const Text(
                'CONFIRM NEW PASSWORD',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.0,
                  fontWeight: FontWeight.w700,
                  color: KineticColors.onSurfaceVariant,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8.0),
              
              // Confirm Password Input
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: _obscureConfirmPassword,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.0,
                  color: KineticColors.onSurface,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: '••••••••',
                  hintStyle: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 20.0,
                    color: KineticColors.outline,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 16.0,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: const BorderSide(
                      color: KineticColors.surfaceVariant,
                      width: 1.0,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: const BorderSide(
                      color: KineticColors.primary,
                      width: 1.5,
                    ),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: KineticColors.onSurfaceVariant,
                      size: 20.0,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureConfirmPassword = !_obscureConfirmPassword;
                      });
                    },
                  ),
                ),
              ),
              
              const SizedBox(height: 32.0),
              
              // Update Button
              SizedBox(
                width: double.infinity,
                height: 54.0,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F172A), // Very dark blue/black matching the image
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Update Password',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16.0,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 32.0),
              
              // Security Tip Card
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: KineticColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      color: KineticColors.primaryContainer,
                      size: 20,
                    ),
                    const SizedBox(width: 12.0),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Security Tip',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14.0,
                              fontWeight: FontWeight.w600,
                              color: KineticColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4.0),
                          const Text(
                            'Using a unique password for each account keeps your EV fleet and data safe.',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14.0,
                              fontWeight: FontWeight.w400,
                              color: KineticColors.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32.0),
            ],
          ),
        ),
      ),
    );
  }
}
