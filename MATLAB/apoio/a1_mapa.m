function mapa = a1_mapa(R)
%A1_MAPA  Liga cada célula calculada do Excel ao valor correspondente do MATLAB.
%   mapa('PC1!B45') devolve a potência no veio em cruzeiro, em W.
%   Serve para a GUI mostrar os quadros das folhas com os valores do caso em ensaio.
mapa = containers.Map('KeyType','char','ValueType','any');
d=R.d; M=R.M; K=R.K; A=R.A; T=R.T; C=R.C; S=R.S; Q=R.Q; I=R.I; V=R.V; U=R.U; W=R.W;
m=d.m; a=d.a; c=d.c; t=d.t;

%% Dados de entrada: a célula de cada um está em a1_dados
[~, P] = a1_dados();
for i = 1:height(P)
    if ~isempty(P.celula{i})
        q = split(P.campo{i}, '.');  mapa(P.celula{i}) = d.(q{1}).(q{2});
    end
end

%% PC1
F = 'PC1';
poe('B15',M.T); poe('B16',M.p/1000); poe('B17',M.rho);
poe('B27',M.fator(2)); poe('B29',M.fator(3)); poe('B31',M.fator(5));
poe('B33:B45',[M.m_disp M.m_margem M.m_proj M.m_cr M.a M.V M.q M.L M.CL M.CD M.D M.P_prop M.P_cr]');
poe('B46',M.t_cr); poe('B47:B51',M.P([1 2 3 5 6])'); poe('B52:B57',M.E'); poe('B58',M.P_inst); poe('B59',M.E_tot);
poe('B65',M.subida.razao); poe('B66',M.P(3)/1000); poe('B67',V.fracao); poe('B69',V.disp);
poe('B73:H77',trocos(M.subida)); poe('B98:H102',trocos(M.descida));
poe('B85:B89',V.exigida'); poe('C85:C89',V.cumpre'); poe('D85:D89',V.folga');
poe('C91',V.rho2); poe('D91',V.V2); poe('E91',V.CL2); poe('B92',V.reserva); poe('C92',V.reserva_cumpre);
h = R.H;  poe('C106',m.D_hel); poe('C107',m.rpm); poe('B108:C111',[h.T; h.V; h.maxima; h.usada]); poe('B112:C112',h.cumpre); poe('B113:C113',h.mach);
poe('B117:D119',V.topo);
poe('B123:D126',V.desc); poe('E123:E126',V.desc_ok);
poe('W4:W13',[M.CL M.CD M.D M.P_prop M.P(1:4) M.P(5) M.P(6)]');
poe('W14:W19',[m.t_taxi m.t_to m.t_sub M.t_cr m.t_des m.t_res]');
poe('W20:W28',[M.E_tot M.P_inst M.m_disp M.m_margem M.T M.p/1000 m.mach M.V m.np]');

%% PC2
F = 'PC2';
poe('B5',M.P_inst/1000); poe('B6',M.m_proj); poe('B7',m.V_lim); poe('B11',c.PCI); poe('B12',c.rho); poe('B16',A.f_V);
poe('B29:H34',[M.P'/1000 M.t'/3600 A.psfc' A.comb_seg' A.P_el_h' A.P_tb_h' A.comb_h']);
poe('B190:H191',A.baixa); poe('F192:H192',sum(A.baixa(:,5:7)));
poe('C35',sum(M.t)/3600); poe('E35',A.comb(1)); poe('H35',A.comb(3));
poe('B39:E54',[A.P_term; A.P_elet; A.P_bat; A.E_bat; A.comb; A.turb; A.inst; A.tanque; A.bat; A.mot; A.elet; ...
               A.total; A.folga; A.m_desc; A.volume; A.E_in]);
poe('C55:E55',[d.w.TRL_lh2 d.w.TRL_hib 6]);
poe('B60:E60',A.ok_massa); poe('B61:E61',A.ok_volume); poe('B62:E62',A.passa); poe('F60',M.m_proj); poe('F61',m.V_lim);
poe('B68:B71',[W.peso_troca A.pack_min_h A.pack_saf A.pack_min_e]');
poe('B76:B78',[d.w.TRL_lh2 d.w.TRL_hib 6]');
s = [A.sens.x A.sens.massa A.sens.folga A.sens.volume];
poe('B83:H85',s(1:3,:)); poe('B87:H89',s(4:6,:)); poe('B91:H93',s(7:9,:)); poe('D94:H94',s(10,3:7));
q = A.tq; poe('B103:B108',[q.V_liq q.V_int q.D q.Lc q.De q.V_ext]');
f = A.pilha;
poe('B112:E112',f.P); poe('B115:E115',f.calor); poe('B116:E116',f.arref); poe('D117:E117',f.pilha);
poe('B118:E118',f.motel); poe('D119:E119',f.H2); poe('D120:E120',f.inst*[1 1]);
poe('B121:E121',f.total); poe('B122:E122',f.folga); poe('B123',f.folga_adv(1)); poe('D123:E123',f.folga_adv(3:4)); poe('D124:E124',f.p_min);
z = R.Z;  poe('B131:B133',{z.t_min; z.margem; z.cumpre}); poe('B134',465); poe('B136:B137',[z.area z.indice]'); poe('B139:B141',[z.reta z.gasto_min]');
poe('A144:I149',[z.fonte z.S_fonte z.calor z.evapora z.noite z.volume z.volume_adv]);
[~,~,q] = h2_saturado(1);  poe('A178:E182',q(:,1:5)); poe('G178:G182',q(:,6)); poe('F178:F182',q(:,5)-q(:,4)); poe('H178:H182',q(:,6)./q(:,3)-1);
poe('B184:B185',[R.d.a.rho_H2 R.d.l.h_vap]'); poe('B14',R.d.a.rho_H2); poe('B138',R.d.l.h_vap);
poe('A165:H170',[z.isol z.espuma z.perdido z.soma z.De z.cabe z.volume z.volume_adv]); poe('B173',z.melhor);
z = R.F;  poe('B155:D157',[z.largura z.altura z.D_max]); poe('E155:E157',z.cabe); poe('F155:I157',[z.comprimento z.filas z.volume]);
poe('P4',M.P_inst/1000); poe('P5:P10',A.psfc');
poe('P11:S13',[A.comb; A.turb; A.inst]); poe('Q14',A.f_V);
poe('P16:S19',[A.total; A.m_desc; A.volume; A.E_in]); poe('P20:S20',A.passa);

%% PC3
F = 'PC3';
poe('B5:B10',[c.TIT c.OPR c.npc m.gama M.T m.mach]'); poe('B15',t.k_cmsx); poe('B22',t.f_rel);
a2 = T.cr;  b2 = T.to;  G = @(b) b.G;
poe('B28:C29',[T.T2; T.Tc]); poe('B30:C31',[T.mg; T.p4/1e5]);
poe('B32:C45',[b2.escala*[1 1]; b2.altura*[1 1]; b2.corda*[1 1]; b2.raio*[1 1]; b2.Ag*1e4*[1 1]; a2.G b2.G; a2.Re b2.Re; a2.h_g b2.h_g
               a2.m_pa*1000 b2.m_pa*1000; a2.Red b2.Red; a2.h_c b2.h_c; b2.areas*[1 1]; T.entre*[1 1]; T.frente*[1 1]]);
poe('B49:D49',b2.T_rel*[1 1 1]); poe('B50:D51',[T.R_tbc; T.q]); poe('B52:D53',[T.dTar; T.Tm]); poe('D54',T.Ts);
poe('B55:D56',[T.phi_min(2)*[1 1 1]; T.phi]); poe('B57:D57',T.cumpre); poe('B58:D58',T.Tm_adv); poe('B59:D59',T.cumpre_adv);
poe('B60:D61',[T.Tm_cr; T.TIT_max]);
r = T.rob;
for i = 1:20
    n = num2str(64+i);
    if ~isnan(r.valor(i)), poe(['B' n],r.valor(i)); end
    poe(['C' n ':E' n],r.x(i,:)); poe(['F' n],r.cumpre(i));
end
poe('B88:C89',[T.phi_min; T.phi_cr T.phi(3)]);
v = R.B;  mat5 = @(x) reshape(x,5,7)';
poe('A94:A100',v.TIT'); poe('B94:F100',mat5(v.Bii.zeta)); poe('A103:A109',v.TIT'); poe('B103:F109',mat5(v.Bii.c));
k = v.base20;
poe('B112:F115',[v.melhor(:,[1 2 3 4 6]); v.Bii.TIT(k) v.Bii.OPR(k) v.Bii.zeta(k) v.Bii.c(k) v.Bii.ar(k)]);
g = T.mat; poe('B122:D122',g.sem_ar); poe('B123:D124',[g.margem; g.margem_adv]); poe('B125:C125',g.vida(1:2)); poe('B126:C126',g.resta(1:2));
poe('C132',c.TIT); poe('B133:C133',Q.Tref); poe('B134:C135',Q.rotor); poe('B136:C137',Q.andar);
poe('B138:C138',Q.modelo*[1 1]); poe('B139:C139',Q.dif); poe('B140:C140',Q.custo_andar);
poe('B156:B160',[Q.custo_ar Q.face_projeto Q.perda_nasa U.folga(1,3)]');
poe('L4:M4',t.T_lim*[1 1]); poe('L5:M5',[T.Tm_cr(3) T.Tm(3)]); poe('L6:M7',[T.Tc; T.phi_min]); poe('M8',T.Tm_adv(3));
poe('L9:M9',t.zeta*[1 1]); poe('M10',T.TIT_max(1)); poe('M11',T.TIT_max(3)); poe('M13',100*Q.custo_ar);

%% PC3_varrimento
F = 'PC3_varrimento';
poe('B5:S144',v.Bii.passagens); poe('B145:S284',v.Bi.passagens);
x = v.A.passagens;  poe('B285:N304',x(:,1:13)); poe('S285:S304',x(:,14));
q = @(s) [s.TIT s.OPR s.npc s.zeta s.x];
poe('B308:R342',q(v.Bii)); poe('B343:R377',q(v.Bi)); poe('B378:R382',q(v.A));

%% PC4
F = 'PC4';
poe('B14',m.np);
for j = 1:2
    if j == 1, s = C.cr; k = 'Q'; e = [M.T M.p m.mach]; else, s = C.to; k = 'R'; e = [t.T_to 101325 0]; end
    poe([k '7:' k '9'],e'); poe([k '10'],s.V0); poe([k '11'],s.zeta);
    lin = [6 12:18 20:33 35:38 40];
    x = [s.cpc s.gc s.T2 s.p2 s.nc s.T3 s.p3 s.wc s.cpcc s.p4 s.f s.b s.cph s.gh s.dh s.nt s.alfa s.dht s.T5 s.wt s.V9 s.w s.Fj s.weq s.c s.eta s.fecho];
    for i = 1:numel(lin), poe([k num2str(lin(i))],x(i)); end
    poe(sprintf('B%d:F%d',19+4*j,22+4*j),s.itc);  poe(sprintf('B%d:H%d',30+3*j,32+3*j),s.itt);
end
poe('R39',C.m_ar);
poe('N48:N53',M.nomes');
poe('O48:S53',[M.P'/1000 M.t'/3600 [a.c_taxi a.c_to a.c_sub a.c_pw a.c_des a.c_pw]' C.c_seg' C.m_seg']);
poe('P54',sum(M.t)/3600); poe('S54',C.comb); poe('S55',C.E_in); poe('S56',C.eta_g); poe('S57',A.comb(1));
poe('Q61:S61',[C.m_seg(4) C.breguet C.d_breguet]); poe('Q62',C.to.c); poe('S62',C.d_real);
poe('Q63:S63',[S.fq(4,13) c.c_real S.d_ref]);
cl = c.classe;  poe('O134:O136',[1215 cl{:,2}]'); poe('Q134:S136',[S.fq(4:end,13) [c.c_real cl{:,5}]' [S.d_ref; S.classe(:,2)]]); poe('Q64:S64',[S.eta_ideal S.eta_ideal(1)/S.eta_ideal(2)-1]);
nomes = ["Base" "TIT −100 K" "TIT +100 K" "OPR 15" "OPR 25" "OPR 45" "ηpc 0,82" "ηpc 0,92" "ηpt 0,87" "ηpt 0,94" ...
         "ΔP 2 %" "ΔP 6 %" "PCI 41" "PCI 44" "ηpr 0,78" "ηpr 0,90" "ηpt −1 ponto"];
for i = 1:17, poe(sprintf('Q%d:S%d',67+i,67+i),S.X(S.nome==nomes(i),[22 19 23])); end
poe('O72',25);
poe('O99:O100',[C.m_motor C.rho3]'); poe('O103:O107',[C.h_pa C.corr C.npc_est c.npc c.npt]');
cS = @(n) S.X(S.nome==n,22);
poe('O108',cS("ηpc 0,90 e ηpt 0,92"));
OPR = [15 20 25 30 35];  fixo = "OPR " + OPR;
for i = 1:5
    n = 111 + i;
    poe(sprintf('N%d',n),OPR(i)); poe(sprintf('O%d',n),S.tam(5+i,10)); poe(sprintf('Q%d',n),S.tam(5+i,11));
    poe(sprintf('R%d',n),cS("OPR "+OPR(i)+", ηpc do tamanho")); poe(sprintf('S%d',n),cS(fixo(i)));
end
fr = S.nome=="Análise fria";
fq = [S.X(fr,22) C.cr.c; S.fq(1,13) C.to.c; S.fq(1,12) C.to.w; S.X(fr,23) C.comb];
poe('Q120:S123',[fq fq(:,2)./fq(:,1)-1]);

X = R.X;                                                        % composição real dos gases
poe('Q127:R128',[C.cr.c X.cr.c; C.to.c X.to.c]); poe('Q129:R129',[S.fq(4,13) X.pw.c]); poe('R130',1+X.dE_H2(1));
poe('S127:S129',[X.cr.c/C.cr.c; X.to.c/C.to.c; X.pw.c/S.fq(4,13)]-1);
poe('Q144:R158',[m.altitude 0; m.mach 0; M.T t.T_to; c.OPR*[1 1]; c.TIT*[1 1]; t.zeta*[1 1]; [M.P_cr M.P_inst]/1000; M.P_cr/(V.fracao*M.P_inst) 1
    C.m_ar/2*[C.cr.p2/C.to.p2*sqrt(C.to.T2/C.cr.T2) 1]; C.cr.w C.to.w; C.cr.c C.to.c; C.cr.eta C.to.eta; C.cr.T3 C.to.T3; C.cr.T5 C.to.T5; T.cr.Tm T.to.Tm]);
g = R.L;  poe('Q170:R173',[1 g.carga; c.TIT g.TIT; c.OPR g.OPR; C.cr.c g.c]); poe('R174',g.aumento); poe('O182:O185',g.ref(:,1)); poe('Q182:Q185',g.ref(:,2)); poe('R182:R186',[g.gama; g.carga]); poe('Q186',M.P_cr/1000); poe('O186',M.P_cr/1000/g.carga); poe('R187',g.dentro); poe('Q175:R175',C.comb + [0 C.m_seg(4)*g.aumento]);
poe('Q162:R163',[M.P_inst/1000 min(V.folga); T.Tm_adv(3) t.T_lim/T.Tm_adv(3)-1]); poe('Q165:R166',[A.comb(1) U.crit.consumo; I.m_desc(1) m.MTOM/I.m_desc(1)-1]);

%% PC4_sens
F = 'PC4_sens';
poe('B4:X18',S.X(1:15,:)); poe('B22',S.X(1,22)-C.cr.c); poe('B25:X49',traco(S.X(16:40,:)));
poe('Y25:Y28',[0.96 0.995 0.99*c.nm 0.99*c.nb]'); poe('Y29',0); poe('Y32:Y34',[0.03 0.06 15]'); poe('Y37:Y38',[20 c.npt-0.01]'); poe('Y40:Y41',[30 35]');
g = R.L;  X_ = zeros(6,23);
for i = 1:6
    s = g.s(i);  X_(i,:) = [g.it(i,1:2) c.npc c.npt c.dp c.PCI m.np s.T3 s.f s.zeta s.b s.p4 s.V9 s.T5a s.T5b s.T5 s.wt s.wc s.w s.Fj s.weq s.c C.comb*s.c/C.cr.c];
end
poe('B74:X79',X_); poe('Y74:Y79',g.it(:,4)); poe('Y72',g.carga);
poe('B53:L62',S.tam); poe('B67:N70',S.fq(1:4,:)); poe('B83:N84',S.fq(5:6,:));

%% PC5
F = 'PC4_tabela';  q = entalpia_ar();  q(:,2) = 1000*q(:,2);  poe('A4:B121',q);  poe('C4:C120',diff(q(:,2))./diff(q(:,1)));

F = 'PC5';
poe('C12:C16',[I.m_H2 I.dh I.calor I.fracao I.perm]'); poe('B20:C25',I.parcelas); poe('B27:C27',I.total);
poe('B28:C28',M.m_proj*[1 1]); poe('B29:C30',[I.folga; I.m_desc]); poe('B31:C32',[I.comb_ciclo; I.total_ciclo]);
poe('B36:C43',[I.volume; I.folga_V; M.P_inst/1000*[1 1]; M.E_tot*[1 1]; I.E_in; I.eta; I.E_in_ciclo; I.eta_ciclo]);
poe('B47',"B.ii: furos retos e TBC"); poe('B48:B50',[T.Tm(3) t.T_lim T.Tm_adv(3)]'); poe('B58:C58',I.extra);
poe('B64:C64',veredicto(M.P_inst*[1 1] >= M.P_inst)); poe('B66:C66',I.ok_massa); poe('B67:C67',I.ok_volume);
x = "Não cumpre"; if T.Tm_adv(3) <= t.T_lim, x = "Cumpre (preliminar)"; end, poe('B68',x);
poe('B69',"9 (≤50 %) / 7 (100 %)"); poe('C69',d.w.TRL_lh2); poe('B76:B77',[A.pack_saf A.pack_min_e]');
x = "Insuficiente"; if all(V.cumpre(1:2)=="Cumpre"), x = "Verificada"; end, poe('B78',x);

poe('B84:C91',I.real);

%% PC6
F = 'PC6';
j = R.J;  poe('B226:D229',[j.ganha(1:4)' j.ganha(5:8)' j.menor(1:4)']); poe('B234:B235',1-U.fat.R2');
poe('B5:D12',[K.d_aer; K.CD0; K.k; K.np; K.ig; K.bat; K.f_c; K.f_m]);
poe('B16:D17',[K.kappa; K.m_lim]);
poe('B19:D19',U.massa(1,:)); poe('B20:D20',U.folga(1,:)); poe('B21:D21',U.m_desc(1,:)); poe('B22:D22',U.volume(1,:)); poe('B23:D23',U.E_in(1,:)); poe('B24:D24',U.cumpre(1,:));
poe('B26:D26',U.m_H2); poe('B27:D27',U.massa(2,:)); poe('B28:D28',U.folga(2,:)); poe('B29:D29',U.m_desc(2,:)); poe('B30:D30',U.tq.D); poe('B31:D31',U.volume(2,:)); poe('B32:D32',U.E_in(2,:)); poe('B33:D33',U.cumpre(2,:));
poe('B35:D35',U.massa(3,:)); poe('B36:D36',U.folga(3,:)); poe('B37:D37',U.m_desc(3,:)); poe('B38:D38',U.volume(3,:)); poe('B39:D39',U.cumpre(3,:));
r = U.crit; poe('B43:B48',[r.np r.ig r.folga_ig20 r.ig_c r.consumo r.kgkW]');
amp = @(x) [x x(:,2)-x(:,1)];
poe('B53:D60',amp(U.oat_saf)); poe('B64:D71',amp(U.oat_lh2));
poe('B75:B79',[C.d_breguet C.to.c C.d_real U.massa(1,2)-I.total(1) U.massa(2,2)-I.total(2)]');
v = [U.vol.saf_rho; U.vol.saf_pci; U.vol.lh2_isol]; poe('B86:D88',[v abs(diff(v,1,2))]);
poe('B92:D100',[U.oat_ciclo U.oat_ciclo(:,1)-U.oat_ciclo(:,2)]);
poe('B104:C107',[U.menos1 U.menos1_rel]);
poe('C112:C116',[K.kgkW_base K.kgkW]'); poe('D112',a.c_cr*1000); poe('D114',d.u.motores{2,4});
poe('B121:C124',U.real.saf); poe('D121:D124',U.real.ok_saf); poe('B125:C128',U.real.lh2); poe('D125:D128',U.real.ok_lh2);
for i = 1:3, n = 127 + 6*i; poe(sprintf('B%d:E%d',n,n+4),U.varr{i}); poe(sprintf('C%d:D%d',n+5,n+5),U.varr_crit(i,:)); end
poe('B154:B168',[M.P_inst/2000 m.CLmax m.np c.OPR c.TIT c.npc c.npt C.cr.c a.c_cr*1000 K.kgkW_base a.ig a.e_bat a.p_mot a.p_pil U.kg_km]');
f = U.fat; o = [1 2 5 4 6 3 7];                                 % ordem das linhas no Excel
poe('B173:B179',f.efeito(o,1)); poe('C173:D179',f.peso(o,:)); poe('C180:D180',1-f.R2);
poe('C181:D181',[64 128]); poe('C182:D182',f.pior); poe('C183:D183',f.falham); poe('C184:D184',f.so_uma);
poe('A188:A191',W.trl_x'); poe('B188:B191',W.trl_limiar'); poe('C188:C191',W.trl_vence'); poe('B195:B202',U.refin);

g = R.G;  poe('B206:D207',[g.kgkW; g.consumo]); poe('B208:D209',g.ig); poe('B210:D211',g.bat); poe('B212:D212',g.p_mot);
poe('B213:D220',[g.saf; g.lh2; g.vol; g.hib; g.ele]); poe('B221:D221',g.cumprem);
poe('B263:D271',[g.m_desc; g.E_in; g.pont]); poe('B272:D272',g.escolha); poe('B273:D273',g.TRL_min);
poe('B308:D308',U.pot.exigida); poe('B309:D310',U.pot.instalada(2:3,:)); poe('B311:D311',veredicto(U.pot.exigida <= U.pot.instalada(1,:))); poe('B312:D312',veredicto(U.pot.exigida <= U.pot.instalada(3,:))); poe('B313:D316',U.pot.peso);

F = 'PC6_fatorial';
poe('A5:A132',(1:128)'); poe('B5:H132',f.X); poe('I5:M132',[f.kappa f.saf f.lh2 f.V f.V250]); poe('N5:O132',f.prev); poe('P3:W3',R.J.fixa); poe('P5:W132',R.J.dif);
poe('B136:H137',f.b(2:8,:)'); poe('I136:I137',f.b(1,:)'); poe('J136:J137',f.R2');

%% PC7
F = 'PC7';
h = R.O;  vz = num2cell(h.viragem);  vz(isnan(h.viragem)) = {'Não muda'};
poe('B98:E102',h.pesos); poe('F98:H102',h.pont); poe('I98:I102',h.melhor); poe('B97:E97',h.ordem);
poe('B115:B118',h.usados'); poe('C115:C118',vz');
poe('B122:D125',[h.usados' h.dif' h.pontos']); poe('F122:F125',h.influencia'); poe('G122:G125',h.sem'); poe('B126',h.razao_min);
poe('B5:E5',W.massa); poe('B6:E6',W.volume); poe('B7:E7',W.admissivel); poe('B8:D8',W.adverso);
poe('B12:D13',[W.m_desc; W.E_in]); poe('B14:D14',W.pareto_E); poe('B15:D15',W.pareto_CO2); poe('B20:D20',W.CO2);
poe('B29:D32',W.nota); poe('B35:E42',W.pesos); poe('F35:H42',W.pont); poe('I35:I42',W.melhor);
poe('B43',W.peso_troca); poe('B46:F49',W.co2_int);
poe('B74',M.P_inst/1000); poe('B76',I.total(1)); poe('B77',I.m_desc(1)); poe('B78',I.volume(1)); poe('B79',I.E_in(1)); poe('B81',W.CO2(1));
q = R.P;  poe('B138:D146',[q.com q.sem q.rel]); poe('C147:D147',q.real'); poe('F138:F146',m.MTOM-q.sem); poe('G138:G146',repmat(U.m_lim,9,1)); poe('F147',I.real(1,2)-I.real(6,2)); poe('B151:D151',q.outros(1,:)); poe('B152:C153',q.outros(2:3,1:2)); poe('B157:B160',q.pratica); poe('C157:D160',repmat(q.sem(1:2)',4,1));
poe('B130:D132',traco(R.N.pont)); poe('F130:F132',R.N.melhor);
poe('B87:B93',[r.np W.peso_troca W.TRL_min r.ig A.pack_min_e r.consumo r.kgkW]');

%% PC7.1 e PC7.2
F = 'PC4';  q = R.Cal;  poe('Q192:R196',q.desvio); poe('Q197:R197',q.pior); poe('R200',q.fator); poe('R213:S216',q.alt); poe('Q204:S208',q.projeto);
F = 'PC4_sens';  poe('B89:X116',R.S.X(41:68,:)); poe('B120:X122',R.S.X(69:71,:)); poe('B126:N127',R.Cal.ciclo);
F = 'PC6';  poe('B244:D249',R.Sn.massa); poe('B252:D258',R.Sn.ciclo);
F = 'PC3';  poe('D88:D89',T.phi_adv');
q = R.Ct;  poe('B166:E171',q.R); poe('B174:D176',q.verif); poe('C180:E180',[t.t_tbc*1000 t.k_tbc t.T_tbc]); poe('C181:D181',q.lig); poe('C182:E182',[t.t_w*1000 t.k_cmsx t.T_cmsx]);
poe('B185:C189',q.alt); poe('D185:D189',q.alt_cumpre); poe('E185:E189',q.alt_folga); poe('A194:A200',q.z); poe('B194:D200',q.phi); poe('E194:E200',q.phi_cumpre); poe('B201:D201',[T.phi_min(2) T.phi_adv(1) t.T_lim]);
F = 'PC7_riscos';  poe('C30:E32',R.E.matriz);  e = R.E.risco;  poe('F5:G18',[e.valor e.limiar]); poe('H5:J18',[e.prob e.sev e.rel]);
F = 'PC7_limites';  e = R.E.lim;  v = [num2cell(e.efeito) num2cell(e.limiar)];  v(isnan([e.efeito e.limiar])) = {'Não quantificado'};
q = e.sentido == "Conservador";  v(q,2) = {'Não aplicável'};  poe('E5:F26',[e.sentido e.ambito]); poe('H5:I26',v); poe('J5:J26',e.rel);

F = 'Gráficos';
g = U.reta;  poe('V52',g.P_nosso); poe('W52',g.m_nosso); poe('V57:V61',[g.coef g.R2 g.m_reta g.dif]');
x = mat5(R.B.Bii.c);  y = mat5(R.B.Bi.c);  poe('U114:X120',[R.B.TIT' x(:,2:3) y(:,2)]);

    function poe(gama, x)
        % Escreve uma matriz numa gama de células, como 'B73:H77'
        p = split(string(gama), ':');  [l1, c1] = posicao(p(1));
        if isscalar(p), l2 = l1; c2 = c1; else, [l2, c2] = posicao(p(2)); end
        assert(isequal(size(x), [l2-l1+1, c2-c1+1]), 'a1_mapa: %s!%s não tem o tamanho dos dados', F, gama);
        for ii = 1:size(x,1)
            for jj = 1:size(x,2)
                y = x(ii,jj);  if iscell(y), y = y{1}; end
                if isstring(y), y = char(y); end
                mapa(sprintf('%s!%s%d', F, letra(c1+jj-1), l1+ii-1)) = y;
            end
        end
    end
end

function X = trocos(s), X = [s.h' s.rho' s.V' s.CL' s.P' s.t' s.E']; end
function y = traco(x)                                           % NaN -> "-", como no Excel
y = num2cell(x);  y(isnan(x)) = {'-'};
end
function [l, c] = posicao(ref)
r = char(ref);  k = r >= 'A' & r <= 'Z';  l = str2double(r(~k));  c = 0;
for x = r(k), c = 26*c + (x - 'A' + 1); end
end
function s = letra(c)
s = char('A' + mod(c-1,26));  if c > 26, s = ['A' s]; end
end
