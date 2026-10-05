import 'package:flutter/material.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _agreedToTerms = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  // Design tokens — identical to login screen
  static const Color _brandGreen    = Color(0xFF1FA463);
  static const Color _primaryGreen  = Color(0xFF2E7D5B);
  static const Color _buttonGreen   = Color(0xFF3CB371);
  static const Color _subtitleAmber = Color(0xFFF57C00);
  static const Color _textDark      = Color(0xFF1C1C1E);
  static const Color _textMedium    = Color(0xFF5A5A6E);
  static const Color _textLight     = Color(0xFF9E9EA8);
  static const Color _borderColor   = Color(0xFFDDE5DD);
  static const Color _fieldBg       = Color(0xFFF5F9F5);
  static const Color _cardBg        = Color(0xFFFFFFFF);
  static const Color _pageBg        = Color(0xFFF2F7F2);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  // ── Reusable labeled text field ──────────────────────────────────────────
  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    bool obscure = false,
    bool hasToggle = false,
    VoidCallback? onToggle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 13.0,
            fontWeight: FontWeight.w600,
            color: _textMedium,
          ),
        ),
        const SizedBox(height: 8.0),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscure,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14.0,
            color: _textDark,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: _fieldBg,
            hintText: hint,
            hintStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14.0,
              color: _textLight,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14.0,
              vertical: 14.0,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: const BorderSide(color: _borderColor, width: 1.0),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: const BorderSide(color: _primaryGreen, width: 1.5),
            ),
            suffixIcon: hasToggle
                ? IconButton(
                    icon: Icon(
                      obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: _textLight,
                      size: 20.0,
                    ),
                    onPressed: onToggle,
                  )
                : null,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 28.0),

              // ─── Back button ───
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 40.0,
                  height: 40.0,
                  decoration: BoxDecoration(
                    color: _cardBg,
                    borderRadius: BorderRadius.circular(10.0),
                    border: Border.all(color: _borderColor, width: 1.0),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 16.0,
                    color: _textDark,
                  ),
                ),
              ),

              const SizedBox(height: 20.0),

              // ─── Brand Title ───
              const Text(
                'VoltNetwork',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 22.0,
                  fontWeight: FontWeight.w800,
                  color: _brandGreen,
                  letterSpacing: -0.3,
                ),
              ),

              const SizedBox(height: 16.0),

              // ─── Page Heading ───
              const Text(
                'Create Account',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 26.0,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 6.0),

              // ─── Subtitle ───
              const Text(
                'Join VoltNetwork and start charging today.',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.0,
                  fontWeight: FontWeight.w400,
                  color: _subtitleAmber,
                ),
              ),

              const SizedBox(height: 24.0),

              // ─── Form Card ───
              Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: _cardBg,
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: _borderColor, width: 1.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(8),
                      blurRadius: 12.0,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Full Name
                    _buildField(
                      label: 'Full Name',
                      controller: _nameController,
                      hint: 'John Doe',
                      keyboardType: TextInputType.name,
                    ),

                    const SizedBox(height: 18.0),

                    // Email or Phone
                    _buildField(
                      label: 'Email or Phone Number',
                      controller: _emailController,
                      hint: 'driver@voltnetwork.com',
                      keyboardType: TextInputType.emailAddress,
                    ),

                    const SizedBox(height: 18.0),

                    // Password
                    _buildField(
                      label: 'Password',
                      controller: _passwordController,
                      hint: '••••••••',
                      obscure: _obscurePassword,
                      hasToggle: true,
                      onToggle: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),

                    const SizedBox(height: 18.0),

                    // Confirm Password
                    _buildField(
                      label: 'Confirm Password',
                      controller: _confirmController,
                      hint: '••••••••',
                      obscure: _obscureConfirm,
                      hasToggle: true,
                      onToggle: () =>
                          setState(() => _obscureConfirm = !_obscureConfirm),
                    ),

                    const SizedBox(height: 18.0),

                    // ─── Terms & Conditions checkbox ───
                    GestureDetector(
                      onTap: () =>
                          setState(() => _agreedToTerms = !_agreedToTerms),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 20.0,
                            height: 20.0,
                            decoration: BoxDecoration(
                              color: _agreedToTerms
                                  ? _buttonGreen
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(5.0),
                              border: Border.all(
                                color: _agreedToTerms
                                    ? _buttonGreen
                                    : _borderColor,
                                width: 1.5,
                              ),
                            ),
                            child: _agreedToTerms
                                ? const Icon(
                                    Icons.check,
                                    size: 13.0,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 10.0),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                text: 'I agree to the ',
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13.0,
                                  color: _textMedium,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Terms of Service',
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 13.0,
                                      fontWeight: FontWeight.w700,
                                      color: _brandGreen,
                                    ),
                                  ),
                                  const TextSpan(text: ' and '),
                                  TextSpan(
                                    text: 'Privacy Policy',
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 13.0,
                                      fontWeight: FontWeight.w700,
                                      color: _brandGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24.0),

                    // ─── Register Button ───
                    SizedBox(
                      width: double.infinity,
                      height: 50.0,
                      child: ElevatedButton(
                        onPressed: _agreedToTerms ? () {} : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _buttonGreen,
                          disabledBackgroundColor:
                              _buttonGreen.withAlpha(100),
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
                              'Create Account',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 17.0,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 6.0),
                            Icon(
                              Icons.bolt_rounded,
                              color: Colors.white,
                              size: 22.0,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 22.0),

                    // ─── Or sign up with divider ───
                    Row(
                      children: [
                        const Expanded(
                          child: Divider(color: _borderColor, thickness: 1.0),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12.0),
                          child: Text(
                            'Or sign up with',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12.0,
                              fontWeight: FontWeight.w500,
                              color: _textLight,
                            ),
                          ),
                        ),
                        const Expanded(
                          child: Divider(color: _borderColor, thickness: 1.0),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18.0),

                    // ─── Social Buttons ───
                    Row(
                      children: [
                        // Google
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              side: const BorderSide(
                                  color: _borderColor, width: 1.0),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12.0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                _GoogleLogo(size: 18.0),
                                SizedBox(width: 8.0),
                                Text(
                                  'Google',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14.0,
                                    fontWeight: FontWeight.w600,
                                    color: _textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12.0),

                        // Apple
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              side: const BorderSide(
                                  color: _borderColor, width: 1.0),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12.0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.apple,
                                    color: _textDark, size: 20.0),
                                SizedBox(width: 8.0),
                                Text(
                                  'Apple',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14.0,
                                    fontWeight: FontWeight.w600,
                                    color: _textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28.0),

              // ─── Already have an account? Login ───
              Center(
                child: Text.rich(
                  TextSpan(
                    text: 'Already have an account? ',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13.5,
                      color: _textMedium,
                    ),
                    children: [
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: const Text(
                            'Login',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: _brandGreen,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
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

// ── Compact Google logo widget (self-contained in this file) ────────────────
class _GoogleLogo extends StatelessWidget {
  final double size;
  const _GoogleLogo({this.size = 20.0});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _GoogleLogoPainter(),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double r = size.width / 2;
    final Rect rect = Rect.fromCircle(center: center, radius: r);

    final Paint red    = Paint()..color = const Color(0xFFEA4335)..style = PaintingStyle.fill;
    final Paint yellow = Paint()..color = const Color(0xFFFBBC05)..style = PaintingStyle.fill;
    final Paint green  = Paint()..color = const Color(0xFF34A853)..style = PaintingStyle.fill;
    final Paint blue   = Paint()..color = const Color(0xFF4285F4)..style = PaintingStyle.fill;
    final Paint white  = Paint()..color = Colors.white..style = PaintingStyle.fill;

    canvas.drawPath(
        Path()
          ..moveTo(center.dx, center.dy - r * 0.25)
          ..lineTo(center.dx + r, center.dy - r * 0.25)
          ..lineTo(center.dx + r, center.dy + r * 0.25)
          ..lineTo(center.dx, center.dy + r * 0.25)
          ..close(),
        blue);
    canvas.drawPath(Path()..moveTo(center.dx, center.dy)..arcTo(rect, -0.6, -2.1, false)..close(), red);
    canvas.drawPath(Path()..moveTo(center.dx, center.dy)..arcTo(rect, -2.7, -1.2, false)..close(), yellow);
    canvas.drawPath(Path()..moveTo(center.dx, center.dy)..arcTo(rect, -3.9, -1.3, false)..close(), green);
    canvas.drawCircle(center, r * 0.55, white);
    canvas.drawPath(
        Path()
          ..moveTo(center.dx, center.dy - r * 0.25)
          ..lineTo(center.dx + r * 0.55, center.dy - r * 0.25)
          ..lineTo(center.dx + r * 0.55, center.dy + r * 0.25)
          ..lineTo(center.dx, center.dy + r * 0.25)
          ..close(),
        white);
    canvas.drawPath(Path()..moveTo(center.dx, center.dy)..arcTo(rect, 0.0, 0.6, false)..close(), blue);
    canvas.drawCircle(center, r * 0.55, white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
