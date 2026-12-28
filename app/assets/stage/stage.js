(()=>{var A0=Object.defineProperty;var yo=(i,e)=>{for(var t in e)A0(i,t,{get:e[t],enumerable:!0})};var fi=(()=>{for(var i=new Uint8Array(128),e=0;e<64;e++)i[e<26?e+65:e<52?e+71:e<62?e-4:e*4-205]=e;return t=>{for(var n=t.length,r=new Uint8Array((n-(t[n-1]=="=")-(t[n-2]=="="))*3/4|0),s=0,a=0;s<n;){var o=i[t.charCodeAt(s++)],c=i[t.charCodeAt(s++)],h=i[t.charCodeAt(s++)],l=i[t.charCodeAt(s++)];r[a++]=o<<2|c>>4,r[a++]=c<<4|h>>2,r[a++]=h<<6|l}return r}})();function Pd(){let i=!1,e=n=>{let r=JSON.stringify({v:2,...n});window.LiveTips&&window.LiveTips.postMessage?window.LiveTips.postMessage(r):window.parent!==window?window.parent.postMessage({liveTipsStage:r},window.location.origin):console.log("[stage\u2192host]",r)},t={emit:e,onMessage:null,debug:null,markReady(){i||(i=!0,e({type:"ready"}))},get isReady(){return i}};return window.__stage={debug:()=>t.debug?t.debug():null,dispatch(n){let r=null;try{r=typeof n=="string"?JSON.parse(n):n}catch(s){e({type:"error",message:"unparseable message: "+s,fatal:!1});return}if(!r||typeof r.type!="string"){e({type:"error",message:"message without type",fatal:!1});return}try{t.onMessage&&t.onMessage(r)}catch(s){e({type:"error",message:`handling '${r.type}': ${s&&s.stack||s}`,fatal:!1})}}},addEventListener("error",n=>{/\/scene-[\w-]+\.js/.test(n.filename||"")||e({type:"error",message:String(n.message||n),fatal:!i})}),addEventListener("unhandledrejection",n=>{let r=n.reason;e({type:"error",message:"rejection: "+String(r&&r.message||r),fatal:!1})}),t}/**
 * @license
 * Copyright 2010-2025 Three.js Authors
 * SPDX-License-Identifier: MIT
 */var cp=0,Th=1,hp=2;var Eh=1,up=2,Si=3,ii=0,Xt=1,Dt=2,Ti=0,Yr=1,Rn=2,wh=3,Ah=4,dp=5,Xs=100,pp=101,fp=102,mp=103,gp=104,vp=200,xp=201,_p=202,yp=203,Mp=204,bp=205,Sp=206,Tp=207,Ep=208,wp=209,Ap=210,Rp=211,Cp=212,Pp=213,Ip=214,Ul=0,Nl=1,Fl=2,qa=3,Bl=4,Ol=5,zl=6,kl=7,Lp=0,Dp=1,Up=2,Yi=0,Np=1,Fp=2,Bp=3,Hl=4,Op=5,zp=6,kp=7;var Rh=300,js=301,Jr=302,Gl=303,Vl=304,Ya=306,_i=1e3,Is=1001,Zo=1002,yi=1003,Hp=1004;var Ja=1005;var Mi=1006,Wl=1007;var Ji=1008;var Ei=1009,Ch=1010,Ph=1011,qs=1012,Xl=1013,Zr=1014,ri=1015,Ys=1016,jl=1017,ql=1018,Js=1020,Ih=35902,Lh=35899,Gp=1021,Vp=1022,si=1023,Za=1026,Ka=1027,Yl=1028,Jl=1029,Wp=1030,Dh=1031;var Uh=1033,Zl=33776,Kl=33777,$l=33778,Ql=33779,Nh=35840,Fh=35841,Bh=35842,Oh=35843,zh=36196,kh=37492,Hh=37496,Gh=37808,Vh=37809,Wh=37810,Xh=37811,jh=37812,qh=37813,Yh=37814,Jh=37815,Zh=37816,Kh=37817,$h=37818,Qh=37819,eu=37820,tu=37821,nu=36492,iu=36494,ru=36495,su=36283,au=36284,ou=36285,lu=36286;var Ea=2300,Ko=2301,Yo=2302,uh=2400,dh=2401,ph=2402;var Xp=3201;var jp=0,qp=1,Kr="",Ct="srgb",Vr="srgb-linear",wa="linear",yt="srgb";var Gr=7680;var Yp=512,Jp=513,Zp=514,cu=515,Kp=516,$p=517,Qp=518,ef=519,fh=35044,hu=35048;var uu="300 es",Hi=2e3,Aa=2001;var Gi=class{addEventListener(e,t){this._listeners===void 0&&(this._listeners={});let n=this._listeners;n[e]===void 0&&(n[e]=[]),n[e].indexOf(t)===-1&&n[e].push(t)}hasEventListener(e,t){let n=this._listeners;return n!==void 0&&n[e]!==void 0&&n[e].indexOf(t)!==-1}removeEventListener(e,t){let n=this._listeners;if(n===void 0)return;let r=n[e];if(r!==void 0){let s=r.indexOf(t);s!==-1&&r.splice(s,1)}}dispatchEvent(e){let t=this._listeners;if(t===void 0)return;let n=t[e.type];if(n!==void 0){e.target=this;let r=n.slice(0);for(let s=0,a=r.length;s<a;s++)r[s].call(this,e);e.target=null}}},cn=["00","01","02","03","04","05","06","07","08","09","0a","0b","0c","0d","0e","0f","10","11","12","13","14","15","16","17","18","19","1a","1b","1c","1d","1e","1f","20","21","22","23","24","25","26","27","28","29","2a","2b","2c","2d","2e","2f","30","31","32","33","34","35","36","37","38","39","3a","3b","3c","3d","3e","3f","40","41","42","43","44","45","46","47","48","49","4a","4b","4c","4d","4e","4f","50","51","52","53","54","55","56","57","58","59","5a","5b","5c","5d","5e","5f","60","61","62","63","64","65","66","67","68","69","6a","6b","6c","6d","6e","6f","70","71","72","73","74","75","76","77","78","79","7a","7b","7c","7d","7e","7f","80","81","82","83","84","85","86","87","88","89","8a","8b","8c","8d","8e","8f","90","91","92","93","94","95","96","97","98","99","9a","9b","9c","9d","9e","9f","a0","a1","a2","a3","a4","a5","a6","a7","a8","a9","aa","ab","ac","ad","ae","af","b0","b1","b2","b3","b4","b5","b6","b7","b8","b9","ba","bb","bc","bd","be","bf","c0","c1","c2","c3","c4","c5","c6","c7","c8","c9","ca","cb","cc","cd","ce","cf","d0","d1","d2","d3","d4","d5","d6","d7","d8","d9","da","db","dc","dd","de","df","e0","e1","e2","e3","e4","e5","e6","e7","e8","e9","ea","eb","ec","ed","ee","ef","f0","f1","f2","f3","f4","f5","f6","f7","f8","f9","fa","fb","fc","fd","fe","ff"],Id=1234567,Cs=Math.PI/180,Ls=180/Math.PI;function $r(){let i=4294967295*Math.random()|0,e=4294967295*Math.random()|0,t=4294967295*Math.random()|0,n=4294967295*Math.random()|0;return(cn[255&i]+cn[i>>8&255]+cn[i>>16&255]+cn[i>>24&255]+"-"+cn[255&e]+cn[e>>8&255]+"-"+cn[e>>16&15|64]+cn[e>>24&255]+"-"+cn[63&t|128]+cn[t>>8&255]+"-"+cn[t>>16&255]+cn[t>>24&255]+cn[255&n]+cn[n>>8&255]+cn[n>>16&255]+cn[n>>24&255]).toLowerCase()}function mt(i,e,t){return Math.max(e,Math.min(t,i))}function mh(i,e){return(i%e+e)%e}function ba(i,e,t){return(1-t)*i+t*e}function Rs(i,e){switch(e.constructor){case Float32Array:return i;case Uint32Array:return i/4294967295;case Uint16Array:return i/65535;case Uint8Array:return i/255;case Int32Array:return Math.max(i/2147483647,-1);case Int16Array:return Math.max(i/32767,-1);case Int8Array:return Math.max(i/127,-1);default:throw new Error("Invalid component type.")}}function xn(i,e){switch(e.constructor){case Float32Array:return i;case Uint32Array:return Math.round(4294967295*i);case Uint16Array:return Math.round(65535*i);case Uint8Array:return Math.round(255*i);case Int32Array:return Math.round(2147483647*i);case Int16Array:return Math.round(32767*i);case Int8Array:return Math.round(127*i);default:throw new Error("Invalid component type.")}}var pn={DEG2RAD:Cs,RAD2DEG:Ls,generateUUID:$r,clamp:mt,euclideanModulo:mh,mapLinear:function(i,e,t,n,r){return n+(i-e)*(r-n)/(t-e)},inverseLerp:function(i,e,t){return i!==e?(t-i)/(e-i):0},lerp:ba,damp:function(i,e,t,n){return ba(i,e,1-Math.exp(-t*n))},pingpong:function(i,e=1){return e-Math.abs(mh(i,2*e)-e)},smoothstep:function(i,e,t){return i<=e?0:i>=t?1:(i=(i-e)/(t-e))*i*(3-2*i)},smootherstep:function(i,e,t){return i<=e?0:i>=t?1:(i=(i-e)/(t-e))*i*i*(i*(6*i-15)+10)},randInt:function(i,e){return i+Math.floor(Math.random()*(e-i+1))},randFloat:function(i,e){return i+Math.random()*(e-i)},randFloatSpread:function(i){return i*(.5-Math.random())},seededRandom:function(i){i!==void 0&&(Id=i);let e=Id+=1831565813;return e=Math.imul(e^e>>>15,1|e),e^=e+Math.imul(e^e>>>7,61|e),((e^e>>>14)>>>0)/4294967296},degToRad:function(i){return i*Cs},radToDeg:function(i){return i*Ls},isPowerOfTwo:function(i){return!(i&i-1)&&i!==0},ceilPowerOfTwo:function(i){return Math.pow(2,Math.ceil(Math.log(i)/Math.LN2))},floorPowerOfTwo:function(i){return Math.pow(2,Math.floor(Math.log(i)/Math.LN2))},setQuaternionFromProperEuler:function(i,e,t,n,r){let s=Math.cos,a=Math.sin,o=s(t/2),c=a(t/2),h=s((e+n)/2),l=a((e+n)/2),u=s((e-n)/2),d=a((e-n)/2),p=s((n-e)/2),f=a((n-e)/2);switch(r){case"XYX":i.set(o*l,c*u,c*d,o*h);break;case"YZY":i.set(c*d,o*l,c*u,o*h);break;case"ZXZ":i.set(c*u,c*d,o*l,o*h);break;case"XZX":i.set(o*l,c*f,c*p,o*h);break;case"YXY":i.set(c*p,o*l,c*f,o*h);break;case"ZYZ":i.set(c*f,c*p,o*l,o*h);break;default:console.warn("THREE.MathUtils: .setQuaternionFromProperEuler() encountered an unknown order: "+r)}},normalize:xn,denormalize:Rs},me=class i{constructor(e=0,t=0){i.prototype.isVector2=!0,this.x=e,this.y=t}get width(){return this.x}set width(e){this.x=e}get height(){return this.y}set height(e){this.y=e}set(e,t){return this.x=e,this.y=t,this}setScalar(e){return this.x=e,this.y=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;default:throw new Error("index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;default:throw new Error("index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y)}copy(e){return this.x=e.x,this.y=e.y,this}add(e){return this.x+=e.x,this.y+=e.y,this}addScalar(e){return this.x+=e,this.y+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this}subScalar(e){return this.x-=e,this.y-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this}multiply(e){return this.x*=e.x,this.y*=e.y,this}multiplyScalar(e){return this.x*=e,this.y*=e,this}divide(e){return this.x/=e.x,this.y/=e.y,this}divideScalar(e){return this.multiplyScalar(1/e)}applyMatrix3(e){let t=this.x,n=this.y,r=e.elements;return this.x=r[0]*t+r[3]*n+r[6],this.y=r[1]*t+r[4]*n+r[7],this}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this}clamp(e,t){return this.x=mt(this.x,e.x,t.x),this.y=mt(this.y,e.y,t.y),this}clampScalar(e,t){return this.x=mt(this.x,e,t),this.y=mt(this.y,e,t),this}clampLength(e,t){let n=this.length();return this.divideScalar(n||1).multiplyScalar(mt(n,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this}negate(){return this.x=-this.x,this.y=-this.y,this}dot(e){return this.x*e.x+this.y*e.y}cross(e){return this.x*e.y-this.y*e.x}lengthSq(){return this.x*this.x+this.y*this.y}length(){return Math.sqrt(this.x*this.x+this.y*this.y)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)}normalize(){return this.divideScalar(this.length()||1)}angle(){return Math.atan2(-this.y,-this.x)+Math.PI}angleTo(e){let t=Math.sqrt(this.lengthSq()*e.lengthSq());if(t===0)return Math.PI/2;let n=this.dot(e)/t;return Math.acos(mt(n,-1,1))}distanceTo(e){return Math.sqrt(this.distanceToSquared(e))}distanceToSquared(e){let t=this.x-e.x,n=this.y-e.y;return t*t+n*n}manhattanDistanceTo(e){return Math.abs(this.x-e.x)+Math.abs(this.y-e.y)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this}lerpVectors(e,t,n){return this.x=e.x+(t.x-e.x)*n,this.y=e.y+(t.y-e.y)*n,this}equals(e){return e.x===this.x&&e.y===this.y}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this}rotateAround(e,t){let n=Math.cos(t),r=Math.sin(t),s=this.x-e.x,a=this.y-e.y;return this.x=s*n-a*r+e.x,this.y=s*r+a*n+e.y,this}random(){return this.x=Math.random(),this.y=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y}},It=class{constructor(e=0,t=0,n=0,r=1){this.isQuaternion=!0,this._x=e,this._y=t,this._z=n,this._w=r}static slerpFlat(e,t,n,r,s,a,o){let c=n[r+0],h=n[r+1],l=n[r+2],u=n[r+3],d=s[a+0],p=s[a+1],f=s[a+2],g=s[a+3];if(o===0)return e[t+0]=c,e[t+1]=h,e[t+2]=l,void(e[t+3]=u);if(o===1)return e[t+0]=d,e[t+1]=p,e[t+2]=f,void(e[t+3]=g);if(u!==g||c!==d||h!==p||l!==f){let m=1-o,v=c*d+h*p+l*f+u*g,x=v>=0?1:-1,_=1-v*v;if(_>Number.EPSILON){let w=Math.sqrt(_),P=Math.atan2(w,v*x);m=Math.sin(m*P)/w,o=Math.sin(o*P)/w}let b=o*x;if(c=c*m+d*b,h=h*m+p*b,l=l*m+f*b,u=u*m+g*b,m===1-o){let w=1/Math.sqrt(c*c+h*h+l*l+u*u);c*=w,h*=w,l*=w,u*=w}}e[t]=c,e[t+1]=h,e[t+2]=l,e[t+3]=u}static multiplyQuaternionsFlat(e,t,n,r,s,a){let o=n[r],c=n[r+1],h=n[r+2],l=n[r+3],u=s[a],d=s[a+1],p=s[a+2],f=s[a+3];return e[t]=o*f+l*u+c*p-h*d,e[t+1]=c*f+l*d+h*u-o*p,e[t+2]=h*f+l*p+o*d-c*u,e[t+3]=l*f-o*u-c*d-h*p,e}get x(){return this._x}set x(e){this._x=e,this._onChangeCallback()}get y(){return this._y}set y(e){this._y=e,this._onChangeCallback()}get z(){return this._z}set z(e){this._z=e,this._onChangeCallback()}get w(){return this._w}set w(e){this._w=e,this._onChangeCallback()}set(e,t,n,r){return this._x=e,this._y=t,this._z=n,this._w=r,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._w)}copy(e){return this._x=e.x,this._y=e.y,this._z=e.z,this._w=e.w,this._onChangeCallback(),this}setFromEuler(e,t=!0){let n=e._x,r=e._y,s=e._z,a=e._order,o=Math.cos,c=Math.sin,h=o(n/2),l=o(r/2),u=o(s/2),d=c(n/2),p=c(r/2),f=c(s/2);switch(a){case"XYZ":this._x=d*l*u+h*p*f,this._y=h*p*u-d*l*f,this._z=h*l*f+d*p*u,this._w=h*l*u-d*p*f;break;case"YXZ":this._x=d*l*u+h*p*f,this._y=h*p*u-d*l*f,this._z=h*l*f-d*p*u,this._w=h*l*u+d*p*f;break;case"ZXY":this._x=d*l*u-h*p*f,this._y=h*p*u+d*l*f,this._z=h*l*f+d*p*u,this._w=h*l*u-d*p*f;break;case"ZYX":this._x=d*l*u-h*p*f,this._y=h*p*u+d*l*f,this._z=h*l*f-d*p*u,this._w=h*l*u+d*p*f;break;case"YZX":this._x=d*l*u+h*p*f,this._y=h*p*u+d*l*f,this._z=h*l*f-d*p*u,this._w=h*l*u-d*p*f;break;case"XZY":this._x=d*l*u-h*p*f,this._y=h*p*u-d*l*f,this._z=h*l*f+d*p*u,this._w=h*l*u+d*p*f;break;default:console.warn("THREE.Quaternion: .setFromEuler() encountered an unknown order: "+a)}return t===!0&&this._onChangeCallback(),this}setFromAxisAngle(e,t){let n=t/2,r=Math.sin(n);return this._x=e.x*r,this._y=e.y*r,this._z=e.z*r,this._w=Math.cos(n),this._onChangeCallback(),this}setFromRotationMatrix(e){let t=e.elements,n=t[0],r=t[4],s=t[8],a=t[1],o=t[5],c=t[9],h=t[2],l=t[6],u=t[10],d=n+o+u;if(d>0){let p=.5/Math.sqrt(d+1);this._w=.25/p,this._x=(l-c)*p,this._y=(s-h)*p,this._z=(a-r)*p}else if(n>o&&n>u){let p=2*Math.sqrt(1+n-o-u);this._w=(l-c)/p,this._x=.25*p,this._y=(r+a)/p,this._z=(s+h)/p}else if(o>u){let p=2*Math.sqrt(1+o-n-u);this._w=(s-h)/p,this._x=(r+a)/p,this._y=.25*p,this._z=(c+l)/p}else{let p=2*Math.sqrt(1+u-n-o);this._w=(a-r)/p,this._x=(s+h)/p,this._y=(c+l)/p,this._z=.25*p}return this._onChangeCallback(),this}setFromUnitVectors(e,t){let n=e.dot(t)+1;return n<1e-8?(n=0,Math.abs(e.x)>Math.abs(e.z)?(this._x=-e.y,this._y=e.x,this._z=0,this._w=n):(this._x=0,this._y=-e.z,this._z=e.y,this._w=n)):(this._x=e.y*t.z-e.z*t.y,this._y=e.z*t.x-e.x*t.z,this._z=e.x*t.y-e.y*t.x,this._w=n),this.normalize()}angleTo(e){return 2*Math.acos(Math.abs(mt(this.dot(e),-1,1)))}rotateTowards(e,t){let n=this.angleTo(e);if(n===0)return this;let r=Math.min(1,t/n);return this.slerp(e,r),this}identity(){return this.set(0,0,0,1)}invert(){return this.conjugate()}conjugate(){return this._x*=-1,this._y*=-1,this._z*=-1,this._onChangeCallback(),this}dot(e){return this._x*e._x+this._y*e._y+this._z*e._z+this._w*e._w}lengthSq(){return this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w}length(){return Math.sqrt(this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w)}normalize(){let e=this.length();return e===0?(this._x=0,this._y=0,this._z=0,this._w=1):(e=1/e,this._x=this._x*e,this._y=this._y*e,this._z=this._z*e,this._w=this._w*e),this._onChangeCallback(),this}multiply(e){return this.multiplyQuaternions(this,e)}premultiply(e){return this.multiplyQuaternions(e,this)}multiplyQuaternions(e,t){let n=e._x,r=e._y,s=e._z,a=e._w,o=t._x,c=t._y,h=t._z,l=t._w;return this._x=n*l+a*o+r*h-s*c,this._y=r*l+a*c+s*o-n*h,this._z=s*l+a*h+n*c-r*o,this._w=a*l-n*o-r*c-s*h,this._onChangeCallback(),this}slerp(e,t){if(t===0)return this;if(t===1)return this.copy(e);let n=this._x,r=this._y,s=this._z,a=this._w,o=a*e._w+n*e._x+r*e._y+s*e._z;if(o<0?(this._w=-e._w,this._x=-e._x,this._y=-e._y,this._z=-e._z,o=-o):this.copy(e),o>=1)return this._w=a,this._x=n,this._y=r,this._z=s,this;let c=1-o*o;if(c<=Number.EPSILON){let p=1-t;return this._w=p*a+t*this._w,this._x=p*n+t*this._x,this._y=p*r+t*this._y,this._z=p*s+t*this._z,this.normalize(),this}let h=Math.sqrt(c),l=Math.atan2(h,o),u=Math.sin((1-t)*l)/h,d=Math.sin(t*l)/h;return this._w=a*u+this._w*d,this._x=n*u+this._x*d,this._y=r*u+this._y*d,this._z=s*u+this._z*d,this._onChangeCallback(),this}slerpQuaternions(e,t,n){return this.copy(e).slerp(t,n)}random(){let e=2*Math.PI*Math.random(),t=2*Math.PI*Math.random(),n=Math.random(),r=Math.sqrt(1-n),s=Math.sqrt(n);return this.set(r*Math.sin(e),r*Math.cos(e),s*Math.sin(t),s*Math.cos(t))}equals(e){return e._x===this._x&&e._y===this._y&&e._z===this._z&&e._w===this._w}fromArray(e,t=0){return this._x=e[t],this._y=e[t+1],this._z=e[t+2],this._w=e[t+3],this._onChangeCallback(),this}toArray(e=[],t=0){return e[t]=this._x,e[t+1]=this._y,e[t+2]=this._z,e[t+3]=this._w,e}fromBufferAttribute(e,t){return this._x=e.getX(t),this._y=e.getY(t),this._z=e.getZ(t),this._w=e.getW(t),this._onChangeCallback(),this}toJSON(){return this.toArray()}_onChange(e){return this._onChangeCallback=e,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._w}},R=class i{constructor(e=0,t=0,n=0){i.prototype.isVector3=!0,this.x=e,this.y=t,this.z=n}set(e,t,n){return n===void 0&&(n=this.z),this.x=e,this.y=t,this.z=n,this}setScalar(e){return this.x=e,this.y=e,this.z=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setZ(e){return this.z=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;case 2:this.z=t;break;default:throw new Error("index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;case 2:return this.z;default:throw new Error("index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y,this.z)}copy(e){return this.x=e.x,this.y=e.y,this.z=e.z,this}add(e){return this.x+=e.x,this.y+=e.y,this.z+=e.z,this}addScalar(e){return this.x+=e,this.y+=e,this.z+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this.z=e.z+t.z,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this.z+=e.z*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this.z-=e.z,this}subScalar(e){return this.x-=e,this.y-=e,this.z-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this.z=e.z-t.z,this}multiply(e){return this.x*=e.x,this.y*=e.y,this.z*=e.z,this}multiplyScalar(e){return this.x*=e,this.y*=e,this.z*=e,this}multiplyVectors(e,t){return this.x=e.x*t.x,this.y=e.y*t.y,this.z=e.z*t.z,this}applyEuler(e){return this.applyQuaternion(Ld.setFromEuler(e))}applyAxisAngle(e,t){return this.applyQuaternion(Ld.setFromAxisAngle(e,t))}applyMatrix3(e){let t=this.x,n=this.y,r=this.z,s=e.elements;return this.x=s[0]*t+s[3]*n+s[6]*r,this.y=s[1]*t+s[4]*n+s[7]*r,this.z=s[2]*t+s[5]*n+s[8]*r,this}applyNormalMatrix(e){return this.applyMatrix3(e).normalize()}applyMatrix4(e){let t=this.x,n=this.y,r=this.z,s=e.elements,a=1/(s[3]*t+s[7]*n+s[11]*r+s[15]);return this.x=(s[0]*t+s[4]*n+s[8]*r+s[12])*a,this.y=(s[1]*t+s[5]*n+s[9]*r+s[13])*a,this.z=(s[2]*t+s[6]*n+s[10]*r+s[14])*a,this}applyQuaternion(e){let t=this.x,n=this.y,r=this.z,s=e.x,a=e.y,o=e.z,c=e.w,h=2*(a*r-o*n),l=2*(o*t-s*r),u=2*(s*n-a*t);return this.x=t+c*h+a*u-o*l,this.y=n+c*l+o*h-s*u,this.z=r+c*u+s*l-a*h,this}project(e){return this.applyMatrix4(e.matrixWorldInverse).applyMatrix4(e.projectionMatrix)}unproject(e){return this.applyMatrix4(e.projectionMatrixInverse).applyMatrix4(e.matrixWorld)}transformDirection(e){let t=this.x,n=this.y,r=this.z,s=e.elements;return this.x=s[0]*t+s[4]*n+s[8]*r,this.y=s[1]*t+s[5]*n+s[9]*r,this.z=s[2]*t+s[6]*n+s[10]*r,this.normalize()}divide(e){return this.x/=e.x,this.y/=e.y,this.z/=e.z,this}divideScalar(e){return this.multiplyScalar(1/e)}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this.z=Math.min(this.z,e.z),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this.z=Math.max(this.z,e.z),this}clamp(e,t){return this.x=mt(this.x,e.x,t.x),this.y=mt(this.y,e.y,t.y),this.z=mt(this.z,e.z,t.z),this}clampScalar(e,t){return this.x=mt(this.x,e,t),this.y=mt(this.y,e,t),this.z=mt(this.z,e,t),this}clampLength(e,t){let n=this.length();return this.divideScalar(n||1).multiplyScalar(mt(n,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this}dot(e){return this.x*e.x+this.y*e.y+this.z*e.z}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)}normalize(){return this.divideScalar(this.length()||1)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this.z+=(e.z-this.z)*t,this}lerpVectors(e,t,n){return this.x=e.x+(t.x-e.x)*n,this.y=e.y+(t.y-e.y)*n,this.z=e.z+(t.z-e.z)*n,this}cross(e){return this.crossVectors(this,e)}crossVectors(e,t){let n=e.x,r=e.y,s=e.z,a=t.x,o=t.y,c=t.z;return this.x=r*c-s*o,this.y=s*a-n*c,this.z=n*o-r*a,this}projectOnVector(e){let t=e.lengthSq();if(t===0)return this.set(0,0,0);let n=e.dot(this)/t;return this.copy(e).multiplyScalar(n)}projectOnPlane(e){return Oc.copy(this).projectOnVector(e),this.sub(Oc)}reflect(e){return this.sub(Oc.copy(e).multiplyScalar(2*this.dot(e)))}angleTo(e){let t=Math.sqrt(this.lengthSq()*e.lengthSq());if(t===0)return Math.PI/2;let n=this.dot(e)/t;return Math.acos(mt(n,-1,1))}distanceTo(e){return Math.sqrt(this.distanceToSquared(e))}distanceToSquared(e){let t=this.x-e.x,n=this.y-e.y,r=this.z-e.z;return t*t+n*n+r*r}manhattanDistanceTo(e){return Math.abs(this.x-e.x)+Math.abs(this.y-e.y)+Math.abs(this.z-e.z)}setFromSpherical(e){return this.setFromSphericalCoords(e.radius,e.phi,e.theta)}setFromSphericalCoords(e,t,n){let r=Math.sin(t)*e;return this.x=r*Math.sin(n),this.y=Math.cos(t)*e,this.z=r*Math.cos(n),this}setFromCylindrical(e){return this.setFromCylindricalCoords(e.radius,e.theta,e.y)}setFromCylindricalCoords(e,t,n){return this.x=e*Math.sin(t),this.y=n,this.z=e*Math.cos(t),this}setFromMatrixPosition(e){let t=e.elements;return this.x=t[12],this.y=t[13],this.z=t[14],this}setFromMatrixScale(e){let t=this.setFromMatrixColumn(e,0).length(),n=this.setFromMatrixColumn(e,1).length(),r=this.setFromMatrixColumn(e,2).length();return this.x=t,this.y=n,this.z=r,this}setFromMatrixColumn(e,t){return this.fromArray(e.elements,4*t)}setFromMatrix3Column(e,t){return this.fromArray(e.elements,3*t)}setFromEuler(e){return this.x=e._x,this.y=e._y,this.z=e._z,this}setFromColor(e){return this.x=e.r,this.y=e.g,this.z=e.b,this}equals(e){return e.x===this.x&&e.y===this.y&&e.z===this.z}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this.z=e[t+2],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e[t+2]=this.z,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this.z=e.getZ(t),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this}randomDirection(){let e=Math.random()*Math.PI*2,t=2*Math.random()-1,n=Math.sqrt(1-t*t);return this.x=n*Math.cos(e),this.y=t,this.z=n*Math.sin(e),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z}},Oc=new R,Ld=new It,ct=class i{constructor(e,t,n,r,s,a,o,c,h){i.prototype.isMatrix3=!0,this.elements=[1,0,0,0,1,0,0,0,1],e!==void 0&&this.set(e,t,n,r,s,a,o,c,h)}set(e,t,n,r,s,a,o,c,h){let l=this.elements;return l[0]=e,l[1]=r,l[2]=o,l[3]=t,l[4]=s,l[5]=c,l[6]=n,l[7]=a,l[8]=h,this}identity(){return this.set(1,0,0,0,1,0,0,0,1),this}copy(e){let t=this.elements,n=e.elements;return t[0]=n[0],t[1]=n[1],t[2]=n[2],t[3]=n[3],t[4]=n[4],t[5]=n[5],t[6]=n[6],t[7]=n[7],t[8]=n[8],this}extractBasis(e,t,n){return e.setFromMatrix3Column(this,0),t.setFromMatrix3Column(this,1),n.setFromMatrix3Column(this,2),this}setFromMatrix4(e){let t=e.elements;return this.set(t[0],t[4],t[8],t[1],t[5],t[9],t[2],t[6],t[10]),this}multiply(e){return this.multiplyMatrices(this,e)}premultiply(e){return this.multiplyMatrices(e,this)}multiplyMatrices(e,t){let n=e.elements,r=t.elements,s=this.elements,a=n[0],o=n[3],c=n[6],h=n[1],l=n[4],u=n[7],d=n[2],p=n[5],f=n[8],g=r[0],m=r[3],v=r[6],x=r[1],_=r[4],b=r[7],w=r[2],P=r[5],F=r[8];return s[0]=a*g+o*x+c*w,s[3]=a*m+o*_+c*P,s[6]=a*v+o*b+c*F,s[1]=h*g+l*x+u*w,s[4]=h*m+l*_+u*P,s[7]=h*v+l*b+u*F,s[2]=d*g+p*x+f*w,s[5]=d*m+p*_+f*P,s[8]=d*v+p*b+f*F,this}multiplyScalar(e){let t=this.elements;return t[0]*=e,t[3]*=e,t[6]*=e,t[1]*=e,t[4]*=e,t[7]*=e,t[2]*=e,t[5]*=e,t[8]*=e,this}determinant(){let e=this.elements,t=e[0],n=e[1],r=e[2],s=e[3],a=e[4],o=e[5],c=e[6],h=e[7],l=e[8];return t*a*l-t*o*h-n*s*l+n*o*c+r*s*h-r*a*c}invert(){let e=this.elements,t=e[0],n=e[1],r=e[2],s=e[3],a=e[4],o=e[5],c=e[6],h=e[7],l=e[8],u=l*a-o*h,d=o*c-l*s,p=h*s-a*c,f=t*u+n*d+r*p;if(f===0)return this.set(0,0,0,0,0,0,0,0,0);let g=1/f;return e[0]=u*g,e[1]=(r*h-l*n)*g,e[2]=(o*n-r*a)*g,e[3]=d*g,e[4]=(l*t-r*c)*g,e[5]=(r*s-o*t)*g,e[6]=p*g,e[7]=(n*c-h*t)*g,e[8]=(a*t-n*s)*g,this}transpose(){let e,t=this.elements;return e=t[1],t[1]=t[3],t[3]=e,e=t[2],t[2]=t[6],t[6]=e,e=t[5],t[5]=t[7],t[7]=e,this}getNormalMatrix(e){return this.setFromMatrix4(e).invert().transpose()}transposeIntoArray(e){let t=this.elements;return e[0]=t[0],e[1]=t[3],e[2]=t[6],e[3]=t[1],e[4]=t[4],e[5]=t[7],e[6]=t[2],e[7]=t[5],e[8]=t[8],this}setUvTransform(e,t,n,r,s,a,o){let c=Math.cos(s),h=Math.sin(s);return this.set(n*c,n*h,-n*(c*a+h*o)+a+e,-r*h,r*c,-r*(-h*a+c*o)+o+t,0,0,1),this}scale(e,t){return this.premultiply(zc.makeScale(e,t)),this}rotate(e){return this.premultiply(zc.makeRotation(-e)),this}translate(e,t){return this.premultiply(zc.makeTranslation(e,t)),this}makeTranslation(e,t){return e.isVector2?this.set(1,0,e.x,0,1,e.y,0,0,1):this.set(1,0,e,0,1,t,0,0,1),this}makeRotation(e){let t=Math.cos(e),n=Math.sin(e);return this.set(t,-n,0,n,t,0,0,0,1),this}makeScale(e,t){return this.set(e,0,0,0,t,0,0,0,1),this}equals(e){let t=this.elements,n=e.elements;for(let r=0;r<9;r++)if(t[r]!==n[r])return!1;return!0}fromArray(e,t=0){for(let n=0;n<9;n++)this.elements[n]=e[n+t];return this}toArray(e=[],t=0){let n=this.elements;return e[t]=n[0],e[t+1]=n[1],e[t+2]=n[2],e[t+3]=n[3],e[t+4]=n[4],e[t+5]=n[5],e[t+6]=n[6],e[t+7]=n[7],e[t+8]=n[8],e}clone(){return new this.constructor().fromArray(this.elements)}},zc=new ct;function du(i){for(let e=i.length-1;e>=0;--e)if(i[e]>=65535)return!0;return!1}function Ds(i){return document.createElementNS("http://www.w3.org/1999/xhtml",i)}function tf(){let i=Ds("canvas");return i.style.display="block",i}var Dd={};function Us(i){i in Dd||(Dd[i]=!0,console.warn(i))}function nf(i,e,t){return new Promise(function(n,r){setTimeout(function s(){switch(i.clientWaitSync(e,i.SYNC_FLUSH_COMMANDS_BIT,0)){case i.WAIT_FAILED:r();break;case i.TIMEOUT_EXPIRED:setTimeout(s,t);break;default:n()}},t)})}var Ud=new ct().set(.4123908,.3575843,.1804808,.212639,.7151687,.0721923,.0193308,.1191948,.9505322),Nd=new ct().set(3.2409699,-1.5373832,-.4986108,-.9692436,1.8759675,.0415551,.0556301,-.203977,1.0569715);function R0(){let i={enabled:!0,workingColorSpace:Vr,spaces:{},convert:function(r,s,a){return this.enabled!==!1&&s!==a&&s&&a&&(this.spaces[s].transfer===yt&&(r.r=ki(r.r),r.g=ki(r.g),r.b=ki(r.b)),this.spaces[s].primaries!==this.spaces[a].primaries&&(r.applyMatrix3(this.spaces[s].toXYZ),r.applyMatrix3(this.spaces[a].fromXYZ)),this.spaces[a].transfer===yt&&(r.r=Ps(r.r),r.g=Ps(r.g),r.b=Ps(r.b))),r},workingToColorSpace:function(r,s){return this.convert(r,this.workingColorSpace,s)},colorSpaceToWorking:function(r,s){return this.convert(r,s,this.workingColorSpace)},getPrimaries:function(r){return this.spaces[r].primaries},getTransfer:function(r){return r===""?wa:this.spaces[r].transfer},getToneMappingMode:function(r){return this.spaces[r].outputColorSpaceConfig.toneMappingMode||"standard"},getLuminanceCoefficients:function(r,s=this.workingColorSpace){return r.fromArray(this.spaces[s].luminanceCoefficients)},define:function(r){Object.assign(this.spaces,r)},_getMatrix:function(r,s,a){return r.copy(this.spaces[s].toXYZ).multiply(this.spaces[a].fromXYZ)},_getDrawingBufferColorSpace:function(r){return this.spaces[r].outputColorSpaceConfig.drawingBufferColorSpace},_getUnpackColorSpace:function(r=this.workingColorSpace){return this.spaces[r].workingColorSpaceConfig.unpackColorSpace},fromWorkingColorSpace:function(r,s){return Us("THREE.ColorManagement: .fromWorkingColorSpace() has been renamed to .workingToColorSpace()."),i.workingToColorSpace(r,s)},toWorkingColorSpace:function(r,s){return Us("THREE.ColorManagement: .toWorkingColorSpace() has been renamed to .colorSpaceToWorking()."),i.colorSpaceToWorking(r,s)}},e=[.64,.33,.3,.6,.15,.06],t=[.2126,.7152,.0722],n=[.3127,.329];return i.define({[Vr]:{primaries:e,whitePoint:n,transfer:wa,toXYZ:Ud,fromXYZ:Nd,luminanceCoefficients:t,workingColorSpaceConfig:{unpackColorSpace:Ct},outputColorSpaceConfig:{drawingBufferColorSpace:Ct}},[Ct]:{primaries:e,whitePoint:n,transfer:yt,toXYZ:Ud,fromXYZ:Nd,luminanceCoefficients:t,outputColorSpaceConfig:{drawingBufferColorSpace:Ct}}}),i}var gt=R0();function ki(i){return i<.04045?.0773993808*i:Math.pow(.9478672986*i+.0521327014,2.4)}function Ps(i){return i<.0031308?12.92*i:1.055*Math.pow(i,.41666)-.055}var ms,$o=class{static getDataURL(e,t="image/png"){if(/^data:/i.test(e.src)||typeof HTMLCanvasElement=="undefined")return e.src;let n;if(e instanceof HTMLCanvasElement)n=e;else{ms===void 0&&(ms=Ds("canvas")),ms.width=e.width,ms.height=e.height;let r=ms.getContext("2d");e instanceof ImageData?r.putImageData(e,0,0):r.drawImage(e,0,0,e.width,e.height),n=ms}return n.toDataURL(t)}static sRGBToLinear(e){if(typeof HTMLImageElement!="undefined"&&e instanceof HTMLImageElement||typeof HTMLCanvasElement!="undefined"&&e instanceof HTMLCanvasElement||typeof ImageBitmap!="undefined"&&e instanceof ImageBitmap){let t=Ds("canvas");t.width=e.width,t.height=e.height;let n=t.getContext("2d");n.drawImage(e,0,0,e.width,e.height);let r=n.getImageData(0,0,e.width,e.height),s=r.data;for(let a=0;a<s.length;a++)s[a]=255*ki(s[a]/255);return n.putImageData(r,0,0),t}if(e.data){let t=e.data.slice(0);for(let n=0;n<t.length;n++)t instanceof Uint8Array||t instanceof Uint8ClampedArray?t[n]=Math.floor(255*ki(t[n]/255)):t[n]=ki(t[n]);return{data:t,width:e.width,height:e.height}}return console.warn("THREE.ImageUtils.sRGBToLinear(): Unsupported image type. No color space conversion applied."),e}},C0=0,Ns=class{constructor(e=null){this.isSource=!0,Object.defineProperty(this,"id",{value:C0++}),this.uuid=$r(),this.data=e,this.dataReady=!0,this.version=0}getSize(e){let t=this.data;return typeof HTMLVideoElement!="undefined"&&t instanceof HTMLVideoElement?e.set(t.videoWidth,t.videoHeight,0):t instanceof VideoFrame?e.set(t.displayHeight,t.displayWidth,0):t!==null?e.set(t.width,t.height,t.depth||0):e.set(0,0,0),e}set needsUpdate(e){e===!0&&this.version++}toJSON(e){let t=e===void 0||typeof e=="string";if(!t&&e.images[this.uuid]!==void 0)return e.images[this.uuid];let n={uuid:this.uuid,url:""},r=this.data;if(r!==null){let s;if(Array.isArray(r)){s=[];for(let a=0,o=r.length;a<o;a++)r[a].isDataTexture?s.push(kc(r[a].image)):s.push(kc(r[a]))}else s=kc(r);n.url=s}return t||(e.images[this.uuid]=n),n}};function kc(i){return typeof HTMLImageElement!="undefined"&&i instanceof HTMLImageElement||typeof HTMLCanvasElement!="undefined"&&i instanceof HTMLCanvasElement||typeof ImageBitmap!="undefined"&&i instanceof ImageBitmap?$o.getDataURL(i):i.data?{data:Array.from(i.data),width:i.width,height:i.height,type:i.data.constructor.name}:(console.warn("THREE.Texture: Unable to serialize Texture."),{})}var P0=0,Hc=new R,un=class i extends Gi{constructor(e=i.DEFAULT_IMAGE,t=i.DEFAULT_MAPPING,n=1001,r=1001,s=1006,a=1008,o=1023,c=1009,h=i.DEFAULT_ANISOTROPY,l=""){super(),this.isTexture=!0,Object.defineProperty(this,"id",{value:P0++}),this.uuid=$r(),this.name="",this.source=new Ns(e),this.mipmaps=[],this.mapping=t,this.channel=0,this.wrapS=n,this.wrapT=r,this.magFilter=s,this.minFilter=a,this.anisotropy=h,this.format=o,this.internalFormat=null,this.type=c,this.offset=new me(0,0),this.repeat=new me(1,1),this.center=new me(0,0),this.rotation=0,this.matrixAutoUpdate=!0,this.matrix=new ct,this.generateMipmaps=!0,this.premultiplyAlpha=!1,this.flipY=!0,this.unpackAlignment=4,this.colorSpace=l,this.userData={},this.updateRanges=[],this.version=0,this.onUpdate=null,this.renderTarget=null,this.isRenderTargetTexture=!1,this.isArrayTexture=!!(e&&e.depth&&e.depth>1),this.pmremVersion=0}get width(){return this.source.getSize(Hc).x}get height(){return this.source.getSize(Hc).y}get depth(){return this.source.getSize(Hc).z}get image(){return this.source.data}set image(e=null){this.source.data=e}updateMatrix(){this.matrix.setUvTransform(this.offset.x,this.offset.y,this.repeat.x,this.repeat.y,this.rotation,this.center.x,this.center.y)}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}clone(){return new this.constructor().copy(this)}copy(e){return this.name=e.name,this.source=e.source,this.mipmaps=e.mipmaps.slice(0),this.mapping=e.mapping,this.channel=e.channel,this.wrapS=e.wrapS,this.wrapT=e.wrapT,this.magFilter=e.magFilter,this.minFilter=e.minFilter,this.anisotropy=e.anisotropy,this.format=e.format,this.internalFormat=e.internalFormat,this.type=e.type,this.offset.copy(e.offset),this.repeat.copy(e.repeat),this.center.copy(e.center),this.rotation=e.rotation,this.matrixAutoUpdate=e.matrixAutoUpdate,this.matrix.copy(e.matrix),this.generateMipmaps=e.generateMipmaps,this.premultiplyAlpha=e.premultiplyAlpha,this.flipY=e.flipY,this.unpackAlignment=e.unpackAlignment,this.colorSpace=e.colorSpace,this.renderTarget=e.renderTarget,this.isRenderTargetTexture=e.isRenderTargetTexture,this.isArrayTexture=e.isArrayTexture,this.userData=JSON.parse(JSON.stringify(e.userData)),this.needsUpdate=!0,this}setValues(e){for(let t in e){let n=e[t];if(n===void 0){console.warn(`THREE.Texture.setValues(): parameter '${t}' has value of undefined.`);continue}let r=this[t];r!==void 0?r&&n&&r.isVector2&&n.isVector2||r&&n&&r.isVector3&&n.isVector3||r&&n&&r.isMatrix3&&n.isMatrix3?r.copy(n):this[t]=n:console.warn(`THREE.Texture.setValues(): property '${t}' does not exist.`)}}toJSON(e){let t=e===void 0||typeof e=="string";if(!t&&e.textures[this.uuid]!==void 0)return e.textures[this.uuid];let n={metadata:{version:4.7,type:"Texture",generator:"Texture.toJSON"},uuid:this.uuid,name:this.name,image:this.source.toJSON(e).uuid,mapping:this.mapping,channel:this.channel,repeat:[this.repeat.x,this.repeat.y],offset:[this.offset.x,this.offset.y],center:[this.center.x,this.center.y],rotation:this.rotation,wrap:[this.wrapS,this.wrapT],format:this.format,internalFormat:this.internalFormat,type:this.type,colorSpace:this.colorSpace,minFilter:this.minFilter,magFilter:this.magFilter,anisotropy:this.anisotropy,flipY:this.flipY,generateMipmaps:this.generateMipmaps,premultiplyAlpha:this.premultiplyAlpha,unpackAlignment:this.unpackAlignment};return Object.keys(this.userData).length>0&&(n.userData=this.userData),t||(e.textures[this.uuid]=n),n}dispose(){this.dispatchEvent({type:"dispose"})}transformUv(e){if(this.mapping!==Rh)return e;if(e.applyMatrix3(this.matrix),e.x<0||e.x>1)switch(this.wrapS){case _i:e.x=e.x-Math.floor(e.x);break;case Is:e.x=e.x<0?0:1;break;case Zo:Math.abs(Math.floor(e.x)%2)===1?e.x=Math.ceil(e.x)-e.x:e.x=e.x-Math.floor(e.x)}if(e.y<0||e.y>1)switch(this.wrapT){case _i:e.y=e.y-Math.floor(e.y);break;case Is:e.y=e.y<0?0:1;break;case Zo:Math.abs(Math.floor(e.y)%2)===1?e.y=Math.ceil(e.y)-e.y:e.y=e.y-Math.floor(e.y)}return this.flipY&&(e.y=1-e.y),e}set needsUpdate(e){e===!0&&(this.version++,this.source.needsUpdate=!0)}set needsPMREMUpdate(e){e===!0&&this.pmremVersion++}};un.DEFAULT_IMAGE=null,un.DEFAULT_MAPPING=Rh,un.DEFAULT_ANISOTROPY=1;var Mt=class i{constructor(e=0,t=0,n=0,r=1){i.prototype.isVector4=!0,this.x=e,this.y=t,this.z=n,this.w=r}get width(){return this.z}set width(e){this.z=e}get height(){return this.w}set height(e){this.w=e}set(e,t,n,r){return this.x=e,this.y=t,this.z=n,this.w=r,this}setScalar(e){return this.x=e,this.y=e,this.z=e,this.w=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setZ(e){return this.z=e,this}setW(e){return this.w=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;case 2:this.z=t;break;case 3:this.w=t;break;default:throw new Error("index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;case 2:return this.z;case 3:return this.w;default:throw new Error("index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y,this.z,this.w)}copy(e){return this.x=e.x,this.y=e.y,this.z=e.z,this.w=e.w!==void 0?e.w:1,this}add(e){return this.x+=e.x,this.y+=e.y,this.z+=e.z,this.w+=e.w,this}addScalar(e){return this.x+=e,this.y+=e,this.z+=e,this.w+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this.z=e.z+t.z,this.w=e.w+t.w,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this.z+=e.z*t,this.w+=e.w*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this.z-=e.z,this.w-=e.w,this}subScalar(e){return this.x-=e,this.y-=e,this.z-=e,this.w-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this.z=e.z-t.z,this.w=e.w-t.w,this}multiply(e){return this.x*=e.x,this.y*=e.y,this.z*=e.z,this.w*=e.w,this}multiplyScalar(e){return this.x*=e,this.y*=e,this.z*=e,this.w*=e,this}applyMatrix4(e){let t=this.x,n=this.y,r=this.z,s=this.w,a=e.elements;return this.x=a[0]*t+a[4]*n+a[8]*r+a[12]*s,this.y=a[1]*t+a[5]*n+a[9]*r+a[13]*s,this.z=a[2]*t+a[6]*n+a[10]*r+a[14]*s,this.w=a[3]*t+a[7]*n+a[11]*r+a[15]*s,this}divide(e){return this.x/=e.x,this.y/=e.y,this.z/=e.z,this.w/=e.w,this}divideScalar(e){return this.multiplyScalar(1/e)}setAxisAngleFromQuaternion(e){this.w=2*Math.acos(e.w);let t=Math.sqrt(1-e.w*e.w);return t<1e-4?(this.x=1,this.y=0,this.z=0):(this.x=e.x/t,this.y=e.y/t,this.z=e.z/t),this}setAxisAngleFromRotationMatrix(e){let t,n,r,s,c=e.elements,h=c[0],l=c[4],u=c[8],d=c[1],p=c[5],f=c[9],g=c[2],m=c[6],v=c[10];if(Math.abs(l-d)<.01&&Math.abs(u-g)<.01&&Math.abs(f-m)<.01){if(Math.abs(l+d)<.1&&Math.abs(u+g)<.1&&Math.abs(f+m)<.1&&Math.abs(h+p+v-3)<.1)return this.set(1,0,0,0),this;t=Math.PI;let _=(h+1)/2,b=(p+1)/2,w=(v+1)/2,P=(l+d)/4,F=(u+g)/4,N=(f+m)/4;return _>b&&_>w?_<.01?(n=0,r=.707106781,s=.707106781):(n=Math.sqrt(_),r=P/n,s=F/n):b>w?b<.01?(n=.707106781,r=0,s=.707106781):(r=Math.sqrt(b),n=P/r,s=N/r):w<.01?(n=.707106781,r=.707106781,s=0):(s=Math.sqrt(w),n=F/s,r=N/s),this.set(n,r,s,t),this}let x=Math.sqrt((m-f)*(m-f)+(u-g)*(u-g)+(d-l)*(d-l));return Math.abs(x)<.001&&(x=1),this.x=(m-f)/x,this.y=(u-g)/x,this.z=(d-l)/x,this.w=Math.acos((h+p+v-1)/2),this}setFromMatrixPosition(e){let t=e.elements;return this.x=t[12],this.y=t[13],this.z=t[14],this.w=t[15],this}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this.z=Math.min(this.z,e.z),this.w=Math.min(this.w,e.w),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this.z=Math.max(this.z,e.z),this.w=Math.max(this.w,e.w),this}clamp(e,t){return this.x=mt(this.x,e.x,t.x),this.y=mt(this.y,e.y,t.y),this.z=mt(this.z,e.z,t.z),this.w=mt(this.w,e.w,t.w),this}clampScalar(e,t){return this.x=mt(this.x,e,t),this.y=mt(this.y,e,t),this.z=mt(this.z,e,t),this.w=mt(this.w,e,t),this}clampLength(e,t){let n=this.length();return this.divideScalar(n||1).multiplyScalar(mt(n,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this.w=Math.floor(this.w),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this.w=Math.ceil(this.w),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this.w=Math.round(this.w),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this.w=Math.trunc(this.w),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this.w=-this.w,this}dot(e){return this.x*e.x+this.y*e.y+this.z*e.z+this.w*e.w}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)+Math.abs(this.w)}normalize(){return this.divideScalar(this.length()||1)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this.z+=(e.z-this.z)*t,this.w+=(e.w-this.w)*t,this}lerpVectors(e,t,n){return this.x=e.x+(t.x-e.x)*n,this.y=e.y+(t.y-e.y)*n,this.z=e.z+(t.z-e.z)*n,this.w=e.w+(t.w-e.w)*n,this}equals(e){return e.x===this.x&&e.y===this.y&&e.z===this.z&&e.w===this.w}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this.z=e[t+2],this.w=e[t+3],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e[t+2]=this.z,e[t+3]=this.w,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this.z=e.getZ(t),this.w=e.getW(t),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this.w=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z,yield this.w}},Qo=class extends Gi{constructor(e=1,t=1,n={}){super(),n=Object.assign({generateMipmaps:!1,internalFormat:null,minFilter:Mi,depthBuffer:!0,stencilBuffer:!1,resolveDepthBuffer:!0,resolveStencilBuffer:!0,depthTexture:null,samples:0,count:1,depth:1,multiview:!1},n),this.isRenderTarget=!0,this.width=e,this.height=t,this.depth=n.depth,this.scissor=new Mt(0,0,e,t),this.scissorTest=!1,this.viewport=new Mt(0,0,e,t);let r={width:e,height:t,depth:n.depth},s=new un(r);this.textures=[];let a=n.count;for(let o=0;o<a;o++)this.textures[o]=s.clone(),this.textures[o].isRenderTargetTexture=!0,this.textures[o].renderTarget=this;this._setTextureOptions(n),this.depthBuffer=n.depthBuffer,this.stencilBuffer=n.stencilBuffer,this.resolveDepthBuffer=n.resolveDepthBuffer,this.resolveStencilBuffer=n.resolveStencilBuffer,this._depthTexture=null,this.depthTexture=n.depthTexture,this.samples=n.samples,this.multiview=n.multiview}_setTextureOptions(e={}){let t={minFilter:Mi,generateMipmaps:!1,flipY:!1,internalFormat:null};e.mapping!==void 0&&(t.mapping=e.mapping),e.wrapS!==void 0&&(t.wrapS=e.wrapS),e.wrapT!==void 0&&(t.wrapT=e.wrapT),e.wrapR!==void 0&&(t.wrapR=e.wrapR),e.magFilter!==void 0&&(t.magFilter=e.magFilter),e.minFilter!==void 0&&(t.minFilter=e.minFilter),e.format!==void 0&&(t.format=e.format),e.type!==void 0&&(t.type=e.type),e.anisotropy!==void 0&&(t.anisotropy=e.anisotropy),e.colorSpace!==void 0&&(t.colorSpace=e.colorSpace),e.flipY!==void 0&&(t.flipY=e.flipY),e.generateMipmaps!==void 0&&(t.generateMipmaps=e.generateMipmaps),e.internalFormat!==void 0&&(t.internalFormat=e.internalFormat);for(let n=0;n<this.textures.length;n++)this.textures[n].setValues(t)}get texture(){return this.textures[0]}set texture(e){this.textures[0]=e}set depthTexture(e){this._depthTexture!==null&&(this._depthTexture.renderTarget=null),e!==null&&(e.renderTarget=this),this._depthTexture=e}get depthTexture(){return this._depthTexture}setSize(e,t,n=1){if(this.width!==e||this.height!==t||this.depth!==n){this.width=e,this.height=t,this.depth=n;for(let r=0,s=this.textures.length;r<s;r++)this.textures[r].image.width=e,this.textures[r].image.height=t,this.textures[r].image.depth=n,this.textures[r].isArrayTexture=this.textures[r].image.depth>1;this.dispose()}this.viewport.set(0,0,e,t),this.scissor.set(0,0,e,t)}clone(){return new this.constructor().copy(this)}copy(e){this.width=e.width,this.height=e.height,this.depth=e.depth,this.scissor.copy(e.scissor),this.scissorTest=e.scissorTest,this.viewport.copy(e.viewport),this.textures.length=0;for(let t=0,n=e.textures.length;t<n;t++){this.textures[t]=e.textures[t].clone(),this.textures[t].isRenderTargetTexture=!0,this.textures[t].renderTarget=this;let r=Object.assign({},e.textures[t].image);this.textures[t].source=new Ns(r)}return this.depthBuffer=e.depthBuffer,this.stencilBuffer=e.stencilBuffer,this.resolveDepthBuffer=e.resolveDepthBuffer,this.resolveStencilBuffer=e.resolveStencilBuffer,e.depthTexture!==null&&(this.depthTexture=e.depthTexture.clone()),this.samples=e.samples,this}dispose(){this.dispatchEvent({type:"dispose"})}},dn=class extends Qo{constructor(e=1,t=1,n={}){super(e,t,n),this.isWebGLRenderTarget=!0}},Ra=class extends un{constructor(e=null,t=1,n=1,r=1){super(null),this.isDataArrayTexture=!0,this.image={data:e,width:t,height:n,depth:r},this.magFilter=yi,this.minFilter=yi,this.wrapR=Is,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1,this.layerUpdates=new Set}addLayerUpdate(e){this.layerUpdates.add(e)}clearLayerUpdates(){this.layerUpdates.clear()}};var el=class extends un{constructor(e=null,t=1,n=1,r=1){super(null),this.isData3DTexture=!0,this.image={data:e,width:t,height:n,depth:r},this.magFilter=yi,this.minFilter=yi,this.wrapR=Is,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}};var Xn=class{constructor(e=new R(1/0,1/0,1/0),t=new R(-1/0,-1/0,-1/0)){this.isBox3=!0,this.min=e,this.max=t}set(e,t){return this.min.copy(e),this.max.copy(t),this}setFromArray(e){this.makeEmpty();for(let t=0,n=e.length;t<n;t+=3)this.expandByPoint(ei.fromArray(e,t));return this}setFromBufferAttribute(e){this.makeEmpty();for(let t=0,n=e.count;t<n;t++)this.expandByPoint(ei.fromBufferAttribute(e,t));return this}setFromPoints(e){this.makeEmpty();for(let t=0,n=e.length;t<n;t++)this.expandByPoint(e[t]);return this}setFromCenterAndSize(e,t){let n=ei.copy(t).multiplyScalar(.5);return this.min.copy(e).sub(n),this.max.copy(e).add(n),this}setFromObject(e,t=!1){return this.makeEmpty(),this.expandByObject(e,t)}clone(){return new this.constructor().copy(this)}copy(e){return this.min.copy(e.min),this.max.copy(e.max),this}makeEmpty(){return this.min.x=this.min.y=this.min.z=1/0,this.max.x=this.max.y=this.max.z=-1/0,this}isEmpty(){return this.max.x<this.min.x||this.max.y<this.min.y||this.max.z<this.min.z}getCenter(e){return this.isEmpty()?e.set(0,0,0):e.addVectors(this.min,this.max).multiplyScalar(.5)}getSize(e){return this.isEmpty()?e.set(0,0,0):e.subVectors(this.max,this.min)}expandByPoint(e){return this.min.min(e),this.max.max(e),this}expandByVector(e){return this.min.sub(e),this.max.add(e),this}expandByScalar(e){return this.min.addScalar(-e),this.max.addScalar(e),this}expandByObject(e,t=!1){e.updateWorldMatrix(!1,!1);let n=e.geometry;if(n!==void 0){let s=n.getAttribute("position");if(t===!0&&s!==void 0&&e.isInstancedMesh!==!0)for(let a=0,o=s.count;a<o;a++)e.isMesh===!0?e.getVertexPosition(a,ei):ei.fromBufferAttribute(s,a),ei.applyMatrix4(e.matrixWorld),this.expandByPoint(ei);else e.boundingBox!==void 0?(e.boundingBox===null&&e.computeBoundingBox(),Mo.copy(e.boundingBox)):(n.boundingBox===null&&n.computeBoundingBox(),Mo.copy(n.boundingBox)),Mo.applyMatrix4(e.matrixWorld),this.union(Mo)}let r=e.children;for(let s=0,a=r.length;s<a;s++)this.expandByObject(r[s],t);return this}containsPoint(e){return e.x>=this.min.x&&e.x<=this.max.x&&e.y>=this.min.y&&e.y<=this.max.y&&e.z>=this.min.z&&e.z<=this.max.z}containsBox(e){return this.min.x<=e.min.x&&e.max.x<=this.max.x&&this.min.y<=e.min.y&&e.max.y<=this.max.y&&this.min.z<=e.min.z&&e.max.z<=this.max.z}getParameter(e,t){return t.set((e.x-this.min.x)/(this.max.x-this.min.x),(e.y-this.min.y)/(this.max.y-this.min.y),(e.z-this.min.z)/(this.max.z-this.min.z))}intersectsBox(e){return e.max.x>=this.min.x&&e.min.x<=this.max.x&&e.max.y>=this.min.y&&e.min.y<=this.max.y&&e.max.z>=this.min.z&&e.min.z<=this.max.z}intersectsSphere(e){return this.clampPoint(e.center,ei),ei.distanceToSquared(e.center)<=e.radius*e.radius}intersectsPlane(e){let t,n;return e.normal.x>0?(t=e.normal.x*this.min.x,n=e.normal.x*this.max.x):(t=e.normal.x*this.max.x,n=e.normal.x*this.min.x),e.normal.y>0?(t+=e.normal.y*this.min.y,n+=e.normal.y*this.max.y):(t+=e.normal.y*this.max.y,n+=e.normal.y*this.min.y),e.normal.z>0?(t+=e.normal.z*this.min.z,n+=e.normal.z*this.max.z):(t+=e.normal.z*this.max.z,n+=e.normal.z*this.min.z),t<=-e.constant&&n>=-e.constant}intersectsTriangle(e){if(this.isEmpty())return!1;this.getCenter(ma),bo.subVectors(this.max,ma),gs.subVectors(e.a,ma),vs.subVectors(e.b,ma),xs.subVectors(e.c,ma),lr.subVectors(vs,gs),cr.subVectors(xs,vs),Or.subVectors(gs,xs);let t=[0,-lr.z,lr.y,0,-cr.z,cr.y,0,-Or.z,Or.y,lr.z,0,-lr.x,cr.z,0,-cr.x,Or.z,0,-Or.x,-lr.y,lr.x,0,-cr.y,cr.x,0,-Or.y,Or.x,0];return!!Gc(t,gs,vs,xs,bo)&&(t=[1,0,0,0,1,0,0,0,1],!!Gc(t,gs,vs,xs,bo)&&(So.crossVectors(lr,cr),t=[So.x,So.y,So.z],Gc(t,gs,vs,xs,bo)))}clampPoint(e,t){return t.copy(e).clamp(this.min,this.max)}distanceToPoint(e){return this.clampPoint(e,ei).distanceTo(e)}getBoundingSphere(e){return this.isEmpty()?e.makeEmpty():(this.getCenter(e.center),e.radius=.5*this.getSize(ei).length()),e}intersect(e){return this.min.max(e.min),this.max.min(e.max),this.isEmpty()&&this.makeEmpty(),this}union(e){return this.min.min(e.min),this.max.max(e.max),this}applyMatrix4(e){return this.isEmpty()||(Ui[0].set(this.min.x,this.min.y,this.min.z).applyMatrix4(e),Ui[1].set(this.min.x,this.min.y,this.max.z).applyMatrix4(e),Ui[2].set(this.min.x,this.max.y,this.min.z).applyMatrix4(e),Ui[3].set(this.min.x,this.max.y,this.max.z).applyMatrix4(e),Ui[4].set(this.max.x,this.min.y,this.min.z).applyMatrix4(e),Ui[5].set(this.max.x,this.min.y,this.max.z).applyMatrix4(e),Ui[6].set(this.max.x,this.max.y,this.min.z).applyMatrix4(e),Ui[7].set(this.max.x,this.max.y,this.max.z).applyMatrix4(e),this.setFromPoints(Ui)),this}translate(e){return this.min.add(e),this.max.add(e),this}equals(e){return e.min.equals(this.min)&&e.max.equals(this.max)}toJSON(){return{min:this.min.toArray(),max:this.max.toArray()}}fromJSON(e){return this.min.fromArray(e.min),this.max.fromArray(e.max),this}},Ui=[new R,new R,new R,new R,new R,new R,new R,new R],ei=new R,Mo=new Xn,gs=new R,vs=new R,xs=new R,lr=new R,cr=new R,Or=new R,ma=new R,bo=new R,So=new R,zr=new R;function Gc(i,e,t,n,r){for(let s=0,a=i.length-3;s<=a;s+=3){zr.fromArray(i,s);let o=r.x*Math.abs(zr.x)+r.y*Math.abs(zr.y)+r.z*Math.abs(zr.z),c=e.dot(zr),h=t.dot(zr),l=n.dot(zr);if(Math.max(-Math.max(c,h,l),Math.min(c,h,l))>o)return!1}return!0}var I0=new Xn,ga=new R,Vc=new R,jn=class{constructor(e=new R,t=-1){this.isSphere=!0,this.center=e,this.radius=t}set(e,t){return this.center.copy(e),this.radius=t,this}setFromPoints(e,t){let n=this.center;t!==void 0?n.copy(t):I0.setFromPoints(e).getCenter(n);let r=0;for(let s=0,a=e.length;s<a;s++)r=Math.max(r,n.distanceToSquared(e[s]));return this.radius=Math.sqrt(r),this}copy(e){return this.center.copy(e.center),this.radius=e.radius,this}isEmpty(){return this.radius<0}makeEmpty(){return this.center.set(0,0,0),this.radius=-1,this}containsPoint(e){return e.distanceToSquared(this.center)<=this.radius*this.radius}distanceToPoint(e){return e.distanceTo(this.center)-this.radius}intersectsSphere(e){let t=this.radius+e.radius;return e.center.distanceToSquared(this.center)<=t*t}intersectsBox(e){return e.intersectsSphere(this)}intersectsPlane(e){return Math.abs(e.distanceToPoint(this.center))<=this.radius}clampPoint(e,t){let n=this.center.distanceToSquared(e);return t.copy(e),n>this.radius*this.radius&&(t.sub(this.center).normalize(),t.multiplyScalar(this.radius).add(this.center)),t}getBoundingBox(e){return this.isEmpty()?(e.makeEmpty(),e):(e.set(this.center,this.center),e.expandByScalar(this.radius),e)}applyMatrix4(e){return this.center.applyMatrix4(e),this.radius=this.radius*e.getMaxScaleOnAxis(),this}translate(e){return this.center.add(e),this}expandByPoint(e){if(this.isEmpty())return this.center.copy(e),this.radius=0,this;ga.subVectors(e,this.center);let t=ga.lengthSq();if(t>this.radius*this.radius){let n=Math.sqrt(t),r=.5*(n-this.radius);this.center.addScaledVector(ga,r/n),this.radius+=r}return this}union(e){return e.isEmpty()?this:this.isEmpty()?(this.copy(e),this):(this.center.equals(e.center)===!0?this.radius=Math.max(this.radius,e.radius):(Vc.subVectors(e.center,this.center).setLength(e.radius),this.expandByPoint(ga.copy(e.center).add(Vc)),this.expandByPoint(ga.copy(e.center).sub(Vc))),this)}equals(e){return e.center.equals(this.center)&&e.radius===this.radius}clone(){return new this.constructor().copy(this)}toJSON(){return{radius:this.radius,center:this.center.toArray()}}fromJSON(e){return this.radius=e.radius,this.center.fromArray(e.center),this}},Ni=new R,Wc=new R,To=new R,hr=new R,Xc=new R,Eo=new R,jc=new R,gr=class{constructor(e=new R,t=new R(0,0,-1)){this.origin=e,this.direction=t}set(e,t){return this.origin.copy(e),this.direction.copy(t),this}copy(e){return this.origin.copy(e.origin),this.direction.copy(e.direction),this}at(e,t){return t.copy(this.origin).addScaledVector(this.direction,e)}lookAt(e){return this.direction.copy(e).sub(this.origin).normalize(),this}recast(e){return this.origin.copy(this.at(e,Ni)),this}closestPointToPoint(e,t){t.subVectors(e,this.origin);let n=t.dot(this.direction);return n<0?t.copy(this.origin):t.copy(this.origin).addScaledVector(this.direction,n)}distanceToPoint(e){return Math.sqrt(this.distanceSqToPoint(e))}distanceSqToPoint(e){let t=Ni.subVectors(e,this.origin).dot(this.direction);return t<0?this.origin.distanceToSquared(e):(Ni.copy(this.origin).addScaledVector(this.direction,t),Ni.distanceToSquared(e))}distanceSqToSegment(e,t,n,r){Wc.copy(e).add(t).multiplyScalar(.5),To.copy(t).sub(e).normalize(),hr.copy(this.origin).sub(Wc);let s=.5*e.distanceTo(t),a=-this.direction.dot(To),o=hr.dot(this.direction),c=-hr.dot(To),h=hr.lengthSq(),l=Math.abs(1-a*a),u,d,p,f;if(l>0)if(u=a*c-o,d=a*o-c,f=s*l,u>=0)if(d>=-f)if(d<=f){let g=1/l;u*=g,d*=g,p=u*(u+a*d+2*o)+d*(a*u+d+2*c)+h}else d=s,u=Math.max(0,-(a*d+o)),p=-u*u+d*(d+2*c)+h;else d=-s,u=Math.max(0,-(a*d+o)),p=-u*u+d*(d+2*c)+h;else d<=-f?(u=Math.max(0,-(-a*s+o)),d=u>0?-s:Math.min(Math.max(-s,-c),s),p=-u*u+d*(d+2*c)+h):d<=f?(u=0,d=Math.min(Math.max(-s,-c),s),p=d*(d+2*c)+h):(u=Math.max(0,-(a*s+o)),d=u>0?s:Math.min(Math.max(-s,-c),s),p=-u*u+d*(d+2*c)+h);else d=a>0?-s:s,u=Math.max(0,-(a*d+o)),p=-u*u+d*(d+2*c)+h;return n&&n.copy(this.origin).addScaledVector(this.direction,u),r&&r.copy(Wc).addScaledVector(To,d),p}intersectSphere(e,t){Ni.subVectors(e.center,this.origin);let n=Ni.dot(this.direction),r=Ni.dot(Ni)-n*n,s=e.radius*e.radius;if(r>s)return null;let a=Math.sqrt(s-r),o=n-a,c=n+a;return c<0?null:o<0?this.at(c,t):this.at(o,t)}intersectsSphere(e){return!(e.radius<0)&&this.distanceSqToPoint(e.center)<=e.radius*e.radius}distanceToPlane(e){let t=e.normal.dot(this.direction);if(t===0)return e.distanceToPoint(this.origin)===0?0:null;let n=-(this.origin.dot(e.normal)+e.constant)/t;return n>=0?n:null}intersectPlane(e,t){let n=this.distanceToPlane(e);return n===null?null:this.at(n,t)}intersectsPlane(e){let t=e.distanceToPoint(this.origin);return t===0?!0:e.normal.dot(this.direction)*t<0}intersectBox(e,t){let n,r,s,a,o,c,h=1/this.direction.x,l=1/this.direction.y,u=1/this.direction.z,d=this.origin;return h>=0?(n=(e.min.x-d.x)*h,r=(e.max.x-d.x)*h):(n=(e.max.x-d.x)*h,r=(e.min.x-d.x)*h),l>=0?(s=(e.min.y-d.y)*l,a=(e.max.y-d.y)*l):(s=(e.max.y-d.y)*l,a=(e.min.y-d.y)*l),n>a||s>r?null:((s>n||isNaN(n))&&(n=s),(a<r||isNaN(r))&&(r=a),u>=0?(o=(e.min.z-d.z)*u,c=(e.max.z-d.z)*u):(o=(e.max.z-d.z)*u,c=(e.min.z-d.z)*u),n>c||o>r?null:((o>n||n!=n)&&(n=o),(c<r||r!=r)&&(r=c),r<0?null:this.at(n>=0?n:r,t)))}intersectsBox(e){return this.intersectBox(e,Ni)!==null}intersectTriangle(e,t,n,r,s){Xc.subVectors(t,e),Eo.subVectors(n,e),jc.crossVectors(Xc,Eo);let a,o=this.direction.dot(jc);if(o>0){if(r)return null;a=1}else{if(!(o<0))return null;a=-1,o=-o}hr.subVectors(this.origin,e);let c=a*this.direction.dot(Eo.crossVectors(hr,Eo));if(c<0)return null;let h=a*this.direction.dot(Xc.cross(hr));if(h<0||c+h>o)return null;let l=-a*hr.dot(jc);return l<0?null:this.at(l/o,s)}applyMatrix4(e){return this.origin.applyMatrix4(e),this.direction.transformDirection(e),this}equals(e){return e.origin.equals(this.origin)&&e.direction.equals(this.direction)}clone(){return new this.constructor().copy(this)}},Ye=class i{constructor(e,t,n,r,s,a,o,c,h,l,u,d,p,f,g,m){i.prototype.isMatrix4=!0,this.elements=[1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1],e!==void 0&&this.set(e,t,n,r,s,a,o,c,h,l,u,d,p,f,g,m)}set(e,t,n,r,s,a,o,c,h,l,u,d,p,f,g,m){let v=this.elements;return v[0]=e,v[4]=t,v[8]=n,v[12]=r,v[1]=s,v[5]=a,v[9]=o,v[13]=c,v[2]=h,v[6]=l,v[10]=u,v[14]=d,v[3]=p,v[7]=f,v[11]=g,v[15]=m,this}identity(){return this.set(1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1),this}clone(){return new i().fromArray(this.elements)}copy(e){let t=this.elements,n=e.elements;return t[0]=n[0],t[1]=n[1],t[2]=n[2],t[3]=n[3],t[4]=n[4],t[5]=n[5],t[6]=n[6],t[7]=n[7],t[8]=n[8],t[9]=n[9],t[10]=n[10],t[11]=n[11],t[12]=n[12],t[13]=n[13],t[14]=n[14],t[15]=n[15],this}copyPosition(e){let t=this.elements,n=e.elements;return t[12]=n[12],t[13]=n[13],t[14]=n[14],this}setFromMatrix3(e){let t=e.elements;return this.set(t[0],t[3],t[6],0,t[1],t[4],t[7],0,t[2],t[5],t[8],0,0,0,0,1),this}extractBasis(e,t,n){return e.setFromMatrixColumn(this,0),t.setFromMatrixColumn(this,1),n.setFromMatrixColumn(this,2),this}makeBasis(e,t,n){return this.set(e.x,t.x,n.x,0,e.y,t.y,n.y,0,e.z,t.z,n.z,0,0,0,0,1),this}extractRotation(e){let t=this.elements,n=e.elements,r=1/_s.setFromMatrixColumn(e,0).length(),s=1/_s.setFromMatrixColumn(e,1).length(),a=1/_s.setFromMatrixColumn(e,2).length();return t[0]=n[0]*r,t[1]=n[1]*r,t[2]=n[2]*r,t[3]=0,t[4]=n[4]*s,t[5]=n[5]*s,t[6]=n[6]*s,t[7]=0,t[8]=n[8]*a,t[9]=n[9]*a,t[10]=n[10]*a,t[11]=0,t[12]=0,t[13]=0,t[14]=0,t[15]=1,this}makeRotationFromEuler(e){let t=this.elements,n=e.x,r=e.y,s=e.z,a=Math.cos(n),o=Math.sin(n),c=Math.cos(r),h=Math.sin(r),l=Math.cos(s),u=Math.sin(s);if(e.order==="XYZ"){let d=a*l,p=a*u,f=o*l,g=o*u;t[0]=c*l,t[4]=-c*u,t[8]=h,t[1]=p+f*h,t[5]=d-g*h,t[9]=-o*c,t[2]=g-d*h,t[6]=f+p*h,t[10]=a*c}else if(e.order==="YXZ"){let d=c*l,p=c*u,f=h*l,g=h*u;t[0]=d+g*o,t[4]=f*o-p,t[8]=a*h,t[1]=a*u,t[5]=a*l,t[9]=-o,t[2]=p*o-f,t[6]=g+d*o,t[10]=a*c}else if(e.order==="ZXY"){let d=c*l,p=c*u,f=h*l,g=h*u;t[0]=d-g*o,t[4]=-a*u,t[8]=f+p*o,t[1]=p+f*o,t[5]=a*l,t[9]=g-d*o,t[2]=-a*h,t[6]=o,t[10]=a*c}else if(e.order==="ZYX"){let d=a*l,p=a*u,f=o*l,g=o*u;t[0]=c*l,t[4]=f*h-p,t[8]=d*h+g,t[1]=c*u,t[5]=g*h+d,t[9]=p*h-f,t[2]=-h,t[6]=o*c,t[10]=a*c}else if(e.order==="YZX"){let d=a*c,p=a*h,f=o*c,g=o*h;t[0]=c*l,t[4]=g-d*u,t[8]=f*u+p,t[1]=u,t[5]=a*l,t[9]=-o*l,t[2]=-h*l,t[6]=p*u+f,t[10]=d-g*u}else if(e.order==="XZY"){let d=a*c,p=a*h,f=o*c,g=o*h;t[0]=c*l,t[4]=-u,t[8]=h*l,t[1]=d*u+g,t[5]=a*l,t[9]=p*u-f,t[2]=f*u-p,t[6]=o*l,t[10]=g*u+d}return t[3]=0,t[7]=0,t[11]=0,t[12]=0,t[13]=0,t[14]=0,t[15]=1,this}makeRotationFromQuaternion(e){return this.compose(L0,e,D0)}lookAt(e,t,n){let r=this.elements;return Fn.subVectors(e,t),Fn.lengthSq()===0&&(Fn.z=1),Fn.normalize(),ur.crossVectors(n,Fn),ur.lengthSq()===0&&(Math.abs(n.z)===1?Fn.x+=1e-4:Fn.z+=1e-4,Fn.normalize(),ur.crossVectors(n,Fn)),ur.normalize(),wo.crossVectors(Fn,ur),r[0]=ur.x,r[4]=wo.x,r[8]=Fn.x,r[1]=ur.y,r[5]=wo.y,r[9]=Fn.y,r[2]=ur.z,r[6]=wo.z,r[10]=Fn.z,this}multiply(e){return this.multiplyMatrices(this,e)}premultiply(e){return this.multiplyMatrices(e,this)}multiplyMatrices(e,t){let n=e.elements,r=t.elements,s=this.elements,a=n[0],o=n[4],c=n[8],h=n[12],l=n[1],u=n[5],d=n[9],p=n[13],f=n[2],g=n[6],m=n[10],v=n[14],x=n[3],_=n[7],b=n[11],w=n[15],P=r[0],F=r[4],N=r[8],L=r[12],W=r[1],Z=r[5],O=r[9],le=r[13],j=r[2],$=r[6],Q=r[10],fe=r[14],se=r[3],ye=r[7],ke=r[11],Le=r[15];return s[0]=a*P+o*W+c*j+h*se,s[4]=a*F+o*Z+c*$+h*ye,s[8]=a*N+o*O+c*Q+h*ke,s[12]=a*L+o*le+c*fe+h*Le,s[1]=l*P+u*W+d*j+p*se,s[5]=l*F+u*Z+d*$+p*ye,s[9]=l*N+u*O+d*Q+p*ke,s[13]=l*L+u*le+d*fe+p*Le,s[2]=f*P+g*W+m*j+v*se,s[6]=f*F+g*Z+m*$+v*ye,s[10]=f*N+g*O+m*Q+v*ke,s[14]=f*L+g*le+m*fe+v*Le,s[3]=x*P+_*W+b*j+w*se,s[7]=x*F+_*Z+b*$+w*ye,s[11]=x*N+_*O+b*Q+w*ke,s[15]=x*L+_*le+b*fe+w*Le,this}multiplyScalar(e){let t=this.elements;return t[0]*=e,t[4]*=e,t[8]*=e,t[12]*=e,t[1]*=e,t[5]*=e,t[9]*=e,t[13]*=e,t[2]*=e,t[6]*=e,t[10]*=e,t[14]*=e,t[3]*=e,t[7]*=e,t[11]*=e,t[15]*=e,this}determinant(){let e=this.elements,t=e[0],n=e[4],r=e[8],s=e[12],a=e[1],o=e[5],c=e[9],h=e[13],l=e[2],u=e[6],d=e[10],p=e[14];return e[3]*(+s*c*u-r*h*u-s*o*d+n*h*d+r*o*p-n*c*p)+e[7]*(+t*c*p-t*h*d+s*a*d-r*a*p+r*h*l-s*c*l)+e[11]*(+t*h*u-t*o*p-s*a*u+n*a*p+s*o*l-n*h*l)+e[15]*(-r*o*l-t*c*u+t*o*d+r*a*u-n*a*d+n*c*l)}transpose(){let e=this.elements,t;return t=e[1],e[1]=e[4],e[4]=t,t=e[2],e[2]=e[8],e[8]=t,t=e[6],e[6]=e[9],e[9]=t,t=e[3],e[3]=e[12],e[12]=t,t=e[7],e[7]=e[13],e[13]=t,t=e[11],e[11]=e[14],e[14]=t,this}setPosition(e,t,n){let r=this.elements;return e.isVector3?(r[12]=e.x,r[13]=e.y,r[14]=e.z):(r[12]=e,r[13]=t,r[14]=n),this}invert(){let e=this.elements,t=e[0],n=e[1],r=e[2],s=e[3],a=e[4],o=e[5],c=e[6],h=e[7],l=e[8],u=e[9],d=e[10],p=e[11],f=e[12],g=e[13],m=e[14],v=e[15],x=u*m*h-g*d*h+g*c*p-o*m*p-u*c*v+o*d*v,_=f*d*h-l*m*h-f*c*p+a*m*p+l*c*v-a*d*v,b=l*g*h-f*u*h+f*o*p-a*g*p-l*o*v+a*u*v,w=f*u*c-l*g*c-f*o*d+a*g*d+l*o*m-a*u*m,P=t*x+n*_+r*b+s*w;if(P===0)return this.set(0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0);let F=1/P;return e[0]=x*F,e[1]=(g*d*s-u*m*s-g*r*p+n*m*p+u*r*v-n*d*v)*F,e[2]=(o*m*s-g*c*s+g*r*h-n*m*h-o*r*v+n*c*v)*F,e[3]=(u*c*s-o*d*s-u*r*h+n*d*h+o*r*p-n*c*p)*F,e[4]=_*F,e[5]=(l*m*s-f*d*s+f*r*p-t*m*p-l*r*v+t*d*v)*F,e[6]=(f*c*s-a*m*s-f*r*h+t*m*h+a*r*v-t*c*v)*F,e[7]=(a*d*s-l*c*s+l*r*h-t*d*h-a*r*p+t*c*p)*F,e[8]=b*F,e[9]=(f*u*s-l*g*s-f*n*p+t*g*p+l*n*v-t*u*v)*F,e[10]=(a*g*s-f*o*s+f*n*h-t*g*h-a*n*v+t*o*v)*F,e[11]=(l*o*s-a*u*s-l*n*h+t*u*h+a*n*p-t*o*p)*F,e[12]=w*F,e[13]=(l*g*r-f*u*r+f*n*d-t*g*d-l*n*m+t*u*m)*F,e[14]=(f*o*r-a*g*r-f*n*c+t*g*c+a*n*m-t*o*m)*F,e[15]=(a*u*r-l*o*r+l*n*c-t*u*c-a*n*d+t*o*d)*F,this}scale(e){let t=this.elements,n=e.x,r=e.y,s=e.z;return t[0]*=n,t[4]*=r,t[8]*=s,t[1]*=n,t[5]*=r,t[9]*=s,t[2]*=n,t[6]*=r,t[10]*=s,t[3]*=n,t[7]*=r,t[11]*=s,this}getMaxScaleOnAxis(){let e=this.elements,t=e[0]*e[0]+e[1]*e[1]+e[2]*e[2],n=e[4]*e[4]+e[5]*e[5]+e[6]*e[6],r=e[8]*e[8]+e[9]*e[9]+e[10]*e[10];return Math.sqrt(Math.max(t,n,r))}makeTranslation(e,t,n){return e.isVector3?this.set(1,0,0,e.x,0,1,0,e.y,0,0,1,e.z,0,0,0,1):this.set(1,0,0,e,0,1,0,t,0,0,1,n,0,0,0,1),this}makeRotationX(e){let t=Math.cos(e),n=Math.sin(e);return this.set(1,0,0,0,0,t,-n,0,0,n,t,0,0,0,0,1),this}makeRotationY(e){let t=Math.cos(e),n=Math.sin(e);return this.set(t,0,n,0,0,1,0,0,-n,0,t,0,0,0,0,1),this}makeRotationZ(e){let t=Math.cos(e),n=Math.sin(e);return this.set(t,-n,0,0,n,t,0,0,0,0,1,0,0,0,0,1),this}makeRotationAxis(e,t){let n=Math.cos(t),r=Math.sin(t),s=1-n,a=e.x,o=e.y,c=e.z,h=s*a,l=s*o;return this.set(h*a+n,h*o-r*c,h*c+r*o,0,h*o+r*c,l*o+n,l*c-r*a,0,h*c-r*o,l*c+r*a,s*c*c+n,0,0,0,0,1),this}makeScale(e,t,n){return this.set(e,0,0,0,0,t,0,0,0,0,n,0,0,0,0,1),this}makeShear(e,t,n,r,s,a){return this.set(1,n,s,0,e,1,a,0,t,r,1,0,0,0,0,1),this}compose(e,t,n){let r=this.elements,s=t._x,a=t._y,o=t._z,c=t._w,h=s+s,l=a+a,u=o+o,d=s*h,p=s*l,f=s*u,g=a*l,m=a*u,v=o*u,x=c*h,_=c*l,b=c*u,w=n.x,P=n.y,F=n.z;return r[0]=(1-(g+v))*w,r[1]=(p+b)*w,r[2]=(f-_)*w,r[3]=0,r[4]=(p-b)*P,r[5]=(1-(d+v))*P,r[6]=(m+x)*P,r[7]=0,r[8]=(f+_)*F,r[9]=(m-x)*F,r[10]=(1-(d+g))*F,r[11]=0,r[12]=e.x,r[13]=e.y,r[14]=e.z,r[15]=1,this}decompose(e,t,n){let r=this.elements,s=_s.set(r[0],r[1],r[2]).length(),a=_s.set(r[4],r[5],r[6]).length(),o=_s.set(r[8],r[9],r[10]).length();this.determinant()<0&&(s=-s),e.x=r[12],e.y=r[13],e.z=r[14],ti.copy(this);let c=1/s,h=1/a,l=1/o;return ti.elements[0]*=c,ti.elements[1]*=c,ti.elements[2]*=c,ti.elements[4]*=h,ti.elements[5]*=h,ti.elements[6]*=h,ti.elements[8]*=l,ti.elements[9]*=l,ti.elements[10]*=l,t.setFromRotationMatrix(ti),n.x=s,n.y=a,n.z=o,this}makePerspective(e,t,n,r,s,a,o=2e3,c=!1){let h=this.elements,l=2*s/(t-e),u=2*s/(n-r),d=(t+e)/(t-e),p=(n+r)/(n-r),f,g;if(c)f=s/(a-s),g=a*s/(a-s);else if(o===Hi)f=-(a+s)/(a-s),g=-2*a*s/(a-s);else{if(o!==Aa)throw new Error("THREE.Matrix4.makePerspective(): Invalid coordinate system: "+o);f=-a/(a-s),g=-a*s/(a-s)}return h[0]=l,h[4]=0,h[8]=d,h[12]=0,h[1]=0,h[5]=u,h[9]=p,h[13]=0,h[2]=0,h[6]=0,h[10]=f,h[14]=g,h[3]=0,h[7]=0,h[11]=-1,h[15]=0,this}makeOrthographic(e,t,n,r,s,a,o=2e3,c=!1){let h=this.elements,l=2/(t-e),u=2/(n-r),d=-(t+e)/(t-e),p=-(n+r)/(n-r),f,g;if(c)f=1/(a-s),g=a/(a-s);else if(o===Hi)f=-2/(a-s),g=-(a+s)/(a-s);else{if(o!==Aa)throw new Error("THREE.Matrix4.makeOrthographic(): Invalid coordinate system: "+o);f=-1/(a-s),g=-s/(a-s)}return h[0]=l,h[4]=0,h[8]=0,h[12]=d,h[1]=0,h[5]=u,h[9]=0,h[13]=p,h[2]=0,h[6]=0,h[10]=f,h[14]=g,h[3]=0,h[7]=0,h[11]=0,h[15]=1,this}equals(e){let t=this.elements,n=e.elements;for(let r=0;r<16;r++)if(t[r]!==n[r])return!1;return!0}fromArray(e,t=0){for(let n=0;n<16;n++)this.elements[n]=e[n+t];return this}toArray(e=[],t=0){let n=this.elements;return e[t]=n[0],e[t+1]=n[1],e[t+2]=n[2],e[t+3]=n[3],e[t+4]=n[4],e[t+5]=n[5],e[t+6]=n[6],e[t+7]=n[7],e[t+8]=n[8],e[t+9]=n[9],e[t+10]=n[10],e[t+11]=n[11],e[t+12]=n[12],e[t+13]=n[13],e[t+14]=n[14],e[t+15]=n[15],e}},_s=new R,ti=new Ye,L0=new R(0,0,0),D0=new R(1,1,1),ur=new R,wo=new R,Fn=new R,Fd=new Ye,Bd=new It,nn=class i{constructor(e=0,t=0,n=0,r=i.DEFAULT_ORDER){this.isEuler=!0,this._x=e,this._y=t,this._z=n,this._order=r}get x(){return this._x}set x(e){this._x=e,this._onChangeCallback()}get y(){return this._y}set y(e){this._y=e,this._onChangeCallback()}get z(){return this._z}set z(e){this._z=e,this._onChangeCallback()}get order(){return this._order}set order(e){this._order=e,this._onChangeCallback()}set(e,t,n,r=this._order){return this._x=e,this._y=t,this._z=n,this._order=r,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._order)}copy(e){return this._x=e._x,this._y=e._y,this._z=e._z,this._order=e._order,this._onChangeCallback(),this}setFromRotationMatrix(e,t=this._order,n=!0){let r=e.elements,s=r[0],a=r[4],o=r[8],c=r[1],h=r[5],l=r[9],u=r[2],d=r[6],p=r[10];switch(t){case"XYZ":this._y=Math.asin(mt(o,-1,1)),Math.abs(o)<.9999999?(this._x=Math.atan2(-l,p),this._z=Math.atan2(-a,s)):(this._x=Math.atan2(d,h),this._z=0);break;case"YXZ":this._x=Math.asin(-mt(l,-1,1)),Math.abs(l)<.9999999?(this._y=Math.atan2(o,p),this._z=Math.atan2(c,h)):(this._y=Math.atan2(-u,s),this._z=0);break;case"ZXY":this._x=Math.asin(mt(d,-1,1)),Math.abs(d)<.9999999?(this._y=Math.atan2(-u,p),this._z=Math.atan2(-a,h)):(this._y=0,this._z=Math.atan2(c,s));break;case"ZYX":this._y=Math.asin(-mt(u,-1,1)),Math.abs(u)<.9999999?(this._x=Math.atan2(d,p),this._z=Math.atan2(c,s)):(this._x=0,this._z=Math.atan2(-a,h));break;case"YZX":this._z=Math.asin(mt(c,-1,1)),Math.abs(c)<.9999999?(this._x=Math.atan2(-l,h),this._y=Math.atan2(-u,s)):(this._x=0,this._y=Math.atan2(o,p));break;case"XZY":this._z=Math.asin(-mt(a,-1,1)),Math.abs(a)<.9999999?(this._x=Math.atan2(d,h),this._y=Math.atan2(o,s)):(this._x=Math.atan2(-l,p),this._y=0);break;default:console.warn("THREE.Euler: .setFromRotationMatrix() encountered an unknown order: "+t)}return this._order=t,n===!0&&this._onChangeCallback(),this}setFromQuaternion(e,t,n){return Fd.makeRotationFromQuaternion(e),this.setFromRotationMatrix(Fd,t,n)}setFromVector3(e,t=this._order){return this.set(e.x,e.y,e.z,t)}reorder(e){return Bd.setFromEuler(this),this.setFromQuaternion(Bd,e)}equals(e){return e._x===this._x&&e._y===this._y&&e._z===this._z&&e._order===this._order}fromArray(e){return this._x=e[0],this._y=e[1],this._z=e[2],e[3]!==void 0&&(this._order=e[3]),this._onChangeCallback(),this}toArray(e=[],t=0){return e[t]=this._x,e[t+1]=this._y,e[t+2]=this._z,e[t+3]=this._order,e}_onChange(e){return this._onChangeCallback=e,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._order}};nn.DEFAULT_ORDER="XYZ";var Fs=class{constructor(){this.mask=1}set(e){this.mask=1<<e>>>0}enable(e){this.mask|=1<<e}enableAll(){this.mask=-1}toggle(e){this.mask^=1<<e}disable(e){this.mask&=~(1<<e)}disableAll(){this.mask=0}test(e){return(this.mask&e.mask)!==0}isEnabled(e){return!!(this.mask&1<<e)}},U0=0,Od=new R,ys=new It,Fi=new Ye,Ao=new R,va=new R,N0=new R,F0=new It,zd=new R(1,0,0),kd=new R(0,1,0),Hd=new R(0,0,1),Gd={type:"added"},B0={type:"removed"},Ms={type:"childadded",child:null},qc={type:"childremoved",child:null},on=class i extends Gi{constructor(){super(),this.isObject3D=!0,Object.defineProperty(this,"id",{value:U0++}),this.uuid=$r(),this.name="",this.type="Object3D",this.parent=null,this.children=[],this.up=i.DEFAULT_UP.clone();let e=new R,t=new nn,n=new It,r=new R(1,1,1);t._onChange(function(){n.setFromEuler(t,!1)}),n._onChange(function(){t.setFromQuaternion(n,void 0,!1)}),Object.defineProperties(this,{position:{configurable:!0,enumerable:!0,value:e},rotation:{configurable:!0,enumerable:!0,value:t},quaternion:{configurable:!0,enumerable:!0,value:n},scale:{configurable:!0,enumerable:!0,value:r},modelViewMatrix:{value:new Ye},normalMatrix:{value:new ct}}),this.matrix=new Ye,this.matrixWorld=new Ye,this.matrixAutoUpdate=i.DEFAULT_MATRIX_AUTO_UPDATE,this.matrixWorldAutoUpdate=i.DEFAULT_MATRIX_WORLD_AUTO_UPDATE,this.matrixWorldNeedsUpdate=!1,this.layers=new Fs,this.visible=!0,this.castShadow=!1,this.receiveShadow=!1,this.frustumCulled=!0,this.renderOrder=0,this.animations=[],this.customDepthMaterial=void 0,this.customDistanceMaterial=void 0,this.userData={}}onBeforeShadow(){}onAfterShadow(){}onBeforeRender(){}onAfterRender(){}applyMatrix4(e){this.matrixAutoUpdate&&this.updateMatrix(),this.matrix.premultiply(e),this.matrix.decompose(this.position,this.quaternion,this.scale)}applyQuaternion(e){return this.quaternion.premultiply(e),this}setRotationFromAxisAngle(e,t){this.quaternion.setFromAxisAngle(e,t)}setRotationFromEuler(e){this.quaternion.setFromEuler(e,!0)}setRotationFromMatrix(e){this.quaternion.setFromRotationMatrix(e)}setRotationFromQuaternion(e){this.quaternion.copy(e)}rotateOnAxis(e,t){return ys.setFromAxisAngle(e,t),this.quaternion.multiply(ys),this}rotateOnWorldAxis(e,t){return ys.setFromAxisAngle(e,t),this.quaternion.premultiply(ys),this}rotateX(e){return this.rotateOnAxis(zd,e)}rotateY(e){return this.rotateOnAxis(kd,e)}rotateZ(e){return this.rotateOnAxis(Hd,e)}translateOnAxis(e,t){return Od.copy(e).applyQuaternion(this.quaternion),this.position.add(Od.multiplyScalar(t)),this}translateX(e){return this.translateOnAxis(zd,e)}translateY(e){return this.translateOnAxis(kd,e)}translateZ(e){return this.translateOnAxis(Hd,e)}localToWorld(e){return this.updateWorldMatrix(!0,!1),e.applyMatrix4(this.matrixWorld)}worldToLocal(e){return this.updateWorldMatrix(!0,!1),e.applyMatrix4(Fi.copy(this.matrixWorld).invert())}lookAt(e,t,n){e.isVector3?Ao.copy(e):Ao.set(e,t,n);let r=this.parent;this.updateWorldMatrix(!0,!1),va.setFromMatrixPosition(this.matrixWorld),this.isCamera||this.isLight?Fi.lookAt(va,Ao,this.up):Fi.lookAt(Ao,va,this.up),this.quaternion.setFromRotationMatrix(Fi),r&&(Fi.extractRotation(r.matrixWorld),ys.setFromRotationMatrix(Fi),this.quaternion.premultiply(ys.invert()))}add(e){if(arguments.length>1){for(let t=0;t<arguments.length;t++)this.add(arguments[t]);return this}return e===this?(console.error("THREE.Object3D.add: object can't be added as a child of itself.",e),this):(e&&e.isObject3D?(e.removeFromParent(),e.parent=this,this.children.push(e),e.dispatchEvent(Gd),Ms.child=e,this.dispatchEvent(Ms),Ms.child=null):console.error("THREE.Object3D.add: object not an instance of THREE.Object3D.",e),this)}remove(e){if(arguments.length>1){for(let n=0;n<arguments.length;n++)this.remove(arguments[n]);return this}let t=this.children.indexOf(e);return t!==-1&&(e.parent=null,this.children.splice(t,1),e.dispatchEvent(B0),qc.child=e,this.dispatchEvent(qc),qc.child=null),this}removeFromParent(){let e=this.parent;return e!==null&&e.remove(this),this}clear(){return this.remove(...this.children)}attach(e){return this.updateWorldMatrix(!0,!1),Fi.copy(this.matrixWorld).invert(),e.parent!==null&&(e.parent.updateWorldMatrix(!0,!1),Fi.multiply(e.parent.matrixWorld)),e.applyMatrix4(Fi),e.removeFromParent(),e.parent=this,this.children.push(e),e.updateWorldMatrix(!1,!0),e.dispatchEvent(Gd),Ms.child=e,this.dispatchEvent(Ms),Ms.child=null,this}getObjectById(e){return this.getObjectByProperty("id",e)}getObjectByName(e){return this.getObjectByProperty("name",e)}getObjectByProperty(e,t){if(this[e]===t)return this;for(let n=0,r=this.children.length;n<r;n++){let s=this.children[n].getObjectByProperty(e,t);if(s!==void 0)return s}}getObjectsByProperty(e,t,n=[]){this[e]===t&&n.push(this);let r=this.children;for(let s=0,a=r.length;s<a;s++)r[s].getObjectsByProperty(e,t,n);return n}getWorldPosition(e){return this.updateWorldMatrix(!0,!1),e.setFromMatrixPosition(this.matrixWorld)}getWorldQuaternion(e){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(va,e,N0),e}getWorldScale(e){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(va,F0,e),e}getWorldDirection(e){this.updateWorldMatrix(!0,!1);let t=this.matrixWorld.elements;return e.set(t[8],t[9],t[10]).normalize()}raycast(){}traverse(e){e(this);let t=this.children;for(let n=0,r=t.length;n<r;n++)t[n].traverse(e)}traverseVisible(e){if(this.visible===!1)return;e(this);let t=this.children;for(let n=0,r=t.length;n<r;n++)t[n].traverseVisible(e)}traverseAncestors(e){let t=this.parent;t!==null&&(e(t),t.traverseAncestors(e))}updateMatrix(){this.matrix.compose(this.position,this.quaternion,this.scale),this.matrixWorldNeedsUpdate=!0}updateMatrixWorld(e){this.matrixAutoUpdate&&this.updateMatrix(),(this.matrixWorldNeedsUpdate||e)&&(this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),this.matrixWorldNeedsUpdate=!1,e=!0);let t=this.children;for(let n=0,r=t.length;n<r;n++)t[n].updateMatrixWorld(e)}updateWorldMatrix(e,t){let n=this.parent;if(e===!0&&n!==null&&n.updateWorldMatrix(!0,!1),this.matrixAutoUpdate&&this.updateMatrix(),this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),t===!0){let r=this.children;for(let s=0,a=r.length;s<a;s++)r[s].updateWorldMatrix(!1,!0)}}toJSON(e){let t=e===void 0||typeof e=="string",n={};t&&(e={geometries:{},materials:{},textures:{},images:{},shapes:{},skeletons:{},animations:{},nodes:{}},n.metadata={version:4.7,type:"Object",generator:"Object3D.toJSON"});let r={};function s(o,c){return o[c.uuid]===void 0&&(o[c.uuid]=c.toJSON(e)),c.uuid}if(r.uuid=this.uuid,r.type=this.type,this.name!==""&&(r.name=this.name),this.castShadow===!0&&(r.castShadow=!0),this.receiveShadow===!0&&(r.receiveShadow=!0),this.visible===!1&&(r.visible=!1),this.frustumCulled===!1&&(r.frustumCulled=!1),this.renderOrder!==0&&(r.renderOrder=this.renderOrder),Object.keys(this.userData).length>0&&(r.userData=this.userData),r.layers=this.layers.mask,r.matrix=this.matrix.toArray(),r.up=this.up.toArray(),this.matrixAutoUpdate===!1&&(r.matrixAutoUpdate=!1),this.isInstancedMesh&&(r.type="InstancedMesh",r.count=this.count,r.instanceMatrix=this.instanceMatrix.toJSON(),this.instanceColor!==null&&(r.instanceColor=this.instanceColor.toJSON())),this.isBatchedMesh&&(r.type="BatchedMesh",r.perObjectFrustumCulled=this.perObjectFrustumCulled,r.sortObjects=this.sortObjects,r.drawRanges=this._drawRanges,r.reservedRanges=this._reservedRanges,r.geometryInfo=this._geometryInfo.map(o=>({...o,boundingBox:o.boundingBox?o.boundingBox.toJSON():void 0,boundingSphere:o.boundingSphere?o.boundingSphere.toJSON():void 0})),r.instanceInfo=this._instanceInfo.map(o=>({...o})),r.availableInstanceIds=this._availableInstanceIds.slice(),r.availableGeometryIds=this._availableGeometryIds.slice(),r.nextIndexStart=this._nextIndexStart,r.nextVertexStart=this._nextVertexStart,r.geometryCount=this._geometryCount,r.maxInstanceCount=this._maxInstanceCount,r.maxVertexCount=this._maxVertexCount,r.maxIndexCount=this._maxIndexCount,r.geometryInitialized=this._geometryInitialized,r.matricesTexture=this._matricesTexture.toJSON(e),r.indirectTexture=this._indirectTexture.toJSON(e),this._colorsTexture!==null&&(r.colorsTexture=this._colorsTexture.toJSON(e)),this.boundingSphere!==null&&(r.boundingSphere=this.boundingSphere.toJSON()),this.boundingBox!==null&&(r.boundingBox=this.boundingBox.toJSON())),this.isScene)this.background&&(this.background.isColor?r.background=this.background.toJSON():this.background.isTexture&&(r.background=this.background.toJSON(e).uuid)),this.environment&&this.environment.isTexture&&this.environment.isRenderTargetTexture!==!0&&(r.environment=this.environment.toJSON(e).uuid);else if(this.isMesh||this.isLine||this.isPoints){r.geometry=s(e.geometries,this.geometry);let o=this.geometry.parameters;if(o!==void 0&&o.shapes!==void 0){let c=o.shapes;if(Array.isArray(c))for(let h=0,l=c.length;h<l;h++){let u=c[h];s(e.shapes,u)}else s(e.shapes,c)}}if(this.isSkinnedMesh&&(r.bindMode=this.bindMode,r.bindMatrix=this.bindMatrix.toArray(),this.skeleton!==void 0&&(s(e.skeletons,this.skeleton),r.skeleton=this.skeleton.uuid)),this.material!==void 0)if(Array.isArray(this.material)){let o=[];for(let c=0,h=this.material.length;c<h;c++)o.push(s(e.materials,this.material[c]));r.material=o}else r.material=s(e.materials,this.material);if(this.children.length>0){r.children=[];for(let o=0;o<this.children.length;o++)r.children.push(this.children[o].toJSON(e).object)}if(this.animations.length>0){r.animations=[];for(let o=0;o<this.animations.length;o++){let c=this.animations[o];r.animations.push(s(e.animations,c))}}if(t){let o=a(e.geometries),c=a(e.materials),h=a(e.textures),l=a(e.images),u=a(e.shapes),d=a(e.skeletons),p=a(e.animations),f=a(e.nodes);o.length>0&&(n.geometries=o),c.length>0&&(n.materials=c),h.length>0&&(n.textures=h),l.length>0&&(n.images=l),u.length>0&&(n.shapes=u),d.length>0&&(n.skeletons=d),p.length>0&&(n.animations=p),f.length>0&&(n.nodes=f)}return n.object=r,n;function a(o){let c=[];for(let h in o){let l=o[h];delete l.metadata,c.push(l)}return c}}clone(e){return new this.constructor().copy(this,e)}copy(e,t=!0){if(this.name=e.name,this.up.copy(e.up),this.position.copy(e.position),this.rotation.order=e.rotation.order,this.quaternion.copy(e.quaternion),this.scale.copy(e.scale),this.matrix.copy(e.matrix),this.matrixWorld.copy(e.matrixWorld),this.matrixAutoUpdate=e.matrixAutoUpdate,this.matrixWorldAutoUpdate=e.matrixWorldAutoUpdate,this.matrixWorldNeedsUpdate=e.matrixWorldNeedsUpdate,this.layers.mask=e.layers.mask,this.visible=e.visible,this.castShadow=e.castShadow,this.receiveShadow=e.receiveShadow,this.frustumCulled=e.frustumCulled,this.renderOrder=e.renderOrder,this.animations=e.animations.slice(),this.userData=JSON.parse(JSON.stringify(e.userData)),t===!0)for(let n=0;n<e.children.length;n++){let r=e.children[n];this.add(r.clone())}return this}};on.DEFAULT_UP=new R(0,1,0),on.DEFAULT_MATRIX_AUTO_UPDATE=!0,on.DEFAULT_MATRIX_WORLD_AUTO_UPDATE=!0;var ni=new R,Bi=new R,Yc=new R,Oi=new R,bs=new R,Ss=new R,Vd=new R,Jc=new R,Zc=new R,Kc=new R,$c=new Mt,Qc=new Mt,eh=new Mt,zi=class i{constructor(e=new R,t=new R,n=new R){this.a=e,this.b=t,this.c=n}static getNormal(e,t,n,r){r.subVectors(n,t),ni.subVectors(e,t),r.cross(ni);let s=r.lengthSq();return s>0?r.multiplyScalar(1/Math.sqrt(s)):r.set(0,0,0)}static getBarycoord(e,t,n,r,s){ni.subVectors(r,t),Bi.subVectors(n,t),Yc.subVectors(e,t);let a=ni.dot(ni),o=ni.dot(Bi),c=ni.dot(Yc),h=Bi.dot(Bi),l=Bi.dot(Yc),u=a*h-o*o;if(u===0)return s.set(0,0,0),null;let d=1/u,p=(h*c-o*l)*d,f=(a*l-o*c)*d;return s.set(1-p-f,f,p)}static containsPoint(e,t,n,r){return this.getBarycoord(e,t,n,r,Oi)!==null&&Oi.x>=0&&Oi.y>=0&&Oi.x+Oi.y<=1}static getInterpolation(e,t,n,r,s,a,o,c){return this.getBarycoord(e,t,n,r,Oi)===null?(c.x=0,c.y=0,"z"in c&&(c.z=0),"w"in c&&(c.w=0),null):(c.setScalar(0),c.addScaledVector(s,Oi.x),c.addScaledVector(a,Oi.y),c.addScaledVector(o,Oi.z),c)}static getInterpolatedAttribute(e,t,n,r,s,a){return $c.setScalar(0),Qc.setScalar(0),eh.setScalar(0),$c.fromBufferAttribute(e,t),Qc.fromBufferAttribute(e,n),eh.fromBufferAttribute(e,r),a.setScalar(0),a.addScaledVector($c,s.x),a.addScaledVector(Qc,s.y),a.addScaledVector(eh,s.z),a}static isFrontFacing(e,t,n,r){return ni.subVectors(n,t),Bi.subVectors(e,t),ni.cross(Bi).dot(r)<0}set(e,t,n){return this.a.copy(e),this.b.copy(t),this.c.copy(n),this}setFromPointsAndIndices(e,t,n,r){return this.a.copy(e[t]),this.b.copy(e[n]),this.c.copy(e[r]),this}setFromAttributeAndIndices(e,t,n,r){return this.a.fromBufferAttribute(e,t),this.b.fromBufferAttribute(e,n),this.c.fromBufferAttribute(e,r),this}clone(){return new this.constructor().copy(this)}copy(e){return this.a.copy(e.a),this.b.copy(e.b),this.c.copy(e.c),this}getArea(){return ni.subVectors(this.c,this.b),Bi.subVectors(this.a,this.b),.5*ni.cross(Bi).length()}getMidpoint(e){return e.addVectors(this.a,this.b).add(this.c).multiplyScalar(1/3)}getNormal(e){return i.getNormal(this.a,this.b,this.c,e)}getPlane(e){return e.setFromCoplanarPoints(this.a,this.b,this.c)}getBarycoord(e,t){return i.getBarycoord(e,this.a,this.b,this.c,t)}getInterpolation(e,t,n,r,s){return i.getInterpolation(e,this.a,this.b,this.c,t,n,r,s)}containsPoint(e){return i.containsPoint(e,this.a,this.b,this.c)}isFrontFacing(e){return i.isFrontFacing(this.a,this.b,this.c,e)}intersectsBox(e){return e.intersectsTriangle(this)}closestPointToPoint(e,t){let n=this.a,r=this.b,s=this.c,a,o;bs.subVectors(r,n),Ss.subVectors(s,n),Jc.subVectors(e,n);let c=bs.dot(Jc),h=Ss.dot(Jc);if(c<=0&&h<=0)return t.copy(n);Zc.subVectors(e,r);let l=bs.dot(Zc),u=Ss.dot(Zc);if(l>=0&&u<=l)return t.copy(r);let d=c*u-l*h;if(d<=0&&c>=0&&l<=0)return a=c/(c-l),t.copy(n).addScaledVector(bs,a);Kc.subVectors(e,s);let p=bs.dot(Kc),f=Ss.dot(Kc);if(f>=0&&p<=f)return t.copy(s);let g=p*h-c*f;if(g<=0&&h>=0&&f<=0)return o=h/(h-f),t.copy(n).addScaledVector(Ss,o);let m=l*f-p*u;if(m<=0&&u-l>=0&&p-f>=0)return Vd.subVectors(s,r),o=(u-l)/(u-l+(p-f)),t.copy(r).addScaledVector(Vd,o);let v=1/(m+g+d);return a=g*v,o=d*v,t.copy(n).addScaledVector(bs,a).addScaledVector(Ss,o)}equals(e){return e.a.equals(this.a)&&e.b.equals(this.b)&&e.c.equals(this.c)}},rf={aliceblue:15792383,antiquewhite:16444375,aqua:65535,aquamarine:8388564,azure:15794175,beige:16119260,bisque:16770244,black:0,blanchedalmond:16772045,blue:255,blueviolet:9055202,brown:10824234,burlywood:14596231,cadetblue:6266528,chartreuse:8388352,chocolate:13789470,coral:16744272,cornflowerblue:6591981,cornsilk:16775388,crimson:14423100,cyan:65535,darkblue:139,darkcyan:35723,darkgoldenrod:12092939,darkgray:11119017,darkgreen:25600,darkgrey:11119017,darkkhaki:12433259,darkmagenta:9109643,darkolivegreen:5597999,darkorange:16747520,darkorchid:10040012,darkred:9109504,darksalmon:15308410,darkseagreen:9419919,darkslateblue:4734347,darkslategray:3100495,darkslategrey:3100495,darkturquoise:52945,darkviolet:9699539,deeppink:16716947,deepskyblue:49151,dimgray:6908265,dimgrey:6908265,dodgerblue:2003199,firebrick:11674146,floralwhite:16775920,forestgreen:2263842,fuchsia:16711935,gainsboro:14474460,ghostwhite:16316671,gold:16766720,goldenrod:14329120,gray:8421504,green:32768,greenyellow:11403055,grey:8421504,honeydew:15794160,hotpink:16738740,indianred:13458524,indigo:4915330,ivory:16777200,khaki:15787660,lavender:15132410,lavenderblush:16773365,lawngreen:8190976,lemonchiffon:16775885,lightblue:11393254,lightcoral:15761536,lightcyan:14745599,lightgoldenrodyellow:16448210,lightgray:13882323,lightgreen:9498256,lightgrey:13882323,lightpink:16758465,lightsalmon:16752762,lightseagreen:2142890,lightskyblue:8900346,lightslategray:7833753,lightslategrey:7833753,lightsteelblue:11584734,lightyellow:16777184,lime:65280,limegreen:3329330,linen:16445670,magenta:16711935,maroon:8388608,mediumaquamarine:6737322,mediumblue:205,mediumorchid:12211667,mediumpurple:9662683,mediumseagreen:3978097,mediumslateblue:8087790,mediumspringgreen:64154,mediumturquoise:4772300,mediumvioletred:13047173,midnightblue:1644912,mintcream:16121850,mistyrose:16770273,moccasin:16770229,navajowhite:16768685,navy:128,oldlace:16643558,olive:8421376,olivedrab:7048739,orange:16753920,orangered:16729344,orchid:14315734,palegoldenrod:15657130,palegreen:10025880,paleturquoise:11529966,palevioletred:14381203,papayawhip:16773077,peachpuff:16767673,peru:13468991,pink:16761035,plum:14524637,powderblue:11591910,purple:8388736,rebeccapurple:6697881,red:16711680,rosybrown:12357519,royalblue:4286945,saddlebrown:9127187,salmon:16416882,sandybrown:16032864,seagreen:3050327,seashell:16774638,sienna:10506797,silver:12632256,skyblue:8900331,slateblue:6970061,slategray:7372944,slategrey:7372944,snow:16775930,springgreen:65407,steelblue:4620980,tan:13808780,teal:32896,thistle:14204888,tomato:16737095,turquoise:4251856,violet:15631086,wheat:16113331,white:16777215,whitesmoke:16119285,yellow:16776960,yellowgreen:10145074},dr={h:0,s:0,l:0},Ro={h:0,s:0,l:0};function th(i,e,t){return t<0&&(t+=1),t>1&&(t-=1),t<1/6?i+6*(e-i)*t:t<.5?e:t<2/3?i+6*(e-i)*(2/3-t):i}var Ge=class{constructor(e,t,n){return this.isColor=!0,this.r=1,this.g=1,this.b=1,this.set(e,t,n)}set(e,t,n){if(t===void 0&&n===void 0){let r=e;r&&r.isColor?this.copy(r):typeof r=="number"?this.setHex(r):typeof r=="string"&&this.setStyle(r)}else this.setRGB(e,t,n);return this}setScalar(e){return this.r=e,this.g=e,this.b=e,this}setHex(e,t=Ct){return e=Math.floor(e),this.r=(e>>16&255)/255,this.g=(e>>8&255)/255,this.b=(255&e)/255,gt.colorSpaceToWorking(this,t),this}setRGB(e,t,n,r=gt.workingColorSpace){return this.r=e,this.g=t,this.b=n,gt.colorSpaceToWorking(this,r),this}setHSL(e,t,n,r=gt.workingColorSpace){if(e=mh(e,1),t=mt(t,0,1),n=mt(n,0,1),t===0)this.r=this.g=this.b=n;else{let s=n<=.5?n*(1+t):n+t-n*t,a=2*n-s;this.r=th(a,s,e+1/3),this.g=th(a,s,e),this.b=th(a,s,e-1/3)}return gt.colorSpaceToWorking(this,r),this}setStyle(e,t=Ct){function n(s){s!==void 0&&parseFloat(s)<1&&console.warn("THREE.Color: Alpha component of "+e+" will be ignored.")}let r;if(r=/^(\w+)\(([^\)]*)\)/.exec(e)){let s,a=r[1],o=r[2];switch(a){case"rgb":case"rgba":if(s=/^\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*(?:,\s*(\d*\.?\d+)\s*)?$/.exec(o))return n(s[4]),this.setRGB(Math.min(255,parseInt(s[1],10))/255,Math.min(255,parseInt(s[2],10))/255,Math.min(255,parseInt(s[3],10))/255,t);if(s=/^\s*(\d+)\%\s*,\s*(\d+)\%\s*,\s*(\d+)\%\s*(?:,\s*(\d*\.?\d+)\s*)?$/.exec(o))return n(s[4]),this.setRGB(Math.min(100,parseInt(s[1],10))/100,Math.min(100,parseInt(s[2],10))/100,Math.min(100,parseInt(s[3],10))/100,t);break;case"hsl":case"hsla":if(s=/^\s*(\d*\.?\d+)\s*,\s*(\d*\.?\d+)\%\s*,\s*(\d*\.?\d+)\%\s*(?:,\s*(\d*\.?\d+)\s*)?$/.exec(o))return n(s[4]),this.setHSL(parseFloat(s[1])/360,parseFloat(s[2])/100,parseFloat(s[3])/100,t);break;default:console.warn("THREE.Color: Unknown color model "+e)}}else if(r=/^\#([A-Fa-f\d]+)$/.exec(e)){let s=r[1],a=s.length;if(a===3)return this.setRGB(parseInt(s.charAt(0),16)/15,parseInt(s.charAt(1),16)/15,parseInt(s.charAt(2),16)/15,t);if(a===6)return this.setHex(parseInt(s,16),t);console.warn("THREE.Color: Invalid hex color "+e)}else if(e&&e.length>0)return this.setColorName(e,t);return this}setColorName(e,t=Ct){let n=rf[e.toLowerCase()];return n!==void 0?this.setHex(n,t):console.warn("THREE.Color: Unknown color "+e),this}clone(){return new this.constructor(this.r,this.g,this.b)}copy(e){return this.r=e.r,this.g=e.g,this.b=e.b,this}copySRGBToLinear(e){return this.r=ki(e.r),this.g=ki(e.g),this.b=ki(e.b),this}copyLinearToSRGB(e){return this.r=Ps(e.r),this.g=Ps(e.g),this.b=Ps(e.b),this}convertSRGBToLinear(){return this.copySRGBToLinear(this),this}convertLinearToSRGB(){return this.copyLinearToSRGB(this),this}getHex(e=Ct){return gt.workingToColorSpace(hn.copy(this),e),65536*Math.round(mt(255*hn.r,0,255))+256*Math.round(mt(255*hn.g,0,255))+Math.round(mt(255*hn.b,0,255))}getHexString(e=Ct){return("000000"+this.getHex(e).toString(16)).slice(-6)}getHSL(e,t=gt.workingColorSpace){gt.workingToColorSpace(hn.copy(this),t);let n=hn.r,r=hn.g,s=hn.b,a=Math.max(n,r,s),o=Math.min(n,r,s),c,h,l=(o+a)/2;if(o===a)c=0,h=0;else{let u=a-o;switch(h=l<=.5?u/(a+o):u/(2-a-o),a){case n:c=(r-s)/u+(r<s?6:0);break;case r:c=(s-n)/u+2;break;case s:c=(n-r)/u+4}c/=6}return e.h=c,e.s=h,e.l=l,e}getRGB(e,t=gt.workingColorSpace){return gt.workingToColorSpace(hn.copy(this),t),e.r=hn.r,e.g=hn.g,e.b=hn.b,e}getStyle(e=Ct){gt.workingToColorSpace(hn.copy(this),e);let t=hn.r,n=hn.g,r=hn.b;return e!==Ct?`color(${e} ${t.toFixed(3)} ${n.toFixed(3)} ${r.toFixed(3)})`:`rgb(${Math.round(255*t)},${Math.round(255*n)},${Math.round(255*r)})`}offsetHSL(e,t,n){return this.getHSL(dr),this.setHSL(dr.h+e,dr.s+t,dr.l+n)}add(e){return this.r+=e.r,this.g+=e.g,this.b+=e.b,this}addColors(e,t){return this.r=e.r+t.r,this.g=e.g+t.g,this.b=e.b+t.b,this}addScalar(e){return this.r+=e,this.g+=e,this.b+=e,this}sub(e){return this.r=Math.max(0,this.r-e.r),this.g=Math.max(0,this.g-e.g),this.b=Math.max(0,this.b-e.b),this}multiply(e){return this.r*=e.r,this.g*=e.g,this.b*=e.b,this}multiplyScalar(e){return this.r*=e,this.g*=e,this.b*=e,this}lerp(e,t){return this.r+=(e.r-this.r)*t,this.g+=(e.g-this.g)*t,this.b+=(e.b-this.b)*t,this}lerpColors(e,t,n){return this.r=e.r+(t.r-e.r)*n,this.g=e.g+(t.g-e.g)*n,this.b=e.b+(t.b-e.b)*n,this}lerpHSL(e,t){this.getHSL(dr),e.getHSL(Ro);let n=ba(dr.h,Ro.h,t),r=ba(dr.s,Ro.s,t),s=ba(dr.l,Ro.l,t);return this.setHSL(n,r,s),this}setFromVector3(e){return this.r=e.x,this.g=e.y,this.b=e.z,this}applyMatrix3(e){let t=this.r,n=this.g,r=this.b,s=e.elements;return this.r=s[0]*t+s[3]*n+s[6]*r,this.g=s[1]*t+s[4]*n+s[7]*r,this.b=s[2]*t+s[5]*n+s[8]*r,this}equals(e){return e.r===this.r&&e.g===this.g&&e.b===this.b}fromArray(e,t=0){return this.r=e[t],this.g=e[t+1],this.b=e[t+2],this}toArray(e=[],t=0){return e[t]=this.r,e[t+1]=this.g,e[t+2]=this.b,e}fromBufferAttribute(e,t){return this.r=e.getX(t),this.g=e.getY(t),this.b=e.getZ(t),this}toJSON(){return this.getHex()}*[Symbol.iterator](){yield this.r,yield this.g,yield this.b}},hn=new Ge;Ge.NAMES=rf;var O0=0,Vi=class extends Gi{constructor(){super(),this.isMaterial=!0,Object.defineProperty(this,"id",{value:O0++}),this.uuid=$r(),this.name="",this.type="Material",this.blending=1,this.side=0,this.vertexColors=!1,this.opacity=1,this.transparent=!1,this.alphaHash=!1,this.blendSrc=204,this.blendDst=205,this.blendEquation=100,this.blendSrcAlpha=null,this.blendDstAlpha=null,this.blendEquationAlpha=null,this.blendColor=new Ge(0,0,0),this.blendAlpha=0,this.depthFunc=3,this.depthTest=!0,this.depthWrite=!0,this.stencilWriteMask=255,this.stencilFunc=519,this.stencilRef=0,this.stencilFuncMask=255,this.stencilFail=Gr,this.stencilZFail=Gr,this.stencilZPass=Gr,this.stencilWrite=!1,this.clippingPlanes=null,this.clipIntersection=!1,this.clipShadows=!1,this.shadowSide=null,this.colorWrite=!0,this.precision=null,this.polygonOffset=!1,this.polygonOffsetFactor=0,this.polygonOffsetUnits=0,this.dithering=!1,this.alphaToCoverage=!1,this.premultipliedAlpha=!1,this.forceSinglePass=!1,this.allowOverride=!0,this.visible=!0,this.toneMapped=!0,this.userData={},this.version=0,this._alphaTest=0}get alphaTest(){return this._alphaTest}set alphaTest(e){this._alphaTest>0!=e>0&&this.version++,this._alphaTest=e}onBeforeRender(){}onBeforeCompile(){}customProgramCacheKey(){return this.onBeforeCompile.toString()}setValues(e){if(e!==void 0)for(let t in e){let n=e[t];if(n===void 0){console.warn(`THREE.Material: parameter '${t}' has value of undefined.`);continue}let r=this[t];r!==void 0?r&&r.isColor?r.set(n):r&&r.isVector3&&n&&n.isVector3?r.copy(n):this[t]=n:console.warn(`THREE.Material: '${t}' is not a property of THREE.${this.type}.`)}}toJSON(e){let t=e===void 0||typeof e=="string";t&&(e={textures:{},images:{}});let n={metadata:{version:4.7,type:"Material",generator:"Material.toJSON"}};function r(s){let a=[];for(let o in s){let c=s[o];delete c.metadata,a.push(c)}return a}if(n.uuid=this.uuid,n.type=this.type,this.name!==""&&(n.name=this.name),this.color&&this.color.isColor&&(n.color=this.color.getHex()),this.roughness!==void 0&&(n.roughness=this.roughness),this.metalness!==void 0&&(n.metalness=this.metalness),this.sheen!==void 0&&(n.sheen=this.sheen),this.sheenColor&&this.sheenColor.isColor&&(n.sheenColor=this.sheenColor.getHex()),this.sheenRoughness!==void 0&&(n.sheenRoughness=this.sheenRoughness),this.emissive&&this.emissive.isColor&&(n.emissive=this.emissive.getHex()),this.emissiveIntensity!==void 0&&this.emissiveIntensity!==1&&(n.emissiveIntensity=this.emissiveIntensity),this.specular&&this.specular.isColor&&(n.specular=this.specular.getHex()),this.specularIntensity!==void 0&&(n.specularIntensity=this.specularIntensity),this.specularColor&&this.specularColor.isColor&&(n.specularColor=this.specularColor.getHex()),this.shininess!==void 0&&(n.shininess=this.shininess),this.clearcoat!==void 0&&(n.clearcoat=this.clearcoat),this.clearcoatRoughness!==void 0&&(n.clearcoatRoughness=this.clearcoatRoughness),this.clearcoatMap&&this.clearcoatMap.isTexture&&(n.clearcoatMap=this.clearcoatMap.toJSON(e).uuid),this.clearcoatRoughnessMap&&this.clearcoatRoughnessMap.isTexture&&(n.clearcoatRoughnessMap=this.clearcoatRoughnessMap.toJSON(e).uuid),this.clearcoatNormalMap&&this.clearcoatNormalMap.isTexture&&(n.clearcoatNormalMap=this.clearcoatNormalMap.toJSON(e).uuid,n.clearcoatNormalScale=this.clearcoatNormalScale.toArray()),this.sheenColorMap&&this.sheenColorMap.isTexture&&(n.sheenColorMap=this.sheenColorMap.toJSON(e).uuid),this.sheenRoughnessMap&&this.sheenRoughnessMap.isTexture&&(n.sheenRoughnessMap=this.sheenRoughnessMap.toJSON(e).uuid),this.dispersion!==void 0&&(n.dispersion=this.dispersion),this.iridescence!==void 0&&(n.iridescence=this.iridescence),this.iridescenceIOR!==void 0&&(n.iridescenceIOR=this.iridescenceIOR),this.iridescenceThicknessRange!==void 0&&(n.iridescenceThicknessRange=this.iridescenceThicknessRange),this.iridescenceMap&&this.iridescenceMap.isTexture&&(n.iridescenceMap=this.iridescenceMap.toJSON(e).uuid),this.iridescenceThicknessMap&&this.iridescenceThicknessMap.isTexture&&(n.iridescenceThicknessMap=this.iridescenceThicknessMap.toJSON(e).uuid),this.anisotropy!==void 0&&(n.anisotropy=this.anisotropy),this.anisotropyRotation!==void 0&&(n.anisotropyRotation=this.anisotropyRotation),this.anisotropyMap&&this.anisotropyMap.isTexture&&(n.anisotropyMap=this.anisotropyMap.toJSON(e).uuid),this.map&&this.map.isTexture&&(n.map=this.map.toJSON(e).uuid),this.matcap&&this.matcap.isTexture&&(n.matcap=this.matcap.toJSON(e).uuid),this.alphaMap&&this.alphaMap.isTexture&&(n.alphaMap=this.alphaMap.toJSON(e).uuid),this.lightMap&&this.lightMap.isTexture&&(n.lightMap=this.lightMap.toJSON(e).uuid,n.lightMapIntensity=this.lightMapIntensity),this.aoMap&&this.aoMap.isTexture&&(n.aoMap=this.aoMap.toJSON(e).uuid,n.aoMapIntensity=this.aoMapIntensity),this.bumpMap&&this.bumpMap.isTexture&&(n.bumpMap=this.bumpMap.toJSON(e).uuid,n.bumpScale=this.bumpScale),this.normalMap&&this.normalMap.isTexture&&(n.normalMap=this.normalMap.toJSON(e).uuid,n.normalMapType=this.normalMapType,n.normalScale=this.normalScale.toArray()),this.displacementMap&&this.displacementMap.isTexture&&(n.displacementMap=this.displacementMap.toJSON(e).uuid,n.displacementScale=this.displacementScale,n.displacementBias=this.displacementBias),this.roughnessMap&&this.roughnessMap.isTexture&&(n.roughnessMap=this.roughnessMap.toJSON(e).uuid),this.metalnessMap&&this.metalnessMap.isTexture&&(n.metalnessMap=this.metalnessMap.toJSON(e).uuid),this.emissiveMap&&this.emissiveMap.isTexture&&(n.emissiveMap=this.emissiveMap.toJSON(e).uuid),this.specularMap&&this.specularMap.isTexture&&(n.specularMap=this.specularMap.toJSON(e).uuid),this.specularIntensityMap&&this.specularIntensityMap.isTexture&&(n.specularIntensityMap=this.specularIntensityMap.toJSON(e).uuid),this.specularColorMap&&this.specularColorMap.isTexture&&(n.specularColorMap=this.specularColorMap.toJSON(e).uuid),this.envMap&&this.envMap.isTexture&&(n.envMap=this.envMap.toJSON(e).uuid,this.combine!==void 0&&(n.combine=this.combine)),this.envMapRotation!==void 0&&(n.envMapRotation=this.envMapRotation.toArray()),this.envMapIntensity!==void 0&&(n.envMapIntensity=this.envMapIntensity),this.reflectivity!==void 0&&(n.reflectivity=this.reflectivity),this.refractionRatio!==void 0&&(n.refractionRatio=this.refractionRatio),this.gradientMap&&this.gradientMap.isTexture&&(n.gradientMap=this.gradientMap.toJSON(e).uuid),this.transmission!==void 0&&(n.transmission=this.transmission),this.transmissionMap&&this.transmissionMap.isTexture&&(n.transmissionMap=this.transmissionMap.toJSON(e).uuid),this.thickness!==void 0&&(n.thickness=this.thickness),this.thicknessMap&&this.thicknessMap.isTexture&&(n.thicknessMap=this.thicknessMap.toJSON(e).uuid),this.attenuationDistance!==void 0&&this.attenuationDistance!==1/0&&(n.attenuationDistance=this.attenuationDistance),this.attenuationColor!==void 0&&(n.attenuationColor=this.attenuationColor.getHex()),this.size!==void 0&&(n.size=this.size),this.shadowSide!==null&&(n.shadowSide=this.shadowSide),this.sizeAttenuation!==void 0&&(n.sizeAttenuation=this.sizeAttenuation),this.blending!==1&&(n.blending=this.blending),this.side!==0&&(n.side=this.side),this.vertexColors===!0&&(n.vertexColors=!0),this.opacity<1&&(n.opacity=this.opacity),this.transparent===!0&&(n.transparent=!0),this.blendSrc!==204&&(n.blendSrc=this.blendSrc),this.blendDst!==205&&(n.blendDst=this.blendDst),this.blendEquation!==100&&(n.blendEquation=this.blendEquation),this.blendSrcAlpha!==null&&(n.blendSrcAlpha=this.blendSrcAlpha),this.blendDstAlpha!==null&&(n.blendDstAlpha=this.blendDstAlpha),this.blendEquationAlpha!==null&&(n.blendEquationAlpha=this.blendEquationAlpha),this.blendColor&&this.blendColor.isColor&&(n.blendColor=this.blendColor.getHex()),this.blendAlpha!==0&&(n.blendAlpha=this.blendAlpha),this.depthFunc!==3&&(n.depthFunc=this.depthFunc),this.depthTest===!1&&(n.depthTest=this.depthTest),this.depthWrite===!1&&(n.depthWrite=this.depthWrite),this.colorWrite===!1&&(n.colorWrite=this.colorWrite),this.stencilWriteMask!==255&&(n.stencilWriteMask=this.stencilWriteMask),this.stencilFunc!==519&&(n.stencilFunc=this.stencilFunc),this.stencilRef!==0&&(n.stencilRef=this.stencilRef),this.stencilFuncMask!==255&&(n.stencilFuncMask=this.stencilFuncMask),this.stencilFail!==Gr&&(n.stencilFail=this.stencilFail),this.stencilZFail!==Gr&&(n.stencilZFail=this.stencilZFail),this.stencilZPass!==Gr&&(n.stencilZPass=this.stencilZPass),this.stencilWrite===!0&&(n.stencilWrite=this.stencilWrite),this.rotation!==void 0&&this.rotation!==0&&(n.rotation=this.rotation),this.polygonOffset===!0&&(n.polygonOffset=!0),this.polygonOffsetFactor!==0&&(n.polygonOffsetFactor=this.polygonOffsetFactor),this.polygonOffsetUnits!==0&&(n.polygonOffsetUnits=this.polygonOffsetUnits),this.linewidth!==void 0&&this.linewidth!==1&&(n.linewidth=this.linewidth),this.dashSize!==void 0&&(n.dashSize=this.dashSize),this.gapSize!==void 0&&(n.gapSize=this.gapSize),this.scale!==void 0&&(n.scale=this.scale),this.dithering===!0&&(n.dithering=!0),this.alphaTest>0&&(n.alphaTest=this.alphaTest),this.alphaHash===!0&&(n.alphaHash=!0),this.alphaToCoverage===!0&&(n.alphaToCoverage=!0),this.premultipliedAlpha===!0&&(n.premultipliedAlpha=!0),this.forceSinglePass===!0&&(n.forceSinglePass=!0),this.wireframe===!0&&(n.wireframe=!0),this.wireframeLinewidth>1&&(n.wireframeLinewidth=this.wireframeLinewidth),this.wireframeLinecap!=="round"&&(n.wireframeLinecap=this.wireframeLinecap),this.wireframeLinejoin!=="round"&&(n.wireframeLinejoin=this.wireframeLinejoin),this.flatShading===!0&&(n.flatShading=!0),this.visible===!1&&(n.visible=!1),this.toneMapped===!1&&(n.toneMapped=!1),this.fog===!1&&(n.fog=!1),Object.keys(this.userData).length>0&&(n.userData=this.userData),t){let s=r(e.textures),a=r(e.images);s.length>0&&(n.textures=s),a.length>0&&(n.images=a)}return n}clone(){return new this.constructor().copy(this)}copy(e){this.name=e.name,this.blending=e.blending,this.side=e.side,this.vertexColors=e.vertexColors,this.opacity=e.opacity,this.transparent=e.transparent,this.blendSrc=e.blendSrc,this.blendDst=e.blendDst,this.blendEquation=e.blendEquation,this.blendSrcAlpha=e.blendSrcAlpha,this.blendDstAlpha=e.blendDstAlpha,this.blendEquationAlpha=e.blendEquationAlpha,this.blendColor.copy(e.blendColor),this.blendAlpha=e.blendAlpha,this.depthFunc=e.depthFunc,this.depthTest=e.depthTest,this.depthWrite=e.depthWrite,this.stencilWriteMask=e.stencilWriteMask,this.stencilFunc=e.stencilFunc,this.stencilRef=e.stencilRef,this.stencilFuncMask=e.stencilFuncMask,this.stencilFail=e.stencilFail,this.stencilZFail=e.stencilZFail,this.stencilZPass=e.stencilZPass,this.stencilWrite=e.stencilWrite;let t=e.clippingPlanes,n=null;if(t!==null){let r=t.length;n=new Array(r);for(let s=0;s!==r;++s)n[s]=t[s].clone()}return this.clippingPlanes=n,this.clipIntersection=e.clipIntersection,this.clipShadows=e.clipShadows,this.shadowSide=e.shadowSide,this.colorWrite=e.colorWrite,this.precision=e.precision,this.polygonOffset=e.polygonOffset,this.polygonOffsetFactor=e.polygonOffsetFactor,this.polygonOffsetUnits=e.polygonOffsetUnits,this.dithering=e.dithering,this.alphaTest=e.alphaTest,this.alphaHash=e.alphaHash,this.alphaToCoverage=e.alphaToCoverage,this.premultipliedAlpha=e.premultipliedAlpha,this.forceSinglePass=e.forceSinglePass,this.visible=e.visible,this.toneMapped=e.toneMapped,this.userData=JSON.parse(JSON.stringify(e.userData)),this}dispose(){this.dispatchEvent({type:"dispose"})}set needsUpdate(e){e===!0&&this.version++}},Bt=class extends Vi{constructor(e){super(),this.isMeshBasicMaterial=!0,this.type="MeshBasicMaterial",this.color=new Ge(16777215),this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.specularMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new nn,this.combine=0,this.reflectivity=1,this.refractionRatio=.98,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.specularMap=e.specularMap,this.alphaMap=e.alphaMap,this.envMap=e.envMap,this.envMapRotation.copy(e.envMapRotation),this.combine=e.combine,this.reflectivity=e.reflectivity,this.refractionRatio=e.refractionRatio,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.fog=e.fog,this}},Xx=z0();function z0(){let i=new ArrayBuffer(4),e=new Float32Array(i),t=new Uint32Array(i),n=new Uint32Array(512),r=new Uint32Array(512);for(let c=0;c<256;++c){let h=c-127;h<-27?(n[c]=0,n[256|c]=32768,r[c]=24,r[256|c]=24):h<-14?(n[c]=1024>>-h-14,n[256|c]=1024>>-h-14|32768,r[c]=-h-1,r[256|c]=-h-1):h<=15?(n[c]=h+15<<10,n[256|c]=h+15<<10|32768,r[c]=13,r[256|c]=13):h<128?(n[c]=31744,n[256|c]=64512,r[c]=24,r[256|c]=24):(n[c]=31744,n[256|c]=64512,r[c]=13,r[256|c]=13)}let s=new Uint32Array(2048),a=new Uint32Array(64),o=new Uint32Array(64);for(let c=1;c<1024;++c){let h=c<<13,l=0;for(;!(8388608&h);)h<<=1,l-=8388608;h&=-8388609,l+=947912704,s[c]=h|l}for(let c=1024;c<2048;++c)s[c]=939524096+(c-1024<<13);for(let c=1;c<31;++c)a[c]=c<<23;a[31]=1199570944,a[32]=2147483648;for(let c=33;c<63;++c)a[c]=2147483648+(c-32<<23);a[63]=3347054592;for(let c=1;c<64;++c)c!==32&&(o[c]=1024);return{floatView:e,uint32View:t,baseTable:n,shiftTable:r,mantissaTable:s,exponentTable:a,offsetTable:o}}var Gt=new R,Co=new me,k0=0,ot=class{constructor(e,t,n=!1){if(Array.isArray(e))throw new TypeError("THREE.BufferAttribute: array should be a Typed Array.");this.isBufferAttribute=!0,Object.defineProperty(this,"id",{value:k0++}),this.name="",this.array=e,this.itemSize=t,this.count=e!==void 0?e.length/t:0,this.normalized=n,this.usage=fh,this.updateRanges=[],this.gpuType=ri,this.version=0}onUploadCallback(){}set needsUpdate(e){e===!0&&this.version++}setUsage(e){return this.usage=e,this}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}copy(e){return this.name=e.name,this.array=new e.array.constructor(e.array),this.itemSize=e.itemSize,this.count=e.count,this.normalized=e.normalized,this.usage=e.usage,this.gpuType=e.gpuType,this}copyAt(e,t,n){e*=this.itemSize,n*=t.itemSize;for(let r=0,s=this.itemSize;r<s;r++)this.array[e+r]=t.array[n+r];return this}copyArray(e){return this.array.set(e),this}applyMatrix3(e){if(this.itemSize===2)for(let t=0,n=this.count;t<n;t++)Co.fromBufferAttribute(this,t),Co.applyMatrix3(e),this.setXY(t,Co.x,Co.y);else if(this.itemSize===3)for(let t=0,n=this.count;t<n;t++)Gt.fromBufferAttribute(this,t),Gt.applyMatrix3(e),this.setXYZ(t,Gt.x,Gt.y,Gt.z);return this}applyMatrix4(e){for(let t=0,n=this.count;t<n;t++)Gt.fromBufferAttribute(this,t),Gt.applyMatrix4(e),this.setXYZ(t,Gt.x,Gt.y,Gt.z);return this}applyNormalMatrix(e){for(let t=0,n=this.count;t<n;t++)Gt.fromBufferAttribute(this,t),Gt.applyNormalMatrix(e),this.setXYZ(t,Gt.x,Gt.y,Gt.z);return this}transformDirection(e){for(let t=0,n=this.count;t<n;t++)Gt.fromBufferAttribute(this,t),Gt.transformDirection(e),this.setXYZ(t,Gt.x,Gt.y,Gt.z);return this}set(e,t=0){return this.array.set(e,t),this}getComponent(e,t){let n=this.array[e*this.itemSize+t];return this.normalized&&(n=Rs(n,this.array)),n}setComponent(e,t,n){return this.normalized&&(n=xn(n,this.array)),this.array[e*this.itemSize+t]=n,this}getX(e){let t=this.array[e*this.itemSize];return this.normalized&&(t=Rs(t,this.array)),t}setX(e,t){return this.normalized&&(t=xn(t,this.array)),this.array[e*this.itemSize]=t,this}getY(e){let t=this.array[e*this.itemSize+1];return this.normalized&&(t=Rs(t,this.array)),t}setY(e,t){return this.normalized&&(t=xn(t,this.array)),this.array[e*this.itemSize+1]=t,this}getZ(e){let t=this.array[e*this.itemSize+2];return this.normalized&&(t=Rs(t,this.array)),t}setZ(e,t){return this.normalized&&(t=xn(t,this.array)),this.array[e*this.itemSize+2]=t,this}getW(e){let t=this.array[e*this.itemSize+3];return this.normalized&&(t=Rs(t,this.array)),t}setW(e,t){return this.normalized&&(t=xn(t,this.array)),this.array[e*this.itemSize+3]=t,this}setXY(e,t,n){return e*=this.itemSize,this.normalized&&(t=xn(t,this.array),n=xn(n,this.array)),this.array[e+0]=t,this.array[e+1]=n,this}setXYZ(e,t,n,r){return e*=this.itemSize,this.normalized&&(t=xn(t,this.array),n=xn(n,this.array),r=xn(r,this.array)),this.array[e+0]=t,this.array[e+1]=n,this.array[e+2]=r,this}setXYZW(e,t,n,r,s){return e*=this.itemSize,this.normalized&&(t=xn(t,this.array),n=xn(n,this.array),r=xn(r,this.array),s=xn(s,this.array)),this.array[e+0]=t,this.array[e+1]=n,this.array[e+2]=r,this.array[e+3]=s,this}onUpload(e){return this.onUploadCallback=e,this}clone(){return new this.constructor(this.array,this.itemSize).copy(this)}toJSON(){let e={itemSize:this.itemSize,type:this.array.constructor.name,array:Array.from(this.array),normalized:this.normalized};return this.name!==""&&(e.name=this.name),this.usage!==fh&&(e.usage=this.usage),e}};var Ca=class extends ot{constructor(e,t,n){super(new Uint16Array(e),t,n)}};var Pa=class extends ot{constructor(e,t,n){super(new Uint32Array(e),t,n)}};var We=class extends ot{constructor(e,t,n){super(new Float32Array(e),t,n)}},H0=0,Wn=new Ye,nh=new on,Ts=new R,Bn=new Xn,xa=new Xn,tn=new R,ht=class i extends Gi{constructor(){super(),this.isBufferGeometry=!0,Object.defineProperty(this,"id",{value:H0++}),this.uuid=$r(),this.name="",this.type="BufferGeometry",this.index=null,this.indirect=null,this.attributes={},this.morphAttributes={},this.morphTargetsRelative=!1,this.groups=[],this.boundingBox=null,this.boundingSphere=null,this.drawRange={start:0,count:1/0},this.userData={}}getIndex(){return this.index}setIndex(e){return Array.isArray(e)?this.index=new(du(e)?Pa:Ca)(e,1):this.index=e,this}setIndirect(e){return this.indirect=e,this}getIndirect(){return this.indirect}getAttribute(e){return this.attributes[e]}setAttribute(e,t){return this.attributes[e]=t,this}deleteAttribute(e){return delete this.attributes[e],this}hasAttribute(e){return this.attributes[e]!==void 0}addGroup(e,t,n=0){this.groups.push({start:e,count:t,materialIndex:n})}clearGroups(){this.groups=[]}setDrawRange(e,t){this.drawRange.start=e,this.drawRange.count=t}applyMatrix4(e){let t=this.attributes.position;t!==void 0&&(t.applyMatrix4(e),t.needsUpdate=!0);let n=this.attributes.normal;if(n!==void 0){let s=new ct().getNormalMatrix(e);n.applyNormalMatrix(s),n.needsUpdate=!0}let r=this.attributes.tangent;return r!==void 0&&(r.transformDirection(e),r.needsUpdate=!0),this.boundingBox!==null&&this.computeBoundingBox(),this.boundingSphere!==null&&this.computeBoundingSphere(),this}applyQuaternion(e){return Wn.makeRotationFromQuaternion(e),this.applyMatrix4(Wn),this}rotateX(e){return Wn.makeRotationX(e),this.applyMatrix4(Wn),this}rotateY(e){return Wn.makeRotationY(e),this.applyMatrix4(Wn),this}rotateZ(e){return Wn.makeRotationZ(e),this.applyMatrix4(Wn),this}translate(e,t,n){return Wn.makeTranslation(e,t,n),this.applyMatrix4(Wn),this}scale(e,t,n){return Wn.makeScale(e,t,n),this.applyMatrix4(Wn),this}lookAt(e){return nh.lookAt(e),nh.updateMatrix(),this.applyMatrix4(nh.matrix),this}center(){return this.computeBoundingBox(),this.boundingBox.getCenter(Ts).negate(),this.translate(Ts.x,Ts.y,Ts.z),this}setFromPoints(e){let t=this.getAttribute("position");if(t===void 0){let n=[];for(let r=0,s=e.length;r<s;r++){let a=e[r];n.push(a.x,a.y,a.z||0)}this.setAttribute("position",new We(n,3))}else{let n=Math.min(e.length,t.count);for(let r=0;r<n;r++){let s=e[r];t.setXYZ(r,s.x,s.y,s.z||0)}e.length>t.count&&console.warn("THREE.BufferGeometry: Buffer size too small for points data. Use .dispose() and create a new geometry."),t.needsUpdate=!0}return this}computeBoundingBox(){this.boundingBox===null&&(this.boundingBox=new Xn);let e=this.attributes.position,t=this.morphAttributes.position;if(e&&e.isGLBufferAttribute)return console.error("THREE.BufferGeometry.computeBoundingBox(): GLBufferAttribute requires a manual bounding box.",this),void this.boundingBox.set(new R(-1/0,-1/0,-1/0),new R(1/0,1/0,1/0));if(e!==void 0){if(this.boundingBox.setFromBufferAttribute(e),t)for(let n=0,r=t.length;n<r;n++){let s=t[n];Bn.setFromBufferAttribute(s),this.morphTargetsRelative?(tn.addVectors(this.boundingBox.min,Bn.min),this.boundingBox.expandByPoint(tn),tn.addVectors(this.boundingBox.max,Bn.max),this.boundingBox.expandByPoint(tn)):(this.boundingBox.expandByPoint(Bn.min),this.boundingBox.expandByPoint(Bn.max))}}else this.boundingBox.makeEmpty();(isNaN(this.boundingBox.min.x)||isNaN(this.boundingBox.min.y)||isNaN(this.boundingBox.min.z))&&console.error('THREE.BufferGeometry.computeBoundingBox(): Computed min/max have NaN values. The "position" attribute is likely to have NaN values.',this)}computeBoundingSphere(){this.boundingSphere===null&&(this.boundingSphere=new jn);let e=this.attributes.position,t=this.morphAttributes.position;if(e&&e.isGLBufferAttribute)return console.error("THREE.BufferGeometry.computeBoundingSphere(): GLBufferAttribute requires a manual bounding sphere.",this),void this.boundingSphere.set(new R,1/0);if(e){let n=this.boundingSphere.center;if(Bn.setFromBufferAttribute(e),t)for(let s=0,a=t.length;s<a;s++){let o=t[s];xa.setFromBufferAttribute(o),this.morphTargetsRelative?(tn.addVectors(Bn.min,xa.min),Bn.expandByPoint(tn),tn.addVectors(Bn.max,xa.max),Bn.expandByPoint(tn)):(Bn.expandByPoint(xa.min),Bn.expandByPoint(xa.max))}Bn.getCenter(n);let r=0;for(let s=0,a=e.count;s<a;s++)tn.fromBufferAttribute(e,s),r=Math.max(r,n.distanceToSquared(tn));if(t)for(let s=0,a=t.length;s<a;s++){let o=t[s],c=this.morphTargetsRelative;for(let h=0,l=o.count;h<l;h++)tn.fromBufferAttribute(o,h),c&&(Ts.fromBufferAttribute(e,h),tn.add(Ts)),r=Math.max(r,n.distanceToSquared(tn))}this.boundingSphere.radius=Math.sqrt(r),isNaN(this.boundingSphere.radius)&&console.error('THREE.BufferGeometry.computeBoundingSphere(): Computed radius is NaN. The "position" attribute is likely to have NaN values.',this)}}computeTangents(){let e=this.index,t=this.attributes;if(e===null||t.position===void 0||t.normal===void 0||t.uv===void 0)return void console.error("THREE.BufferGeometry: .computeTangents() failed. Missing required attributes (index, position, normal or uv)");let n=t.position,r=t.normal,s=t.uv;this.hasAttribute("tangent")===!1&&this.setAttribute("tangent",new ot(new Float32Array(4*n.count),4));let a=this.getAttribute("tangent"),o=[],c=[];for(let N=0;N<n.count;N++)o[N]=new R,c[N]=new R;let h=new R,l=new R,u=new R,d=new me,p=new me,f=new me,g=new R,m=new R;function v(N,L,W){h.fromBufferAttribute(n,N),l.fromBufferAttribute(n,L),u.fromBufferAttribute(n,W),d.fromBufferAttribute(s,N),p.fromBufferAttribute(s,L),f.fromBufferAttribute(s,W),l.sub(h),u.sub(h),p.sub(d),f.sub(d);let Z=1/(p.x*f.y-f.x*p.y);isFinite(Z)&&(g.copy(l).multiplyScalar(f.y).addScaledVector(u,-p.y).multiplyScalar(Z),m.copy(u).multiplyScalar(p.x).addScaledVector(l,-f.x).multiplyScalar(Z),o[N].add(g),o[L].add(g),o[W].add(g),c[N].add(m),c[L].add(m),c[W].add(m))}let x=this.groups;x.length===0&&(x=[{start:0,count:e.count}]);for(let N=0,L=x.length;N<L;++N){let W=x[N],Z=W.start;for(let O=Z,le=Z+W.count;O<le;O+=3)v(e.getX(O+0),e.getX(O+1),e.getX(O+2))}let _=new R,b=new R,w=new R,P=new R;function F(N){w.fromBufferAttribute(r,N),P.copy(w);let L=o[N];_.copy(L),_.sub(w.multiplyScalar(w.dot(L))).normalize(),b.crossVectors(P,L);let W=b.dot(c[N])<0?-1:1;a.setXYZW(N,_.x,_.y,_.z,W)}for(let N=0,L=x.length;N<L;++N){let W=x[N],Z=W.start;for(let O=Z,le=Z+W.count;O<le;O+=3)F(e.getX(O+0)),F(e.getX(O+1)),F(e.getX(O+2))}}computeVertexNormals(){let e=this.index,t=this.getAttribute("position");if(t!==void 0){let n=this.getAttribute("normal");if(n===void 0)n=new ot(new Float32Array(3*t.count),3),this.setAttribute("normal",n);else for(let d=0,p=n.count;d<p;d++)n.setXYZ(d,0,0,0);let r=new R,s=new R,a=new R,o=new R,c=new R,h=new R,l=new R,u=new R;if(e)for(let d=0,p=e.count;d<p;d+=3){let f=e.getX(d+0),g=e.getX(d+1),m=e.getX(d+2);r.fromBufferAttribute(t,f),s.fromBufferAttribute(t,g),a.fromBufferAttribute(t,m),l.subVectors(a,s),u.subVectors(r,s),l.cross(u),o.fromBufferAttribute(n,f),c.fromBufferAttribute(n,g),h.fromBufferAttribute(n,m),o.add(l),c.add(l),h.add(l),n.setXYZ(f,o.x,o.y,o.z),n.setXYZ(g,c.x,c.y,c.z),n.setXYZ(m,h.x,h.y,h.z)}else for(let d=0,p=t.count;d<p;d+=3)r.fromBufferAttribute(t,d+0),s.fromBufferAttribute(t,d+1),a.fromBufferAttribute(t,d+2),l.subVectors(a,s),u.subVectors(r,s),l.cross(u),n.setXYZ(d+0,l.x,l.y,l.z),n.setXYZ(d+1,l.x,l.y,l.z),n.setXYZ(d+2,l.x,l.y,l.z);this.normalizeNormals(),n.needsUpdate=!0}}normalizeNormals(){let e=this.attributes.normal;for(let t=0,n=e.count;t<n;t++)tn.fromBufferAttribute(e,t),tn.normalize(),e.setXYZ(t,tn.x,tn.y,tn.z)}toNonIndexed(){function e(o,c){let h=o.array,l=o.itemSize,u=o.normalized,d=new h.constructor(c.length*l),p=0,f=0;for(let g=0,m=c.length;g<m;g++){p=o.isInterleavedBufferAttribute?c[g]*o.data.stride+o.offset:c[g]*l;for(let v=0;v<l;v++)d[f++]=h[p++]}return new ot(d,l,u)}if(this.index===null)return console.warn("THREE.BufferGeometry.toNonIndexed(): BufferGeometry is already non-indexed."),this;let t=new i,n=this.index.array,r=this.attributes;for(let o in r){let c=e(r[o],n);t.setAttribute(o,c)}let s=this.morphAttributes;for(let o in s){let c=[],h=s[o];for(let l=0,u=h.length;l<u;l++){let d=e(h[l],n);c.push(d)}t.morphAttributes[o]=c}t.morphTargetsRelative=this.morphTargetsRelative;let a=this.groups;for(let o=0,c=a.length;o<c;o++){let h=a[o];t.addGroup(h.start,h.count,h.materialIndex)}return t}toJSON(){let e={metadata:{version:4.7,type:"BufferGeometry",generator:"BufferGeometry.toJSON"}};if(e.uuid=this.uuid,e.type=this.type,this.name!==""&&(e.name=this.name),Object.keys(this.userData).length>0&&(e.userData=this.userData),this.parameters!==void 0){let c=this.parameters;for(let h in c)c[h]!==void 0&&(e[h]=c[h]);return e}e.data={attributes:{}};let t=this.index;t!==null&&(e.data.index={type:t.array.constructor.name,array:Array.prototype.slice.call(t.array)});let n=this.attributes;for(let c in n){let h=n[c];e.data.attributes[c]=h.toJSON(e.data)}let r={},s=!1;for(let c in this.morphAttributes){let h=this.morphAttributes[c],l=[];for(let u=0,d=h.length;u<d;u++){let p=h[u];l.push(p.toJSON(e.data))}l.length>0&&(r[c]=l,s=!0)}s&&(e.data.morphAttributes=r,e.data.morphTargetsRelative=this.morphTargetsRelative);let a=this.groups;a.length>0&&(e.data.groups=JSON.parse(JSON.stringify(a)));let o=this.boundingSphere;return o!==null&&(e.data.boundingSphere=o.toJSON()),e}clone(){return new this.constructor().copy(this)}copy(e){this.index=null,this.attributes={},this.morphAttributes={},this.groups=[],this.boundingBox=null,this.boundingSphere=null;let t={};this.name=e.name;let n=e.index;n!==null&&this.setIndex(n.clone());let r=e.attributes;for(let h in r){let l=r[h];this.setAttribute(h,l.clone(t))}let s=e.morphAttributes;for(let h in s){let l=[],u=s[h];for(let d=0,p=u.length;d<p;d++)l.push(u[d].clone(t));this.morphAttributes[h]=l}this.morphTargetsRelative=e.morphTargetsRelative;let a=e.groups;for(let h=0,l=a.length;h<l;h++){let u=a[h];this.addGroup(u.start,u.count,u.materialIndex)}let o=e.boundingBox;o!==null&&(this.boundingBox=o.clone());let c=e.boundingSphere;return c!==null&&(this.boundingSphere=c.clone()),this.drawRange.start=e.drawRange.start,this.drawRange.count=e.drawRange.count,this.userData=e.userData,this}dispose(){this.dispatchEvent({type:"dispose"})}},Wd=new Ye,kr=new gr,Po=new jn,Xd=new R,Io=new R,Lo=new R,Do=new R,ih=new R,Uo=new R,jd=new R,No=new R,tt=class extends on{constructor(e=new ht,t=new Bt){super(),this.isMesh=!0,this.type="Mesh",this.geometry=e,this.material=t,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.count=1,this.updateMorphTargets()}copy(e,t){return super.copy(e,t),e.morphTargetInfluences!==void 0&&(this.morphTargetInfluences=e.morphTargetInfluences.slice()),e.morphTargetDictionary!==void 0&&(this.morphTargetDictionary=Object.assign({},e.morphTargetDictionary)),this.material=Array.isArray(e.material)?e.material.slice():e.material,this.geometry=e.geometry,this}updateMorphTargets(){let e=this.geometry.morphAttributes,t=Object.keys(e);if(t.length>0){let n=e[t[0]];if(n!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let r=0,s=n.length;r<s;r++){let a=n[r].name||String(r);this.morphTargetInfluences.push(0),this.morphTargetDictionary[a]=r}}}}getVertexPosition(e,t){let n=this.geometry,r=n.attributes.position,s=n.morphAttributes.position,a=n.morphTargetsRelative;t.fromBufferAttribute(r,e);let o=this.morphTargetInfluences;if(s&&o){Uo.set(0,0,0);for(let c=0,h=s.length;c<h;c++){let l=o[c],u=s[c];l!==0&&(ih.fromBufferAttribute(u,e),a?Uo.addScaledVector(ih,l):Uo.addScaledVector(ih.sub(t),l))}t.add(Uo)}return t}raycast(e,t){let n=this.geometry,r=this.material,s=this.matrixWorld;if(r!==void 0){if(n.boundingSphere===null&&n.computeBoundingSphere(),Po.copy(n.boundingSphere),Po.applyMatrix4(s),kr.copy(e.ray).recast(e.near),Po.containsPoint(kr.origin)===!1&&(kr.intersectSphere(Po,Xd)===null||kr.origin.distanceToSquared(Xd)>(e.far-e.near)**2))return;Wd.copy(s).invert(),kr.copy(e.ray).applyMatrix4(Wd),n.boundingBox!==null&&kr.intersectsBox(n.boundingBox)===!1||this._computeIntersections(e,t,kr)}}_computeIntersections(e,t,n){let r,s=this.geometry,a=this.material,o=s.index,c=s.attributes.position,h=s.attributes.uv,l=s.attributes.uv1,u=s.attributes.normal,d=s.groups,p=s.drawRange;if(o!==null)if(Array.isArray(a))for(let f=0,g=d.length;f<g;f++){let m=d[f],v=a[m.materialIndex];for(let x=Math.max(m.start,p.start),_=Math.min(o.count,Math.min(m.start+m.count,p.start+p.count));x<_;x+=3)r=Fo(this,v,e,n,h,l,u,o.getX(x),o.getX(x+1),o.getX(x+2)),r&&(r.faceIndex=Math.floor(x/3),r.face.materialIndex=m.materialIndex,t.push(r))}else for(let f=Math.max(0,p.start),g=Math.min(o.count,p.start+p.count);f<g;f+=3)r=Fo(this,a,e,n,h,l,u,o.getX(f),o.getX(f+1),o.getX(f+2)),r&&(r.faceIndex=Math.floor(f/3),t.push(r));else if(c!==void 0)if(Array.isArray(a))for(let f=0,g=d.length;f<g;f++){let m=d[f],v=a[m.materialIndex];for(let x=Math.max(m.start,p.start),_=Math.min(c.count,Math.min(m.start+m.count,p.start+p.count));x<_;x+=3)r=Fo(this,v,e,n,h,l,u,x,x+1,x+2),r&&(r.faceIndex=Math.floor(x/3),r.face.materialIndex=m.materialIndex,t.push(r))}else for(let f=Math.max(0,p.start),g=Math.min(c.count,p.start+p.count);f<g;f+=3)r=Fo(this,a,e,n,h,l,u,f,f+1,f+2),r&&(r.faceIndex=Math.floor(f/3),t.push(r))}};function Fo(i,e,t,n,r,s,a,o,c,h){i.getVertexPosition(o,Io),i.getVertexPosition(c,Lo),i.getVertexPosition(h,Do);let l=(function(u,d,p,f,g,m,v,x){let _;if(_=d.side===1?f.intersectTriangle(v,m,g,!0,x):f.intersectTriangle(g,m,v,d.side===0,x),_===null)return null;No.copy(x),No.applyMatrix4(u.matrixWorld);let b=p.ray.origin.distanceTo(No);return b<p.near||b>p.far?null:{distance:b,point:No.clone(),object:u}})(i,e,t,n,Io,Lo,Do,jd);if(l){let u=new R;zi.getBarycoord(jd,Io,Lo,Do,u),r&&(l.uv=zi.getInterpolatedAttribute(r,o,c,h,u,new me)),s&&(l.uv1=zi.getInterpolatedAttribute(s,o,c,h,u,new me)),a&&(l.normal=zi.getInterpolatedAttribute(a,o,c,h,u,new R),l.normal.dot(n.direction)>0&&l.normal.multiplyScalar(-1));let d={a:o,b:c,c:h,normal:new R,materialIndex:0};zi.getNormal(Io,Lo,Do,d.normal),l.face=d,l.barycoord=u}return l}var Wi=class i extends ht{constructor(e=1,t=1,n=1,r=1,s=1,a=1){super(),this.type="BoxGeometry",this.parameters={width:e,height:t,depth:n,widthSegments:r,heightSegments:s,depthSegments:a};let o=this;r=Math.floor(r),s=Math.floor(s),a=Math.floor(a);let c=[],h=[],l=[],u=[],d=0,p=0;function f(g,m,v,x,_,b,w,P,F,N,L){let W=b/F,Z=w/N,O=b/2,le=w/2,j=P/2,$=F+1,Q=N+1,fe=0,se=0,ye=new R;for(let ke=0;ke<Q;ke++){let Le=ke*Z-le;for(let De=0;De<$;De++){let ce=De*W-O;ye[g]=ce*x,ye[m]=Le*_,ye[v]=j,h.push(ye.x,ye.y,ye.z),ye[g]=0,ye[m]=0,ye[v]=P>0?1:-1,l.push(ye.x,ye.y,ye.z),u.push(De/F),u.push(1-ke/N),fe+=1}}for(let ke=0;ke<N;ke++)for(let Le=0;Le<F;Le++){let De=d+Le+$*ke,ce=d+Le+$*(ke+1),ue=d+(Le+1)+$*(ke+1),ae=d+(Le+1)+$*ke;c.push(De,ce,ae),c.push(ce,ue,ae),se+=6}o.addGroup(p,se,L),p+=se,d+=fe}f("z","y","x",-1,-1,n,t,e,a,s,0),f("z","y","x",1,-1,n,t,-e,a,s,1),f("x","z","y",1,1,e,n,t,r,a,2),f("x","z","y",1,-1,e,n,-t,r,a,3),f("x","y","z",1,-1,e,t,n,r,s,4),f("x","y","z",-1,-1,e,t,-n,r,s,5),this.setIndex(c),this.setAttribute("position",new We(h,3)),this.setAttribute("normal",new We(l,3)),this.setAttribute("uv",new We(u,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.width,e.height,e.depth,e.widthSegments,e.heightSegments,e.depthSegments)}};function Qr(i){let e={};for(let t in i){e[t]={};for(let n in i[t]){let r=i[t][n];r&&(r.isColor||r.isMatrix3||r.isMatrix4||r.isVector2||r.isVector3||r.isVector4||r.isTexture||r.isQuaternion)?r.isRenderTargetTexture?(console.warn("UniformsUtils: Textures of render targets cannot be cloned via cloneUniforms() or mergeUniforms()."),e[t][n]=null):e[t][n]=r.clone():Array.isArray(r)?e[t][n]=r.slice():e[t][n]=r}}return e}function fn(i){let e={};for(let t=0;t<i.length;t++){let n=Qr(i[t]);for(let r in n)e[r]=n[r]}return e}function pu(i){let e=i.getRenderTarget();return e===null?i.outputColorSpace:e.isXRRenderTarget===!0?e.texture.colorSpace:gt.workingColorSpace}var sf={clone:Qr,merge:fn},Et=class extends Vi{constructor(e){super(),this.isShaderMaterial=!0,this.type="ShaderMaterial",this.defines={},this.uniforms={},this.uniformsGroups=[],this.vertexShader=`void main() {
	gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
}`,this.fragmentShader=`void main() {
	gl_FragColor = vec4( 1.0, 0.0, 0.0, 1.0 );
}`,this.linewidth=1,this.wireframe=!1,this.wireframeLinewidth=1,this.fog=!1,this.lights=!1,this.clipping=!1,this.forceSinglePass=!0,this.extensions={clipCullDistance:!1,multiDraw:!1},this.defaultAttributeValues={color:[1,1,1],uv:[0,0],uv1:[0,0]},this.index0AttributeName=void 0,this.uniformsNeedUpdate=!1,this.glslVersion=null,e!==void 0&&this.setValues(e)}copy(e){return super.copy(e),this.fragmentShader=e.fragmentShader,this.vertexShader=e.vertexShader,this.uniforms=Qr(e.uniforms),this.uniformsGroups=(function(t){let n=[];for(let r=0;r<t.length;r++)n.push(t[r].clone());return n})(e.uniformsGroups),this.defines=Object.assign({},e.defines),this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.fog=e.fog,this.lights=e.lights,this.clipping=e.clipping,this.extensions=Object.assign({},e.extensions),this.glslVersion=e.glslVersion,this}toJSON(e){let t=super.toJSON(e);t.glslVersion=this.glslVersion,t.uniforms={};for(let r in this.uniforms){let s=this.uniforms[r].value;s&&s.isTexture?t.uniforms[r]={type:"t",value:s.toJSON(e).uuid}:s&&s.isColor?t.uniforms[r]={type:"c",value:s.getHex()}:s&&s.isVector2?t.uniforms[r]={type:"v2",value:s.toArray()}:s&&s.isVector3?t.uniforms[r]={type:"v3",value:s.toArray()}:s&&s.isVector4?t.uniforms[r]={type:"v4",value:s.toArray()}:s&&s.isMatrix3?t.uniforms[r]={type:"m3",value:s.toArray()}:s&&s.isMatrix4?t.uniforms[r]={type:"m4",value:s.toArray()}:t.uniforms[r]={value:s}}Object.keys(this.defines).length>0&&(t.defines=this.defines),t.vertexShader=this.vertexShader,t.fragmentShader=this.fragmentShader,t.lights=this.lights,t.clipping=this.clipping;let n={};for(let r in this.extensions)this.extensions[r]===!0&&(n[r]=!0);return Object.keys(n).length>0&&(t.extensions=n),t}},Bs=class extends on{constructor(){super(),this.isCamera=!0,this.type="Camera",this.matrixWorldInverse=new Ye,this.projectionMatrix=new Ye,this.projectionMatrixInverse=new Ye,this.coordinateSystem=Hi,this._reversedDepth=!1}get reversedDepth(){return this._reversedDepth}copy(e,t){return super.copy(e,t),this.matrixWorldInverse.copy(e.matrixWorldInverse),this.projectionMatrix.copy(e.projectionMatrix),this.projectionMatrixInverse.copy(e.projectionMatrixInverse),this.coordinateSystem=e.coordinateSystem,this}getWorldDirection(e){return super.getWorldDirection(e).negate()}updateMatrixWorld(e){super.updateMatrixWorld(e),this.matrixWorldInverse.copy(this.matrixWorld).invert()}updateWorldMatrix(e,t){super.updateWorldMatrix(e,t),this.matrixWorldInverse.copy(this.matrixWorld).invert()}clone(){return new this.constructor().copy(this)}},pr=new R,qd=new me,Yd=new me,an=class extends Bs{constructor(e=50,t=1,n=.1,r=2e3){super(),this.isPerspectiveCamera=!0,this.type="PerspectiveCamera",this.fov=e,this.zoom=1,this.near=n,this.far=r,this.focus=10,this.aspect=t,this.view=null,this.filmGauge=35,this.filmOffset=0,this.updateProjectionMatrix()}copy(e,t){return super.copy(e,t),this.fov=e.fov,this.zoom=e.zoom,this.near=e.near,this.far=e.far,this.focus=e.focus,this.aspect=e.aspect,this.view=e.view===null?null:Object.assign({},e.view),this.filmGauge=e.filmGauge,this.filmOffset=e.filmOffset,this}setFocalLength(e){let t=.5*this.getFilmHeight()/e;this.fov=2*Ls*Math.atan(t),this.updateProjectionMatrix()}getFocalLength(){let e=Math.tan(.5*Cs*this.fov);return .5*this.getFilmHeight()/e}getEffectiveFOV(){return 2*Ls*Math.atan(Math.tan(.5*Cs*this.fov)/this.zoom)}getFilmWidth(){return this.filmGauge*Math.min(this.aspect,1)}getFilmHeight(){return this.filmGauge/Math.max(this.aspect,1)}getViewBounds(e,t,n){pr.set(-1,-1,.5).applyMatrix4(this.projectionMatrixInverse),t.set(pr.x,pr.y).multiplyScalar(-e/pr.z),pr.set(1,1,.5).applyMatrix4(this.projectionMatrixInverse),n.set(pr.x,pr.y).multiplyScalar(-e/pr.z)}getViewSize(e,t){return this.getViewBounds(e,qd,Yd),t.subVectors(Yd,qd)}setViewOffset(e,t,n,r,s,a){this.aspect=e/t,this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=e,this.view.fullHeight=t,this.view.offsetX=n,this.view.offsetY=r,this.view.width=s,this.view.height=a,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){let e=this.near,t=e*Math.tan(.5*Cs*this.fov)/this.zoom,n=2*t,r=this.aspect*n,s=-.5*r,a=this.view;if(this.view!==null&&this.view.enabled){let c=a.fullWidth,h=a.fullHeight;s+=a.offsetX*r/c,t-=a.offsetY*n/h,r*=a.width/c,n*=a.height/h}let o=this.filmOffset;o!==0&&(s+=e*o/this.getFilmWidth()),this.projectionMatrix.makePerspective(s,s+r,t,t-n,e,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(e){let t=super.toJSON(e);return t.object.fov=this.fov,t.object.zoom=this.zoom,t.object.near=this.near,t.object.far=this.far,t.object.focus=this.focus,t.object.aspect=this.aspect,this.view!==null&&(t.object.view=Object.assign({},this.view)),t.object.filmGauge=this.filmGauge,t.object.filmOffset=this.filmOffset,t}},Es=-90,tl=class extends on{constructor(e,t,n){super(),this.type="CubeCamera",this.renderTarget=n,this.coordinateSystem=null,this.activeMipmapLevel=0;let r=new an(Es,1,e,t);r.layers=this.layers,this.add(r);let s=new an(Es,1,e,t);s.layers=this.layers,this.add(s);let a=new an(Es,1,e,t);a.layers=this.layers,this.add(a);let o=new an(Es,1,e,t);o.layers=this.layers,this.add(o);let c=new an(Es,1,e,t);c.layers=this.layers,this.add(c);let h=new an(Es,1,e,t);h.layers=this.layers,this.add(h)}updateCoordinateSystem(){let e=this.coordinateSystem,t=this.children.concat(),[n,r,s,a,o,c]=t;for(let h of t)this.remove(h);if(e===Hi)n.up.set(0,1,0),n.lookAt(1,0,0),r.up.set(0,1,0),r.lookAt(-1,0,0),s.up.set(0,0,-1),s.lookAt(0,1,0),a.up.set(0,0,1),a.lookAt(0,-1,0),o.up.set(0,1,0),o.lookAt(0,0,1),c.up.set(0,1,0),c.lookAt(0,0,-1);else{if(e!==Aa)throw new Error("THREE.CubeCamera.updateCoordinateSystem(): Invalid coordinate system: "+e);n.up.set(0,-1,0),n.lookAt(-1,0,0),r.up.set(0,-1,0),r.lookAt(1,0,0),s.up.set(0,0,1),s.lookAt(0,1,0),a.up.set(0,0,-1),a.lookAt(0,-1,0),o.up.set(0,-1,0),o.lookAt(0,0,1),c.up.set(0,-1,0),c.lookAt(0,0,-1)}for(let h of t)this.add(h),h.updateMatrixWorld()}update(e,t){this.parent===null&&this.updateMatrixWorld();let{renderTarget:n,activeMipmapLevel:r}=this;this.coordinateSystem!==e.coordinateSystem&&(this.coordinateSystem=e.coordinateSystem,this.updateCoordinateSystem());let[s,a,o,c,h,l]=this.children,u=e.getRenderTarget(),d=e.getActiveCubeFace(),p=e.getActiveMipmapLevel(),f=e.xr.enabled;e.xr.enabled=!1;let g=n.texture.generateMipmaps;n.texture.generateMipmaps=!1,e.setRenderTarget(n,0,r),e.render(t,s),e.setRenderTarget(n,1,r),e.render(t,a),e.setRenderTarget(n,2,r),e.render(t,o),e.setRenderTarget(n,3,r),e.render(t,c),e.setRenderTarget(n,4,r),e.render(t,h),n.texture.generateMipmaps=g,e.setRenderTarget(n,5,r),e.render(t,l),e.setRenderTarget(u,d,p),e.xr.enabled=f,n.texture.needsPMREMUpdate=!0}},Ia=class extends un{constructor(e=[],t=301,n,r,s,a,o,c,h,l){super(e,t,n,r,s,a,o,c,h,l),this.isCubeTexture=!0,this.flipY=!1}get images(){return this.image}set images(e){this.image=e}},nl=class extends dn{constructor(e=1,t={}){super(e,e,t),this.isWebGLCubeRenderTarget=!0;let n={width:e,height:e,depth:1},r=[n,n,n,n,n,n];this.texture=new Ia(r),this._setTextureOptions(t),this.texture.isRenderTargetTexture=!0}fromEquirectangularTexture(e,t){this.texture.type=t.type,this.texture.colorSpace=t.colorSpace,this.texture.generateMipmaps=t.generateMipmaps,this.texture.minFilter=t.minFilter,this.texture.magFilter=t.magFilter;let n={uniforms:{tEquirect:{value:null}},vertexShader:`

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
			`},r=new Wi(5,5,5),s=new Et({name:"CubemapFromEquirect",uniforms:Qr(n.uniforms),vertexShader:n.vertexShader,fragmentShader:n.fragmentShader,side:1,blending:0});s.uniforms.tEquirect.value=t;let a=new tt(r,s),o=t.minFilter;return t.minFilter===Ji&&(t.minFilter=Mi),new tl(1,10,this).update(e,a),t.minFilter=o,a.geometry.dispose(),a.material.dispose(),this}clear(e,t=!0,n=!0,r=!0){let s=e.getRenderTarget();for(let a=0;a<6;a++)e.setRenderTarget(this,a),e.clear(t,n,r);e.setRenderTarget(s)}},Wt=class extends on{constructor(){super(),this.isGroup=!0,this.type="Group"}},G0={type:"move"},Os=class{constructor(){this._targetRay=null,this._grip=null,this._hand=null}getHandSpace(){return this._hand===null&&(this._hand=new Wt,this._hand.matrixAutoUpdate=!1,this._hand.visible=!1,this._hand.joints={},this._hand.inputState={pinching:!1}),this._hand}getTargetRaySpace(){return this._targetRay===null&&(this._targetRay=new Wt,this._targetRay.matrixAutoUpdate=!1,this._targetRay.visible=!1,this._targetRay.hasLinearVelocity=!1,this._targetRay.linearVelocity=new R,this._targetRay.hasAngularVelocity=!1,this._targetRay.angularVelocity=new R),this._targetRay}getGripSpace(){return this._grip===null&&(this._grip=new Wt,this._grip.matrixAutoUpdate=!1,this._grip.visible=!1,this._grip.hasLinearVelocity=!1,this._grip.linearVelocity=new R,this._grip.hasAngularVelocity=!1,this._grip.angularVelocity=new R),this._grip}dispatchEvent(e){return this._targetRay!==null&&this._targetRay.dispatchEvent(e),this._grip!==null&&this._grip.dispatchEvent(e),this._hand!==null&&this._hand.dispatchEvent(e),this}connect(e){if(e&&e.hand){let t=this._hand;if(t)for(let n of e.hand.values())this._getHandJoint(t,n)}return this.dispatchEvent({type:"connected",data:e}),this}disconnect(e){return this.dispatchEvent({type:"disconnected",data:e}),this._targetRay!==null&&(this._targetRay.visible=!1),this._grip!==null&&(this._grip.visible=!1),this._hand!==null&&(this._hand.visible=!1),this}update(e,t,n){let r=null,s=null,a=null,o=this._targetRay,c=this._grip,h=this._hand;if(e&&t.session.visibilityState!=="visible-blurred"){if(h&&e.hand){a=!0;for(let g of e.hand.values()){let m=t.getJointPose(g,n),v=this._getHandJoint(h,g);m!==null&&(v.matrix.fromArray(m.transform.matrix),v.matrix.decompose(v.position,v.rotation,v.scale),v.matrixWorldNeedsUpdate=!0,v.jointRadius=m.radius),v.visible=m!==null}let l=h.joints["index-finger-tip"],u=h.joints["thumb-tip"],d=l.position.distanceTo(u.position),p=.02,f=.005;h.inputState.pinching&&d>p+f?(h.inputState.pinching=!1,this.dispatchEvent({type:"pinchend",handedness:e.handedness,target:this})):!h.inputState.pinching&&d<=p-f&&(h.inputState.pinching=!0,this.dispatchEvent({type:"pinchstart",handedness:e.handedness,target:this}))}else c!==null&&e.gripSpace&&(s=t.getPose(e.gripSpace,n),s!==null&&(c.matrix.fromArray(s.transform.matrix),c.matrix.decompose(c.position,c.rotation,c.scale),c.matrixWorldNeedsUpdate=!0,s.linearVelocity?(c.hasLinearVelocity=!0,c.linearVelocity.copy(s.linearVelocity)):c.hasLinearVelocity=!1,s.angularVelocity?(c.hasAngularVelocity=!0,c.angularVelocity.copy(s.angularVelocity)):c.hasAngularVelocity=!1));o!==null&&(r=t.getPose(e.targetRaySpace,n),r===null&&s!==null&&(r=s),r!==null&&(o.matrix.fromArray(r.transform.matrix),o.matrix.decompose(o.position,o.rotation,o.scale),o.matrixWorldNeedsUpdate=!0,r.linearVelocity?(o.hasLinearVelocity=!0,o.linearVelocity.copy(r.linearVelocity)):o.hasLinearVelocity=!1,r.angularVelocity?(o.hasAngularVelocity=!0,o.angularVelocity.copy(r.angularVelocity)):o.hasAngularVelocity=!1,this.dispatchEvent(G0)))}return o!==null&&(o.visible=r!==null),c!==null&&(c.visible=s!==null),h!==null&&(h.visible=a!==null),this}_getHandJoint(e,t){if(e.joints[t.jointName]===void 0){let n=new Wt;n.matrixAutoUpdate=!1,n.visible=!1,e.joints[t.jointName]=n,e.add(n)}return e.joints[t.jointName]}};var vr=class extends on{constructor(){super(),this.isScene=!0,this.type="Scene",this.background=null,this.environment=null,this.fog=null,this.backgroundBlurriness=0,this.backgroundIntensity=1,this.backgroundRotation=new nn,this.environmentIntensity=1,this.environmentRotation=new nn,this.overrideMaterial=null,typeof __THREE_DEVTOOLS__!="undefined"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}copy(e,t){return super.copy(e,t),e.background!==null&&(this.background=e.background.clone()),e.environment!==null&&(this.environment=e.environment.clone()),e.fog!==null&&(this.fog=e.fog.clone()),this.backgroundBlurriness=e.backgroundBlurriness,this.backgroundIntensity=e.backgroundIntensity,this.backgroundRotation.copy(e.backgroundRotation),this.environmentIntensity=e.environmentIntensity,this.environmentRotation.copy(e.environmentRotation),e.overrideMaterial!==null&&(this.overrideMaterial=e.overrideMaterial.clone()),this.matrixAutoUpdate=e.matrixAutoUpdate,this}toJSON(e){let t=super.toJSON(e);return this.fog!==null&&(t.object.fog=this.fog.toJSON()),this.backgroundBlurriness>0&&(t.object.backgroundBlurriness=this.backgroundBlurriness),this.backgroundIntensity!==1&&(t.object.backgroundIntensity=this.backgroundIntensity),t.object.backgroundRotation=this.backgroundRotation.toArray(),this.environmentIntensity!==1&&(t.object.environmentIntensity=this.environmentIntensity),t.object.environmentRotation=this.environmentRotation.toArray(),t}};var jx=new R;var qx=new R,Yx=new R,Jx=new R,Zx=new me,Kx=new me,$x=new Ye,Qx=new R,e_=new R,t_=new R,n_=new me,i_=new me,r_=new me;var s_=new R,a_=new R;var o_=new R,l_=new Mt,c_=new Mt,h_=new R,u_=new Ye,d_=new R,p_=new jn,f_=new Ye,m_=new gr;var il=class extends un{constructor(e=null,t=1,n=1,r,s,a,o,c,h=1003,l=1003,u,d){super(null,a,o,c,h,l,r,s,u,d),this.isDataTexture=!0,this.image={data:e,width:t,height:n},this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}},g_=new Ye,v_=new Ye;var zs=class extends ot{constructor(e,t,n,r=1){super(e,t,n),this.isInstancedBufferAttribute=!0,this.meshPerAttribute=r}copy(e){return super.copy(e),this.meshPerAttribute=e.meshPerAttribute,this}toJSON(){let e=super.toJSON();return e.meshPerAttribute=this.meshPerAttribute,e.isInstancedBufferAttribute=!0,e}},ws=new Ye,Jd=new Ye,Bo=[],Zd=new Xn,V0=new Ye,_a=new tt,ya=new jn,xr=class extends tt{constructor(e,t,n){super(e,t),this.isInstancedMesh=!0,this.instanceMatrix=new zs(new Float32Array(16*n),16),this.instanceColor=null,this.morphTexture=null,this.count=n,this.boundingBox=null,this.boundingSphere=null;for(let r=0;r<n;r++)this.setMatrixAt(r,V0)}computeBoundingBox(){let e=this.geometry,t=this.count;this.boundingBox===null&&(this.boundingBox=new Xn),e.boundingBox===null&&e.computeBoundingBox(),this.boundingBox.makeEmpty();for(let n=0;n<t;n++)this.getMatrixAt(n,ws),Zd.copy(e.boundingBox).applyMatrix4(ws),this.boundingBox.union(Zd)}computeBoundingSphere(){let e=this.geometry,t=this.count;this.boundingSphere===null&&(this.boundingSphere=new jn),e.boundingSphere===null&&e.computeBoundingSphere(),this.boundingSphere.makeEmpty();for(let n=0;n<t;n++)this.getMatrixAt(n,ws),ya.copy(e.boundingSphere).applyMatrix4(ws),this.boundingSphere.union(ya)}copy(e,t){return super.copy(e,t),this.instanceMatrix.copy(e.instanceMatrix),e.morphTexture!==null&&(this.morphTexture=e.morphTexture.clone()),e.instanceColor!==null&&(this.instanceColor=e.instanceColor.clone()),this.count=e.count,e.boundingBox!==null&&(this.boundingBox=e.boundingBox.clone()),e.boundingSphere!==null&&(this.boundingSphere=e.boundingSphere.clone()),this}getColorAt(e,t){t.fromArray(this.instanceColor.array,3*e)}getMatrixAt(e,t){t.fromArray(this.instanceMatrix.array,16*e)}getMorphAt(e,t){let n=t.morphTargetInfluences,r=this.morphTexture.source.data.data,s=e*(n.length+1)+1;for(let a=0;a<n.length;a++)n[a]=r[s+a]}raycast(e,t){let n=this.matrixWorld,r=this.count;if(_a.geometry=this.geometry,_a.material=this.material,_a.material!==void 0&&(this.boundingSphere===null&&this.computeBoundingSphere(),ya.copy(this.boundingSphere),ya.applyMatrix4(n),e.ray.intersectsSphere(ya)!==!1))for(let s=0;s<r;s++){this.getMatrixAt(s,ws),Jd.multiplyMatrices(n,ws),_a.matrixWorld=Jd,_a.raycast(e,Bo);for(let a=0,o=Bo.length;a<o;a++){let c=Bo[a];c.instanceId=s,c.object=this,t.push(c)}Bo.length=0}}setColorAt(e,t){this.instanceColor===null&&(this.instanceColor=new zs(new Float32Array(3*this.instanceMatrix.count).fill(1),3)),t.toArray(this.instanceColor.array,3*e)}setMatrixAt(e,t){t.toArray(this.instanceMatrix.array,16*e)}setMorphAt(e,t){let n=t.morphTargetInfluences,r=n.length+1;this.morphTexture===null&&(this.morphTexture=new il(new Float32Array(r*this.count),r,this.count,Yl,ri));let s=this.morphTexture.source.data.data,a=0;for(let h=0;h<n.length;h++)a+=n[h];let o=this.geometry.morphTargetsRelative?1:1-a,c=r*e;s[c]=o,s.set(n,c+1)}updateMorphTargets(){}dispose(){this.dispatchEvent({type:"dispose"}),this.morphTexture!==null&&(this.morphTexture.dispose(),this.morphTexture=null)}},rh=new R,W0=new R,X0=new ct,vi=class{constructor(e=new R(1,0,0),t=0){this.isPlane=!0,this.normal=e,this.constant=t}set(e,t){return this.normal.copy(e),this.constant=t,this}setComponents(e,t,n,r){return this.normal.set(e,t,n),this.constant=r,this}setFromNormalAndCoplanarPoint(e,t){return this.normal.copy(e),this.constant=-t.dot(this.normal),this}setFromCoplanarPoints(e,t,n){let r=rh.subVectors(n,t).cross(W0.subVectors(e,t)).normalize();return this.setFromNormalAndCoplanarPoint(r,e),this}copy(e){return this.normal.copy(e.normal),this.constant=e.constant,this}normalize(){let e=1/this.normal.length();return this.normal.multiplyScalar(e),this.constant*=e,this}negate(){return this.constant*=-1,this.normal.negate(),this}distanceToPoint(e){return this.normal.dot(e)+this.constant}distanceToSphere(e){return this.distanceToPoint(e.center)-e.radius}projectPoint(e,t){return t.copy(e).addScaledVector(this.normal,-this.distanceToPoint(e))}intersectLine(e,t){let n=e.delta(rh),r=this.normal.dot(n);if(r===0)return this.distanceToPoint(e.start)===0?t.copy(e.start):null;let s=-(e.start.dot(this.normal)+this.constant)/r;return s<0||s>1?null:t.copy(e.start).addScaledVector(n,s)}intersectsLine(e){let t=this.distanceToPoint(e.start),n=this.distanceToPoint(e.end);return t<0&&n>0||n<0&&t>0}intersectsBox(e){return e.intersectsPlane(this)}intersectsSphere(e){return e.intersectsPlane(this)}coplanarPoint(e){return e.copy(this.normal).multiplyScalar(-this.constant)}applyMatrix4(e,t){let n=t||X0.getNormalMatrix(e),r=this.coplanarPoint(rh).applyMatrix4(e),s=this.normal.applyMatrix3(n).normalize();return this.constant=-r.dot(s),this}translate(e){return this.constant-=e.dot(this.normal),this}equals(e){return e.normal.equals(this.normal)&&e.constant===this.constant}clone(){return new this.constructor().copy(this)}},Hr=new jn,j0=new me(.5,.5),Oo=new R,_r=class{constructor(e=new vi,t=new vi,n=new vi,r=new vi,s=new vi,a=new vi){this.planes=[e,t,n,r,s,a]}set(e,t,n,r,s,a){let o=this.planes;return o[0].copy(e),o[1].copy(t),o[2].copy(n),o[3].copy(r),o[4].copy(s),o[5].copy(a),this}copy(e){let t=this.planes;for(let n=0;n<6;n++)t[n].copy(e.planes[n]);return this}setFromProjectionMatrix(e,t=2e3,n=!1){let r=this.planes,s=e.elements,a=s[0],o=s[1],c=s[2],h=s[3],l=s[4],u=s[5],d=s[6],p=s[7],f=s[8],g=s[9],m=s[10],v=s[11],x=s[12],_=s[13],b=s[14],w=s[15];if(r[0].setComponents(h-a,p-l,v-f,w-x).normalize(),r[1].setComponents(h+a,p+l,v+f,w+x).normalize(),r[2].setComponents(h+o,p+u,v+g,w+_).normalize(),r[3].setComponents(h-o,p-u,v-g,w-_).normalize(),n)r[4].setComponents(c,d,m,b).normalize(),r[5].setComponents(h-c,p-d,v-m,w-b).normalize();else if(r[4].setComponents(h-c,p-d,v-m,w-b).normalize(),t===Hi)r[5].setComponents(h+c,p+d,v+m,w+b).normalize();else{if(t!==Aa)throw new Error("THREE.Frustum.setFromProjectionMatrix(): Invalid coordinate system: "+t);r[5].setComponents(c,d,m,b).normalize()}return this}intersectsObject(e){if(e.boundingSphere!==void 0)e.boundingSphere===null&&e.computeBoundingSphere(),Hr.copy(e.boundingSphere).applyMatrix4(e.matrixWorld);else{let t=e.geometry;t.boundingSphere===null&&t.computeBoundingSphere(),Hr.copy(t.boundingSphere).applyMatrix4(e.matrixWorld)}return this.intersectsSphere(Hr)}intersectsSprite(e){Hr.center.set(0,0,0);let t=j0.distanceTo(e.center);return Hr.radius=.7071067811865476+t,Hr.applyMatrix4(e.matrixWorld),this.intersectsSphere(Hr)}intersectsSphere(e){let t=this.planes,n=e.center,r=-e.radius;for(let s=0;s<6;s++)if(t[s].distanceToPoint(n)<r)return!1;return!0}intersectsBox(e){let t=this.planes;for(let n=0;n<6;n++){let r=t[n];if(Oo.x=r.normal.x>0?e.max.x:e.min.x,Oo.y=r.normal.y>0?e.max.y:e.min.y,Oo.z=r.normal.z>0?e.max.z:e.min.z,r.distanceToPoint(Oo)<0)return!1}return!0}containsPoint(e){let t=this.planes;for(let n=0;n<6;n++)if(t[n].distanceToPoint(e)<0)return!1;return!0}clone(){return new this.constructor().copy(this)}},mi=new Ye,gi=new _r,rl=class i{constructor(){this.coordinateSystem=Hi}intersectsObject(e,t){if(!t.isArrayCamera||t.cameras.length===0)return!1;for(let n=0;n<t.cameras.length;n++){let r=t.cameras[n];if(mi.multiplyMatrices(r.projectionMatrix,r.matrixWorldInverse),gi.setFromProjectionMatrix(mi,r.coordinateSystem,r.reversedDepth),gi.intersectsObject(e))return!0}return!1}intersectsSprite(e,t){if(!t||!t.cameras||t.cameras.length===0)return!1;for(let n=0;n<t.cameras.length;n++){let r=t.cameras[n];if(mi.multiplyMatrices(r.projectionMatrix,r.matrixWorldInverse),gi.setFromProjectionMatrix(mi,r.coordinateSystem,r.reversedDepth),gi.intersectsSprite(e))return!0}return!1}intersectsSphere(e,t){if(!t||!t.cameras||t.cameras.length===0)return!1;for(let n=0;n<t.cameras.length;n++){let r=t.cameras[n];if(mi.multiplyMatrices(r.projectionMatrix,r.matrixWorldInverse),gi.setFromProjectionMatrix(mi,r.coordinateSystem,r.reversedDepth),gi.intersectsSphere(e))return!0}return!1}intersectsBox(e,t){if(!t||!t.cameras||t.cameras.length===0)return!1;for(let n=0;n<t.cameras.length;n++){let r=t.cameras[n];if(mi.multiplyMatrices(r.projectionMatrix,r.matrixWorldInverse),gi.setFromProjectionMatrix(mi,r.coordinateSystem,r.reversedDepth),gi.intersectsBox(e))return!0}return!1}containsPoint(e,t){if(!t||!t.cameras||t.cameras.length===0)return!1;for(let n=0;n<t.cameras.length;n++){let r=t.cameras[n];if(mi.multiplyMatrices(r.projectionMatrix,r.matrixWorldInverse),gi.setFromProjectionMatrix(mi,r.coordinateSystem,r.reversedDepth),gi.containsPoint(e))return!0}return!1}clone(){return new i}};var gh=class{constructor(){this.index=0,this.pool=[],this.list=[]}push(e,t,n,r){let s=this.pool,a=this.list;this.index>=s.length&&s.push({start:-1,count:-1,z:-1,index:-1});let o=s[this.index];a.push(o),this.index++,o.start=e,o.count=t,o.z=n,o.index=r}reset(){this.list.length=0,this.index=0}},x_=new Ye,__=new Ge(1,1,1),y_=new _r,M_=new rl,b_=new Xn,S_=new jn,T_=new R,E_=new R,w_=new R,A_=new gh,R_=new tt;var C_=new R,P_=new R,I_=new Ye,L_=new gr,D_=new jn,U_=new R,N_=new R;var F_=new R,B_=new R;var sl=class extends Vi{constructor(e){super(),this.isPointsMaterial=!0,this.type="PointsMaterial",this.color=new Ge(16777215),this.map=null,this.alphaMap=null,this.size=1,this.sizeAttenuation=!0,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.alphaMap=e.alphaMap,this.size=e.size,this.sizeAttenuation=e.sizeAttenuation,this.fog=e.fog,this}},Kd=new Ye,vh=new gr,zo=new jn,ko=new R,Xi=class extends on{constructor(e=new ht,t=new sl){super(),this.isPoints=!0,this.type="Points",this.geometry=e,this.material=t,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.updateMorphTargets()}copy(e,t){return super.copy(e,t),this.material=Array.isArray(e.material)?e.material.slice():e.material,this.geometry=e.geometry,this}raycast(e,t){let n=this.geometry,r=this.matrixWorld,s=e.params.Points.threshold,a=n.drawRange;if(n.boundingSphere===null&&n.computeBoundingSphere(),zo.copy(n.boundingSphere),zo.applyMatrix4(r),zo.radius+=s,e.ray.intersectsSphere(zo)===!1)return;Kd.copy(r).invert(),vh.copy(e.ray).applyMatrix4(Kd);let o=s/((this.scale.x+this.scale.y+this.scale.z)/3),c=o*o,h=n.index,l=n.attributes.position;if(h!==null)for(let u=Math.max(0,a.start),d=Math.min(h.count,a.start+a.count);u<d;u++){let p=h.getX(u);ko.fromBufferAttribute(l,p),$d(ko,p,c,r,e,t,this)}else for(let u=Math.max(0,a.start),d=Math.min(l.count,a.start+a.count);u<d;u++)ko.fromBufferAttribute(l,u),$d(ko,u,c,r,e,t,this)}updateMorphTargets(){let e=this.geometry.morphAttributes,t=Object.keys(e);if(t.length>0){let n=e[t[0]];if(n!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let r=0,s=n.length;r<s;r++){let a=n[r].name||String(r);this.morphTargetInfluences.push(0),this.morphTargetDictionary[a]=r}}}}};function $d(i,e,t,n,r,s,a){let o=vh.distanceSqToPoint(i);if(o<t){let c=new R;vh.closestPointToPoint(i,c),c.applyMatrix4(n);let h=r.ray.origin.distanceTo(c);if(h<r.near||h>r.far)return;s.push({distance:h,distanceToRay:Math.sqrt(o),point:c,index:e,face:null,faceIndex:null,barycoord:null,object:a})}}var ji=class extends un{constructor(e,t,n,r,s,a,o,c,h){super(e,t,n,r,s,a,o,c,h),this.isCanvasTexture=!0,this.needsUpdate=!0}},La=class extends un{constructor(e,t,n=1014,r,s,a,o=1003,c=1003,h,l=1026,u=1){if(l!==Za&&l!==1027)throw new Error("DepthTexture format must be either THREE.DepthFormat or THREE.DepthStencilFormat");super({width:e,height:t,depth:u},r,s,a,o,c,l,n,h),this.isDepthTexture=!0,this.flipY=!1,this.generateMipmaps=!1,this.compareFunction=null}copy(e){return super.copy(e),this.source=new Ns(Object.assign({},e.image)),this.compareFunction=e.compareFunction,this}toJSON(e){let t=super.toJSON(e);return this.compareFunction!==null&&(t.compareFunction=this.compareFunction),t}},Da=class extends un{constructor(e=null){super(),this.sourceTexture=e,this.isExternalTexture=!0}copy(e){return super.copy(e),this.sourceTexture=e.sourceTexture,this}},al=class i extends ht{constructor(e=1,t=1,n=4,r=8,s=1){super(),this.type="CapsuleGeometry",this.parameters={radius:e,height:t,capSegments:n,radialSegments:r,heightSegments:s},t=Math.max(0,t),n=Math.max(1,Math.floor(n)),r=Math.max(3,Math.floor(r)),s=Math.max(1,Math.floor(s));let a=[],o=[],c=[],h=[],l=t/2,u=Math.PI/2*e,d=t,p=2*u+d,f=2*n+s,g=r+1,m=new R,v=new R;for(let x=0;x<=f;x++){let _=0,b=0,w=0,P=0;if(x<=n){let L=x/n,W=L*Math.PI/2;b=-l-e*Math.cos(W),w=e*Math.sin(W),P=-e*Math.cos(W),_=L*u}else if(x<=n+s){let L=(x-n)/s;b=L*t-l,w=e,P=0,_=u+L*d}else{let L=(x-n-s)/n,W=L*Math.PI/2;b=l+e*Math.sin(W),w=e*Math.cos(W),P=e*Math.sin(W),_=u+d+L*u}let F=Math.max(0,Math.min(1,_/p)),N=0;x===0?N=.5/r:x===f&&(N=-.5/r);for(let L=0;L<=r;L++){let W=L/r,Z=W*Math.PI*2,O=Math.sin(Z),le=Math.cos(Z);v.x=-w*le,v.y=b,v.z=w*O,o.push(v.x,v.y,v.z),m.set(-w*le,P,w*O),m.normalize(),c.push(m.x,m.y,m.z),h.push(W+N,F)}if(x>0){let L=(x-1)*g;for(let W=0;W<r;W++){let Z=L+W,O=L+W+1,le=x*g+W,j=x*g+W+1;a.push(Z,O,le),a.push(O,j,le)}}}this.setIndex(a),this.setAttribute("position",new We(o,3)),this.setAttribute("normal",new We(c,3)),this.setAttribute("uv",new We(h,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radius,e.height,e.capSegments,e.radialSegments,e.heightSegments)}},yr=class i extends ht{constructor(e=1,t=32,n=0,r=2*Math.PI){super(),this.type="CircleGeometry",this.parameters={radius:e,segments:t,thetaStart:n,thetaLength:r},t=Math.max(3,t);let s=[],a=[],o=[],c=[],h=new R,l=new me;a.push(0,0,0),o.push(0,0,1),c.push(.5,.5);for(let u=0,d=3;u<=t;u++,d+=3){let p=n+u/t*r;h.x=e*Math.cos(p),h.y=e*Math.sin(p),a.push(h.x,h.y,h.z),o.push(0,0,1),l.x=(a[d]/e+1)/2,l.y=(a[d+1]/e+1)/2,c.push(l.x,l.y)}for(let u=1;u<=t;u++)s.push(u,u+1,0);this.setIndex(s),this.setAttribute("position",new We(a,3)),this.setAttribute("normal",new We(o,3)),this.setAttribute("uv",new We(c,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radius,e.segments,e.thetaStart,e.thetaLength)}},zn=class i extends ht{constructor(e=1,t=1,n=1,r=32,s=1,a=!1,o=0,c=2*Math.PI){super(),this.type="CylinderGeometry",this.parameters={radiusTop:e,radiusBottom:t,height:n,radialSegments:r,heightSegments:s,openEnded:a,thetaStart:o,thetaLength:c};let h=this;r=Math.floor(r),s=Math.floor(s);let l=[],u=[],d=[],p=[],f=0,g=[],m=n/2,v=0;function x(_){let b=f,w=new me,P=new R,F=0,N=_===!0?e:t,L=_===!0?1:-1;for(let Z=1;Z<=r;Z++)u.push(0,m*L,0),d.push(0,L,0),p.push(.5,.5),f++;let W=f;for(let Z=0;Z<=r;Z++){let O=Z/r*c+o,le=Math.cos(O),j=Math.sin(O);P.x=N*j,P.y=m*L,P.z=N*le,u.push(P.x,P.y,P.z),d.push(0,L,0),w.x=.5*le+.5,w.y=.5*j*L+.5,p.push(w.x,w.y),f++}for(let Z=0;Z<r;Z++){let O=b+Z,le=W+Z;_===!0?l.push(le,le+1,O):l.push(le+1,le,O),F+=3}h.addGroup(v,F,_===!0?1:2),v+=F}(function(){let _=new R,b=new R,w=0,P=(t-e)/n;for(let F=0;F<=s;F++){let N=[],L=F/s,W=L*(t-e)+e;for(let Z=0;Z<=r;Z++){let O=Z/r,le=O*c+o,j=Math.sin(le),$=Math.cos(le);b.x=W*j,b.y=-L*n+m,b.z=W*$,u.push(b.x,b.y,b.z),_.set(j,P,$).normalize(),d.push(_.x,_.y,_.z),p.push(O,1-L),N.push(f++)}g.push(N)}for(let F=0;F<r;F++)for(let N=0;N<s;N++){let L=g[N][F],W=g[N+1][F],Z=g[N+1][F+1],O=g[N][F+1];(e>0||N!==0)&&(l.push(L,W,O),w+=3),(t>0||N!==s-1)&&(l.push(W,Z,O),w+=3)}h.addGroup(v,w,0),v+=w})(),a===!1&&(e>0&&x(!0),t>0&&x(!1)),this.setIndex(l),this.setAttribute("position",new We(u,3)),this.setAttribute("normal",new We(d,3)),this.setAttribute("uv",new We(p,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radiusTop,e.radiusBottom,e.height,e.radialSegments,e.heightSegments,e.openEnded,e.thetaStart,e.thetaLength)}},ol=class i extends zn{constructor(e=1,t=1,n=32,r=1,s=!1,a=0,o=2*Math.PI){super(0,e,t,n,r,s,a,o),this.type="ConeGeometry",this.parameters={radius:e,height:t,radialSegments:n,heightSegments:r,openEnded:s,thetaStart:a,thetaLength:o}}static fromJSON(e){return new i(e.radius,e.height,e.radialSegments,e.heightSegments,e.openEnded,e.thetaStart,e.thetaLength)}},Mr=class i extends ht{constructor(e=[],t=[],n=1,r=0){super(),this.type="PolyhedronGeometry",this.parameters={vertices:e,indices:t,radius:n,detail:r};let s=[],a=[];function o(p,f,g,m){let v=m+1,x=[];for(let _=0;_<=v;_++){x[_]=[];let b=p.clone().lerp(g,_/v),w=f.clone().lerp(g,_/v),P=v-_;for(let F=0;F<=P;F++)x[_][F]=F===0&&_===v?b:b.clone().lerp(w,F/P)}for(let _=0;_<v;_++)for(let b=0;b<2*(v-_)-1;b++){let w=Math.floor(b/2);b%2==0?(c(x[_][w+1]),c(x[_+1][w]),c(x[_][w])):(c(x[_][w+1]),c(x[_+1][w+1]),c(x[_+1][w]))}}function c(p){s.push(p.x,p.y,p.z)}function h(p,f){let g=3*p;f.x=e[g+0],f.y=e[g+1],f.z=e[g+2]}function l(p,f,g,m){m<0&&p.x===1&&(a[f]=p.x-1),g.x===0&&g.z===0&&(a[f]=m/2/Math.PI+.5)}function u(p){return Math.atan2(p.z,-p.x)}function d(p){return Math.atan2(-p.y,Math.sqrt(p.x*p.x+p.z*p.z))}(function(p){let f=new R,g=new R,m=new R;for(let v=0;v<t.length;v+=3)h(t[v+0],f),h(t[v+1],g),h(t[v+2],m),o(f,g,m,p)})(r),(function(p){let f=new R;for(let g=0;g<s.length;g+=3)f.x=s[g+0],f.y=s[g+1],f.z=s[g+2],f.normalize().multiplyScalar(p),s[g+0]=f.x,s[g+1]=f.y,s[g+2]=f.z})(n),(function(){let p=new R;for(let f=0;f<s.length;f+=3){p.x=s[f+0],p.y=s[f+1],p.z=s[f+2];let g=u(p)/2/Math.PI+.5,m=d(p)/Math.PI+.5;a.push(g,1-m)}(function(){let f=new R,g=new R,m=new R,v=new R,x=new me,_=new me,b=new me;for(let w=0,P=0;w<s.length;w+=9,P+=6){f.set(s[w+0],s[w+1],s[w+2]),g.set(s[w+3],s[w+4],s[w+5]),m.set(s[w+6],s[w+7],s[w+8]),x.set(a[P+0],a[P+1]),_.set(a[P+2],a[P+3]),b.set(a[P+4],a[P+5]),v.copy(f).add(g).add(m).divideScalar(3);let F=u(v);l(x,P+0,f,F),l(_,P+2,g,F),l(b,P+4,m,F)}})(),(function(){for(let f=0;f<a.length;f+=6){let g=a[f+0],m=a[f+2],v=a[f+4],x=Math.max(g,m,v),_=Math.min(g,m,v);x>.9&&_<.1&&(g<.2&&(a[f+0]+=1),m<.2&&(a[f+2]+=1),v<.2&&(a[f+4]+=1))}})()})(),this.setAttribute("position",new We(s,3)),this.setAttribute("normal",new We(s.slice(),3)),this.setAttribute("uv",new We(a,2)),r===0?this.computeVertexNormals():this.normalizeNormals()}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.vertices,e.indices,e.radius,e.details)}},ll=class i extends Mr{constructor(e=1,t=0){let n=(1+Math.sqrt(5))/2,r=1/n;super([-1,-1,-1,-1,-1,1,-1,1,-1,-1,1,1,1,-1,-1,1,-1,1,1,1,-1,1,1,1,0,-r,-n,0,-r,n,0,r,-n,0,r,n,-r,-n,0,-r,n,0,r,-n,0,r,n,0,-n,0,-r,n,0,-r,-n,0,r,n,0,r],[3,11,7,3,7,15,3,15,13,7,19,17,7,17,6,7,6,15,17,4,8,17,8,10,17,10,6,8,0,16,8,16,2,8,2,10,0,12,1,0,1,18,0,18,16,6,10,2,6,2,13,6,13,15,2,16,18,2,18,3,2,3,13,18,1,9,18,9,11,18,11,3,4,14,12,4,12,0,4,0,8,11,9,5,11,5,19,11,19,7,19,5,14,19,14,4,19,4,17,1,12,14,1,14,5,1,5,9],e,t),this.type="DodecahedronGeometry",this.parameters={radius:e,detail:t}}static fromJSON(e){return new i(e.radius,e.detail)}},Ho=new R,Go=new R,sh=new R,Vo=new zi,cl=class extends ht{constructor(e=null,t=1){if(super(),this.type="EdgesGeometry",this.parameters={geometry:e,thresholdAngle:t},e!==null){let r=Math.pow(10,4),s=Math.cos(Cs*t),a=e.getIndex(),o=e.getAttribute("position"),c=a?a.count:o.count,h=[0,0,0],l=["a","b","c"],u=new Array(3),d={},p=[];for(let f=0;f<c;f+=3){a?(h[0]=a.getX(f),h[1]=a.getX(f+1),h[2]=a.getX(f+2)):(h[0]=f,h[1]=f+1,h[2]=f+2);let{a:g,b:m,c:v}=Vo;if(g.fromBufferAttribute(o,h[0]),m.fromBufferAttribute(o,h[1]),v.fromBufferAttribute(o,h[2]),Vo.getNormal(sh),u[0]=`${Math.round(g.x*r)},${Math.round(g.y*r)},${Math.round(g.z*r)}`,u[1]=`${Math.round(m.x*r)},${Math.round(m.y*r)},${Math.round(m.z*r)}`,u[2]=`${Math.round(v.x*r)},${Math.round(v.y*r)},${Math.round(v.z*r)}`,u[0]!==u[1]&&u[1]!==u[2]&&u[2]!==u[0])for(let x=0;x<3;x++){let _=(x+1)%3,b=u[x],w=u[_],P=Vo[l[x]],F=Vo[l[_]],N=`${b}_${w}`,L=`${w}_${b}`;L in d&&d[L]?(sh.dot(d[L].normal)<=s&&(p.push(P.x,P.y,P.z),p.push(F.x,F.y,F.z)),d[L]=null):N in d||(d[N]={index0:h[x],index1:h[_],normal:sh.clone()})}}for(let f in d)if(d[f]){let{index0:g,index1:m}=d[f];Ho.fromBufferAttribute(o,g),Go.fromBufferAttribute(o,m),p.push(Ho.x,Ho.y,Ho.z),p.push(Go.x,Go.y,Go.z)}this.setAttribute("position",new We(p,3))}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}},kn=class{constructor(){this.type="Curve",this.arcLengthDivisions=200,this.needsUpdate=!1,this.cacheArcLengths=null}getPoint(){console.warn("THREE.Curve: .getPoint() not implemented.")}getPointAt(e,t){let n=this.getUtoTmapping(e);return this.getPoint(n,t)}getPoints(e=5){let t=[];for(let n=0;n<=e;n++)t.push(this.getPoint(n/e));return t}getSpacedPoints(e=5){let t=[];for(let n=0;n<=e;n++)t.push(this.getPointAt(n/e));return t}getLength(){let e=this.getLengths();return e[e.length-1]}getLengths(e=this.arcLengthDivisions){if(this.cacheArcLengths&&this.cacheArcLengths.length===e+1&&!this.needsUpdate)return this.cacheArcLengths;this.needsUpdate=!1;let t=[],n,r=this.getPoint(0),s=0;t.push(0);for(let a=1;a<=e;a++)n=this.getPoint(a/e),s+=n.distanceTo(r),t.push(s),r=n;return this.cacheArcLengths=t,t}updateArcLengths(){this.needsUpdate=!0,this.getLengths()}getUtoTmapping(e,t=null){let n=this.getLengths(),r=0,s=n.length,a;a=t||e*n[s-1];let o,c=0,h=s-1;for(;c<=h;)if(r=Math.floor(c+(h-c)/2),o=n[r]-a,o<0)c=r+1;else{if(!(o>0)){h=r;break}h=r-1}if(r=h,n[r]===a)return r/(s-1);let l=n[r];return(r+(a-l)/(n[r+1]-l))/(s-1)}getTangent(e,t){let r=e-1e-4,s=e+1e-4;r<0&&(r=0),s>1&&(s=1);let a=this.getPoint(r),o=this.getPoint(s),c=t||(a.isVector2?new me:new R);return c.copy(o).sub(a).normalize(),c}getTangentAt(e,t){let n=this.getUtoTmapping(e);return this.getTangent(n,t)}computeFrenetFrames(e,t=!1){let n=new R,r=[],s=[],a=[],o=new R,c=new Ye;for(let p=0;p<=e;p++){let f=p/e;r[p]=this.getTangentAt(f,new R)}s[0]=new R,a[0]=new R;let h=Number.MAX_VALUE,l=Math.abs(r[0].x),u=Math.abs(r[0].y),d=Math.abs(r[0].z);l<=h&&(h=l,n.set(1,0,0)),u<=h&&(h=u,n.set(0,1,0)),d<=h&&n.set(0,0,1),o.crossVectors(r[0],n).normalize(),s[0].crossVectors(r[0],o),a[0].crossVectors(r[0],s[0]);for(let p=1;p<=e;p++){if(s[p]=s[p-1].clone(),a[p]=a[p-1].clone(),o.crossVectors(r[p-1],r[p]),o.length()>Number.EPSILON){o.normalize();let f=Math.acos(mt(r[p-1].dot(r[p]),-1,1));s[p].applyMatrix4(c.makeRotationAxis(o,f))}a[p].crossVectors(r[p],s[p])}if(t===!0){let p=Math.acos(mt(s[0].dot(s[e]),-1,1));p/=e,r[0].dot(o.crossVectors(s[0],s[e]))>0&&(p=-p);for(let f=1;f<=e;f++)s[f].applyMatrix4(c.makeRotationAxis(r[f],p*f)),a[f].crossVectors(r[f],s[f])}return{tangents:r,normals:s,binormals:a}}clone(){return new this.constructor().copy(this)}copy(e){return this.arcLengthDivisions=e.arcLengthDivisions,this}toJSON(){let e={metadata:{version:4.7,type:"Curve",generator:"Curve.toJSON"}};return e.arcLengthDivisions=this.arcLengthDivisions,e.type=this.type,e}fromJSON(e){return this.arcLengthDivisions=e.arcLengthDivisions,this}},ks=class extends kn{constructor(e=0,t=0,n=1,r=1,s=0,a=2*Math.PI,o=!1,c=0){super(),this.isEllipseCurve=!0,this.type="EllipseCurve",this.aX=e,this.aY=t,this.xRadius=n,this.yRadius=r,this.aStartAngle=s,this.aEndAngle=a,this.aClockwise=o,this.aRotation=c}getPoint(e,t=new me){let n=t,r=2*Math.PI,s=this.aEndAngle-this.aStartAngle,a=Math.abs(s)<Number.EPSILON;for(;s<0;)s+=r;for(;s>r;)s-=r;s<Number.EPSILON&&(s=a?0:r),this.aClockwise!==!0||a||(s===r?s=-r:s-=r);let o=this.aStartAngle+e*s,c=this.aX+this.xRadius*Math.cos(o),h=this.aY+this.yRadius*Math.sin(o);if(this.aRotation!==0){let l=Math.cos(this.aRotation),u=Math.sin(this.aRotation),d=c-this.aX,p=h-this.aY;c=d*l-p*u+this.aX,h=d*u+p*l+this.aY}return n.set(c,h)}copy(e){return super.copy(e),this.aX=e.aX,this.aY=e.aY,this.xRadius=e.xRadius,this.yRadius=e.yRadius,this.aStartAngle=e.aStartAngle,this.aEndAngle=e.aEndAngle,this.aClockwise=e.aClockwise,this.aRotation=e.aRotation,this}toJSON(){let e=super.toJSON();return e.aX=this.aX,e.aY=this.aY,e.xRadius=this.xRadius,e.yRadius=this.yRadius,e.aStartAngle=this.aStartAngle,e.aEndAngle=this.aEndAngle,e.aClockwise=this.aClockwise,e.aRotation=this.aRotation,e}fromJSON(e){return super.fromJSON(e),this.aX=e.aX,this.aY=e.aY,this.xRadius=e.xRadius,this.yRadius=e.yRadius,this.aStartAngle=e.aStartAngle,this.aEndAngle=e.aEndAngle,this.aClockwise=e.aClockwise,this.aRotation=e.aRotation,this}},hl=class extends ks{constructor(e,t,n,r,s,a){super(e,t,n,n,r,s,a),this.isArcCurve=!0,this.type="ArcCurve"}};function fu(){let i=0,e=0,t=0,n=0;function r(s,a,o,c){i=s,e=o,t=-3*s+3*a-2*o-c,n=2*s-2*a+o+c}return{initCatmullRom:function(s,a,o,c,h){r(a,o,h*(o-s),h*(c-a))},initNonuniformCatmullRom:function(s,a,o,c,h,l,u){let d=(a-s)/h-(o-s)/(h+l)+(o-a)/l,p=(o-a)/l-(c-a)/(l+u)+(c-o)/u;d*=l,p*=l,r(a,o,d,p)},calc:function(s){let a=s*s;return i+e*s+t*a+n*(a*s)}}}var Wo=new R,ah=new fu,oh=new fu,lh=new fu,br=class extends kn{constructor(e=[],t=!1,n="centripetal",r=.5){super(),this.isCatmullRomCurve3=!0,this.type="CatmullRomCurve3",this.points=e,this.closed=t,this.curveType=n,this.tension=r}getPoint(e,t=new R){let n=t,r=this.points,s=r.length,a=(s-(this.closed?0:1))*e,o,c,h=Math.floor(a),l=a-h;this.closed?h+=h>0?0:(Math.floor(Math.abs(h)/s)+1)*s:l===0&&h===s-1&&(h=s-2,l=1),this.closed||h>0?o=r[(h-1)%s]:(Wo.subVectors(r[0],r[1]).add(r[0]),o=Wo);let u=r[h%s],d=r[(h+1)%s];if(this.closed||h+2<s?c=r[(h+2)%s]:(Wo.subVectors(r[s-1],r[s-2]).add(r[s-1]),c=Wo),this.curveType==="centripetal"||this.curveType==="chordal"){let p=this.curveType==="chordal"?.5:.25,f=Math.pow(o.distanceToSquared(u),p),g=Math.pow(u.distanceToSquared(d),p),m=Math.pow(d.distanceToSquared(c),p);g<1e-4&&(g=1),f<1e-4&&(f=g),m<1e-4&&(m=g),ah.initNonuniformCatmullRom(o.x,u.x,d.x,c.x,f,g,m),oh.initNonuniformCatmullRom(o.y,u.y,d.y,c.y,f,g,m),lh.initNonuniformCatmullRom(o.z,u.z,d.z,c.z,f,g,m)}else this.curveType==="catmullrom"&&(ah.initCatmullRom(o.x,u.x,d.x,c.x,this.tension),oh.initCatmullRom(o.y,u.y,d.y,c.y,this.tension),lh.initCatmullRom(o.z,u.z,d.z,c.z,this.tension));return n.set(ah.calc(l),oh.calc(l),lh.calc(l)),n}copy(e){super.copy(e),this.points=[];for(let t=0,n=e.points.length;t<n;t++){let r=e.points[t];this.points.push(r.clone())}return this.closed=e.closed,this.curveType=e.curveType,this.tension=e.tension,this}toJSON(){let e=super.toJSON();e.points=[];for(let t=0,n=this.points.length;t<n;t++){let r=this.points[t];e.points.push(r.toArray())}return e.closed=this.closed,e.curveType=this.curveType,e.tension=this.tension,e}fromJSON(e){super.fromJSON(e),this.points=[];for(let t=0,n=e.points.length;t<n;t++){let r=e.points[t];this.points.push(new R().fromArray(r))}return this.closed=e.closed,this.curveType=e.curveType,this.tension=e.tension,this}};function Qd(i,e,t,n,r){let s=.5*(n-e),a=.5*(r-t),o=i*i;return(2*t-2*n+s+a)*(i*o)+(-3*t+3*n-2*s-a)*o+s*i+t}function Sa(i,e,t,n){return(function(r,s){let a=1-r;return a*a*s})(i,e)+(function(r,s){return 2*(1-r)*r*s})(i,t)+(function(r,s){return r*r*s})(i,n)}function Ta(i,e,t,n,r){return(function(s,a){let o=1-s;return o*o*o*a})(i,e)+(function(s,a){let o=1-s;return 3*o*o*s*a})(i,t)+(function(s,a){return 3*(1-s)*s*s*a})(i,n)+(function(s,a){return s*s*s*a})(i,r)}var Ua=class extends kn{constructor(e=new me,t=new me,n=new me,r=new me){super(),this.isCubicBezierCurve=!0,this.type="CubicBezierCurve",this.v0=e,this.v1=t,this.v2=n,this.v3=r}getPoint(e,t=new me){let n=t,r=this.v0,s=this.v1,a=this.v2,o=this.v3;return n.set(Ta(e,r.x,s.x,a.x,o.x),Ta(e,r.y,s.y,a.y,o.y)),n}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this.v3.copy(e.v3),this}toJSON(){let e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e.v3=this.v3.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this.v3.fromArray(e.v3),this}},ul=class extends kn{constructor(e=new R,t=new R,n=new R,r=new R){super(),this.isCubicBezierCurve3=!0,this.type="CubicBezierCurve3",this.v0=e,this.v1=t,this.v2=n,this.v3=r}getPoint(e,t=new R){let n=t,r=this.v0,s=this.v1,a=this.v2,o=this.v3;return n.set(Ta(e,r.x,s.x,a.x,o.x),Ta(e,r.y,s.y,a.y,o.y),Ta(e,r.z,s.z,a.z,o.z)),n}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this.v3.copy(e.v3),this}toJSON(){let e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e.v3=this.v3.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this.v3.fromArray(e.v3),this}},Na=class extends kn{constructor(e=new me,t=new me){super(),this.isLineCurve=!0,this.type="LineCurve",this.v1=e,this.v2=t}getPoint(e,t=new me){let n=t;return e===1?n.copy(this.v2):(n.copy(this.v2).sub(this.v1),n.multiplyScalar(e).add(this.v1)),n}getPointAt(e,t){return this.getPoint(e,t)}getTangent(e,t=new me){return t.subVectors(this.v2,this.v1).normalize()}getTangentAt(e,t){return this.getTangent(e,t)}copy(e){return super.copy(e),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){let e=super.toJSON();return e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}},dl=class extends kn{constructor(e=new R,t=new R){super(),this.isLineCurve3=!0,this.type="LineCurve3",this.v1=e,this.v2=t}getPoint(e,t=new R){let n=t;return e===1?n.copy(this.v2):(n.copy(this.v2).sub(this.v1),n.multiplyScalar(e).add(this.v1)),n}getPointAt(e,t){return this.getPoint(e,t)}getTangent(e,t=new R){return t.subVectors(this.v2,this.v1).normalize()}getTangentAt(e,t){return this.getTangent(e,t)}copy(e){return super.copy(e),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){let e=super.toJSON();return e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}},Fa=class extends kn{constructor(e=new me,t=new me,n=new me){super(),this.isQuadraticBezierCurve=!0,this.type="QuadraticBezierCurve",this.v0=e,this.v1=t,this.v2=n}getPoint(e,t=new me){let n=t,r=this.v0,s=this.v1,a=this.v2;return n.set(Sa(e,r.x,s.x,a.x),Sa(e,r.y,s.y,a.y)),n}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){let e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}},Ba=class extends kn{constructor(e=new R,t=new R,n=new R){super(),this.isQuadraticBezierCurve3=!0,this.type="QuadraticBezierCurve3",this.v0=e,this.v1=t,this.v2=n}getPoint(e,t=new R){let n=t,r=this.v0,s=this.v1,a=this.v2;return n.set(Sa(e,r.x,s.x,a.x),Sa(e,r.y,s.y,a.y),Sa(e,r.z,s.z,a.z)),n}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){let e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}},Oa=class extends kn{constructor(e=[]){super(),this.isSplineCurve=!0,this.type="SplineCurve",this.points=e}getPoint(e,t=new me){let n=t,r=this.points,s=(r.length-1)*e,a=Math.floor(s),o=s-a,c=r[a===0?a:a-1],h=r[a],l=r[a>r.length-2?r.length-1:a+1],u=r[a>r.length-3?r.length-1:a+2];return n.set(Qd(o,c.x,h.x,l.x,u.x),Qd(o,c.y,h.y,l.y,u.y)),n}copy(e){super.copy(e),this.points=[];for(let t=0,n=e.points.length;t<n;t++){let r=e.points[t];this.points.push(r.clone())}return this}toJSON(){let e=super.toJSON();e.points=[];for(let t=0,n=this.points.length;t<n;t++){let r=this.points[t];e.points.push(r.toArray())}return e}fromJSON(e){super.fromJSON(e),this.points=[];for(let t=0,n=e.points.length;t<n;t++){let r=e.points[t];this.points.push(new me().fromArray(r))}return this}},pl=Object.freeze({__proto__:null,ArcCurve:hl,CatmullRomCurve3:br,CubicBezierCurve:Ua,CubicBezierCurve3:ul,EllipseCurve:ks,LineCurve:Na,LineCurve3:dl,QuadraticBezierCurve:Fa,QuadraticBezierCurve3:Ba,SplineCurve:Oa}),fl=class extends kn{constructor(){super(),this.type="CurvePath",this.curves=[],this.autoClose=!1}add(e){this.curves.push(e)}closePath(){let e=this.curves[0].getPoint(0),t=this.curves[this.curves.length-1].getPoint(1);if(!e.equals(t)){let n=e.isVector2===!0?"LineCurve":"LineCurve3";this.curves.push(new pl[n](t,e))}return this}getPoint(e,t){let n=e*this.getLength(),r=this.getCurveLengths(),s=0;for(;s<r.length;){if(r[s]>=n){let a=r[s]-n,o=this.curves[s],c=o.getLength(),h=c===0?0:1-a/c;return o.getPointAt(h,t)}s++}return null}getLength(){let e=this.getCurveLengths();return e[e.length-1]}updateArcLengths(){this.needsUpdate=!0,this.cacheLengths=null,this.getCurveLengths()}getCurveLengths(){if(this.cacheLengths&&this.cacheLengths.length===this.curves.length)return this.cacheLengths;let e=[],t=0;for(let n=0,r=this.curves.length;n<r;n++)t+=this.curves[n].getLength(),e.push(t);return this.cacheLengths=e,e}getSpacedPoints(e=40){let t=[];for(let n=0;n<=e;n++)t.push(this.getPoint(n/e));return this.autoClose&&t.push(t[0]),t}getPoints(e=12){let t=[],n;for(let r=0,s=this.curves;r<s.length;r++){let a=s[r],o=a.isEllipseCurve?2*e:a.isLineCurve||a.isLineCurve3?1:a.isSplineCurve?e*a.points.length:e,c=a.getPoints(o);for(let h=0;h<c.length;h++){let l=c[h];n&&n.equals(l)||(t.push(l),n=l)}}return this.autoClose&&t.length>1&&!t[t.length-1].equals(t[0])&&t.push(t[0]),t}copy(e){super.copy(e),this.curves=[];for(let t=0,n=e.curves.length;t<n;t++){let r=e.curves[t];this.curves.push(r.clone())}return this.autoClose=e.autoClose,this}toJSON(){let e=super.toJSON();e.autoClose=this.autoClose,e.curves=[];for(let t=0,n=this.curves.length;t<n;t++){let r=this.curves[t];e.curves.push(r.toJSON())}return e}fromJSON(e){super.fromJSON(e),this.autoClose=e.autoClose,this.curves=[];for(let t=0,n=e.curves.length;t<n;t++){let r=e.curves[t];this.curves.push(new pl[r.type]().fromJSON(r))}return this}},za=class extends fl{constructor(e){super(),this.type="Path",this.currentPoint=new me,e&&this.setFromPoints(e)}setFromPoints(e){this.moveTo(e[0].x,e[0].y);for(let t=1,n=e.length;t<n;t++)this.lineTo(e[t].x,e[t].y);return this}moveTo(e,t){return this.currentPoint.set(e,t),this}lineTo(e,t){let n=new Na(this.currentPoint.clone(),new me(e,t));return this.curves.push(n),this.currentPoint.set(e,t),this}quadraticCurveTo(e,t,n,r){let s=new Fa(this.currentPoint.clone(),new me(e,t),new me(n,r));return this.curves.push(s),this.currentPoint.set(n,r),this}bezierCurveTo(e,t,n,r,s,a){let o=new Ua(this.currentPoint.clone(),new me(e,t),new me(n,r),new me(s,a));return this.curves.push(o),this.currentPoint.set(s,a),this}splineThru(e){let t=[this.currentPoint.clone()].concat(e),n=new Oa(t);return this.curves.push(n),this.currentPoint.copy(e[e.length-1]),this}arc(e,t,n,r,s,a){let o=this.currentPoint.x,c=this.currentPoint.y;return this.absarc(e+o,t+c,n,r,s,a),this}absarc(e,t,n,r,s,a){return this.absellipse(e,t,n,n,r,s,a),this}ellipse(e,t,n,r,s,a,o,c){let h=this.currentPoint.x,l=this.currentPoint.y;return this.absellipse(e+h,t+l,n,r,s,a,o,c),this}absellipse(e,t,n,r,s,a,o,c){let h=new ks(e,t,n,r,s,a,o,c);if(this.curves.length>0){let u=h.getPoint(0);u.equals(this.currentPoint)||this.lineTo(u.x,u.y)}this.curves.push(h);let l=h.getPoint(1);return this.currentPoint.copy(l),this}copy(e){return super.copy(e),this.currentPoint.copy(e.currentPoint),this}toJSON(){let e=super.toJSON();return e.currentPoint=this.currentPoint.toArray(),e}fromJSON(e){return super.fromJSON(e),this.currentPoint.fromArray(e.currentPoint),this}},Wr=class extends za{constructor(e){super(e),this.uuid=$r(),this.type="Shape",this.holes=[]}getPointsHoles(e){let t=[];for(let n=0,r=this.holes.length;n<r;n++)t[n]=this.holes[n].getPoints(e);return t}extractPoints(e){return{shape:this.getPoints(e),holes:this.getPointsHoles(e)}}copy(e){super.copy(e),this.holes=[];for(let t=0,n=e.holes.length;t<n;t++){let r=e.holes[t];this.holes.push(r.clone())}return this}toJSON(){let e=super.toJSON();e.uuid=this.uuid,e.holes=[];for(let t=0,n=this.holes.length;t<n;t++){let r=this.holes[t];e.holes.push(r.toJSON())}return e}fromJSON(e){super.fromJSON(e),this.uuid=e.uuid,this.holes=[];for(let t=0,n=e.holes.length;t<n;t++){let r=e.holes[t];this.holes.push(new za().fromJSON(r))}return this}};function q0(i,e,t=2){let n=e&&e.length,r=n?e[0]*t:i.length,s=ep(i,0,r,t,!0),a=[];if(!s||s.next===s.prev)return a;let o,c,h;if(n&&(s=(function(l,u,d,p){let f=[];for(let g=0,m=u.length;g<m;g++){let v=ep(l,u[g]*p,g<m-1?u[g+1]*p:l.length,p,!1);v===v.next&&(v.steiner=!0),f.push(tg(v))}f.sort($0);for(let g=0;g<f.length;g++)d=Q0(f[g],d);return d})(i,e,s,t)),i.length>80*t){o=1/0,c=1/0;let l=-1/0,u=-1/0;for(let d=t;d<r;d+=t){let p=i[d],f=i[d+1];p<o&&(o=p),f<c&&(c=f),p>l&&(l=p),f>u&&(u=f)}h=Math.max(l-o,u-c),h=h!==0?32767/h:0}return ka(s,a,t,o,c,h,0),a}function ep(i,e,t,n,r){let s;if(r===(function(a,o,c,h){let l=0;for(let u=o,d=c-h;u<c;u+=h)l+=(a[d]-a[u])*(a[u+1]+a[d+1]),d=u;return l})(i,e,t,n)>0)for(let a=e;a<t;a+=n)s=tp(a/n|0,i[a],i[a+1],s);else for(let a=t-n;a>=e;a-=n)s=tp(a/n|0,i[a],i[a+1],s);return s&&Hs(s,s.next)&&(Ga(s),s=s.next),s}function Xr(i,e){if(!i)return i;e||(e=i);let t,n=i;do if(t=!1,n.steiner||!Hs(n,n.next)&&Pt(n.prev,n,n.next)!==0)n=n.next;else{if(Ga(n),n=e=n.prev,n===n.next)break;t=!0}while(t||n!==e);return e}function ka(i,e,t,n,r,s,a){if(!i)return;!a&&s&&(function(c,h,l,u){let d=c;do d.z===0&&(d.z=xh(d.x,d.y,h,l,u)),d.prevZ=d.prev,d.nextZ=d.next,d=d.next;while(d!==c);d.prevZ.nextZ=null,d.prevZ=null,(function(p){let f,g=1;do{let m,v=p;p=null;let x=null;for(f=0;v;){f++;let _=v,b=0;for(let P=0;P<g&&(b++,_=_.nextZ,_);P++);let w=g;for(;b>0||w>0&&_;)b!==0&&(w===0||!_||v.z<=_.z)?(m=v,v=v.nextZ,b--):(m=_,_=_.nextZ,w--),x?x.nextZ=m:p=m,m.prevZ=x,x=m;v=_}x.nextZ=null,g*=2}while(f>1)})(d)})(i,n,r,s);let o=i;for(;i.prev!==i.next;){let c=i.prev,h=i.next;if(s?J0(i,n,r,s):Y0(i))e.push(c.i,i.i,h.i),Ga(i),i=h.next,o=h.next;else if((i=h)===o){a?a===1?ka(i=Z0(Xr(i),e),e,t,n,r,s,2):a===2&&K0(i,e,t,n,r,s):ka(Xr(i),e,t,n,r,s,1);break}}}function Y0(i){let e=i.prev,t=i,n=i.next;if(Pt(e,t,n)>=0)return!1;let r=e.x,s=t.x,a=n.x,o=e.y,c=t.y,h=n.y,l=Math.min(r,s,a),u=Math.min(o,c,h),d=Math.max(r,s,a),p=Math.max(o,c,h),f=n.next;for(;f!==e;){if(f.x>=l&&f.x<=d&&f.y>=u&&f.y<=p&&Ma(r,o,s,c,a,h,f.x,f.y)&&Pt(f.prev,f,f.next)>=0)return!1;f=f.next}return!0}function J0(i,e,t,n){let r=i.prev,s=i,a=i.next;if(Pt(r,s,a)>=0)return!1;let o=r.x,c=s.x,h=a.x,l=r.y,u=s.y,d=a.y,p=Math.min(o,c,h),f=Math.min(l,u,d),g=Math.max(o,c,h),m=Math.max(l,u,d),v=xh(p,f,e,t,n),x=xh(g,m,e,t,n),_=i.prevZ,b=i.nextZ;for(;_&&_.z>=v&&b&&b.z<=x;){if(_.x>=p&&_.x<=g&&_.y>=f&&_.y<=m&&_!==r&&_!==a&&Ma(o,l,c,u,h,d,_.x,_.y)&&Pt(_.prev,_,_.next)>=0||(_=_.prevZ,b.x>=p&&b.x<=g&&b.y>=f&&b.y<=m&&b!==r&&b!==a&&Ma(o,l,c,u,h,d,b.x,b.y)&&Pt(b.prev,b,b.next)>=0))return!1;b=b.nextZ}for(;_&&_.z>=v;){if(_.x>=p&&_.x<=g&&_.y>=f&&_.y<=m&&_!==r&&_!==a&&Ma(o,l,c,u,h,d,_.x,_.y)&&Pt(_.prev,_,_.next)>=0)return!1;_=_.prevZ}for(;b&&b.z<=x;){if(b.x>=p&&b.x<=g&&b.y>=f&&b.y<=m&&b!==r&&b!==a&&Ma(o,l,c,u,h,d,b.x,b.y)&&Pt(b.prev,b,b.next)>=0)return!1;b=b.nextZ}return!0}function Z0(i,e){let t=i;do{let n=t.prev,r=t.next.next;!Hs(n,r)&&of(n,t,t.next,r)&&Ha(n,r)&&Ha(r,n)&&(e.push(n.i,t.i,r.i),Ga(t),Ga(t.next),t=i=r),t=t.next}while(t!==i);return Xr(t)}function K0(i,e,t,n,r,s){let a=i;do{let o=a.next.next;for(;o!==a.prev;){if(a.i!==o.i&&ng(a,o)){let c=lf(a,o);return a=Xr(a,a.next),c=Xr(c,c.next),ka(a,e,t,n,r,s,0),void ka(c,e,t,n,r,s,0)}o=o.next}a=a.next}while(a!==i)}function $0(i,e){let t=i.x-e.x;return t===0&&(t=i.y-e.y,t===0)&&(t=(i.next.y-i.y)/(i.next.x-i.x)-(e.next.y-e.y)/(e.next.x-e.x)),t}function Q0(i,e){let t=(function(r,s){let a=s,o=r.x,c=r.y,h,l=-1/0;if(Hs(r,a))return a;do{if(Hs(r,a.next))return a.next;if(c<=a.y&&c>=a.next.y&&a.next.y!==a.y){let g=a.x+(c-a.y)*(a.next.x-a.x)/(a.next.y-a.y);if(g<=o&&g>l&&(l=g,h=a.x<a.next.x?a:a.next,g===o))return h}a=a.next}while(a!==s);if(!h)return null;let u=h,d=h.x,p=h.y,f=1/0;a=h;do{if(o>=a.x&&a.x>=d&&o!==a.x&&af(c<p?o:l,c,d,p,c<p?l:o,c,a.x,a.y)){let g=Math.abs(c-a.y)/(o-a.x);Ha(a,r)&&(g<f||g===f&&(a.x>h.x||a.x===h.x&&eg(h,a)))&&(h=a,f=g)}a=a.next}while(a!==u);return h})(i,e);if(!t)return e;let n=lf(t,i);return Xr(n,n.next),Xr(t,t.next)}function eg(i,e){return Pt(i.prev,i,e.prev)<0&&Pt(e.next,i,i.next)<0}function xh(i,e,t,n,r){return(i=1431655765&((i=858993459&((i=252645135&((i=16711935&((i=(i-t)*r|0)|i<<8))|i<<4))|i<<2))|i<<1))|(e=1431655765&((e=858993459&((e=252645135&((e=16711935&((e=(e-n)*r|0)|e<<8))|e<<4))|e<<2))|e<<1))<<1}function tg(i){let e=i,t=i;do(e.x<t.x||e.x===t.x&&e.y<t.y)&&(t=e),e=e.next;while(e!==i);return t}function af(i,e,t,n,r,s,a,o){return(r-a)*(e-o)>=(i-a)*(s-o)&&(i-a)*(n-o)>=(t-a)*(e-o)&&(t-a)*(s-o)>=(r-a)*(n-o)}function Ma(i,e,t,n,r,s,a,o){return!(i===a&&e===o)&&af(i,e,t,n,r,s,a,o)}function ng(i,e){return i.next.i!==e.i&&i.prev.i!==e.i&&!(function(t,n){let r=t;do{if(r.i!==t.i&&r.next.i!==t.i&&r.i!==n.i&&r.next.i!==n.i&&of(r,r.next,t,n))return!0;r=r.next}while(r!==t);return!1})(i,e)&&(Ha(i,e)&&Ha(e,i)&&(function(t,n){let r=t,s=!1,a=(t.x+n.x)/2,o=(t.y+n.y)/2;do r.y>o!=r.next.y>o&&r.next.y!==r.y&&a<(r.next.x-r.x)*(o-r.y)/(r.next.y-r.y)+r.x&&(s=!s),r=r.next;while(r!==t);return s})(i,e)&&(Pt(i.prev,i,e.prev)||Pt(i,e.prev,e))||Hs(i,e)&&Pt(i.prev,i,i.next)>0&&Pt(e.prev,e,e.next)>0)}function Pt(i,e,t){return(e.y-i.y)*(t.x-e.x)-(e.x-i.x)*(t.y-e.y)}function Hs(i,e){return i.x===e.x&&i.y===e.y}function of(i,e,t,n){let r=jo(Pt(i,e,t)),s=jo(Pt(i,e,n)),a=jo(Pt(t,n,i)),o=jo(Pt(t,n,e));return r!==s&&a!==o||!(r!==0||!Xo(i,t,e))||!(s!==0||!Xo(i,n,e))||!(a!==0||!Xo(t,i,n))||!(o!==0||!Xo(t,e,n))}function Xo(i,e,t){return e.x<=Math.max(i.x,t.x)&&e.x>=Math.min(i.x,t.x)&&e.y<=Math.max(i.y,t.y)&&e.y>=Math.min(i.y,t.y)}function jo(i){return i>0?1:i<0?-1:0}function Ha(i,e){return Pt(i.prev,i,i.next)<0?Pt(i,e,i.next)>=0&&Pt(i,i.prev,e)>=0:Pt(i,e,i.prev)<0||Pt(i,i.next,e)<0}function lf(i,e){let t=_h(i.i,i.x,i.y),n=_h(e.i,e.x,e.y),r=i.next,s=e.prev;return i.next=e,e.prev=i,t.next=r,r.prev=t,n.next=t,t.prev=n,s.next=n,n.prev=s,n}function tp(i,e,t,n){let r=_h(i,e,t);return n?(r.next=n.next,r.prev=n,n.next.prev=r,n.next=r):(r.prev=r,r.next=r),r}function Ga(i){i.next.prev=i.prev,i.prev.next=i.next,i.prevZ&&(i.prevZ.nextZ=i.nextZ),i.nextZ&&(i.nextZ.prevZ=i.prevZ)}function _h(i,e,t){return{i,x:e,y:t,prev:null,next:null,z:0,prevZ:null,nextZ:null,steiner:!1}}var yh=class{static triangulate(e,t,n=2){return q0(e,t,n)}},xi=class i{static area(e){let t=e.length,n=0;for(let r=t-1,s=0;s<t;r=s++)n+=e[r].x*e[s].y-e[s].x*e[r].y;return .5*n}static isClockWise(e){return i.area(e)<0}static triangulateShape(e,t){let n=[],r=[],s=[];np(e),ip(n,e);let a=e.length;t.forEach(np);for(let c=0;c<t.length;c++)r.push(a),a+=t[c].length,ip(n,t[c]);let o=yh.triangulate(n,r);for(let c=0;c<o.length;c+=3)s.push(o.slice(c,c+3));return s}};function np(i){let e=i.length;e>2&&i[e-1].equals(i[0])&&i.pop()}function ip(i,e){for(let t=0;t<e.length;t++)i.push(e[t].x),i.push(e[t].y)}var ml=class i extends ht{constructor(e=new Wr([new me(.5,.5),new me(-.5,.5),new me(-.5,-.5),new me(.5,-.5)]),t={}){super(),this.type="ExtrudeGeometry",this.parameters={shapes:e,options:t},e=Array.isArray(e)?e:[e];let n=this,r=[],s=[];for(let o=0,c=e.length;o<c;o++)a(e[o]);function a(o){let c=[],h=t.curveSegments!==void 0?t.curveSegments:12,l=t.steps!==void 0?t.steps:1,u=t.depth!==void 0?t.depth:1,d=t.bevelEnabled===void 0||t.bevelEnabled,p=t.bevelThickness!==void 0?t.bevelThickness:.2,f=t.bevelSize!==void 0?t.bevelSize:p-.1,g=t.bevelOffset!==void 0?t.bevelOffset:0,m=t.bevelSegments!==void 0?t.bevelSegments:3,v=t.extrudePath,x=t.UVGenerator!==void 0?t.UVGenerator:ig,_,b,w,P,F,N=!1;v&&(_=v.getSpacedPoints(l),N=!0,d=!1,b=v.computeFrenetFrames(l,!1),w=new R,P=new R,F=new R),d||(m=0,p=0,f=0,g=0);let L=o.extractPoints(h),W=L.shape,Z=L.holes;if(!xi.isClockWise(W)){W=W.reverse();for(let k=0,T=Z.length;k<T;k++){let I=Z[k];xi.isClockWise(I)&&(Z[k]=I.reverse())}}function O(k){let T=10000000000000001e-36,I=k[0];for(let H=1;H<=k.length;H++){let B=H%k.length,oe=k[B],K=oe.x-I.x,te=oe.y-I.y,ge=K*K+te*te,Te=Math.max(Math.abs(oe.x),Math.abs(oe.y),Math.abs(I.x),Math.abs(I.y));ge<=T*Te*Te?(k.splice(B,1),H--):I=oe}}O(W),Z.forEach(O);let le=Z.length,j=W;for(let k=0;k<le;k++){let T=Z[k];W=W.concat(T)}function $(k,T,I){return T||console.error("THREE.ExtrudeGeometry: vec does not exist"),k.clone().addScaledVector(T,I)}let Q=W.length;function fe(k,T,I){let H,B,oe,K=k.x-T.x,te=k.y-T.y,ge=I.x-k.x,Te=I.y-k.y,xe=K*K+te*te,Ie=K*Te-te*ge;if(Math.abs(Ie)>Number.EPSILON){let ze=Math.sqrt(xe),Ve=Math.sqrt(ge*ge+Te*Te),nt=T.x-te/ze,rt=T.y+K/ze,pt=((I.x-Te/Ve-nt)*Te-(I.y+ge/Ve-rt)*ge)/(K*Te-te*ge);H=nt+K*pt-k.x,B=rt+te*pt-k.y;let we=H*H+B*B;if(we<=2)return new me(H,B);oe=Math.sqrt(we/2)}else{let ze=!1;K>Number.EPSILON?ge>Number.EPSILON&&(ze=!0):K<-Number.EPSILON?ge<-Number.EPSILON&&(ze=!0):Math.sign(te)===Math.sign(Te)&&(ze=!0),ze?(H=-te,B=K,oe=Math.sqrt(xe)):(H=K,B=te,oe=Math.sqrt(xe/2))}return new me(H/oe,B/oe)}let se=[];for(let k=0,T=j.length,I=T-1,H=k+1;k<T;k++,I++,H++)I===T&&(I=0),H===T&&(H=0),se[k]=fe(j[k],j[I],j[H]);let ye=[],ke,Le,De=se.concat();for(let k=0,T=le;k<T;k++){let I=Z[k];ke=[];for(let H=0,B=I.length,oe=B-1,K=H+1;H<B;H++,oe++,K++)oe===B&&(oe=0),K===B&&(K=0),ke[H]=fe(I[H],I[oe],I[K]);ye.push(ke),De=De.concat(ke)}if(m===0)Le=xi.triangulateShape(j,Z);else{let k=[],T=[];for(let I=0;I<m;I++){let H=I/m,B=p*Math.cos(H*Math.PI/2),oe=f*Math.sin(H*Math.PI/2)+g;for(let K=0,te=j.length;K<te;K++){let ge=$(j[K],se[K],oe);Oe(ge.x,ge.y,-B),H===0&&k.push(ge)}for(let K=0,te=le;K<te;K++){let ge=Z[K];ke=ye[K];let Te=[];for(let xe=0,Ie=ge.length;xe<Ie;xe++){let ze=$(ge[xe],ke[xe],oe);Oe(ze.x,ze.y,-B),H===0&&Te.push(ze)}H===0&&T.push(Te)}}Le=xi.triangulateShape(k,T)}let ce=Le.length,ue=f+g;for(let k=0;k<Q;k++){let T=d?$(W[k],De[k],ue):W[k];N?(P.copy(b.normals[0]).multiplyScalar(T.x),w.copy(b.binormals[0]).multiplyScalar(T.y),F.copy(_[0]).add(P).add(w),Oe(F.x,F.y,F.z)):Oe(T.x,T.y,0)}for(let k=1;k<=l;k++)for(let T=0;T<Q;T++){let I=d?$(W[T],De[T],ue):W[T];N?(P.copy(b.normals[k]).multiplyScalar(I.x),w.copy(b.binormals[k]).multiplyScalar(I.y),F.copy(_[k]).add(P).add(w),Oe(F.x,F.y,F.z)):Oe(I.x,I.y,u/l*k)}for(let k=m-1;k>=0;k--){let T=k/m,I=p*Math.cos(T*Math.PI/2),H=f*Math.sin(T*Math.PI/2)+g;for(let B=0,oe=j.length;B<oe;B++){let K=$(j[B],se[B],H);Oe(K.x,K.y,u+I)}for(let B=0,oe=Z.length;B<oe;B++){let K=Z[B];ke=ye[B];for(let te=0,ge=K.length;te<ge;te++){let Te=$(K[te],ke[te],H);N?Oe(Te.x,Te.y+_[l-1].y,_[l-1].x+I):Oe(Te.x,Te.y,u+I)}}}function ae(k,T){let I=k.length;for(;--I>=0;){let H=I,B=I-1;B<0&&(B=k.length-1);for(let oe=0,K=l+2*m;oe<K;oe++){let te=Q*oe,ge=Q*(oe+1);C(T+H+te,T+B+te,T+B+ge,T+H+ge)}}}function Oe(k,T,I){c.push(k),c.push(T),c.push(I)}function Ze(k,T,I){A(k),A(T),A(I);let H=r.length/3,B=x.generateTopUV(n,r,H-3,H-2,H-1);z(B[0]),z(B[1]),z(B[2])}function C(k,T,I,H){A(k),A(T),A(H),A(T),A(I),A(H);let B=r.length/3,oe=x.generateSideWallUV(n,r,B-6,B-3,B-2,B-1);z(oe[0]),z(oe[1]),z(oe[3]),z(oe[1]),z(oe[2]),z(oe[3])}function A(k){r.push(c[3*k+0]),r.push(c[3*k+1]),r.push(c[3*k+2])}function z(k){s.push(k.x),s.push(k.y)}(function(){let k=r.length/3;if(d){let T=0,I=Q*T;for(let H=0;H<ce;H++){let B=Le[H];Ze(B[2]+I,B[1]+I,B[0]+I)}T=l+2*m,I=Q*T;for(let H=0;H<ce;H++){let B=Le[H];Ze(B[0]+I,B[1]+I,B[2]+I)}}else{for(let T=0;T<ce;T++){let I=Le[T];Ze(I[2],I[1],I[0])}for(let T=0;T<ce;T++){let I=Le[T];Ze(I[0]+Q*l,I[1]+Q*l,I[2]+Q*l)}}n.addGroup(k,r.length/3-k,0)})(),(function(){let k=r.length/3,T=0;ae(j,T),T+=j.length;for(let I=0,H=Z.length;I<H;I++){let B=Z[I];ae(B,T),T+=B.length}n.addGroup(k,r.length/3-k,1)})()}this.setAttribute("position",new We(r,3)),this.setAttribute("uv",new We(s,2)),this.computeVertexNormals()}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}toJSON(){let e=super.toJSON();return(function(t,n,r){if(r.shapes=[],Array.isArray(t))for(let s=0,a=t.length;s<a;s++){let o=t[s];r.shapes.push(o.uuid)}else r.shapes.push(t.uuid);return r.options=Object.assign({},n),n.extrudePath!==void 0&&(r.options.extrudePath=n.extrudePath.toJSON()),r})(this.parameters.shapes,this.parameters.options,e)}static fromJSON(e,t){let n=[];for(let s=0,a=e.shapes.length;s<a;s++){let o=t[e.shapes[s]];n.push(o)}let r=e.options.extrudePath;return r!==void 0&&(e.options.extrudePath=new pl[r.type]().fromJSON(r)),new i(n,e.options)}},ig={generateTopUV:function(i,e,t,n,r){let s=e[3*t],a=e[3*t+1],o=e[3*n],c=e[3*n+1],h=e[3*r],l=e[3*r+1];return[new me(s,a),new me(o,c),new me(h,l)]},generateSideWallUV:function(i,e,t,n,r,s){let a=e[3*t],o=e[3*t+1],c=e[3*t+2],h=e[3*n],l=e[3*n+1],u=e[3*n+2],d=e[3*r],p=e[3*r+1],f=e[3*r+2],g=e[3*s],m=e[3*s+1],v=e[3*s+2];return Math.abs(o-l)<Math.abs(a-h)?[new me(a,1-c),new me(h,1-u),new me(d,1-f),new me(g,1-v)]:[new me(o,1-c),new me(l,1-u),new me(p,1-f),new me(m,1-v)]}},gl=class i extends Mr{constructor(e=1,t=0){let n=(1+Math.sqrt(5))/2;super([-1,n,0,1,n,0,-1,-n,0,1,-n,0,0,-1,n,0,1,n,0,-1,-n,0,1,-n,n,0,-1,n,0,1,-n,0,-1,-n,0,1],[0,11,5,0,5,1,0,1,7,0,7,10,0,10,11,1,5,9,5,11,4,11,10,2,10,7,6,7,1,8,3,9,4,3,4,2,3,2,6,3,6,8,3,8,9,4,9,5,2,4,11,6,2,10,8,6,7,9,8,1],e,t),this.type="IcosahedronGeometry",this.parameters={radius:e,detail:t}}static fromJSON(e){return new i(e.radius,e.detail)}},wn=class i extends ht{constructor(e=[new me(0,-.5),new me(.5,0),new me(0,.5)],t=12,n=0,r=2*Math.PI){super(),this.type="LatheGeometry",this.parameters={points:e,segments:t,phiStart:n,phiLength:r},t=Math.floor(t),r=mt(r,0,2*Math.PI);let s=[],a=[],o=[],c=[],h=[],l=1/t,u=new R,d=new me,p=new R,f=new R,g=new R,m=0,v=0;for(let x=0;x<=e.length-1;x++)switch(x){case 0:m=e[x+1].x-e[x].x,v=e[x+1].y-e[x].y,p.x=1*v,p.y=-m,p.z=0*v,g.copy(p),p.normalize(),c.push(p.x,p.y,p.z);break;case e.length-1:c.push(g.x,g.y,g.z);break;default:m=e[x+1].x-e[x].x,v=e[x+1].y-e[x].y,p.x=1*v,p.y=-m,p.z=0*v,f.copy(p),p.x+=g.x,p.y+=g.y,p.z+=g.z,p.normalize(),c.push(p.x,p.y,p.z),g.copy(f)}for(let x=0;x<=t;x++){let _=n+x*l*r,b=Math.sin(_),w=Math.cos(_);for(let P=0;P<=e.length-1;P++){u.x=e[P].x*b,u.y=e[P].y,u.z=e[P].x*w,a.push(u.x,u.y,u.z),d.x=x/t,d.y=P/(e.length-1),o.push(d.x,d.y);let F=c[3*P+0]*b,N=c[3*P+1],L=c[3*P+0]*w;h.push(F,N,L)}}for(let x=0;x<t;x++)for(let _=0;_<e.length-1;_++){let b=_+x*e.length,w=b,P=b+e.length,F=b+e.length+1,N=b+1;s.push(w,P,N),s.push(F,N,P)}this.setIndex(s),this.setAttribute("position",new We(a,3)),this.setAttribute("uv",new We(o,2)),this.setAttribute("normal",new We(h,3))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.points,e.segments,e.phiStart,e.phiLength)}},vl=class i extends Mr{constructor(e=1,t=0){super([1,0,0,-1,0,0,0,1,0,0,-1,0,0,0,1,0,0,-1],[0,2,4,0,4,3,0,3,5,0,5,2,1,2,5,1,5,3,1,3,4,1,4,2],e,t),this.type="OctahedronGeometry",this.parameters={radius:e,detail:t}}static fromJSON(e){return new i(e.radius,e.detail)}},Lt=class i extends ht{constructor(e=1,t=1,n=1,r=1){super(),this.type="PlaneGeometry",this.parameters={width:e,height:t,widthSegments:n,heightSegments:r};let s=e/2,a=t/2,o=Math.floor(n),c=Math.floor(r),h=o+1,l=c+1,u=e/o,d=t/c,p=[],f=[],g=[],m=[];for(let v=0;v<l;v++){let x=v*d-a;for(let _=0;_<h;_++){let b=_*u-s;f.push(b,-x,0),g.push(0,0,1),m.push(_/o),m.push(1-v/c)}}for(let v=0;v<c;v++)for(let x=0;x<o;x++){let _=x+h*v,b=x+h*(v+1),w=x+1+h*(v+1),P=x+1+h*v;p.push(_,b,P),p.push(b,w,P)}this.setIndex(p),this.setAttribute("position",new We(f,3)),this.setAttribute("normal",new We(g,3)),this.setAttribute("uv",new We(m,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.width,e.height,e.widthSegments,e.heightSegments)}},xl=class i extends ht{constructor(e=.5,t=1,n=32,r=1,s=0,a=2*Math.PI){super(),this.type="RingGeometry",this.parameters={innerRadius:e,outerRadius:t,thetaSegments:n,phiSegments:r,thetaStart:s,thetaLength:a},n=Math.max(3,n);let o=[],c=[],h=[],l=[],u=e,d=(t-e)/(r=Math.max(1,r)),p=new R,f=new me;for(let g=0;g<=r;g++){for(let m=0;m<=n;m++){let v=s+m/n*a;p.x=u*Math.cos(v),p.y=u*Math.sin(v),c.push(p.x,p.y,p.z),h.push(0,0,1),f.x=(p.x/t+1)/2,f.y=(p.y/t+1)/2,l.push(f.x,f.y)}u+=d}for(let g=0;g<r;g++){let m=g*(n+1);for(let v=0;v<n;v++){let x=v+m,_=x,b=x+n+1,w=x+n+2,P=x+1;o.push(_,b,P),o.push(b,w,P)}}this.setIndex(o),this.setAttribute("position",new We(c,3)),this.setAttribute("normal",new We(h,3)),this.setAttribute("uv",new We(l,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.innerRadius,e.outerRadius,e.thetaSegments,e.phiSegments,e.thetaStart,e.thetaLength)}},Gs=class i extends ht{constructor(e=new Wr([new me(0,.5),new me(-.5,-.5),new me(.5,-.5)]),t=12){super(),this.type="ShapeGeometry",this.parameters={shapes:e,curveSegments:t};let n=[],r=[],s=[],a=[],o=0,c=0;if(Array.isArray(e)===!1)h(e);else for(let l=0;l<e.length;l++)h(e[l]),this.addGroup(o,c,l),o+=c,c=0;function h(l){let u=r.length/3,d=l.extractPoints(t),p=d.shape,f=d.holes;xi.isClockWise(p)===!1&&(p=p.reverse());for(let m=0,v=f.length;m<v;m++){let x=f[m];xi.isClockWise(x)===!0&&(f[m]=x.reverse())}let g=xi.triangulateShape(p,f);for(let m=0,v=f.length;m<v;m++){let x=f[m];p=p.concat(x)}for(let m=0,v=p.length;m<v;m++){let x=p[m];r.push(x.x,x.y,0),s.push(0,0,1),a.push(x.x,x.y)}for(let m=0,v=g.length;m<v;m++){let x=g[m],_=x[0]+u,b=x[1]+u,w=x[2]+u;n.push(_,b,w),c+=3}}this.setIndex(n),this.setAttribute("position",new We(r,3)),this.setAttribute("normal",new We(s,3)),this.setAttribute("uv",new We(a,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}toJSON(){let e=super.toJSON();return(function(t,n){if(n.shapes=[],Array.isArray(t))for(let r=0,s=t.length;r<s;r++){let a=t[r];n.shapes.push(a.uuid)}else n.shapes.push(t.uuid);return n})(this.parameters.shapes,e)}static fromJSON(e,t){let n=[];for(let r=0,s=e.shapes.length;r<s;r++){let a=t[e.shapes[r]];n.push(a)}return new i(n,e.curveSegments)}},Sr=class i extends ht{constructor(e=1,t=32,n=16,r=0,s=2*Math.PI,a=0,o=Math.PI){super(),this.type="SphereGeometry",this.parameters={radius:e,widthSegments:t,heightSegments:n,phiStart:r,phiLength:s,thetaStart:a,thetaLength:o},t=Math.max(3,Math.floor(t)),n=Math.max(2,Math.floor(n));let c=Math.min(a+o,Math.PI),h=0,l=[],u=new R,d=new R,p=[],f=[],g=[],m=[];for(let v=0;v<=n;v++){let x=[],_=v/n,b=0;v===0&&a===0?b=.5/t:v===n&&c===Math.PI&&(b=-.5/t);for(let w=0;w<=t;w++){let P=w/t;u.x=-e*Math.cos(r+P*s)*Math.sin(a+_*o),u.y=e*Math.cos(a+_*o),u.z=e*Math.sin(r+P*s)*Math.sin(a+_*o),f.push(u.x,u.y,u.z),d.copy(u).normalize(),g.push(d.x,d.y,d.z),m.push(P+b,1-_),x.push(h++)}l.push(x)}for(let v=0;v<n;v++)for(let x=0;x<t;x++){let _=l[v][x+1],b=l[v][x],w=l[v+1][x],P=l[v+1][x+1];(v!==0||a>0)&&p.push(_,b,P),(v!==n-1||c<Math.PI)&&p.push(b,w,P)}this.setIndex(p),this.setAttribute("position",new We(f,3)),this.setAttribute("normal",new We(g,3)),this.setAttribute("uv",new We(m,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radius,e.widthSegments,e.heightSegments,e.phiStart,e.phiLength,e.thetaStart,e.thetaLength)}},_l=class i extends Mr{constructor(e=1,t=0){super([1,1,1,-1,-1,1,-1,1,-1,1,-1,-1],[2,1,0,0,3,2,1,3,0,2,3,1],e,t),this.type="TetrahedronGeometry",this.parameters={radius:e,detail:t}}static fromJSON(e){return new i(e.radius,e.detail)}},qi=class i extends ht{constructor(e=1,t=.4,n=12,r=48,s=2*Math.PI){super(),this.type="TorusGeometry",this.parameters={radius:e,tube:t,radialSegments:n,tubularSegments:r,arc:s},n=Math.floor(n),r=Math.floor(r);let a=[],o=[],c=[],h=[],l=new R,u=new R,d=new R;for(let p=0;p<=n;p++)for(let f=0;f<=r;f++){let g=f/r*s,m=p/n*Math.PI*2;u.x=(e+t*Math.cos(m))*Math.cos(g),u.y=(e+t*Math.cos(m))*Math.sin(g),u.z=t*Math.sin(m),o.push(u.x,u.y,u.z),l.x=e*Math.cos(g),l.y=e*Math.sin(g),d.subVectors(u,l).normalize(),c.push(d.x,d.y,d.z),h.push(f/r),h.push(p/n)}for(let p=1;p<=n;p++)for(let f=1;f<=r;f++){let g=(r+1)*p+f-1,m=(r+1)*(p-1)+f-1,v=(r+1)*(p-1)+f,x=(r+1)*p+f;a.push(g,m,x),a.push(m,v,x)}this.setIndex(a),this.setAttribute("position",new We(o,3)),this.setAttribute("normal",new We(c,3)),this.setAttribute("uv",new We(h,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radius,e.tube,e.radialSegments,e.tubularSegments,e.arc)}},yl=class i extends ht{constructor(e=1,t=.4,n=64,r=8,s=2,a=3){super(),this.type="TorusKnotGeometry",this.parameters={radius:e,tube:t,tubularSegments:n,radialSegments:r,p:s,q:a},n=Math.floor(n),r=Math.floor(r);let o=[],c=[],h=[],l=[],u=new R,d=new R,p=new R,f=new R,g=new R,m=new R,v=new R;for(let _=0;_<=n;++_){let b=_/n*s*Math.PI*2;x(b,s,a,e,p),x(b+.01,s,a,e,f),m.subVectors(f,p),v.addVectors(f,p),g.crossVectors(m,v),v.crossVectors(g,m),g.normalize(),v.normalize();for(let w=0;w<=r;++w){let P=w/r*Math.PI*2,F=-t*Math.cos(P),N=t*Math.sin(P);u.x=p.x+(F*v.x+N*g.x),u.y=p.y+(F*v.y+N*g.y),u.z=p.z+(F*v.z+N*g.z),c.push(u.x,u.y,u.z),d.subVectors(u,p).normalize(),h.push(d.x,d.y,d.z),l.push(_/n),l.push(w/r)}}for(let _=1;_<=n;_++)for(let b=1;b<=r;b++){let w=(r+1)*(_-1)+(b-1),P=(r+1)*_+(b-1),F=(r+1)*_+b,N=(r+1)*(_-1)+b;o.push(w,P,N),o.push(P,F,N)}function x(_,b,w,P,F){let N=Math.cos(_),L=Math.sin(_),W=w/b*_,Z=Math.cos(W);F.x=P*(2+Z)*.5*N,F.y=P*(2+Z)*L*.5,F.z=P*Math.sin(W)*.5}this.setIndex(o),this.setAttribute("position",new We(c,3)),this.setAttribute("normal",new We(h,3)),this.setAttribute("uv",new We(l,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radius,e.tube,e.tubularSegments,e.radialSegments,e.p,e.q)}},Tr=class i extends ht{constructor(e=new Ba(new R(-1,-1,0),new R(-1,1,0),new R(1,1,0)),t=64,n=1,r=8,s=!1){super(),this.type="TubeGeometry",this.parameters={path:e,tubularSegments:t,radius:n,radialSegments:r,closed:s};let a=e.computeFrenetFrames(t,s);this.tangents=a.tangents,this.normals=a.normals,this.binormals=a.binormals;let o=new R,c=new R,h=new me,l=new R,u=[],d=[],p=[],f=[];function g(m){l=e.getPointAt(m/t,l);let v=a.normals[m],x=a.binormals[m];for(let _=0;_<=r;_++){let b=_/r*Math.PI*2,w=Math.sin(b),P=-Math.cos(b);c.x=P*v.x+w*x.x,c.y=P*v.y+w*x.y,c.z=P*v.z+w*x.z,c.normalize(),d.push(c.x,c.y,c.z),o.x=l.x+n*c.x,o.y=l.y+n*c.y,o.z=l.z+n*c.z,u.push(o.x,o.y,o.z)}}(function(){for(let m=0;m<t;m++)g(m);g(s===!1?t:0),(function(){for(let m=0;m<=t;m++)for(let v=0;v<=r;v++)h.x=m/t,h.y=v/r,p.push(h.x,h.y)})(),(function(){for(let m=1;m<=t;m++)for(let v=1;v<=r;v++){let x=(r+1)*(m-1)+(v-1),_=(r+1)*m+(v-1),b=(r+1)*m+v,w=(r+1)*(m-1)+v;f.push(x,_,w),f.push(_,b,w)}})()})(),this.setIndex(f),this.setAttribute("position",new We(u,3)),this.setAttribute("normal",new We(d,3)),this.setAttribute("uv",new We(p,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}toJSON(){let e=super.toJSON();return e.path=this.parameters.path.toJSON(),e}static fromJSON(e){return new i(new pl[e.path.type]().fromJSON(e.path),e.tubularSegments,e.radius,e.radialSegments,e.closed)}},Ml=class extends ht{constructor(e=null){if(super(),this.type="WireframeGeometry",this.parameters={geometry:e},e!==null){let t=[],n=new Set,r=new R,s=new R;if(e.index!==null){let a=e.attributes.position,o=e.index,c=e.groups;c.length===0&&(c=[{start:0,count:o.count,materialIndex:0}]);for(let h=0,l=c.length;h<l;++h){let u=c[h],d=u.start;for(let p=d,f=d+u.count;p<f;p+=3)for(let g=0;g<3;g++){let m=o.getX(p+g),v=o.getX(p+(g+1)%3);r.fromBufferAttribute(a,m),s.fromBufferAttribute(a,v),rp(r,s,n)===!0&&(t.push(r.x,r.y,r.z),t.push(s.x,s.y,s.z))}}}else{let a=e.attributes.position;for(let o=0,c=a.count/3;o<c;o++)for(let h=0;h<3;h++){let l=3*o+h,u=3*o+(h+1)%3;r.fromBufferAttribute(a,l),s.fromBufferAttribute(a,u),rp(r,s,n)===!0&&(t.push(r.x,r.y,r.z),t.push(s.x,s.y,s.z))}}this.setAttribute("position",new We(t,3))}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}};function rp(i,e,t){let n=`${i.x},${i.y},${i.z}-${e.x},${e.y},${e.z}`,r=`${e.x},${e.y},${e.z}-${i.x},${i.y},${i.z}`;return t.has(n)!==!0&&t.has(r)!==!0&&(t.add(n),t.add(r),!0)}var O_=Object.freeze({__proto__:null,BoxGeometry:Wi,CapsuleGeometry:al,CircleGeometry:yr,ConeGeometry:ol,CylinderGeometry:zn,DodecahedronGeometry:ll,EdgesGeometry:cl,ExtrudeGeometry:ml,IcosahedronGeometry:gl,LatheGeometry:wn,OctahedronGeometry:vl,PlaneGeometry:Lt,PolyhedronGeometry:Mr,RingGeometry:xl,ShapeGeometry:Gs,SphereGeometry:Sr,TetrahedronGeometry:_l,TorusGeometry:qi,TorusKnotGeometry:yl,TubeGeometry:Tr,WireframeGeometry:Ml});var An=class extends Vi{constructor(e){super(),this.isMeshStandardMaterial=!0,this.type="MeshStandardMaterial",this.defines={STANDARD:""},this.color=new Ge(16777215),this.roughness=1,this.metalness=0,this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.emissive=new Ge(0),this.emissiveIntensity=1,this.emissiveMap=null,this.bumpMap=null,this.bumpScale=1,this.normalMap=null,this.normalMapType=0,this.normalScale=new me(1,1),this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.roughnessMap=null,this.metalnessMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new nn,this.envMapIntensity=1,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.flatShading=!1,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.defines={STANDARD:""},this.color.copy(e.color),this.roughness=e.roughness,this.metalness=e.metalness,this.map=e.map,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.emissive.copy(e.emissive),this.emissiveMap=e.emissiveMap,this.emissiveIntensity=e.emissiveIntensity,this.bumpMap=e.bumpMap,this.bumpScale=e.bumpScale,this.normalMap=e.normalMap,this.normalMapType=e.normalMapType,this.normalScale.copy(e.normalScale),this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.roughnessMap=e.roughnessMap,this.metalnessMap=e.metalnessMap,this.alphaMap=e.alphaMap,this.envMap=e.envMap,this.envMapRotation.copy(e.envMapRotation),this.envMapIntensity=e.envMapIntensity,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.flatShading=e.flatShading,this.fog=e.fog,this}};var bl=class extends Vi{constructor(e){super(),this.isMeshDepthMaterial=!0,this.type="MeshDepthMaterial",this.depthPacking=3200,this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.wireframe=!1,this.wireframeLinewidth=1,this.setValues(e)}copy(e){return super.copy(e),this.depthPacking=e.depthPacking,this.map=e.map,this.alphaMap=e.alphaMap,this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this}},Sl=class extends Vi{constructor(e){super(),this.isMeshDistanceMaterial=!0,this.type="MeshDistanceMaterial",this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.setValues(e)}copy(e){return super.copy(e),this.map=e.map,this.alphaMap=e.alphaMap,this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this}};function qo(i,e){return i&&i.constructor!==e?typeof e.BYTES_PER_ELEMENT=="number"?new e(i):Array.prototype.slice.call(i):i}function rg(i){return ArrayBuffer.isView(i)&&!(i instanceof DataView)}var jr=class{constructor(e,t,n,r){this.parameterPositions=e,this._cachedIndex=0,this.resultBuffer=r!==void 0?r:new t.constructor(n),this.sampleValues=t,this.valueSize=n,this.settings=null,this.DefaultSettings_={}}evaluate(e){let t=this.parameterPositions,n=this._cachedIndex,r=t[n],s=t[n-1];n:{e:{let a;t:{i:if(!(e<r)){for(let o=n+2;;){if(r===void 0){if(e<s)break i;return n=t.length,this._cachedIndex=n,this.copySampleValue_(n-1)}if(n===o)break;if(s=r,r=t[++n],e<r)break e}a=t.length;break t}if(!(e>=s)){let o=t[1];e<o&&(n=2,s=o);for(let c=n-2;;){if(s===void 0)return this._cachedIndex=0,this.copySampleValue_(0);if(n===c)break;if(r=s,s=t[--n-1],e>=s)break e}a=n,n=0;break t}break n}for(;n<a;){let o=n+a>>>1;e<t[o]?a=o:n=o+1}if(r=t[n],s=t[n-1],s===void 0)return this._cachedIndex=0,this.copySampleValue_(0);if(r===void 0)return n=t.length,this._cachedIndex=n,this.copySampleValue_(n-1)}this._cachedIndex=n,this.intervalChanged_(n,s,r)}return this.interpolate_(n,s,e,r)}getSettings_(){return this.settings||this.DefaultSettings_}copySampleValue_(e){let t=this.resultBuffer,n=this.sampleValues,r=this.valueSize,s=e*r;for(let a=0;a!==r;++a)t[a]=n[s+a];return t}interpolate_(){throw new Error("call to abstract method")}intervalChanged_(){}},Tl=class extends jr{constructor(e,t,n,r){super(e,t,n,r),this._weightPrev=-0,this._offsetPrev=-0,this._weightNext=-0,this._offsetNext=-0,this.DefaultSettings_={endingStart:uh,endingEnd:uh}}intervalChanged_(e,t,n){let r=this.parameterPositions,s=e-2,a=e+1,o=r[s],c=r[a];if(o===void 0)switch(this.getSettings_().endingStart){case dh:s=e,o=2*t-n;break;case ph:s=r.length-2,o=t+r[s]-r[s+1];break;default:s=e,o=n}if(c===void 0)switch(this.getSettings_().endingEnd){case dh:a=e,c=2*n-t;break;case ph:a=1,c=n+r[1]-r[0];break;default:a=e-1,c=t}let h=.5*(n-t),l=this.valueSize;this._weightPrev=h/(t-o),this._weightNext=h/(c-n),this._offsetPrev=s*l,this._offsetNext=a*l}interpolate_(e,t,n,r){let s=this.resultBuffer,a=this.sampleValues,o=this.valueSize,c=e*o,h=c-o,l=this._offsetPrev,u=this._offsetNext,d=this._weightPrev,p=this._weightNext,f=(n-t)/(r-t),g=f*f,m=g*f,v=-d*m+2*d*g-d*f,x=(1+d)*m+(-1.5-2*d)*g+(-.5+d)*f+1,_=(-1-p)*m+(1.5+p)*g+.5*f,b=p*m-p*g;for(let w=0;w!==o;++w)s[w]=v*a[l+w]+x*a[h+w]+_*a[c+w]+b*a[u+w];return s}},El=class extends jr{constructor(e,t,n,r){super(e,t,n,r)}interpolate_(e,t,n,r){let s=this.resultBuffer,a=this.sampleValues,o=this.valueSize,c=e*o,h=c-o,l=(n-t)/(r-t),u=1-l;for(let d=0;d!==o;++d)s[d]=a[h+d]*u+a[c+d]*l;return s}},wl=class extends jr{constructor(e,t,n,r){super(e,t,n,r)}interpolate_(e){return this.copySampleValue_(e-1)}},On=class{constructor(e,t,n,r){if(e===void 0)throw new Error("THREE.KeyframeTrack: track name is undefined");if(t===void 0||t.length===0)throw new Error("THREE.KeyframeTrack: no keyframes in track named "+e);this.name=e,this.times=qo(t,this.TimeBufferType),this.values=qo(n,this.ValueBufferType),this.setInterpolation(r||this.DefaultInterpolation)}static toJSON(e){let t=e.constructor,n;if(t.toJSON!==this.toJSON)n=t.toJSON(e);else{n={name:e.name,times:qo(e.times,Array),values:qo(e.values,Array)};let r=e.getInterpolation();r!==e.DefaultInterpolation&&(n.interpolation=r)}return n.type=e.ValueTypeName,n}InterpolantFactoryMethodDiscrete(e){return new wl(this.times,this.values,this.getValueSize(),e)}InterpolantFactoryMethodLinear(e){return new El(this.times,this.values,this.getValueSize(),e)}InterpolantFactoryMethodSmooth(e){return new Tl(this.times,this.values,this.getValueSize(),e)}setInterpolation(e){let t;switch(e){case Ea:t=this.InterpolantFactoryMethodDiscrete;break;case Ko:t=this.InterpolantFactoryMethodLinear;break;case Yo:t=this.InterpolantFactoryMethodSmooth}if(t===void 0){let n="unsupported interpolation for "+this.ValueTypeName+" keyframe track named "+this.name;if(this.createInterpolant===void 0){if(e===this.DefaultInterpolation)throw new Error(n);this.setInterpolation(this.DefaultInterpolation)}return console.warn("THREE.KeyframeTrack:",n),this}return this.createInterpolant=t,this}getInterpolation(){switch(this.createInterpolant){case this.InterpolantFactoryMethodDiscrete:return Ea;case this.InterpolantFactoryMethodLinear:return Ko;case this.InterpolantFactoryMethodSmooth:return Yo}}getValueSize(){return this.values.length/this.times.length}shift(e){if(e!==0){let t=this.times;for(let n=0,r=t.length;n!==r;++n)t[n]+=e}return this}scale(e){if(e!==1){let t=this.times;for(let n=0,r=t.length;n!==r;++n)t[n]*=e}return this}trim(e,t){let n=this.times,r=n.length,s=0,a=r-1;for(;s!==r&&n[s]<e;)++s;for(;a!==-1&&n[a]>t;)--a;if(++a,s!==0||a!==r){s>=a&&(a=Math.max(a,1),s=a-1);let o=this.getValueSize();this.times=n.slice(s,a),this.values=this.values.slice(s*o,a*o)}return this}validate(){let e=!0,t=this.getValueSize();t-Math.floor(t)!==0&&(console.error("THREE.KeyframeTrack: Invalid value size in track.",this),e=!1);let n=this.times,r=this.values,s=n.length;s===0&&(console.error("THREE.KeyframeTrack: Track is empty.",this),e=!1);let a=null;for(let o=0;o!==s;o++){let c=n[o];if(typeof c=="number"&&isNaN(c)){console.error("THREE.KeyframeTrack: Time is not a valid number.",this,o,c),e=!1;break}if(a!==null&&a>c){console.error("THREE.KeyframeTrack: Out of order keys.",this,o,c,a),e=!1;break}a=c}if(r!==void 0&&rg(r))for(let o=0,c=r.length;o!==c;++o){let h=r[o];if(isNaN(h)){console.error("THREE.KeyframeTrack: Value is not a valid number.",this,o,h),e=!1;break}}return e}optimize(){let e=this.times.slice(),t=this.values.slice(),n=this.getValueSize(),r=this.getInterpolation()===Yo,s=e.length-1,a=1;for(let o=1;o<s;++o){let c=!1,h=e[o];if(h!==e[o+1]&&(o!==1||h!==e[0]))if(r)c=!0;else{let l=o*n,u=l-n,d=l+n;for(let p=0;p!==n;++p){let f=t[l+p];if(f!==t[u+p]||f!==t[d+p]){c=!0;break}}}if(c){if(o!==a){e[a]=e[o];let l=o*n,u=a*n;for(let d=0;d!==n;++d)t[u+d]=t[l+d]}++a}}if(s>0){e[a]=e[s];for(let o=s*n,c=a*n,h=0;h!==n;++h)t[c+h]=t[o+h];++a}return a!==e.length?(this.times=e.slice(0,a),this.values=t.slice(0,a*n)):(this.times=e,this.values=t),this}clone(){let e=this.times.slice(),t=this.values.slice(),n=new this.constructor(this.name,e,t);return n.createInterpolant=this.createInterpolant,n}};On.prototype.ValueTypeName="",On.prototype.TimeBufferType=Float32Array,On.prototype.ValueBufferType=Float32Array,On.prototype.DefaultInterpolation=Ko;var fr=class extends On{constructor(e,t,n){super(e,t,n)}};fr.prototype.ValueTypeName="bool",fr.prototype.ValueBufferType=Array,fr.prototype.DefaultInterpolation=Ea,fr.prototype.InterpolantFactoryMethodLinear=void 0,fr.prototype.InterpolantFactoryMethodSmooth=void 0;var Al=class extends On{constructor(e,t,n,r){super(e,t,n,r)}};Al.prototype.ValueTypeName="color";var Rl=class extends On{constructor(e,t,n,r){super(e,t,n,r)}};Rl.prototype.ValueTypeName="number";var Cl=class extends jr{constructor(e,t,n,r){super(e,t,n,r)}interpolate_(e,t,n,r){let s=this.resultBuffer,a=this.sampleValues,o=this.valueSize,c=(n-t)/(r-t),h=e*o;for(let l=h+o;h!==l;h+=4)It.slerpFlat(s,0,a,h-o,a,h,c);return s}},Va=class extends On{constructor(e,t,n,r){super(e,t,n,r)}InterpolantFactoryMethodLinear(e){return new Cl(this.times,this.values,this.getValueSize(),e)}};Va.prototype.ValueTypeName="quaternion",Va.prototype.InterpolantFactoryMethodSmooth=void 0;var mr=class extends On{constructor(e,t,n){super(e,t,n)}};mr.prototype.ValueTypeName="string",mr.prototype.ValueBufferType=Array,mr.prototype.DefaultInterpolation=Ea,mr.prototype.InterpolantFactoryMethodLinear=void 0,mr.prototype.InterpolantFactoryMethodSmooth=void 0;var Pl=class extends On{constructor(e,t,n,r){super(e,t,n,r)}};Pl.prototype.ValueTypeName="vector";var Jo={enabled:!1,files:{},add:function(i,e){this.enabled!==!1&&(this.files[i]=e)},get:function(i){if(this.enabled!==!1)return this.files[i]},remove:function(i){delete this.files[i]},clear:function(){this.files={}}},Il=class{constructor(e,t,n){let r=this,s,a=!1,o=0,c=0,h=[];this.onStart=void 0,this.onLoad=e,this.onProgress=t,this.onError=n,this.abortController=new AbortController,this.itemStart=function(l){c++,a===!1&&r.onStart!==void 0&&r.onStart(l,o,c),a=!0},this.itemEnd=function(l){o++,r.onProgress!==void 0&&r.onProgress(l,o,c),o===c&&(a=!1,r.onLoad!==void 0&&r.onLoad())},this.itemError=function(l){r.onError!==void 0&&r.onError(l)},this.resolveURL=function(l){return s?s(l):l},this.setURLModifier=function(l){return s=l,this},this.addHandler=function(l,u){return h.push(l,u),this},this.removeHandler=function(l){let u=h.indexOf(l);return u!==-1&&h.splice(u,2),this},this.getHandler=function(l){for(let u=0,d=h.length;u<d;u+=2){let p=h[u],f=h[u+1];if(p.global&&(p.lastIndex=0),p.test(l))return f}return null},this.abort=function(){return this.abortController.abort(),this.abortController=new AbortController,this}}},cf=new Il,Vs=class{constructor(e){this.manager=e!==void 0?e:cf,this.crossOrigin="anonymous",this.withCredentials=!1,this.path="",this.resourcePath="",this.requestHeader={}}load(){}loadAsync(e,t){let n=this;return new Promise(function(r,s){n.load(e,r,t,s)})}parse(){}setCrossOrigin(e){return this.crossOrigin=e,this}setWithCredentials(e){return this.withCredentials=e,this}setPath(e){return this.path=e,this}setResourcePath(e){return this.resourcePath=e,this}setRequestHeader(e){return this.requestHeader=e,this}abort(){return this}};Vs.DEFAULT_MATERIAL_NAME="__DEFAULT";var As=new WeakMap,Ll=class extends Vs{constructor(e){super(e)}load(e,t,n,r){this.path!==void 0&&(e=this.path+e),e=this.manager.resolveURL(e);let s=this,a=Jo.get(`image:${e}`);if(a!==void 0){if(a.complete===!0)s.manager.itemStart(e),setTimeout(function(){t&&t(a),s.manager.itemEnd(e)},0);else{let u=As.get(a);u===void 0&&(u=[],As.set(a,u)),u.push({onLoad:t,onError:r})}return a}let o=Ds("img");function c(){l(),t&&t(this);let u=As.get(this)||[];for(let d=0;d<u.length;d++){let p=u[d];p.onLoad&&p.onLoad(this)}As.delete(this),s.manager.itemEnd(e)}function h(u){l(),r&&r(u),Jo.remove(`image:${e}`);let d=As.get(this)||[];for(let p=0;p<d.length;p++){let f=d[p];f.onError&&f.onError(u)}As.delete(this),s.manager.itemError(e),s.manager.itemEnd(e)}function l(){o.removeEventListener("load",c,!1),o.removeEventListener("error",h,!1)}return o.addEventListener("load",c,!1),o.addEventListener("error",h,!1),e.slice(0,5)!=="data:"&&this.crossOrigin!==void 0&&(o.crossOrigin=this.crossOrigin),Jo.add(`image:${e}`,o),s.manager.itemStart(e),o.src=e,o}};var Wa=class extends Vs{constructor(e){super(e)}load(e,t,n,r){let s=new un,a=new Ll(this.manager);return a.setCrossOrigin(this.crossOrigin),a.setPath(this.path),a.load(e,function(o){s.image=o,s.needsUpdate=!0,t!==void 0&&t(s)},n,r),s}},Xa=class extends on{constructor(e,t=1){super(),this.isLight=!0,this.type="Light",this.color=new Ge(e),this.intensity=t}dispose(){}copy(e,t){return super.copy(e,t),this.color.copy(e.color),this.intensity=e.intensity,this}toJSON(e){let t=super.toJSON(e);return t.object.color=this.color.getHex(),t.object.intensity=this.intensity,this.groundColor!==void 0&&(t.object.groundColor=this.groundColor.getHex()),this.distance!==void 0&&(t.object.distance=this.distance),this.angle!==void 0&&(t.object.angle=this.angle),this.decay!==void 0&&(t.object.decay=this.decay),this.penumbra!==void 0&&(t.object.penumbra=this.penumbra),this.shadow!==void 0&&(t.object.shadow=this.shadow.toJSON()),this.target!==void 0&&(t.object.target=this.target.uuid),t}},ja=class extends Xa{constructor(e,t,n){super(e,n),this.isHemisphereLight=!0,this.type="HemisphereLight",this.position.copy(on.DEFAULT_UP),this.updateMatrix(),this.groundColor=new Ge(t)}copy(e,t){return super.copy(e,t),this.groundColor.copy(e.groundColor),this}},ch=new Ye,sp=new R,ap=new R,Mh=class{constructor(e){this.camera=e,this.intensity=1,this.bias=0,this.normalBias=0,this.radius=1,this.blurSamples=8,this.mapSize=new me(512,512),this.mapType=Ei,this.map=null,this.mapPass=null,this.matrix=new Ye,this.autoUpdate=!0,this.needsUpdate=!1,this._frustum=new _r,this._frameExtents=new me(1,1),this._viewportCount=1,this._viewports=[new Mt(0,0,1,1)]}getViewportCount(){return this._viewportCount}getFrustum(){return this._frustum}updateMatrices(e){let t=this.camera,n=this.matrix;sp.setFromMatrixPosition(e.matrixWorld),t.position.copy(sp),ap.setFromMatrixPosition(e.target.matrixWorld),t.lookAt(ap),t.updateMatrixWorld(),ch.multiplyMatrices(t.projectionMatrix,t.matrixWorldInverse),this._frustum.setFromProjectionMatrix(ch,t.coordinateSystem,t.reversedDepth),t.reversedDepth?n.set(.5,0,0,.5,0,.5,0,.5,0,0,1,0,0,0,0,1):n.set(.5,0,0,.5,0,.5,0,.5,0,0,.5,.5,0,0,0,1),n.multiply(ch)}getViewport(e){return this._viewports[e]}getFrameExtents(){return this._frameExtents}dispose(){this.map&&this.map.dispose(),this.mapPass&&this.mapPass.dispose()}copy(e){return this.camera=e.camera.clone(),this.intensity=e.intensity,this.bias=e.bias,this.radius=e.radius,this.autoUpdate=e.autoUpdate,this.needsUpdate=e.needsUpdate,this.normalBias=e.normalBias,this.blurSamples=e.blurSamples,this.mapSize.copy(e.mapSize),this}clone(){return new this.constructor().copy(this)}toJSON(){let e={};return this.intensity!==1&&(e.intensity=this.intensity),this.bias!==0&&(e.bias=this.bias),this.normalBias!==0&&(e.normalBias=this.normalBias),this.radius!==1&&(e.radius=this.radius),this.mapSize.x===512&&this.mapSize.y===512||(e.mapSize=this.mapSize.toArray()),e.camera=this.camera.toJSON(!1).object,delete e.camera.matrix,e}};var z_=new Ye,k_=new R,H_=new R;var bi=class extends Bs{constructor(e=-1,t=1,n=1,r=-1,s=.1,a=2e3){super(),this.isOrthographicCamera=!0,this.type="OrthographicCamera",this.zoom=1,this.view=null,this.left=e,this.right=t,this.top=n,this.bottom=r,this.near=s,this.far=a,this.updateProjectionMatrix()}copy(e,t){return super.copy(e,t),this.left=e.left,this.right=e.right,this.top=e.top,this.bottom=e.bottom,this.near=e.near,this.far=e.far,this.zoom=e.zoom,this.view=e.view===null?null:Object.assign({},e.view),this}setViewOffset(e,t,n,r,s,a){this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=e,this.view.fullHeight=t,this.view.offsetX=n,this.view.offsetY=r,this.view.width=s,this.view.height=a,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){let e=(this.right-this.left)/(2*this.zoom),t=(this.top-this.bottom)/(2*this.zoom),n=(this.right+this.left)/2,r=(this.top+this.bottom)/2,s=n-e,a=n+e,o=r+t,c=r-t;if(this.view!==null&&this.view.enabled){let h=(this.right-this.left)/this.view.fullWidth/this.zoom,l=(this.top-this.bottom)/this.view.fullHeight/this.zoom;s+=h*this.view.offsetX,a=s+h*this.view.width,o-=l*this.view.offsetY,c=o-l*this.view.height}this.projectionMatrix.makeOrthographic(s,a,o,c,this.near,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(e){let t=super.toJSON(e);return t.object.zoom=this.zoom,t.object.left=this.left,t.object.right=this.right,t.object.top=this.top,t.object.bottom=this.bottom,t.object.near=this.near,t.object.far=this.far,this.view!==null&&(t.object.view=Object.assign({},this.view)),t}},bh=class extends Mh{constructor(){super(new bi(-5,5,5,-5,.5,500)),this.isDirectionalLightShadow=!0}},Ws=class extends Xa{constructor(e,t){super(e,t),this.isDirectionalLight=!0,this.type="DirectionalLight",this.position.copy(on.DEFAULT_UP),this.updateMatrix(),this.target=new on,this.shadow=new bh}dispose(){this.shadow.dispose()}copy(e){return super.copy(e),this.target=e.target.clone(),this.shadow=e.shadow.clone(),this}};var G_=new Ye,V_=new Ye,W_=new Ye;var Dl=class extends an{constructor(e=[]){super(),this.isArrayCamera=!0,this.isMultiViewCamera=!1,this.cameras=e}};var X_=new R,j_=new It,q_=new R,Y_=new R,J_=new R;var Z_=new R,K_=new It,$_=new R,Q_=new R;var mu="\\[\\]\\.:\\/",sg=new RegExp("["+mu+"]","g"),hh="[^"+mu+"]",ag="[^"+mu.replace("\\.","")+"]",og=new RegExp("^"+/((?:WC+[\/:])*)/.source.replace("WC",hh)+/(WCOD+)?/.source.replace("WCOD",ag)+/(?:\.(WC+)(?:\[(.+)\])?)?/.source.replace("WC",hh)+/\.(WC+)(?:\[(.+)\])?/.source.replace("WC",hh)+"$"),lg=["material","materials","bones","map"],Tt=class i{constructor(e,t,n){this.path=t,this.parsedPath=n||i.parseTrackName(t),this.node=i.findNode(e,this.parsedPath.nodeName),this.rootNode=e,this.getValue=this._getValue_unbound,this.setValue=this._setValue_unbound}static create(e,t,n){return e&&e.isAnimationObjectGroup?new i.Composite(e,t,n):new i(e,t,n)}static sanitizeNodeName(e){return e.replace(/\s/g,"_").replace(sg,"")}static parseTrackName(e){let t=og.exec(e);if(t===null)throw new Error("PropertyBinding: Cannot parse trackName: "+e);let n={nodeName:t[2],objectName:t[3],objectIndex:t[4],propertyName:t[5],propertyIndex:t[6]},r=n.nodeName&&n.nodeName.lastIndexOf(".");if(r!==void 0&&r!==-1){let s=n.nodeName.substring(r+1);lg.indexOf(s)!==-1&&(n.nodeName=n.nodeName.substring(0,r),n.objectName=s)}if(n.propertyName===null||n.propertyName.length===0)throw new Error("PropertyBinding: can not parse propertyName from trackName: "+e);return n}static findNode(e,t){if(t===void 0||t===""||t==="."||t===-1||t===e.name||t===e.uuid)return e;if(e.skeleton){let n=e.skeleton.getBoneByName(t);if(n!==void 0)return n}if(e.children){let n=function(s){for(let a=0;a<s.length;a++){let o=s[a];if(o.name===t||o.uuid===t)return o;let c=n(o.children);if(c)return c}return null},r=n(e.children);if(r)return r}return null}_getValue_unavailable(){}_setValue_unavailable(){}_getValue_direct(e,t){e[t]=this.targetObject[this.propertyName]}_getValue_array(e,t){let n=this.resolvedProperty;for(let r=0,s=n.length;r!==s;++r)e[t++]=n[r]}_getValue_arrayElement(e,t){e[t]=this.resolvedProperty[this.propertyIndex]}_getValue_toArray(e,t){this.resolvedProperty.toArray(e,t)}_setValue_direct(e,t){this.targetObject[this.propertyName]=e[t]}_setValue_direct_setNeedsUpdate(e,t){this.targetObject[this.propertyName]=e[t],this.targetObject.needsUpdate=!0}_setValue_direct_setMatrixWorldNeedsUpdate(e,t){this.targetObject[this.propertyName]=e[t],this.targetObject.matrixWorldNeedsUpdate=!0}_setValue_array(e,t){let n=this.resolvedProperty;for(let r=0,s=n.length;r!==s;++r)n[r]=e[t++]}_setValue_array_setNeedsUpdate(e,t){let n=this.resolvedProperty;for(let r=0,s=n.length;r!==s;++r)n[r]=e[t++];this.targetObject.needsUpdate=!0}_setValue_array_setMatrixWorldNeedsUpdate(e,t){let n=this.resolvedProperty;for(let r=0,s=n.length;r!==s;++r)n[r]=e[t++];this.targetObject.matrixWorldNeedsUpdate=!0}_setValue_arrayElement(e,t){this.resolvedProperty[this.propertyIndex]=e[t]}_setValue_arrayElement_setNeedsUpdate(e,t){this.resolvedProperty[this.propertyIndex]=e[t],this.targetObject.needsUpdate=!0}_setValue_arrayElement_setMatrixWorldNeedsUpdate(e,t){this.resolvedProperty[this.propertyIndex]=e[t],this.targetObject.matrixWorldNeedsUpdate=!0}_setValue_fromArray(e,t){this.resolvedProperty.fromArray(e,t)}_setValue_fromArray_setNeedsUpdate(e,t){this.resolvedProperty.fromArray(e,t),this.targetObject.needsUpdate=!0}_setValue_fromArray_setMatrixWorldNeedsUpdate(e,t){this.resolvedProperty.fromArray(e,t),this.targetObject.matrixWorldNeedsUpdate=!0}_getValue_unbound(e,t){this.bind(),this.getValue(e,t)}_setValue_unbound(e,t){this.bind(),this.setValue(e,t)}bind(){let e=this.node,t=this.parsedPath,n=t.objectName,r=t.propertyName,s=t.propertyIndex;if(e||(e=i.findNode(this.rootNode,t.nodeName),this.node=e),this.getValue=this._getValue_unavailable,this.setValue=this._setValue_unavailable,!e)return void console.warn("THREE.PropertyBinding: No target node found for track: "+this.path+".");if(n){let h=t.objectIndex;switch(n){case"materials":if(!e.material)return void console.error("THREE.PropertyBinding: Can not bind to material as node does not have a material.",this);if(!e.material.materials)return void console.error("THREE.PropertyBinding: Can not bind to material.materials as node.material does not have a materials array.",this);e=e.material.materials;break;case"bones":if(!e.skeleton)return void console.error("THREE.PropertyBinding: Can not bind to bones as node does not have a skeleton.",this);e=e.skeleton.bones;for(let l=0;l<e.length;l++)if(e[l].name===h){h=l;break}break;case"map":if("map"in e){e=e.map;break}if(!e.material)return void console.error("THREE.PropertyBinding: Can not bind to material as node does not have a material.",this);if(!e.material.map)return void console.error("THREE.PropertyBinding: Can not bind to material.map as node.material does not have a map.",this);e=e.material.map;break;default:if(e[n]===void 0)return void console.error("THREE.PropertyBinding: Can not bind to objectName of node undefined.",this);e=e[n]}if(h!==void 0){if(e[h]===void 0)return void console.error("THREE.PropertyBinding: Trying to bind to objectIndex of objectName, but is undefined.",this,e);e=e[h]}}let a=e[r];if(a===void 0){let h=t.nodeName;return void console.error("THREE.PropertyBinding: Trying to update property for track: "+h+"."+r+" but it wasn't found.",e)}let o=this.Versioning.None;this.targetObject=e,e.isMaterial===!0?o=this.Versioning.NeedsUpdate:e.isObject3D===!0&&(o=this.Versioning.MatrixWorldNeedsUpdate);let c=this.BindingType.Direct;if(s!==void 0){if(r==="morphTargetInfluences"){if(!e.geometry)return void console.error("THREE.PropertyBinding: Can not bind to morphTargetInfluences because node does not have a geometry.",this);if(!e.geometry.morphAttributes)return void console.error("THREE.PropertyBinding: Can not bind to morphTargetInfluences because node does not have a geometry.morphAttributes.",this);e.morphTargetDictionary[s]!==void 0&&(s=e.morphTargetDictionary[s])}c=this.BindingType.ArrayElement,this.resolvedProperty=a,this.propertyIndex=s}else a.fromArray!==void 0&&a.toArray!==void 0?(c=this.BindingType.HasFromToArray,this.resolvedProperty=a):Array.isArray(a)?(c=this.BindingType.EntireArray,this.resolvedProperty=a):this.propertyName=r;this.getValue=this.GetterByBindingType[c],this.setValue=this.SetterByBindingTypeAndVersioning[c][o]}unbind(){this.node=null,this.getValue=this._getValue_unbound,this.setValue=this._setValue_unbound}};Tt.Composite=class{constructor(i,e,t){let n=t||Tt.parseTrackName(e);this._targetGroup=i,this._bindings=i.subscribe_(e,n)}getValue(i,e){this.bind();let t=this._targetGroup.nCachedObjects_,n=this._bindings[t];n!==void 0&&n.getValue(i,e)}setValue(i,e){let t=this._bindings;for(let n=this._targetGroup.nCachedObjects_,r=t.length;n!==r;++n)t[n].setValue(i,e)}bind(){let i=this._bindings;for(let e=this._targetGroup.nCachedObjects_,t=i.length;e!==t;++e)i[e].bind()}unbind(){let i=this._bindings;for(let e=this._targetGroup.nCachedObjects_,t=i.length;e!==t;++e)i[e].unbind()}},Tt.prototype.BindingType={Direct:0,EntireArray:1,ArrayElement:2,HasFromToArray:3},Tt.prototype.Versioning={None:0,NeedsUpdate:1,MatrixWorldNeedsUpdate:2},Tt.prototype.GetterByBindingType=[Tt.prototype._getValue_direct,Tt.prototype._getValue_array,Tt.prototype._getValue_arrayElement,Tt.prototype._getValue_toArray],Tt.prototype.SetterByBindingTypeAndVersioning=[[Tt.prototype._setValue_direct,Tt.prototype._setValue_direct_setNeedsUpdate,Tt.prototype._setValue_direct_setMatrixWorldNeedsUpdate],[Tt.prototype._setValue_array,Tt.prototype._setValue_array_setNeedsUpdate,Tt.prototype._setValue_array_setMatrixWorldNeedsUpdate],[Tt.prototype._setValue_arrayElement,Tt.prototype._setValue_arrayElement_setNeedsUpdate,Tt.prototype._setValue_arrayElement_setMatrixWorldNeedsUpdate],[Tt.prototype._setValue_fromArray,Tt.prototype._setValue_fromArray_setNeedsUpdate,Tt.prototype._setValue_fromArray_setMatrixWorldNeedsUpdate]];var ey=new Float32Array(1);var op=new Ye,qr=class{constructor(e,t,n=0,r=1/0){this.ray=new gr(e,t),this.near=n,this.far=r,this.camera=null,this.layers=new Fs,this.params={Mesh:{},Line:{threshold:1},LOD:{},Points:{threshold:1},Sprite:{}}}set(e,t){this.ray.set(e,t)}setFromCamera(e,t){t.isPerspectiveCamera?(this.ray.origin.setFromMatrixPosition(t.matrixWorld),this.ray.direction.set(e.x,e.y,.5).unproject(t).sub(this.ray.origin).normalize(),this.camera=t):t.isOrthographicCamera?(this.ray.origin.set(e.x,e.y,(t.near+t.far)/(t.near-t.far)).unproject(t),this.ray.direction.set(0,0,-1).transformDirection(t.matrixWorld),this.camera=t):console.error("THREE.Raycaster: Unsupported camera type: "+t.type)}setFromXRController(e){return op.identity().extractRotation(e.matrixWorld),this.ray.origin.setFromMatrixPosition(e.matrixWorld),this.ray.direction.set(0,0,-1).applyMatrix4(op),this}intersectObject(e,t=!0,n=[]){return Sh(e,this,n,t),n.sort(lp),n}intersectObjects(e,t=!0,n=[]){for(let r=0,s=e.length;r<s;r++)Sh(e[r],this,n,t);return n.sort(lp),n}};function lp(i,e){return i.distance-e.distance}function Sh(i,e,t,n){let r=!0;if(i.layers.test(e.layers)&&i.raycast(e,t)===!1&&(r=!1),r===!0&&n===!0){let s=i.children;for(let a=0,o=s.length;a<o;a++)Sh(s[a],e,t,!0)}}var ty=new me;var ny=new R,iy=new R,ry=new R,sy=new R,ay=new R,oy=new R,ly=new R;var cy=new R;var hy=new R,uy=new Ye,dy=new Ye;var py=new R,fy=new Ge,my=new Ge;var gy=new R,vy=new R,xy=new R;var _y=new R,yy=new Bs;var My=new Xn;var by=new R;function gu(i,e,t,n){let r=(function(s){switch(s){case Ei:case Ch:return{byteLength:1,components:1};case qs:case Ph:case Ys:return{byteLength:2,components:1};case jl:case ql:return{byteLength:2,components:4};case Zr:case Xl:case ri:return{byteLength:4,components:1};case Ih:case Lh:return{byteLength:4,components:3}}throw new Error(`Unknown texture type ${s}.`)})(n);switch(t){case 1021:return i*e;case Yl:case Jl:return i*e/r.components*r.byteLength;case 1030:case 1031:return i*e*2/r.components*r.byteLength;case 1022:return i*e*3/r.components*r.byteLength;case si:case 1033:return i*e*4/r.components*r.byteLength;case 33776:case 33777:return Math.floor((i+3)/4)*Math.floor((e+3)/4)*8;case 33778:case 33779:return Math.floor((i+3)/4)*Math.floor((e+3)/4)*16;case 35841:case 35843:return Math.max(i,16)*Math.max(e,8)/4;case 35840:case 35842:return Math.max(i,8)*Math.max(e,8)/2;case 36196:case 37492:return Math.floor((i+3)/4)*Math.floor((e+3)/4)*8;case 37496:case 37808:return Math.floor((i+3)/4)*Math.floor((e+3)/4)*16;case 37809:return Math.floor((i+4)/5)*Math.floor((e+3)/4)*16;case 37810:return Math.floor((i+4)/5)*Math.floor((e+4)/5)*16;case 37811:return Math.floor((i+5)/6)*Math.floor((e+4)/5)*16;case 37812:return Math.floor((i+5)/6)*Math.floor((e+5)/6)*16;case 37813:return Math.floor((i+7)/8)*Math.floor((e+4)/5)*16;case 37814:return Math.floor((i+7)/8)*Math.floor((e+5)/6)*16;case 37815:return Math.floor((i+7)/8)*Math.floor((e+7)/8)*16;case 37816:return Math.floor((i+9)/10)*Math.floor((e+4)/5)*16;case 37817:return Math.floor((i+9)/10)*Math.floor((e+5)/6)*16;case 37818:return Math.floor((i+9)/10)*Math.floor((e+7)/8)*16;case 37819:return Math.floor((i+9)/10)*Math.floor((e+9)/10)*16;case 37820:return Math.floor((i+11)/12)*Math.floor((e+9)/10)*16;case 37821:return Math.floor((i+11)/12)*Math.floor((e+11)/12)*16;case 36492:case 36494:case 36495:return Math.ceil(i/4)*Math.ceil(e/4)*16;case 36283:case 36284:return Math.ceil(i/4)*Math.ceil(e/4)*8;case 36285:case 36286:return Math.ceil(i/4)*Math.ceil(e/4)*16}throw new Error(`Unable to determine texture byte length for ${t} format.`)}typeof __THREE_DEVTOOLS__!="undefined"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("register",{detail:{revision:"180"}})),typeof window!="undefined"&&(window.__THREE__?console.warn("WARNING: Multiple instances of Three.js being imported."):window.__THREE__="180");/**
 * @license
 * Copyright 2010-2025 Three.js Authors
 * SPDX-License-Identifier: MIT
 */function Df(){let i=null,e=!1,t=null,n=null;function r(s,a){t(s,a),n=i.requestAnimationFrame(r)}return{start:function(){e!==!0&&t!==null&&(n=i.requestAnimationFrame(r),e=!0)},stop:function(){i.cancelAnimationFrame(n),e=!1},setAnimationLoop:function(s){t=s},setContext:function(s){i=s}}}function mg(i){let e=new WeakMap;return{get:function(t){return t.isInterleavedBufferAttribute&&(t=t.data),e.get(t)},remove:function(t){t.isInterleavedBufferAttribute&&(t=t.data);let n=e.get(t);n&&(i.deleteBuffer(n.buffer),e.delete(t))},update:function(t,n){if(t.isInterleavedBufferAttribute&&(t=t.data),t.isGLBufferAttribute){let s=e.get(t);return void((!s||s.version<t.version)&&e.set(t,{buffer:t.buffer,type:t.type,bytesPerElement:t.elementSize,version:t.version}))}let r=e.get(t);if(r===void 0)e.set(t,(function(s,a){let o=s.array,c=s.usage,h=o.byteLength,l=i.createBuffer(),u;if(i.bindBuffer(a,l),i.bufferData(a,o,c),s.onUploadCallback(),o instanceof Float32Array)u=i.FLOAT;else if(typeof Float16Array!="undefined"&&o instanceof Float16Array)u=i.HALF_FLOAT;else if(o instanceof Uint16Array)u=s.isFloat16BufferAttribute?i.HALF_FLOAT:i.UNSIGNED_SHORT;else if(o instanceof Int16Array)u=i.SHORT;else if(o instanceof Uint32Array)u=i.UNSIGNED_INT;else if(o instanceof Int32Array)u=i.INT;else if(o instanceof Int8Array)u=i.BYTE;else if(o instanceof Uint8Array)u=i.UNSIGNED_BYTE;else{if(!(o instanceof Uint8ClampedArray))throw new Error("THREE.WebGLAttributes: Unsupported buffer data format: "+o);u=i.UNSIGNED_BYTE}return{buffer:l,type:u,bytesPerElement:o.BYTES_PER_ELEMENT,version:s.version,size:h}})(t,n));else if(r.version<t.version){if(r.size!==t.array.byteLength)throw new Error("THREE.WebGLAttributes: The size of the buffer attribute's array buffer does not match the original size. Resizing buffer attributes is not supported.");(function(s,a,o){let c=a.array,h=a.updateRanges;if(i.bindBuffer(o,s),h.length===0)i.bufferSubData(o,0,c);else{h.sort((u,d)=>u.start-d.start);let l=0;for(let u=1;u<h.length;u++){let d=h[l],p=h[u];p.start<=d.start+d.count+1?d.count=Math.max(d.count,p.start+p.count-d.start):(++l,h[l]=p)}h.length=l+1;for(let u=0,d=h.length;u<d;u++){let p=h[u];i.bufferSubData(o,p.start*c.BYTES_PER_ELEMENT,c,p.start,p.count)}a.clearUpdateRanges()}a.onUploadCallback()})(r.buffer,t,n),r.version=t.version}}}}var dt={alphahash_fragment:`#ifdef USE_ALPHAHASH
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
}`},Ae={common:{diffuse:{value:new Ge(16777215)},opacity:{value:1},map:{value:null},mapTransform:{value:new ct},alphaMap:{value:null},alphaMapTransform:{value:new ct},alphaTest:{value:0}},specularmap:{specularMap:{value:null},specularMapTransform:{value:new ct}},envmap:{envMap:{value:null},envMapRotation:{value:new ct},flipEnvMap:{value:-1},reflectivity:{value:1},ior:{value:1.5},refractionRatio:{value:.98}},aomap:{aoMap:{value:null},aoMapIntensity:{value:1},aoMapTransform:{value:new ct}},lightmap:{lightMap:{value:null},lightMapIntensity:{value:1},lightMapTransform:{value:new ct}},bumpmap:{bumpMap:{value:null},bumpMapTransform:{value:new ct},bumpScale:{value:1}},normalmap:{normalMap:{value:null},normalMapTransform:{value:new ct},normalScale:{value:new me(1,1)}},displacementmap:{displacementMap:{value:null},displacementMapTransform:{value:new ct},displacementScale:{value:1},displacementBias:{value:0}},emissivemap:{emissiveMap:{value:null},emissiveMapTransform:{value:new ct}},metalnessmap:{metalnessMap:{value:null},metalnessMapTransform:{value:new ct}},roughnessmap:{roughnessMap:{value:null},roughnessMapTransform:{value:new ct}},gradientmap:{gradientMap:{value:null}},fog:{fogDensity:{value:25e-5},fogNear:{value:1},fogFar:{value:2e3},fogColor:{value:new Ge(16777215)}},lights:{ambientLightColor:{value:[]},lightProbe:{value:[]},directionalLights:{value:[],properties:{direction:{},color:{}}},directionalLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},directionalShadowMap:{value:[]},directionalShadowMatrix:{value:[]},spotLights:{value:[],properties:{color:{},position:{},direction:{},distance:{},coneCos:{},penumbraCos:{},decay:{}}},spotLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},spotLightMap:{value:[]},spotShadowMap:{value:[]},spotLightMatrix:{value:[]},pointLights:{value:[],properties:{color:{},position:{},decay:{},distance:{}}},pointLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{},shadowCameraNear:{},shadowCameraFar:{}}},pointShadowMap:{value:[]},pointShadowMatrix:{value:[]},hemisphereLights:{value:[],properties:{direction:{},skyColor:{},groundColor:{}}},rectAreaLights:{value:[],properties:{color:{},position:{},width:{},height:{}}},ltc_1:{value:null},ltc_2:{value:null}},points:{diffuse:{value:new Ge(16777215)},opacity:{value:1},size:{value:1},scale:{value:1},map:{value:null},alphaMap:{value:null},alphaMapTransform:{value:new ct},alphaTest:{value:0},uvTransform:{value:new ct}},sprite:{diffuse:{value:new Ge(16777215)},opacity:{value:1},center:{value:new me(.5,.5)},rotation:{value:0},map:{value:null},mapTransform:{value:new ct},alphaMap:{value:null},alphaMapTransform:{value:new ct},alphaTest:{value:0}}},wi={basic:{uniforms:fn([Ae.common,Ae.specularmap,Ae.envmap,Ae.aomap,Ae.lightmap,Ae.fog]),vertexShader:dt.meshbasic_vert,fragmentShader:dt.meshbasic_frag},lambert:{uniforms:fn([Ae.common,Ae.specularmap,Ae.envmap,Ae.aomap,Ae.lightmap,Ae.emissivemap,Ae.bumpmap,Ae.normalmap,Ae.displacementmap,Ae.fog,Ae.lights,{emissive:{value:new Ge(0)}}]),vertexShader:dt.meshlambert_vert,fragmentShader:dt.meshlambert_frag},phong:{uniforms:fn([Ae.common,Ae.specularmap,Ae.envmap,Ae.aomap,Ae.lightmap,Ae.emissivemap,Ae.bumpmap,Ae.normalmap,Ae.displacementmap,Ae.fog,Ae.lights,{emissive:{value:new Ge(0)},specular:{value:new Ge(1118481)},shininess:{value:30}}]),vertexShader:dt.meshphong_vert,fragmentShader:dt.meshphong_frag},standard:{uniforms:fn([Ae.common,Ae.envmap,Ae.aomap,Ae.lightmap,Ae.emissivemap,Ae.bumpmap,Ae.normalmap,Ae.displacementmap,Ae.roughnessmap,Ae.metalnessmap,Ae.fog,Ae.lights,{emissive:{value:new Ge(0)},roughness:{value:1},metalness:{value:0},envMapIntensity:{value:1}}]),vertexShader:dt.meshphysical_vert,fragmentShader:dt.meshphysical_frag},toon:{uniforms:fn([Ae.common,Ae.aomap,Ae.lightmap,Ae.emissivemap,Ae.bumpmap,Ae.normalmap,Ae.displacementmap,Ae.gradientmap,Ae.fog,Ae.lights,{emissive:{value:new Ge(0)}}]),vertexShader:dt.meshtoon_vert,fragmentShader:dt.meshtoon_frag},matcap:{uniforms:fn([Ae.common,Ae.bumpmap,Ae.normalmap,Ae.displacementmap,Ae.fog,{matcap:{value:null}}]),vertexShader:dt.meshmatcap_vert,fragmentShader:dt.meshmatcap_frag},points:{uniforms:fn([Ae.points,Ae.fog]),vertexShader:dt.points_vert,fragmentShader:dt.points_frag},dashed:{uniforms:fn([Ae.common,Ae.fog,{scale:{value:1},dashSize:{value:1},totalSize:{value:2}}]),vertexShader:dt.linedashed_vert,fragmentShader:dt.linedashed_frag},depth:{uniforms:fn([Ae.common,Ae.displacementmap]),vertexShader:dt.depth_vert,fragmentShader:dt.depth_frag},normal:{uniforms:fn([Ae.common,Ae.bumpmap,Ae.normalmap,Ae.displacementmap,{opacity:{value:1}}]),vertexShader:dt.meshnormal_vert,fragmentShader:dt.meshnormal_frag},sprite:{uniforms:fn([Ae.sprite,Ae.fog]),vertexShader:dt.sprite_vert,fragmentShader:dt.sprite_frag},background:{uniforms:{uvTransform:{value:new ct},t2D:{value:null},backgroundIntensity:{value:1}},vertexShader:dt.background_vert,fragmentShader:dt.background_frag},backgroundCube:{uniforms:{envMap:{value:null},flipEnvMap:{value:-1},backgroundBlurriness:{value:0},backgroundIntensity:{value:1},backgroundRotation:{value:new ct}},vertexShader:dt.backgroundCube_vert,fragmentShader:dt.backgroundCube_frag},cube:{uniforms:{tCube:{value:null},tFlip:{value:-1},opacity:{value:1}},vertexShader:dt.cube_vert,fragmentShader:dt.cube_frag},equirect:{uniforms:{tEquirect:{value:null}},vertexShader:dt.equirect_vert,fragmentShader:dt.equirect_frag},distanceRGBA:{uniforms:fn([Ae.common,Ae.displacementmap,{referencePosition:{value:new R},nearDistance:{value:1},farDistance:{value:1e3}}]),vertexShader:dt.distanceRGBA_vert,fragmentShader:dt.distanceRGBA_frag},shadow:{uniforms:fn([Ae.lights,Ae.fog,{color:{value:new Ge(0)},opacity:{value:1}}]),vertexShader:dt.shadow_vert,fragmentShader:dt.shadow_frag}};wi.physical={uniforms:fn([wi.standard.uniforms,{clearcoat:{value:0},clearcoatMap:{value:null},clearcoatMapTransform:{value:new ct},clearcoatNormalMap:{value:null},clearcoatNormalMapTransform:{value:new ct},clearcoatNormalScale:{value:new me(1,1)},clearcoatRoughness:{value:0},clearcoatRoughnessMap:{value:null},clearcoatRoughnessMapTransform:{value:new ct},dispersion:{value:0},iridescence:{value:0},iridescenceMap:{value:null},iridescenceMapTransform:{value:new ct},iridescenceIOR:{value:1.3},iridescenceThicknessMinimum:{value:100},iridescenceThicknessMaximum:{value:400},iridescenceThicknessMap:{value:null},iridescenceThicknessMapTransform:{value:new ct},sheen:{value:0},sheenColor:{value:new Ge(0)},sheenColorMap:{value:null},sheenColorMapTransform:{value:new ct},sheenRoughness:{value:1},sheenRoughnessMap:{value:null},sheenRoughnessMapTransform:{value:new ct},transmission:{value:0},transmissionMap:{value:null},transmissionMapTransform:{value:new ct},transmissionSamplerSize:{value:new me},transmissionSamplerMap:{value:null},thickness:{value:0},thicknessMap:{value:null},thicknessMapTransform:{value:new ct},attenuationDistance:{value:0},attenuationColor:{value:new Ge(0)},specularColor:{value:new Ge(1,1,1)},specularColorMap:{value:null},specularColorMapTransform:{value:new ct},specularIntensity:{value:1},specularIntensityMap:{value:null},specularIntensityMapTransform:{value:new ct},anisotropyVector:{value:new me},anisotropyMap:{value:null},anisotropyMapTransform:{value:new ct}}]),vertexShader:dt.meshphysical_vert,fragmentShader:dt.meshphysical_frag};var ec={r:0,b:0,g:0},es=new nn,gg=new Ye;function vg(i,e,t,n,r,s,a){let o=new Ge(0),c,h,l=s===!0?0:1,u=null,d=0,p=null;function f(m){let v=m.isScene===!0?m.background:null;return v&&v.isTexture&&(v=(m.backgroundBlurriness>0?t:e).get(v)),v}function g(m,v){m.getRGB(ec,pu(i)),n.buffers.color.setClear(ec.r,ec.g,ec.b,v,a)}return{getClearColor:function(){return o},setClearColor:function(m,v=1){o.set(m),l=v,g(o,l)},getClearAlpha:function(){return l},setClearAlpha:function(m){l=m,g(o,l)},render:function(m){let v=!1,x=f(m);x===null?g(o,l):x&&x.isColor&&(g(x,1),v=!0);let _=i.xr.getEnvironmentBlendMode();_==="additive"?n.buffers.color.setClear(0,0,0,1,a):_==="alpha-blend"&&n.buffers.color.setClear(0,0,0,0,a),(i.autoClear||v)&&(n.buffers.depth.setTest(!0),n.buffers.depth.setMask(!0),n.buffers.color.setMask(!0),i.clear(i.autoClearColor,i.autoClearDepth,i.autoClearStencil))},addToRenderList:function(m,v){let x=f(v);x&&(x.isCubeTexture||x.mapping===Ya)?(h===void 0&&(h=new tt(new Wi(1,1,1),new Et({name:"BackgroundCubeMaterial",uniforms:Qr(wi.backgroundCube.uniforms),vertexShader:wi.backgroundCube.vertexShader,fragmentShader:wi.backgroundCube.fragmentShader,side:Xt,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),h.geometry.deleteAttribute("normal"),h.geometry.deleteAttribute("uv"),h.onBeforeRender=function(_,b,w){this.matrixWorld.copyPosition(w.matrixWorld)},Object.defineProperty(h.material,"envMap",{get:function(){return this.uniforms.envMap.value}}),r.update(h)),es.copy(v.backgroundRotation),es.x*=-1,es.y*=-1,es.z*=-1,x.isCubeTexture&&x.isRenderTargetTexture===!1&&(es.y*=-1,es.z*=-1),h.material.uniforms.envMap.value=x,h.material.uniforms.flipEnvMap.value=x.isCubeTexture&&x.isRenderTargetTexture===!1?-1:1,h.material.uniforms.backgroundBlurriness.value=v.backgroundBlurriness,h.material.uniforms.backgroundIntensity.value=v.backgroundIntensity,h.material.uniforms.backgroundRotation.value.setFromMatrix4(gg.makeRotationFromEuler(es)),h.material.toneMapped=gt.getTransfer(x.colorSpace)!==yt,u===x&&d===x.version&&p===i.toneMapping||(h.material.needsUpdate=!0,u=x,d=x.version,p=i.toneMapping),h.layers.enableAll(),m.unshift(h,h.geometry,h.material,0,0,null)):x&&x.isTexture&&(c===void 0&&(c=new tt(new Lt(2,2),new Et({name:"BackgroundMaterial",uniforms:Qr(wi.background.uniforms),vertexShader:wi.background.vertexShader,fragmentShader:wi.background.fragmentShader,side:ii,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),c.geometry.deleteAttribute("normal"),Object.defineProperty(c.material,"map",{get:function(){return this.uniforms.t2D.value}}),r.update(c)),c.material.uniforms.t2D.value=x,c.material.uniforms.backgroundIntensity.value=v.backgroundIntensity,c.material.toneMapped=gt.getTransfer(x.colorSpace)!==yt,x.matrixAutoUpdate===!0&&x.updateMatrix(),c.material.uniforms.uvTransform.value.copy(x.matrix),u===x&&d===x.version&&p===i.toneMapping||(c.material.needsUpdate=!0,u=x,d=x.version,p=i.toneMapping),c.layers.enableAll(),m.unshift(c,c.geometry,c.material,0,0,null))},dispose:function(){h!==void 0&&(h.geometry.dispose(),h.material.dispose(),h=void 0),c!==void 0&&(c.geometry.dispose(),c.material.dispose(),c=void 0)}}}function xg(i,e){let t=i.getParameter(i.MAX_VERTEX_ATTRIBS),n={},r=h(null),s=r,a=!1;function o(v){return i.bindVertexArray(v)}function c(v){return i.deleteVertexArray(v)}function h(v){let x=[],_=[],b=[];for(let w=0;w<t;w++)x[w]=0,_[w]=0,b[w]=0;return{geometry:null,program:null,wireframe:!1,newAttributes:x,enabledAttributes:_,attributeDivisors:b,object:v,attributes:{},index:null}}function l(){let v=s.newAttributes;for(let x=0,_=v.length;x<_;x++)v[x]=0}function u(v){d(v,0)}function d(v,x){let _=s.newAttributes,b=s.enabledAttributes,w=s.attributeDivisors;_[v]=1,b[v]===0&&(i.enableVertexAttribArray(v),b[v]=1),w[v]!==x&&(i.vertexAttribDivisor(v,x),w[v]=x)}function p(){let v=s.newAttributes,x=s.enabledAttributes;for(let _=0,b=x.length;_<b;_++)x[_]!==v[_]&&(i.disableVertexAttribArray(_),x[_]=0)}function f(v,x,_,b,w,P,F){F===!0?i.vertexAttribIPointer(v,x,_,w,P):i.vertexAttribPointer(v,x,_,b,w,P)}function g(){m(),a=!0,s!==r&&(s=r,o(s.object))}function m(){r.geometry=null,r.program=null,r.wireframe=!1}return{setup:function(v,x,_,b,w){let P=!1,F=(function(N,L,W){let Z=W.wireframe===!0,O=n[N.id];O===void 0&&(O={},n[N.id]=O);let le=O[L.id];le===void 0&&(le={},O[L.id]=le);let j=le[Z];return j===void 0&&(j=h(i.createVertexArray()),le[Z]=j),j})(b,_,x);s!==F&&(s=F,o(s.object)),P=(function(N,L,W,Z){let O=s.attributes,le=L.attributes,j=0,$=W.getAttributes();for(let Q in $)if($[Q].location>=0){let fe=O[Q],se=le[Q];if(se===void 0&&(Q==="instanceMatrix"&&N.instanceMatrix&&(se=N.instanceMatrix),Q==="instanceColor"&&N.instanceColor&&(se=N.instanceColor)),fe===void 0||fe.attribute!==se||se&&fe.data!==se.data)return!0;j++}return s.attributesNum!==j||s.index!==Z})(v,b,_,w),P&&(function(N,L,W,Z){let O={},le=L.attributes,j=0,$=W.getAttributes();for(let Q in $)if($[Q].location>=0){let fe=le[Q];fe===void 0&&(Q==="instanceMatrix"&&N.instanceMatrix&&(fe=N.instanceMatrix),Q==="instanceColor"&&N.instanceColor&&(fe=N.instanceColor));let se={};se.attribute=fe,fe&&fe.data&&(se.data=fe.data),O[Q]=se,j++}s.attributes=O,s.attributesNum=j,s.index=Z})(v,b,_,w),w!==null&&e.update(w,i.ELEMENT_ARRAY_BUFFER),(P||a)&&(a=!1,(function(N,L,W,Z){l();let O=Z.attributes,le=W.getAttributes(),j=L.defaultAttributeValues;for(let $ in le){let Q=le[$];if(Q.location>=0){let fe=O[$];if(fe===void 0&&($==="instanceMatrix"&&N.instanceMatrix&&(fe=N.instanceMatrix),$==="instanceColor"&&N.instanceColor&&(fe=N.instanceColor)),fe!==void 0){let se=fe.normalized,ye=fe.itemSize,ke=e.get(fe);if(ke===void 0)continue;let Le=ke.buffer,De=ke.type,ce=ke.bytesPerElement,ue=De===i.INT||De===i.UNSIGNED_INT||fe.gpuType===Xl;if(fe.isInterleavedBufferAttribute){let ae=fe.data,Oe=ae.stride,Ze=fe.offset;if(ae.isInstancedInterleavedBuffer){for(let C=0;C<Q.locationSize;C++)d(Q.location+C,ae.meshPerAttribute);N.isInstancedMesh!==!0&&Z._maxInstanceCount===void 0&&(Z._maxInstanceCount=ae.meshPerAttribute*ae.count)}else for(let C=0;C<Q.locationSize;C++)u(Q.location+C);i.bindBuffer(i.ARRAY_BUFFER,Le);for(let C=0;C<Q.locationSize;C++)f(Q.location+C,ye/Q.locationSize,De,se,Oe*ce,(Ze+ye/Q.locationSize*C)*ce,ue)}else{if(fe.isInstancedBufferAttribute){for(let ae=0;ae<Q.locationSize;ae++)d(Q.location+ae,fe.meshPerAttribute);N.isInstancedMesh!==!0&&Z._maxInstanceCount===void 0&&(Z._maxInstanceCount=fe.meshPerAttribute*fe.count)}else for(let ae=0;ae<Q.locationSize;ae++)u(Q.location+ae);i.bindBuffer(i.ARRAY_BUFFER,Le);for(let ae=0;ae<Q.locationSize;ae++)f(Q.location+ae,ye/Q.locationSize,De,se,ye*ce,ye/Q.locationSize*ae*ce,ue)}}else if(j!==void 0){let se=j[$];if(se!==void 0)switch(se.length){case 2:i.vertexAttrib2fv(Q.location,se);break;case 3:i.vertexAttrib3fv(Q.location,se);break;case 4:i.vertexAttrib4fv(Q.location,se);break;default:i.vertexAttrib1fv(Q.location,se)}}}}p()})(v,x,_,b),w!==null&&i.bindBuffer(i.ELEMENT_ARRAY_BUFFER,e.get(w).buffer))},reset:g,resetDefaultState:m,dispose:function(){g();for(let v in n){let x=n[v];for(let _ in x){let b=x[_];for(let w in b)c(b[w].object),delete b[w];delete x[_]}delete n[v]}},releaseStatesOfGeometry:function(v){if(n[v.id]===void 0)return;let x=n[v.id];for(let _ in x){let b=x[_];for(let w in b)c(b[w].object),delete b[w];delete x[_]}delete n[v.id]},releaseStatesOfProgram:function(v){for(let x in n){let _=n[x];if(_[v.id]===void 0)continue;let b=_[v.id];for(let w in b)c(b[w].object),delete b[w];delete _[v.id]}},initAttributes:l,enableAttribute:u,disableUnusedAttributes:p}}function _g(i,e,t){let n;function r(s,a,o){o!==0&&(i.drawArraysInstanced(n,s,a,o),t.update(a,n,o))}this.setMode=function(s){n=s},this.render=function(s,a){i.drawArrays(n,s,a),t.update(a,n,1)},this.renderInstances=r,this.renderMultiDraw=function(s,a,o){if(o===0)return;e.get("WEBGL_multi_draw").multiDrawArraysWEBGL(n,s,0,a,0,o);let c=0;for(let h=0;h<o;h++)c+=a[h];t.update(c,n,1)},this.renderMultiDrawInstances=function(s,a,o,c){if(o===0)return;let h=e.get("WEBGL_multi_draw");if(h===null)for(let l=0;l<s.length;l++)r(s[l],a[l],c[l]);else{h.multiDrawArraysInstancedWEBGL(n,s,0,a,0,c,0,o);let l=0;for(let u=0;u<o;u++)l+=a[u]*c[u];t.update(l,n,1)}}}function yg(i,e,t,n){let r;function s(d){if(d==="highp"){if(i.getShaderPrecisionFormat(i.VERTEX_SHADER,i.HIGH_FLOAT).precision>0&&i.getShaderPrecisionFormat(i.FRAGMENT_SHADER,i.HIGH_FLOAT).precision>0)return"highp";d="mediump"}return d==="mediump"&&i.getShaderPrecisionFormat(i.VERTEX_SHADER,i.MEDIUM_FLOAT).precision>0&&i.getShaderPrecisionFormat(i.FRAGMENT_SHADER,i.MEDIUM_FLOAT).precision>0?"mediump":"lowp"}let a=t.precision!==void 0?t.precision:"highp",o=s(a);o!==a&&(console.warn("THREE.WebGLRenderer:",a,"not supported, using",o,"instead."),a=o);let c=t.logarithmicDepthBuffer===!0,h=t.reversedDepthBuffer===!0&&e.has("EXT_clip_control"),l=i.getParameter(i.MAX_TEXTURE_IMAGE_UNITS),u=i.getParameter(i.MAX_VERTEX_TEXTURE_IMAGE_UNITS);return{isWebGL2:!0,getMaxAnisotropy:function(){if(r!==void 0)return r;if(e.has("EXT_texture_filter_anisotropic")===!0){let d=e.get("EXT_texture_filter_anisotropic");r=i.getParameter(d.MAX_TEXTURE_MAX_ANISOTROPY_EXT)}else r=0;return r},getMaxPrecision:s,textureFormatReadable:function(d){return d===si||n.convert(d)===i.getParameter(i.IMPLEMENTATION_COLOR_READ_FORMAT)},textureTypeReadable:function(d){let p=d===Ys&&(e.has("EXT_color_buffer_half_float")||e.has("EXT_color_buffer_float"));return!(d!==Ei&&n.convert(d)!==i.getParameter(i.IMPLEMENTATION_COLOR_READ_TYPE)&&d!==ri&&!p)},precision:a,logarithmicDepthBuffer:c,reversedDepthBuffer:h,maxTextures:l,maxVertexTextures:u,maxTextureSize:i.getParameter(i.MAX_TEXTURE_SIZE),maxCubemapSize:i.getParameter(i.MAX_CUBE_MAP_TEXTURE_SIZE),maxAttributes:i.getParameter(i.MAX_VERTEX_ATTRIBS),maxVertexUniforms:i.getParameter(i.MAX_VERTEX_UNIFORM_VECTORS),maxVaryings:i.getParameter(i.MAX_VARYING_VECTORS),maxFragmentUniforms:i.getParameter(i.MAX_FRAGMENT_UNIFORM_VECTORS),vertexTextures:u>0,maxSamples:i.getParameter(i.MAX_SAMPLES)}}function Mg(i){let e=this,t=null,n=0,r=!1,s=!1,a=new vi,o=new ct,c={value:null,needsUpdate:!1};function h(l,u,d,p){let f=l!==null?l.length:0,g=null;if(f!==0){if(g=c.value,p!==!0||g===null){let m=d+4*f,v=u.matrixWorldInverse;o.getNormalMatrix(v),(g===null||g.length<m)&&(g=new Float32Array(m));for(let x=0,_=d;x!==f;++x,_+=4)a.copy(l[x]).applyMatrix4(v,o),a.normal.toArray(g,_),g[_+3]=a.constant}c.value=g,c.needsUpdate=!0}return e.numPlanes=f,e.numIntersection=0,g}this.uniform=c,this.numPlanes=0,this.numIntersection=0,this.init=function(l,u){let d=l.length!==0||u||n!==0||r;return r=u,n=l.length,d},this.beginShadows=function(){s=!0,h(null)},this.endShadows=function(){s=!1},this.setGlobalState=function(l,u){t=h(l,u,0)},this.setState=function(l,u,d){let p=l.clippingPlanes,f=l.clipIntersection,g=l.clipShadows,m=i.get(l);if(!r||p===null||p.length===0||s&&!g)s?h(null):(function(){c.value!==t&&(c.value=t,c.needsUpdate=n>0),e.numPlanes=n,e.numIntersection=0})();else{let v=s?0:n,x=4*v,_=m.clippingState||null;c.value=_,_=h(p,u,x,d);for(let b=0;b!==x;++b)_[b]=t[b];m.clippingState=_,this.numIntersection=f?this.numPlanes:0,this.numPlanes+=v}}}function bg(i){let e=new WeakMap;function t(r,s){return s===Gl?r.mapping=js:s===Vl&&(r.mapping=Jr),r}function n(r){let s=r.target;s.removeEventListener("dispose",n);let a=e.get(s);a!==void 0&&(e.delete(s),a.dispose())}return{get:function(r){if(r&&r.isTexture){let s=r.mapping;if(s===Gl||s===Vl){if(e.has(r))return t(e.get(r).texture,r.mapping);{let a=r.image;if(a&&a.height>0){let o=new nl(a.height);return o.fromEquirectangularTexture(i,r),e.set(r,o),r.addEventListener("dispose",n),t(o.texture,r.mapping)}return null}}}return r},dispose:function(){e=new WeakMap}}}var hf=[.125,.215,.35,.446,.526,.582],$a=20,vu=new bi,uf=new Ge,xu=null,_u=0,yu=0,Mu=!1,ns=(1+Math.sqrt(5))/2,Zs=1/ns,df=[new R(-ns,Zs,0),new R(ns,Zs,0),new R(-Zs,0,ns),new R(Zs,0,ns),new R(0,ns,-Zs),new R(0,ns,Zs),new R(-1,1,-1),new R(1,1,-1),new R(-1,1,1),new R(1,1,1)],Sg=new R,$s=class{constructor(e){this._renderer=e,this._pingPongRenderTarget=null,this._lodMax=0,this._cubeSize=0,this._lodPlanes=[],this._sizeLods=[],this._sigmas=[],this._blurMaterial=null,this._cubemapMaterial=null,this._equirectMaterial=null,this._compileMaterial(this._blurMaterial)}fromScene(e,t=0,n=.1,r=100,s={}){let{size:a=256,position:o=Sg}=s;xu=this._renderer.getRenderTarget(),_u=this._renderer.getActiveCubeFace(),yu=this._renderer.getActiveMipmapLevel(),Mu=this._renderer.xr.enabled,this._renderer.xr.enabled=!1,this._setSize(a);let c=this._allocateTargets();return c.depthBuffer=!0,this._sceneToCubeUV(e,n,r,c,o),t>0&&this._blur(c,0,0,t),this._applyPMREM(c),this._cleanup(c),c}fromEquirectangular(e,t=null){return this._fromTexture(e,t)}fromCubemap(e,t=null){return this._fromTexture(e,t)}compileCubemapShader(){this._cubemapMaterial===null&&(this._cubemapMaterial=mf(),this._compileMaterial(this._cubemapMaterial))}compileEquirectangularShader(){this._equirectMaterial===null&&(this._equirectMaterial=ff(),this._compileMaterial(this._equirectMaterial))}dispose(){this._dispose(),this._cubemapMaterial!==null&&this._cubemapMaterial.dispose(),this._equirectMaterial!==null&&this._equirectMaterial.dispose()}_setSize(e){this._lodMax=Math.floor(Math.log2(e)),this._cubeSize=Math.pow(2,this._lodMax)}_dispose(){this._blurMaterial!==null&&this._blurMaterial.dispose(),this._pingPongRenderTarget!==null&&this._pingPongRenderTarget.dispose();for(let e=0;e<this._lodPlanes.length;e++)this._lodPlanes[e].dispose()}_cleanup(e){this._renderer.setRenderTarget(xu,_u,yu),this._renderer.xr.enabled=Mu,e.scissorTest=!1,tc(e,0,0,e.width,e.height)}_fromTexture(e,t){e.mapping===js||e.mapping===Jr?this._setSize(e.image.length===0?16:e.image[0].width||e.image[0].image.width):this._setSize(e.image.width/4),xu=this._renderer.getRenderTarget(),_u=this._renderer.getActiveCubeFace(),yu=this._renderer.getActiveMipmapLevel(),Mu=this._renderer.xr.enabled,this._renderer.xr.enabled=!1;let n=t||this._allocateTargets();return this._textureToCubeUV(e,n),this._applyPMREM(n),this._cleanup(n),n}_allocateTargets(){let e=3*Math.max(this._cubeSize,112),t=4*this._cubeSize,n={magFilter:Mi,minFilter:Mi,generateMipmaps:!1,type:Ys,format:si,colorSpace:Vr,depthBuffer:!1},r=pf(e,t,n);if(this._pingPongRenderTarget===null||this._pingPongRenderTarget.width!==e||this._pingPongRenderTarget.height!==t){this._pingPongRenderTarget!==null&&this._dispose(),this._pingPongRenderTarget=pf(e,t,n);let{_lodMax:s}=this;({sizeLods:this._sizeLods,lodPlanes:this._lodPlanes,sigmas:this._sigmas}=(function(a){let o=[],c=[],h=[],l=a,u=a-4+1+hf.length;for(let d=0;d<u;d++){let p=Math.pow(2,l);c.push(p);let f=1/p;d>a-4?f=hf[d-a+4-1]:d===0&&(f=0),h.push(f);let g=1/(p-2),m=-g,v=1+g,x=[m,m,v,m,v,v,m,m,v,v,m,v],_=6,b=6,w=3,P=2,F=1,N=new Float32Array(w*b*_),L=new Float32Array(P*b*_),W=new Float32Array(F*b*_);for(let O=0;O<_;O++){let le=O%3*2/3-1,j=O>2?0:-1,$=[le,j,0,le+2/3,j,0,le+2/3,j+1,0,le,j,0,le+2/3,j+1,0,le,j+1,0];N.set($,w*b*O),L.set(x,P*b*O);let Q=[O,O,O,O,O,O];W.set(Q,F*b*O)}let Z=new ht;Z.setAttribute("position",new ot(N,w)),Z.setAttribute("uv",new ot(L,P)),Z.setAttribute("faceIndex",new ot(W,F)),o.push(Z),l>4&&l--}return{lodPlanes:o,sizeLods:c,sigmas:h}})(s)),this._blurMaterial=(function(a,o,c){let h=new Float32Array($a),l=new R(0,1,0);return new Et({name:"SphericalGaussianBlur",defines:{n:$a,CUBEUV_TEXEL_WIDTH:1/o,CUBEUV_TEXEL_HEIGHT:1/c,CUBEUV_MAX_MIP:`${a}.0`},uniforms:{envMap:{value:null},samples:{value:1},weights:{value:h},latitudinal:{value:!1},dTheta:{value:0},mipInt:{value:0},poleAxis:{value:l}},vertexShader:Iu(),fragmentShader:`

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
		`,blending:Ti,depthTest:!1,depthWrite:!1})})(s,e,t)}return r}_compileMaterial(e){let t=new tt(this._lodPlanes[0],e);this._renderer.compile(t,vu)}_sceneToCubeUV(e,t,n,r,s){let a=new an(90,1,t,n),o=[1,-1,1,1,1,1],c=[1,1,1,-1,-1,-1],h=this._renderer,l=h.autoClear,u=h.toneMapping;h.getClearColor(uf),h.toneMapping=Yi,h.autoClear=!1,h.state.buffers.depth.getReversed()&&(h.setRenderTarget(r),h.clearDepth(),h.setRenderTarget(null));let d=new Bt({name:"PMREM.Background",side:Xt,depthWrite:!1,depthTest:!1}),p=new tt(new Wi,d),f=!1,g=e.background;g?g.isColor&&(d.color.copy(g),e.background=null,f=!0):(d.color.copy(uf),f=!0);for(let m=0;m<6;m++){let v=m%3;v===0?(a.up.set(0,o[m],0),a.position.set(s.x,s.y,s.z),a.lookAt(s.x+c[m],s.y,s.z)):v===1?(a.up.set(0,0,o[m]),a.position.set(s.x,s.y,s.z),a.lookAt(s.x,s.y+c[m],s.z)):(a.up.set(0,o[m],0),a.position.set(s.x,s.y,s.z),a.lookAt(s.x,s.y,s.z+c[m]));let x=this._cubeSize;tc(r,v*x,m>2?x:0,x,x),h.setRenderTarget(r),f&&h.render(p,a),h.render(e,a)}p.geometry.dispose(),p.material.dispose(),h.toneMapping=u,h.autoClear=l,e.background=g}_textureToCubeUV(e,t){let n=this._renderer,r=e.mapping===js||e.mapping===Jr;r?(this._cubemapMaterial===null&&(this._cubemapMaterial=mf()),this._cubemapMaterial.uniforms.flipEnvMap.value=e.isRenderTargetTexture===!1?-1:1):this._equirectMaterial===null&&(this._equirectMaterial=ff());let s=r?this._cubemapMaterial:this._equirectMaterial,a=new tt(this._lodPlanes[0],s);s.uniforms.envMap.value=e;let o=this._cubeSize;tc(t,0,0,3*o,2*o),n.setRenderTarget(t),n.render(a,vu)}_applyPMREM(e){let t=this._renderer,n=t.autoClear;t.autoClear=!1;let r=this._lodPlanes.length;for(let s=1;s<r;s++){let a=Math.sqrt(this._sigmas[s]*this._sigmas[s]-this._sigmas[s-1]*this._sigmas[s-1]),o=df[(r-s-1)%df.length];this._blur(e,s-1,s,a,o)}t.autoClear=n}_blur(e,t,n,r,s){let a=this._pingPongRenderTarget;this._halfBlur(e,a,t,n,r,"latitudinal",s),this._halfBlur(a,e,n,n,r,"longitudinal",s)}_halfBlur(e,t,n,r,s,a,o){let c=this._renderer,h=this._blurMaterial;a!=="latitudinal"&&a!=="longitudinal"&&console.error("blur direction must be either latitudinal or longitudinal!");let l=new tt(this._lodPlanes[r],h),u=h.uniforms,d=this._sizeLods[n]-1,p=isFinite(s)?Math.PI/(2*d):2*Math.PI/39,f=s/p,g=isFinite(s)?1+Math.floor(3*f):$a;g>$a&&console.warn(`sigmaRadians, ${s}, is too large and will clip, as it requested ${g} samples when the maximum is set to 20`);let m=[],v=0;for(let b=0;b<$a;++b){let w=b/f,P=Math.exp(-w*w/2);m.push(P),b===0?v+=P:b<g&&(v+=2*P)}for(let b=0;b<m.length;b++)m[b]=m[b]/v;u.envMap.value=e.texture,u.samples.value=g,u.weights.value=m,u.latitudinal.value=a==="latitudinal",o&&(u.poleAxis.value=o);let{_lodMax:x}=this;u.dTheta.value=p,u.mipInt.value=x-n;let _=this._sizeLods[r];tc(t,3*_*(r>x-4?r-x+4:0),4*(this._cubeSize-_),3*_,2*_),c.setRenderTarget(t),c.render(l,vu)}};function pf(i,e,t){let n=new dn(i,e,t);return n.texture.mapping=Ya,n.texture.name="PMREM.cubeUv",n.scissorTest=!0,n}function tc(i,e,t,n,r){i.viewport.set(e,t,n,r),i.scissor.set(e,t,n,r)}function ff(){return new Et({name:"EquirectangularToCubeUV",uniforms:{envMap:{value:null}},vertexShader:Iu(),fragmentShader:`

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
		`,blending:Ti,depthTest:!1,depthWrite:!1})}function mf(){return new Et({name:"CubemapToCubeUV",uniforms:{envMap:{value:null},flipEnvMap:{value:-1}},vertexShader:Iu(),fragmentShader:`

			precision mediump float;
			precision mediump int;

			uniform float flipEnvMap;

			varying vec3 vOutputDirection;

			uniform samplerCube envMap;

			void main() {

				gl_FragColor = textureCube( envMap, vec3( flipEnvMap * vOutputDirection.x, vOutputDirection.yz ) );

			}
		`,blending:Ti,depthTest:!1,depthWrite:!1})}function Iu(){return`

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
	`}function Tg(i){let e=new WeakMap,t=null;function n(r){let s=r.target;s.removeEventListener("dispose",n);let a=e.get(s);a!==void 0&&(e.delete(s),a.dispose())}return{get:function(r){if(r&&r.isTexture){let s=r.mapping,a=s===Gl||s===Vl,o=s===js||s===Jr;if(a||o){let c=e.get(r),h=c!==void 0?c.texture.pmremVersion:0;if(r.isRenderTargetTexture&&r.pmremVersion!==h)return t===null&&(t=new $s(i)),c=a?t.fromEquirectangular(r,c):t.fromCubemap(r,c),c.texture.pmremVersion=r.pmremVersion,e.set(r,c),c.texture;if(c!==void 0)return c.texture;{let l=r.image;return a&&l&&l.height>0||o&&l&&(function(u){let d=0,p=6;for(let f=0;f<p;f++)u[f]!==void 0&&d++;return d===p})(l)?(t===null&&(t=new $s(i)),c=a?t.fromEquirectangular(r):t.fromCubemap(r),c.texture.pmremVersion=r.pmremVersion,e.set(r,c),r.addEventListener("dispose",n),c.texture):null}}}return r},dispose:function(){e=new WeakMap,t!==null&&(t.dispose(),t=null)}}}function Eg(i){let e={};function t(n){if(e[n]!==void 0)return e[n];let r;switch(n){case"WEBGL_depth_texture":r=i.getExtension("WEBGL_depth_texture")||i.getExtension("MOZ_WEBGL_depth_texture")||i.getExtension("WEBKIT_WEBGL_depth_texture");break;case"EXT_texture_filter_anisotropic":r=i.getExtension("EXT_texture_filter_anisotropic")||i.getExtension("MOZ_EXT_texture_filter_anisotropic")||i.getExtension("WEBKIT_EXT_texture_filter_anisotropic");break;case"WEBGL_compressed_texture_s3tc":r=i.getExtension("WEBGL_compressed_texture_s3tc")||i.getExtension("MOZ_WEBGL_compressed_texture_s3tc")||i.getExtension("WEBKIT_WEBGL_compressed_texture_s3tc");break;case"WEBGL_compressed_texture_pvrtc":r=i.getExtension("WEBGL_compressed_texture_pvrtc")||i.getExtension("WEBKIT_WEBGL_compressed_texture_pvrtc");break;default:r=i.getExtension(n)}return e[n]=r,r}return{has:function(n){return t(n)!==null},init:function(){t("EXT_color_buffer_float"),t("WEBGL_clip_cull_distance"),t("OES_texture_float_linear"),t("EXT_color_buffer_half_float"),t("WEBGL_multisampled_render_to_texture"),t("WEBGL_render_shared_exponent")},get:function(n){let r=t(n);return r===null&&Us("THREE.WebGLRenderer: "+n+" extension not supported."),r}}}function wg(i,e,t,n){let r={},s=new WeakMap;function a(c){let h=c.target;h.index!==null&&e.remove(h.index);for(let u in h.attributes)e.remove(h.attributes[u]);h.removeEventListener("dispose",a),delete r[h.id];let l=s.get(h);l&&(e.remove(l),s.delete(h)),n.releaseStatesOfGeometry(h),h.isInstancedBufferGeometry===!0&&delete h._maxInstanceCount,t.memory.geometries--}function o(c){let h=[],l=c.index,u=c.attributes.position,d=0;if(l!==null){let g=l.array;d=l.version;for(let m=0,v=g.length;m<v;m+=3){let x=g[m+0],_=g[m+1],b=g[m+2];h.push(x,_,_,b,b,x)}}else{if(u===void 0)return;{let g=u.array;d=u.version;for(let m=0,v=g.length/3-1;m<v;m+=3){let x=m+0,_=m+1,b=m+2;h.push(x,_,_,b,b,x)}}}let p=new(du(h)?Pa:Ca)(h,1);p.version=d;let f=s.get(c);f&&e.remove(f),s.set(c,p)}return{get:function(c,h){return r[h.id]===!0||(h.addEventListener("dispose",a),r[h.id]=!0,t.memory.geometries++),h},update:function(c){let h=c.attributes;for(let l in h)e.update(h[l],i.ARRAY_BUFFER)},getWireframeAttribute:function(c){let h=s.get(c);if(h){let l=c.index;l!==null&&h.version<l.version&&o(c)}else o(c);return s.get(c)}}}function Ag(i,e,t){let n,r,s;function a(o,c,h){h!==0&&(i.drawElementsInstanced(n,c,r,o*s,h),t.update(c,n,h))}this.setMode=function(o){n=o},this.setIndex=function(o){r=o.type,s=o.bytesPerElement},this.render=function(o,c){i.drawElements(n,c,r,o*s),t.update(c,n,1)},this.renderInstances=a,this.renderMultiDraw=function(o,c,h){if(h===0)return;e.get("WEBGL_multi_draw").multiDrawElementsWEBGL(n,c,0,r,o,0,h);let l=0;for(let u=0;u<h;u++)l+=c[u];t.update(l,n,1)},this.renderMultiDrawInstances=function(o,c,h,l){if(h===0)return;let u=e.get("WEBGL_multi_draw");if(u===null)for(let d=0;d<o.length;d++)a(o[d]/s,c[d],l[d]);else{u.multiDrawElementsInstancedWEBGL(n,c,0,r,o,0,l,0,h);let d=0;for(let p=0;p<h;p++)d+=c[p]*l[p];t.update(d,n,1)}}}function Rg(i){let e={frame:0,calls:0,triangles:0,points:0,lines:0};return{memory:{geometries:0,textures:0},render:e,programs:null,autoReset:!0,reset:function(){e.calls=0,e.triangles=0,e.points=0,e.lines=0},update:function(t,n,r){switch(e.calls++,n){case i.TRIANGLES:e.triangles+=r*(t/3);break;case i.LINES:e.lines+=r*(t/2);break;case i.LINE_STRIP:e.lines+=r*(t-1);break;case i.LINE_LOOP:e.lines+=r*t;break;case i.POINTS:e.points+=r*t;break;default:console.error("THREE.WebGLInfo: Unknown draw mode:",n)}}}}function Cg(i,e,t){let n=new WeakMap,r=new Mt;return{update:function(s,a,o){let c=s.morphTargetInfluences,h=a.morphAttributes.position||a.morphAttributes.normal||a.morphAttributes.color,l=h!==void 0?h.length:0,u=n.get(a);if(u===void 0||u.count!==l){let N=function(){P.dispose(),n.delete(a),a.removeEventListener("dispose",N)};u!==void 0&&u.texture.dispose();let d=a.morphAttributes.position!==void 0,p=a.morphAttributes.normal!==void 0,f=a.morphAttributes.color!==void 0,g=a.morphAttributes.position||[],m=a.morphAttributes.normal||[],v=a.morphAttributes.color||[],x=0;d===!0&&(x=1),p===!0&&(x=2),f===!0&&(x=3);let _=a.attributes.position.count*x,b=1;_>e.maxTextureSize&&(b=Math.ceil(_/e.maxTextureSize),_=e.maxTextureSize);let w=new Float32Array(_*b*4*l),P=new Ra(w,_,b,l);P.type=ri,P.needsUpdate=!0;let F=4*x;for(let L=0;L<l;L++){let W=g[L],Z=m[L],O=v[L],le=_*b*4*L;for(let j=0;j<W.count;j++){let $=j*F;d===!0&&(r.fromBufferAttribute(W,j),w[le+$+0]=r.x,w[le+$+1]=r.y,w[le+$+2]=r.z,w[le+$+3]=0),p===!0&&(r.fromBufferAttribute(Z,j),w[le+$+4]=r.x,w[le+$+5]=r.y,w[le+$+6]=r.z,w[le+$+7]=0),f===!0&&(r.fromBufferAttribute(O,j),w[le+$+8]=r.x,w[le+$+9]=r.y,w[le+$+10]=r.z,w[le+$+11]=O.itemSize===4?r.w:1)}}u={count:l,texture:P,size:new me(_,b)},n.set(a,u),a.addEventListener("dispose",N)}if(s.isInstancedMesh===!0&&s.morphTexture!==null)o.getUniforms().setValue(i,"morphTexture",s.morphTexture,t);else{let d=0;for(let f=0;f<c.length;f++)d+=c[f];let p=a.morphTargetsRelative?1:1-d;o.getUniforms().setValue(i,"morphTargetBaseInfluence",p),o.getUniforms().setValue(i,"morphTargetInfluences",c)}o.getUniforms().setValue(i,"morphTargetsTexture",u.texture,t),o.getUniforms().setValue(i,"morphTargetsTextureSize",u.size)}}}function Pg(i,e,t,n){let r=new WeakMap;function s(a){let o=a.target;o.removeEventListener("dispose",s),t.remove(o.instanceMatrix),o.instanceColor!==null&&t.remove(o.instanceColor)}return{update:function(a){let o=n.render.frame,c=a.geometry,h=e.get(a,c);if(r.get(h)!==o&&(e.update(h),r.set(h,o)),a.isInstancedMesh&&(a.hasEventListener("dispose",s)===!1&&a.addEventListener("dispose",s),r.get(a)!==o&&(t.update(a.instanceMatrix,i.ARRAY_BUFFER),a.instanceColor!==null&&t.update(a.instanceColor,i.ARRAY_BUFFER),r.set(a,o))),a.isSkinnedMesh){let l=a.skeleton;r.get(l)!==o&&(l.update(),r.set(l,o))}return h},dispose:function(){r=new WeakMap}}}var Uf=new un,gf=new La(1,1),Nf=new Ra,Ff=new el,Bf=new Ia,vf=[],xf=[],_f=new Float32Array(16),yf=new Float32Array(9),Mf=new Float32Array(4);function Qs(i,e,t){let n=i[0];if(n<=0||n>0)return i;let r=e*t,s=vf[r];if(s===void 0&&(s=new Float32Array(r),vf[r]=s),e!==0){n.toArray(s,0);for(let a=1,o=0;a!==e;++a)o+=t,i[a].toArray(s,o)}return s}function jt(i,e){if(i.length!==e.length)return!1;for(let t=0,n=i.length;t<n;t++)if(i[t]!==e[t])return!1;return!0}function qt(i,e){for(let t=0,n=e.length;t<n;t++)i[t]=e[t]}function rc(i,e){let t=xf[e];t===void 0&&(t=new Int32Array(e),xf[e]=t);for(let n=0;n!==e;++n)t[n]=i.allocateTextureUnit();return t}function Ig(i,e){let t=this.cache;t[0]!==e&&(i.uniform1f(this.addr,e),t[0]=e)}function Lg(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y||(i.uniform2f(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(jt(t,e))return;i.uniform2fv(this.addr,e),qt(t,e)}}function Dg(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z||(i.uniform3f(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else if(e.r!==void 0)t[0]===e.r&&t[1]===e.g&&t[2]===e.b||(i.uniform3f(this.addr,e.r,e.g,e.b),t[0]=e.r,t[1]=e.g,t[2]=e.b);else{if(jt(t,e))return;i.uniform3fv(this.addr,e),qt(t,e)}}function Ug(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z&&t[3]===e.w||(i.uniform4f(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(jt(t,e))return;i.uniform4fv(this.addr,e),qt(t,e)}}function Ng(i,e){let t=this.cache,n=e.elements;if(n===void 0){if(jt(t,e))return;i.uniformMatrix2fv(this.addr,!1,e),qt(t,e)}else{if(jt(t,n))return;Mf.set(n),i.uniformMatrix2fv(this.addr,!1,Mf),qt(t,n)}}function Fg(i,e){let t=this.cache,n=e.elements;if(n===void 0){if(jt(t,e))return;i.uniformMatrix3fv(this.addr,!1,e),qt(t,e)}else{if(jt(t,n))return;yf.set(n),i.uniformMatrix3fv(this.addr,!1,yf),qt(t,n)}}function Bg(i,e){let t=this.cache,n=e.elements;if(n===void 0){if(jt(t,e))return;i.uniformMatrix4fv(this.addr,!1,e),qt(t,e)}else{if(jt(t,n))return;_f.set(n),i.uniformMatrix4fv(this.addr,!1,_f),qt(t,n)}}function Og(i,e){let t=this.cache;t[0]!==e&&(i.uniform1i(this.addr,e),t[0]=e)}function zg(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y||(i.uniform2i(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(jt(t,e))return;i.uniform2iv(this.addr,e),qt(t,e)}}function kg(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z||(i.uniform3i(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else{if(jt(t,e))return;i.uniform3iv(this.addr,e),qt(t,e)}}function Hg(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z&&t[3]===e.w||(i.uniform4i(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(jt(t,e))return;i.uniform4iv(this.addr,e),qt(t,e)}}function Gg(i,e){let t=this.cache;t[0]!==e&&(i.uniform1ui(this.addr,e),t[0]=e)}function Vg(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y||(i.uniform2ui(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(jt(t,e))return;i.uniform2uiv(this.addr,e),qt(t,e)}}function Wg(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z||(i.uniform3ui(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else{if(jt(t,e))return;i.uniform3uiv(this.addr,e),qt(t,e)}}function Xg(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z&&t[3]===e.w||(i.uniform4ui(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(jt(t,e))return;i.uniform4uiv(this.addr,e),qt(t,e)}}function jg(i,e,t){let n=this.cache,r=t.allocateTextureUnit(),s;n[0]!==r&&(i.uniform1i(this.addr,r),n[0]=r),this.type===i.SAMPLER_2D_SHADOW?(gf.compareFunction=cu,s=gf):s=Uf,t.setTexture2D(e||s,r)}function qg(i,e,t){let n=this.cache,r=t.allocateTextureUnit();n[0]!==r&&(i.uniform1i(this.addr,r),n[0]=r),t.setTexture3D(e||Ff,r)}function Yg(i,e,t){let n=this.cache,r=t.allocateTextureUnit();n[0]!==r&&(i.uniform1i(this.addr,r),n[0]=r),t.setTextureCube(e||Bf,r)}function Jg(i,e,t){let n=this.cache,r=t.allocateTextureUnit();n[0]!==r&&(i.uniform1i(this.addr,r),n[0]=r),t.setTexture2DArray(e||Nf,r)}function Zg(i,e){i.uniform1fv(this.addr,e)}function Kg(i,e){let t=Qs(e,this.size,2);i.uniform2fv(this.addr,t)}function $g(i,e){let t=Qs(e,this.size,3);i.uniform3fv(this.addr,t)}function Qg(i,e){let t=Qs(e,this.size,4);i.uniform4fv(this.addr,t)}function ev(i,e){let t=Qs(e,this.size,4);i.uniformMatrix2fv(this.addr,!1,t)}function tv(i,e){let t=Qs(e,this.size,9);i.uniformMatrix3fv(this.addr,!1,t)}function nv(i,e){let t=Qs(e,this.size,16);i.uniformMatrix4fv(this.addr,!1,t)}function iv(i,e){i.uniform1iv(this.addr,e)}function rv(i,e){i.uniform2iv(this.addr,e)}function sv(i,e){i.uniform3iv(this.addr,e)}function av(i,e){i.uniform4iv(this.addr,e)}function ov(i,e){i.uniform1uiv(this.addr,e)}function lv(i,e){i.uniform2uiv(this.addr,e)}function cv(i,e){i.uniform3uiv(this.addr,e)}function hv(i,e){i.uniform4uiv(this.addr,e)}function uv(i,e,t){let n=this.cache,r=e.length,s=rc(t,r);jt(n,s)||(i.uniform1iv(this.addr,s),qt(n,s));for(let a=0;a!==r;++a)t.setTexture2D(e[a]||Uf,s[a])}function dv(i,e,t){let n=this.cache,r=e.length,s=rc(t,r);jt(n,s)||(i.uniform1iv(this.addr,s),qt(n,s));for(let a=0;a!==r;++a)t.setTexture3D(e[a]||Ff,s[a])}function pv(i,e,t){let n=this.cache,r=e.length,s=rc(t,r);jt(n,s)||(i.uniform1iv(this.addr,s),qt(n,s));for(let a=0;a!==r;++a)t.setTextureCube(e[a]||Bf,s[a])}function fv(i,e,t){let n=this.cache,r=e.length,s=rc(t,r);jt(n,s)||(i.uniform1iv(this.addr,s),qt(n,s));for(let a=0;a!==r;++a)t.setTexture2DArray(e[a]||Nf,s[a])}var Su=class{constructor(e,t,n){this.id=e,this.addr=n,this.cache=[],this.type=t.type,this.setValue=(function(r){switch(r){case 5126:return Ig;case 35664:return Lg;case 35665:return Dg;case 35666:return Ug;case 35674:return Ng;case 35675:return Fg;case 35676:return Bg;case 5124:case 35670:return Og;case 35667:case 35671:return zg;case 35668:case 35672:return kg;case 35669:case 35673:return Hg;case 5125:return Gg;case 36294:return Vg;case 36295:return Wg;case 36296:return Xg;case 35678:case 36198:case 36298:case 36306:case 35682:return jg;case 35679:case 36299:case 36307:return qg;case 35680:case 36300:case 36308:case 36293:return Yg;case 36289:case 36303:case 36311:case 36292:return Jg}})(t.type)}},Tu=class{constructor(e,t,n){this.id=e,this.addr=n,this.cache=[],this.type=t.type,this.size=t.size,this.setValue=(function(r){switch(r){case 5126:return Zg;case 35664:return Kg;case 35665:return $g;case 35666:return Qg;case 35674:return ev;case 35675:return tv;case 35676:return nv;case 5124:case 35670:return iv;case 35667:case 35671:return rv;case 35668:case 35672:return sv;case 35669:case 35673:return av;case 5125:return ov;case 36294:return lv;case 36295:return cv;case 36296:return hv;case 35678:case 36198:case 36298:case 36306:case 35682:return uv;case 35679:case 36299:case 36307:return dv;case 35680:case 36300:case 36308:case 36293:return pv;case 36289:case 36303:case 36311:case 36292:return fv}})(t.type)}},Eu=class{constructor(e){this.id=e,this.seq=[],this.map={}}setValue(e,t,n){let r=this.seq;for(let s=0,a=r.length;s!==a;++s){let o=r[s];o.setValue(e,t[o.id],n)}}},bu=/(\w+)(\])?(\[|\.)?/g;function bf(i,e){i.seq.push(e),i.map[e.id]=e}function mv(i,e,t){let n=i.name,r=n.length;for(bu.lastIndex=0;;){let s=bu.exec(n),a=bu.lastIndex,o=s[1],c=s[2]==="]",h=s[3];if(c&&(o|=0),h===void 0||h==="["&&a+2===r){bf(t,h===void 0?new Su(o,i,e):new Tu(o,i,e));break}{let l=t.map[o];l===void 0&&(l=new Eu(o),bf(t,l)),t=l}}}var Ks=class{constructor(e,t){this.seq=[],this.map={};let n=e.getProgramParameter(t,e.ACTIVE_UNIFORMS);for(let r=0;r<n;++r){let s=e.getActiveUniform(t,r);mv(s,e.getUniformLocation(t,s.name),this)}}setValue(e,t,n,r){let s=this.map[t];s!==void 0&&s.setValue(e,n,r)}setOptional(e,t,n){let r=t[n];r!==void 0&&this.setValue(e,n,r)}static upload(e,t,n,r){for(let s=0,a=t.length;s!==a;++s){let o=t[s],c=n[o.id];c.needsUpdate!==!1&&o.setValue(e,c.value,r)}}static seqWithValue(e,t){let n=[];for(let r=0,s=e.length;r!==s;++r){let a=e[r];a.id in t&&n.push(a)}return n}};function Sf(i,e,t){let n=i.createShader(e);return i.shaderSource(n,t),i.compileShader(n),n}var gv=0,Tf=new ct;function Ef(i,e,t){let n=i.getShaderParameter(e,i.COMPILE_STATUS),r=(i.getShaderInfoLog(e)||"").trim();if(n&&r==="")return"";let s=/ERROR: 0:(\d+)/.exec(r);if(s){let a=parseInt(s[1]);return t.toUpperCase()+`

`+r+`

`+(function(o,c){let h=o.split(`
`),l=[],u=Math.max(c-6,0),d=Math.min(c+6,h.length);for(let p=u;p<d;p++){let f=p+1;l.push(`${f===c?">":" "} ${f}: ${h[p]}`)}return l.join(`
`)})(i.getShaderSource(e),a)}return r}function vv(i,e){let t=(function(n){gt._getMatrix(Tf,gt.workingColorSpace,n);let r=`mat3( ${Tf.elements.map(s=>s.toFixed(4))} )`;switch(gt.getTransfer(n)){case wa:return[r,"LinearTransferOETF"];case yt:return[r,"sRGBTransferOETF"];default:return console.warn("THREE.WebGLProgram: Unsupported color space: ",n),[r,"LinearTransferOETF"]}})(e);return[`vec4 ${i}( vec4 value ) {`,`	return ${t[1]}( vec4( value.rgb * ${t[0]}, value.a ) );`,"}"].join(`
`)}function xv(i,e){let t;switch(e){case Np:t="Linear";break;case Fp:t="Reinhard";break;case Bp:t="Cineon";break;case Hl:t="ACESFilmic";break;case zp:t="AgX";break;case kp:t="Neutral";break;case Op:t="Custom";break;default:console.warn("THREE.WebGLProgram: Unsupported toneMapping:",e),t="Linear"}return"vec3 "+i+"( vec3 color ) { return "+t+"ToneMapping( color ); }"}var nc=new R;function _v(){return gt.getLuminanceCoefficients(nc),["float luminance( const in vec3 rgb ) {",`	const vec3 weights = vec3( ${nc.x.toFixed(4)}, ${nc.y.toFixed(4)}, ${nc.z.toFixed(4)} );`,"	return dot( weights, rgb );","}"].join(`
`)}function Qa(i){return i!==""}function wf(i,e){let t=e.numSpotLightShadows+e.numSpotLightMaps-e.numSpotLightShadowsWithMaps;return i.replace(/NUM_DIR_LIGHTS/g,e.numDirLights).replace(/NUM_SPOT_LIGHTS/g,e.numSpotLights).replace(/NUM_SPOT_LIGHT_MAPS/g,e.numSpotLightMaps).replace(/NUM_SPOT_LIGHT_COORDS/g,t).replace(/NUM_RECT_AREA_LIGHTS/g,e.numRectAreaLights).replace(/NUM_POINT_LIGHTS/g,e.numPointLights).replace(/NUM_HEMI_LIGHTS/g,e.numHemiLights).replace(/NUM_DIR_LIGHT_SHADOWS/g,e.numDirLightShadows).replace(/NUM_SPOT_LIGHT_SHADOWS_WITH_MAPS/g,e.numSpotLightShadowsWithMaps).replace(/NUM_SPOT_LIGHT_SHADOWS/g,e.numSpotLightShadows).replace(/NUM_POINT_LIGHT_SHADOWS/g,e.numPointLightShadows)}function Af(i,e){return i.replace(/NUM_CLIPPING_PLANES/g,e.numClippingPlanes).replace(/UNION_CLIPPING_PLANES/g,e.numClippingPlanes-e.numClipIntersection)}var yv=/^[ \t]*#include +<([\w\d./]+)>/gm;function wu(i){return i.replace(yv,bv)}var Mv=new Map;function bv(i,e){let t=dt[e];if(t===void 0){let n=Mv.get(e);if(n===void 0)throw new Error("Can not resolve #include <"+e+">");t=dt[n],console.warn('THREE.WebGLRenderer: Shader chunk "%s" has been deprecated. Use "%s" instead.',e,n)}return wu(t)}var Sv=/#pragma unroll_loop_start\s+for\s*\(\s*int\s+i\s*=\s*(\d+)\s*;\s*i\s*<\s*(\d+)\s*;\s*i\s*\+\+\s*\)\s*{([\s\S]+?)}\s+#pragma unroll_loop_end/g;function Rf(i){return i.replace(Sv,Tv)}function Tv(i,e,t,n){let r="";for(let s=parseInt(e);s<parseInt(t);s++)r+=n.replace(/\[\s*i\s*\]/g,"[ "+s+" ]").replace(/UNROLLED_LOOP_INDEX/g,s);return r}function Cf(i){let e=`precision ${i.precision} float;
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
#define LOW_PRECISION`),e}function Ev(i,e,t,n){let r=i.getContext(),s=t.defines,a=t.vertexShader,o=t.fragmentShader,c=(function(Z){let O="SHADOWMAP_TYPE_BASIC";return Z.shadowMapType===Eh?O="SHADOWMAP_TYPE_PCF":Z.shadowMapType===up?O="SHADOWMAP_TYPE_PCF_SOFT":Z.shadowMapType===Si&&(O="SHADOWMAP_TYPE_VSM"),O})(t),h=(function(Z){let O="ENVMAP_TYPE_CUBE";if(Z.envMap)switch(Z.envMapMode){case js:case Jr:O="ENVMAP_TYPE_CUBE";break;case Ya:O="ENVMAP_TYPE_CUBE_UV"}return O})(t),l=(function(Z){let O="ENVMAP_MODE_REFLECTION";return Z.envMap&&Z.envMapMode===Jr&&(O="ENVMAP_MODE_REFRACTION"),O})(t),u=(function(Z){let O="ENVMAP_BLENDING_NONE";if(Z.envMap)switch(Z.combine){case Lp:O="ENVMAP_BLENDING_MULTIPLY";break;case Dp:O="ENVMAP_BLENDING_MIX";break;case Up:O="ENVMAP_BLENDING_ADD"}return O})(t),d=(function(Z){let O=Z.envMapCubeUVHeight;if(O===null)return null;let le=Math.log2(O)-2,j=1/O;return{texelWidth:1/(3*Math.max(Math.pow(2,le),112)),texelHeight:j,maxMip:le}})(t),p=(function(Z){return[Z.extensionClipCullDistance?"#extension GL_ANGLE_clip_cull_distance : require":"",Z.extensionMultiDraw?"#extension GL_ANGLE_multi_draw : require":""].filter(Qa).join(`
`)})(t),f=(function(Z){let O=[];for(let le in Z){let j=Z[le];j!==!1&&O.push("#define "+le+" "+j)}return O.join(`
`)})(s),g=r.createProgram(),m,v,x=t.glslVersion?"#version "+t.glslVersion+`
`:"";t.isRawShaderMaterial?(m=["#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,f].filter(Qa).join(`
`),m.length>0&&(m+=`
`),v=["#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,f].filter(Qa).join(`
`),v.length>0&&(v+=`
`)):(m=[Cf(t),"#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,f,t.extensionClipCullDistance?"#define USE_CLIP_DISTANCE":"",t.batching?"#define USE_BATCHING":"",t.batchingColor?"#define USE_BATCHING_COLOR":"",t.instancing?"#define USE_INSTANCING":"",t.instancingColor?"#define USE_INSTANCING_COLOR":"",t.instancingMorph?"#define USE_INSTANCING_MORPH":"",t.useFog&&t.fog?"#define USE_FOG":"",t.useFog&&t.fogExp2?"#define FOG_EXP2":"",t.map?"#define USE_MAP":"",t.envMap?"#define USE_ENVMAP":"",t.envMap?"#define "+l:"",t.lightMap?"#define USE_LIGHTMAP":"",t.aoMap?"#define USE_AOMAP":"",t.bumpMap?"#define USE_BUMPMAP":"",t.normalMap?"#define USE_NORMALMAP":"",t.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",t.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",t.displacementMap?"#define USE_DISPLACEMENTMAP":"",t.emissiveMap?"#define USE_EMISSIVEMAP":"",t.anisotropy?"#define USE_ANISOTROPY":"",t.anisotropyMap?"#define USE_ANISOTROPYMAP":"",t.clearcoatMap?"#define USE_CLEARCOATMAP":"",t.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",t.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",t.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",t.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",t.specularMap?"#define USE_SPECULARMAP":"",t.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",t.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",t.roughnessMap?"#define USE_ROUGHNESSMAP":"",t.metalnessMap?"#define USE_METALNESSMAP":"",t.alphaMap?"#define USE_ALPHAMAP":"",t.alphaHash?"#define USE_ALPHAHASH":"",t.transmission?"#define USE_TRANSMISSION":"",t.transmissionMap?"#define USE_TRANSMISSIONMAP":"",t.thicknessMap?"#define USE_THICKNESSMAP":"",t.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",t.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",t.mapUv?"#define MAP_UV "+t.mapUv:"",t.alphaMapUv?"#define ALPHAMAP_UV "+t.alphaMapUv:"",t.lightMapUv?"#define LIGHTMAP_UV "+t.lightMapUv:"",t.aoMapUv?"#define AOMAP_UV "+t.aoMapUv:"",t.emissiveMapUv?"#define EMISSIVEMAP_UV "+t.emissiveMapUv:"",t.bumpMapUv?"#define BUMPMAP_UV "+t.bumpMapUv:"",t.normalMapUv?"#define NORMALMAP_UV "+t.normalMapUv:"",t.displacementMapUv?"#define DISPLACEMENTMAP_UV "+t.displacementMapUv:"",t.metalnessMapUv?"#define METALNESSMAP_UV "+t.metalnessMapUv:"",t.roughnessMapUv?"#define ROUGHNESSMAP_UV "+t.roughnessMapUv:"",t.anisotropyMapUv?"#define ANISOTROPYMAP_UV "+t.anisotropyMapUv:"",t.clearcoatMapUv?"#define CLEARCOATMAP_UV "+t.clearcoatMapUv:"",t.clearcoatNormalMapUv?"#define CLEARCOAT_NORMALMAP_UV "+t.clearcoatNormalMapUv:"",t.clearcoatRoughnessMapUv?"#define CLEARCOAT_ROUGHNESSMAP_UV "+t.clearcoatRoughnessMapUv:"",t.iridescenceMapUv?"#define IRIDESCENCEMAP_UV "+t.iridescenceMapUv:"",t.iridescenceThicknessMapUv?"#define IRIDESCENCE_THICKNESSMAP_UV "+t.iridescenceThicknessMapUv:"",t.sheenColorMapUv?"#define SHEEN_COLORMAP_UV "+t.sheenColorMapUv:"",t.sheenRoughnessMapUv?"#define SHEEN_ROUGHNESSMAP_UV "+t.sheenRoughnessMapUv:"",t.specularMapUv?"#define SPECULARMAP_UV "+t.specularMapUv:"",t.specularColorMapUv?"#define SPECULAR_COLORMAP_UV "+t.specularColorMapUv:"",t.specularIntensityMapUv?"#define SPECULAR_INTENSITYMAP_UV "+t.specularIntensityMapUv:"",t.transmissionMapUv?"#define TRANSMISSIONMAP_UV "+t.transmissionMapUv:"",t.thicknessMapUv?"#define THICKNESSMAP_UV "+t.thicknessMapUv:"",t.vertexTangents&&t.flatShading===!1?"#define USE_TANGENT":"",t.vertexColors?"#define USE_COLOR":"",t.vertexAlphas?"#define USE_COLOR_ALPHA":"",t.vertexUv1s?"#define USE_UV1":"",t.vertexUv2s?"#define USE_UV2":"",t.vertexUv3s?"#define USE_UV3":"",t.pointsUvs?"#define USE_POINTS_UV":"",t.flatShading?"#define FLAT_SHADED":"",t.skinning?"#define USE_SKINNING":"",t.morphTargets?"#define USE_MORPHTARGETS":"",t.morphNormals&&t.flatShading===!1?"#define USE_MORPHNORMALS":"",t.morphColors?"#define USE_MORPHCOLORS":"",t.morphTargetsCount>0?"#define MORPHTARGETS_TEXTURE_STRIDE "+t.morphTextureStride:"",t.morphTargetsCount>0?"#define MORPHTARGETS_COUNT "+t.morphTargetsCount:"",t.doubleSided?"#define DOUBLE_SIDED":"",t.flipSided?"#define FLIP_SIDED":"",t.shadowMapEnabled?"#define USE_SHADOWMAP":"",t.shadowMapEnabled?"#define "+c:"",t.sizeAttenuation?"#define USE_SIZEATTENUATION":"",t.numLightProbes>0?"#define USE_LIGHT_PROBES":"",t.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",t.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 modelMatrix;","uniform mat4 modelViewMatrix;","uniform mat4 projectionMatrix;","uniform mat4 viewMatrix;","uniform mat3 normalMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;","#ifdef USE_INSTANCING","	attribute mat4 instanceMatrix;","#endif","#ifdef USE_INSTANCING_COLOR","	attribute vec3 instanceColor;","#endif","#ifdef USE_INSTANCING_MORPH","	uniform sampler2D morphTexture;","#endif","attribute vec3 position;","attribute vec3 normal;","attribute vec2 uv;","#ifdef USE_UV1","	attribute vec2 uv1;","#endif","#ifdef USE_UV2","	attribute vec2 uv2;","#endif","#ifdef USE_UV3","	attribute vec2 uv3;","#endif","#ifdef USE_TANGENT","	attribute vec4 tangent;","#endif","#if defined( USE_COLOR_ALPHA )","	attribute vec4 color;","#elif defined( USE_COLOR )","	attribute vec3 color;","#endif","#ifdef USE_SKINNING","	attribute vec4 skinIndex;","	attribute vec4 skinWeight;","#endif",`
`].filter(Qa).join(`
`),v=[Cf(t),"#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,f,t.useFog&&t.fog?"#define USE_FOG":"",t.useFog&&t.fogExp2?"#define FOG_EXP2":"",t.alphaToCoverage?"#define ALPHA_TO_COVERAGE":"",t.map?"#define USE_MAP":"",t.matcap?"#define USE_MATCAP":"",t.envMap?"#define USE_ENVMAP":"",t.envMap?"#define "+h:"",t.envMap?"#define "+l:"",t.envMap?"#define "+u:"",d?"#define CUBEUV_TEXEL_WIDTH "+d.texelWidth:"",d?"#define CUBEUV_TEXEL_HEIGHT "+d.texelHeight:"",d?"#define CUBEUV_MAX_MIP "+d.maxMip+".0":"",t.lightMap?"#define USE_LIGHTMAP":"",t.aoMap?"#define USE_AOMAP":"",t.bumpMap?"#define USE_BUMPMAP":"",t.normalMap?"#define USE_NORMALMAP":"",t.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",t.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",t.emissiveMap?"#define USE_EMISSIVEMAP":"",t.anisotropy?"#define USE_ANISOTROPY":"",t.anisotropyMap?"#define USE_ANISOTROPYMAP":"",t.clearcoat?"#define USE_CLEARCOAT":"",t.clearcoatMap?"#define USE_CLEARCOATMAP":"",t.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",t.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",t.dispersion?"#define USE_DISPERSION":"",t.iridescence?"#define USE_IRIDESCENCE":"",t.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",t.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",t.specularMap?"#define USE_SPECULARMAP":"",t.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",t.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",t.roughnessMap?"#define USE_ROUGHNESSMAP":"",t.metalnessMap?"#define USE_METALNESSMAP":"",t.alphaMap?"#define USE_ALPHAMAP":"",t.alphaTest?"#define USE_ALPHATEST":"",t.alphaHash?"#define USE_ALPHAHASH":"",t.sheen?"#define USE_SHEEN":"",t.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",t.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",t.transmission?"#define USE_TRANSMISSION":"",t.transmissionMap?"#define USE_TRANSMISSIONMAP":"",t.thicknessMap?"#define USE_THICKNESSMAP":"",t.vertexTangents&&t.flatShading===!1?"#define USE_TANGENT":"",t.vertexColors||t.instancingColor||t.batchingColor?"#define USE_COLOR":"",t.vertexAlphas?"#define USE_COLOR_ALPHA":"",t.vertexUv1s?"#define USE_UV1":"",t.vertexUv2s?"#define USE_UV2":"",t.vertexUv3s?"#define USE_UV3":"",t.pointsUvs?"#define USE_POINTS_UV":"",t.gradientMap?"#define USE_GRADIENTMAP":"",t.flatShading?"#define FLAT_SHADED":"",t.doubleSided?"#define DOUBLE_SIDED":"",t.flipSided?"#define FLIP_SIDED":"",t.shadowMapEnabled?"#define USE_SHADOWMAP":"",t.shadowMapEnabled?"#define "+c:"",t.premultipliedAlpha?"#define PREMULTIPLIED_ALPHA":"",t.numLightProbes>0?"#define USE_LIGHT_PROBES":"",t.decodeVideoTexture?"#define DECODE_VIDEO_TEXTURE":"",t.decodeVideoTextureEmissive?"#define DECODE_VIDEO_TEXTURE_EMISSIVE":"",t.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",t.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 viewMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;",t.toneMapping!==Yi?"#define TONE_MAPPING":"",t.toneMapping!==Yi?dt.tonemapping_pars_fragment:"",t.toneMapping!==Yi?xv("toneMapping",t.toneMapping):"",t.dithering?"#define DITHERING":"",t.opaque?"#define OPAQUE":"",dt.colorspace_pars_fragment,vv("linearToOutputTexel",t.outputColorSpace),_v(),t.useDepthPacking?"#define DEPTH_PACKING "+t.depthPacking:"",`
`].filter(Qa).join(`
`)),a=wu(a),a=wf(a,t),a=Af(a,t),o=wu(o),o=wf(o,t),o=Af(o,t),a=Rf(a),o=Rf(o),t.isRawShaderMaterial!==!0&&(x=`#version 300 es
`,m=[p,"#define attribute in","#define varying out","#define texture2D texture"].join(`
`)+`
`+m,v=["#define varying in",t.glslVersion===uu?"":"layout(location = 0) out highp vec4 pc_fragColor;",t.glslVersion===uu?"":"#define gl_FragColor pc_fragColor","#define gl_FragDepthEXT gl_FragDepth","#define texture2D texture","#define textureCube texture","#define texture2DProj textureProj","#define texture2DLodEXT textureLod","#define texture2DProjLodEXT textureProjLod","#define textureCubeLodEXT textureLod","#define texture2DGradEXT textureGrad","#define texture2DProjGradEXT textureProjGrad","#define textureCubeGradEXT textureGrad"].join(`
`)+`
`+v);let _=x+m+a,b=x+v+o,w=Sf(r,r.VERTEX_SHADER,_),P=Sf(r,r.FRAGMENT_SHADER,b);function F(Z){if(i.debug.checkShaderErrors){let O=r.getProgramInfoLog(g)||"",le=r.getShaderInfoLog(w)||"",j=r.getShaderInfoLog(P)||"",$=O.trim(),Q=le.trim(),fe=j.trim(),se=!0,ye=!0;if(r.getProgramParameter(g,r.LINK_STATUS)===!1)if(se=!1,typeof i.debug.onShaderError=="function")i.debug.onShaderError(r,g,w,P);else{let ke=Ef(r,w,"vertex"),Le=Ef(r,P,"fragment");console.error("THREE.WebGLProgram: Shader Error "+r.getError()+" - VALIDATE_STATUS "+r.getProgramParameter(g,r.VALIDATE_STATUS)+`

Material Name: `+Z.name+`
Material Type: `+Z.type+`

Program Info Log: `+$+`
`+ke+`
`+Le)}else $!==""?console.warn("THREE.WebGLProgram: Program Info Log:",$):Q!==""&&fe!==""||(ye=!1);ye&&(Z.diagnostics={runnable:se,programLog:$,vertexShader:{log:Q,prefix:m},fragmentShader:{log:fe,prefix:v}})}r.deleteShader(w),r.deleteShader(P),N=new Ks(r,g),L=(function(O,le){let j={},$=O.getProgramParameter(le,O.ACTIVE_ATTRIBUTES);for(let Q=0;Q<$;Q++){let fe=O.getActiveAttrib(le,Q),se=fe.name,ye=1;fe.type===O.FLOAT_MAT2&&(ye=2),fe.type===O.FLOAT_MAT3&&(ye=3),fe.type===O.FLOAT_MAT4&&(ye=4),j[se]={type:fe.type,location:O.getAttribLocation(le,se),locationSize:ye}}return j})(r,g)}let N,L;r.attachShader(g,w),r.attachShader(g,P),t.index0AttributeName!==void 0?r.bindAttribLocation(g,0,t.index0AttributeName):t.morphTargets===!0&&r.bindAttribLocation(g,0,"position"),r.linkProgram(g),this.getUniforms=function(){return N===void 0&&F(this),N},this.getAttributes=function(){return L===void 0&&F(this),L};let W=t.rendererExtensionParallelShaderCompile===!1;return this.isReady=function(){return W===!1&&(W=r.getProgramParameter(g,37297)),W},this.destroy=function(){n.releaseStatesOfProgram(this),r.deleteProgram(g),this.program=void 0},this.type=t.shaderType,this.name=t.shaderName,this.id=gv++,this.cacheKey=e,this.usedTimes=1,this.program=g,this.vertexShader=w,this.fragmentShader=P,this}var wv=0,Au=class{constructor(){this.shaderCache=new Map,this.materialCache=new Map}update(e){let t=e.vertexShader,n=e.fragmentShader,r=this._getShaderStage(t),s=this._getShaderStage(n),a=this._getShaderCacheForMaterial(e);return a.has(r)===!1&&(a.add(r),r.usedTimes++),a.has(s)===!1&&(a.add(s),s.usedTimes++),this}remove(e){let t=this.materialCache.get(e);for(let n of t)n.usedTimes--,n.usedTimes===0&&this.shaderCache.delete(n.code);return this.materialCache.delete(e),this}getVertexShaderID(e){return this._getShaderStage(e.vertexShader).id}getFragmentShaderID(e){return this._getShaderStage(e.fragmentShader).id}dispose(){this.shaderCache.clear(),this.materialCache.clear()}_getShaderCacheForMaterial(e){let t=this.materialCache,n=t.get(e);return n===void 0&&(n=new Set,t.set(e,n)),n}_getShaderStage(e){let t=this.shaderCache,n=t.get(e);return n===void 0&&(n=new Ru(e),t.set(e,n)),n}},Ru=class{constructor(e){this.id=wv++,this.code=e,this.usedTimes=0}};function Av(i,e,t,n,r,s,a){let o=new Fs,c=new Au,h=new Set,l=[],u=r.logarithmicDepthBuffer,d=r.vertexTextures,p=r.precision,f={MeshDepthMaterial:"depth",MeshDistanceMaterial:"distanceRGBA",MeshNormalMaterial:"normal",MeshBasicMaterial:"basic",MeshLambertMaterial:"lambert",MeshPhongMaterial:"phong",MeshToonMaterial:"toon",MeshStandardMaterial:"physical",MeshPhysicalMaterial:"physical",MeshMatcapMaterial:"matcap",LineBasicMaterial:"basic",LineDashedMaterial:"dashed",PointsMaterial:"points",ShadowMaterial:"shadow",SpriteMaterial:"sprite"};function g(m){return h.add(m),m===0?"uv":`uv${m}`}return{getParameters:function(m,v,x,_,b){let w=_.fog,P=b.geometry,F=m.isMeshStandardMaterial?_.environment:null,N=(m.isMeshStandardMaterial?t:e).get(m.envMap||F),L=N&&N.mapping===Ya?N.image.height:null,W=f[m.type];m.precision!==null&&(p=r.getMaxPrecision(m.precision),p!==m.precision&&console.warn("THREE.WebGLProgram.getParameters:",m.precision,"not supported, using",p,"instead."));let Z=P.morphAttributes.position||P.morphAttributes.normal||P.morphAttributes.color,O=Z!==void 0?Z.length:0,le,j,$,Q,fe=0;if(P.morphAttributes.position!==void 0&&(fe=1),P.morphAttributes.normal!==void 0&&(fe=2),P.morphAttributes.color!==void 0&&(fe=3),W){let Ut=wi[W];le=Ut.vertexShader,j=Ut.fragmentShader}else le=m.vertexShader,j=m.fragmentShader,c.update(m),$=c.getVertexShaderID(m),Q=c.getFragmentShaderID(m);let se=i.getRenderTarget(),ye=i.state.buffers.depth.getReversed(),ke=b.isInstancedMesh===!0,Le=b.isBatchedMesh===!0,De=!!m.map,ce=!!m.matcap,ue=!!N,ae=!!m.aoMap,Oe=!!m.lightMap,Ze=!!m.bumpMap,C=!!m.normalMap,A=!!m.displacementMap,z=!!m.emissiveMap,k=!!m.metalnessMap,T=!!m.roughnessMap,I=m.anisotropy>0,H=m.clearcoat>0,B=m.dispersion>0,oe=m.iridescence>0,K=m.sheen>0,te=m.transmission>0,ge=I&&!!m.anisotropyMap,Te=H&&!!m.clearcoatMap,xe=H&&!!m.clearcoatNormalMap,Ie=H&&!!m.clearcoatRoughnessMap,ze=oe&&!!m.iridescenceMap,Ve=oe&&!!m.iridescenceThicknessMap,nt=K&&!!m.sheenColorMap,rt=K&&!!m.sheenRoughnessMap,pt=!!m.specularMap,we=!!m.specularColorMap,je=!!m.specularIntensityMap,$e=te&&!!m.transmissionMap,Ot=te&&!!m.thicknessMap,Ue=!!m.gradientMap,ft=!!m.alphaMap,Je=m.alphaTest>0,st=!!m.alphaHash,wt=!!m.extensions,G=Yi;m.toneMapped&&(se!==null&&se.isXRRenderTarget!==!0||(G=i.toneMapping));let bt={shaderID:W,shaderType:m.type,shaderName:m.name,vertexShader:le,fragmentShader:j,defines:m.defines,customVertexShaderID:$,customFragmentShaderID:Q,isRawShaderMaterial:m.isRawShaderMaterial===!0,glslVersion:m.glslVersion,precision:p,batching:Le,batchingColor:Le&&b._colorsTexture!==null,instancing:ke,instancingColor:ke&&b.instanceColor!==null,instancingMorph:ke&&b.morphTexture!==null,supportsVertexTextures:d,outputColorSpace:se===null?i.outputColorSpace:se.isXRRenderTarget===!0?se.texture.colorSpace:Vr,alphaToCoverage:!!m.alphaToCoverage,map:De,matcap:ce,envMap:ue,envMapMode:ue&&N.mapping,envMapCubeUVHeight:L,aoMap:ae,lightMap:Oe,bumpMap:Ze,normalMap:C,displacementMap:d&&A,emissiveMap:z,normalMapObjectSpace:C&&m.normalMapType===qp,normalMapTangentSpace:C&&m.normalMapType===jp,metalnessMap:k,roughnessMap:T,anisotropy:I,anisotropyMap:ge,clearcoat:H,clearcoatMap:Te,clearcoatNormalMap:xe,clearcoatRoughnessMap:Ie,dispersion:B,iridescence:oe,iridescenceMap:ze,iridescenceThicknessMap:Ve,sheen:K,sheenColorMap:nt,sheenRoughnessMap:rt,specularMap:pt,specularColorMap:we,specularIntensityMap:je,transmission:te,transmissionMap:$e,thicknessMap:Ot,gradientMap:Ue,opaque:m.transparent===!1&&m.blending===Yr&&m.alphaToCoverage===!1,alphaMap:ft,alphaTest:Je,alphaHash:st,combine:m.combine,mapUv:De&&g(m.map.channel),aoMapUv:ae&&g(m.aoMap.channel),lightMapUv:Oe&&g(m.lightMap.channel),bumpMapUv:Ze&&g(m.bumpMap.channel),normalMapUv:C&&g(m.normalMap.channel),displacementMapUv:A&&g(m.displacementMap.channel),emissiveMapUv:z&&g(m.emissiveMap.channel),metalnessMapUv:k&&g(m.metalnessMap.channel),roughnessMapUv:T&&g(m.roughnessMap.channel),anisotropyMapUv:ge&&g(m.anisotropyMap.channel),clearcoatMapUv:Te&&g(m.clearcoatMap.channel),clearcoatNormalMapUv:xe&&g(m.clearcoatNormalMap.channel),clearcoatRoughnessMapUv:Ie&&g(m.clearcoatRoughnessMap.channel),iridescenceMapUv:ze&&g(m.iridescenceMap.channel),iridescenceThicknessMapUv:Ve&&g(m.iridescenceThicknessMap.channel),sheenColorMapUv:nt&&g(m.sheenColorMap.channel),sheenRoughnessMapUv:rt&&g(m.sheenRoughnessMap.channel),specularMapUv:pt&&g(m.specularMap.channel),specularColorMapUv:we&&g(m.specularColorMap.channel),specularIntensityMapUv:je&&g(m.specularIntensityMap.channel),transmissionMapUv:$e&&g(m.transmissionMap.channel),thicknessMapUv:Ot&&g(m.thicknessMap.channel),alphaMapUv:ft&&g(m.alphaMap.channel),vertexTangents:!!P.attributes.tangent&&(C||I),vertexColors:m.vertexColors,vertexAlphas:m.vertexColors===!0&&!!P.attributes.color&&P.attributes.color.itemSize===4,pointsUvs:b.isPoints===!0&&!!P.attributes.uv&&(De||ft),fog:!!w,useFog:m.fog===!0,fogExp2:!!w&&w.isFogExp2,flatShading:m.flatShading===!0&&m.wireframe===!1,sizeAttenuation:m.sizeAttenuation===!0,logarithmicDepthBuffer:u,reversedDepthBuffer:ye,skinning:b.isSkinnedMesh===!0,morphTargets:P.morphAttributes.position!==void 0,morphNormals:P.morphAttributes.normal!==void 0,morphColors:P.morphAttributes.color!==void 0,morphTargetsCount:O,morphTextureStride:fe,numDirLights:v.directional.length,numPointLights:v.point.length,numSpotLights:v.spot.length,numSpotLightMaps:v.spotLightMap.length,numRectAreaLights:v.rectArea.length,numHemiLights:v.hemi.length,numDirLightShadows:v.directionalShadowMap.length,numPointLightShadows:v.pointShadowMap.length,numSpotLightShadows:v.spotShadowMap.length,numSpotLightShadowsWithMaps:v.numSpotLightShadowsWithMaps,numLightProbes:v.numLightProbes,numClippingPlanes:a.numPlanes,numClipIntersection:a.numIntersection,dithering:m.dithering,shadowMapEnabled:i.shadowMap.enabled&&x.length>0,shadowMapType:i.shadowMap.type,toneMapping:G,decodeVideoTexture:De&&m.map.isVideoTexture===!0&&gt.getTransfer(m.map.colorSpace)===yt,decodeVideoTextureEmissive:z&&m.emissiveMap.isVideoTexture===!0&&gt.getTransfer(m.emissiveMap.colorSpace)===yt,premultipliedAlpha:m.premultipliedAlpha,doubleSided:m.side===Dt,flipSided:m.side===Xt,useDepthPacking:m.depthPacking>=0,depthPacking:m.depthPacking||0,index0AttributeName:m.index0AttributeName,extensionClipCullDistance:wt&&m.extensions.clipCullDistance===!0&&n.has("WEBGL_clip_cull_distance"),extensionMultiDraw:(wt&&m.extensions.multiDraw===!0||Le)&&n.has("WEBGL_multi_draw"),rendererExtensionParallelShaderCompile:n.has("KHR_parallel_shader_compile"),customProgramCacheKey:m.customProgramCacheKey()};return bt.vertexUv1s=h.has(1),bt.vertexUv2s=h.has(2),bt.vertexUv3s=h.has(3),h.clear(),bt},getProgramCacheKey:function(m){let v=[];if(m.shaderID?v.push(m.shaderID):(v.push(m.customVertexShaderID),v.push(m.customFragmentShaderID)),m.defines!==void 0)for(let x in m.defines)v.push(x),v.push(m.defines[x]);return m.isRawShaderMaterial===!1&&((function(x,_){x.push(_.precision),x.push(_.outputColorSpace),x.push(_.envMapMode),x.push(_.envMapCubeUVHeight),x.push(_.mapUv),x.push(_.alphaMapUv),x.push(_.lightMapUv),x.push(_.aoMapUv),x.push(_.bumpMapUv),x.push(_.normalMapUv),x.push(_.displacementMapUv),x.push(_.emissiveMapUv),x.push(_.metalnessMapUv),x.push(_.roughnessMapUv),x.push(_.anisotropyMapUv),x.push(_.clearcoatMapUv),x.push(_.clearcoatNormalMapUv),x.push(_.clearcoatRoughnessMapUv),x.push(_.iridescenceMapUv),x.push(_.iridescenceThicknessMapUv),x.push(_.sheenColorMapUv),x.push(_.sheenRoughnessMapUv),x.push(_.specularMapUv),x.push(_.specularColorMapUv),x.push(_.specularIntensityMapUv),x.push(_.transmissionMapUv),x.push(_.thicknessMapUv),x.push(_.combine),x.push(_.fogExp2),x.push(_.sizeAttenuation),x.push(_.morphTargetsCount),x.push(_.morphAttributeCount),x.push(_.numDirLights),x.push(_.numPointLights),x.push(_.numSpotLights),x.push(_.numSpotLightMaps),x.push(_.numHemiLights),x.push(_.numRectAreaLights),x.push(_.numDirLightShadows),x.push(_.numPointLightShadows),x.push(_.numSpotLightShadows),x.push(_.numSpotLightShadowsWithMaps),x.push(_.numLightProbes),x.push(_.shadowMapType),x.push(_.toneMapping),x.push(_.numClippingPlanes),x.push(_.numClipIntersection),x.push(_.depthPacking)})(v,m),(function(x,_){o.disableAll(),_.supportsVertexTextures&&o.enable(0),_.instancing&&o.enable(1),_.instancingColor&&o.enable(2),_.instancingMorph&&o.enable(3),_.matcap&&o.enable(4),_.envMap&&o.enable(5),_.normalMapObjectSpace&&o.enable(6),_.normalMapTangentSpace&&o.enable(7),_.clearcoat&&o.enable(8),_.iridescence&&o.enable(9),_.alphaTest&&o.enable(10),_.vertexColors&&o.enable(11),_.vertexAlphas&&o.enable(12),_.vertexUv1s&&o.enable(13),_.vertexUv2s&&o.enable(14),_.vertexUv3s&&o.enable(15),_.vertexTangents&&o.enable(16),_.anisotropy&&o.enable(17),_.alphaHash&&o.enable(18),_.batching&&o.enable(19),_.dispersion&&o.enable(20),_.batchingColor&&o.enable(21),_.gradientMap&&o.enable(22),x.push(o.mask),o.disableAll(),_.fog&&o.enable(0),_.useFog&&o.enable(1),_.flatShading&&o.enable(2),_.logarithmicDepthBuffer&&o.enable(3),_.reversedDepthBuffer&&o.enable(4),_.skinning&&o.enable(5),_.morphTargets&&o.enable(6),_.morphNormals&&o.enable(7),_.morphColors&&o.enable(8),_.premultipliedAlpha&&o.enable(9),_.shadowMapEnabled&&o.enable(10),_.doubleSided&&o.enable(11),_.flipSided&&o.enable(12),_.useDepthPacking&&o.enable(13),_.dithering&&o.enable(14),_.transmission&&o.enable(15),_.sheen&&o.enable(16),_.opaque&&o.enable(17),_.pointsUvs&&o.enable(18),_.decodeVideoTexture&&o.enable(19),_.decodeVideoTextureEmissive&&o.enable(20),_.alphaToCoverage&&o.enable(21),x.push(o.mask)})(v,m),v.push(i.outputColorSpace)),v.push(m.customProgramCacheKey),v.join()},getUniforms:function(m){let v=f[m.type],x;if(v){let _=wi[v];x=sf.clone(_.uniforms)}else x=m.uniforms;return x},acquireProgram:function(m,v){let x;for(let _=0,b=l.length;_<b;_++){let w=l[_];if(w.cacheKey===v){x=w,++x.usedTimes;break}}return x===void 0&&(x=new Ev(i,v,m,s),l.push(x)),x},releaseProgram:function(m){if(--m.usedTimes===0){let v=l.indexOf(m);l[v]=l[l.length-1],l.pop(),m.destroy()}},releaseShaderCache:function(m){c.remove(m)},programs:l,dispose:function(){c.dispose()}}}function Rv(){let i=new WeakMap;return{has:function(e){return i.has(e)},get:function(e){let t=i.get(e);return t===void 0&&(t={},i.set(e,t)),t},remove:function(e){i.delete(e)},update:function(e,t,n){i.get(e)[t]=n},dispose:function(){i=new WeakMap}}}function Cv(i,e){return i.groupOrder!==e.groupOrder?i.groupOrder-e.groupOrder:i.renderOrder!==e.renderOrder?i.renderOrder-e.renderOrder:i.material.id!==e.material.id?i.material.id-e.material.id:i.z!==e.z?i.z-e.z:i.id-e.id}function Pf(i,e){return i.groupOrder!==e.groupOrder?i.groupOrder-e.groupOrder:i.renderOrder!==e.renderOrder?i.renderOrder-e.renderOrder:i.z!==e.z?e.z-i.z:i.id-e.id}function If(){let i=[],e=0,t=[],n=[],r=[];function s(a,o,c,h,l,u){let d=i[e];return d===void 0?(d={id:a.id,object:a,geometry:o,material:c,groupOrder:h,renderOrder:a.renderOrder,z:l,group:u},i[e]=d):(d.id=a.id,d.object=a,d.geometry=o,d.material=c,d.groupOrder=h,d.renderOrder=a.renderOrder,d.z=l,d.group=u),e++,d}return{opaque:t,transmissive:n,transparent:r,init:function(){e=0,t.length=0,n.length=0,r.length=0},push:function(a,o,c,h,l,u){let d=s(a,o,c,h,l,u);c.transmission>0?n.push(d):c.transparent===!0?r.push(d):t.push(d)},unshift:function(a,o,c,h,l,u){let d=s(a,o,c,h,l,u);c.transmission>0?n.unshift(d):c.transparent===!0?r.unshift(d):t.unshift(d)},finish:function(){for(let a=e,o=i.length;a<o;a++){let c=i[a];if(c.id===null)break;c.id=null,c.object=null,c.geometry=null,c.material=null,c.group=null}},sort:function(a,o){t.length>1&&t.sort(a||Cv),n.length>1&&n.sort(o||Pf),r.length>1&&r.sort(o||Pf)}}}function Pv(){let i=new WeakMap;return{get:function(e,t){let n=i.get(e),r;return n===void 0?(r=new If,i.set(e,[r])):t>=n.length?(r=new If,n.push(r)):r=n[t],r},dispose:function(){i=new WeakMap}}}function Iv(){let i={};return{get:function(e){if(i[e.id]!==void 0)return i[e.id];let t;switch(e.type){case"DirectionalLight":t={direction:new R,color:new Ge};break;case"SpotLight":t={position:new R,direction:new R,color:new Ge,distance:0,coneCos:0,penumbraCos:0,decay:0};break;case"PointLight":t={position:new R,color:new Ge,distance:0,decay:0};break;case"HemisphereLight":t={direction:new R,skyColor:new Ge,groundColor:new Ge};break;case"RectAreaLight":t={color:new Ge,position:new R,halfWidth:new R,halfHeight:new R}}return i[e.id]=t,t}}}var Lv=0;function Dv(i,e){return(e.castShadow?2:0)-(i.castShadow?2:0)+(e.map?1:0)-(i.map?1:0)}function Uv(i){let e=new Iv,t=(function(){let o={};return{get:function(c){if(o[c.id]!==void 0)return o[c.id];let h;switch(c.type){case"DirectionalLight":case"SpotLight":h={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new me};break;case"PointLight":h={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new me,shadowCameraNear:1,shadowCameraFar:1e3}}return o[c.id]=h,h}}})(),n={version:0,hash:{directionalLength:-1,pointLength:-1,spotLength:-1,rectAreaLength:-1,hemiLength:-1,numDirectionalShadows:-1,numPointShadows:-1,numSpotShadows:-1,numSpotMaps:-1,numLightProbes:-1},ambient:[0,0,0],probe:[],directional:[],directionalShadow:[],directionalShadowMap:[],directionalShadowMatrix:[],spot:[],spotLightMap:[],spotShadow:[],spotShadowMap:[],spotLightMatrix:[],rectArea:[],rectAreaLTC1:null,rectAreaLTC2:null,point:[],pointShadow:[],pointShadowMap:[],pointShadowMatrix:[],hemi:[],numSpotLightShadowsWithMaps:0,numLightProbes:0};for(let o=0;o<9;o++)n.probe.push(new R);let r=new R,s=new Ye,a=new Ye;return{setup:function(o){let c=0,h=0,l=0;for(let F=0;F<9;F++)n.probe[F].set(0,0,0);let u=0,d=0,p=0,f=0,g=0,m=0,v=0,x=0,_=0,b=0,w=0;o.sort(Dv);for(let F=0,N=o.length;F<N;F++){let L=o[F],W=L.color,Z=L.intensity,O=L.distance,le=L.shadow&&L.shadow.map?L.shadow.map.texture:null;if(L.isAmbientLight)c+=W.r*Z,h+=W.g*Z,l+=W.b*Z;else if(L.isLightProbe){for(let j=0;j<9;j++)n.probe[j].addScaledVector(L.sh.coefficients[j],Z);w++}else if(L.isDirectionalLight){let j=e.get(L);if(j.color.copy(L.color).multiplyScalar(L.intensity),L.castShadow){let $=L.shadow,Q=t.get(L);Q.shadowIntensity=$.intensity,Q.shadowBias=$.bias,Q.shadowNormalBias=$.normalBias,Q.shadowRadius=$.radius,Q.shadowMapSize=$.mapSize,n.directionalShadow[u]=Q,n.directionalShadowMap[u]=le,n.directionalShadowMatrix[u]=L.shadow.matrix,m++}n.directional[u]=j,u++}else if(L.isSpotLight){let j=e.get(L);j.position.setFromMatrixPosition(L.matrixWorld),j.color.copy(W).multiplyScalar(Z),j.distance=O,j.coneCos=Math.cos(L.angle),j.penumbraCos=Math.cos(L.angle*(1-L.penumbra)),j.decay=L.decay,n.spot[p]=j;let $=L.shadow;if(L.map&&(n.spotLightMap[_]=L.map,_++,$.updateMatrices(L),L.castShadow&&b++),n.spotLightMatrix[p]=$.matrix,L.castShadow){let Q=t.get(L);Q.shadowIntensity=$.intensity,Q.shadowBias=$.bias,Q.shadowNormalBias=$.normalBias,Q.shadowRadius=$.radius,Q.shadowMapSize=$.mapSize,n.spotShadow[p]=Q,n.spotShadowMap[p]=le,x++}p++}else if(L.isRectAreaLight){let j=e.get(L);j.color.copy(W).multiplyScalar(Z),j.halfWidth.set(.5*L.width,0,0),j.halfHeight.set(0,.5*L.height,0),n.rectArea[f]=j,f++}else if(L.isPointLight){let j=e.get(L);if(j.color.copy(L.color).multiplyScalar(L.intensity),j.distance=L.distance,j.decay=L.decay,L.castShadow){let $=L.shadow,Q=t.get(L);Q.shadowIntensity=$.intensity,Q.shadowBias=$.bias,Q.shadowNormalBias=$.normalBias,Q.shadowRadius=$.radius,Q.shadowMapSize=$.mapSize,Q.shadowCameraNear=$.camera.near,Q.shadowCameraFar=$.camera.far,n.pointShadow[d]=Q,n.pointShadowMap[d]=le,n.pointShadowMatrix[d]=L.shadow.matrix,v++}n.point[d]=j,d++}else if(L.isHemisphereLight){let j=e.get(L);j.skyColor.copy(L.color).multiplyScalar(Z),j.groundColor.copy(L.groundColor).multiplyScalar(Z),n.hemi[g]=j,g++}}f>0&&(i.has("OES_texture_float_linear")===!0?(n.rectAreaLTC1=Ae.LTC_FLOAT_1,n.rectAreaLTC2=Ae.LTC_FLOAT_2):(n.rectAreaLTC1=Ae.LTC_HALF_1,n.rectAreaLTC2=Ae.LTC_HALF_2)),n.ambient[0]=c,n.ambient[1]=h,n.ambient[2]=l;let P=n.hash;P.directionalLength===u&&P.pointLength===d&&P.spotLength===p&&P.rectAreaLength===f&&P.hemiLength===g&&P.numDirectionalShadows===m&&P.numPointShadows===v&&P.numSpotShadows===x&&P.numSpotMaps===_&&P.numLightProbes===w||(n.directional.length=u,n.spot.length=p,n.rectArea.length=f,n.point.length=d,n.hemi.length=g,n.directionalShadow.length=m,n.directionalShadowMap.length=m,n.pointShadow.length=v,n.pointShadowMap.length=v,n.spotShadow.length=x,n.spotShadowMap.length=x,n.directionalShadowMatrix.length=m,n.pointShadowMatrix.length=v,n.spotLightMatrix.length=x+_-b,n.spotLightMap.length=_,n.numSpotLightShadowsWithMaps=b,n.numLightProbes=w,P.directionalLength=u,P.pointLength=d,P.spotLength=p,P.rectAreaLength=f,P.hemiLength=g,P.numDirectionalShadows=m,P.numPointShadows=v,P.numSpotShadows=x,P.numSpotMaps=_,P.numLightProbes=w,n.version=Lv++)},setupView:function(o,c){let h=0,l=0,u=0,d=0,p=0,f=c.matrixWorldInverse;for(let g=0,m=o.length;g<m;g++){let v=o[g];if(v.isDirectionalLight){let x=n.directional[h];x.direction.setFromMatrixPosition(v.matrixWorld),r.setFromMatrixPosition(v.target.matrixWorld),x.direction.sub(r),x.direction.transformDirection(f),h++}else if(v.isSpotLight){let x=n.spot[u];x.position.setFromMatrixPosition(v.matrixWorld),x.position.applyMatrix4(f),x.direction.setFromMatrixPosition(v.matrixWorld),r.setFromMatrixPosition(v.target.matrixWorld),x.direction.sub(r),x.direction.transformDirection(f),u++}else if(v.isRectAreaLight){let x=n.rectArea[d];x.position.setFromMatrixPosition(v.matrixWorld),x.position.applyMatrix4(f),a.identity(),s.copy(v.matrixWorld),s.premultiply(f),a.extractRotation(s),x.halfWidth.set(.5*v.width,0,0),x.halfHeight.set(0,.5*v.height,0),x.halfWidth.applyMatrix4(a),x.halfHeight.applyMatrix4(a),d++}else if(v.isPointLight){let x=n.point[l];x.position.setFromMatrixPosition(v.matrixWorld),x.position.applyMatrix4(f),l++}else if(v.isHemisphereLight){let x=n.hemi[p];x.direction.setFromMatrixPosition(v.matrixWorld),x.direction.transformDirection(f),p++}}},state:n}}function Lf(i){let e=new Uv(i),t=[],n=[],r={lightsArray:t,shadowsArray:n,camera:null,lights:e,transmissionRenderTarget:{}};return{init:function(s){r.camera=s,t.length=0,n.length=0},state:r,setupLights:function(){e.setup(t)},setupLightsView:function(s){e.setupView(t,s)},pushLight:function(s){t.push(s)},pushShadow:function(s){n.push(s)}}}function Nv(i){let e=new WeakMap;return{get:function(t,n=0){let r=e.get(t),s;return r===void 0?(s=new Lf(i),e.set(t,[s])):n>=r.length?(s=new Lf(i),r.push(s)):s=r[n],s},dispose:function(){e=new WeakMap}}}function Fv(i,e,t){let n=new _r,r=new me,s=new me,a=new Mt,o=new bl({depthPacking:Xp}),c=new Sl,h={},l=t.maxTextureSize,u={[ii]:Xt,[Xt]:ii,[Dt]:Dt},d=new Et({defines:{VSM_SAMPLES:8},uniforms:{shadow_pass:{value:null},resolution:{value:new me},radius:{value:4}},vertexShader:`void main() {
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
}`}),p=d.clone();p.defines.HORIZONTAL_PASS=1;let f=new ht;f.setAttribute("position",new ot(new Float32Array([-1,-1,.5,3,-1,.5,-1,3,.5]),3));let g=new tt(f,d),m=this;this.enabled=!1,this.autoUpdate=!0,this.needsUpdate=!1,this.type=Eh;let v=this.type;function x(P,F){let N=e.update(g);d.defines.VSM_SAMPLES!==P.blurSamples&&(d.defines.VSM_SAMPLES=P.blurSamples,p.defines.VSM_SAMPLES=P.blurSamples,d.needsUpdate=!0,p.needsUpdate=!0),P.mapPass===null&&(P.mapPass=new dn(r.x,r.y)),d.uniforms.shadow_pass.value=P.map.texture,d.uniforms.resolution.value=P.mapSize,d.uniforms.radius.value=P.radius,i.setRenderTarget(P.mapPass),i.clear(),i.renderBufferDirect(F,null,N,d,g,null),p.uniforms.shadow_pass.value=P.mapPass.texture,p.uniforms.resolution.value=P.mapSize,p.uniforms.radius.value=P.radius,i.setRenderTarget(P.map),i.clear(),i.renderBufferDirect(F,null,N,p,g,null)}function _(P,F,N,L){let W=null,Z=N.isPointLight===!0?P.customDistanceMaterial:P.customDepthMaterial;if(Z!==void 0)W=Z;else if(W=N.isPointLight===!0?c:o,i.localClippingEnabled&&F.clipShadows===!0&&Array.isArray(F.clippingPlanes)&&F.clippingPlanes.length!==0||F.displacementMap&&F.displacementScale!==0||F.alphaMap&&F.alphaTest>0||F.map&&F.alphaTest>0||F.alphaToCoverage===!0){let O=W.uuid,le=F.uuid,j=h[O];j===void 0&&(j={},h[O]=j);let $=j[le];$===void 0&&($=W.clone(),j[le]=$,F.addEventListener("dispose",w)),W=$}return W.visible=F.visible,W.wireframe=F.wireframe,W.side=L===Si?F.shadowSide!==null?F.shadowSide:F.side:F.shadowSide!==null?F.shadowSide:u[F.side],W.alphaMap=F.alphaMap,W.alphaTest=F.alphaToCoverage===!0?.5:F.alphaTest,W.map=F.map,W.clipShadows=F.clipShadows,W.clippingPlanes=F.clippingPlanes,W.clipIntersection=F.clipIntersection,W.displacementMap=F.displacementMap,W.displacementScale=F.displacementScale,W.displacementBias=F.displacementBias,W.wireframeLinewidth=F.wireframeLinewidth,W.linewidth=F.linewidth,N.isPointLight===!0&&W.isMeshDistanceMaterial===!0&&(i.properties.get(W).light=N),W}function b(P,F,N,L,W){if(P.visible===!1)return;if(P.layers.test(F.layers)&&(P.isMesh||P.isLine||P.isPoints)&&(P.castShadow||P.receiveShadow&&W===Si)&&(!P.frustumCulled||n.intersectsObject(P))){P.modelViewMatrix.multiplyMatrices(N.matrixWorldInverse,P.matrixWorld);let O=e.update(P),le=P.material;if(Array.isArray(le)){let j=O.groups;for(let $=0,Q=j.length;$<Q;$++){let fe=j[$],se=le[fe.materialIndex];if(se&&se.visible){let ye=_(P,se,L,W);P.onBeforeShadow(i,P,F,N,O,ye,fe),i.renderBufferDirect(N,null,O,ye,P,fe),P.onAfterShadow(i,P,F,N,O,ye,fe)}}}else if(le.visible){let j=_(P,le,L,W);P.onBeforeShadow(i,P,F,N,O,j,null),i.renderBufferDirect(N,null,O,j,P,null),P.onAfterShadow(i,P,F,N,O,j,null)}}let Z=P.children;for(let O=0,le=Z.length;O<le;O++)b(Z[O],F,N,L,W)}function w(P){P.target.removeEventListener("dispose",w);for(let F in h){let N=h[F],L=P.target.uuid;L in N&&(N[L].dispose(),delete N[L])}}this.render=function(P,F,N){if(m.enabled===!1||m.autoUpdate===!1&&m.needsUpdate===!1||P.length===0)return;let L=i.getRenderTarget(),W=i.getActiveCubeFace(),Z=i.getActiveMipmapLevel(),O=i.state;O.setBlending(Ti),O.buffers.depth.getReversed()===!0?O.buffers.color.setClear(0,0,0,0):O.buffers.color.setClear(1,1,1,1),O.buffers.depth.setTest(!0),O.setScissorTest(!1);let le=v!==Si&&this.type===Si,j=v===Si&&this.type!==Si;for(let $=0,Q=P.length;$<Q;$++){let fe=P[$],se=fe.shadow;if(se===void 0){console.warn("THREE.WebGLShadowMap:",fe,"has no shadow.");continue}if(se.autoUpdate===!1&&se.needsUpdate===!1)continue;r.copy(se.mapSize);let ye=se.getFrameExtents();if(r.multiply(ye),s.copy(se.mapSize),(r.x>l||r.y>l)&&(r.x>l&&(s.x=Math.floor(l/ye.x),r.x=s.x*ye.x,se.mapSize.x=s.x),r.y>l&&(s.y=Math.floor(l/ye.y),r.y=s.y*ye.y,se.mapSize.y=s.y)),se.map===null||le===!0||j===!0){let Le=this.type!==Si?{minFilter:yi,magFilter:yi}:{};se.map!==null&&se.map.dispose(),se.map=new dn(r.x,r.y,Le),se.map.texture.name=fe.name+".shadowMap",se.camera.updateProjectionMatrix()}i.setRenderTarget(se.map),i.clear();let ke=se.getViewportCount();for(let Le=0;Le<ke;Le++){let De=se.getViewport(Le);a.set(s.x*De.x,s.y*De.y,s.x*De.z,s.y*De.w),O.viewport(a),se.updateMatrices(fe,Le),n=se.getFrustum(),b(F,N,se.camera,fe,this.type)}se.isPointLightShadow!==!0&&this.type===Si&&x(se,N),se.needsUpdate=!1}v=this.type,m.needsUpdate=!1,i.setRenderTarget(L,W,Z)}}var Bv={[Ul]:Nl,[Fl]:zl,[Bl]:kl,[qa]:Ol,[Nl]:Ul,[zl]:Fl,[kl]:Bl,[Ol]:qa};function Ov(i,e){let t=new function(){let T=!1,I=new Mt,H=null,B=new Mt(0,0,0,0);return{setMask:function(oe){H===oe||T||(i.colorMask(oe,oe,oe,oe),H=oe)},setLocked:function(oe){T=oe},setClear:function(oe,K,te,ge,Te){Te===!0&&(oe*=ge,K*=ge,te*=ge),I.set(oe,K,te,ge),B.equals(I)===!1&&(i.clearColor(oe,K,te,ge),B.copy(I))},reset:function(){T=!1,H=null,B.set(-1,0,0,0)}}},n=new function(){let T=!1,I=!1,H=null,B=null,oe=null;return{setReversed:function(K){if(I!==K){let te=e.get("EXT_clip_control");K?te.clipControlEXT(te.LOWER_LEFT_EXT,te.ZERO_TO_ONE_EXT):te.clipControlEXT(te.LOWER_LEFT_EXT,te.NEGATIVE_ONE_TO_ONE_EXT),I=K;let ge=oe;oe=null,this.setClear(ge)}},getReversed:function(){return I},setTest:function(K){K?ue(i.DEPTH_TEST):ae(i.DEPTH_TEST)},setMask:function(K){H===K||T||(i.depthMask(K),H=K)},setFunc:function(K){if(I&&(K=Bv[K]),B!==K){switch(K){case Ul:i.depthFunc(i.NEVER);break;case Nl:i.depthFunc(i.ALWAYS);break;case Fl:i.depthFunc(i.LESS);break;case qa:i.depthFunc(i.LEQUAL);break;case Bl:i.depthFunc(i.EQUAL);break;case Ol:i.depthFunc(i.GEQUAL);break;case zl:i.depthFunc(i.GREATER);break;case kl:i.depthFunc(i.NOTEQUAL);break;default:i.depthFunc(i.LEQUAL)}B=K}},setLocked:function(K){T=K},setClear:function(K){oe!==K&&(I&&(K=1-K),i.clearDepth(K),oe=K)},reset:function(){T=!1,H=null,B=null,oe=null,I=!1}}},r=new function(){let T=!1,I=null,H=null,B=null,oe=null,K=null,te=null,ge=null,Te=null;return{setTest:function(xe){T||(xe?ue(i.STENCIL_TEST):ae(i.STENCIL_TEST))},setMask:function(xe){I===xe||T||(i.stencilMask(xe),I=xe)},setFunc:function(xe,Ie,ze){H===xe&&B===Ie&&oe===ze||(i.stencilFunc(xe,Ie,ze),H=xe,B=Ie,oe=ze)},setOp:function(xe,Ie,ze){K===xe&&te===Ie&&ge===ze||(i.stencilOp(xe,Ie,ze),K=xe,te=Ie,ge=ze)},setLocked:function(xe){T=xe},setClear:function(xe){Te!==xe&&(i.clearStencil(xe),Te=xe)},reset:function(){T=!1,I=null,H=null,B=null,oe=null,K=null,te=null,ge=null,Te=null}}},s=new WeakMap,a=new WeakMap,o={},c={},h=new WeakMap,l=[],u=null,d=!1,p=null,f=null,g=null,m=null,v=null,x=null,_=null,b=new Ge(0,0,0),w=0,P=!1,F=null,N=null,L=null,W=null,Z=null,O=i.getParameter(i.MAX_COMBINED_TEXTURE_IMAGE_UNITS),le=!1,j=0,$=i.getParameter(i.VERSION);$.indexOf("WebGL")!==-1?(j=parseFloat(/^WebGL (\d)/.exec($)[1]),le=j>=1):$.indexOf("OpenGL ES")!==-1&&(j=parseFloat(/^OpenGL ES (\d)/.exec($)[1]),le=j>=2);let Q=null,fe={},se=i.getParameter(i.SCISSOR_BOX),ye=i.getParameter(i.VIEWPORT),ke=new Mt().fromArray(se),Le=new Mt().fromArray(ye);function De(T,I,H,B){let oe=new Uint8Array(4),K=i.createTexture();i.bindTexture(T,K),i.texParameteri(T,i.TEXTURE_MIN_FILTER,i.NEAREST),i.texParameteri(T,i.TEXTURE_MAG_FILTER,i.NEAREST);for(let te=0;te<H;te++)T===i.TEXTURE_3D||T===i.TEXTURE_2D_ARRAY?i.texImage3D(I,0,i.RGBA,1,1,B,0,i.RGBA,i.UNSIGNED_BYTE,oe):i.texImage2D(I+te,0,i.RGBA,1,1,0,i.RGBA,i.UNSIGNED_BYTE,oe);return K}let ce={};function ue(T){o[T]!==!0&&(i.enable(T),o[T]=!0)}function ae(T){o[T]!==!1&&(i.disable(T),o[T]=!1)}ce[i.TEXTURE_2D]=De(i.TEXTURE_2D,i.TEXTURE_2D,1),ce[i.TEXTURE_CUBE_MAP]=De(i.TEXTURE_CUBE_MAP,i.TEXTURE_CUBE_MAP_POSITIVE_X,6),ce[i.TEXTURE_2D_ARRAY]=De(i.TEXTURE_2D_ARRAY,i.TEXTURE_2D_ARRAY,1,1),ce[i.TEXTURE_3D]=De(i.TEXTURE_3D,i.TEXTURE_3D,1,1),t.setClear(0,0,0,1),n.setClear(1),r.setClear(0),ue(i.DEPTH_TEST),n.setFunc(qa),A(!1),z(Th),ue(i.CULL_FACE),C(Ti);let Oe={[Xs]:i.FUNC_ADD,[pp]:i.FUNC_SUBTRACT,[fp]:i.FUNC_REVERSE_SUBTRACT};Oe[mp]=i.MIN,Oe[gp]=i.MAX;let Ze={[vp]:i.ZERO,[xp]:i.ONE,[_p]:i.SRC_COLOR,[Mp]:i.SRC_ALPHA,[Ap]:i.SRC_ALPHA_SATURATE,[Ep]:i.DST_COLOR,[Sp]:i.DST_ALPHA,[yp]:i.ONE_MINUS_SRC_COLOR,[bp]:i.ONE_MINUS_SRC_ALPHA,[wp]:i.ONE_MINUS_DST_COLOR,[Tp]:i.ONE_MINUS_DST_ALPHA,[Rp]:i.CONSTANT_COLOR,[Cp]:i.ONE_MINUS_CONSTANT_COLOR,[Pp]:i.CONSTANT_ALPHA,[Ip]:i.ONE_MINUS_CONSTANT_ALPHA};function C(T,I,H,B,oe,K,te,ge,Te,xe){if(T!==Ti){if(d===!1&&(ue(i.BLEND),d=!0),T===dp)oe=oe||I,K=K||H,te=te||B,I===f&&oe===v||(i.blendEquationSeparate(Oe[I],Oe[oe]),f=I,v=oe),H===g&&B===m&&K===x&&te===_||(i.blendFuncSeparate(Ze[H],Ze[B],Ze[K],Ze[te]),g=H,m=B,x=K,_=te),ge.equals(b)!==!1&&Te===w||(i.blendColor(ge.r,ge.g,ge.b,Te),b.copy(ge),w=Te),p=T,P=!1;else if(T!==p||xe!==P){if(f===Xs&&v===Xs||(i.blendEquation(i.FUNC_ADD),f=Xs,v=Xs),xe)switch(T){case Yr:i.blendFuncSeparate(i.ONE,i.ONE_MINUS_SRC_ALPHA,i.ONE,i.ONE_MINUS_SRC_ALPHA);break;case Rn:i.blendFunc(i.ONE,i.ONE);break;case wh:i.blendFuncSeparate(i.ZERO,i.ONE_MINUS_SRC_COLOR,i.ZERO,i.ONE);break;case Ah:i.blendFuncSeparate(i.DST_COLOR,i.ONE_MINUS_SRC_ALPHA,i.ZERO,i.ONE);break;default:console.error("THREE.WebGLState: Invalid blending: ",T)}else switch(T){case Yr:i.blendFuncSeparate(i.SRC_ALPHA,i.ONE_MINUS_SRC_ALPHA,i.ONE,i.ONE_MINUS_SRC_ALPHA);break;case Rn:i.blendFuncSeparate(i.SRC_ALPHA,i.ONE,i.ONE,i.ONE);break;case wh:console.error("THREE.WebGLState: SubtractiveBlending requires material.premultipliedAlpha = true");break;case Ah:console.error("THREE.WebGLState: MultiplyBlending requires material.premultipliedAlpha = true");break;default:console.error("THREE.WebGLState: Invalid blending: ",T)}g=null,m=null,x=null,_=null,b.set(0,0,0),w=0,p=T,P=xe}}else d===!0&&(ae(i.BLEND),d=!1)}function A(T){F!==T&&(T?i.frontFace(i.CW):i.frontFace(i.CCW),F=T)}function z(T){T!==cp?(ue(i.CULL_FACE),T!==N&&(T===Th?i.cullFace(i.BACK):T===hp?i.cullFace(i.FRONT):i.cullFace(i.FRONT_AND_BACK))):ae(i.CULL_FACE),N=T}function k(T,I,H){T?(ue(i.POLYGON_OFFSET_FILL),W===I&&Z===H||(i.polygonOffset(I,H),W=I,Z=H)):ae(i.POLYGON_OFFSET_FILL)}return{buffers:{color:t,depth:n,stencil:r},enable:ue,disable:ae,bindFramebuffer:function(T,I){return c[T]!==I&&(i.bindFramebuffer(T,I),c[T]=I,T===i.DRAW_FRAMEBUFFER&&(c[i.FRAMEBUFFER]=I),T===i.FRAMEBUFFER&&(c[i.DRAW_FRAMEBUFFER]=I),!0)},drawBuffers:function(T,I){let H=l,B=!1;if(T){H=h.get(I),H===void 0&&(H=[],h.set(I,H));let oe=T.textures;if(H.length!==oe.length||H[0]!==i.COLOR_ATTACHMENT0){for(let K=0,te=oe.length;K<te;K++)H[K]=i.COLOR_ATTACHMENT0+K;H.length=oe.length,B=!0}}else H[0]!==i.BACK&&(H[0]=i.BACK,B=!0);B&&i.drawBuffers(H)},useProgram:function(T){return u!==T&&(i.useProgram(T),u=T,!0)},setBlending:C,setMaterial:function(T,I){T.side===Dt?ae(i.CULL_FACE):ue(i.CULL_FACE);let H=T.side===Xt;I&&(H=!H),A(H),T.blending===Yr&&T.transparent===!1?C(Ti):C(T.blending,T.blendEquation,T.blendSrc,T.blendDst,T.blendEquationAlpha,T.blendSrcAlpha,T.blendDstAlpha,T.blendColor,T.blendAlpha,T.premultipliedAlpha),n.setFunc(T.depthFunc),n.setTest(T.depthTest),n.setMask(T.depthWrite),t.setMask(T.colorWrite);let B=T.stencilWrite;r.setTest(B),B&&(r.setMask(T.stencilWriteMask),r.setFunc(T.stencilFunc,T.stencilRef,T.stencilFuncMask),r.setOp(T.stencilFail,T.stencilZFail,T.stencilZPass)),k(T.polygonOffset,T.polygonOffsetFactor,T.polygonOffsetUnits),T.alphaToCoverage===!0?ue(i.SAMPLE_ALPHA_TO_COVERAGE):ae(i.SAMPLE_ALPHA_TO_COVERAGE)},setFlipSided:A,setCullFace:z,setLineWidth:function(T){T!==L&&(le&&i.lineWidth(T),L=T)},setPolygonOffset:k,setScissorTest:function(T){T?ue(i.SCISSOR_TEST):ae(i.SCISSOR_TEST)},activeTexture:function(T){T===void 0&&(T=i.TEXTURE0+O-1),Q!==T&&(i.activeTexture(T),Q=T)},bindTexture:function(T,I,H){H===void 0&&(H=Q===null?i.TEXTURE0+O-1:Q);let B=fe[H];B===void 0&&(B={type:void 0,texture:void 0},fe[H]=B),B.type===T&&B.texture===I||(Q!==H&&(i.activeTexture(H),Q=H),i.bindTexture(T,I||ce[T]),B.type=T,B.texture=I)},unbindTexture:function(){let T=fe[Q];T!==void 0&&T.type!==void 0&&(i.bindTexture(T.type,null),T.type=void 0,T.texture=void 0)},compressedTexImage2D:function(){try{i.compressedTexImage2D(...arguments)}catch(T){console.error("THREE.WebGLState:",T)}},compressedTexImage3D:function(){try{i.compressedTexImage3D(...arguments)}catch(T){console.error("THREE.WebGLState:",T)}},texImage2D:function(){try{i.texImage2D(...arguments)}catch(T){console.error("THREE.WebGLState:",T)}},texImage3D:function(){try{i.texImage3D(...arguments)}catch(T){console.error("THREE.WebGLState:",T)}},updateUBOMapping:function(T,I){let H=a.get(I);H===void 0&&(H=new WeakMap,a.set(I,H));let B=H.get(T);B===void 0&&(B=i.getUniformBlockIndex(I,T.name),H.set(T,B))},uniformBlockBinding:function(T,I){let H=a.get(I).get(T);s.get(I)!==H&&(i.uniformBlockBinding(I,H,T.__bindingPointIndex),s.set(I,H))},texStorage2D:function(){try{i.texStorage2D(...arguments)}catch(T){console.error("THREE.WebGLState:",T)}},texStorage3D:function(){try{i.texStorage3D(...arguments)}catch(T){console.error("THREE.WebGLState:",T)}},texSubImage2D:function(){try{i.texSubImage2D(...arguments)}catch(T){console.error("THREE.WebGLState:",T)}},texSubImage3D:function(){try{i.texSubImage3D(...arguments)}catch(T){console.error("THREE.WebGLState:",T)}},compressedTexSubImage2D:function(){try{i.compressedTexSubImage2D(...arguments)}catch(T){console.error("THREE.WebGLState:",T)}},compressedTexSubImage3D:function(){try{i.compressedTexSubImage3D(...arguments)}catch(T){console.error("THREE.WebGLState:",T)}},scissor:function(T){ke.equals(T)===!1&&(i.scissor(T.x,T.y,T.z,T.w),ke.copy(T))},viewport:function(T){Le.equals(T)===!1&&(i.viewport(T.x,T.y,T.z,T.w),Le.copy(T))},reset:function(){i.disable(i.BLEND),i.disable(i.CULL_FACE),i.disable(i.DEPTH_TEST),i.disable(i.POLYGON_OFFSET_FILL),i.disable(i.SCISSOR_TEST),i.disable(i.STENCIL_TEST),i.disable(i.SAMPLE_ALPHA_TO_COVERAGE),i.blendEquation(i.FUNC_ADD),i.blendFunc(i.ONE,i.ZERO),i.blendFuncSeparate(i.ONE,i.ZERO,i.ONE,i.ZERO),i.blendColor(0,0,0,0),i.colorMask(!0,!0,!0,!0),i.clearColor(0,0,0,0),i.depthMask(!0),i.depthFunc(i.LESS),n.setReversed(!1),i.clearDepth(1),i.stencilMask(4294967295),i.stencilFunc(i.ALWAYS,0,4294967295),i.stencilOp(i.KEEP,i.KEEP,i.KEEP),i.clearStencil(0),i.cullFace(i.BACK),i.frontFace(i.CCW),i.polygonOffset(0,0),i.activeTexture(i.TEXTURE0),i.bindFramebuffer(i.FRAMEBUFFER,null),i.bindFramebuffer(i.DRAW_FRAMEBUFFER,null),i.bindFramebuffer(i.READ_FRAMEBUFFER,null),i.useProgram(null),i.lineWidth(1),i.scissor(0,0,i.canvas.width,i.canvas.height),i.viewport(0,0,i.canvas.width,i.canvas.height),o={},Q=null,fe={},c={},h=new WeakMap,l=[],u=null,d=!1,p=null,f=null,g=null,m=null,v=null,x=null,_=null,b=new Ge(0,0,0),w=0,P=!1,F=null,N=null,L=null,W=null,Z=null,ke.set(0,0,i.canvas.width,i.canvas.height),Le.set(0,0,i.canvas.width,i.canvas.height),t.reset(),n.reset(),r.reset()}}}function zv(i,e,t,n,r,s,a){let o=e.has("WEBGL_multisampled_render_to_texture")?e.get("WEBGL_multisampled_render_to_texture"):null,c=typeof navigator!="undefined"&&/OculusBrowser/g.test(navigator.userAgent),h=new me,l=new WeakMap,u,d=new WeakMap,p=!1;try{p=typeof OffscreenCanvas!="undefined"&&new OffscreenCanvas(1,1).getContext("2d")!==null}catch(C){}function f(C,A){return p?new OffscreenCanvas(C,A):Ds("canvas")}function g(C,A,z){let k=1,T=Ze(C);if((T.width>z||T.height>z)&&(k=z/Math.max(T.width,T.height)),k<1){if(typeof HTMLImageElement!="undefined"&&C instanceof HTMLImageElement||typeof HTMLCanvasElement!="undefined"&&C instanceof HTMLCanvasElement||typeof ImageBitmap!="undefined"&&C instanceof ImageBitmap||typeof VideoFrame!="undefined"&&C instanceof VideoFrame){let I=Math.floor(k*T.width),H=Math.floor(k*T.height);u===void 0&&(u=f(I,H));let B=A?f(I,H):u;return B.width=I,B.height=H,B.getContext("2d").drawImage(C,0,0,I,H),console.warn("THREE.WebGLRenderer: Texture has been resized from ("+T.width+"x"+T.height+") to ("+I+"x"+H+")."),B}return"data"in C&&console.warn("THREE.WebGLRenderer: Image in DataTexture is too big ("+T.width+"x"+T.height+")."),C}return C}function m(C){return C.generateMipmaps}function v(C){i.generateMipmap(C)}function x(C){return C.isWebGLCubeRenderTarget?i.TEXTURE_CUBE_MAP:C.isWebGL3DRenderTarget?i.TEXTURE_3D:C.isWebGLArrayRenderTarget||C.isCompressedArrayTexture?i.TEXTURE_2D_ARRAY:i.TEXTURE_2D}function _(C,A,z,k,T=!1){if(C!==null){if(i[C]!==void 0)return i[C];console.warn("THREE.WebGLRenderer: Attempt to use non-existing WebGL internal format '"+C+"'")}let I=A;if(A===i.RED&&(z===i.FLOAT&&(I=i.R32F),z===i.HALF_FLOAT&&(I=i.R16F),z===i.UNSIGNED_BYTE&&(I=i.R8)),A===i.RED_INTEGER&&(z===i.UNSIGNED_BYTE&&(I=i.R8UI),z===i.UNSIGNED_SHORT&&(I=i.R16UI),z===i.UNSIGNED_INT&&(I=i.R32UI),z===i.BYTE&&(I=i.R8I),z===i.SHORT&&(I=i.R16I),z===i.INT&&(I=i.R32I)),A===i.RG&&(z===i.FLOAT&&(I=i.RG32F),z===i.HALF_FLOAT&&(I=i.RG16F),z===i.UNSIGNED_BYTE&&(I=i.RG8)),A===i.RG_INTEGER&&(z===i.UNSIGNED_BYTE&&(I=i.RG8UI),z===i.UNSIGNED_SHORT&&(I=i.RG16UI),z===i.UNSIGNED_INT&&(I=i.RG32UI),z===i.BYTE&&(I=i.RG8I),z===i.SHORT&&(I=i.RG16I),z===i.INT&&(I=i.RG32I)),A===i.RGB_INTEGER&&(z===i.UNSIGNED_BYTE&&(I=i.RGB8UI),z===i.UNSIGNED_SHORT&&(I=i.RGB16UI),z===i.UNSIGNED_INT&&(I=i.RGB32UI),z===i.BYTE&&(I=i.RGB8I),z===i.SHORT&&(I=i.RGB16I),z===i.INT&&(I=i.RGB32I)),A===i.RGBA_INTEGER&&(z===i.UNSIGNED_BYTE&&(I=i.RGBA8UI),z===i.UNSIGNED_SHORT&&(I=i.RGBA16UI),z===i.UNSIGNED_INT&&(I=i.RGBA32UI),z===i.BYTE&&(I=i.RGBA8I),z===i.SHORT&&(I=i.RGBA16I),z===i.INT&&(I=i.RGBA32I)),A===i.RGB&&(z===i.UNSIGNED_INT_5_9_9_9_REV&&(I=i.RGB9_E5),z===i.UNSIGNED_INT_10F_11F_11F_REV&&(I=i.R11F_G11F_B10F)),A===i.RGBA){let H=T?wa:gt.getTransfer(k);z===i.FLOAT&&(I=i.RGBA32F),z===i.HALF_FLOAT&&(I=i.RGBA16F),z===i.UNSIGNED_BYTE&&(I=H===yt?i.SRGB8_ALPHA8:i.RGBA8),z===i.UNSIGNED_SHORT_4_4_4_4&&(I=i.RGBA4),z===i.UNSIGNED_SHORT_5_5_5_1&&(I=i.RGB5_A1)}return I!==i.R16F&&I!==i.R32F&&I!==i.RG16F&&I!==i.RG32F&&I!==i.RGBA16F&&I!==i.RGBA32F||e.get("EXT_color_buffer_float"),I}function b(C,A){let z;return C?A===null||A===Zr||A===Js?z=i.DEPTH24_STENCIL8:A===ri?z=i.DEPTH32F_STENCIL8:A===qs&&(z=i.DEPTH24_STENCIL8,console.warn("DepthTexture: 16 bit depth attachment is not supported with stencil. Using 24-bit attachment.")):A===null||A===Zr||A===Js?z=i.DEPTH_COMPONENT24:A===ri?z=i.DEPTH_COMPONENT32F:A===qs&&(z=i.DEPTH_COMPONENT16),z}function w(C,A){return m(C)===!0||C.isFramebufferTexture&&C.minFilter!==yi&&C.minFilter!==Mi?Math.log2(Math.max(A.width,A.height))+1:C.mipmaps!==void 0&&C.mipmaps.length>0?C.mipmaps.length:C.isCompressedTexture&&Array.isArray(C.image)?A.mipmaps.length:1}function P(C){let A=C.target;A.removeEventListener("dispose",P),(function(z){let k=n.get(z);if(k.__webglInit===void 0)return;let T=z.source,I=d.get(T);if(I){let H=I[k.__cacheKey];H.usedTimes--,H.usedTimes===0&&N(z),Object.keys(I).length===0&&d.delete(T)}n.remove(z)})(A),A.isVideoTexture&&l.delete(A)}function F(C){let A=C.target;A.removeEventListener("dispose",F),(function(z){let k=n.get(z);if(z.depthTexture&&(z.depthTexture.dispose(),n.remove(z.depthTexture)),z.isWebGLCubeRenderTarget)for(let I=0;I<6;I++){if(Array.isArray(k.__webglFramebuffer[I]))for(let H=0;H<k.__webglFramebuffer[I].length;H++)i.deleteFramebuffer(k.__webglFramebuffer[I][H]);else i.deleteFramebuffer(k.__webglFramebuffer[I]);k.__webglDepthbuffer&&i.deleteRenderbuffer(k.__webglDepthbuffer[I])}else{if(Array.isArray(k.__webglFramebuffer))for(let I=0;I<k.__webglFramebuffer.length;I++)i.deleteFramebuffer(k.__webglFramebuffer[I]);else i.deleteFramebuffer(k.__webglFramebuffer);if(k.__webglDepthbuffer&&i.deleteRenderbuffer(k.__webglDepthbuffer),k.__webglMultisampledFramebuffer&&i.deleteFramebuffer(k.__webglMultisampledFramebuffer),k.__webglColorRenderbuffer)for(let I=0;I<k.__webglColorRenderbuffer.length;I++)k.__webglColorRenderbuffer[I]&&i.deleteRenderbuffer(k.__webglColorRenderbuffer[I]);k.__webglDepthRenderbuffer&&i.deleteRenderbuffer(k.__webglDepthRenderbuffer)}let T=z.textures;for(let I=0,H=T.length;I<H;I++){let B=n.get(T[I]);B.__webglTexture&&(i.deleteTexture(B.__webglTexture),a.memory.textures--),n.remove(T[I])}n.remove(z)})(A)}function N(C){let A=n.get(C);i.deleteTexture(A.__webglTexture);let z=C.source;delete d.get(z)[A.__cacheKey],a.memory.textures--}let L=0;function W(C,A){let z=n.get(C);if(C.isVideoTexture&&(function(k){let T=a.render.frame;l.get(k)!==T&&(l.set(k,T),k.update())})(C),C.isRenderTargetTexture===!1&&C.isExternalTexture!==!0&&C.version>0&&z.__version!==C.version){let k=C.image;if(k===null)console.warn("THREE.WebGLRenderer: Texture marked for update but no image data found.");else{if(k.complete!==!1)return void fe(z,C,A);console.warn("THREE.WebGLRenderer: Texture marked for update but image is incomplete")}}else C.isExternalTexture&&(z.__webglTexture=C.sourceTexture?C.sourceTexture:null);t.bindTexture(i.TEXTURE_2D,z.__webglTexture,i.TEXTURE0+A)}let Z={[_i]:i.REPEAT,[Is]:i.CLAMP_TO_EDGE,[Zo]:i.MIRRORED_REPEAT},O={[yi]:i.NEAREST,[Hp]:i.NEAREST_MIPMAP_NEAREST,[Ja]:i.NEAREST_MIPMAP_LINEAR,[Mi]:i.LINEAR,[Wl]:i.LINEAR_MIPMAP_NEAREST,[Ji]:i.LINEAR_MIPMAP_LINEAR},le={[Yp]:i.NEVER,[ef]:i.ALWAYS,[Jp]:i.LESS,[cu]:i.LEQUAL,[Zp]:i.EQUAL,[Qp]:i.GEQUAL,[Kp]:i.GREATER,[$p]:i.NOTEQUAL};function j(C,A){if(A.type!==ri||e.has("OES_texture_float_linear")!==!1||A.magFilter!==Mi&&A.magFilter!==Wl&&A.magFilter!==Ja&&A.magFilter!==Ji&&A.minFilter!==Mi&&A.minFilter!==Wl&&A.minFilter!==Ja&&A.minFilter!==Ji||console.warn("THREE.WebGLRenderer: Unable to use linear filtering with floating point textures. OES_texture_float_linear not supported on this device."),i.texParameteri(C,i.TEXTURE_WRAP_S,Z[A.wrapS]),i.texParameteri(C,i.TEXTURE_WRAP_T,Z[A.wrapT]),C!==i.TEXTURE_3D&&C!==i.TEXTURE_2D_ARRAY||i.texParameteri(C,i.TEXTURE_WRAP_R,Z[A.wrapR]),i.texParameteri(C,i.TEXTURE_MAG_FILTER,O[A.magFilter]),i.texParameteri(C,i.TEXTURE_MIN_FILTER,O[A.minFilter]),A.compareFunction&&(i.texParameteri(C,i.TEXTURE_COMPARE_MODE,i.COMPARE_REF_TO_TEXTURE),i.texParameteri(C,i.TEXTURE_COMPARE_FUNC,le[A.compareFunction])),e.has("EXT_texture_filter_anisotropic")===!0){if(A.magFilter===yi||A.minFilter!==Ja&&A.minFilter!==Ji||A.type===ri&&e.has("OES_texture_float_linear")===!1)return;if(A.anisotropy>1||n.get(A).__currentAnisotropy){let z=e.get("EXT_texture_filter_anisotropic");i.texParameterf(C,z.TEXTURE_MAX_ANISOTROPY_EXT,Math.min(A.anisotropy,r.getMaxAnisotropy())),n.get(A).__currentAnisotropy=A.anisotropy}}}function $(C,A){let z=!1;C.__webglInit===void 0&&(C.__webglInit=!0,A.addEventListener("dispose",P));let k=A.source,T=d.get(k);T===void 0&&(T={},d.set(k,T));let I=(function(H){let B=[];return B.push(H.wrapS),B.push(H.wrapT),B.push(H.wrapR||0),B.push(H.magFilter),B.push(H.minFilter),B.push(H.anisotropy),B.push(H.internalFormat),B.push(H.format),B.push(H.type),B.push(H.generateMipmaps),B.push(H.premultiplyAlpha),B.push(H.flipY),B.push(H.unpackAlignment),B.push(H.colorSpace),B.join()})(A);if(I!==C.__cacheKey){T[I]===void 0&&(T[I]={texture:i.createTexture(),usedTimes:0},a.memory.textures++,z=!0),T[I].usedTimes++;let H=T[C.__cacheKey];H!==void 0&&(T[C.__cacheKey].usedTimes--,H.usedTimes===0&&N(A)),C.__cacheKey=I,C.__webglTexture=T[I].texture}return z}function Q(C,A,z){return Math.floor(Math.floor(C/z)/A)}function fe(C,A,z){let k=i.TEXTURE_2D;(A.isDataArrayTexture||A.isCompressedArrayTexture)&&(k=i.TEXTURE_2D_ARRAY),A.isData3DTexture&&(k=i.TEXTURE_3D);let T=$(C,A),I=A.source;t.bindTexture(k,C.__webglTexture,i.TEXTURE0+z);let H=n.get(I);if(I.version!==H.__version||T===!0){t.activeTexture(i.TEXTURE0+z);let B=gt.getPrimaries(gt.workingColorSpace),oe=A.colorSpace===Kr?null:gt.getPrimaries(A.colorSpace),K=A.colorSpace===Kr||B===oe?i.NONE:i.BROWSER_DEFAULT_WEBGL;i.pixelStorei(i.UNPACK_FLIP_Y_WEBGL,A.flipY),i.pixelStorei(i.UNPACK_PREMULTIPLY_ALPHA_WEBGL,A.premultiplyAlpha),i.pixelStorei(i.UNPACK_ALIGNMENT,A.unpackAlignment),i.pixelStorei(i.UNPACK_COLORSPACE_CONVERSION_WEBGL,K);let te=g(A.image,!1,r.maxTextureSize);te=Oe(A,te);let ge=s.convert(A.format,A.colorSpace),Te=s.convert(A.type),xe,Ie=_(A.internalFormat,ge,Te,A.colorSpace,A.isVideoTexture);j(k,A);let ze=A.mipmaps,Ve=A.isVideoTexture!==!0,nt=H.__version===void 0||T===!0,rt=I.dataReady,pt=w(A,te);if(A.isDepthTexture)Ie=b(A.format===Ka,A.type),nt&&(Ve?t.texStorage2D(i.TEXTURE_2D,1,Ie,te.width,te.height):t.texImage2D(i.TEXTURE_2D,0,Ie,te.width,te.height,0,ge,Te,null));else if(A.isDataTexture)if(ze.length>0){Ve&&nt&&t.texStorage2D(i.TEXTURE_2D,pt,Ie,ze[0].width,ze[0].height);for(let we=0,je=ze.length;we<je;we++)xe=ze[we],Ve?rt&&t.texSubImage2D(i.TEXTURE_2D,we,0,0,xe.width,xe.height,ge,Te,xe.data):t.texImage2D(i.TEXTURE_2D,we,Ie,xe.width,xe.height,0,ge,Te,xe.data);A.generateMipmaps=!1}else Ve?(nt&&t.texStorage2D(i.TEXTURE_2D,pt,Ie,te.width,te.height),rt&&(function(we,je,$e,Ot){let Ue=we.updateRanges;if(Ue.length===0)t.texSubImage2D(i.TEXTURE_2D,0,0,0,je.width,je.height,$e,Ot,je.data);else{Ue.sort((G,bt)=>G.start-bt.start);let ft=0;for(let G=1;G<Ue.length;G++){let bt=Ue[ft],Ut=Ue[G],xt=bt.start+bt.count,ln=Q(Ut.start,je.width,4),In=Q(bt.start,je.width,4);Ut.start<=xt+1&&ln===In&&Q(Ut.start+Ut.count-1,je.width,4)===ln?bt.count=Math.max(bt.count,Ut.start+Ut.count-bt.start):(++ft,Ue[ft]=Ut)}Ue.length=ft+1;let Je=i.getParameter(i.UNPACK_ROW_LENGTH),st=i.getParameter(i.UNPACK_SKIP_PIXELS),wt=i.getParameter(i.UNPACK_SKIP_ROWS);i.pixelStorei(i.UNPACK_ROW_LENGTH,je.width);for(let G=0,bt=Ue.length;G<bt;G++){let Ut=Ue[G],xt=Math.floor(Ut.start/4),ln=Math.ceil(Ut.count/4),In=xt%je.width,yn=Math.floor(xt/je.width),Jt=ln;i.pixelStorei(i.UNPACK_SKIP_PIXELS,In),i.pixelStorei(i.UNPACK_SKIP_ROWS,yn),t.texSubImage2D(i.TEXTURE_2D,0,In,yn,Jt,1,$e,Ot,je.data)}we.clearUpdateRanges(),i.pixelStorei(i.UNPACK_ROW_LENGTH,Je),i.pixelStorei(i.UNPACK_SKIP_PIXELS,st),i.pixelStorei(i.UNPACK_SKIP_ROWS,wt)}})(A,te,ge,Te)):t.texImage2D(i.TEXTURE_2D,0,Ie,te.width,te.height,0,ge,Te,te.data);else if(A.isCompressedTexture)if(A.isCompressedArrayTexture){Ve&&nt&&t.texStorage3D(i.TEXTURE_2D_ARRAY,pt,Ie,ze[0].width,ze[0].height,te.depth);for(let we=0,je=ze.length;we<je;we++)if(xe=ze[we],A.format!==si)if(ge!==null)if(Ve){if(rt)if(A.layerUpdates.size>0){let $e=gu(xe.width,xe.height,A.format,A.type);for(let Ot of A.layerUpdates){let Ue=xe.data.subarray(Ot*$e/xe.data.BYTES_PER_ELEMENT,(Ot+1)*$e/xe.data.BYTES_PER_ELEMENT);t.compressedTexSubImage3D(i.TEXTURE_2D_ARRAY,we,0,0,Ot,xe.width,xe.height,1,ge,Ue)}A.clearLayerUpdates()}else t.compressedTexSubImage3D(i.TEXTURE_2D_ARRAY,we,0,0,0,xe.width,xe.height,te.depth,ge,xe.data)}else t.compressedTexImage3D(i.TEXTURE_2D_ARRAY,we,Ie,xe.width,xe.height,te.depth,0,xe.data,0,0);else console.warn("THREE.WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()");else Ve?rt&&t.texSubImage3D(i.TEXTURE_2D_ARRAY,we,0,0,0,xe.width,xe.height,te.depth,ge,Te,xe.data):t.texImage3D(i.TEXTURE_2D_ARRAY,we,Ie,xe.width,xe.height,te.depth,0,ge,Te,xe.data)}else{Ve&&nt&&t.texStorage2D(i.TEXTURE_2D,pt,Ie,ze[0].width,ze[0].height);for(let we=0,je=ze.length;we<je;we++)xe=ze[we],A.format!==si?ge!==null?Ve?rt&&t.compressedTexSubImage2D(i.TEXTURE_2D,we,0,0,xe.width,xe.height,ge,xe.data):t.compressedTexImage2D(i.TEXTURE_2D,we,Ie,xe.width,xe.height,0,xe.data):console.warn("THREE.WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()"):Ve?rt&&t.texSubImage2D(i.TEXTURE_2D,we,0,0,xe.width,xe.height,ge,Te,xe.data):t.texImage2D(i.TEXTURE_2D,we,Ie,xe.width,xe.height,0,ge,Te,xe.data)}else if(A.isDataArrayTexture)if(Ve){if(nt&&t.texStorage3D(i.TEXTURE_2D_ARRAY,pt,Ie,te.width,te.height,te.depth),rt)if(A.layerUpdates.size>0){let we=gu(te.width,te.height,A.format,A.type);for(let je of A.layerUpdates){let $e=te.data.subarray(je*we/te.data.BYTES_PER_ELEMENT,(je+1)*we/te.data.BYTES_PER_ELEMENT);t.texSubImage3D(i.TEXTURE_2D_ARRAY,0,0,0,je,te.width,te.height,1,ge,Te,$e)}A.clearLayerUpdates()}else t.texSubImage3D(i.TEXTURE_2D_ARRAY,0,0,0,0,te.width,te.height,te.depth,ge,Te,te.data)}else t.texImage3D(i.TEXTURE_2D_ARRAY,0,Ie,te.width,te.height,te.depth,0,ge,Te,te.data);else if(A.isData3DTexture)Ve?(nt&&t.texStorage3D(i.TEXTURE_3D,pt,Ie,te.width,te.height,te.depth),rt&&t.texSubImage3D(i.TEXTURE_3D,0,0,0,0,te.width,te.height,te.depth,ge,Te,te.data)):t.texImage3D(i.TEXTURE_3D,0,Ie,te.width,te.height,te.depth,0,ge,Te,te.data);else if(A.isFramebufferTexture){if(nt)if(Ve)t.texStorage2D(i.TEXTURE_2D,pt,Ie,te.width,te.height);else{let we=te.width,je=te.height;for(let $e=0;$e<pt;$e++)t.texImage2D(i.TEXTURE_2D,$e,Ie,we,je,0,ge,Te,null),we>>=1,je>>=1}}else if(ze.length>0){if(Ve&&nt){let we=Ze(ze[0]);t.texStorage2D(i.TEXTURE_2D,pt,Ie,we.width,we.height)}for(let we=0,je=ze.length;we<je;we++)xe=ze[we],Ve?rt&&t.texSubImage2D(i.TEXTURE_2D,we,0,0,ge,Te,xe):t.texImage2D(i.TEXTURE_2D,we,Ie,ge,Te,xe);A.generateMipmaps=!1}else if(Ve){if(nt){let we=Ze(te);t.texStorage2D(i.TEXTURE_2D,pt,Ie,we.width,we.height)}rt&&t.texSubImage2D(i.TEXTURE_2D,0,0,0,ge,Te,te)}else t.texImage2D(i.TEXTURE_2D,0,Ie,ge,Te,te);m(A)&&v(k),H.__version=I.version,A.onUpdate&&A.onUpdate(A)}C.__version=A.version}function se(C,A,z,k,T,I){let H=s.convert(z.format,z.colorSpace),B=s.convert(z.type),oe=_(z.internalFormat,H,B,z.colorSpace),K=n.get(A),te=n.get(z);if(te.__renderTarget=A,!K.__hasExternalTextures){let ge=Math.max(1,A.width>>I),Te=Math.max(1,A.height>>I);T===i.TEXTURE_3D||T===i.TEXTURE_2D_ARRAY?t.texImage3D(T,I,oe,ge,Te,A.depth,0,H,B,null):t.texImage2D(T,I,oe,ge,Te,0,H,B,null)}t.bindFramebuffer(i.FRAMEBUFFER,C),ae(A)?o.framebufferTexture2DMultisampleEXT(i.FRAMEBUFFER,k,T,te.__webglTexture,0,ue(A)):(T===i.TEXTURE_2D||T>=i.TEXTURE_CUBE_MAP_POSITIVE_X&&T<=i.TEXTURE_CUBE_MAP_NEGATIVE_Z)&&i.framebufferTexture2D(i.FRAMEBUFFER,k,T,te.__webglTexture,I),t.bindFramebuffer(i.FRAMEBUFFER,null)}function ye(C,A,z){if(i.bindRenderbuffer(i.RENDERBUFFER,C),A.depthBuffer){let k=A.depthTexture,T=k&&k.isDepthTexture?k.type:null,I=b(A.stencilBuffer,T),H=A.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT,B=ue(A);ae(A)?o.renderbufferStorageMultisampleEXT(i.RENDERBUFFER,B,I,A.width,A.height):z?i.renderbufferStorageMultisample(i.RENDERBUFFER,B,I,A.width,A.height):i.renderbufferStorage(i.RENDERBUFFER,I,A.width,A.height),i.framebufferRenderbuffer(i.FRAMEBUFFER,H,i.RENDERBUFFER,C)}else{let k=A.textures;for(let T=0;T<k.length;T++){let I=k[T],H=s.convert(I.format,I.colorSpace),B=s.convert(I.type),oe=_(I.internalFormat,H,B,I.colorSpace),K=ue(A);z&&ae(A)===!1?i.renderbufferStorageMultisample(i.RENDERBUFFER,K,oe,A.width,A.height):ae(A)?o.renderbufferStorageMultisampleEXT(i.RENDERBUFFER,K,oe,A.width,A.height):i.renderbufferStorage(i.RENDERBUFFER,oe,A.width,A.height)}}i.bindRenderbuffer(i.RENDERBUFFER,null)}function ke(C,A){if(A&&A.isWebGLCubeRenderTarget)throw new Error("Depth Texture with cube render targets is not supported");if(t.bindFramebuffer(i.FRAMEBUFFER,C),!A.depthTexture||!A.depthTexture.isDepthTexture)throw new Error("renderTarget.depthTexture must be an instance of THREE.DepthTexture");let z=n.get(A.depthTexture);z.__renderTarget=A,z.__webglTexture&&A.depthTexture.image.width===A.width&&A.depthTexture.image.height===A.height||(A.depthTexture.image.width=A.width,A.depthTexture.image.height=A.height,A.depthTexture.needsUpdate=!0),W(A.depthTexture,0);let k=z.__webglTexture,T=ue(A);if(A.depthTexture.format===Za)ae(A)?o.framebufferTexture2DMultisampleEXT(i.FRAMEBUFFER,i.DEPTH_ATTACHMENT,i.TEXTURE_2D,k,0,T):i.framebufferTexture2D(i.FRAMEBUFFER,i.DEPTH_ATTACHMENT,i.TEXTURE_2D,k,0);else{if(A.depthTexture.format!==Ka)throw new Error("Unknown depthTexture format");ae(A)?o.framebufferTexture2DMultisampleEXT(i.FRAMEBUFFER,i.DEPTH_STENCIL_ATTACHMENT,i.TEXTURE_2D,k,0,T):i.framebufferTexture2D(i.FRAMEBUFFER,i.DEPTH_STENCIL_ATTACHMENT,i.TEXTURE_2D,k,0)}}function Le(C){let A=n.get(C),z=C.isWebGLCubeRenderTarget===!0;if(A.__boundDepthTexture!==C.depthTexture){let k=C.depthTexture;if(A.__depthDisposeCallback&&A.__depthDisposeCallback(),k){let T=()=>{delete A.__boundDepthTexture,delete A.__depthDisposeCallback,k.removeEventListener("dispose",T)};k.addEventListener("dispose",T),A.__depthDisposeCallback=T}A.__boundDepthTexture=k}if(C.depthTexture&&!A.__autoAllocateDepthBuffer){if(z)throw new Error("target.depthTexture not supported in Cube render targets");let k=C.texture.mipmaps;k&&k.length>0?ke(A.__webglFramebuffer[0],C):ke(A.__webglFramebuffer,C)}else if(z){A.__webglDepthbuffer=[];for(let k=0;k<6;k++)if(t.bindFramebuffer(i.FRAMEBUFFER,A.__webglFramebuffer[k]),A.__webglDepthbuffer[k]===void 0)A.__webglDepthbuffer[k]=i.createRenderbuffer(),ye(A.__webglDepthbuffer[k],C,!1);else{let T=C.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT,I=A.__webglDepthbuffer[k];i.bindRenderbuffer(i.RENDERBUFFER,I),i.framebufferRenderbuffer(i.FRAMEBUFFER,T,i.RENDERBUFFER,I)}}else{let k=C.texture.mipmaps;if(k&&k.length>0?t.bindFramebuffer(i.FRAMEBUFFER,A.__webglFramebuffer[0]):t.bindFramebuffer(i.FRAMEBUFFER,A.__webglFramebuffer),A.__webglDepthbuffer===void 0)A.__webglDepthbuffer=i.createRenderbuffer(),ye(A.__webglDepthbuffer,C,!1);else{let T=C.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT,I=A.__webglDepthbuffer;i.bindRenderbuffer(i.RENDERBUFFER,I),i.framebufferRenderbuffer(i.FRAMEBUFFER,T,i.RENDERBUFFER,I)}}t.bindFramebuffer(i.FRAMEBUFFER,null)}let De=[],ce=[];function ue(C){return Math.min(r.maxSamples,C.samples)}function ae(C){let A=n.get(C);return C.samples>0&&e.has("WEBGL_multisampled_render_to_texture")===!0&&A.__useRenderToTexture!==!1}function Oe(C,A){let z=C.colorSpace,k=C.format,T=C.type;return C.isCompressedTexture===!0||C.isVideoTexture===!0||z!==Vr&&z!==Kr&&(gt.getTransfer(z)===yt?k===si&&T===Ei||console.warn("THREE.WebGLTextures: sRGB encoded textures have to use RGBAFormat and UnsignedByteType."):console.error("THREE.WebGLTextures: Unsupported texture color space:",z)),A}function Ze(C){return typeof HTMLImageElement!="undefined"&&C instanceof HTMLImageElement?(h.width=C.naturalWidth||C.width,h.height=C.naturalHeight||C.height):typeof VideoFrame!="undefined"&&C instanceof VideoFrame?(h.width=C.displayWidth,h.height=C.displayHeight):(h.width=C.width,h.height=C.height),h}this.allocateTextureUnit=function(){let C=L;return C>=r.maxTextures&&console.warn("THREE.WebGLTextures: Trying to use "+C+" texture units while this GPU supports only "+r.maxTextures),L+=1,C},this.resetTextureUnits=function(){L=0},this.setTexture2D=W,this.setTexture2DArray=function(C,A){let z=n.get(C);C.isRenderTargetTexture===!1&&C.version>0&&z.__version!==C.version?fe(z,C,A):t.bindTexture(i.TEXTURE_2D_ARRAY,z.__webglTexture,i.TEXTURE0+A)},this.setTexture3D=function(C,A){let z=n.get(C);C.isRenderTargetTexture===!1&&C.version>0&&z.__version!==C.version?fe(z,C,A):t.bindTexture(i.TEXTURE_3D,z.__webglTexture,i.TEXTURE0+A)},this.setTextureCube=function(C,A){let z=n.get(C);C.version>0&&z.__version!==C.version?(function(k,T,I){if(T.image.length!==6)return;let H=$(k,T),B=T.source;t.bindTexture(i.TEXTURE_CUBE_MAP,k.__webglTexture,i.TEXTURE0+I);let oe=n.get(B);if(B.version!==oe.__version||H===!0){t.activeTexture(i.TEXTURE0+I);let K=gt.getPrimaries(gt.workingColorSpace),te=T.colorSpace===Kr?null:gt.getPrimaries(T.colorSpace),ge=T.colorSpace===Kr||K===te?i.NONE:i.BROWSER_DEFAULT_WEBGL;i.pixelStorei(i.UNPACK_FLIP_Y_WEBGL,T.flipY),i.pixelStorei(i.UNPACK_PREMULTIPLY_ALPHA_WEBGL,T.premultiplyAlpha),i.pixelStorei(i.UNPACK_ALIGNMENT,T.unpackAlignment),i.pixelStorei(i.UNPACK_COLORSPACE_CONVERSION_WEBGL,ge);let Te=T.isCompressedTexture||T.image[0].isCompressedTexture,xe=T.image[0]&&T.image[0].isDataTexture,Ie=[];for(let Ue=0;Ue<6;Ue++)Ie[Ue]=Te||xe?xe?T.image[Ue].image:T.image[Ue]:g(T.image[Ue],!0,r.maxCubemapSize),Ie[Ue]=Oe(T,Ie[Ue]);let ze=Ie[0],Ve=s.convert(T.format,T.colorSpace),nt=s.convert(T.type),rt=_(T.internalFormat,Ve,nt,T.colorSpace),pt=T.isVideoTexture!==!0,we=oe.__version===void 0||H===!0,je=B.dataReady,$e,Ot=w(T,ze);if(j(i.TEXTURE_CUBE_MAP,T),Te){pt&&we&&t.texStorage2D(i.TEXTURE_CUBE_MAP,Ot,rt,ze.width,ze.height);for(let Ue=0;Ue<6;Ue++){$e=Ie[Ue].mipmaps;for(let ft=0;ft<$e.length;ft++){let Je=$e[ft];T.format!==si?Ve!==null?pt?je&&t.compressedTexSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ue,ft,0,0,Je.width,Je.height,Ve,Je.data):t.compressedTexImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ue,ft,rt,Je.width,Je.height,0,Je.data):console.warn("THREE.WebGLRenderer: Attempt to load unsupported compressed texture format in .setTextureCube()"):pt?je&&t.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ue,ft,0,0,Je.width,Je.height,Ve,nt,Je.data):t.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ue,ft,rt,Je.width,Je.height,0,Ve,nt,Je.data)}}}else{if($e=T.mipmaps,pt&&we){$e.length>0&&Ot++;let Ue=Ze(Ie[0]);t.texStorage2D(i.TEXTURE_CUBE_MAP,Ot,rt,Ue.width,Ue.height)}for(let Ue=0;Ue<6;Ue++)if(xe){pt?je&&t.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ue,0,0,0,Ie[Ue].width,Ie[Ue].height,Ve,nt,Ie[Ue].data):t.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ue,0,rt,Ie[Ue].width,Ie[Ue].height,0,Ve,nt,Ie[Ue].data);for(let ft=0;ft<$e.length;ft++){let Je=$e[ft].image[Ue].image;pt?je&&t.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ue,ft+1,0,0,Je.width,Je.height,Ve,nt,Je.data):t.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ue,ft+1,rt,Je.width,Je.height,0,Ve,nt,Je.data)}}else{pt?je&&t.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ue,0,0,0,Ve,nt,Ie[Ue]):t.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ue,0,rt,Ve,nt,Ie[Ue]);for(let ft=0;ft<$e.length;ft++){let Je=$e[ft];pt?je&&t.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ue,ft+1,0,0,Ve,nt,Je.image[Ue]):t.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ue,ft+1,rt,Ve,nt,Je.image[Ue])}}}m(T)&&v(i.TEXTURE_CUBE_MAP),oe.__version=B.version,T.onUpdate&&T.onUpdate(T)}k.__version=T.version})(z,C,A):t.bindTexture(i.TEXTURE_CUBE_MAP,z.__webglTexture,i.TEXTURE0+A)},this.rebindTextures=function(C,A,z){let k=n.get(C);A!==void 0&&se(k.__webglFramebuffer,C,C.texture,i.COLOR_ATTACHMENT0,i.TEXTURE_2D,0),z!==void 0&&Le(C)},this.setupRenderTarget=function(C){let A=C.texture,z=n.get(C),k=n.get(A);C.addEventListener("dispose",F);let T=C.textures,I=C.isWebGLCubeRenderTarget===!0,H=T.length>1;if(H||(k.__webglTexture===void 0&&(k.__webglTexture=i.createTexture()),k.__version=A.version,a.memory.textures++),I){z.__webglFramebuffer=[];for(let B=0;B<6;B++)if(A.mipmaps&&A.mipmaps.length>0){z.__webglFramebuffer[B]=[];for(let oe=0;oe<A.mipmaps.length;oe++)z.__webglFramebuffer[B][oe]=i.createFramebuffer()}else z.__webglFramebuffer[B]=i.createFramebuffer()}else{if(A.mipmaps&&A.mipmaps.length>0){z.__webglFramebuffer=[];for(let B=0;B<A.mipmaps.length;B++)z.__webglFramebuffer[B]=i.createFramebuffer()}else z.__webglFramebuffer=i.createFramebuffer();if(H)for(let B=0,oe=T.length;B<oe;B++){let K=n.get(T[B]);K.__webglTexture===void 0&&(K.__webglTexture=i.createTexture(),a.memory.textures++)}if(C.samples>0&&ae(C)===!1){z.__webglMultisampledFramebuffer=i.createFramebuffer(),z.__webglColorRenderbuffer=[],t.bindFramebuffer(i.FRAMEBUFFER,z.__webglMultisampledFramebuffer);for(let B=0;B<T.length;B++){let oe=T[B];z.__webglColorRenderbuffer[B]=i.createRenderbuffer(),i.bindRenderbuffer(i.RENDERBUFFER,z.__webglColorRenderbuffer[B]);let K=s.convert(oe.format,oe.colorSpace),te=s.convert(oe.type),ge=_(oe.internalFormat,K,te,oe.colorSpace,C.isXRRenderTarget===!0),Te=ue(C);i.renderbufferStorageMultisample(i.RENDERBUFFER,Te,ge,C.width,C.height),i.framebufferRenderbuffer(i.FRAMEBUFFER,i.COLOR_ATTACHMENT0+B,i.RENDERBUFFER,z.__webglColorRenderbuffer[B])}i.bindRenderbuffer(i.RENDERBUFFER,null),C.depthBuffer&&(z.__webglDepthRenderbuffer=i.createRenderbuffer(),ye(z.__webglDepthRenderbuffer,C,!0)),t.bindFramebuffer(i.FRAMEBUFFER,null)}}if(I){t.bindTexture(i.TEXTURE_CUBE_MAP,k.__webglTexture),j(i.TEXTURE_CUBE_MAP,A);for(let B=0;B<6;B++)if(A.mipmaps&&A.mipmaps.length>0)for(let oe=0;oe<A.mipmaps.length;oe++)se(z.__webglFramebuffer[B][oe],C,A,i.COLOR_ATTACHMENT0,i.TEXTURE_CUBE_MAP_POSITIVE_X+B,oe);else se(z.__webglFramebuffer[B],C,A,i.COLOR_ATTACHMENT0,i.TEXTURE_CUBE_MAP_POSITIVE_X+B,0);m(A)&&v(i.TEXTURE_CUBE_MAP),t.unbindTexture()}else if(H){for(let B=0,oe=T.length;B<oe;B++){let K=T[B],te=n.get(K),ge=i.TEXTURE_2D;(C.isWebGL3DRenderTarget||C.isWebGLArrayRenderTarget)&&(ge=C.isWebGL3DRenderTarget?i.TEXTURE_3D:i.TEXTURE_2D_ARRAY),t.bindTexture(ge,te.__webglTexture),j(ge,K),se(z.__webglFramebuffer,C,K,i.COLOR_ATTACHMENT0+B,ge,0),m(K)&&v(ge)}t.unbindTexture()}else{let B=i.TEXTURE_2D;if((C.isWebGL3DRenderTarget||C.isWebGLArrayRenderTarget)&&(B=C.isWebGL3DRenderTarget?i.TEXTURE_3D:i.TEXTURE_2D_ARRAY),t.bindTexture(B,k.__webglTexture),j(B,A),A.mipmaps&&A.mipmaps.length>0)for(let oe=0;oe<A.mipmaps.length;oe++)se(z.__webglFramebuffer[oe],C,A,i.COLOR_ATTACHMENT0,B,oe);else se(z.__webglFramebuffer,C,A,i.COLOR_ATTACHMENT0,B,0);m(A)&&v(B),t.unbindTexture()}C.depthBuffer&&Le(C)},this.updateRenderTargetMipmap=function(C){let A=C.textures;for(let z=0,k=A.length;z<k;z++){let T=A[z];if(m(T)){let I=x(C),H=n.get(T).__webglTexture;t.bindTexture(I,H),v(I),t.unbindTexture()}}},this.updateMultisampleRenderTarget=function(C){if(C.samples>0){if(ae(C)===!1){let A=C.textures,z=C.width,k=C.height,T=i.COLOR_BUFFER_BIT,I=C.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT,H=n.get(C),B=A.length>1;if(B)for(let K=0;K<A.length;K++)t.bindFramebuffer(i.FRAMEBUFFER,H.__webglMultisampledFramebuffer),i.framebufferRenderbuffer(i.FRAMEBUFFER,i.COLOR_ATTACHMENT0+K,i.RENDERBUFFER,null),t.bindFramebuffer(i.FRAMEBUFFER,H.__webglFramebuffer),i.framebufferTexture2D(i.DRAW_FRAMEBUFFER,i.COLOR_ATTACHMENT0+K,i.TEXTURE_2D,null,0);t.bindFramebuffer(i.READ_FRAMEBUFFER,H.__webglMultisampledFramebuffer);let oe=C.texture.mipmaps;oe&&oe.length>0?t.bindFramebuffer(i.DRAW_FRAMEBUFFER,H.__webglFramebuffer[0]):t.bindFramebuffer(i.DRAW_FRAMEBUFFER,H.__webglFramebuffer);for(let K=0;K<A.length;K++){if(C.resolveDepthBuffer&&(C.depthBuffer&&(T|=i.DEPTH_BUFFER_BIT),C.stencilBuffer&&C.resolveStencilBuffer&&(T|=i.STENCIL_BUFFER_BIT)),B){i.framebufferRenderbuffer(i.READ_FRAMEBUFFER,i.COLOR_ATTACHMENT0,i.RENDERBUFFER,H.__webglColorRenderbuffer[K]);let te=n.get(A[K]).__webglTexture;i.framebufferTexture2D(i.DRAW_FRAMEBUFFER,i.COLOR_ATTACHMENT0,i.TEXTURE_2D,te,0)}i.blitFramebuffer(0,0,z,k,0,0,z,k,T,i.NEAREST),c===!0&&(De.length=0,ce.length=0,De.push(i.COLOR_ATTACHMENT0+K),C.depthBuffer&&C.resolveDepthBuffer===!1&&(De.push(I),ce.push(I),i.invalidateFramebuffer(i.DRAW_FRAMEBUFFER,ce)),i.invalidateFramebuffer(i.READ_FRAMEBUFFER,De))}if(t.bindFramebuffer(i.READ_FRAMEBUFFER,null),t.bindFramebuffer(i.DRAW_FRAMEBUFFER,null),B)for(let K=0;K<A.length;K++){t.bindFramebuffer(i.FRAMEBUFFER,H.__webglMultisampledFramebuffer),i.framebufferRenderbuffer(i.FRAMEBUFFER,i.COLOR_ATTACHMENT0+K,i.RENDERBUFFER,H.__webglColorRenderbuffer[K]);let te=n.get(A[K]).__webglTexture;t.bindFramebuffer(i.FRAMEBUFFER,H.__webglFramebuffer),i.framebufferTexture2D(i.DRAW_FRAMEBUFFER,i.COLOR_ATTACHMENT0+K,i.TEXTURE_2D,te,0)}t.bindFramebuffer(i.DRAW_FRAMEBUFFER,H.__webglMultisampledFramebuffer)}else if(C.depthBuffer&&C.resolveDepthBuffer===!1&&c){let A=C.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT;i.invalidateFramebuffer(i.DRAW_FRAMEBUFFER,[A])}}},this.setupDepthRenderbuffer=Le,this.setupFrameBufferTexture=se,this.useMultisampledRTT=ae}function kv(i,e){return{convert:function(t,n=Kr){let r,s=gt.getTransfer(n);if(t===Ei)return i.UNSIGNED_BYTE;if(t===jl)return i.UNSIGNED_SHORT_4_4_4_4;if(t===ql)return i.UNSIGNED_SHORT_5_5_5_1;if(t===Ih)return i.UNSIGNED_INT_5_9_9_9_REV;if(t===Lh)return i.UNSIGNED_INT_10F_11F_11F_REV;if(t===Ch)return i.BYTE;if(t===Ph)return i.SHORT;if(t===qs)return i.UNSIGNED_SHORT;if(t===Xl)return i.INT;if(t===Zr)return i.UNSIGNED_INT;if(t===ri)return i.FLOAT;if(t===Ys)return i.HALF_FLOAT;if(t===Gp)return i.ALPHA;if(t===Vp)return i.RGB;if(t===si)return i.RGBA;if(t===Za)return i.DEPTH_COMPONENT;if(t===Ka)return i.DEPTH_STENCIL;if(t===Yl)return i.RED;if(t===Jl)return i.RED_INTEGER;if(t===Wp)return i.RG;if(t===Dh)return i.RG_INTEGER;if(t===Uh)return i.RGBA_INTEGER;if(t===Zl||t===Kl||t===$l||t===Ql)if(s===yt){if(r=e.get("WEBGL_compressed_texture_s3tc_srgb"),r===null)return null;if(t===Zl)return r.COMPRESSED_SRGB_S3TC_DXT1_EXT;if(t===Kl)return r.COMPRESSED_SRGB_ALPHA_S3TC_DXT1_EXT;if(t===$l)return r.COMPRESSED_SRGB_ALPHA_S3TC_DXT3_EXT;if(t===Ql)return r.COMPRESSED_SRGB_ALPHA_S3TC_DXT5_EXT}else{if(r=e.get("WEBGL_compressed_texture_s3tc"),r===null)return null;if(t===Zl)return r.COMPRESSED_RGB_S3TC_DXT1_EXT;if(t===Kl)return r.COMPRESSED_RGBA_S3TC_DXT1_EXT;if(t===$l)return r.COMPRESSED_RGBA_S3TC_DXT3_EXT;if(t===Ql)return r.COMPRESSED_RGBA_S3TC_DXT5_EXT}if(t===Nh||t===Fh||t===Bh||t===Oh){if(r=e.get("WEBGL_compressed_texture_pvrtc"),r===null)return null;if(t===Nh)return r.COMPRESSED_RGB_PVRTC_4BPPV1_IMG;if(t===Fh)return r.COMPRESSED_RGB_PVRTC_2BPPV1_IMG;if(t===Bh)return r.COMPRESSED_RGBA_PVRTC_4BPPV1_IMG;if(t===Oh)return r.COMPRESSED_RGBA_PVRTC_2BPPV1_IMG}if(t===zh||t===kh||t===Hh){if(r=e.get("WEBGL_compressed_texture_etc"),r===null)return null;if(t===zh||t===kh)return s===yt?r.COMPRESSED_SRGB8_ETC2:r.COMPRESSED_RGB8_ETC2;if(t===Hh)return s===yt?r.COMPRESSED_SRGB8_ALPHA8_ETC2_EAC:r.COMPRESSED_RGBA8_ETC2_EAC}if(t===Gh||t===Vh||t===Wh||t===Xh||t===jh||t===qh||t===Yh||t===Jh||t===Zh||t===Kh||t===$h||t===Qh||t===eu||t===tu){if(r=e.get("WEBGL_compressed_texture_astc"),r===null)return null;if(t===Gh)return s===yt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_4x4_KHR:r.COMPRESSED_RGBA_ASTC_4x4_KHR;if(t===Vh)return s===yt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_5x4_KHR:r.COMPRESSED_RGBA_ASTC_5x4_KHR;if(t===Wh)return s===yt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_5x5_KHR:r.COMPRESSED_RGBA_ASTC_5x5_KHR;if(t===Xh)return s===yt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_6x5_KHR:r.COMPRESSED_RGBA_ASTC_6x5_KHR;if(t===jh)return s===yt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_6x6_KHR:r.COMPRESSED_RGBA_ASTC_6x6_KHR;if(t===qh)return s===yt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_8x5_KHR:r.COMPRESSED_RGBA_ASTC_8x5_KHR;if(t===Yh)return s===yt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_8x6_KHR:r.COMPRESSED_RGBA_ASTC_8x6_KHR;if(t===Jh)return s===yt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_8x8_KHR:r.COMPRESSED_RGBA_ASTC_8x8_KHR;if(t===Zh)return s===yt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_10x5_KHR:r.COMPRESSED_RGBA_ASTC_10x5_KHR;if(t===Kh)return s===yt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_10x6_KHR:r.COMPRESSED_RGBA_ASTC_10x6_KHR;if(t===$h)return s===yt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_10x8_KHR:r.COMPRESSED_RGBA_ASTC_10x8_KHR;if(t===Qh)return s===yt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_10x10_KHR:r.COMPRESSED_RGBA_ASTC_10x10_KHR;if(t===eu)return s===yt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_12x10_KHR:r.COMPRESSED_RGBA_ASTC_12x10_KHR;if(t===tu)return s===yt?r.COMPRESSED_SRGB8_ALPHA8_ASTC_12x12_KHR:r.COMPRESSED_RGBA_ASTC_12x12_KHR}if(t===nu||t===iu||t===ru){if(r=e.get("EXT_texture_compression_bptc"),r===null)return null;if(t===nu)return s===yt?r.COMPRESSED_SRGB_ALPHA_BPTC_UNORM_EXT:r.COMPRESSED_RGBA_BPTC_UNORM_EXT;if(t===iu)return r.COMPRESSED_RGB_BPTC_SIGNED_FLOAT_EXT;if(t===ru)return r.COMPRESSED_RGB_BPTC_UNSIGNED_FLOAT_EXT}if(t===su||t===au||t===ou||t===lu){if(r=e.get("EXT_texture_compression_rgtc"),r===null)return null;if(t===su)return r.COMPRESSED_RED_RGTC1_EXT;if(t===au)return r.COMPRESSED_SIGNED_RED_RGTC1_EXT;if(t===ou)return r.COMPRESSED_RED_GREEN_RGTC2_EXT;if(t===lu)return r.COMPRESSED_SIGNED_RED_GREEN_RGTC2_EXT}return t===Js?i.UNSIGNED_INT_24_8:i[t]!==void 0?i[t]:null}}}var Cu=class{constructor(){this.texture=null,this.mesh=null,this.depthNear=0,this.depthFar=0}init(e,t){if(this.texture===null){let n=new Da(e.texture);e.depthNear===t.depthNear&&e.depthFar===t.depthFar||(this.depthNear=e.depthNear,this.depthFar=e.depthFar),this.texture=n}}getMesh(e){if(this.texture!==null&&this.mesh===null){let t=e.cameras[0].viewport,n=new Et({vertexShader:`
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

}`,uniforms:{depthColor:{value:this.texture},depthWidth:{value:t.z},depthHeight:{value:t.w}}});this.mesh=new tt(new Lt(20,20),n)}return this.mesh}reset(){this.texture=null,this.mesh=null}getDepthTexture(){return this.texture}},Pu=class extends Gi{constructor(e,t){super();let n=this,r=null,s=1,a=null,o="local-floor",c=1,h=null,l=null,u=null,d=null,p=null,f=null,g=typeof XRWebGLBinding!="undefined",m=new Cu,v={},x=t.getContextAttributes(),_=null,b=null,w=[],P=[],F=new me,N=null,L=new an;L.viewport=new Mt;let W=new an;W.viewport=new Mt;let Z=[L,W],O=new Dl,le=null,j=null;function $(ce){let ue=P.indexOf(ce.inputSource);if(ue===-1)return;let ae=w[ue];ae!==void 0&&(ae.update(ce.inputSource,ce.frame,h||a),ae.dispatchEvent({type:ce.type,data:ce.inputSource}))}function Q(){r.removeEventListener("select",$),r.removeEventListener("selectstart",$),r.removeEventListener("selectend",$),r.removeEventListener("squeeze",$),r.removeEventListener("squeezestart",$),r.removeEventListener("squeezeend",$),r.removeEventListener("end",Q),r.removeEventListener("inputsourceschange",fe);for(let ce=0;ce<w.length;ce++){let ue=P[ce];ue!==null&&(P[ce]=null,w[ce].disconnect(ue))}le=null,j=null,m.reset();for(let ce in v)delete v[ce];e.setRenderTarget(_),p=null,d=null,u=null,r=null,b=null,De.stop(),n.isPresenting=!1,e.setPixelRatio(N),e.setSize(F.width,F.height,!1),n.dispatchEvent({type:"sessionend"})}function fe(ce){for(let ue=0;ue<ce.removed.length;ue++){let ae=ce.removed[ue],Oe=P.indexOf(ae);Oe>=0&&(P[Oe]=null,w[Oe].disconnect(ae))}for(let ue=0;ue<ce.added.length;ue++){let ae=ce.added[ue],Oe=P.indexOf(ae);if(Oe===-1){for(let C=0;C<w.length;C++){if(C>=P.length){P.push(ae),Oe=C;break}if(P[C]===null){P[C]=ae,Oe=C;break}}if(Oe===-1)break}let Ze=w[Oe];Ze&&Ze.connect(ae)}}this.cameraAutoUpdate=!0,this.enabled=!1,this.isPresenting=!1,this.getController=function(ce){let ue=w[ce];return ue===void 0&&(ue=new Os,w[ce]=ue),ue.getTargetRaySpace()},this.getControllerGrip=function(ce){let ue=w[ce];return ue===void 0&&(ue=new Os,w[ce]=ue),ue.getGripSpace()},this.getHand=function(ce){let ue=w[ce];return ue===void 0&&(ue=new Os,w[ce]=ue),ue.getHandSpace()},this.setFramebufferScaleFactor=function(ce){s=ce,n.isPresenting===!0&&console.warn("THREE.WebXRManager: Cannot change framebuffer scale while presenting.")},this.setReferenceSpaceType=function(ce){o=ce,n.isPresenting===!0&&console.warn("THREE.WebXRManager: Cannot change reference space type while presenting.")},this.getReferenceSpace=function(){return h||a},this.setReferenceSpace=function(ce){h=ce},this.getBaseLayer=function(){return d!==null?d:p},this.getBinding=function(){return u===null&&g&&(u=new XRWebGLBinding(r,t)),u},this.getFrame=function(){return f},this.getSession=function(){return r},this.setSession=async function(ce){if(r=ce,r!==null){if(_=e.getRenderTarget(),r.addEventListener("select",$),r.addEventListener("selectstart",$),r.addEventListener("selectend",$),r.addEventListener("squeeze",$),r.addEventListener("squeezestart",$),r.addEventListener("squeezeend",$),r.addEventListener("end",Q),r.addEventListener("inputsourceschange",fe),x.xrCompatible!==!0&&await t.makeXRCompatible(),N=e.getPixelRatio(),e.getSize(F),g&&"createProjectionLayer"in XRWebGLBinding.prototype){let ue=null,ae=null,Oe=null;x.depth&&(Oe=x.stencil?t.DEPTH24_STENCIL8:t.DEPTH_COMPONENT24,ue=x.stencil?Ka:Za,ae=x.stencil?Js:Zr);let Ze={colorFormat:t.RGBA8,depthFormat:Oe,scaleFactor:s};u=this.getBinding(),d=u.createProjectionLayer(Ze),r.updateRenderState({layers:[d]}),e.setPixelRatio(1),e.setSize(d.textureWidth,d.textureHeight,!1),b=new dn(d.textureWidth,d.textureHeight,{format:si,type:Ei,depthTexture:new La(d.textureWidth,d.textureHeight,ae,void 0,void 0,void 0,void 0,void 0,void 0,ue),stencilBuffer:x.stencil,colorSpace:e.outputColorSpace,samples:x.antialias?4:0,resolveDepthBuffer:d.ignoreDepthValues===!1,resolveStencilBuffer:d.ignoreDepthValues===!1})}else{let ue={antialias:x.antialias,alpha:!0,depth:x.depth,stencil:x.stencil,framebufferScaleFactor:s};p=new XRWebGLLayer(r,t,ue),r.updateRenderState({baseLayer:p}),e.setPixelRatio(1),e.setSize(p.framebufferWidth,p.framebufferHeight,!1),b=new dn(p.framebufferWidth,p.framebufferHeight,{format:si,type:Ei,colorSpace:e.outputColorSpace,stencilBuffer:x.stencil,resolveDepthBuffer:p.ignoreDepthValues===!1,resolveStencilBuffer:p.ignoreDepthValues===!1})}b.isXRRenderTarget=!0,this.setFoveation(c),h=null,a=await r.requestReferenceSpace(o),De.setContext(r),De.start(),n.isPresenting=!0,n.dispatchEvent({type:"sessionstart"})}},this.getEnvironmentBlendMode=function(){if(r!==null)return r.environmentBlendMode},this.getDepthTexture=function(){return m.getDepthTexture()};let se=new R,ye=new R;function ke(ce,ue){ue===null?ce.matrixWorld.copy(ce.matrix):ce.matrixWorld.multiplyMatrices(ue.matrixWorld,ce.matrix),ce.matrixWorldInverse.copy(ce.matrixWorld).invert()}this.updateCamera=function(ce){if(r===null)return;let ue=ce.near,ae=ce.far;m.texture!==null&&(m.depthNear>0&&(ue=m.depthNear),m.depthFar>0&&(ae=m.depthFar)),O.near=W.near=L.near=ue,O.far=W.far=L.far=ae,le===O.near&&j===O.far||(r.updateRenderState({depthNear:O.near,depthFar:O.far}),le=O.near,j=O.far),O.layers.mask=6|ce.layers.mask,L.layers.mask=3&O.layers.mask,W.layers.mask=5&O.layers.mask;let Oe=ce.parent,Ze=O.cameras;ke(O,Oe);for(let C=0;C<Ze.length;C++)ke(Ze[C],Oe);Ze.length===2?(function(C,A,z){se.setFromMatrixPosition(A.matrixWorld),ye.setFromMatrixPosition(z.matrixWorld);let k=se.distanceTo(ye),T=A.projectionMatrix.elements,I=z.projectionMatrix.elements,H=T[14]/(T[10]-1),B=T[14]/(T[10]+1),oe=(T[9]+1)/T[5],K=(T[9]-1)/T[5],te=(T[8]-1)/T[0],ge=(I[8]+1)/I[0],Te=H*te,xe=H*ge,Ie=k/(-te+ge),ze=Ie*-te;if(A.matrixWorld.decompose(C.position,C.quaternion,C.scale),C.translateX(ze),C.translateZ(Ie),C.matrixWorld.compose(C.position,C.quaternion,C.scale),C.matrixWorldInverse.copy(C.matrixWorld).invert(),T[10]===-1)C.projectionMatrix.copy(A.projectionMatrix),C.projectionMatrixInverse.copy(A.projectionMatrixInverse);else{let Ve=H+Ie,nt=B+Ie,rt=Te-ze,pt=xe+(k-ze),we=oe*B/nt*Ve,je=K*B/nt*Ve;C.projectionMatrix.makePerspective(rt,pt,we,je,Ve,nt),C.projectionMatrixInverse.copy(C.projectionMatrix).invert()}})(O,L,W):O.projectionMatrix.copy(L.projectionMatrix),(function(C,A,z){z===null?C.matrix.copy(A.matrixWorld):(C.matrix.copy(z.matrixWorld),C.matrix.invert(),C.matrix.multiply(A.matrixWorld)),C.matrix.decompose(C.position,C.quaternion,C.scale),C.updateMatrixWorld(!0),C.projectionMatrix.copy(A.projectionMatrix),C.projectionMatrixInverse.copy(A.projectionMatrixInverse),C.isPerspectiveCamera&&(C.fov=2*Ls*Math.atan(1/C.projectionMatrix.elements[5]),C.zoom=1)})(ce,O,Oe)},this.getCamera=function(){return O},this.getFoveation=function(){if(d!==null||p!==null)return c},this.setFoveation=function(ce){c=ce,d!==null&&(d.fixedFoveation=ce),p!==null&&p.fixedFoveation!==void 0&&(p.fixedFoveation=ce)},this.hasDepthSensing=function(){return m.texture!==null},this.getDepthSensingMesh=function(){return m.getMesh(O)},this.getCameraTexture=function(ce){return v[ce]};let Le=null,De=new Df;De.setAnimationLoop(function(ce,ue){if(l=ue.getViewerPose(h||a),f=ue,l!==null){let ae=l.views;p!==null&&(e.setRenderTargetFramebuffer(b,p.framebuffer),e.setRenderTarget(b));let Oe=!1;ae.length!==O.cameras.length&&(O.cameras.length=0,Oe=!0);for(let C=0;C<ae.length;C++){let A=ae[C],z=null;if(p!==null)z=p.getViewport(A);else{let T=u.getViewSubImage(d,A);z=T.viewport,C===0&&(e.setRenderTargetTextures(b,T.colorTexture,T.depthStencilTexture),e.setRenderTarget(b))}let k=Z[C];k===void 0&&(k=new an,k.layers.enable(C),k.viewport=new Mt,Z[C]=k),k.matrix.fromArray(A.transform.matrix),k.matrix.decompose(k.position,k.quaternion,k.scale),k.projectionMatrix.fromArray(A.projectionMatrix),k.projectionMatrixInverse.copy(k.projectionMatrix).invert(),k.viewport.set(z.x,z.y,z.width,z.height),C===0&&(O.matrix.copy(k.matrix),O.matrix.decompose(O.position,O.quaternion,O.scale)),Oe===!0&&O.cameras.push(k)}let Ze=r.enabledFeatures;if(Ze&&Ze.includes("depth-sensing")&&r.depthUsage=="gpu-optimized"&&g){u=n.getBinding();let C=u.getDepthInformation(ae[0]);C&&C.isValid&&C.texture&&m.init(C,r.renderState)}if(Ze&&Ze.includes("camera-access")&&g){e.state.unbindTexture(),u=n.getBinding();for(let C=0;C<ae.length;C++){let A=ae[C].camera;if(A){let z=v[A];z||(z=new Da,v[A]=z);let k=u.getCameraImage(A);z.sourceTexture=k}}}}for(let ae=0;ae<w.length;ae++){let Oe=P[ae],Ze=w[ae];Oe!==null&&Ze!==void 0&&Ze.update(Oe,ue,h||a)}Le&&Le(ce,ue),ue.detectedPlanes&&n.dispatchEvent({type:"planesdetected",data:ue}),f=null}),this.setAnimationLoop=function(ce){Le=ce},this.dispose=function(){}}},ts=new nn,Hv=new Ye;function Gv(i,e){function t(r,s){r.matrixAutoUpdate===!0&&r.updateMatrix(),s.value.copy(r.matrix)}function n(r,s){r.opacity.value=s.opacity,s.color&&r.diffuse.value.copy(s.color),s.emissive&&r.emissive.value.copy(s.emissive).multiplyScalar(s.emissiveIntensity),s.map&&(r.map.value=s.map,t(s.map,r.mapTransform)),s.alphaMap&&(r.alphaMap.value=s.alphaMap,t(s.alphaMap,r.alphaMapTransform)),s.bumpMap&&(r.bumpMap.value=s.bumpMap,t(s.bumpMap,r.bumpMapTransform),r.bumpScale.value=s.bumpScale,s.side===Xt&&(r.bumpScale.value*=-1)),s.normalMap&&(r.normalMap.value=s.normalMap,t(s.normalMap,r.normalMapTransform),r.normalScale.value.copy(s.normalScale),s.side===Xt&&r.normalScale.value.negate()),s.displacementMap&&(r.displacementMap.value=s.displacementMap,t(s.displacementMap,r.displacementMapTransform),r.displacementScale.value=s.displacementScale,r.displacementBias.value=s.displacementBias),s.emissiveMap&&(r.emissiveMap.value=s.emissiveMap,t(s.emissiveMap,r.emissiveMapTransform)),s.specularMap&&(r.specularMap.value=s.specularMap,t(s.specularMap,r.specularMapTransform)),s.alphaTest>0&&(r.alphaTest.value=s.alphaTest);let a=e.get(s),o=a.envMap,c=a.envMapRotation;o&&(r.envMap.value=o,ts.copy(c),ts.x*=-1,ts.y*=-1,ts.z*=-1,o.isCubeTexture&&o.isRenderTargetTexture===!1&&(ts.y*=-1,ts.z*=-1),r.envMapRotation.value.setFromMatrix4(Hv.makeRotationFromEuler(ts)),r.flipEnvMap.value=o.isCubeTexture&&o.isRenderTargetTexture===!1?-1:1,r.reflectivity.value=s.reflectivity,r.ior.value=s.ior,r.refractionRatio.value=s.refractionRatio),s.lightMap&&(r.lightMap.value=s.lightMap,r.lightMapIntensity.value=s.lightMapIntensity,t(s.lightMap,r.lightMapTransform)),s.aoMap&&(r.aoMap.value=s.aoMap,r.aoMapIntensity.value=s.aoMapIntensity,t(s.aoMap,r.aoMapTransform))}return{refreshFogUniforms:function(r,s){s.color.getRGB(r.fogColor.value,pu(i)),s.isFog?(r.fogNear.value=s.near,r.fogFar.value=s.far):s.isFogExp2&&(r.fogDensity.value=s.density)},refreshMaterialUniforms:function(r,s,a,o,c){s.isMeshBasicMaterial||s.isMeshLambertMaterial?n(r,s):s.isMeshToonMaterial?(n(r,s),(function(h,l){l.gradientMap&&(h.gradientMap.value=l.gradientMap)})(r,s)):s.isMeshPhongMaterial?(n(r,s),(function(h,l){h.specular.value.copy(l.specular),h.shininess.value=Math.max(l.shininess,1e-4)})(r,s)):s.isMeshStandardMaterial?(n(r,s),(function(h,l){h.metalness.value=l.metalness,l.metalnessMap&&(h.metalnessMap.value=l.metalnessMap,t(l.metalnessMap,h.metalnessMapTransform)),h.roughness.value=l.roughness,l.roughnessMap&&(h.roughnessMap.value=l.roughnessMap,t(l.roughnessMap,h.roughnessMapTransform)),l.envMap&&(h.envMapIntensity.value=l.envMapIntensity)})(r,s),s.isMeshPhysicalMaterial&&(function(h,l,u){h.ior.value=l.ior,l.sheen>0&&(h.sheenColor.value.copy(l.sheenColor).multiplyScalar(l.sheen),h.sheenRoughness.value=l.sheenRoughness,l.sheenColorMap&&(h.sheenColorMap.value=l.sheenColorMap,t(l.sheenColorMap,h.sheenColorMapTransform)),l.sheenRoughnessMap&&(h.sheenRoughnessMap.value=l.sheenRoughnessMap,t(l.sheenRoughnessMap,h.sheenRoughnessMapTransform))),l.clearcoat>0&&(h.clearcoat.value=l.clearcoat,h.clearcoatRoughness.value=l.clearcoatRoughness,l.clearcoatMap&&(h.clearcoatMap.value=l.clearcoatMap,t(l.clearcoatMap,h.clearcoatMapTransform)),l.clearcoatRoughnessMap&&(h.clearcoatRoughnessMap.value=l.clearcoatRoughnessMap,t(l.clearcoatRoughnessMap,h.clearcoatRoughnessMapTransform)),l.clearcoatNormalMap&&(h.clearcoatNormalMap.value=l.clearcoatNormalMap,t(l.clearcoatNormalMap,h.clearcoatNormalMapTransform),h.clearcoatNormalScale.value.copy(l.clearcoatNormalScale),l.side===Xt&&h.clearcoatNormalScale.value.negate())),l.dispersion>0&&(h.dispersion.value=l.dispersion),l.iridescence>0&&(h.iridescence.value=l.iridescence,h.iridescenceIOR.value=l.iridescenceIOR,h.iridescenceThicknessMinimum.value=l.iridescenceThicknessRange[0],h.iridescenceThicknessMaximum.value=l.iridescenceThicknessRange[1],l.iridescenceMap&&(h.iridescenceMap.value=l.iridescenceMap,t(l.iridescenceMap,h.iridescenceMapTransform)),l.iridescenceThicknessMap&&(h.iridescenceThicknessMap.value=l.iridescenceThicknessMap,t(l.iridescenceThicknessMap,h.iridescenceThicknessMapTransform))),l.transmission>0&&(h.transmission.value=l.transmission,h.transmissionSamplerMap.value=u.texture,h.transmissionSamplerSize.value.set(u.width,u.height),l.transmissionMap&&(h.transmissionMap.value=l.transmissionMap,t(l.transmissionMap,h.transmissionMapTransform)),h.thickness.value=l.thickness,l.thicknessMap&&(h.thicknessMap.value=l.thicknessMap,t(l.thicknessMap,h.thicknessMapTransform)),h.attenuationDistance.value=l.attenuationDistance,h.attenuationColor.value.copy(l.attenuationColor)),l.anisotropy>0&&(h.anisotropyVector.value.set(l.anisotropy*Math.cos(l.anisotropyRotation),l.anisotropy*Math.sin(l.anisotropyRotation)),l.anisotropyMap&&(h.anisotropyMap.value=l.anisotropyMap,t(l.anisotropyMap,h.anisotropyMapTransform))),h.specularIntensity.value=l.specularIntensity,h.specularColor.value.copy(l.specularColor),l.specularColorMap&&(h.specularColorMap.value=l.specularColorMap,t(l.specularColorMap,h.specularColorMapTransform)),l.specularIntensityMap&&(h.specularIntensityMap.value=l.specularIntensityMap,t(l.specularIntensityMap,h.specularIntensityMapTransform))})(r,s,c)):s.isMeshMatcapMaterial?(n(r,s),(function(h,l){l.matcap&&(h.matcap.value=l.matcap)})(r,s)):s.isMeshDepthMaterial?n(r,s):s.isMeshDistanceMaterial?(n(r,s),(function(h,l){let u=e.get(l).light;h.referencePosition.value.setFromMatrixPosition(u.matrixWorld),h.nearDistance.value=u.shadow.camera.near,h.farDistance.value=u.shadow.camera.far})(r,s)):s.isMeshNormalMaterial?n(r,s):s.isLineBasicMaterial?((function(h,l){h.diffuse.value.copy(l.color),h.opacity.value=l.opacity,l.map&&(h.map.value=l.map,t(l.map,h.mapTransform))})(r,s),s.isLineDashedMaterial&&(function(h,l){h.dashSize.value=l.dashSize,h.totalSize.value=l.dashSize+l.gapSize,h.scale.value=l.scale})(r,s)):s.isPointsMaterial?(function(h,l,u,d){h.diffuse.value.copy(l.color),h.opacity.value=l.opacity,h.size.value=l.size*u,h.scale.value=.5*d,l.map&&(h.map.value=l.map,t(l.map,h.uvTransform)),l.alphaMap&&(h.alphaMap.value=l.alphaMap,t(l.alphaMap,h.alphaMapTransform)),l.alphaTest>0&&(h.alphaTest.value=l.alphaTest)})(r,s,a,o):s.isSpriteMaterial?(function(h,l){h.diffuse.value.copy(l.color),h.opacity.value=l.opacity,h.rotation.value=l.rotation,l.map&&(h.map.value=l.map,t(l.map,h.mapTransform)),l.alphaMap&&(h.alphaMap.value=l.alphaMap,t(l.alphaMap,h.alphaMapTransform)),l.alphaTest>0&&(h.alphaTest.value=l.alphaTest)})(r,s):s.isShadowMaterial?(r.color.value.copy(s.color),r.opacity.value=s.opacity):s.isShaderMaterial&&(s.uniformsNeedUpdate=!1)}}}function Vv(i,e,t,n){let r={},s={},a=[],o=i.getParameter(i.MAX_UNIFORM_BUFFER_BINDINGS);function c(u,d,p,f){let g=u.value,m=d+"_"+p;if(f[m]===void 0)return f[m]=typeof g=="number"||typeof g=="boolean"?g:g.clone(),!0;{let v=f[m];if(typeof g=="number"||typeof g=="boolean"){if(v!==g)return f[m]=g,!0}else if(v.equals(g)===!1)return v.copy(g),!0}return!1}function h(u){let d={boundary:0,storage:0};return typeof u=="number"||typeof u=="boolean"?(d.boundary=4,d.storage=4):u.isVector2?(d.boundary=8,d.storage=8):u.isVector3||u.isColor?(d.boundary=16,d.storage=12):u.isVector4?(d.boundary=16,d.storage=16):u.isMatrix3?(d.boundary=48,d.storage=48):u.isMatrix4?(d.boundary=64,d.storage=64):u.isTexture?console.warn("THREE.WebGLRenderer: Texture samplers can not be part of an uniforms group."):console.warn("THREE.WebGLRenderer: Unsupported uniform value type.",u),d}function l(u){let d=u.target;d.removeEventListener("dispose",l);let p=a.indexOf(d.__bindingPointIndex);a.splice(p,1),i.deleteBuffer(r[d.id]),delete r[d.id],delete s[d.id]}return{bind:function(u,d){let p=d.program;n.uniformBlockBinding(u,p)},update:function(u,d){let p=r[u.id];p===void 0&&((function(m){let v=m.uniforms,x=0,_=16;for(let w=0,P=v.length;w<P;w++){let F=Array.isArray(v[w])?v[w]:[v[w]];for(let N=0,L=F.length;N<L;N++){let W=F[N],Z=Array.isArray(W.value)?W.value:[W.value];for(let O=0,le=Z.length;O<le;O++){let j=h(Z[O]),$=x%_,Q=$%j.boundary,fe=$+Q;x+=Q,fe!==0&&_-fe<j.storage&&(x+=_-fe),W.__data=new Float32Array(j.storage/Float32Array.BYTES_PER_ELEMENT),W.__offset=x,x+=j.storage}}}let b=x%_;b>0&&(x+=_-b),m.__size=x,m.__cache={}})(u),p=(function(m){let v=(function(){for(let w=0;w<o;w++)if(a.indexOf(w)===-1)return a.push(w),w;return console.error("THREE.WebGLRenderer: Maximum number of simultaneously usable uniforms groups reached."),0})();m.__bindingPointIndex=v;let x=i.createBuffer(),_=m.__size,b=m.usage;return i.bindBuffer(i.UNIFORM_BUFFER,x),i.bufferData(i.UNIFORM_BUFFER,_,b),i.bindBuffer(i.UNIFORM_BUFFER,null),i.bindBufferBase(i.UNIFORM_BUFFER,v,x),x})(u),r[u.id]=p,u.addEventListener("dispose",l));let f=d.program;n.updateUBOMapping(u,f);let g=e.render.frame;s[u.id]!==g&&((function(m){let v=r[m.id],x=m.uniforms,_=m.__cache;i.bindBuffer(i.UNIFORM_BUFFER,v);for(let b=0,w=x.length;b<w;b++){let P=Array.isArray(x[b])?x[b]:[x[b]];for(let F=0,N=P.length;F<N;F++){let L=P[F];if(c(L,b,F,_)===!0){let W=L.__offset,Z=Array.isArray(L.value)?L.value:[L.value],O=0;for(let le=0;le<Z.length;le++){let j=Z[le],$=h(j);typeof j=="number"||typeof j=="boolean"?(L.__data[0]=j,i.bufferSubData(i.UNIFORM_BUFFER,W+O,L.__data)):j.isMatrix3?(L.__data[0]=j.elements[0],L.__data[1]=j.elements[1],L.__data[2]=j.elements[2],L.__data[3]=0,L.__data[4]=j.elements[3],L.__data[5]=j.elements[4],L.__data[6]=j.elements[5],L.__data[7]=0,L.__data[8]=j.elements[6],L.__data[9]=j.elements[7],L.__data[10]=j.elements[8],L.__data[11]=0):(j.toArray(L.__data,O),O+=$.storage/Float32Array.BYTES_PER_ELEMENT)}i.bufferSubData(i.UNIFORM_BUFFER,W,L.__data)}}}i.bindBuffer(i.UNIFORM_BUFFER,null)})(u),s[u.id]=g)},dispose:function(){for(let u in r)i.deleteBuffer(r[u]);a=[],r={},s={}}}}var ic=class{constructor(e={}){let{canvas:t=tf(),context:n=null,depth:r=!0,stencil:s=!1,alpha:a=!1,antialias:o=!1,premultipliedAlpha:c=!0,preserveDrawingBuffer:h=!1,powerPreference:l="default",failIfMajorPerformanceCaveat:u=!1,reversedDepthBuffer:d=!1}=e,p;if(this.isWebGLRenderer=!0,n!==null){if(typeof WebGLRenderingContext!="undefined"&&n instanceof WebGLRenderingContext)throw new Error("THREE.WebGLRenderer: WebGL 1 is not supported since r163.");p=n.getContextAttributes().alpha}else p=a;let f=new Uint32Array(4),g=new Int32Array(4),m=null,v=null,x=[],_=[];this.domElement=t,this.debug={checkShaderErrors:!0,onShaderError:null},this.autoClear=!0,this.autoClearColor=!0,this.autoClearDepth=!0,this.autoClearStencil=!0,this.sortObjects=!0,this.clippingPlanes=[],this.localClippingEnabled=!1,this.toneMapping=Yi,this.toneMappingExposure=1,this.transmissionResolutionScale=1;let b=this,w=!1;this._outputColorSpace=Ct;let P=0,F=0,N=null,L=-1,W=null,Z=new Mt,O=new Mt,le=null,j=new Ge(0),$=0,Q=t.width,fe=t.height,se=1,ye=null,ke=null,Le=new Mt(0,0,Q,fe),De=new Mt(0,0,Q,fe),ce=!1,ue=new _r,ae=!1,Oe=!1,Ze=new Ye,C=new R,A=new Mt,z={background:null,fog:null,environment:null,overrideMaterial:null,isScene:!0},k=!1;function T(){return N===null?se:1}let I,H,B,oe,K,te,ge,Te,xe,Ie,ze,Ve,nt,rt,pt,we,je,$e,Ot,Ue,ft,Je,st,wt,G=n;function bt(y,D){return t.getContext(y,D)}try{let y={alpha:!0,depth:r,stencil:s,antialias:o,premultipliedAlpha:c,preserveDrawingBuffer:h,powerPreference:l,failIfMajorPerformanceCaveat:u};if("setAttribute"in t&&t.setAttribute("data-engine",`three.js r${"180"}`),t.addEventListener("webglcontextlost",ln,!1),t.addEventListener("webglcontextrestored",In,!1),t.addEventListener("webglcontextcreationerror",yn,!1),G===null){let D="webgl2";if(G=bt(D,y),G===null)throw bt(D)?new Error("Error creating WebGL context with your selected attributes."):new Error("Error creating WebGL context.")}}catch(y){throw console.error("THREE.WebGLRenderer: "+y.message),y}function Ut(){I=new Eg(G),I.init(),Je=new kv(G,I),H=new yg(G,I,e,Je),B=new Ov(G,I),H.reversedDepthBuffer&&d&&B.buffers.depth.setReversed(!0),oe=new Rg(G),K=new Rv,te=new zv(G,I,B,K,H,Je,oe),ge=new bg(b),Te=new Tg(b),xe=new mg(G),st=new xg(G,xe),Ie=new wg(G,xe,oe,st),ze=new Pg(G,Ie,xe,oe),Ot=new Cg(G,H,te),we=new Mg(K),Ve=new Av(b,ge,Te,I,H,st,we),nt=new Gv(b,K),rt=new Pv,pt=new Nv(I),$e=new vg(b,ge,Te,B,ze,p,c),je=new Fv(b,ze,H),wt=new Vv(G,oe,H,B),Ue=new _g(G,I,oe),ft=new Ag(G,I,oe),oe.programs=Ve.programs,b.capabilities=H,b.extensions=I,b.properties=K,b.renderLists=rt,b.shadowMap=je,b.state=B,b.info=oe}Ut();let xt=new Pu(b,G);function ln(y){y.preventDefault(),console.log("THREE.WebGLRenderer: Context Lost."),w=!0}function In(){console.log("THREE.WebGLRenderer: Context Restored."),w=!1;let y=oe.autoReset,D=je.enabled,q=je.autoUpdate,he=je.needsUpdate,ee=je.type;Ut(),oe.autoReset=y,je.enabled=D,je.autoUpdate=q,je.needsUpdate=he,je.type=ee}function yn(y){console.error("THREE.WebGLRenderer: A WebGL context could not be created. Reason: ",y.statusMessage)}function Jt(y){let D=y.target;D.removeEventListener("dispose",Jt),(function(q){(function(he){let ee=K.get(he).programs;ee!==void 0&&(ee.forEach(function(X){Ve.releaseProgram(X)}),he.isShaderMaterial&&Ve.releaseShaderCache(he))})(q),K.remove(q)})(D)}function qn(y,D,q){y.transparent===!0&&y.side===Dt&&y.forceSinglePass===!1?(y.side=Xt,y.needsUpdate=!0,_t(y,D,q),y.side=ii,y.needsUpdate=!0,_t(y,D,q),y.side=Dt):_t(y,D,q)}this.xr=xt,this.getContext=function(){return G},this.getContextAttributes=function(){return G.getContextAttributes()},this.forceContextLoss=function(){let y=I.get("WEBGL_lose_context");y&&y.loseContext()},this.forceContextRestore=function(){let y=I.get("WEBGL_lose_context");y&&y.restoreContext()},this.getPixelRatio=function(){return se},this.setPixelRatio=function(y){y!==void 0&&(se=y,this.setSize(Q,fe,!1))},this.getSize=function(y){return y.set(Q,fe)},this.setSize=function(y,D,q=!0){xt.isPresenting?console.warn("THREE.WebGLRenderer: Can't change size while VR device is presenting."):(Q=y,fe=D,t.width=Math.floor(y*se),t.height=Math.floor(D*se),q===!0&&(t.style.width=y+"px",t.style.height=D+"px"),this.setViewport(0,0,y,D))},this.getDrawingBufferSize=function(y){return y.set(Q*se,fe*se).floor()},this.setDrawingBufferSize=function(y,D,q){Q=y,fe=D,se=q,t.width=Math.floor(y*q),t.height=Math.floor(D*q),this.setViewport(0,0,y,D)},this.getCurrentViewport=function(y){return y.copy(Z)},this.getViewport=function(y){return y.copy(Le)},this.setViewport=function(y,D,q,he){y.isVector4?Le.set(y.x,y.y,y.z,y.w):Le.set(y,D,q,he),B.viewport(Z.copy(Le).multiplyScalar(se).round())},this.getScissor=function(y){return y.copy(De)},this.setScissor=function(y,D,q,he){y.isVector4?De.set(y.x,y.y,y.z,y.w):De.set(y,D,q,he),B.scissor(O.copy(De).multiplyScalar(se).round())},this.getScissorTest=function(){return ce},this.setScissorTest=function(y){B.setScissorTest(ce=y)},this.setOpaqueSort=function(y){ye=y},this.setTransparentSort=function(y){ke=y},this.getClearColor=function(y){return y.copy($e.getClearColor())},this.setClearColor=function(){$e.setClearColor(...arguments)},this.getClearAlpha=function(){return $e.getClearAlpha()},this.setClearAlpha=function(){$e.setClearAlpha(...arguments)},this.clear=function(y=!0,D=!0,q=!0){let he=0;if(y){let ee=!1;if(N!==null){let X=N.texture.format;ee=X===Uh||X===Dh||X===Jl}if(ee){let X=N.texture.type,ne=X===Ei||X===Zr||X===qs||X===Js||X===jl||X===ql,_e=$e.getClearColor(),Me=$e.getClearAlpha(),Re=_e.r,Ee=_e.g,He=_e.b;ne?(f[0]=Re,f[1]=Ee,f[2]=He,f[3]=Me,G.clearBufferuiv(G.COLOR,0,f)):(g[0]=Re,g[1]=Ee,g[2]=He,g[3]=Me,G.clearBufferiv(G.COLOR,0,g))}else he|=G.COLOR_BUFFER_BIT}D&&(he|=G.DEPTH_BUFFER_BIT),q&&(he|=G.STENCIL_BUFFER_BIT,this.state.buffers.stencil.setMask(4294967295)),G.clear(he)},this.clearColor=function(){this.clear(!0,!1,!1)},this.clearDepth=function(){this.clear(!1,!0,!1)},this.clearStencil=function(){this.clear(!1,!1,!0)},this.dispose=function(){t.removeEventListener("webglcontextlost",ln,!1),t.removeEventListener("webglcontextrestored",In,!1),t.removeEventListener("webglcontextcreationerror",yn,!1),$e.dispose(),rt.dispose(),pt.dispose(),K.dispose(),ge.dispose(),Te.dispose(),ze.dispose(),st.dispose(),wt.dispose(),Ve.dispose(),xt.dispose(),xt.removeEventListener("sessionstart",Yn),xt.removeEventListener("sessionend",Jn),Zt.stop()},this.renderBufferDirect=function(y,D,q,he,ee,X){D===null&&(D=z);let ne=ee.isMesh&&ee.matrixWorld.determinant()<0,_e=(function(Ce,Qe,Vt,lt,et){Qe.isScene!==!0&&(Qe=z),te.resetTextureUnits();let sn=Qe.fog,Qi=lt.isMeshStandardMaterial?Qe.environment:null,Pr=N===null?b.outputColorSpace:N.isXRRenderTarget===!0?N.texture.colorSpace:Vr,li=(lt.isMeshStandardMaterial?Te:ge).get(lt.envMap||Qi),Dn=lt.vertexColors===!0&&!!Vt.attributes.color&&Vt.attributes.color.itemSize===4,er=!!Vt.attributes.tangent&&(!!lt.normalMap||lt.anisotropy>0),Kn=!!Vt.morphAttributes.position,aa=!!Vt.morphAttributes.normal,$n=!!Vt.morphAttributes.color,tr=Yi;lt.toneMapped&&(N!==null&&N.isXRRenderTarget!==!0||(tr=b.toneMapping));let Ri=Vt.morphAttributes.position||Vt.morphAttributes.normal||Vt.morphAttributes.color,ls=Ri!==void 0?Ri.length:0,at=K.get(lt),ro=v.state.lights;if(ae===!0&&(Oe===!0||Ce!==W)){let vn=Ce===W&&lt.id===L;we.setState(lt,Ce,vn)}let bn=!1;lt.version===at.__version?at.needsLights&&at.lightsStateVersion!==ro.state.version||at.outputColorSpace!==Pr||et.isBatchedMesh&&at.batching===!1?bn=!0:et.isBatchedMesh||at.batching!==!0?et.isBatchedMesh&&at.batchingColor===!0&&et.colorTexture===null||et.isBatchedMesh&&at.batchingColor===!1&&et.colorTexture!==null||et.isInstancedMesh&&at.instancing===!1?bn=!0:et.isInstancedMesh||at.instancing!==!0?et.isSkinnedMesh&&at.skinning===!1?bn=!0:et.isSkinnedMesh||at.skinning!==!0?et.isInstancedMesh&&at.instancingColor===!0&&et.instanceColor===null||et.isInstancedMesh&&at.instancingColor===!1&&et.instanceColor!==null||et.isInstancedMesh&&at.instancingMorph===!0&&et.morphTexture===null||et.isInstancedMesh&&at.instancingMorph===!1&&et.morphTexture!==null||at.envMap!==li||lt.fog===!0&&at.fog!==sn?bn=!0:at.numClippingPlanes===void 0||at.numClippingPlanes===we.numPlanes&&at.numIntersection===we.numIntersection?(at.vertexAlphas!==Dn||at.vertexTangents!==er||at.morphTargets!==Kn||at.morphNormals!==aa||at.morphColors!==$n||at.toneMapping!==tr||at.morphTargetsCount!==ls)&&(bn=!0):bn=!0:bn=!0:bn=!0:bn=!0:(bn=!0,at.__version=lt.version);let ci=at.currentProgram;bn===!0&&(ci=_t(lt,Qe,et));let cs=!1,hi=!1,Ir=!1,Nt=ci.getUniforms(),mn=at.uniforms;if(B.useProgram(ci.program)&&(cs=!0,hi=!0,Ir=!0),lt.id!==L&&(L=lt.id,hi=!0),cs||W!==Ce){B.buffers.depth.getReversed()&&Ce.reversedDepth!==!0&&(Ce._reversedDepth=!0,Ce.updateProjectionMatrix()),Nt.setValue(G,"projectionMatrix",Ce.projectionMatrix),Nt.setValue(G,"viewMatrix",Ce.matrixWorldInverse);let vn=Nt.map.cameraPosition;vn!==void 0&&vn.setValue(G,C.setFromMatrixPosition(Ce.matrixWorld)),H.logarithmicDepthBuffer&&Nt.setValue(G,"logDepthBufFC",2/(Math.log(Ce.far+1)/Math.LN2)),(lt.isMeshPhongMaterial||lt.isMeshToonMaterial||lt.isMeshLambertMaterial||lt.isMeshBasicMaterial||lt.isMeshStandardMaterial||lt.isShaderMaterial)&&Nt.setValue(G,"isOrthographic",Ce.isOrthographicCamera===!0),W!==Ce&&(W=Ce,hi=!0,Ir=!0)}if(et.isSkinnedMesh){Nt.setOptional(G,et,"bindMatrix"),Nt.setOptional(G,et,"bindMatrixInverse");let vn=et.skeleton;vn&&(vn.boneTexture===null&&vn.computeBoneTexture(),Nt.setValue(G,"boneTexture",vn.boneTexture,te))}et.isBatchedMesh&&(Nt.setOptional(G,et,"batchingTexture"),Nt.setValue(G,"batchingTexture",et._matricesTexture,te),Nt.setOptional(G,et,"batchingIdTexture"),Nt.setValue(G,"batchingIdTexture",et._indirectTexture,te),Nt.setOptional(G,et,"batchingColorTexture"),et._colorsTexture!==null&&Nt.setValue(G,"batchingColorTexture",et._colorsTexture,te));let Un=Vt.morphAttributes;Un.position===void 0&&Un.normal===void 0&&Un.color===void 0||Ot.update(et,Vt,ci),(hi||at.receiveShadow!==et.receiveShadow)&&(at.receiveShadow=et.receiveShadow,Nt.setValue(G,"receiveShadow",et.receiveShadow)),lt.isMeshGouraudMaterial&&lt.envMap!==null&&(mn.envMap.value=li,mn.flipEnvMap.value=li.isCubeTexture&&li.isRenderTargetTexture===!1?-1:1),lt.isMeshStandardMaterial&&lt.envMap===null&&Qe.environment!==null&&(mn.envMapIntensity.value=Qe.environmentIntensity),hi&&(Nt.setValue(G,"toneMappingExposure",b.toneMappingExposure),at.needsLights&&(Kt=Ir,(gn=mn).ambientLightColor.needsUpdate=Kt,gn.lightProbe.needsUpdate=Kt,gn.directionalLights.needsUpdate=Kt,gn.directionalLightShadows.needsUpdate=Kt,gn.pointLights.needsUpdate=Kt,gn.pointLightShadows.needsUpdate=Kt,gn.spotLights.needsUpdate=Kt,gn.spotLightShadows.needsUpdate=Kt,gn.rectAreaLights.needsUpdate=Kt,gn.hemisphereLights.needsUpdate=Kt),sn&&lt.fog===!0&&nt.refreshFogUniforms(mn,sn),nt.refreshMaterialUniforms(mn,lt,se,fe,v.state.transmissionRenderTarget[Ce.id]),Ks.upload(G,$i(at),mn,te));var gn,Kt;if(lt.isShaderMaterial&&lt.uniformsNeedUpdate===!0&&(Ks.upload(G,$i(at),mn,te),lt.uniformsNeedUpdate=!1),lt.isSpriteMaterial&&Nt.setValue(G,"center",et.center),Nt.setValue(G,"modelViewMatrix",et.modelViewMatrix),Nt.setValue(G,"normalMatrix",et.normalMatrix),Nt.setValue(G,"modelMatrix",et.matrixWorld),lt.isShaderMaterial||lt.isRawShaderMaterial){let vn=lt.uniformsGroups;for(let hs=0,so=vn.length;hs<so;hs++){let oa=vn[hs];wt.update(oa,ci),wt.bind(oa,ci)}}return ci})(y,D,q,he,ee);B.setMaterial(he,ne);let Me=q.index,Re=1;if(he.wireframe===!0){if(Me=Ie.getWireframeAttribute(q),Me===void 0)return;Re=2}let Ee=q.drawRange,He=q.attributes.position,be=Ee.start*Re,Ne=(Ee.start+Ee.count)*Re;X!==null&&(be=Math.max(be,X.start*Re),Ne=Math.min(Ne,(X.start+X.count)*Re)),Me!==null?(be=Math.max(be,0),Ne=Math.min(Ne,Me.count)):He!=null&&(be=Math.max(be,0),Ne=Math.min(Ne,He.count));let Xe=Ne-be;if(Xe<0||Xe===1/0)return;let it;st.setup(ee,he,_e,q,Me);let qe=Ue;if(Me!==null&&(it=xe.get(Me),qe=ft,qe.setIndex(it)),ee.isMesh)he.wireframe===!0?(B.setLineWidth(he.wireframeLinewidth*T()),qe.setMode(G.LINES)):qe.setMode(G.TRIANGLES);else if(ee.isLine){let Ce=he.linewidth;Ce===void 0&&(Ce=1),B.setLineWidth(Ce*T()),ee.isLineSegments?qe.setMode(G.LINES):ee.isLineLoop?qe.setMode(G.LINE_LOOP):qe.setMode(G.LINE_STRIP)}else ee.isPoints?qe.setMode(G.POINTS):ee.isSprite&&qe.setMode(G.TRIANGLES);if(ee.isBatchedMesh)if(ee._multiDrawInstances!==null)Us("THREE.WebGLRenderer: renderMultiDrawInstances has been deprecated and will be removed in r184. Append to renderMultiDraw arguments and use indirection."),qe.renderMultiDrawInstances(ee._multiDrawStarts,ee._multiDrawCounts,ee._multiDrawCount,ee._multiDrawInstances);else if(I.get("WEBGL_multi_draw"))qe.renderMultiDraw(ee._multiDrawStarts,ee._multiDrawCounts,ee._multiDrawCount);else{let Ce=ee._multiDrawStarts,Qe=ee._multiDrawCounts,Vt=ee._multiDrawCount,lt=Me?xe.get(Me).bytesPerElement:1,et=K.get(he).currentProgram.getUniforms();for(let sn=0;sn<Vt;sn++)et.setValue(G,"_gl_DrawID",sn),qe.render(Ce[sn]/lt,Qe[sn])}else if(ee.isInstancedMesh)qe.renderInstances(be,Xe,ee.count);else if(q.isInstancedBufferGeometry){let Ce=q._maxInstanceCount!==void 0?q._maxInstanceCount:1/0,Qe=Math.min(q.instanceCount,Ce);qe.renderInstances(be,Xe,Qe)}else qe.render(be,Xe)},this.compile=function(y,D,q=null){q===null&&(q=y),v=pt.get(q),v.init(D),_.push(v),q.traverseVisible(function(ee){ee.isLight&&ee.layers.test(D.layers)&&(v.pushLight(ee),ee.castShadow&&v.pushShadow(ee))}),y!==q&&y.traverseVisible(function(ee){ee.isLight&&ee.layers.test(D.layers)&&(v.pushLight(ee),ee.castShadow&&v.pushShadow(ee))}),v.setupLights();let he=new Set;return y.traverse(function(ee){if(!(ee.isMesh||ee.isPoints||ee.isLine||ee.isSprite))return;let X=ee.material;if(X)if(Array.isArray(X))for(let ne=0;ne<X.length;ne++){let _e=X[ne];qn(_e,q,ee),he.add(_e)}else qn(X,q,ee),he.add(X)}),v=_.pop(),he},this.compileAsync=function(y,D,q=null){let he=this.compile(y,D,q);return new Promise(ee=>{function X(){he.forEach(function(ne){K.get(ne).currentProgram.isReady()&&he.delete(ne)}),he.size!==0?setTimeout(X,10):ee(y)}I.get("KHR_parallel_shader_compile")!==null?X():setTimeout(X,10)})};let Mn=null;function Yn(){Zt.stop()}function Jn(){Zt.start()}let Zt=new Df;function Zn(y,D,q,he){if(y.visible===!1)return;if(y.layers.test(D.layers)){if(y.isGroup)q=y.renderOrder;else if(y.isLOD)y.autoUpdate===!0&&y.update(D);else if(y.isLight)v.pushLight(y),y.castShadow&&v.pushShadow(y);else if(y.isSprite){if(!y.frustumCulled||ue.intersectsSprite(y)){he&&A.setFromMatrixPosition(y.matrixWorld).applyMatrix4(Ze);let X=ze.update(y),ne=y.material;ne.visible&&m.push(y,X,ne,q,A.z,null)}}else if((y.isMesh||y.isLine||y.isPoints)&&(!y.frustumCulled||ue.intersectsObject(y))){let X=ze.update(y),ne=y.material;if(he&&(y.boundingSphere!==void 0?(y.boundingSphere===null&&y.computeBoundingSphere(),A.copy(y.boundingSphere.center)):(X.boundingSphere===null&&X.computeBoundingSphere(),A.copy(X.boundingSphere.center)),A.applyMatrix4(y.matrixWorld).applyMatrix4(Ze)),Array.isArray(ne)){let _e=X.groups;for(let Me=0,Re=_e.length;Me<Re;Me++){let Ee=_e[Me],He=ne[Ee.materialIndex];He&&He.visible&&m.push(y,X,He,q,A.z,Ee)}}else ne.visible&&m.push(y,X,ne,q,A.z,null)}}let ee=y.children;for(let X=0,ne=ee.length;X<ne;X++)Zn(ee[X],D,q,he)}function Rr(y,D,q,he){let ee=y.opaque,X=y.transmissive,ne=y.transparent;v.setupLightsView(q),ae===!0&&we.setGlobalState(b.clippingPlanes,q),he&&B.viewport(Z.copy(he)),ee.length>0&&Ki(ee,D,q),X.length>0&&Ki(X,D,q),ne.length>0&&Ki(ne,D,q),B.buffers.depth.setTest(!0),B.buffers.depth.setMask(!0),B.buffers.color.setMask(!0),B.setPolygonOffset(!1)}function Ln(y,D,q,he){if((q.isScene===!0?q.overrideMaterial:null)!==null)return;v.state.transmissionRenderTarget[he.id]===void 0&&(v.state.transmissionRenderTarget[he.id]=new dn(1,1,{generateMipmaps:!0,type:I.has("EXT_color_buffer_half_float")||I.has("EXT_color_buffer_float")?Ys:Ei,minFilter:Ji,samples:4,stencilBuffer:s,resolveDepthBuffer:!1,resolveStencilBuffer:!1,colorSpace:gt.workingColorSpace}));let ee=v.state.transmissionRenderTarget[he.id],X=he.viewport||Z;ee.setSize(X.z*b.transmissionResolutionScale,X.w*b.transmissionResolutionScale);let ne=b.getRenderTarget(),_e=b.getActiveCubeFace(),Me=b.getActiveMipmapLevel();b.setRenderTarget(ee),b.getClearColor(j),$=b.getClearAlpha(),$<1&&b.setClearColor(16777215,.5),b.clear(),k&&$e.render(q);let Re=b.toneMapping;b.toneMapping=Yi;let Ee=he.viewport;if(he.viewport!==void 0&&(he.viewport=void 0),v.setupLightsView(he),ae===!0&&we.setGlobalState(b.clippingPlanes,he),Ki(y,q,he),te.updateMultisampleRenderTarget(ee),te.updateRenderTargetMipmap(ee),I.has("WEBGL_multisampled_render_to_texture")===!1){let He=!1;for(let be=0,Ne=D.length;be<Ne;be++){let Xe=D[be],it=Xe.object,qe=Xe.geometry,Ce=Xe.material,Qe=Xe.group;if(Ce.side===Dt&&it.layers.test(he.layers)){let Vt=Ce.side;Ce.side=Xt,Ce.needsUpdate=!0,Ai(it,q,he,qe,Ce,Qe),Ce.side=Vt,Ce.needsUpdate=!0,He=!0}}He===!0&&(te.updateMultisampleRenderTarget(ee),te.updateRenderTargetMipmap(ee))}b.setRenderTarget(ne,_e,Me),b.setClearColor(j,$),Ee!==void 0&&(he.viewport=Ee),b.toneMapping=Re}function Ki(y,D,q){let he=D.isScene===!0?D.overrideMaterial:null;for(let ee=0,X=y.length;ee<X;ee++){let ne=y[ee],_e=ne.object,Me=ne.geometry,Re=ne.group,Ee=ne.material;Ee.allowOverride===!0&&he!==null&&(Ee=he),_e.layers.test(q.layers)&&Ai(_e,D,q,Me,Ee,Re)}}function Ai(y,D,q,he,ee,X){y.onBeforeRender(b,D,q,he,ee,X),y.modelViewMatrix.multiplyMatrices(q.matrixWorldInverse,y.matrixWorld),y.normalMatrix.getNormalMatrix(y.modelViewMatrix),ee.onBeforeRender(b,D,q,he,y,X),ee.transparent===!0&&ee.side===Dt&&ee.forceSinglePass===!1?(ee.side=Xt,ee.needsUpdate=!0,b.renderBufferDirect(q,D,he,ee,y,X),ee.side=ii,ee.needsUpdate=!0,b.renderBufferDirect(q,D,he,ee,y,X),ee.side=Dt):b.renderBufferDirect(q,D,he,ee,y,X),y.onAfterRender(b,D,q,he,ee,X)}function _t(y,D,q){D.isScene!==!0&&(D=z);let he=K.get(y),ee=v.state.lights,X=v.state.shadowsArray,ne=ee.state.version,_e=Ve.getParameters(y,ee.state,X,D,q),Me=Ve.getProgramCacheKey(_e),Re=he.programs;he.environment=y.isMeshStandardMaterial?D.environment:null,he.fog=D.fog,he.envMap=(y.isMeshStandardMaterial?Te:ge).get(y.envMap||he.environment),he.envMapRotation=he.environment!==null&&y.envMap===null?D.environmentRotation:y.envMapRotation,Re===void 0&&(y.addEventListener("dispose",Jt),Re=new Map,he.programs=Re);let Ee=Re.get(Me);if(Ee!==void 0){if(he.currentProgram===Ee&&he.lightsStateVersion===ne)return Cr(y,_e),Ee}else _e.uniforms=Ve.getUniforms(y),y.onBeforeCompile(_e,b),Ee=Ve.acquireProgram(_e,Me),Re.set(Me,Ee),he.uniforms=_e.uniforms;let He=he.uniforms;return(y.isShaderMaterial||y.isRawShaderMaterial)&&y.clipping!==!0||(He.clippingPlanes=we.uniform),Cr(y,_e),he.needsLights=(function(be){return be.isMeshLambertMaterial||be.isMeshToonMaterial||be.isMeshPhongMaterial||be.isMeshStandardMaterial||be.isShadowMaterial||be.isShaderMaterial&&be.lights===!0})(y),he.lightsStateVersion=ne,he.needsLights&&(He.ambientLightColor.value=ee.state.ambient,He.lightProbe.value=ee.state.probe,He.directionalLights.value=ee.state.directional,He.directionalLightShadows.value=ee.state.directionalShadow,He.spotLights.value=ee.state.spot,He.spotLightShadows.value=ee.state.spotShadow,He.rectAreaLights.value=ee.state.rectArea,He.ltc_1.value=ee.state.rectAreaLTC1,He.ltc_2.value=ee.state.rectAreaLTC2,He.pointLights.value=ee.state.point,He.pointLightShadows.value=ee.state.pointShadow,He.hemisphereLights.value=ee.state.hemi,He.directionalShadowMap.value=ee.state.directionalShadowMap,He.directionalShadowMatrix.value=ee.state.directionalShadowMatrix,He.spotShadowMap.value=ee.state.spotShadowMap,He.spotLightMatrix.value=ee.state.spotLightMatrix,He.spotLightMap.value=ee.state.spotLightMap,He.pointShadowMap.value=ee.state.pointShadowMap,He.pointShadowMatrix.value=ee.state.pointShadowMatrix),he.currentProgram=Ee,he.uniformsList=null,Ee}function $i(y){if(y.uniformsList===null){let D=y.currentProgram.getUniforms();y.uniformsList=Ks.seqWithValue(D.seq,y.uniforms)}return y.uniformsList}function Cr(y,D){let q=K.get(y);q.outputColorSpace=D.outputColorSpace,q.batching=D.batching,q.batchingColor=D.batchingColor,q.instancing=D.instancing,q.instancingColor=D.instancingColor,q.instancingMorph=D.instancingMorph,q.skinning=D.skinning,q.morphTargets=D.morphTargets,q.morphNormals=D.morphNormals,q.morphColors=D.morphColors,q.morphTargetsCount=D.morphTargetsCount,q.numClippingPlanes=D.numClippingPlanes,q.numIntersection=D.numClipIntersection,q.vertexAlphas=D.vertexAlphas,q.vertexTangents=D.vertexTangents,q.toneMapping=D.toneMapping}Zt.setAnimationLoop(function(y){Mn&&Mn(y)}),typeof self!="undefined"&&Zt.setContext(self),this.setAnimationLoop=function(y){Mn=y,xt.setAnimationLoop(y),y===null?Zt.stop():Zt.start()},xt.addEventListener("sessionstart",Yn),xt.addEventListener("sessionend",Jn),this.render=function(y,D){if(D!==void 0&&D.isCamera!==!0)return void console.error("THREE.WebGLRenderer.render: camera is not an instance of THREE.Camera.");if(w===!0)return;if(y.matrixWorldAutoUpdate===!0&&y.updateMatrixWorld(),D.parent===null&&D.matrixWorldAutoUpdate===!0&&D.updateMatrixWorld(),xt.enabled===!0&&xt.isPresenting===!0&&(xt.cameraAutoUpdate===!0&&xt.updateCamera(D),D=xt.getCamera()),y.isScene===!0&&y.onBeforeRender(b,y,D,N),v=pt.get(y,_.length),v.init(D),_.push(v),Ze.multiplyMatrices(D.projectionMatrix,D.matrixWorldInverse),ue.setFromProjectionMatrix(Ze,Hi,D.reversedDepth),Oe=this.localClippingEnabled,ae=we.init(this.clippingPlanes,Oe),m=rt.get(y,x.length),m.init(),x.push(m),xt.enabled===!0&&xt.isPresenting===!0){let X=b.xr.getDepthSensingMesh();X!==null&&Zn(X,D,-1/0,b.sortObjects)}Zn(y,D,0,b.sortObjects),m.finish(),b.sortObjects===!0&&m.sort(ye,ke),k=xt.enabled===!1||xt.isPresenting===!1||xt.hasDepthSensing()===!1,k&&$e.addToRenderList(m,y),this.info.render.frame++,ae===!0&&we.beginShadows();let q=v.state.shadowsArray;je.render(q,y,D),ae===!0&&we.endShadows(),this.info.autoReset===!0&&this.info.reset();let he=m.opaque,ee=m.transmissive;if(v.setupLights(),D.isArrayCamera){let X=D.cameras;if(ee.length>0)for(let ne=0,_e=X.length;ne<_e;ne++)Ln(he,ee,y,X[ne]);k&&$e.render(y);for(let ne=0,_e=X.length;ne<_e;ne++){let Me=X[ne];Rr(m,y,Me,Me.viewport)}}else ee.length>0&&Ln(he,ee,y,D),k&&$e.render(y),Rr(m,y,D);N!==null&&F===0&&(te.updateMultisampleRenderTarget(N),te.updateRenderTargetMipmap(N)),y.isScene===!0&&y.onAfterRender(b,y,D),st.resetDefaultState(),L=-1,W=null,_.pop(),_.length>0?(v=_[_.length-1],ae===!0&&we.setGlobalState(b.clippingPlanes,v.state.camera)):v=null,x.pop(),m=x.length>0?x[x.length-1]:null},this.getActiveCubeFace=function(){return P},this.getActiveMipmapLevel=function(){return F},this.getRenderTarget=function(){return N},this.setRenderTargetTextures=function(y,D,q){let he=K.get(y);he.__autoAllocateDepthBuffer=y.resolveDepthBuffer===!1,he.__autoAllocateDepthBuffer===!1&&(he.__useRenderToTexture=!1),K.get(y.texture).__webglTexture=D,K.get(y.depthTexture).__webglTexture=he.__autoAllocateDepthBuffer?void 0:q,he.__hasExternalTextures=!0},this.setRenderTargetFramebuffer=function(y,D){let q=K.get(y);q.__webglFramebuffer=D,q.__useDefaultFramebuffer=D===void 0};let U=G.createFramebuffer();this.setRenderTarget=function(y,D=0,q=0){N=y,P=D,F=q;let he=!0,ee=null,X=!1,ne=!1;if(y){let _e=K.get(y);if(_e.__useDefaultFramebuffer!==void 0)B.bindFramebuffer(G.FRAMEBUFFER,null),he=!1;else if(_e.__webglFramebuffer===void 0)te.setupRenderTarget(y);else if(_e.__hasExternalTextures)te.rebindTextures(y,K.get(y.texture).__webglTexture,K.get(y.depthTexture).__webglTexture);else if(y.depthBuffer){let Ee=y.depthTexture;if(_e.__boundDepthTexture!==Ee){if(Ee!==null&&K.has(Ee)&&(y.width!==Ee.image.width||y.height!==Ee.image.height))throw new Error("WebGLRenderTarget: Attached DepthTexture is initialized to the incorrect size.");te.setupDepthRenderbuffer(y)}}let Me=y.texture;(Me.isData3DTexture||Me.isDataArrayTexture||Me.isCompressedArrayTexture)&&(ne=!0);let Re=K.get(y).__webglFramebuffer;y.isWebGLCubeRenderTarget?(ee=Array.isArray(Re[D])?Re[D][q]:Re[D],X=!0):ee=y.samples>0&&te.useMultisampledRTT(y)===!1?K.get(y).__webglMultisampledFramebuffer:Array.isArray(Re)?Re[q]:Re,Z.copy(y.viewport),O.copy(y.scissor),le=y.scissorTest}else Z.copy(Le).multiplyScalar(se).floor(),O.copy(De).multiplyScalar(se).floor(),le=ce;if(q!==0&&(ee=U),B.bindFramebuffer(G.FRAMEBUFFER,ee)&&he&&B.drawBuffers(y,ee),B.viewport(Z),B.scissor(O),B.setScissorTest(le),X){let _e=K.get(y.texture);G.framebufferTexture2D(G.FRAMEBUFFER,G.COLOR_ATTACHMENT0,G.TEXTURE_CUBE_MAP_POSITIVE_X+D,_e.__webglTexture,q)}else if(ne){let _e=D;for(let Me=0;Me<y.textures.length;Me++){let Re=K.get(y.textures[Me]);G.framebufferTextureLayer(G.FRAMEBUFFER,G.COLOR_ATTACHMENT0+Me,Re.__webglTexture,q,_e)}}else if(y!==null&&q!==0){let _e=K.get(y.texture);G.framebufferTexture2D(G.FRAMEBUFFER,G.COLOR_ATTACHMENT0,G.TEXTURE_2D,_e.__webglTexture,q)}L=-1},this.readRenderTargetPixels=function(y,D,q,he,ee,X,ne,_e=0){if(!y||!y.isWebGLRenderTarget)return void console.error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");let Me=K.get(y).__webglFramebuffer;if(y.isWebGLCubeRenderTarget&&ne!==void 0&&(Me=Me[ne]),Me){B.bindFramebuffer(G.FRAMEBUFFER,Me);try{let Re=y.textures[_e],Ee=Re.format,He=Re.type;if(!H.textureFormatReadable(Ee))return void console.error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not in RGBA or implementation defined format.");if(!H.textureTypeReadable(He))return void console.error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not in UnsignedByteType or implementation defined type.");D>=0&&D<=y.width-he&&q>=0&&q<=y.height-ee&&(y.textures.length>1&&G.readBuffer(G.COLOR_ATTACHMENT0+_e),G.readPixels(D,q,he,ee,Je.convert(Ee),Je.convert(He),X))}finally{let Re=N!==null?K.get(N).__webglFramebuffer:null;B.bindFramebuffer(G.FRAMEBUFFER,Re)}}},this.readRenderTargetPixelsAsync=async function(y,D,q,he,ee,X,ne,_e=0){if(!y||!y.isWebGLRenderTarget)throw new Error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");let Me=K.get(y).__webglFramebuffer;if(y.isWebGLCubeRenderTarget&&ne!==void 0&&(Me=Me[ne]),Me){if(D>=0&&D<=y.width-he&&q>=0&&q<=y.height-ee){B.bindFramebuffer(G.FRAMEBUFFER,Me);let Re=y.textures[_e],Ee=Re.format,He=Re.type;if(!H.textureFormatReadable(Ee))throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in RGBA or implementation defined format.");if(!H.textureTypeReadable(He))throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in UnsignedByteType or implementation defined type.");let be=G.createBuffer();G.bindBuffer(G.PIXEL_PACK_BUFFER,be),G.bufferData(G.PIXEL_PACK_BUFFER,X.byteLength,G.STREAM_READ),y.textures.length>1&&G.readBuffer(G.COLOR_ATTACHMENT0+_e),G.readPixels(D,q,he,ee,Je.convert(Ee),Je.convert(He),0);let Ne=N!==null?K.get(N).__webglFramebuffer:null;B.bindFramebuffer(G.FRAMEBUFFER,Ne);let Xe=G.fenceSync(G.SYNC_GPU_COMMANDS_COMPLETE,0);return G.flush(),await nf(G,Xe,4),G.bindBuffer(G.PIXEL_PACK_BUFFER,be),G.getBufferSubData(G.PIXEL_PACK_BUFFER,0,X),G.deleteBuffer(be),G.deleteSync(Xe),X}throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: requested read bounds are out of range.")}},this.copyFramebufferToTexture=function(y,D=null,q=0){let he=Math.pow(2,-q),ee=Math.floor(y.image.width*he),X=Math.floor(y.image.height*he),ne=D!==null?D.x:0,_e=D!==null?D.y:0;te.setTexture2D(y,0),G.copyTexSubImage2D(G.TEXTURE_2D,q,0,0,ne,_e,ee,X),B.unbindTexture()};let Y=G.createFramebuffer(),de=G.createFramebuffer();this.copyTextureToTexture=function(y,D,q=null,he=null,ee=0,X=null){let ne,_e,Me,Re,Ee,He,be,Ne,Xe;X===null&&(ee!==0?(Us("WebGLRenderer: copyTextureToTexture function signature has changed to support src and dst mipmap levels."),X=ee,ee=0):X=0);let it=y.isCompressedTexture?y.mipmaps[X]:y.image;if(q!==null)ne=q.max.x-q.min.x,_e=q.max.y-q.min.y,Me=q.isBox3?q.max.z-q.min.z:1,Re=q.min.x,Ee=q.min.y,He=q.isBox3?q.min.z:0;else{let Dn=Math.pow(2,-ee);ne=Math.floor(it.width*Dn),_e=Math.floor(it.height*Dn),Me=y.isDataArrayTexture?it.depth:y.isData3DTexture?Math.floor(it.depth*Dn):1,Re=0,Ee=0,He=0}he!==null?(be=he.x,Ne=he.y,Xe=he.z):(be=0,Ne=0,Xe=0);let qe=Je.convert(D.format),Ce=Je.convert(D.type),Qe;D.isData3DTexture?(te.setTexture3D(D,0),Qe=G.TEXTURE_3D):D.isDataArrayTexture||D.isCompressedArrayTexture?(te.setTexture2DArray(D,0),Qe=G.TEXTURE_2D_ARRAY):(te.setTexture2D(D,0),Qe=G.TEXTURE_2D),G.pixelStorei(G.UNPACK_FLIP_Y_WEBGL,D.flipY),G.pixelStorei(G.UNPACK_PREMULTIPLY_ALPHA_WEBGL,D.premultiplyAlpha),G.pixelStorei(G.UNPACK_ALIGNMENT,D.unpackAlignment);let Vt=G.getParameter(G.UNPACK_ROW_LENGTH),lt=G.getParameter(G.UNPACK_IMAGE_HEIGHT),et=G.getParameter(G.UNPACK_SKIP_PIXELS),sn=G.getParameter(G.UNPACK_SKIP_ROWS),Qi=G.getParameter(G.UNPACK_SKIP_IMAGES);G.pixelStorei(G.UNPACK_ROW_LENGTH,it.width),G.pixelStorei(G.UNPACK_IMAGE_HEIGHT,it.height),G.pixelStorei(G.UNPACK_SKIP_PIXELS,Re),G.pixelStorei(G.UNPACK_SKIP_ROWS,Ee),G.pixelStorei(G.UNPACK_SKIP_IMAGES,He);let Pr=y.isDataArrayTexture||y.isData3DTexture,li=D.isDataArrayTexture||D.isData3DTexture;if(y.isDepthTexture){let Dn=K.get(y),er=K.get(D),Kn=K.get(Dn.__renderTarget),aa=K.get(er.__renderTarget);B.bindFramebuffer(G.READ_FRAMEBUFFER,Kn.__webglFramebuffer),B.bindFramebuffer(G.DRAW_FRAMEBUFFER,aa.__webglFramebuffer);for(let $n=0;$n<Me;$n++)Pr&&(G.framebufferTextureLayer(G.READ_FRAMEBUFFER,G.COLOR_ATTACHMENT0,K.get(y).__webglTexture,ee,He+$n),G.framebufferTextureLayer(G.DRAW_FRAMEBUFFER,G.COLOR_ATTACHMENT0,K.get(D).__webglTexture,X,Xe+$n)),G.blitFramebuffer(Re,Ee,ne,_e,be,Ne,ne,_e,G.DEPTH_BUFFER_BIT,G.NEAREST);B.bindFramebuffer(G.READ_FRAMEBUFFER,null),B.bindFramebuffer(G.DRAW_FRAMEBUFFER,null)}else if(ee!==0||y.isRenderTargetTexture||K.has(y)){let Dn=K.get(y),er=K.get(D);B.bindFramebuffer(G.READ_FRAMEBUFFER,Y),B.bindFramebuffer(G.DRAW_FRAMEBUFFER,de);for(let Kn=0;Kn<Me;Kn++)Pr?G.framebufferTextureLayer(G.READ_FRAMEBUFFER,G.COLOR_ATTACHMENT0,Dn.__webglTexture,ee,He+Kn):G.framebufferTexture2D(G.READ_FRAMEBUFFER,G.COLOR_ATTACHMENT0,G.TEXTURE_2D,Dn.__webglTexture,ee),li?G.framebufferTextureLayer(G.DRAW_FRAMEBUFFER,G.COLOR_ATTACHMENT0,er.__webglTexture,X,Xe+Kn):G.framebufferTexture2D(G.DRAW_FRAMEBUFFER,G.COLOR_ATTACHMENT0,G.TEXTURE_2D,er.__webglTexture,X),ee!==0?G.blitFramebuffer(Re,Ee,ne,_e,be,Ne,ne,_e,G.COLOR_BUFFER_BIT,G.NEAREST):li?G.copyTexSubImage3D(Qe,X,be,Ne,Xe+Kn,Re,Ee,ne,_e):G.copyTexSubImage2D(Qe,X,be,Ne,Re,Ee,ne,_e);B.bindFramebuffer(G.READ_FRAMEBUFFER,null),B.bindFramebuffer(G.DRAW_FRAMEBUFFER,null)}else li?y.isDataTexture||y.isData3DTexture?G.texSubImage3D(Qe,X,be,Ne,Xe,ne,_e,Me,qe,Ce,it.data):D.isCompressedArrayTexture?G.compressedTexSubImage3D(Qe,X,be,Ne,Xe,ne,_e,Me,qe,it.data):G.texSubImage3D(Qe,X,be,Ne,Xe,ne,_e,Me,qe,Ce,it):y.isDataTexture?G.texSubImage2D(G.TEXTURE_2D,X,be,Ne,ne,_e,qe,Ce,it.data):y.isCompressedTexture?G.compressedTexSubImage2D(G.TEXTURE_2D,X,be,Ne,it.width,it.height,qe,it.data):G.texSubImage2D(G.TEXTURE_2D,X,be,Ne,ne,_e,qe,Ce,it);G.pixelStorei(G.UNPACK_ROW_LENGTH,Vt),G.pixelStorei(G.UNPACK_IMAGE_HEIGHT,lt),G.pixelStorei(G.UNPACK_SKIP_PIXELS,et),G.pixelStorei(G.UNPACK_SKIP_ROWS,sn),G.pixelStorei(G.UNPACK_SKIP_IMAGES,Qi),X===0&&D.generateMipmaps&&G.generateMipmap(Qe),B.unbindTexture()},this.initRenderTarget=function(y){K.get(y).__webglFramebuffer===void 0&&te.setupRenderTarget(y)},this.initTexture=function(y){y.isCubeTexture?te.setTextureCube(y,0):y.isData3DTexture?te.setTexture3D(y,0):y.isDataArrayTexture||y.isCompressedArrayTexture?te.setTexture2DArray(y,0):te.setTexture2D(y,0),B.unbindTexture()},this.resetState=function(){P=0,F=0,N=null,B.reset(),st.reset()},typeof __THREE_DEVTOOLS__!="undefined"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}get coordinateSystem(){return Hi}get outputColorSpace(){return this._outputColorSpace}set outputColorSpace(e){this._outputColorSpace=e;let t=this.getContext();t.drawingBufferColorSpace=gt._getDrawingBufferColorSpace(e),t.unpackColorSpace=gt._getUnpackColorSpace()}};var Lu={};yo(Lu,{mulberry32:()=>Cn});function Cn(i){let e=i>>>0;return function(){e|=0,e=e+1831565813|0;let t=Math.imul(e^e>>>15,1|e);return t=t+Math.imul(t^t>>>7,61|t)^t,((t^t>>>14)>>>0)/4294967296}}var Er=[{key:"golden-hour",label:"Golden Hour",accent:"#fbbf24",accent2:"#fdba74",bg0:"#050816",bg1:"#221a44",beam:"255,214,150",confetti:["#fbbf24","#fdba74","#fff3d6","#ffd700","#a7bedd"]},{key:"nord-sky",label:"Nord Sky",accent:"#38bdf8",accent2:"#7dd3fc",bg0:"#030712",bg1:"#12234a",beam:"150,210,255",confetti:["#38bdf8","#7dd3fc","#e8f7ff","#ffd700","#ffffff"]},{key:"forest-signal",label:"Forest Signal",accent:"#4ade80",accent2:"#86efac",bg0:"#03110b",bg1:"#0a2e20",beam:"150,240,190",confetti:["#4ade80","#86efac","#eafff2","#ffd700","#baf7d0"]},{key:"rose-pulse",label:"Rose Pulse",accent:"#fb7185",accent2:"#fda4af",bg0:"#0d0710",bg1:"#341423",beam:"255,165,185",confetti:["#fb7185","#fda4af","#fff0f2","#ffd700","#ffc2cb"]},{key:"cobalt-stage",label:"Cobalt Stage",accent:"#818cf8",accent2:"#93c5fd",bg0:"#050816",bg1:"#1b2150",beam:"165,175,255",confetti:["#818cf8","#93c5fd","#eef1ff","#ffd700","#c7d2fe"]},{key:"graphite-lime",label:"Graphite Lime",accent:"#a3e635",accent2:"#d9f99d",bg0:"#080a08",bg1:"#1d240f",beam:"205,240,140",confetti:["#a3e635","#d9f99d","#f8ffe8","#ffd700","#e2f8b0"]}];function ea(i){let e=document.documentElement.style;e.setProperty("--accent",i.accent),e.setProperty("--accent-2",i.accent2),e.setProperty("--bg0",i.bg0),e.setProperty("--bg1",i.bg1)}function Du(i){let e=parseInt(i.slice(1),16);return[(e>>16&255)/255,(e>>8&255)/255,(e&255)/255]}function sc(){let i=null,e=!1,t=!1,n=0,r=0,s=()=>(i||(i=new(window.AudioContext||window.webkitAudioContext)),i),a=()=>{try{s().resume()}catch(h){}};function o(h,l,u,d,p=0){let f=s(),g=f.currentTime+p,m=f.createOscillator(),v=f.createGain();m.type=l,m.frequency.value=h,v.gain.setValueAtTime(0,g),v.gain.linearRampToValueAtTime(u,g+.004),v.gain.exponentialRampToValueAtTime(1e-4,g+d),m.connect(v).connect(f.destination),m.start(g),m.stop(g+d+.05)}function c(h,l,u,d=0){let p=s(),f=p.currentTime+d,g=p.createBiquadFilter();g.type="lowpass",g.Q.value=.8,g.frequency.setValueAtTime(h*5,f),g.frequency.exponentialRampToValueAtTime(h*2.1,f+u);let m=p.createGain();m.gain.setValueAtTime(0,f),m.gain.linearRampToValueAtTime(l,f+.012),m.gain.exponentialRampToValueAtTime(l*.45,f+u*.45),m.gain.exponentialRampToValueAtTime(1e-4,f+u),g.connect(m).connect(p.destination);for(let v of[1,1.006]){let x=p.createOscillator();x.type="sawtooth",x.frequency.value=h*v,x.connect(g),x.start(f),x.stop(f+u+.05)}}return{setCoins(h){e=!!h,e&&a()},setFanfare(h){t=!!h,t&&a()},unlock(){(e||t)&&a()},clink(){if(!e)return;let h=performance.now();if(h-n<45)return;n=h;let l=1700+Math.random()*1600;o(l,"sine",.045,.09),o(l*2.756,"sine",.018,.05)},blip(){e&&(o(660,"triangle",.06,.25),o(990,"triangle",.045,.3,.06))},pour(h=1.2){if(!e)return;let l=s(),u=l.currentTime,d=Math.min(3,Math.max(.4,h)),p=Math.ceil(l.sampleRate*d),f=l.createBuffer(1,p,l.sampleRate),g=f.getChannelData(0);for(let _=0;_<p;_++)g[_]=Math.random()*2-1;let m=l.createBufferSource();m.buffer=f;let v=l.createBiquadFilter();v.type="bandpass",v.Q.value=1.1,v.frequency.setValueAtTime(1400,u),v.frequency.exponentialRampToValueAtTime(480,u+d);let x=l.createGain();x.gain.setValueAtTime(0,u),x.gain.linearRampToValueAtTime(.05,u+.08),x.gain.setValueAtTime(.05,u+d*.7),x.gain.exponentialRampToValueAtTime(1e-4,u+d),m.connect(v).connect(x).connect(l.destination),m.start(u),m.stop(u+d+.05)},chime(){e&&[523.25,659.25,783.99,1046.5].forEach((h,l)=>o(h,"triangle",.07,.7,l*.09))},tada(){if(!t)return;let h=performance.now();h-r<1300||(r=h,a(),c(392,.075,.16),c(523.25,.075,.16,.17),c(659.25,.08,.85,.34),c(783.99,.065,.85,.34),c(1046.5,.05,.85,.34),o(2093,"sine",.04,.6,.4))}}}var Nu={};yo(Nu,{bakedMesh:()=>Zv,canvasTexture:()=>rn,paintCloth:()=>Yv,paintGrain:()=>qv,paintPlanks:()=>jv,repeating:()=>Jv,softShadow:()=>Uu});function Wv(i,e){let t=document.createElement("canvas");return t.width=i,t.height=e,[t,t.getContext("2d")]}function Xv(i){let e=new ji(i);return e.colorSpace=Ct,e.anisotropy=4,e}function rn(i,e,t){let[n,r]=Wv(i,e);return t(r,i,e),Xv(n)}function jv(i,e,t,n={}){let r=Cn(n.seed||3),s=n.planks||9;i.fillStyle=n.base||"#3f2a18",i.fillRect(0,0,e,t);for(let a=0;a<s;a++){let o=(r()-.5)*(n.light||24);i.fillStyle=o>0?`rgba(255,214,160,${o/255})`:`rgba(0,0,0,${-o/255})`;let c=n.horizontal?0:e/s*a,h=n.horizontal?t/s*a:0;i.fillRect(c,h,n.horizontal?e:e/s+1,n.horizontal?t/s+1:t),i.strokeStyle="rgba(16,8,3,0.3)",i.lineWidth=1;for(let l=0;l<3;l++){let u=r();i.beginPath();for(let d=0;d<=6;d++){let p=d/6,f=n.horizontal?e*p:c+e/s*u+Math.sin(p*6+u*9)*2,g=n.horizontal?h+t/s*u+Math.sin(p*6+u*9)*2:t*p;d?i.lineTo(f,g):i.moveTo(f,g)}i.stroke()}}i.fillStyle="rgba(0,0,0,0.5)";for(let a=1;a<s;a++)n.horizontal?i.fillRect(0,t/s*a-1,e,2):i.fillRect(e/s*a-1,0,2,t)}function qv(i,e,t){let n=Cn(17);i.fillStyle="#e9e0d8",i.fillRect(0,0,e,t);for(let r=0;r<300;r++){let s=n()*t,a=n()*6.28,o=1+n()*4,c=n()<.62;i.strokeStyle=c?`rgba(58,22,10,${.05+n()*.17})`:`rgba(255,236,214,${.05+n()*.15})`,i.lineWidth=.6+n()*2.6;for(let h of[-t,0,t]){i.beginPath();for(let l=0;l<=e;l+=e/32)i.lineTo(l,s+h+Math.sin(l/e*6.283+a)*o+Math.sin(l/e*12.566+a*2)*o*.4);i.stroke()}}}function Yv(i,e,t){i.fillStyle="#b9ada0",i.fillRect(0,0,e,t);for(let n=0;n<16;n++)for(let r=0;r<16;r++)i.fillStyle=(n+r)%2?"rgba(20,14,10,0.6)":"rgba(255,240,214,0.5)",i.fillRect(n*e/16,r*t/16,e/16-1,t/16-1)}var Of=40;function Jv(i,e,t,n,r){let s=rn(t,n,r);return s.wrapS=s.wrapT=_i,s.repeat.set(Of/i,Of/e),s.anisotropy=8,s}function Zv(i,e={}){let t=new Bt({vertexColors:!0,toneMapped:!1,side:Dt,map:e.map||null,color:new Ge().setScalar(e.bright||1),transparent:!!e.fade});e.fade&&(t.onBeforeCompile=r=>{r.vertexShader=r.vertexShader.replace("void main() {",`varying float vFar;
void main() {
 vFar = length(vec2(position.x, min(0.0, position.z)));`),r.fragmentShader=r.fragmentShader.replace("void main() {",`varying float vFar;
void main() {`).replace("#include <opaque_fragment>",`diffuseColor.a *= 1.0 - smoothstep(${e.fade[0].toFixed(2)}, ${e.fade[1].toFixed(2)}, vFar);
#include <opaque_fragment>`)});let n=new tt(i,t);return e.fade&&(n.renderOrder=-1),n}function Uu(i){let e=(i.footR||i.R)/i.k,t=new tt(new Lt(e*4,e*4),new Bt({map:rn(128,128,n=>{let r=n.createRadialGradient(64,64,14,64,64,63);r.addColorStop(0,"rgba(0,0,0,0.8)"),r.addColorStop(.48,"rgba(0,0,0,0.6)"),r.addColorStop(.7,"rgba(0,0,0,0.2)"),r.addColorStop(1,"rgba(0,0,0,0)"),n.fillStyle=r,n.fillRect(0,0,128,128)}),transparent:!0,depthWrite:!1}));return t.rotation.x=-Math.PI/2,t.position.set(.05*e,-.004,-.06*e),t}var ac=3.3,kf=-1.45,Fu=1.2,Hf=1.05,Kv=.2;function zf(i=0){let e=ac+i,t=kf-i,n=Fu+i,r=Hf+i,s=new Wr;return s.moveTo(-e+r,-n),s.lineTo(e-r,-n),s.absarc(e-r,-n+r,r,-Math.PI/2,0),s.lineTo(e,-t-r),s.absarc(e-r,-t-r,r,0,Math.PI/2),s.lineTo(-e+r,-t),s.absarc(-e+r,-t-r,r,Math.PI/2,Math.PI),s.lineTo(-e,-n+r),s.absarc(-e+r,-n+r,r,Math.PI,Math.PI*1.5),s}var is={key:"abstract",label:"Abstract glow",orbit:.42,themed:!0,dome:["#1c1a24","#3a3846","#7c766c","#ffe6c0"],hemi:[14869247,1972272,.65],keyL:[16773600,3],rimL:[11124991,1],coinEnv:1.4,exposure:1.05,bloom:{threshold:.88,strength:.28},bg:"theme",glassEnv:.3,glassEdge:14410994,build(i,e,t){let n=new Ge(t.accent),r=new Ge(t.accent2),s=(F,N)=>`rgba(${F.getStyle().match(/\d+/g).slice(0,3)},${N})`,a=F=>new Bt({toneMapped:!1,...F}),o=F=>a({transparent:!0,depthWrite:!1,blending:Rn,...F}),c=new Wt;c.scale.setScalar(e.k),c.position.y=-.02+.02*e.k;let h=(F,N,L=0,W=!1)=>{let Z=new tt(F,N);return W&&(Z.rotation.x=-Math.PI/2),Z.position.y=L,c.add(Z),Z},l=new Gs(zf(),14),u=l.attributes.position,d=l.attributes.uv;for(let F=0;F<u.count;F++)d.setXY(F,(u.getX(F)+ac)/(2*ac),(u.getY(F)+Fu)/(Fu-kf));h(l,a({map:rn(512,208,(F,N,L)=>{F.fillStyle="#0d0d16",F.fillRect(0,0,N,L);let W=N/(2*ac),Z=Hf*W;F.beginPath(),F.roundRect(0,0,N,L,Z),F.clip();for(let O=0;O<26;O++)F.strokeStyle=s(n,.011),F.lineWidth=2+O*3.2,F.beginPath(),F.roundRect(0,0,N,L,Z),F.stroke()})}),-.02,!0);let p=zf().getPoints(14),f=p.length,g=[],m=[],v=[],x=n.clone().multiplyScalar(.1).add(new Ge("#0e0e18")),_=new Ge("#050509");p.forEach((F,N)=>{g.push(F.x,-.02,-F.y,F.x*.985,-.02-Kv,-F.y*.97),m.push(x.r,x.g,x.b,_.r,_.g,_.b),N<f-1&&v.push(N*2,N*2+1,N*2+2,N*2+1,N*2+3,N*2+2)});let b=new ht;b.setAttribute("position",new We(g,3)),b.setAttribute("color",new We(m,3)),b.setIndex(v),h(b,a({vertexColors:!0,side:Dt}));let w=new br(p.slice(0,-1).map(F=>new R(F.x,-.045,-F.y)),!0,"catmullrom",.1);h(new Tr(w,150,.024,6,!0),a({color:n})),h(new Lt(11,6.4),o({map:rn(256,128,(F,N,L)=>{F.fillStyle="#000",F.fillRect(0,0,N,L),F.setTransform(1,0,0,L/N,0,0);let W=F.createRadialGradient(N/2,N/2,0,N/2,N/2,N/2);W.addColorStop(0,s(n,.2)),W.addColorStop(.45,s(n,.11)),W.addColorStop(1,s(n,0)),F.fillStyle=W,F.fillRect(0,0,N,N)})}),-1.5,!0);let P=(F,N,L,W,Z)=>{let le=[],j=[],$=[];for(let fe of[-1,1]){let se=le.length/3;for(let ye=0;ye<=40;ye++){let ke=-.5+ye/40*(Z+.5),Le=Math.sin(ye/40*Math.PI)**1.5*W;for(let De of[-1,0,1]){le.push(fe*Math.cos(ke)*(F+De*N),1.1+Math.sin(ke)*(F+De*N),-3.2);let ce=De?0:Le;j.push(L.r*ce,L.g*ce,L.b*ce)}if(ye<40)for(let De of[0,1]){let ce=se+ye*3+De;$.push(ce,ce+1,ce+3,ce+1,ce+4,ce+3)}}}let Q=new ht;return Q.setAttribute("position",new We(le,3)),Q.setAttribute("color",new We(j,3)),Q.setIndex($),h(Q,o({vertexColors:!0,side:Dt}))};return i.userData.wide=[P(3.5,.03,n,.55,.85),P(3.5,.42,n,.09,.85),P(4.5,.025,r,.34,.75),P(5.6,.02,n,.2,.65)],c.add(Uu(e)),i.add(c),null}};var rs={pub:["pub"],concert:["concert"],street:["street"],metro:["metro"],cafe:["cafe"],fair:["fair-set","fair"],"fair-evening":["fair-set","fair-evening"]};var oc={pub:"652315abb8",concert:"b500ee6b72",street:"2a37ff4947",metro:"6b1ed1f3fd",cafe:"6ccb9ac0e6","fair-set":"a7ef1301fb",fair:"f766e6dcbb","fair-evening":"44d7c91b27"};var Gu={};yo(Gu,{addModels:()=>Hu,dressedModel:()=>ta,modelGeometry:()=>cc,turnedGlass:()=>lc});function eo(i,e=!1){let t=i[0].index!==null,n=new Set(Object.keys(i[0].attributes)),r=new Set(Object.keys(i[0].morphAttributes)),s={},a={},o=i[0].morphTargetsRelative,c=new ht,h=0;for(let l=0;l<i.length;++l){let u=i[l],d=0;if(t!==(u.index!==null))return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+l+". All geometries must have compatible attributes; make sure index attribute exists among all geometries, or in none of them."),null;for(let p in u.attributes){if(!n.has(p))return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+l+'. All geometries must have compatible attributes; make sure "'+p+'" attribute exists among all geometries, or in none of them.'),null;s[p]===void 0&&(s[p]=[]),s[p].push(u.attributes[p]),d++}if(d!==n.size)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+l+". Make sure all geometries have the same number of attributes."),null;if(o!==u.morphTargetsRelative)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+l+". .morphTargetsRelative must be consistent throughout all geometries."),null;for(let p in u.morphAttributes){if(!r.has(p))return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+l+".  .morphAttributes must be consistent throughout all geometries."),null;a[p]===void 0&&(a[p]=[]),a[p].push(u.morphAttributes[p])}if(e){let p;if(t)p=u.index.count;else if(u.attributes.position!==void 0)p=u.attributes.position.count;else return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+l+". The geometry must have either an index or a position attribute"),null;c.addGroup(h,p,l),h+=p}}if(t){let l=0,u=[];for(let d=0;d<i.length;++d){let p=i[d].index;for(let f=0;f<p.count;++f)u.push(p.getX(f)+l);l+=i[d].attributes.position.count}c.setIndex(u)}for(let l in s){let u=Gf(s[l]);if(!u)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed while trying to merge the "+l+" attribute."),null;c.setAttribute(l,u)}for(let l in a){let u=a[l][0].length;if(u===0)break;c.morphAttributes=c.morphAttributes||{},c.morphAttributes[l]=[];for(let d=0;d<u;++d){let p=[];for(let g=0;g<a[l].length;++g)p.push(a[l][g][d]);let f=Gf(p);if(!f)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed while trying to merge the "+l+" morphAttribute."),null;c.morphAttributes[l].push(f)}}return c}function Gf(i){let e,t,n,r=-1,s=0;for(let h=0;h<i.length;++h){let l=i[h];if(e===void 0&&(e=l.array.constructor),e!==l.array.constructor)return console.error("THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.array must be of consistent array types across matching attributes."),null;if(t===void 0&&(t=l.itemSize),t!==l.itemSize)return console.error("THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.itemSize must be consistent across matching attributes."),null;if(n===void 0&&(n=l.normalized),n!==l.normalized)return console.error("THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.normalized must be consistent across matching attributes."),null;if(r===-1&&(r=l.gpuType),r!==l.gpuType)return console.error("THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.gpuType must be consistent across matching attributes."),null;s+=l.count*t}let a=new e(s),o=new ot(a,t,n),c=0;for(let h=0;h<i.length;++h){let l=i[h];if(l.isInterleavedBufferAttribute){let u=c/t;for(let d=0,p=l.count;d<p;d++)for(let f=0;f<t;f++){let g=l.getComponent(d,f);o.setComponent(d+u,f,g)}}else a.set(l.array,c);c+=l.count*t}return r!==void 0&&(o.gpuType=r),o}var Qv=[3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258],ex=[0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0],tx=[1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577],nx=[0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13],ix=[16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15];function to(i){let e=new Uint16Array(16),t=new Uint16Array(16),n=new Uint16Array(32768);for(let r of i)e[r]++;e[0]=0;for(let r=1,s=0;r<16;r++)s=s+e[r-1]<<1,t[r]=s;for(let r=0;r<i.length;r++){let s=i[r];if(!s)continue;let a=t[s]++,o=0;for(let c=0;c<s;c++)o=o<<1|a&1,a>>=1;for(let c=o;c<32768;c+=1<<s)n[c]=r<<4|s}return n}function Vf(i,e){let t=new Uint8Array(e),n=0,r=0,s=0,a=0,o=l=>{for(;a<l;)s|=(i[r++]||0)<<a,a+=8},c=l=>{o(l);let u=s&(1<<l)-1;return s>>>=l,a-=l,u},h=l=>{o(15);let u=l[s&32767];return s>>>=u&15,a-=u&15,u>>4};for(let l=0;!l;){l=c(1);let u=c(2);if(u===0){r-=a>>3,s=0,a=0;let f=i[r]|i[r+1]<<8;t.set(i.subarray(r+4,r+4+f),n),r+=4+f,n+=f;continue}let d,p;if(u===1){let f=new Uint8Array(288).fill(8);f.fill(9,144,256),f.fill(7,256,280),d=to(f),p=to(new Uint8Array(30).fill(5))}else{let f=c(5)+257,g=c(5)+1,m=c(4)+4,v=new Uint8Array(19);for(let b=0;b<m;b++)v[ix[b]]=c(3);let x=to(v),_=new Uint8Array(f+g);for(let b=0;b<f+g;){let w=h(x);if(w<16){_[b++]=w;continue}let P=w===16?_[b-1]:0;for(let F=w===16?3+c(2):w===17?3+c(3):11+c(7);F>0;F--)_[b++]=P}d=to(_.subarray(0,f)),p=to(_.subarray(f))}for(;;){let f=h(d);if(f<256){t[n++]=f;continue}if(f===256)break;let g=Qv[f-257]+c(ex[f-257]),m=h(p),v=tx[m]+c(nx[m]);for(let x=0;x<g;x++,n++)t[n]=t[n-v]}}return t}var Wf=i=>(i[0]|i[1]<<8|i[2]<<16|i[3]<<24)>>>0;function Bu(i){let e=Vf(i.subarray(4),Wf(i)),t=4+Wf(e),n=JSON.parse(String.fromCharCode.apply(null,e.subarray(4,t))),r=o=>e.subarray(t,t+=o),s=(o,c,h)=>{for(let l=0;l<h;l++){let u=r(c),d=r(c);for(let p=0,f=0;p<c;p++){let g=u[p]|d[p]<<8;f+=g&1?-(g+1)/2:g/2,o[p*h+l]=f}}return o},a=(o,c)=>{for(let h=0;h<3;h++){let l=r(c);for(let u=0,d=0;u<c;u++)d+=l[u],o[u*3+h]=d}return o};return n.map(({name:o,n:c,i:h,least:l,has:u,step:d,t:p,s:f})=>{let g={name:o,least:l,index:new Uint16Array(h)},m=r(h),v=r(h);for(let x=0,_=0;x<h;x++){let b=m[x]|v[x]<<8;g.index[x]=_-b,b||_++}if(u.includes("p")){let x=s(new Int16Array(c*3),c,3);g.position=new Float32Array(c*3);for(let _=0;_<c*3;_++)g.position[_]=Math.max(-1,Math.min(1,x[_]*d/32767))*f+p[_%3]}if(u.includes("f")){let x=new Uint8Array(c*12);for(let _=0;_<4;_++){let b=r(c*3);for(let w=0;w<c*3;w++)x[w*4+_]=b[w]}g.position=new Float32Array(x.buffer)}if(u.includes("n")){let x=a(new Int8Array(c*3),c);g.normal=new Float32Array(c*3);for(let _=0;_<c*3;_+=3){let b=Math.hypot(x[_],x[_+1],x[_+2])||1;for(let w=0;w<3;w++)g.normal[_+w]=x[_+w]/b}}if(u.includes("u")&&(g.uv=s(new Uint16Array(c*2),c,2)),u.includes("c")){g.color=a(new Uint8Array(c*3),c);for(let x=0;x<c*3;x+=3){let _=g.color[x];g.color[x]=g.color[x+1]+_,g.color[x+1]=_,g.color[x+2]+=_}}return g})}var Xf=fi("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");var jf=fi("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");var qf=fi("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");var Yf=fi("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");var Jf=fi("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");var cx=/inside[\s_.-]*round/i,hx=/\binside\b|liquid|beer|fill|drink/i;function ux(i,e){let t=[],n=[];for(let u of i){if(cx.test(u.name))continue;let d=new ht;d.setIndex(new ot(u.index,1)),d.setAttribute("position",new ot(u.position,3)),u.normal&&d.setAttribute("normal",new ot(u.normal,3)),(hx.test(u.name)?n:t).push(d.toNonIndexed())}if(!t.length)return console.warn(`model '${e}': no meshes inside \u2014 keeping procedural glass`),null;let r=t.length===1?t[0]:eo(t,!1);if(!r)return console.warn(`model '${e}': merge failed \u2014 keeping procedural glass`),null;r.attributes.normal||r.computeVertexNormals();let a=(u=>{if(!u.length)return null;let d=u.length===1?u[0]:eo(u,!1);return d&&!d.attributes.normal&&d.computeVertexNormals(),d})(n);r.computeBoundingBox();let o=new R;r.boundingBox.getSize(o),o.y<Math.max(o.x,o.z)*.8&&(console.warn(`model '${e}': lying on its side (bbox ${o.x.toFixed(2)}\xD7${o.y.toFixed(2)}\xD7${o.z.toFixed(2)}) \u2014 auto-standing it up; re-export with rotation applied`),r.applyMatrix4(new Ye().makeRotationZ(o.x>=o.z?Math.PI/2:0)),o.z>o.x&&r.applyMatrix4(new Ye().makeRotationX(-Math.PI/2)),r.computeBoundingBox(),r.boundingBox.getSize(o));let c=new R;r.boundingBox.getCenter(c);let h=r.boundingBox.min.y,l=r.boundingBox.max.y-h||1;if(r.translate(-c.x,-h,-c.z),r.computeBoundingBox(),a){a.translate(-c.x,-h,-c.z),a.computeBoundingBox();let u=Zf(Ou(r,{solid:!0,height:l}).rs),d=Zf(Ou(a,{solid:!0,height:l,from:0}).rs);r.userData.shape={outer:u,inner:d,floor:a.boundingBox.min.y/l},r.userData.innerProfile={rs:u.map(p=>p*.955)}}else r.userData.innerProfile=Ou(r,{height:l});return r.userData.keepForever=!0,r}function Ou(i,{solid:e=!1,height:t,from:n}){let r=i.attributes.position;i.computeBoundingBox();let s=t||i.boundingBox.max.y-i.boundingBox.min.y||1,a=n!==void 0?n:e?i.boundingBox.min.y:0,o=64,c=new Float64Array(o),h=new Float64Array(o).fill(1/0),l=new Float64Array(r.count),u=new Int32Array(r.count);for(let g=0;g<r.count;g++){let m=r.getX(g),v=r.getY(g),x=r.getZ(g),_=Math.hypot(m,x),b=Math.min(o-1,Math.max(0,Math.floor((v-a)/s*o)));l[g]=_,u[g]=b,_>c[b]&&(c[b]=_)}if(!e)for(let g=0;g<r.count;g++){let m=u[g];l[g]>=c[m]*.55&&l[g]<h[m]&&(h[m]=l[g])}let d=e?c:h,p=[];for(let g=0;g<o;g++)Number.isFinite(d[g])&&d[g]>0&&p.push(g);let f=new Array(o).fill(0);if(p.length){for(let g=0;g<=p[0];g++)f[g]=d[p[0]];for(let g=0;g+1<p.length;g++){let m=p[g],v=p[g+1];for(let x=m;x<=v;x++)f[x]=d[m]+(d[v]-d[m])*(x-m)/(v-m)}for(let g=p[p.length-1];g<o;g++)f[g]=d[p[p.length-1]]}return{bins:o,rs:f.map(g=>g/s)}}function Zf(i){for(let e=0;e<12;e++)i=i.map((t,n)=>(i[Math.max(0,n-1)]+2*t+i[Math.min(i.length-1,n+1)])/4);return i}function lc({outer:i,inner:e,floor:t},n,r=!1){let s=(u,d)=>{let p=Math.min(u.length-1.001,Math.max(0,d*u.length)),f=Math.floor(p);return u[f]+(u[f+1]-u[f])*(p-f)},a=[],o=(u,d)=>a.push(new me(Math.max(5e-4,u*n),d*n));o(0,.01),o(s(i,0)*.9,.004),o(s(i,0)*.965,0),o(s(i,0),.012);let c=r?8:16,h=.975;for(let u=1;u<=c;u++)o(s(i,u/c*h),u/c*h);let l=s(i,h);if(o(l+.0015,.987),o(l-.004,.998),!r){o(l-.011,1),o(l-.016,.992);for(let u=0;u<=6;u++){let d=.97+(t+.03-.97)*(u/6);o(s(e,d),d)}o(s(e,t+.03)*.86,t+.006),o(0,t)}return new wn(a,r?20:40)}var Kf={pint:Xf},zu=new Map;function dx(i){if(!zu.has(i)){let e=null;try{Kf[i]&&(e=ux(Bu(Kf[i]),i))}catch(t){console.warn(`model '${i}': broken \u2014 keeping procedural glass`,t)}zu.set(i,e)}return zu.get(i)}var $f=new Map;function cc(i,e){let t=dx(i);if(!t)return null;let n=`${i}@${e.toFixed(3)}`,r=$f.get(n);if(!r){r=t.clone();let s=t.boundingBox.max.y-t.boundingBox.min.y||1;t.userData.shape?(r=lc(t.userData.shape,e),r.userData.floorY=t.userData.shape.floor*e):r.scale(e/s,e/s,e/s),r.computeBoundingBox(),r.userData={...t.userData,...r.userData,keepForever:!0},$f.set(n,r)}return r}var Qf={hat:jf,tin:Yf,bucket:Jf,bag:qf},ku=new Map;function Hu(i){Object.assign(Qf,i)}var px=Uint16Array.from({length:256},(i,e)=>{let t=e/255;return Math.round((t<=.04045?t/12.92:((t+.055)/1.055)**2.4)*65535)});function fx(i,e=null){let t={};for(let n of i){let r=new ht;if(e){let o=e[n.name];if(o.attributes.position.count!==n.color.length/3)throw new Error(`${n.name}: colours of another model`);r.setIndex(o.index),r.userData.least=o.userData.least;for(let[c,h]of Object.entries(o.attributes))r.setAttribute(c,h)}else r.setIndex(new ot(n.index,1)),r.userData.least=n.least,r.setAttribute("position",new ot(n.position,3)),n.normal&&r.setAttribute("normal",new ot(n.normal,3)),n.uv&&r.setAttribute("uv",new ot(n.uv,2,!0));let s=n.color?n.color.length/3:0,a=new Uint16Array(s*4).fill(65535);for(let o=0;o<s;o++)for(let c=0;c<3;c++)a[o*4+c]=px[n.color[o*3+c]];s&&r.setAttribute("color",new ot(a,4,!0)),r.computeBoundingBox(),r.computeBoundingSphere(),r.userData.keepForever=!0,t[n.name]=r}return t}function ta(i){if(!ku.has(i)){let e=null;try{let[t,n]=i.split("/");e=fx(Bu(Qf[i]),n&&ta(t))}catch(t){console.warn(`model '${i}': broken`,t)}ku.set(i,e)}return ku.get(i)}var Vu={};yo(Vu,{AdditiveBlending:()=>Rn,BackSide:()=>Xt,BoxGeometry:()=>Wi,BufferGeometry:()=>ht,CircleGeometry:()=>yr,Color:()=>Ge,CylinderGeometry:()=>zn,DoubleSide:()=>Dt,Float32BufferAttribute:()=>We,Group:()=>Wt,Mesh:()=>tt,MeshBasicMaterial:()=>Bt,MeshStandardMaterial:()=>An,PlaneGeometry:()=>Lt,RepeatWrapping:()=>_i,SRGBColorSpace:()=>Ct,SphereGeometry:()=>Sr,TextureLoader:()=>Wa,Vector3:()=>R});var em={three:Vu,lib:Nu,models:Gu,ui:Lu};var mx=(document.currentScript&&document.currentScript.src||"").replace(/[^/]*$/,""),dc=[5,15,30,60],gx=3e4,vx=4,wr=new Map,hc=new Map,tm=new Map,pc=new Map,uc=new Map([[is.key,is]]);window.__stageScene=(i,e,t)=>{oc[i]===e?wr.set(i,t):pc.set(i,(pc.get(i)||0)+1)};var nm=i=>!wr.has(i)&&pc.get(i)>=vx;function im(i){if(wr.has(i))return Promise.resolve(!0);if(hc.has(i))return hc.get(i);let e=new Promise(t=>{let n=document.createElement("script"),r=tm.get(i)||0,s=0,a=()=>{clearTimeout(s),hc.delete(i),n.remove(),wr.has(i)||tm.set(i,r+1),t(wr.has(i))};n.onload=n.onerror=a,s=setTimeout(a,gx),n.src=`${mx}scene-${i}.js?v=${oc[i]}${r?`&try=${r}`:""}`,document.head.append(n)});return hc.set(i,e),e}var Ar=i=>i===is.key||Object.prototype.hasOwnProperty.call(rs,i);function ss(i){if(uc.has(i))return uc.get(i);if(!Ar(i)||!rs[i].every(t=>wr.has(t)))return null;let e=null;try{for(let t of rs[i])e=wr.get(t)(em),Hu(e.models)}catch(t){return console.warn(`scene '${i}': broken`,t),null}return uc.set(i,e),e}function Xu(i){return!Ar(i)||uc.has(i)?Promise.resolve(ss(i)):Promise.all(rs[i].map(im)).then(()=>ss(i))}var Wu=0,no=null;function rm(i,e,t){let n=++Wu;no=null;let r=ss(i);if(r){e(r);return}Ar(i)&&rs[i].forEach(c=>pc.delete(c));let s=0,a=0,o=()=>{clearTimeout(a),no=null,Xu(i).then(c=>{if(n===Wu){if(c){e(c);return}!s&&t&&t(),!(Ar(i)&&rs[i].some(nm))&&(a=setTimeout(()=>{n===Wu&&o()},dc[Math.min(s++,dc.length-1)]*1e3),no=o)}})};o()}addEventListener("online",()=>{no&&no()});function sm(i=2e4,e=1e3){if(!/^http/.test(location.protocol)||!/\/assets\/stage\/[^/]*$/.test(location.pathname))return;let t=Object.keys(oc),n=()=>{let r=t.find(s=>!wr.has(s)&&!nm(s));r&&im(r).then(s=>{s||t.push(t.splice(t.indexOf(r),1)[0]),setTimeout(n,s?e:dc[dc.length-1]*1e3)})};setTimeout(n,i)}var na=.21/25.75;var mc=[{key:"caviar",kind:"jar",label:"Caviar jar \u2014 95 ml",liters:.095,bodyD:76,bodyH:50,neckD:64,lid:"flat"},{key:"tin",kind:"heap",label:"Tin can \u2014 0.3 L",model:"tin",change:"pour"},{key:"mug",kind:"mug",label:"Beer mug \u2014 0.5 L",liters:.5,bodyD:82,bodyH:98,fill:.97,handle:!0},{key:"hat",kind:"heap",label:"Hat with a feather",model:"hat",change:"pour"},{key:"jar05",kind:"jar",label:"Jar \u2014 0.5 L",liters:.5,bodyD:98,bodyH:114,neckD:74,sides:8},{key:"jar1",kind:"jar",label:"Jar \u2014 1 L",liters:1,bodyD:104,bodyH:166,neckD:88,lid:"dome",clip:!0},{key:"jar2",kind:"jar",label:"Jar \u2014 2 L",liters:2,bodyD:124,bodyH:218,neckD:74,lid:"zinc"},{key:"stage",kind:"stage",label:"Stage jar \u2014 stylized 2 L"},{key:"jar3",kind:"jar",label:"Jar \u2014 3 L",liters:3,bodyD:190,bodyH:212,neckD:112,belly:.2,lid:"button",coinR:.118},{key:"jar5",kind:"jar",label:"Pickle jar \u2014 5 L",liters:5,bodyD:182,bodyH:280,neckD:146,lid:"green",paper:"pickle",coinR:.145},{key:"bucket",kind:"heap",label:"Bucket \u2014 10 L",model:"bucket",change:"pour"},{key:"bowl",kind:"sphere",label:"Fishbowl \u2014 20 L",liters:20,bodyD:340,bodyH:330,neckD:180,fill:.64,coinR:.2},{key:"pint",kind:"glass",fillMode:"liquid",label:"Beer glass \u2014 pint",liters:.57,bodyD:88,bodyH:150,botD:60,fill:.97,model:"pint"},{key:"pint-proc",kind:"glass",fillMode:"liquid",label:"Beer glass \u2014 pint (procedural)",liters:.57,bodyD:88,bodyH:150,botD:60,fill:.97}],am="stage";function ju(i){let e=yx(i);return e.k=Math.max(e.topY/2.5,e.R/.98),i.kind==="heap"&&(e.k=1),e.coinR=e.coinR||.105,e.change=i.change||"slide",e}function xx(i,e){let t=Math.min(1,Math.max(0,(i-.7)/.54)),n=.105*Math.sin(2*e+.5)+.035*Math.sin(5*e)-.05*Math.max(0,Math.sin(e))**2;return .99+.2*Math.max(0,i-.75)+t*t*(3-2*t)*n}var _x={hat:{R:1.24,footR:.66,topY:1.1,mouthR:.62,heap:{floor:.875,height:1.3,open:.735,openY:1,r0:.6,r1:1.02,brim:xx}},tin:{R:.91,footR:.88,topY:1.28,mouthR:.58,rim:[.88,1.28],heap:{floor:1.145,height:1.02,open:.8,openY:1.28,r0:.5,r1:.86,brim:()=>1.25}},bucket:{R:1.05,footR:.8,topY:1.24,mouthR:.62,rim:[.99,1.24],heap:{floor:1.085,height:1.12,open:.89,openY:1.24,r0:.56,r1:.97,brim:()=>1.22}}};function yx(i){if(i.kind==="heap"){let{heap:a,...o}=_x[i.key];return{key:i.key,kind:"heap",heap:a,model:i.model,coinR:.15,coinH:.032,layerStep:.031,...o,dropY:a.floor+a.height+.25,fillBottom:a.floor,fillTop:a.floor+a.height,rIn:c=>c<a.openY?a.open:9}}if(i.kind==="stage")return{key:i.key,kind:"jar",stage:!0,liters:2,R:.84*.84,wall:.06*.84,coinH:.032,layerStep:.052,density:.66,wallTop:2.55*.84,shoulderEnd:2.9*.84,neckR:.554*.84,topY:3.28*.84,fillBottom:.16*.84,fillTop:2.9*.84+.06,mouthR:.49*.84,rIn(o){if(o<=2.55*.84)return .81*.84;if(o>=2.9*.84)return .53*.84;let c=(o-2.55*.84)/(.35*.84),h=c*c*(3-2*c);return(.81+(.53-.81)*h)*.84}};let e=i.bodyD/2*na,t=i.bodyH*na,n=Math.max(.02,Math.min(.04,e*.07)),r=(i.coinR||.105)/.105,s={key:i.key,kind:i.kind,liters:i.liters,handle:i.handle,R:e,H:t,wall:n,coinR:i.coinR||.105,coinH:.018*r,layerStep:.018*1.42*r,lid:i.lid,sides:i.sides,clip:i.clip,paper:i.paper,density:.86,fillBottom:n+.05};if(i.kind==="jar"){let a=i.neckD/2*na,o=Math.max(.06,Math.min(t*.18,(e*(1-(i.belly||0))-a)*1.2+.04)),c=Math.max(.05,Math.min(15*na,t*.2));s.wallTop=t-o-c,s.shoulderEnd=s.wallTop+o,s.neckR=a,s.topY=t,s.fillTop=Math.min(s.shoulderEnd+.06,t-.06),s.mouthR=a-n*.8,s.body=l=>e*(1-(i.belly||0)*((l/s.wallTop-.45)/.55)**2);let h=i.sides?Math.cos(Math.PI/i.sides):1;s.rIn=l=>{if(l<=s.wallTop)return s.body(l)*h-n;let u=s.body(s.wallTop)*h-n,d=a-n*.8;if(l>=s.shoulderEnd)return d;let p=(l-s.wallTop)/(s.shoulderEnd-s.wallTop),f=p*p*(3-2*p);return u+(d-u)*f}}else if(i.kind==="mug")s.topY=t,s.fillTop=t*(i.fill||.88),s.mouthR=e-n,s.rIn=()=>e-n;else if(i.kind==="glass"){let a=i.botD/2*na;s.rBot=a,s.topY=t,s.fillTop=t*(i.fill||.84),s.mouthR=e-n,s.rIn=o=>a+(e-a)*Math.min(1,Math.max(0,o/t))-n}else{let a=i.neckD/2*na,o=e*.92;s.cy=o,s.mouthR=a,s.topY=o+Math.sqrt(Math.max(.01,e*e-a*a)),s.fillTop=o+e*(i.fill||.5),s.rIn=c=>Math.sqrt(Math.max(4e-4,e*e-(c-o)*(c-o)))-n}return i.fillMode==="liquid"&&(s.fillMode="liquid",s.model=i.model,s.fillBottom=n+.012,om(s)),s}function om(i){let t=new Float64Array(65);for(let n=1;n<=64;n++){let r=i.fillBottom+(i.fillTop-i.fillBottom)*((n-.5)/64),s=i.rIn(r);t[n]=t[n-1]+s*s}i.levelFromPct=n=>{if(n<=0)return i.fillBottom;let r=Math.min(100,n)/100*t[64],s=i.topY*.035,a=1;for(;a<64&&t[a]<r;)a++;let o=t[a]-t[a-1]||1,c=(a-1+(r-t[a-1])/o)/64;return i.fillBottom+s+(i.fillTop-i.fillBottom-s)*c},i.liquidCone={y0:i.fillBottom,y1:i.fillTop,r0:i.rIn(i.fillBottom),r1:i.rIn(i.fillTop)}}function lm(i,e,t=null){if(!e||!e.rs||!e.rs.length)return;let n=e.rs,r=i.topY;i.rIn=s=>{let a=Math.min(.999,Math.max(0,s/r))*n.length,o=Math.min(n.length-1,Math.floor(a)),c=Math.min(n.length-1,o+1),h=a-o;return Math.max(.02,(n[o]+(n[c]-n[o])*h)*r-.004)},Number.isFinite(t)&&(i.fillBottom=Math.max(i.fillBottom,t+.004)),i.mouthR=i.rIn(i.fillTop),om(i)}var fc=[[0,1],[.86,1],[.95,.93],[1,.76],[1,.2],[1.02,.12],[1.02,0],[.9,0]],Mx={red:{color:10103340,line:fc},green:{color:2910792,line:fc},flat:{color:2377326,line:fc,tall:.8},zinc:{color:10134701,metal:.7,line:[[0,.9],[.72,.9],[.76,1],[.93,1],[1,.86],[1,.62],[1.04,.56],[1,.5],[1,.12],[1.05,.06],[1.05,0],[.9,0]],tall:1.25},dome:{color:4611170,shiny:!0,line:[[0,1],[.4,.98],[.66,.86],[.84,.6],[.92,.36],[1.03,.34],[1.03,.06],[.9,0]],tall:1.1},button:{color:6445903,line:[[0,1],[.2,1],[.27,.93],[.27,.72],[.18,.6],[.18,.5],[.8,.42],[1,.3],[1.02,.05],[.9,0]],tall:1.7}};function qu(i){if(i.fillMode==="liquid"||i.kind==="heap")return null;let e=Mx[i.lid||"red"],t=i.kind==="jar"?i.neckR*1.15:i.kind==="sphere"?i.mouthR*1.02:i.R*1.07,n=Math.max(.05,Math.min(.13,t*.26))*(e.tall||1);return{...e,r:t,h:n,y:i.topY-n*(e.line===fc?.62:.3)}}function cm(i,e){let t=i.attributes.position,n=Math.PI*2/e.sides;for(let o=0;o<t.count;o++){let c=t.getX(o),h=t.getY(o),l=t.getZ(o),u=Math.atan2(l,c),d=u-Math.round(u/n)*n,p=Math.min(1,Math.max(0,(h-e.wallTop)/(e.shoulderEnd-e.wallTop))),f=1+(Math.cos(n/2)/Math.cos(d)-1)*(1-p);t.setXYZ(o,c*f,h,l*f)}i.computeVertexNormals();let r=i.attributes.normal,s=i.parameters.points.length,a=i.parameters.segments*s;for(let o=0;o<s;o++){let c=[0,1,2].map(l=>r.getComponent(o,l)+r.getComponent(a+o,l)),h=Math.hypot(...c)||1;for(let l=0;l<3;l++)r.setComponent(o,l,c[l]/h),r.setComponent(a+o,l,c[l]/h)}return i}function hm(i,e=!1){let{neckR:t,topY:n,shoulderEnd:r}=i,s=t*1.05,a=t*.035,o=(r+n)/2-.02,c=new qi(s,a,e?3:6,e?16:40).rotateX(Math.PI/2).translate(0,o,0),h=(f,g,m)=>new R(f,g,m),l=t*.22,u=[c],d=f=>u.push(new Tr(new br(f,!1,"catmullrom",.2),e?8:20,a,e?3:6));d([h(s,o,l),h(s*1.16,o-t*.12,l),h(s*1.2,o-t*.42,l*.8),h(s*1.2,o-t*.42,-l*.8),h(s*1.16,o-t*.12,-l),h(s,o,-l)]),d([h(-s,o,l),h(-s*1.12,o+t*.12,l),h(-s*1.12,o+t*.12,-l),h(-s,o,-l)]);let p=new qi(t*(e?1.13:1.06),t*(e?.1:.05),e?4:8,e?16:40).rotateX(Math.PI/2).translate(0,n-t*(e?.1:.02),0);return{wire:eo(u.map(f=>f.toNonIndexed())),rubber:p}}function um(i,e=!1){let t=[],n=(r,s)=>t.push(new me(Math.max(.001,r),s));if(i.kind==="jar"){let{R:r,wallTop:s,shoulderEnd:a,neckR:o,topY:c}=i,h=Math.min(.05,(c-a)*.45),l=i.body||(()=>r),u=l(0),d=l(s),p=Math.min(r*.2,s*.4);if(n(.001,0),n(u*.8,0),n(u*.95,p*.3),n(l(p),p),l(p)!==d)for(let f=1,g=e?5:12;f<g;f++){let m=p+(s-p)*(f/g);n(l(m),m)}n(d,s),n(d*.96,s+(a-s)*.4),n((d+o)*.5,s+(a-s)*.8),n(o*1.02,a),n(o,a+.01),n(o,c-h),n(o*1.09,c-h*.6),n(o*1.09,c-h*.15),n(o,c),n(o*.88,c)}else if(i.kind==="mug"){let{R:r,topY:s}=i;n(.001,0),n(r*.85,0),n(r,r*.15),n(r,s-.02),n(r*1.04,s-.01),n(r*1.04,s),n(r*.9,s)}else if(i.kind==="glass"){let{R:r,rBot:s,topY:a}=i;n(.001,0),n(s*.94,0),n(s*1.04,.02),n(s,.055),n(r,a-.02),n(r*1.015,a-.008),n(r*1.015,a),n(r*.95,a)}else{let{R:r,cy:s,mouthR:a,topY:o}=i,c=Math.asin(Math.max(-1,(0-s)/r)),h=Math.asin(Math.min(1,(o-s)/r));n(.001,0);let l=e?11:22;for(let u=0;u<=l;u++){let d=c+(h-c)*(u/l);n(Math.cos(d)*r,s+Math.sin(d)*r)}n(a*.9,o)}return t}var ia="#efe2c4",dm="#b33a2c";function pm(i,e,t){let n=e/2,r=t/2;i.fillStyle="#1f5a6e",i.fillRect(0,0,e,t),i.fillStyle="#17475a";for(let a=0;a<28;a+=2)i.beginPath(),i.moveTo(n,r),i.arc(n,r,e,a/28*6.2832,(a+1)/28*6.2832),i.fill();i.save(),i.translate(n,r),i.scale(e/t*(.69/(Math.PI*.88))*t,t),i.fillStyle=ia,i.beginPath(),i.ellipse(0,0,.62,.31,0,0,7),i.fill(),((a,o)=>{i.fillStyle=a,i.beginPath(),i.moveTo(-.44*o,.01),i.bezierCurveTo(-.3,-.24*o,.06,-.2*o,.27,-.03*o),i.lineTo(.46*o,-.17*o),i.quadraticCurveTo(.38,0,.46*o,.17*o),i.lineTo(.27,.03*o),i.bezierCurveTo(.06,.2*o,-.3,.24*o,-.44*o,.01),i.fill()})("#23566f",1),i.fillStyle="#7fb0bd",i.beginPath(),i.moveTo(-.4,.035),i.bezierCurveTo(-.24,.17,.06,.15,.25,.01),i.quadraticCurveTo(-.06,.07,-.4,.035),i.fill(),i.strokeStyle=ia,i.lineWidth=.018,i.beginPath(),i.arc(-.36,0,.14,-.75,.75),i.stroke(),i.fillStyle=ia,i.beginPath(),i.arc(-.31,-.035,.026,0,7),i.fill(),i.restore();for(let[a,o,c]of[[0,.1,ia],[.1,.135,dm],[.865,.9,dm],[.9,1,ia]])i.fillStyle=c,i.fillRect(0,a*t,e,(o-a)*t+1)}function fm(i,e,t){i.fillStyle=ia,i.fillRect(0,0,e,t),i.strokeStyle="#2f6b46",i.lineWidth=t*.03,i.strokeRect(t*.05,t*.05,e-t*.1,t*.9);for(let[n,r,s,a]of[[.42,.42,-.25,"#4f8a3c"],[.56,.62,-.1,"#3c7434"]]){i.save(),i.translate(e*n,t*r),i.rotate(s),i.fillStyle=a,i.beginPath(),i.ellipse(0,0,e*.27,t*.135,0,0,7),i.fill(),i.fillStyle="rgba(225,240,170,0.75)";for(let o=0;o<9;o++)i.beginPath(),i.arc(e*(-.2+o*.05),t*(o%2?-.045:.04),t*.014,0,7),i.fill();i.restore()}i.strokeStyle="#5c8f4a",i.lineWidth=t*.014;for(let n=-4;n<=4;n++)i.beginPath(),i.moveTo(e*.83,t*.8),i.lineTo(e*(.83+n*.022),t*(.3+Math.abs(n)*.035)),i.stroke()}var mm=[[0,0],[1,0],[.5,1],[2,0],[1.5,1],[1,2]],bx=[[0,0],[1,0],[.5,1],[2,0],[1.5,1],[2.5,1]],Sx={wide:6,narrow:3};function gm(i,e){return e==="wide"?i<.9?"narrow":"wide":e==="narrow"?i>1?"wide":"narrow":i<.95?"narrow":"wide"}function vm(i,e,t){let n=e.k,r=i==="wide",s=Math.min((r?.78:.58)*n/t.H,(r?.29:.215)*n/t.R),a=t.R*s,o=a*2+.03*n,c=Math.max((r?1.55:1.34)*n,e.R*(t.under||1)+a+.1*n),h=t.H*s*t.stack,l=Sx[i],u=!t.stack,d=(u?-.78:-.55)*n,p=a*1.9;return{cls:i,scale:s,r:a,step:o,x0:c,perSide:l,capacity:l*2,halfWidth:c+o*(r?u?2.5:2:1)+a,z:d,flat:u,spot(f){let g=f%2?1:-1,[m,v]=(u?bx:mm)[Math.min(f>>1,l-1)%mm.length];return{x:g*(c+m*o),y:-.02+v*h,z:this.z+(u?v*p:-v*.02*n),lane:d+p+a*2.1,near:o*.7,side:g,row:v,turn:Math.sin(f*2.4)*.22}}}}var Tx=(i,e,t)=>{let n=Math.min(1,Math.max(0,(t-i)/(e-i)));return n*n*(3-2*n)};function Ex(i,e,t){let n=i.r0+(i.r1-i.r0)*e**.9;return i.height*(.09+.91*e**1.4)*Math.max(0,1-Math.pow(t/n,2.1))**.85}function xm(i,e,t,n){let r=[];for(let s=0;s<i.height;s+=t*1.3)for(let a=0;a<i.r1+.02;a+=e*1.74){let o=a<.05?1:Math.floor(Math.PI*2*a/(e*1.95)),c=n()*Math.PI*2;for(let h=0;h<o;h++){let l=c+h/o*Math.PI*2+(n()-.5)*.2,u=Math.max(0,a+(n()-.5)*.07),d=i.floor+s;if(u>i.open-e&&d<i.brim(u,l)+.1)continue;let p=.004;for(;p<=1&&s>Ex(i,p,u);)p+=.008;p>1||r.push({x:Math.cos(l)*u,y:d,z:Math.sin(l)*u,dir:l,d:u,lean:.2+.4*Tx(0,.8,u),rank:p+n()*.012})}}return r.sort((s,a)=>s.rank-a.rank)}var vt=(i,e,t)=>{let n=Math.min(1,Math.max(0,(t-i)/(e-i)));return n*n*(3-2*n)},Yt=(i,e,t)=>i+(e-i)*t;var wx=1.95,Ax={x:1.74,z:.42,scale:.98},gc={x:-.2,y:1.06};function Yu(i){let{k:e,rim:t,live:n,bag:r,money:s,stream:a,spot:o,copy:c}=i,h=t?{x:t[0]+.62,z:.42,scale:.84}:Ax,l=o.side;return{update(d){i.glow(vt(0,.2,d)*(1-vt(.4,.9,d)));let p=vt(.4,t?.8:.9,d)*(1-vt(t?2:1.9,t?2.45:2.4,d)),f=vt(.55,t?1:1.1,d)*(1-vt(t?1.72:1.8,t?2.2:2.3,d)),g=l>0?Math.PI*vt(.4,.85,d)*(1-vt(1.95,2.45,d)):0,m=t?(1.5+.3*vt(1,1.6,d))*f:wx*f;if(n.rotation.set(0,g,-l*m,"ZYX"),t){let _=t[0]*Math.cos(m)+t[1]*Math.sin(m),b=t[1]*Math.cos(m)-t[0]*Math.sin(m);n.position.set(l*Yt(0,h.x+gc.x-_,f)*p*e,Yt(1,gc.y-b,f)*p*e,h.z*f*p*e)}else n.position.set(l*(.12*p-.5*f)*e,(1.02*p+.62*f)*e,.24*f*e);let v=vt(.4,.62,d);r.visible=d>.4&&d<2.25,r.position.set(l*h.x*e,-.01,h.z*e);let x=vt(.9,1.7,d);if(r.scale.set((h.scale*v+.05*x)*e,h.scale*v*e,(h.scale*v+.05*x)*e),s.level(1-vt(.82,1.62,d)),d>.84&&d<1.88){a.show(46);for(let b=0;b<46;b++){let w=(b/46+d*1.7)%1,P=d-w/1.7,F=P>.8&&P<1.62,N=(b*37%11-5)*.019,L=(b*53%13-6)*.02;if(t){let W=Math.min(1,w/.6),Z=Math.max(0,w-.6)/.4,O=(.2+b*29%17/13)*t[0]*(1-W*W);a.at(b,l*(h.x+gc.x+.07+O*Math.tan(m-Math.PI/2)+.12*Z+N*.7)*e,F?(gc.y+.03+O-.5*Z*Z+N)*e:-99,(h.z+L*Yt(4,1.4,w))*e);continue}a.at(b,l*(Yt(.66,h.x,Math.pow(w,.8))+N)*e,F?(Yt(1.98,.55,w*w)+N)*e:-99,(Yt(.32,h.z,w)+L)*e)}}else a.show(0);if(d>=2.25){let _=vt(2.25,2.6,d);c.put(Yt(l*h.x*e,o.x,_),Yt(-.01,o.y,_)+Math.sin(_*Math.PI)*.45*e,Yt(h.z*e,o.z,_),Yt(h.scale*e,o.scale,_),o.turn*_)}return{arrived:d>=2.45,done:d>=2.6}},cancel:()=>{n.position.set(0,0,0),n.rotation.set(0,0,0),r.visible=!1,a.show(0),i.glow(0),s.level(0)}}}function Ju(i){let{k:e,live:t,next:n,lid:r,money:s,spot:a,copy:o}=i,c=r?r.position.y:0,h=()=>{t.position.set(0,0,0),t.rotation.set(0,0,0),t.scale.setScalar(1),t.visible=!0,n.visible=!1,n.position.set(0,0,0),r&&(r.visible=!1,r.position.y=c),i.glow(0),s.level(0)},l=!1;return{update(u){if(i.glow(.9*vt(0,.2,u)*(1-vt(.4,.9,u))),u>=1.95)return l||(l=!0,h(),o.put(a.x,a.y,a.z,a.scale,a.turn)),{arrived:!0,done:!0};r&&(r.visible=u>.28,r.position.y=c+.9*e*(1-vt(.28,.65,u))+.02*e*Math.sin(Math.PI*vt(.65,.78,u)));let d=vt(.85,1.7,u);t.position.set(a.x*d,a.y*d+Math.sin(d*Math.PI)*.32*e,a.z*d+Math.sin(d*Math.PI)*.5*e),t.scale.setScalar(Yt(1,a.scale,d)),t.rotation.y=a.turn*d,u>=1.7&&(t.visible=!1,o.put(a.x,a.y,a.z,a.scale,a.turn)),n.visible=u>1;let p=Math.min(1,Math.max(0,(u-1)/.72));return n.position.y=3.4*e*(1-p*p)+.05*e*Math.sin(Math.PI*vt(1.72,1.94,u)),{arrived:!1,done:u>=1.7}},cancel:h}}function vc(i,e,t,n){let r=i.side,s=Yt(t.x,i.x,n),a=i.lane,o=Math.abs(i.x-s),c=Math.abs(i.x-t.x)||1,h=vt(0,.4,n),l=1-vt(0,Math.min(c*.5,i.near),o),u=Yt(Yt(t.z,a,h),i.z,l);return t.clear&&Math.abs(u)<t.clear&&(s=r*Math.max(Math.abs(s),Math.sqrt(t.clear**2-u**2))),{x:s,z:u,scale:Yt(t.scale,i.scale,vt(0,.82,n)),lean:r*Math.sin(Math.PI*n)}}function Zu(i){let{k:e,live:t,next:n,money:r,spot:s,copy:a}=i,o=s.side,c=()=>{t.position.set(0,0,0),t.rotation.set(0,0,0),t.scale.setScalar(1),t.visible=!0,n.visible=!1,n.position.set(0,0,0),n.rotation.set(0,0,0),i.glow(0),i.shade.spot(1),i.shade.under(0,0,0,1,0),i.shade.under(1,0,0,1,0),r.level(0)},h=!1;return{update(l){if(h)return{arrived:!0,done:!0};if(i.glow(.9*vt(0,.2,l)*(1-vt(.4,.8,l))),l>=1.75)return h=!0,c(),a.put(s.x,s.y,s.z,s.scale,s.turn),{arrived:!0,done:!0};let u=Math.min(1,Math.max(0,(l-.5)/.95)),d=u<.25?u*u*2.2857:1-(1-u)**2*1.5238,p=vc(s,e,{x:0,z:0,scale:1},d);t.position.set(p.x,s.y*d,p.z),t.scale.setScalar(p.scale),t.rotation.set(0,s.turn*d,-.05*p.lean*(1-d)),u>=1&&(t.visible=!1,a.put(s.x,s.y,s.z,s.scale,s.turn));let f=Math.min(1,Math.max(0,(l-.72)/.98)),g=1-(1-f)**3;n.visible=l>.72,n.position.set(-o*4.9*e*(1-g),0,.55*e*(1-vt(.72,1,g)));let m=vt(.32,.5,l),v=vt(1.52,1.74,l);return i.shade.under(0,p.x,p.z,p.scale,u<1?m*Yt(1,.75,d):0),i.shade.under(1,n.position.x,n.position.z,1,n.visible?1-v:0),i.shade.spot(Math.max(1-m,v)),n.rotation.z=-o*.04*Math.sin(Math.PI*f)*(1-f),{arrived:!1,done:u>=1}},cancel:c}}function _m(i){let e=i.spot;return{update(t){let n=vt(1,1.4,t);return t>=1&&(i.money.level(0),i.copy.put(e.x,e.y,e.z,e.scale*n,e.turn)),{arrived:t>=1.4,done:t>=1.4}},cancel(){i.money.level(0)}}}var ym=[{key:"lager",body:{thin:15310874,thick:13926404,edge:16762949,edgeK:.34,low:.75},foam:{color:16775920,shade:13218437,h:.105,pore:1},settle:{col:15778406,amount:.55,t:1.6,fall:-1},bubbles:{n:150,speed:[.13,.3],size:[.01,.022],alpha:.75},jet:15775802,shine:6963718},{key:"stout",body:{thin:1836291,thick:393730,edge:9053192,edgeK:.75,low:.5},foam:{color:15983299,shade:10122056,h:.15,pore:.35},settle:{col:10910292,amount:.92,t:5,fall:1},bubbles:{n:0},jet:5909524}],Mm="lager";function io(i){return ym.find(e=>e.key===i)||ym[0]}var xc=6,Ku=9,ra=xc+Ku,Rx=.17,$u=.004,as=.16;function bm(i,e,t){let n=i.levelFromPct(t),r=Math.max(.01,i.rIn(n)-$u),s=Math.min(i.topY*e.foam.h,(n-i.fillBottom)*.55),a=n-s,o=r*Rx*Math.min(1,s/(i.topY*.06)),c=[];for(let h=0;h<xc;h++){let l=a+s*(h/(xc-1))*.97;c.push([Math.max(.01,i.rIn(l)-$u)+.0015,l,1,0])}for(let h=0;h<Ku;h++){let l=h/(Ku-1)*Math.PI/2,u=Math.cos(l)**.8,d=Math.sin(l)**.8,p=Math.hypot(u*o,d*r)||1;c.push([Math.max(5e-4,r*u),n+o*d,u*o/p,d*r/p])}return{beerY:a,top:n,rings:c}}var Sm=`
  float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
  float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
  }`,Tm=`
  mat4 mv = modelViewMatrix;
  #ifdef USE_INSTANCING
  mv = mv * instanceMatrix;
  #endif`;function Em(i,e){let t=e.body,n=e.settle,r=s=>({value:new Ge(s)});return{uCut:{value:99},uFoot:{value:i.fillBottom},uH:{value:i.topY},uThin:r(t.thin),uThick:r(t.thick),uEdge:r(t.edge),uEdgeK:{value:t.edgeK},uLow:{value:t.low},uCloud:{value:0},uCloudCol:r(n.col),uCloudK:{value:n.amount},uFall:{value:n.fall},uTime:{value:0}}}function wm(i){return new Et({uniforms:i,vertexShader:`varying vec3 vP; varying vec3 vN; varying vec3 vE;
      void main() { ${Tm}
        vP = position; vN = normalize(mat3(mv) * normal);
        vec4 e = mv * vec4(position, 1.0); vE = -e.xyz; gl_Position = projectionMatrix * e; }`,fragmentShader:`varying vec3 vP; varying vec3 vN; varying vec3 vE;
      uniform float uCut, uFoot, uH, uEdgeK, uLow, uCloud, uCloudK, uFall, uTime;
      uniform vec3 uThin, uThick, uEdge, uCloudCol;
      ${Sm}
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
      }`})}function Am(i,e){return new Et({uniforms:i,vertexShader:`varying vec3 vP; varying vec3 vN;
      ${e?`uniform vec4 uRing[${ra}];`:""}
      void main() { ${Tm}
        ${e?`vec4 g = uRing[int(position.y + 0.5)];
        vec3 p = vec3(position.x * g.x, g.y, position.z * g.x), nn = vec3(position.x * g.z, g.w, position.z * g.z);`:"vec3 p = position, nn = normal;"}
        vP = p; vN = normalize(mat3(mv) * nn);
        gl_Position = projectionMatrix * mv * vec4(p, 1.0); }`,fragmentShader:`varying vec3 vP; varying vec3 vN;
      uniform vec3 uCol, uShade; uniform float uPore, uLow, uTop;
      ${Sm}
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
      }`})}var Rm=i=>({uCol:{value:new Ge(i.foam.color)},uShade:{value:new Ge(i.foam.shade)},uPore:{value:i.foam.pore},uLow:{value:0},uTop:{value:1}});function Cm(i,e,t,n){let r=i.fillBottom,s=[new me(.001,r)];for(let a=0;a<=n;a++){let o=r+(e-r)*(a/n);s.push(new me(Math.max(.005,i.rIn(o)-$u),o))}return new wn(s,t)}function Pm(i,e){let{beerY:t,top:n,rings:r}=bm(i,e,100),s=Rm(e);s.uLow.value=t,s.uTop.value=n;let a=new wn(r.filter((o,c)=>c%3===0||c===ra-1).map(([o,c])=>new me(o,c)),20);return{H:r[ra-1][1],parts:[{geo:Cm(i,t+.01,20,5),mat:wm(Em(i,e))},{geo:a,mat:Am(s,!1)}]}}function Cx(i,e,t){let n=Cn(77);i.clearRect(0,0,e,t);for(let r=0;r<210;r++){let s=n()<.16,a=s?5+n()*5:1.4+n()*2.8,o=n()*e,c=n()*t;for(let h of[-e,0,e])for(let l of[-t,0,t]){let u=o+h,d=c+l;if(u<-20||u>e+20||d<-30||d>t+30)continue;let p=i.createRadialGradient(u,d-a*.4,a*.1,u,d,a);p.addColorStop(0,"rgba(40,24,10,0.20)"),p.addColorStop(.6,"rgba(190,170,140,0.14)"),p.addColorStop(.92,"rgba(255,246,230,0.55)"),p.addColorStop(1,"rgba(255,246,230,0)"),i.fillStyle=p,i.beginPath(),i.ellipse(u,d,a*.86,a*(s?1.25:1.05),0,0,7),i.fill(),i.fillStyle="rgba(255,255,255,0.95)",i.beginPath(),i.arc(u+a*.28,d-a*.42,Math.max(.6,a*.2),0,7),i.fill()}}}function Im(i,e,{reduced:t=!1,glassGeo:n=null}={}){let r=new Wt,s=(N,L)=>(N.renderOrder=L,N.frustumCulled=!1,r.add(N),N),a=Em(i,e),o=s(new tt(Cm(i,i.fillTop,48,18),wm(a)),2),c=Rm(e);c.uRing={value:Array.from({length:ra},()=>new Mt)};let h=56,l=[],u=[];for(let N=0;N<ra;N++)for(let L=0;L<=h;L++){let W=L/h*Math.PI*2;l.push(Math.sin(W),N,Math.cos(W))}for(let N=0;N+1<ra;N++)for(let L=0;L<h;L++){let W=N*(h+1)+L,Z=W+h+1;u.push(W,W+1,Z,W+1,Z+1,Z)}let d=new ht;d.setAttribute("position",new We(l,3)),d.setIndex(u);let p=s(new tt(d,Am(c,!0)),3);if(n){let N=rn(512,512,Cx);N.wrapS=N.wrapT=_i,s(new tt(n,new Et({transparent:!0,depthWrite:!1,uniforms:{map:{value:N},uCut:a.uCut,uFoot:a.uFoot,uSpan:{value:i.topY}},vertexShader:`varying vec3 vP; varying float vOut; varying float vFace;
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
        }`})),7).material.map=N}let f={uA:{value:0},uB:{value:0},uFade:{value:i.topY+1*i.k},uCol:{value:new Ge(e.jet)},uTime:a.uTime},g=s(new tt(new zn(1,1,1,12,14,!0),new Et({uniforms:f,transparent:!0,depthWrite:!1,vertexShader:`uniform float uA, uB, uTime; varying float vY; varying vec3 vN;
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
      }`})),3);g.visible=!1;let m=null;if(!t&&e.bubbles.n>0){let N=e.bubbles.n,L=Cn(700+N),W={aSeed:[],aRad:[],aTheta:[],aSize:[]},[Z,O]=e.bubbles.size,le=9,j=Math.floor(N/2/le);for(let fe=0;fe<N;fe++){let se=fe<le*j?fe%le:-1;W.aSeed.push(se<0?L():se*.37%1),W.aRad.push(se<0?Math.sqrt(L()):.55+.42*(se*.618%1)),W.aTheta.push(se<0?L()*Math.PI*2:se/le*Math.PI*2+.4),W.aSize.push(se<0?Z+L()*(O-Z):Z*1.15)}let $=Array.from({length:N},(fe,se)=>se<le*j?Math.floor(se/le)/j:L()),Q=new ht;Q.setAttribute("position",new ot(new Float32Array(N*3),3));for(let fe of Object.keys(W))Q.setAttribute(fe,new We(W[fe],1));Q.setAttribute("aPhase",new We($,1)),m=new Et({transparent:!0,depthWrite:!1,blending:Rn,uniforms:{uTime:a.uTime,uCut:a.uCut,uExcite:a.uCloud,uScale:{value:600},uCone:{value:new Mt(i.liquidCone.y0,i.liquidCone.y1,i.liquidCone.r0,i.liquidCone.r1)},uSpeed:{value:new me(...e.bubbles.speed)},uAlpha:{value:e.bubbles.alpha}},vertexShader:`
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
        }`}),s(new Xi(Q,m),4)}e.shine&&s(new tt(new Lt(2.5*i.k,1.7*i.k).rotateX(-Math.PI/2).translate(-.62*i.k,.006,.42*i.k),new Et({transparent:!0,depthWrite:!1,blending:Rn,uniforms:{uCol:{value:new Ge(e.shine)},uCut:a.uCut,uH:a.uH},vertexShader:"varying vec2 vUv; void main() { vUv = uv * 2.0 - 1.0; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",fragmentShader:`varying vec2 vUv; uniform vec3 uCol; uniform float uCut, uH;
        void main() { float r = length(vUv); gl_FragColor = vec4(uCol * pow(max(0.0, 1.0 - r), 1.7) * smoothstep(0.0, 0.8, uCut / uH), 1.0); }`})),0);let v=r.children.filter(N=>N!==g),x=0,_=!1,b=null,w=0,P=!1;function F(N){for(let L of v)L.visible=N>0;b=bm(i,e,N),a.uCut.value=b.beerY+.004,c.uLow.value=b.beerY,c.uTop.value=b.top,b.rings.forEach((L,W)=>c.uRing.value[W].set(...L))}return F(0),{group:r,setLevel:F,get drawn(){return o.visible?{top:c.uRing.value[xc].y,beer:a.uCut.value}:{top:i.fillBottom,beer:i.fillBottom}},setExcite(N){t||(x=Math.max(x,N),_=!1)},calm(){_=!0},pour(N,L=!1){t||(N&&(!g.visible||P)&&(w=L?as:0,P=!1,g.visible=!0),!N&&g.visible&&!P&&(w=0,P=!0))},get pouring(){return g.visible},get landsIn(){return t?0:!g.visible||P?as:Math.max(0,as-w)},get jetEnd(){return g.visible?f.uA.value:null},late:[...v,g],update(N,L){if(a.uTime.value=L,x>0&&(x=Math.max(0,x-N/(_?.5:e.settle.t))),a.uCloud.value=x,!g.visible)return;w+=N;let W=f.uFade.value,Z=b.top+.01,O=Math.min(1,w/as);P?(f.uA.value=Z,f.uB.value=W+(Z-W)*O*O,O>=1&&(g.visible=!1)):(f.uB.value=W,f.uA.value=W+(Z-W)*O*O)},get pointMaterials(){return m?[m]:[]}}}var Px=["eur","usd","gold","plain"];function td(i,e){if(Px.includes(i))return i;let t=String(e||"eur").toLowerCase();return t==="eur"?"eur":t==="usd"?"usd":"plain"}var _c=[15778398,16174188,14856012],Qu=[13732432,12876866,14523492],ed=[13949408,12896979,14870251],Dm=[16777215,16053492,15461355];function yc(i,e,t=5){i.beginPath();for(let n=0;n<t*2;n++){let r=-Math.PI/2+n*Math.PI/t,s=n%2?e*.42:e;i.lineTo(64+Math.cos(r)*s,64+Math.sin(r)*s)}i.closePath()}function Ix(i){i.beginPath();for(let[e,t]of[[37,86],[32,48],[49,63],[64,37],[79,63],[96,48],[91,86]])i.lineTo(e,t);i.closePath()}function ai(i,{bimetal:e=!1,dots:t=!1}={}){return rn(128,128,n=>{n.fillStyle=e?"#d6dade":"#dedede",n.fillRect(0,0,128,128);let r=n.createRadialGradient(50,46,10,64,64,86);if(e?(r.addColorStop(0,"#eef0f3"),r.addColorStop(.72,"#d6dade"),r.addColorStop(1,"#a9afb7")):(r.addColorStop(0,"#ffffff"),r.addColorStop(.72,"#efefef"),r.addColorStop(1,"#c8c8c8")),n.fillStyle=r,n.beginPath(),n.arc(64,64,63,0,7),n.fill(),e){let a=n.createRadialGradient(56,54,6,64,64,40);a.addColorStop(0,"#f4d98c"),a.addColorStop(.8,"#e2b04f"),a.addColorStop(1,"#bb8d33"),n.fillStyle=a,n.beginPath(),n.arc(64,64,38,0,7),n.fill(),n.strokeStyle="rgba(96,82,48,0.5)",n.lineWidth=2,n.beginPath(),n.arc(64,64,38,0,7),n.stroke()}if(n.strokeStyle="rgba(84,84,88,0.5)",n.lineWidth=4,n.beginPath(),n.arc(64,64,58,0,7),n.stroke(),n.fillStyle=n.strokeStyle="rgba(88,88,92,0.5)",t)for(let a=0;a<12;a++){let o=a/12*Math.PI*2;n.beginPath(),n.arc(64+Math.cos(o)*49,64+Math.sin(o)*49,2.6,0,7),n.fill()}else{n.lineWidth=1.6;for(let a=0;a<44;a++){let o=a/44*Math.PI*2;n.beginPath(),n.moveTo(64+Math.cos(o)*47,64+Math.sin(o)*47),n.lineTo(64+Math.cos(o)*53,64+Math.sin(o)*53),n.stroke()}}let s=e?"rgba(80,60,22,0.72)":"rgba(62,56,50,0.66)";typeof i=="function"?(n.save(),n.translate(1.5,1.8),n.fillStyle="rgba(255,255,255,0.6)",i(n),n.fill(),n.restore(),n.fillStyle=s,i(n),n.fill()):(n.font=`800 ${i.length>1?46:54}px Georgia, serif`,n.textAlign="center",n.textBaseline="middle",n.fillStyle="rgba(255,255,255,0.5)",n.fillText(i,65.5,67.5),n.fillStyle=s,n.fillText(i,64,66))})}function nd(i,e,t=16){let n=new zn(i,i,e,t),r=n.attributes.uv,s=n.attributes.normal;for(let a=0;a<r.count;a++)Math.abs(s.getY(a))<.5&&r.setXY(a,.03,.03);return n.clearGroups(),n}var Lx=[{n:"5",bg:"#bcc0c5",dk:"#565b61",band:"#dfe2e6"},{n:"10",bg:"#d89b94",dk:"#8a4a44",band:"#eecfcb"},{n:"20",bg:"#92aed6",dk:"#40608c",band:"#d3e0f0"},{n:"50",bg:"#e0a95e",dk:"#8f6222",band:"#f2ddb4"}];function Dx(i){return rn(256,128,e=>{e.fillStyle=i.bg,e.fillRect(0,0,256,128),e.fillStyle=i.band,e.fillRect(150,8,62,112),e.strokeStyle=i.dk,e.globalAlpha=.55,e.lineWidth=3,e.strokeRect(7,7,242,114),e.globalAlpha=.35,e.lineWidth=1.5,e.strokeRect(13,13,230,102),e.globalAlpha=.5,e.lineWidth=4,e.beginPath(),e.moveTo(42,102),e.lineTo(42,62),e.arc(70,62,28,Math.PI,0),e.lineTo(98,102),e.stroke(),e.globalAlpha=.3,e.lineWidth=2.5,e.beginPath(),e.moveTo(52,102),e.lineTo(52,64),e.arc(70,64,18,Math.PI,0),e.lineTo(88,102),e.stroke(),e.globalAlpha=1,e.fillStyle=i.dk,e.textAlign="center",e.textBaseline="middle",e.font="900 46px Georgia, serif",e.fillText(i.n,222,94),e.font="900 26px Georgia, serif",e.fillText(i.n,28,27)})}var Ux=[{n:"1",bg:"#a9c19a",dk:"#1f4330",oval:"#d5e2c4"},{n:"5",bg:"#b9b6cc",dk:"#43406a",oval:"#dedbe6"},{n:"10",bg:"#dcc08a",dk:"#7a4a1a",oval:"#efe0bb"},{n:"20",bg:"#8fb79a",dk:"#174a33",oval:"#cfe3cd"}];function Nx(i){return rn(256,220,e=>{for(let r of[!1,!0]){e.save(),e.translate(0,r?110:0),e.fillStyle=i.bg,e.fillRect(0,0,256,110),e.strokeStyle=i.dk,e.lineWidth=3,e.strokeRect(7,7,242,96),e.globalAlpha=.34,e.lineWidth=1;for(let s=0;s<13;s++){e.beginPath();for(let a=11;a<245;a+=5)e.lineTo(a,15+s*6.7+Math.sin(a*.075+s*.5*(r?-1:1))*4);e.stroke()}if(e.globalAlpha=1,e.fillStyle=i.oval,e.lineWidth=2,r){e.fillStyle=i.dk,e.textAlign="center",e.textBaseline="middle",e.lineWidth=1.4;for(let s=0;s<9;s++)e.beginPath(),e.ellipse(256/2,110/2,58,17,s/9*Math.PI,0,7),e.stroke();e.fillStyle=i.oval,e.beginPath(),e.arc(256/2,110/2,22,0,7),e.fill(),e.stroke(),e.fillStyle=i.dk,e.font="900 27px Georgia, serif",e.fillText(i.n,256/2,110/2+1),e.font="900 22px Georgia, serif";for(let s of[27,229])for(let a of[26,85])e.fillText(i.n,s,a)}else e.beginPath(),e.ellipse(256/2,110/2,31,38,0,0,7),e.fill(),e.stroke(),e.save(),e.translate(256/2,110/2+3),e.rotate(.42),e.fillStyle=i.dk,e.beginPath(),e.ellipse(0,11,12.5,16,0,0,7),e.fill(),e.fillRect(-2.6,-29,5.2,30),e.fillRect(-6,-32,12,5),e.fillStyle=i.oval,e.beginPath(),e.arc(0,8,4,0,7),e.fill(),e.restore(),e.fillStyle=i.dk,e.textAlign="center",e.textBaseline="middle",e.font="900 38px Georgia, serif",e.fillText(i.n,51,110/2+2),e.fillText(i.n,205,110/2+2),e.font="800 15px Georgia, serif",e.fillText(i.n,22,21),e.fillText(i.n,234,90);e.restore()}})}function Fx(i,e,t){let n=new Lt(i,e,12,5),r=n.attributes.position;for(let f=0;f<r.count;f++){let g=r.getX(f),m=r.getY(f),v=Math.sin(g*91.7+m*57.3)*43758.5453;r.setZ(f,.02*Math.sin(g*12)+.016*Math.sin(m*16+g*6)+(v-Math.floor(v)-.5)*.014)}if(n.computeVertexNormals(),!t)return n;let s=r.count,a=new ht,o=new Float32Array(s*6),c=new Float32Array(s*6),h=new Float32Array(s*4),l=[],u=n.attributes.uv,d=n.attributes.normal,p=n.index.array;for(let f=0;f<s;f++)for(let g of[0,1]){let m=(f+g*s)*3,v=g?-1:1;o[m]=r.getX(f),o[m+1]=r.getY(f),o[m+2]=r.getZ(f),c[m]=v*d.getX(f),c[m+1]=v*d.getY(f),c[m+2]=v*d.getZ(f),h[(f+g*s)*2]=g?1-u.getX(f):u.getX(f),h[(f+g*s)*2+1]=u.getY(f)*.5+(g?0:.5)}for(let f=0;f<p.length;f+=3)l.push(p[f],p[f+1],p[f+2],p[f]+s,p[f+2]+s,p[f+1]+s);return a.setAttribute("position",new ot(o,3)),a.setAttribute("normal",new ot(c,3)),a.setAttribute("uv",new ot(h,2)),a.setIndex(l),n.dispose(),a}var oi=(i,e,t,n,r)=>({key:i,kind:"coin",map:e,tints:t,scale:n,value:r}),Lm=(i,e)=>({key:i,kind:"bill",map:e,tints:Dm,scale:[.93,1.07],value:0});function id(i,e){let t;i==="usd"?t={buckets:[oi("silver",ai("25"),ed,[1,1.08],.25),oi("copper",ai("1"),Qu,[.82,.9],.01),oi("gold",ai("1"),_c,[1.02,1.1],1),...Ux.map(r=>Lm("d"+r.n,Nx(r)))],coins:[[0,.3],[1,.2],[2,.5]],bills:[[3,.38],[4,.24],[5,.18],[6,.2]],atWall:!0,billRatio:.25,noteW:.6,noteH:.258}:i==="gold"?t={buckets:[oi("gold",ai(Ix),_c,[.98,1.1],1),oi("silver",ai(r=>yc(r,27)),ed,[.92,1],1)],coins:[[0,.9],[1,.1]],bills:[],billRatio:0}:i==="plain"?t={buckets:[oi("gold",ai(r=>yc(r,27)),_c,[.94,1.04],1),oi("silver",ai(r=>yc(r,27)),ed,[.98,1.06],1),oi("copper",ai(r=>yc(r,27)),Qu,[.8,.88],1)],coins:[[0,.5],[1,.3],[2,.2]],bills:[],billRatio:0}:t={buckets:[oi("gold",ai("50",{dots:!0}),_c,[.88,.97],.5),oi("copper",ai("5",{dots:!0}),Qu,[.78,.86],.05),oi("bi",ai("2",{dots:!0,bimetal:!0}),Dm,[.98,1.06],2),...Lx.map(r=>({...Lm("b"+r.n,Dx(r)),value:+r.n}))],coins:[[1,.2],[0,.55],[2,.25]],bills:[[3,.35],[4,.3],[5,.2],[6,.15]],billRatio:e.billRatio,noteW:e.billW,noteH:e.billH};let n=r=>s=>{let a=s();for(let[o,c]of r)if(a-=c,a<0)return o;return r[r.length-1][0]};return t.look=i,t.pickCoin=n(t.coins),t.pickBill=n(t.bills),t.billGeo=t.bills.length?Fx(t.noteW,t.noteH,i==="usd"):null,t.dispose=()=>{for(let r of t.buckets)r.map.dispose();t.billGeo&&t.billGeo.dispose()},t}function Um(i){let e={ready:!1};function t(){let a=(o,c)=>new Et({depthTest:!1,depthWrite:!1,blending:Ti,uniforms:c,vertexShader:"varying vec2 vUv; void main() { vUv = uv; gl_Position = vec4(position.xy, 0.0, 1.0); }",fragmentShader:o});e.rtA=new dn(2,2),e.rtB=new dn(2,2),e.bright=a(`varying vec2 vUv; uniform sampler2D tex; uniform float uMin;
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
      }`,{tex:{value:null},uDir:{value:new me}}),e.comp=a(`varying vec2 vUv;
      uniform sampler2D tScene; uniform sampler2D tBloom; uniform float uStr;
      void main() {
        vec3 c = texture2D(tScene, vUv).rgb + texture2D(tBloom, vUv).rgb * uStr;
        gl_FragColor = vec4(c, 1.0);
      }`,{tScene:{value:null},tBloom:{value:null},uStr:{value:.45}}),e.quad=new tt(new Lt(2,2),e.bright),e.scene=new vr,e.scene.add(e.quad),e.cam=new bi(-1,1,1,-1,0,1),e.rtScene=new dn(2,2,{samples:4}),e.rtScene.isXRRenderTarget=!0,e.rtScene.texture.colorSpace=Ct,e.rtScene.texture.internalFormat="RGBA8",e.ready=!0,n()}function n(){if(!e.ready)return;let a=i.getDrawingBufferSize(new me);e.rtScene.setSize(a.x,a.y),e.rtA.setSize(Math.max(2,a.x>>1),Math.max(2,a.y>>1)),e.rtB.setSize(Math.max(2,a.x>>1),Math.max(2,a.y>>1))}function r(a,o){e.quad.material=a,i.setRenderTarget(o),i.render(e.scene,e.cam)}function s(a,o,c={}){e.ready||t(),e.bright.uniforms.uMin.value=c.threshold||.68,e.comp.uniforms.uStr.value=c.strength||.45,i.setRenderTarget(e.rtScene),i.render(a,o),e.bright.uniforms.tex.value=e.rtScene.texture,r(e.bright,e.rtA);let h=1/e.rtA.width,l=1/e.rtA.height;for(let u=1;u<=2;u++)e.blur.uniforms.tex.value=e.rtA.texture,e.blur.uniforms.uDir.value.set(h*u,0),r(e.blur,e.rtB),e.blur.uniforms.tex.value=e.rtB.texture,e.blur.uniforms.uDir.value.set(0,l*u),r(e.blur,e.rtA);e.comp.uniforms.tScene.value=e.rtScene.texture,e.comp.uniforms.tBloom.value=e.rtA.texture,r(e.comp,null)}return{render:s,resize:n}}var os={billW:.5,billH:.26,billRatio:.1,gravity:14,dprMax:1.75,dprLow:1.25,tableCoins:12};function Nm(i){let{host:e,emit:t}=i,n=i.config||{},r=!!i.reduced,s=Cn(20260703),a=Er.find(M=>M.key===n.theme)||Er[0];ea(a);let o=a.confetti.map(Du),c=sc();c.setCoins(!!n.sound),c.setFanfare(!!n.tipSound);let h=mc.find(M=>M.key===n.vessel)||mc.find(M=>M.key===am),l=ju(h),u=ss(n.scene)||is,d=!!n.notes,p=n.money,f=n.currency,g=io(n.drink||Mm).key,m={top:0,bottom:0,...n.insets||{}},v=null,x=0,_=0,b=null,w=Math.max(0,Math.floor(i.state&&i.state.bankedJars||0)),P=0,F=-1,N=0;function L(M=l){return M.fillMode==="liquid"?100:200}function W(M){return pn.clamp(+M||0,0,1)*L()}function Z(M){a=M,ea(M),ce(),u.themed&&Y(),o=M.confetti.map(Du)}let O=new ic({antialias:!0,alpha:!0,powerPreference:"high-performance"}),le=n.quality||"high",j=()=>Math.min(devicePixelRatio||1,le==="low"?os.dprLow:os.dprMax);O.setPixelRatio(j()),O.toneMapping=Hl,O.toneMappingExposure=1.06,e.appendChild(O.domElement);let $=new vr,Q=new an(36,1,.1,80),fe=new R(0,1.55,0);function se(M){let S=new vr,E=document.createElement("canvas");E.width=4,E.height=256;let J=E.getContext("2d"),ie=J.createLinearGradient(0,256,0,0);ie.addColorStop(0,M[0]),ie.addColorStop(.45,M[1]),ie.addColorStop(.8,M[2]),ie.addColorStop(1,M[3]),J.fillStyle=ie,J.fillRect(0,0,4,256);let V=new ji(E);V.colorSpace=Ct,S.add(new tt(new Sr(20,16,12),new Bt({map:V,side:Xt})));let re=(ve,Pe,Be,ut,Ke,St,zt)=>{let kt=new tt(new Lt(Be,ut),new Bt({color:new Ge(ve).multiplyScalar(Pe),side:Dt}));kt.position.set(Ke,St,zt),kt.lookAt(0,0,0),S.add(kt)};re(16773853,12,7,4,0,8,0),re(16775406,7,4,1.4,2.5,4,6),re(13623551,4,3,7,-8,2,2),re(16765160,3.5,3,7,8,1,-2),re(3355460,1.5,14,14,0,-6,0);let pe=new $s(O),Se=pe.fromScene(S,0);return pe.dispose(),Ai(S),Se}let ye=null;function ke(){ye&&ye.dispose(),ye=se(u.dome),$.environment=ye.texture}ke();let Le=null,De=null;function ce(){Le||(Le=document.createElement("canvas"),Le.width=Le.height=512,De=new ji(Le),De.colorSpace=Ct);let M=Le.getContext("2d");if(typeof u.bg=="function")u.bg(M);else{let S=u.bg==="theme"?[a.bg1,"#14101f",a.bg0]:u.bg,E=M.createRadialGradient(256,118,30,256,180,520);E.addColorStop(0,S[0]),E.addColorStop(.52,S[1]),E.addColorStop(1,S[2]),M.fillStyle=E,M.fillRect(0,0,512,512)}De.needsUpdate=!0,$.background=De}ce();let ue=new ja(u.hemi[0],u.hemi[1],u.hemi[2]);$.add(ue);let ae=new Ws(u.keyL[0],u.keyL[1]);ae.position.set(3,6,2.5),$.add(ae);let Oe=new Ws(u.rimL[0],u.rimL[1]);Oe.position.set(-3,3.5,-4),$.add(Oe);function Ze(){O.toneMappingExposure=u.exposure||1.06}Ze();function C(){ke(),Ze(),ue.color.setHex(u.hemi[0]),ue.groundColor.setHex(u.hemi[1]),ue.intensity=u.hemi[2],ae.color.setHex(u.keyL[0]),ae.intensity=u.keyL[1],Oe.color.setHex(u.rimL[0]),Oe.intensity=u.rimL[1],ce()}function A(M,S,E=!1){let J=u.glassEdge?.55:1,ie=new tt(M,new An({color:12573160,roughness:.06,metalness:0,transparent:!0,opacity:(E?.028:.055)*J,side:Xt,depthWrite:!1,envMapIntensity:(E?.3:.5)*S}));ie.renderOrder=1;let V=new tt(M,new An({color:14479096,roughness:.05,metalness:0,transparent:!0,opacity:(E?.045:.09)*J,side:ii,depthWrite:!1,envMapIntensity:(E?.9:1.55)*S}));return V.renderOrder=5,[ie,V]}let z=new Wt,k=new Wt;k.visible=!1,$.add(z,k);let T=[],I=null,H=null;function B(M,S=!1,E=!1,J=E==="glass"?3:4){let ie=new tt(M,new Et({transparent:!0,depthWrite:!1,uniforms:{uCol:{value:new Ge(u.glassEdge)}},vertexShader:`varying vec3 vN; varying vec3 vV; ${E?"varying vec4 vS; varying float vOut;":""}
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
          float f = pow(1.0 - abs(dot(normalize(vN), normalize(vV))), ${J.toFixed(1)});
          float a = ${S?"f * 0.5":E==="glass"?"f * 0.85":"1.0 - pow(1.0 - f * 0.5, 10.0)"};
          ${E?`if (vOut > 0.0) {
            float x = normalize(vS.xyz).x, tall = smoothstep(${(l.topY*.1).toFixed(3)}, ${(l.topY*.2).toFixed(3)}, vS.w) * smoothstep(${(l.topY*.97).toFixed(3)}, ${(l.topY*.86).toFixed(3)}, vS.w);
            float win = smoothstep(0.50, 0.55, x) * smoothstep(0.76, 0.70, x) * 0.34 + smoothstep(-0.80, -0.77, x) * smoothstep(-0.66, -0.70, x) * 0.22;
            a = max(a, win * tall${E==="jar"?" * 0.55":""});
            ${E==="jar"?"":`// the thick foot gathers light
            float foot = smoothstep(${(l.topY*.075).toFixed(3)}, ${(l.topY*.03).toFixed(3)}, vS.w);
            a = max(a, foot * (0.10 + 0.30 * smoothstep(0.1, 0.9, x) + 0.35 * smoothstep(0.022, 0.012, abs(vS.w / ${l.topY.toFixed(3)} - 0.022))));`}
          }`:""}
          gl_FragColor = vec4(uCol, a);
        }`}));return ie.renderOrder=6,ie}function oe(M,S={}){return new tt(M,new An({vertexColors:!0,roughness:.86,metalness:0,envMapIntensity:.5,side:Dt,...S}))}let K={plume:{roughness:.7,envMapIntensity:.7},metal:{roughness:.32,metalness:.75,envMapIntensity:1.1,side:ii}};function te(M){for(let S of M)S.removeFromParent(),S.geometry.userData.keepForever||S.geometry.dispose(),S.material.map&&S.material.map.dispose(),S.material.dispose()}function ge(){if(te(T),T=[],I=H=null,k.clear(),v&&(Ai(v.group),v=null),l.kind==="heap"){Te();return}let M=u.glassEnv,S=l.model?cc(l.model,l.topY):null,E=S||xe();T=A(E,M,!!S),u.glassEdge&&T.push(B(E,!1,S?"glass":"jar")),T.push(...Ie()),l.handle&&T.push(...nt(M));for(let ie of T){let V=new tt(ie.geometry,ie.material);V.position.copy(ie.position),V.rotation.copy(ie.rotation),V.renderOrder=ie.renderOrder,k.add(V)}if(z.add(...T),l.fillMode==="liquid"){S&&lm(l,S.userData.innerProfile,S.userData.floorY),v=Im(l,io(g),{reduced:r,glassGeo:E}),v.setLevel(x),z.add(v.group);return}let J=qu(l);I=new tt(ze(J),Ve(J)),I.position.y=J.y,I.visible=!1,z.add(I),T.push(I)}function Te(){let M=ta(l.model),S=ta("bag");!M||!S||(T=Object.entries(M).map(([E,J])=>oe(J,E==="label"?{map:rn(512,160,pm),roughness:.7}:K[E])),z.add(...T),H=oe(S.open),H.visible=!1,$.add(H),T.push(H))}function xe(M=!1){let S=new wn(um(l,M),M?l.sides?24:20:48);return l.sides?cm(S,l):S}function Ie(M=!1){let S=[],E=(J,ie)=>S.push(new tt(J,new An(ie)));if(l.clip){let{wire:J,rubber:ie}=hm(l,M);E(J,{color:12174025,roughness:.3,metalness:.8,envMapIntensity:1.2}),E(ie,{color:9057572,roughness:.85,metalness:0})}if(l.paper){let J=l.topY*.2,ie=new zn(l.R*1.008,l.R*1.008,J,M?6:16,1,!0,.12,1.05).translate(0,l.topY*.24,0);E(ie,{map:rn(256,160,fm),roughness:.85,metalness:0,envMapIntensity:.4})}return S}function ze({r:M,h:S,line:E},J=32){return new wn(E.map(([ie,V])=>new me(Math.max(.001,ie*M),V*S)),J)}function Ve({color:M,metal:S,shiny:E}){return new An({color:M,roughness:E?.2:.34,metalness:S||.15,envMapIntensity:E?.35:.7,side:Dt})}function nt(M,S=!1){let E=l.topY*.3,J=2.8,ie=new qi(E,.042,12,32,J),V=(ve,Pe,Be,ut)=>{let Ke=new tt(ie,new An({color:Pe,roughness:.05,metalness:0,transparent:!0,opacity:Be,side:ve,depthWrite:!1,envMapIntensity:ut*M}));return Ke.position.set(l.R-E*Math.cos(J/2)-.02,l.topY*.5,0),Ke.rotation.z=-J/2,Ke},re=V(Xt,12573160,.03,.4);re.renderOrder=1;let pe=V(ii,14479096,.07,1.4);if(pe.renderOrder=5,!u.glassEdge)return[re,pe];let Se=B(ie,S,!1,S?4:2.2);return Se.position.copy(pe.position),Se.rotation.copy(pe.rotation),[re,pe,Se]}let rt=null,pt=null,we=!0;function je(){return rt||([rt,pt]=[0,1].map(()=>{let M=new dn(256,256,{samples:4,colorSpace:Ct,generateMipmaps:!0,minFilter:Ji});return M.texture.anisotropy=4,M})),rt}function $e(){if(!we)return;we=!1,je();let M=Xe.map(ve=>ve.instanceMatrix.array.slice());for(let ve of Ne)ir(ve,ve.pos.x,ve.pos.y,ve.pos.z,ve.quat,ve.s);for(let ve of Xe)ve.instanceMatrix.needsUpdate=!0;let S={p:z.position.clone(),r:z.rotation.clone(),s:z.scale.x,v:z.visible};z.position.set(0,0,0),z.rotation.set(0,0,0),z.scale.setScalar(1),z.visible=!0;let E=new bi(-l.R,l.R,l.fillTop+.03,0,.1,20);E.position.set(0,0,8);let J=Xe.map(ve=>ve.count),ie=$.children.filter(ve=>ve.visible&&!ve.isLight&&ve!==z),V=z.children.filter(ve=>ve.visible&&!Xe.includes(ve));for(let ve of[...ie,...V])ve.visible=!1;Xe.forEach((ve,Pe)=>{ve.count=Pe===Me?0:be.bucketCounts[Pe]});let re=$.background;$.background=new Ge(2758660),ae.position.set(2,5.5,3.4),O.setRenderTarget(rt),O.render($,E);let pe=new bi(-1,1,1,-1,.1,20),Se=Math.max(.05,l.rIn(l.fillTop-.05)-l.coinR);pe.left=pe.bottom=-Se,pe.right=pe.top=Se,pe.updateProjectionMatrix(),pe.position.set(0,l.topY+2,0),pe.up.set(0,0,-1),pe.lookAt(0,0,0),O.setRenderTarget(pt),$.environmentIntensity=.3,ae.intensity*=.45,O.render($,pe),$.environmentIntensity=1,ae.intensity=u.keyL[1],O.setRenderTarget(null),$.background=re,Xe.forEach((ve,Pe)=>{ve.count=J[Pe],ve.instanceMatrix.array.set(M[Pe]),ve.instanceMatrix.needsUpdate=!0}),z.position.copy(S.p),z.rotation.copy(S.r),z.scale.setScalar(S.s),z.visible=S.v;for(let ve of[...ie,...V])ve.visible=!0}function Ot(){let M=u.glassEnv,S=(Pe,Be,ut,Ke)=>({geo:Pe,mat:Be,local:ut,renderOrder:Ke}),E=new Ye,J=Pe=>S(new Lt(Pe*3,Pe*3),new Bt({map:rn(64,64,Be=>{let ut=Be.createRadialGradient(32,32,4,32,32,31);ut.addColorStop(0,"rgba(0,0,0,0.62)"),ut.addColorStop(.45,"rgba(0,0,0,0.34)"),ut.addColorStop(1,"rgba(0,0,0,0)"),Be.fillStyle=ut,Be.fillRect(0,0,64,64)}),transparent:!0,depthWrite:!1}),new Ye().makeRotationX(-Math.PI/2).setPosition(0,.03,0),0);if(l.kind==="heap"){let Pe=ta("bag");if(!Pe)return{R:.5,H:.95,stack:.52,under:.95,parts:[]};let Be=oe(Pe.closed);return{R:.5,H:.95,stack:.52,under:.95,parts:[J(.5),S(Pe.closed,Be.material,E,0)]}}let ie=l.model?cc(l.model,l.topY):null,V=ie?lc(ie.userData.shape,l.topY,!0):xe(!0),[re,pe]=A(V,M,!!ie);re.material.dispose();let Se=[J(l.R)],ve=l.topY;if(l.fillMode==="liquid"){let Pe=Pm(l,io(g));for(let Be of Pe.parts)Se.push(S(Be.geo,Be.mat,E,0));ve=Math.max(ve,Pe.H)}else{let Pe=l.fillTop+.01,Be=[new me(.001,.03)];for(let kt=0;kt<=12;kt++){let Gn=.03+(Pe-.03)*(kt/12);Be.push(new me(Math.max(.01,l.rIn(Gn)-.012),Gn))}Be.push(new me(.001,Pe));let ut=new wn(Be,24),Ke=ut.attributes.position,St=ut.attributes.uv;for(let kt=0;kt<Ke.count;kt++)St.setXY(kt,Ke.getX(kt)/l.R/2+.5,Ke.getY(kt)/(l.fillTop+.03));$e(),Se.push(S(ut,new Bt({map:rt.texture}),E,0));let zt=qu(l);Se.push(S(ze(zt,18),Ve(zt),new Ye().setPosition(0,zt.y,0),0)),ve=zt.y+zt.h}for(let Pe of Ie(!0))Se.push(S(Pe.geometry,Pe.material,E,0));if(Se.push(S(V,pe.material,E,5)),u.glassEdge&&Se.push(S(V,B(V,!0).material,E,6)),l.handle){let Pe=nt(M,!0);for(let Be of Pe)Be.updateMatrix(),Se.push(S(Be.geometry,Be.material,Be.matrix.clone(),Be.renderOrder))}return{R:l.R,H:ve,stack:l.fillMode==="liquid"?0:.99,under:1,parts:Se}}let Ue=null,ft=null,Je=[],st=null,wt=!1,G=2,bt=new R,Ut=new R,xt=new It,ln=new Ye,In=new Ye,yn=new R(0,1,0);function Jt(M,S,E,J,ie,V){In.compose(bt.set(S,E,J),xt.setFromAxisAngle(yn,V),Ut.setScalar(Math.max(1e-4,ie)));for(let re of Je)re.mesh.setMatrixAt(M,ln.multiplyMatrices(In,re.local)),re.mesh.instanceMatrix.needsUpdate=!0,re.mesh.count=Math.max(re.mesh.count,M+1)}let qn=M=>Jt(M,0,-50,0,0,0),Mn=()=>{for(let M of Je)M.mesh.count=Nn.length?st.capacity+G:Yn()},Yn=()=>Math.min(w,st.capacity);function Jn(M){let S=st.spot(M),E=M>=st.capacity;return E&&(S.x=S.side*(st.x0+st.step*.5),S.y=-.02,S.z=st.flat?S.lane:st.z+st.r*2.1),{...S,scale:st.scale,slot:E?st.capacity+M%2:M,over:E}}function Zt(){ft&&Ai(ft),ft=new Wt,wt=!1,Nn=[];let M=Ot();st=vm(Ue||"wide",l,M),Je=M.parts.map(S=>{let E=new xr(S.geo,S.mat,st.capacity+G);return E.renderOrder=S.renderOrder,E.frustumCulled=!1,ft.add(E),{mesh:E,local:S.local}});for(let S=0;S<st.capacity+G;S++)if(S<Yn()){let E=Jn(S);Jt(S,E.x,E.y,E.z,E.scale,E.turn)}else qn(S);Mn(),$.add(ft),ps=!0}let Zn=null,Rr=null,Ln=null;function Ki(){let M=Zn.getContext("2d"),S=M.createRadialGradient(128,128,8,128,128,52);S.addColorStop(0,"rgba(0,0,0,0.55)"),S.addColorStop(1,"rgba(0,0,0,0)"),M.fillStyle=S,M.fillRect(0,0,256,256)}function Ai(M){M.removeFromParent(),M.traverse(S=>{if(S.isInstancedMesh&&S.dispose(),S.geometry&&!S.geometry.userData.keepForever&&S.geometry.dispose(),S.material)for(let E of Array.isArray(S.material)?S.material:[S.material])E.map&&E.map.dispose(),E.bumpMap&&E.bumpMap!==E.map&&E.bumpMap.dispose(),E.dispose()})}let _t=null,$i=null;function Cr(){let M=le==="low";for(let S of _t.userData.detail||[])S.visible=!M;_t.traverse(({geometry:S})=>{S&&S.userData.least&&S.setDrawRange(0,M?S.userData.least:1/0)})}function U(){let M=0;return _t.traverseVisible(({geometry:S})=>{S&&(M+=Math.min(S.drawRange.count,(S.index||S.attributes.position).count)/3)}),M}function Y(){_t&&Ai(_t),_t=new Wt,$i=u.build(_t,l,a)||null,$.add(_t),Cr(),y(),he(),Ln||(Zn=document.createElement("canvas"),Zn.width=Zn.height=256,Rr=new ji(Zn),Ki(),Ln=new tt(new Lt(3.4,3.4),new Bt({map:Rr,transparent:!0,depthWrite:!1})),Ln.rotation.x=-Math.PI/2,Ln.position.y=.012,$.add(Ln)),Ln.scale.setScalar((l.footR||l.R)*1.5)}let de=[];function y(){let M=u.bar&&_t.userData.shade;de=M?[0,1].map(()=>{let S=new tt(M.geometry,M.material.clone());return S.rotation.copy(M.rotation),S.visible=!1,M.parent.add(S),S}):[],ps=!0}let D={spot(M){let S=_t&&_t.userData.shade;S&&(S.material.opacity=M),Ln&&(Ln.material.opacity=M)},under(M,S,E,J,ie){let V=de[M],re=_t.userData.shade;V&&(V.visible=ie>0,V.material.opacity=ie,V.scale.setScalar(J),V.position.set(S/l.k+re.position.x*J,re.position.y,E/l.k+re.position.z*J))}},q=new an;function he(){let{whole:M=[],wide:S=[]}=_t?_t.userData:{};if(!(M.length||S.length)||!e.clientHeight)return;let E=11*Math.PI/180;q.projectionMatrix.copy(Q.projectionMatrix),q.position.set(fe.x,fe.y+Nr*Math.sin(E),fe.z+Nr*Math.cos(E)),q.lookAt(fe),q.updateMatrixWorld(),_t.updateMatrixWorld(!0);let J=(V,re,pe,Se)=>V.localToWorld(new R(re,pe,Se)).project(q),ie=-1+2*m.bottom/e.clientHeight;for(let V of M){V.geometry.computeBoundingBox();let re=V.geometry.boundingBox;V.visible=!1;for(let pe=1;pe>=(V.userData.least||1)-1e-6&&!V.visible;pe-=.05)V.scale.setScalar(pe),V.updateWorldMatrix(!1,!0),V.visible=J(V,(re.min.x+re.max.x)/2,re.min.y,re.max.z).y>ie+(V.userData.least?.02:.05)}for(let V of S){V.geometry.computeBoundingBox();let re=V.geometry.boundingBox;V.visible=[re.min.x,re.max.x].every(pe=>Math.abs(J(V,pe,(re.min.y+re.max.y)/2,re.min.z).x)<1)}}function ee(){let{whole:M=[],wide:S=[]}=_t.userData;return{whole:M.map(E=>{let J=E.geometry.boundingBox,ie=E.localToWorld(new R(0,J.min.y,J.max.z)).project(Q).y;return{seen:E.visible,size:E.scale.x,above:Math.round((ie+1)/2*e.clientHeight-m.bottom)}}),wide:S.map(E=>E.visible)}}function X(){let M=[],S=new qr,E=new R,J=new R;$.updateMatrixWorld(!0),_t.traverseVisible(re=>{re.isMesh&&![].concat(re.material)[0].transparent&&M.push(re)}),J.setFromMatrixColumn(Q.matrixWorld,0);let ie=0,V=0;for(let re=.1;re<1;re+=.2)for(let pe=-.8;pe<1;pe+=.4)E.set(0,pn.lerp(l.fillBottom,l.fillTop,re),0).addScaledVector(J,pe*l.R).sub(Q.position),S.far=E.length()-l.R,S.set(Q.position,E.normalize()),ie++,S.intersectObjects(M,!1).length&&V++;return V/ie}let ne=id(td(p,f),os),_e=[],Me=-1;function Re(){_e=[...ne.buckets,ne.buckets.find(M=>M.key==="gold")],Me=_e.length-1}Re();function Ee(M,S){let E=new nn;return xm(l.heap,l.coinR,l.coinH,M).map(J=>{let ie=J.d<.5&&M()<S*1.15,V=ie?ne.pickBill(M):ne.pickCoin(M),re=_e[V],pe=new It;if(ie){let Se=(M()-.5)*1.7+(M()<.3?Math.PI:0);pe.setFromEuler(E.set((M()-.5)*.4,Se,(M()-.5)*.55,"YXZ"))}else pe.setFromEuler(E.set((M()-.5)*.5+Math.sin(J.dir)*J.lean,M()*Math.PI*2,(M()-.5)*.5-Math.cos(J.dir)*J.lean,"XZY"));return{kind:re.kind,bucket:V,pos:new R(J.x,J.y+(ie?.09:0),J.z),quat:pe,tint:Math.floor(M()*re.tints.length),s:re.scale[0]+M()*(re.scale[1]-re.scale[0]),slot:0}})}function He(){let M=[],S=new nn,E=new It,J=new It,ie=new It;ie.setFromEuler(new nn(-Math.PI/2,0,0));let V=Cn(9e3+[...l.key].reduce((Tn,Rt)=>Tn+Rt.charCodeAt(0),0)+(d&&ne.bills.length?7:0)),re=d&&ne.bills.length&&l.rIn(l.fillBottom+.05)>.32?ne.billRatio:0,pe=re>0&&ne.atWall,Se=Math.min(l.fillTop,l.kind==="jar"?l.wallTop:9),ve=Se-.12-l.fillBottom,Pe=pe?Math.round(1.05*Math.PI*l.rIn(l.fillBottom+ve*.4)*ve/(ne.noteW*ne.noteH)):0,Be=l.fillBottom+.1,ut=V()*7;l.kind==="heap"&&(M=Ee(V,re));let Ke=l.coinR,St=l.fillBottom;for(;l.kind!=="heap"&&St<=l.fillTop;){let Tn=l.rIn(St),Rt=Math.max(.02,Tn+.012-Ke),En=Tn/Ke,Di=l.stage?.35:pn.clamp((En-2.2)*.2,.03,.24),Qn=[];if(l.stage){let en=Math.max(3,Math.floor(Rt*Rt/(Ke*Ke)*l.density)),Ht=V()*Math.PI*2;for(let Vn=0;Vn<en;Vn++)Qn.push({rad:Rt*Math.sqrt((Vn+.5)/en)*(.94+V()*.1),th:Vn*2.399963+Ht+(V()-.5)*.6})}else{let en=[];for(let Ht=Rt;Ht>Ke*.55;Ht-=Ke*2.02)en.push(Ht);(!en.length||en[en.length-1]>=Ke*2)&&en.push(0),en.reverse();for(let Ht of en){let Vn=Ht<Ke*1.02?1:Math.max(1,Math.floor(Math.PI/Math.asin(Math.min(1,Ke/Ht)))),or=V()*Math.PI*2;for(let Br=0;Br<Vn;Br++)Qn.push({rad:Ht===Rt?Ht*(1-V()*.01):Math.min(Rt,Ht*(1+(V()-.5)*.05)),th:or+(Br+(V()-.5)*.14)/Vn*Math.PI*2})}}for(let en of Qn){let Ht=en.rad,Vn=en.th,or=new It,Br=!pe&&V()<re;Br&&(Ht=Math.min(Ht,Math.max(.03,l.rIn(St)-.04-.27)));let E0=l.stage?.03:l.coinH,w0=new R(Math.cos(Vn)*Ht,St+(V()-.5)*E0,Math.sin(Vn)*Ht);Br?(E.setFromEuler(S.set(0,V()*Math.PI*2,0)),J.setFromEuler(S.set((V()-.5)*.5,0,(V()-.5)*.5)),or.multiplyQuaternions(E,J).multiply(ie)):or.setFromEuler(S.set((V()-.5)*2*Di,V()*Math.PI*2,(V()-.5)*2*Di));let _o;Br?_o=ne.pickBill(V):_o=ne.pickCoin(V);let fa=_e[_o];M.push({kind:fa.kind,bucket:_o,pos:w0,quat:or,tint:Math.floor(V()*fa.tints.length),s:fa.scale[0]+V()*(fa.scale[1]-fa.scale[0]),slot:0})}for(;pe&&St>=Be&&St<=Se-.12;){let en=ne.pickBill(V),Ht=ut;ut+=2.399963,Be+=ve/Pe;let Vn=Math.atan((l.rIn(St+.11)-l.rIn(St-.05))/.16),or=l.rIn(St+.03)+(l.kind==="sphere"?-.012:.012);M.push({kind:"bill",bucket:en,tint:0,s:1,slot:0,pos:new R(Math.cos(Ht)*or,St+.03,Math.sin(Ht)*or),quat:new It().setFromEuler(S.set(Vn,Math.PI/2-Ht,(V()-.5)*.9,"YXZ"))})}let xo=l.stage?1:(1.16+Di)/1.42;St+=l.layerStep*xo*(.94+V()*.12)}let zt=[];if(l.kind==="jar"&&l.mouthR>.17&&!pe){let Tn=Math.min(l.topY-.42,l.fillTop+.05);for(let Rt=M.length-1;Rt>=Math.floor(M.length*.86)&&zt.length<6;Rt--){let En=M[Rt];if(En.kind!=="bill")continue;zt.push(Rt);let Di=V()*Math.PI*2,Qn=V()*Math.min(.14,l.mouthR*.35);En.pos.set(Math.cos(Di)*Qn,Tn+V()*.16,Math.sin(Di)*Qn),E.setFromEuler(S.set(0,V()*Math.PI*2,0)),J.setFromEuler(S.set((V()-.5)*.35,0,Math.PI/2+(V()-.5)*.3)),En.quat.copy(E).multiply(J)}}if(l.kind!=="heap"&&M.length>900){let Tn=l.fillTop-3.2*l.layerStep,Rt=.45-M.length/12e3;M=M.filter(En=>En.kind==="bill"||En.pos.y>Tn||Math.hypot(En.pos.x,En.pos.z)>l.rIn(En.pos.y)-.02-Ke*2.6||V()<Rt)}let kt=M.length,Gn=_e[Me],Fr=[],ar=l.R+(l.kind==="heap"?.05:Ke+.05),b0=Math.max(ar+3.5*Ke,1.9*l.k),S0=1.1*l.k-Ke,T0=Ke-.3*l.k;for(let Tn=0;Tn<1500&&Fr.length<os.tableCoins;Tn++){let Rt=(V()-.5)*Math.PI,En=ar+(b0-ar)*V(),Di=Math.cos(Rt)*En*(Fr.length%2?1:-1),Qn=Math.sin(Rt)*En;if(Qn>S0||Qn<T0||Fr.some(en=>Math.hypot(en.x-Di,en.z-Qn)<2.08*Ke))continue;let xo=new R(Di,-.02+l.coinH*.5+.004+.012,Qn);Fr.push(xo),M.push({kind:"coin",bucket:Me,out:!0,pos:xo,quat:new It().setFromEuler(S.set((V()-.5)*.1,V()*Math.PI*2,(V()-.5)*.1,"XYZ")),tint:Math.floor(V()*Gn.tints.length),s:Gn.scale[0]+V()*(Gn.scale[1]-Gn.scale[0]),slot:0})}let Bc=_e.map(()=>0),Cd=_e.map(()=>[0]);for(let Tn of M){Tn.slot=Bc[Tn.bucket]++;for(let Rt=0;Rt<_e.length;Rt++)Cd[Rt].push(Bc[Rt])}return{items:M,bucketCounts:Bc,prefs:Cd,poked:zt,nIn:kt}}let be={items:[],bucketCounts:[],prefs:[],poked:[],nIn:0},Ne=[],Xe=[],it=null,qe=null,Ce=null,Qe=null;function Vt(M,S){let E=M.clone(),J=E.attributes.position;for(let ie=0;ie<J.count;ie++){let V=J.getX(ie)/S,re=S+J.getZ(ie)*.6;J.setX(ie,Math.sin(V)*re),J.setZ(ie,Math.cos(V)*re-S)}return E.computeVertexNormals(),E}function lt(M){return new An({map:M.map,metalness:.82,roughness:.34,envMapIntensity:1.25*(u.coinEnv||1),emissive:u.coinWarm||0,emissiveMap:u.coinWarm?M.map:null})}function et(){for(let E of Xe)E.removeFromParent(),E.material.dispose(),E.dispose();if(Ce){Ce.removeFromParent();for(let E of Ce.children)E.material.dispose(),E.dispose()}if(it&&it.dispose(),qe&&qe.dispose(),qe=null,it=nd(l.coinR,l.coinH),l.fillMode==="liquid"){Pr(),be={items:[],bucketCounts:_e.map(()=>0),prefs:_e.map(()=>[0]),poked:[],nIn:0},Ne=be.items,ud(),Xe=[];return}be=He(),Ne=be.items,we=!0,ud(),Ne.length>900&&(it.dispose(),it=nd(l.coinR,l.coinH,10)),Pr(),ne.atWall&&l.kind!=="heap"&&(qe=Vt(ne.billGeo,l.rIn(l.fillBottom+.3)+.012)),Xe=_e.map((E,J)=>{let ie=Math.max(1,be.bucketCounts[J]),V=E.kind==="coin"?new xr(it,lt(E),ie):new xr(qe||ne.billGeo,new An({map:E.map,metalness:0,roughness:.8,envMapIntensity:.4,side:ne.look==="usd"?ii:Dt}),ie);return V.instanceMatrix.setUsage(hu),V.frustumCulled=!1,(J===Me?$:z).add(V),V});let M=new Ge,S=new Ye;for(let E of Ne){let J=Xe[E.bucket];M.setHex(_e[E.bucket].tints[E.tint]),J.setColorAt(E.slot,M),S.compose(E.pos,E.quat,new R(E.s,E.s,E.s)),J.setMatrixAt(E.slot,S)}for(let E of Xe)E.instanceColor&&(E.instanceColor.needsUpdate=!0),E.count=0}let sn=56,Qi=[];function Pr(){let M=Cn(61),S=new Ge,E=new Map;Ce=new Wt,Ce.visible=!1,Qi=[];for(let J=0;J<sn;J++){let ie=ne.pickCoin(M),V=_e[ie];if(!E.has(ie)){let Se=new xr(it,lt(V),sn);Se.frustumCulled=!1,Se.count=0,E.set(ie,Se),Ce.add(Se)}let re=E.get(ie),pe=re.count++;re.setColorAt(pe,S.setHex(V.tints[J%V.tints.length])),Qi.push({mesh:re,slot:pe,s:(V.scale[0]+V.scale[1])/2})}for(let J of Ce.children)J.count=0;$.add(Ce)}let li=new nn,Dn=new It,er=new R,Kn=new R,aa=new Ye,$n={show(M){Ce.visible=M>0;for(let S of Ce.children)S.count=0;for(let S=0;S<M;S++)Qi[S].mesh.count++},at(M,S,E,J){Dn.setFromEuler(li.set(M*1.7+E*2.6,M*2.9,M*.8+E*1.9));let{mesh:ie,slot:V,s:re}=Qi[M];ie.setMatrixAt(V,aa.compose(er.set(S,E,J),Dn,Kn.setScalar(re))),ie.instanceMatrix.needsUpdate=!0}},tr=96,Ri=new ht,ls=new Float32Array(tr*3),at=new Float32Array(tr),ro=new Float32Array(tr);Ri.setAttribute("position",new ot(ls,3)),Ri.setAttribute("aLife",new ot(at,1)),Ri.setAttribute("aSize",new ot(ro,1));let bn=new Et({transparent:!0,depthWrite:!1,blending:Rn,uniforms:{uScale:{value:600}},vertexShader:`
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
      }`}),ci=new Xi(Ri,bn);ci.frustumCulled=!1,$.add(ci);let cs=0,hi=0;function Ir(M,S){let E=cs;cs=(cs+1)%tr,ls[E*3]=M.x,ls[E*3+1]=M.y+.05,ls[E*3+2]=M.z,at[E]=1,ro[E]=S!==void 0?S:.06+s()*.06,hi++,Ri.attributes.position.needsUpdate=!0}function Nt(M){if(hi){hi=0;for(let S=0;S<tr;S++)at[S]>0&&(at[S]=Math.max(0,at[S]-M*2.6),at[S]>0&&hi++);Ri.attributes.aLife.needsUpdate=!0}}let mn=10,Un=new ht,gn=new Float32Array(mn*3),Kt=new Float32Array(mn),vn=new Float32Array(mn),hs=new Float32Array(mn);Un.setAttribute("position",new ot(gn,3)),Un.setAttribute("aLife",new ot(Kt,1)),Un.setAttribute("aSize",new ot(vn,1)),Un.setAttribute("aRot",new ot(hs,1));let so=new Et({transparent:!0,depthWrite:!1,blending:Rn,uniforms:{uScale:{value:600}},vertexShader:`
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
      }`}),oa=new Xi(Un,so);oa.frustumCulled=!1,$.add(oa);let Mc=0,ao=0,oo=new R;function Gm(M,S){let E=Mc;Mc=(Mc+1)%mn,oo.copy(Q.position).sub(M).normalize().multiplyScalar(.09),gn[E*3]=M.x+oo.x,gn[E*3+1]=M.y+.03+oo.y,gn[E*3+2]=M.z+oo.z,Kt[E]=1,vn[E]=S!==void 0?S:.26+s()*.2,hs[E]=s()*Math.PI,ao++,Un.attributes.position.needsUpdate=!0,Un.attributes.aRot.needsUpdate=!0,Un.attributes.aSize.needsUpdate=!0}function Vm(M){if(ao){ao=0;for(let S=0;S<mn;S++)Kt[S]>0&&(Kt[S]=Math.max(0,Kt[S]-M*1.15),Kt[S]>0&&ao++);Un.attributes.aLife.needsUpdate=!0}}let ui=160,nr=new ht,Lr=new Float32Array(ui*3),Dr=new Float32Array(ui),ad=new Float32Array(ui),lo=new Float32Array(ui*3),di=new Float32Array(ui*3);nr.setAttribute("position",new ot(Lr,3)),nr.setAttribute("aLife",new ot(Dr,1)),nr.setAttribute("aSize",new ot(ad,1)),nr.setAttribute("aCol",new ot(lo,3));let od=new Et({transparent:!0,depthWrite:!1,blending:Yr,uniforms:{uScale:{value:600}},vertexShader:`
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
      }`}),ld=new Xi(nr,od);ld.frustumCulled=!1,$.add(ld);let la=0,bc=0;function co(M,S=1){for(let E=0;E<M;E++){let J=bc;bc=(bc+1)%ui,Lr[J*3]=(s()-.5)*.6,Lr[J*3+1]=(l.dropY||l.topY)+.15+s()*.2,Lr[J*3+2]=(s()-.5)*.6,di[J*3]=(s()-.5)*3.6,di[J*3+1]=2+s()*2.6,di[J*3+2]=(s()-.5)*3.6,Dr[J]=1,ad[J]=(.1+s()*.12)*S;let ie=o[E%o.length];lo[J*3]=ie[0],lo[J*3+1]=ie[1],lo[J*3+2]=ie[2]}la=Math.min(ui,la+M),nr.attributes.aCol.needsUpdate=!0}function Wm(M){if(!la)return;la=0;let S=1-1.1*M;for(let E=0;E<ui;E++)Dr[E]<=0||(Dr[E]=Math.max(0,Dr[E]-M*.22),Dr[E]>0&&la++,di[E*3+1]-=2.4*M,di[E*3]*=S,di[E*3+1]*=S,di[E*3+2]*=S,Lr[E*3]+=di[E*3]*M+Math.sin((1-Dr[E])*9+E)*M*.35,Lr[E*3+1]+=di[E*3+1]*M,Lr[E*3+2]+=di[E*3+2]*M);nr.attributes.position.needsUpdate=!0,nr.attributes.aLife.needsUpdate=!0}let Ft=0,$t=0,Ci=0,ho=.03,Sn=[],Qt=[],Hn=new Set,cd=new Ye,Sc=new R,hd=new R,Ur=new It;function ir(M,S,E,J,ie,V){Sc.set(S,E,J),hd.setScalar(Math.max(1e-4,V)),cd.compose(Sc,ie,hd),Xe[M.bucket].setMatrixAt(M.slot,cd)}function uo(M){let S=Ne[M];ir(S,S.pos.x,S.pos.y,S.pos.z,S.quat,S.s)}function Tc(){for(let M=0;M<Xe.length;M++)Xe[M].count=be.prefs[M][Ft];Ec(Ft-Sn.length)}function ud(){if(Qe){for(let pe of[Qe,Qe.userData.cap])pe.removeFromParent(),pe.geometry.dispose(),pe.material.dispose();Qe=null}if(l.kind==="heap"||!Ne.length||l.rIn(l.fillBottom+.05)<.3)return;let M=[];for(let pe=0;pe<=12;pe++){let Se=l.fillBottom+(l.fillTop-l.fillBottom)*(pe/12);M.push(new me(Math.max(.02,l.rIn(Se)-l.coinR*1.5),Se))}let S=new wn(M,24),E=S.attributes.position,J=S.attributes.uv;for(let pe=0;pe<E.count;pe++)J.setXY(pe,.5-E.getX(pe)/l.R/2,(E.getY(pe)+.05)/(l.fillTop+.09));let ie=new Bt({map:je().texture,side:Dt}),V={value:0};ie.onBeforeCompile=pe=>{pe.uniforms.uTop=V,pe.vertexShader=pe.vertexShader.replace("void main() {",`varying float vUp;
void main() {
 vUp = position.y;`),pe.fragmentShader=pe.fragmentShader.replace("void main() {",`varying float vUp; uniform float uTop;
void main() {
 if (vUp > uTop) discard;`)},Qe=new tt(S,ie),Qe.userData.top=V,Qe.userData.radius=pe=>Math.max(.02,l.rIn(pe)-l.coinR*1.5);let re=new tt(new yr(1,24),new Bt({map:pt.texture,color:ie.color}));re.rotation.x=-Math.PI/2,re.visible=!1,Qe.userData.cap=re,z.add(re),Qe.visible=!1,z.add(Qe)}function Ec(M){if(!Qe)return;let S=M>12?Ne[Math.min(be.nIn,M)-1].pos.y-.07:0;Qe.visible=S>l.fillBottom,Qe.userData.top.value=S;let E=Qe.userData.cap;E.visible=Qe.visible,E.position.y=S,E.scale.setScalar(Qe.userData.radius(S))}function Xm(){return new It().setFromEuler(new nn(s()*Math.PI*2,s()*Math.PI*2,s()*Math.PI*2))}let wc=0;function jm(M){let S=Ne[M],E;if(S.out){let V=Math.atan2(S.pos.z,S.pos.x)+(s()-.5)*.5,re=Math.max(l.R+.2,Math.hypot(S.pos.x,S.pos.z))+s()*.1;E=new R(Math.cos(V)*re,(l.dropY||l.topY)+.25+s()*.35,Math.sin(V)*re)}else{let V=Math.max(.03,l.mouthR*.42),re=wc*2.39996,pe=Math.sqrt((wc%9+.5)/9)*V;wc++,E=new R(Math.cos(re)*pe,(l.dropY||l.topY)+.2+s()*.32,Math.sin(re)*pe)}let J=Math.sqrt(2*Math.max(.15,E.y-S.pos.y)/os.gravity),ie=new R(s()-.5,s()-.5,s()-.5).normalize();Sn.push({i:M,t:0,dur:J,from:E,q0:Xm(),axis:ie,w:4+s()*7,sparked:!1}),ir(S,E.x,E.y,E.z,Ur.copy(S.quat),S.s*.9)}function dd(M){return M>=199.95?Ne.length:M<=0?0:Math.max(1,Math.round(be.nIn*M/200))}function qm(M){return be.nIn?Math.min(200,M/be.nIn*200):0}let At=null,Pi=[],Nn=[],Ii=new tt(new Lt(1,1),new Bt({map:rn(128,128,M=>{let S=M.createRadialGradient(64,64,4,64,64,63);S.addColorStop(0,"rgba(255,205,110,0.75)"),S.addColorStop(.4,"rgba(255,190,90,0.28)"),S.addColorStop(1,"rgba(255,190,90,0)"),M.fillStyle=S,M.fillRect(0,0,128,128)}),transparent:!0,depthWrite:!1,blending:Rn,toneMapped:!1}));Ii.visible=!1,$.add(Ii);function pd(M){Ii.visible=M>.01,Ii.material.opacity=M,Ii.material.color.setHex(u.glow||16777215),Ii.scale.setScalar(4.4*l.k),Ii.position.set(0,1.1*l.k,-.45*l.k)}let Ac={level(M){if(v){v.setLevel(M*100);return}let S=Math.round(be.nIn*M);for(let E=0;E<Xe.length;E++)E!==Me&&(Xe[E].count=be.prefs[E][S]);Ec(S)}};function fd(M){if(!Xe.length)return;let S=Xe[Me];S.count=M>0?be.bucketCounts[Me]:0;for(let E=be.nIn;E<Ne.length;E++){let J=Ne[E];ir(J,J.pos.x,J.pos.y,J.pos.z,J.quat,J.s*(M>0?M:1))}S.instanceMatrix.needsUpdate=!0}function Ym(){let M=Pi.shift(),S=Jn(w);$t=0,Ft=0,Ci=0,N=0,Sn.length=0,Qt.length=0,Hn.clear(),b=null,x=0,_=0,sr.clear(),Ac.level(1),v&&(v.pour(!1),v.calm());let E=r?_m:l.change==="pour"&&H?Yu:v&&u.bar?Zu:Ju;At={n:M,first:w,t:0,landed:0,arrived:!1,rainAt:-1,table:1,co:E({k:l.k,rim:l.rim,live:z,next:k,lid:I,bag:H,money:Ac,stream:$n,spot:S,copy:{put:(J,ie,V,re,pe)=>{(!At||!At.landed)&&Jt(S.slot,J,ie,V,re,pe)},hide:()=>qn(S.slot)},glow:pd,shade:D})}}function md(M){let S=Jn(M);Jt(S.slot,S.x,S.y,S.z,S.scale,S.turn),S.over&&(Nn=[...Nn.filter(E=>E.slot!==S.slot),{...S,t:0}]),At.landed++,w++,P=Math.max(0,P-1),Ir(Sc.set(S.x,S.y+.5*l.k,S.z),.09*Math.max(.5,l.k)),c.clink(),t({type:"event",kind:"rolloverDone",jarPct:0})}function Jm(M){let S=Nn.length;if(Nn=Nn.filter(V=>{V.t+=M;let re=Math.min(1,V.t/.45);return re<1?Jt(V.slot,V.x,V.y+re*.25*l.k,V.z,V.scale*(1-re*re),V.turn):qn(V.slot),re<1}),!At&&S&&!Nn.length&&Mn(),!At)return;let E=At;E.t+=M;let J=E.co.update(E.t);if(E.table>0){let V=1-us((E.t-.45)/.4);E.table=V,fd(V)}if(J.done&&E.landed===0&&md(E.first),J.arrived&&(E.arrived=!0),!E.arrived||E.landed===0)return;let ie=E.n-1;if(ie>0){E.rainAt<0&&(E.rainAt=E.t);let V=r?0:Math.min(.4,1.5/ie),re=v&&u.bar,pe=r?.01:re?.55:.3,Se=E.t-E.rainAt;for(let ve=E.landed-1;ve<ie;ve++){let Pe=(Se-ve*V)/pe;if(Pe<0)break;if(Pe>=1){md(E.first+1+ve);continue}let Be=Jn(E.first+1+ve);if(!Nn.some(ut=>ut.slot===Be.slot))if(re){let ut=vc(Be,l.k,{x:Be.side*.2*l.k,z:-1.15*l.k,scale:Be.scale,clear:l.R+st.r+.06*l.k},1-(1-Pe)**2);Jt(Be.slot,ut.x,Be.y,ut.z,ut.scale,Be.turn*Pe)}else Jt(Be.slot,Be.x,Be.y+(1-Pe*Pe)*1.3*l.k,Be.z,Be.scale,Be.turn)}if(!r&&!v){let ve=l.k,Pe=(l.dropY||l.topY)+1.6*ve,Be=l.fillBottom+.05,ut=l.kind==="heap"?.42:Math.max(.04,l.mouthR*.7);for(let Ke=0;Ke<sn;Ke++){let St=(Ke/sn+Se*1.3)%1,zt=Se-St/1.3>0;$n.at(Ke,(Ke*37%23/11-1)*ut,zt?Pe+(Be-Pe)*St*St:-99,(Ke*53%19/9-1)*ut)}$n.show(sn)}else if(!r){let ve=ie*V,Pe=Math.max(0,Se-as)/(ve-as),Be=Math.max(1,Math.min(ie,Math.floor(ve/.4)));v.pour(Se<ve),v.setExcite(.7),Ac.level(Se<ve&&Pe?us(Pe*Be%1)*.99+.01:0)}if(E.landed<E.n)return}Rc(),Pi.length?ca(L()):Zm()}function Rc(){At&&(At.co.cancel(),At=null,v&&v.pour(!1),$n.show(0),fd(0),fs=!1,Cc(),wt&&(Zt(),rr()))}function Zm(){let M=Math.max(0,F);F=-1,r?ha(M):ca(M)}function Cc(){for(let M=0;M<st.capacity+G;M++){if(Nn.some(E=>E.slot===M))continue;if(M>=Yn()){qn(M);continue}let S=Jn(M);Jt(M,S.x,S.y,S.z,S.scale,S.turn)}Mn()}function Pc(){if(!At&&P===0)return null;let M=Math.max(0,F);return w+=P,P=0,Pi.length=0,F=-1,Nn=[],Rc(),Cc(),N=M,M}function Km(M){$t=Math.max(0,Math.min(Ne.length,M));for(let S=Qt.length-1;S>=0;S--)Qt[S].i<$t&&(uo(Qt[S].i),Qt.splice(S,1));for(let S of Array.from(Hn))S<$t&&(Hn.delete(S),uo(S));for(let S of Xe)S.instanceMatrix.needsUpdate=!0;if($t>Ft){let S=$t-Ft,E=pn.clamp(2.2+(l.liters||2)*.55,4.4,9),J=pn.clamp(.4+S*.028,.7,E);ho=Math.max(.0015,J/S),Ci=ho}else if($t<Ft){let S=new Set(Sn.map(V=>V.i)),E=new Set(Qt.map(V=>V.i)),J=Math.min(.022,1.4/Math.max(1,Ft-$t)),ie=0;for(let V=Ft-1;V>=$t;V--)S.has(V)||E.has(V)||Hn.has(V)||(Qt.push({i:V,t:-ie}),ie+=J)}}let us=M=>M<=0?0:M>=1?1:M*M*(3-2*M),$m=.26;function Qm(M){M=pn.clamp(M,0,100),_=M;let S=Math.abs(M-x);if(v&&M<=x&&v.pour(!1),S<.01){b=null;return}let E=r?.3:pn.clamp(.6+S*.03,.7,3);b={from:x,to:M,t:0,dur:E},M>x&&(v&&(b.t=-v.landsIn),v&&(v.setExcite(Math.min(1,.45+S/60)),v.pour(!0)),c.pour(E))}function ca(M){N=M,l.fillMode==="liquid"?Qm(M):Km(dd(M))}function ha(M){if(l.fillMode!=="liquid"){s0(M);return}M=pn.clamp(M||0,0,100),N=M,b=null,x=M,_=M,v&&(v.setLevel(M),v.pour(!1)),fs=M>=100&&P>0,sr.clear();for(let S of Fc)M>=S&&sr.add(S)}let gd=()=>l.fillMode==="liquid"?x:qm(Ed()),vd=()=>l.kind==="heap"?.115:l.coinR+.01;function e0(M){let S=!1;if(Ft<$t){for(Ci+=M;Ci>=ho&&Ft<$t;)Ci-=ho,jm(Ft++);Tc(),S=!0}else Ci=0;for(let J=Sn.length-1;J>=0;J--){let ie=Sn[J],V=Ne[ie.i];if(ie.t+=M,S=!0,ie.t<ie.dur){let re=ie.t/ie.dur,pe=Math.max(V.pos.y,ie.from.y-.5*os.gravity*ie.t*ie.t),Se=us(Math.min(1,re/.85)),ve=ie.from.x+(V.pos.x-ie.from.x)*Se,Pe=ie.from.z+(V.pos.z-ie.from.z)*Se;if(!V.out){let Be=V.kind==="coin"?vd():.27,ut=Math.hypot(ve,Pe),Ke=Math.max(.02,l.rIn(pe)-.03-Be);if(ut>Ke){let St=Ke/ut;ve*=St,Pe*=St}}Ur.setFromAxisAngle(ie.axis,ie.w*ie.t).premultiply(ie.q0),Ur.slerp(V.quat,us((re-.5)/.45)),ir(V,ve,pe,Pe,Ur,V.s)}else{ie.sparked||(ie.sparked=!0,Ir(V.pos),c.clink());let re=ie.t-ie.dur;if(re<$m){let pe=V.pos.y+.04*Math.exp(-re*10)*Math.abs(Math.sin(re*24));ir(V,V.pos.x,pe,V.pos.z,V.quat,V.s)}else uo(ie.i),Sn.splice(J,1),ie.i>=$t&&Qt.push({i:ie.i,t:0})}}for(let J=Qt.length-1;J>=0;J--){let ie=Qt[J];if(ie.t+=M,ie.t<0)continue;S=!0;let V=Ne[ie.i],re=Math.min(1,ie.t/.38),pe=V.pos.y+re*re*(l.topY*.3+.35),Se=V.pos.x,ve=V.pos.z;if(!V.out){let Pe=(V.kind==="coin"?vd():.27)*(1-re),Be=Math.hypot(Se,ve),ut=Math.max(.02,l.rIn(Math.min(l.topY-.05,pe))-.02-Pe);if(Be>ut){let Ke=ut/Be;Se*=Ke,ve*=Ke}}ir(V,Se,pe,ve,V.quat,V.s*(1-re)),re>=1&&(Qt.splice(J,1),Hn.add(ie.i))}let E=!1;for(;Ft>0&&Hn.has(Ft-1);)Hn.delete(Ft-1),Ft--,E=!0;if(E&&(Tc(),S=!0),S){Ec(Ft-Sn.length-Qt.length);for(let J of Xe)J.instanceMatrix.needsUpdate=!0}return S}let po=0,ua=Math.PI/2-11*Math.PI/180,da=1,Nr=8,Ic=-10,fo=1,Li=new Map,pa=0,ds=O.domElement;ds.addEventListener("pointerdown",M=>{if(ds.setPointerCapture(M.pointerId),Li.set(M.pointerId,{x:M.clientX,y:M.clientY}),Li.size===2){let[S,E]=[...Li.values()];pa=Math.hypot(S.x-E.x,S.y-E.y)}c.unlock()}),ds.addEventListener("pointermove",M=>{let S=Li.get(M.pointerId);if(S&&(Ic=pi,Li.size===1&&(po-=(M.clientX-S.x)*.005,ua=pn.clamp(ua-(M.clientY-S.y)*.004,.92,1.47),_d()),S.x=M.clientX,S.y=M.clientY,Li.size===2)){let[E,J]=[...Li.values()],ie=Math.hypot(E.x-J.x,E.y-J.y);pa>0&&(da=pn.clamp(da*pa/ie,.5,1.5)),pa=ie}});let xd=M=>{Li.delete(M.pointerId),pa=0};ds.addEventListener("pointerup",xd),ds.addEventListener("pointercancel",xd),ds.addEventListener("wheel",M=>{M.preventDefault(),Ic=pi,da=pn.clamp(da*(1+M.deltaY*.0012),.5,1.5)},{passive:!1});function _d(){po=pn.clamp(po,-u.orbit,u.orbit),ua=Math.max(ua,1.12)}function t0(M){let S=M-Ic>3&&Li.size===0;fo+=((S&&!r?1:0)-fo)*.02;let E=r?1:us(Math.min(1,M/1.7)),J=po-.2*(1-E)+Math.sin(M*.3)*.055*fo,ie=ua+Math.sin(M*.21)*.012*fo,V=Nr*da*(1+.08*(1-E));Q.position.set(fe.x+V*Math.sin(ie)*Math.sin(J),fe.y+V*Math.cos(ie),fe.z+V*Math.sin(ie)*Math.cos(J)),Q.lookAt(fe),$i&&$i.position.copy(Q.position),ae.position.set(Math.sin(J+.55)*4,5.5,Math.cos(J+.55)*4),Oe.position.set(Math.sin(J+Math.PI-.5)*4,3.5,Math.cos(J+Math.PI-.5)*4)}function yd(M){return M!=="low"}let Lc=yd(le),Md=Um(O),ps=!0;function n0(){ps=!1;let M=[k,Ii,Ce,I,H,...de,Qe,Qe&&Qe.userData.cap,...v?v.late:[]].filter(E=>E&&!E.visible),S=[...Ce.children,...Xe,...Je.map(E=>E.mesh)].filter(E=>!E.count);for(let E of M)E.visible=!0;for(let E of S)E.count=1;bd();for(let E of M)E.visible=!1;for(let E of S)E.count=0}function bd(){if(ps&&n0(),!Lc){O.setRenderTarget(null),O.render($,Q);return}Md.render($,Q,u.bloom)}function rr(){let M=e.clientWidth,S=e.clientHeight;if(!M||!S)return;O.setSize(M,S),Q.aspect=M/S,Q.fov=M<S*.75?42:36,Q.updateProjectionMatrix();let E=S*O.getPixelRatio()*.5/Math.tan(Q.fov*Math.PI/360);if(bn.uniforms.uScale.value=E,so.uniforms.uScale.value=E,od.uniforms.uScale.value=E,v)for(let Gn of v.pointMaterials)Gn.uniforms.uScale.value=E;let J=m.top+6,ie=m.bottom+24,V=Math.max(.3,(S-J-ie)/S),re=3.3*l.k,pe=1.155*l.k,Se=re/V;Nr=Se/(2*Math.tan(Q.fov*Math.PI/360));let ve=(J+(S-J-ie)/2)/S;fe.y=pe+(ve-.5)*Se;let Pe=Math.max(.2,(M-(m.left||0)-(m.right||0))/S),Be=gm(Pe,Ue);Be!==Ue&&(Ue=Be,At?wt=!0:st&&Zt());let ut=st?st.halfWidth+.06*l.k:l.R*2.1+.4,Ke=Math.tan(Q.fov*Math.PI/360)*Pe*Nr;Ke<ut&&(Nr*=ut/Ke,fe.y=pe+(ve-.5)*Se*(ut/Ke));let St=m.right||0,zt=m.left||0,kt=(zt+(M-zt-St)/2)/M;Q.projectionMatrix.elements[8]=2*(.5-kt),he(),Md.resize()}addEventListener("resize",rr);function i0(){ke(),we=!0,rt&&be.nIn&&l.kind!=="heap"&&$e(),ps=!0}O.domElement.addEventListener("webglcontextrestored",i0);let pi=0,Dc=performance.now(),Uc=1/60,Nc=0,Sd=.5,fs=!1,Td=-1,Fc=[25,50,75,100,125,150,175],sr=new Set,r0=new nn;function Ed(){let M=0;for(let S of Qt)S.t>=0&&M++;return Math.max(0,Ft-Sn.length-M-Hn.size)}let wd=!1,Ad=()=>{let M=performance.now(),S=Math.min(.05,(M-Dc)/1e3);if(Dc=M,pi+=S,e0(S),Jm(S),Nt(S),Vm(S),Wm(S),v){if(b){b.t+=S;let re=Math.max(0,Math.min(1,b.t/b.dur));x=b.from+(b.to-b.from)*us(re),v.setLevel(x),re>=1?b=null:b.dur-b.t<.15&&v.pour(!1)}v.update(S,pi)}let E=Ed(),J=gd(),ie=Math.max(0,Math.min(1,(J/L()-.75)/.25));if(At||pd(.8*Math.min(1,(Td-pi)/2)),Nc+=S,Nc>Sd&&!r&&(Nc=0,Sd=(.25+s()*.6)*(1-.62*ie),E>8)){let re=s()<.6?Math.floor(E*(.8+s()*.2)):Math.floor(s()*E);s()<.6?Gm(Ne[re].pos):Ir(Ne[re].pos,.045+s()*.05)}if(!r)for(let re of be.poked){if(re>=Ft||Hn.has(re))continue;let pe=!1;for(let ve of Sn)if(ve.i===re){pe=!0;break}if(!pe){for(let ve of Qt)if(ve.i===re){pe=!0;break}}if(pe)continue;let Se=Ne[re];Ur.setFromEuler(r0.set(Math.sin(pi*1.1+re)*.05,0,Math.sin(pi*.8+re*2.1)*.06)),Ur.multiply(Se.quat),ir(Se,Se.pos.x,Se.pos.y,Se.pos.z,Ur,Se.s),Xe[Se.bucket].instanceMatrix.needsUpdate=!0}for(let re of Fc){if(re>=L()||At)break;J>=re&&J<L()-.1&&!sr.has(re)?(sr.add(re),r||co(45,.7),c.blip(),t({type:"event",kind:"milestone",jarPct:re/L()})):J<re-8&&sr.delete(re)}let V=l.fillMode==="liquid"?x>=99.9&&!b:Ne.length>0&&E===Ne.length;!At&&V&&Pi.length&&!fs?(fs=!0,r||co(ui,Math.max(.6,l.k)),c.chime(),t({type:"event",kind:"vesselFull",jarPct:1}),Ym()):!At&&J<L()*.95&&(fs=!1),_t&&_t.userData.tick&&!r&&_t.userData.tick(pi),t0(pi),bd(),wd||(wd=!0,i.drawn()),Uc+=(S-Uc)*.05};function s0(M){M=pn.clamp(M||0,0,200),N=M,Sn.length=0,Qt.length=0,Hn.clear(),Ci=0;for(let S=0;S<Ne.length;S++)uo(S);$t=dd(M),Ft=$t,Tc();for(let S of Xe)S.instanceMatrix.needsUpdate=!0;fs=$t===Ne.length&&Ne.length>0&&P>0,sr.clear();for(let S of Fc)M>=S&&sr.add(S)}function mo(){return At||P>0?Math.max(0,F):N}function go(M,S={}){let E=mc.find(re=>re.key===M);if(!E)return;let J=Pc(),V=(S.pct!==void 0?S.pct:J!==null?J:mo())/L();h=E,l=ju(E),Sn.length=0,Qt.length=0,Hn.clear(),Ft=0,$t=0,Ci=0,b=null,ge(),Y(),et(),rr(),Zt(),rr(),ha(V*L())}function a0(M){let S=Pc(),E=S!==null?S:mo();u=M,Sn.length=0,Qt.length=0,Hn.clear(),Ft=0,$t=0,Ci=0,ge(),Y(),et(),C(),Zt(),_d(),rr(),ha(E)}function Rd(M){Ar(M)&&rm(M,S=>{S!==u&&a0(S)},()=>t({type:"error",message:`scene '${M}' could not be loaded, trying again`,fatal:!1}))}function o0(){let M=0,S=0,E=0,J=0,ie=0;Xe.forEach((re,pe)=>{let Se=re.instanceMatrix.array;for(let ve=0;ve<re.count;ve++){if(Math.hypot(Se[ve*16],Se[ve*16+1],Se[ve*16+2])<.001)continue;if(pe===Me){E++;continue}M++;let Pe=Se[ve*16+13],Be=Math.hypot(Se[ve*16+12],Se[ve*16+14])/l.k;S=Math.max(S,Pe),Be<.2&&(J=Math.max(J,Pe)),Be>.45&&(ie=Math.max(ie,Pe))}}),Qe&&Qe.visible&&(S=Math.max(S,Qe.userData.top.value)),v&&(S=v.drawn.top);let V=re=>Math.max(0,(re-l.fillBottom)/(l.fillTop-l.fillBottom));return{coins:M,table:E,height:V(S),middle:V(J),edge:V(ie),beer:v?V(v.drawn.beer):0}}function l0(){let M=new qr,S=new R,E=new R,J=-9;return z.updateMatrixWorld(!0),Xe.forEach((ie,V)=>{if(V!==Me)for(let re=0;re<ie.count;re+=2){let[pe,Se,ve]=ie.instanceMatrix.array.subarray(re*16+12,re*16+15),Pe=Math.hypot(pe,ve);if(Pe<l.coinR)continue;M.set(S.set(0,Se,0),E.set(pe/Pe,0,ve/Pe));let Be=M.intersectObject(T[0])[0];Be&&(J=Math.max(J,(Pe+l.coinR-Be.distance)/l.coinR))}}),J}function c0(){let M=[],S=new qr,E=new R,J=new R(0,-1,0);return $.updateMatrixWorld(!0),_t.traverseVisible(ie=>{ie.isMesh&&![].concat(ie.material)[0].transparent&&M.push(ie)}),Ne.filter(ie=>ie.out).map(({pos:{x:ie,z:V}})=>{let re=0;for(let pe=0;pe<40;pe++){let Se=l.coinR*Math.sqrt((pe+.5)/40),ve=pe*2.39996;S.set(E.set(ie+Math.cos(ve)*Se,.1,V+Math.sin(ve)*Se),J);let Pe=S.intersectObjects(M,!1)[0];(!Pe||Math.abs(Pe.point.y+.02)>.03)&&re++}return{x:ie,z:V,r:l.coinR,k:l.k,off:re/40}})}function h0(){if(l.kind==="heap")return null;z.updateMatrixWorld(!0);let M=T[0].geometry,S=e.clientWidth,E=e.clientHeight,J={left:[],right:[]},ie=(pe,Se)=>{let ve=new R(pe,Se,0).project(Q);return[(ve.x*.5+.5)*S,(.5-ve.y*.5)*E]},V=M.attributes.position,re=[];for(let pe=0;pe<M.parameters.points.length;pe++)re.push([Math.hypot(V.getX(pe),V.getZ(pe)),V.getY(pe)]);for(let pe=1;pe<re.length&&re[pe-1][1]<l.topY*.985;pe++){let[Se,ve]=re[pe-1],[Pe,Be]=re[pe],ut=Math.hypot(Pe-Se,Be-ve)||1,Ke=(Be-ve)/ut,St=(Se-Pe)/ut;if(!(Ke<.5))for(let zt=0,kt=Math.max(1,Math.round(ut/l.topY*20));zt<kt;zt++){let Gn=(zt+.5)/kt,Fr=Se+(Pe-Se)*Gn,ar=ve+(Be-ve)*Gn;ar<l.topY*.05||l.clip&&ar>l.topY*.7||(J.left.push([...ie(-Fr,ar),-Ke,-St]),J.right.push([...ie(Fr,ar),Ke,-St]))}}if(l.handle){let pe=l.topY*.3,Se=l.R-pe*Math.cos(1.4)-.02;J.handle=[-1.1,-.8,-.4,0,.4,.8,1.1].map(ve=>[...ie(Se+Math.cos(ve)*(pe+.042),l.topY*.5+Math.sin(ve)*(pe+.042)),Math.cos(ve),-Math.sin(ve)]),J.right=J.right.filter(ve=>J.handle.every(Pe=>Math.abs(Pe[1]-ve[1])>14))}return J}function u0(){if(!l.rim||!H||!H.visible)return null;z.updateMatrixWorld(!0);let M=new R,S={x:0,y:99,z:0};for(let V=0;V<6.283;V+=.1)M.set(Math.cos(V)*l.rim[0],l.rim[1],Math.sin(V)*l.rim[0]).applyMatrix4(z.matrixWorld),M.y<S.y&&Object.assign(S,{x:M.x,y:M.y,z:M.z});H.geometry.computeBoundingBox();let E=H.position,J=H.geometry.boundingBox,ie=[];for(let V of Ce.visible?Ce.children:[])for(let re=0;re<V.count;re++){let[pe,Se,ve]=V.instanceMatrix.array.slice(re*16+12,re*16+15);Se>-9&&ie.push({x:pe,y:Se,z:ve,h:z.worldToLocal(new R(pe,Se,ve)).y/l.rim[1]})}return{coins:ie,low:S,bag:{x:E.x,z:E.z,top:E.y+J.max.y*H.scale.y,r:.45*H.scale.x},kinds:Ce.children.filter(V=>Ce.visible&&V.count).length}}function d0(){if(!rt)return null;let M=new Uint8Array(256*256*4),S=[0,0,0];O.readRenderTargetPixels(rt,0,0,256,256,M);for(let E=0;E<M.length;E+=4)for(let J=0;J<3;J++)S[J]+=M[E+J];return S.map(E=>+(E/65536).toFixed(1))}function p0(){let M=Je.length?Je[0].mesh.instanceMatrix.array:[];return[0,1].map(S=>Math.hypot(M[(st.capacity+S)*16]||0,M[(st.capacity+S)*16+2]||0)).map(S=>S>.001?S:0)}function f0(){let M=Je[Je.length-1],S=[];for(let E=0;M&&E<M.mesh.count;E++){let J=M.mesh.instanceMatrix.array.subarray(E*16,E*16+16);J[13]>-10&&S.push({x:J[12]/l.k,z:J[14]/l.k,r:st.r/st.scale*Math.hypot(J[0],J[1],J[2])/l.k})}return S}function m0(){let M=Je[Je.length-1];if(!M)return Yn();let S=0;for(let E=0;E<M.mesh.count;E++)M.mesh.instanceMatrix.array[E*16+13]>-10&&S++;return S}let vo=!1;function g0(M){c.tada(),r||co((+M.deltaPct||0)>=.1?70:30,.7);let S=W(M.jarPctAfter),E=Math.max(0,Math.floor(M.rollovers||0));E>0?(P+=E,F=S,Pi.length>=2?(Pi[Pi.length-1]+=E,t({type:"event",kind:"vesselFull",jarPct:1})):Pi.push(E),At||ca(L())):P>0||At?F=S:ca(S)}function v0(M,S){P=0,Pi.length=0,F=-1,Nn=[],Rc(),w=Math.max(0,Math.floor(M.bankedJars||0)),Cc();let E=W(M.jarPct);S?ha(E):ca(E)}function x0(M){if(M.insets&&(m={top:0,bottom:0,...M.insets},rr()),M.theme!==void 0){let S=Er.find(E=>E.key===M.theme);S&&Z(S)}if(M.sound!==void 0&&c.setCoins(!!M.sound),M.tipSound!==void 0&&c.setFanfare(!!M.tipSound),M.quality!==void 0&&(ps=!0,le=M.quality,Lc=yd(le),Cr(),O.getPixelRatio()!==j()&&(O.setPixelRatio(j()),rr())),M.notes!==void 0&&!!M.notes!==d&&(d=!!M.notes,go(h.key)),M.money!==void 0||M.currency!==void 0){M.money!==void 0&&(p=M.money),M.currency!==void 0&&(f=M.currency);let S=td(p,f);if(S!==ne.look){let E=ne;ne=id(S,os),Re(),go(h.key),E.dispose()}}if(M.drink!==void 0){let S=io(M.drink).key;if(S!==g&&(g=S,l.fillMode==="liquid")){let E=Pc();ge(),Zt(),E!==null?ha(E):b&&b.to>b.from&&(v.pour(!0,b.t>=0),v.setExcite(.6)),rr()}}M.vessel!==void 0&&M.vessel!==h.key&&go(M.vessel),M.scene!==void 0&&Rd(M.scene)}function _0(M){M=!!M,M!==vo&&(vo=M,vo?O.setAnimationLoop(null):(Dc=performance.now(),O.setAnimationLoop(Ad)))}function y0(){r||co(ui),c.chime(),Td=pi+2}let M0=W(i.state&&i.state.jarPct);return go(h.key,{pct:M0}),O.setAnimationLoop(Ad),i.ready(),Rd(n.scene),{applyTip:g0,syncState:v0,setConfig:x0,setPaused:_0,celebrate:y0,jarPct:()=>pn.clamp(mo()/L(),0,1),perf:()=>({fps:vo?0:Math.round(1/Uc),quality:Lc?"high":"low"}),debug:()=>({banked:w,pending:P,changing:!!At,level:gd()/L(),asked:mo()/L(),shelf:{cls:st.cls,capacity:st.capacity,shown:m0(),stale:wt,spare:p0()},changeTime:At?At.t:0,places:[z,k].map(M=>M.visible&&{x:M.position.x/l.k,y:M.position.y/l.k}),distance:Nr,shades:{spot:de.length?_t.userData.shade.material.opacity:1,glasses:de.map(M=>M.visible&&{x:M.position.x-_t.userData.shade.position.x*M.scale.x,a:M.material.opacity})},copies:f0(),radius:l.R/l.k,jet:v&&v.jetEnd!==null?(v.jetEnd-l.fillBottom)/(l.fillTop-l.fillBottom):null,get drawn(){return o0()},get picture(){return d0()},get outside(){return l0()},get around(){return c0()},get pour(){return u0()},get framed(){return ee()},get edge(){return h0()},get hidden(){return X()},atRest:!At&&!Nn.length&&Ft===$t&&!Sn.length&&!Qt.length&&!b,stray:[z.position.lengthSq()>1e-9&&"vessel moved",z.scale.x!==1&&"vessel scaled",!z.visible&&"vessel hidden",Math.abs(z.rotation.x)+Math.abs(z.rotation.y)+Math.abs(z.rotation.z)>1e-6&&"vessel tilted",k.visible&&"twin",I&&I.visible&&"lid",H&&H.visible&&"bag",Ce.visible&&"falling coins",v&&v.pouring&&"falling beer",Ii.visible&&"glow",de.some(M=>M.visible)&&"travelling shadow",de.length&&_t.userData.shade.material.opacity!==1&&"no shadow"].filter(Boolean),scene:u.key,sceneSize:U(),sharpness:O.getPixelRatio(),vessel:l.key,money:ne.look,pieces:Ne.length,notes:Ne.filter(M=>_e[M.bucket].kind==="bill").length,inside:be.nIn,gpu:{textures:O.info.memory.textures,geometries:O.info.memory.geometries,programs:O.info.programs.length}})}}var Fe={jarW:.54,wall:.022,bodyTop:.78,shoulderEnd:.88,neckTop:.965,coinR:.036,fillTop:.82,billRatio:.12,edgeRatio:.08,gravity:20,dprMax:2},rd={copper:{base:"#c07a45",dark:"#8a4f24",lite:"#e6a670",ink:"rgba(74,40,14,0.8)"},gold:{base:"#d9a94e",dark:"#997026",lite:"#f2d183",ink:"rgba(90,62,16,0.8)"},silver:{base:"#cdd2d7",dark:"#868f98",lite:"#f0f3f6",ink:"rgba(62,70,78,0.8)"}},Bx=[{numeral:"5",ring:"copper",center:null,scale:.82},{numeral:"50",ring:"gold",center:null,scale:.94},{numeral:"1",ring:"gold",center:"silver",scale:.92},{numeral:"2",ring:"silver",center:"gold",scale:1}],Ox=["copper","gold","silver"],Fm=[{n:"5",bg:"#bcc0c5",dk:"#565b61",band:"#dfe2e6"},{n:"10",bg:"#d89b94",dk:"#8a4a44",band:"#eecfcb"},{n:"20",bg:"#92aed6",dk:"#40608c",band:"#d3e0f0"},{n:"50",bg:"#e0a95e",dk:"#8f6222",band:"#f2ddb4"}];function Bm(i){let{host:e,emit:t}=i,n=i.config||{},r=!!i.reduced,s=Cn(20260703),a=Er.find(U=>U.key===n.theme)||Er[0];ea(a);let o=sc();o.setCoins(!!n.sound),o.setFanfare(!!n.tipSound);let c=n.notes===void 0?!0:!!n.notes,h={top:0,bottom:0,...n.insets||{}},l=Math.max(0,Math.floor(i.state&&i.state.bankedJars||0)),u=[],d=0,p=-1,f=-1,g=Fe.jarW/2-Fe.wall,m=g*.66,v=.055;function x(U){let Y=Fe.wall;if(U<Y+v){let D=(Y+v-U)/v;return g-v*(1-Math.sqrt(Math.max(0,1-D*D)))}if(U<=Fe.bodyTop)return g;if(U>=Fe.shoulderEnd)return m;let de=(U-Fe.bodyTop)/(Fe.shoulderEnd-Fe.bodyTop),y=de*de*(3-2*de);return g+(m-g)*y}function _(){let U=[],Y=Fe.coinR,de=c?Fe.billRatio:0,y=Cn(20260703+(c?0:5)),D=Fe.wall+Y*1.05,q=0;for(;D<Fe.fillTop;){let ne=x(D+Y*.4)-Y*1.05,_e=Y*1.58,Me=Math.max(1,Math.floor(ne*2/_e)+1),Re=q%2*Y*.8-Y*.4;for(let Ee=0;Ee<Me;Ee++){let be=(Ee%2===1?1:-1)*Math.ceil(Ee/2)*_e+Re+(y()-.5)*Y*.45;be=Math.max(-ne,Math.min(ne,be));let Ne=D+(y()-.5)*Y*.35,Xe=y(),it=Xe<de?"bill":Xe<de+Fe.edgeRatio?"edge":"coin";if(it==="bill"){let Ce=Math.max(0,ne-Y*1.5);be=Math.max(-Ce,Math.min(Ce,be))}let qe;if(it==="bill"){let Ce=y();qe=Ce<.35?0:Ce<.65?1:Ce<.85?2:3}else if(it==="edge"){let Ce=y();qe=Ce<.25?0:Ce<.7?1:2}else{let Ce=y();qe=Ce<.15?0:Ce<.45?1:Ce<.72?3:2}U.push({type:it,v:qe,x:be,y:Ne,rot:it==="coin"?y()*Math.PI*2:it==="edge"?(y()-.5)*.7:(y()-.5)*.55,s:.94+y()*.12})}D+=Y*1.28*(.95+y()*.1),q++}if(c)for(let ne=0;ne<4;ne++)U.push({type:"billup",x:(y()-.5)*m*1.1,y:Fe.neckTop-.065+y()*.04,rot:(y()-.5)*.35,v:Math.floor(y()*Fm.length),s:.95+y()*.1});let he=U.length,ee=Fe.jarW/2+.012,X=.46;for(let ne=0;ne<12;ne++){let _e=Fe.coinR*.62+ne*Fe.coinR*1.12,Me=ee+Fe.coinR*.7+(ne>0?Fe.coinR*.12:0),Re=ee+X-ne*Fe.coinR*1.5;if(Re-Me<Fe.coinR*1.2)break;let Ee=Fe.coinR*1.55,He=Math.max(1,Math.floor((Re-Me)/Ee));for(let be=0;be<He;be++)for(let Ne of[-1,1]){let Xe=_e+(y()-.5)*Fe.coinR*.3,it=Me+be*Ee+(y()-.5)*Fe.coinR*.4;if(c&&y()<.22&&Re-Me>Fe.coinR*2.2){it=Math.max(Me+Fe.coinR*1.6,Math.min(Re-Fe.coinR*.4,it));let qe=y();U.push({type:"bill",out:!0,x:Ne*it,y:Xe,v:qe<.35?0:qe<.65?1:qe<.85?2:3,rot:Ne*(.06+y()*.24),s:.94+y()*.12})}else{let qe=y();U.push({type:"coin",out:!0,x:Ne*it,y:Xe,v:qe<.15?0:qe<.45?1:qe<.72?3:2,rot:y()*Math.PI*2,s:.94+y()*.12})}}}return{items:U,nIn:he}}let b=_(),w=b.items;function P(U){U=Math.min(200,Math.max(0,U));let Y=b.nIn,de=w.length-Y;return U<=100||!de?Math.round(Y*Math.min(U,100)/100):Y+Math.round(de*(U-100)/100)}function F(U){let Y=b.nIn,de=w.length-Y;return U<=Y||!de?Y?U/Y*100:0:100+(U-Y)/de*100}let N=document.createElement("canvas");e.appendChild(N),N.addEventListener("pointerdown",()=>o.unlock());let L=N.getContext("2d"),W=document.createElement("canvas"),Z=document.createElement("canvas"),O=document.createElement("canvas"),le=document.createElement("canvas"),j=0,$=0,Q=1,fe=0,se=0,ye=0,ke=null,Le=null,De=null,ce=U=>se+U*fe,ue=U=>ye-U*fe,ae=U=>U*fe;function Oe(U,Y,de,y,D,q){U.beginPath(),U.moveTo(Y+q,de),U.arcTo(Y+y,de,Y+y,de+D,q),U.arcTo(Y+y,de+D,Y,de+D,q),U.arcTo(Y,de+D,Y,de,q),U.arcTo(Y,de,Y+y,de,q),U.closePath()}function Ze(U,Y,de){let y=document.createElement("canvas");y.width=Math.max(2,Math.ceil(U*Q)),y.height=Math.max(2,Math.ceil(Y*Q));let D=y.getContext("2d");return D.scale(Q,Q),de(D,U,Y),{c:y,w:U,h:Y}}function C(){let U=ae(Fe.coinR),Y=Bx.map(ee=>{let X=U*ee.scale;return Ze(X*2+4,X*2+4,(ne,_e,Me)=>{let Re=_e/2,Ee=Me/2,He=rd[ee.ring],be=ne.createRadialGradient(Re-X*.25,Ee-X*.3,X*.1,Re,Ee,X*1.02);be.addColorStop(0,He.lite),be.addColorStop(.38,He.base),be.addColorStop(.85,He.base),be.addColorStop(1,He.dark),ne.fillStyle=be,ne.beginPath(),ne.arc(Re,Ee,X,0,7),ne.fill(),ne.strokeStyle=He.dark,ne.globalAlpha=.55,ne.lineWidth=Math.max(1,X*.06),ne.beginPath(),ne.arc(Re,Ee,X*.95,0,7),ne.stroke(),ne.globalAlpha=1;let Ne=He.ink;if(ee.center){let qe=rd[ee.center];be=ne.createRadialGradient(Re-X*.14,Ee-X*.18,X*.05,Re,Ee,X*.6),be.addColorStop(0,qe.lite),be.addColorStop(.4,qe.base),be.addColorStop(.85,qe.base),be.addColorStop(1,qe.dark),ne.fillStyle=be,ne.beginPath(),ne.arc(Re,Ee,X*.56,0,7),ne.fill(),ne.strokeStyle=qe.dark,ne.globalAlpha=.5,ne.lineWidth=Math.max(1,X*.045),ne.beginPath(),ne.arc(Re,Ee,X*.56,0,7),ne.stroke(),ne.globalAlpha=1,Ne=qe.ink}ne.fillStyle=He.dark,ne.globalAlpha=.45;for(let qe=0;qe<12;qe++){let Ce=qe/12*Math.PI*2;ne.beginPath(),ne.arc(Re+Math.cos(Ce)*X*.77,Ee+Math.sin(Ce)*X*.77,X*.05,0,7),ne.fill()}ne.globalAlpha=1;let Xe=X*(ee.numeral.length>1?.62:.88);ne.font=`800 ${Xe}px Georgia, serif`,ne.textAlign="center",ne.textBaseline="middle",ne.fillStyle="rgba(255,255,255,0.4)",ne.fillText(ee.numeral,Re+X*.03,Ee+X*.085),ne.fillStyle=Ne,ne.fillText(ee.numeral,Re,Ee+X*.04);let it=ne.createLinearGradient(Re-X,Ee-X,Re+X*.6,Ee+X*.6);it.addColorStop(0,"rgba(255,255,255,0.2)"),it.addColorStop(.45,"rgba(255,255,255,0)"),ne.fillStyle=it,ne.beginPath(),ne.arc(Re,Ee,X*.98,0,7),ne.fill()})}),de=Ox.map(ee=>{let X=rd[ee];return Ze(U*2+4,U*.7+4,(ne,_e,Me)=>{let Re=U*1.9,Ee=U*.34,He=(_e-Re)/2,be=(Me-Ee)/2,Ne=ne.createLinearGradient(0,be,0,be+Ee);Ne.addColorStop(0,X.lite),Ne.addColorStop(.45,X.base),Ne.addColorStop(1,X.dark),ne.fillStyle=Ne,Oe(ne,He,be,Re,Ee,Ee*.35),ne.fill(),ne.strokeStyle="rgba(0,0,0,0.28)",ne.lineWidth=Math.max(1,Ee*.06),ne.strokeRect(He+Ee*.2,be+Ee*.18,Re-Ee*.4,Ee*.64)})}),y=U*4.6,D=U*2.4,q=Fm.map(ee=>Ze(y+4,D+4,X=>{X.fillStyle=ee.bg,Oe(X,2,2,y,D,U*.16),X.fill(),X.fillStyle=ee.band,X.fillRect(2+y*.6,2+D*.06,y*.22,D*.88),X.strokeStyle=ee.dk,X.globalAlpha=.55,X.lineWidth=Math.max(1,U*.05),Oe(X,2+y*.03,2+D*.06,y*.94,D*.88,U*.12),X.stroke(),X.globalAlpha=.5,X.lineWidth=Math.max(1,U*.07),X.beginPath(),X.moveTo(2+y*.16,2+D*.8),X.lineTo(2+y*.16,2+D*.46),X.arc(2+y*.27,2+D*.46,y*.11,Math.PI,0),X.lineTo(2+y*.38,2+D*.8),X.stroke(),X.globalAlpha=1,X.fillStyle=ee.dk,X.textAlign="center",X.textBaseline="middle",X.font=`900 ${Math.max(8,D*.4)}px Georgia, serif`,X.fillText(ee.n,2+y*.88,2+D*.7),X.font=`900 ${Math.max(6,D*.2)}px Georgia, serif`,X.fillText(ee.n,2+y*.1,2+D*.18),X.fillStyle="rgba(0,0,0,0.07)",X.beginPath(),X.moveTo(2+y*.48,2),X.lineTo(2+y*.55,2),X.lineTo(2+y*.5,2+D),X.lineTo(2+y*.44,2+D),X.closePath(),X.fill()})),he=Ze(U*3,U*3,(ee,X,ne)=>{let _e=ee.createRadialGradient(X/2,ne/2,U*.2,X/2,ne/2,U*1.45);_e.addColorStop(0,"rgba(26,17,10,0.5)"),_e.addColorStop(1,"rgba(26,17,10,0)"),ee.fillStyle=_e,ee.fillRect(0,0,X,ne)});return{coin:Y,edge:de,bill:q,halo:he}}function A(U){return U.type==="coin"?De.coin[U.v]:U.type==="edge"?De.edge[U.v]:De.bill[U.v]}function z(U,Y,de,y,D,q,he,ee){let X=A(Y);U.save(),U.globalAlpha=ee,U.translate(de,y),U.rotate(Y.type==="billup"?D+Math.PI/2:D),U.scale(q*Y.s,he*Y.s),U.drawImage(X.c,-X.w/2,-X.h/2,X.w,X.h),U.restore()}function k(U){let Y=new Path2D,de=ue(Fe.wall),y=ae(v),D=U?0:ue(Fe.neckTop);return Y.moveTo(ce(-m),D),Y.lineTo(ce(-m),ue(Fe.shoulderEnd)),Y.quadraticCurveTo(ce(-g*.98),ue((Fe.bodyTop+Fe.shoulderEnd)/2),ce(-g),ue(Fe.bodyTop)),Y.lineTo(ce(-g),de-y),Y.quadraticCurveTo(ce(-g),de,ce(-g)+y,de),Y.lineTo(ce(g)-y,de),Y.quadraticCurveTo(ce(g),de,ce(g),de-y),Y.lineTo(ce(g),ue(Fe.bodyTop)),Y.quadraticCurveTo(ce(g*.98),ue((Fe.bodyTop+Fe.shoulderEnd)/2),ce(m),ue(Fe.shoulderEnd)),Y.lineTo(ce(m),D),Y.closePath(),Y}function T(U){let Y=ae(Fe.wall),de=ye,y=ae(v+Fe.wall),D=ae(g)+Y,q=ae(m)+Y,he=ae(.012);U.beginPath(),U.moveTo(se-q-he,ue(1)),U.lineTo(se-q,ue(Fe.neckTop)),U.lineTo(se-q,ue(Fe.shoulderEnd)),U.quadraticCurveTo(se-D*.99,ue((Fe.bodyTop+Fe.shoulderEnd)/2),se-D,ue(Fe.bodyTop)),U.lineTo(se-D,de-y),U.quadraticCurveTo(se-D,de,se-D+y,de),U.lineTo(se+D-y,de),U.quadraticCurveTo(se+D,de,se+D,de-y),U.lineTo(se+D,ue(Fe.bodyTop)),U.quadraticCurveTo(se+D*.99,ue((Fe.bodyTop+Fe.shoulderEnd)/2),se+q,ue(Fe.shoulderEnd)),U.lineTo(se+q,ue(Fe.neckTop)),U.lineTo(se+q+he,ue(1))}function I(){let U=O.getContext("2d");U.setTransform(Q,0,0,Q,0,0),U.clearRect(0,0,j,$);let Y=U.createLinearGradient(0,0,0,ye);Y.addColorStop(0,`rgba(${a.beam},0.13)`),Y.addColorStop(.75,`rgba(${a.beam},0.05)`),Y.addColorStop(1,`rgba(${a.beam},0)`),U.fillStyle=Y,U.beginPath(),U.moveTo(se-ae(m)*1.6,0),U.lineTo(se+ae(m)*1.6,0),U.lineTo(se+ae(g)*1.8,ye+ae(.03)),U.lineTo(se-ae(g)*1.8,ye+ae(.03)),U.closePath(),U.fill(),U.save(),U.translate(se,ye+ae(.012)),U.scale(1,.18);let de=U.createRadialGradient(0,0,ae(.05),0,0,ae(.56));de.addColorStop(0,`rgba(${a.beam},0.22)`),de.addColorStop(1,`rgba(${a.beam},0)`),U.fillStyle=de,U.beginPath(),U.arc(0,0,ae(.56),0,7),U.fill(),U.restore(),U.save(),U.translate(se,ye+ae(.012)),U.scale(1,.16);let y=U.createRadialGradient(0,0,ae(.02),0,0,ae(.36));y.addColorStop(0,"rgba(0,0,0,0.45)"),y.addColorStop(1,"rgba(0,0,0,0)"),U.fillStyle=y,U.beginPath(),U.arc(0,0,ae(.36),0,7),U.fill(),U.restore(),U.save(),U.clip(Le);let D=U.createLinearGradient(0,ue(1),0,ye);D.addColorStop(0,"rgba(175,205,240,0.12)"),D.addColorStop(.7,"rgba(150,180,220,0.06)"),D.addColorStop(1,"rgba(120,150,200,0.10)"),U.fillStyle=D,U.fillRect(0,0,j,$);let q=U.createLinearGradient(0,ue(Fe.wall+.06),0,ue(Fe.wall));q.addColorStop(0,"rgba(10,15,40,0)"),q.addColorStop(1,"rgba(10,15,40,0.30)"),U.fillStyle=q,U.fillRect(0,ue(Fe.wall+.06),j,ae(.06)),U.restore()}function H(){let U=le.getContext("2d");U.setTransform(Q,0,0,Q,0,0),U.clearRect(0,0,j,$),T(U),U.strokeStyle="rgba(205,232,255,0.55)",U.lineWidth=Math.max(1.5,ae(.007)),U.stroke(),U.strokeStyle="rgba(255,255,255,0.10)",U.lineWidth=Math.max(1,ae(.004)),U.stroke(Le);let Y=U.createLinearGradient(0,ue(.7),0,ue(.08));Y.addColorStop(0,"rgba(255,255,255,0.16)"),Y.addColorStop(1,"rgba(255,255,255,0.02)"),U.fillStyle=Y,Oe(U,ce(-g*.72),ue(.7),ae(.055),ae(.62),ae(.027)),U.fill(),Y=U.createLinearGradient(0,ue(.62),0,ue(.16)),Y.addColorStop(0,"rgba(255,255,255,0.09)"),Y.addColorStop(1,"rgba(255,255,255,0.01)"),U.fillStyle=Y,Oe(U,ce(g*.66),ue(.62),ae(.028),ae(.46),ae(.014)),U.fill(),U.strokeStyle="rgba(255,255,255,0.14)",U.lineWidth=ae(.016),U.beginPath(),U.moveTo(ce(-g*.9),ue(Fe.bodyTop+.01)),U.quadraticCurveTo(ce(-g*.8),ue(Fe.shoulderEnd-.005),ce(-m*1.15),ue(Fe.shoulderEnd+.015)),U.stroke();let de=ae(Fe.wall);U.fillStyle="rgba(255,255,255,0.07)",U.strokeStyle="rgba(215,240,255,0.6)",U.lineWidth=Math.max(1,ae(.005)),Oe(U,se-ae(m)-de*1.5,ue(1),(ae(m)+de*1.5)*2,ae(.03),ae(.008)),U.fill(),U.stroke(),U.strokeStyle="rgba(215,240,255,0.35)",U.beginPath(),U.ellipse(se,ue(.995),ae(m)*.92,ae(.012),0,0,Math.PI,!1),U.stroke();let y=U.createRadialGradient(j/2,$*.42,Math.min(j,$)*.35,j/2,$*.5,Math.max(j,$)*.75);y.addColorStop(0,"rgba(4,6,20,0)"),y.addColorStop(1,"rgba(2,3,12,0.42)"),U.fillStyle=y,U.fillRect(0,0,j,$)}let B=new Set,oe=0,K=[],te=[],ge=[],Te=[],xe=0,Ie=.03;function ze(U){let Y=w[U],de=(Y.out?Z:W).getContext("2d");de.setTransform(Q,0,0,Q,0,0);let y=A(Y),D=ce(Y.x),q=ue(Y.y);de.drawImage(De.halo.c,D-y.w*.72,q-y.h*.72,y.w*1.44,y.h*1.44),z(de,Y,D,q,Y.rot,1,1,1)}function Ve(){if(De){for(let U of[W,Z]){let Y=U.getContext("2d");Y.setTransform(Q,0,0,Q,0,0),Y.clearRect(0,0,j,$)}[...B].sort((U,Y)=>U-Y).forEach(ze)}}function nt(U){oe=Math.max(0,Math.min(w.length,U)),K.length=0;let Y=[...B].filter(y=>y>=oe).sort((y,D)=>D-y);if(Y.length){for(let y=0;y<Y.length;y++)ge.push({i:Y[y],t:-y*.02}),B.delete(Y[y]);Ve()}let de=new Set(te.map(y=>y.i));for(let y=0;y<oe;y++)!B.has(y)&&!de.has(y)&&K.push(y);if(K.length){let y=Math.min(4.2,Math.max(.7,.4+K.length*.055));Ie=Math.max(.02,y/K.length),xe=Ie}Mn()}function rt(){let U=K.shift(),Y=w[U],de=!!Y.out,y=(de?1.04:1.1)+s()*.12,D=Math.max(.02,m-Fe.coinR*1.2);te.push({i:U,t:0,dur:Math.sqrt(2*Math.max(.15,y-Y.y)/Fe.gravity),fromX:de?Y.x+(s()-.5)*.05:(s()-.5)*2*D,fromY:y,spin:(s()-.5)*(de?7:9),rot0:s()*Math.PI*2})}function pt(){let U=ae(.06),Y=se-ae(Fe.jarW/2)-U,de=ue(1.03)-U,y=(ae(Fe.jarW/2)+U)*2,D=ye+ae(.02)-de,q=document.createElement("canvas");q.width=Math.max(2,Math.ceil(y*Q)),q.height=Math.max(2,Math.ceil(D*Q));let he=q.getContext("2d");return he.drawImage(W,Y*Q,de*Q,y*Q,D*Q,0,0,q.width,q.height),he.drawImage(le,Y*Q,de*Q,y*Q,D*Q,0,0,q.width,q.height),{c:q,w:y,h:D}}function we(){if(!De)return;let U=Math.min(4,l);if(u.length!==U&&(u.length=0,U>0)){let Y=W.getContext("2d");Y.setTransform(Q,0,0,Q,0,0),Y.clearRect(0,0,j,$);for(let y=0;y<b.nIn;y++)ze(y);let de=pt();for(let y=0;y<U;y++){let D=l-U+y;u.push({...de,k:D%4,t:1})}Ve()}}function je(){let U=pt();if(l++,u.length>=4&&u.shift(),u.push({...U,k:(l-1)%4,t:0}),oe=0,K.length=0,te.length=0,ge.length=0,B.clear(),Ve(),yn.clear(),xt=!1,ln=!1,o.blip(),t({type:"event",kind:"rolloverDone",jarPct:0}),d=Math.max(0,d-1),d>0)Zt(200);else if(p>=0){let Y=p;p=-1,nt(P(Y))}Mn()}function $e(U=90){if(r)return;let Y=a.confetti;for(let de=0;de<U;de++){let y=-Math.PI/2+(s()-.5)*1.6,D=ae(.55)*(.5+s());Te.push({x:ce((s()-.5)*m*1.6),y:ue(Fe.neckTop)+(s()-.5)*ae(.04),vx:Math.cos(y)*D,vy:Math.sin(y)*D,life:1.5+s()*.5,decay:.32,gravMul:.4,rot:s()*Math.PI,spin:(s()-.5)*10,size:ae(.009)+s()*ae(.011),color:Y[de%Y.length]})}Mn()}function Ot(U,Y,de=4){if(!r)for(let y=0;y<de&&Te.length<240;y++){let D=-Math.PI/2+(s()-.5)*2.2,q=ae(.25)*(.4+s()*.8);Te.push({x:U,y:Y,vx:Math.cos(D)*q,vy:Math.sin(D)*q,life:1,rot:s()*Math.PI,size:ae(.008)+s()*ae(.008)})}}let Ue=.24;function ft(U){let Y=!1;if(K.length){for(xe+=U;xe>=Ie&&K.length;)xe-=Ie,rt();Y=!0}for(let y=te.length-1;y>=0;y--){let D=te[y];if(D.t+=U,Y=!0,D.t>=D.dur+Ue)if(te.splice(y,1),D.i>=oe)ge.push({i:D.i,t:0});else{B.add(D.i),ze(D.i),o.clink();let q=w[D.i],he=Math.max(0,Math.min(1,(F(B.size)-75)/25));Ot(ce(q.x),ue(q.y),4+Math.round(he*4))}}for(let y=ge.length-1;y>=0;y--)ge[y].t+=U,Y=!0,ge[y].t>.45&&ge.splice(y,1);for(let y of u)y.t<.9&&(y.t+=U,Y=!0);let de=ae(2.2);for(let y=Te.length-1;y>=0;y--){let D=Te[y];if(D.life-=U*(D.decay!==void 0?D.decay:2.4),Y=!0,D.life<=0){Te.splice(y,1);continue}D.vy+=de*(D.gravMul!==void 0?D.gravMul:1)*U,D.x+=D.vx*U,D.y+=D.vy*U,D.rot+=U*(D.spin!==void 0?D.spin:6)}return Y}function Je(U){for(let Y of te){let de=w[Y.i];if(!!de.out!==U)continue;let y,D,q,he=1,ee=1;if(Y.t<Y.dur){let X=Math.min(1,Y.t/Y.dur),ne=X*X*(3-2*X);if(y=Y.fromX+(de.x-Y.fromX)*Math.min(1,ne/.9),D=Math.max(de.y,Y.fromY-.5*Fe.gravity*Y.t*Y.t),!U){let _e=de.type==="bill"||de.type==="billup"?.088:.038,Me=x(Math.min(.97,D))-_e-.004;Me>0&&(y=Math.max(-Me,Math.min(Me,y)))}q=Y.rot0+Y.spin*Y.t+(de.rot-Y.rot0-Y.spin*Y.dur)*(X>.6?(X-.6)/.4:0)}else{let X=Y.t-Y.dur;y=de.x,D=de.y+.028*Math.exp(-X*9)*Math.abs(Math.sin(X*22)),q=de.rot;let ne=.2*Math.exp(-X*13);he=1+ne,ee=1-ne}z(L,de,ce(y),ue(D),q,he,ee,1)}for(let Y of ge){let de=w[Y.i];if(!!de.out!==U)continue;if(Y.t<0){z(L,de,ce(de.x),ue(de.y),de.rot,1,1,1);continue}let y=Y.t/.45;z(L,de,ce(de.x),ue(de.y+y*y*.5),de.rot+y,1,1,1-y)}}function st(){if(De){L.setTransform(Q,0,0,Q,0,0),L.clearRect(0,0,j,$),L.drawImage(O,0,0,j,$);for(let U of u){let Y=r?1:Math.min(1,U.t/.9),de=Y*Y*(3-2*Y),y=[{dxr:.42,row:0},{dxr:.56,row:0},{dxr:.7,row:0},{dxr:.56,row:1}][U.k%4],D=.34,q=se+fe*y.dxr,he=ye-fe*(.38+y.row*D*.92),ee=se+(q-se)*de,X=ye+(he-ye)*de,ne=1+(D-1)*de,_e=U.w*ne,Me=U.h*ne;L.save(),L.globalAlpha=.94,L.fillStyle="rgba(0,0,0,0.32)",L.beginPath(),L.ellipse(ee,X,_e*.42,Me*.045,0,0,7),L.fill(),L.drawImage(U.c,ee-_e/2,X-Me,_e,Me),L.restore()}L.save(),L.clip(ke),L.drawImage(W,0,0,j,$),Je(!1),L.restore(),L.drawImage(Z,0,0,j,$),Je(!0);for(let U of Te){if(L.save(),L.globalAlpha=Math.max(0,Math.min(1,U.life)),L.translate(U.x,U.y),L.rotate(U.rot),U.color)L.fillStyle=U.color,L.fillRect(-U.size,-U.size*.6,U.size*2,U.size*1.2);else{L.fillStyle="#ffe9a8";let Y=U.size*(1.6-U.life*.6);L.fillRect(-Y,-Y/3,Y*2,Y/1.5),L.fillRect(-Y/3,-Y,Y/1.5,Y*2)}L.restore()}L.drawImage(le,0,0,j,$)}}let wt=0,G=0,bt=!1,Ut=1/60,xt=!1,ln=!1,In=[25,50,75,125,150,175],yn=new Set,Jt=!1;function qn(U){if(wt=0,bt)return;let Y=Math.min(.05,(U-G)/1e3)||.016;G=U,Ut+=(Y-Ut)*.05;let de=ft(Y);st();let y=F(B.size);for(let D of In)y>=D&&y<(D<100?99.9:199.9)&&!yn.has(D)?(yn.add(D),$e(28),o.blip(),t({type:"event",kind:"milestone",jarPct:D/200})):y<D-8&&yn.delete(D);B.size>=b.nIn&&b.nIn>0&&te.length===0&&!xt?(xt=!0,$e(),o.chime()):B.size<b.nIn*.95&&(xt=!1),B.size===w.length&&w.length>b.nIn&&te.length===0&&d>0&&!ln?(ln=!0,$e(),o.chime(),t({type:"event",kind:"vesselFull",jarPct:1}),f=U+(r?1e3:2300)):y<190&&(ln=!1,d===0&&(f=-1)),f>0&&U>=f&&(f=-1,je()),Jt||(Jt=!0,i.ready(),i.drawn()),wt=de||f>0?requestAnimationFrame(qn):0}function Mn(){!wt&&!bt&&(G=performance.now(),wt=requestAnimationFrame(qn))}function Yn(){if(j=e.clientWidth,$=e.clientHeight,!j||!$)return;Q=Math.min(devicePixelRatio||1,Fe.dprMax);for(let D of[N,W,Z,O,le])D.width=Math.ceil(j*Q),D.height=Math.ceil($*Q);N.style.width=j+"px",N.style.height=$+"px";let U=h.top+8,Y=h.bottom+26,de=Math.max(160,$-U-Y);fe=Math.min(de*.96,j*1.55),se=((h.left||0)+(j-(h.right||0)))/2,ye=$-Y-de*.02,ke=k(!0),Le=k(!1),De=C(),I(),H(),Ve();let y=u.length;u.length=0,(y||l>0)&&we(),st()}let Jn=0;addEventListener("resize",()=>{clearTimeout(Jn),Jn=setTimeout(Yn,120)});function Zt(U){U=Math.min(200,Math.max(0,Math.round(U||0))),oe=P(U),K.length=0,te.length=0,ge.length=0,B.clear();for(let Y=0;Y<oe;Y++)B.add(Y);Ve(),xt=oe>=b.nIn&&oe>0,ln=oe===w.length&&w.length>b.nIn,f=ln&&d>0?performance.now()+2500:-1,yn.clear();for(let Y of In)U>=Y&&yn.add(Y);st(),f>0&&Mn()}function Zn(){if(d>0){l+=d,d=0;let U=p>=0?p:0;return p=-1,f=-1,U}return null}function Rr(){return Math.round(F(oe))}function Ln(U){o.tada(),$e((+U.deltaPct||0)>=.1?44:18);let Y=Math.min(1,Math.max(0,+U.jarPctAfter||0))*200,de=Math.max(0,Math.floor(U.rollovers||0));de>0?(d+=de,p=Y,nt(w.length)):d>0?p=Y:nt(P(Y))}function Ki(U,Y){d=0,p=-1,f=-1,l=Math.max(0,Math.floor(U.bankedJars||0)),we();let de=Math.min(1,Math.max(0,+U.jarPct||0))*200;Y?Zt(de):nt(P(de))}function Ai(U){if(U.insets&&(h={top:0,bottom:0,...U.insets},Yn()),U.theme!==void 0){let Y=Er.find(de=>de.key===U.theme);Y&&(a=Y,ea(Y),fe>0&&(I(),H(),st()))}if(U.sound!==void 0&&o.setCoins(!!U.sound),U.tipSound!==void 0&&o.setFanfare(!!U.tipSound),U.notes!==void 0&&!!U.notes!==c){c=!!U.notes;let Y=Zn(),de=Y!==null?Y:Rr();b=_(),w=b.items,Zt(de),we()}}function _t(U){U=!!U,U!==bt&&(bt=U,bt?wt&&(cancelAnimationFrame(wt),wt=0):(Mn(),st()))}function $i(){$e(),o.chime(),Mn()}let Cr=Math.min(1,Math.max(0,i.state&&i.state.jarPct||0))*200;return Yn(),we(),Zt(Cr),Jt||(Jt=!0,i.drawn(),i.ready()),{applyTip:Ln,syncState:Ki,setConfig:Ai,setPaused:_t,celebrate:$i,jarPct:()=>Math.min(1,Math.max(0,F(oe)/200)),perf:()=>({fps:bt?0:wt?Math.round(1/Ut):60,quality:wt?"2d":"idle"})}}var Pn=Pd(),kx=3e3,_n=null,Om=!1,sa=[],zm=!1,km=!1;function sd(){_n&&_n.setPaused(zm||km)}var Hx=()=>.01+Math.random()*.035;function Gx(){if(!_n)return;let i=_n.jarPct(),e=Hx(),t=i+e,n=0;t>=1&&(n=1,t-=1),_n.applyTip({deltaPct:e,jarPctAfter:t,rollovers:n})}function Hm(i){switch(i.type){case"init":{if(Om)return;Om=!0;let e=i.config||{},t=i.state||{},n=!!e.reducedMotion||matchMedia&&matchMedia("(prefers-reduced-motion: reduce)").matches,r={host:document.getElementById("stage"),config:e,state:t,reduced:n,emit:Pn.emit,drawn:()=>requestAnimationFrame(()=>Pn.emit({type:"drawn"})),ready:()=>{Pn.markReady(),queueMicrotask(()=>{let c=sa;sa=[];for(let h of c)Hm(h)})}},s=c=>{_n=c(r),sd()};if(i.renderer==="2d"){s(Bm);break}let a=!0,o=()=>{if(a){a=!1;try{s(Nm),sm()}catch(c){Pn.emit({type:"error",message:`starting: ${c&&c.stack||c}`,fatal:!0})}}};if(ss(e.scene)||!Ar(e.scene)){o();break}Xu(e.scene).then(o),setTimeout(o,kx);break}case"tip":if(!Pn.isReady){sa.push(i);break}_n.applyTip(i);break;case"syncState":if(!Pn.isReady){sa.push(i);break}_n.syncState(i.state||{},!!i.instant);break;case"setConfig":if(!Pn.isReady){sa.push(i);break}_n.setConfig(i.config||{});break;case"setPaused":zm=!!i.paused,sd();break;case"celebrate":if(!Pn.isReady){sa.push(i);break}_n.celebrate(i);break;case"demoPulse":Pn.isReady&&Gx();break;default:break}}Pn.onMessage=Hm;Pn.debug=()=>_n&&_n.debug?_n.debug():null;document.addEventListener("visibilitychange",()=>{km=document.hidden,sd()});setInterval(()=>{_n&&Pn.isReady&&Pn.emit({type:"perf",..._n.perf()})},5e3);Pn.emit({type:"hello",protocol:2});})();
