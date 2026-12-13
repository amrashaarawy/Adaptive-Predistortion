params                                   % only for consistency, Ka/Psat are overridden below
s     = 20;
x     = linspace(0, 3, 3001).';
pairs = [1 1; 2 1; 1 4; 2 4];            % [Ka  Psat]
styles = {'-', '-.', '--', ':'};

figure; hold on
for k = 1:size(pairs,1)
    ka = pairs(k,1);  ps = pairs(k,2);
    amp = comm.MemorylessNonlinearity('Method','Rapp model', ...
          'LinearGain', 20*log10(ka), 'Smoothness', s, ...
          'OutputSaturationLevel', sqrt(ps));
    z = amp(complex(x));
    plot(x, abs(z), styles{k}, 'LineWidth', 1.5)
end
grid on; xlabel('Input Modulus'); ylabel('Output Modulus')
xlim([0 3]); ylim([0 2.5])
legend('Gain = 1, Psat = 1','Gain = 2, Psat = 1','Gain = 1, Psat = 4','Gain = 2, Psat = 4', ...
       'Location','southeast')