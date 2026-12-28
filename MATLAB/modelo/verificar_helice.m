function H = verificar_helice(d, M, V)
%VERIFICAR_HELICE  A eficiência usada para a hélice é possível? (folha PC1, linhas 104 a 113)
%   Compara com o máximo teórico (disco atuador), que só conta a energia que fica no ar.
%   Diâmetro e rotação são os de um avião representativo da classe: o Anexo não os dá.
%   Vetores: [cruzeiro, V2 com um motor]
m = d.m;  A = pi*m.D_hel^2/4;                                   % m², disco da hélice
H.V     = [M.V V.V2];                                           % m/s
H.usada = [m.np m.np_v2];
H.T     = [M.D/2, m.np_v2*M.P_inst/2/V.V2];                     % N por hélice
q       = 0.5*[M.rho V.rho2].*H.V.^2;                           % Pa
H.maxima = 2./(1 + sqrt(1 + H.T./(q*A)));
H.cumpre = veredicto(H.usada <= H.maxima);
som     = [M.a sqrt(1.4*287.05*308.15)];                        % m/s; V2 com 35 °C
H.mach  = sqrt((pi*m.D_hel*m.rpm/60)^2 + H.V.^2)./som;          % ponta da pá
end
