function [ Err, ReturnedData, nSize ] = ReadInifile( AppName, KeyName, FileName, Format)
%  READINIFILE :Inifileを読み込む関数
%   [ Err, ReturnedData, nSize ] = ReadInifile( AppName, KeyName, FileName,
%   Format)
%
%   入力引数:
%       AppName:    セクション名
%       KeyName:    キー名
%       FileName:   .ini ファイルの名前
%       Format: 出力形式('number' or 'string')
%
%   出力引数：
%       ReturnedData: 該当する文字列
%       nSize:  文字列サイズ

    Err = 0;
    
    if nargin <= 3
        temp_mode = 0;
        ReturnedData = '';
        nSize = 0;
    else
        if strcmpi(Format, 'number') == 1
            temp_mode = 1;
            ReturnedData = [];
            nSize = 0;
        elseif strcmpi(Format, 'string') == 1
            temp_mode = 2;
            ReturnedData = '';
            nSize = 0;
        else
            Err = -1;
            ReturnedData = [];
            nSize = 0;
        end
    end
        
    tempAppName = '';
    tempKeyName = '';
    
    [fp] = fopen(FileName);
  
    if fp <= 0, Err = -2; return; end % Fileが存在しない
    tempdata = textscan(fp, '%s', 'delimiter', '\n');
    fclose(fp);
    
    data  = tempdata{1};
    datasize = size(data,1);

    for i_data = 1:datasize
        str = strtrim(data{i_data});
        
        %コメント(';'もしくは'#'で開始)の削除
        n_comment = [strfind(str, ';') strfind(str, '#')];
        if isempty(n_comment) ~= 1
            
            if min(n_comment) == 1
                str = '';
            else
                str = str(1:min(n_comment)-1);
            end
            
        end
         
        if isempty(str) ~= 1
            n_sectionstart =  strfind(str, '[');
            n_sectionend = strfind(str, ']');
            n_equal = strfind(str, '=');
            
            if length(n_sectionstart) == 1 && length(n_sectionend) == 1 %Sectionの設定行の場合
                if (n_sectionstart == 1) && (n_sectionstart < n_sectionend-1)
                    tempAppName = str(n_sectionstart(1)+1:n_sectionend(1)-1);
                    tempKeyName = '';
                end
            elseif length(n_equal) == 1 %パラメータの設定行の場合
                if n_equal > 1
                    tempKeyName = str(1:n_equal-1);
                    if n_equal < length(str)
                        tempReturnedData = strtrim(str(n_equal+1:end));
                    elseif n_equal == length(str)
                        tempReturnedData = '';
                    end
                end
            else
                Err = -3; % 無効行が存在する場合
                return
            end
            
            if strcmp(strtrim(tempAppName), strtrim(AppName)) == 1 ...
                    && strcmp(strtrim(tempKeyName), strtrim(KeyName)) == 1
                switch temp_mode
                    case 0
                        if strcmp(tempReturnedData(1), '''') == 1 && length(tempReturnedData) >= 2
                            tempReturnedData = tempReturnedData(2:end);
                        end
                        if strcmp(tempReturnedData(end), '''') == 1 && length(tempReturnedData) >= 2
                            tempReturnedData = tempReturnedData(1:end-1);
                        end
                        ReturnedData = tempReturnedData;
                        nSize = length(ReturnedData);
                    case 1
                        if strcmp(tempReturnedData, '')
                            ReturnedData = [];
                            nSize = 0;
                        else
                            tempdata = textscan(tempReturnedData, '%s', 'delimiter', ',');
                            ReturnedData = str2double(tempdata{:});
                            nSize = length(ReturnedData);
                        end
                    case 2
                        if strcmp(tempReturnedData, '')
                            ReturnedData = '';
                            nSize = 0;
                            return
                        end
                        tempdata = textscan(tempReturnedData, '%s', 'delimiter', ',');
                        tempdata = tempdata{:};
                        if strcmp(tempReturnedData(end),',')
                            tempdata{end+1} = '';
                        end
                        for i_tempdata = 1:length(tempdata)
                            tempstr = strtrim(tempdata{i_tempdata});
                            if length(tempstr) >= 2 && strcmp(tempstr(1), '''') == 1
                                tempstr = tempstr(2:end);
                            end
                            if length(tempstr) >= 2 && strcmp(tempstr(end), '''') == 1
                                tempstr = tempstr(1:end-1);
                            end
                            tempdata{i_tempdata} = tempstr;
                        end
                        ReturnedData = tempdata;
                        nSize = length(ReturnedData);
                    otherwise
                        Err = -4;
                end
                return
            end
        end
    end
    Err = -5;
    