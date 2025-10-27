addpath(".");

logistic_models = {
    %struct('name', 'Logistic', 'odefun', @models.logistic, 'params', {{0.3, 100}}),
    %struct('name', 'Competition', 'odefun', @models.competition, 'params', {{0.5, 100, 1.2, 0.2, 40, 0.8}}),
    struct('name', 'SeasonalCompetition', 'odefun', @models.seasonal_competition, 'params', {{0.5, 100, 20, pi/6, 1.2, 0.2, 50, 10, pi/3, 0.8}})
}; % comment out all but the one you are using

numerical_methods = {
    struct('name', 'ForwardEuler', 'solver', @methods.forward_euler, 'order', 1),
    struct('name', 'Midpoint', 'solver', @methods.midpoint, 'order', 2),
    struct('name', 'RK4', 'solver', @methods.RK4, 'order', 4),
};

% Parameters
T = 30;
h = 0.5;
P0 = [30; 50]; % scalar for singular species, vector (N=2) for coupled species

results = struct();

% Main simulation loop
for model_idx = 1:length(logistic_models)
    model = logistic_models{model_idx};
    results.(model.name) = struct();
    
    % Run all numerical methods
    for method_idx = 1:length(numerical_methods)
        method = numerical_methods{method_idx};
        [t, P] = method.solver(model.odefun, T, h, P0, model.params{:});
        results.(model.name).(method.name) = struct('t', t, 'P', P);
    end
end

% Convergence verification for logistic model (compared to analytic solution)
if any(strcmp(cellfun(@(x) x.name, logistic_models, 'UniformOutput', false), 'Logistic'))
    h_values = [1, 0.5, 0.25, 0.125];
    errors = containers.Map('KeyType','char','ValueType','any');
    orders = containers.Map({'ForwardEuler','Midpoint','RK4'}, [1,2,4]);
    
    fprintf('\n=== Convergence Rates ===\n');
    model_idx = find(strcmp(cellfun(@(x) x.name, logistic_models, 'UniformOutput', false), 'Logistic'));
    model = logistic_models{model_idx};
    P0_logistic = 10;
    
    % For each numerical method
    for method_idx = 1:length(numerical_methods)
        method = numerical_methods{method_idx};
        err_vals = zeros(size(h_values));
        
        % Calculate erros for each h-value
        for h_idx = 1:length(h_values)
            h = h_values(h_idx);
            [t_num, P_num] = method.solver(model.odefun, T, h, P0_logistic, model.params{:});
            P_analytic = models.solution(t_num, P0_logistic, model.params{:});
            
            % Calculate maximum error
            err_vals(h_idx) = max(abs(P_num - P_analytic));
        end
        
        errors(method.name) = err_vals;
        
        % Calculate convergence rates
        rates = log(err_vals(2:end)./err_vals(1:end-1))./log(h_values(2:end)./h_values(1:end-1));
        
        fprintf('%s convergence rates: ', method.name);
        fprintf('%.2f ', rates);
        fprintf('\n');
        
        % Plot convergence
        figure('Name', sprintf('%s Convergence', method.name));
        loglog(h_values, err_vals, 'o-', 'DisplayName', 'Observed');
        hold on;
        theoretical = h_values.^orders(method.name);
        loglog(h_values, theoretical*err_vals(1)/theoretical(1), '--', 'DisplayName', sprintf('h^%d', orders(method.name)));
        xlabel('Step Size (h)');
        ylabel('Max Absolute Error');
        title(sprintf('%s Convergence', method.name));
        legend();
        grid on;
    end
end

% Plot
colors = {'g', 'b', 'm'};

for model_idx = 1:length(logistic_models)
    model = logistic_models{model_idx};
    figure('Name', model.name);
    hold on;
    
    % Plot numerical methods
    for method_idx = 1:length(numerical_methods)
        method = numerical_methods{method_idx};
        data = results.(model.name).(method.name);
        
        if contains(model.name, 'Competition')
            plot(data.t, data.P(1,:), [colors{method_idx} '-'], 'DisplayName', sprintf('%s (P1)', method.name));
            plot(data.t, data.P(2,:), [colors{method_idx} '-.'], 'DisplayName', sprintf('%s (P2)', method.name));
        else
            plot(data.t, data.P, colors{method_idx}, 'DisplayName', method.name);
        end
    end

    % Add reference solution
    if strcmp(model.name, 'Logistic')
        P_analytic = models.solution(data.t, P0, model.params{:});
        plot(data.t, P_analytic, 'r-', 'DisplayName', 'Exact Solution');
    elseif contains(model.name, 'Competition')
        [t_ode, P_ode] = ode45(@(t,P) model.odefun(t,P,model.params{:}), [0 T], P0, odeset('RelTol',1e-6));
        plot(t_ode, P_ode(:,1), 'r-', 'DisplayName', 'ode45 (P1)');
        plot(t_ode, P_ode(:,2), 'r-.', 'DisplayName', 'ode45 (P2)');
    end

    xlabel('Time');
    ylabel('Population');
    title(sprintf('%s Model', model.name));
    legend();

    % Keep the same as SeasonalCompetition carrying capacities for plotting purposes
    t = 0:h:T;
    K1 = 100 + 20*sin(pi/6*t);
    K2 = 50 + 10*sin(pi/3*t);
    
    % Plot carrying capacity only if model is Seasonal
    if strcmp(model.name, 'SeasonalCompetition')
        figure;
        plot(t, K1, 'r-', 'DisplayName', 'K1(t)');
        hold on;
        plot(t, K2, 'b-', 'DisplayName', 'K2(t)');
        xlabel('Time');
        ylabel('Carrying Capacity');
        title('Seasonal Carrying Capacities');
        legend();
    end
end