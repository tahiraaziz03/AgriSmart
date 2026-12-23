import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/crop_info.dart';
import '../l10n/app_lang.dart';
import '../services/local_store.dart';
import '../widgets/app_page.dart';
import '../widgets/charts.dart';
import '../widgets/lang_button.dart';
import 'result_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<HistoryEntry> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    List<HistoryEntry> history;
    try {
      history = await LocalStore.history();
    } catch (_) {
      history = [];
    }
    if (!mounted) return;
    setState(() {
      _history = history;
      _isLoading = false;
    });
  }

  Future<void> _clearHistory() async {
    await LocalStore.clearHistory();
    _loadHistory();
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    
    if (diff.inMinutes < 1) return tr('just_now');
    if (diff.inMinutes < 60) return tr('min_ago', {'n': '${diff.inMinutes}'});
    if (diff.inHours < 24) return tr('hour_ago', {'n': '${diff.inHours}'});
    return formatDate(dt);
  }

  @override
  Widget build(BuildContext context) {
    AppLang.watch(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      appBar: AppBar(
        title: Text(tr('history'),
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        actions: [
          const LangButton(),
          if (_history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(tr('clear')),
                    content: Text(tr('clear_ask')),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(tr('cancel')),
                      ),
                      TextButton(
                        onPressed: () {
                          _clearHistory();
                          Navigator.pop(context);
                        },
                        child: Text(tr('delete'),
                            style: const TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _history.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('📋', style: TextStyle(fontSize: 60)),
                      const SizedBox(height: 16),
                      Text(tr('history_empty'),
                          style: GoogleFonts.poppins(
                              fontSize: 18,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      Text(tr('history_empty_sub'),
                          style: GoogleFonts.poppins(
                              fontSize: 13, color: Colors.grey.shade500)),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ..._buildCharts(),
                    // Newest first
                    for (final entry in _history.reversed)
                      _buildEntry(entry),
                  ],
                ),
    );
  }

  List<Widget> _buildCharts() {
    final counts = <String, int>{};
    for (final e in _history) {
      final name = cropName(e.result.recommendedCrop);
      counts[name] = (counts[name] ?? 0) + 1;
    }
    final recent = _history.length > 15
        ? _history.sublist(_history.length - 15)
        : _history;
    LineSeries line(int i, Color color) => LineSeries(
        tr(readingKeys[i]), color, [for (final e in recent) e.readings[i]]);

    return [
      AppCard(title: tr('most_suggested'), child: BarList(values: counts)),
      AppCard(
        title: tr('npk_trend'),
        child: LineChart(series: [
          line(0, const Color(0xFF2E7D32)),
          line(1, const Color(0xFFE65100)),
          line(2, const Color(0xFF1565C0)),
        ]),
      ),
    ];
  }

  Widget _buildEntry(HistoryEntry entry) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              ResultScreen(result: entry.result, readings: entry.readings),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                cropInfo(entry.result.recommendedCrop)?.emoji ?? '🌱',
                style: const TextStyle(fontSize: 28),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cropName(entry.result.recommendedCrop).toUpperCase(),
                    style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1B5E20)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppLang.ltr(
                          'N:${entry.readings[0].toInt()} P:${entry.readings[1].toInt()} K:${entry.readings[2].toInt()}'),
                    style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatDate(entry.date),
                    style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: Colors.grey.shade400),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF2E7D32),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${entry.result.confidence.toStringAsFixed(0)}%',
                style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}