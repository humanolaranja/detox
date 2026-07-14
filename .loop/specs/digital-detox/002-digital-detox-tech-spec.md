# Technical Specification: Digital Detox App — v1.2 (Final)

## Architecture Overview

App Flutter (Android-only) com arquitetura em camadas:
- **Presentation Layer**: Widgets Flutter (screens, components)
- **Business Logic Layer**: Services para gerenciamento de estado e lógica
- **Data Layer**: SharedPreferences para persistência local
- **Native Layer**: Kotlin (AccessibilityService, MethodChannel)

## Technical Stack

- **Framework**: Flutter (Dart)
- **State Management**: setState simples
- **Persistência**: shared_preferences
- **Apps instalados**: installed_apps ^2.1.1
- **Screen Time**: app_usage ^4.1.0
- **Permissões**: permission_handler ^12.0.3
- **Android Nativo**: Kotlin (AccessibilityService + MethodChannel)

## Component Design

### Flutter Screens
| Screen | Arquivo | Responsabilidade |
|--------|---------|-----------------|
| DashboardScreen | `lib/features/dashboard/dashboard_screen.dart` | Lista apps bloqueados, mostra uso diário, banner condicional de permissões |
| BlockerScreen | `lib/features/blocker/blocker_screen.dart` | Tela de interrupção com countdown, frase motivacional, campo de senha visível |
| SettingsScreen | `lib/features/settings/settings_screen.dart` | Lista todos os apps instalados (incluindo sistema) para bloqueio |
| PermissionsScreen | `lib/features/permissions/permissions_screen.dart` | Verificação e concessão de permissões Android |

### Android Native (Kotlin)
| Classe | Arquivo | Responsabilidade |
|--------|---------|-----------------|
| DetoxAccessibilityService | `DetoxAccessibilityService.kt` | Monitora troca de apps, verifica bloqueio e janela de acesso permitido |
| BlockerActivity | `BlockerActivity.kt` | Activity Flutter que mostra a tela de bloqueio; gerencia confirmação e segurança |
| MainActivity | `MainActivity.kt` | Activity principal; expõe MethodChannel de permissões e launchApp |
| BootReceiver | `BootReceiver.kt` | Reinicia serviço após boot do dispositivo |

## Data Model

### App Bloqueado (SharedPreferences: `flutter.blocked_apps`)
```json
[
  { "packageName": "com.whatsapp", "appName": "WhatsApp" }
]
```

### Janela de Acesso Permitido (SharedPreferences)
- Chave: `detox_allow_until_<packageName>`
- Valor: timestamp Unix (ms) até o qual o app pode ser acessado sem bloqueio
- Duração padrão: 5 minutos após confirmação de senha

## MethodChannels

### `com.example.detox/permissions` (MainActivity)
| Método | Retorno | Descrição |
|--------|---------|-----------|
| `isAccessibilityEnabled` | bool | Verifica se o serviço de acessibilidade está ativo |
| `isUsageStatsEnabled` | bool | Verifica permissão de uso de apps |
| `isBatteryOptimizationIgnored` | bool | Verifica isenção de otimização de bateria |
| `openAccessibilitySettings` | void | Abre configurações de acessibilidade |
| `openUsageStatsSettings` | void | Abre configurações de uso de apps |
| `requestIgnoreBatteryOptimization` | void | Solicita isenção de bateria |
| `launchApp` | bool | Abre o app pelo packageName |

### `com.example.detox/blocker` (BlockerActivity)
| Método | Retorno | Descrição |
|--------|---------|-----------|
| `confirmAccess` | bool | Confirma senha correta: salva allow window, lança o app e finaliza a Activity |
| `dismiss` | void | Descarta a tela de bloqueio sem conceder acesso |

## Security Design

### Fluxo de Bloqueio
1. `DetoxAccessibilityService` detecta app bloqueado em foreground
2. Verifica janela de acesso permitido (`detox_allow_until_*`) — se válida, não bloqueia
3. Lança `BlockerActivity` com packageName e appName via Intent
4. `BlockerActivity.onPause()` chama `finishAndRemoveTask()` se `accessConfirmed == false` — impede acesso via multitarefa

### Fluxo de Confirmação
1. Countdown de 10 segundos (campo de senha desabilitado)
2. Usuário digita senha: `mecomprometoausarpouquinhohumano`
3. `confirmAccess` via MethodChannel:
   - Seta `accessConfirmed = true`
   - Salva `detox_allow_until_<pkg>` = agora + 5 minutos
   - Lança o app via `getLaunchIntentForPackage`
   - Chama `finishAndRemoveTask()`

### Proteção contra burla via multitarefa
- `onPause()` em `BlockerActivity` destrói a Activity imediatamente se `accessConfirmed == false`
- Usuário não consegue navegar para o app bloqueado via lista de recentes sem inserir a senha

## Changes — v1.2 (Implementado)

### Modify `lib/core/theme/app_theme.dart`
**Description:** Paleta alterada de verde para laranja como cor de destaque
**Example:** `accentColor = Color(0xFFFF7043)`

### Modify `lib/core/constants/app_constants.dart`
**Description:** Removida lista `kDefaultBlockedApps` — app inicia sem apps pré-bloqueados

### Modify `lib/core/services/storage_service.dart`
**Description:** `getBlockedApps()` retorna lista vazia ao invés de defaults quando não há dados salvos

### Modify `lib/features/settings/settings_screen.dart`
**Description:** `excludeSystemApps: false` para incluir apps pré-instalados (Google Maps, etc.)

### Modify `lib/features/blocker/blocker_screen.dart`
**Description:**
1. Campo de senha agora é `obscureText: false` (texto visível)
2. Exibe ícone do app bloqueado via `InstalledApps.getAppInfo`
3. Ao confirmar senha: chama `confirmAccess` via `com.example.detox/blocker` channel
4. Fallback: se channel falhar, tenta `launchApp` via permissions channel

### Modify `lib/features/dashboard/dashboard_screen.dart`
**Description:** Banner de permissões condicional — só exibido quando acessibilidade ou uso de apps não estão concedidos

### Modify `android/.../DetoxAccessibilityService.kt`
**Description:**
1. Verifica janela de acesso permitido antes de bloquear
2. Cooldown reduzido para 1.5s para resposta mais rápida
3. Monitora `TYPE_WINDOWS_CHANGED` além de `TYPE_WINDOW_STATE_CHANGED`
4. Ignora `com.android.systemui` para evitar bloqueios espúrios

### Modify `android/.../BlockerActivity.kt`
**Description:**
1. MethodChannel `com.example.detox/blocker` com handlers `confirmAccess` e `dismiss`
2. Flag `accessConfirmed` para controlar `onPause()`
3. `onPause()` chama `finishAndRemoveTask()` se senha não foi confirmada (segurança anti-multitarefa)
4. `confirmAccess`: salva allow window de 5 min, lança app, finaliza Activity

### Modify `android/.../MainActivity.kt`
**Description:** Adicionado handler `launchApp` no MethodChannel de permissões

## Performance Considerations

- Ícone do app carrega assincronamente no `initState` do BlockerScreen
- Check de permissões feito uma vez no `initState` do DashboardScreen
- Cooldown de 1.5s no AccessibilityService para evitar disparos duplicados

## Security Considerations

- Campo de senha em texto visível (por design — a senha é longa e intencional)
- `onPause()` garante que BlockerActivity não pode ser contornada via multitarefa
- Janela de acesso de 5 minutos evita re-bloqueio imediato após confirmação legítima
- Senha hardcoded: `mecomprometoausarpouquinhohumano`