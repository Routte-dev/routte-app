import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:routte_ai_explorer/app/routte_app.dart';
import 'package:routte_ai_explorer/core/config/supabase_config.dart';
import 'package:routte_ai_explorer/features/auth/application/auth_controller.dart';
import 'package:routte_ai_explorer/features/routes/application/route_controller.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
    );
  });

  testWidgets('renders auth entry', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => RouteController()),
          ChangeNotifierProvider(create: (_) => AuthController()),
        ],
        child: const RoutteApp(),
      ),
    );

    expect(find.text('ROUTTE'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
  });
}
