---
name: hub-de-apoio
description: Guia operacional e arquitetural do aplicativo mobile Flutter Hub de Apoio (Core modular, Drift/SQLite, Motor de Notificações e Módulo Remédios).
---

# Skill — Hub de Apoio

Use esta skill sempre que trabalhar no repositório `/home/eduardo/Documentos/Projetos/hub-de-apoio`.

## Mapa de Referências
- `references/architecture.md` — Estrutura Feature-First + Modular, `AppModule`, `ModuleRegistry` e fronteiras de dependência.
- `references/backend-api-protocol.md` — Schema Drift (v1), `SyncColumnsMixin`, transações atômicas, motor de notificações e formato de Backup/Restore JSON.
- `references/design-system-components.md` — Tema Material 3 acolhedor, princípios anti-culpa e padrões de componentes.
- `references/current-status-roadmap.md` — Status real da Fase 1 (MVP) e plano das Fases 2 e 3.
- `references/screen-development-routine.md` — Rotina de desenvolvimento, testes com SQLite em memória no Linux e checklist de entrega.

## Regras Rápidas
- Nunca executar `git commit`, `git commit --amend` ou `git push` sem aprovação explícita do usuário.
- Rodar `dart format --output=none --set-exit-if-changed .`, `flutter analyze` e `flutter test` antes de concluir qualquer tarefa.
- Sempre reconciliar notificações (`ref.read(notificationReconcilerProvider)()`) após CRUD de agendas, mudança no Horário de Silêncio, ativação/desativação de módulo ou restauração de backup.
