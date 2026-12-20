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

if ~exist('N_pwl','var'), N_pwl = 32; end    % N+1 ordinates
if ~exist('K','var'), K = sqrt(0.977); end
xmax = 1;                                     %clipper threshold

xn      = linspace(0, xmax, N_pwl+1);
a_ideal = K ./ ( Ka * (1 - (K*xn/sqrt(Psat)).^(2*s_rapp)).^(1/(2*s_rapp)) );

if ~exist('mu','var'), mu = 0.01; end    %stepsize

if ~exist('a_init','var'), a_init = a_ideal(:); end