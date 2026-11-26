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
dt = 20; % Integration step, mm/c
NT = 16; % Transversal mesh points
NZ = 16; % Longitudinal mesh points
IB = IntraBeamScattering(NT, NT, NZ, 100); % Sin Ncol
%SC = SpaceCharge_PIC_FreeSpace(NT, NT, NZ);
%RF_Track.SC_engine = SC;
warning('off', 'all');
ES = [];
filename_ES = sprintf('Results_onlyIBS/NT%d_NZ%d_dt%.2f_energy%d_emitt%.2f.dat', NT, NZ, dt, energy, emitt);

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
    V.add_collective_effect (IB);
    V.set_s0(0.0); % m, initial point of the simulation
    V.verbosity = 2;
    V.dt_mm = 5;
    %V.sc_dt_mm = dt; % SC kicks
    V.cfx_dt_mm = dt; % IBS kicks
    %V.wp_dt_mm = 20;
    V.set_s1(20.0); % Final point of simulation

    folder_name = sprintf('../Phase_space_onlyIBS_%d', i);
    if ~exist(folder_name, 'dir')
        mkdir(folder_name);
    end

    V.wp_basename = fullfile(folder_name, 'watchbeam');
    V.set_s1(20.0); % Final point of simulation

    tic
    B1 = V.track(B0);
    toc

    uncorr = B1.get_phase_space('%Z %P');
    Z = uncorr(:, 1);
    P = uncorr(:, 2);
    value = get_SES(Z, P);
    disp(value)
    ES = [ES; value];
    
end
 save(filename_ES, 'ES', '-ascii');
