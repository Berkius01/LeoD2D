function plot_wait_vs_T(p, walker)
%PLOT_WAIT_VS_T  Fig. 6 — T_wait,max vs number of satellites.

    T = [walker.T];
    ymax = [walker.max_wait_min];
    tgt = p.service.T_wait_target_min;

    fig = figure('Color', 'w', 'Position', [80 80 670 280]);
    semilogy(T, ymax, 'o-', 'Color', [31 78 121]/255, 'LineWidth', 1.15, ...
        'MarkerFaceColor', [31 78 121]/255, 'MarkerSize', 5);
    hold on;
    yline(tgt, '--', 'Color', [196 89 17]/255, 'LineWidth', 1.0);
    hold off; grid on;
    xlabel('Number of satellites, T');
    ylabel('T_{wait,max} (min)');
    set(gca, 'XTick', T);
    ylim([8 1200]);

    out = p.output.dir;
    exportgraphics(fig, fullfile(out, 'fig6_wait_vs_T.png'), 'Resolution', p.output.dpi);
    exportgraphics(fig, fullfile(out, 'fig6_wait_vs_T.pdf'), 'ContentType', 'vector');
    close(fig);
    fprintf('Figure 6 saved to: %s\n', out);
end
