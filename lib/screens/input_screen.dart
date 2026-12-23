import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/crop_info.dart';
import '../l10n/app_lang.dart';
import '../services/api_service.dart';
import '../services/local_store.dart';
import '../services/weather_service.dart';
import '../widgets/app_page.dart';
import '../widgets/lang_button.dart';
import '../widgets/weather_card.dart';
import 'result_screen.dart';

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _weatherLoading = false;

  final _nCtrl = TextEditingController();
  final _pCtrl = TextEditingController();
  final _kCtrl = TextEditingController();
  final _tempCtrl = TextEditingController();
  final _humCtrl = TextEditingController();
  final _phCtrl = TextEditingController();
  final _rainCtrl = TextEditingController();

  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _nCtrl.dispose();
    _pCtrl.dispose();
    _kCtrl.dispose();
    _tempCtrl.dispose();
    _humCtrl.dispose();
    _phCtrl.dispose();
    _rainCtrl.dispose();
    super.dispose();
  }

  // Validation with range check
  String? _validateField(String? v, String label, double min, double max) {
    if (v == null || v.isEmpty) return tr('required');
    final val = double.tryParse(v);
    if (val == null) return tr('not_number');
    if (!(val >= min && val <= max)) {
      return tr('out_of_range', {
        'f': label,
        'min': formatNumber(min),
        'max': formatNumber(max),
      });
    }
    return null;
  }

  Future<void> _predict() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      // Same order as readingKeys in crop_info.dart
      final readings = [
        for (final c in [
          _nCtrl, _pCtrl, _kCtrl, _tempCtrl, _humCtrl, _phCtrl, _rainCtrl
        ])
          double.parse(c.text),
      ];
      final result = await ApiService.predictCrop(readings);
      try {
        await LocalStore.addHistory(
            HistoryEntry(DateTime.now(), readings, result));
      } catch (_) {
        // The result still matters if it can't be saved.
      }

      if (mounted) {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (_, a, b) => ResultScreen(result: result, readings: readings),
            transitionsBuilder: (_, a, b, child) => SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 1),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
              child: child,
            ),
            transitionDuration: const Duration(milliseconds: 450),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Row(children: [
            const Text('⚠️ '),
            Expanded(
                child: Text(tr('unexpected'),
                    style: GoogleFonts.poppins(color: Colors.white))),
          ]),
          backgroundColor: const Color(0xFFB71C1C),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _fillWeather() async {
    setState(() => _weatherLoading = true);
    try {
      final w = await WeatherService.fetch(WeatherService.city.value);
      if (!mounted) return;
      _tempCtrl.text = w.avgTemp.toStringAsFixed(1);
      _humCtrl.text = w.avgHumidity.toStringAsFixed(0);
      _rainCtrl.text = w.rain90.toStringAsFixed(0);
      showMessage(context, tr('autofilled'));
    } catch (_) {
      if (mounted) showMessage(context, tr('weather_fail'), error: true);
    } finally {
      if (mounted) setState(() => _weatherLoading = false);
    }
  }

  Widget _buildField(
    TextEditingController ctrl,
    String label,
    String hint,
    String unit,
    String emoji,
    double min,
    double max, {
    String? rangeHint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.white),
        decoration: InputDecoration(
          labelText: '$emoji  $label',
          labelStyle: GoogleFonts.poppins(
              fontSize: 14, color: Colors.white70),
          hintText: hint,
          hintStyle:
              GoogleFonts.poppins(fontSize: 13, color: Colors.white38),
          suffixText: unit,
          suffixStyle: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF69F0AE),
              fontWeight: FontWeight.w600),
          helperText: rangeHint,
          helperStyle:
              GoogleFonts.poppins(fontSize: 11, color: Colors.white54),
          filled: true,
          fillColor: Colors.white.withOpacity(0.08),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                BorderSide(color: Colors.white.withOpacity(0.2)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
                color: Colors.white.withOpacity(0.2), width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
                color: Color(0xFF69F0AE), width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
                color: Color(0xFFFF5252), width: 1.5),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                const BorderSide(color: Color(0xFFFF5252), width: 2),
          ),
          errorStyle: GoogleFonts.poppins(
              fontSize: 11, color: const Color(0xFFFF8A80)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        validator: (v) => _validateField(v, label, min, max),
      ),
    );
  }

  Widget _buildSectionHeader(String emoji, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 20)),
          ),
          const SizedBox(width: 12),
          Text(title,
              style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
        ],
      ),
    );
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
            colors: [
              Color(0xFF0A3D0A),
              Color(0xFF1B5E20),
              Color(0xFF2E7D32),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom AppBar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.2)),
                        ),
                        child: const Icon(Icons.arrow_back,
                            color: Colors.white, size: 20),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(tr('input_title'),
                          style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                    ),
                    const LangButton(),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Content
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: Form(
                        key: _formKey,
                        child: SingleChildScrollView(
                          padding:
                              const EdgeInsets.fromLTRB(20, 0, 20, 30),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Info card
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color:
                                      Colors.white.withOpacity(0.1),
                                  borderRadius:
                                      BorderRadius.circular(16),
                                  border: const Border(
                                      left: BorderSide(
                                          color: Color(0xFF69F0AE),
                                          width: 4)),
                                ),
                                child: Row(
                                  children: [
                                    const Text('💡',
                                        style:
                                            TextStyle(fontSize: 22)),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        tr('input_info'),
                                        style: GoogleFonts.poppins(
                                            fontSize: 13,
                                            color: Colors.white70,
                                            height: 1.4),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),

                              _buildSectionHeader('🧪', tr('soil')),
                              _buildField(_nCtrl, tr('nitrogen'),
                                  tr('eg', {'v': '90'}), 'mg/kg', '🌿', 0, 140,
                                  rangeHint: tr('range', {'r': AppLang.ltr('0–140 mg/kg')})),
                              _buildField(_pCtrl, tr('phosphorus'),
                                  tr('eg', {'v': '42'}), 'mg/kg', '🪸', 5, 145,
                                  rangeHint: tr('range', {'r': AppLang.ltr('5–145 mg/kg')})),
                              _buildField(_kCtrl, tr('potassium'),
                                  tr('eg', {'v': '43'}), 'mg/kg', '⚗️', 5, 205,
                                  rangeHint: tr('range', {'r': AppLang.ltr('5–205 mg/kg')})),
                              _buildField(_phCtrl, tr('ph'),
                                  tr('eg', {'v': '6.5'}), 'pH', '🧬', 3.5, 9.5,
                                  rangeHint: tr('range', {'r': AppLang.ltr('3.5–9.5')})),
                              const SizedBox(height: 8),

                              _buildSectionHeader(
                                  '🌤️', tr('climate')),
                              ValueListenableBuilder<City>(
                                valueListenable: WeatherService.city,
                                builder: (context, city, _) => Row(children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: _weatherLoading
                                          ? null
                                          : _fillWeather,
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor:
                                            const Color(0xFF69F0AE),
                                        side: const BorderSide(
                                            color: Color(0xFF69F0AE)),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 14, horizontal: 12),
                                      ),
                                      icon: const Icon(
                                          Icons.cloud_download_outlined),
                                      label: Text(
                                          tr('autofill', {'c': city.label}),
                                          overflow: TextOverflow.ellipsis),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => showCityPicker(context),
                                    style: TextButton.styleFrom(
                                        foregroundColor: Colors.white70),
                                    child: Text(tr('change_city')),
                                  ),
                                ]),
                              ),
                              const SizedBox(height: 16),
                              _buildField(_tempCtrl, tr('temperature'),
                                  tr('eg', {'v': '25.0'}), '°C', '🌡️', 8, 44,
                                  rangeHint: tr('range', {'r': AppLang.ltr('8–44°C')})),
                              _buildField(_humCtrl, tr('humidity'),
                                  tr('eg', {'v': '80'}), '%', '💧', 14, 100,
                                  rangeHint: tr('range', {'r': AppLang.ltr('14–100%')})),
                              _buildField(_rainCtrl, tr('rainfall'),
                                  tr('eg', {'v': '200'}), 'mm', '🌧️', 20, 300,
                                  rangeHint: tr('range', {'r': AppLang.ltr('20–300 mm')})),
                              const SizedBox(height: 28),

                              SizedBox(
                                width: double.infinity,
                                height: 58,
                                child: ElevatedButton(
                                  onPressed:
                                      _isLoading ? null : _predict,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        const Color(0xFF4CAF50),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(16)),
                                    elevation: 0,
                                  ),
                                  child: _isLoading
                                      ? const SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2.5))
                                      : Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const Text('🌾 ',
                                                style: TextStyle(
                                                    fontSize: 20)),
                                            Text(
                                                tr('analyse'),
                                                style:
                                                    GoogleFonts.poppins(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight
                                                                .w700,
                                                        letterSpacing: AppLang.spacing(0.3))),
                                          ],
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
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
  }
}