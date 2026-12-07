import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lee_con_leo/activities/letters/trace_path.dart';
import 'package:lee_con_leo/core/content/models/writing_lines.dart';

void main() {
  const lower = [
    [Point(40.0, WritingLines.middle), Point(40.0, WritingLines.baseline)],
  ];
  const upper = [
    [Point(40.0, WritingLines.top), Point(40.0, WritingLines.baseline)],
  ];

  double height(TracePath path) {
    final ys = path.strokes.expand((s) => s).map((p) => p.y);
    return ys.reduce(max) - ys.reduce(min);
  }

  test('upper and lower case share the writing lines, so lower case looks smaller', () {
    final small = TracePath.fit(lower, width: 400, height: 600);
    final big = TracePath.fit(upper, width: 400, height: 600);

    expect(small.baseline, big.baseline);
    expect(small.middle, big.middle);
    expect(small.top, big.top);
    expect(height(small), lessThan(height(big) * 0.6));
    expect(small.strokes.first.first.y, closeTo(small.middle, 0.5));
    expect(small.strokes.first.last.y, closeTo(small.baseline, 0.5));
  });

  test('a mark above the top line still fits on the canvas', () {
    final tilde = TracePath.fit(
      [
        ...upper,
        [const Point(30.0, 2.0), const Point(50.0, 2.0)],
      ],
      width: 400,
      height: 600,
    );

    expect(tilde.strokes.last.first.y, greaterThan(0));
    expect(tilde.top, greaterThan(tilde.strokes.last.first.y));
  });
}
