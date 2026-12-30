# Gera os anexos B a I do relatório a partir de A1_Projeto.xlsx. Uso, nesta pasta: python gerar_anexos.py
import openpyxl,re,sys,os
AQUI=os.path.dirname(os.path.abspath(__file__))
XLS=sys.argv[1] if len(sys.argv)>1 else os.path.join(AQUI,'..','..','A1_Projeto.xlsx')
OUT=sys.argv[2] if len(sys.argv)>2 else os.path.join(AQUI,'anexos')
W=openpyxl.load_workbook(XLS,data_only=True)
A,B,C,D,E,F,G='1. Missão e potência','2. Arquiteturas','3. Arrefecimento da pá','4. Ciclo do motor','5. Integração','6. Incerteza','7. Decisão'
def v(s,c): return W[s][c].value
def n(x,d=0,f=1.0):
    if x is None: return '--'
    if isinstance(x,str): return T(x)
    t=f'{x*f:.{d}f}'
    if float(t)==0: t=t.lstrip('-')
    t=t.replace('.',',')
    return '$-$'+t[1:] if t.startswith('-') else t
SUB={'₀':'0','₁':'1','₂':'2','₃':'3','₄':'4'}
def T(s):
    if s is None: return ''
    s=str(s).strip()
    for a,b in (('ηpr','eficiência da hélice'),(' (Q_R)',''),('PCI do SAF','PCI da SAF'),('SAF a 100 % não aprovado','SAF a 100 % não aprovada'),('custo do SAF','custo da SAF'),('carbónica do SAF','carbónica da SAF'),('Fração de SAF permitida','Fração de SAF permitida'),('P_inst ≥ potência mínima, por dimensionamento','Potência instalada acima da exigida')): s=s.replace(a,b)
    s=re.sub(r'^k (?=[\d(])','$k$ ',s); s=s[0].upper()+s[1:] if s.startswith('eficiência') else s
    s=re.sub(r'\[(\d+)\]',lambda m:'@@'+m.group(1)+'@@',s)
    for a,b in (('\\',''),('&','\\&'),('%','\\%'),('#','\\#'),('C_L,máx','$C_{L,\\text{máx}}$'),('C_D0','$C_{D0}$'),('C_L','$C_L$'),('C_D','$C_D$'),('_','\\_')):
        if a=='_': s=re.sub(r'(\$[^$]*\$)|_',lambda m:m.group(1) or '\\_',s)
        else: s=s.replace(a,b)
    s=re.sub('CO₂e',r'\\COd{}e',s); s=s.replace('LH₂',r'\LHd{}').replace('CO₂',r'\COd{}').replace('H₂',r'\Hd{}').replace('m³',r'\mc{}')
    s=re.sub('[₀₁₂₃₄]',lambda m:r'\textsubscript{'+SUB[m.group(0)]+'}',s)
    for a,b in (('−','$-$'),('≤','$\\leq$'),('≥','$\\geq$'),('×','$\\times$'),('±','$\\pm$'),('·','$\\cdot$'),('°',r'\textdegree{}'),('²',r'\textsuperscript{2}'),('³',r'\textsuperscript{3}'),('µ',r'$\mu$'),('η',r'$\eta$'),('ζ',r'$\zeta$'),('φ',r'$\varphi$'),('Δ',r'$\Delta$'),('ρ',r'$\rho$'),('γ',r'$\gamma$'),('…','...')): s=s.replace(a,b)
    s=re.sub(r'(\d) (\\%|kg|kW|K|km|min|mm|g/kWh|m\b)',r'\1~\2',s)
    return re.sub('@@(\\d+)@@',r'~\\cite{p\1}',s).replace(' ~\\cite','~\\cite')
def tab(cap,lab,cols,head,rows,size='footnotesize',mid=()):
    assert all(len(r)==len(head) for r in rows),(lab,[len(r) for r in rows],len(head))
    k=len(head); w=sum(cols); esp=2*(k-1)/k
    spec='@{}'+''.join(r'L{\dimexpr %.4f\linewidth-%.4f\tabcolsep}'%(c/w,esp) for c in cols)+'@{}'
    h=' & '.join(r'\textbf{'+x+'}' for x in head)+r' \\'
    body=[]
    for i,r in enumerate(rows):
        if i in mid: body.append(r'\midrule')
        body.append(' & '.join(r)+r' \\')
    return (r'{\\%s'%size).replace('\\\\','\\')+'\n'+r'\begin{longtable}{'+spec+'}\n'+r'\caption{'+cap+r'}\label{'+lab+'}\\\\\n\\toprule\n'+h+'\n\\midrule\n\\endfirsthead\n\\toprule\n'+h+'\n\\midrule\n\\endhead\n\\bottomrule\n\\endlastfoot\n'+'\n'.join(body)+'\n\\end{longtable}}\n'
def grava(nome,t):
    open(os.path.join(OUT,nome),'w',encoding='utf8',newline='\n').write('% Gerado a partir de A1_Projeto.xlsx (gerar_anexos.py). Não editar os números à mão.\n'+t)

# ---------- B. dados
X=[]
def L(nome,s,c,d,u,tipo,fonte,f=1.0): X.append([nome,n(v(s,c),d,f),u,tipo,fonte])
L('Alcance',A,'B4',0,'km','Requisito','Anexo A1'); L('Altitude de cruzeiro',A,'B5',0,'m','Requisito','Anexo A1'); L('Mach de cruzeiro',A,'B6',2,'--','Requisito','Anexo A1')
L('Carga útil',A,'B7',0,'kg','Requisito','Anexo A1'); L('Massa da aeronave, sem propulsão nem energia',A,'B8',0,'kg','Requisito','Anexo A1'); L('MTOM',A,'B9',0,'kg','Requisito','Anexo A1')
L('Reserva',A,'B13',0,'min','Requisito','Anexo A1'); L('Volume máximo de armazenamento',A,'B14',0,r'\mc{}','Requisito','Anexo A1')
m1=len(X)
L('Área alar',A,'B10',0,r'm\textsuperscript{2}','Dado','Anexo A1'); L('$C_{D0}$',A,'B11',3,'--','Dado',r'Anexo A1; \cite{p72}'); L('$k$',A,'B12',3,'--','Dado',r'Anexo A1; \cite{p16,p72}')
L('Eficiência da hélice em cruzeiro',A,'B21',2,'--','Dado','Anexo A1; \\cite{p1,p2}'); L('Potência instalada por massa',A,'B63',3,'kW/kg','Referência',r'Beechcraft 1900D~\cite{p3}')
L('Sustentação máxima na descolagem',A,'B82',1,'--','Referência',r'Centro da gama~\cite{p6,p16}'); L('Eficiência da hélice na descolagem',A,'B83',2,'--','Referência',r'\cite{p1}')
m2=len(X)
X.append(['Massa específica do motor',n(v(F,'C112'),3),'kg/kW','Referência',r'PT6A-67D~\cite{p9}']); L('Fator de instalação',B,'B10',2,'--','Referência',r'\cite{p15}')
X.append(['Consumo em cruzeiro',n(v(F,'D112'),1),'g/kWh','Referência',r'PT6A-67D~\cite{p3}']); L('PCI da SAF',B,'B11',0,'MJ/kg','Dado',r'Anexo A1; \cite{p17}'); L('Massa volúmica da SAF',B,'B12',0,r'kg/\mc{}','Referência',r'\cite{p17,p18}')
L(r'PCI do \Hd{}',B,'B13',0,'MJ/kg','Dado',r'Anexo A1; \cite{p19}'); L(r'Massa volúmica do \LHd{}, a 2,35~bar',B,'B14',1,r'kg/\mc{}','Referência',r'\cite{p39}')
L(r'Índice gravimétrico do tanque de \LHd{}',B,'B15',2,'--','Hipótese 2040',r'Anexo A1; \cite{p5,p19,p20}'); L(r'Isolamento do tanque de \LHd{}',B,'B101',0,'mm','Decisão',r'Ficha D-05'); 
m3=len(X)
L('Bateria: energia específica',B,'B19',0,'Wh/kg','Hipótese 2040',r'Anexo A1; \cite{p1,p2}'); L('Bateria: descarga máxima',B,'B21',0,'1/h','Referência',r'\cite{p22}'); L('Motor elétrico',B,'B23',0,'kW/kg','Hipótese 2040',r'Anexo A1; \cite{p2,p21}'); L('Eletrónica de potência',B,'B24',0,'kW/kg','Hipótese 2040',r'Anexo A1; \cite{p2}'); X.append(['Assistência elétrica da híbrida',n(v(B,'B25'),0,100),r'\%','Referência',r'\cite{p23}'])
m4=len(X)
L('TIT',C,'B5',0,'K','Decisão','Ficha D-07'); L('OPR',C,'B6',0,'--','Decisão','Ficha D-07'); L('Eficiência politrópica do compressor',D,'B7',2,'--','Referência',r'\cite{p41}'); L('Eficiência politrópica da turbina',D,'B8',2,'--','Dado',r'Anexo A1; \cite{p5,p68}'); L('Perda de pressão no combustor',D,'B9',0,r'\%','Dado',r'Anexo A1; \cite{p69,p70}')
L('Limite de temperatura do metal da pá',C,'B12',0,'K','Referência',r'\cite{p42,p5}'); X.append(['Ar de arrefecimento, em fração do gás',n(v(C,'B13'),1,100),r'\%','Decisão','Ficha D-06']); L('Espessura do revestimento cerâmico',C,'B16',2,'mm','Referência',r'\cite{p48}',1000)
t=r'''\section{Dados de entrada}\label{an:dados}
O quadro~\ref{tab:dados} reúne os dados que definem os resultados. A lista completa, com a gama e a fonte de cada dado, está nas folhas PC1 a PC7 de \texttt{A1\_Projeto.xlsx}. As fichas D-01 a D-14 são as do caderno de decisão. Nos dados do Anexo~A1, as referências são as fontes com que o valor foi comparado.
'''+tab('Dados de entrada principais.','tab:dados',[.40,.10,.10,.15,.25],['Dado','Valor','Unidade','Tipo','Fonte'],X,mid=(m1,m2,m3,m4))
grava('B_dados.tex',t)

# ---------- C. ciclo
q=lambda r,d,f=1.0:[n(v(D,f'Q{r}'),d,f),n(v(D,f'R{r}'),d,f)]
R=[]
def P(nome,eq,r,d,u,ref,f=1.0): R.append([nome,'$'+eq+'$' if eq else '--']+q(r,d,f)+[u,ref])
e=lambda k:r'\cite{p67}, '+k
P('Temperatura ambiente','T_a',7,1,'K','ISA'); P('Pressão ambiente','p_a',8,1,'kPa','ISA',1e-3)
P('Admissão: temperatura',r'T_{02}=T_a\left(1+\frac{\gamma_c-1}{2}M^2\right)',13,1,'K',e('6.93')); P('Admissão: pressão',r'P_{02}=p_a\left(1+\eta_d\frac{\gamma_c-1}{2}M^2\right)^{\frac{\gamma_c}{\gamma_c-1}}',14,1,'kPa',e('6.92'),1e-3)
P('Compressor: temperatura',r'T_{03}=T_{02}\,\text{OPR}^{\frac{\gamma_c-1}{\gamma_c\eta_{pc}}}',16,1,'K',e('6.95')); P('Compressor: trabalho',r'\Delta h_c=C_{pc}(T_{03}-T_{02})',18,1,'kJ/kg',e('6.4.3.1'))
P('Combustor: pressão',r'P_{04}=(1-\Delta P)\,P_{03}',21,0,'kPa','Anexo A1',1e-3); P('Ar sangrado para a pá',r'b=\zeta\frac{1+f}{1+\zeta}',23,4,'--',e('5.56'))
P('Combustível por kg de ar',r'f=(1-b)\frac{C_{pcc}T_{04}-C_{pc}T_{03}}{\eta_b PCI-C_{pcc}T_{04}}',22,4,'--',e('6.96')); P('Entalpia disponível',r'\Delta h=C_{pt}T_{04}\left[1-\left(\frac{p_a}{P_{04}}\right)^{\frac{\gamma_h-1}{\gamma_h}}\right]',26,1,'kJ/kg',e('6.97'))
P('Parte da turbina',r'\alpha=1-\frac{U^2}{2\Delta h}\frac{\eta_n}{(\eta_p\eta_{gb}\eta_{mt}\eta_t)^2}',28,3,'--',e('6.101')); P('Turbina: temperatura de saída',r'T_{05}=T_{04}-\frac{\eta_t\alpha\Delta h}{C_{pt}}',30,1,'K',e('6.4.3.1'))
P('Trabalho no veio da hélice',r'w=\eta_{gb}\left[\eta_{mt}(1+f-b)\eta_t\alpha\Delta h-\Delta h_c\right]',33,1,'kJ/kg',e('6.4.3.1')); P('Trabalho equivalente',r'w_e=w+\frac{\left[(1+f-b)U_e-U\right]U}{\eta_p}',36,1,'kJ/kg',e('6.110'))
P('Consumo específico',r'ESFC=f/w_e',37,1,'g/kWh',e('6.110')); P('Eficiência térmica',r'\eta_{th}=\frac{w}{f\,PCI}',38,3,'--',e('2.17'))
S=[]
for a,b in ((29,48),(30,49),(31,50),(32,51),(33,52),(34,53)): S.append([T(v(B,f'A{a}')),n(v(B,f'B{a}'),0),n(v(B,f'C{a}'),1,60),n(v(B,f'D{a}'),1,1000),n(v(B,f'E{a}'),0),n(v(D,f'R{b}'),1),n(v(D,f'S{b}'),0)])
S.append([r'\textbf{Total}','',n(v(B,'C35'),0,60),'',r'\textbf{'+n(v(B,'E35'),0)+'}','',n(v(D,'S54'),0)])
K=[]
for r in (192,193,194,195,196): K.append([T(v(D,f'N{r}')),n(v(D,f'O{r}'),0),'Ajuste' if r==192 else 'Teste',n(v(D,f'Q{r}'),1,100),n(v(D,f'R{r}'),1,100)])
t=r'''\section{Ciclo do motor: equações e resultados}\label{an:ciclo}
As equações são as de El-Sayed~\cite{p67} para um turbo-hélice de um só veio. Cada zona do motor usa o $c_p$ do ar da Tabela~A-17~\cite{p96} à sua temperatura.
A coluna Origem indica a referência e a equação ou secção. Estações: 2, entrada do compressor; 3, saída do compressor; 4, entrada da turbina; 5, saída da turbina. $U$ e $U_e$ são as velocidades de voo e de escape. As eficiências são: $\eta_d$, admissão; $\eta_b$, combustão; $\eta_t$, turbina; $\eta_n$, tubeira; $\eta_{mt}$, mecânica; $\eta_{gb}$, caixa redutora.
'''+'{\\renewcommand{\\arraystretch}{1.35}'+tab('Cálculo do ciclo, pela ordem do escoamento (TIT de 1450~K e OPR de 20).','tab:cicloeq',[.195,.355,.095,.13,.095,.13],['Grandeza','Equação','Cruzeiro','Descolagem','Unidade','Origem'],R)+'}\n'+tab('Combustível da missão com SAF: consumo adotado (PT6A-67D) e consumo do ciclo.','tab:segmentos',[.18,.14,.12,.16,.14,.14,.12],['Segmento','Potência (kW)','Tempo (min)','Adotado (g/kWh)','Massa (kg)','Ciclo (g/kWh)','Massa (kg)'],S,mid=(6,))+tab('Calibração do ciclo: desvio do consumo na descolagem face a cinco motores.','tab:calibracao',[.30,.18,.14,.19,.19],['Motor','Potência (kW)','Utilização',r'Sem calibração (\%)',r'Com calibração (\%)'],K)
grava('C_ciclo.tex',t)

# ---------- D. pá
Q=[[T(v(C,f'A{r}')),n(v(C,f'B{r}'),2),n(v(C,f'C{r}'),0,100),n(v(C,f'D{r}'),0)] for r in range(166,171)]
Q.append([r'\textbf{Total}',n(v(C,'B171'),2),'100',n(v(C,'D171'),0)])
Z=[]
for a,b in zip(range(94,101),range(103,110)): Z.append([n(v(C,f'A{a}'),0)]+[f"{n(v(C,c+str(b)),1)} ({n(v(C,c+str(a)),1,100)})" for c in 'BCDEF'])
i=2; Z[i][2]=r'\textbf{'+Z[i][2]+'}'
Y=[[T(v(C,f'A{r}')),n(v(C,f'E{r}'),0),T(v(C,f'F{r}'))] for r in (65,66,67,68,69,71,72,78,79,80,84)]
nomes=['Valores centrais','Gás aquece mais 25~\\%','Furos arrefecem menos 25~\\%','Gás mais quente a meio da pá (perfil de 0,10)','Os três juntos: caso adverso','Dia quente, 35~\\textdegree{}C','Dia quente e caso adverso','Menos ar (3,0~\\%)','Mais ar (6,0~\\%)','Revestimento perdido','Revestimento perdido e caso adverso']
for a,b in zip(Y,nomes): a[0]=b
t=r'''\section{Arrefecimento da pá}\label{an:pa}
A temperatura do metal resulta de um circuito de resistências em série, na descolagem. O varrimento usa, para cada par de TIT e OPR, o ar mínimo que mantém a pá em 1200~K no caso adverso.
'''+tab('Circuito térmico da pá com furos retos e revestimento, valores centrais.','tab:circuito',[.46,.24,.14,.16],['Camada, do gás para o ar',r'Resistência (10\textsuperscript{$-$4}~m\textsuperscript{2}K/W)',r'Parte (\%)','Queda (K)'],Q,mid=(5,))+tab('Temperatura do metal com um dado alterado de cada vez. Limite: 1200~K.','tab:sensPa',[.56,.24,.20],['Caso','Metal (K)','Resultado'],Y)+tab(r'Consumo em cruzeiro (g/kWh) e, entre parênteses, ar mínimo de arrefecimento (\% do gás). A negrito: ponto do projeto.','tab:varrimento',[.15,.17,.17,.17,.17,.17],['TIT (K)','OPR 15','OPR 20','OPR 25','OPR 30','OPR 35'],Z)
grava('D_pa.tex',t)

# ---------- E. integração
U=[[a,n(v(B,c),d,f),u] for a,c,d,u,f in ((r'Massa de \Hd{}','C43',0,'kg',1),('Volume líquido','B103',2,r'\mc{}',1),('Volume interno, com 97~\\% de enchimento','B104',2,r'\mc{}',1),('Diâmetro interno','B105',2,'m',1),('Comprimento da parte cilíndrica','B106',2,'m',1),('Diâmetro externo, com 100~mm de isolamento','B107',2,'m',1),(r'Volume externo','B108',2,r'\mc{}',1),('Massa do tanque','C46',0,'kg',1))]
V=[]
req={62:'R1.1',63:'R1.2',64:'R2.1',65:'R2.2',66:'R3.1',67:'R3.2',68:'R4.1',69:'R5.1',70:'R5.2'}
for r in range(62,71): V.append([req[r],T(re.sub(r'^R\d\.\d ','',v(E,f'A{r}'))),T(v(E,f'B{r}')).replace(' (≤50','(≤50'),T(v(E,f'C{r}')),{'R3.1':r'Secção~\ref{sec:resultados}','R3.2':r'Quadro~\ref{tab:tanque}','R4.1':r'Secção~\ref{sec:termica}','R5.1':r'Secção~\ref{sec:risco}','R5.2':'Comparação qualitativa, no Excel (PC7)'}.get(req[r]) or T(v(E,f'E{r}'))])
I=[]
for r in range(165,171): I.append([n(v(B,f'A{r}'),0),n(v(B,f'B{r}'),0),n(v(B,f'C{r}'),0),n(v(B,f'D{r}'),0),n(v(B,f'G{r}'),2),n(v(B,f'H{r}'),2)])
t=r'''\section{Integração das finalistas}\label{an:integracao}
'''+tab('Cumprimento dos requisitos pelas duas finalistas, no caso central.','tab:cumprimento',[.07,.27,.17,.17,.32],['ID','Requisito','SAF',r'\LHd{}','Como se demonstra'],V)+tab(r'Geometria do tanque de \LHd{}: cilindro com duas calotes hemisféricas.','tab:tanque',[.60,.20,.20],['Grandeza','Valor','Unidade'],U)+tab(r'Escolha do isolamento do tanque: mínimo da soma da espuma com o \Hd{} perdido em 10~h no solo.','tab:isolamento',[.17,.14,.17,.14,.19,.19],['Isolamento (mm)','Espuma (kg)',r'\Hd{} perdido (kg)','Soma (kg)',r'Volume, central (\mc{})',r'Volume, adverso (\mc{})'],I)
grava('E_integracao.tex',t)

# ---------- F. incerteza
M=[[T(v(F,f'A{r}')),n(v(F,f'B{r}'),2)] for r in range(244,250)]
O=[]
for r in list(range(53,61))+list(range(64,72)):
    if r==59: pass
    O.append([('SAF' if r<61 else r'\LHd{}') if r in(53,64) else '',T(v(F,f'A{r}')),n(v(F,f'B{r}'),0),n(v(F,f'C{r}'),0)])
for a in O: a[1]=a[1].replace('valor adotado','adotado')
J=[[T(v(F,f'A{r}')).replace('(conjunto)','').strip(),n(v(F,f'C{r}'),1,100),n(v(F,f'D{r}'),1,100)] for r in range(173,181)]
H=[]
for r,a,d,f in ((206,'Motor: massa específica, face ao PT6A-67D',2,1),(207,'Motor: consumo, face ao PT6A-67D',2,1),(208,r'Índice do tanque de \LHd{}, central',2,1),(209,r'Índice do tanque de \LHd{}, adverso',2,1),(210,'Bateria, central (Wh/kg)',0,1),(214,'SAF: folga no adverso (kg)',0,1),(216,r'\LHd{}: folga no adverso (kg)',0,1),(219,'Híbrida: folga no adverso (kg)',0,1),(269,'SAF: pontuação',3,1),(270,r'\LHd{}: pontuação',3,1),(271,'Híbrida: pontuação',3,1)):
    H.append([a]+[n(v(F,c+str(r)),d,f) for c in 'BCD'])
t=r'''\section{Sensibilidade e incerteza}\label{an:incerteza}
As folgas são medidas até ao limite com margem de projeto (8536~kg à descolagem).
'''+tab(r'Sensibilidade normalizada $S^*$ da massa de propulsão e energia da SAF, por diferenças centrais com passo de 1~\%.','tab:Sestrela',[.70,.30],['Dado','$S^*$'],M)+tab('Sensibilidade: variação da folga (kg) com um dado de cada vez.','tab:umdecada',[.10,.52,.19,.19],['Solução','Dado e intervalo','Desfavorável','Favorável'],O,mid=(8,))+tab(r'Incerteza: parte da variação da folga atribuída a cada dado (\%), nas combinações dos valores extremos: 64 na SAF e 128 no \LHd{}.','tab:fatorial',[.56,.22,.22],['Dado','SAF',r'\LHd{}'],J,mid=(7,))+tab('Resultado com o projeto, só com tecnologia atual e só com a prevista para 2040.','tab:horizonte',[.46,.18,.18,.18],['Grandeza','Projeto','Atual','2040'],H,mid=(5,8))
grava('F_incerteza.tex',t)

# ---------- G. decisão
def lin(r): return [T(v(G,f'A{r}')).replace(' (secção 9)','').replace(': adotado',' (adotado)')]+[n(v(G,c+str(r)),1,100) for c in 'BCDE']+[n(v(G,c+str(r)),3) for c in 'FGH']
N=[lin(r) for r in range(35,43)]; N2=[lin(r) for r in range(98,103)]
hd=['Caso','Massa','Energia','TRL',r'\COd{}','SAF',r'\LHd{}','Híbrida']; cw=[.33,.09,.10,.085,.085,.1,.1,.11]
N3=[[c,T('Não muda') if isinstance(v(G,f'C{r}'),str) else n(v(G,f'C{r}'),1,100),n(v(G,f'B{r}'),0,100),n(v(G,f'F{s}'),1,100)] for c,r,s in (('Massa',115,122),('Energia',116,123),('TRL',117,124),(r'\COd{}',118,125))]
t=r'''\section{Matriz de decisão: pesos e robustez}\label{an:pesos}
Colunas dos pesos em percentagem; colunas das soluções com a pontuação obtida.
'''+tab('Pontuação em oito cenários de pesos.','tab:cenpesos',cw,hd,N)+tab('Pontuação com cinco métodos de obter os pesos, a partir da mesma ordem de importância (exceto os pesos iguais).','tab:metpesos',cw,hd,N2)+tab(r'Peso de cada critério, peso a partir do qual o \LHd{} passa a ter a maior pontuação e influência na diferença entre a SAF e o \LHd{} (\%).','tab:limiar',[.28,.24,.24,.24],['Critério','Peso limiar','Peso adotado','Influência'],[[a[0],a[1],a[2],a[3]] for a in N3])
grava('G_decisao.tex',t)

# ---------- H. riscos
rs=W['7.1 Riscos']; Rr=[]
def val(x,u):
    if isinstance(x,(int,float)): return n(x,*u)
    return T(x)
U7={5:(2,1),6:(1,100),7:(0,100),8:(0,100),9:(3,1),10:(1,100),11:(1,1),12:(0,1),13:(0,1),14:(2,1),15:(3,1),16:(0,1),17:(1,1),18:(3,1)}
pc={6,7,8,10}
for r in range(5,19):
    g=T(rs[f'E{r}'].value).split(': C')[0]; x=n(rs[f'F{r}'].value,*U7[r]); y=n(rs[f'G{r}'].value,*U7[r])
    if r in pc: x+=r'~\%'; y+=r'~\%'
    Rr.append([r'\mbox{'+rs[f'A{r}'].value+'}',r'\textbf{'+T(rs[f'B{r}'].value)+'.} '+T(re.sub(r' ?\((PC\d|aula)[^)]*\)','',rs[f'C{r}'].value)),T(rs[f'D{r}'].value),f'{g}: {x}; limiar {y}',T(rs[f'H{r}'].value)+' / '+T(rs[f'I{r}'].value),T(re.split(r'\. (?=[A-Z])',rs[f'K{r}'].value)[0]),T(rs[f'L{r}'].value)])
t=r'''\section{Registo de riscos}\label{an:riscos}
Riscos da solução recomendada, por ordem de relevância. Cada um compara o valor publicado mais desfavorável com o limiar que o projeto admite. P/S: probabilidade e severidade, com as escalas da folha 7.1.
'''+tab('Registo de riscos.','tab:registo',[.05,.235,.185,.16,.085,.15,.135],['ID','Risco e causa','Consequência','Valor e limiar','P/S','Mitigação','Falta saber'],Rr,'scriptsize')
grava('H_riscos.tex',t)

# ---------- I. limitações
ls=W['7.2 Limitações']; Li=[]
for r in range(5,27):
    Li.append([r'\mbox{'+ls[f'A{r}'].value+'}',ls[f'B{r}'].value]+[T(re.sub(r' ?\(PC\d[^)]*\)','',str(ls[f'{c}{r}'].value))) for c in 'CEJKL'])
t=r'''\section{Limitações}\label{an:limitacoes}
Sentido otimista: o valor real é menos favorável do que o calculado. A dimensão de cada efeito está na folha 7.2.
'''+tab('Limitações do trabalho, por ordem de relevância.','tab:limitacoes',[.05,.06,.205,.135,.115,.25,.185],['ID','PC','Limitação','Sentido','Relevância','Consequência na seleção','Como a superar'],Li,'scriptsize')
grava('I_limitacoes.tex',t)
print('ok',len(X),len(R),len(Rr),len(Li))
