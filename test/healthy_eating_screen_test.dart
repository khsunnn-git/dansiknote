import 'package:fasting_log/models/healthy_eating_guide.dart';
import 'package:fasting_log/models/meal_log.dart';
import 'package:fasting_log/providers/fasting_provider.dart';
import 'package:fasting_log/screens/healthy_eating_screen.dart';
import 'package:fasting_log/services/notification_service.dart';
import 'package:fasting_log/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<FastingProvider> _pumpScreen(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1290, 2796);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final provider = FastingProvider(
    storageService: StorageService(),
    notificationService: NotificationService(),
  );
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: provider,
      child: const MaterialApp(home: HealthyEatingScreen()),
    ),
  );
  await tester.pumpAndSettle();
  return provider;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('섹션 탭을 누르면 내용이 바뀐다', (tester) async {
    await _pumpScreen(tester);

    await tester.scrollUntilVisible(
      find.text('자주 먹으면 좋아요'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('자주 먹으면 좋아요'), findsOneWidget);

    await tester.ensureVisible(find.text('리셋'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('리셋'));
    await tester.pumpAndSettle();
    expect(find.text('많이 먹었거나 계획에서 벗어났다면'), findsOneWidget);
  });

  testWidgets('식사를 기록하면 오늘 먹은 것에 나온다', (tester) async {
    final provider = await _pumpScreen(tester);

    expect(find.text('아직 기록이 없어요. 한 줄만 적어도 충분해요.'), findsOneWidget);

    await tester.ensureVisible(find.text('식사 기록하기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('식사 기록하기'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '두부 샐러드');
    await tester.tap(find.text('단백질 먹었어요'));
    await tester.tap(find.text('채소 먹었어요'));
    await tester.pump();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(provider.mealLogsOn(DateTime.now()), hasLength(1));
    await tester.scrollUntilVisible(
      find.text('두부 샐러드'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('두부 샐러드'), findsOneWidget);
    expect(find.text('단백질 1/1끼 · 채소 1/1끼'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('mealLogs'), contains('두부 샐러드'));
  });

  testWidgets('영상 레시피를 링크로 추가하면 저장된다', (tester) async {
    final provider = await _pumpScreen(tester);

    await tester.scrollUntilVisible(
      find.text('레시피'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('레시피'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('영상 레시피 추가하기'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('영상 레시피 추가하기'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).first,
      'https://youtu.be/NP5vh3RZlIM?si=x',
    );
    await tester.enterText(find.byType(TextField).last, '양배추 두부 부침');
    await tester.pump();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(provider.savedVideos, hasLength(1));
    expect(provider.savedVideos.first.videoId, 'NP5vh3RZlIM');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('savedVideos'), contains('양배추 두부 부침'));
  });

  testWidgets('기본 레시피는 지웠다가 다시 볼 수 있다', (tester) async {
    final provider = await _pumpScreen(tester);
    final key = 'park:${HealthyEatingGuide.recipes.first.name}';

    await provider.hideRecipe(key);
    await provider.hideRecipe('yt:NP5vh3RZlIM');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('hiddenRecipes'), [key, 'yt:NP5vh3RZlIM']);

    await provider.restoreRecipes([key]);
    expect(provider.hiddenRecipes, ['yt:NP5vh3RZlIM']);
    await provider.restoreRecipes();
    expect(prefs.getStringList('hiddenRecipes'), isEmpty);
  });

  testWidgets('레시피 메모는 저장되고 빈 메모도 유지된다', (tester) async {
    final provider = await _pumpScreen(tester);

    expect(provider.recipeMemo('yt:abc'), isNull);
    await provider.saveRecipeMemo('yt:abc', '양배추 1/4통');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('recipeMemos'), contains('양배추 1/4통'));

    await provider.saveRecipeMemo('yt:abc', '');
    expect(provider.recipeMemo('yt:abc'), '');
  });

  test('MealLog는 JSON으로 저장하고 다시 읽을 수 있다', () {
    final log = MealLog(
      id: 'a',
      eatenAt: DateTime(2026, 12, 12, 12, 30),
      type: MealType.lunch,
      note: '잡곡밥, 생선',
      hasProtein: true,
      hadSweets: true,
    );
    final restored = MealLog.fromJson(log.toJson());
    expect(restored.type, MealType.lunch);
    expect(restored.note, '잡곡밥, 생선');
    expect(restored.hasProtein, isTrue);
    expect(restored.hasVeggies, isFalse);
    expect(restored.hadSweets, isTrue);
    expect(MealType.guessFor(DateTime(2026, 1, 1, 8)), MealType.breakfast);
    expect(MealType.guessFor(DateTime(2026, 1, 1, 23)), MealType.snack);
  });
}
