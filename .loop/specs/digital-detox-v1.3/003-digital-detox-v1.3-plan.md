# Plan Specification: Digital Detox v1.3 — Incrementos e Melhorias

## Goal
Implementar melhorias de UX/segurança e novas funcionalidades na tela de bloqueio, tela de permissões e onboarding do app Detox Digital.

## Milestones

### Milestone 1: Sistema de Senhas Rotativas
- Substituir `kConfirmationPassword` (string única) por `kConfirmationPasswords` (lista de 6 senhas)
- Lógica de sorteio de senha aleatória a cada exibição da tela de bloqueio
- Senha sorteada exibida de forma fixa e visível na tela (não como placeholder)
- Campo de texto com `autocorrect: false`, `enableSuggestions: false`, `keyboardType: TextInputType.visiblePassword` para impedir autocomplete sem ocultar o texto

### Milestone 2: UX da Tela de Bloqueio
- Inverter hierarquia dos botões: "Deixa pra lá" (cancelar) como botão primário embaixo; "Conceder exceção" (liberar acesso) como botão secundário acima
- Ação de cancelar fecha tudo (`finishAndRemoveTask`) sem abrir o app Detox
- Remoção de qualquer navegação para o app Detox ao cancelar

### Milestone 3: Tela de Permissões com Auto-Refresh
- Implementar `WidgetsBindingObserver` na `PermissionsScreen`
- Ao retornar ao app (após usuário conceder permissão nas configurações do sistema), re-verificar permissões automaticamente sem precisar clicar em "Atualizar"
- Adicionar texto explicativo sobre "Configurações restritas" do Android 13+ para acessibilidade

### Milestone 4: Onboarding de Permissões
- Na primeira abertura do app, redirecionar automaticamente para a `PermissionsScreen`
- Usar `SharedPreferences` (via `StorageService`) para persistir flag de onboarding concluído
- Após todas as permissões concedidas, redirecionar para o Dashboard

### Milestone 5: Expansão das Frases Motivacionais
- Triplicar a lista de frases: de ~30 para ~90 frases únicas em português
- Manter variabilidade e alinhamento temático com detox digital

### Milestone 6: Build e Documentação
- Build APK v1.3
- Atualizar especificações (bus-spec, tech-spec, tasks-list)

## Dependencies
- Todas as mudanças são isoladas em camadas Flutter/Dart; sem alterações nativas Kotlin necessárias (exceto possível ajuste no `BlockerActivity` para o cancel fechar corretamente)
- `WidgetsBindingObserver` disponível no SDK Flutter sem dependências adicionais

## Risks
- **Android 13+ Restricted Settings**: não é possível abrir programaticamente a tela de "Permitir configurações restritas" — apenas orientação textual ao usuário
- **Clipboard**: senhas rotativas reduzem (mas não eliminam) o risco de a senha estar no clipboard — aceitável para o contexto do app