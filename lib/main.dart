import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/account_gate.dart';
import 'services/account.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const url = String.fromEnvironment('SUPABASE_URL');
  const key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  if (!url.startsWith('https://') || !key.startsWith('sb_publishable_')) {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('Configuração do Supabase ausente.')),
        ),
      ),
    );
    return;
  }
  final supabase = await Supabase.initialize(
    url: url,
    publishableKey: key,
    debug: false,
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
    ),
  );
  runApp(ButterflyGoApp(account: SupabaseAccount(supabase.client)));
}

class ButterflyGoApp extends StatelessWidget {
  const ButterflyGoApp({super.key, required this.account});
  final Account account;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Butterfly GO!',
    debugShowCheckedModeBanner: false,
    theme: appTheme,
    home: AccountGate(account: account),
  );
}
