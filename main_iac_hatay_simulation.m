%% MAIN_IAC_HATAY_SIMULATION  Pass-level LEO D2D + Walker-Delta T_wait,max
%  Paper geometry: 600 km / 53°, RAAN=0, nu=0 (no auto-tune).
%
%  cd('...\IAC_LEO_D2D_Simulation')
%  main_iac_hatay_simulation

clear; clc; close all;

setup_iac_simulation();
p = config_parameters();

fprintf('Scenario : %s\n', p.scenario.name);
fprintf('Location : %.2f N, %.2f E\n', p.scenario.lat_deg, p.scenario.lon_deg);
fprintf('Orbit    : RAAN=%.0f deg, nu=%.0f deg, inc=%.0f deg, h=%.0f km\n', ...
    p.orbit.raan_deg, p.orbit.true_anomaly_deg, p.orbit.inclination_deg, p.orbit.altitude_km);
fprintf('T_wait target : %.0f min\n\n', p.service.T_wait_target_min);

vis = compute_visibility(p);
fprintf('Method: %s | Windows: %d | Visible: %.1f min | T_wait,max=%.1f min\n\n', ...
    vis.method, vis.n_windows, vis.total_access_min, vis.T_wait_max_min);

lb = compute_link_budget(p, vis);
dop = compute_doppler(p, vis, lb);
msg = compute_message_success(p, lb);
summary = compute_summary(p, vis, lb, dop, msg);
q12 = compute_thesis_q12(p, vis, lb, dop, msg);

plot_iac_figures(p, vis, lb, dop, msg);
plot_thesis_q12(p, vis, lb, dop, msg, q12);
walker = main_iac_constellation(p);
plot_wait_vs_T(p, walker);

export_results(summary, p, vis, q12);

results = struct('parameters', p, 'summary', summary, 'method', vis.method, ...
    'walker', walker, 'q12', q12, 'el_deg', vis.el_valid, 'range_km', lb.d_km, ...
    'fspl_dB', lb.fspl_dB, 'SNR_dB', lb.SNR_dB, 'fd_kHz', dop.fd_kHz, ...
    'Pmsg_bpsk', msg.Pmsg_bpsk, 'Pmsg_qpsk', msg.Pmsg_qpsk_same_snr, ...
    'T_wait_max_min', vis.T_wait_max_min);

save(fullfile(p.output.dir, 'iac_hatay_results.mat'), 'results', 'summary', 'walker', 'q12', '-v7.3');
fprintf('Done. Results: %s\n', p.output.dir);
