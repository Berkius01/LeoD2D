function st = compute_wait_from_mask(mask, dt, t_end)
%COMPUTE_WAIT_FROM_MASK  Merged access windows and T_wait,max (wrap-inclusive).

    mask = mask(:) > 0;
    m = [false; mask; false];
    d = diff(double(m));
    starts = find(d == 1);
    ends = find(d == -1);
    n = numel(starts);
    if n == 0
        st = struct('n_windows', 0, 'vis_min', 0, ...
            'mean_wait_min', t_end / 120, 'max_wait_min', t_end / 60, ...
            'n_passes', 0);
        return
    end

    a = (starts - 1) * dt;
    b = (ends - 1) * dt;
    vis = sum(b - a);

    % merge overlaps (should already be disjoint)
    compactA = a(1); compactB = b(1);
    cA = []; cB = [];
    for i = 2:n
        if a(i) <= compactB + 1e-9
            compactB = max(compactB, b(i));
        else
            cA(end+1) = compactA; %#ok<AGROW>
            cB(end+1) = compactB; %#ok<AGROW>
            compactA = a(i); compactB = b(i);
        end
    end
    cA(end+1) = compactA;
    cB(end+1) = compactB;

    gaps = [];
    wrap = cA(1) + t_end - cB(end);
    if wrap > 1e-9
        gaps(end+1) = wrap; %#ok<AGROW>
    end
    for i = 1:numel(cA) - 1
        g = cA(i + 1) - cB(i);
        if g > 1e-9
            gaps(end+1) = g; %#ok<AGROW>
        end
    end

    if isempty(gaps)
        maxW = 0; meanW = 0;
    else
        maxW = max(gaps) / 60;
        meanW = sum(gaps.^2) / (2 * t_end) / 60;
    end

    st = struct('n_windows', numel(cA), 'vis_min', vis / 60, ...
        'mean_wait_min', meanW, 'max_wait_min', maxW, ...
        'n_passes', n);
end
