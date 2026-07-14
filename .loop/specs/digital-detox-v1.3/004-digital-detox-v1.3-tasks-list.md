# Task List — Digital Detox v1.3

## Status: ✅ CONCLUÍDO

---

## Tarefas Implementadas

### T1 — app_constants.dart: Lista de senhas e chave de onboarding
- [x] Substituir `kConfirmationPassword` (string única) por `kConfirmationPasswords` (lista de 6 senhas)
- [x] Adicionar constante `kOnboardingDoneKey` para controle de onboarding
- [x] Manter `kConfirmationPassword` como deprecated para compatibilidade

**Arquivo:** `lib/core/constants/app_constants.dart`

**Senhas adicionadas:**
1. mecomprometoausarpouquinhohumano
2. vouficarpoucotempoaquihumano
3. fareialgoimportanteerapidohumano
4. estoudiminuindoomeuusodetelahumano
5. comoeuodeiodigitarsenhashumano
6. euprecisomuitofazeralgoaquihumano

---

### T2 — motivational_phrases.dart: Triplicar frases
- [x] Expandir de 30 para 90 frases motivacionais únicas
- [x] Organizar em 3 blocos temáticos
- [x] Manter estilo e tom das frases originais

**Arquivo:** `lib/core/constants/motivational_phrases.dart`

---

### T3 — blocker_screen.dart: Senha aleatória, campo sem autocomplete, botões invertidos
- [x] Selecionar senha aleatória da lista `kConfirmationPasswords` no `initState`
- [x] Exibir senha selecionada em caixa fixa e visível (sem placeholder)
- [x] Campo de entrada com `autocorrect: false`, `enableSuggestions: false`, `keyboardType: TextInputType.visiblePassword`
- [x] Remover botão "Cancelar — voltar ao início" do final
- [x] Botão primário (ElevatedButton) "Deixa pra lá" → fechar/cancelar
- [x] Botão secundário (OutlinedButton) "Conceder exceção" → liberar acesso (acima do primário)

**Arquivo:** `lib/features/blocker/blocker_screen.dart`

---

### T4 — permissions_screen.dart: Auto-refresh + onboarding + dica de configurações restritas
- [x] Adicionar `WidgetsBindingObserver` para auto-refresh ao retornar das configurações do sistema
- [x] Remover `await Future.delayed` nas funções de abertura de configurações
- [x] Adicionar parâmetro `isOnboarding` para modo de boas-vindas
- [x] Mostrar header com logo e texto de boas-vindas quando `isOnboarding: true`
- [x] AppBar sem botão voltar no modo onboarding
- [x] Botão "Começar o Detox!" ao concluir onboarding; "Configurar depois" como escape
- [x] Texto de acessibilidade inclui dica sobre "Configurações restritas" (3 pontos → Permitir configurações restritas)

**Arquivo:** `lib/features/permissions/permissions_screen.dart`

---

### T5 — storage_service.dart: Adicionar getBool/setBool genéricos
- [x] Adicionar método `getBool(String key)` síncrono
- [x] Adicionar método `setBool(String key, bool value)` assíncrono

**Arquivo:** `lib/core/services/storage_service.dart`

---

### T6 — main.dart: Onboarding na primeira abertura
- [x] Verificar `kOnboardingDoneKey` no `main()` antes de iniciar o app
- [x] Rota inicial `/onboarding` se primeira vez, `/` se já configurado
- [x] Criar widget `_OnboardingWrapper` que marca onboarding como concluído
- [x] Rota `/onboarding` registrada no `onGenerateRoute`
- [x] Ao fechar onboarding, navegar para `/` via `pushReplacementNamed`

**Arquivo:** `lib/main.dart`

---

### T7 — Build APK v1.3
- [x] `flutter build apk --debug` → ✅ `build/app/outputs/flutter-apk/app-debug.apk`

---

## Resumo das Mudanças v1.3

| Área | Mudança |
|------|---------|
| Senha | Lista de 6 senhas rotativas; exibida fixo na tela |
| Campo senha | Visível, sem autocomplete/sugestões (`visiblePassword`) |
| Botões bloqueio | "Deixa pra lá" primário (cancelar); "Conceder exceção" secundário |
| Frases motivacionais | Expandidas de 30 → 90 frases únicas |
| Permissões | Auto-refresh via `WidgetsBindingObserver` ao retornar do sistema |
| Permissões | Dica inline sobre "Configurações restritas" no card de Acessibilidade |
| Onboarding | Tela de boas-vindas na primeira abertura com guia de permissões |