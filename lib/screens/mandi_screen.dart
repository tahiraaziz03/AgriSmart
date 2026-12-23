import 'package:flutter/material.dart';
import '../data/crop_info.dart';
import '../l10n/app_lang.dart';
import '../models/mandi.dart';
import '../services/local_store.dart';
import '../widgets/app_page.dart';
import '../widgets/charts.dart';

/// Works from prices the farmer enters: trend, next-month estimate and profit.
class MandiScreen extends StatefulWidget {
  const MandiScreen({super.key});

  @override
  State<MandiScreen> createState() => _MandiScreenState();
}

class _MandiScreenState extends State<MandiScreen> {
  final _priceCtrl = TextEditingController();
  final _yieldCtrl = TextEditingController();
  final _costCtrl = TextEditingController();
  Map<String, MandiCrop> _crops = {};
  String _crop = 'rice';
  DateTime _date = DateTime.now();

  MandiCrop get _current => _crops[_crop] ?? const MandiCrop();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _priceCtrl.dispose();
    _yieldCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final crops = await LocalStore.mandi();
      if (!mounted) return;
      setState(() => _crops = crops);
      _fillFarm();
    } catch (_) {
      // Start empty.
    }
  }

  void _fillFarm() {
    String text(double v) => v > 0 ? formatNumber(v) : '';
    _yieldCtrl.text = text(_current.yieldPerAcre);
    _costCtrl.text = text(_current.costPerAcre);
  }

  Future<void> _save(MandiCrop crop) async {
    setState(() => _crops = {..._crops, _crop: crop});
    await LocalStore.saveMandi(_crops);
  }

  void _addPrice() {
    final price = double.tryParse(_priceCtrl.text.trim());
    if (price == null || !(price > 0 && price < 1000000)) {
      showMessage(context, tr('not_number'), error: true);
      return;
    }
    _priceCtrl.clear();
    _save(_current.withPrice(PriceEntry(_date, price)));
  }

  void _saveFarm() {
    final yieldPerAcre = double.tryParse(_yieldCtrl.text.trim());
    final cost = double.tryParse(_costCtrl.text.trim());
    if (yieldPerAcre == null ||
        cost == null ||
        !(yieldPerAcre > 0 && yieldPerAcre < 100000) ||
        !(cost >= 0 && cost < 100000000)) {
      showMessage(context, tr('not_number'), error: true);
      return;
    }
    _save(_current.withFarm(yieldPerAcre, cost));
    showMessage(context, tr('saved'));
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  String _rupees(double v) => AppLang.ltr('Rs ${v.toStringAsFixed(0)}');

  Widget _number(TextEditingController ctrl, String label) => TextField(
        controller: ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
            labelText: label, border: const OutlineInputBorder()),
      );

  @override
  Widget build(BuildContext context) {
    AppLang.watch(context);
    final current = _current;
    final forecast = current.forecast;
    final ranking = [
      for (final e in _crops.entries)
        if (e.value.profitPerAcre != null) e,
    ]..sort(
        (a, b) => b.value.profitPerAcre!.compareTo(a.value.profitPerAcre!));

    return AppPage(
      title: tr('mandi'),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
              child:
                  Text(tr('mandi_intro'), style: const TextStyle(height: 1.6))),
          AppCard(
            title: tr('add_price'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButton<String>(
                  value: _crop,
                  isExpanded: true,
                  items: [
                    for (final key in cropKeys)
                      DropdownMenuItem(value: key, child: Text(cropName(key))),
                  ],
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => _crop = v);
                    _fillFarm();
                  },
                ),
                const SizedBox(height: 12),
                _number(_priceCtrl, tr('price')),
                TextButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_month_rounded),
                  label: Text(formatDate(_date)),
                ),
                FilledButton(onPressed: _addPrice, child: Text(tr('add'))),
              ],
            ),
          ),
          if (current.prices.isNotEmpty)
            AppCard(
              title: '${cropName(_crop)}: ${tr('price_trend')}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LineChart(series: [
                    LineSeries(tr('price'), const Color(0xFF2E7D32),
                        [for (final p in current.prices) p.price]),
                  ]),
                  const SizedBox(height: 12),
                  Text(
                    forecast == null
                        ? tr('need_prices')
                        : tr('forecast', {'p': _rupees(forecast)}),
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, height: 1.6),
                  ),
                  TextButton.icon(
                    onPressed: () => _save(MandiCrop(
                      prices: current.prices
                          .sublist(0, current.prices.length - 1),
                      yieldPerAcre: current.yieldPerAcre,
                      costPerAcre: current.costPerAcre,
                    )),
                    icon: const Icon(Icons.undo_rounded),
                    label: Text(tr('remove_last')),
                  ),
                ],
              ),
            ),
          AppCard(
            title: '${cropName(_crop)}: ${tr('profit')}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _number(_yieldCtrl, tr('yield')),
                const SizedBox(height: 12),
                _number(_costCtrl, tr('cost')),
                const SizedBox(height: 12),
                FilledButton(onPressed: _saveFarm, child: Text(tr('save'))),
              ],
            ),
          ),
          if (ranking.isNotEmpty)
            AppCard(
              title: tr('compare'),
              child: Column(children: [
                for (final e in ranking)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Text(cropInfo(e.key)?.emoji ?? '🍃',
                        style: const TextStyle(fontSize: 26)),
                    title: Text(cropName(e.key)),
                    trailing: Text(
                      _rupees(e.value.profitPerAcre!),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: e.value.profitPerAcre! < 0
                            ? const Color(0xFFB71C1C)
                            : const Color(0xFF2E7D32),
                      ),
                    ),
                  ),
              ]),
            ),
        ],
      ),
    );
  }
}
