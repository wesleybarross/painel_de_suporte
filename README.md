# Painel de Suporte 2.0

Painel em lote (`.bat`) para suporte técnico no Windows, organizado por categorias.

## Como usar

1. Baixe `painel_de_suporte.bat`.
2. Para ações de reparo, clique com o botão direito e escolha **Executar como administrador**.
3. Escolha a categoria no menu.

## Novidades da 2.0

- Menu por categorias: Resumo, Diagnóstico, Rede, Reparo, Impressoras, Segurança, Relatório, winget e Administração.
- **Resumo do computador**: modelo, Windows/build, processador, memória, disco e tempo ligado.
- **Relatório para chamado** em TXT na Área de Trabalho, sem número de série.
- **Administração** com senha criada no primeiro uso e guardada somente no computador, como hash com salt em `%ProgramData%\PainelSuporte`. Nenhuma senha fica no código.
- Ações perigosas pedem confirmação forte (`SIM`); reparo guiado cria ponto de restauração antes de DISM + SFC.
- Sem `wmic` (usa PowerShell/CIM), sem download automático e sem executar arquivo baixado.
- Log local das ações em `%ProgramData%\PainelSuporte\painel.log`.
- Cor do painel salva na configuração local.

## Segurança

- Não coloque senha dentro do script: o repositório é público.
- O relatório contém nome do PC, usuário e IP. Revise antes de anexar a um chamado.
- A verificação de nova versão apenas abre a página de releases no GitHub; nada é baixado ou executado automaticamente.

## Requisitos

Windows 10/11 com PowerShell. O `winget` é opcional.
