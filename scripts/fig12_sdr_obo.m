% scripts/fig12_sdr_vs_obo.m
K = sqrt(0.977);  N_pwl = 32; CF_dB = 7.9;
d_lo = -2.4;  d_hi = 2.4;  nPts = 7;               % tunable: OBO offsets (dB) around 8 dB
params
amp = comm.MemorylessNonlinearity('Method','Rapp model','LinearGain',20*log10(Ka), ...
      'Smoothness',s_rapp,'OutputSaturationLevel',sqrt(Psat));
d  = linspace(d_lo, d_hi, nPts);
i0 = span*ovs + 1;                                 % discard filter transient
[OBO, OBO_A, OBO_B, SDR_x, SDR_pd, SDR_A, SDR_B] = deal(zeros(2,nPts));
names = {'real','complex'};

for c = 1:2
    is_cplx = c-1;  Es2 = (1+is_cplx)/ovs;
    if is_cplx
        Ex2 = @(P) P.*(1-exp(-1./P));
    else
        Ex2 = @(P) P.*erf(1./sqrt(2*P))-sqrt(2*P/pi).*exp(-1./(2*P))+erfc(1./sqrt(2*P));
    end
    
    P = fzero(@(P) Ex2(P)-10^(-CF_dB/10), [1e-3 1]);  lam8 = sqrt(P/Es2);

    % ---- Phase 1: train once at lam8, from a flat table
    lam = lam8;  
    mu = 2.5;  
    a_init = (K/Ka)*ones(N_pwl+1,1);
    out = sim('model');
    A = squeeze(out.a_log);  
    a_trained = A(:,end);

    % ---- Phase 2: freeze table and sweep lambda
    mu = 0;  a_init = a_trained;
    for k = 1:nPts
        lam = lam8 * 10^(-d(k)/20);
        out = sim('model');
        ls = squeeze(out.ls);  ls = ls(i0:end);
        x  = squeeze(out.x);   x  = x(i0:end);
        z  = squeeze(out.z);   z  = z(i0:end);

        Ps = mean(abs(ls).^2);                                  % lambda^2 E|s|^2
        OBO(c,k)    = 10*log10(Psat/mean(abs(z).^2));
        SDR_x(c,k)  = 10*log10(Ps/mean(abs(ls - x).^2));        % u = x
        SDR_pd(c,k) = 10*log10(Ps/mean(abs(ls - z/K).^2));      % u = z/K

        zA = amp(complex(ls));                                  % A: Rapp(source), no CR, no PD
        OBO_A(c,k) = 10*log10(Psat/mean(abs(zA).^2));
        SDR_A(c,k) = 10*log10(Ps/mean(abs(ls - zA).^2));

        zB = amp(complex(x));                                   % B: Rapp(CR(source)), no PD
        OBO_B(c,k) = 10*log10(Psat/mean(abs(zB).^2));
        SDR_B(c,k) = 10*log10(Ps/mean(abs(ls - zB).^2));
    end

    figure; hold on
    plot(OBO(c,:),   SDR_x(c,:),  '--', 'LineWidth',1.2);
    plot(OBO(c,:),   SDR_pd(c,:), '-',  'LineWidth',1.2);
    plot(OBO_A(c,:), SDR_A(c,:),  '-.', 'LineWidth',1.2);
    plot(OBO_B(c,:), SDR_B(c,:),  ':',  'LineWidth',1.5);
    grid on; xlabel('OBO (dB)'); ylabel('SDR (dB)'); title(names{c})
    legend('Ideal soft limiter (u = x)','Cascade (u = K^{-1}z)', ...
           'Amp alone, source in','Amp, CR only (Rapp(x))','Location','northwest');
end