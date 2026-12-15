% scripts/fig07_crest_reduction_spectra.m
params
cf_dB  = [9 8 6];                          % target crest factors (dB)
styles = {'-', '--', '-.'};
names  = {'real', 'complex'};

% DVB-T2 mask corners (MHz, dB), read by eye off Fig. 7 
fm  = [0 2.55 3.6 6 12 20];
mdb = [0 0 -40 -52 -77 -77];
f_mask = [-fliplr(fm) fm(2:end)];          
m_mask = [ fliplr(mdb) mdb(2:end)];

for c = 1:2
    is_cplx = c-1;
    Es2 = (1+is_cplx)/ovs;                  % mean power of s

    % mean power of x after clipping at 1, as a function of P = lambda^2*P0
    if is_cplx
        % |y|^2 exponential with mean P
        Ex2 = @(P) P.*(1 - exp(-1./P));
    else
        % y ~ N(0,P)
        Ex2 = @(P) P.*erf(1./sqrt(2*P)) - sqrt(2*P/pi).*exp(-1./(2*P)) + erfc(1./sqrt(2*P));
    end

    figure; hold on
    for k = 1:numel(cf_dB)
        target = 10^(-cf_dB(k)/10);        % CF_x = 1/E|x|^2  
        P      = fzero(@(P) Ex2(P) - target, [1e-3 1]);    % mean power of y = lam*s, before clipping
        lam    = sqrt(P/Es2);

        out = sim('model');
        x   = out.x(span*ovs+1:end);
        CFx = 10*log10(max(abs(x).^2) / mean(abs(x).^2));

        if k == 1                          % input curve, once per case
            sig = out.s(span*ovs+1:end);
            [Ps, f] = pwelch(sig, hann(1024), 512, 1024, fs, 'centered');
            plot(f/1e6, 10*log10(Ps/mean(Ps(abs(f) < 1e6))), ':', 'LineWidth', 1.5)
            leg = {'Input Signal'};
        end

        [Px, f] = pwelch(x, hann(1024), 512, 1024, fs, 'centered');
        plot(f/1e6, 10*log10(Px/mean(Px(abs(f) < 1e6))), styles{k}, 'LineWidth', 1.2)
        leg{end+1} = sprintf('CF=%.1f dB', CFx);
    end

    plot(f_mask, m_mask, 'k-v', 'MarkerSize', 4)
    leg{end+1} = 'Mask';
    grid on; xlim([-20 20]); ylim([-80 10])
    xlabel('Frequency (MHz)'); ylabel('PSD (dB rel. in-band)')
    legend(leg, 'Location', 'northeast'); title(names{c})
end