params
CF_dB = 9;
K2    = [0.8 0.9 0.95 0.977 0.99];
names = {'real', 'complex'};

for c = 1:2
    is_cplx = c-1;
    Es2 = (1+is_cplx)/ovs;               

    if is_cplx
        Ex2 = @(P) P.*(1 - exp(-1./P));
    else
        Ex2 = @(P) P.*erf(1./sqrt(2*P)) - sqrt(2*P/pi).*exp(-1./(2*P)) + erfc(1./sqrt(2*P));
    end
    target = 10^(-CF_dB/10);               % CF_x = 1/E|x|^2
    P      = fzero(@(P) Ex2(P) - target, [1e-3 1]);
    lam    = sqrt(P/Es2);                  % fixed for the whole sweep

    figure; hold on
    xa  = linspace(0, 1, 2000);
    leg = {};
    for k = 1:numel(K2)
        K   = sqrt(K2(k));
        out = sim('model');
        x = squeeze(out.x); x = x(span*ovs+1:end);
        y = squeeze(out.y); y = y(span*ovs+1:end);
        z = squeeze(out.z); z = z(span*ovs+1:end);

        idx = 1:200:numel(x);              % every 200th sample, to keep the plot light
        plot(abs(x(idx)), abs(y(idx))./abs(x(idx)), '.', 'MarkerSize', 4)
        OBO = 10*log10(Psat/mean(abs(z).^2));
        leg{end+1} = sprintf('K^2=%.3f (OBO = %.2f dB)', K2(k), OBO);
    end

    grid on; xlim([0 1.05]); ylim([0.8 2])
    xlabel('Input Modulus'); ylabel('Predistortion Gain')
    legend(leg, 'Location', 'northwest'); title(names{c})
end