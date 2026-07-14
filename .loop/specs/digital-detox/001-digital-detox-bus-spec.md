# Business Specification: Digital Detox App — v1.2

## Goal
App Android para auxiliar no detox digital, restringindo o acesso a aplicativos escolhidos pelo usuário, com tela motivacional, contador regressivo, senha de confirmação e redirecionamento seguro para o app após liberação.

## User Stories

- **US01** — Como usuário, quero bloquear apps específicos para reduzir meu tempo de tela.
- **US02** — Como usuário, quero ver uma frase motivacional ao tentar abrir um app bloqueado.
- **US03** — Como usuário, quero um contador de 10 segundos antes de poder confirmar acesso.
- **US04** — Como usuário, quero digitar uma senha visível (não oculta) para confirmar acesso.
- **US05** — Como usuário, quero ver quanto tempo de tela já acumulei no app bloqueado hoje.
- **US06** — Como usuário, quero que após digitar a senha o app bloqueado abra automaticamente (sem recentes).
- **US07** — Como usuário, quero ver o ícone e nome correto do app bloqueado na tela de interrupção.
- **US08** — Como usuário, quero que o aviso de permissões só apareça na home quando há permissões pendentes.
- **US09** — Como usuário, quero que a lista de apps para bloquear inclua apps pré-instalados (ex: Google Maps).
- **US10** — Como usuário, quero que o app abra diretamente na home sem solicitar permissões ao iniciar pela primeira vez.
- **US11** — Como usuário, quero que após liberar o acesso com senha, o bloqueio não dispare novamente imediatamente (janela de 5 minutos).
- **US12** — Como usuário, quero que se eu sair da tela de bloqueio sem digitar a senha (via recentes/home), o app bloqueado não fique acessível pelo multitarefa.

## Specific Requirements

1. **Interceptação via AccessibilityService**: detectar abertura de apps bloqueados e exibir tela de bloqueio
2. **Tela de bloqueio**: frase motivacional aleatória, ícone + nome do app, tempo de tela de hoje, countdown 10s, campo de senha visível (não oculto), botão cancelar
3. **Senha**: `mecomprometoausarpouquinhohumano` — campo de texto normal (sem bolinhas)
4. **Após senha correta**: janela de permissão de 5 min gravada em SharedPreferences; `BlockerActivity` faz `startActivity` para o app e `finishAndRemoveTask`
5. **Segurança via onPause**: se o usuário sair da BlockerActivity sem confirmar senha, `finishAndRemoveTask` é chamado — impedindo acesso pelo multitarefa
6. **Lista de apps**: inclui apps de sistema (`excludeSystemApps: false`), apenas launchable
7. **Home sem redirecionamento**: nenhum app pré-bloqueado; sem verificação de permissões automática ao iniciar
8. **Banner de permissões**: aparece apenas quando há permissões pendentes (verificado via MethodChannel)

## Visual Design

- Tema escuro com accent laranja (#FF7043)
- Logo do app no topo da tela de bloqueio
- Ícone do app bloqueado ao lado do nome
- Campo de senha visível (obscureText: false), sem ícone de olho

## Existing Code to Leverage

- `DetoxAccessibilityService.kt` — intercepta eventos e verifica janela de permissão
- `BlockerActivity.kt` — onPause fecha task se senha não foi confirmada
- `BlockerScreen.dart` — campo de texto visível, chama `confirmAccess` no blockerChannel
- `DashboardScreen.dart` — banner condicional de permissões
- `SettingsScreen.dart` — lista todos os apps launchable incluindo sistema
- `StorageService.dart` — sem apps padrão pré-configurados

## Out of Scope

- Suporte a iOS
- Sincronização em nuvem
- Estatísticas históricas de uso