# Rotina de Desenvolvimento e Testes — Hub de Apoio

## Ambiente Local
```bash
export PATH="/home/eduardo/Documentos/flutter/bin:/home/eduardo/Android/Sdk/platform-tools:$PATH"
export ANDROID_HOME="/home/eduardo/Android/Sdk"
```

## Fluxo para Nova Tela ou Módulo
1. Criar tabelas (com `SyncColumnsMixin`) em `lib/modules/<slug>/data/` e registrar no `AppDatabase` (incrementando `schemaVersion` + migração quando após v1).
2. Rodar `dart run build_runner build -d` para regenerar código Drift/Riverpod.
3. Implementar regras de domínio puras (calculadores/formatadores) com testes unitários.
4. Implementar `AppModule` e registrar exclusivamente em `lib/bootstrap.dart`.
5. Implementar telas Material 3 cobrindo *loading*, *empty*, *error* e *success* com check-in rápido e *Desfazer*.
6. Chamar `ref.read(notificationReconcilerProvider)()` após alterações que afetam agendamentos.

## Testes em Linux (Drift + SQLite em Memória)
- `test/flutter_test_config.dart` configura automaticamente `open.overrideFor(OperatingSystem.linux, ...)` para localizar `libsqlite3.so.0` em ambientes Linux sem `libsqlite3-dev`.
- Em `testWidgets`, sempre encerrar o `AppDatabase` em memória desmontando a árvore (`await tester.pumpWidget(const SizedBox.shrink()); await tester.pumpAndSettle();`) seguido de `await tester.runAsync(db.close)`.

## Checklist de Entrega
1. `dart format --output=none --set-exit-if-changed .`
2. `flutter analyze`
3. `flutter test`
4. `flutter build apk --debug`
