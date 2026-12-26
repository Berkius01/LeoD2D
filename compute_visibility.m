function vis = compute_visibility(p)
%COMPUTE_VISIBILITY  Full-window elevation / range plus T_wait,max.
%   Prefers Satellite Communications Toolbox; otherwise Kepler/ECEF.

    if exist('satelliteScenario', 'file') == 2
        try
            vis = compute_visibility_toolbox(p);
        catch err
            warning('Toolbox visibility failed (%s). Using Kepler/ECEF.', err.message);
            vis = compute_visibility_kepler(p);
        end
    else
        vis = compute_visibility_kepler(p);
    end

    valid_idx = vis.el_deg >= p.scenario.min_elev_deg;
    vis.valid_idx = valid_idx;
    vis.time_valid = vis.time(valid_idx);
    if isfield(vis, 'az_deg')
        vis.az_valid = vis.az_deg(valid_idx);
    end
    vis.el_valid = vis.el_deg(valid_idx);
    vis.range_valid = vis.range_m(valid_idx);

    if ~any(valid_idx)
        error('No samples above %.0f deg elevation.', p.scenario.min_elev_deg);
    end

    t_end = p.time.duration_hours * 3600;
    st = compute_wait_from_mask(valid_idx, p.time.sample_s, t_end);
    vis.num_passes = st.n_passes;
    vis.n_windows = st.n_windows;
    vis.total_access_min = st.vis_min;
    vis.T_wait_max_min = st.max_wait_min;
    vis.mean_wait_min = st.mean_wait_min;
end

function vis = compute_visibility_kepler(p)
    nSteps = floor(p.time.duration_hours * 3600 / p.time.sample_s);
    t_sec = (0:nSteps - 1)' * p.time.sample_s;
    [el, r, az] = leo_elevation_series(p, p.orbit.raan_deg, p.orbit.true_anomaly_deg, t_sec);
    vis = struct();
    vis.time = p.time.start + seconds(t_sec);
    vis.az_deg = az;
    vis.el_deg = el;
    vis.range_m = r;
    vis.toolbox = false;
    vis.method = 'keplerian_ecef';
end

function vis = compute_visibility_toolbox(p)
    t0 = p.time.start;
    dt = seconds(p.time.sample_s);
    tStop = t0 + hours(p.time.duration_hours);

    sc = satelliteScenario(t0, tStop, dt);
    Re = 6378137;
    a = Re + p.orbit.altitude_km * 1e3;

    sat = satellite(sc, a, p.orbit.eccentricity, ...
        p.orbit.inclination_deg, p.orbit.raan_deg, ...
        p.orbit.arg_periapsis_deg, p.orbit.true_anomaly_deg, ...
        'Name', 'LEO-600-ref');

    gs = groundStation(sc, p.scenario.lat_deg, p.scenario.lon_deg, ...
        'MinElevationAngle', p.scenario.min_elev_deg, ...
        'Name', 'Pilot-UE');

    ac = access(sat, gs);
    intervals = accessIntervals(ac);
    [az, el, r] = aer(gs, sat, 'CoordinateSystem', 'geographic');

    n = numel(el);
    time = t0 + seconds((0:n - 1) * p.time.sample_s);

    vis = struct();
    vis.time = time(:);
    vis.az_deg = az(:);
    vis.el_deg = el(:);
    vis.range_m = r(:);
    vis.toolbox = true;
    vis.method = 'satellite_communications_toolbox';
    vis.scenario = sc;
    vis.sat = sat;
    vis.gs = gs;
    vis.access = ac;
    vis.intervals = intervals;
end
