AlarmCondi.PreThickUnit=1;
AlarmCondi.PreThickIncMax=10;
AlarmCondi.PreThickDecMax=10;

PreThickData.ThickUnit = 1;
PreThickData.X_Point = [5;20;30;40;50;60;70;80;90;100;110;125;135;145;147;0];
PreThickData.Y_Point = [0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0;90];
PreThickData.Thick = [100; 101; 102; 103; 104; 105; 106; 107; 108; 109; 110; 101; 102; 103; 104; 110];

RefPreThickData.ThickUnit = 1;
RefPreThickData.X_Point = [10;20;30;40;50;60;70;80;90;100;110;120;130;140;145;0];
RefPreThickData.Y_Point = [0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0;90];
RefPreThickData.Thick = [100; 101; 102; 123; 83; 105; 106; 118; 108; 109; 110; 101; 102; 103; 104; 105];

NumABP = 8;
AreaInnerRadius = [0;25;55;80;103;120;130;140];
AreaOuterRadius = [25;55;80;103;120;130;140;148];


Abnormality = CheckPreThickAbnormality(PreThickData, RefPreThickData, AlarmCondi);

AreaWithData = [];
Ini_R_Point = sqrt(PreThickData.X_Point.^2 + PreThickData.Y_Point.^2);
for i_pt = 1:numel(Abnormality)
    if ~Abnormality(i_pt)
        AreaWithData = [AreaWithData; find(Ini_R_Point(i_pt)>AreaInnerRadius & Ini_R_Point(i_pt)<AreaOuterRadius)];
    end
end
~isequal(unique(AreaWithData), (1:NumABP)')
