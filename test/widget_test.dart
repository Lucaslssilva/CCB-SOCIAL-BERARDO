import 'package:flutter_test/flutter_test.dart';
import 'package:ccb_social/main.dart';
import 'package:ccb_social/services/app_state.dart';

void main() {
  testWidgets('CCB Social App renderiza Splash e carrega dados do Figma',
      (WidgetTester tester) async {
    await AppState.instance.loadInitialData();
    expect(AppState.instance.cursos.length, greaterThanOrEqualTo(5));
    expect(AppState.instance.jovens.length, greaterThanOrEqualTo(5));
    expect(AppState.instance.cestas.length, greaterThanOrEqualTo(5));

    await tester.pumpWidget(const CcbSocialApp());
    expect(find.byType(CcbSocialApp), findsOneWidget);
  });
}

