/// Builds many levels and reports every one that fails, with the seed, size
/// and depth that repeat it. The main menu builds levels as big as the
/// terminal behind itself; the game's own are 100x80.
///
/// Usage: check_levels <first seed> <seeds>
library;

import 'dart:io';

import 'package:hauberk/src/content.dart';
import 'package:hauberk/src/engine.dart';
import 'package:piecemeal/piecemeal.dart';

/// The game's levels, then terminals from the smallest the menu accepts, and
/// the 100x30 of the preview recording.
const _sizes = [
  (100, 80),
  (100, 80),
  (80, 40),
  (81, 41),
  (100, 40),
  (132, 43),
  (200, 60),
  (100, 30),
];

void main(List<String> arguments) {
  var first = int.parse(arguments[0]);
  var seeds = int.parse(arguments[1]);
  var content = createContent();
  var built = <String, int>{};
  var failed = <String, int>{};
  var places = <String, int>{};

  for (var seed = first; seed < first + seeds; seed++) {
    for (var i = 0; i < _sizes.length; i++) {
      var (width, height) = _sizes[i];
      var size = '${width}x$height';
      rng.setSeed(seed * _sizes.length + i);
      var depth = rng.inclusive(1, Stage.maxDepth);
      built.update(size, (n) => n + 1, ifAbsent: () => 1);
      try {
        var game = Game(
          content,
          depth,
          content.createHero('Test'),
          width: width,
          height: height,
        );
        for (var _ in game.generate()) {}
      } catch (error, stack) {
        failed.update(size, (n) => n + 1, ifAbsent: () => 1);
        var frame = stack
            .toString()
            .split('\n')
            .firstWhere((line) => line.contains('package:hauberk/'));
        var place = '${error.runtimeType} ${frame.replaceFirst(RegExp(r'^#\d+\s+'), '')}';
        var count = places.update(place, (n) => n + 1, ifAbsent: () => 1);
        if (count <= 3) print('FAIL $size depth $depth seed $seed: $place');
      }
    }
  }

  for (var MapEntry(key: size, value: count) in built.entries) {
    print('$size: $count levels, ${failed[size] ?? 0} failed');
  }
  places.forEach((place, count) => print('$count x $place'));
  exit(places.isEmpty ? 0 : 1);
}
