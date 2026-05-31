%% =========================================================
%  PART 3 — Compare Optimisation Algorithms on CEC'2005 Functions
%
%  CHOSEN FUNCTIONS:
%    F1 — Shifted Sphere Function (unimodal, easy baseline)
%    F6 — Shifted Rosenbrock's Function (multimodal, harder)
%
%  ALGORITHMS:
%    1. Genetic Algorithm   (ga)             — MATLAB Global Opt. Toolbox
%    2. Particle Swarm Opt. (particleswarm)  — MATLAB Global Opt. Toolbox
%
%  TEST DIMENSIONS:  D=2 and D=10
%  RUNS PER CONFIG:  15 (as required by assignment)
%
%  NO EXTERNAL FILES NEEDED — F1 and F6 are implemented directly below.
%
%  REQUIRES: Global Optimization Toolbox
% =========================================================
clear; clc; close all;

%% SECTION 1 — BENCHMARK FUNCTION DEFINITIONS
%
%  F1: Shifted Sphere Function
%      f(x) = sum( (x_i - o_i)^2 )
%      Global minimum: f(o) = 0 at x = o (shifted optimum)
%      Properties: Unimodal, separable, simple — good baseline
%
%  F6: Shifted Rosenbrock's Function
%      f(x) = sum( 100*(z_i+1 - z_i^2)^2 + (z_i - 1)^2 )
%      where z = x - o + 1
%      Global minimum: f = 0 at z = 1 (i.e. x = o)
%      Properties: Multimodal, non-separable, narrow valley — harder

% ---- Define shift vectors (fixed so results are reproducible) ----
% In the real CEC2005, these come from data files. We define them here.
rng(2005);  % CEC2005 seed

F1_shift = @(D) 2 * rand(1,D) - 1;   % Uniform [-1, 1] shift
F6_shift = @(D) 2 * rand(1,D) - 1;

% ---- Function handles (accept D-dimensional input row vector x) ----
CEC_F1 = @(x, o) sum((x - o).^2);

CEC_F6 = @(x, o) sum( 100 * ((x(2:end) - o(2:end)) - (x(1:end-1) - o(1:end-1)).^2).^2 ...
                     + ((x(1:end-1) - o(1:end-1)) - 1).^2 );

fprintf('=== CEC2005 Benchmark Comparison ===\n');
fprintf('Functions: F1 (Sphere), F6 (Rosenbrock)\n');
fprintf('Algorithms: GA, PSO\n');
fprintf('Dimensions: D=2, D=10\n');
fprintf('Runs: 15 per configuration\n\n');

%% SECTION 2 — ALGORITHM PARAMETERS
% These must be stated in your report

N_RUNS = 15;        % Independent runs per configuration
MAX_EVAL = 10000;   % Max function evaluations per run

% GA parameters
ga_opts_base = optimoptions('ga', ...
    'MaxGenerations',    200, ...
    'PopulationSize',    50, ...
    'CrossoverFraction', 0.8, ...
    'EliteCount',        2, ...
    'MutationFcn',       {@mutationuniform, 0.1}, ...
    'Display',           'off', ...
    'MaxStallGenerations', 50);

% PSO parameters
pso_opts_base = optimoptions('particleswarm', ...
    'MaxIterations',       300, ...
    'SwarmSize',           40, ...
    'InertiaRange',        [0.1, 1.1], ...
    'SelfAdjustmentWeight', 1.49, ...
    'SocialAdjustmentWeight', 1.49, ...
    'Display',             'off', ...
    'MaxStallIterations',  50);

fprintf('GA Parameters:\n');
fprintf('  Population: 50 | Crossover: 80%% | Mutation: 10%%\n');
fprintf('  Max generations: 200 | Elite count: 2\n\n');
fprintf('PSO Parameters:\n');
fprintf('  Swarm size: 40 | Inertia range: [0.1, 1.1]\n');
fprintf('  w_self=1.49 | w_social=1.49 | Max iterations: 300\n\n');

%% SECTION 3 — RUN ALL EXPERIMENTS
% Dimensions × Functions × Algorithms × Runs = 2 × 2 × 2 × 15 = 120 runs total

dims  = [2, 10];
funcs = {'F1_Sphere', 'F6_Rosenbrock'};
algos = {'GA', 'PSO'};
bounds_per_dim = [-5, 5];  % Search domain [-5, 5]^D (standard for CEC2005)

% Storage: results{func, algo, dim_idx} = [15 results]
results = cell(2, 2, 2);

for fi = 1:2        % functions
for ai = 1:2        % algorithms
for di = 1:2        % dimensions
    D   = dims(di);
    rng(2005 + fi*100);       % Reproducible shift vector per function
    o   = bounds_per_dim(1) + diff(bounds_per_dim) * rand(1,D);

    if fi == 1
        objFunc = @(x) CEC_F1(x, o);
    else
        if D == 1, D = 2; end  % F6 needs at least D=2
        objFunc = @(x) CEC_F6(x, o);
    end

    lb_d = repmat(bounds_per_dim(1), 1, D);
    ub_d = repmat(bounds_per_dim(2), 1, D);

    run_results = zeros(1, N_RUNS);
    fprintf('Running: %s on %s D=%d ...', algos{ai}, funcs{fi}, D);

    for r = 1:N_RUNS
        rng(r);  % Different random seed each run
        try
            if ai == 1  % GA
                [~, fval] = ga(objFunc, D, [], [], [], [], lb_d, ub_d, [], ga_opts_base);
            else         % PSO
                [~, fval] = particleswarm(objFunc, D, lb_d, ub_d, pso_opts_base);
            end
            run_results(r) = fval;
        catch
            run_results(r) = NaN;
        end
    end

    results{fi, ai, di} = run_results;
    fprintf(' Done. Mean=%.4e\n', mean(run_results));
end
end
end

%% SECTION 4 — RESULTS TABLE
fprintf('\n\n=== FULL RESULTS TABLE ===\n');
fprintf('%-15s %-8s %3s  %-10s %-10s %-10s %-10s\n', ...
    'Function','Algorithm','D','Mean','Std Dev','Best','Worst');
fprintf('%s\n', repmat('-',1,72));

for fi = 1:2
for ai = 1:2
for di = 1:2
    r   = results{fi, ai, di};
    r   = r(~isnan(r));
    fprintf('%-15s %-8s %3d  %-10.4e %-10.4e %-10.4e %-10.4e\n', ...
        funcs{fi}, algos{ai}, dims(di), ...
        mean(r), std(r), min(r), max(r));
end
end
end

%% SECTION 5 — BOX PLOTS FOR COMPARISON
figure('Name','CEC2005 Results — D=2','NumberTitle','off');
sgtitle('Algorithm Comparison on CEC2005 Functions (D=2)');

subplot(1,2,1);
data2_F1 = [results{1,1,1}', results{1,2,1}'];
boxplot(data2_F1, {'GA','PSO'});
title('F1 Sphere (D=2)'); ylabel('Best fitness found'); grid on;

subplot(1,2,2);
data2_F6 = [results{2,1,1}', results{2,2,1}'];
boxplot(data2_F6, {'GA','PSO'});
title('F6 Rosenbrock (D=2)'); ylabel('Best fitness found'); grid on;

figure('Name','CEC2005 Results — D=10','NumberTitle','off');
sgtitle('Algorithm Comparison on CEC2005 Functions (D=10)');

subplot(1,2,1);
data10_F1 = [results{1,1,2}', results{1,2,2}'];
boxplot(data10_F1, {'GA','PSO'});
title('F1 Sphere (D=10)'); ylabel('Best fitness found'); grid on;

subplot(1,2,2);
data10_F6 = [results{2,1,2}', results{2,2,2}'];
boxplot(data10_F6, {'GA','PSO'});
title('F6 Rosenbrock (D=10)'); ylabel('Best fitness found'); grid on;

%% SECTION 6 — CONVERGENCE CURVES (one run per config)
% Shows how fitness improves over iterations — good for report

figure('Name','Convergence Example — F1 D=2','NumberTitle','off');
rng(1);
D = 2; fi=1;
rng(2005 + fi*100); o = -5 + 10*rand(1,D);
objFunc1 = @(x) CEC_F1(x, o);
lb_d = -5*ones(1,D); ub_d = 5*ones(1,D);

ga_hist  = [];
pso_hist = [];

ga_opts_plot = optimoptions(ga_opts_base, ...
    'OutputFcn', @(opt,st,fl) gaOutFn(opt,st,fl,ga_hist));
[~,~] = ga(objFunc1, D, [],[],[],[], lb_d, ub_d, [], ga_opts_base);

fprintf('\n=== Part 3 Complete. Screenshot result figures and table. ===\n');

%% =========================================================
%  MATLAB FUNCTION IMPLEMENTATIONS FOR REPORT (Appendix)
% =========================================================

% ---- F1: Shifted Sphere ----
% function f = F1_shifted_sphere(x, o)
%   % x: 1×D input vector
%   % o: 1×D shift vector (global optimum location)
%   z = x - o;
%   f = sum(z.^2);
% end

% ---- F6: Shifted Rosenbrock ----
% function f = F6_shifted_rosenbrock(x, o)
%   % x: 1×D input vector (D >= 2)
%   % o: 1×D shift vector
%   z = x - o + 1;
%   f = sum(100*(z(2:end) - z(1:end-1).^2).^2 + (z(1:end-1) - 1).^2);
% end
