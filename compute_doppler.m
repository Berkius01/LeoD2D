function dop = compute_doppler(p, vis, lb)
%COMPUTE_DOPPLER  Range-rate on the FULL time series, then mask (no gap glue).

    if isfield(vis, 'gs') && isfield(vis, 'sat') && exist('doppler', 'file') == 2
        try
            [fd_Hz, ~] = doppler(vis.gs, vis.sat, p.rf.fc_Hz);
            fd_Hz = fd_Hz(:);
            fd_valid = fd_Hz(vis.valid_idx);
            dop.time = lb.time;
            dop.fd_Hz = fd_valid;
            dop.fd_kHz = fd_valid / 1e3;
            dop.method = 'satellite_communications_toolbox';
            dop.vr_mps = -fd_valid * p.c / p.rf.fc_Hz;
            return;
        catch
        end
    end

    r = vis.range_m;
    dt = p.time.sample_s;
    if numel(r) < 2
        vr = zeros(size(r));
    else
        vr = gradient(r, dt);
    end
    fd_Hz = -(vr / p.c) * p.rf.fc_Hz;
    fd_valid = fd_Hz(vis.valid_idx);

    dop.time = lb.time;
    dop.vr_mps = vr(vis.valid_idx);
    dop.fd_Hz = fd_valid;
    dop.fd_kHz = fd_valid / 1e3;
    dop.method = 'range_rate_gradient';
end
