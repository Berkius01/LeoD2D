function p = config_parameters()
%CONFIG_PARAMETERS  Fixed parameter block for IAC Hatay LEO D2D paper simulation.
%   All values are engineering assumptions for pass-level analysis until
%   validated by simulation output. Paper Table 1 must match this struct.

    p = struct();

    %% Physical constants
    p.c = 3e8;              % speed of light [m/s]
    p.k_B = 1.380649e-23;   % Boltzmann constant [J/K]

    %% Scenario — Hatay pilot disaster region
    p.scenario.name = 'Hatay / Antakya pilot emergency messaging';
    p.scenario.lat_deg = 36.20;
    p.scenario.lon_deg = 36.16;
    p.scenario.min_elev_deg = 10;

    %% Simulation time window
    p.time.start = datetime(2026, 3, 1, 0, 0, 0);
    p.time.duration_hours = 24;
    p.time.sample_s = 5;

    %% Simulation engine
    p.sim.engine = 'keplerian_ecef';  % toolbox used when present

    %% LEO orbit (reference geometry; not an operator TLE)
    p.orbit.altitude_km = 600;
    p.orbit.inclination_deg = 53;
    p.orbit.eccentricity = 0;
    p.orbit.raan_deg = 0;
    p.orbit.arg_periapsis_deg = 0;
    p.orbit.true_anomaly_deg = 0;

    %% Access continuity target (study-defined; not a 3GPP SOS rule)
    p.service.T_wait_target_min = 60;

    %% RF link — smartphone-class UE uplink (S-band / NTN-D2D assumption)
    p.rf.fc_Hz = 2e9;               % 2 GHz carrier
    p.rf.Pt_dBm = 23;               % UE TX power
    p.rf.Gt_dBi = 0;                % omni UE antenna
    p.rf.Gr_dBi = 25;               % satellite spot beam
    p.rf.B_Hz = 180e3;              % narrowband emergency channel
    p.rf.T_sys_K = 300;             % system noise temperature
    p.rf.L_other_dB = 3;            % atm / pol / implementation margin

    %% Emergency message
    p.message.N_bits = 1120;        % 140 byte SOS packet
    p.message.modulation = 'BPSK';  % paper reports BPSK only

    %% Output
    p.output.dir = fullfile(fileparts(mfilename('fullpath')), 'results');
    p.output.dpi = 300;

    if ~exist(p.output.dir, 'dir')
        mkdir(p.output.dir);
    end
end
