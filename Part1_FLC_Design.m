%% =========================================================
%  PART 1 — Fuzzy Logic Controller (FLC) for Smart Living Room
%  Intelligent Assistive Care Environment
%  
%  SCENARIO: Disabled resident's living room automation
%  INPUTS :  Temperature (°C), Light Level (lux), Time of Day (hour)
%  OUTPUTS:  Fan/Heater Power (%), Blind Position (%)
%
%  Run this file section by section using Ctrl+Enter on each section
%  OR press F5 / Run to execute everything at once.
% =========================================================
clear; clc; close all;

%% SECTION 1 — BUILD THE FUZZY INFERENCE SYSTEM (Mamdani)
% We use Mamdani because:
%   - Outputs are interpretable fuzzy sets (not just numbers)
%   - Rules read like natural language — easy to justify in report
%   - Standard choice for human comfort control systems

fis = mamfis('Name', 'SmartLivingRoom');

% ---- INPUT 1: Room Temperature (°C) ----
% Range: 0 to 40 degrees Celsius (realistic indoor range)
fis = addInput(fis, [0 40], 'Name', 'Temperature');

% Three fuzzy sets: Cold, Comfortable, Hot
% Using trimf (triangular MFs) — simple, interpretable, widely used
% Parameters: [left_base, peak, right_base]
fis = addMF(fis, 'Temperature', 'trimf', [0  0  18],  'Name', 'Cold');
fis = addMF(fis, 'Temperature', 'trimf', [14 22 30],  'Name', 'Comfortable');
fis = addMF(fis, 'Temperature', 'trimf', [26 40 40],  'Name', 'Hot');

% ---- INPUT 2: Light Level (lux) ----
% Range: 0 to 1000 lux (dark room to bright sunlight indoors)
fis = addInput(fis, [0 1000], 'Name', 'LightLevel');

fis = addMF(fis, 'LightLevel', 'trimf', [0    0   300],  'Name', 'Dark');
fis = addMF(fis, 'LightLevel', 'trimf', [200  500  800], 'Name', 'Moderate');
fis = addMF(fis, 'LightLevel', 'trimf', [700 1000 1000], 'Name', 'Bright');

% ---- INPUT 3: Time of Day (hour, 0–24) ----
% Helps capture user routine (sleeping at night, active during day)
fis = addInput(fis, [0 24], 'Name', 'TimeOfDay');

fis = addMF(fis, 'TimeOfDay', 'trimf', [0   3   8],  'Name', 'Night');
fis = addMF(fis, 'TimeOfDay', 'trimf', [6  12  18],  'Name', 'Day');
fis = addMF(fis, 'TimeOfDay', 'trimf', [16 21  24],  'Name', 'Evening');

% ---- OUTPUT 1: HVAC Power (%) ----
% 0 = fully off, 100 = full heater or fan power
% Negative side = heater, positive side = fan (we model as 0-100%)
fis = addOutput(fis, [0 100], 'Name', 'HVACPower');

fis = addMF(fis, 'HVACPower', 'trimf', [0   0   30],  'Name', 'Off');
fis = addMF(fis, 'HVACPower', 'trimf', [20 40  60],   'Name', 'Low');
fis = addMF(fis, 'HVACPower', 'trimf', [50 70  85],   'Name', 'Medium');
fis = addMF(fis, 'HVACPower', 'trimf', [75 100 100],  'Name', 'High');

% ---- OUTPUT 2: Blind Position (%) ----
% 0 = fully open (max light), 100 = fully closed (no light)
fis = addOutput(fis, [0 100], 'Name', 'BlindPosition');

fis = addMF(fis, 'BlindPosition', 'trimf', [0   0   30],  'Name', 'Open');
fis = addMF(fis, 'BlindPosition', 'trimf', [20 50  80],   'Name', 'HalfOpen');
fis = addMF(fis, 'BlindPosition', 'trimf', [70 100 100],  'Name', 'Closed');

%% SECTION 2 — DEFINE FUZZY RULES
% Format: [In1_MF  In2_MF  In3_MF  Out1_MF  Out2_MF  Weight  AND(1)/OR(2)]
% MF index 0 = "don't care" (any value)
% These 12 rules capture the key comfort scenarios for a disabled resident

ruleList = [
% Temp   Light   Time   HVAC  Blind  Weight  Operator
  3      0       0      4     3      1       1;  % Hot any any → High HVAC, Closed blinds
  3      3       2      4     3      1       1;  % Hot Bright Day → High HVAC, Closed
  1      0       0      3     1      1       1;  % Cold any any → Medium HVAC(heat), Open
  1      0       1      4     1      1       1;  % Cold Night any → High heat, Open
  2      2       2      1     2      1       1;  % Comfortable Moderate Day → Off HVAC, HalfOpen
  2      1       1      2     1      1       1;  % Comfortable Dark Night → Low HVAC, Open
  2      3       2      2     3      1       1;  % Comfortable Bright Day → Low HVAC, Closed
  3      1       1      3     2      1       1;  % Hot Dark Night → Medium fan, HalfOpen
  1      3       2      2     2      1       1;  % Cold Bright Day → Low heat, HalfOpen
  2      2       3      1     2      1       1;  % Comfortable Moderate Evening → Off, HalfOpen
  1      1       3      3     1      1       1;  % Cold Dark Evening → Medium heat, Open
  3      3       3      4     3      1       1;  % Hot Bright Evening → High fan, Closed
];

fis = addRule(fis, ruleList);

disp('=== FLC Built Successfully ===');
disp(['Number of inputs:  ' num2str(numel(fis.Inputs))]);
disp(['Number of outputs: ' num2str(numel(fis.Outputs))]);
disp(['Number of rules:   ' num2str(numel(fis.Rules))]);

%% SECTION 3 — VISUALISE MEMBERSHIP FUNCTIONS
% These screenshots go in your report (Section: Membership Function Design)

figure('Name','Input MFs — Temperature','NumberTitle','off');
plotmf(fis, 'input', 1);
title('Input 1: Temperature Membership Functions');
xlabel('Temperature (°C)'); ylabel('Membership Degree');

figure('Name','Input MFs — Light Level','NumberTitle','off');
plotmf(fis, 'input', 2);
title('Input 2: Light Level Membership Functions');
xlabel('Light Level (lux)'); ylabel('Membership Degree');

figure('Name','Input MFs — Time of Day','NumberTitle','off');
plotmf(fis, 'input', 3);
title('Input 3: Time of Day Membership Functions');
xlabel('Time of Day (hour)'); ylabel('Membership Degree');

figure('Name','Output MFs — HVAC Power','NumberTitle','off');
plotmf(fis, 'output', 1);
title('Output 1: HVAC Power Membership Functions');
xlabel('HVAC Power (%)'); ylabel('Membership Degree');

figure('Name','Output MFs — Blind Position','NumberTitle','off');
plotmf(fis, 'output', 2);
title('Output 2: Blind Position Membership Functions');
xlabel('Blind Position (%)'); ylabel('Membership Degree');

%% SECTION 4 — TEST THE FLC WITH SPECIFIC SCENARIOS
% These are your operational scenarios for the report

fprintf('\n=== SCENARIO TESTING ===\n');

% Scenario A: Hot summer afternoon, blinds should close, fan on full
scenA = [35, 900, 14];  % 35°C, 900 lux, 2pm
outA  = evalfis(fis, scenA);
fprintf('Scenario A (Hot+Bright+Afternoon): Temp=%.0f°C, Lux=%.0f, Hour=%.0f\n', scenA);
fprintf('  → HVAC Power = %.1f%%  |  Blind Position = %.1f%%\n\n', outA(1), outA(2));

% Scenario B: Cold dark winter night, heater on, blinds open
scenB = [10, 50, 2];   % 10°C, 50 lux, 2am
outB  = evalfis(fis, scenB);
fprintf('Scenario B (Cold+Dark+Night): Temp=%.0f°C, Lux=%.0f, Hour=%.0f\n', scenB);
fprintf('  → HVAC Power = %.1f%%  |  Blind Position = %.1f%%\n\n', outB(1), outB(2));

% Scenario C: Comfortable conditions midday
scenC = [22, 500, 12];  % 22°C, 500 lux, noon
outC  = evalfis(fis, scenC);
fprintf('Scenario C (Comfortable+Moderate+Noon): Temp=%.0f°C, Lux=%.0f, Hour=%.0f\n', scenC);
fprintf('  → HVAC Power = %.1f%%  |  Blind Position = %.1f%%\n\n', outC(1), outC(2));

%% SECTION 5 — CONTROL SURFACE PLOTS
% 3D surface showing how outputs vary with 2 inputs at once
% Screenshot these for your report (Section: Control Surface Analysis)

% Surface: Temperature vs LightLevel → HVAC Power (Time fixed at noon=12)
figure('Name','Control Surface: HVAC Power','NumberTitle','off');
gensurf(fis, [1 2], 1, [20 20], 12);
title('Control Surface: Temperature & Light → HVAC Power');
xlabel('Temperature (°C)'); ylabel('Light Level (lux)'); zlabel('HVAC Power (%)');
colorbar;

% Surface: Temperature vs LightLevel → Blind Position
figure('Name','Control Surface: Blind Position','NumberTitle','off');
gensurf(fis, [1 2], 2, [20 20], 12);
title('Control Surface: Temperature & Light → Blind Position');
xlabel('Temperature (°C)'); ylabel('Light Level (lux)'); zlabel('Blind Position (%)');
colorbar;

%% SECTION 6 — GENERATE SYNTHETIC DATASET (needed for Part 2)
% This creates the (xi, yi) input-output pairs required by Part 2
% We sweep all combinations of inputs systematically

fprintf('=== Generating Dataset for Part 2 ===\n');

rng(42); % Fixed seed for reproducibility
nSamples = 500;

% Random inputs within valid ranges
T    = rand(nSamples,1) * 40;        % Temperature: 0–40°C
L    = rand(nSamples,1) * 1000;      % Light: 0–1000 lux
Time = rand(nSamples,1) * 24;        % Time: 0–24 hours

inputs  = [T, L, Time];
outputs = zeros(nSamples, 2);

for i = 1:nSamples
    outputs(i,:) = evalfis(fis, inputs(i,:));
end

% Save dataset as CSV — easy to load in Part 2
dataset = array2table([inputs, outputs], ...
    'VariableNames', {'Temperature','LightLevel','TimeOfDay','HVACPower','BlindPosition'});
writetable(dataset, 'FLC_Dataset.csv');

fprintf('Dataset saved: FLC_Dataset.csv (%d samples)\n', nSamples);
fprintf('Dataset preview (first 5 rows):\n');
disp(dataset(1:5,:));

%% SECTION 7 — SAVE THE FIS FOR USE IN PART 2
writeFIS(fis, 'SmartLivingRoom.fis');
fprintf('\nFIS saved as SmartLivingRoom.fis — load this in Part 2.\n');
fprintf('\n=== Part 1 Complete. Take screenshots of all figure windows. ===\n');
