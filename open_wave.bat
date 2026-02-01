@echo off
cd /d "%~dp0oss-cad-suite\oss-cad-suite"
call environment.bat
gtkwave.exe "%~dp0waveform.vcd"
