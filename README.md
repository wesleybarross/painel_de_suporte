# Painel de Suporte 2.3.1

Painel em lote (`.bat`) para suporte técnico no Windows, organizado por categorias.

## Como usar

1. Baixe `painel_de_suporte.bat`.
2. Para ações de reparo, clique com o botão direito e escolha **Executar como administrador**.
3. Escolha a categoria no menu. Ao terminar uma opção, o painel volta para a mesma categoria. A tecla **A** no menu principal reabre o painel como administrador.

A letra já abre grande. Para mudar: **Administração > Tamanho da letra** (normal, grande ou muito grande); a troca vale na hora e fica salva. No Windows Terminal, o painel cria um perfil próprio chamado **Painel de Suporte** (arquivo em `%LOCALAPPDATA%\Microsoft\Windows Terminal\Fragments\PainelSuporte`, sem alterar suas configurações) e reabre nele com o tamanho escolhido. Se algo falhar, a tela avisa o motivo; `Ctrl` + `+` aumenta a letra na hora como alternativa.

## Categorias

- **Resumo do computador**: fabricante, modelo, Windows/build, processador, memória, disco, IP, tempo ligado, reinicialização pendente e copiar resumo curto para colar no chamado.
- **Diagnóstico**: diagnóstico completo em 1 clique (salva o resultado em TXT na Área de Trabalho), discos e saúde detalhada (SSD/NVMe), memória/CPU e processos mais pesados, bateria e saúde da bateria, erros recentes, serviços, unidades mapeadas/proxy, drivers com erro, programas que iniciam com o Windows, reinicialização pendente, dispositivos USB, pastas que mais ocupam espaço (somente leitura), Windows Update (últimas atualizações e pendentes), ferramentas rápidas, programa travado (fecha com confirmação, recusando processos do sistema) e hora do computador (ver e sincronizar).
- **Rede**: IP, teste de gateway/internet/DNS, limpar cache DNS, renovar IP, reset de rede, latência/estabilidade sem baixar arquivos, ver DHCP (servidor, concessão e vencimento), testar servidor e porta e Wi-Fi/cabo (rede, sinal e velocidade do link).
- **Reparo do Windows**: DISM + SFC guiado com ponto de restauração, temporários (com espaço liberado), reset do Windows Update, CHKDSK, ponto de restauração, gpupdate, Limpeza de disco e **PC leve (otimização)**: ver quem consome RAM, desligar programa da inicialização (um por vez, com confirmação), desligar aplicativos em segundo plano, efeitos visuais leves e **Restaurar tudo**. Itens de segurança, drivers, rede, áudio e impressão não são desligados; nada de serviços, antivírus, Windows Update ou memória virtual.
- **Impressoras**: lista e impressora padrão, trabalhos na fila, reiniciar spooler e limpar fila.
- **Segurança**: status do Defender, verificação rápida, assinaturas, firewall e administradores locais.
- **Relatório para chamado**: TXT na Área de Trabalho com resumo, discos, processos, drivers com erro, inicialização, impressoras, antivírus, firewall e erros recentes. Sem número de série. **Atendimento rápido** gera o relatório e copia o resumo curto para a área de transferência em 1 clique.
- **Programas (winget)**: atualizações disponíveis, atualizar tudo, programas instalados e buscar programa instalado pelo nome.
- **Administração**: senha criada no primeiro uso e guardada somente no computador, como hash forte (PBKDF2) em `%LOCALAPPDATA%\PainelSuporte`. Nenhuma senha fica no código. Também concentra log, cor, tamanho da letra e verificação de nova versão.

## Segurança

- Não coloque senha dentro do script: o repositório é público.
- Ações perigosas pedem confirmação forte (`SIM`) e, quando necessário, Administrador do Windows.
- Sem `wmic` (usa PowerShell/CIM), sem download automático e sem executar arquivo baixado.
- O relatório contém nome do PC, usuário e IP. Revise antes de anexar a um chamado.
- A verificação de nova versão apenas abre a página de releases no GitHub; nada é baixado ou executado automaticamente.
- Log local das ações em `%LOCALAPPDATA%\PainelSuporte\painel.log`.
- A otimização grava um manifesto de backup em `%LOCALAPPDATA%\PainelSuporte\otimizacao\manifesto.json` antes de qualquer mudança; atalhos desligados são movidos para a pasta de backup, nunca apagados. **Restaurar tudo** desfaz o que a otimização fez.

## Requisitos

Windows 10/11 com PowerShell. O `winget` é opcional.
