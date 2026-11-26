%--Plot the magnitude spectrum of a signal using FFT
function FFT_yang(x,Fs)
nfft= 2^nextpow2(length(x));
x=x-mean(x);
% x=x.*hanning(nfft);
x_fft=fft(x,nfft);
x_A=2*abs(x_fft(1:nfft/2))/length(x);
x_f=Fs*(0:nfft/2-1)/nfft;

plot(x_f,x_A,'k');
xlabel('\fontname{Times New Roman}\rm{Frequency}\fontname{Times New Roman}\it{ f}\fontname{Times New Roman}\rm{/Hz}');
ylabel('\fontname{Times New Roman}\rm{Magnitude}\fontname{Times New Roman}\it{ A}')
box off;
end
