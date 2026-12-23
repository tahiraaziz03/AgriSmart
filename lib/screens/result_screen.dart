import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/crop_info.dart';
import '../data/fertilizer.dart';
import '../l10n/app_lang.dart';
import '../models/crop_result.dart';
import '../widgets/lang_button.dart';

class ResultScreen extends StatelessWidget {
  final CropResult result;

  /// The seven values the farmer entered, in the order of readingKeys.
  final List<double> readings;

  const ResultScreen(
      {super.key, required this.result, required this.readings});

  @override
  Widget build(BuildContext context) {
    AppLang.watch(context);
    final info = cropInfo(result.recommendedCrop);
    final name = info?.name ?? result.recommendedCrop;
    final checks = info?.check(readings) ?? const <ReadingCheck>[];
    final suitable =
        checks.where((c) => c.status == ReadingStatus.ok).length;

    // Premium Emerald & Mint Fresh Color Palette
    const primaryDeep = Color(0xFF004D40); // Deep Teal Green
    const accentMint = Color(0xFF00BFA5);  // Vibrant Mint
    const bgLight = Color(0xFFF0F7F6);     // Premium Soft Background

    return Scaffold(
      backgroundColor: bgLight,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [primaryDeep, bgLight],
            stops: [0.35, 0.35],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                children: [
                  // App Bar Section
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(tr('result_title'),
                            style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.white)),
                        ),
                        const LangButton(),
                      ],
                    ),
                  ),
                  
                  // Main Content Card
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: primaryDeep.withOpacity(0.06),
                            blurRadius: 30,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 🌟 ENHANCED EMOJI DISPLAY WITH NESTED GLASS CONTAINER
                            Center(
                              child: Column(
                                children: [
                                  Container(
                                    width: 130,
                                    height: 130,
                                    decoration: BoxDecoration(
                                      color: bgLight,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: accentMint.withOpacity(0.3), width: 3),
                                      boxShadow: [
                                        BoxShadow(
                                          color: accentMint.withOpacity(0.15),
                                          blurRadius: 20,
                                          spreadRadius: 2,
                                        )
                                      ]
                                    ),
                                    child: Center(
                                      child: Text(
                                        info?.emoji ?? '🍃',
                                        style: const TextStyle(fontSize: 64), // Slightly smaller to fit perfectly inside the circle
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    name,
                                    style: GoogleFonts.poppins(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      color: primaryDeep,
                                      letterSpacing: AppLang.spacing(1.5),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: accentMint.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                    child: Text(
                                      '${tr('ai_match')}: ${result.confidence.toStringAsFixed(1)}%',
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        color: primaryDeep,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            if (result.offline) ...[
                              const SizedBox(height: 10),
                              Center(
                                child: Text(tr('offline_result'),
                                    style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: Colors.grey.shade700)),
                              ),
                            ],
                            if (result.confidence < 50) ...[
                              const SizedBox(height: 16),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF3E0),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text('⚠️ ${tr('low_conf')}',
                                    style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        height: 1.6,
                                        color: const Color(0xFFBF360C))),
                              ),
                            ],

                            // Why this crop
                            if (checks.isNotEmpty) ...[
                              const SizedBox(height: 24),
                              const Divider(color: Color(0xFFE0F2F1)),
                              const SizedBox(height: 16),
                              Text('💡 ${tr('why', {'c': name})}',
                                  style: GoogleFonts.poppins(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: primaryDeep)),
                              const SizedBox(height: 6),
                              Text(tr('why_sub', {'n': '$suitable'}),
                                  style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      height: 1.6,
                                      color: Colors.grey.shade700)),
                              const SizedBox(height: 12),
                              ...checks.map(_buildReason),
                            ],

                            const SizedBox(height: 24),
                            const Divider(color: Color(0xFFE0F2F1)),
                            const SizedBox(height: 16),

                            _buildFertilizer(checks),
                            const SizedBox(height: 24),

                            // 🌾 FARMING GUIDE SECTION
                            Text(tr('guide'),
                                style: GoogleFonts.poppins(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: primaryDeep,
                                )),
                            const SizedBox(height: 14),
                            
                            // Harvesting Time Widget
                            Row(
                              children: [
                                const Icon(Icons.calendar_today_rounded, color: accentMint, size: 20),
                                const SizedBox(width: 10),
                                Text(tr('harvest'),
                                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey.shade600)),
                                const Spacer(),
                                Text(info?.duration ?? '-',
                                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: primaryDeep)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            
                            // Step by Step Instructions
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: bgLight,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: accentMint.withOpacity(0.2)),
                              ),
                              child: Text(
                                info?.guide ?? '-',
                                style: GoogleFonts.poppins(fontSize: 13, height: 1.6, color: Colors.teal.shade900),
                              ),
                            ),

                            const SizedBox(height: 24),
                            const Divider(color: Color(0xFFE0F2F1)),
                            const SizedBox(height: 16),
                            
                            // Top 3 Matches Section
                            Text(tr('top3'),
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: primaryDeep,
                                )),
                            const SizedBox(height: 12),
                            if (result.top3.isNotEmpty)
                              ...result.top3.asMap().entries.map((e) {
                                final rank = e.key + 1;
                                final crop = e.value;
                                final isFirst = rank == 1;
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: isFirst ? const Color(0xFFE0F2F1) : Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(16),
                                    border: isFirst ? Border.all(color: accentMint, width: 1.5) : null,
                                  ),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 14,
                                        backgroundColor: isFirst ? primaryDeep : Colors.grey.shade300,
                                        child: Text('$rank', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                                      ),
                                      const SizedBox(width: 14),
                                      
                                      // 🌟 MINI EMOJI BOX FOR ALTERNATIVES
                                      Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4)
                                          ]
                                        ),
                                        child: Text(cropInfo(crop.crop)?.emoji ?? '🍃', style: const TextStyle(fontSize: 22)),
                                      ),
                                      
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(cropInfo(crop.crop)?.name ?? crop.crop,
                                                style: GoogleFonts.poppins(
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 15,
                                                    color: primaryDeep)),
                                            Text(
                                                tr('match_n', {
                                                  'n':
                                                      '${cropInfo(crop.crop)?.suitableCount(readings) ?? 0}'
                                                }),
                                                style: GoogleFonts.poppins(
                                                    fontSize: 11,
                                                    color:
                                                        Colors.grey.shade600)),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        '${crop.confidence.toStringAsFixed(1)}%',
                                        style: GoogleFonts.poppins(
                                          color: primaryDeep,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            
                            const SizedBox(height: 24),
                            
                            // Action Button
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.popUntil(context, (route) => route.isFirst);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryDeep,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16)),
                                  elevation: 0,
                                ),
                                child: Text(tr('again'),
                                    style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: AppLang.spacing(0.5))),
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
          ),
        ),
      ),
    );
  }

  Widget _buildFertilizer(List<ReadingCheck> checks) {
    final plan = fertilizerPlan(result.recommendedCrop, checks);
    final small = GoogleFonts.poppins(
        fontSize: 12, height: 1.6, color: Colors.grey.shade700);

    Widget row(String key, double amount) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            Expanded(
                child: Text(tr(key), style: GoogleFonts.poppins(fontSize: 14))),
            Text(amount == amount.roundToDouble()
                    ? amount.toStringAsFixed(0)
                    : '$amount',
                style: GoogleFonts.poppins(
                    fontSize: 16, fontWeight: FontWeight.w700)),
          ]),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(tr('fert'),
            style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF004D40))),
        const SizedBox(height: 8),
        if (plan == null)
          Text(tr('fert_none'), style: small)
        else ...[
          Text(tr(plan.perTree ? 'fert_tree' : 'fert_acre'), style: small),
          row('dap', plan.dap),
          row('urea', plan.urea),
          if (plan.sop > 0) row('sop', plan.sop),
          const SizedBox(height: 6),
          Text(tr('fert_note'), style: small),
        ],
      ],
    );
  }

  Widget _buildReason(ReadingCheck check) {
    final ok = check.status == ReadingStatus.ok;
    final color = ok ? const Color(0xFF2E7D32) : const Color(0xFFE65100);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ok ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(ok ? Icons.check_circle_rounded : Icons.error_outline_rounded,
              color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${tr(check.key)}: ${formatNumber(check.value)}',
                    style: GoogleFonts.poppins(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                Text(tr(check.status.name, {'r': check.range}),
                    style: GoogleFonts.poppins(fontSize: 12, color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
