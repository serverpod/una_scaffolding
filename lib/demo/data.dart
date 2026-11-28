// The demo screen's content: a fictional trip planner. Every place name is
// real geography, every trip, person and line of text is made up.

/// The photographs, in `assets/images/` (credited in its README).
abstract final class Photos {
  static const lake = 'assets/images/photo_alpine_lake.jpg';
  static const meadow = 'assets/images/story_mountain_meadow.jpg';
  static const summit = 'assets/images/photo_summit_stage.jpg';

  static const all = [lake, meadow, summit];
}

/// A row in the list of trips.
typedef Trip = ({String place, String when, String who, int nights});

const upcomingTrips = <Trip>[
  (
    place: 'Lofoten',
    when: 'Jan 12 – 19',
    who: 'With Ingrid and Tomas',
    nights: 7,
  ),
  (place: 'Dolomites', when: 'Feb 3 – 8', who: 'Just you', nights: 5),
  (
    place: 'Madeira',
    when: 'Mar 21 – 28',
    who: 'With the running club',
    nights: 7,
  ),
  (place: 'Kyoto', when: 'Apr 2 – 12', who: 'With Mei', nights: 10),
  (place: 'Picos de Europa', when: 'May 9 – 13', who: 'With Rafael', nights: 4),
  (place: 'Isle of Skye', when: 'Jun 14 – 20', who: 'With family', nights: 6),
  (place: 'Tatra Mountains', when: 'Jul 5 – 9', who: 'Just you', nights: 4),
  (place: 'Faroe Islands', when: 'Aug 1 – 8', who: 'With Freya', nights: 7),
];

const pastTrips = <Trip>[
  (place: 'Sarek', when: 'Sep 2026', who: 'With Ingrid', nights: 9),
  (place: 'Cinque Terre', when: 'Jun 2026', who: 'With Claire', nights: 5),
  (place: 'Snowdonia', when: 'Apr 2026', who: 'Just you', nights: 3),
  (
    place: 'Jotunheimen',
    when: 'Aug 2025',
    who: 'With Omar and Julian',
    nights: 6,
  ),
  (place: 'Julian Alps', when: 'Jul 2025', who: 'With Mei', nights: 5),
  (place: 'Connemara', when: 'May 2025', who: 'With family', nights: 4),
  (place: 'Abisko', when: 'Mar 2025', who: 'Just you', nights: 4),
  (
    place: 'Cairngorms',
    when: 'Jan 2025',
    who: 'With the running club',
    nights: 3,
  ),
  (place: 'Pyrenees', when: 'Sep 2024', who: 'With Rafael', nights: 8),
  (place: 'Vercors', when: 'Jun 2024', who: 'With Claire', nights: 4),
  (place: 'Hardangervidda', when: 'Aug 2023', who: 'With Freya', nights: 7),
  (place: 'Lake District', when: 'May 2023', who: 'Just you', nights: 3),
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

/// The tab bar's destinations, by label.
const destinationLabels = ['Trips', 'Explore', 'Saved', 'Profile'];
