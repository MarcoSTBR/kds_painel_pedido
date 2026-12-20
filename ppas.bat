@echo off
SET THEFILE=C:\ST\ProjetoAnequimPlus\Painel_Pedido\PainelPedidos.exe
echo Linking %THEFILE%
C:\lazarus46\fpc\3.2.2\bin\x86_64-win64\ld.exe -b pei-x86-64  --gc-sections  -s --subsystem windows --entry=_WinMainCRTStartup    -o C:\ST\ProjetoAnequimPlus\Painel_Pedido\PainelPedidos.exe C:\ST\ProjetoAnequimPlus\Painel_Pedido\link19388.res
if errorlevel 1 goto linkend
goto end
:asmend
echo An error occurred while assembling %THEFILE%
goto end
:linkend
echo An error occurred while linking %THEFILE%
:end
