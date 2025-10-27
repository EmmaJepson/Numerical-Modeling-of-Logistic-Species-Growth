NUMERICAL METHODS FOR DIFFERENTIAL EQUATIONS PROJECT

Contents:
- main.m: Main simulation script
- models/: ODE definitions
  - logistic.m
  - competition.m  
  - seasonal_competition.m
- methods/: Numerical integrators
  - euler.m
  - midpoint.m
  - rk4.m

Main:
- `main.m` - Main script that:
  1. Defines models to simulate (logistic/competition/seasonal)
  2. Sets numerical methods (Euler/Midpoint/RK4)
  3. Runs simulations
  4. Calculates errors for logistic model
  5. Generates comparison plots

How to Use:
1. Open `main.m`
2. Uncomment models you want to run:
% logistic_models = {
%     struct('name','Logistic', ...),  % Remove % to enable
%     struct('name','Competition', ...),
%     struct('name','Seasonal', ...)
% };

3. Set parameters, make sure P0 is scalar for 1 species, vector (N=2) for two species:
T = 30; % Total simulation time
h = 0.5; % Time step size
P0 = 10; % Initial population(s)

4. Run in MATLAB:
>> main
5. View generated figures

What It Does:
- For each model, runs all 3 numerical methods
- Compares results to analytic solution (logistic) or ode45 (competition)
- Shows error vs step size for logistic model
- Plots population trajectories over time

Models included:
1. Single-species logistic growth
2. Competitive Lotka-Volterra
3. Seasonal competition model

Methods compared:
1. Forward Euler (1st order)
2. Midpoint (2nd order RK)
3. RK4 (4th order)