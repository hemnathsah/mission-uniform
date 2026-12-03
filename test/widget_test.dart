import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:mission_uniform/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  testWidgets('Mission Uniform starts successfully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MissionUniformApp());

    expect(find.byType(MissionUniformApp), findsOneWidget);

    // Unmount the app so delayed reveal timers and animations are disposed.
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
