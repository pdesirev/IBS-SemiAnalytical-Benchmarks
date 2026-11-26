addpath('../../../..');
RF_Track;

% General parameters
mass = RF_Track.electronmass;
Q_ind = -1; % Individual charge
nParticles = 1e5;
En = 100; % Total energy [MeV]
Pref = sqrt(En^2 - mass^2);

% Twiss parameters
Twiss = RF_Track.Bunch6dT_twiss();
Twiss.sigma_pz =  1 / Pref % Approx. 1 keV / Pref * 1e3 (permil, in MeV)
Twiss.sigma_z = 8 * RF_Track.ps; % [mm]
Twiss.beta_x = 20; % [m]
Twiss.beta_y = 20; % [m]
Twiss.alpha_x = 1; % Converging beam
Twiss.alpha_y = 1; 
Twiss.emitt_x = 0.2; % [mm.mrad], normalized emittances
Twiss.emitt_y = 0.2; % [mm.mrad]

% Charge values to loop over
charges = [100, 500, 1000, 2500, 5000];

% Function to compute parabolic CDF
function y = cdf(z, z_max)
    y = (2 * z_max^3 + 3 * z .* z_max^2 - z.^3) / (4 * z_max^3);
end

% FWHM and maximum z for parabolic distribution
FWHM = 5 * RF_Track.ps; % in mm
z_max = FWHM / sqrt(2);

% Generate parabolic-distributed z values
z = linspace(-z_max, z_max, 101);
cdf_parabolic = cdf(z, z_max);


U = rand(nParticles, 1);
P = interp1(cdf_parabolic, z, U, 'linear');

% Loop over charge values
for i = 1:length(charges)
    charge = charges(i) * RF_Track.pC;
    
    % Generate Gaussian-distributed phase space matrix
    B0 = Bunch6dT(mass, charge, Q_ind, Pref, Twiss, nParticles);
    M = B0.get_phase_space('%X %Px %Y %Py %Z %Pz', 'good');
    M(:, 5) = P;

    % Save the modified matrix
    filename = sprintf('phase_space_Q%d.dat', charges(i));
    save(filename, 'M', '-ascii');
    
    fprintf('Saved: %s\n', filename);
end
