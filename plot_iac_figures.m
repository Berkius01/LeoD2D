function plot_iac_figures(p, vis, lb, dop, msg)
%PLOT_IAC_FIGURES  Fig. 2–5 at IAC column width. Gaps = NaN (6 windows visible).

    out = p.output.dir;
    dpi = p.output.dpi;
    t_h = hours(vis.time - vis.time(1));
    m = vis.valid_idx;

    el = vis.el_deg; el(~m) = NaN;
    rng = vis.range_m / 1000; rng(~m) = NaN;
    fspl = nan(size(m)); fspl(m) = lb.fspl_dB;
    snr = nan(size(m)); snr(m) = lb.SNR_dB;
    fd = nan(size(m)); fd(m) = dop.fd_kHz;
    ber = nan(size(m)); ber(m) = msg.ber_bpsk;
    pm = nan(size(m)); pm(m) = 100 * msg.Pmsg_bpsk;

    set(0, 'DefaultAxesFontName', 'Times New Roman');
    set(0, 'DefaultTextFontName', 'Times New Roman');

    fig2 = figure('Color', 'w', 'Position', [80 80 670 430]);
    subplot(2, 1, 1);
    plot(t_h, el, 'Color', [31 78 121]/255, 'LineWidth', 1.15); grid on;
    ylabel('Elevation (°)'); ylim([0 90]);
    subplot(2, 1, 2);
    plot(t_h, rng, 'Color', [196 89 17]/255, 'LineWidth', 1.15); grid on;
    ylabel('Slant range (km)'); xlabel('Time (h)');
    exportgraphics(fig2, fullfile(out, 'fig2_elevation_range.png'), 'Resolution', dpi);
    exportgraphics(fig2, fullfile(out, 'fig2_elevation_range.pdf'), 'ContentType', 'vector');
    close(fig2);

    fig3 = figure('Color', 'w', 'Position', [80 80 670 430]);
    subplot(2, 1, 1);
    plot(t_h, fspl, 'Color', [196 89 17]/255, 'LineWidth', 1.15); grid on;
    ylabel('FSPL (dB)');
    subplot(2, 1, 2);
    plot(t_h, snr, 'Color', [84 130 53]/255, 'LineWidth', 1.15); grid on;
    ylabel('SNR (dB)'); xlabel('Time (h)');
    exportgraphics(fig3, fullfile(out, 'fig3_fspl_snr.png'), 'Resolution', dpi);
    exportgraphics(fig3, fullfile(out, 'fig3_fspl_snr.pdf'), 'ContentType', 'vector');
    close(fig3);

    fig4 = figure('Color', 'w', 'Position', [80 80 670 260]);
    plot(t_h, fd, 'Color', [112 48 160]/255, 'LineWidth', 1.15); grid on;
    xlabel('Time (h)'); ylabel('Doppler (kHz)');
    exportgraphics(fig4, fullfile(out, 'fig4_doppler.png'), 'Resolution', dpi);
    exportgraphics(fig4, fullfile(out, 'fig4_doppler.pdf'), 'ContentType', 'vector');
    close(fig4);

    fig5 = figure('Color', 'w', 'Position', [80 80 670 430]);
    subplot(2, 1, 1);
    semilogy(t_h, max(ber, 1e-12), 'Color', [31 78 121]/255, 'LineWidth', 1.15); grid on;
    ylabel('BER');
    subplot(2, 1, 2);
    plot(t_h, pm, 'Color', [31 78 121]/255, 'LineWidth', 1.15); grid on;
    ylabel('P_{msg} (%)'); xlabel('Time (h)');
    exportgraphics(fig5, fullfile(out, 'fig5_message_success.png'), 'Resolution', dpi);
    exportgraphics(fig5, fullfile(out, 'fig5_message_success.pdf'), 'ContentType', 'vector');
    close(fig5);

    fprintf('Figures 2–5 saved to: %s\n', out);
end
