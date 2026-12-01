import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:otzar/Controller/auth_controller/auth_session_controller.dart';
import 'package:otzar/Model/auth_model/auth_session_model.dart';
import 'package:otzar/View/start_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('depois do splash mostra o login', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const ProviderScope(child: StartWidget()));
    await tester.pumpAndSettle();

    expect(find.text('Otzar'), findsOneWidget);
    expect(find.text('Bem-vindo'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
    expect(find.textContaining('auth.js'), findsNothing);
    expect(find.textContaining('await otzar.signIn'), findsNothing);
  });

  testWidgets('com sessão inicia na seção Projetos', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authSessionProvider.overrideWith(_SignedInSession.new)],
        child: const StartWidget(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Projetos'), findsOneWidget);
    expect(
      find.text('A gestão de projetos ainda não foi implementada.'),
      findsOneWidget,
    );
  });
}

class _SignedInSession extends AuthSessionController {
  @override
  AuthSessionModel? build() => const AuthSessionModel(email: 'dev@otzar.dev');
}
