Rs    = 5e6;        % symbol rate
ovs   = 8;          % oversampling
fs    = Rs*ovs;     % 40 MHz
alpha = 0.5;       % roll-off (my estimate from Fig. 3)
span  = 64;         % filter span in symbols
N     = 1e6;        % simulated samples at fs
is_cplx = 1;