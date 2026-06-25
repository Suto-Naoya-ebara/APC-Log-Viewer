function [err, SimuResult] = SimuPoliOptimize(CmpProcCondi, IniProfile, PoliRecipe, ABPgroup)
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
    
    C = CmpProcCondi.C;
    D = CmpProcCondi.D;
    
    NumCondi = size(ABPgroup, 2);
    PolishTime = PoliRecipe.PolishTime;

    %%% Initial Profile
    Monitor_radius = CmpProcCondi.radius;
    IniRadius = IniProfile.Radius;
    IniThick = IniProfile.Thick;
%     if IniRadius(1)>0
%         IniRadius = [0; IniRadius];
%         IniThick = [IniThick(1); IniThick];
%     end
%     if IniRadius(end)<CmpProcCondi.WaferSize/2
%         IniRadius = [IniRadius; CmpProcCondi.WaferSize/2];
%         IniThick = [IniThick; IniThick(end)];
%     end
    PreProfile = interp1(IniRadius, IniThick, Monitor_radius);
    PostProfile = repmat(PreProfile,1,NumCondi) - ([C D]*[ABPgroup; ones(1,NumCondi)]) * PolishTime/60;
    
    SimuResult.PreProfile = PreProfile;
    SimuResult.PostProfile = PostProfile;
    SimuResult.MonitorRadius = Monitor_radius;
        
