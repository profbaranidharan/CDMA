clc; clear; close all;

%% Parameters
N = 8;        % Number of bits per user
sf = 8;       % Spreading factor
users = 2;    % Number of users
SNR_dB = 10;  % Channel SNR

%% Generate Data
data = randi([0 1], users, N);          
bpsk = 2*data - 1;                      

%% Generate PN sequences
PN = 2*randi([0 1], users, sf) - 1;     

%% Spread Data
spread = zeros(users, N*sf);
for u = 1:users
    spread(u,:) = kron(bpsk(u,:), PN(u,:));
end

%% Transmit Signal
tx_signal = sum(spread,1);

%% Plot Stage-by-Stage
total_rows = 3*users + 2;  
figure('Name','CDMA Stage-by-Stage','NumberTitle','off');

for u = 1:users
    subplot(total_rows,1,u);
    stem(bpsk(u,:),'LineWidth',1.5); grid on;
    title(['User ', num2str(u), ' Original Data']); ylim([-1.5 1.5]);
end

for u = 1:users
    subplot(total_rows,1,users+u);
    plot(spread(u,:),'LineWidth',1.5); grid on;
    title(['User ', num2str(u), ' Spread Signal']);
end

subplot(total_rows,1,2*users+1);
plot(tx_signal,'k','LineWidth',1.5); grid on;
title('Transmitted CDMA Signal (Superimposed Users)');

%% AWGN Channel
rx_signal = awgn(tx_signal, SNR_dB, 'measured');

subplot(total_rows,1,2*users+2);
plot(rx_signal,'r','LineWidth',1.5); grid on;
title(['Received Signal after AWGN, SNR = ', num2str(SNR_dB), ' dB']);

%% Despread and Recover Data
despread = zeros(users,N);
for u = 1:users
    rx_matrix = reshape(rx_signal, sf, N);
    despread(u,:) = sign(sum(rx_matrix .* PN(u,:).',1));
end
rx_bits = (despread+1)/2; 

for u = 1:users
    subplot(total_rows,1,2*users+2+u);
    stem(rx_bits(u,:),'LineWidth',1.5); grid on;
    title(['User ', num2str(u), ' Recovered Data']); ylim([-0.5 1.5]);
end

%% Display BER
for u = 1:users
    BER(u) = sum(rx_bits(u,:) ~= data(u,:))/N;
    disp(['User ', num2str(u), ' BER = ', num2str(BER(u))]);
end
