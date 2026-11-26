% Produces a plot for different charges
% Step0 - Put here the emittance and energy values, so that they are incldued in the name
emitt = 0.2; % mm * mrad
energy = 100; % MeV

% Step 1: Reading the different matrices from the files
charges = [100, 500, 1000, 2500, 5000];

phase_space_data = { ...
    load('../phase_space_Q100.dat'), ...
    load('../phase_space_Q500.dat'), ...
    load('../phase_space_Q1000.dat'), ...
    load('../phase_space_Q2500.dat'), ...
    load('../phase_space_Q5000.dat'), ...
};

addpath('../../../../')
RF_Track;

% GENERAL PARAMETERS
% Bunch parameters
mass = RF_Track.electronmass;
Q_ind = -1; % Individual charge

% Algorithm parameters
dt = 10; % Integration step, mm/c
NT = 16; % Transversal mesh points
NZ = 16; % Longitudinal mesh points
%SC = SpaceCharge_PIC_FreeSpace(NT, NT, NZ);
%RF_Track.SC_engine = SC;
warning('off', 'all');
ES = [];
filename_ES = sprintf('../Results_onlySC/NT%d_NZ%d_dt%.2f_energy%d_emitt%.2f.dat', NT, NZ, dt, energy, emitt);

% Loop over all charge values
for idx = 1:length(charges)
    i = charges(idx);
    phase_space_i = phase_space_data{idx};
    charge = i * RF_Track.pC;
    B0 = Bunch6dT(mass, charge, Q_ind, phase_space_i);
    
    vueltas = 0; % Initialization
    I = B0.get_info();

    % tracking
    V = Volume();
    V.odeint_algorithm = 'leapfrog'; % pick your favorite algorithm, 'rk2', 'rkf45', 'leapfrog', 'analytic'
    V.set_s0(0.0); % m, initial point of the simulation
    V.wp_dt_mm = 100;
    V.verbosity = 2;
    %V.sc_dt_mm = dt; % SC kicks
    folder_name = sprintf('PH_%d', i);
    if ~exist(folder_name, 'dir')
        mkdir(folder_name);
    end

    V.wp_basename = fullfile(folder_name, 'watchbeam');
    V.set_s1(20.0); % Final point of simulation

    tic
    B1 = V.track(B0);
    toc

    V.wp_basename = fullfile(folder_name, 'watchbeam');
end
