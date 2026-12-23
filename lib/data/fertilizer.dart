import 'crop_info.dart';

/// Published doses for Pakistan. Crops without one get no amount in the app.
///
/// Cotton: Punjab Agriculture Department, bags per acre for weak to fertile soil
///   https://www.urdupoint.com/en/pakistan/balanced-application-of-fertilizers-recommend-1508762.html
/// Rice, maize, pulses, fruit trees: FAO, Fertilizer use by crop in Pakistan
///   https://www.fao.org/4/y5460e/y5460e08.htm
class _Dose {
  /// [low, high] of N, P2O5 and K2O.
  final List<double> n;
  final List<double> p;
  final List<double> k;
  const _Dose(this.n, this.p, this.k);
}

const _acresPerHectare = 2.471;

// kg per hectare
const _pulses = _Dose([20, 30], [60, 90], [0, 0]);
const _perHectare = {
  'rice': _Dose([75, 160], [67, 67], [60, 60]),
  'maize': _Dose([60, 90], [60, 60], [0, 0]),
  // 1.25-1.75 bags DAP, 3-3.5 bags urea and 1.5 bags SOP per acre
  'cotton': _Dose([80.25 * _acresPerHectare, 96.25 * _acresPerHectare],
      [28.75 * _acresPerHectare, 40.25 * _acresPerHectare],
      [37.5 * _acresPerHectare, 37.5 * _acresPerHectare]),
  'blackgram': _pulses,
  'chickpea': _pulses,
  'kidneybeans': _pulses,
  'lentil': _pulses,
  'mothbeans': _pulses,
  'mungbean': _pulses,
  'pigeonpeas': _pulses,
};

// Mature tree (about 10 years): 1.5 kg N, 0.5 kg P2O5, 0.5 kg K2O a year
const _fruitTrees = {'apple', 'mango', 'orange'};

class FertilizerPlan {
  /// 50 kg bags per acre, or kg per mature tree when [perTree] is true.
  final double dap;
  final double urea;
  final double sop;
  final bool perTree;
  const FertilizerPlan(this.dap, this.urea, this.sop, {this.perTree = false});
}

/// Low soil readings get the top of the published range, high ones the bottom.
/// Returns null when there is no published dose for this crop.
FertilizerPlan? fertilizerPlan(String crop, List<ReadingCheck> checks) {
  final key = crop.toLowerCase().trim();
  if (_fruitTrees.contains(key)) {
    return const FertilizerPlan(1.1, 2.8, 1, perTree: true);
  }
  final dose = _perHectare[key];
  if (dose == null || checks.length < 3) return null;

  double pick(List<double> range, ReadingStatus status) {
    final perHectare = switch (status) {
      ReadingStatus.low => range[1],
      ReadingStatus.high => range[0],
      ReadingStatus.ok => (range[0] + range[1]) / 2,
    };
    return perHectare / _acresPerHectare;
  }

  // DAP is 18% N and 46% P2O5, urea 46% N, SOP 50% K2O; bags are 50 kg
  final dap = pick(dose.p, checks[1].status) / 23;
  final urea = (pick(dose.n, checks[0].status) - dap * 9) / 23;
  final sop = pick(dose.k, checks[2].status) / 25;
  return FertilizerPlan(_quarter(dap), _quarter(urea), _quarter(sop));
}

double _quarter(double bags) => bags <= 0 ? 0 : (bags * 4).round() / 4;
