import 'package:flutter/material.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';
import 'main_screen.dart';
import 'owner/owner_main_screen.dart';
import '../services/api_service.dart';
import '../services/session_manager.dart';

class LoginScreen extends StatefulWidget {
  final bool initialAsOwner;

  const LoginScreen({super.key, this.initialAsOwner = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscurePassword = true;
  bool _isLoading = false;
  late bool _isStationOwner;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Design tokens matching the reference image exactly
  static const Color _brandGreen   = Color(0xFF1FA463); // VoltNetwork teal
  static const Color _primaryGreen = Color(0xFF2E7D5B); // focused borders
  static const Color _buttonGreen  = Color(0xFF3CB371); // login button (medium sea-green)
  static const Color _ownerGreen   = Color(0xFF006C49); // station owner emerald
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
  void initState() {
    super.initState();
    _isStationOwner = widget.initialAsOwner;
    if (_isStationOwner) {
      _emailController.text = 'alex.rivera@volthub.com';
      _passwordController.text = 'password123';
    } else {
      _emailController.text = 'ujwal@mku.ac.in';
      _passwordController.text = 'password123';
    }
  }

  void _switchRole(bool asOwner) {
    setState(() {
      _isStationOwner = asOwner;
      if (_isStationOwner) {
        if (_emailController.text.isEmpty ||
            _emailController.text == 'driver@voltnetwork.com' ||
            _emailController.text == 'ujwal@mku.ac.in') {
          _emailController.text = 'alex.rivera@volthub.com';
        }
        if (_passwordController.text.isEmpty) {
          _passwordController.text = 'password123';
        }
      } else {
        if (_emailController.text == 'alex.rivera@volthub.com') {
          _emailController.text = 'ujwal@mku.ac.in';
        }
      }
    });
  }

  Future<void> _performLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter email and password.')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = await ApiService.login(
        email: email,
        password: password,
        role: _isStationOwner ? 'owner' : 'driver',
      );
      await SessionManager.saveUser(user);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              _isStationOwner ? const OwnerMainScreen() : const MainScreen(),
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
      if (mounted) setState(() => _isLoading = false);
    }
  }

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
                    const SizedBox(height: 32.0),

                    // ─── Brand Title & Role Badge ───
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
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
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                          decoration: BoxDecoration(
                            color: _isStationOwner
                                ? const Color(0xFFE8F7EE)
                                : const Color(0xFFF1F8F1),
                            borderRadius: BorderRadius.circular(20.0),
                            border: Border.all(
                              color: _isStationOwner
                                  ? const Color(0xFF006C49).withValues(alpha: 0.3)
                                  : _borderColor,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _isStationOwner
                                    ? Icons.business_rounded
                                    : Icons.directions_car_rounded,
                                size: 13.0,
                                color: _isStationOwner ? _ownerGreen : _brandGreen,
                              ),
                              const SizedBox(width: 4.0),
                              Text(
                                _isStationOwner ? 'OWNER PORTAL' : 'DRIVER PORTAL',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.4,
                                  color: _isStationOwner ? _ownerGreen : _brandGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20.0),

                    // ─── Role Switcher Segmented Control ───
                    Container(
                      padding: const EdgeInsets.all(4.0),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5ECE5),
                        borderRadius: BorderRadius.circular(14.0),
                        border: Border.all(color: _borderColor, width: 1.0),
                      ),
                      child: Row(
                        children: [
                          // EV Driver Tab
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _switchRole(false),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(vertical: 10.0),
                                decoration: BoxDecoration(
                                  color: !_isStationOwner ? Colors.white : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10.0),
                                  boxShadow: !_isStationOwner
                                      ? [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.06),
                                            blurRadius: 6.0,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.electric_car_rounded,
                                      size: 17.0,
                                      color: !_isStationOwner ? _brandGreen : _textLight,
                                    ),
                                    const SizedBox(width: 7.0),
                                    Text(
                                      'EV Driver',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 13.5,
                                        fontWeight: !_isStationOwner ? FontWeight.w700 : FontWeight.w500,
                                        color: !_isStationOwner ? _textDark : _textMedium,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          // Station Owner Tab
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _switchRole(true),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(vertical: 10.0),
                                decoration: BoxDecoration(
                                  color: _isStationOwner ? _ownerGreen : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10.0),
                                  boxShadow: _isStationOwner
                                      ? [
                                          BoxShadow(
                                            color: _ownerGreen.withValues(alpha: 0.28),
                                            blurRadius: 8.0,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.bolt_rounded,
                                      size: 17.0,
                                      color: _isStationOwner ? Colors.white : _textLight,
                                    ),
                                    const SizedBox(width: 7.0),
                                    Text(
                                      'Station Owner',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 13.5,
                                        fontWeight: _isStationOwner ? FontWeight.w700 : FontWeight.w500,
                                        color: _isStationOwner ? Colors.white : _textMedium,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20.0),

                    // ─── Welcome Back / Operator Heading ───
                    Text(
                      _isStationOwner ? 'Station Owner Login' : 'Welcome Back',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 25.0,
                        fontWeight: FontWeight.w800,
                        color: _textDark,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 5.0),

                    // ─── Subtitle ───
                    Text(
                      _isStationOwner
                          ? 'Manage your stations, live telemetry & bookings.'
                          : 'Power up your journey with VoltNetwork.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w400,
                        color: _isStationOwner ? const Color(0xFF006C49) : _subtitleAmber,
                      ),
                    ),

                    const SizedBox(height: 22.0),

                    // ─── Form Card ───
                    Container(
                      padding: const EdgeInsets.all(20.0),
                      decoration: BoxDecoration(
                        color: _cardBg,
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(
                          color: _isStationOwner
                              ? const Color(0xFF006C49).withValues(alpha: 0.2)
                              : _borderColor,
                          width: 1.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 14.0,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Operator Banner (Owner Mode only)
                          if (_isStationOwner) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                              margin: const EdgeInsets.only(bottom: 16.0),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F7EE),
                                borderRadius: BorderRadius.circular(10.0),
                                border: Border.all(color: const Color(0xFFB4E3C7)),
                              ),
                              child: Row(
                                children: const [
                                  Icon(Icons.shield_outlined, size: 16.0, color: Color(0xFF006C49)),
                                  SizedBox(width: 8.0),
                                  Expanded(
                                    child: Text(
                                      'Owner Mode: Access Downtown Hub & 12 charging stations.',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF006C49),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          // ─── Email Label ───
                          Text(
                            _isStationOwner ? 'Station Owner Email / Partner ID' : 'Email or Phone Number',
                            style: const TextStyle(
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
                              hintText: _isStationOwner
                                  ? 'alex.rivera@volthub.com'
                                  : 'driver@voltnetwork.com',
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
                                borderSide: BorderSide(
                                  color: _isStationOwner ? _ownerGreen : _primaryGreen,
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
                                borderSide: BorderSide(
                                  color: _isStationOwner ? _ownerGreen : _primaryGreen,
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
                              onPressed: _isLoading ? null : _performLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _isStationOwner ? _ownerGreen : _buttonGreen,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _isStationOwner ? 'Login as Station Owner' : 'Login as EV Driver',
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 16.0,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 8.0),
                                  Icon(
                                    _isStationOwner ? Icons.bolt_rounded : Icons.arrow_forward_rounded,
                                    size: 19.0,
                                    color: Colors.white,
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

                    const SizedBox(height: 18.0),

                    // ─── One-Tap Demo Access Card ───
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF003824).withValues(alpha: 0.08),
                            const Color(0xFF10B981).withValues(alpha: 0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(
                          color: const Color(0xFF006C49).withValues(alpha: 0.2),
                          width: 1.0,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.flash_on_rounded, size: 16.0, color: Color(0xFF006C49)),
                              SizedBox(width: 6.0),
                              Text(
                                'QUICK DEMO ACCESS',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 11.0,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                  color: Color(0xFF006C49),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12.0),
                          // Station Owner Demo Quick Button
                          InkWell(
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const OwnerMainScreen(),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(12.0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12.0),
                                border: Border.all(color: const Color(0xFFCDE8D7)),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF006C49).withValues(alpha: 0.06),
                                    blurRadius: 8.0,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF006C49),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(Icons.business_rounded, color: Colors.white, size: 20),
                                  ),
                                  const SizedBox(width: 12.0),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: const [
                                        Text(
                                          'Login as Station Owner (Alex Rivera)',
                                          style: TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF141E17),
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          'Downtown Hub • 12 Stations • 48 Chargers',
                                          style: TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 11.5,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0xFF006C49)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8.0),
                          // Driver Demo Quick Button
                          InkWell(
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const MainScreen(),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(12.0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(12.0),
                                border: Border.all(color: const Color(0xFFE2EBE2)),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1FA463).withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.directions_car_rounded, color: Color(0xFF1FA463), size: 18),
                                  ),
                                  const SizedBox(width: 12.0),
                                  Expanded(
                                    child: const Text(
                                      'Login as EV Driver (Ujjwal Ramani)',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF475569),
                                      ),
                                    ),
                                  ),
                                  const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Color(0xFF94A3B8)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20.0),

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
