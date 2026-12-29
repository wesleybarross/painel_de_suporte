# Changelog

## 2.3.1

- Correção do tamanho da letra, que não funcionava no Windows Terminal: lá quem controla a fonte é o perfil, não a janela. O painel agora detecta o ambiente; no Windows Terminal cria um perfil próprio **Painel de Suporte** (fragmento em `%LOCALAPPDATA%\Microsoft\Windows Terminal\Fragments\PainelSuporte`, sem tocar nas configurações do usuário) com o tamanho salvo e reabre nele, fechando a janela antiga só depois que a nova confirma a abertura. Trocar o tamanho em Administração aplica na hora do mesmo jeito, e reabrir como administrador (tecla A) mantém a letra escolhida.
- No console clássico, a fonte é aplicada conferindo o retorno do Windows (mantendo a fonte atual e mudando só o tamanho, com alternativa Consolas). A tela de tamanho da letra mostra o tamanho atual, confirma quando aplicou e, se falhar, diz o motivo e a alternativa (`Ctrl` + `+`).

## 2.3.0

- Reparo: novo **PC leve (otimização)** com RAM livre na tela — ver quem consome RAM (processos agrupados), desligar programa da inicialização um por vez com confirmação `SIM` (registro e pastas de Inicialização, do usuário e da máquina), desligar aplicativos em segundo plano e efeitos visuais leves.
- Reversível: manifesto de backup em `%LOCALAPPDATA%\PainelSuporte\otimizacao\manifesto.json` gravado antes de qualquer mudança, atalhos movidos para backup (nunca apagados) e opção **Restaurar tudo** com relatório do que voltou ou falhou. Otimizar de novo não sobrescreve o valor original guardado.
- Proteção: itens de segurança/antivírus, drivers, rede/VPN, áudio e impressão são recusados; itens da máquina pedem Administrador (tecla A do menu principal); nenhum serviço, antivírus, Windows Update, rede, impressora ou memória virtual é alterado. Desligar da inicialização só faz efeito após reiniciar.

## 2.2.0

- Rede: ver DHCP (adaptador, servidor, IP, gateway, DNS e concessão), testar servidor e porta com entrada validada e Wi-Fi/cabo (rede conectada, sinal e velocidade do link).
- Resumo: copiar resumo curto para colar no chamado. Relatório: atendimento rápido em 1 clique (relatório em arquivo + resumo copiado). Diagnóstico completo também salva o resultado em TXT na Área de Trabalho.
- Diagnóstico: pastas que mais ocupam espaço (somente leitura), Windows Update (últimas atualizações, última busca e pendentes), ferramentas rápidas, programa travado com confirmação forte e proteção a processos do sistema, e hora do computador com sincronização.
- Programas (winget): buscar programa instalado pelo nome.
- Menu principal: tecla A reabre o painel como administrador (UAC), sem fechar a janela atual se a nova não abrir.

## 2.1.0

- Letra grande ao abrir, com tamanho ajustável em Administração (normal, grande, muito grande) e janela maior.
- Diagnóstico completo em 1 clique; drivers com erro, programas de inicialização, reinicialização pendente, dispositivos USB, processos mais pesados e saúde detalhada de disco e bateria.
- Rede: latência e estabilidade sem baixar arquivos. Impressoras: trabalhos na fila e impressora padrão. Segurança: firewall e administradores locais. Reparo: Limpeza de disco e espaço liberado nos temporários. winget: programas instalados.
- Relatório para chamado mais completo, com aviso quando alguma seção falha.
- Correções: cancelar não executa mais a ação seguinte; submenus voltam para a própria categoria; configuração inválida não quebra a abertura; cor e tamanho da letra não apagam um ao outro; trocar a senha não apaga a antiga antes de definir a nova; dados locais saem de `ProgramData` (erro de permissão sem administrador) com migração automática da senha e da configuração da 2.0; senha da Administração com PBKDF2 e confirmação; arquivo com quebras de linha do Windows (CRLF).

## 2.0.0

- Menu reorganizado por categorias.
- Resumo do computador e relatório para chamado.
- Administração com senha local (hash com salt), log e cor salva.
- Confirmação forte nas ações perigosas e ponto de restauração no reparo guiado.
- Remoção de senha do código, de `wmic`, de download automático e de execução de arquivo baixado.
