# Business Specification: Bloqueio de Desativação de Apps

## Goal
Impedir que o usuário burle o sistema de detox desativando apps diretamente dentro do Detox Digital. Atualmente, o usuário pode desativar o Instagram (por exemplo) pelo próprio app Detox, contornando a tela de bloqueio que exigiria senha. A solução é aplicar uma barreira de fricção equivalente à tela de bloqueio também no momento da desativação.

## User Stories

- **Como usuário em processo de detox**, quero que seja difícil desativar um app monitorado acidentalmente, para que meu comprometimento seja mantido.
- **Como usuário consciente**, quero poder desativar um app se realmente necessário, mas precisar confirmar com uma senha específica que reforce minha consciência da sabotagem.
- **Como usuário**, quero poder cancelar a ação de desativação facilmente ("Deixa pra lá"), mantendo o app na lista de monitorados.

## Specific Requirements

1. Ao tentar desativar/remover um app da lista de monitorados (no Dashboard), em vez do simples `AlertDialog` de confirmação atual, deve aparecer uma tela de bloqueio com:
   - Contador regressivo de 10 segundos (igual ao `BlockerScreen`)
   - A senha de sabotagem exibida na tela para o usuário digitar manualmente: `"euestousabotandomeuprocessodedetoxedesejocontinuar"`
   - Botão primário **"Deixa pra lá"** — cancela a ação, mantém o app monitorado
   - Botão secundário **"Desativar este app"** — confirma a desativação (remove o app da lista) após senha correta
2. A senha de desativação é **fixa** e diferente das senhas rotativas de acesso (`kConfirmationPasswords`).
3. O contador e o campo de senha devem reutilizar a lógica e visual do `BlockerScreen` existente, evitando duplicação de código.
4. O botão "Deixa pra lá" deve funcionar sem necessidade de senha ou espera — cancela imediatamente.
5. O botão "Desativar este app" só é habilitado após o contador zerar e a senha correta ser digitada.
6. **Nenhuma senha pode ser copiada/colada** — nem na tela de desativação nem na tela de bloqueio normal. O usuário é obrigado a digitar manualmente, reforçando a fricção intencional.
7. **Screenshots e gravações de tela são bloqueadas** em todo o app (via `FLAG_SECURE` do Android), impedindo que o conteúdo da senha seja capturado por ferramentas externas.

## Visual Design

- Reutilizar o layout do `BlockerScreen` como base visual
- Adaptar textos:
  - Header: "Você está desativando [NomeApp]"
  - Instrução da senha: "Digite a senha especial para desativar:"
  - A senha exibida na cor de erro (vermelho) para reforçar o caráter de alerta
- Botão primário (destaque): **"Deixa pra lá"** (cancela, sem senha)
- Botão secundário (outline vermelho): **"Desativar este app"** (confirma desativação, requer senha)

## Existing Code to Leverage

- **`BlockerScreen`** (`lib/features/blocker/blocker_screen.dart`) — lógica de countdown, animações, campo de senha, botões. Reutilizada via enum `BlockerMode` com parâmetros opcionais.
- **`StorageService.removeBlockedApp()`** (`lib/core/services/storage_service.dart`) — método existente para remover app da lista.
- **`DashboardScreen._showRemoveDialog()`** (`lib/features/dashboard/dashboard_screen.dart`) — substituído pela navegação para `BlockerScreen` em modo desativação.
- **`kCountdownSeconds`** e **`AppTheme`** — constantes e tema reutilizados diretamente.
- **`BlockerActivity.kt`** e **`MainActivity.kt`** — activities nativas onde `FLAG_SECURE` foi aplicado.

## Out of Scope

- Não alterar o fluxo de bloqueio de acesso aos apps (BlockerScreen permanece igual, exceto pelas melhorias de anti-paste).
- Não adicionar senha de sabotagem às senhas rotativas (`kConfirmationPasswords`).
- Não implementar funcionalidade de iOS (app é Android-only por enquanto).
- Não exigir senha para adicionar novos apps à lista de monitorados.