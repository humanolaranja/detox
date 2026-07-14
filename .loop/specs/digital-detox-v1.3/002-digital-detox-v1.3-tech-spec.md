# Technical Specification — Digital Detox v1.3

## Architecture Overview

Aplicativo Flutter + Android nativo (Kotlin). O bloqueio de apps ocorre via `AccessibilityService`. A comunicação Flutter ↔ Android é feita por `MethodChannel`.

## Technical Stack

- Flutter 3.x (Dart)
- Android Kotlin (AccessibilityService, Activity, BroadcastReceiver)
- SharedPreferences (via `StorageService`)
- `installed_apps` package — listar e obter ícones de apps instalados
- `app_usage` package — tempo de tela por app

## Component Design

### `app_constants.dart` — Alterações v1.3
- Remover `kConfirmationPassword` (String única)
- Adicionar `kConfirmationPasswords` (List<String> com 6 senhas)
- A senha exibida na BlockerScreen é sorteada aleatoriamente a cada abertura

```dart
const List<String> kConfirmationPasswords = [
  'mecomprometoausarpouquinhohumano',
  'vouficarpoucotempoaquihumano',
  'fareialgoimportanteerapidohumano',
  'estoudiminuindoomeuusodetelahumano',
  'comoeuodeiodigitarsenhashumano',
  'euprecisomuitofazeralgoaquihumano',
];
```

### `motivational_phrases.dart` — Alterações v1.3
- Expandir de 30 para ~90 frases únicas em português
- Manter mesmos temas: presença, autonomia digital, autocuidado, FOMO

### `blocker_screen.dart` — Alterações v1.3

**Senha aleatória e visível:**
- Adicionar `late String _selectedPassword` sorteado em `initState()` a partir de `kConfirmationPasswords`
- Exibir a senha selecionada em um `Container` destacado acima do campo de texto (fixo, não como placeholder)
- Validar contra `_selectedPassword` ao invés de `kConfirmationPassword`

**Campo sem autocomplete:**
- `TextField` com `autocorrect: false`, `enableSuggestions: false`, `keyboardType: TextInputType.visiblePassword`
- `obscureText: false` mantido (texto visível)
- Isso desabilita sugestões sem esconder o texto

**Botões invertidos:**
- Botão "Conceder exceção" (antes primário) → vira `OutlinedButton` secundário, posicionado ACIMA
- Botão "Deixa pra lá" (cancelar) → vira `ElevatedButton` primário, posicionado ABAIXO
- Hierarquia visual: cancelar é a ação incentivada

### `permissions_screen.dart` — Alterações v1.3

**Auto-refresh via WidgetsBindingObserver:**
- Implementar `WidgetsBindingObserver` no State
- Override `didChangeAppLifecycleState`: quando voltar para `resumed`, chamar `_checkPermissions()`
- Isso detecta automaticamente quando o usuário concede permissão e volta ao app

**Texto sobre configurações restritas:**
- Adicionar card informativo para Acessibilidade explicando o fluxo de "configurações restritas"
- Instrução: Settings → App → ⋮ (3 pontos) → "Permitir configurações restritas" → voltar e ativar

### `main.dart` — Onboarding v1.3

**Fluxo de primeira abertura:**
- No `initState` do widget raiz (ou via `StorageService`), verificar se é a primeira execução (`kPermissionsGrantedKey`)
- Se primeira vez: redirecionar diretamente para `PermissionsScreen` antes de mostrar o Dashboard
- Usar `SharedPreferences` para marcar que o onboarding já foi exibido

## Data Model

| Chave SharedPreferences | Tipo | Descrição |
|---|---|---|
| `blocked_apps` | `List<String>` | Package names dos apps bloqueados |
| `permissions_granted` | `bool` | Flag de onboarding concluído |
| `onboarding_done` | `bool` | Nova flag — se onboarding de permissões foi exibido |

## Technical Decisions

| Decisão | Justificativa |
|---|---|
| `keyboardType: TextInputType.visiblePassword` | Desativa autocomplete/sugestões sem esconder o texto |
| `WidgetsBindingObserver` para refresh | Mais confiável que polling; detecta retorno do sistema de settings |
| Senha rotativa exibida fixo na tela | Impede memorização + clipboard → usuário precisa digitar manualmente |
| Cancelar como ação primária | UX deliberada: incentiva desistir do acesso ao app bloqueado |

## Changes

### Modify `app_constants.dart`
**Description:** Substituir `kConfirmationPassword` (String) por `kConfirmationPasswords` (List<String>) com 6 senhas.
**Technical patterns:** Constante de lista Dart.
**Use as reference the file:** lib/core/constants/app_constants.dart

### Modify `motivational_phrases.dart`
**Description:** Expandir lista de 30 para ~90 frases únicas em português.
**Technical patterns:** Lista Dart estática.
**Use as reference the file:** lib/core/constants/motivational_phrases.dart

### Modify `blocker_screen.dart`
**Description:** (1) Sortear senha da lista e exibi-la fixa; (2) Campo sem autocomplete com `keyboardType: TextInputType.visiblePassword`; (3) Inverter botões — cancelar primário abaixo, confirmar secundário acima.
**Technical patterns:** StatefulWidget, Random, TextField params, ElevatedButton/OutlinedButton.
**Use as reference the file:** lib/features/blocker/blocker_screen.dart

### Modify `permissions_screen.dart`
**Description:** Implementar `WidgetsBindingObserver` para auto-refresh ao retornar ao app; adicionar texto explicativo sobre "configurações restritas" do Android.
**Technical patterns:** WidgetsBindingObserver, didChangeAppLifecycleState, AppLifecycleState.resumed.
**Use as reference the file:** lib/features/permissions/permissions_screen.dart

### Modify `main.dart`
**Description:** Verificar primeira execução e redirecionar para `PermissionsScreen` como onboarding obrigatório antes do Dashboard.
**Technical patterns:** SharedPreferences check, Navigator.pushReplacement, initState async.
**Use as reference the file:** lib/main.dart