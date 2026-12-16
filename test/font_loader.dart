import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

bool _fontsLoaded = false;

/// Loads the bundled Plus Jakarta Sans weights into the test renderer.
///
/// Widget tests use a placeholder font (Ahem) by default, which is much wider
/// than real typography and produces false layout overflows. Loading the same
/// fonts the app ships keeps layout checks and screenshots representative.
Future<void> loadAppFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  if (_fontsLoaded) return;

  final loader = FontLoader('Plus Jakarta Sans')
    ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-400.ttf'))
    ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-500.ttf'))
    ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-600.ttf'))
    ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-700.ttf'))
    ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-800.ttf'));

  // Test runs disable bundled asset fonts, so load Material icons explicitly to
  // keep icon rendering (and layout) identical to the shipped app.
  final iconLoader = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));

  await Future.wait([loader.load(), iconLoader.load()]);
  _fontsLoaded = true;
}
