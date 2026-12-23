import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../l10n/app_lang.dart';
import '../services/weather_service.dart';

/// Live weather for the chosen city. Made for dark backgrounds.
class WeatherCard extends StatefulWidget {
  const WeatherCard({super.key});

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  late Future<Weather> _weather;

  @override
  void initState() {
    super.initState();
    _weather = WeatherService.fetch(WeatherService.city.value);
    WeatherService.city.addListener(_reload);
  }

  @override
  void dispose() {
    WeatherService.city.removeListener(_reload);
    super.dispose();
  }

  void _reload() {
    final next = WeatherService.fetch(WeatherService.city.value);
    setState(() {
      _weather = next;
    });
  }

  Widget _value(String emoji, String value, String label) => Expanded(
        child: Column(children: [
          Text('$emoji $value',
              style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          Text(label,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 11, color: Colors.white60)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    AppLang.watch(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
      ),
      child: Column(
        children: [
          Row(children: [
            const Icon(Icons.location_on_rounded,
                color: Color(0xFF81C784), size: 18),
            const SizedBox(width: 6),
            Expanded(
              child: Text(WeatherService.city.value.label,
                  overflow: TextOverflow.ellipsis,
                  style:
                      GoogleFonts.poppins(fontSize: 13, color: Colors.white)),
            ),
            TextButton(
              onPressed: () => showCityPicker(context),
              child: Text(tr('change_city'),
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: const Color(0xFF81C784))),
            ),
          ]),
          FutureBuilder<Weather>(
            future: _weather,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white));
              }
              final w = snapshot.data;
              if (w == null) {
                return TextButton.icon(
                  onPressed: _reload,
                  icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
                  label: Text(tr('weather_fail'),
                      style: GoogleFonts.poppins(
                          fontSize: 12, color: Colors.white70)),
                );
              }
              return Row(children: [
                _value('🌡️', AppLang.ltr('${w.nowTemp.toStringAsFixed(0)}°C'),
                    tr('temperature')),
                _value('💧', AppLang.ltr('${w.nowHumidity.toStringAsFixed(0)}%'),
                    tr('humidity')),
                _value('🌧️', AppLang.ltr('${w.rain90.toStringAsFixed(0)} mm'),
                    tr('rain90')),
              ]);
            },
          ),
          const SizedBox(height: 6),
          Text('Open-Meteo.com',
              style: GoogleFonts.poppins(fontSize: 9, color: Colors.white38)),
        ],
      ),
    );
  }
}

Future<void> showCityPicker(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _CityPicker(),
    );

class _CityPicker extends StatefulWidget {
  const _CityPicker();

  @override
  State<_CityPicker> createState() => _CityPickerState();
}

class _CityPickerState extends State<_CityPicker> {
  List<City> _cities = defaultCities;
  bool _isLoading = false;
  String? _message;

  Future<void> _search(String text) async {
    if (text.trim().length < 2) {
      setState(() {
        _cities = defaultCities;
        _message = null;
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _message = null;
    });
    try {
      final found = await WeatherService.search(text.trim());
      if (!mounted) return;
      setState(() {
        _cities = found;
        _message = found.isEmpty ? tr('no_city') : null;
      });
    } catch (_) {
      if (mounted) setState(() => _message = tr('conn_error'));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(children: [
          TextField(
            textInputAction: TextInputAction.search,
            onSubmitted: _search,
            decoration: InputDecoration(
              labelText: tr('search_city'),
              prefixIcon: const Icon(Icons.search_rounded),
              border: const OutlineInputBorder(),
            ),
          ),
          if (_isLoading) const LinearProgressIndicator(),
          if (_message != null)
            Padding(
                padding: const EdgeInsets.all(12), child: Text(_message!)),
          Expanded(
            child: ListView(children: [
              for (final c in _cities)
                ListTile(
                  leading: const Icon(Icons.location_city_rounded),
                  title: Text(c.label),
                  onTap: () {
                    WeatherService.setCity(c);
                    Navigator.pop(context);
                  },
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}
