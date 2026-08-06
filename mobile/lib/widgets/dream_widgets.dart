import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DreamCard extends StatelessWidget {
  final Widget child;
const DreamCard({required this.child});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Color(0xFF0C0628).withOpacity(0.85),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: Color(0xFF8C64FF).withOpacity(0.25)),
      boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 40, spreadRadius: 2)],
    ),
    padding: EdgeInsets.all(28),
    child: child,
  );
}

class DreamField extends StatelessWidget {
  final TextEditingController controller;
  final String label, hint;
  final IconData icon;
  final bool obscure;
const DreamField({required this.controller, required this.label, required this.hint, required this.icon, this.obscure = false});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: GoogleFonts.raleway(fontSize: 11, letterSpacing: 2.5, color: Color(0xFFB496FF).withOpacity(0.6))),
    SizedBox(height: 6),
    TextField(
      controller: controller,
      obscureText: obscure,
      style: GoogleFonts.raleway(color: Color(0xFFE8D9FF), fontSize: 14),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Color(0xFF8C64FF).withOpacity(0.5), size: 20),
        hintText: hint,
        hintStyle: TextStyle(color: Color(0xFFC8B4FF).withOpacity(0.2)),
        filled: true, fillColor: Colors.white.withOpacity(0.04),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Color(0xFF8C64FF).withOpacity(0.2))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Color(0xFF8C64FF).withOpacity(0.2))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Color(0xFF8C64FF).withOpacity(0.6))),
      ),
    ),
  ]);
}

class DreamButton extends StatelessWidget {
  final String? label;
  final bool isLoading;
  final VoidCallback? onTap;
const DreamButton({this.label, required this.isLoading, this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity, height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(colors: [Color(0xFF7B2FFF), Color(0xFF3A7BFF)]),
        boxShadow: [BoxShadow(color: Color(0xFF6A3FFF).withOpacity(0.45), blurRadius: 24, offset: Offset(0, 8))],
      ),
      child: Center(child: isLoading
        ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
        : Text(label ?? '', style: GoogleFonts.cinzel(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white, letterSpacing: 2)),
      ),
    ),
  );
}