import 'dart:math' as math;
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/crop_info.dart';
import '../l10n/app_lang.dart';
import '../services/local_store.dart';
import '../services/weather_service.dart';
import '../widgets/lang_button.dart';
import '../widgets/weather_card.dart';
import 'home_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isLoading = false;
  bool _obscurePass = true;

  // Live weather for the chosen city, and the last crop result on this device
  Weather? _weather;
  bool _weatherFailed = false;
  HistoryEntry? _lastResult;

  // Animation System variables
  late AnimationController _logoFloatCtrl;
  late AnimationController _leftPanelFloatCtrl;
  late AnimationController _rightPanelFloatCtrl;
  late AnimationController _shimmerCtrl;
  late AnimationController _npkCtrl;

  late Animation<double> _logoFloatAnim;
  late Animation<double> _leftFloatAnim;
  late Animation<double> _rightFloatAnim;
  late Animation<double> _shimmerAnim;
  late Animation<double> _npkAnim;

  @override
  void initState() {
    super.initState();

    // Top left logo micro-float
    _logoFloatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _logoFloatAnim = Tween<double>(begin: -4.0, end: 4.0).animate(
      CurvedAnimation(parent: _logoFloatCtrl, curve: Curves.easeInOut),
    );

    // Left Crop Card float
    _leftPanelFloatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);
    _leftFloatAnim = Tween<double>(begin: -6.0, end: 6.0).animate(
      CurvedAnimation(parent: _leftPanelFloatCtrl, curve: Curves.easeInOut),
    );

    // Right Login Card float
    _rightPanelFloatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _rightFloatAnim = Tween<double>(begin: 6.0, end: -6.0).animate(
      CurvedAnimation(parent: _rightPanelFloatCtrl, curve: Curves.easeInOut),
    );

    // Text shimmer effect
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    _shimmerAnim = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerCtrl, curve: Curves.easeInOut),
    );

    // Mineral progress bars transition
    _npkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _npkAnim = CurvedAnimation(parent: _npkCtrl, curve: Curves.easeOutCubic);

    _npkCtrl.forward();

    WeatherService.city.addListener(_loadWeather);
    _loadWeather();
    _loadLastResult();
  }

  Future<void> _loadWeather() async {
    final city = WeatherService.city.value;
    setState(() {
      _weather = null;
      _weatherFailed = false;
    });
    try {
      final weather = await WeatherService.fetch(city);
      // Ignore the answer if another city was picked meanwhile
      if (mounted && city == WeatherService.city.value) {
        setState(() => _weather = weather);
      }
    } catch (_) {
      if (mounted && city == WeatherService.city.value) {
        setState(() => _weatherFailed = true);
      }
    }
  }

  Future<void> _loadLastResult() async {
    final last = await LocalStore.lastResult();
    if (!mounted || last == null) return;
    setState(() => _lastResult = last);
    _npkCtrl.forward(from: 0);
  }

  @override
  void dispose() {
    WeatherService.city.removeListener(_loadWeather);
    _logoFloatCtrl.dispose();
    _leftPanelFloatCtrl.dispose();
    _rightPanelFloatCtrl.dispose();
    _shimmerCtrl.dispose();
    _npkCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: Colors.redAccent.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _login() async {
    if (_isLoading) return;
    if (!_emailCtrl.text.contains('@')) return _showError(tr('email_bad'));
    if (_passCtrl.text.trim().isEmpty) return _showError(tr('pass_req'));
    setState(() => _isLoading = true);
    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text.trim(),
      );
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (_, a, b) => const HomeScreen(),
            transitionsBuilder: (_, a, b, child) => FadeTransition(opacity: a, child: child),
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      }
    } on AuthException catch (e) {
      if (mounted) _showError(authError(e.message));
    } catch (_) {
      if (mounted) _showError(tr('unexpected'));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    AppLang.watch(context);
    final isWide = MediaQuery.of(context).size.width > 850;
    
    return Scaffold(
      backgroundColor: const Color(0xFF0C290C),
      body: Stack(
        children: [
          // Clear, vibrant and ultra-bright natural crop field texture background
          Positioned.fill(
            child: Image.network(
              'https://images.unsplash.com/photo-1500937386664-56d1dfef3854?q=80&w=1920&auto=format&fit=crop',
              fit: BoxFit.cover,
              // Without internet the dark green background stays
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          // Subtle green color overlay to maintain crisp UI legibility while keeping the bright landscape visible
          Positioned.fill(
            child: Container(
              color: const Color(0xFF071A0E).withOpacity(0.50),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Container(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTopHeader(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                      child: isWide ? _buildWideLayout() : _buildNarrowLayout(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── TOP FLOATING BRAND HEADER ──────────────────────────────────────────────
  Widget _buildTopHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 16),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: _logoFloatAnim,
            builder: (_, child) => Transform.translate(
              offset: Offset(0, _logoFloatAnim.value),
              child: child,
            ),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF81C784), Color(0xFF1B5E20)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4CAF50).withOpacity(0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(child: Text('🌾', style: TextStyle(fontSize: 22))),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'AgriSmart',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: AppLang.spacing(0.5),
                  ),
                ),
                Text(
                  tr('tagline'),
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const LangButton(),
        ],
      ),
    );
  }

  // ── DESKTOP SPLIT CONTAINER ────────────────────────────────────────────────
  Widget _buildWideLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Panel (Independent float mapping)
        Expanded(
          flex: 12,
          child: AnimatedBuilder(
            animation: _leftFloatAnim,
            builder: (_, child) => Transform.translate(
              offset: Offset(0, _leftFloatAnim.value),
              child: child,
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 440),
                margin: const EdgeInsets.only(top: 20),
                child: FadeInLeft(
                  duration: const Duration(milliseconds: 800),
                  child: _buildDashboardCard(),
                ),
              ),
            ),
          ),
        ),
        
        // Mid Separation Anchor Line
        Container(
          width: 1.5,
          height: 480,
          margin: const EdgeInsets.symmetric(horizontal: 32),
          color: Colors.white.withOpacity(0.15),
        ),

        // Right Panel (Reverse sync float mapping)
        Expanded(
          flex: 11,
          child: AnimatedBuilder(
            animation: _rightFloatAnim,
            builder: (_, child) => Transform.translate(
              offset: Offset(0, _rightFloatAnim.value),
              child: child,
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 390),
                margin: const EdgeInsets.only(top: 40),
                child: FadeInRight(
                  duration: const Duration(milliseconds: 800),
                  delay: const Duration(milliseconds: 200),
                  child: _buildLoginCard(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNarrowLayout() {
    return Column(
      children: [
        FadeInUp(
          duration: const Duration(milliseconds: 700),
          child: _buildDashboardCard(),
        ),
        const SizedBox(height: 24),
        FadeInUp(
          duration: const Duration(milliseconds: 700),
          delay: const Duration(milliseconds: 200),
          child: _buildLoginCard(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  // ── CROP HUB DATA PANEL (Premium White Glassmorphic Frame) ──────────────────
  Widget _buildDashboardCard() {
    const good = Color(0xFFB9F6CA);
    const cold = Color(0xFF80D8FF);
    const hot = Color(0xFFFF8A80);

    final weather = _weather;
    final temp = weather?.soilTemp ?? weather?.nowTemp;
    final humidity = weather?.nowHumidity;
    final waiting = _weatherFailed ? tr('tap_retry') : tr('loading');

    final (tempStatus, tempColor) = temp == null
        ? (waiting, Colors.white70)
        : temp < 20
            ? (tr('st_cool'), cold)
            : temp > 28
                ? (tr('st_hot'), hot)
                : (tr('st_ideal'), good);
    final (humStatus, humColor) = humidity == null
        ? (waiting, Colors.white70)
        : humidity < 40
            ? (tr('st_low'), cold)
            : humidity > 80
                ? (tr('st_high'), hot)
                : (tr('st_optimum'), good);

    // Until there is a saved result, show the dataset's first row as an example
    final last = _lastResult;
    final npk = last?.readings ?? const [90.0, 42.0, 43.0];
    final crop = last?.result.recommendedCrop ?? 'rice';
    final confidence = last?.result.confidence ?? 94.1;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18), // Clean white glassmorphic container frame
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('🌱', style: TextStyle(fontSize: 13)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  tr('hub'),
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              Flexible(
                child: TextButton.icon(
                  onPressed: () => showCityPicker(context),
                  style: TextButton.styleFrom(foregroundColor: good),
                  icon: const Icon(Icons.location_on_rounded, size: 16),
                  label: Text(
                    WeatherService.city.value.label,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Custom Arc Temperature Gauge Segment
          _tile(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tr(weather != null && weather.soilTemp == null ? 'air_temp' : 'soil_temp'),
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    SizedBox(
                      width: 90,
                      height: 50,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 10, end: temp ?? 10),
                        duration: const Duration(milliseconds: 1400),
                        curve: Curves.easeOutBack,
                        builder: (_, value, __) => CustomPaint(
                          painter: LoginScreenGaugePainter(temperatureValue: value),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                temp == null ? '--' : AppLang.ltr('${temp.round()}°C'),
                                style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: GestureDetector(
                                  onTap: _weatherFailed ? _loadWeather : null,
                                  child: _badge(tempStatus, tempColor),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            tr('ideal', {'r': AppLang.ltr('20°C–28°C')}),
                            style: GoogleFonts.poppins(fontSize: 10, color: Colors.white60, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Humidity Indicator Layout
          _tile(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '💧 ${tr('humidity')}',
                      style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      humidity == null ? '--' : AppLang.ltr('${humidity.round()}% rH'),
                      style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: (humidity ?? 0) / 100),
                    duration: const Duration(milliseconds: 1400),
                    curve: Curves.easeOutCubic,
                    builder: (_, value, __) => LinearProgressIndicator(
                      value: value,
                      backgroundColor: Colors.white.withOpacity(0.12),
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF40C4FF)),
                      minHeight: 5,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(tr('status'), style: GoogleFonts.poppins(fontSize: 9, color: Colors.white54)),
                    Text(
                      '● $humStatus',
                      style: GoogleFonts.poppins(fontSize: 10, color: humColor, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Fertilization Minerals Progress Grid
          _tile(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tr(last == null ? 'npk_example' : 'npk_last'),
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                AnimatedBuilder(
                  animation: _npkAnim,
                  builder: (_, __) => Column(
                    children: [
                      _npkRow('N', npk[0], 140, const Color(0xFFB9F6CA)),
                      const SizedBox(height: 6),
                      _npkRow('P', npk[1], 145, const Color(0xFF80D8FF)),
                      const SizedBox(height: 6),
                      _npkRow('K', npk[2], 205, const Color(0xFFFFE082)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Match Recommendation Section
          _tile(
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(cropInfo(crop)?.emoji ?? '🍃', style: const TextStyle(fontSize: 18)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        tr(last == null ? 'match_example' : 'match_last'),
                        style: GoogleFonts.poppins(fontSize: 10, color: Colors.white54, fontWeight: FontWeight.w500),
                      ),
                      Text(
                        tr('match_for', {
                          'p': AppLang.ltr('${confidence.round()}%'),
                          'c': cropName(crop),
                        }),
                        style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: const Color(0xFFB9F6CA)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── CORE LOGIN CARD CONTEXT ────────────────────────────────────────────────
  Widget _buildLoginCard() {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18), // Clean white glassmorphic container frame
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _shimmerAnim,
            builder: (_, __) => ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: const [Colors.white, Color(0xFFB9F6CA), Colors.white],
                stops: [
                  (_shimmerAnim.value - 0.3).clamp(0.0, 1.0),
                  _shimmerAnim.value.clamp(0.0, 1.0),
                  (_shimmerAnim.value + 0.3).clamp(0.0, 1.0),
                ],
              ).createShader(bounds),
              child: Text(
                tr('welcome'),
                style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            tr('signin_sub'),
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white60, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 24),
          _field(
            ctrl: _emailCtrl,
            hint: tr('email'),
            icon: Icons.alternate_email,
            keyboard: TextInputType.emailAddress,
          ),
          const SizedBox(height: 14),
          _field(
            ctrl: _passCtrl,
            hint: tr('password'),
            icon: Icons.lock_outline,
            obscure: _obscurePass,
            suffix: IconButton(
              icon: Icon(
                _obscurePass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: Colors.white60,
                size: 18,
              ),
              onPressed: () => setState(() => _obscurePass = !_obscurePass),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _login,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B5E20),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 3,
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                    )
                  : Text(tr('signin'), style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupScreen())),
              child: RichText(
                text: TextSpan(
                  text: tr('no_account'),
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.white60, fontWeight: FontWeight.w500),
                  children: [
                    TextSpan(
                      text: tr('signup'),
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: const Color(0xFFB9F6CA),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── AUXILIARY FRAME TILES ──────────────────────────────────────────────────
  Widget _tile({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: child,
    );
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.45)),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(fontSize: 9, color: color, fontWeight: FontWeight.w600),
      ),
    );
  }

  // The bar shows the reading against the highest value in the dataset
  Widget _npkRow(String label, double reading, double max, Color color) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(color: color.withOpacity(0.25), shape: BoxShape.circle),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.w900, color: color),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: (reading / max).clamp(0.0, 1.0) * _npkAnim.value,
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 5,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          formatNumber(reading),
          style: GoogleFonts.poppins(fontSize: 10, color: Colors.white70, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _field({
    required TextEditingController ctrl,
    required String hint,
    required IconData icon,
    TextInputType? keyboard,
    bool obscure = false,
    Widget? suffix,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboard,
      obscureText: obscure,
      onSubmitted: (_) => _login(),
      style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(color: Colors.white38, fontSize: 13),
        prefixIcon: Icon(icon, color: Colors.white60, size: 18),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white.withOpacity(0.08),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFB9F6CA), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    );
  }
}

// ── UNIQUE TEMPERATURE GAUGE PAINTER ─────────────────────────────────────────
class LoginScreenGaugePainter extends CustomPainter {
  final double temperatureValue;
  LoginScreenGaugePainter({required this.temperatureValue});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2 - 4;

    final paintTrack = Paint()
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Cold Range Arc (Blue)
    paintTrack.color = const Color(0xFF40C4FF).withOpacity(0.4);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), math.pi, math.pi * 0.3, false, paintTrack);

    // Ideal Range Arc (Green)
    paintTrack.color = const Color(0xFFB9F6CA);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), math.pi * 1.3, math.pi * 0.4, false, paintTrack);

    // Hot Range Arc (Red)
    paintTrack.color = const Color(0xFFFF5252).withOpacity(0.4);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), math.pi * 1.7, math.pi * 0.3, false, paintTrack);

    // Needle pointing mapping angles
    double minTemp = 10.0;
    double maxTemp = 40.0;
    double percentage = ((temperatureValue - minTemp) / (maxTemp - minTemp)).clamp(0.0, 1.0);
    double needleAngle = math.pi + (percentage * math.pi);

    final paintNeedle = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final needleLength = radius - 6;
    final needleEnd = Offset(
      center.dx + needleLength * math.cos(needleAngle),
      center.dy + needleLength * math.sin(needleAngle),
    );

    canvas.drawLine(center, needleEnd, paintNeedle);
    canvas.drawCircle(center, 4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant LoginScreenGaugePainter oldDelegate) =>
      oldDelegate.temperatureValue != temperatureValue;
}