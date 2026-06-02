import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/mock_routes.dart';
import '../domain/route_models.dart';

class RouteController extends ChangeNotifier {
  static const _onboardingKey = 'routte.onboarding.complete';
  static const _locationKey = 'routte.location';
  static const _interestsKey = 'routte.interests';
  static const _moodKey = 'routte.mood';
  static const _savedRouteIdsKey = 'routte.savedRouteIds';

  bool _hasCompletedOnboarding = false;
  String _lastLocation = 'Lampang, Thailand';
  List<String> _interests = const [];
  String? _mood;
  TransportMode _transport = TransportMode.walk;
  Daypart _daypart = _autoDaypart();
  GeneratedRoute? _currentRoute;
  final List<RouteStop> _pickedStops = [];
  final List<GeneratedRoute> _savedRoutes = [];

  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  String get lastLocation => _lastLocation;
  List<String> get interests => List.unmodifiable(_interests);
  String? get mood => _mood;
  TransportMode get transport => _transport;
  Daypart get daypart => _daypart;
  GeneratedRoute get currentRoute => _currentRoute ?? routeForLocation(_lastLocation);
  List<RouteStop> get pickedStops => List.unmodifiable(_pickedStops);
  List<GeneratedRoute> get savedRoutes => List.unmodifiable(_savedRoutes);

  String get city => _lastLocation.split(',').first.trim();

  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    _hasCompletedOnboarding = prefs.getBool(_onboardingKey) ?? false;
    _lastLocation = prefs.getString(_locationKey) ?? _lastLocation;
    _mood = prefs.getString(_moodKey);

    final interests = prefs.getString(_interestsKey);
    if (interests != null) {
      final decoded = jsonDecode(interests);
      if (decoded is List) _interests = decoded.cast<String>();
    }

    final savedIds = prefs.getStringList(_savedRouteIdsKey) ?? const [];
    _savedRoutes
      ..clear()
      ..addAll(allRoutes.where((route) => savedIds.contains(route.id)));

    _currentRoute = routeForLocation(_lastLocation);
  }

  Future<void> completeOnboarding({
    required List<String> interests,
    required String? mood,
  }) async {
    _hasCompletedOnboarding = true;
    _interests = interests;
    _mood = mood;
    await _persistProfile();
    notifyListeners();
  }

  Future<void> skipOnboarding() async {
    _hasCompletedOnboarding = true;
    await _persistProfile();
    notifyListeners();
  }

  Future<void> setLocation(String location) async {
    _lastLocation = location;
    _currentRoute = routeForLocation(location);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_locationKey, location);
    notifyListeners();
  }

  void setTransport(TransportMode value) {
    _transport = value;
    _currentRoute = currentRoute.copyWith(transport: value);
    notifyListeners();
  }

  void setDaypart(Daypart value) {
    _daypart = value;
    _currentRoute = currentRoute.copyWith(daypart: value);
    notifyListeners();
  }

  void createRoute() {
    final base = routeForLocation(_lastLocation);
    final picked = _pickedStops.isEmpty
        ? base.stops
        : [
            ...base.stops.take(2),
            ..._pickedStops.take(3),
            if (base.stops.isNotEmpty) base.stops.last,
          ];
    _currentRoute = base.copyWith(
      stops: _dedupeStops(picked),
      transport: _transport,
      daypart: _daypart,
    );
    notifyListeners();
  }

  void replaceStop(String stopId, RouteStop newStop) {
    final route = currentRoute;
    _currentRoute = route.copyWith(
      stops: route.stops
          .map(
            (stop) => stop.id == stopId
                ? newStop.copyWith(id: stop.id, time: stop.time)
                : stop,
          )
          .toList(),
    );
    notifyListeners();
  }

  void removeStop(String stopId) {
    final route = currentRoute;
    if (route.stops.length <= 2) return;
    _currentRoute = route.copyWith(
      stops: route.stops.where((stop) => stop.id != stopId).toList(),
    );
    notifyListeners();
  }

  void togglePickedStop(RouteStop stop) {
    final index = _pickedStops.indexWhere((item) => item.id == stop.id);
    if (index >= 0) {
      _pickedStops.removeAt(index);
    } else {
      _pickedStops.add(stop);
    }
    notifyListeners();
  }

  bool isPicked(String id) => _pickedStops.any((stop) => stop.id == id);

  Future<void> saveCurrentRoute() async {
    final route = currentRoute;
    _savedRoutes.removeWhere((item) => item.id == route.id);
    _savedRoutes.insert(0, route);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _savedRouteIdsKey,
      _savedRoutes.map((route) => route.id).toList(),
    );
    notifyListeners();
  }

  Future<void> removeSavedRoute(String id) async {
    _savedRoutes.removeWhere((route) => route.id == id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _savedRouteIdsKey,
      _savedRoutes.map((route) => route.id).toList(),
    );
    notifyListeners();
  }

  GeneratedRoute routeForLocation(String location) {
    final city = location.split(',').first.trim().toLowerCase();
    return allRoutes.firstWhere(
      (route) => route.city.toLowerCase() == city,
      orElse: () => allRoutes.first,
    );
  }

  List<RouteStop> exploreForCity() {
    final cityName = city.toLowerCase();
    final cityItems = explorePois()
        .where((poi) => poi.city?.toLowerCase() == cityName)
        .toList();
    return cityItems.isEmpty ? explorePois() : cityItems;
  }

  Future<void> _persistProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, _hasCompletedOnboarding);
    await prefs.setString(_locationKey, _lastLocation);
    await prefs.setString(_interestsKey, jsonEncode(_interests));
    if (_mood == null) {
      await prefs.remove(_moodKey);
    } else {
      await prefs.setString(_moodKey, _mood!);
    }
  }

  static Daypart _autoDaypart() {
    final hour = DateTime.now().hour;
    if (hour < 11) return Daypart.morning;
    if (hour < 16) return Daypart.afternoon;
    if (hour < 19) return Daypart.evening;
    return Daypart.night;
  }

  static List<RouteStop> _dedupeStops(List<RouteStop> stops) {
    final ids = <String>{};
    return [
      for (final stop in stops)
        if (ids.add(stop.id)) stop,
    ];
  }
}
