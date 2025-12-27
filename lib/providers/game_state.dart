import 'package:flutter_riverpod/flutter_riverpod.dart';

final bitsProvider = StateProvider<int>((ref) => 80);
final healthProvider = StateProvider<int>((ref) => 100);
final waveProvider = StateProvider<int>((ref) => 1);
final totalWavesProvider = StateProvider<int>((ref) => 1);
