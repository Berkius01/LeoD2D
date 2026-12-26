function plot_thesis_q12(p, vis, lb, dop, msg, q)
%PLOT_THESIS_Q12  Advisor Q1–Q11 figures. Names do not start with fig* so
%   export_results does not copy them onto the paper figure folder.

    out = p.output.dir;
    dpi = p.output.dpi;
    el = vis.el_valid(:);
    rng = lb.d_km(:);
    fspl = lb.fspl_dB(:);
    snr = lb.SNR_dB(:);
    fd = dop.fd_kHz(:);
    pb = 100 * msg.Pmsg_bpsk(:);
    pq = 100 * msg.Pmsg_qpsk_same_snr(:);
    p8 = 100 * msg.Pmsg_8psk_same_snr(:);

    set(0, 'DefaultAxesFontName', 'Times New Roman');
    set(0, 'DefaultTextFontName', 'Times New Roman');

    f = figure('Color', 'w', 'Position', [80 80 720 380]);
    yyaxis left;
    plot(el, rng, '.', 'MarkerSize', 5); ylabel('Eğik menzil (km)');
    yyaxis right;
    plot(el, fspl, '.', 'MarkerSize', 5); ylabel('FSPL (dB)');
    xlabel('Yükselim açısı (°)'); grid on;
    title('Geçiş geometrisi ve yol kaybı (el ≥ 10°)');
    exportgraphics(f, fullfile(out, 'thesis_q1_q3_geometri_fspl.png'), 'Resolution', dpi);
    close(f);

    f = figure('Color', 'w', 'Position', [80 80 720 380]);
    plot(el, snr, 'k.', 'MarkerSize', 5); hold on; grid on;
    yline(10, '--', 'SNR = 10 dB');
    yline(6, ':', 'SNR = 6 dB');
    xlabel('Yükselim açısı (°)'); ylabel('SNR (dB)');
    title('Alınan SNR — standart mobil terminal (23 dBm / 0 dBi)');
    exportgraphics(f, fullfile(out, 'thesis_q4_q5_snr.png'), 'Resolution', dpi);
    close(f);

    f = figure('Color', 'w', 'Position', [80 80 720 380]);
    plot(el, fd, 'm.', 'MarkerSize', 5); grid on;
    xlabel('Yükselim açısı (°)'); ylabel('Doppler kayması (kHz)');
    title(sprintf('Uydu hareketi: |f_D|_{max} = %.1f kHz', q.fd_max_kHz));
    exportgraphics(f, fullfile(out, 'thesis_q6_doppler.png'), 'Resolution', dpi);
    close(f);

    snr_ax = linspace(0, 14, 200);
    ber_b = max(psk_curve(snr_ax, 2), 1e-12);
    ber_q = max(psk_curve(snr_ax - 10*log10(2), 4), 1e-12);
    ber_8 = max(psk_curve(snr_ax - 10*log10(3), 8), 1e-12);
    f = figure('Color', 'w', 'Position', [80 80 720 380]);
    semilogy(snr_ax, ber_b, 'LineWidth', 1.2); hold on;
    semilogy(snr_ax, ber_q, 'LineWidth', 1.2);
    semilogy(snr_ax, ber_8, 'LineWidth', 1.2);
    xline(q.SNR_max_dB, '--k');
    grid on;
    xlabel('Link bütçesi SNR = E_s/N_0 (dB)'); ylabel('BER');
    legend('BPSK (E_b/N_0 = SNR)', 'QPSK (aynı SNR, E_b = E_s/2)', ...
        '8PSK (aynı SNR, E_b = E_s/3)', 'Location', 'southwest');
    title('Modülasyon seçimi — sabit alınan güç ve bant genişliği');
    exportgraphics(f, fullfile(out, 'thesis_q7_modulasyon_ber.png'), 'Resolution', dpi);
    close(f);

    rows = q.doppler_residual;
    bers = max([rows.ber], 1e-16);
    f = figure('Color', 'w', 'Position', [80 80 720 380]);
    semilogy(1:numel(bers), bers, 'o-', 'LineWidth', 1.2);
    set(gca, 'XTick', 1:numel(bers), ...
        'XTickLabel', {'0 Hz (telafi)', '100 Hz', '1 kHz', '5 kHz', '43.2 kHz (ham)'});
    ylabel('BPSK BER (tepe SNR)'); grid on;
    title('Doppler telafi edilirse BER ≈ AWGN; edilmezse paket fazı döner');
    exportgraphics(f, fullfile(out, 'thesis_q8_doppler_ber.png'), 'Resolution', dpi);
    close(f);

    f = figure('Color', 'w', 'Position', [80 80 720 380]);
    plot(el, pb, 'b.', el, pq, 'g.', el, p8, 'r.', 'MarkerSize', 5); hold on;
    yline(99, '--k'); ylim([-2 105]); grid on;
    xlabel('Yükselim açısı (°)'); ylabel('P_{msg} (%)');
    legend('BPSK', 'QPSK (aynı SNR)', '8PSK (aynı SNR)', 'P_{msg} = %99', ...
        'Location', 'southeast');
    title('1120 bit SOS — kullanılabilir yükselim bölgesi');
    exportgraphics(f, fullfile(out, 'thesis_q9_q11_pmsg.png'), 'Resolution', dpi);
    close(f);

    fprintf('Thesis Q12 figures saved to: %s\n', out);
end

function ber = psk_curve(ebn0_dB, M)
    if exist('berawgn', 'file') == 2
        ber = berawgn(ebn0_dB(:), 'psk', M, 'nondiff');
        return;
    end
    ebn0 = max(10.^(ebn0_dB(:) / 10), 1e-18);
    if M == 2 || M == 4
        ber = 0.5 * erfc(sqrt(ebn0));
    else
        k = log2(M);
        ber = (1 / k) * erfc(sqrt(k * ebn0) * sin(pi / M));
    end
end
