// Arms: biceps, triceps, forearms.
import {mk,W,A,D,N,RESTS,HOLD,V,n3,mix,lerp,sm,rep,jp,hang,reach,arc,grip,flatHand,sg,SIDES,arm,alen,bell,dumb,rod,box,M,R0,X,Y,Z,R,T,TD,up,dn,fw,bk,G,BH,SG,rot,v,sq,dirs,benchLegs,body} from './kit.js';
import {B,L,K} from './bases.js';
const S=B.stand,foot=(b,s)=>V(sg(s)*.13,.025,.06);
const db=W.d2,d1=W.d1,k2=W.k2,small=W.bar('bar_small');
// ---------- curls ----------
mk('seated-dumbbell-curl',{base:B.stool(),arms:A(D.curl(),db)});
mk('kettlebell-curl',{base:S(),arms:A(D.curl(),k2)});
mk('alternating-hammer-curl',{base:S(),alt:1,arms:A(D.curl('neu'),db),load:db,az:40});
mk('dumbbell-hammer-curl',{base:S(),arms:A(D.curl('neu'),db),az:42});
mk('dumbbell-standing-single-arm-curl',{base:S(),only:'R',arms:A(D.curl(),d1,{only:'R'}),az:-34});
mk('dumbbell-standing-single-arm-hammer-curl',{base:S(),only:'R',arms:A(D.curl('neu'),d1,{only:'R'}),az:-46});
mk('cross-body-hammer-curl',{base:S(),alt:1,arms:A(D.curl('neu',{x:[.05,-.62],a:[14,118]}),db),az:26});
mk('dumbbell-incline-hammer-curl',{base:B.inc(-38),arms:A(D.curl('neu',{y:0,a:[4,128],out:.06}),db),az:48});
mk('dumbbell-preacher-curl',{base:B.preacher(),arms:A(D.preach(),db)});
mk('dumbbell-hammer-preacher-curl',{base:B.preacher(),arms:A(D.preach('neu'),db)});
mk('dumbbell-single-arm-incline-bench-preacher-curl',{base:B.preacher(),only:'R',arms:A(D.preach(),d1,{only:'R',rest:'thigh'}),az:-50});
mk('ez-bar-reverse-preacher-curl',{base:B.preacher(),arms:A(D.preach('pro'),W.ez)});
mk('hercules-preacher',{base:B.preacher(),arms:A(D.preach(),W.cbar('short_bar',{y:.25,z:1.25}))});
mk('spider-curl',{base:B.prone(),arms:A(D.curl('sup',{x:0,y:.05,a:[6,122],out:0}),db),az:130});
mk('prone-incline-curl',{base:B.prone(),arms:A(D.curl('neu',{x:0,y:.05,a:[6,120],out:0}),db),az:130});
mk('band-curl',{base:S(),arms:A(D.curl(),W.band(foot))});
mk('backpack-curls',{base:S(),arms:A(D.curl('neu',{x:[-.12,-.12],a:[20,118],out:-.10}),W.bag())});
mk('kettlebell-goblet-curl',{base:S(),arms:A(D.curl('neu',{x:[-.22,-.22],a:[16,122],out:-.10}),W.one('kettlebell'))});
mk('barbell-drag-curl',{base:S({lean:-2}),arms:A(D.drag(),small),az:62});
mk('wide-grip-barbell-curl',{base:S(),arms:A(D.curl('sup',{x:[.28,.18],out:.20}),small)});
mk('close-grip-barbell-curl',{base:S(),arms:A(D.curl('sup',{x:[-.20,-.22],out:-.02}),small)});
mk('curl-21s',{base:S(),dur:9,cyc(t){const e=[[0,.5,0,1.2],[1.2,0,.5,1.2]];const k=[0,.5,0,.5,1,.5,1,0],n=t/9*7,i=Math.min(6,Math.floor(n)),f=n-i;return lerp(k[i],k[i+1],f*f*(3-2*f))},arms:A(D.curl(),small)});
mk('bayesian-curl',{base:B.split({lean:6}),only:'R',arms:A(D.curl('sup',{y:[-.42,-.10],a:[-6,122]}),W.cable({y:.25,z:-1.3,x:-.2,reach:.04,only:'R'}),{only:'R'}),az:-62});
mk('cable-bar-reverse-grip-curl',{base:S(),arms:A(D.curl('pro'),W.cbar('short_bar',{y:.2,z:1.1})),az:48});
mk('high-cable-curl',{base:S(),arms:A((g,p)=>{const k=lerp(4,128,p)*R;return{u:V(g,.02,.06),f:V(g*Math.cos(k),Math.sin(k),.06),ax:V(-g*Math.sin(k)*0,0,1),palm:V(-g*Math.sin(k),Math.cos(k),0),pole:dn}},W.sides({y:1.75,k:1,x:1.6})),az:16});
mk('lying-cable-curl',{base:B.floor({legs:'long'}),arms:A((g,p)=>{const k=lerp(6,120,p)*R,f=V(0,Math.sin(k),Math.cos(k));return{u:V(g*.05,.02,1),f,ax:X,palm:V(0,Math.cos(k),-Math.sin(k)),pole:dn}},W.cbar('short_bar',{y:.2,z:1.75,reach:.1,h:1.6})),az:66});
mk('zottman-curl',{base:S(),dur:4.8,cyc(t){return rep(t,[1.4,.8,1.8,.8])},arms:A((g,p,b,s,i)=>{const t=i.u*4.8,w=sm(1.45,2.1,t)*(1-sm(4.1,4.7,t)),k=lerp(14,128,p)*R,f=V(g*.03,-Math.cos(k),Math.sin(k)),su=V(0,Math.sin(k),Math.cos(k)),q=lerp(0,180,w)*R,n=su.clone().multiplyScalar(Math.cos(q)).addScaledVector(V(-g,0,0),Math.sin(q));return{u:V(g*.02,-1,.13),f,ax:n.clone().cross(f).multiplyScalar(g*1),palm:n,pole:bk}},db)});
const twoUnder=(fn,off)=>A((g,p,b,s)=>{const q=fn(p,b),D_=q.n;return{flat:q.c.clone().setX(g*.040).addScaledVector(D_,-.012),dir:n3(-g*.55,0,0).addScaledVector(q.d,.83),palm:D_,pole:q.e||n3(g*.3,-.4,-1)}},{gear:['dumbbell'],end(P,a,b,i,S_,p){const q=fn(p,b);dumb(P.dumbbell,q.c.clone().addScaledVector(q.n,off),q.n)}});
mk('waiter-curl',{base:S(),arms:twoUnder((p,b)=>{const S0=jp(b,'upperarm01.L').setX(0),k=lerp(28,122,p)*R,E=S0.add(V(0,-.262,.05)),f=V(0,-Math.cos(k),Math.sin(k));return{c:E.addScaledVector(f,.315),d:f,n:V(0,1,0)}},.0-.066)});
mk('towel-isometric-curls',{base:B.stool({lean:6}),...HOLD,arms:A((g,p,b)=>({at:V(g*.10,.86+.008*p,.40),ax:X,palm:up,pole:n3(g*.3,-1,-.4)}),{extra(){return[this.t1=R0(.012,M.mat),this.t2=R0(.012,M.mat)]},end(P,a,b,i,S_){S_.t1.set(a.at.L,V(.12,.03,.52));S_.t2.set(a.at.R,V(.12,.03,.48))}})});

// ---------- triceps ----------
const FL=B.flat();
mk('barbell-standing-copa',{base:S({t:{shrug:7,scap:-4}}),tempo:TD,arms:A(D.skull('pro',{a:[2,116],lean:.06,x:.10}),small),az:112});
function twoUnderUp(b,p,i,P){const a=lerp(-6,112,p)*R,ws={};for(const s of SIDES){const g=sg(s),u=n3(g*.02,1,.06),E=reach(b,s,u).clone().addScaledVector(u,b.arm[s].a);ws[s]=E.clone().setX(0).addScaledVector(V(0,Math.cos(a),-Math.sin(a)),Math.sqrt(b.arm[s].b**2-(Math.abs(E.x)-.075)**2)*.995)}
  const W_=ws.L.clone().add(ws.R).multiplyScalar(.5),k=lerp(.55,.12,p),d0=n3(0,k,-1),D_=n3(0,1,k),C=W_.addScaledVector(d0,.085).addScaledVector(D_,.024);for(const s of SIDES){const g=sg(s);arm(b,i,s,flatHand(b,s,C.clone().setX(g*.038),SG(g,[-.55,d0.y,d0.z]),D_,n3(g*.12,lerp(.3,1,p),1)))}dumb(P.dumbbell,C.clone().addScaledVector(D_,-.066),D_)}
mk('standing-dumbbell-copa',{base:S({t:{shrug:8,scap:-6}}),tempo:TD,gear:['dumbbell'],arms:twoUnderUp,az:118});
mk('dumbbell-skullcrusher',{base:FL,tempo:TD,arms:A(D.skull('neu'),db),az:52});
mk('barbell-skullcrusher',{base:FL,tempo:TD,arms:A(D.skull('pro',{x:.03}),small),az:52});
mk('dumbbell-decline-skullcrusher',{base:B.dec(),tempo:TD,arms:A(D.skull('neu'),db),az:52});
mk('rolling-triceps-extension',{base:FL,tempo:TD,arms:A((g,p)=>{const k=lerp(0,128,sm(0,.75,p))*R,q=lerp(-.05,-.85,sm(.35,1,p)),f=V(0,Math.cos(k),-Math.sin(k));return{u:V(g*.12,1,q),f,ax:V(0,Math.sin(k),Math.cos(k)),palm:V(-g,0,0),pole:fw}},db),az:56});
mk('tate-press',{base:FL,tempo:TD,arms:A((g,p)=>{const f=n3(-g*lerp(.10,1,p),lerp(1,-.12,p),lerp(.02,.16,p)),n=sq(f,V(0,.0,1));return{u:V(g*lerp(.10,.85,p),lerp(1,.62,p),lerp(.02,.20,p)),f,ax:f.clone().cross(n),palm:n,pole:V(g,0,0)}},db),az:32});
mk('jm-press',{base:FL,tempo:TD,arms:A((g,p)=>{const k=lerp(5,92,p)*R;return{u:mix(V(g*.05,1,.02),V(g*.30,.30,.85),p),f:V(0,Math.cos(k),-Math.sin(k)*.9),ax:X,palm:V(0,Math.sin(k),Math.cos(k)),pole:fw}},W.bar()),az:54});
mk('band-tricep-kickbacks',{base:B.bent({lean:58}),arms:A(D.kick(),W.band((b,s)=>V(sg(s)*.13,.02,.10))),az:98});
mk('cable-tricep-kickback',{base:B.bent({lean:58}),only:'R',arms:A(D.kick(),W.cable({y:.45,z:1.35,x:-.2,only:'R'}),{only:'R',rest:'thigh'}),az:-82});
const PD=(gr,l,o={})=>({base:S({lean:9,y:.95,t:{shrug:-6,scap:2,neck:-3}}),arms:A(D.pushdown(gr,o.d),l,o.a),az:o.az??66,...o.x});
mk('machine-cable-v-bar-push-downs',PD('neu',W.cbar('v_handle',{y:2.02,z:.92,reach:.45}),{d:{x:[-.18,-.18]}}));
mk('reverse-grip-tricep-pushdown',PD('sup',W.cbar('short_bar',{y:2.02,z:.92,reach:.45})));
mk('cable-single-arm-rope-pushdown',PD('neu',W.cable({y:2.02,z:.92,x:-.18,reach:.45,only:'R'}),{a:{only:'R'},az:-62,x:{only:'R'}}));
mk('cross-body-cable-tricep-extension',{base:S(),only:'R',arms:A((g,p)=>{const k=lerp(100,6,p)*R,f=V(-g*Math.sin(k)*.95,-Math.cos(k)+.02,Math.sin(k)*.25);return{u:V(g*.35,-1,.18),f,ax:sq(f,V(0,Math.sin(k),1)),palm:sq(f,V(g*Math.cos(k),-Math.sin(k),0)),pole:V(g,0,-.6)}},W.sides({y:1.95,k:-1,x:1.35,only:'R'}),{only:'R'}),az:-14});
mk('single-arm-overhead-cable-extension',{base:B.split({lean:14}),only:'R',arms:A((g,p)=>{const k=lerp(142,40,p)*R,f=V(-g*.04,-Math.cos(Math.PI-k)*-1,0);const a=lerp(118,14,p)*R,q=V(-g*.05,Math.cos(a),-Math.sin(a)+.24*p);return{u:n3(g*.10,1,.30),f:q,ax:X,palm:V(0,Math.sin(a),Math.cos(a)),pole:fw}},W.cable({y:1.2,z:-1.25,x:-.2,reach:.04,only:'R'}),{only:'R'}),az:-70});
mk('katana-extension',{base:S({lean:4}),only:'R',arms:A((g,p)=>{const a=lerp(112,6,p)*R,f=V(-g*Math.sin(a)*.65+g*.15*p,Math.cos(a),-Math.sin(a)*.55);return{u:n3(g*.35,1,.12),f,ax:f.clone().cross(V(0,.2,1)).normalize(),palm:sq(f,V(0,.2,1)),pole:fw}},W.sides({y:.95,k:-1,x:1.35,z:-.35,only:'R'}),{only:'R'}),az:-152});
const OHC=l=>({base:S({lean:28,t:{shrug:4,scap:-4}}),arms:A((g,p,b)=>{const a=lerp(150,55,p)*R,d=dirs(b);return{u:d.up.clone().addScaledVector(d.fw,.10).addScaledVector(X,g*.14),f:V(-g*.03,-Math.cos(a),-Math.sin(a)),ax:X,palm:V(0,Math.sin(a),-Math.cos(a)),pole:SG(g,[.3,0,1])}},l),az:70});
mk('cable-overhead-straight-bar-extensions',OHC(W.cbar('short_bar',{y:1.30,z:-1.25,reach:.04})));

// ---------- forearms: the forearm stays, the hand turns ----------
const wrist=(gr,load,{only,W0=[.145,.655,.46],a=[-48,42],hand='roll'}={})=>function(b,p,i,P){const at={},S_=only?[only]:SIDES;for(const s of S_){const g=sg(s),k=lerp(...(gr=='pro'?[-42,46]:a),p)*R,d=V(0,Math.sin(k),Math.cos(k)),n=V(0,Math.cos(k),-Math.sin(k)).multiplyScalar(gr=='pro'?-1:1),w=V(g*W0[0],W0[1],W0[2]),Ar=b.arm[s],hq=b.handQ(s,d,n),t=w.clone().add(Ar.grip.clone().sub(Ar.W).applyQuaternion(hq));b.girdle(s,w.clone().sub(jp(b,'shoulder01.'+s)));arm(b,i,s,b.solveArm(s,t,hq,n3(g*.35,-1,-.5)));at[s]=t;load.put?.(P,s,t,X,{},b,i,this)}
  if(!only)load.end?.(P,{at,m:at.L.clone().add(at.R).multiplyScalar(.5).setX(0),n:fw},b,i,this,p);else RESTS.thigh(b,i,only=='L'?'R':'L')};
const WB=B.stool({lean:36,x:.15,yaw:4,t:{spine:8,neck:-6,headq:-4,shrug:-3,scap:-8},z:.36}),wt={tempo:[1.0,.35,1.3,.35],az:50,el:14};
mk('dumbbell-wrist-curl',{base:WB,...wt,load:db,arms:wrist('sup',db)});
mk('dumbbell-wrist-extension',{base:WB,...wt,load:db,arms:wrist('pro',db)});
mk('cable-wrist-curl',{base:WB,...wt,load:W.cbar('short_bar',{y:.2,z:1.35}),arms:wrist('sup',W.cbar('short_bar',{y:.2,z:1.35}))});
mk('finger-curls',{base:WB,...wt,load:small,arms:wrist('sup',small,{a:[-62,22]})});
const turn=(load,only='R',a=[-80,80])=>function(b,p,i,P){const s=only,g=sg(s),k=lerp(...a,p)*R,w=V(g*.15,.665,.44),d=n3(0,-.02,1),n=V(-g*Math.cos(k),Math.sin(k),0),hq=b.handQ(s,d,n),Ar=b.arm[s],t=w.clone().add(Ar.grip.clone().sub(Ar.W).applyQuaternion(hq));b.girdle(s,w.clone().sub(jp(b,'shoulder01.'+s)));arm(b,i,s,b.solveArm(s,t,hq,n3(g*.35,-1,-.5)));load(P,t,d.clone().cross(n).normalize());RESTS.thigh(b,i,s=='L'?'R':'L')};
mk('controlled-forearm-pronation-supination',{base:WB,...wt,only:'R',tempo:[1.3,.3,1.3,.3],gear:['dumbbell'],arms:turn((P,t,x)=>dumb(P.dumbbell,t,x)),az:-28});
mk('hammer-lever-rotation',{base:WB,...wt,only:'R',tempo:[1.4,.3,1.4,.3],gear:['dumbbell'],arms:turn((P,t,x)=>dumb(P.dumbbell,t.clone().addScaledVector(x,.09),x)),az:-28});
mk('behind-back-wrist-curl',{base:S({t:{scap:16}}),tempo:[1.0,.35,1.3,.35],load:small,arms(b,p,i,P){const m=V();for(const s of SIDES){const g=sg(s),S0=jp(b,'upperarm01.'+s),w=V(g*.22,hang(b,s,g*.22,S0.z-.15).y+.125,S0.z-.16),k=lerp(-14,52,p)*R,d=V(0,-Math.cos(k),-Math.sin(k)),n=V(0,Math.sin(k),-Math.cos(k)),hq=b.handQ(s,d,n),Ar=b.arm[s],t=w.add(Ar.grip.clone().sub(Ar.W).applyQuaternion(hq));b.girdle(s,V(g*.05,-1,-.3));arm(b,i,s,b.solveArm(s,t,hq,n3(g*.6,0,-1)));m.addScaledVector(t,.5)}P.bar_small.position.copy(m).setX(0)},az:150});
mk('wrist-roller',{base:S(),dur:3.2,cyc(t){return .5-.5*Math.cos(t/3.2*2*Math.PI)},arms(b,p,i,P,t){const w=Math.sin(t/3.2*4*Math.PI),c=[];for(const s of SIDES){const g=sg(s);const k=g*w*28*R;const r=arm(b,i,s,grip(b,s,V(g*.11,1.36,.50),X,dn,n3(g*.8,-.5,-.3),{bend:rot(X,k/R)}))}this.r1.set(V(-.22,1.36,.50),V(.22,1.36,.50));const y=lerp(.35,.95,p);this.r2.set(V(0,1.36,.50),V(0,y,.50));this.r3.set(V(-.03,y-.05,.50),V(.03,y-.05,.50))},extra(){return[this.r1=R0(.018,M.rub),this.r2=R0(.005,M.cable),this.r3=R0(.10,M.rub)]},az:40});
mk('gripper',{base:B.stool({lean:6}),tempo:[.8,.4,1.1,.3],only:'R',arms:A((g,p,b,s,i)=>{i.gp=p;return({at:V(g*.20,.98,.36),ax:up,palm:V(-g,0,0),pole:n3(g*.3,-1,-.3)})},{extra(){return[this.g1=R0(.012,M.rub),this.g2=R0(.012,M.rub),this.g3=R0(.018,M.steel)]},put(P,s,at,ax,d,b,i,S_){const o=lerp(.055,.012,i.gp||0),c=at.clone().add(V(0,.09,0));S_.g1.set(c,at.clone().add(V(0,-.06,.0)));S_.g2.set(c,at.clone().add(V(.0,-.06,lerp(.075,.022,i.gp||0))));S_.g3.set(c.clone().add(V(-.015,0,.01)),c.clone().add(V(.015,0,.01)))}},{only:'R',rest:'thigh'}),az:-50});
mk('plate-pinch',{base:S(),...HOLD,only:'R',arms:A((g,p,b,s)=>{const S0=jp(b,'upperarm01.'+s);return{at:hang(b,s,g*.26,S0.z),ax:Z,palm:V(-g,0,0)}},{extra(){return[this.p1=R0(.17,M.rub),this.p2=R0(.17,M.rub)]},put(P,s,at,ax,d,b,i,S_){const c=at.clone().add(V(0,-.19,0)),n=X;S_.p1.set(c.clone().addScaledVector(n,-.024),c.clone().addScaledVector(n,-.002));S_.p2.set(c.clone().addScaledVector(n,.002),c.clone().addScaledVector(n,.024))}},{only:'R',rest:'hang'}),az:-44});
