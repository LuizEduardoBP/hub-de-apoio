# Design System & UX — Hub de Apoio

## Posicionamento Visual
- **Autocuidado & Ritmo Diário:** leve, acolhedor e livre de estética clínica ou alarmes punitivos.
- **Paleta Material 3 (`lib/core/theme/app_theme.dart`):**
  - Primária semente: Verde Sálvia (`#3E7C67`)
  - Superfície clara: Creme suave (`#FAF8F4`)
  - Terciária (avisos sem culpa, ex.: reposição de estoque): Terracota morna (`#C97B59`)
  - Cards com borda sutil e cantos arredondados (`BorderRadius.circular(20)`), botões com altura mínima `48px` (acessibilidade mobile).

## Princípios de UX Obrigatórios
1. **Anti-culpa:** nunca exibir *streaks* quebrados em vermelho ou mensagens acusatórias. Preferir linguagem acolhedora ("Dia tranquilo por aqui", "Retome no seu ritmo").
2. **Check-in em 1 toque:** toda ação recorrente da tela **Hoje** tem botão imediato (`Tomei` / `Registrar`) com feedback tátil (`HapticFeedback.lightImpact()`) e ação **Desfazer**.
3. **Cadastro progressivo:** no formulário de Remédios, apenas *Nome*, *Dosagem* e *Quando tomar* são obrigatórios na vista principal; *Instrução*, *Estoque*, *Perfil de notificação*, *Cor* e *Observações* ficam em `ExpansionTile` colapsado.
4. **Estados completos de tela:** toda view trata *loading*, *empty state* com CTA único, *erro recuperável* e *sucesso*.
