% scripts/fig10_11_psd.m
K = sqrt(0.977);  N_pwl = 32;  mu = 0.01;  CF_dB = 7.9;
params
a_init = (K/Ka)*ones(N_pwl+1,1);                 % flat start
amp = comm.MemorylessNonlinearity('Method','Rapp model','LinearGain',20*log10(Ka), ...
      'Smoothness',s_rapp,'OutputSaturationLevel',sqrt(Psat));
obo = @(sig) 10*log10(Psat/mean(abs(amp(sig)).^2));
dB  = @(P,f) 10*log10(P/mean(P(abs(f)<1e6)));    % normalise to in-band level
names = {'real','complex'};

for c = 1:2
    is_cplx = c-1;  Es2 = (1+is_cplx)/ovs;
    if is_cplx, Ex2 = @(P) P.*(1-exp(-1./P));
    else, Ex2 = @(P) P.*erf(1./sqrt(2*P))-sqrt(2*P/pi).*exp(-1./(2*P))+erfc(1./sqrt(2*P)); end
    target = 10^(-CF_dB/10);
    P = fzero(@(P) Ex2(P)-target, [1e-3 1]);  lam = sqrt(P/Es2);

    out = sim('model');                          % adaptive run
    h  = floor(numel(out.x)/2) + 1;              % second half: adaptation has converged
    s  = squeeze(out.s);   s  = s(h:end);
    ls = squeeze(out.ls);  ls = ls(h:end);
    x  = squeeze(out.x);   x  = x(h:end);
    z  = squeeze(out.z);   z  = z(h:end);
    
    OBO_pd = 10*log10(Psat/mean(abs(z).^2));     % measured OBO of the cascade
    lam2   = fzero(@(l) obo(complex(l*s)) - OBO_pd, 1);       %lambda for amplifier only at same OBO
    z_nopd = amp(complex(lam2*s));               

    % ---- Fig. 10
    sigs = {s, x, z, z_nopd};
    sty  = {'-.','--','-',':'};
    leg  = {'Source','After CR',sprintf('Amp + CR + PD (OBO = %.2f dB)',OBO_pd),'Amp, no PD'};
    figure; hold on
    for k = 1:numel(sigs)
        [Pk,f] = pwelch(sigs{k},hann(1024),512,1024,fs,'centered');
        plot(f/1e6, dB(Pk,f), sty{k}, 'LineWidth',1.2);
    end
    grid on; xlim([-20 20]); ylim([-100 10]); xlabel('Frequency (MHz)'); ylabel('PSD (dB rel. in-band)');
    legend(leg,'Location','northeast'); title(names{c})

    % ---- Fig. 11
    [Pl,f] = pwelch(ls,hann(1024),512,1024,fs,'centered');  ref = mean(Pl(abs(f)<1e6));
    [P1,~] = pwelch(ls - x,   hann(1024),512,1024,fs,'centered');
    [P2,~] = pwelch(ls - z/K, hann(1024),512,1024,fs,'centered');
    figure; plot(f/1e6, 10*log10(P1/ref),'--', f/1e6, 10*log10(P2/ref),'-','LineWidth',1.2);
    grid on; xlim([-20 20]); xlabel('Frequency (MHz)'); ylabel('PSD (dB rel. signal in-band)');
    legend('\lambda s - x','\lambda s - K^{-1}z'); title(names{c})
end