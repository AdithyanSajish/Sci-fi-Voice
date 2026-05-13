% Sci-Fi and Cave Audio via Convolution and Frequency Analysis
% ADITHYAN S
% S2 ECE-B
% AM.EN.U4ECE25102

clear;
close all;
clc;

% Reading input audio file
[x,fs]=audioread('input_voice.wav'); %fs is sampling frequency

Nx=length(x); %total samples in audio array x
tx=(0:Nx-1)/fs;


% Impulse Response 1: "Large Cave Echo/Reverb"
% decaying echoes spaced 0.3 seconds apart
DelaySamples=round(0.3 * fs); 
hcave=zeros(DelaySamples * 4, 1);
hcave(1)=1;                        % initial reflection volume 100%
hcave(DelaySamples) = 0.7;           % First echo volume 70%
hcave(DelaySamples*2)=0.4;         % Second echo volume 40%
hcave(DelaySamples*3)=0.2;         % Third echo volume 20%
hcave(DelaySamples*4)=0.05;        % Fourth echo volume 5%


% Impulse Response 2: "Metallic Robot"
% fast,closely spaced reflections to create a metallic ringing frequency
lengthrobot=round(0.05 * fs); % 50 milliseconds long
hrobot=zeros(lengthrobot,1);
spacing=35; % An echo every 35 samples
count = 0;
for i=1:spacing:lengthrobot
    decay = exp(-5 * (i-1)/lengthrobot);% exponential raised to a increasing negative value makes the rapid echoes fade out smoothly
    hrobot(i)= (-1)^count; % like a High pass filter to reduce the bass in my voice
    count= count + 1;
end

% Discrete-Time Convolution
ycave=conv(x,hcave);
yrobot=conv(x,hrobot);


% Normalize the audio to prevent clipping during export (values must be between -1 and 1)
ycave= ycave / max(abs(ycave));
yrobot= yrobot / max(abs(yrobot));


% Time vectors for output
tcave = (0:length(ycave)-1) / fs;
trobot = (0:length(yrobot)-1) / fs;


% Frequency Domain Analysis (FFT : fast fourier transform)
X_mag= abs(fft(x));
Ycave_mag= abs(fft(ycave));
Yrobot_mag= abs(fft(yrobot));


% frequency axis (up to fs/2 - highest frequency in audio is half of sampling frequency)
fAxis_x= linspace(0, fs/2, floor(length(X_mag)/2));
fAxis_y_cav= linspace(0, fs/2, floor(length(Ycave_mag)/2));
fAxis_y_rob= linspace(0, fs/2, floor(length(Yrobot_mag)/2));


% 6. Plotting Time Domain
figure;
subplot(3,1,1);
plot(tx, x,'b');
title('Original Dry Voice Signal x[n]');
xlabel('Time (s)');
ylabel('Amplitude');


subplot(3,1,2);
plot(tcave, ycave,'r');
title('Cave Environment Output y_1[n] = x[n] * h_{cavern}[n]');
xlabel('Time (s)');
ylabel('Amplitude');


subplot(3,1,3);
plot(trobot, yrobot,'g');
title('Robotic Environment Output y_2[n] = x[n] * h_{robot}[n]');
xlabel('Time (s)');
ylabel('Amplitude');


% 7. Plotting Frequency Domain
figure;
subplot(3,1,1);
plot(fAxis_x, X_mag(1:floor(length(X_mag)/2)), 'b'); 
title('Spectrum of Original Signal |X(f)|');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
xlim([0 5000]);

subplot(3,1,2);
plot(fAxis_y_cav, Ycave_mag(1:floor(length(Ycave_mag)/2)), 'r'); 
title('Spectrum of Cavern Output |Y_1(f)|');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
xlim([0 5000]);

subplot(3,1,3);
plot(fAxis_y_rob, Yrobot_mag(1:floor(length(Yrobot_mag)/2)), 'g'); 
title('Spectrum of Robotic Output |Y_2(f)|');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
xlim([0 5000]);


% 8. Exporting the output file
audiowrite('cavern_output.wav', ycave, fs);
audiowrite('robot_output.wav', yrobot, fs);
disp('Processing complete. Audio files exported.');