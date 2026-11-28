import 'package:una_scaffolding/demo/data.dart';

/// The paths of the demo's pages.
abstract final class Paths {
  static const trips = '/trips';
  static const explore = '/explore';
  static const journal = '/journal';
  static const profile = '/profile';
  static const settings = '/profile/settings';

  /// The first page of each destination, in the order of the bottom bar.
  static const destinations = [trips, explore, journal, profile];

  static String trip(Trip trip) => '$trips/${slugOf(trip.place)}';
  static String day(Trip trip, int day) => '${Paths.trip(trip)}/days/$day';
  static String place(Place place) => '$explore/${slugOf(place.name)}';
  static String photo(int index) => '$journal/photos/${index + 1}';
}
