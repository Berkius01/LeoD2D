function [el_deg, range_m, az_deg] = leo_elevation_series(p, raan_deg, nu0_deg, t_sec)
%LEO_ELEVATION_SERIES  Vectorized circular LEO elevation / range (ECEF).
%   Matches compute_orbit_geometry.m / compute_walker_continuity.py.

    mu = 3.986004418e14;
    Re = 6378137;
    omega_e = 7.2921159e-5;

    a = Re + p.orbit.altitude_km * 1e3;
    n = sqrt(mu / a^3);
    inc = deg2rad(p.orbit.inclination_deg);
    Omega = deg2rad(raan_deg);
    argp = deg2rad(p.orbit.arg_periapsis_deg);
    nu = deg2rad(nu0_deg) + n * t_sec(:)';

    r_pf = [a * cos(nu); a * sin(nu); zeros(size(nu))];
    R_eci = R3(-Omega) * R1(-inc) * R3(-argp);
    r_eci = R_eci * r_pf;

    th = omega_e * t_sec(:)';
    c = cos(th); s = sin(th);
    r_sat = [c .* r_eci(1, :) + s .* r_eci(2, :);
            -s .* r_eci(1, :) + c .* r_eci(2, :);
             r_eci(3, :)];

    lat = deg2rad(p.scenario.lat_deg);
    lon = deg2rad(p.scenario.lon_deg);
    r_gs = [(Re) * cos(lat) * cos(lon);
            (Re) * cos(lat) * sin(lon);
            (Re) * sin(lat)];
    rho = r_sat - r_gs;
    range_m = sqrt(sum(rho.^2, 1))';

    sl = sin(lon); cl = cos(lon);
    sb = sin(lat); cb = cos(lat);
    e = (-sl * rho(1, :) + cl * rho(2, :))';
    nn = (-sb * cl * rho(1, :) - sb * sl * rho(2, :) + cb * rho(3, :))';
    u = (cb * cl * rho(1, :) + cb * sl * rho(2, :) + sb * rho(3, :))';
    el_deg = asind(max(-1, min(1, u ./ range_m)));
    az_deg = mod(atan2d(e, nn), 360);
end

function R = R1(a)
    c = cos(a); s = sin(a);
    R = [1, 0, 0; 0, c, -s; 0, s, c];
end

function R = R3(a)
    c = cos(a); s = sin(a);
    R = [c, -s, 0; s, c, 0; 0, 0, 1];
end
