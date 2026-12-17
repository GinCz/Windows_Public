@echo off
setlocal EnableExtensions
cd /d "%~dp0"
echo [GIN-PDF-RW] Compiling v030 binaries via Microsoft .NET csc.exe...

set "CSC="
set "WPFDIR="
if exist "%SystemRoot%\Microsoft.NET\Framework64\v4.0.30319\csc.exe" (
    set "CSC=%SystemRoot%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
    set "WPFDIR=%SystemRoot%\Microsoft.NET\Framework64\v4.0.30319\WPF"
)
if not defined CSC if exist "%SystemRoot%\Microsoft.NET\Framework\v4.0.30319\csc.exe" (
    set "CSC=%SystemRoot%\Microsoft.NET\Framework\v4.0.30319\csc.exe"
    set "WPFDIR=%SystemRoot%\Microsoft.NET\Framework\v4.0.30319\WPF"
)

if not defined CSC (
    echo [ERROR] csc.exe not found!
    exit /b 1
)

echo [1/3] Compiling Uninstall.exe...
"%CSC%" /nologo /target:winexe /optimize+ /platform:anycpu ^
    /win32icon:app.ico /lib:"%WPFDIR%" ^
    /r:PresentationFramework.dll,PresentationCore.dll,WindowsBase.dll,System.Xaml.dll,System.dll,System.Windows.Forms.dll,Microsoft.Win32.Primitives.dll ^
    /out:Uninstall.exe Uninstall.cs
if %ERRORLEVEL% neq 0 exit /b %ERRORLEVEL%

echo [2/3] Compiling GIN-PDF-RW.exe...
"%CSC%" /nologo /target:winexe /optimize+ /platform:anycpu ^
    /win32icon:app.ico /lib:"%WPFDIR%" ^
    /r:PresentationFramework.dll,PresentationCore.dll,WindowsBase.dll,System.Xaml.dll,System.dll,System.Drawing.dll,System.Windows.Forms.dll,System.Core.dll,Microsoft.CSharp.dll ^
    /out:GIN-PDF-RW.exe App.cs TextExtract.cs
if %ERRORLEVEL% neq 0 exit /b %ERRORLEVEL%

echo [3/3] Compiling Setup.exe with embedded resources...
"%CSC%" /nologo /target:winexe /optimize+ /platform:anycpu ^
    /win32icon:app.ico /lib:"%WPFDIR%" ^
    /resource:GIN-PDF-RW.exe,GIN-PDF-RW.exe ^
    /resource:Uninstall.exe,Uninstall.exe ^
    /resource:app.ico,app.ico ^
    /r:PresentationFramework.dll,PresentationCore.dll,WindowsBase.dll,System.Xaml.dll,System.dll,System.Drawing.dll,System.Windows.Forms.dll,System.Core.dll,Microsoft.CSharp.dll ^
    /out:..\GIN-PDF-RW_v030_Setup.exe Setup.cs

if %ERRORLEVEL% equ 0 (
    echo [SUCCESS] Build completed successfully! GIN-PDF-RW_v030_Setup.exe created.
) else (
    echo [ERROR] Build failed!
    exit /b %ERRORLEVEL%
)
