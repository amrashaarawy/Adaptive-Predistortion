s = out.s;                
s = s(span*ovs+1:end);
P = mean(abs(s).^2)
[Pxx,f] = pwelch(s, hann(1024), 512, 1024, fs, 'centered');
plot(f/1e6, 10*log10(Pxx))