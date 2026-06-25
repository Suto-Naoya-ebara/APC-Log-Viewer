function [RemThickData] = CalcuRemProfile(PreThickData, PostThickData)

    PreThickUnit = PreThickData.ThickUnit;
    NumPreThickData = PreThickData.NumThickData;
    PreThick = PreThickData.Thick;
    Pre_X_Point = PreThickData.X_Point;
    Pre_Y_Point = PreThickData.Y_Point;

    PostThickUnit = PostThickData.ThickUnit;
    NumPostThickData = PostThickData.NumThickData;
    PostThick = PostThickData.Thick;
    Post_X_Point = PostThickData.X_Point;
    Post_Y_Point = PostThickData.Y_Point;
    
    RemThickUnit = min(PreThickUnit, PostThickUnit);
    if PreThickUnit ~= PostThickUnit
        if PreThickUnit == 0 && PostThickUnit == 1
            PostThick = PostThick*10;
        elseif PreThickUnit == 0 && PostThickUnit == 2
            PostThick = PostThick*10000;
        elseif PreThickUnit == 1 && PostThickUnit == 0
            PreThick = PreThick*10;
        elseif PreThickUnit == 1 && PostThickUnit == 2
            PostThick = PostThick*1000;
        elseif PreThickUnit == 2 && PostThickUnit == 0
            PreThick = PreThick*10000;
        else % PreThickUnit == 2 && PostThickUnit == 1
            PreThick = PreThick*1000;
        end
    end
        
    Pre_X_Point = round(Pre_X_Point*10)/10;
    Pre_Y_Point = round(Pre_Y_Point*10)/10;
    [uniqPre_R_Point, ia_pre, ic_pre] = unique(sqrt(Pre_X_Point.^2 + Pre_Y_Point.^2));
    uniqPreThick = NaN * ones(numel(uniqPre_R_Point), 1);
    for i_pt = 1:numel(uniqPre_R_Point)
        uniqPreThick(i_pt) = mean(PreThick(ic_pre==i_pt));
    end
    
    Post_X_Point = round(Post_X_Point*10)/10;
    Post_Y_Point = round(Post_Y_Point*10)/10;
    [uniqPost_R_Point, ia_post, ic_post] = unique(sqrt(Post_X_Point.^2 + Post_Y_Point.^2));
    uniqPostThick = NaN * ones(numel(uniqPost_R_Point), 1);
    for i_pt = 1:numel(uniqPost_R_Point)
        uniqPostThick(i_pt) = mean(PostThick(ic_post==i_pt));
    end
    
    Rem_Point = [Pre_X_Point, Pre_Y_Point];
    NewPoint = setdiff([Post_X_Point, Post_Y_Point], Rem_Point, 'rows');
    if ~isempty(NewPoint)
        Rem_Point = [Rem_Point; NewPoint];
    end
    [newRem_R_Point, ia_rem, ic_rem] = unique(sqrt(sum(Rem_Point.^2, 2)));
    
    if ~all(ismember(newRem_R_Point, uniqPre_R_Point))
        newPreThick = interp1(uniqPre_R_Point, uniqPreThick, newRem_R_Point);
        if newRem_R_Point(1)<uniqPre_R_Point(1)
            newPreThick(newRem_R_Point<uniqPre_R_Point(1)) = uniqPreThick(1);
        end
        if newRem_R_Point(end)>uniqPre_R_Point(end)
            newPreThick(newRem_R_Point>uniqPre_R_Point(end)) = uniqPreThick(end);
        end
    else
        newPreThick = uniqPreThick;
    end
    
    if ~all(ismember(newRem_R_Point, uniqPost_R_Point))
        newPostThick = interp1(uniqPost_R_Point, uniqPostThick, newRem_R_Point);
        if newRem_R_Point(1)<uniqPost_R_Point(1)
            newPostThick(newRem_R_Point<uniqPost_R_Point(1)) = uniqPostThick(1);
        end
        % if newRem_R_Point(end)>uniqPre_R_Point(end) Bug Fix 1.0.10.03
        if newRem_R_Point(end)>uniqPost_R_Point(end)
            newPostThick(newRem_R_Point>uniqPost_R_Point(end)) = uniqPostThick(end);
        end
    else
        newPostThick = uniqPostThick;
    end

    newRemThick = newPreThick-newPostThick;

    RemThick = newRemThick(ic_rem);
    
    RemThickData.ThickUnit = RemThickUnit;
    RemThickData.Thick = RemThick;
    RemThickData.NumThickData = numel(RemThick);
    RemThickData.X_Point = Rem_Point(:, 1);
    RemThickData.Y_Point = Rem_Point(:, 2);
    