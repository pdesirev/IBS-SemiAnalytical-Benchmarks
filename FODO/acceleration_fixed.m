%% FODO WITHOUT ACCELERATION- 18/07
RF_Track;

% 1) Lattice parameters
Lcell = 3; % m
num_cells = 6; 
Lquad = 0.01; % THIN QUADRUPOLE
Ldrift = Lcell/2 - Lquad; % m
mu = 90; % Phase advance in deg

% 2) IBS Parameters
Ncol = 200;
IB = IntraBeamScattering(32, 32, 32, Ncol); % Sin Ncol

% 3) Bunch parameters
mass = RF_Track.electronmass; % MeV/c^2
Q_ind = -1; % single-particle charge, in units of e
charge = 1000 * RF_Track.pC; % number of real particles per bunch
E0 = 100; % MeV
Ef = 160; % MeV
Ef = 460; % MeV
nParticles = 1e5;
Pc = sqrt(E0*E0 - mass*mass); % reference momentum, MeV/c
Pc_f = sqrt(Ef*Ef - mass*mass); % reference momentum, MeV/c
P_Q = Pc / Q_ind; % MV/c, reference rigidity

%% STARTING ...
% 1. Creating FODO
k1L = sind(mu/2) / (Lcell/4); % 1/m, integrated normalised strength
Qf = Quadrupole (Lquad / 2, NaN, k1L / Lquad); % half quadrupole
QD = Quadrupole (Lquad, NaN, -k1L / Lquad);
Dr = Drift(Ldrift);
Gradient = (Ef - E0) * 1e06 / (num_cells * Lcell) ;
Dr.set_static_Efield (0, 0, -Gradient)

% 2. Setting FODO parameters
Dr.set_nsteps(10); % Integration step
Dr.set_tt_nsteps(10); % For the transport table
Dr.add_collective_effect(IB); % Adding IBS
Dr.set_cfx_nsteps(100); % Number of IBS kicks
Dr.odeint_algorithm = 'leapfrog'; 
Dr.verbosity = 2;


% 4. BUNCH CREATION
Twiss = RF_Track.Bunch6d_twiss();
Twiss.sigma_pt =  1 / Pc; % Approx. 1 keV / Pref * 1e3 (permil, in MeV)
Twiss.sigma_t = 5 * RF_Track.ps; % [mm]
Twiss.beta_x = Lcell * (1 + sind(mu/2)) / sind(mu); % m
Twiss.beta_y = Lcell * (1 - sind(mu/2)) / sind(mu); % m
Twiss.alpha_x = 0; % Converging beam
Twiss.alpha_y = 0; 
Twiss.emitt_x = 0.2; % [mm.mrad], normalized emittances
Twiss.emitt_y = 0.2; % [mm.mrad]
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
M = B0_gaus.get_phase_space('%x %xp %y %yp %t %P', 'good'); % Gaussian phase space
M(:, 5) = P; % Substituing z so it is not Gaussian
B0 = Bunch6d(mass, charge, Q_ind, M);


% 3. Adding to the lattice
FODO = Lattice ();
FODO.append(Screen());
FODO.append (Qf); % half quad
FODO.append (Dr);
FODO.append (QD); % full defocusing quadrupole
FODO.append (Dr);
FODO.append (Qf); % half quad
L = Lattice();
for i=1:num_cells
    L.append (FODO)
end
L.append(Screen());

% 6. TRACKING
tic
B1 = L.track(B0);
toc
BSA = L.get_bunch_at_screens();

% 7. RESULTS ANALYSIS
s = zeros(length(BSA), 1);
SES = zeros(length(BSA),1);
ES = zeros(length(BSA),1);
for i=1:length(BSA)
    uncorr = BSA{i}.get_phase_space('%t %P');
    Z = uncorr(:, 1);
    P = uncorr(:, 2);
    s(i) = mean(Z);
    P_std = std(P);
    ES(i) = P_std;
    %disp(s);
    SES(i) = get_SES(Z, P, 31);
end
M = B1.get_phase_space('%x %xp %y %yp %t %Pc', 'good');
T = L.get_transport_table('%S %beta_x %beta_y %emitt_x %emitt_y %sigma_x %sigma_y %sigma_pt %mean_K');
save -ascii 'Results_IBS/transport_table_acceleration_2.dat' T
save -ascii 'Results_IBS/ES_acceleration_2.dat' ES
save -ascii 'Results_IBS/SES_acceleration_2.dat' SES
save -ascii 'Results_IBS/final_phase_space_acceleration_2.dat' M

hold on
figure(1)
plot(T(:,1), T(:,2), 'm-', 'linewidth', 2);
plot(T(:,1), T(:,3), 'k-', 'linewidth', 2);
lgd = legend({ '\beta_x', '\beta_y' });  % Guardamos el objeto de la leyenda
set(lgd, 'FontSize', 20);  % Ajustamos el tamaño de la fuente
xlabel('S [m]', 'FontSize', 20);  % Hacer etiquetas más grandes
ylabel('\beta [m]', 'FontSize', 20);
title('Acceleration of 20 MV/m, IBS included', 'Fontsize', 20);
hold off


figure(2)
plot(s / 1000 , ES * 1000, 'm-', 'linewidth', 2);
set(lgd, 'FontSize', 20);  % Ajustamos el tamaño de la fuente
xlabel('S [m]', 'FontSize', 20);  % Hacer etiquetas más grandes
ylabel('Energy spread [keV]', 'FontSize', 20);
title('Acceleration of 20 MV/m', 'Fontsize', 20);
hold off


figure(3)
plot(s / 1000 , SES, 'm-', 'linewidth', 2);
set(lgd, 'FontSize', 20);  % Ajustamos el tamaño de la fuente
xlabel('S [m]', 'FontSize', 20);  % Hacer etiquetas más grandes
ylabel('Sliced energy spread [keV]', 'FontSize', 20);
title('Acceleration of 20 MV/m', 'Fontsize', 20);
hold off
