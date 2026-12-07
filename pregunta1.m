%% Pregunta 1. Actuador electrohidráulico
% Requiere MATLAB con Control System Toolbox.
clear
close all
clc

% x = [y; dy/dt]
A = [0 1; -5 -2];
B = [0; 10];
C = [1 0];
D = 0;
sys = ss(A, B, C, D);

x0 = [-2; 4];
t = (0:0.01:10).';

% Escalón de amplitud 1 para la respuesta total
[yRenc, tRenc] = initial(sys, x0, t);
[yResc, tResc] = step(sys, t);
u = ones(size(t));
[yTotal, tTotal] = lsim(sys, u, t, x0);

% Expresiones finales del desarrollo a mano
rencTeorica = exp(-t).*(sin(2*t) - 2*cos(2*t));
rescTeorica = 2 - exp(-t).*(2*cos(2*t) + sin(2*t));
totalTeorica = 2*(1 - 2*exp(-t).*cos(2*t));

disp('Polos del actuador:')
disp(pole(sys))
fprintf('Error máximo absoluto RENC:  %.3e\n', max(abs(yRenc-rencTeorica)))
fprintf('Error máximo absoluto RESC:  %.3e\n', max(abs(yResc-rescTeorica)))
fprintf('Error máximo absoluto total: %.3e\n', max(abs(yTotal-totalTeorica)))
fprintf('Error máximo de superposición: %.3e\n', max(abs(yTotal-yRenc-yResc)))

titulos = {'RENC: entrada nula', 'RESC: escalón unitario', 'Respuesta total'};
teoria = {rencTeorica, rescTeorica, totalTeorica};
resultados = {yRenc, yResc, yTotal};
tiempos = {tRenc, tResc, tTotal};
muestras = 1:25:numel(t); % Un marcador cada 25 puntos

fig = figure('Color', 'w', 'Name', 'Pregunta 1', 'Position', [80 70 900 780]);
i = 1;
while i <= numel(titulos)
    subplot(3, 1, i)
    plot(t, teoria{i}, 'b-', 'LineWidth', 1.4)
    hold on
    plot(tiempos{i}(muestras), resultados{i}(muestras), 'ro', 'MarkerSize', 4)
    grid on
    xlim([t(1) t(end)])
    title(titulos{i})
    xlabel('Tiempo [s]')
    ylabel('Desviación angular y(t)')
    legend('Analítica', 'MATLAB', 'Location', 'southeast')
    i = i + 1;
end

carpeta = fullfile(fileparts(mfilename('fullpath')), 'resultados');
if ~exist(carpeta, 'dir')
    mkdir(carpeta)
end
print(fig, fullfile(carpeta, 'pregunta1_respuestas.png'), '-dpng', '-r200')
