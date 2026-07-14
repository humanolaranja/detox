# Technical Specification: Deactivation Blocker

## Architecture Overview

Adicionada uma camada de proteção ao fluxo de desativação de apps no Dashboard. Quando o usuário tenta remover um app da lista de monitoramento, ao invés de um simples `AlertDialog`, é exibida uma tela de bloqueio reutilizando a `BlockerScreen` existente com modo parametrizado.

Adicionalmente, toda a tela do app (BlockerActivity e MainActivity) foi protegida contra screenshots e gravação de tela via flag nativo Android `FLAG_SECURE`, impedindo que o conteúdo da senha seja capturado por ferramentas externas.

## Technical Stack

- Flutter (Dart) — UI e lógica de negócio
- `BlockerScreen` existente — reutilizada via parâmetros de configuração (enum `BlockerMode`)
- `StorageService` — para remoção do app após confirmação
- `AppTheme` — consistência visual
- Android `WindowManager.LayoutParams.FLAG_SECURE` — proteção contra print/screenshot

## Component Design

### Enum `BlockerMode`
```dart
enum BlockerMode { openApp, deactivateApp }
```
Localizado no topo do arquivo `blocker_screen.dart`, antes da classe `BlockerScreen`.

### Classe `_NoPasteFormatter`
```dart
class _NoPasteFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final added = newValue.text.length - oldValue.text.length;
    if (added > 1) return oldValue;
    return newValue;
  }
}
```
Bloqueia qualquer entrada que adicione mais de 1 caractere por vez (paste). Aplicado em **ambos os modos** (openApp e deactivateApp).

### `BlockerScreen` — Parâmetros adicionados
```dart
class BlockerScreen extends StatefulWidget {
  final BlockerMode mode;             // padrão: BlockerMode.openApp
  final VoidCallback? onDeactivateConfirmed;
}
```

### Comportamento por modo

| Aspecto | `openApp` | `deactivateApp` |
|---|---|---|
| Senha | Rotativa (`kConfirmationPasswords`) | Fixa (`kDeactivationPassword`) |
| Card de senha | `SelectableText` → `Text` (não copiável) | `Text` (não copiável), borda vermelha |
| Texto header | "Você está abrindo X" | "Você está desativando X" |
| Botão secundário | "Conceder exceção" (verde) | "Desativar este app" (vermelho) |
| Ação ao confirmar | `_confirmAccess()` → abre app nativo | `onDeactivateConfirmed()` + `Navigator.pop()` |
| Botão primário | `dismiss` via canal nativo | `Navigator.pop()` puro |
| Paste no TextField | Bloqueado (`_NoPasteFormatter`) | Bloqueado (`_NoPasteFormatter`) |
| Menu de contexto | Desabilitado (`SizedBox.shrink`) | Desabilitado (`SizedBox.shrink`) |

### `DashboardScreen` — Mudança no `_showRemoveDialog`
```dart
void _showRemoveDialog(String packageName, String appName) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => BlockerScreen(
        packageName: packageName,
        appName: appName,
        mode: BlockerMode.deactivateApp,
        onDeactivateConfirmed: () => _removeApp(packageName),
      ),
    ),
  );
}
```

## Data Model

Nova constante em `app_constants.dart`:
```dart
const String kDeactivationPassword = 'euestousabotandomeuprocessodedetoxedesejocontinuar';
```

## API Endpoints

Não aplicável.

## Technical Decisions

| Decisão | Motivo |
|---|---|
| Reutilizar `BlockerScreen` com enum de modo | Evita duplicação de código (countdown, animações, senha, layout) |
| Senha fixa (não rotativa) para desativação | Senha longa e específica já é o mecanismo de fricção suficiente |
| `_NoPasteFormatter` em ambos os modos | Garante que o usuário precise digitar manualmente em qualquer cenário |
| `contextMenuBuilder` retornando `SizedBox.shrink()` | Remove menu de contexto (cortar/copiar/colar) do TextField |
| `Text` em vez de `SelectableText` no card da senha | Impede seleção e cópia via long press em ambos os modos |
| `FLAG_SECURE` no `BlockerActivity` e `MainActivity` | Bloqueia screenshots e gravações de tela a nível de sistema operacional |

## Testing Strategy

- Abrir Dashboard → tentar remover app → verificar que a tela de bloqueio aparece em modo desativação
- Aguardar countdown → digitar senha errada → verificar erro
- Digitar `euestousabotandomeuprocessodedetoxedesejocontinuar` → verificar que app é removido da lista
- Clicar "Deixa pra lá" → verificar que ação é cancelada e app permanece na lista
- Tentar colar texto no campo de senha → verificar que é bloqueado (ambos os modos)
- Tentar tirar screenshot → verificar que a tela aparece preta/bloqueada
- Verificar que o fluxo normal de abertura de apps (`openApp`) não foi afetado

## Performance Considerations

- Sem impacto: reutilização do widget existente, sem novas dependências

## Security Considerations

- **Paste bloqueado**: `_NoPasteFormatter` rejeita qualquer entrada com mais de 1 caractere de uma vez
- **Menu de contexto desabilitado**: impossibilita copiar/colar via long press
- **Senha não selecionável**: uso de `Text` em vez de `SelectableText` nos cards de senha
- **FLAG_SECURE**: proteção nativa Android contra screenshots, gravação de tela e ferramentas de acessibilidade maliciosas. Aplicado em `BlockerActivity.onCreate()` e `MainActivity.onCreate()`
- A senha de desativação é longa o suficiente para ser um mecanismo de fricção eficaz mesmo sendo visível

## Changes

### Modify the `BlockerScreen` class
**Description:** Adicionar enum `BlockerMode`, classe `_NoPasteFormatter`, e suporte a modo dual via parâmetros opcionais.
**Use as reference the file:** lib/features/blocker/blocker_screen.dart

### Modify the `DashboardScreen` class
**Description:** Substituir `_showRemoveDialog` (AlertDialog simples) por navegação para `BlockerScreen` em modo `deactivateApp`.
**Use as reference the file:** lib/features/dashboard/dashboard_screen.dart

### Modify the `app_constants.dart` file
**Description:** Adicionar constante `kDeactivationPassword`.
**Use as reference the file:** lib/core/constants/app_constants.dart

### Modify the `BlockerActivity.kt` class
**Description:** Adicionar `FLAG_SECURE` no `onCreate` para bloquear screenshots.
**Use as reference the file:** android/app/src/main/kotlin/com/example/detox/BlockerActivity.kt

### Modify the `MainActivity.kt` class
**Description:** Adicionar `FLAG_SECURE` no `onCreate` para bloquear screenshots na tela principal do app.
**Use as reference the file:** android/app/src/main/kotlin/com/example/detox/MainActivity.kt