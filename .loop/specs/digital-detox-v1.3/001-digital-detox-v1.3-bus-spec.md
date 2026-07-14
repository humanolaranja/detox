# Business Specification: Digital Detox v1.3

## Goal
Incrementar o app de detox digital com melhorias de UX/segurança na tela de bloqueio, onboarding de permissões na primeira abertura, auto-refresh de permissões e expansão das frases motivacionais.

## User Stories

- **US-01**: Como usuário, quero que a senha exibida na tela de bloqueio seja diferente a cada vez, para que eu não possa memorizá-la facilmente e precise digitá-la conscientemente.
- **US-02**: Como usuário, quero ver a senha exigida de forma clara e fixa na tela, sem precisar adivinhá-la.
- **US-03**: Como usuário, quero que o campo de senha não sugira autocomplete/histórico de teclado, para que o preenchimento seja manual e consciente.
- **US-04**: Como usuário, quero que o botão principal da tela de bloqueio seja "Deixa pra lá" (cancelar), pois essa deve ser a ação incentivada.
- **US-05**: Como usuário, quero que ao instalar o app pela primeira vez, ele me guie automaticamente para conceder as permissões necessárias.
- **US-06**: Como usuário, quero que após conceder a permissão de uso de apps e retornar ao app, a tela de permissões atualize automaticamente sem precisar clicar em "Atualizar".
- **US-07**: Como usuário, quero ver mais variedade de frases motivacionais (aproximadamente 90) para que as mensagens não se repitam com frequência.

## Specific Requirements

### Tela de Bloqueio (BlockerScreen)
- Selecionar aleatoriamente uma senha da lista de 6 senhas a cada abertura
- Exibir a senha selecionada de forma visível e fixa na tela (não como placeholder)
- Campo de texto sem autocomplete, sem sugestões de teclado, sem correção automática
- Botão primário (destaque visual maior): **"Deixa pra lá"** → fecha tudo sem abrir o Detox
- Botão secundário (menor): **"Conceder exceção"** → campo de senha + ação de confirmar
- O botão cancelar deve aparecer ABAIXO do botão de exceção

### Lista de Senhas
```
mecomprometoausarpouquinhohumano
vouficarpoucotempoaquihumano
fareialgoimportanteerapidohumano
estoudiminuindoomeuusodetelahumano
comoeuodeiodigitarsenhashumano
euprecisomuitofazeralgoaquihumano
```

### Onboarding de Permissões
- Na primeira abertura do app, redirecionar automaticamente para a tela de permissões
- Usar SharedPreferences para detectar se é a primeira vez
- Após conceder todas as permissões, não exibir o onboarding novamente

### Auto-refresh de Permissões
- Detectar quando o usuário retorna de configurações do sistema usando `WidgetsBindingObserver`
- Chamar `_checkPermissions()` automaticamente ao retornar (evento `AppLifecycleState.resumed`)
- Remover a necessidade de clicar manualmente no botão "Atualizar"

### Frases Motivacionais
- Expandir de 30 para ~90 frases únicas em português
- Manter o estilo reflexivo, encorajador e sem julgamento

## Visual Design
- Botão "Deixa pra lá": estilo primário (preenchido, cor de destaque), posicionado abaixo
- Botão "Conceder exceção": estilo secundário (contorno/outline), posicionado acima
- Senha exibida em container destacado (card com borda) antes do campo de digitação
- Campo de senha: `keyboardType: KeyboardType.visiblePassword` ou equivalente sem autocomplete

## Existing Code to Leverage
- `lib/features/blocker/blocker_screen.dart` — tela atual de bloqueio a ser modificada
- `lib/core/constants/app_constants.dart` — adicionar lista `kConfirmationPasswords`
- `lib/core/constants/motivational_phrases.dart` — expandir lista de frases
- `lib/features/permissions/permissions_screen.dart` — adicionar WidgetsBindingObserver
- `lib/main.dart` — lógica de onboarding na primeira abertura

## Out of Scope
- Configuração de "configurações restritas" do Android (limitação do sistema operacional, sem solução programática direta)
- Suporte a iOS nesta versão