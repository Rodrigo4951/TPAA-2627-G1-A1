function g = gas_ideal(comb, f)
%GAS_IDEAL  Propriedades do ar (f = 0) ou dos gases de combustão, com cp variável com a temperatura.
%   g = gas_ideal("SAF", f)  f = kg de combustível por kg de ar · comb: "SAF" ou "H2"
%   g.R (J/(kg·K)) · g.cp(T) · g.h(T) entalpia sensível · g.s(T) entropia a 1 atm (sem a pressão)
%   Combustão completa e pobre: C -> CO₂, H -> H₂O, o oxigénio que sobra fica nos gases.
%   Coeficientes: McBride, Gordon e Reno (1993), NASA TM-4513: ntrs.nasa.gov/citations/19940013151
Ru = 8.314462618;                                               % J/(mol·K)
%        N2         O2         Ar        CO2        H2O
Mm = [28.0134    31.9988    39.948    44.0095    18.01528]/1000;   % kg/mol
x  = [0.78084    0.20946    0.00934   0.00040    0];  x = x/sum(x); % ar seco, fração molar
n  = x/sum(x.*Mm);                                              % mol por kg de ar

switch comb                                                     % mol de C e de H por kg de combustível
    case "SAF", C = 12/0.170335;  H = 26/0.170335;              % n-dodecano, C12H26: parafina como as do HEFA
    case "H2",  C = 0;            H = 2/0.00201588;
end
n = (n + f*[0, -(C + H/4), 0, C, H/2])/(1 + f);                 % mol por kg de gás
assert(all(n >= 0), 'gas_ideal: mistura rica, falta oxigénio');

g.n = n;  g.x = n/sum(n);  g.R = Ru*sum(n);
[a, b] = coeficientes();
g.cp = @(T) Ru*pol(T, @(c,T) c(1,:) + c(2,:).*T + c(3,:).*T.^2 + c(4,:).*T.^3 + c(5,:).*T.^4);
h0   = @(T) Ru*pol(T, @(c,T) c(1,:).*T + c(2,:).*T.^2/2 + c(3,:).*T.^3/3 + c(4,:).*T.^4/4 + c(5,:).*T.^5/5 + c(6,:));
g.h  = @(T) h0(T) - h0(298.15);                                 % zero a 25 °C, a referência do PCI
g.s  = @(T) Ru*pol(T, @(c,T) c(1,:).*log(T) + c(2,:).*T + c(3,:).*T.^2/2 + c(4,:).*T.^3/3 + c(5,:).*T.^4/4 + c(7,:));

    function y = pol(T, forma)                                  % abaixo e acima de 1000 K há coeficientes diferentes
        if T < 1000, y = sum(n.*forma(a, T)); else, y = sum(n.*forma(b, T)); end
    end
end

function [baixo, alto] = coeficientes()
% cp/Ru = a1 + a2·T + a3·T² + a4·T³ + a5·T⁴ ; a6 entalpia ; a7 entropia. Colunas: N2 O2 Ar CO2 H2O
baixo = [ 3.53100528       3.78245636      2.5         2.35677352       4.19864056
         -1.23660987e-04  -2.99673415e-03  0           8.98459677e-03  -2.03643410e-03
         -5.02999437e-07   9.84730200e-06  0          -7.12356269e-06   6.52040211e-06
          2.43530612e-09  -9.68129508e-09  0           2.45919022e-09  -5.48797062e-09
         -1.40881235e-12   3.24372836e-12  0          -1.43699548e-13   1.77197817e-12
         -1.04697628e+03  -1.06394356e+03 -745.375    -4.83719697e+04  -3.02937267e+04
          2.96747468       3.65767573      4.37967491  9.90105222      -8.49032208e-01];
alto  = [ 2.95257626       3.66096083      2.5         4.63659493       2.67703787
          1.39690057e-03   6.56365523e-04  0           2.74131991e-03   2.97318329e-03
         -4.92631691e-07  -1.41149485e-07  0          -9.95828531e-07  -7.73769690e-07
          7.86010367e-11   2.05797658e-11  0           1.60373011e-10   9.44336689e-11
         -4.60755321e-15  -1.29913248e-15  0          -9.16103468e-15  -4.26900959e-15
         -9.23948645e+02  -1.21597725e+03 -745.375    -4.90249341e+04  -2.98858938e+04
          5.87189252       3.41536184      4.37967491 -1.93534855       6.88255571];
end
