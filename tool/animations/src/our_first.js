// Ritmo, first batch: common gym exercises that the collection did not have.
import {V,rot,lerp,ease,clamp,X,Y,Z,R,SIDES,sg,sm,rep,T,TD,n3,mix,jp,body,dirs,feet,stand,hipFrom,legDir,grip,flatHand,arc,reach,overhead,dumb,abd,backPad,benchLegs,bySh} from './lib.js';
import {rod,box,M} from './gear.js';
const up=V(0,1,0),dn=V(0,-1,0),fw=V(0,0,1),bk=V(0,0,-1);
const SG=(g,a)=>V(g*a[0],a[1],a[2]);
const one=(b,i,s,r)=>{i['el'+s]=r.flex;i['ar'+s]=r.short;i['abd'+s]=abd(b,s,r);return r};
const two=(b,i,fn)=>{for(const s of SIDES)one(b,i,s,fn(s,sg(s)))};
const leg=(i,s,r)=>{i['knee'+s]=r.flex;i['lg'+s]=r.short;return r};
const square=(f,a)=>a.clone().addScaledVector(f,-a.dot(f)).normalize();

// ---------- triceps overhead ----------
const STOOL=[{o:V(0,.455,-.02),u:Z,n:up,len:.62,w:.30,legs:[-.34,.34]}];
export const seated_copa={name:'seated-dumbbell-triceps-extension',fedb:[],es:'Copa',en:'Seated dumbbell triceps extension',tempo:TD,duration:4,primary:['triceps'],secondary:[],gear:['dumbbell'],pads:STOOL,
  camera:{az:128,el:8,d:5.0,at:[0,.92,.02]},
  pose(b,t,P){const p=rep(t,this.tempo),i={};body(b,V(0,.545,-.02),2,{spine:-2,neck:4,headq:4,shrug:8,scap:-6});benchLegs(b,i,{z:.40,x:.19});const a=lerp(-6,112,p)*R,ws={};
    for(const s of SIDES){const g=sg(s),u=n3(g*.02,1,.06),E=reach(b,s,u).clone().addScaledVector(u,b.arm[s].a);ws[s]=E.clone().setX(0).addScaledVector(V(0,Math.cos(a),-Math.sin(a)),Math.sqrt(b.arm[s].b**2-(Math.abs(E.x)-.075)**2)*.995)}
    const W=ws.L.clone().add(ws.R).multiplyScalar(.5),k=lerp(.55,.12,p),d0=n3(0,k,-1),D=n3(0,1,k),C=W.addScaledVector(d0,.085).addScaledVector(D,.024);
    two(b,i,(s,g)=>flatHand(b,s,C.clone().setX(g*.038),SG(g,[-.55,d0.y,d0.z]),D,n3(g*.12,lerp(.3,1,p),1)));dumb(P.dumbbell,C.clone().addScaledVector(D,-.066),D);return{p,...i}}};
const onHip=(b,i,s)=>{const g=sg(s);one(b,i,s,flatHand(b,s,b.world('root',V(g*.175,1.02,.03)),n3(-g*.35,-.55,.75),V(-g,0,0),n3(g,0,-.55)))};
export const copa_one={name:'one-arm-dumbbell-triceps-extension',fedb:[],es:'Copa a una mano',en:'One-arm dumbbell triceps extension',only:'R',tempo:TD,duration:4,primary:['triceps'],secondary:[],gear:['dumbbell'],
  camera:{az:-122,el:7,d:5.6,at:[0,1.12,0]},
  pose(b,t,P){const p=rep(t,this.tempo),i={};stand(b,{info:i,t:{spine:-2,neck:3,headq:3,shrug:4,scap:0}});const a=lerp(-3,118,p)*R,s='R',g=-1,r=one(b,i,s,arc(b,s,n3(g*.10,1,.04),n3(-g*.10*p,Math.cos(a),-Math.sin(a)),X,V(0,Math.sin(a),Math.cos(a)),{pole:fw}));dumb(P.dumbbell,r.at,X);onHip(b,i,'L');return{p,...i}}};

// ---------- chest ----------
const IL=-52,IH=V(0,.53,0),INC=[{...backPad(IH,IL,.82,.03),legs:[.25]},{o:V(0,.445,.10),u:Z,n:up,len:.34,w:.28,legs:[-.1]}];
const flye=(b,i,P,p)=>{const a=lerp(8,93,p),e=24;two(b,i,(s,g)=>{const ua=a*R,fa=(a-e)*R,r=arc(b,s,V(g*Math.sin(ua),Math.cos(ua),lerp(.06,.14,p)),V(g*Math.sin(fa),Math.cos(fa),lerp(.06,.10,p)),Z,V(-g*Math.cos(fa),Math.sin(fa),0));dumb(P['dumbbell:'+s],r.at,Z);return r})};
export const incline_fly={name:'incline-dumbbell-fly',fedb:[],es:'Aperturas inclinadas',en:'Incline dumbbell fly',tempo:TD,duration:4,primary:['chest'],secondary:['frontdelt'],gear:['dumbbell:L','dumbbell:R'],pads:INC,camera:{az:40,el:10,d:5.0,at:[0,.82,-.10]},
  pose(b,t,P){const p=rep(t,this.tempo),i={};body(b,IH,IL,{spine:-2,neck:5,headq:5,scap:14,shrug:-4});benchLegs(b,i,{z:.42,x:.20});flye(b,i,P,p);return{p,...i}}};
const DL=-106,DH=V(0,.64,.12),DEC={pads:[{...backPad(DH,DL,1.12,-.20),legs:[-.34,.36]}],extra(){return[rod(V(-.21,.47,.70),V(.21,.47,.70),.045,M.pad),rod(V(0,.47,.70),V(0,.57,.34),.024,M.frame)]}};
const decline=(b,i)=>{body(b,DH,DL,{spine:-3,neck:3,headq:3,scap:14,shrug:-4});for(const s of SIDES){const g=sg(s);leg(i,s,legDir(b,s,n3(g*.10,.30,.95),n3(0,-1,.16),8,{pole:up}))}};
export const decline_bb={name:'decline-barbell-bench-press',fedb:[],es:'Press declinado con barra',en:'Decline barbell bench press',tempo:TD,duration:4,primary:['chest'],secondary:['triceps','frontdelt'],gear:['barbell'],...DEC,camera:{az:52,el:12,d:5.1,at:[0,.62,-.08]},
  pose(b,t,P){const p=rep(t,this.tempo),i={};decline(b,i);const low=b.world('spine01',V(0,1.27,.172)),S=jp(b,'upperarm01.L'),hi=V(0,overhead(b,'L',.29,S.z+.04),S.z+.04),bar=mix(hi,low,p);two(b,i,(s,g)=>grip(b,s,bar.clone().setX(g*.29),X,fw,n3(g*.85,-.45,.62)));P.barbell.position.copy(bar);return{p,...i}}};
export const decline_db={name:'decline-dumbbell-bench-press',fedb:[],es:'Press declinado con mancuernas',en:'Decline dumbbell bench press',tempo:TD,duration:4,primary:['chest'],secondary:['triceps','frontdelt'],gear:['dumbbell:L','dumbbell:R'],...DEC,camera:{az:50,el:13,d:4.9,at:[0,.62,-.08]},
  pose(b,t,P){const p=rep(t,this.tempo),i={};decline(b,i);two(b,i,(s,g)=>{const r=arc(b,s,mix(SG(g,[.06,1,.14]),SG(g,[.80,-.30,.52]),p),SG(g,[lerp(-.06,.04,p),1,.03]),X,fw);dumb(P['dumbbell:'+s],r.at,X);return r});return{p,...i}}};
export const decline_fly={name:'decline-dumbbell-fly',fedb:[],es:'Aperturas declinadas',en:'Decline dumbbell fly',tempo:TD,duration:4,primary:['chest'],secondary:['frontdelt'],gear:['dumbbell:L','dumbbell:R'],...DEC,camera:{az:38,el:14,d:5.0,at:[0,.62,-.10]},
  pose(b,t,P){const p=rep(t,this.tempo),i={};decline(b,i);flye(b,i,P,p);return{p,...i}}};

const R0=(r,m=M.frame)=>rod(V(),V(0,1,0),r,m);
const SEAT={o:V(0,.455,.10),u:Z,n:up,len:.42,w:.30,legs:[-.28,.13]},UP=[{...backPad(V(0,.545,0),-6,.76,.02),legs:false},SEAT];
export const pec_fly={name:'machine-pec-fly',fedb:[],es:'Mariposa',en:'Machine pec fly',tempo:T,duration:4,primary:['chest'],secondary:['frontdelt'],pads:UP,
  extra(){this.lv=[0,1].map(()=>({o:R0(.024),d:R0(.022),h:R0(.016,M.rub),a:R0(.03)}));const c=[];for(const x of[-.15,.15])c.push(box(.05,1.85,.08,M.frame,x,.925,-.80));for(let k=0;k<10;k++)c.push(box(.22,.045,.10,M.rub,0,.08+k*.05,-.80,.006));
    return[...this.lv.flatMap(l=>[l.o,l.d,l.h,l.a]),...c,box(.36,.06,.10,M.frame,0,1.82,-.80),box(.44,.04,.34,M.frame,0,.02,-.80),rod(V(0,1.78,-.80),V(0,1.78,-.10),.03,M.frame),rod(V(-.24,1.78,-.10),V(.24,1.78,-.10),.03,M.frame),rod(V(0,.90,-.76),V(0,.90,-.17),.024,M.frame)]},camera:{az:34,el:11,d:5.8,at:[0,.96,-.06]},
  pose(b,t){const p=rep(t,this.tempo),i={};body(b,V(0,.545,0),-6,{spine:-2,neck:4,headq:3,scap:lerp(14,-2,p),shrug:-5});benchLegs(b,i,{z:.44,x:.20});two(b,i,(s,g)=>{const a=lerp(92,14,p)*R,fa=a-lerp(16,26,p)*R,r=arc(b,s,V(g*Math.sin(a),-.10,Math.cos(a)),V(g*Math.sin(fa),-.02,Math.cos(fa)),up,V(-g*Math.cos(fa),0,Math.sin(fa)),{pole:SG(g,[1,-.4,-.3])});
      const l=this.lv[g>0?0:1],A=V(g*.21,1.74,-.10),H=r.at,O=V(H.x,1.74,H.z),e=O.clone().sub(A).normalize().multiplyScalar(.05);l.a.set(A.clone().add(V(0,-.05,0)),A.clone().add(V(0,.06,0)));l.o.set(A,O.clone().add(e));l.d.set(O.clone().add(e),H.clone().add(e).add(V(0,.09,0)));l.h.set(H.clone().add(V(0,.10,0)),H.clone().add(V(0,-.07,0)));return r});return{p,...i}}};

// ---------- cable crossovers: a0,a1 angle to the side; y0,y1 height of the direction of the arm ----------
const side=(t,k,z)=>{t.rotation.y=k*Math.PI/2;t.position.z=z;return V(k*t.pulley.z,t.pulley.y,z)};
const cross=(name,es,en,y,[y0,y1],pri,cam)=>({name,fedb:[],es,en,tempo:T,duration:4,primary:pri,secondary:pri.includes('frontdelt')?[]:['frontdelt'],gear:['handle:L','handle:R','tower:L','tower:R','cable:L','cable:R'],opts:{'tower:L':{z:1.45,y,reach:.22,h:2.15},'tower:R':{z:1.45,y,reach:.22,h:2.15}},camera:{az:26,el:8,d:7.3,at:[0,1.04,.05],...cam},
  pose(b,t,P){const p=rep(t,this.tempo),i={};stand(b,{lean:7,info:i,y:.955,t:{spine:-2,neck:-2,shrug:-5,scap:lerp(10,-8,p)}});two(b,i,(s,g)=>{const a=lerp(80,6,p)*R,fa=a-lerp(20,24,p)*R,h=lerp(y0,y1,p),f=n3(g*Math.sin(fa),h,Math.cos(fa)),r=arc(b,s,n3(g*Math.sin(a),h-.12,Math.cos(a)),f,square(f,up),square(f,V(-g*Math.cos(fa),0,Math.sin(fa))),{pole:SG(g,[1,-.2,-.5])});dumb(P['handle:'+s],r.at,square(f,up));P['cable:'+s].set(r.at,side(P['tower:'+s],g,-.12));return r});return{p,...i}}});
export const cable_fly=cross('cable-fly','Cruce de poleas','Cable crossover',1.42,[.02,-.12],['chest']);
export const cable_fly_high=cross('high-cable-fly','Cruce de polea alta','High-to-low cable fly',2.02,[.42,-.95],['chest']);
export const cable_fly_low=cross('low-cable-fly','Cruce de polea baja','Low-to-high cable fly',.22,[-1.05,.10],['chest','frontdelt']);

// ---------- rear delts ----------
export const bent_rear={name:'bent-over-dumbbell-rear-delt-raise',fedb:[],es:'Pájaros',en:'Bent-over rear delt raise',tempo:T,duration:4,primary:['reardelt'],secondary:['traps'],gear:['dumbbell:L','dumbbell:R'],camera:{az:38,el:12,d:4.9,at:[0,.80,.08]},
  pose(b,t,P){const p=rep(t,this.tempo),i={};body(b,hipFrom(b,{shin:9,knee:34}),64,{spine:-3,neck:-9,headq:-9,shrug:-4,scap:lerp(-6,16,p)});feet(b,{ax:.135,z:-.03,yaw:8,info:i});const a=lerp(6,84,p),e=18;two(b,i,(s,g)=>{const ua=(a+e*.4)*R,fa=(a-e*.6)*R,r=arc(b,s,V(g*Math.sin(ua),-Math.cos(ua),lerp(0,.12,p)),V(g*Math.sin(fa),-Math.cos(fa),lerp(.02,.16,p)),Z,V(-g*Math.cos(fa),-Math.sin(fa),0),{pole:SG(g,[1,0,-.5])});dumb(P['dumbbell:'+s],r.at,Z);return r});return{p,...i}}};

// ---------- core ----------
const HB=2.40;
export const knee_raise={name:'hanging-knee-raise',fedb:[],es:'Rodillas colgado',en:'Hanging knee raise',tempo:T,duration:4,primary:['abs'],secondary:['hipflexors','obliques'],gear:['pullup_bar'],opts:{pullup_bar:{y:HB}},camera:{az:58,el:2,d:6.7,at:[0,1.28,.10]},
  pose(b,t){const p=rep(t,this.tempo),i={},A=b.arm.L,x=.24,r=(A.a+A.b)*.996+A.grip.clone().sub(A.W).dot(A.hd),o={spine:lerp(0,22,p),neck:lerp(2,4,p),headq:lerp(-2,3,p),shrug:4,scap:2},l=lerp(0,-16,p);body(b,V(),l,o);const S=reach(b,'L',V(.07,1,.02)),z=lerp(0,-.05,p);bySh(b,HB-Math.sqrt(r*r-(x-S.x)**2-z*z),z,l,n3(.07,1,.05),o);two(b,i,(s,g)=>grip(b,s,V(g*x,HB,0),X,fw,n3(g*.6,-.3,-.5)));
    const a=lerp(4,104,p)*R,c=a-lerp(8,100,p)*R;for(const s of SIDES){const g=sg(s);leg(i,s,legDir(b,s,V(-g*.02,-Math.cos(a),Math.sin(a)),V(-g*.02,-Math.cos(c),Math.sin(c)),lerp(30,14,p),{pole:V(0,Math.sin(a),Math.cos(a))}))}return{p,...i}}};
export const situp={name:'sit-up',fedb:[],es:'Abdominales',en:'Sit-up',tempo:[1.4,.3,1.7,.4],duration:3.8,primary:['abs'],secondary:['hipflexors','obliques'],gear:['mat'],camera:{az:66,el:11,d:5.0,at:[0,.36,.04]},
  pose(b,t){b.floor=.012;const p=rep(t,this.tempo),i={};body(b,V(0,lerp(.098,.112,p),0),lerp(-90,-28,sm(.12,1,p)),{spine:lerp(0,30,sm(0,.6,p)),upper:lerp(0,14,sm(0,.35,p)),neck:lerp(5,10,p),headq:lerp(5,6,p),scap:6});for(const s of SIDES){const g=sg(s),r=b.solveLeg(s,V(g*.13,b.leg.L.A.y+.012,.50),rot(Y,g*5),n3(g*.05,1,.4));b.toes(s);leg(i,s,r)}
    const q=b.q[b.ix.head],U=up.clone().applyQuaternion(q),F=fw.clone().applyQuaternion(q);two(b,i,(s,g)=>flatHand(b,s,b.world('head',V(g*.092,1.665,-.015)),U.clone().multiplyScalar(.75).addScaledVector(F,-.45).addScaledVector(X,-g*.12),V(-g,0,0),n3(g,-.1,.1).addScaledVector(U,-.1)));return{p,...i}}};
export const bird_dog={name:'bird-dog',fedb:[],es:'Bird dog',en:'Bird dog',duration:8.4,primary:['abs','lowerback'],secondary:['glutes','frontdelt'],gear:['mat'],camera:{az:72,el:12,d:5.5,at:[0,.42,.02]},
  pose(b,t){b.floor=.012;const E=[1.7,.6,1.6,.3],k={R:t<4.2?rep(t,E):0,L:t>=4.2?rep(t-4.2,E):0},i={};body(b,V(0,.50,-.28),82,{spine:-2,neck:-7,headq:-5,scap:2,shrug:0});
    for(const s of SIDES){const g=sg(s),a=lerp(3,90.5,k[s])*R;leg(i,s,legDir(b,s,V(g*.02,-Math.cos(a),-Math.sin(a)),n3(0,lerp(.02,.09,k[s]),-1),lerp(60,14,k[s]),{pole:mix(fw,dn,k[s])}))}
    two(b,i,(s,g)=>{const p=k[s=='L'?'R':'L'],S0=jp(b,'upperarm01.'+s),lo=V(g*.17,.026,S0.z+.02),q=lerp(2,97,p)*R,d=n3(g*.05*p,-Math.cos(q),Math.sin(q)),S=reach(b,s,d),at=mix(lo,S.clone().addScaledVector(d,lerp(lo.distanceTo(S),.625,sm(0,.9,p))),sm(0,.7,p));return flatHand(b,s,at,mix(fw,d,p).normalize(),dn,mix(bk,V(g*.6,-1,0),p))});return{p:Math.max(k.L,k.R),...i}}};

// ---------- forearms ----------
export const wrist_curl={name:'barbell-wrist-curl',fedb:[],es:'Curl de muñeca con barra',en:'Barbell wrist curl',tempo:[1.0,.35,1.3,.35],duration:3,primary:['forearm'],secondary:[],gear:['bar_small'],pads:STOOL,camera:{az:52,el:14,d:4.4,at:[0,.62,.20]},
  pose(b,t,P){const p=rep(t,this.tempo),i={};body(b,V(0,.545,-.02),36,{spine:8,neck:-6,headq:-4,shrug:-3,scap:-8});benchLegs(b,i,{z:.36,x:.15,yaw:4});const a=lerp(-48,42,p)*R,d=V(0,Math.sin(a),Math.cos(a)),n=V(0,Math.cos(a),-Math.sin(a)),at=V();two(b,i,(s,g)=>{const A=b.arm[s],W=V(g*.145,.655,.46),hq=b.handQ(s,d,n),T0=W.clone().add(A.grip.clone().sub(A.W).applyQuaternion(hq));b.girdle(s,W.clone().sub(jp(b,'shoulder01.'+s)));const r=b.solveArm(s,T0,hq,n3(g*.35,-1,-.5));at.addScaledVector(T0,.5);return r});P.bar_small.position.copy(at).setX(0);return{p,...i}}};
