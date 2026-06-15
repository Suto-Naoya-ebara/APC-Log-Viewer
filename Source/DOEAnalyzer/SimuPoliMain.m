function [err, SimuResult] = SimuPoliMain(CmpProcCondi, IniProfile, PoliRecipe)
%
%    Main Routine for CMP Profile CLC Simulation for C-Matrix Adaptive Control
%
%                   Coded on Oct. 20, 2013    by Yoichi KOBAYASHI
%                   Modified
%
%    definition of conditions
%
%%%%

    err=0;
    SimuResult = [];
    
    u0 = PoliRecipe.abp;
    
    PolishTime = PoliRecipe.PolishTime;
    TableSpeed = PoliRecipe.TableSpeed;

    time = 0:60000/TableSpeed:PolishTime*1000; 
    N = numel(time);

    %%% Initial Profile
    Monitor_radius = CmpProcCondi.radius;
    IniRadius = IniProfile.Radius;
    IniThick = IniProfile.Thick;
    if IniRadius(1)>0
        IniRadius = [0; IniRadius];
        IniThick = [IniThick(1); IniThick];
    end
    if IniRadius(end)<CmpProcCondi.WaferSize/2
        IniRadius = [IniRadius; CmpProcCondi.WaferSize/2];
        IniThick = [IniThick; IniThick(end)];
    end
    ProfileData = interp1(IniRadius, IniThick, Monitor_radius);
    ProfileData_hist = NaN * ones(size(ProfileData, 1), N);
    ProfileData_hist(:, 1) = ProfileData;
    
    uk = u0;
    
    ukhist = [];

    for n = 1:N
        ctime = round(time(n));
        [ProfileData] = PolishModel(ctime, uk, 60000/TableSpeed, CmpProcCondi, ProfileData, Monitor_radius);
        ProfileData_hist(:, n) = ProfileData;
        ukhist = [ukhist uk];
    end
    SimuResult.time = time;
    SimuResult.ProfileData = ProfileData_hist;
    SimuResult.ABP = ukhist;
    SimuResult.MonitorRadius = Monitor_radius;
        
