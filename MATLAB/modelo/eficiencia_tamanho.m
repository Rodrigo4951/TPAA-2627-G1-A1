function [h, npc, corr] = eficiencia_tamanho(caudal, rho3, c)
%EFICIENCIA_TAMANHO  Altura da última pá do compressor (mm) e eficiência que se pode esperar.
%   Bermperis et al. (2025), eq. 1: pás curtas -> folgas relativas maiores -> menos eficiência.
h    = 1000*(1-c.rc)*sqrt(caudal/(rho3*c.Va)/(pi*(1-c.rc^2)));
corr = 0.12*(1 - (13/h)^0.6);
npc  = c.npc0 + corr;
end
