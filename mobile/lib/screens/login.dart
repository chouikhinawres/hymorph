import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import 'home.dart';
import 'register.dart';

class Login extends StatefulWidget {
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> with TickerProviderStateMixin {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();
  final AuthService _auth = AuthService();

  bool isLoading = false;
  bool obscurePassword = true;
  String? errorMessage;

  late AnimationController _floatCtrl;
  late Animation<double> _floatAnim;

  static const kBg1 = Color(0xFF06031A);
  static const kBg2 = Color(0xFF0D0630);
  static const kBg3 = Color(0xFF120840);
  static const kAccent = Color(0xFFA87BFF);
  static const kAccentDeep = Color(0xFF6E3BFF);
  static const kAccentBlue = Color(0xFF3A7BFF);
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
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> login() async {
    setState(() {
      errorMessage = null;
      isLoading = true;
    });
    try {
      final user = await _auth.login(
        emailController.text.trim(),
        passwordController.text.trim(),
      );
      if (!mounted) return;
      if (user != null) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Home()));
      } else {
        setState(() => errorMessage = 'Email ou mot de passe incorrect.');
      }
    } catch (e) {
      if (mounted) setState(() => errorMessage = 'Une erreur est survenue. Réessayez.');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Fond dégradé
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [kBg1, kBg2, kBg3],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          // Étoiles discrètes
          const Positioned.fill(child: _StarField()),
          // Halo violet
          Positioned(
            top: -80, left: -80,
            child: _Glow(color: kAccentDeep.withOpacity(0.30), size: 350),
          ),
          // Halo bleu
          Positioned(
            bottom: -60, right: -60,
            child: _Glow(color: kAccentBlue.withOpacity(0.20), size: 300),
          ),
          // Contenu principal
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _floatAnim,
                    builder: (_, __) => Transform.translate(
                      offset: Offset(0, _floatAnim.value),
                      child: const Text('🌙', style: TextStyle(fontSize: 52)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Welcome Back',
                    style: GoogleFonts.cinzel(
                      fontSize: 26, fontWeight: FontWeight.w600,
                      color: const Color(0xFFE8D9FF), letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ENTER YOUR DREAMS',
                    style: GoogleFonts.raleway(
                      fontSize: 11, letterSpacing: 4,
                      color: kTextMuted.withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Carte du formulaire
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
                          hint: 'exemple@gmail.com',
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
                        Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8, bottom: 8),
                            child: GestureDetector(
                              onTap: () {
                                // TODO: naviguer vers l'écran de récupération
                              },
                              child: Text(
                                'Forgot password?',
                                style: TextStyle(color: kTextMuted.withOpacity(0.6), fontSize: 12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Bouton Sign In
                        SizedBox(
                          width: double.infinity,
                          child: GestureDetector(
                            onTap: isLoading ? null : login,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(colors: [kAccentDeep, kAccentBlue]),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: kAccentDeep.withOpacity(isLoading ? 0.0 : 0.35),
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
                                        'SIGN IN',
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
                        Row(
                          children: [
                            Expanded(child: Divider(color: Colors.white.withOpacity(0.08))),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Text('or continue with',
                                  style: TextStyle(color: kTextMuted.withOpacity(0.4), fontSize: 11)),
                            ),
                            Expanded(child: Divider(color: Colors.white.withOpacity(0.08))),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: _SocialButton(label: 'Google', onTap: () {})),
                            const SizedBox(width: 12),
                            Expanded(child: _SocialButton(label: 'Apple', onTap: () {})),
                          ],
                        ),

                        const SizedBox(height: 20),
                        GestureDetector(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Register())),
                          child: Text.rich(
                            TextSpan(
                              text: 'New dreamer? ',
                              style: TextStyle(color: kTextMuted.withOpacity(0.45), fontSize: 13),
                              children: const [
                                TextSpan(
                                  text: 'Create account',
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

class _SocialButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _SocialButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        alignment: Alignment.center,
        child: Text(label, style: const TextStyle(color: Color(0xFFCFC3EC), fontSize: 13)),
      ),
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