import 'package:flutter/material.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';
import 'main_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscurePassword = true;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Design tokens matching the reference image exactly
  static const Color _brandGreen   = Color(0xFF1FA463); // VoltNetwork teal
  static const Color _primaryGreen = Color(0xFF2E7D5B); // focused borders
  static const Color _buttonGreen  = Color(0xFF3CB371); // login button (medium sea-green)
  static const Color _subtitleAmber = Color(0xFFF57C00); // subtitle orange
  static const Color _textDark     = Color(0xFF1C1C1E); // main text
  static const Color _textMedium   = Color(0xFF5A5A6E); // labels
  static const Color _textLight    = Color(0xFF9E9EA8); // hints / divider text
  static const Color _borderColor  = Color(0xFFDDE5DD); // card & field borders
  static const Color _fieldBg      = Color(0xFFF5F9F5); // input fill
  static const Color _cardBg       = Color(0xFFFFFFFF); // form card
  static const Color _pageBg       = Color(0xFFF2F7F2); // page background
  static const Color _forgotColor  = Color(0xFF1FA463); // forgot + register

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBg,
      body: SafeArea(
        child: Column(
          children: [
            // ─── Scrollable top content ───
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40.0),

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

                    const SizedBox(height: 24.0),

                    // ─── Welcome Back ───
                    const Text(
                      'Welcome Back',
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
                      'Power up your journey with VoltNetwork.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14.0,
                        fontWeight: FontWeight.w400,
                        color: _subtitleAmber,
                      ),
                    ),

                    const SizedBox(height: 28.0),

                    // ─── Form Card ───
                    Container(
                      padding: const EdgeInsets.all(20.0),
                      decoration: BoxDecoration(
                        color: _cardBg,
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(
                          color: _borderColor,
                          width: 1.0,
                        ),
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
                          // ─── Email Label ───
                          const Text(
                            'Email or Phone Number',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13.0,
                              fontWeight: FontWeight.w600,
                              color: _textMedium,
                            ),
                          ),
                          const SizedBox(height: 8.0),

                          // ─── Email Input ───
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
                              hintText: 'driver@voltnetwork.com',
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

                          const SizedBox(height: 18.0),

                          // ─── Password Label + Forgot Password ───
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Password',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13.0,
                                  fontWeight: FontWeight.w600,
                                  color: _textMedium,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const ForgotPasswordScreen(),
                                    ),
                                  );
                                },
                                child: const Text(
                                  'Forgot Password?',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: _forgotColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8.0),

                          // ─── Password Input ───
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14.0,
                              color: _textDark,
                            ),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: _fieldBg,
                              hintText: '••••••••',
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
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: _textLight,
                                  size: 20.0,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ),
                          ),

                          const SizedBox(height: 24.0),

                          // ─── Login Button ───
                          SizedBox(
                            width: double.infinity,
                            height: 50.0,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const MainScreen(),
                                  ),
                                );
                              },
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
                                    'Login',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 17.0,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                               
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 22.0),

                          // ─── Or login with divider ───
                          Row(
                            children: [
                              Expanded(
                                child: Divider(
                                  color: _borderColor,
                                  thickness: 1.0,
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12.0),
                                child: Text(
                                  'Or login with',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w500,
                                    color: _textLight,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Divider(
                                  color: _borderColor,
                                  thickness: 1.0,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 18.0),

                          // ─── Social Login Buttons ───
                          Row(
                            children: [
                              // Google button
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {},
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    side: const BorderSide(
                                      color: _borderColor,
                                      width: 1.0,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12.0),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(10.0),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const CustomGoogleLogo(size: 18.0),
                                      const SizedBox(width: 8.0),
                                      const Text(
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

                              // Apple button
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {},
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    side: const BorderSide(
                                      color: _borderColor,
                                      width: 1.0,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12.0),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(10.0),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.apple,
                                        color: _textDark,
                                        size: 20.0,
                                      ),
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

                    // ─── Register Link ───
                    Center(
                      child: Text.rich(
                        TextSpan(
                          text: "Don't have an account? ",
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
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const RegisterScreen(),
                                    ),
                                  );
                                },
                                child: const Text(
                                  'Register',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: _forgotColor,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20.0),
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

/// Authentic 4-color Google G logo painter widget
class CustomGoogleLogo extends StatelessWidget {
  final double size;
  const CustomGoogleLogo({super.key, this.size = 20.0});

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
    final double width = size.width;
    final double height = size.height;
    final Offset center = Offset(width / 2, height / 2);
    final double radius = width / 2;

    final Paint redPaint = Paint()
      ..color = const Color(0xFFEA4335)
      ..style = PaintingStyle.fill;
    final Paint yellowPaint = Paint()
      ..color = const Color(0xFFFBBC05)
      ..style = PaintingStyle.fill;
    final Paint greenPaint = Paint()
      ..color = const Color(0xFF34A853)
      ..style = PaintingStyle.fill;
    final Paint bluePaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;

    final Rect rect = Rect.fromCircle(center: center, radius: radius);

    // Blue horizontal arm
    final Path bluePath = Path()
      ..moveTo(center.dx, center.dy - radius * 0.25)
      ..lineTo(center.dx + radius, center.dy - radius * 0.25)
      ..lineTo(center.dx + radius, center.dy + radius * 0.25)
      ..lineTo(center.dx, center.dy + radius * 0.25)
      ..close();
    canvas.drawPath(bluePath, bluePaint);

    // Red arc (top)
    final Path redPath = Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(rect, -0.6, -2.1, false)
      ..close();
    canvas.drawPath(redPath, redPaint);

    // Yellow arc (left)
    final Path yellowPath = Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(rect, -2.7, -1.2, false)
      ..close();
    canvas.drawPath(yellowPath, yellowPaint);

    // Green arc (bottom)
    final Path greenPath = Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(rect, -3.9, -1.3, false)
      ..close();
    canvas.drawPath(greenPath, greenPaint);

    // Inner white cutout circle
    final Paint whitePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.55, whitePaint);

    // Inner right notch
    final Path notchPath = Path()
      ..moveTo(center.dx, center.dy - radius * 0.25)
      ..lineTo(center.dx + radius * 0.55, center.dy - radius * 0.25)
      ..lineTo(center.dx + radius * 0.55, center.dy + radius * 0.25)
      ..lineTo(center.dx, center.dy + radius * 0.25)
      ..close();
    canvas.drawPath(notchPath, whitePaint);

    // Re-draw Blue arc for top right connection
    final Path blueArc = Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(rect, 0.0, 0.6, false)
      ..close();
    canvas.drawPath(blueArc, bluePaint);
    canvas.drawCircle(center, radius * 0.55, whitePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
