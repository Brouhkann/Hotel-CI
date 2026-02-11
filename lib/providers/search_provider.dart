import 'package:flutter_riverpod/flutter_riverpod.dart';

final selectedCityProvider = StateProvider<String?>((ref) => null);
final searchQueryProvider = StateProvider<String>((ref) => '');
final maxPriceProvider = StateProvider<int?>((ref) => null);
final selectedAmenitiesProvider = StateProvider<List<String>>((ref) => []);
