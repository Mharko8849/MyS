%% Pregunta 2. Estanques clarificadores interconectados
% Requiere MATLAB con Control System Toolbox.
clear
close all
clc

A1 = 2;   % m^2
A2 = 1;
R12 = 2;  % s/m^2
Rs1 = 2;
Rs2 = 2;

% x = [h1; h2] y u entra al estanque 1
A = [-(1/Rs1 + 1/R12)/A1, 1/(A1*R12); ...
      1/(A2*R12), -(1/Rs2 + 1/R12)/A2];
B = [1/A1; 0];
C = [1 0; 0 1];
D = [0; 0];
sys = ss(A, B, C, D);

x0 = [0; 0];
t = (0:0.01:25).';

% Escalón de 1 m^3/s, impulso de 1 m^3 y caudal variable
[hEscalon, tEscalon] = step(sys, t);
[hImpulso, tImpulso] = impulse(sys, t);
u = 2*sin(0.4*t) + 2.5;
[hVariable, tVariable] = lsim(sys, u, t, x0);

disp('Matriz A:')
disp(A)
disp('Polos de los estanques:')
disp(pole(sys))
hEquilibrio = -(A\B);
fprintf('Equilibrio con escalón unitario: h1 = %.6f m, h2 = %.6f m\n', ...
    hEquilibrio(1), hEquilibrio(2))
fprintf('Impulso en t = 0+: h1 = %.6f m, h2 = %.6f m\n', ...
    hImpulso(1, 1), hImpulso(1, 2))
fprintf('Entrada variable en t = 25 s: h1 = %.6f m, h2 = %.6f m\n', ...
    hVariable(end, 1), hVariable(end, 2))

carpeta = fullfile(fileparts(mfilename('fullpath')), 'resultados');
if ~exist(carpeta, 'dir')
    mkdir(carpeta)
end

titulos = {'Escalón unitario', 'Impulso unitario', 'Entrada variable'};
archivos = {'escalon', 'impulso', 'variable'};
resultados = {hEscalon, hImpulso, hVariable};
tiempos = {tEscalon, tImpulso, tVariable};

i = 1;
while i <= numel(titulos)
    fig = figure('Color', 'w', 'Name', titulos{i}, 'Position', [80 70 880 560]);
    if i == 3
        subplot(2, 1, 1)
        plot(t, u, 'k-', 'LineWidth', 1.5)
        grid on
        xlim([t(1) t(end)])
        xlabel('Tiempo [s]')
        ylabel('Caudal [m^3/s]')
        title('Caudal de entrada u(t)')
        subplot(2, 1, 2)
    end

    h = resultados{i};
    plot(tiempos{i}, h(:, 1), 'b-', tiempos{i}, h(:, 2), 'r--', 'LineWidth', 1.5)
    grid on
    xlim([t(1) t(end)])
    xlabel('Tiempo [s]')
    ylabel('Nivel [m]')
    legend('Estanque 1', 'Estanque 2', 'Location', 'best')
    title(titulos{i})

    archivo = ['pregunta2_' archivos{i} '.png'];
    print(fig, fullfile(carpeta, archivo), '-dpng', '-r200')
    i = i + 1;
end
