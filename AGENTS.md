# AGENTS.md — Hub de Apoio (Mobile Flutter)

## Visão Geral
Aplicativo mobile **Flutter 3 + Dart 3** (Android + iOS), **100% local / offline-first**, focado em **Autocuidado & Ritmo Diário** com arquitetura modular plugável.

- **Stack:** Flutter `3.32.5` (Dart `3.8.1`), Riverpod 3 (`flutter_riverpod` + `riverpod_annotation`), Drift/SQLite (`drift` + `drift_flutter`), `go_router`, `flutter_local_notifications` + `timezone` + `flutter_timezone`, `share_plus`, `path_provider`, `uuid` (v7), `intl`.
- **Modelos:** Dart 3 nativo (`sealed class` + `record`) + data classes geradas pelo Drift (sem `freezed`).
- **Idioma:** Toda a UI, documentação e mensagens de commit em **Português (Brasil)**.

## Regras Arquiteturais Invioláveis
1. **`core/*` nunca importa `modules/*` diretamente** (exceção técnica apenas para o registro de tabelas no `@DriftDatabase` em `lib/core/database/app_database.dart`). O acoplamento de comportamento acontece exclusivamente em `lib/bootstrap.dart` via `ModuleRegistry`.
2. **Soft delete & Sync-ready:** Toda tabela de domínio usa `SyncColumnsMixin` (`id` UUID v7, `createdAt`, `updatedAt`, `deletedAt`).
3. **Desativar sem destruir:** Desativar um módulo em `installed_modules` oculta UI e cancela notificações futuras, mas preserva 100% do histórico.
4. **Cota de 60 slots de notificação:** O `NotificationEngine` mantém orçamento de `MAX_PENDING_SLOTS = 60` (reservando 4 slots do teto de 64 do iOS para snoozes e alertas contextuais) e prioriza `critical` > `gentle` > `contextual`.
5. **UX anti-culpa:** Zero mensagens acusatórias ou *streaks* punitivos; check-in em 1 toque com opção **Desfazer**.

## Comandos de Validação Obrigatórios
```bash
export PATH="/home/eduardo/Documentos/flutter/bin:/home/eduardo/Android/Sdk/platform-tools:$PATH"
export ANDROID_HOME="/home/eduardo/Android/Sdk"

dart run build_runner build -d
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --debug
```

## Referências do Projeto
Consulte `.agents/skills/hub-de-apoio/SKILL.md` e os 5 guias em `.agents/skills/hub-de-apoio/references/`.
