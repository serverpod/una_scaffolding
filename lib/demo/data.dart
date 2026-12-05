// The demo screen's content: a fictional trip planner. Every place name is
// real geography, every trip, person and line of text is made up.

/// The photographs, in `assets/images/` (credited in its README).
abstract final class Photos {
  static const lake = 'assets/images/photo_alpine_lake.webp';
  static const meadow = 'assets/images/story_mountain_meadow.webp';
  static const summit = 'assets/images/photo_summit_stage.webp';

  static const all = [lake, meadow, summit];
}

/// A row in the list of trips.
typedef Trip = ({String place, String when, String who, int nights});

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

DateTime get _today {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// A trip starting [days] from today and lasting [nights]: "Jan 12 – 19",
/// or "Jan 28 – Feb 4" across the end of a month.
Trip _upcoming(String place, int days, int nights, String who) {
  final start = _today.add(Duration(days: days));
  final end = start.add(Duration(days: nights));
  final from = '${_months[start.month - 1]} ${start.day}';
  final to = end.month == start.month
      ? '${end.day}'
      : '${_months[end.month - 1]} ${end.day}';
  return (place: place, when: '$from – $to', who: who, nights: nights);
}

/// A trip [months] before this month: "Sep 2026".
Trip _past(String place, int months, int nights, String who) {
  final month = DateTime(_today.year, _today.month - months);
  return (
    place: place,
    when: '${_months[month.month - 1]} ${month.year}',
    who: who,
    nights: nights,
  );
}

/// The trips coming up, counted from today.
final upcomingTrips = <Trip>[
  _upcoming('Lofoten', 42, 7, 'With Ingrid and Tomas'),
  _upcoming('Dolomites', 64, 5, 'Just you'),
  _upcoming('Madeira', 110, 7, 'With the running club'),
  _upcoming('Kyoto', 122, 10, 'With Mei'),
  _upcoming('Picos de Europa', 159, 4, 'With Rafael'),
  _upcoming('Isle of Skye', 195, 6, 'With family'),
  _upcoming('Tatra Mountains', 216, 4, 'Just you'),
  _upcoming('Faroe Islands', 243, 7, 'With Freya'),
];

/// The trips behind you, counted back from this month.
final pastTrips = <Trip>[
  _past('Sarek', 3, 9, 'With Ingrid'),
  _past('Cinque Terre', 6, 5, 'With Claire'),
  _past('Snowdonia', 8, 3, 'Just you'),
  _past('Jotunheimen', 16, 6, 'With Omar and Julian'),
  _past('Julian Alps', 17, 5, 'With Mei'),
  _past('Connemara', 19, 4, 'With family'),
  _past('Abisko', 21, 4, 'Just you'),
  _past('Cairngorms', 23, 3, 'With the running club'),
  _past('Pyrenees', 27, 8, 'With Rafael'),
  _past('Vercors', 30, 4, 'With Claire'),
  _past('Hardangervidda', 40, 7, 'With Freya'),
  _past('Lake District', 43, 3, 'Just you'),
];

/// A card in the grid of places.
typedef Place = ({String name, String region, String photo});

const places = <Place>[
  (name: 'Reine', region: 'Lofoten, Norway', photo: Photos.lake),
  (name: 'Seceda', region: 'Dolomites, Italy', photo: Photos.meadow),
  (
    name: 'Summit Stage',
    region: 'Film evening · Chamonix',
    photo: Photos.summit,
  ),
  (name: 'Quiraing', region: 'Skye, Scotland', photo: Photos.meadow),
  (name: 'Lago di Braies', region: 'Dolomites, Italy', photo: Photos.lake),
  (
    name: 'Trail Talks',
    region: 'Speakers night · Bergen',
    photo: Photos.summit,
  ),
  (name: 'Kungsleden', region: 'Lapland, Sweden', photo: Photos.meadow),
  (name: 'Lac Blanc', region: 'Chamonix, France', photo: Photos.lake),
  (
    name: 'Expedition Night',
    region: 'Slideshows · Innsbruck',
    photo: Photos.summit,
  ),
  (name: 'Besseggen', region: 'Jotunheimen, Norway', photo: Photos.lake),
  (name: 'Fairy Pools', region: 'Skye, Scotland', photo: Photos.meadow),
  (name: 'Ridge Festival', region: 'Main stage · Kendal', photo: Photos.summit),
  (name: 'Seealpsee', region: 'Appenzell, Switzerland', photo: Photos.lake),
  (name: 'Alpe di Siusi', region: 'Dolomites, Italy', photo: Photos.meadow),
  (name: 'Lake Bohinj', region: 'Julian Alps, Slovenia', photo: Photos.lake),
  (name: 'Hut to Hut', region: 'Film premiere · Zermatt', photo: Photos.summit),
];

/// The article: a fictional trip report, in paragraphs.
abstract final class Article {
  static const title = 'Three days on the high road';
  static const byline = 'Written by Ingrid Solberg · 6 min read';
  static const lead =
      'We set out from the last village with full packs, a map folded to '
      'the one valley we meant to cross, and a forecast that promised '
      'nothing in particular.';

  static const paragraphs = [
    'The first morning was all climbing. The path left the birches behind '
        'within the hour and then followed the stream up through boulder '
        'fields, every cairn a little further apart than the one before. By '
        'noon the valley floor had shrunk to a green thread far below us.',
    'We ate on a slab of granite warmed by the sun, sharing the last of the '
        'bread and arguing pleasantly about which of the three passes on the '
        'map we were actually looking at. None of us was right.',
    'The hut appeared in the late afternoon, a red box with a turf roof '
        'sitting on a shelf above the lake. Someone had left the stove laid '
        'and a note in the logbook thanking whoever came next.',
    'That evening the wind came round to the north and the lake turned the '
        'colour of slate. We sat with our backs to the wall of the hut and '
        'watched the light leave the ridge one peak at a time.',
    'The second day began in cloud. We walked by compass for two hours, '
        'counting paces between the cairns and calling out each one as it '
        'loomed out of the grey, until the mist thinned all at once and the '
        'whole of the high plateau lay open in front of us.',
    'There is a particular quiet up there. No trees to hold the wind, no '
        'water loud enough to hear, just the scrape of boots on stone and, '
        'now and then, a ptarmigan clattering off in a panic.',
    'We crossed three snowfields before lunch, each one firmer than the '
        'last, and stopped at the far edge of the plateau where the ground '
        'falls away into the next valley. From there we could see the road, '
        'tiny and grey, and the roof of the farm where the trail ends.',
    'The descent took longer than the map suggested, as descents always do. '
        'Knees complained. The path switched back and forth through '
        'juniper and then through birch again, and the air grew warm and '
        'smelled of earth.',
    'On the last morning we woke to rain on the roof of the farm\'s guest '
        'cabin and did not mind at all. The bus would not come until noon. '
        'We drank coffee, dried our socks on the stove and planned the next '
        'trip before this one was quite over.',
    'Looking back, it was the in-between hours we talked about most: the '
        'lunch on the warm slab, the cairns in the mist, the long blue '
        'evening by the lake. The summits were fine. The walking was the '
        'point.',
  ];

  static const quote = 'The summits were fine. The walking was the point.';
}

/// A name as it appears in a URL: `Picos de Europa` is `picos-de-europa`.
String slugOf(String name) => name
    .toLowerCase()
    .replaceAll(RegExp('[^a-z0-9]+'), '-')
    .replaceAll(RegExp(r'^-+|-+$'), '');

/// Every trip, coming up first.
final allTrips = [...upcomingTrips, ...pastTrips];

/// The trip a URL names, if there is one.
Trip? tripById(String id) {
  for (final trip in allTrips) {
    if (slugOf(trip.place) == id) return trip;
  }
  return null;
}

/// Whether [trip] is behind you.
bool isPast(Trip trip) => pastTrips.contains(trip);

/// A photograph for [trip]: the three take turns.
String photoOf(Trip trip) =>
    Photos.all[allTrips.indexOf(trip) % Photos.all.length];

/// The place a URL names, if there is one.
Place? placeById(String id) {
  for (final place in places) {
    if (slugOf(place.name) == id) return place;
  }
  return null;
}

/// Whether [place] is an evening out rather than somewhere to walk.
bool isEvent(Place place) => place.photo == Photos.summit;

/// The photographs in the journal, with their captions.
const journalPhotos = <({String photo, String caption})>[
  (photo: Photos.meadow, caption: 'Wildflowers above the lake'),
  (photo: Photos.lake, caption: 'The hut on its shelf'),
  (photo: Photos.summit, caption: 'The last evening, back in town'),
];

/// What a day of a trip holds: a line to go with its number.
String dayPlan(int day) => const [
  'Arrive, unpack, a short walk to the harbour.',
  'The long ridge: eight hours, two summits.',
  'A rest day, the ferry and the bakery.',
  'Up the valley to the hut.',
  'Over the pass in the morning light.',
  'Down to the coast, a swim if the sun holds.',
  'Pack up, the bus at noon.',
][(day - 1) % 7];

/// The person whose profile it is.
abstract final class Profile {
  static const name = 'Ingrid Solberg';
  static const initials = 'IS';
  static const handle = '@ingrid · Tromsø';
  static const stats = [('20', 'Trips'), ('112', 'Nights'), ('16', 'Places')];
  static const activity = [
    (ActivityKind.note, 'Wrote "Three days on the high road"', '2 d'),
    (ActivityKind.bookmark, 'Saved Lac Blanc', '4 d'),
    (ActivityKind.users, 'Invited Tomas to Lofoten', '1 w'),
    (ActivityKind.check, 'Finished Sarek', '2 w'),
    (ActivityKind.bookmark, 'Saved Seceda', '3 w'),
  ];
}

/// What an activity row reports; the page picks its icon.
enum ActivityKind { note, bookmark, users, check }
