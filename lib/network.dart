/// Mumbai suburban stations in track order, and a simple route finder.
class RailLine {
  const RailLine(this.group, this.name, this.stops);
  final String group, name;
  final List<String> stops;
}

const _centralTrunk = [
  'CSMT', 'Masjid', 'Sandhurst Road', 'Byculla', 'Chinchpokli',
  'Currey Road', 'Parel', 'Dadar', 'Matunga', 'Sion', 'Kurla', 'Vidyavihar',
  'Ghatkopar', 'Vikhroli', 'Kanjurmarg', 'Bhandup', 'Nahur', 'Mulund',
  'Thane', 'Kalwa', 'Mumbra', 'Diva', 'Kopar', 'Dombivli', 'Thakurli',
  'Kalyan',
];
const _harbourTrunk = [
  'CSMT', 'Masjid', 'Sandhurst Road', 'Dockyard Road', 'Reay Road',
  'Cotton Green', 'Sewri', 'Vadala Road',
];
const _transTrunk = [
  'Thane', 'Digha Gaon', 'Airoli', 'Rabale', 'Ghansoli', 'Koparkhairane',
  'Turbhe',
];
const _panvelEnd = [
  'Juinagar', 'Nerul', 'Seawood Darave Karave', 'CBD Belapur', 'Kharghar',
  'Mansarovar', 'Khandeshwar', 'Panvel',
];
const _uranTrunk = [
  'Targhar', 'Bamandongri', 'Kharkopar', 'Gavan', 'Shemtikhar',
  'Nhava Sheva', 'Dronagiri', 'Uran',
];

const railLines = [
  RailLine('Western', 'Churchgate to Dahanu Road', [
    'Churchgate', 'Marine Lines', 'Charni Road', 'Grant Road',
    'Mumbai Central', 'Mahalaxmi', 'Lower Parel', 'Prabhadevi', 'Dadar',
    'Matunga Road', 'Mahim Junction', 'Bandra', 'Khar Road', 'Santacruz',
    'Vile Parle', 'Andheri', 'Jogeshwari', 'Ram Mandir', 'Goregaon', 'Malad',
    'Kandivli', 'Borivali', 'Dahisar', 'Mira Road', 'Bhayandar', 'Naigaon',
    'Vasai Road', 'Nallasopara', 'Virar', 'Vaitarna', 'Saphale',
    'Kelve Road', 'Palghar', 'Umroli', 'Boisar', 'Vangaon', 'Dahanu Road',
  ]),
  RailLine('Central', 'CSMT to Kasara', [
    ..._centralTrunk,
    'Shahad', 'Ambivli', 'Titwala', 'Khadavli', 'Vasind', 'Asangaon',
    'Atgaon', 'Thansit', 'Khardi', 'Umbermali', 'Kasara',
  ]),
  RailLine('Central', 'CSMT to Khopoli', [
    ..._centralTrunk,
    'Vithalwadi', 'Ulhasnagar', 'Ambernath', 'Badlapur', 'Vangani', 'Shelu',
    'Neral', 'Bhivpuri Road', 'Karjat', 'Palasdhari', 'Kelavli', 'Dolavli',
    'Lowjee', 'Khopoli',
  ]),
  RailLine('Harbour', 'CSMT to Panvel', [
    ..._harbourTrunk,
    'GTB Nagar', 'Chunabhatti', 'Kurla', 'Tilak Nagar', 'Chembur', 'Govandi',
    'Mankhurd', 'Vashi', 'Sanpada',
    ..._panvelEnd,
  ]),
  RailLine('Harbour', 'CSMT to Goregaon', [
    ..._harbourTrunk,
    "King's Circle", 'Mahim Junction', 'Bandra', 'Khar Road', 'Santacruz',
    'Vile Parle', 'Andheri', 'Jogeshwari', 'Ram Mandir', 'Goregaon',
  ]),
  RailLine('Trans-Harbour', 'Thane to Vashi', [
    ..._transTrunk,
    'Sanpada', 'Vashi',
  ]),
  RailLine('Trans-Harbour', 'Thane to Panvel', [..._transTrunk, ..._panvelEnd]),
  RailLine('Uran', 'Nerul to Uran', [
    'Nerul', 'Seawood Darave Karave',
    ..._uranTrunk,
  ]),
  RailLine('Uran', 'Belapur to Uran', ['CBD Belapur', ..._uranTrunk]),
];

/// Names people still search for.
const _aliases = {
  'CSMT': 'chhatrapati shivaji maharaj terminus vt cst',
  'Prabhadevi': 'elphinstone road',
  'Vadala Road': 'wadala',
  'GTB Nagar': 'guru tegh bahadur nagar',
  'Seawood Darave Karave': 'seawoods',
  'Koparkhairane': 'kopar khairane',
  'Nallasopara': 'nala sopara',
};

final List<String> stations =
    {for (final line in railLines) ...line.stops}.toList();
final List<String> lineGroups =
    {for (final line in railLines) line.group}.toList();

int stationId(String name) => stations.indexOf(name);

/// Station ids for one group in track order, without repeats.
List<int> stationsIn(String group) => {
      for (final line in railLines)
        if (line.group == group) ...line.stops,
    }.map(stationId).toList();

String linesAt(int station) => {
      for (final line in railLines)
        if (line.stops.contains(stations[station])) line.group,
    }.join(', ');

bool stationMatches(int station, String query) {
  final q = query.trim().toLowerCase();
  final name = stations[station];
  return name.toLowerCase().contains(q) ||
      (_aliases[name] ?? '').contains(q);
}

class TrainRoute {
  const TrainRoute(this.path, this.changes);

  /// Every station on the way, including both ends.
  final List<int> path;
  final List<int> changes;

  int get stops => path.length - 1;

  String get summary {
    final count = '$stops ${stops == 1 ? 'stop' : 'stops'}';
    if (changes.isEmpty) return '$count, direct';
    return '$count, change at '
        '${changes.map((c) => stations[c]).join(' and ')}';
  }
}

/// Shortest route, where changing trains costs as much as [_changeCost] stops.
const _changeCost = 4;

TrainRoute findRoute(int from, int to) {
  // One node per (line, stop).
  final nodes = [
    for (var l = 0; l < railLines.length; l++)
      for (var i = 0; i < railLines[l].stops.length; i++)
        (line: l, at: stationId(railLines[l].stops[i])),
  ];
  const far = 1 << 30;
  final cost = [for (final n in nodes) n.at == from ? 0 : far];
  final previous = List<int>.filled(nodes.length, -1);
  final done = List<bool>.filled(nodes.length, false);

  while (true) {
    var current = -1;
    for (var i = 0; i < nodes.length; i++) {
      if (!done[i] &&
          cost[i] < far &&
          (current < 0 || cost[i] < cost[current])) {
        current = i;
      }
    }
    if (current < 0) return const TrainRoute([], []);
    done[current] = true;
    final here = nodes[current];

    if (here.at == to) {
      final path = <int>[], changes = <int>[];
      for (var i = current; i >= 0; i = previous[i]) {
        if (path.isNotEmpty && path.last == nodes[i].at) {
          changes.add(nodes[i].at);
        } else {
          path.add(nodes[i].at);
        }
      }
      return TrainRoute(
        path.reversed.toList(),
        changes.reversed.toList(),
      );
    }

    void visit(int next, int step) {
      if (cost[current] + step < cost[next]) {
        cost[next] = cost[current] + step;
        previous[next] = current;
      }
    }

    for (final next in [current - 1, current + 1]) {
      if (next >= 0 &&
          next < nodes.length &&
          nodes[next].line == here.line) {
        visit(next, 1);
      }
    }
    for (var i = 0; i < nodes.length; i++) {
      if (i != current && nodes[i].at == here.at) visit(i, _changeCost);
    }
  }
}
