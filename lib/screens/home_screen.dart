import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart'; // Premium animations package
import 'package:supabase_flutter/supabase_flutter.dart';
import '../l10n/app_lang.dart';
import '../widgets/lang_button.dart';
import 'chat_screen.dart';
import 'disease_screen.dart';
import 'history_screen.dart';
import 'input_screen.dart';
import 'login_screen.dart';
import 'mandi_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  // Floating animation controller for the central crop icon
  late AnimationController _floatCtrl;
  late Animation<double> _floatAnim;

  @override
  void initState() {
    super.initState();

    // Soft floating animation setup (Up & Down movement)
    _floatCtrl = AnimationController(
      vsync: this, 
      duration: const Duration(seconds: 3)
    )..repeat(reverse: true);

    _floatAnim = Tween<double>(begin: -10, end: 10).animate(
      CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut)
    );
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    super.dispose();
  }

  String _getUserName() {
    final user = Supabase.instance.client.auth.currentUser;
    final name = user?.userMetadata?['full_name'] as String?;
    return name ?? user?.email?.split('@')[0] ?? tr('farmer');
  }

  Future<void> _logout() async {
    try {
      await Supabase.instance.client.auth.signOut();
    } catch (_) {
      // The local session is cleared even if the server can't be reached.
    }
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    AppLang.watch(context);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0A3D0A), Color(0xFF1B5E20), Color(0xFF388E3C)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        // 🟢 TOP BAR SECTION (Fade in from top)
                        FadeInDown(
                          duration: const Duration(milliseconds: 600),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(tr('good_day'),
                                        style: GoogleFonts.poppins(
                                            fontSize: 13,
                                            color: Colors.white60)),
                                    Text(_getUserName(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                            letterSpacing: AppLang.spacing(0.5))),
                                  ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    const LangButton(),
                                    const SizedBox(width: 8),
                                    _iconBtn(Icons.history, () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) => const HistoryScreen()),
                                    )),
                                    const SizedBox(width: 8),
                                    _iconBtn(Icons.logout, _logout),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        // 🌾 MAIN LAYER CONTENT
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 500),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // 1. Floating Logo (Premium Cinematic bounce/fade entry)
                                    FadeInDown(
                                      duration: const Duration(milliseconds: 800),
                                      delay: const Duration(milliseconds: 200),
                                      child: AnimatedBuilder(
                                        animation: _floatAnim,
                                        builder: (_, __) => Transform.translate(
                                          offset: Offset(0, _floatAnim.value),
                                          child: Container(
                                            width: 120,
                                            height: 120,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient: const LinearGradient(
                                                colors: [Color(0xFF81C784), Color(0xFF2E7D32)],
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: const Color(0xFF4CAF50).withOpacity(0.5),
                                                  blurRadius: 35,
                                                  spreadRadius: 6,
                                                ),
                                              ],
                                            ),
                                            child: const Center(
                                              child: Text('🌾', style: TextStyle(fontSize: 56)),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 35),

                                    // 2. Animated Headings
                                    FadeInUp(
                                      duration: const Duration(milliseconds: 700),
                                      delay: const Duration(milliseconds: 400),
                                      child: Text(
                                        tr('home_title'),
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.poppins(
                                          fontSize: 32,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                          height: 1.25,
                                          letterSpacing: AppLang.spacing(0.3),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    FadeInUp(
                                      duration: const Duration(milliseconds: 700),
                                      delay: const Duration(milliseconds: 500),
                                      child: Text(
                                        tr('tagline'),
                                        style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            color: Colors.white60,
                                            letterSpacing: AppLang.spacing(0.5)),
                                      ),
                                    ),
                                    const SizedBox(height: 40),

                                    // 3. Stats Row (Slides in beautifully from left)
                                    FadeInLeft(
                                      duration: const Duration(milliseconds: 800),
                                      delay: const Duration(milliseconds: 600),
                                      child: Row(
                                        children: [
                                          _buildStatCard('22', tr('crops'), '🌽'),
                                          const SizedBox(width: 12),
                                          _buildStatCard('99.5%', tr('accuracy'), '🎯'),
                                          const SizedBox(width: 12),
                                          _buildStatCard('AI', tr('powered'), '🤖'),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 35),

                                    // 4. Main Action Pulse Button (Slides up at the end)
                                    FadeInUp(
                                      duration: const Duration(milliseconds: 800),
                                      delay: const Duration(milliseconds: 800),
                                      child: SizedBox(
                                        width: double.infinity,
                                        height: 62,
                                        child: ElevatedButton(
                                          onPressed: () => Navigator.push(
                                            context,
                                            PageRouteBuilder(
                                              pageBuilder: (_, a, b) => const InputScreen(),
                                              transitionsBuilder: (_, a, b, child) => SlideTransition(
                                                position: Tween<Offset>(
                                                  begin: Offset(AppLang.isUrdu ? -1 : 1, 0),
                                                  end: Offset.zero,
                                                ).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
                                                child: child,
                                              ),
                                              transitionDuration: const Duration(milliseconds: 400),
                                            ),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(0xFF4CAF50),
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(20)),
                                            elevation: 4,
                                            shadowColor: Colors.black26,
                                          ),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              const Text('🌾 ', style: TextStyle(fontSize: 22)),
                                              Text(tr('get_rec'),
                                                  style: GoogleFonts.poppins(
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.w700,
                                                      letterSpacing: AppLang.spacing(0.3))),
                                              const SizedBox(width: 8),
                                              const Icon(Icons.arrow_forward_rounded, size: 22),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),

                                    // 5. More tools
                                    FadeInUp(
                                      duration: const Duration(milliseconds: 800),
                                      delay: const Duration(milliseconds: 1000),
                                      child: Row(
                                        children: [
                                          _buildTool('💬', 'chatbot', const ChatScreen()),
                                          const SizedBox(width: 12),
                                          _buildTool('🍂', 'disease', const DiseaseScreen()),
                                          const SizedBox(width: 12),
                                          _buildTool('💰', 'mandi', const MandiScreen()),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }

  Widget _buildTool(String emoji, String titleKey, Widget screen) {
    return Expanded(
      child: Material(
        color: Colors.white.withOpacity(0.14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: Colors.white.withOpacity(0.25)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => screen)),
          child: SizedBox(
            height: 104,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 26)),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(tr(titleKey),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label, String emoji) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 6),
            Text(value,
                style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
            Text(label,
                style: GoogleFonts.poppins(fontSize: 12, color: Colors.white60)),
          ],
        ),
      ),
    );
  }
}