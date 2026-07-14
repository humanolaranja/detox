# Plan Specification: Deactivation Blocker

## Objective
Impedir que o usuário burle o processo de detox desativando apps diretamente dentro do app Detox Digital.

## Milestones Concluídos

### M1 — Constante da senha de desativação ✅
- Adicionada `kDeactivationPassword = 'euestousabotandomeuprocessodedetoxedesejocontinuar'` em `app_constants.dart`

### M2 — Refatoração do BlockerScreen para suporte dual ✅
- Adicionado enum `BlockerMode { openApp, deactivateApp }`
- Adicionado parâmetro `mode` e `onDeactivateConfirmed` ao construtor
- Lógica de senha, textos e botões adaptados ao modo ativo
- No modo `deactivateApp`: senha fixa, botão "Desativar este app", sem chamada de canal nativo

### M3 — Substituição do dialog no DashboardScreen ✅
- `_showRemoveDialog` substituído por navegação para `BlockerScreen` em modo `deactivateApp`
- Callback `onDeactivateConfirmed` chama `_removeApp()` existente

### M4 — Exibição correta da senha no modo desativação ✅
- Senha visível em ambos os modos (não selecionável no modo desativação via `Text` em vez de `SelectableText`)
- No modo `openApp`, senha exibida com estilo accent; no modo `deactivateApp`, com estilo error (vermelho)

### M5 — Bloqueio de paste/colar ✅
- Adicionado `_NoPasteFormatter` (rejeita entrada com mais de 1 char de uma vez)
- Aplicado em **ambos os modos** (openApp e deactivateApp)
- Menu de contexto removido via `contextMenuBuilder` em ambos os modos

### M6 — Proteção contra screenshot/gravação de tela ✅
- `FLAG_SECURE` adicionado ao `BlockerActivity.kt` (tela de bloqueio nativa)
- `FLAG_SECURE` adicionado ao `MainActivity.kt` (tela principal do Detox)
- Impede captura via screenshot, gravação de tela e assistentes de IA visuais

## Resultado Final
O usuário não pode mais burlar o detox desativando apps sem digitar manualmente a senha longa `euestousabotandomeuprocessodedetoxedesejocontinuar`, e não pode usar screenshot para copiar a senha visível na tela.