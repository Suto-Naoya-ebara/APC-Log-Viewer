addpath('.\Source\MATtoCSV');
addpath('.\Source\Arealess APC Recipe Editor');
addpath('.\Source\DLL');

mcc -o 'ArealessAPCRecipeEditor' -e -d Exe inifileMAKER.m RecipeEditorVersion.rc
                              