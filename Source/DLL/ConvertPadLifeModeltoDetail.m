function [Err,GroupInfo] = ConvertPadLifeModeltoDetail(GroupInfoFileName,mode)
    %%%
    % Because PadLifeModel is too large to save into GroupInfox.mat
    % save trans the PadLifeModel in
    % .\GroupInfoDetail\PadLifeModel\GroupName
    % parameter
    % 0=Check PadLifeModelPath is in PadLifeModel
    % 1=Rewrite all file in subfolder into GroupInfo
    % 2=Write all GroupInfo.PadLifeModel into subforder
    %%%
    Err = 0;
    if exist('mode', 'var') == 0
        mode = 0;
    end
	switch mode
	    case 0 %Check Version:PadLifeModelPath is exist in PadLifeModel
	        
	    case 1 %Rewrite all file in subfolder into GroupInfo (Roll back Function)
	        
	    case 2 %Write all GroupInfo.PadLifeModel into subforder
	        try
	            data = load(GroupInfoFileName);
	            [Err, WorkFolder] = GetWorkFolder();
	            if Err ~= 0, return, end
                TableNumber = GroupInfoFileName(end-4);
	            PadLifeModelFolder=[WorkFolder GetGroupInfoDetailFolder('PadLifeModel',TableNumber)];
	            if ~exist(PadLifeModelFolder,'dir')
	                mkdir(PadLifeModelFolder);
	            end
	            if exist(PadLifeModelFolder,'dir')
	                for iGroup = numel(data.GroupInfo):-1:1
	                    if ~isempty(data.GroupInfo(iGroup).GroupName)
	                        tempGroupName=data.GroupInfo(iGroup).GroupName;
	                        if isfield(data.GroupInfo(iGroup),'PadLifeModel') &&...
                                    isstruct(data.GroupInfo(iGroup).PadLifeModel)&&...
                                    ~isfield(data.GroupInfo(iGroup).PadLifeModel,'PadLifeModelPath')
	                            tempPadLifeModel = data.GroupInfo(iGroup).PadLifeModel;
                                tempPadLifeModel.PadLifeModelPath = [PadLifeModelFolder tempGroupName '.mat'];
	                            save(tempPadLifeModel.PadLifeModelPath,'-struct','tempPadLifeModel');
	                            data.GroupInfo(iGroup).PadLifeModel = struct('PadLifeModelPath', tempPadLifeModel.PadLifeModelPath);
	                        end
	                    end
	                end
	                GroupInfo = data.GroupInfo;
	                CreatedTime = data.CreatedTime;
	                UpdatedTime = data.UpdatedTime;
	                save(GroupInfoFileName, 'CreatedTime', 'UpdatedTime','GroupInfo', '-append');
	            end
	        catch ME
	            % If the directory does not exist, create it
	            if ~exist([WorkFolder 'Log\AirbagPressAPC\'], 'dir')
	                mkdir([WorkFolder 'Log\AirbagPressAPC\'])
	            end
	            save([WorkFolder 'Log\AirbagPressAPC\' 'CommonError-' datestr(now,'yyyymmddHHMMSS FFF') '-Fail2ConverPadLifeModel.mat' ])
	        end
		otherwise
	end
end