import '../../features/routes/domain/route_models.dart';

class AssetResolver {
  static const heroHome = 'assets/images/hero-home-new.webp';
  static const topoPattern = 'assets/images/topo-pattern.webp';

  static String forStop(RouteStop stop) {
    final query = stop.imageQuery.toLowerCase();
    final category = stop.category.toLowerCase();

    if (query.contains('elephant')) return 'assets/images/act-elephant.webp';
    if (query.contains('cooking')) return 'assets/images/act-cooking.webp';
    if (query.contains('zipline')) return 'assets/images/act-zipline.webp';
    if (query.contains('kayak')) return 'assets/images/act-kayak.webp';
    if (query.contains('rafting')) return 'assets/images/act-rafting.webp';
    if (query.contains('ceramic')) return 'assets/images/act-ceramic.webp';
    if (query.contains('wellness')) return 'assets/images/act-wellness.webp';
    if (query.contains('trekking')) return 'assets/images/act-trekking.webp';
    if (category.contains('coffee')) return 'assets/images/stop-coffee.webp';
    if (category.contains('food')) return 'assets/images/stop-food.webp';
    if (category.contains('temple')) return 'assets/images/stop-temple.webp';
    if (category.contains('market')) return 'assets/images/stop-market.webp';
    if (category.contains('heritage')) return 'assets/images/stop-heritage.webp';
    if (category.contains('art')) return 'assets/images/stop-art.webp';
    if (category.contains('viewpoint')) return 'assets/images/stop-viewpoint.webp';
    if (category.contains('nature')) return 'assets/images/stop-culture.webp';
    return 'assets/images/stop-culture.webp';
  }
}
