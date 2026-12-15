Rs    = 5e6;        % symbol rate
ovs   = 8;          % oversampling
fs    = Rs*ovs;     % 40 MHz
alpha = 0.2;       % roll-off (estimate from Fig. 3)
span  = 64;         % filter span in symbols
N     = 1e6;        % simulated samples at fs

Ka = 1;  %rapp params  
Psat = 1;

if ~exist('is_cplx','var'), is_cplx = 0; end
if ~exist('lam','var'), lam = 1; end

s_rapp = 3;