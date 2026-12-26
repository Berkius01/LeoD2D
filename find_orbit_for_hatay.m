function p = find_orbit_for_hatay(p)
%FIND_ORBIT_FOR_HATAY  Auto-select RAAN / true anomaly for Hatay pass (Toolbox).
%   Uses Satellite Communications Toolbox coarse grid search, then stores
%   winning elements in p.orbit for reproducibility in paper Table 1 footnote.

    if ~exist('satelliteScenario', 'file')
        error('Satellite Communications Toolbox required. Install via MATLAB Add-Ons.');
    end

    fprintf('Searching orbit (RAAN, true anomaly) for Hatay pass...\n');

    pCoarse = p;
    pCoarse.time.sample_s = 30;
    pCoarse.time.duration_hours = 24;

    bestMaxEl = -Inf;
    bestRaan = p.orbit.raan_deg;
    bestNu = p.orbit.true_anomaly_deg;

    for raan = 0:20:340
        for nu = 0:30:330
            pTry = pCoarse;
            pTry.orbit.raan_deg = raan;
            pTry.orbit.true_anomaly_deg = nu;
            el = quick_max_elevation(pTry);
            if el > bestMaxEl
                bestMaxEl = el;
                bestRaan = raan;
                bestNu = nu;
            end
            if el >= p.scenario.min_elev_deg
                p.orbit.raan_deg = raan;
                p.orbit.true_anomaly_deg = nu;
                fprintf('  Pass found: RAAN = %.0f deg, nu = %.0f deg (max el = %.1f deg)\n', ...
                    raan, nu, el);
                return;
            end
        end
    end

    if bestMaxEl >= p.scenario.min_elev_deg
        p.orbit.raan_deg = bestRaan;
        p.orbit.true_anomaly_deg = bestNu;
        fprintf('  Best pass: RAAN = %.0f deg, nu = %.0f deg (max el = %.1f deg)\n', ...
            bestRaan, bestNu, bestMaxEl);
        return;
    end

    error('No LEO pass above %.0f deg found in 24 h for Hatay.', p.scenario.min_elev_deg);
end

function maxEl = quick_max_elevation(p)
    t0 = p.time.start;
    dt = seconds(p.time.sample_s);
    tStop = t0 + hours(p.time.duration_hours);
    sc = satelliteScenario(t0, tStop, dt);
    Re = 6378137;
    a = Re + p.orbit.altitude_km * 1e3;
    sat = satellite(sc, a, p.orbit.eccentricity, ...
        p.orbit.inclination_deg, p.orbit.raan_deg, ...
        p.orbit.arg_periapsis_deg, p.orbit.true_anomaly_deg);
    gs = groundStation(sc, p.scenario.lat_deg, p.scenario.lon_deg);
    [~, el, ~] = aer(gs, sat);
    maxEl = max(el);
end
