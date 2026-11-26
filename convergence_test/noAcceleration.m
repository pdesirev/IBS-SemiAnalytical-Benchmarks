%% FODO WITHOUT ACCELERATION- 18/07
RF_Track;
RF_Track.number_of_threads = 8;

% 1) Lattice parameters
Lcell = 3; % m
num_cells = 3000; 
Lquad = 0.0; % THIN QUADRUPOLE
Ldrift = Lcell/2 - Lquad; % m
mu = 90; % Phase advance in deg

% 2) IBS Parameters
Ncol = 10;
IB = IntraBeamScattering(16,16,16, Ncol); % Sin Ncol
IB.enable_temperature();
IB.disable_coefficients();

mass = RF_Track.electronmass; % MeV/c^2
Q_ind = -1; % single-particle charge, in units of e
charge = 200 * RF_Track.pC; % number of real particles per bunch
Mph = load('initial_bunch.dat');
B0 = Bunch6d(mass, charge, Q_ind, Mph);

En = 100; % MeV
Pc = sqrt(En*En - mass*mass); % reference momentum, MeV/c
P_Q = Pc / Q_ind; % MV/c, reference rigidity

%% STARTING ...
% 1. Creating FODO
k1L = sind(mu/2) / (Lcell/4); % 1/m, integrated normalised strength
strength = k1L * P_Q; % MeV/m, quadrupole strength
Qf = Quadrupole(Lquad/2, strength/2);
QD = Quadrupole(Lquad, -strength);
Dr = Drift(Ldrift);

% 2. Setting FODO parameters
Dr.set_nsteps(5); % Integration step
Dr.set_tt_nsteps(5); % For the transport table
Dr.add_collective_effect(IB); % Adding IBS
Dr.set_cfx_nsteps(5); % Number of IBS kicks
%Dr.odeint_algorithm = 'leapfrog'; 
Dr.verbosity = 2;

% 3. Adding to the lattice
FODO = Lattice ();
FODO.append (Qf); % half quad
FODO.append (Dr);
FODO.append (QD); % full defocusing quadrupole
FODO.append (Dr);
FODO.append (Qf); % half quad

ES = zeros(num_cells,1);
nemit_x = zeros(num_cells,1);
nemit_y = zeros(num_cells, 1); 

% 6. TRACKING
tic
for i=1:num_cells
    uncorr = B0.get_phase_space('%t %P');
    Z = uncorr(:, 1);
    P = uncorr(:, 2);
    P_std = std(P);
    ES(i) = P_std;
    %nemit_x(i) = B0.get_info().emitt_x;
    %nemit_y(i) = B0.get_info().emitt_y;
    B1 = FODO.track(B0);
    B0 = B1;
    disp(i)
end
toc
save -ascii 'Results_IBS/Temp/con_temp_meshmala.dat' ES



