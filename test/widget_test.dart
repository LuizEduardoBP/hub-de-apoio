import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hub_de_apoio/bootstrap.dart';
import 'package:hub_de_apoio/core/database/app_database.dart';
import 'package:hub_de_apoio/core/providers/core_providers.dart';
import 'package:hub_de_apoio/modules/medications/data/medications_dao.dart';
import 'package:hub_de_apoio/modules/medications/domain/medication_models.dart';

import 'core/notifications/notification_engine_test.dart';

void main() {
  testWidgets('fluxo completo de onboarding até tela Hoje e Catálogo', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final gateway = FakeNotificationGateway();
    final bootstrap = await tester.runAsync(
      () => AppBootstrap.initialize(
        database: db,
        gateway: gateway,
        initializeNotifications: false,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(bootstrap!.database),
          moduleRegistryProvider.overrideWithValue(bootstrap.registry),
          notificationGatewayProvider.overrideWithValue(bootstrap.gateway),
          todayDateProvider.overrideWithValue(DateTime(2026, 12, 15, 9, 0)),
        ],
        child: HubDeApoioApp(initialOnboardingDone: bootstrap.onboardingDone),
      ),
    );
    await tester.pumpAndSettle();

    // Passo 1: Boas-vindas
    expect(find.text('Autocuidado no seu ritmo'), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();

    // Passo 2: Módulos iniciais
    expect(find.text('Escolha seus módulos iniciais'), findsOneWidget);
    expect(find.text('Remédios'), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();

    // Passo 3: Horário de Silêncio
    expect(find.text('Seu Horário de Silêncio'), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();

    // Passo 4: Permissão -> Ir para Hoje
    expect(find.text('Lembretes no momento certo'), findsOneWidget);
    await tester.tap(find.text('Ir para Hoje'));
    await tester.pumpAndSettle();

    // Tela Hoje carregada com saudação e card Remédios
    expect(find.text('Bom dia'), findsOneWidget);
    expect(find.text('Remédios'), findsOneWidget);

    // Navega para Catálogo de Módulos
    await tester.tap(find.text('Módulos'));
    await tester.pumpAndSettle();
    expect(find.text('Catálogo de Módulos'), findsOneWidget);
    expect(find.text('Água'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Saúde Digital'), 200);
    expect(find.text('Exercícios'), findsOneWidget);
    expect(find.text('Saúde Digital'), findsOneWidget);

    // Navega para Ajustes
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    expect(find.text('Horário de Silêncio'), findsOneWidget);
    expect(find.text('Exportar backup local (JSON)'), findsOneWidget);

    // Desmonta árvore antes de fechar o banco em memória
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(db.close);
  });

  testWidgets(
    'check-in em 1 toque na tela Hoje registra dose e permite desfazer',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final gateway = FakeNotificationGateway();
      final bootstrap = await tester.runAsync(() async {
        final b = await AppBootstrap.initialize(
          database: db,
          gateway: gateway,
          initializeNotifications: false,
        );
        final dao = MedicationsDao(db);
        await dao.saveMedicationWithSchedule(
          name: 'Losartana',
          dosageAmount: 50,
          dosageUnit: DosageUnit.mg,
          instruction: MedicationInstruction.free,
          scheduleKind: MedicationScheduleKind.fixedTimes,
          timesJson: '["08:00"]',
          startDate: '2026-12-15',
        );
        await db.putSettingJson('onboarding_done', {'done': true});
        return b;
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(bootstrap!.database),
            moduleRegistryProvider.overrideWithValue(bootstrap.registry),
            notificationGatewayProvider.overrideWithValue(bootstrap.gateway),
            todayDateProvider.overrideWithValue(DateTime(2026, 12, 15, 9, 0)),
          ],
          child: const HubDeApoioApp(initialOnboardingDone: true),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Losartana'), findsOneWidget);
      expect(find.text('Tomei'), findsOneWidget);

      // Check-in em 1 toque
      await tester.tap(find.text('Tomei'));
      await tester.pumpAndSettle();

      expect(find.text('Concluídos hoje'), findsOneWidget);
      expect(find.byIcon(Icons.undo_rounded), findsOneWidget);

      // Desfazer
      await tester.tap(find.byIcon(Icons.undo_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Tomei'), findsOneWidget);

      // Desmonta árvore antes de fechar o banco em memória
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    },
  );

  testWidgets(
    'ativar Água e Exercícios exibe cards na tela Hoje com check-in rápido',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final gateway = FakeNotificationGateway();
      final bootstrap = await tester.runAsync(() async {
        final b = await AppBootstrap.initialize(
          database: db,
          gateway: gateway,
          initializeNotifications: false,
        );
        await db.putSettingJson('onboarding_done', {'done': true});
        await b.registry.setModuleEnabled(db, moduleId: 'water', enabled: true);
        await b.registry.setModuleEnabled(
          db,
          moduleId: 'workouts',
          enabled: true,
        );
        return b;
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(bootstrap!.database),
            moduleRegistryProvider.overrideWithValue(bootstrap.registry),
            notificationGatewayProvider.overrideWithValue(bootstrap.gateway),
            todayDateProvider.overrideWithValue(DateTime(2026, 12, 15, 9, 0)),
          ],
          child: const HubDeApoioApp(initialOnboardingDone: true),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Remédios'), findsOneWidget);
      expect(find.text('Água'), findsOneWidget);
      expect(find.text('Exercícios'), findsOneWidget);

      await tester.tap(find.text('+200 ml').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('200 ml / 2.000 ml'), findsWidgets);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    },
  );
}
