function N = sensibilidade_normalizada(d, R)
%SENSIBILIDADE_NORMALIZADA  S* = (Δy/y0)/(Δx/x0) por diferenças centrais (folha PC6, secção 20).
%   Dois passos (1 % e 0,5 %), para confirmar a derivada. Aula S11, diapositivos 8 a 10.
A = R.A;  M = R.M;  m = d.m;  h = [0.01 0.005];
ti = A.turb(1) + A.inst(1);  cb = A.comb(1);  y0 = ti + cb;     % kg, SAF
f = {@(x) ti + cb*(m.CD0*x + m.k*M.CL^2)/M.CD                  % mesma relação da secção 4 da PC6: só o combustível escala
     @(x) ti + cb*(m.CD0 + m.k*x*M.CL^2)/M.CD
     @(x) ti + cb/x
     @(x) ti*x + cb
     @(x) ti + cb*x
     @(x) ti + cb/x};
N.massa_nome = ["C_D0" "k (polar)" "Eficiência da hélice" "Massa específica do motor" "Consumo específico" "PCI da SAF"];
for i = 1:6, N.massa(i,1:2) = arrayfun(@(p) (f{i}(1+p) - f{i}(1-p))/(2*p*y0), h); end
c = R.S.X(41:68,22);  c0 = R.S.X(1,22);                          % g/kWh, ciclo repetido com cada dado alterado
N.ciclo_nome = ["TIT" "OPR" "ηpc" "ηpt" "ΔP" "PCI" "ζ"];
for i = 1:7, q = 4*(i-1);  N.ciclo(i,1:2) = [c(q+1)-c(q+2), c(q+3)-c(q+4)]./(2*h*c0); end
N.massa(:,3) = N.massa(:,1) - N.massa(:,2);  N.ciclo(:,3) = N.ciclo(:,1) - N.ciclo(:,2);
end
