import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dream_detail.dart';
import 'new_dream.dart';

class Journal extends StatefulWidget {
  @override
  State<Journal> createState() => _JournalState();
}

class _JournalState extends State<Journal> {
  final uid = FirebaseAuth.instance.currentUser!.uid;
  String selectedFilter = 'tous';

  final filters = ['tous', 'lucide', 'cauchemar', 'favoris'];

  Query get dreamsQuery {
    final base = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('dreams')
        .orderBy('createdAt', descending: true);
    if (selectedFilter == 'favoris') return base.where('isFavorite', isEqualTo: true);
    if (selectedFilter == 'lucide') return base.where('type', isEqualTo: 'lucide');
    if (selectedFilter == 'cauchemar') return base.where('type', isEqualTo: 'cauchemar');
    return base;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF06031A),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NewDream())),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          width: 56, height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(colors: [Color(0xFF7B2FFF), Color(0xFF3A7BFF)]),
            boxShadow: [BoxShadow(color: const Color(0xFF6A3FFF).withOpacity(0.5), blurRadius: 20)],
          ),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              _buildHeader(),
              const SizedBox(height: 16),
              _buildStats(),
              const SizedBox(height: 16),
              _buildFilters(),
              const SizedBox(height: 12),
              Expanded(child: _buildDreamList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dream Journal',
              style: GoogleFonts.cinzel(fontSize: 22, color: const Color(0xFFE8D9FF), fontWeight: FontWeight.w600, letterSpacing: 1)),
            const SizedBox(height: 2),
            Text('TES NUITS RACONTENT UNE HISTOIRE',
              style: GoogleFonts.raleway(fontSize: 10, color: const Color(0xFFC8B4FF).withOpacity(0.4), letterSpacing: 2)),
          ],
        ),
        const Text('🌙', style: TextStyle(fontSize: 28)),
      ],
    );
  }

  Widget _buildStats() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).collection('dreams').snapshots(),
      builder: (context, snap) {
        final total = snap.data?.docs.length ?? 0;
        final favs = snap.data?.docs.where((d) => (d.data() as Map)['isFavorite'] == true).length ?? 0;
        return Row(
          children: [
            _StatCard(value: '$total', label: 'Rêves'),
            const SizedBox(width: 10),
            _StatCard(value: '$favs', label: 'Favoris'),
            const SizedBox(width: 10),
            _StatCard(value: '🔥 3', label: 'Streak'),
          ],
        );
      },
    );
  }

  Widget _buildFilters() {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final f = filters[i];
          final active = f == selectedFilter;
          return GestureDetector(
            onTap: () => setState(() => selectedFilter = f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              decoration: BoxDecoration(
                color: active ? const Color(0xFF7B2FFF).withOpacity(0.25) : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: active ? const Color(0xFF8C64FF).withOpacity(0.5) : const Color(0xFF8C64FF).withOpacity(0.2),
                ),
              ),
              child: Text(
                f[0].toUpperCase() + f.substring(1),
                style: GoogleFonts.raleway(
                  fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 1,
                  color: active ? const Color(0xFFC4A0FF) : const Color(0xFFC8B4FF).withOpacity(0.4),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDreamList() {
    return StreamBuilder<QuerySnapshot>(
      stream: dreamsQuery.snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF8C64FF)));
        }
        if (!snap.hasData || snap.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🌌', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 12),
                Text('Aucun rêve ici',
                  style: GoogleFonts.cinzel(fontSize: 16, color: const Color(0xFFE8D9FF))),
                const SizedBox(height: 6),
                Text('Appuie sur + pour en ajouter un',
                  style: GoogleFonts.raleway(fontSize: 12, color: const Color(0xFFC8B4FF).withOpacity(0.4))),
              ],
            ),
          );
        }
        return ListView.separated(
          itemCount: snap.data!.docs.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) => DreamCard(doc: snap.data!.docs[i], uid: uid),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value, label;
  const _StatCard({required this.value, required this.label});
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF8C64FF).withOpacity(0.15)),
      ),
      child: Column(
        children: [
          Text(value, style: GoogleFonts.cinzel(fontSize: 20, color: const Color(0xFFC4A0FF))),
          const SizedBox(height: 2),
          Text(label.toUpperCase(), style: GoogleFonts.raleway(
            fontSize: 9, letterSpacing: 1.5, color: const Color(0xFFC8B4FF).withOpacity(0.4))),
        ],
      ),
    ),
  );
}