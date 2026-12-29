@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul
title Painel de Suporte 2.2
set "VERSAO=2.2.0"
set "PAINEL=%~f0"
rem Pasta local do usuario: nao exige administrador e evita erro de permissao
rem que acontecia ao gravar em ProgramData sem elevacao.
set "BASE=%LOCALAPPDATA%\PainelSuporte"
set "BASE_ANTIGA=%ProgramData%\PainelSuporte"
set "LOG=%BASE%\painel.log"
set "ADMIN_FILE=%BASE%\administracao.hash"
set "CONFIG=%BASE%\config.ini"
if not exist "%BASE%" mkdir "%BASE%" >nul 2>&1
rem Migracao da 2.0: aproveita senha da Administracao e configuracao antigas.
if not exist "%ADMIN_FILE%" if exist "%BASE_ANTIGA%\administracao.hash" copy /y "%BASE_ANTIGA%\administracao.hash" "%ADMIN_FILE%" >nul 2>&1
if not exist "%CONFIG%" if exist "%BASE_ANTIGA%\config.ini" copy /y "%BASE_ANTIGA%\config.ini" "%CONFIG%" >nul 2>&1
set "COR=0B"
set "FONTE=grande"
if exist "%CONFIG%" for /f "usebackq tokens=1,2 delims==" %%A in ("%CONFIG%") do (
    if /i "%%A"=="cor" set "COR=%%B"
    if /i "%%A"=="fonte" set "FONTE=%%B"
)
rem Validacao: valor invalido na configuracao nao pode quebrar a abertura.
set "COR_OK="
for %%C in (07 0A 0B 0E 0F 1F 2F) do if /i "%COR%"=="%%C" set "COR_OK=1"
if not defined COR_OK set "COR=0B"
if /i "%FONTE%"=="normal" goto fonte_definida
if /i "%FONTE%"=="grande" goto fonte_definida
if /i "%FONTE%"=="muito" goto fonte_definida
set "FONTE=grande"
:fonte_definida
color %COR%
call :aplicar_fonte
call :log "Painel iniciado - versao %VERSAO%"

:menu
cls
echo ============================================================
echo   PAINEL DE SUPORTE %VERSAO%
echo   Computador: %COMPUTERNAME%   Usuario: %USERNAME%
echo ============================================================
echo.
echo   1  Resumo do computador
echo   2  Diagnostico
echo   3  Rede
echo   4  Reparo do Windows
echo   5  Impressoras
echo   6  Seguranca
echo   7  Relatorio para chamado
echo   8  Atualizacoes de programas (winget)
echo   9  Administracao
echo   A  Reabrir como administrador (novo)
echo   0  Sair
echo.
echo   Letra pequena? Administracao ^> Tamanho da letra.
echo.
choice /c 123456789A0 /n /m "Escolha uma opcao: "
set "OP=%errorlevel%"
if "%OP%"=="1" goto resumo
if "%OP%"=="2" goto diagnostico
if "%OP%"=="3" goto rede
if "%OP%"=="4" goto reparo
if "%OP%"=="5" goto impressoras
if "%OP%"=="6" goto seguranca
if "%OP%"=="7" goto relatorio
if "%OP%"=="8" goto winget
if "%OP%"=="9" goto admin_login
if "%OP%"=="10" goto reabrir_admin
if "%OP%"=="11" goto sair
goto menu

:resumo
set "RETORNO=resumo"
cls
echo ================= RESUMO DO COMPUTADOR =================
echo  1  Ver resumo
echo  2  Copiar resumo para chamado (novo)
echo  0  Voltar
echo.
choice /c 120 /n /m "Escolha: "
set "OP=%errorlevel%"
if "%OP%"=="1" goto resumo_ver
if "%OP%"=="2" goto resumo_copiar
if "%OP%"=="3" goto menu
goto resumo

:resumo_ver
cls
echo ================= RESUMO DO COMPUTADOR =================
call :ps_resumo
set "CODR=%errorlevel%"
echo.
call :ps_pendente
call :resultado "Resumo do computador" %CODR%
goto voltar_sub

:resumo_copiar
cls
echo ============ COPIAR RESUMO PARA CHAMADO ============
call :ps_copiar_resumo
set "COD=%errorlevel%"
call :resultado "Resumo copiar chamado" %COD%
goto voltar_sub

:diagnostico
set "RETORNO=diagnostico"
cls
echo ================= DIAGNOSTICO =================
echo  A  Diagnostico completo em 1 clique (salva em arquivo)
echo.
echo  1  Discos e saude detalhada
echo  2  Memoria, CPU e processos mais pesados
echo  3  Bateria e saude da bateria
echo  4  Erros recentes do Windows
echo  5  Servicos importantes
echo  6  Unidades mapeadas e proxy
echo  7  Drivers e dispositivos com erro (novo)
echo  8  Programas que iniciam com o Windows (novo)
echo  9  Reinicializacao pendente (novo)
echo  B  Dispositivos USB conectados
echo  C  Pastas que mais ocupam espaco (novo)
echo  D  Windows Update (novo)
echo  E  Ferramentas rapidas (novo)
echo  F  Programa travado (fechar com confirmacao) (novo)
echo  G  Hora do computador (novo)
echo  0  Voltar
echo.
choice /c A123456789BCDEFG0 /n /m "Escolha: "
set "OP=%errorlevel%"
if "%OP%"=="1" goto diag_completo
if "%OP%"=="2" goto diag_discos
if "%OP%"=="3" goto diag_memoria
if "%OP%"=="4" goto diag_bateria
if "%OP%"=="5" goto diag_erros
if "%OP%"=="6" goto diag_servicos
if "%OP%"=="7" goto diag_mapeadas
if "%OP%"=="8" goto diag_drivers
if "%OP%"=="9" goto diag_startup
if "%OP%"=="10" goto diag_pendente
if "%OP%"=="11" goto diag_usb
if "%OP%"=="12" goto diag_pastas
if "%OP%"=="13" goto diag_update
if "%OP%"=="14" goto diag_ferramentas
if "%OP%"=="15" goto diag_travado
if "%OP%"=="16" goto diag_hora
if "%OP%"=="17" goto menu
goto diagnostico

:diag_completo
cls
echo ================= DIAGNOSTICO COMPLETO =================
echo Aguarde, coletando informacoes...
call :area_trabalho
for /f %%I in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd-HHmmss"') do set "CARIMBO=%%I"
set "ARQ=%AREA%\diagnostico-suporte-%COMPUTERNAME%-%CARIMBO%.txt"
call :diag_completo_corpo >"%ARQ%" 2>&1
if not exist "%ARQ%" goto diag_completo_sem_arquivo
type "%ARQ%"
echo.
echo Resultado salvo em: %ARQ%
call :log "Diagnostico completo salvo em arquivo"
goto voltar_sub
:diag_completo_sem_arquivo
echo Nao foi possivel salvar o arquivo. Mostrando na tela:
call :diag_completo_corpo
call :log "Diagnostico completo sem arquivo"
goto voltar_sub

:diag_completo_corpo
echo DIAGNOSTICO COMPLETO %VERSAO% - %DATE% %TIME%
echo Computador: %COMPUTERNAME%  Usuario: %USERNAME%
echo.
echo --- Resumo ---
call :ps_resumo
echo.
echo --- Reinicializacao pendente ---
call :ps_pendente
echo.
echo --- Discos ---
call :ps_discos
echo.
echo --- Memoria e CPU ---
call :ps_memoria
echo.
echo --- Processos mais pesados ---
call :ps_top_processos
echo.
echo --- Drivers com erro ---
call :ps_drivers
echo.
echo --- Erros recentes ---
call :ps_erros
echo.
echo --- Servicos importantes ---
call :ps_servicos
echo.
echo --- Antivirus ---
call :ps_defender
echo.
echo Diagnostico completo finalizado.
exit /b 0

:diag_discos
cls
echo ================= DISCOS E SAUDE =================
call :ps_discos
set "COD=%errorlevel%"
call :resultado "Diagnostico discos" %COD%
goto voltar_sub

:diag_memoria
cls
echo ================= MEMORIA E CPU =================
call :ps_memoria
echo.
echo --- Processos que mais usam memoria ---
call :ps_top_processos
set "COD=%errorlevel%"
call :resultado "Diagnostico memoria CPU" %COD%
goto voltar_sub

:diag_bateria
cls
echo ================= BATERIA =================
call :ps_bateria
set "COD=%errorlevel%"
call :resultado "Diagnostico bateria" %COD%
goto voltar_sub

:diag_erros
cls
echo ================= ERROS RECENTES =================
call :ps_erros
set "COD=%errorlevel%"
call :resultado "Diagnostico erros" %COD%
goto voltar_sub

:diag_servicos
cls
echo ================= SERVICOS IMPORTANTES =================
call :ps_servicos
set "COD=%errorlevel%"
call :resultado "Diagnostico servicos" %COD%
goto voltar_sub

:diag_mapeadas
cls
echo ================= UNIDADES MAPEADAS E PROXY =================
net use
echo.
netsh winhttp show proxy
set "COD=%errorlevel%"
call :resultado "Diagnostico mapeadas proxy" %COD%
goto voltar_sub

:diag_drivers
cls
echo ================= DRIVERS COM ERRO =================
call :ps_drivers
set "COD=%errorlevel%"
call :resultado "Diagnostico drivers" %COD%
goto voltar_sub

:diag_startup
cls
echo ============ INICIA COM O WINDOWS ============
call :ps_startup
set "COD=%errorlevel%"
call :resultado "Diagnostico inicializacao" %COD%
goto voltar_sub

:diag_pendente
cls
echo ============ REINICIALIZACAO PENDENTE ============
call :ps_pendente
set "COD=%errorlevel%"
call :resultado "Diagnostico reinicializacao" %COD%
goto voltar_sub

:diag_usb
cls
echo ================= DISPOSITIVOS USB =================
call :ps_usb
set "COD=%errorlevel%"
call :resultado "Diagnostico USB" %COD%
goto voltar_sub

:diag_pastas
cls
echo ============ PASTAS QUE MAIS OCUPAM ESPACO ============
echo Somente leitura: nada sera apagado. Pode demorar um pouco.
echo.
call :ps_pastas
set "COD=%errorlevel%"
call :resultado "Diagnostico pastas espaco" %COD%
goto voltar_sub

:diag_update
cls
echo ================= WINDOWS UPDATE =================
echo Consultando... a busca de pendentes pode demorar.
echo.
call :ps_windows_update
set "COD=%errorlevel%"
call :resultado "Diagnostico Windows Update" %COD%
goto voltar_sub

:diag_ferramentas
cls
echo ================= FERRAMENTAS RAPIDAS =================
echo  1  Gerenciador de dispositivos
echo  2  Servicos do Windows
echo  3  Visualizador de eventos
echo  4  Informacoes do sistema (msinfo32)
echo  0  Voltar
echo.
choice /c 12340 /n /m "Escolha: "
set "OP=%errorlevel%"
if "%OP%"=="1" start "" devmgmt.msc
if "%OP%"=="2" start "" services.msc
if "%OP%"=="3" start "" eventvwr.msc
if "%OP%"=="4" start "" msinfo32.exe
if "%OP%"=="5" goto diagnostico
call :log "Ferramenta rapida opcao %OP%"
goto diag_ferramentas

:diag_travado
cls
echo ================= PROGRAMA TRAVADO =================
call :ps_programa_travado
set "COD=%errorlevel%"
call :resultado "Diagnostico programa travado" %COD%
goto voltar_sub

:diag_hora
cls
echo ================= HORA DO COMPUTADOR =================
echo Hora errada pode quebrar login e acesso a sistemas.
echo.
powershell -NoProfile -Command "'Agora: '+(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')"
echo.
w32tm /query /source 2>nul
w32tm /query /status 2>nul
echo.
echo  1  Sincronizar a hora agora
echo  0  Voltar
echo.
choice /c 10 /n /m "Escolha: "
set "OP=%errorlevel%"
if "%OP%"=="2" goto diagnostico
call :admin_windows
if errorlevel 1 goto voltar_sub
call :confirmar "Sincronizar a hora do computador agora?"
if errorlevel 1 goto voltar_sub
net start w32time >nul 2>&1
w32tm /resync /force
set "COD=%errorlevel%"
powershell -NoProfile -Command "'Hora depois da sincronizacao: '+(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')"
call :resultado "Hora sincronizar" %COD%
goto voltar_sub

:rede
set "RETORNO=rede"
cls
echo ================= REDE =================
echo  1  IP e adaptadores
echo  2  Testar gateway, internet e DNS
echo  3  Limpar cache DNS
echo  4  Renovar IP
echo  5  Reset de rede (requer reiniciar)
echo  6  Latencia e estabilidade da conexao
echo  7  Ver DHCP (novo)
echo  8  Testar servidor e porta (novo)
echo  9  Wi-Fi e cabo (novo)
echo  0  Voltar
echo.
choice /c 1234567890 /n /m "Escolha: "
set "OP=%errorlevel%"
if "%OP%"=="1" goto rede_ip
if "%OP%"=="2" goto rede_teste
if "%OP%"=="3" goto rede_dns
if "%OP%"=="4" goto rede_renovar
if "%OP%"=="5" goto rede_reset
if "%OP%"=="6" goto rede_latencia
if "%OP%"=="7" goto rede_dhcp
if "%OP%"=="8" goto rede_porta
if "%OP%"=="9" goto rede_wifi
if "%OP%"=="10" goto menu
goto rede

:rede_ip
cls
ipconfig /all
set "COD=%errorlevel%"
call :resultado "Rede IP" %COD%
goto voltar_sub

:rede_teste
cls
echo ================= TESTE DE CONEXAO =================
powershell -NoProfile -Command "$g=(Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue | Sort-Object RouteMetric | Select-Object -First 1).NextHop; if($g){'Gateway: '+$g; Test-Connection $g -Count 2 -ErrorAction SilentlyContinue | Select-Object Address,ResponseTime | Format-Table -AutoSize}else{'Gateway nao encontrado.'}; 'Internet (8.8.8.8):'; Test-Connection 8.8.8.8 -Count 2 -ErrorAction SilentlyContinue | Select-Object Address,ResponseTime | Format-Table -AutoSize; 'DNS:'; Resolve-DnsName www.microsoft.com -ErrorAction SilentlyContinue | Select-Object -First 3 Name,IPAddress | Format-Table -AutoSize"
set "COD=%errorlevel%"
call :resultado "Rede teste" %COD%
goto voltar_sub

:rede_dns
cls
ipconfig /flushdns
set "COD=%errorlevel%"
call :resultado "Rede limpar DNS" %COD%
goto voltar_sub

:rede_renovar
cls
call :admin_windows
if errorlevel 1 goto voltar_sub
call :confirmar "Renovar o IP pode derrubar a conexao por alguns segundos."
if errorlevel 1 goto voltar_sub
ipconfig /release
ipconfig /renew
set "COD=%errorlevel%"
call :resultado "Rede renovar IP" %COD%
goto voltar_sub

:rede_reset
cls
call :admin_windows
if errorlevel 1 goto voltar_sub
call :confirmar_forte "Reset de rede: remove configuracoes de rede e exige reiniciar. Wi-Fi salvo pode ser perdido."
if errorlevel 1 goto voltar_sub
netsh winsock reset
set "COD=%errorlevel%"
netsh int ip reset
if errorlevel 1 set "COD=%errorlevel%"
echo.
echo Reinicie o computador para concluir o reset de rede.
call :resultado "Rede reset" %COD%
goto voltar_sub

:rede_latencia
cls
echo ============ LATENCIA E ESTABILIDADE ============
echo Mede o tempo de resposta sem baixar nenhum arquivo.
echo.
powershell -NoProfile -Command "$alvos=@(); $g=(Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue | Sort-Object RouteMetric | Select-Object -First 1).NextHop; if($g){$alvos+=$g}; $alvos+='8.8.8.8'; foreach($a in $alvos){$r=Test-Connection $a -Count 10 -ErrorAction SilentlyContinue; if($r){$m=$r | Measure-Object ResponseTime -Average -Minimum -Maximum; 'Alvo '+$a+': respostas '+$m.Count+'/10, media '+[math]::Round($m.Average)+' ms, minimo '+$m.Minimum+' ms, maximo '+$m.Maximum+' ms'}else{'Alvo '+$a+': sem resposta'}}; $t=Measure-Command {Resolve-DnsName www.microsoft.com -ErrorAction SilentlyContinue | Out-Null}; 'Tempo de consulta DNS: '+[math]::Round($t.TotalMilliseconds)+' ms'"
set "COD=%errorlevel%"
call :resultado "Rede latencia" %COD%
goto voltar_sub

:rede_dhcp
cls
echo ================= DHCP =================
echo Quem entregou o endereco IP deste computador:
echo.
call :ps_dhcp
set "COD=%errorlevel%"
call :resultado "Rede DHCP" %COD%
goto voltar_sub

:rede_porta
cls
echo ============ TESTAR SERVIDOR E PORTA ============
echo Exemplo: servidor da empresa, porta 443 ou 3389.
echo.
call :ps_testar_porta
set "COD=%errorlevel%"
call :resultado "Rede testar porta" %COD%
goto voltar_sub

:rede_wifi
cls
echo ================= WI-FI E CABO =================
call :ps_wifi_cabo
set "COD=%errorlevel%"
call :resultado "Rede wifi cabo" %COD%
goto voltar_sub

:reparo
set "RETORNO=reparo"
cls
echo ================= REPARO DO WINDOWS =================
echo  1  DISM + SFC guiado (com ponto de restauracao)
echo  2  Limpar temporarios do usuario
echo  3  Reset do Windows Update
echo  4  CHKDSK na reinicializacao
echo  5  Criar ponto de restauracao
echo  6  Atualizar politicas de grupo (gpupdate)
echo  7  Limpeza de disco do Windows (cleanmgr)
echo  0  Voltar
echo.
choice /c 12345670 /n /m "Escolha: "
set "OP=%errorlevel%"
if "%OP%"=="1" goto reparo_guiado
if "%OP%"=="2" goto reparo_temp
if "%OP%"=="3" goto reset_update
if "%OP%"=="4" goto reparo_chkdsk
if "%OP%"=="5" goto reparo_ponto
if "%OP%"=="6" goto reparo_gpupdate
if "%OP%"=="7" goto reparo_cleanmgr
if "%OP%"=="8" goto menu
goto reparo

:reparo_guiado
cls
call :admin_windows
if errorlevel 1 goto voltar_sub
call :confirmar "Criar ponto de restauracao e rodar DISM + SFC? Pode demorar."
if errorlevel 1 goto voltar_sub
powershell -NoProfile -Command "try{Checkpoint-Computer -Description 'Painel de Suporte - antes do reparo' -RestorePointType MODIFY_SETTINGS -ErrorAction Stop; 'Ponto de restauracao criado.'}catch{'Nao foi possivel criar o ponto de restauracao: '+$_.Exception.Message; exit 1}"
if not errorlevel 1 goto reparo_dism
call :confirmar "Continuar o reparo mesmo sem ponto de restauracao?"
if errorlevel 1 goto voltar_sub
:reparo_dism
DISM /Online /Cleanup-Image /RestoreHealth
set "E1=%errorlevel%"
sfc /scannow
set "E2=%errorlevel%"
echo.
echo DISM codigo %E1% - SFC codigo %E2%
call :log "Reparo guiado DISM=%E1% SFC=%E2%"
goto voltar_sub

:reparo_temp
cls
call :confirmar "Apagar arquivos temporarios do usuario atual?"
if errorlevel 1 goto voltar_sub
powershell -NoProfile -Command "$antes=(Get-ChildItem $env:TEMP -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; Remove-Item (Join-Path $env:TEMP '*') -Recurse -Force -ErrorAction SilentlyContinue; $depois=(Get-ChildItem $env:TEMP -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; 'Espaco liberado: '+[math]::Round(($antes-$depois)/1MB,1)+' MB. Arquivos em uso foram mantidos.'"
set "COD=%errorlevel%"
call :resultado "Reparo temporarios" %COD%
goto voltar_sub

:reset_update
cls
call :admin_windows
if errorlevel 1 goto voltar_sub
call :confirmar_forte "Resetar Windows Update? Servicos serao parados e o cache sera renomeado."
if errorlevel 1 goto voltar_sub
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1
set "COD=0"
if exist "%SystemRoot%\SoftwareDistribution.old" rmdir /s /q "%SystemRoot%\SoftwareDistribution.old"
if exist "%SystemRoot%\SoftwareDistribution" ren "%SystemRoot%\SoftwareDistribution" SoftwareDistribution.old
if exist "%SystemRoot%\SoftwareDistribution" set "COD=1"
net start bits >nul 2>&1
net start wuauserv >nul 2>&1
if "%COD%"=="1" echo Nao foi possivel renomear o cache. Feche o Windows Update e tente de novo.
call :resultado "Reset Windows Update" %COD%
goto voltar_sub

:reparo_chkdsk
cls
call :admin_windows
if errorlevel 1 goto voltar_sub
call :confirmar_forte "Agendar CHKDSK /f /r no disco C: na proxima reinicializacao? Pode demorar bastante."
if errorlevel 1 goto voltar_sub
echo O Windows vai perguntar se agenda na reinicializacao. Digite S e Enter.
chkdsk C: /f /r
set "COD=%errorlevel%"
call :resultado "Reparo CHKDSK" %COD%
goto voltar_sub

:reparo_ponto
cls
call :admin_windows
if errorlevel 1 goto voltar_sub
call :confirmar "Criar um ponto de restauracao agora?"
if errorlevel 1 goto voltar_sub
powershell -NoProfile -Command "try{Checkpoint-Computer -Description 'Painel de Suporte' -RestorePointType MODIFY_SETTINGS -ErrorAction Stop; 'Ponto de restauracao criado.'}catch{'Nao foi possivel criar: '+$_.Exception.Message; 'Confira se a Protecao do Sistema esta ativada para o disco C.'; exit 1}"
set "COD=%errorlevel%"
call :resultado "Reparo ponto restauracao" %COD%
goto voltar_sub

:reparo_gpupdate
cls
gpupdate /force
set "COD=%errorlevel%"
call :resultado "Reparo gpupdate" %COD%
goto voltar_sub

:reparo_cleanmgr
cls
echo Abrindo a Limpeza de disco do Windows...
start "" cleanmgr /d C:
set "COD=%errorlevel%"
call :resultado "Reparo cleanmgr" %COD%
goto voltar_sub

:impressoras
set "RETORNO=impressoras"
cls
echo ================= IMPRESSORAS =================
echo  1  Listar impressoras e a padrao
echo  2  Ver trabalhos na fila (novo)
echo  3  Reiniciar spooler
echo  4  Limpar fila (apaga todos os trabalhos)
echo  0  Voltar
echo.
choice /c 12340 /n /m "Escolha: "
set "OP=%errorlevel%"
if "%OP%"=="1" goto imp_listar
if "%OP%"=="2" goto imp_fila
if "%OP%"=="3" goto imp_spooler
if "%OP%"=="4" goto imp_limpar
if "%OP%"=="5" goto menu
goto impressoras

:imp_listar
cls
powershell -NoProfile -Command "$p=Get-Printer -ErrorAction SilentlyContinue; if($p){$p | Select-Object Name,DriverName,PortName,PrinterStatus | Format-Table -AutoSize}else{'Nenhuma impressora encontrada.'}; $d=Get-CimInstance Win32_Printer -ErrorAction SilentlyContinue | Where-Object {$_.Default}; if($d){'Padrao: '+$d.Name}"
set "COD=%errorlevel%"
call :resultado "Impressoras listar" %COD%
goto voltar_sub

:imp_fila
cls
powershell -NoProfile -Command "$j=Get-Printer -ErrorAction SilentlyContinue | ForEach-Object {Get-PrintJob -PrinterName $_.Name -ErrorAction SilentlyContinue}; if($j){$j | Select-Object PrinterName,DocumentName,JobStatus,SubmittedTime | Format-Table -AutoSize}else{'Fila de impressao vazia.'}"
set "COD=%errorlevel%"
call :resultado "Impressoras fila" %COD%
goto voltar_sub

:imp_spooler
cls
call :admin_windows
if errorlevel 1 goto voltar_sub
call :confirmar "Reiniciar o servico de impressao (spooler)?"
if errorlevel 1 goto voltar_sub
net stop spooler >nul 2>&1
net start spooler
set "COD=%errorlevel%"
call :resultado "Impressoras spooler" %COD%
goto voltar_sub

:imp_limpar
cls
call :admin_windows
if errorlevel 1 goto voltar_sub
call :confirmar_forte "Apagar todos os trabalhos da fila de impressao?"
if errorlevel 1 goto voltar_sub
net stop spooler >nul 2>&1
del /q /f "%SystemRoot%\System32\spool\PRINTERS\*" >nul 2>&1
net start spooler
set "COD=%errorlevel%"
call :resultado "Impressoras limpar fila" %COD%
goto voltar_sub

:seguranca
set "RETORNO=seguranca"
cls
echo ================= SEGURANCA =================
call :ps_defender
echo.
echo  1  Verificacao rapida do Defender
echo  2  Atualizar assinaturas do Defender
echo  3  Status do firewall (novo)
echo  4  Usuarios administradores locais (novo)
echo  0  Voltar
echo.
choice /c 12340 /n /m "Escolha: "
set "OP=%errorlevel%"
if "%OP%"=="1" goto seg_scan
if "%OP%"=="2" goto seg_assinatura
if "%OP%"=="3" goto seg_firewall
if "%OP%"=="4" goto seg_admins
if "%OP%"=="5" goto menu
goto seguranca

:seg_scan
cls
powershell -NoProfile -Command "try{Start-MpScan -ScanType QuickScan -ErrorAction Stop; 'Verificacao rapida iniciada. Ela continua em segundo plano; veja o resultado no Windows Security.'}catch{'Nao foi possivel iniciar: '+$_.Exception.Message; exit 1}"
set "COD=%errorlevel%"
call :resultado "Seguranca verificacao" %COD%
goto voltar_sub

:seg_assinatura
cls
powershell -NoProfile -Command "try{Update-MpSignature -ErrorAction Stop; 'Assinaturas atualizadas.'}catch{'Nao foi possivel atualizar: '+$_.Exception.Message; exit 1}"
set "COD=%errorlevel%"
call :resultado "Seguranca assinaturas" %COD%
goto voltar_sub

:seg_firewall
cls
call :ps_firewall
set "COD=%errorlevel%"
call :resultado "Seguranca firewall" %COD%
goto voltar_sub

:seg_admins
cls
echo Usuarios com poder de administrador neste computador:
powershell -NoProfile -Command "try{$g=(Get-LocalGroup -SID 'S-1-5-32-544' -ErrorAction Stop).Name; Get-LocalGroupMember -Group $g -ErrorAction Stop | Select-Object Name,ObjectClass,PrincipalSource | Format-Table -AutoSize}catch{'Nao foi possivel listar: '+$_.Exception.Message; exit 1}"
set "COD=%errorlevel%"
call :resultado "Seguranca administradores" %COD%
goto voltar_sub

:relatorio
set "RETORNO=relatorio"
cls
echo ================= RELATORIO PARA CHAMADO =================
echo  1  Gerar relatorio em arquivo
echo  2  Atendimento rapido: relatorio + copiar resumo (novo)
echo  0  Voltar
echo.
choice /c 120 /n /m "Escolha: "
set "OP=%errorlevel%"
if "%OP%"=="1" goto relatorio_gerar
if "%OP%"=="2" goto atendimento_rapido
if "%OP%"=="3" goto menu
goto relatorio

:relatorio_gerar
cls
echo O relatorio inclui nome do PC, usuario, IP, modelo, Windows,
echo discos, drivers com erro, inicializacao, impressoras,
echo antivirus, firewall e erros recentes. Nao inclui numero de serie.
call :confirmar "Gerar relatorio na Area de Trabalho?"
if errorlevel 1 goto relatorio
call :gerar_relatorio
if errorlevel 1 goto relatorio_erro
echo.
echo Relatorio criado: %ARQ%
if "%FALHA%"=="1" echo Aviso: algumas secoes podem estar incompletas.
call :log "Relatorio gerado falha=%FALHA%"
call :confirmar "Abrir a pasta com o relatorio selecionado?"
if errorlevel 1 goto voltar_sub
explorer /select,"%ARQ%"
goto voltar_sub
:relatorio_erro
echo Falha ao criar o relatorio em %AREA%.
call :log "Relatorio falhou"
goto voltar_sub

:atendimento_rapido
cls
echo ================= ATENDIMENTO RAPIDO =================
echo Em 1 clique: gera o relatorio na Area de Trabalho e copia
echo o resumo curto para colar no chamado.
call :confirmar "Fazer o atendimento rapido agora?"
if errorlevel 1 goto relatorio
call :gerar_relatorio
if errorlevel 1 goto relatorio_erro
echo.
echo Relatorio criado: %ARQ%
if "%FALHA%"=="1" echo Aviso: algumas secoes podem estar incompletas.
echo.
call :ps_copiar_resumo
set "COD=%errorlevel%"
if not "%COD%"=="0" echo Aviso: nao foi possivel copiar o resumo.
call :log "Atendimento rapido relatorio e resumo codigo=%COD%"
goto voltar_sub

:gerar_relatorio
call :area_trabalho
for /f %%I in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd-HHmmss"') do set "CARIMBO=%%I"
set "ARQ=%AREA%\relatorio-suporte-%COMPUTERNAME%-%CARIMBO%.txt"
set "FALHA=0"
> "%ARQ%" echo RELATORIO DE SUPORTE %VERSAO% - %DATE% %TIME%
if errorlevel 1 exit /b 1
>>"%ARQ%" echo Computador: %COMPUTERNAME%  Usuario: %USERNAME%
>>"%ARQ%" echo.
>>"%ARQ%" echo ===== RESUMO =====
call :ps_resumo >>"%ARQ%" 2>&1
if errorlevel 1 set "FALHA=1"
>>"%ARQ%" echo.
>>"%ARQ%" echo ===== REINICIALIZACAO PENDENTE =====
call :ps_pendente >>"%ARQ%" 2>&1
>>"%ARQ%" echo.
>>"%ARQ%" echo ===== DISCOS =====
call :ps_discos >>"%ARQ%" 2>&1
if errorlevel 1 set "FALHA=1"
>>"%ARQ%" echo.
>>"%ARQ%" echo ===== MEMORIA E CPU =====
call :ps_memoria >>"%ARQ%" 2>&1
>>"%ARQ%" echo.
>>"%ARQ%" echo ===== PROCESSOS MAIS PESADOS =====
call :ps_top_processos >>"%ARQ%" 2>&1
>>"%ARQ%" echo.
>>"%ARQ%" echo ===== DRIVERS COM ERRO =====
call :ps_drivers >>"%ARQ%" 2>&1
>>"%ARQ%" echo.
>>"%ARQ%" echo ===== INICIA COM O WINDOWS =====
call :ps_startup >>"%ARQ%" 2>&1
>>"%ARQ%" echo.
>>"%ARQ%" echo ===== IMPRESSORAS =====
powershell -NoProfile -Command "Get-Printer -ErrorAction SilentlyContinue | Select-Object Name,DriverName,PortName,PrinterStatus | Format-Table -AutoSize" >>"%ARQ%" 2>&1
>>"%ARQ%" echo.
>>"%ARQ%" echo ===== ANTIVIRUS =====
call :ps_defender >>"%ARQ%" 2>&1
>>"%ARQ%" echo.
>>"%ARQ%" echo ===== FIREWALL =====
call :ps_firewall >>"%ARQ%" 2>&1
>>"%ARQ%" echo.
>>"%ARQ%" echo ===== ERROS RECENTES =====
call :ps_erros >>"%ARQ%" 2>&1
if not exist "%ARQ%" exit /b 1
exit /b 0

:winget
set "RETORNO=winget"
where winget >nul 2>&1
if not errorlevel 1 goto winget_menu
echo winget nao encontrado neste Windows.
echo Ele vem com o App Installer da Microsoft Store.
goto voltar
:winget_menu
cls
echo ============ PROGRAMAS (winget) ============
echo  1  Listar atualizacoes disponiveis
echo  2  Atualizar todos os programas
echo  3  Listar programas instalados
echo  4  Buscar programa instalado (novo)
echo  0  Voltar
echo.
choice /c 12340 /n /m "Escolha: "
set "OP=%errorlevel%"
if "%OP%"=="1" goto winget_listar
if "%OP%"=="2" goto winget_atualizar
if "%OP%"=="3" goto winget_instalados
if "%OP%"=="4" goto winget_buscar
if "%OP%"=="5" goto menu
goto winget_menu

:winget_listar
cls
winget upgrade --accept-source-agreements
set "COD=%errorlevel%"
call :resultado_winget "winget listar atualizacoes" %COD%
goto voltar_sub

:winget_atualizar
cls
call :confirmar "Atualizar todos os programas pelo winget? Programas sem versao conhecida ficam de fora."
if errorlevel 1 goto voltar_sub
winget upgrade --all --accept-source-agreements --accept-package-agreements
set "COD=%errorlevel%"
call :resultado_winget "winget atualizar tudo" %COD%
goto voltar_sub

:winget_instalados
cls
winget list --accept-source-agreements
set "COD=%errorlevel%"
call :resultado_winget "winget instalados" %COD%
goto voltar_sub

:winget_buscar
cls
echo ============ BUSCAR PROGRAMA INSTALADO ============
call :ps_buscar_programa
set "COD=%errorlevel%"
call :resultado_winget "winget buscar programa" %COD%
goto voltar_sub

:admin_login
cls
echo ================= ADMINISTRACAO =================
if exist "%ADMIN_FILE%" goto admin_tentar_inicio
set "ADMIN_RETORNO=menu"
goto admin_criar
:admin_tentar_inicio
set /a TENT=0
:admin_tentar
set /a TENT+=1
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; try{$linha=Get-Content -LiteralPath $env:ADMIN_FILE -Raw; $p=$linha.Trim().Split('|'); $s=Read-Host 'Senha da Administracao' -AsSecureString; $b=[Runtime.InteropServices.Marshal]::SecureStringToBSTR($s); try{$txt=[Runtime.InteropServices.Marshal]::PtrToStringBSTR($b)}finally{[Runtime.InteropServices.Marshal]::ZeroFreeBSTR($b)}; if($p[0] -eq 'v2'){$salt=[Convert]::FromBase64String($p[1]); $pb=New-Object Security.Cryptography.Rfc2898DeriveBytes($txt,$salt,[int]$p[3],[Security.Cryptography.HashAlgorithmName]::SHA256); $h=[Convert]::ToBase64String($pb.GetBytes(32))}else{$sha=[Security.Cryptography.SHA256]::Create(); $h=[Convert]::ToBase64String($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($p[0]+$txt)))}; $esperado=if($p[0] -eq 'v2'){$p[2]}else{$p[1]}; if($h -eq $esperado){exit 0}else{exit 1}}catch{Write-Host ('Erro ao ler a senha salva: '+$_.Exception.Message); exit 2}"
set "COD=%errorlevel%"
if "%COD%"=="0" goto admin_menu
if "%COD%"=="2" goto menu
echo Senha incorreta.
call :log "Falha de login na Administracao"
if %TENT% LSS 3 goto admin_tentar
echo Tentativas esgotadas.
goto menu

:admin_criar
echo Defina a senha da Administracao (minimo 8 caracteres).
echo Ela fica so neste computador, guardada como hash forte (PBKDF2).
echo Nenhuma senha fica no codigo nem no GitHub.
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; try{$s1=Read-Host 'Nova senha' -AsSecureString; $s2=Read-Host 'Repita a senha' -AsSecureString; $b1=[Runtime.InteropServices.Marshal]::SecureStringToBSTR($s1); $b2=[Runtime.InteropServices.Marshal]::SecureStringToBSTR($s2); try{$t1=[Runtime.InteropServices.Marshal]::PtrToStringBSTR($b1); $t2=[Runtime.InteropServices.Marshal]::PtrToStringBSTR($b2)}finally{[Runtime.InteropServices.Marshal]::ZeroFreeBSTR($b1); [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($b2)}; if($t1.Length -lt 8){Write-Host 'Senha curta demais (minimo 8).'; exit 2}; if($t1 -ne $t2){Write-Host 'As senhas nao conferem.'; exit 2}; $salt=New-Object byte[] 16; $rng=[Security.Cryptography.RandomNumberGenerator]::Create(); $rng.GetBytes($salt); $pb=New-Object Security.Cryptography.Rfc2898DeriveBytes($t1,$salt,100000,[Security.Cryptography.HashAlgorithmName]::SHA256); $linha='v2|'+[Convert]::ToBase64String($salt)+'|'+[Convert]::ToBase64String($pb.GetBytes(32))+'|100000'; $tmp=$env:ADMIN_FILE+'.tmp'; Set-Content -LiteralPath $tmp -Value $linha -Encoding ASCII; Move-Item -LiteralPath $tmp -Destination $env:ADMIN_FILE -Force; exit 0}catch{Write-Host ('Nao foi possivel salvar: '+$_.Exception.Message); exit 1}"
set "COD=%errorlevel%"
if not "%COD%"=="0" goto admin_criar_falha
icacls "%ADMIN_FILE%" /inheritance:r /grant:r "%USERDOMAIN%\%USERNAME%:F" >nul 2>&1
call :log "Senha da Administracao definida"
echo Senha definida.
goto admin_menu
:admin_criar_falha
echo A senha nao foi alterada.
pause
goto %ADMIN_RETORNO%

:admin_menu
cls
echo ================= ADMINISTRACAO =================
echo  1  Trocar senha da Administracao
echo  2  Ver log do painel
echo  3  Abrir pasta de configuracao
echo  4  Mudar cor do painel
echo  5  Tamanho da letra (novo)
echo  6  Verificar nova versao (abre GitHub, nao baixa nada)
echo  7  Apagar senha da Administracao
echo  0  Voltar
echo.
choice /c 12345670 /n /m "Escolha: "
set "OP=%errorlevel%"
if "%OP%"=="1" goto admin_trocar
if "%OP%"=="2" goto admin_log
if "%OP%"=="3" goto admin_pasta
if "%OP%"=="4" goto admin_cor
if "%OP%"=="5" goto admin_fonte
if "%OP%"=="6" goto admin_versao
if "%OP%"=="7" goto admin_apagar
if "%OP%"=="8" goto menu
goto admin_menu

:admin_trocar
cls
set "ADMIN_RETORNO=admin_menu"
goto admin_criar

:admin_log
cls
if exist "%LOG%" goto admin_log_mostrar
echo Ainda nao ha log.
pause
goto admin_menu
:admin_log_mostrar
type "%LOG%"
echo.
pause
goto admin_menu

:admin_pasta
start "" explorer "%BASE%"
goto admin_menu

:admin_cor
cls
echo ================= COR DO PAINEL =================
echo  1  Azul    2  Verde    3  Amarelo    4  Padrao    0  Voltar
choice /c 12340 /n /m "Escolha: "
set "OP=%errorlevel%"
if "%OP%"=="1" set "COR=0B"
if "%OP%"=="2" set "COR=0A"
if "%OP%"=="3" set "COR=0E"
if "%OP%"=="4" set "COR=07"
if "%OP%"=="5" goto admin_menu
color %COR%
call :salvar_config
goto admin_menu

:admin_fonte
cls
echo ================= TAMANHO DA LETRA =================
echo Atual: %FONTE%
echo.
echo  1  Normal        (letra 16)
echo  2  Grande        (letra 20)
echo  3  Muito grande  (letra 24)
echo  0  Voltar
echo.
echo Obs.: no Windows Terminal o tamanho e controlado nas
echo configuracoes dele; aqui vale para a janela do console.
choice /c 1230 /n /m "Escolha: "
set "OP=%errorlevel%"
if "%OP%"=="1" set "FONTE=normal"
if "%OP%"=="2" set "FONTE=grande"
if "%OP%"=="3" set "FONTE=muito"
if "%OP%"=="4" goto admin_menu
call :aplicar_fonte
call :salvar_config
goto admin_fonte

:admin_versao
start "" "https://github.com/wesleybarross/painel_de_suporte/releases"
goto admin_menu

:admin_apagar
cls
call :confirmar_forte "Apagar a senha da Administracao deste computador? Na proxima entrada sera criada outra."
if errorlevel 1 goto admin_menu
del /q "%ADMIN_FILE%" >nul 2>&1
if exist "%ADMIN_FILE%" echo Nao foi possivel apagar a senha.
if not exist "%ADMIN_FILE%" echo Senha apagada.
call :log "Senha da Administracao apagada"
pause
goto menu

rem ---------- Sub-rotinas de informacao (reutilizadas) ----------

:ps_resumo
powershell -NoProfile -Command "$os=Get-CimInstance Win32_OperatingSystem; $pc=Get-CimInstance Win32_ComputerSystem; $cpu=Get-CimInstance Win32_Processor | Select-Object -First 1; $d=Get-CimInstance Win32_LogicalDisk -Filter \"DeviceID='C:'\"; $ip=Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object {$_.IPAddress -notlike '169.*' -and $_.IPAddress -ne '127.0.0.1'} | Select-Object -First 1; [pscustomobject][ordered]@{'Fabricante'=$pc.Manufacturer; 'Modelo'=$pc.Model; 'Windows'=$os.Caption; 'Versao/Build'=($os.Version+' / '+$os.BuildNumber); 'Processador'=$cpu.Name; 'Memoria total (GB)'=[math]::Round($pc.TotalPhysicalMemory/1GB,1); 'Disco C livre (GB)'=if($d){[math]::Round($d.FreeSpace/1GB,1)}else{'n/d'}; 'Disco C total (GB)'=if($d){[math]::Round($d.Size/1GB,1)}else{'n/d'}; 'IP'=$ip.IPAddress; 'Ligado desde'=$os.LastBootUpTime} | Format-List"
set "COD=%errorlevel%"
exit /b %COD%

:ps_discos
powershell -NoProfile -Command "Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | Select-Object DeviceID,VolumeName,@{n='LivreGB';e={[math]::Round($_.FreeSpace/1GB,1)}},@{n='TotalGB';e={[math]::Round($_.Size/1GB,1)}},@{n='LivrePct';e={if($_.Size -gt 0){[math]::Round(100*$_.FreeSpace/$_.Size)}else{0}}} | Format-Table -AutoSize; Get-PhysicalDisk -ErrorAction SilentlyContinue | Select-Object FriendlyName,MediaType,HealthStatus,OperationalStatus,@{n='TamanhoGB';e={[math]::Round($_.Size/1GB)}} | Format-Table -AutoSize; $rel=Get-PhysicalDisk -ErrorAction SilentlyContinue | Get-StorageReliabilityCounter -ErrorAction SilentlyContinue; if($rel){'Confiabilidade (SSD/NVMe):'; $rel | Select-Object DeviceId,Wear,Temperature,PowerOnHours,ReadErrorsTotal,WriteErrorsTotal | Format-Table -AutoSize}"
set "COD=%errorlevel%"
exit /b %COD%

:ps_memoria
powershell -NoProfile -Command "Get-CimInstance Win32_Processor | Select-Object Name,LoadPercentage | Format-List; Get-CimInstance Win32_OperatingSystem | Select-Object @{n='RAM livre GB';e={[math]::Round($_.FreePhysicalMemory/1MB,1)}},@{n='RAM total GB';e={[math]::Round($_.TotalVisibleMemorySize/1MB,1)}} | Format-List"
set "COD=%errorlevel%"
exit /b %COD%

:ps_top_processos
powershell -NoProfile -Command "Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 10 Name,Id,@{n='MemoriaMB';e={[math]::Round($_.WorkingSet64/1MB)}},@{n='CPU_segundos';e={if($_.CPU){[math]::Round($_.CPU)}else{0}}} | Format-Table -AutoSize"
set "COD=%errorlevel%"
exit /b %COD%

:ps_bateria
powershell -NoProfile -Command "$b=Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue; if(-not $b){'Sem bateria detectada (desktop ou nao disponivel).'; exit 0}; $b | Select-Object Name,EstimatedChargeRemaining,Status | Format-List; try{$d=Get-CimInstance -Namespace root\wmi -ClassName BatteryStaticData -ErrorAction Stop | Select-Object -First 1; $f=Get-CimInstance -Namespace root\wmi -ClassName BatteryFullChargedCapacity -ErrorAction Stop | Select-Object -First 1; $c=Get-CimInstance -Namespace root\wmi -ClassName BatteryCycleCount -ErrorAction SilentlyContinue | Select-Object -First 1; [pscustomobject][ordered]@{'Capacidade de fabrica (mWh)'=$d.DesignedCapacity; 'Capacidade maxima atual (mWh)'=$f.FullChargedCapacity; 'Saude da bateria (%)'=if($d.DesignedCapacity -gt 0){[math]::Round(100*$f.FullChargedCapacity/$d.DesignedCapacity)}else{'n/d'}; 'Ciclos de carga'=$c.CycleCount} | Format-List}catch{'Detalhes de capacidade nao disponiveis neste equipamento.'}"
set "COD=%errorlevel%"
exit /b %COD%

:ps_erros
powershell -NoProfile -Command "$r=Get-WinEvent -FilterHashtable @{LogName='System';Level=1,2;StartTime=(Get-Date).AddDays(-7)} -MaxEvents 20 -ErrorAction SilentlyContinue; if($r){$r | Select-Object TimeCreated,Id,ProviderName,@{n='Mensagem';e={$m=[string]$_.Message; $m.Substring(0,[math]::Min(120,$m.Length))}} | Format-Table -Wrap}else{'Sem erros criticos nos ultimos 7 dias.'}"
set "COD=%errorlevel%"
exit /b %COD%

:ps_servicos
powershell -NoProfile -Command "Get-Service Spooler,W32Time,WinDefend,EventLog,Schedule -ErrorAction SilentlyContinue | Select-Object Name,DisplayName,Status,StartType | Format-Table -AutoSize"
set "COD=%errorlevel%"
exit /b %COD%

:ps_drivers
powershell -NoProfile -Command "$d=Get-CimInstance Win32_PnPEntity -ErrorAction SilentlyContinue | Where-Object {$_.ConfigManagerErrorCode -ne 0}; if($d){$d | Select-Object Name,PNPClass,ConfigManagerErrorCode | Format-Table -AutoSize; 'Codigo 28 = driver nao instalado. Veja no Gerenciador de Dispositivos.'}else{'Nenhum dispositivo com erro.'}"
set "COD=%errorlevel%"
exit /b %COD%

:ps_startup
powershell -NoProfile -Command "$s=Get-CimInstance Win32_StartupCommand -ErrorAction SilentlyContinue; if($s){$s | Select-Object Name,Location,Command | Format-List}else{'Nenhum programa de inicializacao encontrado.'}"
set "COD=%errorlevel%"
exit /b %COD%

:ps_pendente
powershell -NoProfile -Command "$p=$false; if(Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending'){$p=$true}; if(Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired'){$p=$true}; $s=Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager' -Name PendingFileRenameOperations -ErrorAction SilentlyContinue; if($s){$p=$true}; if($p){'ATENCAO: ha reinicializacao pendente.'}else{'Sem reinicializacao pendente.'}"
set "COD=%errorlevel%"
exit /b %COD%

:ps_usb
powershell -NoProfile -Command "$u=Get-CimInstance Win32_PnPEntity -ErrorAction SilentlyContinue | Where-Object {$_.PNPDeviceID -like 'USB*'} | Select-Object -First 30 Name,PNPClass,Status; if($u){$u | Format-Table -AutoSize}else{'Nenhum dispositivo USB listado.'}"
set "COD=%errorlevel%"
exit /b %COD%

:ps_defender
powershell -NoProfile -Command "try{$d=Get-MpComputerStatus -ErrorAction Stop; [pscustomobject][ordered]@{'Antivirus ativo'=$d.AntivirusEnabled; 'Protecao em tempo real'=$d.RealTimeProtectionEnabled; 'Assinatura atualizada em'=$d.AntivirusSignatureLastUpdated; 'Ultima verificacao rapida'=$d.QuickScanEndTime} | Format-List}catch{'Status do Defender nao disponivel (outro antivirus pode estar ativo).'}"
set "COD=%errorlevel%"
exit /b %COD%

:ps_firewall
powershell -NoProfile -Command "try{Get-NetFirewallProfile -ErrorAction Stop | Select-Object Name,Enabled,DefaultInboundAction,DefaultOutboundAction | Format-Table -AutoSize}catch{'Status do firewall nao disponivel.'; exit 1}"
set "COD=%errorlevel%"
exit /b %COD%

:ps_copiar_resumo
powershell -NoProfile -Command "$os=Get-CimInstance Win32_OperatingSystem; $pc=Get-CimInstance Win32_ComputerSystem; $ip=Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object {$_.IPAddress -notlike '169.*' -and $_.IPAddress -ne '127.0.0.1'} | Select-Object -First 1; $linhas=@('Computador: '+$env:COMPUTERNAME,'Usuario: '+$env:USERNAME,'IP: '+$ip.IPAddress,'Modelo: '+$pc.Manufacturer+' '+$pc.Model,'Windows: '+$os.Caption+' build '+$os.BuildNumber); $texto=$linhas -join [Environment]::NewLine; try{Set-Clipboard -Value $texto -ErrorAction Stop; 'Resumo copiado. Agora e so colar no chamado (Ctrl+V).'; ''; $texto}catch{'Nao foi possivel copiar: '+$_.Exception.Message; exit 1}"
set "COD=%errorlevel%"
exit /b %COD%

:ps_dhcp
powershell -NoProfile -Command "$a=Get-CimInstance Win32_NetworkAdapterConfiguration -Filter 'IPEnabled=True' -ErrorAction SilentlyContinue; if(-not $a){'Nenhum adaptador de rede ativo encontrado.'; exit 1}; foreach($n in $a){[pscustomobject][ordered]@{'Adaptador'=$n.Description; 'DHCP ativado'=if($n.DHCPEnabled){'Sim'}else{'Nao (IP fixo/manual)'}; 'Servidor DHCP'=$n.DHCPServer; 'IP'=($n.IPAddress -join ', '); 'Gateway'=($n.DefaultIPGateway -join ', '); 'DNS'=($n.DNSServerSearchOrder -join ', '); 'Concessao obtida'=$n.DHCPLeaseObtained; 'Concessao expira'=$n.DHCPLeaseExpires} | Format-List}"
set "COD=%errorlevel%"
exit /b %COD%

:ps_testar_porta
powershell -NoProfile -Command "$h=(Read-Host 'Servidor ou IP').Trim(); if($h -notmatch '^[A-Za-z0-9][A-Za-z0-9._-]*$'){'Endereco invalido. Use nome ou IP, sem espacos.'; exit 2}; $pTxt=(Read-Host 'Porta').Trim(); $porta=0; if(-not [int]::TryParse($pTxt,[ref]$porta) -or $porta -lt 1 -or $porta -gt 65535){'Porta invalida. Use um numero de 1 a 65535.'; exit 2}; $sw=[Diagnostics.Stopwatch]::StartNew(); $c=New-Object Net.Sockets.TcpClient; try{$iar=$c.BeginConnect($h,$porta,$null,$null); if($iar.AsyncWaitHandle.WaitOne(3000)){$c.EndConnect($iar); $sw.Stop(); 'Respondeu: '+$h+' porta '+$porta+' em '+$sw.ElapsedMilliseconds+' ms.'}else{'Nao respondeu em 3 segundos: '+$h+' porta '+$porta+'. Pode estar fora do ar, bloqueado ou com a porta fechada.'; exit 1}}catch{'Nao conseguiu conectar em '+$h+' porta '+$porta+': '+$_.Exception.Message; exit 1}finally{$c.Close()}"
set "COD=%errorlevel%"
exit /b %COD%

:ps_pastas
powershell -NoProfile -Command "$lista=@([pscustomobject]@{Nome='Downloads'; Caminho=(Join-Path $env:USERPROFILE 'Downloads')},[pscustomobject]@{Nome='Area de Trabalho'; Caminho=[Environment]::GetFolderPath('Desktop')},[pscustomobject]@{Nome='Documentos'; Caminho=[Environment]::GetFolderPath('MyDocuments')},[pscustomobject]@{Nome='Imagens'; Caminho=[Environment]::GetFolderPath('MyPictures')},[pscustomobject]@{Nome='Videos'; Caminho=[Environment]::GetFolderPath('MyVideos')},[pscustomobject]@{Nome='Temporarios'; Caminho=$env:TEMP}); $r=foreach($p in $lista){$soma=0; if($p.Caminho -and (Test-Path -LiteralPath $p.Caminho)){$soma=(Get-ChildItem -LiteralPath $p.Caminho -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; if($null -eq $soma){$soma=0}}; [pscustomobject]@{Pasta=$p.Nome; TamanhoGB=[math]::Round($soma/1GB,2); Caminho=$p.Caminho}}; $r | Sort-Object TamanhoGB -Descending | Format-Table -AutoSize"
set "COD=%errorlevel%"
exit /b %COD%

:ps_windows_update
powershell -NoProfile -Command "'Ultimas atualizacoes instaladas:'; $h=Get-HotFix -ErrorAction SilentlyContinue | Sort-Object InstalledOn -Descending | Select-Object -First 5; if($h){$h | Select-Object HotFixID,Description,InstalledOn | Format-Table -AutoSize}else{'Nenhuma atualizacao listada.'}; $r=Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\Results\Detect' -ErrorAction SilentlyContinue; if($r -and $r.LastSuccessTime){'Ultima busca com sucesso: '+$r.LastSuccessTime}else{'Ultima busca: nao registrada.'}; ''; 'Atualizacoes pendentes:'; try{$sess=New-Object -ComObject Microsoft.Update.Session; $busca=$sess.CreateUpdateSearcher(); $res=$busca.Search('IsInstalled=0 and IsHidden=0'); if($res.Updates.Count -eq 0){'Nenhuma atualizacao pendente encontrada.'}else{'Pendentes: '+$res.Updates.Count; for($i=0;$i -lt [math]::Min(10,$res.Updates.Count);$i++){' - '+$res.Updates.Item($i).Title}}}catch{'Nao foi possivel consultar pendentes agora: '+$_.Exception.Message}"
set "COD=%errorlevel%"
exit /b %COD%

:ps_wifi_cabo
powershell -NoProfile -Command "'Adaptadores de rede:'; $ad=Get-NetAdapter -ErrorAction SilentlyContinue; if($ad){$ad | Select-Object Name,InterfaceDescription,Status,LinkSpeed | Format-Table -AutoSize}else{'Nenhum adaptador listado.'}; ''; 'Wi-Fi:'; $w=netsh wlan show interfaces; $linhas=$w | Where-Object {$_ -match '^\s*SSID\s*:' -or $_ -match '^\s*(Sinal|Signal)\s*:' -or $_ -match '^\s*(Canal|Channel)\s*:' -or $_ -match '^\s*(Estado|State)\s*:'}; if($linhas){$linhas | ForEach-Object {$_.Trim()}}else{'Wi-Fi nao conectado ou sem adaptador Wi-Fi.'}"
set "COD=%errorlevel%"
exit /b %COD%

:ps_programa_travado
powershell -NoProfile -Command "Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 15 Name,Id,@{n='MemoriaMB';e={[math]::Round($_.WorkingSet64/1MB)}},@{n='CPU_segundos';e={if($_.CPU){[math]::Round($_.CPU)}else{0}}} | Format-Table -AutoSize; $txt=(Read-Host 'PID do programa travado (0 para cancelar)').Trim(); if($txt -notmatch '^[0-9]+$'){'PID invalido.'; exit 2}; $alvo=[int]$txt; if($alvo -eq 0){'Cancelado. Nada foi fechado.'; exit 0}; if($alvo -le 4 -or $alvo -eq $PID){'Esse processo e do sistema e nao pode ser fechado aqui.'; exit 2}; $proc=Get-Process -Id $alvo -ErrorAction SilentlyContinue; if(-not $proc){'Nenhum programa com esse PID.'; exit 1}; $criticos=@('system','registry','smss','csrss','wininit','winlogon','services','lsass','svchost','dwm','explorer','cmd','powershell','conhost','spoolsv','fontdrvhost','sihost','taskhostw','ctfmon'); if($criticos -contains $proc.ProcessName.ToLower()){'Esse programa e importante para o Windows e nao sera fechado aqui: '+$proc.ProcessName; exit 2}; ''; 'Programa escolhido: '+$proc.ProcessName+' (PID '+$proc.Id+')'; try{'Caminho: '+$proc.Path}catch{}; $conf=Read-Host 'Digite SIM para fechar este programa'; if($conf -cne 'SIM'){'Cancelado. Nada foi fechado.'; exit 0}; try{if($proc.MainWindowHandle -ne 0){[void]$proc.CloseMainWindow(); if($proc.WaitForExit(3000)){'Programa fechado.'; exit 0}}; Stop-Process -Id $alvo -Force -ErrorAction Stop; Start-Sleep -Milliseconds 500; if(Get-Process -Id $alvo -ErrorAction SilentlyContinue){'O programa ainda esta aberto.'; exit 1}else{'Programa fechado.'}}catch{'Nao foi possivel fechar: '+$_.Exception.Message; exit 1}"
set "COD=%errorlevel%"
exit /b %COD%

:ps_buscar_programa
powershell -NoProfile -Command "$t=(Read-Host 'Parte do nome do programa').Trim(); if($t.Length -lt 2 -or $t -notmatch '^[A-Za-z0-9 .+_-]+$'){'Digite pelo menos 2 letras do nome, sem simbolos.'; exit 2}; & winget list $t --accept-source-agreements; exit $LASTEXITCODE"
set "COD=%errorlevel%"
exit /b %COD%

rem ---------- Utilidades ----------

:reabrir_admin
cls
net session >nul 2>&1
if errorlevel 1 goto reabrir_elevado
echo O painel ja esta aberto como Administrador do Windows.
pause
goto menu
:reabrir_elevado
echo O Windows vai pedir confirmacao (UAC) para reabrir o painel
echo como Administrador. Esta janela so fecha se a nova abrir.
powershell -NoProfile -Command "try{Start-Process -FilePath $env:PAINEL -Verb RunAs -ErrorAction Stop; exit 0}catch{Write-Host 'Nao foi possivel reabrir como administrador.'; exit 1}"
if errorlevel 1 goto reabrir_falha
call :log "Painel reaberto como administrador"
goto sair
:reabrir_falha
call :log "Reabrir como administrador cancelado ou falhou"
pause
goto menu

:area_trabalho
set "AREA="
for /f "usebackq delims=" %%I in (`powershell -NoProfile -Command "[Environment]::GetFolderPath('Desktop')"`) do set "AREA=%%I"
if not defined AREA set "AREA=%USERPROFILE%\Desktop"
if not exist "%AREA%" set "AREA=%USERPROFILE%"
exit /b 0

:aplicar_fonte
set "FONTE_X=10"
set "FONTE_Y=20"
if /i "%FONTE%"=="normal" set "FONTE_X=8"
if /i "%FONTE%"=="normal" set "FONTE_Y=16"
if /i "%FONTE%"=="muito" set "FONTE_X=12"
if /i "%FONTE%"=="muito" set "FONTE_Y=24"
set "COLS=100"
if /i "%FONTE%"=="normal" set "COLS=115"
if /i "%FONTE%"=="muito" set "COLS=85"
mode con cols=%COLS% lines=42 >nul 2>&1
powershell -NoProfile -Command "try{Add-Type -TypeDefinition 'using System;using System.Runtime.InteropServices;public static class FonteConsole{[StructLayout(LayoutKind.Sequential,CharSet=CharSet.Unicode)]public struct INFO{public uint cbSize;public uint nFont;public short X;public short Y;public int Family;public int Weight;[MarshalAs(UnmanagedType.ByValTStr,SizeConst=32)]public string Face;}[DllImport(\"kernel32.dll\",SetLastError=true)]public static extern bool SetCurrentConsoleFontEx(IntPtr h,bool max,ref INFO i);[DllImport(\"kernel32.dll\")]public static extern IntPtr GetStdHandle(int n);}'; $i=New-Object FonteConsole+INFO; $i.cbSize=[uint32][Runtime.InteropServices.Marshal]::SizeOf($i); $i.X=%FONTE_X%; $i.Y=%FONTE_Y%; $i.Family=54; $i.Weight=400; $i.Face='Consolas'; [void][FonteConsole]::SetCurrentConsoleFontEx([FonteConsole]::GetStdHandle(-11),$false,[ref]$i)}catch{}" >nul 2>&1
exit /b 0

:salvar_config
> "%CONFIG%" echo cor=%COR%
>>"%CONFIG%" echo fonte=%FONTE%
exit /b 0

:confirmar
set "RESP="
set /p "RESP=%~1 [S/N] "
if /i "%RESP%"=="S" exit /b 0
echo Cancelado.
exit /b 2

:confirmar_forte
echo ATENCAO: %~1
set "RESP="
set /p "RESP=Digite SIM para continuar: "
if "%RESP%"=="SIM" exit /b 0
echo Cancelado.
exit /b 2

:admin_windows
net session >nul 2>&1
if not errorlevel 1 exit /b 0
echo Esta acao precisa de Administrador do Windows.
echo Feche e abra o painel com: botao direito ^> Executar como administrador.
exit /b 3

:resultado
if "%~2"=="0" goto resultado_ok
echo.
echo Terminou com codigo %~2. Verifique a mensagem acima.
call :log "%~1 codigo=%~2"
exit /b 0
:resultado_ok
echo.
echo Concluido sem erro reportado.
call :log "%~1 codigo=0"
exit /b 0

:resultado_winget
if "%~2"=="0" goto resultado_winget_ok
echo.
echo O winget terminou com codigo %~2.
echo Isso tambem acontece quando nao ha atualizacao aplicavel.
call :log "%~1 codigo=%~2"
exit /b 0
:resultado_winget_ok
echo.
echo Concluido sem erro reportado.
call :log "%~1 codigo=0"
exit /b 0

:log
>>"%LOG%" echo %DATE% %TIME% %USERNAME% %~1 2>nul
exit /b 0

:voltar
echo.
pause
goto menu

:voltar_sub
echo.
pause
goto %RETORNO%

:sair
call :log "Painel encerrado"
endlocal
exit /b 0
