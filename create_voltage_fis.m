%% create_voltage_fis.m - WITH VISUALIZATION
function create_voltage_fis()
% CREATE_VOLTAGE_FIS Creates fuzzy inference system for voltage control

clear all; close all; clc;

%% Create FIS
fis = mamfis('Name', 'Voltage_Controller_FIS');

%% ========== INPUT 1: Voltage Error ==========
fis = addInput(fis, [-1.0 1.0], 'Name', 'Error');
fis = addMF(fis, 'Error', 'trapmf', [-1.0 -1.0 -0.4 -0.15], 'Name', 'NB');
fis = addMF(fis, 'Error', 'trimf', [-0.3 -0.1 0.05], 'Name', 'NS');
fis = addMF(fis, 'Error', 'trimf', [-0.08 0 0.08], 'Name', 'ZE');
fis = addMF(fis, 'Error', 'trimf', [-0.05 0.1 0.3], 'Name', 'PS');
fis = addMF(fis, 'Error', 'trapmf', [0.15 0.4 1.0 1.0], 'Name', 'PB');

%% ========== INPUT 2: Error Derivative ==========
fis = addInput(fis, [-10 10], 'Name', 'Error_dt');
fis = addMF(fis, 'Error_dt', 'trapmf', [-10 -10 -5 -1.5], 'Name', 'NF');
fis = addMF(fis, 'Error_dt', 'trimf', [-4 -1.5 0.5], 'Name', 'NS');
fis = addMF(fis, 'Error_dt', 'trimf', [-0.8 0 0.8], 'Name', 'ZE');
fis = addMF(fis, 'Error_dt', 'trimf', [-0.5 1.5 4], 'Name', 'PS');
fis = addMF(fis, 'Error_dt', 'trapmf', [1.5 5 10 10], 'Name', 'PF');

%% ========== OUTPUT 1: PWM Adjustment ==========
fis = addOutput(fis, [-30 30], 'Name', 'PWM_Adjust');
fis = addMF(fis, 'PWM_Adjust', 'trapmf', [-30 -30 -20 -12], 'Name', 'NB');
fis = addMF(fis, 'PWM_Adjust', 'trimf', [-20 -10 -2], 'Name', 'NM');
fis = addMF(fis, 'PWM_Adjust', 'trimf', [-12 -4 2], 'Name', 'NS');
fis = addMF(fis, 'PWM_Adjust', 'trimf', [-5 0 5], 'Name', 'ZE');
fis = addMF(fis, 'PWM_Adjust', 'trimf', [-2 4 12], 'Name', 'PS');
fis = addMF(fis, 'PWM_Adjust', 'trimf', [2 10 20], 'Name', 'PM');
fis = addMF(fis, 'PWM_Adjust', 'trapmf', [12 20 30 30], 'Name', 'PB');

%% ========== OUTPUT 2: Slew Limit ==========
fis = addOutput(fis, [0 1], 'Name', 'Slew_Limit');
fis = addMF(fis, 'Slew_Limit', 'trapmf', [0 0 0.15 0.3], 'Name', 'VL');
fis = addMF(fis, 'Slew_Limit', 'trimf', [0.2 0.35 0.5], 'Name', 'L');
fis = addMF(fis, 'Slew_Limit', 'trimf', [0.4 0.55 0.7], 'Name', 'M');
fis = addMF(fis, 'Slew_Limit', 'trimf', [0.6 0.75 0.9], 'Name', 'H');
fis = addMF(fis, 'Slew_Limit', 'trapmf', [0.85 0.95 1 1], 'Name', 'VH');

%% ========== CREATE RULES ==========
ruleList = [
    3 3 4 2 1 1;   % ZE & ZE → ZE & L (steady state)
    5 5 1 5 1 1;   % PB & PF → NB & VH (large overshoot)
    1 1 7 5 1 1;   % NB & NF → PB & VH (large undervoltage)
    4 4 6 4 1 1;   % PS & PS → PM & H (small overshoot)
    2 2 3 3 1 1;   % NS & NS → NS & M (small undervoltage)
    5 3 6 4 1 1;   % PB & ZE → PM & H (overshoot but stable)
    1 3 2 4 1 1;   % NB & ZE → NM & H (undervoltage but stable)
];

fis = addRule(fis, ruleList);

%% ========== CONFIGURE & SAVE ==========
fis.DefuzzificationMethod = 'centroid';
fis.AndMethod = 'min';
fis.OrMethod = 'max';
fis.ImplicationMethod = 'min';
fis.AggregationMethod = 'max';

% Save to workspace
Voltage_Controller_FIS = fis;
assignin('base', 'Voltage_Controller_FIS', fis);
writeFIS(fis, 'Voltage_Controller_FIS.fis');

%% ========== VISUALIZATION ==========
figure('Position', [50, 50, 1400, 800]);

% 1. Input 1: Error Membership Functions
subplot(2, 3, 1);
[x, y] = plotmf(fis, 'input', 1);
plot(x, y, 'LineWidth', 2);
title('Input 1: Voltage Error', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('Error (V)', 'FontSize', 10);
ylabel('Membership Degree', 'FontSize', 10);
legend({'NB', 'NS', 'ZE', 'PS', 'PB'}, 'Location', 'best');
grid on; xlim([-1, 1]); ylim([0, 1.1]);

% 2. Input 2: Error Derivative Membership Functions
subplot(2, 3, 2);
[x, y] = plotmf(fis, 'input', 2);
plot(x, y, 'LineWidth', 2);
title('Input 2: Error Derivative (dE/dt)', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('dE/dt (V/s)', 'FontSize', 10);
ylabel('Membership Degree', 'FontSize', 10);
legend({'NF', 'NS', 'ZE', 'PS', 'PF'}, 'Location', 'best');
grid on; xlim([-10, 10]); ylim([0, 1.1]);

% 3. Output 1: PWM Adjustment Membership Functions
subplot(2, 3, 3);
[x, y] = plotmf(fis, 'output', 1);
plot(x, y, 'LineWidth', 2);
title('Output 1: PWM Adjustment', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('PWM Adjustment (%)', 'FontSize', 10);
ylabel('Membership Degree', 'FontSize', 10);
legend({'NB', 'NM', 'NS', 'ZE', 'PS', 'PM', 'PB'}, 'Location', 'best');
grid on; xlim([-30, 30]); ylim([0, 1.1]);

% 4. Output 2: Slew Limit Membership Functions
subplot(2, 3, 4);
[x, y] = plotmf(fis, 'output', 2);
plot(x, y, 'LineWidth', 2);
title('Output 2: Slew Limit Factor', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('Slew Limit (0-1)', 'FontSize', 10);
ylabel('Membership Degree', 'FontSize', 10);
legend({'VL', 'L', 'M', 'H', 'VH'}, 'Location', 'best');
grid on; xlim([0, 1]); ylim([0, 1.1]);

% 5. 3D Surface Plot: Error vs Error_dt → PWM_Adjust
subplot(2, 3, 5);
gensurf(fis, [1, 2], 1);  % Inputs 1&2 → Output 1
title('Control Surface: Error & dE/dt → PWM', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('Error (V)', 'FontSize', 10);
ylabel('dE/dt (V/s)', 'FontSize', 10);
zlabel('PWM Adjustment (%)', 'FontSize', 10);
grid on; rotate3d on;

% 6. 3D Surface Plot: Error vs Error_dt → Slew_Limit
subplot(2, 3, 6);
gensurf(fis, [1, 2], 2);  % Inputs 1&2 → Output 2
title('Control Surface: Error & dE/dt → Slew', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('Error (V)', 'FontSize', 10);
ylabel('dE/dt (V/s)', 'FontSize', 10);
zlabel('Slew Limit', 'FontSize', 10);
grid on; rotate3d on;

sgtitle('Fuzzy Logic Controller Membership Functions and Control Surfaces', ...
    'FontSize', 14, 'FontWeight', 'bold');

%% ========== RULE VIEWER ==========
figure('Position', [100, 100, 1200, 600]);
ruleview(fis);
title('Fuzzy Rule Viewer - Interactive Display', 'FontSize', 14, 'FontWeight', 'bold');

%% ========== TEST POINTS ON SURFACES ==========
figure('Position', [150, 150, 1000, 400]);

% test grid
error_range = linspace(-1, 1, 21);
dt_range = linspace(-10, 10, 21);
[E_grid, DT_grid] = meshgrid(error_range, dt_range);

% Evaluate FIS over grid
pwm_grid = zeros(size(E_grid));
slew_grid = zeros(size(E_grid));

for i = 1:numel(E_grid)
    output = evalfis(fis, [E_grid(i), DT_grid(i)]);
    pwm_grid(i) = output(1);
    slew_grid(i) = output(2);
end

% Plot PWM response
subplot(1, 2, 1);
contourf(E_grid, DT_grid, pwm_grid, 20, 'LineStyle', 'none');
colorbar;
title('PWM Adjustment Response Map', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('Error (V)');
ylabel('dE/dt (V/s)');
colormap(jet);

% Plot Slew response
subplot(1, 2, 2);
contourf(E_grid, DT_grid, slew_grid, 20, 'LineStyle', 'none');
colorbar;
title('Slew Limit Response Map', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('Error (V)');
ylabel('dE/dt (V/s)');
colormap(jet);

%% ========== CONSOLE OUTPUT ==========
disp('===========================================');
disp('FUZZY LOGIC CONTROLLER CREATED SUCCESSFULLY');
disp('===========================================');
disp(['FIS Name: ' fis.Name]);
disp(['Inputs: ' num2str(numel(fis.Inputs)) ' (Error, Error_dt)']);
disp(['Outputs: ' num2str(numel(fis.Outputs)) ' (PWM_Adjust, Slew_Limit)']);
disp(['Rules: ' num2str(numel(fis.Rules))]);
disp(' ');
disp('MEMBERSHIP FUNCTION SUMMARY:');
disp('  Error: NB, NS, ZE, PS, PB');
disp('  Error_dt: NF, NS, ZE, PS, PF');
disp('  PWM_Adjust: NB, NM, NS, ZE, PS, PM, PB');
disp('  Slew_Limit: VL, L, M, H, VH');
disp(' ');
disp('VISUALIZATION:');
disp('  • Figure 1: Membership functions (6 subplots)');
disp('  • Figure 2: Interactive rule viewer');
disp('  • Figure 3: Response contour maps');
disp(' ');
disp('READY FOR SIMULINK:');
disp('  In Fuzzy Logic Controller block, set FIS to: Voltage_Controller_FIS');
disp('===========================================');

end  % END OF FUNCTION