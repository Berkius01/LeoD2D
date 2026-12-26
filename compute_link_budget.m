function lb = compute_link_budget(p, vis)
%COMPUTE_LINK_BUDGET  FSPL, received power, and SNR for valid pass samples.

    r_m = vis.range_valid;
    d_km = r_m / 1000;
    f_MHz = p.rf.fc_Hz / 1e6;

    fspl_dB = 32.44 + 20*log10(d_km) + 20*log10(f_MHz);

    Pr_dBm = p.rf.Pt_dBm + p.rf.Gt_dBi + p.rf.Gr_dBi - fspl_dB - p.rf.L_other_dB;

    N_dBm = 10*log10(p.k_B * p.rf.T_sys_K * p.rf.B_Hz) + 30;
    SNR_dB = Pr_dBm - N_dBm;

    lb.time = vis.time_valid;
    lb.range_m = r_m;
    lb.d_km = d_km;
    lb.fspl_dB = fspl_dB;
    lb.Pr_dBm = Pr_dBm;
    lb.N_dBm = N_dBm;
    lb.SNR_dB = SNR_dB;
end
