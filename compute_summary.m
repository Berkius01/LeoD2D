function s = compute_summary(p, vis, lb, dop, msg)
%COMPUTE_SUMMARY  Paper Table 4 metrics (no hypothesis pass/fail).

    s = struct();
    s.method = vis.method;
    s.doppler_method = dop.method;
    s.orbit_raan_deg = p.orbit.raan_deg;
    s.orbit_true_anomaly_deg = p.orbit.true_anomaly_deg;

    dt = p.time.sample_s;
    s.n_windows = vis.n_windows;
    s.num_passes = vis.num_passes;
    s.visibility_duration_min = vis.total_access_min;
    s.T_wait_max_min = vis.T_wait_max_min;
    s.mean_wait_min = vis.mean_wait_min;
    s.T_wait_target_min = p.service.T_wait_target_min;
    s.max_elevation_deg = max(vis.el_valid);
    s.min_slant_range_km = min(lb.d_km);
    s.max_fspl_dB = max(lb.fspl_dB);
    s.min_fspl_dB = min(lb.fspl_dB);
    s.max_doppler_kHz = max(abs(dop.fd_kHz));
    s.mean_snr_dB = mean(lb.SNR_dB);
    s.min_snr_dB = min(lb.SNR_dB);
    s.max_snr_dB = max(lb.SNR_dB);
    s.mean_Pmsg_bpsk_pct = 100 * mean(msg.Pmsg_bpsk);
    s.peak_Pmsg_bpsk_pct = 100 * max(msg.Pmsg_bpsk);
    s.min_Pmsg_bpsk_pct = 100 * min(msg.Pmsg_bpsk);
    s.ber_peak_bpsk = min(msg.ber_bpsk);

    fprintf('\n=== IAC LEO D2D — Simulation Summary ===\n');
    fprintf('Visibility method        : %s\n', s.method);
    fprintf('Doppler method           : %s\n', s.doppler_method);
    fprintf('Orbit RAAN / nu          : %.0f / %.0f deg\n', s.orbit_raan_deg, s.orbit_true_anomaly_deg);
    fprintf('Access windows (24 h)    : %d (same satellite)\n', s.n_windows);
    fprintf('Visibility duration      : %.1f min\n', s.visibility_duration_min);
    fprintf('T_wait,max (wrap)        : %.1f min  (target %.0f min)\n', ...
        s.T_wait_max_min, s.T_wait_target_min);
    fprintf('Mean wait (uniform)      : %.1f min\n', s.mean_wait_min);
    fprintf('Max elevation            : %.1f deg\n', s.max_elevation_deg);
    fprintf('Min slant range          : %.1f km\n', s.min_slant_range_km);
    fprintf('FSPL range               : %.1f – %.1f dB\n', s.min_fspl_dB, s.max_fspl_dB);
    fprintf('Max |Doppler|            : %.2f kHz\n', s.max_doppler_kHz);
    fprintf('SNR (mean / max / min)   : %.1f / %.1f / %.1f dB\n', s.mean_snr_dB, s.max_snr_dB, s.min_snr_dB);
    fprintf('P_msg peak / mean BPSK   : %.1f / %.2f %%\n', s.peak_Pmsg_bpsk_pct, s.mean_Pmsg_bpsk_pct);
    fprintf('========================================\n\n');
end
