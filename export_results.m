function export_results(summary, p, vis, q12)
%EXPORT_RESULTS  paper_summary.txt (locked metrics) + optional thesis_q12_summary.txt
%   Only fig2–fig6 are copied to paper/figures. Thesis plots stay in results/.

    if nargin < 4
        q12 = [];
    end

    outDir = p.output.dir;
    fpath = fullfile(outDir, 'paper_summary.txt');
    fid = fopen(fpath, 'w');
    fprintf(fid, 'IAC LEO D2D — Simulation Results Summary\n');
    fprintf(fid, 'Generated: %s\n', datestr(now));
    fprintf(fid, 'Visibility method: %s\n', summary.method);
    fprintf(fid, 'Doppler method: %s\n', summary.doppler_method);
    fprintf(fid, 'Orbit RAAN (deg)\t%.0f\n', summary.orbit_raan_deg);
    fprintf(fid, 'Orbit true anomaly (deg)\t%.0f\n', summary.orbit_true_anomaly_deg);
    fprintf(fid, 'Access windows (24 h)\t%d\n', summary.n_windows);
    fprintf(fid, '\nMetric\tValue\n');
    fprintf(fid, 'Visibility duration (min)\t%.1f\n', summary.visibility_duration_min);
    fprintf(fid, 'T_wait,max (min)\t%.1f\n', summary.T_wait_max_min);
    fprintf(fid, 'Mean wait (min)\t%.1f\n', summary.mean_wait_min);
    fprintf(fid, 'T_wait target (min)\t%.0f\n', summary.T_wait_target_min);
    fprintf(fid, 'Maximum elevation (deg)\t%.1f\n', summary.max_elevation_deg);
    fprintf(fid, 'Minimum slant range (km)\t%.1f\n', summary.min_slant_range_km);
    fprintf(fid, 'FSPL min (dB)\t%.1f\n', summary.min_fspl_dB);
    fprintf(fid, 'FSPL max (dB)\t%.1f\n', summary.max_fspl_dB);
    fprintf(fid, 'Max |Doppler| (kHz)\t%.2f\n', summary.max_doppler_kHz);
    fprintf(fid, 'Mean SNR (dB)\t%.1f\n', summary.mean_snr_dB);
    fprintf(fid, 'Max SNR (dB)\t%.1f\n', summary.max_snr_dB);
    fprintf(fid, 'Min SNR (dB)\t%.1f\n', summary.min_snr_dB);
    fprintf(fid, 'Peak P_msg BPSK (%%)\t%.1f\n', summary.peak_Pmsg_bpsk_pct);
    fprintf(fid, 'Mean P_msg BPSK (%%)\t%.2f\n', summary.mean_Pmsg_bpsk_pct);
    fprintf(fid, 'Min P_msg BPSK (%%)\t%.2f\n', summary.min_Pmsg_bpsk_pct);
    fclose(fid);
    fprintf('Paper summary: %s\n', fpath);

    if ~isempty(q12)
        write_thesis_q12_txt(fullfile(outDir, 'thesis_q12_summary.txt'), q12);
    end

    dst = fullfile(fileparts(outDir), '..', '..', 'paper', 'figures');
    if ~exist(dst, 'dir'), mkdir(dst); end
    paperFigs = {'fig2_elevation_range', 'fig3_fspl_snr', 'fig4_doppler', ...
        'fig5_message_success', 'fig6_wait_vs_T'};
    for k = 1:numel(paperFigs)
        for ext = {'.png', '.pdf'}
            src = fullfile(outDir, [paperFigs{k} ext{1}]);
            if exist(src, 'file')
                copyfile(src, fullfile(dst, [paperFigs{k} ext{1}]));
            end
        end
    end
    fprintf('Paper figures copied to: %s\n', dst);
end

function write_thesis_q12_txt(fpath, q)
    fid = fopen(fpath, 'w');
    fprintf(fid, 'Thesis Q12 extensions — paper Table 4 metrics unchanged\n');
    fprintf(fid, 'Generated: %s\n\n', datestr(now));
    fprintf(fid, 'Windows / visibility (min)\t%d / %.1f\n', q.n_windows, q.vis_min);
    fprintf(fid, 'T_wait,max (min)\t%.1f\n', q.T_wait_max_min);
    fprintf(fid, 'El max (deg) / range min (km)\t%.1f / %.1f\n', q.el_max_deg, q.range_min_km);
    fprintf(fid, 'FSPL min / max (dB)\t%.1f / %.1f\n', q.fspl_min_dB, q.fspl_max_dB);
    fprintf(fid, 'SNR min / mean / max (dB)\t%.1f / %.1f / %.1f\n', ...
        q.SNR_min_dB, q.SNR_mean_dB, q.SNR_max_dB);
    fprintf(fid, '|Doppler| max (kHz)\t%.2f\n', q.fd_max_kHz);
    fprintf(fid, 'Pmsg peak BPSK / QPSK / 8PSK (%%)\t%.1f / %.1f / %.4f\n', ...
        100*q.Pmsg_bpsk_peak, 100*q.Pmsg_qpsk_peak, 100*q.Pmsg_8psk_peak);
    fprintf(fid, 'Pmsg mean BPSK / QPSK (%%)\t%.2f / %.2f\n', ...
        100*q.Pmsg_bpsk_mean, 100*q.Pmsg_qpsk_mean);
    fprintf(fid, 'Usable Pmsg>=99%% (min / %% of vis)\t%.2f / %.1f\n', ...
        q.usable_min_Pmsg99, 100*q.frac_Pmsg99);
    fprintf(fid, 'Usable Pmsg>=50%% (min / %% of vis)\t%.2f / %.1f\n', ...
        q.usable_min_Pmsg50, 100*q.frac_Pmsg50);
    fprintf(fid, 'Min elevation for Pmsg>=99%% (deg)\t%.1f\n', q.min_el_Pmsg99_deg);
    fprintf(fid, 'Frac SNR>=10 dB / SNR>=6 dB\t%.3f / %.3f\n', q.frac_SNR10, q.frac_SNR6);
    fprintf(fid, 'T_msg (ms)\t%.2f\n\n', q.T_msg_ms);
    fprintf(fid, 'df_Hz\tsnr_loss_dB\tcycles\tcoherent_ok\n');
    for i = 1:numel(q.doppler_residual)
        r = q.doppler_residual(i);
        fprintf(fid, '%.0f\t%.4f\t%.2f\t%d\n', r.df_Hz, r.snr_loss_dB, ...
            r.cycles_in_packet, r.coherent_ok);
    end
    fclose(fid);
    fprintf('Thesis Q12 summary: %s\n', fpath);
end
