import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/billing/purchase_service.dart';
import 'core/common/app_state.dart';
import 'core/theme/app_theme.dart';
import 'navigation/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  await appState.init();
  runApp(FormForgeApp(appState: appState));
}

class FormForgeApp extends StatefulWidget {
  final AppState appState;
  const FormForgeApp({super.key, required this.appState});
  @override
  State<FormForgeApp> createState() => _FormForgeAppState();
}

class _FormForgeAppState extends State<FormForgeApp> {
  late final PurchaseService _purchaseService;

  @override
  void initState() {
    super.initState();
    _purchaseService = PurchaseService();
    _purchaseService.init(widget.appState);
  }

  @override
  void dispose() {
    _purchaseService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: widget.appState),
        ChangeNotifierProvider.value(value: _purchaseService),
      ],
      child: Consumer<AppState>(
        builder: (_, appState, child) => MaterialApp.router(
          title: 'FormForge',
          debugShowCheckedModeBanner: false,
          theme:      AppTheme.light(),
          darkTheme:  AppTheme.dark(),
          themeMode:  appState.themeMode,
          routerConfig: appRouter,
        ),
      ),
    );
  }
}
