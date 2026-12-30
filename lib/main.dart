import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:zeina/feature/payment/view/web_view_page.dart';
import 'package:zeina/main.export.dart';
import 'package:zeina/themes/theme_config.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:timeago/timeago.dart' as timeago;

import '_core/common/force_update.dart';
import 'routes/routes.dart';
import 'themes/app_theme.dart';

Future<void> _initFirebase() async {
  await FireMessage.initiateWithFirebase();
  LNService.initialize();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  timeago.setLocaleMessages('ar', timeago.ArMessages());
  await PaymentBrowser.setupBrowser();

  if (kDebugMode) HttpOverrides.global = MyHttpOverrides();

  await locatorSetUp();

  FileDownloader().configureNotification(
    running: const TaskNotification('بينزّل', '{filename}'),
    complete: const TaskNotification('نزل خلاص', '{filename}'),
    error: const TaskNotification('التنزيل ما كملش', '{filename}'),
    progressBar: true,
    tapOpensFile: true,
  );

  ///* To enable FIREBASE, change the value to true
  FireMessage.isFireActive = true;

  await _initFirebase();

  FlutterError.onError = (e) => talk.ex(e.exception, e.stack, e.summary);

  PlatformDispatcher.instance.onError = (e, s) {
    talk.ex(e, s, 'Async error');
    return true;
  };

  await locate<LocalDB>().resetIfNecessary();

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends HookConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routes = ref.watch(goRoutesProvider);
    final theme = ref.watch(appThemeProvider);
    final mode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    useEffect(() {
      return null;
    }, [locale]);

    return _EagerInitialization(
      child: RefreshConfiguration(
        headerBuilder: () => WaterDropHeader(
          waterDropColor: context.colors.primary,
        ),
        footerBuilder: () => ClassicFooter(
          loadStyle: LoadStyle.ShowWhenLoading,
          loadingText: '',
          noDataText: TR.current.no_more_messages,
        ),
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: AppDefaults.appName,
          themeMode: mode,
          theme: theme.theme(true),
          darkTheme: theme.theme(false),
          routerConfig: routes,
          // The iOS number pad has no "Done" key: tapping anywhere outside a
          // field closes the keyboard.
          builder: (context, child) => ForceUpdateGate(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              child: child,
            ),
          ),
          locale: locale,
          supportedLocales: TR.delegate.supportedLocales,
          localizationsDelegates: const [
            TR.delegate,
            FormBuilderLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
        ),
      ),
    );
  }
}

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)..badCertificateCallback = (cert, host, port) => true;
  }
}

class _EagerInitialization extends HookConsumerWidget {
  const _EagerInitialization({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return child;
  }
}
