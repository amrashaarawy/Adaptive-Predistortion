%figure 6 source tail probabilities for real and complex
params
thr_dB = 0:0.1:20;
a = 10.^(thr_dB/10);

for k = 1:2
    is_cplx = k-1;
    out = sim('model');
    s = out.s(span*ovs+1:end);
    p = abs(s).^2;  p = p/mean(p);               % relative to own mean power
    ccdf_sim(k,:) = arrayfun(@(t) mean(p > t), a);
end
ccdf_sim(ccdf_sim < 1e-5) = NaN;                 % too few events below ~1e-5

theory = [erfc(sqrt(a/2)); exp(-a)];             % 1 DOF (real), 2 DOF (complex)

figure; semilogy(thr_dB, ccdf_sim', '.'); hold on
semilogy(thr_dB, theory', '--'); grid on
ylim([1e-15 1]); xlim([0 20])
xlabel('10log(\alpha)'); ylabel('P(|x|^2 > \alpha E[|x|^2])')
legend('1 degree of freedom (sim)','2 degrees of freedom (sim)', ...
       '1 degree of freedom (theory)','2 degrees of freedom (theory)')