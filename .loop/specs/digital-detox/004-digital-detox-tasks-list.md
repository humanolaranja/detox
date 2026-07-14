# Task List — Digital Detox App v1.2 (Estado Atual)

## Épico: MVP Completo (Sprint 1 + 2 + 3)

| ID | Status | Tarefa | Arquivo(s) |
|----|--------|--------|-----------|
| T01 | ✅ | Configurar projeto Flutter e dependências (pubspec.yaml) | `pubspec.yaml` |
| T02 | ✅ | Criar estrutura de pastas e arquivos base | `lib/` |
| T03 | ✅ | Implementar `DetoxAccessibilityService.kt` | `android/.../DetoxAccessibilityService.kt` |
| T04 | ✅ | Implementar `BlockerActivity.kt` | `android/.../BlockerActivity.kt` |
| T05 | ✅ | Implementar `MainActivity.kt` com MethodChannel de permissões | `android/.../MainActivity.kt` |
| T06 | ✅ | Implementar `BootReceiver.kt` | `android/.../BootReceiver.kt` |
| T07 | ✅ | Configurar `AndroidManifest.xml` com permissões e serviços | `android/.../AndroidManifest.xml` |
| T08 | ✅ | Implementar `AppTheme` (dark theme, paleta laranja) | `lib/core/theme/app_theme.dart` |
| T09 | ✅ | Implementar `StorageService` (SharedPreferences) | `lib/core/services/storage_service.dart` |
| T10 | ✅ | Implementar `AppUsageService` | `lib/core/services/app_usage_service.dart` |
| T11 | ✅ | Implementar constantes: senha, countdown, chaves | `lib/core/constants/app_constants.dart` |
| T12 | ✅ | Implementar lista de frases motivacionais | `lib/core/constants/motivational_phrases.dart` |
| T13 | ✅ | Implementar `DashboardScreen` | `lib/features/dashboard/dashboard_screen.dart` |
| T14 | ✅ | Implementar `BlockerScreen` | `lib/features/blocker/blocker_screen.dart` |
| T15 | ✅ | Implementar `SettingsScreen` | `lib/features/settings/settings_screen.dart` |
| T16 | ✅ | Implementar `PermissionsScreen` | `lib/features/permissions/permissions_screen.dart` |
| T17 | ✅ | Configurar roteamento em `main.dart` | `lib/main.dart` |
| T18 | ✅ | Substituir ícone do app pelo logo.png | `android/.../res/mipmap-*/ic_launcher.png` |

## Sprint 2 — Correções UX/UI

| ID | Status | Tarefa | Arquivo(s) |
|----|--------|--------|-----------|
| T35 | ✅ | Alterar paleta de cores de verde → laranja (`accentColor = #FF7043`) | `lib/core/theme/app_theme.dart` |
| T36 | ✅ | `DetoxAccessibilityService`: buscar `appName` via PackageManager e passar no Intent | `DetoxAccessibilityService.kt` |
| T37 | ✅ | `BlockerActivity`: receber `appName` e repassar na rota Flutter (URL-encoded) | `BlockerActivity.kt` |
| T38 | ✅ | `MainActivity`: adicionar método `launchApp` no MethodChannel | `MainActivity.kt` |
| T39 | ✅ | `BlockerScreen`: mostrar ícone do app + `_confirmAccess()` via MethodChannel blocker | `lib/features/blocker/blocker_screen.dart` |
| T40 | ✅ | `DashboardScreen`: banner de permissões condicional (verifica via MethodChannel) | `lib/features/dashboard/dashboard_screen.dart` |
| T41 | ✅ | Rebuild APK debug com todas as correções | — |

## Sprint 3 — Correções de Fluxo e Segurança

| ID | Status | Tarefa | Arquivo(s) |
|----|--------|--------|-----------|
| T42 | ✅ | `BlockerScreen`: campo de senha como texto visível (`obscureText: false`); remover botão de olho | `lib/features/blocker/blocker_screen.dart` |
| T43 | ✅ | `BlockerActivity`: implementar MethodChannel `confirmAccess` com `finishAndRemoveTask()` | `BlockerActivity.kt` |
| T44 | ✅ | `BlockerScreen`: `_confirmAccess()` chama channel blocker ao invés de `launchApp` direto | `lib/features/blocker/blocker_screen.dart` |
| T45 | ✅ | `SettingsScreen`: `excludeSystemApps: false` para listar Google Maps e apps pré-instalados | `lib/features/settings/settings_screen.dart` |
| T46 | ✅ | Remover `kDefaultBlockedApps` (nenhum app pré-bloqueado); `getBlockedApps()` retorna `[]` | `app_constants.dart`, `storage_service.dart` |
| T47 | ✅ | `BlockerActivity.onPause()`: finalizar activity se senha não foi confirmada (evita bypass via multitarefa) | `BlockerActivity.kt` |
| T48 | ✅ | `DetoxAccessibilityService`: janela de allow `detox_allow_until_<pkg>` para evitar loop após confirmação | `DetoxAccessibilityService.kt` |
| T49 | ✅ | Rebuild APK debug com correções de segurança e fluxo | — |

## Estado Final do App (v1.2)

- ✅ Bloqueio funcional via AccessibilityService
- ✅ Tela de bloqueio com countdown 10s + senha visível
- ✅ Confirmação de acesso abre o app bloqueado e fecha o blocker
- ✅ Janela de 5 minutos após confirmação (sem re-bloqueio imediato)
- ✅ Bypass via multitarefa bloqueado (`onPause` finaliza se senha não confirmada)
- ✅ Lista de apps inclui apps do sistema (Google Maps, etc.)
- ✅ Sem apps pré-bloqueados (usuário configura do zero)
- ✅ Dashboard sem banner de permissões quando tudo está concedido
- ✅ Paleta laranja (#FF7043)
- ✅ Ícone do app bloqueado exibido na tela de bloqueio