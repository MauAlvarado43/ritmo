// Ritmo's kit: a posture (B), what the arms do (D) and what they hold (W). An exercise is one line: mk(slug,{...}).
import * as THREE from 'three';
import {V,rot,lerp,ease,clamp,X,Y,Z,R,SIDES,sg,sm,rep,T,TD,n3,mix,jp,body,dirs,on,feet,stand,hipFrom,legTo,legDir,ballFoot,grip,flatHand,arc,reach,hang,legFront,overhead,bySh,dumb,abd,backPad,benchLegs} from './lib.js';
import {rod,box,M} from './gear.js';
import MUS from './muscles.js';
export {THREE,V,rot,lerp,ease,clamp,X,Y,Z,R,SIDES,sg,sm,rep,T,TD,n3,mix,jp,body,dirs,on,feet,stand,hipFrom,legTo,legDir,ballFoot,grip,flatHand,arc,reach,hang,legFront,overhead,bySh,dumb,abd,backPad,benchLegs,rod,box,M};
export const up=V(0,1,0),dn=V(0,-1,0),fw=V(0,0,1),bk=V(0,0,-1),BH=.43,HY=BH+.084,G=.012;
export const E={};
export const v=(x,p,d)=>x==null?d:Array.isArray(x)?lerp(x[0],x[1],p):typeof x=='function'?x(p):x;
export const tt=(o,p)=>Object.fromEntries(Object.entries(o||{}).map(([k,x])=>[k,v(x,p)]));
export const SG=(g,a)=>V(g*a[0],a[1],a[2]);
export const leg=(i,s,r)=>{i['knee'+s]=r.flex;i['lg'+s]=r.short;return r};
export const arm=(b,i,s,r)=>{i['el'+s]=r.flex;i['ar'+s]=r.short;return r};
export const sq=(f,a)=>a.clone().addScaledVector(f,-a.dot(f)/f.lengthSq()).normalize();
export const bell=(o,at,ax,down)=>{o.position.copy(at);const y=down.clone().negate().normalize(),x=ax.clone().addScaledVector(y,-ax.dot(y)).normalize();o.quaternion.setFromRotationMatrix(new THREE.Matrix4().makeBasis(x,y,x.clone().cross(y)))};
export const alen=(b,s)=>{const A=b.arm[s];return(A.a+A.b)*.985+A.grip.clone().sub(A.W).dot(A.hd)};
export const R0=(r,m=M.frame)=>rod(V(),V(0,1,0),r,m);

// ---------- one exercise ----------
const DYN=new Set('burpee squat-thrusts devil-press man-maker box-jump lateral-box-jump depth-jump jump-squats vertical-jump tuck-jump broad-jump snap-down-landing single-leg-hop single-leg-bound bounds skater-bound suspension-assisted-jump-squat muscle-up ring-muscle-up skin-the-cat turkish-get-up dumbbell-turkish-get-up medicine-ball-throw rope-climb inchworm wall-walks hindu-push-ups kettlebell-figure-eight walking hiking trail-run running-intervals tempo-run treadmill-run shuttle-run high-knees-running 2-to-1-landing suspension-atomic-push-up commando-pull-ups plyometric-push-up-test'.split(' '));
export function mk(slug,o){const m=MUS[slug]||[[],[]],B_=o.base||{},L=[...new Set([...[].concat(o.load||[]),...[].concat(o.arms||[]).map(a=>a.load).filter(Boolean)])];
  const gear=[...new Set([...(B_.gear||[]),...L.flatMap(l=>l.gear||[]),...(o.gear||[])])];
  E[slug]={name:slug,fedb:[],es:slug,en:slug,tempo:o.tempo||B_.tempo||T,primary:o.pri||m[0],secondary:o.sec||m[1],gear,opts:Object.assign({},B_.opts,...L.map(l=>l.opts||{}),o.opts),only:o.only,fit:true,sm:o.sm??(DYN.has(slug)?1.7:1),cut:o.cut,
    camera:{az:o.az??B_.az??34,el:o.el??B_.el??8,d:5,at:[0,.9,0]},
    pads(b){return[...(typeof B_.pads=='function'?B_.pads(b):B_.pads||[]),...(o.pads||[])]},
    extra(b){return[new THREE.Group(),...(B_.extra?B_.extra.call(this,b):[]),...L.flatMap(l=>l.extra?l.extra.call(this,b):[]),...(o.extra?o.extra.call(this,b):[])]},
    pose(b,t,P){b.floor=B_.floor??.001;const i={u:t/this.duration},al=o.alt?alt(t,this.tempo):null,p=al?Math.max(al.L,al.R):o.cyc?o.cyc.call(this,t):rep(t,this.tempo);B_.pose?.call(this,b,o.bp==0?0:p,i,P,t,al);for(const a of[].concat(o.arms||[]))a.call(this,b,al||p,i,P,t);return{p,...i}}};
  E[slug].duration=o.dur??(E[slug].tempo.reduce((a,x)=>a+x,0))*(o.alt?2:1);return E[slug]}
// keeps a pose, breathing a little
export const HOLD={cyc(t){return .5-.5*Math.cos(t/3*2*Math.PI)},dur:3};
export const alt=(t,E1)=>{const d=E1.reduce((a,x)=>a+x,0);return{L:t<d?rep(t,E1):0,R:t>=d?rep(t-d,E1):0,d}};

// ---------- what the hands hold ----------
const bothOr=(k,o)=>o?.only?[k+':'+o.only]:[k+':L',k+':R'];
export const W={
  none:{},
  db:o=>({gear:bothOr('dumbbell',o),put:(P,s,at,ax)=>dumb(P['dumbbell:'+s],at,ax)}),
  kb:o=>({gear:bothOr('kettlebell',o),put:(P,s,at,ax,d)=>bell(P['kettlebell:'+s],at,ax,d.down||dn)}),
  bar:(k='barbell')=>({gear:[k],end(P,a){P[k].position.copy(a.m)}}),
  ez:{gear:['ez_bar'],end(P,a){const n=a.n,o=P.ez_bar;o.position.copy(a.m);o.quaternion.setFromRotationMatrix(new THREE.Matrix4().makeBasis(X,n,X.clone().cross(n)))}},
  // handles, each with its cable; all from one tower in front (z>0) or behind (z<0)
  cable:({y=1.2,z=1.3,x=0,reach:r=.2,only,h=Math.max(1.25,y+.25)}={})=>{const S=only?[only]:SIDES;return{gear:['tower',...S.flatMap(s=>['handle:'+s,'cable:'+s])],opts:{tower:{z:Math.abs(z),y,x:z<0?-x:x,reach:r,h}},put(P,s,at,ax){const t=P.tower;if(z<0)t.rotation.y=Math.PI;const pu=t.pulley.clone();if(z<0){pu.z*=-1;pu.x*=-1}dumb(P['handle:'+s],at,ax);P['cable:'+s].set(at,pu)}}},
  // one tower at each side; k=1 same side, -1 crossed
  sides:({y=1.2,z=0,k=1,x=1.45,only}={})=>{const S=only?[only]:SIDES;return{gear:S.flatMap(s=>['handle:'+s,'cable:'+s,'tower:'+s]),opts:Object.fromEntries(S.map(s=>['tower:'+s,{z:x,y,reach:.22,h:Math.max(1.25,y+.25)}])),put(P,s,at,ax){const t=P['tower:'+s],c=sg(s)*k;t.rotation.y=c*Math.PI/2;t.position.z=z;dumb(P['handle:'+s],at,ax);P['cable:'+s].set(at,V(c*t.pulley.z,t.pulley.y,z))}}},
  // a bar at the end of the cable
  cbar:(k='short_bar',{y=1.2,z=1.3,reach:r=.2,h=Math.max(1.25,y+.25)}={})=>({gear:[k,'tower','cable'],opts:{tower:{z:Math.abs(z),y,reach:r,h}},end(P,a){const t=P.tower,pu=t.pulley.clone();if(z<0){t.rotation.y=Math.PI;pu.z*=-1}P[k].position.copy(a.m);if(k=='v_handle')P[k].lookAt(pu);P.cable.set(k=='v_handle'?a.m.clone().lerp(pu,.11/a.m.distanceTo(pu)):a.m,pu)}}),
  rope:({y=1.2,z=1.3,reach:r=.2,h=Math.max(1.25,y+.25),tail=-1}={})=>({gear:['rope','tower','cable'],opts:{tower:{z:Math.abs(z),y,reach:r,h}},end(P,a){const t=P.tower,pu=t.pulley.clone();if(z<0){t.rotation.y=Math.PI;pu.z*=-1}const ap=a.m.clone().addScaledVector(pu.clone().sub(a.m).normalize(),.17);for(const[s,q,kn]of[['L','a','ka'],['R','b','kb']]){const e=a.at[s].clone().addScaledVector(a.ax[s],tail*.075);P.rope[q].set(ap,a.at[s]);P.rope[q+'2'].set(a.at[s].clone().addScaledVector(a.ax[s],-tail*.012),e);P.rope[kn].position.copy(e)}P.cable.set(ap,pu)}}),
  // rubber band from each hand to a point: to(b,s,i)
  band:(to,o)=>({extra(){this.bd={};return(o?.only?[o.only]:SIDES).map(s=>this.bd[s]=R0(.010,M.cable))},put(P,s,at,ax,d,b,i,S){S.bd[s].set(at,to(b,s,i))}}),
  // the band goes from one hand to the other
  loop:{extra(){return[this.bl=R0(.010,M.cable)]},end(P,a,b,i,S){S.bl.set(a.at.L,a.at.R)}},
  // straps from a high point
  trx:({y=2.30,z=0,only}={})=>({gear:['pullup_bar'],opts:{pullup_bar:{y,z}},extra(){this.tx={};return(only?[only]:SIDES).flatMap(s=>{const q={a:R0(.007,M.cable),h:R0(.016,M.rub),e:R0(.006,M.cable),f:R0(.006,M.cable)};this.tx[s]=q;return Object.values(q)})},put(P,s,at,ax,d,b,i,S){const q=S.tx[s],A=V(sg(s)*.04,y-.02,z),k=A.clone().sub(at).normalize(),n=at.clone().addScaledVector(k,.17),x=ax.clone().normalize().multiplyScalar(.062);q.a.set(A,n);q.h.set(at.clone().add(x),at.clone().sub(x));q.e.set(n,at.clone().add(x));q.f.set(n,at.clone().sub(x))}}),
  // one plate held by its edge between both hands; n(p) = its axis
  plate:(n=()=>X,r=.17)=>({extra(){return[this.pl=R0(r,M.rub),this.pc=R0(.05,M.steel)]},end(P,a,b,i,S,p){const x=n(p).clone().normalize();S.pl.set(a.m.clone().addScaledVector(x,-.02),a.m.clone().addScaledVector(x,.02));S.pc.set(a.m.clone().addScaledVector(x,-.024),a.m.clone().addScaledVector(x,.024))}}),
};
// one implement for both hands
W.one=(k,{ax=X,down=()=>dn,off=()=>V()}={})=>({gear:[k],end(P,a,b,i,S,p){const at=a.m.clone().add(off(p));k=='dumbbell'?dumb(P[k],at,typeof ax=='function'?ax(p):ax):bell(P[k],at,X,down(p))}});
W.many=(...l)=>({gear:l.flatMap(x=>x.gear||[]),opts:Object.assign({},...l.map(x=>x.opts||{})),extra(b){return l.flatMap(x=>x.extra?x.extra.call(this,b):[])},put(...a){l.forEach(x=>x.put?.(...a))},end(...a){l.forEach(x=>x.end?.(...a))}});
// bar fixed to the floor at one end: the hand point travels on its arc
W.mine=(P0=V(0,.05,1.45),plates=1)=>({extra(){return[this.m1=R0(.015,M.steel),this.m2=R0(.025,M.steel),this.m3=R0(.15,M.rub),box(.16,.05,.22,M.frame,P0.x,.025,P0.z)]},end(P,a,b,i,S){const d=a.m.clone().sub(P0).normalize(),e=a.m.clone().addScaledVector(d,.06);S.m1.set(P0,e.clone().addScaledVector(d,-.30));S.m2.set(e.clone().addScaledVector(d,-.34),e);S.m3.set(e.clone().addScaledVector(d,-.30),e.clone().addScaledVector(d,-.24))}});
W.smith=(z,o={})=>({gear:['smith_bar','smith'],opts:{smith:{z,...o}},end(P,a){P.smith_bar.position.set(0,a.m.y,z)}});
W.trap={gear:['trap_bar'],end(P,a){P.trap_bar.position.set(0,a.m.y,a.m.z)}};
W.bag=()=>({extra(){return[this.bg=box(.30,.40,.17,M.rub,0,0,0,.05),this.bs=R0(.012,M.cable)]},end(P,a,b,i,S){S.bg.position.copy(a.m).add(V(0,-.26,0));S.bs.set(a.m.clone().add(V(-.09,0,0)),a.m.clone().add(V(.09,0,0)))}});
W.d2=W.db();W.d1=W.db({only:'R'});W.k2=W.kb();W.k1=W.kb({only:'R'});

// ---------- runs a direction function for the arms that work ----------
// fn(g,p,b,s) -> {u,f,ax,palm,pole} upper arm and forearm; {at,ax,palm,pole} a place; {flat,dir,palm,pole} open hand
export const A=(fn,load=W.none,o={})=>Object.assign(arms(fn,load,o),{load});
const arms=(fn,load,{only,rest='hip'})=>function(b,p,i,P,t){const a={at:{},ax:{}},S=only?[only]:SIDES;const pp=typeof p=='object'?p:null;
  for(const s of S){const g=sg(s),q=pp?pp[s]:p,d=fn(g,q,b,s,i);let r,at;
    if(d.flat){r=flatHand(b,s,d.flat,d.dir,d.palm,d.pole||bk);at=d.flat}else if(d.at){r=grip(b,s,d.at,d.ax===null?null:d.ax||X,d.palm===null?null:d.palm||bk,d.pole||bk,{bend:d.bend});at=d.at;if(d.ax===null){const f=r.wrist.clone().sub(r.elbow).normalize();d.ax=f.clone().cross(sq(f,d.palm))}}
    else{r=arc(b,s,d.u,d.f,d.ax||X,d.palm||bk,{pole:d.pole||bk});at=r.at}
    arm(b,i,s,r);a.at[s]=at.clone();a.ax[s]=(d.ax||X).clone().normalize();a.f=d.f?.clone().normalize();load.put?.(P,s,at,a.ax[s],d,b,i,this)}
  a.m=only?a.at[only].clone():a.at.L.clone().add(a.at.R).multiplyScalar(.5);if(!only)a.m.x=0;a.n=a.f||fw;load.end?.(P,a,b,i,this,p);if(only&&rest)RESTS[rest](b,i,only=='L'?'R':'L')};
export const RESTS={
  hip(b,i,s){const g=sg(s);arm(b,i,s,flatHand(b,s,b.world('root',V(g*.175,1.02,.03)),n3(-g*.35,-.55,.75),V(-g,0,0),n3(g,0,-.55)))},
  hang(b,i,s){const g=sg(s),S=jp(b,'upperarm01.'+s);arm(b,i,s,flatHand(b,s,hang(b,s,g*.24,S.z,.97),dn,V(-g,0,0),bk))},
  thigh(b,i,s){const g=sg(s),K=jp(b,'lowerleg01.'+s),H=jp(b,'upperleg01.'+s);arm(b,i,s,flatHand(b,s,mix(H,K,.72).add(V(0,.085,0)),K.clone().sub(H).normalize(),dn,n3(g,.1,-.5)))},
  out(b,i,s){const g=sg(s);arm(b,i,s,arc(b,s,V(g,-.12,.05),V(g,-.05,.10),Z,dn,{pole:bk}))},
  belly(b,i,s){const g=sg(s);arm(b,i,s,flatHand(b,s,b.world('spine05',V(g*.05,1.10,.135)),dirs(b).rt.clone().multiplyScalar(-g),dirs(b).fw.clone().negate(),dirs(b).rt.clone().multiplyScalar(g).addScaledVector(dirs(b).up,-.3)))},
};
export const N={ // open hands that hold nothing
  hips:(b,p,i)=>{for(const s of SIDES)RESTS.hip(b,i,s)},hang:(b,p,i)=>{for(const s of SIDES)RESTS.hang(b,i,s)},
  fwd:(a0=12,a1=88)=>A((g,p,b,s)=>{const a=lerp(a0,a1,sm(0,.8,p))*R,d=n3(g*lerp(.20,.04,p),-Math.cos(a),Math.sin(a)),S=reach(b,s,d);return{flat:S.clone().addScaledVector(d,.625),dir:d,palm:n3(-g*lerp(1,.05,p),-p*Math.sin(a),-p*Math.cos(a)),pole:n3(g*.6,-.5,-.6)}}),
  head:(b,p,i)=>{const q=b.q[b.ix.head],U=up.clone().applyQuaternion(q),F=fw.clone().applyQuaternion(q),Rt=X.clone().applyQuaternion(q);for(const s of SIDES){const g=sg(s);arm(b,i,s,flatHand(b,s,b.world('head',V(g*.092,1.665,-.015)),U.clone().multiplyScalar(.75).addScaledVector(F,-.45).addScaledVector(Rt,-g*.12),Rt.clone().multiplyScalar(-g),Rt.clone().multiplyScalar(g).addScaledVector(U,-.2).addScaledVector(F,.1)))}},
  chest:(b,p,i)=>{const D=dirs(b);for(const s of SIDES){const g=sg(s);arm(b,i,s,flatHand(b,s,b.world('spine01',V(-g*.085,1.40,g>0?.160:.128)),D.rt.clone().multiplyScalar(-g).addScaledVector(D.up,.55),D.fw.clone().negate(),D.up.clone().negate().addScaledVector(D.fw,-.12).addScaledVector(D.rt,g*.55).normalize()))}},
  floor:(x=.28,z=.095,y=.018)=>A(g=>({flat:V(g*x,y,z),dir:V(g*.06,0,1),palm:dn,pole:n3(g,.3,0)})),
};

// ---------- what the arms do ----------
const pal=(gr,a)=>gr=='neu'?null:gr=='pro'?V(0,-Math.sin(a),-Math.cos(a)):V(0,Math.sin(a),Math.cos(a));
export const D={
  curl:(gr='sup',{x=[.05,0],y=[.13,.14],a=[14,132],out=.02}={})=>(g,p)=>{const k=v(a,p)*R,f=V(g*v(x,p),-Math.cos(k),Math.sin(k));return{u:V(g*out,-1,v(y,p)),f,ax:gr=='neu'?V(0,Math.sin(k),Math.cos(k)):X,palm:pal(gr,k)||V(-g,0,0),pole:bk}},
  press:(gr='pro',{x=.80,close=0}={})=>(g,p)=>({u:mix(SG(g,[.06,1,.10]),SG(g,gr=='neu'?[.38,-.40,.85]:[x,-.34,.50]),p),f:SG(g,[lerp(-.06,.04,p),1,0]),ax:gr=='neu'?Z:X,palm:gr=='neu'?V(-g,0,0):gr=='sup'?bk:fw}),
  ohp:(gr='pro')=>(g,p)=>({u:mix(SG(g,gr=='neu'?[.45,-.80,.50]:[.80,-.62,.28]),SG(g,[.20,1,.12]),p),f:SG(g,[lerp(.02,-.17,p),1,0]),ax:gr=='neu'?Z:X,palm:gr=='neu'?V(-g,0,0):fw}),
  lateral:({a=[11,87],z=0}={})=>(g,p)=>{const k=v(a,p)*R;return{u:V(g*Math.sin(k),-Math.cos(k),lerp(.02,.22,p)+z),f:V(g*Math.sin(k-.02),-Math.cos(k-.02),lerp(.20,.42,p)+z),ax:mix(Z,SG(g,[-.36,0,1]),p).normalize(),palm:V(-g*Math.cos(k),-Math.sin(k),0),pole:bk}},
  front:(gr='pro',{a=[8,90],x=.0}={})=>(g,p)=>{const k=v(a,p)*R,d=V(g*x,-Math.cos(k),Math.sin(k)),e=V(g*x,-Math.cos(k+.12),Math.sin(k+.12));return{u:d,f:e,ax:gr=='neu'?sq(e,V(0,Math.sin(k),Math.cos(k))):X,palm:gr=='neu'?V(-g,0,0):V(0,-Math.sin(k),-Math.cos(k)),pole:SG(g,[.7,-.2,-.6])}},
  rear:({a=[6,84],e=18}={})=>(g,p)=>{const k=v(a,p),ua=(k+e*.4)*R,fa=(k-e*.6)*R;return{u:V(g*Math.sin(ua),-Math.cos(ua),lerp(0,.12,p)),f:V(g*Math.sin(fa),-Math.cos(fa),lerp(.02,.16,p)),ax:Z,palm:V(-g*Math.cos(fa),-Math.sin(fa),0),pole:SG(g,[1,0,-.5])}},
  fly:({a=[8,93],e=24}={})=>(g,p)=>{const k=v(a,p),ua=k*R,fa=(k-e)*R;return{u:V(g*Math.sin(ua),Math.cos(ua),lerp(.06,.14,p)),f:V(g*Math.sin(fa),Math.cos(fa),lerp(.06,.10,p)),ax:Z,palm:V(-g*Math.cos(fa),Math.sin(fa),0)}},
  // forearms fold over the head, upper arms up
  skull:(gr='pro',{a=[15,114],lean=-.12,x=.05,bx=0}={})=>(g,p)=>{const k=v(a,p)*R,f=V(-g*v(bx,p),Math.cos(k),-Math.sin(k));return{u:V(g*x,1,lean),f,ax:gr=='neu'?sq(f,V(0,Math.sin(k),Math.cos(k))):X,palm:gr=='neu'?V(-g,0,0):gr=='sup'?V(0,-Math.sin(k),-Math.cos(k)):V(0,Math.sin(k),Math.cos(k)),pole:fw}},
  pushdown:(gr='pro',{a=[108,8],x=[.0,.0]}={})=>(g,p)=>{const k=v(a,p)*R,f=V(g*v(x,p),-Math.cos(k),Math.sin(k));return{u:V(g*.08,-1,.10),f,ax:gr=='neu'?V(0,Math.sin(k),Math.cos(k)):X,palm:gr=='neu'?V(-g,0,0):gr=='sup'?V(0,Math.sin(k),Math.cos(k)):V(0,-Math.sin(k),-Math.cos(k)),pole:bk}},
  kick:()=>(g,p)=>{const k=lerp(4,84,p)*R;return{u:n3(g*.32,-.10,-1),f:V(g*.02,-Math.cos(k),-Math.sin(k)),ax:V(0,-Math.sin(k),Math.cos(k)),palm:V(-g,0,0),pole:dn}},
  uprow:({x=.20}={})=>(g,p,b,s)=>{const S=jp(b,'upperarm01.'+s),lo=hang(b,s,g*x,S.z+.13),hi=b.world('spine01',V(g*x,1.40,.20));return{at:mix(lo,hi,p),ax:X,palm:bk,pole:n3(g,lerp(.1,.55,p),-.15)}},
  shrug:({x=.265,gr='neu',z=.01}={})=>(g,p,b,s)=>{const S=jp(b,'upperarm01.'+s);return{at:hang(b,s,g*x,S.z+z),ax:gr=='neu'?Z:X,palm:gr=='neu'?V(-g,0,0):gr=='sup'?fw:bk,pole:bk}},
  // from hanging to the side of the waist, for a trunk that leans forward
  row:(gr='neu',{x=.24,hx=.24,hy=1.10,hz=.10,z=-.02,el=.25}={})=>(g,p,b,s)=>{const S=jp(b,'upperarm01.'+s),lo=hang(b,s,g*x,S.z+z),hi=b.world('spine04',V(g*hx,hy,hz));return{at:mix(lo,hi,p),ax:gr=='neu'?Z:X,palm:gr=='neu'?V(-g,0,0):gr=='sup'?fw:bk,pole:n3(g*el,1,-.45)}},
  // from the arms reaching towards `to` to the trunk
  pull:(gr,to,{x=.20,hx=.20,y=1.155,z=.185,pole=[.35,-.75,-.5],pole0}={})=>(g,p,b,s)=>{const T0=typeof to=='function'?to(b,s):to,d=n3(g*.02,1,1).copy(T0).sub(jp(b,'upperarm01.'+s)).normalize(),S=reach(b,s,d),lo=S.clone().addScaledVector(d,alen(b,s)*.985);lo.x=lerp(lo.x,g*x,.6);const hi=b.world(y>1.28?'spine01':'spine04',V(g*hx,y,z)),at=mix(lo,hi,p),f=n3(0,0,1).copy(T0).sub(at).normalize();return{at,ax:gr=='neu'?f.clone().cross(sq(f,V(-g,0,0))):X,palm:gr=='neu'?V(-g,0,0):gr=='sup'?up:dn,pole:pole0?mix(SG(g,pole0),SG(g,pole),p):SG(g,pole)}},
  drag:(x=.24)=>(g,p,b,s)=>{const S=jp(b,'upperarm01.'+s),lo=hang(b,s,g*x,S.z+.10),hi=b.world('spine01',V(g*x,1.30,.175)),k=lerp(14,120,p)*R;return{at:mix(lo,hi,p),ax:X,palm:V(0,Math.sin(k),Math.cos(k)),pole:n3(g*.1,-.2,-1)}},
  preach:(gr='sup',{a=[54,140]}={})=>(g,p)=>{const k=v(a,p)*R,f=V(g*.03,-Math.cos(k),Math.sin(k));return{u:V(0,-Math.cos(48*R),Math.sin(48*R)),f,ax:gr=='neu'?V(0,Math.sin(k),Math.cos(k)):X,palm:pal(gr,k)||V(-g,0,0),pole:V(0,-1,-.3)}},
  ext:()=>(g,p)=>({u:n3(g*.05,-1,.1),f:V(0,-1,.1)}),
};
