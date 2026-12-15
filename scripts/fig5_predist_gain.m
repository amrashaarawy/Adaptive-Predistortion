params
K2     = [0.977 0.8];
styles = {'--', '-.'};

figure; hold on
for k = 1:numel(K2)
    K      = sqrt(K2(k));
    x_asym = sqrt(Psat)/K;
    x      = linspace(0, x_asym*(1-1e-6), 20000);
    G      = K ./ ( Ka * (1 - (K*x/sqrt(Psat)).^(2*s_rapp)).^(1/(2*s_rapp)) );
    plot(x, G, styles{k}, 'LineWidth', 1.5)
    xline(x_asym, styles{k}, 'HandleVisibility', 'off')
end
grid on; xlim([0 1.2]); ylim([0.8 2.5])
xlabel('Input Modulus'); ylabel('Predistortion Gain')
legend('K^2=0.977', 'K^2=0.8', 'Location', 'northwest')