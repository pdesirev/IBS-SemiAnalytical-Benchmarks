RF_Track;

mass = RF_Track.electronmass; % MeV/c^2
Q_ind = -1; % single-particle charge, in units of e
charge = 200 * RF_Track.pC; % number of real particles per bunch
En = 100; % MeV
nParticles = 5000;
Pc = sqrt(En*En - mass*mass); % reference momentum, MeV/c

Lcell = 3; % m
num_cells = 1000; 
Lquad = 0.0; % THIN QUADRUPOLE
Ldrift = Lcell/2 - Lquad; % m
mu = 90; % Phase advance in deg

Twiss = RF_Track.Bunch6d_twiss();
Twiss.sigma_pt =  1 / Pc; % Approx. 1 keV / Pref * 1e3 (permil, in MeV)
Twiss.sigma_t = 5 * RF_Track.ps; % [mm]
Twiss.beta_x = Lcell * (1 + sind(mu/2)) / sind(mu); % m
Twiss.beta_y = Lcell * (1 - sind(mu/2)) / sind(mu); % m
Twiss.alpha_x = 0; % Converging beam
Twiss.alpha_y = 0; 
Twiss.emitt_x = 0.5; % [mm.mrad], normalized emittances
Twiss.emitt_y = 0.5; % [mm.mrad]
B0_gaus = Bunch6d(mass, charge, Q_ind, Pc, Twiss, nParticles);

% 5. PARABOLIC PHASE SPACE...
% Function to compute parabolic CDF
function y = cdf(z, z_max)
    y = (2 * z_max^3 + 3 * z .* z_max^2 - z.^3) / (4 * z_max^3);
end

% FWHM and maximum z for parabolic distribution
FWHM = 5 * RF_Track.ps; % in mm
z_max = FWHM / sqrt(2);
z = linspace(-z_max, z_max, 101);
cdf_parabolic = cdf(z, z_max);
% Generate uniform random numbers and map them to parabolic distribution
U = rand(nParticles, 1);
P = interp1(cdf_parabolic, z, U, 'linear');
M = B0_gaus.get_phase_space('%x %xp %y %yp %t %Pc', 'good'); % Gaussian phase space
M(:, 5) = P; % Substituing z so it is not Gaussian
B0 = Bunch6d(mass, charge, Q_ind, M);
Mph = B0.get_phase_space();
save -ascii 'initial_bunch.dat' Mph
