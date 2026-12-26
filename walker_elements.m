function elems = walker_elements(T, P, F)
%WALKER_ELEMENTS  RAAN and true anomaly for Walker-Delta T/P/F (circular).
    if mod(T, P) ~= 0
        error('T must be divisible by P');
    end
    S = T / P;
    elems = zeros(T, 2);
    k = 0;
    for p = 0:P-1
        raan = 360 * p / P;
        for s = 0:S-1
            k = k + 1;
            nu = 360 * s / S + F * 360 / T * p;
            elems(k, :) = [mod(raan, 360), mod(nu, 360)];
        end
    end
end
