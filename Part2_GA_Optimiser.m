%% =========================================================
%  PART 2 — Genetic Algorithm to Optimise FLC Membership Functions
%
%  PURPOSE: Use a GA to automatically tune the MF parameters
%           of the FLC built in Part 1, minimising prediction error
%           on the synthetic dataset generated in Part 1.
%
%  HOW IT WORKS:
%    - Each "chromosome" = one complete set of MF peak positions
%    - Fitness = Mean Squared Error (MSE) between GA-tuned FLC and dataset
%    - GA evolves the chromosome to minimise fitness (lower MSE = better)
%
%  REQUIRED FILES (from Part 1):
%    - SmartLivingRoom.fis
%    - FLC_Dataset.csv
%
%  REQUIRES: Global Optimization Toolbox (for ga() function)
% =========================================================
clear; clc; close all;

%% SECTION 1 — LOAD FIS AND DATASET FROM PART 1

fis     = readfis('SmartLivingRoom.fis');
dataset = readtable('FLC_Dataset.csv');

inputs  = table2array(dataset(:, 1:3));   % Temperature, LightLevel, TimeOfDay
targets = table2array(dataset(:, 4:5));   % HVACPower, BlindPosition

fprintf('Loaded FIS: %s\n', fis.Name);
fprintf('Loaded dataset: %d samples\n', size(inputs,1));

%% SECTION 2 — CHROMOSOME ENCODING
%
%  We optimise the PEAK (centre) values of all triangular MFs.
%  Left and right bases stay proportionally linked to prevent invalid MFs.
%
%  Chromosome structure (total = 15 parameters):
%    Temperature MF peaks:   Cold_peak, Comfortable_peak, Hot_peak     [3]
%    LightLevel MF peaks:    Dark_peak, Moderate_peak, Bright_peak      [3]
%    TimeOfDay MF peaks:     Night_peak, Day_peak, Evening_peak         [3]
%    HVACPower MF peaks:     Off_pk, Low_pk, Medium_pk, High_pk        [4]
%    BlindPosition MF peaks: Open_pk, HalfOpen_pk, Closed_pk           [3]
%                                                       TOTAL = 16 genes
%
%  For Sugeno model (see report discussion):
%    Chromosome would instead encode linear output coefficients (a, b, c)
%    for each rule's consequent: y = a*T + b*L + c*Time + d
%    So for 12 rules × 2 outputs × 4 coefficients = 96 parameters
%    Chromosome would be MUCH longer but output values more precise.

CHROM_LENGTH = 16;
fprintf('\n=== CHROMOSOME LENGTH: %d parameters ===\n', CHROM_LENGTH);
fprintf('Encoding: peak positions of all triangular MFs\n\n');

% ---- BOUNDS for each gene (must stay in valid input/output range) ----
% [Temperature peaks] 0-40
lb_T  = [2,  14, 28];  ub_T  = [12, 26, 40];
% [LightLevel peaks]  0-1000
lb_L  = [0,  200, 700]; ub_L  = [200, 600, 1000];
% [TimeOfDay peaks]   0-24
lb_Ti = [0,  8,  18];   ub_Ti = [6,  16,  24];
% [HVACPower peaks]   0-100
lb_H  = [0,  20, 50, 80]; ub_H  = [15, 45, 75, 100];
% [BlindPosition peaks] 0-100
lb_B  = [0,  30, 70]; ub_B  = [20, 70, 100];

lb = [lb_T, lb_L, lb_Ti, lb_H, lb_B];
ub = [ub_T, ub_L, ub_Ti, ub_H, ub_B];

%% SECTION 3 — FITNESS FUNCTION
% Defined at bottom of file as a nested function.
% It decodes the chromosome, rebuilds the FIS MFs, evaluates all
% inputs, and returns the MSE versus the dataset targets.

fitnessFunc = @(chrom) flc_fitness(chrom, fis, inputs, targets);

%% SECTION 4 — GA CONFIGURATION
% These parameters are reported in your write-up

PopSize      = 60;    % Population size — 60 individuals per generation
MaxGen       = 100;   % Maximum generations
CrossoverFraction = 0.8;  % 80% of new generation from crossover
EliteCount   = 3;     % Top 3 individuals survive unchanged (elitism)
MutationRate = 0.05;  % 5% chance of mutating any gene

options = optimoptions('ga', ...
    'PopulationSize',     PopSize, ...
    'MaxGenerations',     MaxGen, ...
    'CrossoverFraction',  CrossoverFraction, ...
    'EliteCount',         EliteCount, ...
    'MutationFcn',        {@mutationuniform, MutationRate}, ...
    'CrossoverFcn',       @crossoversinglepoint, ...
    'SelectionFcn',       @selectiontournament, ...
    'Display',            'iter', ...
    'PlotFcn',            {@gaplotbestf, @gaplotbestindiv}, ...
    'FunctionTolerance',  1e-6);

fprintf('=== GENETIC ALGORITHM PARAMETERS ===\n');
fprintf('Population size:     %d\n', PopSize);
fprintf('Max generations:     %d\n', MaxGen);
fprintf('Crossover fraction:  %.0f%%\n', CrossoverFraction*100);
fprintf('Elite count:         %d\n', EliteCount);
fprintf('Mutation rate:       %.0f%%\n', MutationRate*100);
fprintf('Selection:           Tournament\n');
fprintf('Crossover:           Single-point\n\n');
fprintf('Running GA optimisation... (this may take 1-2 minutes)\n\n');

%% SECTION 5 — RUN THE GA
tic;
[bestChrom, bestFitness, exitFlag, output] = ga( ...
    fitnessFunc, CHROM_LENGTH, [], [], [], [], lb, ub, [], options);
elapsed = toc;

fprintf('\n=== GA RESULTS ===\n');
fprintf('Best MSE achieved:   %.4f\n', bestFitness);
fprintf('Generations run:     %d\n', output.generations);
fprintf('Time elapsed:        %.1f seconds\n', elapsed);

%% SECTION 6 — COMPARE ORIGINAL VS OPTIMISED FLC

% Evaluate original FLC
origPred = zeros(size(inputs,1), 2);
for i = 1:size(inputs,1)
    origPred(i,:) = evalfis(fis, inputs(i,:));
end
origMSE = mean(mean((origPred - targets).^2));

% Build optimised FIS from best chromosome
fisTuned = applyChromosome(fis, bestChrom);

% Evaluate tuned FLC
tunedPred = zeros(size(inputs,1), 2);
for i = 1:size(inputs,1)
    tunedPred(i,:) = evalfis(fisTuned, inputs(i,:));
end
tunedMSE = mean(mean((tunedPred - targets).^2));

fprintf('\n=== PERFORMANCE COMPARISON ===\n');
fprintf('Original FLC MSE:  %.4f\n', origMSE);
fprintf('Optimised FLC MSE: %.4f\n', tunedMSE);
fprintf('Improvement:       %.1f%%\n\n', (origMSE - tunedMSE)/origMSE * 100);

%% SECTION 7 — PLOT COMPARISON
figure('Name','Original vs Optimised FLC Predictions','NumberTitle','off');
subplot(2,1,1);
plot(targets(:,1), 'k-', 'DisplayName', 'Target'); hold on;
plot(origPred(:,1),  'b--', 'DisplayName', 'Original FLC');
plot(tunedPred(:,1), 'r-',  'DisplayName', 'GA-Optimised FLC');
title('HVAC Power: Target vs FLC Predictions');
xlabel('Sample'); ylabel('HVAC Power (%)'); legend; grid on;

subplot(2,1,2);
plot(targets(:,2), 'k-', 'DisplayName', 'Target'); hold on;
plot(origPred(:,2),  'b--', 'DisplayName', 'Original FLC');
plot(tunedPred(:,2), 'r-',  'DisplayName', 'GA-Optimised FLC');
title('Blind Position: Target vs FLC Predictions');
xlabel('Sample'); ylabel('Blind Position (%)'); legend; grid on;

% Compare MF plots before/after
figure('Name','Temperature MFs: Original vs Optimised','NumberTitle','off');
subplot(1,2,1); plotmf(fis,      'input', 1); title('Original MFs');
subplot(1,2,2); plotmf(fisTuned, 'input', 1); title('GA-Optimised MFs');

% Save optimised FIS
writeFIS(fisTuned, 'SmartLivingRoom_Optimised.fis');
fprintf('Optimised FIS saved: SmartLivingRoom_Optimised.fis\n');
fprintf('\n=== Part 2 Complete. Screenshot all figure windows. ===\n');

%% =========================================================
%  LOCAL FUNCTIONS (placed at end of file as required by MATLAB)
% =========================================================

function mse = flc_fitness(chrom, fis, inputs, targets)
%FLC_FITNESS  Decode chromosome → rebuild FIS → compute MSE
    try
        fisTuned = applyChromosome(fis, chrom);
        nSamples = size(inputs, 1);
        pred     = zeros(nSamples, 2);
        for i = 1:nSamples
            pred(i,:) = evalfis(fisTuned, inputs(i,:));
        end
        mse = mean(mean((pred - targets).^2));
    catch
        mse = 1e6;  % Penalise invalid chromosomes heavily
    end
end

function fisTuned = applyChromosome(fis, chrom)
%APPLYCHROMOSOME  Set MF peak values from chromosome genes
%  Genes:  [T1 T2 T3 | L1 L2 L3 | Ti1 Ti2 Ti3 | H1 H2 H3 H4 | B1 B2 B3]

    % Extract gene groups
    g_T  = chrom(1:3);    % Temperature peaks
    g_L  = chrom(4:6);    % LightLevel peaks
    g_Ti = chrom(7:9);    % TimeOfDay peaks
    g_H  = chrom(10:13);  % HVACPower peaks
    g_B  = chrom(14:16);  % BlindPosition peaks

    fisTuned = fis;

    % --- Temperature (range 0-40) ---
    halfW = [9, 8, 7];  % half-widths for each MF
    for k = 1:3
        p = g_T(k);
        fisTuned.Inputs(1).MembershipFunctions(k).Parameters = ...
            [max(0, p-halfW(k)), p, min(40, p+halfW(k))];
    end

    % --- LightLevel (range 0-1000) ---
    halfW = [150, 200, 150];
    for k = 1:3
        p = g_L(k);
        fisTuned.Inputs(2).MembershipFunctions(k).Parameters = ...
            [max(0, p-halfW(k)), p, min(1000, p+halfW(k))];
    end

    % --- TimeOfDay (range 0-24) ---
    halfW = [4, 5, 4];
    for k = 1:3
        p = g_Ti(k);
        fisTuned.Inputs(3).MembershipFunctions(k).Parameters = ...
            [max(0, p-halfW(k)), p, min(24, p+halfW(k))];
    end

    % --- HVACPower (range 0-100) ---
    halfW = [12, 15, 15, 12];
    for k = 1:4
        p = g_H(k);
        fisTuned.Outputs(1).MembershipFunctions(k).Parameters = ...
            [max(0, p-halfW(k)), p, min(100, p+halfW(k))];
    end

    % --- BlindPosition (range 0-100) ---
    halfW = [12, 20, 15];
    for k = 1:3
        p = g_B(k);
        fisTuned.Outputs(2).MembershipFunctions(k).Parameters = ...
            [max(0, p-halfW(k)), p, min(100, p+halfW(k))];
    end
end
