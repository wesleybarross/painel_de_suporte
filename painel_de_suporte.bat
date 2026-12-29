@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul
title Painel de Suporte 2.0
set "VERSAO=2.0.0"
set "BASE=%ProgramData%\PainelSuporte"
set "LOG=%BASE%\painel.log"
set "ADMIN_FILE=%BASE%\administracao.hash"
set "CONFIG=%BASE%\config.ini"
set "RELATORIOS=%USERPROFILE%\Desktop"
if not exist "%BASE%" mkdir "%BASE%" >nul 2>&1
if not exist "%CONFIG%" >"%CONFIG%" echo cor=0B
for /f "tokens=1,2 delims==" %%A in ('type "%CONFIG%" 2^>nul') do if /i "%%A"=="cor" set "COR=%%B"
if not defined COR set "COR=0B"
color %COR%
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
echo   0  Sair
echo.
choice /c 1234567890 /n /m "Escolha uma opcao: "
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
if "%OP%"=="10" goto sair
goto menu

:resumo
cls
echo ================= RESUMO DO COMPUTADOR =================
powershell -NoProfile -Command "$os=Get-CimInstance Win32_OperatingSystem; $pc=Get-CimInstance Win32_ComputerSystem; $cpu=Get-CimInstance Win32_Processor | Select-Object -First 1; $d=Get-CimInstance Win32_LogicalDisk -Filter \"DeviceID='C:'\"; [pscustomobject]@{'Modelo'=$pc.Model; 'Windows'=$os.Caption; 'Versao/Build'=($os.Version+' / '+$os.BuildNumber); 'Processador'=$cpu.Name; 'Memoria total (GB)'=[math]::Round($pc.TotalPhysicalMemory/1GB,1); 'Disco C livre (GB)'=[math]::Round($d.FreeSpace/1GB,1); 'Disco C total (GB)'=[math]::Round($d.Size/1GB,1); 'Ligado desde'=$os.LastBootUpTime} | Format-List"
call :resultado "Resumo do computador"
goto voltar

:diagnostico
cls
echo ================= DIAGNOSTICO =================
echo  1 Discos e saude   2 Memoria/CPU   3 Bateria
echo  4 Erros recentes   5 Servicos parados importantes
echo  6 Unidades mapeadas/proxy   0 Voltar
choice /c 1234560 /n /m "Escolha: "
set "OP=%errorlevel%"
if "%OP%"=="7" goto menu
if "%OP%"=="1" powershell -NoProfile -Command "Get-CimInstance Win32_LogicalDisk | Select-Object DeviceID,@{n='LivreGB';e={[math]::Round($_.FreeSpace/1GB,1)}},@{n='TotalGB';e={[math]::Round($_.Size/1GB,1)}} | Format-Table -AutoSize; Get-PhysicalDisk -ErrorAction SilentlyContinue | Select-Object FriendlyName,HealthStatus,OperationalStatus | Format-Table -AutoSize"
if "%OP%"=="2" powershell -NoProfile -Command "Get-CimInstance Win32_Processor | Select-Object Name,LoadPercentage | Format-List; Get-CimInstance Win32_OperatingSystem | Select-Object @{n='RAM livre GB';e={[math]::Round($_.FreePhysicalMemory/1MB,1)}},@{n='RAM total GB';e={[math]::Round($_.TotalVisibleMemorySize/1MB,1)}} | Format-List"
if "%OP%"=="3" powershell -NoProfile -Command "$b=Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue; if($b){$b | Select-Object Name,EstimatedChargeRemaining,Status | Format-List}else{'Sem bateria detectada (desktop ou nao disponivel).'}"
if "%OP%"=="4" powershell -NoProfile -Command "Get-WinEvent -FilterHashtable @{LogName='System';Level=1,2;StartTime=(Get-Date).AddDays(-7)} -MaxEvents 20 -ErrorAction SilentlyContinue | Select-Object TimeCreated,Id,ProviderName,@{n='Mensagem';e={$_.Message.Substring(0,[math]::Min(120,$_.Message.Length))}} | Format-Table -Wrap"
if "%OP%"=="5" powershell -NoProfile -Command "Get-Service Spooler,W32Time,WinDefend -ErrorAction SilentlyContinue | Select-Object Name,Status,StartType | Format-Table -AutoSize"
if "%OP%"=="6" (net use & echo. & netsh winhttp show proxy)
call :resultado "Diagnostico opcao %OP%"
goto voltar

:rede
cls
echo ================= REDE =================
echo  1 IP e adaptadores   2 Testar gateway/DNS
echo  3 Limpar cache DNS    4 Renovar IP
echo  5 Reset de rede (requer reiniciar)   0 Voltar
choice /c 123450 /n /m "Escolha: "
set "OP=%errorlevel%"
if "%OP%"=="6" goto menu
if "%OP%"=="1" ipconfig /all
if "%OP%"=="2" powershell -NoProfile -Command "$g=(Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue | Sort-Object RouteMetric | Select-Object -First 1).NextHop; if($g){'Gateway: '+$g; Test-Connection $g -Count 2 -ErrorAction SilentlyContinue | Select-Object Address,ResponseTime | Format-Table}; Test-Connection 8.8.8.8 -Count 2 -ErrorAction SilentlyContinue | Select-Object Address,ResponseTime | Format-Table; Resolve-DnsName www.microsoft.com -ErrorAction SilentlyContinue | Select-Object -First 3 Name,IPAddress | Format-Table"
if "%OP%"=="3" ipconfig /flushdns
if "%OP%"=="4" (call :confirmar "Renovar o IP pode derrubar a conexao por alguns segundos." && ipconfig /release && ipconfig /renew)
if "%OP%"=="5" (call :confirmar_forte "Reset de rede: remove configuracoes de rede e exige reiniciar." && netsh winsock reset && netsh int ip reset)
call :resultado "Rede opcao %OP%"
goto voltar

:reparo
cls
echo ================= REPARO DO WINDOWS =================
echo  1 DISM + SFC guiado   2 Limpar temporarios do usuario
echo  3 Reset Windows Update 4 CHKDSK na reinicializacao
echo  5 Ponto de restauracao  6 gpupdate /force
echo  0 Voltar
choice /c 1234560 /n /m "Escolha: "
set "OP=%errorlevel%"
if "%OP%"=="7" goto menu
if "%OP%"=="1" goto reparo_guiado
if "%OP%"=="2" (call :confirmar "Apagar arquivos temporarios do usuario atual?" && del /q /f /s "%TEMP%\*" >nul 2>&1 & echo Temporarios processados. Arquivos em uso foram mantidos.)
if "%OP%"=="3" goto reset_update
if "%OP%"=="4" (call :confirmar_forte "Agendar CHKDSK /f /r no disco C: na proxima reinicializacao? Pode demorar." && echo S|chkdsk C: /f /r)
if "%OP%"=="5" (call :admin_windows && powershell -NoProfile -Command "Checkpoint-Computer -Description 'Painel de Suporte' -RestorePointType MODIFY_SETTINGS" )
if "%OP%"=="6" gpupdate /force
call :resultado "Reparo opcao %OP%"
goto voltar

:reparo_guiado
call :admin_windows || goto voltar
call :confirmar "Criar ponto de restauracao e rodar DISM + SFC? Pode demorar." || goto voltar
powershell -NoProfile -Command "Checkpoint-Computer -Description 'Painel de Suporte - antes do reparo' -RestorePointType MODIFY_SETTINGS" 
DISM /Online /Cleanup-Image /RestoreHealth
set "E1=%errorlevel%"
sfc /scannow
set "E2=%errorlevel%"
echo DISM codigo %E1% ^| SFC codigo %E2%
call :log "Reparo guiado DISM=%E1% SFC=%E2%"
goto voltar

:reset_update
call :admin_windows || goto voltar
call :confirmar_forte "Resetar Windows Update? Servicos serao parados e caches renomeados." || goto voltar
net stop wuauserv
net stop bits
if exist "%SystemRoot%\SoftwareDistribution.old" rmdir /s /q "%SystemRoot%\SoftwareDistribution.old"
ren "%SystemRoot%\SoftwareDistribution" SoftwareDistribution.old
net start bits
net start wuauserv
call :resultado "Reset Windows Update"
goto voltar

:impressoras
cls
echo ================= IMPRESSORAS =================
echo  1 Listar impressoras  2 Reiniciar spooler
echo  3 Limpar fila (apaga trabalhos)  0 Voltar
choice /c 1230 /n /m "Escolha: "
set "OP=%errorlevel%"
if "%OP%"=="4" goto menu
if "%OP%"=="1" powershell -NoProfile -Command "Get-Printer -ErrorAction SilentlyContinue | Select-Object Name,DriverName,PortName,PrinterStatus | Format-Table -AutoSize"
if "%OP%"=="2" (call :admin_windows && net stop spooler && net start spooler)
if "%OP%"=="3" (call :admin_windows && call :confirmar_forte "Apagar todos os trabalhos da fila de impressao?" && net stop spooler && del /q /f "%SystemRoot%\System32\spool\PRINTERS\*" >nul 2>&1 & net start spooler)
call :resultado "Impressoras opcao %OP%"
goto voltar

:seguranca
cls
echo ================= SEGURANCA =================
powershell -NoProfile -Command "try{$d=Get-MpComputerStatus; [pscustomobject]@{'Antivirus ativo'=$d.AntivirusEnabled; 'Protecao tempo real'=$d.RealTimeProtectionEnabled; 'Assinatura atualizada em'=$d.AntivirusSignatureLastUpdated; 'Ultima verificacao rapida'=$d.QuickScanEndTime} | Format-List}catch{'Status do Defender nao disponivel.'}"
manage-bde -status C: 2>nul | findstr /i "Protecao Protection Conversao Conversion"
echo.
echo  1 Verificacao rapida Defender  2 Atualizar assinaturas  0 Voltar
choice /c 120 /n /m "Escolha: "
set "OP=%errorlevel%"
if "%OP%"=="3" goto menu
if "%OP%"=="1" powershell -NoProfile -Command "Start-MpScan -ScanType QuickScan"
if "%OP%"=="2" powershell -NoProfile -Command "Update-MpSignature"
call :resultado "Seguranca opcao %OP%"
goto voltar

:relatorio
cls
echo O relatorio inclui nome do PC, usuario, IP, modelo, Windows,
echo disco, rede, impressoras e erros recentes. Nao inclui numero de serie.
call :confirmar "Gerar relatorio na Area de Trabalho?" || goto menu
for /f %%I in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd-HHmmss"') do set "CARIMBO=%%I"
set "ARQ=%RELATORIOS%\relatorio-suporte-%COMPUTERNAME%-%CARIMBO%.txt"
> "%ARQ%" echo RELATORIO DE SUPORTE %VERSAO% - %DATE% %TIME%
>>"%ARQ%" echo Computador: %COMPUTERNAME%  Usuario: %USERNAME%
powershell -NoProfile -Command "$os=Get-CimInstance Win32_OperatingSystem; $pc=Get-CimInstance Win32_ComputerSystem; 'Modelo: '+$pc.Model; 'Windows: '+$os.Caption+' '+$os.Version+' build '+$os.BuildNumber; 'Ligado desde: '+$os.LastBootUpTime; Get-CimInstance Win32_LogicalDisk | ForEach-Object {'Disco '+$_.DeviceID+' livre '+[math]::Round($_.FreeSpace/1GB,1)+' GB de '+[math]::Round($_.Size/1GB,1)+' GB'}; Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object {$_.IPAddress -notlike '169.*'} | ForEach-Object {'IP: '+$_.IPAddress+' ('+$_.InterfaceAlias+')'}; Get-Printer -ErrorAction SilentlyContinue | ForEach-Object {'Impressora: '+$_.Name+' - '+$_.PrinterStatus}; Get-WinEvent -FilterHashtable @{LogName='System';Level=1,2;StartTime=(Get-Date).AddDays(-3)} -MaxEvents 10 -ErrorAction SilentlyContinue | ForEach-Object {'Erro '+$_.TimeCreated+' '+$_.ProviderName+' '+$_.Id}" >> "%ARQ%"
if exist "%ARQ%" (echo Relatorio criado: %ARQ% & call :log "Relatorio gerado") else echo Falha ao criar relatorio.
goto voltar

:winget
where winget >nul 2>&1 || (echo winget nao encontrado neste Windows. & goto voltar)
echo  1 Listar atualizacoes  2 Atualizar tudo (confirmar)  0 Voltar
choice /c 120 /n /m "Escolha: "
set "OP=%errorlevel%"
if "%OP%"=="3" goto menu
if "%OP%"=="1" winget upgrade
if "%OP%"=="2" (call :confirmar "Atualizar todos os programas pelo winget?" && winget upgrade --all --accept-source-agreements --accept-package-agreements)
call :resultado "winget opcao %OP%"
goto voltar

:admin_login
if not exist "%ADMIN_FILE%" goto admin_criar
set /a TENT=0
:admin_tentar
set /a TENT+=1
powershell -NoProfile -Command "$linha=Get-Content -LiteralPath $env:ADMIN_FILE -Raw; $p=$linha.Trim().Split('|'); $s=Read-Host 'Senha da Administracao' -AsSecureString; $b=[Runtime.InteropServices.Marshal]::SecureStringToBSTR($s); $txt=[Runtime.InteropServices.Marshal]::PtrToStringBSTR($b); $sha=[Security.Cryptography.SHA256]::Create(); $h=[Convert]::ToBase64String($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($p[0]+$txt))); if($h -eq $p[1]){exit 0}else{exit 1}"
if not errorlevel 1 goto admin_menu
echo Senha incorreta.
call :log "Falha de login na Administracao"
if %TENT% LSS 3 goto admin_tentar
goto menu

:admin_criar
echo Primeira vez: crie a senha da Administracao (minimo 8 caracteres).
echo Ela fica so neste computador, guardada como hash com salt.
echo Nenhuma senha fica no codigo nem no GitHub.
powershell -NoProfile -Command "$s=Read-Host 'Nova senha' -AsSecureString; $b=[Runtime.InteropServices.Marshal]::SecureStringToBSTR($s); $txt=[Runtime.InteropServices.Marshal]::PtrToStringBSTR($b); if($txt.Length -lt 8){Write-Host 'Senha curta demais.'; exit 2}; $salt=[guid]::NewGuid().ToString('N'); $sha=[Security.Cryptography.SHA256]::Create(); $h=[Convert]::ToBase64String($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($salt+$txt))); Set-Content -LiteralPath $env:ADMIN_FILE -Value ($salt+'|'+$h) -Encoding ASCII"
if errorlevel 1 (echo Nao foi possivel criar. & goto voltar)
icacls "%ADMIN_FILE%" /inheritance:r /grant:r "%USERNAME%:F" >nul 2>&1
call :log "Senha da Administracao criada"
goto admin_menu

:admin_menu
cls
echo ================= ADMINISTRACAO =================
echo  1 Trocar senha da Administracao
echo  2 Ver log do painel
echo  3 Abrir pasta de configuracao
echo  4 Mudar cor do painel
echo  5 Verificar nova versao (abre GitHub, nao baixa nada)
echo  6 Apagar senha da Administracao (cria outra no proximo acesso)
echo  0 Voltar
choice /c 1234560 /n /m "Escolha: "
set "OP=%errorlevel%"
if "%OP%"=="7" goto menu
if "%OP%"=="1" (del /q "%ADMIN_FILE%" >nul 2>&1 & goto admin_criar)
if "%OP%"=="2" (if exist "%LOG%" type "%LOG%" & goto voltar_admin)
if "%OP%"=="3" (start "" "%BASE%" & goto admin_menu)
if "%OP%"=="4" goto admin_cor
if "%OP%"=="5" (start "" "https://github.com/wesleybarross/painel_de_suporte/releases" & goto admin_menu)
if "%OP%"=="6" (call :confirmar_forte "Apagar a senha da Administracao deste computador?" && del /q "%ADMIN_FILE%" & goto menu)
goto admin_menu

:admin_cor
echo Cores: 0B azul, 0A verde, 0E amarelo, 07 padrao
set /p "NOVA_COR=Digite o codigo da cor: "
if not defined NOVA_COR goto admin_menu
>"%CONFIG%" echo cor=%NOVA_COR%
color %NOVA_COR%
goto admin_menu

:voltar_admin
echo.
pause
goto admin_menu

:confirmar
set "RESP="
set /p "RESP=%~1 [S/N] "
if /i "%RESP%"=="S" exit /b 0
echo Cancelado.
exit /b 1

:confirmar_forte
echo ATENCAO: %~1
set "RESP="
set /p "RESP=Digite SIM para continuar: "
if "%RESP%"=="SIM" exit /b 0
echo Cancelado.
exit /b 1

:admin_windows
net session >nul 2>&1
if not errorlevel 1 exit /b 0
echo Esta acao precisa de Administrador do Windows.
echo Feche e abra o painel com: botao direito ^> Executar como administrador.
exit /b 1

:resultado
set "COD=%errorlevel%"
if "%COD%"=="0" (echo. & echo Concluido sem erro reportado.) else (echo. & echo Terminou com codigo %COD%. Verifique a mensagem acima.)
call :log "%~1 codigo=%COD%"
exit /b 0

:log
>>"%LOG%" echo %DATE% %TIME% %USERNAME% %~1
exit /b 0

:voltar
echo.
pause
goto menu

:sair
call :log "Painel encerrado"
endlocal
exit /b 0
