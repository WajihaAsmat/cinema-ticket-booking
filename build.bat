@echo off
setlocal

set "IRVINE=C:\Irvine\Lib32"

if not defined WindowsSdkDir (
    echo Run this script from an x86 Native Tools Command Prompt for Visual Studio.
    exit /b 1
)

set "SDK_LIB=%WindowsSdkDir%Lib\%WindowsSDKLibVersion%"
if not exist "%IRVINE%\Irvine32.inc" (
    echo Irvine32 was not found at "%IRVINE%".
    echo Edit the IRVINE variable in build.bat to match your installation.
    exit /b 1
)

ml /nologo /c /coff /I"%IRVINE%" /Fo"CinemaTicketBooking.obj" "CinemaTicketBooking.asm"
if errorlevel 1 exit /b 1

link /nologo /SUBSYSTEM:CONSOLE ^
  /LIBPATH:"%SDK_LIB%um\x86" ^
  /LIBPATH:"%SDK_LIB%ucrt\x86" ^
  /LIBPATH:"%VCToolsInstallDir%lib\x86" ^
  /LIBPATH:"%IRVINE%" ^
  /OUT:"CinemaTicketBooking.exe" ^
  "CinemaTicketBooking.obj" "%IRVINE%\Irvine32.lib" kernel32.lib user32.lib
if errorlevel 1 exit /b 1

echo Built CinemaTicketBooking.exe
