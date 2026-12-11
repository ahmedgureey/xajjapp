// Generates the Phase 09 educational illustrations (original vector art).
//
//   dart run tool/generate_illustrations.dart
//
// Every drawing is built here from simple shapes, so the artwork is
// reproducible and its provenance is clear: no stock images, no remote
// assets, no AI image model. The drawings are schematic, not to scale, and
// carry no explanatory text: numbered markers are explained by translated
// legends in the app (assets/data/illustrations.json).
//
// Physical directions are fixed (left-to-right canvas) and must never be
// mirrored for Arabic: tawaf circulates counter-clockwise seen from above,
// sa'i runs Safa -> Marwah, the Black Stone corner is the eastern corner.
//
// Colours: the app swaps the "themed" colours below for dark mode
// (lib/shared/widgets/illustration_view.dart). Kaaba black, white ihram
// cloth, gold and the garment tones are not swapped.
import 'dart:io';
import 'dart:math';

// ----------------------------------------------------------------- palette
// Themed (swapped in dark mode).
const String ink = '#202B27';
const String green = '#24634F';
const String greenFill = '#E6EFEA';
const String goldText = '#8A6420';
const String sand = '#EFEADF';
const String stone = '#E5DDCC';
const String paper = '#F7F5EF';
const String red = '#B0302B';
const String redFill = '#FBECEA';
// Fixed.
const String gold = '#C5A46D';
const String kaaba = '#111111';
const String white = '#FFFFFF';
const String muted = '#8E9A93';
const String dress = '#5C7A6E';
const String scarf = '#3E5A50';
const String water = '#6FA8C7';
const String skyNight = '#1E3A4C';

const double w = 320, h = 180;

String f(num v) => v.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');

class P {
  const P(this.x, this.y);
  final double x, y;
  P operator +(P o) => P(x + o.x, y + o.y);
  P operator -(P o) => P(x - o.x, y - o.y);
  P operator *(double k) => P(x * k, y * k);
  double get len => sqrt(x * x + y * y);
  P get unit => this * (1 / len);
  P get normal => P(-y, x);
  @override
  String toString() => '${f(x)} ${f(y)}';
}

/// Point on a circle; angles in degrees, increasing counter-clockwise on
/// screen (0 = right/east, 90 = up/north).
P polar(P c, double r, double deg) {
  final double a = deg * pi / 180;
  return P(c.x + r * cos(a), c.y - r * sin(a));
}

// ---------------------------------------------------------------- shapes
String line(P a, P b, {String c = ink, double sw = 2, String extra = ''}) =>
    '<line x1="${f(a.x)}" y1="${f(a.y)}" x2="${f(b.x)}" y2="${f(b.y)}" '
    'stroke="$c" stroke-width="${f(sw)}" stroke-linecap="round"$extra/>';

String circle(
  P c,
  double r, {
  String fill = 'none',
  String? stroke,
  double sw = 2,
}) =>
    '<circle cx="${f(c.x)}" cy="${f(c.y)}" r="${f(r)}" fill="$fill"'
    '${stroke == null ? '' : ' stroke="$stroke" stroke-width="${f(sw)}"'}/>';

String rect(
  double x,
  double y,
  double rw,
  double rh, {
  String fill = 'none',
  String? stroke,
  double sw = 2,
  double rx = 0,
}) =>
    '<rect x="${f(x)}" y="${f(y)}" width="${f(rw)}" height="${f(rh)}" '
    'rx="${f(rx)}" fill="$fill"'
    '${stroke == null ? '' : ' stroke="$stroke" stroke-width="${f(sw)}"'}/>';

String path(
  String d, {
  String fill = 'none',
  String? stroke = ink,
  double sw = 2,
}) =>
    '<path d="$d" fill="$fill"'
    '${stroke == null ? '' : ' stroke="$stroke" stroke-width="${f(sw)}" '
              'stroke-linecap="round" stroke-linejoin="round"'}/>';

String poly(
  List<P> pts, {
  String fill = 'none',
  String? stroke,
  double sw = 2,
}) => path(
  'M${pts.map((p) => p.toString()).join('L')}Z',
  fill: fill,
  stroke: stroke,
  sw: sw,
);

/// A dashed line drawn as separate segments (dash arrays are not relied on).
String dashed(P a, P b, {String c = ink, double sw = 2, double dash = 5}) {
  final P d = b - a;
  final int n = max(1, (d.len / (dash * 2)).floor());
  final StringBuffer s = StringBuffer();
  for (int i = 0; i < n; i++) {
    final P p0 = a + d * (i / n);
    final P p1 = a + d * ((i + 0.5) / n);
    s.write(line(p0, p1, c: c, sw: sw));
  }
  return s.toString();
}

/// A polyline arrow with a filled head at the last point.
String arrow(List<P> pts, {String c = green, double sw = 3, double head = 8}) {
  final P end = pts.last;
  P prev = pts[pts.length - 2];
  for (int i = pts.length - 2; i >= 0 && (end - pts[i]).len < head; i--) {
    prev = pts[i];
  }
  final P dir = (end - prev).unit;
  final P base = end - dir * head;
  final P n = dir.normal * (head * 0.55);
  final List<P> body = [...pts.sublist(0, pts.length - 1), base];
  return path(
        'M${body.map((p) => p.toString()).join('L')}',
        stroke: c,
        sw: sw,
      ) +
      poly([end, base + n, base - n], fill: c);
}

/// Arc arrow around [c]; from [a0] to [a1] degrees (a1 > a0: counter-clockwise).
String arcArrow(
  P c,
  double r,
  double a0,
  double a1, {
  String col = green,
  double sw = 3,
  double head = 8,
}) {
  final int n = max(8, ((a1 - a0).abs() / 4).ceil());
  return arrow(
    [for (int i = 0; i <= n; i++) polar(c, r, a0 + (a1 - a0) * i / n)],
    c: col,
    sw: sw,
    head: head,
  );
}

/// Numbered marker explained by a legend in the app.
String badge(P c, int n, {double r = 8}) =>
    '${circle(c, r, fill: paper, stroke: goldText, sw: 1.6)}'
    '<text x="${f(c.x)}" y="${f(c.y + r * 0.42)}" text-anchor="middle" '
    'font-family="sans-serif" font-size="${f(r * 1.25)}" '
    'font-weight="700" fill="$goldText">$n</text>';

/// Correct: green disc with a tick. Incorrect: red disc with a cross.
/// Shape and colour both carry the meaning (colour-vision safe).
String tick(P c, {double r = 10}) =>
    circle(c, r, fill: green) +
    path(
      'M${c + P(-r * 0.45, 0)}L${c + P(-r * 0.1, r * 0.38)}'
      'L${c + P(r * 0.5, -r * 0.35)}',
      stroke: white,
      sw: r * 0.28,
    );

String cross(P c, {double r = 10}) =>
    circle(c, r, fill: red) +
    line(
      c + P(-r * 0.4, -r * 0.4),
      c + P(r * 0.4, r * 0.4),
      c: white,
      sw: r * 0.28,
    ) +
    line(
      c + P(r * 0.4, -r * 0.4),
      c + P(-r * 0.4, r * 0.4),
      c: white,
      sw: r * 0.28,
    );

/// Two framed panels: correct on the left, incorrect on the right.
String panels(String left, String right) =>
    rect(6, 6, 150, 168, fill: greenFill, stroke: green, sw: 2, rx: 12) +
    rect(164, 6, 150, 168, fill: redFill, stroke: red, sw: 2, rx: 12) +
    left +
    right +
    tick(const P(24, 24)) +
    cross(const P(182, 24));

// ---------------------------------------------------------------- Kaaba
/// Top view: square with its corners at the cardinal points (schematic).
/// East corner = Black Stone (gold), north = Iraqi, west = Shami,
/// south = Yemeni. Hijr Ismail: low semicircular wall off the north-west
/// wall. The door is on the north-east wall, near the Black Stone.
class KaabaTop {
  KaabaTop(this.c, this.s);
  final P c;
  final double s;
  P get east => P(c.x + s, c.y);
  P get north => P(c.x, c.y - s);
  P get west => P(c.x - s, c.y);
  P get south => P(c.x, c.y + s);
  P get hijrMid {
    final P m = (north + west) * 0.5;
    return m + const P(-1, -1).unit * (s * 0.62);
  }

  P get maqam {
    final P m = (east + north) * 0.5;
    return m + const P(1, -1).unit * (s * 0.55);
  }

  String draw({bool hijr = true, bool maqamMark = false, bool door = true}) {
    final StringBuffer b = StringBuffer();
    if (hijr) {
      final P m = (north + west) * 0.5;
      final P a = m + (north - m) * 0.82;
      final P z = m + (west - m) * 0.82;
      final P n = const P(-1, -1).unit * (s * 0.6);
      b.write(
        path('M$a C${a + n} ${z + n} $z', fill: stone, stroke: ink, sw: 2),
      );
    }
    b.write(
      poly([east, north, west, south], fill: kaaba, stroke: ink, sw: 1.5),
    );
    // Gold band (kiswa) seen from above as an inner outline.
    const double k = 0.8;
    b.write(
      poly(
        [
          c + (east - c) * k,
          c + (north - c) * k,
          c + (west - c) * k,
          c + (south - c) * k,
        ],
        stroke: gold,
        sw: 1.2,
      ),
    );
    if (door) {
      final P d0 = east + (north - east) * 0.3;
      final P d1 = east + (north - east) * 0.48;
      b.write(line(d0, d1, c: gold, sw: 3.2));
    }
    b.write(circle(east, s * 0.13 + 1.5, fill: gold, stroke: ink, sw: 1));
    if (maqamMark) {
      b.write(circle(maqam, s * 0.14 + 1, fill: gold, stroke: ink, sw: 1.2));
    }
    return b.toString();
  }
}

/// Front view (slight perspective) of the Kaaba.
String kaabaFront(double x, double y, double kw) {
  final double kh = kw * 0.95, d = kw * 0.35;
  return poly(
        [
          P(x, y),
          P(x + kw, y),
          P(x + kw + d, y - d * 0.5),
          P(x + d, y - d * 0.5),
        ],
        fill: '#2A2A2A',
        stroke: ink,
        sw: 1.2,
      ) +
      rect(x, y, kw, kh, fill: kaaba, stroke: ink, sw: 1.2) +
      poly(
        [
          P(x + kw, y),
          P(x + kw + d, y - d * 0.5),
          P(x + kw + d, y + kh - d * 0.5),
          P(x + kw, y + kh),
        ],
        fill: '#000000',
        stroke: ink,
        sw: 1.2,
      ) +
      rect(x, y + kh * 0.18, kw, kh * 0.09, fill: gold) +
      poly([
        P(x + kw, y + kh * 0.18),
        P(x + kw + d, y + kh * 0.18 - d * 0.5),
        P(x + kw + d, y + kh * 0.27 - d * 0.5),
        P(x + kw, y + kh * 0.27),
      ], fill: '#A88A55') +
      rect(
        x + kw * 0.62,
        y + kh * 0.45,
        kw * 0.18,
        kh * 0.4,
        fill: gold,
        rx: 1,
      );
}

// ---------------------------------------------------------------- figures
/// Faceless pictogram figures (no facial features), feet at [p].
enum Pose { stand, raise, pray, walk }

String head(P c, double k) =>
    circle(c, 6.5 * k, fill: paper, stroke: ink, sw: 1.8);

/// Man in ihram: izar (waist to mid-shin) and rida' over both shoulders,
/// head uncovered, sandals. [idtiba]: rida' under the right arm, right
/// shoulder bare (the man's right = viewer's left).
String man(
  P p, {
  double k = 1,
  Pose pose = Pose.stand,
  bool idtiba = false,
  bool sewn = false,
}) {
  final double x = p.x, y = p.y;
  P q(double dx, double dy) => P(x + dx * k, y + dy * k);
  final StringBuffer b = StringBuffer();
  // Legs and sandals.
  final double spread = pose == Pose.walk ? 7 : 4;
  b.write(line(q(-3, -24), q(-spread, -1), sw: 2.6 * k));
  b.write(line(q(3, -24), q(spread, -1), sw: 2.6 * k));
  b.write(line(q(-spread - 3, 0), q(-spread + 2, 0), c: goldText, sw: 2 * k));
  b.write(line(q(spread - 2, 0), q(spread + 3, 0), c: goldText, sw: 2 * k));
  // Arms.
  final List<(P, P)> arms = switch (pose) {
    Pose.raise => [(q(-9, -50), q(-15, -64)), (q(9, -50), q(15, -64))],
    Pose.pray => [(q(-9, -50), q(2, -40)), (q(9, -50), q(-2, -42))],
    Pose.walk => [(q(-9, -50), q(-16, -36)), (q(9, -50), q(14, -34))],
    Pose.stand => [(q(-9, -50), q(-13, -31)), (q(9, -50), q(13, -31))],
  };
  if (sewn) {
    // Ordinary sewn clothes (shirt and trousers): not ihram for men.
    b.write(
      path(
        'M${q(-5, -24)}L${q(-6, -2)}M${q(5, -24)}L${q(6, -2)}',
        stroke: '#6B5B45',
        sw: 6 * k,
      ),
    );
    b.write(
      path(
        'M${q(-11, -52)}L${q(11, -52)}L${q(10, -22)}L${q(-10, -22)}Z',
        fill: '#7E9CB0',
        stroke: ink,
        sw: 1.6 * k,
      ),
    );
    for (final (P a, P z) in arms) {
      b.write(line(a, z, c: '#7E9CB0', sw: 5 * k));
      b.write(circle(z, 2 * k, fill: paper, stroke: ink, sw: 1 * k));
    }
    b.write(circle(q(0, -38), 1 * k, fill: ink));
    b.write(circle(q(0, -44), 1 * k, fill: ink));
    b.write(head(q(0, -60), k));
    return b.toString();
  }
  // Izar.
  b.write(
    rect(
      x - 11 * k,
      y - 34 * k,
      22 * k,
      24 * k,
      fill: white,
      stroke: ink,
      sw: 1.6 * k,
      rx: 3 * k,
    ),
  );
  b.write(line(q(-11, -30), q(11, -30), c: stone, sw: 1.2 * k));
  // Arms under the rida'.
  for (final (P a, P z) in arms) {
    b.write(line(a, z, sw: 2.6 * k));
    b.write(circle(z, 2 * k, fill: paper, stroke: ink, sw: 1 * k));
  }
  if (idtiba) {
    // Bare right shoulder (viewer's left), rida' across to the left shoulder.
    b.write(
      path(
        'M${q(-10, -52)}Q${q(-11, -44)} ${q(-9, -36)}L${q(-2, -36)}'
        'L${q(-2, -50)}Z',
        fill: paper,
        stroke: ink,
        sw: 1.4 * k,
      ),
    );
    b.write(
      path(
        'M${q(-8, -34)}L${q(-3, -51)}L${q(11, -53)}L${q(11, -32)}Z',
        fill: white,
        stroke: ink,
        sw: 1.6 * k,
      ),
    );
  } else {
    b.write(
      path(
        'M${q(-11, -53)}L${q(11, -53)}L${q(11, -32)}L${q(-11, -32)}Z',
        fill: white,
        stroke: ink,
        sw: 1.6 * k,
      ),
    );
    b.write(line(q(-6, -52), q(4, -33), c: stone, sw: 1.2 * k));
  }
  b.write(head(q(0, -60), k));
  return b.toString();
}

/// Woman in ihram: her normal loose, modest clothing and head covering;
/// face and hands uncovered (no niqab, no gloves).
String woman(P p, {double k = 1, Pose pose = Pose.stand}) {
  final double x = p.x, y = p.y;
  P q(double dx, double dy) => P(x + dx * k, y + dy * k);
  final StringBuffer b = StringBuffer();
  b.write(line(q(-4, -2), q(-4, 0), sw: 2.6 * k));
  b.write(line(q(4, -2), q(4, 0), sw: 2.6 * k));
  final List<P> hands = switch (pose) {
    Pose.raise => [q(-15, -63), q(15, -63)],
    Pose.pray => [q(2, -40), q(-2, -42)],
    Pose.walk => [q(-15, -34), q(15, -33)],
    Pose.stand => [q(-14, -30), q(14, -30)],
  };
  // Sleeves.
  b.write(line(q(-8, -50), hands[0], c: dress, sw: 5 * k));
  b.write(line(q(8, -50), hands[1], c: dress, sw: 5 * k));
  // Long loose dress.
  b.write(
    path(
      'M${q(-9, -52)}L${q(9, -52)}L${q(15, -3)}L${q(-15, -3)}Z',
      fill: dress,
      stroke: ink,
      sw: 1.6 * k,
    ),
  );
  for (final P hnd in hands) {
    b.write(circle(hnd, 2.2 * k, fill: paper, stroke: ink, sw: 1 * k));
  }
  // Head covering over hair, neck and shoulders, face open.
  b.write(
    path(
      'M${q(-10, -50)}Q${q(-11, -70)} ${q(0, -71)}Q${q(11, -70)} '
      '${q(10, -50)}Z',
      fill: scarf,
      stroke: ink,
      sw: 1.6 * k,
    ),
  );
  b.write(circle(q(0, -60), 5 * k, fill: paper, stroke: ink, sw: 1.2 * k));
  return b.toString();
}

String motion(P p, {double k = 1, String c = muted}) =>
    line(p + P(-20 * k, -40 * k), p + P(-30 * k, -40 * k), c: c, sw: 2) +
    line(p + P(-18 * k, -30 * k), p + P(-32 * k, -30 * k), c: c, sw: 2) +
    line(p + P(-20 * k, -20 * k), p + P(-28 * k, -20 * k), c: c, sw: 2);

String sound(P p, int n, {double k = 1}) {
  final StringBuffer b = StringBuffer();
  for (int i = 1; i <= n; i++) {
    final double r = 5.0 * i * k;
    b.write(
      path(
        'M${p + P(r * 0.6, -r * 0.8)}A${f(r)} ${f(r)} 0 0 1 '
        '${p + P(r * 0.6, r * 0.8)}',
        stroke: green,
        sw: 2,
      ),
    );
  }
  return b.toString();
}

String ground([double y = 160]) =>
    path('M0 $y L320 $y L320 180 L0 180Z', fill: sand, stroke: null);

String sun(P c, double r) {
  final StringBuffer b = StringBuffer(circle(c, r, fill: gold));
  for (int i = 0; i < 8; i++) {
    b.write(
      line(
        polar(c, r + 3, i * 45.0),
        polar(c, r + 7, i * 45.0),
        c: gold,
        sw: 2,
      ),
    );
  }
  return b.toString();
}

String tent(P p, double k) =>
    poly(
      [p + P(-14 * k, 0), p + P(0, -16 * k), p + P(14 * k, 0)],
      fill: white,
      stroke: ink,
      sw: 1.5,
    ) +
    line(p + P(0, -16 * k), p + const P(0, 0), c: stone, sw: 1.2);

String hill(
  double x0,
  double x1,
  double y,
  double top, {
  String fill = stone,
}) => path(
  'M${f(x0)} ${f(y)} Q${f((x0 + x1) / 2)} ${f(top)} ${f(x1)} ${f(y)}Z',
  fill: fill,
  stroke: ink,
  sw: 1.6,
);

String sheep(P p, double k) {
  P q(double dx, double dy) => P(p.x + dx * k, p.y + dy * k);
  return line(q(-10, 2), q(-10, 12), sw: 2.2 * k) +
      line(q(-2, 3), q(-2, 12), sw: 2.2 * k) +
      line(q(8, 3), q(8, 12), sw: 2.2 * k) +
      line(q(15, 2), q(15, 12), sw: 2.2 * k) +
      path(
        'M${q(-18, -2)}Q${q(-20, -14)} ${q(-8, -14)}Q${q(-2, -20)} ${q(6, -15)}'
        'Q${q(16, -18)} ${q(19, -8)}Q${q(24, 0)} ${q(16, 4)}L${q(-12, 4)}'
        'Q${q(-20, 4)} ${q(-18, -2)}Z',
        fill: white,
        stroke: ink,
        sw: 1.6,
      ) +
      path(
        'M${q(18, -12)}Q${q(28, -16)} ${q(30, -8)}Q${q(28, -2)} ${q(20, -3)}Z',
        fill: '#3A3A3A',
        stroke: ink,
        sw: 1.4,
      );
}

/// Scissors (two finger loops, crossed blades) pointing right.
String scissors(P c, {double k = 1}) {
  P q(double dx, double dy) => P(c.x + dx * k, c.y + dy * k);
  return circle(q(-12, -6), 4.5 * k, stroke: ink, sw: 2) +
      circle(q(-12, 6), 4.5 * k, stroke: ink, sw: 2) +
      line(q(-8, -4), q(14, 5), sw: 2.4) +
      line(q(-8, 4), q(14, -5), sw: 2.4);
}

/// Open hand, palm towards the viewer, fingers up.
String hand(P c, {double k = 1}) {
  P q(double dx, double dy) => P(c.x + dx * k, c.y + dy * k);
  return path(
        'M${q(-7, 0)}L${q(-7, -16)}M${q(-2, 0)}L${q(-2, -19)}'
        'M${q(3, 0)}L${q(3, -17)}M${q(8, 2)}L${q(8, -11)}',
        sw: 2.6,
      ) +
      path(
        'M${q(-9, -2)}Q${q(-9, 12)} ${q(1, 12)}Q${q(11, 12)} ${q(10, -2)}Z',
        fill: paper,
        stroke: ink,
        sw: 2,
      ) +
      line(q(-9, 2), q(-15, -6), sw: 2.6);
}

String pebble(P c, double r) => path(
  'M${c + P(-r, 0)}Q${c + P(-r, -r)} ${c + P(0, -r * 0.9)}'
  'Q${c + P(r, -r)} ${c + P(r, 0)}Q${c + P(r, r)} ${c + P(0, r * 0.85)}'
  'Q${c + P(-r, r)} ${c + P(-r, 0)}Z',
  fill: muted,
  stroke: ink,
  sw: 1,
);

String pillar(P base, double k, {bool active = true}) {
  final String fill = active ? stone : sand;
  final String st = active ? ink : muted;
  return rect(
        base.x - 6 * k,
        base.y - 40 * k,
        12 * k,
        40 * k,
        fill: fill,
        stroke: st,
        sw: 1.6,
        rx: 2,
      ) +
      path(
        'M${base + P(-22 * k, 0)}Q${base + P(0, -14 * k)} '
        '${base + P(22 * k, 0)}Z',
        fill: fill,
        stroke: st,
        sw: 1.6,
      );
}

// ------------------------------------------------------------ helpers
String svg(String id, String comment, String body) =>
    '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${f(w)} ${f(h)}">
<!-- $id. Original vector illustration (Hagaha Xajka iyo Cumrada, Phase 09),
     generated by tool/generate_illustrations.dart. Schematic, not to scale.
     $comment Never mirror. Draft: not reviewed. -->
$body
</svg>
''';

// ======================================================= illustrations
Map<String, String> build() {
  final Map<String, String> out = {};
  void add(String file, String comment, String body) => out[file] = svg(
    file.split('/').last.replaceAll('.svg', ''),
    comment,
    body,
  );

  // ---------------------------------------------------------- diagrams
  {
    final KaabaTop k = KaabaTop(const P(150, 92), 30);
    final P c = k.c;
    final StringBuffer b = StringBuffer();
    b.write(circle(c, 78, fill: sand, stroke: stone, sw: 2));
    b.write(
      dashed(k.east + const P(6, 0), c + const P(84, 0), c: goldText, sw: 2.4),
    );
    b.write(k.draw(maqamMark: true));
    b.write(arcArrow(c, 62, 8, 112));
    b.write(arcArrow(c, 62, 128, 232));
    b.write(arcArrow(c, 62, 248, 350));
    // Seven rounds: seven ticks along the start line's outer end.
    for (int i = 0; i < 7; i++) {
      b.write(circle(P(250 + i * 9.0, 30), 3.2, fill: green));
    }
    b.write(badge(c + const P(94, 0), 1));
    b.write(badge(k.hijrMid + const P(-16, -10), 2));
    b.write(badge(k.south + const P(0, 16), 3));
    b.write(badge(k.maqam + const P(10, -12), 4));
    b.write(badge(const P(232, 30), 5));
    add(
      'diagrams/tawaf_top_view.svg',
      'Kaaba from above: Black Stone (east corner, gold), Hijr Ismail '
          '(north-west), Yemeni Corner (south), Maqam Ibrahim; tawaf is '
          'counter-clockwise, outside the Hijr, from the Black Stone line back '
          'to it, seven times.',
      b.toString(),
    );
  }
  {
    // Sa'i: seven one-way passages. Safa left, Marwah right (fixed).
    final StringBuffer b = StringBuffer();
    b.write(hill(4, 52, 172, 70));
    b.write(hill(268, 316, 172, 70));
    b.write(rect(118, 16, 30, 156, fill: greenFill, stroke: green, sw: 1.5));
    b.write(line(const P(118, 12), const P(148, 12), c: green, sw: 5));
    for (int i = 0; i < 7; i++) {
      final double y = 28 + i * 20.0;
      final bool toMarwah = i.isEven;
      b.write(
        toMarwah
            ? arrow([P(58, y), P(262, y)], sw: 2.6, head: 7)
            : arrow([P(262, y), P(58, y)], c: goldText, sw: 2.6, head: 7),
      );
      b.write(badge(P(toMarwah ? 44 : 276, y), i + 1, r: 7));
    }
    b.write(circle(const P(58, 28), 4, fill: green)); // start at Safa
    b.write(
      poly(
        [
          const P(262, 148),
          const P(262, 132),
          const P(274, 136),
          const P(262, 140),
        ],
        fill: green,
        stroke: green,
        sw: 1,
      ),
    ); // end flag
    add(
      'diagrams/sai_passages.svg',
      "Sa'i from above: Safa (left hill) to Marwah (right hill) is passage "
          '1, the return is passage 2; the seventh ends at Marwah. Green band: '
          'the green-marker section.',
      b.toString(),
    );
  }
  {
    // Jamarat, schematic: small (1), middle (2), Aqabah (3), from the Mina
    // side (left) towards Makkah (right).
    String jam(Set<int> active, bool all) {
      final StringBuffer b = StringBuffer(ground(150));
      final List<double> xs = [70, 160, 250];
      for (int i = 0; i < 3; i++) {
        final bool on = active.contains(i + 1);
        b.write(pillar(P(xs[i], 150), 1.2, active: on));
        b.write(badge(P(xs[i], 166), i + 1));
        if (on) {
          for (int j = 0; j < 7; j++) {
            b.write(pebble(P(xs[i] - 21 + j * 7.0, 96), 2.6));
          }
        }
      }
      if (all) {
        b.write(arrow([const P(84, 40), const P(146, 40)], head: 7));
        b.write(arrow([const P(174, 40), const P(236, 40)], head: 7));
      }
      return b.toString();
    }

    add(
      'diagrams/jamarat_day10.svg',
      'Day of Sacrifice: only Jamrat al-Aqabah (3) is stoned, seven pebbles.',
      jam({3}, false),
    );
    add(
      'diagrams/jamarat_tashreeq.svg',
      'Days of Tashreeq: the small (1), middle (2) and Aqabah (3) jamrah in '
          'that order, seven pebbles each.',
      jam({1, 2, 3}, true),
    );
  }
  {
    // Hajj journey (schematic, not a map): Makkah -> Mina -> Arafah ->
    // Muzdalifah -> Mina -> Makkah.
    final StringBuffer b = StringBuffer();
    const P mk = P(46, 120), mi = P(130, 70), ar = P(282, 70), mz = P(206, 128);
    b.write(arrow([mk + const P(10, -8), mi + const P(-12, 8)], head: 7));
    b.write(arrow([mi + const P(14, -2), ar + const P(-16, -2)], head: 7));
    b.write(arrow([ar + const P(-6, 14), mz + const P(12, -6)], head: 7));
    b.write(
      arrow([mz + const P(-14, -4), mi + const P(8, 14)], c: goldText, head: 7),
    );
    b.write(
      arrow([mi + const P(-8, 16), mk + const P(14, -2)], c: goldText, head: 7),
    );
    b.write(kaabaFront(mk.x - 10, mk.y - 10, 18));
    b.write(tent(mi + const P(-8, 8), 0.8) + tent(mi + const P(8, 8), 0.8));
    b.write(hill(ar.x - 22, ar.x + 22, ar.y + 10, ar.y - 26));
    b.write(
      circle(mz + const P(0, -2), 9, fill: skyNight, stroke: ink, sw: 1.4),
    );
    b.write(
      path(
        'M${mz + const P(2, -8)}a6 6 0 1 0 4 10a5 5 0 1 1 -4 -10z',
        fill: gold,
        stroke: null,
      ),
    );
    b.write(badge(mk + const P(0, 26), 1));
    b.write(badge(mi + const P(0, -26), 2));
    b.write(badge(ar + const P(0, 26), 3));
    b.write(badge(mz + const P(0, 24), 4));
    add(
      'diagrams/hajj_journey.svg',
      'Order of places in Hajj (schematic, not a map): Makkah, Mina, '
          'Arafah, Muzdalifah, back to Mina, then Makkah.',
      b.toString(),
    );
  }
  {
    // Miqats around Makkah, schematic bearings only (not distances).
    final StringBuffer b = StringBuffer();
    const P c = P(160, 90);
    b.write(circle(c, 70, fill: sand, stroke: stone, sw: 2));
    for (int i = 0; i < 36; i++) {
      final double a = i * 10.0;
      b.write(line(polar(c, 70, a), polar(c, 70, a + 5), c: goldText, sw: 2));
    }
    b.write(kaabaFront(c.x - 9, c.y - 8, 16));
    final List<double> bearings = [90, 125, 30, 0, 280];
    // 1 Dhul-Hulayfah (N), 2 al-Juhfah (NW), 3 Dhat Irq (NE),
    // 4 Qarn al-Manazil (E), 5 Yalamlam (S).
    for (int i = 0; i < bearings.length; i++) {
      final P pin = polar(c, 70, bearings[i]);
      b.write(circle(pin, 5, fill: green, stroke: white, sw: 1.5));
      b.write(badge(polar(c, 86, bearings[i]), i + 1));
    }
    add(
      'diagrams/miqat_map.svg',
      'Schematic directions of the five miqats around Makkah (not to '
          'scale): 1 north, 2 north-west, 3 north-east, 4 east, 5 south.',
      b.toString(),
    );
  }

  // ---------------------------------------------------------- umrah
  {
    final StringBuffer b = StringBuffer(ground());
    // Bag, folded ihram cloths, sandals, checklist.
    b.write(rect(40, 82, 70, 66, fill: dress, stroke: ink, sw: 2, rx: 8));
    b.write(path('M60 82 v-12 h30 v12', stroke: ink, sw: 3));
    b.write(rect(130, 112, 60, 16, fill: white, stroke: ink, sw: 1.6, rx: 3));
    b.write(rect(130, 128, 60, 16, fill: white, stroke: ink, sw: 1.6, rx: 3));
    b.write(
      path(
        'M206 150 q8 -16 18 0 z M232 150 q8 -16 18 0 z',
        fill: goldText,
        stroke: ink,
        sw: 1.4,
      ),
    );
    b.write(rect(230, 34, 56, 70, fill: paper, stroke: ink, sw: 2, rx: 6));
    for (int i = 0; i < 3; i++) {
      final double y = 52 + i * 18.0;
      b.write(tick(P(244, y), r: 5));
      b.write(line(P(254, y), P(276, y), c: stone, sw: 3));
    }
    b.write(badge(const P(75, 60), 1));
    b.write(badge(const P(160, 98), 2));
    b.write(badge(const P(228, 138), 3));
    b.write(badge(const P(258, 24), 4));
    add(
      'umrah/preparation.svg',
      'Preparation: bag, two ihram cloths (men), sandals, learning checklist.',
      b.toString(),
    );
  }
  {
    // Crossing the miqat line by air, road and sea; ihram before the line.
    final StringBuffer b = StringBuffer();
    b.write(rect(0, 0, 320, 60, fill: greenFill));
    b.write(rect(0, 60, 320, 60, fill: sand));
    b.write(rect(0, 120, 320, 60, fill: '#D5E6EE'));
    b.write(
      dashed(const P(200, 6), const P(200, 174), c: goldText, sw: 3, dash: 6),
    );
    // Plane.
    b.write(
      path(
        'M60 30 l50 0 l12 -4 l4 4 l-4 4 l-12 -4 M84 30 l-10 -12 l8 0 '
        'l14 12 M84 30 l-10 12 l8 0 l14 -12',
        fill: white,
        stroke: ink,
        sw: 1.6,
      ),
    );
    // Car.
    b.write(rect(66, 84, 52, 18, fill: white, stroke: ink, sw: 1.6, rx: 5));
    b.write(path('M76 84 l8 -10 h22 l8 10', fill: white, stroke: ink, sw: 1.6));
    b.write(
      circle(const P(80, 104), 5, fill: ink) +
          circle(const P(106, 104), 5, fill: ink),
    );
    // Ship.
    b.write(
      path('M62 150 h64 l-10 14 h-44 z', fill: white, stroke: ink, sw: 1.6),
    );
    b.write(line(const P(94, 150), const P(94, 128), sw: 2));
    b.write(
      poly(
        [const P(96, 130), const P(114, 146), const P(96, 146)],
        fill: paper,
        stroke: ink,
        sw: 1.4,
      ),
    );
    for (final double y in [30, 92, 150]) {
      b.write(arrow([P(136, y), P(190, y)], head: 7));
      b.write(circle(P(200, y), 6, fill: gold, stroke: ink, sw: 1.2));
    }
    b.write(badge(const P(214, 14), 1));
    add(
      'umrah/miqat_crossing.svg',
      'By air, road or sea: be in ihram when reaching the miqat line (gold).',
      b.toString(),
    );
  }
  add(
    'men/ihram_men.svg',
    'Man in ihram: izar and rida, head uncovered, sandals.',
    ground() +
        man(const P(160, 160), k: 1.9) +
        badge(const P(206, 70), 1) +
        badge(const P(206, 112), 2) +
        badge(const P(206, 150), 3) +
        badge(const P(118, 52), 4),
  );
  add(
    'women/ihram_women.svg',
    'Woman in ihram: her normal modest, loose clothes and head covering; '
        'face and hands uncovered.',
    ground() +
        woman(const P(160, 160), k: 1.9) +
        badge(const P(206, 50), 1) +
        badge(const P(208, 110), 2) +
        badge(const P(116, 52), 3),
  );
  add(
    'umrah/talbiyah.svg',
    'Talbiyah: men raise their voices (larger waves), women say it quietly.',
    ground() +
        man(const P(100, 160), k: 1.5) +
        sound(const P(116, 70), 3) +
        woman(const P(220, 160), k: 1.5) +
        sound(const P(234, 70), 1) +
        badge(const P(100, 34), 1) +
        badge(const P(220, 34), 2),
  );
  {
    final StringBuffer b = StringBuffer(ground());
    b.write(
      path(
        'M110 160 V70 Q160 20 210 70 V160Z',
        fill: greenFill,
        stroke: ink,
        sw: 2,
      ),
    );
    b.write(
      path(
        'M124 160 V76 Q160 40 196 76 V160Z',
        fill: paper,
        stroke: goldText,
        sw: 1.6,
      ),
    );
    // Footprints: right foot (gold) steps in first.
    String foot(P p, String c) => path(
      'M${p}c-4 -2 -5 -10 -1 -14c4 -3 9 0 8 6c0 4 -3 9 -7 8z',
      fill: c,
      stroke: ink,
      sw: 1,
    );
    b.write(foot(const P(162, 132), gold));
    b.write(foot(const P(148, 150), stone));
    b.write(arrow([const P(166, 150), const P(166, 96)], head: 7));
    b.write(badge(const P(186, 132), 1));
    add(
      'umrah/entering_masjid.svg',
      'Entering al-Masjid al-Haram with the right foot first (gold).',
      b.toString(),
    );
  }
  {
    final KaabaTop k = KaabaTop(const P(150, 96), 36);
    final StringBuffer b = StringBuffer();
    b.write(circle(k.c, 84, fill: sand, stroke: stone, sw: 2));
    b.write(
      dashed(
        k.east + const P(6, 0),
        k.c + const P(96, 0),
        c: goldText,
        sw: 2.4,
      ),
    );
    b.write(k.draw());
    b.write(arcArrow(k.c, 70, 6, 70));
    b.write(
      man(k.c + const P(112, 34), k: 0.75, pose: Pose.raise, idtiba: true),
    );
    b.write(badge(k.east + const P(16, 16), 1));
    b.write(badge(k.c + const P(100, -14), 2));
    b.write(badge(polar(k.c, 70, 70) + const P(-12, -10), 3));
    add(
      'umrah/tawaf_start.svg',
      'Tawaf start: at the line of the Black Stone, Kaaba on the left; '
          'raise the right hand towards the stone, then move counter-clockwise.',
      b.toString(),
    );
  }
  {
    final KaabaTop k = KaabaTop(const P(160, 86), 30);
    final StringBuffer b = StringBuffer();
    b.write(circle(k.c, 70, fill: sand, stroke: stone, sw: 2));
    b.write(arcArrow(k.c, 56, 10, 118, sw: 3.5));
    b.write(arcArrow(k.c, 56, 132, 240, sw: 3.5));
    b.write(arcArrow(k.c, 56, 254, 352, sw: 3.5));
    b.write(k.draw());
    b.write(badge(const P(38, 30), 1));
    add(
      'umrah/tawaf_direction.svg',
      'Tawaf direction from above: counter-clockwise, the Kaaba on the left.',
      b.toString(),
    );
  }
  {
    // Black Stone and Yemeni Corner (two close-ups of corners, from above).
    final StringBuffer b = StringBuffer();
    b.write(rect(6, 6, 150, 168, fill: sand, stroke: stone, sw: 2, rx: 12));
    b.write(rect(164, 6, 150, 168, fill: sand, stroke: stone, sw: 2, rx: 12));
    b.write(
      poly(
        [const P(30, 40), const P(100, 100), const P(30, 160)],
        fill: kaaba,
        stroke: ink,
        sw: 1.5,
      ),
    );
    b.write(circle(const P(100, 100), 8, fill: gold, stroke: ink, sw: 1));
    // Raised open hand pointing towards the stone.
    b.write(hand(const P(134, 98)));
    b.write(dashed(const P(122, 100), const P(110, 100), c: goldText, sw: 2));
    b.write(
      poly(
        [const P(190, 40), const P(260, 100), const P(190, 160)],
        fill: kaaba,
        stroke: ink,
        sw: 1.5,
      ),
    );
    b.write(circle(const P(260, 100), 6, fill: stone, stroke: ink, sw: 1));
    // Hand touching the corner.
    b.write(hand(const P(276, 104)));
    b.write(badge(const P(100, 128), 1));
    b.write(badge(const P(260, 128), 2));
    add(
      'umrah/black_stone_yemeni_corner.svg',
      'Black Stone (1): touch or kiss if easy, otherwise point to it. '
          'Yemeni Corner (2): touch if easy, without pointing.',
      b.toString(),
    );
  }
  {
    // Idtiba and ramal (men, tawaf of Umrah / arrival).
    final StringBuffer b = StringBuffer(ground());
    b.write(man(const P(90, 160), k: 1.7, idtiba: true));
    b.write(badge(const P(48, 66), 1));
    const P c = P(236, 90);
    b.write(circle(c, 48, stroke: stone, sw: 6));
    for (int i = 0; i < 7; i++) {
      final double a0 = 90 - i * 360 / 7 + 4, a1 = a0 - 360 / 7 + 8;
      b.write(
        path(
          'M${polar(c, 48, a0)}A48 48 0 0 1 ${polar(c, 48, a1)}',
          stroke: i < 3 ? green : muted,
          sw: 6,
        ),
      );
    }
    b.write(man(c + const P(0, 26), k: 0.6, pose: Pose.walk, idtiba: true));
    b.write(motion(c + const P(0, 26), k: 0.6, c: green));
    b.write(badge(c + const P(56, -42), 2));
    add(
      'men/idtiba_ramal.svg',
      "Men only: idtiba' (right shoulder uncovered) during this tawaf; "
          'ramal (brisk walk) in the first three rounds (green).',
      b.toString(),
    );
  }
  {
    // Worshipper on the line Kaaba -> Maqam, so the Maqam is between him
    // and the Kaaba.
    final KaabaTop k = KaabaTop(const P(95, 135), 30);
    final StringBuffer b = StringBuffer();
    b.write(rect(0, 0, 320, 180, fill: sand));
    b.write(k.draw(maqamMark: true, hijr: false));
    const P dir = P(0.7071, -0.7071);
    final P torso = k.maqam + dir * 50;
    b.write(dashed(torso - dir * 12, k.maqam + dir * 8, c: goldText));
    b.write(man(torso + const P(0, 30), k: 0.85, pose: Pose.pray));
    b.write(badge(k.maqam + const P(-16, -12), 1));
    b.write(badge(torso + const P(24, -6), 2));
    add(
      'umrah/prayer_after_tawaf.svg',
      'After tawaf: two rak\'ahs behind Maqam Ibrahim (1) if possible, '
          'facing the Kaaba (2: worshipper).',
      b.toString(),
    );
  }
  {
    final StringBuffer b = StringBuffer(ground());
    b.write(rect(70, 60, 40, 100, fill: stone, stroke: ink, sw: 2, rx: 6));
    b.write(path('M110 80 h20 v10', stroke: ink, sw: 4));
    for (int i = 0; i < 3; i++) {
      b.write(circle(P(130, 100 + i * 9.0), 2.4, fill: water));
    }
    b.write(
      path('M196 96 h44 l-6 60 h-32z', fill: '#E8F1F6', stroke: ink, sw: 2),
    );
    b.write(path('M200 112 h36 l-4 40 h-28z', fill: water, stroke: null));
    b.write(badge(const P(90, 46), 1));
    b.write(badge(const P(218, 82), 2));
    add(
      'umrah/drinking_zamzam.svg',
      'Drinking Zamzam water after tawaf.',
      b.toString(),
    );
  }
  {
    final StringBuffer b = StringBuffer();
    b.write(rect(0, 0, 320, 180, fill: sand));
    b.write(hill(10, 130, 176, 60));
    b.write(hill(190, 310, 176, 60));
    b.write(man(const P(70, 128), k: 1, pose: Pose.raise));
    b.write(kaabaFront(150, 30, 20));
    b.write(dashed(const P(84, 70), const P(146, 44), c: goldText));
    b.write(arrow([const P(122, 150), const P(198, 150)], head: 7));
    b.write(badge(const P(70, 160), 1));
    b.write(badge(const P(250, 160), 2));
    b.write(badge(const P(160, 76), 3));
    add(
      'umrah/safa_marwah.svg',
      'Safa (1) and Marwah (2): on Safa face the Kaaba (3), remember Allah '
          'and supplicate, then walk to Marwah.',
      b.toString(),
    );
  }
  {
    final StringBuffer b = StringBuffer();
    b.write(rect(0, 0, 320, 180, fill: sand));
    b.write(rect(110, 0, 100, 180, fill: greenFill));
    b.write(rect(110, 6, 6, 168, fill: green));
    b.write(rect(204, 6, 6, 168, fill: green));
    b.write(man(const P(170, 84), k: 0.95, pose: Pose.walk));
    b.write(motion(const P(170, 84), k: 0.95, c: green));
    b.write(woman(const P(170, 168), k: 0.95, pose: Pose.walk));
    b.write(arrow([const P(30, 60), const P(96, 60)], c: muted, head: 7));
    b.write(arrow([const P(224, 60), const P(290, 60)], c: muted, head: 7));
    b.write(badge(const P(126, 20), 1));
    b.write(badge(const P(230, 100), 2));
    b.write(badge(const P(230, 150), 3));
    add(
      'umrah/green_markers.svg',
      'Between the green markers (1): men walk briskly (2); women walk '
          'normally (3).',
      b.toString(),
    );
  }
  {
    final StringBuffer b = StringBuffer();
    b.write(rect(6, 6, 150, 168, fill: sand, stroke: stone, sw: 2, rx: 12));
    b.write(rect(164, 6, 150, 168, fill: sand, stroke: stone, sw: 2, rx: 12));
    // Shaved head (left), shortened all over (right).
    b.write(circle(const P(81, 96), 34, fill: paper, stroke: ink, sw: 2));
    b.write(path('M38 150 q43 -40 86 0', fill: white, stroke: ink, sw: 2));
    b.write(
      path('M60 58 l8 -10 h18 l-6 10z', fill: muted, stroke: ink, sw: 1.4),
    );
    b.write(circle(const P(239, 96), 34, fill: paper, stroke: ink, sw: 2));
    b.write(
      path(
        'M205 92 q34 -48 68 0 q-4 -30 -34 -32 q-30 2 -34 32z',
        fill: '#4A3F35',
        stroke: ink,
        sw: 1.4,
      ),
    );
    b.write(path('M196 150 q43 -40 86 0', fill: white, stroke: ink, sw: 2));
    b.write(scissors(const P(286, 44)));
    b.write(badge(const P(81, 162), 1));
    b.write(badge(const P(239, 162), 2));
    add(
      'men/hair_men.svg',
      'Men: shave the head (1, better) or shorten hair from the whole '
          'head (2).',
      b.toString(),
    );
  }
  {
    final StringBuffer b = StringBuffer(rect(0, 0, 320, 180, fill: sand));
    // A lock of hair held between fingers; the cut at a fingertip's length.
    b.write(path('M70 20 q40 60 30 140', stroke: '#4A3F35', sw: 14));
    b.write(rect(84, 118, 36, 18, fill: paper, stroke: ink, sw: 1.6, rx: 8));
    b.write(line(const P(70, 148), const P(130, 148), c: goldText, sw: 2));
    b.write(line(const P(70, 162), const P(130, 162), c: goldText, sw: 2));
    b.write(path('M150 140 l40 10 m-40 4 l40 -14', stroke: ink, sw: 2.4));
    b.write(circle(const P(198, 150), 6, stroke: ink, sw: 2));
    b.write(circle(const P(198, 136), 6, stroke: ink, sw: 2));
    b.write(woman(const P(262, 168), k: 1.4));
    b.write(badge(const P(140, 155), 1));
    add(
      'women/hair_women.svg',
      "Women shorten: about a fingertip's length cut from the hair (1); "
          'they do not shave.',
      b.toString(),
    );
  }
  {
    final StringBuffer b = StringBuffer(ground());
    b.write(kaabaFront(126, 70, 56));
    b.write(tick(const P(232, 52), r: 20));
    b.write(arcArrow(const P(160, 100), 74, 200, 340, col: goldText, sw: 2));
    add(
      'umrah/umrah_complete.svg',
      'Umrah complete after the hair is cut.',
      b.toString(),
    );
  }

  // ---------------------------------------------------------- hajj
  {
    final StringBuffer b = StringBuffer(ground());
    b.write(rect(36, 84, 66, 64, fill: dress, stroke: ink, sw: 2, rx: 8));
    b.write(path('M54 84 v-12 h30 v12', stroke: ink, sw: 3));
    // Calendar: six days (8th-13th) as squares; 9th (Arafah) gold.
    b.write(rect(130, 40, 160, 100, fill: paper, stroke: ink, sw: 2, rx: 8));
    b.write(rect(130, 40, 160, 20, fill: green, rx: 8));
    for (int i = 0; i < 6; i++) {
      b.write(
        rect(
          140 + i * 24.0,
          76,
          18,
          18,
          fill: i == 1 ? gold : greenFill,
          stroke: ink,
          sw: 1.2,
          rx: 3,
        ),
      );
    }
    b.write(badge(const P(69, 64), 1));
    b.write(badge(const P(210, 120), 2));
    add(
      'hajj/preparation.svg',
      'Preparing for Hajj: travel bag and the six days of Hajj (8th to '
          '13th Dhul-Hijjah; the 9th, Arafah, in gold).',
      b.toString(),
    );
  }
  // Hajj type timelines: where the ihram starts, ends and pauses.
  String timeline({required bool split, required bool hady}) {
    final StringBuffer b = StringBuffer(rect(0, 0, 320, 180, fill: sand));
    b.write(line(const P(20, 120), const P(300, 120), c: stone, sw: 3));
    if (split) {
      b.write(rect(20, 92, 90, 20, fill: white, stroke: ink, sw: 1.6, rx: 10));
      b.write(dashed(const P(116, 102), const P(170, 102), c: muted, sw: 3));
      b.write(
        rect(176, 92, 104, 20, fill: white, stroke: ink, sw: 1.6, rx: 10),
      );
      b.write(kaabaFront(52, 46, 22));
      b.write(badge(const P(64, 140), 1));
      b.write(badge(const P(143, 140), 2));
      b.write(badge(const P(228, 140), 3));
    } else {
      b.write(rect(20, 92, 260, 20, fill: white, stroke: ink, sw: 1.6, rx: 10));
      b.write(kaabaFront(52, 46, 22));
      b.write(badge(const P(64, 140), 1));
      b.write(badge(const P(228, 140), 3));
    }
    b.write(hill(196, 252, 88, 50, fill: stone));
    if (hady) {
      b.write(sheep(const P(292, 70), 0.8) + badge(const P(296, 140), 4));
    }
    return b.toString();
  }

  add(
    'hajj/ihram_tamattu.svg',
    "Tamattu': ihram for Umrah (1), out of ihram until the 8th (2), new "
        'ihram for Hajj (3); hady required (4).',
    timeline(split: true, hady: true),
  );
  add(
    'hajj/ihram_qiran.svg',
    'Qiran: one ihram for Umrah and Hajj together (1) until the 10th (3); '
        'hady required (4).',
    timeline(split: false, hady: true),
  );
  add(
    'hajj/ihram_ifrad.svg',
    'Ifrad: one ihram for Hajj only (1) until the 10th (3); no hady '
        'required.',
    timeline(split: false, hady: false),
  );
  {
    final StringBuffer b = StringBuffer(ground());
    b.write(kaabaFront(40, 70, 46));
    b.write(
      path(
        'M150 160 v-60 h50 v60z M160 100 l15 -18 l15 18',
        fill: paper,
        stroke: ink,
        sw: 2,
      ),
    );
    b.write(man(const P(250, 160), k: 1.2, sewn: true));
    b.write(badge(const P(175, 136), 1));
    b.write(badge(const P(250, 64), 2));
    add(
      'hajj/makkah_stay.svg',
      "Tamattu': staying in Makkah after Umrah (1), in ordinary clothes "
          '(2), until the 8th.',
      b.toString(),
    );
  }
  {
    final StringBuffer b = StringBuffer(ground(150));
    for (int r = 0; r < 2; r++) {
      for (int i = 0; i < 6; i++) {
        b.write(tent(P(40 + i * 48.0 + r * 24, 110 + r * 40.0), 1.2));
      }
    }
    for (int i = 0; i < 5; i++) {
      b.write(
        circle(
          P(110 + i * 26.0, 30),
          7,
          fill: i == 4 ? gold : greenFill,
          stroke: ink,
          sw: 1.2,
        ),
      );
    }
    b.write(badge(const P(80, 30), 1));
    add(
      'hajj/mina.svg',
      'Mina (8th): tents; the five prayers from Dhuhr to Fajr (1).',
      b.toString(),
    );
  }
  {
    final StringBuffer b = StringBuffer(ground(150));
    b.write(hill(200, 300, 150, 84));
    b.write(line(const P(250, 112), const P(250, 92), c: white, sw: 4));
    b.write(sun(const P(70, 34), 10));
    b.write(arcArrow(const P(160, 140), 110, 140, 30, col: goldText, sw: 2));
    b.write(circle(polar(const P(160, 140), 110, 26), 8, fill: '#E58A3A'));
    b.write(man(const P(120, 150), k: 1.3, pose: Pose.raise));
    b.write(woman(const P(170, 150), k: 1.3, pose: Pose.raise));
    b.write(badge(const P(250, 160), 1));
    b.write(badge(const P(70, 60), 2));
    b.write(badge(const P(270, 54), 3));
    add(
      'hajj/arafah.svg',
      'Arafah (9th): standing and supplicating from after midday (2) until '
          'sunset (3); the Mount of Mercy (1) is not required to climb.',
      b.toString(),
    );
  }
  {
    final StringBuffer b = StringBuffer(rect(0, 0, 320, 180, fill: skyNight));
    b.write(path('M0 140 L320 140 L320 180 L0 180Z', fill: sand, stroke: null));
    b.write(
      path(
        'M60 30a14 14 0 1 0 10 24a12 12 0 1 1 -10 -24z',
        fill: gold,
        stroke: null,
      ),
    );
    for (final P s in const [
      P(120, 30),
      P(180, 50),
      P(240, 24),
      P(286, 60),
      P(150, 80),
    ]) {
      b.write(circle(s, 1.8, fill: white));
    }
    // Resting pilgrim lying down.
    b.write(rect(140, 126, 70, 12, fill: white, stroke: ink, sw: 1.6, rx: 6));
    b.write(circle(const P(134, 128), 6.5, fill: paper, stroke: ink, sw: 1.8));
    for (int i = 0; i < 7; i++) {
      b.write(pebble(P(236 + (i % 4) * 12.0, 152 + (i ~/ 4) * 10.0), 3.2));
    }
    b.write(badge(const P(60, 80), 1));
    b.write(badge(const P(176, 108), 2));
    b.write(badge(const P(256, 132), 3));
    add(
      'hajj/muzdalifah.svg',
      'Muzdalifah (night of the 10th): Maghrib and Isha (1), resting (2), '
          'pebbles may be picked up here (3).',
      b.toString(),
    );
  }
  {
    final StringBuffer b = StringBuffer(rect(0, 0, 320, 180, fill: sand));
    // Seven pebbles, each about the size of a chickpea (fingertip scale).
    for (int i = 0; i < 7; i++) {
      b.write(pebble(P(40 + i * 26.0, 70), 6));
    }
    b.write(
      path(
        'M210 120 q20 -40 50 -40 q20 0 20 20 v50 h-70z',
        fill: paper,
        stroke: ink,
        sw: 2,
      ),
    );
    b.write(pebble(const P(250, 76), 6));
    b.write(badge(const P(118, 40), 1));
    b.write(badge(const P(286, 66), 2));
    add(
      'hajj/pebbles.svg',
      'Pebbles: seven per jamrah each time (1), small like a chickpea, '
          'held between the fingers (2).',
      b.toString(),
    );
  }
  {
    final StringBuffer b = StringBuffer(ground());
    b.write(sheep(const P(150, 130), 2));
    b.write(rect(222, 30, 76, 60, fill: paper, stroke: ink, sw: 2, rx: 6));
    b.write(rect(222, 30, 76, 14, fill: green, rx: 6));
    for (int i = 0; i < 4; i++) {
      b.write(
        rect(
          228 + i * 17.0,
          54,
          13,
          13,
          fill: greenFill,
          stroke: ink,
          sw: 1,
          rx: 2,
        ),
      );
    }
    b.write(badge(const P(150, 60), 1));
    b.write(badge(const P(260, 104), 2));
    add(
      'hajj/hady.svg',
      'Hady: a sacrificial animal (1), slaughtered on the Day of Sacrifice '
          'or the days of Tashreeq (2).',
      b.toString(),
    );
  }
  {
    final KaabaTop k = KaabaTop(const P(130, 96), 30);
    final StringBuffer b = StringBuffer();
    b.write(circle(k.c, 72, fill: sand, stroke: stone, sw: 2));
    b.write(k.draw());
    b.write(arcArrow(k.c, 58, 10, 330));
    b.write(arrow([const P(214, 96), const P(306, 96)], c: goldText, head: 8));
    b.write(badge(const P(230, 76), 1));
    add(
      'hajj/farewell_tawaf.svg',
      'Farewell tawaf: the last act before leaving Makkah (1: departure).',
      b.toString(),
    );
  }

  // -------------------------------------------------- common mistakes
  add(
    'common_mistakes/ihram_men_clothing.svg',
    'Men: ihram cloths (correct) vs sewn, body-shaped clothes (incorrect).',
    panels(
      man(const P(81, 160), k: 1.6),
      man(const P(239, 160), k: 1.6, sewn: true),
    ),
  );
  {
    String kTop(double cx, bool ccw) {
      final KaabaTop k = KaabaTop(P(cx, 96), 24);
      return k.draw() +
          (ccw
              ? arcArrow(k.c, 48, 20, 160) + arcArrow(k.c, 48, 200, 340)
              : arcArrow(k.c, 48, 160, 20, col: red) +
                    arcArrow(k.c, 48, 340, 200, col: red));
    }

    add(
      'common_mistakes/tawaf_direction.svg',
      'Tawaf counter-clockwise, Kaaba on the left (correct) vs clockwise '
          '(incorrect).',
      panels(kTop(81, true), kTop(239, false)),
    );
  }
  {
    String route(double cx, bool outside) {
      final KaabaTop k = KaabaTop(P(cx, 100), 26);
      final StringBuffer b = StringBuffer(k.draw());
      if (outside) {
        b.write(arcArrow(k.c, 50, 60, 220));
      } else {
        // Cutting between the Hijr and the Kaaba wall.
        // Hugging the north-west wall, inside the Hijr.
        const P out = P(-4.5, -4.5);
        b.write(
          arrow(
            [
              k.north + const P(12, -2),
              k.north + out,
              k.west + out,
              k.west + const P(-2, 12),
            ],
            c: red,
            head: 8,
          ),
        );
      }
      return b.toString();
    }

    add(
      'common_mistakes/tawaf_route_hijr.svg',
      'Going round outside Hijr Ismail (correct) vs passing between the '
          'Hijr and the Kaaba (incorrect).',
      panels(route(81, true), route(239, false)),
    );
  }
  {
    String count(double cx, bool fromStone) {
      final KaabaTop k = KaabaTop(P(cx, 100), 24);
      final StringBuffer b = StringBuffer();
      b.write(
        dashed(
          k.east + const P(6, 0),
          k.c + const P(62, 0),
          c: goldText,
          sw: 2,
        ),
      );
      b.write(k.draw(hijr: true));
      if (fromStone) {
        b.write(circle(polar(k.c, 50, 2), 4, fill: green));
        b.write(arcArrow(k.c, 50, 6, 352));
      } else {
        b.write(circle(polar(k.c, 50, 140), 4, fill: red));
        b.write(arcArrow(k.c, 50, 144, 360 + 130, col: red));
      }
      return b.toString();
    }

    add(
      'common_mistakes/tawaf_count.svg',
      'A round starts and ends at the Black Stone line (correct) vs '
          'starting elsewhere (incorrect).',
      panels(count(81, true), count(239, false)),
    );
  }
  {
    String sai(double x0, bool oneWay) {
      final StringBuffer b = StringBuffer();
      b.write(hill(x0 + 6, x0 + 40, 150, 100));
      b.write(hill(x0 + 104, x0 + 138, 150, 100));
      if (oneWay) {
        b.write(arrow([P(x0 + 34, 80), P(x0 + 110, 80)], head: 7));
        b.write(badge(P(x0 + 72, 64), 1));
        b.write(
          arrow([P(x0 + 110, 112), P(x0 + 34, 112)], c: goldText, head: 7),
        );
        b.write(badge(P(x0 + 72, 128), 2));
      } else {
        b.write(
          arrow(
            [
              P(x0 + 34, 80),
              P(x0 + 110, 80),
              P(x0 + 120, 96),
              P(x0 + 110, 112),
              P(x0 + 34, 112),
            ],
            c: red,
            head: 7,
          ),
        );
        b.write(badge(P(x0 + 72, 96), 1));
      }
      return b.toString();
    }

    add(
      'common_mistakes/sai_count.svg',
      'Safa to Marwah is one passage and the return another (correct) vs '
          'counting the round trip as one (incorrect).',
      panels(sai(6, true), sai(164, false)),
    );
  }
  {
    String throws(double cx, bool separate) {
      final StringBuffer b = StringBuffer(pillar(P(cx + 30, 150), 1.1));
      if (separate) {
        for (int i = 0; i < 7; i++) {
          final double y = 60 + i * 9.0;
          b.write(
            path(
              'M${f(cx - 50)} ${f(y + 30)}Q${f(cx - 10)} ${f(y - 6)} '
              '${f(cx + 22)} ${f(y + 20)}',
              stroke: green,
              sw: 1.6,
            ),
          );
          b.write(pebble(P(cx + 24, y + 22), 2.4));
        }
      } else {
        b.write(
          path(
            'M${f(cx - 50)} 120Q${f(cx - 10)} 70 ${f(cx + 22)} 100',
            stroke: red,
            sw: 3,
          ),
        );
        for (int i = 0; i < 7; i++) {
          b.write(pebble(P(cx + 18 + (i % 3) * 5.0, 96 + (i ~/ 3) * 5.0), 2.4));
        }
      }
      return b.toString();
    }

    add(
      'common_mistakes/jamarat_throws.svg',
      'Seven separate throws (correct) vs throwing all seven at once, '
          'which counts as one throw (incorrect).',
      panels(throws(70, true), throws(228, false)),
    );
  }
  {
    String headW(double cx, bool shorten) {
      final StringBuffer b = StringBuffer();
      b.write(woman(P(cx, 166), k: 1.5));
      if (shorten) {
        b.write(scissors(P(cx + 44, 76)));
      } else {
        b.write(
          path(
            'M${f(cx + 28)} 76 l8 -10 h18 l-6 10z',
            fill: muted,
            stroke: ink,
            sw: 1.4,
          ),
        );
      }
      return b.toString();
    }

    add(
      'common_mistakes/hair_women.svg',
      'Women shorten their hair (correct); women do not shave the head '
          '(incorrect).',
      panels(headW(70, true), headW(228, false)),
    );
  }
  _topics(add);
  return out;
}

void main(List<String> args) {
  final String root = args.isEmpty ? 'assets/images' : args.first;
  final Map<String, String> files = build();
  for (final MapEntry<String, String> e in files.entries) {
    final File file = File('$root/${e.key}')..createSync(recursive: true);
    file.writeAsStringSync(e.value);
  }
  stdout.writeln('${files.length} illustrations written to $root/');
}

// ------------------------------------------------------------- topics
// Pictures for the guidance topics (prohibitions, fidya, men, women,
// special circumstances), added at the owner's request so no topic page
// shows an empty picture box. Pictograms only: no faces, no Arabic
// wording, nothing a ruling depends on.

/// A big red "not allowed" cross in the top-right corner.
String _notAllowed() => cross(const P(292, 28), r: 16);

/// Perfume bottle with a spray of mist.
String _bottle(P c, {double k = 1}) {
  P q(double dx, double dy) => P(c.x + dx * k, c.y + dy * k);
  final StringBuffer b = StringBuffer();
  b.write(
    rect(
      c.x - 16 * k,
      c.y - 10 * k,
      32 * k,
      40 * k,
      fill: '#F3E6C8',
      stroke: ink,
      sw: 2,
      rx: 8 * k,
    ),
  );
  b.write(
    rect(
      c.x - 6 * k,
      c.y - 20 * k,
      12 * k,
      10 * k,
      fill: gold,
      stroke: ink,
      sw: 1.6,
    ),
  );
  b.write(
    rect(
      c.x - 9 * k,
      c.y - 28 * k,
      18 * k,
      8 * k,
      fill: ink,
      stroke: ink,
      sw: 1,
      rx: 2,
    ),
  );
  b.write(
    rect(
      c.x - 10 * k,
      c.y + 2 * k,
      20 * k,
      14 * k,
      fill: white,
      stroke: goldText,
      sw: 1.2,
      rx: 2,
    ),
  );
  for (int i = 0; i < 3; i++) {
    for (int j = 0; j < 3; j++) {
      b.write(
        circle(q(-22 - i * 8.0, -26 + j * 7.0 - i * 2.0), 1.8, fill: muted),
      );
    }
  }
  return b.toString();
}

/// A razor (handle and blade).
String _razor(P c, {double k = 1}) =>
    rect(
      c.x - 4 * k,
      c.y,
      8 * k,
      30 * k,
      fill: dress,
      stroke: ink,
      sw: 1.6,
      rx: 3,
    ) +
    rect(
      c.x - 14 * k,
      c.y - 8 * k,
      28 * k,
      8 * k,
      fill: '#D9DEE0',
      stroke: ink,
      sw: 1.6,
      rx: 1,
    );

/// A lock of hair (three wavy strands).
String _hairLock(P c, {double k = 1}) {
  final StringBuffer b = StringBuffer();
  for (int i = -1; i <= 1; i++) {
    final double x = c.x + i * 8 * k;
    b.write(
      path(
        'M${f(x)} ${f(c.y - 30 * k)}Q${f(x + 8 * k)} ${f(c.y - 15 * k)} '
        '${f(x)} ${f(c.y)}Q${f(x - 8 * k)} ${f(c.y + 15 * k)} '
        '${f(x)} ${f(c.y + 30 * k)}',
        stroke: '#3A2E25',
        sw: 4 * k,
      ),
    );
  }
  return b.toString();
}

/// Nail clippers.
String _clippers(P c, {double k = 1}) =>
    path(
      'M${c + P(-26 * k, -4 * k)}L${c + P(22 * k, -4 * k)}'
      'Q${c + P(28 * k, 0)} ${c + P(22 * k, 4 * k)}L${c + P(-26 * k, 4 * k)}Z',
      fill: '#D9DEE0',
      stroke: ink,
      sw: 1.6,
    ) +
    line(c + P(-24 * k, -6 * k), c + P(16 * k, -16 * k), sw: 3) +
    circle(c + P(-18 * k, 0), 2.2 * k, fill: ink);

/// Two linked rings.
String _rings(P c, {double k = 1}) =>
    circle(c + P(-12 * k, 0), 18 * k, stroke: gold, sw: 5 * k) +
    circle(c + P(12 * k, 0), 18 * k, stroke: goldText, sw: 5 * k) +
    poly(
      [
        c + P(-12 * k, -24 * k),
        c + P(-6 * k, -30 * k),
        c + P(-12 * k, -36 * k),
        c + P(-18 * k, -30 * k),
      ],
      fill: water,
      stroke: ink,
      sw: 1.2,
    );

/// A heart.
String _heart(P c, {double k = 1, String fill = '#C9605B'}) => path(
  'M${c + P(0, 14 * k)}C${c + P(-26 * k, -2 * k)} ${c + P(-14 * k, -22 * k)} '
  '${c + P(0, -10 * k)}C${c + P(14 * k, -22 * k)} ${c + P(26 * k, -2 * k)} '
  '${c + P(0, 14 * k)}Z',
  fill: fill,
  stroke: ink,
  sw: 1.8,
);

/// A gazelle standing, facing left.
String _gazelle(P p, {double k = 1}) {
  P q(double dx, double dy) => P(p.x + dx * k, p.y + dy * k);
  const String fur = '#C49A6C';
  return line(q(-14, -18), q(-16, 0), sw: 2.4 * k) +
      line(q(-8, -18), q(-6, 0), sw: 2.4 * k) +
      line(q(12, -18), q(10, 0), sw: 2.4 * k) +
      line(q(18, -18), q(20, 0), sw: 2.4 * k) +
      path(
        'M${q(-20, -30)}Q${q(-20, -18)} ${q(-10, -16)}L${q(18, -16)}'
        'Q${q(26, -18)} ${q(24, -28)}Q${q(20, -34)} ${q(8, -34)}'
        'L${q(-12, -34)}Q${q(-20, -34)} ${q(-20, -30)}Z',
        fill: fur,
        stroke: ink,
        sw: 1.6,
      ) +
      path('M${q(-14, -32)}L${q(-22, -50)}', stroke: fur, sw: 6 * k) +
      path(
        'M${q(-20, -54)}Q${q(-30, -56)} ${q(-32, -50)}Q${q(-28, -46)} '
        '${q(-20, -48)}Z',
        fill: fur,
        stroke: ink,
        sw: 1.4,
      ) +
      path('M${q(-20, -54)}Q${q(-18, -66)} ${q(-12, -70)}', sw: 1.8) +
      path('M${q(-23, -54)}Q${q(-24, -66)} ${q(-18, -72)}', sw: 1.8) +
      line(q(24, -28), q(28, -22), sw: 2);
}

/// A bowl of food (for feeding the poor).
String _bowl(P c, {double k = 1}) {
  final StringBuffer b = StringBuffer();
  for (int i = 0; i < 6; i++) {
    b.write(
      circle(
        c + P((-15 + i * 6.0) * k, -6 * k - (i % 2) * 3 * k),
        4 * k,
        fill: '#B8863B',
        stroke: ink,
        sw: 1,
      ),
    );
  }
  b.write(
    path(
      'M${c + P(-24 * k, -4 * k)}L${c + P(24 * k, -4 * k)}'
      'Q${c + P(22 * k, 16 * k)} ${c + P(0, 16 * k)}'
      'Q${c + P(-22 * k, 16 * k)} ${c + P(-24 * k, -4 * k)}Z',
      fill: white,
      stroke: ink,
      sw: 1.8,
    ),
  );
  return b.toString();
}

/// A calendar page with [n] marked days.
String _calendar(P c, int n, {double k = 1}) {
  final StringBuffer b = StringBuffer();
  b.write(
    rect(
      c.x - 24 * k,
      c.y - 22 * k,
      48 * k,
      46 * k,
      fill: white,
      stroke: ink,
      sw: 1.8,
      rx: 4,
    ),
  );
  b.write(
    rect(
      c.x - 24 * k,
      c.y - 22 * k,
      48 * k,
      12 * k,
      fill: green,
      stroke: ink,
      sw: 1.8,
      rx: 4,
    ),
  );
  for (int i = 0; i < 6; i++) {
    final P d = c + P((-14 + (i % 3) * 14.0) * k, (2 + (i ~/ 3) * 12.0) * k);
    b.write(circle(d, 4 * k, fill: i < n ? goldText : stone, stroke: null));
  }
  return b.toString();
}

/// A wheelchair seen from the side with a seated figure, facing right.
String _wheelchair(P p, {double k = 1}) {
  P q(double dx, double dy) => P(p.x + dx * k, p.y + dy * k);
  return circle(q(-4, -14), 14 * k, fill: 'none', stroke: ink, sw: 2.4) +
      circle(q(-4, -14), 2 * k, fill: ink) +
      circle(q(18, -4), 4 * k, fill: 'none', stroke: ink, sw: 2) +
      path('M${q(-14, -30)}L${q(-10, -46)}', sw: 2.6) +
      path('M${q(-12, -30)}L${q(10, -30)}L${q(18, -8)}', sw: 2.6) +
      rect(
        p.x - 10 * k,
        p.y - 54 * k,
        18 * k,
        24 * k,
        fill: white,
        stroke: ink,
        sw: 1.6,
        rx: 3,
      ) +
      line(q(6, -32), q(16, -22), sw: 2.6 * k) +
      line(q(16, -22), q(16, -10), sw: 2.6 * k) +
      line(q(2, -48), q(10, -38), sw: 2.4 * k) +
      head(q(0, -62), k);
}

/// A first-aid symbol: white disc with a red crescent.
String _crescentAid(P c, {double r = 22}) =>
    circle(c, r, fill: white, stroke: ink, sw: 2) +
    circle(c + P(-r * 0.08, 0), r * 0.6, fill: red) +
    circle(c + P(r * 0.18, -r * 0.04), r * 0.5, fill: white);

/// A clock face.
String _clock(P c, {double r = 16}) =>
    circle(c, r, fill: white, stroke: ink, sw: 2) +
    line(c, c + P(0, -r * 0.65), sw: 2.4) +
    line(c, c + P(r * 0.5, 0), sw: 2.4) +
    circle(c, 2, fill: ink);

/// A road barrier (striped bar on two posts).
String _barrier(P c, {double k = 1}) {
  final StringBuffer b = StringBuffer();
  b.write(line(c + P(-30 * k, 0), c + P(-30 * k, 30 * k), sw: 3));
  b.write(line(c + P(30 * k, 0), c + P(30 * k, 30 * k), sw: 3));
  b.write(
    rect(
      c.x - 38 * k,
      c.y - 10 * k,
      76 * k,
      12 * k,
      fill: white,
      stroke: ink,
      sw: 1.8,
      rx: 2,
    ),
  );
  for (int i = 0; i < 4; i++) {
    b.write(
      rect(c.x + (-34 + i * 19.0) * k, c.y - 10 * k, 9 * k, 12 * k, fill: red),
    );
  }
  return b.toString();
}

/// A phone handset.
String _phone(P c, {double k = 1}) => path(
  'M${c + P(-10 * k, -18 * k)}Q${c + P(-18 * k, -10 * k)} '
  '${c + P(-8 * k, 6 * k)}Q${c + P(4 * k, 20 * k)} ${c + P(16 * k, 14 * k)}'
  'L${c + P(10 * k, 6 * k)}L${c + P(4 * k, 10 * k)}'
  'Q${c + P(-4 * k, 4 * k)} ${c + P(-6 * k, -4 * k)}'
  'L${c + P(-2 * k, -10 * k)}Z',
  fill: green,
  stroke: ink,
  sw: 1.6,
);

void _topics(void Function(String file, String comment, String body) add) {
  // Perfume after ihram.
  add(
    'topics/perfume.svg',
    'A man in ihram and a perfume bottle with a red cross: no perfume on '
        'the body, clothing or food after entering ihram.',
    ground() +
        man(const P(100, 160), k: 1.6) +
        _bottle(const P(210, 100), k: 1.4) +
        _notAllowed(),
  );
  // Cutting hair.
  add(
    'topics/hair.svg',
    'A lock of hair, scissors and a razor with a red cross: no cutting, '
        'shaving or removing hair during ihram.',
    ground() +
        _hairLock(const P(110, 90), k: 1.4) +
        scissors(const P(185, 70), k: 1.6) +
        _razor(const P(220, 104), k: 1.2) +
        _notAllowed(),
  );
  // Cutting nails.
  add(
    'topics/nails.svg',
    'An open hand and nail clippers with a red cross: no cutting nails '
        'during ihram.',
    ground() +
        hand(const P(120, 110), k: 3) +
        _clippers(const P(220, 100), k: 1.4) +
        _notAllowed(),
  );
  // Head covering for men.
  {
    String capped(P p) =>
        man(p, k: 1.6) +
        path(
          'M${p + const P(-11, -100)}Q${p + const P(0, -118)} '
          '${p + const P(11, -100)}Z',
          fill: white,
          stroke: ink,
          sw: 1.8,
        );
    add(
      'topics/head_covering_men.svg',
      'Men in ihram: head uncovered (correct) vs a cap on the head '
          '(incorrect).',
      panels(man(const P(81, 160), k: 1.6), capped(const P(239, 160))),
    );
  }
  // Hunting.
  add(
    'topics/hunting.svg',
    'A gazelle with a red cross: no hunting of wild land animals, no help '
        'in hunting, during ihram.',
    ground() +
        hill(30, 140, 160, 120, fill: sand) +
        _gazelle(const P(170, 160), k: 1.6) +
        _notAllowed(),
  );
  // Marriage contracts.
  add(
    'topics/marriage.svg',
    'Two linked rings with a red cross: no marriage contract or proposal '
        'during ihram.',
    ground() + _rings(const P(160, 96), k: 1.6) + _notAllowed(),
  );
  // Intimacy.
  add(
    'topics/intimacy.svg',
    'Two hearts with a red cross: marital relations and their preliminaries '
        'are not allowed during ihram.',
    ground() +
        _heart(const P(140, 96), k: 1.6) +
        _heart(const P(180, 96), k: 1.6, fill: '#E8A29E') +
        _notAllowed(),
  );
  // Fidya of choice: three options.
  add(
    'topics/fidya.svg',
    'Fidya of choice, one of three: (1) slaughter a sheep, (2) feed six '
        'poor people, (3) fast three days.',
    ground() +
        sheep(const P(60, 120), 1.6) +
        badge(const P(60, 158), 1) +
        _bowl(const P(160, 112), k: 1.4) +
        badge(const P(160, 158), 2) +
        _calendar(const P(260, 108), 3, k: 1.3) +
        badge(const P(260, 158), 3),
  );
  // Dam.
  add(
    'topics/dam.svg',
    'Dam: a sheep slaughtered in the Haram area (schematic).',
    ground() +
        tent(const P(70, 160), 2.2) +
        sheep(const P(170, 136), 2.2) +
        kaabaFront(246, 102, 34),
  );
  // Compensation for intercourse.
  add(
    'topics/intimacy_compensation.svg',
    'Compensation for marital relations during ihram: an animal '
        '(a camel or a sheep, depending on when it happened).',
    ground() +
        _heart(const P(80, 90), k: 1.4) +
        cross(const P(104, 66), r: 12) +
        arrow([const P(124, 100), const P(170, 100)], head: 8) +
        sheep(const P(230, 130), 2),
  );
  // Menstruation and postpartum bleeding.
  {
    String rites(double x0) =>
        hill(x0 + 10, x0 + 140, 150, 96) + woman(P(x0 + 106, 150), k: 1.3);
    String tawaf(double cx) {
      final KaabaTop kt = KaabaTop(P(cx, 100), 22);
      return kt.draw() +
          arcArrow(kt.c, 44, 20, 160) +
          arcArrow(kt.c, 44, 200, 340);
    }

    add(
      'topics/menstruation.svg',
      'During menstruation or postpartum bleeding: all other rites (e.g. '
          'Arafah) are done (correct), tawaf waits until purity (incorrect '
          'until then).',
      panels(rites(6), tawaf(239)),
    );
  }
  // Purification, then tawaf.
  {
    final StringBuffer b = StringBuffer(ground());
    for (int i = 0; i < 5; i++) {
      final P d = P(60 + (i % 3) * 18.0, 30 + (i ~/ 3) * 18.0 + (i % 2) * 6);
      b.write(
        path(
          'M${d + const P(0, -9)}Q${d + const P(7, 1)} ${d + const P(0, 6)}'
          'Q${d + const P(-7, 1)} ${d + const P(0, -9)}Z',
          fill: water,
          stroke: ink,
          sw: 1.2,
        ),
      );
    }
    b.write(woman(const P(78, 160), k: 1.2));
    b.write(badge(const P(40, 150), 1));
    b.write(arrow([const P(124, 100), const P(186, 100)], head: 8));
    b.write(kaabaFront(206, 82, 52));
    b.write(badge(const P(232, 150), 2));
    add(
      'topics/purification.svg',
      'When the bleeding stops: (1) bathe (ghusl), (2) then perform the '
          'tawaf.',
      b.toString(),
    );
  }
  // Delayed or incomplete rituals.
  add(
    'topics/delayed_rituals.svg',
    'Waiting: a clock between the Kaaba and Arafah, the Umrah tawaf '
        'delayed by menstruation.',
    ground() +
        kaabaFront(40, 96, 46) +
        _clock(const P(160, 80), r: 20) +
        dashed(const P(104, 120), const P(214, 120), c: goldText) +
        hill(200, 300, 160, 104),
  );
  // Mahram.
  add(
    'topics/mahram.svg',
    'A woman travelling with a mahram (a male relative).',
    ground() +
        path('M0 150 L320 150', stroke: stone, sw: 3) +
        man(const P(140, 160), k: 1.5, pose: Pose.walk) +
        woman(const P(186, 160), k: 1.4, pose: Pose.walk) +
        arrow([const P(230, 120), const P(290, 120)], head: 8),
  );
  // Wheelchair users and pilgrims with disabilities.
  {
    final KaabaTop kt = KaabaTop(const P(110, 92), 26);
    add(
      'topics/wheelchair.svg',
      'Tawaf and sa\'i in a wheelchair are valid: a wheelchair on the tawaf '
          'path, counter-clockwise.',
      kt.draw() +
          arcArrow(kt.c, 58, 20, 160) +
          arcArrow(kt.c, 58, 200, 340) +
          _wheelchair(const P(250, 160), k: 1.4) +
          tick(const P(292, 28), r: 16),
    );
  }
  // Elderly pilgrims.
  {
    final String stick = line(const P(150, 106), const P(160, 160), sw: 3);
    add(
      'topics/elderly.svg',
      'An elderly pilgrim with a walking stick, and a wheelchair: '
          'concessions for those who need them.',
      ground() +
          man(const P(140, 160), k: 1.4) +
          stick +
          _wheelchair(const P(236, 160), k: 1.3),
    );
  }
  // Illness.
  add(
    'topics/illness.svg',
    'Illness: a first-aid sign and a resting pilgrim; do each rite as far '
        'as you are able.',
    ground() +
        rect(60, 130, 140, 14, fill: white, stroke: ink, sw: 1.8, rx: 4) +
        rect(60, 120, 30, 12, fill: greenFill, stroke: ink, sw: 1.4, rx: 4) +
        head(const P(80, 112), 1.4) +
        path('M90 128 L190 128', stroke: white, sw: 1) +
        line(const P(64, 144), const P(64, 158), sw: 3) +
        line(const P(196, 144), const P(196, 158), sw: 3) +
        _crescentAid(const P(252, 84)),
  );
  // Forgetting or missing a ritual.
  {
    final StringBuffer b = StringBuffer(ground());
    b.write(rect(90, 22, 140, 130, fill: white, stroke: ink, sw: 2, rx: 8));
    for (int i = 0; i < 4; i++) {
      final double y = 46 + i * 28.0;
      if (i == 2) {
        b.write(
          rect(104, y - 8, 16, 16, fill: redFill, stroke: red, sw: 2, rx: 3),
        );
      } else {
        b.write(tick(P(112, y), r: 8));
      }
      b.write(line(P(132, y), P(212, y), c: stone, sw: 6));
    }
    b.write(_clock(const P(264, 120), r: 18));
    add(
      'topics/forgot_ritual.svg',
      'A checklist with one rite not done: what to do depends on whether it '
          'is a pillar, an obligation or a sunnah.',
      b.toString(),
    );
  }
  // Interrupted tawaf or sa'i.
  {
    final KaabaTop kt = KaabaTop(const P(140, 92), 28);
    final StringBuffer b = StringBuffer();
    b.write(kt.draw());
    b.write(arcArrow(kt.c, 60, 10, 150));
    b.write(arcArrow(kt.c, 60, 200, 340));
    b.write(
      rect(
        polar(kt.c, 60, 175).x - 6,
        polar(kt.c, 60, 175).y - 9,
        4,
        18,
        fill: goldText,
      ),
    );
    b.write(
      rect(
        polar(kt.c, 60, 175).x + 2,
        polar(kt.c, 60, 175).y - 9,
        4,
        18,
        fill: goldText,
      ),
    );
    b.write(badge(polar(kt.c, 78, 175), 1));
    b.write(badge(polar(kt.c, 78, 210), 2));
    add(
      'topics/interrupted.svg',
      'Interrupted tawaf: (1) a pause for prayer or rest, (2) continue from '
          'where you stopped.',
      b.toString(),
    );
  }
  // Missing Arafah.
  add(
    'topics/missed_arafah.svg',
    'Arafah at dawn on the 10th: one who arrives after dawn has missed '
        'the Hajj.',
    path('M0 0 L320 0 L320 160 L0 160Z', fill: '#E9EEF2', stroke: null) +
        ground() +
        hill(60, 260, 160, 80) +
        sun(const P(270, 150), 14) +
        _clock(const P(60, 50), r: 18) +
        _notAllowed(),
  );
  // Ihsar: prevented from completing.
  add(
    'topics/ihsar.svg',
    'Prevented (ihsar): (1) the way is blocked, (2) slaughter a hady, '
        '(3) shave or shorten and leave ihram.',
    ground() +
        _barrier(const P(66, 110), k: 1) +
        badge(const P(66, 158), 1) +
        sheep(const P(170, 130), 1.6) +
        badge(const P(170, 158), 2) +
        scissors(const P(262, 110), k: 1.6) +
        badge(const P(262, 158), 3),
  );
  // Emergency.
  add(
    'topics/emergency.svg',
    'Emergency: first aid and a phone call; protect life and health first.',
    ground() +
        _crescentAid(const P(110, 90), r: 34) +
        _phone(const P(220, 92), k: 2.2),
  );
}
