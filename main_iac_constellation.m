function walker = main_iac_constellation(p)
%MAIN_IAC_CONSTELLATION  Walker-Delta T_wait,max for paper Table 5 / Fig. 6.
%  Kepler/ECEF (same as single-sat). walkerDelta T/P/F element placement.

    if nargin < 1
        setup_iac_simulation();
        p = config_parameters();
    end

    nSteps = floor(p.time.duration_hours * 3600 / p.time.sample_s);
    t_sec = (0:nSteps - 1)' * p.time.sample_s;
    t_end = p.time.duration_hours * 3600;
    dt = p.time.sample_s;

    configs = [
        1, 1, 0
        6, 6, 3
        8, 4, 2
        9, 3, 0
        12, 6, 0
        16, 4, 3
        20, 5, 4
        24, 6, 1
        ];

    walker = struct('T', {}, 'P', {}, 'F', {}, 'n_windows', {}, ...
        'vis_min', {}, 'mean_wait_min', {}, 'max_wait_min', {});

    outFile = fullfile(p.output.dir, 'walker_continuity_matlab.txt');
    fid = fopen(outFile, 'w');
    fprintf(fid, 'T\tP\tF\twindows\tvis_min\tmean_wait_min\tmax_wait_min\n');

    for k = 1:size(configs, 1)
        T = configs(k, 1); Ppl = configs(k, 2); F = configs(k, 3);
        mask = false(nSteps, 1);
        elems = walker_elements(T, Ppl, F);
        for i = 1:size(elems, 1)
            el = leo_elevation_series(p, elems(i, 1), elems(i, 2), t_sec);
            mask = mask | (el >= p.scenario.min_elev_deg);
        end
        st = compute_wait_from_mask(mask, dt, t_end);
        walker(k).T = T;
        walker(k).P = Ppl;
        walker(k).F = F;
        walker(k).n_windows = st.n_windows;
        walker(k).vis_min = st.vis_min;
        walker(k).mean_wait_min = st.mean_wait_min;
        walker(k).max_wait_min = st.max_wait_min;
        fprintf('T=%d P=%d F=%d  windows=%d  vis=%.1f  meanW=%.1f  maxW=%.1f\n', ...
            T, Ppl, F, st.n_windows, st.vis_min, st.mean_wait_min, st.max_wait_min);
        fprintf(fid, '%d\t%d\t%d\t%d\t%.2f\t%.2f\t%.2f\n', ...
            T, Ppl, F, st.n_windows, st.vis_min, st.mean_wait_min, st.max_wait_min);
    end
    fclose(fid);
    fprintf('Wrote %s\n', outFile);
end
