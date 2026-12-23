import 'dart:math' as math;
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
      floatingActionButton: const _BotButton(),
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
                                            child: Image.asset('assets/logo.png'),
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
                                      child: Column(
                                        children: [
                                          _buildTool(
                                            icon: const Icon(Icons.photo_camera_rounded,
                                                color: Color(0xFF80D8FF), size: 28),
                                            color: const Color(0xFF80D8FF),
                                            titleKey: 'scan_leaf',
                                            subtitleKey: 'scan_leaf_sub',
                                            screen: const DiseaseScreen(),
                                          ),
                                          const SizedBox(height: 12),
                                          _buildTool(
                                            icon: const Center(
                                                child: Text('💰', style: TextStyle(fontSize: 26))),
                                            color: const Color(0xFFFFE082),
                                            titleKey: 'mandi',
                                            subtitleKey: 'mandi_sub',
                                            screen: const MandiScreen(),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Room so the AI Bot button doesn't cover the last card
                                    const SizedBox(height: 90),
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

  Widget _buildTool({
    required Widget icon,
    required Color color,
    required String titleKey,
    required String subtitleKey,
    required Widget screen,
  }) {
    return Material(
      color: Colors.white.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: color.withOpacity(0.5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => screen)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withOpacity(0.2),
                ),
                child: icon,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr(titleKey),
                        style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                    Text(tr(subtitleKey),
                        style: GoogleFonts.poppins(
                            fontSize: 12, color: Colors.white70)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, color: color, size: 22),
            ],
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

/// Floating AI chat button: glowing rings, a gently nodding farmer and a
/// "typing" bubble, so it reads as a chat bot without any text.
class _BotButton extends StatefulWidget {
  const _BotButton();

  @override
  State<_BotButton> createState() => _BotButtonState();
}

class _BotButtonState extends State<_BotButton>
    with SingleTickerProviderStateMixin {
  static const _mint = Color(0xFF69F0AE);

  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Widget _ring(double phase) {
    final p = (_ctrl.value + phase) % 1.0;
    return Positioned.fill(
      child: IgnorePointer(
        child: Transform.scale(
          scale: 1 + p * 0.5,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _mint.withOpacity((1 - p) * 0.35),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dot(int i) {
    final wave = math.sin((_ctrl.value * 2 - i * 0.15) * 2 * math.pi);
    return Transform.translate(
      offset: Offset(0, -3 * math.max(0.0, wave)),
      child: Container(
        width: 5,
        height: 5,
        margin: const EdgeInsets.symmetric(horizontal: 1.5),
        decoration: const BoxDecoration(color: _mint, shape: BoxShape.circle),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    AppLang.watch(context);
    return Padding(
      padding: const EdgeInsets.all(10), // room for the rings
      child: SizedBox(
        width: 76,
        height: 76,
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) => Stack(
            clipBehavior: Clip.none,
            children: [
              _ring(0),
              _ring(0.5),
              Positioned.fill(
                child: FloatingActionButton(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const ChatScreen())),
                  tooltip: tr('chatbot_sub'),
                  backgroundColor: Colors.white,
                  elevation: 8,
                  shape: const CircleBorder(
                    side: BorderSide(color: _mint, width: 3),
                  ),
                  child: Transform.rotate(
                    angle: 0.07 * math.sin(_ctrl.value * 2 * math.pi),
                    child: Image.asset('assets/farmer.png',
                        width: 64, height: 64),
                  ),
                ),
              ),
              PositionedDirectional(
                top: -8,
                end: -8,
                child: IgnorePointer(
                  child: Container(
                    height: 24,
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A3D0A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [_dot(0), _dot(1), _dot(2)],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}