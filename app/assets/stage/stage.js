(()=>{var K0=Object.defineProperty;var So=(i,e)=>{for(var t in e)K0(i,t,{get:e[t],enumerable:!0})};var gi=(()=>{for(var i=new Uint8Array(128),e=0;e<64;e++)i[e<26?e+65:e<52?e+71:e<62?e-4:e*4-205]=e;return t=>{for(var n=t.length,r=new Uint8Array((n-(t[n-1]=="=")-(t[n-2]=="="))*3/4|0),s=0,a=0;s<n;){var o=i[t.charCodeAt(s++)],h=i[t.charCodeAt(s++)],c=i[t.charCodeAt(s++)],u=i[t.charCodeAt(s++)];r[a++]=o<<2|h>>4,r[a++]=h<<4|c>>2,r[a++]=c<<6|u}return r}})();function qd(){let i=!1,e=n=>{let r=JSON.stringify({v:2,...n});window.LiveTips&&window.LiveTips.postMessage?window.LiveTips.postMessage(r):window.parent!==window?window.parent.postMessage({liveTipsStage:r},window.location.origin):console.log("[stage\u2192host]",r)},t={emit:e,onMessage:null,debug:null,markReady(){i||(i=!0,e({type:"ready"}))},get isReady(){return i}};return window.__stage={debug:()=>t.debug?t.debug():null,dispatch(n){let r=null;try{r=typeof n=="string"?JSON.parse(n):n}catch(s){e({type:"error",message:"unparseable message: "+s,fatal:!1});return}if(!r||typeof r.type!="string"){e({type:"error",message:"message without type",fatal:!1});return}try{t.onMessage&&t.onMessage(r)}catch(s){e({type:"error",message:`handling '${r.type}': ${s&&s.stack||s}`,fatal:!1})}}},addEventListener("error",n=>{/\/(scene|vessel)-[\w-]+\.js/.test(n.filename||"")||e({type:"error",message:String(n.message||n),fatal:!i})}),addEventListener("unhandledrejection",n=>{let r=n.reason;e({type:"error",message:"rejection: "+String(r&&r.message||r),fatal:!1})}),t}/**
 * @license
 * Copyright 2010-2025 Three.js Authors
 * SPDX-License-Identifier: MIT
 */var wp=0,Rh=1,Ap=2;var Ch=1,Rp=2,Ei=3,ii=0,Yt=1,Ft=2,wi=0,Yr=1,Pn=2,Ph=3,Ih=4,Cp=5,Vs=100,Pp=101,Ip=102,Lp=103,Dp=104,Up=200,Np=201,Fp=202,Bp=203,Op=204,zp=205,kp=206,Hp=207,Gp=208,Vp=209,Wp=210,Xp=211,jp=212,qp=213,Yp=214,Bl=0,Ol=1,zl=2,ja=3,kl=4,Hl=5,Gl=6,Vl=7,Jp=0,Zp=1,Kp=2,Ki=0,$p=1,Qp=2,ef=3,Wl=4,tf=5,nf=6,rf=7;var Lh=300,Ws=301,Jr=302,Xl=303,jl=304,qa=306,Mi=1e3,Cs=1001,Qo=1002,bi=1003,sf=1004;var Ya=1005;var Si=1006,ql=1007;var $i=1008;var Ai=1009,Dh=1010,Uh=1011,Xs=1012,Yl=1013,Zr=1014,ri=1015,js=1016,Jl=1017,Zl=1018,qs=1020,Nh=35902,Fh=35899,af=1021,of=1022,si=1023,Ja=1026,Za=1027,Kl=1028,$l=1029,lf=1030,Bh=1031;var Oh=1033,Ql=33776,ec=33777,tc=33778,nc=33779,zh=35840,kh=35841,Hh=35842,Gh=35843,Vh=36196,Wh=37492,Xh=37496,jh=37808,qh=37809,Yh=37810,Jh=37811,Zh=37812,Kh=37813,$h=37814,Qh=37815,eu=37816,tu=37817,nu=37818,iu=37819,ru=37820,su=37821,au=36492,ou=36494,lu=36495,cu=36283,hu=36284,uu=36285,du=36286;var Ta=2300,el=2301,Ko=2302,mh=2400,gh=2401,vh=2402;var cf=3201;var hf=0,uf=1,Kr="",Lt="srgb",Vr="srgb-linear",Ea="linear",Mt="srgb";var Gr=7680;var df=512,pf=513,ff=514,pu=515,mf=516,gf=517,vf=518,xf=519,xh=35044,fu=35048;var mu="300 es",Wi=2e3,wa=2001;var Xi=class{addEventListener(e,t){this._listeners===void 0&&(this._listeners={});let n=this._listeners;n[e]===void 0&&(n[e]=[]),n[e].indexOf(t)===-1&&n[e].push(t)}hasEventListener(e,t){let n=this._listeners;return n!==void 0&&n[e]!==void 0&&n[e].indexOf(t)!==-1}removeEventListener(e,t){let n=this._listeners;if(n===void 0)return;let r=n[e];if(r!==void 0){let s=r.indexOf(t);s!==-1&&r.splice(s,1)}}dispatchEvent(e){let t=this._listeners;if(t===void 0)return;let n=t[e.type];if(n!==void 0){e.target=this;let r=n.slice(0);for(let s=0,a=r.length;s<a;s++)r[s].call(this,e);e.target=null}}},dn=["00","01","02","03","04","05","06","07","08","09","0a","0b","0c","0d","0e","0f","10","11","12","13","14","15","16","17","18","19","1a","1b","1c","1d","1e","1f","20","21","22","23","24","25","26","27","28","29","2a","2b","2c","2d","2e","2f","30","31","32","33","34","35","36","37","38","39","3a","3b","3c","3d","3e","3f","40","41","42","43","44","45","46","47","48","49","4a","4b","4c","4d","4e","4f","50","51","52","53","54","55","56","57","58","59","5a","5b","5c","5d","5e","5f","60","61","62","63","64","65","66","67","68","69","6a","6b","6c","6d","6e","6f","70","71","72","73","74","75","76","77","78","79","7a","7b","7c","7d","7e","7f","80","81","82","83","84","85","86","87","88","89","8a","8b","8c","8d","8e","8f","90","91","92","93","94","95","96","97","98","99","9a","9b","9c","9d","9e","9f","a0","a1","a2","a3","a4","a5","a6","a7","a8","a9","aa","ab","ac","ad","ae","af","b0","b1","b2","b3","b4","b5","b6","b7","b8","b9","ba","bb","bc","bd","be","bf","c0","c1","c2","c3","c4","c5","c6","c7","c8","c9","ca","cb","cc","cd","ce","cf","d0","d1","d2","d3","d4","d5","d6","d7","d8","d9","da","db","dc","dd","de","df","e0","e1","e2","e3","e4","e5","e6","e7","e8","e9","ea","eb","ec","ed","ee","ef","f0","f1","f2","f3","f4","f5","f6","f7","f8","f9","fa","fb","fc","fd","fe","ff"],Yd=1234567,As=Math.PI/180,Ps=180/Math.PI;function $r(){let i=4294967295*Math.random()|0,e=4294967295*Math.random()|0,t=4294967295*Math.random()|0,n=4294967295*Math.random()|0;return(dn[255&i]+dn[i>>8&255]+dn[i>>16&255]+dn[i>>24&255]+"-"+dn[255&e]+dn[e>>8&255]+"-"+dn[e>>16&15|64]+dn[e>>24&255]+"-"+dn[63&t|128]+dn[t>>8&255]+"-"+dn[t>>16&255]+dn[t>>24&255]+dn[255&n]+dn[n>>8&255]+dn[n>>16&255]+dn[n>>24&255]).toLowerCase()}function ft(i,e,t){return Math.max(e,Math.min(t,i))}function yh(i,e){return(i%e+e)%e}function Ma(i,e,t){return(1-t)*i+t*e}function ws(i,e){switch(e.constructor){case Float32Array:return i;case Uint32Array:return i/4294967295;case Uint16Array:return i/65535;case Uint8Array:return i/255;case Int32Array:return Math.max(i/2147483647,-1);case Int16Array:return Math.max(i/32767,-1);case Int8Array:return Math.max(i/127,-1);default:throw new Error("Invalid component type.")}}function Mn(i,e){switch(e.constructor){case Float32Array:return i;case Uint32Array:return Math.round(4294967295*i);case Uint16Array:return Math.round(65535*i);case Uint8Array:return Math.round(255*i);case Int32Array:return Math.round(2147483647*i);case Int16Array:return Math.round(32767*i);case Int8Array:return Math.round(127*i);default:throw new Error("Invalid component type.")}}var gn={DEG2RAD:As,RAD2DEG:Ps,generateUUID:$r,clamp:ft,euclideanModulo:yh,mapLinear:function(i,e,t,n,r){return n+(i-e)*(r-n)/(t-e)},inverseLerp:function(i,e,t){return i!==e?(t-i)/(e-i):0},lerp:Ma,damp:function(i,e,t,n){return Ma(i,e,1-Math.exp(-t*n))},pingpong:function(i,e=1){return e-Math.abs(yh(i,2*e)-e)},smoothstep:function(i,e,t){return i<=e?0:i>=t?1:(i=(i-e)/(t-e))*i*(3-2*i)},smootherstep:function(i,e,t){return i<=e?0:i>=t?1:(i=(i-e)/(t-e))*i*i*(i*(6*i-15)+10)},randInt:function(i,e){return i+Math.floor(Math.random()*(e-i+1))},randFloat:function(i,e){return i+Math.random()*(e-i)},randFloatSpread:function(i){return i*(.5-Math.random())},seededRandom:function(i){i!==void 0&&(Yd=i);let e=Yd+=1831565813;return e=Math.imul(e^e>>>15,1|e),e^=e+Math.imul(e^e>>>7,61|e),((e^e>>>14)>>>0)/4294967296},degToRad:function(i){return i*As},radToDeg:function(i){return i*Ps},isPowerOfTwo:function(i){return!(i&i-1)&&i!==0},ceilPowerOfTwo:function(i){return Math.pow(2,Math.ceil(Math.log(i)/Math.LN2))},floorPowerOfTwo:function(i){return Math.pow(2,Math.floor(Math.log(i)/Math.LN2))},setQuaternionFromProperEuler:function(i,e,t,n,r){let s=Math.cos,a=Math.sin,o=s(t/2),h=a(t/2),c=s((e+n)/2),u=a((e+n)/2),l=s((e-n)/2),d=a((e-n)/2),p=s((n-e)/2),f=a((n-e)/2);switch(r){case"XYX":i.set(o*u,h*l,h*d,o*c);break;case"YZY":i.set(h*d,o*u,h*l,o*c);break;case"ZXZ":i.set(h*l,h*d,o*u,o*c);break;case"XZX":i.set(o*u,h*f,h*p,o*c);break;case"YXY":i.set(h*p,o*u,h*f,o*c);break;case"ZYZ":i.set(h*f,h*p,o*u,o*c);break;default:console.warn("THREE.MathUtils: .setQuaternionFromProperEuler() encountered an unknown order: "+r)}},normalize:Mn,denormalize:ws},ge=class i{constructor(e=0,t=0){i.prototype.isVector2=!0,this.x=e,this.y=t}get width(){return this.x}set width(e){this.x=e}get height(){return this.y}set height(e){this.y=e}set(e,t){return this.x=e,this.y=t,this}setScalar(e){return this.x=e,this.y=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;default:throw new Error("index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;default:throw new Error("index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y)}copy(e){return this.x=e.x,this.y=e.y,this}add(e){return this.x+=e.x,this.y+=e.y,this}addScalar(e){return this.x+=e,this.y+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this}subScalar(e){return this.x-=e,this.y-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this}multiply(e){return this.x*=e.x,this.y*=e.y,this}multiplyScalar(e){return this.x*=e,this.y*=e,this}divide(e){return this.x/=e.x,this.y/=e.y,this}divideScalar(e){return this.multiplyScalar(1/e)}applyMatrix3(e){let t=this.x,n=this.y,r=e.elements;return this.x=r[0]*t+r[3]*n+r[6],this.y=r[1]*t+r[4]*n+r[7],this}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this}clamp(e,t){return this.x=ft(this.x,e.x,t.x),this.y=ft(this.y,e.y,t.y),this}clampScalar(e,t){return this.x=ft(this.x,e,t),this.y=ft(this.y,e,t),this}clampLength(e,t){let n=this.length();return this.divideScalar(n||1).multiplyScalar(ft(n,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this}negate(){return this.x=-this.x,this.y=-this.y,this}dot(e){return this.x*e.x+this.y*e.y}cross(e){return this.x*e.y-this.y*e.x}lengthSq(){return this.x*this.x+this.y*this.y}length(){return Math.sqrt(this.x*this.x+this.y*this.y)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)}normalize(){return this.divideScalar(this.length()||1)}angle(){return Math.atan2(-this.y,-this.x)+Math.PI}angleTo(e){let t=Math.sqrt(this.lengthSq()*e.lengthSq());if(t===0)return Math.PI/2;let n=this.dot(e)/t;return Math.acos(ft(n,-1,1))}distanceTo(e){return Math.sqrt(this.distanceToSquared(e))}distanceToSquared(e){let t=this.x-e.x,n=this.y-e.y;return t*t+n*n}manhattanDistanceTo(e){return Math.abs(this.x-e.x)+Math.abs(this.y-e.y)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this}lerpVectors(e,t,n){return this.x=e.x+(t.x-e.x)*n,this.y=e.y+(t.y-e.y)*n,this}equals(e){return e.x===this.x&&e.y===this.y}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this}rotateAround(e,t){let n=Math.cos(t),r=Math.sin(t),s=this.x-e.x,a=this.y-e.y;return this.x=s*n-a*r+e.x,this.y=s*r+a*n+e.y,this}random(){return this.x=Math.random(),this.y=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y}},Ut=class{constructor(e=0,t=0,n=0,r=1){this.isQuaternion=!0,this._x=e,this._y=t,this._z=n,this._w=r}static slerpFlat(e,t,n,r,s,a,o){let h=n[r+0],c=n[r+1],u=n[r+2],l=n[r+3],d=s[a+0],p=s[a+1],f=s[a+2],g=s[a+3];if(o===0)return e[t+0]=h,e[t+1]=c,e[t+2]=u,void(e[t+3]=l);if(o===1)return e[t+0]=d,e[t+1]=p,e[t+2]=f,void(e[t+3]=g);if(l!==g||h!==d||c!==p||u!==f){let m=1-o,x=h*d+c*p+u*f+l*g,v=x>=0?1:-1,y=1-x*x;if(y>Number.EPSILON){let w=Math.sqrt(y),I=Math.atan2(w,x*v);m=Math.sin(m*I)/w,o=Math.sin(o*I)/w}let S=o*v;if(h=h*m+d*S,c=c*m+p*S,u=u*m+f*S,l=l*m+g*S,m===1-o){let w=1/Math.sqrt(h*h+c*c+u*u+l*l);h*=w,c*=w,u*=w,l*=w}}e[t]=h,e[t+1]=c,e[t+2]=u,e[t+3]=l}static multiplyQuaternionsFlat(e,t,n,r,s,a){let o=n[r],h=n[r+1],c=n[r+2],u=n[r+3],l=s[a],d=s[a+1],p=s[a+2],f=s[a+3];return e[t]=o*f+u*l+h*p-c*d,e[t+1]=h*f+u*d+c*l-o*p,e[t+2]=c*f+u*p+o*d-h*l,e[t+3]=u*f-o*l-h*d-c*p,e}get x(){return this._x}set x(e){this._x=e,this._onChangeCallback()}get y(){return this._y}set y(e){this._y=e,this._onChangeCallback()}get z(){return this._z}set z(e){this._z=e,this._onChangeCallback()}get w(){return this._w}set w(e){this._w=e,this._onChangeCallback()}set(e,t,n,r){return this._x=e,this._y=t,this._z=n,this._w=r,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._w)}copy(e){return this._x=e.x,this._y=e.y,this._z=e.z,this._w=e.w,this._onChangeCallback(),this}setFromEuler(e,t=!0){let n=e._x,r=e._y,s=e._z,a=e._order,o=Math.cos,h=Math.sin,c=o(n/2),u=o(r/2),l=o(s/2),d=h(n/2),p=h(r/2),f=h(s/2);switch(a){case"XYZ":this._x=d*u*l+c*p*f,this._y=c*p*l-d*u*f,this._z=c*u*f+d*p*l,this._w=c*u*l-d*p*f;break;case"YXZ":this._x=d*u*l+c*p*f,this._y=c*p*l-d*u*f,this._z=c*u*f-d*p*l,this._w=c*u*l+d*p*f;break;case"ZXY":this._x=d*u*l-c*p*f,this._y=c*p*l+d*u*f,this._z=c*u*f+d*p*l,this._w=c*u*l-d*p*f;break;case"ZYX":this._x=d*u*l-c*p*f,this._y=c*p*l+d*u*f,this._z=c*u*f-d*p*l,this._w=c*u*l+d*p*f;break;case"YZX":this._x=d*u*l+c*p*f,this._y=c*p*l+d*u*f,this._z=c*u*f-d*p*l,this._w=c*u*l-d*p*f;break;case"XZY":this._x=d*u*l-c*p*f,this._y=c*p*l-d*u*f,this._z=c*u*f+d*p*l,this._w=c*u*l+d*p*f;break;default:console.warn("THREE.Quaternion: .setFromEuler() encountered an unknown order: "+a)}return t===!0&&this._onChangeCallback(),this}setFromAxisAngle(e,t){let n=t/2,r=Math.sin(n);return this._x=e.x*r,this._y=e.y*r,this._z=e.z*r,this._w=Math.cos(n),this._onChangeCallback(),this}setFromRotationMatrix(e){let t=e.elements,n=t[0],r=t[4],s=t[8],a=t[1],o=t[5],h=t[9],c=t[2],u=t[6],l=t[10],d=n+o+l;if(d>0){let p=.5/Math.sqrt(d+1);this._w=.25/p,this._x=(u-h)*p,this._y=(s-c)*p,this._z=(a-r)*p}else if(n>o&&n>l){let p=2*Math.sqrt(1+n-o-l);this._w=(u-h)/p,this._x=.25*p,this._y=(r+a)/p,this._z=(s+c)/p}else if(o>l){let p=2*Math.sqrt(1+o-n-l);this._w=(s-c)/p,this._x=(r+a)/p,this._y=.25*p,this._z=(h+u)/p}else{let p=2*Math.sqrt(1+l-n-o);this._w=(a-r)/p,this._x=(s+c)/p,this._y=(h+u)/p,this._z=.25*p}return this._onChangeCallback(),this}setFromUnitVectors(e,t){let n=e.dot(t)+1;return n<1e-8?(n=0,Math.abs(e.x)>Math.abs(e.z)?(this._x=-e.y,this._y=e.x,this._z=0,this._w=n):(this._x=0,this._y=-e.z,this._z=e.y,this._w=n)):(this._x=e.y*t.z-e.z*t.y,this._y=e.z*t.x-e.x*t.z,this._z=e.x*t.y-e.y*t.x,this._w=n),this.normalize()}angleTo(e){return 2*Math.acos(Math.abs(ft(this.dot(e),-1,1)))}rotateTowards(e,t){let n=this.angleTo(e);if(n===0)return this;let r=Math.min(1,t/n);return this.slerp(e,r),this}identity(){return this.set(0,0,0,1)}invert(){return this.conjugate()}conjugate(){return this._x*=-1,this._y*=-1,this._z*=-1,this._onChangeCallback(),this}dot(e){return this._x*e._x+this._y*e._y+this._z*e._z+this._w*e._w}lengthSq(){return this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w}length(){return Math.sqrt(this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w)}normalize(){let e=this.length();return e===0?(this._x=0,this._y=0,this._z=0,this._w=1):(e=1/e,this._x=this._x*e,this._y=this._y*e,this._z=this._z*e,this._w=this._w*e),this._onChangeCallback(),this}multiply(e){return this.multiplyQuaternions(this,e)}premultiply(e){return this.multiplyQuaternions(e,this)}multiplyQuaternions(e,t){let n=e._x,r=e._y,s=e._z,a=e._w,o=t._x,h=t._y,c=t._z,u=t._w;return this._x=n*u+a*o+r*c-s*h,this._y=r*u+a*h+s*o-n*c,this._z=s*u+a*c+n*h-r*o,this._w=a*u-n*o-r*h-s*c,this._onChangeCallback(),this}slerp(e,t){if(t===0)return this;if(t===1)return this.copy(e);let n=this._x,r=this._y,s=this._z,a=this._w,o=a*e._w+n*e._x+r*e._y+s*e._z;if(o<0?(this._w=-e._w,this._x=-e._x,this._y=-e._y,this._z=-e._z,o=-o):this.copy(e),o>=1)return this._w=a,this._x=n,this._y=r,this._z=s,this;let h=1-o*o;if(h<=Number.EPSILON){let p=1-t;return this._w=p*a+t*this._w,this._x=p*n+t*this._x,this._y=p*r+t*this._y,this._z=p*s+t*this._z,this.normalize(),this}let c=Math.sqrt(h),u=Math.atan2(c,o),l=Math.sin((1-t)*u)/c,d=Math.sin(t*u)/c;return this._w=a*l+this._w*d,this._x=n*l+this._x*d,this._y=r*l+this._y*d,this._z=s*l+this._z*d,this._onChangeCallback(),this}slerpQuaternions(e,t,n){return this.copy(e).slerp(t,n)}random(){let e=2*Math.PI*Math.random(),t=2*Math.PI*Math.random(),n=Math.random(),r=Math.sqrt(1-n),s=Math.sqrt(n);return this.set(r*Math.sin(e),r*Math.cos(e),s*Math.sin(t),s*Math.cos(t))}equals(e){return e._x===this._x&&e._y===this._y&&e._z===this._z&&e._w===this._w}fromArray(e,t=0){return this._x=e[t],this._y=e[t+1],this._z=e[t+2],this._w=e[t+3],this._onChangeCallback(),this}toArray(e=[],t=0){return e[t]=this._x,e[t+1]=this._y,e[t+2]=this._z,e[t+3]=this._w,e}fromBufferAttribute(e,t){return this._x=e.getX(t),this._y=e.getY(t),this._z=e.getZ(t),this._w=e.getW(t),this._onChangeCallback(),this}toJSON(){return this.toArray()}_onChange(e){return this._onChangeCallback=e,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._w}},R=class i{constructor(e=0,t=0,n=0){i.prototype.isVector3=!0,this.x=e,this.y=t,this.z=n}set(e,t,n){return n===void 0&&(n=this.z),this.x=e,this.y=t,this.z=n,this}setScalar(e){return this.x=e,this.y=e,this.z=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setZ(e){return this.z=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;case 2:this.z=t;break;default:throw new Error("index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;case 2:return this.z;default:throw new Error("index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y,this.z)}copy(e){return this.x=e.x,this.y=e.y,this.z=e.z,this}add(e){return this.x+=e.x,this.y+=e.y,this.z+=e.z,this}addScalar(e){return this.x+=e,this.y+=e,this.z+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this.z=e.z+t.z,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this.z+=e.z*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this.z-=e.z,this}subScalar(e){return this.x-=e,this.y-=e,this.z-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this.z=e.z-t.z,this}multiply(e){return this.x*=e.x,this.y*=e.y,this.z*=e.z,this}multiplyScalar(e){return this.x*=e,this.y*=e,this.z*=e,this}multiplyVectors(e,t){return this.x=e.x*t.x,this.y=e.y*t.y,this.z=e.z*t.z,this}applyEuler(e){return this.applyQuaternion(Jd.setFromEuler(e))}applyAxisAngle(e,t){return this.applyQuaternion(Jd.setFromAxisAngle(e,t))}applyMatrix3(e){let t=this.x,n=this.y,r=this.z,s=e.elements;return this.x=s[0]*t+s[3]*n+s[6]*r,this.y=s[1]*t+s[4]*n+s[7]*r,this.z=s[2]*t+s[5]*n+s[8]*r,this}applyNormalMatrix(e){return this.applyMatrix3(e).normalize()}applyMatrix4(e){let t=this.x,n=this.y,r=this.z,s=e.elements,a=1/(s[3]*t+s[7]*n+s[11]*r+s[15]);return this.x=(s[0]*t+s[4]*n+s[8]*r+s[12])*a,this.y=(s[1]*t+s[5]*n+s[9]*r+s[13])*a,this.z=(s[2]*t+s[6]*n+s[10]*r+s[14])*a,this}applyQuaternion(e){let t=this.x,n=this.y,r=this.z,s=e.x,a=e.y,o=e.z,h=e.w,c=2*(a*r-o*n),u=2*(o*t-s*r),l=2*(s*n-a*t);return this.x=t+h*c+a*l-o*u,this.y=n+h*u+o*c-s*l,this.z=r+h*l+s*u-a*c,this}project(e){return this.applyMatrix4(e.matrixWorldInverse).applyMatrix4(e.projectionMatrix)}unproject(e){return this.applyMatrix4(e.projectionMatrixInverse).applyMatrix4(e.matrixWorld)}transformDirection(e){let t=this.x,n=this.y,r=this.z,s=e.elements;return this.x=s[0]*t+s[4]*n+s[8]*r,this.y=s[1]*t+s[5]*n+s[9]*r,this.z=s[2]*t+s[6]*n+s[10]*r,this.normalize()}divide(e){return this.x/=e.x,this.y/=e.y,this.z/=e.z,this}divideScalar(e){return this.multiplyScalar(1/e)}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this.z=Math.min(this.z,e.z),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this.z=Math.max(this.z,e.z),this}clamp(e,t){return this.x=ft(this.x,e.x,t.x),this.y=ft(this.y,e.y,t.y),this.z=ft(this.z,e.z,t.z),this}clampScalar(e,t){return this.x=ft(this.x,e,t),this.y=ft(this.y,e,t),this.z=ft(this.z,e,t),this}clampLength(e,t){let n=this.length();return this.divideScalar(n||1).multiplyScalar(ft(n,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this}dot(e){return this.x*e.x+this.y*e.y+this.z*e.z}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)}normalize(){return this.divideScalar(this.length()||1)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this.z+=(e.z-this.z)*t,this}lerpVectors(e,t,n){return this.x=e.x+(t.x-e.x)*n,this.y=e.y+(t.y-e.y)*n,this.z=e.z+(t.z-e.z)*n,this}cross(e){return this.crossVectors(this,e)}crossVectors(e,t){let n=e.x,r=e.y,s=e.z,a=t.x,o=t.y,h=t.z;return this.x=r*h-s*o,this.y=s*a-n*h,this.z=n*o-r*a,this}projectOnVector(e){let t=e.lengthSq();if(t===0)return this.set(0,0,0);let n=e.dot(this)/t;return this.copy(e).multiplyScalar(n)}projectOnPlane(e){return Gc.copy(this).projectOnVector(e),this.sub(Gc)}reflect(e){return this.sub(Gc.copy(e).multiplyScalar(2*this.dot(e)))}angleTo(e){let t=Math.sqrt(this.lengthSq()*e.lengthSq());if(t===0)return Math.PI/2;let n=this.dot(e)/t;return Math.acos(ft(n,-1,1))}distanceTo(e){return Math.sqrt(this.distanceToSquared(e))}distanceToSquared(e){let t=this.x-e.x,n=this.y-e.y,r=this.z-e.z;return t*t+n*n+r*r}manhattanDistanceTo(e){return Math.abs(this.x-e.x)+Math.abs(this.y-e.y)+Math.abs(this.z-e.z)}setFromSpherical(e){return this.setFromSphericalCoords(e.radius,e.phi,e.theta)}setFromSphericalCoords(e,t,n){let r=Math.sin(t)*e;return this.x=r*Math.sin(n),this.y=Math.cos(t)*e,this.z=r*Math.cos(n),this}setFromCylindrical(e){return this.setFromCylindricalCoords(e.radius,e.theta,e.y)}setFromCylindricalCoords(e,t,n){return this.x=e*Math.sin(t),this.y=n,this.z=e*Math.cos(t),this}setFromMatrixPosition(e){let t=e.elements;return this.x=t[12],this.y=t[13],this.z=t[14],this}setFromMatrixScale(e){let t=this.setFromMatrixColumn(e,0).length(),n=this.setFromMatrixColumn(e,1).length(),r=this.setFromMatrixColumn(e,2).length();return this.x=t,this.y=n,this.z=r,this}setFromMatrixColumn(e,t){return this.fromArray(e.elements,4*t)}setFromMatrix3Column(e,t){return this.fromArray(e.elements,3*t)}setFromEuler(e){return this.x=e._x,this.y=e._y,this.z=e._z,this}setFromColor(e){return this.x=e.r,this.y=e.g,this.z=e.b,this}equals(e){return e.x===this.x&&e.y===this.y&&e.z===this.z}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this.z=e[t+2],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e[t+2]=this.z,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this.z=e.getZ(t),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this}randomDirection(){let e=Math.random()*Math.PI*2,t=2*Math.random()-1,n=Math.sqrt(1-t*t);return this.x=n*Math.cos(e),this.y=t,this.z=n*Math.sin(e),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z}},Gc=new R,Jd=new Ut,lt=class i{constructor(e,t,n,r,s,a,o,h,c){i.prototype.isMatrix3=!0,this.elements=[1,0,0,0,1,0,0,0,1],e!==void 0&&this.set(e,t,n,r,s,a,o,h,c)}set(e,t,n,r,s,a,o,h,c){let u=this.elements;return u[0]=e,u[1]=r,u[2]=o,u[3]=t,u[4]=s,u[5]=h,u[6]=n,u[7]=a,u[8]=c,this}identity(){return this.set(1,0,0,0,1,0,0,0,1),this}copy(e){let t=this.elements,n=e.elements;return t[0]=n[0],t[1]=n[1],t[2]=n[2],t[3]=n[3],t[4]=n[4],t[5]=n[5],t[6]=n[6],t[7]=n[7],t[8]=n[8],this}extractBasis(e,t,n){return e.setFromMatrix3Column(this,0),t.setFromMatrix3Column(this,1),n.setFromMatrix3Column(this,2),this}setFromMatrix4(e){let t=e.elements;return this.set(t[0],t[4],t[8],t[1],t[5],t[9],t[2],t[6],t[10]),this}multiply(e){return this.multiplyMatrices(this,e)}premultiply(e){return this.multiplyMatrices(e,this)}multiplyMatrices(e,t){let n=e.elements,r=t.elements,s=this.elements,a=n[0],o=n[3],h=n[6],c=n[1],u=n[4],l=n[7],d=n[2],p=n[5],f=n[8],g=r[0],m=r[3],x=r[6],v=r[1],y=r[4],S=r[7],w=r[2],I=r[5],N=r[8];return s[0]=a*g+o*v+h*w,s[3]=a*m+o*y+h*I,s[6]=a*x+o*S+h*N,s[1]=c*g+u*v+l*w,s[4]=c*m+u*y+l*I,s[7]=c*x+u*S+l*N,s[2]=d*g+p*v+f*w,s[5]=d*m+p*y+f*I,s[8]=d*x+p*S+f*N,this}multiplyScalar(e){let t=this.elements;return t[0]*=e,t[3]*=e,t[6]*=e,t[1]*=e,t[4]*=e,t[7]*=e,t[2]*=e,t[5]*=e,t[8]*=e,this}determinant(){let e=this.elements,t=e[0],n=e[1],r=e[2],s=e[3],a=e[4],o=e[5],h=e[6],c=e[7],u=e[8];return t*a*u-t*o*c-n*s*u+n*o*h+r*s*c-r*a*h}invert(){let e=this.elements,t=e[0],n=e[1],r=e[2],s=e[3],a=e[4],o=e[5],h=e[6],c=e[7],u=e[8],l=u*a-o*c,d=o*h-u*s,p=c*s-a*h,f=t*l+n*d+r*p;if(f===0)return this.set(0,0,0,0,0,0,0,0,0);let g=1/f;return e[0]=l*g,e[1]=(r*c-u*n)*g,e[2]=(o*n-r*a)*g,e[3]=d*g,e[4]=(u*t-r*h)*g,e[5]=(r*s-o*t)*g,e[6]=p*g,e[7]=(n*h-c*t)*g,e[8]=(a*t-n*s)*g,this}transpose(){let e,t=this.elements;return e=t[1],t[1]=t[3],t[3]=e,e=t[2],t[2]=t[6],t[6]=e,e=t[5],t[5]=t[7],t[7]=e,this}getNormalMatrix(e){return this.setFromMatrix4(e).invert().transpose()}transposeIntoArray(e){let t=this.elements;return e[0]=t[0],e[1]=t[3],e[2]=t[6],e[3]=t[1],e[4]=t[4],e[5]=t[7],e[6]=t[2],e[7]=t[5],e[8]=t[8],this}setUvTransform(e,t,n,r,s,a,o){let h=Math.cos(s),c=Math.sin(s);return this.set(n*h,n*c,-n*(h*a+c*o)+a+e,-r*c,r*h,-r*(-c*a+h*o)+o+t,0,0,1),this}scale(e,t){return this.premultiply(Vc.makeScale(e,t)),this}rotate(e){return this.premultiply(Vc.makeRotation(-e)),this}translate(e,t){return this.premultiply(Vc.makeTranslation(e,t)),this}makeTranslation(e,t){return e.isVector2?this.set(1,0,e.x,0,1,e.y,0,0,1):this.set(1,0,e,0,1,t,0,0,1),this}makeRotation(e){let t=Math.cos(e),n=Math.sin(e);return this.set(t,-n,0,n,t,0,0,0,1),this}makeScale(e,t){return this.set(e,0,0,0,t,0,0,0,1),this}equals(e){let t=this.elements,n=e.elements;for(let r=0;r<9;r++)if(t[r]!==n[r])return!1;return!0}fromArray(e,t=0){for(let n=0;n<9;n++)this.elements[n]=e[n+t];return this}toArray(e=[],t=0){let n=this.elements;return e[t]=n[0],e[t+1]=n[1],e[t+2]=n[2],e[t+3]=n[3],e[t+4]=n[4],e[t+5]=n[5],e[t+6]=n[6],e[t+7]=n[7],e[t+8]=n[8],e}clone(){return new this.constructor().fromArray(this.elements)}},Vc=new lt;function gu(i){for(let e=i.length-1;e>=0;--e)if(i[e]>=65535)return!0;return!1}function Is(i){return document.createElementNS("http://www.w3.org/1999/xhtml",i)}function yf(){let i=Is("canvas");return i.style.display="block",i}var Zd={};function Ls(i){i in Zd||(Zd[i]=!0,console.warn(i))}function _f(i,e,t){return new Promise(function(n,r){setTimeout(function s(){switch(i.clientWaitSync(e,i.SYNC_FLUSH_COMMANDS_BIT,0)){case i.WAIT_FAILED:r();break;case i.TIMEOUT_EXPIRED:setTimeout(s,t);break;default:n()}},t)})}var Kd=new lt().set(.4123908,.3575843,.1804808,.212639,.7151687,.0721923,.0193308,.1191948,.9505322),$d=new lt().set(3.2409699,-1.5373832,-.4986108,-.9692436,1.8759675,.0415551,.0556301,-.203977,1.0569715);function $0(){let i={enabled:!0,workingColorSpace:Vr,spaces:{},convert:function(r,s,a){return this.enabled!==!1&&s!==a&&s&&a&&(this.spaces[s].transfer===Mt&&(r.r=Vi(r.r),r.g=Vi(r.g),r.b=Vi(r.b)),this.spaces[s].primaries!==this.spaces[a].primaries&&(r.applyMatrix3(this.spaces[s].toXYZ),r.applyMatrix3(this.spaces[a].fromXYZ)),this.spaces[a].transfer===Mt&&(r.r=Rs(r.r),r.g=Rs(r.g),r.b=Rs(r.b))),r},workingToColorSpace:function(r,s){return this.convert(r,this.workingColorSpace,s)},colorSpaceToWorking:function(r,s){return this.convert(r,s,this.workingColorSpace)},getPrimaries:function(r){return this.spaces[r].primaries},getTransfer:function(r){return r===""?Ea:this.spaces[r].transfer},getToneMappingMode:function(r){return this.spaces[r].outputColorSpaceConfig.toneMappingMode||"standard"},getLuminanceCoefficients:function(r,s=this.workingColorSpace){return r.fromArray(this.spaces[s].luminanceCoefficients)},define:function(r){Object.assign(this.spaces,r)},_getMatrix:function(r,s,a){return r.copy(this.spaces[s].toXYZ).multiply(this.spaces[a].fromXYZ)},_getDrawingBufferColorSpace:function(r){return this.spaces[r].outputColorSpaceConfig.drawingBufferColorSpace},_getUnpackColorSpace:function(r=this.workingColorSpace){return this.spaces[r].workingColorSpaceConfig.unpackColorSpace},fromWorkingColorSpace:function(r,s){return Ls("THREE.ColorManagement: .fromWorkingColorSpace() has been renamed to .workingToColorSpace()."),i.workingToColorSpace(r,s)},toWorkingColorSpace:function(r,s){return Ls("THREE.ColorManagement: .toWorkingColorSpace() has been renamed to .colorSpaceToWorking()."),i.colorSpaceToWorking(r,s)}},e=[.64,.33,.3,.6,.15,.06],t=[.2126,.7152,.0722],n=[.3127,.329];return i.define({[Vr]:{primaries:e,whitePoint:n,transfer:Ea,toXYZ:Kd,fromXYZ:$d,luminanceCoefficients:t,workingColorSpaceConfig:{unpackColorSpace:Lt},outputColorSpaceConfig:{drawingBufferColorSpace:Lt}},[Lt]:{primaries:e,whitePoint:n,transfer:Mt,toXYZ:Kd,fromXYZ:$d,luminanceCoefficients:t,outputColorSpaceConfig:{drawingBufferColorSpace:Lt}}}),i}var yt=$0();function Vi(i){return i<.04045?.0773993808*i:Math.pow(.9478672986*i+.0521327014,2.4)}function Rs(i){return i<.0031308?12.92*i:1.055*Math.pow(i,.41666)-.055}var ps,tl=class{static getDataURL(e,t="image/png"){if(/^data:/i.test(e.src)||typeof HTMLCanvasElement=="undefined")return e.src;let n;if(e instanceof HTMLCanvasElement)n=e;else{ps===void 0&&(ps=Is("canvas")),ps.width=e.width,ps.height=e.height;let r=ps.getContext("2d");e instanceof ImageData?r.putImageData(e,0,0):r.drawImage(e,0,0,e.width,e.height),n=ps}return n.toDataURL(t)}static sRGBToLinear(e){if(typeof HTMLImageElement!="undefined"&&e instanceof HTMLImageElement||typeof HTMLCanvasElement!="undefined"&&e instanceof HTMLCanvasElement||typeof ImageBitmap!="undefined"&&e instanceof ImageBitmap){let t=Is("canvas");t.width=e.width,t.height=e.height;let n=t.getContext("2d");n.drawImage(e,0,0,e.width,e.height);let r=n.getImageData(0,0,e.width,e.height),s=r.data;for(let a=0;a<s.length;a++)s[a]=255*Vi(s[a]/255);return n.putImageData(r,0,0),t}if(e.data){let t=e.data.slice(0);for(let n=0;n<t.length;n++)t instanceof Uint8Array||t instanceof Uint8ClampedArray?t[n]=Math.floor(255*Vi(t[n]/255)):t[n]=Vi(t[n]);return{data:t,width:e.width,height:e.height}}return console.warn("THREE.ImageUtils.sRGBToLinear(): Unsupported image type. No color space conversion applied."),e}},Q0=0,Ds=class{constructor(e=null){this.isSource=!0,Object.defineProperty(this,"id",{value:Q0++}),this.uuid=$r(),this.data=e,this.dataReady=!0,this.version=0}getSize(e){let t=this.data;return typeof HTMLVideoElement!="undefined"&&t instanceof HTMLVideoElement?e.set(t.videoWidth,t.videoHeight,0):t instanceof VideoFrame?e.set(t.displayHeight,t.displayWidth,0):t!==null?e.set(t.width,t.height,t.depth||0):e.set(0,0,0),e}set needsUpdate(e){e===!0&&this.version++}toJSON(e){let t=e===void 0||typeof e=="string";if(!t&&e.images[this.uuid]!==void 0)return e.images[this.uuid];let n={uuid:this.uuid,url:""},r=this.data;if(r!==null){let s;if(Array.isArray(r)){s=[];for(let a=0,o=r.length;a<o;a++)r[a].isDataTexture?s.push(Wc(r[a].image)):s.push(Wc(r[a]))}else s=Wc(r);n.url=s}return t||(e.images[this.uuid]=n),n}};function Wc(i){return typeof HTMLImageElement!="undefined"&&i instanceof HTMLImageElement||typeof HTMLCanvasElement!="undefined"&&i instanceof HTMLCanvasElement||typeof ImageBitmap!="undefined"&&i instanceof ImageBitmap?tl.getDataURL(i):i.data?{data:Array.from(i.data),width:i.width,height:i.height,type:i.data.constructor.name}:(console.warn("THREE.Texture: Unable to serialize Texture."),{})}var eg=0,Xc=new R,fn=class i extends Xi{constructor(e=i.DEFAULT_IMAGE,t=i.DEFAULT_MAPPING,n=1001,r=1001,s=1006,a=1008,o=1023,h=1009,c=i.DEFAULT_ANISOTROPY,u=""){super(),this.isTexture=!0,Object.defineProperty(this,"id",{value:eg++}),this.uuid=$r(),this.name="",this.source=new Ds(e),this.mipmaps=[],this.mapping=t,this.channel=0,this.wrapS=n,this.wrapT=r,this.magFilter=s,this.minFilter=a,this.anisotropy=c,this.format=o,this.internalFormat=null,this.type=h,this.offset=new ge(0,0),this.repeat=new ge(1,1),this.center=new ge(0,0),this.rotation=0,this.matrixAutoUpdate=!0,this.matrix=new lt,this.generateMipmaps=!0,this.premultiplyAlpha=!1,this.flipY=!0,this.unpackAlignment=4,this.colorSpace=u,this.userData={},this.updateRanges=[],this.version=0,this.onUpdate=null,this.renderTarget=null,this.isRenderTargetTexture=!1,this.isArrayTexture=!!(e&&e.depth&&e.depth>1),this.pmremVersion=0}get width(){return this.source.getSize(Xc).x}get height(){return this.source.getSize(Xc).y}get depth(){return this.source.getSize(Xc).z}get image(){return this.source.data}set image(e=null){this.source.data=e}updateMatrix(){this.matrix.setUvTransform(this.offset.x,this.offset.y,this.repeat.x,this.repeat.y,this.rotation,this.center.x,this.center.y)}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}clone(){return new this.constructor().copy(this)}copy(e){return this.name=e.name,this.source=e.source,this.mipmaps=e.mipmaps.slice(0),this.mapping=e.mapping,this.channel=e.channel,this.wrapS=e.wrapS,this.wrapT=e.wrapT,this.magFilter=e.magFilter,this.minFilter=e.minFilter,this.anisotropy=e.anisotropy,this.format=e.format,this.internalFormat=e.internalFormat,this.type=e.type,this.offset.copy(e.offset),this.repeat.copy(e.repeat),this.center.copy(e.center),this.rotation=e.rotation,this.matrixAutoUpdate=e.matrixAutoUpdate,this.matrix.copy(e.matrix),this.generateMipmaps=e.generateMipmaps,this.premultiplyAlpha=e.premultiplyAlpha,this.flipY=e.flipY,this.unpackAlignment=e.unpackAlignment,this.colorSpace=e.colorSpace,this.renderTarget=e.renderTarget,this.isRenderTargetTexture=e.isRenderTargetTexture,this.isArrayTexture=e.isArrayTexture,this.userData=JSON.parse(JSON.stringify(e.userData)),this.needsUpdate=!0,this}setValues(e){for(let t in e){let n=e[t];if(n===void 0){console.warn(`THREE.Texture.setValues(): parameter '${t}' has value of undefined.`);continue}let r=this[t];r!==void 0?r&&n&&r.isVector2&&n.isVector2||r&&n&&r.isVector3&&n.isVector3||r&&n&&r.isMatrix3&&n.isMatrix3?r.copy(n):this[t]=n:console.warn(`THREE.Texture.setValues(): property '${t}' does not exist.`)}}toJSON(e){let t=e===void 0||typeof e=="string";if(!t&&e.textures[this.uuid]!==void 0)return e.textures[this.uuid];let n={metadata:{version:4.7,type:"Texture",generator:"Texture.toJSON"},uuid:this.uuid,name:this.name,image:this.source.toJSON(e).uuid,mapping:this.mapping,channel:this.channel,repeat:[this.repeat.x,this.repeat.y],offset:[this.offset.x,this.offset.y],center:[this.center.x,this.center.y],rotation:this.rotation,wrap:[this.wrapS,this.wrapT],format:this.format,internalFormat:this.internalFormat,type:this.type,colorSpace:this.colorSpace,minFilter:this.minFilter,magFilter:this.magFilter,anisotropy:this.anisotropy,flipY:this.flipY,generateMipmaps:this.generateMipmaps,premultiplyAlpha:this.premultiplyAlpha,unpackAlignment:this.unpackAlignment};return Object.keys(this.userData).length>0&&(n.userData=this.userData),t||(e.textures[this.uuid]=n),n}dispose(){this.dispatchEvent({type:"dispose"})}transformUv(e){if(this.mapping!==Lh)return e;if(e.applyMatrix3(this.matrix),e.x<0||e.x>1)switch(this.wrapS){case Mi:e.x=e.x-Math.floor(e.x);break;case Cs:e.x=e.x<0?0:1;break;case Qo:Math.abs(Math.floor(e.x)%2)===1?e.x=Math.ceil(e.x)-e.x:e.x=e.x-Math.floor(e.x)}if(e.y<0||e.y>1)switch(this.wrapT){case Mi:e.y=e.y-Math.floor(e.y);break;case Cs:e.y=e.y<0?0:1;break;case Qo:Math.abs(Math.floor(e.y)%2)===1?e.y=Math.ceil(e.y)-e.y:e.y=e.y-Math.floor(e.y)}return this.flipY&&(e.y=1-e.y),e}set needsUpdate(e){e===!0&&(this.version++,this.source.needsUpdate=!0)}set needsPMREMUpdate(e){e===!0&&this.pmremVersion++}};fn.DEFAULT_IMAGE=null,fn.DEFAULT_MAPPING=Lh,fn.DEFAULT_ANISOTROPY=1;var bt=class i{constructor(e=0,t=0,n=0,r=1){i.prototype.isVector4=!0,this.x=e,this.y=t,this.z=n,this.w=r}get width(){return this.z}set width(e){this.z=e}get height(){return this.w}set height(e){this.w=e}set(e,t,n,r){return this.x=e,this.y=t,this.z=n,this.w=r,this}setScalar(e){return this.x=e,this.y=e,this.z=e,this.w=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setZ(e){return this.z=e,this}setW(e){return this.w=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;case 2:this.z=t;break;case 3:this.w=t;break;default:throw new Error("index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;case 2:return this.z;case 3:return this.w;default:throw new Error("index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y,this.z,this.w)}copy(e){return this.x=e.x,this.y=e.y,this.z=e.z,this.w=e.w!==void 0?e.w:1,this}add(e){return this.x+=e.x,this.y+=e.y,this.z+=e.z,this.w+=e.w,this}addScalar(e){return this.x+=e,this.y+=e,this.z+=e,this.w+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this.z=e.z+t.z,this.w=e.w+t.w,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this.z+=e.z*t,this.w+=e.w*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this.z-=e.z,this.w-=e.w,this}subScalar(e){return this.x-=e,this.y-=e,this.z-=e,this.w-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this.z=e.z-t.z,this.w=e.w-t.w,this}multiply(e){return this.x*=e.x,this.y*=e.y,this.z*=e.z,this.w*=e.w,this}multiplyScalar(e){return this.x*=e,this.y*=e,this.z*=e,this.w*=e,this}applyMatrix4(e){let t=this.x,n=this.y,r=this.z,s=this.w,a=e.elements;return this.x=a[0]*t+a[4]*n+a[8]*r+a[12]*s,this.y=a[1]*t+a[5]*n+a[9]*r+a[13]*s,this.z=a[2]*t+a[6]*n+a[10]*r+a[14]*s,this.w=a[3]*t+a[7]*n+a[11]*r+a[15]*s,this}divide(e){return this.x/=e.x,this.y/=e.y,this.z/=e.z,this.w/=e.w,this}divideScalar(e){return this.multiplyScalar(1/e)}setAxisAngleFromQuaternion(e){this.w=2*Math.acos(e.w);let t=Math.sqrt(1-e.w*e.w);return t<1e-4?(this.x=1,this.y=0,this.z=0):(this.x=e.x/t,this.y=e.y/t,this.z=e.z/t),this}setAxisAngleFromRotationMatrix(e){let t,n,r,s,h=e.elements,c=h[0],u=h[4],l=h[8],d=h[1],p=h[5],f=h[9],g=h[2],m=h[6],x=h[10];if(Math.abs(u-d)<.01&&Math.abs(l-g)<.01&&Math.abs(f-m)<.01){if(Math.abs(u+d)<.1&&Math.abs(l+g)<.1&&Math.abs(f+m)<.1&&Math.abs(c+p+x-3)<.1)return this.set(1,0,0,0),this;t=Math.PI;let y=(c+1)/2,S=(p+1)/2,w=(x+1)/2,I=(u+d)/4,N=(l+g)/4,F=(f+m)/4;return y>S&&y>w?y<.01?(n=0,r=.707106781,s=.707106781):(n=Math.sqrt(y),r=I/n,s=N/n):S>w?S<.01?(n=.707106781,r=0,s=.707106781):(r=Math.sqrt(S),n=I/r,s=F/r):w<.01?(n=.707106781,r=.707106781,s=0):(s=Math.sqrt(w),n=N/s,r=F/s),this.set(n,r,s,t),this}let v=Math.sqrt((m-f)*(m-f)+(l-g)*(l-g)+(d-u)*(d-u));return Math.abs(v)<.001&&(v=1),this.x=(m-f)/v,this.y=(l-g)/v,this.z=(d-u)/v,this.w=Math.acos((c+p+x-1)/2),this}setFromMatrixPosition(e){let t=e.elements;return this.x=t[12],this.y=t[13],this.z=t[14],this.w=t[15],this}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this.z=Math.min(this.z,e.z),this.w=Math.min(this.w,e.w),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this.z=Math.max(this.z,e.z),this.w=Math.max(this.w,e.w),this}clamp(e,t){return this.x=ft(this.x,e.x,t.x),this.y=ft(this.y,e.y,t.y),this.z=ft(this.z,e.z,t.z),this.w=ft(this.w,e.w,t.w),this}clampScalar(e,t){return this.x=ft(this.x,e,t),this.y=ft(this.y,e,t),this.z=ft(this.z,e,t),this.w=ft(this.w,e,t),this}clampLength(e,t){let n=this.length();return this.divideScalar(n||1).multiplyScalar(ft(n,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this.w=Math.floor(this.w),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this.w=Math.ceil(this.w),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this.w=Math.round(this.w),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this.w=Math.trunc(this.w),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this.w=-this.w,this}dot(e){return this.x*e.x+this.y*e.y+this.z*e.z+this.w*e.w}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)+Math.abs(this.w)}normalize(){return this.divideScalar(this.length()||1)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this.z+=(e.z-this.z)*t,this.w+=(e.w-this.w)*t,this}lerpVectors(e,t,n){return this.x=e.x+(t.x-e.x)*n,this.y=e.y+(t.y-e.y)*n,this.z=e.z+(t.z-e.z)*n,this.w=e.w+(t.w-e.w)*n,this}equals(e){return e.x===this.x&&e.y===this.y&&e.z===this.z&&e.w===this.w}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this.z=e[t+2],this.w=e[t+3],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e[t+2]=this.z,e[t+3]=this.w,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this.z=e.getZ(t),this.w=e.getW(t),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this.w=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z,yield this.w}},nl=class extends Xi{constructor(e=1,t=1,n={}){super(),n=Object.assign({generateMipmaps:!1,internalFormat:null,minFilter:Si,depthBuffer:!0,stencilBuffer:!1,resolveDepthBuffer:!0,resolveStencilBuffer:!0,depthTexture:null,samples:0,count:1,depth:1,multiview:!1},n),this.isRenderTarget=!0,this.width=e,this.height=t,this.depth=n.depth,this.scissor=new bt(0,0,e,t),this.scissorTest=!1,this.viewport=new bt(0,0,e,t);let r={width:e,height:t,depth:n.depth},s=new fn(r);this.textures=[];let a=n.count;for(let o=0;o<a;o++)this.textures[o]=s.clone(),this.textures[o].isRenderTargetTexture=!0,this.textures[o].renderTarget=this;this._setTextureOptions(n),this.depthBuffer=n.depthBuffer,this.stencilBuffer=n.stencilBuffer,this.resolveDepthBuffer=n.resolveDepthBuffer,this.resolveStencilBuffer=n.resolveStencilBuffer,this._depthTexture=null,this.depthTexture=n.depthTexture,this.samples=n.samples,this.multiview=n.multiview}_setTextureOptions(e={}){let t={minFilter:Si,generateMipmaps:!1,flipY:!1,internalFormat:null};e.mapping!==void 0&&(t.mapping=e.mapping),e.wrapS!==void 0&&(t.wrapS=e.wrapS),e.wrapT!==void 0&&(t.wrapT=e.wrapT),e.wrapR!==void 0&&(t.wrapR=e.wrapR),e.magFilter!==void 0&&(t.magFilter=e.magFilter),e.minFilter!==void 0&&(t.minFilter=e.minFilter),e.format!==void 0&&(t.format=e.format),e.type!==void 0&&(t.type=e.type),e.anisotropy!==void 0&&(t.anisotropy=e.anisotropy),e.colorSpace!==void 0&&(t.colorSpace=e.colorSpace),e.flipY!==void 0&&(t.flipY=e.flipY),e.generateMipmaps!==void 0&&(t.generateMipmaps=e.generateMipmaps),e.internalFormat!==void 0&&(t.internalFormat=e.internalFormat);for(let n=0;n<this.textures.length;n++)this.textures[n].setValues(t)}get texture(){return this.textures[0]}set texture(e){this.textures[0]=e}set depthTexture(e){this._depthTexture!==null&&(this._depthTexture.renderTarget=null),e!==null&&(e.renderTarget=this),this._depthTexture=e}get depthTexture(){return this._depthTexture}setSize(e,t,n=1){if(this.width!==e||this.height!==t||this.depth!==n){this.width=e,this.height=t,this.depth=n;for(let r=0,s=this.textures.length;r<s;r++)this.textures[r].image.width=e,this.textures[r].image.height=t,this.textures[r].image.depth=n,this.textures[r].isArrayTexture=this.textures[r].image.depth>1;this.dispose()}this.viewport.set(0,0,e,t),this.scissor.set(0,0,e,t)}clone(){return new this.constructor().copy(this)}copy(e){this.width=e.width,this.height=e.height,this.depth=e.depth,this.scissor.copy(e.scissor),this.scissorTest=e.scissorTest,this.viewport.copy(e.viewport),this.textures.length=0;for(let t=0,n=e.textures.length;t<n;t++){this.textures[t]=e.textures[t].clone(),this.textures[t].isRenderTargetTexture=!0,this.textures[t].renderTarget=this;let r=Object.assign({},e.textures[t].image);this.textures[t].source=new Ds(r)}return this.depthBuffer=e.depthBuffer,this.stencilBuffer=e.stencilBuffer,this.resolveDepthBuffer=e.resolveDepthBuffer,this.resolveStencilBuffer=e.resolveStencilBuffer,e.depthTexture!==null&&(this.depthTexture=e.depthTexture.clone()),this.samples=e.samples,this}dispose(){this.dispatchEvent({type:"dispose"})}},mn=class extends nl{constructor(e=1,t=1,n={}){super(e,t,n),this.isWebGLRenderTarget=!0}},Aa=class extends fn{constructor(e=null,t=1,n=1,r=1){super(null),this.isDataArrayTexture=!0,this.image={data:e,width:t,height:n,depth:r},this.magFilter=bi,this.minFilter=bi,this.wrapR=Cs,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1,this.layerUpdates=new Set}addLayerUpdate(e){this.layerUpdates.add(e)}clearLayerUpdates(){this.layerUpdates.clear()}};var il=class extends fn{constructor(e=null,t=1,n=1,r=1){super(null),this.isData3DTexture=!0,this.image={data:e,width:t,height:n,depth:r},this.magFilter=bi,this.minFilter=bi,this.wrapR=Cs,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}};var Yn=class{constructor(e=new R(1/0,1/0,1/0),t=new R(-1/0,-1/0,-1/0)){this.isBox3=!0,this.min=e,this.max=t}set(e,t){return this.min.copy(e),this.max.copy(t),this}setFromArray(e){this.makeEmpty();for(let t=0,n=e.length;t<n;t+=3)this.expandByPoint(ei.fromArray(e,t));return this}setFromBufferAttribute(e){this.makeEmpty();for(let t=0,n=e.count;t<n;t++)this.expandByPoint(ei.fromBufferAttribute(e,t));return this}setFromPoints(e){this.makeEmpty();for(let t=0,n=e.length;t<n;t++)this.expandByPoint(e[t]);return this}setFromCenterAndSize(e,t){let n=ei.copy(t).multiplyScalar(.5);return this.min.copy(e).sub(n),this.max.copy(e).add(n),this}setFromObject(e,t=!1){return this.makeEmpty(),this.expandByObject(e,t)}clone(){return new this.constructor().copy(this)}copy(e){return this.min.copy(e.min),this.max.copy(e.max),this}makeEmpty(){return this.min.x=this.min.y=this.min.z=1/0,this.max.x=this.max.y=this.max.z=-1/0,this}isEmpty(){return this.max.x<this.min.x||this.max.y<this.min.y||this.max.z<this.min.z}getCenter(e){return this.isEmpty()?e.set(0,0,0):e.addVectors(this.min,this.max).multiplyScalar(.5)}getSize(e){return this.isEmpty()?e.set(0,0,0):e.subVectors(this.max,this.min)}expandByPoint(e){return this.min.min(e),this.max.max(e),this}expandByVector(e){return this.min.sub(e),this.max.add(e),this}expandByScalar(e){return this.min.addScalar(-e),this.max.addScalar(e),this}expandByObject(e,t=!1){e.updateWorldMatrix(!1,!1);let n=e.geometry;if(n!==void 0){let s=n.getAttribute("position");if(t===!0&&s!==void 0&&e.isInstancedMesh!==!0)for(let a=0,o=s.count;a<o;a++)e.isMesh===!0?e.getVertexPosition(a,ei):ei.fromBufferAttribute(s,a),ei.applyMatrix4(e.matrixWorld),this.expandByPoint(ei);else e.boundingBox!==void 0?(e.boundingBox===null&&e.computeBoundingBox(),To.copy(e.boundingBox)):(n.boundingBox===null&&n.computeBoundingBox(),To.copy(n.boundingBox)),To.applyMatrix4(e.matrixWorld),this.union(To)}let r=e.children;for(let s=0,a=r.length;s<a;s++)this.expandByObject(r[s],t);return this}containsPoint(e){return e.x>=this.min.x&&e.x<=this.max.x&&e.y>=this.min.y&&e.y<=this.max.y&&e.z>=this.min.z&&e.z<=this.max.z}containsBox(e){return this.min.x<=e.min.x&&e.max.x<=this.max.x&&this.min.y<=e.min.y&&e.max.y<=this.max.y&&this.min.z<=e.min.z&&e.max.z<=this.max.z}getParameter(e,t){return t.set((e.x-this.min.x)/(this.max.x-this.min.x),(e.y-this.min.y)/(this.max.y-this.min.y),(e.z-this.min.z)/(this.max.z-this.min.z))}intersectsBox(e){return e.max.x>=this.min.x&&e.min.x<=this.max.x&&e.max.y>=this.min.y&&e.min.y<=this.max.y&&e.max.z>=this.min.z&&e.min.z<=this.max.z}intersectsSphere(e){return this.clampPoint(e.center,ei),ei.distanceToSquared(e.center)<=e.radius*e.radius}intersectsPlane(e){let t,n;return e.normal.x>0?(t=e.normal.x*this.min.x,n=e.normal.x*this.max.x):(t=e.normal.x*this.max.x,n=e.normal.x*this.min.x),e.normal.y>0?(t+=e.normal.y*this.min.y,n+=e.normal.y*this.max.y):(t+=e.normal.y*this.max.y,n+=e.normal.y*this.min.y),e.normal.z>0?(t+=e.normal.z*this.min.z,n+=e.normal.z*this.max.z):(t+=e.normal.z*this.max.z,n+=e.normal.z*this.min.z),t<=-e.constant&&n>=-e.constant}intersectsTriangle(e){if(this.isEmpty())return!1;this.getCenter(fa),Eo.subVectors(this.max,fa),fs.subVectors(e.a,fa),ms.subVectors(e.b,fa),gs.subVectors(e.c,fa),pr.subVectors(ms,fs),fr.subVectors(gs,ms),Or.subVectors(fs,gs);let t=[0,-pr.z,pr.y,0,-fr.z,fr.y,0,-Or.z,Or.y,pr.z,0,-pr.x,fr.z,0,-fr.x,Or.z,0,-Or.x,-pr.y,pr.x,0,-fr.y,fr.x,0,-Or.y,Or.x,0];return!!jc(t,fs,ms,gs,Eo)&&(t=[1,0,0,0,1,0,0,0,1],!!jc(t,fs,ms,gs,Eo)&&(wo.crossVectors(pr,fr),t=[wo.x,wo.y,wo.z],jc(t,fs,ms,gs,Eo)))}clampPoint(e,t){return t.copy(e).clamp(this.min,this.max)}distanceToPoint(e){return this.clampPoint(e,ei).distanceTo(e)}getBoundingSphere(e){return this.isEmpty()?e.makeEmpty():(this.getCenter(e.center),e.radius=.5*this.getSize(ei).length()),e}intersect(e){return this.min.max(e.min),this.max.min(e.max),this.isEmpty()&&this.makeEmpty(),this}union(e){return this.min.min(e.min),this.max.max(e.max),this}applyMatrix4(e){return this.isEmpty()||(Bi[0].set(this.min.x,this.min.y,this.min.z).applyMatrix4(e),Bi[1].set(this.min.x,this.min.y,this.max.z).applyMatrix4(e),Bi[2].set(this.min.x,this.max.y,this.min.z).applyMatrix4(e),Bi[3].set(this.min.x,this.max.y,this.max.z).applyMatrix4(e),Bi[4].set(this.max.x,this.min.y,this.min.z).applyMatrix4(e),Bi[5].set(this.max.x,this.min.y,this.max.z).applyMatrix4(e),Bi[6].set(this.max.x,this.max.y,this.min.z).applyMatrix4(e),Bi[7].set(this.max.x,this.max.y,this.max.z).applyMatrix4(e),this.setFromPoints(Bi)),this}translate(e){return this.min.add(e),this.max.add(e),this}equals(e){return e.min.equals(this.min)&&e.max.equals(this.max)}toJSON(){return{min:this.min.toArray(),max:this.max.toArray()}}fromJSON(e){return this.min.fromArray(e.min),this.max.fromArray(e.max),this}},Bi=[new R,new R,new R,new R,new R,new R,new R,new R],ei=new R,To=new Yn,fs=new R,ms=new R,gs=new R,pr=new R,fr=new R,Or=new R,fa=new R,Eo=new R,wo=new R,zr=new R;function jc(i,e,t,n,r){for(let s=0,a=i.length-3;s<=a;s+=3){zr.fromArray(i,s);let o=r.x*Math.abs(zr.x)+r.y*Math.abs(zr.y)+r.z*Math.abs(zr.z),h=e.dot(zr),c=t.dot(zr),u=n.dot(zr);if(Math.max(-Math.max(h,c,u),Math.min(h,c,u))>o)return!1}return!0}var tg=new Yn,ma=new R,qc=new R,Jn=class{constructor(e=new R,t=-1){this.isSphere=!0,this.center=e,this.radius=t}set(e,t){return this.center.copy(e),this.radius=t,this}setFromPoints(e,t){let n=this.center;t!==void 0?n.copy(t):tg.setFromPoints(e).getCenter(n);let r=0;for(let s=0,a=e.length;s<a;s++)r=Math.max(r,n.distanceToSquared(e[s]));return this.radius=Math.sqrt(r),this}copy(e){return this.center.copy(e.center),this.radius=e.radius,this}isEmpty(){return this.radius<0}makeEmpty(){return this.center.set(0,0,0),this.radius=-1,this}containsPoint(e){return e.distanceToSquared(this.center)<=this.radius*this.radius}distanceToPoint(e){return e.distanceTo(this.center)-this.radius}intersectsSphere(e){let t=this.radius+e.radius;return e.center.distanceToSquared(this.center)<=t*t}intersectsBox(e){return e.intersectsSphere(this)}intersectsPlane(e){return Math.abs(e.distanceToPoint(this.center))<=this.radius}clampPoint(e,t){let n=this.center.distanceToSquared(e);return t.copy(e),n>this.radius*this.radius&&(t.sub(this.center).normalize(),t.multiplyScalar(this.radius).add(this.center)),t}getBoundingBox(e){return this.isEmpty()?(e.makeEmpty(),e):(e.set(this.center,this.center),e.expandByScalar(this.radius),e)}applyMatrix4(e){return this.center.applyMatrix4(e),this.radius=this.radius*e.getMaxScaleOnAxis(),this}translate(e){return this.center.add(e),this}expandByPoint(e){if(this.isEmpty())return this.center.copy(e),this.radius=0,this;ma.subVectors(e,this.center);let t=ma.lengthSq();if(t>this.radius*this.radius){let n=Math.sqrt(t),r=.5*(n-this.radius);this.center.addScaledVector(ma,r/n),this.radius+=r}return this}union(e){return e.isEmpty()?this:this.isEmpty()?(this.copy(e),this):(this.center.equals(e.center)===!0?this.radius=Math.max(this.radius,e.radius):(qc.subVectors(e.center,this.center).setLength(e.radius),this.expandByPoint(ma.copy(e.center).add(qc)),this.expandByPoint(ma.copy(e.center).sub(qc))),this)}equals(e){return e.center.equals(this.center)&&e.radius===this.radius}clone(){return new this.constructor().copy(this)}toJSON(){return{radius:this.radius,center:this.center.toArray()}}fromJSON(e){return this.radius=e.radius,this.center.fromArray(e.center),this}},Oi=new R,Yc=new R,Ao=new R,mr=new R,Jc=new R,Ro=new R,Zc=new R,Mr=class{constructor(e=new R,t=new R(0,0,-1)){this.origin=e,this.direction=t}set(e,t){return this.origin.copy(e),this.direction.copy(t),this}copy(e){return this.origin.copy(e.origin),this.direction.copy(e.direction),this}at(e,t){return t.copy(this.origin).addScaledVector(this.direction,e)}lookAt(e){return this.direction.copy(e).sub(this.origin).normalize(),this}recast(e){return this.origin.copy(this.at(e,Oi)),this}closestPointToPoint(e,t){t.subVectors(e,this.origin);let n=t.dot(this.direction);return n<0?t.copy(this.origin):t.copy(this.origin).addScaledVector(this.direction,n)}distanceToPoint(e){return Math.sqrt(this.distanceSqToPoint(e))}distanceSqToPoint(e){let t=Oi.subVectors(e,this.origin).dot(this.direction);return t<0?this.origin.distanceToSquared(e):(Oi.copy(this.origin).addScaledVector(this.direction,t),Oi.distanceToSquared(e))}distanceSqToSegment(e,t,n,r){Yc.copy(e).add(t).multiplyScalar(.5),Ao.copy(t).sub(e).normalize(),mr.copy(this.origin).sub(Yc);let s=.5*e.distanceTo(t),a=-this.direction.dot(Ao),o=mr.dot(this.direction),h=-mr.dot(Ao),c=mr.lengthSq(),u=Math.abs(1-a*a),l,d,p,f;if(u>0)if(l=a*h-o,d=a*o-h,f=s*u,l>=0)if(d>=-f)if(d<=f){let g=1/u;l*=g,d*=g,p=l*(l+a*d+2*o)+d*(a*l+d+2*h)+c}else d=s,l=Math.max(0,-(a*d+o)),p=-l*l+d*(d+2*h)+c;else d=-s,l=Math.max(0,-(a*d+o)),p=-l*l+d*(d+2*h)+c;else d<=-f?(l=Math.max(0,-(-a*s+o)),d=l>0?-s:Math.min(Math.max(-s,-h),s),p=-l*l+d*(d+2*h)+c):d<=f?(l=0,d=Math.min(Math.max(-s,-h),s),p=d*(d+2*h)+c):(l=Math.max(0,-(a*s+o)),d=l>0?s:Math.min(Math.max(-s,-h),s),p=-l*l+d*(d+2*h)+c);else d=a>0?-s:s,l=Math.max(0,-(a*d+o)),p=-l*l+d*(d+2*h)+c;return n&&n.copy(this.origin).addScaledVector(this.direction,l),r&&r.copy(Yc).addScaledVector(Ao,d),p}intersectSphere(e,t){Oi.subVectors(e.center,this.origin);let n=Oi.dot(this.direction),r=Oi.dot(Oi)-n*n,s=e.radius*e.radius;if(r>s)return null;let a=Math.sqrt(s-r),o=n-a,h=n+a;return h<0?null:o<0?this.at(h,t):this.at(o,t)}intersectsSphere(e){return!(e.radius<0)&&this.distanceSqToPoint(e.center)<=e.radius*e.radius}distanceToPlane(e){let t=e.normal.dot(this.direction);if(t===0)return e.distanceToPoint(this.origin)===0?0:null;let n=-(this.origin.dot(e.normal)+e.constant)/t;return n>=0?n:null}intersectPlane(e,t){let n=this.distanceToPlane(e);return n===null?null:this.at(n,t)}intersectsPlane(e){let t=e.distanceToPoint(this.origin);return t===0?!0:e.normal.dot(this.direction)*t<0}intersectBox(e,t){let n,r,s,a,o,h,c=1/this.direction.x,u=1/this.direction.y,l=1/this.direction.z,d=this.origin;return c>=0?(n=(e.min.x-d.x)*c,r=(e.max.x-d.x)*c):(n=(e.max.x-d.x)*c,r=(e.min.x-d.x)*c),u>=0?(s=(e.min.y-d.y)*u,a=(e.max.y-d.y)*u):(s=(e.max.y-d.y)*u,a=(e.min.y-d.y)*u),n>a||s>r?null:((s>n||isNaN(n))&&(n=s),(a<r||isNaN(r))&&(r=a),l>=0?(o=(e.min.z-d.z)*l,h=(e.max.z-d.z)*l):(o=(e.max.z-d.z)*l,h=(e.min.z-d.z)*l),n>h||o>r?null:((o>n||n!=n)&&(n=o),(h<r||r!=r)&&(r=h),r<0?null:this.at(n>=0?n:r,t)))}intersectsBox(e){return this.intersectBox(e,Oi)!==null}intersectTriangle(e,t,n,r,s){Jc.subVectors(t,e),Ro.subVectors(n,e),Zc.crossVectors(Jc,Ro);let a,o=this.direction.dot(Zc);if(o>0){if(r)return null;a=1}else{if(!(o<0))return null;a=-1,o=-o}mr.subVectors(this.origin,e);let h=a*this.direction.dot(Ro.crossVectors(mr,Ro));if(h<0)return null;let c=a*this.direction.dot(Jc.cross(mr));if(c<0||h+c>o)return null;let u=-a*mr.dot(Zc);return u<0?null:this.at(u/o,s)}applyMatrix4(e){return this.origin.applyMatrix4(e),this.direction.transformDirection(e),this}equals(e){return e.origin.equals(this.origin)&&e.direction.equals(this.direction)}clone(){return new this.constructor().copy(this)}},qe=class i{constructor(e,t,n,r,s,a,o,h,c,u,l,d,p,f,g,m){i.prototype.isMatrix4=!0,this.elements=[1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1],e!==void 0&&this.set(e,t,n,r,s,a,o,h,c,u,l,d,p,f,g,m)}set(e,t,n,r,s,a,o,h,c,u,l,d,p,f,g,m){let x=this.elements;return x[0]=e,x[4]=t,x[8]=n,x[12]=r,x[1]=s,x[5]=a,x[9]=o,x[13]=h,x[2]=c,x[6]=u,x[10]=l,x[14]=d,x[3]=p,x[7]=f,x[11]=g,x[15]=m,this}identity(){return this.set(1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1),this}clone(){return new i().fromArray(this.elements)}copy(e){let t=this.elements,n=e.elements;return t[0]=n[0],t[1]=n[1],t[2]=n[2],t[3]=n[3],t[4]=n[4],t[5]=n[5],t[6]=n[6],t[7]=n[7],t[8]=n[8],t[9]=n[9],t[10]=n[10],t[11]=n[11],t[12]=n[12],t[13]=n[13],t[14]=n[14],t[15]=n[15],this}copyPosition(e){let t=this.elements,n=e.elements;return t[12]=n[12],t[13]=n[13],t[14]=n[14],this}setFromMatrix3(e){let t=e.elements;return this.set(t[0],t[3],t[6],0,t[1],t[4],t[7],0,t[2],t[5],t[8],0,0,0,0,1),this}extractBasis(e,t,n){return e.setFromMatrixColumn(this,0),t.setFromMatrixColumn(this,1),n.setFromMatrixColumn(this,2),this}makeBasis(e,t,n){return this.set(e.x,t.x,n.x,0,e.y,t.y,n.y,0,e.z,t.z,n.z,0,0,0,0,1),this}extractRotation(e){let t=this.elements,n=e.elements,r=1/vs.setFromMatrixColumn(e,0).length(),s=1/vs.setFromMatrixColumn(e,1).length(),a=1/vs.setFromMatrixColumn(e,2).length();return t[0]=n[0]*r,t[1]=n[1]*r,t[2]=n[2]*r,t[3]=0,t[4]=n[4]*s,t[5]=n[5]*s,t[6]=n[6]*s,t[7]=0,t[8]=n[8]*a,t[9]=n[9]*a,t[10]=n[10]*a,t[11]=0,t[12]=0,t[13]=0,t[14]=0,t[15]=1,this}makeRotationFromEuler(e){let t=this.elements,n=e.x,r=e.y,s=e.z,a=Math.cos(n),o=Math.sin(n),h=Math.cos(r),c=Math.sin(r),u=Math.cos(s),l=Math.sin(s);if(e.order==="XYZ"){let d=a*u,p=a*l,f=o*u,g=o*l;t[0]=h*u,t[4]=-h*l,t[8]=c,t[1]=p+f*c,t[5]=d-g*c,t[9]=-o*h,t[2]=g-d*c,t[6]=f+p*c,t[10]=a*h}else if(e.order==="YXZ"){let d=h*u,p=h*l,f=c*u,g=c*l;t[0]=d+g*o,t[4]=f*o-p,t[8]=a*c,t[1]=a*l,t[5]=a*u,t[9]=-o,t[2]=p*o-f,t[6]=g+d*o,t[10]=a*h}else if(e.order==="ZXY"){let d=h*u,p=h*l,f=c*u,g=c*l;t[0]=d-g*o,t[4]=-a*l,t[8]=f+p*o,t[1]=p+f*o,t[5]=a*u,t[9]=g-d*o,t[2]=-a*c,t[6]=o,t[10]=a*h}else if(e.order==="ZYX"){let d=a*u,p=a*l,f=o*u,g=o*l;t[0]=h*u,t[4]=f*c-p,t[8]=d*c+g,t[1]=h*l,t[5]=g*c+d,t[9]=p*c-f,t[2]=-c,t[6]=o*h,t[10]=a*h}else if(e.order==="YZX"){let d=a*h,p=a*c,f=o*h,g=o*c;t[0]=h*u,t[4]=g-d*l,t[8]=f*l+p,t[1]=l,t[5]=a*u,t[9]=-o*u,t[2]=-c*u,t[6]=p*l+f,t[10]=d-g*l}else if(e.order==="XZY"){let d=a*h,p=a*c,f=o*h,g=o*c;t[0]=h*u,t[4]=-l,t[8]=c*u,t[1]=d*l+g,t[5]=a*u,t[9]=p*l-f,t[2]=f*l-p,t[6]=o*u,t[10]=g*l+d}return t[3]=0,t[7]=0,t[11]=0,t[12]=0,t[13]=0,t[14]=0,t[15]=1,this}makeRotationFromQuaternion(e){return this.compose(ng,e,ig)}lookAt(e,t,n){let r=this.elements;return Fn.subVectors(e,t),Fn.lengthSq()===0&&(Fn.z=1),Fn.normalize(),gr.crossVectors(n,Fn),gr.lengthSq()===0&&(Math.abs(n.z)===1?Fn.x+=1e-4:Fn.z+=1e-4,Fn.normalize(),gr.crossVectors(n,Fn)),gr.normalize(),Co.crossVectors(Fn,gr),r[0]=gr.x,r[4]=Co.x,r[8]=Fn.x,r[1]=gr.y,r[5]=Co.y,r[9]=Fn.y,r[2]=gr.z,r[6]=Co.z,r[10]=Fn.z,this}multiply(e){return this.multiplyMatrices(this,e)}premultiply(e){return this.multiplyMatrices(e,this)}multiplyMatrices(e,t){let n=e.elements,r=t.elements,s=this.elements,a=n[0],o=n[4],h=n[8],c=n[12],u=n[1],l=n[5],d=n[9],p=n[13],f=n[2],g=n[6],m=n[10],x=n[14],v=n[3],y=n[7],S=n[11],w=n[15],I=r[0],N=r[4],F=r[8],L=r[12],H=r[1],$=r[5],W=r[9],ne=r[13],j=r[2],re=r[6],Y=r[10],he=r[14],se=r[3],be=r[7],ze=r[11],Fe=r[15];return s[0]=a*I+o*H+h*j+c*se,s[4]=a*N+o*$+h*re+c*be,s[8]=a*F+o*W+h*Y+c*ze,s[12]=a*L+o*ne+h*he+c*Fe,s[1]=u*I+l*H+d*j+p*se,s[5]=u*N+l*$+d*re+p*be,s[9]=u*F+l*W+d*Y+p*ze,s[13]=u*L+l*ne+d*he+p*Fe,s[2]=f*I+g*H+m*j+x*se,s[6]=f*N+g*$+m*re+x*be,s[10]=f*F+g*W+m*Y+x*ze,s[14]=f*L+g*ne+m*he+x*Fe,s[3]=v*I+y*H+S*j+w*se,s[7]=v*N+y*$+S*re+w*be,s[11]=v*F+y*W+S*Y+w*ze,s[15]=v*L+y*ne+S*he+w*Fe,this}multiplyScalar(e){let t=this.elements;return t[0]*=e,t[4]*=e,t[8]*=e,t[12]*=e,t[1]*=e,t[5]*=e,t[9]*=e,t[13]*=e,t[2]*=e,t[6]*=e,t[10]*=e,t[14]*=e,t[3]*=e,t[7]*=e,t[11]*=e,t[15]*=e,this}determinant(){let e=this.elements,t=e[0],n=e[4],r=e[8],s=e[12],a=e[1],o=e[5],h=e[9],c=e[13],u=e[2],l=e[6],d=e[10],p=e[14];return e[3]*(+s*h*l-r*c*l-s*o*d+n*c*d+r*o*p-n*h*p)+e[7]*(+t*h*p-t*c*d+s*a*d-r*a*p+r*c*u-s*h*u)+e[11]*(+t*c*l-t*o*p-s*a*l+n*a*p+s*o*u-n*c*u)+e[15]*(-r*o*u-t*h*l+t*o*d+r*a*l-n*a*d+n*h*u)}transpose(){let e=this.elements,t;return t=e[1],e[1]=e[4],e[4]=t,t=e[2],e[2]=e[8],e[8]=t,t=e[6],e[6]=e[9],e[9]=t,t=e[3],e[3]=e[12],e[12]=t,t=e[7],e[7]=e[13],e[13]=t,t=e[11],e[11]=e[14],e[14]=t,this}setPosition(e,t,n){let r=this.elements;return e.isVector3?(r[12]=e.x,r[13]=e.y,r[14]=e.z):(r[12]=e,r[13]=t,r[14]=n),this}invert(){let e=this.elements,t=e[0],n=e[1],r=e[2],s=e[3],a=e[4],o=e[5],h=e[6],c=e[7],u=e[8],l=e[9],d=e[10],p=e[11],f=e[12],g=e[13],m=e[14],x=e[15],v=l*m*c-g*d*c+g*h*p-o*m*p-l*h*x+o*d*x,y=f*d*c-u*m*c-f*h*p+a*m*p+u*h*x-a*d*x,S=u*g*c-f*l*c+f*o*p-a*g*p-u*o*x+a*l*x,w=f*l*h-u*g*h-f*o*d+a*g*d+u*o*m-a*l*m,I=t*v+n*y+r*S+s*w;if(I===0)return this.set(0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0);let N=1/I;return e[0]=v*N,e[1]=(g*d*s-l*m*s-g*r*p+n*m*p+l*r*x-n*d*x)*N,e[2]=(o*m*s-g*h*s+g*r*c-n*m*c-o*r*x+n*h*x)*N,e[3]=(l*h*s-o*d*s-l*r*c+n*d*c+o*r*p-n*h*p)*N,e[4]=y*N,e[5]=(u*m*s-f*d*s+f*r*p-t*m*p-u*r*x+t*d*x)*N,e[6]=(f*h*s-a*m*s-f*r*c+t*m*c+a*r*x-t*h*x)*N,e[7]=(a*d*s-u*h*s+u*r*c-t*d*c-a*r*p+t*h*p)*N,e[8]=S*N,e[9]=(f*l*s-u*g*s-f*n*p+t*g*p+u*n*x-t*l*x)*N,e[10]=(a*g*s-f*o*s+f*n*c-t*g*c-a*n*x+t*o*x)*N,e[11]=(u*o*s-a*l*s-u*n*c+t*l*c+a*n*p-t*o*p)*N,e[12]=w*N,e[13]=(u*g*r-f*l*r+f*n*d-t*g*d-u*n*m+t*l*m)*N,e[14]=(f*o*r-a*g*r-f*n*h+t*g*h+a*n*m-t*o*m)*N,e[15]=(a*l*r-u*o*r+u*n*h-t*l*h-a*n*d+t*o*d)*N,this}scale(e){let t=this.elements,n=e.x,r=e.y,s=e.z;return t[0]*=n,t[4]*=r,t[8]*=s,t[1]*=n,t[5]*=r,t[9]*=s,t[2]*=n,t[6]*=r,t[10]*=s,t[3]*=n,t[7]*=r,t[11]*=s,this}getMaxScaleOnAxis(){let e=this.elements,t=e[0]*e[0]+e[1]*e[1]+e[2]*e[2],n=e[4]*e[4]+e[5]*e[5]+e[6]*e[6],r=e[8]*e[8]+e[9]*e[9]+e[10]*e[10];return Math.sqrt(Math.max(t,n,r))}makeTranslation(e,t,n){return e.isVector3?this.set(1,0,0,e.x,0,1,0,e.y,0,0,1,e.z,0,0,0,1):this.set(1,0,0,e,0,1,0,t,0,0,1,n,0,0,0,1),this}makeRotationX(e){let t=Math.cos(e),n=Math.sin(e);return this.set(1,0,0,0,0,t,-n,0,0,n,t,0,0,0,0,1),this}makeRotationY(e){let t=Math.cos(e),n=Math.sin(e);return this.set(t,0,n,0,0,1,0,0,-n,0,t,0,0,0,0,1),this}makeRotationZ(e){let t=Math.cos(e),n=Math.sin(e);return this.set(t,-n,0,0,n,t,0,0,0,0,1,0,0,0,0,1),this}makeRotationAxis(e,t){let n=Math.cos(t),r=Math.sin(t),s=1-n,a=e.x,o=e.y,h=e.z,c=s*a,u=s*o;return this.set(c*a+n,c*o-r*h,c*h+r*o,0,c*o+r*h,u*o+n,u*h-r*a,0,c*h-r*o,u*h+r*a,s*h*h+n,0,0,0,0,1),this}makeScale(e,t,n){return this.set(e,0,0,0,0,t,0,0,0,0,n,0,0,0,0,1),this}makeShear(e,t,n,r,s,a){return this.set(1,n,s,0,e,1,a,0,t,r,1,0,0,0,0,1),this}compose(e,t,n){let r=this.elements,s=t._x,a=t._y,o=t._z,h=t._w,c=s+s,u=a+a,l=o+o,d=s*c,p=s*u,f=s*l,g=a*u,m=a*l,x=o*l,v=h*c,y=h*u,S=h*l,w=n.x,I=n.y,N=n.z;return r[0]=(1-(g+x))*w,r[1]=(p+S)*w,r[2]=(f-y)*w,r[3]=0,r[4]=(p-S)*I,r[5]=(1-(d+x))*I,r[6]=(m+v)*I,r[7]=0,r[8]=(f+y)*N,r[9]=(m-v)*N,r[10]=(1-(d+g))*N,r[11]=0,r[12]=e.x,r[13]=e.y,r[14]=e.z,r[15]=1,this}decompose(e,t,n){let r=this.elements,s=vs.set(r[0],r[1],r[2]).length(),a=vs.set(r[4],r[5],r[6]).length(),o=vs.set(r[8],r[9],r[10]).length();this.determinant()<0&&(s=-s),e.x=r[12],e.y=r[13],e.z=r[14],ti.copy(this);let h=1/s,c=1/a,u=1/o;return ti.elements[0]*=h,ti.elements[1]*=h,ti.elements[2]*=h,ti.elements[4]*=c,ti.elements[5]*=c,ti.elements[6]*=c,ti.elements[8]*=u,ti.elements[9]*=u,ti.elements[10]*=u,t.setFromRotationMatrix(ti),n.x=s,n.y=a,n.z=o,this}makePerspective(e,t,n,r,s,a,o=2e3,h=!1){let c=this.elements,u=2*s/(t-e),l=2*s/(n-r),d=(t+e)/(t-e),p=(n+r)/(n-r),f,g;if(h)f=s/(a-s),g=a*s/(a-s);else if(o===Wi)f=-(a+s)/(a-s),g=-2*a*s/(a-s);else{if(o!==wa)throw new Error("THREE.Matrix4.makePerspective(): Invalid coordinate system: "+o);f=-a/(a-s),g=-a*s/(a-s)}return c[0]=u,c[4]=0,c[8]=d,c[12]=0,c[1]=0,c[5]=l,c[9]=p,c[13]=0,c[2]=0,c[6]=0,c[10]=f,c[14]=g,c[3]=0,c[7]=0,c[11]=-1,c[15]=0,this}makeOrthographic(e,t,n,r,s,a,o=2e3,h=!1){let c=this.elements,u=2/(t-e),l=2/(n-r),d=-(t+e)/(t-e),p=-(n+r)/(n-r),f,g;if(h)f=1/(a-s),g=a/(a-s);else if(o===Wi)f=-2/(a-s),g=-(a+s)/(a-s);else{if(o!==wa)throw new Error("THREE.Matrix4.makeOrthographic(): Invalid coordinate system: "+o);f=-1/(a-s),g=-s/(a-s)}return c[0]=u,c[4]=0,c[8]=0,c[12]=d,c[1]=0,c[5]=l,c[9]=0,c[13]=p,c[2]=0,c[6]=0,c[10]=f,c[14]=g,c[3]=0,c[7]=0,c[11]=0,c[15]=1,this}equals(e){let t=this.elements,n=e.elements;for(let r=0;r<16;r++)if(t[r]!==n[r])return!1;return!0}fromArray(e,t=0){for(let n=0;n<16;n++)this.elements[n]=e[n+t];return this}toArray(e=[],t=0){let n=this.elements;return e[t]=n[0],e[t+1]=n[1],e[t+2]=n[2],e[t+3]=n[3],e[t+4]=n[4],e[t+5]=n[5],e[t+6]=n[6],e[t+7]=n[7],e[t+8]=n[8],e[t+9]=n[9],e[t+10]=n[10],e[t+11]=n[11],e[t+12]=n[12],e[t+13]=n[13],e[t+14]=n[14],e[t+15]=n[15],e}},vs=new R,ti=new qe,ng=new R(0,0,0),ig=new R(1,1,1),gr=new R,Co=new R,Fn=new R,Qd=new qe,ep=new Ut,tn=class i{constructor(e=0,t=0,n=0,r=i.DEFAULT_ORDER){this.isEuler=!0,this._x=e,this._y=t,this._z=n,this._order=r}get x(){return this._x}set x(e){this._x=e,this._onChangeCallback()}get y(){return this._y}set y(e){this._y=e,this._onChangeCallback()}get z(){return this._z}set z(e){this._z=e,this._onChangeCallback()}get order(){return this._order}set order(e){this._order=e,this._onChangeCallback()}set(e,t,n,r=this._order){return this._x=e,this._y=t,this._z=n,this._order=r,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._order)}copy(e){return this._x=e._x,this._y=e._y,this._z=e._z,this._order=e._order,this._onChangeCallback(),this}setFromRotationMatrix(e,t=this._order,n=!0){let r=e.elements,s=r[0],a=r[4],o=r[8],h=r[1],c=r[5],u=r[9],l=r[2],d=r[6],p=r[10];switch(t){case"XYZ":this._y=Math.asin(ft(o,-1,1)),Math.abs(o)<.9999999?(this._x=Math.atan2(-u,p),this._z=Math.atan2(-a,s)):(this._x=Math.atan2(d,c),this._z=0);break;case"YXZ":this._x=Math.asin(-ft(u,-1,1)),Math.abs(u)<.9999999?(this._y=Math.atan2(o,p),this._z=Math.atan2(h,c)):(this._y=Math.atan2(-l,s),this._z=0);break;case"ZXY":this._x=Math.asin(ft(d,-1,1)),Math.abs(d)<.9999999?(this._y=Math.atan2(-l,p),this._z=Math.atan2(-a,c)):(this._y=0,this._z=Math.atan2(h,s));break;case"ZYX":this._y=Math.asin(-ft(l,-1,1)),Math.abs(l)<.9999999?(this._x=Math.atan2(d,p),this._z=Math.atan2(h,s)):(this._x=0,this._z=Math.atan2(-a,c));break;case"YZX":this._z=Math.asin(ft(h,-1,1)),Math.abs(h)<.9999999?(this._x=Math.atan2(-u,c),this._y=Math.atan2(-l,s)):(this._x=0,this._y=Math.atan2(o,p));break;case"XZY":this._z=Math.asin(-ft(a,-1,1)),Math.abs(a)<.9999999?(this._x=Math.atan2(d,c),this._y=Math.atan2(o,s)):(this._x=Math.atan2(-u,p),this._y=0);break;default:console.warn("THREE.Euler: .setFromRotationMatrix() encountered an unknown order: "+t)}return this._order=t,n===!0&&this._onChangeCallback(),this}setFromQuaternion(e,t,n){return Qd.makeRotationFromQuaternion(e),this.setFromRotationMatrix(Qd,t,n)}setFromVector3(e,t=this._order){return this.set(e.x,e.y,e.z,t)}reorder(e){return ep.setFromEuler(this),this.setFromQuaternion(ep,e)}equals(e){return e._x===this._x&&e._y===this._y&&e._z===this._z&&e._order===this._order}fromArray(e){return this._x=e[0],this._y=e[1],this._z=e[2],e[3]!==void 0&&(this._order=e[3]),this._onChangeCallback(),this}toArray(e=[],t=0){return e[t]=this._x,e[t+1]=this._y,e[t+2]=this._z,e[t+3]=this._order,e}_onChange(e){return this._onChangeCallback=e,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._order}};tn.DEFAULT_ORDER="XYZ";var Us=class{constructor(){this.mask=1}set(e){this.mask=1<<e>>>0}enable(e){this.mask|=1<<e}enableAll(){this.mask=-1}toggle(e){this.mask^=1<<e}disable(e){this.mask&=~(1<<e)}disableAll(){this.mask=0}test(e){return(this.mask&e.mask)!==0}isEnabled(e){return!!(this.mask&1<<e)}},rg=0,tp=new R,xs=new Ut,zi=new qe,Po=new R,ga=new R,sg=new R,ag=new Ut,np=new R(1,0,0),ip=new R(0,1,0),rp=new R(0,0,1),sp={type:"added"},og={type:"removed"},ys={type:"childadded",child:null},Kc={type:"childremoved",child:null},on=class i extends Xi{constructor(){super(),this.isObject3D=!0,Object.defineProperty(this,"id",{value:rg++}),this.uuid=$r(),this.name="",this.type="Object3D",this.parent=null,this.children=[],this.up=i.DEFAULT_UP.clone();let e=new R,t=new tn,n=new Ut,r=new R(1,1,1);t._onChange(function(){n.setFromEuler(t,!1)}),n._onChange(function(){t.setFromQuaternion(n,void 0,!1)}),Object.defineProperties(this,{position:{configurable:!0,enumerable:!0,value:e},rotation:{configurable:!0,enumerable:!0,value:t},quaternion:{configurable:!0,enumerable:!0,value:n},scale:{configurable:!0,enumerable:!0,value:r},modelViewMatrix:{value:new qe},normalMatrix:{value:new lt}}),this.matrix=new qe,this.matrixWorld=new qe,this.matrixAutoUpdate=i.DEFAULT_MATRIX_AUTO_UPDATE,this.matrixWorldAutoUpdate=i.DEFAULT_MATRIX_WORLD_AUTO_UPDATE,this.matrixWorldNeedsUpdate=!1,this.layers=new Us,this.visible=!0,this.castShadow=!1,this.receiveShadow=!1,this.frustumCulled=!0,this.renderOrder=0,this.animations=[],this.customDepthMaterial=void 0,this.customDistanceMaterial=void 0,this.userData={}}onBeforeShadow(){}onAfterShadow(){}onBeforeRender(){}onAfterRender(){}applyMatrix4(e){this.matrixAutoUpdate&&this.updateMatrix(),this.matrix.premultiply(e),this.matrix.decompose(this.position,this.quaternion,this.scale)}applyQuaternion(e){return this.quaternion.premultiply(e),this}setRotationFromAxisAngle(e,t){this.quaternion.setFromAxisAngle(e,t)}setRotationFromEuler(e){this.quaternion.setFromEuler(e,!0)}setRotationFromMatrix(e){this.quaternion.setFromRotationMatrix(e)}setRotationFromQuaternion(e){this.quaternion.copy(e)}rotateOnAxis(e,t){return xs.setFromAxisAngle(e,t),this.quaternion.multiply(xs),this}rotateOnWorldAxis(e,t){return xs.setFromAxisAngle(e,t),this.quaternion.premultiply(xs),this}rotateX(e){return this.rotateOnAxis(np,e)}rotateY(e){return this.rotateOnAxis(ip,e)}rotateZ(e){return this.rotateOnAxis(rp,e)}translateOnAxis(e,t){return tp.copy(e).applyQuaternion(this.quaternion),this.position.add(tp.multiplyScalar(t)),this}translateX(e){return this.translateOnAxis(np,e)}translateY(e){return this.translateOnAxis(ip,e)}translateZ(e){return this.translateOnAxis(rp,e)}localToWorld(e){return this.updateWorldMatrix(!0,!1),e.applyMatrix4(this.matrixWorld)}worldToLocal(e){return this.updateWorldMatrix(!0,!1),e.applyMatrix4(zi.copy(this.matrixWorld).invert())}lookAt(e,t,n){e.isVector3?Po.copy(e):Po.set(e,t,n);let r=this.parent;this.updateWorldMatrix(!0,!1),ga.setFromMatrixPosition(this.matrixWorld),this.isCamera||this.isLight?zi.lookAt(ga,Po,this.up):zi.lookAt(Po,ga,this.up),this.quaternion.setFromRotationMatrix(zi),r&&(zi.extractRotation(r.matrixWorld),xs.setFromRotationMatrix(zi),this.quaternion.premultiply(xs.invert()))}add(e){if(arguments.length>1){for(let t=0;t<arguments.length;t++)this.add(arguments[t]);return this}return e===this?(console.error("THREE.Object3D.add: object can't be added as a child of itself.",e),this):(e&&e.isObject3D?(e.removeFromParent(),e.parent=this,this.children.push(e),e.dispatchEvent(sp),ys.child=e,this.dispatchEvent(ys),ys.child=null):console.error("THREE.Object3D.add: object not an instance of THREE.Object3D.",e),this)}remove(e){if(arguments.length>1){for(let n=0;n<arguments.length;n++)this.remove(arguments[n]);return this}let t=this.children.indexOf(e);return t!==-1&&(e.parent=null,this.children.splice(t,1),e.dispatchEvent(og),Kc.child=e,this.dispatchEvent(Kc),Kc.child=null),this}removeFromParent(){let e=this.parent;return e!==null&&e.remove(this),this}clear(){return this.remove(...this.children)}attach(e){return this.updateWorldMatrix(!0,!1),zi.copy(this.matrixWorld).invert(),e.parent!==null&&(e.parent.updateWorldMatrix(!0,!1),zi.multiply(e.parent.matrixWorld)),e.applyMatrix4(zi),e.removeFromParent(),e.parent=this,this.children.push(e),e.updateWorldMatrix(!1,!0),e.dispatchEvent(sp),ys.child=e,this.dispatchEvent(ys),ys.child=null,this}getObjectById(e){return this.getObjectByProperty("id",e)}getObjectByName(e){return this.getObjectByProperty("name",e)}getObjectByProperty(e,t){if(this[e]===t)return this;for(let n=0,r=this.children.length;n<r;n++){let s=this.children[n].getObjectByProperty(e,t);if(s!==void 0)return s}}getObjectsByProperty(e,t,n=[]){this[e]===t&&n.push(this);let r=this.children;for(let s=0,a=r.length;s<a;s++)r[s].getObjectsByProperty(e,t,n);return n}getWorldPosition(e){return this.updateWorldMatrix(!0,!1),e.setFromMatrixPosition(this.matrixWorld)}getWorldQuaternion(e){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(ga,e,sg),e}getWorldScale(e){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(ga,ag,e),e}getWorldDirection(e){this.updateWorldMatrix(!0,!1);let t=this.matrixWorld.elements;return e.set(t[8],t[9],t[10]).normalize()}raycast(){}traverse(e){e(this);let t=this.children;for(let n=0,r=t.length;n<r;n++)t[n].traverse(e)}traverseVisible(e){if(this.visible===!1)return;e(this);let t=this.children;for(let n=0,r=t.length;n<r;n++)t[n].traverseVisible(e)}traverseAncestors(e){let t=this.parent;t!==null&&(e(t),t.traverseAncestors(e))}updateMatrix(){this.matrix.compose(this.position,this.quaternion,this.scale),this.matrixWorldNeedsUpdate=!0}updateMatrixWorld(e){this.matrixAutoUpdate&&this.updateMatrix(),(this.matrixWorldNeedsUpdate||e)&&(this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),this.matrixWorldNeedsUpdate=!1,e=!0);let t=this.children;for(let n=0,r=t.length;n<r;n++)t[n].updateMatrixWorld(e)}updateWorldMatrix(e,t){let n=this.parent;if(e===!0&&n!==null&&n.updateWorldMatrix(!0,!1),this.matrixAutoUpdate&&this.updateMatrix(),this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),t===!0){let r=this.children;for(let s=0,a=r.length;s<a;s++)r[s].updateWorldMatrix(!1,!0)}}toJSON(e){let t=e===void 0||typeof e=="string",n={};t&&(e={geometries:{},materials:{},textures:{},images:{},shapes:{},skeletons:{},animations:{},nodes:{}},n.metadata={version:4.7,type:"Object",generator:"Object3D.toJSON"});let r={};function s(o,h){return o[h.uuid]===void 0&&(o[h.uuid]=h.toJSON(e)),h.uuid}if(r.uuid=this.uuid,r.type=this.type,this.name!==""&&(r.name=this.name),this.castShadow===!0&&(r.castShadow=!0),this.receiveShadow===!0&&(r.receiveShadow=!0),this.visible===!1&&(r.visible=!1),this.frustumCulled===!1&&(r.frustumCulled=!1),this.renderOrder!==0&&(r.renderOrder=this.renderOrder),Object.keys(this.userData).length>0&&(r.userData=this.userData),r.layers=this.layers.mask,r.matrix=this.matrix.toArray(),r.up=this.up.toArray(),this.matrixAutoUpdate===!1&&(r.matrixAutoUpdate=!1),this.isInstancedMesh&&(r.type="InstancedMesh",r.count=this.count,r.instanceMatrix=this.instanceMatrix.toJSON(),this.instanceColor!==null&&(r.instanceColor=this.instanceColor.toJSON())),this.isBatchedMesh&&(r.type="BatchedMesh",r.perObjectFrustumCulled=this.perObjectFrustumCulled,r.sortObjects=this.sortObjects,r.drawRanges=this._drawRanges,r.reservedRanges=this._reservedRanges,r.geometryInfo=this._geometryInfo.map(o=>({...o,boundingBox:o.boundingBox?o.boundingBox.toJSON():void 0,boundingSphere:o.boundingSphere?o.boundingSphere.toJSON():void 0})),r.instanceInfo=this._instanceInfo.map(o=>({...o})),r.availableInstanceIds=this._availableInstanceIds.slice(),r.availableGeometryIds=this._availableGeometryIds.slice(),r.nextIndexStart=this._nextIndexStart,r.nextVertexStart=this._nextVertexStart,r.geometryCount=this._geometryCount,r.maxInstanceCount=this._maxInstanceCount,r.maxVertexCount=this._maxVertexCount,r.maxIndexCount=this._maxIndexCount,r.geometryInitialized=this._geometryInitialized,r.matricesTexture=this._matricesTexture.toJSON(e),r.indirectTexture=this._indirectTexture.toJSON(e),this._colorsTexture!==null&&(r.colorsTexture=this._colorsTexture.toJSON(e)),this.boundingSphere!==null&&(r.boundingSphere=this.boundingSphere.toJSON()),this.boundingBox!==null&&(r.boundingBox=this.boundingBox.toJSON())),this.isScene)this.background&&(this.background.isColor?r.background=this.background.toJSON():this.background.isTexture&&(r.background=this.background.toJSON(e).uuid)),this.environment&&this.environment.isTexture&&this.environment.isRenderTargetTexture!==!0&&(r.environment=this.environment.toJSON(e).uuid);else if(this.isMesh||this.isLine||this.isPoints){r.geometry=s(e.geometries,this.geometry);let o=this.geometry.parameters;if(o!==void 0&&o.shapes!==void 0){let h=o.shapes;if(Array.isArray(h))for(let c=0,u=h.length;c<u;c++){let l=h[c];s(e.shapes,l)}else s(e.shapes,h)}}if(this.isSkinnedMesh&&(r.bindMode=this.bindMode,r.bindMatrix=this.bindMatrix.toArray(),this.skeleton!==void 0&&(s(e.skeletons,this.skeleton),r.skeleton=this.skeleton.uuid)),this.material!==void 0)if(Array.isArray(this.material)){let o=[];for(let h=0,c=this.material.length;h<c;h++)o.push(s(e.materials,this.material[h]));r.material=o}else r.material=s(e.materials,this.material);if(this.children.length>0){r.children=[];for(let o=0;o<this.children.length;o++)r.children.push(this.children[o].toJSON(e).object)}if(this.animations.length>0){r.animations=[];for(let o=0;o<this.animations.length;o++){let h=this.animations[o];r.animations.push(s(e.animations,h))}}if(t){let o=a(e.geometries),h=a(e.materials),c=a(e.textures),u=a(e.images),l=a(e.shapes),d=a(e.skeletons),p=a(e.animations),f=a(e.nodes);o.length>0&&(n.geometries=o),h.length>0&&(n.materials=h),c.length>0&&(n.textures=c),u.length>0&&(n.images=u),l.length>0&&(n.shapes=l),d.length>0&&(n.skeletons=d),p.length>0&&(n.animations=p),f.length>0&&(n.nodes=f)}return n.object=r,n;function a(o){let h=[];for(let c in o){let u=o[c];delete u.metadata,h.push(u)}return h}}clone(e){return new this.constructor().copy(this,e)}copy(e,t=!0){if(this.name=e.name,this.up.copy(e.up),this.position.copy(e.position),this.rotation.order=e.rotation.order,this.quaternion.copy(e.quaternion),this.scale.copy(e.scale),this.matrix.copy(e.matrix),this.matrixWorld.copy(e.matrixWorld),this.matrixAutoUpdate=e.matrixAutoUpdate,this.matrixWorldAutoUpdate=e.matrixWorldAutoUpdate,this.matrixWorldNeedsUpdate=e.matrixWorldNeedsUpdate,this.layers.mask=e.layers.mask,this.visible=e.visible,this.castShadow=e.castShadow,this.receiveShadow=e.receiveShadow,this.frustumCulled=e.frustumCulled,this.renderOrder=e.renderOrder,this.animations=e.animations.slice(),this.userData=JSON.parse(JSON.stringify(e.userData)),t===!0)for(let n=0;n<e.children.length;n++){let r=e.children[n];this.add(r.clone())}return this}};on.DEFAULT_UP=new R(0,1,0),on.DEFAULT_MATRIX_AUTO_UPDATE=!0,on.DEFAULT_MATRIX_WORLD_AUTO_UPDATE=!0;var ni=new R,ki=new R,$c=new R,Hi=new R,_s=new R,Ms=new R,ap=new R,Qc=new R,eh=new R,th=new R,nh=new bt,ih=new bt,rh=new bt,Gi=class i{constructor(e=new R,t=new R,n=new R){this.a=e,this.b=t,this.c=n}static getNormal(e,t,n,r){r.subVectors(n,t),ni.subVectors(e,t),r.cross(ni);let s=r.lengthSq();return s>0?r.multiplyScalar(1/Math.sqrt(s)):r.set(0,0,0)}static getBarycoord(e,t,n,r,s){ni.subVectors(r,t),ki.subVectors(n,t),$c.subVectors(e,t);let a=ni.dot(ni),o=ni.dot(ki),h=ni.dot($c),c=ki.dot(ki),u=ki.dot($c),l=a*c-o*o;if(l===0)return s.set(0,0,0),null;let d=1/l,p=(c*h-o*u)*d,f=(a*u-o*h)*d;return s.set(1-p-f,f,p)}static containsPoint(e,t,n,r){return this.getBarycoord(e,t,n,r,Hi)!==null&&Hi.x>=0&&Hi.y>=0&&Hi.x+Hi.y<=1}static getInterpolation(e,t,n,r,s,a,o,h){return this.getBarycoord(e,t,n,r,Hi)===null?(h.x=0,h.y=0,"z"in h&&(h.z=0),"w"in h&&(h.w=0),null):(h.setScalar(0),h.addScaledVector(s,Hi.x),h.addScaledVector(a,Hi.y),h.addScaledVector(o,Hi.z),h)}static getInterpolatedAttribute(e,t,n,r,s,a){return nh.setScalar(0),ih.setScalar(0),rh.setScalar(0),nh.fromBufferAttribute(e,t),ih.fromBufferAttribute(e,n),rh.fromBufferAttribute(e,r),a.setScalar(0),a.addScaledVector(nh,s.x),a.addScaledVector(ih,s.y),a.addScaledVector(rh,s.z),a}static isFrontFacing(e,t,n,r){return ni.subVectors(n,t),ki.subVectors(e,t),ni.cross(ki).dot(r)<0}set(e,t,n){return this.a.copy(e),this.b.copy(t),this.c.copy(n),this}setFromPointsAndIndices(e,t,n,r){return this.a.copy(e[t]),this.b.copy(e[n]),this.c.copy(e[r]),this}setFromAttributeAndIndices(e,t,n,r){return this.a.fromBufferAttribute(e,t),this.b.fromBufferAttribute(e,n),this.c.fromBufferAttribute(e,r),this}clone(){return new this.constructor().copy(this)}copy(e){return this.a.copy(e.a),this.b.copy(e.b),this.c.copy(e.c),this}getArea(){return ni.subVectors(this.c,this.b),ki.subVectors(this.a,this.b),.5*ni.cross(ki).length()}getMidpoint(e){return e.addVectors(this.a,this.b).add(this.c).multiplyScalar(1/3)}getNormal(e){return i.getNormal(this.a,this.b,this.c,e)}getPlane(e){return e.setFromCoplanarPoints(this.a,this.b,this.c)}getBarycoord(e,t){return i.getBarycoord(e,this.a,this.b,this.c,t)}getInterpolation(e,t,n,r,s){return i.getInterpolation(e,this.a,this.b,this.c,t,n,r,s)}containsPoint(e){return i.containsPoint(e,this.a,this.b,this.c)}isFrontFacing(e){return i.isFrontFacing(this.a,this.b,this.c,e)}intersectsBox(e){return e.intersectsTriangle(this)}closestPointToPoint(e,t){let n=this.a,r=this.b,s=this.c,a,o;_s.subVectors(r,n),Ms.subVectors(s,n),Qc.subVectors(e,n);let h=_s.dot(Qc),c=Ms.dot(Qc);if(h<=0&&c<=0)return t.copy(n);eh.subVectors(e,r);let u=_s.dot(eh),l=Ms.dot(eh);if(u>=0&&l<=u)return t.copy(r);let d=h*l-u*c;if(d<=0&&h>=0&&u<=0)return a=h/(h-u),t.copy(n).addScaledVector(_s,a);th.subVectors(e,s);let p=_s.dot(th),f=Ms.dot(th);if(f>=0&&p<=f)return t.copy(s);let g=p*c-h*f;if(g<=0&&c>=0&&f<=0)return o=c/(c-f),t.copy(n).addScaledVector(Ms,o);let m=u*f-p*l;if(m<=0&&l-u>=0&&p-f>=0)return ap.subVectors(s,r),o=(l-u)/(l-u+(p-f)),t.copy(r).addScaledVector(ap,o);let x=1/(m+g+d);return a=g*x,o=d*x,t.copy(n).addScaledVector(_s,a).addScaledVector(Ms,o)}equals(e){return e.a.equals(this.a)&&e.b.equals(this.b)&&e.c.equals(this.c)}},Mf={aliceblue:15792383,antiquewhite:16444375,aqua:65535,aquamarine:8388564,azure:15794175,beige:16119260,bisque:16770244,black:0,blanchedalmond:16772045,blue:255,blueviolet:9055202,brown:10824234,burlywood:14596231,cadetblue:6266528,chartreuse:8388352,chocolate:13789470,coral:16744272,cornflowerblue:6591981,cornsilk:16775388,crimson:14423100,cyan:65535,darkblue:139,darkcyan:35723,darkgoldenrod:12092939,darkgray:11119017,darkgreen:25600,darkgrey:11119017,darkkhaki:12433259,darkmagenta:9109643,darkolivegreen:5597999,darkorange:16747520,darkorchid:10040012,darkred:9109504,darksalmon:15308410,darkseagreen:9419919,darkslateblue:4734347,darkslategray:3100495,darkslategrey:3100495,darkturquoise:52945,darkviolet:9699539,deeppink:16716947,deepskyblue:49151,dimgray:6908265,dimgrey:6908265,dodgerblue:2003199,firebrick:11674146,floralwhite:16775920,forestgreen:2263842,fuchsia:16711935,gainsboro:14474460,ghostwhite:16316671,gold:16766720,goldenrod:14329120,gray:8421504,green:32768,greenyellow:11403055,grey:8421504,honeydew:15794160,hotpink:16738740,indianred:13458524,indigo:4915330,ivory:16777200,khaki:15787660,lavender:15132410,lavenderblush:16773365,lawngreen:8190976,lemonchiffon:16775885,lightblue:11393254,lightcoral:15761536,lightcyan:14745599,lightgoldenrodyellow:16448210,lightgray:13882323,lightgreen:9498256,lightgrey:13882323,lightpink:16758465,lightsalmon:16752762,lightseagreen:2142890,lightskyblue:8900346,lightslategray:7833753,lightslategrey:7833753,lightsteelblue:11584734,lightyellow:16777184,lime:65280,limegreen:3329330,linen:16445670,magenta:16711935,maroon:8388608,mediumaquamarine:6737322,mediumblue:205,mediumorchid:12211667,mediumpurple:9662683,mediumseagreen:3978097,mediumslateblue:8087790,mediumspringgreen:64154,mediumturquoise:4772300,mediumvioletred:13047173,midnightblue:1644912,mintcream:16121850,mistyrose:16770273,moccasin:16770229,navajowhite:16768685,navy:128,oldlace:16643558,olive:8421376,olivedrab:7048739,orange:16753920,orangered:16729344,orchid:14315734,palegoldenrod:15657130,palegreen:10025880,paleturquoise:11529966,palevioletred:14381203,papayawhip:16773077,peachpuff:16767673,peru:13468991,pink:16761035,plum:14524637,powderblue:11591910,purple:8388736,rebeccapurple:6697881,red:16711680,rosybrown:12357519,royalblue:4286945,saddlebrown:9127187,salmon:16416882,sandybrown:16032864,seagreen:3050327,seashell:16774638,sienna:10506797,silver:12632256,skyblue:8900331,slateblue:6970061,slategray:7372944,slategrey:7372944,snow:16775930,springgreen:65407,steelblue:4620980,tan:13808780,teal:32896,thistle:14204888,tomato:16737095,turquoise:4251856,violet:15631086,wheat:16113331,white:16777215,whitesmoke:16119285,yellow:16776960,yellowgreen:10145074},vr={h:0,s:0,l:0},Io={h:0,s:0,l:0};function sh(i,e,t){return t<0&&(t+=1),t>1&&(t-=1),t<1/6?i+6*(e-i)*t:t<.5?e:t<2/3?i+6*(e-i)*(2/3-t):i}var He=class{constructor(e,t,n){return this.isColor=!0,this.r=1,this.g=1,this.b=1,this.set(e,t,n)}set(e,t,n){if(t===void 0&&n===void 0){let r=e;r&&r.isColor?this.copy(r):typeof r=="number"?this.setHex(r):typeof r=="string"&&this.setStyle(r)}else this.setRGB(e,t,n);return this}setScalar(e){return this.r=e,this.g=e,this.b=e,this}setHex(e,t=Lt){return e=Math.floor(e),this.r=(e>>16&255)/255,this.g=(e>>8&255)/255,this.b=(255&e)/255,yt.colorSpaceToWorking(this,t),this}setRGB(e,t,n,r=yt.workingColorSpace){return this.r=e,this.g=t,this.b=n,yt.colorSpaceToWorking(this,r),this}setHSL(e,t,n,r=yt.workingColorSpace){if(e=yh(e,1),t=ft(t,0,1),n=ft(n,0,1),t===0)this.r=this.g=this.b=n;else{let s=n<=.5?n*(1+t):n+t-n*t,a=2*n-s;this.r=sh(a,s,e+1/3),this.g=sh(a,s,e),this.b=sh(a,s,e-1/3)}return yt.colorSpaceToWorking(this,r),this}setStyle(e,t=Lt){function n(s){s!==void 0&&parseFloat(s)<1&&console.warn("THREE.Color: Alpha component of "+e+" will be ignored.")}let r;if(r=/^(\w+)\(([^\)]*)\)/.exec(e)){let s,a=r[1],o=r[2];switch(a){case"rgb":case"rgba":if(s=/^\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*(?:,\s*(\d*\.?\d+)\s*)?$/.exec(o))return n(s[4]),this.setRGB(Math.min(255,parseInt(s[1],10))/255,Math.min(255,parseInt(s[2],10))/255,Math.min(255,parseInt(s[3],10))/255,t);if(s=/^\s*(\d+)\%\s*,\s*(\d+)\%\s*,\s*(\d+)\%\s*(?:,\s*(\d*\.?\d+)\s*)?$/.exec(o))return n(s[4]),this.setRGB(Math.min(100,parseInt(s[1],10))/100,Math.min(100,parseInt(s[2],10))/100,Math.min(100,parseInt(s[3],10))/100,t);break;case"hsl":case"hsla":if(s=/^\s*(\d*\.?\d+)\s*,\s*(\d*\.?\d+)\%\s*,\s*(\d*\.?\d+)\%\s*(?:,\s*(\d*\.?\d+)\s*)?$/.exec(o))return n(s[4]),this.setHSL(parseFloat(s[1])/360,parseFloat(s[2])/100,parseFloat(s[3])/100,t);break;default:console.warn("THREE.Color: Unknown color model "+e)}}else if(r=/^\#([A-Fa-f\d]+)$/.exec(e)){let s=r[1],a=s.length;if(a===3)return this.setRGB(parseInt(s.charAt(0),16)/15,parseInt(s.charAt(1),16)/15,parseInt(s.charAt(2),16)/15,t);if(a===6)return this.setHex(parseInt(s,16),t);console.warn("THREE.Color: Invalid hex color "+e)}else if(e&&e.length>0)return this.setColorName(e,t);return this}setColorName(e,t=Lt){let n=Mf[e.toLowerCase()];return n!==void 0?this.setHex(n,t):console.warn("THREE.Color: Unknown color "+e),this}clone(){return new this.constructor(this.r,this.g,this.b)}copy(e){return this.r=e.r,this.g=e.g,this.b=e.b,this}copySRGBToLinear(e){return this.r=Vi(e.r),this.g=Vi(e.g),this.b=Vi(e.b),this}copyLinearToSRGB(e){return this.r=Rs(e.r),this.g=Rs(e.g),this.b=Rs(e.b),this}convertSRGBToLinear(){return this.copySRGBToLinear(this),this}convertLinearToSRGB(){return this.copyLinearToSRGB(this),this}getHex(e=Lt){return yt.workingToColorSpace(pn.copy(this),e),65536*Math.round(ft(255*pn.r,0,255))+256*Math.round(ft(255*pn.g,0,255))+Math.round(ft(255*pn.b,0,255))}getHexString(e=Lt){return("000000"+this.getHex(e).toString(16)).slice(-6)}getHSL(e,t=yt.workingColorSpace){yt.workingToColorSpace(pn.copy(this),t);let n=pn.r,r=pn.g,s=pn.b,a=Math.max(n,r,s),o=Math.min(n,r,s),h,c,u=(o+a)/2;if(o===a)h=0,c=0;else{let l=a-o;switch(c=u<=.5?l/(a+o):l/(2-a-o),a){case n:h=(r-s)/l+(r<s?6:0);break;case r:h=(s-n)/l+2;break;case s:h=(n-r)/l+4}h/=6}return e.h=h,e.s=c,e.l=u,e}getRGB(e,t=yt.workingColorSpace){return yt.workingToColorSpace(pn.copy(this),t),e.r=pn.r,e.g=pn.g,e.b=pn.b,e}getStyle(e=Lt){yt.workingToColorSpace(pn.copy(this),e);let t=pn.r,n=pn.g,r=pn.b;return e!==Lt?`color(${e} ${t.toFixed(3)} ${n.toFixed(3)} ${r.toFixed(3)})`:`rgb(${Math.round(255*t)},${Math.round(255*n)},${Math.round(255*r)})`}offsetHSL(e,t,n){return this.getHSL(vr),this.setHSL(vr.h+e,vr.s+t,vr.l+n)}add(e){return this.r+=e.r,this.g+=e.g,this.b+=e.b,this}addColors(e,t){return this.r=e.r+t.r,this.g=e.g+t.g,this.b=e.b+t.b,this}addScalar(e){return this.r+=e,this.g+=e,this.b+=e,this}sub(e){return this.r=Math.max(0,this.r-e.r),this.g=Math.max(0,this.g-e.g),this.b=Math.max(0,this.b-e.b),this}multiply(e){return this.r*=e.r,this.g*=e.g,this.b*=e.b,this}multiplyScalar(e){return this.r*=e,this.g*=e,this.b*=e,this}lerp(e,t){return this.r+=(e.r-this.r)*t,this.g+=(e.g-this.g)*t,this.b+=(e.b-this.b)*t,this}lerpColors(e,t,n){return this.r=e.r+(t.r-e.r)*n,this.g=e.g+(t.g-e.g)*n,this.b=e.b+(t.b-e.b)*n,this}lerpHSL(e,t){this.getHSL(vr),e.getHSL(Io);let n=Ma(vr.h,Io.h,t),r=Ma(vr.s,Io.s,t),s=Ma(vr.l,Io.l,t);return this.setHSL(n,r,s),this}setFromVector3(e){return this.r=e.x,this.g=e.y,this.b=e.z,this}applyMatrix3(e){let t=this.r,n=this.g,r=this.b,s=e.elements;return this.r=s[0]*t+s[3]*n+s[6]*r,this.g=s[1]*t+s[4]*n+s[7]*r,this.b=s[2]*t+s[5]*n+s[8]*r,this}equals(e){return e.r===this.r&&e.g===this.g&&e.b===this.b}fromArray(e,t=0){return this.r=e[t],this.g=e[t+1],this.b=e[t+2],this}toArray(e=[],t=0){return e[t]=this.r,e[t+1]=this.g,e[t+2]=this.b,e}fromBufferAttribute(e,t){return this.r=e.getX(t),this.g=e.getY(t),this.b=e.getZ(t),this}toJSON(){return this.getHex()}*[Symbol.iterator](){yield this.r,yield this.g,yield this.b}},pn=new He;He.NAMES=Mf;var lg=0,ji=class extends Xi{constructor(){super(),this.isMaterial=!0,Object.defineProperty(this,"id",{value:lg++}),this.uuid=$r(),this.name="",this.type="Material",this.blending=1,this.side=0,this.vertexColors=!1,this.opacity=1,this.transparent=!1,this.alphaHash=!1,this.blendSrc=204,this.blendDst=205,this.blendEquation=100,this.blendSrcAlpha=null,this.blendDstAlpha=null,this.blendEquationAlpha=null,this.blendColor=new He(0,0,0),this.blendAlpha=0,this.depthFunc=3,this.depthTest=!0,this.depthWrite=!0,this.stencilWriteMask=255,this.stencilFunc=519,this.stencilRef=0,this.stencilFuncMask=255,this.stencilFail=Gr,this.stencilZFail=Gr,this.stencilZPass=Gr,this.stencilWrite=!1,this.clippingPlanes=null,this.clipIntersection=!1,this.clipShadows=!1,this.shadowSide=null,this.colorWrite=!0,this.precision=null,this.polygonOffset=!1,this.polygonOffsetFactor=0,this.polygonOffsetUnits=0,this.dithering=!1,this.alphaToCoverage=!1,this.premultipliedAlpha=!1,this.forceSinglePass=!1,this.allowOverride=!0,this.visible=!0,this.toneMapped=!0,this.userData={},this.version=0,this._alphaTest=0}get alphaTest(){return this._alphaTest}set alphaTest(e){this._alphaTest>0!=e>0&&this.version++,this._alphaTest=e}onBeforeRender(){}onBeforeCompile(){}customProgramCacheKey(){return this.onBeforeCompile.toString()}setValues(e){if(e!==void 0)for(let t in e){let n=e[t];if(n===void 0){console.warn(`THREE.Material: parameter '${t}' has value of undefined.`);continue}let r=this[t];r!==void 0?r&&r.isColor?r.set(n):r&&r.isVector3&&n&&n.isVector3?r.copy(n):this[t]=n:console.warn(`THREE.Material: '${t}' is not a property of THREE.${this.type}.`)}}toJSON(e){let t=e===void 0||typeof e=="string";t&&(e={textures:{},images:{}});let n={metadata:{version:4.7,type:"Material",generator:"Material.toJSON"}};function r(s){let a=[];for(let o in s){let h=s[o];delete h.metadata,a.push(h)}return a}if(n.uuid=this.uuid,n.type=this.type,this.name!==""&&(n.name=this.name),this.color&&this.color.isColor&&(n.color=this.color.getHex()),this.roughness!==void 0&&(n.roughness=this.roughness),this.metalness!==void 0&&(n.metalness=this.metalness),this.sheen!==void 0&&(n.sheen=this.sheen),this.sheenColor&&this.sheenColor.isColor&&(n.sheenColor=this.sheenColor.getHex()),this.sheenRoughness!==void 0&&(n.sheenRoughness=this.sheenRoughness),this.emissive&&this.emissive.isColor&&(n.emissive=this.emissive.getHex()),this.emissiveIntensity!==void 0&&this.emissiveIntensity!==1&&(n.emissiveIntensity=this.emissiveIntensity),this.specular&&this.specular.isColor&&(n.specular=this.specular.getHex()),this.specularIntensity!==void 0&&(n.specularIntensity=this.specularIntensity),this.specularColor&&this.specularColor.isColor&&(n.specularColor=this.specularColor.getHex()),this.shininess!==void 0&&(n.shininess=this.shininess),this.clearcoat!==void 0&&(n.clearcoat=this.clearcoat),this.clearcoatRoughness!==void 0&&(n.clearcoatRoughness=this.clearcoatRoughness),this.clearcoatMap&&this.clearcoatMap.isTexture&&(n.clearcoatMap=this.clearcoatMap.toJSON(e).uuid),this.clearcoatRoughnessMap&&this.clearcoatRoughnessMap.isTexture&&(n.clearcoatRoughnessMap=this.clearcoatRoughnessMap.toJSON(e).uuid),this.clearcoatNormalMap&&this.clearcoatNormalMap.isTexture&&(n.clearcoatNormalMap=this.clearcoatNormalMap.toJSON(e).uuid,n.clearcoatNormalScale=this.clearcoatNormalScale.toArray()),this.sheenColorMap&&this.sheenColorMap.isTexture&&(n.sheenColorMap=this.sheenColorMap.toJSON(e).uuid),this.sheenRoughnessMap&&this.sheenRoughnessMap.isTexture&&(n.sheenRoughnessMap=this.sheenRoughnessMap.toJSON(e).uuid),this.dispersion!==void 0&&(n.dispersion=this.dispersion),this.iridescence!==void 0&&(n.iridescence=this.iridescence),this.iridescenceIOR!==void 0&&(n.iridescenceIOR=this.iridescenceIOR),this.iridescenceThicknessRange!==void 0&&(n.iridescenceThicknessRange=this.iridescenceThicknessRange),this.iridescenceMap&&this.iridescenceMap.isTexture&&(n.iridescenceMap=this.iridescenceMap.toJSON(e).uuid),this.iridescenceThicknessMap&&this.iridescenceThicknessMap.isTexture&&(n.iridescenceThicknessMap=this.iridescenceThicknessMap.toJSON(e).uuid),this.anisotropy!==void 0&&(n.anisotropy=this.anisotropy),this.anisotropyRotation!==void 0&&(n.anisotropyRotation=this.anisotropyRotation),this.anisotropyMap&&this.anisotropyMap.isTexture&&(n.anisotropyMap=this.anisotropyMap.toJSON(e).uuid),this.map&&this.map.isTexture&&(n.map=this.map.toJSON(e).uuid),this.matcap&&this.matcap.isTexture&&(n.matcap=this.matcap.toJSON(e).uuid),this.alphaMap&&this.alphaMap.isTexture&&(n.alphaMap=this.alphaMap.toJSON(e).uuid),this.lightMap&&this.lightMap.isTexture&&(n.lightMap=this.lightMap.toJSON(e).uuid,n.lightMapIntensity=this.lightMapIntensity),this.aoMap&&this.aoMap.isTexture&&(n.aoMap=this.aoMap.toJSON(e).uuid,n.aoMapIntensity=this.aoMapIntensity),this.bumpMap&&this.bumpMap.isTexture&&(n.bumpMap=this.bumpMap.toJSON(e).uuid,n.bumpScale=this.bumpScale),this.normalMap&&this.normalMap.isTexture&&(n.normalMap=this.normalMap.toJSON(e).uuid,n.normalMapType=this.normalMapType,n.normalScale=this.normalScale.toArray()),this.displacementMap&&this.displacementMap.isTexture&&(n.displacementMap=this.displacementMap.toJSON(e).uuid,n.displacementScale=this.displacementScale,n.displacementBias=this.displacementBias),this.roughnessMap&&this.roughnessMap.isTexture&&(n.roughnessMap=this.roughnessMap.toJSON(e).uuid),this.metalnessMap&&this.metalnessMap.isTexture&&(n.metalnessMap=this.metalnessMap.toJSON(e).uuid),this.emissiveMap&&this.emissiveMap.isTexture&&(n.emissiveMap=this.emissiveMap.toJSON(e).uuid),this.specularMap&&this.specularMap.isTexture&&(n.specularMap=this.specularMap.toJSON(e).uuid),this.specularIntensityMap&&this.specularIntensityMap.isTexture&&(n.specularIntensityMap=this.specularIntensityMap.toJSON(e).uuid),this.specularColorMap&&this.specularColorMap.isTexture&&(n.specularColorMap=this.specularColorMap.toJSON(e).uuid),this.envMap&&this.envMap.isTexture&&(n.envMap=this.envMap.toJSON(e).uuid,this.combine!==void 0&&(n.combine=this.combine)),this.envMapRotation!==void 0&&(n.envMapRotation=this.envMapRotation.toArray()),this.envMapIntensity!==void 0&&(n.envMapIntensity=this.envMapIntensity),this.reflectivity!==void 0&&(n.reflectivity=this.reflectivity),this.refractionRatio!==void 0&&(n.refractionRatio=this.refractionRatio),this.gradientMap&&this.gradientMap.isTexture&&(n.gradientMap=this.gradientMap.toJSON(e).uuid),this.transmission!==void 0&&(n.transmission=this.transmission),this.transmissionMap&&this.transmissionMap.isTexture&&(n.transmissionMap=this.transmissionMap.toJSON(e).uuid),this.thickness!==void 0&&(n.thickness=this.thickness),this.thicknessMap&&this.thicknessMap.isTexture&&(n.thicknessMap=this.thicknessMap.toJSON(e).uuid),this.attenuationDistance!==void 0&&this.attenuationDistance!==1/0&&(n.attenuationDistance=this.attenuationDistance),this.attenuationColor!==void 0&&(n.attenuationColor=this.attenuationColor.getHex()),this.size!==void 0&&(n.size=this.size),this.shadowSide!==null&&(n.shadowSide=this.shadowSide),this.sizeAttenuation!==void 0&&(n.sizeAttenuation=this.sizeAttenuation),this.blending!==1&&(n.blending=this.blending),this.side!==0&&(n.side=this.side),this.vertexColors===!0&&(n.vertexColors=!0),this.opacity<1&&(n.opacity=this.opacity),this.transparent===!0&&(n.transparent=!0),this.blendSrc!==204&&(n.blendSrc=this.blendSrc),this.blendDst!==205&&(n.blendDst=this.blendDst),this.blendEquation!==100&&(n.blendEquation=this.blendEquation),this.blendSrcAlpha!==null&&(n.blendSrcAlpha=this.blendSrcAlpha),this.blendDstAlpha!==null&&(n.blendDstAlpha=this.blendDstAlpha),this.blendEquationAlpha!==null&&(n.blendEquationAlpha=this.blendEquationAlpha),this.blendColor&&this.blendColor.isColor&&(n.blendColor=this.blendColor.getHex()),this.blendAlpha!==0&&(n.blendAlpha=this.blendAlpha),this.depthFunc!==3&&(n.depthFunc=this.depthFunc),this.depthTest===!1&&(n.depthTest=this.depthTest),this.depthWrite===!1&&(n.depthWrite=this.depthWrite),this.colorWrite===!1&&(n.colorWrite=this.colorWrite),this.stencilWriteMask!==255&&(n.stencilWriteMask=this.stencilWriteMask),this.stencilFunc!==519&&(n.stencilFunc=this.stencilFunc),this.stencilRef!==0&&(n.stencilRef=this.stencilRef),this.stencilFuncMask!==255&&(n.stencilFuncMask=this.stencilFuncMask),this.stencilFail!==Gr&&(n.stencilFail=this.stencilFail),this.stencilZFail!==Gr&&(n.stencilZFail=this.stencilZFail),this.stencilZPass!==Gr&&(n.stencilZPass=this.stencilZPass),this.stencilWrite===!0&&(n.stencilWrite=this.stencilWrite),this.rotation!==void 0&&this.rotation!==0&&(n.rotation=this.rotation),this.polygonOffset===!0&&(n.polygonOffset=!0),this.polygonOffsetFactor!==0&&(n.polygonOffsetFactor=this.polygonOffsetFactor),this.polygonOffsetUnits!==0&&(n.polygonOffsetUnits=this.polygonOffsetUnits),this.linewidth!==void 0&&this.linewidth!==1&&(n.linewidth=this.linewidth),this.dashSize!==void 0&&(n.dashSize=this.dashSize),this.gapSize!==void 0&&(n.gapSize=this.gapSize),this.scale!==void 0&&(n.scale=this.scale),this.dithering===!0&&(n.dithering=!0),this.alphaTest>0&&(n.alphaTest=this.alphaTest),this.alphaHash===!0&&(n.alphaHash=!0),this.alphaToCoverage===!0&&(n.alphaToCoverage=!0),this.premultipliedAlpha===!0&&(n.premultipliedAlpha=!0),this.forceSinglePass===!0&&(n.forceSinglePass=!0),this.wireframe===!0&&(n.wireframe=!0),this.wireframeLinewidth>1&&(n.wireframeLinewidth=this.wireframeLinewidth),this.wireframeLinecap!=="round"&&(n.wireframeLinecap=this.wireframeLinecap),this.wireframeLinejoin!=="round"&&(n.wireframeLinejoin=this.wireframeLinejoin),this.flatShading===!0&&(n.flatShading=!0),this.visible===!1&&(n.visible=!1),this.toneMapped===!1&&(n.toneMapped=!1),this.fog===!1&&(n.fog=!1),Object.keys(this.userData).length>0&&(n.userData=this.userData),t){let s=r(e.textures),a=r(e.images);s.length>0&&(n.textures=s),a.length>0&&(n.images=a)}return n}clone(){return new this.constructor().copy(this)}copy(e){this.name=e.name,this.blending=e.blending,this.side=e.side,this.vertexColors=e.vertexColors,this.opacity=e.opacity,this.transparent=e.transparent,this.blendSrc=e.blendSrc,this.blendDst=e.blendDst,this.blendEquation=e.blendEquation,this.blendSrcAlpha=e.blendSrcAlpha,this.blendDstAlpha=e.blendDstAlpha,this.blendEquationAlpha=e.blendEquationAlpha,this.blendColor.copy(e.blendColor),this.blendAlpha=e.blendAlpha,this.depthFunc=e.depthFunc,this.depthTest=e.depthTest,this.depthWrite=e.depthWrite,this.stencilWriteMask=e.stencilWriteMask,this.stencilFunc=e.stencilFunc,this.stencilRef=e.stencilRef,this.stencilFuncMask=e.stencilFuncMask,this.stencilFail=e.stencilFail,this.stencilZFail=e.stencilZFail,this.stencilZPass=e.stencilZPass,this.stencilWrite=e.stencilWrite;let t=e.clippingPlanes,n=null;if(t!==null){let r=t.length;n=new Array(r);for(let s=0;s!==r;++s)n[s]=t[s].clone()}return this.clippingPlanes=n,this.clipIntersection=e.clipIntersection,this.clipShadows=e.clipShadows,this.shadowSide=e.shadowSide,this.colorWrite=e.colorWrite,this.precision=e.precision,this.polygonOffset=e.polygonOffset,this.polygonOffsetFactor=e.polygonOffsetFactor,this.polygonOffsetUnits=e.polygonOffsetUnits,this.dithering=e.dithering,this.alphaTest=e.alphaTest,this.alphaHash=e.alphaHash,this.alphaToCoverage=e.alphaToCoverage,this.premultipliedAlpha=e.premultipliedAlpha,this.forceSinglePass=e.forceSinglePass,this.visible=e.visible,this.toneMapped=e.toneMapped,this.userData=JSON.parse(JSON.stringify(e.userData)),this}dispose(){this.dispatchEvent({type:"dispose"})}set needsUpdate(e){e===!0&&this.version++}},Ht=class extends ji{constructor(e){super(),this.isMeshBasicMaterial=!0,this.type="MeshBasicMaterial",this.color=new He(16777215),this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.specularMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new tn,this.combine=0,this.reflectivity=1,this.refractionRatio=.98,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.specularMap=e.specularMap,this.alphaMap=e.alphaMap,this.envMap=e.envMap,this.envMapRotation.copy(e.envMapRotation),this.combine=e.combine,this.reflectivity=e.reflectivity,this.refractionRatio=e.refractionRatio,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.fog=e.fog,this}},gy=cg();function cg(){let i=new ArrayBuffer(4),e=new Float32Array(i),t=new Uint32Array(i),n=new Uint32Array(512),r=new Uint32Array(512);for(let h=0;h<256;++h){let c=h-127;c<-27?(n[h]=0,n[256|h]=32768,r[h]=24,r[256|h]=24):c<-14?(n[h]=1024>>-c-14,n[256|h]=1024>>-c-14|32768,r[h]=-c-1,r[256|h]=-c-1):c<=15?(n[h]=c+15<<10,n[256|h]=c+15<<10|32768,r[h]=13,r[256|h]=13):c<128?(n[h]=31744,n[256|h]=64512,r[h]=24,r[256|h]=24):(n[h]=31744,n[256|h]=64512,r[h]=13,r[256|h]=13)}let s=new Uint32Array(2048),a=new Uint32Array(64),o=new Uint32Array(64);for(let h=1;h<1024;++h){let c=h<<13,u=0;for(;!(8388608&c);)c<<=1,u-=8388608;c&=-8388609,u+=947912704,s[h]=c|u}for(let h=1024;h<2048;++h)s[h]=939524096+(h-1024<<13);for(let h=1;h<31;++h)a[h]=h<<23;a[31]=1199570944,a[32]=2147483648;for(let h=33;h<63;++h)a[h]=2147483648+(h-32<<23);a[63]=3347054592;for(let h=1;h<64;++h)h!==32&&(o[h]=1024);return{floatView:e,uint32View:t,baseTable:n,shiftTable:r,mantissaTable:s,exponentTable:a,offsetTable:o}}var jt=new R,Lo=new ge,hg=0,st=class{constructor(e,t,n=!1){if(Array.isArray(e))throw new TypeError("THREE.BufferAttribute: array should be a Typed Array.");this.isBufferAttribute=!0,Object.defineProperty(this,"id",{value:hg++}),this.name="",this.array=e,this.itemSize=t,this.count=e!==void 0?e.length/t:0,this.normalized=n,this.usage=xh,this.updateRanges=[],this.gpuType=ri,this.version=0}onUploadCallback(){}set needsUpdate(e){e===!0&&this.version++}setUsage(e){return this.usage=e,this}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}copy(e){return this.name=e.name,this.array=new e.array.constructor(e.array),this.itemSize=e.itemSize,this.count=e.count,this.normalized=e.normalized,this.usage=e.usage,this.gpuType=e.gpuType,this}copyAt(e,t,n){e*=this.itemSize,n*=t.itemSize;for(let r=0,s=this.itemSize;r<s;r++)this.array[e+r]=t.array[n+r];return this}copyArray(e){return this.array.set(e),this}applyMatrix3(e){if(this.itemSize===2)for(let t=0,n=this.count;t<n;t++)Lo.fromBufferAttribute(this,t),Lo.applyMatrix3(e),this.setXY(t,Lo.x,Lo.y);else if(this.itemSize===3)for(let t=0,n=this.count;t<n;t++)jt.fromBufferAttribute(this,t),jt.applyMatrix3(e),this.setXYZ(t,jt.x,jt.y,jt.z);return this}applyMatrix4(e){for(let t=0,n=this.count;t<n;t++)jt.fromBufferAttribute(this,t),jt.applyMatrix4(e),this.setXYZ(t,jt.x,jt.y,jt.z);return this}applyNormalMatrix(e){for(let t=0,n=this.count;t<n;t++)jt.fromBufferAttribute(this,t),jt.applyNormalMatrix(e),this.setXYZ(t,jt.x,jt.y,jt.z);return this}transformDirection(e){for(let t=0,n=this.count;t<n;t++)jt.fromBufferAttribute(this,t),jt.transformDirection(e),this.setXYZ(t,jt.x,jt.y,jt.z);return this}set(e,t=0){return this.array.set(e,t),this}getComponent(e,t){let n=this.array[e*this.itemSize+t];return this.normalized&&(n=ws(n,this.array)),n}setComponent(e,t,n){return this.normalized&&(n=Mn(n,this.array)),this.array[e*this.itemSize+t]=n,this}getX(e){let t=this.array[e*this.itemSize];return this.normalized&&(t=ws(t,this.array)),t}setX(e,t){return this.normalized&&(t=Mn(t,this.array)),this.array[e*this.itemSize]=t,this}getY(e){let t=this.array[e*this.itemSize+1];return this.normalized&&(t=ws(t,this.array)),t}setY(e,t){return this.normalized&&(t=Mn(t,this.array)),this.array[e*this.itemSize+1]=t,this}getZ(e){let t=this.array[e*this.itemSize+2];return this.normalized&&(t=ws(t,this.array)),t}setZ(e,t){return this.normalized&&(t=Mn(t,this.array)),this.array[e*this.itemSize+2]=t,this}getW(e){let t=this.array[e*this.itemSize+3];return this.normalized&&(t=ws(t,this.array)),t}setW(e,t){return this.normalized&&(t=Mn(t,this.array)),this.array[e*this.itemSize+3]=t,this}setXY(e,t,n){return e*=this.itemSize,this.normalized&&(t=Mn(t,this.array),n=Mn(n,this.array)),this.array[e+0]=t,this.array[e+1]=n,this}setXYZ(e,t,n,r){return e*=this.itemSize,this.normalized&&(t=Mn(t,this.array),n=Mn(n,this.array),r=Mn(r,this.array)),this.array[e+0]=t,this.array[e+1]=n,this.array[e+2]=r,this}setXYZW(e,t,n,r,s){return e*=this.itemSize,this.normalized&&(t=Mn(t,this.array),n=Mn(n,this.array),r=Mn(r,this.array),s=Mn(s,this.array)),this.array[e+0]=t,this.array[e+1]=n,this.array[e+2]=r,this.array[e+3]=s,this}onUpload(e){return this.onUploadCallback=e,this}clone(){return new this.constructor(this.array,this.itemSize).copy(this)}toJSON(){let e={itemSize:this.itemSize,type:this.array.constructor.name,array:Array.from(this.array),normalized:this.normalized};return this.name!==""&&(e.name=this.name),this.usage!==xh&&(e.usage=this.usage),e}};var Ra=class extends st{constructor(e,t,n){super(new Uint16Array(e),t,n)}};var Ca=class extends st{constructor(e,t,n){super(new Uint32Array(e),t,n)}};var Ge=class extends st{constructor(e,t,n){super(new Float32Array(e),t,n)}},ug=0,qn=new qe,ah=new on,bs=new R,Bn=new Yn,va=new Yn,en=new R,ct=class i extends Xi{constructor(){super(),this.isBufferGeometry=!0,Object.defineProperty(this,"id",{value:ug++}),this.uuid=$r(),this.name="",this.type="BufferGeometry",this.index=null,this.indirect=null,this.attributes={},this.morphAttributes={},this.morphTargetsRelative=!1,this.groups=[],this.boundingBox=null,this.boundingSphere=null,this.drawRange={start:0,count:1/0},this.userData={}}getIndex(){return this.index}setIndex(e){return Array.isArray(e)?this.index=new(gu(e)?Ca:Ra)(e,1):this.index=e,this}setIndirect(e){return this.indirect=e,this}getIndirect(){return this.indirect}getAttribute(e){return this.attributes[e]}setAttribute(e,t){return this.attributes[e]=t,this}deleteAttribute(e){return delete this.attributes[e],this}hasAttribute(e){return this.attributes[e]!==void 0}addGroup(e,t,n=0){this.groups.push({start:e,count:t,materialIndex:n})}clearGroups(){this.groups=[]}setDrawRange(e,t){this.drawRange.start=e,this.drawRange.count=t}applyMatrix4(e){let t=this.attributes.position;t!==void 0&&(t.applyMatrix4(e),t.needsUpdate=!0);let n=this.attributes.normal;if(n!==void 0){let s=new lt().getNormalMatrix(e);n.applyNormalMatrix(s),n.needsUpdate=!0}let r=this.attributes.tangent;return r!==void 0&&(r.transformDirection(e),r.needsUpdate=!0),this.boundingBox!==null&&this.computeBoundingBox(),this.boundingSphere!==null&&this.computeBoundingSphere(),this}applyQuaternion(e){return qn.makeRotationFromQuaternion(e),this.applyMatrix4(qn),this}rotateX(e){return qn.makeRotationX(e),this.applyMatrix4(qn),this}rotateY(e){return qn.makeRotationY(e),this.applyMatrix4(qn),this}rotateZ(e){return qn.makeRotationZ(e),this.applyMatrix4(qn),this}translate(e,t,n){return qn.makeTranslation(e,t,n),this.applyMatrix4(qn),this}scale(e,t,n){return qn.makeScale(e,t,n),this.applyMatrix4(qn),this}lookAt(e){return ah.lookAt(e),ah.updateMatrix(),this.applyMatrix4(ah.matrix),this}center(){return this.computeBoundingBox(),this.boundingBox.getCenter(bs).negate(),this.translate(bs.x,bs.y,bs.z),this}setFromPoints(e){let t=this.getAttribute("position");if(t===void 0){let n=[];for(let r=0,s=e.length;r<s;r++){let a=e[r];n.push(a.x,a.y,a.z||0)}this.setAttribute("position",new Ge(n,3))}else{let n=Math.min(e.length,t.count);for(let r=0;r<n;r++){let s=e[r];t.setXYZ(r,s.x,s.y,s.z||0)}e.length>t.count&&console.warn("THREE.BufferGeometry: Buffer size too small for points data. Use .dispose() and create a new geometry."),t.needsUpdate=!0}return this}computeBoundingBox(){this.boundingBox===null&&(this.boundingBox=new Yn);let e=this.attributes.position,t=this.morphAttributes.position;if(e&&e.isGLBufferAttribute)return console.error("THREE.BufferGeometry.computeBoundingBox(): GLBufferAttribute requires a manual bounding box.",this),void this.boundingBox.set(new R(-1/0,-1/0,-1/0),new R(1/0,1/0,1/0));if(e!==void 0){if(this.boundingBox.setFromBufferAttribute(e),t)for(let n=0,r=t.length;n<r;n++){let s=t[n];Bn.setFromBufferAttribute(s),this.morphTargetsRelative?(en.addVectors(this.boundingBox.min,Bn.min),this.boundingBox.expandByPoint(en),en.addVectors(this.boundingBox.max,Bn.max),this.boundingBox.expandByPoint(en)):(this.boundingBox.expandByPoint(Bn.min),this.boundingBox.expandByPoint(Bn.max))}}else this.boundingBox.makeEmpty();(isNaN(this.boundingBox.min.x)||isNaN(this.boundingBox.min.y)||isNaN(this.boundingBox.min.z))&&console.error('THREE.BufferGeometry.computeBoundingBox(): Computed min/max have NaN values. The "position" attribute is likely to have NaN values.',this)}computeBoundingSphere(){this.boundingSphere===null&&(this.boundingSphere=new Jn);let e=this.attributes.position,t=this.morphAttributes.position;if(e&&e.isGLBufferAttribute)return console.error("THREE.BufferGeometry.computeBoundingSphere(): GLBufferAttribute requires a manual bounding sphere.",this),void this.boundingSphere.set(new R,1/0);if(e){let n=this.boundingSphere.center;if(Bn.setFromBufferAttribute(e),t)for(let s=0,a=t.length;s<a;s++){let o=t[s];va.setFromBufferAttribute(o),this.morphTargetsRelative?(en.addVectors(Bn.min,va.min),Bn.expandByPoint(en),en.addVectors(Bn.max,va.max),Bn.expandByPoint(en)):(Bn.expandByPoint(va.min),Bn.expandByPoint(va.max))}Bn.getCenter(n);let r=0;for(let s=0,a=e.count;s<a;s++)en.fromBufferAttribute(e,s),r=Math.max(r,n.distanceToSquared(en));if(t)for(let s=0,a=t.length;s<a;s++){let o=t[s],h=this.morphTargetsRelative;for(let c=0,u=o.count;c<u;c++)en.fromBufferAttribute(o,c),h&&(bs.fromBufferAttribute(e,c),en.add(bs)),r=Math.max(r,n.distanceToSquared(en))}this.boundingSphere.radius=Math.sqrt(r),isNaN(this.boundingSphere.radius)&&console.error('THREE.BufferGeometry.computeBoundingSphere(): Computed radius is NaN. The "position" attribute is likely to have NaN values.',this)}}computeTangents(){let e=this.index,t=this.attributes;if(e===null||t.position===void 0||t.normal===void 0||t.uv===void 0)return void console.error("THREE.BufferGeometry: .computeTangents() failed. Missing required attributes (index, position, normal or uv)");let n=t.position,r=t.normal,s=t.uv;this.hasAttribute("tangent")===!1&&this.setAttribute("tangent",new st(new Float32Array(4*n.count),4));let a=this.getAttribute("tangent"),o=[],h=[];for(let F=0;F<n.count;F++)o[F]=new R,h[F]=new R;let c=new R,u=new R,l=new R,d=new ge,p=new ge,f=new ge,g=new R,m=new R;function x(F,L,H){c.fromBufferAttribute(n,F),u.fromBufferAttribute(n,L),l.fromBufferAttribute(n,H),d.fromBufferAttribute(s,F),p.fromBufferAttribute(s,L),f.fromBufferAttribute(s,H),u.sub(c),l.sub(c),p.sub(d),f.sub(d);let $=1/(p.x*f.y-f.x*p.y);isFinite($)&&(g.copy(u).multiplyScalar(f.y).addScaledVector(l,-p.y).multiplyScalar($),m.copy(l).multiplyScalar(p.x).addScaledVector(u,-f.x).multiplyScalar($),o[F].add(g),o[L].add(g),o[H].add(g),h[F].add(m),h[L].add(m),h[H].add(m))}let v=this.groups;v.length===0&&(v=[{start:0,count:e.count}]);for(let F=0,L=v.length;F<L;++F){let H=v[F],$=H.start;for(let W=$,ne=$+H.count;W<ne;W+=3)x(e.getX(W+0),e.getX(W+1),e.getX(W+2))}let y=new R,S=new R,w=new R,I=new R;function N(F){w.fromBufferAttribute(r,F),I.copy(w);let L=o[F];y.copy(L),y.sub(w.multiplyScalar(w.dot(L))).normalize(),S.crossVectors(I,L);let H=S.dot(h[F])<0?-1:1;a.setXYZW(F,y.x,y.y,y.z,H)}for(let F=0,L=v.length;F<L;++F){let H=v[F],$=H.start;for(let W=$,ne=$+H.count;W<ne;W+=3)N(e.getX(W+0)),N(e.getX(W+1)),N(e.getX(W+2))}}computeVertexNormals(){let e=this.index,t=this.getAttribute("position");if(t!==void 0){let n=this.getAttribute("normal");if(n===void 0)n=new st(new Float32Array(3*t.count),3),this.setAttribute("normal",n);else for(let d=0,p=n.count;d<p;d++)n.setXYZ(d,0,0,0);let r=new R,s=new R,a=new R,o=new R,h=new R,c=new R,u=new R,l=new R;if(e)for(let d=0,p=e.count;d<p;d+=3){let f=e.getX(d+0),g=e.getX(d+1),m=e.getX(d+2);r.fromBufferAttribute(t,f),s.fromBufferAttribute(t,g),a.fromBufferAttribute(t,m),u.subVectors(a,s),l.subVectors(r,s),u.cross(l),o.fromBufferAttribute(n,f),h.fromBufferAttribute(n,g),c.fromBufferAttribute(n,m),o.add(u),h.add(u),c.add(u),n.setXYZ(f,o.x,o.y,o.z),n.setXYZ(g,h.x,h.y,h.z),n.setXYZ(m,c.x,c.y,c.z)}else for(let d=0,p=t.count;d<p;d+=3)r.fromBufferAttribute(t,d+0),s.fromBufferAttribute(t,d+1),a.fromBufferAttribute(t,d+2),u.subVectors(a,s),l.subVectors(r,s),u.cross(l),n.setXYZ(d+0,u.x,u.y,u.z),n.setXYZ(d+1,u.x,u.y,u.z),n.setXYZ(d+2,u.x,u.y,u.z);this.normalizeNormals(),n.needsUpdate=!0}}normalizeNormals(){let e=this.attributes.normal;for(let t=0,n=e.count;t<n;t++)en.fromBufferAttribute(e,t),en.normalize(),e.setXYZ(t,en.x,en.y,en.z)}toNonIndexed(){function e(o,h){let c=o.array,u=o.itemSize,l=o.normalized,d=new c.constructor(h.length*u),p=0,f=0;for(let g=0,m=h.length;g<m;g++){p=o.isInterleavedBufferAttribute?h[g]*o.data.stride+o.offset:h[g]*u;for(let x=0;x<u;x++)d[f++]=c[p++]}return new st(d,u,l)}if(this.index===null)return console.warn("THREE.BufferGeometry.toNonIndexed(): BufferGeometry is already non-indexed."),this;let t=new i,n=this.index.array,r=this.attributes;for(let o in r){let h=e(r[o],n);t.setAttribute(o,h)}let s=this.morphAttributes;for(let o in s){let h=[],c=s[o];for(let u=0,l=c.length;u<l;u++){let d=e(c[u],n);h.push(d)}t.morphAttributes[o]=h}t.morphTargetsRelative=this.morphTargetsRelative;let a=this.groups;for(let o=0,h=a.length;o<h;o++){let c=a[o];t.addGroup(c.start,c.count,c.materialIndex)}return t}toJSON(){let e={metadata:{version:4.7,type:"BufferGeometry",generator:"BufferGeometry.toJSON"}};if(e.uuid=this.uuid,e.type=this.type,this.name!==""&&(e.name=this.name),Object.keys(this.userData).length>0&&(e.userData=this.userData),this.parameters!==void 0){let h=this.parameters;for(let c in h)h[c]!==void 0&&(e[c]=h[c]);return e}e.data={attributes:{}};let t=this.index;t!==null&&(e.data.index={type:t.array.constructor.name,array:Array.prototype.slice.call(t.array)});let n=this.attributes;for(let h in n){let c=n[h];e.data.attributes[h]=c.toJSON(e.data)}let r={},s=!1;for(let h in this.morphAttributes){let c=this.morphAttributes[h],u=[];for(let l=0,d=c.length;l<d;l++){let p=c[l];u.push(p.toJSON(e.data))}u.length>0&&(r[h]=u,s=!0)}s&&(e.data.morphAttributes=r,e.data.morphTargetsRelative=this.morphTargetsRelative);let a=this.groups;a.length>0&&(e.data.groups=JSON.parse(JSON.stringify(a)));let o=this.boundingSphere;return o!==null&&(e.data.boundingSphere=o.toJSON()),e}clone(){return new this.constructor().copy(this)}copy(e){this.index=null,this.attributes={},this.morphAttributes={},this.groups=[],this.boundingBox=null,this.boundingSphere=null;let t={};this.name=e.name;let n=e.index;n!==null&&this.setIndex(n.clone());let r=e.attributes;for(let c in r){let u=r[c];this.setAttribute(c,u.clone(t))}let s=e.morphAttributes;for(let c in s){let u=[],l=s[c];for(let d=0,p=l.length;d<p;d++)u.push(l[d].clone(t));this.morphAttributes[c]=u}this.morphTargetsRelative=e.morphTargetsRelative;let a=e.groups;for(let c=0,u=a.length;c<u;c++){let l=a[c];this.addGroup(l.start,l.count,l.materialIndex)}let o=e.boundingBox;o!==null&&(this.boundingBox=o.clone());let h=e.boundingSphere;return h!==null&&(this.boundingSphere=h.clone()),this.drawRange.start=e.drawRange.start,this.drawRange.count=e.drawRange.count,this.userData=e.userData,this}dispose(){this.dispatchEvent({type:"dispose"})}},op=new qe,kr=new Mr,Do=new Jn,lp=new R,Uo=new R,No=new R,Fo=new R,oh=new R,Bo=new R,cp=new R,Oo=new R,et=class extends on{constructor(e=new ct,t=new Ht){super(),this.isMesh=!0,this.type="Mesh",this.geometry=e,this.material=t,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.count=1,this.updateMorphTargets()}copy(e,t){return super.copy(e,t),e.morphTargetInfluences!==void 0&&(this.morphTargetInfluences=e.morphTargetInfluences.slice()),e.morphTargetDictionary!==void 0&&(this.morphTargetDictionary=Object.assign({},e.morphTargetDictionary)),this.material=Array.isArray(e.material)?e.material.slice():e.material,this.geometry=e.geometry,this}updateMorphTargets(){let e=this.geometry.morphAttributes,t=Object.keys(e);if(t.length>0){let n=e[t[0]];if(n!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let r=0,s=n.length;r<s;r++){let a=n[r].name||String(r);this.morphTargetInfluences.push(0),this.morphTargetDictionary[a]=r}}}}getVertexPosition(e,t){let n=this.geometry,r=n.attributes.position,s=n.morphAttributes.position,a=n.morphTargetsRelative;t.fromBufferAttribute(r,e);let o=this.morphTargetInfluences;if(s&&o){Bo.set(0,0,0);for(let h=0,c=s.length;h<c;h++){let u=o[h],l=s[h];u!==0&&(oh.fromBufferAttribute(l,e),a?Bo.addScaledVector(oh,u):Bo.addScaledVector(oh.sub(t),u))}t.add(Bo)}return t}raycast(e,t){let n=this.geometry,r=this.material,s=this.matrixWorld;if(r!==void 0){if(n.boundingSphere===null&&n.computeBoundingSphere(),Do.copy(n.boundingSphere),Do.applyMatrix4(s),kr.copy(e.ray).recast(e.near),Do.containsPoint(kr.origin)===!1&&(kr.intersectSphere(Do,lp)===null||kr.origin.distanceToSquared(lp)>(e.far-e.near)**2))return;op.copy(s).invert(),kr.copy(e.ray).applyMatrix4(op),n.boundingBox!==null&&kr.intersectsBox(n.boundingBox)===!1||this._computeIntersections(e,t,kr)}}_computeIntersections(e,t,n){let r,s=this.geometry,a=this.material,o=s.index,h=s.attributes.position,c=s.attributes.uv,u=s.attributes.uv1,l=s.attributes.normal,d=s.groups,p=s.drawRange;if(o!==null)if(Array.isArray(a))for(let f=0,g=d.length;f<g;f++){let m=d[f],x=a[m.materialIndex];for(let v=Math.max(m.start,p.start),y=Math.min(o.count,Math.min(m.start+m.count,p.start+p.count));v<y;v+=3)r=zo(this,x,e,n,c,u,l,o.getX(v),o.getX(v+1),o.getX(v+2)),r&&(r.faceIndex=Math.floor(v/3),r.face.materialIndex=m.materialIndex,t.push(r))}else for(let f=Math.max(0,p.start),g=Math.min(o.count,p.start+p.count);f<g;f+=3)r=zo(this,a,e,n,c,u,l,o.getX(f),o.getX(f+1),o.getX(f+2)),r&&(r.faceIndex=Math.floor(f/3),t.push(r));else if(h!==void 0)if(Array.isArray(a))for(let f=0,g=d.length;f<g;f++){let m=d[f],x=a[m.materialIndex];for(let v=Math.max(m.start,p.start),y=Math.min(h.count,Math.min(m.start+m.count,p.start+p.count));v<y;v+=3)r=zo(this,x,e,n,c,u,l,v,v+1,v+2),r&&(r.faceIndex=Math.floor(v/3),r.face.materialIndex=m.materialIndex,t.push(r))}else for(let f=Math.max(0,p.start),g=Math.min(h.count,p.start+p.count);f<g;f+=3)r=zo(this,a,e,n,c,u,l,f,f+1,f+2),r&&(r.faceIndex=Math.floor(f/3),t.push(r))}};function zo(i,e,t,n,r,s,a,o,h,c){i.getVertexPosition(o,Uo),i.getVertexPosition(h,No),i.getVertexPosition(c,Fo);let u=(function(l,d,p,f,g,m,x,v){let y;if(y=d.side===1?f.intersectTriangle(x,m,g,!0,v):f.intersectTriangle(g,m,x,d.side===0,v),y===null)return null;Oo.copy(v),Oo.applyMatrix4(l.matrixWorld);let S=p.ray.origin.distanceTo(Oo);return S<p.near||S>p.far?null:{distance:S,point:Oo.clone(),object:l}})(i,e,t,n,Uo,No,Fo,cp);if(u){let l=new R;Gi.getBarycoord(cp,Uo,No,Fo,l),r&&(u.uv=Gi.getInterpolatedAttribute(r,o,h,c,l,new ge)),s&&(u.uv1=Gi.getInterpolatedAttribute(s,o,h,c,l,new ge)),a&&(u.normal=Gi.getInterpolatedAttribute(a,o,h,c,l,new R),u.normal.dot(n.direction)>0&&u.normal.multiplyScalar(-1));let d={a:o,b:h,c,normal:new R,materialIndex:0};Gi.getNormal(Uo,No,Fo,d.normal),u.face=d,u.barycoord=l}return u}var qi=class i extends ct{constructor(e=1,t=1,n=1,r=1,s=1,a=1){super(),this.type="BoxGeometry",this.parameters={width:e,height:t,depth:n,widthSegments:r,heightSegments:s,depthSegments:a};let o=this;r=Math.floor(r),s=Math.floor(s),a=Math.floor(a);let h=[],c=[],u=[],l=[],d=0,p=0;function f(g,m,x,v,y,S,w,I,N,F,L){let H=S/N,$=w/F,W=S/2,ne=w/2,j=I/2,re=N+1,Y=F+1,he=0,se=0,be=new R;for(let ze=0;ze<Y;ze++){let Fe=ze*$-ne;for(let De=0;De<re;De++){let ce=De*H-W;be[g]=ce*v,be[m]=Fe*y,be[x]=j,c.push(be.x,be.y,be.z),be[g]=0,be[m]=0,be[x]=I>0?1:-1,u.push(be.x,be.y,be.z),l.push(De/N),l.push(1-ze/F),he+=1}}for(let ze=0;ze<F;ze++)for(let Fe=0;Fe<N;Fe++){let De=d+Fe+re*ze,ce=d+Fe+re*(ze+1),de=d+(Fe+1)+re*(ze+1),le=d+(Fe+1)+re*ze;h.push(De,ce,le),h.push(ce,de,le),se+=6}o.addGroup(p,se,L),p+=se,d+=he}f("z","y","x",-1,-1,n,t,e,a,s,0),f("z","y","x",1,-1,n,t,-e,a,s,1),f("x","z","y",1,1,e,n,t,r,a,2),f("x","z","y",1,-1,e,n,-t,r,a,3),f("x","y","z",1,-1,e,t,n,r,s,4),f("x","y","z",-1,-1,e,t,-n,r,s,5),this.setIndex(h),this.setAttribute("position",new Ge(c,3)),this.setAttribute("normal",new Ge(u,3)),this.setAttribute("uv",new Ge(l,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.width,e.height,e.depth,e.widthSegments,e.heightSegments,e.depthSegments)}};function Qr(i){let e={};for(let t in i){e[t]={};for(let n in i[t]){let r=i[t][n];r&&(r.isColor||r.isMatrix3||r.isMatrix4||r.isVector2||r.isVector3||r.isVector4||r.isTexture||r.isQuaternion)?r.isRenderTargetTexture?(console.warn("UniformsUtils: Textures of render targets cannot be cloned via cloneUniforms() or mergeUniforms()."),e[t][n]=null):e[t][n]=r.clone():Array.isArray(r)?e[t][n]=r.slice():e[t][n]=r}}return e}function vn(i){let e={};for(let t=0;t<i.length;t++){let n=Qr(i[t]);for(let r in n)e[r]=n[r]}return e}function vu(i){let e=i.getRenderTarget();return e===null?i.outputColorSpace:e.isXRRenderTarget===!0?e.texture.colorSpace:yt.workingColorSpace}var bf={clone:Qr,merge:vn},Ct=class extends ji{constructor(e){super(),this.isShaderMaterial=!0,this.type="ShaderMaterial",this.defines={},this.uniforms={},this.uniformsGroups=[],this.vertexShader=`void main() {
	gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
}`,this.fragmentShader=`void main() {
	gl_FragColor = vec4( 1.0, 0.0, 0.0, 1.0 );
}`,this.linewidth=1,this.wireframe=!1,this.wireframeLinewidth=1,this.fog=!1,this.lights=!1,this.clipping=!1,this.forceSinglePass=!0,this.extensions={clipCullDistance:!1,multiDraw:!1},this.defaultAttributeValues={color:[1,1,1],uv:[0,0],uv1:[0,0]},this.index0AttributeName=void 0,this.uniformsNeedUpdate=!1,this.glslVersion=null,e!==void 0&&this.setValues(e)}copy(e){return super.copy(e),this.fragmentShader=e.fragmentShader,this.vertexShader=e.vertexShader,this.uniforms=Qr(e.uniforms),this.uniformsGroups=(function(t){let n=[];for(let r=0;r<t.length;r++)n.push(t[r].clone());return n})(e.uniformsGroups),this.defines=Object.assign({},e.defines),this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.fog=e.fog,this.lights=e.lights,this.clipping=e.clipping,this.extensions=Object.assign({},e.extensions),this.glslVersion=e.glslVersion,this}toJSON(e){let t=super.toJSON(e);t.glslVersion=this.glslVersion,t.uniforms={};for(let r in this.uniforms){let s=this.uniforms[r].value;s&&s.isTexture?t.uniforms[r]={type:"t",value:s.toJSON(e).uuid}:s&&s.isColor?t.uniforms[r]={type:"c",value:s.getHex()}:s&&s.isVector2?t.uniforms[r]={type:"v2",value:s.toArray()}:s&&s.isVector3?t.uniforms[r]={type:"v3",value:s.toArray()}:s&&s.isVector4?t.uniforms[r]={type:"v4",value:s.toArray()}:s&&s.isMatrix3?t.uniforms[r]={type:"m3",value:s.toArray()}:s&&s.isMatrix4?t.uniforms[r]={type:"m4",value:s.toArray()}:t.uniforms[r]={value:s}}Object.keys(this.defines).length>0&&(t.defines=this.defines),t.vertexShader=this.vertexShader,t.fragmentShader=this.fragmentShader,t.lights=this.lights,t.clipping=this.clipping;let n={};for(let r in this.extensions)this.extensions[r]===!0&&(n[r]=!0);return Object.keys(n).length>0&&(t.extensions=n),t}},Ns=class extends on{constructor(){super(),this.isCamera=!0,this.type="Camera",this.matrixWorldInverse=new qe,this.projectionMatrix=new qe,this.projectionMatrixInverse=new qe,this.coordinateSystem=Wi,this._reversedDepth=!1}get reversedDepth(){return this._reversedDepth}copy(e,t){return super.copy(e,t),this.matrixWorldInverse.copy(e.matrixWorldInverse),this.projectionMatrix.copy(e.projectionMatrix),this.projectionMatrixInverse.copy(e.projectionMatrixInverse),this.coordinateSystem=e.coordinateSystem,this}getWorldDirection(e){return super.getWorldDirection(e).negate()}updateMatrixWorld(e){super.updateMatrixWorld(e),this.matrixWorldInverse.copy(this.matrixWorld).invert()}updateWorldMatrix(e,t){super.updateWorldMatrix(e,t),this.matrixWorldInverse.copy(this.matrixWorld).invert()}clone(){return new this.constructor().copy(this)}},xr=new R,hp=new ge,up=new ge,an=class extends Ns{constructor(e=50,t=1,n=.1,r=2e3){super(),this.isPerspectiveCamera=!0,this.type="PerspectiveCamera",this.fov=e,this.zoom=1,this.near=n,this.far=r,this.focus=10,this.aspect=t,this.view=null,this.filmGauge=35,this.filmOffset=0,this.updateProjectionMatrix()}copy(e,t){return super.copy(e,t),this.fov=e.fov,this.zoom=e.zoom,this.near=e.near,this.far=e.far,this.focus=e.focus,this.aspect=e.aspect,this.view=e.view===null?null:Object.assign({},e.view),this.filmGauge=e.filmGauge,this.filmOffset=e.filmOffset,this}setFocalLength(e){let t=.5*this.getFilmHeight()/e;this.fov=2*Ps*Math.atan(t),this.updateProjectionMatrix()}getFocalLength(){let e=Math.tan(.5*As*this.fov);return .5*this.getFilmHeight()/e}getEffectiveFOV(){return 2*Ps*Math.atan(Math.tan(.5*As*this.fov)/this.zoom)}getFilmWidth(){return this.filmGauge*Math.min(this.aspect,1)}getFilmHeight(){return this.filmGauge/Math.max(this.aspect,1)}getViewBounds(e,t,n){xr.set(-1,-1,.5).applyMatrix4(this.projectionMatrixInverse),t.set(xr.x,xr.y).multiplyScalar(-e/xr.z),xr.set(1,1,.5).applyMatrix4(this.projectionMatrixInverse),n.set(xr.x,xr.y).multiplyScalar(-e/xr.z)}getViewSize(e,t){return this.getViewBounds(e,hp,up),t.subVectors(up,hp)}setViewOffset(e,t,n,r,s,a){this.aspect=e/t,this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=e,this.view.fullHeight=t,this.view.offsetX=n,this.view.offsetY=r,this.view.width=s,this.view.height=a,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){let e=this.near,t=e*Math.tan(.5*As*this.fov)/this.zoom,n=2*t,r=this.aspect*n,s=-.5*r,a=this.view;if(this.view!==null&&this.view.enabled){let h=a.fullWidth,c=a.fullHeight;s+=a.offsetX*r/h,t-=a.offsetY*n/c,r*=a.width/h,n*=a.height/c}let o=this.filmOffset;o!==0&&(s+=e*o/this.getFilmWidth()),this.projectionMatrix.makePerspective(s,s+r,t,t-n,e,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(e){let t=super.toJSON(e);return t.object.fov=this.fov,t.object.zoom=this.zoom,t.object.near=this.near,t.object.far=this.far,t.object.focus=this.focus,t.object.aspect=this.aspect,this.view!==null&&(t.object.view=Object.assign({},this.view)),t.object.filmGauge=this.filmGauge,t.object.filmOffset=this.filmOffset,t}},Ss=-90,rl=class extends on{constructor(e,t,n){super(),this.type="CubeCamera",this.renderTarget=n,this.coordinateSystem=null,this.activeMipmapLevel=0;let r=new an(Ss,1,e,t);r.layers=this.layers,this.add(r);let s=new an(Ss,1,e,t);s.layers=this.layers,this.add(s);let a=new an(Ss,1,e,t);a.layers=this.layers,this.add(a);let o=new an(Ss,1,e,t);o.layers=this.layers,this.add(o);let h=new an(Ss,1,e,t);h.layers=this.layers,this.add(h);let c=new an(Ss,1,e,t);c.layers=this.layers,this.add(c)}updateCoordinateSystem(){let e=this.coordinateSystem,t=this.children.concat(),[n,r,s,a,o,h]=t;for(let c of t)this.remove(c);if(e===Wi)n.up.set(0,1,0),n.lookAt(1,0,0),r.up.set(0,1,0),r.lookAt(-1,0,0),s.up.set(0,0,-1),s.lookAt(0,1,0),a.up.set(0,0,1),a.lookAt(0,-1,0),o.up.set(0,1,0),o.lookAt(0,0,1),h.up.set(0,1,0),h.lookAt(0,0,-1);else{if(e!==wa)throw new Error("THREE.CubeCamera.updateCoordinateSystem(): Invalid coordinate system: "+e);n.up.set(0,-1,0),n.lookAt(-1,0,0),r.up.set(0,-1,0),r.lookAt(1,0,0),s.up.set(0,0,1),s.lookAt(0,1,0),a.up.set(0,0,-1),a.lookAt(0,-1,0),o.up.set(0,-1,0),o.lookAt(0,0,1),h.up.set(0,-1,0),h.lookAt(0,0,-1)}for(let c of t)this.add(c),c.updateMatrixWorld()}update(e,t){this.parent===null&&this.updateMatrixWorld();let{renderTarget:n,activeMipmapLevel:r}=this;this.coordinateSystem!==e.coordinateSystem&&(this.coordinateSystem=e.coordinateSystem,this.updateCoordinateSystem());let[s,a,o,h,c,u]=this.children,l=e.getRenderTarget(),d=e.getActiveCubeFace(),p=e.getActiveMipmapLevel(),f=e.xr.enabled;e.xr.enabled=!1;let g=n.texture.generateMipmaps;n.texture.generateMipmaps=!1,e.setRenderTarget(n,0,r),e.render(t,s),e.setRenderTarget(n,1,r),e.render(t,a),e.setRenderTarget(n,2,r),e.render(t,o),e.setRenderTarget(n,3,r),e.render(t,h),e.setRenderTarget(n,4,r),e.render(t,c),n.texture.generateMipmaps=g,e.setRenderTarget(n,5,r),e.render(t,u),e.setRenderTarget(l,d,p),e.xr.enabled=f,n.texture.needsPMREMUpdate=!0}},Pa=class extends fn{constructor(e=[],t=301,n,r,s,a,o,h,c,u){super(e,t,n,r,s,a,o,h,c,u),this.isCubeTexture=!0,this.flipY=!1}get images(){return this.image}set images(e){this.image=e}},sl=class extends mn{constructor(e=1,t={}){super(e,e,t),this.isWebGLCubeRenderTarget=!0;let n={width:e,height:e,depth:1},r=[n,n,n,n,n,n];this.texture=new Pa(r),this._setTextureOptions(t),this.texture.isRenderTargetTexture=!0}fromEquirectangularTexture(e,t){this.texture.type=t.type,this.texture.colorSpace=t.colorSpace,this.texture.generateMipmaps=t.generateMipmaps,this.texture.minFilter=t.minFilter,this.texture.magFilter=t.magFilter;let n={uniforms:{tEquirect:{value:null}},vertexShader:`

				varying vec3 vWorldDirection;

				vec3 transformDirection( in vec3 dir, in mat4 matrix ) {

					return normalize( ( matrix * vec4( dir, 0.0 ) ).xyz );

				}

				void main() {

					vWorldDirection = transformDirection( position, modelMatrix );

					#include <begin_vertex>
					#include <project_vertex>

				}
			`,fragmentShader:`

				uniform sampler2D tEquirect;

				varying vec3 vWorldDirection;

				#include <common>

				void main() {

					vec3 direction = normalize( vWorldDirection );

					vec2 sampleUV = equirectUv( direction );

					gl_FragColor = texture2D( tEquirect, sampleUV );

				}
			`},r=new qi(5,5,5),s=new Ct({name:"CubemapFromEquirect",uniforms:Qr(n.uniforms),vertexShader:n.vertexShader,fragmentShader:n.fragmentShader,side:1,blending:0});s.uniforms.tEquirect.value=t;let a=new et(r,s),o=t.minFilter;return t.minFilter===$i&&(t.minFilter=Si),new rl(1,10,this).update(e,a),t.minFilter=o,a.geometry.dispose(),a.material.dispose(),this}clear(e,t=!0,n=!0,r=!0){let s=e.getRenderTarget();for(let a=0;a<6;a++)e.setRenderTarget(this,a),e.clear(t,n,r);e.setRenderTarget(s)}},qt=class extends on{constructor(){super(),this.isGroup=!0,this.type="Group"}},dg={type:"move"},Fs=class{constructor(){this._targetRay=null,this._grip=null,this._hand=null}getHandSpace(){return this._hand===null&&(this._hand=new qt,this._hand.matrixAutoUpdate=!1,this._hand.visible=!1,this._hand.joints={},this._hand.inputState={pinching:!1}),this._hand}getTargetRaySpace(){return this._targetRay===null&&(this._targetRay=new qt,this._targetRay.matrixAutoUpdate=!1,this._targetRay.visible=!1,this._targetRay.hasLinearVelocity=!1,this._targetRay.linearVelocity=new R,this._targetRay.hasAngularVelocity=!1,this._targetRay.angularVelocity=new R),this._targetRay}getGripSpace(){return this._grip===null&&(this._grip=new qt,this._grip.matrixAutoUpdate=!1,this._grip.visible=!1,this._grip.hasLinearVelocity=!1,this._grip.linearVelocity=new R,this._grip.hasAngularVelocity=!1,this._grip.angularVelocity=new R),this._grip}dispatchEvent(e){return this._targetRay!==null&&this._targetRay.dispatchEvent(e),this._grip!==null&&this._grip.dispatchEvent(e),this._hand!==null&&this._hand.dispatchEvent(e),this}connect(e){if(e&&e.hand){let t=this._hand;if(t)for(let n of e.hand.values())this._getHandJoint(t,n)}return this.dispatchEvent({type:"connected",data:e}),this}disconnect(e){return this.dispatchEvent({type:"disconnected",data:e}),this._targetRay!==null&&(this._targetRay.visible=!1),this._grip!==null&&(this._grip.visible=!1),this._hand!==null&&(this._hand.visible=!1),this}update(e,t,n){let r=null,s=null,a=null,o=this._targetRay,h=this._grip,c=this._hand;if(e&&t.session.visibilityState!=="visible-blurred"){if(c&&e.hand){a=!0;for(let g of e.hand.values()){let m=t.getJointPose(g,n),x=this._getHandJoint(c,g);m!==null&&(x.matrix.fromArray(m.transform.matrix),x.matrix.decompose(x.position,x.rotation,x.scale),x.matrixWorldNeedsUpdate=!0,x.jointRadius=m.radius),x.visible=m!==null}let u=c.joints["index-finger-tip"],l=c.joints["thumb-tip"],d=u.position.distanceTo(l.position),p=.02,f=.005;c.inputState.pinching&&d>p+f?(c.inputState.pinching=!1,this.dispatchEvent({type:"pinchend",handedness:e.handedness,target:this})):!c.inputState.pinching&&d<=p-f&&(c.inputState.pinching=!0,this.dispatchEvent({type:"pinchstart",handedness:e.handedness,target:this}))}else h!==null&&e.gripSpace&&(s=t.getPose(e.gripSpace,n),s!==null&&(h.matrix.fromArray(s.transform.matrix),h.matrix.decompose(h.position,h.rotation,h.scale),h.matrixWorldNeedsUpdate=!0,s.linearVelocity?(h.hasLinearVelocity=!0,h.linearVelocity.copy(s.linearVelocity)):h.hasLinearVelocity=!1,s.angularVelocity?(h.hasAngularVelocity=!0,h.angularVelocity.copy(s.angularVelocity)):h.hasAngularVelocity=!1));o!==null&&(r=t.getPose(e.targetRaySpace,n),r===null&&s!==null&&(r=s),r!==null&&(o.matrix.fromArray(r.transform.matrix),o.matrix.decompose(o.position,o.rotation,o.scale),o.matrixWorldNeedsUpdate=!0,r.linearVelocity?(o.hasLinearVelocity=!0,o.linearVelocity.copy(r.linearVelocity)):o.hasLinearVelocity=!1,r.angularVelocity?(o.hasAngularVelocity=!0,o.angularVelocity.copy(r.angularVelocity)):o.hasAngularVelocity=!1,this.dispatchEvent(dg)))}return o!==null&&(o.visible=r!==null),h!==null&&(h.visible=s!==null),c!==null&&(c.visible=a!==null),this}_getHandJoint(e,t){if(e.joints[t.jointName]===void 0){let n=new qt;n.matrixAutoUpdate=!1,n.visible=!1,e.joints[t.jointName]=n,e.add(n)}return e.joints[t.jointName]}};var br=class extends on{constructor(){super(),this.isScene=!0,this.type="Scene",this.background=null,this.environment=null,this.fog=null,this.backgroundBlurriness=0,this.backgroundIntensity=1,this.backgroundRotation=new tn,this.environmentIntensity=1,this.environmentRotation=new tn,this.overrideMaterial=null,typeof __THREE_DEVTOOLS__!="undefined"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}copy(e,t){return super.copy(e,t),e.background!==null&&(this.background=e.background.clone()),e.environment!==null&&(this.environment=e.environment.clone()),e.fog!==null&&(this.fog=e.fog.clone()),this.backgroundBlurriness=e.backgroundBlurriness,this.backgroundIntensity=e.backgroundIntensity,this.backgroundRotation.copy(e.backgroundRotation),this.environmentIntensity=e.environmentIntensity,this.environmentRotation.copy(e.environmentRotation),e.overrideMaterial!==null&&(this.overrideMaterial=e.overrideMaterial.clone()),this.matrixAutoUpdate=e.matrixAutoUpdate,this}toJSON(e){let t=super.toJSON(e);return this.fog!==null&&(t.object.fog=this.fog.toJSON()),this.backgroundBlurriness>0&&(t.object.backgroundBlurriness=this.backgroundBlurriness),this.backgroundIntensity!==1&&(t.object.backgroundIntensity=this.backgroundIntensity),t.object.backgroundRotation=this.backgroundRotation.toArray(),this.environmentIntensity!==1&&(t.object.environmentIntensity=this.environmentIntensity),t.object.environmentRotation=this.environmentRotation.toArray(),t}};var vy=new R;var xy=new R,yy=new R,_y=new R,My=new ge,by=new ge,Sy=new qe,Ty=new R,Ey=new R,wy=new R,Ay=new ge,Ry=new ge,Cy=new ge;var Py=new R,Iy=new R;var Ly=new R,Dy=new bt,Uy=new bt,Ny=new R,Fy=new qe,By=new R,Oy=new Jn,zy=new qe,ky=new Mr;var al=class extends fn{constructor(e=null,t=1,n=1,r,s,a,o,h,c=1003,u=1003,l,d){super(null,a,o,h,c,u,r,s,l,d),this.isDataTexture=!0,this.image={data:e,width:t,height:n},this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}},Hy=new qe,Gy=new qe;var Bs=class extends st{constructor(e,t,n,r=1){super(e,t,n),this.isInstancedBufferAttribute=!0,this.meshPerAttribute=r}copy(e){return super.copy(e),this.meshPerAttribute=e.meshPerAttribute,this}toJSON(){let e=super.toJSON();return e.meshPerAttribute=this.meshPerAttribute,e.isInstancedBufferAttribute=!0,e}},Ts=new qe,dp=new qe,ko=[],pp=new Yn,pg=new qe,xa=new et,ya=new Jn,Sr=class extends et{constructor(e,t,n){super(e,t),this.isInstancedMesh=!0,this.instanceMatrix=new Bs(new Float32Array(16*n),16),this.instanceColor=null,this.morphTexture=null,this.count=n,this.boundingBox=null,this.boundingSphere=null;for(let r=0;r<n;r++)this.setMatrixAt(r,pg)}computeBoundingBox(){let e=this.geometry,t=this.count;this.boundingBox===null&&(this.boundingBox=new Yn),e.boundingBox===null&&e.computeBoundingBox(),this.boundingBox.makeEmpty();for(let n=0;n<t;n++)this.getMatrixAt(n,Ts),pp.copy(e.boundingBox).applyMatrix4(Ts),this.boundingBox.union(pp)}computeBoundingSphere(){let e=this.geometry,t=this.count;this.boundingSphere===null&&(this.boundingSphere=new Jn),e.boundingSphere===null&&e.computeBoundingSphere(),this.boundingSphere.makeEmpty();for(let n=0;n<t;n++)this.getMatrixAt(n,Ts),ya.copy(e.boundingSphere).applyMatrix4(Ts),this.boundingSphere.union(ya)}copy(e,t){return super.copy(e,t),this.instanceMatrix.copy(e.instanceMatrix),e.morphTexture!==null&&(this.morphTexture=e.morphTexture.clone()),e.instanceColor!==null&&(this.instanceColor=e.instanceColor.clone()),this.count=e.count,e.boundingBox!==null&&(this.boundingBox=e.boundingBox.clone()),e.boundingSphere!==null&&(this.boundingSphere=e.boundingSphere.clone()),this}getColorAt(e,t){t.fromArray(this.instanceColor.array,3*e)}getMatrixAt(e,t){t.fromArray(this.instanceMatrix.array,16*e)}getMorphAt(e,t){let n=t.morphTargetInfluences,r=this.morphTexture.source.data.data,s=e*(n.length+1)+1;for(let a=0;a<n.length;a++)n[a]=r[s+a]}raycast(e,t){let n=this.matrixWorld,r=this.count;if(xa.geometry=this.geometry,xa.material=this.material,xa.material!==void 0&&(this.boundingSphere===null&&this.computeBoundingSphere(),ya.copy(this.boundingSphere),ya.applyMatrix4(n),e.ray.intersectsSphere(ya)!==!1))for(let s=0;s<r;s++){this.getMatrixAt(s,Ts),dp.multiplyMatrices(n,Ts),xa.matrixWorld=dp,xa.raycast(e,ko);for(let a=0,o=ko.length;a<o;a++){let h=ko[a];h.instanceId=s,h.object=this,t.push(h)}ko.length=0}}setColorAt(e,t){this.instanceColor===null&&(this.instanceColor=new Bs(new Float32Array(3*this.instanceMatrix.count).fill(1),3)),t.toArray(this.instanceColor.array,3*e)}setMatrixAt(e,t){t.toArray(this.instanceMatrix.array,16*e)}setMorphAt(e,t){let n=t.morphTargetInfluences,r=n.length+1;this.morphTexture===null&&(this.morphTexture=new al(new Float32Array(r*this.count),r,this.count,Kl,ri));let s=this.morphTexture.source.data.data,a=0;for(let c=0;c<n.length;c++)a+=n[c];let o=this.geometry.morphTargetsRelative?1:1-a,h=r*e;s[h]=o,s.set(n,h+1)}updateMorphTargets(){}dispose(){this.dispatchEvent({type:"dispose"}),this.morphTexture!==null&&(this.morphTexture.dispose(),this.morphTexture=null)}},lh=new R,fg=new R,mg=new lt,yi=class{constructor(e=new R(1,0,0),t=0){this.isPlane=!0,this.normal=e,this.constant=t}set(e,t){return this.normal.copy(e),this.constant=t,this}setComponents(e,t,n,r){return this.normal.set(e,t,n),this.constant=r,this}setFromNormalAndCoplanarPoint(e,t){return this.normal.copy(e),this.constant=-t.dot(this.normal),this}setFromCoplanarPoints(e,t,n){let r=lh.subVectors(n,t).cross(fg.subVectors(e,t)).normalize();return this.setFromNormalAndCoplanarPoint(r,e),this}copy(e){return this.normal.copy(e.normal),this.constant=e.constant,this}normalize(){let e=1/this.normal.length();return this.normal.multiplyScalar(e),this.constant*=e,this}negate(){return this.constant*=-1,this.normal.negate(),this}distanceToPoint(e){return this.normal.dot(e)+this.constant}distanceToSphere(e){return this.distanceToPoint(e.center)-e.radius}projectPoint(e,t){return t.copy(e).addScaledVector(this.normal,-this.distanceToPoint(e))}intersectLine(e,t){let n=e.delta(lh),r=this.normal.dot(n);if(r===0)return this.distanceToPoint(e.start)===0?t.copy(e.start):null;let s=-(e.start.dot(this.normal)+this.constant)/r;return s<0||s>1?null:t.copy(e.start).addScaledVector(n,s)}intersectsLine(e){let t=this.distanceToPoint(e.start),n=this.distanceToPoint(e.end);return t<0&&n>0||n<0&&t>0}intersectsBox(e){return e.intersectsPlane(this)}intersectsSphere(e){return e.intersectsPlane(this)}coplanarPoint(e){return e.copy(this.normal).multiplyScalar(-this.constant)}applyMatrix4(e,t){let n=t||mg.getNormalMatrix(e),r=this.coplanarPoint(lh).applyMatrix4(e),s=this.normal.applyMatrix3(n).normalize();return this.constant=-r.dot(s),this}translate(e){return this.constant-=e.dot(this.normal),this}equals(e){return e.normal.equals(this.normal)&&e.constant===this.constant}clone(){return new this.constructor().copy(this)}},Hr=new Jn,gg=new ge(.5,.5),Ho=new R,Tr=class{constructor(e=new yi,t=new yi,n=new yi,r=new yi,s=new yi,a=new yi){this.planes=[e,t,n,r,s,a]}set(e,t,n,r,s,a){let o=this.planes;return o[0].copy(e),o[1].copy(t),o[2].copy(n),o[3].copy(r),o[4].copy(s),o[5].copy(a),this}copy(e){let t=this.planes;for(let n=0;n<6;n++)t[n].copy(e.planes[n]);return this}setFromProjectionMatrix(e,t=2e3,n=!1){let r=this.planes,s=e.elements,a=s[0],o=s[1],h=s[2],c=s[3],u=s[4],l=s[5],d=s[6],p=s[7],f=s[8],g=s[9],m=s[10],x=s[11],v=s[12],y=s[13],S=s[14],w=s[15];if(r[0].setComponents(c-a,p-u,x-f,w-v).normalize(),r[1].setComponents(c+a,p+u,x+f,w+v).normalize(),r[2].setComponents(c+o,p+l,x+g,w+y).normalize(),r[3].setComponents(c-o,p-l,x-g,w-y).normalize(),n)r[4].setComponents(h,d,m,S).normalize(),r[5].setComponents(c-h,p-d,x-m,w-S).normalize();else if(r[4].setComponents(c-h,p-d,x-m,w-S).normalize(),t===Wi)r[5].setComponents(c+h,p+d,x+m,w+S).normalize();else{if(t!==wa)throw new Error("THREE.Frustum.setFromProjectionMatrix(): Invalid coordinate system: "+t);r[5].setComponents(h,d,m,S).normalize()}return this}intersectsObject(e){if(e.boundingSphere!==void 0)e.boundingSphere===null&&e.computeBoundingSphere(),Hr.copy(e.boundingSphere).applyMatrix4(e.matrixWorld);else{let t=e.geometry;t.boundingSphere===null&&t.computeBoundingSphere(),Hr.copy(t.boundingSphere).applyMatrix4(e.matrixWorld)}return this.intersectsSphere(Hr)}intersectsSprite(e){Hr.center.set(0,0,0);let t=gg.distanceTo(e.center);return Hr.radius=.7071067811865476+t,Hr.applyMatrix4(e.matrixWorld),this.intersectsSphere(Hr)}intersectsSphere(e){let t=this.planes,n=e.center,r=-e.radius;for(let s=0;s<6;s++)if(t[s].distanceToPoint(n)<r)return!1;return!0}intersectsBox(e){let t=this.planes;for(let n=0;n<6;n++){let r=t[n];if(Ho.x=r.normal.x>0?e.max.x:e.min.x,Ho.y=r.normal.y>0?e.max.y:e.min.y,Ho.z=r.normal.z>0?e.max.z:e.min.z,r.distanceToPoint(Ho)<0)return!1}return!0}containsPoint(e){let t=this.planes;for(let n=0;n<6;n++)if(t[n].distanceToPoint(e)<0)return!1;return!0}clone(){return new this.constructor().copy(this)}},vi=new qe,xi=new Tr,ol=class i{constructor(){this.coordinateSystem=Wi}intersectsObject(e,t){if(!t.isArrayCamera||t.cameras.length===0)return!1;for(let n=0;n<t.cameras.length;n++){let r=t.cameras[n];if(vi.multiplyMatrices(r.projectionMatrix,r.matrixWorldInverse),xi.setFromProjectionMatrix(vi,r.coordinateSystem,r.reversedDepth),xi.intersectsObject(e))return!0}return!1}intersectsSprite(e,t){if(!t||!t.cameras||t.cameras.length===0)return!1;for(let n=0;n<t.cameras.length;n++){let r=t.cameras[n];if(vi.multiplyMatrices(r.projectionMatrix,r.matrixWorldInverse),xi.setFromProjectionMatrix(vi,r.coordinateSystem,r.reversedDepth),xi.intersectsSprite(e))return!0}return!1}intersectsSphere(e,t){if(!t||!t.cameras||t.cameras.length===0)return!1;for(let n=0;n<t.cameras.length;n++){let r=t.cameras[n];if(vi.multiplyMatrices(r.projectionMatrix,r.matrixWorldInverse),xi.setFromProjectionMatrix(vi,r.coordinateSystem,r.reversedDepth),xi.intersectsSphere(e))return!0}return!1}intersectsBox(e,t){if(!t||!t.cameras||t.cameras.length===0)return!1;for(let n=0;n<t.cameras.length;n++){let r=t.cameras[n];if(vi.multiplyMatrices(r.projectionMatrix,r.matrixWorldInverse),xi.setFromProjectionMatrix(vi,r.coordinateSystem,r.reversedDepth),xi.intersectsBox(e))return!0}return!1}containsPoint(e,t){if(!t||!t.cameras||t.cameras.length===0)return!1;for(let n=0;n<t.cameras.length;n++){let r=t.cameras[n];if(vi.multiplyMatrices(r.projectionMatrix,r.matrixWorldInverse),xi.setFromProjectionMatrix(vi,r.coordinateSystem,r.reversedDepth),xi.containsPoint(e))return!0}return!1}clone(){return new i}};var _h=class{constructor(){this.index=0,this.pool=[],this.list=[]}push(e,t,n,r){let s=this.pool,a=this.list;this.index>=s.length&&s.push({start:-1,count:-1,z:-1,index:-1});let o=s[this.index];a.push(o),this.index++,o.start=e,o.count=t,o.z=n,o.index=r}reset(){this.list.length=0,this.index=0}},Vy=new qe,Wy=new He(1,1,1),Xy=new Tr,jy=new ol,qy=new Yn,Yy=new Jn,Jy=new R,Zy=new R,Ky=new R,$y=new _h,Qy=new et;var e_=new R,t_=new R,n_=new qe,i_=new Mr,r_=new Jn,s_=new R,a_=new R;var o_=new R,l_=new R;var ll=class extends ji{constructor(e){super(),this.isPointsMaterial=!0,this.type="PointsMaterial",this.color=new He(16777215),this.map=null,this.alphaMap=null,this.size=1,this.sizeAttenuation=!0,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.alphaMap=e.alphaMap,this.size=e.size,this.sizeAttenuation=e.sizeAttenuation,this.fog=e.fog,this}},fp=new qe,Mh=new Mr,Go=new Jn,Vo=new R,Yi=class extends on{constructor(e=new ct,t=new ll){super(),this.isPoints=!0,this.type="Points",this.geometry=e,this.material=t,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.updateMorphTargets()}copy(e,t){return super.copy(e,t),this.material=Array.isArray(e.material)?e.material.slice():e.material,this.geometry=e.geometry,this}raycast(e,t){let n=this.geometry,r=this.matrixWorld,s=e.params.Points.threshold,a=n.drawRange;if(n.boundingSphere===null&&n.computeBoundingSphere(),Go.copy(n.boundingSphere),Go.applyMatrix4(r),Go.radius+=s,e.ray.intersectsSphere(Go)===!1)return;fp.copy(r).invert(),Mh.copy(e.ray).applyMatrix4(fp);let o=s/((this.scale.x+this.scale.y+this.scale.z)/3),h=o*o,c=n.index,u=n.attributes.position;if(c!==null)for(let l=Math.max(0,a.start),d=Math.min(c.count,a.start+a.count);l<d;l++){let p=c.getX(l);Vo.fromBufferAttribute(u,p),mp(Vo,p,h,r,e,t,this)}else for(let l=Math.max(0,a.start),d=Math.min(u.count,a.start+a.count);l<d;l++)Vo.fromBufferAttribute(u,l),mp(Vo,l,h,r,e,t,this)}updateMorphTargets(){let e=this.geometry.morphAttributes,t=Object.keys(e);if(t.length>0){let n=e[t[0]];if(n!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let r=0,s=n.length;r<s;r++){let a=n[r].name||String(r);this.morphTargetInfluences.push(0),this.morphTargetDictionary[a]=r}}}}};function mp(i,e,t,n,r,s,a){let o=Mh.distanceSqToPoint(i);if(o<t){let h=new R;Mh.closestPointToPoint(i,h),h.applyMatrix4(n);let c=r.ray.origin.distanceTo(h);if(c<r.near||c>r.far)return;s.push({distance:c,distanceToRay:Math.sqrt(o),point:h,index:e,face:null,faceIndex:null,barycoord:null,object:a})}}var Ji=class extends fn{constructor(e,t,n,r,s,a,o,h,c){super(e,t,n,r,s,a,o,h,c),this.isCanvasTexture=!0,this.needsUpdate=!0}},Ia=class extends fn{constructor(e,t,n=1014,r,s,a,o=1003,h=1003,c,u=1026,l=1){if(u!==Ja&&u!==1027)throw new Error("DepthTexture format must be either THREE.DepthFormat or THREE.DepthStencilFormat");super({width:e,height:t,depth:l},r,s,a,o,h,u,n,c),this.isDepthTexture=!0,this.flipY=!1,this.generateMipmaps=!1,this.compareFunction=null}copy(e){return super.copy(e),this.source=new Ds(Object.assign({},e.image)),this.compareFunction=e.compareFunction,this}toJSON(e){let t=super.toJSON(e);return this.compareFunction!==null&&(t.compareFunction=this.compareFunction),t}},La=class extends fn{constructor(e=null){super(),this.sourceTexture=e,this.isExternalTexture=!0}copy(e){return super.copy(e),this.sourceTexture=e.sourceTexture,this}},cl=class i extends ct{constructor(e=1,t=1,n=4,r=8,s=1){super(),this.type="CapsuleGeometry",this.parameters={radius:e,height:t,capSegments:n,radialSegments:r,heightSegments:s},t=Math.max(0,t),n=Math.max(1,Math.floor(n)),r=Math.max(3,Math.floor(r)),s=Math.max(1,Math.floor(s));let a=[],o=[],h=[],c=[],u=t/2,l=Math.PI/2*e,d=t,p=2*l+d,f=2*n+s,g=r+1,m=new R,x=new R;for(let v=0;v<=f;v++){let y=0,S=0,w=0,I=0;if(v<=n){let L=v/n,H=L*Math.PI/2;S=-u-e*Math.cos(H),w=e*Math.sin(H),I=-e*Math.cos(H),y=L*l}else if(v<=n+s){let L=(v-n)/s;S=L*t-u,w=e,I=0,y=l+L*d}else{let L=(v-n-s)/n,H=L*Math.PI/2;S=u+e*Math.sin(H),w=e*Math.cos(H),I=e*Math.sin(H),y=l+d+L*l}let N=Math.max(0,Math.min(1,y/p)),F=0;v===0?F=.5/r:v===f&&(F=-.5/r);for(let L=0;L<=r;L++){let H=L/r,$=H*Math.PI*2,W=Math.sin($),ne=Math.cos($);x.x=-w*ne,x.y=S,x.z=w*W,o.push(x.x,x.y,x.z),m.set(-w*ne,I,w*W),m.normalize(),h.push(m.x,m.y,m.z),c.push(H+F,N)}if(v>0){let L=(v-1)*g;for(let H=0;H<r;H++){let $=L+H,W=L+H+1,ne=v*g+H,j=v*g+H+1;a.push($,W,ne),a.push(W,j,ne)}}}this.setIndex(a),this.setAttribute("position",new Ge(o,3)),this.setAttribute("normal",new Ge(h,3)),this.setAttribute("uv",new Ge(c,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radius,e.height,e.capSegments,e.radialSegments,e.heightSegments)}},Er=class i extends ct{constructor(e=1,t=32,n=0,r=2*Math.PI){super(),this.type="CircleGeometry",this.parameters={radius:e,segments:t,thetaStart:n,thetaLength:r},t=Math.max(3,t);let s=[],a=[],o=[],h=[],c=new R,u=new ge;a.push(0,0,0),o.push(0,0,1),h.push(.5,.5);for(let l=0,d=3;l<=t;l++,d+=3){let p=n+l/t*r;c.x=e*Math.cos(p),c.y=e*Math.sin(p),a.push(c.x,c.y,c.z),o.push(0,0,1),u.x=(a[d]/e+1)/2,u.y=(a[d+1]/e+1)/2,h.push(u.x,u.y)}for(let l=1;l<=t;l++)s.push(l,l+1,0);this.setIndex(s),this.setAttribute("position",new Ge(a,3)),this.setAttribute("normal",new Ge(o,3)),this.setAttribute("uv",new Ge(h,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radius,e.segments,e.thetaStart,e.thetaLength)}},zn=class i extends ct{constructor(e=1,t=1,n=1,r=32,s=1,a=!1,o=0,h=2*Math.PI){super(),this.type="CylinderGeometry",this.parameters={radiusTop:e,radiusBottom:t,height:n,radialSegments:r,heightSegments:s,openEnded:a,thetaStart:o,thetaLength:h};let c=this;r=Math.floor(r),s=Math.floor(s);let u=[],l=[],d=[],p=[],f=0,g=[],m=n/2,x=0;function v(y){let S=f,w=new ge,I=new R,N=0,F=y===!0?e:t,L=y===!0?1:-1;for(let $=1;$<=r;$++)l.push(0,m*L,0),d.push(0,L,0),p.push(.5,.5),f++;let H=f;for(let $=0;$<=r;$++){let W=$/r*h+o,ne=Math.cos(W),j=Math.sin(W);I.x=F*j,I.y=m*L,I.z=F*ne,l.push(I.x,I.y,I.z),d.push(0,L,0),w.x=.5*ne+.5,w.y=.5*j*L+.5,p.push(w.x,w.y),f++}for(let $=0;$<r;$++){let W=S+$,ne=H+$;y===!0?u.push(ne,ne+1,W):u.push(ne+1,ne,W),N+=3}c.addGroup(x,N,y===!0?1:2),x+=N}(function(){let y=new R,S=new R,w=0,I=(t-e)/n;for(let N=0;N<=s;N++){let F=[],L=N/s,H=L*(t-e)+e;for(let $=0;$<=r;$++){let W=$/r,ne=W*h+o,j=Math.sin(ne),re=Math.cos(ne);S.x=H*j,S.y=-L*n+m,S.z=H*re,l.push(S.x,S.y,S.z),y.set(j,I,re).normalize(),d.push(y.x,y.y,y.z),p.push(W,1-L),F.push(f++)}g.push(F)}for(let N=0;N<r;N++)for(let F=0;F<s;F++){let L=g[F][N],H=g[F+1][N],$=g[F+1][N+1],W=g[F][N+1];(e>0||F!==0)&&(u.push(L,H,W),w+=3),(t>0||F!==s-1)&&(u.push(H,$,W),w+=3)}c.addGroup(x,w,0),x+=w})(),a===!1&&(e>0&&v(!0),t>0&&v(!1)),this.setIndex(u),this.setAttribute("position",new Ge(l,3)),this.setAttribute("normal",new Ge(d,3)),this.setAttribute("uv",new Ge(p,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radiusTop,e.radiusBottom,e.height,e.radialSegments,e.heightSegments,e.openEnded,e.thetaStart,e.thetaLength)}},hl=class i extends zn{constructor(e=1,t=1,n=32,r=1,s=!1,a=0,o=2*Math.PI){super(0,e,t,n,r,s,a,o),this.type="ConeGeometry",this.parameters={radius:e,height:t,radialSegments:n,heightSegments:r,openEnded:s,thetaStart:a,thetaLength:o}}static fromJSON(e){return new i(e.radius,e.height,e.radialSegments,e.heightSegments,e.openEnded,e.thetaStart,e.thetaLength)}},wr=class i extends ct{constructor(e=[],t=[],n=1,r=0){super(),this.type="PolyhedronGeometry",this.parameters={vertices:e,indices:t,radius:n,detail:r};let s=[],a=[];function o(p,f,g,m){let x=m+1,v=[];for(let y=0;y<=x;y++){v[y]=[];let S=p.clone().lerp(g,y/x),w=f.clone().lerp(g,y/x),I=x-y;for(let N=0;N<=I;N++)v[y][N]=N===0&&y===x?S:S.clone().lerp(w,N/I)}for(let y=0;y<x;y++)for(let S=0;S<2*(x-y)-1;S++){let w=Math.floor(S/2);S%2==0?(h(v[y][w+1]),h(v[y+1][w]),h(v[y][w])):(h(v[y][w+1]),h(v[y+1][w+1]),h(v[y+1][w]))}}function h(p){s.push(p.x,p.y,p.z)}function c(p,f){let g=3*p;f.x=e[g+0],f.y=e[g+1],f.z=e[g+2]}function u(p,f,g,m){m<0&&p.x===1&&(a[f]=p.x-1),g.x===0&&g.z===0&&(a[f]=m/2/Math.PI+.5)}function l(p){return Math.atan2(p.z,-p.x)}function d(p){return Math.atan2(-p.y,Math.sqrt(p.x*p.x+p.z*p.z))}(function(p){let f=new R,g=new R,m=new R;for(let x=0;x<t.length;x+=3)c(t[x+0],f),c(t[x+1],g),c(t[x+2],m),o(f,g,m,p)})(r),(function(p){let f=new R;for(let g=0;g<s.length;g+=3)f.x=s[g+0],f.y=s[g+1],f.z=s[g+2],f.normalize().multiplyScalar(p),s[g+0]=f.x,s[g+1]=f.y,s[g+2]=f.z})(n),(function(){let p=new R;for(let f=0;f<s.length;f+=3){p.x=s[f+0],p.y=s[f+1],p.z=s[f+2];let g=l(p)/2/Math.PI+.5,m=d(p)/Math.PI+.5;a.push(g,1-m)}(function(){let f=new R,g=new R,m=new R,x=new R,v=new ge,y=new ge,S=new ge;for(let w=0,I=0;w<s.length;w+=9,I+=6){f.set(s[w+0],s[w+1],s[w+2]),g.set(s[w+3],s[w+4],s[w+5]),m.set(s[w+6],s[w+7],s[w+8]),v.set(a[I+0],a[I+1]),y.set(a[I+2],a[I+3]),S.set(a[I+4],a[I+5]),x.copy(f).add(g).add(m).divideScalar(3);let N=l(x);u(v,I+0,f,N),u(y,I+2,g,N),u(S,I+4,m,N)}})(),(function(){for(let f=0;f<a.length;f+=6){let g=a[f+0],m=a[f+2],x=a[f+4],v=Math.max(g,m,x),y=Math.min(g,m,x);v>.9&&y<.1&&(g<.2&&(a[f+0]+=1),m<.2&&(a[f+2]+=1),x<.2&&(a[f+4]+=1))}})()})(),this.setAttribute("position",new Ge(s,3)),this.setAttribute("normal",new Ge(s.slice(),3)),this.setAttribute("uv",new Ge(a,2)),r===0?this.computeVertexNormals():this.normalizeNormals()}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.vertices,e.indices,e.radius,e.details)}},ul=class i extends wr{constructor(e=1,t=0){let n=(1+Math.sqrt(5))/2,r=1/n;super([-1,-1,-1,-1,-1,1,-1,1,-1,-1,1,1,1,-1,-1,1,-1,1,1,1,-1,1,1,1,0,-r,-n,0,-r,n,0,r,-n,0,r,n,-r,-n,0,-r,n,0,r,-n,0,r,n,0,-n,0,-r,n,0,-r,-n,0,r,n,0,r],[3,11,7,3,7,15,3,15,13,7,19,17,7,17,6,7,6,15,17,4,8,17,8,10,17,10,6,8,0,16,8,16,2,8,2,10,0,12,1,0,1,18,0,18,16,6,10,2,6,2,13,6,13,15,2,16,18,2,18,3,2,3,13,18,1,9,18,9,11,18,11,3,4,14,12,4,12,0,4,0,8,11,9,5,11,5,19,11,19,7,19,5,14,19,14,4,19,4,17,1,12,14,1,14,5,1,5,9],e,t),this.type="DodecahedronGeometry",this.parameters={radius:e,detail:t}}static fromJSON(e){return new i(e.radius,e.detail)}},Wo=new R,Xo=new R,ch=new R,jo=new Gi,dl=class extends ct{constructor(e=null,t=1){if(super(),this.type="EdgesGeometry",this.parameters={geometry:e,thresholdAngle:t},e!==null){let r=Math.pow(10,4),s=Math.cos(As*t),a=e.getIndex(),o=e.getAttribute("position"),h=a?a.count:o.count,c=[0,0,0],u=["a","b","c"],l=new Array(3),d={},p=[];for(let f=0;f<h;f+=3){a?(c[0]=a.getX(f),c[1]=a.getX(f+1),c[2]=a.getX(f+2)):(c[0]=f,c[1]=f+1,c[2]=f+2);let{a:g,b:m,c:x}=jo;if(g.fromBufferAttribute(o,c[0]),m.fromBufferAttribute(o,c[1]),x.fromBufferAttribute(o,c[2]),jo.getNormal(ch),l[0]=`${Math.round(g.x*r)},${Math.round(g.y*r)},${Math.round(g.z*r)}`,l[1]=`${Math.round(m.x*r)},${Math.round(m.y*r)},${Math.round(m.z*r)}`,l[2]=`${Math.round(x.x*r)},${Math.round(x.y*r)},${Math.round(x.z*r)}`,l[0]!==l[1]&&l[1]!==l[2]&&l[2]!==l[0])for(let v=0;v<3;v++){let y=(v+1)%3,S=l[v],w=l[y],I=jo[u[v]],N=jo[u[y]],F=`${S}_${w}`,L=`${w}_${S}`;L in d&&d[L]?(ch.dot(d[L].normal)<=s&&(p.push(I.x,I.y,I.z),p.push(N.x,N.y,N.z)),d[L]=null):F in d||(d[F]={index0:c[v],index1:c[y],normal:ch.clone()})}}for(let f in d)if(d[f]){let{index0:g,index1:m}=d[f];Wo.fromBufferAttribute(o,g),Xo.fromBufferAttribute(o,m),p.push(Wo.x,Wo.y,Wo.z),p.push(Xo.x,Xo.y,Xo.z)}this.setAttribute("position",new Ge(p,3))}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}},kn=class{constructor(){this.type="Curve",this.arcLengthDivisions=200,this.needsUpdate=!1,this.cacheArcLengths=null}getPoint(){console.warn("THREE.Curve: .getPoint() not implemented.")}getPointAt(e,t){let n=this.getUtoTmapping(e);return this.getPoint(n,t)}getPoints(e=5){let t=[];for(let n=0;n<=e;n++)t.push(this.getPoint(n/e));return t}getSpacedPoints(e=5){let t=[];for(let n=0;n<=e;n++)t.push(this.getPointAt(n/e));return t}getLength(){let e=this.getLengths();return e[e.length-1]}getLengths(e=this.arcLengthDivisions){if(this.cacheArcLengths&&this.cacheArcLengths.length===e+1&&!this.needsUpdate)return this.cacheArcLengths;this.needsUpdate=!1;let t=[],n,r=this.getPoint(0),s=0;t.push(0);for(let a=1;a<=e;a++)n=this.getPoint(a/e),s+=n.distanceTo(r),t.push(s),r=n;return this.cacheArcLengths=t,t}updateArcLengths(){this.needsUpdate=!0,this.getLengths()}getUtoTmapping(e,t=null){let n=this.getLengths(),r=0,s=n.length,a;a=t||e*n[s-1];let o,h=0,c=s-1;for(;h<=c;)if(r=Math.floor(h+(c-h)/2),o=n[r]-a,o<0)h=r+1;else{if(!(o>0)){c=r;break}c=r-1}if(r=c,n[r]===a)return r/(s-1);let u=n[r];return(r+(a-u)/(n[r+1]-u))/(s-1)}getTangent(e,t){let r=e-1e-4,s=e+1e-4;r<0&&(r=0),s>1&&(s=1);let a=this.getPoint(r),o=this.getPoint(s),h=t||(a.isVector2?new ge:new R);return h.copy(o).sub(a).normalize(),h}getTangentAt(e,t){let n=this.getUtoTmapping(e);return this.getTangent(n,t)}computeFrenetFrames(e,t=!1){let n=new R,r=[],s=[],a=[],o=new R,h=new qe;for(let p=0;p<=e;p++){let f=p/e;r[p]=this.getTangentAt(f,new R)}s[0]=new R,a[0]=new R;let c=Number.MAX_VALUE,u=Math.abs(r[0].x),l=Math.abs(r[0].y),d=Math.abs(r[0].z);u<=c&&(c=u,n.set(1,0,0)),l<=c&&(c=l,n.set(0,1,0)),d<=c&&n.set(0,0,1),o.crossVectors(r[0],n).normalize(),s[0].crossVectors(r[0],o),a[0].crossVectors(r[0],s[0]);for(let p=1;p<=e;p++){if(s[p]=s[p-1].clone(),a[p]=a[p-1].clone(),o.crossVectors(r[p-1],r[p]),o.length()>Number.EPSILON){o.normalize();let f=Math.acos(ft(r[p-1].dot(r[p]),-1,1));s[p].applyMatrix4(h.makeRotationAxis(o,f))}a[p].crossVectors(r[p],s[p])}if(t===!0){let p=Math.acos(ft(s[0].dot(s[e]),-1,1));p/=e,r[0].dot(o.crossVectors(s[0],s[e]))>0&&(p=-p);for(let f=1;f<=e;f++)s[f].applyMatrix4(h.makeRotationAxis(r[f],p*f)),a[f].crossVectors(r[f],s[f])}return{tangents:r,normals:s,binormals:a}}clone(){return new this.constructor().copy(this)}copy(e){return this.arcLengthDivisions=e.arcLengthDivisions,this}toJSON(){let e={metadata:{version:4.7,type:"Curve",generator:"Curve.toJSON"}};return e.arcLengthDivisions=this.arcLengthDivisions,e.type=this.type,e}fromJSON(e){return this.arcLengthDivisions=e.arcLengthDivisions,this}},Os=class extends kn{constructor(e=0,t=0,n=1,r=1,s=0,a=2*Math.PI,o=!1,h=0){super(),this.isEllipseCurve=!0,this.type="EllipseCurve",this.aX=e,this.aY=t,this.xRadius=n,this.yRadius=r,this.aStartAngle=s,this.aEndAngle=a,this.aClockwise=o,this.aRotation=h}getPoint(e,t=new ge){let n=t,r=2*Math.PI,s=this.aEndAngle-this.aStartAngle,a=Math.abs(s)<Number.EPSILON;for(;s<0;)s+=r;for(;s>r;)s-=r;s<Number.EPSILON&&(s=a?0:r),this.aClockwise!==!0||a||(s===r?s=-r:s-=r);let o=this.aStartAngle+e*s,h=this.aX+this.xRadius*Math.cos(o),c=this.aY+this.yRadius*Math.sin(o);if(this.aRotation!==0){let u=Math.cos(this.aRotation),l=Math.sin(this.aRotation),d=h-this.aX,p=c-this.aY;h=d*u-p*l+this.aX,c=d*l+p*u+this.aY}return n.set(h,c)}copy(e){return super.copy(e),this.aX=e.aX,this.aY=e.aY,this.xRadius=e.xRadius,this.yRadius=e.yRadius,this.aStartAngle=e.aStartAngle,this.aEndAngle=e.aEndAngle,this.aClockwise=e.aClockwise,this.aRotation=e.aRotation,this}toJSON(){let e=super.toJSON();return e.aX=this.aX,e.aY=this.aY,e.xRadius=this.xRadius,e.yRadius=this.yRadius,e.aStartAngle=this.aStartAngle,e.aEndAngle=this.aEndAngle,e.aClockwise=this.aClockwise,e.aRotation=this.aRotation,e}fromJSON(e){return super.fromJSON(e),this.aX=e.aX,this.aY=e.aY,this.xRadius=e.xRadius,this.yRadius=e.yRadius,this.aStartAngle=e.aStartAngle,this.aEndAngle=e.aEndAngle,this.aClockwise=e.aClockwise,this.aRotation=e.aRotation,this}},pl=class extends Os{constructor(e,t,n,r,s,a){super(e,t,n,n,r,s,a),this.isArcCurve=!0,this.type="ArcCurve"}};function xu(){let i=0,e=0,t=0,n=0;function r(s,a,o,h){i=s,e=o,t=-3*s+3*a-2*o-h,n=2*s-2*a+o+h}return{initCatmullRom:function(s,a,o,h,c){r(a,o,c*(o-s),c*(h-a))},initNonuniformCatmullRom:function(s,a,o,h,c,u,l){let d=(a-s)/c-(o-s)/(c+u)+(o-a)/u,p=(o-a)/u-(h-a)/(u+l)+(h-o)/l;d*=u,p*=u,r(a,o,d,p)},calc:function(s){let a=s*s;return i+e*s+t*a+n*(a*s)}}}var qo=new R,hh=new xu,uh=new xu,dh=new xu,Ar=class extends kn{constructor(e=[],t=!1,n="centripetal",r=.5){super(),this.isCatmullRomCurve3=!0,this.type="CatmullRomCurve3",this.points=e,this.closed=t,this.curveType=n,this.tension=r}getPoint(e,t=new R){let n=t,r=this.points,s=r.length,a=(s-(this.closed?0:1))*e,o,h,c=Math.floor(a),u=a-c;this.closed?c+=c>0?0:(Math.floor(Math.abs(c)/s)+1)*s:u===0&&c===s-1&&(c=s-2,u=1),this.closed||c>0?o=r[(c-1)%s]:(qo.subVectors(r[0],r[1]).add(r[0]),o=qo);let l=r[c%s],d=r[(c+1)%s];if(this.closed||c+2<s?h=r[(c+2)%s]:(qo.subVectors(r[s-1],r[s-2]).add(r[s-1]),h=qo),this.curveType==="centripetal"||this.curveType==="chordal"){let p=this.curveType==="chordal"?.5:.25,f=Math.pow(o.distanceToSquared(l),p),g=Math.pow(l.distanceToSquared(d),p),m=Math.pow(d.distanceToSquared(h),p);g<1e-4&&(g=1),f<1e-4&&(f=g),m<1e-4&&(m=g),hh.initNonuniformCatmullRom(o.x,l.x,d.x,h.x,f,g,m),uh.initNonuniformCatmullRom(o.y,l.y,d.y,h.y,f,g,m),dh.initNonuniformCatmullRom(o.z,l.z,d.z,h.z,f,g,m)}else this.curveType==="catmullrom"&&(hh.initCatmullRom(o.x,l.x,d.x,h.x,this.tension),uh.initCatmullRom(o.y,l.y,d.y,h.y,this.tension),dh.initCatmullRom(o.z,l.z,d.z,h.z,this.tension));return n.set(hh.calc(u),uh.calc(u),dh.calc(u)),n}copy(e){super.copy(e),this.points=[];for(let t=0,n=e.points.length;t<n;t++){let r=e.points[t];this.points.push(r.clone())}return this.closed=e.closed,this.curveType=e.curveType,this.tension=e.tension,this}toJSON(){let e=super.toJSON();e.points=[];for(let t=0,n=this.points.length;t<n;t++){let r=this.points[t];e.points.push(r.toArray())}return e.closed=this.closed,e.curveType=this.curveType,e.tension=this.tension,e}fromJSON(e){super.fromJSON(e),this.points=[];for(let t=0,n=e.points.length;t<n;t++){let r=e.points[t];this.points.push(new R().fromArray(r))}return this.closed=e.closed,this.curveType=e.curveType,this.tension=e.tension,this}};function gp(i,e,t,n,r){let s=.5*(n-e),a=.5*(r-t),o=i*i;return(2*t-2*n+s+a)*(i*o)+(-3*t+3*n-2*s-a)*o+s*i+t}function ba(i,e,t,n){return(function(r,s){let a=1-r;return a*a*s})(i,e)+(function(r,s){return 2*(1-r)*r*s})(i,t)+(function(r,s){return r*r*s})(i,n)}function Sa(i,e,t,n,r){return(function(s,a){let o=1-s;return o*o*o*a})(i,e)+(function(s,a){let o=1-s;return 3*o*o*s*a})(i,t)+(function(s,a){return 3*(1-s)*s*s*a})(i,n)+(function(s,a){return s*s*s*a})(i,r)}var Da=class extends kn{constructor(e=new ge,t=new ge,n=new ge,r=new ge){super(),this.isCubicBezierCurve=!0,this.type="CubicBezierCurve",this.v0=e,this.v1=t,this.v2=n,this.v3=r}getPoint(e,t=new ge){let n=t,r=this.v0,s=this.v1,a=this.v2,o=this.v3;return n.set(Sa(e,r.x,s.x,a.x,o.x),Sa(e,r.y,s.y,a.y,o.y)),n}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this.v3.copy(e.v3),this}toJSON(){let e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e.v3=this.v3.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this.v3.fromArray(e.v3),this}},fl=class extends kn{constructor(e=new R,t=new R,n=new R,r=new R){super(),this.isCubicBezierCurve3=!0,this.type="CubicBezierCurve3",this.v0=e,this.v1=t,this.v2=n,this.v3=r}getPoint(e,t=new R){let n=t,r=this.v0,s=this.v1,a=this.v2,o=this.v3;return n.set(Sa(e,r.x,s.x,a.x,o.x),Sa(e,r.y,s.y,a.y,o.y),Sa(e,r.z,s.z,a.z,o.z)),n}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this.v3.copy(e.v3),this}toJSON(){let e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e.v3=this.v3.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this.v3.fromArray(e.v3),this}},Ua=class extends kn{constructor(e=new ge,t=new ge){super(),this.isLineCurve=!0,this.type="LineCurve",this.v1=e,this.v2=t}getPoint(e,t=new ge){let n=t;return e===1?n.copy(this.v2):(n.copy(this.v2).sub(this.v1),n.multiplyScalar(e).add(this.v1)),n}getPointAt(e,t){return this.getPoint(e,t)}getTangent(e,t=new ge){return t.subVectors(this.v2,this.v1).normalize()}getTangentAt(e,t){return this.getTangent(e,t)}copy(e){return super.copy(e),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){let e=super.toJSON();return e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}},ml=class extends kn{constructor(e=new R,t=new R){super(),this.isLineCurve3=!0,this.type="LineCurve3",this.v1=e,this.v2=t}getPoint(e,t=new R){let n=t;return e===1?n.copy(this.v2):(n.copy(this.v2).sub(this.v1),n.multiplyScalar(e).add(this.v1)),n}getPointAt(e,t){return this.getPoint(e,t)}getTangent(e,t=new R){return t.subVectors(this.v2,this.v1).normalize()}getTangentAt(e,t){return this.getTangent(e,t)}copy(e){return super.copy(e),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){let e=super.toJSON();return e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}},Na=class extends kn{constructor(e=new ge,t=new ge,n=new ge){super(),this.isQuadraticBezierCurve=!0,this.type="QuadraticBezierCurve",this.v0=e,this.v1=t,this.v2=n}getPoint(e,t=new ge){let n=t,r=this.v0,s=this.v1,a=this.v2;return n.set(ba(e,r.x,s.x,a.x),ba(e,r.y,s.y,a.y)),n}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){let e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}},Fa=class extends kn{constructor(e=new R,t=new R,n=new R){super(),this.isQuadraticBezierCurve3=!0,this.type="QuadraticBezierCurve3",this.v0=e,this.v1=t,this.v2=n}getPoint(e,t=new R){let n=t,r=this.v0,s=this.v1,a=this.v2;return n.set(ba(e,r.x,s.x,a.x),ba(e,r.y,s.y,a.y),ba(e,r.z,s.z,a.z)),n}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){let e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}},Ba=class extends kn{constructor(e=[]){super(),this.isSplineCurve=!0,this.type="SplineCurve",this.points=e}getPoint(e,t=new ge){let n=t,r=this.points,s=(r.length-1)*e,a=Math.floor(s),o=s-a,h=r[a===0?a:a-1],c=r[a],u=r[a>r.length-2?r.length-1:a+1],l=r[a>r.length-3?r.length-1:a+2];return n.set(gp(o,h.x,c.x,u.x,l.x),gp(o,h.y,c.y,u.y,l.y)),n}copy(e){super.copy(e),this.points=[];for(let t=0,n=e.points.length;t<n;t++){let r=e.points[t];this.points.push(r.clone())}return this}toJSON(){let e=super.toJSON();e.points=[];for(let t=0,n=this.points.length;t<n;t++){let r=this.points[t];e.points.push(r.toArray())}return e}fromJSON(e){super.fromJSON(e),this.points=[];for(let t=0,n=e.points.length;t<n;t++){let r=e.points[t];this.points.push(new ge().fromArray(r))}return this}},gl=Object.freeze({__proto__:null,ArcCurve:pl,CatmullRomCurve3:Ar,CubicBezierCurve:Da,CubicBezierCurve3:fl,EllipseCurve:Os,LineCurve:Ua,LineCurve3:ml,QuadraticBezierCurve:Na,QuadraticBezierCurve3:Fa,SplineCurve:Ba}),vl=class extends kn{constructor(){super(),this.type="CurvePath",this.curves=[],this.autoClose=!1}add(e){this.curves.push(e)}closePath(){let e=this.curves[0].getPoint(0),t=this.curves[this.curves.length-1].getPoint(1);if(!e.equals(t)){let n=e.isVector2===!0?"LineCurve":"LineCurve3";this.curves.push(new gl[n](t,e))}return this}getPoint(e,t){let n=e*this.getLength(),r=this.getCurveLengths(),s=0;for(;s<r.length;){if(r[s]>=n){let a=r[s]-n,o=this.curves[s],h=o.getLength(),c=h===0?0:1-a/h;return o.getPointAt(c,t)}s++}return null}getLength(){let e=this.getCurveLengths();return e[e.length-1]}updateArcLengths(){this.needsUpdate=!0,this.cacheLengths=null,this.getCurveLengths()}getCurveLengths(){if(this.cacheLengths&&this.cacheLengths.length===this.curves.length)return this.cacheLengths;let e=[],t=0;for(let n=0,r=this.curves.length;n<r;n++)t+=this.curves[n].getLength(),e.push(t);return this.cacheLengths=e,e}getSpacedPoints(e=40){let t=[];for(let n=0;n<=e;n++)t.push(this.getPoint(n/e));return this.autoClose&&t.push(t[0]),t}getPoints(e=12){let t=[],n;for(let r=0,s=this.curves;r<s.length;r++){let a=s[r],o=a.isEllipseCurve?2*e:a.isLineCurve||a.isLineCurve3?1:a.isSplineCurve?e*a.points.length:e,h=a.getPoints(o);for(let c=0;c<h.length;c++){let u=h[c];n&&n.equals(u)||(t.push(u),n=u)}}return this.autoClose&&t.length>1&&!t[t.length-1].equals(t[0])&&t.push(t[0]),t}copy(e){super.copy(e),this.curves=[];for(let t=0,n=e.curves.length;t<n;t++){let r=e.curves[t];this.curves.push(r.clone())}return this.autoClose=e.autoClose,this}toJSON(){let e=super.toJSON();e.autoClose=this.autoClose,e.curves=[];for(let t=0,n=this.curves.length;t<n;t++){let r=this.curves[t];e.curves.push(r.toJSON())}return e}fromJSON(e){super.fromJSON(e),this.autoClose=e.autoClose,this.curves=[];for(let t=0,n=e.curves.length;t<n;t++){let r=e.curves[t];this.curves.push(new gl[r.type]().fromJSON(r))}return this}},Oa=class extends vl{constructor(e){super(),this.type="Path",this.currentPoint=new ge,e&&this.setFromPoints(e)}setFromPoints(e){this.moveTo(e[0].x,e[0].y);for(let t=1,n=e.length;t<n;t++)this.lineTo(e[t].x,e[t].y);return this}moveTo(e,t){return this.currentPoint.set(e,t),this}lineTo(e,t){let n=new Ua(this.currentPoint.clone(),new ge(e,t));return this.curves.push(n),this.currentPoint.set(e,t),this}quadraticCurveTo(e,t,n,r){let s=new Na(this.currentPoint.clone(),new ge(e,t),new ge(n,r));return this.curves.push(s),this.currentPoint.set(n,r),this}bezierCurveTo(e,t,n,r,s,a){let o=new Da(this.currentPoint.clone(),new ge(e,t),new ge(n,r),new ge(s,a));return this.curves.push(o),this.currentPoint.set(s,a),this}splineThru(e){let t=[this.currentPoint.clone()].concat(e),n=new Ba(t);return this.curves.push(n),this.currentPoint.copy(e[e.length-1]),this}arc(e,t,n,r,s,a){let o=this.currentPoint.x,h=this.currentPoint.y;return this.absarc(e+o,t+h,n,r,s,a),this}absarc(e,t,n,r,s,a){return this.absellipse(e,t,n,n,r,s,a),this}ellipse(e,t,n,r,s,a,o,h){let c=this.currentPoint.x,u=this.currentPoint.y;return this.absellipse(e+c,t+u,n,r,s,a,o,h),this}absellipse(e,t,n,r,s,a,o,h){let c=new Os(e,t,n,r,s,a,o,h);if(this.curves.length>0){let l=c.getPoint(0);l.equals(this.currentPoint)||this.lineTo(l.x,l.y)}this.curves.push(c);let u=c.getPoint(1);return this.currentPoint.copy(u),this}copy(e){return super.copy(e),this.currentPoint.copy(e.currentPoint),this}toJSON(){let e=super.toJSON();return e.currentPoint=this.currentPoint.toArray(),e}fromJSON(e){return super.fromJSON(e),this.currentPoint.fromArray(e.currentPoint),this}},Wr=class extends Oa{constructor(e){super(e),this.uuid=$r(),this.type="Shape",this.holes=[]}getPointsHoles(e){let t=[];for(let n=0,r=this.holes.length;n<r;n++)t[n]=this.holes[n].getPoints(e);return t}extractPoints(e){return{shape:this.getPoints(e),holes:this.getPointsHoles(e)}}copy(e){super.copy(e),this.holes=[];for(let t=0,n=e.holes.length;t<n;t++){let r=e.holes[t];this.holes.push(r.clone())}return this}toJSON(){let e=super.toJSON();e.uuid=this.uuid,e.holes=[];for(let t=0,n=this.holes.length;t<n;t++){let r=this.holes[t];e.holes.push(r.toJSON())}return e}fromJSON(e){super.fromJSON(e),this.uuid=e.uuid,this.holes=[];for(let t=0,n=e.holes.length;t<n;t++){let r=e.holes[t];this.holes.push(new Oa().fromJSON(r))}return this}};function vg(i,e,t=2){let n=e&&e.length,r=n?e[0]*t:i.length,s=vp(i,0,r,t,!0),a=[];if(!s||s.next===s.prev)return a;let o,h,c;if(n&&(s=(function(u,l,d,p){let f=[];for(let g=0,m=l.length;g<m;g++){let x=vp(u,l[g]*p,g<m-1?l[g+1]*p:u.length,p,!1);x===x.next&&(x.steiner=!0),f.push(Eg(x))}f.sort(bg);for(let g=0;g<f.length;g++)d=Sg(f[g],d);return d})(i,e,s,t)),i.length>80*t){o=1/0,h=1/0;let u=-1/0,l=-1/0;for(let d=t;d<r;d+=t){let p=i[d],f=i[d+1];p<o&&(o=p),f<h&&(h=f),p>u&&(u=p),f>l&&(l=f)}c=Math.max(u-o,l-h),c=c!==0?32767/c:0}return za(s,a,t,o,h,c,0),a}function vp(i,e,t,n,r){let s;if(r===(function(a,o,h,c){let u=0;for(let l=o,d=h-c;l<h;l+=c)u+=(a[d]-a[l])*(a[l+1]+a[d+1]),d=l;return u})(i,e,t,n)>0)for(let a=e;a<t;a+=n)s=xp(a/n|0,i[a],i[a+1],s);else for(let a=t-n;a>=e;a-=n)s=xp(a/n|0,i[a],i[a+1],s);return s&&zs(s,s.next)&&(Ha(s),s=s.next),s}function Xr(i,e){if(!i)return i;e||(e=i);let t,n=i;do if(t=!1,n.steiner||!zs(n,n.next)&&Dt(n.prev,n,n.next)!==0)n=n.next;else{if(Ha(n),n=e=n.prev,n===n.next)break;t=!0}while(t||n!==e);return e}function za(i,e,t,n,r,s,a){if(!i)return;!a&&s&&(function(h,c,u,l){let d=h;do d.z===0&&(d.z=bh(d.x,d.y,c,u,l)),d.prevZ=d.prev,d.nextZ=d.next,d=d.next;while(d!==h);d.prevZ.nextZ=null,d.prevZ=null,(function(p){let f,g=1;do{let m,x=p;p=null;let v=null;for(f=0;x;){f++;let y=x,S=0;for(let I=0;I<g&&(S++,y=y.nextZ,y);I++);let w=g;for(;S>0||w>0&&y;)S!==0&&(w===0||!y||x.z<=y.z)?(m=x,x=x.nextZ,S--):(m=y,y=y.nextZ,w--),v?v.nextZ=m:p=m,m.prevZ=v,v=m;x=y}v.nextZ=null,g*=2}while(f>1)})(d)})(i,n,r,s);let o=i;for(;i.prev!==i.next;){let h=i.prev,c=i.next;if(s?yg(i,n,r,s):xg(i))e.push(h.i,i.i,c.i),Ha(i),i=c.next,o=c.next;else if((i=c)===o){a?a===1?za(i=_g(Xr(i),e),e,t,n,r,s,2):a===2&&Mg(i,e,t,n,r,s):za(Xr(i),e,t,n,r,s,1);break}}}function xg(i){let e=i.prev,t=i,n=i.next;if(Dt(e,t,n)>=0)return!1;let r=e.x,s=t.x,a=n.x,o=e.y,h=t.y,c=n.y,u=Math.min(r,s,a),l=Math.min(o,h,c),d=Math.max(r,s,a),p=Math.max(o,h,c),f=n.next;for(;f!==e;){if(f.x>=u&&f.x<=d&&f.y>=l&&f.y<=p&&_a(r,o,s,h,a,c,f.x,f.y)&&Dt(f.prev,f,f.next)>=0)return!1;f=f.next}return!0}function yg(i,e,t,n){let r=i.prev,s=i,a=i.next;if(Dt(r,s,a)>=0)return!1;let o=r.x,h=s.x,c=a.x,u=r.y,l=s.y,d=a.y,p=Math.min(o,h,c),f=Math.min(u,l,d),g=Math.max(o,h,c),m=Math.max(u,l,d),x=bh(p,f,e,t,n),v=bh(g,m,e,t,n),y=i.prevZ,S=i.nextZ;for(;y&&y.z>=x&&S&&S.z<=v;){if(y.x>=p&&y.x<=g&&y.y>=f&&y.y<=m&&y!==r&&y!==a&&_a(o,u,h,l,c,d,y.x,y.y)&&Dt(y.prev,y,y.next)>=0||(y=y.prevZ,S.x>=p&&S.x<=g&&S.y>=f&&S.y<=m&&S!==r&&S!==a&&_a(o,u,h,l,c,d,S.x,S.y)&&Dt(S.prev,S,S.next)>=0))return!1;S=S.nextZ}for(;y&&y.z>=x;){if(y.x>=p&&y.x<=g&&y.y>=f&&y.y<=m&&y!==r&&y!==a&&_a(o,u,h,l,c,d,y.x,y.y)&&Dt(y.prev,y,y.next)>=0)return!1;y=y.prevZ}for(;S&&S.z<=v;){if(S.x>=p&&S.x<=g&&S.y>=f&&S.y<=m&&S!==r&&S!==a&&_a(o,u,h,l,c,d,S.x,S.y)&&Dt(S.prev,S,S.next)>=0)return!1;S=S.nextZ}return!0}function _g(i,e){let t=i;do{let n=t.prev,r=t.next.next;!zs(n,r)&&Tf(n,t,t.next,r)&&ka(n,r)&&ka(r,n)&&(e.push(n.i,t.i,r.i),Ha(t),Ha(t.next),t=i=r),t=t.next}while(t!==i);return Xr(t)}function Mg(i,e,t,n,r,s){let a=i;do{let o=a.next.next;for(;o!==a.prev;){if(a.i!==o.i&&wg(a,o)){let h=Ef(a,o);return a=Xr(a,a.next),h=Xr(h,h.next),za(a,e,t,n,r,s,0),void za(h,e,t,n,r,s,0)}o=o.next}a=a.next}while(a!==i)}function bg(i,e){let t=i.x-e.x;return t===0&&(t=i.y-e.y,t===0)&&(t=(i.next.y-i.y)/(i.next.x-i.x)-(e.next.y-e.y)/(e.next.x-e.x)),t}function Sg(i,e){let t=(function(r,s){let a=s,o=r.x,h=r.y,c,u=-1/0;if(zs(r,a))return a;do{if(zs(r,a.next))return a.next;if(h<=a.y&&h>=a.next.y&&a.next.y!==a.y){let g=a.x+(h-a.y)*(a.next.x-a.x)/(a.next.y-a.y);if(g<=o&&g>u&&(u=g,c=a.x<a.next.x?a:a.next,g===o))return c}a=a.next}while(a!==s);if(!c)return null;let l=c,d=c.x,p=c.y,f=1/0;a=c;do{if(o>=a.x&&a.x>=d&&o!==a.x&&Sf(h<p?o:u,h,d,p,h<p?u:o,h,a.x,a.y)){let g=Math.abs(h-a.y)/(o-a.x);ka(a,r)&&(g<f||g===f&&(a.x>c.x||a.x===c.x&&Tg(c,a)))&&(c=a,f=g)}a=a.next}while(a!==l);return c})(i,e);if(!t)return e;let n=Ef(t,i);return Xr(n,n.next),Xr(t,t.next)}function Tg(i,e){return Dt(i.prev,i,e.prev)<0&&Dt(e.next,i,i.next)<0}function bh(i,e,t,n,r){return(i=1431655765&((i=858993459&((i=252645135&((i=16711935&((i=(i-t)*r|0)|i<<8))|i<<4))|i<<2))|i<<1))|(e=1431655765&((e=858993459&((e=252645135&((e=16711935&((e=(e-n)*r|0)|e<<8))|e<<4))|e<<2))|e<<1))<<1}function Eg(i){let e=i,t=i;do(e.x<t.x||e.x===t.x&&e.y<t.y)&&(t=e),e=e.next;while(e!==i);return t}function Sf(i,e,t,n,r,s,a,o){return(r-a)*(e-o)>=(i-a)*(s-o)&&(i-a)*(n-o)>=(t-a)*(e-o)&&(t-a)*(s-o)>=(r-a)*(n-o)}function _a(i,e,t,n,r,s,a,o){return!(i===a&&e===o)&&Sf(i,e,t,n,r,s,a,o)}function wg(i,e){return i.next.i!==e.i&&i.prev.i!==e.i&&!(function(t,n){let r=t;do{if(r.i!==t.i&&r.next.i!==t.i&&r.i!==n.i&&r.next.i!==n.i&&Tf(r,r.next,t,n))return!0;r=r.next}while(r!==t);return!1})(i,e)&&(ka(i,e)&&ka(e,i)&&(function(t,n){let r=t,s=!1,a=(t.x+n.x)/2,o=(t.y+n.y)/2;do r.y>o!=r.next.y>o&&r.next.y!==r.y&&a<(r.next.x-r.x)*(o-r.y)/(r.next.y-r.y)+r.x&&(s=!s),r=r.next;while(r!==t);return s})(i,e)&&(Dt(i.prev,i,e.prev)||Dt(i,e.prev,e))||zs(i,e)&&Dt(i.prev,i,i.next)>0&&Dt(e.prev,e,e.next)>0)}function Dt(i,e,t){return(e.y-i.y)*(t.x-e.x)-(e.x-i.x)*(t.y-e.y)}function zs(i,e){return i.x===e.x&&i.y===e.y}function Tf(i,e,t,n){let r=Jo(Dt(i,e,t)),s=Jo(Dt(i,e,n)),a=Jo(Dt(t,n,i)),o=Jo(Dt(t,n,e));return r!==s&&a!==o||!(r!==0||!Yo(i,t,e))||!(s!==0||!Yo(i,n,e))||!(a!==0||!Yo(t,i,n))||!(o!==0||!Yo(t,e,n))}function Yo(i,e,t){return e.x<=Math.max(i.x,t.x)&&e.x>=Math.min(i.x,t.x)&&e.y<=Math.max(i.y,t.y)&&e.y>=Math.min(i.y,t.y)}function Jo(i){return i>0?1:i<0?-1:0}function ka(i,e){return Dt(i.prev,i,i.next)<0?Dt(i,e,i.next)>=0&&Dt(i,i.prev,e)>=0:Dt(i,e,i.prev)<0||Dt(i,i.next,e)<0}function Ef(i,e){let t=Sh(i.i,i.x,i.y),n=Sh(e.i,e.x,e.y),r=i.next,s=e.prev;return i.next=e,e.prev=i,t.next=r,r.prev=t,n.next=t,t.prev=n,s.next=n,n.prev=s,n}function xp(i,e,t,n){let r=Sh(i,e,t);return n?(r.next=n.next,r.prev=n,n.next.prev=r,n.next=r):(r.prev=r,r.next=r),r}function Ha(i){i.next.prev=i.prev,i.prev.next=i.next,i.prevZ&&(i.prevZ.nextZ=i.nextZ),i.nextZ&&(i.nextZ.prevZ=i.prevZ)}function Sh(i,e,t){return{i,x:e,y:t,prev:null,next:null,z:0,prevZ:null,nextZ:null,steiner:!1}}var Th=class{static triangulate(e,t,n=2){return vg(e,t,n)}},_i=class i{static area(e){let t=e.length,n=0;for(let r=t-1,s=0;s<t;r=s++)n+=e[r].x*e[s].y-e[s].x*e[r].y;return .5*n}static isClockWise(e){return i.area(e)<0}static triangulateShape(e,t){let n=[],r=[],s=[];yp(e),_p(n,e);let a=e.length;t.forEach(yp);for(let h=0;h<t.length;h++)r.push(a),a+=t[h].length,_p(n,t[h]);let o=Th.triangulate(n,r);for(let h=0;h<o.length;h+=3)s.push(o.slice(h,h+3));return s}};function yp(i){let e=i.length;e>2&&i[e-1].equals(i[0])&&i.pop()}function _p(i,e){for(let t=0;t<e.length;t++)i.push(e[t].x),i.push(e[t].y)}var xl=class i extends ct{constructor(e=new Wr([new ge(.5,.5),new ge(-.5,.5),new ge(-.5,-.5),new ge(.5,-.5)]),t={}){super(),this.type="ExtrudeGeometry",this.parameters={shapes:e,options:t},e=Array.isArray(e)?e:[e];let n=this,r=[],s=[];for(let o=0,h=e.length;o<h;o++)a(e[o]);function a(o){let h=[],c=t.curveSegments!==void 0?t.curveSegments:12,u=t.steps!==void 0?t.steps:1,l=t.depth!==void 0?t.depth:1,d=t.bevelEnabled===void 0||t.bevelEnabled,p=t.bevelThickness!==void 0?t.bevelThickness:.2,f=t.bevelSize!==void 0?t.bevelSize:p-.1,g=t.bevelOffset!==void 0?t.bevelOffset:0,m=t.bevelSegments!==void 0?t.bevelSegments:3,x=t.extrudePath,v=t.UVGenerator!==void 0?t.UVGenerator:Ag,y,S,w,I,N,F=!1;x&&(y=x.getSpacedPoints(u),F=!0,d=!1,S=x.computeFrenetFrames(u,!1),w=new R,I=new R,N=new R),d||(m=0,p=0,f=0,g=0);let L=o.extractPoints(c),H=L.shape,$=L.holes;if(!_i.isClockWise(H)){H=H.reverse();for(let O=0,T=$.length;O<T;O++){let P=$[O];_i.isClockWise(P)&&($[O]=P.reverse())}}function W(O){let T=10000000000000001e-36,P=O[0];for(let k=1;k<=O.length;k++){let B=k%O.length,ae=O[B],J=ae.x-P.x,te=ae.y-P.y,ve=J*J+te*te,Te=Math.max(Math.abs(ae.x),Math.abs(ae.y),Math.abs(P.x),Math.abs(P.y));ve<=T*Te*Te?(O.splice(B,1),k--):P=ae}}W(H),$.forEach(W);let ne=$.length,j=H;for(let O=0;O<ne;O++){let T=$[O];H=H.concat(T)}function re(O,T,P){return T||console.error("THREE.ExtrudeGeometry: vec does not exist"),O.clone().addScaledVector(T,P)}let Y=H.length;function he(O,T,P){let k,B,ae,J=O.x-T.x,te=O.y-T.y,ve=P.x-O.x,Te=P.y-O.y,xe=J*J+te*te,Pe=J*Te-te*ve;if(Math.abs(Pe)>Number.EPSILON){let Ue=Math.sqrt(xe),Ve=Math.sqrt(ve*ve+Te*Te),it=T.x-te/Ue,xt=T.y+J/Ue,mt=((P.x-Te/Ve-it)*Te-(P.y+ve/Ve-xt)*ve)/(J*Te-te*ve);k=it+J*mt-O.x,B=xt+te*mt-O.y;let Ae=k*k+B*B;if(Ae<=2)return new ge(k,B);ae=Math.sqrt(Ae/2)}else{let Ue=!1;J>Number.EPSILON?ve>Number.EPSILON&&(Ue=!0):J<-Number.EPSILON?ve<-Number.EPSILON&&(Ue=!0):Math.sign(te)===Math.sign(Te)&&(Ue=!0),Ue?(k=-te,B=J,ae=Math.sqrt(xe)):(k=J,B=te,ae=Math.sqrt(xe/2))}return new ge(k/ae,B/ae)}let se=[];for(let O=0,T=j.length,P=T-1,k=O+1;O<T;O++,P++,k++)P===T&&(P=0),k===T&&(k=0),se[O]=he(j[O],j[P],j[k]);let be=[],ze,Fe,De=se.concat();for(let O=0,T=ne;O<T;O++){let P=$[O];ze=[];for(let k=0,B=P.length,ae=B-1,J=k+1;k<B;k++,ae++,J++)ae===B&&(ae=0),J===B&&(J=0),ze[k]=he(P[k],P[ae],P[J]);be.push(ze),De=De.concat(ze)}if(m===0)Fe=_i.triangulateShape(j,$);else{let O=[],T=[];for(let P=0;P<m;P++){let k=P/m,B=p*Math.cos(k*Math.PI/2),ae=f*Math.sin(k*Math.PI/2)+g;for(let J=0,te=j.length;J<te;J++){let ve=re(j[J],se[J],ae);Be(ve.x,ve.y,-B),k===0&&O.push(ve)}for(let J=0,te=ne;J<te;J++){let ve=$[J];ze=be[J];let Te=[];for(let xe=0,Pe=ve.length;xe<Pe;xe++){let Ue=re(ve[xe],ze[xe],ae);Be(Ue.x,Ue.y,-B),k===0&&Te.push(Ue)}k===0&&T.push(Te)}}Fe=_i.triangulateShape(O,T)}let ce=Fe.length,de=f+g;for(let O=0;O<Y;O++){let T=d?re(H[O],De[O],de):H[O];F?(I.copy(S.normals[0]).multiplyScalar(T.x),w.copy(S.binormals[0]).multiplyScalar(T.y),N.copy(y[0]).add(I).add(w),Be(N.x,N.y,N.z)):Be(T.x,T.y,0)}for(let O=1;O<=u;O++)for(let T=0;T<Y;T++){let P=d?re(H[T],De[T],de):H[T];F?(I.copy(S.normals[O]).multiplyScalar(P.x),w.copy(S.binormals[O]).multiplyScalar(P.y),N.copy(y[O]).add(I).add(w),Be(N.x,N.y,N.z)):Be(P.x,P.y,l/u*O)}for(let O=m-1;O>=0;O--){let T=O/m,P=p*Math.cos(T*Math.PI/2),k=f*Math.sin(T*Math.PI/2)+g;for(let B=0,ae=j.length;B<ae;B++){let J=re(j[B],se[B],k);Be(J.x,J.y,l+P)}for(let B=0,ae=$.length;B<ae;B++){let J=$[B];ze=be[B];for(let te=0,ve=J.length;te<ve;te++){let Te=re(J[te],ze[te],k);F?Be(Te.x,Te.y+y[u-1].y,y[u-1].x+P):Be(Te.x,Te.y,l+P)}}}function le(O,T){let P=O.length;for(;--P>=0;){let k=P,B=P-1;B<0&&(B=O.length-1);for(let ae=0,J=u+2*m;ae<J;ae++){let te=Y*ae,ve=Y*(ae+1);C(T+k+te,T+B+te,T+B+ve,T+k+ve)}}}function Be(O,T,P){h.push(O),h.push(T),h.push(P)}function Je(O,T,P){A(O),A(T),A(P);let k=r.length/3,B=v.generateTopUV(n,r,k-3,k-2,k-1);q(B[0]),q(B[1]),q(B[2])}function C(O,T,P,k){A(O),A(T),A(k),A(T),A(P),A(k);let B=r.length/3,ae=v.generateSideWallUV(n,r,B-6,B-3,B-2,B-1);q(ae[0]),q(ae[1]),q(ae[3]),q(ae[1]),q(ae[2]),q(ae[3])}function A(O){r.push(h[3*O+0]),r.push(h[3*O+1]),r.push(h[3*O+2])}function q(O){s.push(O.x),s.push(O.y)}(function(){let O=r.length/3;if(d){let T=0,P=Y*T;for(let k=0;k<ce;k++){let B=Fe[k];Je(B[2]+P,B[1]+P,B[0]+P)}T=u+2*m,P=Y*T;for(let k=0;k<ce;k++){let B=Fe[k];Je(B[0]+P,B[1]+P,B[2]+P)}}else{for(let T=0;T<ce;T++){let P=Fe[T];Je(P[2],P[1],P[0])}for(let T=0;T<ce;T++){let P=Fe[T];Je(P[0]+Y*u,P[1]+Y*u,P[2]+Y*u)}}n.addGroup(O,r.length/3-O,0)})(),(function(){let O=r.length/3,T=0;le(j,T),T+=j.length;for(let P=0,k=$.length;P<k;P++){let B=$[P];le(B,T),T+=B.length}n.addGroup(O,r.length/3-O,1)})()}this.setAttribute("position",new Ge(r,3)),this.setAttribute("uv",new Ge(s,2)),this.computeVertexNormals()}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}toJSON(){let e=super.toJSON();return(function(t,n,r){if(r.shapes=[],Array.isArray(t))for(let s=0,a=t.length;s<a;s++){let o=t[s];r.shapes.push(o.uuid)}else r.shapes.push(t.uuid);return r.options=Object.assign({},n),n.extrudePath!==void 0&&(r.options.extrudePath=n.extrudePath.toJSON()),r})(this.parameters.shapes,this.parameters.options,e)}static fromJSON(e,t){let n=[];for(let s=0,a=e.shapes.length;s<a;s++){let o=t[e.shapes[s]];n.push(o)}let r=e.options.extrudePath;return r!==void 0&&(e.options.extrudePath=new gl[r.type]().fromJSON(r)),new i(n,e.options)}},Ag={generateTopUV:function(i,e,t,n,r){let s=e[3*t],a=e[3*t+1],o=e[3*n],h=e[3*n+1],c=e[3*r],u=e[3*r+1];return[new ge(s,a),new ge(o,h),new ge(c,u)]},generateSideWallUV:function(i,e,t,n,r,s){let a=e[3*t],o=e[3*t+1],h=e[3*t+2],c=e[3*n],u=e[3*n+1],l=e[3*n+2],d=e[3*r],p=e[3*r+1],f=e[3*r+2],g=e[3*s],m=e[3*s+1],x=e[3*s+2];return Math.abs(o-u)<Math.abs(a-c)?[new ge(a,1-h),new ge(c,1-l),new ge(d,1-f),new ge(g,1-x)]:[new ge(o,1-h),new ge(u,1-l),new ge(p,1-f),new ge(m,1-x)]}},yl=class i extends wr{constructor(e=1,t=0){let n=(1+Math.sqrt(5))/2;super([-1,n,0,1,n,0,-1,-n,0,1,-n,0,0,-1,n,0,1,n,0,-1,-n,0,1,-n,n,0,-1,n,0,1,-n,0,-1,-n,0,1],[0,11,5,0,5,1,0,1,7,0,7,10,0,10,11,1,5,9,5,11,4,11,10,2,10,7,6,7,1,8,3,9,4,3,4,2,3,2,6,3,6,8,3,8,9,4,9,5,2,4,11,6,2,10,8,6,7,9,8,1],e,t),this.type="IcosahedronGeometry",this.parameters={radius:e,detail:t}}static fromJSON(e){return new i(e.radius,e.detail)}},Rn=class i extends ct{constructor(e=[new ge(0,-.5),new ge(.5,0),new ge(0,.5)],t=12,n=0,r=2*Math.PI){super(),this.type="LatheGeometry",this.parameters={points:e,segments:t,phiStart:n,phiLength:r},t=Math.floor(t),r=ft(r,0,2*Math.PI);let s=[],a=[],o=[],h=[],c=[],u=1/t,l=new R,d=new ge,p=new R,f=new R,g=new R,m=0,x=0;for(let v=0;v<=e.length-1;v++)switch(v){case 0:m=e[v+1].x-e[v].x,x=e[v+1].y-e[v].y,p.x=1*x,p.y=-m,p.z=0*x,g.copy(p),p.normalize(),h.push(p.x,p.y,p.z);break;case e.length-1:h.push(g.x,g.y,g.z);break;default:m=e[v+1].x-e[v].x,x=e[v+1].y-e[v].y,p.x=1*x,p.y=-m,p.z=0*x,f.copy(p),p.x+=g.x,p.y+=g.y,p.z+=g.z,p.normalize(),h.push(p.x,p.y,p.z),g.copy(f)}for(let v=0;v<=t;v++){let y=n+v*u*r,S=Math.sin(y),w=Math.cos(y);for(let I=0;I<=e.length-1;I++){l.x=e[I].x*S,l.y=e[I].y,l.z=e[I].x*w,a.push(l.x,l.y,l.z),d.x=v/t,d.y=I/(e.length-1),o.push(d.x,d.y);let N=h[3*I+0]*S,F=h[3*I+1],L=h[3*I+0]*w;c.push(N,F,L)}}for(let v=0;v<t;v++)for(let y=0;y<e.length-1;y++){let S=y+v*e.length,w=S,I=S+e.length,N=S+e.length+1,F=S+1;s.push(w,I,F),s.push(N,F,I)}this.setIndex(s),this.setAttribute("position",new Ge(a,3)),this.setAttribute("uv",new Ge(o,2)),this.setAttribute("normal",new Ge(c,3))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.points,e.segments,e.phiStart,e.phiLength)}},_l=class i extends wr{constructor(e=1,t=0){super([1,0,0,-1,0,0,0,1,0,0,-1,0,0,0,1,0,0,-1],[0,2,4,0,4,3,0,3,5,0,5,2,1,2,5,1,5,3,1,3,4,1,4,2],e,t),this.type="OctahedronGeometry",this.parameters={radius:e,detail:t}}static fromJSON(e){return new i(e.radius,e.detail)}},Nt=class i extends ct{constructor(e=1,t=1,n=1,r=1){super(),this.type="PlaneGeometry",this.parameters={width:e,height:t,widthSegments:n,heightSegments:r};let s=e/2,a=t/2,o=Math.floor(n),h=Math.floor(r),c=o+1,u=h+1,l=e/o,d=t/h,p=[],f=[],g=[],m=[];for(let x=0;x<u;x++){let v=x*d-a;for(let y=0;y<c;y++){let S=y*l-s;f.push(S,-v,0),g.push(0,0,1),m.push(y/o),m.push(1-x/h)}}for(let x=0;x<h;x++)for(let v=0;v<o;v++){let y=v+c*x,S=v+c*(x+1),w=v+1+c*(x+1),I=v+1+c*x;p.push(y,S,I),p.push(S,w,I)}this.setIndex(p),this.setAttribute("position",new Ge(f,3)),this.setAttribute("normal",new Ge(g,3)),this.setAttribute("uv",new Ge(m,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.width,e.height,e.widthSegments,e.heightSegments)}},Ml=class i extends ct{constructor(e=.5,t=1,n=32,r=1,s=0,a=2*Math.PI){super(),this.type="RingGeometry",this.parameters={innerRadius:e,outerRadius:t,thetaSegments:n,phiSegments:r,thetaStart:s,thetaLength:a},n=Math.max(3,n);let o=[],h=[],c=[],u=[],l=e,d=(t-e)/(r=Math.max(1,r)),p=new R,f=new ge;for(let g=0;g<=r;g++){for(let m=0;m<=n;m++){let x=s+m/n*a;p.x=l*Math.cos(x),p.y=l*Math.sin(x),h.push(p.x,p.y,p.z),c.push(0,0,1),f.x=(p.x/t+1)/2,f.y=(p.y/t+1)/2,u.push(f.x,f.y)}l+=d}for(let g=0;g<r;g++){let m=g*(n+1);for(let x=0;x<n;x++){let v=x+m,y=v,S=v+n+1,w=v+n+2,I=v+1;o.push(y,S,I),o.push(S,w,I)}}this.setIndex(o),this.setAttribute("position",new Ge(h,3)),this.setAttribute("normal",new Ge(c,3)),this.setAttribute("uv",new Ge(u,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.innerRadius,e.outerRadius,e.thetaSegments,e.phiSegments,e.thetaStart,e.thetaLength)}},ks=class i extends ct{constructor(e=new Wr([new ge(0,.5),new ge(-.5,-.5),new ge(.5,-.5)]),t=12){super(),this.type="ShapeGeometry",this.parameters={shapes:e,curveSegments:t};let n=[],r=[],s=[],a=[],o=0,h=0;if(Array.isArray(e)===!1)c(e);else for(let u=0;u<e.length;u++)c(e[u]),this.addGroup(o,h,u),o+=h,h=0;function c(u){let l=r.length/3,d=u.extractPoints(t),p=d.shape,f=d.holes;_i.isClockWise(p)===!1&&(p=p.reverse());for(let m=0,x=f.length;m<x;m++){let v=f[m];_i.isClockWise(v)===!0&&(f[m]=v.reverse())}let g=_i.triangulateShape(p,f);for(let m=0,x=f.length;m<x;m++){let v=f[m];p=p.concat(v)}for(let m=0,x=p.length;m<x;m++){let v=p[m];r.push(v.x,v.y,0),s.push(0,0,1),a.push(v.x,v.y)}for(let m=0,x=g.length;m<x;m++){let v=g[m],y=v[0]+l,S=v[1]+l,w=v[2]+l;n.push(y,S,w),h+=3}}this.setIndex(n),this.setAttribute("position",new Ge(r,3)),this.setAttribute("normal",new Ge(s,3)),this.setAttribute("uv",new Ge(a,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}toJSON(){let e=super.toJSON();return(function(t,n){if(n.shapes=[],Array.isArray(t))for(let r=0,s=t.length;r<s;r++){let a=t[r];n.shapes.push(a.uuid)}else n.shapes.push(t.uuid);return n})(this.parameters.shapes,e)}static fromJSON(e,t){let n=[];for(let r=0,s=e.shapes.length;r<s;r++){let a=t[e.shapes[r]];n.push(a)}return new i(n,e.curveSegments)}},Rr=class i extends ct{constructor(e=1,t=32,n=16,r=0,s=2*Math.PI,a=0,o=Math.PI){super(),this.type="SphereGeometry",this.parameters={radius:e,widthSegments:t,heightSegments:n,phiStart:r,phiLength:s,thetaStart:a,thetaLength:o},t=Math.max(3,Math.floor(t)),n=Math.max(2,Math.floor(n));let h=Math.min(a+o,Math.PI),c=0,u=[],l=new R,d=new R,p=[],f=[],g=[],m=[];for(let x=0;x<=n;x++){let v=[],y=x/n,S=0;x===0&&a===0?S=.5/t:x===n&&h===Math.PI&&(S=-.5/t);for(let w=0;w<=t;w++){let I=w/t;l.x=-e*Math.cos(r+I*s)*Math.sin(a+y*o),l.y=e*Math.cos(a+y*o),l.z=e*Math.sin(r+I*s)*Math.sin(a+y*o),f.push(l.x,l.y,l.z),d.copy(l).normalize(),g.push(d.x,d.y,d.z),m.push(I+S,1-y),v.push(c++)}u.push(v)}for(let x=0;x<n;x++)for(let v=0;v<t;v++){let y=u[x][v+1],S=u[x][v],w=u[x+1][v],I=u[x+1][v+1];(x!==0||a>0)&&p.push(y,S,I),(x!==n-1||h<Math.PI)&&p.push(S,w,I)}this.setIndex(p),this.setAttribute("position",new Ge(f,3)),this.setAttribute("normal",new Ge(g,3)),this.setAttribute("uv",new Ge(m,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radius,e.widthSegments,e.heightSegments,e.phiStart,e.phiLength,e.thetaStart,e.thetaLength)}},bl=class i extends wr{constructor(e=1,t=0){super([1,1,1,-1,-1,1,-1,1,-1,1,-1,-1],[2,1,0,0,3,2,1,3,0,2,3,1],e,t),this.type="TetrahedronGeometry",this.parameters={radius:e,detail:t}}static fromJSON(e){return new i(e.radius,e.detail)}},Zi=class i extends ct{constructor(e=1,t=.4,n=12,r=48,s=2*Math.PI){super(),this.type="TorusGeometry",this.parameters={radius:e,tube:t,radialSegments:n,tubularSegments:r,arc:s},n=Math.floor(n),r=Math.floor(r);let a=[],o=[],h=[],c=[],u=new R,l=new R,d=new R;for(let p=0;p<=n;p++)for(let f=0;f<=r;f++){let g=f/r*s,m=p/n*Math.PI*2;l.x=(e+t*Math.cos(m))*Math.cos(g),l.y=(e+t*Math.cos(m))*Math.sin(g),l.z=t*Math.sin(m),o.push(l.x,l.y,l.z),u.x=e*Math.cos(g),u.y=e*Math.sin(g),d.subVectors(l,u).normalize(),h.push(d.x,d.y,d.z),c.push(f/r),c.push(p/n)}for(let p=1;p<=n;p++)for(let f=1;f<=r;f++){let g=(r+1)*p+f-1,m=(r+1)*(p-1)+f-1,x=(r+1)*(p-1)+f,v=(r+1)*p+f;a.push(g,m,v),a.push(m,x,v)}this.setIndex(a),this.setAttribute("position",new Ge(o,3)),this.setAttribute("normal",new Ge(h,3)),this.setAttribute("uv",new Ge(c,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radius,e.tube,e.radialSegments,e.tubularSegments,e.arc)}},Sl=class i extends ct{constructor(e=1,t=.4,n=64,r=8,s=2,a=3){super(),this.type="TorusKnotGeometry",this.parameters={radius:e,tube:t,tubularSegments:n,radialSegments:r,p:s,q:a},n=Math.floor(n),r=Math.floor(r);let o=[],h=[],c=[],u=[],l=new R,d=new R,p=new R,f=new R,g=new R,m=new R,x=new R;for(let y=0;y<=n;++y){let S=y/n*s*Math.PI*2;v(S,s,a,e,p),v(S+.01,s,a,e,f),m.subVectors(f,p),x.addVectors(f,p),g.crossVectors(m,x),x.crossVectors(g,m),g.normalize(),x.normalize();for(let w=0;w<=r;++w){let I=w/r*Math.PI*2,N=-t*Math.cos(I),F=t*Math.sin(I);l.x=p.x+(N*x.x+F*g.x),l.y=p.y+(N*x.y+F*g.y),l.z=p.z+(N*x.z+F*g.z),h.push(l.x,l.y,l.z),d.subVectors(l,p).normalize(),c.push(d.x,d.y,d.z),u.push(y/n),u.push(w/r)}}for(let y=1;y<=n;y++)for(let S=1;S<=r;S++){let w=(r+1)*(y-1)+(S-1),I=(r+1)*y+(S-1),N=(r+1)*y+S,F=(r+1)*(y-1)+S;o.push(w,I,F),o.push(I,N,F)}function v(y,S,w,I,N){let F=Math.cos(y),L=Math.sin(y),H=w/S*y,$=Math.cos(H);N.x=I*(2+$)*.5*F,N.y=I*(2+$)*L*.5,N.z=I*Math.sin(H)*.5}this.setIndex(o),this.setAttribute("position",new Ge(h,3)),this.setAttribute("normal",new Ge(c,3)),this.setAttribute("uv",new Ge(u,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radius,e.tube,e.tubularSegments,e.radialSegments,e.p,e.q)}},Cr=class i extends ct{constructor(e=new Fa(new R(-1,-1,0),new R(-1,1,0),new R(1,1,0)),t=64,n=1,r=8,s=!1){super(),this.type="TubeGeometry",this.parameters={path:e,tubularSegments:t,radius:n,radialSegments:r,closed:s};let a=e.computeFrenetFrames(t,s);this.tangents=a.tangents,this.normals=a.normals,this.binormals=a.binormals;let o=new R,h=new R,c=new ge,u=new R,l=[],d=[],p=[],f=[];function g(m){u=e.getPointAt(m/t,u);let x=a.normals[m],v=a.binormals[m];for(let y=0;y<=r;y++){let S=y/r*Math.PI*2,w=Math.sin(S),I=-Math.cos(S);h.x=I*x.x+w*v.x,h.y=I*x.y+w*v.y,h.z=I*x.z+w*v.z,h.normalize(),d.push(h.x,h.y,h.z),o.x=u.x+n*h.x,o.y=u.y+n*h.y,o.z=u.z+n*h.z,l.push(o.x,o.y,o.z)}}(function(){for(let m=0;m<t;m++)g(m);g(s===!1?t:0),(function(){for(let m=0;m<=t;m++)for(let x=0;x<=r;x++)c.x=m/t,c.y=x/r,p.push(c.x,c.y)})(),(function(){for(let m=1;m<=t;m++)for(let x=1;x<=r;x++){let v=(r+1)*(m-1)+(x-1),y=(r+1)*m+(x-1),S=(r+1)*m+x,w=(r+1)*(m-1)+x;f.push(v,y,w),f.push(y,S,w)}})()})(),this.setIndex(f),this.setAttribute("position",new Ge(l,3)),this.setAttribute("normal",new Ge(d,3)),this.setAttribute("uv",new Ge(p,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}toJSON(){let e=super.toJSON();return e.path=this.parameters.path.toJSON(),e}static fromJSON(e){return new i(new gl[e.path.type]().fromJSON(e.path),e.tubularSegments,e.radius,e.radialSegments,e.closed)}},Tl=class extends ct{constructor(e=null){if(super(),this.type="WireframeGeometry",this.parameters={geometry:e},e!==null){let t=[],n=new Set,r=new R,s=new R;if(e.index!==null){let a=e.attributes.position,o=e.index,h=e.groups;h.length===0&&(h=[{start:0,count:o.count,materialIndex:0}]);for(let c=0,u=h.length;c<u;++c){let l=h[c],d=l.start;for(let p=d,f=d+l.count;p<f;p+=3)for(let g=0;g<3;g++){let m=o.getX(p+g),x=o.getX(p+(g+1)%3);r.fromBufferAttribute(a,m),s.fromBufferAttribute(a,x),Mp(r,s,n)===!0&&(t.push(r.x,r.y,r.z),t.push(s.x,s.y,s.z))}}}else{let a=e.attributes.position;for(let o=0,h=a.count/3;o<h;o++)for(let c=0;c<3;c++){let u=3*o+c,l=3*o+(c+1)%3;r.fromBufferAttribute(a,u),s.fromBufferAttribute(a,l),Mp(r,s,n)===!0&&(t.push(r.x,r.y,r.z),t.push(s.x,s.y,s.z))}}this.setAttribute("position",new Ge(t,3))}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}};function Mp(i,e,t){let n=`${i.x},${i.y},${i.z}-${e.x},${e.y},${e.z}`,r=`${e.x},${e.y},${e.z}-${i.x},${i.y},${i.z}`;return t.has(n)!==!0&&t.has(r)!==!0&&(t.add(n),t.add(r),!0)}var c_=Object.freeze({__proto__:null,BoxGeometry:qi,CapsuleGeometry:cl,CircleGeometry:Er,ConeGeometry:hl,CylinderGeometry:zn,DodecahedronGeometry:ul,EdgesGeometry:dl,ExtrudeGeometry:xl,IcosahedronGeometry:yl,LatheGeometry:Rn,OctahedronGeometry:_l,PlaneGeometry:Nt,PolyhedronGeometry:wr,RingGeometry:Ml,ShapeGeometry:ks,SphereGeometry:Rr,TetrahedronGeometry:bl,TorusGeometry:Zi,TorusKnotGeometry:Sl,TubeGeometry:Cr,WireframeGeometry:Tl});var Cn=class extends ji{constructor(e){super(),this.isMeshStandardMaterial=!0,this.type="MeshStandardMaterial",this.defines={STANDARD:""},this.color=new He(16777215),this.roughness=1,this.metalness=0,this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.emissive=new He(0),this.emissiveIntensity=1,this.emissiveMap=null,this.bumpMap=null,this.bumpScale=1,this.normalMap=null,this.normalMapType=0,this.normalScale=new ge(1,1),this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.roughnessMap=null,this.metalnessMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new tn,this.envMapIntensity=1,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.flatShading=!1,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.defines={STANDARD:""},this.color.copy(e.color),this.roughness=e.roughness,this.metalness=e.metalness,this.map=e.map,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.emissive.copy(e.emissive),this.emissiveMap=e.emissiveMap,this.emissiveIntensity=e.emissiveIntensity,this.bumpMap=e.bumpMap,this.bumpScale=e.bumpScale,this.normalMap=e.normalMap,this.normalMapType=e.normalMapType,this.normalScale.copy(e.normalScale),this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.roughnessMap=e.roughnessMap,this.metalnessMap=e.metalnessMap,this.alphaMap=e.alphaMap,this.envMap=e.envMap,this.envMapRotation.copy(e.envMapRotation),this.envMapIntensity=e.envMapIntensity,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.flatShading=e.flatShading,this.fog=e.fog,this}};var El=class extends ji{constructor(e){super(),this.isMeshDepthMaterial=!0,this.type="MeshDepthMaterial",this.depthPacking=3200,this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.wireframe=!1,this.wireframeLinewidth=1,this.setValues(e)}copy(e){return super.copy(e),this.depthPacking=e.depthPacking,this.map=e.map,this.alphaMap=e.alphaMap,this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this}},wl=class extends ji{constructor(e){super(),this.isMeshDistanceMaterial=!0,this.type="MeshDistanceMaterial",this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.setValues(e)}copy(e){return super.copy(e),this.map=e.map,this.alphaMap=e.alphaMap,this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this}};function Zo(i,e){return i&&i.constructor!==e?typeof e.BYTES_PER_ELEMENT=="number"?new e(i):Array.prototype.slice.call(i):i}function Rg(i){return ArrayBuffer.isView(i)&&!(i instanceof DataView)}var jr=class{constructor(e,t,n,r){this.parameterPositions=e,this._cachedIndex=0,this.resultBuffer=r!==void 0?r:new t.constructor(n),this.sampleValues=t,this.valueSize=n,this.settings=null,this.DefaultSettings_={}}evaluate(e){let t=this.parameterPositions,n=this._cachedIndex,r=t[n],s=t[n-1];n:{e:{let a;t:{i:if(!(e<r)){for(let o=n+2;;){if(r===void 0){if(e<s)break i;return n=t.length,this._cachedIndex=n,this.copySampleValue_(n-1)}if(n===o)break;if(s=r,r=t[++n],e<r)break e}a=t.length;break t}if(!(e>=s)){let o=t[1];e<o&&(n=2,s=o);for(let h=n-2;;){if(s===void 0)return this._cachedIndex=0,this.copySampleValue_(0);if(n===h)break;if(r=s,s=t[--n-1],e>=s)break e}a=n,n=0;break t}break n}for(;n<a;){let o=n+a>>>1;e<t[o]?a=o:n=o+1}if(r=t[n],s=t[n-1],s===void 0)return this._cachedIndex=0,this.copySampleValue_(0);if(r===void 0)return n=t.length,this._cachedIndex=n,this.copySampleValue_(n-1)}this._cachedIndex=n,this.intervalChanged_(n,s,r)}return this.interpolate_(n,s,e,r)}getSettings_(){return this.settings||this.DefaultSettings_}copySampleValue_(e){let t=this.resultBuffer,n=this.sampleValues,r=this.valueSize,s=e*r;for(let a=0;a!==r;++a)t[a]=n[s+a];return t}interpolate_(){throw new Error("call to abstract method")}intervalChanged_(){}},Al=class extends jr{constructor(e,t,n,r){super(e,t,n,r),this._weightPrev=-0,this._offsetPrev=-0,this._weightNext=-0,this._offsetNext=-0,this.DefaultSettings_={endingStart:mh,endingEnd:mh}}intervalChanged_(e,t,n){let r=this.parameterPositions,s=e-2,a=e+1,o=r[s],h=r[a];if(o===void 0)switch(this.getSettings_().endingStart){case gh:s=e,o=2*t-n;break;case vh:s=r.length-2,o=t+r[s]-r[s+1];break;default:s=e,o=n}if(h===void 0)switch(this.getSettings_().endingEnd){case gh:a=e,h=2*n-t;break;case vh:a=1,h=n+r[1]-r[0];break;default:a=e-1,h=t}let c=.5*(n-t),u=this.valueSize;this._weightPrev=c/(t-o),this._weightNext=c/(h-n),this._offsetPrev=s*u,this._offsetNext=a*u}interpolate_(e,t,n,r){let s=this.resultBuffer,a=this.sampleValues,o=this.valueSize,h=e*o,c=h-o,u=this._offsetPrev,l=this._offsetNext,d=this._weightPrev,p=this._weightNext,f=(n-t)/(r-t),g=f*f,m=g*f,x=-d*m+2*d*g-d*f,v=(1+d)*m+(-1.5-2*d)*g+(-.5+d)*f+1,y=(-1-p)*m+(1.5+p)*g+.5*f,S=p*m-p*g;for(let w=0;w!==o;++w)s[w]=x*a[u+w]+v*a[c+w]+y*a[h+w]+S*a[l+w];return s}},Rl=class extends jr{constructor(e,t,n,r){super(e,t,n,r)}interpolate_(e,t,n,r){let s=this.resultBuffer,a=this.sampleValues,o=this.valueSize,h=e*o,c=h-o,u=(n-t)/(r-t),l=1-u;for(let d=0;d!==o;++d)s[d]=a[c+d]*l+a[h+d]*u;return s}},Cl=class extends jr{constructor(e,t,n,r){super(e,t,n,r)}interpolate_(e){return this.copySampleValue_(e-1)}},On=class{constructor(e,t,n,r){if(e===void 0)throw new Error("THREE.KeyframeTrack: track name is undefined");if(t===void 0||t.length===0)throw new Error("THREE.KeyframeTrack: no keyframes in track named "+e);this.name=e,this.times=Zo(t,this.TimeBufferType),this.values=Zo(n,this.ValueBufferType),this.setInterpolation(r||this.DefaultInterpolation)}static toJSON(e){let t=e.constructor,n;if(t.toJSON!==this.toJSON)n=t.toJSON(e);else{n={name:e.name,times:Zo(e.times,Array),values:Zo(e.values,Array)};let r=e.getInterpolation();r!==e.DefaultInterpolation&&(n.interpolation=r)}return n.type=e.ValueTypeName,n}InterpolantFactoryMethodDiscrete(e){return new Cl(this.times,this.values,this.getValueSize(),e)}InterpolantFactoryMethodLinear(e){return new Rl(this.times,this.values,this.getValueSize(),e)}InterpolantFactoryMethodSmooth(e){return new Al(this.times,this.values,this.getValueSize(),e)}setInterpolation(e){let t;switch(e){case Ta:t=this.InterpolantFactoryMethodDiscrete;break;case el:t=this.InterpolantFactoryMethodLinear;break;case Ko:t=this.InterpolantFactoryMethodSmooth}if(t===void 0){let n="unsupported interpolation for "+this.ValueTypeName+" keyframe track named "+this.name;if(this.createInterpolant===void 0){if(e===this.DefaultInterpolation)throw new Error(n);this.setInterpolation(this.DefaultInterpolation)}return console.warn("THREE.KeyframeTrack:",n),this}return this.createInterpolant=t,this}getInterpolation(){switch(this.createInterpolant){case this.InterpolantFactoryMethodDiscrete:return Ta;case this.InterpolantFactoryMethodLinear:return el;case this.InterpolantFactoryMethodSmooth:return Ko}}getValueSize(){return this.values.length/this.times.length}shift(e){if(e!==0){let t=this.times;for(let n=0,r=t.length;n!==r;++n)t[n]+=e}return this}scale(e){if(e!==1){let t=this.times;for(let n=0,r=t.length;n!==r;++n)t[n]*=e}return this}trim(e,t){let n=this.times,r=n.length,s=0,a=r-1;for(;s!==r&&n[s]<e;)++s;for(;a!==-1&&n[a]>t;)--a;if(++a,s!==0||a!==r){s>=a&&(a=Math.max(a,1),s=a-1);let o=this.getValueSize();this.times=n.slice(s,a),this.values=this.values.slice(s*o,a*o)}return this}validate(){let e=!0,t=this.getValueSize();t-Math.floor(t)!==0&&(console.error("THREE.KeyframeTrack: Invalid value size in track.",this),e=!1);let n=this.times,r=this.values,s=n.length;s===0&&(console.error("THREE.KeyframeTrack: Track is empty.",this),e=!1);let a=null;for(let o=0;o!==s;o++){let h=n[o];if(typeof h=="number"&&isNaN(h)){console.error("THREE.KeyframeTrack: Time is not a valid number.",this,o,h),e=!1;break}if(a!==null&&a>h){console.error("THREE.KeyframeTrack: Out of order keys.",this,o,h,a),e=!1;break}a=h}if(r!==void 0&&Rg(r))for(let o=0,h=r.length;o!==h;++o){let c=r[o];if(isNaN(c)){console.error("THREE.KeyframeTrack: Value is not a valid number.",this,o,c),e=!1;break}}return e}optimize(){let e=this.times.slice(),t=this.values.slice(),n=this.getValueSize(),r=this.getInterpolation()===Ko,s=e.length-1,a=1;for(let o=1;o<s;++o){let h=!1,c=e[o];if(c!==e[o+1]&&(o!==1||c!==e[0]))if(r)h=!0;else{let u=o*n,l=u-n,d=u+n;for(let p=0;p!==n;++p){let f=t[u+p];if(f!==t[l+p]||f!==t[d+p]){h=!0;break}}}if(h){if(o!==a){e[a]=e[o];let u=o*n,l=a*n;for(let d=0;d!==n;++d)t[l+d]=t[u+d]}++a}}if(s>0){e[a]=e[s];for(let o=s*n,h=a*n,c=0;c!==n;++c)t[h+c]=t[o+c];++a}return a!==e.length?(this.times=e.slice(0,a),this.values=t.slice(0,a*n)):(this.times=e,this.values=t),this}clone(){let e=this.times.slice(),t=this.values.slice(),n=new this.constructor(this.name,e,t);return n.createInterpolant=this.createInterpolant,n}};On.prototype.ValueTypeName="",On.prototype.TimeBufferType=Float32Array,On.prototype.ValueBufferType=Float32Array,On.prototype.DefaultInterpolation=el;var yr=class extends On{constructor(e,t,n){super(e,t,n)}};yr.prototype.ValueTypeName="bool",yr.prototype.ValueBufferType=Array,yr.prototype.DefaultInterpolation=Ta,yr.prototype.InterpolantFactoryMethodLinear=void 0,yr.prototype.InterpolantFactoryMethodSmooth=void 0;var Pl=class extends On{constructor(e,t,n,r){super(e,t,n,r)}};Pl.prototype.ValueTypeName="color";var Il=class extends On{constructor(e,t,n,r){super(e,t,n,r)}};Il.prototype.ValueTypeName="number";var Ll=class extends jr{constructor(e,t,n,r){super(e,t,n,r)}interpolate_(e,t,n,r){let s=this.resultBuffer,a=this.sampleValues,o=this.valueSize,h=(n-t)/(r-t),c=e*o;for(let u=c+o;c!==u;c+=4)Ut.slerpFlat(s,0,a,c-o,a,c,h);return s}},Ga=class extends On{constructor(e,t,n,r){super(e,t,n,r)}InterpolantFactoryMethodLinear(e){return new Ll(this.times,this.values,this.getValueSize(),e)}};Ga.prototype.ValueTypeName="quaternion",Ga.prototype.InterpolantFactoryMethodSmooth=void 0;var _r=class extends On{constructor(e,t,n){super(e,t,n)}};_r.prototype.ValueTypeName="string",_r.prototype.ValueBufferType=Array,_r.prototype.DefaultInterpolation=Ta,_r.prototype.InterpolantFactoryMethodLinear=void 0,_r.prototype.InterpolantFactoryMethodSmooth=void 0;var Dl=class extends On{constructor(e,t,n,r){super(e,t,n,r)}};Dl.prototype.ValueTypeName="vector";var $o={enabled:!1,files:{},add:function(i,e){this.enabled!==!1&&(this.files[i]=e)},get:function(i){if(this.enabled!==!1)return this.files[i]},remove:function(i){delete this.files[i]},clear:function(){this.files={}}},Ul=class{constructor(e,t,n){let r=this,s,a=!1,o=0,h=0,c=[];this.onStart=void 0,this.onLoad=e,this.onProgress=t,this.onError=n,this.abortController=new AbortController,this.itemStart=function(u){h++,a===!1&&r.onStart!==void 0&&r.onStart(u,o,h),a=!0},this.itemEnd=function(u){o++,r.onProgress!==void 0&&r.onProgress(u,o,h),o===h&&(a=!1,r.onLoad!==void 0&&r.onLoad())},this.itemError=function(u){r.onError!==void 0&&r.onError(u)},this.resolveURL=function(u){return s?s(u):u},this.setURLModifier=function(u){return s=u,this},this.addHandler=function(u,l){return c.push(u,l),this},this.removeHandler=function(u){let l=c.indexOf(u);return l!==-1&&c.splice(l,2),this},this.getHandler=function(u){for(let l=0,d=c.length;l<d;l+=2){let p=c[l],f=c[l+1];if(p.global&&(p.lastIndex=0),p.test(u))return f}return null},this.abort=function(){return this.abortController.abort(),this.abortController=new AbortController,this}}},wf=new Ul,Hs=class{constructor(e){this.manager=e!==void 0?e:wf,this.crossOrigin="anonymous",this.withCredentials=!1,this.path="",this.resourcePath="",this.requestHeader={}}load(){}loadAsync(e,t){let n=this;return new Promise(function(r,s){n.load(e,r,t,s)})}parse(){}setCrossOrigin(e){return this.crossOrigin=e,this}setWithCredentials(e){return this.withCredentials=e,this}setPath(e){return this.path=e,this}setResourcePath(e){return this.resourcePath=e,this}setRequestHeader(e){return this.requestHeader=e,this}abort(){return this}};Hs.DEFAULT_MATERIAL_NAME="__DEFAULT";var Es=new WeakMap,Nl=class extends Hs{constructor(e){super(e)}load(e,t,n,r){this.path!==void 0&&(e=this.path+e),e=this.manager.resolveURL(e);let s=this,a=$o.get(`image:${e}`);if(a!==void 0){if(a.complete===!0)s.manager.itemStart(e),setTimeout(function(){t&&t(a),s.manager.itemEnd(e)},0);else{let l=Es.get(a);l===void 0&&(l=[],Es.set(a,l)),l.push({onLoad:t,onError:r})}return a}let o=Is("img");function h(){u(),t&&t(this);let l=Es.get(this)||[];for(let d=0;d<l.length;d++){let p=l[d];p.onLoad&&p.onLoad(this)}Es.delete(this),s.manager.itemEnd(e)}function c(l){u(),r&&r(l),$o.remove(`image:${e}`);let d=Es.get(this)||[];for(let p=0;p<d.length;p++){let f=d[p];f.onError&&f.onError(l)}Es.delete(this),s.manager.itemError(e),s.manager.itemEnd(e)}function u(){o.removeEventListener("load",h,!1),o.removeEventListener("error",c,!1)}return o.addEventListener("load",h,!1),o.addEventListener("error",c,!1),e.slice(0,5)!=="data:"&&this.crossOrigin!==void 0&&(o.crossOrigin=this.crossOrigin),$o.add(`image:${e}`,o),s.manager.itemStart(e),o.src=e,o}};var Va=class extends Hs{constructor(e){super(e)}load(e,t,n,r){let s=new fn,a=new Nl(this.manager);return a.setCrossOrigin(this.crossOrigin),a.setPath(this.path),a.load(e,function(o){s.image=o,s.needsUpdate=!0,t!==void 0&&t(s)},n,r),s}},Wa=class extends on{constructor(e,t=1){super(),this.isLight=!0,this.type="Light",this.color=new He(e),this.intensity=t}dispose(){}copy(e,t){return super.copy(e,t),this.color.copy(e.color),this.intensity=e.intensity,this}toJSON(e){let t=super.toJSON(e);return t.object.color=this.color.getHex(),t.object.intensity=this.intensity,this.groundColor!==void 0&&(t.object.groundColor=this.groundColor.getHex()),this.distance!==void 0&&(t.object.distance=this.distance),this.angle!==void 0&&(t.object.angle=this.angle),this.decay!==void 0&&(t.object.decay=this.decay),this.penumbra!==void 0&&(t.object.penumbra=this.penumbra),this.shadow!==void 0&&(t.object.shadow=this.shadow.toJSON()),this.target!==void 0&&(t.object.target=this.target.uuid),t}},Xa=class extends Wa{constructor(e,t,n){super(e,n),this.isHemisphereLight=!0,this.type="HemisphereLight",this.position.copy(on.DEFAULT_UP),this.updateMatrix(),this.groundColor=new He(t)}copy(e,t){return super.copy(e,t),this.groundColor.copy(e.groundColor),this}},ph=new qe,bp=new R,Sp=new R,Eh=class{constructor(e){this.camera=e,this.intensity=1,this.bias=0,this.normalBias=0,this.radius=1,this.blurSamples=8,this.mapSize=new ge(512,512),this.mapType=Ai,this.map=null,this.mapPass=null,this.matrix=new qe,this.autoUpdate=!0,this.needsUpdate=!1,this._frustum=new Tr,this._frameExtents=new ge(1,1),this._viewportCount=1,this._viewports=[new bt(0,0,1,1)]}getViewportCount(){return this._viewportCount}getFrustum(){return this._frustum}updateMatrices(e){let t=this.camera,n=this.matrix;bp.setFromMatrixPosition(e.matrixWorld),t.position.copy(bp),Sp.setFromMatrixPosition(e.target.matrixWorld),t.lookAt(Sp),t.updateMatrixWorld(),ph.multiplyMatrices(t.projectionMatrix,t.matrixWorldInverse),this._frustum.setFromProjectionMatrix(ph,t.coordinateSystem,t.reversedDepth),t.reversedDepth?n.set(.5,0,0,.5,0,.5,0,.5,0,0,1,0,0,0,0,1):n.set(.5,0,0,.5,0,.5,0,.5,0,0,.5,.5,0,0,0,1),n.multiply(ph)}getViewport(e){return this._viewports[e]}getFrameExtents(){return this._frameExtents}dispose(){this.map&&this.map.dispose(),this.mapPass&&this.mapPass.dispose()}copy(e){return this.camera=e.camera.clone(),this.intensity=e.intensity,this.bias=e.bias,this.radius=e.radius,this.autoUpdate=e.autoUpdate,this.needsUpdate=e.needsUpdate,this.normalBias=e.normalBias,this.blurSamples=e.blurSamples,this.mapSize.copy(e.mapSize),this}clone(){return new this.constructor().copy(this)}toJSON(){let e={};return this.intensity!==1&&(e.intensity=this.intensity),this.bias!==0&&(e.bias=this.bias),this.normalBias!==0&&(e.normalBias=this.normalBias),this.radius!==1&&(e.radius=this.radius),this.mapSize.x===512&&this.mapSize.y===512||(e.mapSize=this.mapSize.toArray()),e.camera=this.camera.toJSON(!1).object,delete e.camera.matrix,e}};var h_=new qe,u_=new R,d_=new R;var Ti=class extends Ns{constructor(e=-1,t=1,n=1,r=-1,s=.1,a=2e3){super(),this.isOrthographicCamera=!0,this.type="OrthographicCamera",this.zoom=1,this.view=null,this.left=e,this.right=t,this.top=n,this.bottom=r,this.near=s,this.far=a,this.updateProjectionMatrix()}copy(e,t){return super.copy(e,t),this.left=e.left,this.right=e.right,this.top=e.top,this.bottom=e.bottom,this.near=e.near,this.far=e.far,this.zoom=e.zoom,this.view=e.view===null?null:Object.assign({},e.view),this}setViewOffset(e,t,n,r,s,a){this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=e,this.view.fullHeight=t,this.view.offsetX=n,this.view.offsetY=r,this.view.width=s,this.view.height=a,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){let e=(this.right-this.left)/(2*this.zoom),t=(this.top-this.bottom)/(2*this.zoom),n=(this.right+this.left)/2,r=(this.top+this.bottom)/2,s=n-e,a=n+e,o=r+t,h=r-t;if(this.view!==null&&this.view.enabled){let c=(this.right-this.left)/this.view.fullWidth/this.zoom,u=(this.top-this.bottom)/this.view.fullHeight/this.zoom;s+=c*this.view.offsetX,a=s+c*this.view.width,o-=u*this.view.offsetY,h=o-u*this.view.height}this.projectionMatrix.makeOrthographic(s,a,o,h,this.near,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(e){let t=super.toJSON(e);return t.object.zoom=this.zoom,t.object.left=this.left,t.object.right=this.right,t.object.top=this.top,t.object.bottom=this.bottom,t.object.near=this.near,t.object.far=this.far,this.view!==null&&(t.object.view=Object.assign({},this.view)),t}},wh=class extends Eh{constructor(){super(new Ti(-5,5,5,-5,.5,500)),this.isDirectionalLightShadow=!0}},Gs=class extends Wa{constructor(e,t){super(e,t),this.isDirectionalLight=!0,this.type="DirectionalLight",this.position.copy(on.DEFAULT_UP),this.updateMatrix(),this.target=new on,this.shadow=new wh}dispose(){this.shadow.dispose()}copy(e){return super.copy(e),this.target=e.target.clone(),this.shadow=e.shadow.clone(),this}};var p_=new qe,f_=new qe,m_=new qe;var Fl=class extends an{constructor(e=[]){super(),this.isArrayCamera=!0,this.isMultiViewCamera=!1,this.cameras=e}};var g_=new R,v_=new Ut,x_=new R,y_=new R,__=new R;var M_=new R,b_=new Ut,S_=new R,T_=new R;var yu="\\[\\]\\.:\\/",Cg=new RegExp("["+yu+"]","g"),fh="[^"+yu+"]",Pg="[^"+yu.replace("\\.","")+"]",Ig=new RegExp("^"+/((?:WC+[\/:])*)/.source.replace("WC",fh)+/(WCOD+)?/.source.replace("WCOD",Pg)+/(?:\.(WC+)(?:\[(.+)\])?)?/.source.replace("WC",fh)+/\.(WC+)(?:\[(.+)\])?/.source.replace("WC",fh)+"$"),Lg=["material","materials","bones","map"],Rt=class i{constructor(e,t,n){this.path=t,this.parsedPath=n||i.parseTrackName(t),this.node=i.findNode(e,this.parsedPath.nodeName),this.rootNode=e,this.getValue=this._getValue_unbound,this.setValue=this._setValue_unbound}static create(e,t,n){return e&&e.isAnimationObjectGroup?new i.Composite(e,t,n):new i(e,t,n)}static sanitizeNodeName(e){return e.replace(/\s/g,"_").replace(Cg,"")}static parseTrackName(e){let t=Ig.exec(e);if(t===null)throw new Error("PropertyBinding: Cannot parse trackName: "+e);let n={nodeName:t[2],objectName:t[3],objectIndex:t[4],propertyName:t[5],propertyIndex:t[6]},r=n.nodeName&&n.nodeName.lastIndexOf(".");if(r!==void 0&&r!==-1){let s=n.nodeName.substring(r+1);Lg.indexOf(s)!==-1&&(n.nodeName=n.nodeName.substring(0,r),n.objectName=s)}if(n.propertyName===null||n.propertyName.length===0)throw new Error("PropertyBinding: can not parse propertyName from trackName: "+e);return n}static findNode(e,t){if(t===void 0||t===""||t==="."||t===-1||t===e.name||t===e.uuid)return e;if(e.skeleton){let n=e.skeleton.getBoneByName(t);if(n!==void 0)return n}if(e.children){let n=function(s){for(let a=0;a<s.length;a++){let o=s[a];if(o.name===t||o.uuid===t)return o;let h=n(o.children);if(h)return h}return null},r=n(e.children);if(r)return r}return null}_getValue_unavailable(){}_setValue_unavailable(){}_getValue_direct(e,t){e[t]=this.targetObject[this.propertyName]}_getValue_array(e,t){let n=this.resolvedProperty;for(let r=0,s=n.length;r!==s;++r)e[t++]=n[r]}_getValue_arrayElement(e,t){e[t]=this.resolvedProperty[this.propertyIndex]}_getValue_toArray(e,t){this.resolvedProperty.toArray(e,t)}_setValue_direct(e,t){this.targetObject[this.propertyName]=e[t]}_setValue_direct_setNeedsUpdate(e,t){this.targetObject[this.propertyName]=e[t],this.targetObject.needsUpdate=!0}_setValue_direct_setMatrixWorldNeedsUpdate(e,t){this.targetObject[this.propertyName]=e[t],this.targetObject.matrixWorldNeedsUpdate=!0}_setValue_array(e,t){let n=this.resolvedProperty;for(let r=0,s=n.length;r!==s;++r)n[r]=e[t++]}_setValue_array_setNeedsUpdate(e,t){let n=this.resolvedProperty;for(let r=0,s=n.length;r!==s;++r)n[r]=e[t++];this.targetObject.needsUpdate=!0}_setValue_array_setMatrixWorldNeedsUpdate(e,t){let n=this.resolvedProperty;for(let r=0,s=n.length;r!==s;++r)n[r]=e[t++];this.targetObject.matrixWorldNeedsUpdate=!0}_setValue_arrayElement(e,t){this.resolvedProperty[this.propertyIndex]=e[t]}_setValue_arrayElement_setNeedsUpdate(e,t){this.resolvedProperty[this.propertyIndex]=e[t],this.targetObject.needsUpdate=!0}_setValue_arrayElement_setMatrixWorldNeedsUpdate(e,t){this.resolvedProperty[this.propertyIndex]=e[t],this.targetObject.matrixWorldNeedsUpdate=!0}_setValue_fromArray(e,t){this.resolvedProperty.fromArray(e,t)}_setValue_fromArray_setNeedsUpdate(e,t){this.resolvedProperty.fromArray(e,t),this.targetObject.needsUpdate=!0}_setValue_fromArray_setMatrixWorldNeedsUpdate(e,t){this.resolvedProperty.fromArray(e,t),this.targetObject.matrixWorldNeedsUpdate=!0}_getValue_unbound(e,t){this.bind(),this.getValue(e,t)}_setValue_unbound(e,t){this.bind(),this.setValue(e,t)}bind(){let e=this.node,t=this.parsedPath,n=t.objectName,r=t.propertyName,s=t.propertyIndex;if(e||(e=i.findNode(this.rootNode,t.nodeName),this.node=e),this.getValue=this._getValue_unavailable,this.setValue=this._setValue_unavailable,!e)return void console.warn("THREE.PropertyBinding: No target node found for track: "+this.path+".");if(n){let c=t.objectIndex;switch(n){case"materials":if(!e.material)return void console.error("THREE.PropertyBinding: Can not bind to material as node does not have a material.",this);if(!e.material.materials)return void console.error("THREE.PropertyBinding: Can not bind to material.materials as node.material does not have a materials array.",this);e=e.material.materials;break;case"bones":if(!e.skeleton)return void console.error("THREE.PropertyBinding: Can not bind to bones as node does not have a skeleton.",this);e=e.skeleton.bones;for(let u=0;u<e.length;u++)if(e[u].name===c){c=u;break}break;case"map":if("map"in e){e=e.map;break}if(!e.material)return void console.error("THREE.PropertyBinding: Can not bind to material as node does not have a material.",this);if(!e.material.map)return void console.error("THREE.PropertyBinding: Can not bind to material.map as node.material does not have a map.",this);e=e.material.map;break;default:if(e[n]===void 0)return void console.error("THREE.PropertyBinding: Can not bind to objectName of node undefined.",this);e=e[n]}if(c!==void 0){if(e[c]===void 0)return void console.error("THREE.PropertyBinding: Trying to bind to objectIndex of objectName, but is undefined.",this,e);e=e[c]}}let a=e[r];if(a===void 0){let c=t.nodeName;return void console.error("THREE.PropertyBinding: Trying to update property for track: "+c+"."+r+" but it wasn't found.",e)}let o=this.Versioning.None;this.targetObject=e,e.isMaterial===!0?o=this.Versioning.NeedsUpdate:e.isObject3D===!0&&(o=this.Versioning.MatrixWorldNeedsUpdate);let h=this.BindingType.Direct;if(s!==void 0){if(r==="morphTargetInfluences"){if(!e.geometry)return void console.error("THREE.PropertyBinding: Can not bind to morphTargetInfluences because node does not have a geometry.",this);if(!e.geometry.morphAttributes)return void console.error("THREE.PropertyBinding: Can not bind to morphTargetInfluences because node does not have a geometry.morphAttributes.",this);e.morphTargetDictionary[s]!==void 0&&(s=e.morphTargetDictionary[s])}h=this.BindingType.ArrayElement,this.resolvedProperty=a,this.propertyIndex=s}else a.fromArray!==void 0&&a.toArray!==void 0?(h=this.BindingType.HasFromToArray,this.resolvedProperty=a):Array.isArray(a)?(h=this.BindingType.EntireArray,this.resolvedProperty=a):this.propertyName=r;this.getValue=this.GetterByBindingType[h],this.setValue=this.SetterByBindingTypeAndVersioning[h][o]}unbind(){this.node=null,this.getValue=this._getValue_unbound,this.setValue=this._setValue_unbound}};Rt.Composite=class{constructor(i,e,t){let n=t||Rt.parseTrackName(e);this._targetGroup=i,this._bindings=i.subscribe_(e,n)}getValue(i,e){this.bind();let t=this._targetGroup.nCachedObjects_,n=this._bindings[t];n!==void 0&&n.getValue(i,e)}setValue(i,e){let t=this._bindings;for(let n=this._targetGroup.nCachedObjects_,r=t.length;n!==r;++n)t[n].setValue(i,e)}bind(){let i=this._bindings;for(let e=this._targetGroup.nCachedObjects_,t=i.length;e!==t;++e)i[e].bind()}unbind(){let i=this._bindings;for(let e=this._targetGroup.nCachedObjects_,t=i.length;e!==t;++e)i[e].unbind()}},Rt.prototype.BindingType={Direct:0,EntireArray:1,ArrayElement:2,HasFromToArray:3},Rt.prototype.Versioning={None:0,NeedsUpdate:1,MatrixWorldNeedsUpdate:2},Rt.prototype.GetterByBindingType=[Rt.prototype._getValue_direct,Rt.prototype._getValue_array,Rt.prototype._getValue_arrayElement,Rt.prototype._getValue_toArray],Rt.prototype.SetterByBindingTypeAndVersioning=[[Rt.prototype._setValue_direct,Rt.prototype._setValue_direct_setNeedsUpdate,Rt.prototype._setValue_direct_setMatrixWorldNeedsUpdate],[Rt.prototype._setValue_array,Rt.prototype._setValue_array_setNeedsUpdate,Rt.prototype._setValue_array_setMatrixWorldNeedsUpdate],[Rt.prototype._setValue_arrayElement,Rt.prototype._setValue_arrayElement_setNeedsUpdate,Rt.prototype._setValue_arrayElement_setMatrixWorldNeedsUpdate],[Rt.prototype._setValue_fromArray,Rt.prototype._setValue_fromArray_setNeedsUpdate,Rt.prototype._setValue_fromArray_setMatrixWorldNeedsUpdate]];var E_=new Float32Array(1);var Tp=new qe,qr=class{constructor(e,t,n=0,r=1/0){this.ray=new Mr(e,t),this.near=n,this.far=r,this.camera=null,this.layers=new Us,this.params={Mesh:{},Line:{threshold:1},LOD:{},Points:{threshold:1},Sprite:{}}}set(e,t){this.ray.set(e,t)}setFromCamera(e,t){t.isPerspectiveCamera?(this.ray.origin.setFromMatrixPosition(t.matrixWorld),this.ray.direction.set(e.x,e.y,.5).unproject(t).sub(this.ray.origin).normalize(),this.camera=t):t.isOrthographicCamera?(this.ray.origin.set(e.x,e.y,(t.near+t.far)/(t.near-t.far)).unproject(t),this.ray.direction.set(0,0,-1).transformDirection(t.matrixWorld),this.camera=t):console.error("THREE.Raycaster: Unsupported camera type: "+t.type)}setFromXRController(e){return Tp.identity().extractRotation(e.matrixWorld),this.ray.origin.setFromMatrixPosition(e.matrixWorld),this.ray.direction.set(0,0,-1).applyMatrix4(Tp),this}intersectObject(e,t=!0,n=[]){return Ah(e,this,n,t),n.sort(Ep),n}intersectObjects(e,t=!0,n=[]){for(let r=0,s=e.length;r<s;r++)Ah(e[r],this,n,t);return n.sort(Ep),n}};function Ep(i,e){return i.distance-e.distance}function Ah(i,e,t,n){let r=!0;if(i.layers.test(e.layers)&&i.raycast(e,t)===!1&&(r=!1),r===!0&&n===!0){let s=i.children;for(let a=0,o=s.length;a<o;a++)Ah(s[a],e,t,!0)}}var w_=new ge;var A_=new R,R_=new R,C_=new R,P_=new R,I_=new R,L_=new R,D_=new R;var U_=new R;var N_=new R,F_=new qe,B_=new qe;var O_=new R,z_=new He,k_=new He;var H_=new R,G_=new R,V_=new R;var W_=new R,X_=new Ns;var j_=new Yn;var q_=new R;function _u(i,e,t,n){let r=(function(s){switch(s){case Ai:case Dh:return{byteLength:1,components:1};case Xs:case Uh:case js:return{byteLength:2,components:1};case Jl:case Zl:return{byteLength:2,components:4};case Zr:case Yl:case ri:return{byteLength:4,components:1};case Nh:case Fh:return{byteLength:4,components:3}}throw new Error(`Unknown texture type ${s}.`)})(n);switch(t){case 1021:return i*e;case Kl:case $l:return i*e/r.components*r.byteLength;case 1030:case 1031:return i*e*2/r.components*r.byteLength;case 1022:return i*e*3/r.components*r.byteLength;case si:case 1033:return i*e*4/r.components*r.byteLength;case 33776:case 33777:return Math.floor((i+3)/4)*Math.floor((e+3)/4)*8;case 33778:case 33779:return Math.floor((i+3)/4)*Math.floor((e+3)/4)*16;case 35841:case 35843:return Math.max(i,16)*Math.max(e,8)/4;case 35840:case 35842:return Math.max(i,8)*Math.max(e,8)/2;case 36196:case 37492:return Math.floor((i+3)/4)*Math.floor((e+3)/4)*8;case 37496:case 37808:return Math.floor((i+3)/4)*Math.floor((e+3)/4)*16;case 37809:return Math.floor((i+4)/5)*Math.floor((e+3)/4)*16;case 37810:return Math.floor((i+4)/5)*Math.floor((e+4)/5)*16;case 37811:return Math.floor((i+5)/6)*Math.floor((e+4)/5)*16;case 37812:return Math.floor((i+5)/6)*Math.floor((e+5)/6)*16;case 37813:return Math.floor((i+7)/8)*Math.floor((e+4)/5)*16;case 37814:return Math.floor((i+7)/8)*Math.floor((e+5)/6)*16;case 37815:return Math.floor((i+7)/8)*Math.floor((e+7)/8)*16;case 37816:return Math.floor((i+9)/10)*Math.floor((e+4)/5)*16;case 37817:return Math.floor((i+9)/10)*Math.floor((e+5)/6)*16;case 37818:return Math.floor((i+9)/10)*Math.floor((e+7)/8)*16;case 37819:return Math.floor((i+9)/10)*Math.floor((e+9)/10)*16;case 37820:return Math.floor((i+11)/12)*Math.floor((e+9)/10)*16;case 37821:return Math.floor((i+11)/12)*Math.floor((e+11)/12)*16;case 36492:case 36494:case 36495:return Math.ceil(i/4)*Math.ceil(e/4)*16;case 36283:case 36284:return Math.ceil(i/4)*Math.ceil(e/4)*8;case 36285:case 36286:return Math.ceil(i/4)*Math.ceil(e/4)*16}throw new Error(`Unable to determine texture byte length for ${t} format.`)}typeof __THREE_DEVTOOLS__!="undefined"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("register",{detail:{revision:"180"}})),typeof window!="undefined"&&(window.__THREE__?console.warn("WARNING: Multiple instances of Three.js being imported."):window.__THREE__="180");/**
 * @license
 * Copyright 2010-2025 Three.js Authors
 * SPDX-License-Identifier: MIT
 */function Zf(){let i=null,e=!1,t=null,n=null;function r(s,a){t(s,a),n=i.requestAnimationFrame(r)}return{start:function(){e!==!0&&t!==null&&(n=i.requestAnimationFrame(r),e=!0)},stop:function(){i.cancelAnimationFrame(n),e=!1},setAnimationLoop:function(s){t=s},setContext:function(s){i=s}}}function zg(i){let e=new WeakMap;return{get:function(t){return t.isInterleavedBufferAttribute&&(t=t.data),e.get(t)},remove:function(t){t.isInterleavedBufferAttribute&&(t=t.data);let n=e.get(t);n&&(i.deleteBuffer(n.buffer),e.delete(t))},update:function(t,n){if(t.isInterleavedBufferAttribute&&(t=t.data),t.isGLBufferAttribute){let s=e.get(t);return void((!s||s.version<t.version)&&e.set(t,{buffer:t.buffer,type:t.type,bytesPerElement:t.elementSize,version:t.version}))}let r=e.get(t);if(r===void 0)e.set(t,(function(s,a){let o=s.array,h=s.usage,c=o.byteLength,u=i.createBuffer(),l;if(i.bindBuffer(a,u),i.bufferData(a,o,h),s.onUploadCallback(),o instanceof Float32Array)l=i.FLOAT;else if(typeof Float16Array!="undefined"&&o instanceof Float16Array)l=i.HALF_FLOAT;else if(o instanceof Uint16Array)l=s.isFloat16BufferAttribute?i.HALF_FLOAT:i.UNSIGNED_SHORT;else if(o instanceof Int16Array)l=i.SHORT;else if(o instanceof Uint32Array)l=i.UNSIGNED_INT;else if(o instanceof Int32Array)l=i.INT;else if(o instanceof Int8Array)l=i.BYTE;else if(o instanceof Uint8Array)l=i.UNSIGNED_BYTE;else{if(!(o instanceof Uint8ClampedArray))throw new Error("THREE.WebGLAttributes: Unsupported buffer data format: "+o);l=i.UNSIGNED_BYTE}return{buffer:u,type:l,bytesPerElement:o.BYTES_PER_ELEMENT,version:s.version,size:c}})(t,n));else if(r.version<t.version){if(r.size!==t.array.byteLength)throw new Error("THREE.WebGLAttributes: The size of the buffer attribute's array buffer does not match the original size. Resizing buffer attributes is not supported.");(function(s,a,o){let h=a.array,c=a.updateRanges;if(i.bindBuffer(o,s),c.length===0)i.bufferSubData(o,0,h);else{c.sort((l,d)=>l.start-d.start);let u=0;for(let l=1;l<c.length;l++){let d=c[u],p=c[l];p.start<=d.start+d.count+1?d.count=Math.max(d.count,p.start+p.count-d.start):(++u,c[u]=p)}c.length=u+1;for(let l=0,d=c.length;l<d;l++){let p=c[l];i.bufferSubData(o,p.start*h.BYTES_PER_ELEMENT,h,p.start,p.count)}a.clearUpdateRanges()}a.onUploadCallback()})(r.buffer,t,n),r.version=t.version}}}}var dt={alphahash_fragment:`#ifdef USE_ALPHAHASH
	if ( diffuseColor.a < getAlphaHashThreshold( vPosition ) ) discard;
#endif`,alphahash_pars_fragment:`#ifdef USE_ALPHAHASH
	const float ALPHA_HASH_SCALE = 0.05;
	float hash2D( vec2 value ) {
		return fract( 1.0e4 * sin( 17.0 * value.x + 0.1 * value.y ) * ( 0.1 + abs( sin( 13.0 * value.y + value.x ) ) ) );
	}
	float hash3D( vec3 value ) {
		return hash2D( vec2( hash2D( value.xy ), value.z ) );
	}
	float getAlphaHashThreshold( vec3 position ) {
		float maxDeriv = max(
			length( dFdx( position.xyz ) ),
			length( dFdy( position.xyz ) )
		);
		float pixScale = 1.0 / ( ALPHA_HASH_SCALE * maxDeriv );
		vec2 pixScales = vec2(
			exp2( floor( log2( pixScale ) ) ),
			exp2( ceil( log2( pixScale ) ) )
		);
		vec2 alpha = vec2(
			hash3D( floor( pixScales.x * position.xyz ) ),
			hash3D( floor( pixScales.y * position.xyz ) )
		);
		float lerpFactor = fract( log2( pixScale ) );
		float x = ( 1.0 - lerpFactor ) * alpha.x + lerpFactor * alpha.y;
		float a = min( lerpFactor, 1.0 - lerpFactor );
		vec3 cases = vec3(
			x * x / ( 2.0 * a * ( 1.0 - a ) ),
			( x - 0.5 * a ) / ( 1.0 - a ),
			1.0 - ( ( 1.0 - x ) * ( 1.0 - x ) / ( 2.0 * a * ( 1.0 - a ) ) )
		);
		float threshold = ( x < ( 1.0 - a ) )
			? ( ( x < a ) ? cases.x : cases.y )
			: cases.z;
		return clamp( threshold , 1.0e-6, 1.0 );
	}
#endif`,alphamap_fragment:`#ifdef USE_ALPHAMAP
	diffuseColor.a *= texture2D( alphaMap, vAlphaMapUv ).g;
#endif`,alphamap_pars_fragment:`#ifdef USE_ALPHAMAP
	uniform sampler2D alphaMap;
#endif`,alphatest_fragment:`#ifdef USE_ALPHATEST
	#ifdef ALPHA_TO_COVERAGE
	diffuseColor.a = smoothstep( alphaTest, alphaTest + fwidth( diffuseColor.a ), diffuseColor.a );
	if ( diffuseColor.a == 0.0 ) discard;
	#else
	if ( diffuseColor.a < alphaTest ) discard;
	#endif
#endif`,alphatest_pars_fragment:`#ifdef USE_ALPHATEST
	uniform float alphaTest;
#endif`,aomap_fragment:`#ifdef USE_AOMAP
	float ambientOcclusion = ( texture2D( aoMap, vAoMapUv ).r - 1.0 ) * aoMapIntensity + 1.0;
	reflectedLight.indirectDiffuse *= ambientOcclusion;
	#if defined( USE_CLEARCOAT ) 
		clearcoatSpecularIndirect *= ambientOcclusion;
	#endif
	#if defined( USE_SHEEN ) 
		sheenSpecularIndirect *= ambientOcclusion;
	#endif
	#if defined( USE_ENVMAP ) && defined( STANDARD )
		float dotNV = saturate( dot( geometryNormal, geometryViewDir ) );
		reflectedLight.indirectSpecular *= computeSpecularOcclusion( dotNV, ambientOcclusion, material.roughness );
	#endif
#endif`,aomap_pars_fragment:`#ifdef USE_AOMAP
	uniform sampler2D aoMap;
	uniform float aoMapIntensity;
#endif`,batching_pars_vertex:`#ifdef USE_BATCHING
	#if ! defined( GL_ANGLE_multi_draw )
	#define gl_DrawID _gl_DrawID
	uniform int _gl_DrawID;
	#endif
	uniform highp sampler2D batchingTexture;
	uniform highp usampler2D batchingIdTexture;
	mat4 getBatchingMatrix( const in float i ) {
		int size = textureSize( batchingTexture, 0 ).x;
		int j = int( i ) * 4;
		int x = j % size;
		int y = j / size;
		vec4 v1 = texelFetch( batchingTexture, ivec2( x, y ), 0 );
		vec4 v2 = texelFetch( batchingTexture, ivec2( x + 1, y ), 0 );
		vec4 v3 = texelFetch( batchingTexture, ivec2( x + 2, y ), 0 );
		vec4 v4 = texelFetch( batchingTexture, ivec2( x + 3, y ), 0 );
		return mat4( v1, v2, v3, v4 );
	}
	float getIndirectIndex( const in int i ) {
		int size = textureSize( batchingIdTexture, 0 ).x;
		int x = i % size;
		int y = i / size;
		return float( texelFetch( batchingIdTexture, ivec2( x, y ), 0 ).r );
	}
#endif
#ifdef USE_BATCHING_COLOR
	uniform sampler2D batchingColorTexture;
	vec3 getBatchingColor( const in float i ) {
		int size = textureSize( batchingColorTexture, 0 ).x;
		int j = int( i );
		int x = j % size;
		int y = j / size;
		return texelFetch( batchingColorTexture, ivec2( x, y ), 0 ).rgb;
	}
#endif`,batching_vertex:`#ifdef USE_BATCHING
	mat4 batchingMatrix = getBatchingMatrix( getIndirectIndex( gl_DrawID ) );
#endif`,begin_vertex:`vec3 transformed = vec3( position );
#ifdef USE_ALPHAHASH
	vPosition = vec3( position );
#endif`,beginnormal_vertex:`vec3 objectNormal = vec3( normal );
#ifdef USE_TANGENT
	vec3 objectTangent = vec3( tangent.xyz );
#endif`,bsdfs:`float G_BlinnPhong_Implicit( ) {
	return 0.25;
}
float D_BlinnPhong( const in float shininess, const in float dotNH ) {
	return RECIPROCAL_PI * ( shininess * 0.5 + 1.0 ) * pow( dotNH, shininess );
}
vec3 BRDF_BlinnPhong( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, const in vec3 specularColor, const in float shininess ) {
	vec3 halfDir = normalize( lightDir + viewDir );
	float dotNH = saturate( dot( normal, halfDir ) );
	float dotVH = saturate( dot( viewDir, halfDir ) );
	vec3 F = F_Schlick( specularColor, 1.0, dotVH );
	float G = G_BlinnPhong_Implicit( );
	float D = D_BlinnPhong( shininess, dotNH );
	return F * ( G * D );
} // validated`,iridescence_fragment:`#ifdef USE_IRIDESCENCE
	const mat3 XYZ_TO_REC709 = mat3(
		 3.2404542, -0.9692660,  0.0556434,
		-1.5371385,  1.8760108, -0.2040259,
		-0.4985314,  0.0415560,  1.0572252
	);
	vec3 Fresnel0ToIor( vec3 fresnel0 ) {
		vec3 sqrtF0 = sqrt( fresnel0 );
		return ( vec3( 1.0 ) + sqrtF0 ) / ( vec3( 1.0 ) - sqrtF0 );
	}
	vec3 IorToFresnel0( vec3 transmittedIor, float incidentIor ) {
		return pow2( ( transmittedIor - vec3( incidentIor ) ) / ( transmittedIor + vec3( incidentIor ) ) );
	}
	float IorToFresnel0( float transmittedIor, float incidentIor ) {
		return pow2( ( transmittedIor - incidentIor ) / ( transmittedIor + incidentIor ));
	}
	vec3 evalSensitivity( float OPD, vec3 shift ) {
		float phase = 2.0 * PI * OPD * 1.0e-9;
		vec3 val = vec3( 5.4856e-13, 4.4201e-13, 5.2481e-13 );
		vec3 pos = vec3( 1.6810e+06, 1.7953e+06, 2.2084e+06 );
		vec3 var = vec3( 4.3278e+09, 9.3046e+09, 6.6121e+09 );
		vec3 xyz = val * sqrt( 2.0 * PI * var ) * cos( pos * phase + shift ) * exp( - pow2( phase ) * var );
		xyz.x += 9.7470e-14 * sqrt( 2.0 * PI * 4.5282e+09 ) * cos( 2.2399e+06 * phase + shift[ 0 ] ) * exp( - 4.5282e+09 * pow2( phase ) );
		xyz /= 1.0685e-7;
		vec3 rgb = XYZ_TO_REC709 * xyz;
		return rgb;
	}
	vec3 evalIridescence( float outsideIOR, float eta2, float cosTheta1, float thinFilmThickness, vec3 baseF0 ) {
		vec3 I;
		float iridescenceIOR = mix( outsideIOR, eta2, smoothstep( 0.0, 0.03, thinFilmThickness ) );
		float sinTheta2Sq = pow2( outsideIOR / iridescenceIOR ) * ( 1.0 - pow2( cosTheta1 ) );
		float cosTheta2Sq = 1.0 - sinTheta2Sq;
		if ( cosTheta2Sq < 0.0 ) {
			return vec3( 1.0 );
		}
		float cosTheta2 = sqrt( cosTheta2Sq );
		float R0 = IorToFresnel0( iridescenceIOR, outsideIOR );
		float R12 = F_Schlick( R0, 1.0, cosTheta1 );
		float T121 = 1.0 - R12;
		float phi12 = 0.0;
		if ( iridescenceIOR < outsideIOR ) phi12 = PI;
		float phi21 = PI - phi12;
		vec3 baseIOR = Fresnel0ToIor( clamp( baseF0, 0.0, 0.9999 ) );		vec3 R1 = IorToFresnel0( baseIOR, iridescenceIOR );
		vec3 R23 = F_Schlick( R1, 1.0, cosTheta2 );
		vec3 phi23 = vec3( 0.0 );
		if ( baseIOR[ 0 ] < iridescenceIOR ) phi23[ 0 ] = PI;
		if ( baseIOR[ 1 ] < iridescenceIOR ) phi23[ 1 ] = PI;
		if ( baseIOR[ 2 ] < iridescenceIOR ) phi23[ 2 ] = PI;
		float OPD = 2.0 * iridescenceIOR * thinFilmThickness * cosTheta2;
		vec3 phi = vec3( phi21 ) + phi23;
		vec3 R123 = clamp( R12 * R23, 1e-5, 0.9999 );
		vec3 r123 = sqrt( R123 );
		vec3 Rs = pow2( T121 ) * R23 / ( vec3( 1.0 ) - R123 );
		vec3 C0 = R12 + Rs;
		I = C0;
		vec3 Cm = Rs - T121;
		for ( int m = 1; m <= 2; ++ m ) {
			Cm *= r123;
			vec3 Sm = 2.0 * evalSensitivity( float( m ) * OPD, float( m ) * phi );
			I += Cm * Sm;
		}
		return max( I, vec3( 0.0 ) );
	}
#endif`,bumpmap_pars_fragment:`#ifdef USE_BUMPMAP
	uniform sampler2D bumpMap;
	uniform float bumpScale;
	vec2 dHdxy_fwd() {
		vec2 dSTdx = dFdx( vBumpMapUv );
		vec2 dSTdy = dFdy( vBumpMapUv );
		float Hll = bumpScale * texture2D( bumpMap, vBumpMapUv ).x;
		float dBx = bumpScale * texture2D( bumpMap, vBumpMapUv + dSTdx ).x - Hll;
		float dBy = bumpScale * texture2D( bumpMap, vBumpMapUv + dSTdy ).x - Hll;
		return vec2( dBx, dBy );
	}
	vec3 perturbNormalArb( vec3 surf_pos, vec3 surf_norm, vec2 dHdxy, float faceDirection ) {
		vec3 vSigmaX = normalize( dFdx( surf_pos.xyz ) );
		vec3 vSigmaY = normalize( dFdy( surf_pos.xyz ) );
		vec3 vN = surf_norm;
		vec3 R1 = cross( vSigmaY, vN );
		vec3 R2 = cross( vN, vSigmaX );
		float fDet = dot( vSigmaX, R1 ) * faceDirection;
		vec3 vGrad = sign( fDet ) * ( dHdxy.x * R1 + dHdxy.y * R2 );
		return normalize( abs( fDet ) * surf_norm - vGrad );
	}
#endif`,clipping_planes_fragment:`#if NUM_CLIPPING_PLANES > 0
	vec4 plane;
	#ifdef ALPHA_TO_COVERAGE
		float distanceToPlane, distanceGradient;
		float clipOpacity = 1.0;
		#pragma unroll_loop_start
		for ( int i = 0; i < UNION_CLIPPING_PLANES; i ++ ) {
			plane = clippingPlanes[ i ];
			distanceToPlane = - dot( vClipPosition, plane.xyz ) + plane.w;
			distanceGradient = fwidth( distanceToPlane ) / 2.0;
			clipOpacity *= smoothstep( - distanceGradient, distanceGradient, distanceToPlane );
			if ( clipOpacity == 0.0 ) discard;
		}
		#pragma unroll_loop_end
		#if UNION_CLIPPING_PLANES < NUM_CLIPPING_PLANES
			float unionClipOpacity = 1.0;
			#pragma unroll_loop_start
			for ( int i = UNION_CLIPPING_PLANES; i < NUM_CLIPPING_PLANES; i ++ ) {
				plane = clippingPlanes[ i ];
				distanceToPlane = - dot( vClipPosition, plane.xyz ) + plane.w;
				distanceGradient = fwidth( distanceToPlane ) / 2.0;
				unionClipOpacity *= 1.0 - smoothstep( - distanceGradient, distanceGradient, distanceToPlane );
			}
			#pragma unroll_loop_end
			clipOpacity *= 1.0 - unionClipOpacity;
		#endif
		diffuseColor.a *= clipOpacity;
		if ( diffuseColor.a == 0.0 ) discard;
	#else
		#pragma unroll_loop_start
		for ( int i = 0; i < UNION_CLIPPING_PLANES; i ++ ) {
			plane = clippingPlanes[ i ];
			if ( dot( vClipPosition, plane.xyz ) > plane.w ) discard;
		}
		#pragma unroll_loop_end
		#if UNION_CLIPPING_PLANES < NUM_CLIPPING_PLANES
			bool clipped = true;
			#pragma unroll_loop_start
			for ( int i = UNION_CLIPPING_PLANES; i < NUM_CLIPPING_PLANES; i ++ ) {
				plane = clippingPlanes[ i ];
				clipped = ( dot( vClipPosition, plane.xyz ) > plane.w ) && clipped;
			}
			#pragma unroll_loop_end
			if ( clipped ) discard;
		#endif
	#endif
#endif`,clipping_planes_pars_fragment:`#if NUM_CLIPPING_PLANES > 0
	varying vec3 vClipPosition;
	uniform vec4 clippingPlanes[ NUM_CLIPPING_PLANES ];
#endif`,clipping_planes_pars_vertex:`#if NUM_CLIPPING_PLANES > 0
	varying vec3 vClipPosition;
#endif`,clipping_planes_vertex:`#if NUM_CLIPPING_PLANES > 0
	vClipPosition = - mvPosition.xyz;
#endif`,color_fragment:`#if defined( USE_COLOR_ALPHA )
	diffuseColor *= vColor;
#elif defined( USE_COLOR )
	diffuseColor.rgb *= vColor;
#endif`,color_pars_fragment:`#if defined( USE_COLOR_ALPHA )
	varying vec4 vColor;
#elif defined( USE_COLOR )
	varying vec3 vColor;
#endif`,color_pars_vertex:`#if defined( USE_COLOR_ALPHA )
	varying vec4 vColor;
#elif defined( USE_COLOR ) || defined( USE_INSTANCING_COLOR ) || defined( USE_BATCHING_COLOR )
	varying vec3 vColor;
#endif`,color_vertex:`#if defined( USE_COLOR_ALPHA )
	vColor = vec4( 1.0 );
#elif defined( USE_COLOR ) || defined( USE_INSTANCING_COLOR ) || defined( USE_BATCHING_COLOR )
	vColor = vec3( 1.0 );
#endif
#ifdef USE_COLOR
	vColor *= color;
#endif
#ifdef USE_INSTANCING_COLOR
	vColor.xyz *= instanceColor.xyz;
#endif
#ifdef USE_BATCHING_COLOR
	vec3 batchingColor = getBatchingColor( getIndirectIndex( gl_DrawID ) );
	vColor.xyz *= batchingColor.xyz;
#endif`,common:`#define PI 3.141592653589793
#define PI2 6.283185307179586
#define PI_HALF 1.5707963267948966
#define RECIPROCAL_PI 0.3183098861837907
#define RECIPROCAL_PI2 0.15915494309189535
#define EPSILON 1e-6
#ifndef saturate
#define saturate( a ) clamp( a, 0.0, 1.0 )
#endif
#define whiteComplement( a ) ( 1.0 - saturate( a ) )
float pow2( const in float x ) { return x*x; }
vec3 pow2( const in vec3 x ) { return x*x; }
float pow3( const in float x ) { return x*x*x; }
float pow4( const in float x ) { float x2 = x*x; return x2*x2; }
float max3( const in vec3 v ) { return max( max( v.x, v.y ), v.z ); }
float average( const in vec3 v ) { return dot( v, vec3( 0.3333333 ) ); }
highp float rand( const in vec2 uv ) {
	const highp float a = 12.9898, b = 78.233, c = 43758.5453;
	highp float dt = dot( uv.xy, vec2( a,b ) ), sn = mod( dt, PI );
	return fract( sin( sn ) * c );
}
#ifdef HIGH_PRECISION
	float precisionSafeLength( vec3 v ) { return length( v ); }
#else
	float precisionSafeLength( vec3 v ) {
		float maxComponent = max3( abs( v ) );
		return length( v / maxComponent ) * maxComponent;
	}
#endif
struct IncidentLight {
	vec3 color;
	vec3 direction;
	bool visible;
};
struct ReflectedLight {
	vec3 directDiffuse;
	vec3 directSpecular;
	vec3 indirectDiffuse;
	vec3 indirectSpecular;
};
#ifdef USE_ALPHAHASH
	varying vec3 vPosition;
#endif
vec3 transformDirection( in vec3 dir, in mat4 matrix ) {
	return normalize( ( matrix * vec4( dir, 0.0 ) ).xyz );
}
vec3 inverseTransformDirection( in vec3 dir, in mat4 matrix ) {
	return normalize( ( vec4( dir, 0.0 ) * matrix ).xyz );
}
mat3 transposeMat3( const in mat3 m ) {
	mat3 tmp;
	tmp[ 0 ] = vec3( m[ 0 ].x, m[ 1 ].x, m[ 2 ].x );
	tmp[ 1 ] = vec3( m[ 0 ].y, m[ 1 ].y, m[ 2 ].y );
	tmp[ 2 ] = vec3( m[ 0 ].z, m[ 1 ].z, m[ 2 ].z );
	return tmp;
}
bool isPerspectiveMatrix( mat4 m ) {
	return m[ 2 ][ 3 ] == - 1.0;
}
vec2 equirectUv( in vec3 dir ) {
	float u = atan( dir.z, dir.x ) * RECIPROCAL_PI2 + 0.5;
	float v = asin( clamp( dir.y, - 1.0, 1.0 ) ) * RECIPROCAL_PI + 0.5;
	return vec2( u, v );
}
vec3 BRDF_Lambert( const in vec3 diffuseColor ) {
	return RECIPROCAL_PI * diffuseColor;
}
vec3 F_Schlick( const in vec3 f0, const in float f90, const in float dotVH ) {
	float fresnel = exp2( ( - 5.55473 * dotVH - 6.98316 ) * dotVH );
	return f0 * ( 1.0 - fresnel ) + ( f90 * fresnel );
}
float F_Schlick( const in float f0, const in float f90, const in float dotVH ) {
	float fresnel = exp2( ( - 5.55473 * dotVH - 6.98316 ) * dotVH );
	return f0 * ( 1.0 - fresnel ) + ( f90 * fresnel );
} // validated`,cube_uv_reflection_fragment:`#ifdef ENVMAP_TYPE_CUBE_UV
	#define cubeUV_minMipLevel 4.0
	#define cubeUV_minTileSize 16.0
	float getFace( vec3 direction ) {
		vec3 absDirection = abs( direction );
		float face = - 1.0;
		if ( absDirection.x > absDirection.z ) {
			if ( absDirection.x > absDirection.y )
				face = direction.x > 0.0 ? 0.0 : 3.0;
			else
				face = direction.y > 0.0 ? 1.0 : 4.0;
		} else {
			if ( absDirection.z > absDirection.y )
				face = direction.z > 0.0 ? 2.0 : 5.0;
			else
				face = direction.y > 0.0 ? 1.0 : 4.0;
		}
		return face;
	}
	vec2 getUV( vec3 direction, float face ) {
		vec2 uv;
		if ( face == 0.0 ) {
			uv = vec2( direction.z, direction.y ) / abs( direction.x );
		} else if ( face == 1.0 ) {
			uv = vec2( - direction.x, - direction.z ) / abs( direction.y );
		} else if ( face == 2.0 ) {
			uv = vec2( - direction.x, direction.y ) / abs( direction.z );
		} else if ( face == 3.0 ) {
			uv = vec2( - direction.z, direction.y ) / abs( direction.x );
		} else if ( face == 4.0 ) {
			uv = vec2( - direction.x, direction.z ) / abs( direction.y );
		} else {
			uv = vec2( direction.x, direction.y ) / abs( direction.z );
		}
		return 0.5 * ( uv + 1.0 );
	}
	vec3 bilinearCubeUV( sampler2D envMap, vec3 direction, float mipInt ) {
		float face = getFace( direction );
		float filterInt = max( cubeUV_minMipLevel - mipInt, 0.0 );
		mipInt = max( mipInt, cubeUV_minMipLevel );
		float faceSize = exp2( mipInt );
		highp vec2 uv = getUV( direction, face ) * ( faceSize - 2.0 ) + 1.0;
		if ( face > 2.0 ) {
			uv.y += faceSize;
			face -= 3.0;
		}
		uv.x += face * faceSize;
		uv.x += filterInt * 3.0 * cubeUV_minTileSize;
		uv.y += 4.0 * ( exp2( CUBEUV_MAX_MIP ) - faceSize );
		uv.x *= CUBEUV_TEXEL_WIDTH;
		uv.y *= CUBEUV_TEXEL_HEIGHT;
		#ifdef texture2DGradEXT
			return texture2DGradEXT( envMap, uv, vec2( 0.0 ), vec2( 0.0 ) ).rgb;
		#else
			return texture2D( envMap, uv ).rgb;
		#endif
	}
	#define cubeUV_r0 1.0
	#define cubeUV_m0 - 2.0
	#define cubeUV_r1 0.8
	#define cubeUV_m1 - 1.0
	#define cubeUV_r4 0.4
	#define cubeUV_m4 2.0
	#define cubeUV_r5 0.305
	#define cubeUV_m5 3.0
	#define cubeUV_r6 0.21
	#define cubeUV_m6 4.0
	float roughnessToMip( float roughness ) {
		float mip = 0.0;
		if ( roughness >= cubeUV_r1 ) {
			mip = ( cubeUV_r0 - roughness ) * ( cubeUV_m1 - cubeUV_m0 ) / ( cubeUV_r0 - cubeUV_r1 ) + cubeUV_m0;
		} else if ( roughness >= cubeUV_r4 ) {
			mip = ( cubeUV_r1 - roughness ) * ( cubeUV_m4 - cubeUV_m1 ) / ( cubeUV_r1 - cubeUV_r4 ) + cubeUV_m1;
		} else if ( roughness >= cubeUV_r5 ) {
			mip = ( cubeUV_r4 - roughness ) * ( cubeUV_m5 - cubeUV_m4 ) / ( cubeUV_r4 - cubeUV_r5 ) + cubeUV_m4;
		} else if ( roughness >= cubeUV_r6 ) {
			mip = ( cubeUV_r5 - roughness ) * ( cubeUV_m6 - cubeUV_m5 ) / ( cubeUV_r5 - cubeUV_r6 ) + cubeUV_m5;
		} else {
			mip = - 2.0 * log2( 1.16 * roughness );		}
		return mip;
	}
	vec4 textureCubeUV( sampler2D envMap, vec3 sampleDir, float roughness ) {
		float mip = clamp( roughnessToMip( roughness ), cubeUV_m0, CUBEUV_MAX_MIP );
		float mipF = fract( mip );
		float mipInt = floor( mip );
		vec3 color0 = bilinearCubeUV( envMap, sampleDir, mipInt );
		if ( mipF == 0.0 ) {
			return vec4( color0, 1.0 );
		} else {
			vec3 color1 = bilinearCubeUV( envMap, sampleDir, mipInt + 1.0 );
			return vec4( mix( color0, color1, mipF ), 1.0 );
		}
	}
#endif`,defaultnormal_vertex:`vec3 transformedNormal = objectNormal;
#ifdef USE_TANGENT
	vec3 transformedTangent = objectTangent;
#endif
#ifdef USE_BATCHING
	mat3 bm = mat3( batchingMatrix );
	transformedNormal /= vec3( dot( bm[ 0 ], bm[ 0 ] ), dot( bm[ 1 ], bm[ 1 ] ), dot( bm[ 2 ], bm[ 2 ] ) );
	transformedNormal = bm * transformedNormal;
	#ifdef USE_TANGENT
		transformedTangent = bm * transformedTangent;
	#endif
#endif
#ifdef USE_INSTANCING
	mat3 im = mat3( instanceMatrix );
	transformedNormal /= vec3( dot( im[ 0 ], im[ 0 ] ), dot( im[ 1 ], im[ 1 ] ), dot( im[ 2 ], im[ 2 ] ) );
	transformedNormal = im * transformedNormal;
	#ifdef USE_TANGENT
		transformedTangent = im * transformedTangent;
	#endif
#endif
transformedNormal = normalMatrix * transformedNormal;
#ifdef FLIP_SIDED
	transformedNormal = - transformedNormal;
#endif
#ifdef USE_TANGENT
	transformedTangent = ( modelViewMatrix * vec4( transformedTangent, 0.0 ) ).xyz;
	#ifdef FLIP_SIDED
		transformedTangent = - transformedTangent;
	#endif
#endif`,displacementmap_pars_vertex:`#ifdef USE_DISPLACEMENTMAP
	uniform sampler2D displacementMap;
	uniform float displacementScale;
	uniform float displacementBias;
#endif`,displacementmap_vertex:`#ifdef USE_DISPLACEMENTMAP
	transformed += normalize( objectNormal ) * ( texture2D( displacementMap, vDisplacementMapUv ).x * displacementScale + displacementBias );
#endif`,emissivemap_fragment:`#ifdef USE_EMISSIVEMAP
	vec4 emissiveColor = texture2D( emissiveMap, vEmissiveMapUv );
	#ifdef DECODE_VIDEO_TEXTURE_EMISSIVE
		emissiveColor = sRGBTransferEOTF( emissiveColor );
	#endif
	totalEmissiveRadiance *= emissiveColor.rgb;
#endif`,emissivemap_pars_fragment:`#ifdef USE_EMISSIVEMAP
	uniform sampler2D emissiveMap;
#endif`,colorspace_fragment:"gl_FragColor = linearToOutputTexel( gl_FragColor );",colorspace_pars_fragment:`vec4 LinearTransferOETF( in vec4 value ) {
	return value;
}
vec4 sRGBTransferEOTF( in vec4 value ) {
	return vec4( mix( pow( value.rgb * 0.9478672986 + vec3( 0.0521327014 ), vec3( 2.4 ) ), value.rgb * 0.0773993808, vec3( lessThanEqual( value.rgb, vec3( 0.04045 ) ) ) ), value.a );
}
vec4 sRGBTransferOETF( in vec4 value ) {
	return vec4( mix( pow( value.rgb, vec3( 0.41666 ) ) * 1.055 - vec3( 0.055 ), value.rgb * 12.92, vec3( lessThanEqual( value.rgb, vec3( 0.0031308 ) ) ) ), value.a );
}`,envmap_fragment:`#ifdef USE_ENVMAP
	#ifdef ENV_WORLDPOS
		vec3 cameraToFrag;
		if ( isOrthographic ) {
			cameraToFrag = normalize( vec3( - viewMatrix[ 0 ][ 2 ], - viewMatrix[ 1 ][ 2 ], - viewMatrix[ 2 ][ 2 ] ) );
		} else {
			cameraToFrag = normalize( vWorldPosition - cameraPosition );
		}
		vec3 worldNormal = inverseTransformDirection( normal, viewMatrix );
		#ifdef ENVMAP_MODE_REFLECTION
			vec3 reflectVec = reflect( cameraToFrag, worldNormal );
		#else
			vec3 reflectVec = refract( cameraToFrag, worldNormal, refractionRatio );
		#endif
	#else
		vec3 reflectVec = vReflect;
	#endif
	#ifdef ENVMAP_TYPE_CUBE
		vec4 envColor = textureCube( envMap, envMapRotation * vec3( flipEnvMap * reflectVec.x, reflectVec.yz ) );
	#else
		vec4 envColor = vec4( 0.0 );
	#endif
	#ifdef ENVMAP_BLENDING_MULTIPLY
		outgoingLight = mix( outgoingLight, outgoingLight * envColor.xyz, specularStrength * reflectivity );
	#elif defined( ENVMAP_BLENDING_MIX )
		outgoingLight = mix( outgoingLight, envColor.xyz, specularStrength * reflectivity );
	#elif defined( ENVMAP_BLENDING_ADD )
		outgoingLight += envColor.xyz * specularStrength * reflectivity;
	#endif
#endif`,envmap_common_pars_fragment:`#ifdef USE_ENVMAP
	uniform float envMapIntensity;
	uniform float flipEnvMap;
	uniform mat3 envMapRotation;
	#ifdef ENVMAP_TYPE_CUBE
		uniform samplerCube envMap;
	#else
		uniform sampler2D envMap;
	#endif
	
#endif`,envmap_pars_fragment:`#ifdef USE_ENVMAP
	uniform float reflectivity;
	#if defined( USE_BUMPMAP ) || defined( USE_NORMALMAP ) || defined( PHONG ) || defined( LAMBERT )
		#define ENV_WORLDPOS
	#endif
	#ifdef ENV_WORLDPOS
		varying vec3 vWorldPosition;
		uniform float refractionRatio;
	#else
		varying vec3 vReflect;
	#endif
#endif`,envmap_pars_vertex:`#ifdef USE_ENVMAP
	#if defined( USE_BUMPMAP ) || defined( USE_NORMALMAP ) || defined( PHONG ) || defined( LAMBERT )
		#define ENV_WORLDPOS
	#endif
	#ifdef ENV_WORLDPOS
		
		varying vec3 vWorldPosition;
	#else
		varying vec3 vReflect;
		uniform float refractionRatio;
	#endif
#endif`,envmap_physical_pars_fragment:`#ifdef USE_ENVMAP
	vec3 getIBLIrradiance( const in vec3 normal ) {
		#ifdef ENVMAP_TYPE_CUBE_UV
			vec3 worldNormal = inverseTransformDirection( normal, viewMatrix );
			vec4 envMapColor = textureCubeUV( envMap, envMapRotation * worldNormal, 1.0 );
			return PI * envMapColor.rgb * envMapIntensity;
		#else
			return vec3( 0.0 );
		#endif
	}
	vec3 getIBLRadiance( const in vec3 viewDir, const in vec3 normal, const in float roughness ) {
		#ifdef ENVMAP_TYPE_CUBE_UV
			vec3 reflectVec = reflect( - viewDir, normal );
			reflectVec = normalize( mix( reflectVec, normal, roughness * roughness) );
			reflectVec = inverseTransformDirection( reflectVec, viewMatrix );
			vec4 envMapColor = textureCubeUV( envMap, envMapRotation * reflectVec, roughness );
			return envMapColor.rgb * envMapIntensity;
		#else
			return vec3( 0.0 );
		#endif
	}
	#ifdef USE_ANISOTROPY
		vec3 getIBLAnisotropyRadiance( const in vec3 viewDir, const in vec3 normal, const in float roughness, const in vec3 bitangent, const in float anisotropy ) {
			#ifdef ENVMAP_TYPE_CUBE_UV
				vec3 bentNormal = cross( bitangent, viewDir );
				bentNormal = normalize( cross( bentNormal, bitangent ) );
				bentNormal = normalize( mix( bentNormal, normal, pow2( pow2( 1.0 - anisotropy * ( 1.0 - roughness ) ) ) ) );
				return getIBLRadiance( viewDir, bentNormal, roughness );
			#else
				return vec3( 0.0 );
			#endif
		}
	#endif
#endif`,envmap_vertex:`#ifdef USE_ENVMAP
	#ifdef ENV_WORLDPOS
		vWorldPosition = worldPosition.xyz;
	#else
		vec3 cameraToVertex;
		if ( isOrthographic ) {
			cameraToVertex = normalize( vec3( - viewMatrix[ 0 ][ 2 ], - viewMatrix[ 1 ][ 2 ], - viewMatrix[ 2 ][ 2 ] ) );
		} else {
			cameraToVertex = normalize( worldPosition.xyz - cameraPosition );
		}
		vec3 worldNormal = inverseTransformDirection( transformedNormal, viewMatrix );
		#ifdef ENVMAP_MODE_REFLECTION
			vReflect = reflect( cameraToVertex, worldNormal );
		#else
			vReflect = refract( cameraToVertex, worldNormal, refractionRatio );
		#endif
	#endif
#endif`,fog_vertex:`#ifdef USE_FOG
	vFogDepth = - mvPosition.z;
#endif`,fog_pars_vertex:`#ifdef USE_FOG
	varying float vFogDepth;
#endif`,fog_fragment:`#ifdef USE_FOG
	#ifdef FOG_EXP2
		float fogFactor = 1.0 - exp( - fogDensity * fogDensity * vFogDepth * vFogDepth );
	#else
		float fogFactor = smoothstep( fogNear, fogFar, vFogDepth );
	#endif
	gl_FragColor.rgb = mix( gl_FragColor.rgb, fogColor, fogFactor );
#endif`,fog_pars_fragment:`#ifdef USE_FOG
	uniform vec3 fogColor;
	varying float vFogDepth;
	#ifdef FOG_EXP2
		uniform float fogDensity;
	#else
		uniform float fogNear;
		uniform float fogFar;
	#endif
#endif`,gradientmap_pars_fragment:`#ifdef USE_GRADIENTMAP
	uniform sampler2D gradientMap;
#endif
vec3 getGradientIrradiance( vec3 normal, vec3 lightDirection ) {
	float dotNL = dot( normal, lightDirection );
	vec2 coord = vec2( dotNL * 0.5 + 0.5, 0.0 );
	#ifdef USE_GRADIENTMAP
		return vec3( texture2D( gradientMap, coord ).r );
	#else
		vec2 fw = fwidth( coord ) * 0.5;
		return mix( vec3( 0.7 ), vec3( 1.0 ), smoothstep( 0.7 - fw.x, 0.7 + fw.x, coord.x ) );
	#endif
}`,lightmap_pars_fragment:`#ifdef USE_LIGHTMAP
	uniform sampler2D lightMap;
	uniform float lightMapIntensity;
#endif`,lights_lambert_fragment:`LambertMaterial material;
material.diffuseColor = diffuseColor.rgb;
material.specularStrength = specularStrength;`,lights_lambert_pars_fragment:`varying vec3 vViewPosition;
struct LambertMaterial {
	vec3 diffuseColor;
	float specularStrength;
};
void RE_Direct_Lambert( const in IncidentLight directLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in LambertMaterial material, inout ReflectedLight reflectedLight ) {
	float dotNL = saturate( dot( geometryNormal, directLight.direction ) );
	vec3 irradiance = dotNL * directLight.color;
	reflectedLight.directDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
void RE_IndirectDiffuse_Lambert( const in vec3 irradiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in LambertMaterial material, inout ReflectedLight reflectedLight ) {
	reflectedLight.indirectDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
#define RE_Direct				RE_Direct_Lambert
#define RE_IndirectDiffuse		RE_IndirectDiffuse_Lambert`,lights_pars_begin:`uniform bool receiveShadow;
uniform vec3 ambientLightColor;
#if defined( USE_LIGHT_PROBES )
	uniform vec3 lightProbe[ 9 ];
#endif
vec3 shGetIrradianceAt( in vec3 normal, in vec3 shCoefficients[ 9 ] ) {
	float x = normal.x, y = normal.y, z = normal.z;
	vec3 result = shCoefficients[ 0 ] * 0.886227;
	result += shCoefficients[ 1 ] * 2.0 * 0.511664 * y;
	result += shCoefficients[ 2 ] * 2.0 * 0.511664 * z;
	result += shCoefficients[ 3 ] * 2.0 * 0.511664 * x;
	result += shCoefficients[ 4 ] * 2.0 * 0.429043 * x * y;
	result += shCoefficients[ 5 ] * 2.0 * 0.429043 * y * z;
	result += shCoefficients[ 6 ] * ( 0.743125 * z * z - 0.247708 );
	result += shCoefficients[ 7 ] * 2.0 * 0.429043 * x * z;
	result += shCoefficients[ 8 ] * 0.429043 * ( x * x - y * y );
	return result;
}
vec3 getLightProbeIrradiance( const in vec3 lightProbe[ 9 ], const in vec3 normal ) {
	vec3 worldNormal = inverseTransformDirection( normal, viewMatrix );
	vec3 irradiance = shGetIrradianceAt( worldNormal, lightProbe );
	return irradiance;
}
vec3 getAmbientLightIrradiance( const in vec3 ambientLightColor ) {
	vec3 irradiance = ambientLightColor;
	return irradiance;
}
float getDistanceAttenuation( const in float lightDistance, const in float cutoffDistance, const in float decayExponent ) {
	float distanceFalloff = 1.0 / max( pow( lightDistance, decayExponent ), 0.01 );
	if ( cutoffDistance > 0.0 ) {
		distanceFalloff *= pow2( saturate( 1.0 - pow4( lightDistance / cutoffDistance ) ) );
	}
	return distanceFalloff;
}
float getSpotAttenuation( const in float coneCosine, const in float penumbraCosine, const in float angleCosine ) {
	return smoothstep( coneCosine, penumbraCosine, angleCosine );
}
#if NUM_DIR_LIGHTS > 0
	struct DirectionalLight {
		vec3 direction;
		vec3 color;
	};
	uniform DirectionalLight directionalLights[ NUM_DIR_LIGHTS ];
	void getDirectionalLightInfo( const in DirectionalLight directionalLight, out IncidentLight light ) {
		light.color = directionalLight.color;
		light.direction = directionalLight.direction;
		light.visible = true;
	}
#endif
#if NUM_POINT_LIGHTS > 0
	struct PointLight {
		vec3 position;
		vec3 color;
		float distance;
		float decay;
	};
	uniform PointLight pointLights[ NUM_POINT_LIGHTS ];
	void getPointLightInfo( const in PointLight pointLight, const in vec3 geometryPosition, out IncidentLight light ) {
		vec3 lVector = pointLight.position - geometryPosition;
		light.direction = normalize( lVector );
		float lightDistance = length( lVector );
		light.color = pointLight.color;
		light.color *= getDistanceAttenuation( lightDistance, pointLight.distance, pointLight.decay );
		light.visible = ( light.color != vec3( 0.0 ) );
	}
#endif
#if NUM_SPOT_LIGHTS > 0
	struct SpotLight {
		vec3 position;
		vec3 direction;
		vec3 color;
		float distance;
		float decay;
		float coneCos;
		float penumbraCos;
	};
	uniform SpotLight spotLights[ NUM_SPOT_LIGHTS ];
	void getSpotLightInfo( const in SpotLight spotLight, const in vec3 geometryPosition, out IncidentLight light ) {
		vec3 lVector = spotLight.position - geometryPosition;
		light.direction = normalize( lVector );
		float angleCos = dot( light.direction, spotLight.direction );
		float spotAttenuation = getSpotAttenuation( spotLight.coneCos, spotLight.penumbraCos, angleCos );
		if ( spotAttenuation > 0.0 ) {
			float lightDistance = length( lVector );
			light.color = spotLight.color * spotAttenuation;
			light.color *= getDistanceAttenuation( lightDistance, spotLight.distance, spotLight.decay );
			light.visible = ( light.color != vec3( 0.0 ) );
		} else {
			light.color = vec3( 0.0 );
			light.visible = false;
		}
	}
#endif
#if NUM_RECT_AREA_LIGHTS > 0
	struct RectAreaLight {
		vec3 color;
		vec3 position;
		vec3 halfWidth;
		vec3 halfHeight;
	};
	uniform sampler2D ltc_1;	uniform sampler2D ltc_2;
	uniform RectAreaLight rectAreaLights[ NUM_RECT_AREA_LIGHTS ];
#endif
#if NUM_HEMI_LIGHTS > 0
	struct HemisphereLight {
		vec3 direction;
		vec3 skyColor;
		vec3 groundColor;
	};
	uniform HemisphereLight hemisphereLights[ NUM_HEMI_LIGHTS ];
	vec3 getHemisphereLightIrradiance( const in HemisphereLight hemiLight, const in vec3 normal ) {
		float dotNL = dot( normal, hemiLight.direction );
		float hemiDiffuseWeight = 0.5 * dotNL + 0.5;
		vec3 irradiance = mix( hemiLight.groundColor, hemiLight.skyColor, hemiDiffuseWeight );
		return irradiance;
	}
#endif`,lights_toon_fragment:`ToonMaterial material;
material.diffuseColor = diffuseColor.rgb;`,lights_toon_pars_fragment:`varying vec3 vViewPosition;
struct ToonMaterial {
	vec3 diffuseColor;
};
void RE_Direct_Toon( const in IncidentLight directLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in ToonMaterial material, inout ReflectedLight reflectedLight ) {
	vec3 irradiance = getGradientIrradiance( geometryNormal, directLight.direction ) * directLight.color;
	reflectedLight.directDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
void RE_IndirectDiffuse_Toon( const in vec3 irradiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in ToonMaterial material, inout ReflectedLight reflectedLight ) {
	reflectedLight.indirectDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
#define RE_Direct				RE_Direct_Toon
#define RE_IndirectDiffuse		RE_IndirectDiffuse_Toon`,lights_phong_fragment:`BlinnPhongMaterial material;
material.diffuseColor = diffuseColor.rgb;
material.specularColor = specular;
material.specularShininess = shininess;
material.specularStrength = specularStrength;`,lights_phong_pars_fragment:`varying vec3 vViewPosition;
struct BlinnPhongMaterial {
	vec3 diffuseColor;
	vec3 specularColor;
	float specularShininess;
	float specularStrength;
};
void RE_Direct_BlinnPhong( const in IncidentLight directLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in BlinnPhongMaterial material, inout ReflectedLight reflectedLight ) {
	float dotNL = saturate( dot( geometryNormal, directLight.direction ) );
	vec3 irradiance = dotNL * directLight.color;
	reflectedLight.directDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
	reflectedLight.directSpecular += irradiance * BRDF_BlinnPhong( directLight.direction, geometryViewDir, geometryNormal, material.specularColor, material.specularShininess ) * material.specularStrength;
}
void RE_IndirectDiffuse_BlinnPhong( const in vec3 irradiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in BlinnPhongMaterial material, inout ReflectedLight reflectedLight ) {
	reflectedLight.indirectDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
#define RE_Direct				RE_Direct_BlinnPhong
#define RE_IndirectDiffuse		RE_IndirectDiffuse_BlinnPhong`,lights_physical_fragment:`PhysicalMaterial material;
material.diffuseColor = diffuseColor.rgb * ( 1.0 - metalnessFactor );
vec3 dxy = max( abs( dFdx( nonPerturbedNormal ) ), abs( dFdy( nonPerturbedNormal ) ) );
float geometryRoughness = max( max( dxy.x, dxy.y ), dxy.z );
material.roughness = max( roughnessFactor, 0.0525 );material.roughness += geometryRoughness;
material.roughness = min( material.roughness, 1.0 );
#ifdef IOR
	material.ior = ior;
	#ifdef USE_SPECULAR
		float specularIntensityFactor = specularIntensity;
		vec3 specularColorFactor = specularColor;
		#ifdef USE_SPECULAR_COLORMAP
			specularColorFactor *= texture2D( specularColorMap, vSpecularColorMapUv ).rgb;
		#endif
		#ifdef USE_SPECULAR_INTENSITYMAP
			specularIntensityFactor *= texture2D( specularIntensityMap, vSpecularIntensityMapUv ).a;
		#endif
		material.specularF90 = mix( specularIntensityFactor, 1.0, metalnessFactor );
	#else
		float specularIntensityFactor = 1.0;
		vec3 specularColorFactor = vec3( 1.0 );
		material.specularF90 = 1.0;
	#endif
	material.specularColor = mix( min( pow2( ( material.ior - 1.0 ) / ( material.ior + 1.0 ) ) * specularColorFactor, vec3( 1.0 ) ) * specularIntensityFactor, diffuseColor.rgb, metalnessFactor );
#else
	material.specularColor = mix( vec3( 0.04 ), diffuseColor.rgb, metalnessFactor );
	material.specularF90 = 1.0;
#endif
#ifdef USE_CLEARCOAT
	material.clearcoat = clearcoat;
	material.clearcoatRoughness = clearcoatRoughness;
	material.clearcoatF0 = vec3( 0.04 );
	material.clearcoatF90 = 1.0;
	#ifdef USE_CLEARCOATMAP
		material.clearcoat *= texture2D( clearcoatMap, vClearcoatMapUv ).x;
	#endif
	#ifdef USE_CLEARCOAT_ROUGHNESSMAP
		material.clearcoatRoughness *= texture2D( clearcoatRoughnessMap, vClearcoatRoughnessMapUv ).y;
	#endif
	material.clearcoat = saturate( material.clearcoat );	material.clearcoatRoughness = max( material.clearcoatRoughness, 0.0525 );
	material.clearcoatRoughness += geometryRoughness;
	material.clearcoatRoughness = min( material.clearcoatRoughness, 1.0 );
#endif
#ifdef USE_DISPERSION
	material.dispersion = dispersion;
#endif
#ifdef USE_IRIDESCENCE
	material.iridescence = iridescence;
	material.iridescenceIOR = iridescenceIOR;
	#ifdef USE_IRIDESCENCEMAP
		material.iridescence *= texture2D( iridescenceMap, vIridescenceMapUv ).r;
	#endif
	#ifdef USE_IRIDESCENCE_THICKNESSMAP
		material.iridescenceThickness = (iridescenceThicknessMaximum - iridescenceThicknessMinimum) * texture2D( iridescenceThicknessMap, vIridescenceThicknessMapUv ).g + iridescenceThicknessMinimum;
	#else
		material.iridescenceThickness = iridescenceThicknessMaximum;
	#endif
#endif
#ifdef USE_SHEEN
	material.sheenColor = sheenColor;
	#ifdef USE_SHEEN_COLORMAP
		material.sheenColor *= texture2D( sheenColorMap, vSheenColorMapUv ).rgb;
	#endif
	material.sheenRoughness = clamp( sheenRoughness, 0.07, 1.0 );
	#ifdef USE_SHEEN_ROUGHNESSMAP
		material.sheenRoughness *= texture2D( sheenRoughnessMap, vSheenRoughnessMapUv ).a;
	#endif
#endif
#ifdef USE_ANISOTROPY
	#ifdef USE_ANISOTROPYMAP
		mat2 anisotropyMat = mat2( anisotropyVector.x, anisotropyVector.y, - anisotropyVector.y, anisotropyVector.x );
		vec3 anisotropyPolar = texture2D( anisotropyMap, vAnisotropyMapUv ).rgb;
		vec2 anisotropyV = anisotropyMat * normalize( 2.0 * anisotropyPolar.rg - vec2( 1.0 ) ) * anisotropyPolar.b;
	#else
		vec2 anisotropyV = anisotropyVector;
	#endif
	material.anisotropy = length( anisotropyV );
	if( material.anisotropy == 0.0 ) {
		anisotropyV = vec2( 1.0, 0.0 );
	} else {
		anisotropyV /= material.anisotropy;
		material.anisotropy = saturate( material.anisotropy );
	}
	material.alphaT = mix( pow2( material.roughness ), 1.0, pow2( material.anisotropy ) );
	material.anisotropyT = tbn[ 0 ] * anisotropyV.x + tbn[ 1 ] * anisotropyV.y;
	material.anisotropyB = tbn[ 1 ] * anisotropyV.x - tbn[ 0 ] * anisotropyV.y;
#endif`,lights_physical_pars_fragment:`struct PhysicalMaterial {
	vec3 diffuseColor;
	float roughness;
	vec3 specularColor;
	float specularF90;
	float dispersion;
	#ifdef USE_CLEARCOAT
		float clearcoat;
		float clearcoatRoughness;
		vec3 clearcoatF0;
		float clearcoatF90;
	#endif
	#ifdef USE_IRIDESCENCE
		float iridescence;
		float iridescenceIOR;
		float iridescenceThickness;
		vec3 iridescenceFresnel;
		vec3 iridescenceF0;
	#endif
	#ifdef USE_SHEEN
		vec3 sheenColor;
		float sheenRoughness;
	#endif
	#ifdef IOR
		float ior;
	#endif
	#ifdef USE_TRANSMISSION
		float transmission;
		float transmissionAlpha;
		float thickness;
		float attenuationDistance;
		vec3 attenuationColor;
	#endif
	#ifdef USE_ANISOTROPY
		float anisotropy;
		float alphaT;
		vec3 anisotropyT;
		vec3 anisotropyB;
	#endif
};
vec3 clearcoatSpecularDirect = vec3( 0.0 );
vec3 clearcoatSpecularIndirect = vec3( 0.0 );
vec3 sheenSpecularDirect = vec3( 0.0 );
vec3 sheenSpecularIndirect = vec3(0.0 );
vec3 Schlick_to_F0( const in vec3 f, const in float f90, const in float dotVH ) {
    float x = clamp( 1.0 - dotVH, 0.0, 1.0 );
    float x2 = x * x;
    float x5 = clamp( x * x2 * x2, 0.0, 0.9999 );
    return ( f - vec3( f90 ) * x5 ) / ( 1.0 - x5 );
}
float V_GGX_SmithCorrelated( const in float alpha, const in float dotNL, const in float dotNV ) {
	float a2 = pow2( alpha );
	float gv = dotNL * sqrt( a2 + ( 1.0 - a2 ) * pow2( dotNV ) );
	float gl = dotNV * sqrt( a2 + ( 1.0 - a2 ) * pow2( dotNL ) );
	return 0.5 / max( gv + gl, EPSILON );
}
float D_GGX( const in float alpha, const in float dotNH ) {
	float a2 = pow2( alpha );
	float denom = pow2( dotNH ) * ( a2 - 1.0 ) + 1.0;
	return RECIPROCAL_PI * a2 / pow2( denom );
}
#ifdef USE_ANISOTROPY
	float V_GGX_SmithCorrelated_Anisotropic( const in float alphaT, const in float alphaB, const in float dotTV, const in float dotBV, const in float dotTL, const in float dotBL, const in float dotNV, const in float dotNL ) {
		float gv = dotNL * length( vec3( alphaT * dotTV, alphaB * dotBV, dotNV ) );
		float gl = dotNV * length( vec3( alphaT * dotTL, alphaB * dotBL, dotNL ) );
		float v = 0.5 / ( gv + gl );
		return saturate(v);
	}
	float D_GGX_Anisotropic( const in float alphaT, const in float alphaB, const in float dotNH, const in float dotTH, const in float dotBH ) {
		float a2 = alphaT * alphaB;
		highp vec3 v = vec3( alphaB * dotTH, alphaT * dotBH, a2 * dotNH );
		highp float v2 = dot( v, v );
		float w2 = a2 / v2;
		return RECIPROCAL_PI * a2 * pow2 ( w2 );
	}
#endif
#ifdef USE_CLEARCOAT
	vec3 BRDF_GGX_Clearcoat( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, const in PhysicalMaterial material) {
		vec3 f0 = material.clearcoatF0;
		float f90 = material.clearcoatF90;
		float roughness = material.clearcoatRoughness;
		float alpha = pow2( roughness );
		vec3 halfDir = normalize( lightDir + viewDir );
		float dotNL = saturate( dot( normal, lightDir ) );
		float dotNV = saturate( dot( normal, viewDir ) );
		float dotNH = saturate( dot( normal, halfDir ) );
		float dotVH = saturate( dot( viewDir, halfDir ) );
		vec3 F = F_Schlick( f0, f90, dotVH );
		float V = V_GGX_SmithCorrelated( alpha, dotNL, dotNV );
		float D = D_GGX( alpha, dotNH );
		return F * ( V * D );
	}
#endif
vec3 BRDF_GGX( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, const in PhysicalMaterial material ) {
	vec3 f0 = material.specularColor;
	float f90 = material.specularF90;
	float roughness = material.roughness;
	float alpha = pow2( roughness );
	vec3 halfDir = normalize( lightDir + viewDir );
	float dotNL = saturate( dot( normal, lightDir ) );
	float dotNV = saturate( dot( normal, viewDir ) );
	float dotNH = saturate( dot( normal, halfDir ) );
	float dotVH = saturate( dot( viewDir, halfDir ) );
	vec3 F = F_Schlick( f0, f90, dotVH );
	#ifdef USE_IRIDESCENCE
		F = mix( F, material.iridescenceFresnel, material.iridescence );
	#endif
	#ifdef USE_ANISOTROPY
		float dotTL = dot( material.anisotropyT, lightDir );
		float dotTV = dot( material.anisotropyT, viewDir );
		float dotTH = dot( material.anisotropyT, halfDir );
		float dotBL = dot( material.anisotropyB, lightDir );
		float dotBV = dot( material.anisotropyB, viewDir );
		float dotBH = dot( material.anisotropyB, halfDir );
		float V = V_GGX_SmithCorrelated_Anisotropic( material.alphaT, alpha, dotTV, dotBV, dotTL, dotBL, dotNV, dotNL );
		float D = D_GGX_Anisotropic( material.alphaT, alpha, dotNH, dotTH, dotBH );
	#else
		float V = V_GGX_SmithCorrelated( alpha, dotNL, dotNV );
		float D = D_GGX( alpha, dotNH );
	#endif
	return F * ( V * D );
}
vec2 LTC_Uv( const in vec3 N, const in vec3 V, const in float roughness ) {
	const float LUT_SIZE = 64.0;
	const float LUT_SCALE = ( LUT_SIZE - 1.0 ) / LUT_SIZE;
	const float LUT_BIAS = 0.5 / LUT_SIZE;
	float dotNV = saturate( dot( N, V ) );
	vec2 uv = vec2( roughness, sqrt( 1.0 - dotNV ) );
	uv = uv * LUT_SCALE + LUT_BIAS;
	return uv;
}
float LTC_ClippedSphereFormFactor( const in vec3 f ) {
	float l = length( f );
	return max( ( l * l + f.z ) / ( l + 1.0 ), 0.0 );
}
vec3 LTC_EdgeVectorFormFactor( const in vec3 v1, const in vec3 v2 ) {
	float x = dot( v1, v2 );
	float y = abs( x );
	float a = 0.8543985 + ( 0.4965155 + 0.0145206 * y ) * y;
	float b = 3.4175940 + ( 4.1616724 + y ) * y;
	float v = a / b;
	float theta_sintheta = ( x > 0.0 ) ? v : 0.5 * inversesqrt( max( 1.0 - x * x, 1e-7 ) ) - v;
	return cross( v1, v2 ) * theta_sintheta;
}
vec3 LTC_Evaluate( const in vec3 N, const in vec3 V, const in vec3 P, const in mat3 mInv, const in vec3 rectCoords[ 4 ] ) {
	vec3 v1 = rectCoords[ 1 ] - rectCoords[ 0 ];
	vec3 v2 = rectCoords[ 3 ] - rectCoords[ 0 ];
	vec3 lightNormal = cross( v1, v2 );
	if( dot( lightNormal, P - rectCoords[ 0 ] ) < 0.0 ) return vec3( 0.0 );
	vec3 T1, T2;
	T1 = normalize( V - N * dot( V, N ) );
	T2 = - cross( N, T1 );
	mat3 mat = mInv * transposeMat3( mat3( T1, T2, N ) );
	vec3 coords[ 4 ];
	coords[ 0 ] = mat * ( rectCoords[ 0 ] - P );
	coords[ 1 ] = mat * ( rectCoords[ 1 ] - P );
	coords[ 2 ] = mat * ( rectCoords[ 2 ] - P );
	coords[ 3 ] = mat * ( rectCoords[ 3 ] - P );
	coords[ 0 ] = normalize( coords[ 0 ] );
	coords[ 1 ] = normalize( coords[ 1 ] );
	coords[ 2 ] = normalize( coords[ 2 ] );
	coords[ 3 ] = normalize( coords[ 3 ] );
	vec3 vectorFormFactor = vec3( 0.0 );
	vectorFormFactor += LTC_EdgeVectorFormFactor( coords[ 0 ], coords[ 1 ] );
	vectorFormFactor += LTC_EdgeVectorFormFactor( coords[ 1 ], coords[ 2 ] );
	vectorFormFactor += LTC_EdgeVectorFormFactor( coords[ 2 ], coords[ 3 ] );
	vectorFormFactor += LTC_EdgeVectorFormFactor( coords[ 3 ], coords[ 0 ] );
	float result = LTC_ClippedSphereFormFactor( vectorFormFactor );
	return vec3( result );
}
#if defined( USE_SHEEN )
float D_Charlie( float roughness, float dotNH ) {
	float alpha = pow2( roughness );
	float invAlpha = 1.0 / alpha;
	float cos2h = dotNH * dotNH;
	float sin2h = max( 1.0 - cos2h, 0.0078125 );
	return ( 2.0 + invAlpha ) * pow( sin2h, invAlpha * 0.5 ) / ( 2.0 * PI );
}
float V_Neubelt( float dotNV, float dotNL ) {
	return saturate( 1.0 / ( 4.0 * ( dotNL + dotNV - dotNL * dotNV ) ) );
}
vec3 BRDF_Sheen( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, vec3 sheenColor, const in float sheenRoughness ) {
	vec3 halfDir = normalize( lightDir + viewDir );
	float dotNL = saturate( dot( normal, lightDir ) );
	float dotNV = saturate( dot( normal, viewDir ) );
	float dotNH = saturate( dot( normal, halfDir ) );
	float D = D_Charlie( sheenRoughness, dotNH );
	float V = V_Neubelt( dotNV, dotNL );
	return sheenColor * ( D * V );
}
#endif
float IBLSheenBRDF( const in vec3 normal, const in vec3 viewDir, const in float roughness ) {
	float dotNV = saturate( dot( normal, viewDir ) );
	float r2 = roughness * roughness;
	float a = roughness < 0.25 ? -339.2 * r2 + 161.4 * roughness - 25.9 : -8.48 * r2 + 14.3 * roughness - 9.95;
	float b = roughness < 0.25 ? 44.0 * r2 - 23.7 * roughness + 3.26 : 1.97 * r2 - 3.27 * roughness + 0.72;
	float DG = exp( a * dotNV + b ) + ( roughness < 0.25 ? 0.0 : 0.1 * ( roughness - 0.25 ) );
	return saturate( DG * RECIPROCAL_PI );
}
vec2 DFGApprox( const in vec3 normal, const in vec3 viewDir, const in float roughness ) {
	float dotNV = saturate( dot( normal, viewDir ) );
	const vec4 c0 = vec4( - 1, - 0.0275, - 0.572, 0.022 );
	const vec4 c1 = vec4( 1, 0.0425, 1.04, - 0.04 );
	vec4 r = roughness * c0 + c1;
	float a004 = min( r.x * r.x, exp2( - 9.28 * dotNV ) ) * r.x + r.y;
	vec2 fab = vec2( - 1.04, 1.04 ) * a004 + r.zw;
	return fab;
}
vec3 EnvironmentBRDF( const in vec3 normal, const in vec3 viewDir, const in vec3 specularColor, const in float specularF90, const in float roughness ) {
	vec2 fab = DFGApprox( normal, viewDir, roughness );
	return specularColor * fab.x + specularF90 * fab.y;
}
#ifdef USE_IRIDESCENCE
void computeMultiscatteringIridescence( const in vec3 normal, const in vec3 viewDir, const in vec3 specularColor, const in float specularF90, const in float iridescence, const in vec3 iridescenceF0, const in float roughness, inout vec3 singleScatter, inout vec3 multiScatter ) {
#else
void computeMultiscattering( const in vec3 normal, const in vec3 viewDir, const in vec3 specularColor, const in float specularF90, const in float roughness, inout vec3 singleScatter, inout vec3 multiScatter ) {
#endif
	vec2 fab = DFGApprox( normal, viewDir, roughness );
	#ifdef USE_IRIDESCENCE
		vec3 Fr = mix( specularColor, iridescenceF0, iridescence );
	#else
		vec3 Fr = specularColor;
	#endif
	vec3 FssEss = Fr * fab.x + specularF90 * fab.y;
	float Ess = fab.x + fab.y;
	float Ems = 1.0 - Ess;
	vec3 Favg = Fr + ( 1.0 - Fr ) * 0.047619;	vec3 Fms = FssEss * Favg / ( 1.0 - Ems * Favg );
	singleScatter += FssEss;
	multiScatter += Fms * Ems;
}
#if NUM_RECT_AREA_LIGHTS > 0
	void RE_Direct_RectArea_Physical( const in RectAreaLight rectAreaLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in PhysicalMaterial material, inout ReflectedLight reflectedLight ) {
		vec3 normal = geometryNormal;
		vec3 viewDir = geometryViewDir;
		vec3 position = geometryPosition;
		vec3 lightPos = rectAreaLight.position;
		vec3 halfWidth = rectAreaLight.halfWidth;
		vec3 halfHeight = rectAreaLight.halfHeight;
		vec3 lightColor = rectAreaLight.color;
		float roughness = material.roughness;
		vec3 rectCoords[ 4 ];
		rectCoords[ 0 ] = lightPos + halfWidth - halfHeight;		rectCoords[ 1 ] = lightPos - halfWidth - halfHeight;
		rectCoords[ 2 ] = lightPos - halfWidth + halfHeight;
		rectCoords[ 3 ] = lightPos + halfWidth + halfHeight;
		vec2 uv = LTC_Uv( normal, viewDir, roughness );
		vec4 t1 = texture2D( ltc_1, uv );
		vec4 t2 = texture2D( ltc_2, uv );
		mat3 mInv = mat3(
			vec3( t1.x, 0, t1.y ),
			vec3(    0, 1,    0 ),
			vec3( t1.z, 0, t1.w )
		);
		vec3 fresnel = ( material.specularColor * t2.x + ( vec3( 1.0 ) - material.specularColor ) * t2.y );
		reflectedLight.directSpecular += lightColor * fresnel * LTC_Evaluate( normal, viewDir, position, mInv, rectCoords );
		reflectedLight.directDiffuse += lightColor * material.diffuseColor * LTC_Evaluate( normal, viewDir, position, mat3( 1.0 ), rectCoords );
	}
#endif
void RE_Direct_Physical( const in IncidentLight directLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in PhysicalMaterial material, inout ReflectedLight reflectedLight ) {
	float dotNL = saturate( dot( geometryNormal, directLight.direction ) );
	vec3 irradiance = dotNL * directLight.color;
	#ifdef USE_CLEARCOAT
		float dotNLcc = saturate( dot( geometryClearcoatNormal, directLight.direction ) );
		vec3 ccIrradiance = dotNLcc * directLight.color;
		clearcoatSpecularDirect += ccIrradiance * BRDF_GGX_Clearcoat( directLight.direction, geometryViewDir, geometryClearcoatNormal, material );
	#endif
	#ifdef USE_SHEEN
		sheenSpecularDirect += irradiance * BRDF_Sheen( directLight.direction, geometryViewDir, geometryNormal, material.sheenColor, material.sheenRoughness );
	#endif
	reflectedLight.directSpecular += irradiance * BRDF_GGX( directLight.direction, geometryViewDir, geometryNormal, material );
	reflectedLight.directDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
void RE_IndirectDiffuse_Physical( const in vec3 irradiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in PhysicalMaterial material, inout ReflectedLight reflectedLight ) {
	reflectedLight.indirectDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
void RE_IndirectSpecular_Physical( const in vec3 radiance, const in vec3 irradiance, const in vec3 clearcoatRadiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in PhysicalMaterial material, inout ReflectedLight reflectedLight) {
	#ifdef USE_CLEARCOAT
		clearcoatSpecularIndirect += clearcoatRadiance * EnvironmentBRDF( geometryClearcoatNormal, geometryViewDir, material.clearcoatF0, material.clearcoatF90, material.clearcoatRoughness );
	#endif
	#ifdef USE_SHEEN
		sheenSpecularIndirect += irradiance * material.sheenColor * IBLSheenBRDF( geometryNormal, geometryViewDir, material.sheenRoughness );
	#endif
	vec3 singleScattering = vec3( 0.0 );
	vec3 multiScattering = vec3( 0.0 );
	vec3 cosineWeightedIrradiance = irradiance * RECIPROCAL_PI;
	#ifdef USE_IRIDESCENCE
		computeMultiscatteringIridescence( geometryNormal, geometryViewDir, material.specularColor, material.specularF90, material.iridescence, material.iridescenceFresnel, material.roughness, singleScattering, multiScattering );
	#else
		computeMultiscattering( geometryNormal, geometryViewDir, material.specularColor, material.specularF90, material.roughness, singleScattering, multiScattering );
	#endif
	vec3 totalScattering = singleScattering + multiScattering;
	vec3 diffuse = material.diffuseColor * ( 1.0 - max( max( totalScattering.r, totalScattering.g ), totalScattering.b ) );
	reflectedLight.indirectSpecular += radiance * singleScattering;
	reflectedLight.indirectSpecular += multiScattering * cosineWeightedIrradiance;
	reflectedLight.indirectDiffuse += diffuse * cosineWeightedIrradiance;
}
#define RE_Direct				RE_Direct_Physical
#define RE_Direct_RectArea		RE_Direct_RectArea_Physical
#define RE_IndirectDiffuse		RE_IndirectDiffuse_Physical
#define RE_IndirectSpecular		RE_IndirectSpecular_Physical
float computeSpecularOcclusion( const in float dotNV, const in float ambientOcclusion, const in float roughness ) {
	return saturate( pow( dotNV + ambientOcclusion, exp2( - 16.0 * roughness - 1.0 ) ) - 1.0 + ambientOcclusion );
}`,lights_fragment_begin:`
vec3 geometryPosition = - vViewPosition;
vec3 geometryNormal = normal;
vec3 geometryViewDir = ( isOrthographic ) ? vec3( 0, 0, 1 ) : normalize( vViewPosition );
vec3 geometryClearcoatNormal = vec3( 0.0 );
#ifdef USE_CLEARCOAT
	geometryClearcoatNormal = clearcoatNormal;
#endif
#ifdef USE_IRIDESCENCE
	float dotNVi = saturate( dot( normal, geometryViewDir ) );
	if ( material.iridescenceThickness == 0.0 ) {
		material.iridescence = 0.0;
	} else {
		material.iridescence = saturate( material.iridescence );
	}
	if ( material.iridescence > 0.0 ) {
		material.iridescenceFresnel = evalIridescence( 1.0, material.iridescenceIOR, dotNVi, material.iridescenceThickness, material.specularColor );
		material.iridescenceF0 = Schlick_to_F0( material.iridescenceFresnel, 1.0, dotNVi );
	}
#endif
IncidentLight directLight;
#if ( NUM_POINT_LIGHTS > 0 ) && defined( RE_Direct )
	PointLight pointLight;
	#if defined( USE_SHADOWMAP ) && NUM_POINT_LIGHT_SHADOWS > 0
	PointLightShadow pointLightShadow;
	#endif
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_POINT_LIGHTS; i ++ ) {
		pointLight = pointLights[ i ];
		getPointLightInfo( pointLight, geometryPosition, directLight );
		#if defined( USE_SHADOWMAP ) && ( UNROLLED_LOOP_INDEX < NUM_POINT_LIGHT_SHADOWS )
		pointLightShadow = pointLightShadows[ i ];
		directLight.color *= ( directLight.visible && receiveShadow ) ? getPointShadow( pointShadowMap[ i ], pointLightShadow.shadowMapSize, pointLightShadow.shadowIntensity, pointLightShadow.shadowBias, pointLightShadow.shadowRadius, vPointShadowCoord[ i ], pointLightShadow.shadowCameraNear, pointLightShadow.shadowCameraFar ) : 1.0;
		#endif
		RE_Direct( directLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if ( NUM_SPOT_LIGHTS > 0 ) && defined( RE_Direct )
	SpotLight spotLight;
	vec4 spotColor;
	vec3 spotLightCoord;
	bool inSpotLightMap;
	#if defined( USE_SHADOWMAP ) && NUM_SPOT_LIGHT_SHADOWS > 0
	SpotLightShadow spotLightShadow;
	#endif
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_SPOT_LIGHTS; i ++ ) {
		spotLight = spotLights[ i ];
		getSpotLightInfo( spotLight, geometryPosition, directLight );
		#if ( UNROLLED_LOOP_INDEX < NUM_SPOT_LIGHT_SHADOWS_WITH_MAPS )
		#define SPOT_LIGHT_MAP_INDEX UNROLLED_LOOP_INDEX
		#elif ( UNROLLED_LOOP_INDEX < NUM_SPOT_LIGHT_SHADOWS )
		#define SPOT_LIGHT_MAP_INDEX NUM_SPOT_LIGHT_MAPS
		#else
		#define SPOT_LIGHT_MAP_INDEX ( UNROLLED_LOOP_INDEX - NUM_SPOT_LIGHT_SHADOWS + NUM_SPOT_LIGHT_SHADOWS_WITH_MAPS )
		#endif
		#if ( SPOT_LIGHT_MAP_INDEX < NUM_SPOT_LIGHT_MAPS )
			spotLightCoord = vSpotLightCoord[ i ].xyz / vSpotLightCoord[ i ].w;
			inSpotLightMap = all( lessThan( abs( spotLightCoord * 2. - 1. ), vec3( 1.0 ) ) );
			spotColor = texture2D( spotLightMap[ SPOT_LIGHT_MAP_INDEX ], spotLightCoord.xy );
			directLight.color = inSpotLightMap ? directLight.color * spotColor.rgb : directLight.color;
		#endif
		#undef SPOT_LIGHT_MAP_INDEX
		#if defined( USE_SHADOWMAP ) && ( UNROLLED_LOOP_INDEX < NUM_SPOT_LIGHT_SHADOWS )
		spotLightShadow = spotLightShadows[ i ];
		directLight.color *= ( directLight.visible && receiveShadow ) ? getShadow( spotShadowMap[ i ], spotLightShadow.shadowMapSize, spotLightShadow.shadowIntensity, spotLightShadow.shadowBias, spotLightShadow.shadowRadius, vSpotLightCoord[ i ] ) : 1.0;
		#endif
		RE_Direct( directLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if ( NUM_DIR_LIGHTS > 0 ) && defined( RE_Direct )
	DirectionalLight directionalLight;
	#if defined( USE_SHADOWMAP ) && NUM_DIR_LIGHT_SHADOWS > 0
	DirectionalLightShadow directionalLightShadow;
	#endif
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_DIR_LIGHTS; i ++ ) {
		directionalLight = directionalLights[ i ];
		getDirectionalLightInfo( directionalLight, directLight );
		#if defined( USE_SHADOWMAP ) && ( UNROLLED_LOOP_INDEX < NUM_DIR_LIGHT_SHADOWS )
		directionalLightShadow = directionalLightShadows[ i ];
		directLight.color *= ( directLight.visible && receiveShadow ) ? getShadow( directionalShadowMap[ i ], directionalLightShadow.shadowMapSize, directionalLightShadow.shadowIntensity, directionalLightShadow.shadowBias, directionalLightShadow.shadowRadius, vDirectionalShadowCoord[ i ] ) : 1.0;
		#endif
		RE_Direct( directLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if ( NUM_RECT_AREA_LIGHTS > 0 ) && defined( RE_Direct_RectArea )
	RectAreaLight rectAreaLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_RECT_AREA_LIGHTS; i ++ ) {
		rectAreaLight = rectAreaLights[ i ];
		RE_Direct_RectArea( rectAreaLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if defined( RE_IndirectDiffuse )
	vec3 iblIrradiance = vec3( 0.0 );
	vec3 irradiance = getAmbientLightIrradiance( ambientLightColor );
	#if defined( USE_LIGHT_PROBES )
		irradiance += getLightProbeIrradiance( lightProbe, geometryNormal );
	#endif
	#if ( NUM_HEMI_LIGHTS > 0 )
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_HEMI_LIGHTS; i ++ ) {
			irradiance += getHemisphereLightIrradiance( hemisphereLights[ i ], geometryNormal );
		}
		#pragma unroll_loop_end
	#endif
#endif
#if defined( RE_IndirectSpecular )
	vec3 radiance = vec3( 0.0 );
	vec3 clearcoatRadiance = vec3( 0.0 );
#endif`,lights_fragment_maps:`#if defined( RE_IndirectDiffuse )
	#ifdef USE_LIGHTMAP
		vec4 lightMapTexel = texture2D( lightMap, vLightMapUv );
		vec3 lightMapIrradiance = lightMapTexel.rgb * lightMapIntensity;
		irradiance += lightMapIrradiance;
	#endif
	#if defined( USE_ENVMAP ) && defined( STANDARD ) && defined( ENVMAP_TYPE_CUBE_UV )
		iblIrradiance += getIBLIrradiance( geometryNormal );
	#endif
#endif
#if defined( USE_ENVMAP ) && defined( RE_IndirectSpecular )
	#ifdef USE_ANISOTROPY
		radiance += getIBLAnisotropyRadiance( geometryViewDir, geometryNormal, material.roughness, material.anisotropyB, material.anisotropy );
	#else
		radiance += getIBLRadiance( geometryViewDir, geometryNormal, material.roughness );
	#endif
	#ifdef USE_CLEARCOAT
		clearcoatRadiance += getIBLRadiance( geometryViewDir, geometryClearcoatNormal, material.clearcoatRoughness );
	#endif
#endif`,lights_fragment_end:`#if defined( RE_IndirectDiffuse )
	RE_IndirectDiffuse( irradiance, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
#endif
#if defined( RE_IndirectSpecular )
	RE_IndirectSpecular( radiance, iblIrradiance, clearcoatRadiance, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
#endif`,logdepthbuf_fragment:`#if defined( USE_LOGARITHMIC_DEPTH_BUFFER )
	gl_FragDepth = vIsPerspective == 0.0 ? gl_FragCoord.z : log2( vFragDepth ) * logDepthBufFC * 0.5;
#endif`,logdepthbuf_pars_fragment:`#if defined( USE_LOGARITHMIC_DEPTH_BUFFER )
	uniform float logDepthBufFC;
	varying float vFragDepth;
	varying float vIsPerspective;
#endif`,logdepthbuf_pars_vertex:`#ifdef USE_LOGARITHMIC_DEPTH_BUFFER
	varying float vFragDepth;
	varying float vIsPerspective;
#endif`,logdepthbuf_vertex:`#ifdef USE_LOGARITHMIC_DEPTH_BUFFER
	vFragDepth = 1.0 + gl_Position.w;
	vIsPerspective = float( isPerspectiveMatrix( projectionMatrix ) );
#endif`,map_fragment:`#ifdef USE_MAP
	vec4 sampledDiffuseColor = texture2D( map, vMapUv );
	#ifdef DECODE_VIDEO_TEXTURE
		sampledDiffuseColor = sRGBTransferEOTF( sampledDiffuseColor );
	#endif
	diffuseColor *= sampledDiffuseColor;
#endif`,map_pars_fragment:`#ifdef USE_MAP
	uniform sampler2D map;
#endif`,map_particle_fragment:`#if defined( USE_MAP ) || defined( USE_ALPHAMAP )
	#if defined( USE_POINTS_UV )
		vec2 uv = vUv;
	#else
		vec2 uv = ( uvTransform * vec3( gl_PointCoord.x, 1.0 - gl_PointCoord.y, 1 ) ).xy;
	#endif
#endif
#ifdef USE_MAP
	diffuseColor *= texture2D( map, uv );
#endif
#ifdef USE_ALPHAMAP
	diffuseColor.a *= texture2D( alphaMap, uv ).g;
#endif`,map_particle_pars_fragment:`#if defined( USE_POINTS_UV )
	varying vec2 vUv;
#else
	#if defined( USE_MAP ) || defined( USE_ALPHAMAP )
		uniform mat3 uvTransform;
	#endif
#endif
#ifdef USE_MAP
	uniform sampler2D map;
#endif
#ifdef USE_ALPHAMAP
	uniform sampler2D alphaMap;
#endif`,metalnessmap_fragment:`float metalnessFactor = metalness;
#ifdef USE_METALNESSMAP
	vec4 texelMetalness = texture2D( metalnessMap, vMetalnessMapUv );
	metalnessFactor *= texelMetalness.b;
#endif`,metalnessmap_pars_fragment:`#ifdef USE_METALNESSMAP
	uniform sampler2D metalnessMap;
#endif`,morphinstance_vertex:`#ifdef USE_INSTANCING_MORPH
	float morphTargetInfluences[ MORPHTARGETS_COUNT ];
	float morphTargetBaseInfluence = texelFetch( morphTexture, ivec2( 0, gl_InstanceID ), 0 ).r;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		morphTargetInfluences[i] =  texelFetch( morphTexture, ivec2( i + 1, gl_InstanceID ), 0 ).r;
	}
#endif`,morphcolor_vertex:`#if defined( USE_MORPHCOLORS )
	vColor *= morphTargetBaseInfluence;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		#if defined( USE_COLOR_ALPHA )
			if ( morphTargetInfluences[ i ] != 0.0 ) vColor += getMorph( gl_VertexID, i, 2 ) * morphTargetInfluences[ i ];
		#elif defined( USE_COLOR )
			if ( morphTargetInfluences[ i ] != 0.0 ) vColor += getMorph( gl_VertexID, i, 2 ).rgb * morphTargetInfluences[ i ];
		#endif
	}
#endif`,morphnormal_vertex:`#ifdef USE_MORPHNORMALS
	objectNormal *= morphTargetBaseInfluence;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		if ( morphTargetInfluences[ i ] != 0.0 ) objectNormal += getMorph( gl_VertexID, i, 1 ).xyz * morphTargetInfluences[ i ];
	}
#endif`,morphtarget_pars_vertex:`#ifdef USE_MORPHTARGETS
	#ifndef USE_INSTANCING_MORPH
		uniform float morphTargetBaseInfluence;
		uniform float morphTargetInfluences[ MORPHTARGETS_COUNT ];
	#endif
	uniform sampler2DArray morphTargetsTexture;
	uniform ivec2 morphTargetsTextureSize;
	vec4 getMorph( const in int vertexIndex, const in int morphTargetIndex, const in int offset ) {
		int texelIndex = vertexIndex * MORPHTARGETS_TEXTURE_STRIDE + offset;
		int y = texelIndex / morphTargetsTextureSize.x;
		int x = texelIndex - y * morphTargetsTextureSize.x;
		ivec3 morphUV = ivec3( x, y, morphTargetIndex );
		return texelFetch( morphTargetsTexture, morphUV, 0 );
	}
#endif`,morphtarget_vertex:`#ifdef USE_MORPHTARGETS
	transformed *= morphTargetBaseInfluence;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		if ( morphTargetInfluences[ i ] != 0.0 ) transformed += getMorph( gl_VertexID, i, 0 ).xyz * morphTargetInfluences[ i ];
	}
#endif`,normal_fragment_begin:`float faceDirection = gl_FrontFacing ? 1.0 : - 1.0;
#ifdef FLAT_SHADED
	vec3 fdx = dFdx( vViewPosition );
	vec3 fdy = dFdy( vViewPosition );
	vec3 normal = normalize( cross( fdx, fdy ) );
#else
	vec3 normal = normalize( vNormal );
	#ifdef DOUBLE_SIDED
		normal *= faceDirection;
	#endif
#endif
#if defined( USE_NORMALMAP_TANGENTSPACE ) || defined( USE_CLEARCOAT_NORMALMAP ) || defined( USE_ANISOTROPY )
	#ifdef USE_TANGENT
		mat3 tbn = mat3( normalize( vTangent ), normalize( vBitangent ), normal );
	#else
		mat3 tbn = getTangentFrame( - vViewPosition, normal,
		#if defined( USE_NORMALMAP )
			vNormalMapUv
		#elif defined( USE_CLEARCOAT_NORMALMAP )
			vClearcoatNormalMapUv
		#else
			vUv
		#endif
		);
	#endif
	#if defined( DOUBLE_SIDED ) && ! defined( FLAT_SHADED )
		tbn[0] *= faceDirection;
		tbn[1] *= faceDirection;
	#endif
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	#ifdef USE_TANGENT
		mat3 tbn2 = mat3( normalize( vTangent ), normalize( vBitangent ), normal );
	#else
		mat3 tbn2 = getTangentFrame( - vViewPosition, normal, vClearcoatNormalMapUv );
	#endif
	#if defined( DOUBLE_SIDED ) && ! defined( FLAT_SHADED )
		tbn2[0] *= faceDirection;
		tbn2[1] *= faceDirection;
	#endif
#endif
vec3 nonPerturbedNormal = normal;`,normal_fragment_maps:`#ifdef USE_NORMALMAP_OBJECTSPACE
	normal = texture2D( normalMap, vNormalMapUv ).xyz * 2.0 - 1.0;
	#ifdef FLIP_SIDED
		normal = - normal;
	#endif
	#ifdef DOUBLE_SIDED
		normal = normal * faceDirection;
	#endif
	normal = normalize( normalMatrix * normal );
#elif defined( USE_NORMALMAP_TANGENTSPACE )
	vec3 mapN = texture2D( normalMap, vNormalMapUv ).xyz * 2.0 - 1.0;
	mapN.xy *= normalScale;
	normal = normalize( tbn * mapN );
#elif defined( USE_BUMPMAP )
	normal = perturbNormalArb( - vViewPosition, normal, dHdxy_fwd(), faceDirection );
#endif`,normal_pars_fragment:`#ifndef FLAT_SHADED
	varying vec3 vNormal;
	#ifdef USE_TANGENT
		varying vec3 vTangent;
		varying vec3 vBitangent;
	#endif
#endif`,normal_pars_vertex:`#ifndef FLAT_SHADED
	varying vec3 vNormal;
	#ifdef USE_TANGENT
		varying vec3 vTangent;
		varying vec3 vBitangent;
	#endif
#endif`,normal_vertex:`#ifndef FLAT_SHADED
	vNormal = normalize( transformedNormal );
	#ifdef USE_TANGENT
		vTangent = normalize( transformedTangent );
		vBitangent = normalize( cross( vNormal, vTangent ) * tangent.w );
	#endif
#endif`,normalmap_pars_fragment:`#ifdef USE_NORMALMAP
	uniform sampler2D normalMap;
	uniform vec2 normalScale;
#endif
#ifdef USE_NORMALMAP_OBJECTSPACE
	uniform mat3 normalMatrix;
#endif
#if ! defined ( USE_TANGENT ) && ( defined ( USE_NORMALMAP_TANGENTSPACE ) || defined ( USE_CLEARCOAT_NORMALMAP ) || defined( USE_ANISOTROPY ) )
	mat3 getTangentFrame( vec3 eye_pos, vec3 surf_norm, vec2 uv ) {
		vec3 q0 = dFdx( eye_pos.xyz );
		vec3 q1 = dFdy( eye_pos.xyz );
		vec2 st0 = dFdx( uv.st );
		vec2 st1 = dFdy( uv.st );
		vec3 N = surf_norm;
		vec3 q1perp = cross( q1, N );
		vec3 q0perp = cross( N, q0 );
		vec3 T = q1perp * st0.x + q0perp * st1.x;
		vec3 B = q1perp * st0.y + q0perp * st1.y;
		float det = max( dot( T, T ), dot( B, B ) );
		float scale = ( det == 0.0 ) ? 0.0 : inversesqrt( det );
		return mat3( T * scale, B * scale, N );
	}
#endif`,clearcoat_normal_fragment_begin:`#ifdef USE_CLEARCOAT
	vec3 clearcoatNormal = nonPerturbedNormal;
#endif`,clearcoat_normal_fragment_maps:`#ifdef USE_CLEARCOAT_NORMALMAP
	vec3 clearcoatMapN = texture2D( clearcoatNormalMap, vClearcoatNormalMapUv ).xyz * 2.0 - 1.0;
	clearcoatMapN.xy *= clearcoatNormalScale;
	clearcoatNormal = normalize( tbn2 * clearcoatMapN );
#endif`,clearcoat_pars_fragment:`#ifdef USE_CLEARCOATMAP
	uniform sampler2D clearcoatMap;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	uniform sampler2D clearcoatNormalMap;
	uniform vec2 clearcoatNormalScale;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	uniform sampler2D clearcoatRoughnessMap;
#endif`,iridescence_pars_fragment:`#ifdef USE_IRIDESCENCEMAP
	uniform sampler2D iridescenceMap;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	uniform sampler2D iridescenceThicknessMap;
#endif`,opaque_fragment:`#ifdef OPAQUE
diffuseColor.a = 1.0;
#endif
#ifdef USE_TRANSMISSION
diffuseColor.a *= material.transmissionAlpha;
#endif
gl_FragColor = vec4( outgoingLight, diffuseColor.a );`,packing:`vec3 packNormalToRGB( const in vec3 normal ) {
	return normalize( normal ) * 0.5 + 0.5;
}
vec3 unpackRGBToNormal( const in vec3 rgb ) {
	return 2.0 * rgb.xyz - 1.0;
}
const float PackUpscale = 256. / 255.;const float UnpackDownscale = 255. / 256.;const float ShiftRight8 = 1. / 256.;
const float Inv255 = 1. / 255.;
const vec4 PackFactors = vec4( 1.0, 256.0, 256.0 * 256.0, 256.0 * 256.0 * 256.0 );
const vec2 UnpackFactors2 = vec2( UnpackDownscale, 1.0 / PackFactors.g );
const vec3 UnpackFactors3 = vec3( UnpackDownscale / PackFactors.rg, 1.0 / PackFactors.b );
const vec4 UnpackFactors4 = vec4( UnpackDownscale / PackFactors.rgb, 1.0 / PackFactors.a );
vec4 packDepthToRGBA( const in float v ) {
	if( v <= 0.0 )
		return vec4( 0., 0., 0., 0. );
	if( v >= 1.0 )
		return vec4( 1., 1., 1., 1. );
	float vuf;
	float af = modf( v * PackFactors.a, vuf );
	float bf = modf( vuf * ShiftRight8, vuf );
	float gf = modf( vuf * ShiftRight8, vuf );
	return vec4( vuf * Inv255, gf * PackUpscale, bf * PackUpscale, af );
}
vec3 packDepthToRGB( const in float v ) {
	if( v <= 0.0 )
		return vec3( 0., 0., 0. );
	if( v >= 1.0 )
		return vec3( 1., 1., 1. );
	float vuf;
	float bf = modf( v * PackFactors.b, vuf );
	float gf = modf( vuf * ShiftRight8, vuf );
	return vec3( vuf * Inv255, gf * PackUpscale, bf );
}
vec2 packDepthToRG( const in float v ) {
	if( v <= 0.0 )
		return vec2( 0., 0. );
	if( v >= 1.0 )
		return vec2( 1., 1. );
	float vuf;
	float gf = modf( v * 256., vuf );
	return vec2( vuf * Inv255, gf );
}
float unpackRGBAToDepth( const in vec4 v ) {
	return dot( v, UnpackFactors4 );
}
float unpackRGBToDepth( const in vec3 v ) {
	return dot( v, UnpackFactors3 );
}
float unpackRGToDepth( const in vec2 v ) {
	return v.r * UnpackFactors2.r + v.g * UnpackFactors2.g;
}
vec4 pack2HalfToRGBA( const in vec2 v ) {
	vec4 r = vec4( v.x, fract( v.x * 255.0 ), v.y, fract( v.y * 255.0 ) );
	return vec4( r.x - r.y / 255.0, r.y, r.z - r.w / 255.0, r.w );
}
vec2 unpackRGBATo2Half( const in vec4 v ) {
	return vec2( v.x + ( v.y / 255.0 ), v.z + ( v.w / 255.0 ) );
}
float viewZToOrthographicDepth( const in float viewZ, const in float near, const in float far ) {
	return ( viewZ + near ) / ( near - far );
}
float orthographicDepthToViewZ( const in float depth, const in float near, const in float far ) {
	return depth * ( near - far ) - near;
}
float viewZToPerspectiveDepth( const in float viewZ, const in float near, const in float far ) {
	return ( ( near + viewZ ) * far ) / ( ( far - near ) * viewZ );
}
float perspectiveDepthToViewZ( const in float depth, const in float near, const in float far ) {
	return ( near * far ) / ( ( far - near ) * depth - far );
}`,premultiplied_alpha_fragment:`#ifdef PREMULTIPLIED_ALPHA
	gl_FragColor.rgb *= gl_FragColor.a;
#endif`,project_vertex:`vec4 mvPosition = vec4( transformed, 1.0 );
#ifdef USE_BATCHING
	mvPosition = batchingMatrix * mvPosition;
#endif
#ifdef USE_INSTANCING
	mvPosition = instanceMatrix * mvPosition;
#endif
mvPosition = modelViewMatrix * mvPosition;
gl_Position = projectionMatrix * mvPosition;`,dithering_fragment:`#ifdef DITHERING
	gl_FragColor.rgb = dithering( gl_FragColor.rgb );
#endif`,dithering_pars_fragment:`#ifdef DITHERING
	vec3 dithering( vec3 color ) {
		float grid_position = rand( gl_FragCoord.xy );
		vec3 dither_shift_RGB = vec3( 0.25 / 255.0, -0.25 / 255.0, 0.25 / 255.0 );
		dither_shift_RGB = mix( 2.0 * dither_shift_RGB, -2.0 * dither_shift_RGB, grid_position );
		return color + dither_shift_RGB;
	}
#endif`,roughnessmap_fragment:`float roughnessFactor = roughness;
#ifdef USE_ROUGHNESSMAP
	vec4 texelRoughness = texture2D( roughnessMap, vRoughnessMapUv );
	roughnessFactor *= texelRoughness.g;
#endif`,roughnessmap_pars_fragment:`#ifdef USE_ROUGHNESSMAP
	uniform sampler2D roughnessMap;
#endif`,shadowmap_pars_fragment:`#if NUM_SPOT_LIGHT_COORDS > 0
	varying vec4 vSpotLightCoord[ NUM_SPOT_LIGHT_COORDS ];
#endif
#if NUM_SPOT_LIGHT_MAPS > 0
	uniform sampler2D spotLightMap[ NUM_SPOT_LIGHT_MAPS ];
#endif
#ifdef USE_SHADOWMAP
	#if NUM_DIR_LIGHT_SHADOWS > 0
		uniform sampler2D directionalShadowMap[ NUM_DIR_LIGHT_SHADOWS ];
		varying vec4 vDirectionalShadowCoord[ NUM_DIR_LIGHT_SHADOWS ];
		struct DirectionalLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform DirectionalLightShadow directionalLightShadows[ NUM_DIR_LIGHT_SHADOWS ];
	#endif
	#if NUM_SPOT_LIGHT_SHADOWS > 0
		uniform sampler2D spotShadowMap[ NUM_SPOT_LIGHT_SHADOWS ];
		struct SpotLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform SpotLightShadow spotLightShadows[ NUM_SPOT_LIGHT_SHADOWS ];
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0
		uniform sampler2D pointShadowMap[ NUM_POINT_LIGHT_SHADOWS ];
		varying vec4 vPointShadowCoord[ NUM_POINT_LIGHT_SHADOWS ];
		struct PointLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
			float shadowCameraNear;
			float shadowCameraFar;
		};
		uniform PointLightShadow pointLightShadows[ NUM_POINT_LIGHT_SHADOWS ];
	#endif
	float texture2DCompare( sampler2D depths, vec2 uv, float compare ) {
		float depth = unpackRGBAToDepth( texture2D( depths, uv ) );
		#ifdef USE_REVERSED_DEPTH_BUFFER
			return step( depth, compare );
		#else
			return step( compare, depth );
		#endif
	}
	vec2 texture2DDistribution( sampler2D shadow, vec2 uv ) {
		return unpackRGBATo2Half( texture2D( shadow, uv ) );
	}
	float VSMShadow( sampler2D shadow, vec2 uv, float compare ) {
		float occlusion = 1.0;
		vec2 distribution = texture2DDistribution( shadow, uv );
		#ifdef USE_REVERSED_DEPTH_BUFFER
			float hard_shadow = step( distribution.x, compare );
		#else
			float hard_shadow = step( compare, distribution.x );
		#endif
		if ( hard_shadow != 1.0 ) {
			float distance = compare - distribution.x;
			float variance = max( 0.00000, distribution.y * distribution.y );
			float softness_probability = variance / (variance + distance * distance );			softness_probability = clamp( ( softness_probability - 0.3 ) / ( 0.95 - 0.3 ), 0.0, 1.0 );			occlusion = clamp( max( hard_shadow, softness_probability ), 0.0, 1.0 );
		}
		return occlusion;
	}
	float getShadow( sampler2D shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord ) {
		float shadow = 1.0;
		shadowCoord.xyz /= shadowCoord.w;
		shadowCoord.z += shadowBias;
		bool inFrustum = shadowCoord.x >= 0.0 && shadowCoord.x <= 1.0 && shadowCoord.y >= 0.0 && shadowCoord.y <= 1.0;
		bool frustumTest = inFrustum && shadowCoord.z <= 1.0;
		if ( frustumTest ) {
		#if defined( SHADOWMAP_TYPE_PCF )
			vec2 texelSize = vec2( 1.0 ) / shadowMapSize;
			float dx0 = - texelSize.x * shadowRadius;
			float dy0 = - texelSize.y * shadowRadius;
			float dx1 = + texelSize.x * shadowRadius;
			float dy1 = + texelSize.y * shadowRadius;
			float dx2 = dx0 / 2.0;
			float dy2 = dy0 / 2.0;
			float dx3 = dx1 / 2.0;
			float dy3 = dy1 / 2.0;
			shadow = (
				texture2DCompare( shadowMap, shadowCoord.xy + vec2( dx0, dy0 ), shadowCoord.z ) +
				texture2DCompare( shadowMap, shadowCoord.xy + vec2( 0.0, dy0 ), shadowCoord.z ) +
				texture2DCompare( shadowMap, shadowCoord.xy + vec2( dx1, dy0 ), shadowCoord.z ) +
				texture2DCompare( shadowMap, shadowCoord.xy + vec2( dx2, dy2 ), shadowCoord.z ) +
				texture2DCompare( shadowMap, shadowCoord.xy + vec2( 0.0, dy2 ), shadowCoord.z ) +
				texture2DCompare( shadowMap, shadowCoord.xy + vec2( dx3, dy2 ), shadowCoord.z ) +
				texture2DCompare( shadowMap, shadowCoord.xy + vec2( dx0, 0.0 ), shadowCoord.z ) +
				texture2DCompare( shadowMap, shadowCoord.xy + vec2( dx2, 0.0 ), shadowCoord.z ) +
				texture2DCompare( shadowMap, shadowCoord.xy, shadowCoord.z ) +
				texture2DCompare( shadowMap, shadowCoord.xy + vec2( dx3, 0.0 ), shadowCoord.z ) +
				texture2DCompare( shadowMap, shadowCoord.xy + vec2( dx1, 0.0 ), shadowCoord.z ) +
				texture2DCompare( shadowMap, shadowCoord.xy + vec2( dx2, dy3 ), shadowCoord.z ) +
				texture2DCompare( shadowMap, shadowCoord.xy + vec2( 0.0, dy3 ), shadowCoord.z ) +
				texture2DCompare( shadowMap, shadowCoord.xy + vec2( dx3, dy3 ), shadowCoord.z ) +
				texture2DCompare( shadowMap, shadowCoord.xy + vec2( dx0, dy1 ), shadowCoord.z ) +
				texture2DCompare( shadowMap, shadowCoord.xy + vec2( 0.0, dy1 ), shadowCoord.z ) +
				texture2DCompare( shadowMap, shadowCoord.xy + vec2( dx1, dy1 ), shadowCoord.z )
			) * ( 1.0 / 17.0 );
		#elif defined( SHADOWMAP_TYPE_PCF_SOFT )
			vec2 texelSize = vec2( 1.0 ) / shadowMapSize;
			float dx = texelSize.x;
			float dy = texelSize.y;
			vec2 uv = shadowCoord.xy;
			vec2 f = fract( uv * shadowMapSize + 0.5 );
			uv -= f * texelSize;
			shadow = (
				texture2DCompare( shadowMap, uv, shadowCoord.z ) +
				texture2DCompare( shadowMap, uv + vec2( dx, 0.0 ), shadowCoord.z ) +
				texture2DCompare( shadowMap, uv + vec2( 0.0, dy ), shadowCoord.z ) +
				texture2DCompare( shadowMap, uv + texelSize, shadowCoord.z ) +
				mix( texture2DCompare( shadowMap, uv + vec2( -dx, 0.0 ), shadowCoord.z ),
					 texture2DCompare( shadowMap, uv + vec2( 2.0 * dx, 0.0 ), shadowCoord.z ),
					 f.x ) +
				mix( texture2DCompare( shadowMap, uv + vec2( -dx, dy ), shadowCoord.z ),
					 texture2DCompare( shadowMap, uv + vec2( 2.0 * dx, dy ), shadowCoord.z ),
					 f.x ) +
				mix( texture2DCompare( shadowMap, uv + vec2( 0.0, -dy ), shadowCoord.z ),
					 texture2DCompare( shadowMap, uv + vec2( 0.0, 2.0 * dy ), shadowCoord.z ),
					 f.y ) +
				mix( texture2DCompare( shadowMap, uv + vec2( dx, -dy ), shadowCoord.z ),
					 texture2DCompare( shadowMap, uv + vec2( dx, 2.0 * dy ), shadowCoord.z ),
					 f.y ) +
				mix( mix( texture2DCompare( shadowMap, uv + vec2( -dx, -dy ), shadowCoord.z ),
						  texture2DCompare( shadowMap, uv + vec2( 2.0 * dx, -dy ), shadowCoord.z ),
						  f.x ),
					 mix( texture2DCompare( shadowMap, uv + vec2( -dx, 2.0 * dy ), shadowCoord.z ),
						  texture2DCompare( shadowMap, uv + vec2( 2.0 * dx, 2.0 * dy ), shadowCoord.z ),
						  f.x ),
					 f.y )
			) * ( 1.0 / 9.0 );
		#elif defined( SHADOWMAP_TYPE_VSM )
			shadow = VSMShadow( shadowMap, shadowCoord.xy, shadowCoord.z );
		#else
			shadow = texture2DCompare( shadowMap, shadowCoord.xy, shadowCoord.z );
		#endif
		}
		return mix( 1.0, shadow, shadowIntensity );
	}
	vec2 cubeToUV( vec3 v, float texelSizeY ) {
		vec3 absV = abs( v );
		float scaleToCube = 1.0 / max( absV.x, max( absV.y, absV.z ) );
		absV *= scaleToCube;
		v *= scaleToCube * ( 1.0 - 2.0 * texelSizeY );
		vec2 planar = v.xy;
		float almostATexel = 1.5 * texelSizeY;
		float almostOne = 1.0 - almostATexel;
		if ( absV.z >= almostOne ) {
			if ( v.z > 0.0 )
				planar.x = 4.0 - v.x;
		} else if ( absV.x >= almostOne ) {
			float signX = sign( v.x );
			planar.x = v.z * signX + 2.0 * signX;
		} else if ( absV.y >= almostOne ) {
			float signY = sign( v.y );
			planar.x = v.x + 2.0 * signY + 2.0;
			planar.y = v.z * signY - 2.0;
		}
		return vec2( 0.125, 0.25 ) * planar + vec2( 0.375, 0.75 );
	}
	float getPointShadow( sampler2D shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord, float shadowCameraNear, float shadowCameraFar ) {
		float shadow = 1.0;
		vec3 lightToPosition = shadowCoord.xyz;
		
		float lightToPositionLength = length( lightToPosition );
		if ( lightToPositionLength - shadowCameraFar <= 0.0 && lightToPositionLength - shadowCameraNear >= 0.0 ) {
			float dp = ( lightToPositionLength - shadowCameraNear ) / ( shadowCameraFar - shadowCameraNear );			dp += shadowBias;
			vec3 bd3D = normalize( lightToPosition );
			vec2 texelSize = vec2( 1.0 ) / ( shadowMapSize * vec2( 4.0, 2.0 ) );
			#if defined( SHADOWMAP_TYPE_PCF ) || defined( SHADOWMAP_TYPE_PCF_SOFT ) || defined( SHADOWMAP_TYPE_VSM )
				vec2 offset = vec2( - 1, 1 ) * shadowRadius * texelSize.y;
				shadow = (
					texture2DCompare( shadowMap, cubeToUV( bd3D + offset.xyy, texelSize.y ), dp ) +
					texture2DCompare( shadowMap, cubeToUV( bd3D + offset.yyy, texelSize.y ), dp ) +
					texture2DCompare( shadowMap, cubeToUV( bd3D + offset.xyx, texelSize.y ), dp ) +
					texture2DCompare( shadowMap, cubeToUV( bd3D + offset.yyx, texelSize.y ), dp ) +
					texture2DCompare( shadowMap, cubeToUV( bd3D, texelSize.y ), dp ) +
					texture2DCompare( shadowMap, cubeToUV( bd3D + offset.xxy, texelSize.y ), dp ) +
					texture2DCompare( shadowMap, cubeToUV( bd3D + offset.yxy, texelSize.y ), dp ) +
					texture2DCompare( shadowMap, cubeToUV( bd3D + offset.xxx, texelSize.y ), dp ) +
					texture2DCompare( shadowMap, cubeToUV( bd3D + offset.yxx, texelSize.y ), dp )
				) * ( 1.0 / 9.0 );
			#else
				shadow = texture2DCompare( shadowMap, cubeToUV( bd3D, texelSize.y ), dp );
			#endif
		}
		return mix( 1.0, shadow, shadowIntensity );
	}
#endif`,shadowmap_pars_vertex:`#if NUM_SPOT_LIGHT_COORDS > 0
	uniform mat4 spotLightMatrix[ NUM_SPOT_LIGHT_COORDS ];
	varying vec4 vSpotLightCoord[ NUM_SPOT_LIGHT_COORDS ];
#endif
#ifdef USE_SHADOWMAP
	#if NUM_DIR_LIGHT_SHADOWS > 0
		uniform mat4 directionalShadowMatrix[ NUM_DIR_LIGHT_SHADOWS ];
		varying vec4 vDirectionalShadowCoord[ NUM_DIR_LIGHT_SHADOWS ];
		struct DirectionalLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform DirectionalLightShadow directionalLightShadows[ NUM_DIR_LIGHT_SHADOWS ];
	#endif
	#if NUM_SPOT_LIGHT_SHADOWS > 0
		struct SpotLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform SpotLightShadow spotLightShadows[ NUM_SPOT_LIGHT_SHADOWS ];
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0
		uniform mat4 pointShadowMatrix[ NUM_POINT_LIGHT_SHADOWS ];
		varying vec4 vPointShadowCoord[ NUM_POINT_LIGHT_SHADOWS ];
		struct PointLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
			float shadowCameraNear;
			float shadowCameraFar;
		};
		uniform PointLightShadow pointLightShadows[ NUM_POINT_LIGHT_SHADOWS ];
	#endif
#endif`,shadowmap_vertex:`#if ( defined( USE_SHADOWMAP ) && ( NUM_DIR_LIGHT_SHADOWS > 0 || NUM_POINT_LIGHT_SHADOWS > 0 ) ) || ( NUM_SPOT_LIGHT_COORDS > 0 )
	vec3 shadowWorldNormal = inverseTransformDirection( transformedNormal, viewMatrix );
	vec4 shadowWorldPosition;
#endif
#if defined( USE_SHADOWMAP )
	#if NUM_DIR_LIGHT_SHADOWS > 0
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_DIR_LIGHT_SHADOWS; i ++ ) {
			shadowWorldPosition = worldPosition + vec4( shadowWorldNormal * directionalLightShadows[ i ].shadowNormalBias, 0 );
			vDirectionalShadowCoord[ i ] = directionalShadowMatrix[ i ] * shadowWorldPosition;
		}
		#pragma unroll_loop_end
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_POINT_LIGHT_SHADOWS; i ++ ) {
			shadowWorldPosition = worldPosition + vec4( shadowWorldNormal * pointLightShadows[ i ].shadowNormalBias, 0 );
			vPointShadowCoord[ i ] = pointShadowMatrix[ i ] * shadowWorldPosition;
		}
		#pragma unroll_loop_end
	#endif
#endif
#if NUM_SPOT_LIGHT_COORDS > 0
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_SPOT_LIGHT_COORDS; i ++ ) {
		shadowWorldPosition = worldPosition;
		#if ( defined( USE_SHADOWMAP ) && UNROLLED_LOOP_INDEX < NUM_SPOT_LIGHT_SHADOWS )
			shadowWorldPosition.xyz += shadowWorldNormal * spotLightShadows[ i ].shadowNormalBias;
		#endif
		vSpotLightCoord[ i ] = spotLightMatrix[ i ] * shadowWorldPosition;
	}
	#pragma unroll_loop_end
#endif`,shadowmask_pars_fragment:`float getShadowMask() {
	float shadow = 1.0;
	#ifdef USE_SHADOWMAP
	#if NUM_DIR_LIGHT_SHADOWS > 0
	DirectionalLightShadow directionalLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_DIR_LIGHT_SHADOWS; i ++ ) {
		directionalLight = directionalLightShadows[ i ];
		shadow *= receiveShadow ? getShadow( directionalShadowMap[ i ], directionalLight.shadowMapSize, directionalLight.shadowIntensity, directionalLight.shadowBias, directionalLight.shadowRadius, vDirectionalShadowCoord[ i ] ) : 1.0;
	}
	#pragma unroll_loop_end
	#endif
	#if NUM_SPOT_LIGHT_SHADOWS > 0
	SpotLightShadow spotLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_SPOT_LIGHT_SHADOWS; i ++ ) {
		spotLight = spotLightShadows[ i ];
		shadow *= receiveShadow ? getShadow( spotShadowMap[ i ], spotLight.shadowMapSize, spotLight.shadowIntensity, spotLight.shadowBias, spotLight.shadowRadius, vSpotLightCoord[ i ] ) : 1.0;
	}
	#pragma unroll_loop_end
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0
	PointLightShadow pointLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_POINT_LIGHT_SHADOWS; i ++ ) {
		pointLight = pointLightShadows[ i ];
		shadow *= receiveShadow ? getPointShadow( pointShadowMap[ i ], pointLight.shadowMapSize, pointLight.shadowIntensity, pointLight.shadowBias, pointLight.shadowRadius, vPointShadowCoord[ i ], pointLight.shadowCameraNear, pointLight.shadowCameraFar ) : 1.0;
	}
	#pragma unroll_loop_end
	#endif
	#endif
	return shadow;
}`,skinbase_vertex:`#ifdef USE_SKINNING
	mat4 boneMatX = getBoneMatrix( skinIndex.x );
	mat4 boneMatY = getBoneMatrix( skinIndex.y );
	mat4 boneMatZ = getBoneMatrix( skinIndex.z );
	mat4 boneMatW = getBoneMatrix( skinIndex.w );
#endif`,skinning_pars_vertex:`#ifdef USE_SKINNING
	uniform mat4 bindMatrix;
	uniform mat4 bindMatrixInverse;
	uniform highp sampler2D boneTexture;
	mat4 getBoneMatrix( const in float i ) {
		int size = textureSize( boneTexture, 0 ).x;
		int j = int( i ) * 4;
		int x = j % size;
		int y = j / size;
		vec4 v1 = texelFetch( boneTexture, ivec2( x, y ), 0 );
		vec4 v2 = texelFetch( boneTexture, ivec2( x + 1, y ), 0 );
		vec4 v3 = texelFetch( boneTexture, ivec2( x + 2, y ), 0 );
		vec4 v4 = texelFetch( boneTexture, ivec2( x + 3, y ), 0 );
		return mat4( v1, v2, v3, v4 );
	}
#endif`,skinning_vertex:`#ifdef USE_SKINNING
	vec4 skinVertex = bindMatrix * vec4( transformed, 1.0 );
	vec4 skinned = vec4( 0.0 );
	skinned += boneMatX * skinVertex * skinWeight.x;
	skinned += boneMatY * skinVertex * skinWeight.y;
	skinned += boneMatZ * skinVertex * skinWeight.z;
	skinned += boneMatW * skinVertex * skinWeight.w;
	transformed = ( bindMatrixInverse * skinned ).xyz;
#endif`,skinnormal_vertex:`#ifdef USE_SKINNING
	mat4 skinMatrix = mat4( 0.0 );
	skinMatrix += skinWeight.x * boneMatX;
	skinMatrix += skinWeight.y * boneMatY;
	skinMatrix += skinWeight.z * boneMatZ;
	skinMatrix += skinWeight.w * boneMatW;
	skinMatrix = bindMatrixInverse * skinMatrix * bindMatrix;
	objectNormal = vec4( skinMatrix * vec4( objectNormal, 0.0 ) ).xyz;
	#ifdef USE_TANGENT
		objectTangent = vec4( skinMatrix * vec4( objectTangent, 0.0 ) ).xyz;
	#endif
#endif`,specularmap_fragment:`float specularStrength;
#ifdef USE_SPECULARMAP
	vec4 texelSpecular = texture2D( specularMap, vSpecularMapUv );
	specularStrength = texelSpecular.r;
#else
	specularStrength = 1.0;
#endif`,specularmap_pars_fragment:`#ifdef USE_SPECULARMAP
	uniform sampler2D specularMap;
#endif`,tonemapping_fragment:`#if defined( TONE_MAPPING )
	gl_FragColor.rgb = toneMapping( gl_FragColor.rgb );
#endif`,tonemapping_pars_fragment:`#ifndef saturate
#define saturate( a ) clamp( a, 0.0, 1.0 )
#endif
uniform float toneMappingExposure;
vec3 LinearToneMapping( vec3 color ) {
	return saturate( toneMappingExposure * color );
}
vec3 ReinhardToneMapping( vec3 color ) {
	color *= toneMappingExposure;
	return saturate( color / ( vec3( 1.0 ) + color ) );
}
vec3 CineonToneMapping( vec3 color ) {
	color *= toneMappingExposure;
	color = max( vec3( 0.0 ), color - 0.004 );
	return pow( ( color * ( 6.2 * color + 0.5 ) ) / ( color * ( 6.2 * color + 1.7 ) + 0.06 ), vec3( 2.2 ) );
}
vec3 RRTAndODTFit( vec3 v ) {
	vec3 a = v * ( v + 0.0245786 ) - 0.000090537;
	vec3 b = v * ( 0.983729 * v + 0.4329510 ) + 0.238081;
	return a / b;
}
vec3 ACESFilmicToneMapping( vec3 color ) {
	const mat3 ACESInputMat = mat3(
		vec3( 0.59719, 0.07600, 0.02840 ),		vec3( 0.35458, 0.90834, 0.13383 ),
		vec3( 0.04823, 0.01566, 0.83777 )
	);
	const mat3 ACESOutputMat = mat3(
		vec3(  1.60475, -0.10208, -0.00327 ),		vec3( -0.53108,  1.10813, -0.07276 ),
		vec3( -0.07367, -0.00605,  1.07602 )
	);
	color *= toneMappingExposure / 0.6;
	color = ACESInputMat * color;
	color = RRTAndODTFit( color );
	color = ACESOutputMat * color;
	return saturate( color );
}
const mat3 LINEAR_REC2020_TO_LINEAR_SRGB = mat3(
	vec3( 1.6605, - 0.1246, - 0.0182 ),
	vec3( - 0.5876, 1.1329, - 0.1006 ),
	vec3( - 0.0728, - 0.0083, 1.1187 )
);
const mat3 LINEAR_SRGB_TO_LINEAR_REC2020 = mat3(
	vec3( 0.6274, 0.0691, 0.0164 ),
	vec3( 0.3293, 0.9195, 0.0880 ),
	vec3( 0.0433, 0.0113, 0.8956 )
);
vec3 agxDefaultContrastApprox( vec3 x ) {
	vec3 x2 = x * x;
	vec3 x4 = x2 * x2;
	return + 15.5 * x4 * x2
		- 40.14 * x4 * x
		+ 31.96 * x4
		- 6.868 * x2 * x
		+ 0.4298 * x2
		+ 0.1191 * x
		- 0.00232;
}
vec3 AgXToneMapping( vec3 color ) {
	const mat3 AgXInsetMatrix = mat3(
		vec3( 0.856627153315983, 0.137318972929847, 0.11189821299995 ),
		vec3( 0.0951212405381588, 0.761241990602591, 0.0767994186031903 ),
		vec3( 0.0482516061458583, 0.101439036467562, 0.811302368396859 )
	);
	const mat3 AgXOutsetMatrix = mat3(
		vec3( 1.1271005818144368, - 0.1413297634984383, - 0.14132976349843826 ),
		vec3( - 0.11060664309660323, 1.157823702216272, - 0.11060664309660294 ),
		vec3( - 0.016493938717834573, - 0.016493938717834257, 1.2519364065950405 )
	);
	const float AgxMinEv = - 12.47393;	const float AgxMaxEv = 4.026069;
	color *= toneMappingExposure;
	color = LINEAR_SRGB_TO_LINEAR_REC2020 * color;
	color = AgXInsetMatrix * color;
	color = max( color, 1e-10 );	color = log2( color );
	color = ( color - AgxMinEv ) / ( AgxMaxEv - AgxMinEv );
	color = clamp( color, 0.0, 1.0 );
	color = agxDefaultContrastApprox( color );
	color = AgXOutsetMatrix * color;
	color = pow( max( vec3( 0.0 ), color ), vec3( 2.2 ) );
	color = LINEAR_REC2020_TO_LINEAR_SRGB * color;
	color = clamp( color, 0.0, 1.0 );
	return color;
}
vec3 NeutralToneMapping( vec3 color ) {
	const float StartCompression = 0.8 - 0.04;
	const float Desaturation = 0.15;
	color *= toneMappingExposure;
	float x = min( color.r, min( color.g, color.b ) );
	float offset = x < 0.08 ? x - 6.25 * x * x : 0.04;
	color -= offset;
	float peak = max( color.r, max( color.g, color.b ) );
	if ( peak < StartCompression ) return color;
	float d = 1. - StartCompression;
	float newPeak = 1. - d * d / ( peak + d - StartCompression );
	color *= newPeak / peak;
	float g = 1. - 1. / ( Desaturation * ( peak - newPeak ) + 1. );
	return mix( color, vec3( newPeak ), g );
}
vec3 CustomToneMapping( vec3 color ) { return color; }`,transmission_fragment:`#ifdef USE_TRANSMISSION
	material.transmission = transmission;
	material.transmissionAlpha = 1.0;
	material.thickness = thickness;
	material.attenuationDistance = attenuationDistance;
	material.attenuationColor = attenuationColor;
	#ifdef USE_TRANSMISSIONMAP
		material.transmission *= texture2D( transmissionMap, vTransmissionMapUv ).r;
	#endif
	#ifdef USE_THICKNESSMAP
		material.thickness *= texture2D( thicknessMap, vThicknessMapUv ).g;
	#endif
	vec3 pos = vWorldPosition;
	vec3 v = normalize( cameraPosition - pos );
	vec3 n = inverseTransformDirection( normal, viewMatrix );
	vec4 transmitted = getIBLVolumeRefraction(
		n, v, material.roughness, material.diffuseColor, material.specularColor, material.specularF90,
		pos, modelMatrix, viewMatrix, projectionMatrix, material.dispersion, material.ior, material.thickness,
		material.attenuationColor, material.attenuationDistance );
	material.transmissionAlpha = mix( material.transmissionAlpha, transmitted.a, material.transmission );
	totalDiffuse = mix( totalDiffuse, transmitted.rgb, material.transmission );
#endif`,transmission_pars_fragment:`#ifdef USE_TRANSMISSION
	uniform float transmission;
	uniform float thickness;
	uniform float attenuationDistance;
	uniform vec3 attenuationColor;
	#ifdef USE_TRANSMISSIONMAP
		uniform sampler2D transmissionMap;
	#endif
	#ifdef USE_THICKNESSMAP
		uniform sampler2D thicknessMap;
	#endif
	uniform vec2 transmissionSamplerSize;
	uniform sampler2D transmissionSamplerMap;
	uniform mat4 modelMatrix;
	uniform mat4 projectionMatrix;
	varying vec3 vWorldPosition;
	float w0( float a ) {
		return ( 1.0 / 6.0 ) * ( a * ( a * ( - a + 3.0 ) - 3.0 ) + 1.0 );
	}
	float w1( float a ) {
		return ( 1.0 / 6.0 ) * ( a *  a * ( 3.0 * a - 6.0 ) + 4.0 );
	}
	float w2( float a ){
		return ( 1.0 / 6.0 ) * ( a * ( a * ( - 3.0 * a + 3.0 ) + 3.0 ) + 1.0 );
	}
	float w3( float a ) {
		return ( 1.0 / 6.0 ) * ( a * a * a );
	}
	float g0( float a ) {
		return w0( a ) + w1( a );
	}
	float g1( float a ) {
		return w2( a ) + w3( a );
	}
	float h0( float a ) {
		return - 1.0 + w1( a ) / ( w0( a ) + w1( a ) );
	}
	float h1( float a ) {
		return 1.0 + w3( a ) / ( w2( a ) + w3( a ) );
	}
	vec4 bicubic( sampler2D tex, vec2 uv, vec4 texelSize, float lod ) {
		uv = uv * texelSize.zw + 0.5;
		vec2 iuv = floor( uv );
		vec2 fuv = fract( uv );
		float g0x = g0( fuv.x );
		float g1x = g1( fuv.x );
		float h0x = h0( fuv.x );
		float h1x = h1( fuv.x );
		float h0y = h0( fuv.y );
		float h1y = h1( fuv.y );
		vec2 p0 = ( vec2( iuv.x + h0x, iuv.y + h0y ) - 0.5 ) * texelSize.xy;
		vec2 p1 = ( vec2( iuv.x + h1x, iuv.y + h0y ) - 0.5 ) * texelSize.xy;
		vec2 p2 = ( vec2( iuv.x + h0x, iuv.y + h1y ) - 0.5 ) * texelSize.xy;
		vec2 p3 = ( vec2( iuv.x + h1x, iuv.y + h1y ) - 0.5 ) * texelSize.xy;
		return g0( fuv.y ) * ( g0x * textureLod( tex, p0, lod ) + g1x * textureLod( tex, p1, lod ) ) +
			g1( fuv.y ) * ( g0x * textureLod( tex, p2, lod ) + g1x * textureLod( tex, p3, lod ) );
	}
	vec4 textureBicubic( sampler2D sampler, vec2 uv, float lod ) {
		vec2 fLodSize = vec2( textureSize( sampler, int( lod ) ) );
		vec2 cLodSize = vec2( textureSize( sampler, int( lod + 1.0 ) ) );
		vec2 fLodSizeInv = 1.0 / fLodSize;
		vec2 cLodSizeInv = 1.0 / cLodSize;
		vec4 fSample = bicubic( sampler, uv, vec4( fLodSizeInv, fLodSize ), floor( lod ) );
		vec4 cSample = bicubic( sampler, uv, vec4( cLodSizeInv, cLodSize ), ceil( lod ) );
		return mix( fSample, cSample, fract( lod ) );
	}
	vec3 getVolumeTransmissionRay( const in vec3 n, const in vec3 v, const in float thickness, const in float ior, const in mat4 modelMatrix ) {
		vec3 refractionVector = refract( - v, normalize( n ), 1.0 / ior );
		vec3 modelScale;
		modelScale.x = length( vec3( modelMatrix[ 0 ].xyz ) );
		modelScale.y = length( vec3( modelMatrix[ 1 ].xyz ) );
		modelScale.z = length( vec3( modelMatrix[ 2 ].xyz ) );
		return normalize( refractionVector ) * thickness * modelScale;
	}
	float applyIorToRoughness( const in float roughness, const in float ior ) {
		return roughness * clamp( ior * 2.0 - 2.0, 0.0, 1.0 );
	}
	vec4 getTransmissionSample( const in vec2 fragCoord, const in float roughness, const in float ior ) {
		float lod = log2( transmissionSamplerSize.x ) * applyIorToRoughness( roughness, ior );
		return textureBicubic( transmissionSamplerMap, fragCoord.xy, lod );
	}
	vec3 volumeAttenuation( const in float transmissionDistance, const in vec3 attenuationColor, const in float attenuationDistance ) {
		if ( isinf( attenuationDistance ) ) {
			return vec3( 1.0 );
		} else {
			vec3 attenuationCoefficient = -log( attenuationColor ) / attenuationDistance;
			vec3 transmittance = exp( - attenuationCoefficient * transmissionDistance );			return transmittance;
		}
	}
	vec4 getIBLVolumeRefraction( const in vec3 n, const in vec3 v, const in float roughness, const in vec3 diffuseColor,
		const in vec3 specularColor, const in float specularF90, const in vec3 position, const in mat4 modelMatrix,
		const in mat4 viewMatrix, const in mat4 projMatrix, const in float dispersion, const in float ior, const in float thickness,
		const in vec3 attenuationColor, const in float attenuationDistance ) {
		vec4 transmittedLight;
		vec3 transmittance;
		#ifdef USE_DISPERSION
			float halfSpread = ( ior - 1.0 ) * 0.025 * dispersion;
			vec3 iors = vec3( ior - halfSpread, ior, ior + halfSpread );
			for ( int i = 0; i < 3; i ++ ) {
				vec3 transmissionRay = getVolumeTransmissionRay( n, v, thickness, iors[ i ], modelMatrix );
				vec3 refractedRayExit = position + transmissionRay;
				vec4 ndcPos = projMatrix * viewMatrix * vec4( refractedRayExit, 1.0 );
				vec2 refractionCoords = ndcPos.xy / ndcPos.w;
				refractionCoords += 1.0;
				refractionCoords /= 2.0;
				vec4 transmissionSample = getTransmissionSample( refractionCoords, roughness, iors[ i ] );
				transmittedLight[ i ] = transmissionSample[ i ];
				transmittedLight.a += transmissionSample.a;
				transmittance[ i ] = diffuseColor[ i ] * volumeAttenuation( length( transmissionRay ), attenuationColor, attenuationDistance )[ i ];
			}
			transmittedLight.a /= 3.0;
		#else
			vec3 transmissionRay = getVolumeTransmissionRay( n, v, thickness, ior, modelMatrix );
			vec3 refractedRayExit = position + transmissionRay;
			vec4 ndcPos = projMatrix * viewMatrix * vec4( refractedRayExit, 1.0 );
			vec2 refractionCoords = ndcPos.xy / ndcPos.w;
			refractionCoords += 1.0;
			refractionCoords /= 2.0;
			transmittedLight = getTransmissionSample( refractionCoords, roughness, ior );
			transmittance = diffuseColor * volumeAttenuation( length( transmissionRay ), attenuationColor, attenuationDistance );
		#endif
		vec3 attenuatedColor = transmittance * transmittedLight.rgb;
		vec3 F = EnvironmentBRDF( n, v, specularColor, specularF90, roughness );
		float transmittanceFactor = ( transmittance.r + transmittance.g + transmittance.b ) / 3.0;
		return vec4( ( 1.0 - F ) * attenuatedColor, 1.0 - ( 1.0 - transmittedLight.a ) * transmittanceFactor );
	}
#endif`,uv_pars_fragment:`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
	varying vec2 vUv;
#endif
#ifdef USE_MAP
	varying vec2 vMapUv;
#endif
#ifdef USE_ALPHAMAP
	varying vec2 vAlphaMapUv;
#endif
#ifdef USE_LIGHTMAP
	varying vec2 vLightMapUv;
#endif
#ifdef USE_AOMAP
	varying vec2 vAoMapUv;
#endif
#ifdef USE_BUMPMAP
	varying vec2 vBumpMapUv;
#endif
#ifdef USE_NORMALMAP
	varying vec2 vNormalMapUv;
#endif
#ifdef USE_EMISSIVEMAP
	varying vec2 vEmissiveMapUv;
#endif
#ifdef USE_METALNESSMAP
	varying vec2 vMetalnessMapUv;
#endif
#ifdef USE_ROUGHNESSMAP
	varying vec2 vRoughnessMapUv;
#endif
#ifdef USE_ANISOTROPYMAP
	varying vec2 vAnisotropyMapUv;
#endif
#ifdef USE_CLEARCOATMAP
	varying vec2 vClearcoatMapUv;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	varying vec2 vClearcoatNormalMapUv;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	varying vec2 vClearcoatRoughnessMapUv;
#endif
#ifdef USE_IRIDESCENCEMAP
	varying vec2 vIridescenceMapUv;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	varying vec2 vIridescenceThicknessMapUv;
#endif
#ifdef USE_SHEEN_COLORMAP
	varying vec2 vSheenColorMapUv;
#endif
#ifdef USE_SHEEN_ROUGHNESSMAP
	varying vec2 vSheenRoughnessMapUv;
#endif
#ifdef USE_SPECULARMAP
	varying vec2 vSpecularMapUv;
#endif
#ifdef USE_SPECULAR_COLORMAP
	varying vec2 vSpecularColorMapUv;
#endif
#ifdef USE_SPECULAR_INTENSITYMAP
	varying vec2 vSpecularIntensityMapUv;
#endif
#ifdef USE_TRANSMISSIONMAP
	uniform mat3 transmissionMapTransform;
	varying vec2 vTransmissionMapUv;
#endif
#ifdef USE_THICKNESSMAP
	uniform mat3 thicknessMapTransform;
	varying vec2 vThicknessMapUv;
#endif`,uv_pars_vertex:`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
	varying vec2 vUv;
#endif
#ifdef USE_MAP
	uniform mat3 mapTransform;
	varying vec2 vMapUv;
#endif
#ifdef USE_ALPHAMAP
	uniform mat3 alphaMapTransform;
	varying vec2 vAlphaMapUv;
#endif
#ifdef USE_LIGHTMAP
	uniform mat3 lightMapTransform;
	varying vec2 vLightMapUv;
#endif
#ifdef USE_AOMAP
	uniform mat3 aoMapTransform;
	varying vec2 vAoMapUv;
#endif
#ifdef USE_BUMPMAP
	uniform mat3 bumpMapTransform;
	varying vec2 vBumpMapUv;
#endif
#ifdef USE_NORMALMAP
	uniform mat3 normalMapTransform;
	varying vec2 vNormalMapUv;
#endif
#ifdef USE_DISPLACEMENTMAP
	uniform mat3 displacementMapTransform;
	varying vec2 vDisplacementMapUv;
#endif
#ifdef USE_EMISSIVEMAP
	uniform mat3 emissiveMapTransform;
	varying vec2 vEmissiveMapUv;
#endif
#ifdef USE_METALNESSMAP
	uniform mat3 metalnessMapTransform;
	varying vec2 vMetalnessMapUv;
#endif
#ifdef USE_ROUGHNESSMAP
	uniform mat3 roughnessMapTransform;
	varying vec2 vRoughnessMapUv;
#endif
#ifdef USE_ANISOTROPYMAP
	uniform mat3 anisotropyMapTransform;
	varying vec2 vAnisotropyMapUv;
#endif
#ifdef USE_CLEARCOATMAP
	uniform mat3 clearcoatMapTransform;
	varying vec2 vClearcoatMapUv;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	uniform mat3 clearcoatNormalMapTransform;
	varying vec2 vClearcoatNormalMapUv;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	uniform mat3 clearcoatRoughnessMapTransform;
	varying vec2 vClearcoatRoughnessMapUv;
#endif
#ifdef USE_SHEEN_COLORMAP
	uniform mat3 sheenColorMapTransform;
	varying vec2 vSheenColorMapUv;
#endif
#ifdef USE_SHEEN_ROUGHNESSMAP
	uniform mat3 sheenRoughnessMapTransform;
	varying vec2 vSheenRoughnessMapUv;
#endif
#ifdef USE_IRIDESCENCEMAP
	uniform mat3 iridescenceMapTransform;
	varying vec2 vIridescenceMapUv;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	uniform mat3 iridescenceThicknessMapTransform;
	varying vec2 vIridescenceThicknessMapUv;
#endif
#ifdef USE_SPECULARMAP
	uniform mat3 specularMapTransform;
	varying vec2 vSpecularMapUv;
#endif
#ifdef USE_SPECULAR_COLORMAP
	uniform mat3 specularColorMapTransform;
	varying vec2 vSpecularColorMapUv;
#endif
#ifdef USE_SPECULAR_INTENSITYMAP
	uniform mat3 specularIntensityMapTransform;
	varying vec2 vSpecularIntensityMapUv;
#endif
#ifdef USE_TRANSMISSIONMAP
	uniform mat3 transmissionMapTransform;
	varying vec2 vTransmissionMapUv;
#endif
#ifdef USE_THICKNESSMAP
	uniform mat3 thicknessMapTransform;
	varying vec2 vThicknessMapUv;
#endif`,uv_vertex:`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
	vUv = vec3( uv, 1 ).xy;
#endif
#ifdef USE_MAP
	vMapUv = ( mapTransform * vec3( MAP_UV, 1 ) ).xy;
#endif
#ifdef USE_ALPHAMAP
	vAlphaMapUv = ( alphaMapTransform * vec3( ALPHAMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_LIGHTMAP
	vLightMapUv = ( lightMapTransform * vec3( LIGHTMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_AOMAP
	vAoMapUv = ( aoMapTransform * vec3( AOMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_BUMPMAP
	vBumpMapUv = ( bumpMapTransform * vec3( BUMPMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_NORMALMAP
	vNormalMapUv = ( normalMapTransform * vec3( NORMALMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_DISPLACEMENTMAP
	vDisplacementMapUv = ( displacementMapTransform * vec3( DISPLACEMENTMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_EMISSIVEMAP
	vEmissiveMapUv = ( emissiveMapTransform * vec3( EMISSIVEMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_METALNESSMAP
	vMetalnessMapUv = ( metalnessMapTransform * vec3( METALNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_ROUGHNESSMAP
	vRoughnessMapUv = ( roughnessMapTransform * vec3( ROUGHNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_ANISOTROPYMAP
	vAnisotropyMapUv = ( anisotropyMapTransform * vec3( ANISOTROPYMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_CLEARCOATMAP
	vClearcoatMapUv = ( clearcoatMapTransform * vec3( CLEARCOATMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	vClearcoatNormalMapUv = ( clearcoatNormalMapTransform * vec3( CLEARCOAT_NORMALMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	vClearcoatRoughnessMapUv = ( clearcoatRoughnessMapTransform * vec3( CLEARCOAT_ROUGHNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_IRIDESCENCEMAP
	vIridescenceMapUv = ( iridescenceMapTransform * vec3( IRIDESCENCEMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	vIridescenceThicknessMapUv = ( iridescenceThicknessMapTransform * vec3( IRIDESCENCE_THICKNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SHEEN_COLORMAP
	vSheenColorMapUv = ( sheenColorMapTransform * vec3( SHEEN_COLORMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SHEEN_ROUGHNESSMAP
	vSheenRoughnessMapUv = ( sheenRoughnessMapTransform * vec3( SHEEN_ROUGHNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SPECULARMAP
	vSpecularMapUv = ( specularMapTransform * vec3( SPECULARMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SPECULAR_COLORMAP
	vSpecularColorMapUv = ( specularColorMapTransform * vec3( SPECULAR_COLORMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SPECULAR_INTENSITYMAP
	vSpecularIntensityMapUv = ( specularIntensityMapTransform * vec3( SPECULAR_INTENSITYMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_TRANSMISSIONMAP
	vTransmissionMapUv = ( transmissionMapTransform * vec3( TRANSMISSIONMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_THICKNESSMAP
	vThicknessMapUv = ( thicknessMapTransform * vec3( THICKNESSMAP_UV, 1 ) ).xy;
#endif`,worldpos_vertex:`#if defined( USE_ENVMAP ) || defined( DISTANCE ) || defined ( USE_SHADOWMAP ) || defined ( USE_TRANSMISSION ) || NUM_SPOT_LIGHT_COORDS > 0
	vec4 worldPosition = vec4( transformed, 1.0 );
	#ifdef USE_BATCHING
		worldPosition = batchingMatrix * worldPosition;
	#endif
	#ifdef USE_INSTANCING
		worldPosition = instanceMatrix * worldPosition;
	#endif
	worldPosition = modelMatrix * worldPosition;
#endif`,background_vert:`varying vec2 vUv;
uniform mat3 uvTransform;
void main() {
	vUv = ( uvTransform * vec3( uv, 1 ) ).xy;
	gl_Position = vec4( position.xy, 1.0, 1.0 );
}`,background_frag:`uniform sampler2D t2D;
uniform float backgroundIntensity;
varying vec2 vUv;
void main() {
	vec4 texColor = texture2D( t2D, vUv );
	#ifdef DECODE_VIDEO_TEXTURE
		texColor = vec4( mix( pow( texColor.rgb * 0.9478672986 + vec3( 0.0521327014 ), vec3( 2.4 ) ), texColor.rgb * 0.0773993808, vec3( lessThanEqual( texColor.rgb, vec3( 0.04045 ) ) ) ), texColor.w );
	#endif
	texColor.rgb *= backgroundIntensity;
	gl_FragColor = texColor;
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,backgroundCube_vert:`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
	gl_Position.z = gl_Position.w;
}`,backgroundCube_frag:`#ifdef ENVMAP_TYPE_CUBE
	uniform samplerCube envMap;
#elif defined( ENVMAP_TYPE_CUBE_UV )
	uniform sampler2D envMap;
#endif
uniform float flipEnvMap;
uniform float backgroundBlurriness;
uniform float backgroundIntensity;
uniform mat3 backgroundRotation;
varying vec3 vWorldDirection;
#include <cube_uv_reflection_fragment>
void main() {
	#ifdef ENVMAP_TYPE_CUBE
		vec4 texColor = textureCube( envMap, backgroundRotation * vec3( flipEnvMap * vWorldDirection.x, vWorldDirection.yz ) );
	#elif defined( ENVMAP_TYPE_CUBE_UV )
		vec4 texColor = textureCubeUV( envMap, backgroundRotation * vWorldDirection, backgroundBlurriness );
	#else
		vec4 texColor = vec4( 0.0, 0.0, 0.0, 1.0 );
	#endif
	texColor.rgb *= backgroundIntensity;
	gl_FragColor = texColor;
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,cube_vert:`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
	gl_Position.z = gl_Position.w;
}`,cube_frag:`uniform samplerCube tCube;
uniform float tFlip;
uniform float opacity;
varying vec3 vWorldDirection;
void main() {
	vec4 texColor = textureCube( tCube, vec3( tFlip * vWorldDirection.x, vWorldDirection.yz ) );
	gl_FragColor = texColor;
	gl_FragColor.a *= opacity;
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,depth_vert:`#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
varying vec2 vHighPrecisionZW;
void main() {
	#include <uv_vertex>
	#include <batching_vertex>
	#include <skinbase_vertex>
	#include <morphinstance_vertex>
	#ifdef USE_DISPLACEMENTMAP
		#include <beginnormal_vertex>
		#include <morphnormal_vertex>
		#include <skinnormal_vertex>
	#endif
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vHighPrecisionZW = gl_Position.zw;
}`,depth_frag:`#if DEPTH_PACKING == 3200
	uniform float opacity;
#endif
#include <common>
#include <packing>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
varying vec2 vHighPrecisionZW;
void main() {
	vec4 diffuseColor = vec4( 1.0 );
	#include <clipping_planes_fragment>
	#if DEPTH_PACKING == 3200
		diffuseColor.a = opacity;
	#endif
	#include <map_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <logdepthbuf_fragment>
	#ifdef USE_REVERSED_DEPTH_BUFFER
		float fragCoordZ = vHighPrecisionZW[ 0 ] / vHighPrecisionZW[ 1 ];
	#else
		float fragCoordZ = 0.5 * vHighPrecisionZW[ 0 ] / vHighPrecisionZW[ 1 ] + 0.5;
	#endif
	#if DEPTH_PACKING == 3200
		gl_FragColor = vec4( vec3( 1.0 - fragCoordZ ), opacity );
	#elif DEPTH_PACKING == 3201
		gl_FragColor = packDepthToRGBA( fragCoordZ );
	#elif DEPTH_PACKING == 3202
		gl_FragColor = vec4( packDepthToRGB( fragCoordZ ), 1.0 );
	#elif DEPTH_PACKING == 3203
		gl_FragColor = vec4( packDepthToRG( fragCoordZ ), 0.0, 1.0 );
	#endif
}`,distanceRGBA_vert:`#define DISTANCE
varying vec3 vWorldPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <batching_vertex>
	#include <skinbase_vertex>
	#include <morphinstance_vertex>
	#ifdef USE_DISPLACEMENTMAP
		#include <beginnormal_vertex>
		#include <morphnormal_vertex>
		#include <skinnormal_vertex>
	#endif
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <worldpos_vertex>
	#include <clipping_planes_vertex>
	vWorldPosition = worldPosition.xyz;
}`,distanceRGBA_frag:`#define DISTANCE
uniform vec3 referencePosition;
uniform float nearDistance;
uniform float farDistance;
varying vec3 vWorldPosition;
#include <common>
#include <packing>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <clipping_planes_pars_fragment>
void main () {
	vec4 diffuseColor = vec4( 1.0 );
	#include <clipping_planes_fragment>
	#include <map_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	float dist = length( vWorldPosition - referencePosition );
	dist = ( dist - nearDistance ) / ( farDistance - nearDistance );
	dist = saturate( dist );
	gl_FragColor = packDepthToRGBA( dist );
}`,equirect_vert:`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
}`,equirect_frag:`uniform sampler2D tEquirect;
varying vec3 vWorldDirection;
#include <common>
void main() {
	vec3 direction = normalize( vWorldDirection );
	vec2 sampleUV = equirectUv( direction );
	gl_FragColor = texture2D( tEquirect, sampleUV );
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,linedashed_vert:`uniform float scale;
attribute float lineDistance;
varying float vLineDistance;
#include <common>
#include <uv_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <morphtarget_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	vLineDistance = scale * lineDistance;
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <fog_vertex>
}`,linedashed_frag:`uniform vec3 diffuse;
uniform float opacity;
uniform float dashSize;
uniform float totalSize;
varying float vLineDistance;
#include <common>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <fog_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	if ( mod( vLineDistance, totalSize ) > dashSize ) {
		discard;
	}
	vec3 outgoingLight = vec3( 0.0 );
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	outgoingLight = diffuseColor.rgb;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
}`,meshbasic_vert:`#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <envmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#if defined ( USE_ENVMAP ) || defined ( USE_SKINNING )
		#include <beginnormal_vertex>
		#include <morphnormal_vertex>
		#include <skinbase_vertex>
		#include <skinnormal_vertex>
		#include <defaultnormal_vertex>
	#endif
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <worldpos_vertex>
	#include <envmap_vertex>
	#include <fog_vertex>
}`,meshbasic_frag:`uniform vec3 diffuse;
uniform float opacity;
#ifndef FLAT_SHADED
	varying vec3 vNormal;
#endif
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <envmap_common_pars_fragment>
#include <envmap_pars_fragment>
#include <fog_pars_fragment>
#include <specularmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <specularmap_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	#ifdef USE_LIGHTMAP
		vec4 lightMapTexel = texture2D( lightMap, vLightMapUv );
		reflectedLight.indirectDiffuse += lightMapTexel.rgb * lightMapIntensity * RECIPROCAL_PI;
	#else
		reflectedLight.indirectDiffuse += vec3( 1.0 );
	#endif
	#include <aomap_fragment>
	reflectedLight.indirectDiffuse *= diffuseColor.rgb;
	vec3 outgoingLight = reflectedLight.indirectDiffuse;
	#include <envmap_fragment>
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,meshlambert_vert:`#define LAMBERT
varying vec3 vViewPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <envmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <shadowmap_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vViewPosition = - mvPosition.xyz;
	#include <worldpos_vertex>
	#include <envmap_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
}`,meshlambert_frag:`#define LAMBERT
uniform vec3 diffuse;
uniform vec3 emissive;
uniform float opacity;
#include <common>
#include <packing>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <emissivemap_pars_fragment>
#include <envmap_common_pars_fragment>
#include <envmap_pars_fragment>
#include <fog_pars_fragment>
#include <bsdfs>
#include <lights_pars_begin>
#include <normal_pars_fragment>
#include <lights_lambert_pars_fragment>
#include <shadowmap_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <specularmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	vec3 totalEmissiveRadiance = emissive;
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <specularmap_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	#include <emissivemap_fragment>
	#include <lights_lambert_fragment>
	#include <lights_fragment_begin>
	#include <lights_fragment_maps>
	#include <lights_fragment_end>
	#include <aomap_fragment>
	vec3 outgoingLight = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse + totalEmissiveRadiance;
	#include <envmap_fragment>
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,meshmatcap_vert:`#define MATCAP
varying vec3 vViewPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <color_pars_vertex>
#include <displacementmap_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <fog_vertex>
	vViewPosition = - mvPosition.xyz;
}`,meshmatcap_frag:`#define MATCAP
uniform vec3 diffuse;
uniform float opacity;
uniform sampler2D matcap;
varying vec3 vViewPosition;
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <fog_pars_fragment>
#include <normal_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	vec3 viewDir = normalize( vViewPosition );
	vec3 x = normalize( vec3( viewDir.z, 0.0, - viewDir.x ) );
	vec3 y = cross( viewDir, x );
	vec2 uv = vec2( dot( x, normal ), dot( y, normal ) ) * 0.495 + 0.5;
	#ifdef USE_MATCAP
		vec4 matcapColor = texture2D( matcap, uv );
	#else
		vec4 matcapColor = vec4( vec3( mix( 0.2, 0.8, uv.y ) ), 1.0 );
	#endif
	vec3 outgoingLight = diffuseColor.rgb * matcapColor.rgb;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,meshnormal_vert:`#define NORMAL
#if defined( FLAT_SHADED ) || defined( USE_BUMPMAP ) || defined( USE_NORMALMAP_TANGENTSPACE )
	varying vec3 vViewPosition;
#endif
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphinstance_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
#if defined( FLAT_SHADED ) || defined( USE_BUMPMAP ) || defined( USE_NORMALMAP_TANGENTSPACE )
	vViewPosition = - mvPosition.xyz;
#endif
}`,meshnormal_frag:`#define NORMAL
uniform float opacity;
#if defined( FLAT_SHADED ) || defined( USE_BUMPMAP ) || defined( USE_NORMALMAP_TANGENTSPACE )
	varying vec3 vViewPosition;
#endif
#include <packing>
#include <uv_pars_fragment>
#include <normal_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( 0.0, 0.0, 0.0, opacity );
	#include <clipping_planes_fragment>
	#include <logdepthbuf_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	gl_FragColor = vec4( packNormalToRGB( normal ), diffuseColor.a );
	#ifdef OPAQUE
		gl_FragColor.a = 1.0;
	#endif
}`,meshphong_vert:`#define PHONG
varying vec3 vViewPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <envmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <shadowmap_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphinstance_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vViewPosition = - mvPosition.xyz;
	#include <worldpos_vertex>
	#include <envmap_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
}`,meshphong_frag:`#define PHONG
uniform vec3 diffuse;
uniform vec3 emissive;
uniform vec3 specular;
uniform float shininess;
uniform float opacity;
#include <common>
#include <packing>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <emissivemap_pars_fragment>
#include <envmap_common_pars_fragment>
#include <envmap_pars_fragment>
#include <fog_pars_fragment>
#include <bsdfs>
#include <lights_pars_begin>
#include <normal_pars_fragment>
#include <lights_phong_pars_fragment>
#include <shadowmap_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <specularmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	vec3 totalEmissiveRadiance = emissive;
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <specularmap_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	#include <emissivemap_fragment>
	#include <lights_phong_fragment>
	#include <lights_fragment_begin>
	#include <lights_fragment_maps>
	#include <lights_fragment_end>
	#include <aomap_fragment>
	vec3 outgoingLight = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse + reflectedLight.directSpecular + reflectedLight.indirectSpecular + totalEmissiveRadiance;
	#include <envmap_fragment>
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,meshphysical_vert:`#define STANDARD
varying vec3 vViewPosition;
#ifdef USE_TRANSMISSION
	varying vec3 vWorldPosition;
#endif
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <shadowmap_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vViewPosition = - mvPosition.xyz;
	#include <worldpos_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
#ifdef USE_TRANSMISSION
	vWorldPosition = worldPosition.xyz;
#endif
}`,meshphysical_frag:`#define STANDARD
#ifdef PHYSICAL
	#define IOR
	#define USE_SPECULAR
#endif
uniform vec3 diffuse;
uniform vec3 emissive;
uniform float roughness;
uniform float metalness;
uniform float opacity;
#ifdef IOR
	uniform float ior;
#endif
#ifdef USE_SPECULAR
	uniform float specularIntensity;
	uniform vec3 specularColor;
	#ifdef USE_SPECULAR_COLORMAP
		uniform sampler2D specularColorMap;
	#endif
	#ifdef USE_SPECULAR_INTENSITYMAP
		uniform sampler2D specularIntensityMap;
	#endif
#endif
#ifdef USE_CLEARCOAT
	uniform float clearcoat;
	uniform float clearcoatRoughness;
#endif
#ifdef USE_DISPERSION
	uniform float dispersion;
#endif
#ifdef USE_IRIDESCENCE
	uniform float iridescence;
	uniform float iridescenceIOR;
	uniform float iridescenceThicknessMinimum;
	uniform float iridescenceThicknessMaximum;
#endif
#ifdef USE_SHEEN
	uniform vec3 sheenColor;
	uniform float sheenRoughness;
	#ifdef USE_SHEEN_COLORMAP
		uniform sampler2D sheenColorMap;
	#endif
	#ifdef USE_SHEEN_ROUGHNESSMAP
		uniform sampler2D sheenRoughnessMap;
	#endif
#endif
#ifdef USE_ANISOTROPY
	uniform vec2 anisotropyVector;
	#ifdef USE_ANISOTROPYMAP
		uniform sampler2D anisotropyMap;
	#endif
#endif
varying vec3 vViewPosition;
#include <common>
#include <packing>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <emissivemap_pars_fragment>
#include <iridescence_fragment>
#include <cube_uv_reflection_fragment>
#include <envmap_common_pars_fragment>
#include <envmap_physical_pars_fragment>
#include <fog_pars_fragment>
#include <lights_pars_begin>
#include <normal_pars_fragment>
#include <lights_physical_pars_fragment>
#include <transmission_pars_fragment>
#include <shadowmap_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <clearcoat_pars_fragment>
#include <iridescence_pars_fragment>
#include <roughnessmap_pars_fragment>
#include <metalnessmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	vec3 totalEmissiveRadiance = emissive;
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <roughnessmap_fragment>
	#include <metalnessmap_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	#include <clearcoat_normal_fragment_begin>
	#include <clearcoat_normal_fragment_maps>
	#include <emissivemap_fragment>
	#include <lights_physical_fragment>
	#include <lights_fragment_begin>
	#include <lights_fragment_maps>
	#include <lights_fragment_end>
	#include <aomap_fragment>
	vec3 totalDiffuse = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse;
	vec3 totalSpecular = reflectedLight.directSpecular + reflectedLight.indirectSpecular;
	#include <transmission_fragment>
	vec3 outgoingLight = totalDiffuse + totalSpecular + totalEmissiveRadiance;
	#ifdef USE_SHEEN
		float sheenEnergyComp = 1.0 - 0.157 * max3( material.sheenColor );
		outgoingLight = outgoingLight * sheenEnergyComp + sheenSpecularDirect + sheenSpecularIndirect;
	#endif
	#ifdef USE_CLEARCOAT
		float dotNVcc = saturate( dot( geometryClearcoatNormal, geometryViewDir ) );
		vec3 Fcc = F_Schlick( material.clearcoatF0, material.clearcoatF90, dotNVcc );
		outgoingLight = outgoingLight * ( 1.0 - material.clearcoat * Fcc ) + ( clearcoatSpecularDirect + clearcoatSpecularIndirect ) * material.clearcoat;
	#endif
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,meshtoon_vert:`#define TOON
varying vec3 vViewPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <shadowmap_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vViewPosition = - mvPosition.xyz;
	#include <worldpos_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
}`,meshtoon_frag:`#define TOON
uniform vec3 diffuse;
uniform vec3 emissive;
uniform float opacity;
#include <common>
#include <packing>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <emissivemap_pars_fragment>
#include <gradientmap_pars_fragment>
#include <fog_pars_fragment>
#include <bsdfs>
#include <lights_pars_begin>
#include <normal_pars_fragment>
#include <lights_toon_pars_fragment>
#include <shadowmap_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	vec3 totalEmissiveRadiance = emissive;
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	#include <emissivemap_fragment>
	#include <lights_toon_fragment>
	#include <lights_fragment_begin>
	#include <lights_fragment_maps>
	#include <lights_fragment_end>
	#include <aomap_fragment>
	vec3 outgoingLight = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse + totalEmissiveRadiance;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,points_vert:`uniform float size;
uniform float scale;
#include <common>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <morphtarget_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
#ifdef USE_POINTS_UV
	varying vec2 vUv;
	uniform mat3 uvTransform;
#endif
void main() {
	#ifdef USE_POINTS_UV
		vUv = ( uvTransform * vec3( uv, 1 ) ).xy;
	#endif
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <project_vertex>
	gl_PointSize = size;
	#ifdef USE_SIZEATTENUATION
		bool isPerspective = isPerspectiveMatrix( projectionMatrix );
		if ( isPerspective ) gl_PointSize *= ( scale / - mvPosition.z );
	#endif
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <worldpos_vertex>
	#include <fog_vertex>
}`,points_frag:`uniform vec3 diffuse;
uniform float opacity;
#include <common>
#include <color_pars_fragment>
#include <map_particle_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <fog_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	vec3 outgoingLight = vec3( 0.0 );
	#include <logdepthbuf_fragment>
	#include <map_particle_fragment>
	#include <color_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	outgoingLight = diffuseColor.rgb;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
}`,shadow_vert:`#include <common>
#include <batching_pars_vertex>
#include <fog_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <shadowmap_pars_vertex>
void main() {
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphinstance_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <worldpos_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
}`,shadow_frag:`uniform vec3 color;
uniform float opacity;
#include <common>
#include <packing>
#include <fog_pars_fragment>
#include <bsdfs>
#include <lights_pars_begin>
#include <logdepthbuf_pars_fragment>
#include <shadowmap_pars_fragment>
#include <shadowmask_pars_fragment>
void main() {
	#include <logdepthbuf_fragment>
	gl_FragColor = vec4( color, opacity * ( 1.0 - getShadowMask() ) );
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
}`,sprite_vert:`uniform float rotation;
uniform vec2 center;
#include <common>
#include <uv_pars_vertex>
#include <fog_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	vec4 mvPosition = modelViewMatrix[ 3 ];
	vec2 scale = vec2( length( modelMatrix[ 0 ].xyz ), length( modelMatrix[ 1 ].xyz ) );
	#ifndef USE_SIZEATTENUATION
		bool isPerspective = isPerspectiveMatrix( projectionMatrix );
		if ( isPerspective ) scale *= - mvPosition.z;
	#endif
	vec2 alignedPosition = ( position.xy - ( center - vec2( 0.5 ) ) ) * scale;
	vec2 rotatedPosition;
	rotatedPosition.x = cos( rotation ) * alignedPosition.x - sin( rotation ) * alignedPosition.y;
	rotatedPosition.y = sin( rotation ) * alignedPosition.x + cos( rotation ) * alignedPosition.y;
	mvPosition.xy += rotatedPosition;
	gl_Position = projectionMatrix * mvPosition;
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <fog_vertex>
}`,sprite_frag:`uniform vec3 diffuse;
uniform float opacity;
#include <common>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <fog_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	vec3 outgoingLight = vec3( 0.0 );
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	outgoingLight = diffuseColor.rgb;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
}`},Re={common:{diffuse:{value:new He(16777215)},opacity:{value:1},map:{value:null},mapTransform:{value:new lt},alphaMap:{value:null},alphaMapTransform:{value:new lt},alphaTest:{value:0}},specularmap:{specularMap:{value:null},specularMapTransform:{value:new lt}},envmap:{envMap:{value:null},envMapRotation:{value:new lt},flipEnvMap:{value:-1},reflectivity:{value:1},ior:{value:1.5},refractionRatio:{value:.98}},aomap:{aoMap:{value:null},aoMapIntensity:{value:1},aoMapTransform:{value:new lt}},lightmap:{lightMap:{value:null},lightMapIntensity:{value:1},lightMapTransform:{value:new lt}},bumpmap:{bumpMap:{value:null},bumpMapTransform:{value:new lt},bumpScale:{value:1}},normalmap:{normalMap:{value:null},normalMapTransform:{value:new lt},normalScale:{value:new ge(1,1)}},displacementmap:{displacementMap:{value:null},displacementMapTransform:{value:new lt},displacementScale:{value:1},displacementBias:{value:0}},emissivemap:{emissiveMap:{value:null},emissiveMapTransform:{value:new lt}},metalnessmap:{metalnessMap:{value:null},metalnessMapTransform:{value:new lt}},roughnessmap:{roughnessMap:{value:null},roughnessMapTransform:{value:new lt}},gradientmap:{gradientMap:{value:null}},fog:{fogDensity:{value:25e-5},fogNear:{value:1},fogFar:{value:2e3},fogColor:{value:new He(16777215)}},lights:{ambientLightColor:{value:[]},lightProbe:{value:[]},directionalLights:{value:[],properties:{direction:{},color:{}}},directionalLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},directionalShadowMap:{value:[]},directionalShadowMatrix:{value:[]},spotLights:{value:[],properties:{color:{},position:{},direction:{},distance:{},coneCos:{},penumbraCos:{},decay:{}}},spotLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},spotLightMap:{value:[]},spotShadowMap:{value:[]},spotLightMatrix:{value:[]},pointLights:{value:[],properties:{color:{},position:{},decay:{},distance:{}}},pointLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{},shadowCameraNear:{},shadowCameraFar:{}}},pointShadowMap:{value:[]},pointShadowMatrix:{value:[]},hemisphereLights:{value:[],properties:{direction:{},skyColor:{},groundColor:{}}},rectAreaLights:{value:[],properties:{color:{},position:{},width:{},height:{}}},ltc_1:{value:null},ltc_2:{value:null}},points:{diffuse:{value:new He(16777215)},opacity:{value:1},size:{value:1},scale:{value:1},map:{value:null},alphaMap:{value:null},alphaMapTransform:{value:new lt},alphaTest:{value:0},uvTransform:{value:new lt}},sprite:{diffuse:{value:new He(16777215)},opacity:{value:1},center:{value:new ge(.5,.5)},rotation:{value:0},map:{value:null},mapTransform:{value:new lt},alphaMap:{value:null},alphaMapTransform:{value:new lt},alphaTest:{value:0}}},Ri={basic:{uniforms:vn([Re.common,Re.specularmap,Re.envmap,Re.aomap,Re.lightmap,Re.fog]),vertexShader:dt.meshbasic_vert,fragmentShader:dt.meshbasic_frag},lambert:{uniforms:vn([Re.common,Re.specularmap,Re.envmap,Re.aomap,Re.lightmap,Re.emissivemap,Re.bumpmap,Re.normalmap,Re.displacementmap,Re.fog,Re.lights,{emissive:{value:new He(0)}}]),vertexShader:dt.meshlambert_vert,fragmentShader:dt.meshlambert_frag},phong:{uniforms:vn([Re.common,Re.specularmap,Re.envmap,Re.aomap,Re.lightmap,Re.emissivemap,Re.bumpmap,Re.normalmap,Re.displacementmap,Re.fog,Re.lights,{emissive:{value:new He(0)},specular:{value:new He(1118481)},shininess:{value:30}}]),vertexShader:dt.meshphong_vert,fragmentShader:dt.meshphong_frag},standard:{uniforms:vn([Re.common,Re.envmap,Re.aomap,Re.lightmap,Re.emissivemap,Re.bumpmap,Re.normalmap,Re.displacementmap,Re.roughnessmap,Re.metalnessmap,Re.fog,Re.lights,{emissive:{value:new He(0)},roughness:{value:1},metalness:{value:0},envMapIntensity:{value:1}}]),vertexShader:dt.meshphysical_vert,fragmentShader:dt.meshphysical_frag},toon:{uniforms:vn([Re.common,Re.aomap,Re.lightmap,Re.emissivemap,Re.bumpmap,Re.normalmap,Re.displacementmap,Re.gradientmap,Re.fog,Re.lights,{emissive:{value:new He(0)}}]),vertexShader:dt.meshtoon_vert,fragmentShader:dt.meshtoon_frag},matcap:{uniforms:vn([Re.common,Re.bumpmap,Re.normalmap,Re.displacementmap,Re.fog,{matcap:{value:null}}]),vertexShader:dt.meshmatcap_vert,fragmentShader:dt.meshmatcap_frag},points:{uniforms:vn([Re.points,Re.fog]),vertexShader:dt.points_vert,fragmentShader:dt.points_frag},dashed:{uniforms:vn([Re.common,Re.fog,{scale:{value:1},dashSize:{value:1},totalSize:{value:2}}]),vertexShader:dt.linedashed_vert,fragmentShader:dt.linedashed_frag},depth:{uniforms:vn([Re.common,Re.displacementmap]),vertexShader:dt.depth_vert,fragmentShader:dt.depth_frag},normal:{uniforms:vn([Re.common,Re.bumpmap,Re.normalmap,Re.displacementmap,{opacity:{value:1}}]),vertexShader:dt.meshnormal_vert,fragmentShader:dt.meshnormal_frag},sprite:{uniforms:vn([Re.sprite,Re.fog]),vertexShader:dt.sprite_vert,fragmentShader:dt.sprite_frag},background:{uniforms:{uvTransform:{value:new lt},t2D:{value:null},backgroundIntensity:{value:1}},vertexShader:dt.background_vert,fragmentShader:dt.background_frag},backgroundCube:{uniforms:{envMap:{value:null},flipEnvMap:{value:-1},backgroundBlurriness:{value:0},backgroundIntensity:{value:1},backgroundRotation:{value:new lt}},vertexShader:dt.backgroundCube_vert,fragmentShader:dt.backgroundCube_frag},cube:{uniforms:{tCube:{value:null},tFlip:{value:-1},opacity:{value:1}},vertexShader:dt.cube_vert,fragmentShader:dt.cube_frag},equirect:{uniforms:{tEquirect:{value:null}},vertexShader:dt.equirect_vert,fragmentShader:dt.equirect_frag},distanceRGBA:{uniforms:vn([Re.common,Re.displacementmap,{referencePosition:{value:new R},nearDistance:{value:1},farDistance:{value:1e3}}]),vertexShader:dt.distanceRGBA_vert,fragmentShader:dt.distanceRGBA_frag},shadow:{uniforms:vn([Re.lights,Re.fog,{color:{value:new He(0)},opacity:{value:1}}]),vertexShader:dt.shadow_vert,fragmentShader:dt.shadow_frag}};Ri.physical={uniforms:vn([Ri.standard.uniforms,{clearcoat:{value:0},clearcoatMap:{value:null},clearcoatMapTransform:{value:new lt},clearcoatNormalMap:{value:null},clearcoatNormalMapTransform:{value:new lt},clearcoatNormalScale:{value:new ge(1,1)},clearcoatRoughness:{value:0},clearcoatRoughnessMap:{value:null},clearcoatRoughnessMapTransform:{value:new lt},dispersion:{value:0},iridescence:{value:0},iridescenceMap:{value:null},iridescenceMapTransform:{value:new lt},iridescenceIOR:{value:1.3},iridescenceThicknessMinimum:{value:100},iridescenceThicknessMaximum:{value:400},iridescenceThicknessMap:{value:null},iridescenceThicknessMapTransform:{value:new lt},sheen:{value:0},sheenColor:{value:new He(0)},sheenColorMap:{value:null},sheenColorMapTransform:{value:new lt},sheenRoughness:{value:1},sheenRoughnessMap:{value:null},sheenRoughnessMapTransform:{value:new lt},transmission:{value:0},transmissionMap:{value:null},transmissionMapTransform:{value:new lt},transmissionSamplerSize:{value:new ge},transmissionSamplerMap:{value:null},thickness:{value:0},thicknessMap:{value:null},thicknessMapTransform:{value:new lt},attenuationDistance:{value:0},attenuationColor:{value:new He(0)},specularColor:{value:new He(1,1,1)},specularColorMap:{value:null},specularColorMapTransform:{value:new lt},specularIntensity:{value:1},specularIntensityMap:{value:null},specularIntensityMapTransform:{value:new lt},anisotropyVector:{value:new ge},anisotropyMap:{value:null},anisotropyMapTransform:{value:new lt}}]),vertexShader:dt.meshphysical_vert,fragmentShader:dt.meshphysical_frag};var ic={r:0,b:0,g:0},es=new tn,kg=new qe;function Hg(i,e,t,n,r,s,a){let o=new He(0),h,c,u=s===!0?0:1,l=null,d=0,p=null;function f(m){let x=m.isScene===!0?m.background:null;return x&&x.isTexture&&(x=(m.backgroundBlurriness>0?t:e).get(x)),x}function g(m,x){m.getRGB(ic,vu(i)),n.buffers.color.setClear(ic.r,ic.g,ic.b,x,a)}return{getClearColor:function(){return o},setClearColor:function(m,x=1){o.set(m),u=x,g(o,u)},getClearAlpha:function(){return u},setClearAlpha:function(m){u=m,g(o,u)},render:function(m){let x=!1,v=f(m);v===null?g(o,u):v&&v.isColor&&(g(v,1),x=!0);let y=i.xr.getEnvironmentBlendMode();y==="additive"?n.buffers.color.setClear(0,0,0,1,a):y==="alpha-blend"&&n.buffers.color.setClear(0,0,0,0,a),(i.autoClear||x)&&(n.buffers.depth.setTest(!0),n.buffers.depth.setMask(!0),n.buffers.color.setMask(!0),i.clear(i.autoClearColor,i.autoClearDepth,i.autoClearStencil))},addToRenderList:function(m,x){let v=f(x);v&&(v.isCubeTexture||v.mapping===qa)?(c===void 0&&(c=new et(new qi(1,1,1),new Ct({name:"BackgroundCubeMaterial",uniforms:Qr(Ri.backgroundCube.uniforms),vertexShader:Ri.backgroundCube.vertexShader,fragmentShader:Ri.backgroundCube.fragmentShader,side:Yt,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),c.geometry.deleteAttribute("normal"),c.geometry.deleteAttribute("uv"),c.onBeforeRender=function(y,S,w){this.matrixWorld.copyPosition(w.matrixWorld)},Object.defineProperty(c.material,"envMap",{get:function(){return this.uniforms.envMap.value}}),r.update(c)),es.copy(x.backgroundRotation),es.x*=-1,es.y*=-1,es.z*=-1,v.isCubeTexture&&v.isRenderTargetTexture===!1&&(es.y*=-1,es.z*=-1),c.material.uniforms.envMap.value=v,c.material.uniforms.flipEnvMap.value=v.isCubeTexture&&v.isRenderTargetTexture===!1?-1:1,c.material.uniforms.backgroundBlurriness.value=x.backgroundBlurriness,c.material.uniforms.backgroundIntensity.value=x.backgroundIntensity,c.material.uniforms.backgroundRotation.value.setFromMatrix4(kg.makeRotationFromEuler(es)),c.material.toneMapped=yt.getTransfer(v.colorSpace)!==Mt,l===v&&d===v.version&&p===i.toneMapping||(c.material.needsUpdate=!0,l=v,d=v.version,p=i.toneMapping),c.layers.enableAll(),m.unshift(c,c.geometry,c.material,0,0,null)):v&&v.isTexture&&(h===void 0&&(h=new et(new Nt(2,2),new Ct({name:"BackgroundMaterial",uniforms:Qr(Ri.background.uniforms),vertexShader:Ri.background.vertexShader,fragmentShader:Ri.background.fragmentShader,side:ii,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),h.geometry.deleteAttribute("normal"),Object.defineProperty(h.material,"map",{get:function(){return this.uniforms.t2D.value}}),r.update(h)),h.material.uniforms.t2D.value=v,h.material.uniforms.backgroundIntensity.value=x.backgroundIntensity,h.material.toneMapped=yt.getTransfer(v.colorSpace)!==Mt,v.matrixAutoUpdate===!0&&v.updateMatrix(),h.material.uniforms.uvTransform.value.copy(v.matrix),l===v&&d===v.version&&p===i.toneMapping||(h.material.needsUpdate=!0,l=v,d=v.version,p=i.toneMapping),h.layers.enableAll(),m.unshift(h,h.geometry,h.material,0,0,null))},dispose:function(){c!==void 0&&(c.geometry.dispose(),c.material.dispose(),c=void 0),h!==void 0&&(h.geometry.dispose(),h.material.dispose(),h=void 0)}}}function Gg(i,e){let t=i.getParameter(i.MAX_VERTEX_ATTRIBS),n={},r=c(null),s=r,a=!1;function o(x){return i.bindVertexArray(x)}function h(x){return i.deleteVertexArray(x)}function c(x){let v=[],y=[],S=[];for(let w=0;w<t;w++)v[w]=0,y[w]=0,S[w]=0;return{geometry:null,program:null,wireframe:!1,newAttributes:v,enabledAttributes:y,attributeDivisors:S,object:x,attributes:{},index:null}}function u(){let x=s.newAttributes;for(let v=0,y=x.length;v<y;v++)x[v]=0}function l(x){d(x,0)}function d(x,v){let y=s.newAttributes,S=s.enabledAttributes,w=s.attributeDivisors;y[x]=1,S[x]===0&&(i.enableVertexAttribArray(x),S[x]=1),w[x]!==v&&(i.vertexAttribDivisor(x,v),w[x]=v)}function p(){let x=s.newAttributes,v=s.enabledAttributes;for(let y=0,S=v.length;y<S;y++)v[y]!==x[y]&&(i.disableVertexAttribArray(y),v[y]=0)}function f(x,v,y,S,w,I,N){N===!0?i.vertexAttribIPointer(x,v,y,w,I):i.vertexAttribPointer(x,v,y,S,w,I)}function g(){m(),a=!0,s!==r&&(s=r,o(s.object))}function m(){r.geometry=null,r.program=null,r.wireframe=!1}return{setup:function(x,v,y,S,w){let I=!1,N=(function(F,L,H){let $=H.wireframe===!0,W=n[F.id];W===void 0&&(W={},n[F.id]=W);let ne=W[L.id];ne===void 0&&(ne={},W[L.id]=ne);let j=ne[$];return j===void 0&&(j=c(i.createVertexArray()),ne[$]=j),j})(S,y,v);s!==N&&(s=N,o(s.object)),I=(function(F,L,H,$){let W=s.attributes,ne=L.attributes,j=0,re=H.getAttributes();for(let Y in re)if(re[Y].location>=0){let he=W[Y],se=ne[Y];if(se===void 0&&(Y==="instanceMatrix"&&F.instanceMatrix&&(se=F.instanceMatrix),Y==="instanceColor"&&F.instanceColor&&(se=F.instanceColor)),he===void 0||he.attribute!==se||se&&he.data!==se.data)return!0;j++}return s.attributesNum!==j||s.index!==$})(x,S,y,w),I&&(function(F,L,H,$){let W={},ne=L.attributes,j=0,re=H.getAttributes();for(let Y in re)if(re[Y].location>=0){let he=ne[Y];he===void 0&&(Y==="instanceMatrix"&&F.instanceMatrix&&(he=F.instanceMatrix),Y==="instanceColor"&&F.instanceColor&&(he=F.instanceColor));let se={};se.attribute=he,he&&he.data&&(se.data=he.data),W[Y]=se,j++}s.attributes=W,s.attributesNum=j,s.index=$})(x,S,y,w),w!==null&&e.update(w,i.ELEMENT_ARRAY_BUFFER),(I||a)&&(a=!1,(function(F,L,H,$){u();let W=$.attributes,ne=H.getAttributes(),j=L.defaultAttributeValues;for(let re in ne){let Y=ne[re];if(Y.location>=0){let he=W[re];if(he===void 0&&(re==="instanceMatrix"&&F.instanceMatrix&&(he=F.instanceMatrix),re==="instanceColor"&&F.instanceColor&&(he=F.instanceColor)),he!==void 0){let se=he.normalized,be=he.itemSize,ze=e.get(he);if(ze===void 0)continue;let Fe=ze.buffer,De=ze.type,ce=ze.bytesPerElement,de=De===i.INT||De===i.UNSIGNED_INT||he.gpuType===Yl;if(he.isInterleavedBufferAttribute){let le=he.data,Be=le.stride,Je=he.offset;if(le.isInstancedInterleavedBuffer){for(let C=0;C<Y.locationSize;C++)d(Y.location+C,le.meshPerAttribute);F.isInstancedMesh!==!0&&$._maxInstanceCount===void 0&&($._maxInstanceCount=le.meshPerAttribute*le.count)}else for(let C=0;C<Y.locationSize;C++)l(Y.location+C);i.bindBuffer(i.ARRAY_BUFFER,Fe);for(let C=0;C<Y.locationSize;C++)f(Y.location+C,be/Y.locationSize,De,se,Be*ce,(Je+be/Y.locationSize*C)*ce,de)}else{if(he.isInstancedBufferAttribute){for(let le=0;le<Y.locationSize;le++)d(Y.location+le,he.meshPerAttribute);F.isInstancedMesh!==!0&&$._maxInstanceCount===void 0&&($._maxInstanceCount=he.meshPerAttribute*he.count)}else for(let le=0;le<Y.locationSize;le++)l(Y.location+le);i.bindBuffer(i.ARRAY_BUFFER,Fe);for(let le=0;le<Y.locationSize;le++)f(Y.location+le,be/Y.locationSize,De,se,be*ce,be/Y.locationSize*le*ce,de)}}else if(j!==void 0){let se=j[re];if(se!==void 0)switch(se.length){case 2:i.vertexAttrib2fv(Y.location,se);break;case 3:i.vertexAttrib3fv(Y.location,se);break;case 4:i.vertexAttrib4fv(Y.location,se);break;default:i.vertexAttrib1fv(Y.location,se)}}}}p()})(x,v,y,S),w!==null&&i.bindBuffer(i.ELEMENT_ARRAY_BUFFER,e.get(w).buffer))},reset:g,resetDefaultState:m,dispose:function(){g();for(let x in n){let v=n[x];for(let y in v){let S=v[y];for(let w in S)h(S[w].object),delete S[w];delete v[y]}delete n[x]}},releaseStatesOfGeometry:function(x){if(n[x.id]===void 0)return;let v=n[x.id];for(let y in v){let S=v[y];for(let w in S)h(S[w].object),delete S[w];delete v[y]}delete n[x.id]},releaseStatesOfProgram:function(x){for(let v in n){let y=n[v];if(y[x.id]===void 0)continue;let S=y[x.id];for(let w in S)h(S[w].object),delete S[w];delete y[x.id]}},initAttributes:u,enableAttribute:l,disableUnusedAttributes:p}}function Vg(i,e,t){let n;function r(s,a,o){o!==0&&(i.drawArraysInstanced(n,s,a,o),t.update(a,n,o))}this.setMode=function(s){n=s},this.render=function(s,a){i.drawArrays(n,s,a),t.update(a,n,1)},this.renderInstances=r,this.renderMultiDraw=function(s,a,o){if(o===0)return;e.get("WEBGL_multi_draw").multiDrawArraysWEBGL(n,s,0,a,0,o);let h=0;for(let c=0;c<o;c++)h+=a[c];t.update(h,n,1)},this.renderMultiDrawInstances=function(s,a,o,h){if(o===0)return;let c=e.get("WEBGL_multi_draw");if(c===null)for(let u=0;u<s.length;u++)r(s[u],a[u],h[u]);else{c.multiDrawArraysInstancedWEBGL(n,s,0,a,0,h,0,o);let u=0;for(let l=0;l<o;l++)u+=a[l]*h[l];t.update(u,n,1)}}}function Wg(i,e,t,n){let r;function s(d){if(d==="highp"){if(i.getShaderPrecisionFormat(i.VERTEX_SHADER,i.HIGH_FLOAT).precision>0&&i.getShaderPrecisionFormat(i.FRAGMENT_SHADER,i.HIGH_FLOAT).precision>0)return"highp";d="mediump"}return d==="mediump"&&i.getShaderPrecisionFormat(i.VERTEX_SHADER,i.MEDIUM_FLOAT).precision>0&&i.getShaderPrecisionFormat(i.FRAGMENT_SHADER,i.MEDIUM_FLOAT).precision>0?"mediump":"lowp"}let a=t.precision!==void 0?t.precision:"highp",o=s(a);o!==a&&(console.warn("THREE.WebGLRenderer:",a,"not supported, using",o,"instead."),a=o);let h=t.logarithmicDepthBuffer===!0,c=t.reversedDepthBuffer===!0&&e.has("EXT_clip_control"),u=i.getParameter(i.MAX_TEXTURE_IMAGE_UNITS),l=i.getParameter(i.MAX_VERTEX_TEXTURE_IMAGE_UNITS);return{isWebGL2:!0,getMaxAnisotropy:function(){if(r!==void 0)return r;if(e.has("EXT_texture_filter_anisotropic")===!0){let d=e.get("EXT_texture_filter_anisotropic");r=i.getParameter(d.MAX_TEXTURE_MAX_ANISOTROPY_EXT)}else r=0;return r},getMaxPrecision:s,textureFormatReadable:function(d){return d===si||n.convert(d)===i.getParameter(i.IMPLEMENTATION_COLOR_READ_FORMAT)},textureTypeReadable:function(d){let p=d===js&&(e.has("EXT_color_buffer_half_float")||e.has("EXT_color_buffer_float"));return!(d!==Ai&&n.convert(d)!==i.getParameter(i.IMPLEMENTATION_COLOR_READ_TYPE)&&d!==ri&&!p)},precision:a,logarithmicDepthBuffer:h,reversedDepthBuffer:c,maxTextures:u,maxVertexTextures:l,maxTextureSize:i.getParameter(i.MAX_TEXTURE_SIZE),maxCubemapSize:i.getParameter(i.MAX_CUBE_MAP_TEXTURE_SIZE),maxAttributes:i.getParameter(i.MAX_VERTEX_ATTRIBS),maxVertexUniforms:i.getParameter(i.MAX_VERTEX_UNIFORM_VECTORS),maxVaryings:i.getParameter(i.MAX_VARYING_VECTORS),maxFragmentUniforms:i.getParameter(i.MAX_FRAGMENT_UNIFORM_VECTORS),vertexTextures:l>0,maxSamples:i.getParameter(i.MAX_SAMPLES)}}function Xg(i){let e=this,t=null,n=0,r=!1,s=!1,a=new yi,o=new lt,h={value:null,needsUpdate:!1};function c(u,l,d,p){let f=u!==null?u.length:0,g=null;if(f!==0){if(g=h.value,p!==!0||g===null){let m=d+4*f,x=l.matrixWorldInverse;o.getNormalMatrix(x),(g===null||g.length<m)&&(g=new Float32Array(m));for(let v=0,y=d;v!==f;++v,y+=4)a.copy(u[v]).applyMatrix4(x,o),a.normal.toArray(g,y),g[y+3]=a.constant}h.value=g,h.needsUpdate=!0}return e.numPlanes=f,e.numIntersection=0,g}this.uniform=h,this.numPlanes=0,this.numIntersection=0,this.init=function(u,l){let d=u.length!==0||l||n!==0||r;return r=l,n=u.length,d},this.beginShadows=function(){s=!0,c(null)},this.endShadows=function(){s=!1},this.setGlobalState=function(u,l){t=c(u,l,0)},this.setState=function(u,l,d){let p=u.clippingPlanes,f=u.clipIntersection,g=u.clipShadows,m=i.get(u);if(!r||p===null||p.length===0||s&&!g)s?c(null):(function(){h.value!==t&&(h.value=t,h.needsUpdate=n>0),e.numPlanes=n,e.numIntersection=0})();else{let x=s?0:n,v=4*x,y=m.clippingState||null;h.value=y,y=c(p,l,v,d);for(let S=0;S!==v;++S)y[S]=t[S];m.clippingState=y,this.numIntersection=f?this.numPlanes:0,this.numPlanes+=x}}}function jg(i){let e=new WeakMap;function t(r,s){return s===Xl?r.mapping=Ws:s===jl&&(r.mapping=Jr),r}function n(r){let s=r.target;s.removeEventListener("dispose",n);let a=e.get(s);a!==void 0&&(e.delete(s),a.dispose())}return{get:function(r){if(r&&r.isTexture){let s=r.mapping;if(s===Xl||s===jl){if(e.has(r))return t(e.get(r).texture,r.mapping);{let a=r.image;if(a&&a.height>0){let o=new sl(a.height);return o.fromEquirectangularTexture(i,r),e.set(r,o),r.addEventListener("dispose",n),t(o.texture,r.mapping)}return null}}}return r},dispose:function(){e=new WeakMap}}}var Af=[.125,.215,.35,.446,.526,.582],Ka=20,Mu=new Ti,Rf=new He,bu=null,Su=0,Tu=0,Eu=!1,ns=(1+Math.sqrt(5))/2,Ys=1/ns,Cf=[new R(-ns,Ys,0),new R(ns,Ys,0),new R(-Ys,0,ns),new R(Ys,0,ns),new R(0,ns,-Ys),new R(0,ns,Ys),new R(-1,1,-1),new R(1,1,-1),new R(-1,1,1),new R(1,1,1)],qg=new R,Zs=class{constructor(e){this._renderer=e,this._pingPongRenderTarget=null,this._lodMax=0,this._cubeSize=0,this._lodPlanes=[],this._sizeLods=[],this._sigmas=[],this._blurMaterial=null,this._cubemapMaterial=null,this._equirectMaterial=null,this._compileMaterial(this._blurMaterial)}fromScene(e,t=0,n=.1,r=100,s={}){let{size:a=256,position:o=qg}=s;bu=this._renderer.getRenderTarget(),Su=this._renderer.getActiveCubeFace(),Tu=this._renderer.getActiveMipmapLevel(),Eu=this._renderer.xr.enabled,this._renderer.xr.enabled=!1,this._setSize(a);let h=this._allocateTargets();return h.depthBuffer=!0,this._sceneToCubeUV(e,n,r,h,o),t>0&&this._blur(h,0,0,t),this._applyPMREM(h),this._cleanup(h),h}fromEquirectangular(e,t=null){return this._fromTexture(e,t)}fromCubemap(e,t=null){return this._fromTexture(e,t)}compileCubemapShader(){this._cubemapMaterial===null&&(this._cubemapMaterial=Lf(),this._compileMaterial(this._cubemapMaterial))}compileEquirectangularShader(){this._equirectMaterial===null&&(this._equirectMaterial=If(),this._compileMaterial(this._equirectMaterial))}dispose(){this._dispose(),this._cubemapMaterial!==null&&this._cubemapMaterial.dispose(),this._equirectMaterial!==null&&this._equirectMaterial.dispose()}_setSize(e){this._lodMax=Math.floor(Math.log2(e)),this._cubeSize=Math.pow(2,this._lodMax)}_dispose(){this._blurMaterial!==null&&this._blurMaterial.dispose(),this._pingPongRenderTarget!==null&&this._pingPongRenderTarget.dispose();for(let e=0;e<this._lodPlanes.length;e++)this._lodPlanes[e].dispose()}_cleanup(e){this._renderer.setRenderTarget(bu,Su,Tu),this._renderer.xr.enabled=Eu,e.scissorTest=!1,rc(e,0,0,e.width,e.height)}_fromTexture(e,t){e.mapping===Ws||e.mapping===Jr?this._setSize(e.image.length===0?16:e.image[0].width||e.image[0].image.width):this._setSize(e.image.width/4),bu=this._renderer.getRenderTarget(),Su=this._renderer.getActiveCubeFace(),Tu=this._renderer.getActiveMipmapLevel(),Eu=this._renderer.xr.enabled,this._renderer.xr.enabled=!1;let n=t||this._allocateTargets();return this._textureToCubeUV(e,n),this._applyPMREM(n),this._cleanup(n),n}_allocateTargets(){let e=3*Math.max(this._cubeSize,112),t=4*this._cubeSize,n={magFilter:Si,minFilter:Si,generateMipmaps:!1,type:js,format:si,colorSpace:Vr,depthBuffer:!1},r=Pf(e,t,n);if(this._pingPongRenderTarget===null||this._pingPongRenderTarget.width!==e||this._pingPongRenderTarget.height!==t){this._pingPongRenderTarget!==null&&this._dispose(),this._pingPongRenderTarget=Pf(e,t,n);let{_lodMax:s}=this;({sizeLods:this._sizeLods,lodPlanes:this._lodPlanes,sigmas:this._sigmas}=(function(a){let o=[],h=[],c=[],u=a,l=a-4+1+Af.length;for(let d=0;d<l;d++){let p=Math.pow(2,u);h.push(p);let f=1/p;d>a-4?f=Af[d-a+4-1]:d===0&&(f=0),c.push(f);let g=1/(p-2),m=-g,x=1+g,v=[m,m,x,m,x,x,m,m,x,x,m,x],y=6,S=6,w=3,I=2,N=1,F=new Float32Array(w*S*y),L=new Float32Array(I*S*y),H=new Float32Array(N*S*y);for(let W=0;W<y;W++){let ne=W%3*2/3-1,j=W>2?0:-1,re=[ne,j,0,ne+2/3,j,0,ne+2/3,j+1,0,ne,j,0,ne+2/3,j+1,0,ne,j+1,0];F.set(re,w*S*W),L.set(v,I*S*W);let Y=[W,W,W,W,W,W];H.set(Y,N*S*W)}let $=new ct;$.setAttribute("position",new st(F,w)),$.setAttribute("uv",new st(L,I)),$.setAttribute("faceIndex",new st(H,N)),o.push($),u>4&&u--}return{lodPlanes:o,sizeLods:h,sigmas:c}})(s)),this._blurMaterial=(function(a,o,h){let c=new Float32Array(Ka),u=new R(0,1,0);return new Ct({name:"SphericalGaussianBlur",defines:{n:Ka,CUBEUV_TEXEL_WIDTH:1/o,CUBEUV_TEXEL_HEIGHT:1/h,CUBEUV_MAX_MIP:`${a}.0`},uniforms:{envMap:{value:null},samples:{value:1},weights:{value:c},latitudinal:{value:!1},dTheta:{value:0},mipInt:{value:0},poleAxis:{value:u}},vertexShader:Nu(),fragmentShader:`

			precision mediump float;
			precision mediump int;

			varying vec3 vOutputDirection;

			uniform sampler2D envMap;
			uniform int samples;
			uniform float weights[ n ];
			uniform bool latitudinal;
			uniform float dTheta;
			uniform float mipInt;
			uniform vec3 poleAxis;

			#define ENVMAP_TYPE_CUBE_UV
			#include <cube_uv_reflection_fragment>

			vec3 getSample( float theta, vec3 axis ) {

				float cosTheta = cos( theta );
				// Rodrigues' axis-angle rotation
				vec3 sampleDirection = vOutputDirection * cosTheta
					+ cross( axis, vOutputDirection ) * sin( theta )
					+ axis * dot( axis, vOutputDirection ) * ( 1.0 - cosTheta );

				return bilinearCubeUV( envMap, sampleDirection, mipInt );

			}

			void main() {

				vec3 axis = latitudinal ? poleAxis : cross( poleAxis, vOutputDirection );

				if ( all( equal( axis, vec3( 0.0 ) ) ) ) {

					axis = vec3( vOutputDirection.z, 0.0, - vOutputDirection.x );

				}

				axis = normalize( axis );

				gl_FragColor = vec4( 0.0, 0.0, 0.0, 1.0 );
				gl_FragColor.rgb += weights[ 0 ] * getSample( 0.0, axis );

				for ( int i = 1; i < n; i++ ) {

					if ( i >= samples ) {

						break;

					}

					float theta = dTheta * float( i );
					gl_FragColor.rgb += weights[ i ] * getSample( -1.0 * theta, axis );
					gl_FragColor.rgb += weights[ i ] * getSample( theta, axis );

				}

			}
		`,blending:wi,depthTest:!1,depthWrite:!1})})(s,e,t)}return r}_compileMaterial(e){let t=new et(this._lodPlanes[0],e);this._renderer.compile(t,Mu)}_sceneToCubeUV(e,t,n,r,s){let a=new an(90,1,t,n),o=[1,-1,1,1,1,1],h=[1,1,1,-1,-1,-1],c=this._renderer,u=c.autoClear,l=c.toneMapping;c.getClearColor(Rf),c.toneMapping=Ki,c.autoClear=!1,c.state.buffers.depth.getReversed()&&(c.setRenderTarget(r),c.clearDepth(),c.setRenderTarget(null));let d=new Ht({name:"PMREM.Background",side:Yt,depthWrite:!1,depthTest:!1}),p=new et(new qi,d),f=!1,g=e.background;g?g.isColor&&(d.color.copy(g),e.background=null,f=!0):(d.color.copy(Rf),f=!0);for(let m=0;m<6;m++){let x=m%3;x===0?(a.up.set(0,o[m],0),a.position.set(s.x,s.y,s.z),a.lookAt(s.x+h[m],s.y,s.z)):x===1?(a.up.set(0,0,o[m]),a.position.set(s.x,s.y,s.z),a.lookAt(s.x,s.y+h[m],s.z)):(a.up.set(0,o[m],0),a.position.set(s.x,s.y,s.z),a.lookAt(s.x,s.y,s.z+h[m]));let v=this._cubeSize;rc(r,x*v,m>2?v:0,v,v),c.setRenderTarget(r),f&&c.render(p,a),c.render(e,a)}p.geometry.dispose(),p.material.dispose(),c.toneMapping=l,c.autoClear=u,e.background=g}_textureToCubeUV(e,t){let n=this._renderer,r=e.mapping===Ws||e.mapping===Jr;r?(this._cubemapMaterial===null&&(this._cubemapMaterial=Lf()),this._cubemapMaterial.uniforms.flipEnvMap.value=e.isRenderTargetTexture===!1?-1:1):this._equirectMaterial===null&&(this._equirectMaterial=If());let s=r?this._cubemapMaterial:this._equirectMaterial,a=new et(this._lodPlanes[0],s);s.uniforms.envMap.value=e;let o=this._cubeSize;rc(t,0,0,3*o,2*o),n.setRenderTarget(t),n.render(a,Mu)}_applyPMREM(e){let t=this._renderer,n=t.autoClear;t.autoClear=!1;let r=this._lodPlanes.length;for(let s=1;s<r;s++){let a=Math.sqrt(this._sigmas[s]*this._sigmas[s]-this._sigmas[s-1]*this._sigmas[s-1]),o=Cf[(r-s-1)%Cf.length];this._blur(e,s-1,s,a,o)}t.autoClear=n}_blur(e,t,n,r,s){let a=this._pingPongRenderTarget;this._halfBlur(e,a,t,n,r,"latitudinal",s),this._halfBlur(a,e,n,n,r,"longitudinal",s)}_halfBlur(e,t,n,r,s,a,o){let h=this._renderer,c=this._blurMaterial;a!=="latitudinal"&&a!=="longitudinal"&&console.error("blur direction must be either latitudinal or longitudinal!");let u=new et(this._lodPlanes[r],c),l=c.uniforms,d=this._sizeLods[n]-1,p=isFinite(s)?Math.PI/(2*d):2*Math.PI/39,f=s/p,g=isFinite(s)?1+Math.floor(3*f):Ka;g>Ka&&console.warn(`sigmaRadians, ${s}, is too large and will clip, as it requested ${g} samples when the maximum is set to 20`);let m=[],x=0;for(let S=0;S<Ka;++S){let w=S/f,I=Math.exp(-w*w/2);m.push(I),S===0?x+=I:S<g&&(x+=2*I)}for(let S=0;S<m.length;S++)m[S]=m[S]/x;l.envMap.value=e.texture,l.samples.value=g,l.weights.value=m,l.latitudinal.value=a==="latitudinal",o&&(l.poleAxis.value=o);let{_lodMax:v}=this;l.dTheta.value=p,l.mipInt.value=v-n;let y=this._sizeLods[r];rc(t,3*y*(r>v-4?r-v+4:0),4*(this._cubeSize-y),3*y,2*y),h.setRenderTarget(t),h.render(u,Mu)}};function Pf(i,e,t){let n=new mn(i,e,t);return n.texture.mapping=qa,n.texture.name="PMREM.cubeUv",n.scissorTest=!0,n}function rc(i,e,t,n,r){i.viewport.set(e,t,n,r),i.scissor.set(e,t,n,r)}function If(){return new Ct({name:"EquirectangularToCubeUV",uniforms:{envMap:{value:null}},vertexShader:Nu(),fragmentShader:`

			precision mediump float;
			precision mediump int;

			varying vec3 vOutputDirection;

			uniform sampler2D envMap;

			#include <common>

			void main() {

				vec3 outputDirection = normalize( vOutputDirection );
				vec2 uv = equirectUv( outputDirection );

				gl_FragColor = vec4( texture2D ( envMap, uv ).rgb, 1.0 );

			}
		`,blending:wi,depthTest:!1,depthWrite:!1})}function Lf(){return new Ct({name:"CubemapToCubeUV",uniforms:{envMap:{value:null},flipEnvMap:{value:-1}},vertexShader:Nu(),fragmentShader:`

			precision mediump float;
			precision mediump int;

			uniform float flipEnvMap;

			varying vec3 vOutputDirection;

			uniform samplerCube envMap;

			void main() {

				gl_FragColor = textureCube( envMap, vec3( flipEnvMap * vOutputDirection.x, vOutputDirection.yz ) );

			}
		`,blending:wi,depthTest:!1,depthWrite:!1})}function Nu(){return`

		precision mediump float;
		precision mediump int;

		attribute float faceIndex;

		varying vec3 vOutputDirection;

		// RH coordinate system; PMREM face-indexing convention
		vec3 getDirection( vec2 uv, float face ) {

			uv = 2.0 * uv - 1.0;

			vec3 direction = vec3( uv, 1.0 );

			if ( face == 0.0 ) {

				direction = direction.zyx; // ( 1, v, u ) pos x

			} else if ( face == 1.0 ) {

				direction = direction.xzy;
				direction.xz *= -1.0; // ( -u, 1, -v ) pos y

			} else if ( face == 2.0 ) {

				direction.x *= -1.0; // ( -u, v, 1 ) pos z

			} else if ( face == 3.0 ) {

				direction = direction.zyx;
				direction.xz *= -1.0; // ( -1, v, -u ) neg x

			} else if ( face == 4.0 ) {

				direction = direction.xzy;
				direction.xy *= -1.0; // ( -u, -1, v ) neg y

			} else if ( face == 5.0 ) {

				direction.z *= -1.0; // ( u, v, -1 ) neg z

			}

			return direction;

		}

		void main() {

			vOutputDirection = getDirection( uv, faceIndex );
			gl_Position = vec4( position, 1.0 );

		}
	`}function Yg(i){let e=new WeakMap,t=null;function n(r){let s=r.target;s.removeEventListener("dispose",n);let a=e.get(s);a!==void 0&&(e.delete(s),a.dispose())}return{get:function(r){if(r&&r.isTexture){let s=r.mapping,a=s===Xl||s===jl,o=s===Ws||s===Jr;if(a||o){let h=e.get(r),c=h!==void 0?h.texture.pmremVersion:0;if(r.isRenderTargetTexture&&r.pmremVersion!==c)return t===null&&(t=new Zs(i)),h=a?t.fromEquirectangular(r,h):t.fromCubemap(r,h),h.texture.pmremVersion=r.pmremVersion,e.set(r,h),h.texture;if(h!==void 0)return h.texture;{let u=r.image;return a&&u&&u.height>0||o&&u&&(function(l){let d=0,p=6;for(let f=0;f<p;f++)l[f]!==void 0&&d++;return d===p})(u)?(t===null&&(t=new Zs(i)),h=a?t.fromEquirectangular(r):t.fromCubemap(r),h.texture.pmremVersion=r.pmremVersion,e.set(r,h),r.addEventListener("dispose",n),h.texture):null}}}return r},dispose:function(){e=new WeakMap,t!==null&&(t.dispose(),t=null)}}}function Jg(i){let e={};function t(n){if(e[n]!==void 0)return e[n];let r;switch(n){case"WEBGL_depth_texture":r=i.getExtension("WEBGL_depth_texture")||i.getExtension("MOZ_WEBGL_depth_texture")||i.getExtension("WEBKIT_WEBGL_depth_texture");break;case"EXT_texture_filter_anisotropic":r=i.getExtension("EXT_texture_filter_anisotropic")||i.getExtension("MOZ_EXT_texture_filter_anisotropic")||i.getExtension("WEBKIT_EXT_texture_filter_anisotropic");break;case"WEBGL_compressed_texture_s3tc":r=i.getExtension("WEBGL_compressed_texture_s3tc")||i.getExtension("MOZ_WEBGL_compressed_texture_s3tc")||i.getExtension("WEBKIT_WEBGL_compressed_texture_s3tc");break;case"WEBGL_compressed_texture_pvrtc":r=i.getExtension("WEBGL_compressed_texture_pvrtc")||i.getExtension("WEBKIT_WEBGL_compressed_texture_pvrtc");break;default:r=i.getExtension(n)}return e[n]=r,r}return{has:function(n){return t(n)!==null},init:function(){t("EXT_color_buffer_float"),t("WEBGL_clip_cull_distance"),t("OES_texture_float_linear"),t("EXT_color_buffer_half_float"),t("WEBGL_multisampled_render_to_texture"),t("WEBGL_render_shared_exponent")},get:function(n){let r=t(n);return r===null&&Ls("THREE.WebGLRenderer: "+n+" extension not supported."),r}}}function Zg(i,e,t,n){let r={},s=new WeakMap;function a(h){let c=h.target;c.index!==null&&e.remove(c.index);for(let l in c.attributes)e.remove(c.attributes[l]);c.removeEventListener("dispose",a),delete r[c.id];let u=s.get(c);u&&(e.remove(u),s.delete(c)),n.releaseStatesOfGeometry(c),c.isInstancedBufferGeometry===!0&&delete c._maxInstanceCount,t.memory.geometries--}function o(h){let c=[],u=h.index,l=h.attributes.position,d=0;if(u!==null){let g=u.array;d=u.version;for(let m=0,x=g.length;m<x;m+=3){let v=g[m+0],y=g[m+1],S=g[m+2];c.push(v,y,y,S,S,v)}}else{if(l===void 0)return;{let g=l.array;d=l.version;for(let m=0,x=g.length/3-1;m<x;m+=3){let v=m+0,y=m+1,S=m+2;c.push(v,y,y,S,S,v)}}}let p=new(gu(c)?Ca:Ra)(c,1);p.version=d;let f=s.get(h);f&&e.remove(f),s.set(h,p)}return{get:function(h,c){return r[c.id]===!0||(c.addEventListener("dispose",a),r[c.id]=!0,t.memory.geometries++),c},update:function(h){let c=h.attributes;for(let u in c)e.update(c[u],i.ARRAY_BUFFER)},getWireframeAttribute:function(h){let c=s.get(h);if(c){let u=h.index;u!==null&&c.version<u.version&&o(h)}else o(h);return s.get(h)}}}function Kg(i,e,t){let n,r,s;function a(o,h,c){c!==0&&(i.drawElementsInstanced(n,h,r,o*s,c),t.update(h,n,c))}this.setMode=function(o){n=o},this.setIndex=function(o){r=o.type,s=o.bytesPerElement},this.render=function(o,h){i.drawElements(n,h,r,o*s),t.update(h,n,1)},this.renderInstances=a,this.renderMultiDraw=function(o,h,c){if(c===0)return;e.get("WEBGL_multi_draw").multiDrawElementsWEBGL(n,h,0,r,o,0,c);let u=0;for(let l=0;l<c;l++)u+=h[l];t.update(u,n,1)},this.renderMultiDrawInstances=function(o,h,c,u){if(c===0)return;let l=e.get("WEBGL_multi_draw");if(l===null)for(let d=0;d<o.length;d++)a(o[d]/s,h[d],u[d]);else{l.multiDrawElementsInstancedWEBGL(n,h,0,r,o,0,u,0,c);let d=0;for(let p=0;p<c;p++)d+=h[p]*u[p];t.update(d,n,1)}}}function $g(i){let e={frame:0,calls:0,triangles:0,points:0,lines:0};return{memory:{geometries:0,textures:0},render:e,programs:null,autoReset:!0,reset:function(){e.calls=0,e.triangles=0,e.points=0,e.lines=0},update:function(t,n,r){switch(e.calls++,n){case i.TRIANGLES:e.triangles+=r*(t/3);break;case i.LINES:e.lines+=r*(t/2);break;case i.LINE_STRIP:e.lines+=r*(t-1);break;case i.LINE_LOOP:e.lines+=r*t;break;case i.POINTS:e.points+=r*t;break;default:console.error("THREE.WebGLInfo: Unknown draw mode:",n)}}}}function Qg(i,e,t){let n=new WeakMap,r=new bt;return{update:function(s,a,o){let h=s.morphTargetInfluences,c=a.morphAttributes.position||a.morphAttributes.normal||a.morphAttributes.color,u=c!==void 0?c.length:0,l=n.get(a);if(l===void 0||l.count!==u){let F=function(){I.dispose(),n.delete(a),a.removeEventListener("dispose",F)};l!==void 0&&l.texture.dispose();let d=a.morphAttributes.position!==void 0,p=a.morphAttributes.normal!==void 0,f=a.morphAttributes.color!==void 0,g=a.morphAttributes.position||[],m=a.morphAttributes.normal||[],x=a.morphAttributes.color||[],v=0;d===!0&&(v=1),p===!0&&(v=2),f===!0&&(v=3);let y=a.attributes.position.count*v,S=1;y>e.maxTextureSize&&(S=Math.ceil(y/e.maxTextureSize),y=e.maxTextureSize);let w=new Float32Array(y*S*4*u),I=new Aa(w,y,S,u);I.type=ri,I.needsUpdate=!0;let N=4*v;for(let L=0;L<u;L++){let H=g[L],$=m[L],W=x[L],ne=y*S*4*L;for(let j=0;j<H.count;j++){let re=j*N;d===!0&&(r.fromBufferAttribute(H,j),w[ne+re+0]=r.x,w[ne+re+1]=r.y,w[ne+re+2]=r.z,w[ne+re+3]=0),p===!0&&(r.fromBufferAttribute($,j),w[ne+re+4]=r.x,w[ne+re+5]=r.y,w[ne+re+6]=r.z,w[ne+re+7]=0),f===!0&&(r.fromBufferAttribute(W,j),w[ne+re+8]=r.x,w[ne+re+9]=r.y,w[ne+re+10]=r.z,w[ne+re+11]=W.itemSize===4?r.w:1)}}l={count:u,texture:I,size:new ge(y,S)},n.set(a,l),a.addEventListener("dispose",F)}if(s.isInstancedMesh===!0&&s.morphTexture!==null)o.getUniforms().setValue(i,"morphTexture",s.morphTexture,t);else{let d=0;for(let f=0;f<h.length;f++)d+=h[f];let p=a.morphTargetsRelative?1:1-d;o.getUniforms().setValue(i,"morphTargetBaseInfluence",p),o.getUniforms().setValue(i,"morphTargetInfluences",h)}o.getUniforms().setValue(i,"morphTargetsTexture",l.texture,t),o.getUniforms().setValue(i,"morphTargetsTextureSize",l.size)}}}function ev(i,e,t,n){let r=new WeakMap;function s(a){let o=a.target;o.removeEventListener("dispose",s),t.remove(o.instanceMatrix),o.instanceColor!==null&&t.remove(o.instanceColor)}return{update:function(a){let o=n.render.frame,h=a.geometry,c=e.get(a,h);if(r.get(c)!==o&&(e.update(c),r.set(c,o)),a.isInstancedMesh&&(a.hasEventListener("dispose",s)===!1&&a.addEventListener("dispose",s),r.get(a)!==o&&(t.update(a.instanceMatrix,i.ARRAY_BUFFER),a.instanceColor!==null&&t.update(a.instanceColor,i.ARRAY_BUFFER),r.set(a,o))),a.isSkinnedMesh){let u=a.skeleton;r.get(u)!==o&&(u.update(),r.set(u,o))}return c},dispose:function(){r=new WeakMap}}}var Kf=new fn,Df=new Ia(1,1),$f=new Aa,Qf=new il,em=new Pa,Uf=[],Nf=[],Ff=new Float32Array(16),Bf=new Float32Array(9),Of=new Float32Array(4);function Ks(i,e,t){let n=i[0];if(n<=0||n>0)return i;let r=e*t,s=Uf[r];if(s===void 0&&(s=new Float32Array(r),Uf[r]=s),e!==0){n.toArray(s,0);for(let a=1,o=0;a!==e;++a)o+=t,i[a].toArray(s,o)}return s}function Jt(i,e){if(i.length!==e.length)return!1;for(let t=0,n=i.length;t<n;t++)if(i[t]!==e[t])return!1;return!0}function Zt(i,e){for(let t=0,n=e.length;t<n;t++)i[t]=e[t]}function oc(i,e){let t=Nf[e];t===void 0&&(t=new Int32Array(e),Nf[e]=t);for(let n=0;n!==e;++n)t[n]=i.allocateTextureUnit();return t}function tv(i,e){let t=this.cache;t[0]!==e&&(i.uniform1f(this.addr,e),t[0]=e)}function nv(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y||(i.uniform2f(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(Jt(t,e))return;i.uniform2fv(this.addr,e),Zt(t,e)}}function iv(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z||(i.uniform3f(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else if(e.r!==void 0)t[0]===e.r&&t[1]===e.g&&t[2]===e.b||(i.uniform3f(this.addr,e.r,e.g,e.b),t[0]=e.r,t[1]=e.g,t[2]=e.b);else{if(Jt(t,e))return;i.uniform3fv(this.addr,e),Zt(t,e)}}function rv(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z&&t[3]===e.w||(i.uniform4f(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(Jt(t,e))return;i.uniform4fv(this.addr,e),Zt(t,e)}}function sv(i,e){let t=this.cache,n=e.elements;if(n===void 0){if(Jt(t,e))return;i.uniformMatrix2fv(this.addr,!1,e),Zt(t,e)}else{if(Jt(t,n))return;Of.set(n),i.uniformMatrix2fv(this.addr,!1,Of),Zt(t,n)}}function av(i,e){let t=this.cache,n=e.elements;if(n===void 0){if(Jt(t,e))return;i.uniformMatrix3fv(this.addr,!1,e),Zt(t,e)}else{if(Jt(t,n))return;Bf.set(n),i.uniformMatrix3fv(this.addr,!1,Bf),Zt(t,n)}}function ov(i,e){let t=this.cache,n=e.elements;if(n===void 0){if(Jt(t,e))return;i.uniformMatrix4fv(this.addr,!1,e),Zt(t,e)}else{if(Jt(t,n))return;Ff.set(n),i.uniformMatrix4fv(this.addr,!1,Ff),Zt(t,n)}}function lv(i,e){let t=this.cache;t[0]!==e&&(i.uniform1i(this.addr,e),t[0]=e)}function cv(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y||(i.uniform2i(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(Jt(t,e))return;i.uniform2iv(this.addr,e),Zt(t,e)}}function hv(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z||(i.uniform3i(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else{if(Jt(t,e))return;i.uniform3iv(this.addr,e),Zt(t,e)}}function uv(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z&&t[3]===e.w||(i.uniform4i(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(Jt(t,e))return;i.uniform4iv(this.addr,e),Zt(t,e)}}function dv(i,e){let t=this.cache;t[0]!==e&&(i.uniform1ui(this.addr,e),t[0]=e)}function pv(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y||(i.uniform2ui(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(Jt(t,e))return;i.uniform2uiv(this.addr,e),Zt(t,e)}}function fv(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z||(i.uniform3ui(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else{if(Jt(t,e))return;i.uniform3uiv(this.addr,e),Zt(t,e)}}function mv(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z&&t[3]===e.w||(i.uniform4ui(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(Jt(t,e))return;i.uniform4uiv(this.addr,e),Zt(t,e)}}function gv(i,e,t){let n=this.cache,r=t.allocateTextureUnit(),s;n[0]!==r&&(i.uniform1i(this.addr,r),n[0]=r),this.type===i.SAMPLER_2D_SHADOW?(Df.compareFunction=pu,s=Df):s=Kf,t.setTexture2D(e||s,r)}function vv(i,e,t){let n=this.cache,r=t.allocateTextureUnit();n[0]!==r&&(i.uniform1i(this.addr,r),n[0]=r),t.setTexture3D(e||Qf,r)}function xv(i,e,t){let n=this.cache,r=t.allocateTextureUnit();n[0]!==r&&(i.uniform1i(this.addr,r),n[0]=r),t.setTextureCube(e||em,r)}function yv(i,e,t){let n=this.cache,r=t.allocateTextureUnit();n[0]!==r&&(i.uniform1i(this.addr,r),n[0]=r),t.setTexture2DArray(e||$f,r)}function _v(i,e){i.uniform1fv(this.addr,e)}function Mv(i,e){let t=Ks(e,this.size,2);i.uniform2fv(this.addr,t)}function bv(i,e){let t=Ks(e,this.size,3);i.uniform3fv(this.addr,t)}function Sv(i,e){let t=Ks(e,this.size,4);i.uniform4fv(this.addr,t)}function Tv(i,e){let t=Ks(e,this.size,4);i.uniformMatrix2fv(this.addr,!1,t)}function Ev(i,e){let t=Ks(e,this.size,9);i.uniformMatrix3fv(this.addr,!1,t)}function wv(i,e){let t=Ks(e,this.size,16);i.uniformMatrix4fv(this.addr,!1,t)}function Av(i,e){i.uniform1iv(this.addr,e)}function Rv(i,e){i.uniform2iv(this.addr,e)}function Cv(i,e){i.uniform3iv(this.addr,e)}function Pv(i,e){i.uniform4iv(this.addr,e)}function Iv(i,e){i.uniform1uiv(this.addr,e)}function Lv(i,e){i.uniform2uiv(this.addr,e)}function Dv(i,e){i.uniform3uiv(this.addr,e)}function Uv(i,e){i.uniform4uiv(this.addr,e)}function Nv(i,e,t){let n=this.cache,r=e.length,s=oc(t,r);Jt(n,s)||(i.uniform1iv(this.addr,s),Zt(n,s));for(let a=0;a!==r;++a)t.setTexture2D(e[a]||Kf,s[a])}function Fv(i,e,t){let n=this.cache,r=e.length,s=oc(t,r);Jt(n,s)||(i.uniform1iv(this.addr,s),Zt(n,s));for(let a=0;a!==r;++a)t.setTexture3D(e[a]||Qf,s[a])}function Bv(i,e,t){let n=this.cache,r=e.length,s=oc(t,r);Jt(n,s)||(i.uniform1iv(this.addr,s),Zt(n,s));for(let a=0;a!==r;++a)t.setTextureCube(e[a]||em,s[a])}function Ov(i,e,t){let n=this.cache,r=e.length,s=oc(t,r);Jt(n,s)||(i.uniform1iv(this.addr,s),Zt(n,s));for(let a=0;a!==r;++a)t.setTexture2DArray(e[a]||$f,s[a])}var Au=class{constructor(e,t,n){this.id=e,this.addr=n,this.cache=[],this.type=t.type,this.setValue=(function(r){switch(r){case 5126:return tv;case 35664:return nv;case 35665:return iv;case 35666:return rv;case 35674:return sv;case 35675:return av;case 35676:return ov;case 5124:case 35670:return lv;case 35667:case 35671:return cv;case 35668:case 35672:return hv;case 35669:case 35673:return uv;case 5125:return dv;case 36294:return pv;case 36295:return fv;case 36296:return mv;case 35678:case 36198:case 36298:case 36306:case 35682:return gv;case 35679:case 36299:case 36307:return vv;case 35680:case 36300:case 36308:case 36293:return xv;case 36289:case 36303:case 36311:case 36292:return yv}})(t.type)}},Ru=class{constructor(e,t,n){this.id=e,this.addr=n,this.cache=[],this.type=t.type,this.size=t.size,this.setValue=(function(r){switch(r){case 5126:return _v;case 35664:return Mv;case 35665:return bv;case 35666:return Sv;case 35674:return Tv;case 35675:return Ev;case 35676:return wv;case 5124:case 35670:return Av;case 35667:case 35671:return Rv;case 35668:case 35672:return Cv;case 35669:case 35673:return Pv;case 5125:return Iv;case 36294:return Lv;case 36295:return Dv;case 36296:return Uv;case 35678:case 36198:case 36298:case 36306:case 35682:return Nv;case 35679:case 36299:case 36307:return Fv;case 35680:case 36300:case 36308:case 36293:return Bv;case 36289:case 36303:case 36311:case 36292:return Ov}})(t.type)}},Cu=class{constructor(e){this.id=e,this.seq=[],this.map={}}setValue(e,t,n){let r=this.seq;for(let s=0,a=r.length;s!==a;++s){let o=r[s];o.setValue(e,t[o.id],n)}}},wu=/(\w+)(\])?(\[|\.)?/g;function zf(i,e){i.seq.push(e),i.map[e.id]=e}function zv(i,e,t){let n=i.name,r=n.length;for(wu.lastIndex=0;;){let s=wu.exec(n),a=wu.lastIndex,o=s[1],h=s[2]==="]",c=s[3];if(h&&(o|=0),c===void 0||c==="["&&a+2===r){zf(t,c===void 0?new Au(o,i,e):new Ru(o,i,e));break}{let u=t.map[o];u===void 0&&(u=new Cu(o),zf(t,u)),t=u}}}var Js=class{constructor(e,t){this.seq=[],this.map={};let n=e.getProgramParameter(t,e.ACTIVE_UNIFORMS);for(let r=0;r<n;++r){let s=e.getActiveUniform(t,r);zv(s,e.getUniformLocation(t,s.name),this)}}setValue(e,t,n,r){let s=this.map[t];s!==void 0&&s.setValue(e,n,r)}setOptional(e,t,n){let r=t[n];r!==void 0&&this.setValue(e,n,r)}static upload(e,t,n,r){for(let s=0,a=t.length;s!==a;++s){let o=t[s],h=n[o.id];h.needsUpdate!==!1&&o.setValue(e,h.value,r)}}static seqWithValue(e,t){let n=[];for(let r=0,s=e.length;r!==s;++r){let a=e[r];a.id in t&&n.push(a)}return n}};function kf(i,e,t){let n=i.createShader(e);return i.shaderSource(n,t),i.compileShader(n),n}var kv=0,Hf=new lt;function Gf(i,e,t){let n=i.getShaderParameter(e,i.COMPILE_STATUS),r=(i.getShaderInfoLog(e)||"").trim();if(n&&r==="")return"";let s=/ERROR: 0:(\d+)/.exec(r);if(s){let a=parseInt(s[1]);return t.toUpperCase()+`

`+r+`

`+(function(o,h){let c=o.split(`
`),u=[],l=Math.max(h-6,0),d=Math.min(h+6,c.length);for(let p=l;p<d;p++){let f=p+1;u.push(`${f===h?">":" "} ${f}: ${c[p]}`)}return u.join(`
`)})(i.getShaderSource(e),a)}return r}function Hv(i,e){let t=(function(n){yt._getMatrix(Hf,yt.workingColorSpace,n);let r=`mat3( ${Hf.elements.map(s=>s.toFixed(4))} )`;switch(yt.getTransfer(n)){case Ea:return[r,"LinearTransferOETF"];case Mt:return[r,"sRGBTransferOETF"];default:return console.warn("THREE.WebGLProgram: Unsupported color space: ",n),[r,"LinearTransferOETF"]}})(e);return[`vec4 ${i}( vec4 value ) {`,`	return ${t[1]}( vec4( value.rgb * ${t[0]}, value.a ) );`,"}"].join(`
`)}function Gv(i,e){let t;switch(e){case $p:t="Linear";break;case Qp:t="Reinhard";break;case ef:t="Cineon";break;case Wl:t="ACESFilmic";break;case nf:t="AgX";break;case rf:t="Neutral";break;case tf:t="Custom";break;default:console.warn("THREE.WebGLProgram: Unsupported toneMapping:",e),t="Linear"}return"vec3 "+i+"( vec3 color ) { return "+t+"ToneMapping( color ); }"}var sc=new R;function Vv(){return yt.getLuminanceCoefficients(sc),["float luminance( const in vec3 rgb ) {",`	const vec3 weights = vec3( ${sc.x.toFixed(4)}, ${sc.y.toFixed(4)}, ${sc.z.toFixed(4)} );`,"	return dot( weights, rgb );","}"].join(`
`)}function $a(i){return i!==""}function Vf(i,e){let t=e.numSpotLightShadows+e.numSpotLightMaps-e.numSpotLightShadowsWithMaps;return i.replace(/NUM_DIR_LIGHTS/g,e.numDirLights).replace(/NUM_SPOT_LIGHTS/g,e.numSpotLights).replace(/NUM_SPOT_LIGHT_MAPS/g,e.numSpotLightMaps).replace(/NUM_SPOT_LIGHT_COORDS/g,t).replace(/NUM_RECT_AREA_LIGHTS/g,e.numRectAreaLights).replace(/NUM_POINT_LIGHTS/g,e.numPointLights).replace(/NUM_HEMI_LIGHTS/g,e.numHemiLights).replace(/NUM_DIR_LIGHT_SHADOWS/g,e.numDirLightShadows).replace(/NUM_SPOT_LIGHT_SHADOWS_WITH_MAPS/g,e.numSpotLightShadowsWithMaps).replace(/NUM_SPOT_LIGHT_SHADOWS/g,e.numSpotLightShadows).replace(/NUM_POINT_LIGHT_SHADOWS/g,e.numPointLightShadows)}function Wf(i,e){return i.replace(/NUM_CLIPPING_PLANES/g,e.numClippingPlanes).replace(/UNION_CLIPPING_PLANES/g,e.numClippingPlanes-e.numClipIntersection)}var Wv=/^[ \t]*#include +<([\w\d./]+)>/gm;function Pu(i){return i.replace(Wv,jv)}var Xv=new Map;function jv(i,e){let t=dt[e];if(t===void 0){let n=Xv.get(e);if(n===void 0)throw new Error("Can not resolve #include <"+e+">");t=dt[n],console.warn('THREE.WebGLRenderer: Shader chunk "%s" has been deprecated. Use "%s" instead.',e,n)}return Pu(t)}var qv=/#pragma unroll_loop_start\s+for\s*\(\s*int\s+i\s*=\s*(\d+)\s*;\s*i\s*<\s*(\d+)\s*;\s*i\s*\+\+\s*\)\s*{([\s\S]+?)}\s+#pragma unroll_loop_end/g;function Xf(i){return i.replace(qv,Yv)}function Yv(i,e,t,n){let r="";for(let s=parseInt(e);s<parseInt(t);s++)r+=n.replace(/\[\s*i\s*\]/g,"[ "+s+" ]").replace(/UNROLLED_LOOP_INDEX/g,s);return r}function jf(i){let e=`precision ${i.precision} float;
	precision ${i.precision} int;
	precision ${i.precision} sampler2D;
	precision ${i.precision} samplerCube;
	precision ${i.precision} sampler3D;
	precision ${i.precision} sampler2DArray;
	precision ${i.precision} sampler2DShadow;
	precision ${i.precision} samplerCubeShadow;
	precision ${i.precision} sampler2DArrayShadow;
	precision ${i.precision} isampler2D;
	precision ${i.precision} isampler3D;
	precision ${i.precision} isamplerCube;
	precision ${i.precision} isampler2DArray;
	precision ${i.precision} usampler2D;
	precision ${i.precision} usampler3D;
	precision ${i.precision} usamplerCube;
	precision ${i.precision} usampler2DArray;
	`;return i.precision==="highp"?e+=`
#define HIGH_PRECISION`:i.precision==="mediump"?e+=`
#define MEDIUM_PRECISION`:i.precision==="lowp"&&(e+=`
#define LOW_PRECISION`),e}function Jv(i,e,t,n){let r=i.getContext(),s=t.defines,a=t.vertexShader,o=t.fragmentShader,h=(function($){let W="SHADOWMAP_TYPE_BASIC";return $.shadowMapType===Ch?W="SHADOWMAP_TYPE_PCF":$.shadowMapType===Rp?W="SHADOWMAP_TYPE_PCF_SOFT":$.shadowMapType===Ei&&(W="SHADOWMAP_TYPE_VSM"),W})(t),c=(function($){let W="ENVMAP_TYPE_CUBE";if($.envMap)switch($.envMapMode){case Ws:case Jr:W="ENVMAP_TYPE_CUBE";break;case qa:W="ENVMAP_TYPE_CUBE_UV"}return W})(t),u=(function($){let W="ENVMAP_MODE_REFLECTION";return $.envMap&&$.envMapMode===Jr&&(W="ENVMAP_MODE_REFRACTION"),W})(t),l=(function($){let W="ENVMAP_BLENDING_NONE";if($.envMap)switch($.combine){case Jp:W="ENVMAP_BLENDING_MULTIPLY";break;case Zp:W="ENVMAP_BLENDING_MIX";break;case Kp:W="ENVMAP_BLENDING_ADD"}return W})(t),d=(function($){let W=$.envMapCubeUVHeight;if(W===null)return null;let ne=Math.log2(W)-2,j=1/W;return{texelWidth:1/(3*Math.max(Math.pow(2,ne),112)),texelHeight:j,maxMip:ne}})(t),p=(function($){return[$.extensionClipCullDistance?"#extension GL_ANGLE_clip_cull_distance : require":"",$.extensionMultiDraw?"#extension GL_ANGLE_multi_draw : require":""].filter($a).join(`
`)})(t),f=(function($){let W=[];for(let ne in $){let j=$[ne];j!==!1&&W.push("#define "+ne+" "+j)}return W.join(`
`)})(s),g=r.createProgram(),m,x,v=t.glslVersion?"#version "+t.glslVersion+`
`:"";t.isRawShaderMaterial?(m=["#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,f].filter($a).join(`
`),m.length>0&&(m+=`
`),x=["#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,f].filter($a).join(`
`),x.length>0&&(x+=`
`)):(m=[jf(t),"#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,f,t.extensionClipCullDistance?"#define USE_CLIP_DISTANCE":"",t.batching?"#define USE_BATCHING":"",t.batchingColor?"#define USE_BATCHING_COLOR":"",t.instancing?"#define USE_INSTANCING":"",t.instancingColor?"#define USE_INSTANCING_COLOR":"",t.instancingMorph?"#define USE_INSTANCING_MORPH":"",t.useFog&&t.fog?"#define USE_FOG":"",t.useFog&&t.fogExp2?"#define FOG_EXP2":"",t.map?"#define USE_MAP":"",t.envMap?"#define USE_ENVMAP":"",t.envMap?"#define "+u:"",t.lightMap?"#define USE_LIGHTMAP":"",t.aoMap?"#define USE_AOMAP":"",t.bumpMap?"#define USE_BUMPMAP":"",t.normalMap?"#define USE_NORMALMAP":"",t.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",t.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",t.displacementMap?"#define USE_DISPLACEMENTMAP":"",t.emissiveMap?"#define USE_EMISSIVEMAP":"",t.anisotropy?"#define USE_ANISOTROPY":"",t.anisotropyMap?"#define USE_ANISOTROPYMAP":"",t.clearcoatMap?"#define USE_CLEARCOATMAP":"",t.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",t.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",t.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",t.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",t.specularMap?"#define USE_SPECULARMAP":"",t.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",t.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",t.roughnessMap?"#define USE_ROUGHNESSMAP":"",t.metalnessMap?"#define USE_METALNESSMAP":"",t.alphaMap?"#define USE_ALPHAMAP":"",t.alphaHash?"#define USE_ALPHAHASH":"",t.transmission?"#define USE_TRANSMISSION":"",t.transmissionMap?"#define USE_TRANSMISSIONMAP":"",t.thicknessMap?"#define USE_THICKNESSMAP":"",t.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",t.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",t.mapUv?"#define MAP_UV "+t.mapUv:"",t.alphaMapUv?"#define ALPHAMAP_UV "+t.alphaMapUv:"",t.lightMapUv?"#define LIGHTMAP_UV "+t.lightMapUv:"",t.aoMapUv?"#define AOMAP_UV "+t.aoMapUv:"",t.emissiveMapUv?"#define EMISSIVEMAP_UV "+t.emissiveMapUv:"",t.bumpMapUv?"#define BUMPMAP_UV "+t.bumpMapUv:"",t.normalMapUv?"#define NORMALMAP_UV "+t.normalMapUv:"",t.displacementMapUv?"#define DISPLACEMENTMAP_UV "+t.displacementMapUv:"",t.metalnessMapUv?"#define METALNESSMAP_UV "+t.metalnessMapUv:"",t.roughnessMapUv?"#define ROUGHNESSMAP_UV "+t.roughnessMapUv:"",t.anisotropyMapUv?"#define ANISOTROPYMAP_UV "+t.anisotropyMapUv:"",t.clearcoatMapUv?"#define CLEARCOATMAP_UV "+t.clearcoatMapUv:"",t.clearcoatNormalMapUv?"#define CLEARCOAT_NORMALMAP_UV "+t.clearcoatNormalMapUv:"",t.clearcoatRoughnessMapUv?"#define CLEARCOAT_ROUGHNESSMAP_UV "+t.clearcoatRoughnessMapUv:"",t.iridescenceMapUv?"#define IRIDESCENCEMAP_UV "+t.iridescenceMapUv:"",t.iridescenceThicknessMapUv?"#define IRIDESCENCE_THICKNESSMAP_UV "+t.iridescenceThicknessMapUv:"",t.sheenColorMapUv?"#define SHEEN_COLORMAP_UV "+t.sheenColorMapUv:"",t.sheenRoughnessMapUv?"#define SHEEN_ROUGHNESSMAP_UV "+t.sheenRoughnessMapUv:"",t.specularMapUv?"#define SPECULARMAP_UV "+t.specularMapUv:"",t.specularColorMapUv?"#define SPECULAR_COLORMAP_UV "+t.specularColorMapUv:"",t.specularIntensityMapUv?"#define SPECULAR_INTENSITYMAP_UV "+t.specularIntensityMapUv:"",t.transmissionMapUv?"#define TRANSMISSIONMAP_UV "+t.transmissionMapUv:"",t.thicknessMapUv?"#define THICKNESSMAP_UV "+t.thicknessMapUv:"",t.vertexTangents&&t.flatShading===!1?"#define USE_TANGENT":"",t.vertexColors?"#define USE_COLOR":"",t.vertexAlphas?"#define USE_COLOR_ALPHA":"",t.vertexUv1s?"#define USE_UV1":"",t.vertexUv2s?"#define USE_UV2":"",t.vertexUv3s?"#define USE_UV3":"",t.pointsUvs?"#define USE_POINTS_UV":"",t.flatShading?"#define FLAT_SHADED":"",t.skinning?"#define USE_SKINNING":"",t.morphTargets?"#define USE_MORPHTARGETS":"",t.morphNormals&&t.flatShading===!1?"#define USE_MORPHNORMALS":"",t.morphColors?"#define USE_MORPHCOLORS":"",t.morphTargetsCount>0?"#define MORPHTARGETS_TEXTURE_STRIDE "+t.morphTextureStride:"",t.morphTargetsCount>0?"#define MORPHTARGETS_COUNT "+t.morphTargetsCount:"",t.doubleSided?"#define DOUBLE_SIDED":"",t.flipSided?"#define FLIP_SIDED":"",t.shadowMapEnabled?"#define USE_SHADOWMAP":"",t.shadowMapEnabled?"#define "+h:"",t.sizeAttenuation?"#define USE_SIZEATTENUATION":"",t.numLightProbes>0?"#define USE_LIGHT_PROBES":"",t.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",t.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 modelMatrix;","uniform mat4 modelViewMatrix;","uniform mat4 projectionMatrix;","uniform mat4 viewMatrix;","uniform mat3 normalMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;","#ifdef USE_INSTANCING","	attribute mat4 instanceMatrix;","#endif","#ifdef USE_INSTANCING_COLOR","	attribute vec3 instanceColor;","#endif","#ifdef USE_INSTANCING_MORPH","	uniform sampler2D morphTexture;","#endif","attribute vec3 position;","attribute vec3 normal;","attribute vec2 uv;","#ifdef USE_UV1","	attribute vec2 uv1;","#endif","#ifdef USE_UV2","	attribute vec2 uv2;","#endif","#ifdef USE_UV3","	attribute vec2 uv3;","#endif","#ifdef USE_TANGENT","	attribute vec4 tangent;","#endif","#if defined( USE_COLOR_ALPHA )","	attribute vec4 color;","#elif defined( USE_COLOR )","	attribute vec3 color;","#endif","#ifdef USE_SKINNING","	attribute vec4 skinIndex;","	attribute vec4 skinWeight;","#endif",`
`].filter($a).join(`
`),x=[jf(t),"#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,f,t.useFog&&t.fog?"#define USE_FOG":"",t.useFog&&t.fogExp2?"#define FOG_EXP2":"",t.alphaToCoverage?"#define ALPHA_TO_COVERAGE":"",t.map?"#define USE_MAP":"",t.matcap?"#define USE_MATCAP":"",t.envMap?"#define USE_ENVMAP":"",t.envMap?"#define "+c:"",t.envMap?"#define "+u:"",t.envMap?"#define "+l:"",d?"#define CUBEUV_TEXEL_WIDTH "+d.texelWidth:"",d?"#define CUBEUV_TEXEL_HEIGHT "+d.texelHeight:"",d?"#define CUBEUV_MAX_MIP "+d.maxMip+".0":"",t.lightMap?"#define USE_LIGHTMAP":"",t.aoMap?"#define USE_AOMAP":"",t.bumpMap?"#define USE_BUMPMAP":"",t.normalMap?"#define USE_NORMALMAP":"",t.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",t.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",t.emissiveMap?"#define USE_EMISSIVEMAP":"",t.anisotropy?"#define USE_ANISOTROPY":"",t.anisotropyMap?"#define USE_ANISOTROPYMAP":"",t.clearcoat?"#define USE_CLEARCOAT":"",t.clearcoatMap?"#define USE_CLEARCOATMAP":"",t.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",t.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",t.dispersion?"#define USE_DISPERSION":"",t.iridescence?"#define USE_IRIDESCENCE":"",t.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",t.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",t.specularMap?"#define USE_SPECULARMAP":"",t.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",t.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",t.roughnessMap?"#define USE_ROUGHNESSMAP":"",t.metalnessMap?"#define USE_METALNESSMAP":"",t.alphaMap?"#define USE_ALPHAMAP":"",t.alphaTest?"#define USE_ALPHATEST":"",t.alphaHash?"#define USE_ALPHAHASH":"",t.sheen?"#define USE_SHEEN":"",t.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",t.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",t.transmission?"#define USE_TRANSMISSION":"",t.transmissionMap?"#define USE_TRANSMISSIONMAP":"",t.thicknessMap?"#define USE_THICKNESSMAP":"",t.vertexTangents&&t.flatShading===!1?"#define USE_TANGENT":"",t.vertexColors||t.instancingColor||t.batchingColor?"#define USE_COLOR":"",t.vertexAlphas?"#define USE_COLOR_ALPHA":"",t.vertexUv1s?"#define USE_UV1":"",t.vertexUv2s?"#define USE_UV2":"",t.vertexUv3s?"#define USE_UV3":"",t.pointsUvs?"#define USE_POINTS_UV":"",t.gradientMap?"#define USE_GRADIENTMAP":"",t.flatShading?"#define FLAT_SHADED":"",t.doubleSided?"#define DOUBLE_SIDED":"",t.flipSided?"#define FLIP_SIDED":"",t.shadowMapEnabled?"#define USE_SHADOWMAP":"",t.shadowMapEnabled?"#define "+h:"",t.premultipliedAlpha?"#define PREMULTIPLIED_ALPHA":"",t.numLightProbes>0?"#define USE_LIGHT_PROBES":"",t.decodeVideoTexture?"#define DECODE_VIDEO_TEXTURE":"",t.decodeVideoTextureEmissive?"#define DECODE_VIDEO_TEXTURE_EMISSIVE":"",t.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",t.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 viewMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;",t.toneMapping!==Ki?"#define TONE_MAPPING":"",t.toneMapping!==Ki?dt.tonemapping_pars_fragment:"",t.toneMapping!==Ki?Gv("toneMapping",t.toneMapping):"",t.dithering?"#define DITHERING":"",t.opaque?"#define OPAQUE":"",dt.colorspace_pars_fragment,Hv("linearToOutputTexel",t.outputColorSpace),Vv(),t.useDepthPacking?"#define DEPTH_PACKING "+t.depthPacking:"",`
`].filter($a).join(`
`)),a=Pu(a),a=Vf(a,t),a=Wf(a,t),o=Pu(o),o=Vf(o,t),o=Wf(o,t),a=Xf(a),o=Xf(o),t.isRawShaderMaterial!==!0&&(v=`#version 300 es
`,m=[p,"#define attribute in","#define varying out","#define texture2D texture"].join(`
`)+`
`+m,x=["#define varying in",t.glslVersion===mu?"":"layout(location = 0) out highp vec4 pc_fragColor;",t.glslVersion===mu?"":"#define gl_FragColor pc_fragColor","#define gl_FragDepthEXT gl_FragDepth","#define texture2D texture","#define textureCube texture","#define texture2DProj textureProj","#define texture2DLodEXT textureLod","#define texture2DProjLodEXT textureProjLod","#define textureCubeLodEXT textureLod","#define texture2DGradEXT textureGrad","#define texture2DProjGradEXT textureProjGrad","#define textureCubeGradEXT textureGrad"].join(`
`)+`
`+x);let y=v+m+a,S=v+x+o,w=kf(r,r.VERTEX_SHADER,y),I=kf(r,r.FRAGMENT_SHADER,S);function N($){if(i.debug.checkShaderErrors){let W=r.getProgramInfoLog(g)||"",ne=r.getShaderInfoLog(w)||"",j=r.getShaderInfoLog(I)||"",re=W.trim(),Y=ne.trim(),he=j.trim(),se=!0,be=!0;if(r.getProgramParameter(g,r.LINK_STATUS)===!1)if(se=!1,typeof i.debug.onShaderError=="function")i.debug.onShaderError(r,g,w,I);else{let ze=Gf(r,w,"vertex"),Fe=Gf(r,I,"fragment");console.error("THREE.WebGLProgram: Shader Error "+r.getError()+" - VALIDATE_STATUS "+r.getProgramParameter(g,r.VALIDATE_STATUS)+`

Material Name: `+$.name+`
Material Type: `+$.type+`

Program Info Log: `+re+`
`+ze+`
`+Fe)}else re!==""?console.warn("THREE.WebGLProgram: Program Info Log:",re):Y!==""&&he!==""||(be=!1);be&&($.diagnostics={runnable:se,programLog:re,vertexShader:{log:Y,prefix:m},fragmentShader:{log:he,prefix:x}})}r.deleteShader(w),r.deleteShader(I),F=new Js(r,g),L=(function(W,ne){let j={},re=W.getProgramParameter(ne,W.ACTIVE_ATTRIBUTES);for(let Y=0;Y<re;Y++){let he=W.getActiveAttrib(ne,Y),se=he.name,be=1;he.type===W.FLOAT_MAT2&&(be=2),he.type===W.FLOAT_MAT3&&(be=3),he.type===W.FLOAT_MAT4&&(be=4),j[se]={type:he.type,location:W.getAttribLocation(ne,se),locationSize:be}}return j})(r,g)}let F,L;r.attachShader(g,w),r.attachShader(g,I),t.index0AttributeName!==void 0?r.bindAttribLocation(g,0,t.index0AttributeName):t.morphTargets===!0&&r.bindAttribLocation(g,0,"position"),r.linkProgram(g),this.getUniforms=function(){return F===void 0&&N(this),F},this.getAttributes=function(){return L===void 0&&N(this),L};let H=t.rendererExtensionParallelShaderCompile===!1;return this.isReady=function(){return H===!1&&(H=r.getProgramParameter(g,37297)),H},this.destroy=function(){n.releaseStatesOfProgram(this),r.deleteProgram(g),this.program=void 0},this.type=t.shaderType,this.name=t.shaderName,this.id=kv++,this.cacheKey=e,this.usedTimes=1,this.program=g,this.vertexShader=w,this.fragmentShader=I,this}var Zv=0,Iu=class{constructor(){this.shaderCache=new Map,this.materialCache=new Map}update(e){let t=e.vertexShader,n=e.fragmentShader,r=this._getShaderStage(t),s=this._getShaderStage(n),a=this._getShaderCacheForMaterial(e);return a.has(r)===!1&&(a.add(r),r.usedTimes++),a.has(s)===!1&&(a.add(s),s.usedTimes++),this}remove(e){let t=this.materialCache.get(e);for(let n of t)n.usedTimes--,n.usedTimes===0&&this.shaderCache.delete(n.code);return this.materialCache.delete(e),this}getVertexShaderID(e){return this._getShaderStage(e.vertexShader).id}getFragmentShaderID(e){return this._getShaderStage(e.fragmentShader).id}dispose(){this.shaderCache.clear(),this.materialCache.clear()}_getShaderCacheForMaterial(e){let t=this.materialCache,n=t.get(e);return n===void 0&&(n=new Set,t.set(e,n)),n}_getShaderStage(e){let t=this.shaderCache,n=t.get(e);return n===void 0&&(n=new Lu(e),t.set(e,n)),n}},Lu=class{constructor(e){this.id=Zv++,this.code=e,this.usedTimes=0}};function Kv(i,e,t,n,r,s,a){let o=new Us,h=new Iu,c=new Set,u=[],l=r.logarithmicDepthBuffer,d=r.vertexTextures,p=r.precision,f={MeshDepthMaterial:"depth",MeshDistanceMaterial:"distanceRGBA",MeshNormalMaterial:"normal",MeshBasicMaterial:"basic",MeshLambertMaterial:"lambert",MeshPhongMaterial:"phong",MeshToonMaterial:"toon",MeshStandardMaterial:"physical",MeshPhysicalMaterial:"physical",MeshMatcapMaterial:"matcap",LineBasicMaterial:"basic",LineDashedMaterial:"dashed",PointsMaterial:"points",ShadowMaterial:"shadow",SpriteMaterial:"sprite"};function g(m){return c.add(m),m===0?"uv":`uv${m}`}return{getParameters:function(m,x,v,y,S){let w=y.fog,I=S.geometry,N=m.isMeshStandardMaterial?y.environment:null,F=(m.isMeshStandardMaterial?t:e).get(m.envMap||N),L=F&&F.mapping===qa?F.image.height:null,H=f[m.type];m.precision!==null&&(p=r.getMaxPrecision(m.precision),p!==m.precision&&console.warn("THREE.WebGLProgram.getParameters:",m.precision,"not supported, using",p,"instead."));let $=I.morphAttributes.position||I.morphAttributes.normal||I.morphAttributes.color,W=$!==void 0?$.length:0,ne,j,re,Y,he=0;if(I.morphAttributes.position!==void 0&&(he=1),I.morphAttributes.normal!==void 0&&(he=2),I.morphAttributes.color!==void 0&&(he=3),H){let wt=Ri[H];ne=wt.vertexShader,j=wt.fragmentShader}else ne=m.vertexShader,j=m.fragmentShader,h.update(m),re=h.getVertexShaderID(m),Y=h.getFragmentShaderID(m);let se=i.getRenderTarget(),be=i.state.buffers.depth.getReversed(),ze=S.isInstancedMesh===!0,Fe=S.isBatchedMesh===!0,De=!!m.map,ce=!!m.matcap,de=!!F,le=!!m.aoMap,Be=!!m.lightMap,Je=!!m.bumpMap,C=!!m.normalMap,A=!!m.displacementMap,q=!!m.emissiveMap,O=!!m.metalnessMap,T=!!m.roughnessMap,P=m.anisotropy>0,k=m.clearcoat>0,B=m.dispersion>0,ae=m.iridescence>0,J=m.sheen>0,te=m.transmission>0,ve=P&&!!m.anisotropyMap,Te=k&&!!m.clearcoatMap,xe=k&&!!m.clearcoatNormalMap,Pe=k&&!!m.clearcoatRoughnessMap,Ue=ae&&!!m.iridescenceMap,Ve=ae&&!!m.iridescenceThicknessMap,it=J&&!!m.sheenColorMap,xt=J&&!!m.sheenRoughnessMap,mt=!!m.specularMap,Ae=!!m.specularColorMap,Xe=!!m.specularIntensityMap,tt=te&&!!m.transmissionMap,zt=te&&!!m.thicknessMap,Ne=!!m.gradientMap,vt=!!m.alphaMap,nt=m.alphaTest>0,Gt=!!m.alphaHash,Bt=!!m.extensions,G=Ki;m.toneMapped&&(se!==null&&se.isXRRenderTarget!==!0||(G=i.toneMapping));let _t={shaderID:H,shaderType:m.type,shaderName:m.name,vertexShader:ne,fragmentShader:j,defines:m.defines,customVertexShaderID:re,customFragmentShaderID:Y,isRawShaderMaterial:m.isRawShaderMaterial===!0,glslVersion:m.glslVersion,precision:p,batching:Fe,batchingColor:Fe&&S._colorsTexture!==null,instancing:ze,instancingColor:ze&&S.instanceColor!==null,instancingMorph:ze&&S.morphTexture!==null,supportsVertexTextures:d,outputColorSpace:se===null?i.outputColorSpace:se.isXRRenderTarget===!0?se.texture.colorSpace:Vr,alphaToCoverage:!!m.alphaToCoverage,map:De,matcap:ce,envMap:de,envMapMode:de&&F.mapping,envMapCubeUVHeight:L,aoMap:le,lightMap:Be,bumpMap:Je,normalMap:C,displacementMap:d&&A,emissiveMap:q,normalMapObjectSpace:C&&m.normalMapType===uf,normalMapTangentSpace:C&&m.normalMapType===hf,metalnessMap:O,roughnessMap:T,anisotropy:P,anisotropyMap:ve,clearcoat:k,clearcoatMap:Te,clearcoatNormalMap:xe,clearcoatRoughnessMap:Pe,dispersion:B,iridescence:ae,iridescenceMap:Ue,iridescenceThicknessMap:Ve,sheen:J,sheenColorMap:it,sheenRoughnessMap:xt,specularMap:mt,specularColorMap:Ae,specularIntensityMap:Xe,transmission:te,transmissionMap:tt,thicknessMap:zt,gradientMap:Ne,opaque:m.transparent===!1&&m.blending===Yr&&m.alphaToCoverage===!1,alphaMap:vt,alphaTest:nt,alphaHash:Gt,combine:m.combine,mapUv:De&&g(m.map.channel),aoMapUv:le&&g(m.aoMap.channel),lightMapUv:Be&&g(m.lightMap.channel),bumpMapUv:Je&&g(m.bumpMap.channel),normalMapUv:C&&g(m.normalMap.channel),displacementMapUv:A&&g(m.displacementMap.channel),emissiveMapUv:q&&g(m.emissiveMap.channel),metalnessMapUv:O&&g(m.metalnessMap.channel),roughnessMapUv:T&&g(m.roughnessMap.channel),anisotropyMapUv:ve&&g(m.anisotropyMap.channel),clearcoatMapUv:Te&&g(m.clearcoatMap.channel),clearcoatNormalMapUv:xe&&g(m.clearcoatNormalMap.channel),clearcoatRoughnessMapUv:Pe&&g(m.clearcoatRoughnessMap.channel),iridescenceMapUv:Ue&&g(m.iridescenceMap.channel),iridescenceThicknessMapUv:Ve&&g(m.iridescenceThicknessMap.channel),sheenColorMapUv:it&&g(m.sheenColorMap.channel),sheenRoughnessMapUv:xt&&g(m.sheenRoughnessMap.channel),specularMapUv:mt&&g(m.specularMap.channel),specularColorMapUv:Ae&&g(m.specularColorMap.channel),specularIntensityMapUv:Xe&&g(m.specularIntensityMap.channel),transmissionMapUv:tt&&g(m.transmissionMap.channel),thicknessMapUv:zt&&g(m.thicknessMap.channel),alphaMapUv:vt&&g(m.alphaMap.channel),vertexTangents:!!I.attributes.tangent&&(C||P),vertexColors:m.vertexColors,vertexAlphas:m.vertexColors===!0&&!!I.attributes.color&&I.attributes.color.itemSize===4,pointsUvs:S.isPoints===!0&&!!I.attributes.uv&&(De||vt),fog:!!w,useFog:m.fog===!0,fogExp2:!!w&&w.isFogExp2,flatShading:m.flatShading===!0&&m.wireframe===!1,sizeAttenuation:m.sizeAttenuation===!0,logarithmicDepthBuffer:l,reversedDepthBuffer:be,skinning:S.isSkinnedMesh===!0,morphTargets:I.morphAttributes.position!==void 0,morphNormals:I.morphAttributes.normal!==void 0,morphColors:I.morphAttributes.color!==void 0,morphTargetsCount:W,morphTextureStride:he,numDirLights:x.directional.length,numPointLights:x.point.length,numSpotLights:x.spot.length,numSpotLightMaps:x.spotLightMap.length,numRectAreaLights:x.rectArea.length,numHemiLights:x.hemi.length,numDirLightShadows:x.directionalShadowMap.length,numPointLightShadows:x.pointShadowMap.length,numSpotLightShadows:x.spotShadowMap.length,numSpotLightShadowsWithMaps:x.numSpotLightShadowsWithMaps,numLightProbes:x.numLightProbes,numClippingPlanes:a.numPlanes,numClipIntersection:a.numIntersection,dithering:m.dithering,shadowMapEnabled:i.shadowMap.enabled&&v.length>0,shadowMapType:i.shadowMap.type,toneMapping:G,decodeVideoTexture:De&&m.map.isVideoTexture===!0&&yt.getTransfer(m.map.colorSpace)===Mt,decodeVideoTextureEmissive:q&&m.emissiveMap.isVideoTexture===!0&&yt.getTransfer(m.emissiveMap.colorSpace)===Mt,premultipliedAlpha:m.premultipliedAlpha,doubleSided:m.side===Ft,flipSided:m.side===Yt,useDepthPacking:m.depthPacking>=0,depthPacking:m.depthPacking||0,index0AttributeName:m.index0AttributeName,extensionClipCullDistance:Bt&&m.extensions.clipCullDistance===!0&&n.has("WEBGL_clip_cull_distance"),extensionMultiDraw:(Bt&&m.extensions.multiDraw===!0||Fe)&&n.has("WEBGL_multi_draw"),rendererExtensionParallelShaderCompile:n.has("KHR_parallel_shader_compile"),customProgramCacheKey:m.customProgramCacheKey()};return _t.vertexUv1s=c.has(1),_t.vertexUv2s=c.has(2),_t.vertexUv3s=c.has(3),c.clear(),_t},getProgramCacheKey:function(m){let x=[];if(m.shaderID?x.push(m.shaderID):(x.push(m.customVertexShaderID),x.push(m.customFragmentShaderID)),m.defines!==void 0)for(let v in m.defines)x.push(v),x.push(m.defines[v]);return m.isRawShaderMaterial===!1&&((function(v,y){v.push(y.precision),v.push(y.outputColorSpace),v.push(y.envMapMode),v.push(y.envMapCubeUVHeight),v.push(y.mapUv),v.push(y.alphaMapUv),v.push(y.lightMapUv),v.push(y.aoMapUv),v.push(y.bumpMapUv),v.push(y.normalMapUv),v.push(y.displacementMapUv),v.push(y.emissiveMapUv),v.push(y.metalnessMapUv),v.push(y.roughnessMapUv),v.push(y.anisotropyMapUv),v.push(y.clearcoatMapUv),v.push(y.clearcoatNormalMapUv),v.push(y.clearcoatRoughnessMapUv),v.push(y.iridescenceMapUv),v.push(y.iridescenceThicknessMapUv),v.push(y.sheenColorMapUv),v.push(y.sheenRoughnessMapUv),v.push(y.specularMapUv),v.push(y.specularColorMapUv),v.push(y.specularIntensityMapUv),v.push(y.transmissionMapUv),v.push(y.thicknessMapUv),v.push(y.combine),v.push(y.fogExp2),v.push(y.sizeAttenuation),v.push(y.morphTargetsCount),v.push(y.morphAttributeCount),v.push(y.numDirLights),v.push(y.numPointLights),v.push(y.numSpotLights),v.push(y.numSpotLightMaps),v.push(y.numHemiLights),v.push(y.numRectAreaLights),v.push(y.numDirLightShadows),v.push(y.numPointLightShadows),v.push(y.numSpotLightShadows),v.push(y.numSpotLightShadowsWithMaps),v.push(y.numLightProbes),v.push(y.shadowMapType),v.push(y.toneMapping),v.push(y.numClippingPlanes),v.push(y.numClipIntersection),v.push(y.depthPacking)})(x,m),(function(v,y){o.disableAll(),y.supportsVertexTextures&&o.enable(0),y.instancing&&o.enable(1),y.instancingColor&&o.enable(2),y.instancingMorph&&o.enable(3),y.matcap&&o.enable(4),y.envMap&&o.enable(5),y.normalMapObjectSpace&&o.enable(6),y.normalMapTangentSpace&&o.enable(7),y.clearcoat&&o.enable(8),y.iridescence&&o.enable(9),y.alphaTest&&o.enable(10),y.vertexColors&&o.enable(11),y.vertexAlphas&&o.enable(12),y.vertexUv1s&&o.enable(13),y.vertexUv2s&&o.enable(14),y.vertexUv3s&&o.enable(15),y.vertexTangents&&o.enable(16),y.anisotropy&&o.enable(17),y.alphaHash&&o.enable(18),y.batching&&o.enable(19),y.dispersion&&o.enable(20),y.batchingColor&&o.enable(21),y.gradientMap&&o.enable(22),v.push(o.mask),o.disableAll(),y.fog&&o.enable(0),y.useFog&&o.enable(1),y.flatShading&&o.enable(2),y.logarithmicDepthBuffer&&o.enable(3),y.reversedDepthBuffer&&o.enable(4),y.skinning&&o.enable(5),y.morphTargets&&o.enable(6),y.morphNormals&&o.enable(7),y.morphColors&&o.enable(8),y.premultipliedAlpha&&o.enable(9),y.shadowMapEnabled&&o.enable(10),y.doubleSided&&o.enable(11),y.flipSided&&o.enable(12),y.useDepthPacking&&o.enable(13),y.dithering&&o.enable(14),y.transmission&&o.enable(15),y.sheen&&o.enable(16),y.opaque&&o.enable(17),y.pointsUvs&&o.enable(18),y.decodeVideoTexture&&o.enable(19),y.decodeVideoTextureEmissive&&o.enable(20),y.alphaToCoverage&&o.enable(21),v.push(o.mask)})(x,m),x.push(i.outputColorSpace)),x.push(m.customProgramCacheKey),x.join()},getUniforms:function(m){let x=f[m.type],v;if(x){let y=Ri[x];v=bf.clone(y.uniforms)}else v=m.uniforms;return v},acquireProgram:function(m,x){let v;for(let y=0,S=u.length;y<S;y++){let w=u[y];if(w.cacheKey===x){v=w,++v.usedTimes;break}}return v===void 0&&(v=new Jv(i,x,m,s),u.push(v)),v},releaseProgram:function(m){if(--m.usedTimes===0){let x=u.indexOf(m);u[x]=u[u.length-1],u.pop(),m.destroy()}},releaseShaderCache:function(m){h.remove(m)},programs:u,dispose:function(){h.dispose()}}}function $v(){let i=new WeakMap;return{has:function(e){return i.has(e)},get:function(e){let t=i.get(e);return t===void 0&&(t={},i.set(e,t)),t},remove:function(e){i.delete(e)},update:function(e,t,n){i.get(e)[t]=n},dispose:function(){i=new WeakMap}}}function Qv(i,e){return i.groupOrder!==e.groupOrder?i.groupOrder-e.groupOrder:i.renderOrder!==e.renderOrder?i.renderOrder-e.renderOrder:i.material.id!==e.material.id?i.material.id-e.material.id:i.z!==e.z?i.z-e.z:i.id-e.id}function qf(i,e){return i.groupOrder!==e.groupOrder?i.groupOrder-e.groupOrder:i.renderOrder!==e.renderOrder?i.renderOrder-e.renderOrder:i.z!==e.z?e.z-i.z:i.id-e.id}function Yf(){let i=[],e=0,t=[],n=[],r=[];function s(a,o,h,c,u,l){let d=i[e];return d===void 0?(d={id:a.id,object:a,geometry:o,material:h,groupOrder:c,renderOrder:a.renderOrder,z:u,group:l},i[e]=d):(d.id=a.id,d.object=a,d.geometry=o,d.material=h,d.groupOrder=c,d.renderOrder=a.renderOrder,d.z=u,d.group=l),e++,d}return{opaque:t,transmissive:n,transparent:r,init:function(){e=0,t.length=0,n.length=0,r.length=0},push:function(a,o,h,c,u,l){let d=s(a,o,h,c,u,l);h.transmission>0?n.push(d):h.transparent===!0?r.push(d):t.push(d)},unshift:function(a,o,h,c,u,l){let d=s(a,o,h,c,u,l);h.transmission>0?n.unshift(d):h.transparent===!0?r.unshift(d):t.unshift(d)},finish:function(){for(let a=e,o=i.length;a<o;a++){let h=i[a];if(h.id===null)break;h.id=null,h.object=null,h.geometry=null,h.material=null,h.group=null}},sort:function(a,o){t.length>1&&t.sort(a||Qv),n.length>1&&n.sort(o||qf),r.length>1&&r.sort(o||qf)}}}function ex(){let i=new WeakMap;return{get:function(e,t){let n=i.get(e),r;return n===void 0?(r=new Yf,i.set(e,[r])):t>=n.length?(r=new Yf,n.push(r)):r=n[t],r},dispose:function(){i=new WeakMap}}}function tx(){let i={};return{get:function(e){if(i[e.id]!==void 0)return i[e.id];let t;switch(e.type){case"DirectionalLight":t={direction:new R,color:new He};break;case"SpotLight":t={position:new R,direction:new R,color:new He,distance:0,coneCos:0,penumbraCos:0,decay:0};break;case"PointLight":t={position:new R,color:new He,distance:0,decay:0};break;case"HemisphereLight":t={direction:new R,skyColor:new He,groundColor:new He};break;case"RectAreaLight":t={color:new He,position:new R,halfWidth:new R,halfHeight:new R}}return i[e.id]=t,t}}}var nx=0;function ix(i,e){return(e.castShadow?2:0)-(i.castShadow?2:0)+(e.map?1:0)-(i.map?1:0)}function rx(i){let e=new tx,t=(function(){let o={};return{get:function(h){if(o[h.id]!==void 0)return o[h.id];let c;switch(h.type){case"DirectionalLight":case"SpotLight":c={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new ge};break;case"PointLight":c={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new ge,shadowCameraNear:1,shadowCameraFar:1e3}}return o[h.id]=c,c}}})(),n={version:0,hash:{directionalLength:-1,pointLength:-1,spotLength:-1,rectAreaLength:-1,hemiLength:-1,numDirectionalShadows:-1,numPointShadows:-1,numSpotShadows:-1,numSpotMaps:-1,numLightProbes:-1},ambient:[0,0,0],probe:[],directional:[],directionalShadow:[],directionalShadowMap:[],directionalShadowMatrix:[],spot:[],spotLightMap:[],spotShadow:[],spotShadowMap:[],spotLightMatrix:[],rectArea:[],rectAreaLTC1:null,rectAreaLTC2:null,point:[],pointShadow:[],pointShadowMap:[],pointShadowMatrix:[],hemi:[],numSpotLightShadowsWithMaps:0,numLightProbes:0};for(let o=0;o<9;o++)n.probe.push(new R);let r=new R,s=new qe,a=new qe;return{setup:function(o){let h=0,c=0,u=0;for(let N=0;N<9;N++)n.probe[N].set(0,0,0);let l=0,d=0,p=0,f=0,g=0,m=0,x=0,v=0,y=0,S=0,w=0;o.sort(ix);for(let N=0,F=o.length;N<F;N++){let L=o[N],H=L.color,$=L.intensity,W=L.distance,ne=L.shadow&&L.shadow.map?L.shadow.map.texture:null;if(L.isAmbientLight)h+=H.r*$,c+=H.g*$,u+=H.b*$;else if(L.isLightProbe){for(let j=0;j<9;j++)n.probe[j].addScaledVector(L.sh.coefficients[j],$);w++}else if(L.isDirectionalLight){let j=e.get(L);if(j.color.copy(L.color).multiplyScalar(L.intensity),L.castShadow){let re=L.shadow,Y=t.get(L);Y.shadowIntensity=re.intensity,Y.shadowBias=re.bias,Y.shadowNormalBias=re.normalBias,Y.shadowRadius=re.radius,Y.shadowMapSize=re.mapSize,n.directionalShadow[l]=Y,n.directionalShadowMap[l]=ne,n.directionalShadowMatrix[l]=L.shadow.matrix,m++}n.directional[l]=j,l++}else if(L.isSpotLight){let j=e.get(L);j.position.setFromMatrixPosition(L.matrixWorld),j.color.copy(H).multiplyScalar($),j.distance=W,j.coneCos=Math.cos(L.angle),j.penumbraCos=Math.cos(L.angle*(1-L.penumbra)),j.decay=L.decay,n.spot[p]=j;let re=L.shadow;if(L.map&&(n.spotLightMap[y]=L.map,y++,re.updateMatrices(L),L.castShadow&&S++),n.spotLightMatrix[p]=re.matrix,L.castShadow){let Y=t.get(L);Y.shadowIntensity=re.intensity,Y.shadowBias=re.bias,Y.shadowNormalBias=re.normalBias,Y.shadowRadius=re.radius,Y.shadowMapSize=re.mapSize,n.spotShadow[p]=Y,n.spotShadowMap[p]=ne,v++}p++}else if(L.isRectAreaLight){let j=e.get(L);j.color.copy(H).multiplyScalar($),j.halfWidth.set(.5*L.width,0,0),j.halfHeight.set(0,.5*L.height,0),n.rectArea[f]=j,f++}else if(L.isPointLight){let j=e.get(L);if(j.color.copy(L.color).multiplyScalar(L.intensity),j.distance=L.distance,j.decay=L.decay,L.castShadow){let re=L.shadow,Y=t.get(L);Y.shadowIntensity=re.intensity,Y.shadowBias=re.bias,Y.shadowNormalBias=re.normalBias,Y.shadowRadius=re.radius,Y.shadowMapSize=re.mapSize,Y.shadowCameraNear=re.camera.near,Y.shadowCameraFar=re.camera.far,n.pointShadow[d]=Y,n.pointShadowMap[d]=ne,n.pointShadowMatrix[d]=L.shadow.matrix,x++}n.point[d]=j,d++}else if(L.isHemisphereLight){let j=e.get(L);j.skyColor.copy(L.color).multiplyScalar($),j.groundColor.copy(L.groundColor).multiplyScalar($),n.hemi[g]=j,g++}}f>0&&(i.has("OES_texture_float_linear")===!0?(n.rectAreaLTC1=Re.LTC_FLOAT_1,n.rectAreaLTC2=Re.LTC_FLOAT_2):(n.rectAreaLTC1=Re.LTC_HALF_1,n.rectAreaLTC2=Re.LTC_HALF_2)),n.ambient[0]=h,n.ambient[1]=c,n.ambient[2]=u;let I=n.hash;I.directionalLength===l&&I.pointLength===d&&I.spotLength===p&&I.rectAreaLength===f&&I.hemiLength===g&&I.numDirectionalShadows===m&&I.numPointShadows===x&&I.numSpotShadows===v&&I.numSpotMaps===y&&I.numLightProbes===w||(n.directional.length=l,n.spot.length=p,n.rectArea.length=f,n.point.length=d,n.hemi.length=g,n.directionalShadow.length=m,n.directionalShadowMap.length=m,n.pointShadow.length=x,n.pointShadowMap.length=x,n.spotShadow.length=v,n.spotShadowMap.length=v,n.directionalShadowMatrix.length=m,n.pointShadowMatrix.length=x,n.spotLightMatrix.length=v+y-S,n.spotLightMap.length=y,n.numSpotLightShadowsWithMaps=S,n.numLightProbes=w,I.directionalLength=l,I.pointLength=d,I.spotLength=p,I.rectAreaLength=f,I.hemiLength=g,I.numDirectionalShadows=m,I.numPointShadows=x,I.numSpotShadows=v,I.numSpotMaps=y,I.numLightProbes=w,n.version=nx++)},setupView:function(o,h){let c=0,u=0,l=0,d=0,p=0,f=h.matrixWorldInverse;for(let g=0,m=o.length;g<m;g++){let x=o[g];if(x.isDirectionalLight){let v=n.directional[c];v.direction.setFromMatrixPosition(x.matrixWorld),r.setFromMatrixPosition(x.target.matrixWorld),v.direction.sub(r),v.direction.transformDirection(f),c++}else if(x.isSpotLight){let v=n.spot[l];v.position.setFromMatrixPosition(x.matrixWorld),v.position.applyMatrix4(f),v.direction.setFromMatrixPosition(x.matrixWorld),r.setFromMatrixPosition(x.target.matrixWorld),v.direction.sub(r),v.direction.transformDirection(f),l++}else if(x.isRectAreaLight){let v=n.rectArea[d];v.position.setFromMatrixPosition(x.matrixWorld),v.position.applyMatrix4(f),a.identity(),s.copy(x.matrixWorld),s.premultiply(f),a.extractRotation(s),v.halfWidth.set(.5*x.width,0,0),v.halfHeight.set(0,.5*x.height,0),v.halfWidth.applyMatrix4(a),v.halfHeight.applyMatrix4(a),d++}else if(x.isPointLight){let v=n.point[u];v.position.setFromMatrixPosition(x.matrixWorld),v.position.applyMatrix4(f),u++}else if(x.isHemisphereLight){let v=n.hemi[p];v.direction.setFromMatrixPosition(x.matrixWorld),v.direction.transformDirection(f),p++}}},state:n}}function Jf(i){let e=new rx(i),t=[],n=[],r={lightsArray:t,shadowsArray:n,camera:null,lights:e,transmissionRenderTarget:{}};return{init:function(s){r.camera=s,t.length=0,n.length=0},state:r,setupLights:function(){e.setup(t)},setupLightsView:function(s){e.setupView(t,s)},pushLight:function(s){t.push(s)},pushShadow:function(s){n.push(s)}}}function sx(i){let e=new WeakMap;return{get:function(t,n=0){let r=e.get(t),s;return r===void 0?(s=new Jf(i),e.set(t,[s])):n>=r.length?(s=new Jf(i),r.push(s)):s=r[n],s},dispose:function(){e=new WeakMap}}}function ax(i,e,t){let n=new Tr,r=new ge,s=new ge,a=new bt,o=new El({depthPacking:cf}),h=new wl,c={},u=t.maxTextureSize,l={[ii]:Yt,[Yt]:ii,[Ft]:Ft},d=new Ct({defines:{VSM_SAMPLES:8},uniforms:{shadow_pass:{value:null},resolution:{value:new ge},radius:{value:4}},vertexShader:`void main() {
	gl_Position = vec4( position, 1.0 );
}`,fragmentShader:`uniform sampler2D shadow_pass;
uniform vec2 resolution;
uniform float radius;
#include <packing>
void main() {
	const float samples = float( VSM_SAMPLES );
	float mean = 0.0;
	float squared_mean = 0.0;
	float uvStride = samples <= 1.0 ? 0.0 : 2.0 / ( samples - 1.0 );
	float uvStart = samples <= 1.0 ? 0.0 : - 1.0;
	for ( float i = 0.0; i < samples; i ++ ) {
		float uvOffset = uvStart + i * uvStride;
		#ifdef HORIZONTAL_PASS
			vec2 distribution = unpackRGBATo2Half( texture2D( shadow_pass, ( gl_FragCoord.xy + vec2( uvOffset, 0.0 ) * radius ) / resolution ) );
			mean += distribution.x;
			squared_mean += distribution.y * distribution.y + distribution.x * distribution.x;
		#else
			float depth = unpackRGBAToDepth( texture2D( shadow_pass, ( gl_FragCoord.xy + vec2( 0.0, uvOffset ) * radius ) / resolution ) );
			mean += depth;
			squared_mean += depth * depth;
		#endif
	}
	mean = mean / samples;
	squared_mean = squared_mean / samples;
	float std_dev = sqrt( squared_mean - mean * mean );
	gl_FragColor = pack2HalfToRGBA( vec2( mean, std_dev ) );
}`}),p=d.clone();p.defines.HORIZONTAL_PASS=1;let f=new ct;f.setAttribute("position",new st(new Float32Array([-1,-1,.5,3,-1,.5,-1,3,.5]),3));let g=new et(f,d),m=this;this.enabled=!1,this.autoUpdate=!0,this.needsUpdate=!1,this.type=Ch;let x=this.type;function v(I,N){let F=e.update(g);d.defines.VSM_SAMPLES!==I.blurSamples&&(d.defines.VSM_SAMPLES=I.blurSamples,p.defines.VSM_SAMPLES=I.blurSamples,d.needsUpdate=!0,p.needsUpdate=!0),I.mapPass===null&&(I.mapPass=new mn(r.x,r.y)),d.uniforms.shadow_pass.value=I.map.texture,d.uniforms.resolution.value=I.mapSize,d.uniforms.radius.value=I.radius,i.setRenderTarget(I.mapPass),i.clear(),i.renderBufferDirect(N,null,F,d,g,null),p.uniforms.shadow_pass.value=I.mapPass.texture,p.uniforms.resolution.value=I.mapSize,p.uniforms.radius.value=I.radius,i.setRenderTarget(I.map),i.clear(),i.renderBufferDirect(N,null,F,p,g,null)}function y(I,N,F,L){let H=null,$=F.isPointLight===!0?I.customDistanceMaterial:I.customDepthMaterial;if($!==void 0)H=$;else if(H=F.isPointLight===!0?h:o,i.localClippingEnabled&&N.clipShadows===!0&&Array.isArray(N.clippingPlanes)&&N.clippingPlanes.length!==0||N.displacementMap&&N.displacementScale!==0||N.alphaMap&&N.alphaTest>0||N.map&&N.alphaTest>0||N.alphaToCoverage===!0){let W=H.uuid,ne=N.uuid,j=c[W];j===void 0&&(j={},c[W]=j);let re=j[ne];re===void 0&&(re=H.clone(),j[ne]=re,N.addEventListener("dispose",w)),H=re}return H.visible=N.visible,H.wireframe=N.wireframe,H.side=L===Ei?N.shadowSide!==null?N.shadowSide:N.side:N.shadowSide!==null?N.shadowSide:l[N.side],H.alphaMap=N.alphaMap,H.alphaTest=N.alphaToCoverage===!0?.5:N.alphaTest,H.map=N.map,H.clipShadows=N.clipShadows,H.clippingPlanes=N.clippingPlanes,H.clipIntersection=N.clipIntersection,H.displacementMap=N.displacementMap,H.displacementScale=N.displacementScale,H.displacementBias=N.displacementBias,H.wireframeLinewidth=N.wireframeLinewidth,H.linewidth=N.linewidth,F.isPointLight===!0&&H.isMeshDistanceMaterial===!0&&(i.properties.get(H).light=F),H}function S(I,N,F,L,H){if(I.visible===!1)return;if(I.layers.test(N.layers)&&(I.isMesh||I.isLine||I.isPoints)&&(I.castShadow||I.receiveShadow&&H===Ei)&&(!I.frustumCulled||n.intersectsObject(I))){I.modelViewMatrix.multiplyMatrices(F.matrixWorldInverse,I.matrixWorld);let W=e.update(I),ne=I.material;if(Array.isArray(ne)){let j=W.groups;for(let re=0,Y=j.length;re<Y;re++){let he=j[re],se=ne[he.materialIndex];if(se&&se.visible){let be=y(I,se,L,H);I.onBeforeShadow(i,I,N,F,W,be,he),i.renderBufferDirect(F,null,W,be,I,he),I.onAfterShadow(i,I,N,F,W,be,he)}}}else if(ne.visible){let j=y(I,ne,L,H);I.onBeforeShadow(i,I,N,F,W,j,null),i.renderBufferDirect(F,null,W,j,I,null),I.onAfterShadow(i,I,N,F,W,j,null)}}let $=I.children;for(let W=0,ne=$.length;W<ne;W++)S($[W],N,F,L,H)}function w(I){I.target.removeEventListener("dispose",w);for(let N in c){let F=c[N],L=I.target.uuid;L in F&&(F[L].dispose(),delete F[L])}}this.render=function(I,N,F){if(m.enabled===!1||m.autoUpdate===!1&&m.needsUpdate===!1||I.length===0)return;let L=i.getRenderTarget(),H=i.getActiveCubeFace(),$=i.getActiveMipmapLevel(),W=i.state;W.setBlending(wi),W.buffers.depth.getReversed()===!0?W.buffers.color.setClear(0,0,0,0):W.buffers.color.setClear(1,1,1,1),W.buffers.depth.setTest(!0),W.setScissorTest(!1);let ne=x!==Ei&&this.type===Ei,j=x===Ei&&this.type!==Ei;for(let re=0,Y=I.length;re<Y;re++){let he=I[re],se=he.shadow;if(se===void 0){console.warn("THREE.WebGLShadowMap:",he,"has no shadow.");continue}if(se.autoUpdate===!1&&se.needsUpdate===!1)continue;r.copy(se.mapSize);let be=se.getFrameExtents();if(r.multiply(be),s.copy(se.mapSize),(r.x>u||r.y>u)&&(r.x>u&&(s.x=Math.floor(u/be.x),r.x=s.x*be.x,se.mapSize.x=s.x),r.y>u&&(s.y=Math.floor(u/be.y),r.y=s.y*be.y,se.mapSize.y=s.y)),se.map===null||ne===!0||j===!0){let Fe=this.type!==Ei?{minFilter:bi,magFilter:bi}:{};se.map!==null&&se.map.dispose(),se.map=new mn(r.x,r.y,Fe),se.map.texture.name=he.name+".shadowMap",se.camera.updateProjectionMatrix()}i.setRenderTarget(se.map),i.clear();let ze=se.getViewportCount();for(let Fe=0;Fe<ze;Fe++){let De=se.getViewport(Fe);a.set(s.x*De.x,s.y*De.y,s.x*De.z,s.y*De.w),W.viewport(a),se.updateMatrices(he,Fe),n=se.getFrustum(),S(N,F,se.camera,he,this.type)}se.isPointLightShadow!==!0&&this.type===Ei&&v(se,F),se.needsUpdate=!1}x=this.type,m.needsUpdate=!1,i.setRenderTarget(L,H,$)}}var ox={[Bl]:Ol,[zl]:Gl,[kl]:Vl,[ja]:Hl,[Ol]:Bl,[Gl]:zl,[Vl]:kl,[Hl]:ja};function lx(i,e){let t=new function(){let T=!1,P=new bt,k=null,B=new bt(0,0,0,0);return{setMask:function(ae){k===ae||T||(i.colorMask(ae,ae,ae,ae),k=ae)},setLocked:function(ae){T=ae},setClear:function(ae,J,te,ve,Te){Te===!0&&(ae*=ve,J*=ve,te*=ve),P.set(ae,J,te,ve),B.equals(P)===!1&&(i.clearColor(ae,J,te,ve),B.copy(P))},reset:function(){T=!1,k=null,B.set(-1,0,0,0)}}},n=new function(){let T=!1,P=!1,k=null,B=null,ae=null;return{setReversed:function(J){if(P!==J){let te=e.get("EXT_clip_control");J?te.clipControlEXT(te.LOWER_LEFT_EXT,te.ZERO_TO_ONE_EXT):te.clipControlEXT(te.LOWER_LEFT_EXT,te.NEGATIVE_ONE_TO_ONE_EXT),P=J;let ve=ae;ae=null,this.setClear(ve)}},getReversed:function(){return P},setTest:function(J){J?de(i.DEPTH_TEST):le(i.DEPTH_TEST)},setMask:function(J){k===J||T||(i.depthMask(J),k=J)},setFunc:function(J){if(P&&(J=ox[J]),B!==J){switch(J){case Bl:i.depthFunc(i.NEVER);break;case Ol:i.depthFunc(i.ALWAYS);break;case zl:i.depthFunc(i.LESS);break;case ja:i.depthFunc(i.LEQUAL);break;case kl:i.depthFunc(i.EQUAL);break;case Hl:i.depthFunc(i.GEQUAL);break;case Gl:i.depthFunc(i.GREATER);break;case Vl:i.depthFunc(i.NOTEQUAL);break;default:i.depthFunc(i.LEQUAL)}B=J}},setLocked:function(J){T=J},setClear:function(J){ae!==J&&(P&&(J=1-J),i.clearDepth(J),ae=J)},reset:function(){T=!1,k=null,B=null,ae=null,P=!1}}},r=new function(){let T=!1,P=null,k=null,B=null,ae=null,J=null,te=null,ve=null,Te=null;return{setTest:function(xe){T||(xe?de(i.STENCIL_TEST):le(i.STENCIL_TEST))},setMask:function(xe){P===xe||T||(i.stencilMask(xe),P=xe)},setFunc:function(xe,Pe,Ue){k===xe&&B===Pe&&ae===Ue||(i.stencilFunc(xe,Pe,Ue),k=xe,B=Pe,ae=Ue)},setOp:function(xe,Pe,Ue){J===xe&&te===Pe&&ve===Ue||(i.stencilOp(xe,Pe,Ue),J=xe,te=Pe,ve=Ue)},setLocked:function(xe){T=xe},setClear:function(xe){Te!==xe&&(i.clearStencil(xe),Te=xe)},reset:function(){T=!1,P=null,k=null,B=null,ae=null,J=null,te=null,ve=null,Te=null}}},s=new WeakMap,a=new WeakMap,o={},h={},c=new WeakMap,u=[],l=null,d=!1,p=null,f=null,g=null,m=null,x=null,v=null,y=null,S=new He(0,0,0),w=0,I=!1,N=null,F=null,L=null,H=null,$=null,W=i.getParameter(i.MAX_COMBINED_TEXTURE_IMAGE_UNITS),ne=!1,j=0,re=i.getParameter(i.VERSION);re.indexOf("WebGL")!==-1?(j=parseFloat(/^WebGL (\d)/.exec(re)[1]),ne=j>=1):re.indexOf("OpenGL ES")!==-1&&(j=parseFloat(/^OpenGL ES (\d)/.exec(re)[1]),ne=j>=2);let Y=null,he={},se=i.getParameter(i.SCISSOR_BOX),be=i.getParameter(i.VIEWPORT),ze=new bt().fromArray(se),Fe=new bt().fromArray(be);function De(T,P,k,B){let ae=new Uint8Array(4),J=i.createTexture();i.bindTexture(T,J),i.texParameteri(T,i.TEXTURE_MIN_FILTER,i.NEAREST),i.texParameteri(T,i.TEXTURE_MAG_FILTER,i.NEAREST);for(let te=0;te<k;te++)T===i.TEXTURE_3D||T===i.TEXTURE_2D_ARRAY?i.texImage3D(P,0,i.RGBA,1,1,B,0,i.RGBA,i.UNSIGNED_BYTE,ae):i.texImage2D(P+te,0,i.RGBA,1,1,0,i.RGBA,i.UNSIGNED_BYTE,ae);return J}let ce={};function de(T){o[T]!==!0&&(i.enable(T),o[T]=!0)}function le(T){o[T]!==!1&&(i.disable(T),o[T]=!1)}ce[i.TEXTURE_2D]=De(i.TEXTURE_2D,i.TEXTURE_2D,1),ce[i.TEXTURE_CUBE_MAP]=De(i.TEXTURE_CUBE_MAP,i.TEXTURE_CUBE_MAP_POSITIVE_X,6),ce[i.TEXTURE_2D_ARRAY]=De(i.TEXTURE_2D_ARRAY,i.TEXTURE_2D_ARRAY,1,1),ce[i.TEXTURE_3D]=De(i.TEXTURE_3D,i.TEXTURE_3D,1,1),t.setClear(0,0,0,1),n.setClear(1),r.setClear(0),de(i.DEPTH_TEST),n.setFunc(ja),A(!1),q(Rh),de(i.CULL_FACE),C(wi);let Be={[Vs]:i.FUNC_ADD,[Pp]:i.FUNC_SUBTRACT,[Ip]:i.FUNC_REVERSE_SUBTRACT};Be[Lp]=i.MIN,Be[Dp]=i.MAX;let Je={[Up]:i.ZERO,[Np]:i.ONE,[Fp]:i.SRC_COLOR,[Op]:i.SRC_ALPHA,[Wp]:i.SRC_ALPHA_SATURATE,[Gp]:i.DST_COLOR,[kp]:i.DST_ALPHA,[Bp]:i.ONE_MINUS_SRC_COLOR,[zp]:i.ONE_MINUS_SRC_ALPHA,[Vp]:i.ONE_MINUS_DST_COLOR,[Hp]:i.ONE_MINUS_DST_ALPHA,[Xp]:i.CONSTANT_COLOR,[jp]:i.ONE_MINUS_CONSTANT_COLOR,[qp]:i.CONSTANT_ALPHA,[Yp]:i.ONE_MINUS_CONSTANT_ALPHA};function C(T,P,k,B,ae,J,te,ve,Te,xe){if(T!==wi){if(d===!1&&(de(i.BLEND),d=!0),T===Cp)ae=ae||P,J=J||k,te=te||B,P===f&&ae===x||(i.blendEquationSeparate(Be[P],Be[ae]),f=P,x=ae),k===g&&B===m&&J===v&&te===y||(i.blendFuncSeparate(Je[k],Je[B],Je[J],Je[te]),g=k,m=B,v=J,y=te),ve.equals(S)!==!1&&Te===w||(i.blendColor(ve.r,ve.g,ve.b,Te),S.copy(ve),w=Te),p=T,I=!1;else if(T!==p||xe!==I){if(f===Vs&&x===Vs||(i.blendEquation(i.FUNC_ADD),f=Vs,x=Vs),xe)switch(T){case Yr:i.blendFuncSeparate(i.ONE,i.ONE_MINUS_SRC_ALPHA,i.ONE,i.ONE_MINUS_SRC_ALPHA);break;case Pn:i.blendFunc(i.ONE,i.ONE);break;case Ph:i.blendFuncSeparate(i.ZERO,i.ONE_MINUS_SRC_COLOR,i.ZERO,i.ONE);break;case Ih:i.blendFuncSeparate(i.DST_COLOR,i.ONE_MINUS_SRC_ALPHA,i.ZERO,i.ONE);break;default:console.error("THREE.WebGLState: Invalid blending: ",T)}else switch(T){case Yr:i.blendFuncSeparate(i.SRC_ALPHA,i.ONE_MINUS_SRC_ALPHA,i.ONE,i.ONE_MINUS_SRC_ALPHA);break;case Pn:i.blendFuncSeparate(i.SRC_ALPHA,i.ONE,i.ONE,i.ONE);break;case Ph:console.error("THREE.WebGLState: SubtractiveBlending requires material.premultipliedAlpha = true");break;case Ih:console.error("THREE.WebGLState: MultiplyBlending requires material.premultipliedAlpha = true");break;default:console.error("THREE.WebGLState: Invalid blending: ",T)}g=null,m=null,v=null,y=null,S.set(0,0,0),w=0,p=T,I=xe}}else d===!0&&(le(i.BLEND),d=!1)}function A(T){N!==T&&(T?i.frontFace(i.CW):i.frontFace(i.CCW),N=T)}function q(T){T!==wp?(de(i.CULL_FACE),T!==F&&(T===Rh?i.cullFace(i.BACK):T===Ap?i.cullFace(i.FRONT):i.cullFace(i.FRONT_AND_BACK))):le(i.CULL_FACE),F=T}function O(T,P,k){T?(de(i.POLYGON_OFFSET_FILL),H===P&&$===k||(i.polygonOffset(P,k),H=P,$=k)):le(i.POLYGON_OFFSET_FILL)}return{buffers:{color:t,depth:n,stencil:r},enable:de,disable:le,bindFramebuffer:function(T,P){return h[T]!==P&&(i.bindFramebuffer(T,P),h[T]=P,T===i.DRAW_FRAMEBUFFER&&(h[i.FRAMEBUFFER]=P),T===i.FRAMEBUFFER&&(h[i.DRAW_FRAMEBUFFER]=P),!0)},drawBuffers:function(T,P){let k=u,B=!1;if(T){k=c.get(P),k===void 0&&(k=[],c.set(P,k));let ae=T.textures;if(k.length!==ae.length||k[0]!==i.COLOR_ATTACHMENT0){for(let J=0,te=ae.length;J<te;J++)k[J]=i.COLOR_ATTACHMENT0+J;k.length=ae.length,B=!0}}else k[0]!==i.BACK&&(k[0]=i.BACK,B=!0);B&&i.drawBuffers(k)},useProgram:function(T){return l!==T&&(i.useProgram(T),l=T,!0)},setBlending:C,setMaterial:function(T,P){T.side===Ft?le(i.CULL_FACE):de(i.CULL_FACE);let k=T.side===Yt;P&&(k=!k),A(k),T.blending===Yr&&T.transparent===!1?C(wi):C(T.blending,T.blendEquation,T.blendSrc,T.blendDst,T.blendEquationAlpha,T.blendSrcAlpha,T.blendDstAlpha,T.blendColor,T.blendAlpha,T.premultipliedAlpha),n.setFunc(T.depthFunc),n.setTest(T.depthTest),n.setMask(T.depthWrite),t.setMask(T.colorWrite);let B=T.stencilWrite;r.setTest(B),B&&(r.setMask(T.stencilWriteMask),r.setFunc(T.stencilFunc,T.stencilRef,T.stencilFuncMask),r.setOp(T.stencilFail,T.stencilZFail,T.stencilZPass)),O(T.polygonOffset,T.polygonOffsetFactor,T.polygonOffsetUnits),T.alphaToCoverage===!0?de(i.SAMPLE_ALPHA_TO_COVERAGE):le(i.SAMPLE_ALPHA_TO_COVERAGE)},setFlipSided:A,setCullFace:q,setLineWidth:function(T){T!==L&&(ne&&i.lineWidth(T),L=T)},setPolygonOffset:O,setScissorTest:function(T){T?de(i.SCISSOR_TEST):le(i.SCISSOR_TEST)},activeTexture:function(T){T===void 0&&(T=i.TEXTURE0+W-1),Y!==T&&(i.activeTexture(T),Y=T)},bindTexture:function(T,P,k){k===void 0&&(k=Y===null?i.TEXTURE0+W-1:Y);let B=he[k];B===void 0&&(B={type:void 0,texture:void 0},he[k]=B),B.type===T&&B.texture===P||(Y!==k&&(i.activeTexture(k),Y=k),i.bindTexture(T,P||ce[T]),B.type=T,B.texture=P)},unbindTexture:function(){let T=he[Y];T!==void 0&&T.type!==void 0&&(i.bindTexture(T.type,null),T.type=void 0,T.texture=void 0)},compressedTexImage2D:function(){try{i.compressedTexImage2D(...arguments)}catch(T){console.error("THREE.WebGLState:",T)}},compressedTexImage3D:function(){try{i.compressedTexImage3D(...arguments)}catch(T){console.error("THREE.WebGLState:",T)}},texImage2D:function(){try{i.texImage2D(...arguments)}catch(T){console.error("THREE.WebGLState:",T)}},texImage3D:function(){try{i.texImage3D(...arguments)}catch(T){console.error("THREE.WebGLState:",T)}},updateUBOMapping:function(T,P){let k=a.get(P);k===void 0&&(k=new WeakMap,a.set(P,k));let B=k.get(T);B===void 0&&(B=i.getUniformBlockIndex(P,T.name),k.set(T,B))},uniformBlockBinding:function(T,P){let k=a.get(P).get(T);s.get(P)!==k&&(i.uniformBlockBinding(P,k,T.__bindingPointIndex),s.set(P,k))},texStorage2D:function(){try{i.texStorage2D(...arguments)}catch(T){console.error("THREE.WebGLState:",T)}},texStorage3D:function(){try{i.texStorage3D(...arguments)}catch(T){console.error("THREE.WebGLState:",T)}},texSubImage2D:function(){try{i.texSubImage2D(...arguments)}catch(T){console.error("THREE.WebGLState:",T)}},texSubImage3D:function(){try{i.texSubImage3D(...arguments)}catch(T){console.error("THREE.WebGLState:",T)}},compressedTexSubImage2D:function(){try{i.compressedTexSubImage2D(...arguments)}catch(T){console.error("THREE.WebGLState:",T)}},compressedTexSubImage3D:function(){try{i.compressedTexSubImage3D(...arguments)}catch(T){console.error("THREE.WebGLState:",T)}},scissor:function(T){ze.equals(T)===!1&&(i.scissor(T.x,T.y,T.z,T.w),ze.copy(T))},viewport:function(T){Fe.equals(T)===!1&&(i.viewport(T.x,T.y,T.z,T.w),Fe.copy(T))},reset:function(){i.disable(i.BLEND),i.disable(i.CULL_FACE),i.disable(i.DEPTH_TEST),i.disable(i.POLYGON_OFFSET_FILL),i.disable(i.SCISSOR_TEST),i.disable(i.STENCIL_TEST),i.disable(i.SAMPLE_ALPHA_TO_COVERAGE),i.blendEquation(i.FUNC_ADD),i.blendFunc(i.ONE,i.ZERO),i.blendFuncSeparate(i.ONE,i.ZERO,i.ONE,i.ZERO),i.blendColor(0,0,0,0),i.colorMask(!0,!0,!0,!0),i.clearColor(0,0,0,0),i.depthMask(!0),i.depthFunc(i.LESS),n.setReversed(!1),i.clearDepth(1),i.stencilMask(4294967295),i.stencilFunc(i.ALWAYS,0,4294967295),i.stencilOp(i.KEEP,i.KEEP,i.KEEP),i.clearStencil(0),i.cullFace(i.BACK),i.frontFace(i.CCW),i.polygonOffset(0,0),i.activeTexture(i.TEXTURE0),i.bindFramebuffer(i.FRAMEBUFFER,null),i.bindFramebuffer(i.DRAW_FRAMEBUFFER,null),i.bindFramebuffer(i.READ_FRAMEBUFFER,null),i.useProgram(null),i.lineWidth(1),i.scissor(0,0,i.canvas.width,i.canvas.height),i.viewport(0,0,i.canvas.width,i.canvas.height),o={},Y=null,he={},h={},c=new WeakMap,u=[],l=null,d=!1,p=null,f=null,g=null,m=null,x=null,v=null,y=null,S=new He(0,0,0),w=0,I=!1,N=null,F=null,L=null,H=null,$=null,ze.set(0,0,i.canvas.width,i.canvas.height),Fe.set(0,0,i.canvas.width,i.canvas.height),t.reset(),n.reset(),r.reset()}}}function cx(i,e,t,n,r,s,a){let o=e.has("WEBGL_multisampled_render_to_texture")?e.get("WEBGL_multisampled_render_to_texture"):null,h=typeof navigator!="undefined"&&/OculusBrowser/g.test(navigator.userAgent),c=new ge,u=new WeakMap,l,d=new WeakMap,p=!1;try{p=typeof OffscreenCanvas!="undefined"&&new OffscreenCanvas(1,1).getContext("2d")!==null}catch(C){}function f(C,A){return p?new OffscreenCanvas(C,A):Is("canvas")}function g(C,A,q){let O=1,T=Je(C);if((T.width>q||T.height>q)&&(O=q/Math.max(T.width,T.height)),O<1){if(typeof HTMLImageElement!="undefined"&&C instanceof HTMLImageElement||typeof HTMLCanvasElement!="undefined"&&C instanceof HTMLCanvasElement||typeof ImageBitmap!="undefined"&&C instanceof ImageBitmap||typeof VideoFrame!="undefined"&&C instanceof VideoFrame){let P=Math.floor(O*T.width),k=Math.floor(O*T.height);l===void 0&&(l=f(P,k));let B=A?f(P,k):l;return B.width=P,B.height=k,B.getContext("2d").drawImage(C,0,0,P,k),console.warn("THREE.WebGLRenderer: Texture has been resized from ("+T.width+"x"+T.height+") to ("+P+"x"+k+")."),B}return"data"in C&&console.warn("THREE.WebGLRenderer: Image in DataTexture is too big ("+T.width+"x"+T.height+")."),C}return C}function m(C){return C.generateMipmaps}function x(C){i.generateMipmap(C)}function v(C){return C.isWebGLCubeRenderTarget?i.TEXTURE_CUBE_MAP:C.isWebGL3DRenderTarget?i.TEXTURE_3D:C.isWebGLArrayRenderTarget||C.isCompressedArrayTexture?i.TEXTURE_2D_ARRAY:i.TEXTURE_2D}function y(C,A,q,O,T=!1){if(C!==null){if(i[C]!==void 0)return i[C];console.warn("THREE.WebGLRenderer: Attempt to use non-existing WebGL internal format '"+C+"'")}let P=A;if(A===i.RED&&(q===i.FLOAT&&(P=i.R32F),q===i.HALF_FLOAT&&(P=i.R16F),q===i.UNSIGNED_BYTE&&(P=i.R8)),A===i.RED_INTEGER&&(q===i.UNSIGNED_BYTE&&(P=i.R8UI),q===i.UNSIGNED_SHORT&&(P=i.R16UI),q===i.UNSIGNED_INT&&(P=i.R32UI),q===i.BYTE&&(P=i.R8I),q===i.SHORT&&(P=i.R16I),q===i.INT&&(P=i.R32I)),A===i.RG&&(q===i.FLOAT&&(P=i.RG32F),q===i.HALF_FLOAT&&(P=i.RG16F),q===i.UNSIGNED_BYTE&&(P=i.RG8)),A===i.RG_INTEGER&&(q===i.UNSIGNED_BYTE&&(P=i.RG8UI),q===i.UNSIGNED_SHORT&&(P=i.RG16UI),q===i.UNSIGNED_INT&&(P=i.RG32UI),q===i.BYTE&&(P=i.RG8I),q===i.SHORT&&(P=i.RG16I),q===i.INT&&(P=i.RG32I)),A===i.RGB_INTEGER&&(q===i.UNSIGNED_BYTE&&(P=i.RGB8UI),q===i.UNSIGNED_SHORT&&(P=i.RGB16UI),q===i.UNSIGNED_INT&&(P=i.RGB32UI),q===i.BYTE&&(P=i.RGB8I),q===i.SHORT&&(P=i.RGB16I),q===i.INT&&(P=i.RGB32I)),A===i.RGBA_INTEGER&&(q===i.UNSIGNED_BYTE&&(P=i.RGBA8UI),q===i.UNSIGNED_SHORT&&(P=i.RGBA16UI),q===i.UNSIGNED_INT&&(P=i.RGBA32UI),q===i.BYTE&&(P=i.RGBA8I),q===i.SHORT&&(P=i.RGBA16I),q===i.INT&&(P=i.RGBA32I)),A===i.RGB&&(q===i.UNSIGNED_INT_5_9_9_9_REV&&(P=i.RGB9_E5),q===i.UNSIGNED_INT_10F_11F_11F_REV&&(P=i.R11F_G11F_B10F)),A===i.RGBA){let k=T?Ea:yt.getTransfer(O);q===i.FLOAT&&(P=i.RGBA32F),q===i.HALF_FLOAT&&(P=i.RGBA16F),q===i.UNSIGNED_BYTE&&(P=k===Mt?i.SRGB8_ALPHA8:i.RGBA8),q===i.UNSIGNED_SHORT_4_4_4_4&&(P=i.RGBA4),q===i.UNSIGNED_SHORT_5_5_5_1&&(P=i.RGB5_A1)}return P!==i.R16F&&P!==i.R32F&&P!==i.RG16F&&P!==i.RG32F&&P!==i.RGBA16F&&P!==i.RGBA32F||e.get("EXT_color_buffer_float"),P}function S(C,A){let q;return C?A===null||A===Zr||A===qs?q=i.DEPTH24_STENCIL8:A===ri?q=i.DEPTH32F_STENCIL8:A===Xs&&(q=i.DEPTH24_STENCIL8,console.warn("DepthTexture: 16 bit depth attachment is not supported with stencil. Using 24-bit attachment.")):A===null||A===Zr||A===qs?q=i.DEPTH_COMPONENT24:A===ri?q=i.DEPTH_COMPONENT32F:A===Xs&&(q=i.DEPTH_COMPONENT16),q}function w(C,A){return m(C)===!0||C.isFramebufferTexture&&C.minFilter!==bi&&C.minFilter!==Si?Math.log2(Math.max(A.width,A.height))+1:C.mipmaps!==void 0&&C.mipmaps.length>0?C.mipmaps.length:C.isCompressedTexture&&Array.isArray(C.image)?A.mipmaps.length:1}function I(C){let A=C.target;A.removeEventListener("dispose",I),(function(q){let O=n.get(q);if(O.__webglInit===void 0)return;let T=q.source,P=d.get(T);if(P){let k=P[O.__cacheKey];k.usedTimes--,k.usedTimes===0&&F(q),Object.keys(P).length===0&&d.delete(T)}n.remove(q)})(A),A.isVideoTexture&&u.delete(A)}function N(C){let A=C.target;A.removeEventListener("dispose",N),(function(q){let O=n.get(q);if(q.depthTexture&&(q.depthTexture.dispose(),n.remove(q.depthTexture)),q.isWebGLCubeRenderTarget)for(let P=0;P<6;P++){if(Array.isArray(O.__webglFramebuffer[P]))for(let k=0;k<O.__webglFramebuffer[P].length;k++)i.deleteFramebuffer(O.__webglFramebuffer[P][k]);else i.deleteFramebuffer(O.__webglFramebuffer[P]);O.__webglDepthbuffer&&i.deleteRenderbuffer(O.__webglDepthbuffer[P])}else{if(Array.isArray(O.__webglFramebuffer))for(let P=0;P<O.__webglFramebuffer.length;P++)i.deleteFramebuffer(O.__webglFramebuffer[P]);else i.deleteFramebuffer(O.__webglFramebuffer);if(O.__webglDepthbuffer&&i.deleteRenderbuffer(O.__webglDepthbuffer),O.__webglMultisampledFramebuffer&&i.deleteFramebuffer(O.__webglMultisampledFramebuffer),O.__webglColorRenderbuffer)for(let P=0;P<O.__webglColorRenderbuffer.length;P++)O.__webglColorRenderbuffer[P]&&i.deleteRenderbuffer(O.__webglColorRenderbuffer[P]);O.__webglDepthRenderbuffer&&i.deleteRenderbuffer(O.__webglDepthRenderbuffer)}let T=q.textures;for(let P=0,k=T.length;P<k;P++){let B=n.get(T[P]);B.__webglTexture&&(i.deleteTexture(B.__webglTexture),a.memory.textures--),n.remove(T[P])}n.remove(q)})(A)}function F(C){let A=n.get(C);i.deleteTexture(A.__webglTexture);let q=C.source;delete d.get(q)[A.__cacheKey],a.memory.textures--}let L=0;function H(C,A){let q=n.get(C);if(C.isVideoTexture&&(function(O){let T=a.render.frame;u.get(O)!==T&&(u.set(O,T),O.update())})(C),C.isRenderTargetTexture===!1&&C.isExternalTexture!==!0&&C.version>0&&q.__version!==C.version){let O=C.image;if(O===null)console.warn("THREE.WebGLRenderer: Texture marked for update but no image data found.");else{if(O.complete!==!1)return void he(q,C,A);console.warn("THREE.WebGLRenderer: Texture marked for update but image is incomplete")}}else C.isExternalTexture&&(q.__webglTexture=C.sourceTexture?C.sourceTexture:null);t.bindTexture(i.TEXTURE_2D,q.__webglTexture,i.TEXTURE0+A)}let $={[Mi]:i.REPEAT,[Cs]:i.CLAMP_TO_EDGE,[Qo]:i.MIRRORED_REPEAT},W={[bi]:i.NEAREST,[sf]:i.NEAREST_MIPMAP_NEAREST,[Ya]:i.NEAREST_MIPMAP_LINEAR,[Si]:i.LINEAR,[ql]:i.LINEAR_MIPMAP_NEAREST,[$i]:i.LINEAR_MIPMAP_LINEAR},ne={[df]:i.NEVER,[xf]:i.ALWAYS,[pf]:i.LESS,[pu]:i.LEQUAL,[ff]:i.EQUAL,[vf]:i.GEQUAL,[mf]:i.GREATER,[gf]:i.NOTEQUAL};function j(C,A){if(A.type!==ri||e.has("OES_texture_float_linear")!==!1||A.magFilter!==Si&&A.magFilter!==ql&&A.magFilter!==Ya&&A.magFilter!==$i&&A.minFilter!==Si&&A.minFilter!==ql&&A.minFilter!==Ya&&A.minFilter!==$i||console.warn("THREE.WebGLRenderer: Unable to use linear filtering with floating point textures. OES_texture_float_linear not supported on this device."),i.texParameteri(C,i.TEXTURE_WRAP_S,$[A.wrapS]),i.texParameteri(C,i.TEXTURE_WRAP_T,$[A.wrapT]),C!==i.TEXTURE_3D&&C!==i.TEXTURE_2D_ARRAY||i.texParameteri(C,i.TEXTURE_WRAP_R,$[A.wrapR]),i.texParameteri(C,i.TEXTURE_MAG_FILTER,W[A.magFilter]),i.texParameteri(C,i.TEXTURE_MIN_FILTER,W[A.minFilter]),A.compareFunction&&(i.texParameteri(C,i.TEXTURE_COMPARE_MODE,i.COMPARE_REF_TO_TEXTURE),i.texParameteri(C,i.TEXTURE_COMPARE_FUNC,ne[A.compareFunction])),e.has("EXT_texture_filter_anisotropic")===!0){if(A.magFilter===bi||A.minFilter!==Ya&&A.minFilter!==$i||A.type===ri&&e.has("OES_texture_float_linear")===!1)return;if(A.anisotropy>1||n.get(A).__currentAnisotropy){let q=e.get("EXT_texture_filter_anisotropic");i.texParameterf(C,q.TEXTURE_MAX_ANISOTROPY_EXT,Math.min(A.anisotropy,r.getMaxAnisotropy())),n.get(A).__currentAnisotropy=A.anisotropy}}}function re(C,A){let q=!1;C.__webglInit===void 0&&(C.__webglInit=!0,A.addEventListener("dispose",I));let O=A.source,T=d.get(O);T===void 0&&(T={},d.set(O,T));let P=(function(k){let B=[];return B.push(k.wrapS),B.push(k.wrapT),B.push(k.wrapR||0),B.push(k.magFilter),B.push(k.minFilter),B.push(k.anisotropy),B.push(k.internalFormat),B.push(k.format),B.push(k.type),B.push(k.generateMipmaps),B.push(k.premultiplyAlpha),B.push(k.flipY),B.push(k.unpackAlignment),B.push(k.colorSpace),B.join()})(A);if(P!==C.__cacheKey){T[P]===void 0&&(T[P]={texture:i.createTexture(),usedTimes:0},a.memory.textures++,q=!0),T[P].usedTimes++;let k=T[C.__cacheKey];k!==void 0&&(T[C.__cacheKey].usedTimes--,k.usedTimes===0&&F(A)),C.__cacheKey=P,C.__webglTexture=T[P].texture}return q}function Y(C,A,q){return Math.floor(Math.floor(C/q)/A)}function he(C,A,q){let O=i.TEXTURE_2D;(A.isDataArrayTexture||A.isCompressedArrayTexture)&&(O=i.TEXTURE_2D_ARRAY),A.isData3DTexture&&(O=i.TEXTURE_3D);let T=re(C,A),P=A.source;t.bindTexture(O,C.__webglTexture,i.TEXTURE0+q);let k=n.get(P);if(P.version!==k.__version||T===!0){t.activeTexture(i.TEXTURE0+q);let B=yt.getPrimaries(yt.workingColorSpace),ae=A.colorSpace===Kr?null:yt.getPrimaries(A.colorSpace),J=A.colorSpace===Kr||B===ae?i.NONE:i.BROWSER_DEFAULT_WEBGL;i.pixelStorei(i.UNPACK_FLIP_Y_WEBGL,A.flipY),i.pixelStorei(i.UNPACK_PREMULTIPLY_ALPHA_WEBGL,A.premultiplyAlpha),i.pixelStorei(i.UNPACK_ALIGNMENT,A.unpackAlignment),i.pixelStorei(i.UNPACK_COLORSPACE_CONVERSION_WEBGL,J);let te=g(A.image,!1,r.maxTextureSize);te=Be(A,te);let ve=s.convert(A.format,A.colorSpace),Te=s.convert(A.type),xe,Pe=y(A.internalFormat,ve,Te,A.colorSpace,A.isVideoTexture);j(O,A);let Ue=A.mipmaps,Ve=A.isVideoTexture!==!0,it=k.__version===void 0||T===!0,xt=P.dataReady,mt=w(A,te);if(A.isDepthTexture)Pe=S(A.format===Za,A.type),it&&(Ve?t.texStorage2D(i.TEXTURE_2D,1,Pe,te.width,te.height):t.texImage2D(i.TEXTURE_2D,0,Pe,te.width,te.height,0,ve,Te,null));else if(A.isDataTexture)if(Ue.length>0){Ve&&it&&t.texStorage2D(i.TEXTURE_2D,mt,Pe,Ue[0].width,Ue[0].height);for(let Ae=0,Xe=Ue.length;Ae<Xe;Ae++)xe=Ue[Ae],Ve?xt&&t.texSubImage2D(i.TEXTURE_2D,Ae,0,0,xe.width,xe.height,ve,Te,xe.data):t.texImage2D(i.TEXTURE_2D,Ae,Pe,xe.width,xe.height,0,ve,Te,xe.data);A.generateMipmaps=!1}else Ve?(it&&t.texStorage2D(i.TEXTURE_2D,mt,Pe,te.width,te.height),xt&&(function(Ae,Xe,tt,zt){let Ne=Ae.updateRanges;if(Ne.length===0)t.texSubImage2D(i.TEXTURE_2D,0,0,0,Xe.width,Xe.height,tt,zt,Xe.data);else{Ne.sort((G,_t)=>G.start-_t.start);let vt=0;for(let G=1;G<Ne.length;G++){let _t=Ne[vt],wt=Ne[G],ht=_t.start+_t.count,ut=Y(wt.start,Xe.width,4),xn=Y(_t.start,Xe.width,4);wt.start<=ht+1&&ut===xn&&Y(wt.start+wt.count-1,Xe.width,4)===ut?_t.count=Math.max(_t.count,wt.start+wt.count-_t.start):(++vt,Ne[vt]=wt)}Ne.length=vt+1;let nt=i.getParameter(i.UNPACK_ROW_LENGTH),Gt=i.getParameter(i.UNPACK_SKIP_PIXELS),Bt=i.getParameter(i.UNPACK_SKIP_ROWS);i.pixelStorei(i.UNPACK_ROW_LENGTH,Xe.width);for(let G=0,_t=Ne.length;G<_t;G++){let wt=Ne[G],ht=Math.floor(wt.start/4),ut=Math.ceil(wt.count/4),xn=ht%Xe.width,rn=Math.floor(ht/Xe.width),Zn=ut;i.pixelStorei(i.UNPACK_SKIP_PIXELS,xn),i.pixelStorei(i.UNPACK_SKIP_ROWS,rn),t.texSubImage2D(i.TEXTURE_2D,0,xn,rn,Zn,1,tt,zt,Xe.data)}Ae.clearUpdateRanges(),i.pixelStorei(i.UNPACK_ROW_LENGTH,nt),i.pixelStorei(i.UNPACK_SKIP_PIXELS,Gt),i.pixelStorei(i.UNPACK_SKIP_ROWS,Bt)}})(A,te,ve,Te)):t.texImage2D(i.TEXTURE_2D,0,Pe,te.width,te.height,0,ve,Te,te.data);else if(A.isCompressedTexture)if(A.isCompressedArrayTexture){Ve&&it&&t.texStorage3D(i.TEXTURE_2D_ARRAY,mt,Pe,Ue[0].width,Ue[0].height,te.depth);for(let Ae=0,Xe=Ue.length;Ae<Xe;Ae++)if(xe=Ue[Ae],A.format!==si)if(ve!==null)if(Ve){if(xt)if(A.layerUpdates.size>0){let tt=_u(xe.width,xe.height,A.format,A.type);for(let zt of A.layerUpdates){let Ne=xe.data.subarray(zt*tt/xe.data.BYTES_PER_ELEMENT,(zt+1)*tt/xe.data.BYTES_PER_ELEMENT);t.compressedTexSubImage3D(i.TEXTURE_2D_ARRAY,Ae,0,0,zt,xe.width,xe.height,1,ve,Ne)}A.clearLayerUpdates()}else t.compressedTexSubImage3D(i.TEXTURE_2D_ARRAY,Ae,0,0,0,xe.width,xe.height,te.depth,ve,xe.data)}else t.compressedTexImage3D(i.TEXTURE_2D_ARRAY,Ae,Pe,xe.width,xe.height,te.depth,0,xe.data,0,0);else console.warn("THREE.WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()");else Ve?xt&&t.texSubImage3D(i.TEXTURE_2D_ARRAY,Ae,0,0,0,xe.width,xe.height,te.depth,ve,Te,xe.data):t.texImage3D(i.TEXTURE_2D_ARRAY,Ae,Pe,xe.width,xe.height,te.depth,0,ve,Te,xe.data)}else{Ve&&it&&t.texStorage2D(i.TEXTURE_2D,mt,Pe,Ue[0].width,Ue[0].height);for(let Ae=0,Xe=Ue.length;Ae<Xe;Ae++)xe=Ue[Ae],A.format!==si?ve!==null?Ve?xt&&t.compressedTexSubImage2D(i.TEXTURE_2D,Ae,0,0,xe.width,xe.height,ve,xe.data):t.compressedTexImage2D(i.TEXTURE_2D,Ae,Pe,xe.width,xe.height,0,xe.data):console.warn("THREE.WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()"):Ve?xt&&t.texSubImage2D(i.TEXTURE_2D,Ae,0,0,xe.width,xe.height,ve,Te,xe.data):t.texImage2D(i.TEXTURE_2D,Ae,Pe,xe.width,xe.height,0,ve,Te,xe.data)}else if(A.isDataArrayTexture)if(Ve){if(it&&t.texStorage3D(i.TEXTURE_2D_ARRAY,mt,Pe,te.width,te.height,te.depth),xt)if(A.layerUpdates.size>0){let Ae=_u(te.width,te.height,A.format,A.type);for(let Xe of A.layerUpdates){let tt=te.data.subarray(Xe*Ae/te.data.BYTES_PER_ELEMENT,(Xe+1)*Ae/te.data.BYTES_PER_ELEMENT);t.texSubImage3D(i.TEXTURE_2D_ARRAY,0,0,0,Xe,te.width,te.height,1,ve,Te,tt)}A.clearLayerUpdates()}else t.texSubImage3D(i.TEXTURE_2D_ARRAY,0,0,0,0,te.width,te.height,te.depth,ve,Te,te.data)}else t.texImage3D(i.TEXTURE_2D_ARRAY,0,Pe,te.width,te.height,te.depth,0,ve,Te,te.data);else if(A.isData3DTexture)Ve?(it&&t.texStorage3D(i.TEXTURE_3D,mt,Pe,te.width,te.height,te.depth),xt&&t.texSubImage3D(i.TEXTURE_3D,0,0,0,0,te.width,te.height,te.depth,ve,Te,te.data)):t.texImage3D(i.TEXTURE_3D,0,Pe,te.width,te.height,te.depth,0,ve,Te,te.data);else if(A.isFramebufferTexture){if(it)if(Ve)t.texStorage2D(i.TEXTURE_2D,mt,Pe,te.width,te.height);else{let Ae=te.width,Xe=te.height;for(let tt=0;tt<mt;tt++)t.texImage2D(i.TEXTURE_2D,tt,Pe,Ae,Xe,0,ve,Te,null),Ae>>=1,Xe>>=1}}else if(Ue.length>0){if(Ve&&it){let Ae=Je(Ue[0]);t.texStorage2D(i.TEXTURE_2D,mt,Pe,Ae.width,Ae.height)}for(let Ae=0,Xe=Ue.length;Ae<Xe;Ae++)xe=Ue[Ae],Ve?xt&&t.texSubImage2D(i.TEXTURE_2D,Ae,0,0,ve,Te,xe):t.texImage2D(i.TEXTURE_2D,Ae,Pe,ve,Te,xe);A.generateMipmaps=!1}else if(Ve){if(it){let Ae=Je(te);t.texStorage2D(i.TEXTURE_2D,mt,Pe,Ae.width,Ae.height)}xt&&t.texSubImage2D(i.TEXTURE_2D,0,0,0,ve,Te,te)}else t.texImage2D(i.TEXTURE_2D,0,Pe,ve,Te,te);m(A)&&x(O),k.__version=P.version,A.onUpdate&&A.onUpdate(A)}C.__version=A.version}function se(C,A,q,O,T,P){let k=s.convert(q.format,q.colorSpace),B=s.convert(q.type),ae=y(q.internalFormat,k,B,q.colorSpace),J=n.get(A),te=n.get(q);if(te.__renderTarget=A,!J.__hasExternalTextures){let ve=Math.max(1,A.width>>P),Te=Math.max(1,A.height>>P);T===i.TEXTURE_3D||T===i.TEXTURE_2D_ARRAY?t.texImage3D(T,P,ae,ve,Te,A.depth,0,k,B,null):t.texImage2D(T,P,ae,ve,Te,0,k,B,null)}t.bindFramebuffer(i.FRAMEBUFFER,C),le(A)?o.framebufferTexture2DMultisampleEXT(i.FRAMEBUFFER,O,T,te.__webglTexture,0,de(A)):(T===i.TEXTURE_2D||T>=i.TEXTURE_CUBE_MAP_POSITIVE_X&&T<=i.TEXTURE_CUBE_MAP_NEGATIVE_Z)&&i.framebufferTexture2D(i.FRAMEBUFFER,O,T,te.__webglTexture,P),t.bindFramebuffer(i.FRAMEBUFFER,null)}function be(C,A,q){if(i.bindRenderbuffer(i.RENDERBUFFER,C),A.depthBuffer){let O=A.depthTexture,T=O&&O.isDepthTexture?O.type:null,P=S(A.stencilBuffer,T),k=A.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT,B=de(A);le(A)?o.renderbufferStorageMultisampleEXT(i.RENDERBUFFER,B,P,A.width,A.height):q?i.renderbufferStorageMultisample(i.RENDERBUFFER,B,P,A.width,A.height):i.renderbufferStorage(i.RENDERBUFFER,P,A.width,A.height),i.framebufferRenderbuffer(i.FRAMEBUFFER,k,i.RENDERBUFFER,C)}else{let O=A.textures;for(let T=0;T<O.length;T++){let P=O[T],k=s.convert(P.format,P.colorSpace),B=s.convert(P.type),ae=y(P.internalFormat,k,B,P.colorSpace),J=de(A);q&&le(A)===!1?i.renderbufferStorageMultisample(i.RENDERBUFFER,J,ae,A.width,A.height):le(A)?o.renderbufferStorageMultisampleEXT(i.RENDERBUFFER,J,ae,A.width,A.height):i.renderbufferStorage(i.RENDERBUFFER,ae,A.width,A.height)}}i.bindRenderbuffer(i.RENDERBUFFER,null)}function ze(C,A){if(A&&A.isWebGLCubeRenderTarget)throw new Error("Depth Texture with cube render targets is not supported");if(t.bindFramebuffer(i.FRAMEBUFFER,C),!A.depthTexture||!A.depthTexture.isDepthTexture)throw new Error("renderTarget.depthTexture must be an instance of THREE.DepthTexture");let q=n.get(A.depthTexture);q.__renderTarget=A,q.__webglTexture&&A.depthTexture.image.width===A.width&&A.depthTexture.image.height===A.height||(A.depthTexture.image.width=A.width,A.depthTexture.image.height=A.height,A.depthTexture.needsUpdate=!0),H(A.depthTexture,0);let O=q.__webglTexture,T=de(A);if(A.depthTexture.format===Ja)le(A)?o.framebufferTexture2DMultisampleEXT(i.FRAMEBUFFER,i.DEPTH_ATTACHMENT,i.TEXTURE_2D,O,0,T):i.framebufferTexture2D(i.FRAMEBUFFER,i.DEPTH_ATTACHMENT,i.TEXTURE_2D,O,0);else{if(A.depthTexture.format!==Za)throw new Error("Unknown depthTexture format");le(A)?o.framebufferTexture2DMultisampleEXT(i.FRAMEBUFFER,i.DEPTH_STENCIL_ATTACHMENT,i.TEXTURE_2D,O,0,T):i.framebufferTexture2D(i.FRAMEBUFFER,i.DEPTH_STENCIL_ATTACHMENT,i.TEXTURE_2D,O,0)}}function Fe(C){let A=n.get(C),q=C.isWebGLCubeRenderTarget===!0;if(A.__boundDepthTexture!==C.depthTexture){let O=C.depthTexture;if(A.__depthDisposeCallback&&A.__depthDisposeCallback(),O){let T=()=>{delete A.__boundDepthTexture,delete A.__depthDisposeCallback,O.removeEventListener("dispose",T)};O.addEventListener("dispose",T),A.__depthDisposeCallback=T}A.__boundDepthTexture=O}if(C.depthTexture&&!A.__autoAllocateDepthBuffer){if(q)throw new Error("target.depthTexture not supported in Cube render targets");let O=C.texture.mipmaps;O&&O.length>0?ze(A.__webglFramebuffer[0],C):ze(A.__webglFramebuffer,C)}else if(q){A.__webglDepthbuffer=[];for(let O=0;O<6;O++)if(t.bindFramebuffer(i.FRAMEBUFFER,A.__webglFramebuffer[O]),A.__webglDepthbuffer[O]===void 0)A.__webglDepthbuffer[O]=i.createRenderbuffer(),be(A.__webglDepthbuffer[O],C,!1);else{let T=C.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT,P=A.__webglDepthbuffer[O];i.bindRenderbuffer(i.RENDERBUFFER,P),i.framebufferRenderbuffer(i.FRAMEBUFFER,T,i.RENDERBUFFER,P)}}else{let O=C.texture.mipmaps;if(O&&O.length>0?t.bindFramebuffer(i.FRAMEBUFFER,A.__webglFramebuffer[0]):t.bindFramebuffer(i.FRAMEBUFFER,A.__webglFramebuffer),A.__webglDepthbuffer===void 0)A.__webglDepthbuffer=i.createRenderbuffer(),be(A.__webglDepthbuffer,C,!1);else{let T=C.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT,P=A.__webglDepthbuffer;i.bindRenderbuffer(i.RENDERBUFFER,P),i.framebufferRenderbuffer(i.FRAMEBUFFER,T,i.RENDERBUFFER,P)}}t.bindFramebuffer(i.FRAMEBUFFER,null)}let De=[],ce=[];function de(C){return Math.min(r.maxSamples,C.samples)}function le(C){let A=n.get(C);return C.samples>0&&e.has("WEBGL_multisampled_render_to_texture")===!0&&A.__useRenderToTexture!==!1}function Be(C,A){let q=C.colorSpace,O=C.format,T=C.type;return C.isCompressedTexture===!0||C.isVideoTexture===!0||q!==Vr&&q!==Kr&&(yt.getTransfer(q)===Mt?O===si&&T===Ai||console.warn("THREE.WebGLTextures: sRGB encoded textures have to use RGBAFormat and UnsignedByteType."):console.error("THREE.WebGLTextures: Unsupported texture color space:",q)),A}function Je(C){return typeof HTMLImageElement!="undefined"&&C instanceof HTMLImageElement?(c.width=C.naturalWidth||C.width,c.height=C.naturalHeight||C.height):typeof VideoFrame!="undefined"&&C instanceof VideoFrame?(c.width=C.displayWidth,c.height=C.displayHeight):(c.width=C.width,c.height=C.height),c}this.allocateTextureUnit=function(){let C=L;return C>=r.maxTextures&&console.warn("THREE.WebGLTextures: Trying to use "+C+" texture units while this GPU supports only "+r.maxTextures),L+=1,C},this.resetTextureUnits=function(){L=0},this.setTexture2D=H,this.setTexture2DArray=function(C,A){let q=n.get(C);C.isRenderTargetTexture===!1&&C.version>0&&q.__version!==C.version?he(q,C,A):t.bindTexture(i.TEXTURE_2D_ARRAY,q.__webglTexture,i.TEXTURE0+A)},this.setTexture3D=function(C,A){let q=n.get(C);C.isRenderTargetTexture===!1&&C.version>0&&q.__version!==C.version?he(q,C,A):t.bindTexture(i.TEXTURE_3D,q.__webglTexture,i.TEXTURE0+A)},this.setTextureCube=function(C,A){let q=n.get(C);C.version>0&&q.__version!==C.version?(function(O,T,P){if(T.image.length!==6)return;let k=re(O,T),B=T.source;t.bindTexture(i.TEXTURE_CUBE_MAP,O.__webglTexture,i.TEXTURE0+P);let ae=n.get(B);if(B.version!==ae.__version||k===!0){t.activeTexture(i.TEXTURE0+P);let J=yt.getPrimaries(yt.workingColorSpace),te=T.colorSpace===Kr?null:yt.getPrimaries(T.colorSpace),ve=T.colorSpace===Kr||J===te?i.NONE:i.BROWSER_DEFAULT_WEBGL;i.pixelStorei(i.UNPACK_FLIP_Y_WEBGL,T.flipY),i.pixelStorei(i.UNPACK_PREMULTIPLY_ALPHA_WEBGL,T.premultiplyAlpha),i.pixelStorei(i.UNPACK_ALIGNMENT,T.unpackAlignment),i.pixelStorei(i.UNPACK_COLORSPACE_CONVERSION_WEBGL,ve);let Te=T.isCompressedTexture||T.image[0].isCompressedTexture,xe=T.image[0]&&T.image[0].isDataTexture,Pe=[];for(let Ne=0;Ne<6;Ne++)Pe[Ne]=Te||xe?xe?T.image[Ne].image:T.image[Ne]:g(T.image[Ne],!0,r.maxCubemapSize),Pe[Ne]=Be(T,Pe[Ne]);let Ue=Pe[0],Ve=s.convert(T.format,T.colorSpace),it=s.convert(T.type),xt=y(T.internalFormat,Ve,it,T.colorSpace),mt=T.isVideoTexture!==!0,Ae=ae.__version===void 0||k===!0,Xe=B.dataReady,tt,zt=w(T,Ue);if(j(i.TEXTURE_CUBE_MAP,T),Te){mt&&Ae&&t.texStorage2D(i.TEXTURE_CUBE_MAP,zt,xt,Ue.width,Ue.height);for(let Ne=0;Ne<6;Ne++){tt=Pe[Ne].mipmaps;for(let vt=0;vt<tt.length;vt++){let nt=tt[vt];T.format!==si?Ve!==null?mt?Xe&&t.compressedTexSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ne,vt,0,0,nt.width,nt.height,Ve,nt.data):t.compressedTexImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ne,vt,xt,nt.width,nt.height,0,nt.data):console.warn("THREE.WebGLRenderer: Attempt to load unsupported compressed texture format in .setTextureCube()"):mt?Xe&&t.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ne,vt,0,0,nt.width,nt.height,Ve,it,nt.data):t.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ne,vt,xt,nt.width,nt.height,0,Ve,it,nt.data)}}}else{if(tt=T.mipmaps,mt&&Ae){tt.length>0&&zt++;let Ne=Je(Pe[0]);t.texStorage2D(i.TEXTURE_CUBE_MAP,zt,xt,Ne.width,Ne.height)}for(let Ne=0;Ne<6;Ne++)if(xe){mt?Xe&&t.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ne,0,0,0,Pe[Ne].width,Pe[Ne].height,Ve,it,Pe[Ne].data):t.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ne,0,xt,Pe[Ne].width,Pe[Ne].height,0,Ve,it,Pe[Ne].data);for(let vt=0;vt<tt.length;vt++){let nt=tt[vt].image[Ne].image;mt?Xe&&t.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ne,vt+1,0,0,nt.width,nt.height,Ve,it,nt.data):t.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ne,vt+1,xt,nt.width,nt.height,0,Ve,it,nt.data)}}else{mt?Xe&&t.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ne,0,0,0,Ve,it,Pe[Ne]):t.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ne,0,xt,Ve,it,Pe[Ne]);for(let vt=0;vt<tt.length;vt++){let nt=tt[vt];mt?Xe&&t.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ne,vt+1,0,0,Ve,it,nt.image[Ne]):t.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ne,vt+1,xt,Ve,it,nt.image[Ne])}}}m(T)&&x(i.TEXTURE_CUBE_MAP),ae.__version=B.version,T.onUpdate&&T.onUpdate(T)}O.__version=T.version})(q,C,A):t.bindTexture(i.TEXTURE_CUBE_MAP,q.__webglTexture,i.TEXTURE0+A)},this.rebindTextures=function(C,A,q){let O=n.get(C);A!==void 0&&se(O.__webglFramebuffer,C,C.texture,i.COLOR_ATTACHMENT0,i.TEXTURE_2D,0),q!==void 0&&Fe(C)},this.setupRenderTarget=function(C){let A=C.texture,q=n.get(C),O=n.get(A);C.addEventListener("dispose",N);let T=C.textures,P=C.isWebGLCubeRenderTarget===!0,k=T.length>1;if(k||(O.__webglTexture===void 0&&(O.__webglTexture=i.createTexture()),O.__version=A.version,a.memory.textures++),P){q.__webglFramebuffer=[];for(let B=0;B<6;B++)if(A.mipmaps&&A.mipmaps.length>0){q.__webglFramebuffer[B]=[];for(let ae=0;ae<A.mipmaps.length;ae++)q.__webglFramebuffer[B][ae]=i.createFramebuffer()}else q.__webglFramebuffer[B]=i.createFramebuffer()}else{if(A.mipmaps&&A.mipmaps.length>0){q.__webglFramebuffer=[];for(let B=0;B<A.mipmaps.length;B++)q.__webglFramebuffer[B]=i.createFramebuffer()}else q.__webglFramebuffer=i.createFramebuffer();if(k)for(let B=0,ae=T.length;B<ae;B++){let J=n.get(T[B]);J.__webglTexture===void 0&&(J.__webglTexture=i.createTexture(),a.memory.textures++)}if(C.samples>0&&le(C)===!1){q.__webglMultisampledFramebuffer=i.createFramebuffer(),q.__webglColorRenderbuffer=[],t.bindFramebuffer(i.FRAMEBUFFER,q.__webglMultisampledFramebuffer);for(let B=0;B<T.length;B++){let ae=T[B];q.__webglColorRenderbuffer[B]=i.createRenderbuffer(),i.bindRenderbuffer(i.RENDERBUFFER,q.__webglColorRenderbuffer[B]);let J=s.convert(ae.format,ae.colorSpace),te=s.convert(ae.type),ve=y(ae.internalFormat,J,te,ae.colorSpace,C.isXRRenderTarget===!0),Te=de(C);i.renderbufferStorageMultisample(i.RENDERBUFFER,Te,ve,C.width,C.height),i.framebufferRenderbuffer(i.FRAMEBUFFER,i.COLOR_ATTACHMENT0+B,i.RENDERBUFFER,q.__webglColorRenderbuffer[B])}i.bindRenderbuffer(i.RENDERBUFFER,null),C.depthBuffer&&(q.__webglDepthRenderbuffer=i.createRenderbuffer(),be(q.__webglDepthRenderbuffer,C,!0)),t.bindFramebuffer(i.FRAMEBUFFER,null)}}if(P){t.bindTexture(i.TEXTURE_CUBE_MAP,O.__webglTexture),j(i.TEXTURE_CUBE_MAP,A);for(let B=0;B<6;B++)if(A.mipmaps&&A.mipmaps.length>0)for(let ae=0;ae<A.mipmaps.length;ae++)se(q.__webglFramebuffer[B][ae],C,A,i.COLOR_ATTACHMENT0,i.TEXTURE_CUBE_MAP_POSITIVE_X+B,ae);else se(q.__webglFramebuffer[B],C,A,i.COLOR_ATTACHMENT0,i.TEXTURE_CUBE_MAP_POSITIVE_X+B,0);m(A)&&x(i.TEXTURE_CUBE_MAP),t.unbindTexture()}else if(k){for(let B=0,ae=T.length;B<ae;B++){let J=T[B],te=n.get(J),ve=i.TEXTURE_2D;(C.isWebGL3DRenderTarget||C.isWebGLArrayRenderTarget)&&(ve=C.isWebGL3DRenderTarget?i.TEXTURE_3D:i.TEXTURE_2D_ARRAY),t.bindTexture(ve,te.__webglTexture),j(ve,J),se(q.__webglFramebuffer,C,J,i.COLOR_ATTACHMENT0+B,ve,0),m(J)&&x(ve)}t.unbindTexture()}else{let B=i.TEXTURE_2D;if((C.isWebGL3DRenderTarget||C.isWebGLArrayRenderTarget)&&(B=C.isWebGL3DRenderTarget?i.TEXTURE_3D:i.TEXTURE_2D_ARRAY),t.bindTexture(B,O.__webglTexture),j(B,A),A.mipmaps&&A.mipmaps.length>0)for(let ae=0;ae<A.mipmaps.length;ae++)se(q.__webglFramebuffer[ae],C,A,i.COLOR_ATTACHMENT0,B,ae);else se(q.__webglFramebuffer,C,A,i.COLOR_ATTACHMENT0,B,0);m(A)&&x(B),t.unbindTexture()}C.depthBuffer&&Fe(C)},this.updateRenderTargetMipmap=function(C){let A=C.textures;for(let q=0,O=A.length;q<O;q++){let T=A[q];if(m(T)){let P=v(C),k=n.get(T).__webglTexture;t.bindTexture(P,k),x(P),t.unbindTexture()}}},this.updateMultisampleRenderTarget=function(C){if(C.samples>0){if(le(C)===!1){let A=C.textures,q=C.width,O=C.height,T=i.COLOR_BUFFER_BIT,P=C.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT,k=n.get(C),B=A.length>1;if(B)for(let J=0;J<A.length;J++)t.bindFramebuffer(i.FRAMEBUFFER,k.__webglMultisampledFramebuffer),i.framebufferRenderbuffer(i.FRAMEBUFFER,i.COLOR_ATTACHMENT0+J,i.RENDERBUFFER,null),t.bindFramebuffer(i.FRAMEBUFFER,k.__webglFramebuffer),i.framebufferTexture2D(i.DRAW_FRAMEBUFFER,i.COLOR_ATTACHMENT0+J,i.TEXTURE_2D,null,0);t.bindFramebuffer(i.READ_FRAMEBUFFER,k.__webglMultisampledFramebuffer);let ae=C.texture.mipmaps;ae&&ae.length>0?t.bindFramebuffer(i.DRAW_FRAMEBUFFER,k.__webglFramebuffer[0]):t.bindFramebuffer(i.DRAW_FRAMEBUFFER,k.__webglFramebuffer);for(let J=0;J<A.length;J++){if(C.resolveDepthBuffer&&(C.depthBuffer&&(T|=i.DEPTH_BUFFER_BIT),C.stencilBuffer&&C.resolveStencilBuffer&&(T|=i.STENCIL_BUFFER_BIT)),B){i.framebufferRenderbuffer(i.READ_FRAMEBUFFER,i.COLOR_ATTACHMENT0,i.RENDERBUFFER,k.__webglColorRenderbuffer[J]);let te=n.get(A[J]).__webglTexture;i.framebufferTexture2D(i.DRAW_FRAMEBUFFER,i.COLOR_ATTACHMENT0,i.TEXTURE_2D,te,0)}i.blitFramebuffer(0,0,q,O,0,0,q,O,T,i.NEAREST),h===!0&&(De.length=0,ce.length=0,De.push(i.COLOR_ATTACHMENT0+J),C.depthBuffer&&C.resolveDepthBuffer===!1&&(De.push(P),ce.push(P),i.invalidateFramebuffer(i.DRAW_FRAMEBUFFER,ce)),i.invalidateFramebuffer(i.READ_FRAMEBUFFER,De))}if(t.bindFramebuffer(i.READ_FRAMEBUFFER,null),t.bindFramebuffer(i.DRAW_FRAMEBUFFER,null),B)for(let J=0;J<A.length;J++){t.bindFramebuffer(i.FRAMEBUFFER,k.__webglMultisampledFramebuffer),i.framebufferRenderbuffer(i.FRAMEBUFFER,i.COLOR_ATTACHMENT0+J,i.RENDERBUFFER,k.__webglColorRenderbuffer[J]);let te=n.get(A[J]).__webglTexture;t.bindFramebuffer(i.FRAMEBUFFER,k.__webglFramebuffer),i.framebufferTexture2D(i.DRAW_FRAMEBUFFER,i.COLOR_ATTACHMENT0+J,i.TEXTURE_2D,te,0)}t.bindFramebuffer(i.DRAW_FRAMEBUFFER,k.__webglMultisampledFramebuffer)}else if(C.depthBuffer&&C.resolveDepthBuffer===!1&&h){let A=C.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT;i.invalidateFramebuffer(i.DRAW_FRAMEBUFFER,[A])}}},this.setupDepthRenderbuffer=Fe,this.setupFrameBufferTexture=se,this.useMultisampledRTT=le}function hx(i,e){return{convert:function(t,n=Kr){let r,s=yt.getTransfer(n);if(t===Ai)return i.UNSIGNED_BYTE;if(t===Jl)return i.UNSIGNED_SHORT_4_4_4_4;if(t===Zl)return i.UNSIGNED_SHORT_5_5_5_1;if(t===Nh)return i.UNSIGNED_INT_5_9_9_9_REV;if(t===Fh)return i.UNSIGNED_INT_10F_11F_11F_REV;if(t===Dh)return i.BYTE;if(t===Uh)return i.SHORT;if(t===Xs)return i.UNSIGNED_SHORT;if(t===Yl)return i.INT;if(t===Zr)return i.UNSIGNED_INT;if(t===ri)return i.FLOAT;if(t===js)return i.HALF_FLOAT;if(t===af)return i.ALPHA;if(t===of)return i.RGB;if(t===si)return i.RGBA;if(t===Ja)return i.DEPTH_COMPONENT;if(t===Za)return i.DEPTH_STENCIL;if(t===Kl)return i.RED;if(t===$l)return i.RED_INTEGER;if(t===lf)return i.RG;if(t===Bh)return i.RG_INTEGER;if(t===Oh)return i.RGBA_INTEGER;if(t===Ql||t===ec||t===tc||t===nc)if(s===Mt){if(r=e.get("WEBGL_compressed_texture_s3tc_srgb"),r===null)return null;if(t===Ql)return r.COMPRESSED_SRGB_S3TC_DXT1_EXT;if(t===ec)return r.COMPRESSED_SRGB_ALPHA_S3TC_DXT1_EXT;if(t===tc)return r.COMPRESSED_SRGB_ALPHA_S3TC_DXT3_EXT;if(t===nc)return r.COMPRESSED_SRGB_ALPHA_S3TC_DXT5_EXT}else{if(r=e.get("WEBGL_compressed_texture_s3tc"),r===null)return null;if(t===Ql)return r.COMPRESSED_RGB_S3TC_DXT1_EXT;if(t===ec)return r.COMPRESSED_RGBA_S3TC_DXT1_EXT;if(t===tc)return r.COMPRESSED_RGBA_S3TC_DXT3_EXT;if(t===nc)return r.COMPRESSED_RGBA_S3TC_DXT5_EXT}if(t===zh||t===kh||t===Hh||t===Gh){if(r=e.get("WEBGL_compressed_texture_pvrtc"),r===null)return null;if(t===zh)return r.COMPRESSED_RGB_PVRTC_4BPPV1_IMG;if(t===kh)return r.COMPRESSED_RGB_PVRTC_2BPPV1_IMG;if(t===Hh)return r.COMPRESSED_RGBA_PVRTC_4BPPV1_IMG;if(t===Gh)return r.COMPRESSED_RGBA_PVRTC_2BPPV1_IMG}if(t===Vh||t===Wh||t===Xh){if(r=e.get("WEBGL_compressed_texture_etc"),r===null)return null;if(t===Vh||t===Wh)return s===Mt?r.COMPRESSED_SRGB8_ETC2:r.COMPRESSED_RGB8_ETC2;if(t===Xh)return s===Mt?r.COMPRESSED_SRGB8_ALPHA8_ETC2_EAC:r.COMPRESSED_RGBA8_ETC2_EAC}if(t===jh||t===qh||t===Yh||t===Jh||t===Zh||t===Kh||t===$h||t===Qh||t===eu||t===tu||t===nu||t===iu||t===ru||t===su){if(r=e.get("WEBGL_compressed_texture_astc"),r===null)return null;if(t===jh)return s===Mt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_4x4_KHR:r.COMPRESSED_RGBA_ASTC_4x4_KHR;if(t===qh)return s===Mt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_5x4_KHR:r.COMPRESSED_RGBA_ASTC_5x4_KHR;if(t===Yh)return s===Mt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_5x5_KHR:r.COMPRESSED_RGBA_ASTC_5x5_KHR;if(t===Jh)return s===Mt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_6x5_KHR:r.COMPRESSED_RGBA_ASTC_6x5_KHR;if(t===Zh)return s===Mt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_6x6_KHR:r.COMPRESSED_RGBA_ASTC_6x6_KHR;if(t===Kh)return s===Mt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_8x5_KHR:r.COMPRESSED_RGBA_ASTC_8x5_KHR;if(t===$h)return s===Mt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_8x6_KHR:r.COMPRESSED_RGBA_ASTC_8x6_KHR;if(t===Qh)return s===Mt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_8x8_KHR:r.COMPRESSED_RGBA_ASTC_8x8_KHR;if(t===eu)return s===Mt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_10x5_KHR:r.COMPRESSED_RGBA_ASTC_10x5_KHR;if(t===tu)return s===Mt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_10x6_KHR:r.COMPRESSED_RGBA_ASTC_10x6_KHR;if(t===nu)return s===Mt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_10x8_KHR:r.COMPRESSED_RGBA_ASTC_10x8_KHR;if(t===iu)return s===Mt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_10x10_KHR:r.COMPRESSED_RGBA_ASTC_10x10_KHR;if(t===ru)return s===Mt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_12x10_KHR:r.COMPRESSED_RGBA_ASTC_12x10_KHR;if(t===su)return s===Mt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_12x12_KHR:r.COMPRESSED_RGBA_ASTC_12x12_KHR}if(t===au||t===ou||t===lu){if(r=e.get("EXT_texture_compression_bptc"),r===null)return null;if(t===au)return s===Mt?r.COMPRESSED_SRGB_ALPHA_BPTC_UNORM_EXT:r.COMPRESSED_RGBA_BPTC_UNORM_EXT;if(t===ou)return r.COMPRESSED_RGB_BPTC_SIGNED_FLOAT_EXT;if(t===lu)return r.COMPRESSED_RGB_BPTC_UNSIGNED_FLOAT_EXT}if(t===cu||t===hu||t===uu||t===du){if(r=e.get("EXT_texture_compression_rgtc"),r===null)return null;if(t===cu)return r.COMPRESSED_RED_RGTC1_EXT;if(t===hu)return r.COMPRESSED_SIGNED_RED_RGTC1_EXT;if(t===uu)return r.COMPRESSED_RED_GREEN_RGTC2_EXT;if(t===du)return r.COMPRESSED_SIGNED_RED_GREEN_RGTC2_EXT}return t===qs?i.UNSIGNED_INT_24_8:i[t]!==void 0?i[t]:null}}}var Du=class{constructor(){this.texture=null,this.mesh=null,this.depthNear=0,this.depthFar=0}init(e,t){if(this.texture===null){let n=new La(e.texture);e.depthNear===t.depthNear&&e.depthFar===t.depthFar||(this.depthNear=e.depthNear,this.depthFar=e.depthFar),this.texture=n}}getMesh(e){if(this.texture!==null&&this.mesh===null){let t=e.cameras[0].viewport,n=new Ct({vertexShader:`
void main() {

	gl_Position = vec4( position, 1.0 );

}`,fragmentShader:`
uniform sampler2DArray depthColor;
uniform float depthWidth;
uniform float depthHeight;

void main() {

	vec2 coord = vec2( gl_FragCoord.x / depthWidth, gl_FragCoord.y / depthHeight );

	if ( coord.x >= 1.0 ) {

		gl_FragDepth = texture( depthColor, vec3( coord.x - 1.0, coord.y, 1 ) ).r;

	} else {

		gl_FragDepth = texture( depthColor, vec3( coord.x, coord.y, 0 ) ).r;

	}

}`,uniforms:{depthColor:{value:this.texture},depthWidth:{value:t.z},depthHeight:{value:t.w}}});this.mesh=new et(new Nt(20,20),n)}return this.mesh}reset(){this.texture=null,this.mesh=null}getDepthTexture(){return this.texture}},Uu=class extends Xi{constructor(e,t){super();let n=this,r=null,s=1,a=null,o="local-floor",h=1,c=null,u=null,l=null,d=null,p=null,f=null,g=typeof XRWebGLBinding!="undefined",m=new Du,x={},v=t.getContextAttributes(),y=null,S=null,w=[],I=[],N=new ge,F=null,L=new an;L.viewport=new bt;let H=new an;H.viewport=new bt;let $=[L,H],W=new Fl,ne=null,j=null;function re(ce){let de=I.indexOf(ce.inputSource);if(de===-1)return;let le=w[de];le!==void 0&&(le.update(ce.inputSource,ce.frame,c||a),le.dispatchEvent({type:ce.type,data:ce.inputSource}))}function Y(){r.removeEventListener("select",re),r.removeEventListener("selectstart",re),r.removeEventListener("selectend",re),r.removeEventListener("squeeze",re),r.removeEventListener("squeezestart",re),r.removeEventListener("squeezeend",re),r.removeEventListener("end",Y),r.removeEventListener("inputsourceschange",he);for(let ce=0;ce<w.length;ce++){let de=I[ce];de!==null&&(I[ce]=null,w[ce].disconnect(de))}ne=null,j=null,m.reset();for(let ce in x)delete x[ce];e.setRenderTarget(y),p=null,d=null,l=null,r=null,S=null,De.stop(),n.isPresenting=!1,e.setPixelRatio(F),e.setSize(N.width,N.height,!1),n.dispatchEvent({type:"sessionend"})}function he(ce){for(let de=0;de<ce.removed.length;de++){let le=ce.removed[de],Be=I.indexOf(le);Be>=0&&(I[Be]=null,w[Be].disconnect(le))}for(let de=0;de<ce.added.length;de++){let le=ce.added[de],Be=I.indexOf(le);if(Be===-1){for(let C=0;C<w.length;C++){if(C>=I.length){I.push(le),Be=C;break}if(I[C]===null){I[C]=le,Be=C;break}}if(Be===-1)break}let Je=w[Be];Je&&Je.connect(le)}}this.cameraAutoUpdate=!0,this.enabled=!1,this.isPresenting=!1,this.getController=function(ce){let de=w[ce];return de===void 0&&(de=new Fs,w[ce]=de),de.getTargetRaySpace()},this.getControllerGrip=function(ce){let de=w[ce];return de===void 0&&(de=new Fs,w[ce]=de),de.getGripSpace()},this.getHand=function(ce){let de=w[ce];return de===void 0&&(de=new Fs,w[ce]=de),de.getHandSpace()},this.setFramebufferScaleFactor=function(ce){s=ce,n.isPresenting===!0&&console.warn("THREE.WebXRManager: Cannot change framebuffer scale while presenting.")},this.setReferenceSpaceType=function(ce){o=ce,n.isPresenting===!0&&console.warn("THREE.WebXRManager: Cannot change reference space type while presenting.")},this.getReferenceSpace=function(){return c||a},this.setReferenceSpace=function(ce){c=ce},this.getBaseLayer=function(){return d!==null?d:p},this.getBinding=function(){return l===null&&g&&(l=new XRWebGLBinding(r,t)),l},this.getFrame=function(){return f},this.getSession=function(){return r},this.setSession=async function(ce){if(r=ce,r!==null){if(y=e.getRenderTarget(),r.addEventListener("select",re),r.addEventListener("selectstart",re),r.addEventListener("selectend",re),r.addEventListener("squeeze",re),r.addEventListener("squeezestart",re),r.addEventListener("squeezeend",re),r.addEventListener("end",Y),r.addEventListener("inputsourceschange",he),v.xrCompatible!==!0&&await t.makeXRCompatible(),F=e.getPixelRatio(),e.getSize(N),g&&"createProjectionLayer"in XRWebGLBinding.prototype){let de=null,le=null,Be=null;v.depth&&(Be=v.stencil?t.DEPTH24_STENCIL8:t.DEPTH_COMPONENT24,de=v.stencil?Za:Ja,le=v.stencil?qs:Zr);let Je={colorFormat:t.RGBA8,depthFormat:Be,scaleFactor:s};l=this.getBinding(),d=l.createProjectionLayer(Je),r.updateRenderState({layers:[d]}),e.setPixelRatio(1),e.setSize(d.textureWidth,d.textureHeight,!1),S=new mn(d.textureWidth,d.textureHeight,{format:si,type:Ai,depthTexture:new Ia(d.textureWidth,d.textureHeight,le,void 0,void 0,void 0,void 0,void 0,void 0,de),stencilBuffer:v.stencil,colorSpace:e.outputColorSpace,samples:v.antialias?4:0,resolveDepthBuffer:d.ignoreDepthValues===!1,resolveStencilBuffer:d.ignoreDepthValues===!1})}else{let de={antialias:v.antialias,alpha:!0,depth:v.depth,stencil:v.stencil,framebufferScaleFactor:s};p=new XRWebGLLayer(r,t,de),r.updateRenderState({baseLayer:p}),e.setPixelRatio(1),e.setSize(p.framebufferWidth,p.framebufferHeight,!1),S=new mn(p.framebufferWidth,p.framebufferHeight,{format:si,type:Ai,colorSpace:e.outputColorSpace,stencilBuffer:v.stencil,resolveDepthBuffer:p.ignoreDepthValues===!1,resolveStencilBuffer:p.ignoreDepthValues===!1})}S.isXRRenderTarget=!0,this.setFoveation(h),c=null,a=await r.requestReferenceSpace(o),De.setContext(r),De.start(),n.isPresenting=!0,n.dispatchEvent({type:"sessionstart"})}},this.getEnvironmentBlendMode=function(){if(r!==null)return r.environmentBlendMode},this.getDepthTexture=function(){return m.getDepthTexture()};let se=new R,be=new R;function ze(ce,de){de===null?ce.matrixWorld.copy(ce.matrix):ce.matrixWorld.multiplyMatrices(de.matrixWorld,ce.matrix),ce.matrixWorldInverse.copy(ce.matrixWorld).invert()}this.updateCamera=function(ce){if(r===null)return;let de=ce.near,le=ce.far;m.texture!==null&&(m.depthNear>0&&(de=m.depthNear),m.depthFar>0&&(le=m.depthFar)),W.near=H.near=L.near=de,W.far=H.far=L.far=le,ne===W.near&&j===W.far||(r.updateRenderState({depthNear:W.near,depthFar:W.far}),ne=W.near,j=W.far),W.layers.mask=6|ce.layers.mask,L.layers.mask=3&W.layers.mask,H.layers.mask=5&W.layers.mask;let Be=ce.parent,Je=W.cameras;ze(W,Be);for(let C=0;C<Je.length;C++)ze(Je[C],Be);Je.length===2?(function(C,A,q){se.setFromMatrixPosition(A.matrixWorld),be.setFromMatrixPosition(q.matrixWorld);let O=se.distanceTo(be),T=A.projectionMatrix.elements,P=q.projectionMatrix.elements,k=T[14]/(T[10]-1),B=T[14]/(T[10]+1),ae=(T[9]+1)/T[5],J=(T[9]-1)/T[5],te=(T[8]-1)/T[0],ve=(P[8]+1)/P[0],Te=k*te,xe=k*ve,Pe=O/(-te+ve),Ue=Pe*-te;if(A.matrixWorld.decompose(C.position,C.quaternion,C.scale),C.translateX(Ue),C.translateZ(Pe),C.matrixWorld.compose(C.position,C.quaternion,C.scale),C.matrixWorldInverse.copy(C.matrixWorld).invert(),T[10]===-1)C.projectionMatrix.copy(A.projectionMatrix),C.projectionMatrixInverse.copy(A.projectionMatrixInverse);else{let Ve=k+Pe,it=B+Pe,xt=Te-Ue,mt=xe+(O-Ue),Ae=ae*B/it*Ve,Xe=J*B/it*Ve;C.projectionMatrix.makePerspective(xt,mt,Ae,Xe,Ve,it),C.projectionMatrixInverse.copy(C.projectionMatrix).invert()}})(W,L,H):W.projectionMatrix.copy(L.projectionMatrix),(function(C,A,q){q===null?C.matrix.copy(A.matrixWorld):(C.matrix.copy(q.matrixWorld),C.matrix.invert(),C.matrix.multiply(A.matrixWorld)),C.matrix.decompose(C.position,C.quaternion,C.scale),C.updateMatrixWorld(!0),C.projectionMatrix.copy(A.projectionMatrix),C.projectionMatrixInverse.copy(A.projectionMatrixInverse),C.isPerspectiveCamera&&(C.fov=2*Ps*Math.atan(1/C.projectionMatrix.elements[5]),C.zoom=1)})(ce,W,Be)},this.getCamera=function(){return W},this.getFoveation=function(){if(d!==null||p!==null)return h},this.setFoveation=function(ce){h=ce,d!==null&&(d.fixedFoveation=ce),p!==null&&p.fixedFoveation!==void 0&&(p.fixedFoveation=ce)},this.hasDepthSensing=function(){return m.texture!==null},this.getDepthSensingMesh=function(){return m.getMesh(W)},this.getCameraTexture=function(ce){return x[ce]};let Fe=null,De=new Zf;De.setAnimationLoop(function(ce,de){if(u=de.getViewerPose(c||a),f=de,u!==null){let le=u.views;p!==null&&(e.setRenderTargetFramebuffer(S,p.framebuffer),e.setRenderTarget(S));let Be=!1;le.length!==W.cameras.length&&(W.cameras.length=0,Be=!0);for(let C=0;C<le.length;C++){let A=le[C],q=null;if(p!==null)q=p.getViewport(A);else{let T=l.getViewSubImage(d,A);q=T.viewport,C===0&&(e.setRenderTargetTextures(S,T.colorTexture,T.depthStencilTexture),e.setRenderTarget(S))}let O=$[C];O===void 0&&(O=new an,O.layers.enable(C),O.viewport=new bt,$[C]=O),O.matrix.fromArray(A.transform.matrix),O.matrix.decompose(O.position,O.quaternion,O.scale),O.projectionMatrix.fromArray(A.projectionMatrix),O.projectionMatrixInverse.copy(O.projectionMatrix).invert(),O.viewport.set(q.x,q.y,q.width,q.height),C===0&&(W.matrix.copy(O.matrix),W.matrix.decompose(W.position,W.quaternion,W.scale)),Be===!0&&W.cameras.push(O)}let Je=r.enabledFeatures;if(Je&&Je.includes("depth-sensing")&&r.depthUsage=="gpu-optimized"&&g){l=n.getBinding();let C=l.getDepthInformation(le[0]);C&&C.isValid&&C.texture&&m.init(C,r.renderState)}if(Je&&Je.includes("camera-access")&&g){e.state.unbindTexture(),l=n.getBinding();for(let C=0;C<le.length;C++){let A=le[C].camera;if(A){let q=x[A];q||(q=new La,x[A]=q);let O=l.getCameraImage(A);q.sourceTexture=O}}}}for(let le=0;le<w.length;le++){let Be=I[le],Je=w[le];Be!==null&&Je!==void 0&&Je.update(Be,de,c||a)}Fe&&Fe(ce,de),de.detectedPlanes&&n.dispatchEvent({type:"planesdetected",data:de}),f=null}),this.setAnimationLoop=function(ce){Fe=ce},this.dispose=function(){}}},ts=new tn,ux=new qe;function dx(i,e){function t(r,s){r.matrixAutoUpdate===!0&&r.updateMatrix(),s.value.copy(r.matrix)}function n(r,s){r.opacity.value=s.opacity,s.color&&r.diffuse.value.copy(s.color),s.emissive&&r.emissive.value.copy(s.emissive).multiplyScalar(s.emissiveIntensity),s.map&&(r.map.value=s.map,t(s.map,r.mapTransform)),s.alphaMap&&(r.alphaMap.value=s.alphaMap,t(s.alphaMap,r.alphaMapTransform)),s.bumpMap&&(r.bumpMap.value=s.bumpMap,t(s.bumpMap,r.bumpMapTransform),r.bumpScale.value=s.bumpScale,s.side===Yt&&(r.bumpScale.value*=-1)),s.normalMap&&(r.normalMap.value=s.normalMap,t(s.normalMap,r.normalMapTransform),r.normalScale.value.copy(s.normalScale),s.side===Yt&&r.normalScale.value.negate()),s.displacementMap&&(r.displacementMap.value=s.displacementMap,t(s.displacementMap,r.displacementMapTransform),r.displacementScale.value=s.displacementScale,r.displacementBias.value=s.displacementBias),s.emissiveMap&&(r.emissiveMap.value=s.emissiveMap,t(s.emissiveMap,r.emissiveMapTransform)),s.specularMap&&(r.specularMap.value=s.specularMap,t(s.specularMap,r.specularMapTransform)),s.alphaTest>0&&(r.alphaTest.value=s.alphaTest);let a=e.get(s),o=a.envMap,h=a.envMapRotation;o&&(r.envMap.value=o,ts.copy(h),ts.x*=-1,ts.y*=-1,ts.z*=-1,o.isCubeTexture&&o.isRenderTargetTexture===!1&&(ts.y*=-1,ts.z*=-1),r.envMapRotation.value.setFromMatrix4(ux.makeRotationFromEuler(ts)),r.flipEnvMap.value=o.isCubeTexture&&o.isRenderTargetTexture===!1?-1:1,r.reflectivity.value=s.reflectivity,r.ior.value=s.ior,r.refractionRatio.value=s.refractionRatio),s.lightMap&&(r.lightMap.value=s.lightMap,r.lightMapIntensity.value=s.lightMapIntensity,t(s.lightMap,r.lightMapTransform)),s.aoMap&&(r.aoMap.value=s.aoMap,r.aoMapIntensity.value=s.aoMapIntensity,t(s.aoMap,r.aoMapTransform))}return{refreshFogUniforms:function(r,s){s.color.getRGB(r.fogColor.value,vu(i)),s.isFog?(r.fogNear.value=s.near,r.fogFar.value=s.far):s.isFogExp2&&(r.fogDensity.value=s.density)},refreshMaterialUniforms:function(r,s,a,o,h){s.isMeshBasicMaterial||s.isMeshLambertMaterial?n(r,s):s.isMeshToonMaterial?(n(r,s),(function(c,u){u.gradientMap&&(c.gradientMap.value=u.gradientMap)})(r,s)):s.isMeshPhongMaterial?(n(r,s),(function(c,u){c.specular.value.copy(u.specular),c.shininess.value=Math.max(u.shininess,1e-4)})(r,s)):s.isMeshStandardMaterial?(n(r,s),(function(c,u){c.metalness.value=u.metalness,u.metalnessMap&&(c.metalnessMap.value=u.metalnessMap,t(u.metalnessMap,c.metalnessMapTransform)),c.roughness.value=u.roughness,u.roughnessMap&&(c.roughnessMap.value=u.roughnessMap,t(u.roughnessMap,c.roughnessMapTransform)),u.envMap&&(c.envMapIntensity.value=u.envMapIntensity)})(r,s),s.isMeshPhysicalMaterial&&(function(c,u,l){c.ior.value=u.ior,u.sheen>0&&(c.sheenColor.value.copy(u.sheenColor).multiplyScalar(u.sheen),c.sheenRoughness.value=u.sheenRoughness,u.sheenColorMap&&(c.sheenColorMap.value=u.sheenColorMap,t(u.sheenColorMap,c.sheenColorMapTransform)),u.sheenRoughnessMap&&(c.sheenRoughnessMap.value=u.sheenRoughnessMap,t(u.sheenRoughnessMap,c.sheenRoughnessMapTransform))),u.clearcoat>0&&(c.clearcoat.value=u.clearcoat,c.clearcoatRoughness.value=u.clearcoatRoughness,u.clearcoatMap&&(c.clearcoatMap.value=u.clearcoatMap,t(u.clearcoatMap,c.clearcoatMapTransform)),u.clearcoatRoughnessMap&&(c.clearcoatRoughnessMap.value=u.clearcoatRoughnessMap,t(u.clearcoatRoughnessMap,c.clearcoatRoughnessMapTransform)),u.clearcoatNormalMap&&(c.clearcoatNormalMap.value=u.clearcoatNormalMap,t(u.clearcoatNormalMap,c.clearcoatNormalMapTransform),c.clearcoatNormalScale.value.copy(u.clearcoatNormalScale),u.side===Yt&&c.clearcoatNormalScale.value.negate())),u.dispersion>0&&(c.dispersion.value=u.dispersion),u.iridescence>0&&(c.iridescence.value=u.iridescence,c.iridescenceIOR.value=u.iridescenceIOR,c.iridescenceThicknessMinimum.value=u.iridescenceThicknessRange[0],c.iridescenceThicknessMaximum.value=u.iridescenceThicknessRange[1],u.iridescenceMap&&(c.iridescenceMap.value=u.iridescenceMap,t(u.iridescenceMap,c.iridescenceMapTransform)),u.iridescenceThicknessMap&&(c.iridescenceThicknessMap.value=u.iridescenceThicknessMap,t(u.iridescenceThicknessMap,c.iridescenceThicknessMapTransform))),u.transmission>0&&(c.transmission.value=u.transmission,c.transmissionSamplerMap.value=l.texture,c.transmissionSamplerSize.value.set(l.width,l.height),u.transmissionMap&&(c.transmissionMap.value=u.transmissionMap,t(u.transmissionMap,c.transmissionMapTransform)),c.thickness.value=u.thickness,u.thicknessMap&&(c.thicknessMap.value=u.thicknessMap,t(u.thicknessMap,c.thicknessMapTransform)),c.attenuationDistance.value=u.attenuationDistance,c.attenuationColor.value.copy(u.attenuationColor)),u.anisotropy>0&&(c.anisotropyVector.value.set(u.anisotropy*Math.cos(u.anisotropyRotation),u.anisotropy*Math.sin(u.anisotropyRotation)),u.anisotropyMap&&(c.anisotropyMap.value=u.anisotropyMap,t(u.anisotropyMap,c.anisotropyMapTransform))),c.specularIntensity.value=u.specularIntensity,c.specularColor.value.copy(u.specularColor),u.specularColorMap&&(c.specularColorMap.value=u.specularColorMap,t(u.specularColorMap,c.specularColorMapTransform)),u.specularIntensityMap&&(c.specularIntensityMap.value=u.specularIntensityMap,t(u.specularIntensityMap,c.specularIntensityMapTransform))})(r,s,h)):s.isMeshMatcapMaterial?(n(r,s),(function(c,u){u.matcap&&(c.matcap.value=u.matcap)})(r,s)):s.isMeshDepthMaterial?n(r,s):s.isMeshDistanceMaterial?(n(r,s),(function(c,u){let l=e.get(u).light;c.referencePosition.value.setFromMatrixPosition(l.matrixWorld),c.nearDistance.value=l.shadow.camera.near,c.farDistance.value=l.shadow.camera.far})(r,s)):s.isMeshNormalMaterial?n(r,s):s.isLineBasicMaterial?((function(c,u){c.diffuse.value.copy(u.color),c.opacity.value=u.opacity,u.map&&(c.map.value=u.map,t(u.map,c.mapTransform))})(r,s),s.isLineDashedMaterial&&(function(c,u){c.dashSize.value=u.dashSize,c.totalSize.value=u.dashSize+u.gapSize,c.scale.value=u.scale})(r,s)):s.isPointsMaterial?(function(c,u,l,d){c.diffuse.value.copy(u.color),c.opacity.value=u.opacity,c.size.value=u.size*l,c.scale.value=.5*d,u.map&&(c.map.value=u.map,t(u.map,c.uvTransform)),u.alphaMap&&(c.alphaMap.value=u.alphaMap,t(u.alphaMap,c.alphaMapTransform)),u.alphaTest>0&&(c.alphaTest.value=u.alphaTest)})(r,s,a,o):s.isSpriteMaterial?(function(c,u){c.diffuse.value.copy(u.color),c.opacity.value=u.opacity,c.rotation.value=u.rotation,u.map&&(c.map.value=u.map,t(u.map,c.mapTransform)),u.alphaMap&&(c.alphaMap.value=u.alphaMap,t(u.alphaMap,c.alphaMapTransform)),u.alphaTest>0&&(c.alphaTest.value=u.alphaTest)})(r,s):s.isShadowMaterial?(r.color.value.copy(s.color),r.opacity.value=s.opacity):s.isShaderMaterial&&(s.uniformsNeedUpdate=!1)}}}function px(i,e,t,n){let r={},s={},a=[],o=i.getParameter(i.MAX_UNIFORM_BUFFER_BINDINGS);function h(l,d,p,f){let g=l.value,m=d+"_"+p;if(f[m]===void 0)return f[m]=typeof g=="number"||typeof g=="boolean"?g:g.clone(),!0;{let x=f[m];if(typeof g=="number"||typeof g=="boolean"){if(x!==g)return f[m]=g,!0}else if(x.equals(g)===!1)return x.copy(g),!0}return!1}function c(l){let d={boundary:0,storage:0};return typeof l=="number"||typeof l=="boolean"?(d.boundary=4,d.storage=4):l.isVector2?(d.boundary=8,d.storage=8):l.isVector3||l.isColor?(d.boundary=16,d.storage=12):l.isVector4?(d.boundary=16,d.storage=16):l.isMatrix3?(d.boundary=48,d.storage=48):l.isMatrix4?(d.boundary=64,d.storage=64):l.isTexture?console.warn("THREE.WebGLRenderer: Texture samplers can not be part of an uniforms group."):console.warn("THREE.WebGLRenderer: Unsupported uniform value type.",l),d}function u(l){let d=l.target;d.removeEventListener("dispose",u);let p=a.indexOf(d.__bindingPointIndex);a.splice(p,1),i.deleteBuffer(r[d.id]),delete r[d.id],delete s[d.id]}return{bind:function(l,d){let p=d.program;n.uniformBlockBinding(l,p)},update:function(l,d){let p=r[l.id];p===void 0&&((function(m){let x=m.uniforms,v=0,y=16;for(let w=0,I=x.length;w<I;w++){let N=Array.isArray(x[w])?x[w]:[x[w]];for(let F=0,L=N.length;F<L;F++){let H=N[F],$=Array.isArray(H.value)?H.value:[H.value];for(let W=0,ne=$.length;W<ne;W++){let j=c($[W]),re=v%y,Y=re%j.boundary,he=re+Y;v+=Y,he!==0&&y-he<j.storage&&(v+=y-he),H.__data=new Float32Array(j.storage/Float32Array.BYTES_PER_ELEMENT),H.__offset=v,v+=j.storage}}}let S=v%y;S>0&&(v+=y-S),m.__size=v,m.__cache={}})(l),p=(function(m){let x=(function(){for(let w=0;w<o;w++)if(a.indexOf(w)===-1)return a.push(w),w;return console.error("THREE.WebGLRenderer: Maximum number of simultaneously usable uniforms groups reached."),0})();m.__bindingPointIndex=x;let v=i.createBuffer(),y=m.__size,S=m.usage;return i.bindBuffer(i.UNIFORM_BUFFER,v),i.bufferData(i.UNIFORM_BUFFER,y,S),i.bindBuffer(i.UNIFORM_BUFFER,null),i.bindBufferBase(i.UNIFORM_BUFFER,x,v),v})(l),r[l.id]=p,l.addEventListener("dispose",u));let f=d.program;n.updateUBOMapping(l,f);let g=e.render.frame;s[l.id]!==g&&((function(m){let x=r[m.id],v=m.uniforms,y=m.__cache;i.bindBuffer(i.UNIFORM_BUFFER,x);for(let S=0,w=v.length;S<w;S++){let I=Array.isArray(v[S])?v[S]:[v[S]];for(let N=0,F=I.length;N<F;N++){let L=I[N];if(h(L,S,N,y)===!0){let H=L.__offset,$=Array.isArray(L.value)?L.value:[L.value],W=0;for(let ne=0;ne<$.length;ne++){let j=$[ne],re=c(j);typeof j=="number"||typeof j=="boolean"?(L.__data[0]=j,i.bufferSubData(i.UNIFORM_BUFFER,H+W,L.__data)):j.isMatrix3?(L.__data[0]=j.elements[0],L.__data[1]=j.elements[1],L.__data[2]=j.elements[2],L.__data[3]=0,L.__data[4]=j.elements[3],L.__data[5]=j.elements[4],L.__data[6]=j.elements[5],L.__data[7]=0,L.__data[8]=j.elements[6],L.__data[9]=j.elements[7],L.__data[10]=j.elements[8],L.__data[11]=0):(j.toArray(L.__data,W),W+=re.storage/Float32Array.BYTES_PER_ELEMENT)}i.bufferSubData(i.UNIFORM_BUFFER,H,L.__data)}}}i.bindBuffer(i.UNIFORM_BUFFER,null)})(l),s[l.id]=g)},dispose:function(){for(let l in r)i.deleteBuffer(r[l]);a=[],r={},s={}}}}var ac=class{constructor(e={}){let{canvas:t=yf(),context:n=null,depth:r=!0,stencil:s=!1,alpha:a=!1,antialias:o=!1,premultipliedAlpha:h=!0,preserveDrawingBuffer:c=!1,powerPreference:u="default",failIfMajorPerformanceCaveat:l=!1,reversedDepthBuffer:d=!1}=e,p;if(this.isWebGLRenderer=!0,n!==null){if(typeof WebGLRenderingContext!="undefined"&&n instanceof WebGLRenderingContext)throw new Error("THREE.WebGLRenderer: WebGL 1 is not supported since r163.");p=n.getContextAttributes().alpha}else p=a;let f=new Uint32Array(4),g=new Int32Array(4),m=null,x=null,v=[],y=[];this.domElement=t,this.debug={checkShaderErrors:!0,onShaderError:null},this.autoClear=!0,this.autoClearColor=!0,this.autoClearDepth=!0,this.autoClearStencil=!0,this.sortObjects=!0,this.clippingPlanes=[],this.localClippingEnabled=!1,this.toneMapping=Ki,this.toneMappingExposure=1,this.transmissionResolutionScale=1;let S=this,w=!1;this._outputColorSpace=Lt;let I=0,N=0,F=null,L=-1,H=null,$=new bt,W=new bt,ne=null,j=new He(0),re=0,Y=t.width,he=t.height,se=1,be=null,ze=null,Fe=new bt(0,0,Y,he),De=new bt(0,0,Y,he),ce=!1,de=new Tr,le=!1,Be=!1,Je=new qe,C=new R,A=new bt,q={background:null,fog:null,environment:null,overrideMaterial:null,isScene:!0},O=!1;function T(){return F===null?se:1}let P,k,B,ae,J,te,ve,Te,xe,Pe,Ue,Ve,it,xt,mt,Ae,Xe,tt,zt,Ne,vt,nt,Gt,Bt,G=n;function _t(_,D){return t.getContext(_,D)}try{let _={alpha:!0,depth:r,stencil:s,antialias:o,premultipliedAlpha:h,preserveDrawingBuffer:c,powerPreference:u,failIfMajorPerformanceCaveat:l};if("setAttribute"in t&&t.setAttribute("data-engine",`three.js r${"180"}`),t.addEventListener("webglcontextlost",ut,!1),t.addEventListener("webglcontextrestored",xn,!1),t.addEventListener("webglcontextcreationerror",rn,!1),G===null){let D="webgl2";if(G=_t(D,_),G===null)throw _t(D)?new Error("Error creating WebGL context with your selected attributes."):new Error("Error creating WebGL context.")}}catch(_){throw console.error("THREE.WebGLRenderer: "+_.message),_}function wt(){P=new Jg(G),P.init(),nt=new hx(G,P),k=new Wg(G,P,e,nt),B=new lx(G,P),k.reversedDepthBuffer&&d&&B.buffers.depth.setReversed(!0),ae=new $g(G),J=new $v,te=new cx(G,P,B,J,k,nt,ae),ve=new jg(S),Te=new Yg(S),xe=new zg(G),Gt=new Gg(G,xe),Pe=new Zg(G,xe,ae,Gt),Ue=new ev(G,Pe,xe,ae),zt=new Qg(G,k,te),Ae=new Xg(J),Ve=new Kv(S,ve,Te,P,k,Gt,Ae),it=new dx(S,J),xt=new ex,mt=new sx(P),tt=new Hg(S,ve,Te,B,Ue,p,h),Xe=new ax(S,Ue,k),Bt=new px(G,ae,k,B),Ne=new Vg(G,P,ae),vt=new Kg(G,P,ae),ae.programs=Ve.programs,S.capabilities=k,S.extensions=P,S.properties=J,S.renderLists=xt,S.shadowMap=Xe,S.state=B,S.info=ae}wt();let ht=new Uu(S,G);function ut(_){_.preventDefault(),console.log("THREE.WebGLRenderer: Context Lost."),w=!0}function xn(){console.log("THREE.WebGLRenderer: Context Restored."),w=!1;let _=ae.autoReset,D=Xe.enabled,K=Xe.autoUpdate,ue=Xe.needsUpdate,ee=Xe.type;wt(),ae.autoReset=_,Xe.enabled=D,Xe.autoUpdate=K,Xe.needsUpdate=ue,Xe.type=ee}function rn(_){console.error("THREE.WebGLRenderer: A WebGL context could not be created. Reason: ",_.statusMessage)}function Zn(_){let D=_.target;D.removeEventListener("dispose",Zn),(function(K){(function(ue){let ee=J.get(ue).programs;ee!==void 0&&(ee.forEach(function(X){Ve.releaseProgram(X)}),ue.isShaderMaterial&&Ve.releaseShaderCache(ue))})(K),J.remove(K)})(D)}function er(_,D,K){_.transparent===!0&&_.side===Ft&&_.forceSinglePass===!1?(_.side=Yt,_.needsUpdate=!0,Gn(_,D,K),_.side=ii,_.needsUpdate=!0,Gn(_,D,K),_.side=Ft):Gn(_,D,K)}this.xr=ht,this.getContext=function(){return G},this.getContextAttributes=function(){return G.getContextAttributes()},this.forceContextLoss=function(){let _=P.get("WEBGL_lose_context");_&&_.loseContext()},this.forceContextRestore=function(){let _=P.get("WEBGL_lose_context");_&&_.restoreContext()},this.getPixelRatio=function(){return se},this.setPixelRatio=function(_){_!==void 0&&(se=_,this.setSize(Y,he,!1))},this.getSize=function(_){return _.set(Y,he)},this.setSize=function(_,D,K=!0){ht.isPresenting?console.warn("THREE.WebGLRenderer: Can't change size while VR device is presenting."):(Y=_,he=D,t.width=Math.floor(_*se),t.height=Math.floor(D*se),K===!0&&(t.style.width=_+"px",t.style.height=D+"px"),this.setViewport(0,0,_,D))},this.getDrawingBufferSize=function(_){return _.set(Y*se,he*se).floor()},this.setDrawingBufferSize=function(_,D,K){Y=_,he=D,se=K,t.width=Math.floor(_*K),t.height=Math.floor(D*K),this.setViewport(0,0,_,D)},this.getCurrentViewport=function(_){return _.copy($)},this.getViewport=function(_){return _.copy(Fe)},this.setViewport=function(_,D,K,ue){_.isVector4?Fe.set(_.x,_.y,_.z,_.w):Fe.set(_,D,K,ue),B.viewport($.copy(Fe).multiplyScalar(se).round())},this.getScissor=function(_){return _.copy(De)},this.setScissor=function(_,D,K,ue){_.isVector4?De.set(_.x,_.y,_.z,_.w):De.set(_,D,K,ue),B.scissor(W.copy(De).multiplyScalar(se).round())},this.getScissorTest=function(){return ce},this.setScissorTest=function(_){B.setScissorTest(ce=_)},this.setOpaqueSort=function(_){be=_},this.setTransparentSort=function(_){ze=_},this.getClearColor=function(_){return _.copy(tt.getClearColor())},this.setClearColor=function(){tt.setClearColor(...arguments)},this.getClearAlpha=function(){return tt.getClearAlpha()},this.setClearAlpha=function(){tt.setClearAlpha(...arguments)},this.clear=function(_=!0,D=!0,K=!0){let ue=0;if(_){let ee=!1;if(F!==null){let X=F.texture.format;ee=X===Oh||X===Bh||X===$l}if(ee){let X=F.texture.type,oe=X===Ai||X===Zr||X===Xs||X===qs||X===Jl||X===Zl,Me=tt.getClearColor(),Se=tt.getClearAlpha(),Ce=Me.r,Ee=Me.g,ke=Me.b;oe?(f[0]=Ce,f[1]=Ee,f[2]=ke,f[3]=Se,G.clearBufferuiv(G.COLOR,0,f)):(g[0]=Ce,g[1]=Ee,g[2]=ke,g[3]=Se,G.clearBufferiv(G.COLOR,0,g))}else ue|=G.COLOR_BUFFER_BIT}D&&(ue|=G.DEPTH_BUFFER_BIT),K&&(ue|=G.STENCIL_BUFFER_BIT,this.state.buffers.stencil.setMask(4294967295)),G.clear(ue)},this.clearColor=function(){this.clear(!0,!1,!1)},this.clearDepth=function(){this.clear(!1,!0,!1)},this.clearStencil=function(){this.clear(!1,!1,!0)},this.dispose=function(){t.removeEventListener("webglcontextlost",ut,!1),t.removeEventListener("webglcontextrestored",xn,!1),t.removeEventListener("webglcontextcreationerror",rn,!1),tt.dispose(),xt.dispose(),mt.dispose(),J.dispose(),ve.dispose(),Te.dispose(),Ue.dispose(),Gt.dispose(),Bt.dispose(),Ve.dispose(),ht.dispose(),ht.removeEventListener("sessionstart",tr),ht.removeEventListener("sessionend",nr),Tn.stop()},this.renderBufferDirect=function(_,D,K,ue,ee,X){D===null&&(D=q);let oe=ee.isMesh&&ee.matrixWorld.determinant()<0,Me=(function(We,ot,Qe,Ie,Ze){ot.isScene!==!0&&(ot=q),te.resetTextureUnits();let sn=ot.fog,kt=Ie.isMeshStandardMaterial?ot.environment:null,St=F===null?S.outputColorSpace:F.isXRRenderTarget===!0?F.texture.colorSpace:Vr,hi=(Ie.isMeshStandardMaterial?Te:ve).get(Ie.envMap||kt),Ln=Ie.vertexColors===!0&&!!Qe.attributes.color&&Qe.attributes.color.itemSize===4,Pi=!!Qe.attributes.tangent&&(!!Ie.normalMap||Ie.anisotropy>0),yn=!!Qe.morphAttributes.position,rr=!!Qe.morphAttributes.normal,Ii=!!Qe.morphAttributes.color,oo=Ki;Ie.toneMapped&&(F!==null&&F.isXRRenderTarget!==!0||(oo=S.toneMapping));let sa=Qe.morphAttributes.position||Qe.morphAttributes.normal||Qe.morphAttributes.color,Sc=sa!==void 0?sa.length:0,gt=J.get(Ie),Tc=x.state.lights;if(le===!0&&(Be===!0||We!==H)){let hn=We===H&&Ie.id===L;Ae.setState(Ie,We,hn)}let ln=!1;Ie.version===gt.__version?gt.needsLights&&gt.lightsStateVersion!==Tc.state.version||gt.outputColorSpace!==St||Ze.isBatchedMesh&&gt.batching===!1?ln=!0:Ze.isBatchedMesh||gt.batching!==!0?Ze.isBatchedMesh&&gt.batchingColor===!0&&Ze.colorTexture===null||Ze.isBatchedMesh&&gt.batchingColor===!1&&Ze.colorTexture!==null||Ze.isInstancedMesh&&gt.instancing===!1?ln=!0:Ze.isInstancedMesh||gt.instancing!==!0?Ze.isSkinnedMesh&&gt.skinning===!1?ln=!0:Ze.isSkinnedMesh||gt.skinning!==!0?Ze.isInstancedMesh&&gt.instancingColor===!0&&Ze.instanceColor===null||Ze.isInstancedMesh&&gt.instancingColor===!1&&Ze.instanceColor!==null||Ze.isInstancedMesh&&gt.instancingMorph===!0&&Ze.morphTexture===null||Ze.isInstancedMesh&&gt.instancingMorph===!1&&Ze.morphTexture!==null||gt.envMap!==hi||Ie.fog===!0&&gt.fog!==sn?ln=!0:gt.numClippingPlanes===void 0||gt.numClippingPlanes===Ae.numPlanes&&gt.numIntersection===Ae.numIntersection?(gt.vertexAlphas!==Ln||gt.vertexTangents!==Pi||gt.morphTargets!==yn||gt.morphNormals!==rr||gt.morphColors!==Ii||gt.toneMapping!==oo||gt.morphTargetsCount!==Sc)&&(ln=!0):ln=!0:ln=!0:ln=!0:ln=!0:(ln=!0,gt.__version=Ie.version);let Dn=gt.currentProgram;ln===!0&&(Dn=Gn(Ie,ot,Ze));let Li=!1,ui=!1,di=!1,It=Dn.getUniforms(),$n=gt.uniforms;if(B.useProgram(Dn.program)&&(Li=!0,ui=!0,di=!0),Ie.id!==L&&(L=Ie.id,ui=!0),Li||H!==We){B.buffers.depth.getReversed()&&We.reversedDepth!==!0&&(We._reversedDepth=!0,We.updateProjectionMatrix()),It.setValue(G,"projectionMatrix",We.projectionMatrix),It.setValue(G,"viewMatrix",We.matrixWorldInverse);let hn=It.map.cameraPosition;hn!==void 0&&hn.setValue(G,C.setFromMatrixPosition(We.matrixWorld)),k.logarithmicDepthBuffer&&It.setValue(G,"logDepthBufFC",2/(Math.log(We.far+1)/Math.LN2)),(Ie.isMeshPhongMaterial||Ie.isMeshToonMaterial||Ie.isMeshLambertMaterial||Ie.isMeshBasicMaterial||Ie.isMeshStandardMaterial||Ie.isShaderMaterial)&&It.setValue(G,"isOrthographic",We.isOrthographicCamera===!0),H!==We&&(H=We,ui=!0,di=!0)}if(Ze.isSkinnedMesh){It.setOptional(G,Ze,"bindMatrix"),It.setOptional(G,Ze,"bindMatrixInverse");let hn=Ze.skeleton;hn&&(hn.boneTexture===null&&hn.computeBoneTexture(),It.setValue(G,"boneTexture",hn.boneTexture,te))}Ze.isBatchedMesh&&(It.setOptional(G,Ze,"batchingTexture"),It.setValue(G,"batchingTexture",Ze._matricesTexture,te),It.setOptional(G,Ze,"batchingIdTexture"),It.setValue(G,"batchingIdTexture",Ze._indirectTexture,te),It.setOptional(G,Ze,"batchingColorTexture"),Ze._colorsTexture!==null&&It.setValue(G,"batchingColorTexture",Ze._colorsTexture,te));let as=Qe.morphAttributes;as.position===void 0&&as.normal===void 0&&as.color===void 0||zt.update(Ze,Qe,Dn),(ui||gt.receiveShadow!==Ze.receiveShadow)&&(gt.receiveShadow=Ze.receiveShadow,It.setValue(G,"receiveShadow",Ze.receiveShadow)),Ie.isMeshGouraudMaterial&&Ie.envMap!==null&&($n.envMap.value=hi,$n.flipEnvMap.value=hi.isCubeTexture&&hi.isRenderTargetTexture===!1?-1:1),Ie.isMeshStandardMaterial&&Ie.envMap===null&&ot.environment!==null&&($n.envMapIntensity.value=ot.environmentIntensity),ui&&(It.setValue(G,"toneMappingExposure",S.toneMappingExposure),gt.needsLights&&(cn=di,(wn=$n).ambientLightColor.needsUpdate=cn,wn.lightProbe.needsUpdate=cn,wn.directionalLights.needsUpdate=cn,wn.directionalLightShadows.needsUpdate=cn,wn.pointLights.needsUpdate=cn,wn.pointLightShadows.needsUpdate=cn,wn.spotLights.needsUpdate=cn,wn.spotLightShadows.needsUpdate=cn,wn.rectAreaLights.needsUpdate=cn,wn.hemisphereLights.needsUpdate=cn),sn&&Ie.fog===!0&&it.refreshFogUniforms($n,sn),it.refreshMaterialUniforms($n,Ie,se,he,x.state.transmissionRenderTarget[We.id]),Js.upload(G,ci(gt),$n,te));var wn,cn;if(Ie.isShaderMaterial&&Ie.uniformsNeedUpdate===!0&&(Js.upload(G,ci(gt),$n,te),Ie.uniformsNeedUpdate=!1),Ie.isSpriteMaterial&&It.setValue(G,"center",Ze.center),It.setValue(G,"modelViewMatrix",Ze.modelViewMatrix),It.setValue(G,"normalMatrix",Ze.normalMatrix),It.setValue(G,"modelMatrix",Ze.matrixWorld),Ie.isShaderMaterial||Ie.isRawShaderMaterial){let hn=Ie.uniformsGroups;for(let aa=0,sr=hn.length;aa<sr;aa++){let Vn=hn[aa];Bt.update(Vn,Dn),Bt.bind(Vn,Dn)}}return Dn})(_,D,K,ue,ee);B.setMaterial(ue,oe);let Se=K.index,Ce=1;if(ue.wireframe===!0){if(Se=Pe.getWireframeAttribute(K),Se===void 0)return;Ce=2}let Ee=K.drawRange,ke=K.attributes.position,_e=Ee.start*Ce,je=(Ee.start+Ee.count)*Ce;X!==null&&(_e=Math.max(_e,X.start*Ce),je=Math.min(je,(X.start+X.count)*Ce)),Se!==null?(_e=Math.max(_e,0),je=Math.min(je,Se.count)):ke!=null&&(_e=Math.max(_e,0),je=Math.min(je,ke.count));let at=je-_e;if(at<0||at===1/0)return;let pt;Gt.setup(ee,ue,Me,K,Se);let Ke=Ne;if(Se!==null&&(pt=xe.get(Se),Ke=vt,Ke.setIndex(pt)),ee.isMesh)ue.wireframe===!0?(B.setLineWidth(ue.wireframeLinewidth*T()),Ke.setMode(G.LINES)):Ke.setMode(G.TRIANGLES);else if(ee.isLine){let We=ue.linewidth;We===void 0&&(We=1),B.setLineWidth(We*T()),ee.isLineSegments?Ke.setMode(G.LINES):ee.isLineLoop?Ke.setMode(G.LINE_LOOP):Ke.setMode(G.LINE_STRIP)}else ee.isPoints?Ke.setMode(G.POINTS):ee.isSprite&&Ke.setMode(G.TRIANGLES);if(ee.isBatchedMesh)if(ee._multiDrawInstances!==null)Ls("THREE.WebGLRenderer: renderMultiDrawInstances has been deprecated and will be removed in r184. Append to renderMultiDraw arguments and use indirection."),Ke.renderMultiDrawInstances(ee._multiDrawStarts,ee._multiDrawCounts,ee._multiDrawCount,ee._multiDrawInstances);else if(P.get("WEBGL_multi_draw"))Ke.renderMultiDraw(ee._multiDrawStarts,ee._multiDrawCounts,ee._multiDrawCount);else{let We=ee._multiDrawStarts,ot=ee._multiDrawCounts,Qe=ee._multiDrawCount,Ie=Se?xe.get(Se).bytesPerElement:1,Ze=J.get(ue).currentProgram.getUniforms();for(let sn=0;sn<Qe;sn++)Ze.setValue(G,"_gl_DrawID",sn),Ke.render(We[sn]/Ie,ot[sn])}else if(ee.isInstancedMesh)Ke.renderInstances(_e,at,ee.count);else if(K.isInstancedBufferGeometry){let We=K._maxInstanceCount!==void 0?K._maxInstanceCount:1/0,ot=Math.min(K.instanceCount,We);Ke.renderInstances(_e,at,ot)}else Ke.render(_e,at)},this.compile=function(_,D,K=null){K===null&&(K=_),x=mt.get(K),x.init(D),y.push(x),K.traverseVisible(function(ee){ee.isLight&&ee.layers.test(D.layers)&&(x.pushLight(ee),ee.castShadow&&x.pushShadow(ee))}),_!==K&&_.traverseVisible(function(ee){ee.isLight&&ee.layers.test(D.layers)&&(x.pushLight(ee),ee.castShadow&&x.pushShadow(ee))}),x.setupLights();let ue=new Set;return _.traverse(function(ee){if(!(ee.isMesh||ee.isPoints||ee.isLine||ee.isSprite))return;let X=ee.material;if(X)if(Array.isArray(X))for(let oe=0;oe<X.length;oe++){let Me=X[oe];er(Me,K,ee),ue.add(Me)}else er(X,K,ee),ue.add(X)}),x=y.pop(),ue},this.compileAsync=function(_,D,K=null){let ue=this.compile(_,D,K);return new Promise(ee=>{function X(){ue.forEach(function(oe){J.get(oe).currentProgram.isReady()&&ue.delete(oe)}),ue.size!==0?setTimeout(X,10):ee(_)}P.get("KHR_parallel_shader_compile")!==null?X():setTimeout(X,10)})};let Hn=null;function tr(){Tn.stop()}function nr(){Tn.start()}let Tn=new Zf;function En(_,D,K,ue){if(_.visible===!1)return;if(_.layers.test(D.layers)){if(_.isGroup)K=_.renderOrder;else if(_.isLOD)_.autoUpdate===!0&&_.update(D);else if(_.isLight)x.pushLight(_),_.castShadow&&x.pushShadow(_);else if(_.isSprite){if(!_.frustumCulled||de.intersectsSprite(_)){ue&&A.setFromMatrixPosition(_.matrixWorld).applyMatrix4(Je);let X=Ue.update(_),oe=_.material;oe.visible&&m.push(_,X,oe,K,A.z,null)}}else if((_.isMesh||_.isLine||_.isPoints)&&(!_.frustumCulled||de.intersectsObject(_))){let X=Ue.update(_),oe=_.material;if(ue&&(_.boundingSphere!==void 0?(_.boundingSphere===null&&_.computeBoundingSphere(),A.copy(_.boundingSphere.center)):(X.boundingSphere===null&&X.computeBoundingSphere(),A.copy(X.boundingSphere.center)),A.applyMatrix4(_.matrixWorld).applyMatrix4(Je)),Array.isArray(oe)){let Me=X.groups;for(let Se=0,Ce=Me.length;Se<Ce;Se++){let Ee=Me[Se],ke=oe[Ee.materialIndex];ke&&ke.visible&&m.push(_,X,ke,K,A.z,Ee)}}else oe.visible&&m.push(_,X,oe,K,A.z,null)}}let ee=_.children;for(let X=0,oe=ee.length;X<oe;X++)En(ee[X],D,K,ue)}function Ci(_,D,K,ue){let ee=_.opaque,X=_.transmissive,oe=_.transparent;x.setupLightsView(K),le===!0&&Ae.setGlobalState(S.clippingPlanes,K),ue&&B.viewport($.copy(ue)),ee.length>0&&Kn(ee,D,K),X.length>0&&Kn(X,D,K),oe.length>0&&Kn(oe,D,K),B.buffers.depth.setTest(!0),B.buffers.depth.setMask(!0),B.buffers.color.setMask(!0),B.setPolygonOffset(!1)}function ir(_,D,K,ue){if((K.isScene===!0?K.overrideMaterial:null)!==null)return;x.state.transmissionRenderTarget[ue.id]===void 0&&(x.state.transmissionRenderTarget[ue.id]=new mn(1,1,{generateMipmaps:!0,type:P.has("EXT_color_buffer_half_float")||P.has("EXT_color_buffer_float")?js:Ai,minFilter:$i,samples:4,stencilBuffer:s,resolveDepthBuffer:!1,resolveStencilBuffer:!1,colorSpace:yt.workingColorSpace}));let ee=x.state.transmissionRenderTarget[ue.id],X=ue.viewport||$;ee.setSize(X.z*S.transmissionResolutionScale,X.w*S.transmissionResolutionScale);let oe=S.getRenderTarget(),Me=S.getActiveCubeFace(),Se=S.getActiveMipmapLevel();S.setRenderTarget(ee),S.getClearColor(j),re=S.getClearAlpha(),re<1&&S.setClearColor(16777215,.5),S.clear(),O&&tt.render(K);let Ce=S.toneMapping;S.toneMapping=Ki;let Ee=ue.viewport;if(ue.viewport!==void 0&&(ue.viewport=void 0),x.setupLightsView(ue),le===!0&&Ae.setGlobalState(S.clippingPlanes,ue),Kn(_,K,ue),te.updateMultisampleRenderTarget(ee),te.updateRenderTargetMipmap(ee),P.has("WEBGL_multisampled_render_to_texture")===!1){let ke=!1;for(let _e=0,je=D.length;_e<je;_e++){let at=D[_e],pt=at.object,Ke=at.geometry,We=at.material,ot=at.group;if(We.side===Ft&&pt.layers.test(ue.layers)){let Qe=We.side;We.side=Yt,We.needsUpdate=!0,li(pt,K,ue,Ke,We,ot),We.side=Qe,We.needsUpdate=!0,ke=!0}}ke===!0&&(te.updateMultisampleRenderTarget(ee),te.updateRenderTargetMipmap(ee))}S.setRenderTarget(oe,Me,Se),S.setClearColor(j,re),Ee!==void 0&&(ue.viewport=Ee),S.toneMapping=Ce}function Kn(_,D,K){let ue=D.isScene===!0?D.overrideMaterial:null;for(let ee=0,X=_.length;ee<X;ee++){let oe=_[ee],Me=oe.object,Se=oe.geometry,Ce=oe.group,Ee=oe.material;Ee.allowOverride===!0&&ue!==null&&(Ee=ue),Me.layers.test(K.layers)&&li(Me,D,K,Se,Ee,Ce)}}function li(_,D,K,ue,ee,X){_.onBeforeRender(S,D,K,ue,ee,X),_.modelViewMatrix.multiplyMatrices(K.matrixWorldInverse,_.matrixWorld),_.normalMatrix.getNormalMatrix(_.modelViewMatrix),ee.onBeforeRender(S,D,K,ue,_,X),ee.transparent===!0&&ee.side===Ft&&ee.forceSinglePass===!1?(ee.side=Yt,ee.needsUpdate=!0,S.renderBufferDirect(K,D,ue,ee,_,X),ee.side=ii,ee.needsUpdate=!0,S.renderBufferDirect(K,D,ue,ee,_,X),ee.side=Ft):S.renderBufferDirect(K,D,ue,ee,_,X),_.onAfterRender(S,D,K,ue,ee,X)}function Gn(_,D,K){D.isScene!==!0&&(D=q);let ue=J.get(_),ee=x.state.lights,X=x.state.shadowsArray,oe=ee.state.version,Me=Ve.getParameters(_,ee.state,X,D,K),Se=Ve.getProgramCacheKey(Me),Ce=ue.programs;ue.environment=_.isMeshStandardMaterial?D.environment:null,ue.fog=D.fog,ue.envMap=(_.isMeshStandardMaterial?Te:ve).get(_.envMap||ue.environment),ue.envMapRotation=ue.environment!==null&&_.envMap===null?D.environmentRotation:_.envMapRotation,Ce===void 0&&(_.addEventListener("dispose",Zn),Ce=new Map,ue.programs=Ce);let Ee=Ce.get(Se);if(Ee!==void 0){if(ue.currentProgram===Ee&&ue.lightsStateVersion===oe)return Lr(_,Me),Ee}else Me.uniforms=Ve.getUniforms(_),_.onBeforeCompile(Me,S),Ee=Ve.acquireProgram(Me,Se),Ce.set(Se,Ee),ue.uniforms=Me.uniforms;let ke=ue.uniforms;return(_.isShaderMaterial||_.isRawShaderMaterial)&&_.clipping!==!0||(ke.clippingPlanes=Ae.uniform),Lr(_,Me),ue.needsLights=(function(_e){return _e.isMeshLambertMaterial||_e.isMeshToonMaterial||_e.isMeshPhongMaterial||_e.isMeshStandardMaterial||_e.isShadowMaterial||_e.isShaderMaterial&&_e.lights===!0})(_),ue.lightsStateVersion=oe,ue.needsLights&&(ke.ambientLightColor.value=ee.state.ambient,ke.lightProbe.value=ee.state.probe,ke.directionalLights.value=ee.state.directional,ke.directionalLightShadows.value=ee.state.directionalShadow,ke.spotLights.value=ee.state.spot,ke.spotLightShadows.value=ee.state.spotShadow,ke.rectAreaLights.value=ee.state.rectArea,ke.ltc_1.value=ee.state.rectAreaLTC1,ke.ltc_2.value=ee.state.rectAreaLTC2,ke.pointLights.value=ee.state.point,ke.pointLightShadows.value=ee.state.pointShadow,ke.hemisphereLights.value=ee.state.hemi,ke.directionalShadowMap.value=ee.state.directionalShadowMap,ke.directionalShadowMatrix.value=ee.state.directionalShadowMatrix,ke.spotShadowMap.value=ee.state.spotShadowMap,ke.spotLightMatrix.value=ee.state.spotLightMatrix,ke.spotLightMap.value=ee.state.spotLightMap,ke.pointShadowMap.value=ee.state.pointShadowMap,ke.pointShadowMatrix.value=ee.state.pointShadowMatrix),ue.currentProgram=Ee,ue.uniformsList=null,Ee}function ci(_){if(_.uniformsList===null){let D=_.currentProgram.getUniforms();_.uniformsList=Js.seqWithValue(D.seq,_.uniforms)}return _.uniformsList}function Lr(_,D){let K=J.get(_);K.outputColorSpace=D.outputColorSpace,K.batching=D.batching,K.batchingColor=D.batchingColor,K.instancing=D.instancing,K.instancingColor=D.instancingColor,K.instancingMorph=D.instancingMorph,K.skinning=D.skinning,K.morphTargets=D.morphTargets,K.morphNormals=D.morphNormals,K.morphColors=D.morphColors,K.morphTargetsCount=D.morphTargetsCount,K.numClippingPlanes=D.numClippingPlanes,K.numIntersection=D.numClipIntersection,K.vertexAlphas=D.vertexAlphas,K.vertexTangents=D.vertexTangents,K.toneMapping=D.toneMapping}Tn.setAnimationLoop(function(_){Hn&&Hn(_)}),typeof self!="undefined"&&Tn.setContext(self),this.setAnimationLoop=function(_){Hn=_,ht.setAnimationLoop(_),_===null?Tn.stop():Tn.start()},ht.addEventListener("sessionstart",tr),ht.addEventListener("sessionend",nr),this.render=function(_,D){if(D!==void 0&&D.isCamera!==!0)return void console.error("THREE.WebGLRenderer.render: camera is not an instance of THREE.Camera.");if(w===!0)return;if(_.matrixWorldAutoUpdate===!0&&_.updateMatrixWorld(),D.parent===null&&D.matrixWorldAutoUpdate===!0&&D.updateMatrixWorld(),ht.enabled===!0&&ht.isPresenting===!0&&(ht.cameraAutoUpdate===!0&&ht.updateCamera(D),D=ht.getCamera()),_.isScene===!0&&_.onBeforeRender(S,_,D,F),x=mt.get(_,y.length),x.init(D),y.push(x),Je.multiplyMatrices(D.projectionMatrix,D.matrixWorldInverse),de.setFromProjectionMatrix(Je,Wi,D.reversedDepth),Be=this.localClippingEnabled,le=Ae.init(this.clippingPlanes,Be),m=xt.get(_,v.length),m.init(),v.push(m),ht.enabled===!0&&ht.isPresenting===!0){let X=S.xr.getDepthSensingMesh();X!==null&&En(X,D,-1/0,S.sortObjects)}En(_,D,0,S.sortObjects),m.finish(),S.sortObjects===!0&&m.sort(be,ze),O=ht.enabled===!1||ht.isPresenting===!1||ht.hasDepthSensing()===!1,O&&tt.addToRenderList(m,_),this.info.render.frame++,le===!0&&Ae.beginShadows();let K=x.state.shadowsArray;Xe.render(K,_,D),le===!0&&Ae.endShadows(),this.info.autoReset===!0&&this.info.reset();let ue=m.opaque,ee=m.transmissive;if(x.setupLights(),D.isArrayCamera){let X=D.cameras;if(ee.length>0)for(let oe=0,Me=X.length;oe<Me;oe++)ir(ue,ee,_,X[oe]);O&&tt.render(_);for(let oe=0,Me=X.length;oe<Me;oe++){let Se=X[oe];Ci(m,_,Se,Se.viewport)}}else ee.length>0&&ir(ue,ee,_,D),O&&tt.render(_),Ci(m,_,D);F!==null&&N===0&&(te.updateMultisampleRenderTarget(F),te.updateRenderTargetMipmap(F)),_.isScene===!0&&_.onAfterRender(S,_,D),Gt.resetDefaultState(),L=-1,H=null,y.pop(),y.length>0?(x=y[y.length-1],le===!0&&Ae.setGlobalState(S.clippingPlanes,x.state.camera)):x=null,v.pop(),m=v.length>0?v[v.length-1]:null},this.getActiveCubeFace=function(){return I},this.getActiveMipmapLevel=function(){return N},this.getRenderTarget=function(){return F},this.setRenderTargetTextures=function(_,D,K){let ue=J.get(_);ue.__autoAllocateDepthBuffer=_.resolveDepthBuffer===!1,ue.__autoAllocateDepthBuffer===!1&&(ue.__useRenderToTexture=!1),J.get(_.texture).__webglTexture=D,J.get(_.depthTexture).__webglTexture=ue.__autoAllocateDepthBuffer?void 0:K,ue.__hasExternalTextures=!0},this.setRenderTargetFramebuffer=function(_,D){let K=J.get(_);K.__webglFramebuffer=D,K.__useDefaultFramebuffer=D===void 0};let U=G.createFramebuffer();this.setRenderTarget=function(_,D=0,K=0){F=_,I=D,N=K;let ue=!0,ee=null,X=!1,oe=!1;if(_){let Me=J.get(_);if(Me.__useDefaultFramebuffer!==void 0)B.bindFramebuffer(G.FRAMEBUFFER,null),ue=!1;else if(Me.__webglFramebuffer===void 0)te.setupRenderTarget(_);else if(Me.__hasExternalTextures)te.rebindTextures(_,J.get(_.texture).__webglTexture,J.get(_.depthTexture).__webglTexture);else if(_.depthBuffer){let Ee=_.depthTexture;if(Me.__boundDepthTexture!==Ee){if(Ee!==null&&J.has(Ee)&&(_.width!==Ee.image.width||_.height!==Ee.image.height))throw new Error("WebGLRenderTarget: Attached DepthTexture is initialized to the incorrect size.");te.setupDepthRenderbuffer(_)}}let Se=_.texture;(Se.isData3DTexture||Se.isDataArrayTexture||Se.isCompressedArrayTexture)&&(oe=!0);let Ce=J.get(_).__webglFramebuffer;_.isWebGLCubeRenderTarget?(ee=Array.isArray(Ce[D])?Ce[D][K]:Ce[D],X=!0):ee=_.samples>0&&te.useMultisampledRTT(_)===!1?J.get(_).__webglMultisampledFramebuffer:Array.isArray(Ce)?Ce[K]:Ce,$.copy(_.viewport),W.copy(_.scissor),ne=_.scissorTest}else $.copy(Fe).multiplyScalar(se).floor(),W.copy(De).multiplyScalar(se).floor(),ne=ce;if(K!==0&&(ee=U),B.bindFramebuffer(G.FRAMEBUFFER,ee)&&ue&&B.drawBuffers(_,ee),B.viewport($),B.scissor(W),B.setScissorTest(ne),X){let Me=J.get(_.texture);G.framebufferTexture2D(G.FRAMEBUFFER,G.COLOR_ATTACHMENT0,G.TEXTURE_CUBE_MAP_POSITIVE_X+D,Me.__webglTexture,K)}else if(oe){let Me=D;for(let Se=0;Se<_.textures.length;Se++){let Ce=J.get(_.textures[Se]);G.framebufferTextureLayer(G.FRAMEBUFFER,G.COLOR_ATTACHMENT0+Se,Ce.__webglTexture,K,Me)}}else if(_!==null&&K!==0){let Me=J.get(_.texture);G.framebufferTexture2D(G.FRAMEBUFFER,G.COLOR_ATTACHMENT0,G.TEXTURE_2D,Me.__webglTexture,K)}L=-1},this.readRenderTargetPixels=function(_,D,K,ue,ee,X,oe,Me=0){if(!_||!_.isWebGLRenderTarget)return void console.error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");let Se=J.get(_).__webglFramebuffer;if(_.isWebGLCubeRenderTarget&&oe!==void 0&&(Se=Se[oe]),Se){B.bindFramebuffer(G.FRAMEBUFFER,Se);try{let Ce=_.textures[Me],Ee=Ce.format,ke=Ce.type;if(!k.textureFormatReadable(Ee))return void console.error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not in RGBA or implementation defined format.");if(!k.textureTypeReadable(ke))return void console.error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not in UnsignedByteType or implementation defined type.");D>=0&&D<=_.width-ue&&K>=0&&K<=_.height-ee&&(_.textures.length>1&&G.readBuffer(G.COLOR_ATTACHMENT0+Me),G.readPixels(D,K,ue,ee,nt.convert(Ee),nt.convert(ke),X))}finally{let Ce=F!==null?J.get(F).__webglFramebuffer:null;B.bindFramebuffer(G.FRAMEBUFFER,Ce)}}},this.readRenderTargetPixelsAsync=async function(_,D,K,ue,ee,X,oe,Me=0){if(!_||!_.isWebGLRenderTarget)throw new Error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");let Se=J.get(_).__webglFramebuffer;if(_.isWebGLCubeRenderTarget&&oe!==void 0&&(Se=Se[oe]),Se){if(D>=0&&D<=_.width-ue&&K>=0&&K<=_.height-ee){B.bindFramebuffer(G.FRAMEBUFFER,Se);let Ce=_.textures[Me],Ee=Ce.format,ke=Ce.type;if(!k.textureFormatReadable(Ee))throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in RGBA or implementation defined format.");if(!k.textureTypeReadable(ke))throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in UnsignedByteType or implementation defined type.");let _e=G.createBuffer();G.bindBuffer(G.PIXEL_PACK_BUFFER,_e),G.bufferData(G.PIXEL_PACK_BUFFER,X.byteLength,G.STREAM_READ),_.textures.length>1&&G.readBuffer(G.COLOR_ATTACHMENT0+Me),G.readPixels(D,K,ue,ee,nt.convert(Ee),nt.convert(ke),0);let je=F!==null?J.get(F).__webglFramebuffer:null;B.bindFramebuffer(G.FRAMEBUFFER,je);let at=G.fenceSync(G.SYNC_GPU_COMMANDS_COMPLETE,0);return G.flush(),await _f(G,at,4),G.bindBuffer(G.PIXEL_PACK_BUFFER,_e),G.getBufferSubData(G.PIXEL_PACK_BUFFER,0,X),G.deleteBuffer(_e),G.deleteSync(at),X}throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: requested read bounds are out of range.")}},this.copyFramebufferToTexture=function(_,D=null,K=0){let ue=Math.pow(2,-K),ee=Math.floor(_.image.width*ue),X=Math.floor(_.image.height*ue),oe=D!==null?D.x:0,Me=D!==null?D.y:0;te.setTexture2D(_,0),G.copyTexSubImage2D(G.TEXTURE_2D,K,0,0,oe,Me,ee,X),B.unbindTexture()};let Z=G.createFramebuffer(),fe=G.createFramebuffer();this.copyTextureToTexture=function(_,D,K=null,ue=null,ee=0,X=null){let oe,Me,Se,Ce,Ee,ke,_e,je,at;X===null&&(ee!==0?(Ls("WebGLRenderer: copyTextureToTexture function signature has changed to support src and dst mipmap levels."),X=ee,ee=0):X=0);let pt=_.isCompressedTexture?_.mipmaps[X]:_.image;if(K!==null)oe=K.max.x-K.min.x,Me=K.max.y-K.min.y,Se=K.isBox3?K.max.z-K.min.z:1,Ce=K.min.x,Ee=K.min.y,ke=K.isBox3?K.min.z:0;else{let Ln=Math.pow(2,-ee);oe=Math.floor(pt.width*Ln),Me=Math.floor(pt.height*Ln),Se=_.isDataArrayTexture?pt.depth:_.isData3DTexture?Math.floor(pt.depth*Ln):1,Ce=0,Ee=0,ke=0}ue!==null?(_e=ue.x,je=ue.y,at=ue.z):(_e=0,je=0,at=0);let Ke=nt.convert(D.format),We=nt.convert(D.type),ot;D.isData3DTexture?(te.setTexture3D(D,0),ot=G.TEXTURE_3D):D.isDataArrayTexture||D.isCompressedArrayTexture?(te.setTexture2DArray(D,0),ot=G.TEXTURE_2D_ARRAY):(te.setTexture2D(D,0),ot=G.TEXTURE_2D),G.pixelStorei(G.UNPACK_FLIP_Y_WEBGL,D.flipY),G.pixelStorei(G.UNPACK_PREMULTIPLY_ALPHA_WEBGL,D.premultiplyAlpha),G.pixelStorei(G.UNPACK_ALIGNMENT,D.unpackAlignment);let Qe=G.getParameter(G.UNPACK_ROW_LENGTH),Ie=G.getParameter(G.UNPACK_IMAGE_HEIGHT),Ze=G.getParameter(G.UNPACK_SKIP_PIXELS),sn=G.getParameter(G.UNPACK_SKIP_ROWS),kt=G.getParameter(G.UNPACK_SKIP_IMAGES);G.pixelStorei(G.UNPACK_ROW_LENGTH,pt.width),G.pixelStorei(G.UNPACK_IMAGE_HEIGHT,pt.height),G.pixelStorei(G.UNPACK_SKIP_PIXELS,Ce),G.pixelStorei(G.UNPACK_SKIP_ROWS,Ee),G.pixelStorei(G.UNPACK_SKIP_IMAGES,ke);let St=_.isDataArrayTexture||_.isData3DTexture,hi=D.isDataArrayTexture||D.isData3DTexture;if(_.isDepthTexture){let Ln=J.get(_),Pi=J.get(D),yn=J.get(Ln.__renderTarget),rr=J.get(Pi.__renderTarget);B.bindFramebuffer(G.READ_FRAMEBUFFER,yn.__webglFramebuffer),B.bindFramebuffer(G.DRAW_FRAMEBUFFER,rr.__webglFramebuffer);for(let Ii=0;Ii<Se;Ii++)St&&(G.framebufferTextureLayer(G.READ_FRAMEBUFFER,G.COLOR_ATTACHMENT0,J.get(_).__webglTexture,ee,ke+Ii),G.framebufferTextureLayer(G.DRAW_FRAMEBUFFER,G.COLOR_ATTACHMENT0,J.get(D).__webglTexture,X,at+Ii)),G.blitFramebuffer(Ce,Ee,oe,Me,_e,je,oe,Me,G.DEPTH_BUFFER_BIT,G.NEAREST);B.bindFramebuffer(G.READ_FRAMEBUFFER,null),B.bindFramebuffer(G.DRAW_FRAMEBUFFER,null)}else if(ee!==0||_.isRenderTargetTexture||J.has(_)){let Ln=J.get(_),Pi=J.get(D);B.bindFramebuffer(G.READ_FRAMEBUFFER,Z),B.bindFramebuffer(G.DRAW_FRAMEBUFFER,fe);for(let yn=0;yn<Se;yn++)St?G.framebufferTextureLayer(G.READ_FRAMEBUFFER,G.COLOR_ATTACHMENT0,Ln.__webglTexture,ee,ke+yn):G.framebufferTexture2D(G.READ_FRAMEBUFFER,G.COLOR_ATTACHMENT0,G.TEXTURE_2D,Ln.__webglTexture,ee),hi?G.framebufferTextureLayer(G.DRAW_FRAMEBUFFER,G.COLOR_ATTACHMENT0,Pi.__webglTexture,X,at+yn):G.framebufferTexture2D(G.DRAW_FRAMEBUFFER,G.COLOR_ATTACHMENT0,G.TEXTURE_2D,Pi.__webglTexture,X),ee!==0?G.blitFramebuffer(Ce,Ee,oe,Me,_e,je,oe,Me,G.COLOR_BUFFER_BIT,G.NEAREST):hi?G.copyTexSubImage3D(ot,X,_e,je,at+yn,Ce,Ee,oe,Me):G.copyTexSubImage2D(ot,X,_e,je,Ce,Ee,oe,Me);B.bindFramebuffer(G.READ_FRAMEBUFFER,null),B.bindFramebuffer(G.DRAW_FRAMEBUFFER,null)}else hi?_.isDataTexture||_.isData3DTexture?G.texSubImage3D(ot,X,_e,je,at,oe,Me,Se,Ke,We,pt.data):D.isCompressedArrayTexture?G.compressedTexSubImage3D(ot,X,_e,je,at,oe,Me,Se,Ke,pt.data):G.texSubImage3D(ot,X,_e,je,at,oe,Me,Se,Ke,We,pt):_.isDataTexture?G.texSubImage2D(G.TEXTURE_2D,X,_e,je,oe,Me,Ke,We,pt.data):_.isCompressedTexture?G.compressedTexSubImage2D(G.TEXTURE_2D,X,_e,je,pt.width,pt.height,Ke,pt.data):G.texSubImage2D(G.TEXTURE_2D,X,_e,je,oe,Me,Ke,We,pt);G.pixelStorei(G.UNPACK_ROW_LENGTH,Qe),G.pixelStorei(G.UNPACK_IMAGE_HEIGHT,Ie),G.pixelStorei(G.UNPACK_SKIP_PIXELS,Ze),G.pixelStorei(G.UNPACK_SKIP_ROWS,sn),G.pixelStorei(G.UNPACK_SKIP_IMAGES,kt),X===0&&D.generateMipmaps&&G.generateMipmap(ot),B.unbindTexture()},this.initRenderTarget=function(_){J.get(_).__webglFramebuffer===void 0&&te.setupRenderTarget(_)},this.initTexture=function(_){_.isCubeTexture?te.setTextureCube(_,0):_.isData3DTexture?te.setTexture3D(_,0):_.isDataArrayTexture||_.isCompressedArrayTexture?te.setTexture2DArray(_,0):te.setTexture2D(_,0),B.unbindTexture()},this.resetState=function(){I=0,N=0,F=null,B.reset(),Gt.reset()},typeof __THREE_DEVTOOLS__!="undefined"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}get coordinateSystem(){return Wi}get outputColorSpace(){return this._outputColorSpace}set outputColorSpace(e){this._outputColorSpace=e;let t=this.getContext();t.drawingBufferColorSpace=yt._getDrawingBufferColorSpace(e),t.unpackColorSpace=yt._getUnpackColorSpace()}};var Fu={};So(Fu,{mulberry32:()=>In});function In(i){let e=i>>>0;return function(){e|=0,e=e+1831565813|0;let t=Math.imul(e^e>>>15,1|e);return t=t+Math.imul(t^t>>>7,61|t)^t,((t^t>>>14)>>>0)/4294967296}}var Pr=[{key:"golden-hour",label:"Golden Hour",accent:"#fbbf24",accent2:"#fdba74",bg0:"#050816",bg1:"#221a44",beam:"255,214,150",confetti:["#fbbf24","#fdba74","#fff3d6","#ffd700","#a7bedd"]},{key:"nord-sky",label:"Nord Sky",accent:"#38bdf8",accent2:"#7dd3fc",bg0:"#030712",bg1:"#12234a",beam:"150,210,255",confetti:["#38bdf8","#7dd3fc","#e8f7ff","#ffd700","#ffffff"]},{key:"forest-signal",label:"Forest Signal",accent:"#4ade80",accent2:"#86efac",bg0:"#03110b",bg1:"#0a2e20",beam:"150,240,190",confetti:["#4ade80","#86efac","#eafff2","#ffd700","#baf7d0"]},{key:"rose-pulse",label:"Rose Pulse",accent:"#fb7185",accent2:"#fda4af",bg0:"#0d0710",bg1:"#341423",beam:"255,165,185",confetti:["#fb7185","#fda4af","#fff0f2","#ffd700","#ffc2cb"]},{key:"cobalt-stage",label:"Cobalt Stage",accent:"#818cf8",accent2:"#93c5fd",bg0:"#050816",bg1:"#1b2150",beam:"165,175,255",confetti:["#818cf8","#93c5fd","#eef1ff","#ffd700","#c7d2fe"]},{key:"graphite-lime",label:"Graphite Lime",accent:"#a3e635",accent2:"#d9f99d",bg0:"#080a08",bg1:"#1d240f",beam:"205,240,140",confetti:["#a3e635","#d9f99d","#f8ffe8","#ffd700","#e2f8b0"]}];function $s(i){let e=document.documentElement.style;e.setProperty("--accent",i.accent),e.setProperty("--accent-2",i.accent2),e.setProperty("--bg0",i.bg0),e.setProperty("--bg1",i.bg1)}function Bu(i){let e=parseInt(i.slice(1),16);return[(e>>16&255)/255,(e>>8&255)/255,(e&255)/255]}function lc(){let i=null,e=!1,t=!1,n=0,r=0,s=()=>(i||(i=new(window.AudioContext||window.webkitAudioContext)),i),a=()=>{try{s().resume()}catch(c){}};function o(c,u,l,d,p=0){let f=s(),g=f.currentTime+p,m=f.createOscillator(),x=f.createGain();m.type=u,m.frequency.value=c,x.gain.setValueAtTime(0,g),x.gain.linearRampToValueAtTime(l,g+.004),x.gain.exponentialRampToValueAtTime(1e-4,g+d),m.connect(x).connect(f.destination),m.start(g),m.stop(g+d+.05)}function h(c,u,l,d=0){let p=s(),f=p.currentTime+d,g=p.createBiquadFilter();g.type="lowpass",g.Q.value=.8,g.frequency.setValueAtTime(c*5,f),g.frequency.exponentialRampToValueAtTime(c*2.1,f+l);let m=p.createGain();m.gain.setValueAtTime(0,f),m.gain.linearRampToValueAtTime(u,f+.012),m.gain.exponentialRampToValueAtTime(u*.45,f+l*.45),m.gain.exponentialRampToValueAtTime(1e-4,f+l),g.connect(m).connect(p.destination);for(let x of[1,1.006]){let v=p.createOscillator();v.type="sawtooth",v.frequency.value=c*x,v.connect(g),v.start(f),v.stop(f+l+.05)}}return{setCoins(c){e=!!c,e&&a()},setFanfare(c){t=!!c,t&&a()},unlock(){(e||t)&&a()},clink(){if(!e)return;let c=performance.now();if(c-n<45)return;n=c;let u=1700+Math.random()*1600;o(u,"sine",.045,.09),o(u*2.756,"sine",.018,.05)},blip(){e&&(o(660,"triangle",.06,.25),o(990,"triangle",.045,.3,.06))},pour(c=1.2){if(!e)return;let u=s(),l=u.currentTime,d=Math.min(3,Math.max(.4,c)),p=Math.ceil(u.sampleRate*d),f=u.createBuffer(1,p,u.sampleRate),g=f.getChannelData(0);for(let y=0;y<p;y++)g[y]=Math.random()*2-1;let m=u.createBufferSource();m.buffer=f;let x=u.createBiquadFilter();x.type="bandpass",x.Q.value=1.1,x.frequency.setValueAtTime(1400,l),x.frequency.exponentialRampToValueAtTime(480,l+d);let v=u.createGain();v.gain.setValueAtTime(0,l),v.gain.linearRampToValueAtTime(.05,l+.08),v.gain.setValueAtTime(.05,l+d*.7),v.gain.exponentialRampToValueAtTime(1e-4,l+d),m.connect(x).connect(v).connect(u.destination),m.start(l),m.stop(l+d+.05)},chime(){e&&[523.25,659.25,783.99,1046.5].forEach((c,u)=>o(c,"triangle",.07,.7,u*.09))},tada(){if(!t)return;let c=performance.now();c-r<1300||(r=c,a(),h(392,.075,.16),h(523.25,.075,.16,.17),h(659.25,.08,.85,.34),h(783.99,.065,.85,.34),h(1046.5,.05,.85,.34),o(2093,"sine",.04,.6,.4))}}}var zu={};So(zu,{bakedMesh:()=>_x,canvasTexture:()=>nn,paintCloth:()=>xx,paintGrain:()=>vx,paintPlanks:()=>gx,repeating:()=>yx,softShadow:()=>Ou});function fx(i,e){let t=document.createElement("canvas");return t.width=i,t.height=e,[t,t.getContext("2d")]}function mx(i){let e=new Ji(i);return e.colorSpace=Lt,e.anisotropy=4,e}function nn(i,e,t){let[n,r]=fx(i,e);return t(r,i,e),mx(n)}function gx(i,e,t,n={}){let r=In(n.seed||3),s=n.planks||9;i.fillStyle=n.base||"#3f2a18",i.fillRect(0,0,e,t);for(let a=0;a<s;a++){let o=(r()-.5)*(n.light||24);i.fillStyle=o>0?`rgba(255,214,160,${o/255})`:`rgba(0,0,0,${-o/255})`;let h=n.horizontal?0:e/s*a,c=n.horizontal?t/s*a:0;i.fillRect(h,c,n.horizontal?e:e/s+1,n.horizontal?t/s+1:t),i.strokeStyle="rgba(16,8,3,0.3)",i.lineWidth=1;for(let u=0;u<3;u++){let l=r();i.beginPath();for(let d=0;d<=6;d++){let p=d/6,f=n.horizontal?e*p:h+e/s*l+Math.sin(p*6+l*9)*2,g=n.horizontal?c+t/s*l+Math.sin(p*6+l*9)*2:t*p;d?i.lineTo(f,g):i.moveTo(f,g)}i.stroke()}}i.fillStyle="rgba(0,0,0,0.5)";for(let a=1;a<s;a++)n.horizontal?i.fillRect(0,t/s*a-1,e,2):i.fillRect(e/s*a-1,0,2,t)}function vx(i,e,t){let n=In(17);i.fillStyle="#e9e0d8",i.fillRect(0,0,e,t);for(let r=0;r<300;r++){let s=n()*t,a=n()*6.28,o=1+n()*4,h=n()<.62;i.strokeStyle=h?`rgba(58,22,10,${.05+n()*.17})`:`rgba(255,236,214,${.05+n()*.15})`,i.lineWidth=.6+n()*2.6;for(let c of[-t,0,t]){i.beginPath();for(let u=0;u<=e;u+=e/32)i.lineTo(u,s+c+Math.sin(u/e*6.283+a)*o+Math.sin(u/e*12.566+a*2)*o*.4);i.stroke()}}}function xx(i,e,t){i.fillStyle="#b9ada0",i.fillRect(0,0,e,t);for(let n=0;n<16;n++)for(let r=0;r<16;r++)i.fillStyle=(n+r)%2?"rgba(20,14,10,0.6)":"rgba(255,240,214,0.5)",i.fillRect(n*e/16,r*t/16,e/16-1,t/16-1)}var tm=40;function yx(i,e,t,n,r){let s=nn(t,n,r);return s.wrapS=s.wrapT=Mi,s.repeat.set(tm/i,tm/e),s.anisotropy=8,s}function _x(i,e={}){let t=new Ht({vertexColors:!0,toneMapped:!1,side:Ft,map:e.map||null,color:new He().setScalar(e.bright||1),transparent:!!e.fade});e.fade&&(t.onBeforeCompile=r=>{r.vertexShader=r.vertexShader.replace("void main() {",`varying float vFar;
void main() {
 vFar = length(vec2(position.x, min(0.0, position.z)));`),r.fragmentShader=r.fragmentShader.replace("void main() {",`varying float vFar;
void main() {`).replace("#include <opaque_fragment>",`diffuseColor.a *= 1.0 - smoothstep(${e.fade[0].toFixed(2)}, ${e.fade[1].toFixed(2)}, vFar);
#include <opaque_fragment>`)});let n=new et(i,t);return e.fade&&(n.renderOrder=-1),n}function Ou(i){let e=(i.footR||i.R)/i.k,t=new et(new Nt(e*4,e*4),new Ht({map:nn(128,128,n=>{let r=n.createRadialGradient(64,64,14,64,64,63);r.addColorStop(0,"rgba(0,0,0,0.8)"),r.addColorStop(.48,"rgba(0,0,0,0.6)"),r.addColorStop(.7,"rgba(0,0,0,0.2)"),r.addColorStop(1,"rgba(0,0,0,0)"),n.fillStyle=r,n.fillRect(0,0,128,128)}),transparent:!0,depthWrite:!1}));return t.rotation.x=-Math.PI/2,t.position.set(.05*e,-.004,-.06*e),i.shade&&t.scale.set(i.shade[0],i.shade[1],1),t}var cc=3.3,im=-1.45,ku=1.2,rm=1.05,Mx=.2;function nm(i=0){let e=cc+i,t=im-i,n=ku+i,r=rm+i,s=new Wr;return s.moveTo(-e+r,-n),s.lineTo(e-r,-n),s.absarc(e-r,-n+r,r,-Math.PI/2,0),s.lineTo(e,-t-r),s.absarc(e-r,-t-r,r,0,Math.PI/2),s.lineTo(-e+r,-t),s.absarc(-e+r,-t-r,r,Math.PI/2,Math.PI),s.lineTo(-e,-n+r),s.absarc(-e+r,-n+r,r,Math.PI,Math.PI*1.5),s}var Qs={key:"abstract",label:"Abstract glow",orbit:.42,themed:!0,dome:["#1c1a24","#3a3846","#7c766c","#ffe6c0"],hemi:[14869247,1972272,.65],keyL:[16773600,3],rimL:[11124991,1],coinEnv:1.4,exposure:1.05,bloom:{threshold:.88,strength:.28},bg:"theme",glassEnv:.3,glassEdge:14410994,build(i,e,t){let n=new He(t.accent),r=new He(t.accent2),s=(N,F)=>`rgba(${N.getStyle().match(/\d+/g).slice(0,3)},${F})`,a=N=>new Ht({toneMapped:!1,...N}),o=N=>a({transparent:!0,depthWrite:!1,blending:Pn,...N}),h=new qt;h.scale.setScalar(e.k),h.position.y=-.02+.02*e.k;let c=(N,F,L=0,H=!1)=>{let $=new et(N,F);return H&&($.rotation.x=-Math.PI/2),$.position.y=L,h.add($),$},u=new ks(nm(),14),l=u.attributes.position,d=u.attributes.uv;for(let N=0;N<l.count;N++)d.setXY(N,(l.getX(N)+cc)/(2*cc),(l.getY(N)+ku)/(ku-im));c(u,a({map:nn(512,208,(N,F,L)=>{N.fillStyle="#0d0d16",N.fillRect(0,0,F,L);let H=F/(2*cc),$=rm*H;N.beginPath(),N.roundRect(0,0,F,L,$),N.clip();for(let W=0;W<26;W++)N.strokeStyle=s(n,.011),N.lineWidth=2+W*3.2,N.beginPath(),N.roundRect(0,0,F,L,$),N.stroke()})}),-.02,!0);let p=nm().getPoints(14),f=p.length,g=[],m=[],x=[],v=n.clone().multiplyScalar(.1).add(new He("#0e0e18")),y=new He("#050509");p.forEach((N,F)=>{g.push(N.x,-.02,-N.y,N.x*.985,-.02-Mx,-N.y*.97),m.push(v.r,v.g,v.b,y.r,y.g,y.b),F<f-1&&x.push(F*2,F*2+1,F*2+2,F*2+1,F*2+3,F*2+2)});let S=new ct;S.setAttribute("position",new Ge(g,3)),S.setAttribute("color",new Ge(m,3)),S.setIndex(x),c(S,a({vertexColors:!0,side:Ft}));let w=new Ar(p.slice(0,-1).map(N=>new R(N.x,-.045,-N.y)),!0,"catmullrom",.1);c(new Cr(w,150,.024,6,!0),a({color:n})),c(new Nt(11,6.4),o({map:nn(256,128,(N,F,L)=>{N.fillStyle="#000",N.fillRect(0,0,F,L),N.setTransform(1,0,0,L/F,0,0);let H=N.createRadialGradient(F/2,F/2,0,F/2,F/2,F/2);H.addColorStop(0,s(n,.2)),H.addColorStop(.45,s(n,.11)),H.addColorStop(1,s(n,0)),N.fillStyle=H,N.fillRect(0,0,F,F)})}),-1.5,!0);let I=(N,F,L,H,$)=>{let ne=[],j=[],re=[];for(let he of[-1,1]){let se=ne.length/3;for(let be=0;be<=40;be++){let ze=-.5+be/40*($+.5),Fe=Math.sin(be/40*Math.PI)**1.5*H;for(let De of[-1,0,1]){ne.push(he*Math.cos(ze)*(N+De*F),1.1+Math.sin(ze)*(N+De*F),-3.2);let ce=De?0:Fe;j.push(L.r*ce,L.g*ce,L.b*ce)}if(be<40)for(let De of[0,1]){let ce=se+be*3+De;re.push(ce,ce+1,ce+3,ce+1,ce+4,ce+3)}}}let Y=new ct;return Y.setAttribute("position",new Ge(ne,3)),Y.setAttribute("color",new Ge(j,3)),Y.setIndex(re),c(Y,o({vertexColors:!0,side:Ft}))};return i.userData.wide=[I(3.5,.03,n,.55,.85),I(3.5,.42,n,.09,.85),I(4.5,.025,r,.34,.75),I(5.6,.02,n,.2,.65)],h.add(Ou(e)),i.add(h),null}};var sm={pub:["pub"],concert:["concert"],street:["street"],metro:["metro"],cafe:["cafe"],tavern:["tavern"],fair:["fair-set","fair"],"fair-evening":["fair-set","fair-evening"]};var hc={pub:"652315abb8",concert:"b500ee6b72",street:"2a37ff4947",metro:"6b1ed1f3fd",cafe:"6ccb9ac0e6",tavern:"55b0cac810","fair-set":"a7ef1301fb",fair:"f766e6dcbb","fair-evening":"44d7c91b27","vessel-chest":"0f00ad67f0","vessel-cauldron":"f7e72b6a1d","vessel-guitar-case":"48701be7d2"};var Hu={chest:["vessel-chest"],cauldron:["vessel-cauldron"],"guitar-case":["vessel-guitar-case"]};function Qa(i,e=!1){let t=i[0].index!==null,n=new Set(Object.keys(i[0].attributes)),r=new Set(Object.keys(i[0].morphAttributes)),s={},a={},o=i[0].morphTargetsRelative,h=new ct,c=0;for(let u=0;u<i.length;++u){let l=i[u],d=0;if(t!==(l.index!==null))return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+u+". All geometries must have compatible attributes; make sure index attribute exists among all geometries, or in none of them."),null;for(let p in l.attributes){if(!n.has(p))return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+u+'. All geometries must have compatible attributes; make sure "'+p+'" attribute exists among all geometries, or in none of them.'),null;s[p]===void 0&&(s[p]=[]),s[p].push(l.attributes[p]),d++}if(d!==n.size)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+u+". Make sure all geometries have the same number of attributes."),null;if(o!==l.morphTargetsRelative)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+u+". .morphTargetsRelative must be consistent throughout all geometries."),null;for(let p in l.morphAttributes){if(!r.has(p))return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+u+".  .morphAttributes must be consistent throughout all geometries."),null;a[p]===void 0&&(a[p]=[]),a[p].push(l.morphAttributes[p])}if(e){let p;if(t)p=l.index.count;else if(l.attributes.position!==void 0)p=l.attributes.position.count;else return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+u+". The geometry must have either an index or a position attribute"),null;h.addGroup(c,p,u),c+=p}}if(t){let u=0,l=[];for(let d=0;d<i.length;++d){let p=i[d].index;for(let f=0;f<p.count;++f)l.push(p.getX(f)+u);u+=i[d].attributes.position.count}h.setIndex(l)}for(let u in s){let l=am(s[u]);if(!l)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed while trying to merge the "+u+" attribute."),null;h.setAttribute(u,l)}for(let u in a){let l=a[u][0].length;if(l===0)break;h.morphAttributes=h.morphAttributes||{},h.morphAttributes[u]=[];for(let d=0;d<l;++d){let p=[];for(let g=0;g<a[u].length;++g)p.push(a[u][g][d]);let f=am(p);if(!f)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed while trying to merge the "+u+" morphAttribute."),null;h.morphAttributes[u].push(f)}}return h}function am(i){let e,t,n,r=-1,s=0;for(let c=0;c<i.length;++c){let u=i[c];if(e===void 0&&(e=u.array.constructor),e!==u.array.constructor)return console.error("THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.array must be of consistent array types across matching attributes."),null;if(t===void 0&&(t=u.itemSize),t!==u.itemSize)return console.error("THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.itemSize must be consistent across matching attributes."),null;if(n===void 0&&(n=u.normalized),n!==u.normalized)return console.error("THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.normalized must be consistent across matching attributes."),null;if(r===-1&&(r=u.gpuType),r!==u.gpuType)return console.error("THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.gpuType must be consistent across matching attributes."),null;s+=u.count*t}let a=new e(s),o=new st(a,t,n),h=0;for(let c=0;c<i.length;++c){let u=i[c];if(u.isInterleavedBufferAttribute){let l=h/t;for(let d=0,p=u.count;d<p;d++)for(let f=0;f<t;f++){let g=u.getComponent(d,f);o.setComponent(d+l,f,g)}}else a.set(u.array,h);h+=u.count*t}return r!==void 0&&(o.gpuType=r),o}var ea=.21/25.75;var to=[{key:"caviar",kind:"jar",label:"Caviar jar \u2014 95 ml",liters:.095,bodyD:76,bodyH:50,neckD:64,lid:"flat"},{key:"tin",kind:"heap",label:"Tin can \u2014 0.3 L",model:"tin",change:"pour"},{key:"mug",kind:"mug",label:"Beer mug \u2014 0.5 L",liters:.5,bodyD:82,bodyH:98,fill:.97,handle:!0},{key:"hat",kind:"heap",label:"Hat with a feather",model:"hat",change:"pour"},{key:"jar05",kind:"jar",label:"Jar \u2014 0.5 L",liters:.5,bodyD:98,bodyH:114,neckD:74,sides:8},{key:"guitar-case",kind:"heap",label:"Guitar case",model:"guitar-case",change:"spill",standIn:"jar05"},{key:"jar1",kind:"jar",label:"Jar \u2014 1 L",liters:1,bodyD:104,bodyH:166,neckD:88,lid:"dome",clip:!0},{key:"cauldron",kind:"heap",label:"Cauldron",model:"cauldron",change:"pour",standIn:"jar1"},{key:"jar2",kind:"jar",label:"Jar \u2014 2 L",liters:2,bodyD:124,bodyH:218,neckD:74,lid:"zinc"},{key:"stage",kind:"stage",label:"Stage jar \u2014 stylized 2 L"},{key:"chest",kind:"heap",label:"Treasure chest",model:"chest",change:"shut",standIn:"jar2"},{key:"jar3",kind:"jar",label:"Jar \u2014 3 L",liters:3,bodyD:190,bodyH:212,neckD:112,belly:.2,lid:"button",coinR:.118},{key:"jar5",kind:"jar",label:"Pickle jar \u2014 5 L",liters:5,bodyD:182,bodyH:280,neckD:146,lid:"green",paper:"pickle",coinR:.145},{key:"bucket",kind:"heap",label:"Bucket \u2014 10 L",model:"bucket",change:"pour"},{key:"bowl",kind:"sphere",label:"Fishbowl \u2014 20 L",liters:20,bodyD:340,bodyH:330,neckD:180,fill:.64,coinR:.2},{key:"pint",kind:"glass",fillMode:"liquid",label:"Beer glass \u2014 pint",liters:.57,bodyD:88,bodyH:150,botD:60,fill:.97,model:"pint"},{key:"pint-proc",kind:"glass",fillMode:"liquid",label:"Beer glass \u2014 pint (procedural)",liters:.57,bodyD:88,bodyH:150,botD:60,fill:.97}],lm="stage";function Gu(i){let e=Tx(i);return e.k=Math.max(e.topY/2.5,e.R/.98),i.kind==="heap"&&(e.k=1),e.coinR=e.coinR||.105,e.change=i.change||"slide",e}function Sx(i,e){let t=Math.min(1,Math.max(0,(i-.7)/.54)),n=.105*Math.sin(2*e+.5)+.035*Math.sin(5*e)-.05*Math.max(0,Math.sin(e))**2;return .99+.2*Math.max(0,i-.75)+t*t*(3-2*t)*n}var dc={hat:{R:1.24,footR:.66,topY:1.1,mouthR:.62,heap:{floor:.875,height:1.3,open:.735,openY:1,r0:.6,r1:1.02,brim:Sx}},tin:{R:.91,footR:.88,topY:1.28,mouthR:.58,rim:[.88,1.28],heap:{floor:1.145,height:1.02,open:.8,openY:1.28,r0:.5,r1:.86,brim:()=>1.25}},bucket:{R:1.05,footR:.8,topY:1.24,mouthR:.62,rim:[.99,1.24],heap:{floor:1.085,height:1.12,open:.89,openY:1.24,r0:.56,r1:.97,brim:()=>1.22}}};dc.chest={R:1.06,footR:1,shade:[1.02,.66],topY:.86,mouthR:.5,hinge:[.86,-.62,102*Math.PI/180],copy:{R:1.2,H:1.3,stack:.8,under:1.2},outline:[[-1.06,.68],[1.06,.68],[1.06,-.66],[-1.06,-.66]],table:[[-1.6,.34],[-1.32,.48],[-1.54,.8],[-1.22,.76],[-1.34,1.03],[-.86,.98],[.3,.94],[.62,1.03],[1.02,.88],[1.3,1.02],[1.34,.68],[1.62,.52]],heap:{floor:.735,height:1.06,r0:.62,r1:.9,sx:1.17,sz:.7,taken:(i,e,t,n)=>{let r=e<.95?n:n*.4;return t<-.5||t>.535-r||Math.abs(i)>.955-r}}};dc.cauldron={R:.97,footR:.8,topY:1.29,mouthR:.55,rim:[.91,1.28],table:[[-1.62,.42],[-1.32,.62],[-1.27,.14],[-1.36,1],[-1,.86],[-.64,1.01],[.66,1],[.92,.78],[1.18,1.03],[1.28,.2],[1.34,.6],[1.62,.84]],heap:{floor:1.155,height:1.04,open:.79,openY:1.27,r0:.5,r1:.88,brim:()=>1.26}};var ta=24*Math.PI/180,eo=[[-1.04,0],[-1.03,.2],[-.97,.42],[-.82,.62],[-.55,.74],[-.28,.72],[-.04,.585],[.12,.545],[.3,.565],[.47,.6],[.64,.545],[.76,.4],[.84,.275],[.98,.235],[1.2,.235],[1.38,.265],[1.52,.265],[1.6,.2],[1.63,0]];function om(i){let e=eo.findIndex(([r])=>i<=r);if(e<1)return 0;let[t,n]=[eo[e-1],eo[e]];return t[1]+(n[1]-t[1])*(i-t[0])/(n[0]-t[0])}dc["guitar-case"]={R:1.3,footR:1,shade:[1.1,.8],topY:.44,mouthR:.5,aside:[.1,.4],chute:{left:[1.04,.42],right:[1.63,.42],yaw:ta},outline:[...eo,...eo.slice(1,-1).reverse().map(([i,e])=>[i,-e])].map(([i,e])=>[i*Math.cos(ta)+e*Math.sin(ta),e*Math.cos(ta)-i*Math.sin(ta)]),table:[[-1.62,.66],[-1.3,.4],[-1.28,.86],[-.94,1.02],[1.02,.34],[.34,.86],[.66,1],[.74,.62],[1.06,.84],[1.38,.62],[1.42,1],[1.74,.8]],heap:{floor:.305,height:1.06,r0:.6,r1:.9,sx:1,sz:.74,yaw:ta,taken:(i,e,t,n)=>t<-.6||e<.5&&(Math.abs(t)>om(i)-.1-n*.8||[-.9,-.6,.6,.9].some(r=>Math.abs(t)+n*Math.sqrt(1-r*r)>om(i+r*n)-.08))}};function Tx(i){if(i.kind==="heap"){let{heap:a,...o}=dc[i.key];return{key:i.key,kind:"heap",heap:a,model:i.model,coinR:.15,coinH:.032,layerStep:.031,...o,dropY:a.floor+a.height+.25,fillBottom:a.floor,fillTop:a.floor+a.height,rIn:h=>h<a.openY?a.open:9}}if(i.kind==="stage")return{key:i.key,kind:"jar",stage:!0,liters:2,R:.84*.84,wall:.06*.84,coinH:.032,layerStep:.052,density:.66,wallTop:2.55*.84,shoulderEnd:2.9*.84,neckR:.554*.84,topY:3.28*.84,fillBottom:.16*.84,fillTop:2.9*.84+.06,mouthR:.49*.84,rIn(o){if(o<=2.55*.84)return .81*.84;if(o>=2.9*.84)return .53*.84;let h=(o-2.55*.84)/(.35*.84),c=h*h*(3-2*h);return(.81+(.53-.81)*c)*.84}};let e=i.bodyD/2*ea,t=i.bodyH*ea,n=Math.max(.02,Math.min(.04,e*.07)),r=(i.coinR||.105)/.105,s={key:i.key,kind:i.kind,liters:i.liters,handle:i.handle,R:e,H:t,wall:n,coinR:i.coinR||.105,coinH:.018*r,layerStep:.018*1.42*r,lid:i.lid,sides:i.sides,clip:i.clip,paper:i.paper,density:.86,fillBottom:n+.05};if(i.kind==="jar"){let a=i.neckD/2*ea,o=Math.max(.06,Math.min(t*.18,(e*(1-(i.belly||0))-a)*1.2+.04)),h=Math.max(.05,Math.min(15*ea,t*.2));s.wallTop=t-o-h,s.shoulderEnd=s.wallTop+o,s.neckR=a,s.topY=t,s.fillTop=Math.min(s.shoulderEnd+.06,t-.06),s.mouthR=a-n*.8,s.body=u=>e*(1-(i.belly||0)*((u/s.wallTop-.45)/.55)**2);let c=i.sides?Math.cos(Math.PI/i.sides):1;s.rIn=u=>{if(u<=s.wallTop)return s.body(u)*c-n;let l=s.body(s.wallTop)*c-n,d=a-n*.8;if(u>=s.shoulderEnd)return d;let p=(u-s.wallTop)/(s.shoulderEnd-s.wallTop),f=p*p*(3-2*p);return l+(d-l)*f}}else if(i.kind==="mug")s.topY=t,s.fillTop=t*(i.fill||.88),s.mouthR=e-n,s.rIn=()=>e-n;else if(i.kind==="glass"){let a=i.botD/2*ea;s.rBot=a,s.topY=t,s.fillTop=t*(i.fill||.84),s.mouthR=e-n,s.rIn=o=>a+(e-a)*Math.min(1,Math.max(0,o/t))-n}else{let a=i.neckD/2*ea,o=e*.92;s.cy=o,s.mouthR=a,s.topY=o+Math.sqrt(Math.max(.01,e*e-a*a)),s.fillTop=o+e*(i.fill||.5),s.rIn=h=>Math.sqrt(Math.max(4e-4,e*e-(h-o)*(h-o)))-n}return i.fillMode==="liquid"&&(s.fillMode="liquid",s.model=i.model,s.fillBottom=n+.012,cm(s)),s}function cm(i){let t=new Float64Array(65);for(let n=1;n<=64;n++){let r=i.fillBottom+(i.fillTop-i.fillBottom)*((n-.5)/64),s=i.rIn(r);t[n]=t[n-1]+s*s}i.levelFromPct=n=>{if(n<=0)return i.fillBottom;let r=Math.min(100,n)/100*t[64],s=i.topY*.035,a=1;for(;a<64&&t[a]<r;)a++;let o=t[a]-t[a-1]||1,h=(a-1+(r-t[a-1])/o)/64;return i.fillBottom+s+(i.fillTop-i.fillBottom-s)*h},i.liquidCone={y0:i.fillBottom,y1:i.fillTop,r0:i.rIn(i.fillBottom),r1:i.rIn(i.fillTop)}}function hm(i,e,t=null){if(!e||!e.rs||!e.rs.length)return;let n=e.rs,r=i.topY;i.rIn=s=>{let a=Math.min(.999,Math.max(0,s/r))*n.length,o=Math.min(n.length-1,Math.floor(a)),h=Math.min(n.length-1,o+1),c=a-o;return Math.max(.02,(n[o]+(n[h]-n[o])*c)*r-.004)},Number.isFinite(t)&&(i.fillBottom=Math.max(i.fillBottom,t+.004)),i.mouthR=i.rIn(i.fillTop),cm(i)}var uc=[[0,1],[.86,1],[.95,.93],[1,.76],[1,.2],[1.02,.12],[1.02,0],[.9,0]],Ex={red:{color:10103340,line:uc},green:{color:2910792,line:uc},flat:{color:2377326,line:uc,tall:.8},zinc:{color:10134701,metal:.7,line:[[0,.9],[.72,.9],[.76,1],[.93,1],[1,.86],[1,.62],[1.04,.56],[1,.5],[1,.12],[1.05,.06],[1.05,0],[.9,0]],tall:1.25},dome:{color:4611170,shiny:!0,line:[[0,1],[.4,.98],[.66,.86],[.84,.6],[.92,.36],[1.03,.34],[1.03,.06],[.9,0]],tall:1.1},button:{color:6445903,line:[[0,1],[.2,1],[.27,.93],[.27,.72],[.18,.6],[.18,.5],[.8,.42],[1,.3],[1.02,.05],[.9,0]],tall:1.7}};function Vu(i){if(i.fillMode==="liquid"||i.kind==="heap")return null;let e=Ex[i.lid||"red"],t=i.kind==="jar"?i.neckR*1.15:i.kind==="sphere"?i.mouthR*1.02:i.R*1.07,n=Math.max(.05,Math.min(.13,t*.26))*(e.tall||1);return{...e,r:t,h:n,y:i.topY-n*(e.line===uc?.62:.3)}}function um(i,e){let t=i.attributes.position,n=Math.PI*2/e.sides;for(let o=0;o<t.count;o++){let h=t.getX(o),c=t.getY(o),u=t.getZ(o),l=Math.atan2(u,h),d=l-Math.round(l/n)*n,p=Math.min(1,Math.max(0,(c-e.wallTop)/(e.shoulderEnd-e.wallTop))),f=1+(Math.cos(n/2)/Math.cos(d)-1)*(1-p);t.setXYZ(o,h*f,c,u*f)}i.computeVertexNormals();let r=i.attributes.normal,s=i.parameters.points.length,a=i.parameters.segments*s;for(let o=0;o<s;o++){let h=[0,1,2].map(u=>r.getComponent(o,u)+r.getComponent(a+o,u)),c=Math.hypot(...h)||1;for(let u=0;u<3;u++)r.setComponent(o,u,h[u]/c),r.setComponent(a+o,u,h[u]/c)}return i}function dm(i,e=!1){let{neckR:t,topY:n,shoulderEnd:r}=i,s=t*1.05,a=t*.035,o=(r+n)/2-.02,h=new Zi(s,a,e?3:6,e?16:40).rotateX(Math.PI/2).translate(0,o,0),c=(f,g,m)=>new R(f,g,m),u=t*.22,l=[h],d=f=>l.push(new Cr(new Ar(f,!1,"catmullrom",.2),e?8:20,a,e?3:6));d([c(s,o,u),c(s*1.16,o-t*.12,u),c(s*1.2,o-t*.42,u*.8),c(s*1.2,o-t*.42,-u*.8),c(s*1.16,o-t*.12,-u),c(s,o,-u)]),d([c(-s,o,u),c(-s*1.12,o+t*.12,u),c(-s*1.12,o+t*.12,-u),c(-s,o,-u)]);let p=new Zi(t*(e?1.13:1.06),t*(e?.1:.05),e?4:8,e?16:40).rotateX(Math.PI/2).translate(0,n-t*(e?.1:.02),0);return{wire:Qa(l.map(f=>f.toNonIndexed())),rubber:p}}function pm(i,e=!1){let t=[],n=(r,s)=>t.push(new ge(Math.max(.001,r),s));if(i.kind==="jar"){let{R:r,wallTop:s,shoulderEnd:a,neckR:o,topY:h}=i,c=Math.min(.05,(h-a)*.45),u=i.body||(()=>r),l=u(0),d=u(s),p=Math.min(r*.2,s*.4);if(n(.001,0),n(l*.8,0),n(l*.95,p*.3),n(u(p),p),u(p)!==d)for(let f=1,g=e?5:12;f<g;f++){let m=p+(s-p)*(f/g);n(u(m),m)}n(d,s),n(d*.96,s+(a-s)*.4),n((d+o)*.5,s+(a-s)*.8),n(o*1.02,a),n(o,a+.01),n(o,h-c),n(o*1.09,h-c*.6),n(o*1.09,h-c*.15),n(o,h),n(o*.88,h)}else if(i.kind==="mug"){let{R:r,topY:s}=i;n(.001,0),n(r*.85,0),n(r,r*.15),n(r,s-.02),n(r*1.04,s-.01),n(r*1.04,s),n(r*.9,s)}else if(i.kind==="glass"){let{R:r,rBot:s,topY:a}=i;n(.001,0),n(s*.94,0),n(s*1.04,.02),n(s,.055),n(r,a-.02),n(r*1.015,a-.008),n(r*1.015,a),n(r*.95,a)}else{let{R:r,cy:s,mouthR:a,topY:o}=i,h=Math.asin(Math.max(-1,(0-s)/r)),c=Math.asin(Math.min(1,(o-s)/r));n(.001,0);let u=e?11:22;for(let l=0;l<=u;l++){let d=h+(c-h)*(l/u);n(Math.cos(d)*r,s+Math.sin(d)*r)}n(a*.9,o)}return t}var Ju={};So(Ju,{addModels:()=>Yu,dressedModel:()=>is,modelGeometry:()=>fc,turnedGlass:()=>pc});var wx=[3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258],Ax=[0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0],Rx=[1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577],Cx=[0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13],Px=[16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15];function no(i){let e=new Uint16Array(16),t=new Uint16Array(16),n=new Uint16Array(32768);for(let r of i)e[r]++;e[0]=0;for(let r=1,s=0;r<16;r++)s=s+e[r-1]<<1,t[r]=s;for(let r=0;r<i.length;r++){let s=i[r];if(!s)continue;let a=t[s]++,o=0;for(let h=0;h<s;h++)o=o<<1|a&1,a>>=1;for(let h=o;h<32768;h+=1<<s)n[h]=r<<4|s}return n}function fm(i,e){let t=new Uint8Array(e),n=0,r=0,s=0,a=0,o=u=>{for(;a<u;)s|=(i[r++]||0)<<a,a+=8},h=u=>{o(u);let l=s&(1<<u)-1;return s>>>=u,a-=u,l},c=u=>{o(15);let l=u[s&32767];return s>>>=l&15,a-=l&15,l>>4};for(let u=0;!u;){u=h(1);let l=h(2);if(l===0){r-=a>>3,s=0,a=0;let f=i[r]|i[r+1]<<8;t.set(i.subarray(r+4,r+4+f),n),r+=4+f,n+=f;continue}let d,p;if(l===1){let f=new Uint8Array(288).fill(8);f.fill(9,144,256),f.fill(7,256,280),d=no(f),p=no(new Uint8Array(30).fill(5))}else{let f=h(5)+257,g=h(5)+1,m=h(4)+4,x=new Uint8Array(19);for(let S=0;S<m;S++)x[Px[S]]=h(3);let v=no(x),y=new Uint8Array(f+g);for(let S=0;S<f+g;){let w=c(v);if(w<16){y[S++]=w;continue}let I=w===16?y[S-1]:0;for(let N=w===16?3+h(2):w===17?3+h(3):11+h(7);N>0;N--)y[S++]=I}d=no(y.subarray(0,f)),p=no(y.subarray(f))}for(;;){let f=c(d);if(f<256){t[n++]=f;continue}if(f===256)break;let g=wx[f-257]+h(Ax[f-257]),m=c(p),x=Rx[m]+h(Cx[m]);for(let v=0;v<g;v++,n++)t[n]=t[n-x]}}return t}var mm=i=>(i[0]|i[1]<<8|i[2]<<16|i[3]<<24)>>>0;function Wu(i){let e=fm(i.subarray(4),mm(i)),t=4+mm(e),n=JSON.parse(String.fromCharCode.apply(null,e.subarray(4,t))),r=o=>e.subarray(t,t+=o),s=(o,h,c)=>{for(let u=0;u<c;u++){let l=r(h),d=r(h);for(let p=0,f=0;p<h;p++){let g=l[p]|d[p]<<8;f+=g&1?-(g+1)/2:g/2,o[p*c+u]=f}}return o},a=(o,h)=>{for(let c=0;c<3;c++){let u=r(h);for(let l=0,d=0;l<h;l++)d+=u[l],o[l*3+c]=d}return o};return n.map(({name:o,n:h,i:c,least:u,has:l,step:d,t:p,s:f})=>{let g={name:o,least:u,index:new Uint16Array(c)},m=r(c),x=r(c);for(let v=0,y=0;v<c;v++){let S=m[v]|x[v]<<8;g.index[v]=y-S,S||y++}if(l.includes("p")){let v=s(new Int16Array(h*3),h,3);g.position=new Float32Array(h*3);for(let y=0;y<h*3;y++)g.position[y]=Math.max(-1,Math.min(1,v[y]*d/32767))*f+p[y%3]}if(l.includes("f")){let v=new Uint8Array(h*12);for(let y=0;y<4;y++){let S=r(h*3);for(let w=0;w<h*3;w++)v[w*4+y]=S[w]}g.position=new Float32Array(v.buffer)}if(l.includes("n")){let v=a(new Int8Array(h*3),h);g.normal=new Float32Array(h*3);for(let y=0;y<h*3;y+=3){let S=Math.hypot(v[y],v[y+1],v[y+2])||1;for(let w=0;w<3;w++)g.normal[y+w]=v[y+w]/S}}if(l.includes("u")&&(g.uv=s(new Uint16Array(h*2),h,2)),l.includes("c")){g.color=a(new Uint8Array(h*3),h);for(let v=0;v<h*3;v+=3){let y=g.color[v];g.color[v]=g.color[v+1]+y,g.color[v+1]=y,g.color[v+2]+=y}}return g})}var gm=gi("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");var vm=gi("ba4AAO18B3hU1bb/LqdO7+mFJJAEQjppFCGUIYiCSAtFBYULhKYUBVGQJtJBBBQEbAgCikgJYi80pVoA6VUS0pOZycyc8v/2mSQUyX3c9/zu9+77zz6TPeess3ZZu6y91m/vzDAIwMAXo8YOGTMsKifq6dHjJo6ISogaG5WTkpqanhA1MionIyM7IyFqxJAJUTlR48c+HZUQNWHisPFROSkJUROjcgYmJyQnZqRmpaemp6VlJWe0Ss7KzEpIHpwQNSEqJyUxNa1VcnJyckp6WnKrlJT0zJcSGsoaP3rSmGG+slKTM5SiUpKTs/5JUSmJqckZacnJmWmt0jPTMtJSsxJSEjNTUjOystNSktNSUlMzU1ISkhOTs7LTsjJT0tIyUzJbpWVkp9XXJjk1u1VKckpKckZKRkZW+h2VGTNs4pDRvsqkZ6colUnNTvmv5M5OSctIzcrMyshKTk3NTsm+Q+6M1NTM5FYZ2VnJKWlpyRkvDQYAYAgwADSkEAAUxP/xcdfOqDPs3AV0gaBrZ5AHcZdOwA5R546gC0SdckFniDp2AJ0gym0POkLU4SGQC1H7dqADRA+1Be0hatcGPARR29agHURtckBbiFpngzYQ5WSB1hBlZ4IciLIyQDZEma1AFkQZ6SATolZpIAOi9FTQCqK0FJAOUWoySIMoJQmkQpScCFIgSmoJkiFKTABJELVsARIhSmgOWkLUIh4kQNQ8DrSAKD4WNIcorhmIhyi2KYiDqFkMiIWo6cjoptEwOgbEQKBQcNMY0Ayi//jY7pfLL5dfLr9cfrn8cvnl8svll8sv171y+f0Uv5/in19+ufxy+eXyy+WXyy+XXy6/3eu3e/12779tHPqDP/iDP/iDP/iDP/iDP/iDP/iDP/iDP/iDP/iDP/iDP/iDP/jD/4chA0YNX7B6TWBI4ZeTX+r0cFxSt8cBn5cbG9mxzaTxe3YGWFataBI5Z+4rs89emj532VsDn+nYfcvuizcBd+m3re91aj3o8eULZrx47szMR1f3mdXk0Ktt3xsz5r22rx5qMuvLVZylXfLS9Kh5GzfOi0pfmtzOInR7pONjI9cfWrZs2bJD60c+1hHnaW6UbNz6VcnYFSvGlny1dWPJjeZfLBmyK+BNvTkz06x/M2DXkF/2acZKORtR/5LAwJL+aGOONFb6g61+Sbs37+lly57O26t9qbrlmcT9y8HayOVtnnuuzfLItWD5/pV/vGRtm3SxxdUTJ662uJjU1vremS5ri290vVn4a9++vxbe7HqjeG1O3KIJSS92GHn1nXeujuzwYtKEYbFxwycmT8sdde3dd6+Nyp2WPHF4XG550ZEOscMq9+ypHBbb4UjRtg65HxcfzY0bXlVYWDU8Lvdo8cfp/Xs8OY7VDpOPHZOHadlxT7r69a99ajynGw6OHwfDddz4p2o947f9wh+4lU+fP0/n3zrA/9J23Ph2v6oOlgxgLlxgBpQcVP3a7sKmV89OmFX6+rAePYa9XjprwtmLH266dG7i7LIVw3v2HL6ibPbEc5eAdHH6px3DQmJTUmJDwjp+Ov2yKF2ZsaNTeGhcampcaHinHTOunBzUJy+ow7LS7Kefzi5d1iEozz1wkKdbcO7yspxnnskpW54b3M0zausbx1oeeTVtjyjuSXv1SMtjRVu2Fh9PPDovvVCSCtPnHU08Xlx1bdzZVYsWPBs0YULQswsWrTq74Oq1hedWL174XPDEicHPLVy8+tzCa1cX7fjEe1G94McDKflD9AO/zGwNJmQ9NujI0NLUr/cP1vwpvLr42W/OLobCJc3C/QdTBww1DPoqqw2YmNlr4NEhZSnf/PiE+qZ33qLHRy1YMOkT84snIDzxovmTSQuajBwVtXDydsu0kwidnGbZPnlhVJ6h5eWUq6eKoNkMi05dTbkcpjeEX0m9droYWSyo+PS11Cvhcw6qX3rs9djyU8eOnSqPff2xlzoeONjp5V4r4ipOHz9+uiJuRa+XO81ZGjvyt++1awY+9NDANdrvfxu5asnS1aN+/0G3dlD79oPW6n74fdRq/eg3991a/2XssQ8+OBb75fpb+1oWjE78omTDV3HHN248HvfVhpIvEo/1bvtwn+tXs0+sX38i++r1Pg8XPd67uHvfG9dyTm7YcDLn2o2+3Yund+VZ96SnN2dCmLn56Ulu9lt71+84z+RnPspCKOujZyZ7uO/W5Bz7fg0+a33zySfftJ7Fa75/Iztn5Q9rqXO2t5566i3bOWrtDysfCR2ceT7gSFG+1ZpfdCTgfGaHkNDcrAuBR4sH2GwDio8GXsjK9Zasf+zDVUZvD5erh9e46sPHPrtVsrPXptUmoWdtbU/BtHpTr509bI90iP4ppTMeNgx3TvkpukOm1ZaVG/Nzahdq+HCqS+rPMblZAQhjmmZZludZlqVpDCFCFMNwHKdScRzHMBS6lrai76TE8/PVWxet7jGgs+cfs3eBlFlF7sr8wavytvz2WtOW777+1K7i1yNbXnhNs2Xxqp75XdwjZu0GqbOLPVUDnljdbevv85slvrMicuyHB+S9Z+zlhw6V28/slQ9kjxmbcxB8/kfXisOHK7r+8Tk4mBPR1/74kw7Hw1d37br6sMPx5OOVffpW9X7K6ex+bffua92dzqd6VwHQEiY2bx4bGxUVFhYQYDBwHAAcZzAEBISFRUXFxjZv3rJlYmJiYkJCfHxMTHh4QIBez7IAsKxeHxAQHh4TEx+fkJDYFLEMx6u1Or1ep1XzHEMhgBlCUIJWzTPYjHlOpdEZTGazyaDTqDgGA8yqdQajyWQyGQ06NYvVWMWrdQaz1Wazmg06kgxQnNZgtlisVovFbNByFMZqXqM3WmwBATaLUa/hWQwoXme0WG02m81qMep4CiBepTWYrITHajJoVQyCNK81mn0Us1HL0zTiVDqSTWAgyUinYhBi7qEwhMdkDQgMCgoMsJrqee6iMIhX6822wKDg4KBAm1mvJjwKJTg4ONhHoRGvNphtQSEhISFBNrNBzSLE3kPRIpXGaA0MCQsPDwsJtBo1hOceig2pdebA0IgmUVFNIkIDzToOIe4eSgDWGmwhEVFNmzVrGhURYjPwGPP3UCxYZwwMi2oWFx8f1ywqLNCowlh1D0WL9aagiJi4FgkJLeJiIoJMaozVf6FoMFIzah1v5UKZKKoZag4SUEsqgWnOxfLR6jB1gMag4TTwv+AxKXWOjG4aG9s0OjLEZiD1uYdiwxqdJTA0Iio6OioiNNCiI3LdQzEhtdZkCw4Nj4gIDw22mbSkfe6h6JBKY7AEBoeGhYUGB1oMvna+m8L7+jQoOCQkOIj0oNJfd1NIn+pNVl+/W031/X4XBSNeTUYLoZDR4uO5m4KVMWbxjSjL7TF2J4VFnIqMXjIyyej18dxNUUOW1+hNZqvVajWb9BqehpC+h5IBKZrlVGqNRqNRqziWKCl8D6XLA9g/SxGHjJyJtTGBdDAVgkJgMAiCNmSmDLSGYVnMQY7hVJz+v+K5bzsbblMMapZ5gHa+DkJAaMj//Joz2fhGQZPUiWtXj4pKmrTmvvc5zba9qO4zNW7uNF3vKU1fve99xe4Pit5L67a7ovj99Lxd5fe9n/wA7bz4AXiKH4DnAqcmZ5sgRAzHUBBCCEi/Y0hRFAUQxVAIvtx+jBFRvJ43JHdqFw6DgnjIN2ndMUUdnBgXrDFFJScarOs2RbRkOGvLoIQZOzb04jt0CKMDBq759JWwTpNHt49KGDBzckLraYlfv2mKzFvTZ+nHPU2GiDNnh+kfb6nusWXYlfkjfh+7MmHr/BWHjJv2LEvt+eWyyy/0lZ74rkerbHXTM9pHxD50V+HdhMjZXP/a2Vr9hgVbes/vuOWVmUPTo3a+9v2hHztOSOFTnt535WDqjuLlCc/8sOKlnyzf5o/6+I2BV5vlHp14Y9uer1s/fmJOn586trw0c/+7I3KmdZnWZkhI4dlZY3dveVXs+c1UQ/oul5zfr+h8+fPf5kXVJF6Z98yv31WMeJvfMzjZIU490/Xs8qtZJ7pt277q5t6pTdZ++l3K8AlfFUzMzMIfFS2/LpxQvzaMHzPFbjzoDU9ptuybPw+HvN/qrfzEd57hPSNPLqoY3DFmzJH+y/sce+P9/V+tq1nmEM/b50yZ9eWBXwJj5l6jdj93MHL3tvNz047lPHH2GN4BbiYmD16wLK2Fd07Yn3KLDatTZ3T/agZY+dXg66POV4YnP1v96rV169ptTenT752AV86kvb3+7aEjUnt+XPz7uuElbR8ZO+lpjSVpWOYTwTMH7TAvWtKRz/yxz6yADstRycJuT+0PREPnnFjsaEpxxlhrzNjVc7uwmZlB2PrwnFVjgnKeGZQV2qz72Gfi0tSpfbQI0VpW1ywjORAbzTykQ5LSYllLTKRFpQltFqMz5xtCMEAYQ0pjMnCApSGErN6oxoxGw1AUp9NQtBfUH59D5ON7uIMEAIJpDzBWwx6AZ9bflM9gYMrKKy7648y5sxfOnz518MA3Xx89UutKTxs1cvasma+MLujbp/vD3fJyO0Q1KSvd8em8V19+acXrX+y7dNHpALJBn9iyf78Z05cumfrzOn0LhjO3CGo+dePKR9m2bcNwQJ/XP5wS0n788DaRzXtPHd88OzDrST2iWD2rS8jJCMVWKw/ZsLTWLfjAZjE2jS48oZnB/DxAAP0NAYIHOMoIEYREJ/yTmHqAfAwP0M7hD8DT4m/iiXkAHu0DyEUh3NBQCN55B326FAKAaF65B5CiadJ1EABM0xREGCMIMYUhYngDUhobsSqeAhhDAGlexULMMBgimmUQVmssGACIIeY1ahpQFAKQUWt4RHEshTDDc5gyaKz1PFoNU8+j5RHNcfU8nIbW6ClI0RRNYQpSiGIpHW2ijYyGoRnIQAbTNI1pSDM0R9EUxDylpTQUT7M0R2toPaNjeAYyoSrj/etMsQxGiGZZhG1M3ZoCaYbBdbIzDAURRRHZSStoMV2vAJQ8lAQYo/qGRAhADqL6doYNveIbgnW3ALAP0Kf8A/CoHoCHeQAe6gF4/p2HiVMBBvivagDfJ/yF506u6AeZFw9SIb5aMk5/Ycm8JqEhtoe7DnkCU6VlmBsy/OFeIVFNmi9ZPX1etQRUqfG985zl2z9MjO9uN+jffycq+v33DObuPRJbbd/llHsPTFUfP9s0O+LDN//8dMfNtzZF5jTTHO8UlTE756O44oryotjN2bNaNdEefnPb9JCH3suMjct6v33ojI+PHx6UzF2qLVy4I7Hlpwv2uC6ySZ/0XlC+iv6zUvvsc7qqm8zqiqzewsHJTKFqbPKA/KQx/B560oEt21u1/My7ZdbIJUtHzd4q7Eycu72vbUfU9uNo8eRJi+CxT5p8av1xvCMiDyd9u++RR7/4LpnqFjl3fGHq/qkTne1n/vrLKw85Jkz5MSX/3TmNwmKxw3zQWX7h5sZgsdwO23zQ2avHjzUGi/Xv5/JBZ9suXG0MFhs/rq0POmvZc1djsNimDy/6oLNXUvMbg8Uk8bIPOnvjmbcbg8UGDXT7oLMh0q7GYLGtW4p80NmzExc1DostqIfOstos+pfRsOe+PrcI3YWqtUW/NAaLjRrZxAedWS3WxmAxgz7MB51dPf5hY7DYwQMdfdCZvv2axmCxpUtW+aCz6xsnNQaLjS5o6YPOOm94tjFYrPfjRT7o7B2U3Rgs1tX+rQ86G/KUuzFYLCf7DR90Nsk2rjFYLDSkgw8609baG4PFSm595oPOBg8f2RgsZrNm+qCzcSpjY7CYslwo0FnKrN3r/2U07MndRSsi7kLVph/e2xgsNnZMtg86m777zcZgsb59Kn3QGQG6gF5vs4WFRUfHxSUkJCkhISEuLjo6LMxm86FhPsSMoGFxcS1aJCS0bJmQ0KJFXJwPMTMYuABdqFaj5lkKQorl1RqtjiBlGhVLE1uZZlUanT7KFGPQ6zQ8cW95jU5vMBKkTK/hGeKkM4onH2eNNxkNWhVxk1Vag9FksVqtFpNO7ctZrTNZrAm2BIuJoGnEldYZTBaCeVnNejVHeDi13mwNSAxoaTXfhrwUWCzAajbUgwYGszUgOTC5MVisgZIalNoYLNZASQ9ObwwWq6cEZYRkNAaLNVBywls3Bos1UNpHdWwMFmugdG32cGOwWAOlZ3yvxmCxBkrfhH6Nw2INFNS837+Mhv2V57HY7o3BYg2UbtGdG4PFGii5Ee0ag8UaKG3DshuDxRooWUp/3RcWa6BkBKc3Btc0UNKD0xqDxRooaUEpjcFiDZSUwKTGYLEGSqK1RWOwWAMlShPYGCx2m/Ig9k8QDE7519Gwv/Bk3NnOd8Ni/1I7e3x2nQxlJGHfJSOZOOkECVKISEISlKAMZCDLQIb1D4D8kUcZSohGgiTKMiQ6nFj0EMqSKEmSJPvcSeJRhshAFrxut9srSJIkioIkQ0QppibNcBxDYQBbA1lwO6vKS0rLKqtrnE63R0KsSqPVaDRand6o1/IMisAut6umouTmnzeKSitqnLUeEdBqvdlsNhmNJrPFpFfRELtcjurykqKbN4tKyqsdLo8IaZXeaLZYzOTPqFfRMqp1VVeWlxQXFxeXlFdWuzwSosnuANGdVgvZHaABdLuqK8tKbhUX3yopIzwyZHitnihPm9ViIhUSUK2rprK89Nat4pLSsqpql1dCNK/VG8neRN1AukjX1LqcjqqqioqKympHrUeQFWWu1fpUvlbNou80RW5RlkXBXUtkkoAMMavWqhgoy0Q/q3lKuqy/XisiBLy1TpdXAgAqPDoNi0SPCDmNhkPeGvUtlxcg0VVR6RIQBKIsI5pT6/UcEkSkJj6iV8Qul0eUvZW3Sh0yhSSvIEOIOL3ZyAFAa3Q8lkQIRJdbEN3lRbccgMKixysBGdB6m0WNIavVsVCSVgBGBLzMS5zACDSkNMgmWyWNBIEXiAABRmZESqQE2ku7sVNw1tTWeL0ilAGqxZW4AjuhBLCMocll4WhZRiq9XoUkCSBEBoKjstIl0VhyVjm8kAqrCuGRJAJapeIpKMsAyqLHUV1dK2KGlmtramolOqwqhIWSTJZOllWYZLHWUe0UIEVj2eNwuEQKOS0sxphmWF7FczT5v1zJ7ahxekRZEjy1DodTgDcENUfmtE5PNq7IlhSUvK4aEqqrq6qqq51u8ZbI8Wqd3mQ2W8jGlZqjkeSpramqKCsrLSkrK69yuARBZjmNzmiyWCwWk1Gn4Rgoe2prKivKSkpKSsrKq2pc3iCJYXm1Vq83GPR6rYZnaCh73S5HdWVlRUVlZXWNyy2kA4QpmmYZlmVYmqaUSouC1+v2uN0et9criFKkMmtvBzK1yZy9HYDM3OWANtzId948iH/aUsxE32fsTzvU8ljT38LOWW6oykGtE5Wpr1vOh51qerLFkdTDrQ5nHs75Kedo1sn0MwlXYm6FOA2AVYmW6tBbMVebn0v8PeV4KzP0KHOn5FZJSWl53dwhLUaUsMVs0Kt5+pwEvS5nTVVVVVW1w+l0uQWZINO8r3M0apah6Vf+jT41dU873e8+WiJQh0wUoExU4v3us5AEENGMsizJErjvvZbyECWJEdGnPoX5l3s3lOqxOaWPIai/lxvo4gPIVXF7GPjwFkXHy3UDxfc5QLkJRZYRpikEJFKIJHhFGRH8gCA4UD5DeXyrA0SYwoCsAbIoSQDKJF+EMAUll4+HlIRJPpJvfCKl1pBIBmUv7arLh6IxkmWRDGZJknx1gRSFoSRStb5aEmwJAFlSngRBVqBOSLAlIKO6+iCMlTVLKVkiPHXInQwvICxQWMai76JE7MVu7EUS9IkPobJEIvJWpgAlUh7KiwVKxAIWsBcRlUaK4L11uJ8sCKJMQDmgrIm+xVIWBRFAlcDUNa8sCkTVIcJD5CZ9DkRBlCEv0j4WKEsKj5KPLJHFlIgpijJCXrYOCxMFQXkDIfJJLCndIsqwQmAUIaEkCYKsDAwfDEd6RCZrtAyvyvWgPEkHoK95EVSWe0WBAOhuGOLyHeMd3lYeMgDN7hhL8n2ALkKL+ptwtr8rqOQ4eCr2dFzdFXsm9kzcmdg/Yv+IPaNQTtW9ORV3OpZcZ2LPKO/O1HGeifPxvYAFXzNAiH0tVzdWfZqYTGc5FXsb5gWGvrkqi6KkNLZiOEEJAiRBREwwCclkzEHS4NBnZsk+i0uGIqq/pHqShCQsNlhvkJYoqNRAlOusMmLOkYGjdLlipUnI6/V4vKJcNyoYluNYirjhkMw2r8crisW669U1NQ63ACiGYTmVRm80mw1atWL4iu6aqvKyirOWsxVVVVUOt4g5tVar1xutAYEBVgPxPWXRXVN+q+jmaevpsopKsmpiVqXVG0xmKzmlYdBwZLGrrakoKS46Zfu9pLyixumREKPSGIwWi81ms5gMGp4smq6airKS4t9svzVmhhEexVT7zXqqpLyyxsej0Zl8S4niMCv5EFPtouFyVY3TTZZNxcgyGA16rYrniRkKRW+tq6a6qop2kMZBQHA63BLm1CqOAoJXgAyxGiAk01ema7wipCjocVY5PIBVqVngddaKkFURp540M5TZEodHxkgW3K5aj0xrdBzwuAVMzgPRSBJlSNO1quvlThFIokRms0Rp9CooiLRGy9MIyV6XR2YYp/pySY1AVD9FAVGiNAYVEgFvNPAIANHtcEkM+4MKOMNFm9fgUdXyLo3DUKN1sLWUQMkURECUnXKV7CKGJZKoav5P7VV9ka5CU6Ny8h4W0DQmmskDagHnNmtYIEqQYjiORd6a6lrAcphI4BYkSCHJ41F5NQyWBAHQKp2GgR6Hww1Znsei2+VyC5KySGkEFiOJtJNap6Zlt9PlkWmOp8mK7hFEkQxGo1tH02RLheI4GnhdDqfLLZIaemrdZMYgTLMhlWFaDc/SZItAcDuJaVRV7XS5a93EkqaVI0YxJbFGnxkme92Oqoqy0pLS0vKKaofLK0GaIweKzHElcSajTs3TSPLWktGrmGEVlY4Gw8NkiamI0GsJJoMkweOqqTfDHEQoRDEqtVZnCHBrGzPDQL2pxsmoMTMMNJhqjZth/9JeAax1GqtKtVcDzjb5Jf5o8qFW+7P3Zx3M+rnVydRTSeebX48qC3YZifVlrg692ex80m/px7J/yjmYsz/rQKtDyT+3OBF9KuSC6U/+jOV0qTJ3JMzwWp3RbCbHq4yKL0wM4Mqy0pJzumvVNYoZRrGcSqVSa7U6vU6n4WksS4rhWl39FGK9iAIy8EIvkCRKZAVGhLIA3VCUKIHzchKEAqrFXghlVmJlhATsptyUBGmZARhI2I09UFaTJRNiCggeQaYoKHq8gGKw7BVlmqGAKMiYlqlamSI+jFdEFJYEj4BoCgqCiBgayYKIKAY5EaAoKHgFQGEoeLy+BIJMMRQQRPIFRVEg7oVXhiSVR0AUlgWPiGgKiSQvhuSl8tKSr0KiV5AxhUQyKBgMfHlBURQpTiY5UoiYAMTk8HoESBHNISKKRrIyqU4iERJrRBQBwsC3nEOZfBFrSFR2xUJksnUoCBJmMCkO0BB43V6AWCB7vZijZAkyXh6JoijTmJIFL6AglD1uCRDl7xUhx8BaAesEKAkAUQhKip0GPR4BIiRKXhFhBsuCV+ZZ6JUAg5EoSoiigeTxShhB0e2RMYtJ0wCkErCEGYrYLJjB0CuQtgSCS5AY4viIgJIkXvKqWCgLRCVimbQQhrLbK0LSeMS9psQy/rrIEIOPNI0kygAjIN5uBoxJC4FTQC071Q6VU+1o/NLUaGr+2XuuVnWHq6MspWRBBQ3fd8005X3d930sFyUFmbj15s/9mOpKqmOS75i+dbnLje8I1uUPoOhLfjshuIugPEi3KyrXF1YnJLgtiHxXuvpaQbk+ritAvl1teLvMhpfyP1dC976G8h3VbXhQ8lFuJZ85DYCoGDoKBfnqLUKzjIFICT4bHPlsccXKpgTlm1y+t4LyV0ejBCQS6wdLvrfYqxTrazsA6lqWKF4ipkfQEEvaK8Pb9a8XXKqrt5eMRxkelSVELCjgM6sk5QIAyViGUCImmNLmWMlEhCKUiQEmY4lADxKQIJCxjAAQiK4nFOL+ET/Q59AQw0+UiEUIZAnIpEhZcUhkCUGEiD3ucxeJn0ISUMSGI+YkICAHQr4EEBAW8iUqCUTC7hskCCl+FfETFU6ZuGMICkgii49MYsXpgpiUIyuZSIoLRrSQz0pF9VVHsq9wWeEEQJKsMiTNpDiMUp3fCeqeSDORha8a+spU5CC+EFkiiUskkm+iD6EskVEPlKYhVVcSY2UcywoLwEjyQuW4kKS4kT6pkAxkBJT2Io9AkGQElTZRSoOASEXMHeKGKoY26QrShpIit9K+ivyIglD0taWEoACQICpS1WVc10K+VicNBTlBq0hMvCYFLJXqDif4bH5fHUAOMMFSU5mpzFxqLvXFvstS8tfrNsfddF2VCfp8gX8yCwG4DwOs98R8r6X756C8vVsbNugc+S6w6LaBUq8lZXhb19SVUu/8EUhRvkPP1tXvLuUg3asRodygP+t19p1lkvEg31ZTcp2DriiVei17O1m9MvQ1nvQXlQV9zHJ9NaEM73iur6gi2B0fCQEyu0XgmzrIiyBQHHxJpiRMxqUb58tqqZZ3qlyqaq2Td2gcKqfKoSYUsjK5eCfvUjl5p8qpcvE1Gqe6WuN742RdDrWb52t5F+/inapKkQISEogOUfx4IElIAYhIVcqqmoq1gK6QffMBAwhEhmhRICLS+CKCuJzWSF4J/yqLmIxacoxM0WMi8ukxiugx7MUCJC1LyQjIRI8RuWQsUSKSJSCSJpQoCQPg9QEDZLlGUFnEkW8Rh5B4skjRYxKlrO9kekoSIqpOeYRAJDOeoFeAkoEk1SswxRKQlAlGHCDk+4KQaHFFZRHoBvm+YF1esi8vLxZ96s+H40gyJCaQqMxSXyaI2D6obh5DRW0oFQK+6sm+CplJl0rQp4gVw1wBz3zpICJ9KzsVVU0ybqi6D1ISIEBYKU2WkKBY/aIs+TSdrGBQSibEfgTEc0Jyg+6BitpXFAxUdLVA9D8QFN3r21ABkkhABUVJYeyTSuFEMnlQWkiUZVy3JlCIVJMATxIkS6zXp2UVSTFpKEApWQMFO5QgKxIvUhlBkrJq+BQ++apTkaQOkYCBbsbz14t1377qn+//lnXTXgbU6zG5YfLdtlvuUAF14FedgoENCkSun9Tgznsf052Gm3ynV+Wb0/cagHUao2F636GB5Lv0lHyP/XWHnXe3ppTr9KzPlgJ11kaDHr7DEPLpsQb7CMr32k3gth5rkKpej92pMhvyhHdrP3iXfSbDvzzUNwrwdTSptwQbpKrrAknxXuvWDiTftijr9f3ti6RHdz7J5Kbe1PTt1tT31p39Jys6jZIbhL+TA9zuVYlgwwoDBpgCiAbET6EhYGnAQczQgIXIF/8H0RmAFDq6k05TgIFAuffX8z+73e5Lb/Q3jVUsYiHLAQ4CFQvUEHMM4GG9pBqCLzSWJ8P/33zr/49yf/CH/3/Ct2NJnPB85Env5LffXUnHb2v+1In4gHO1+d8XfJQIP6uOm5z38IF5FTdPOK58vPHMc59/8+L6PhNPrys9gyZ/19qIftjAFw3yzP6tDxM3c2/bPwYVthgavs7wS8cZG94a6IjU5UZ/srUsp2BSQu+VAzuue3T4xaDjN5w91scYavZ1oaZyh3LZlaZTp7/c/v6YmeWHLz0/27x1g/bRFr2+y6tcm7g57s/ItospZ58BzzknOmImrp2x55vile0jLAnB77oTLe+PleOnfp3aSv3EyM6XvQuntHp2fddpOiKNmlEDQBlCEYK2WAqyIYk0VIWns1Abmc0BY1QbHlij26lRii1EqzHEtNezsdHtjXxC9EMmdXKTtmZtWmRrqz4zPNNmtKsDA0CLwMRAW0dLfFBgZ2N0YFBnXXhgUCd1YEBQO6yyqpKx2hLQGlBGWyYCOnMKgmp9cwQ5dRMIadZGQIoVMBpFR0dER0e3IPtTzcnh/+aYQigC0wjbEAUxDTFAPHEEAokIzRU5BpH4/fdf/Nbx+46vXzkvLftz3Es7y9+kXwGXfzzS76j84vn8UQVTH96CsttE9OvZdUmPUtXZa/CX4R9UTfnl17B5n/5DWpa6bNZHAYHa6B0/DudTTlJLRwb1HHJhYIcrY4Y+9pPz1OkhrW17h766pl1E8IHSDbt1DrvhvK1j6YxvJxfHesqbdyt4+gj11MGfJnTZILXY+0W7eSsW7ZhqSk3++MvX/qBHyMuvNK25nia8va61vDqs59tHnvmQ4d+J7LB/wZRLjtUpgytuLY/OX+danTR48fdTq/PKlH8L0QBEM6GA0hlTADYHtoMoICwPwaAmPTEIielLw7BmA1gqPM5ugeEhj6rV4fEDtbqw+AF6Y2h8f4MlJK6PKSA4tqc5OLBpUjBnDWsT0MQUkR0Yow9JCWyqCWwe2Iy3RAU2YwyMWYeNNmsMYDlzE4SBIYwCSBtIAaQyYfL/OkhB9QBF2bDFFhoQGNAcQwzTEcSgLXmTS7yxLsQef4jYzTkkSiKR8m9NqRdILBzqFT2s25zcOY/tvPXr3q87LRnwfNvvxmxJ+3LG1re9Hef//Maxny541uwa2PfArC2GMW+pFzy9riLzkQ/ChaIw/eWvmph3tcp1NH3zzOx/DNyX7Kr8bFTp1MH8s6ldxIc+XVzc4+nL+0c9/Sw8d7zjGONx7y+DD+dz8mMdfv5oQea4hGn53icXLl20OUB/Wtv5g80ZH5zg3+y2Pqn1C1rPuoie22zx6+Yf/Np+uHRry7CTZ3ev+uR31yPfp+2Ob3Xqxbkj6clPXp9QufGV94Y8PnX9qwPP7M8LeAr5joYgchCEQjSLyL8WQYBoWjm+ADCkMKQhRoiFmII0JIfWIIKMDkLA6iEEnBECyBshALyJGIUcxIg3IYh4I4KIUyIDQojVI8RgBkHSBQhSPDnFQow0REMECJpAnGLfPt3PFIMNLMNCBiMWUCrIQGwGFERBBBWIIOBKCOmqIALr2kgys3KaotyrZ1GRM5hFJa5QBlQ4Ili5zBGhkv90RGrgFUeEFl9wROrwAbpZlGNteoi+2a7KZnpwtrqpgT5ZHWtkjlbFm5jDVS3M7NumVrHuIfnRtuZry1Os7NelrWzcvtIMG/95SUaAap61bTPweO+EkJhlJW0CNTuvtrOpvi1JtKgOVzY18cdrmhi4Y+4II3P2RrxarU9GP7L8h1j2zNvSZe0fr78+ffWulbO3rnnztZd/2Txj6IKSw+Midlxix58o2tB5xVrNgP7fLgho/8jp6eeQyy3uZm+Vu5qjqrLaBOAocyWDqlJXMlVa6kqmb5W6kpjiMtfjN68VecZ+XVNcliXUllcnU+WVrniqvMoVR5dV1Tajy6pr25cXOZ1tLnsqhbBa6HCEU063x4S8Xq+G7IKzIsU7Lpt1kulKWTjyltcG8eCCI1JP/VITbWaOVje1sYdrmgbxx27G6a3b3qSGfQFfkpuLuYO/nxzZs89PBWFDHjk2JGR8p9/6Br7S9vSj1vlZ57uZ5rQ718cyosfJ8SF5TxyZEgn6CRoG2SQsSrQSyYo3ChSkXZQoGSqRIFdrqSrmWLYkXotEBJ0BsiDTshIBQWIkKEglZraM+yxfFM/HYkEE2EsLEiNQXonzUl6pSseWcbv7ysKFpiItALpa65VUHrpW1AnI5TWKwOkxyqDGbfVid2XMEPcHRXINGoe8uy+yEy8dOdBk1u6S99q8uUg/bmDhMw+FT7nZfcz2eQl9pz8+dswrk1q0Wfzhc2EtFg62kWF6ixWxZJABBpGSVwU42auGelHQQgp49MCtEzSQEkQOuHEtL2slNw8YqVoPPHKZGehAUQBA4M9gUA1vBgKWLiZZ3ggGNeBmINCQOwCqtb63NKPAhQCCGrkoEKhlgQGyXKsC1cChAWpZAZMQAKfYWsC6sfjgZgDtBVgc/ie5DeAcaskFqg3gHKhVAY/s4WAZ8HCgHAg0dEM3R441qIEAHSooQKcKCNDNABkIFBCAUkFyhgAoAHA9EFL3WB+QgkLcBlXuRouRD2BuqNt9d73+y3BNOdbkkSgBQsB4AAUZN5RktUOGUFUDEFDXQCDpKgECuiqAgcoJIORdAEK2FmBACQABTDZJCFrXAB4BgKR6LAnVwcLK4+0NPpmIdwe05GOuD275v+NjQb8P63/rf+t/e7+3n1Gf7aTxdnr7Zxh9jD/ejuBWtPVjSO2EO7fepTcYjDA5SkNBwGCC2lEM2b5AmPDQGDAQU7Sf4qf8zykFqGA0hiPwiAKIRsPRI/zj0E/5XzcO/6/YUcruDKQBYu6MecjTsLE9Gkb1n7ve9aR79KRxD9y9B0bdUbfuCHaDXbtBqivVs+v/pH/9aLA/+IM/+IM/+IM/+IM/+MPfG4T0NT0+P3BQPuLg3YPYf+xt223aPvMEZ0VR3tXlQO94tdnupIfN8yemHOqwYYX8+u+zuF4tj77ee/XlbnmajU92ejN1ctPQz/bFtOx6JvaPlqd578qm8wOmt9mn+jHio0/SITj6TcJZ1W5N+LPpEy859w2nBk18vXv3b8b+2afLucDLbalL+t/OfHPtM/rAuwt/m80+lnqiNqTVzqDFo9O+Otbribw2H6gM+bs7TtZnn3vthcgzni0J/fM+v769+5ozNW2vx7TdvGf35YKxB2gu87WFQW6hX/6Ai59s/xCAD7dvuzwgv5/gDpi/II1hvx895uLuPZtvXG9bU93uxvWPCnddGlvwA8dmLFwQ7PEO6D/w2sefbAJg0yfbL+UP6OsWAhcszGC5HwpGX9lV+NH1G0Od+dfbD/Tu2j1y5NjpWBP26tJohzCl36CALTuKKOrWzs0hTzz+oscVNG+RFqmfHTFuyM497mvX852OATeuegp3DR878gWOts1fEFUjzuw1JGrTrjKMb37ysanfoOdcQvCChTaWm1owesSuQs/VG7vS9x6Yu/5Y/z4Lsp/9WU4Jg1NfGnJogQq89DUz960lf34ujXq7YPSQR9u8mu4dJ84teOqR1sv3iiPXhdNzVi2WFvLgZQ5NeXnooxN/ktL7H7w+9cqX+x6l5lw4f2Hzoy+3yQZSDYUpHTnqQH5MHjAmzAM6mOzjRkIGUjGQBjiOnHpoTnY3EsgeR0uyj9sCURDFIRrgaMQAKgyxkApAPKCNJBcVpQIMptQkUgFGTSIj5gETiDlAh5MUMZCCOJ4cpUgg+8gtSc4JZF84npTWDCo5s4AKJykCcUPOJBqGEWYQg7EKYx3GJoSsEAYohzKClE+g8mhFyKQwqDBmiITk86+mouvLUmOsx9iMkA3CQAiDAaj7KI82hMwKg/rusv6lVFk0RXOAJqfUCdbGkPMmKkhORJB20hGPWYcBDRgaMlBD7hSanrwl+5hITVIwJC2gWYpqByJhVERERHhkFMQAblhNffZs7eXT7p/RoRWxrZL3LbQmbdw8Q44/+slstsU3Xy4MSkn9cXmTVobvl0ak7d4zz5g0fNtMOv7dPfP0LaceWN601Q/75luTrrw5+Vb0gGXPXY64SdLGfLs0LG30oRVNW90kLH/8uLxJ2qivF4ekPPPj8ui0diR6YvMMGL9syfiLETRJe3DvfGNSJ8I8k7xFPy6PbpVOKnSJ0GIOrGjaykmq1n391MqmAd10eX10K+32hXb7XHveXHvefHve4jz7Yrt9PqEQ4sI8+wq7fa3dvsFuX2e3v5VnX5FnX27PW2G3r1Q+y0kq+0x73sw8+9w8+2LCn6fQ7Uvz7EvtdcljuvbPe7vv7jz7ZLu9e569S559kD3vhTz7y/a80fa8XnZ7N7t9hN3+rt1+zm735NnL7Pb9eaTQFXn29/PshXb7bqW4p+z2VLs9TsnhBXveu3n2raRieQsVKbba7afz7EVgx/el77+XlRm3PX/7kx+OpkNb3UJpGWPEieSuF6FN+H53gT6WqONYcvcsofUkbye3yhonInI3ltA+Jm93dAV2DmjBQ2CxndM+lEKraVZlVGlUBhqziCMRosmBDnJHNdB4EjEkwnUsdY9aEllIikAS2UhkanihbrgzNEQaEtEkAoT5dmlcA7O+4U7VkIuuoaDB5AeBAYXQv+ET/28sywDUiFOpWJbRUYiGOvJzAhoScSSiCA0giKGyE84gZfYjmvy6Sx2LwuxLS96qyW/XKj81zWBEQTD9YO6k74pilvxwbXBh4MOeQ2VnNieueTdiz6PX/zj1fInri3/gk9bRsc9OzLwWtO9CGgJH3JWFbdZ/+V6zoZ2/XTA19Mwre75Y84+AEz8MOWKdMuDT0vNLJj/9bee83E+GLWkamKStXnokM7yP9NKCuMELYz9N3jfqen6nD59b1rX7nqyrhaEvzti29S3+GbHnzzxZ2H+O/AVvjzEVxI03HH8n3bkzd4Im54v3eeOAF7qsyXhhbHrrqnW/Bn69dWcx3LTNsfFS/oD+Xk/wgvlZLHNwzOhre3ZvvX6jXXVN2+s3tuwqvFow+nuWSVsw3+r19Mnvf75uGf/k4oD8Ph5vwMIFrTj2x7EFVwt3bbljGb8yum4ZDxTcfQfkX9q+bSN7Y3OLS5p+A6aKzpglc8N5asaYUaP37JauXxvkcA68ekP+rHBkwejneUq9bK5ervrHk735T7deBODyx5/o+w8c5/QGzF9g5ejp40eO+fwz+cbVgU7HoGu+ZbxgKsfaFi4I9bjGP9GH2/3h8cPr3+j97XeDpoxqs3n0jTc2bu5+vEmvCRqwagS9blnl6gLKlfTWp50eyt9xKAyEr9nRsX3/d0bj2uTNzNvLq6ZPVIPV4z56+Ejk95sKrq58bOWyMIOnw+tx3w0bPszw+i+qPqA7gC1Ai4TmCS2aK0tyLFl+m2IWUpFkkQwiC6ypYb31Lb9kuby9sCvLbxhJ0QQzEMcoizg5kdXcd5yRLL+gfvmNIsu0svwGUTxgzCRTDYmouxf22zmHkwU7mtSqGaJI/RCE8SAIBAb9jQvyP00VDIKD/8YF+Z+kegMrP7ONOApAFlIYceSHQnhA0xQPaMrXAyrIcJgBDCR32Nd2fD0fSYFJWkBYmyAVolQqlU5lIQ04/QPvEyFQRvOxp2+8MJe2t6t53pKRX/pMWPzkkscDm7xe3UEXsNvVUs1cqLHYytS3aqP+yLh+IfrogOLD+mPPez6vOrlYs+3s0Y22t898+5Vl8bXPTmqn12y6TE+W3v8TToQfXJOfpz8855mm/ejn2jn6XZ8Jy6nDS/lNxX8OD/nuBGjb9PwhXUB0zSmj08pUm06hIHXgrtqW5riltZ00OaOlAZS9ByygH8kCk9U944Xp2j7hwqtD2sJvHoJ4Tx69uR/7RgH38kzVkPXq3K/UURc0AGguRKm/ylWvH6Ka+TJX8AbbbzOdtwe3/wa2/V5u/42Yt8fbb7O74I3amS871w9xfJXruBBVA0BN1AVH7leOoeucL8+sfaPAvbmfd0+e+E377+rLYjb141aMUr00U/3UenXul9omF7SyrDvfRPtlB826ofysl9nRK+n+H+Fu95S1yVPwhmvWy471T1d/3anyUnQVhNWkrC+dQ9bfU5Z6X+qMtd+dXjIoaNQ/huWO2NhlZmSvS03fk1qHwAOno584W/SxZiH/3bfU06NTR7QIeqJsCtsnydKjci2dHXP+3IUnpQMBn8/8Y2fPVe/ufL/70us/vhIR6jnfR+VUHfZIJ58He+QF0qQvxKVyCtJNLlzWSvt84dI0w/OFS5KNU/YuSdK/uGdZknZq4bIUzZTCZanaFwqXpupfKFySYphauCRZ+1LhskTttMKlicYX9i5KtE78fGGyZdLexakGkouWpNC8uGd5subFwmXJ2imFS1O0LxQuS9M8X7gsXTdp75JUC0lhJWmNJBfttMJlSZoX99SVppmyZ3mqZuqe5SmaaXuWJWun7VmaRApKeu0NUFAAmhcU/Bs+b/wby1pz5XRGeU1SmKvJE0/sn9o8bty+RammiYWvp5vIXSyh9UopG+0tLDn/qGZr59+7254Y9c20JvFTdy2Ls7y0Y1VzC7mLI7Qne3/WN37Pq+j5XdJqlCAZpuxamQgiBEG4WeWQjaFhn4nJtW3m6B+59uhTtqFXe3cxjyvvm6aa6unflJotDgqFC6RBwdIi3DfCO4/v0dwzg3kkE02uecyuH3O21+CwoQe6TYvqtT/j/ZCc30NPaMNvYYmC1TXNqKLSW3nqX29cGK37uuinZdwm764d0jLd+0cdM6zrL1a/oH/npmsy9UGR8DzYeF2cgjedFabx2w6Lc7i9n4IV1P4VaCN39HnP50HH80t+Sv01+8K5aFATVVxDJiGZGLNcd0wM+fu28Jv2d0z4Wfx/b8KvG1o34WFNk6IaZ+5XNUM3OF6e5Vw5unZzf89fymJWjmamz2aHbuA7fq2KuqiuK6sjv55MeKWsTUzebqqRspxfdnCdjxyx6LHo4PblP518q2eLvkfGpHTIvTlF93iyd3bNUzHs4ksjQ/SrFr/Whj+VwBzy7j26uubc5CZrSy4/H7TxSsmL7M5fvTPLDnyrW3T40rZmby1skzXyfJve4q7fPIxnusjs+hHMneNHkf5vBvLvt6j+3KvGqZZr4vyN8r+oe+S/tath/U/fAFrAUPjY38D/N8Pt/8Inp78ZD2D/Hw==");var xm=gi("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");var ym=gi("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");var _m=gi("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");var Fx=/inside[\s_.-]*round/i,Bx=/\binside\b|liquid|beer|fill|drink/i;function Ox(i,e){let t=[],n=[];for(let l of i){if(Fx.test(l.name))continue;let d=new ct;d.setIndex(new st(l.index,1)),d.setAttribute("position",new st(l.position,3)),l.normal&&d.setAttribute("normal",new st(l.normal,3)),(Bx.test(l.name)?n:t).push(d.toNonIndexed())}if(!t.length)return console.warn(`model '${e}': no meshes inside \u2014 keeping procedural glass`),null;let r=t.length===1?t[0]:Qa(t,!1);if(!r)return console.warn(`model '${e}': merge failed \u2014 keeping procedural glass`),null;r.attributes.normal||r.computeVertexNormals();let a=(l=>{if(!l.length)return null;let d=l.length===1?l[0]:Qa(l,!1);return d&&!d.attributes.normal&&d.computeVertexNormals(),d})(n);r.computeBoundingBox();let o=new R;r.boundingBox.getSize(o),o.y<Math.max(o.x,o.z)*.8&&(console.warn(`model '${e}': lying on its side (bbox ${o.x.toFixed(2)}\xD7${o.y.toFixed(2)}\xD7${o.z.toFixed(2)}) \u2014 auto-standing it up; re-export with rotation applied`),r.applyMatrix4(new qe().makeRotationZ(o.x>=o.z?Math.PI/2:0)),o.z>o.x&&r.applyMatrix4(new qe().makeRotationX(-Math.PI/2)),r.computeBoundingBox(),r.boundingBox.getSize(o));let h=new R;r.boundingBox.getCenter(h);let c=r.boundingBox.min.y,u=r.boundingBox.max.y-c||1;if(r.translate(-h.x,-c,-h.z),r.computeBoundingBox(),a){a.translate(-h.x,-c,-h.z),a.computeBoundingBox();let l=Mm(Xu(r,{solid:!0,height:u}).rs),d=Mm(Xu(a,{solid:!0,height:u,from:0}).rs);r.userData.shape={outer:l,inner:d,floor:a.boundingBox.min.y/u},r.userData.innerProfile={rs:l.map(p=>p*.955)}}else r.userData.innerProfile=Xu(r,{height:u});return r.userData.keepForever=!0,r}function Xu(i,{solid:e=!1,height:t,from:n}){let r=i.attributes.position;i.computeBoundingBox();let s=t||i.boundingBox.max.y-i.boundingBox.min.y||1,a=n!==void 0?n:e?i.boundingBox.min.y:0,o=64,h=new Float64Array(o),c=new Float64Array(o).fill(1/0),u=new Float64Array(r.count),l=new Int32Array(r.count);for(let g=0;g<r.count;g++){let m=r.getX(g),x=r.getY(g),v=r.getZ(g),y=Math.hypot(m,v),S=Math.min(o-1,Math.max(0,Math.floor((x-a)/s*o)));u[g]=y,l[g]=S,y>h[S]&&(h[S]=y)}if(!e)for(let g=0;g<r.count;g++){let m=l[g];u[g]>=h[m]*.55&&u[g]<c[m]&&(c[m]=u[g])}let d=e?h:c,p=[];for(let g=0;g<o;g++)Number.isFinite(d[g])&&d[g]>0&&p.push(g);let f=new Array(o).fill(0);if(p.length){for(let g=0;g<=p[0];g++)f[g]=d[p[0]];for(let g=0;g+1<p.length;g++){let m=p[g],x=p[g+1];for(let v=m;v<=x;v++)f[v]=d[m]+(d[x]-d[m])*(v-m)/(x-m)}for(let g=p[p.length-1];g<o;g++)f[g]=d[p[p.length-1]]}return{bins:o,rs:f.map(g=>g/s)}}function Mm(i){for(let e=0;e<12;e++)i=i.map((t,n)=>(i[Math.max(0,n-1)]+2*t+i[Math.min(i.length-1,n+1)])/4);return i}function pc({outer:i,inner:e,floor:t},n,r=!1){let s=(l,d)=>{let p=Math.min(l.length-1.001,Math.max(0,d*l.length)),f=Math.floor(p);return l[f]+(l[f+1]-l[f])*(p-f)},a=[],o=(l,d)=>a.push(new ge(Math.max(5e-4,l*n),d*n));o(0,.01),o(s(i,0)*.9,.004),o(s(i,0)*.965,0),o(s(i,0),.012);let h=r?8:16,c=.975;for(let l=1;l<=h;l++)o(s(i,l/h*c),l/h*c);let u=s(i,c);if(o(u+.0015,.987),o(u-.004,.998),!r){o(u-.011,1),o(u-.016,.992);for(let l=0;l<=6;l++){let d=.97+(t+.03-.97)*(l/6);o(s(e,d),d)}o(s(e,t+.03)*.86,t+.006),o(0,t)}return new Rn(a,r?20:40)}var bm={pint:gm},ju=new Map;function zx(i){if(!ju.has(i)){let e=null;try{bm[i]&&(e=Ox(Wu(bm[i]),i))}catch(t){console.warn(`model '${i}': broken \u2014 keeping procedural glass`,t)}ju.set(i,e)}return ju.get(i)}var Sm=new Map;function fc(i,e){let t=zx(i);if(!t)return null;let n=`${i}@${e.toFixed(3)}`,r=Sm.get(n);if(!r){r=t.clone();let s=t.boundingBox.max.y-t.boundingBox.min.y||1;t.userData.shape?(r=pc(t.userData.shape,e),r.userData.floorY=t.userData.shape.floor*e):r.scale(e/s,e/s,e/s),r.computeBoundingBox(),r.userData={...t.userData,...r.userData,keepForever:!0},Sm.set(n,r)}return r}var Tm={hat:vm,tin:ym,bucket:_m,bag:xm},qu=new Map;function Yu(i){Object.assign(Tm,i)}var kx=Uint16Array.from({length:256},(i,e)=>{let t=e/255;return Math.round((t<=.04045?t/12.92:((t+.055)/1.055)**2.4)*65535)});function Hx(i,e=null){let t={};for(let n of i){let r=new ct;if(e){let o=e[n.name];if(o.attributes.position.count!==n.color.length/3)throw new Error(`${n.name}: colours of another model`);r.setIndex(o.index),r.userData.least=o.userData.least;for(let[h,c]of Object.entries(o.attributes))r.setAttribute(h,c)}else r.setIndex(new st(n.index,1)),r.userData.least=n.least,r.setAttribute("position",new st(n.position,3)),n.normal&&r.setAttribute("normal",new st(n.normal,3)),n.uv&&r.setAttribute("uv",new st(n.uv,2,!0));let s=n.color?n.color.length/3:0,a=new Uint16Array(s*4).fill(65535);for(let o=0;o<s;o++)for(let h=0;h<3;h++)a[o*4+h]=kx[n.color[o*3+h]];s&&r.setAttribute("color",new st(a,4,!0)),r.computeBoundingBox(),r.computeBoundingSphere(),r.userData.keepForever=!0,t[n.name]=r}return t}function is(i){if(!qu.has(i)){let e=null;try{let[t,n]=i.split("/");e=Hx(Wu(Tm[i]),n&&is(t))}catch(t){console.warn(`model '${i}': broken`,t)}qu.set(i,e)}return qu.get(i)}var Zu={};So(Zu,{AdditiveBlending:()=>Pn,BackSide:()=>Yt,BoxGeometry:()=>qi,BufferGeometry:()=>ct,CircleGeometry:()=>Er,Color:()=>He,CylinderGeometry:()=>zn,DoubleSide:()=>Ft,Float32BufferAttribute:()=>Ge,Group:()=>qt,Mesh:()=>et,MeshBasicMaterial:()=>Ht,MeshStandardMaterial:()=>Cn,PlaneGeometry:()=>Nt,RepeatWrapping:()=>Mi,SRGBColorSpace:()=>Lt,SphereGeometry:()=>Rr,TextureLoader:()=>Va,Vector3:()=>R});var Em={three:Zu,lib:zu,models:Ju,ui:Fu};var io=(()=>{try{return window.parent!==window&&window.parent.__stageFiles||null}catch(i){return null}})(),Gx=io?io.from:(document.currentScript&&document.currentScript.src||"").replace(/[^/]*$/,""),gc=[5,15,30,60],Vx=3e4,Wx=4,Ir=new Map,mc=new Map,wm=new Map,vc=new Map,Am=new Set;window.__stageScene=(i,e,t)=>{hc[i]===e?Ir.set(i,t):vc.set(i,(vc.get(i)||0)+1)};var Ku=i=>!Ir.has(i)&&vc.get(i)>=Wx;function Rm(i){if(Ir.has(i))return Promise.resolve(!0);if(mc.has(i))return mc.get(i);let e=new Promise(t=>{let n=document.createElement("script"),r=wm.get(i)||0,s=`${i.startsWith("vessel-")?i:`scene-${i}`}.js`,a=io&&io.kept[s],o=0;Am.has(a)&&(a=null);let h=()=>{clearTimeout(o),mc.delete(i),n.remove(),Ir.has(i)||(wm.set(i,r+1),a&&Am.add(a)),t(Ir.has(i))};n.onload=n.onerror=h,o=setTimeout(h,Vx),n.src=a||`${Gx}${s}?v=${hc[i]}${r?`&try=${r}`:""}`,document.head.append(n)});return mc.set(i,e),e}function Cm(i,e=[]){let t=new Map(e),n=c=>t.has(c)||Object.prototype.hasOwnProperty.call(i,c);function r(c){if(t.has(c))return t.get(c);if(!n(c)||!i[c].every(l=>Ir.has(l)))return null;let u=null;try{for(let l of i[c])u=Ir.get(l)(Em),Yu(u.models)}catch(l){return console.warn(`'${c}': broken`,l),null}return t.set(c,u),u}function s(c){return!n(c)||t.has(c)?Promise.resolve(r(c)):Promise.all(i[c].map(Rm)).then(()=>r(c))}let a=0,o=null;function h(c,u,l){let d=++a;o=null;let p=r(c);if(p){u(p);return}if(!n(c))return;i[c].some(Ku)&&i[c].forEach(x=>vc.delete(x));let f=0,g=0,m=()=>{clearTimeout(g),o=null,s(c).then(x=>{if(d===a){if(x){u(x);return}!f&&l&&l(),!i[c].some(Ku)&&(g=setTimeout(()=>{d===a&&m()},gc[Math.min(f++,gc.length-1)]*1e3),o=m)}})};m()}return addEventListener("online",()=>{o&&o()}),{knows:n,now:r,load:s,want:h}}var ro=Cm(sm,[[Qs.key,Qs]]),so=Cm(Hu,to.filter(i=>!Hu[i.key]).map(i=>[i.key,i]));function Pm(i=2e4,e=1e3){if(!io&&(!/^http/.test(location.protocol)||!/\/assets\/stage\/[^/]*$/.test(location.pathname)))return;let t=Object.keys(hc),n=()=>{let r=t.find(s=>!Ir.has(s)&&!Ku(s));r&&Rm(r).then(s=>{s||t.push(t.splice(t.indexOf(r),1)[0]),setTimeout(n,s?e:gc[gc.length-1]*1e3)})};setTimeout(n,i)}var na="#efe2c4",Im="#b33a2c";function Lm(i,e,t){let n=e/2,r=t/2;i.fillStyle="#1f5a6e",i.fillRect(0,0,e,t),i.fillStyle="#17475a";for(let a=0;a<28;a+=2)i.beginPath(),i.moveTo(n,r),i.arc(n,r,e,a/28*6.2832,(a+1)/28*6.2832),i.fill();i.save(),i.translate(n,r),i.scale(e/t*(.69/(Math.PI*.88))*t,t),i.fillStyle=na,i.beginPath(),i.ellipse(0,0,.62,.31,0,0,7),i.fill(),((a,o)=>{i.fillStyle=a,i.beginPath(),i.moveTo(-.44*o,.01),i.bezierCurveTo(-.3,-.24*o,.06,-.2*o,.27,-.03*o),i.lineTo(.46*o,-.17*o),i.quadraticCurveTo(.38,0,.46*o,.17*o),i.lineTo(.27,.03*o),i.bezierCurveTo(.06,.2*o,-.3,.24*o,-.44*o,.01),i.fill()})("#23566f",1),i.fillStyle="#7fb0bd",i.beginPath(),i.moveTo(-.4,.035),i.bezierCurveTo(-.24,.17,.06,.15,.25,.01),i.quadraticCurveTo(-.06,.07,-.4,.035),i.fill(),i.strokeStyle=na,i.lineWidth=.018,i.beginPath(),i.arc(-.36,0,.14,-.75,.75),i.stroke(),i.fillStyle=na,i.beginPath(),i.arc(-.31,-.035,.026,0,7),i.fill(),i.restore();for(let[a,o,h]of[[0,.1,na],[.1,.135,Im],[.865,.9,Im],[.9,1,na]])i.fillStyle=h,i.fillRect(0,a*t,e,(o-a)*t+1)}function Dm(i,e,t){i.fillStyle=na,i.fillRect(0,0,e,t),i.strokeStyle="#2f6b46",i.lineWidth=t*.03,i.strokeRect(t*.05,t*.05,e-t*.1,t*.9);for(let[n,r,s,a]of[[.42,.42,-.25,"#4f8a3c"],[.56,.62,-.1,"#3c7434"]]){i.save(),i.translate(e*n,t*r),i.rotate(s),i.fillStyle=a,i.beginPath(),i.ellipse(0,0,e*.27,t*.135,0,0,7),i.fill(),i.fillStyle="rgba(225,240,170,0.75)";for(let o=0;o<9;o++)i.beginPath(),i.arc(e*(-.2+o*.05),t*(o%2?-.045:.04),t*.014,0,7),i.fill();i.restore()}i.strokeStyle="#5c8f4a",i.lineWidth=t*.014;for(let n=-4;n<=4;n++)i.beginPath(),i.moveTo(e*.83,t*.8),i.lineTo(e*(.83+n*.022),t*(.3+Math.abs(n)*.035)),i.stroke()}var Um=[[0,0],[1,0],[.5,1],[2,0],[1.5,1],[1,2]],Xx=[[0,0],[1,0],[.5,1],[2,0],[1.5,1],[2.5,1]],jx={wide:6,narrow:3};function Nm(i,e){return e==="wide"?i<.9?"narrow":"wide":e==="narrow"?i>1?"wide":"narrow":i<.95?"narrow":"wide"}function Fm(i,e,t){let n=e.k,r=i==="wide",s=Math.min((r?.78:.58)*n/t.H,(r?.29:.215)*n/t.R),a=t.R*s,o=a*2+.03*n,[h,c]=e.aside||[0,0],u=Math.max((r?1.55:1.34)*n,e.R*(t.under||1)+a+.1*n)+(r?h*n:0),l=t.H*s*t.stack,d=jx[i],p=!t.stack,f=(p?-.78:-.55)*n+c*n,g=a*1.9;return{cls:i,scale:s,r:a,step:o,x0:u,perSide:d,capacity:d*2,halfWidth:u+o*(r?p?2.5:2:1)+a,z:f,flat:p,spot(m){let x=m%2?1:-1,[v,y]=(p?Xx:Um)[Math.min(m>>1,d-1)%Um.length];return{x:x*(u+v*o),y:-.02+y*l,z:this.z+(p?y*g:-y*.02*n),lane:f+g+a*2.1,near:o*.7,side:x,row:y,turn:Math.sin(m*2.4)*.22}}}}var qx=(i,e,t)=>{let n=Math.min(1,Math.max(0,(t-i)/(e-i)));return n*n*(3-2*n)};function Yx(i,e,t){let n=i.r0+(i.r1-i.r0)*e**.9;return i.height*(.09+.91*e**1.4)*Math.max(0,1-Math.pow(t/n,2.1))**.85}function Bm(i,e,t,n){let r=[],s=i.yaw||0,a=Math.cos(s),o=Math.sin(s);for(let h=0;h<i.height;h+=t*1.3)for(let c=0;c<i.r1*Math.max(1,i.sx||1)+.02;c+=e*1.74){let u=c<.05?1:Math.floor(Math.PI*2*c/(e*1.95)),l=n()*Math.PI*2;for(let d=0;d<u;d++){let p=l+d/u*Math.PI*2+(n()-.5)*.2,f=Math.max(0,c+(n()-.5)*.07),g=i.floor+h,m=Math.cos(p)*f,x=Math.sin(p)*f;if(i.taken?i.taken(m,g,x,e):f>i.open-e&&g<i.brim(f,p)+.1)continue;let v=i.sx?Math.hypot(m/i.sx,x/i.sz):f,y=.004;for(;y<=1&&h>Yx(i,y,v);)y+=.008;y>1||r.push({x:m*a+x*o,y:g,z:x*a-m*o,dir:p-s,d:f,lean:.2+.4*qx(0,.8,f),rank:y+n()*.012})}}return r.sort((h,c)=>h.rank-c.rank)}var Ye=(i,e,t)=>{let n=Math.min(1,Math.max(0,(t-i)/(e-i)));return n*n*(3-2*n)},Et=(i,e,t)=>i+(e-i)*t;var Jx=1.95,Zx={x:1.74,z:.42,scale:.98},xc={x:-.2,y:1.06};function $u({k:i,bag:e,spot:t},n,r,s){e.position.set(t.side*n.x*i,-.01,n.z*i),e.scale.set((n.scale*r+.05*s)*i,n.scale*r*i,(n.scale*r+.05*s)*i)}function Qu({k:i,spot:e,copy:t},n,r){t.put(Et(e.side*n.x*i,e.x,r),Et(-.01,e.y,r)+Math.sin(r*Math.PI)*.45*i,Et(n.z*i,e.z,r),Et(n.scale*i,e.scale,r),e.turn*r)}function ed(i){let{k:e,rim:t,live:n,bag:r,money:s,stream:a,spot:o}=i,h=t?{x:t[0]+.62,z:.42,scale:.84}:Zx,c=o.side;return{update(l){i.glow(Ye(0,.2,l)*(1-Ye(.4,.9,l)));let d=Ye(.4,t?.8:.9,l)*(1-Ye(t?2:1.9,t?2.45:2.4,l)),p=Ye(.55,t?1:1.1,l)*(1-Ye(t?1.72:1.8,t?2.2:2.3,l)),f=c>0?Math.PI*Ye(.4,.85,l)*(1-Ye(1.95,2.45,l)):0,g=t?(1.5+.3*Ye(1,1.6,l))*p:Jx*p;if(n.rotation.set(0,f,-c*g,"ZYX"),t){let m=t[0]*Math.cos(g)+t[1]*Math.sin(g),x=t[1]*Math.cos(g)-t[0]*Math.sin(g);n.position.set(c*Et(0,h.x+xc.x-m,p)*d*e,Et(1,xc.y-x,p)*d*e,h.z*p*d*e)}else n.position.set(c*(.12*d-.5*p)*e,(1.02*d+.62*p)*e,.24*p*e);if(r.visible=l>.4&&l<2.25,$u(i,h,Ye(.4,.62,l),Ye(.9,1.7,l)),s.level(1-Ye(.82,1.62,l)),l>.84&&l<1.88){a.show(46);for(let x=0;x<46;x++){let v=(x/46+l*1.7)%1,y=l-v/1.7,S=y>.8&&y<1.62,w=(x*37%11-5)*.019,I=(x*53%13-6)*.02;if(t){let N=Math.min(1,v/.6),F=Math.max(0,v-.6)/.4,L=(.2+x*29%17/13)*t[0]*(1-N*N);a.at(x,c*(h.x+xc.x+.07+L*Math.tan(g-Math.PI/2)+.12*F+w*.7)*e,S?(xc.y+.03+L-.5*F*F+w)*e:-99,(h.z+I*Et(4,1.4,v))*e);continue}a.at(x,c*(Et(.66,h.x,Math.pow(v,.8))+w)*e,S?(Et(1.98,.55,v*v)+w)*e:-99,(Et(.32,h.z,v)+I)*e)}}else a.show(0);return l>=2.25&&Qu(i,h,Ye(2.25,2.6,l)),{arrived:l>=2.45,done:l>=2.6}},cancel:()=>{n.position.set(0,0,0),n.rotation.set(0,0,0),r.visible=!1,a.show(0),i.glow(0),s.level(0)}}}function td(i){let{k:e,live:t,next:n,lid:r,money:s,spot:a,copy:o}=i,h=r?r.position.y:0,c=()=>{t.position.set(0,0,0),t.rotation.set(0,0,0),t.scale.setScalar(1),t.visible=!0,n.visible=!1,n.position.set(0,0,0),r&&(r.visible=!1,r.position.y=h),i.glow(0),s.level(0)},u=!1;return{update(l){if(i.glow(.9*Ye(0,.2,l)*(1-Ye(.4,.9,l))),l>=1.95)return u||(u=!0,c(),o.put(a.x,a.y,a.z,a.scale,a.turn)),{arrived:!0,done:!0};r&&(r.visible=l>.28,r.position.y=h+.9*e*(1-Ye(.28,.65,l))+.02*e*Math.sin(Math.PI*Ye(.65,.78,l)));let d=Ye(.85,1.7,l);t.position.set(a.x*d,a.y*d+Math.sin(d*Math.PI)*.32*e,a.z*d+Math.sin(d*Math.PI)*.5*e),t.scale.setScalar(Et(1,a.scale,d)),t.rotation.y=a.turn*d,l>=1.7&&(t.visible=!1,o.put(a.x,a.y,a.z,a.scale,a.turn)),n.visible=l>1;let p=Math.min(1,Math.max(0,(l-1)/.72));return n.position.y=3.4*e*(1-p*p)+.05*e*Math.sin(Math.PI*Ye(1.72,1.94,l)),{arrived:!1,done:l>=1.7}},cancel:c}}var Kx=.7,Om=.24;function nd(i){let{k:e,live:t,next:n,money:r,spot:s,copy:a,hinge:o,press:h}=i,c=()=>{t.position.set(0,0,0),t.rotation.set(0,0,0),t.scale.setScalar(1),t.visible=!0,n.visible=!1,n.position.set(0,0,0),o(0),h(1),i.glow(0),r.level(0)},u=!1;return{update(l){if(u)return{arrived:!0,done:!0};if(i.glow(.9*Ye(0,.2,l)*(1-Ye(.35,.7,l))),l>=2.15)return u=!0,c(),a.put(s.x,s.y,s.z,s.scale,s.turn),{arrived:!0,done:!0};let d=Math.min(1,Math.max(0,(l-.35)/.5)),p=o(d**2.2-.045*Math.sin(Math.PI*Ye(.85,1.02,l)));h(d<1?Et(Om,1,Math.min(1,p/Kx)):Om);let f=Ye(1.1,1.92,l);t.position.set(s.x*f,s.y*f+Math.sin(f*Math.PI)*.32*e,s.z*f+Math.sin(f*Math.PI)*.5*e),t.scale.setScalar(Et(1,s.scale,f)),t.rotation.y=s.turn*f,l>=1.92&&(t.visible=!1,a.put(s.x,s.y,s.z,s.scale,s.turn)),n.visible=l>1.2;let g=Math.min(1,Math.max(0,(l-1.2)/.72));return n.position.y=3.4*e*(1-g*g)+.05*e*Math.sin(Math.PI*Ye(1.92,2.14,l)),{arrived:!1,done:l>=1.92}},cancel:c}}var id={x:1.76,z:.46,scale:.54},zm={x:1.58,y:.68},km={left:.42,right:.29};function rd(i){let{k:e,chute:t,live:n,bag:r,money:s,stream:a,spot:o}=i,h=o.side,[c,u]=h<0?t.left:t.right;return{update(d){i.glow(Ye(0,.2,d)*(1-Ye(.4,.9,d)));let p=Ye(.36,.74,d)*(1-Ye(2.06,2.45,d)),f=Ye(.6,.9,d)*(1-Ye(1.85,2.12,d)),g=Ye(.62,1,d)*(1-Ye(1.72,2.12,d)),m=((h<0?km.left:km.right)+.04*Ye(1,1.5,d))*g,x=Math.cos(m),v=Math.sin(m);n.rotation.set(0,-t.yaw*f,-h*m,"ZYX");let y=Et(0,zm.x-(c*x+u*v),g)*p,S=(Et(.91,zm.y-(u*x-c*v),g)+.15*Math.sin(Math.PI*g*g))*p,w=id.z*f*p;if(n.position.set(h*y*e,S*e,w*e),$u(i,id,Ye(.5,.72,d),Ye(.95,1.6,d)),r.visible=d>.5&&d<2.25,s.level(1-Ye(.82,1.55,d)),d>.84&&d<1.95){a.show(46);for(let N=0;N<46;N++){let F=(N/46+d*1.7)%1,L=d-F/1.7,H=L>.8&&L<1.45,$=(N*53%13/6-1)*.07,W=Math.min(1,F/.55),ne=Math.max(0,F-.55)/.45,j=Et(c*(.15+N*29%17/28),c+.05,W*W),re=Et(u-.06+.1*(N*37%11/10),u+.09,Ye(.55,1,W));a.at(N,h*(y+j*x+re*v+.1*ne)*e,H?(S+re*x-j*v-.62*ne*ne)*e:-99,(w+$)*e)}}else a.show(0);return d>=2.25&&Qu(i,id,Ye(2.25,2.6,d)),{arrived:d>=2.45,done:d>=2.6}},cancel:()=>{n.position.set(0,0,0),n.rotation.set(0,0,0),r.visible=!1,a.show(0),i.glow(0),s.level(0)}}}function yc(i,e,t,n){let r=i.side,s=Et(t.x,i.x,n),a=i.lane,o=Math.abs(i.x-s),h=Math.abs(i.x-t.x)||1,c=Ye(0,.4,n),u=1-Ye(0,Math.min(h*.5,i.near),o),l=Et(Et(t.z,a,c),i.z,u);return t.clear&&Math.abs(l)<t.clear&&(s=r*Math.max(Math.abs(s),Math.sqrt(t.clear**2-l**2))),{x:s,z:l,scale:Et(t.scale,i.scale,Ye(0,.82,n)),lean:r*Math.sin(Math.PI*n)}}function sd(i){let{k:e,live:t,next:n,money:r,spot:s,copy:a}=i,o=s.side,h=()=>{t.position.set(0,0,0),t.rotation.set(0,0,0),t.scale.setScalar(1),t.visible=!0,n.visible=!1,n.position.set(0,0,0),n.rotation.set(0,0,0),i.glow(0),i.shade.spot(1),i.shade.under(0,0,0,1,0),i.shade.under(1,0,0,1,0),r.level(0)},c=!1;return{update(u){if(c)return{arrived:!0,done:!0};if(i.glow(.9*Ye(0,.2,u)*(1-Ye(.4,.8,u))),u>=1.75)return c=!0,h(),a.put(s.x,s.y,s.z,s.scale,s.turn),{arrived:!0,done:!0};let l=Math.min(1,Math.max(0,(u-.5)/.95)),d=l<.25?l*l*2.2857:1-(1-l)**2*1.5238,p=yc(s,e,{x:0,z:0,scale:1},d);t.position.set(p.x,s.y*d,p.z),t.scale.setScalar(p.scale),t.rotation.set(0,s.turn*d,-.05*p.lean*(1-d)),l>=1&&(t.visible=!1,a.put(s.x,s.y,s.z,s.scale,s.turn));let f=Math.min(1,Math.max(0,(u-.72)/.98)),g=1-(1-f)**3;n.visible=u>.72,n.position.set(-o*4.9*e*(1-g),0,.55*e*(1-Ye(.72,1,g)));let m=Ye(.32,.5,u),x=Ye(1.52,1.74,u);return i.shade.under(0,p.x,p.z,p.scale,l<1?m*Et(1,.75,d):0),i.shade.under(1,n.position.x,n.position.z,1,n.visible?1-x:0),i.shade.spot(Math.max(1-m,x)),n.rotation.z=-o*.04*Math.sin(Math.PI*f)*(1-f),{arrived:!1,done:l>=1}},cancel:h}}function Hm(i){let e=i.spot;return{update(t){let n=Ye(1,1.4,t);return t>=1&&(i.money.level(0),i.copy.put(e.x,e.y,e.z,e.scale*n,e.turn)),{arrived:t>=1.4,done:t>=1.4}},cancel(){i.money.level(0)}}}var Gm=[{key:"lager",body:{thin:15310874,thick:13926404,edge:16762949,edgeK:.34,low:.75},foam:{color:16775920,shade:13218437,h:.105,pore:1},settle:{col:15778406,amount:.55,t:1.6,fall:-1},bubbles:{n:150,speed:[.13,.3],size:[.01,.022],alpha:.75},jet:15775802,shine:6963718},{key:"stout",body:{thin:1836291,thick:393730,edge:9053192,edgeK:.75,low:.5},foam:{color:15983299,shade:10122056,h:.15,pore:.35},settle:{col:10910292,amount:.92,t:5,fall:1},bubbles:{n:0},jet:5909524}],Vm="lager";function ao(i){return Gm.find(e=>e.key===i)||Gm[0]}var _c=6,ad=9,ia=_c+ad,$x=.17,od=.004,rs=.16;function Wm(i,e,t){let n=i.levelFromPct(t),r=Math.max(.01,i.rIn(n)-od),s=Math.min(i.topY*e.foam.h,(n-i.fillBottom)*.55),a=n-s,o=r*$x*Math.min(1,s/(i.topY*.06)),h=[];for(let c=0;c<_c;c++){let u=a+s*(c/(_c-1))*.97;h.push([Math.max(.01,i.rIn(u)-od)+.0015,u,1,0])}for(let c=0;c<ad;c++){let u=c/(ad-1)*Math.PI/2,l=Math.cos(u)**.8,d=Math.sin(u)**.8,p=Math.hypot(l*o,d*r)||1;h.push([Math.max(5e-4,r*l),n+o*d,l*o/p,d*r/p])}return{beerY:a,top:n,rings:h}}var Xm=`
  float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
  float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
  }`,jm=`
  mat4 mv = modelViewMatrix;
  #ifdef USE_INSTANCING
  mv = mv * instanceMatrix;
  #endif`;function qm(i,e){let t=e.body,n=e.settle,r=s=>({value:new He(s)});return{uCut:{value:99},uFoot:{value:i.fillBottom},uH:{value:i.topY},uThin:r(t.thin),uThick:r(t.thick),uEdge:r(t.edge),uEdgeK:{value:t.edgeK},uLow:{value:t.low},uCloud:{value:0},uCloudCol:r(n.col),uCloudK:{value:n.amount},uFall:{value:n.fall},uTime:{value:0}}}function Ym(i){return new Ct({uniforms:i,vertexShader:`varying vec3 vP; varying vec3 vN; varying vec3 vE;
      void main() { ${jm}
        vP = position; vN = normalize(mat3(mv) * normal);
        vec4 e = mv * vec4(position, 1.0); vE = -e.xyz; gl_Position = projectionMatrix * e; }`,fragmentShader:`varying vec3 vP; varying vec3 vN; varying vec3 vE;
      uniform float uCut, uFoot, uH, uEdgeK, uLow, uCloud, uCloudK, uFall, uTime;
      uniform vec3 uThin, uThick, uEdge, uCloudCol;
      ${Xm}
      void main() {
        if (vP.y > uCut) discard;
        vec3 n = normalize(vN);
        float face = abs(dot(n, normalize(vE)));                 // 1 in the middle, 0 at the sides
        float up = clamp((vP.y - uFoot) / uH, 0.0, 1.0);
        vec3 c = mix(uThin, uThick, smoothstep(0.15, 1.0, face));
        c *= 1.0 + 0.30 * n.x;                                   // the lamp stands on the right
        c *= 1.0 + uLow * pow(1.0 - smoothstep(0.0, 0.42, up), 1.6);     // light gathers in the thick foot
        float rim = pow(1.0 - face, 3.2) * smoothstep(0.0, 0.10, up);
        c += uEdge * uEdgeK * rim * (0.7 + 0.5 * smoothstep(-0.2, 0.9, n.x));
        c *= 1.0 - 0.45 * smoothstep(0.90, 1.0, 1.0 - face);     // a dark hem closes the shape
        // fine bubbles after a pour: they clear from the bottom up
        float height = clamp((vP.y - uFoot) / max(0.02, uCut - uFoot), 0.0, 1.0);
        float a = atan(vP.x, vP.z);
        float flow = uTime * 0.55 * uFall;
        float veil = noise(vec2(a * 5.0, vP.y * 10.0 + flow * 4.0)) * 0.55 + noise(vec2(a * 12.0 + 3.0, vP.y * 19.0 + flow * 8.5)) * 0.45;
        float mask = smoothstep(1.0 - uCloud * 1.25, 1.25 - uCloud * 1.25 + 0.05, height + (veil - 0.5) * 0.30);
        mask *= smoothstep(0.0, 0.12, uCloud);
        c = mix(c, uCloudCol * (0.35 + 0.95 * veil) * (0.55 + 0.45 * face), mask * uCloudK);
        gl_FragColor = vec4(c, 1.0);
        #include <tonemapping_fragment>
        #include <colorspace_fragment>
      }`})}function Jm(i,e){return new Ct({uniforms:i,vertexShader:`varying vec3 vP; varying vec3 vN;
      ${e?`uniform vec4 uRing[${ia}];`:""}
      void main() { ${jm}
        ${e?`vec4 g = uRing[int(position.y + 0.5)];
        vec3 p = vec3(position.x * g.x, g.y, position.z * g.x), nn = vec3(position.x * g.z, g.w, position.z * g.z);`:"vec3 p = position, nn = normal;"}
        vP = p; vN = normalize(mat3(mv) * nn);
        gl_Position = projectionMatrix * mv * vec4(p, 1.0); }`,fragmentShader:`varying vec3 vP; varying vec3 vN;
      uniform vec3 uCol, uShade; uniform float uPore, uLow, uTop;
      ${Xm}
      void main() {
        vec3 n = normalize(vN);
        float light = dot(n, normalize(vec3(0.45, 0.75, 0.55))) * 0.5 + 0.5;
        // cream lies in the light on top and gathers colour towards the beer
        float deep = clamp((uTop - vP.y) / max(0.01, uTop - uLow), 0.0, 1.0);
        float a = atan(vP.x, vP.z);
        vec2 q = n.y > 0.75 ? vP.xz * 60.0 : vec2(a * 22.0, vP.y * 60.0);
        float grain = noise(q) * 0.6 + noise(q * 2.3) * 0.4 - 0.5;
        float k = smoothstep(0.10, 0.98, light) - 0.26 * deep - 0.42 * smoothstep(0.72, 1.0, deep + grain * 0.10);
        vec3 c = mix(uShade, uCol, clamp(k + grain * 0.34 * uPore, 0.0, 1.0));
        gl_FragColor = vec4(c, 1.0);
        #include <tonemapping_fragment>
        #include <colorspace_fragment>
      }`})}var Zm=i=>({uCol:{value:new He(i.foam.color)},uShade:{value:new He(i.foam.shade)},uPore:{value:i.foam.pore},uLow:{value:0},uTop:{value:1}});function Km(i,e,t,n){let r=i.fillBottom,s=[new ge(.001,r)];for(let a=0;a<=n;a++){let o=r+(e-r)*(a/n);s.push(new ge(Math.max(.005,i.rIn(o)-od),o))}return new Rn(s,t)}function $m(i,e){let{beerY:t,top:n,rings:r}=Wm(i,e,100),s=Zm(e);s.uLow.value=t,s.uTop.value=n;let a=new Rn(r.filter((o,h)=>h%3===0||h===ia-1).map(([o,h])=>new ge(o,h)),20);return{H:r[ia-1][1],parts:[{geo:Km(i,t+.01,20,5),mat:Ym(qm(i,e))},{geo:a,mat:Jm(s,!1)}]}}function Qx(i,e,t){let n=In(77);i.clearRect(0,0,e,t);for(let r=0;r<210;r++){let s=n()<.16,a=s?5+n()*5:1.4+n()*2.8,o=n()*e,h=n()*t;for(let c of[-e,0,e])for(let u of[-t,0,t]){let l=o+c,d=h+u;if(l<-20||l>e+20||d<-30||d>t+30)continue;let p=i.createRadialGradient(l,d-a*.4,a*.1,l,d,a);p.addColorStop(0,"rgba(40,24,10,0.20)"),p.addColorStop(.6,"rgba(190,170,140,0.14)"),p.addColorStop(.92,"rgba(255,246,230,0.55)"),p.addColorStop(1,"rgba(255,246,230,0)"),i.fillStyle=p,i.beginPath(),i.ellipse(l,d,a*.86,a*(s?1.25:1.05),0,0,7),i.fill(),i.fillStyle="rgba(255,255,255,0.95)",i.beginPath(),i.arc(l+a*.28,d-a*.42,Math.max(.6,a*.2),0,7),i.fill()}}}function Qm(i,e,{reduced:t=!1,glassGeo:n=null}={}){let r=new qt,s=(F,L)=>(F.renderOrder=L,F.frustumCulled=!1,r.add(F),F),a=qm(i,e),o=s(new et(Km(i,i.fillTop,48,18),Ym(a)),2),h=Zm(e);h.uRing={value:Array.from({length:ia},()=>new bt)};let c=56,u=[],l=[];for(let F=0;F<ia;F++)for(let L=0;L<=c;L++){let H=L/c*Math.PI*2;u.push(Math.sin(H),F,Math.cos(H))}for(let F=0;F+1<ia;F++)for(let L=0;L<c;L++){let H=F*(c+1)+L,$=H+c+1;l.push(H,H+1,$,H+1,$+1,$)}let d=new ct;d.setAttribute("position",new Ge(u,3)),d.setIndex(l);let p=s(new et(d,Jm(h,!0)),3);if(n){let F=nn(512,512,Qx);F.wrapS=F.wrapT=Mi,s(new et(n,new Ct({transparent:!0,depthWrite:!1,uniforms:{map:{value:F},uCut:a.uCut,uFoot:a.uFoot,uSpan:{value:i.topY}},vertexShader:`varying vec3 vP; varying float vOut; varying float vFace;
        void main() {
          vP = position; vOut = dot(normal.xz, position.xz);
          vec4 e = modelViewMatrix * vec4(position, 1.0);
          vFace = dot(normalize(normalMatrix * normal), normalize(-e.xyz));
          gl_Position = projectionMatrix * e; }`,fragmentShader:`varying vec3 vP; varying float vOut; varying float vFace; uniform sampler2D map; uniform float uCut, uFoot, uSpan;
        void main() {
          if (vOut <= 0.0 || vP.y > uCut) discard;
          vec4 t = texture2D(map, vec2(atan(vP.x, vP.z) * 0.4775, vP.y / uSpan * 1.45));
          float a = t.a * smoothstep(0.02, 0.30, vFace) * smoothstep(uCut, uCut - 0.06, vP.y) * smoothstep(uFoot, uFoot + 0.05, vP.y);
          gl_FragColor = vec4(t.rgb, a * 0.62);
        }`})),7).material.map=F}let f={uA:{value:0},uB:{value:0},uFade:{value:i.topY+1*i.k},uCol:{value:new He(e.jet)},uTime:a.uTime},g=s(new et(new zn(1,1,1,12,14,!0),new Ct({uniforms:f,transparent:!0,depthWrite:!1,vertexShader:`uniform float uA, uB, uTime; varying float vY; varying vec3 vN;
      void main() {
        float v = position.y + 0.5; vY = mix(uA, uB, v);
        float r = ${(.045*i.k).toFixed(4)} * (0.72 + 0.45 * v) * (1.0 + 0.10 * sin(vY * 24.0 / ${i.k.toFixed(3)} + uTime * 30.0));
        vN = normalize(normalMatrix * vec3(position.x, 0.0, position.z));
        gl_Position = projectionMatrix * modelViewMatrix * vec4(position.x * r, vY, position.z * r, 1.0); }`,fragmentShader:`uniform vec3 uCol; uniform float uFade; varying float vY; varying vec3 vN;
      void main() {
        vec3 c = uCol * (0.55 + 0.6 * vN.z) + vec3(0.8) * pow(max(0.0, dot(normalize(vN), normalize(vec3(0.5, 0.0, 0.86)))), 24.0);
        gl_FragColor = vec4(c, 0.92 * (1.0 - smoothstep(uFade - ${(.75*i.k).toFixed(3)}, uFade, vY)));
        #include <tonemapping_fragment>
        #include <colorspace_fragment>
      }`})),3);g.visible=!1;let m=null;if(!t&&e.bubbles.n>0){let F=e.bubbles.n,L=In(700+F),H={aSeed:[],aRad:[],aTheta:[],aSize:[]},[$,W]=e.bubbles.size,ne=9,j=Math.floor(F/2/ne);for(let he=0;he<F;he++){let se=he<ne*j?he%ne:-1;H.aSeed.push(se<0?L():se*.37%1),H.aRad.push(se<0?Math.sqrt(L()):.55+.42*(se*.618%1)),H.aTheta.push(se<0?L()*Math.PI*2:se/ne*Math.PI*2+.4),H.aSize.push(se<0?$+L()*(W-$):$*1.15)}let re=Array.from({length:F},(he,se)=>se<ne*j?Math.floor(se/ne)/j:L()),Y=new ct;Y.setAttribute("position",new st(new Float32Array(F*3),3));for(let he of Object.keys(H))Y.setAttribute(he,new Ge(H[he],1));Y.setAttribute("aPhase",new Ge(re,1)),m=new Ct({transparent:!0,depthWrite:!1,blending:Pn,uniforms:{uTime:a.uTime,uCut:a.uCut,uExcite:a.uCloud,uScale:{value:600},uCone:{value:new bt(i.liquidCone.y0,i.liquidCone.y1,i.liquidCone.r0,i.liquidCone.r1)},uSpeed:{value:new ge(...e.bubbles.speed)},uAlpha:{value:e.bubbles.alpha}},vertexShader:`
        attribute float aSeed, aRad, aTheta, aSize, aPhase;
        uniform float uTime, uScale, uCut, uExcite, uAlpha; uniform vec4 uCone; uniform vec2 uSpeed;
        varying float vA;
        void main() {
          float full = uCone.y - uCone.x;
          float y = uCone.x + mod(aPhase * full + uTime * mix(uSpeed.x, uSpeed.y, aSeed), full);
          float k = clamp((y - uCone.x) / full, 0.0, 1.0);
          float r = aRad * max(0.0, mix(uCone.z, uCone.w, k) - 0.025);
          float th = aTheta + sin(uTime * (0.5 + aSeed * 0.7) + aSeed * 40.0 + y * 6.0) * 0.05;
          vec3 p = vec3(sin(th) * r, y, cos(th) * r);
          vec4 mv = modelViewMatrix * vec4(p, 1.0);
          // beer is solid here, so a bubble shows where the look at it enters the beer: that point
          // decides if foam covers it, and lies in depth among everything else on the table
          vec3 eye = (inverse(modelViewMatrix) * vec4(0.0, 0.0, 0.0, 1.0)).xyz, d = normalize(eye - p), f = p;
          float a = max(1e-4, dot(d.xz, d.xz)), b = dot(p.xz, d.xz);
          for (int i = 0; i < 2; i++) {
            float R = mix(uCone.z, uCone.w, clamp((f.y - uCone.x) / full, 0.0, 1.0));
            f = p + d * (sqrt(max(0.0, b * b - a * (dot(p.xz, p.xz) - R * R))) - b) / a;
          }
          float top = uCut - aSize;
          vA = uAlpha * (0.45 + 0.55 * aSeed) * smoothstep(uCone.x, uCone.x + 0.05, y) * (1.0 - smoothstep(top - 0.03, top - 0.004, f.y)) * (1.0 + 0.6 * uExcite);
          gl_PointSize = aSize * (0.75 + 0.55 * k) * length(modelViewMatrix[0].xyz) * uScale / max(0.1, -mv.z);
          gl_Position = projectionMatrix * mv;
          vec4 front = projectionMatrix * modelViewMatrix * vec4(f + d * uCone.z * 0.25, 1.0);
          gl_Position.z = front.z / front.w * gl_Position.w;
        }`,fragmentShader:`
        varying float vA;
        void main() {
          vec2 q = gl_PointCoord * 2.0 - 1.0;
          float r = length(q);
          if (r > 1.0) discard;
          float rim = smoothstep(0.35, 0.85, r) * (1.0 - smoothstep(0.85, 1.0, r));
          float glint = smoothstep(0.42, 0.0, length(q - vec2(0.3, -0.35)));
          gl_FragColor = vec4(1.0, 0.86, 0.55, vA * (rim * 0.55 + glint * 0.8));
        }`}),s(new Yi(Y,m),4)}e.shine&&s(new et(new Nt(2.5*i.k,1.7*i.k).rotateX(-Math.PI/2).translate(-.62*i.k,.006,.42*i.k),new Ct({transparent:!0,depthWrite:!1,blending:Pn,uniforms:{uCol:{value:new He(e.shine)},uCut:a.uCut,uH:a.uH},vertexShader:"varying vec2 vUv; void main() { vUv = uv * 2.0 - 1.0; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",fragmentShader:`varying vec2 vUv; uniform vec3 uCol; uniform float uCut, uH;
        void main() { float r = length(vUv); gl_FragColor = vec4(uCol * pow(max(0.0, 1.0 - r), 1.7) * smoothstep(0.0, 0.8, uCut / uH), 1.0); }`})),0);let x=r.children.filter(F=>F!==g),v=0,y=!1,S=null,w=0,I=!1;function N(F){for(let L of x)L.visible=F>0;S=Wm(i,e,F),a.uCut.value=S.beerY+.004,h.uLow.value=S.beerY,h.uTop.value=S.top,S.rings.forEach((L,H)=>h.uRing.value[H].set(...L))}return N(0),{group:r,setLevel:N,get drawn(){return o.visible?{top:h.uRing.value[_c].y,beer:a.uCut.value}:{top:i.fillBottom,beer:i.fillBottom}},setExcite(F){t||(v=Math.max(v,F),y=!1)},calm(){y=!0},pour(F,L=!1){t||(F&&(!g.visible||I)&&(w=L?rs:0,I=!1,g.visible=!0),!F&&g.visible&&!I&&(w=0,I=!0))},get pouring(){return g.visible},get landsIn(){return t?0:!g.visible||I?rs:Math.max(0,rs-w)},get jetEnd(){return g.visible?f.uA.value:null},late:[...x,g],update(F,L){if(a.uTime.value=L,v>0&&(v=Math.max(0,v-F/(y?.5:e.settle.t))),a.uCloud.value=v,!g.visible)return;w+=F;let H=f.uFade.value,$=S.top+.01,W=Math.min(1,w/rs);I?(f.uA.value=$,f.uB.value=H+($-H)*W*W,W>=1&&(g.visible=!1)):(f.uB.value=H,f.uA.value=H+($-H)*W*W)},get pointMaterials(){return m?[m]:[]}}}var ey=["eur","usd","gold","plain"];function hd(i,e){if(ey.includes(i))return i;let t=String(e||"eur").toLowerCase();return t==="eur"?"eur":t==="usd"?"usd":"plain"}var Mc=[15778398,16174188,14856012],ld=[13732432,12876866,14523492],cd=[13949408,12896979,14870251],t0=[16777215,16053492,15461355];function bc(i,e,t=5){i.beginPath();for(let n=0;n<t*2;n++){let r=-Math.PI/2+n*Math.PI/t,s=n%2?e*.42:e;i.lineTo(64+Math.cos(r)*s,64+Math.sin(r)*s)}i.closePath()}function ty(i){i.beginPath();for(let[e,t]of[[37,86],[32,48],[49,63],[64,37],[79,63],[96,48],[91,86]])i.lineTo(e,t);i.closePath()}function ai(i,{bimetal:e=!1,dots:t=!1}={}){return nn(128,128,n=>{n.fillStyle=e?"#d6dade":"#dedede",n.fillRect(0,0,128,128);let r=n.createRadialGradient(50,46,10,64,64,86);if(e?(r.addColorStop(0,"#eef0f3"),r.addColorStop(.72,"#d6dade"),r.addColorStop(1,"#a9afb7")):(r.addColorStop(0,"#ffffff"),r.addColorStop(.72,"#efefef"),r.addColorStop(1,"#c8c8c8")),n.fillStyle=r,n.beginPath(),n.arc(64,64,63,0,7),n.fill(),e){let a=n.createRadialGradient(56,54,6,64,64,40);a.addColorStop(0,"#f4d98c"),a.addColorStop(.8,"#e2b04f"),a.addColorStop(1,"#bb8d33"),n.fillStyle=a,n.beginPath(),n.arc(64,64,38,0,7),n.fill(),n.strokeStyle="rgba(96,82,48,0.5)",n.lineWidth=2,n.beginPath(),n.arc(64,64,38,0,7),n.stroke()}if(n.strokeStyle="rgba(84,84,88,0.5)",n.lineWidth=4,n.beginPath(),n.arc(64,64,58,0,7),n.stroke(),n.fillStyle=n.strokeStyle="rgba(88,88,92,0.5)",t)for(let a=0;a<12;a++){let o=a/12*Math.PI*2;n.beginPath(),n.arc(64+Math.cos(o)*49,64+Math.sin(o)*49,2.6,0,7),n.fill()}else{n.lineWidth=1.6;for(let a=0;a<44;a++){let o=a/44*Math.PI*2;n.beginPath(),n.moveTo(64+Math.cos(o)*47,64+Math.sin(o)*47),n.lineTo(64+Math.cos(o)*53,64+Math.sin(o)*53),n.stroke()}}let s=e?"rgba(80,60,22,0.72)":"rgba(62,56,50,0.66)";typeof i=="function"?(n.save(),n.translate(1.5,1.8),n.fillStyle="rgba(255,255,255,0.6)",i(n),n.fill(),n.restore(),n.fillStyle=s,i(n),n.fill()):(n.font=`800 ${i.length>1?46:54}px Georgia, serif`,n.textAlign="center",n.textBaseline="middle",n.fillStyle="rgba(255,255,255,0.5)",n.fillText(i,65.5,67.5),n.fillStyle=s,n.fillText(i,64,66))})}function ud(i,e,t=16){let n=new zn(i,i,e,t),r=n.attributes.uv,s=n.attributes.normal;for(let a=0;a<r.count;a++)Math.abs(s.getY(a))<.5&&r.setXY(a,.03,.03);return n.clearGroups(),n}var ny=[{n:"5",bg:"#bcc0c5",dk:"#565b61",band:"#dfe2e6"},{n:"10",bg:"#d89b94",dk:"#8a4a44",band:"#eecfcb"},{n:"20",bg:"#92aed6",dk:"#40608c",band:"#d3e0f0"},{n:"50",bg:"#e0a95e",dk:"#8f6222",band:"#f2ddb4"}];function iy(i){return nn(256,128,e=>{e.fillStyle=i.bg,e.fillRect(0,0,256,128),e.fillStyle=i.band,e.fillRect(150,8,62,112),e.strokeStyle=i.dk,e.globalAlpha=.55,e.lineWidth=3,e.strokeRect(7,7,242,114),e.globalAlpha=.35,e.lineWidth=1.5,e.strokeRect(13,13,230,102),e.globalAlpha=.5,e.lineWidth=4,e.beginPath(),e.moveTo(42,102),e.lineTo(42,62),e.arc(70,62,28,Math.PI,0),e.lineTo(98,102),e.stroke(),e.globalAlpha=.3,e.lineWidth=2.5,e.beginPath(),e.moveTo(52,102),e.lineTo(52,64),e.arc(70,64,18,Math.PI,0),e.lineTo(88,102),e.stroke(),e.globalAlpha=1,e.fillStyle=i.dk,e.textAlign="center",e.textBaseline="middle",e.font="900 46px Georgia, serif",e.fillText(i.n,222,94),e.font="900 26px Georgia, serif",e.fillText(i.n,28,27)})}var ry=[{n:"1",bg:"#a9c19a",dk:"#1f4330",oval:"#d5e2c4"},{n:"5",bg:"#b9b6cc",dk:"#43406a",oval:"#dedbe6"},{n:"10",bg:"#dcc08a",dk:"#7a4a1a",oval:"#efe0bb"},{n:"20",bg:"#8fb79a",dk:"#174a33",oval:"#cfe3cd"}];function sy(i){return nn(256,220,e=>{for(let r of[!1,!0]){e.save(),e.translate(0,r?110:0),e.fillStyle=i.bg,e.fillRect(0,0,256,110),e.strokeStyle=i.dk,e.lineWidth=3,e.strokeRect(7,7,242,96),e.globalAlpha=.34,e.lineWidth=1;for(let s=0;s<13;s++){e.beginPath();for(let a=11;a<245;a+=5)e.lineTo(a,15+s*6.7+Math.sin(a*.075+s*.5*(r?-1:1))*4);e.stroke()}if(e.globalAlpha=1,e.fillStyle=i.oval,e.lineWidth=2,r){e.fillStyle=i.dk,e.textAlign="center",e.textBaseline="middle",e.lineWidth=1.4;for(let s=0;s<9;s++)e.beginPath(),e.ellipse(256/2,110/2,58,17,s/9*Math.PI,0,7),e.stroke();e.fillStyle=i.oval,e.beginPath(),e.arc(256/2,110/2,22,0,7),e.fill(),e.stroke(),e.fillStyle=i.dk,e.font="900 27px Georgia, serif",e.fillText(i.n,256/2,110/2+1),e.font="900 22px Georgia, serif";for(let s of[27,229])for(let a of[26,85])e.fillText(i.n,s,a)}else e.beginPath(),e.ellipse(256/2,110/2,31,38,0,0,7),e.fill(),e.stroke(),e.save(),e.translate(256/2,110/2+3),e.rotate(.42),e.fillStyle=i.dk,e.beginPath(),e.ellipse(0,11,12.5,16,0,0,7),e.fill(),e.fillRect(-2.6,-29,5.2,30),e.fillRect(-6,-32,12,5),e.fillStyle=i.oval,e.beginPath(),e.arc(0,8,4,0,7),e.fill(),e.restore(),e.fillStyle=i.dk,e.textAlign="center",e.textBaseline="middle",e.font="900 38px Georgia, serif",e.fillText(i.n,51,110/2+2),e.fillText(i.n,205,110/2+2),e.font="800 15px Georgia, serif",e.fillText(i.n,22,21),e.fillText(i.n,234,90);e.restore()}})}function ay(i,e,t){let n=new Nt(i,e,12,5),r=n.attributes.position;for(let f=0;f<r.count;f++){let g=r.getX(f),m=r.getY(f),x=Math.sin(g*91.7+m*57.3)*43758.5453;r.setZ(f,.02*Math.sin(g*12)+.016*Math.sin(m*16+g*6)+(x-Math.floor(x)-.5)*.014)}if(n.computeVertexNormals(),!t)return n;let s=r.count,a=new ct,o=new Float32Array(s*6),h=new Float32Array(s*6),c=new Float32Array(s*4),u=[],l=n.attributes.uv,d=n.attributes.normal,p=n.index.array;for(let f=0;f<s;f++)for(let g of[0,1]){let m=(f+g*s)*3,x=g?-1:1;o[m]=r.getX(f),o[m+1]=r.getY(f),o[m+2]=r.getZ(f),h[m]=x*d.getX(f),h[m+1]=x*d.getY(f),h[m+2]=x*d.getZ(f),c[(f+g*s)*2]=g?1-l.getX(f):l.getX(f),c[(f+g*s)*2+1]=l.getY(f)*.5+(g?0:.5)}for(let f=0;f<p.length;f+=3)u.push(p[f],p[f+1],p[f+2],p[f]+s,p[f+2]+s,p[f+1]+s);return a.setAttribute("position",new st(o,3)),a.setAttribute("normal",new st(h,3)),a.setAttribute("uv",new st(c,2)),a.setIndex(u),n.dispose(),a}var oi=(i,e,t,n,r)=>({key:i,kind:"coin",map:e,tints:t,scale:n,value:r}),e0=(i,e)=>({key:i,kind:"bill",map:e,tints:t0,scale:[.93,1.07],value:0});function dd(i,e){let t;i==="usd"?t={buckets:[oi("silver",ai("25"),cd,[1,1.08],.25),oi("copper",ai("1"),ld,[.82,.9],.01),oi("gold",ai("1"),Mc,[1.02,1.1],1),...ry.map(r=>e0("d"+r.n,sy(r)))],coins:[[0,.3],[1,.2],[2,.5]],bills:[[3,.38],[4,.24],[5,.18],[6,.2]],atWall:!0,billRatio:.25,noteW:.6,noteH:.258}:i==="gold"?t={buckets:[oi("gold",ai(ty),Mc,[.98,1.1],1),oi("silver",ai(r=>bc(r,27)),cd,[.92,1],1)],coins:[[0,.9],[1,.1]],bills:[],billRatio:0}:i==="plain"?t={buckets:[oi("gold",ai(r=>bc(r,27)),Mc,[.94,1.04],1),oi("silver",ai(r=>bc(r,27)),cd,[.98,1.06],1),oi("copper",ai(r=>bc(r,27)),ld,[.8,.88],1)],coins:[[0,.5],[1,.3],[2,.2]],bills:[],billRatio:0}:t={buckets:[oi("gold",ai("50",{dots:!0}),Mc,[.88,.97],.5),oi("copper",ai("5",{dots:!0}),ld,[.78,.86],.05),oi("bi",ai("2",{dots:!0,bimetal:!0}),t0,[.98,1.06],2),...ny.map(r=>({...e0("b"+r.n,iy(r)),value:+r.n}))],coins:[[1,.2],[0,.55],[2,.25]],bills:[[3,.35],[4,.3],[5,.2],[6,.15]],billRatio:e.billRatio,noteW:e.billW,noteH:e.billH};let n=r=>s=>{let a=s();for(let[o,h]of r)if(a-=h,a<0)return o;return r[r.length-1][0]};return t.look=i,t.pickCoin=n(t.coins),t.pickBill=n(t.bills),t.billGeo=t.bills.length?ay(t.noteW,t.noteH,i==="usd"):null,t.dispose=()=>{for(let r of t.buckets)r.map.dispose();t.billGeo&&t.billGeo.dispose()},t}function n0(i){let e={ready:!1};function t(){let a=(o,h)=>new Ct({depthTest:!1,depthWrite:!1,blending:wi,uniforms:h,vertexShader:"varying vec2 vUv; void main() { vUv = uv; gl_Position = vec4(position.xy, 0.0, 1.0); }",fragmentShader:o});e.rtA=new mn(2,2),e.rtB=new mn(2,2),e.bright=a(`varying vec2 vUv; uniform sampler2D tex; uniform float uMin;
      void main() {
        vec3 c = texture2D(tex, vUv).rgb;
        float l = dot(c, vec3(0.299, 0.587, 0.114));
        gl_FragColor = vec4(c * smoothstep(uMin, uMin + 0.3, l), 1.0);
      }`,{tex:{value:null},uMin:{value:.68}}),e.blur=a(`varying vec2 vUv; uniform sampler2D tex; uniform vec2 uDir;
      void main() {
        vec3 s = texture2D(tex, vUv).rgb * 0.227027;
        vec2 o1 = uDir * 1.3846, o2 = uDir * 3.2308;
        s += (texture2D(tex, vUv + o1).rgb + texture2D(tex, vUv - o1).rgb) * 0.316216;
        s += (texture2D(tex, vUv + o2).rgb + texture2D(tex, vUv - o2).rgb) * 0.070270;
        gl_FragColor = vec4(s, 1.0);
      }`,{tex:{value:null},uDir:{value:new ge}}),e.comp=a(`varying vec2 vUv;
      uniform sampler2D tScene; uniform sampler2D tBloom; uniform float uStr;
      void main() {
        vec3 c = texture2D(tScene, vUv).rgb + texture2D(tBloom, vUv).rgb * uStr;
        gl_FragColor = vec4(c, 1.0);
      }`,{tScene:{value:null},tBloom:{value:null},uStr:{value:.45}}),e.quad=new et(new Nt(2,2),e.bright),e.scene=new br,e.scene.add(e.quad),e.cam=new Ti(-1,1,1,-1,0,1),e.rtScene=new mn(2,2,{samples:4}),e.rtScene.isXRRenderTarget=!0,e.rtScene.texture.colorSpace=Lt,e.rtScene.texture.internalFormat="RGBA8",e.ready=!0,n()}function n(){if(!e.ready)return;let a=i.getDrawingBufferSize(new ge);e.rtScene.setSize(a.x,a.y),e.rtA.setSize(Math.max(2,a.x>>1),Math.max(2,a.y>>1)),e.rtB.setSize(Math.max(2,a.x>>1),Math.max(2,a.y>>1))}function r(a,o){e.quad.material=a,i.setRenderTarget(o),i.render(e.scene,e.cam)}function s(a,o,h={}){e.ready||t(),e.bright.uniforms.uMin.value=h.threshold||.68,e.comp.uniforms.uStr.value=h.strength||.45,i.setRenderTarget(e.rtScene),i.render(a,o),e.bright.uniforms.tex.value=e.rtScene.texture,r(e.bright,e.rtA);let c=1/e.rtA.width,u=1/e.rtA.height;for(let l=1;l<=2;l++)e.blur.uniforms.tex.value=e.rtA.texture,e.blur.uniforms.uDir.value.set(c*l,0),r(e.blur,e.rtB),e.blur.uniforms.tex.value=e.rtB.texture,e.blur.uniforms.uDir.value.set(0,u*l),r(e.blur,e.rtA);e.comp.uniforms.tScene.value=e.rtScene.texture,e.comp.uniforms.tBloom.value=e.rtA.texture,r(e.comp,null)}return{render:s,resize:n}}var ss={billW:.5,billH:.26,billRatio:.1,gravity:14,dprMax:1.75,dprLow:1.25,tableCoins:12};function i0(i){let{host:e,emit:t}=i,n=i.config||{},r=!!i.reduced,s=In(20260703),a=Pr.find(M=>M.key===n.theme)||Pr[0];$s(a);let o=a.confetti.map(Bu),h=lc();h.setCoins(!!n.sound),h.setFanfare(!!n.tipSound);let c=M=>to.find(b=>b.key===M),u=c(n.vessel)||c(lm);so.now(u.key)||(u=c(u.standIn));let l=Gu(u),d=ro.now(n.scene)||Qs,p=!!n.notes,f=n.money,g=n.currency,m=ao(n.drink||Vm).key,x={top:0,bottom:0,...n.insets||{}},v=null,y=0,S=0,w=null,I=Math.max(0,Math.floor(i.state&&i.state.bankedJars||0)),N=0,F=-1,L=0;function H(M=l){return M.fillMode==="liquid"?100:200}function $(M){return gn.clamp(+M||0,0,1)*H()}function W(M){a=M,$s(M),de(),d.themed&&ee(),o=M.confetti.map(Bu)}let ne=new ac({antialias:!0,alpha:!0,powerPreference:"high-performance"}),j=n.quality||"high",re=()=>Math.min(devicePixelRatio||1,j==="low"?ss.dprLow:ss.dprMax);ne.setPixelRatio(re()),ne.toneMapping=Wl,ne.toneMappingExposure=1.06,e.appendChild(ne.domElement);let Y=new br,he=new an(36,1,.1,80),se=new R(0,1.55,0);function be(M){let b=new br,E=document.createElement("canvas");E.width=4,E.height=256;let V=E.getContext("2d"),Q=V.createLinearGradient(0,256,0,0);Q.addColorStop(0,M[0]),Q.addColorStop(.45,M[1]),Q.addColorStop(.8,M[2]),Q.addColorStop(1,M[3]),V.fillStyle=Q,V.fillRect(0,0,4,256);let z=new Ji(E);z.colorSpace=Lt,b.add(new et(new Rr(20,16,12),new Ht({map:z,side:Yt})));let ie=(me,we,Le,rt,$e,Tt,Vt)=>{let Wt=new et(new Nt(Le,rt),new Ht({color:new He(me).multiplyScalar(we),side:Ft}));Wt.position.set($e,Tt,Vt),Wt.lookAt(0,0,0),b.add(Wt)};ie(16773853,12,7,4,0,8,0),ie(16775406,7,4,1.4,2.5,4,6),ie(13623551,4,3,7,-8,2,2),ie(16765160,3.5,3,7,8,1,-2),ie(3355460,1.5,14,14,0,-6,0);let pe=new Zs(ne),ye=pe.fromScene(b,0);return pe.dispose(),fe(b),ye}let ze=null;function Fe(){ze&&ze.dispose(),ze=be(d.dome),Y.environment=ze.texture}Fe();let De=null,ce=null;function de(){De||(De=document.createElement("canvas"),De.width=De.height=512,ce=new Ji(De),ce.colorSpace=Lt);let M=De.getContext("2d");if(typeof d.bg=="function")d.bg(M);else{let b=d.bg==="theme"?[a.bg1,"#14101f",a.bg0]:d.bg,E=M.createRadialGradient(256,118,30,256,180,520);E.addColorStop(0,b[0]),E.addColorStop(.52,b[1]),E.addColorStop(1,b[2]),M.fillStyle=E,M.fillRect(0,0,512,512)}ce.needsUpdate=!0,Y.background=ce}de();let le=new Xa(d.hemi[0],d.hemi[1],d.hemi[2]);Y.add(le);let Be=new Gs(d.keyL[0],d.keyL[1]);Be.position.set(3,6,2.5),Y.add(Be);let Je=new Gs(d.rimL[0],d.rimL[1]);Je.position.set(-3,3.5,-4),Y.add(Je);function C(){ne.toneMappingExposure=d.exposure||1.06}C();function A(){Fe(),C(),le.color.setHex(d.hemi[0]),le.groundColor.setHex(d.hemi[1]),le.intensity=d.hemi[2],Be.color.setHex(d.keyL[0]),Be.intensity=d.keyL[1],Je.color.setHex(d.rimL[0]),Je.intensity=d.rimL[1],de()}function q(M,b,E=!1){let V=d.glassEdge?.55:1,Q=new et(M,new Cn({color:12573160,roughness:.06,metalness:0,transparent:!0,opacity:(E?.028:.055)*V,side:Yt,depthWrite:!1,envMapIntensity:(E?.3:.5)*b}));Q.renderOrder=1;let z=new et(M,new Cn({color:14479096,roughness:.05,metalness:0,transparent:!0,opacity:(E?.045:.09)*V,side:ii,depthWrite:!1,envMapIntensity:(E?.9:1.55)*b}));return z.renderOrder=5,[Q,z]}let O=new qt,T=new qt;T.visible=!1,Y.add(O,T);let P=[],k=null,B=null;function ae(M,b=!1,E=!1,V=E==="glass"?3:4){let Q=new et(M,new Ct({transparent:!0,depthWrite:!1,uniforms:{uCol:{value:new He(d.glassEdge)}},vertexShader:`varying vec3 vN; varying vec3 vV; ${E?"varying vec4 vS; varying float vOut;":""}
        void main() {
          mat4 m = modelMatrix;
          #ifdef USE_INSTANCING
          m = m * instanceMatrix;
          #endif
          vec4 w = m * vec4(position, 1.0);
          vN = normalize(mat3(m) * normal);
          vV = normalize(cameraPosition - w.xyz);
          ${E?"vS = vec4((viewMatrix * vec4(vN, 0.0)).xyz, position.y); vOut = dot(normal.xz, position.xz);":""}
          gl_Position = projectionMatrix * viewMatrix * w;
        }`,fragmentShader:`varying vec3 vN; varying vec3 vV; uniform vec3 uCol; ${E?"varying vec4 vS; varying float vOut;":""}
        void main() {
          float f = pow(1.0 - abs(dot(normalize(vN), normalize(vV))), ${V.toFixed(1)});
          float a = ${b?"f * 0.5":E==="glass"?"f * 0.85":"1.0 - pow(1.0 - f * 0.5, 10.0)"};
          ${E?`if (vOut > 0.0) {
            float x = normalize(vS.xyz).x, tall = smoothstep(${(l.topY*.1).toFixed(3)}, ${(l.topY*.2).toFixed(3)}, vS.w) * smoothstep(${(l.topY*.97).toFixed(3)}, ${(l.topY*.86).toFixed(3)}, vS.w);
            float win = smoothstep(0.50, 0.55, x) * smoothstep(0.76, 0.70, x) * 0.34 + smoothstep(-0.80, -0.77, x) * smoothstep(-0.66, -0.70, x) * 0.22;
            a = max(a, win * tall${E==="jar"?" * 0.55":""});
            ${E==="jar"?"":`// the thick foot gathers light
            float foot = smoothstep(${(l.topY*.075).toFixed(3)}, ${(l.topY*.03).toFixed(3)}, vS.w);
            a = max(a, foot * (0.10 + 0.30 * smoothstep(0.1, 0.9, x) + 0.35 * smoothstep(0.022, 0.012, abs(vS.w / ${l.topY.toFixed(3)} - 0.022))));`}
          }`:""}
          gl_FragColor = vec4(uCol, a);
        }`}));return Q.renderOrder=6,Q}function J(M,b={}){return new et(M,new Cn({vertexColors:!0,roughness:.86,metalness:0,envMapIntensity:.5,side:Ft,...b}))}let te={roughness:.32,metalness:.75,envMapIntensity:1.1},ve={roughness:1,envMapIntensity:.12},Te={plume:{roughness:.7,envMapIntensity:.7},iron:{roughness:.58,metalness:.2,envMapIntensity:.55},edge:{roughness:.6,envMapIntensity:.6},metal:{...te,side:ii},lidmetal:te,plush:ve,lidcloth:ve};function xe(M){for(let b of M)b.removeFromParent(),b.geometry.userData.keepForever||b.geometry.dispose(),b.material.map&&b.material.map.dispose(),b.material.dispose()}function Pe(){if(xe(P),P=[],k=B=null,T.clear(),v&&(fe(v.group),v=null),l.kind==="heap"){xt();return}let M=d.glassEnv,b=l.model?fc(l.model,l.topY):null,E=b||mt();P=q(E,M,!!b),d.glassEdge&&P.push(ae(E,!1,b?"glass":"jar")),P.push(...Ae()),l.handle&&P.push(...zt(M));for(let Q of P){let z=new et(Q.geometry,Q.material);z.position.copy(Q.position),z.rotation.copy(Q.rotation),z.renderOrder=Q.renderOrder,T.add(z)}if(O.add(...P),l.fillMode==="liquid"){b&&hm(l,b.userData.innerProfile,b.userData.floorY),v=Qm(l,ao(m),{reduced:r,glassGeo:E}),v.setLevel(y),O.add(v.group);return}let V=Vu(l);k=new et(Xe(V),tt(V)),k.position.y=V.y,k.visible=!1,O.add(k),P.push(k)}let Ue=null;function Ve(M){Ie.forEach((b,E)=>{E!==at&&(b.scale.y=M,b.position.y=l.heap.floor*(1-M))})}function it(M){let[b,E,V]=l.hinge;return function Q(z){Q.shut=z;let ie=V*z,pe=Math.cos(ie),ye=Math.sin(ie);for(let me of M)me.rotation.x=ie,me.position.set(0,b-(b*pe-E*ye),E-(b*ye+E*pe));return V-ie}}function xt(){Ue=null;let M=is(l.model),b=is("bag");if(!M||!b)return;let E=Object.keys(M).filter(V=>V!=="full");if(P=E.map(V=>J(M[V],V==="label"?{map:nn(512,160,Lm),roughness:.7}:Te[V])),O.add(...P),l.hinge){Ue=it(P.filter((V,Q)=>E[Q].startsWith("lid"))),Ue(0);for(let V of P)T.add(new et(V.geometry,V.material))}B=J(b.open),B.visible=!1,Y.add(B),P.push(B)}function mt(M=!1){let b=new Rn(pm(l,M),M?l.sides?24:20:48);return l.sides?um(b,l):b}function Ae(M=!1){let b=[],E=(V,Q)=>b.push(new et(V,new Cn(Q)));if(l.clip){let{wire:V,rubber:Q}=dm(l,M);E(V,{color:12174025,roughness:.3,metalness:.8,envMapIntensity:1.2}),E(Q,{color:9057572,roughness:.85,metalness:0})}if(l.paper){let V=l.topY*.2,Q=new zn(l.R*1.008,l.R*1.008,V,M?6:16,1,!0,.12,1.05).translate(0,l.topY*.24,0);E(Q,{map:nn(256,160,Dm),roughness:.85,metalness:0,envMapIntensity:.4})}return b}function Xe({r:M,h:b,line:E},V=32){return new Rn(E.map(([Q,z])=>new ge(Math.max(.001,Q*M),z*b)),V)}function tt({color:M,metal:b,shiny:E}){return new Cn({color:M,roughness:E?.2:.34,metalness:b||.15,envMapIntensity:E?.35:.7,side:Ft})}function zt(M,b=!1){let E=l.topY*.3,V=2.8,Q=new Zi(E,.042,12,32,V),z=(me,we,Le,rt)=>{let $e=new et(Q,new Cn({color:we,roughness:.05,metalness:0,transparent:!0,opacity:Le,side:me,depthWrite:!1,envMapIntensity:rt*M}));return $e.position.set(l.R-E*Math.cos(V/2)-.02,l.topY*.5,0),$e.rotation.z=-V/2,$e},ie=z(Yt,12573160,.03,.4);ie.renderOrder=1;let pe=z(ii,14479096,.07,1.4);if(pe.renderOrder=5,!d.glassEdge)return[ie,pe];let ye=ae(Q,b,!1,b?4:2.2);return ye.position.copy(pe.position),ye.rotation.copy(pe.rotation),[ie,pe,ye]}let Ne=null,vt=null,nt=!0;function Gt(){return Ne||([Ne,vt]=[0,1].map(()=>{let M=new mn(256,256,{samples:4,colorSpace:Lt,generateMipmaps:!0,minFilter:$i});return M.texture.anisotropy=4,M})),Ne}function Bt(){if(!nt)return;nt=!1,Gt();let M=Ie.map(me=>me.instanceMatrix.array.slice());for(let me of Qe)or(me,me.pos.x,me.pos.y,me.pos.z,me.quat,me.s);for(let me of Ie)me.instanceMatrix.needsUpdate=!0;let b={p:O.position.clone(),r:O.rotation.clone(),s:O.scale.x,v:O.visible};O.position.set(0,0,0),O.rotation.set(0,0,0),O.scale.setScalar(1),O.visible=!0;let E=new Ti(-l.R,l.R,l.fillTop+.03,0,.1,20);E.position.set(0,0,8);let V=Ie.map(me=>me.count),Q=Y.children.filter(me=>me.visible&&!me.isLight&&me!==O),z=O.children.filter(me=>me.visible&&!Ie.includes(me));for(let me of[...Q,...z])me.visible=!1;Ie.forEach((me,we)=>{me.count=we===at?0:ot.bucketCounts[we]});let ie=Y.background;Y.background=new He(2758660),Be.position.set(2,5.5,3.4),ne.setRenderTarget(Ne),ne.render(Y,E);let pe=new Ti(-1,1,1,-1,.1,20),ye=Math.max(.05,l.rIn(l.fillTop-.05)-l.coinR);pe.left=pe.bottom=-ye,pe.right=pe.top=ye,pe.updateProjectionMatrix(),pe.position.set(0,l.topY+2,0),pe.up.set(0,0,-1),pe.lookAt(0,0,0),ne.setRenderTarget(vt),Y.environmentIntensity=.3,Be.intensity*=.45,ne.render(Y,pe),Y.environmentIntensity=1,Be.intensity=d.keyL[1],ne.setRenderTarget(null),Y.background=ie,Ie.forEach((me,we)=>{me.count=V[we],me.instanceMatrix.array.set(M[we]),me.instanceMatrix.needsUpdate=!0}),O.position.copy(b.p),O.rotation.copy(b.r),O.scale.setScalar(b.s),O.visible=b.v;for(let me of[...Q,...z])me.visible=!0}function G(){let M=d.glassEnv,b=(we,Le,rt,$e)=>({geo:we,mat:Le,local:rt,renderOrder:$e}),E=new qe,V=we=>b(new Nt(we*3,we*3),new Ht({map:nn(64,64,Le=>{let rt=Le.createRadialGradient(32,32,4,32,32,31);rt.addColorStop(0,"rgba(0,0,0,0.62)"),rt.addColorStop(.45,"rgba(0,0,0,0.34)"),rt.addColorStop(1,"rgba(0,0,0,0)"),Le.fillStyle=rt,Le.fillRect(0,0,64,64)}),transparent:!0,depthWrite:!1}),new qe().makeRotationX(-Math.PI/2).setPosition(0,.03,0),0);if(l.copy){let{full:we}=is(l.model)||{};return{...l.copy,parts:we?[V(l.copy.R*.9),b(we,J(we,{roughness:.75}).material,E,0)]:[]}}if(l.kind==="heap"){let we=is("bag");if(!we)return{R:.5,H:.95,stack:.52,under:.95,parts:[]};let Le=J(we.closed);return{R:.5,H:.95,stack:.52,under:.95,parts:[V(.5),b(we.closed,Le.material,E,0)]}}let Q=l.model?fc(l.model,l.topY):null,z=Q?pc(Q.userData.shape,l.topY,!0):mt(!0),[ie,pe]=q(z,M,!!Q);ie.material.dispose();let ye=[V(l.R)],me=l.topY;if(l.fillMode==="liquid"){let we=$m(l,ao(m));for(let Le of we.parts)ye.push(b(Le.geo,Le.mat,E,0));me=Math.max(me,we.H)}else{let we=l.fillTop+.01,Le=[new ge(.001,.03)];for(let Wt=0;Wt<=12;Wt++){let Xn=.03+(we-.03)*(Wt/12);Le.push(new ge(Math.max(.01,l.rIn(Xn)-.012),Xn))}Le.push(new ge(.001,we));let rt=new Rn(Le,24),$e=rt.attributes.position,Tt=rt.attributes.uv;for(let Wt=0;Wt<$e.count;Wt++)Tt.setXY(Wt,$e.getX(Wt)/l.R/2+.5,$e.getY(Wt)/(l.fillTop+.03));Bt(),ye.push(b(rt,new Ht({map:Ne.texture}),E,0));let Vt=Vu(l);ye.push(b(Xe(Vt,18),tt(Vt),new qe().setPosition(0,Vt.y,0),0)),me=Vt.y+Vt.h}for(let we of Ae(!0))ye.push(b(we.geometry,we.material,E,0));if(ye.push(b(z,pe.material,E,5)),d.glassEdge&&ye.push(b(z,ae(z,!0).material,E,6)),l.handle){let we=zt(M,!0);for(let Le of we)Le.updateMatrix(),ye.push(b(Le.geometry,Le.material,Le.matrix.clone(),Le.renderOrder))}return{R:l.R,H:me,stack:l.fillMode==="liquid"?0:.99,under:1,parts:ye}}let _t=null,wt=null,ht=[],ut=null,xn=!1,rn=2,Zn=new R,er=new R,Hn=new Ut,tr=new qe,nr=new qe,Tn=new R(0,1,0);function En(M,b,E,V,Q,z){nr.compose(Zn.set(b,E,V),Hn.setFromAxisAngle(Tn,z),er.setScalar(Math.max(1e-4,Q)));for(let ie of ht)ie.mesh.setMatrixAt(M,tr.multiplyMatrices(nr,ie.local)),ie.mesh.instanceMatrix.needsUpdate=!0,ie.mesh.count=Math.max(ie.mesh.count,M+1)}let Ci=M=>En(M,0,-50,0,0,0),ir=()=>{for(let M of ht)M.mesh.count=Un.length?ut.capacity+rn:Kn()},Kn=()=>Math.min(I,ut.capacity);function li(M){let b=ut.spot(M),E=M>=ut.capacity;return E&&(b.x=b.side*(ut.x0+ut.step*.5),b.y=-.02,b.z=ut.flat?b.lane:ut.z+ut.r*2.1),{...b,scale:ut.scale,slot:E?ut.capacity+M%2:M,over:E}}function Gn(){wt&&fe(wt),wt=new qt,xn=!1,Un=[];let M=G();ut=Fm(_t||"wide",l,M),ht=M.parts.map(b=>{let E=new Sr(b.geo,b.mat,ut.capacity+rn);return E.renderOrder=b.renderOrder,E.frustumCulled=!1,wt.add(E),{mesh:E,local:b.local}});for(let b=0;b<ut.capacity+rn;b++)if(b<Kn()){let E=li(b);En(b,E.x,E.y,E.z,E.scale,E.turn)}else Ci(b);ir(),Y.add(wt),hs=!0}let ci=null,Lr=null,U=null;function Z(){let M=ci.getContext("2d"),b=M.createRadialGradient(128,128,8,128,128,52);b.addColorStop(0,"rgba(0,0,0,0.55)"),b.addColorStop(1,"rgba(0,0,0,0)"),M.fillStyle=b,M.fillRect(0,0,256,256)}function fe(M){M.removeFromParent(),M.traverse(b=>{if(b.isInstancedMesh&&b.dispose(),b.geometry&&!b.geometry.userData.keepForever&&b.geometry.dispose(),b.material)for(let E of Array.isArray(b.material)?b.material:[b.material])E.map&&E.map.dispose(),E.bumpMap&&E.bumpMap!==E.map&&E.bumpMap.dispose(),E.dispose()})}let _=null,D=null;function K(){let M=j==="low";for(let b of _.userData.detail||[])b.visible=!M;_.traverse(({geometry:b})=>{b&&b.userData.least&&b.setDrawRange(0,M?b.userData.least:1/0)})}function ue(){let M=0;return _.traverseVisible(({geometry:b})=>{b&&(M+=Math.min(b.drawRange.count,(b.index||b.attributes.position).count)/3)}),M}function ee(){_&&fe(_),_=new qt,D=d.build(_,l,a)||null,Y.add(_),K(),oe(),Ce(),U||(ci=document.createElement("canvas"),ci.width=ci.height=256,Lr=new Ji(ci),Z(),U=new et(new Nt(3.4,3.4),new Ht({map:Lr,transparent:!0,depthWrite:!1})),U.rotation.x=-Math.PI/2,U.position.y=.012,Y.add(U)),U.scale.setScalar((l.footR||l.R)*1.5)}let X=[];function oe(){let M=d.bar&&_.userData.shade;X=M?[0,1].map(()=>{let b=new et(M.geometry,M.material.clone());return b.rotation.copy(M.rotation),b.visible=!1,M.parent.add(b),b}):[],hs=!0}let Me={spot(M){let b=_&&_.userData.shade;b&&(b.material.opacity=M),U&&(U.material.opacity=M)},under(M,b,E,V,Q){let z=X[M],ie=_.userData.shade;z&&(z.visible=Q>0,z.material.opacity=Q,z.scale.setScalar(V),z.position.set(b/l.k+ie.position.x*V,ie.position.y,E/l.k+ie.position.z*V))}},Se=new an;function Ce(){let{whole:M=[],wide:b=[]}=_?_.userData:{};if(!(M.length||b.length)||!e.clientHeight)return;let E=11*Math.PI/180;Se.projectionMatrix.copy(he.projectionMatrix),Se.position.set(se.x,se.y+Fr*Math.sin(E),se.z+Fr*Math.cos(E)),Se.lookAt(se),Se.updateMatrixWorld(),_.updateMatrixWorld(!0);let V=(z,ie,pe,ye)=>z.localToWorld(new R(ie,pe,ye)).project(Se),Q=-1+2*x.bottom/e.clientHeight;for(let z of M){z.geometry.computeBoundingBox();let ie=z.geometry.boundingBox;z.visible=!1;for(let pe=1;pe>=(z.userData.least||1)-1e-6&&!z.visible;pe-=.05)z.scale.setScalar(pe),z.updateWorldMatrix(!1,!0),z.visible=V(z,(ie.min.x+ie.max.x)/2,ie.min.y,ie.max.z).y>Q+(z.userData.least?.02:.05)}for(let z of b){z.geometry.computeBoundingBox();let ie=z.geometry.boundingBox;z.visible=[ie.min.x,ie.max.x].every(pe=>Math.abs(V(z,pe,(ie.min.y+ie.max.y)/2,ie.min.z).x)<1)}}function Ee(){let{whole:M=[],wide:b=[]}=_.userData;return{whole:M.map(E=>{let V=E.geometry.boundingBox,Q=E.localToWorld(new R(0,V.min.y,V.max.z)).project(he).y;return{seen:E.visible,size:E.scale.x,above:Math.round((Q+1)/2*e.clientHeight-x.bottom)}}),wide:b.map(E=>E.visible)}}function ke(){let M=[],b=new qr,E=new R,V=new R;Y.updateMatrixWorld(!0),_.traverseVisible(ie=>{ie.isMesh&&![].concat(ie.material)[0].transparent&&M.push(ie)}),V.setFromMatrixColumn(he.matrixWorld,0);let Q=0,z=0;for(let ie=.1;ie<1;ie+=.2)for(let pe=-.8;pe<1;pe+=.4)E.set(0,gn.lerp(l.fillBottom,l.fillTop,ie),0).addScaledVector(V,pe*l.R).sub(he.position),b.far=E.length()-l.R,b.set(he.position,E.normalize()),Q++,b.intersectObjects(M,!1).length&&z++;return z/Q}let _e=dd(hd(f,g),ss),je=[],at=-1;function pt(){je=[..._e.buckets,_e.buckets.find(M=>M.key==="gold")],at=je.length-1}pt();function Ke(M,b){let E=new tn;return Bm(l.heap,l.coinR,l.coinH,M).map(V=>{let Q=V.d<.5&&M()<b*1.15,z=Q?_e.pickBill(M):_e.pickCoin(M),ie=je[z],pe=new Ut;if(Q){let ye=(M()-.5)*1.7+(M()<.3?Math.PI:0);pe.setFromEuler(E.set((M()-.5)*.4,ye,(M()-.5)*.55,"YXZ"))}else pe.setFromEuler(E.set((M()-.5)*.5+Math.sin(V.dir)*V.lean,M()*Math.PI*2,(M()-.5)*.5-Math.cos(V.dir)*V.lean,"XZY"));return{kind:ie.kind,bucket:z,pos:new R(V.x,V.y+(Q?.09:0),V.z),quat:pe,tint:Math.floor(M()*ie.tints.length),s:ie.scale[0]+M()*(ie.scale[1]-ie.scale[0]),slot:0}})}function We(){let M=[],b=new tn,E=new Ut,V=new Ut,Q=new Ut;Q.setFromEuler(new tn(-Math.PI/2,0,0));let z=In(9e3+[...l.key].reduce((un,At)=>un+At.charCodeAt(0),0)+(p&&_e.bills.length?7:0)),ie=p&&_e.bills.length&&l.rIn(l.fillBottom+.05)>.32?_e.billRatio:0,pe=ie>0&&_e.atWall,ye=Math.min(l.fillTop,l.kind==="jar"?l.wallTop:9),me=ye-.12-l.fillBottom,we=pe?Math.round(1.05*Math.PI*l.rIn(l.fillBottom+me*.4)*me/(_e.noteW*_e.noteH)):0,Le=l.fillBottom+.1,rt=z()*7;l.kind==="heap"&&(M=Ke(z,ie));let $e=l.coinR,Tt=l.fillBottom;for(;l.kind!=="heap"&&Tt<=l.fillTop;){let un=l.rIn(Tt),At=Math.max(.02,un+.012-$e),An=un/$e,Qn=l.stage?.35:gn.clamp((An-2.2)*.2,.03,.24),Nn=[];if(l.stage){let Qt=Math.max(3,Math.floor(At*At/($e*$e)*l.density)),Xt=z()*Math.PI*2;for(let jn=0;jn<Qt;jn++)Nn.push({rad:At*Math.sqrt((jn+.5)/Qt)*(.94+z()*.1),th:jn*2.399963+Xt+(z()-.5)*.6})}else{let Qt=[];for(let Xt=At;Xt>$e*.55;Xt-=$e*2.02)Qt.push(Xt);(!Qt.length||Qt[Qt.length-1]>=$e*2)&&Qt.push(0),Qt.reverse();for(let Xt of Qt){let jn=Xt<$e*1.02?1:Math.max(1,Math.floor(Math.PI/Math.asin(Math.min(1,$e/Xt)))),dr=z()*Math.PI*2;for(let Br=0;Br<jn;Br++)Nn.push({rad:Xt===At?Xt*(1-z()*.01):Math.min(At,Xt*(1+(z()-.5)*.05)),th:dr+(Br+(z()-.5)*.14)/jn*Math.PI*2})}}for(let Qt of Nn){let Xt=Qt.rad,jn=Qt.th,dr=new Ut,Br=!pe&&z()<ie;Br&&(Xt=Math.min(Xt,Math.max(.03,l.rIn(Tt)-.04-.27)));let J0=l.stage?.03:l.coinH,Z0=new R(Math.cos(jn)*Xt,Tt+(z()-.5)*J0,Math.sin(jn)*Xt);Br?(E.setFromEuler(b.set(0,z()*Math.PI*2,0)),V.setFromEuler(b.set((z()-.5)*.5,0,(z()-.5)*.5)),dr.multiplyQuaternions(E,V).multiply(Q)):dr.setFromEuler(b.set((z()-.5)*2*Qn,z()*Math.PI*2,(z()-.5)*2*Qn));let bo;Br?bo=_e.pickBill(z):bo=_e.pickCoin(z);let pa=je[bo];M.push({kind:pa.kind,bucket:bo,pos:Z0,quat:dr,tint:Math.floor(z()*pa.tints.length),s:pa.scale[0]+z()*(pa.scale[1]-pa.scale[0]),slot:0})}for(;pe&&Tt>=Le&&Tt<=ye-.12;){let Qt=_e.pickBill(z),Xt=rt;rt+=2.399963,Le+=me/we;let jn=Math.atan((l.rIn(Tt+.11)-l.rIn(Tt-.05))/.16),dr=l.rIn(Tt+.03)+(l.kind==="sphere"?-.012:.012);M.push({kind:"bill",bucket:Qt,tint:0,s:1,slot:0,pos:new R(Math.cos(Xt)*dr,Tt+.03,Math.sin(Xt)*dr),quat:new Ut().setFromEuler(b.set(jn,Math.PI/2-Xt,(z()-.5)*.9,"YXZ"))})}let Mo=l.stage?1:(1.16+Qn)/1.42;Tt+=l.layerStep*Mo*(.94+z()*.12)}let Vt=[];if(l.kind==="jar"&&l.mouthR>.17&&!pe){let un=Math.min(l.topY-.42,l.fillTop+.05);for(let At=M.length-1;At>=Math.floor(M.length*.86)&&Vt.length<6;At--){let An=M[At];if(An.kind!=="bill")continue;Vt.push(At);let Qn=z()*Math.PI*2,Nn=z()*Math.min(.14,l.mouthR*.35);An.pos.set(Math.cos(Qn)*Nn,un+z()*.16,Math.sin(Qn)*Nn),E.setFromEuler(b.set(0,z()*Math.PI*2,0)),V.setFromEuler(b.set((z()-.5)*.35,0,Math.PI/2+(z()-.5)*.3)),An.quat.copy(E).multiply(V)}}if(l.kind!=="heap"&&M.length>900){let un=l.fillTop-3.2*l.layerStep,At=.45-M.length/12e3;M=M.filter(An=>An.kind==="bill"||An.pos.y>un||Math.hypot(An.pos.x,An.pos.z)>l.rIn(An.pos.y)-.02-$e*2.6||z()<At)}let Wt=M.length,Xn=je[at],hr=[],ur=l.kind==="heap"?Math.max(l.R+.05,l.footR+$e+.02):l.R+$e+.05,X0=Math.max(ur+3.5*$e,1.9*l.k),j0=1.1*l.k-$e,q0=$e-.3*l.k,Y0=(un,At)=>l.k<.5&&Math.abs(un)+$e>1.98*l.k-.3*At;for(let un=0;un<1500&&hr.length<ss.tableCoins;un++){let At=(z()-.5)*Math.PI,An=ur+(X0-ur)*z(),Qn=Math.cos(At)*An*(hr.length%2?1:-1),Nn=Math.sin(At)*An;if(l.table)[Qn,Nn]=l.table[hr.length];else if(Nn>j0||Nn<q0||Y0(Qn,Nn)||hr.some(Qt=>Math.hypot(Qt.x-Qn,Qt.z-Nn)<2.08*$e))continue;let Mo=new R(Qn,-.02+l.coinH*.5+.004+.012,Nn);hr.push(Mo),M.push({kind:"coin",bucket:at,out:!0,pos:Mo,quat:new Ut().setFromEuler(b.set((z()-.5)*.1,z()*Math.PI*2,(z()-.5)*.1,"XYZ")),tint:Math.floor(z()*Xn.tints.length),s:Xn.scale[0]+z()*(Xn.scale[1]-Xn.scale[0]),slot:0})}let Hc=je.map(()=>0),jd=je.map(()=>[0]);for(let un of M){un.slot=Hc[un.bucket]++;for(let At=0;At<je.length;At++)jd[At].push(Hc[At])}return{items:M,bucketCounts:Hc,prefs:jd,poked:Vt,nIn:Wt}}let ot={items:[],bucketCounts:[],prefs:[],poked:[],nIn:0},Qe=[],Ie=[],Ze=null,sn=null,kt=null,St=null;function hi(M,b){let E=M.clone(),V=E.attributes.position;for(let Q=0;Q<V.count;Q++){let z=V.getX(Q)/b,ie=b+V.getZ(Q)*.6;V.setX(Q,Math.sin(z)*ie),V.setZ(Q,Math.cos(z)*ie-b)}return E.computeVertexNormals(),E}function Ln(M){return new Cn({map:M.map,metalness:.82,roughness:.34,envMapIntensity:1.25*(d.coinEnv||1),emissive:d.coinWarm||0,emissiveMap:d.coinWarm?M.map:null})}function Pi(){for(let E of Ie)E.removeFromParent(),E.material.dispose(),E.dispose();if(kt){kt.removeFromParent();for(let E of kt.children)E.material.dispose(),E.dispose()}if(Ze&&Ze.dispose(),sn&&sn.dispose(),sn=null,Ze=ud(l.coinR,l.coinH),l.fillMode==="liquid"){Ii(),ot={items:[],bucketCounts:je.map(()=>0),prefs:je.map(()=>[0]),poked:[],nIn:0},Qe=ot.items,Td(),Ie=[];return}ot=We(),Qe=ot.items,nt=!0,Td(),Qe.length>900&&(Ze.dispose(),Ze=ud(l.coinR,l.coinH,10)),Ii(),_e.atWall&&l.kind!=="heap"&&(sn=hi(_e.billGeo,l.rIn(l.fillBottom+.3)+.012)),Ie=je.map((E,V)=>{let Q=Math.max(1,ot.bucketCounts[V]),z=E.kind==="coin"?new Sr(Ze,Ln(E),Q):new Sr(sn||_e.billGeo,new Cn({map:E.map,metalness:0,roughness:.8,envMapIntensity:.4,side:_e.look==="usd"?ii:Ft}),Q);return z.instanceMatrix.setUsage(fu),z.frustumCulled=!1,(V===at?Y:O).add(z),z});let M=new He,b=new qe;for(let E of Qe){let V=Ie[E.bucket];M.setHex(je[E.bucket].tints[E.tint]),V.setColorAt(E.slot,M),b.compose(E.pos,E.quat,new R(E.s,E.s,E.s)),V.setMatrixAt(E.slot,b)}for(let E of Ie)E.instanceColor&&(E.instanceColor.needsUpdate=!0),E.count=0}let yn=56,rr=[];function Ii(){let M=In(61),b=new He,E=new Map;kt=new qt,kt.visible=!1,rr=[];for(let V=0;V<yn;V++){let Q=_e.pickCoin(M),z=je[Q];if(!E.has(Q)){let ye=new Sr(Ze,Ln(z),yn);ye.frustumCulled=!1,ye.count=0,E.set(Q,ye),kt.add(ye)}let ie=E.get(Q),pe=ie.count++;ie.setColorAt(pe,b.setHex(z.tints[V%z.tints.length])),rr.push({mesh:ie,slot:pe,s:(z.scale[0]+z.scale[1])/2})}for(let V of kt.children)V.count=0;Y.add(kt)}let oo=new tn,sa=new Ut,Sc=new R,gt=new R,Tc=new qe,ln={show(M){kt.visible=M>0;for(let b of kt.children)b.count=0;for(let b=0;b<M;b++)rr[b].mesh.count++},at(M,b,E,V){sa.setFromEuler(oo.set(M*1.7+E*2.6,M*2.9,M*.8+E*1.9));let{mesh:Q,slot:z,s:ie}=rr[M];Q.setMatrixAt(z,Tc.compose(Sc.set(b,E,V),sa,gt.setScalar(ie))),Q.instanceMatrix.needsUpdate=!0}},Dn=96,Li=new ct,ui=new Float32Array(Dn*3),di=new Float32Array(Dn),It=new Float32Array(Dn);Li.setAttribute("position",new st(ui,3)),Li.setAttribute("aLife",new st(di,1)),Li.setAttribute("aSize",new st(It,1));let $n=new Ct({transparent:!0,depthWrite:!1,blending:Pn,uniforms:{uScale:{value:600}},vertexShader:`
      attribute float aLife; attribute float aSize;
      uniform float uScale; varying float vLife;
      void main() {
        vLife = aLife;
        vec4 mv = modelViewMatrix * vec4(position, 1.0);
        float s = aSize * (1.7 - aLife * 0.7) * step(0.001, aLife);
        gl_PointSize = s * uScale / max(0.1, -mv.z);
        gl_Position = projectionMatrix * mv;
      }`,fragmentShader:`
      varying float vLife;
      void main() {
        vec2 p = gl_PointCoord * 2.0 - 1.0;
        float r = length(p);
        float star = max(0.0, 1.0 - abs(p.x * p.y) * 6.0);
        float a = vLife * (pow(max(0.0, 1.0 - r), 1.6) + pow(star, 4.0) * 0.6);
        gl_FragColor = vec4(1.0, 0.88, 0.55, a);
      }`}),as=new Yi(Li,$n);as.frustumCulled=!1,Y.add(as);let wn=0,cn=0;function hn(M,b){let E=wn;wn=(wn+1)%Dn,ui[E*3]=M.x,ui[E*3+1]=M.y+.05,ui[E*3+2]=M.z,di[E]=1,It[E]=b!==void 0?b:.06+s()*.06,cn++,Li.attributes.position.needsUpdate=!0}function aa(M){if(cn){cn=0;for(let b=0;b<Dn;b++)di[b]>0&&(di[b]=Math.max(0,di[b]-M*2.6),di[b]>0&&cn++);Li.attributes.aLife.needsUpdate=!0}}let sr=10,Vn=new ct,lo=new Float32Array(sr*3),os=new Float32Array(sr),md=new Float32Array(sr),gd=new Float32Array(sr);Vn.setAttribute("position",new st(lo,3)),Vn.setAttribute("aLife",new st(os,1)),Vn.setAttribute("aSize",new st(md,1)),Vn.setAttribute("aRot",new st(gd,1));let vd=new Ct({transparent:!0,depthWrite:!1,blending:Pn,uniforms:{uScale:{value:600}},vertexShader:`
      attribute float aLife; attribute float aSize; attribute float aRot;
      uniform float uScale; varying float vLife; varying float vRot;
      void main() {
        vLife = aLife; vRot = aRot;
        vec4 mv = modelViewMatrix * vec4(position, 1.0);
        float k = 1.0 - aLife;
        float pop = sin(3.14159 * min(1.0, k * 1.15)); // quick bloom, soft fade
        gl_PointSize = aSize * (0.35 + pop) * uScale / max(0.1, -mv.z) * step(0.001, aLife);
        gl_Position = projectionMatrix * mv;
      }`,fragmentShader:`
      varying float vLife; varying float vRot;
      void main() {
        float c = cos(vRot), s = sin(vRot);
        vec2 p = gl_PointCoord * 2.0 - 1.0;
        p = mat2(c, -s, s, c) * p;
        float r = length(p);
        // 4 long rays on the rotated axes + 4 short diagonals + a hot core;
        // the ray term fades with radius so the cross tapers like a real glint
        float rays = max(0.0, 1.0 - abs(p.x * p.y) * 7.0) * max(0.0, 1.0 - r * 0.8);
        vec2 d = mat2(0.7071, -0.7071, 0.7071, 0.7071) * p;
        float diag = max(0.0, 1.0 - abs(d.x * d.y) * 26.0) * max(0.0, 1.0 - r * 1.15);
        float core = pow(max(0.0, 1.0 - r * 1.6), 2.2);
        float k = 1.0 - vLife;
        float glow = sin(3.14159 * min(1.0, k * 1.15));
        float a = glow * (pow(rays, 4.0) + pow(diag, 5.0) * 0.4 + core);
        vec3 col = vec3(1.35, 1.18, 0.85) * (0.7 + 0.6 * glow); // >1 \u2192 blooms
        gl_FragColor = vec4(col, a);
      }`}),xd=new Yi(Vn,vd);xd.frustumCulled=!1,Y.add(xd);let Ec=0,co=0,ho=new R;function h0(M,b){let E=Ec;Ec=(Ec+1)%sr,ho.copy(he.position).sub(M).normalize().multiplyScalar(.09),lo[E*3]=M.x+ho.x,lo[E*3+1]=M.y+.03+ho.y,lo[E*3+2]=M.z+ho.z,os[E]=1,md[E]=b!==void 0?b:.26+s()*.2,gd[E]=s()*Math.PI,co++,Vn.attributes.position.needsUpdate=!0,Vn.attributes.aRot.needsUpdate=!0,Vn.attributes.aSize.needsUpdate=!0}function u0(M){if(co){co=0;for(let b=0;b<sr;b++)os[b]>0&&(os[b]=Math.max(0,os[b]-M*1.15),os[b]>0&&co++);Vn.attributes.aLife.needsUpdate=!0}}let pi=160,ar=new ct,Dr=new Float32Array(pi*3),Ur=new Float32Array(pi),yd=new Float32Array(pi),uo=new Float32Array(pi*3),fi=new Float32Array(pi*3);ar.setAttribute("position",new st(Dr,3)),ar.setAttribute("aLife",new st(Ur,1)),ar.setAttribute("aSize",new st(yd,1)),ar.setAttribute("aCol",new st(uo,3));let _d=new Ct({transparent:!0,depthWrite:!1,blending:Yr,uniforms:{uScale:{value:600}},vertexShader:`
      attribute float aLife; attribute float aSize; attribute vec3 aCol;
      uniform float uScale;
      varying float vLife; varying vec3 vCol;
      void main() {
        vLife = aLife; vCol = aCol;
        vec4 mv = modelViewMatrix * vec4(position, 1.0);
        gl_PointSize = aSize * uScale * step(0.001, aLife) / max(0.1, -mv.z);
        gl_Position = projectionMatrix * mv;
      }`,fragmentShader:`
      varying float vLife; varying vec3 vCol;
      void main() {
        float r = length(gl_PointCoord * 2.0 - 1.0);
        float a = smoothstep(1.0, 0.72, r) * min(1.0, vLife * 2.2);
        gl_FragColor = vec4(vCol, a);
      }`}),Md=new Yi(ar,_d);Md.frustumCulled=!1,Y.add(Md);let oa=0,wc=0;function po(M,b=1){for(let E=0;E<M;E++){let V=wc;wc=(wc+1)%pi,Dr[V*3]=(s()-.5)*.6,Dr[V*3+1]=(l.dropY||l.topY)+.15+s()*.2,Dr[V*3+2]=(s()-.5)*.6,fi[V*3]=(s()-.5)*3.6,fi[V*3+1]=2+s()*2.6,fi[V*3+2]=(s()-.5)*3.6,Ur[V]=1,yd[V]=(.1+s()*.12)*b;let Q=o[E%o.length];uo[V*3]=Q[0],uo[V*3+1]=Q[1],uo[V*3+2]=Q[2]}oa=Math.min(pi,oa+M),ar.attributes.aCol.needsUpdate=!0}function d0(M){if(!oa)return;oa=0;let b=1-1.1*M;for(let E=0;E<pi;E++)Ur[E]<=0||(Ur[E]=Math.max(0,Ur[E]-M*.22),Ur[E]>0&&oa++,fi[E*3+1]-=2.4*M,fi[E*3]*=b,fi[E*3+1]*=b,fi[E*3+2]*=b,Dr[E*3]+=fi[E*3]*M+Math.sin((1-Ur[E])*9+E)*M*.35,Dr[E*3+1]+=fi[E*3+1]*M,Dr[E*3+2]+=fi[E*3+2]*M);ar.attributes.position.needsUpdate=!0,ar.attributes.aLife.needsUpdate=!0}let Ot=0,Kt=0,Di=0,fo=.03,_n=[],$t=[],Wn=new Set,bd=new qe,Ac=new R,Sd=new R,Nr=new Ut;function or(M,b,E,V,Q,z){Ac.set(b,E,V),Sd.setScalar(Math.max(1e-4,z)),bd.compose(Ac,Q,Sd),Ie[M.bucket].setMatrixAt(M.slot,bd)}function mo(M){let b=Qe[M];or(b,b.pos.x,b.pos.y,b.pos.z,b.quat,b.s)}function Rc(){for(let M=0;M<Ie.length;M++)Ie[M].count=ot.prefs[M][Ot];Cc(Ot-_n.length)}function Td(){if(St){for(let pe of[St,St.userData.cap])pe.removeFromParent(),pe.geometry.dispose(),pe.material.dispose();St=null}if(l.kind==="heap"||!Qe.length||l.rIn(l.fillBottom+.05)<.3)return;let M=[];for(let pe=0;pe<=12;pe++){let ye=l.fillBottom+(l.fillTop-l.fillBottom)*(pe/12);M.push(new ge(Math.max(.02,l.rIn(ye)-l.coinR*1.5),ye))}let b=new Rn(M,24),E=b.attributes.position,V=b.attributes.uv;for(let pe=0;pe<E.count;pe++)V.setXY(pe,.5-E.getX(pe)/l.R/2,(E.getY(pe)+.05)/(l.fillTop+.09));let Q=new Ht({map:Gt().texture,side:Ft}),z={value:0};Q.onBeforeCompile=pe=>{pe.uniforms.uTop=z,pe.vertexShader=pe.vertexShader.replace("void main() {",`varying float vUp;
void main() {
 vUp = position.y;`),pe.fragmentShader=pe.fragmentShader.replace("void main() {",`varying float vUp; uniform float uTop;
void main() {
 if (vUp > uTop) discard;`)},St=new et(b,Q),St.userData.top=z,St.userData.radius=pe=>Math.max(.02,l.rIn(pe)-l.coinR*1.5);let ie=new et(new Er(1,24),new Ht({map:vt.texture,color:Q.color}));ie.rotation.x=-Math.PI/2,ie.visible=!1,St.userData.cap=ie,O.add(ie),St.visible=!1,O.add(St)}function Cc(M){if(!St)return;let b=M>12?Qe[Math.min(ot.nIn,M)-1].pos.y-.07:0;St.visible=b>l.fillBottom,St.userData.top.value=b;let E=St.userData.cap;E.visible=St.visible,E.position.y=b,E.scale.setScalar(St.userData.radius(b))}function p0(){return new Ut().setFromEuler(new tn(s()*Math.PI*2,s()*Math.PI*2,s()*Math.PI*2))}let Pc=0;function f0(M){let b=Qe[M],E;if(b.out){let z=Math.atan2(b.pos.z,b.pos.x)+(s()-.5)*.5,ie=Math.max(l.R+.2,Math.hypot(b.pos.x,b.pos.z))+s()*.1;E=new R(Math.cos(z)*ie,(l.dropY||l.topY)+.25+s()*.35,Math.sin(z)*ie)}else{let z=Math.max(.03,l.mouthR*.42),ie=Pc*2.39996,pe=Math.sqrt((Pc%9+.5)/9)*z;Pc++,E=new R(Math.cos(ie)*pe,(l.dropY||l.topY)+.2+s()*.32,Math.sin(ie)*pe)}let V=Math.sqrt(2*Math.max(.15,E.y-b.pos.y)/ss.gravity),Q=new R(s()-.5,s()-.5,s()-.5).normalize();_n.push({i:M,t:0,dur:V,from:E,q0:p0(),axis:Q,w:4+s()*7,sparked:!1}),or(b,E.x,E.y,E.z,Nr.copy(b.quat),b.s*.9)}function Ed(M){return M>=199.95?Qe.length:M<=0?0:Math.max(1,Math.round(ot.nIn*M/200))}function m0(M){return ot.nIn?Math.min(200,M/ot.nIn*200):0}let Pt=null,Ui=[],Un=[],Ni=new et(new Nt(1,1),new Ht({map:nn(128,128,M=>{let b=M.createRadialGradient(64,64,4,64,64,63);b.addColorStop(0,"rgba(255,205,110,0.75)"),b.addColorStop(.4,"rgba(255,190,90,0.28)"),b.addColorStop(1,"rgba(255,190,90,0)"),M.fillStyle=b,M.fillRect(0,0,128,128)}),transparent:!0,depthWrite:!1,blending:Pn,toneMapped:!1}));Ni.visible=!1,Y.add(Ni);function wd(M){Ni.visible=M>.01,Ni.material.opacity=M,Ni.material.color.setHex(d.glow||16777215),Ni.scale.setScalar(4.4*l.k),Ni.position.set(0,1.1*l.k,-.45*l.k)}let Ic={level(M){if(v){v.setLevel(M*100);return}let b=Math.round(ot.nIn*M);for(let E=0;E<Ie.length;E++)E!==at&&(Ie[E].count=ot.prefs[E][b]);Cc(b)}};function Ad(M){if(!Ie.length)return;let b=Ie[at];b.count=M>0?ot.bucketCounts[at]:0;for(let E=ot.nIn;E<Qe.length;E++){let V=Qe[E];or(V,V.pos.x,V.pos.y,V.pos.z,V.quat,V.s*(M>0?M:1))}b.instanceMatrix.needsUpdate=!0}function g0(){let M=Ui.shift(),b=li(I);Kt=0,Ot=0,Di=0,L=0,_n.length=0,$t.length=0,Wn.clear(),w=null,y=0,S=0,cr.clear(),Ic.level(1),v&&(v.pour(!1),v.calm());let E=r?Hm:l.change==="shut"&&Ue?nd:B&&l.change==="spill"?rd:B&&l.change==="pour"?ed:v&&d.bar?sd:td;Pt={n:M,first:I,t:0,landed:0,arrived:!1,rainAt:-1,table:1,co:E({k:l.k,rim:l.rim,chute:l.chute,hinge:Ue,press:Ve,live:O,next:T,lid:k,bag:B,money:Ic,stream:ln,spot:b,copy:{put:(V,Q,z,ie,pe)=>{(!Pt||!Pt.landed)&&En(b.slot,V,Q,z,ie,pe)},hide:()=>Ci(b.slot)},glow:wd,shade:Me})}}function Rd(M){let b=li(M);En(b.slot,b.x,b.y,b.z,b.scale,b.turn),b.over&&(Un=[...Un.filter(E=>E.slot!==b.slot),{...b,t:0}]),Pt.landed++,I++,N=Math.max(0,N-1),hn(Ac.set(b.x,b.y+.5*l.k,b.z),.09*Math.max(.5,l.k)),h.clink(),t({type:"event",kind:"rolloverDone",jarPct:0})}function v0(M){let b=Un.length;if(Un=Un.filter(z=>{z.t+=M;let ie=Math.min(1,z.t/.45);return ie<1?En(z.slot,z.x,z.y+ie*.25*l.k,z.z,z.scale*(1-ie*ie),z.turn):Ci(z.slot),ie<1}),!Pt&&b&&!Un.length&&ir(),!Pt)return;let E=Pt;E.t+=M;let V=E.co.update(E.t);if(E.table>0){let z=1-ls((E.t-.45)/.4);E.table=z,Ad(z)}if(V.done&&E.landed===0&&Rd(E.first),V.arrived&&(E.arrived=!0),!E.arrived||E.landed===0)return;let Q=E.n-1;if(Q>0){E.rainAt<0&&(E.rainAt=E.t);let z=r?0:Math.min(.4,1.5/Q),ie=v&&d.bar,pe=r?.01:ie?.55:.3,ye=E.t-E.rainAt;for(let me=E.landed-1;me<Q;me++){let we=(ye-me*z)/pe;if(we<0)break;if(we>=1){Rd(E.first+1+me);continue}let Le=li(E.first+1+me);if(!Un.some(rt=>rt.slot===Le.slot))if(ie){let rt=yc(Le,l.k,{x:Le.side*.2*l.k,z:-1.15*l.k,scale:Le.scale,clear:l.R+ut.r+.06*l.k},1-(1-we)**2);En(Le.slot,rt.x,Le.y,rt.z,rt.scale,Le.turn*we)}else En(Le.slot,Le.x,Le.y+(1-we*we)*1.3*l.k,Le.z,Le.scale,Le.turn)}if(!r&&!v){let me=l.k,we=(l.dropY||l.topY)+1.6*me,Le=l.fillBottom+.05,rt=l.kind==="heap"?.42:Math.max(.04,l.mouthR*.7);for(let $e=0;$e<yn;$e++){let Tt=($e/yn+ye*1.3)%1,Vt=ye-Tt/1.3>0;ln.at($e,($e*37%23/11-1)*rt,Vt?we+(Le-we)*Tt*Tt:-99,($e*53%19/9-1)*rt)}ln.show(yn)}else if(!r){let me=Q*z,we=Math.max(0,ye-rs)/(me-rs),Le=Math.max(1,Math.min(Q,Math.floor(me/.4)));v.pour(ye<me),v.setExcite(.7),Ic.level(ye<me&&we?ls(we*Le%1)*.99+.01:0)}if(E.landed<E.n)return}Lc(),Ui.length?la(H()):x0()}function Lc(){Pt&&(Pt.co.cancel(),Pt=null,v&&v.pour(!1),ln.show(0),Ad(0),us=!1,Dc(),xn&&(Gn(),lr()))}function x0(){let M=Math.max(0,F);F=-1,r?ca(M):la(M)}function Dc(){for(let M=0;M<ut.capacity+rn;M++){if(Un.some(E=>E.slot===M))continue;if(M>=Kn()){Ci(M);continue}let b=li(M);En(M,b.x,b.y,b.z,b.scale,b.turn)}ir()}function Uc(){if(!Pt&&N===0)return null;let M=Math.max(0,F);return I+=N,N=0,Ui.length=0,F=-1,Un=[],Lc(),Dc(),L=M,M}function y0(M){Kt=Math.max(0,Math.min(Qe.length,M));for(let b=$t.length-1;b>=0;b--)$t[b].i<Kt&&(mo($t[b].i),$t.splice(b,1));for(let b of Array.from(Wn))b<Kt&&(Wn.delete(b),mo(b));for(let b of Ie)b.instanceMatrix.needsUpdate=!0;if(Kt>Ot){let b=Kt-Ot,E=gn.clamp(2.2+(l.liters||2)*.55,4.4,9),V=gn.clamp(.4+b*.028,.7,E);fo=Math.max(.0015,V/b),Di=fo}else if(Kt<Ot){let b=new Set(_n.map(z=>z.i)),E=new Set($t.map(z=>z.i)),V=Math.min(.022,1.4/Math.max(1,Ot-Kt)),Q=0;for(let z=Ot-1;z>=Kt;z--)b.has(z)||E.has(z)||Wn.has(z)||($t.push({i:z,t:-Q}),Q+=V)}}let ls=M=>M<=0?0:M>=1?1:M*M*(3-2*M),_0=.26;function M0(M){M=gn.clamp(M,0,100),S=M;let b=Math.abs(M-y);if(v&&M<=y&&v.pour(!1),b<.01){w=null;return}let E=r?.3:gn.clamp(.6+b*.03,.7,3);w={from:y,to:M,t:0,dur:E},M>y&&(v&&(w.t=-v.landsIn),v&&(v.setExcite(Math.min(1,.45+b/60)),v.pour(!0)),h.pour(E))}function la(M){L=M,l.fillMode==="liquid"?M0(M):y0(Ed(M))}function ca(M){if(l.fillMode!=="liquid"){A0(M);return}M=gn.clamp(M||0,0,100),L=M,w=null,y=M,S=M,v&&(v.setLevel(M),v.pour(!1)),us=M>=100&&N>0,cr.clear();for(let b of kc)M>=b&&cr.add(b)}let Cd=()=>l.fillMode==="liquid"?y:m0(Od()),Pd=()=>l.kind==="heap"?.115:l.coinR+.01;function b0(M){let b=!1;if(Ot<Kt){for(Di+=M;Di>=fo&&Ot<Kt;)Di-=fo,f0(Ot++);Rc(),b=!0}else Di=0;for(let V=_n.length-1;V>=0;V--){let Q=_n[V],z=Qe[Q.i];if(Q.t+=M,b=!0,Q.t<Q.dur){let ie=Q.t/Q.dur,pe=Math.max(z.pos.y,Q.from.y-.5*ss.gravity*Q.t*Q.t),ye=ls(Math.min(1,ie/.85)),me=Q.from.x+(z.pos.x-Q.from.x)*ye,we=Q.from.z+(z.pos.z-Q.from.z)*ye;if(!z.out){let Le=z.kind==="coin"?Pd():.27,rt=Math.hypot(me,we),$e=Math.max(.02,l.rIn(pe)-.03-Le);if(rt>$e){let Tt=$e/rt;me*=Tt,we*=Tt}}Nr.setFromAxisAngle(Q.axis,Q.w*Q.t).premultiply(Q.q0),Nr.slerp(z.quat,ls((ie-.5)/.45)),or(z,me,pe,we,Nr,z.s)}else{Q.sparked||(Q.sparked=!0,hn(z.pos),h.clink());let ie=Q.t-Q.dur;if(ie<_0){let pe=z.pos.y+.04*Math.exp(-ie*10)*Math.abs(Math.sin(ie*24));or(z,z.pos.x,pe,z.pos.z,z.quat,z.s)}else mo(Q.i),_n.splice(V,1),Q.i>=Kt&&$t.push({i:Q.i,t:0})}}for(let V=$t.length-1;V>=0;V--){let Q=$t[V];if(Q.t+=M,Q.t<0)continue;b=!0;let z=Qe[Q.i],ie=Math.min(1,Q.t/.38),pe=z.pos.y+ie*ie*(l.topY*.3+.35),ye=z.pos.x,me=z.pos.z;if(!z.out){let we=(z.kind==="coin"?Pd():.27)*(1-ie),Le=Math.hypot(ye,me),rt=Math.max(.02,l.rIn(Math.min(l.topY-.05,pe))-.02-we);if(Le>rt){let $e=rt/Le;ye*=$e,me*=$e}}or(z,ye,pe,me,z.quat,z.s*(1-ie)),ie>=1&&($t.splice(V,1),Wn.add(Q.i))}let E=!1;for(;Ot>0&&Wn.has(Ot-1);)Wn.delete(Ot-1),Ot--,E=!0;if(E&&(Rc(),b=!0),b){Cc(Ot-_n.length-$t.length);for(let V of Ie)V.instanceMatrix.needsUpdate=!0}return b}let go=0,ha=Math.PI/2-11*Math.PI/180,ua=1,Fr=8,Nc=-10,vo=1,Fi=new Map,da=0,cs=ne.domElement;cs.addEventListener("pointerdown",M=>{if(cs.setPointerCapture(M.pointerId),Fi.set(M.pointerId,{x:M.clientX,y:M.clientY}),Fi.size===2){let[b,E]=[...Fi.values()];da=Math.hypot(b.x-E.x,b.y-E.y)}h.unlock()}),cs.addEventListener("pointermove",M=>{let b=Fi.get(M.pointerId);if(b&&(Nc=mi,Fi.size===1&&(go-=(M.clientX-b.x)*.005,ha=gn.clamp(ha-(M.clientY-b.y)*.004,.92,1.47),Ld()),b.x=M.clientX,b.y=M.clientY,Fi.size===2)){let[E,V]=[...Fi.values()],Q=Math.hypot(E.x-V.x,E.y-V.y);da>0&&(ua=gn.clamp(ua*da/Q,.5,1.5)),da=Q}});let Id=M=>{Fi.delete(M.pointerId),da=0};cs.addEventListener("pointerup",Id),cs.addEventListener("pointercancel",Id),cs.addEventListener("wheel",M=>{M.preventDefault(),Nc=mi,ua=gn.clamp(ua*(1+M.deltaY*.0012),.5,1.5)},{passive:!1});function Ld(){go=gn.clamp(go,-d.orbit,d.orbit),ha=Math.max(ha,1.12)}function S0(M){let b=M-Nc>3&&Fi.size===0;vo+=((b&&!r?1:0)-vo)*.02;let E=r?1:ls(Math.min(1,M/1.7)),V=go-.2*(1-E)+Math.sin(M*.3)*.055*vo,Q=ha+Math.sin(M*.21)*.012*vo,z=Fr*ua*(1+.08*(1-E));he.position.set(se.x+z*Math.sin(Q)*Math.sin(V),se.y+z*Math.cos(Q),se.z+z*Math.sin(Q)*Math.cos(V)),he.lookAt(se),D&&D.position.copy(he.position),Be.position.set(Math.sin(V+.55)*4,5.5,Math.cos(V+.55)*4),Je.position.set(Math.sin(V+Math.PI-.5)*4,3.5,Math.cos(V+Math.PI-.5)*4)}function Dd(M){return M!=="low"}let Fc=Dd(j),Ud=n0(ne),hs=!0;function T0(){hs=!1;let M=[T,Ni,kt,k,B,...X,St,St&&St.userData.cap,...v?v.late:[]].filter(E=>E&&!E.visible),b=[...kt.children,...Ie,...ht.map(E=>E.mesh)].filter(E=>!E.count);for(let E of M)E.visible=!0;for(let E of b)E.count=1;Nd();for(let E of M)E.visible=!1;for(let E of b)E.count=0}function Nd(){if(hs&&T0(),!Fc){ne.setRenderTarget(null),ne.render(Y,he);return}Ud.render(Y,he,d.bloom)}function lr(){let M=e.clientWidth,b=e.clientHeight;if(!M||!b)return;ne.setSize(M,b),he.aspect=M/b,he.fov=M<b*.75?42:36,he.updateProjectionMatrix();let E=b*ne.getPixelRatio()*.5/Math.tan(he.fov*Math.PI/360);if($n.uniforms.uScale.value=E,vd.uniforms.uScale.value=E,_d.uniforms.uScale.value=E,v)for(let Xn of v.pointMaterials)Xn.uniforms.uScale.value=E;let V=x.top+6,Q=x.bottom+24,z=Math.max(.3,(b-V-Q)/b),ie=3.3*l.k,pe=1.155*l.k,ye=ie/z;Fr=ye/(2*Math.tan(he.fov*Math.PI/360));let me=(V+(b-V-Q)/2)/b;se.y=pe+(me-.5)*ye;let we=Math.max(.2,(M-(x.left||0)-(x.right||0))/b),Le=Nm(we,_t);Le!==_t&&(_t=Le,Pt?xn=!0:ut&&Gn());let rt=ut?ut.halfWidth+.06*l.k:l.R*2.1+.4,$e=Math.tan(he.fov*Math.PI/360)*we*Fr;$e<rt&&(Fr*=rt/$e,se.y=pe+(me-.5)*ye*(rt/$e));let Tt=x.right||0,Vt=x.left||0,Wt=(Vt+(M-Vt-Tt)/2)/M;he.projectionMatrix.elements[8]=2*(.5-Wt),Ce(),Ud.resize()}addEventListener("resize",lr);function E0(){Fe(),nt=!0,Ne&&ot.nIn&&l.kind!=="heap"&&Bt(),hs=!0}ne.domElement.addEventListener("webglcontextrestored",E0);let mi=0,Bc=performance.now(),Oc=1/60,zc=0,Fd=.5,us=!1,Bd=-1,kc=[25,50,75,100,125,150,175],cr=new Set,w0=new tn;function Od(){let M=0;for(let b of $t)b.t>=0&&M++;return Math.max(0,Ot-_n.length-M-Wn.size)}let zd=!1,kd=()=>{let M=performance.now(),b=Math.min(.05,(M-Bc)/1e3);if(Bc=M,mi+=b,b0(b),v0(b),Hd()&&C0(),aa(b),u0(b),d0(b),v){if(w){w.t+=b;let ie=Math.max(0,Math.min(1,w.t/w.dur));y=w.from+(w.to-w.from)*ls(ie),v.setLevel(y),ie>=1?w=null:w.dur-w.t<.15&&v.pour(!1)}v.update(b,mi)}let E=Od(),V=Cd(),Q=Math.max(0,Math.min(1,(V/H()-.75)/.25));if(Pt||wd(.8*Math.min(1,(Bd-mi)/2)),zc+=b,zc>Fd&&!r&&(zc=0,Fd=(.25+s()*.6)*(1-.62*Q),E>8)){let ie=s()<.6?Math.floor(E*(.8+s()*.2)):Math.floor(s()*E);s()<.6?h0(Qe[ie].pos):hn(Qe[ie].pos,.045+s()*.05)}if(!r)for(let ie of ot.poked){if(ie>=Ot||Wn.has(ie))continue;let pe=!1;for(let me of _n)if(me.i===ie){pe=!0;break}if(!pe){for(let me of $t)if(me.i===ie){pe=!0;break}}if(pe)continue;let ye=Qe[ie];Nr.setFromEuler(w0.set(Math.sin(mi*1.1+ie)*.05,0,Math.sin(mi*.8+ie*2.1)*.06)),Nr.multiply(ye.quat),or(ye,ye.pos.x,ye.pos.y,ye.pos.z,Nr,ye.s),Ie[ye.bucket].instanceMatrix.needsUpdate=!0}for(let ie of kc){if(ie>=H()||Pt)break;V>=ie&&V<H()-.1&&!cr.has(ie)?(cr.add(ie),r||po(45,.7),h.blip(),t({type:"event",kind:"milestone",jarPct:ie/H()})):V<ie-8&&cr.delete(ie)}let z=l.fillMode==="liquid"?y>=99.9&&!w:Qe.length>0&&E===Qe.length;!Pt&&z&&Ui.length&&!us?(us=!0,r||po(pi,Math.max(.6,l.k)),h.chime(),t({type:"event",kind:"vesselFull",jarPct:1}),g0()):!Pt&&V<H()*.95&&(us=!1),_&&_.userData.tick&&!r&&_.userData.tick(mi),S0(mi),Nd(),zd||(zd=!0,i.drawn()),Oc+=(b-Oc)*.05};function A0(M){M=gn.clamp(M||0,0,200),L=M,_n.length=0,$t.length=0,Wn.clear(),Di=0;for(let b=0;b<Qe.length;b++)mo(b);Kt=Ed(M),Ot=Kt,Rc();for(let b of Ie)b.instanceMatrix.needsUpdate=!0;us=Kt===Qe.length&&Qe.length>0&&N>0,cr.clear();for(let b of kc)M>=b&&cr.add(b)}function xo(){return Pt||N>0?Math.max(0,F):L}function yo(M,b={}){let E=to.find(ie=>ie.key===M);if(!E)return;let V=Uc(),z=(b.pct!==void 0?b.pct:V!==null?V:xo())/H();u=E,l=Gu(E),_n.length=0,$t.length=0,Wn.clear(),Ot=0,Kt=0,Di=0,w=null,Pe(),ee(),Pi(),lr(),Gn(),lr(),ca(z*H())}function R0(M){let b=Uc(),E=b!==null?b:xo();d=M,_n.length=0,$t.length=0,Wn.clear(),Ot=0,Kt=0,Di=0,Pe(),ee(),Pi(),A(),Gn(),Ld(),lr(),ca(E)}let ds={},Hd=()=>!Pt&&!N;function Gd(M,b,E,V){if(!b.knows(E))return;delete ds[M];let Q=!1;b.want(E,z=>{Q&&!Hd()?ds[M]=()=>V(z):V(z)},()=>t({type:"error",message:`${M} '${E}' could not be loaded, trying again`,fatal:!1})),Q=!0}function C0(){for(let M of Object.keys(ds)){let b=ds[M];delete ds[M],b()}}let Vd=M=>Gd("scene",ro,M,b=>{b!==d&&R0(b)}),Wd=M=>Gd("vessel",so,M,()=>{M!==u.key&&yo(M)});function P0(){let M=0,b=0,E=0,V=0,Q=0;Ie.forEach((ie,pe)=>{let ye=ie.instanceMatrix.array;for(let me=0;me<ie.count;me++){if(Math.hypot(ye[me*16],ye[me*16+1],ye[me*16+2])<.001)continue;if(pe===at){E++;continue}M++;let we=ye[me*16+13],Le=Math.hypot(ye[me*16+12],ye[me*16+14])/l.k;b=Math.max(b,we),Le<.2&&(V=Math.max(V,we)),Le>.45&&(Q=Math.max(Q,we))}}),St&&St.visible&&(b=Math.max(b,St.userData.top.value)),v&&(b=v.drawn.top);let z=ie=>Math.max(0,(ie-l.fillBottom)/(l.fillTop-l.fillBottom));return{coins:M,table:E,height:z(b),middle:z(V),edge:z(Q),beer:v?z(v.drawn.beer):0}}function I0(){let M=new qr,b=new R,E=new R,V=-9;return O.updateMatrixWorld(!0),Ie.forEach((Q,z)=>{if(z!==at)for(let ie=0;ie<Q.count;ie+=2){let[pe,ye,me]=Q.instanceMatrix.array.subarray(ie*16+12,ie*16+15),we=Math.hypot(pe,me);if(we<l.coinR)continue;M.set(b.set(0,ye,0),E.set(pe/we,0,me/we));let Le=M.intersectObject(P[0])[0];Le&&(V=Math.max(V,(we+l.coinR-Le.distance)/l.coinR))}}),V}function L0(){let M=[],b=new qr,E=new R,V=new R(0,-1,0);return Y.updateMatrixWorld(!0),_.traverseVisible(Q=>{Q.isMesh&&![].concat(Q.material)[0].transparent&&M.push(Q)}),Qe.filter(Q=>Q.out).map(({pos:{x:Q,z}})=>{let ie=0;for(let ye=0;ye<40;ye++){let me=l.coinR*Math.sqrt((ye+.5)/40),we=ye*2.39996;b.set(E.set(Q+Math.cos(we)*me,.1,z+Math.sin(we)*me),V);let Le=b.intersectObjects(M,!1)[0];(!Le||Math.abs(Le.point.y+.02)>.03)&&ie++}let pe=Math.abs(E.set(Q+Math.sign(Q)*l.coinR,0,z).project(he).x);return{x:Q,z,r:l.coinR,k:l.k,off:ie/40,side:pe}})}function D0(){if(l.kind==="heap")return null;O.updateMatrixWorld(!0);let M=P[0].geometry,b=e.clientWidth,E=e.clientHeight,V={left:[],right:[]},Q=(pe,ye)=>{let me=new R(pe,ye,0).project(he);return[(me.x*.5+.5)*b,(.5-me.y*.5)*E]},z=M.attributes.position,ie=[];for(let pe=0;pe<M.parameters.points.length;pe++)ie.push([Math.hypot(z.getX(pe),z.getZ(pe)),z.getY(pe)]);for(let pe=1;pe<ie.length&&ie[pe-1][1]<l.topY*.985;pe++){let[ye,me]=ie[pe-1],[we,Le]=ie[pe],rt=Math.hypot(we-ye,Le-me)||1,$e=(Le-me)/rt,Tt=(ye-we)/rt;if(!($e<.5))for(let Vt=0,Wt=Math.max(1,Math.round(rt/l.topY*20));Vt<Wt;Vt++){let Xn=(Vt+.5)/Wt,hr=ye+(we-ye)*Xn,ur=me+(Le-me)*Xn;ur<l.topY*.05||l.clip&&ur>l.topY*.7||(V.left.push([...Q(-hr,ur),-$e,-Tt]),V.right.push([...Q(hr,ur),$e,-Tt]))}}if(l.handle){let pe=l.topY*.3,ye=l.R-pe*Math.cos(1.4)-.02;V.handle=[-1.1,-.8,-.4,0,.4,.8,1.1].map(me=>[...Q(ye+Math.cos(me)*(pe+.042),l.topY*.5+Math.sin(me)*(pe+.042)),Math.cos(me),-Math.sin(me)]),V.right=V.right.filter(me=>V.handle.every(we=>Math.abs(we[1]-me[1])>14))}return V}function U0(){if(!(l.rim||l.chute)||!B||!B.visible)return null;O.updateMatrixWorld(!0);let M=new R,b={x:0,y:99,z:0},E=l.rim?l.rim[1]:l.topY,V=l.outline||Array.from({length:63},(ye,me)=>[Math.cos(me/10)*l.rim[0],Math.sin(me/10)*l.rim[0]]);for(let[ye,me]of V)M.set(ye,E,me).applyMatrix4(O.matrixWorld),M.y<b.y&&Object.assign(b,{x:M.x,y:M.y,z:M.z});let Q=l.outline?l.heap.floor:E*.97;B.geometry.computeBoundingBox();let z=B.position,ie=B.geometry.boundingBox,pe=[];for(let ye of kt.visible?kt.children:[])for(let me=0;me<ye.count;me++){let[we,Le,rt]=ye.instanceMatrix.array.slice(me*16+12,me*16+15);Le>-9&&pe.push({x:we,y:Le,z:rt,buried:O.worldToLocal(new R(we,Le,rt)).y<Q})}return{coins:pe,low:b,bag:{x:z.x,z:z.z,top:z.y+ie.max.y*B.scale.y,r:.45*B.scale.x},kinds:kt.children.filter(ye=>kt.visible&&ye.count).length}}function N0(){if(!B)return 9;O.updateMatrixWorld(!0);let b=(l.outline||Array.from({length:24},(z,ie)=>[Math.cos(ie/24*6.283)*l.footR,Math.sin(ie/24*6.283)*l.footR])).flatMap(([z,ie])=>[.02,l.topY*.5,l.topY].map(pe=>new R(z,pe,ie).applyMatrix4(O.matrixWorld)));B.geometry.computeBoundingBox();let E=B.geometry.boundingBox.max.y,V=Xd().map(z=>({...z,r:z.r*.92,top:.6*l.k}));B.visible&&V.push({x:B.position.x,z:B.position.z,r:.45*B.scale.x,top:E*B.scale.y});let Q=9;for(let z of V)for(let ie of b)ie.y<z.top&&(Q=Math.min(Q,Math.hypot(ie.x-z.x,ie.z-z.z)-z.r));return Q}function F0(){if(!Ne)return null;let M=new Uint8Array(256*256*4),b=[0,0,0];ne.readRenderTargetPixels(Ne,0,0,256,256,M);for(let E=0;E<M.length;E+=4)for(let V=0;V<3;V++)b[V]+=M[E+V];return b.map(E=>+(E/65536).toFixed(1))}function B0(){let M=ht.length?ht[0].mesh.instanceMatrix.array:[];return[0,1].map(b=>Math.hypot(M[(ut.capacity+b)*16]||0,M[(ut.capacity+b)*16+2]||0)).map(b=>b>.001?b:0)}function Xd(){let M=ht[ht.length-1],b=[];for(let E=0;M&&E<M.mesh.count;E++){let V=M.mesh.instanceMatrix.array.subarray(E*16,E*16+16);V[13]>-10&&b.push({x:V[12]/l.k,z:V[14]/l.k,r:ut.r/ut.scale*Math.hypot(V[0],V[1],V[2])/l.k})}return b}function O0(){let M=ht[ht.length-1];if(!M)return Kn();let b=0;for(let E=0;E<M.mesh.count;E++)M.mesh.instanceMatrix.array[E*16+13]>-10&&b++;return b}let _o=!1;function z0(M){h.tada(),r||po((+M.deltaPct||0)>=.1?70:30,.7);let b=$(M.jarPctAfter),E=Math.max(0,Math.floor(M.rollovers||0));E>0?(N+=E,F=b,Ui.length>=2?(Ui[Ui.length-1]+=E,t({type:"event",kind:"vesselFull",jarPct:1})):Ui.push(E),Pt||la(H())):N>0||Pt?F=b:la(b)}function k0(M,b){N=0,Ui.length=0,F=-1,Un=[],Lc(),I=Math.max(0,Math.floor(M.bankedJars||0)),Dc();let E=$(M.jarPct);b?ca(E):la(E)}function H0(M){if(M.insets&&(x={top:0,bottom:0,...M.insets},lr()),M.theme!==void 0){let b=Pr.find(E=>E.key===M.theme);b&&W(b)}if(M.sound!==void 0&&h.setCoins(!!M.sound),M.tipSound!==void 0&&h.setFanfare(!!M.tipSound),M.quality!==void 0&&(hs=!0,j=M.quality,Fc=Dd(j),K(),ne.getPixelRatio()!==re()&&(ne.setPixelRatio(re()),lr())),M.notes!==void 0&&!!M.notes!==p&&(p=!!M.notes,yo(u.key)),M.money!==void 0||M.currency!==void 0){M.money!==void 0&&(f=M.money),M.currency!==void 0&&(g=M.currency);let b=hd(f,g);if(b!==_e.look){let E=_e;_e=dd(b,ss),pt(),yo(u.key),E.dispose()}}if(M.drink!==void 0){let b=ao(M.drink).key;if(b!==m&&(m=b,l.fillMode==="liquid")){let E=Uc();Pe(),Gn(),E!==null?ca(E):w&&w.to>w.from&&(v.pour(!0,w.t>=0),v.setExcite(.6)),lr()}}M.vessel!==void 0&&Wd(M.vessel),M.scene!==void 0&&Vd(M.scene)}function G0(M){M=!!M,M!==_o&&(_o=M,_o?ne.setAnimationLoop(null):(Bc=performance.now(),ne.setAnimationLoop(kd)))}function V0(){r||po(pi),h.chime(),Bd=mi+2}let W0=$(i.state&&i.state.jarPct);return yo(u.key,{pct:W0}),ne.setAnimationLoop(kd),i.ready(),Wd(n.vessel),Vd(n.scene),{applyTip:z0,syncState:k0,setConfig:H0,setPaused:G0,celebrate:V0,jarPct:()=>gn.clamp(xo()/H(),0,1),perf:()=>({fps:_o?0:Math.round(1/Oc),quality:Fc?"high":"low"}),debug:()=>({banked:I,pending:N,changing:!!Pt,level:Cd()/H(),asked:xo()/H(),shelf:{cls:ut.cls,capacity:ut.capacity,shown:O0(),stale:xn,spare:B0()},changeTime:Pt?Pt.t:0,places:[O,T].map(M=>M.visible&&{x:M.position.x/l.k,y:M.position.y/l.k}),distance:Fr,shades:{spot:X.length?_.userData.shade.material.opacity:1,glasses:X.map(M=>M.visible&&{x:M.position.x-_.userData.shade.position.x*M.scale.x,a:M.material.opacity})},copies:Xd(),radius:l.R/l.k,jet:v&&v.jetEnd!==null?(v.jetEnd-l.fillBottom)/(l.fillTop-l.fillBottom):null,get drawn(){return P0()},get picture(){return F0()},get outside(){return I0()},get around(){return L0()},get pour(){return U0()},get clear(){return N0()},lid:Ue?Ue.shut:0,heap:Ie.length?Ie[0].scale.y:1,due:Object.keys(ds),get inAir(){return _n.filter(M=>!Qe[M.i].out).map(({i:M})=>{let b=Qe[M],E=Ie[b.bucket].instanceMatrix.array,V=b.slot*16;return{i:M,x:E[V+12],y:E[V+13],z:E[V+14]}})},get table(){return{r:l.coinR,foot:l.kind==="heap"?l.footR:l.R,rim:l.topY,outline:l.outline||Array.from({length:24},(M,b)=>[Math.cos(b*Math.PI/12)*l.R,Math.sin(b*Math.PI/12)*l.R]),coins:Qe.filter(M=>M.out).map(M=>[M.pos.x,M.pos.z])}},get framed(){return Ee()},get edge(){return D0()},get hidden(){return ke()},atRest:!Pt&&!Un.length&&Ot===Kt&&!_n.length&&!$t.length&&!w,stray:[O.position.lengthSq()>1e-9&&"vessel moved",O.scale.x!==1&&"vessel scaled",!O.visible&&"vessel hidden",Math.abs(O.rotation.x)+Math.abs(O.rotation.y)+Math.abs(O.rotation.z)>1e-6&&"vessel tilted",T.visible&&"twin",Ue&&Ue.shut&&"lid not open",Ie.some(M=>M.scale.y!==1)&&"heap pressed",k&&k.visible&&"lid",B&&B.visible&&"bag",kt.visible&&"falling coins",v&&v.pouring&&"falling beer",Ni.visible&&"glow",X.some(M=>M.visible)&&"travelling shadow",X.length&&_.userData.shade.material.opacity!==1&&"no shadow"].filter(Boolean),scene:d.key,sceneSize:ue(),sharpness:ne.getPixelRatio(),vessel:l.key,money:_e.look,pieces:Qe.length,notes:Qe.filter(M=>je[M.bucket].kind==="bill").length,inside:ot.nIn,gpu:{textures:ne.info.memory.textures,geometries:ne.info.memory.geometries,programs:ne.info.programs.length}})}}var Oe={jarW:.54,wall:.022,bodyTop:.78,shoulderEnd:.88,neckTop:.965,coinR:.036,fillTop:.82,billRatio:.12,edgeRatio:.08,gravity:20,dprMax:2},pd={copper:{base:"#c07a45",dark:"#8a4f24",lite:"#e6a670",ink:"rgba(74,40,14,0.8)"},gold:{base:"#d9a94e",dark:"#997026",lite:"#f2d183",ink:"rgba(90,62,16,0.8)"},silver:{base:"#cdd2d7",dark:"#868f98",lite:"#f0f3f6",ink:"rgba(62,70,78,0.8)"}},oy=[{numeral:"5",ring:"copper",center:null,scale:.82},{numeral:"50",ring:"gold",center:null,scale:.94},{numeral:"1",ring:"gold",center:"silver",scale:.92},{numeral:"2",ring:"silver",center:"gold",scale:1}],ly=["copper","gold","silver"],r0=[{n:"5",bg:"#bcc0c5",dk:"#565b61",band:"#dfe2e6"},{n:"10",bg:"#d89b94",dk:"#8a4a44",band:"#eecfcb"},{n:"20",bg:"#92aed6",dk:"#40608c",band:"#d3e0f0"},{n:"50",bg:"#e0a95e",dk:"#8f6222",band:"#f2ddb4"}];function s0(i){let{host:e,emit:t}=i,n=i.config||{},r=!!i.reduced,s=In(20260703),a=Pr.find(U=>U.key===n.theme)||Pr[0];$s(a);let o=lc();o.setCoins(!!n.sound),o.setFanfare(!!n.tipSound);let h=n.notes===void 0?!0:!!n.notes,c={top:0,bottom:0,...n.insets||{}},u=Math.max(0,Math.floor(i.state&&i.state.bankedJars||0)),l=[],d=0,p=-1,f=-1,g=Oe.jarW/2-Oe.wall,m=g*.66,x=.055;function v(U){let Z=Oe.wall;if(U<Z+x){let D=(Z+x-U)/x;return g-x*(1-Math.sqrt(Math.max(0,1-D*D)))}if(U<=Oe.bodyTop)return g;if(U>=Oe.shoulderEnd)return m;let fe=(U-Oe.bodyTop)/(Oe.shoulderEnd-Oe.bodyTop),_=fe*fe*(3-2*fe);return g+(m-g)*_}function y(){let U=[],Z=Oe.coinR,fe=h?Oe.billRatio:0,_=In(20260703+(h?0:5)),D=Oe.wall+Z*1.05,K=0;for(;D<Oe.fillTop;){let oe=v(D+Z*.4)-Z*1.05,Me=Z*1.58,Se=Math.max(1,Math.floor(oe*2/Me)+1),Ce=K%2*Z*.8-Z*.4;for(let Ee=0;Ee<Se;Ee++){let _e=(Ee%2===1?1:-1)*Math.ceil(Ee/2)*Me+Ce+(_()-.5)*Z*.45;_e=Math.max(-oe,Math.min(oe,_e));let je=D+(_()-.5)*Z*.35,at=_(),pt=at<fe?"bill":at<fe+Oe.edgeRatio?"edge":"coin";if(pt==="bill"){let We=Math.max(0,oe-Z*1.5);_e=Math.max(-We,Math.min(We,_e))}let Ke;if(pt==="bill"){let We=_();Ke=We<.35?0:We<.65?1:We<.85?2:3}else if(pt==="edge"){let We=_();Ke=We<.25?0:We<.7?1:2}else{let We=_();Ke=We<.15?0:We<.45?1:We<.72?3:2}U.push({type:pt,v:Ke,x:_e,y:je,rot:pt==="coin"?_()*Math.PI*2:pt==="edge"?(_()-.5)*.7:(_()-.5)*.55,s:.94+_()*.12})}D+=Z*1.28*(.95+_()*.1),K++}if(h)for(let oe=0;oe<4;oe++)U.push({type:"billup",x:(_()-.5)*m*1.1,y:Oe.neckTop-.065+_()*.04,rot:(_()-.5)*.35,v:Math.floor(_()*r0.length),s:.95+_()*.1});let ue=U.length,ee=Oe.jarW/2+.012,X=.46;for(let oe=0;oe<12;oe++){let Me=Oe.coinR*.62+oe*Oe.coinR*1.12,Se=ee+Oe.coinR*.7+(oe>0?Oe.coinR*.12:0),Ce=ee+X-oe*Oe.coinR*1.5;if(Ce-Se<Oe.coinR*1.2)break;let Ee=Oe.coinR*1.55,ke=Math.max(1,Math.floor((Ce-Se)/Ee));for(let _e=0;_e<ke;_e++)for(let je of[-1,1]){let at=Me+(_()-.5)*Oe.coinR*.3,pt=Se+_e*Ee+(_()-.5)*Oe.coinR*.4;if(h&&_()<.22&&Ce-Se>Oe.coinR*2.2){pt=Math.max(Se+Oe.coinR*1.6,Math.min(Ce-Oe.coinR*.4,pt));let Ke=_();U.push({type:"bill",out:!0,x:je*pt,y:at,v:Ke<.35?0:Ke<.65?1:Ke<.85?2:3,rot:je*(.06+_()*.24),s:.94+_()*.12})}else{let Ke=_();U.push({type:"coin",out:!0,x:je*pt,y:at,v:Ke<.15?0:Ke<.45?1:Ke<.72?3:2,rot:_()*Math.PI*2,s:.94+_()*.12})}}}return{items:U,nIn:ue}}let S=y(),w=S.items;function I(U){U=Math.min(200,Math.max(0,U));let Z=S.nIn,fe=w.length-Z;return U<=100||!fe?Math.round(Z*Math.min(U,100)/100):Z+Math.round(fe*(U-100)/100)}function N(U){let Z=S.nIn,fe=w.length-Z;return U<=Z||!fe?Z?U/Z*100:0:100+(U-Z)/fe*100}let F=document.createElement("canvas");e.appendChild(F),F.addEventListener("pointerdown",()=>o.unlock());let L=F.getContext("2d"),H=document.createElement("canvas"),$=document.createElement("canvas"),W=document.createElement("canvas"),ne=document.createElement("canvas"),j=0,re=0,Y=1,he=0,se=0,be=0,ze=null,Fe=null,De=null,ce=U=>se+U*he,de=U=>be-U*he,le=U=>U*he;function Be(U,Z,fe,_,D,K){U.beginPath(),U.moveTo(Z+K,fe),U.arcTo(Z+_,fe,Z+_,fe+D,K),U.arcTo(Z+_,fe+D,Z,fe+D,K),U.arcTo(Z,fe+D,Z,fe,K),U.arcTo(Z,fe,Z+_,fe,K),U.closePath()}function Je(U,Z,fe){let _=document.createElement("canvas");_.width=Math.max(2,Math.ceil(U*Y)),_.height=Math.max(2,Math.ceil(Z*Y));let D=_.getContext("2d");return D.scale(Y,Y),fe(D,U,Z),{c:_,w:U,h:Z}}function C(){let U=le(Oe.coinR),Z=oy.map(ee=>{let X=U*ee.scale;return Je(X*2+4,X*2+4,(oe,Me,Se)=>{let Ce=Me/2,Ee=Se/2,ke=pd[ee.ring],_e=oe.createRadialGradient(Ce-X*.25,Ee-X*.3,X*.1,Ce,Ee,X*1.02);_e.addColorStop(0,ke.lite),_e.addColorStop(.38,ke.base),_e.addColorStop(.85,ke.base),_e.addColorStop(1,ke.dark),oe.fillStyle=_e,oe.beginPath(),oe.arc(Ce,Ee,X,0,7),oe.fill(),oe.strokeStyle=ke.dark,oe.globalAlpha=.55,oe.lineWidth=Math.max(1,X*.06),oe.beginPath(),oe.arc(Ce,Ee,X*.95,0,7),oe.stroke(),oe.globalAlpha=1;let je=ke.ink;if(ee.center){let Ke=pd[ee.center];_e=oe.createRadialGradient(Ce-X*.14,Ee-X*.18,X*.05,Ce,Ee,X*.6),_e.addColorStop(0,Ke.lite),_e.addColorStop(.4,Ke.base),_e.addColorStop(.85,Ke.base),_e.addColorStop(1,Ke.dark),oe.fillStyle=_e,oe.beginPath(),oe.arc(Ce,Ee,X*.56,0,7),oe.fill(),oe.strokeStyle=Ke.dark,oe.globalAlpha=.5,oe.lineWidth=Math.max(1,X*.045),oe.beginPath(),oe.arc(Ce,Ee,X*.56,0,7),oe.stroke(),oe.globalAlpha=1,je=Ke.ink}oe.fillStyle=ke.dark,oe.globalAlpha=.45;for(let Ke=0;Ke<12;Ke++){let We=Ke/12*Math.PI*2;oe.beginPath(),oe.arc(Ce+Math.cos(We)*X*.77,Ee+Math.sin(We)*X*.77,X*.05,0,7),oe.fill()}oe.globalAlpha=1;let at=X*(ee.numeral.length>1?.62:.88);oe.font=`800 ${at}px Georgia, serif`,oe.textAlign="center",oe.textBaseline="middle",oe.fillStyle="rgba(255,255,255,0.4)",oe.fillText(ee.numeral,Ce+X*.03,Ee+X*.085),oe.fillStyle=je,oe.fillText(ee.numeral,Ce,Ee+X*.04);let pt=oe.createLinearGradient(Ce-X,Ee-X,Ce+X*.6,Ee+X*.6);pt.addColorStop(0,"rgba(255,255,255,0.2)"),pt.addColorStop(.45,"rgba(255,255,255,0)"),oe.fillStyle=pt,oe.beginPath(),oe.arc(Ce,Ee,X*.98,0,7),oe.fill()})}),fe=ly.map(ee=>{let X=pd[ee];return Je(U*2+4,U*.7+4,(oe,Me,Se)=>{let Ce=U*1.9,Ee=U*.34,ke=(Me-Ce)/2,_e=(Se-Ee)/2,je=oe.createLinearGradient(0,_e,0,_e+Ee);je.addColorStop(0,X.lite),je.addColorStop(.45,X.base),je.addColorStop(1,X.dark),oe.fillStyle=je,Be(oe,ke,_e,Ce,Ee,Ee*.35),oe.fill(),oe.strokeStyle="rgba(0,0,0,0.28)",oe.lineWidth=Math.max(1,Ee*.06),oe.strokeRect(ke+Ee*.2,_e+Ee*.18,Ce-Ee*.4,Ee*.64)})}),_=U*4.6,D=U*2.4,K=r0.map(ee=>Je(_+4,D+4,X=>{X.fillStyle=ee.bg,Be(X,2,2,_,D,U*.16),X.fill(),X.fillStyle=ee.band,X.fillRect(2+_*.6,2+D*.06,_*.22,D*.88),X.strokeStyle=ee.dk,X.globalAlpha=.55,X.lineWidth=Math.max(1,U*.05),Be(X,2+_*.03,2+D*.06,_*.94,D*.88,U*.12),X.stroke(),X.globalAlpha=.5,X.lineWidth=Math.max(1,U*.07),X.beginPath(),X.moveTo(2+_*.16,2+D*.8),X.lineTo(2+_*.16,2+D*.46),X.arc(2+_*.27,2+D*.46,_*.11,Math.PI,0),X.lineTo(2+_*.38,2+D*.8),X.stroke(),X.globalAlpha=1,X.fillStyle=ee.dk,X.textAlign="center",X.textBaseline="middle",X.font=`900 ${Math.max(8,D*.4)}px Georgia, serif`,X.fillText(ee.n,2+_*.88,2+D*.7),X.font=`900 ${Math.max(6,D*.2)}px Georgia, serif`,X.fillText(ee.n,2+_*.1,2+D*.18),X.fillStyle="rgba(0,0,0,0.07)",X.beginPath(),X.moveTo(2+_*.48,2),X.lineTo(2+_*.55,2),X.lineTo(2+_*.5,2+D),X.lineTo(2+_*.44,2+D),X.closePath(),X.fill()})),ue=Je(U*3,U*3,(ee,X,oe)=>{let Me=ee.createRadialGradient(X/2,oe/2,U*.2,X/2,oe/2,U*1.45);Me.addColorStop(0,"rgba(26,17,10,0.5)"),Me.addColorStop(1,"rgba(26,17,10,0)"),ee.fillStyle=Me,ee.fillRect(0,0,X,oe)});return{coin:Z,edge:fe,bill:K,halo:ue}}function A(U){return U.type==="coin"?De.coin[U.v]:U.type==="edge"?De.edge[U.v]:De.bill[U.v]}function q(U,Z,fe,_,D,K,ue,ee){let X=A(Z);U.save(),U.globalAlpha=ee,U.translate(fe,_),U.rotate(Z.type==="billup"?D+Math.PI/2:D),U.scale(K*Z.s,ue*Z.s),U.drawImage(X.c,-X.w/2,-X.h/2,X.w,X.h),U.restore()}function O(U){let Z=new Path2D,fe=de(Oe.wall),_=le(x),D=U?0:de(Oe.neckTop);return Z.moveTo(ce(-m),D),Z.lineTo(ce(-m),de(Oe.shoulderEnd)),Z.quadraticCurveTo(ce(-g*.98),de((Oe.bodyTop+Oe.shoulderEnd)/2),ce(-g),de(Oe.bodyTop)),Z.lineTo(ce(-g),fe-_),Z.quadraticCurveTo(ce(-g),fe,ce(-g)+_,fe),Z.lineTo(ce(g)-_,fe),Z.quadraticCurveTo(ce(g),fe,ce(g),fe-_),Z.lineTo(ce(g),de(Oe.bodyTop)),Z.quadraticCurveTo(ce(g*.98),de((Oe.bodyTop+Oe.shoulderEnd)/2),ce(m),de(Oe.shoulderEnd)),Z.lineTo(ce(m),D),Z.closePath(),Z}function T(U){let Z=le(Oe.wall),fe=be,_=le(x+Oe.wall),D=le(g)+Z,K=le(m)+Z,ue=le(.012);U.beginPath(),U.moveTo(se-K-ue,de(1)),U.lineTo(se-K,de(Oe.neckTop)),U.lineTo(se-K,de(Oe.shoulderEnd)),U.quadraticCurveTo(se-D*.99,de((Oe.bodyTop+Oe.shoulderEnd)/2),se-D,de(Oe.bodyTop)),U.lineTo(se-D,fe-_),U.quadraticCurveTo(se-D,fe,se-D+_,fe),U.lineTo(se+D-_,fe),U.quadraticCurveTo(se+D,fe,se+D,fe-_),U.lineTo(se+D,de(Oe.bodyTop)),U.quadraticCurveTo(se+D*.99,de((Oe.bodyTop+Oe.shoulderEnd)/2),se+K,de(Oe.shoulderEnd)),U.lineTo(se+K,de(Oe.neckTop)),U.lineTo(se+K+ue,de(1))}function P(){let U=W.getContext("2d");U.setTransform(Y,0,0,Y,0,0),U.clearRect(0,0,j,re);let Z=U.createLinearGradient(0,0,0,be);Z.addColorStop(0,`rgba(${a.beam},0.13)`),Z.addColorStop(.75,`rgba(${a.beam},0.05)`),Z.addColorStop(1,`rgba(${a.beam},0)`),U.fillStyle=Z,U.beginPath(),U.moveTo(se-le(m)*1.6,0),U.lineTo(se+le(m)*1.6,0),U.lineTo(se+le(g)*1.8,be+le(.03)),U.lineTo(se-le(g)*1.8,be+le(.03)),U.closePath(),U.fill(),U.save(),U.translate(se,be+le(.012)),U.scale(1,.18);let fe=U.createRadialGradient(0,0,le(.05),0,0,le(.56));fe.addColorStop(0,`rgba(${a.beam},0.22)`),fe.addColorStop(1,`rgba(${a.beam},0)`),U.fillStyle=fe,U.beginPath(),U.arc(0,0,le(.56),0,7),U.fill(),U.restore(),U.save(),U.translate(se,be+le(.012)),U.scale(1,.16);let _=U.createRadialGradient(0,0,le(.02),0,0,le(.36));_.addColorStop(0,"rgba(0,0,0,0.45)"),_.addColorStop(1,"rgba(0,0,0,0)"),U.fillStyle=_,U.beginPath(),U.arc(0,0,le(.36),0,7),U.fill(),U.restore(),U.save(),U.clip(Fe);let D=U.createLinearGradient(0,de(1),0,be);D.addColorStop(0,"rgba(175,205,240,0.12)"),D.addColorStop(.7,"rgba(150,180,220,0.06)"),D.addColorStop(1,"rgba(120,150,200,0.10)"),U.fillStyle=D,U.fillRect(0,0,j,re);let K=U.createLinearGradient(0,de(Oe.wall+.06),0,de(Oe.wall));K.addColorStop(0,"rgba(10,15,40,0)"),K.addColorStop(1,"rgba(10,15,40,0.30)"),U.fillStyle=K,U.fillRect(0,de(Oe.wall+.06),j,le(.06)),U.restore()}function k(){let U=ne.getContext("2d");U.setTransform(Y,0,0,Y,0,0),U.clearRect(0,0,j,re),T(U),U.strokeStyle="rgba(205,232,255,0.55)",U.lineWidth=Math.max(1.5,le(.007)),U.stroke(),U.strokeStyle="rgba(255,255,255,0.10)",U.lineWidth=Math.max(1,le(.004)),U.stroke(Fe);let Z=U.createLinearGradient(0,de(.7),0,de(.08));Z.addColorStop(0,"rgba(255,255,255,0.16)"),Z.addColorStop(1,"rgba(255,255,255,0.02)"),U.fillStyle=Z,Be(U,ce(-g*.72),de(.7),le(.055),le(.62),le(.027)),U.fill(),Z=U.createLinearGradient(0,de(.62),0,de(.16)),Z.addColorStop(0,"rgba(255,255,255,0.09)"),Z.addColorStop(1,"rgba(255,255,255,0.01)"),U.fillStyle=Z,Be(U,ce(g*.66),de(.62),le(.028),le(.46),le(.014)),U.fill(),U.strokeStyle="rgba(255,255,255,0.14)",U.lineWidth=le(.016),U.beginPath(),U.moveTo(ce(-g*.9),de(Oe.bodyTop+.01)),U.quadraticCurveTo(ce(-g*.8),de(Oe.shoulderEnd-.005),ce(-m*1.15),de(Oe.shoulderEnd+.015)),U.stroke();let fe=le(Oe.wall);U.fillStyle="rgba(255,255,255,0.07)",U.strokeStyle="rgba(215,240,255,0.6)",U.lineWidth=Math.max(1,le(.005)),Be(U,se-le(m)-fe*1.5,de(1),(le(m)+fe*1.5)*2,le(.03),le(.008)),U.fill(),U.stroke(),U.strokeStyle="rgba(215,240,255,0.35)",U.beginPath(),U.ellipse(se,de(.995),le(m)*.92,le(.012),0,0,Math.PI,!1),U.stroke();let _=U.createRadialGradient(j/2,re*.42,Math.min(j,re)*.35,j/2,re*.5,Math.max(j,re)*.75);_.addColorStop(0,"rgba(4,6,20,0)"),_.addColorStop(1,"rgba(2,3,12,0.42)"),U.fillStyle=_,U.fillRect(0,0,j,re)}let B=new Set,ae=0,J=[],te=[],ve=[],Te=[],xe=0,Pe=.03;function Ue(U){let Z=w[U],fe=(Z.out?$:H).getContext("2d");fe.setTransform(Y,0,0,Y,0,0);let _=A(Z),D=ce(Z.x),K=de(Z.y);fe.drawImage(De.halo.c,D-_.w*.72,K-_.h*.72,_.w*1.44,_.h*1.44),q(fe,Z,D,K,Z.rot,1,1,1)}function Ve(){if(De){for(let U of[H,$]){let Z=U.getContext("2d");Z.setTransform(Y,0,0,Y,0,0),Z.clearRect(0,0,j,re)}[...B].sort((U,Z)=>U-Z).forEach(Ue)}}function it(U){ae=Math.max(0,Math.min(w.length,U)),J.length=0;let Z=[...B].filter(_=>_>=ae).sort((_,D)=>D-_);if(Z.length){for(let _=0;_<Z.length;_++)ve.push({i:Z[_],t:-_*.02}),B.delete(Z[_]);Ve()}let fe=new Set(te.map(_=>_.i));for(let _=0;_<ae;_++)!B.has(_)&&!fe.has(_)&&J.push(_);if(J.length){let _=Math.min(4.2,Math.max(.7,.4+J.length*.055));Pe=Math.max(.02,_/J.length),xe=Pe}Hn()}function xt(){let U=J.shift(),Z=w[U],fe=!!Z.out,_=(fe?1.04:1.1)+s()*.12,D=Math.max(.02,m-Oe.coinR*1.2);te.push({i:U,t:0,dur:Math.sqrt(2*Math.max(.15,_-Z.y)/Oe.gravity),fromX:fe?Z.x+(s()-.5)*.05:(s()-.5)*2*D,fromY:_,spin:(s()-.5)*(fe?7:9),rot0:s()*Math.PI*2})}function mt(){let U=le(.06),Z=se-le(Oe.jarW/2)-U,fe=de(1.03)-U,_=(le(Oe.jarW/2)+U)*2,D=be+le(.02)-fe,K=document.createElement("canvas");K.width=Math.max(2,Math.ceil(_*Y)),K.height=Math.max(2,Math.ceil(D*Y));let ue=K.getContext("2d");return ue.drawImage(H,Z*Y,fe*Y,_*Y,D*Y,0,0,K.width,K.height),ue.drawImage(ne,Z*Y,fe*Y,_*Y,D*Y,0,0,K.width,K.height),{c:K,w:_,h:D}}function Ae(){if(!De)return;let U=Math.min(4,u);if(l.length!==U&&(l.length=0,U>0)){let Z=H.getContext("2d");Z.setTransform(Y,0,0,Y,0,0),Z.clearRect(0,0,j,re);for(let _=0;_<S.nIn;_++)Ue(_);let fe=mt();for(let _=0;_<U;_++){let D=u-U+_;l.push({...fe,k:D%4,t:1})}Ve()}}function Xe(){let U=mt();if(u++,l.length>=4&&l.shift(),l.push({...U,k:(u-1)%4,t:0}),ae=0,J.length=0,te.length=0,ve.length=0,B.clear(),Ve(),rn.clear(),ht=!1,ut=!1,o.blip(),t({type:"event",kind:"rolloverDone",jarPct:0}),d=Math.max(0,d-1),d>0)Tn(200);else if(p>=0){let Z=p;p=-1,it(I(Z))}Hn()}function tt(U=90){if(r)return;let Z=a.confetti;for(let fe=0;fe<U;fe++){let _=-Math.PI/2+(s()-.5)*1.6,D=le(.55)*(.5+s());Te.push({x:ce((s()-.5)*m*1.6),y:de(Oe.neckTop)+(s()-.5)*le(.04),vx:Math.cos(_)*D,vy:Math.sin(_)*D,life:1.5+s()*.5,decay:.32,gravMul:.4,rot:s()*Math.PI,spin:(s()-.5)*10,size:le(.009)+s()*le(.011),color:Z[fe%Z.length]})}Hn()}function zt(U,Z,fe=4){if(!r)for(let _=0;_<fe&&Te.length<240;_++){let D=-Math.PI/2+(s()-.5)*2.2,K=le(.25)*(.4+s()*.8);Te.push({x:U,y:Z,vx:Math.cos(D)*K,vy:Math.sin(D)*K,life:1,rot:s()*Math.PI,size:le(.008)+s()*le(.008)})}}let Ne=.24;function vt(U){let Z=!1;if(J.length){for(xe+=U;xe>=Pe&&J.length;)xe-=Pe,xt();Z=!0}for(let _=te.length-1;_>=0;_--){let D=te[_];if(D.t+=U,Z=!0,D.t>=D.dur+Ne)if(te.splice(_,1),D.i>=ae)ve.push({i:D.i,t:0});else{B.add(D.i),Ue(D.i),o.clink();let K=w[D.i],ue=Math.max(0,Math.min(1,(N(B.size)-75)/25));zt(ce(K.x),de(K.y),4+Math.round(ue*4))}}for(let _=ve.length-1;_>=0;_--)ve[_].t+=U,Z=!0,ve[_].t>.45&&ve.splice(_,1);for(let _ of l)_.t<.9&&(_.t+=U,Z=!0);let fe=le(2.2);for(let _=Te.length-1;_>=0;_--){let D=Te[_];if(D.life-=U*(D.decay!==void 0?D.decay:2.4),Z=!0,D.life<=0){Te.splice(_,1);continue}D.vy+=fe*(D.gravMul!==void 0?D.gravMul:1)*U,D.x+=D.vx*U,D.y+=D.vy*U,D.rot+=U*(D.spin!==void 0?D.spin:6)}return Z}function nt(U){for(let Z of te){let fe=w[Z.i];if(!!fe.out!==U)continue;let _,D,K,ue=1,ee=1;if(Z.t<Z.dur){let X=Math.min(1,Z.t/Z.dur),oe=X*X*(3-2*X);if(_=Z.fromX+(fe.x-Z.fromX)*Math.min(1,oe/.9),D=Math.max(fe.y,Z.fromY-.5*Oe.gravity*Z.t*Z.t),!U){let Me=fe.type==="bill"||fe.type==="billup"?.088:.038,Se=v(Math.min(.97,D))-Me-.004;Se>0&&(_=Math.max(-Se,Math.min(Se,_)))}K=Z.rot0+Z.spin*Z.t+(fe.rot-Z.rot0-Z.spin*Z.dur)*(X>.6?(X-.6)/.4:0)}else{let X=Z.t-Z.dur;_=fe.x,D=fe.y+.028*Math.exp(-X*9)*Math.abs(Math.sin(X*22)),K=fe.rot;let oe=.2*Math.exp(-X*13);ue=1+oe,ee=1-oe}q(L,fe,ce(_),de(D),K,ue,ee,1)}for(let Z of ve){let fe=w[Z.i];if(!!fe.out!==U)continue;if(Z.t<0){q(L,fe,ce(fe.x),de(fe.y),fe.rot,1,1,1);continue}let _=Z.t/.45;q(L,fe,ce(fe.x),de(fe.y+_*_*.5),fe.rot+_,1,1,1-_)}}function Gt(){if(De){L.setTransform(Y,0,0,Y,0,0),L.clearRect(0,0,j,re),L.drawImage(W,0,0,j,re);for(let U of l){let Z=r?1:Math.min(1,U.t/.9),fe=Z*Z*(3-2*Z),_=[{dxr:.42,row:0},{dxr:.56,row:0},{dxr:.7,row:0},{dxr:.56,row:1}][U.k%4],D=.34,K=se+he*_.dxr,ue=be-he*(.38+_.row*D*.92),ee=se+(K-se)*fe,X=be+(ue-be)*fe,oe=1+(D-1)*fe,Me=U.w*oe,Se=U.h*oe;L.save(),L.globalAlpha=.94,L.fillStyle="rgba(0,0,0,0.32)",L.beginPath(),L.ellipse(ee,X,Me*.42,Se*.045,0,0,7),L.fill(),L.drawImage(U.c,ee-Me/2,X-Se,Me,Se),L.restore()}L.save(),L.clip(ze),L.drawImage(H,0,0,j,re),nt(!1),L.restore(),L.drawImage($,0,0,j,re),nt(!0);for(let U of Te){if(L.save(),L.globalAlpha=Math.max(0,Math.min(1,U.life)),L.translate(U.x,U.y),L.rotate(U.rot),U.color)L.fillStyle=U.color,L.fillRect(-U.size,-U.size*.6,U.size*2,U.size*1.2);else{L.fillStyle="#ffe9a8";let Z=U.size*(1.6-U.life*.6);L.fillRect(-Z,-Z/3,Z*2,Z/1.5),L.fillRect(-Z/3,-Z,Z/1.5,Z*2)}L.restore()}L.drawImage(ne,0,0,j,re)}}let Bt=0,G=0,_t=!1,wt=1/60,ht=!1,ut=!1,xn=[25,50,75,125,150,175],rn=new Set,Zn=!1;function er(U){if(Bt=0,_t)return;let Z=Math.min(.05,(U-G)/1e3)||.016;G=U,wt+=(Z-wt)*.05;let fe=vt(Z);Gt();let _=N(B.size);for(let D of xn)_>=D&&_<(D<100?99.9:199.9)&&!rn.has(D)?(rn.add(D),tt(28),o.blip(),t({type:"event",kind:"milestone",jarPct:D/200})):_<D-8&&rn.delete(D);B.size>=S.nIn&&S.nIn>0&&te.length===0&&!ht?(ht=!0,tt(),o.chime()):B.size<S.nIn*.95&&(ht=!1),B.size===w.length&&w.length>S.nIn&&te.length===0&&d>0&&!ut?(ut=!0,tt(),o.chime(),t({type:"event",kind:"vesselFull",jarPct:1}),f=U+(r?1e3:2300)):_<190&&(ut=!1,d===0&&(f=-1)),f>0&&U>=f&&(f=-1,Xe()),Zn||(Zn=!0,i.ready(),i.drawn()),Bt=fe||f>0?requestAnimationFrame(er):0}function Hn(){!Bt&&!_t&&(G=performance.now(),Bt=requestAnimationFrame(er))}function tr(){if(j=e.clientWidth,re=e.clientHeight,!j||!re)return;Y=Math.min(devicePixelRatio||1,Oe.dprMax);for(let D of[F,H,$,W,ne])D.width=Math.ceil(j*Y),D.height=Math.ceil(re*Y);F.style.width=j+"px",F.style.height=re+"px";let U=c.top+8,Z=c.bottom+26,fe=Math.max(160,re-U-Z);he=Math.min(fe*.96,j*1.55),se=((c.left||0)+(j-(c.right||0)))/2,be=re-Z-fe*.02,ze=O(!0),Fe=O(!1),De=C(),P(),k(),Ve();let _=l.length;l.length=0,(_||u>0)&&Ae(),Gt()}let nr=0;addEventListener("resize",()=>{clearTimeout(nr),nr=setTimeout(tr,120)});function Tn(U){U=Math.min(200,Math.max(0,Math.round(U||0))),ae=I(U),J.length=0,te.length=0,ve.length=0,B.clear();for(let Z=0;Z<ae;Z++)B.add(Z);Ve(),ht=ae>=S.nIn&&ae>0,ut=ae===w.length&&w.length>S.nIn,f=ut&&d>0?performance.now()+2500:-1,rn.clear();for(let Z of xn)U>=Z&&rn.add(Z);Gt(),f>0&&Hn()}function En(){if(d>0){u+=d,d=0;let U=p>=0?p:0;return p=-1,f=-1,U}return null}function Ci(){return Math.round(N(ae))}function ir(U){o.tada(),tt((+U.deltaPct||0)>=.1?44:18);let Z=Math.min(1,Math.max(0,+U.jarPctAfter||0))*200,fe=Math.max(0,Math.floor(U.rollovers||0));fe>0?(d+=fe,p=Z,it(w.length)):d>0?p=Z:it(I(Z))}function Kn(U,Z){d=0,p=-1,f=-1,u=Math.max(0,Math.floor(U.bankedJars||0)),Ae();let fe=Math.min(1,Math.max(0,+U.jarPct||0))*200;Z?Tn(fe):it(I(fe))}function li(U){if(U.insets&&(c={top:0,bottom:0,...U.insets},tr()),U.theme!==void 0){let Z=Pr.find(fe=>fe.key===U.theme);Z&&(a=Z,$s(Z),he>0&&(P(),k(),Gt()))}if(U.sound!==void 0&&o.setCoins(!!U.sound),U.tipSound!==void 0&&o.setFanfare(!!U.tipSound),U.notes!==void 0&&!!U.notes!==h){h=!!U.notes;let Z=En(),fe=Z!==null?Z:Ci();S=y(),w=S.items,Tn(fe),Ae()}}function Gn(U){U=!!U,U!==_t&&(_t=U,_t?Bt&&(cancelAnimationFrame(Bt),Bt=0):(Hn(),Gt()))}function ci(){tt(),o.chime(),Hn()}let Lr=Math.min(1,Math.max(0,i.state&&i.state.jarPct||0))*200;return tr(),Ae(),Tn(Lr),Zn||(Zn=!0,i.drawn(),i.ready()),{applyTip:ir,syncState:Kn,setConfig:li,setPaused:Gn,celebrate:ci,jarPct:()=>Math.min(1,Math.max(0,N(ae)/200)),perf:()=>({fps:_t?0:Bt?Math.round(1/wt):60,quality:Bt?"2d":"idle"})}}var bn=qd(),hy=3e3,uy=2e3,Sn=null,a0=!1,ra=[],o0=!1,l0=!1;function fd(){Sn&&Sn.setPaused(o0||l0)}var dy=()=>.01+Math.random()*.035;function py(){if(!Sn)return;let i=Sn.jarPct(),e=dy(),t=i+e,n=0;t>=1&&(n=1,t-=1),Sn.applyTip({deltaPct:e,jarPctAfter:t,rollovers:n})}function c0(i){switch(i.type){case"init":{if(a0)return;a0=!0;let e=i.config||{},t=i.state||{},n=!!e.reducedMotion||matchMedia&&matchMedia("(prefers-reduced-motion: reduce)").matches,r={host:document.getElementById("stage"),config:e,state:t,reduced:n,emit:bn.emit,drawn:()=>requestAnimationFrame(()=>bn.emit({type:"drawn"})),ready:()=>{bn.markReady(),queueMicrotask(()=>{let u=ra;ra=[];for(let l of u)c0(l)})}},s=u=>{Sn=u(r),fd()};if(i.renderer==="2d"){s(s0);break}let a=!0,o=0,h=()=>{if(a){a=!1,clearInterval(o);try{s(i0),Pm()}catch(u){bn.emit({type:"error",message:`starting: ${u&&u.stack||u}`,fatal:!0})}}},c=[[ro,e.scene],[so,e.vessel]].filter(([u,l])=>u.knows(l)&&!u.now(l));if(!c.length){h();break}o=setInterval(()=>bn.emit({type:"loading"}),uy),Promise.all(c.map(([u,l])=>u.load(l))).then(h),setTimeout(h,hy);break}case"tip":if(!bn.isReady){ra.push(i);break}Sn.applyTip(i);break;case"syncState":if(!bn.isReady){ra.push(i);break}Sn.syncState(i.state||{},!!i.instant);break;case"setConfig":if(!bn.isReady){ra.push(i);break}Sn.setConfig(i.config||{});break;case"setPaused":o0=!!i.paused,fd();break;case"celebrate":if(!bn.isReady){ra.push(i);break}Sn.celebrate(i);break;case"demoPulse":bn.isReady&&py();break;default:break}}bn.onMessage=c0;bn.debug=()=>Sn&&Sn.debug?Sn.debug():null;document.addEventListener("visibilitychange",()=>{l0=document.hidden,fd()});setInterval(()=>{Sn&&bn.isReady&&bn.emit({type:"perf",...Sn.perf()})},5e3);bn.emit({type:"hello",protocol:2});})();
