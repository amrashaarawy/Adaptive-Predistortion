params 
IBO_dB = 7.87;
sm     = [1 3 20];                        % Rapp smoothness values
styles = {'--', '-.', '-'};
names  = {'real', 'complex'};

for c = 1:2
    is_cplx = c-1;
    
    % E|s|^2 = (1+is_cplx)/ovs for the unit-energy filter and unit-variance generators
    lam = sqrt( Psat/(Ka^2*10^(IBO_dB/10)) / ((1+is_cplx)/ovs) );

    out = sim('model');
    y   = out.y(span*ovs+1:end);    

    % input PSD
    [Pin, f] = pwelch(y, hann(1024), 512, 1024, fs, 'centered');
    ref = mean(Pin(abs(f) < 1e6));    

    figure; hold on
    plot(f/1e6, 10*log10(Pin/ref), ':', 'LineWidth', 1.5)
    leg = {'Input Signal'};

     for k = 1:numel(sm)
        amp = comm.MemorylessNonlinearity('Method','Rapp model', ...
              'LinearGain', 20*log10(Ka), 'Smoothness', sm(k), ...
              'OutputSaturationLevel', sqrt(Psat));
        
        z   = amp(complex(y));
        OBO = 10*log10(Psat/mean(abs(z).^2));

        [Pz, f] = pwelch(z, hann(1024), 512, 1024, fs, 'centered');
        
        plot(f/1e6, 10*log10(Pz/ref), styles{k}, 'LineWidth', 1.2)
        leg{end+1} = sprintf('Amplified Signal S=%d (OBO = %.2f dB)', sm(k), OBO);
     end

    grid on; xlim([-20 20]); ylim([-80 10])
    xlabel('Frequency (MHz)'); ylabel('PSD (dB rel. input in-band)')
    legend(leg); title(names{c})
end