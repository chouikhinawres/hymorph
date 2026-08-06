import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import 'home.dart';
import 'login.dart';

class Register extends StatefulWidget {
  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> with SingleTickerProviderStateMixin {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();
  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();
  final confirmFocus = FocusNode();
  final AuthService _auth = AuthService();

  bool isLoading = false;
  bool obscurePassword = true;
  bool obscureConfirm = true;
  bool acceptedTerms = false;
  String? errorMessage;

  late AnimationController _floatCtrl;
  late Animation<double> _floatAnim;

  static const kBg1 = Color(0xFF06031A);
  static const kBg2 = Color(0xFF0D0630);
  static const kBg3 = Color(0xFF120840);
  static const kAccentPink = Color(0xFFB42F88);
  static const kAccent = Color(0xFFA87BFF);
  static const kAccentDeep = Color(0xFF6E3BFF);
  static const kTextMuted = Color(0xFFC8B4FF);
  static const kFieldBorder = Color(0x33A87BFF);
  static const kFieldBorderFocus = Color(0xFFA87BFF);

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);
    _floatAnim = Tween(begin: -8.0, end: 8.0).animate(
      CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut),
    );
    emailFocus.addListener(() => setState(() {}));
    passwordFocus.addListener(() => setState(() {}));
    confirmFocus.addListener(() => setState(() {}));
    passwordController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    confirmFocus.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  double get _passwordStrength {
    final p = passwordController.text;
    if (p.isEmpty) return 0;
    double score = 0;
    if (p.length >= 8) score += 0.34;
    if (RegExp(r'[A-Z]').hasMatch(p) && RegExp(r'[0-9]').hasMatch(p)) score += 0.33;
    if (RegExp(r'[!@#\$&*~%^()_+\-=]').hasMatch(p)) score += 0.33;
    return score.clamp(0, 1);
  }

  String get _strengthLabel {
    final s = _passwordStrength;
    if (s == 0) return '';
    if (s < 0.4) return 'Weak';
    if (s < 0.8) return 'Good';
    return 'Strong';
  }

  Color get _strengthColor {
    final s = _passwordStrength;
    if (s < 0.4) return const Color(0xFFFF6B6B);
    if (s < 0.8) return const Color(0xFFFFC168);
    return const Color(0xFF7CE0A8);
  }

  Future<void> register() async {
    setState(() => errorMessage = null);

    if (passwordController.text != confirmController.text) {
      setState(() => errorMessage = 'Passwords do not match.');
      return;
    }
    if (!acceptedTerms) {
      setState(() => errorMessage = 'Please accept the terms to continue.');
      return;
    }

    setState(() => isLoading = true);
    try {
      final user = await _auth.register(
        emailController.text.trim(),
        passwordController.text.trim(),
      );
      if (!mounted) return;
      if (user != null) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Home()));
      } else {
        setState(() => errorMessage = 'Could not create account. Try again.');
      }
    } catch (e) {
      if (mounted) setState(() => errorMessage = 'Something went wrong. Try again.');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [kBg1, kBg2, kBg3],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          const Positioned.fill(child: _StarField()),
          Positioned(
            top: -80, right: -80,
            child: _Glow(color: kAccentPink.withOpacity(0.30), size: 350),
          ),
          Positioned(
            bottom: -60, left: -60,
            child: _Glow(color: kAccentDeep.withOpacity(0.20), size: 280),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _floatAnim,
                    builder: (_, __) => Transform.translate(
                      offset: Offset(0, _floatAnim.value),
                      child: const Text('✨', style: TextStyle(fontSize: 52)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Begin Your Journey',
                    style: GoogleFonts.cinzel(
                      fontSize: 24, fontWeight: FontWeight.w600,
                      color: const Color(0xFFE8D9FF), letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'CREATE YOUR REALM',
                    style: GoogleFonts.raleway(
                      fontSize: 11, letterSpacing: 4,
                      color: kTextMuted.withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(height: 32),

                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.08)),
                    ),
                    child: Column(
                      children: [
                        if (errorMessage != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.red.withOpacity(0.4)),
                            ),
                            child: Text(
                              errorMessage!,
                              style: const TextStyle(color: Color(0xFFFF9E9E), fontSize: 12),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        _buildField(
                          label: 'EMAIL',
                          hint: 'dreamer@cosmos.io',
                          icon: Icons.mail_outline,
                          controller: emailController,
                          focusNode: emailFocus,
                        ),
                        const SizedBox(height: 16),
                        _buildField(
                          label: 'PASSWORD',
                          hint: '••••••••',
                          icon: Icons.key_outlined,
                          controller: passwordController,
                          focusNode: passwordFocus,
                          obscure: obscurePassword,
                          trailing: IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: Icon(
                              obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              size: 18, color: kTextMuted.withOpacity(0.6),
                            ),
                            onPressed: () => setState(() => obscurePassword = !obscurePassword),
                          ),
                        ),
                        if (passwordController.text.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: _passwordStrength,
                                    minHeight: 4,
                                    backgroundColor: Colors.white.withOpacity(0.08),
                                    valueColor: AlwaysStoppedAnimation(_strengthColor),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(_strengthLabel,
                                  style: TextStyle(color: _strengthColor, fontSize: 11)),
                            ],
                          ),
                        ],
                        const SizedBox(height: 16),
                        _buildField(
                          label: 'CONFIRM PASSWORD',
                          hint: '••••••••',
                          icon: Icons.key_outlined,
                          controller: confirmController,
                          focusNode: confirmFocus,
                          obscure: obscureConfirm,
                          trailing: IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: Icon(
                              obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              size: 18, color: kTextMuted.withOpacity(0.6),
                            ),
                            onPressed: () => setState(() => obscureConfirm = !obscureConfirm),
                          ),
                        ),

                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 20, height: 20,
                              child: Checkbox(
                                value: acceptedTerms,
                                onChanged: (v) => setState(() => acceptedTerms = v ?? false),
                                activeColor: kAccent,
                                side: BorderSide(color: kTextMuted.withOpacity(0.4)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text.rich(
                                  TextSpan(
                                    text: 'I agree to the ',
                                    style: TextStyle(color: kTextMuted.withOpacity(0.6), fontSize: 12),
                                    children: const [
                                      TextSpan(text: 'Terms', style: TextStyle(color: kAccent)),
                                      TextSpan(text: ' and '),
                                      TextSpan(text: 'Privacy Policy', style: TextStyle(color: kAccent)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: GestureDetector(
                            onTap: isLoading ? null : register,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(colors: [kAccentPink, kAccentDeep]),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: kAccentPink.withOpacity(isLoading ? 0.0 : 0.35),
                                    blurRadius: 16, offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: isLoading
                                    ? const SizedBox(
                                        width: 18, height: 18,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                      )
                                    : const Text(
                                        'CREATE ACCOUNT',
                                        style: TextStyle(
                                          color: Colors.white, fontSize: 13,
                                          fontWeight: FontWeight.w600, letterSpacing: 2,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
                        GestureDetector(
                          onTap: () => Navigator.pushReplacement(
                              context, MaterialPageRoute(builder: (_) => Login())),
                          child: Text.rich(
                            TextSpan(
                              text: 'Already have an account? ',
                              style: TextStyle(color: kTextMuted.withOpacity(0.45), fontSize: 13),
                              children: const [
                                TextSpan(
                                  text: 'Sign in',
                                  style: TextStyle(color: kAccent, decoration: TextDecoration.underline),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    required FocusNode focusNode,
    bool obscure = false,
    Widget? trailing,
  }) {
    final focused = focusNode.hasFocus;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(color: kTextMuted.withOpacity(0.6), fontSize: 11, letterSpacing: 2)),
        const SizedBox(height: 6),
        AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.25),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: focused ? kFieldBorderFocus : kFieldBorder,
              width: focused ? 1.4 : 1,
            ),
            boxShadow: focused
                ? [BoxShadow(color: kFieldBorderFocus.withOpacity(0.25), blurRadius: 10)]
                : [],
          ),
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            obscureText: obscure,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, size: 18, color: kTextMuted.withOpacity(0.6)),
              suffixIcon: trailing,
              hintText: hint,
              hintStyle: TextStyle(color: kTextMuted.withOpacity(0.25), fontSize: 13),
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
            ),
          ),
        ),
      ],
    );
  }
}

class _Glow extends StatelessWidget {
  final Color color;
  final double size;
  const _Glow({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, Colors.transparent]),
      ),
    );
  }
}

class _StarField extends StatelessWidget {
  const _StarField();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _StarsPainter(),
        size: Size.infinite,
      ),
    );
  }
}

class _StarsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rnd = [
      const Offset(0.08, 0.05), const Offset(0.85, 0.08), const Offset(0.2, 0.18),
      const Offset(0.6, 0.03), const Offset(0.9, 0.3), const Offset(0.15, 0.35),
      const Offset(0.75, 0.45), const Offset(0.05, 0.55), const Offset(0.5, 0.12),
      const Offset(0.35, 0.28), const Offset(0.95, 0.5), const Offset(0.25, 0.6),
    ];
    final paint = Paint()..color = Colors.white.withOpacity(0.55);
    for (final o in rnd) {
      canvas.drawCircle(Offset(o.dx * size.width, o.dy * size.height), 1.2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}