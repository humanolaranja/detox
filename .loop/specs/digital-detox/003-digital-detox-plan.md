# Plan Specification — Digital Detox App v1.1 (Correções)

## Overview
Correções e melhorias baseadas no feedback após o primeiro teste do APK.

## Milestones

### Milestone 1 — Paleta de Cores (laranja)
- Alterar `AppTheme` de verde (`#4CAF82`) para laranja (`#FF6D3B` / `#FF9800`)
- Atualizar cores primárias, accent, background para esquema quente

### Milestone 2 — Tela de Bloqueio: Nome + Ícone do App
- `DetoxAccessibilityService.kt`: buscar nome do app via `packageManager.getApplicationLabel()` e passar no Intent como `app_name`
- `BlockerActivity.kt`: repassar `app_name` para a rota Flutter
- `BlockerScreen`: exibir ícone do app bloqueado (via `InstalledApps.getAppInfo`) + texto "Você está tentando abrir {AppName}"

### Milestone 3 — Redirecionamento Correto Após Senha
- `MainActivity.kt`: adicionar método `launchApp(packageName)` no MethodChannel que usa `packageManager.getLaunchIntentForPackage()` para abrir o app diretamente
- `BlockerScreen`: após senha correta, chamar `launchApp` via MethodChannel ao invés de `Navigator.pop(true)`

### Milestone 4 — Banner de Permissões Condicional
- `DashboardScreen`: verificar via MethodChannel se todas as 3 permissões estão ativas antes de exibir o banner
- Exibir banner apenas quando houver permissão pendente

### Milestone 5 — Build e Distribuição
- Rebuild do APK com todas as correções
- Verificar APK final em `build/app/outputs/flutter-apk/app-debug.apk`

## Ordem de Execução

| # | Milestone | Arquivos |
|---|-----------|---------|
| 1 | Paleta laranja | `lib/core/theme/app_theme.dart` |
| 2 | Nome + Ícone app bloqueado | `DetoxAccessibilityService.kt`, `BlockerActivity.kt`, `lib/features/blocker/blocker_screen.dart` |
| 3 | Redirecionamento correto | `MainActivity.kt`, `lib/features/blocker/blocker_screen.dart` |
| 4 | Banner condicional | `lib/features/dashboard/dashboard_screen.dart` |
| 5 | Rebuild APK | — |