enum ExploreCategory { places, food, activities }

enum TransportMode { walk, motorbike, car }

enum Daypart { morning, afternoon, evening, night }

class RouteStop {
  const RouteStop({
    required this.id,
    required this.name,
    required this.time,
    required this.category,
    required this.mood,
    required this.distance,
    required this.rating,
    required this.reviews,
    required this.description,
    required this.highlights,
    required this.openingHours,
    required this.crowdLevel,
    required this.imageQuery,
    this.city,
    this.exploreCategory,
    this.dwellMinutes,
  });

  final String id;
  final String name;
  final String time;
  final String category;
  final String mood;
  final String distance;
  final double rating;
  final int reviews;
  final String description;
  final List<String> highlights;
  final String openingHours;
  final String crowdLevel;
  final String imageQuery;
  final String? city;
  final ExploreCategory? exploreCategory;
  final int? dwellMinutes;

  RouteStop copyWith({
    String? id,
    String? time,
    String? city,
    ExploreCategory? exploreCategory,
  }) {
    return RouteStop(
      id: id ?? this.id,
      name: name,
      time: time ?? this.time,
      category: category,
      mood: mood,
      distance: distance,
      rating: rating,
      reviews: reviews,
      description: description,
      highlights: highlights,
      openingHours: openingHours,
      crowdLevel: crowdLevel,
      imageQuery: imageQuery,
      city: city ?? this.city,
      exploreCategory: exploreCategory ?? this.exploreCategory,
      dwellMinutes: dwellMinutes,
    );
  }
}

class GeneratedRoute {
  const GeneratedRoute({
    required this.id,
    required this.name,
    required this.concept,
    required this.city,
    required this.date,
    required this.stops,
    required this.totalDistance,
    required this.momentOfDay,
    this.transport = TransportMode.walk,
    this.daypart = Daypart.morning,
    this.openingLine,
    this.persona,
  });

  final String id;
  final String name;
  final String concept;
  final String city;
  final String date;
  final List<RouteStop> stops;
  final String totalDistance;
  final String momentOfDay;
  final TransportMode transport;
  final Daypart daypart;
  final String? openingLine;
  final String? persona;

  int get totalDwellMinutes {
    return stops.fold<int>(0, (sum, stop) => sum + (stop.dwellMinutes ?? 45));
  }

  GeneratedRoute copyWith({
    List<RouteStop>? stops,
    TransportMode? transport,
    Daypart? daypart,
  }) {
    return GeneratedRoute(
      id: id,
      name: name,
      concept: concept,
      city: city,
      date: date,
      stops: stops ?? this.stops,
      totalDistance: totalDistance,
      momentOfDay: momentOfDay,
      transport: transport ?? this.transport,
      daypart: daypart ?? this.daypart,
      openingLine: openingLine,
      persona: persona,
    );
  }
}
