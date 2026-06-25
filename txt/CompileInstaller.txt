addpath(genpath('.\Source\Installer'));

mcc -o 'ArealessAPCInstaller' -e -d Exe ArealessAPCInstaller.m ArealessAPCInstaller.rc
