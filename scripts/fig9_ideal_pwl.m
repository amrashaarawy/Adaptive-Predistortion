params
xn = linspace(0, xmax, N_pwl+1);             % breakpoint abscissas
a  = K ./ ( Ka * (1 - (K*xn/sqrt(Psat)).^(2*s_rapp)).^(1/(2*s_rapp)) );   % ideal P sampled at xn

x  = linspace(0, 1.2, 4000);                 % run past xmax to show the flat part
Pn = interp1(xn, a, x, 'linear', a(end));    %flat at a_N beyond xmax

figure; plot(x, Pn, 'LineWidth', 1.2); hold on
plot(xn, a, 'rs', 'MarkerFaceColor', 'r', 'MarkerSize', 4);
grid on; xlabel('|x|'); ylabel('P(|x|)');
title(sprintf('Piecewise linear interpolation, N = %d', N_pwl))