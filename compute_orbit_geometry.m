function geom = compute_orbit_geometry(p)
%COMPUTE_ORBIT_GEOMETRY  Keplerian LEO pass geometry (no toolbox required).
%   Propagates a circular LEO orbit and computes azimuth, elevation, slant
%   range from Hatay ground point using ECEF / ENU transforms.

    mu = 3.986004418e14;       % [m^3/s^2]
    Re = 6378137;              % [m]
    omega_e = 7.2921159e-5;    % Earth rotation [rad/s]

    h = p.orbit.altitude_km * 1e3;
    a = Re + h;
    n = sqrt(mu / a^3);        % mean motion [rad/s]

    inc = deg2rad(p.orbit.inclination_deg);
    Omega = deg2rad(p.orbit.raan_deg);
    argp = deg2rad(p.orbit.arg_periapsis_deg);
    nu0 = deg2rad(p.orbit.true_anomaly_deg);

    lat_gs = deg2rad(p.scenario.lat_deg);
    lon_gs = deg2rad(p.scenario.lon_deg);

    nSteps = floor(p.time.duration_hours * 3600 / p.time.sample_s);
    dt = p.time.sample_s;
    t_sec = (0:nSteps - 1)' * dt;

    time = p.time.start + seconds(t_sec);

    az = zeros(nSteps, 1);
    el = zeros(nSteps, 1);
    r = zeros(nSteps, 1);

    % Ground station ECEF (spherical Earth)
    r_gs = ecef_from_ll(lat_gs, lon_gs, 0, Re);

    R_eci2ecef0 = eci_to_ecef_matrix(0);

    for k = 1:nSteps
        tk = t_sec(k);
        nu = nu0 + n * tk;

        % Perifocal position (circular)
        r_pf = [a * cos(nu); a * sin(nu); 0];

        % Perifocal -> ECI  (R3(-RAAN) * R1(-inc) * R3(-argp))
        R_eci = R3(-Omega) * R1(-inc) * R3(-argp);
        r_eci = R_eci * r_pf;

        % ECI -> ECEF (Earth rotation)
        R_eci2ecef = eci_to_ecef_matrix(omega_e * tk);
        r_sat = R_eci2ecef * r_eci;

        % Line-of-sight from GS to satellite
        rho = r_sat - r_gs;
        rho_norm = norm(rho);
        r(k) = rho_norm;

        % ENU at ground station
        enu = ecef_to_enu(rho, lat_gs, lon_gs);
        el(k) = rad2deg(asin(max(-1, min(1, enu(3) / rho_norm))));
        az(k) = rad2deg(mod(atan2(enu(1), enu(2)), 2 * pi));
    end

    geom.time = time;
    geom.az_deg = az;
    geom.el_deg = el;
    geom.range_m = r;
    geom.toolbox = false;
    geom.method = 'keplerian_ecef';
end

function r = ecef_from_ll(lat, lon, alt, Re)
    r = [(Re + alt) * cos(lat) * cos(lon);
         (Re + alt) * cos(lat) * sin(lon);
         (Re + alt) * sin(lat)];
end

function R = eci_to_ecef_matrix(theta)
    c = cos(theta); s = sin(theta);
    R = [ c,  s, 0;
         -s,  c, 0;
          0,  0, 1];
end

function enu = ecef_to_enu(rho, lat, lon)
    sl = sin(lon); cl = cos(lon);
    sb = sin(lat); cb = cos(lat);
    R = [-sl,      cl,     0;
         -sb*cl, -sb*sl, cb;
          cb*cl,  cb*sl, sb];
    enu = R * rho;
end

function R = R1(a)
    c = cos(a); s = sin(a);
    R = [1, 0,  0;
         0, c, -s;
         0, s,  c];
end

function R = R3(a)
    c = cos(a); s = sin(a);
    R = [ c, -s, 0;
          s,  c, 0;
          0,  0, 1];
end
