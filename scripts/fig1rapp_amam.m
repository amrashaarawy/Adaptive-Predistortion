params
x = linspace(0, 3, 3001).';
figure; hold on
for s = [1 2 3 20]
    amp = comm.MemorylessNonlinearity('Method','Rapp model', ...
          'LinearGain', 20*log10(Ka), 'Smoothness', s, ...
          'OutputSaturationLevel', sqrt(Psat));
    z = amp(complex(x));
    plot(x, abs(z))
end
grid on; xlabel('Input Modulus'); ylabel('Output Modulus')
ylim([0 1.2])
legend('S=1','S=2','S=3','S=20')