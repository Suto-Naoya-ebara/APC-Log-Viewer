function [predict_data] = generate_points(train_data,current_data,filter)

    train_data = fix_radius(load('D:\Workspace\ProcessControl\AirbagPressureAPC\Source\Test_Program\Profile_generate\train_data.mat'));
    current_data = fix_radius(load('D:\Workspace\ProcessControl\AirbagPressureAPC\Source\Test_Program\Profile_generate\current_data.mat'));
    
    current_data.R=current_data.R(1:end-50);
    current_data.Thick=current_data.Thick(1:end-50);
    
    filter = struct();
    predict_data = [];
    
    % Check filter mode
    if isempty(filter)|| ~isfield(filter, 'Mode')
        filter = get_default_filter_mode();
    end
    
    switch filter.Mode
        case 'FitAve'
            predict_data = FitAve(train_data, current_data);
        case 'FitLastPoint'
            predict_data = FitLastPoint(train_data, current_data);
        case 'FirstOrderFitLastPoint'
            predict_data = FirstOrderFitLastPoint(train_data, current_data);
            % Implement Same Point logic here
        case 'ARMA'
            predict_data = ARMA(train_data, current_data);
        otherwise
            error('Unknown filter mode: %s', filter.Mode);
    end
    
    % Visualization of results
    figure;
    hold on;

    % Plot predicted data
    plot(predict_data.R, predict_data.Thick, 'b', 'DisplayName', 'Predicted');

    % Plot known current data
    plot(current_data.R, current_data.Thick, 'ro-', 'DisplayName', 'Known Data');

    % Plot train data on a secondary x-axis
    %yyaxis right; % Use right y-axis for train data
        switch filter.Mode
            case 'FitAve'
                diff_mean = predict_data.para.diff_mean;    
                plot(train_data.R, train_data.Thick, 'k--', 'DisplayName', 'Train Data');
                plot(train_data.R, train_data.Thick + diff_mean, 'g--', 'DisplayName', 'Train Fit');
            case 'FitLastPoint'            
                diff_last = predict_data.para.diff_last;
                plot(train_data.R, train_data.Thick, 'k--', 'DisplayName', 'Train Data');
                plot(train_data.R, train_data.Thick + diff_last, 'g--', 'DisplayName', 'Train Fit');
            case 'FirstOrderFitLastPoint'
                B = predict_data.para.B;
                C = predict_data.para.C;
                plot(train_data.R, train_data.Thick, 'k--', 'DisplayName', 'Train Data');
                plot(train_data.R, train_data.Thick.*B + C, 'g--', 'DisplayName', 'Train Fit');
            case 'ARMA'
                predict_data = ARMA(train_data, current_data);
            otherwise
                error('Unknown filter mode: %s', filter.Mode);
        end

    % Find dynamic boundary line starting point
    boundary_start_index = find(predict_data.Thick < min(current_data.Thick), 1);
    if ~isempty(boundary_start_index)
        boundary_value = predict_data.Thick(boundary_start_index);
        line([predict_data.R(boundary_start_index) max(predict_data.R)], ...
             [boundary_value boundary_value], ...
             'Color', 'k', 'LineStyle', '--', 'DisplayName', 'Boundary Line');
    end

    % Title and labels
    title('Model Prediction Results');
    xlabel('Radius');
    ylabel('Value');
    yyaxis left; % Switch back to left y-axis for primary data labels
    legend show;
    hold off;

end

function [default_setting] = get_default_filter_mode()
    default_setting = struct();
    default_setting.Mode = 'FitAve'; % Set a default mode
    %default_setting.Mode = 'FitLastPoint'; % Set a default mode
    %default_setting.Mode = 'FirstOrderFitLastPoint'; % Set a default mode
end

function [predict_data] = FitAve(train_data, current_data)
    DETERMINER = 0.1;
    MIN_R = 0;
    MAX_R = 150;
    % Define the radius range for predictions
    predict_data.R = MIN_R:DETERMINER:MAX_R;

    % Calculate diff average thicknesses
    predict_data.para.diff_mean = mean(current_data.Thick) - mean(train_data.Thick);

    % Initialize predict_data.Thick with NaN
    predict_data.Thick = NaN(size(predict_data.R));

    % Loop through each radius in predict_data.R
    for i = 1:length(predict_data.R)
        x = predict_data.R(i);
        if ismember(x, current_data.R)
            predict_data.Thick(i) = current_data.Thick(current_data.R == x);
        elseif ismember(x, current_data.R)
            predict_data.Thick(i) = train_data.Thick(train_data.R == x) + predict_data.para.diff_mean;
        else
            if x < min(train_data.R)
                predict_data.Thick(i) = train_data.Thick(train_data.R == min(train_data.R)) + predict_data.para.diff_mean;
            elseif x > max(train_data.R)
                predict_data.Thick(i) = train_data.Thick(train_data.R == max(train_data.R)) + predict_data.para.diff_mean;
            end
        end
    end
end

function [predict_data] = FitLastPoint(train_data, current_data)
    DETERMINER = 0.1;
    MIN_R = 0;
    MAX_R = 150;
    % Define the radius range for predictions
    predict_data.R = MIN_R:DETERMINER:MAX_R;

    % Calculate diff last thicknesses
    predict_data.para.diff_last = current_data.Thick(current_data.R == max(current_data.R))...
        - train_data.Thick(current_data.R == max(current_data.R))

    % Initialize predict_data.Thick with NaN
    predict_data.Thick = NaN(size(predict_data.R));

    % Loop through each radius in predict_data.R
    for i = 1:length(predict_data.R)
        x = predict_data.R(i);
        
        if ismember(x, current_data.R)
            predict_data.Thick(i) = current_data.Thick(current_data.R == x);
        elseif ismember(x, train_data.R)
            predict_data.Thick(i) = train_data.Thick(train_data.R == x) + predict_data.para.diff_last;
        else
            if x < min(train_data.R)
                predict_data.Thick(i) = train_data.Thick(train_data.R == min(train_data.R)) + predict_data.para.diff_last;
            elseif x > max(train_data.R)
                predict_data.Thick(i) = train_data.Thick(train_data.R == max(train_data.R)) + predict_data.para.diff_last;
            end
        end
    end
end
function [predict_data] = FirstOrderFitLastPoint(train_data, current_data)
    DETERMINER = 0.1;
    MIN_R = 0;
    MAX_R = 150;
    % Define the radius range for predictions
    predict_data.R = MIN_R:DETERMINER:MAX_R;

    % Ensure x and y are column vectors
    %train_data = train_data(:);
    %current_data = current_data(:);

    % Create the design matrix
    X = [ones(numel(current_data.Thick), 1), train_data.Thick(ismember(train_data.R, current_data.R))'];
    % Solve for coefficients A and B
    coefficients = X\current_data.Thick'; % This will give you [C; B]

    predict_data.para.B = coefficients(2); % Slope;
    predict_data.para.C = coefficients(1); % Intercept
    fix_data.R = train_data.R;
    fix_data.Thick = predict_data.para.B * train_data.Thick + predict_data.para.C;% Calculate fitted values
    % Calculate diff last thicknesses
    predict_data.para.diff_last = current_data.Thick(current_data.R == max(current_data.R))...
        - fix_data.Thick(current_data.R == max(current_data.R))

    % Initialize predict_data.Thick with NaN
    predict_data.Thick = NaN(size(predict_data.R));

    % Loop through each radius in predict_data.R
    for i = 1:length(predict_data.R)
        x = predict_data.R(i);
        
        if ismember(x, current_data.R)
            predict_data.Thick(i) = current_data.Thick(current_data.R == x);
        elseif ismember(x, fix_data.R)
            predict_data.Thick(i) = fix_data.Thick(fix_data.R == x) + predict_data.para.diff_last;
        else
            if x < min(fix_data.R)
                predict_data.Thick(i) = fix_data.Thick(fix_data.R == min(fix_data.R)) + predict_data.para.diff_last;
            elseif x > max(fix_data.R)
                predict_data.Thick(i) = fix_data.Thick(fix_data.R == max(fix_data.R)) + predict_data.para.diff_last;
            end
        end
    end
end
function [predict_data] = ARMA(train_data, current_data)
    predict_data = current_data; % Start with current data

    % Set ARMA model parameters
    p = 2; % Autoregressive order
    q = 2; % Moving average order

    % Fit autoregressive model
    A = aryule(train_data.Thick, p); % Ensure train data has enough points

    % Initialize forecasted values
    forecasted_values = zeros(1, 10);

    % Use filter function for forecasting
    for i = 1:10
        if i <= p
            forecasted_values(i) = A(1) * train_data.Thick(end) + ...
                                    sum(A(2:end) .* train_data.Thick(end-p+1:end-i+1));
        else
            forecasted_values(i) = A(1) * forecasted_values(i-1) + ...
                                    sum(A(2:end) .* forecasted_values(i-p:i-1));
        end

        % Update predicted data with new forecasted value
        predict_data.Thick(end + i) = forecasted_values(i); 
        predict_data.R(end + i) = max(current_data.R) + i * 0.1; % Update R accordingly (adjust as needed)
    end
end

function [fix_data] = fix_radius(origin_data)
    DETERMINER = 0.1;
    MIN_R = 0;
    MAX_R = 150;

    R = sqrt(origin_data.X_Point.^2 + origin_data.Y_Point.^2);
    Thick = origin_data.Thick;

    min_R = floor(min(R) / DETERMINER) * DETERMINER;  
    max_R = ceil(max(R) / DETERMINER) * DETERMINER;   
    fix_data.R = min_R:DETERMINER:max_R;       
    % Assuming R and Thick are your original data vectors
    [R_unique, unique_idx] = unique(R); % Get unique values and their indices
    Thick_unique = Thick(unique_idx);    % Corresponding thickness values

    % Now perform interpolation
    fix_data.Thick = interp1(R_unique, Thick_unique, fix_data.R, 'linear', 'extrap');
end