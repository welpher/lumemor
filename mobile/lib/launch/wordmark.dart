import 'package:material_ui/material_ui.dart';

/// The lumemor wordmark, as the same vector the web shell draws.
///
/// Source: `web/static/brand/wordmark.svg` -- one path in a
/// `25 -753 4086 803` viewBox. It ships as path data rather than an image
/// asset because the launch state draws it inside an animated subtree and
/// the vector stays crisp at every density; `test/launch_test.dart` pins the
/// data against the SVG file, so the two cannot drift.
class LumemorWordmark extends StatelessWidget {
  const LumemorWordmark({super.key, this.color});

  /// The ink; the theme's text role by default.
  final Color? color;

  /// The vector's own viewBox (the path's coordinate space).
  static const Rect viewBox = Rect.fromLTWH(25, -753, 4086, 803);

  /// The path data, verbatim from the SVG.
  static const String path =
      'M232.00 10.00Q149.00 10.00 107.00 -37.50Q65.00 -85.00 65.00 -177.00V-650.00'
      'Q65.00 -681.00 81.00 -697.00Q97.00 -713.00 127.00 -713.00Q157.00 -713.00 173.50 -697.00'
      'Q190.00 -681.00 190.00 -650.00V-183.00Q190.00 -137.00 209.50 -115.00'
      'Q229.00 -93.00 265.00 -93.00Q273.00 -93.00 280.00 -93.50Q287.00 -94.00 294.00 -95.00'
      'Q308.00 -97.00 313.00 -87.50Q318.00 -78.00 318.00 -49.00Q318.00 -24.00 308.00 -10.00'
      'Q298.00 4.00 275.00 7.00Q265.00 8.00 254.00 9.00Q243.00 10.00 232.00 10.00ZM546.00 10.00'
      'Q485.00 10.00 445.00 -12.50Q405.00 -35.00 385.50 -80.00Q366.00 -125.00 366.00 -192.00'
      'V-434.00Q366.00 -466.00 382.00 -481.50Q398.00 -497.00 428.00 -497.00'
      'Q458.00 -497.00 474.50 -481.50Q491.00 -466.00 491.00 -434.00V-190.00'
      'Q491.00 -138.00 512.00 -113.00Q533.00 -88.00 579.00 -88.00Q629.00 -88.00 661.00 -122.50'
      'Q693.00 -157.00 693.00 -214.00V-434.00Q693.00 -466.00 709.00 -481.50'
      'Q725.00 -497.00 755.00 -497.00Q785.00 -497.00 801.50 -481.50Q818.00 -466.00 818.00 -434.00'
      'V-56.00Q818.00 8.00 757.00 8.00Q728.00 8.00 712.00 -8.50Q696.00 -25.00 696.00 -56.00V-132.00'
      'L710.00 -102.00Q689.00 -48.00 646.50 -19.00Q604.00 10.00 546.00 10.00ZM997.00 8.00'
      'Q967.00 8.00 951.00 -8.50Q935.00 -25.00 935.00 -56.00V-434.00Q935.00 -465.00 951.00 -481.00'
      'Q967.00 -497.00 996.00 -497.00Q1025.00 -497.00 1041.00 -481.00'
      'Q1057.00 -465.00 1057.00 -434.00V-361.00L1046.00 -391.00Q1066.00 -441.00 1108.00 -470.00'
      'Q1150.00 -499.00 1208.00 -499.00Q1267.00 -499.00 1305.00 -471.00'
      'Q1343.00 -443.00 1358.00 -385.00H1344.00Q1364.00 -438.00 1410.00 -468.50'
      'Q1456.00 -499.00 1516.00 -499.00Q1572.00 -499.00 1608.50 -477.00'
      'Q1645.00 -455.00 1663.00 -410.50Q1681.00 -366.00 1681.00 -298.00V-56.00'
      'Q1681.00 -25.00 1664.50 -8.50Q1648.00 8.00 1618.00 8.00Q1588.00 8.00 1572.00 -8.50'
      'Q1556.00 -25.00 1556.00 -56.00V-293.00Q1556.00 -349.00 1537.50 -375.00'
      'Q1519.00 -401.00 1475.00 -401.00Q1426.00 -401.00 1398.00 -366.50'
      'Q1370.00 -332.00 1370.00 -271.00V-56.00Q1370.00 -25.00 1354.00 -8.50'
      'Q1338.00 8.00 1308.00 8.00Q1278.00 8.00 1261.50 -8.50Q1245.00 -25.00 1245.00 -56.00V-293.00'
      'Q1245.00 -349.00 1226.50 -375.00Q1208.00 -401.00 1165.00 -401.00'
      'Q1116.00 -401.00 1088.00 -366.50Q1060.00 -332.00 1060.00 -271.00V-56.00'
      'Q1060.00 8.00 997.00 8.00ZM2036.00 10.00Q1953.00 10.00 1893.00 -21.00'
      'Q1833.00 -52.00 1800.50 -109.00Q1768.00 -166.00 1768.00 -244.00'
      'Q1768.00 -320.00 1799.50 -377.00Q1831.00 -434.00 1886.50 -466.50'
      'Q1942.00 -499.00 2013.00 -499.00Q2065.00 -499.00 2106.50 -482.00'
      'Q2148.00 -465.00 2177.50 -433.00Q2207.00 -401.00 2222.50 -355.50'
      'Q2238.00 -310.00 2238.00 -253.00Q2238.00 -235.00 2225.50 -225.50'
      'Q2213.00 -216.00 2190.00 -216.00H1869.00V-288.00H2150.00L2134.00 -273.00'
      'Q2134.00 -319.00 2120.50 -350.00Q2107.00 -381.00 2081.50 -397.50'
      'Q2056.00 -414.00 2018.00 -414.00Q1976.00 -414.00 1946.50 -394.50'
      'Q1917.00 -375.00 1901.50 -339.50Q1886.00 -304.00 1886.00 -255.00V-248.00'
      'Q1886.00 -166.00 1924.50 -125.50Q1963.00 -85.00 2038.00 -85.00Q2064.00 -85.00 2096.50 -91.50'
      'Q2129.00 -98.00 2158.00 -114.00Q2179.00 -126.00 2195.00 -124.50'
      'Q2211.00 -123.00 2220.50 -113.00Q2230.00 -103.00 2232.00 -88.50'
      'Q2234.00 -74.00 2226.50 -59.00Q2219.00 -44.00 2201.00 -33.00Q2166.00 -11.00 2120.50 -0.50'
      'Q2075.00 10.00 2036.00 10.00ZM2386.00 8.00Q2356.00 8.00 2340.00 -8.50'
      'Q2324.00 -25.00 2324.00 -56.00V-434.00Q2324.00 -465.00 2340.00 -481.00'
      'Q2356.00 -497.00 2385.00 -497.00Q2414.00 -497.00 2430.00 -481.00'
      'Q2446.00 -465.00 2446.00 -434.00V-361.00L2435.00 -391.00Q2455.00 -441.00 2497.00 -470.00'
      'Q2539.00 -499.00 2597.00 -499.00Q2656.00 -499.00 2694.00 -471.00'
      'Q2732.00 -443.00 2747.00 -385.00H2733.00Q2753.00 -438.00 2799.00 -468.50'
      'Q2845.00 -499.00 2905.00 -499.00Q2961.00 -499.00 2997.50 -477.00'
      'Q3034.00 -455.00 3052.00 -410.50Q3070.00 -366.00 3070.00 -298.00V-56.00'
      'Q3070.00 -25.00 3053.50 -8.50Q3037.00 8.00 3007.00 8.00Q2977.00 8.00 2961.00 -8.50'
      'Q2945.00 -25.00 2945.00 -56.00V-293.00Q2945.00 -349.00 2926.50 -375.00'
      'Q2908.00 -401.00 2864.00 -401.00Q2815.00 -401.00 2787.00 -366.50'
      'Q2759.00 -332.00 2759.00 -271.00V-56.00Q2759.00 -25.00 2743.00 -8.50'
      'Q2727.00 8.00 2697.00 8.00Q2667.00 8.00 2650.50 -8.50Q2634.00 -25.00 2634.00 -56.00V-293.00'
      'Q2634.00 -349.00 2615.50 -375.00Q2597.00 -401.00 2554.00 -401.00'
      'Q2505.00 -401.00 2477.00 -366.50Q2449.00 -332.00 2449.00 -271.00V-56.00'
      'Q2449.00 8.00 2386.00 8.00ZM3407.00 10.00Q3331.00 10.00 3275.00 -21.00'
      'Q3219.00 -52.00 3188.00 -109.50Q3157.00 -167.00 3157.00 -245.00'
      'Q3157.00 -304.00 3174.50 -350.50Q3192.00 -397.00 3225.00 -430.50'
      'Q3258.00 -464.00 3304.00 -481.50Q3350.00 -499.00 3407.00 -499.00'
      'Q3483.00 -499.00 3539.00 -468.00Q3595.00 -437.00 3626.00 -380.00'
      'Q3657.00 -323.00 3657.00 -245.00Q3657.00 -186.00 3639.50 -139.00'
      'Q3622.00 -92.00 3589.00 -58.50Q3556.00 -25.00 3510.00 -7.50Q3464.00 10.00 3407.00 10.00Z'
      'M3407.00 -85.00Q3444.00 -85.00 3472.00 -103.00Q3500.00 -121.00 3515.50 -156.50'
      'Q3531.00 -192.00 3531.00 -245.00Q3531.00 -325.00 3497.00 -364.50'
      'Q3463.00 -404.00 3407.00 -404.00Q3370.00 -404.00 3342.00 -386.50'
      'Q3314.00 -369.00 3298.50 -333.50Q3283.00 -298.00 3283.00 -245.00'
      'Q3283.00 -166.00 3317.00 -125.50Q3351.00 -85.00 3407.00 -85.00ZM3809.00 8.00'
      'Q3778.00 8.00 3761.50 -8.50Q3745.00 -25.00 3745.00 -56.00V-434.00'
      'Q3745.00 -465.00 3761.00 -481.00Q3777.00 -497.00 3806.00 -497.00'
      'Q3835.00 -497.00 3851.00 -481.00Q3867.00 -465.00 3867.00 -434.00V-371.00H3857.00'
      'Q3871.00 -431.00 3912.00 -462.00Q3953.00 -493.00 4021.00 -499.00'
      'Q4042.00 -501.00 4054.50 -488.50Q4067.00 -476.00 4069.00 -450.00'
      'Q4071.00 -425.00 4057.50 -409.50Q4044.00 -394.00 4017.00 -391.00L3995.00 -389.00'
      'Q3934.00 -383.00 3903.00 -351.50Q3872.00 -320.00 3872.00 -263.00V-56.00'
      'Q3872.00 -25.00 3856.00 -8.50Q3840.00 8.00 3809.00 8.00Z';

  @override
  Widget build(BuildContext context) {
    final ink = color ?? Theme.of(context).colorScheme.onSurface;
    return CustomPaint(painter: _WordmarkPainter(ink), size: Size.infinite);
  }
}

/// Parses the one subset the wordmark uses: absolute M, L, H, V, Q and Z.
///
/// A general path parser is a dependency this paint cannot justify -- the
/// asset is ours and its command set is fixed, which the drift test asserts.
Path parseWordmarkPath(String data) {
  final path = Path();
  var index = 0;
  var current = Offset.zero;
  var subpathStart = Offset.zero;

  bool isNumberChar(int codeUnit) =>
      (codeUnit >= 0x30 && codeUnit <= 0x39) || // 0-9
      codeUnit == 0x2d || // -
      codeUnit == 0x2e; // .

  double readNumber() {
    while (index < data.length &&
        (data.codeUnitAt(index) == 0x20 ||
            data.codeUnitAt(index) == 0x2c ||
            data.codeUnitAt(index) == 0x0a)) {
      index++;
    }
    final begin = index;
    while (index < data.length && isNumberChar(data.codeUnitAt(index))) {
      index++;
    }
    return double.parse(data.substring(begin, index));
  }

  while (index < data.length) {
    final unit = data.codeUnitAt(index);
    // Whitespace and separators between commands.
    if (unit == 0x20 || unit == 0x2c || unit == 0x0a) {
      index++;
      continue;
    }
    final command = data[index];
    if (isNumberChar(unit)) {
      // An implicit repeat is not in the source; skip so a stray digit
      // cannot wedge the loop (the test catches the drift).
      index++;
      continue;
    }
    index++;
    switch (command) {
      case 'M':
        current = Offset(readNumber(), readNumber());
        subpathStart = current;
        path.moveTo(current.dx, current.dy);
      case 'L':
        current = Offset(readNumber(), readNumber());
        path.lineTo(current.dx, current.dy);
      case 'H':
        current = Offset(readNumber(), current.dy);
        path.lineTo(current.dx, current.dy);
      case 'V':
        current = Offset(current.dx, readNumber());
        path.lineTo(current.dx, current.dy);
      case 'Q':
        final control = Offset(readNumber(), readNumber());
        current = Offset(readNumber(), readNumber());
        path.quadraticBezierTo(control.dx, control.dy, current.dx, current.dy);
      case 'Z':
        path.close();
        current = subpathStart;
    }
  }
  return path;
}

class _WordmarkPainter extends CustomPainter {
  const _WordmarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final box = LumemorWordmark.viewBox;
    final scale = size.width / box.width;
    canvas.save();
    canvas.scale(scale);
    canvas.translate(-box.left, -box.top);
    canvas.drawPath(
      parseWordmarkPath(LumemorWordmark.path),
      Paint()..color = color,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WordmarkPainter oldDelegate) =>
      oldDelegate.color != color;
}
