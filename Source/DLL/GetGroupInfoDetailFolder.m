function [path] = GetGroupInfoDetailFolder(GroupInfoColumn,TableNumber)
	%%%
	%TableNumber is Numeric
	%Because load GroupInfo take too much time,
	%Seperate some infomation into sub folder
	%%%
	path=['GroupInfoDetail\' GroupInfoColumn '\'];
	switch GroupInfoColumn
	    case 'PadLifeModel'
	        path = ['GroupInfoDetail\PadLifeModel' num2str(TableNumber) '\'];
	    case 'GroupInfo'
	        % GroupInfo全体を個別ファイルに分割する場合
	        path = ['GroupInfoDetail\GroupInfo' num2str(TableNumber) '\'];
	    otherwise 
	        path=['GroupInfoDetail\' GroupInfoColumn num2str(TableNumber) '\'];
	end
end