import 'package:url_launcher/url_launcher.dart';

import '../../features/routes/domain/route_models.dart';

class GoogleMapsLauncher {
  static Future<bool> openStop(RouteStop stop, String city) async {
    final query = Uri.encodeComponent('${stop.name} $city');
    final appUri = Uri.parse('comgooglemaps://?q=$query');
    if (await canLaunchUrl(appUri)) {
      return launchUrl(appUri, mode: LaunchMode.externalApplication);
    }

    final webUri = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '${stop.name} $city',
    });
    return launchUrl(webUri, mode: LaunchMode.externalApplication);
  }
}
