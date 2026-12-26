function q = compute_thesis_q12(p, vis, lb, dop, msg)
%COMPUTE_THESIS_Q12  Usable-pass and residual-Doppler metrics (not paper Table 4).
%   Paper BPSK / FSPL / SNR / |fD| numbers are unchanged. This block answers
%   advisor Q7–Q10: modulation, Doppler residual, usable fraction of visibility.

    dt = p.time.sample_s;
    el = vis.el_valid(:);
    snr = lb.SNR_dB(:);
    pb = msg.Pmsg_bpsk(:);
    N = p.message.N_bits;
    B = p.rf.B_Hz;
    Ts = 1 / B;
    Tmsg = N / B;

    q = struct();
    q.vis_min = vis.total_access_min;
    q.n_windows = vis.n_windows;
    q.T_wait_max_min = vis.T_wait_max_min;
    q.el_max_deg = max(el);
    q.range_min_km = min(lb.d_km);
    q.range_max_km = max(lb.d_km);
    q.fspl_min_dB = min(lb.fspl_dB);
    q.fspl_max_dB = max(lb.fspl_dB);
    q.SNR_min_dB = min(snr);
    q.SNR_mean_dB = mean(snr);
    q.SNR_max_dB = max(snr);
    q.fd_max_kHz = max(abs(dop.fd_kHz));
    q.N_dBm = lb.N_dBm(1);
    q.Pr_min_dBm = min(lb.Pr_dBm);
    q.Pr_max_dBm = max(lb.Pr_dBm);
    q.T_msg_ms = Tmsg * 1e3;

    q.Pmsg_bpsk_peak = max(pb);
    q.Pmsg_bpsk_mean = mean(pb);
    q.Pmsg_qpsk_peak = max(msg.Pmsg_qpsk_same_snr);
    q.Pmsg_qpsk_mean = mean(msg.Pmsg_qpsk_same_snr);
    q.Pmsg_8psk_peak = max(msg.Pmsg_8psk_same_snr);
    q.Pmsg_8psk_mean = mean(msg.Pmsg_8psk_same_snr);

    m99 = pb >= 0.99;
    m50 = pb >= 0.50;
    q.frac_Pmsg99 = mean(m99);
    q.frac_Pmsg50 = mean(m50);
    q.frac_SNR10 = mean(snr >= 10);
    q.frac_SNR6 = mean(snr >= 6);
    q.usable_min_Pmsg99 = sum(m99) * dt / 60;
    q.usable_min_Pmsg50 = sum(m50) * dt / 60;
    if any(m99)
        q.min_el_Pmsg99_deg = min(el(m99));
    else
        q.min_el_Pmsg99_deg = NaN;
    end

    df = [0, 100, 1e3, 5e3, 43.2e3];
    snr_peak = max(snr);
    rows = struct('df_Hz', {}, 'snr_loss_dB', {}, 'snr_eff_dB', {}, ...
        'ber', {}, 'cycles_in_packet', {}, 'coherent_ok', {});
    for i = 1:numel(df)
        loss_lin = sinc(df(i) * Ts) .^ 2;
        loss_lin = max(loss_lin, 1e-18);
        snr_eff = snr_peak + 10*log10(loss_lin);
        ber = psk_ber_q12(snr_eff, 2);
        cycles = df(i) * Tmsg;
        rows(i).df_Hz = df(i);
        rows(i).snr_loss_dB = -10*log10(loss_lin);
        rows(i).snr_eff_dB = snr_eff;
        rows(i).ber = ber;
        rows(i).cycles_in_packet = cycles;
        rows(i).coherent_ok = cycles < 0.1;
    end
    q.doppler_residual = rows;

    fprintf('\n=== Thesis Q12 extensions (paper Table 4 unchanged) ===\n');
    fprintf('Pmsg peak BPSK / QPSK / 8PSK : %.1f / %.1f / %.4f %%\n', ...
        100*q.Pmsg_bpsk_peak, 100*q.Pmsg_qpsk_peak, 100*q.Pmsg_8psk_peak);
    fprintf('Usable (Pmsg>=99%%)           : %.2f min  (%.1f %% of visibility)\n', ...
        q.usable_min_Pmsg99, 100*q.frac_Pmsg99);
    fprintf('Min elevation for Pmsg>=99%%  : %.1f deg\n', q.min_el_Pmsg99_deg);
    fprintf('Doppler residual 43.2 kHz     : sinc loss %.2f dB, %.0f cycles/packet\n', ...
        rows(end).snr_loss_dB, rows(end).cycles_in_packet);
    fprintf('========================================================\n\n');
end

function ber = psk_ber_q12(ebn0_dB, M)
    if exist('berawgn', 'file') == 2
        ber = berawgn(ebn0_dB, 'psk', M, 'nondiff');
        return;
    end
    ebn0 = max(10.^(ebn0_dB / 10), 1e-18);
    ber = 0.5 * erfc(sqrt(ebn0));
end
