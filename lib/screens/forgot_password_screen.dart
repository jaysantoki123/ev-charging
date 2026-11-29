import 'package:flutter/material.dart';
import '../screens/otp_verification_screen.dart';
import '../services/api_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  bool _isSending = false;

  Future<void> _sendOtp() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your email address.')),
      );
      return;
    }

    setState(() => _isSending = true);
    try {
      final res = await ApiService.sendForgotPasswordOtp(email);
      final otpPreview = '${res['otp_preview'] ?? ''}';
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('OTP sent to $email (Code: $otpPreview)'),
          backgroundColor: _brandGreen,
        ),
      );
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OtpVerificationScreen(
            email: email,
            otpPreview: otpPreview,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  // ── Design tokens (same palette as login / register) ──────────────────────
  static const Color _brandGreen   = Color(0xFF1FA463);
  static const Color _primaryGreen = Color(0xFF2E7D5B);
  static const Color _buttonGreen  = Color(0xFF1A7A52);
  static const Color _textDark     = Color(0xFF1C1C1E);
  static const Color _textMedium   = Color(0xFF5A5A6E);
  static const Color _textLight    = Color(0xFF9E9EA8);
  static const Color _borderColor  = Color(0xFFDDE5DD);
  static const Color _fieldBg      = Color(0xFFFFFFFF);
  static const Color _pageBg       = Color(0xFFF2F7F2);
  static const Color _iconCircle   = Color(0xFFD6EDE3);   // outer ring
  static const Color _iconInner    = Color(0xFFB2DCCC);   // inner circle

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBg,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top bar: back arrow + brand ──────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 20.0, vertical: 16.0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Back button (left-aligned)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Icon(
                        Icons.arrow_back,
                        color: _textDark,
                        size: 22.0,
                      ),
                    ),
                  ),
                  // Brand title (centered)
                  const Text(
                    'VoltNetwork',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 20.0,
                      fontWeight: FontWeight.w800,
                      color: _brandGreen,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ),

            // ── Scrollable body ──────────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28.0),
                child: Column(
                  children: [
                    const SizedBox(height: 28.0),

                    // ── Lock-refresh circular icon ───────────────────────────
                    Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        // Outer faint ring
                        Container(
                          width: 108.0,
                          height: 108.0,
                          decoration: BoxDecoration(
                            color: _iconCircle,
                            shape: BoxShape.circle,
                          ),
                        ),
                        // Inner filled circle
                        Container(
                          width: 76.0,
                          height: 76.0,
                          decoration: BoxDecoration(
                            color: _iconInner,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.lock_reset_rounded,
                            size: 36.0,
                            color: _primaryGreen,
                          ),
                        ),
                        // Small lightning bolt — top-right decoration
                        Positioned(
                          top: -2.0,
                          right: -10.0,
                          child: Container(
                            width: 28.0,
                            height: 28.0,
                            decoration: BoxDecoration(
                              color: _iconCircle,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.bolt_rounded,
                              size: 16.0,
                              color: _primaryGreen,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28.0),

                    // ── Heading ──────────────────────────────────────────────
                    const Text(
                      'Forgot Password?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 24.0,
                        fontWeight: FontWeight.w800,
                        color: _textDark,
                        letterSpacing: -0.3,
                      ),
                    ),

                    const SizedBox(height: 12.0),

                    // ── Subtitle ─────────────────────────────────────────────
                    const Text(
                      "Enter your email address and we'll send you a link to reset your password.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14.0,
                        fontWeight: FontWeight.w400,
                        color: _textMedium,
                        height: 1.55,
                      ),
                    ),

                    const SizedBox(height: 36.0),

                    // ── Email field ──────────────────────────────────────────
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'EMAIL ADDRESS',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: _textMedium,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 8.0),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14.0,
                            color: _textDark,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: _fieldBg,
                            hintText: 'name@example.com',
                            hintStyle: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14.0,
                              color: _textLight,
                            ),
                            prefixIcon: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 14.0),
                              child: Icon(
                                Icons.mail_outline_rounded,
                                color: _textLight,
                                size: 20.0,
                              ),
                            ),
                            prefixIconConstraints: const BoxConstraints(
                              minWidth: 48.0,
                              minHeight: 48.0,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14.0,
                              vertical: 15.0,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.0),
                              borderSide: const BorderSide(
                                color: _borderColor,
                                width: 1.0,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.0),
                              borderSide: const BorderSide(
                                color: _primaryGreen,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24.0),

                    // ── Send Link button ─────────────────────────────────────
                    SizedBox(
                      width: double.infinity,
                      height: 50.0,
                      child: ElevatedButton(
                        onPressed: _isSending ? null : _sendOtp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _buttonGreen,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Send OTP',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 17.0,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 8.0),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 20.0,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20.0),

                    // ── Back to Login link ───────────────────────────────────
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Back to Login',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: _brandGreen,
                        ),
                      ),
                    ),

                    const SizedBox(height: 48.0),

                    // ── Decorative EV charger icon ───────────────────────────
                    Icon(
                      Icons.ev_station_outlined,
                      size: 32.0,
                      color: _borderColor,
                    ),

                    const SizedBox(height: 24.0),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
