function msg = compute_message_success(p, lb)
%COMPUTE_MESSAGE_SUCCESS  Theoretical PSK BER and emergency message P_msg.
%
%   Link-budget SNR is Es/N0 in bandwidth B. Paper reports BPSK only
%   (Rb ≈ B so Eb/N0 = SNR). QPSK/8PSK at the same SNR are thesis
%   extensions: each bit gets Es/k, so Eb/N0 = SNR - 10*log10(k).

    SNR_dB = lb.SNR_dB;
    N = p.message.N_bits;

    ber_bpsk = psk_ber(SNR_dB, 2);
    ber_qpsk = psk_ber(SNR_dB - 10*log10(2), 4);
    ber_8psk = psk_ber(SNR_dB - 10*log10(3), 8);

    clip = @(ber) min(max(ber, 0), 1 - 1e-16);
    Pmsg_bpsk = (1 - clip(ber_bpsk)) .^ N;
    Pmsg_qpsk = (1 - clip(ber_qpsk)) .^ N;
    Pmsg_8psk = (1 - clip(ber_8psk)) .^ N;

    msg.time = lb.time;
    msg.SNR_dB = SNR_dB;
    msg.ber_bpsk = ber_bpsk;
    msg.ber_qpsk_same_snr = ber_qpsk;
    msg.ber_8psk_same_snr = ber_8psk;
    msg.Pmsg_bpsk = Pmsg_bpsk;
    msg.Pmsg_qpsk_same_snr = Pmsg_qpsk;
    msg.Pmsg_8psk_same_snr = Pmsg_8psk;
end

function ber = psk_ber(ebn0_dB, M)
    ebn0_dB = ebn0_dB(:);
    if exist('berawgn', 'file') == 2
        ber = berawgn(ebn0_dB, 'psk', M, 'nondiff');
        return;
    end
    ebn0 = 10.^(ebn0_dB / 10);
    ebn0 = max(ebn0, 1e-18);
    if M == 2 || M == 4
        ber = 0.5 * erfc(sqrt(ebn0));
    else
        k = log2(M);
        ber = (1 / k) * erfc(sqrt(k * ebn0) * sin(pi / M));
    end
end
