# Task List — Deactivation Blocker

## Spec: deactivation-blocker
## Objetivo
Implementar fricção ao tentar desativar um app monitorado no dashboard, reutilizando a lógica existente do `BlockerScreen`. Adicionalmente, impedir cópia de senha e captura de tela em toda a aplicação.

---

## Tasks

### T1 — Adicionar constante da senha de desativação ✅
**Arquivo:** `lib/core/constants/app_constants.dart`
- [x] Adicionar constante `kDeactivationPassword = 'euestousabotandomeuprocessodedetoxedesejocontinuar'`

---

### T2 — Refatorar `BlockerScreen` para suportar modo "desativação" ✅
**Arquivo:** `lib/features/blocker/blocker_screen.dart`
- [x] Adicionar enum `BlockerMode { openApp, deactivateApp }` no topo do arquivo
- [x] Adicionar classe `_NoPasteFormatter` para bloquear paste em campos de senha
- [x] Adicionar parâmetro `BlockerMode mode = BlockerMode.openApp` no construtor
- [x] Adicionar parâmetro opcional `VoidCallback? onDeactivateConfirmed` no construtor
- [x] Getter `_isDeactivationMode` para leitura limpa do modo ativo
- [x] Quando `isDeactivationMode == true`:
  - [x] Header: "Você está desativando {appName}"
  - [x] Usar `kDeactivationPassword` como senha fixa (não rotativa)
  - [x] Exibir a senha visível na tela (em vermelho, não selecionável via `Text` em vez de `SelectableText`)
  - [x] Alterar texto do botão secundário para "Desativar este app" (cor vermelha)
  - [x] Ao confirmar senha correta: chamar `onDeactivateConfirmed()` e `Navigator.pop()`
  - [x] `_goBack()` usa `Navigator.pop()` simples (sem canal nativo)
- [x] Aplicar `_NoPasteFormatter` e `contextMenuBuilder` em **ambos os modos** para impedir colar

---

### T3 — Modificar `DashboardScreen` para usar o blocker ao remover app ✅
**Arquivo:** `lib/features/dashboard/dashboard_screen.dart`
- [x] Importar `blocker_screen.dart`
- [x] Substituir `_showRemoveDialog` (AlertDialog simples) por navegação para `BlockerScreen`
- [x] Navegar para `BlockerScreen(mode: BlockerMode.deactivateApp, onDeactivateConfirmed: () => _removeApp(packageName), ...)`
- [x] `_removeApp` existente não foi alterado

---

### T4 — Bloquear captura de tela nas Activities nativas ✅
**Arquivo:** `android/app/src/main/kotlin/com/example/detox/BlockerActivity.kt`
- [x] Adicionar `window.setFlags(FLAG_SECURE, FLAG_SECURE)` no `onCreate`

**Arquivo:** `android/app/src/main/kotlin/com/example/detox/MainActivity.kt`
- [x] Adicionar `window.setFlags(FLAG_SECURE, FLAG_SECURE)` no `onCreate`
- [x] Importar `android.view.WindowManager` e `android.os.Bundle`

---

### T5 — Testes manuais
- [x] App bloqueado → usuário abre o Detox → tenta desativar → blocker aparece com modo desativação
- [x] Digitar senha errada → erro exibido
- [x] Digitar `euestousabotandomeuprocessodedetoxedesejocontinuar` → app removido da lista
- [x] Clicar "Deixa pra lá" → tela fecha, app continua na lista
- [x] Fluxo normal de abertura de app bloqueado → não foi afetado
- [x] Tentativa de paste no campo de senha → bloqueada em ambos os modos
- [x] Screenshot/gravação de tela → bloqueada pelo FLAG_SECURE

---

## Arquivos Impactados

| Arquivo | Tipo de Mudança |
|---|---|
| `lib/core/constants/app_constants.dart` | Adição de constante `kDeactivationPassword` |
| `lib/features/blocker/blocker_screen.dart` | Refatoração dual-mode + anti-paste + display não-selecionável |
| `lib/features/dashboard/dashboard_screen.dart` | Substituição do AlertDialog por BlockerScreen em modo deactivateApp |
| `android/.../BlockerActivity.kt` | FLAG_SECURE no onCreate |
| `android/.../MainActivity.kt` | FLAG_SECURE no onCreate |