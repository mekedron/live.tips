(()=>{var Cd=(()=>{for(var r=new Uint8Array(128),e=0;e<64;e++)r[e<26?e+65:e<52?e+71:e<62?e-4:e*4-205]=e;return t=>{for(var n=t.length,i=new Uint8Array((n-(t[n-1]=="=")-(t[n-2]=="="))*3/4|0),s=0,a=0;s<n;){var o=r[t.charCodeAt(s++)],l=r[t.charCodeAt(s++)],c=r[t.charCodeAt(s++)],h=r[t.charCodeAt(s++)];i[a++]=o<<2|l>>4,i[a++]=l<<4|c>>2,i[a++]=c<<6|h}return i}})();function Id(){let r=!1,e=n=>{let i=JSON.stringify({v:2,...n});window.LiveTips&&window.LiveTips.postMessage?window.LiveTips.postMessage(i):window.parent!==window?window.parent.postMessage({liveTipsStage:i},window.location.origin):console.log("[stage\u2192host]",i)},t={emit:e,onMessage:null,markReady(){r||(r=!0,e({type:"ready"}))},get isReady(){return r}};return window.__stage={dispatch(n){let i=null;try{i=typeof n=="string"?JSON.parse(n):n}catch(s){e({type:"error",message:"unparseable message: "+s,fatal:!1});return}if(!i||typeof i.type!="string"){e({type:"error",message:"message without type",fatal:!1});return}try{t.onMessage&&t.onMessage(i)}catch(s){e({type:"error",message:`handling '${i.type}': ${s&&s.stack||s}`,fatal:!1})}}},addEventListener("error",n=>{e({type:"error",message:String(n.message||n),fatal:!r})}),addEventListener("unhandledrejection",n=>{let i=n.reason;e({type:"error",message:"rejection: "+String(i&&i.message||i),fatal:!1})}),t}/**
 * @license
 * Copyright 2010-2025 Three.js Authors
 * SPDX-License-Identifier: MIT
 */var yp=0,yh=1,xp=2;var xh=1,Mp=2,Ui=3,Qn=0,en=1,Ot=2,Oi=0,Zr=1,ei=2,Mh=3,Sh=4,Sp=5,Ws=100,bp=101,Tp=102,Ep=103,wp=104,Ap=200,Rp=201,Cp=202,Ip=203,Pp=204,Lp=205,Dp=206,Np=207,Up=208,Op=209,Fp=210,Bp=211,kp=212,zp=213,Hp=214,Nl=0,Ul=1,Ol=2,no=3,Fl=4,Bl=5,kl=6,zl=7,Gp=0,Vp=1,Wp=2,ur=0,Xp=1,jp=2,qp=3,Hl=4,Yp=5,Kp=6,Zp=7,sh="attached",$p="detached",bh=300,Xs=301,$r=302,Gl=303,Vl=304,io=306,Fn=1e3,Ar=1001,Is=1002,Kn=1003,Wl=1004;var Jr=1005;var Bn=1006,js=1007;var Fi=1008;var Bi=1009,Th=1010,Eh=1011,qs=1012,Xl=1013,Qr=1014,oi=1015,Ys=1016,jl=1017,ql=1018,Ks=1020,wh=35902,Ah=35899,Jp=1021,Qp=1022,li=1023,ro=1026,so=1027,Yl=1028,Kl=1029,ef=1030,Rh=1031;var Ch=1033,Zl=33776,$l=33777,Jl=33778,Ql=33779,Ih=35840,Ph=35841,Lh=35842,Dh=35843,Nh=36196,Uh=37492,Oh=37496,Fh=37808,Bh=37809,kh=37810,zh=37811,Hh=37812,Gh=37813,Vh=37814,Wh=37815,Xh=37816,jh=37817,qh=37818,Yh=37819,Kh=37820,Zh=37821,$h=36492,Jh=36494,Qh=36495,eu=36283,tu=36284,nu=36285,iu=36286;var Vr=2300,Wr=2301,Zo=2302,ah=2400,oh=2401,lh=2402;var ru=0,ao=1,Zs=2;var tf=3201;var nf=0,rf=1,es="",Nt="srgb",dn="srgb-linear",Ta="linear",St="srgb";var Gr=7680;var sf=512,af=513,of=514,su=515,lf=516,cf=517,hf=518,uf=519,$o=35044,au=35048;var ou="300 es",rr=2e3,Ea=2001;var sr=class{addEventListener(e,t){this._listeners===void 0&&(this._listeners={});let n=this._listeners;n[e]===void 0&&(n[e]=[]),n[e].indexOf(t)===-1&&n[e].push(t)}hasEventListener(e,t){let n=this._listeners;return n!==void 0&&n[e]!==void 0&&n[e].indexOf(t)!==-1}removeEventListener(e,t){let n=this._listeners;if(n===void 0)return;let i=n[e];if(i!==void 0){let s=i.indexOf(t);s!==-1&&i.splice(s,1)}}dispatchEvent(e){let t=this._listeners;if(t===void 0)return;let n=t[e.type];if(n!==void 0){e.target=this;let i=n.slice(0);for(let s=0,a=i.length;s<a;s++)i[s].call(this,e);e.target=null}}},yn=["00","01","02","03","04","05","06","07","08","09","0a","0b","0c","0d","0e","0f","10","11","12","13","14","15","16","17","18","19","1a","1b","1c","1d","1e","1f","20","21","22","23","24","25","26","27","28","29","2a","2b","2c","2d","2e","2f","30","31","32","33","34","35","36","37","38","39","3a","3b","3c","3d","3e","3f","40","41","42","43","44","45","46","47","48","49","4a","4b","4c","4d","4e","4f","50","51","52","53","54","55","56","57","58","59","5a","5b","5c","5d","5e","5f","60","61","62","63","64","65","66","67","68","69","6a","6b","6c","6d","6e","6f","70","71","72","73","74","75","76","77","78","79","7a","7b","7c","7d","7e","7f","80","81","82","83","84","85","86","87","88","89","8a","8b","8c","8d","8e","8f","90","91","92","93","94","95","96","97","98","99","9a","9b","9c","9d","9e","9f","a0","a1","a2","a3","a4","a5","a6","a7","a8","a9","aa","ab","ac","ad","ae","af","b0","b1","b2","b3","b4","b5","b6","b7","b8","b9","ba","bb","bc","bd","be","bf","c0","c1","c2","c3","c4","c5","c6","c7","c8","c9","ca","cb","cc","cd","ce","cf","d0","d1","d2","d3","d4","d5","d6","d7","d8","d9","da","db","dc","dd","de","df","e0","e1","e2","e3","e4","e5","e6","e7","e8","e9","ea","eb","ec","ed","ee","ef","f0","f1","f2","f3","f4","f5","f6","f7","f8","f9","fa","fb","fc","fd","fe","ff"],Pd=1234567,Rs=Math.PI/180,Xr=180/Math.PI;function si(){let r=4294967295*Math.random()|0,e=4294967295*Math.random()|0,t=4294967295*Math.random()|0,n=4294967295*Math.random()|0;return(yn[255&r]+yn[r>>8&255]+yn[r>>16&255]+yn[r>>24&255]+"-"+yn[255&e]+yn[e>>8&255]+"-"+yn[e>>16&15|64]+yn[e>>24&255]+"-"+yn[63&t|128]+yn[t>>8&255]+"-"+yn[t>>16&255]+yn[t>>24&255]+yn[255&n]+yn[n>>8&255]+yn[n>>16&255]+yn[n>>24&255]).toLowerCase()}function at(r,e,t){return Math.max(e,Math.min(t,r))}function ch(r,e){return(r%e+e)%e}function Ma(r,e,t){return(1-t)*r+t*e}function gi(r,e){switch(e.constructor){case Float32Array:return r;case Uint32Array:return r/4294967295;case Uint16Array:return r/65535;case Uint8Array:return r/255;case Int32Array:return Math.max(r/2147483647,-1);case Int16Array:return Math.max(r/32767,-1);case Int8Array:return Math.max(r/127,-1);default:throw new Error("Invalid component type.")}}function Mt(r,e){switch(e.constructor){case Float32Array:return r;case Uint32Array:return Math.round(4294967295*r);case Uint16Array:return Math.round(65535*r);case Uint8Array:return Math.round(255*r);case Int32Array:return Math.round(2147483647*r);case Int16Array:return Math.round(32767*r);case Int8Array:return Math.round(127*r);default:throw new Error("Invalid component type.")}}var tn={DEG2RAD:Rs,RAD2DEG:Xr,generateUUID:si,clamp:at,euclideanModulo:ch,mapLinear:function(r,e,t,n,i){return n+(r-e)*(i-n)/(t-e)},inverseLerp:function(r,e,t){return r!==e?(t-r)/(e-r):0},lerp:Ma,damp:function(r,e,t,n){return Ma(r,e,1-Math.exp(-t*n))},pingpong:function(r,e=1){return e-Math.abs(ch(r,2*e)-e)},smoothstep:function(r,e,t){return r<=e?0:r>=t?1:(r=(r-e)/(t-e))*r*(3-2*r)},smootherstep:function(r,e,t){return r<=e?0:r>=t?1:(r=(r-e)/(t-e))*r*r*(r*(6*r-15)+10)},randInt:function(r,e){return r+Math.floor(Math.random()*(e-r+1))},randFloat:function(r,e){return r+Math.random()*(e-r)},randFloatSpread:function(r){return r*(.5-Math.random())},seededRandom:function(r){r!==void 0&&(Pd=r);let e=Pd+=1831565813;return e=Math.imul(e^e>>>15,1|e),e^=e+Math.imul(e^e>>>7,61|e),((e^e>>>14)>>>0)/4294967296},degToRad:function(r){return r*Rs},radToDeg:function(r){return r*Xr},isPowerOfTwo:function(r){return!(r&r-1)&&r!==0},ceilPowerOfTwo:function(r){return Math.pow(2,Math.ceil(Math.log(r)/Math.LN2))},floorPowerOfTwo:function(r){return Math.pow(2,Math.floor(Math.log(r)/Math.LN2))},setQuaternionFromProperEuler:function(r,e,t,n,i){let s=Math.cos,a=Math.sin,o=s(t/2),l=a(t/2),c=s((e+n)/2),h=a((e+n)/2),u=s((e-n)/2),d=a((e-n)/2),p=s((n-e)/2),f=a((n-e)/2);switch(i){case"XYX":r.set(o*h,l*u,l*d,o*c);break;case"YZY":r.set(l*d,o*h,l*u,o*c);break;case"ZXZ":r.set(l*u,l*d,o*h,o*c);break;case"XZX":r.set(o*h,l*f,l*p,o*c);break;case"YXY":r.set(l*p,o*h,l*f,o*c);break;case"ZYZ":r.set(l*f,l*p,o*h,o*c);break;default:console.warn("THREE.MathUtils: .setQuaternionFromProperEuler() encountered an unknown order: "+i)}},normalize:Mt,denormalize:gi},ue=class r{constructor(e=0,t=0){r.prototype.isVector2=!0,this.x=e,this.y=t}get width(){return this.x}set width(e){this.x=e}get height(){return this.y}set height(e){this.y=e}set(e,t){return this.x=e,this.y=t,this}setScalar(e){return this.x=e,this.y=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;default:throw new Error("index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;default:throw new Error("index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y)}copy(e){return this.x=e.x,this.y=e.y,this}add(e){return this.x+=e.x,this.y+=e.y,this}addScalar(e){return this.x+=e,this.y+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this}subScalar(e){return this.x-=e,this.y-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this}multiply(e){return this.x*=e.x,this.y*=e.y,this}multiplyScalar(e){return this.x*=e,this.y*=e,this}divide(e){return this.x/=e.x,this.y/=e.y,this}divideScalar(e){return this.multiplyScalar(1/e)}applyMatrix3(e){let t=this.x,n=this.y,i=e.elements;return this.x=i[0]*t+i[3]*n+i[6],this.y=i[1]*t+i[4]*n+i[7],this}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this}clamp(e,t){return this.x=at(this.x,e.x,t.x),this.y=at(this.y,e.y,t.y),this}clampScalar(e,t){return this.x=at(this.x,e,t),this.y=at(this.y,e,t),this}clampLength(e,t){let n=this.length();return this.divideScalar(n||1).multiplyScalar(at(n,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this}negate(){return this.x=-this.x,this.y=-this.y,this}dot(e){return this.x*e.x+this.y*e.y}cross(e){return this.x*e.y-this.y*e.x}lengthSq(){return this.x*this.x+this.y*this.y}length(){return Math.sqrt(this.x*this.x+this.y*this.y)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)}normalize(){return this.divideScalar(this.length()||1)}angle(){return Math.atan2(-this.y,-this.x)+Math.PI}angleTo(e){let t=Math.sqrt(this.lengthSq()*e.lengthSq());if(t===0)return Math.PI/2;let n=this.dot(e)/t;return Math.acos(at(n,-1,1))}distanceTo(e){return Math.sqrt(this.distanceToSquared(e))}distanceToSquared(e){let t=this.x-e.x,n=this.y-e.y;return t*t+n*n}manhattanDistanceTo(e){return Math.abs(this.x-e.x)+Math.abs(this.y-e.y)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this}lerpVectors(e,t,n){return this.x=e.x+(t.x-e.x)*n,this.y=e.y+(t.y-e.y)*n,this}equals(e){return e.x===this.x&&e.y===this.y}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this}rotateAround(e,t){let n=Math.cos(t),i=Math.sin(t),s=this.x-e.x,a=this.y-e.y;return this.x=s*n-a*i+e.x,this.y=s*i+a*n+e.y,this}random(){return this.x=Math.random(),this.y=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y}},kt=class{constructor(e=0,t=0,n=0,i=1){this.isQuaternion=!0,this._x=e,this._y=t,this._z=n,this._w=i}static slerpFlat(e,t,n,i,s,a,o){let l=n[i+0],c=n[i+1],h=n[i+2],u=n[i+3],d=s[a+0],p=s[a+1],f=s[a+2],g=s[a+3];if(o===0)return e[t+0]=l,e[t+1]=c,e[t+2]=h,void(e[t+3]=u);if(o===1)return e[t+0]=d,e[t+1]=p,e[t+2]=f,void(e[t+3]=g);if(u!==g||l!==d||c!==p||h!==f){let m=1-o,v=l*d+c*p+h*f+u*g,_=v>=0?1:-1,y=1-v*v;if(y>Number.EPSILON){let E=Math.sqrt(y),R=Math.atan2(E,v*_);m=Math.sin(m*R)/E,o=Math.sin(o*R)/E}let M=o*_;if(l=l*m+d*M,c=c*m+p*M,h=h*m+f*M,u=u*m+g*M,m===1-o){let E=1/Math.sqrt(l*l+c*c+h*h+u*u);l*=E,c*=E,h*=E,u*=E}}e[t]=l,e[t+1]=c,e[t+2]=h,e[t+3]=u}static multiplyQuaternionsFlat(e,t,n,i,s,a){let o=n[i],l=n[i+1],c=n[i+2],h=n[i+3],u=s[a],d=s[a+1],p=s[a+2],f=s[a+3];return e[t]=o*f+h*u+l*p-c*d,e[t+1]=l*f+h*d+c*u-o*p,e[t+2]=c*f+h*p+o*d-l*u,e[t+3]=h*f-o*u-l*d-c*p,e}get x(){return this._x}set x(e){this._x=e,this._onChangeCallback()}get y(){return this._y}set y(e){this._y=e,this._onChangeCallback()}get z(){return this._z}set z(e){this._z=e,this._onChangeCallback()}get w(){return this._w}set w(e){this._w=e,this._onChangeCallback()}set(e,t,n,i){return this._x=e,this._y=t,this._z=n,this._w=i,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._w)}copy(e){return this._x=e.x,this._y=e.y,this._z=e.z,this._w=e.w,this._onChangeCallback(),this}setFromEuler(e,t=!0){let n=e._x,i=e._y,s=e._z,a=e._order,o=Math.cos,l=Math.sin,c=o(n/2),h=o(i/2),u=o(s/2),d=l(n/2),p=l(i/2),f=l(s/2);switch(a){case"XYZ":this._x=d*h*u+c*p*f,this._y=c*p*u-d*h*f,this._z=c*h*f+d*p*u,this._w=c*h*u-d*p*f;break;case"YXZ":this._x=d*h*u+c*p*f,this._y=c*p*u-d*h*f,this._z=c*h*f-d*p*u,this._w=c*h*u+d*p*f;break;case"ZXY":this._x=d*h*u-c*p*f,this._y=c*p*u+d*h*f,this._z=c*h*f+d*p*u,this._w=c*h*u-d*p*f;break;case"ZYX":this._x=d*h*u-c*p*f,this._y=c*p*u+d*h*f,this._z=c*h*f-d*p*u,this._w=c*h*u+d*p*f;break;case"YZX":this._x=d*h*u+c*p*f,this._y=c*p*u+d*h*f,this._z=c*h*f-d*p*u,this._w=c*h*u-d*p*f;break;case"XZY":this._x=d*h*u-c*p*f,this._y=c*p*u-d*h*f,this._z=c*h*f+d*p*u,this._w=c*h*u+d*p*f;break;default:console.warn("THREE.Quaternion: .setFromEuler() encountered an unknown order: "+a)}return t===!0&&this._onChangeCallback(),this}setFromAxisAngle(e,t){let n=t/2,i=Math.sin(n);return this._x=e.x*i,this._y=e.y*i,this._z=e.z*i,this._w=Math.cos(n),this._onChangeCallback(),this}setFromRotationMatrix(e){let t=e.elements,n=t[0],i=t[4],s=t[8],a=t[1],o=t[5],l=t[9],c=t[2],h=t[6],u=t[10],d=n+o+u;if(d>0){let p=.5/Math.sqrt(d+1);this._w=.25/p,this._x=(h-l)*p,this._y=(s-c)*p,this._z=(a-i)*p}else if(n>o&&n>u){let p=2*Math.sqrt(1+n-o-u);this._w=(h-l)/p,this._x=.25*p,this._y=(i+a)/p,this._z=(s+c)/p}else if(o>u){let p=2*Math.sqrt(1+o-n-u);this._w=(s-c)/p,this._x=(i+a)/p,this._y=.25*p,this._z=(l+h)/p}else{let p=2*Math.sqrt(1+u-n-o);this._w=(a-i)/p,this._x=(s+c)/p,this._y=(l+h)/p,this._z=.25*p}return this._onChangeCallback(),this}setFromUnitVectors(e,t){let n=e.dot(t)+1;return n<1e-8?(n=0,Math.abs(e.x)>Math.abs(e.z)?(this._x=-e.y,this._y=e.x,this._z=0,this._w=n):(this._x=0,this._y=-e.z,this._z=e.y,this._w=n)):(this._x=e.y*t.z-e.z*t.y,this._y=e.z*t.x-e.x*t.z,this._z=e.x*t.y-e.y*t.x,this._w=n),this.normalize()}angleTo(e){return 2*Math.acos(Math.abs(at(this.dot(e),-1,1)))}rotateTowards(e,t){let n=this.angleTo(e);if(n===0)return this;let i=Math.min(1,t/n);return this.slerp(e,i),this}identity(){return this.set(0,0,0,1)}invert(){return this.conjugate()}conjugate(){return this._x*=-1,this._y*=-1,this._z*=-1,this._onChangeCallback(),this}dot(e){return this._x*e._x+this._y*e._y+this._z*e._z+this._w*e._w}lengthSq(){return this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w}length(){return Math.sqrt(this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w)}normalize(){let e=this.length();return e===0?(this._x=0,this._y=0,this._z=0,this._w=1):(e=1/e,this._x=this._x*e,this._y=this._y*e,this._z=this._z*e,this._w=this._w*e),this._onChangeCallback(),this}multiply(e){return this.multiplyQuaternions(this,e)}premultiply(e){return this.multiplyQuaternions(e,this)}multiplyQuaternions(e,t){let n=e._x,i=e._y,s=e._z,a=e._w,o=t._x,l=t._y,c=t._z,h=t._w;return this._x=n*h+a*o+i*c-s*l,this._y=i*h+a*l+s*o-n*c,this._z=s*h+a*c+n*l-i*o,this._w=a*h-n*o-i*l-s*c,this._onChangeCallback(),this}slerp(e,t){if(t===0)return this;if(t===1)return this.copy(e);let n=this._x,i=this._y,s=this._z,a=this._w,o=a*e._w+n*e._x+i*e._y+s*e._z;if(o<0?(this._w=-e._w,this._x=-e._x,this._y=-e._y,this._z=-e._z,o=-o):this.copy(e),o>=1)return this._w=a,this._x=n,this._y=i,this._z=s,this;let l=1-o*o;if(l<=Number.EPSILON){let p=1-t;return this._w=p*a+t*this._w,this._x=p*n+t*this._x,this._y=p*i+t*this._y,this._z=p*s+t*this._z,this.normalize(),this}let c=Math.sqrt(l),h=Math.atan2(c,o),u=Math.sin((1-t)*h)/c,d=Math.sin(t*h)/c;return this._w=a*u+this._w*d,this._x=n*u+this._x*d,this._y=i*u+this._y*d,this._z=s*u+this._z*d,this._onChangeCallback(),this}slerpQuaternions(e,t,n){return this.copy(e).slerp(t,n)}random(){let e=2*Math.PI*Math.random(),t=2*Math.PI*Math.random(),n=Math.random(),i=Math.sqrt(1-n),s=Math.sqrt(n);return this.set(i*Math.sin(e),i*Math.cos(e),s*Math.sin(t),s*Math.cos(t))}equals(e){return e._x===this._x&&e._y===this._y&&e._z===this._z&&e._w===this._w}fromArray(e,t=0){return this._x=e[t],this._y=e[t+1],this._z=e[t+2],this._w=e[t+3],this._onChangeCallback(),this}toArray(e=[],t=0){return e[t]=this._x,e[t+1]=this._y,e[t+2]=this._z,e[t+3]=this._w,e}fromBufferAttribute(e,t){return this._x=e.getX(t),this._y=e.getY(t),this._z=e.getZ(t),this._w=e.getW(t),this._onChangeCallback(),this}toJSON(){return this.toArray()}_onChange(e){return this._onChangeCallback=e,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._w}},b=class r{constructor(e=0,t=0,n=0){r.prototype.isVector3=!0,this.x=e,this.y=t,this.z=n}set(e,t,n){return n===void 0&&(n=this.z),this.x=e,this.y=t,this.z=n,this}setScalar(e){return this.x=e,this.y=e,this.z=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setZ(e){return this.z=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;case 2:this.z=t;break;default:throw new Error("index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;case 2:return this.z;default:throw new Error("index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y,this.z)}copy(e){return this.x=e.x,this.y=e.y,this.z=e.z,this}add(e){return this.x+=e.x,this.y+=e.y,this.z+=e.z,this}addScalar(e){return this.x+=e,this.y+=e,this.z+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this.z=e.z+t.z,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this.z+=e.z*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this.z-=e.z,this}subScalar(e){return this.x-=e,this.y-=e,this.z-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this.z=e.z-t.z,this}multiply(e){return this.x*=e.x,this.y*=e.y,this.z*=e.z,this}multiplyScalar(e){return this.x*=e,this.y*=e,this.z*=e,this}multiplyVectors(e,t){return this.x=e.x*t.x,this.y=e.y*t.y,this.z=e.z*t.z,this}applyEuler(e){return this.applyQuaternion(Ld.setFromEuler(e))}applyAxisAngle(e,t){return this.applyQuaternion(Ld.setFromAxisAngle(e,t))}applyMatrix3(e){let t=this.x,n=this.y,i=this.z,s=e.elements;return this.x=s[0]*t+s[3]*n+s[6]*i,this.y=s[1]*t+s[4]*n+s[7]*i,this.z=s[2]*t+s[5]*n+s[8]*i,this}applyNormalMatrix(e){return this.applyMatrix3(e).normalize()}applyMatrix4(e){let t=this.x,n=this.y,i=this.z,s=e.elements,a=1/(s[3]*t+s[7]*n+s[11]*i+s[15]);return this.x=(s[0]*t+s[4]*n+s[8]*i+s[12])*a,this.y=(s[1]*t+s[5]*n+s[9]*i+s[13])*a,this.z=(s[2]*t+s[6]*n+s[10]*i+s[14])*a,this}applyQuaternion(e){let t=this.x,n=this.y,i=this.z,s=e.x,a=e.y,o=e.z,l=e.w,c=2*(a*i-o*n),h=2*(o*t-s*i),u=2*(s*n-a*t);return this.x=t+l*c+a*u-o*h,this.y=n+l*h+o*c-s*u,this.z=i+l*u+s*h-a*c,this}project(e){return this.applyMatrix4(e.matrixWorldInverse).applyMatrix4(e.projectionMatrix)}unproject(e){return this.applyMatrix4(e.projectionMatrixInverse).applyMatrix4(e.matrixWorld)}transformDirection(e){let t=this.x,n=this.y,i=this.z,s=e.elements;return this.x=s[0]*t+s[4]*n+s[8]*i,this.y=s[1]*t+s[5]*n+s[9]*i,this.z=s[2]*t+s[6]*n+s[10]*i,this.normalize()}divide(e){return this.x/=e.x,this.y/=e.y,this.z/=e.z,this}divideScalar(e){return this.multiplyScalar(1/e)}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this.z=Math.min(this.z,e.z),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this.z=Math.max(this.z,e.z),this}clamp(e,t){return this.x=at(this.x,e.x,t.x),this.y=at(this.y,e.y,t.y),this.z=at(this.z,e.z,t.z),this}clampScalar(e,t){return this.x=at(this.x,e,t),this.y=at(this.y,e,t),this.z=at(this.z,e,t),this}clampLength(e,t){let n=this.length();return this.divideScalar(n||1).multiplyScalar(at(n,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this}dot(e){return this.x*e.x+this.y*e.y+this.z*e.z}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)}normalize(){return this.divideScalar(this.length()||1)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this.z+=(e.z-this.z)*t,this}lerpVectors(e,t,n){return this.x=e.x+(t.x-e.x)*n,this.y=e.y+(t.y-e.y)*n,this.z=e.z+(t.z-e.z)*n,this}cross(e){return this.crossVectors(this,e)}crossVectors(e,t){let n=e.x,i=e.y,s=e.z,a=t.x,o=t.y,l=t.z;return this.x=i*l-s*o,this.y=s*a-n*l,this.z=n*o-i*a,this}projectOnVector(e){let t=e.lengthSq();if(t===0)return this.set(0,0,0);let n=e.dot(this)/t;return this.copy(e).multiplyScalar(n)}projectOnPlane(e){return Ac.copy(this).projectOnVector(e),this.sub(Ac)}reflect(e){return this.sub(Ac.copy(e).multiplyScalar(2*this.dot(e)))}angleTo(e){let t=Math.sqrt(this.lengthSq()*e.lengthSq());if(t===0)return Math.PI/2;let n=this.dot(e)/t;return Math.acos(at(n,-1,1))}distanceTo(e){return Math.sqrt(this.distanceToSquared(e))}distanceToSquared(e){let t=this.x-e.x,n=this.y-e.y,i=this.z-e.z;return t*t+n*n+i*i}manhattanDistanceTo(e){return Math.abs(this.x-e.x)+Math.abs(this.y-e.y)+Math.abs(this.z-e.z)}setFromSpherical(e){return this.setFromSphericalCoords(e.radius,e.phi,e.theta)}setFromSphericalCoords(e,t,n){let i=Math.sin(t)*e;return this.x=i*Math.sin(n),this.y=Math.cos(t)*e,this.z=i*Math.cos(n),this}setFromCylindrical(e){return this.setFromCylindricalCoords(e.radius,e.theta,e.y)}setFromCylindricalCoords(e,t,n){return this.x=e*Math.sin(t),this.y=n,this.z=e*Math.cos(t),this}setFromMatrixPosition(e){let t=e.elements;return this.x=t[12],this.y=t[13],this.z=t[14],this}setFromMatrixScale(e){let t=this.setFromMatrixColumn(e,0).length(),n=this.setFromMatrixColumn(e,1).length(),i=this.setFromMatrixColumn(e,2).length();return this.x=t,this.y=n,this.z=i,this}setFromMatrixColumn(e,t){return this.fromArray(e.elements,4*t)}setFromMatrix3Column(e,t){return this.fromArray(e.elements,3*t)}setFromEuler(e){return this.x=e._x,this.y=e._y,this.z=e._z,this}setFromColor(e){return this.x=e.r,this.y=e.g,this.z=e.b,this}equals(e){return e.x===this.x&&e.y===this.y&&e.z===this.z}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this.z=e[t+2],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e[t+2]=this.z,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this.z=e.getZ(t),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this}randomDirection(){let e=Math.random()*Math.PI*2,t=2*Math.random()-1,n=Math.sqrt(1-t*t);return this.x=n*Math.cos(e),this.y=t,this.z=n*Math.sin(e),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z}},Ac=new b,Ld=new kt,it=class r{constructor(e,t,n,i,s,a,o,l,c){r.prototype.isMatrix3=!0,this.elements=[1,0,0,0,1,0,0,0,1],e!==void 0&&this.set(e,t,n,i,s,a,o,l,c)}set(e,t,n,i,s,a,o,l,c){let h=this.elements;return h[0]=e,h[1]=i,h[2]=o,h[3]=t,h[4]=s,h[5]=l,h[6]=n,h[7]=a,h[8]=c,this}identity(){return this.set(1,0,0,0,1,0,0,0,1),this}copy(e){let t=this.elements,n=e.elements;return t[0]=n[0],t[1]=n[1],t[2]=n[2],t[3]=n[3],t[4]=n[4],t[5]=n[5],t[6]=n[6],t[7]=n[7],t[8]=n[8],this}extractBasis(e,t,n){return e.setFromMatrix3Column(this,0),t.setFromMatrix3Column(this,1),n.setFromMatrix3Column(this,2),this}setFromMatrix4(e){let t=e.elements;return this.set(t[0],t[4],t[8],t[1],t[5],t[9],t[2],t[6],t[10]),this}multiply(e){return this.multiplyMatrices(this,e)}premultiply(e){return this.multiplyMatrices(e,this)}multiplyMatrices(e,t){let n=e.elements,i=t.elements,s=this.elements,a=n[0],o=n[3],l=n[6],c=n[1],h=n[4],u=n[7],d=n[2],p=n[5],f=n[8],g=i[0],m=i[3],v=i[6],_=i[1],y=i[4],M=i[7],E=i[2],R=i[5],O=i[8];return s[0]=a*g+o*_+l*E,s[3]=a*m+o*y+l*R,s[6]=a*v+o*M+l*O,s[1]=c*g+h*_+u*E,s[4]=c*m+h*y+u*R,s[7]=c*v+h*M+u*O,s[2]=d*g+p*_+f*E,s[5]=d*m+p*y+f*R,s[8]=d*v+p*M+f*O,this}multiplyScalar(e){let t=this.elements;return t[0]*=e,t[3]*=e,t[6]*=e,t[1]*=e,t[4]*=e,t[7]*=e,t[2]*=e,t[5]*=e,t[8]*=e,this}determinant(){let e=this.elements,t=e[0],n=e[1],i=e[2],s=e[3],a=e[4],o=e[5],l=e[6],c=e[7],h=e[8];return t*a*h-t*o*c-n*s*h+n*o*l+i*s*c-i*a*l}invert(){let e=this.elements,t=e[0],n=e[1],i=e[2],s=e[3],a=e[4],o=e[5],l=e[6],c=e[7],h=e[8],u=h*a-o*c,d=o*l-h*s,p=c*s-a*l,f=t*u+n*d+i*p;if(f===0)return this.set(0,0,0,0,0,0,0,0,0);let g=1/f;return e[0]=u*g,e[1]=(i*c-h*n)*g,e[2]=(o*n-i*a)*g,e[3]=d*g,e[4]=(h*t-i*l)*g,e[5]=(i*s-o*t)*g,e[6]=p*g,e[7]=(n*l-c*t)*g,e[8]=(a*t-n*s)*g,this}transpose(){let e,t=this.elements;return e=t[1],t[1]=t[3],t[3]=e,e=t[2],t[2]=t[6],t[6]=e,e=t[5],t[5]=t[7],t[7]=e,this}getNormalMatrix(e){return this.setFromMatrix4(e).invert().transpose()}transposeIntoArray(e){let t=this.elements;return e[0]=t[0],e[1]=t[3],e[2]=t[6],e[3]=t[1],e[4]=t[4],e[5]=t[7],e[6]=t[2],e[7]=t[5],e[8]=t[8],this}setUvTransform(e,t,n,i,s,a,o){let l=Math.cos(s),c=Math.sin(s);return this.set(n*l,n*c,-n*(l*a+c*o)+a+e,-i*c,i*l,-i*(-c*a+l*o)+o+t,0,0,1),this}scale(e,t){return this.premultiply(Rc.makeScale(e,t)),this}rotate(e){return this.premultiply(Rc.makeRotation(-e)),this}translate(e,t){return this.premultiply(Rc.makeTranslation(e,t)),this}makeTranslation(e,t){return e.isVector2?this.set(1,0,e.x,0,1,e.y,0,0,1):this.set(1,0,e,0,1,t,0,0,1),this}makeRotation(e){let t=Math.cos(e),n=Math.sin(e);return this.set(t,-n,0,n,t,0,0,0,1),this}makeScale(e,t){return this.set(e,0,0,0,t,0,0,0,1),this}equals(e){let t=this.elements,n=e.elements;for(let i=0;i<9;i++)if(t[i]!==n[i])return!1;return!0}fromArray(e,t=0){for(let n=0;n<9;n++)this.elements[n]=e[n+t];return this}toArray(e=[],t=0){let n=this.elements;return e[t]=n[0],e[t+1]=n[1],e[t+2]=n[2],e[t+3]=n[3],e[t+4]=n[4],e[t+5]=n[5],e[t+6]=n[6],e[t+7]=n[7],e[t+8]=n[8],e}clone(){return new this.constructor().fromArray(this.elements)}},Rc=new it;function lu(r){for(let e=r.length-1;e>=0;--e)if(r[e]>=65535)return!0;return!1}function Ps(r){return document.createElementNS("http://www.w3.org/1999/xhtml",r)}function df(){let r=Ps("canvas");return r.style.display="block",r}var Dd={};function Ls(r){r in Dd||(Dd[r]=!0,console.warn(r))}function pf(r,e,t){return new Promise(function(n,i){setTimeout(function s(){switch(r.clientWaitSync(e,r.SYNC_FLUSH_COMMANDS_BIT,0)){case r.WAIT_FAILED:i();break;case r.TIMEOUT_EXPIRED:setTimeout(s,t);break;default:n()}},t)})}var Nd=new it().set(.4123908,.3575843,.1804808,.212639,.7151687,.0721923,.0193308,.1191948,.9505322),Ud=new it().set(3.2409699,-1.5373832,-.4986108,-.9692436,1.8759675,.0415551,.0556301,-.203977,1.0569715);function Gm(){let r={enabled:!0,workingColorSpace:dn,spaces:{},convert:function(i,s,a){return this.enabled!==!1&&s!==a&&s&&a&&(this.spaces[s].transfer===St&&(i.r=ir(i.r),i.g=ir(i.g),i.b=ir(i.b)),this.spaces[s].primaries!==this.spaces[a].primaries&&(i.applyMatrix3(this.spaces[s].toXYZ),i.applyMatrix3(this.spaces[a].fromXYZ)),this.spaces[a].transfer===St&&(i.r=Cs(i.r),i.g=Cs(i.g),i.b=Cs(i.b))),i},workingToColorSpace:function(i,s){return this.convert(i,this.workingColorSpace,s)},colorSpaceToWorking:function(i,s){return this.convert(i,s,this.workingColorSpace)},getPrimaries:function(i){return this.spaces[i].primaries},getTransfer:function(i){return i===""?Ta:this.spaces[i].transfer},getToneMappingMode:function(i){return this.spaces[i].outputColorSpaceConfig.toneMappingMode||"standard"},getLuminanceCoefficients:function(i,s=this.workingColorSpace){return i.fromArray(this.spaces[s].luminanceCoefficients)},define:function(i){Object.assign(this.spaces,i)},_getMatrix:function(i,s,a){return i.copy(this.spaces[s].toXYZ).multiply(this.spaces[a].fromXYZ)},_getDrawingBufferColorSpace:function(i){return this.spaces[i].outputColorSpaceConfig.drawingBufferColorSpace},_getUnpackColorSpace:function(i=this.workingColorSpace){return this.spaces[i].workingColorSpaceConfig.unpackColorSpace},fromWorkingColorSpace:function(i,s){return Ls("THREE.ColorManagement: .fromWorkingColorSpace() has been renamed to .workingToColorSpace()."),r.workingToColorSpace(i,s)},toWorkingColorSpace:function(i,s){return Ls("THREE.ColorManagement: .toWorkingColorSpace() has been renamed to .colorSpaceToWorking()."),r.colorSpaceToWorking(i,s)}},e=[.64,.33,.3,.6,.15,.06],t=[.2126,.7152,.0722],n=[.3127,.329];return r.define({[dn]:{primaries:e,whitePoint:n,transfer:Ta,toXYZ:Nd,fromXYZ:Ud,luminanceCoefficients:t,workingColorSpaceConfig:{unpackColorSpace:Nt},outputColorSpaceConfig:{drawingBufferColorSpace:Nt}},[Nt]:{primaries:e,whitePoint:n,transfer:St,toXYZ:Nd,fromXYZ:Ud,luminanceCoefficients:t,outputColorSpaceConfig:{drawingBufferColorSpace:Nt}}}),r}var dt=Gm();function ir(r){return r<.04045?.0773993808*r:Math.pow(.9478672986*r+.0521327014,2.4)}function Cs(r){return r<.0031308?12.92*r:1.055*Math.pow(r,.41666)-.055}var ms,Jo=class{static getDataURL(e,t="image/png"){if(/^data:/i.test(e.src)||typeof HTMLCanvasElement=="undefined")return e.src;let n;if(e instanceof HTMLCanvasElement)n=e;else{ms===void 0&&(ms=Ps("canvas")),ms.width=e.width,ms.height=e.height;let i=ms.getContext("2d");e instanceof ImageData?i.putImageData(e,0,0):i.drawImage(e,0,0,e.width,e.height),n=ms}return n.toDataURL(t)}static sRGBToLinear(e){if(typeof HTMLImageElement!="undefined"&&e instanceof HTMLImageElement||typeof HTMLCanvasElement!="undefined"&&e instanceof HTMLCanvasElement||typeof ImageBitmap!="undefined"&&e instanceof ImageBitmap){let t=Ps("canvas");t.width=e.width,t.height=e.height;let n=t.getContext("2d");n.drawImage(e,0,0,e.width,e.height);let i=n.getImageData(0,0,e.width,e.height),s=i.data;for(let a=0;a<s.length;a++)s[a]=255*ir(s[a]/255);return n.putImageData(i,0,0),t}if(e.data){let t=e.data.slice(0);for(let n=0;n<t.length;n++)t instanceof Uint8Array||t instanceof Uint8ClampedArray?t[n]=Math.floor(255*ir(t[n]/255)):t[n]=ir(t[n]);return{data:t,width:e.width,height:e.height}}return console.warn("THREE.ImageUtils.sRGBToLinear(): Unsupported image type. No color space conversion applied."),e}},Vm=0,Ds=class{constructor(e=null){this.isSource=!0,Object.defineProperty(this,"id",{value:Vm++}),this.uuid=si(),this.data=e,this.dataReady=!0,this.version=0}getSize(e){let t=this.data;return typeof HTMLVideoElement!="undefined"&&t instanceof HTMLVideoElement?e.set(t.videoWidth,t.videoHeight,0):t instanceof VideoFrame?e.set(t.displayHeight,t.displayWidth,0):t!==null?e.set(t.width,t.height,t.depth||0):e.set(0,0,0),e}set needsUpdate(e){e===!0&&this.version++}toJSON(e){let t=e===void 0||typeof e=="string";if(!t&&e.images[this.uuid]!==void 0)return e.images[this.uuid];let n={uuid:this.uuid,url:""},i=this.data;if(i!==null){let s;if(Array.isArray(i)){s=[];for(let a=0,o=i.length;a<o;a++)i[a].isDataTexture?s.push(Cc(i[a].image)):s.push(Cc(i[a]))}else s=Cc(i);n.url=s}return t||(e.images[this.uuid]=n),n}};function Cc(r){return typeof HTMLImageElement!="undefined"&&r instanceof HTMLImageElement||typeof HTMLCanvasElement!="undefined"&&r instanceof HTMLCanvasElement||typeof ImageBitmap!="undefined"&&r instanceof ImageBitmap?Jo.getDataURL(r):r.data?{data:Array.from(r.data),width:r.width,height:r.height,type:r.data.constructor.name}:(console.warn("THREE.Texture: Unable to serialize Texture."),{})}var Wm=0,Ic=new b,Qt=class r extends sr{constructor(e=r.DEFAULT_IMAGE,t=r.DEFAULT_MAPPING,n=1001,i=1001,s=1006,a=1008,o=1023,l=1009,c=r.DEFAULT_ANISOTROPY,h=""){super(),this.isTexture=!0,Object.defineProperty(this,"id",{value:Wm++}),this.uuid=si(),this.name="",this.source=new Ds(e),this.mipmaps=[],this.mapping=t,this.channel=0,this.wrapS=n,this.wrapT=i,this.magFilter=s,this.minFilter=a,this.anisotropy=c,this.format=o,this.internalFormat=null,this.type=l,this.offset=new ue(0,0),this.repeat=new ue(1,1),this.center=new ue(0,0),this.rotation=0,this.matrixAutoUpdate=!0,this.matrix=new it,this.generateMipmaps=!0,this.premultiplyAlpha=!1,this.flipY=!0,this.unpackAlignment=4,this.colorSpace=h,this.userData={},this.updateRanges=[],this.version=0,this.onUpdate=null,this.renderTarget=null,this.isRenderTargetTexture=!1,this.isArrayTexture=!!(e&&e.depth&&e.depth>1),this.pmremVersion=0}get width(){return this.source.getSize(Ic).x}get height(){return this.source.getSize(Ic).y}get depth(){return this.source.getSize(Ic).z}get image(){return this.source.data}set image(e=null){this.source.data=e}updateMatrix(){this.matrix.setUvTransform(this.offset.x,this.offset.y,this.repeat.x,this.repeat.y,this.rotation,this.center.x,this.center.y)}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}clone(){return new this.constructor().copy(this)}copy(e){return this.name=e.name,this.source=e.source,this.mipmaps=e.mipmaps.slice(0),this.mapping=e.mapping,this.channel=e.channel,this.wrapS=e.wrapS,this.wrapT=e.wrapT,this.magFilter=e.magFilter,this.minFilter=e.minFilter,this.anisotropy=e.anisotropy,this.format=e.format,this.internalFormat=e.internalFormat,this.type=e.type,this.offset.copy(e.offset),this.repeat.copy(e.repeat),this.center.copy(e.center),this.rotation=e.rotation,this.matrixAutoUpdate=e.matrixAutoUpdate,this.matrix.copy(e.matrix),this.generateMipmaps=e.generateMipmaps,this.premultiplyAlpha=e.premultiplyAlpha,this.flipY=e.flipY,this.unpackAlignment=e.unpackAlignment,this.colorSpace=e.colorSpace,this.renderTarget=e.renderTarget,this.isRenderTargetTexture=e.isRenderTargetTexture,this.isArrayTexture=e.isArrayTexture,this.userData=JSON.parse(JSON.stringify(e.userData)),this.needsUpdate=!0,this}setValues(e){for(let t in e){let n=e[t];if(n===void 0){console.warn(`THREE.Texture.setValues(): parameter '${t}' has value of undefined.`);continue}let i=this[t];i!==void 0?i&&n&&i.isVector2&&n.isVector2||i&&n&&i.isVector3&&n.isVector3||i&&n&&i.isMatrix3&&n.isMatrix3?i.copy(n):this[t]=n:console.warn(`THREE.Texture.setValues(): property '${t}' does not exist.`)}}toJSON(e){let t=e===void 0||typeof e=="string";if(!t&&e.textures[this.uuid]!==void 0)return e.textures[this.uuid];let n={metadata:{version:4.7,type:"Texture",generator:"Texture.toJSON"},uuid:this.uuid,name:this.name,image:this.source.toJSON(e).uuid,mapping:this.mapping,channel:this.channel,repeat:[this.repeat.x,this.repeat.y],offset:[this.offset.x,this.offset.y],center:[this.center.x,this.center.y],rotation:this.rotation,wrap:[this.wrapS,this.wrapT],format:this.format,internalFormat:this.internalFormat,type:this.type,colorSpace:this.colorSpace,minFilter:this.minFilter,magFilter:this.magFilter,anisotropy:this.anisotropy,flipY:this.flipY,generateMipmaps:this.generateMipmaps,premultiplyAlpha:this.premultiplyAlpha,unpackAlignment:this.unpackAlignment};return Object.keys(this.userData).length>0&&(n.userData=this.userData),t||(e.textures[this.uuid]=n),n}dispose(){this.dispatchEvent({type:"dispose"})}transformUv(e){if(this.mapping!==bh)return e;if(e.applyMatrix3(this.matrix),e.x<0||e.x>1)switch(this.wrapS){case Fn:e.x=e.x-Math.floor(e.x);break;case Ar:e.x=e.x<0?0:1;break;case Is:Math.abs(Math.floor(e.x)%2)===1?e.x=Math.ceil(e.x)-e.x:e.x=e.x-Math.floor(e.x)}if(e.y<0||e.y>1)switch(this.wrapT){case Fn:e.y=e.y-Math.floor(e.y);break;case Ar:e.y=e.y<0?0:1;break;case Is:Math.abs(Math.floor(e.y)%2)===1?e.y=Math.ceil(e.y)-e.y:e.y=e.y-Math.floor(e.y)}return this.flipY&&(e.y=1-e.y),e}set needsUpdate(e){e===!0&&(this.version++,this.source.needsUpdate=!0)}set needsPMREMUpdate(e){e===!0&&this.pmremVersion++}};Qt.DEFAULT_IMAGE=null,Qt.DEFAULT_MAPPING=bh,Qt.DEFAULT_ANISOTROPY=1;var mt=class r{constructor(e=0,t=0,n=0,i=1){r.prototype.isVector4=!0,this.x=e,this.y=t,this.z=n,this.w=i}get width(){return this.z}set width(e){this.z=e}get height(){return this.w}set height(e){this.w=e}set(e,t,n,i){return this.x=e,this.y=t,this.z=n,this.w=i,this}setScalar(e){return this.x=e,this.y=e,this.z=e,this.w=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setZ(e){return this.z=e,this}setW(e){return this.w=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;case 2:this.z=t;break;case 3:this.w=t;break;default:throw new Error("index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;case 2:return this.z;case 3:return this.w;default:throw new Error("index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y,this.z,this.w)}copy(e){return this.x=e.x,this.y=e.y,this.z=e.z,this.w=e.w!==void 0?e.w:1,this}add(e){return this.x+=e.x,this.y+=e.y,this.z+=e.z,this.w+=e.w,this}addScalar(e){return this.x+=e,this.y+=e,this.z+=e,this.w+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this.z=e.z+t.z,this.w=e.w+t.w,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this.z+=e.z*t,this.w+=e.w*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this.z-=e.z,this.w-=e.w,this}subScalar(e){return this.x-=e,this.y-=e,this.z-=e,this.w-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this.z=e.z-t.z,this.w=e.w-t.w,this}multiply(e){return this.x*=e.x,this.y*=e.y,this.z*=e.z,this.w*=e.w,this}multiplyScalar(e){return this.x*=e,this.y*=e,this.z*=e,this.w*=e,this}applyMatrix4(e){let t=this.x,n=this.y,i=this.z,s=this.w,a=e.elements;return this.x=a[0]*t+a[4]*n+a[8]*i+a[12]*s,this.y=a[1]*t+a[5]*n+a[9]*i+a[13]*s,this.z=a[2]*t+a[6]*n+a[10]*i+a[14]*s,this.w=a[3]*t+a[7]*n+a[11]*i+a[15]*s,this}divide(e){return this.x/=e.x,this.y/=e.y,this.z/=e.z,this.w/=e.w,this}divideScalar(e){return this.multiplyScalar(1/e)}setAxisAngleFromQuaternion(e){this.w=2*Math.acos(e.w);let t=Math.sqrt(1-e.w*e.w);return t<1e-4?(this.x=1,this.y=0,this.z=0):(this.x=e.x/t,this.y=e.y/t,this.z=e.z/t),this}setAxisAngleFromRotationMatrix(e){let t,n,i,s,l=e.elements,c=l[0],h=l[4],u=l[8],d=l[1],p=l[5],f=l[9],g=l[2],m=l[6],v=l[10];if(Math.abs(h-d)<.01&&Math.abs(u-g)<.01&&Math.abs(f-m)<.01){if(Math.abs(h+d)<.1&&Math.abs(u+g)<.1&&Math.abs(f+m)<.1&&Math.abs(c+p+v-3)<.1)return this.set(1,0,0,0),this;t=Math.PI;let y=(c+1)/2,M=(p+1)/2,E=(v+1)/2,R=(h+d)/4,O=(u+g)/4,H=(f+m)/4;return y>M&&y>E?y<.01?(n=0,i=.707106781,s=.707106781):(n=Math.sqrt(y),i=R/n,s=O/n):M>E?M<.01?(n=.707106781,i=0,s=.707106781):(i=Math.sqrt(M),n=R/i,s=H/i):E<.01?(n=.707106781,i=.707106781,s=0):(s=Math.sqrt(E),n=O/s,i=H/s),this.set(n,i,s,t),this}let _=Math.sqrt((m-f)*(m-f)+(u-g)*(u-g)+(d-h)*(d-h));return Math.abs(_)<.001&&(_=1),this.x=(m-f)/_,this.y=(u-g)/_,this.z=(d-h)/_,this.w=Math.acos((c+p+v-1)/2),this}setFromMatrixPosition(e){let t=e.elements;return this.x=t[12],this.y=t[13],this.z=t[14],this.w=t[15],this}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this.z=Math.min(this.z,e.z),this.w=Math.min(this.w,e.w),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this.z=Math.max(this.z,e.z),this.w=Math.max(this.w,e.w),this}clamp(e,t){return this.x=at(this.x,e.x,t.x),this.y=at(this.y,e.y,t.y),this.z=at(this.z,e.z,t.z),this.w=at(this.w,e.w,t.w),this}clampScalar(e,t){return this.x=at(this.x,e,t),this.y=at(this.y,e,t),this.z=at(this.z,e,t),this.w=at(this.w,e,t),this}clampLength(e,t){let n=this.length();return this.divideScalar(n||1).multiplyScalar(at(n,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this.w=Math.floor(this.w),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this.w=Math.ceil(this.w),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this.w=Math.round(this.w),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this.w=Math.trunc(this.w),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this.w=-this.w,this}dot(e){return this.x*e.x+this.y*e.y+this.z*e.z+this.w*e.w}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)+Math.abs(this.w)}normalize(){return this.divideScalar(this.length()||1)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this.z+=(e.z-this.z)*t,this.w+=(e.w-this.w)*t,this}lerpVectors(e,t,n){return this.x=e.x+(t.x-e.x)*n,this.y=e.y+(t.y-e.y)*n,this.z=e.z+(t.z-e.z)*n,this.w=e.w+(t.w-e.w)*n,this}equals(e){return e.x===this.x&&e.y===this.y&&e.z===this.z&&e.w===this.w}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this.z=e[t+2],this.w=e[t+3],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e[t+2]=this.z,e[t+3]=this.w,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this.z=e.getZ(t),this.w=e.getW(t),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this.w=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z,yield this.w}},Qo=class extends sr{constructor(e=1,t=1,n={}){super(),n=Object.assign({generateMipmaps:!1,internalFormat:null,minFilter:Bn,depthBuffer:!0,stencilBuffer:!1,resolveDepthBuffer:!0,resolveStencilBuffer:!0,depthTexture:null,samples:0,count:1,depth:1,multiview:!1},n),this.isRenderTarget=!0,this.width=e,this.height=t,this.depth=n.depth,this.scissor=new mt(0,0,e,t),this.scissorTest=!1,this.viewport=new mt(0,0,e,t);let i={width:e,height:t,depth:n.depth},s=new Qt(i);this.textures=[];let a=n.count;for(let o=0;o<a;o++)this.textures[o]=s.clone(),this.textures[o].isRenderTargetTexture=!0,this.textures[o].renderTarget=this;this._setTextureOptions(n),this.depthBuffer=n.depthBuffer,this.stencilBuffer=n.stencilBuffer,this.resolveDepthBuffer=n.resolveDepthBuffer,this.resolveStencilBuffer=n.resolveStencilBuffer,this._depthTexture=null,this.depthTexture=n.depthTexture,this.samples=n.samples,this.multiview=n.multiview}_setTextureOptions(e={}){let t={minFilter:Bn,generateMipmaps:!1,flipY:!1,internalFormat:null};e.mapping!==void 0&&(t.mapping=e.mapping),e.wrapS!==void 0&&(t.wrapS=e.wrapS),e.wrapT!==void 0&&(t.wrapT=e.wrapT),e.wrapR!==void 0&&(t.wrapR=e.wrapR),e.magFilter!==void 0&&(t.magFilter=e.magFilter),e.minFilter!==void 0&&(t.minFilter=e.minFilter),e.format!==void 0&&(t.format=e.format),e.type!==void 0&&(t.type=e.type),e.anisotropy!==void 0&&(t.anisotropy=e.anisotropy),e.colorSpace!==void 0&&(t.colorSpace=e.colorSpace),e.flipY!==void 0&&(t.flipY=e.flipY),e.generateMipmaps!==void 0&&(t.generateMipmaps=e.generateMipmaps),e.internalFormat!==void 0&&(t.internalFormat=e.internalFormat);for(let n=0;n<this.textures.length;n++)this.textures[n].setValues(t)}get texture(){return this.textures[0]}set texture(e){this.textures[0]=e}set depthTexture(e){this._depthTexture!==null&&(this._depthTexture.renderTarget=null),e!==null&&(e.renderTarget=this),this._depthTexture=e}get depthTexture(){return this._depthTexture}setSize(e,t,n=1){if(this.width!==e||this.height!==t||this.depth!==n){this.width=e,this.height=t,this.depth=n;for(let i=0,s=this.textures.length;i<s;i++)this.textures[i].image.width=e,this.textures[i].image.height=t,this.textures[i].image.depth=n,this.textures[i].isArrayTexture=this.textures[i].image.depth>1;this.dispose()}this.viewport.set(0,0,e,t),this.scissor.set(0,0,e,t)}clone(){return new this.constructor().copy(this)}copy(e){this.width=e.width,this.height=e.height,this.depth=e.depth,this.scissor.copy(e.scissor),this.scissorTest=e.scissorTest,this.viewport.copy(e.viewport),this.textures.length=0;for(let t=0,n=e.textures.length;t<n;t++){this.textures[t]=e.textures[t].clone(),this.textures[t].isRenderTargetTexture=!0,this.textures[t].renderTarget=this;let i=Object.assign({},e.textures[t].image);this.textures[t].source=new Ds(i)}return this.depthBuffer=e.depthBuffer,this.stencilBuffer=e.stencilBuffer,this.resolveDepthBuffer=e.resolveDepthBuffer,this.resolveStencilBuffer=e.resolveStencilBuffer,e.depthTexture!==null&&(this.depthTexture=e.depthTexture.clone()),this.samples=e.samples,this}dispose(){this.dispatchEvent({type:"dispose"})}},kn=class extends Qo{constructor(e=1,t=1,n={}){super(e,t,n),this.isWebGLRenderTarget=!0}},wa=class extends Qt{constructor(e=null,t=1,n=1,i=1){super(null),this.isDataArrayTexture=!0,this.image={data:e,width:t,height:n,depth:i},this.magFilter=Kn,this.minFilter=Kn,this.wrapR=Ar,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1,this.layerUpdates=new Set}addLayerUpdate(e){this.layerUpdates.add(e)}clearLayerUpdates(){this.layerUpdates.clear()}};var el=class extends Qt{constructor(e=null,t=1,n=1,i=1){super(null),this.isData3DTexture=!0,this.image={data:e,width:t,height:n,depth:i},this.magFilter=Kn,this.minFilter=Kn,this.wrapR=Ar,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}};var Pn=class{constructor(e=new b(1/0,1/0,1/0),t=new b(-1/0,-1/0,-1/0)){this.isBox3=!0,this.min=e,this.max=t}set(e,t){return this.min.copy(e),this.max.copy(t),this}setFromArray(e){this.makeEmpty();for(let t=0,n=e.length;t<n;t+=3)this.expandByPoint(pi.fromArray(e,t));return this}setFromBufferAttribute(e){this.makeEmpty();for(let t=0,n=e.count;t<n;t++)this.expandByPoint(pi.fromBufferAttribute(e,t));return this}setFromPoints(e){this.makeEmpty();for(let t=0,n=e.length;t<n;t++)this.expandByPoint(e[t]);return this}setFromCenterAndSize(e,t){let n=pi.copy(t).multiplyScalar(.5);return this.min.copy(e).sub(n),this.max.copy(e).add(n),this}setFromObject(e,t=!1){return this.makeEmpty(),this.expandByObject(e,t)}clone(){return new this.constructor().copy(this)}copy(e){return this.min.copy(e.min),this.max.copy(e.max),this}makeEmpty(){return this.min.x=this.min.y=this.min.z=1/0,this.max.x=this.max.y=this.max.z=-1/0,this}isEmpty(){return this.max.x<this.min.x||this.max.y<this.min.y||this.max.z<this.min.z}getCenter(e){return this.isEmpty()?e.set(0,0,0):e.addVectors(this.min,this.max).multiplyScalar(.5)}getSize(e){return this.isEmpty()?e.set(0,0,0):e.subVectors(this.max,this.min)}expandByPoint(e){return this.min.min(e),this.max.max(e),this}expandByVector(e){return this.min.sub(e),this.max.add(e),this}expandByScalar(e){return this.min.addScalar(-e),this.max.addScalar(e),this}expandByObject(e,t=!1){e.updateWorldMatrix(!1,!1);let n=e.geometry;if(n!==void 0){let s=n.getAttribute("position");if(t===!0&&s!==void 0&&e.isInstancedMesh!==!0)for(let a=0,o=s.count;a<o;a++)e.isMesh===!0?e.getVertexPosition(a,pi):pi.fromBufferAttribute(s,a),pi.applyMatrix4(e.matrixWorld),this.expandByPoint(pi);else e.boundingBox!==void 0?(e.boundingBox===null&&e.computeBoundingBox(),xo.copy(e.boundingBox)):(n.boundingBox===null&&n.computeBoundingBox(),xo.copy(n.boundingBox)),xo.applyMatrix4(e.matrixWorld),this.union(xo)}let i=e.children;for(let s=0,a=i.length;s<a;s++)this.expandByObject(i[s],t);return this}containsPoint(e){return e.x>=this.min.x&&e.x<=this.max.x&&e.y>=this.min.y&&e.y<=this.max.y&&e.z>=this.min.z&&e.z<=this.max.z}containsBox(e){return this.min.x<=e.min.x&&e.max.x<=this.max.x&&this.min.y<=e.min.y&&e.max.y<=this.max.y&&this.min.z<=e.min.z&&e.max.z<=this.max.z}getParameter(e,t){return t.set((e.x-this.min.x)/(this.max.x-this.min.x),(e.y-this.min.y)/(this.max.y-this.min.y),(e.z-this.min.z)/(this.max.z-this.min.z))}intersectsBox(e){return e.max.x>=this.min.x&&e.min.x<=this.max.x&&e.max.y>=this.min.y&&e.min.y<=this.max.y&&e.max.z>=this.min.z&&e.min.z<=this.max.z}intersectsSphere(e){return this.clampPoint(e.center,pi),pi.distanceToSquared(e.center)<=e.radius*e.radius}intersectsPlane(e){let t,n;return e.normal.x>0?(t=e.normal.x*this.min.x,n=e.normal.x*this.max.x):(t=e.normal.x*this.max.x,n=e.normal.x*this.min.x),e.normal.y>0?(t+=e.normal.y*this.min.y,n+=e.normal.y*this.max.y):(t+=e.normal.y*this.max.y,n+=e.normal.y*this.min.y),e.normal.z>0?(t+=e.normal.z*this.min.z,n+=e.normal.z*this.max.z):(t+=e.normal.z*this.max.z,n+=e.normal.z*this.min.z),t<=-e.constant&&n>=-e.constant}intersectsTriangle(e){if(this.isEmpty())return!1;this.getCenter(da),Mo.subVectors(this.max,da),gs.subVectors(e.a,da),vs.subVectors(e.b,da),_s.subVectors(e.c,da),Mr.subVectors(vs,gs),Sr.subVectors(_s,vs),Br.subVectors(gs,_s);let t=[0,-Mr.z,Mr.y,0,-Sr.z,Sr.y,0,-Br.z,Br.y,Mr.z,0,-Mr.x,Sr.z,0,-Sr.x,Br.z,0,-Br.x,-Mr.y,Mr.x,0,-Sr.y,Sr.x,0,-Br.y,Br.x,0];return!!Pc(t,gs,vs,_s,Mo)&&(t=[1,0,0,0,1,0,0,0,1],!!Pc(t,gs,vs,_s,Mo)&&(So.crossVectors(Mr,Sr),t=[So.x,So.y,So.z],Pc(t,gs,vs,_s,Mo)))}clampPoint(e,t){return t.copy(e).clamp(this.min,this.max)}distanceToPoint(e){return this.clampPoint(e,pi).distanceTo(e)}getBoundingSphere(e){return this.isEmpty()?e.makeEmpty():(this.getCenter(e.center),e.radius=.5*this.getSize(pi).length()),e}intersect(e){return this.min.max(e.min),this.max.min(e.max),this.isEmpty()&&this.makeEmpty(),this}union(e){return this.min.min(e.min),this.max.max(e.max),this}applyMatrix4(e){return this.isEmpty()||(Yi[0].set(this.min.x,this.min.y,this.min.z).applyMatrix4(e),Yi[1].set(this.min.x,this.min.y,this.max.z).applyMatrix4(e),Yi[2].set(this.min.x,this.max.y,this.min.z).applyMatrix4(e),Yi[3].set(this.min.x,this.max.y,this.max.z).applyMatrix4(e),Yi[4].set(this.max.x,this.min.y,this.min.z).applyMatrix4(e),Yi[5].set(this.max.x,this.min.y,this.max.z).applyMatrix4(e),Yi[6].set(this.max.x,this.max.y,this.min.z).applyMatrix4(e),Yi[7].set(this.max.x,this.max.y,this.max.z).applyMatrix4(e),this.setFromPoints(Yi)),this}translate(e){return this.min.add(e),this.max.add(e),this}equals(e){return e.min.equals(this.min)&&e.max.equals(this.max)}toJSON(){return{min:this.min.toArray(),max:this.max.toArray()}}fromJSON(e){return this.min.fromArray(e.min),this.max.fromArray(e.max),this}},Yi=[new b,new b,new b,new b,new b,new b,new b,new b],pi=new b,xo=new Pn,gs=new b,vs=new b,_s=new b,Mr=new b,Sr=new b,Br=new b,da=new b,Mo=new b,So=new b,kr=new b;function Pc(r,e,t,n,i){for(let s=0,a=r.length-3;s<=a;s+=3){kr.fromArray(r,s);let o=i.x*Math.abs(kr.x)+i.y*Math.abs(kr.y)+i.z*Math.abs(kr.z),l=e.dot(kr),c=t.dot(kr),h=n.dot(kr);if(Math.max(-Math.max(l,c,h),Math.min(l,c,h))>o)return!1}return!0}var Xm=new Pn,pa=new b,Lc=new b,Ln=class{constructor(e=new b,t=-1){this.isSphere=!0,this.center=e,this.radius=t}set(e,t){return this.center.copy(e),this.radius=t,this}setFromPoints(e,t){let n=this.center;t!==void 0?n.copy(t):Xm.setFromPoints(e).getCenter(n);let i=0;for(let s=0,a=e.length;s<a;s++)i=Math.max(i,n.distanceToSquared(e[s]));return this.radius=Math.sqrt(i),this}copy(e){return this.center.copy(e.center),this.radius=e.radius,this}isEmpty(){return this.radius<0}makeEmpty(){return this.center.set(0,0,0),this.radius=-1,this}containsPoint(e){return e.distanceToSquared(this.center)<=this.radius*this.radius}distanceToPoint(e){return e.distanceTo(this.center)-this.radius}intersectsSphere(e){let t=this.radius+e.radius;return e.center.distanceToSquared(this.center)<=t*t}intersectsBox(e){return e.intersectsSphere(this)}intersectsPlane(e){return Math.abs(e.distanceToPoint(this.center))<=this.radius}clampPoint(e,t){let n=this.center.distanceToSquared(e);return t.copy(e),n>this.radius*this.radius&&(t.sub(this.center).normalize(),t.multiplyScalar(this.radius).add(this.center)),t}getBoundingBox(e){return this.isEmpty()?(e.makeEmpty(),e):(e.set(this.center,this.center),e.expandByScalar(this.radius),e)}applyMatrix4(e){return this.center.applyMatrix4(e),this.radius=this.radius*e.getMaxScaleOnAxis(),this}translate(e){return this.center.add(e),this}expandByPoint(e){if(this.isEmpty())return this.center.copy(e),this.radius=0,this;pa.subVectors(e,this.center);let t=pa.lengthSq();if(t>this.radius*this.radius){let n=Math.sqrt(t),i=.5*(n-this.radius);this.center.addScaledVector(pa,i/n),this.radius+=i}return this}union(e){return e.isEmpty()?this:this.isEmpty()?(this.copy(e),this):(this.center.equals(e.center)===!0?this.radius=Math.max(this.radius,e.radius):(Lc.subVectors(e.center,this.center).setLength(e.radius),this.expandByPoint(pa.copy(e.center).add(Lc)),this.expandByPoint(pa.copy(e.center).sub(Lc))),this)}equals(e){return e.center.equals(this.center)&&e.radius===this.radius}clone(){return new this.constructor().copy(this)}toJSON(){return{radius:this.radius,center:this.center.toArray()}}fromJSON(e){return this.radius=e.radius,this.center.fromArray(e.center),this}},Ki=new b,Dc=new b,bo=new b,br=new b,Nc=new b,To=new b,Uc=new b,jr=class{constructor(e=new b,t=new b(0,0,-1)){this.origin=e,this.direction=t}set(e,t){return this.origin.copy(e),this.direction.copy(t),this}copy(e){return this.origin.copy(e.origin),this.direction.copy(e.direction),this}at(e,t){return t.copy(this.origin).addScaledVector(this.direction,e)}lookAt(e){return this.direction.copy(e).sub(this.origin).normalize(),this}recast(e){return this.origin.copy(this.at(e,Ki)),this}closestPointToPoint(e,t){t.subVectors(e,this.origin);let n=t.dot(this.direction);return n<0?t.copy(this.origin):t.copy(this.origin).addScaledVector(this.direction,n)}distanceToPoint(e){return Math.sqrt(this.distanceSqToPoint(e))}distanceSqToPoint(e){let t=Ki.subVectors(e,this.origin).dot(this.direction);return t<0?this.origin.distanceToSquared(e):(Ki.copy(this.origin).addScaledVector(this.direction,t),Ki.distanceToSquared(e))}distanceSqToSegment(e,t,n,i){Dc.copy(e).add(t).multiplyScalar(.5),bo.copy(t).sub(e).normalize(),br.copy(this.origin).sub(Dc);let s=.5*e.distanceTo(t),a=-this.direction.dot(bo),o=br.dot(this.direction),l=-br.dot(bo),c=br.lengthSq(),h=Math.abs(1-a*a),u,d,p,f;if(h>0)if(u=a*l-o,d=a*o-l,f=s*h,u>=0)if(d>=-f)if(d<=f){let g=1/h;u*=g,d*=g,p=u*(u+a*d+2*o)+d*(a*u+d+2*l)+c}else d=s,u=Math.max(0,-(a*d+o)),p=-u*u+d*(d+2*l)+c;else d=-s,u=Math.max(0,-(a*d+o)),p=-u*u+d*(d+2*l)+c;else d<=-f?(u=Math.max(0,-(-a*s+o)),d=u>0?-s:Math.min(Math.max(-s,-l),s),p=-u*u+d*(d+2*l)+c):d<=f?(u=0,d=Math.min(Math.max(-s,-l),s),p=d*(d+2*l)+c):(u=Math.max(0,-(a*s+o)),d=u>0?s:Math.min(Math.max(-s,-l),s),p=-u*u+d*(d+2*l)+c);else d=a>0?-s:s,u=Math.max(0,-(a*d+o)),p=-u*u+d*(d+2*l)+c;return n&&n.copy(this.origin).addScaledVector(this.direction,u),i&&i.copy(Dc).addScaledVector(bo,d),p}intersectSphere(e,t){Ki.subVectors(e.center,this.origin);let n=Ki.dot(this.direction),i=Ki.dot(Ki)-n*n,s=e.radius*e.radius;if(i>s)return null;let a=Math.sqrt(s-i),o=n-a,l=n+a;return l<0?null:o<0?this.at(l,t):this.at(o,t)}intersectsSphere(e){return!(e.radius<0)&&this.distanceSqToPoint(e.center)<=e.radius*e.radius}distanceToPlane(e){let t=e.normal.dot(this.direction);if(t===0)return e.distanceToPoint(this.origin)===0?0:null;let n=-(this.origin.dot(e.normal)+e.constant)/t;return n>=0?n:null}intersectPlane(e,t){let n=this.distanceToPlane(e);return n===null?null:this.at(n,t)}intersectsPlane(e){let t=e.distanceToPoint(this.origin);return t===0?!0:e.normal.dot(this.direction)*t<0}intersectBox(e,t){let n,i,s,a,o,l,c=1/this.direction.x,h=1/this.direction.y,u=1/this.direction.z,d=this.origin;return c>=0?(n=(e.min.x-d.x)*c,i=(e.max.x-d.x)*c):(n=(e.max.x-d.x)*c,i=(e.min.x-d.x)*c),h>=0?(s=(e.min.y-d.y)*h,a=(e.max.y-d.y)*h):(s=(e.max.y-d.y)*h,a=(e.min.y-d.y)*h),n>a||s>i?null:((s>n||isNaN(n))&&(n=s),(a<i||isNaN(i))&&(i=a),u>=0?(o=(e.min.z-d.z)*u,l=(e.max.z-d.z)*u):(o=(e.max.z-d.z)*u,l=(e.min.z-d.z)*u),n>l||o>i?null:((o>n||n!=n)&&(n=o),(l<i||i!=i)&&(i=l),i<0?null:this.at(n>=0?n:i,t)))}intersectsBox(e){return this.intersectBox(e,Ki)!==null}intersectTriangle(e,t,n,i,s){Nc.subVectors(t,e),To.subVectors(n,e),Uc.crossVectors(Nc,To);let a,o=this.direction.dot(Uc);if(o>0){if(i)return null;a=1}else{if(!(o<0))return null;a=-1,o=-o}br.subVectors(this.origin,e);let l=a*this.direction.dot(To.crossVectors(br,To));if(l<0)return null;let c=a*this.direction.dot(Nc.cross(br));if(c<0||l+c>o)return null;let h=-a*br.dot(Uc);return h<0?null:this.at(h/o,s)}applyMatrix4(e){return this.origin.applyMatrix4(e),this.direction.transformDirection(e),this}equals(e){return e.origin.equals(this.origin)&&e.direction.equals(this.direction)}clone(){return new this.constructor().copy(this)}},Ne=class r{constructor(e,t,n,i,s,a,o,l,c,h,u,d,p,f,g,m){r.prototype.isMatrix4=!0,this.elements=[1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1],e!==void 0&&this.set(e,t,n,i,s,a,o,l,c,h,u,d,p,f,g,m)}set(e,t,n,i,s,a,o,l,c,h,u,d,p,f,g,m){let v=this.elements;return v[0]=e,v[4]=t,v[8]=n,v[12]=i,v[1]=s,v[5]=a,v[9]=o,v[13]=l,v[2]=c,v[6]=h,v[10]=u,v[14]=d,v[3]=p,v[7]=f,v[11]=g,v[15]=m,this}identity(){return this.set(1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1),this}clone(){return new r().fromArray(this.elements)}copy(e){let t=this.elements,n=e.elements;return t[0]=n[0],t[1]=n[1],t[2]=n[2],t[3]=n[3],t[4]=n[4],t[5]=n[5],t[6]=n[6],t[7]=n[7],t[8]=n[8],t[9]=n[9],t[10]=n[10],t[11]=n[11],t[12]=n[12],t[13]=n[13],t[14]=n[14],t[15]=n[15],this}copyPosition(e){let t=this.elements,n=e.elements;return t[12]=n[12],t[13]=n[13],t[14]=n[14],this}setFromMatrix3(e){let t=e.elements;return this.set(t[0],t[3],t[6],0,t[1],t[4],t[7],0,t[2],t[5],t[8],0,0,0,0,1),this}extractBasis(e,t,n){return e.setFromMatrixColumn(this,0),t.setFromMatrixColumn(this,1),n.setFromMatrixColumn(this,2),this}makeBasis(e,t,n){return this.set(e.x,t.x,n.x,0,e.y,t.y,n.y,0,e.z,t.z,n.z,0,0,0,0,1),this}extractRotation(e){let t=this.elements,n=e.elements,i=1/ys.setFromMatrixColumn(e,0).length(),s=1/ys.setFromMatrixColumn(e,1).length(),a=1/ys.setFromMatrixColumn(e,2).length();return t[0]=n[0]*i,t[1]=n[1]*i,t[2]=n[2]*i,t[3]=0,t[4]=n[4]*s,t[5]=n[5]*s,t[6]=n[6]*s,t[7]=0,t[8]=n[8]*a,t[9]=n[9]*a,t[10]=n[10]*a,t[11]=0,t[12]=0,t[13]=0,t[14]=0,t[15]=1,this}makeRotationFromEuler(e){let t=this.elements,n=e.x,i=e.y,s=e.z,a=Math.cos(n),o=Math.sin(n),l=Math.cos(i),c=Math.sin(i),h=Math.cos(s),u=Math.sin(s);if(e.order==="XYZ"){let d=a*h,p=a*u,f=o*h,g=o*u;t[0]=l*h,t[4]=-l*u,t[8]=c,t[1]=p+f*c,t[5]=d-g*c,t[9]=-o*l,t[2]=g-d*c,t[6]=f+p*c,t[10]=a*l}else if(e.order==="YXZ"){let d=l*h,p=l*u,f=c*h,g=c*u;t[0]=d+g*o,t[4]=f*o-p,t[8]=a*c,t[1]=a*u,t[5]=a*h,t[9]=-o,t[2]=p*o-f,t[6]=g+d*o,t[10]=a*l}else if(e.order==="ZXY"){let d=l*h,p=l*u,f=c*h,g=c*u;t[0]=d-g*o,t[4]=-a*u,t[8]=f+p*o,t[1]=p+f*o,t[5]=a*h,t[9]=g-d*o,t[2]=-a*c,t[6]=o,t[10]=a*l}else if(e.order==="ZYX"){let d=a*h,p=a*u,f=o*h,g=o*u;t[0]=l*h,t[4]=f*c-p,t[8]=d*c+g,t[1]=l*u,t[5]=g*c+d,t[9]=p*c-f,t[2]=-c,t[6]=o*l,t[10]=a*l}else if(e.order==="YZX"){let d=a*l,p=a*c,f=o*l,g=o*c;t[0]=l*h,t[4]=g-d*u,t[8]=f*u+p,t[1]=u,t[5]=a*h,t[9]=-o*h,t[2]=-c*h,t[6]=p*u+f,t[10]=d-g*u}else if(e.order==="XZY"){let d=a*l,p=a*c,f=o*l,g=o*c;t[0]=l*h,t[4]=-u,t[8]=c*h,t[1]=d*u+g,t[5]=a*h,t[9]=p*u-f,t[2]=f*u-p,t[6]=o*h,t[10]=g*u+d}return t[3]=0,t[7]=0,t[11]=0,t[12]=0,t[13]=0,t[14]=0,t[15]=1,this}makeRotationFromQuaternion(e){return this.compose(jm,e,qm)}lookAt(e,t,n){let i=this.elements;return qn.subVectors(e,t),qn.lengthSq()===0&&(qn.z=1),qn.normalize(),Tr.crossVectors(n,qn),Tr.lengthSq()===0&&(Math.abs(n.z)===1?qn.x+=1e-4:qn.z+=1e-4,qn.normalize(),Tr.crossVectors(n,qn)),Tr.normalize(),Eo.crossVectors(qn,Tr),i[0]=Tr.x,i[4]=Eo.x,i[8]=qn.x,i[1]=Tr.y,i[5]=Eo.y,i[9]=qn.y,i[2]=Tr.z,i[6]=Eo.z,i[10]=qn.z,this}multiply(e){return this.multiplyMatrices(this,e)}premultiply(e){return this.multiplyMatrices(e,this)}multiplyMatrices(e,t){let n=e.elements,i=t.elements,s=this.elements,a=n[0],o=n[4],l=n[8],c=n[12],h=n[1],u=n[5],d=n[9],p=n[13],f=n[2],g=n[6],m=n[10],v=n[14],_=n[3],y=n[7],M=n[11],E=n[15],R=i[0],O=i[4],H=i[8],N=i[12],$=i[1],B=i[5],U=i[9],te=i[13],j=i[2],Q=i[6],J=i[10],fe=i[14],re=i[3],xe=i[7],Ie=i[11],Re=i[15];return s[0]=a*R+o*$+l*j+c*re,s[4]=a*O+o*B+l*Q+c*xe,s[8]=a*H+o*U+l*J+c*Ie,s[12]=a*N+o*te+l*fe+c*Re,s[1]=h*R+u*$+d*j+p*re,s[5]=h*O+u*B+d*Q+p*xe,s[9]=h*H+u*U+d*J+p*Ie,s[13]=h*N+u*te+d*fe+p*Re,s[2]=f*R+g*$+m*j+v*re,s[6]=f*O+g*B+m*Q+v*xe,s[10]=f*H+g*U+m*J+v*Ie,s[14]=f*N+g*te+m*fe+v*Re,s[3]=_*R+y*$+M*j+E*re,s[7]=_*O+y*B+M*Q+E*xe,s[11]=_*H+y*U+M*J+E*Ie,s[15]=_*N+y*te+M*fe+E*Re,this}multiplyScalar(e){let t=this.elements;return t[0]*=e,t[4]*=e,t[8]*=e,t[12]*=e,t[1]*=e,t[5]*=e,t[9]*=e,t[13]*=e,t[2]*=e,t[6]*=e,t[10]*=e,t[14]*=e,t[3]*=e,t[7]*=e,t[11]*=e,t[15]*=e,this}determinant(){let e=this.elements,t=e[0],n=e[4],i=e[8],s=e[12],a=e[1],o=e[5],l=e[9],c=e[13],h=e[2],u=e[6],d=e[10],p=e[14];return e[3]*(+s*l*u-i*c*u-s*o*d+n*c*d+i*o*p-n*l*p)+e[7]*(+t*l*p-t*c*d+s*a*d-i*a*p+i*c*h-s*l*h)+e[11]*(+t*c*u-t*o*p-s*a*u+n*a*p+s*o*h-n*c*h)+e[15]*(-i*o*h-t*l*u+t*o*d+i*a*u-n*a*d+n*l*h)}transpose(){let e=this.elements,t;return t=e[1],e[1]=e[4],e[4]=t,t=e[2],e[2]=e[8],e[8]=t,t=e[6],e[6]=e[9],e[9]=t,t=e[3],e[3]=e[12],e[12]=t,t=e[7],e[7]=e[13],e[13]=t,t=e[11],e[11]=e[14],e[14]=t,this}setPosition(e,t,n){let i=this.elements;return e.isVector3?(i[12]=e.x,i[13]=e.y,i[14]=e.z):(i[12]=e,i[13]=t,i[14]=n),this}invert(){let e=this.elements,t=e[0],n=e[1],i=e[2],s=e[3],a=e[4],o=e[5],l=e[6],c=e[7],h=e[8],u=e[9],d=e[10],p=e[11],f=e[12],g=e[13],m=e[14],v=e[15],_=u*m*c-g*d*c+g*l*p-o*m*p-u*l*v+o*d*v,y=f*d*c-h*m*c-f*l*p+a*m*p+h*l*v-a*d*v,M=h*g*c-f*u*c+f*o*p-a*g*p-h*o*v+a*u*v,E=f*u*l-h*g*l-f*o*d+a*g*d+h*o*m-a*u*m,R=t*_+n*y+i*M+s*E;if(R===0)return this.set(0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0);let O=1/R;return e[0]=_*O,e[1]=(g*d*s-u*m*s-g*i*p+n*m*p+u*i*v-n*d*v)*O,e[2]=(o*m*s-g*l*s+g*i*c-n*m*c-o*i*v+n*l*v)*O,e[3]=(u*l*s-o*d*s-u*i*c+n*d*c+o*i*p-n*l*p)*O,e[4]=y*O,e[5]=(h*m*s-f*d*s+f*i*p-t*m*p-h*i*v+t*d*v)*O,e[6]=(f*l*s-a*m*s-f*i*c+t*m*c+a*i*v-t*l*v)*O,e[7]=(a*d*s-h*l*s+h*i*c-t*d*c-a*i*p+t*l*p)*O,e[8]=M*O,e[9]=(f*u*s-h*g*s-f*n*p+t*g*p+h*n*v-t*u*v)*O,e[10]=(a*g*s-f*o*s+f*n*c-t*g*c-a*n*v+t*o*v)*O,e[11]=(h*o*s-a*u*s-h*n*c+t*u*c+a*n*p-t*o*p)*O,e[12]=E*O,e[13]=(h*g*i-f*u*i+f*n*d-t*g*d-h*n*m+t*u*m)*O,e[14]=(f*o*i-a*g*i-f*n*l+t*g*l+a*n*m-t*o*m)*O,e[15]=(a*u*i-h*o*i+h*n*l-t*u*l-a*n*d+t*o*d)*O,this}scale(e){let t=this.elements,n=e.x,i=e.y,s=e.z;return t[0]*=n,t[4]*=i,t[8]*=s,t[1]*=n,t[5]*=i,t[9]*=s,t[2]*=n,t[6]*=i,t[10]*=s,t[3]*=n,t[7]*=i,t[11]*=s,this}getMaxScaleOnAxis(){let e=this.elements,t=e[0]*e[0]+e[1]*e[1]+e[2]*e[2],n=e[4]*e[4]+e[5]*e[5]+e[6]*e[6],i=e[8]*e[8]+e[9]*e[9]+e[10]*e[10];return Math.sqrt(Math.max(t,n,i))}makeTranslation(e,t,n){return e.isVector3?this.set(1,0,0,e.x,0,1,0,e.y,0,0,1,e.z,0,0,0,1):this.set(1,0,0,e,0,1,0,t,0,0,1,n,0,0,0,1),this}makeRotationX(e){let t=Math.cos(e),n=Math.sin(e);return this.set(1,0,0,0,0,t,-n,0,0,n,t,0,0,0,0,1),this}makeRotationY(e){let t=Math.cos(e),n=Math.sin(e);return this.set(t,0,n,0,0,1,0,0,-n,0,t,0,0,0,0,1),this}makeRotationZ(e){let t=Math.cos(e),n=Math.sin(e);return this.set(t,-n,0,0,n,t,0,0,0,0,1,0,0,0,0,1),this}makeRotationAxis(e,t){let n=Math.cos(t),i=Math.sin(t),s=1-n,a=e.x,o=e.y,l=e.z,c=s*a,h=s*o;return this.set(c*a+n,c*o-i*l,c*l+i*o,0,c*o+i*l,h*o+n,h*l-i*a,0,c*l-i*o,h*l+i*a,s*l*l+n,0,0,0,0,1),this}makeScale(e,t,n){return this.set(e,0,0,0,0,t,0,0,0,0,n,0,0,0,0,1),this}makeShear(e,t,n,i,s,a){return this.set(1,n,s,0,e,1,a,0,t,i,1,0,0,0,0,1),this}compose(e,t,n){let i=this.elements,s=t._x,a=t._y,o=t._z,l=t._w,c=s+s,h=a+a,u=o+o,d=s*c,p=s*h,f=s*u,g=a*h,m=a*u,v=o*u,_=l*c,y=l*h,M=l*u,E=n.x,R=n.y,O=n.z;return i[0]=(1-(g+v))*E,i[1]=(p+M)*E,i[2]=(f-y)*E,i[3]=0,i[4]=(p-M)*R,i[5]=(1-(d+v))*R,i[6]=(m+_)*R,i[7]=0,i[8]=(f+y)*O,i[9]=(m-_)*O,i[10]=(1-(d+g))*O,i[11]=0,i[12]=e.x,i[13]=e.y,i[14]=e.z,i[15]=1,this}decompose(e,t,n){let i=this.elements,s=ys.set(i[0],i[1],i[2]).length(),a=ys.set(i[4],i[5],i[6]).length(),o=ys.set(i[8],i[9],i[10]).length();this.determinant()<0&&(s=-s),e.x=i[12],e.y=i[13],e.z=i[14],fi.copy(this);let l=1/s,c=1/a,h=1/o;return fi.elements[0]*=l,fi.elements[1]*=l,fi.elements[2]*=l,fi.elements[4]*=c,fi.elements[5]*=c,fi.elements[6]*=c,fi.elements[8]*=h,fi.elements[9]*=h,fi.elements[10]*=h,t.setFromRotationMatrix(fi),n.x=s,n.y=a,n.z=o,this}makePerspective(e,t,n,i,s,a,o=2e3,l=!1){let c=this.elements,h=2*s/(t-e),u=2*s/(n-i),d=(t+e)/(t-e),p=(n+i)/(n-i),f,g;if(l)f=s/(a-s),g=a*s/(a-s);else if(o===rr)f=-(a+s)/(a-s),g=-2*a*s/(a-s);else{if(o!==Ea)throw new Error("THREE.Matrix4.makePerspective(): Invalid coordinate system: "+o);f=-a/(a-s),g=-a*s/(a-s)}return c[0]=h,c[4]=0,c[8]=d,c[12]=0,c[1]=0,c[5]=u,c[9]=p,c[13]=0,c[2]=0,c[6]=0,c[10]=f,c[14]=g,c[3]=0,c[7]=0,c[11]=-1,c[15]=0,this}makeOrthographic(e,t,n,i,s,a,o=2e3,l=!1){let c=this.elements,h=2/(t-e),u=2/(n-i),d=-(t+e)/(t-e),p=-(n+i)/(n-i),f,g;if(l)f=1/(a-s),g=a/(a-s);else if(o===rr)f=-2/(a-s),g=-(a+s)/(a-s);else{if(o!==Ea)throw new Error("THREE.Matrix4.makeOrthographic(): Invalid coordinate system: "+o);f=-1/(a-s),g=-s/(a-s)}return c[0]=h,c[4]=0,c[8]=0,c[12]=d,c[1]=0,c[5]=u,c[9]=0,c[13]=p,c[2]=0,c[6]=0,c[10]=f,c[14]=g,c[3]=0,c[7]=0,c[11]=0,c[15]=1,this}equals(e){let t=this.elements,n=e.elements;for(let i=0;i<16;i++)if(t[i]!==n[i])return!1;return!0}fromArray(e,t=0){for(let n=0;n<16;n++)this.elements[n]=e[n+t];return this}toArray(e=[],t=0){let n=this.elements;return e[t]=n[0],e[t+1]=n[1],e[t+2]=n[2],e[t+3]=n[3],e[t+4]=n[4],e[t+5]=n[5],e[t+6]=n[6],e[t+7]=n[7],e[t+8]=n[8],e[t+9]=n[9],e[t+10]=n[10],e[t+11]=n[11],e[t+12]=n[12],e[t+13]=n[13],e[t+14]=n[14],e[t+15]=n[15],e}},ys=new b,fi=new Ne,jm=new b(0,0,0),qm=new b(1,1,1),Tr=new b,Eo=new b,qn=new b,Od=new Ne,Fd=new kt,pn=class r{constructor(e=0,t=0,n=0,i=r.DEFAULT_ORDER){this.isEuler=!0,this._x=e,this._y=t,this._z=n,this._order=i}get x(){return this._x}set x(e){this._x=e,this._onChangeCallback()}get y(){return this._y}set y(e){this._y=e,this._onChangeCallback()}get z(){return this._z}set z(e){this._z=e,this._onChangeCallback()}get order(){return this._order}set order(e){this._order=e,this._onChangeCallback()}set(e,t,n,i=this._order){return this._x=e,this._y=t,this._z=n,this._order=i,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._order)}copy(e){return this._x=e._x,this._y=e._y,this._z=e._z,this._order=e._order,this._onChangeCallback(),this}setFromRotationMatrix(e,t=this._order,n=!0){let i=e.elements,s=i[0],a=i[4],o=i[8],l=i[1],c=i[5],h=i[9],u=i[2],d=i[6],p=i[10];switch(t){case"XYZ":this._y=Math.asin(at(o,-1,1)),Math.abs(o)<.9999999?(this._x=Math.atan2(-h,p),this._z=Math.atan2(-a,s)):(this._x=Math.atan2(d,c),this._z=0);break;case"YXZ":this._x=Math.asin(-at(h,-1,1)),Math.abs(h)<.9999999?(this._y=Math.atan2(o,p),this._z=Math.atan2(l,c)):(this._y=Math.atan2(-u,s),this._z=0);break;case"ZXY":this._x=Math.asin(at(d,-1,1)),Math.abs(d)<.9999999?(this._y=Math.atan2(-u,p),this._z=Math.atan2(-a,c)):(this._y=0,this._z=Math.atan2(l,s));break;case"ZYX":this._y=Math.asin(-at(u,-1,1)),Math.abs(u)<.9999999?(this._x=Math.atan2(d,p),this._z=Math.atan2(l,s)):(this._x=0,this._z=Math.atan2(-a,c));break;case"YZX":this._z=Math.asin(at(l,-1,1)),Math.abs(l)<.9999999?(this._x=Math.atan2(-h,c),this._y=Math.atan2(-u,s)):(this._x=0,this._y=Math.atan2(o,p));break;case"XZY":this._z=Math.asin(-at(a,-1,1)),Math.abs(a)<.9999999?(this._x=Math.atan2(d,c),this._y=Math.atan2(o,s)):(this._x=Math.atan2(-h,p),this._y=0);break;default:console.warn("THREE.Euler: .setFromRotationMatrix() encountered an unknown order: "+t)}return this._order=t,n===!0&&this._onChangeCallback(),this}setFromQuaternion(e,t,n){return Od.makeRotationFromQuaternion(e),this.setFromRotationMatrix(Od,t,n)}setFromVector3(e,t=this._order){return this.set(e.x,e.y,e.z,t)}reorder(e){return Fd.setFromEuler(this),this.setFromQuaternion(Fd,e)}equals(e){return e._x===this._x&&e._y===this._y&&e._z===this._z&&e._order===this._order}fromArray(e){return this._x=e[0],this._y=e[1],this._z=e[2],e[3]!==void 0&&(this._order=e[3]),this._onChangeCallback(),this}toArray(e=[],t=0){return e[t]=this._x,e[t+1]=this._y,e[t+2]=this._z,e[t+3]=this._order,e}_onChange(e){return this._onChangeCallback=e,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._order}};pn.DEFAULT_ORDER="XYZ";var Aa=class{constructor(){this.mask=1}set(e){this.mask=1<<e>>>0}enable(e){this.mask|=1<<e}enableAll(){this.mask=-1}toggle(e){this.mask^=1<<e}disable(e){this.mask&=~(1<<e)}disableAll(){this.mask=0}test(e){return(this.mask&e.mask)!==0}isEnabled(e){return!!(this.mask&1<<e)}},Ym=0,Bd=new b,xs=new kt,Zi=new Ne,wo=new b,fa=new b,Km=new b,Zm=new kt,kd=new b(1,0,0),zd=new b(0,1,0),Hd=new b(0,0,1),Gd={type:"added"},$m={type:"removed"},Ms={type:"childadded",child:null},Oc={type:"childremoved",child:null},Ut=class r extends sr{constructor(){super(),this.isObject3D=!0,Object.defineProperty(this,"id",{value:Ym++}),this.uuid=si(),this.name="",this.type="Object3D",this.parent=null,this.children=[],this.up=r.DEFAULT_UP.clone();let e=new b,t=new pn,n=new kt,i=new b(1,1,1);t._onChange(function(){n.setFromEuler(t,!1)}),n._onChange(function(){t.setFromQuaternion(n,void 0,!1)}),Object.defineProperties(this,{position:{configurable:!0,enumerable:!0,value:e},rotation:{configurable:!0,enumerable:!0,value:t},quaternion:{configurable:!0,enumerable:!0,value:n},scale:{configurable:!0,enumerable:!0,value:i},modelViewMatrix:{value:new Ne},normalMatrix:{value:new it}}),this.matrix=new Ne,this.matrixWorld=new Ne,this.matrixAutoUpdate=r.DEFAULT_MATRIX_AUTO_UPDATE,this.matrixWorldAutoUpdate=r.DEFAULT_MATRIX_WORLD_AUTO_UPDATE,this.matrixWorldNeedsUpdate=!1,this.layers=new Aa,this.visible=!0,this.castShadow=!1,this.receiveShadow=!1,this.frustumCulled=!0,this.renderOrder=0,this.animations=[],this.customDepthMaterial=void 0,this.customDistanceMaterial=void 0,this.userData={}}onBeforeShadow(){}onAfterShadow(){}onBeforeRender(){}onAfterRender(){}applyMatrix4(e){this.matrixAutoUpdate&&this.updateMatrix(),this.matrix.premultiply(e),this.matrix.decompose(this.position,this.quaternion,this.scale)}applyQuaternion(e){return this.quaternion.premultiply(e),this}setRotationFromAxisAngle(e,t){this.quaternion.setFromAxisAngle(e,t)}setRotationFromEuler(e){this.quaternion.setFromEuler(e,!0)}setRotationFromMatrix(e){this.quaternion.setFromRotationMatrix(e)}setRotationFromQuaternion(e){this.quaternion.copy(e)}rotateOnAxis(e,t){return xs.setFromAxisAngle(e,t),this.quaternion.multiply(xs),this}rotateOnWorldAxis(e,t){return xs.setFromAxisAngle(e,t),this.quaternion.premultiply(xs),this}rotateX(e){return this.rotateOnAxis(kd,e)}rotateY(e){return this.rotateOnAxis(zd,e)}rotateZ(e){return this.rotateOnAxis(Hd,e)}translateOnAxis(e,t){return Bd.copy(e).applyQuaternion(this.quaternion),this.position.add(Bd.multiplyScalar(t)),this}translateX(e){return this.translateOnAxis(kd,e)}translateY(e){return this.translateOnAxis(zd,e)}translateZ(e){return this.translateOnAxis(Hd,e)}localToWorld(e){return this.updateWorldMatrix(!0,!1),e.applyMatrix4(this.matrixWorld)}worldToLocal(e){return this.updateWorldMatrix(!0,!1),e.applyMatrix4(Zi.copy(this.matrixWorld).invert())}lookAt(e,t,n){e.isVector3?wo.copy(e):wo.set(e,t,n);let i=this.parent;this.updateWorldMatrix(!0,!1),fa.setFromMatrixPosition(this.matrixWorld),this.isCamera||this.isLight?Zi.lookAt(fa,wo,this.up):Zi.lookAt(wo,fa,this.up),this.quaternion.setFromRotationMatrix(Zi),i&&(Zi.extractRotation(i.matrixWorld),xs.setFromRotationMatrix(Zi),this.quaternion.premultiply(xs.invert()))}add(e){if(arguments.length>1){for(let t=0;t<arguments.length;t++)this.add(arguments[t]);return this}return e===this?(console.error("THREE.Object3D.add: object can't be added as a child of itself.",e),this):(e&&e.isObject3D?(e.removeFromParent(),e.parent=this,this.children.push(e),e.dispatchEvent(Gd),Ms.child=e,this.dispatchEvent(Ms),Ms.child=null):console.error("THREE.Object3D.add: object not an instance of THREE.Object3D.",e),this)}remove(e){if(arguments.length>1){for(let n=0;n<arguments.length;n++)this.remove(arguments[n]);return this}let t=this.children.indexOf(e);return t!==-1&&(e.parent=null,this.children.splice(t,1),e.dispatchEvent($m),Oc.child=e,this.dispatchEvent(Oc),Oc.child=null),this}removeFromParent(){let e=this.parent;return e!==null&&e.remove(this),this}clear(){return this.remove(...this.children)}attach(e){return this.updateWorldMatrix(!0,!1),Zi.copy(this.matrixWorld).invert(),e.parent!==null&&(e.parent.updateWorldMatrix(!0,!1),Zi.multiply(e.parent.matrixWorld)),e.applyMatrix4(Zi),e.removeFromParent(),e.parent=this,this.children.push(e),e.updateWorldMatrix(!1,!0),e.dispatchEvent(Gd),Ms.child=e,this.dispatchEvent(Ms),Ms.child=null,this}getObjectById(e){return this.getObjectByProperty("id",e)}getObjectByName(e){return this.getObjectByProperty("name",e)}getObjectByProperty(e,t){if(this[e]===t)return this;for(let n=0,i=this.children.length;n<i;n++){let s=this.children[n].getObjectByProperty(e,t);if(s!==void 0)return s}}getObjectsByProperty(e,t,n=[]){this[e]===t&&n.push(this);let i=this.children;for(let s=0,a=i.length;s<a;s++)i[s].getObjectsByProperty(e,t,n);return n}getWorldPosition(e){return this.updateWorldMatrix(!0,!1),e.setFromMatrixPosition(this.matrixWorld)}getWorldQuaternion(e){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(fa,e,Km),e}getWorldScale(e){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(fa,Zm,e),e}getWorldDirection(e){this.updateWorldMatrix(!0,!1);let t=this.matrixWorld.elements;return e.set(t[8],t[9],t[10]).normalize()}raycast(){}traverse(e){e(this);let t=this.children;for(let n=0,i=t.length;n<i;n++)t[n].traverse(e)}traverseVisible(e){if(this.visible===!1)return;e(this);let t=this.children;for(let n=0,i=t.length;n<i;n++)t[n].traverseVisible(e)}traverseAncestors(e){let t=this.parent;t!==null&&(e(t),t.traverseAncestors(e))}updateMatrix(){this.matrix.compose(this.position,this.quaternion,this.scale),this.matrixWorldNeedsUpdate=!0}updateMatrixWorld(e){this.matrixAutoUpdate&&this.updateMatrix(),(this.matrixWorldNeedsUpdate||e)&&(this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),this.matrixWorldNeedsUpdate=!1,e=!0);let t=this.children;for(let n=0,i=t.length;n<i;n++)t[n].updateMatrixWorld(e)}updateWorldMatrix(e,t){let n=this.parent;if(e===!0&&n!==null&&n.updateWorldMatrix(!0,!1),this.matrixAutoUpdate&&this.updateMatrix(),this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),t===!0){let i=this.children;for(let s=0,a=i.length;s<a;s++)i[s].updateWorldMatrix(!1,!0)}}toJSON(e){let t=e===void 0||typeof e=="string",n={};t&&(e={geometries:{},materials:{},textures:{},images:{},shapes:{},skeletons:{},animations:{},nodes:{}},n.metadata={version:4.7,type:"Object",generator:"Object3D.toJSON"});let i={};function s(o,l){return o[l.uuid]===void 0&&(o[l.uuid]=l.toJSON(e)),l.uuid}if(i.uuid=this.uuid,i.type=this.type,this.name!==""&&(i.name=this.name),this.castShadow===!0&&(i.castShadow=!0),this.receiveShadow===!0&&(i.receiveShadow=!0),this.visible===!1&&(i.visible=!1),this.frustumCulled===!1&&(i.frustumCulled=!1),this.renderOrder!==0&&(i.renderOrder=this.renderOrder),Object.keys(this.userData).length>0&&(i.userData=this.userData),i.layers=this.layers.mask,i.matrix=this.matrix.toArray(),i.up=this.up.toArray(),this.matrixAutoUpdate===!1&&(i.matrixAutoUpdate=!1),this.isInstancedMesh&&(i.type="InstancedMesh",i.count=this.count,i.instanceMatrix=this.instanceMatrix.toJSON(),this.instanceColor!==null&&(i.instanceColor=this.instanceColor.toJSON())),this.isBatchedMesh&&(i.type="BatchedMesh",i.perObjectFrustumCulled=this.perObjectFrustumCulled,i.sortObjects=this.sortObjects,i.drawRanges=this._drawRanges,i.reservedRanges=this._reservedRanges,i.geometryInfo=this._geometryInfo.map(o=>({...o,boundingBox:o.boundingBox?o.boundingBox.toJSON():void 0,boundingSphere:o.boundingSphere?o.boundingSphere.toJSON():void 0})),i.instanceInfo=this._instanceInfo.map(o=>({...o})),i.availableInstanceIds=this._availableInstanceIds.slice(),i.availableGeometryIds=this._availableGeometryIds.slice(),i.nextIndexStart=this._nextIndexStart,i.nextVertexStart=this._nextVertexStart,i.geometryCount=this._geometryCount,i.maxInstanceCount=this._maxInstanceCount,i.maxVertexCount=this._maxVertexCount,i.maxIndexCount=this._maxIndexCount,i.geometryInitialized=this._geometryInitialized,i.matricesTexture=this._matricesTexture.toJSON(e),i.indirectTexture=this._indirectTexture.toJSON(e),this._colorsTexture!==null&&(i.colorsTexture=this._colorsTexture.toJSON(e)),this.boundingSphere!==null&&(i.boundingSphere=this.boundingSphere.toJSON()),this.boundingBox!==null&&(i.boundingBox=this.boundingBox.toJSON())),this.isScene)this.background&&(this.background.isColor?i.background=this.background.toJSON():this.background.isTexture&&(i.background=this.background.toJSON(e).uuid)),this.environment&&this.environment.isTexture&&this.environment.isRenderTargetTexture!==!0&&(i.environment=this.environment.toJSON(e).uuid);else if(this.isMesh||this.isLine||this.isPoints){i.geometry=s(e.geometries,this.geometry);let o=this.geometry.parameters;if(o!==void 0&&o.shapes!==void 0){let l=o.shapes;if(Array.isArray(l))for(let c=0,h=l.length;c<h;c++){let u=l[c];s(e.shapes,u)}else s(e.shapes,l)}}if(this.isSkinnedMesh&&(i.bindMode=this.bindMode,i.bindMatrix=this.bindMatrix.toArray(),this.skeleton!==void 0&&(s(e.skeletons,this.skeleton),i.skeleton=this.skeleton.uuid)),this.material!==void 0)if(Array.isArray(this.material)){let o=[];for(let l=0,c=this.material.length;l<c;l++)o.push(s(e.materials,this.material[l]));i.material=o}else i.material=s(e.materials,this.material);if(this.children.length>0){i.children=[];for(let o=0;o<this.children.length;o++)i.children.push(this.children[o].toJSON(e).object)}if(this.animations.length>0){i.animations=[];for(let o=0;o<this.animations.length;o++){let l=this.animations[o];i.animations.push(s(e.animations,l))}}if(t){let o=a(e.geometries),l=a(e.materials),c=a(e.textures),h=a(e.images),u=a(e.shapes),d=a(e.skeletons),p=a(e.animations),f=a(e.nodes);o.length>0&&(n.geometries=o),l.length>0&&(n.materials=l),c.length>0&&(n.textures=c),h.length>0&&(n.images=h),u.length>0&&(n.shapes=u),d.length>0&&(n.skeletons=d),p.length>0&&(n.animations=p),f.length>0&&(n.nodes=f)}return n.object=i,n;function a(o){let l=[];for(let c in o){let h=o[c];delete h.metadata,l.push(h)}return l}}clone(e){return new this.constructor().copy(this,e)}copy(e,t=!0){if(this.name=e.name,this.up.copy(e.up),this.position.copy(e.position),this.rotation.order=e.rotation.order,this.quaternion.copy(e.quaternion),this.scale.copy(e.scale),this.matrix.copy(e.matrix),this.matrixWorld.copy(e.matrixWorld),this.matrixAutoUpdate=e.matrixAutoUpdate,this.matrixWorldAutoUpdate=e.matrixWorldAutoUpdate,this.matrixWorldNeedsUpdate=e.matrixWorldNeedsUpdate,this.layers.mask=e.layers.mask,this.visible=e.visible,this.castShadow=e.castShadow,this.receiveShadow=e.receiveShadow,this.frustumCulled=e.frustumCulled,this.renderOrder=e.renderOrder,this.animations=e.animations.slice(),this.userData=JSON.parse(JSON.stringify(e.userData)),t===!0)for(let n=0;n<e.children.length;n++){let i=e.children[n];this.add(i.clone())}return this}};Ut.DEFAULT_UP=new b(0,1,0),Ut.DEFAULT_MATRIX_AUTO_UPDATE=!0,Ut.DEFAULT_MATRIX_WORLD_AUTO_UPDATE=!0;var mi=new b,$i=new b,Fc=new b,Ji=new b,Ss=new b,bs=new b,Vd=new b,Bc=new b,kc=new b,zc=new b,Hc=new mt,Gc=new mt,Vc=new mt,er=class r{constructor(e=new b,t=new b,n=new b){this.a=e,this.b=t,this.c=n}static getNormal(e,t,n,i){i.subVectors(n,t),mi.subVectors(e,t),i.cross(mi);let s=i.lengthSq();return s>0?i.multiplyScalar(1/Math.sqrt(s)):i.set(0,0,0)}static getBarycoord(e,t,n,i,s){mi.subVectors(i,t),$i.subVectors(n,t),Fc.subVectors(e,t);let a=mi.dot(mi),o=mi.dot($i),l=mi.dot(Fc),c=$i.dot($i),h=$i.dot(Fc),u=a*c-o*o;if(u===0)return s.set(0,0,0),null;let d=1/u,p=(c*l-o*h)*d,f=(a*h-o*l)*d;return s.set(1-p-f,f,p)}static containsPoint(e,t,n,i){return this.getBarycoord(e,t,n,i,Ji)!==null&&Ji.x>=0&&Ji.y>=0&&Ji.x+Ji.y<=1}static getInterpolation(e,t,n,i,s,a,o,l){return this.getBarycoord(e,t,n,i,Ji)===null?(l.x=0,l.y=0,"z"in l&&(l.z=0),"w"in l&&(l.w=0),null):(l.setScalar(0),l.addScaledVector(s,Ji.x),l.addScaledVector(a,Ji.y),l.addScaledVector(o,Ji.z),l)}static getInterpolatedAttribute(e,t,n,i,s,a){return Hc.setScalar(0),Gc.setScalar(0),Vc.setScalar(0),Hc.fromBufferAttribute(e,t),Gc.fromBufferAttribute(e,n),Vc.fromBufferAttribute(e,i),a.setScalar(0),a.addScaledVector(Hc,s.x),a.addScaledVector(Gc,s.y),a.addScaledVector(Vc,s.z),a}static isFrontFacing(e,t,n,i){return mi.subVectors(n,t),$i.subVectors(e,t),mi.cross($i).dot(i)<0}set(e,t,n){return this.a.copy(e),this.b.copy(t),this.c.copy(n),this}setFromPointsAndIndices(e,t,n,i){return this.a.copy(e[t]),this.b.copy(e[n]),this.c.copy(e[i]),this}setFromAttributeAndIndices(e,t,n,i){return this.a.fromBufferAttribute(e,t),this.b.fromBufferAttribute(e,n),this.c.fromBufferAttribute(e,i),this}clone(){return new this.constructor().copy(this)}copy(e){return this.a.copy(e.a),this.b.copy(e.b),this.c.copy(e.c),this}getArea(){return mi.subVectors(this.c,this.b),$i.subVectors(this.a,this.b),.5*mi.cross($i).length()}getMidpoint(e){return e.addVectors(this.a,this.b).add(this.c).multiplyScalar(1/3)}getNormal(e){return r.getNormal(this.a,this.b,this.c,e)}getPlane(e){return e.setFromCoplanarPoints(this.a,this.b,this.c)}getBarycoord(e,t){return r.getBarycoord(e,this.a,this.b,this.c,t)}getInterpolation(e,t,n,i,s){return r.getInterpolation(e,this.a,this.b,this.c,t,n,i,s)}containsPoint(e){return r.containsPoint(e,this.a,this.b,this.c)}isFrontFacing(e){return r.isFrontFacing(this.a,this.b,this.c,e)}intersectsBox(e){return e.intersectsTriangle(this)}closestPointToPoint(e,t){let n=this.a,i=this.b,s=this.c,a,o;Ss.subVectors(i,n),bs.subVectors(s,n),Bc.subVectors(e,n);let l=Ss.dot(Bc),c=bs.dot(Bc);if(l<=0&&c<=0)return t.copy(n);kc.subVectors(e,i);let h=Ss.dot(kc),u=bs.dot(kc);if(h>=0&&u<=h)return t.copy(i);let d=l*u-h*c;if(d<=0&&l>=0&&h<=0)return a=l/(l-h),t.copy(n).addScaledVector(Ss,a);zc.subVectors(e,s);let p=Ss.dot(zc),f=bs.dot(zc);if(f>=0&&p<=f)return t.copy(s);let g=p*c-l*f;if(g<=0&&c>=0&&f<=0)return o=c/(c-f),t.copy(n).addScaledVector(bs,o);let m=h*f-p*u;if(m<=0&&u-h>=0&&p-f>=0)return Vd.subVectors(s,i),o=(u-h)/(u-h+(p-f)),t.copy(i).addScaledVector(Vd,o);let v=1/(m+g+d);return a=g*v,o=d*v,t.copy(n).addScaledVector(Ss,a).addScaledVector(bs,o)}equals(e){return e.a.equals(this.a)&&e.b.equals(this.b)&&e.c.equals(this.c)}},ff={aliceblue:15792383,antiquewhite:16444375,aqua:65535,aquamarine:8388564,azure:15794175,beige:16119260,bisque:16770244,black:0,blanchedalmond:16772045,blue:255,blueviolet:9055202,brown:10824234,burlywood:14596231,cadetblue:6266528,chartreuse:8388352,chocolate:13789470,coral:16744272,cornflowerblue:6591981,cornsilk:16775388,crimson:14423100,cyan:65535,darkblue:139,darkcyan:35723,darkgoldenrod:12092939,darkgray:11119017,darkgreen:25600,darkgrey:11119017,darkkhaki:12433259,darkmagenta:9109643,darkolivegreen:5597999,darkorange:16747520,darkorchid:10040012,darkred:9109504,darksalmon:15308410,darkseagreen:9419919,darkslateblue:4734347,darkslategray:3100495,darkslategrey:3100495,darkturquoise:52945,darkviolet:9699539,deeppink:16716947,deepskyblue:49151,dimgray:6908265,dimgrey:6908265,dodgerblue:2003199,firebrick:11674146,floralwhite:16775920,forestgreen:2263842,fuchsia:16711935,gainsboro:14474460,ghostwhite:16316671,gold:16766720,goldenrod:14329120,gray:8421504,green:32768,greenyellow:11403055,grey:8421504,honeydew:15794160,hotpink:16738740,indianred:13458524,indigo:4915330,ivory:16777200,khaki:15787660,lavender:15132410,lavenderblush:16773365,lawngreen:8190976,lemonchiffon:16775885,lightblue:11393254,lightcoral:15761536,lightcyan:14745599,lightgoldenrodyellow:16448210,lightgray:13882323,lightgreen:9498256,lightgrey:13882323,lightpink:16758465,lightsalmon:16752762,lightseagreen:2142890,lightskyblue:8900346,lightslategray:7833753,lightslategrey:7833753,lightsteelblue:11584734,lightyellow:16777184,lime:65280,limegreen:3329330,linen:16445670,magenta:16711935,maroon:8388608,mediumaquamarine:6737322,mediumblue:205,mediumorchid:12211667,mediumpurple:9662683,mediumseagreen:3978097,mediumslateblue:8087790,mediumspringgreen:64154,mediumturquoise:4772300,mediumvioletred:13047173,midnightblue:1644912,mintcream:16121850,mistyrose:16770273,moccasin:16770229,navajowhite:16768685,navy:128,oldlace:16643558,olive:8421376,olivedrab:7048739,orange:16753920,orangered:16729344,orchid:14315734,palegoldenrod:15657130,palegreen:10025880,paleturquoise:11529966,palevioletred:14381203,papayawhip:16773077,peachpuff:16767673,peru:13468991,pink:16761035,plum:14524637,powderblue:11591910,purple:8388736,rebeccapurple:6697881,red:16711680,rosybrown:12357519,royalblue:4286945,saddlebrown:9127187,salmon:16416882,sandybrown:16032864,seagreen:3050327,seashell:16774638,sienna:10506797,silver:12632256,skyblue:8900331,slateblue:6970061,slategray:7372944,slategrey:7372944,snow:16775930,springgreen:65407,steelblue:4620980,tan:13808780,teal:32896,thistle:14204888,tomato:16737095,turquoise:4251856,violet:15631086,wheat:16113331,white:16777215,whitesmoke:16119285,yellow:16776960,yellowgreen:10145074},Er={h:0,s:0,l:0},Ao={h:0,s:0,l:0};function Wc(r,e,t){return t<0&&(t+=1),t>1&&(t-=1),t<1/6?r+6*(e-r)*t:t<.5?e:t<2/3?r+6*(e-r)*(2/3-t):r}var we=class{constructor(e,t,n){return this.isColor=!0,this.r=1,this.g=1,this.b=1,this.set(e,t,n)}set(e,t,n){if(t===void 0&&n===void 0){let i=e;i&&i.isColor?this.copy(i):typeof i=="number"?this.setHex(i):typeof i=="string"&&this.setStyle(i)}else this.setRGB(e,t,n);return this}setScalar(e){return this.r=e,this.g=e,this.b=e,this}setHex(e,t=Nt){return e=Math.floor(e),this.r=(e>>16&255)/255,this.g=(e>>8&255)/255,this.b=(255&e)/255,dt.colorSpaceToWorking(this,t),this}setRGB(e,t,n,i=dt.workingColorSpace){return this.r=e,this.g=t,this.b=n,dt.colorSpaceToWorking(this,i),this}setHSL(e,t,n,i=dt.workingColorSpace){if(e=ch(e,1),t=at(t,0,1),n=at(n,0,1),t===0)this.r=this.g=this.b=n;else{let s=n<=.5?n*(1+t):n+t-n*t,a=2*n-s;this.r=Wc(a,s,e+1/3),this.g=Wc(a,s,e),this.b=Wc(a,s,e-1/3)}return dt.colorSpaceToWorking(this,i),this}setStyle(e,t=Nt){function n(s){s!==void 0&&parseFloat(s)<1&&console.warn("THREE.Color: Alpha component of "+e+" will be ignored.")}let i;if(i=/^(\w+)\(([^\)]*)\)/.exec(e)){let s,a=i[1],o=i[2];switch(a){case"rgb":case"rgba":if(s=/^\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*(?:,\s*(\d*\.?\d+)\s*)?$/.exec(o))return n(s[4]),this.setRGB(Math.min(255,parseInt(s[1],10))/255,Math.min(255,parseInt(s[2],10))/255,Math.min(255,parseInt(s[3],10))/255,t);if(s=/^\s*(\d+)\%\s*,\s*(\d+)\%\s*,\s*(\d+)\%\s*(?:,\s*(\d*\.?\d+)\s*)?$/.exec(o))return n(s[4]),this.setRGB(Math.min(100,parseInt(s[1],10))/100,Math.min(100,parseInt(s[2],10))/100,Math.min(100,parseInt(s[3],10))/100,t);break;case"hsl":case"hsla":if(s=/^\s*(\d*\.?\d+)\s*,\s*(\d*\.?\d+)\%\s*,\s*(\d*\.?\d+)\%\s*(?:,\s*(\d*\.?\d+)\s*)?$/.exec(o))return n(s[4]),this.setHSL(parseFloat(s[1])/360,parseFloat(s[2])/100,parseFloat(s[3])/100,t);break;default:console.warn("THREE.Color: Unknown color model "+e)}}else if(i=/^\#([A-Fa-f\d]+)$/.exec(e)){let s=i[1],a=s.length;if(a===3)return this.setRGB(parseInt(s.charAt(0),16)/15,parseInt(s.charAt(1),16)/15,parseInt(s.charAt(2),16)/15,t);if(a===6)return this.setHex(parseInt(s,16),t);console.warn("THREE.Color: Invalid hex color "+e)}else if(e&&e.length>0)return this.setColorName(e,t);return this}setColorName(e,t=Nt){let n=ff[e.toLowerCase()];return n!==void 0?this.setHex(n,t):console.warn("THREE.Color: Unknown color "+e),this}clone(){return new this.constructor(this.r,this.g,this.b)}copy(e){return this.r=e.r,this.g=e.g,this.b=e.b,this}copySRGBToLinear(e){return this.r=ir(e.r),this.g=ir(e.g),this.b=ir(e.b),this}copyLinearToSRGB(e){return this.r=Cs(e.r),this.g=Cs(e.g),this.b=Cs(e.b),this}convertSRGBToLinear(){return this.copySRGBToLinear(this),this}convertLinearToSRGB(){return this.copyLinearToSRGB(this),this}getHex(e=Nt){return dt.workingToColorSpace(xn.copy(this),e),65536*Math.round(at(255*xn.r,0,255))+256*Math.round(at(255*xn.g,0,255))+Math.round(at(255*xn.b,0,255))}getHexString(e=Nt){return("000000"+this.getHex(e).toString(16)).slice(-6)}getHSL(e,t=dt.workingColorSpace){dt.workingToColorSpace(xn.copy(this),t);let n=xn.r,i=xn.g,s=xn.b,a=Math.max(n,i,s),o=Math.min(n,i,s),l,c,h=(o+a)/2;if(o===a)l=0,c=0;else{let u=a-o;switch(c=h<=.5?u/(a+o):u/(2-a-o),a){case n:l=(i-s)/u+(i<s?6:0);break;case i:l=(s-n)/u+2;break;case s:l=(n-i)/u+4}l/=6}return e.h=l,e.s=c,e.l=h,e}getRGB(e,t=dt.workingColorSpace){return dt.workingToColorSpace(xn.copy(this),t),e.r=xn.r,e.g=xn.g,e.b=xn.b,e}getStyle(e=Nt){dt.workingToColorSpace(xn.copy(this),e);let t=xn.r,n=xn.g,i=xn.b;return e!==Nt?`color(${e} ${t.toFixed(3)} ${n.toFixed(3)} ${i.toFixed(3)})`:`rgb(${Math.round(255*t)},${Math.round(255*n)},${Math.round(255*i)})`}offsetHSL(e,t,n){return this.getHSL(Er),this.setHSL(Er.h+e,Er.s+t,Er.l+n)}add(e){return this.r+=e.r,this.g+=e.g,this.b+=e.b,this}addColors(e,t){return this.r=e.r+t.r,this.g=e.g+t.g,this.b=e.b+t.b,this}addScalar(e){return this.r+=e,this.g+=e,this.b+=e,this}sub(e){return this.r=Math.max(0,this.r-e.r),this.g=Math.max(0,this.g-e.g),this.b=Math.max(0,this.b-e.b),this}multiply(e){return this.r*=e.r,this.g*=e.g,this.b*=e.b,this}multiplyScalar(e){return this.r*=e,this.g*=e,this.b*=e,this}lerp(e,t){return this.r+=(e.r-this.r)*t,this.g+=(e.g-this.g)*t,this.b+=(e.b-this.b)*t,this}lerpColors(e,t,n){return this.r=e.r+(t.r-e.r)*n,this.g=e.g+(t.g-e.g)*n,this.b=e.b+(t.b-e.b)*n,this}lerpHSL(e,t){this.getHSL(Er),e.getHSL(Ao);let n=Ma(Er.h,Ao.h,t),i=Ma(Er.s,Ao.s,t),s=Ma(Er.l,Ao.l,t);return this.setHSL(n,i,s),this}setFromVector3(e){return this.r=e.x,this.g=e.y,this.b=e.z,this}applyMatrix3(e){let t=this.r,n=this.g,i=this.b,s=e.elements;return this.r=s[0]*t+s[3]*n+s[6]*i,this.g=s[1]*t+s[4]*n+s[7]*i,this.b=s[2]*t+s[5]*n+s[8]*i,this}equals(e){return e.r===this.r&&e.g===this.g&&e.b===this.b}fromArray(e,t=0){return this.r=e[t],this.g=e[t+1],this.b=e[t+2],this}toArray(e=[],t=0){return e[t]=this.r,e[t+1]=this.g,e[t+2]=this.b,e}fromBufferAttribute(e,t){return this.r=e.getX(t),this.g=e.getY(t),this.b=e.getZ(t),this}toJSON(){return this.getHex()}*[Symbol.iterator](){yield this.r,yield this.g,yield this.b}},xn=new we;we.NAMES=ff;var Jm=0,zn=class extends sr{constructor(){super(),this.isMaterial=!0,Object.defineProperty(this,"id",{value:Jm++}),this.uuid=si(),this.name="",this.type="Material",this.blending=1,this.side=0,this.vertexColors=!1,this.opacity=1,this.transparent=!1,this.alphaHash=!1,this.blendSrc=204,this.blendDst=205,this.blendEquation=100,this.blendSrcAlpha=null,this.blendDstAlpha=null,this.blendEquationAlpha=null,this.blendColor=new we(0,0,0),this.blendAlpha=0,this.depthFunc=3,this.depthTest=!0,this.depthWrite=!0,this.stencilWriteMask=255,this.stencilFunc=519,this.stencilRef=0,this.stencilFuncMask=255,this.stencilFail=Gr,this.stencilZFail=Gr,this.stencilZPass=Gr,this.stencilWrite=!1,this.clippingPlanes=null,this.clipIntersection=!1,this.clipShadows=!1,this.shadowSide=null,this.colorWrite=!0,this.precision=null,this.polygonOffset=!1,this.polygonOffsetFactor=0,this.polygonOffsetUnits=0,this.dithering=!1,this.alphaToCoverage=!1,this.premultipliedAlpha=!1,this.forceSinglePass=!1,this.allowOverride=!0,this.visible=!0,this.toneMapped=!0,this.userData={},this.version=0,this._alphaTest=0}get alphaTest(){return this._alphaTest}set alphaTest(e){this._alphaTest>0!=e>0&&this.version++,this._alphaTest=e}onBeforeRender(){}onBeforeCompile(){}customProgramCacheKey(){return this.onBeforeCompile.toString()}setValues(e){if(e!==void 0)for(let t in e){let n=e[t];if(n===void 0){console.warn(`THREE.Material: parameter '${t}' has value of undefined.`);continue}let i=this[t];i!==void 0?i&&i.isColor?i.set(n):i&&i.isVector3&&n&&n.isVector3?i.copy(n):this[t]=n:console.warn(`THREE.Material: '${t}' is not a property of THREE.${this.type}.`)}}toJSON(e){let t=e===void 0||typeof e=="string";t&&(e={textures:{},images:{}});let n={metadata:{version:4.7,type:"Material",generator:"Material.toJSON"}};function i(s){let a=[];for(let o in s){let l=s[o];delete l.metadata,a.push(l)}return a}if(n.uuid=this.uuid,n.type=this.type,this.name!==""&&(n.name=this.name),this.color&&this.color.isColor&&(n.color=this.color.getHex()),this.roughness!==void 0&&(n.roughness=this.roughness),this.metalness!==void 0&&(n.metalness=this.metalness),this.sheen!==void 0&&(n.sheen=this.sheen),this.sheenColor&&this.sheenColor.isColor&&(n.sheenColor=this.sheenColor.getHex()),this.sheenRoughness!==void 0&&(n.sheenRoughness=this.sheenRoughness),this.emissive&&this.emissive.isColor&&(n.emissive=this.emissive.getHex()),this.emissiveIntensity!==void 0&&this.emissiveIntensity!==1&&(n.emissiveIntensity=this.emissiveIntensity),this.specular&&this.specular.isColor&&(n.specular=this.specular.getHex()),this.specularIntensity!==void 0&&(n.specularIntensity=this.specularIntensity),this.specularColor&&this.specularColor.isColor&&(n.specularColor=this.specularColor.getHex()),this.shininess!==void 0&&(n.shininess=this.shininess),this.clearcoat!==void 0&&(n.clearcoat=this.clearcoat),this.clearcoatRoughness!==void 0&&(n.clearcoatRoughness=this.clearcoatRoughness),this.clearcoatMap&&this.clearcoatMap.isTexture&&(n.clearcoatMap=this.clearcoatMap.toJSON(e).uuid),this.clearcoatRoughnessMap&&this.clearcoatRoughnessMap.isTexture&&(n.clearcoatRoughnessMap=this.clearcoatRoughnessMap.toJSON(e).uuid),this.clearcoatNormalMap&&this.clearcoatNormalMap.isTexture&&(n.clearcoatNormalMap=this.clearcoatNormalMap.toJSON(e).uuid,n.clearcoatNormalScale=this.clearcoatNormalScale.toArray()),this.sheenColorMap&&this.sheenColorMap.isTexture&&(n.sheenColorMap=this.sheenColorMap.toJSON(e).uuid),this.sheenRoughnessMap&&this.sheenRoughnessMap.isTexture&&(n.sheenRoughnessMap=this.sheenRoughnessMap.toJSON(e).uuid),this.dispersion!==void 0&&(n.dispersion=this.dispersion),this.iridescence!==void 0&&(n.iridescence=this.iridescence),this.iridescenceIOR!==void 0&&(n.iridescenceIOR=this.iridescenceIOR),this.iridescenceThicknessRange!==void 0&&(n.iridescenceThicknessRange=this.iridescenceThicknessRange),this.iridescenceMap&&this.iridescenceMap.isTexture&&(n.iridescenceMap=this.iridescenceMap.toJSON(e).uuid),this.iridescenceThicknessMap&&this.iridescenceThicknessMap.isTexture&&(n.iridescenceThicknessMap=this.iridescenceThicknessMap.toJSON(e).uuid),this.anisotropy!==void 0&&(n.anisotropy=this.anisotropy),this.anisotropyRotation!==void 0&&(n.anisotropyRotation=this.anisotropyRotation),this.anisotropyMap&&this.anisotropyMap.isTexture&&(n.anisotropyMap=this.anisotropyMap.toJSON(e).uuid),this.map&&this.map.isTexture&&(n.map=this.map.toJSON(e).uuid),this.matcap&&this.matcap.isTexture&&(n.matcap=this.matcap.toJSON(e).uuid),this.alphaMap&&this.alphaMap.isTexture&&(n.alphaMap=this.alphaMap.toJSON(e).uuid),this.lightMap&&this.lightMap.isTexture&&(n.lightMap=this.lightMap.toJSON(e).uuid,n.lightMapIntensity=this.lightMapIntensity),this.aoMap&&this.aoMap.isTexture&&(n.aoMap=this.aoMap.toJSON(e).uuid,n.aoMapIntensity=this.aoMapIntensity),this.bumpMap&&this.bumpMap.isTexture&&(n.bumpMap=this.bumpMap.toJSON(e).uuid,n.bumpScale=this.bumpScale),this.normalMap&&this.normalMap.isTexture&&(n.normalMap=this.normalMap.toJSON(e).uuid,n.normalMapType=this.normalMapType,n.normalScale=this.normalScale.toArray()),this.displacementMap&&this.displacementMap.isTexture&&(n.displacementMap=this.displacementMap.toJSON(e).uuid,n.displacementScale=this.displacementScale,n.displacementBias=this.displacementBias),this.roughnessMap&&this.roughnessMap.isTexture&&(n.roughnessMap=this.roughnessMap.toJSON(e).uuid),this.metalnessMap&&this.metalnessMap.isTexture&&(n.metalnessMap=this.metalnessMap.toJSON(e).uuid),this.emissiveMap&&this.emissiveMap.isTexture&&(n.emissiveMap=this.emissiveMap.toJSON(e).uuid),this.specularMap&&this.specularMap.isTexture&&(n.specularMap=this.specularMap.toJSON(e).uuid),this.specularIntensityMap&&this.specularIntensityMap.isTexture&&(n.specularIntensityMap=this.specularIntensityMap.toJSON(e).uuid),this.specularColorMap&&this.specularColorMap.isTexture&&(n.specularColorMap=this.specularColorMap.toJSON(e).uuid),this.envMap&&this.envMap.isTexture&&(n.envMap=this.envMap.toJSON(e).uuid,this.combine!==void 0&&(n.combine=this.combine)),this.envMapRotation!==void 0&&(n.envMapRotation=this.envMapRotation.toArray()),this.envMapIntensity!==void 0&&(n.envMapIntensity=this.envMapIntensity),this.reflectivity!==void 0&&(n.reflectivity=this.reflectivity),this.refractionRatio!==void 0&&(n.refractionRatio=this.refractionRatio),this.gradientMap&&this.gradientMap.isTexture&&(n.gradientMap=this.gradientMap.toJSON(e).uuid),this.transmission!==void 0&&(n.transmission=this.transmission),this.transmissionMap&&this.transmissionMap.isTexture&&(n.transmissionMap=this.transmissionMap.toJSON(e).uuid),this.thickness!==void 0&&(n.thickness=this.thickness),this.thicknessMap&&this.thicknessMap.isTexture&&(n.thicknessMap=this.thicknessMap.toJSON(e).uuid),this.attenuationDistance!==void 0&&this.attenuationDistance!==1/0&&(n.attenuationDistance=this.attenuationDistance),this.attenuationColor!==void 0&&(n.attenuationColor=this.attenuationColor.getHex()),this.size!==void 0&&(n.size=this.size),this.shadowSide!==null&&(n.shadowSide=this.shadowSide),this.sizeAttenuation!==void 0&&(n.sizeAttenuation=this.sizeAttenuation),this.blending!==1&&(n.blending=this.blending),this.side!==0&&(n.side=this.side),this.vertexColors===!0&&(n.vertexColors=!0),this.opacity<1&&(n.opacity=this.opacity),this.transparent===!0&&(n.transparent=!0),this.blendSrc!==204&&(n.blendSrc=this.blendSrc),this.blendDst!==205&&(n.blendDst=this.blendDst),this.blendEquation!==100&&(n.blendEquation=this.blendEquation),this.blendSrcAlpha!==null&&(n.blendSrcAlpha=this.blendSrcAlpha),this.blendDstAlpha!==null&&(n.blendDstAlpha=this.blendDstAlpha),this.blendEquationAlpha!==null&&(n.blendEquationAlpha=this.blendEquationAlpha),this.blendColor&&this.blendColor.isColor&&(n.blendColor=this.blendColor.getHex()),this.blendAlpha!==0&&(n.blendAlpha=this.blendAlpha),this.depthFunc!==3&&(n.depthFunc=this.depthFunc),this.depthTest===!1&&(n.depthTest=this.depthTest),this.depthWrite===!1&&(n.depthWrite=this.depthWrite),this.colorWrite===!1&&(n.colorWrite=this.colorWrite),this.stencilWriteMask!==255&&(n.stencilWriteMask=this.stencilWriteMask),this.stencilFunc!==519&&(n.stencilFunc=this.stencilFunc),this.stencilRef!==0&&(n.stencilRef=this.stencilRef),this.stencilFuncMask!==255&&(n.stencilFuncMask=this.stencilFuncMask),this.stencilFail!==Gr&&(n.stencilFail=this.stencilFail),this.stencilZFail!==Gr&&(n.stencilZFail=this.stencilZFail),this.stencilZPass!==Gr&&(n.stencilZPass=this.stencilZPass),this.stencilWrite===!0&&(n.stencilWrite=this.stencilWrite),this.rotation!==void 0&&this.rotation!==0&&(n.rotation=this.rotation),this.polygonOffset===!0&&(n.polygonOffset=!0),this.polygonOffsetFactor!==0&&(n.polygonOffsetFactor=this.polygonOffsetFactor),this.polygonOffsetUnits!==0&&(n.polygonOffsetUnits=this.polygonOffsetUnits),this.linewidth!==void 0&&this.linewidth!==1&&(n.linewidth=this.linewidth),this.dashSize!==void 0&&(n.dashSize=this.dashSize),this.gapSize!==void 0&&(n.gapSize=this.gapSize),this.scale!==void 0&&(n.scale=this.scale),this.dithering===!0&&(n.dithering=!0),this.alphaTest>0&&(n.alphaTest=this.alphaTest),this.alphaHash===!0&&(n.alphaHash=!0),this.alphaToCoverage===!0&&(n.alphaToCoverage=!0),this.premultipliedAlpha===!0&&(n.premultipliedAlpha=!0),this.forceSinglePass===!0&&(n.forceSinglePass=!0),this.wireframe===!0&&(n.wireframe=!0),this.wireframeLinewidth>1&&(n.wireframeLinewidth=this.wireframeLinewidth),this.wireframeLinecap!=="round"&&(n.wireframeLinecap=this.wireframeLinecap),this.wireframeLinejoin!=="round"&&(n.wireframeLinejoin=this.wireframeLinejoin),this.flatShading===!0&&(n.flatShading=!0),this.visible===!1&&(n.visible=!1),this.toneMapped===!1&&(n.toneMapped=!1),this.fog===!1&&(n.fog=!1),Object.keys(this.userData).length>0&&(n.userData=this.userData),t){let s=i(e.textures),a=i(e.images);s.length>0&&(n.textures=s),a.length>0&&(n.images=a)}return n}clone(){return new this.constructor().copy(this)}copy(e){this.name=e.name,this.blending=e.blending,this.side=e.side,this.vertexColors=e.vertexColors,this.opacity=e.opacity,this.transparent=e.transparent,this.blendSrc=e.blendSrc,this.blendDst=e.blendDst,this.blendEquation=e.blendEquation,this.blendSrcAlpha=e.blendSrcAlpha,this.blendDstAlpha=e.blendDstAlpha,this.blendEquationAlpha=e.blendEquationAlpha,this.blendColor.copy(e.blendColor),this.blendAlpha=e.blendAlpha,this.depthFunc=e.depthFunc,this.depthTest=e.depthTest,this.depthWrite=e.depthWrite,this.stencilWriteMask=e.stencilWriteMask,this.stencilFunc=e.stencilFunc,this.stencilRef=e.stencilRef,this.stencilFuncMask=e.stencilFuncMask,this.stencilFail=e.stencilFail,this.stencilZFail=e.stencilZFail,this.stencilZPass=e.stencilZPass,this.stencilWrite=e.stencilWrite;let t=e.clippingPlanes,n=null;if(t!==null){let i=t.length;n=new Array(i);for(let s=0;s!==i;++s)n[s]=t[s].clone()}return this.clippingPlanes=n,this.clipIntersection=e.clipIntersection,this.clipShadows=e.clipShadows,this.shadowSide=e.shadowSide,this.colorWrite=e.colorWrite,this.precision=e.precision,this.polygonOffset=e.polygonOffset,this.polygonOffsetFactor=e.polygonOffsetFactor,this.polygonOffsetUnits=e.polygonOffsetUnits,this.dithering=e.dithering,this.alphaTest=e.alphaTest,this.alphaHash=e.alphaHash,this.alphaToCoverage=e.alphaToCoverage,this.premultipliedAlpha=e.premultipliedAlpha,this.forceSinglePass=e.forceSinglePass,this.visible=e.visible,this.toneMapped=e.toneMapped,this.userData=JSON.parse(JSON.stringify(e.userData)),this}dispose(){this.dispatchEvent({type:"dispose"})}set needsUpdate(e){e===!0&&this.version++}},Lt=class extends zn{constructor(e){super(),this.isMeshBasicMaterial=!0,this.type="MeshBasicMaterial",this.color=new we(16777215),this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.specularMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new pn,this.combine=0,this.reflectivity=1,this.refractionRatio=.98,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.specularMap=e.specularMap,this.alphaMap=e.alphaMap,this.envMap=e.envMap,this.envMapRotation.copy(e.envMapRotation),this.combine=e.combine,this.reflectivity=e.reflectivity,this.refractionRatio=e.refractionRatio,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.fog=e.fog,this}},Wv=Qm();function Qm(){let r=new ArrayBuffer(4),e=new Float32Array(r),t=new Uint32Array(r),n=new Uint32Array(512),i=new Uint32Array(512);for(let l=0;l<256;++l){let c=l-127;c<-27?(n[l]=0,n[256|l]=32768,i[l]=24,i[256|l]=24):c<-14?(n[l]=1024>>-c-14,n[256|l]=1024>>-c-14|32768,i[l]=-c-1,i[256|l]=-c-1):c<=15?(n[l]=c+15<<10,n[256|l]=c+15<<10|32768,i[l]=13,i[256|l]=13):c<128?(n[l]=31744,n[256|l]=64512,i[l]=24,i[256|l]=24):(n[l]=31744,n[256|l]=64512,i[l]=13,i[256|l]=13)}let s=new Uint32Array(2048),a=new Uint32Array(64),o=new Uint32Array(64);for(let l=1;l<1024;++l){let c=l<<13,h=0;for(;!(8388608&c);)c<<=1,h-=8388608;c&=-8388609,h+=947912704,s[l]=c|h}for(let l=1024;l<2048;++l)s[l]=939524096+(l-1024<<13);for(let l=1;l<31;++l)a[l]=l<<23;a[31]=1199570944,a[32]=2147483648;for(let l=33;l<63;++l)a[l]=2147483648+(l-32<<23);a[63]=3347054592;for(let l=1;l<64;++l)l!==32&&(o[l]=1024);return{floatView:e,uint32View:t,baseTable:n,shiftTable:i,mantissaTable:s,exponentTable:a,offsetTable:o}}var Yt=new b,Ro=new ue,e0=0,nt=class{constructor(e,t,n=!1){if(Array.isArray(e))throw new TypeError("THREE.BufferAttribute: array should be a Typed Array.");this.isBufferAttribute=!0,Object.defineProperty(this,"id",{value:e0++}),this.name="",this.array=e,this.itemSize=t,this.count=e!==void 0?e.length/t:0,this.normalized=n,this.usage=$o,this.updateRanges=[],this.gpuType=oi,this.version=0}onUploadCallback(){}set needsUpdate(e){e===!0&&this.version++}setUsage(e){return this.usage=e,this}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}copy(e){return this.name=e.name,this.array=new e.array.constructor(e.array),this.itemSize=e.itemSize,this.count=e.count,this.normalized=e.normalized,this.usage=e.usage,this.gpuType=e.gpuType,this}copyAt(e,t,n){e*=this.itemSize,n*=t.itemSize;for(let i=0,s=this.itemSize;i<s;i++)this.array[e+i]=t.array[n+i];return this}copyArray(e){return this.array.set(e),this}applyMatrix3(e){if(this.itemSize===2)for(let t=0,n=this.count;t<n;t++)Ro.fromBufferAttribute(this,t),Ro.applyMatrix3(e),this.setXY(t,Ro.x,Ro.y);else if(this.itemSize===3)for(let t=0,n=this.count;t<n;t++)Yt.fromBufferAttribute(this,t),Yt.applyMatrix3(e),this.setXYZ(t,Yt.x,Yt.y,Yt.z);return this}applyMatrix4(e){for(let t=0,n=this.count;t<n;t++)Yt.fromBufferAttribute(this,t),Yt.applyMatrix4(e),this.setXYZ(t,Yt.x,Yt.y,Yt.z);return this}applyNormalMatrix(e){for(let t=0,n=this.count;t<n;t++)Yt.fromBufferAttribute(this,t),Yt.applyNormalMatrix(e),this.setXYZ(t,Yt.x,Yt.y,Yt.z);return this}transformDirection(e){for(let t=0,n=this.count;t<n;t++)Yt.fromBufferAttribute(this,t),Yt.transformDirection(e),this.setXYZ(t,Yt.x,Yt.y,Yt.z);return this}set(e,t=0){return this.array.set(e,t),this}getComponent(e,t){let n=this.array[e*this.itemSize+t];return this.normalized&&(n=gi(n,this.array)),n}setComponent(e,t,n){return this.normalized&&(n=Mt(n,this.array)),this.array[e*this.itemSize+t]=n,this}getX(e){let t=this.array[e*this.itemSize];return this.normalized&&(t=gi(t,this.array)),t}setX(e,t){return this.normalized&&(t=Mt(t,this.array)),this.array[e*this.itemSize]=t,this}getY(e){let t=this.array[e*this.itemSize+1];return this.normalized&&(t=gi(t,this.array)),t}setY(e,t){return this.normalized&&(t=Mt(t,this.array)),this.array[e*this.itemSize+1]=t,this}getZ(e){let t=this.array[e*this.itemSize+2];return this.normalized&&(t=gi(t,this.array)),t}setZ(e,t){return this.normalized&&(t=Mt(t,this.array)),this.array[e*this.itemSize+2]=t,this}getW(e){let t=this.array[e*this.itemSize+3];return this.normalized&&(t=gi(t,this.array)),t}setW(e,t){return this.normalized&&(t=Mt(t,this.array)),this.array[e*this.itemSize+3]=t,this}setXY(e,t,n){return e*=this.itemSize,this.normalized&&(t=Mt(t,this.array),n=Mt(n,this.array)),this.array[e+0]=t,this.array[e+1]=n,this}setXYZ(e,t,n,i){return e*=this.itemSize,this.normalized&&(t=Mt(t,this.array),n=Mt(n,this.array),i=Mt(i,this.array)),this.array[e+0]=t,this.array[e+1]=n,this.array[e+2]=i,this}setXYZW(e,t,n,i,s){return e*=this.itemSize,this.normalized&&(t=Mt(t,this.array),n=Mt(n,this.array),i=Mt(i,this.array),s=Mt(s,this.array)),this.array[e+0]=t,this.array[e+1]=n,this.array[e+2]=i,this.array[e+3]=s,this}onUpload(e){return this.onUploadCallback=e,this}clone(){return new this.constructor(this.array,this.itemSize).copy(this)}toJSON(){let e={itemSize:this.itemSize,type:this.array.constructor.name,array:Array.from(this.array),normalized:this.normalized};return this.name!==""&&(e.name=this.name),this.usage!==$o&&(e.usage=this.usage),e}};var Ra=class extends nt{constructor(e,t,n){super(new Uint16Array(e),t,n)}};var Ca=class extends nt{constructor(e,t,n){super(new Uint32Array(e),t,n)}};var Ye=class extends nt{constructor(e,t,n){super(new Float32Array(e),t,n)}},t0=0,ri=new Ne,Xc=new Ut,Ts=new b,Yn=new Pn,ma=new Pn,ln=new b,pt=class r extends sr{constructor(){super(),this.isBufferGeometry=!0,Object.defineProperty(this,"id",{value:t0++}),this.uuid=si(),this.name="",this.type="BufferGeometry",this.index=null,this.indirect=null,this.attributes={},this.morphAttributes={},this.morphTargetsRelative=!1,this.groups=[],this.boundingBox=null,this.boundingSphere=null,this.drawRange={start:0,count:1/0},this.userData={}}getIndex(){return this.index}setIndex(e){return Array.isArray(e)?this.index=new(lu(e)?Ca:Ra)(e,1):this.index=e,this}setIndirect(e){return this.indirect=e,this}getIndirect(){return this.indirect}getAttribute(e){return this.attributes[e]}setAttribute(e,t){return this.attributes[e]=t,this}deleteAttribute(e){return delete this.attributes[e],this}hasAttribute(e){return this.attributes[e]!==void 0}addGroup(e,t,n=0){this.groups.push({start:e,count:t,materialIndex:n})}clearGroups(){this.groups=[]}setDrawRange(e,t){this.drawRange.start=e,this.drawRange.count=t}applyMatrix4(e){let t=this.attributes.position;t!==void 0&&(t.applyMatrix4(e),t.needsUpdate=!0);let n=this.attributes.normal;if(n!==void 0){let s=new it().getNormalMatrix(e);n.applyNormalMatrix(s),n.needsUpdate=!0}let i=this.attributes.tangent;return i!==void 0&&(i.transformDirection(e),i.needsUpdate=!0),this.boundingBox!==null&&this.computeBoundingBox(),this.boundingSphere!==null&&this.computeBoundingSphere(),this}applyQuaternion(e){return ri.makeRotationFromQuaternion(e),this.applyMatrix4(ri),this}rotateX(e){return ri.makeRotationX(e),this.applyMatrix4(ri),this}rotateY(e){return ri.makeRotationY(e),this.applyMatrix4(ri),this}rotateZ(e){return ri.makeRotationZ(e),this.applyMatrix4(ri),this}translate(e,t,n){return ri.makeTranslation(e,t,n),this.applyMatrix4(ri),this}scale(e,t,n){return ri.makeScale(e,t,n),this.applyMatrix4(ri),this}lookAt(e){return Xc.lookAt(e),Xc.updateMatrix(),this.applyMatrix4(Xc.matrix),this}center(){return this.computeBoundingBox(),this.boundingBox.getCenter(Ts).negate(),this.translate(Ts.x,Ts.y,Ts.z),this}setFromPoints(e){let t=this.getAttribute("position");if(t===void 0){let n=[];for(let i=0,s=e.length;i<s;i++){let a=e[i];n.push(a.x,a.y,a.z||0)}this.setAttribute("position",new Ye(n,3))}else{let n=Math.min(e.length,t.count);for(let i=0;i<n;i++){let s=e[i];t.setXYZ(i,s.x,s.y,s.z||0)}e.length>t.count&&console.warn("THREE.BufferGeometry: Buffer size too small for points data. Use .dispose() and create a new geometry."),t.needsUpdate=!0}return this}computeBoundingBox(){this.boundingBox===null&&(this.boundingBox=new Pn);let e=this.attributes.position,t=this.morphAttributes.position;if(e&&e.isGLBufferAttribute)return console.error("THREE.BufferGeometry.computeBoundingBox(): GLBufferAttribute requires a manual bounding box.",this),void this.boundingBox.set(new b(-1/0,-1/0,-1/0),new b(1/0,1/0,1/0));if(e!==void 0){if(this.boundingBox.setFromBufferAttribute(e),t)for(let n=0,i=t.length;n<i;n++){let s=t[n];Yn.setFromBufferAttribute(s),this.morphTargetsRelative?(ln.addVectors(this.boundingBox.min,Yn.min),this.boundingBox.expandByPoint(ln),ln.addVectors(this.boundingBox.max,Yn.max),this.boundingBox.expandByPoint(ln)):(this.boundingBox.expandByPoint(Yn.min),this.boundingBox.expandByPoint(Yn.max))}}else this.boundingBox.makeEmpty();(isNaN(this.boundingBox.min.x)||isNaN(this.boundingBox.min.y)||isNaN(this.boundingBox.min.z))&&console.error('THREE.BufferGeometry.computeBoundingBox(): Computed min/max have NaN values. The "position" attribute is likely to have NaN values.',this)}computeBoundingSphere(){this.boundingSphere===null&&(this.boundingSphere=new Ln);let e=this.attributes.position,t=this.morphAttributes.position;if(e&&e.isGLBufferAttribute)return console.error("THREE.BufferGeometry.computeBoundingSphere(): GLBufferAttribute requires a manual bounding sphere.",this),void this.boundingSphere.set(new b,1/0);if(e){let n=this.boundingSphere.center;if(Yn.setFromBufferAttribute(e),t)for(let s=0,a=t.length;s<a;s++){let o=t[s];ma.setFromBufferAttribute(o),this.morphTargetsRelative?(ln.addVectors(Yn.min,ma.min),Yn.expandByPoint(ln),ln.addVectors(Yn.max,ma.max),Yn.expandByPoint(ln)):(Yn.expandByPoint(ma.min),Yn.expandByPoint(ma.max))}Yn.getCenter(n);let i=0;for(let s=0,a=e.count;s<a;s++)ln.fromBufferAttribute(e,s),i=Math.max(i,n.distanceToSquared(ln));if(t)for(let s=0,a=t.length;s<a;s++){let o=t[s],l=this.morphTargetsRelative;for(let c=0,h=o.count;c<h;c++)ln.fromBufferAttribute(o,c),l&&(Ts.fromBufferAttribute(e,c),ln.add(Ts)),i=Math.max(i,n.distanceToSquared(ln))}this.boundingSphere.radius=Math.sqrt(i),isNaN(this.boundingSphere.radius)&&console.error('THREE.BufferGeometry.computeBoundingSphere(): Computed radius is NaN. The "position" attribute is likely to have NaN values.',this)}}computeTangents(){let e=this.index,t=this.attributes;if(e===null||t.position===void 0||t.normal===void 0||t.uv===void 0)return void console.error("THREE.BufferGeometry: .computeTangents() failed. Missing required attributes (index, position, normal or uv)");let n=t.position,i=t.normal,s=t.uv;this.hasAttribute("tangent")===!1&&this.setAttribute("tangent",new nt(new Float32Array(4*n.count),4));let a=this.getAttribute("tangent"),o=[],l=[];for(let H=0;H<n.count;H++)o[H]=new b,l[H]=new b;let c=new b,h=new b,u=new b,d=new ue,p=new ue,f=new ue,g=new b,m=new b;function v(H,N,$){c.fromBufferAttribute(n,H),h.fromBufferAttribute(n,N),u.fromBufferAttribute(n,$),d.fromBufferAttribute(s,H),p.fromBufferAttribute(s,N),f.fromBufferAttribute(s,$),h.sub(c),u.sub(c),p.sub(d),f.sub(d);let B=1/(p.x*f.y-f.x*p.y);isFinite(B)&&(g.copy(h).multiplyScalar(f.y).addScaledVector(u,-p.y).multiplyScalar(B),m.copy(u).multiplyScalar(p.x).addScaledVector(h,-f.x).multiplyScalar(B),o[H].add(g),o[N].add(g),o[$].add(g),l[H].add(m),l[N].add(m),l[$].add(m))}let _=this.groups;_.length===0&&(_=[{start:0,count:e.count}]);for(let H=0,N=_.length;H<N;++H){let $=_[H],B=$.start;for(let U=B,te=B+$.count;U<te;U+=3)v(e.getX(U+0),e.getX(U+1),e.getX(U+2))}let y=new b,M=new b,E=new b,R=new b;function O(H){E.fromBufferAttribute(i,H),R.copy(E);let N=o[H];y.copy(N),y.sub(E.multiplyScalar(E.dot(N))).normalize(),M.crossVectors(R,N);let $=M.dot(l[H])<0?-1:1;a.setXYZW(H,y.x,y.y,y.z,$)}for(let H=0,N=_.length;H<N;++H){let $=_[H],B=$.start;for(let U=B,te=B+$.count;U<te;U+=3)O(e.getX(U+0)),O(e.getX(U+1)),O(e.getX(U+2))}}computeVertexNormals(){let e=this.index,t=this.getAttribute("position");if(t!==void 0){let n=this.getAttribute("normal");if(n===void 0)n=new nt(new Float32Array(3*t.count),3),this.setAttribute("normal",n);else for(let d=0,p=n.count;d<p;d++)n.setXYZ(d,0,0,0);let i=new b,s=new b,a=new b,o=new b,l=new b,c=new b,h=new b,u=new b;if(e)for(let d=0,p=e.count;d<p;d+=3){let f=e.getX(d+0),g=e.getX(d+1),m=e.getX(d+2);i.fromBufferAttribute(t,f),s.fromBufferAttribute(t,g),a.fromBufferAttribute(t,m),h.subVectors(a,s),u.subVectors(i,s),h.cross(u),o.fromBufferAttribute(n,f),l.fromBufferAttribute(n,g),c.fromBufferAttribute(n,m),o.add(h),l.add(h),c.add(h),n.setXYZ(f,o.x,o.y,o.z),n.setXYZ(g,l.x,l.y,l.z),n.setXYZ(m,c.x,c.y,c.z)}else for(let d=0,p=t.count;d<p;d+=3)i.fromBufferAttribute(t,d+0),s.fromBufferAttribute(t,d+1),a.fromBufferAttribute(t,d+2),h.subVectors(a,s),u.subVectors(i,s),h.cross(u),n.setXYZ(d+0,h.x,h.y,h.z),n.setXYZ(d+1,h.x,h.y,h.z),n.setXYZ(d+2,h.x,h.y,h.z);this.normalizeNormals(),n.needsUpdate=!0}}normalizeNormals(){let e=this.attributes.normal;for(let t=0,n=e.count;t<n;t++)ln.fromBufferAttribute(e,t),ln.normalize(),e.setXYZ(t,ln.x,ln.y,ln.z)}toNonIndexed(){function e(o,l){let c=o.array,h=o.itemSize,u=o.normalized,d=new c.constructor(l.length*h),p=0,f=0;for(let g=0,m=l.length;g<m;g++){p=o.isInterleavedBufferAttribute?l[g]*o.data.stride+o.offset:l[g]*h;for(let v=0;v<h;v++)d[f++]=c[p++]}return new nt(d,h,u)}if(this.index===null)return console.warn("THREE.BufferGeometry.toNonIndexed(): BufferGeometry is already non-indexed."),this;let t=new r,n=this.index.array,i=this.attributes;for(let o in i){let l=e(i[o],n);t.setAttribute(o,l)}let s=this.morphAttributes;for(let o in s){let l=[],c=s[o];for(let h=0,u=c.length;h<u;h++){let d=e(c[h],n);l.push(d)}t.morphAttributes[o]=l}t.morphTargetsRelative=this.morphTargetsRelative;let a=this.groups;for(let o=0,l=a.length;o<l;o++){let c=a[o];t.addGroup(c.start,c.count,c.materialIndex)}return t}toJSON(){let e={metadata:{version:4.7,type:"BufferGeometry",generator:"BufferGeometry.toJSON"}};if(e.uuid=this.uuid,e.type=this.type,this.name!==""&&(e.name=this.name),Object.keys(this.userData).length>0&&(e.userData=this.userData),this.parameters!==void 0){let l=this.parameters;for(let c in l)l[c]!==void 0&&(e[c]=l[c]);return e}e.data={attributes:{}};let t=this.index;t!==null&&(e.data.index={type:t.array.constructor.name,array:Array.prototype.slice.call(t.array)});let n=this.attributes;for(let l in n){let c=n[l];e.data.attributes[l]=c.toJSON(e.data)}let i={},s=!1;for(let l in this.morphAttributes){let c=this.morphAttributes[l],h=[];for(let u=0,d=c.length;u<d;u++){let p=c[u];h.push(p.toJSON(e.data))}h.length>0&&(i[l]=h,s=!0)}s&&(e.data.morphAttributes=i,e.data.morphTargetsRelative=this.morphTargetsRelative);let a=this.groups;a.length>0&&(e.data.groups=JSON.parse(JSON.stringify(a)));let o=this.boundingSphere;return o!==null&&(e.data.boundingSphere=o.toJSON()),e}clone(){return new this.constructor().copy(this)}copy(e){this.index=null,this.attributes={},this.morphAttributes={},this.groups=[],this.boundingBox=null,this.boundingSphere=null;let t={};this.name=e.name;let n=e.index;n!==null&&this.setIndex(n.clone());let i=e.attributes;for(let c in i){let h=i[c];this.setAttribute(c,h.clone(t))}let s=e.morphAttributes;for(let c in s){let h=[],u=s[c];for(let d=0,p=u.length;d<p;d++)h.push(u[d].clone(t));this.morphAttributes[c]=h}this.morphTargetsRelative=e.morphTargetsRelative;let a=e.groups;for(let c=0,h=a.length;c<h;c++){let u=a[c];this.addGroup(u.start,u.count,u.materialIndex)}let o=e.boundingBox;o!==null&&(this.boundingBox=o.clone());let l=e.boundingSphere;return l!==null&&(this.boundingSphere=l.clone()),this.drawRange.start=e.drawRange.start,this.drawRange.count=e.drawRange.count,this.userData=e.userData,this}dispose(){this.dispatchEvent({type:"dispose"})}},Wd=new Ne,zr=new jr,Co=new Ln,Xd=new b,Io=new b,Po=new b,Lo=new b,jc=new b,Do=new b,jd=new b,No=new b,Ce=class extends Ut{constructor(e=new pt,t=new Lt){super(),this.isMesh=!0,this.type="Mesh",this.geometry=e,this.material=t,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.count=1,this.updateMorphTargets()}copy(e,t){return super.copy(e,t),e.morphTargetInfluences!==void 0&&(this.morphTargetInfluences=e.morphTargetInfluences.slice()),e.morphTargetDictionary!==void 0&&(this.morphTargetDictionary=Object.assign({},e.morphTargetDictionary)),this.material=Array.isArray(e.material)?e.material.slice():e.material,this.geometry=e.geometry,this}updateMorphTargets(){let e=this.geometry.morphAttributes,t=Object.keys(e);if(t.length>0){let n=e[t[0]];if(n!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let i=0,s=n.length;i<s;i++){let a=n[i].name||String(i);this.morphTargetInfluences.push(0),this.morphTargetDictionary[a]=i}}}}getVertexPosition(e,t){let n=this.geometry,i=n.attributes.position,s=n.morphAttributes.position,a=n.morphTargetsRelative;t.fromBufferAttribute(i,e);let o=this.morphTargetInfluences;if(s&&o){Do.set(0,0,0);for(let l=0,c=s.length;l<c;l++){let h=o[l],u=s[l];h!==0&&(jc.fromBufferAttribute(u,e),a?Do.addScaledVector(jc,h):Do.addScaledVector(jc.sub(t),h))}t.add(Do)}return t}raycast(e,t){let n=this.geometry,i=this.material,s=this.matrixWorld;if(i!==void 0){if(n.boundingSphere===null&&n.computeBoundingSphere(),Co.copy(n.boundingSphere),Co.applyMatrix4(s),zr.copy(e.ray).recast(e.near),Co.containsPoint(zr.origin)===!1&&(zr.intersectSphere(Co,Xd)===null||zr.origin.distanceToSquared(Xd)>(e.far-e.near)**2))return;Wd.copy(s).invert(),zr.copy(e.ray).applyMatrix4(Wd),n.boundingBox!==null&&zr.intersectsBox(n.boundingBox)===!1||this._computeIntersections(e,t,zr)}}_computeIntersections(e,t,n){let i,s=this.geometry,a=this.material,o=s.index,l=s.attributes.position,c=s.attributes.uv,h=s.attributes.uv1,u=s.attributes.normal,d=s.groups,p=s.drawRange;if(o!==null)if(Array.isArray(a))for(let f=0,g=d.length;f<g;f++){let m=d[f],v=a[m.materialIndex];for(let _=Math.max(m.start,p.start),y=Math.min(o.count,Math.min(m.start+m.count,p.start+p.count));_<y;_+=3)i=Uo(this,v,e,n,c,h,u,o.getX(_),o.getX(_+1),o.getX(_+2)),i&&(i.faceIndex=Math.floor(_/3),i.face.materialIndex=m.materialIndex,t.push(i))}else for(let f=Math.max(0,p.start),g=Math.min(o.count,p.start+p.count);f<g;f+=3)i=Uo(this,a,e,n,c,h,u,o.getX(f),o.getX(f+1),o.getX(f+2)),i&&(i.faceIndex=Math.floor(f/3),t.push(i));else if(l!==void 0)if(Array.isArray(a))for(let f=0,g=d.length;f<g;f++){let m=d[f],v=a[m.materialIndex];for(let _=Math.max(m.start,p.start),y=Math.min(l.count,Math.min(m.start+m.count,p.start+p.count));_<y;_+=3)i=Uo(this,v,e,n,c,h,u,_,_+1,_+2),i&&(i.faceIndex=Math.floor(_/3),i.face.materialIndex=m.materialIndex,t.push(i))}else for(let f=Math.max(0,p.start),g=Math.min(l.count,p.start+p.count);f<g;f+=3)i=Uo(this,a,e,n,c,h,u,f,f+1,f+2),i&&(i.faceIndex=Math.floor(f/3),t.push(i))}};function Uo(r,e,t,n,i,s,a,o,l,c){r.getVertexPosition(o,Io),r.getVertexPosition(l,Po),r.getVertexPosition(c,Lo);let h=(function(u,d,p,f,g,m,v,_){let y;if(y=d.side===1?f.intersectTriangle(v,m,g,!0,_):f.intersectTriangle(g,m,v,d.side===0,_),y===null)return null;No.copy(_),No.applyMatrix4(u.matrixWorld);let M=p.ray.origin.distanceTo(No);return M<p.near||M>p.far?null:{distance:M,point:No.clone(),object:u}})(r,e,t,n,Io,Po,Lo,jd);if(h){let u=new b;er.getBarycoord(jd,Io,Po,Lo,u),i&&(h.uv=er.getInterpolatedAttribute(i,o,l,c,u,new ue)),s&&(h.uv1=er.getInterpolatedAttribute(s,o,l,c,u,new ue)),a&&(h.normal=er.getInterpolatedAttribute(a,o,l,c,u,new b),h.normal.dot(n.direction)>0&&h.normal.multiplyScalar(-1));let d={a:o,b:l,c,normal:new b,materialIndex:0};er.getNormal(Io,Po,Lo,d.normal),h.face=d,h.barycoord=u}return h}var cn=class r extends pt{constructor(e=1,t=1,n=1,i=1,s=1,a=1){super(),this.type="BoxGeometry",this.parameters={width:e,height:t,depth:n,widthSegments:i,heightSegments:s,depthSegments:a};let o=this;i=Math.floor(i),s=Math.floor(s),a=Math.floor(a);let l=[],c=[],h=[],u=[],d=0,p=0;function f(g,m,v,_,y,M,E,R,O,H,N){let $=M/O,B=E/H,U=M/2,te=E/2,j=R/2,Q=O+1,J=H+1,fe=0,re=0,xe=new b;for(let Ie=0;Ie<J;Ie++){let Re=Ie*B-te;for(let De=0;De<Q;De++){let he=De*$-U;xe[g]=he*_,xe[m]=Re*y,xe[v]=j,c.push(xe.x,xe.y,xe.z),xe[g]=0,xe[m]=0,xe[v]=R>0?1:-1,h.push(xe.x,xe.y,xe.z),u.push(De/O),u.push(1-Ie/H),fe+=1}}for(let Ie=0;Ie<H;Ie++)for(let Re=0;Re<O;Re++){let De=d+Re+Q*Ie,he=d+Re+Q*(Ie+1),oe=d+(Re+1)+Q*(Ie+1),ie=d+(Re+1)+Q*Ie;l.push(De,he,ie),l.push(he,oe,ie),re+=6}o.addGroup(p,re,N),p+=re,d+=fe}f("z","y","x",-1,-1,n,t,e,a,s,0),f("z","y","x",1,-1,n,t,-e,a,s,1),f("x","z","y",1,1,e,n,t,i,a,2),f("x","z","y",1,-1,e,n,-t,i,a,3),f("x","y","z",1,-1,e,t,n,i,s,4),f("x","y","z",-1,-1,e,t,-n,i,s,5),this.setIndex(l),this.setAttribute("position",new Ye(c,3)),this.setAttribute("normal",new Ye(h,3)),this.setAttribute("uv",new Ye(u,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new r(e.width,e.height,e.depth,e.widthSegments,e.heightSegments,e.depthSegments)}};function ts(r){let e={};for(let t in r){e[t]={};for(let n in r[t]){let i=r[t][n];i&&(i.isColor||i.isMatrix3||i.isMatrix4||i.isVector2||i.isVector3||i.isVector4||i.isTexture||i.isQuaternion)?i.isRenderTargetTexture?(console.warn("UniformsUtils: Textures of render targets cannot be cloned via cloneUniforms() or mergeUniforms()."),e[t][n]=null):e[t][n]=i.clone():Array.isArray(i)?e[t][n]=i.slice():e[t][n]=i}}return e}function Sn(r){let e={};for(let t=0;t<r.length;t++){let n=ts(r[t]);for(let i in n)e[i]=n[i]}return e}function cu(r){let e=r.getRenderTarget();return e===null?r.outputColorSpace:e.isXRRenderTarget===!0?e.texture.colorSpace:dt.workingColorSpace}var mf={clone:ts,merge:Sn},zt=class extends zn{constructor(e){super(),this.isShaderMaterial=!0,this.type="ShaderMaterial",this.defines={},this.uniforms={},this.uniformsGroups=[],this.vertexShader=`void main() {
	gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
}`,this.fragmentShader=`void main() {
	gl_FragColor = vec4( 1.0, 0.0, 0.0, 1.0 );
}`,this.linewidth=1,this.wireframe=!1,this.wireframeLinewidth=1,this.fog=!1,this.lights=!1,this.clipping=!1,this.forceSinglePass=!0,this.extensions={clipCullDistance:!1,multiDraw:!1},this.defaultAttributeValues={color:[1,1,1],uv:[0,0],uv1:[0,0]},this.index0AttributeName=void 0,this.uniformsNeedUpdate=!1,this.glslVersion=null,e!==void 0&&this.setValues(e)}copy(e){return super.copy(e),this.fragmentShader=e.fragmentShader,this.vertexShader=e.vertexShader,this.uniforms=ts(e.uniforms),this.uniformsGroups=(function(t){let n=[];for(let i=0;i<t.length;i++)n.push(t[i].clone());return n})(e.uniformsGroups),this.defines=Object.assign({},e.defines),this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.fog=e.fog,this.lights=e.lights,this.clipping=e.clipping,this.extensions=Object.assign({},e.extensions),this.glslVersion=e.glslVersion,this}toJSON(e){let t=super.toJSON(e);t.glslVersion=this.glslVersion,t.uniforms={};for(let i in this.uniforms){let s=this.uniforms[i].value;s&&s.isTexture?t.uniforms[i]={type:"t",value:s.toJSON(e).uuid}:s&&s.isColor?t.uniforms[i]={type:"c",value:s.getHex()}:s&&s.isVector2?t.uniforms[i]={type:"v2",value:s.toArray()}:s&&s.isVector3?t.uniforms[i]={type:"v3",value:s.toArray()}:s&&s.isVector4?t.uniforms[i]={type:"v4",value:s.toArray()}:s&&s.isMatrix3?t.uniforms[i]={type:"m3",value:s.toArray()}:s&&s.isMatrix4?t.uniforms[i]={type:"m4",value:s.toArray()}:t.uniforms[i]={value:s}}Object.keys(this.defines).length>0&&(t.defines=this.defines),t.vertexShader=this.vertexShader,t.fragmentShader=this.fragmentShader,t.lights=this.lights,t.clipping=this.clipping;let n={};for(let i in this.extensions)this.extensions[i]===!0&&(n[i]=!0);return Object.keys(n).length>0&&(t.extensions=n),t}},Ns=class extends Ut{constructor(){super(),this.isCamera=!0,this.type="Camera",this.matrixWorldInverse=new Ne,this.projectionMatrix=new Ne,this.projectionMatrixInverse=new Ne,this.coordinateSystem=rr,this._reversedDepth=!1}get reversedDepth(){return this._reversedDepth}copy(e,t){return super.copy(e,t),this.matrixWorldInverse.copy(e.matrixWorldInverse),this.projectionMatrix.copy(e.projectionMatrix),this.projectionMatrixInverse.copy(e.projectionMatrixInverse),this.coordinateSystem=e.coordinateSystem,this}getWorldDirection(e){return super.getWorldDirection(e).negate()}updateMatrixWorld(e){super.updateMatrixWorld(e),this.matrixWorldInverse.copy(this.matrixWorld).invert()}updateWorldMatrix(e,t){super.updateWorldMatrix(e,t),this.matrixWorldInverse.copy(this.matrixWorld).invert()}clone(){return new this.constructor().copy(this)}},wr=new b,qd=new ue,Yd=new ue,Kt=class extends Ns{constructor(e=50,t=1,n=.1,i=2e3){super(),this.isPerspectiveCamera=!0,this.type="PerspectiveCamera",this.fov=e,this.zoom=1,this.near=n,this.far=i,this.focus=10,this.aspect=t,this.view=null,this.filmGauge=35,this.filmOffset=0,this.updateProjectionMatrix()}copy(e,t){return super.copy(e,t),this.fov=e.fov,this.zoom=e.zoom,this.near=e.near,this.far=e.far,this.focus=e.focus,this.aspect=e.aspect,this.view=e.view===null?null:Object.assign({},e.view),this.filmGauge=e.filmGauge,this.filmOffset=e.filmOffset,this}setFocalLength(e){let t=.5*this.getFilmHeight()/e;this.fov=2*Xr*Math.atan(t),this.updateProjectionMatrix()}getFocalLength(){let e=Math.tan(.5*Rs*this.fov);return .5*this.getFilmHeight()/e}getEffectiveFOV(){return 2*Xr*Math.atan(Math.tan(.5*Rs*this.fov)/this.zoom)}getFilmWidth(){return this.filmGauge*Math.min(this.aspect,1)}getFilmHeight(){return this.filmGauge/Math.max(this.aspect,1)}getViewBounds(e,t,n){wr.set(-1,-1,.5).applyMatrix4(this.projectionMatrixInverse),t.set(wr.x,wr.y).multiplyScalar(-e/wr.z),wr.set(1,1,.5).applyMatrix4(this.projectionMatrixInverse),n.set(wr.x,wr.y).multiplyScalar(-e/wr.z)}getViewSize(e,t){return this.getViewBounds(e,qd,Yd),t.subVectors(Yd,qd)}setViewOffset(e,t,n,i,s,a){this.aspect=e/t,this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=e,this.view.fullHeight=t,this.view.offsetX=n,this.view.offsetY=i,this.view.width=s,this.view.height=a,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){let e=this.near,t=e*Math.tan(.5*Rs*this.fov)/this.zoom,n=2*t,i=this.aspect*n,s=-.5*i,a=this.view;if(this.view!==null&&this.view.enabled){let l=a.fullWidth,c=a.fullHeight;s+=a.offsetX*i/l,t-=a.offsetY*n/c,i*=a.width/l,n*=a.height/c}let o=this.filmOffset;o!==0&&(s+=e*o/this.getFilmWidth()),this.projectionMatrix.makePerspective(s,s+i,t,t-n,e,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(e){let t=super.toJSON(e);return t.object.fov=this.fov,t.object.zoom=this.zoom,t.object.near=this.near,t.object.far=this.far,t.object.focus=this.focus,t.object.aspect=this.aspect,this.view!==null&&(t.object.view=Object.assign({},this.view)),t.object.filmGauge=this.filmGauge,t.object.filmOffset=this.filmOffset,t}},Es=-90,tl=class extends Ut{constructor(e,t,n){super(),this.type="CubeCamera",this.renderTarget=n,this.coordinateSystem=null,this.activeMipmapLevel=0;let i=new Kt(Es,1,e,t);i.layers=this.layers,this.add(i);let s=new Kt(Es,1,e,t);s.layers=this.layers,this.add(s);let a=new Kt(Es,1,e,t);a.layers=this.layers,this.add(a);let o=new Kt(Es,1,e,t);o.layers=this.layers,this.add(o);let l=new Kt(Es,1,e,t);l.layers=this.layers,this.add(l);let c=new Kt(Es,1,e,t);c.layers=this.layers,this.add(c)}updateCoordinateSystem(){let e=this.coordinateSystem,t=this.children.concat(),[n,i,s,a,o,l]=t;for(let c of t)this.remove(c);if(e===rr)n.up.set(0,1,0),n.lookAt(1,0,0),i.up.set(0,1,0),i.lookAt(-1,0,0),s.up.set(0,0,-1),s.lookAt(0,1,0),a.up.set(0,0,1),a.lookAt(0,-1,0),o.up.set(0,1,0),o.lookAt(0,0,1),l.up.set(0,1,0),l.lookAt(0,0,-1);else{if(e!==Ea)throw new Error("THREE.CubeCamera.updateCoordinateSystem(): Invalid coordinate system: "+e);n.up.set(0,-1,0),n.lookAt(-1,0,0),i.up.set(0,-1,0),i.lookAt(1,0,0),s.up.set(0,0,1),s.lookAt(0,1,0),a.up.set(0,0,-1),a.lookAt(0,-1,0),o.up.set(0,-1,0),o.lookAt(0,0,1),l.up.set(0,-1,0),l.lookAt(0,0,-1)}for(let c of t)this.add(c),c.updateMatrixWorld()}update(e,t){this.parent===null&&this.updateMatrixWorld();let{renderTarget:n,activeMipmapLevel:i}=this;this.coordinateSystem!==e.coordinateSystem&&(this.coordinateSystem=e.coordinateSystem,this.updateCoordinateSystem());let[s,a,o,l,c,h]=this.children,u=e.getRenderTarget(),d=e.getActiveCubeFace(),p=e.getActiveMipmapLevel(),f=e.xr.enabled;e.xr.enabled=!1;let g=n.texture.generateMipmaps;n.texture.generateMipmaps=!1,e.setRenderTarget(n,0,i),e.render(t,s),e.setRenderTarget(n,1,i),e.render(t,a),e.setRenderTarget(n,2,i),e.render(t,o),e.setRenderTarget(n,3,i),e.render(t,l),e.setRenderTarget(n,4,i),e.render(t,c),n.texture.generateMipmaps=g,e.setRenderTarget(n,5,i),e.render(t,h),e.setRenderTarget(u,d,p),e.xr.enabled=f,n.texture.needsPMREMUpdate=!0}},Ia=class extends Qt{constructor(e=[],t=301,n,i,s,a,o,l,c,h){super(e,t,n,i,s,a,o,l,c,h),this.isCubeTexture=!0,this.flipY=!1}get images(){return this.image}set images(e){this.image=e}},nl=class extends kn{constructor(e=1,t={}){super(e,e,t),this.isWebGLCubeRenderTarget=!0;let n={width:e,height:e,depth:1},i=[n,n,n,n,n,n];this.texture=new Ia(i),this._setTextureOptions(t),this.texture.isRenderTargetTexture=!0}fromEquirectangularTexture(e,t){this.texture.type=t.type,this.texture.colorSpace=t.colorSpace,this.texture.generateMipmaps=t.generateMipmaps,this.texture.minFilter=t.minFilter,this.texture.magFilter=t.magFilter;let n={uniforms:{tEquirect:{value:null}},vertexShader:`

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
			`},i=new cn(5,5,5),s=new zt({name:"CubemapFromEquirect",uniforms:ts(n.uniforms),vertexShader:n.vertexShader,fragmentShader:n.fragmentShader,side:1,blending:0});s.uniforms.tEquirect.value=t;let a=new Ce(i,s),o=t.minFilter;return t.minFilter===Fi&&(t.minFilter=Bn),new tl(1,10,this).update(e,a),t.minFilter=o,a.geometry.dispose(),a.material.dispose(),this}clear(e,t=!0,n=!0,i=!0){let s=e.getRenderTarget();for(let a=0;a<6;a++)e.setRenderTarget(this,a),e.clear(t,n,i);e.setRenderTarget(s)}},Gt=class extends Ut{constructor(){super(),this.isGroup=!0,this.type="Group"}},n0={type:"move"},Us=class{constructor(){this._targetRay=null,this._grip=null,this._hand=null}getHandSpace(){return this._hand===null&&(this._hand=new Gt,this._hand.matrixAutoUpdate=!1,this._hand.visible=!1,this._hand.joints={},this._hand.inputState={pinching:!1}),this._hand}getTargetRaySpace(){return this._targetRay===null&&(this._targetRay=new Gt,this._targetRay.matrixAutoUpdate=!1,this._targetRay.visible=!1,this._targetRay.hasLinearVelocity=!1,this._targetRay.linearVelocity=new b,this._targetRay.hasAngularVelocity=!1,this._targetRay.angularVelocity=new b),this._targetRay}getGripSpace(){return this._grip===null&&(this._grip=new Gt,this._grip.matrixAutoUpdate=!1,this._grip.visible=!1,this._grip.hasLinearVelocity=!1,this._grip.linearVelocity=new b,this._grip.hasAngularVelocity=!1,this._grip.angularVelocity=new b),this._grip}dispatchEvent(e){return this._targetRay!==null&&this._targetRay.dispatchEvent(e),this._grip!==null&&this._grip.dispatchEvent(e),this._hand!==null&&this._hand.dispatchEvent(e),this}connect(e){if(e&&e.hand){let t=this._hand;if(t)for(let n of e.hand.values())this._getHandJoint(t,n)}return this.dispatchEvent({type:"connected",data:e}),this}disconnect(e){return this.dispatchEvent({type:"disconnected",data:e}),this._targetRay!==null&&(this._targetRay.visible=!1),this._grip!==null&&(this._grip.visible=!1),this._hand!==null&&(this._hand.visible=!1),this}update(e,t,n){let i=null,s=null,a=null,o=this._targetRay,l=this._grip,c=this._hand;if(e&&t.session.visibilityState!=="visible-blurred"){if(c&&e.hand){a=!0;for(let g of e.hand.values()){let m=t.getJointPose(g,n),v=this._getHandJoint(c,g);m!==null&&(v.matrix.fromArray(m.transform.matrix),v.matrix.decompose(v.position,v.rotation,v.scale),v.matrixWorldNeedsUpdate=!0,v.jointRadius=m.radius),v.visible=m!==null}let h=c.joints["index-finger-tip"],u=c.joints["thumb-tip"],d=h.position.distanceTo(u.position),p=.02,f=.005;c.inputState.pinching&&d>p+f?(c.inputState.pinching=!1,this.dispatchEvent({type:"pinchend",handedness:e.handedness,target:this})):!c.inputState.pinching&&d<=p-f&&(c.inputState.pinching=!0,this.dispatchEvent({type:"pinchstart",handedness:e.handedness,target:this}))}else l!==null&&e.gripSpace&&(s=t.getPose(e.gripSpace,n),s!==null&&(l.matrix.fromArray(s.transform.matrix),l.matrix.decompose(l.position,l.rotation,l.scale),l.matrixWorldNeedsUpdate=!0,s.linearVelocity?(l.hasLinearVelocity=!0,l.linearVelocity.copy(s.linearVelocity)):l.hasLinearVelocity=!1,s.angularVelocity?(l.hasAngularVelocity=!0,l.angularVelocity.copy(s.angularVelocity)):l.hasAngularVelocity=!1));o!==null&&(i=t.getPose(e.targetRaySpace,n),i===null&&s!==null&&(i=s),i!==null&&(o.matrix.fromArray(i.transform.matrix),o.matrix.decompose(o.position,o.rotation,o.scale),o.matrixWorldNeedsUpdate=!0,i.linearVelocity?(o.hasLinearVelocity=!0,o.linearVelocity.copy(i.linearVelocity)):o.hasLinearVelocity=!1,i.angularVelocity?(o.hasAngularVelocity=!0,o.angularVelocity.copy(i.angularVelocity)):o.hasAngularVelocity=!1,this.dispatchEvent(n0)))}return o!==null&&(o.visible=i!==null),l!==null&&(l.visible=s!==null),c!==null&&(c.visible=a!==null),this}_getHandJoint(e,t){if(e.joints[t.jointName]===void 0){let n=new Gt;n.matrixAutoUpdate=!1,n.visible=!1,e.joints[t.jointName]=n,e.add(n)}return e.joints[t.jointName]}};var Rr=class extends Ut{constructor(){super(),this.isScene=!0,this.type="Scene",this.background=null,this.environment=null,this.fog=null,this.backgroundBlurriness=0,this.backgroundIntensity=1,this.backgroundRotation=new pn,this.environmentIntensity=1,this.environmentRotation=new pn,this.overrideMaterial=null,typeof __THREE_DEVTOOLS__!="undefined"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}copy(e,t){return super.copy(e,t),e.background!==null&&(this.background=e.background.clone()),e.environment!==null&&(this.environment=e.environment.clone()),e.fog!==null&&(this.fog=e.fog.clone()),this.backgroundBlurriness=e.backgroundBlurriness,this.backgroundIntensity=e.backgroundIntensity,this.backgroundRotation.copy(e.backgroundRotation),this.environmentIntensity=e.environmentIntensity,this.environmentRotation.copy(e.environmentRotation),e.overrideMaterial!==null&&(this.overrideMaterial=e.overrideMaterial.clone()),this.matrixAutoUpdate=e.matrixAutoUpdate,this}toJSON(e){let t=super.toJSON(e);return this.fog!==null&&(t.object.fog=this.fog.toJSON()),this.backgroundBlurriness>0&&(t.object.backgroundBlurriness=this.backgroundBlurriness),this.backgroundIntensity!==1&&(t.object.backgroundIntensity=this.backgroundIntensity),t.object.backgroundRotation=this.backgroundRotation.toArray(),this.environmentIntensity!==1&&(t.object.environmentIntensity=this.environmentIntensity),t.object.environmentRotation=this.environmentRotation.toArray(),t}},Os=class{constructor(e,t){this.isInterleavedBuffer=!0,this.array=e,this.stride=t,this.count=e!==void 0?e.length/t:0,this.usage=$o,this.updateRanges=[],this.version=0,this.uuid=si()}onUploadCallback(){}set needsUpdate(e){e===!0&&this.version++}setUsage(e){return this.usage=e,this}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}copy(e){return this.array=new e.array.constructor(e.array),this.count=e.count,this.stride=e.stride,this.usage=e.usage,this}copyAt(e,t,n){e*=this.stride,n*=t.stride;for(let i=0,s=this.stride;i<s;i++)this.array[e+i]=t.array[n+i];return this}set(e,t=0){return this.array.set(e,t),this}clone(e){e.arrayBuffers===void 0&&(e.arrayBuffers={}),this.array.buffer._uuid===void 0&&(this.array.buffer._uuid=si()),e.arrayBuffers[this.array.buffer._uuid]===void 0&&(e.arrayBuffers[this.array.buffer._uuid]=this.array.slice(0).buffer);let t=new this.array.constructor(e.arrayBuffers[this.array.buffer._uuid]),n=new this.constructor(t,this.stride);return n.setUsage(this.usage),n}onUpload(e){return this.onUploadCallback=e,this}toJSON(e){return e.arrayBuffers===void 0&&(e.arrayBuffers={}),this.array.buffer._uuid===void 0&&(this.array.buffer._uuid=si()),e.arrayBuffers[this.array.buffer._uuid]===void 0&&(e.arrayBuffers[this.array.buffer._uuid]=Array.from(new Uint32Array(this.array.buffer))),{uuid:this.uuid,buffer:this.array.buffer._uuid,type:this.array.constructor.name,stride:this.stride}}},In=new b,Fs=class r{constructor(e,t,n,i=!1){this.isInterleavedBufferAttribute=!0,this.name="",this.data=e,this.itemSize=t,this.offset=n,this.normalized=i}get count(){return this.data.count}get array(){return this.data.array}set needsUpdate(e){this.data.needsUpdate=e}applyMatrix4(e){for(let t=0,n=this.data.count;t<n;t++)In.fromBufferAttribute(this,t),In.applyMatrix4(e),this.setXYZ(t,In.x,In.y,In.z);return this}applyNormalMatrix(e){for(let t=0,n=this.count;t<n;t++)In.fromBufferAttribute(this,t),In.applyNormalMatrix(e),this.setXYZ(t,In.x,In.y,In.z);return this}transformDirection(e){for(let t=0,n=this.count;t<n;t++)In.fromBufferAttribute(this,t),In.transformDirection(e),this.setXYZ(t,In.x,In.y,In.z);return this}getComponent(e,t){let n=this.array[e*this.data.stride+this.offset+t];return this.normalized&&(n=gi(n,this.array)),n}setComponent(e,t,n){return this.normalized&&(n=Mt(n,this.array)),this.data.array[e*this.data.stride+this.offset+t]=n,this}setX(e,t){return this.normalized&&(t=Mt(t,this.array)),this.data.array[e*this.data.stride+this.offset]=t,this}setY(e,t){return this.normalized&&(t=Mt(t,this.array)),this.data.array[e*this.data.stride+this.offset+1]=t,this}setZ(e,t){return this.normalized&&(t=Mt(t,this.array)),this.data.array[e*this.data.stride+this.offset+2]=t,this}setW(e,t){return this.normalized&&(t=Mt(t,this.array)),this.data.array[e*this.data.stride+this.offset+3]=t,this}getX(e){let t=this.data.array[e*this.data.stride+this.offset];return this.normalized&&(t=gi(t,this.array)),t}getY(e){let t=this.data.array[e*this.data.stride+this.offset+1];return this.normalized&&(t=gi(t,this.array)),t}getZ(e){let t=this.data.array[e*this.data.stride+this.offset+2];return this.normalized&&(t=gi(t,this.array)),t}getW(e){let t=this.data.array[e*this.data.stride+this.offset+3];return this.normalized&&(t=gi(t,this.array)),t}setXY(e,t,n){return e=e*this.data.stride+this.offset,this.normalized&&(t=Mt(t,this.array),n=Mt(n,this.array)),this.data.array[e+0]=t,this.data.array[e+1]=n,this}setXYZ(e,t,n,i){return e=e*this.data.stride+this.offset,this.normalized&&(t=Mt(t,this.array),n=Mt(n,this.array),i=Mt(i,this.array)),this.data.array[e+0]=t,this.data.array[e+1]=n,this.data.array[e+2]=i,this}setXYZW(e,t,n,i,s){return e=e*this.data.stride+this.offset,this.normalized&&(t=Mt(t,this.array),n=Mt(n,this.array),i=Mt(i,this.array),s=Mt(s,this.array)),this.data.array[e+0]=t,this.data.array[e+1]=n,this.data.array[e+2]=i,this.data.array[e+3]=s,this}clone(e){if(e===void 0){console.log("THREE.InterleavedBufferAttribute.clone(): Cloning an interleaved buffer attribute will de-interleave buffer data.");let t=[];for(let n=0;n<this.count;n++){let i=n*this.data.stride+this.offset;for(let s=0;s<this.itemSize;s++)t.push(this.data.array[i+s])}return new nt(new this.array.constructor(t),this.itemSize,this.normalized)}return e.interleavedBuffers===void 0&&(e.interleavedBuffers={}),e.interleavedBuffers[this.data.uuid]===void 0&&(e.interleavedBuffers[this.data.uuid]=this.data.clone(e)),new r(e.interleavedBuffers[this.data.uuid],this.itemSize,this.offset,this.normalized)}toJSON(e){if(e===void 0){console.log("THREE.InterleavedBufferAttribute.toJSON(): Serializing an interleaved buffer attribute will de-interleave buffer data.");let t=[];for(let n=0;n<this.count;n++){let i=n*this.data.stride+this.offset;for(let s=0;s<this.itemSize;s++)t.push(this.data.array[i+s])}return{itemSize:this.itemSize,type:this.array.constructor.name,array:t,normalized:this.normalized}}return e.interleavedBuffers===void 0&&(e.interleavedBuffers={}),e.interleavedBuffers[this.data.uuid]===void 0&&(e.interleavedBuffers[this.data.uuid]=this.data.toJSON(e)),{isInterleavedBufferAttribute:!0,itemSize:this.itemSize,data:this.data.uuid,offset:this.offset,normalized:this.normalized}}};var Xv=new b,jv=new b,qv=new b,Yv=new ue,Kv=new ue,Zv=new Ne,$v=new b,Jv=new b,Qv=new b,e_=new ue,t_=new ue,n_=new ue;var i_=new b,r_=new b;var Kd=new b,Zd=new mt,$d=new mt,i0=new b,Jd=new Ne,Oo=new b,qc=new Ln,Qd=new Ne,Yc=new jr,Pa=class extends Ce{constructor(e,t){super(e,t),this.isSkinnedMesh=!0,this.type="SkinnedMesh",this.bindMode=sh,this.bindMatrix=new Ne,this.bindMatrixInverse=new Ne,this.boundingBox=null,this.boundingSphere=null}computeBoundingBox(){let e=this.geometry;this.boundingBox===null&&(this.boundingBox=new Pn),this.boundingBox.makeEmpty();let t=e.getAttribute("position");for(let n=0;n<t.count;n++)this.getVertexPosition(n,Oo),this.boundingBox.expandByPoint(Oo)}computeBoundingSphere(){let e=this.geometry;this.boundingSphere===null&&(this.boundingSphere=new Ln),this.boundingSphere.makeEmpty();let t=e.getAttribute("position");for(let n=0;n<t.count;n++)this.getVertexPosition(n,Oo),this.boundingSphere.expandByPoint(Oo)}copy(e,t){return super.copy(e,t),this.bindMode=e.bindMode,this.bindMatrix.copy(e.bindMatrix),this.bindMatrixInverse.copy(e.bindMatrixInverse),this.skeleton=e.skeleton,e.boundingBox!==null&&(this.boundingBox=e.boundingBox.clone()),e.boundingSphere!==null&&(this.boundingSphere=e.boundingSphere.clone()),this}raycast(e,t){let n=this.material,i=this.matrixWorld;n!==void 0&&(this.boundingSphere===null&&this.computeBoundingSphere(),qc.copy(this.boundingSphere),qc.applyMatrix4(i),e.ray.intersectsSphere(qc)!==!1&&(Qd.copy(i).invert(),Yc.copy(e.ray).applyMatrix4(Qd),this.boundingBox!==null&&Yc.intersectsBox(this.boundingBox)===!1||this._computeIntersections(e,t,Yc)))}getVertexPosition(e,t){return super.getVertexPosition(e,t),this.applyBoneTransform(e,t),t}bind(e,t){this.skeleton=e,t===void 0&&(this.updateMatrixWorld(!0),this.skeleton.calculateInverses(),t=this.matrixWorld),this.bindMatrix.copy(t),this.bindMatrixInverse.copy(t).invert()}pose(){this.skeleton.pose()}normalizeSkinWeights(){let e=new mt,t=this.geometry.attributes.skinWeight;for(let n=0,i=t.count;n<i;n++){e.fromBufferAttribute(t,n);let s=1/e.manhattanLength();s!==1/0?e.multiplyScalar(s):e.set(1,0,0,0),t.setXYZW(n,e.x,e.y,e.z,e.w)}}updateMatrixWorld(e){super.updateMatrixWorld(e),this.bindMode===sh?this.bindMatrixInverse.copy(this.matrixWorld).invert():this.bindMode===$p?this.bindMatrixInverse.copy(this.bindMatrix).invert():console.warn("THREE.SkinnedMesh: Unrecognized bindMode: "+this.bindMode)}applyBoneTransform(e,t){let n=this.skeleton,i=this.geometry;Zd.fromBufferAttribute(i.attributes.skinIndex,e),$d.fromBufferAttribute(i.attributes.skinWeight,e),Kd.copy(t).applyMatrix4(this.bindMatrix),t.set(0,0,0);for(let s=0;s<4;s++){let a=$d.getComponent(s);if(a!==0){let o=Zd.getComponent(s);Jd.multiplyMatrices(n.bones[o].matrixWorld,n.boneInverses[o]),t.addScaledVector(i0.copy(Kd).applyMatrix4(Jd),a)}}return t.applyMatrix4(this.bindMatrixInverse)}},Bs=class extends Ut{constructor(){super(),this.isBone=!0,this.type="Bone"}},La=class extends Qt{constructor(e=null,t=1,n=1,i,s,a,o,l,c=1003,h=1003,u,d){super(null,a,o,l,c,h,i,s,u,d),this.isDataTexture=!0,this.image={data:e,width:t,height:n},this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}},ep=new Ne,r0=new Ne,Da=class r{constructor(e=[],t=[]){this.uuid=si(),this.bones=e.slice(0),this.boneInverses=t,this.boneMatrices=null,this.boneTexture=null,this.init()}init(){let e=this.bones,t=this.boneInverses;if(this.boneMatrices=new Float32Array(16*e.length),t.length===0)this.calculateInverses();else if(e.length!==t.length){console.warn("THREE.Skeleton: Number of inverse bone matrices does not match amount of bones."),this.boneInverses=[];for(let n=0,i=this.bones.length;n<i;n++)this.boneInverses.push(new Ne)}}calculateInverses(){this.boneInverses.length=0;for(let e=0,t=this.bones.length;e<t;e++){let n=new Ne;this.bones[e]&&n.copy(this.bones[e].matrixWorld).invert(),this.boneInverses.push(n)}}pose(){for(let e=0,t=this.bones.length;e<t;e++){let n=this.bones[e];n&&n.matrixWorld.copy(this.boneInverses[e]).invert()}for(let e=0,t=this.bones.length;e<t;e++){let n=this.bones[e];n&&(n.parent&&n.parent.isBone?(n.matrix.copy(n.parent.matrixWorld).invert(),n.matrix.multiply(n.matrixWorld)):n.matrix.copy(n.matrixWorld),n.matrix.decompose(n.position,n.quaternion,n.scale))}}update(){let e=this.bones,t=this.boneInverses,n=this.boneMatrices,i=this.boneTexture;for(let s=0,a=e.length;s<a;s++){let o=e[s]?e[s].matrixWorld:r0;ep.multiplyMatrices(o,t[s]),ep.toArray(n,16*s)}i!==null&&(i.needsUpdate=!0)}clone(){return new r(this.bones,this.boneInverses)}computeBoneTexture(){let e=Math.sqrt(4*this.bones.length);e=4*Math.ceil(e/4),e=Math.max(e,4);let t=new Float32Array(e*e*4);t.set(this.boneMatrices);let n=new La(t,e,e,li,oi);return n.needsUpdate=!0,this.boneMatrices=t,this.boneTexture=n,this}getBoneByName(e){for(let t=0,n=this.bones.length;t<n;t++){let i=this.bones[t];if(i.name===e)return i}}dispose(){this.boneTexture!==null&&(this.boneTexture.dispose(),this.boneTexture=null)}fromJSON(e,t){this.uuid=e.uuid;for(let n=0,i=e.bones.length;n<i;n++){let s=e.bones[n],a=t[s];a===void 0&&(console.warn("THREE.Skeleton: No bone found with UUID:",s),a=new Bs),this.bones.push(a),this.boneInverses.push(new Ne().fromArray(e.boneInverses[n]))}return this.init(),this}toJSON(){let e={metadata:{version:4.7,type:"Skeleton",generator:"Skeleton.toJSON"},bones:[],boneInverses:[]};e.uuid=this.uuid;let t=this.bones,n=this.boneInverses;for(let i=0,s=t.length;i<s;i++){let a=t[i];e.bones.push(a.uuid);let o=n[i];e.boneInverses.push(o.toArray())}return e}},Cr=class extends nt{constructor(e,t,n,i=1){super(e,t,n),this.isInstancedBufferAttribute=!0,this.meshPerAttribute=i}copy(e){return super.copy(e),this.meshPerAttribute=e.meshPerAttribute,this}toJSON(){let e=super.toJSON();return e.meshPerAttribute=this.meshPerAttribute,e.isInstancedBufferAttribute=!0,e}},ws=new Ne,tp=new Ne,Fo=[],np=new Pn,s0=new Ne,ga=new Ce,va=new Ln,Zn=class extends Ce{constructor(e,t,n){super(e,t),this.isInstancedMesh=!0,this.instanceMatrix=new Cr(new Float32Array(16*n),16),this.instanceColor=null,this.morphTexture=null,this.count=n,this.boundingBox=null,this.boundingSphere=null;for(let i=0;i<n;i++)this.setMatrixAt(i,s0)}computeBoundingBox(){let e=this.geometry,t=this.count;this.boundingBox===null&&(this.boundingBox=new Pn),e.boundingBox===null&&e.computeBoundingBox(),this.boundingBox.makeEmpty();for(let n=0;n<t;n++)this.getMatrixAt(n,ws),np.copy(e.boundingBox).applyMatrix4(ws),this.boundingBox.union(np)}computeBoundingSphere(){let e=this.geometry,t=this.count;this.boundingSphere===null&&(this.boundingSphere=new Ln),e.boundingSphere===null&&e.computeBoundingSphere(),this.boundingSphere.makeEmpty();for(let n=0;n<t;n++)this.getMatrixAt(n,ws),va.copy(e.boundingSphere).applyMatrix4(ws),this.boundingSphere.union(va)}copy(e,t){return super.copy(e,t),this.instanceMatrix.copy(e.instanceMatrix),e.morphTexture!==null&&(this.morphTexture=e.morphTexture.clone()),e.instanceColor!==null&&(this.instanceColor=e.instanceColor.clone()),this.count=e.count,e.boundingBox!==null&&(this.boundingBox=e.boundingBox.clone()),e.boundingSphere!==null&&(this.boundingSphere=e.boundingSphere.clone()),this}getColorAt(e,t){t.fromArray(this.instanceColor.array,3*e)}getMatrixAt(e,t){t.fromArray(this.instanceMatrix.array,16*e)}getMorphAt(e,t){let n=t.morphTargetInfluences,i=this.morphTexture.source.data.data,s=e*(n.length+1)+1;for(let a=0;a<n.length;a++)n[a]=i[s+a]}raycast(e,t){let n=this.matrixWorld,i=this.count;if(ga.geometry=this.geometry,ga.material=this.material,ga.material!==void 0&&(this.boundingSphere===null&&this.computeBoundingSphere(),va.copy(this.boundingSphere),va.applyMatrix4(n),e.ray.intersectsSphere(va)!==!1))for(let s=0;s<i;s++){this.getMatrixAt(s,ws),tp.multiplyMatrices(n,ws),ga.matrixWorld=tp,ga.raycast(e,Fo);for(let a=0,o=Fo.length;a<o;a++){let l=Fo[a];l.instanceId=s,l.object=this,t.push(l)}Fo.length=0}}setColorAt(e,t){this.instanceColor===null&&(this.instanceColor=new Cr(new Float32Array(3*this.instanceMatrix.count).fill(1),3)),t.toArray(this.instanceColor.array,3*e)}setMatrixAt(e,t){t.toArray(this.instanceMatrix.array,16*e)}setMorphAt(e,t){let n=t.morphTargetInfluences,i=n.length+1;this.morphTexture===null&&(this.morphTexture=new La(new Float32Array(i*this.count),i,this.count,Yl,oi));let s=this.morphTexture.source.data.data,a=0;for(let c=0;c<n.length;c++)a+=n[c];let o=this.geometry.morphTargetsRelative?1:1-a,l=i*e;s[l]=o,s.set(n,l+1)}updateMorphTargets(){}dispose(){this.dispatchEvent({type:"dispose"}),this.morphTexture!==null&&(this.morphTexture.dispose(),this.morphTexture=null)}},Kc=new b,a0=new b,o0=new it,Ri=class{constructor(e=new b(1,0,0),t=0){this.isPlane=!0,this.normal=e,this.constant=t}set(e,t){return this.normal.copy(e),this.constant=t,this}setComponents(e,t,n,i){return this.normal.set(e,t,n),this.constant=i,this}setFromNormalAndCoplanarPoint(e,t){return this.normal.copy(e),this.constant=-t.dot(this.normal),this}setFromCoplanarPoints(e,t,n){let i=Kc.subVectors(n,t).cross(a0.subVectors(e,t)).normalize();return this.setFromNormalAndCoplanarPoint(i,e),this}copy(e){return this.normal.copy(e.normal),this.constant=e.constant,this}normalize(){let e=1/this.normal.length();return this.normal.multiplyScalar(e),this.constant*=e,this}negate(){return this.constant*=-1,this.normal.negate(),this}distanceToPoint(e){return this.normal.dot(e)+this.constant}distanceToSphere(e){return this.distanceToPoint(e.center)-e.radius}projectPoint(e,t){return t.copy(e).addScaledVector(this.normal,-this.distanceToPoint(e))}intersectLine(e,t){let n=e.delta(Kc),i=this.normal.dot(n);if(i===0)return this.distanceToPoint(e.start)===0?t.copy(e.start):null;let s=-(e.start.dot(this.normal)+this.constant)/i;return s<0||s>1?null:t.copy(e.start).addScaledVector(n,s)}intersectsLine(e){let t=this.distanceToPoint(e.start),n=this.distanceToPoint(e.end);return t<0&&n>0||n<0&&t>0}intersectsBox(e){return e.intersectsPlane(this)}intersectsSphere(e){return e.intersectsPlane(this)}coplanarPoint(e){return e.copy(this.normal).multiplyScalar(-this.constant)}applyMatrix4(e,t){let n=t||o0.getNormalMatrix(e),i=this.coplanarPoint(Kc).applyMatrix4(e),s=this.normal.applyMatrix3(n).normalize();return this.constant=-i.dot(s),this}translate(e){return this.constant-=e.dot(this.normal),this}equals(e){return e.normal.equals(this.normal)&&e.constant===this.constant}clone(){return new this.constructor().copy(this)}},Hr=new Ln,l0=new ue(.5,.5),Bo=new b,Ir=class{constructor(e=new Ri,t=new Ri,n=new Ri,i=new Ri,s=new Ri,a=new Ri){this.planes=[e,t,n,i,s,a]}set(e,t,n,i,s,a){let o=this.planes;return o[0].copy(e),o[1].copy(t),o[2].copy(n),o[3].copy(i),o[4].copy(s),o[5].copy(a),this}copy(e){let t=this.planes;for(let n=0;n<6;n++)t[n].copy(e.planes[n]);return this}setFromProjectionMatrix(e,t=2e3,n=!1){let i=this.planes,s=e.elements,a=s[0],o=s[1],l=s[2],c=s[3],h=s[4],u=s[5],d=s[6],p=s[7],f=s[8],g=s[9],m=s[10],v=s[11],_=s[12],y=s[13],M=s[14],E=s[15];if(i[0].setComponents(c-a,p-h,v-f,E-_).normalize(),i[1].setComponents(c+a,p+h,v+f,E+_).normalize(),i[2].setComponents(c+o,p+u,v+g,E+y).normalize(),i[3].setComponents(c-o,p-u,v-g,E-y).normalize(),n)i[4].setComponents(l,d,m,M).normalize(),i[5].setComponents(c-l,p-d,v-m,E-M).normalize();else if(i[4].setComponents(c-l,p-d,v-m,E-M).normalize(),t===rr)i[5].setComponents(c+l,p+d,v+m,E+M).normalize();else{if(t!==Ea)throw new Error("THREE.Frustum.setFromProjectionMatrix(): Invalid coordinate system: "+t);i[5].setComponents(l,d,m,M).normalize()}return this}intersectsObject(e){if(e.boundingSphere!==void 0)e.boundingSphere===null&&e.computeBoundingSphere(),Hr.copy(e.boundingSphere).applyMatrix4(e.matrixWorld);else{let t=e.geometry;t.boundingSphere===null&&t.computeBoundingSphere(),Hr.copy(t.boundingSphere).applyMatrix4(e.matrixWorld)}return this.intersectsSphere(Hr)}intersectsSprite(e){Hr.center.set(0,0,0);let t=l0.distanceTo(e.center);return Hr.radius=.7071067811865476+t,Hr.applyMatrix4(e.matrixWorld),this.intersectsSphere(Hr)}intersectsSphere(e){let t=this.planes,n=e.center,i=-e.radius;for(let s=0;s<6;s++)if(t[s].distanceToPoint(n)<i)return!1;return!0}intersectsBox(e){let t=this.planes;for(let n=0;n<6;n++){let i=t[n];if(Bo.x=i.normal.x>0?e.max.x:e.min.x,Bo.y=i.normal.y>0?e.max.y:e.min.y,Bo.z=i.normal.z>0?e.max.z:e.min.z,i.distanceToPoint(Bo)<0)return!1}return!0}containsPoint(e){let t=this.planes;for(let n=0;n<6;n++)if(t[n].distanceToPoint(e)<0)return!1;return!0}clone(){return new this.constructor().copy(this)}},wi=new Ne,Ai=new Ir,il=class r{constructor(){this.coordinateSystem=rr}intersectsObject(e,t){if(!t.isArrayCamera||t.cameras.length===0)return!1;for(let n=0;n<t.cameras.length;n++){let i=t.cameras[n];if(wi.multiplyMatrices(i.projectionMatrix,i.matrixWorldInverse),Ai.setFromProjectionMatrix(wi,i.coordinateSystem,i.reversedDepth),Ai.intersectsObject(e))return!0}return!1}intersectsSprite(e,t){if(!t||!t.cameras||t.cameras.length===0)return!1;for(let n=0;n<t.cameras.length;n++){let i=t.cameras[n];if(wi.multiplyMatrices(i.projectionMatrix,i.matrixWorldInverse),Ai.setFromProjectionMatrix(wi,i.coordinateSystem,i.reversedDepth),Ai.intersectsSprite(e))return!0}return!1}intersectsSphere(e,t){if(!t||!t.cameras||t.cameras.length===0)return!1;for(let n=0;n<t.cameras.length;n++){let i=t.cameras[n];if(wi.multiplyMatrices(i.projectionMatrix,i.matrixWorldInverse),Ai.setFromProjectionMatrix(wi,i.coordinateSystem,i.reversedDepth),Ai.intersectsSphere(e))return!0}return!1}intersectsBox(e,t){if(!t||!t.cameras||t.cameras.length===0)return!1;for(let n=0;n<t.cameras.length;n++){let i=t.cameras[n];if(wi.multiplyMatrices(i.projectionMatrix,i.matrixWorldInverse),Ai.setFromProjectionMatrix(wi,i.coordinateSystem,i.reversedDepth),Ai.intersectsBox(e))return!0}return!1}containsPoint(e,t){if(!t||!t.cameras||t.cameras.length===0)return!1;for(let n=0;n<t.cameras.length;n++){let i=t.cameras[n];if(wi.multiplyMatrices(i.projectionMatrix,i.matrixWorldInverse),Ai.setFromProjectionMatrix(wi,i.coordinateSystem,i.reversedDepth),Ai.containsPoint(e))return!0}return!1}clone(){return new r}};var hh=class{constructor(){this.index=0,this.pool=[],this.list=[]}push(e,t,n,i){let s=this.pool,a=this.list;this.index>=s.length&&s.push({start:-1,count:-1,z:-1,index:-1});let o=s[this.index];a.push(o),this.index++,o.start=e,o.count=t,o.z=n,o.index=i}reset(){this.list.length=0,this.index=0}},s_=new Ne,a_=new we(1,1,1),o_=new Ir,l_=new il,c_=new Pn,h_=new Ln,u_=new b,d_=new b,p_=new b,f_=new hh,m_=new Ce;var ks=class extends zn{constructor(e){super(),this.isLineBasicMaterial=!0,this.type="LineBasicMaterial",this.color=new we(16777215),this.map=null,this.linewidth=1,this.linecap="round",this.linejoin="round",this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.linewidth=e.linewidth,this.linecap=e.linecap,this.linejoin=e.linejoin,this.fog=e.fog,this}},rl=new b,sl=new b,ip=new Ne,_a=new jr,ko=new Ln,Zc=new b,rp=new b,qr=class extends Ut{constructor(e=new pt,t=new ks){super(),this.isLine=!0,this.type="Line",this.geometry=e,this.material=t,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.updateMorphTargets()}copy(e,t){return super.copy(e,t),this.material=Array.isArray(e.material)?e.material.slice():e.material,this.geometry=e.geometry,this}computeLineDistances(){let e=this.geometry;if(e.index===null){let t=e.attributes.position,n=[0];for(let i=1,s=t.count;i<s;i++)rl.fromBufferAttribute(t,i-1),sl.fromBufferAttribute(t,i),n[i]=n[i-1],n[i]+=rl.distanceTo(sl);e.setAttribute("lineDistance",new Ye(n,1))}else console.warn("THREE.Line.computeLineDistances(): Computation only possible with non-indexed BufferGeometry.");return this}raycast(e,t){let n=this.geometry,i=this.matrixWorld,s=e.params.Line.threshold,a=n.drawRange;if(n.boundingSphere===null&&n.computeBoundingSphere(),ko.copy(n.boundingSphere),ko.applyMatrix4(i),ko.radius+=s,e.ray.intersectsSphere(ko)===!1)return;ip.copy(i).invert(),_a.copy(e.ray).applyMatrix4(ip);let o=s/((this.scale.x+this.scale.y+this.scale.z)/3),l=o*o,c=this.isLineSegments?2:1,h=n.index,u=n.attributes.position;if(h!==null){let d=Math.max(0,a.start),p=Math.min(h.count,a.start+a.count);for(let f=d,g=p-1;f<g;f+=c){let m=h.getX(f),v=h.getX(f+1),_=zo(this,e,_a,l,m,v,f);_&&t.push(_)}if(this.isLineLoop){let f=h.getX(p-1),g=h.getX(d),m=zo(this,e,_a,l,f,g,p-1);m&&t.push(m)}}else{let d=Math.max(0,a.start),p=Math.min(u.count,a.start+a.count);for(let f=d,g=p-1;f<g;f+=c){let m=zo(this,e,_a,l,f,f+1,f);m&&t.push(m)}if(this.isLineLoop){let f=zo(this,e,_a,l,p-1,d,p-1);f&&t.push(f)}}}updateMorphTargets(){let e=this.geometry.morphAttributes,t=Object.keys(e);if(t.length>0){let n=e[t[0]];if(n!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let i=0,s=n.length;i<s;i++){let a=n[i].name||String(i);this.morphTargetInfluences.push(0),this.morphTargetDictionary[a]=i}}}}};function zo(r,e,t,n,i,s,a){let o=r.geometry.attributes.position;if(rl.fromBufferAttribute(o,i),sl.fromBufferAttribute(o,s),t.distanceSqToSegment(rl,sl,Zc,rp)>n)return;Zc.applyMatrix4(r.matrixWorld);let l=e.ray.origin.distanceTo(Zc);return l<e.near||l>e.far?void 0:{distance:l,point:rp.clone().applyMatrix4(r.matrixWorld),index:a,face:null,faceIndex:null,barycoord:null,object:r}}var sp=new b,ap=new b,Na=class extends qr{constructor(e,t){super(e,t),this.isLineSegments=!0,this.type="LineSegments"}computeLineDistances(){let e=this.geometry;if(e.index===null){let t=e.attributes.position,n=[];for(let i=0,s=t.count;i<s;i+=2)sp.fromBufferAttribute(t,i),ap.fromBufferAttribute(t,i+1),n[i]=i===0?0:n[i-1],n[i+1]=n[i]+sp.distanceTo(ap);e.setAttribute("lineDistance",new Ye(n,1))}else console.warn("THREE.LineSegments.computeLineDistances(): Computation only possible with non-indexed BufferGeometry.");return this}},Ua=class extends qr{constructor(e,t){super(e,t),this.isLineLoop=!0,this.type="LineLoop"}},zs=class extends zn{constructor(e){super(),this.isPointsMaterial=!0,this.type="PointsMaterial",this.color=new we(16777215),this.map=null,this.alphaMap=null,this.size=1,this.sizeAttenuation=!0,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.alphaMap=e.alphaMap,this.size=e.size,this.sizeAttenuation=e.sizeAttenuation,this.fog=e.fog,this}},op=new Ne,uh=new jr,Ho=new Ln,Go=new b,ai=class extends Ut{constructor(e=new pt,t=new zs){super(),this.isPoints=!0,this.type="Points",this.geometry=e,this.material=t,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.updateMorphTargets()}copy(e,t){return super.copy(e,t),this.material=Array.isArray(e.material)?e.material.slice():e.material,this.geometry=e.geometry,this}raycast(e,t){let n=this.geometry,i=this.matrixWorld,s=e.params.Points.threshold,a=n.drawRange;if(n.boundingSphere===null&&n.computeBoundingSphere(),Ho.copy(n.boundingSphere),Ho.applyMatrix4(i),Ho.radius+=s,e.ray.intersectsSphere(Ho)===!1)return;op.copy(i).invert(),uh.copy(e.ray).applyMatrix4(op);let o=s/((this.scale.x+this.scale.y+this.scale.z)/3),l=o*o,c=n.index,h=n.attributes.position;if(c!==null)for(let u=Math.max(0,a.start),d=Math.min(c.count,a.start+a.count);u<d;u++){let p=c.getX(u);Go.fromBufferAttribute(h,p),lp(Go,p,l,i,e,t,this)}else for(let u=Math.max(0,a.start),d=Math.min(h.count,a.start+a.count);u<d;u++)Go.fromBufferAttribute(h,u),lp(Go,u,l,i,e,t,this)}updateMorphTargets(){let e=this.geometry.morphAttributes,t=Object.keys(e);if(t.length>0){let n=e[t[0]];if(n!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let i=0,s=n.length;i<s;i++){let a=n[i].name||String(i);this.morphTargetInfluences.push(0),this.morphTargetDictionary[a]=i}}}}};function lp(r,e,t,n,i,s,a){let o=uh.distanceSqToPoint(r);if(o<t){let l=new b;uh.closestPointToPoint(r,l),l.applyMatrix4(n);let c=i.ray.origin.distanceTo(l);if(c<i.near||c>i.far)return;s.push({distance:c,distanceToRay:Math.sqrt(o),point:l,index:e,face:null,faceIndex:null,barycoord:null,object:a})}}var ar=class extends Qt{constructor(e,t,n,i,s,a,o,l,c){super(e,t,n,i,s,a,o,l,c),this.isCanvasTexture=!0,this.needsUpdate=!0}},Oa=class extends Qt{constructor(e,t,n=1014,i,s,a,o=1003,l=1003,c,h=1026,u=1){if(h!==ro&&h!==1027)throw new Error("DepthTexture format must be either THREE.DepthFormat or THREE.DepthStencilFormat");super({width:e,height:t,depth:u},i,s,a,o,l,h,n,c),this.isDepthTexture=!0,this.flipY=!1,this.generateMipmaps=!1,this.compareFunction=null}copy(e){return super.copy(e),this.source=new Ds(Object.assign({},e.image)),this.compareFunction=e.compareFunction,this}toJSON(e){let t=super.toJSON(e);return this.compareFunction!==null&&(t.compareFunction=this.compareFunction),t}},Fa=class extends Qt{constructor(e=null){super(),this.sourceTexture=e,this.isExternalTexture=!0}copy(e){return super.copy(e),this.sourceTexture=e.sourceTexture,this}},al=class r extends pt{constructor(e=1,t=1,n=4,i=8,s=1){super(),this.type="CapsuleGeometry",this.parameters={radius:e,height:t,capSegments:n,radialSegments:i,heightSegments:s},t=Math.max(0,t),n=Math.max(1,Math.floor(n)),i=Math.max(3,Math.floor(i)),s=Math.max(1,Math.floor(s));let a=[],o=[],l=[],c=[],h=t/2,u=Math.PI/2*e,d=t,p=2*u+d,f=2*n+s,g=i+1,m=new b,v=new b;for(let _=0;_<=f;_++){let y=0,M=0,E=0,R=0;if(_<=n){let N=_/n,$=N*Math.PI/2;M=-h-e*Math.cos($),E=e*Math.sin($),R=-e*Math.cos($),y=N*u}else if(_<=n+s){let N=(_-n)/s;M=N*t-h,E=e,R=0,y=u+N*d}else{let N=(_-n-s)/n,$=N*Math.PI/2;M=h+e*Math.sin($),E=e*Math.cos($),R=e*Math.sin($),y=u+d+N*u}let O=Math.max(0,Math.min(1,y/p)),H=0;_===0?H=.5/i:_===f&&(H=-.5/i);for(let N=0;N<=i;N++){let $=N/i,B=$*Math.PI*2,U=Math.sin(B),te=Math.cos(B);v.x=-E*te,v.y=M,v.z=E*U,o.push(v.x,v.y,v.z),m.set(-E*te,R,E*U),m.normalize(),l.push(m.x,m.y,m.z),c.push($+H,O)}if(_>0){let N=(_-1)*g;for(let $=0;$<i;$++){let B=N+$,U=N+$+1,te=_*g+$,j=_*g+$+1;a.push(B,U,te),a.push(U,j,te)}}}this.setIndex(a),this.setAttribute("position",new Ye(o,3)),this.setAttribute("normal",new Ye(l,3)),this.setAttribute("uv",new Ye(c,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new r(e.radius,e.height,e.capSegments,e.radialSegments,e.heightSegments)}},vi=class r extends pt{constructor(e=1,t=32,n=0,i=2*Math.PI){super(),this.type="CircleGeometry",this.parameters={radius:e,segments:t,thetaStart:n,thetaLength:i},t=Math.max(3,t);let s=[],a=[],o=[],l=[],c=new b,h=new ue;a.push(0,0,0),o.push(0,0,1),l.push(.5,.5);for(let u=0,d=3;u<=t;u++,d+=3){let p=n+u/t*i;c.x=e*Math.cos(p),c.y=e*Math.sin(p),a.push(c.x,c.y,c.z),o.push(0,0,1),h.x=(a[d]/e+1)/2,h.y=(a[d+1]/e+1)/2,l.push(h.x,h.y)}for(let u=1;u<=t;u++)s.push(u,u+1,0);this.setIndex(s),this.setAttribute("position",new Ye(a,3)),this.setAttribute("normal",new Ye(o,3)),this.setAttribute("uv",new Ye(l,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new r(e.radius,e.segments,e.thetaStart,e.thetaLength)}},Rt=class r extends pt{constructor(e=1,t=1,n=1,i=32,s=1,a=!1,o=0,l=2*Math.PI){super(),this.type="CylinderGeometry",this.parameters={radiusTop:e,radiusBottom:t,height:n,radialSegments:i,heightSegments:s,openEnded:a,thetaStart:o,thetaLength:l};let c=this;i=Math.floor(i),s=Math.floor(s);let h=[],u=[],d=[],p=[],f=0,g=[],m=n/2,v=0;function _(y){let M=f,E=new ue,R=new b,O=0,H=y===!0?e:t,N=y===!0?1:-1;for(let B=1;B<=i;B++)u.push(0,m*N,0),d.push(0,N,0),p.push(.5,.5),f++;let $=f;for(let B=0;B<=i;B++){let U=B/i*l+o,te=Math.cos(U),j=Math.sin(U);R.x=H*j,R.y=m*N,R.z=H*te,u.push(R.x,R.y,R.z),d.push(0,N,0),E.x=.5*te+.5,E.y=.5*j*N+.5,p.push(E.x,E.y),f++}for(let B=0;B<i;B++){let U=M+B,te=$+B;y===!0?h.push(te,te+1,U):h.push(te+1,te,U),O+=3}c.addGroup(v,O,y===!0?1:2),v+=O}(function(){let y=new b,M=new b,E=0,R=(t-e)/n;for(let O=0;O<=s;O++){let H=[],N=O/s,$=N*(t-e)+e;for(let B=0;B<=i;B++){let U=B/i,te=U*l+o,j=Math.sin(te),Q=Math.cos(te);M.x=$*j,M.y=-N*n+m,M.z=$*Q,u.push(M.x,M.y,M.z),y.set(j,R,Q).normalize(),d.push(y.x,y.y,y.z),p.push(U,1-N),H.push(f++)}g.push(H)}for(let O=0;O<i;O++)for(let H=0;H<s;H++){let N=g[H][O],$=g[H+1][O],B=g[H+1][O+1],U=g[H][O+1];(e>0||H!==0)&&(h.push(N,$,U),E+=3),(t>0||H!==s-1)&&(h.push($,B,U),E+=3)}c.addGroup(v,E,0),v+=E})(),a===!1&&(e>0&&_(!0),t>0&&_(!1)),this.setIndex(h),this.setAttribute("position",new Ye(u,3)),this.setAttribute("normal",new Ye(d,3)),this.setAttribute("uv",new Ye(p,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new r(e.radiusTop,e.radiusBottom,e.height,e.radialSegments,e.heightSegments,e.openEnded,e.thetaStart,e.thetaLength)}},ol=class r extends Rt{constructor(e=1,t=1,n=32,i=1,s=!1,a=0,o=2*Math.PI){super(0,e,t,n,i,s,a,o),this.type="ConeGeometry",this.parameters={radius:e,height:t,radialSegments:n,heightSegments:i,openEnded:s,thetaStart:a,thetaLength:o}}static fromJSON(e){return new r(e.radius,e.height,e.radialSegments,e.heightSegments,e.openEnded,e.thetaStart,e.thetaLength)}},Pr=class r extends pt{constructor(e=[],t=[],n=1,i=0){super(),this.type="PolyhedronGeometry",this.parameters={vertices:e,indices:t,radius:n,detail:i};let s=[],a=[];function o(p,f,g,m){let v=m+1,_=[];for(let y=0;y<=v;y++){_[y]=[];let M=p.clone().lerp(g,y/v),E=f.clone().lerp(g,y/v),R=v-y;for(let O=0;O<=R;O++)_[y][O]=O===0&&y===v?M:M.clone().lerp(E,O/R)}for(let y=0;y<v;y++)for(let M=0;M<2*(v-y)-1;M++){let E=Math.floor(M/2);M%2==0?(l(_[y][E+1]),l(_[y+1][E]),l(_[y][E])):(l(_[y][E+1]),l(_[y+1][E+1]),l(_[y+1][E]))}}function l(p){s.push(p.x,p.y,p.z)}function c(p,f){let g=3*p;f.x=e[g+0],f.y=e[g+1],f.z=e[g+2]}function h(p,f,g,m){m<0&&p.x===1&&(a[f]=p.x-1),g.x===0&&g.z===0&&(a[f]=m/2/Math.PI+.5)}function u(p){return Math.atan2(p.z,-p.x)}function d(p){return Math.atan2(-p.y,Math.sqrt(p.x*p.x+p.z*p.z))}(function(p){let f=new b,g=new b,m=new b;for(let v=0;v<t.length;v+=3)c(t[v+0],f),c(t[v+1],g),c(t[v+2],m),o(f,g,m,p)})(i),(function(p){let f=new b;for(let g=0;g<s.length;g+=3)f.x=s[g+0],f.y=s[g+1],f.z=s[g+2],f.normalize().multiplyScalar(p),s[g+0]=f.x,s[g+1]=f.y,s[g+2]=f.z})(n),(function(){let p=new b;for(let f=0;f<s.length;f+=3){p.x=s[f+0],p.y=s[f+1],p.z=s[f+2];let g=u(p)/2/Math.PI+.5,m=d(p)/Math.PI+.5;a.push(g,1-m)}(function(){let f=new b,g=new b,m=new b,v=new b,_=new ue,y=new ue,M=new ue;for(let E=0,R=0;E<s.length;E+=9,R+=6){f.set(s[E+0],s[E+1],s[E+2]),g.set(s[E+3],s[E+4],s[E+5]),m.set(s[E+6],s[E+7],s[E+8]),_.set(a[R+0],a[R+1]),y.set(a[R+2],a[R+3]),M.set(a[R+4],a[R+5]),v.copy(f).add(g).add(m).divideScalar(3);let O=u(v);h(_,R+0,f,O),h(y,R+2,g,O),h(M,R+4,m,O)}})(),(function(){for(let f=0;f<a.length;f+=6){let g=a[f+0],m=a[f+2],v=a[f+4],_=Math.max(g,m,v),y=Math.min(g,m,v);_>.9&&y<.1&&(g<.2&&(a[f+0]+=1),m<.2&&(a[f+2]+=1),v<.2&&(a[f+4]+=1))}})()})(),this.setAttribute("position",new Ye(s,3)),this.setAttribute("normal",new Ye(s.slice(),3)),this.setAttribute("uv",new Ye(a,2)),i===0?this.computeVertexNormals():this.normalizeNormals()}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new r(e.vertices,e.indices,e.radius,e.details)}},ll=class r extends Pr{constructor(e=1,t=0){let n=(1+Math.sqrt(5))/2,i=1/n;super([-1,-1,-1,-1,-1,1,-1,1,-1,-1,1,1,1,-1,-1,1,-1,1,1,1,-1,1,1,1,0,-i,-n,0,-i,n,0,i,-n,0,i,n,-i,-n,0,-i,n,0,i,-n,0,i,n,0,-n,0,-i,n,0,-i,-n,0,i,n,0,i],[3,11,7,3,7,15,3,15,13,7,19,17,7,17,6,7,6,15,17,4,8,17,8,10,17,10,6,8,0,16,8,16,2,8,2,10,0,12,1,0,1,18,0,18,16,6,10,2,6,2,13,6,13,15,2,16,18,2,18,3,2,3,13,18,1,9,18,9,11,18,11,3,4,14,12,4,12,0,4,0,8,11,9,5,11,5,19,11,19,7,19,5,14,19,14,4,19,4,17,1,12,14,1,14,5,1,5,9],e,t),this.type="DodecahedronGeometry",this.parameters={radius:e,detail:t}}static fromJSON(e){return new r(e.radius,e.detail)}},Vo=new b,Wo=new b,$c=new b,Xo=new er,cl=class extends pt{constructor(e=null,t=1){if(super(),this.type="EdgesGeometry",this.parameters={geometry:e,thresholdAngle:t},e!==null){let i=Math.pow(10,4),s=Math.cos(Rs*t),a=e.getIndex(),o=e.getAttribute("position"),l=a?a.count:o.count,c=[0,0,0],h=["a","b","c"],u=new Array(3),d={},p=[];for(let f=0;f<l;f+=3){a?(c[0]=a.getX(f),c[1]=a.getX(f+1),c[2]=a.getX(f+2)):(c[0]=f,c[1]=f+1,c[2]=f+2);let{a:g,b:m,c:v}=Xo;if(g.fromBufferAttribute(o,c[0]),m.fromBufferAttribute(o,c[1]),v.fromBufferAttribute(o,c[2]),Xo.getNormal($c),u[0]=`${Math.round(g.x*i)},${Math.round(g.y*i)},${Math.round(g.z*i)}`,u[1]=`${Math.round(m.x*i)},${Math.round(m.y*i)},${Math.round(m.z*i)}`,u[2]=`${Math.round(v.x*i)},${Math.round(v.y*i)},${Math.round(v.z*i)}`,u[0]!==u[1]&&u[1]!==u[2]&&u[2]!==u[0])for(let _=0;_<3;_++){let y=(_+1)%3,M=u[_],E=u[y],R=Xo[h[_]],O=Xo[h[y]],H=`${M}_${E}`,N=`${E}_${M}`;N in d&&d[N]?($c.dot(d[N].normal)<=s&&(p.push(R.x,R.y,R.z),p.push(O.x,O.y,O.z)),d[N]=null):H in d||(d[H]={index0:c[_],index1:c[y],normal:$c.clone()})}}for(let f in d)if(d[f]){let{index0:g,index1:m}=d[f];Vo.fromBufferAttribute(o,g),Wo.fromBufferAttribute(o,m),p.push(Vo.x,Vo.y,Vo.z),p.push(Wo.x,Wo.y,Wo.z)}this.setAttribute("position",new Ye(p,3))}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}},$n=class{constructor(){this.type="Curve",this.arcLengthDivisions=200,this.needsUpdate=!1,this.cacheArcLengths=null}getPoint(){console.warn("THREE.Curve: .getPoint() not implemented.")}getPointAt(e,t){let n=this.getUtoTmapping(e);return this.getPoint(n,t)}getPoints(e=5){let t=[];for(let n=0;n<=e;n++)t.push(this.getPoint(n/e));return t}getSpacedPoints(e=5){let t=[];for(let n=0;n<=e;n++)t.push(this.getPointAt(n/e));return t}getLength(){let e=this.getLengths();return e[e.length-1]}getLengths(e=this.arcLengthDivisions){if(this.cacheArcLengths&&this.cacheArcLengths.length===e+1&&!this.needsUpdate)return this.cacheArcLengths;this.needsUpdate=!1;let t=[],n,i=this.getPoint(0),s=0;t.push(0);for(let a=1;a<=e;a++)n=this.getPoint(a/e),s+=n.distanceTo(i),t.push(s),i=n;return this.cacheArcLengths=t,t}updateArcLengths(){this.needsUpdate=!0,this.getLengths()}getUtoTmapping(e,t=null){let n=this.getLengths(),i=0,s=n.length,a;a=t||e*n[s-1];let o,l=0,c=s-1;for(;l<=c;)if(i=Math.floor(l+(c-l)/2),o=n[i]-a,o<0)l=i+1;else{if(!(o>0)){c=i;break}c=i-1}if(i=c,n[i]===a)return i/(s-1);let h=n[i];return(i+(a-h)/(n[i+1]-h))/(s-1)}getTangent(e,t){let i=e-1e-4,s=e+1e-4;i<0&&(i=0),s>1&&(s=1);let a=this.getPoint(i),o=this.getPoint(s),l=t||(a.isVector2?new ue:new b);return l.copy(o).sub(a).normalize(),l}getTangentAt(e,t){let n=this.getUtoTmapping(e);return this.getTangent(n,t)}computeFrenetFrames(e,t=!1){let n=new b,i=[],s=[],a=[],o=new b,l=new Ne;for(let p=0;p<=e;p++){let f=p/e;i[p]=this.getTangentAt(f,new b)}s[0]=new b,a[0]=new b;let c=Number.MAX_VALUE,h=Math.abs(i[0].x),u=Math.abs(i[0].y),d=Math.abs(i[0].z);h<=c&&(c=h,n.set(1,0,0)),u<=c&&(c=u,n.set(0,1,0)),d<=c&&n.set(0,0,1),o.crossVectors(i[0],n).normalize(),s[0].crossVectors(i[0],o),a[0].crossVectors(i[0],s[0]);for(let p=1;p<=e;p++){if(s[p]=s[p-1].clone(),a[p]=a[p-1].clone(),o.crossVectors(i[p-1],i[p]),o.length()>Number.EPSILON){o.normalize();let f=Math.acos(at(i[p-1].dot(i[p]),-1,1));s[p].applyMatrix4(l.makeRotationAxis(o,f))}a[p].crossVectors(i[p],s[p])}if(t===!0){let p=Math.acos(at(s[0].dot(s[e]),-1,1));p/=e,i[0].dot(o.crossVectors(s[0],s[e]))>0&&(p=-p);for(let f=1;f<=e;f++)s[f].applyMatrix4(l.makeRotationAxis(i[f],p*f)),a[f].crossVectors(i[f],s[f])}return{tangents:i,normals:s,binormals:a}}clone(){return new this.constructor().copy(this)}copy(e){return this.arcLengthDivisions=e.arcLengthDivisions,this}toJSON(){let e={metadata:{version:4.7,type:"Curve",generator:"Curve.toJSON"}};return e.arcLengthDivisions=this.arcLengthDivisions,e.type=this.type,e}fromJSON(e){return this.arcLengthDivisions=e.arcLengthDivisions,this}},Hs=class extends $n{constructor(e=0,t=0,n=1,i=1,s=0,a=2*Math.PI,o=!1,l=0){super(),this.isEllipseCurve=!0,this.type="EllipseCurve",this.aX=e,this.aY=t,this.xRadius=n,this.yRadius=i,this.aStartAngle=s,this.aEndAngle=a,this.aClockwise=o,this.aRotation=l}getPoint(e,t=new ue){let n=t,i=2*Math.PI,s=this.aEndAngle-this.aStartAngle,a=Math.abs(s)<Number.EPSILON;for(;s<0;)s+=i;for(;s>i;)s-=i;s<Number.EPSILON&&(s=a?0:i),this.aClockwise!==!0||a||(s===i?s=-i:s-=i);let o=this.aStartAngle+e*s,l=this.aX+this.xRadius*Math.cos(o),c=this.aY+this.yRadius*Math.sin(o);if(this.aRotation!==0){let h=Math.cos(this.aRotation),u=Math.sin(this.aRotation),d=l-this.aX,p=c-this.aY;l=d*h-p*u+this.aX,c=d*u+p*h+this.aY}return n.set(l,c)}copy(e){return super.copy(e),this.aX=e.aX,this.aY=e.aY,this.xRadius=e.xRadius,this.yRadius=e.yRadius,this.aStartAngle=e.aStartAngle,this.aEndAngle=e.aEndAngle,this.aClockwise=e.aClockwise,this.aRotation=e.aRotation,this}toJSON(){let e=super.toJSON();return e.aX=this.aX,e.aY=this.aY,e.xRadius=this.xRadius,e.yRadius=this.yRadius,e.aStartAngle=this.aStartAngle,e.aEndAngle=this.aEndAngle,e.aClockwise=this.aClockwise,e.aRotation=this.aRotation,e}fromJSON(e){return super.fromJSON(e),this.aX=e.aX,this.aY=e.aY,this.xRadius=e.xRadius,this.yRadius=e.yRadius,this.aStartAngle=e.aStartAngle,this.aEndAngle=e.aEndAngle,this.aClockwise=e.aClockwise,this.aRotation=e.aRotation,this}},hl=class extends Hs{constructor(e,t,n,i,s,a){super(e,t,n,n,i,s,a),this.isArcCurve=!0,this.type="ArcCurve"}};function hu(){let r=0,e=0,t=0,n=0;function i(s,a,o,l){r=s,e=o,t=-3*s+3*a-2*o-l,n=2*s-2*a+o+l}return{initCatmullRom:function(s,a,o,l,c){i(a,o,c*(o-s),c*(l-a))},initNonuniformCatmullRom:function(s,a,o,l,c,h,u){let d=(a-s)/c-(o-s)/(c+h)+(o-a)/h,p=(o-a)/h-(l-a)/(h+u)+(l-o)/u;d*=h,p*=h,i(a,o,d,p)},calc:function(s){let a=s*s;return r+e*s+t*a+n*(a*s)}}}var jo=new b,Jc=new hu,Qc=new hu,eh=new hu,ul=class extends $n{constructor(e=[],t=!1,n="centripetal",i=.5){super(),this.isCatmullRomCurve3=!0,this.type="CatmullRomCurve3",this.points=e,this.closed=t,this.curveType=n,this.tension=i}getPoint(e,t=new b){let n=t,i=this.points,s=i.length,a=(s-(this.closed?0:1))*e,o,l,c=Math.floor(a),h=a-c;this.closed?c+=c>0?0:(Math.floor(Math.abs(c)/s)+1)*s:h===0&&c===s-1&&(c=s-2,h=1),this.closed||c>0?o=i[(c-1)%s]:(jo.subVectors(i[0],i[1]).add(i[0]),o=jo);let u=i[c%s],d=i[(c+1)%s];if(this.closed||c+2<s?l=i[(c+2)%s]:(jo.subVectors(i[s-1],i[s-2]).add(i[s-1]),l=jo),this.curveType==="centripetal"||this.curveType==="chordal"){let p=this.curveType==="chordal"?.5:.25,f=Math.pow(o.distanceToSquared(u),p),g=Math.pow(u.distanceToSquared(d),p),m=Math.pow(d.distanceToSquared(l),p);g<1e-4&&(g=1),f<1e-4&&(f=g),m<1e-4&&(m=g),Jc.initNonuniformCatmullRom(o.x,u.x,d.x,l.x,f,g,m),Qc.initNonuniformCatmullRom(o.y,u.y,d.y,l.y,f,g,m),eh.initNonuniformCatmullRom(o.z,u.z,d.z,l.z,f,g,m)}else this.curveType==="catmullrom"&&(Jc.initCatmullRom(o.x,u.x,d.x,l.x,this.tension),Qc.initCatmullRom(o.y,u.y,d.y,l.y,this.tension),eh.initCatmullRom(o.z,u.z,d.z,l.z,this.tension));return n.set(Jc.calc(h),Qc.calc(h),eh.calc(h)),n}copy(e){super.copy(e),this.points=[];for(let t=0,n=e.points.length;t<n;t++){let i=e.points[t];this.points.push(i.clone())}return this.closed=e.closed,this.curveType=e.curveType,this.tension=e.tension,this}toJSON(){let e=super.toJSON();e.points=[];for(let t=0,n=this.points.length;t<n;t++){let i=this.points[t];e.points.push(i.toArray())}return e.closed=this.closed,e.curveType=this.curveType,e.tension=this.tension,e}fromJSON(e){super.fromJSON(e),this.points=[];for(let t=0,n=e.points.length;t<n;t++){let i=e.points[t];this.points.push(new b().fromArray(i))}return this.closed=e.closed,this.curveType=e.curveType,this.tension=e.tension,this}};function cp(r,e,t,n,i){let s=.5*(n-e),a=.5*(i-t),o=r*r;return(2*t-2*n+s+a)*(r*o)+(-3*t+3*n-2*s-a)*o+s*r+t}function Sa(r,e,t,n){return(function(i,s){let a=1-i;return a*a*s})(r,e)+(function(i,s){return 2*(1-i)*i*s})(r,t)+(function(i,s){return i*i*s})(r,n)}function ba(r,e,t,n,i){return(function(s,a){let o=1-s;return o*o*o*a})(r,e)+(function(s,a){let o=1-s;return 3*o*o*s*a})(r,t)+(function(s,a){return 3*(1-s)*s*s*a})(r,n)+(function(s,a){return s*s*s*a})(r,i)}var Ba=class extends $n{constructor(e=new ue,t=new ue,n=new ue,i=new ue){super(),this.isCubicBezierCurve=!0,this.type="CubicBezierCurve",this.v0=e,this.v1=t,this.v2=n,this.v3=i}getPoint(e,t=new ue){let n=t,i=this.v0,s=this.v1,a=this.v2,o=this.v3;return n.set(ba(e,i.x,s.x,a.x,o.x),ba(e,i.y,s.y,a.y,o.y)),n}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this.v3.copy(e.v3),this}toJSON(){let e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e.v3=this.v3.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this.v3.fromArray(e.v3),this}},dl=class extends $n{constructor(e=new b,t=new b,n=new b,i=new b){super(),this.isCubicBezierCurve3=!0,this.type="CubicBezierCurve3",this.v0=e,this.v1=t,this.v2=n,this.v3=i}getPoint(e,t=new b){let n=t,i=this.v0,s=this.v1,a=this.v2,o=this.v3;return n.set(ba(e,i.x,s.x,a.x,o.x),ba(e,i.y,s.y,a.y,o.y),ba(e,i.z,s.z,a.z,o.z)),n}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this.v3.copy(e.v3),this}toJSON(){let e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e.v3=this.v3.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this.v3.fromArray(e.v3),this}},ka=class extends $n{constructor(e=new ue,t=new ue){super(),this.isLineCurve=!0,this.type="LineCurve",this.v1=e,this.v2=t}getPoint(e,t=new ue){let n=t;return e===1?n.copy(this.v2):(n.copy(this.v2).sub(this.v1),n.multiplyScalar(e).add(this.v1)),n}getPointAt(e,t){return this.getPoint(e,t)}getTangent(e,t=new ue){return t.subVectors(this.v2,this.v1).normalize()}getTangentAt(e,t){return this.getTangent(e,t)}copy(e){return super.copy(e),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){let e=super.toJSON();return e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}},pl=class extends $n{constructor(e=new b,t=new b){super(),this.isLineCurve3=!0,this.type="LineCurve3",this.v1=e,this.v2=t}getPoint(e,t=new b){let n=t;return e===1?n.copy(this.v2):(n.copy(this.v2).sub(this.v1),n.multiplyScalar(e).add(this.v1)),n}getPointAt(e,t){return this.getPoint(e,t)}getTangent(e,t=new b){return t.subVectors(this.v2,this.v1).normalize()}getTangentAt(e,t){return this.getTangent(e,t)}copy(e){return super.copy(e),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){let e=super.toJSON();return e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}},za=class extends $n{constructor(e=new ue,t=new ue,n=new ue){super(),this.isQuadraticBezierCurve=!0,this.type="QuadraticBezierCurve",this.v0=e,this.v1=t,this.v2=n}getPoint(e,t=new ue){let n=t,i=this.v0,s=this.v1,a=this.v2;return n.set(Sa(e,i.x,s.x,a.x),Sa(e,i.y,s.y,a.y)),n}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){let e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}},Ha=class extends $n{constructor(e=new b,t=new b,n=new b){super(),this.isQuadraticBezierCurve3=!0,this.type="QuadraticBezierCurve3",this.v0=e,this.v1=t,this.v2=n}getPoint(e,t=new b){let n=t,i=this.v0,s=this.v1,a=this.v2;return n.set(Sa(e,i.x,s.x,a.x),Sa(e,i.y,s.y,a.y),Sa(e,i.z,s.z,a.z)),n}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){let e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}},Ga=class extends $n{constructor(e=[]){super(),this.isSplineCurve=!0,this.type="SplineCurve",this.points=e}getPoint(e,t=new ue){let n=t,i=this.points,s=(i.length-1)*e,a=Math.floor(s),o=s-a,l=i[a===0?a:a-1],c=i[a],h=i[a>i.length-2?i.length-1:a+1],u=i[a>i.length-3?i.length-1:a+2];return n.set(cp(o,l.x,c.x,h.x,u.x),cp(o,l.y,c.y,h.y,u.y)),n}copy(e){super.copy(e),this.points=[];for(let t=0,n=e.points.length;t<n;t++){let i=e.points[t];this.points.push(i.clone())}return this}toJSON(){let e=super.toJSON();e.points=[];for(let t=0,n=this.points.length;t<n;t++){let i=this.points[t];e.points.push(i.toArray())}return e}fromJSON(e){super.fromJSON(e),this.points=[];for(let t=0,n=e.points.length;t<n;t++){let i=e.points[t];this.points.push(new ue().fromArray(i))}return this}},fl=Object.freeze({__proto__:null,ArcCurve:hl,CatmullRomCurve3:ul,CubicBezierCurve:Ba,CubicBezierCurve3:dl,EllipseCurve:Hs,LineCurve:ka,LineCurve3:pl,QuadraticBezierCurve:za,QuadraticBezierCurve3:Ha,SplineCurve:Ga}),ml=class extends $n{constructor(){super(),this.type="CurvePath",this.curves=[],this.autoClose=!1}add(e){this.curves.push(e)}closePath(){let e=this.curves[0].getPoint(0),t=this.curves[this.curves.length-1].getPoint(1);if(!e.equals(t)){let n=e.isVector2===!0?"LineCurve":"LineCurve3";this.curves.push(new fl[n](t,e))}return this}getPoint(e,t){let n=e*this.getLength(),i=this.getCurveLengths(),s=0;for(;s<i.length;){if(i[s]>=n){let a=i[s]-n,o=this.curves[s],l=o.getLength(),c=l===0?0:1-a/l;return o.getPointAt(c,t)}s++}return null}getLength(){let e=this.getCurveLengths();return e[e.length-1]}updateArcLengths(){this.needsUpdate=!0,this.cacheLengths=null,this.getCurveLengths()}getCurveLengths(){if(this.cacheLengths&&this.cacheLengths.length===this.curves.length)return this.cacheLengths;let e=[],t=0;for(let n=0,i=this.curves.length;n<i;n++)t+=this.curves[n].getLength(),e.push(t);return this.cacheLengths=e,e}getSpacedPoints(e=40){let t=[];for(let n=0;n<=e;n++)t.push(this.getPoint(n/e));return this.autoClose&&t.push(t[0]),t}getPoints(e=12){let t=[],n;for(let i=0,s=this.curves;i<s.length;i++){let a=s[i],o=a.isEllipseCurve?2*e:a.isLineCurve||a.isLineCurve3?1:a.isSplineCurve?e*a.points.length:e,l=a.getPoints(o);for(let c=0;c<l.length;c++){let h=l[c];n&&n.equals(h)||(t.push(h),n=h)}}return this.autoClose&&t.length>1&&!t[t.length-1].equals(t[0])&&t.push(t[0]),t}copy(e){super.copy(e),this.curves=[];for(let t=0,n=e.curves.length;t<n;t++){let i=e.curves[t];this.curves.push(i.clone())}return this.autoClose=e.autoClose,this}toJSON(){let e=super.toJSON();e.autoClose=this.autoClose,e.curves=[];for(let t=0,n=this.curves.length;t<n;t++){let i=this.curves[t];e.curves.push(i.toJSON())}return e}fromJSON(e){super.fromJSON(e),this.autoClose=e.autoClose,this.curves=[];for(let t=0,n=e.curves.length;t<n;t++){let i=e.curves[t];this.curves.push(new fl[i.type]().fromJSON(i))}return this}},Va=class extends ml{constructor(e){super(),this.type="Path",this.currentPoint=new ue,e&&this.setFromPoints(e)}setFromPoints(e){this.moveTo(e[0].x,e[0].y);for(let t=1,n=e.length;t<n;t++)this.lineTo(e[t].x,e[t].y);return this}moveTo(e,t){return this.currentPoint.set(e,t),this}lineTo(e,t){let n=new ka(this.currentPoint.clone(),new ue(e,t));return this.curves.push(n),this.currentPoint.set(e,t),this}quadraticCurveTo(e,t,n,i){let s=new za(this.currentPoint.clone(),new ue(e,t),new ue(n,i));return this.curves.push(s),this.currentPoint.set(n,i),this}bezierCurveTo(e,t,n,i,s,a){let o=new Ba(this.currentPoint.clone(),new ue(e,t),new ue(n,i),new ue(s,a));return this.curves.push(o),this.currentPoint.set(s,a),this}splineThru(e){let t=[this.currentPoint.clone()].concat(e),n=new Ga(t);return this.curves.push(n),this.currentPoint.copy(e[e.length-1]),this}arc(e,t,n,i,s,a){let o=this.currentPoint.x,l=this.currentPoint.y;return this.absarc(e+o,t+l,n,i,s,a),this}absarc(e,t,n,i,s,a){return this.absellipse(e,t,n,n,i,s,a),this}ellipse(e,t,n,i,s,a,o,l){let c=this.currentPoint.x,h=this.currentPoint.y;return this.absellipse(e+c,t+h,n,i,s,a,o,l),this}absellipse(e,t,n,i,s,a,o,l){let c=new Hs(e,t,n,i,s,a,o,l);if(this.curves.length>0){let u=c.getPoint(0);u.equals(this.currentPoint)||this.lineTo(u.x,u.y)}this.curves.push(c);let h=c.getPoint(1);return this.currentPoint.copy(h),this}copy(e){return super.copy(e),this.currentPoint.copy(e.currentPoint),this}toJSON(){let e=super.toJSON();return e.currentPoint=this.currentPoint.toArray(),e}fromJSON(e){return super.fromJSON(e),this.currentPoint.fromArray(e.currentPoint),this}},Wa=class extends Va{constructor(e){super(e),this.uuid=si(),this.type="Shape",this.holes=[]}getPointsHoles(e){let t=[];for(let n=0,i=this.holes.length;n<i;n++)t[n]=this.holes[n].getPoints(e);return t}extractPoints(e){return{shape:this.getPoints(e),holes:this.getPointsHoles(e)}}copy(e){super.copy(e),this.holes=[];for(let t=0,n=e.holes.length;t<n;t++){let i=e.holes[t];this.holes.push(i.clone())}return this}toJSON(){let e=super.toJSON();e.uuid=this.uuid,e.holes=[];for(let t=0,n=this.holes.length;t<n;t++){let i=this.holes[t];e.holes.push(i.toJSON())}return e}fromJSON(e){super.fromJSON(e),this.uuid=e.uuid,this.holes=[];for(let t=0,n=e.holes.length;t<n;t++){let i=e.holes[t];this.holes.push(new Va().fromJSON(i))}return this}};function c0(r,e,t=2){let n=e&&e.length,i=n?e[0]*t:r.length,s=hp(r,0,i,t,!0),a=[];if(!s||s.next===s.prev)return a;let o,l,c;if(n&&(s=(function(h,u,d,p){let f=[];for(let g=0,m=u.length;g<m;g++){let v=hp(h,u[g]*p,g<m-1?u[g+1]*p:h.length,p,!1);v===v.next&&(v.steiner=!0),f.push(v0(v))}f.sort(f0);for(let g=0;g<f.length;g++)d=m0(f[g],d);return d})(r,e,s,t)),r.length>80*t){o=1/0,l=1/0;let h=-1/0,u=-1/0;for(let d=t;d<i;d+=t){let p=r[d],f=r[d+1];p<o&&(o=p),f<l&&(l=f),p>h&&(h=p),f>u&&(u=f)}c=Math.max(h-o,u-l),c=c!==0?32767/c:0}return Xa(s,a,t,o,l,c,0),a}function hp(r,e,t,n,i){let s;if(i===(function(a,o,l,c){let h=0;for(let u=o,d=l-c;u<l;u+=c)h+=(a[d]-a[u])*(a[u+1]+a[d+1]),d=u;return h})(r,e,t,n)>0)for(let a=e;a<t;a+=n)s=up(a/n|0,r[a],r[a+1],s);else for(let a=t-n;a>=e;a-=n)s=up(a/n|0,r[a],r[a+1],s);return s&&Gs(s,s.next)&&(qa(s),s=s.next),s}function Yr(r,e){if(!r)return r;e||(e=r);let t,n=r;do if(t=!1,n.steiner||!Gs(n,n.next)&&Bt(n.prev,n,n.next)!==0)n=n.next;else{if(qa(n),n=e=n.prev,n===n.next)break;t=!0}while(t||n!==e);return e}function Xa(r,e,t,n,i,s,a){if(!r)return;!a&&s&&(function(l,c,h,u){let d=l;do d.z===0&&(d.z=dh(d.x,d.y,c,h,u)),d.prevZ=d.prev,d.nextZ=d.next,d=d.next;while(d!==l);d.prevZ.nextZ=null,d.prevZ=null,(function(p){let f,g=1;do{let m,v=p;p=null;let _=null;for(f=0;v;){f++;let y=v,M=0;for(let R=0;R<g&&(M++,y=y.nextZ,y);R++);let E=g;for(;M>0||E>0&&y;)M!==0&&(E===0||!y||v.z<=y.z)?(m=v,v=v.nextZ,M--):(m=y,y=y.nextZ,E--),_?_.nextZ=m:p=m,m.prevZ=_,_=m;v=y}_.nextZ=null,g*=2}while(f>1)})(d)})(r,n,i,s);let o=r;for(;r.prev!==r.next;){let l=r.prev,c=r.next;if(s?u0(r,n,i,s):h0(r))e.push(l.i,r.i,c.i),qa(r),r=c.next,o=c.next;else if((r=c)===o){a?a===1?Xa(r=d0(Yr(r),e),e,t,n,i,s,2):a===2&&p0(r,e,t,n,i,s):Xa(Yr(r),e,t,n,i,s,1);break}}}function h0(r){let e=r.prev,t=r,n=r.next;if(Bt(e,t,n)>=0)return!1;let i=e.x,s=t.x,a=n.x,o=e.y,l=t.y,c=n.y,h=Math.min(i,s,a),u=Math.min(o,l,c),d=Math.max(i,s,a),p=Math.max(o,l,c),f=n.next;for(;f!==e;){if(f.x>=h&&f.x<=d&&f.y>=u&&f.y<=p&&xa(i,o,s,l,a,c,f.x,f.y)&&Bt(f.prev,f,f.next)>=0)return!1;f=f.next}return!0}function u0(r,e,t,n){let i=r.prev,s=r,a=r.next;if(Bt(i,s,a)>=0)return!1;let o=i.x,l=s.x,c=a.x,h=i.y,u=s.y,d=a.y,p=Math.min(o,l,c),f=Math.min(h,u,d),g=Math.max(o,l,c),m=Math.max(h,u,d),v=dh(p,f,e,t,n),_=dh(g,m,e,t,n),y=r.prevZ,M=r.nextZ;for(;y&&y.z>=v&&M&&M.z<=_;){if(y.x>=p&&y.x<=g&&y.y>=f&&y.y<=m&&y!==i&&y!==a&&xa(o,h,l,u,c,d,y.x,y.y)&&Bt(y.prev,y,y.next)>=0||(y=y.prevZ,M.x>=p&&M.x<=g&&M.y>=f&&M.y<=m&&M!==i&&M!==a&&xa(o,h,l,u,c,d,M.x,M.y)&&Bt(M.prev,M,M.next)>=0))return!1;M=M.nextZ}for(;y&&y.z>=v;){if(y.x>=p&&y.x<=g&&y.y>=f&&y.y<=m&&y!==i&&y!==a&&xa(o,h,l,u,c,d,y.x,y.y)&&Bt(y.prev,y,y.next)>=0)return!1;y=y.prevZ}for(;M&&M.z<=_;){if(M.x>=p&&M.x<=g&&M.y>=f&&M.y<=m&&M!==i&&M!==a&&xa(o,h,l,u,c,d,M.x,M.y)&&Bt(M.prev,M,M.next)>=0)return!1;M=M.nextZ}return!0}function d0(r,e){let t=r;do{let n=t.prev,i=t.next.next;!Gs(n,i)&&vf(n,t,t.next,i)&&ja(n,i)&&ja(i,n)&&(e.push(n.i,t.i,i.i),qa(t),qa(t.next),t=r=i),t=t.next}while(t!==r);return Yr(t)}function p0(r,e,t,n,i,s){let a=r;do{let o=a.next.next;for(;o!==a.prev;){if(a.i!==o.i&&_0(a,o)){let l=_f(a,o);return a=Yr(a,a.next),l=Yr(l,l.next),Xa(a,e,t,n,i,s,0),void Xa(l,e,t,n,i,s,0)}o=o.next}a=a.next}while(a!==r)}function f0(r,e){let t=r.x-e.x;return t===0&&(t=r.y-e.y,t===0)&&(t=(r.next.y-r.y)/(r.next.x-r.x)-(e.next.y-e.y)/(e.next.x-e.x)),t}function m0(r,e){let t=(function(i,s){let a=s,o=i.x,l=i.y,c,h=-1/0;if(Gs(i,a))return a;do{if(Gs(i,a.next))return a.next;if(l<=a.y&&l>=a.next.y&&a.next.y!==a.y){let g=a.x+(l-a.y)*(a.next.x-a.x)/(a.next.y-a.y);if(g<=o&&g>h&&(h=g,c=a.x<a.next.x?a:a.next,g===o))return c}a=a.next}while(a!==s);if(!c)return null;let u=c,d=c.x,p=c.y,f=1/0;a=c;do{if(o>=a.x&&a.x>=d&&o!==a.x&&gf(l<p?o:h,l,d,p,l<p?h:o,l,a.x,a.y)){let g=Math.abs(l-a.y)/(o-a.x);ja(a,i)&&(g<f||g===f&&(a.x>c.x||a.x===c.x&&g0(c,a)))&&(c=a,f=g)}a=a.next}while(a!==u);return c})(r,e);if(!t)return e;let n=_f(t,r);return Yr(n,n.next),Yr(t,t.next)}function g0(r,e){return Bt(r.prev,r,e.prev)<0&&Bt(e.next,r,r.next)<0}function dh(r,e,t,n,i){return(r=1431655765&((r=858993459&((r=252645135&((r=16711935&((r=(r-t)*i|0)|r<<8))|r<<4))|r<<2))|r<<1))|(e=1431655765&((e=858993459&((e=252645135&((e=16711935&((e=(e-n)*i|0)|e<<8))|e<<4))|e<<2))|e<<1))<<1}function v0(r){let e=r,t=r;do(e.x<t.x||e.x===t.x&&e.y<t.y)&&(t=e),e=e.next;while(e!==r);return t}function gf(r,e,t,n,i,s,a,o){return(i-a)*(e-o)>=(r-a)*(s-o)&&(r-a)*(n-o)>=(t-a)*(e-o)&&(t-a)*(s-o)>=(i-a)*(n-o)}function xa(r,e,t,n,i,s,a,o){return!(r===a&&e===o)&&gf(r,e,t,n,i,s,a,o)}function _0(r,e){return r.next.i!==e.i&&r.prev.i!==e.i&&!(function(t,n){let i=t;do{if(i.i!==t.i&&i.next.i!==t.i&&i.i!==n.i&&i.next.i!==n.i&&vf(i,i.next,t,n))return!0;i=i.next}while(i!==t);return!1})(r,e)&&(ja(r,e)&&ja(e,r)&&(function(t,n){let i=t,s=!1,a=(t.x+n.x)/2,o=(t.y+n.y)/2;do i.y>o!=i.next.y>o&&i.next.y!==i.y&&a<(i.next.x-i.x)*(o-i.y)/(i.next.y-i.y)+i.x&&(s=!s),i=i.next;while(i!==t);return s})(r,e)&&(Bt(r.prev,r,e.prev)||Bt(r,e.prev,e))||Gs(r,e)&&Bt(r.prev,r,r.next)>0&&Bt(e.prev,e,e.next)>0)}function Bt(r,e,t){return(e.y-r.y)*(t.x-e.x)-(e.x-r.x)*(t.y-e.y)}function Gs(r,e){return r.x===e.x&&r.y===e.y}function vf(r,e,t,n){let i=Yo(Bt(r,e,t)),s=Yo(Bt(r,e,n)),a=Yo(Bt(t,n,r)),o=Yo(Bt(t,n,e));return i!==s&&a!==o||!(i!==0||!qo(r,t,e))||!(s!==0||!qo(r,n,e))||!(a!==0||!qo(t,r,n))||!(o!==0||!qo(t,e,n))}function qo(r,e,t){return e.x<=Math.max(r.x,t.x)&&e.x>=Math.min(r.x,t.x)&&e.y<=Math.max(r.y,t.y)&&e.y>=Math.min(r.y,t.y)}function Yo(r){return r>0?1:r<0?-1:0}function ja(r,e){return Bt(r.prev,r,r.next)<0?Bt(r,e,r.next)>=0&&Bt(r,r.prev,e)>=0:Bt(r,e,r.prev)<0||Bt(r,r.next,e)<0}function _f(r,e){let t=ph(r.i,r.x,r.y),n=ph(e.i,e.x,e.y),i=r.next,s=e.prev;return r.next=e,e.prev=r,t.next=i,i.prev=t,n.next=t,t.prev=n,s.next=n,n.prev=s,n}function up(r,e,t,n){let i=ph(r,e,t);return n?(i.next=n.next,i.prev=n,n.next.prev=i,n.next=i):(i.prev=i,i.next=i),i}function qa(r){r.next.prev=r.prev,r.prev.next=r.next,r.prevZ&&(r.prevZ.nextZ=r.nextZ),r.nextZ&&(r.nextZ.prevZ=r.prevZ)}function ph(r,e,t){return{i:r,x:e,y:t,prev:null,next:null,z:0,prevZ:null,nextZ:null,steiner:!1}}var fh=class{static triangulate(e,t,n=2){return c0(e,t,n)}},Ci=class r{static area(e){let t=e.length,n=0;for(let i=t-1,s=0;s<t;i=s++)n+=e[i].x*e[s].y-e[s].x*e[i].y;return .5*n}static isClockWise(e){return r.area(e)<0}static triangulateShape(e,t){let n=[],i=[],s=[];dp(e),pp(n,e);let a=e.length;t.forEach(dp);for(let l=0;l<t.length;l++)i.push(a),a+=t[l].length,pp(n,t[l]);let o=fh.triangulate(n,i);for(let l=0;l<o.length;l+=3)s.push(o.slice(l,l+3));return s}};function dp(r){let e=r.length;e>2&&r[e-1].equals(r[0])&&r.pop()}function pp(r,e){for(let t=0;t<e.length;t++)r.push(e[t].x),r.push(e[t].y)}var gl=class r extends pt{constructor(e=new Wa([new ue(.5,.5),new ue(-.5,.5),new ue(-.5,-.5),new ue(.5,-.5)]),t={}){super(),this.type="ExtrudeGeometry",this.parameters={shapes:e,options:t},e=Array.isArray(e)?e:[e];let n=this,i=[],s=[];for(let o=0,l=e.length;o<l;o++)a(e[o]);function a(o){let l=[],c=t.curveSegments!==void 0?t.curveSegments:12,h=t.steps!==void 0?t.steps:1,u=t.depth!==void 0?t.depth:1,d=t.bevelEnabled===void 0||t.bevelEnabled,p=t.bevelThickness!==void 0?t.bevelThickness:.2,f=t.bevelSize!==void 0?t.bevelSize:p-.1,g=t.bevelOffset!==void 0?t.bevelOffset:0,m=t.bevelSegments!==void 0?t.bevelSegments:3,v=t.extrudePath,_=t.UVGenerator!==void 0?t.UVGenerator:y0,y,M,E,R,O,H=!1;v&&(y=v.getSpacedPoints(h),H=!0,d=!1,M=v.computeFrenetFrames(h,!1),E=new b,R=new b,O=new b),d||(m=0,p=0,f=0,g=0);let N=o.extractPoints(c),$=N.shape,B=N.holes;if(!Ci.isClockWise($)){$=$.reverse();for(let F=0,S=B.length;F<S;F++){let C=B[F];Ci.isClockWise(C)&&(B[F]=C.reverse())}}function U(F){let S=10000000000000001e-36,C=F[0];for(let z=1;z<=F.length;z++){let L=z%F.length,ee=F[L],V=ee.x-C.x,K=ee.y-C.y,de=V*V+K*K,Me=Math.max(Math.abs(ee.x),Math.abs(ee.y),Math.abs(C.x),Math.abs(C.y));de<=S*Me*Me?(F.splice(L,1),z--):C=ee}}U($),B.forEach(U);let te=B.length,j=$;for(let F=0;F<te;F++){let S=B[F];$=$.concat(S)}function Q(F,S,C){return S||console.error("THREE.ExtrudeGeometry: vec does not exist"),F.clone().addScaledVector(S,C)}let J=$.length;function fe(F,S,C){let z,L,ee,V=F.x-S.x,K=F.y-S.y,de=C.x-F.x,Me=C.y-F.y,me=V*V+K*K,Ee=V*Me-K*de;if(Math.abs(Ee)>Number.EPSILON){let Ue=Math.sqrt(me),Fe=Math.sqrt(de*de+Me*Me),Qe=S.x-K/Ue,ct=S.y+V/Ue,rt=((C.x-Me/Fe-Qe)*Me-(C.y+de/Fe-ct)*de)/(V*Me-K*de);z=Qe+V*rt-F.x,L=ct+K*rt-F.y;let be=z*z+L*L;if(be<=2)return new ue(z,L);ee=Math.sqrt(be/2)}else{let Ue=!1;V>Number.EPSILON?de>Number.EPSILON&&(Ue=!0):V<-Number.EPSILON?de<-Number.EPSILON&&(Ue=!0):Math.sign(K)===Math.sign(Me)&&(Ue=!0),Ue?(z=-K,L=V,ee=Math.sqrt(me)):(z=V,L=K,ee=Math.sqrt(me/2))}return new ue(z/ee,L/ee)}let re=[];for(let F=0,S=j.length,C=S-1,z=F+1;F<S;F++,C++,z++)C===S&&(C=0),z===S&&(z=0),re[F]=fe(j[F],j[C],j[z]);let xe=[],Ie,Re,De=re.concat();for(let F=0,S=te;F<S;F++){let C=B[F];Ie=[];for(let z=0,L=C.length,ee=L-1,V=z+1;z<L;z++,ee++,V++)ee===L&&(ee=0),V===L&&(V=0),Ie[z]=fe(C[z],C[ee],C[V]);xe.push(Ie),De=De.concat(Ie)}if(m===0)Re=Ci.triangulateShape(j,B);else{let F=[],S=[];for(let C=0;C<m;C++){let z=C/m,L=p*Math.cos(z*Math.PI/2),ee=f*Math.sin(z*Math.PI/2)+g;for(let V=0,K=j.length;V<K;V++){let de=Q(j[V],re[V],ee);Ge(de.x,de.y,-L),z===0&&F.push(de)}for(let V=0,K=te;V<K;V++){let de=B[V];Ie=xe[V];let Me=[];for(let me=0,Ee=de.length;me<Ee;me++){let Ue=Q(de[me],Ie[me],ee);Ge(Ue.x,Ue.y,-L),z===0&&Me.push(Ue)}z===0&&S.push(Me)}}Re=Ci.triangulateShape(F,S)}let he=Re.length,oe=f+g;for(let F=0;F<J;F++){let S=d?Q($[F],De[F],oe):$[F];H?(R.copy(M.normals[0]).multiplyScalar(S.x),E.copy(M.binormals[0]).multiplyScalar(S.y),O.copy(y[0]).add(R).add(E),Ge(O.x,O.y,O.z)):Ge(S.x,S.y,0)}for(let F=1;F<=h;F++)for(let S=0;S<J;S++){let C=d?Q($[S],De[S],oe):$[S];H?(R.copy(M.normals[F]).multiplyScalar(C.x),E.copy(M.binormals[F]).multiplyScalar(C.y),O.copy(y[F]).add(R).add(E),Ge(O.x,O.y,O.z)):Ge(C.x,C.y,u/h*F)}for(let F=m-1;F>=0;F--){let S=F/m,C=p*Math.cos(S*Math.PI/2),z=f*Math.sin(S*Math.PI/2)+g;for(let L=0,ee=j.length;L<ee;L++){let V=Q(j[L],re[L],z);Ge(V.x,V.y,u+C)}for(let L=0,ee=B.length;L<ee;L++){let V=B[L];Ie=xe[L];for(let K=0,de=V.length;K<de;K++){let Me=Q(V[K],Ie[K],z);H?Ge(Me.x,Me.y+y[h-1].y,y[h-1].x+C):Ge(Me.x,Me.y,u+C)}}}function ie(F,S){let C=F.length;for(;--C>=0;){let z=C,L=C-1;L<0&&(L=F.length-1);for(let ee=0,V=h+2*m;ee<V;ee++){let K=J*ee,de=J*(ee+1);w(S+z+K,S+L+K,S+L+de,S+z+de)}}}function Ge(F,S,C){l.push(F),l.push(S),l.push(C)}function $e(F,S,C){T(F),T(S),T(C);let z=i.length/3,L=_.generateTopUV(n,i,z-3,z-2,z-1);W(L[0]),W(L[1]),W(L[2])}function w(F,S,C,z){T(F),T(S),T(z),T(S),T(C),T(z);let L=i.length/3,ee=_.generateSideWallUV(n,i,L-6,L-3,L-2,L-1);W(ee[0]),W(ee[1]),W(ee[3]),W(ee[1]),W(ee[2]),W(ee[3])}function T(F){i.push(l[3*F+0]),i.push(l[3*F+1]),i.push(l[3*F+2])}function W(F){s.push(F.x),s.push(F.y)}(function(){let F=i.length/3;if(d){let S=0,C=J*S;for(let z=0;z<he;z++){let L=Re[z];$e(L[2]+C,L[1]+C,L[0]+C)}S=h+2*m,C=J*S;for(let z=0;z<he;z++){let L=Re[z];$e(L[0]+C,L[1]+C,L[2]+C)}}else{for(let S=0;S<he;S++){let C=Re[S];$e(C[2],C[1],C[0])}for(let S=0;S<he;S++){let C=Re[S];$e(C[0]+J*h,C[1]+J*h,C[2]+J*h)}}n.addGroup(F,i.length/3-F,0)})(),(function(){let F=i.length/3,S=0;ie(j,S),S+=j.length;for(let C=0,z=B.length;C<z;C++){let L=B[C];ie(L,S),S+=L.length}n.addGroup(F,i.length/3-F,1)})()}this.setAttribute("position",new Ye(i,3)),this.setAttribute("uv",new Ye(s,2)),this.computeVertexNormals()}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}toJSON(){let e=super.toJSON();return(function(t,n,i){if(i.shapes=[],Array.isArray(t))for(let s=0,a=t.length;s<a;s++){let o=t[s];i.shapes.push(o.uuid)}else i.shapes.push(t.uuid);return i.options=Object.assign({},n),n.extrudePath!==void 0&&(i.options.extrudePath=n.extrudePath.toJSON()),i})(this.parameters.shapes,this.parameters.options,e)}static fromJSON(e,t){let n=[];for(let s=0,a=e.shapes.length;s<a;s++){let o=t[e.shapes[s]];n.push(o)}let i=e.options.extrudePath;return i!==void 0&&(e.options.extrudePath=new fl[i.type]().fromJSON(i)),new r(n,e.options)}},y0={generateTopUV:function(r,e,t,n,i){let s=e[3*t],a=e[3*t+1],o=e[3*n],l=e[3*n+1],c=e[3*i],h=e[3*i+1];return[new ue(s,a),new ue(o,l),new ue(c,h)]},generateSideWallUV:function(r,e,t,n,i,s){let a=e[3*t],o=e[3*t+1],l=e[3*t+2],c=e[3*n],h=e[3*n+1],u=e[3*n+2],d=e[3*i],p=e[3*i+1],f=e[3*i+2],g=e[3*s],m=e[3*s+1],v=e[3*s+2];return Math.abs(o-h)<Math.abs(a-c)?[new ue(a,1-l),new ue(c,1-u),new ue(d,1-f),new ue(g,1-v)]:[new ue(o,1-l),new ue(h,1-u),new ue(p,1-f),new ue(m,1-v)]}},vl=class r extends Pr{constructor(e=1,t=0){let n=(1+Math.sqrt(5))/2;super([-1,n,0,1,n,0,-1,-n,0,1,-n,0,0,-1,n,0,1,n,0,-1,-n,0,1,-n,n,0,-1,n,0,1,-n,0,-1,-n,0,1],[0,11,5,0,5,1,0,1,7,0,7,10,0,10,11,1,5,9,5,11,4,11,10,2,10,7,6,7,1,8,3,9,4,3,4,2,3,2,6,3,6,8,3,8,9,4,9,5,2,4,11,6,2,10,8,6,7,9,8,1],e,t),this.type="IcosahedronGeometry",this.parameters={radius:e,detail:t}}static fromJSON(e){return new r(e.radius,e.detail)}},Jn=class r extends pt{constructor(e=[new ue(0,-.5),new ue(.5,0),new ue(0,.5)],t=12,n=0,i=2*Math.PI){super(),this.type="LatheGeometry",this.parameters={points:e,segments:t,phiStart:n,phiLength:i},t=Math.floor(t),i=at(i,0,2*Math.PI);let s=[],a=[],o=[],l=[],c=[],h=1/t,u=new b,d=new ue,p=new b,f=new b,g=new b,m=0,v=0;for(let _=0;_<=e.length-1;_++)switch(_){case 0:m=e[_+1].x-e[_].x,v=e[_+1].y-e[_].y,p.x=1*v,p.y=-m,p.z=0*v,g.copy(p),p.normalize(),l.push(p.x,p.y,p.z);break;case e.length-1:l.push(g.x,g.y,g.z);break;default:m=e[_+1].x-e[_].x,v=e[_+1].y-e[_].y,p.x=1*v,p.y=-m,p.z=0*v,f.copy(p),p.x+=g.x,p.y+=g.y,p.z+=g.z,p.normalize(),l.push(p.x,p.y,p.z),g.copy(f)}for(let _=0;_<=t;_++){let y=n+_*h*i,M=Math.sin(y),E=Math.cos(y);for(let R=0;R<=e.length-1;R++){u.x=e[R].x*M,u.y=e[R].y,u.z=e[R].x*E,a.push(u.x,u.y,u.z),d.x=_/t,d.y=R/(e.length-1),o.push(d.x,d.y);let O=l[3*R+0]*M,H=l[3*R+1],N=l[3*R+0]*E;c.push(O,H,N)}}for(let _=0;_<t;_++)for(let y=0;y<e.length-1;y++){let M=y+_*e.length,E=M,R=M+e.length,O=M+e.length+1,H=M+1;s.push(E,R,H),s.push(O,H,R)}this.setIndex(s),this.setAttribute("position",new Ye(a,3)),this.setAttribute("uv",new Ye(o,2)),this.setAttribute("normal",new Ye(c,3))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new r(e.points,e.segments,e.phiStart,e.phiLength)}},_l=class r extends Pr{constructor(e=1,t=0){super([1,0,0,-1,0,0,0,1,0,0,-1,0,0,0,1,0,0,-1],[0,2,4,0,4,3,0,3,5,0,5,2,1,2,5,1,5,3,1,3,4,1,4,2],e,t),this.type="OctahedronGeometry",this.parameters={radius:e,detail:t}}static fromJSON(e){return new r(e.radius,e.detail)}},Mn=class r extends pt{constructor(e=1,t=1,n=1,i=1){super(),this.type="PlaneGeometry",this.parameters={width:e,height:t,widthSegments:n,heightSegments:i};let s=e/2,a=t/2,o=Math.floor(n),l=Math.floor(i),c=o+1,h=l+1,u=e/o,d=t/l,p=[],f=[],g=[],m=[];for(let v=0;v<h;v++){let _=v*d-a;for(let y=0;y<c;y++){let M=y*u-s;f.push(M,-_,0),g.push(0,0,1),m.push(y/o),m.push(1-v/l)}}for(let v=0;v<l;v++)for(let _=0;_<o;_++){let y=_+c*v,M=_+c*(v+1),E=_+1+c*(v+1),R=_+1+c*v;p.push(y,M,R),p.push(M,E,R)}this.setIndex(p),this.setAttribute("position",new Ye(f,3)),this.setAttribute("normal",new Ye(g,3)),this.setAttribute("uv",new Ye(m,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new r(e.width,e.height,e.widthSegments,e.heightSegments)}},yl=class r extends pt{constructor(e=.5,t=1,n=32,i=1,s=0,a=2*Math.PI){super(),this.type="RingGeometry",this.parameters={innerRadius:e,outerRadius:t,thetaSegments:n,phiSegments:i,thetaStart:s,thetaLength:a},n=Math.max(3,n);let o=[],l=[],c=[],h=[],u=e,d=(t-e)/(i=Math.max(1,i)),p=new b,f=new ue;for(let g=0;g<=i;g++){for(let m=0;m<=n;m++){let v=s+m/n*a;p.x=u*Math.cos(v),p.y=u*Math.sin(v),l.push(p.x,p.y,p.z),c.push(0,0,1),f.x=(p.x/t+1)/2,f.y=(p.y/t+1)/2,h.push(f.x,f.y)}u+=d}for(let g=0;g<i;g++){let m=g*(n+1);for(let v=0;v<n;v++){let _=v+m,y=_,M=_+n+1,E=_+n+2,R=_+1;o.push(y,M,R),o.push(M,E,R)}}this.setIndex(o),this.setAttribute("position",new Ye(l,3)),this.setAttribute("normal",new Ye(c,3)),this.setAttribute("uv",new Ye(h,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new r(e.innerRadius,e.outerRadius,e.thetaSegments,e.phiSegments,e.thetaStart,e.thetaLength)}},xl=class r extends pt{constructor(e=new Wa([new ue(0,.5),new ue(-.5,-.5),new ue(.5,-.5)]),t=12){super(),this.type="ShapeGeometry",this.parameters={shapes:e,curveSegments:t};let n=[],i=[],s=[],a=[],o=0,l=0;if(Array.isArray(e)===!1)c(e);else for(let h=0;h<e.length;h++)c(e[h]),this.addGroup(o,l,h),o+=l,l=0;function c(h){let u=i.length/3,d=h.extractPoints(t),p=d.shape,f=d.holes;Ci.isClockWise(p)===!1&&(p=p.reverse());for(let m=0,v=f.length;m<v;m++){let _=f[m];Ci.isClockWise(_)===!0&&(f[m]=_.reverse())}let g=Ci.triangulateShape(p,f);for(let m=0,v=f.length;m<v;m++){let _=f[m];p=p.concat(_)}for(let m=0,v=p.length;m<v;m++){let _=p[m];i.push(_.x,_.y,0),s.push(0,0,1),a.push(_.x,_.y)}for(let m=0,v=g.length;m<v;m++){let _=g[m],y=_[0]+u,M=_[1]+u,E=_[2]+u;n.push(y,M,E),l+=3}}this.setIndex(n),this.setAttribute("position",new Ye(i,3)),this.setAttribute("normal",new Ye(s,3)),this.setAttribute("uv",new Ye(a,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}toJSON(){let e=super.toJSON();return(function(t,n){if(n.shapes=[],Array.isArray(t))for(let i=0,s=t.length;i<s;i++){let a=t[i];n.shapes.push(a.uuid)}else n.shapes.push(t.uuid);return n})(this.parameters.shapes,e)}static fromJSON(e,t){let n=[];for(let i=0,s=e.shapes.length;i<s;i++){let a=t[e.shapes[i]];n.push(a)}return new r(n,e.curveSegments)}},_i=class r extends pt{constructor(e=1,t=32,n=16,i=0,s=2*Math.PI,a=0,o=Math.PI){super(),this.type="SphereGeometry",this.parameters={radius:e,widthSegments:t,heightSegments:n,phiStart:i,phiLength:s,thetaStart:a,thetaLength:o},t=Math.max(3,Math.floor(t)),n=Math.max(2,Math.floor(n));let l=Math.min(a+o,Math.PI),c=0,h=[],u=new b,d=new b,p=[],f=[],g=[],m=[];for(let v=0;v<=n;v++){let _=[],y=v/n,M=0;v===0&&a===0?M=.5/t:v===n&&l===Math.PI&&(M=-.5/t);for(let E=0;E<=t;E++){let R=E/t;u.x=-e*Math.cos(i+R*s)*Math.sin(a+y*o),u.y=e*Math.cos(a+y*o),u.z=e*Math.sin(i+R*s)*Math.sin(a+y*o),f.push(u.x,u.y,u.z),d.copy(u).normalize(),g.push(d.x,d.y,d.z),m.push(R+M,1-y),_.push(c++)}h.push(_)}for(let v=0;v<n;v++)for(let _=0;_<t;_++){let y=h[v][_+1],M=h[v][_],E=h[v+1][_],R=h[v+1][_+1];(v!==0||a>0)&&p.push(y,M,R),(v!==n-1||l<Math.PI)&&p.push(M,E,R)}this.setIndex(p),this.setAttribute("position",new Ye(f,3)),this.setAttribute("normal",new Ye(g,3)),this.setAttribute("uv",new Ye(m,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new r(e.radius,e.widthSegments,e.heightSegments,e.phiStart,e.phiLength,e.thetaStart,e.thetaLength)}},Ml=class r extends Pr{constructor(e=1,t=0){super([1,1,1,-1,-1,1,-1,1,-1,1,-1,-1],[2,1,0,0,3,2,1,3,0,2,3,1],e,t),this.type="TetrahedronGeometry",this.parameters={radius:e,detail:t}}static fromJSON(e){return new r(e.radius,e.detail)}},or=class r extends pt{constructor(e=1,t=.4,n=12,i=48,s=2*Math.PI){super(),this.type="TorusGeometry",this.parameters={radius:e,tube:t,radialSegments:n,tubularSegments:i,arc:s},n=Math.floor(n),i=Math.floor(i);let a=[],o=[],l=[],c=[],h=new b,u=new b,d=new b;for(let p=0;p<=n;p++)for(let f=0;f<=i;f++){let g=f/i*s,m=p/n*Math.PI*2;u.x=(e+t*Math.cos(m))*Math.cos(g),u.y=(e+t*Math.cos(m))*Math.sin(g),u.z=t*Math.sin(m),o.push(u.x,u.y,u.z),h.x=e*Math.cos(g),h.y=e*Math.sin(g),d.subVectors(u,h).normalize(),l.push(d.x,d.y,d.z),c.push(f/i),c.push(p/n)}for(let p=1;p<=n;p++)for(let f=1;f<=i;f++){let g=(i+1)*p+f-1,m=(i+1)*(p-1)+f-1,v=(i+1)*(p-1)+f,_=(i+1)*p+f;a.push(g,m,_),a.push(m,v,_)}this.setIndex(a),this.setAttribute("position",new Ye(o,3)),this.setAttribute("normal",new Ye(l,3)),this.setAttribute("uv",new Ye(c,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new r(e.radius,e.tube,e.radialSegments,e.tubularSegments,e.arc)}},Sl=class r extends pt{constructor(e=1,t=.4,n=64,i=8,s=2,a=3){super(),this.type="TorusKnotGeometry",this.parameters={radius:e,tube:t,tubularSegments:n,radialSegments:i,p:s,q:a},n=Math.floor(n),i=Math.floor(i);let o=[],l=[],c=[],h=[],u=new b,d=new b,p=new b,f=new b,g=new b,m=new b,v=new b;for(let y=0;y<=n;++y){let M=y/n*s*Math.PI*2;_(M,s,a,e,p),_(M+.01,s,a,e,f),m.subVectors(f,p),v.addVectors(f,p),g.crossVectors(m,v),v.crossVectors(g,m),g.normalize(),v.normalize();for(let E=0;E<=i;++E){let R=E/i*Math.PI*2,O=-t*Math.cos(R),H=t*Math.sin(R);u.x=p.x+(O*v.x+H*g.x),u.y=p.y+(O*v.y+H*g.y),u.z=p.z+(O*v.z+H*g.z),l.push(u.x,u.y,u.z),d.subVectors(u,p).normalize(),c.push(d.x,d.y,d.z),h.push(y/n),h.push(E/i)}}for(let y=1;y<=n;y++)for(let M=1;M<=i;M++){let E=(i+1)*(y-1)+(M-1),R=(i+1)*y+(M-1),O=(i+1)*y+M,H=(i+1)*(y-1)+M;o.push(E,R,H),o.push(R,O,H)}function _(y,M,E,R,O){let H=Math.cos(y),N=Math.sin(y),$=E/M*y,B=Math.cos($);O.x=R*(2+B)*.5*H,O.y=R*(2+B)*N*.5,O.z=R*Math.sin($)*.5}this.setIndex(o),this.setAttribute("position",new Ye(l,3)),this.setAttribute("normal",new Ye(c,3)),this.setAttribute("uv",new Ye(h,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new r(e.radius,e.tube,e.tubularSegments,e.radialSegments,e.p,e.q)}},bl=class r extends pt{constructor(e=new Ha(new b(-1,-1,0),new b(-1,1,0),new b(1,1,0)),t=64,n=1,i=8,s=!1){super(),this.type="TubeGeometry",this.parameters={path:e,tubularSegments:t,radius:n,radialSegments:i,closed:s};let a=e.computeFrenetFrames(t,s);this.tangents=a.tangents,this.normals=a.normals,this.binormals=a.binormals;let o=new b,l=new b,c=new ue,h=new b,u=[],d=[],p=[],f=[];function g(m){h=e.getPointAt(m/t,h);let v=a.normals[m],_=a.binormals[m];for(let y=0;y<=i;y++){let M=y/i*Math.PI*2,E=Math.sin(M),R=-Math.cos(M);l.x=R*v.x+E*_.x,l.y=R*v.y+E*_.y,l.z=R*v.z+E*_.z,l.normalize(),d.push(l.x,l.y,l.z),o.x=h.x+n*l.x,o.y=h.y+n*l.y,o.z=h.z+n*l.z,u.push(o.x,o.y,o.z)}}(function(){for(let m=0;m<t;m++)g(m);g(s===!1?t:0),(function(){for(let m=0;m<=t;m++)for(let v=0;v<=i;v++)c.x=m/t,c.y=v/i,p.push(c.x,c.y)})(),(function(){for(let m=1;m<=t;m++)for(let v=1;v<=i;v++){let _=(i+1)*(m-1)+(v-1),y=(i+1)*m+(v-1),M=(i+1)*m+v,E=(i+1)*(m-1)+v;f.push(_,y,E),f.push(y,M,E)}})()})(),this.setIndex(f),this.setAttribute("position",new Ye(u,3)),this.setAttribute("normal",new Ye(d,3)),this.setAttribute("uv",new Ye(p,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}toJSON(){let e=super.toJSON();return e.path=this.parameters.path.toJSON(),e}static fromJSON(e){return new r(new fl[e.path.type]().fromJSON(e.path),e.tubularSegments,e.radius,e.radialSegments,e.closed)}},Tl=class extends pt{constructor(e=null){if(super(),this.type="WireframeGeometry",this.parameters={geometry:e},e!==null){let t=[],n=new Set,i=new b,s=new b;if(e.index!==null){let a=e.attributes.position,o=e.index,l=e.groups;l.length===0&&(l=[{start:0,count:o.count,materialIndex:0}]);for(let c=0,h=l.length;c<h;++c){let u=l[c],d=u.start;for(let p=d,f=d+u.count;p<f;p+=3)for(let g=0;g<3;g++){let m=o.getX(p+g),v=o.getX(p+(g+1)%3);i.fromBufferAttribute(a,m),s.fromBufferAttribute(a,v),fp(i,s,n)===!0&&(t.push(i.x,i.y,i.z),t.push(s.x,s.y,s.z))}}}else{let a=e.attributes.position;for(let o=0,l=a.count/3;o<l;o++)for(let c=0;c<3;c++){let h=3*o+c,u=3*o+(c+1)%3;i.fromBufferAttribute(a,h),s.fromBufferAttribute(a,u),fp(i,s,n)===!0&&(t.push(i.x,i.y,i.z),t.push(s.x,s.y,s.z))}}this.setAttribute("position",new Ye(t,3))}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}};function fp(r,e,t){let n=`${r.x},${r.y},${r.z}-${e.x},${e.y},${e.z}`,i=`${e.x},${e.y},${e.z}-${r.x},${r.y},${r.z}`;return t.has(n)!==!0&&t.has(i)!==!0&&(t.add(n),t.add(i),!0)}var g_=Object.freeze({__proto__:null,BoxGeometry:cn,CapsuleGeometry:al,CircleGeometry:vi,ConeGeometry:ol,CylinderGeometry:Rt,DodecahedronGeometry:ll,EdgesGeometry:cl,ExtrudeGeometry:gl,IcosahedronGeometry:vl,LatheGeometry:Jn,OctahedronGeometry:_l,PlaneGeometry:Mn,PolyhedronGeometry:Pr,RingGeometry:yl,ShapeGeometry:xl,SphereGeometry:_i,TetrahedronGeometry:Ml,TorusGeometry:or,TorusKnotGeometry:Sl,TubeGeometry:bl,WireframeGeometry:Tl});var qe=class extends zn{constructor(e){super(),this.isMeshStandardMaterial=!0,this.type="MeshStandardMaterial",this.defines={STANDARD:""},this.color=new we(16777215),this.roughness=1,this.metalness=0,this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.emissive=new we(0),this.emissiveIntensity=1,this.emissiveMap=null,this.bumpMap=null,this.bumpScale=1,this.normalMap=null,this.normalMapType=0,this.normalScale=new ue(1,1),this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.roughnessMap=null,this.metalnessMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new pn,this.envMapIntensity=1,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.flatShading=!1,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.defines={STANDARD:""},this.color.copy(e.color),this.roughness=e.roughness,this.metalness=e.metalness,this.map=e.map,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.emissive.copy(e.emissive),this.emissiveMap=e.emissiveMap,this.emissiveIntensity=e.emissiveIntensity,this.bumpMap=e.bumpMap,this.bumpScale=e.bumpScale,this.normalMap=e.normalMap,this.normalMapType=e.normalMapType,this.normalScale.copy(e.normalScale),this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.roughnessMap=e.roughnessMap,this.metalnessMap=e.metalnessMap,this.alphaMap=e.alphaMap,this.envMap=e.envMap,this.envMapRotation.copy(e.envMapRotation),this.envMapIntensity=e.envMapIntensity,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.flatShading=e.flatShading,this.fog=e.fog,this}},Hn=class extends qe{constructor(e){super(),this.isMeshPhysicalMaterial=!0,this.defines={STANDARD:"",PHYSICAL:""},this.type="MeshPhysicalMaterial",this.anisotropyRotation=0,this.anisotropyMap=null,this.clearcoatMap=null,this.clearcoatRoughness=0,this.clearcoatRoughnessMap=null,this.clearcoatNormalScale=new ue(1,1),this.clearcoatNormalMap=null,this.ior=1.5,Object.defineProperty(this,"reflectivity",{get:function(){return at(2.5*(this.ior-1)/(this.ior+1),0,1)},set:function(t){this.ior=(1+.4*t)/(1-.4*t)}}),this.iridescenceMap=null,this.iridescenceIOR=1.3,this.iridescenceThicknessRange=[100,400],this.iridescenceThicknessMap=null,this.sheenColor=new we(0),this.sheenColorMap=null,this.sheenRoughness=1,this.sheenRoughnessMap=null,this.transmissionMap=null,this.thickness=0,this.thicknessMap=null,this.attenuationDistance=1/0,this.attenuationColor=new we(1,1,1),this.specularIntensity=1,this.specularIntensityMap=null,this.specularColor=new we(1,1,1),this.specularColorMap=null,this._anisotropy=0,this._clearcoat=0,this._dispersion=0,this._iridescence=0,this._sheen=0,this._transmission=0,this.setValues(e)}get anisotropy(){return this._anisotropy}set anisotropy(e){this._anisotropy>0!=e>0&&this.version++,this._anisotropy=e}get clearcoat(){return this._clearcoat}set clearcoat(e){this._clearcoat>0!=e>0&&this.version++,this._clearcoat=e}get iridescence(){return this._iridescence}set iridescence(e){this._iridescence>0!=e>0&&this.version++,this._iridescence=e}get dispersion(){return this._dispersion}set dispersion(e){this._dispersion>0!=e>0&&this.version++,this._dispersion=e}get sheen(){return this._sheen}set sheen(e){this._sheen>0!=e>0&&this.version++,this._sheen=e}get transmission(){return this._transmission}set transmission(e){this._transmission>0!=e>0&&this.version++,this._transmission=e}copy(e){return super.copy(e),this.defines={STANDARD:"",PHYSICAL:""},this.anisotropy=e.anisotropy,this.anisotropyRotation=e.anisotropyRotation,this.anisotropyMap=e.anisotropyMap,this.clearcoat=e.clearcoat,this.clearcoatMap=e.clearcoatMap,this.clearcoatRoughness=e.clearcoatRoughness,this.clearcoatRoughnessMap=e.clearcoatRoughnessMap,this.clearcoatNormalMap=e.clearcoatNormalMap,this.clearcoatNormalScale.copy(e.clearcoatNormalScale),this.dispersion=e.dispersion,this.ior=e.ior,this.iridescence=e.iridescence,this.iridescenceMap=e.iridescenceMap,this.iridescenceIOR=e.iridescenceIOR,this.iridescenceThicknessRange=[...e.iridescenceThicknessRange],this.iridescenceThicknessMap=e.iridescenceThicknessMap,this.sheen=e.sheen,this.sheenColor.copy(e.sheenColor),this.sheenColorMap=e.sheenColorMap,this.sheenRoughness=e.sheenRoughness,this.sheenRoughnessMap=e.sheenRoughnessMap,this.transmission=e.transmission,this.transmissionMap=e.transmissionMap,this.thickness=e.thickness,this.thicknessMap=e.thicknessMap,this.attenuationDistance=e.attenuationDistance,this.attenuationColor.copy(e.attenuationColor),this.specularIntensity=e.specularIntensity,this.specularIntensityMap=e.specularIntensityMap,this.specularColor.copy(e.specularColor),this.specularColorMap=e.specularColorMap,this}};var El=class extends zn{constructor(e){super(),this.isMeshDepthMaterial=!0,this.type="MeshDepthMaterial",this.depthPacking=3200,this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.wireframe=!1,this.wireframeLinewidth=1,this.setValues(e)}copy(e){return super.copy(e),this.depthPacking=e.depthPacking,this.map=e.map,this.alphaMap=e.alphaMap,this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this}},wl=class extends zn{constructor(e){super(),this.isMeshDistanceMaterial=!0,this.type="MeshDistanceMaterial",this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.setValues(e)}copy(e){return super.copy(e),this.map=e.map,this.alphaMap=e.alphaMap,this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this}};function Ko(r,e){return r&&r.constructor!==e?typeof e.BYTES_PER_ELEMENT=="number"?new e(r):Array.prototype.slice.call(r):r}function x0(r){return ArrayBuffer.isView(r)&&!(r instanceof DataView)}function M0(r){let e=r.length,t=new Array(e);for(let n=0;n!==e;++n)t[n]=n;return t.sort(function(n,i){return r[n]-r[i]}),t}function mp(r,e,t){let n=r.length,i=new r.constructor(n);for(let s=0,a=0;a!==n;++s){let o=t[s]*e;for(let l=0;l!==e;++l)i[a++]=r[o+l]}return i}function yf(r,e,t,n){let i=1,s=r[0];for(;s!==void 0&&s[n]===void 0;)s=r[i++];if(s===void 0)return;let a=s[n];if(a!==void 0)if(Array.isArray(a))do a=s[n],a!==void 0&&(e.push(s.time),t.push(...a)),s=r[i++];while(s!==void 0);else if(a.toArray!==void 0)do a=s[n],a!==void 0&&(e.push(s.time),a.toArray(t,t.length)),s=r[i++];while(s!==void 0);else do a=s[n],a!==void 0&&(e.push(s.time),t.push(a)),s=r[i++];while(s!==void 0)}var lr=class{constructor(e,t,n,i){this.parameterPositions=e,this._cachedIndex=0,this.resultBuffer=i!==void 0?i:new t.constructor(n),this.sampleValues=t,this.valueSize=n,this.settings=null,this.DefaultSettings_={}}evaluate(e){let t=this.parameterPositions,n=this._cachedIndex,i=t[n],s=t[n-1];n:{e:{let a;t:{i:if(!(e<i)){for(let o=n+2;;){if(i===void 0){if(e<s)break i;return n=t.length,this._cachedIndex=n,this.copySampleValue_(n-1)}if(n===o)break;if(s=i,i=t[++n],e<i)break e}a=t.length;break t}if(!(e>=s)){let o=t[1];e<o&&(n=2,s=o);for(let l=n-2;;){if(s===void 0)return this._cachedIndex=0,this.copySampleValue_(0);if(n===l)break;if(i=s,s=t[--n-1],e>=s)break e}a=n,n=0;break t}break n}for(;n<a;){let o=n+a>>>1;e<t[o]?a=o:n=o+1}if(i=t[n],s=t[n-1],s===void 0)return this._cachedIndex=0,this.copySampleValue_(0);if(i===void 0)return n=t.length,this._cachedIndex=n,this.copySampleValue_(n-1)}this._cachedIndex=n,this.intervalChanged_(n,s,i)}return this.interpolate_(n,s,e,i)}getSettings_(){return this.settings||this.DefaultSettings_}copySampleValue_(e){let t=this.resultBuffer,n=this.sampleValues,i=this.valueSize,s=e*i;for(let a=0;a!==i;++a)t[a]=n[s+a];return t}interpolate_(){throw new Error("call to abstract method")}intervalChanged_(){}},Al=class extends lr{constructor(e,t,n,i){super(e,t,n,i),this._weightPrev=-0,this._offsetPrev=-0,this._weightNext=-0,this._offsetNext=-0,this.DefaultSettings_={endingStart:ah,endingEnd:ah}}intervalChanged_(e,t,n){let i=this.parameterPositions,s=e-2,a=e+1,o=i[s],l=i[a];if(o===void 0)switch(this.getSettings_().endingStart){case oh:s=e,o=2*t-n;break;case lh:s=i.length-2,o=t+i[s]-i[s+1];break;default:s=e,o=n}if(l===void 0)switch(this.getSettings_().endingEnd){case oh:a=e,l=2*n-t;break;case lh:a=1,l=n+i[1]-i[0];break;default:a=e-1,l=t}let c=.5*(n-t),h=this.valueSize;this._weightPrev=c/(t-o),this._weightNext=c/(l-n),this._offsetPrev=s*h,this._offsetNext=a*h}interpolate_(e,t,n,i){let s=this.resultBuffer,a=this.sampleValues,o=this.valueSize,l=e*o,c=l-o,h=this._offsetPrev,u=this._offsetNext,d=this._weightPrev,p=this._weightNext,f=(n-t)/(i-t),g=f*f,m=g*f,v=-d*m+2*d*g-d*f,_=(1+d)*m+(-1.5-2*d)*g+(-.5+d)*f+1,y=(-1-p)*m+(1.5+p)*g+.5*f,M=p*m-p*g;for(let E=0;E!==o;++E)s[E]=v*a[h+E]+_*a[c+E]+y*a[l+E]+M*a[u+E];return s}},Rl=class extends lr{constructor(e,t,n,i){super(e,t,n,i)}interpolate_(e,t,n,i){let s=this.resultBuffer,a=this.sampleValues,o=this.valueSize,l=e*o,c=l-o,h=(n-t)/(i-t),u=1-h;for(let d=0;d!==o;++d)s[d]=a[c+d]*u+a[l+d]*h;return s}},Cl=class extends lr{constructor(e,t,n,i){super(e,t,n,i)}interpolate_(e){return this.copySampleValue_(e-1)}},On=class{constructor(e,t,n,i){if(e===void 0)throw new Error("THREE.KeyframeTrack: track name is undefined");if(t===void 0||t.length===0)throw new Error("THREE.KeyframeTrack: no keyframes in track named "+e);this.name=e,this.times=Ko(t,this.TimeBufferType),this.values=Ko(n,this.ValueBufferType),this.setInterpolation(i||this.DefaultInterpolation)}static toJSON(e){let t=e.constructor,n;if(t.toJSON!==this.toJSON)n=t.toJSON(e);else{n={name:e.name,times:Ko(e.times,Array),values:Ko(e.values,Array)};let i=e.getInterpolation();i!==e.DefaultInterpolation&&(n.interpolation=i)}return n.type=e.ValueTypeName,n}InterpolantFactoryMethodDiscrete(e){return new Cl(this.times,this.values,this.getValueSize(),e)}InterpolantFactoryMethodLinear(e){return new Rl(this.times,this.values,this.getValueSize(),e)}InterpolantFactoryMethodSmooth(e){return new Al(this.times,this.values,this.getValueSize(),e)}setInterpolation(e){let t;switch(e){case Vr:t=this.InterpolantFactoryMethodDiscrete;break;case Wr:t=this.InterpolantFactoryMethodLinear;break;case Zo:t=this.InterpolantFactoryMethodSmooth}if(t===void 0){let n="unsupported interpolation for "+this.ValueTypeName+" keyframe track named "+this.name;if(this.createInterpolant===void 0){if(e===this.DefaultInterpolation)throw new Error(n);this.setInterpolation(this.DefaultInterpolation)}return console.warn("THREE.KeyframeTrack:",n),this}return this.createInterpolant=t,this}getInterpolation(){switch(this.createInterpolant){case this.InterpolantFactoryMethodDiscrete:return Vr;case this.InterpolantFactoryMethodLinear:return Wr;case this.InterpolantFactoryMethodSmooth:return Zo}}getValueSize(){return this.values.length/this.times.length}shift(e){if(e!==0){let t=this.times;for(let n=0,i=t.length;n!==i;++n)t[n]+=e}return this}scale(e){if(e!==1){let t=this.times;for(let n=0,i=t.length;n!==i;++n)t[n]*=e}return this}trim(e,t){let n=this.times,i=n.length,s=0,a=i-1;for(;s!==i&&n[s]<e;)++s;for(;a!==-1&&n[a]>t;)--a;if(++a,s!==0||a!==i){s>=a&&(a=Math.max(a,1),s=a-1);let o=this.getValueSize();this.times=n.slice(s,a),this.values=this.values.slice(s*o,a*o)}return this}validate(){let e=!0,t=this.getValueSize();t-Math.floor(t)!==0&&(console.error("THREE.KeyframeTrack: Invalid value size in track.",this),e=!1);let n=this.times,i=this.values,s=n.length;s===0&&(console.error("THREE.KeyframeTrack: Track is empty.",this),e=!1);let a=null;for(let o=0;o!==s;o++){let l=n[o];if(typeof l=="number"&&isNaN(l)){console.error("THREE.KeyframeTrack: Time is not a valid number.",this,o,l),e=!1;break}if(a!==null&&a>l){console.error("THREE.KeyframeTrack: Out of order keys.",this,o,l,a),e=!1;break}a=l}if(i!==void 0&&x0(i))for(let o=0,l=i.length;o!==l;++o){let c=i[o];if(isNaN(c)){console.error("THREE.KeyframeTrack: Value is not a valid number.",this,o,c),e=!1;break}}return e}optimize(){let e=this.times.slice(),t=this.values.slice(),n=this.getValueSize(),i=this.getInterpolation()===Zo,s=e.length-1,a=1;for(let o=1;o<s;++o){let l=!1,c=e[o];if(c!==e[o+1]&&(o!==1||c!==e[0]))if(i)l=!0;else{let h=o*n,u=h-n,d=h+n;for(let p=0;p!==n;++p){let f=t[h+p];if(f!==t[u+p]||f!==t[d+p]){l=!0;break}}}if(l){if(o!==a){e[a]=e[o];let h=o*n,u=a*n;for(let d=0;d!==n;++d)t[u+d]=t[h+d]}++a}}if(s>0){e[a]=e[s];for(let o=s*n,l=a*n,c=0;c!==n;++c)t[l+c]=t[o+c];++a}return a!==e.length?(this.times=e.slice(0,a),this.values=t.slice(0,a*n)):(this.times=e,this.values=t),this}clone(){let e=this.times.slice(),t=this.values.slice(),n=new this.constructor(this.name,e,t);return n.createInterpolant=this.createInterpolant,n}};On.prototype.ValueTypeName="",On.prototype.TimeBufferType=Float32Array,On.prototype.ValueBufferType=Float32Array,On.prototype.DefaultInterpolation=Wr;var tr=class extends On{constructor(e,t,n){super(e,t,n)}};tr.prototype.ValueTypeName="bool",tr.prototype.ValueBufferType=Array,tr.prototype.DefaultInterpolation=Vr,tr.prototype.InterpolantFactoryMethodLinear=void 0,tr.prototype.InterpolantFactoryMethodSmooth=void 0;var Ya=class extends On{constructor(e,t,n,i){super(e,t,n,i)}};Ya.prototype.ValueTypeName="color";var Pi=class extends On{constructor(e,t,n,i){super(e,t,n,i)}};Pi.prototype.ValueTypeName="number";var Il=class extends lr{constructor(e,t,n,i){super(e,t,n,i)}interpolate_(e,t,n,i){let s=this.resultBuffer,a=this.sampleValues,o=this.valueSize,l=(n-t)/(i-t),c=e*o;for(let h=c+o;c!==h;c+=4)kt.slerpFlat(s,0,a,c-o,a,c,l);return s}},Li=class extends On{constructor(e,t,n,i){super(e,t,n,i)}InterpolantFactoryMethodLinear(e){return new Il(this.times,this.values,this.getValueSize(),e)}};Li.prototype.ValueTypeName="quaternion",Li.prototype.InterpolantFactoryMethodSmooth=void 0;var nr=class extends On{constructor(e,t,n){super(e,t,n)}};nr.prototype.ValueTypeName="string",nr.prototype.ValueBufferType=Array,nr.prototype.DefaultInterpolation=Vr,nr.prototype.InterpolantFactoryMethodLinear=void 0,nr.prototype.InterpolantFactoryMethodSmooth=void 0;var Di=class extends On{constructor(e,t,n,i){super(e,t,n,i)}};Di.prototype.ValueTypeName="vector";var Ka=class{constructor(e="",t=-1,n=[],i=2500){this.name=e,this.tracks=n,this.duration=t,this.blendMode=i,this.uuid=si(),this.userData={},this.duration<0&&this.resetDuration()}static parse(e){let t=[],n=e.tracks,i=1/(e.fps||1);for(let a=0,o=n.length;a!==o;++a)t.push(S0(n[a]).scale(i));let s=new this(e.name,e.duration,t,e.blendMode);return s.uuid=e.uuid,s.userData=JSON.parse(e.userData||"{}"),s}static toJSON(e){let t=[],n=e.tracks,i={name:e.name,duration:e.duration,tracks:t,uuid:e.uuid,blendMode:e.blendMode,userData:JSON.stringify(e.userData)};for(let s=0,a=n.length;s!==a;++s)t.push(On.toJSON(n[s]));return i}static CreateFromMorphTargetSequence(e,t,n,i){let s=t.length,a=[];for(let o=0;o<s;o++){let l=[],c=[];l.push((o+s-1)%s,o,(o+1)%s),c.push(0,1,0);let h=M0(l);l=mp(l,1,h),c=mp(c,1,h),i||l[0]!==0||(l.push(s),c.push(c[0])),a.push(new Pi(".morphTargetInfluences["+t[o].name+"]",l,c).scale(1/n))}return new this(e,-1,a)}static findByName(e,t){let n=e;if(!Array.isArray(e)){let i=e;n=i.geometry&&i.geometry.animations||i.animations}for(let i=0;i<n.length;i++)if(n[i].name===t)return n[i];return null}static CreateClipsFromMorphTargetSequences(e,t,n){let i={},s=/^([\w-]*?)([\d]+)$/;for(let o=0,l=e.length;o<l;o++){let c=e[o],h=c.name.match(s);if(h&&h.length>1){let u=h[1],d=i[u];d||(i[u]=d=[]),d.push(c)}}let a=[];for(let o in i)a.push(this.CreateFromMorphTargetSequence(o,i[o],t,n));return a}static parseAnimation(e,t){if(console.warn("THREE.AnimationClip: parseAnimation() is deprecated and will be removed with r185"),!e)return console.error("THREE.AnimationClip: No animation in JSONLoader data."),null;let n=function(h,u,d,p,f){if(d.length!==0){let g=[],m=[];yf(d,g,m,p),g.length!==0&&f.push(new h(u,g,m))}},i=[],s=e.name||"default",a=e.fps||30,o=e.blendMode,l=e.length||-1,c=e.hierarchy||[];for(let h=0;h<c.length;h++){let u=c[h].keys;if(u&&u.length!==0)if(u[0].morphTargets){let d={},p;for(p=0;p<u.length;p++)if(u[p].morphTargets)for(let f=0;f<u[p].morphTargets.length;f++)d[u[p].morphTargets[f]]=-1;for(let f in d){let g=[],m=[];for(let v=0;v!==u[p].morphTargets.length;++v){let _=u[p];g.push(_.time),m.push(_.morphTarget===f?1:0)}i.push(new Pi(".morphTargetInfluence["+f+"]",g,m))}l=d.length*a}else{let d=".bones["+t[h].name+"]";n(Di,d+".position",u,"pos",i),n(Li,d+".quaternion",u,"rot",i),n(Di,d+".scale",u,"scl",i)}}return i.length===0?null:new this(s,l,i,o)}resetDuration(){let e=0;for(let t=0,n=this.tracks.length;t!==n;++t){let i=this.tracks[t];e=Math.max(e,i.times[i.times.length-1])}return this.duration=e,this}trim(){for(let e=0;e<this.tracks.length;e++)this.tracks[e].trim(0,this.duration);return this}validate(){let e=!0;for(let t=0;t<this.tracks.length;t++)e=e&&this.tracks[t].validate();return e}optimize(){for(let e=0;e<this.tracks.length;e++)this.tracks[e].optimize();return this}clone(){let e=[];for(let n=0;n<this.tracks.length;n++)e.push(this.tracks[n].clone());let t=new this.constructor(this.name,this.duration,e,this.blendMode);return t.userData=JSON.parse(JSON.stringify(this.userData)),t}toJSON(){return this.constructor.toJSON(this)}};function S0(r){if(r.type===void 0)throw new Error("THREE.KeyframeTrack: track type undefined, can not parse");let e=(function(t){switch(t.toLowerCase()){case"scalar":case"double":case"float":case"number":case"integer":return Pi;case"vector":case"vector2":case"vector3":case"vector4":return Di;case"color":return Ya;case"quaternion":return Li;case"bool":case"boolean":return tr;case"string":return nr}throw new Error("THREE.KeyframeTrack: Unsupported typeName: "+t)})(r.type);if(r.times===void 0){let t=[],n=[];yf(r.keys,t,n,"value"),r.times=t,r.values=n}return e.parse!==void 0?e.parse(r):new e(r.name,r.times,r.values,r.interpolation)}var Ii={enabled:!1,files:{},add:function(r,e){this.enabled!==!1&&(this.files[r]=e)},get:function(r){if(this.enabled!==!1)return this.files[r]},remove:function(r){delete this.files[r]},clear:function(){this.files={}}},Pl=class{constructor(e,t,n){let i=this,s,a=!1,o=0,l=0,c=[];this.onStart=void 0,this.onLoad=e,this.onProgress=t,this.onError=n,this.abortController=new AbortController,this.itemStart=function(h){l++,a===!1&&i.onStart!==void 0&&i.onStart(h,o,l),a=!0},this.itemEnd=function(h){o++,i.onProgress!==void 0&&i.onProgress(h,o,l),o===l&&(a=!1,i.onLoad!==void 0&&i.onLoad())},this.itemError=function(h){i.onError!==void 0&&i.onError(h)},this.resolveURL=function(h){return s?s(h):h},this.setURLModifier=function(h){return s=h,this},this.addHandler=function(h,u){return c.push(h,u),this},this.removeHandler=function(h){let u=c.indexOf(h);return u!==-1&&c.splice(u,2),this},this.getHandler=function(h){for(let u=0,d=c.length;u<d;u+=2){let p=c[u],f=c[u+1];if(p.global&&(p.lastIndex=0),p.test(h))return f}return null},this.abort=function(){return this.abortController.abort(),this.abortController=new AbortController,this}}},xf=new Pl,Ni=class{constructor(e){this.manager=e!==void 0?e:xf,this.crossOrigin="anonymous",this.withCredentials=!1,this.path="",this.resourcePath="",this.requestHeader={}}load(){}loadAsync(e,t){let n=this;return new Promise(function(i,s){n.load(e,i,t,s)})}parse(){}setCrossOrigin(e){return this.crossOrigin=e,this}setWithCredentials(e){return this.withCredentials=e,this}setPath(e){return this.path=e,this}setResourcePath(e){return this.resourcePath=e,this}setRequestHeader(e){return this.requestHeader=e,this}abort(){return this}};Ni.DEFAULT_MATERIAL_NAME="__DEFAULT";var Qi={},mh=class extends Error{constructor(e,t){super(e),this.response=t}},Vs=class extends Ni{constructor(e){super(e),this.mimeType="",this.responseType="",this._abortController=new AbortController}load(e,t,n,i){e===void 0&&(e=""),this.path!==void 0&&(e=this.path+e),e=this.manager.resolveURL(e);let s=Ii.get(`file:${e}`);if(s!==void 0)return this.manager.itemStart(e),setTimeout(()=>{t&&t(s),this.manager.itemEnd(e)},0),s;if(Qi[e]!==void 0)return void Qi[e].push({onLoad:t,onProgress:n,onError:i});Qi[e]=[],Qi[e].push({onLoad:t,onProgress:n,onError:i});let a=new Request(e,{headers:new Headers(this.requestHeader),credentials:this.withCredentials?"include":"same-origin",signal:typeof AbortSignal.any=="function"?AbortSignal.any([this._abortController.signal,this.manager.abortController.signal]):this._abortController.signal}),o=this.mimeType,l=this.responseType;fetch(a).then(c=>{if(c.status===200||c.status===0){if(c.status===0&&console.warn("THREE.FileLoader: HTTP Status 0 received."),typeof ReadableStream=="undefined"||c.body===void 0||c.body.getReader===void 0)return c;let h=Qi[e],u=c.body.getReader(),d=c.headers.get("X-File-Size")||c.headers.get("Content-Length"),p=d?parseInt(d):0,f=p!==0,g=0,m=new ReadableStream({start(v){(function _(){u.read().then(({done:y,value:M})=>{if(y)v.close();else{g+=M.byteLength;let E=new ProgressEvent("progress",{lengthComputable:f,loaded:g,total:p});for(let R=0,O=h.length;R<O;R++){let H=h[R];H.onProgress&&H.onProgress(E)}v.enqueue(M),_()}},y=>{v.error(y)})})()}});return new Response(m)}throw new mh(`fetch for "${c.url}" responded with ${c.status}: ${c.statusText}`,c)}).then(c=>{switch(l){case"arraybuffer":return c.arrayBuffer();case"blob":return c.blob();case"document":return c.text().then(h=>new DOMParser().parseFromString(h,o));case"json":return c.json();default:if(o==="")return c.text();{let h=/charset="?([^;"\s]*)"?/i.exec(o),u=h&&h[1]?h[1].toLowerCase():void 0,d=new TextDecoder(u);return c.arrayBuffer().then(p=>d.decode(p))}}}).then(c=>{Ii.add(`file:${e}`,c);let h=Qi[e];delete Qi[e];for(let u=0,d=h.length;u<d;u++){let p=h[u];p.onLoad&&p.onLoad(c)}}).catch(c=>{let h=Qi[e];if(h===void 0)throw this.manager.itemError(e),c;delete Qi[e];for(let u=0,d=h.length;u<d;u++){let p=h[u];p.onError&&p.onError(c)}this.manager.itemError(e)}).finally(()=>{this.manager.itemEnd(e)}),this.manager.itemStart(e)}setResponseType(e){return this.responseType=e,this}setMimeType(e){return this.mimeType=e,this}abort(){return this._abortController.abort(),this._abortController=new AbortController,this}};var As=new WeakMap,Ll=class extends Ni{constructor(e){super(e)}load(e,t,n,i){this.path!==void 0&&(e=this.path+e),e=this.manager.resolveURL(e);let s=this,a=Ii.get(`image:${e}`);if(a!==void 0){if(a.complete===!0)s.manager.itemStart(e),setTimeout(function(){t&&t(a),s.manager.itemEnd(e)},0);else{let u=As.get(a);u===void 0&&(u=[],As.set(a,u)),u.push({onLoad:t,onError:i})}return a}let o=Ps("img");function l(){h(),t&&t(this);let u=As.get(this)||[];for(let d=0;d<u.length;d++){let p=u[d];p.onLoad&&p.onLoad(this)}As.delete(this),s.manager.itemEnd(e)}function c(u){h(),i&&i(u),Ii.remove(`image:${e}`);let d=As.get(this)||[];for(let p=0;p<d.length;p++){let f=d[p];f.onError&&f.onError(u)}As.delete(this),s.manager.itemError(e),s.manager.itemEnd(e)}function h(){o.removeEventListener("load",l,!1),o.removeEventListener("error",c,!1)}return o.addEventListener("load",l,!1),o.addEventListener("error",c,!1),e.slice(0,5)!=="data:"&&this.crossOrigin!==void 0&&(o.crossOrigin=this.crossOrigin),Ii.add(`image:${e}`,o),s.manager.itemStart(e),o.src=e,o}};var Za=class extends Ni{constructor(e){super(e)}load(e,t,n,i){let s=new Qt,a=new Ll(this.manager);return a.setCrossOrigin(this.crossOrigin),a.setPath(this.path),a.load(e,function(o){s.image=o,s.needsUpdate=!0,t!==void 0&&t(s)},n,i),s}},Kr=class extends Ut{constructor(e,t=1){super(),this.isLight=!0,this.type="Light",this.color=new we(e),this.intensity=t}dispose(){}copy(e,t){return super.copy(e,t),this.color.copy(e.color),this.intensity=e.intensity,this}toJSON(e){let t=super.toJSON(e);return t.object.color=this.color.getHex(),t.object.intensity=this.intensity,this.groundColor!==void 0&&(t.object.groundColor=this.groundColor.getHex()),this.distance!==void 0&&(t.object.distance=this.distance),this.angle!==void 0&&(t.object.angle=this.angle),this.decay!==void 0&&(t.object.decay=this.decay),this.penumbra!==void 0&&(t.object.penumbra=this.penumbra),this.shadow!==void 0&&(t.object.shadow=this.shadow.toJSON()),this.target!==void 0&&(t.object.target=this.target.uuid),t}},$a=class extends Kr{constructor(e,t,n){super(e,n),this.isHemisphereLight=!0,this.type="HemisphereLight",this.position.copy(Ut.DEFAULT_UP),this.updateMatrix(),this.groundColor=new we(t)}copy(e,t){return super.copy(e,t),this.groundColor.copy(e.groundColor),this}},th=new Ne,gp=new b,vp=new b,Ja=class{constructor(e){this.camera=e,this.intensity=1,this.bias=0,this.normalBias=0,this.radius=1,this.blurSamples=8,this.mapSize=new ue(512,512),this.mapType=Bi,this.map=null,this.mapPass=null,this.matrix=new Ne,this.autoUpdate=!0,this.needsUpdate=!1,this._frustum=new Ir,this._frameExtents=new ue(1,1),this._viewportCount=1,this._viewports=[new mt(0,0,1,1)]}getViewportCount(){return this._viewportCount}getFrustum(){return this._frustum}updateMatrices(e){let t=this.camera,n=this.matrix;gp.setFromMatrixPosition(e.matrixWorld),t.position.copy(gp),vp.setFromMatrixPosition(e.target.matrixWorld),t.lookAt(vp),t.updateMatrixWorld(),th.multiplyMatrices(t.projectionMatrix,t.matrixWorldInverse),this._frustum.setFromProjectionMatrix(th,t.coordinateSystem,t.reversedDepth),t.reversedDepth?n.set(.5,0,0,.5,0,.5,0,.5,0,0,1,0,0,0,0,1):n.set(.5,0,0,.5,0,.5,0,.5,0,0,.5,.5,0,0,0,1),n.multiply(th)}getViewport(e){return this._viewports[e]}getFrameExtents(){return this._frameExtents}dispose(){this.map&&this.map.dispose(),this.mapPass&&this.mapPass.dispose()}copy(e){return this.camera=e.camera.clone(),this.intensity=e.intensity,this.bias=e.bias,this.radius=e.radius,this.autoUpdate=e.autoUpdate,this.needsUpdate=e.needsUpdate,this.normalBias=e.normalBias,this.blurSamples=e.blurSamples,this.mapSize.copy(e.mapSize),this}clone(){return new this.constructor().copy(this)}toJSON(){let e={};return this.intensity!==1&&(e.intensity=this.intensity),this.bias!==0&&(e.bias=this.bias),this.normalBias!==0&&(e.normalBias=this.normalBias),this.radius!==1&&(e.radius=this.radius),this.mapSize.x===512&&this.mapSize.y===512||(e.mapSize=this.mapSize.toArray()),e.camera=this.camera.toJSON(!1).object,delete e.camera.matrix,e}},gh=class extends Ja{constructor(){super(new Kt(50,1,.5,500)),this.isSpotLightShadow=!0,this.focus=1,this.aspect=1}updateMatrices(e){let t=this.camera,n=2*Xr*e.angle*this.focus,i=this.mapSize.width/this.mapSize.height*this.aspect,s=e.distance||t.far;n===t.fov&&i===t.aspect&&s===t.far||(t.fov=n,t.aspect=i,t.far=s,t.updateProjectionMatrix()),super.updateMatrices(e)}copy(e){return super.copy(e),this.focus=e.focus,this}},Qa=class extends Kr{constructor(e,t,n=0,i=Math.PI/3,s=0,a=2){super(e,t),this.isSpotLight=!0,this.type="SpotLight",this.position.copy(Ut.DEFAULT_UP),this.updateMatrix(),this.target=new Ut,this.distance=n,this.angle=i,this.penumbra=s,this.decay=a,this.map=null,this.shadow=new gh}get power(){return this.intensity*Math.PI}set power(e){this.intensity=e/Math.PI}dispose(){this.shadow.dispose()}copy(e,t){return super.copy(e,t),this.distance=e.distance,this.angle=e.angle,this.penumbra=e.penumbra,this.decay=e.decay,this.target=e.target.clone(),this.shadow=e.shadow.clone(),this}},_p=new Ne,ya=new b,nh=new b,vh=class extends Ja{constructor(){super(new Kt(90,1,.5,500)),this.isPointLightShadow=!0,this._frameExtents=new ue(4,2),this._viewportCount=6,this._viewports=[new mt(2,1,1,1),new mt(0,1,1,1),new mt(3,1,1,1),new mt(1,1,1,1),new mt(3,0,1,1),new mt(1,0,1,1)],this._cubeDirections=[new b(1,0,0),new b(-1,0,0),new b(0,0,1),new b(0,0,-1),new b(0,1,0),new b(0,-1,0)],this._cubeUps=[new b(0,1,0),new b(0,1,0),new b(0,1,0),new b(0,1,0),new b(0,0,1),new b(0,0,-1)]}updateMatrices(e,t=0){let n=this.camera,i=this.matrix,s=e.distance||n.far;s!==n.far&&(n.far=s,n.updateProjectionMatrix()),ya.setFromMatrixPosition(e.matrixWorld),n.position.copy(ya),nh.copy(n.position),nh.add(this._cubeDirections[t]),n.up.copy(this._cubeUps[t]),n.lookAt(nh),n.updateMatrixWorld(),i.makeTranslation(-ya.x,-ya.y,-ya.z),_p.multiplyMatrices(n.projectionMatrix,n.matrixWorldInverse),this._frustum.setFromProjectionMatrix(_p,n.coordinateSystem,n.reversedDepth)}},eo=class extends Kr{constructor(e,t,n=0,i=2){super(e,t),this.isPointLight=!0,this.type="PointLight",this.distance=n,this.decay=i,this.shadow=new vh}get power(){return 4*this.intensity*Math.PI}set power(e){this.intensity=e/(4*Math.PI)}dispose(){this.shadow.dispose()}copy(e,t){return super.copy(e,t),this.distance=e.distance,this.decay=e.decay,this.shadow=e.shadow.clone(),this}},cr=class extends Ns{constructor(e=-1,t=1,n=1,i=-1,s=.1,a=2e3){super(),this.isOrthographicCamera=!0,this.type="OrthographicCamera",this.zoom=1,this.view=null,this.left=e,this.right=t,this.top=n,this.bottom=i,this.near=s,this.far=a,this.updateProjectionMatrix()}copy(e,t){return super.copy(e,t),this.left=e.left,this.right=e.right,this.top=e.top,this.bottom=e.bottom,this.near=e.near,this.far=e.far,this.zoom=e.zoom,this.view=e.view===null?null:Object.assign({},e.view),this}setViewOffset(e,t,n,i,s,a){this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=e,this.view.fullHeight=t,this.view.offsetX=n,this.view.offsetY=i,this.view.width=s,this.view.height=a,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){let e=(this.right-this.left)/(2*this.zoom),t=(this.top-this.bottom)/(2*this.zoom),n=(this.right+this.left)/2,i=(this.top+this.bottom)/2,s=n-e,a=n+e,o=i+t,l=i-t;if(this.view!==null&&this.view.enabled){let c=(this.right-this.left)/this.view.fullWidth/this.zoom,h=(this.top-this.bottom)/this.view.fullHeight/this.zoom;s+=c*this.view.offsetX,a=s+c*this.view.width,o-=h*this.view.offsetY,l=o-h*this.view.height}this.projectionMatrix.makeOrthographic(s,a,o,l,this.near,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(e){let t=super.toJSON(e);return t.object.zoom=this.zoom,t.object.left=this.left,t.object.right=this.right,t.object.top=this.top,t.object.bottom=this.bottom,t.object.near=this.near,t.object.far=this.far,this.view!==null&&(t.object.view=Object.assign({},this.view)),t}},_h=class extends Ja{constructor(){super(new cr(-5,5,5,-5,.5,500)),this.isDirectionalLightShadow=!0}},Lr=class extends Kr{constructor(e,t){super(e,t),this.isDirectionalLight=!0,this.type="DirectionalLight",this.position.copy(Ut.DEFAULT_UP),this.updateMatrix(),this.target=new Ut,this.shadow=new _h}dispose(){this.shadow.dispose()}copy(e){return super.copy(e),this.target=e.target.clone(),this.shadow=e.shadow.clone(),this}};var hr=class{static extractUrlBase(e){let t=e.lastIndexOf("/");return t===-1?"./":e.slice(0,t+1)}static resolveURL(e,t){return typeof e!="string"||e===""?"":(/^https?:\/\//i.test(t)&&/^\//.test(e)&&(t=t.replace(/(^https?:\/\/[^\/]+).*/i,"$1")),/^(https?:)?\/\//i.test(e)||/^data:.*,.*$/i.test(e)||/^blob:.*$/i.test(e)?e:t+e)}};var ih=new WeakMap,to=class extends Ni{constructor(e){super(e),this.isImageBitmapLoader=!0,typeof createImageBitmap=="undefined"&&console.warn("THREE.ImageBitmapLoader: createImageBitmap() not supported."),typeof fetch=="undefined"&&console.warn("THREE.ImageBitmapLoader: fetch() not supported."),this.options={premultiplyAlpha:"none"},this._abortController=new AbortController}setOptions(e){return this.options=e,this}load(e,t,n,i){e===void 0&&(e=""),this.path!==void 0&&(e=this.path+e),e=this.manager.resolveURL(e);let s=this,a=Ii.get(`image-bitmap:${e}`);if(a!==void 0)return s.manager.itemStart(e),a.then?void a.then(c=>{if(ih.has(a)!==!0)return t&&t(c),s.manager.itemEnd(e),c;i&&i(ih.get(a)),s.manager.itemError(e),s.manager.itemEnd(e)}):(setTimeout(function(){t&&t(a),s.manager.itemEnd(e)},0),a);let o={};o.credentials=this.crossOrigin==="anonymous"?"same-origin":"include",o.headers=this.requestHeader,o.signal=typeof AbortSignal.any=="function"?AbortSignal.any([this._abortController.signal,this.manager.abortController.signal]):this._abortController.signal;let l=fetch(e,o).then(function(c){return c.blob()}).then(function(c){return createImageBitmap(c,Object.assign(s.options,{colorSpaceConversion:"none"}))}).then(function(c){return Ii.add(`image-bitmap:${e}`,c),t&&t(c),s.manager.itemEnd(e),c}).catch(function(c){i&&i(c),ih.set(l,c),Ii.remove(`image-bitmap:${e}`),s.manager.itemError(e),s.manager.itemEnd(e)});Ii.add(`image-bitmap:${e}`,l),s.manager.itemStart(e)}abort(){return this._abortController.abort(),this._abortController=new AbortController,this}};var v_=new Ne,__=new Ne,y_=new Ne;var Dl=class extends Kt{constructor(e=[]){super(),this.isArrayCamera=!0,this.isMultiViewCamera=!1,this.cameras=e}};var x_=new b,M_=new kt,S_=new b,b_=new b,T_=new b;var E_=new b,w_=new kt,A_=new b,R_=new b;var uu="\\[\\]\\.:\\/",b0=new RegExp("["+uu+"]","g"),rh="[^"+uu+"]",T0="[^"+uu.replace("\\.","")+"]",E0=new RegExp("^"+/((?:WC+[\/:])*)/.source.replace("WC",rh)+/(WCOD+)?/.source.replace("WCOD",T0)+/(?:\.(WC+)(?:\[(.+)\])?)?/.source.replace("WC",rh)+/\.(WC+)(?:\[(.+)\])?/.source.replace("WC",rh)+"$"),w0=["material","materials","bones","map"],At=class r{constructor(e,t,n){this.path=t,this.parsedPath=n||r.parseTrackName(t),this.node=r.findNode(e,this.parsedPath.nodeName),this.rootNode=e,this.getValue=this._getValue_unbound,this.setValue=this._setValue_unbound}static create(e,t,n){return e&&e.isAnimationObjectGroup?new r.Composite(e,t,n):new r(e,t,n)}static sanitizeNodeName(e){return e.replace(/\s/g,"_").replace(b0,"")}static parseTrackName(e){let t=E0.exec(e);if(t===null)throw new Error("PropertyBinding: Cannot parse trackName: "+e);let n={nodeName:t[2],objectName:t[3],objectIndex:t[4],propertyName:t[5],propertyIndex:t[6]},i=n.nodeName&&n.nodeName.lastIndexOf(".");if(i!==void 0&&i!==-1){let s=n.nodeName.substring(i+1);w0.indexOf(s)!==-1&&(n.nodeName=n.nodeName.substring(0,i),n.objectName=s)}if(n.propertyName===null||n.propertyName.length===0)throw new Error("PropertyBinding: can not parse propertyName from trackName: "+e);return n}static findNode(e,t){if(t===void 0||t===""||t==="."||t===-1||t===e.name||t===e.uuid)return e;if(e.skeleton){let n=e.skeleton.getBoneByName(t);if(n!==void 0)return n}if(e.children){let n=function(s){for(let a=0;a<s.length;a++){let o=s[a];if(o.name===t||o.uuid===t)return o;let l=n(o.children);if(l)return l}return null},i=n(e.children);if(i)return i}return null}_getValue_unavailable(){}_setValue_unavailable(){}_getValue_direct(e,t){e[t]=this.targetObject[this.propertyName]}_getValue_array(e,t){let n=this.resolvedProperty;for(let i=0,s=n.length;i!==s;++i)e[t++]=n[i]}_getValue_arrayElement(e,t){e[t]=this.resolvedProperty[this.propertyIndex]}_getValue_toArray(e,t){this.resolvedProperty.toArray(e,t)}_setValue_direct(e,t){this.targetObject[this.propertyName]=e[t]}_setValue_direct_setNeedsUpdate(e,t){this.targetObject[this.propertyName]=e[t],this.targetObject.needsUpdate=!0}_setValue_direct_setMatrixWorldNeedsUpdate(e,t){this.targetObject[this.propertyName]=e[t],this.targetObject.matrixWorldNeedsUpdate=!0}_setValue_array(e,t){let n=this.resolvedProperty;for(let i=0,s=n.length;i!==s;++i)n[i]=e[t++]}_setValue_array_setNeedsUpdate(e,t){let n=this.resolvedProperty;for(let i=0,s=n.length;i!==s;++i)n[i]=e[t++];this.targetObject.needsUpdate=!0}_setValue_array_setMatrixWorldNeedsUpdate(e,t){let n=this.resolvedProperty;for(let i=0,s=n.length;i!==s;++i)n[i]=e[t++];this.targetObject.matrixWorldNeedsUpdate=!0}_setValue_arrayElement(e,t){this.resolvedProperty[this.propertyIndex]=e[t]}_setValue_arrayElement_setNeedsUpdate(e,t){this.resolvedProperty[this.propertyIndex]=e[t],this.targetObject.needsUpdate=!0}_setValue_arrayElement_setMatrixWorldNeedsUpdate(e,t){this.resolvedProperty[this.propertyIndex]=e[t],this.targetObject.matrixWorldNeedsUpdate=!0}_setValue_fromArray(e,t){this.resolvedProperty.fromArray(e,t)}_setValue_fromArray_setNeedsUpdate(e,t){this.resolvedProperty.fromArray(e,t),this.targetObject.needsUpdate=!0}_setValue_fromArray_setMatrixWorldNeedsUpdate(e,t){this.resolvedProperty.fromArray(e,t),this.targetObject.matrixWorldNeedsUpdate=!0}_getValue_unbound(e,t){this.bind(),this.getValue(e,t)}_setValue_unbound(e,t){this.bind(),this.setValue(e,t)}bind(){let e=this.node,t=this.parsedPath,n=t.objectName,i=t.propertyName,s=t.propertyIndex;if(e||(e=r.findNode(this.rootNode,t.nodeName),this.node=e),this.getValue=this._getValue_unavailable,this.setValue=this._setValue_unavailable,!e)return void console.warn("THREE.PropertyBinding: No target node found for track: "+this.path+".");if(n){let c=t.objectIndex;switch(n){case"materials":if(!e.material)return void console.error("THREE.PropertyBinding: Can not bind to material as node does not have a material.",this);if(!e.material.materials)return void console.error("THREE.PropertyBinding: Can not bind to material.materials as node.material does not have a materials array.",this);e=e.material.materials;break;case"bones":if(!e.skeleton)return void console.error("THREE.PropertyBinding: Can not bind to bones as node does not have a skeleton.",this);e=e.skeleton.bones;for(let h=0;h<e.length;h++)if(e[h].name===c){c=h;break}break;case"map":if("map"in e){e=e.map;break}if(!e.material)return void console.error("THREE.PropertyBinding: Can not bind to material as node does not have a material.",this);if(!e.material.map)return void console.error("THREE.PropertyBinding: Can not bind to material.map as node.material does not have a map.",this);e=e.material.map;break;default:if(e[n]===void 0)return void console.error("THREE.PropertyBinding: Can not bind to objectName of node undefined.",this);e=e[n]}if(c!==void 0){if(e[c]===void 0)return void console.error("THREE.PropertyBinding: Trying to bind to objectIndex of objectName, but is undefined.",this,e);e=e[c]}}let a=e[i];if(a===void 0){let c=t.nodeName;return void console.error("THREE.PropertyBinding: Trying to update property for track: "+c+"."+i+" but it wasn't found.",e)}let o=this.Versioning.None;this.targetObject=e,e.isMaterial===!0?o=this.Versioning.NeedsUpdate:e.isObject3D===!0&&(o=this.Versioning.MatrixWorldNeedsUpdate);let l=this.BindingType.Direct;if(s!==void 0){if(i==="morphTargetInfluences"){if(!e.geometry)return void console.error("THREE.PropertyBinding: Can not bind to morphTargetInfluences because node does not have a geometry.",this);if(!e.geometry.morphAttributes)return void console.error("THREE.PropertyBinding: Can not bind to morphTargetInfluences because node does not have a geometry.morphAttributes.",this);e.morphTargetDictionary[s]!==void 0&&(s=e.morphTargetDictionary[s])}l=this.BindingType.ArrayElement,this.resolvedProperty=a,this.propertyIndex=s}else a.fromArray!==void 0&&a.toArray!==void 0?(l=this.BindingType.HasFromToArray,this.resolvedProperty=a):Array.isArray(a)?(l=this.BindingType.EntireArray,this.resolvedProperty=a):this.propertyName=i;this.getValue=this.GetterByBindingType[l],this.setValue=this.SetterByBindingTypeAndVersioning[l][o]}unbind(){this.node=null,this.getValue=this._getValue_unbound,this.setValue=this._setValue_unbound}};At.Composite=class{constructor(r,e,t){let n=t||At.parseTrackName(e);this._targetGroup=r,this._bindings=r.subscribe_(e,n)}getValue(r,e){this.bind();let t=this._targetGroup.nCachedObjects_,n=this._bindings[t];n!==void 0&&n.getValue(r,e)}setValue(r,e){let t=this._bindings;for(let n=this._targetGroup.nCachedObjects_,i=t.length;n!==i;++n)t[n].setValue(r,e)}bind(){let r=this._bindings;for(let e=this._targetGroup.nCachedObjects_,t=r.length;e!==t;++e)r[e].bind()}unbind(){let r=this._bindings;for(let e=this._targetGroup.nCachedObjects_,t=r.length;e!==t;++e)r[e].unbind()}},At.prototype.BindingType={Direct:0,EntireArray:1,ArrayElement:2,HasFromToArray:3},At.prototype.Versioning={None:0,NeedsUpdate:1,MatrixWorldNeedsUpdate:2},At.prototype.GetterByBindingType=[At.prototype._getValue_direct,At.prototype._getValue_array,At.prototype._getValue_arrayElement,At.prototype._getValue_toArray],At.prototype.SetterByBindingTypeAndVersioning=[[At.prototype._setValue_direct,At.prototype._setValue_direct_setNeedsUpdate,At.prototype._setValue_direct_setMatrixWorldNeedsUpdate],[At.prototype._setValue_array,At.prototype._setValue_array_setNeedsUpdate,At.prototype._setValue_array_setMatrixWorldNeedsUpdate],[At.prototype._setValue_arrayElement,At.prototype._setValue_arrayElement_setNeedsUpdate,At.prototype._setValue_arrayElement_setMatrixWorldNeedsUpdate],[At.prototype._setValue_fromArray,At.prototype._setValue_fromArray_setNeedsUpdate,At.prototype._setValue_fromArray_setMatrixWorldNeedsUpdate]];var C_=new Float32Array(1);var I_=new Ne;var P_=new ue;var L_=new b,D_=new b,N_=new b,U_=new b,O_=new b,F_=new b,B_=new b;var k_=new b;var z_=new b,H_=new Ne,G_=new Ne;var V_=new b,W_=new we,X_=new we;var j_=new b,q_=new b,Y_=new b;var K_=new b,Z_=new Ns;var $_=new Pn;var J_=new b;function du(r,e,t,n){let i=(function(s){switch(s){case Bi:case Th:return{byteLength:1,components:1};case qs:case Eh:case Ys:return{byteLength:2,components:1};case jl:case ql:return{byteLength:2,components:4};case Qr:case Xl:case oi:return{byteLength:4,components:1};case wh:case Ah:return{byteLength:4,components:3}}throw new Error(`Unknown texture type ${s}.`)})(n);switch(t){case 1021:return r*e;case Yl:case Kl:return r*e/i.components*i.byteLength;case 1030:case 1031:return r*e*2/i.components*i.byteLength;case 1022:return r*e*3/i.components*i.byteLength;case li:case 1033:return r*e*4/i.components*i.byteLength;case 33776:case 33777:return Math.floor((r+3)/4)*Math.floor((e+3)/4)*8;case 33778:case 33779:return Math.floor((r+3)/4)*Math.floor((e+3)/4)*16;case 35841:case 35843:return Math.max(r,16)*Math.max(e,8)/4;case 35840:case 35842:return Math.max(r,8)*Math.max(e,8)/2;case 36196:case 37492:return Math.floor((r+3)/4)*Math.floor((e+3)/4)*8;case 37496:case 37808:return Math.floor((r+3)/4)*Math.floor((e+3)/4)*16;case 37809:return Math.floor((r+4)/5)*Math.floor((e+3)/4)*16;case 37810:return Math.floor((r+4)/5)*Math.floor((e+4)/5)*16;case 37811:return Math.floor((r+5)/6)*Math.floor((e+4)/5)*16;case 37812:return Math.floor((r+5)/6)*Math.floor((e+5)/6)*16;case 37813:return Math.floor((r+7)/8)*Math.floor((e+4)/5)*16;case 37814:return Math.floor((r+7)/8)*Math.floor((e+5)/6)*16;case 37815:return Math.floor((r+7)/8)*Math.floor((e+7)/8)*16;case 37816:return Math.floor((r+9)/10)*Math.floor((e+4)/5)*16;case 37817:return Math.floor((r+9)/10)*Math.floor((e+5)/6)*16;case 37818:return Math.floor((r+9)/10)*Math.floor((e+7)/8)*16;case 37819:return Math.floor((r+9)/10)*Math.floor((e+9)/10)*16;case 37820:return Math.floor((r+11)/12)*Math.floor((e+9)/10)*16;case 37821:return Math.floor((r+11)/12)*Math.floor((e+11)/12)*16;case 36492:case 36494:case 36495:return Math.ceil(r/4)*Math.ceil(e/4)*16;case 36283:case 36284:return Math.ceil(r/4)*Math.ceil(e/4)*8;case 36285:case 36286:return Math.ceil(r/4)*Math.ceil(e/4)*16}throw new Error(`Unable to determine texture byte length for ${t} format.`)}typeof __THREE_DEVTOOLS__!="undefined"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("register",{detail:{revision:"180"}})),typeof window!="undefined"&&(window.__THREE__?console.warn("WARNING: Multiple instances of Three.js being imported."):window.__THREE__="180");/**
 * @license
 * Copyright 2010-2025 Three.js Authors
 * SPDX-License-Identifier: MIT
 */function Wf(){let r=null,e=!1,t=null,n=null;function i(s,a){t(s,a),n=r.requestAnimationFrame(i)}return{start:function(){e!==!0&&t!==null&&(n=r.requestAnimationFrame(i),e=!0)},stop:function(){r.cancelAnimationFrame(n),e=!1},setAnimationLoop:function(s){t=s},setContext:function(s){r=s}}}function R0(r){let e=new WeakMap;return{get:function(t){return t.isInterleavedBufferAttribute&&(t=t.data),e.get(t)},remove:function(t){t.isInterleavedBufferAttribute&&(t=t.data);let n=e.get(t);n&&(r.deleteBuffer(n.buffer),e.delete(t))},update:function(t,n){if(t.isInterleavedBufferAttribute&&(t=t.data),t.isGLBufferAttribute){let s=e.get(t);return void((!s||s.version<t.version)&&e.set(t,{buffer:t.buffer,type:t.type,bytesPerElement:t.elementSize,version:t.version}))}let i=e.get(t);if(i===void 0)e.set(t,(function(s,a){let o=s.array,l=s.usage,c=o.byteLength,h=r.createBuffer(),u;if(r.bindBuffer(a,h),r.bufferData(a,o,l),s.onUploadCallback(),o instanceof Float32Array)u=r.FLOAT;else if(typeof Float16Array!="undefined"&&o instanceof Float16Array)u=r.HALF_FLOAT;else if(o instanceof Uint16Array)u=s.isFloat16BufferAttribute?r.HALF_FLOAT:r.UNSIGNED_SHORT;else if(o instanceof Int16Array)u=r.SHORT;else if(o instanceof Uint32Array)u=r.UNSIGNED_INT;else if(o instanceof Int32Array)u=r.INT;else if(o instanceof Int8Array)u=r.BYTE;else if(o instanceof Uint8Array)u=r.UNSIGNED_BYTE;else{if(!(o instanceof Uint8ClampedArray))throw new Error("THREE.WebGLAttributes: Unsupported buffer data format: "+o);u=r.UNSIGNED_BYTE}return{buffer:h,type:u,bytesPerElement:o.BYTES_PER_ELEMENT,version:s.version,size:c}})(t,n));else if(i.version<t.version){if(i.size!==t.array.byteLength)throw new Error("THREE.WebGLAttributes: The size of the buffer attribute's array buffer does not match the original size. Resizing buffer attributes is not supported.");(function(s,a,o){let l=a.array,c=a.updateRanges;if(r.bindBuffer(o,s),c.length===0)r.bufferSubData(o,0,l);else{c.sort((u,d)=>u.start-d.start);let h=0;for(let u=1;u<c.length;u++){let d=c[h],p=c[u];p.start<=d.start+d.count+1?d.count=Math.max(d.count,p.start+p.count-d.start):(++h,c[h]=p)}c.length=h+1;for(let u=0,d=c.length;u<d;u++){let p=c[u];r.bufferSubData(o,p.start*l.BYTES_PER_ELEMENT,l,p.start,p.count)}a.clearUpdateRanges()}a.onUploadCallback()})(i.buffer,t,n),i.version=t.version}}}}var ot={alphahash_fragment:`#ifdef USE_ALPHAHASH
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
}`},Te={common:{diffuse:{value:new we(16777215)},opacity:{value:1},map:{value:null},mapTransform:{value:new it},alphaMap:{value:null},alphaMapTransform:{value:new it},alphaTest:{value:0}},specularmap:{specularMap:{value:null},specularMapTransform:{value:new it}},envmap:{envMap:{value:null},envMapRotation:{value:new it},flipEnvMap:{value:-1},reflectivity:{value:1},ior:{value:1.5},refractionRatio:{value:.98}},aomap:{aoMap:{value:null},aoMapIntensity:{value:1},aoMapTransform:{value:new it}},lightmap:{lightMap:{value:null},lightMapIntensity:{value:1},lightMapTransform:{value:new it}},bumpmap:{bumpMap:{value:null},bumpMapTransform:{value:new it},bumpScale:{value:1}},normalmap:{normalMap:{value:null},normalMapTransform:{value:new it},normalScale:{value:new ue(1,1)}},displacementmap:{displacementMap:{value:null},displacementMapTransform:{value:new it},displacementScale:{value:1},displacementBias:{value:0}},emissivemap:{emissiveMap:{value:null},emissiveMapTransform:{value:new it}},metalnessmap:{metalnessMap:{value:null},metalnessMapTransform:{value:new it}},roughnessmap:{roughnessMap:{value:null},roughnessMapTransform:{value:new it}},gradientmap:{gradientMap:{value:null}},fog:{fogDensity:{value:25e-5},fogNear:{value:1},fogFar:{value:2e3},fogColor:{value:new we(16777215)}},lights:{ambientLightColor:{value:[]},lightProbe:{value:[]},directionalLights:{value:[],properties:{direction:{},color:{}}},directionalLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},directionalShadowMap:{value:[]},directionalShadowMatrix:{value:[]},spotLights:{value:[],properties:{color:{},position:{},direction:{},distance:{},coneCos:{},penumbraCos:{},decay:{}}},spotLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},spotLightMap:{value:[]},spotShadowMap:{value:[]},spotLightMatrix:{value:[]},pointLights:{value:[],properties:{color:{},position:{},decay:{},distance:{}}},pointLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{},shadowCameraNear:{},shadowCameraFar:{}}},pointShadowMap:{value:[]},pointShadowMatrix:{value:[]},hemisphereLights:{value:[],properties:{direction:{},skyColor:{},groundColor:{}}},rectAreaLights:{value:[],properties:{color:{},position:{},width:{},height:{}}},ltc_1:{value:null},ltc_2:{value:null}},points:{diffuse:{value:new we(16777215)},opacity:{value:1},size:{value:1},scale:{value:1},map:{value:null},alphaMap:{value:null},alphaMapTransform:{value:new it},alphaTest:{value:0},uvTransform:{value:new it}},sprite:{diffuse:{value:new we(16777215)},opacity:{value:1},center:{value:new ue(.5,.5)},rotation:{value:0},map:{value:null},mapTransform:{value:new it},alphaMap:{value:null},alphaMapTransform:{value:new it},alphaTest:{value:0}}},ki={basic:{uniforms:Sn([Te.common,Te.specularmap,Te.envmap,Te.aomap,Te.lightmap,Te.fog]),vertexShader:ot.meshbasic_vert,fragmentShader:ot.meshbasic_frag},lambert:{uniforms:Sn([Te.common,Te.specularmap,Te.envmap,Te.aomap,Te.lightmap,Te.emissivemap,Te.bumpmap,Te.normalmap,Te.displacementmap,Te.fog,Te.lights,{emissive:{value:new we(0)}}]),vertexShader:ot.meshlambert_vert,fragmentShader:ot.meshlambert_frag},phong:{uniforms:Sn([Te.common,Te.specularmap,Te.envmap,Te.aomap,Te.lightmap,Te.emissivemap,Te.bumpmap,Te.normalmap,Te.displacementmap,Te.fog,Te.lights,{emissive:{value:new we(0)},specular:{value:new we(1118481)},shininess:{value:30}}]),vertexShader:ot.meshphong_vert,fragmentShader:ot.meshphong_frag},standard:{uniforms:Sn([Te.common,Te.envmap,Te.aomap,Te.lightmap,Te.emissivemap,Te.bumpmap,Te.normalmap,Te.displacementmap,Te.roughnessmap,Te.metalnessmap,Te.fog,Te.lights,{emissive:{value:new we(0)},roughness:{value:1},metalness:{value:0},envMapIntensity:{value:1}}]),vertexShader:ot.meshphysical_vert,fragmentShader:ot.meshphysical_frag},toon:{uniforms:Sn([Te.common,Te.aomap,Te.lightmap,Te.emissivemap,Te.bumpmap,Te.normalmap,Te.displacementmap,Te.gradientmap,Te.fog,Te.lights,{emissive:{value:new we(0)}}]),vertexShader:ot.meshtoon_vert,fragmentShader:ot.meshtoon_frag},matcap:{uniforms:Sn([Te.common,Te.bumpmap,Te.normalmap,Te.displacementmap,Te.fog,{matcap:{value:null}}]),vertexShader:ot.meshmatcap_vert,fragmentShader:ot.meshmatcap_frag},points:{uniforms:Sn([Te.points,Te.fog]),vertexShader:ot.points_vert,fragmentShader:ot.points_frag},dashed:{uniforms:Sn([Te.common,Te.fog,{scale:{value:1},dashSize:{value:1},totalSize:{value:2}}]),vertexShader:ot.linedashed_vert,fragmentShader:ot.linedashed_frag},depth:{uniforms:Sn([Te.common,Te.displacementmap]),vertexShader:ot.depth_vert,fragmentShader:ot.depth_frag},normal:{uniforms:Sn([Te.common,Te.bumpmap,Te.normalmap,Te.displacementmap,{opacity:{value:1}}]),vertexShader:ot.meshnormal_vert,fragmentShader:ot.meshnormal_frag},sprite:{uniforms:Sn([Te.sprite,Te.fog]),vertexShader:ot.sprite_vert,fragmentShader:ot.sprite_frag},background:{uniforms:{uvTransform:{value:new it},t2D:{value:null},backgroundIntensity:{value:1}},vertexShader:ot.background_vert,fragmentShader:ot.background_frag},backgroundCube:{uniforms:{envMap:{value:null},flipEnvMap:{value:-1},backgroundBlurriness:{value:0},backgroundIntensity:{value:1},backgroundRotation:{value:new it}},vertexShader:ot.backgroundCube_vert,fragmentShader:ot.backgroundCube_frag},cube:{uniforms:{tCube:{value:null},tFlip:{value:-1},opacity:{value:1}},vertexShader:ot.cube_vert,fragmentShader:ot.cube_frag},equirect:{uniforms:{tEquirect:{value:null}},vertexShader:ot.equirect_vert,fragmentShader:ot.equirect_frag},distanceRGBA:{uniforms:Sn([Te.common,Te.displacementmap,{referencePosition:{value:new b},nearDistance:{value:1},farDistance:{value:1e3}}]),vertexShader:ot.distanceRGBA_vert,fragmentShader:ot.distanceRGBA_frag},shadow:{uniforms:Sn([Te.lights,Te.fog,{color:{value:new we(0)},opacity:{value:1}}]),vertexShader:ot.shadow_vert,fragmentShader:ot.shadow_frag}};ki.physical={uniforms:Sn([ki.standard.uniforms,{clearcoat:{value:0},clearcoatMap:{value:null},clearcoatMapTransform:{value:new it},clearcoatNormalMap:{value:null},clearcoatNormalMapTransform:{value:new it},clearcoatNormalScale:{value:new ue(1,1)},clearcoatRoughness:{value:0},clearcoatRoughnessMap:{value:null},clearcoatRoughnessMapTransform:{value:new it},dispersion:{value:0},iridescence:{value:0},iridescenceMap:{value:null},iridescenceMapTransform:{value:new it},iridescenceIOR:{value:1.3},iridescenceThicknessMinimum:{value:100},iridescenceThicknessMaximum:{value:400},iridescenceThicknessMap:{value:null},iridescenceThicknessMapTransform:{value:new it},sheen:{value:0},sheenColor:{value:new we(0)},sheenColorMap:{value:null},sheenColorMapTransform:{value:new it},sheenRoughness:{value:1},sheenRoughnessMap:{value:null},sheenRoughnessMapTransform:{value:new it},transmission:{value:0},transmissionMap:{value:null},transmissionMapTransform:{value:new it},transmissionSamplerSize:{value:new ue},transmissionSamplerMap:{value:null},thickness:{value:0},thicknessMap:{value:null},thicknessMapTransform:{value:new it},attenuationDistance:{value:0},attenuationColor:{value:new we(0)},specularColor:{value:new we(1,1,1)},specularColorMap:{value:null},specularColorMapTransform:{value:new it},specularIntensity:{value:1},specularIntensityMap:{value:null},specularIntensityMapTransform:{value:new it},anisotropyVector:{value:new ue},anisotropyMap:{value:null},anisotropyMapTransform:{value:new it}}]),vertexShader:ot.meshphysical_vert,fragmentShader:ot.meshphysical_frag};var ec={r:0,b:0,g:0},ns=new pn,C0=new Ne;function I0(r,e,t,n,i,s,a){let o=new we(0),l,c,h=s===!0?0:1,u=null,d=0,p=null;function f(m){let v=m.isScene===!0?m.background:null;return v&&v.isTexture&&(v=(m.backgroundBlurriness>0?t:e).get(v)),v}function g(m,v){m.getRGB(ec,cu(r)),n.buffers.color.setClear(ec.r,ec.g,ec.b,v,a)}return{getClearColor:function(){return o},setClearColor:function(m,v=1){o.set(m),h=v,g(o,h)},getClearAlpha:function(){return h},setClearAlpha:function(m){h=m,g(o,h)},render:function(m){let v=!1,_=f(m);_===null?g(o,h):_&&_.isColor&&(g(_,1),v=!0);let y=r.xr.getEnvironmentBlendMode();y==="additive"?n.buffers.color.setClear(0,0,0,1,a):y==="alpha-blend"&&n.buffers.color.setClear(0,0,0,0,a),(r.autoClear||v)&&(n.buffers.depth.setTest(!0),n.buffers.depth.setMask(!0),n.buffers.color.setMask(!0),r.clear(r.autoClearColor,r.autoClearDepth,r.autoClearStencil))},addToRenderList:function(m,v){let _=f(v);_&&(_.isCubeTexture||_.mapping===io)?(c===void 0&&(c=new Ce(new cn(1,1,1),new zt({name:"BackgroundCubeMaterial",uniforms:ts(ki.backgroundCube.uniforms),vertexShader:ki.backgroundCube.vertexShader,fragmentShader:ki.backgroundCube.fragmentShader,side:en,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),c.geometry.deleteAttribute("normal"),c.geometry.deleteAttribute("uv"),c.onBeforeRender=function(y,M,E){this.matrixWorld.copyPosition(E.matrixWorld)},Object.defineProperty(c.material,"envMap",{get:function(){return this.uniforms.envMap.value}}),i.update(c)),ns.copy(v.backgroundRotation),ns.x*=-1,ns.y*=-1,ns.z*=-1,_.isCubeTexture&&_.isRenderTargetTexture===!1&&(ns.y*=-1,ns.z*=-1),c.material.uniforms.envMap.value=_,c.material.uniforms.flipEnvMap.value=_.isCubeTexture&&_.isRenderTargetTexture===!1?-1:1,c.material.uniforms.backgroundBlurriness.value=v.backgroundBlurriness,c.material.uniforms.backgroundIntensity.value=v.backgroundIntensity,c.material.uniforms.backgroundRotation.value.setFromMatrix4(C0.makeRotationFromEuler(ns)),c.material.toneMapped=dt.getTransfer(_.colorSpace)!==St,u===_&&d===_.version&&p===r.toneMapping||(c.material.needsUpdate=!0,u=_,d=_.version,p=r.toneMapping),c.layers.enableAll(),m.unshift(c,c.geometry,c.material,0,0,null)):_&&_.isTexture&&(l===void 0&&(l=new Ce(new Mn(2,2),new zt({name:"BackgroundMaterial",uniforms:ts(ki.background.uniforms),vertexShader:ki.background.vertexShader,fragmentShader:ki.background.fragmentShader,side:Qn,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),l.geometry.deleteAttribute("normal"),Object.defineProperty(l.material,"map",{get:function(){return this.uniforms.t2D.value}}),i.update(l)),l.material.uniforms.t2D.value=_,l.material.uniforms.backgroundIntensity.value=v.backgroundIntensity,l.material.toneMapped=dt.getTransfer(_.colorSpace)!==St,_.matrixAutoUpdate===!0&&_.updateMatrix(),l.material.uniforms.uvTransform.value.copy(_.matrix),u===_&&d===_.version&&p===r.toneMapping||(l.material.needsUpdate=!0,u=_,d=_.version,p=r.toneMapping),l.layers.enableAll(),m.unshift(l,l.geometry,l.material,0,0,null))},dispose:function(){c!==void 0&&(c.geometry.dispose(),c.material.dispose(),c=void 0),l!==void 0&&(l.geometry.dispose(),l.material.dispose(),l=void 0)}}}function P0(r,e){let t=r.getParameter(r.MAX_VERTEX_ATTRIBS),n={},i=c(null),s=i,a=!1;function o(v){return r.bindVertexArray(v)}function l(v){return r.deleteVertexArray(v)}function c(v){let _=[],y=[],M=[];for(let E=0;E<t;E++)_[E]=0,y[E]=0,M[E]=0;return{geometry:null,program:null,wireframe:!1,newAttributes:_,enabledAttributes:y,attributeDivisors:M,object:v,attributes:{},index:null}}function h(){let v=s.newAttributes;for(let _=0,y=v.length;_<y;_++)v[_]=0}function u(v){d(v,0)}function d(v,_){let y=s.newAttributes,M=s.enabledAttributes,E=s.attributeDivisors;y[v]=1,M[v]===0&&(r.enableVertexAttribArray(v),M[v]=1),E[v]!==_&&(r.vertexAttribDivisor(v,_),E[v]=_)}function p(){let v=s.newAttributes,_=s.enabledAttributes;for(let y=0,M=_.length;y<M;y++)_[y]!==v[y]&&(r.disableVertexAttribArray(y),_[y]=0)}function f(v,_,y,M,E,R,O){O===!0?r.vertexAttribIPointer(v,_,y,E,R):r.vertexAttribPointer(v,_,y,M,E,R)}function g(){m(),a=!0,s!==i&&(s=i,o(s.object))}function m(){i.geometry=null,i.program=null,i.wireframe=!1}return{setup:function(v,_,y,M,E){let R=!1,O=(function(H,N,$){let B=$.wireframe===!0,U=n[H.id];U===void 0&&(U={},n[H.id]=U);let te=U[N.id];te===void 0&&(te={},U[N.id]=te);let j=te[B];return j===void 0&&(j=c(r.createVertexArray()),te[B]=j),j})(M,y,_);s!==O&&(s=O,o(s.object)),R=(function(H,N,$,B){let U=s.attributes,te=N.attributes,j=0,Q=$.getAttributes();for(let J in Q)if(Q[J].location>=0){let fe=U[J],re=te[J];if(re===void 0&&(J==="instanceMatrix"&&H.instanceMatrix&&(re=H.instanceMatrix),J==="instanceColor"&&H.instanceColor&&(re=H.instanceColor)),fe===void 0||fe.attribute!==re||re&&fe.data!==re.data)return!0;j++}return s.attributesNum!==j||s.index!==B})(v,M,y,E),R&&(function(H,N,$,B){let U={},te=N.attributes,j=0,Q=$.getAttributes();for(let J in Q)if(Q[J].location>=0){let fe=te[J];fe===void 0&&(J==="instanceMatrix"&&H.instanceMatrix&&(fe=H.instanceMatrix),J==="instanceColor"&&H.instanceColor&&(fe=H.instanceColor));let re={};re.attribute=fe,fe&&fe.data&&(re.data=fe.data),U[J]=re,j++}s.attributes=U,s.attributesNum=j,s.index=B})(v,M,y,E),E!==null&&e.update(E,r.ELEMENT_ARRAY_BUFFER),(R||a)&&(a=!1,(function(H,N,$,B){h();let U=B.attributes,te=$.getAttributes(),j=N.defaultAttributeValues;for(let Q in te){let J=te[Q];if(J.location>=0){let fe=U[Q];if(fe===void 0&&(Q==="instanceMatrix"&&H.instanceMatrix&&(fe=H.instanceMatrix),Q==="instanceColor"&&H.instanceColor&&(fe=H.instanceColor)),fe!==void 0){let re=fe.normalized,xe=fe.itemSize,Ie=e.get(fe);if(Ie===void 0)continue;let Re=Ie.buffer,De=Ie.type,he=Ie.bytesPerElement,oe=De===r.INT||De===r.UNSIGNED_INT||fe.gpuType===Xl;if(fe.isInterleavedBufferAttribute){let ie=fe.data,Ge=ie.stride,$e=fe.offset;if(ie.isInstancedInterleavedBuffer){for(let w=0;w<J.locationSize;w++)d(J.location+w,ie.meshPerAttribute);H.isInstancedMesh!==!0&&B._maxInstanceCount===void 0&&(B._maxInstanceCount=ie.meshPerAttribute*ie.count)}else for(let w=0;w<J.locationSize;w++)u(J.location+w);r.bindBuffer(r.ARRAY_BUFFER,Re);for(let w=0;w<J.locationSize;w++)f(J.location+w,xe/J.locationSize,De,re,Ge*he,($e+xe/J.locationSize*w)*he,oe)}else{if(fe.isInstancedBufferAttribute){for(let ie=0;ie<J.locationSize;ie++)d(J.location+ie,fe.meshPerAttribute);H.isInstancedMesh!==!0&&B._maxInstanceCount===void 0&&(B._maxInstanceCount=fe.meshPerAttribute*fe.count)}else for(let ie=0;ie<J.locationSize;ie++)u(J.location+ie);r.bindBuffer(r.ARRAY_BUFFER,Re);for(let ie=0;ie<J.locationSize;ie++)f(J.location+ie,xe/J.locationSize,De,re,xe*he,xe/J.locationSize*ie*he,oe)}}else if(j!==void 0){let re=j[Q];if(re!==void 0)switch(re.length){case 2:r.vertexAttrib2fv(J.location,re);break;case 3:r.vertexAttrib3fv(J.location,re);break;case 4:r.vertexAttrib4fv(J.location,re);break;default:r.vertexAttrib1fv(J.location,re)}}}}p()})(v,_,y,M),E!==null&&r.bindBuffer(r.ELEMENT_ARRAY_BUFFER,e.get(E).buffer))},reset:g,resetDefaultState:m,dispose:function(){g();for(let v in n){let _=n[v];for(let y in _){let M=_[y];for(let E in M)l(M[E].object),delete M[E];delete _[y]}delete n[v]}},releaseStatesOfGeometry:function(v){if(n[v.id]===void 0)return;let _=n[v.id];for(let y in _){let M=_[y];for(let E in M)l(M[E].object),delete M[E];delete _[y]}delete n[v.id]},releaseStatesOfProgram:function(v){for(let _ in n){let y=n[_];if(y[v.id]===void 0)continue;let M=y[v.id];for(let E in M)l(M[E].object),delete M[E];delete y[v.id]}},initAttributes:h,enableAttribute:u,disableUnusedAttributes:p}}function L0(r,e,t){let n;function i(s,a,o){o!==0&&(r.drawArraysInstanced(n,s,a,o),t.update(a,n,o))}this.setMode=function(s){n=s},this.render=function(s,a){r.drawArrays(n,s,a),t.update(a,n,1)},this.renderInstances=i,this.renderMultiDraw=function(s,a,o){if(o===0)return;e.get("WEBGL_multi_draw").multiDrawArraysWEBGL(n,s,0,a,0,o);let l=0;for(let c=0;c<o;c++)l+=a[c];t.update(l,n,1)},this.renderMultiDrawInstances=function(s,a,o,l){if(o===0)return;let c=e.get("WEBGL_multi_draw");if(c===null)for(let h=0;h<s.length;h++)i(s[h],a[h],l[h]);else{c.multiDrawArraysInstancedWEBGL(n,s,0,a,0,l,0,o);let h=0;for(let u=0;u<o;u++)h+=a[u]*l[u];t.update(h,n,1)}}}function D0(r,e,t,n){let i;function s(d){if(d==="highp"){if(r.getShaderPrecisionFormat(r.VERTEX_SHADER,r.HIGH_FLOAT).precision>0&&r.getShaderPrecisionFormat(r.FRAGMENT_SHADER,r.HIGH_FLOAT).precision>0)return"highp";d="mediump"}return d==="mediump"&&r.getShaderPrecisionFormat(r.VERTEX_SHADER,r.MEDIUM_FLOAT).precision>0&&r.getShaderPrecisionFormat(r.FRAGMENT_SHADER,r.MEDIUM_FLOAT).precision>0?"mediump":"lowp"}let a=t.precision!==void 0?t.precision:"highp",o=s(a);o!==a&&(console.warn("THREE.WebGLRenderer:",a,"not supported, using",o,"instead."),a=o);let l=t.logarithmicDepthBuffer===!0,c=t.reversedDepthBuffer===!0&&e.has("EXT_clip_control"),h=r.getParameter(r.MAX_TEXTURE_IMAGE_UNITS),u=r.getParameter(r.MAX_VERTEX_TEXTURE_IMAGE_UNITS);return{isWebGL2:!0,getMaxAnisotropy:function(){if(i!==void 0)return i;if(e.has("EXT_texture_filter_anisotropic")===!0){let d=e.get("EXT_texture_filter_anisotropic");i=r.getParameter(d.MAX_TEXTURE_MAX_ANISOTROPY_EXT)}else i=0;return i},getMaxPrecision:s,textureFormatReadable:function(d){return d===li||n.convert(d)===r.getParameter(r.IMPLEMENTATION_COLOR_READ_FORMAT)},textureTypeReadable:function(d){let p=d===Ys&&(e.has("EXT_color_buffer_half_float")||e.has("EXT_color_buffer_float"));return!(d!==Bi&&n.convert(d)!==r.getParameter(r.IMPLEMENTATION_COLOR_READ_TYPE)&&d!==oi&&!p)},precision:a,logarithmicDepthBuffer:l,reversedDepthBuffer:c,maxTextures:h,maxVertexTextures:u,maxTextureSize:r.getParameter(r.MAX_TEXTURE_SIZE),maxCubemapSize:r.getParameter(r.MAX_CUBE_MAP_TEXTURE_SIZE),maxAttributes:r.getParameter(r.MAX_VERTEX_ATTRIBS),maxVertexUniforms:r.getParameter(r.MAX_VERTEX_UNIFORM_VECTORS),maxVaryings:r.getParameter(r.MAX_VARYING_VECTORS),maxFragmentUniforms:r.getParameter(r.MAX_FRAGMENT_UNIFORM_VECTORS),vertexTextures:u>0,maxSamples:r.getParameter(r.MAX_SAMPLES)}}function N0(r){let e=this,t=null,n=0,i=!1,s=!1,a=new Ri,o=new it,l={value:null,needsUpdate:!1};function c(h,u,d,p){let f=h!==null?h.length:0,g=null;if(f!==0){if(g=l.value,p!==!0||g===null){let m=d+4*f,v=u.matrixWorldInverse;o.getNormalMatrix(v),(g===null||g.length<m)&&(g=new Float32Array(m));for(let _=0,y=d;_!==f;++_,y+=4)a.copy(h[_]).applyMatrix4(v,o),a.normal.toArray(g,y),g[y+3]=a.constant}l.value=g,l.needsUpdate=!0}return e.numPlanes=f,e.numIntersection=0,g}this.uniform=l,this.numPlanes=0,this.numIntersection=0,this.init=function(h,u){let d=h.length!==0||u||n!==0||i;return i=u,n=h.length,d},this.beginShadows=function(){s=!0,c(null)},this.endShadows=function(){s=!1},this.setGlobalState=function(h,u){t=c(h,u,0)},this.setState=function(h,u,d){let p=h.clippingPlanes,f=h.clipIntersection,g=h.clipShadows,m=r.get(h);if(!i||p===null||p.length===0||s&&!g)s?c(null):(function(){l.value!==t&&(l.value=t,l.needsUpdate=n>0),e.numPlanes=n,e.numIntersection=0})();else{let v=s?0:n,_=4*v,y=m.clippingState||null;l.value=y,y=c(p,u,_,d);for(let M=0;M!==_;++M)y[M]=t[M];m.clippingState=y,this.numIntersection=f?this.numPlanes:0,this.numPlanes+=v}}}function U0(r){let e=new WeakMap;function t(i,s){return s===Gl?i.mapping=Xs:s===Vl&&(i.mapping=$r),i}function n(i){let s=i.target;s.removeEventListener("dispose",n);let a=e.get(s);a!==void 0&&(e.delete(s),a.dispose())}return{get:function(i){if(i&&i.isTexture){let s=i.mapping;if(s===Gl||s===Vl){if(e.has(i))return t(e.get(i).texture,i.mapping);{let a=i.image;if(a&&a.height>0){let o=new nl(a.height);return o.fromEquirectangularTexture(r,i),e.set(i,o),i.addEventListener("dispose",n),t(o.texture,i.mapping)}return null}}}return i},dispose:function(){e=new WeakMap}}}var Mf=[.125,.215,.35,.446,.526,.582],oo=20,pu=new cr,Sf=new we,fu=null,mu=0,gu=0,vu=!1,rs=(1+Math.sqrt(5))/2,$s=1/rs,bf=[new b(-rs,$s,0),new b(rs,$s,0),new b(-$s,0,rs),new b($s,0,rs),new b(0,rs,-$s),new b(0,rs,$s),new b(-1,1,-1),new b(1,1,-1),new b(-1,1,1),new b(1,1,1)],O0=new b,Qs=class{constructor(e){this._renderer=e,this._pingPongRenderTarget=null,this._lodMax=0,this._cubeSize=0,this._lodPlanes=[],this._sizeLods=[],this._sigmas=[],this._blurMaterial=null,this._cubemapMaterial=null,this._equirectMaterial=null,this._compileMaterial(this._blurMaterial)}fromScene(e,t=0,n=.1,i=100,s={}){let{size:a=256,position:o=O0}=s;fu=this._renderer.getRenderTarget(),mu=this._renderer.getActiveCubeFace(),gu=this._renderer.getActiveMipmapLevel(),vu=this._renderer.xr.enabled,this._renderer.xr.enabled=!1,this._setSize(a);let l=this._allocateTargets();return l.depthBuffer=!0,this._sceneToCubeUV(e,n,i,l,o),t>0&&this._blur(l,0,0,t),this._applyPMREM(l),this._cleanup(l),l}fromEquirectangular(e,t=null){return this._fromTexture(e,t)}fromCubemap(e,t=null){return this._fromTexture(e,t)}compileCubemapShader(){this._cubemapMaterial===null&&(this._cubemapMaterial=wf(),this._compileMaterial(this._cubemapMaterial))}compileEquirectangularShader(){this._equirectMaterial===null&&(this._equirectMaterial=Ef(),this._compileMaterial(this._equirectMaterial))}dispose(){this._dispose(),this._cubemapMaterial!==null&&this._cubemapMaterial.dispose(),this._equirectMaterial!==null&&this._equirectMaterial.dispose()}_setSize(e){this._lodMax=Math.floor(Math.log2(e)),this._cubeSize=Math.pow(2,this._lodMax)}_dispose(){this._blurMaterial!==null&&this._blurMaterial.dispose(),this._pingPongRenderTarget!==null&&this._pingPongRenderTarget.dispose();for(let e=0;e<this._lodPlanes.length;e++)this._lodPlanes[e].dispose()}_cleanup(e){this._renderer.setRenderTarget(fu,mu,gu),this._renderer.xr.enabled=vu,e.scissorTest=!1,tc(e,0,0,e.width,e.height)}_fromTexture(e,t){e.mapping===Xs||e.mapping===$r?this._setSize(e.image.length===0?16:e.image[0].width||e.image[0].image.width):this._setSize(e.image.width/4),fu=this._renderer.getRenderTarget(),mu=this._renderer.getActiveCubeFace(),gu=this._renderer.getActiveMipmapLevel(),vu=this._renderer.xr.enabled,this._renderer.xr.enabled=!1;let n=t||this._allocateTargets();return this._textureToCubeUV(e,n),this._applyPMREM(n),this._cleanup(n),n}_allocateTargets(){let e=3*Math.max(this._cubeSize,112),t=4*this._cubeSize,n={magFilter:Bn,minFilter:Bn,generateMipmaps:!1,type:Ys,format:li,colorSpace:dn,depthBuffer:!1},i=Tf(e,t,n);if(this._pingPongRenderTarget===null||this._pingPongRenderTarget.width!==e||this._pingPongRenderTarget.height!==t){this._pingPongRenderTarget!==null&&this._dispose(),this._pingPongRenderTarget=Tf(e,t,n);let{_lodMax:s}=this;({sizeLods:this._sizeLods,lodPlanes:this._lodPlanes,sigmas:this._sigmas}=(function(a){let o=[],l=[],c=[],h=a,u=a-4+1+Mf.length;for(let d=0;d<u;d++){let p=Math.pow(2,h);l.push(p);let f=1/p;d>a-4?f=Mf[d-a+4-1]:d===0&&(f=0),c.push(f);let g=1/(p-2),m=-g,v=1+g,_=[m,m,v,m,v,v,m,m,v,v,m,v],y=6,M=6,E=3,R=2,O=1,H=new Float32Array(E*M*y),N=new Float32Array(R*M*y),$=new Float32Array(O*M*y);for(let U=0;U<y;U++){let te=U%3*2/3-1,j=U>2?0:-1,Q=[te,j,0,te+2/3,j,0,te+2/3,j+1,0,te,j,0,te+2/3,j+1,0,te,j+1,0];H.set(Q,E*M*U),N.set(_,R*M*U);let J=[U,U,U,U,U,U];$.set(J,O*M*U)}let B=new pt;B.setAttribute("position",new nt(H,E)),B.setAttribute("uv",new nt(N,R)),B.setAttribute("faceIndex",new nt($,O)),o.push(B),h>4&&h--}return{lodPlanes:o,sizeLods:l,sigmas:c}})(s)),this._blurMaterial=(function(a,o,l){let c=new Float32Array(oo),h=new b(0,1,0);return new zt({name:"SphericalGaussianBlur",defines:{n:oo,CUBEUV_TEXEL_WIDTH:1/o,CUBEUV_TEXEL_HEIGHT:1/l,CUBEUV_MAX_MIP:`${a}.0`},uniforms:{envMap:{value:null},samples:{value:1},weights:{value:c},latitudinal:{value:!1},dTheta:{value:0},mipInt:{value:0},poleAxis:{value:h}},vertexShader:Au(),fragmentShader:`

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
		`,blending:Oi,depthTest:!1,depthWrite:!1})})(s,e,t)}return i}_compileMaterial(e){let t=new Ce(this._lodPlanes[0],e);this._renderer.compile(t,pu)}_sceneToCubeUV(e,t,n,i,s){let a=new Kt(90,1,t,n),o=[1,-1,1,1,1,1],l=[1,1,1,-1,-1,-1],c=this._renderer,h=c.autoClear,u=c.toneMapping;c.getClearColor(Sf),c.toneMapping=ur,c.autoClear=!1,c.state.buffers.depth.getReversed()&&(c.setRenderTarget(i),c.clearDepth(),c.setRenderTarget(null));let d=new Lt({name:"PMREM.Background",side:en,depthWrite:!1,depthTest:!1}),p=new Ce(new cn,d),f=!1,g=e.background;g?g.isColor&&(d.color.copy(g),e.background=null,f=!0):(d.color.copy(Sf),f=!0);for(let m=0;m<6;m++){let v=m%3;v===0?(a.up.set(0,o[m],0),a.position.set(s.x,s.y,s.z),a.lookAt(s.x+l[m],s.y,s.z)):v===1?(a.up.set(0,0,o[m]),a.position.set(s.x,s.y,s.z),a.lookAt(s.x,s.y+l[m],s.z)):(a.up.set(0,o[m],0),a.position.set(s.x,s.y,s.z),a.lookAt(s.x,s.y,s.z+l[m]));let _=this._cubeSize;tc(i,v*_,m>2?_:0,_,_),c.setRenderTarget(i),f&&c.render(p,a),c.render(e,a)}p.geometry.dispose(),p.material.dispose(),c.toneMapping=u,c.autoClear=h,e.background=g}_textureToCubeUV(e,t){let n=this._renderer,i=e.mapping===Xs||e.mapping===$r;i?(this._cubemapMaterial===null&&(this._cubemapMaterial=wf()),this._cubemapMaterial.uniforms.flipEnvMap.value=e.isRenderTargetTexture===!1?-1:1):this._equirectMaterial===null&&(this._equirectMaterial=Ef());let s=i?this._cubemapMaterial:this._equirectMaterial,a=new Ce(this._lodPlanes[0],s);s.uniforms.envMap.value=e;let o=this._cubeSize;tc(t,0,0,3*o,2*o),n.setRenderTarget(t),n.render(a,pu)}_applyPMREM(e){let t=this._renderer,n=t.autoClear;t.autoClear=!1;let i=this._lodPlanes.length;for(let s=1;s<i;s++){let a=Math.sqrt(this._sigmas[s]*this._sigmas[s]-this._sigmas[s-1]*this._sigmas[s-1]),o=bf[(i-s-1)%bf.length];this._blur(e,s-1,s,a,o)}t.autoClear=n}_blur(e,t,n,i,s){let a=this._pingPongRenderTarget;this._halfBlur(e,a,t,n,i,"latitudinal",s),this._halfBlur(a,e,n,n,i,"longitudinal",s)}_halfBlur(e,t,n,i,s,a,o){let l=this._renderer,c=this._blurMaterial;a!=="latitudinal"&&a!=="longitudinal"&&console.error("blur direction must be either latitudinal or longitudinal!");let h=new Ce(this._lodPlanes[i],c),u=c.uniforms,d=this._sizeLods[n]-1,p=isFinite(s)?Math.PI/(2*d):2*Math.PI/39,f=s/p,g=isFinite(s)?1+Math.floor(3*f):oo;g>oo&&console.warn(`sigmaRadians, ${s}, is too large and will clip, as it requested ${g} samples when the maximum is set to 20`);let m=[],v=0;for(let M=0;M<oo;++M){let E=M/f,R=Math.exp(-E*E/2);m.push(R),M===0?v+=R:M<g&&(v+=2*R)}for(let M=0;M<m.length;M++)m[M]=m[M]/v;u.envMap.value=e.texture,u.samples.value=g,u.weights.value=m,u.latitudinal.value=a==="latitudinal",o&&(u.poleAxis.value=o);let{_lodMax:_}=this;u.dTheta.value=p,u.mipInt.value=_-n;let y=this._sizeLods[i];tc(t,3*y*(i>_-4?i-_+4:0),4*(this._cubeSize-y),3*y,2*y),l.setRenderTarget(t),l.render(h,pu)}};function Tf(r,e,t){let n=new kn(r,e,t);return n.texture.mapping=io,n.texture.name="PMREM.cubeUv",n.scissorTest=!0,n}function tc(r,e,t,n,i){r.viewport.set(e,t,n,i),r.scissor.set(e,t,n,i)}function Ef(){return new zt({name:"EquirectangularToCubeUV",uniforms:{envMap:{value:null}},vertexShader:Au(),fragmentShader:`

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
		`,blending:Oi,depthTest:!1,depthWrite:!1})}function wf(){return new zt({name:"CubemapToCubeUV",uniforms:{envMap:{value:null},flipEnvMap:{value:-1}},vertexShader:Au(),fragmentShader:`

			precision mediump float;
			precision mediump int;

			uniform float flipEnvMap;

			varying vec3 vOutputDirection;

			uniform samplerCube envMap;

			void main() {

				gl_FragColor = textureCube( envMap, vec3( flipEnvMap * vOutputDirection.x, vOutputDirection.yz ) );

			}
		`,blending:Oi,depthTest:!1,depthWrite:!1})}function Au(){return`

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
	`}function F0(r){let e=new WeakMap,t=null;function n(i){let s=i.target;s.removeEventListener("dispose",n);let a=e.get(s);a!==void 0&&(e.delete(s),a.dispose())}return{get:function(i){if(i&&i.isTexture){let s=i.mapping,a=s===Gl||s===Vl,o=s===Xs||s===$r;if(a||o){let l=e.get(i),c=l!==void 0?l.texture.pmremVersion:0;if(i.isRenderTargetTexture&&i.pmremVersion!==c)return t===null&&(t=new Qs(r)),l=a?t.fromEquirectangular(i,l):t.fromCubemap(i,l),l.texture.pmremVersion=i.pmremVersion,e.set(i,l),l.texture;if(l!==void 0)return l.texture;{let h=i.image;return a&&h&&h.height>0||o&&h&&(function(u){let d=0,p=6;for(let f=0;f<p;f++)u[f]!==void 0&&d++;return d===p})(h)?(t===null&&(t=new Qs(r)),l=a?t.fromEquirectangular(i):t.fromCubemap(i),l.texture.pmremVersion=i.pmremVersion,e.set(i,l),i.addEventListener("dispose",n),l.texture):null}}}return i},dispose:function(){e=new WeakMap,t!==null&&(t.dispose(),t=null)}}}function B0(r){let e={};function t(n){if(e[n]!==void 0)return e[n];let i;switch(n){case"WEBGL_depth_texture":i=r.getExtension("WEBGL_depth_texture")||r.getExtension("MOZ_WEBGL_depth_texture")||r.getExtension("WEBKIT_WEBGL_depth_texture");break;case"EXT_texture_filter_anisotropic":i=r.getExtension("EXT_texture_filter_anisotropic")||r.getExtension("MOZ_EXT_texture_filter_anisotropic")||r.getExtension("WEBKIT_EXT_texture_filter_anisotropic");break;case"WEBGL_compressed_texture_s3tc":i=r.getExtension("WEBGL_compressed_texture_s3tc")||r.getExtension("MOZ_WEBGL_compressed_texture_s3tc")||r.getExtension("WEBKIT_WEBGL_compressed_texture_s3tc");break;case"WEBGL_compressed_texture_pvrtc":i=r.getExtension("WEBGL_compressed_texture_pvrtc")||r.getExtension("WEBKIT_WEBGL_compressed_texture_pvrtc");break;default:i=r.getExtension(n)}return e[n]=i,i}return{has:function(n){return t(n)!==null},init:function(){t("EXT_color_buffer_float"),t("WEBGL_clip_cull_distance"),t("OES_texture_float_linear"),t("EXT_color_buffer_half_float"),t("WEBGL_multisampled_render_to_texture"),t("WEBGL_render_shared_exponent")},get:function(n){let i=t(n);return i===null&&Ls("THREE.WebGLRenderer: "+n+" extension not supported."),i}}}function k0(r,e,t,n){let i={},s=new WeakMap;function a(l){let c=l.target;c.index!==null&&e.remove(c.index);for(let u in c.attributes)e.remove(c.attributes[u]);c.removeEventListener("dispose",a),delete i[c.id];let h=s.get(c);h&&(e.remove(h),s.delete(c)),n.releaseStatesOfGeometry(c),c.isInstancedBufferGeometry===!0&&delete c._maxInstanceCount,t.memory.geometries--}function o(l){let c=[],h=l.index,u=l.attributes.position,d=0;if(h!==null){let g=h.array;d=h.version;for(let m=0,v=g.length;m<v;m+=3){let _=g[m+0],y=g[m+1],M=g[m+2];c.push(_,y,y,M,M,_)}}else{if(u===void 0)return;{let g=u.array;d=u.version;for(let m=0,v=g.length/3-1;m<v;m+=3){let _=m+0,y=m+1,M=m+2;c.push(_,y,y,M,M,_)}}}let p=new(lu(c)?Ca:Ra)(c,1);p.version=d;let f=s.get(l);f&&e.remove(f),s.set(l,p)}return{get:function(l,c){return i[c.id]===!0||(c.addEventListener("dispose",a),i[c.id]=!0,t.memory.geometries++),c},update:function(l){let c=l.attributes;for(let h in c)e.update(c[h],r.ARRAY_BUFFER)},getWireframeAttribute:function(l){let c=s.get(l);if(c){let h=l.index;h!==null&&c.version<h.version&&o(l)}else o(l);return s.get(l)}}}function z0(r,e,t){let n,i,s;function a(o,l,c){c!==0&&(r.drawElementsInstanced(n,l,i,o*s,c),t.update(l,n,c))}this.setMode=function(o){n=o},this.setIndex=function(o){i=o.type,s=o.bytesPerElement},this.render=function(o,l){r.drawElements(n,l,i,o*s),t.update(l,n,1)},this.renderInstances=a,this.renderMultiDraw=function(o,l,c){if(c===0)return;e.get("WEBGL_multi_draw").multiDrawElementsWEBGL(n,l,0,i,o,0,c);let h=0;for(let u=0;u<c;u++)h+=l[u];t.update(h,n,1)},this.renderMultiDrawInstances=function(o,l,c,h){if(c===0)return;let u=e.get("WEBGL_multi_draw");if(u===null)for(let d=0;d<o.length;d++)a(o[d]/s,l[d],h[d]);else{u.multiDrawElementsInstancedWEBGL(n,l,0,i,o,0,h,0,c);let d=0;for(let p=0;p<c;p++)d+=l[p]*h[p];t.update(d,n,1)}}}function H0(r){let e={frame:0,calls:0,triangles:0,points:0,lines:0};return{memory:{geometries:0,textures:0},render:e,programs:null,autoReset:!0,reset:function(){e.calls=0,e.triangles=0,e.points=0,e.lines=0},update:function(t,n,i){switch(e.calls++,n){case r.TRIANGLES:e.triangles+=i*(t/3);break;case r.LINES:e.lines+=i*(t/2);break;case r.LINE_STRIP:e.lines+=i*(t-1);break;case r.LINE_LOOP:e.lines+=i*t;break;case r.POINTS:e.points+=i*t;break;default:console.error("THREE.WebGLInfo: Unknown draw mode:",n)}}}}function G0(r,e,t){let n=new WeakMap,i=new mt;return{update:function(s,a,o){let l=s.morphTargetInfluences,c=a.morphAttributes.position||a.morphAttributes.normal||a.morphAttributes.color,h=c!==void 0?c.length:0,u=n.get(a);if(u===void 0||u.count!==h){let H=function(){R.dispose(),n.delete(a),a.removeEventListener("dispose",H)};u!==void 0&&u.texture.dispose();let d=a.morphAttributes.position!==void 0,p=a.morphAttributes.normal!==void 0,f=a.morphAttributes.color!==void 0,g=a.morphAttributes.position||[],m=a.morphAttributes.normal||[],v=a.morphAttributes.color||[],_=0;d===!0&&(_=1),p===!0&&(_=2),f===!0&&(_=3);let y=a.attributes.position.count*_,M=1;y>e.maxTextureSize&&(M=Math.ceil(y/e.maxTextureSize),y=e.maxTextureSize);let E=new Float32Array(y*M*4*h),R=new wa(E,y,M,h);R.type=oi,R.needsUpdate=!0;let O=4*_;for(let N=0;N<h;N++){let $=g[N],B=m[N],U=v[N],te=y*M*4*N;for(let j=0;j<$.count;j++){let Q=j*O;d===!0&&(i.fromBufferAttribute($,j),E[te+Q+0]=i.x,E[te+Q+1]=i.y,E[te+Q+2]=i.z,E[te+Q+3]=0),p===!0&&(i.fromBufferAttribute(B,j),E[te+Q+4]=i.x,E[te+Q+5]=i.y,E[te+Q+6]=i.z,E[te+Q+7]=0),f===!0&&(i.fromBufferAttribute(U,j),E[te+Q+8]=i.x,E[te+Q+9]=i.y,E[te+Q+10]=i.z,E[te+Q+11]=U.itemSize===4?i.w:1)}}u={count:h,texture:R,size:new ue(y,M)},n.set(a,u),a.addEventListener("dispose",H)}if(s.isInstancedMesh===!0&&s.morphTexture!==null)o.getUniforms().setValue(r,"morphTexture",s.morphTexture,t);else{let d=0;for(let f=0;f<l.length;f++)d+=l[f];let p=a.morphTargetsRelative?1:1-d;o.getUniforms().setValue(r,"morphTargetBaseInfluence",p),o.getUniforms().setValue(r,"morphTargetInfluences",l)}o.getUniforms().setValue(r,"morphTargetsTexture",u.texture,t),o.getUniforms().setValue(r,"morphTargetsTextureSize",u.size)}}}function V0(r,e,t,n){let i=new WeakMap;function s(a){let o=a.target;o.removeEventListener("dispose",s),t.remove(o.instanceMatrix),o.instanceColor!==null&&t.remove(o.instanceColor)}return{update:function(a){let o=n.render.frame,l=a.geometry,c=e.get(a,l);if(i.get(c)!==o&&(e.update(c),i.set(c,o)),a.isInstancedMesh&&(a.hasEventListener("dispose",s)===!1&&a.addEventListener("dispose",s),i.get(a)!==o&&(t.update(a.instanceMatrix,r.ARRAY_BUFFER),a.instanceColor!==null&&t.update(a.instanceColor,r.ARRAY_BUFFER),i.set(a,o))),a.isSkinnedMesh){let h=a.skeleton;i.get(h)!==o&&(h.update(),i.set(h,o))}return c},dispose:function(){i=new WeakMap}}}var Xf=new Qt,Af=new Oa(1,1),jf=new wa,qf=new el,Yf=new Ia,Rf=[],Cf=[],If=new Float32Array(16),Pf=new Float32Array(9),Lf=new Float32Array(4);function ea(r,e,t){let n=r[0];if(n<=0||n>0)return r;let i=e*t,s=Rf[i];if(s===void 0&&(s=new Float32Array(i),Rf[i]=s),e!==0){n.toArray(s,0);for(let a=1,o=0;a!==e;++a)o+=t,r[a].toArray(s,o)}return s}function nn(r,e){if(r.length!==e.length)return!1;for(let t=0,n=r.length;t<n;t++)if(r[t]!==e[t])return!1;return!0}function rn(r,e){for(let t=0,n=e.length;t<n;t++)r[t]=e[t]}function rc(r,e){let t=Cf[e];t===void 0&&(t=new Int32Array(e),Cf[e]=t);for(let n=0;n!==e;++n)t[n]=r.allocateTextureUnit();return t}function W0(r,e){let t=this.cache;t[0]!==e&&(r.uniform1f(this.addr,e),t[0]=e)}function X0(r,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y||(r.uniform2f(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(nn(t,e))return;r.uniform2fv(this.addr,e),rn(t,e)}}function j0(r,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z||(r.uniform3f(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else if(e.r!==void 0)t[0]===e.r&&t[1]===e.g&&t[2]===e.b||(r.uniform3f(this.addr,e.r,e.g,e.b),t[0]=e.r,t[1]=e.g,t[2]=e.b);else{if(nn(t,e))return;r.uniform3fv(this.addr,e),rn(t,e)}}function q0(r,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z&&t[3]===e.w||(r.uniform4f(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(nn(t,e))return;r.uniform4fv(this.addr,e),rn(t,e)}}function Y0(r,e){let t=this.cache,n=e.elements;if(n===void 0){if(nn(t,e))return;r.uniformMatrix2fv(this.addr,!1,e),rn(t,e)}else{if(nn(t,n))return;Lf.set(n),r.uniformMatrix2fv(this.addr,!1,Lf),rn(t,n)}}function K0(r,e){let t=this.cache,n=e.elements;if(n===void 0){if(nn(t,e))return;r.uniformMatrix3fv(this.addr,!1,e),rn(t,e)}else{if(nn(t,n))return;Pf.set(n),r.uniformMatrix3fv(this.addr,!1,Pf),rn(t,n)}}function Z0(r,e){let t=this.cache,n=e.elements;if(n===void 0){if(nn(t,e))return;r.uniformMatrix4fv(this.addr,!1,e),rn(t,e)}else{if(nn(t,n))return;If.set(n),r.uniformMatrix4fv(this.addr,!1,If),rn(t,n)}}function $0(r,e){let t=this.cache;t[0]!==e&&(r.uniform1i(this.addr,e),t[0]=e)}function J0(r,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y||(r.uniform2i(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(nn(t,e))return;r.uniform2iv(this.addr,e),rn(t,e)}}function Q0(r,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z||(r.uniform3i(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else{if(nn(t,e))return;r.uniform3iv(this.addr,e),rn(t,e)}}function eg(r,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z&&t[3]===e.w||(r.uniform4i(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(nn(t,e))return;r.uniform4iv(this.addr,e),rn(t,e)}}function tg(r,e){let t=this.cache;t[0]!==e&&(r.uniform1ui(this.addr,e),t[0]=e)}function ng(r,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y||(r.uniform2ui(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(nn(t,e))return;r.uniform2uiv(this.addr,e),rn(t,e)}}function ig(r,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z||(r.uniform3ui(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else{if(nn(t,e))return;r.uniform3uiv(this.addr,e),rn(t,e)}}function rg(r,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z&&t[3]===e.w||(r.uniform4ui(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(nn(t,e))return;r.uniform4uiv(this.addr,e),rn(t,e)}}function sg(r,e,t){let n=this.cache,i=t.allocateTextureUnit(),s;n[0]!==i&&(r.uniform1i(this.addr,i),n[0]=i),this.type===r.SAMPLER_2D_SHADOW?(Af.compareFunction=su,s=Af):s=Xf,t.setTexture2D(e||s,i)}function ag(r,e,t){let n=this.cache,i=t.allocateTextureUnit();n[0]!==i&&(r.uniform1i(this.addr,i),n[0]=i),t.setTexture3D(e||qf,i)}function og(r,e,t){let n=this.cache,i=t.allocateTextureUnit();n[0]!==i&&(r.uniform1i(this.addr,i),n[0]=i),t.setTextureCube(e||Yf,i)}function lg(r,e,t){let n=this.cache,i=t.allocateTextureUnit();n[0]!==i&&(r.uniform1i(this.addr,i),n[0]=i),t.setTexture2DArray(e||jf,i)}function cg(r,e){r.uniform1fv(this.addr,e)}function hg(r,e){let t=ea(e,this.size,2);r.uniform2fv(this.addr,t)}function ug(r,e){let t=ea(e,this.size,3);r.uniform3fv(this.addr,t)}function dg(r,e){let t=ea(e,this.size,4);r.uniform4fv(this.addr,t)}function pg(r,e){let t=ea(e,this.size,4);r.uniformMatrix2fv(this.addr,!1,t)}function fg(r,e){let t=ea(e,this.size,9);r.uniformMatrix3fv(this.addr,!1,t)}function mg(r,e){let t=ea(e,this.size,16);r.uniformMatrix4fv(this.addr,!1,t)}function gg(r,e){r.uniform1iv(this.addr,e)}function vg(r,e){r.uniform2iv(this.addr,e)}function _g(r,e){r.uniform3iv(this.addr,e)}function yg(r,e){r.uniform4iv(this.addr,e)}function xg(r,e){r.uniform1uiv(this.addr,e)}function Mg(r,e){r.uniform2uiv(this.addr,e)}function Sg(r,e){r.uniform3uiv(this.addr,e)}function bg(r,e){r.uniform4uiv(this.addr,e)}function Tg(r,e,t){let n=this.cache,i=e.length,s=rc(t,i);nn(n,s)||(r.uniform1iv(this.addr,s),rn(n,s));for(let a=0;a!==i;++a)t.setTexture2D(e[a]||Xf,s[a])}function Eg(r,e,t){let n=this.cache,i=e.length,s=rc(t,i);nn(n,s)||(r.uniform1iv(this.addr,s),rn(n,s));for(let a=0;a!==i;++a)t.setTexture3D(e[a]||qf,s[a])}function wg(r,e,t){let n=this.cache,i=e.length,s=rc(t,i);nn(n,s)||(r.uniform1iv(this.addr,s),rn(n,s));for(let a=0;a!==i;++a)t.setTextureCube(e[a]||Yf,s[a])}function Ag(r,e,t){let n=this.cache,i=e.length,s=rc(t,i);nn(n,s)||(r.uniform1iv(this.addr,s),rn(n,s));for(let a=0;a!==i;++a)t.setTexture2DArray(e[a]||jf,s[a])}var yu=class{constructor(e,t,n){this.id=e,this.addr=n,this.cache=[],this.type=t.type,this.setValue=(function(i){switch(i){case 5126:return W0;case 35664:return X0;case 35665:return j0;case 35666:return q0;case 35674:return Y0;case 35675:return K0;case 35676:return Z0;case 5124:case 35670:return $0;case 35667:case 35671:return J0;case 35668:case 35672:return Q0;case 35669:case 35673:return eg;case 5125:return tg;case 36294:return ng;case 36295:return ig;case 36296:return rg;case 35678:case 36198:case 36298:case 36306:case 35682:return sg;case 35679:case 36299:case 36307:return ag;case 35680:case 36300:case 36308:case 36293:return og;case 36289:case 36303:case 36311:case 36292:return lg}})(t.type)}},xu=class{constructor(e,t,n){this.id=e,this.addr=n,this.cache=[],this.type=t.type,this.size=t.size,this.setValue=(function(i){switch(i){case 5126:return cg;case 35664:return hg;case 35665:return ug;case 35666:return dg;case 35674:return pg;case 35675:return fg;case 35676:return mg;case 5124:case 35670:return gg;case 35667:case 35671:return vg;case 35668:case 35672:return _g;case 35669:case 35673:return yg;case 5125:return xg;case 36294:return Mg;case 36295:return Sg;case 36296:return bg;case 35678:case 36198:case 36298:case 36306:case 35682:return Tg;case 35679:case 36299:case 36307:return Eg;case 35680:case 36300:case 36308:case 36293:return wg;case 36289:case 36303:case 36311:case 36292:return Ag}})(t.type)}},Mu=class{constructor(e){this.id=e,this.seq=[],this.map={}}setValue(e,t,n){let i=this.seq;for(let s=0,a=i.length;s!==a;++s){let o=i[s];o.setValue(e,t[o.id],n)}}},_u=/(\w+)(\])?(\[|\.)?/g;function Df(r,e){r.seq.push(e),r.map[e.id]=e}function Rg(r,e,t){let n=r.name,i=n.length;for(_u.lastIndex=0;;){let s=_u.exec(n),a=_u.lastIndex,o=s[1],l=s[2]==="]",c=s[3];if(l&&(o|=0),c===void 0||c==="["&&a+2===i){Df(t,c===void 0?new yu(o,r,e):new xu(o,r,e));break}{let h=t.map[o];h===void 0&&(h=new Mu(o),Df(t,h)),t=h}}}var Js=class{constructor(e,t){this.seq=[],this.map={};let n=e.getProgramParameter(t,e.ACTIVE_UNIFORMS);for(let i=0;i<n;++i){let s=e.getActiveUniform(t,i);Rg(s,e.getUniformLocation(t,s.name),this)}}setValue(e,t,n,i){let s=this.map[t];s!==void 0&&s.setValue(e,n,i)}setOptional(e,t,n){let i=t[n];i!==void 0&&this.setValue(e,n,i)}static upload(e,t,n,i){for(let s=0,a=t.length;s!==a;++s){let o=t[s],l=n[o.id];l.needsUpdate!==!1&&o.setValue(e,l.value,i)}}static seqWithValue(e,t){let n=[];for(let i=0,s=e.length;i!==s;++i){let a=e[i];a.id in t&&n.push(a)}return n}};function Nf(r,e,t){let n=r.createShader(e);return r.shaderSource(n,t),r.compileShader(n),n}var Cg=0,Uf=new it;function Of(r,e,t){let n=r.getShaderParameter(e,r.COMPILE_STATUS),i=(r.getShaderInfoLog(e)||"").trim();if(n&&i==="")return"";let s=/ERROR: 0:(\d+)/.exec(i);if(s){let a=parseInt(s[1]);return t.toUpperCase()+`

`+i+`

`+(function(o,l){let c=o.split(`
`),h=[],u=Math.max(l-6,0),d=Math.min(l+6,c.length);for(let p=u;p<d;p++){let f=p+1;h.push(`${f===l?">":" "} ${f}: ${c[p]}`)}return h.join(`
`)})(r.getShaderSource(e),a)}return i}function Ig(r,e){let t=(function(n){dt._getMatrix(Uf,dt.workingColorSpace,n);let i=`mat3( ${Uf.elements.map(s=>s.toFixed(4))} )`;switch(dt.getTransfer(n)){case Ta:return[i,"LinearTransferOETF"];case St:return[i,"sRGBTransferOETF"];default:return console.warn("THREE.WebGLProgram: Unsupported color space: ",n),[i,"LinearTransferOETF"]}})(e);return[`vec4 ${r}( vec4 value ) {`,`	return ${t[1]}( vec4( value.rgb * ${t[0]}, value.a ) );`,"}"].join(`
`)}function Pg(r,e){let t;switch(e){case Xp:t="Linear";break;case jp:t="Reinhard";break;case qp:t="Cineon";break;case Hl:t="ACESFilmic";break;case Kp:t="AgX";break;case Zp:t="Neutral";break;case Yp:t="Custom";break;default:console.warn("THREE.WebGLProgram: Unsupported toneMapping:",e),t="Linear"}return"vec3 "+r+"( vec3 color ) { return "+t+"ToneMapping( color ); }"}var nc=new b;function Lg(){return dt.getLuminanceCoefficients(nc),["float luminance( const in vec3 rgb ) {",`	const vec3 weights = vec3( ${nc.x.toFixed(4)}, ${nc.y.toFixed(4)}, ${nc.z.toFixed(4)} );`,"	return dot( weights, rgb );","}"].join(`
`)}function lo(r){return r!==""}function Ff(r,e){let t=e.numSpotLightShadows+e.numSpotLightMaps-e.numSpotLightShadowsWithMaps;return r.replace(/NUM_DIR_LIGHTS/g,e.numDirLights).replace(/NUM_SPOT_LIGHTS/g,e.numSpotLights).replace(/NUM_SPOT_LIGHT_MAPS/g,e.numSpotLightMaps).replace(/NUM_SPOT_LIGHT_COORDS/g,t).replace(/NUM_RECT_AREA_LIGHTS/g,e.numRectAreaLights).replace(/NUM_POINT_LIGHTS/g,e.numPointLights).replace(/NUM_HEMI_LIGHTS/g,e.numHemiLights).replace(/NUM_DIR_LIGHT_SHADOWS/g,e.numDirLightShadows).replace(/NUM_SPOT_LIGHT_SHADOWS_WITH_MAPS/g,e.numSpotLightShadowsWithMaps).replace(/NUM_SPOT_LIGHT_SHADOWS/g,e.numSpotLightShadows).replace(/NUM_POINT_LIGHT_SHADOWS/g,e.numPointLightShadows)}function Bf(r,e){return r.replace(/NUM_CLIPPING_PLANES/g,e.numClippingPlanes).replace(/UNION_CLIPPING_PLANES/g,e.numClippingPlanes-e.numClipIntersection)}var Dg=/^[ \t]*#include +<([\w\d./]+)>/gm;function Su(r){return r.replace(Dg,Ug)}var Ng=new Map;function Ug(r,e){let t=ot[e];if(t===void 0){let n=Ng.get(e);if(n===void 0)throw new Error("Can not resolve #include <"+e+">");t=ot[n],console.warn('THREE.WebGLRenderer: Shader chunk "%s" has been deprecated. Use "%s" instead.',e,n)}return Su(t)}var Og=/#pragma unroll_loop_start\s+for\s*\(\s*int\s+i\s*=\s*(\d+)\s*;\s*i\s*<\s*(\d+)\s*;\s*i\s*\+\+\s*\)\s*{([\s\S]+?)}\s+#pragma unroll_loop_end/g;function kf(r){return r.replace(Og,Fg)}function Fg(r,e,t,n){let i="";for(let s=parseInt(e);s<parseInt(t);s++)i+=n.replace(/\[\s*i\s*\]/g,"[ "+s+" ]").replace(/UNROLLED_LOOP_INDEX/g,s);return i}function zf(r){let e=`precision ${r.precision} float;
	precision ${r.precision} int;
	precision ${r.precision} sampler2D;
	precision ${r.precision} samplerCube;
	precision ${r.precision} sampler3D;
	precision ${r.precision} sampler2DArray;
	precision ${r.precision} sampler2DShadow;
	precision ${r.precision} samplerCubeShadow;
	precision ${r.precision} sampler2DArrayShadow;
	precision ${r.precision} isampler2D;
	precision ${r.precision} isampler3D;
	precision ${r.precision} isamplerCube;
	precision ${r.precision} isampler2DArray;
	precision ${r.precision} usampler2D;
	precision ${r.precision} usampler3D;
	precision ${r.precision} usamplerCube;
	precision ${r.precision} usampler2DArray;
	`;return r.precision==="highp"?e+=`
#define HIGH_PRECISION`:r.precision==="mediump"?e+=`
#define MEDIUM_PRECISION`:r.precision==="lowp"&&(e+=`
#define LOW_PRECISION`),e}function Bg(r,e,t,n){let i=r.getContext(),s=t.defines,a=t.vertexShader,o=t.fragmentShader,l=(function(B){let U="SHADOWMAP_TYPE_BASIC";return B.shadowMapType===xh?U="SHADOWMAP_TYPE_PCF":B.shadowMapType===Mp?U="SHADOWMAP_TYPE_PCF_SOFT":B.shadowMapType===Ui&&(U="SHADOWMAP_TYPE_VSM"),U})(t),c=(function(B){let U="ENVMAP_TYPE_CUBE";if(B.envMap)switch(B.envMapMode){case Xs:case $r:U="ENVMAP_TYPE_CUBE";break;case io:U="ENVMAP_TYPE_CUBE_UV"}return U})(t),h=(function(B){let U="ENVMAP_MODE_REFLECTION";return B.envMap&&B.envMapMode===$r&&(U="ENVMAP_MODE_REFRACTION"),U})(t),u=(function(B){let U="ENVMAP_BLENDING_NONE";if(B.envMap)switch(B.combine){case Gp:U="ENVMAP_BLENDING_MULTIPLY";break;case Vp:U="ENVMAP_BLENDING_MIX";break;case Wp:U="ENVMAP_BLENDING_ADD"}return U})(t),d=(function(B){let U=B.envMapCubeUVHeight;if(U===null)return null;let te=Math.log2(U)-2,j=1/U;return{texelWidth:1/(3*Math.max(Math.pow(2,te),112)),texelHeight:j,maxMip:te}})(t),p=(function(B){return[B.extensionClipCullDistance?"#extension GL_ANGLE_clip_cull_distance : require":"",B.extensionMultiDraw?"#extension GL_ANGLE_multi_draw : require":""].filter(lo).join(`
`)})(t),f=(function(B){let U=[];for(let te in B){let j=B[te];j!==!1&&U.push("#define "+te+" "+j)}return U.join(`
`)})(s),g=i.createProgram(),m,v,_=t.glslVersion?"#version "+t.glslVersion+`
`:"";t.isRawShaderMaterial?(m=["#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,f].filter(lo).join(`
`),m.length>0&&(m+=`
`),v=["#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,f].filter(lo).join(`
`),v.length>0&&(v+=`
`)):(m=[zf(t),"#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,f,t.extensionClipCullDistance?"#define USE_CLIP_DISTANCE":"",t.batching?"#define USE_BATCHING":"",t.batchingColor?"#define USE_BATCHING_COLOR":"",t.instancing?"#define USE_INSTANCING":"",t.instancingColor?"#define USE_INSTANCING_COLOR":"",t.instancingMorph?"#define USE_INSTANCING_MORPH":"",t.useFog&&t.fog?"#define USE_FOG":"",t.useFog&&t.fogExp2?"#define FOG_EXP2":"",t.map?"#define USE_MAP":"",t.envMap?"#define USE_ENVMAP":"",t.envMap?"#define "+h:"",t.lightMap?"#define USE_LIGHTMAP":"",t.aoMap?"#define USE_AOMAP":"",t.bumpMap?"#define USE_BUMPMAP":"",t.normalMap?"#define USE_NORMALMAP":"",t.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",t.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",t.displacementMap?"#define USE_DISPLACEMENTMAP":"",t.emissiveMap?"#define USE_EMISSIVEMAP":"",t.anisotropy?"#define USE_ANISOTROPY":"",t.anisotropyMap?"#define USE_ANISOTROPYMAP":"",t.clearcoatMap?"#define USE_CLEARCOATMAP":"",t.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",t.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",t.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",t.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",t.specularMap?"#define USE_SPECULARMAP":"",t.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",t.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",t.roughnessMap?"#define USE_ROUGHNESSMAP":"",t.metalnessMap?"#define USE_METALNESSMAP":"",t.alphaMap?"#define USE_ALPHAMAP":"",t.alphaHash?"#define USE_ALPHAHASH":"",t.transmission?"#define USE_TRANSMISSION":"",t.transmissionMap?"#define USE_TRANSMISSIONMAP":"",t.thicknessMap?"#define USE_THICKNESSMAP":"",t.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",t.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",t.mapUv?"#define MAP_UV "+t.mapUv:"",t.alphaMapUv?"#define ALPHAMAP_UV "+t.alphaMapUv:"",t.lightMapUv?"#define LIGHTMAP_UV "+t.lightMapUv:"",t.aoMapUv?"#define AOMAP_UV "+t.aoMapUv:"",t.emissiveMapUv?"#define EMISSIVEMAP_UV "+t.emissiveMapUv:"",t.bumpMapUv?"#define BUMPMAP_UV "+t.bumpMapUv:"",t.normalMapUv?"#define NORMALMAP_UV "+t.normalMapUv:"",t.displacementMapUv?"#define DISPLACEMENTMAP_UV "+t.displacementMapUv:"",t.metalnessMapUv?"#define METALNESSMAP_UV "+t.metalnessMapUv:"",t.roughnessMapUv?"#define ROUGHNESSMAP_UV "+t.roughnessMapUv:"",t.anisotropyMapUv?"#define ANISOTROPYMAP_UV "+t.anisotropyMapUv:"",t.clearcoatMapUv?"#define CLEARCOATMAP_UV "+t.clearcoatMapUv:"",t.clearcoatNormalMapUv?"#define CLEARCOAT_NORMALMAP_UV "+t.clearcoatNormalMapUv:"",t.clearcoatRoughnessMapUv?"#define CLEARCOAT_ROUGHNESSMAP_UV "+t.clearcoatRoughnessMapUv:"",t.iridescenceMapUv?"#define IRIDESCENCEMAP_UV "+t.iridescenceMapUv:"",t.iridescenceThicknessMapUv?"#define IRIDESCENCE_THICKNESSMAP_UV "+t.iridescenceThicknessMapUv:"",t.sheenColorMapUv?"#define SHEEN_COLORMAP_UV "+t.sheenColorMapUv:"",t.sheenRoughnessMapUv?"#define SHEEN_ROUGHNESSMAP_UV "+t.sheenRoughnessMapUv:"",t.specularMapUv?"#define SPECULARMAP_UV "+t.specularMapUv:"",t.specularColorMapUv?"#define SPECULAR_COLORMAP_UV "+t.specularColorMapUv:"",t.specularIntensityMapUv?"#define SPECULAR_INTENSITYMAP_UV "+t.specularIntensityMapUv:"",t.transmissionMapUv?"#define TRANSMISSIONMAP_UV "+t.transmissionMapUv:"",t.thicknessMapUv?"#define THICKNESSMAP_UV "+t.thicknessMapUv:"",t.vertexTangents&&t.flatShading===!1?"#define USE_TANGENT":"",t.vertexColors?"#define USE_COLOR":"",t.vertexAlphas?"#define USE_COLOR_ALPHA":"",t.vertexUv1s?"#define USE_UV1":"",t.vertexUv2s?"#define USE_UV2":"",t.vertexUv3s?"#define USE_UV3":"",t.pointsUvs?"#define USE_POINTS_UV":"",t.flatShading?"#define FLAT_SHADED":"",t.skinning?"#define USE_SKINNING":"",t.morphTargets?"#define USE_MORPHTARGETS":"",t.morphNormals&&t.flatShading===!1?"#define USE_MORPHNORMALS":"",t.morphColors?"#define USE_MORPHCOLORS":"",t.morphTargetsCount>0?"#define MORPHTARGETS_TEXTURE_STRIDE "+t.morphTextureStride:"",t.morphTargetsCount>0?"#define MORPHTARGETS_COUNT "+t.morphTargetsCount:"",t.doubleSided?"#define DOUBLE_SIDED":"",t.flipSided?"#define FLIP_SIDED":"",t.shadowMapEnabled?"#define USE_SHADOWMAP":"",t.shadowMapEnabled?"#define "+l:"",t.sizeAttenuation?"#define USE_SIZEATTENUATION":"",t.numLightProbes>0?"#define USE_LIGHT_PROBES":"",t.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",t.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 modelMatrix;","uniform mat4 modelViewMatrix;","uniform mat4 projectionMatrix;","uniform mat4 viewMatrix;","uniform mat3 normalMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;","#ifdef USE_INSTANCING","	attribute mat4 instanceMatrix;","#endif","#ifdef USE_INSTANCING_COLOR","	attribute vec3 instanceColor;","#endif","#ifdef USE_INSTANCING_MORPH","	uniform sampler2D morphTexture;","#endif","attribute vec3 position;","attribute vec3 normal;","attribute vec2 uv;","#ifdef USE_UV1","	attribute vec2 uv1;","#endif","#ifdef USE_UV2","	attribute vec2 uv2;","#endif","#ifdef USE_UV3","	attribute vec2 uv3;","#endif","#ifdef USE_TANGENT","	attribute vec4 tangent;","#endif","#if defined( USE_COLOR_ALPHA )","	attribute vec4 color;","#elif defined( USE_COLOR )","	attribute vec3 color;","#endif","#ifdef USE_SKINNING","	attribute vec4 skinIndex;","	attribute vec4 skinWeight;","#endif",`
`].filter(lo).join(`
`),v=[zf(t),"#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,f,t.useFog&&t.fog?"#define USE_FOG":"",t.useFog&&t.fogExp2?"#define FOG_EXP2":"",t.alphaToCoverage?"#define ALPHA_TO_COVERAGE":"",t.map?"#define USE_MAP":"",t.matcap?"#define USE_MATCAP":"",t.envMap?"#define USE_ENVMAP":"",t.envMap?"#define "+c:"",t.envMap?"#define "+h:"",t.envMap?"#define "+u:"",d?"#define CUBEUV_TEXEL_WIDTH "+d.texelWidth:"",d?"#define CUBEUV_TEXEL_HEIGHT "+d.texelHeight:"",d?"#define CUBEUV_MAX_MIP "+d.maxMip+".0":"",t.lightMap?"#define USE_LIGHTMAP":"",t.aoMap?"#define USE_AOMAP":"",t.bumpMap?"#define USE_BUMPMAP":"",t.normalMap?"#define USE_NORMALMAP":"",t.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",t.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",t.emissiveMap?"#define USE_EMISSIVEMAP":"",t.anisotropy?"#define USE_ANISOTROPY":"",t.anisotropyMap?"#define USE_ANISOTROPYMAP":"",t.clearcoat?"#define USE_CLEARCOAT":"",t.clearcoatMap?"#define USE_CLEARCOATMAP":"",t.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",t.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",t.dispersion?"#define USE_DISPERSION":"",t.iridescence?"#define USE_IRIDESCENCE":"",t.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",t.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",t.specularMap?"#define USE_SPECULARMAP":"",t.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",t.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",t.roughnessMap?"#define USE_ROUGHNESSMAP":"",t.metalnessMap?"#define USE_METALNESSMAP":"",t.alphaMap?"#define USE_ALPHAMAP":"",t.alphaTest?"#define USE_ALPHATEST":"",t.alphaHash?"#define USE_ALPHAHASH":"",t.sheen?"#define USE_SHEEN":"",t.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",t.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",t.transmission?"#define USE_TRANSMISSION":"",t.transmissionMap?"#define USE_TRANSMISSIONMAP":"",t.thicknessMap?"#define USE_THICKNESSMAP":"",t.vertexTangents&&t.flatShading===!1?"#define USE_TANGENT":"",t.vertexColors||t.instancingColor||t.batchingColor?"#define USE_COLOR":"",t.vertexAlphas?"#define USE_COLOR_ALPHA":"",t.vertexUv1s?"#define USE_UV1":"",t.vertexUv2s?"#define USE_UV2":"",t.vertexUv3s?"#define USE_UV3":"",t.pointsUvs?"#define USE_POINTS_UV":"",t.gradientMap?"#define USE_GRADIENTMAP":"",t.flatShading?"#define FLAT_SHADED":"",t.doubleSided?"#define DOUBLE_SIDED":"",t.flipSided?"#define FLIP_SIDED":"",t.shadowMapEnabled?"#define USE_SHADOWMAP":"",t.shadowMapEnabled?"#define "+l:"",t.premultipliedAlpha?"#define PREMULTIPLIED_ALPHA":"",t.numLightProbes>0?"#define USE_LIGHT_PROBES":"",t.decodeVideoTexture?"#define DECODE_VIDEO_TEXTURE":"",t.decodeVideoTextureEmissive?"#define DECODE_VIDEO_TEXTURE_EMISSIVE":"",t.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",t.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 viewMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;",t.toneMapping!==ur?"#define TONE_MAPPING":"",t.toneMapping!==ur?ot.tonemapping_pars_fragment:"",t.toneMapping!==ur?Pg("toneMapping",t.toneMapping):"",t.dithering?"#define DITHERING":"",t.opaque?"#define OPAQUE":"",ot.colorspace_pars_fragment,Ig("linearToOutputTexel",t.outputColorSpace),Lg(),t.useDepthPacking?"#define DEPTH_PACKING "+t.depthPacking:"",`
`].filter(lo).join(`
`)),a=Su(a),a=Ff(a,t),a=Bf(a,t),o=Su(o),o=Ff(o,t),o=Bf(o,t),a=kf(a),o=kf(o),t.isRawShaderMaterial!==!0&&(_=`#version 300 es
`,m=[p,"#define attribute in","#define varying out","#define texture2D texture"].join(`
`)+`
`+m,v=["#define varying in",t.glslVersion===ou?"":"layout(location = 0) out highp vec4 pc_fragColor;",t.glslVersion===ou?"":"#define gl_FragColor pc_fragColor","#define gl_FragDepthEXT gl_FragDepth","#define texture2D texture","#define textureCube texture","#define texture2DProj textureProj","#define texture2DLodEXT textureLod","#define texture2DProjLodEXT textureProjLod","#define textureCubeLodEXT textureLod","#define texture2DGradEXT textureGrad","#define texture2DProjGradEXT textureProjGrad","#define textureCubeGradEXT textureGrad"].join(`
`)+`
`+v);let y=_+m+a,M=_+v+o,E=Nf(i,i.VERTEX_SHADER,y),R=Nf(i,i.FRAGMENT_SHADER,M);function O(B){if(r.debug.checkShaderErrors){let U=i.getProgramInfoLog(g)||"",te=i.getShaderInfoLog(E)||"",j=i.getShaderInfoLog(R)||"",Q=U.trim(),J=te.trim(),fe=j.trim(),re=!0,xe=!0;if(i.getProgramParameter(g,i.LINK_STATUS)===!1)if(re=!1,typeof r.debug.onShaderError=="function")r.debug.onShaderError(i,g,E,R);else{let Ie=Of(i,E,"vertex"),Re=Of(i,R,"fragment");console.error("THREE.WebGLProgram: Shader Error "+i.getError()+" - VALIDATE_STATUS "+i.getProgramParameter(g,i.VALIDATE_STATUS)+`

Material Name: `+B.name+`
Material Type: `+B.type+`

Program Info Log: `+Q+`
`+Ie+`
`+Re)}else Q!==""?console.warn("THREE.WebGLProgram: Program Info Log:",Q):J!==""&&fe!==""||(xe=!1);xe&&(B.diagnostics={runnable:re,programLog:Q,vertexShader:{log:J,prefix:m},fragmentShader:{log:fe,prefix:v}})}i.deleteShader(E),i.deleteShader(R),H=new Js(i,g),N=(function(U,te){let j={},Q=U.getProgramParameter(te,U.ACTIVE_ATTRIBUTES);for(let J=0;J<Q;J++){let fe=U.getActiveAttrib(te,J),re=fe.name,xe=1;fe.type===U.FLOAT_MAT2&&(xe=2),fe.type===U.FLOAT_MAT3&&(xe=3),fe.type===U.FLOAT_MAT4&&(xe=4),j[re]={type:fe.type,location:U.getAttribLocation(te,re),locationSize:xe}}return j})(i,g)}let H,N;i.attachShader(g,E),i.attachShader(g,R),t.index0AttributeName!==void 0?i.bindAttribLocation(g,0,t.index0AttributeName):t.morphTargets===!0&&i.bindAttribLocation(g,0,"position"),i.linkProgram(g),this.getUniforms=function(){return H===void 0&&O(this),H},this.getAttributes=function(){return N===void 0&&O(this),N};let $=t.rendererExtensionParallelShaderCompile===!1;return this.isReady=function(){return $===!1&&($=i.getProgramParameter(g,37297)),$},this.destroy=function(){n.releaseStatesOfProgram(this),i.deleteProgram(g),this.program=void 0},this.type=t.shaderType,this.name=t.shaderName,this.id=Cg++,this.cacheKey=e,this.usedTimes=1,this.program=g,this.vertexShader=E,this.fragmentShader=R,this}var kg=0,bu=class{constructor(){this.shaderCache=new Map,this.materialCache=new Map}update(e){let t=e.vertexShader,n=e.fragmentShader,i=this._getShaderStage(t),s=this._getShaderStage(n),a=this._getShaderCacheForMaterial(e);return a.has(i)===!1&&(a.add(i),i.usedTimes++),a.has(s)===!1&&(a.add(s),s.usedTimes++),this}remove(e){let t=this.materialCache.get(e);for(let n of t)n.usedTimes--,n.usedTimes===0&&this.shaderCache.delete(n.code);return this.materialCache.delete(e),this}getVertexShaderID(e){return this._getShaderStage(e.vertexShader).id}getFragmentShaderID(e){return this._getShaderStage(e.fragmentShader).id}dispose(){this.shaderCache.clear(),this.materialCache.clear()}_getShaderCacheForMaterial(e){let t=this.materialCache,n=t.get(e);return n===void 0&&(n=new Set,t.set(e,n)),n}_getShaderStage(e){let t=this.shaderCache,n=t.get(e);return n===void 0&&(n=new Tu(e),t.set(e,n)),n}},Tu=class{constructor(e){this.id=kg++,this.code=e,this.usedTimes=0}};function zg(r,e,t,n,i,s,a){let o=new Aa,l=new bu,c=new Set,h=[],u=i.logarithmicDepthBuffer,d=i.vertexTextures,p=i.precision,f={MeshDepthMaterial:"depth",MeshDistanceMaterial:"distanceRGBA",MeshNormalMaterial:"normal",MeshBasicMaterial:"basic",MeshLambertMaterial:"lambert",MeshPhongMaterial:"phong",MeshToonMaterial:"toon",MeshStandardMaterial:"physical",MeshPhysicalMaterial:"physical",MeshMatcapMaterial:"matcap",LineBasicMaterial:"basic",LineDashedMaterial:"dashed",PointsMaterial:"points",ShadowMaterial:"shadow",SpriteMaterial:"sprite"};function g(m){return c.add(m),m===0?"uv":`uv${m}`}return{getParameters:function(m,v,_,y,M){let E=y.fog,R=M.geometry,O=m.isMeshStandardMaterial?y.environment:null,H=(m.isMeshStandardMaterial?t:e).get(m.envMap||O),N=H&&H.mapping===io?H.image.height:null,$=f[m.type];m.precision!==null&&(p=i.getMaxPrecision(m.precision),p!==m.precision&&console.warn("THREE.WebGLProgram.getParameters:",m.precision,"not supported, using",p,"instead."));let B=R.morphAttributes.position||R.morphAttributes.normal||R.morphAttributes.color,U=B!==void 0?B.length:0,te,j,Q,J,fe=0;if(R.morphAttributes.position!==void 0&&(fe=1),R.morphAttributes.normal!==void 0&&(fe=2),R.morphAttributes.color!==void 0&&(fe=3),$){let st=ki[$];te=st.vertexShader,j=st.fragmentShader}else te=m.vertexShader,j=m.fragmentShader,l.update(m),Q=l.getVertexShaderID(m),J=l.getFragmentShaderID(m);let re=r.getRenderTarget(),xe=r.state.buffers.depth.getReversed(),Ie=M.isInstancedMesh===!0,Re=M.isBatchedMesh===!0,De=!!m.map,he=!!m.matcap,oe=!!H,ie=!!m.aoMap,Ge=!!m.lightMap,$e=!!m.bumpMap,w=!!m.normalMap,T=!!m.displacementMap,W=!!m.emissiveMap,F=!!m.metalnessMap,S=!!m.roughnessMap,C=m.anisotropy>0,z=m.clearcoat>0,L=m.dispersion>0,ee=m.iridescence>0,V=m.sheen>0,K=m.transmission>0,de=C&&!!m.anisotropyMap,Me=z&&!!m.clearcoatMap,me=z&&!!m.clearcoatNormalMap,Ee=z&&!!m.clearcoatRoughnessMap,Ue=ee&&!!m.iridescenceMap,Fe=ee&&!!m.iridescenceThicknessMap,Qe=V&&!!m.sheenColorMap,ct=V&&!!m.sheenRoughnessMap,rt=!!m.specularMap,be=!!m.specularColorMap,Ve=!!m.specularIntensityMap,Xe=K&&!!m.transmissionMap,Xt=K&&!!m.thicknessMap,Be=!!m.gradientMap,tt=!!m.alphaMap,Je=m.alphaTest>0,Zt=!!m.alphaHash,ft=!!m.extensions,k=ur;m.toneMapped&&(re!==null&&re.isXRRenderTarget!==!0||(k=r.toneMapping));let Tt={shaderID:$,shaderType:m.type,shaderName:m.name,vertexShader:te,fragmentShader:j,defines:m.defines,customVertexShaderID:Q,customFragmentShaderID:J,isRawShaderMaterial:m.isRawShaderMaterial===!0,glslVersion:m.glslVersion,precision:p,batching:Re,batchingColor:Re&&M._colorsTexture!==null,instancing:Ie,instancingColor:Ie&&M.instanceColor!==null,instancingMorph:Ie&&M.morphTexture!==null,supportsVertexTextures:d,outputColorSpace:re===null?r.outputColorSpace:re.isXRRenderTarget===!0?re.texture.colorSpace:dn,alphaToCoverage:!!m.alphaToCoverage,map:De,matcap:he,envMap:oe,envMapMode:oe&&H.mapping,envMapCubeUVHeight:N,aoMap:ie,lightMap:Ge,bumpMap:$e,normalMap:w,displacementMap:d&&T,emissiveMap:W,normalMapObjectSpace:w&&m.normalMapType===rf,normalMapTangentSpace:w&&m.normalMapType===nf,metalnessMap:F,roughnessMap:S,anisotropy:C,anisotropyMap:de,clearcoat:z,clearcoatMap:Me,clearcoatNormalMap:me,clearcoatRoughnessMap:Ee,dispersion:L,iridescence:ee,iridescenceMap:Ue,iridescenceThicknessMap:Fe,sheen:V,sheenColorMap:Qe,sheenRoughnessMap:ct,specularMap:rt,specularColorMap:be,specularIntensityMap:Ve,transmission:K,transmissionMap:Xe,thicknessMap:Xt,gradientMap:Be,opaque:m.transparent===!1&&m.blending===Zr&&m.alphaToCoverage===!1,alphaMap:tt,alphaTest:Je,alphaHash:Zt,combine:m.combine,mapUv:De&&g(m.map.channel),aoMapUv:ie&&g(m.aoMap.channel),lightMapUv:Ge&&g(m.lightMap.channel),bumpMapUv:$e&&g(m.bumpMap.channel),normalMapUv:w&&g(m.normalMap.channel),displacementMapUv:T&&g(m.displacementMap.channel),emissiveMapUv:W&&g(m.emissiveMap.channel),metalnessMapUv:F&&g(m.metalnessMap.channel),roughnessMapUv:S&&g(m.roughnessMap.channel),anisotropyMapUv:de&&g(m.anisotropyMap.channel),clearcoatMapUv:Me&&g(m.clearcoatMap.channel),clearcoatNormalMapUv:me&&g(m.clearcoatNormalMap.channel),clearcoatRoughnessMapUv:Ee&&g(m.clearcoatRoughnessMap.channel),iridescenceMapUv:Ue&&g(m.iridescenceMap.channel),iridescenceThicknessMapUv:Fe&&g(m.iridescenceThicknessMap.channel),sheenColorMapUv:Qe&&g(m.sheenColorMap.channel),sheenRoughnessMapUv:ct&&g(m.sheenRoughnessMap.channel),specularMapUv:rt&&g(m.specularMap.channel),specularColorMapUv:be&&g(m.specularColorMap.channel),specularIntensityMapUv:Ve&&g(m.specularIntensityMap.channel),transmissionMapUv:Xe&&g(m.transmissionMap.channel),thicknessMapUv:Xt&&g(m.thicknessMap.channel),alphaMapUv:tt&&g(m.alphaMap.channel),vertexTangents:!!R.attributes.tangent&&(w||C),vertexColors:m.vertexColors,vertexAlphas:m.vertexColors===!0&&!!R.attributes.color&&R.attributes.color.itemSize===4,pointsUvs:M.isPoints===!0&&!!R.attributes.uv&&(De||tt),fog:!!E,useFog:m.fog===!0,fogExp2:!!E&&E.isFogExp2,flatShading:m.flatShading===!0&&m.wireframe===!1,sizeAttenuation:m.sizeAttenuation===!0,logarithmicDepthBuffer:u,reversedDepthBuffer:xe,skinning:M.isSkinnedMesh===!0,morphTargets:R.morphAttributes.position!==void 0,morphNormals:R.morphAttributes.normal!==void 0,morphColors:R.morphAttributes.color!==void 0,morphTargetsCount:U,morphTextureStride:fe,numDirLights:v.directional.length,numPointLights:v.point.length,numSpotLights:v.spot.length,numSpotLightMaps:v.spotLightMap.length,numRectAreaLights:v.rectArea.length,numHemiLights:v.hemi.length,numDirLightShadows:v.directionalShadowMap.length,numPointLightShadows:v.pointShadowMap.length,numSpotLightShadows:v.spotShadowMap.length,numSpotLightShadowsWithMaps:v.numSpotLightShadowsWithMaps,numLightProbes:v.numLightProbes,numClippingPlanes:a.numPlanes,numClipIntersection:a.numIntersection,dithering:m.dithering,shadowMapEnabled:r.shadowMap.enabled&&_.length>0,shadowMapType:r.shadowMap.type,toneMapping:k,decodeVideoTexture:De&&m.map.isVideoTexture===!0&&dt.getTransfer(m.map.colorSpace)===St,decodeVideoTextureEmissive:W&&m.emissiveMap.isVideoTexture===!0&&dt.getTransfer(m.emissiveMap.colorSpace)===St,premultipliedAlpha:m.premultipliedAlpha,doubleSided:m.side===Ot,flipSided:m.side===en,useDepthPacking:m.depthPacking>=0,depthPacking:m.depthPacking||0,index0AttributeName:m.index0AttributeName,extensionClipCullDistance:ft&&m.extensions.clipCullDistance===!0&&n.has("WEBGL_clip_cull_distance"),extensionMultiDraw:(ft&&m.extensions.multiDraw===!0||Re)&&n.has("WEBGL_multi_draw"),rendererExtensionParallelShaderCompile:n.has("KHR_parallel_shader_compile"),customProgramCacheKey:m.customProgramCacheKey()};return Tt.vertexUv1s=c.has(1),Tt.vertexUv2s=c.has(2),Tt.vertexUv3s=c.has(3),c.clear(),Tt},getProgramCacheKey:function(m){let v=[];if(m.shaderID?v.push(m.shaderID):(v.push(m.customVertexShaderID),v.push(m.customFragmentShaderID)),m.defines!==void 0)for(let _ in m.defines)v.push(_),v.push(m.defines[_]);return m.isRawShaderMaterial===!1&&((function(_,y){_.push(y.precision),_.push(y.outputColorSpace),_.push(y.envMapMode),_.push(y.envMapCubeUVHeight),_.push(y.mapUv),_.push(y.alphaMapUv),_.push(y.lightMapUv),_.push(y.aoMapUv),_.push(y.bumpMapUv),_.push(y.normalMapUv),_.push(y.displacementMapUv),_.push(y.emissiveMapUv),_.push(y.metalnessMapUv),_.push(y.roughnessMapUv),_.push(y.anisotropyMapUv),_.push(y.clearcoatMapUv),_.push(y.clearcoatNormalMapUv),_.push(y.clearcoatRoughnessMapUv),_.push(y.iridescenceMapUv),_.push(y.iridescenceThicknessMapUv),_.push(y.sheenColorMapUv),_.push(y.sheenRoughnessMapUv),_.push(y.specularMapUv),_.push(y.specularColorMapUv),_.push(y.specularIntensityMapUv),_.push(y.transmissionMapUv),_.push(y.thicknessMapUv),_.push(y.combine),_.push(y.fogExp2),_.push(y.sizeAttenuation),_.push(y.morphTargetsCount),_.push(y.morphAttributeCount),_.push(y.numDirLights),_.push(y.numPointLights),_.push(y.numSpotLights),_.push(y.numSpotLightMaps),_.push(y.numHemiLights),_.push(y.numRectAreaLights),_.push(y.numDirLightShadows),_.push(y.numPointLightShadows),_.push(y.numSpotLightShadows),_.push(y.numSpotLightShadowsWithMaps),_.push(y.numLightProbes),_.push(y.shadowMapType),_.push(y.toneMapping),_.push(y.numClippingPlanes),_.push(y.numClipIntersection),_.push(y.depthPacking)})(v,m),(function(_,y){o.disableAll(),y.supportsVertexTextures&&o.enable(0),y.instancing&&o.enable(1),y.instancingColor&&o.enable(2),y.instancingMorph&&o.enable(3),y.matcap&&o.enable(4),y.envMap&&o.enable(5),y.normalMapObjectSpace&&o.enable(6),y.normalMapTangentSpace&&o.enable(7),y.clearcoat&&o.enable(8),y.iridescence&&o.enable(9),y.alphaTest&&o.enable(10),y.vertexColors&&o.enable(11),y.vertexAlphas&&o.enable(12),y.vertexUv1s&&o.enable(13),y.vertexUv2s&&o.enable(14),y.vertexUv3s&&o.enable(15),y.vertexTangents&&o.enable(16),y.anisotropy&&o.enable(17),y.alphaHash&&o.enable(18),y.batching&&o.enable(19),y.dispersion&&o.enable(20),y.batchingColor&&o.enable(21),y.gradientMap&&o.enable(22),_.push(o.mask),o.disableAll(),y.fog&&o.enable(0),y.useFog&&o.enable(1),y.flatShading&&o.enable(2),y.logarithmicDepthBuffer&&o.enable(3),y.reversedDepthBuffer&&o.enable(4),y.skinning&&o.enable(5),y.morphTargets&&o.enable(6),y.morphNormals&&o.enable(7),y.morphColors&&o.enable(8),y.premultipliedAlpha&&o.enable(9),y.shadowMapEnabled&&o.enable(10),y.doubleSided&&o.enable(11),y.flipSided&&o.enable(12),y.useDepthPacking&&o.enable(13),y.dithering&&o.enable(14),y.transmission&&o.enable(15),y.sheen&&o.enable(16),y.opaque&&o.enable(17),y.pointsUvs&&o.enable(18),y.decodeVideoTexture&&o.enable(19),y.decodeVideoTextureEmissive&&o.enable(20),y.alphaToCoverage&&o.enable(21),_.push(o.mask)})(v,m),v.push(r.outputColorSpace)),v.push(m.customProgramCacheKey),v.join()},getUniforms:function(m){let v=f[m.type],_;if(v){let y=ki[v];_=mf.clone(y.uniforms)}else _=m.uniforms;return _},acquireProgram:function(m,v){let _;for(let y=0,M=h.length;y<M;y++){let E=h[y];if(E.cacheKey===v){_=E,++_.usedTimes;break}}return _===void 0&&(_=new Bg(r,v,m,s),h.push(_)),_},releaseProgram:function(m){if(--m.usedTimes===0){let v=h.indexOf(m);h[v]=h[h.length-1],h.pop(),m.destroy()}},releaseShaderCache:function(m){l.remove(m)},programs:h,dispose:function(){l.dispose()}}}function Hg(){let r=new WeakMap;return{has:function(e){return r.has(e)},get:function(e){let t=r.get(e);return t===void 0&&(t={},r.set(e,t)),t},remove:function(e){r.delete(e)},update:function(e,t,n){r.get(e)[t]=n},dispose:function(){r=new WeakMap}}}function Gg(r,e){return r.groupOrder!==e.groupOrder?r.groupOrder-e.groupOrder:r.renderOrder!==e.renderOrder?r.renderOrder-e.renderOrder:r.material.id!==e.material.id?r.material.id-e.material.id:r.z!==e.z?r.z-e.z:r.id-e.id}function Hf(r,e){return r.groupOrder!==e.groupOrder?r.groupOrder-e.groupOrder:r.renderOrder!==e.renderOrder?r.renderOrder-e.renderOrder:r.z!==e.z?e.z-r.z:r.id-e.id}function Gf(){let r=[],e=0,t=[],n=[],i=[];function s(a,o,l,c,h,u){let d=r[e];return d===void 0?(d={id:a.id,object:a,geometry:o,material:l,groupOrder:c,renderOrder:a.renderOrder,z:h,group:u},r[e]=d):(d.id=a.id,d.object=a,d.geometry=o,d.material=l,d.groupOrder=c,d.renderOrder=a.renderOrder,d.z=h,d.group=u),e++,d}return{opaque:t,transmissive:n,transparent:i,init:function(){e=0,t.length=0,n.length=0,i.length=0},push:function(a,o,l,c,h,u){let d=s(a,o,l,c,h,u);l.transmission>0?n.push(d):l.transparent===!0?i.push(d):t.push(d)},unshift:function(a,o,l,c,h,u){let d=s(a,o,l,c,h,u);l.transmission>0?n.unshift(d):l.transparent===!0?i.unshift(d):t.unshift(d)},finish:function(){for(let a=e,o=r.length;a<o;a++){let l=r[a];if(l.id===null)break;l.id=null,l.object=null,l.geometry=null,l.material=null,l.group=null}},sort:function(a,o){t.length>1&&t.sort(a||Gg),n.length>1&&n.sort(o||Hf),i.length>1&&i.sort(o||Hf)}}}function Vg(){let r=new WeakMap;return{get:function(e,t){let n=r.get(e),i;return n===void 0?(i=new Gf,r.set(e,[i])):t>=n.length?(i=new Gf,n.push(i)):i=n[t],i},dispose:function(){r=new WeakMap}}}function Wg(){let r={};return{get:function(e){if(r[e.id]!==void 0)return r[e.id];let t;switch(e.type){case"DirectionalLight":t={direction:new b,color:new we};break;case"SpotLight":t={position:new b,direction:new b,color:new we,distance:0,coneCos:0,penumbraCos:0,decay:0};break;case"PointLight":t={position:new b,color:new we,distance:0,decay:0};break;case"HemisphereLight":t={direction:new b,skyColor:new we,groundColor:new we};break;case"RectAreaLight":t={color:new we,position:new b,halfWidth:new b,halfHeight:new b}}return r[e.id]=t,t}}}var Xg=0;function jg(r,e){return(e.castShadow?2:0)-(r.castShadow?2:0)+(e.map?1:0)-(r.map?1:0)}function qg(r){let e=new Wg,t=(function(){let o={};return{get:function(l){if(o[l.id]!==void 0)return o[l.id];let c;switch(l.type){case"DirectionalLight":case"SpotLight":c={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new ue};break;case"PointLight":c={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new ue,shadowCameraNear:1,shadowCameraFar:1e3}}return o[l.id]=c,c}}})(),n={version:0,hash:{directionalLength:-1,pointLength:-1,spotLength:-1,rectAreaLength:-1,hemiLength:-1,numDirectionalShadows:-1,numPointShadows:-1,numSpotShadows:-1,numSpotMaps:-1,numLightProbes:-1},ambient:[0,0,0],probe:[],directional:[],directionalShadow:[],directionalShadowMap:[],directionalShadowMatrix:[],spot:[],spotLightMap:[],spotShadow:[],spotShadowMap:[],spotLightMatrix:[],rectArea:[],rectAreaLTC1:null,rectAreaLTC2:null,point:[],pointShadow:[],pointShadowMap:[],pointShadowMatrix:[],hemi:[],numSpotLightShadowsWithMaps:0,numLightProbes:0};for(let o=0;o<9;o++)n.probe.push(new b);let i=new b,s=new Ne,a=new Ne;return{setup:function(o){let l=0,c=0,h=0;for(let O=0;O<9;O++)n.probe[O].set(0,0,0);let u=0,d=0,p=0,f=0,g=0,m=0,v=0,_=0,y=0,M=0,E=0;o.sort(jg);for(let O=0,H=o.length;O<H;O++){let N=o[O],$=N.color,B=N.intensity,U=N.distance,te=N.shadow&&N.shadow.map?N.shadow.map.texture:null;if(N.isAmbientLight)l+=$.r*B,c+=$.g*B,h+=$.b*B;else if(N.isLightProbe){for(let j=0;j<9;j++)n.probe[j].addScaledVector(N.sh.coefficients[j],B);E++}else if(N.isDirectionalLight){let j=e.get(N);if(j.color.copy(N.color).multiplyScalar(N.intensity),N.castShadow){let Q=N.shadow,J=t.get(N);J.shadowIntensity=Q.intensity,J.shadowBias=Q.bias,J.shadowNormalBias=Q.normalBias,J.shadowRadius=Q.radius,J.shadowMapSize=Q.mapSize,n.directionalShadow[u]=J,n.directionalShadowMap[u]=te,n.directionalShadowMatrix[u]=N.shadow.matrix,m++}n.directional[u]=j,u++}else if(N.isSpotLight){let j=e.get(N);j.position.setFromMatrixPosition(N.matrixWorld),j.color.copy($).multiplyScalar(B),j.distance=U,j.coneCos=Math.cos(N.angle),j.penumbraCos=Math.cos(N.angle*(1-N.penumbra)),j.decay=N.decay,n.spot[p]=j;let Q=N.shadow;if(N.map&&(n.spotLightMap[y]=N.map,y++,Q.updateMatrices(N),N.castShadow&&M++),n.spotLightMatrix[p]=Q.matrix,N.castShadow){let J=t.get(N);J.shadowIntensity=Q.intensity,J.shadowBias=Q.bias,J.shadowNormalBias=Q.normalBias,J.shadowRadius=Q.radius,J.shadowMapSize=Q.mapSize,n.spotShadow[p]=J,n.spotShadowMap[p]=te,_++}p++}else if(N.isRectAreaLight){let j=e.get(N);j.color.copy($).multiplyScalar(B),j.halfWidth.set(.5*N.width,0,0),j.halfHeight.set(0,.5*N.height,0),n.rectArea[f]=j,f++}else if(N.isPointLight){let j=e.get(N);if(j.color.copy(N.color).multiplyScalar(N.intensity),j.distance=N.distance,j.decay=N.decay,N.castShadow){let Q=N.shadow,J=t.get(N);J.shadowIntensity=Q.intensity,J.shadowBias=Q.bias,J.shadowNormalBias=Q.normalBias,J.shadowRadius=Q.radius,J.shadowMapSize=Q.mapSize,J.shadowCameraNear=Q.camera.near,J.shadowCameraFar=Q.camera.far,n.pointShadow[d]=J,n.pointShadowMap[d]=te,n.pointShadowMatrix[d]=N.shadow.matrix,v++}n.point[d]=j,d++}else if(N.isHemisphereLight){let j=e.get(N);j.skyColor.copy(N.color).multiplyScalar(B),j.groundColor.copy(N.groundColor).multiplyScalar(B),n.hemi[g]=j,g++}}f>0&&(r.has("OES_texture_float_linear")===!0?(n.rectAreaLTC1=Te.LTC_FLOAT_1,n.rectAreaLTC2=Te.LTC_FLOAT_2):(n.rectAreaLTC1=Te.LTC_HALF_1,n.rectAreaLTC2=Te.LTC_HALF_2)),n.ambient[0]=l,n.ambient[1]=c,n.ambient[2]=h;let R=n.hash;R.directionalLength===u&&R.pointLength===d&&R.spotLength===p&&R.rectAreaLength===f&&R.hemiLength===g&&R.numDirectionalShadows===m&&R.numPointShadows===v&&R.numSpotShadows===_&&R.numSpotMaps===y&&R.numLightProbes===E||(n.directional.length=u,n.spot.length=p,n.rectArea.length=f,n.point.length=d,n.hemi.length=g,n.directionalShadow.length=m,n.directionalShadowMap.length=m,n.pointShadow.length=v,n.pointShadowMap.length=v,n.spotShadow.length=_,n.spotShadowMap.length=_,n.directionalShadowMatrix.length=m,n.pointShadowMatrix.length=v,n.spotLightMatrix.length=_+y-M,n.spotLightMap.length=y,n.numSpotLightShadowsWithMaps=M,n.numLightProbes=E,R.directionalLength=u,R.pointLength=d,R.spotLength=p,R.rectAreaLength=f,R.hemiLength=g,R.numDirectionalShadows=m,R.numPointShadows=v,R.numSpotShadows=_,R.numSpotMaps=y,R.numLightProbes=E,n.version=Xg++)},setupView:function(o,l){let c=0,h=0,u=0,d=0,p=0,f=l.matrixWorldInverse;for(let g=0,m=o.length;g<m;g++){let v=o[g];if(v.isDirectionalLight){let _=n.directional[c];_.direction.setFromMatrixPosition(v.matrixWorld),i.setFromMatrixPosition(v.target.matrixWorld),_.direction.sub(i),_.direction.transformDirection(f),c++}else if(v.isSpotLight){let _=n.spot[u];_.position.setFromMatrixPosition(v.matrixWorld),_.position.applyMatrix4(f),_.direction.setFromMatrixPosition(v.matrixWorld),i.setFromMatrixPosition(v.target.matrixWorld),_.direction.sub(i),_.direction.transformDirection(f),u++}else if(v.isRectAreaLight){let _=n.rectArea[d];_.position.setFromMatrixPosition(v.matrixWorld),_.position.applyMatrix4(f),a.identity(),s.copy(v.matrixWorld),s.premultiply(f),a.extractRotation(s),_.halfWidth.set(.5*v.width,0,0),_.halfHeight.set(0,.5*v.height,0),_.halfWidth.applyMatrix4(a),_.halfHeight.applyMatrix4(a),d++}else if(v.isPointLight){let _=n.point[h];_.position.setFromMatrixPosition(v.matrixWorld),_.position.applyMatrix4(f),h++}else if(v.isHemisphereLight){let _=n.hemi[p];_.direction.setFromMatrixPosition(v.matrixWorld),_.direction.transformDirection(f),p++}}},state:n}}function Vf(r){let e=new qg(r),t=[],n=[],i={lightsArray:t,shadowsArray:n,camera:null,lights:e,transmissionRenderTarget:{}};return{init:function(s){i.camera=s,t.length=0,n.length=0},state:i,setupLights:function(){e.setup(t)},setupLightsView:function(s){e.setupView(t,s)},pushLight:function(s){t.push(s)},pushShadow:function(s){n.push(s)}}}function Yg(r){let e=new WeakMap;return{get:function(t,n=0){let i=e.get(t),s;return i===void 0?(s=new Vf(r),e.set(t,[s])):n>=i.length?(s=new Vf(r),i.push(s)):s=i[n],s},dispose:function(){e=new WeakMap}}}function Kg(r,e,t){let n=new Ir,i=new ue,s=new ue,a=new mt,o=new El({depthPacking:tf}),l=new wl,c={},h=t.maxTextureSize,u={[Qn]:en,[en]:Qn,[Ot]:Ot},d=new zt({defines:{VSM_SAMPLES:8},uniforms:{shadow_pass:{value:null},resolution:{value:new ue},radius:{value:4}},vertexShader:`void main() {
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
}`}),p=d.clone();p.defines.HORIZONTAL_PASS=1;let f=new pt;f.setAttribute("position",new nt(new Float32Array([-1,-1,.5,3,-1,.5,-1,3,.5]),3));let g=new Ce(f,d),m=this;this.enabled=!1,this.autoUpdate=!0,this.needsUpdate=!1,this.type=xh;let v=this.type;function _(R,O){let H=e.update(g);d.defines.VSM_SAMPLES!==R.blurSamples&&(d.defines.VSM_SAMPLES=R.blurSamples,p.defines.VSM_SAMPLES=R.blurSamples,d.needsUpdate=!0,p.needsUpdate=!0),R.mapPass===null&&(R.mapPass=new kn(i.x,i.y)),d.uniforms.shadow_pass.value=R.map.texture,d.uniforms.resolution.value=R.mapSize,d.uniforms.radius.value=R.radius,r.setRenderTarget(R.mapPass),r.clear(),r.renderBufferDirect(O,null,H,d,g,null),p.uniforms.shadow_pass.value=R.mapPass.texture,p.uniforms.resolution.value=R.mapSize,p.uniforms.radius.value=R.radius,r.setRenderTarget(R.map),r.clear(),r.renderBufferDirect(O,null,H,p,g,null)}function y(R,O,H,N){let $=null,B=H.isPointLight===!0?R.customDistanceMaterial:R.customDepthMaterial;if(B!==void 0)$=B;else if($=H.isPointLight===!0?l:o,r.localClippingEnabled&&O.clipShadows===!0&&Array.isArray(O.clippingPlanes)&&O.clippingPlanes.length!==0||O.displacementMap&&O.displacementScale!==0||O.alphaMap&&O.alphaTest>0||O.map&&O.alphaTest>0||O.alphaToCoverage===!0){let U=$.uuid,te=O.uuid,j=c[U];j===void 0&&(j={},c[U]=j);let Q=j[te];Q===void 0&&(Q=$.clone(),j[te]=Q,O.addEventListener("dispose",E)),$=Q}return $.visible=O.visible,$.wireframe=O.wireframe,$.side=N===Ui?O.shadowSide!==null?O.shadowSide:O.side:O.shadowSide!==null?O.shadowSide:u[O.side],$.alphaMap=O.alphaMap,$.alphaTest=O.alphaToCoverage===!0?.5:O.alphaTest,$.map=O.map,$.clipShadows=O.clipShadows,$.clippingPlanes=O.clippingPlanes,$.clipIntersection=O.clipIntersection,$.displacementMap=O.displacementMap,$.displacementScale=O.displacementScale,$.displacementBias=O.displacementBias,$.wireframeLinewidth=O.wireframeLinewidth,$.linewidth=O.linewidth,H.isPointLight===!0&&$.isMeshDistanceMaterial===!0&&(r.properties.get($).light=H),$}function M(R,O,H,N,$){if(R.visible===!1)return;if(R.layers.test(O.layers)&&(R.isMesh||R.isLine||R.isPoints)&&(R.castShadow||R.receiveShadow&&$===Ui)&&(!R.frustumCulled||n.intersectsObject(R))){R.modelViewMatrix.multiplyMatrices(H.matrixWorldInverse,R.matrixWorld);let U=e.update(R),te=R.material;if(Array.isArray(te)){let j=U.groups;for(let Q=0,J=j.length;Q<J;Q++){let fe=j[Q],re=te[fe.materialIndex];if(re&&re.visible){let xe=y(R,re,N,$);R.onBeforeShadow(r,R,O,H,U,xe,fe),r.renderBufferDirect(H,null,U,xe,R,fe),R.onAfterShadow(r,R,O,H,U,xe,fe)}}}else if(te.visible){let j=y(R,te,N,$);R.onBeforeShadow(r,R,O,H,U,j,null),r.renderBufferDirect(H,null,U,j,R,null),R.onAfterShadow(r,R,O,H,U,j,null)}}let B=R.children;for(let U=0,te=B.length;U<te;U++)M(B[U],O,H,N,$)}function E(R){R.target.removeEventListener("dispose",E);for(let O in c){let H=c[O],N=R.target.uuid;N in H&&(H[N].dispose(),delete H[N])}}this.render=function(R,O,H){if(m.enabled===!1||m.autoUpdate===!1&&m.needsUpdate===!1||R.length===0)return;let N=r.getRenderTarget(),$=r.getActiveCubeFace(),B=r.getActiveMipmapLevel(),U=r.state;U.setBlending(Oi),U.buffers.depth.getReversed()===!0?U.buffers.color.setClear(0,0,0,0):U.buffers.color.setClear(1,1,1,1),U.buffers.depth.setTest(!0),U.setScissorTest(!1);let te=v!==Ui&&this.type===Ui,j=v===Ui&&this.type!==Ui;for(let Q=0,J=R.length;Q<J;Q++){let fe=R[Q],re=fe.shadow;if(re===void 0){console.warn("THREE.WebGLShadowMap:",fe,"has no shadow.");continue}if(re.autoUpdate===!1&&re.needsUpdate===!1)continue;i.copy(re.mapSize);let xe=re.getFrameExtents();if(i.multiply(xe),s.copy(re.mapSize),(i.x>h||i.y>h)&&(i.x>h&&(s.x=Math.floor(h/xe.x),i.x=s.x*xe.x,re.mapSize.x=s.x),i.y>h&&(s.y=Math.floor(h/xe.y),i.y=s.y*xe.y,re.mapSize.y=s.y)),re.map===null||te===!0||j===!0){let Re=this.type!==Ui?{minFilter:Kn,magFilter:Kn}:{};re.map!==null&&re.map.dispose(),re.map=new kn(i.x,i.y,Re),re.map.texture.name=fe.name+".shadowMap",re.camera.updateProjectionMatrix()}r.setRenderTarget(re.map),r.clear();let Ie=re.getViewportCount();for(let Re=0;Re<Ie;Re++){let De=re.getViewport(Re);a.set(s.x*De.x,s.y*De.y,s.x*De.z,s.y*De.w),U.viewport(a),re.updateMatrices(fe,Re),n=re.getFrustum(),M(O,H,re.camera,fe,this.type)}re.isPointLightShadow!==!0&&this.type===Ui&&_(re,H),re.needsUpdate=!1}v=this.type,m.needsUpdate=!1,r.setRenderTarget(N,$,B)}}var Zg={[Nl]:Ul,[Ol]:kl,[Fl]:zl,[no]:Bl,[Ul]:Nl,[kl]:Ol,[zl]:Fl,[Bl]:no};function $g(r,e){let t=new function(){let S=!1,C=new mt,z=null,L=new mt(0,0,0,0);return{setMask:function(ee){z===ee||S||(r.colorMask(ee,ee,ee,ee),z=ee)},setLocked:function(ee){S=ee},setClear:function(ee,V,K,de,Me){Me===!0&&(ee*=de,V*=de,K*=de),C.set(ee,V,K,de),L.equals(C)===!1&&(r.clearColor(ee,V,K,de),L.copy(C))},reset:function(){S=!1,z=null,L.set(-1,0,0,0)}}},n=new function(){let S=!1,C=!1,z=null,L=null,ee=null;return{setReversed:function(V){if(C!==V){let K=e.get("EXT_clip_control");V?K.clipControlEXT(K.LOWER_LEFT_EXT,K.ZERO_TO_ONE_EXT):K.clipControlEXT(K.LOWER_LEFT_EXT,K.NEGATIVE_ONE_TO_ONE_EXT),C=V;let de=ee;ee=null,this.setClear(de)}},getReversed:function(){return C},setTest:function(V){V?oe(r.DEPTH_TEST):ie(r.DEPTH_TEST)},setMask:function(V){z===V||S||(r.depthMask(V),z=V)},setFunc:function(V){if(C&&(V=Zg[V]),L!==V){switch(V){case Nl:r.depthFunc(r.NEVER);break;case Ul:r.depthFunc(r.ALWAYS);break;case Ol:r.depthFunc(r.LESS);break;case no:r.depthFunc(r.LEQUAL);break;case Fl:r.depthFunc(r.EQUAL);break;case Bl:r.depthFunc(r.GEQUAL);break;case kl:r.depthFunc(r.GREATER);break;case zl:r.depthFunc(r.NOTEQUAL);break;default:r.depthFunc(r.LEQUAL)}L=V}},setLocked:function(V){S=V},setClear:function(V){ee!==V&&(C&&(V=1-V),r.clearDepth(V),ee=V)},reset:function(){S=!1,z=null,L=null,ee=null,C=!1}}},i=new function(){let S=!1,C=null,z=null,L=null,ee=null,V=null,K=null,de=null,Me=null;return{setTest:function(me){S||(me?oe(r.STENCIL_TEST):ie(r.STENCIL_TEST))},setMask:function(me){C===me||S||(r.stencilMask(me),C=me)},setFunc:function(me,Ee,Ue){z===me&&L===Ee&&ee===Ue||(r.stencilFunc(me,Ee,Ue),z=me,L=Ee,ee=Ue)},setOp:function(me,Ee,Ue){V===me&&K===Ee&&de===Ue||(r.stencilOp(me,Ee,Ue),V=me,K=Ee,de=Ue)},setLocked:function(me){S=me},setClear:function(me){Me!==me&&(r.clearStencil(me),Me=me)},reset:function(){S=!1,C=null,z=null,L=null,ee=null,V=null,K=null,de=null,Me=null}}},s=new WeakMap,a=new WeakMap,o={},l={},c=new WeakMap,h=[],u=null,d=!1,p=null,f=null,g=null,m=null,v=null,_=null,y=null,M=new we(0,0,0),E=0,R=!1,O=null,H=null,N=null,$=null,B=null,U=r.getParameter(r.MAX_COMBINED_TEXTURE_IMAGE_UNITS),te=!1,j=0,Q=r.getParameter(r.VERSION);Q.indexOf("WebGL")!==-1?(j=parseFloat(/^WebGL (\d)/.exec(Q)[1]),te=j>=1):Q.indexOf("OpenGL ES")!==-1&&(j=parseFloat(/^OpenGL ES (\d)/.exec(Q)[1]),te=j>=2);let J=null,fe={},re=r.getParameter(r.SCISSOR_BOX),xe=r.getParameter(r.VIEWPORT),Ie=new mt().fromArray(re),Re=new mt().fromArray(xe);function De(S,C,z,L){let ee=new Uint8Array(4),V=r.createTexture();r.bindTexture(S,V),r.texParameteri(S,r.TEXTURE_MIN_FILTER,r.NEAREST),r.texParameteri(S,r.TEXTURE_MAG_FILTER,r.NEAREST);for(let K=0;K<z;K++)S===r.TEXTURE_3D||S===r.TEXTURE_2D_ARRAY?r.texImage3D(C,0,r.RGBA,1,1,L,0,r.RGBA,r.UNSIGNED_BYTE,ee):r.texImage2D(C+K,0,r.RGBA,1,1,0,r.RGBA,r.UNSIGNED_BYTE,ee);return V}let he={};function oe(S){o[S]!==!0&&(r.enable(S),o[S]=!0)}function ie(S){o[S]!==!1&&(r.disable(S),o[S]=!1)}he[r.TEXTURE_2D]=De(r.TEXTURE_2D,r.TEXTURE_2D,1),he[r.TEXTURE_CUBE_MAP]=De(r.TEXTURE_CUBE_MAP,r.TEXTURE_CUBE_MAP_POSITIVE_X,6),he[r.TEXTURE_2D_ARRAY]=De(r.TEXTURE_2D_ARRAY,r.TEXTURE_2D_ARRAY,1,1),he[r.TEXTURE_3D]=De(r.TEXTURE_3D,r.TEXTURE_3D,1,1),t.setClear(0,0,0,1),n.setClear(1),i.setClear(0),oe(r.DEPTH_TEST),n.setFunc(no),T(!1),W(yh),oe(r.CULL_FACE),w(Oi);let Ge={[Ws]:r.FUNC_ADD,[bp]:r.FUNC_SUBTRACT,[Tp]:r.FUNC_REVERSE_SUBTRACT};Ge[Ep]=r.MIN,Ge[wp]=r.MAX;let $e={[Ap]:r.ZERO,[Rp]:r.ONE,[Cp]:r.SRC_COLOR,[Pp]:r.SRC_ALPHA,[Fp]:r.SRC_ALPHA_SATURATE,[Up]:r.DST_COLOR,[Dp]:r.DST_ALPHA,[Ip]:r.ONE_MINUS_SRC_COLOR,[Lp]:r.ONE_MINUS_SRC_ALPHA,[Op]:r.ONE_MINUS_DST_COLOR,[Np]:r.ONE_MINUS_DST_ALPHA,[Bp]:r.CONSTANT_COLOR,[kp]:r.ONE_MINUS_CONSTANT_COLOR,[zp]:r.CONSTANT_ALPHA,[Hp]:r.ONE_MINUS_CONSTANT_ALPHA};function w(S,C,z,L,ee,V,K,de,Me,me){if(S!==Oi){if(d===!1&&(oe(r.BLEND),d=!0),S===Sp)ee=ee||C,V=V||z,K=K||L,C===f&&ee===v||(r.blendEquationSeparate(Ge[C],Ge[ee]),f=C,v=ee),z===g&&L===m&&V===_&&K===y||(r.blendFuncSeparate($e[z],$e[L],$e[V],$e[K]),g=z,m=L,_=V,y=K),de.equals(M)!==!1&&Me===E||(r.blendColor(de.r,de.g,de.b,Me),M.copy(de),E=Me),p=S,R=!1;else if(S!==p||me!==R){if(f===Ws&&v===Ws||(r.blendEquation(r.FUNC_ADD),f=Ws,v=Ws),me)switch(S){case Zr:r.blendFuncSeparate(r.ONE,r.ONE_MINUS_SRC_ALPHA,r.ONE,r.ONE_MINUS_SRC_ALPHA);break;case ei:r.blendFunc(r.ONE,r.ONE);break;case Mh:r.blendFuncSeparate(r.ZERO,r.ONE_MINUS_SRC_COLOR,r.ZERO,r.ONE);break;case Sh:r.blendFuncSeparate(r.DST_COLOR,r.ONE_MINUS_SRC_ALPHA,r.ZERO,r.ONE);break;default:console.error("THREE.WebGLState: Invalid blending: ",S)}else switch(S){case Zr:r.blendFuncSeparate(r.SRC_ALPHA,r.ONE_MINUS_SRC_ALPHA,r.ONE,r.ONE_MINUS_SRC_ALPHA);break;case ei:r.blendFuncSeparate(r.SRC_ALPHA,r.ONE,r.ONE,r.ONE);break;case Mh:console.error("THREE.WebGLState: SubtractiveBlending requires material.premultipliedAlpha = true");break;case Sh:console.error("THREE.WebGLState: MultiplyBlending requires material.premultipliedAlpha = true");break;default:console.error("THREE.WebGLState: Invalid blending: ",S)}g=null,m=null,_=null,y=null,M.set(0,0,0),E=0,p=S,R=me}}else d===!0&&(ie(r.BLEND),d=!1)}function T(S){O!==S&&(S?r.frontFace(r.CW):r.frontFace(r.CCW),O=S)}function W(S){S!==yp?(oe(r.CULL_FACE),S!==H&&(S===yh?r.cullFace(r.BACK):S===xp?r.cullFace(r.FRONT):r.cullFace(r.FRONT_AND_BACK))):ie(r.CULL_FACE),H=S}function F(S,C,z){S?(oe(r.POLYGON_OFFSET_FILL),$===C&&B===z||(r.polygonOffset(C,z),$=C,B=z)):ie(r.POLYGON_OFFSET_FILL)}return{buffers:{color:t,depth:n,stencil:i},enable:oe,disable:ie,bindFramebuffer:function(S,C){return l[S]!==C&&(r.bindFramebuffer(S,C),l[S]=C,S===r.DRAW_FRAMEBUFFER&&(l[r.FRAMEBUFFER]=C),S===r.FRAMEBUFFER&&(l[r.DRAW_FRAMEBUFFER]=C),!0)},drawBuffers:function(S,C){let z=h,L=!1;if(S){z=c.get(C),z===void 0&&(z=[],c.set(C,z));let ee=S.textures;if(z.length!==ee.length||z[0]!==r.COLOR_ATTACHMENT0){for(let V=0,K=ee.length;V<K;V++)z[V]=r.COLOR_ATTACHMENT0+V;z.length=ee.length,L=!0}}else z[0]!==r.BACK&&(z[0]=r.BACK,L=!0);L&&r.drawBuffers(z)},useProgram:function(S){return u!==S&&(r.useProgram(S),u=S,!0)},setBlending:w,setMaterial:function(S,C){S.side===Ot?ie(r.CULL_FACE):oe(r.CULL_FACE);let z=S.side===en;C&&(z=!z),T(z),S.blending===Zr&&S.transparent===!1?w(Oi):w(S.blending,S.blendEquation,S.blendSrc,S.blendDst,S.blendEquationAlpha,S.blendSrcAlpha,S.blendDstAlpha,S.blendColor,S.blendAlpha,S.premultipliedAlpha),n.setFunc(S.depthFunc),n.setTest(S.depthTest),n.setMask(S.depthWrite),t.setMask(S.colorWrite);let L=S.stencilWrite;i.setTest(L),L&&(i.setMask(S.stencilWriteMask),i.setFunc(S.stencilFunc,S.stencilRef,S.stencilFuncMask),i.setOp(S.stencilFail,S.stencilZFail,S.stencilZPass)),F(S.polygonOffset,S.polygonOffsetFactor,S.polygonOffsetUnits),S.alphaToCoverage===!0?oe(r.SAMPLE_ALPHA_TO_COVERAGE):ie(r.SAMPLE_ALPHA_TO_COVERAGE)},setFlipSided:T,setCullFace:W,setLineWidth:function(S){S!==N&&(te&&r.lineWidth(S),N=S)},setPolygonOffset:F,setScissorTest:function(S){S?oe(r.SCISSOR_TEST):ie(r.SCISSOR_TEST)},activeTexture:function(S){S===void 0&&(S=r.TEXTURE0+U-1),J!==S&&(r.activeTexture(S),J=S)},bindTexture:function(S,C,z){z===void 0&&(z=J===null?r.TEXTURE0+U-1:J);let L=fe[z];L===void 0&&(L={type:void 0,texture:void 0},fe[z]=L),L.type===S&&L.texture===C||(J!==z&&(r.activeTexture(z),J=z),r.bindTexture(S,C||he[S]),L.type=S,L.texture=C)},unbindTexture:function(){let S=fe[J];S!==void 0&&S.type!==void 0&&(r.bindTexture(S.type,null),S.type=void 0,S.texture=void 0)},compressedTexImage2D:function(){try{r.compressedTexImage2D(...arguments)}catch(S){console.error("THREE.WebGLState:",S)}},compressedTexImage3D:function(){try{r.compressedTexImage3D(...arguments)}catch(S){console.error("THREE.WebGLState:",S)}},texImage2D:function(){try{r.texImage2D(...arguments)}catch(S){console.error("THREE.WebGLState:",S)}},texImage3D:function(){try{r.texImage3D(...arguments)}catch(S){console.error("THREE.WebGLState:",S)}},updateUBOMapping:function(S,C){let z=a.get(C);z===void 0&&(z=new WeakMap,a.set(C,z));let L=z.get(S);L===void 0&&(L=r.getUniformBlockIndex(C,S.name),z.set(S,L))},uniformBlockBinding:function(S,C){let z=a.get(C).get(S);s.get(C)!==z&&(r.uniformBlockBinding(C,z,S.__bindingPointIndex),s.set(C,z))},texStorage2D:function(){try{r.texStorage2D(...arguments)}catch(S){console.error("THREE.WebGLState:",S)}},texStorage3D:function(){try{r.texStorage3D(...arguments)}catch(S){console.error("THREE.WebGLState:",S)}},texSubImage2D:function(){try{r.texSubImage2D(...arguments)}catch(S){console.error("THREE.WebGLState:",S)}},texSubImage3D:function(){try{r.texSubImage3D(...arguments)}catch(S){console.error("THREE.WebGLState:",S)}},compressedTexSubImage2D:function(){try{r.compressedTexSubImage2D(...arguments)}catch(S){console.error("THREE.WebGLState:",S)}},compressedTexSubImage3D:function(){try{r.compressedTexSubImage3D(...arguments)}catch(S){console.error("THREE.WebGLState:",S)}},scissor:function(S){Ie.equals(S)===!1&&(r.scissor(S.x,S.y,S.z,S.w),Ie.copy(S))},viewport:function(S){Re.equals(S)===!1&&(r.viewport(S.x,S.y,S.z,S.w),Re.copy(S))},reset:function(){r.disable(r.BLEND),r.disable(r.CULL_FACE),r.disable(r.DEPTH_TEST),r.disable(r.POLYGON_OFFSET_FILL),r.disable(r.SCISSOR_TEST),r.disable(r.STENCIL_TEST),r.disable(r.SAMPLE_ALPHA_TO_COVERAGE),r.blendEquation(r.FUNC_ADD),r.blendFunc(r.ONE,r.ZERO),r.blendFuncSeparate(r.ONE,r.ZERO,r.ONE,r.ZERO),r.blendColor(0,0,0,0),r.colorMask(!0,!0,!0,!0),r.clearColor(0,0,0,0),r.depthMask(!0),r.depthFunc(r.LESS),n.setReversed(!1),r.clearDepth(1),r.stencilMask(4294967295),r.stencilFunc(r.ALWAYS,0,4294967295),r.stencilOp(r.KEEP,r.KEEP,r.KEEP),r.clearStencil(0),r.cullFace(r.BACK),r.frontFace(r.CCW),r.polygonOffset(0,0),r.activeTexture(r.TEXTURE0),r.bindFramebuffer(r.FRAMEBUFFER,null),r.bindFramebuffer(r.DRAW_FRAMEBUFFER,null),r.bindFramebuffer(r.READ_FRAMEBUFFER,null),r.useProgram(null),r.lineWidth(1),r.scissor(0,0,r.canvas.width,r.canvas.height),r.viewport(0,0,r.canvas.width,r.canvas.height),o={},J=null,fe={},l={},c=new WeakMap,h=[],u=null,d=!1,p=null,f=null,g=null,m=null,v=null,_=null,y=null,M=new we(0,0,0),E=0,R=!1,O=null,H=null,N=null,$=null,B=null,Ie.set(0,0,r.canvas.width,r.canvas.height),Re.set(0,0,r.canvas.width,r.canvas.height),t.reset(),n.reset(),i.reset()}}}function Jg(r,e,t,n,i,s,a){let o=e.has("WEBGL_multisampled_render_to_texture")?e.get("WEBGL_multisampled_render_to_texture"):null,l=typeof navigator!="undefined"&&/OculusBrowser/g.test(navigator.userAgent),c=new ue,h=new WeakMap,u,d=new WeakMap,p=!1;try{p=typeof OffscreenCanvas!="undefined"&&new OffscreenCanvas(1,1).getContext("2d")!==null}catch(w){}function f(w,T){return p?new OffscreenCanvas(w,T):Ps("canvas")}function g(w,T,W){let F=1,S=$e(w);if((S.width>W||S.height>W)&&(F=W/Math.max(S.width,S.height)),F<1){if(typeof HTMLImageElement!="undefined"&&w instanceof HTMLImageElement||typeof HTMLCanvasElement!="undefined"&&w instanceof HTMLCanvasElement||typeof ImageBitmap!="undefined"&&w instanceof ImageBitmap||typeof VideoFrame!="undefined"&&w instanceof VideoFrame){let C=Math.floor(F*S.width),z=Math.floor(F*S.height);u===void 0&&(u=f(C,z));let L=T?f(C,z):u;return L.width=C,L.height=z,L.getContext("2d").drawImage(w,0,0,C,z),console.warn("THREE.WebGLRenderer: Texture has been resized from ("+S.width+"x"+S.height+") to ("+C+"x"+z+")."),L}return"data"in w&&console.warn("THREE.WebGLRenderer: Image in DataTexture is too big ("+S.width+"x"+S.height+")."),w}return w}function m(w){return w.generateMipmaps}function v(w){r.generateMipmap(w)}function _(w){return w.isWebGLCubeRenderTarget?r.TEXTURE_CUBE_MAP:w.isWebGL3DRenderTarget?r.TEXTURE_3D:w.isWebGLArrayRenderTarget||w.isCompressedArrayTexture?r.TEXTURE_2D_ARRAY:r.TEXTURE_2D}function y(w,T,W,F,S=!1){if(w!==null){if(r[w]!==void 0)return r[w];console.warn("THREE.WebGLRenderer: Attempt to use non-existing WebGL internal format '"+w+"'")}let C=T;if(T===r.RED&&(W===r.FLOAT&&(C=r.R32F),W===r.HALF_FLOAT&&(C=r.R16F),W===r.UNSIGNED_BYTE&&(C=r.R8)),T===r.RED_INTEGER&&(W===r.UNSIGNED_BYTE&&(C=r.R8UI),W===r.UNSIGNED_SHORT&&(C=r.R16UI),W===r.UNSIGNED_INT&&(C=r.R32UI),W===r.BYTE&&(C=r.R8I),W===r.SHORT&&(C=r.R16I),W===r.INT&&(C=r.R32I)),T===r.RG&&(W===r.FLOAT&&(C=r.RG32F),W===r.HALF_FLOAT&&(C=r.RG16F),W===r.UNSIGNED_BYTE&&(C=r.RG8)),T===r.RG_INTEGER&&(W===r.UNSIGNED_BYTE&&(C=r.RG8UI),W===r.UNSIGNED_SHORT&&(C=r.RG16UI),W===r.UNSIGNED_INT&&(C=r.RG32UI),W===r.BYTE&&(C=r.RG8I),W===r.SHORT&&(C=r.RG16I),W===r.INT&&(C=r.RG32I)),T===r.RGB_INTEGER&&(W===r.UNSIGNED_BYTE&&(C=r.RGB8UI),W===r.UNSIGNED_SHORT&&(C=r.RGB16UI),W===r.UNSIGNED_INT&&(C=r.RGB32UI),W===r.BYTE&&(C=r.RGB8I),W===r.SHORT&&(C=r.RGB16I),W===r.INT&&(C=r.RGB32I)),T===r.RGBA_INTEGER&&(W===r.UNSIGNED_BYTE&&(C=r.RGBA8UI),W===r.UNSIGNED_SHORT&&(C=r.RGBA16UI),W===r.UNSIGNED_INT&&(C=r.RGBA32UI),W===r.BYTE&&(C=r.RGBA8I),W===r.SHORT&&(C=r.RGBA16I),W===r.INT&&(C=r.RGBA32I)),T===r.RGB&&(W===r.UNSIGNED_INT_5_9_9_9_REV&&(C=r.RGB9_E5),W===r.UNSIGNED_INT_10F_11F_11F_REV&&(C=r.R11F_G11F_B10F)),T===r.RGBA){let z=S?Ta:dt.getTransfer(F);W===r.FLOAT&&(C=r.RGBA32F),W===r.HALF_FLOAT&&(C=r.RGBA16F),W===r.UNSIGNED_BYTE&&(C=z===St?r.SRGB8_ALPHA8:r.RGBA8),W===r.UNSIGNED_SHORT_4_4_4_4&&(C=r.RGBA4),W===r.UNSIGNED_SHORT_5_5_5_1&&(C=r.RGB5_A1)}return C!==r.R16F&&C!==r.R32F&&C!==r.RG16F&&C!==r.RG32F&&C!==r.RGBA16F&&C!==r.RGBA32F||e.get("EXT_color_buffer_float"),C}function M(w,T){let W;return w?T===null||T===Qr||T===Ks?W=r.DEPTH24_STENCIL8:T===oi?W=r.DEPTH32F_STENCIL8:T===qs&&(W=r.DEPTH24_STENCIL8,console.warn("DepthTexture: 16 bit depth attachment is not supported with stencil. Using 24-bit attachment.")):T===null||T===Qr||T===Ks?W=r.DEPTH_COMPONENT24:T===oi?W=r.DEPTH_COMPONENT32F:T===qs&&(W=r.DEPTH_COMPONENT16),W}function E(w,T){return m(w)===!0||w.isFramebufferTexture&&w.minFilter!==Kn&&w.minFilter!==Bn?Math.log2(Math.max(T.width,T.height))+1:w.mipmaps!==void 0&&w.mipmaps.length>0?w.mipmaps.length:w.isCompressedTexture&&Array.isArray(w.image)?T.mipmaps.length:1}function R(w){let T=w.target;T.removeEventListener("dispose",R),(function(W){let F=n.get(W);if(F.__webglInit===void 0)return;let S=W.source,C=d.get(S);if(C){let z=C[F.__cacheKey];z.usedTimes--,z.usedTimes===0&&H(W),Object.keys(C).length===0&&d.delete(S)}n.remove(W)})(T),T.isVideoTexture&&h.delete(T)}function O(w){let T=w.target;T.removeEventListener("dispose",O),(function(W){let F=n.get(W);if(W.depthTexture&&(W.depthTexture.dispose(),n.remove(W.depthTexture)),W.isWebGLCubeRenderTarget)for(let C=0;C<6;C++){if(Array.isArray(F.__webglFramebuffer[C]))for(let z=0;z<F.__webglFramebuffer[C].length;z++)r.deleteFramebuffer(F.__webglFramebuffer[C][z]);else r.deleteFramebuffer(F.__webglFramebuffer[C]);F.__webglDepthbuffer&&r.deleteRenderbuffer(F.__webglDepthbuffer[C])}else{if(Array.isArray(F.__webglFramebuffer))for(let C=0;C<F.__webglFramebuffer.length;C++)r.deleteFramebuffer(F.__webglFramebuffer[C]);else r.deleteFramebuffer(F.__webglFramebuffer);if(F.__webglDepthbuffer&&r.deleteRenderbuffer(F.__webglDepthbuffer),F.__webglMultisampledFramebuffer&&r.deleteFramebuffer(F.__webglMultisampledFramebuffer),F.__webglColorRenderbuffer)for(let C=0;C<F.__webglColorRenderbuffer.length;C++)F.__webglColorRenderbuffer[C]&&r.deleteRenderbuffer(F.__webglColorRenderbuffer[C]);F.__webglDepthRenderbuffer&&r.deleteRenderbuffer(F.__webglDepthRenderbuffer)}let S=W.textures;for(let C=0,z=S.length;C<z;C++){let L=n.get(S[C]);L.__webglTexture&&(r.deleteTexture(L.__webglTexture),a.memory.textures--),n.remove(S[C])}n.remove(W)})(T)}function H(w){let T=n.get(w);r.deleteTexture(T.__webglTexture);let W=w.source;delete d.get(W)[T.__cacheKey],a.memory.textures--}let N=0;function $(w,T){let W=n.get(w);if(w.isVideoTexture&&(function(F){let S=a.render.frame;h.get(F)!==S&&(h.set(F,S),F.update())})(w),w.isRenderTargetTexture===!1&&w.isExternalTexture!==!0&&w.version>0&&W.__version!==w.version){let F=w.image;if(F===null)console.warn("THREE.WebGLRenderer: Texture marked for update but no image data found.");else{if(F.complete!==!1)return void fe(W,w,T);console.warn("THREE.WebGLRenderer: Texture marked for update but image is incomplete")}}else w.isExternalTexture&&(W.__webglTexture=w.sourceTexture?w.sourceTexture:null);t.bindTexture(r.TEXTURE_2D,W.__webglTexture,r.TEXTURE0+T)}let B={[Fn]:r.REPEAT,[Ar]:r.CLAMP_TO_EDGE,[Is]:r.MIRRORED_REPEAT},U={[Kn]:r.NEAREST,[Wl]:r.NEAREST_MIPMAP_NEAREST,[Jr]:r.NEAREST_MIPMAP_LINEAR,[Bn]:r.LINEAR,[js]:r.LINEAR_MIPMAP_NEAREST,[Fi]:r.LINEAR_MIPMAP_LINEAR},te={[sf]:r.NEVER,[uf]:r.ALWAYS,[af]:r.LESS,[su]:r.LEQUAL,[of]:r.EQUAL,[hf]:r.GEQUAL,[lf]:r.GREATER,[cf]:r.NOTEQUAL};function j(w,T){if(T.type!==oi||e.has("OES_texture_float_linear")!==!1||T.magFilter!==Bn&&T.magFilter!==js&&T.magFilter!==Jr&&T.magFilter!==Fi&&T.minFilter!==Bn&&T.minFilter!==js&&T.minFilter!==Jr&&T.minFilter!==Fi||console.warn("THREE.WebGLRenderer: Unable to use linear filtering with floating point textures. OES_texture_float_linear not supported on this device."),r.texParameteri(w,r.TEXTURE_WRAP_S,B[T.wrapS]),r.texParameteri(w,r.TEXTURE_WRAP_T,B[T.wrapT]),w!==r.TEXTURE_3D&&w!==r.TEXTURE_2D_ARRAY||r.texParameteri(w,r.TEXTURE_WRAP_R,B[T.wrapR]),r.texParameteri(w,r.TEXTURE_MAG_FILTER,U[T.magFilter]),r.texParameteri(w,r.TEXTURE_MIN_FILTER,U[T.minFilter]),T.compareFunction&&(r.texParameteri(w,r.TEXTURE_COMPARE_MODE,r.COMPARE_REF_TO_TEXTURE),r.texParameteri(w,r.TEXTURE_COMPARE_FUNC,te[T.compareFunction])),e.has("EXT_texture_filter_anisotropic")===!0){if(T.magFilter===Kn||T.minFilter!==Jr&&T.minFilter!==Fi||T.type===oi&&e.has("OES_texture_float_linear")===!1)return;if(T.anisotropy>1||n.get(T).__currentAnisotropy){let W=e.get("EXT_texture_filter_anisotropic");r.texParameterf(w,W.TEXTURE_MAX_ANISOTROPY_EXT,Math.min(T.anisotropy,i.getMaxAnisotropy())),n.get(T).__currentAnisotropy=T.anisotropy}}}function Q(w,T){let W=!1;w.__webglInit===void 0&&(w.__webglInit=!0,T.addEventListener("dispose",R));let F=T.source,S=d.get(F);S===void 0&&(S={},d.set(F,S));let C=(function(z){let L=[];return L.push(z.wrapS),L.push(z.wrapT),L.push(z.wrapR||0),L.push(z.magFilter),L.push(z.minFilter),L.push(z.anisotropy),L.push(z.internalFormat),L.push(z.format),L.push(z.type),L.push(z.generateMipmaps),L.push(z.premultiplyAlpha),L.push(z.flipY),L.push(z.unpackAlignment),L.push(z.colorSpace),L.join()})(T);if(C!==w.__cacheKey){S[C]===void 0&&(S[C]={texture:r.createTexture(),usedTimes:0},a.memory.textures++,W=!0),S[C].usedTimes++;let z=S[w.__cacheKey];z!==void 0&&(S[w.__cacheKey].usedTimes--,z.usedTimes===0&&H(T)),w.__cacheKey=C,w.__webglTexture=S[C].texture}return W}function J(w,T,W){return Math.floor(Math.floor(w/W)/T)}function fe(w,T,W){let F=r.TEXTURE_2D;(T.isDataArrayTexture||T.isCompressedArrayTexture)&&(F=r.TEXTURE_2D_ARRAY),T.isData3DTexture&&(F=r.TEXTURE_3D);let S=Q(w,T),C=T.source;t.bindTexture(F,w.__webglTexture,r.TEXTURE0+W);let z=n.get(C);if(C.version!==z.__version||S===!0){t.activeTexture(r.TEXTURE0+W);let L=dt.getPrimaries(dt.workingColorSpace),ee=T.colorSpace===es?null:dt.getPrimaries(T.colorSpace),V=T.colorSpace===es||L===ee?r.NONE:r.BROWSER_DEFAULT_WEBGL;r.pixelStorei(r.UNPACK_FLIP_Y_WEBGL,T.flipY),r.pixelStorei(r.UNPACK_PREMULTIPLY_ALPHA_WEBGL,T.premultiplyAlpha),r.pixelStorei(r.UNPACK_ALIGNMENT,T.unpackAlignment),r.pixelStorei(r.UNPACK_COLORSPACE_CONVERSION_WEBGL,V);let K=g(T.image,!1,i.maxTextureSize);K=Ge(T,K);let de=s.convert(T.format,T.colorSpace),Me=s.convert(T.type),me,Ee=y(T.internalFormat,de,Me,T.colorSpace,T.isVideoTexture);j(F,T);let Ue=T.mipmaps,Fe=T.isVideoTexture!==!0,Qe=z.__version===void 0||S===!0,ct=C.dataReady,rt=E(T,K);if(T.isDepthTexture)Ee=M(T.format===so,T.type),Qe&&(Fe?t.texStorage2D(r.TEXTURE_2D,1,Ee,K.width,K.height):t.texImage2D(r.TEXTURE_2D,0,Ee,K.width,K.height,0,de,Me,null));else if(T.isDataTexture)if(Ue.length>0){Fe&&Qe&&t.texStorage2D(r.TEXTURE_2D,rt,Ee,Ue[0].width,Ue[0].height);for(let be=0,Ve=Ue.length;be<Ve;be++)me=Ue[be],Fe?ct&&t.texSubImage2D(r.TEXTURE_2D,be,0,0,me.width,me.height,de,Me,me.data):t.texImage2D(r.TEXTURE_2D,be,Ee,me.width,me.height,0,de,Me,me.data);T.generateMipmaps=!1}else Fe?(Qe&&t.texStorage2D(r.TEXTURE_2D,rt,Ee,K.width,K.height),ct&&(function(be,Ve,Xe,Xt){let Be=be.updateRanges;if(Be.length===0)t.texSubImage2D(r.TEXTURE_2D,0,0,0,Ve.width,Ve.height,Xe,Xt,Ve.data);else{Be.sort((k,Tt)=>k.start-Tt.start);let tt=0;for(let k=1;k<Be.length;k++){let Tt=Be[tt],st=Be[k],Ke=Tt.start+Tt.count,_t=J(st.start,Ve.width,4),fn=J(Tt.start,Ve.width,4);st.start<=Ke+1&&_t===fn&&J(st.start+st.count-1,Ve.width,4)===_t?Tt.count=Math.max(Tt.count,st.start+st.count-Tt.start):(++tt,Be[tt]=st)}Be.length=tt+1;let Je=r.getParameter(r.UNPACK_ROW_LENGTH),Zt=r.getParameter(r.UNPACK_SKIP_PIXELS),ft=r.getParameter(r.UNPACK_SKIP_ROWS);r.pixelStorei(r.UNPACK_ROW_LENGTH,Ve.width);for(let k=0,Tt=Be.length;k<Tt;k++){let st=Be[k],Ke=Math.floor(st.start/4),_t=Math.ceil(st.count/4),fn=Ke%Ve.width,bn=Math.floor(Ke/Ve.width),Tn=_t;r.pixelStorei(r.UNPACK_SKIP_PIXELS,fn),r.pixelStorei(r.UNPACK_SKIP_ROWS,bn),t.texSubImage2D(r.TEXTURE_2D,0,fn,bn,Tn,1,Xe,Xt,Ve.data)}be.clearUpdateRanges(),r.pixelStorei(r.UNPACK_ROW_LENGTH,Je),r.pixelStorei(r.UNPACK_SKIP_PIXELS,Zt),r.pixelStorei(r.UNPACK_SKIP_ROWS,ft)}})(T,K,de,Me)):t.texImage2D(r.TEXTURE_2D,0,Ee,K.width,K.height,0,de,Me,K.data);else if(T.isCompressedTexture)if(T.isCompressedArrayTexture){Fe&&Qe&&t.texStorage3D(r.TEXTURE_2D_ARRAY,rt,Ee,Ue[0].width,Ue[0].height,K.depth);for(let be=0,Ve=Ue.length;be<Ve;be++)if(me=Ue[be],T.format!==li)if(de!==null)if(Fe){if(ct)if(T.layerUpdates.size>0){let Xe=du(me.width,me.height,T.format,T.type);for(let Xt of T.layerUpdates){let Be=me.data.subarray(Xt*Xe/me.data.BYTES_PER_ELEMENT,(Xt+1)*Xe/me.data.BYTES_PER_ELEMENT);t.compressedTexSubImage3D(r.TEXTURE_2D_ARRAY,be,0,0,Xt,me.width,me.height,1,de,Be)}T.clearLayerUpdates()}else t.compressedTexSubImage3D(r.TEXTURE_2D_ARRAY,be,0,0,0,me.width,me.height,K.depth,de,me.data)}else t.compressedTexImage3D(r.TEXTURE_2D_ARRAY,be,Ee,me.width,me.height,K.depth,0,me.data,0,0);else console.warn("THREE.WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()");else Fe?ct&&t.texSubImage3D(r.TEXTURE_2D_ARRAY,be,0,0,0,me.width,me.height,K.depth,de,Me,me.data):t.texImage3D(r.TEXTURE_2D_ARRAY,be,Ee,me.width,me.height,K.depth,0,de,Me,me.data)}else{Fe&&Qe&&t.texStorage2D(r.TEXTURE_2D,rt,Ee,Ue[0].width,Ue[0].height);for(let be=0,Ve=Ue.length;be<Ve;be++)me=Ue[be],T.format!==li?de!==null?Fe?ct&&t.compressedTexSubImage2D(r.TEXTURE_2D,be,0,0,me.width,me.height,de,me.data):t.compressedTexImage2D(r.TEXTURE_2D,be,Ee,me.width,me.height,0,me.data):console.warn("THREE.WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()"):Fe?ct&&t.texSubImage2D(r.TEXTURE_2D,be,0,0,me.width,me.height,de,Me,me.data):t.texImage2D(r.TEXTURE_2D,be,Ee,me.width,me.height,0,de,Me,me.data)}else if(T.isDataArrayTexture)if(Fe){if(Qe&&t.texStorage3D(r.TEXTURE_2D_ARRAY,rt,Ee,K.width,K.height,K.depth),ct)if(T.layerUpdates.size>0){let be=du(K.width,K.height,T.format,T.type);for(let Ve of T.layerUpdates){let Xe=K.data.subarray(Ve*be/K.data.BYTES_PER_ELEMENT,(Ve+1)*be/K.data.BYTES_PER_ELEMENT);t.texSubImage3D(r.TEXTURE_2D_ARRAY,0,0,0,Ve,K.width,K.height,1,de,Me,Xe)}T.clearLayerUpdates()}else t.texSubImage3D(r.TEXTURE_2D_ARRAY,0,0,0,0,K.width,K.height,K.depth,de,Me,K.data)}else t.texImage3D(r.TEXTURE_2D_ARRAY,0,Ee,K.width,K.height,K.depth,0,de,Me,K.data);else if(T.isData3DTexture)Fe?(Qe&&t.texStorage3D(r.TEXTURE_3D,rt,Ee,K.width,K.height,K.depth),ct&&t.texSubImage3D(r.TEXTURE_3D,0,0,0,0,K.width,K.height,K.depth,de,Me,K.data)):t.texImage3D(r.TEXTURE_3D,0,Ee,K.width,K.height,K.depth,0,de,Me,K.data);else if(T.isFramebufferTexture){if(Qe)if(Fe)t.texStorage2D(r.TEXTURE_2D,rt,Ee,K.width,K.height);else{let be=K.width,Ve=K.height;for(let Xe=0;Xe<rt;Xe++)t.texImage2D(r.TEXTURE_2D,Xe,Ee,be,Ve,0,de,Me,null),be>>=1,Ve>>=1}}else if(Ue.length>0){if(Fe&&Qe){let be=$e(Ue[0]);t.texStorage2D(r.TEXTURE_2D,rt,Ee,be.width,be.height)}for(let be=0,Ve=Ue.length;be<Ve;be++)me=Ue[be],Fe?ct&&t.texSubImage2D(r.TEXTURE_2D,be,0,0,de,Me,me):t.texImage2D(r.TEXTURE_2D,be,Ee,de,Me,me);T.generateMipmaps=!1}else if(Fe){if(Qe){let be=$e(K);t.texStorage2D(r.TEXTURE_2D,rt,Ee,be.width,be.height)}ct&&t.texSubImage2D(r.TEXTURE_2D,0,0,0,de,Me,K)}else t.texImage2D(r.TEXTURE_2D,0,Ee,de,Me,K);m(T)&&v(F),z.__version=C.version,T.onUpdate&&T.onUpdate(T)}w.__version=T.version}function re(w,T,W,F,S,C){let z=s.convert(W.format,W.colorSpace),L=s.convert(W.type),ee=y(W.internalFormat,z,L,W.colorSpace),V=n.get(T),K=n.get(W);if(K.__renderTarget=T,!V.__hasExternalTextures){let de=Math.max(1,T.width>>C),Me=Math.max(1,T.height>>C);S===r.TEXTURE_3D||S===r.TEXTURE_2D_ARRAY?t.texImage3D(S,C,ee,de,Me,T.depth,0,z,L,null):t.texImage2D(S,C,ee,de,Me,0,z,L,null)}t.bindFramebuffer(r.FRAMEBUFFER,w),ie(T)?o.framebufferTexture2DMultisampleEXT(r.FRAMEBUFFER,F,S,K.__webglTexture,0,oe(T)):(S===r.TEXTURE_2D||S>=r.TEXTURE_CUBE_MAP_POSITIVE_X&&S<=r.TEXTURE_CUBE_MAP_NEGATIVE_Z)&&r.framebufferTexture2D(r.FRAMEBUFFER,F,S,K.__webglTexture,C),t.bindFramebuffer(r.FRAMEBUFFER,null)}function xe(w,T,W){if(r.bindRenderbuffer(r.RENDERBUFFER,w),T.depthBuffer){let F=T.depthTexture,S=F&&F.isDepthTexture?F.type:null,C=M(T.stencilBuffer,S),z=T.stencilBuffer?r.DEPTH_STENCIL_ATTACHMENT:r.DEPTH_ATTACHMENT,L=oe(T);ie(T)?o.renderbufferStorageMultisampleEXT(r.RENDERBUFFER,L,C,T.width,T.height):W?r.renderbufferStorageMultisample(r.RENDERBUFFER,L,C,T.width,T.height):r.renderbufferStorage(r.RENDERBUFFER,C,T.width,T.height),r.framebufferRenderbuffer(r.FRAMEBUFFER,z,r.RENDERBUFFER,w)}else{let F=T.textures;for(let S=0;S<F.length;S++){let C=F[S],z=s.convert(C.format,C.colorSpace),L=s.convert(C.type),ee=y(C.internalFormat,z,L,C.colorSpace),V=oe(T);W&&ie(T)===!1?r.renderbufferStorageMultisample(r.RENDERBUFFER,V,ee,T.width,T.height):ie(T)?o.renderbufferStorageMultisampleEXT(r.RENDERBUFFER,V,ee,T.width,T.height):r.renderbufferStorage(r.RENDERBUFFER,ee,T.width,T.height)}}r.bindRenderbuffer(r.RENDERBUFFER,null)}function Ie(w,T){if(T&&T.isWebGLCubeRenderTarget)throw new Error("Depth Texture with cube render targets is not supported");if(t.bindFramebuffer(r.FRAMEBUFFER,w),!T.depthTexture||!T.depthTexture.isDepthTexture)throw new Error("renderTarget.depthTexture must be an instance of THREE.DepthTexture");let W=n.get(T.depthTexture);W.__renderTarget=T,W.__webglTexture&&T.depthTexture.image.width===T.width&&T.depthTexture.image.height===T.height||(T.depthTexture.image.width=T.width,T.depthTexture.image.height=T.height,T.depthTexture.needsUpdate=!0),$(T.depthTexture,0);let F=W.__webglTexture,S=oe(T);if(T.depthTexture.format===ro)ie(T)?o.framebufferTexture2DMultisampleEXT(r.FRAMEBUFFER,r.DEPTH_ATTACHMENT,r.TEXTURE_2D,F,0,S):r.framebufferTexture2D(r.FRAMEBUFFER,r.DEPTH_ATTACHMENT,r.TEXTURE_2D,F,0);else{if(T.depthTexture.format!==so)throw new Error("Unknown depthTexture format");ie(T)?o.framebufferTexture2DMultisampleEXT(r.FRAMEBUFFER,r.DEPTH_STENCIL_ATTACHMENT,r.TEXTURE_2D,F,0,S):r.framebufferTexture2D(r.FRAMEBUFFER,r.DEPTH_STENCIL_ATTACHMENT,r.TEXTURE_2D,F,0)}}function Re(w){let T=n.get(w),W=w.isWebGLCubeRenderTarget===!0;if(T.__boundDepthTexture!==w.depthTexture){let F=w.depthTexture;if(T.__depthDisposeCallback&&T.__depthDisposeCallback(),F){let S=()=>{delete T.__boundDepthTexture,delete T.__depthDisposeCallback,F.removeEventListener("dispose",S)};F.addEventListener("dispose",S),T.__depthDisposeCallback=S}T.__boundDepthTexture=F}if(w.depthTexture&&!T.__autoAllocateDepthBuffer){if(W)throw new Error("target.depthTexture not supported in Cube render targets");let F=w.texture.mipmaps;F&&F.length>0?Ie(T.__webglFramebuffer[0],w):Ie(T.__webglFramebuffer,w)}else if(W){T.__webglDepthbuffer=[];for(let F=0;F<6;F++)if(t.bindFramebuffer(r.FRAMEBUFFER,T.__webglFramebuffer[F]),T.__webglDepthbuffer[F]===void 0)T.__webglDepthbuffer[F]=r.createRenderbuffer(),xe(T.__webglDepthbuffer[F],w,!1);else{let S=w.stencilBuffer?r.DEPTH_STENCIL_ATTACHMENT:r.DEPTH_ATTACHMENT,C=T.__webglDepthbuffer[F];r.bindRenderbuffer(r.RENDERBUFFER,C),r.framebufferRenderbuffer(r.FRAMEBUFFER,S,r.RENDERBUFFER,C)}}else{let F=w.texture.mipmaps;if(F&&F.length>0?t.bindFramebuffer(r.FRAMEBUFFER,T.__webglFramebuffer[0]):t.bindFramebuffer(r.FRAMEBUFFER,T.__webglFramebuffer),T.__webglDepthbuffer===void 0)T.__webglDepthbuffer=r.createRenderbuffer(),xe(T.__webglDepthbuffer,w,!1);else{let S=w.stencilBuffer?r.DEPTH_STENCIL_ATTACHMENT:r.DEPTH_ATTACHMENT,C=T.__webglDepthbuffer;r.bindRenderbuffer(r.RENDERBUFFER,C),r.framebufferRenderbuffer(r.FRAMEBUFFER,S,r.RENDERBUFFER,C)}}t.bindFramebuffer(r.FRAMEBUFFER,null)}let De=[],he=[];function oe(w){return Math.min(i.maxSamples,w.samples)}function ie(w){let T=n.get(w);return w.samples>0&&e.has("WEBGL_multisampled_render_to_texture")===!0&&T.__useRenderToTexture!==!1}function Ge(w,T){let W=w.colorSpace,F=w.format,S=w.type;return w.isCompressedTexture===!0||w.isVideoTexture===!0||W!==dn&&W!==es&&(dt.getTransfer(W)===St?F===li&&S===Bi||console.warn("THREE.WebGLTextures: sRGB encoded textures have to use RGBAFormat and UnsignedByteType."):console.error("THREE.WebGLTextures: Unsupported texture color space:",W)),T}function $e(w){return typeof HTMLImageElement!="undefined"&&w instanceof HTMLImageElement?(c.width=w.naturalWidth||w.width,c.height=w.naturalHeight||w.height):typeof VideoFrame!="undefined"&&w instanceof VideoFrame?(c.width=w.displayWidth,c.height=w.displayHeight):(c.width=w.width,c.height=w.height),c}this.allocateTextureUnit=function(){let w=N;return w>=i.maxTextures&&console.warn("THREE.WebGLTextures: Trying to use "+w+" texture units while this GPU supports only "+i.maxTextures),N+=1,w},this.resetTextureUnits=function(){N=0},this.setTexture2D=$,this.setTexture2DArray=function(w,T){let W=n.get(w);w.isRenderTargetTexture===!1&&w.version>0&&W.__version!==w.version?fe(W,w,T):t.bindTexture(r.TEXTURE_2D_ARRAY,W.__webglTexture,r.TEXTURE0+T)},this.setTexture3D=function(w,T){let W=n.get(w);w.isRenderTargetTexture===!1&&w.version>0&&W.__version!==w.version?fe(W,w,T):t.bindTexture(r.TEXTURE_3D,W.__webglTexture,r.TEXTURE0+T)},this.setTextureCube=function(w,T){let W=n.get(w);w.version>0&&W.__version!==w.version?(function(F,S,C){if(S.image.length!==6)return;let z=Q(F,S),L=S.source;t.bindTexture(r.TEXTURE_CUBE_MAP,F.__webglTexture,r.TEXTURE0+C);let ee=n.get(L);if(L.version!==ee.__version||z===!0){t.activeTexture(r.TEXTURE0+C);let V=dt.getPrimaries(dt.workingColorSpace),K=S.colorSpace===es?null:dt.getPrimaries(S.colorSpace),de=S.colorSpace===es||V===K?r.NONE:r.BROWSER_DEFAULT_WEBGL;r.pixelStorei(r.UNPACK_FLIP_Y_WEBGL,S.flipY),r.pixelStorei(r.UNPACK_PREMULTIPLY_ALPHA_WEBGL,S.premultiplyAlpha),r.pixelStorei(r.UNPACK_ALIGNMENT,S.unpackAlignment),r.pixelStorei(r.UNPACK_COLORSPACE_CONVERSION_WEBGL,de);let Me=S.isCompressedTexture||S.image[0].isCompressedTexture,me=S.image[0]&&S.image[0].isDataTexture,Ee=[];for(let Be=0;Be<6;Be++)Ee[Be]=Me||me?me?S.image[Be].image:S.image[Be]:g(S.image[Be],!0,i.maxCubemapSize),Ee[Be]=Ge(S,Ee[Be]);let Ue=Ee[0],Fe=s.convert(S.format,S.colorSpace),Qe=s.convert(S.type),ct=y(S.internalFormat,Fe,Qe,S.colorSpace),rt=S.isVideoTexture!==!0,be=ee.__version===void 0||z===!0,Ve=L.dataReady,Xe,Xt=E(S,Ue);if(j(r.TEXTURE_CUBE_MAP,S),Me){rt&&be&&t.texStorage2D(r.TEXTURE_CUBE_MAP,Xt,ct,Ue.width,Ue.height);for(let Be=0;Be<6;Be++){Xe=Ee[Be].mipmaps;for(let tt=0;tt<Xe.length;tt++){let Je=Xe[tt];S.format!==li?Fe!==null?rt?Ve&&t.compressedTexSubImage2D(r.TEXTURE_CUBE_MAP_POSITIVE_X+Be,tt,0,0,Je.width,Je.height,Fe,Je.data):t.compressedTexImage2D(r.TEXTURE_CUBE_MAP_POSITIVE_X+Be,tt,ct,Je.width,Je.height,0,Je.data):console.warn("THREE.WebGLRenderer: Attempt to load unsupported compressed texture format in .setTextureCube()"):rt?Ve&&t.texSubImage2D(r.TEXTURE_CUBE_MAP_POSITIVE_X+Be,tt,0,0,Je.width,Je.height,Fe,Qe,Je.data):t.texImage2D(r.TEXTURE_CUBE_MAP_POSITIVE_X+Be,tt,ct,Je.width,Je.height,0,Fe,Qe,Je.data)}}}else{if(Xe=S.mipmaps,rt&&be){Xe.length>0&&Xt++;let Be=$e(Ee[0]);t.texStorage2D(r.TEXTURE_CUBE_MAP,Xt,ct,Be.width,Be.height)}for(let Be=0;Be<6;Be++)if(me){rt?Ve&&t.texSubImage2D(r.TEXTURE_CUBE_MAP_POSITIVE_X+Be,0,0,0,Ee[Be].width,Ee[Be].height,Fe,Qe,Ee[Be].data):t.texImage2D(r.TEXTURE_CUBE_MAP_POSITIVE_X+Be,0,ct,Ee[Be].width,Ee[Be].height,0,Fe,Qe,Ee[Be].data);for(let tt=0;tt<Xe.length;tt++){let Je=Xe[tt].image[Be].image;rt?Ve&&t.texSubImage2D(r.TEXTURE_CUBE_MAP_POSITIVE_X+Be,tt+1,0,0,Je.width,Je.height,Fe,Qe,Je.data):t.texImage2D(r.TEXTURE_CUBE_MAP_POSITIVE_X+Be,tt+1,ct,Je.width,Je.height,0,Fe,Qe,Je.data)}}else{rt?Ve&&t.texSubImage2D(r.TEXTURE_CUBE_MAP_POSITIVE_X+Be,0,0,0,Fe,Qe,Ee[Be]):t.texImage2D(r.TEXTURE_CUBE_MAP_POSITIVE_X+Be,0,ct,Fe,Qe,Ee[Be]);for(let tt=0;tt<Xe.length;tt++){let Je=Xe[tt];rt?Ve&&t.texSubImage2D(r.TEXTURE_CUBE_MAP_POSITIVE_X+Be,tt+1,0,0,Fe,Qe,Je.image[Be]):t.texImage2D(r.TEXTURE_CUBE_MAP_POSITIVE_X+Be,tt+1,ct,Fe,Qe,Je.image[Be])}}}m(S)&&v(r.TEXTURE_CUBE_MAP),ee.__version=L.version,S.onUpdate&&S.onUpdate(S)}F.__version=S.version})(W,w,T):t.bindTexture(r.TEXTURE_CUBE_MAP,W.__webglTexture,r.TEXTURE0+T)},this.rebindTextures=function(w,T,W){let F=n.get(w);T!==void 0&&re(F.__webglFramebuffer,w,w.texture,r.COLOR_ATTACHMENT0,r.TEXTURE_2D,0),W!==void 0&&Re(w)},this.setupRenderTarget=function(w){let T=w.texture,W=n.get(w),F=n.get(T);w.addEventListener("dispose",O);let S=w.textures,C=w.isWebGLCubeRenderTarget===!0,z=S.length>1;if(z||(F.__webglTexture===void 0&&(F.__webglTexture=r.createTexture()),F.__version=T.version,a.memory.textures++),C){W.__webglFramebuffer=[];for(let L=0;L<6;L++)if(T.mipmaps&&T.mipmaps.length>0){W.__webglFramebuffer[L]=[];for(let ee=0;ee<T.mipmaps.length;ee++)W.__webglFramebuffer[L][ee]=r.createFramebuffer()}else W.__webglFramebuffer[L]=r.createFramebuffer()}else{if(T.mipmaps&&T.mipmaps.length>0){W.__webglFramebuffer=[];for(let L=0;L<T.mipmaps.length;L++)W.__webglFramebuffer[L]=r.createFramebuffer()}else W.__webglFramebuffer=r.createFramebuffer();if(z)for(let L=0,ee=S.length;L<ee;L++){let V=n.get(S[L]);V.__webglTexture===void 0&&(V.__webglTexture=r.createTexture(),a.memory.textures++)}if(w.samples>0&&ie(w)===!1){W.__webglMultisampledFramebuffer=r.createFramebuffer(),W.__webglColorRenderbuffer=[],t.bindFramebuffer(r.FRAMEBUFFER,W.__webglMultisampledFramebuffer);for(let L=0;L<S.length;L++){let ee=S[L];W.__webglColorRenderbuffer[L]=r.createRenderbuffer(),r.bindRenderbuffer(r.RENDERBUFFER,W.__webglColorRenderbuffer[L]);let V=s.convert(ee.format,ee.colorSpace),K=s.convert(ee.type),de=y(ee.internalFormat,V,K,ee.colorSpace,w.isXRRenderTarget===!0),Me=oe(w);r.renderbufferStorageMultisample(r.RENDERBUFFER,Me,de,w.width,w.height),r.framebufferRenderbuffer(r.FRAMEBUFFER,r.COLOR_ATTACHMENT0+L,r.RENDERBUFFER,W.__webglColorRenderbuffer[L])}r.bindRenderbuffer(r.RENDERBUFFER,null),w.depthBuffer&&(W.__webglDepthRenderbuffer=r.createRenderbuffer(),xe(W.__webglDepthRenderbuffer,w,!0)),t.bindFramebuffer(r.FRAMEBUFFER,null)}}if(C){t.bindTexture(r.TEXTURE_CUBE_MAP,F.__webglTexture),j(r.TEXTURE_CUBE_MAP,T);for(let L=0;L<6;L++)if(T.mipmaps&&T.mipmaps.length>0)for(let ee=0;ee<T.mipmaps.length;ee++)re(W.__webglFramebuffer[L][ee],w,T,r.COLOR_ATTACHMENT0,r.TEXTURE_CUBE_MAP_POSITIVE_X+L,ee);else re(W.__webglFramebuffer[L],w,T,r.COLOR_ATTACHMENT0,r.TEXTURE_CUBE_MAP_POSITIVE_X+L,0);m(T)&&v(r.TEXTURE_CUBE_MAP),t.unbindTexture()}else if(z){for(let L=0,ee=S.length;L<ee;L++){let V=S[L],K=n.get(V),de=r.TEXTURE_2D;(w.isWebGL3DRenderTarget||w.isWebGLArrayRenderTarget)&&(de=w.isWebGL3DRenderTarget?r.TEXTURE_3D:r.TEXTURE_2D_ARRAY),t.bindTexture(de,K.__webglTexture),j(de,V),re(W.__webglFramebuffer,w,V,r.COLOR_ATTACHMENT0+L,de,0),m(V)&&v(de)}t.unbindTexture()}else{let L=r.TEXTURE_2D;if((w.isWebGL3DRenderTarget||w.isWebGLArrayRenderTarget)&&(L=w.isWebGL3DRenderTarget?r.TEXTURE_3D:r.TEXTURE_2D_ARRAY),t.bindTexture(L,F.__webglTexture),j(L,T),T.mipmaps&&T.mipmaps.length>0)for(let ee=0;ee<T.mipmaps.length;ee++)re(W.__webglFramebuffer[ee],w,T,r.COLOR_ATTACHMENT0,L,ee);else re(W.__webglFramebuffer,w,T,r.COLOR_ATTACHMENT0,L,0);m(T)&&v(L),t.unbindTexture()}w.depthBuffer&&Re(w)},this.updateRenderTargetMipmap=function(w){let T=w.textures;for(let W=0,F=T.length;W<F;W++){let S=T[W];if(m(S)){let C=_(w),z=n.get(S).__webglTexture;t.bindTexture(C,z),v(C),t.unbindTexture()}}},this.updateMultisampleRenderTarget=function(w){if(w.samples>0){if(ie(w)===!1){let T=w.textures,W=w.width,F=w.height,S=r.COLOR_BUFFER_BIT,C=w.stencilBuffer?r.DEPTH_STENCIL_ATTACHMENT:r.DEPTH_ATTACHMENT,z=n.get(w),L=T.length>1;if(L)for(let V=0;V<T.length;V++)t.bindFramebuffer(r.FRAMEBUFFER,z.__webglMultisampledFramebuffer),r.framebufferRenderbuffer(r.FRAMEBUFFER,r.COLOR_ATTACHMENT0+V,r.RENDERBUFFER,null),t.bindFramebuffer(r.FRAMEBUFFER,z.__webglFramebuffer),r.framebufferTexture2D(r.DRAW_FRAMEBUFFER,r.COLOR_ATTACHMENT0+V,r.TEXTURE_2D,null,0);t.bindFramebuffer(r.READ_FRAMEBUFFER,z.__webglMultisampledFramebuffer);let ee=w.texture.mipmaps;ee&&ee.length>0?t.bindFramebuffer(r.DRAW_FRAMEBUFFER,z.__webglFramebuffer[0]):t.bindFramebuffer(r.DRAW_FRAMEBUFFER,z.__webglFramebuffer);for(let V=0;V<T.length;V++){if(w.resolveDepthBuffer&&(w.depthBuffer&&(S|=r.DEPTH_BUFFER_BIT),w.stencilBuffer&&w.resolveStencilBuffer&&(S|=r.STENCIL_BUFFER_BIT)),L){r.framebufferRenderbuffer(r.READ_FRAMEBUFFER,r.COLOR_ATTACHMENT0,r.RENDERBUFFER,z.__webglColorRenderbuffer[V]);let K=n.get(T[V]).__webglTexture;r.framebufferTexture2D(r.DRAW_FRAMEBUFFER,r.COLOR_ATTACHMENT0,r.TEXTURE_2D,K,0)}r.blitFramebuffer(0,0,W,F,0,0,W,F,S,r.NEAREST),l===!0&&(De.length=0,he.length=0,De.push(r.COLOR_ATTACHMENT0+V),w.depthBuffer&&w.resolveDepthBuffer===!1&&(De.push(C),he.push(C),r.invalidateFramebuffer(r.DRAW_FRAMEBUFFER,he)),r.invalidateFramebuffer(r.READ_FRAMEBUFFER,De))}if(t.bindFramebuffer(r.READ_FRAMEBUFFER,null),t.bindFramebuffer(r.DRAW_FRAMEBUFFER,null),L)for(let V=0;V<T.length;V++){t.bindFramebuffer(r.FRAMEBUFFER,z.__webglMultisampledFramebuffer),r.framebufferRenderbuffer(r.FRAMEBUFFER,r.COLOR_ATTACHMENT0+V,r.RENDERBUFFER,z.__webglColorRenderbuffer[V]);let K=n.get(T[V]).__webglTexture;t.bindFramebuffer(r.FRAMEBUFFER,z.__webglFramebuffer),r.framebufferTexture2D(r.DRAW_FRAMEBUFFER,r.COLOR_ATTACHMENT0+V,r.TEXTURE_2D,K,0)}t.bindFramebuffer(r.DRAW_FRAMEBUFFER,z.__webglMultisampledFramebuffer)}else if(w.depthBuffer&&w.resolveDepthBuffer===!1&&l){let T=w.stencilBuffer?r.DEPTH_STENCIL_ATTACHMENT:r.DEPTH_ATTACHMENT;r.invalidateFramebuffer(r.DRAW_FRAMEBUFFER,[T])}}},this.setupDepthRenderbuffer=Re,this.setupFrameBufferTexture=re,this.useMultisampledRTT=ie}function Qg(r,e){return{convert:function(t,n=es){let i,s=dt.getTransfer(n);if(t===Bi)return r.UNSIGNED_BYTE;if(t===jl)return r.UNSIGNED_SHORT_4_4_4_4;if(t===ql)return r.UNSIGNED_SHORT_5_5_5_1;if(t===wh)return r.UNSIGNED_INT_5_9_9_9_REV;if(t===Ah)return r.UNSIGNED_INT_10F_11F_11F_REV;if(t===Th)return r.BYTE;if(t===Eh)return r.SHORT;if(t===qs)return r.UNSIGNED_SHORT;if(t===Xl)return r.INT;if(t===Qr)return r.UNSIGNED_INT;if(t===oi)return r.FLOAT;if(t===Ys)return r.HALF_FLOAT;if(t===Jp)return r.ALPHA;if(t===Qp)return r.RGB;if(t===li)return r.RGBA;if(t===ro)return r.DEPTH_COMPONENT;if(t===so)return r.DEPTH_STENCIL;if(t===Yl)return r.RED;if(t===Kl)return r.RED_INTEGER;if(t===ef)return r.RG;if(t===Rh)return r.RG_INTEGER;if(t===Ch)return r.RGBA_INTEGER;if(t===Zl||t===$l||t===Jl||t===Ql)if(s===St){if(i=e.get("WEBGL_compressed_texture_s3tc_srgb"),i===null)return null;if(t===Zl)return i.COMPRESSED_SRGB_S3TC_DXT1_EXT;if(t===$l)return i.COMPRESSED_SRGB_ALPHA_S3TC_DXT1_EXT;if(t===Jl)return i.COMPRESSED_SRGB_ALPHA_S3TC_DXT3_EXT;if(t===Ql)return i.COMPRESSED_SRGB_ALPHA_S3TC_DXT5_EXT}else{if(i=e.get("WEBGL_compressed_texture_s3tc"),i===null)return null;if(t===Zl)return i.COMPRESSED_RGB_S3TC_DXT1_EXT;if(t===$l)return i.COMPRESSED_RGBA_S3TC_DXT1_EXT;if(t===Jl)return i.COMPRESSED_RGBA_S3TC_DXT3_EXT;if(t===Ql)return i.COMPRESSED_RGBA_S3TC_DXT5_EXT}if(t===Ih||t===Ph||t===Lh||t===Dh){if(i=e.get("WEBGL_compressed_texture_pvrtc"),i===null)return null;if(t===Ih)return i.COMPRESSED_RGB_PVRTC_4BPPV1_IMG;if(t===Ph)return i.COMPRESSED_RGB_PVRTC_2BPPV1_IMG;if(t===Lh)return i.COMPRESSED_RGBA_PVRTC_4BPPV1_IMG;if(t===Dh)return i.COMPRESSED_RGBA_PVRTC_2BPPV1_IMG}if(t===Nh||t===Uh||t===Oh){if(i=e.get("WEBGL_compressed_texture_etc"),i===null)return null;if(t===Nh||t===Uh)return s===St?i.COMPRESSED_SRGB8_ETC2:i.COMPRESSED_RGB8_ETC2;if(t===Oh)return s===St?i.COMPRESSED_SRGB8_ALPHA8_ETC2_EAC:i.COMPRESSED_RGBA8_ETC2_EAC}if(t===Fh||t===Bh||t===kh||t===zh||t===Hh||t===Gh||t===Vh||t===Wh||t===Xh||t===jh||t===qh||t===Yh||t===Kh||t===Zh){if(i=e.get("WEBGL_compressed_texture_astc"),i===null)return null;if(t===Fh)return s===St?i.COMPRESSED_SRGB8_ALPHA8_ASTC_4x4_KHR:i.COMPRESSED_RGBA_ASTC_4x4_KHR;if(t===Bh)return s===St?i.COMPRESSED_SRGB8_ALPHA8_ASTC_5x4_KHR:i.COMPRESSED_RGBA_ASTC_5x4_KHR;if(t===kh)return s===St?i.COMPRESSED_SRGB8_ALPHA8_ASTC_5x5_KHR:i.COMPRESSED_RGBA_ASTC_5x5_KHR;if(t===zh)return s===St?i.COMPRESSED_SRGB8_ALPHA8_ASTC_6x5_KHR:i.COMPRESSED_RGBA_ASTC_6x5_KHR;if(t===Hh)return s===St?i.COMPRESSED_SRGB8_ALPHA8_ASTC_6x6_KHR:i.COMPRESSED_RGBA_ASTC_6x6_KHR;if(t===Gh)return s===St?i.COMPRESSED_SRGB8_ALPHA8_ASTC_8x5_KHR:i.COMPRESSED_RGBA_ASTC_8x5_KHR;if(t===Vh)return s===St?i.COMPRESSED_SRGB8_ALPHA8_ASTC_8x6_KHR:i.COMPRESSED_RGBA_ASTC_8x6_KHR;if(t===Wh)return s===St?i.COMPRESSED_SRGB8_ALPHA8_ASTC_8x8_KHR:i.COMPRESSED_RGBA_ASTC_8x8_KHR;if(t===Xh)return s===St?i.COMPRESSED_SRGB8_ALPHA8_ASTC_10x5_KHR:i.COMPRESSED_RGBA_ASTC_10x5_KHR;if(t===jh)return s===St?i.COMPRESSED_SRGB8_ALPHA8_ASTC_10x6_KHR:i.COMPRESSED_RGBA_ASTC_10x6_KHR;if(t===qh)return s===St?i.COMPRESSED_SRGB8_ALPHA8_ASTC_10x8_KHR:i.COMPRESSED_RGBA_ASTC_10x8_KHR;if(t===Yh)return s===St?i.COMPRESSED_SRGB8_ALPHA8_ASTC_10x10_KHR:i.COMPRESSED_RGBA_ASTC_10x10_KHR;if(t===Kh)return s===St?i.COMPRESSED_SRGB8_ALPHA8_ASTC_12x10_KHR:i.COMPRESSED_RGBA_ASTC_12x10_KHR;if(t===Zh)return s===St?i.COMPRESSED_SRGB8_ALPHA8_ASTC_12x12_KHR:i.COMPRESSED_RGBA_ASTC_12x12_KHR}if(t===$h||t===Jh||t===Qh){if(i=e.get("EXT_texture_compression_bptc"),i===null)return null;if(t===$h)return s===St?i.COMPRESSED_SRGB_ALPHA_BPTC_UNORM_EXT:i.COMPRESSED_RGBA_BPTC_UNORM_EXT;if(t===Jh)return i.COMPRESSED_RGB_BPTC_SIGNED_FLOAT_EXT;if(t===Qh)return i.COMPRESSED_RGB_BPTC_UNSIGNED_FLOAT_EXT}if(t===eu||t===tu||t===nu||t===iu){if(i=e.get("EXT_texture_compression_rgtc"),i===null)return null;if(t===eu)return i.COMPRESSED_RED_RGTC1_EXT;if(t===tu)return i.COMPRESSED_SIGNED_RED_RGTC1_EXT;if(t===nu)return i.COMPRESSED_RED_GREEN_RGTC2_EXT;if(t===iu)return i.COMPRESSED_SIGNED_RED_GREEN_RGTC2_EXT}return t===Ks?r.UNSIGNED_INT_24_8:r[t]!==void 0?r[t]:null}}}var Eu=class{constructor(){this.texture=null,this.mesh=null,this.depthNear=0,this.depthFar=0}init(e,t){if(this.texture===null){let n=new Fa(e.texture);e.depthNear===t.depthNear&&e.depthFar===t.depthFar||(this.depthNear=e.depthNear,this.depthFar=e.depthFar),this.texture=n}}getMesh(e){if(this.texture!==null&&this.mesh===null){let t=e.cameras[0].viewport,n=new zt({vertexShader:`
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

}`,uniforms:{depthColor:{value:this.texture},depthWidth:{value:t.z},depthHeight:{value:t.w}}});this.mesh=new Ce(new Mn(20,20),n)}return this.mesh}reset(){this.texture=null,this.mesh=null}getDepthTexture(){return this.texture}},wu=class extends sr{constructor(e,t){super();let n=this,i=null,s=1,a=null,o="local-floor",l=1,c=null,h=null,u=null,d=null,p=null,f=null,g=typeof XRWebGLBinding!="undefined",m=new Eu,v={},_=t.getContextAttributes(),y=null,M=null,E=[],R=[],O=new ue,H=null,N=new Kt;N.viewport=new mt;let $=new Kt;$.viewport=new mt;let B=[N,$],U=new Dl,te=null,j=null;function Q(he){let oe=R.indexOf(he.inputSource);if(oe===-1)return;let ie=E[oe];ie!==void 0&&(ie.update(he.inputSource,he.frame,c||a),ie.dispatchEvent({type:he.type,data:he.inputSource}))}function J(){i.removeEventListener("select",Q),i.removeEventListener("selectstart",Q),i.removeEventListener("selectend",Q),i.removeEventListener("squeeze",Q),i.removeEventListener("squeezestart",Q),i.removeEventListener("squeezeend",Q),i.removeEventListener("end",J),i.removeEventListener("inputsourceschange",fe);for(let he=0;he<E.length;he++){let oe=R[he];oe!==null&&(R[he]=null,E[he].disconnect(oe))}te=null,j=null,m.reset();for(let he in v)delete v[he];e.setRenderTarget(y),p=null,d=null,u=null,i=null,M=null,De.stop(),n.isPresenting=!1,e.setPixelRatio(H),e.setSize(O.width,O.height,!1),n.dispatchEvent({type:"sessionend"})}function fe(he){for(let oe=0;oe<he.removed.length;oe++){let ie=he.removed[oe],Ge=R.indexOf(ie);Ge>=0&&(R[Ge]=null,E[Ge].disconnect(ie))}for(let oe=0;oe<he.added.length;oe++){let ie=he.added[oe],Ge=R.indexOf(ie);if(Ge===-1){for(let w=0;w<E.length;w++){if(w>=R.length){R.push(ie),Ge=w;break}if(R[w]===null){R[w]=ie,Ge=w;break}}if(Ge===-1)break}let $e=E[Ge];$e&&$e.connect(ie)}}this.cameraAutoUpdate=!0,this.enabled=!1,this.isPresenting=!1,this.getController=function(he){let oe=E[he];return oe===void 0&&(oe=new Us,E[he]=oe),oe.getTargetRaySpace()},this.getControllerGrip=function(he){let oe=E[he];return oe===void 0&&(oe=new Us,E[he]=oe),oe.getGripSpace()},this.getHand=function(he){let oe=E[he];return oe===void 0&&(oe=new Us,E[he]=oe),oe.getHandSpace()},this.setFramebufferScaleFactor=function(he){s=he,n.isPresenting===!0&&console.warn("THREE.WebXRManager: Cannot change framebuffer scale while presenting.")},this.setReferenceSpaceType=function(he){o=he,n.isPresenting===!0&&console.warn("THREE.WebXRManager: Cannot change reference space type while presenting.")},this.getReferenceSpace=function(){return c||a},this.setReferenceSpace=function(he){c=he},this.getBaseLayer=function(){return d!==null?d:p},this.getBinding=function(){return u===null&&g&&(u=new XRWebGLBinding(i,t)),u},this.getFrame=function(){return f},this.getSession=function(){return i},this.setSession=async function(he){if(i=he,i!==null){if(y=e.getRenderTarget(),i.addEventListener("select",Q),i.addEventListener("selectstart",Q),i.addEventListener("selectend",Q),i.addEventListener("squeeze",Q),i.addEventListener("squeezestart",Q),i.addEventListener("squeezeend",Q),i.addEventListener("end",J),i.addEventListener("inputsourceschange",fe),_.xrCompatible!==!0&&await t.makeXRCompatible(),H=e.getPixelRatio(),e.getSize(O),g&&"createProjectionLayer"in XRWebGLBinding.prototype){let oe=null,ie=null,Ge=null;_.depth&&(Ge=_.stencil?t.DEPTH24_STENCIL8:t.DEPTH_COMPONENT24,oe=_.stencil?so:ro,ie=_.stencil?Ks:Qr);let $e={colorFormat:t.RGBA8,depthFormat:Ge,scaleFactor:s};u=this.getBinding(),d=u.createProjectionLayer($e),i.updateRenderState({layers:[d]}),e.setPixelRatio(1),e.setSize(d.textureWidth,d.textureHeight,!1),M=new kn(d.textureWidth,d.textureHeight,{format:li,type:Bi,depthTexture:new Oa(d.textureWidth,d.textureHeight,ie,void 0,void 0,void 0,void 0,void 0,void 0,oe),stencilBuffer:_.stencil,colorSpace:e.outputColorSpace,samples:_.antialias?4:0,resolveDepthBuffer:d.ignoreDepthValues===!1,resolveStencilBuffer:d.ignoreDepthValues===!1})}else{let oe={antialias:_.antialias,alpha:!0,depth:_.depth,stencil:_.stencil,framebufferScaleFactor:s};p=new XRWebGLLayer(i,t,oe),i.updateRenderState({baseLayer:p}),e.setPixelRatio(1),e.setSize(p.framebufferWidth,p.framebufferHeight,!1),M=new kn(p.framebufferWidth,p.framebufferHeight,{format:li,type:Bi,colorSpace:e.outputColorSpace,stencilBuffer:_.stencil,resolveDepthBuffer:p.ignoreDepthValues===!1,resolveStencilBuffer:p.ignoreDepthValues===!1})}M.isXRRenderTarget=!0,this.setFoveation(l),c=null,a=await i.requestReferenceSpace(o),De.setContext(i),De.start(),n.isPresenting=!0,n.dispatchEvent({type:"sessionstart"})}},this.getEnvironmentBlendMode=function(){if(i!==null)return i.environmentBlendMode},this.getDepthTexture=function(){return m.getDepthTexture()};let re=new b,xe=new b;function Ie(he,oe){oe===null?he.matrixWorld.copy(he.matrix):he.matrixWorld.multiplyMatrices(oe.matrixWorld,he.matrix),he.matrixWorldInverse.copy(he.matrixWorld).invert()}this.updateCamera=function(he){if(i===null)return;let oe=he.near,ie=he.far;m.texture!==null&&(m.depthNear>0&&(oe=m.depthNear),m.depthFar>0&&(ie=m.depthFar)),U.near=$.near=N.near=oe,U.far=$.far=N.far=ie,te===U.near&&j===U.far||(i.updateRenderState({depthNear:U.near,depthFar:U.far}),te=U.near,j=U.far),U.layers.mask=6|he.layers.mask,N.layers.mask=3&U.layers.mask,$.layers.mask=5&U.layers.mask;let Ge=he.parent,$e=U.cameras;Ie(U,Ge);for(let w=0;w<$e.length;w++)Ie($e[w],Ge);$e.length===2?(function(w,T,W){re.setFromMatrixPosition(T.matrixWorld),xe.setFromMatrixPosition(W.matrixWorld);let F=re.distanceTo(xe),S=T.projectionMatrix.elements,C=W.projectionMatrix.elements,z=S[14]/(S[10]-1),L=S[14]/(S[10]+1),ee=(S[9]+1)/S[5],V=(S[9]-1)/S[5],K=(S[8]-1)/S[0],de=(C[8]+1)/C[0],Me=z*K,me=z*de,Ee=F/(-K+de),Ue=Ee*-K;if(T.matrixWorld.decompose(w.position,w.quaternion,w.scale),w.translateX(Ue),w.translateZ(Ee),w.matrixWorld.compose(w.position,w.quaternion,w.scale),w.matrixWorldInverse.copy(w.matrixWorld).invert(),S[10]===-1)w.projectionMatrix.copy(T.projectionMatrix),w.projectionMatrixInverse.copy(T.projectionMatrixInverse);else{let Fe=z+Ee,Qe=L+Ee,ct=Me-Ue,rt=me+(F-Ue),be=ee*L/Qe*Fe,Ve=V*L/Qe*Fe;w.projectionMatrix.makePerspective(ct,rt,be,Ve,Fe,Qe),w.projectionMatrixInverse.copy(w.projectionMatrix).invert()}})(U,N,$):U.projectionMatrix.copy(N.projectionMatrix),(function(w,T,W){W===null?w.matrix.copy(T.matrixWorld):(w.matrix.copy(W.matrixWorld),w.matrix.invert(),w.matrix.multiply(T.matrixWorld)),w.matrix.decompose(w.position,w.quaternion,w.scale),w.updateMatrixWorld(!0),w.projectionMatrix.copy(T.projectionMatrix),w.projectionMatrixInverse.copy(T.projectionMatrixInverse),w.isPerspectiveCamera&&(w.fov=2*Xr*Math.atan(1/w.projectionMatrix.elements[5]),w.zoom=1)})(he,U,Ge)},this.getCamera=function(){return U},this.getFoveation=function(){if(d!==null||p!==null)return l},this.setFoveation=function(he){l=he,d!==null&&(d.fixedFoveation=he),p!==null&&p.fixedFoveation!==void 0&&(p.fixedFoveation=he)},this.hasDepthSensing=function(){return m.texture!==null},this.getDepthSensingMesh=function(){return m.getMesh(U)},this.getCameraTexture=function(he){return v[he]};let Re=null,De=new Wf;De.setAnimationLoop(function(he,oe){if(h=oe.getViewerPose(c||a),f=oe,h!==null){let ie=h.views;p!==null&&(e.setRenderTargetFramebuffer(M,p.framebuffer),e.setRenderTarget(M));let Ge=!1;ie.length!==U.cameras.length&&(U.cameras.length=0,Ge=!0);for(let w=0;w<ie.length;w++){let T=ie[w],W=null;if(p!==null)W=p.getViewport(T);else{let S=u.getViewSubImage(d,T);W=S.viewport,w===0&&(e.setRenderTargetTextures(M,S.colorTexture,S.depthStencilTexture),e.setRenderTarget(M))}let F=B[w];F===void 0&&(F=new Kt,F.layers.enable(w),F.viewport=new mt,B[w]=F),F.matrix.fromArray(T.transform.matrix),F.matrix.decompose(F.position,F.quaternion,F.scale),F.projectionMatrix.fromArray(T.projectionMatrix),F.projectionMatrixInverse.copy(F.projectionMatrix).invert(),F.viewport.set(W.x,W.y,W.width,W.height),w===0&&(U.matrix.copy(F.matrix),U.matrix.decompose(U.position,U.quaternion,U.scale)),Ge===!0&&U.cameras.push(F)}let $e=i.enabledFeatures;if($e&&$e.includes("depth-sensing")&&i.depthUsage=="gpu-optimized"&&g){u=n.getBinding();let w=u.getDepthInformation(ie[0]);w&&w.isValid&&w.texture&&m.init(w,i.renderState)}if($e&&$e.includes("camera-access")&&g){e.state.unbindTexture(),u=n.getBinding();for(let w=0;w<ie.length;w++){let T=ie[w].camera;if(T){let W=v[T];W||(W=new Fa,v[T]=W);let F=u.getCameraImage(T);W.sourceTexture=F}}}}for(let ie=0;ie<E.length;ie++){let Ge=R[ie],$e=E[ie];Ge!==null&&$e!==void 0&&$e.update(Ge,oe,c||a)}Re&&Re(he,oe),oe.detectedPlanes&&n.dispatchEvent({type:"planesdetected",data:oe}),f=null}),this.setAnimationLoop=function(he){Re=he},this.dispose=function(){}}},is=new pn,ev=new Ne;function tv(r,e){function t(i,s){i.matrixAutoUpdate===!0&&i.updateMatrix(),s.value.copy(i.matrix)}function n(i,s){i.opacity.value=s.opacity,s.color&&i.diffuse.value.copy(s.color),s.emissive&&i.emissive.value.copy(s.emissive).multiplyScalar(s.emissiveIntensity),s.map&&(i.map.value=s.map,t(s.map,i.mapTransform)),s.alphaMap&&(i.alphaMap.value=s.alphaMap,t(s.alphaMap,i.alphaMapTransform)),s.bumpMap&&(i.bumpMap.value=s.bumpMap,t(s.bumpMap,i.bumpMapTransform),i.bumpScale.value=s.bumpScale,s.side===en&&(i.bumpScale.value*=-1)),s.normalMap&&(i.normalMap.value=s.normalMap,t(s.normalMap,i.normalMapTransform),i.normalScale.value.copy(s.normalScale),s.side===en&&i.normalScale.value.negate()),s.displacementMap&&(i.displacementMap.value=s.displacementMap,t(s.displacementMap,i.displacementMapTransform),i.displacementScale.value=s.displacementScale,i.displacementBias.value=s.displacementBias),s.emissiveMap&&(i.emissiveMap.value=s.emissiveMap,t(s.emissiveMap,i.emissiveMapTransform)),s.specularMap&&(i.specularMap.value=s.specularMap,t(s.specularMap,i.specularMapTransform)),s.alphaTest>0&&(i.alphaTest.value=s.alphaTest);let a=e.get(s),o=a.envMap,l=a.envMapRotation;o&&(i.envMap.value=o,is.copy(l),is.x*=-1,is.y*=-1,is.z*=-1,o.isCubeTexture&&o.isRenderTargetTexture===!1&&(is.y*=-1,is.z*=-1),i.envMapRotation.value.setFromMatrix4(ev.makeRotationFromEuler(is)),i.flipEnvMap.value=o.isCubeTexture&&o.isRenderTargetTexture===!1?-1:1,i.reflectivity.value=s.reflectivity,i.ior.value=s.ior,i.refractionRatio.value=s.refractionRatio),s.lightMap&&(i.lightMap.value=s.lightMap,i.lightMapIntensity.value=s.lightMapIntensity,t(s.lightMap,i.lightMapTransform)),s.aoMap&&(i.aoMap.value=s.aoMap,i.aoMapIntensity.value=s.aoMapIntensity,t(s.aoMap,i.aoMapTransform))}return{refreshFogUniforms:function(i,s){s.color.getRGB(i.fogColor.value,cu(r)),s.isFog?(i.fogNear.value=s.near,i.fogFar.value=s.far):s.isFogExp2&&(i.fogDensity.value=s.density)},refreshMaterialUniforms:function(i,s,a,o,l){s.isMeshBasicMaterial||s.isMeshLambertMaterial?n(i,s):s.isMeshToonMaterial?(n(i,s),(function(c,h){h.gradientMap&&(c.gradientMap.value=h.gradientMap)})(i,s)):s.isMeshPhongMaterial?(n(i,s),(function(c,h){c.specular.value.copy(h.specular),c.shininess.value=Math.max(h.shininess,1e-4)})(i,s)):s.isMeshStandardMaterial?(n(i,s),(function(c,h){c.metalness.value=h.metalness,h.metalnessMap&&(c.metalnessMap.value=h.metalnessMap,t(h.metalnessMap,c.metalnessMapTransform)),c.roughness.value=h.roughness,h.roughnessMap&&(c.roughnessMap.value=h.roughnessMap,t(h.roughnessMap,c.roughnessMapTransform)),h.envMap&&(c.envMapIntensity.value=h.envMapIntensity)})(i,s),s.isMeshPhysicalMaterial&&(function(c,h,u){c.ior.value=h.ior,h.sheen>0&&(c.sheenColor.value.copy(h.sheenColor).multiplyScalar(h.sheen),c.sheenRoughness.value=h.sheenRoughness,h.sheenColorMap&&(c.sheenColorMap.value=h.sheenColorMap,t(h.sheenColorMap,c.sheenColorMapTransform)),h.sheenRoughnessMap&&(c.sheenRoughnessMap.value=h.sheenRoughnessMap,t(h.sheenRoughnessMap,c.sheenRoughnessMapTransform))),h.clearcoat>0&&(c.clearcoat.value=h.clearcoat,c.clearcoatRoughness.value=h.clearcoatRoughness,h.clearcoatMap&&(c.clearcoatMap.value=h.clearcoatMap,t(h.clearcoatMap,c.clearcoatMapTransform)),h.clearcoatRoughnessMap&&(c.clearcoatRoughnessMap.value=h.clearcoatRoughnessMap,t(h.clearcoatRoughnessMap,c.clearcoatRoughnessMapTransform)),h.clearcoatNormalMap&&(c.clearcoatNormalMap.value=h.clearcoatNormalMap,t(h.clearcoatNormalMap,c.clearcoatNormalMapTransform),c.clearcoatNormalScale.value.copy(h.clearcoatNormalScale),h.side===en&&c.clearcoatNormalScale.value.negate())),h.dispersion>0&&(c.dispersion.value=h.dispersion),h.iridescence>0&&(c.iridescence.value=h.iridescence,c.iridescenceIOR.value=h.iridescenceIOR,c.iridescenceThicknessMinimum.value=h.iridescenceThicknessRange[0],c.iridescenceThicknessMaximum.value=h.iridescenceThicknessRange[1],h.iridescenceMap&&(c.iridescenceMap.value=h.iridescenceMap,t(h.iridescenceMap,c.iridescenceMapTransform)),h.iridescenceThicknessMap&&(c.iridescenceThicknessMap.value=h.iridescenceThicknessMap,t(h.iridescenceThicknessMap,c.iridescenceThicknessMapTransform))),h.transmission>0&&(c.transmission.value=h.transmission,c.transmissionSamplerMap.value=u.texture,c.transmissionSamplerSize.value.set(u.width,u.height),h.transmissionMap&&(c.transmissionMap.value=h.transmissionMap,t(h.transmissionMap,c.transmissionMapTransform)),c.thickness.value=h.thickness,h.thicknessMap&&(c.thicknessMap.value=h.thicknessMap,t(h.thicknessMap,c.thicknessMapTransform)),c.attenuationDistance.value=h.attenuationDistance,c.attenuationColor.value.copy(h.attenuationColor)),h.anisotropy>0&&(c.anisotropyVector.value.set(h.anisotropy*Math.cos(h.anisotropyRotation),h.anisotropy*Math.sin(h.anisotropyRotation)),h.anisotropyMap&&(c.anisotropyMap.value=h.anisotropyMap,t(h.anisotropyMap,c.anisotropyMapTransform))),c.specularIntensity.value=h.specularIntensity,c.specularColor.value.copy(h.specularColor),h.specularColorMap&&(c.specularColorMap.value=h.specularColorMap,t(h.specularColorMap,c.specularColorMapTransform)),h.specularIntensityMap&&(c.specularIntensityMap.value=h.specularIntensityMap,t(h.specularIntensityMap,c.specularIntensityMapTransform))})(i,s,l)):s.isMeshMatcapMaterial?(n(i,s),(function(c,h){h.matcap&&(c.matcap.value=h.matcap)})(i,s)):s.isMeshDepthMaterial?n(i,s):s.isMeshDistanceMaterial?(n(i,s),(function(c,h){let u=e.get(h).light;c.referencePosition.value.setFromMatrixPosition(u.matrixWorld),c.nearDistance.value=u.shadow.camera.near,c.farDistance.value=u.shadow.camera.far})(i,s)):s.isMeshNormalMaterial?n(i,s):s.isLineBasicMaterial?((function(c,h){c.diffuse.value.copy(h.color),c.opacity.value=h.opacity,h.map&&(c.map.value=h.map,t(h.map,c.mapTransform))})(i,s),s.isLineDashedMaterial&&(function(c,h){c.dashSize.value=h.dashSize,c.totalSize.value=h.dashSize+h.gapSize,c.scale.value=h.scale})(i,s)):s.isPointsMaterial?(function(c,h,u,d){c.diffuse.value.copy(h.color),c.opacity.value=h.opacity,c.size.value=h.size*u,c.scale.value=.5*d,h.map&&(c.map.value=h.map,t(h.map,c.uvTransform)),h.alphaMap&&(c.alphaMap.value=h.alphaMap,t(h.alphaMap,c.alphaMapTransform)),h.alphaTest>0&&(c.alphaTest.value=h.alphaTest)})(i,s,a,o):s.isSpriteMaterial?(function(c,h){c.diffuse.value.copy(h.color),c.opacity.value=h.opacity,c.rotation.value=h.rotation,h.map&&(c.map.value=h.map,t(h.map,c.mapTransform)),h.alphaMap&&(c.alphaMap.value=h.alphaMap,t(h.alphaMap,c.alphaMapTransform)),h.alphaTest>0&&(c.alphaTest.value=h.alphaTest)})(i,s):s.isShadowMaterial?(i.color.value.copy(s.color),i.opacity.value=s.opacity):s.isShaderMaterial&&(s.uniformsNeedUpdate=!1)}}}function nv(r,e,t,n){let i={},s={},a=[],o=r.getParameter(r.MAX_UNIFORM_BUFFER_BINDINGS);function l(u,d,p,f){let g=u.value,m=d+"_"+p;if(f[m]===void 0)return f[m]=typeof g=="number"||typeof g=="boolean"?g:g.clone(),!0;{let v=f[m];if(typeof g=="number"||typeof g=="boolean"){if(v!==g)return f[m]=g,!0}else if(v.equals(g)===!1)return v.copy(g),!0}return!1}function c(u){let d={boundary:0,storage:0};return typeof u=="number"||typeof u=="boolean"?(d.boundary=4,d.storage=4):u.isVector2?(d.boundary=8,d.storage=8):u.isVector3||u.isColor?(d.boundary=16,d.storage=12):u.isVector4?(d.boundary=16,d.storage=16):u.isMatrix3?(d.boundary=48,d.storage=48):u.isMatrix4?(d.boundary=64,d.storage=64):u.isTexture?console.warn("THREE.WebGLRenderer: Texture samplers can not be part of an uniforms group."):console.warn("THREE.WebGLRenderer: Unsupported uniform value type.",u),d}function h(u){let d=u.target;d.removeEventListener("dispose",h);let p=a.indexOf(d.__bindingPointIndex);a.splice(p,1),r.deleteBuffer(i[d.id]),delete i[d.id],delete s[d.id]}return{bind:function(u,d){let p=d.program;n.uniformBlockBinding(u,p)},update:function(u,d){let p=i[u.id];p===void 0&&((function(m){let v=m.uniforms,_=0,y=16;for(let E=0,R=v.length;E<R;E++){let O=Array.isArray(v[E])?v[E]:[v[E]];for(let H=0,N=O.length;H<N;H++){let $=O[H],B=Array.isArray($.value)?$.value:[$.value];for(let U=0,te=B.length;U<te;U++){let j=c(B[U]),Q=_%y,J=Q%j.boundary,fe=Q+J;_+=J,fe!==0&&y-fe<j.storage&&(_+=y-fe),$.__data=new Float32Array(j.storage/Float32Array.BYTES_PER_ELEMENT),$.__offset=_,_+=j.storage}}}let M=_%y;M>0&&(_+=y-M),m.__size=_,m.__cache={}})(u),p=(function(m){let v=(function(){for(let E=0;E<o;E++)if(a.indexOf(E)===-1)return a.push(E),E;return console.error("THREE.WebGLRenderer: Maximum number of simultaneously usable uniforms groups reached."),0})();m.__bindingPointIndex=v;let _=r.createBuffer(),y=m.__size,M=m.usage;return r.bindBuffer(r.UNIFORM_BUFFER,_),r.bufferData(r.UNIFORM_BUFFER,y,M),r.bindBuffer(r.UNIFORM_BUFFER,null),r.bindBufferBase(r.UNIFORM_BUFFER,v,_),_})(u),i[u.id]=p,u.addEventListener("dispose",h));let f=d.program;n.updateUBOMapping(u,f);let g=e.render.frame;s[u.id]!==g&&((function(m){let v=i[m.id],_=m.uniforms,y=m.__cache;r.bindBuffer(r.UNIFORM_BUFFER,v);for(let M=0,E=_.length;M<E;M++){let R=Array.isArray(_[M])?_[M]:[_[M]];for(let O=0,H=R.length;O<H;O++){let N=R[O];if(l(N,M,O,y)===!0){let $=N.__offset,B=Array.isArray(N.value)?N.value:[N.value],U=0;for(let te=0;te<B.length;te++){let j=B[te],Q=c(j);typeof j=="number"||typeof j=="boolean"?(N.__data[0]=j,r.bufferSubData(r.UNIFORM_BUFFER,$+U,N.__data)):j.isMatrix3?(N.__data[0]=j.elements[0],N.__data[1]=j.elements[1],N.__data[2]=j.elements[2],N.__data[3]=0,N.__data[4]=j.elements[3],N.__data[5]=j.elements[4],N.__data[6]=j.elements[5],N.__data[7]=0,N.__data[8]=j.elements[6],N.__data[9]=j.elements[7],N.__data[10]=j.elements[8],N.__data[11]=0):(j.toArray(N.__data,U),U+=Q.storage/Float32Array.BYTES_PER_ELEMENT)}r.bufferSubData(r.UNIFORM_BUFFER,$,N.__data)}}}r.bindBuffer(r.UNIFORM_BUFFER,null)})(u),s[u.id]=g)},dispose:function(){for(let u in i)r.deleteBuffer(i[u]);a=[],i={},s={}}}}var ic=class{constructor(e={}){let{canvas:t=df(),context:n=null,depth:i=!0,stencil:s=!1,alpha:a=!1,antialias:o=!1,premultipliedAlpha:l=!0,preserveDrawingBuffer:c=!1,powerPreference:h="default",failIfMajorPerformanceCaveat:u=!1,reversedDepthBuffer:d=!1}=e,p;if(this.isWebGLRenderer=!0,n!==null){if(typeof WebGLRenderingContext!="undefined"&&n instanceof WebGLRenderingContext)throw new Error("THREE.WebGLRenderer: WebGL 1 is not supported since r163.");p=n.getContextAttributes().alpha}else p=a;let f=new Uint32Array(4),g=new Int32Array(4),m=null,v=null,_=[],y=[];this.domElement=t,this.debug={checkShaderErrors:!0,onShaderError:null},this.autoClear=!0,this.autoClearColor=!0,this.autoClearDepth=!0,this.autoClearStencil=!0,this.sortObjects=!0,this.clippingPlanes=[],this.localClippingEnabled=!1,this.toneMapping=ur,this.toneMappingExposure=1,this.transmissionResolutionScale=1;let M=this,E=!1;this._outputColorSpace=Nt;let R=0,O=0,H=null,N=-1,$=null,B=new mt,U=new mt,te=null,j=new we(0),Q=0,J=t.width,fe=t.height,re=1,xe=null,Ie=null,Re=new mt(0,0,J,fe),De=new mt(0,0,J,fe),he=!1,oe=new Ir,ie=!1,Ge=!1,$e=new Ne,w=new b,T=new mt,W={background:null,fog:null,environment:null,overrideMaterial:null,isScene:!0},F=!1;function S(){return H===null?re:1}let C,z,L,ee,V,K,de,Me,me,Ee,Ue,Fe,Qe,ct,rt,be,Ve,Xe,Xt,Be,tt,Je,Zt,ft,k=n;function Tt(x,I){return t.getContext(x,I)}try{let x={alpha:!0,depth:i,stencil:s,antialias:o,premultipliedAlpha:l,preserveDrawingBuffer:c,powerPreference:h,failIfMajorPerformanceCaveat:u};if("setAttribute"in t&&t.setAttribute("data-engine",`three.js r${"180"}`),t.addEventListener("webglcontextlost",_t,!1),t.addEventListener("webglcontextrestored",fn,!1),t.addEventListener("webglcontextcreationerror",bn,!1),k===null){let I="webgl2";if(k=Tt(I,x),k===null)throw Tt(I)?new Error("Error creating WebGL context with your selected attributes."):new Error("Error creating WebGL context.")}}catch(x){throw console.error("THREE.WebGLRenderer: "+x.message),x}function st(){C=new B0(k),C.init(),Je=new Qg(k,C),z=new D0(k,C,e,Je),L=new $g(k,C),z.reversedDepthBuffer&&d&&L.buffers.depth.setReversed(!0),ee=new H0(k),V=new Hg,K=new Jg(k,C,L,V,z,Je,ee),de=new U0(M),Me=new F0(M),me=new R0(k),Zt=new P0(k,me),Ee=new k0(k,me,ee,Zt),Ue=new V0(k,Ee,me,ee),Xt=new G0(k,z,K),be=new N0(V),Fe=new zg(M,de,Me,C,z,Zt,be),Qe=new tv(M,V),ct=new Vg,rt=new Yg(C),Xe=new I0(M,de,Me,L,Ue,p,l),Ve=new Kg(M,Ue,z),ft=new nv(k,ee,z,L),Be=new L0(k,C,ee),tt=new z0(k,C,ee),ee.programs=Fe.programs,M.capabilities=z,M.extensions=C,M.properties=V,M.renderLists=ct,M.shadowMap=Ve,M.state=L,M.info=ee}st();let Ke=new wu(M,k);function _t(x){x.preventDefault(),console.log("THREE.WebGLRenderer: Context Lost."),E=!0}function fn(){console.log("THREE.WebGLRenderer: Context Restored."),E=!1;let x=ee.autoReset,I=Ve.enabled,Y=Ve.autoUpdate,se=Ve.needsUpdate,Z=Ve.type;st(),ee.autoReset=x,Ve.enabled=I,Ve.autoUpdate=Y,Ve.needsUpdate=se,Ve.type=Z}function bn(x){console.error("THREE.WebGLRenderer: A WebGL context could not be created. Reason: ",x.statusMessage)}function Tn(x){let I=x.target;I.removeEventListener("dispose",Tn),(function(Y){(function(se){let Z=V.get(se).programs;Z!==void 0&&(Z.forEach(function(X){Fe.releaseProgram(X)}),se.isShaderMaterial&&Fe.releaseShaderCache(se))})(Y),V.remove(Y)})(I)}function Gn(x,I,Y){x.transparent===!0&&x.side===Ot&&x.forceSinglePass===!1?(x.side=en,x.needsUpdate=!0,Wn(x,I,Y),x.side=Qn,x.needsUpdate=!0,Wn(x,I,Y),x.side=Ot):Wn(x,I,Y)}this.xr=Ke,this.getContext=function(){return k},this.getContextAttributes=function(){return k.getContextAttributes()},this.forceContextLoss=function(){let x=C.get("WEBGL_lose_context");x&&x.loseContext()},this.forceContextRestore=function(){let x=C.get("WEBGL_lose_context");x&&x.restoreContext()},this.getPixelRatio=function(){return re},this.setPixelRatio=function(x){x!==void 0&&(re=x,this.setSize(J,fe,!1))},this.getSize=function(x){return x.set(J,fe)},this.setSize=function(x,I,Y=!0){Ke.isPresenting?console.warn("THREE.WebGLRenderer: Can't change size while VR device is presenting."):(J=x,fe=I,t.width=Math.floor(x*re),t.height=Math.floor(I*re),Y===!0&&(t.style.width=x+"px",t.style.height=I+"px"),this.setViewport(0,0,x,I))},this.getDrawingBufferSize=function(x){return x.set(J*re,fe*re).floor()},this.setDrawingBufferSize=function(x,I,Y){J=x,fe=I,re=Y,t.width=Math.floor(x*Y),t.height=Math.floor(I*Y),this.setViewport(0,0,x,I)},this.getCurrentViewport=function(x){return x.copy(B)},this.getViewport=function(x){return x.copy(Re)},this.setViewport=function(x,I,Y,se){x.isVector4?Re.set(x.x,x.y,x.z,x.w):Re.set(x,I,Y,se),L.viewport(B.copy(Re).multiplyScalar(re).round())},this.getScissor=function(x){return x.copy(De)},this.setScissor=function(x,I,Y,se){x.isVector4?De.set(x.x,x.y,x.z,x.w):De.set(x,I,Y,se),L.scissor(U.copy(De).multiplyScalar(re).round())},this.getScissorTest=function(){return he},this.setScissorTest=function(x){L.setScissorTest(he=x)},this.setOpaqueSort=function(x){xe=x},this.setTransparentSort=function(x){Ie=x},this.getClearColor=function(x){return x.copy(Xe.getClearColor())},this.setClearColor=function(){Xe.setClearColor(...arguments)},this.getClearAlpha=function(){return Xe.getClearAlpha()},this.setClearAlpha=function(){Xe.setClearAlpha(...arguments)},this.clear=function(x=!0,I=!0,Y=!0){let se=0;if(x){let Z=!1;if(H!==null){let X=H.texture.format;Z=X===Ch||X===Rh||X===Kl}if(Z){let X=H.texture.type,ne=X===Bi||X===Qr||X===qs||X===Ks||X===jl||X===ql,ge=Xe.getClearColor(),ye=Xe.getClearAlpha(),Se=ge.r,_e=ge.g,ke=ge.b;ne?(f[0]=Se,f[1]=_e,f[2]=ke,f[3]=ye,k.clearBufferuiv(k.COLOR,0,f)):(g[0]=Se,g[1]=_e,g[2]=ke,g[3]=ye,k.clearBufferiv(k.COLOR,0,g))}else se|=k.COLOR_BUFFER_BIT}I&&(se|=k.DEPTH_BUFFER_BIT),Y&&(se|=k.STENCIL_BUFFER_BIT,this.state.buffers.stencil.setMask(4294967295)),k.clear(se)},this.clearColor=function(){this.clear(!0,!1,!1)},this.clearDepth=function(){this.clear(!1,!0,!1)},this.clearStencil=function(){this.clear(!1,!1,!0)},this.dispose=function(){t.removeEventListener("webglcontextlost",_t,!1),t.removeEventListener("webglcontextrestored",fn,!1),t.removeEventListener("webglcontextcreationerror",bn,!1),Xe.dispose(),ct.dispose(),rt.dispose(),V.dispose(),de.dispose(),Me.dispose(),Ue.dispose(),Zt.dispose(),ft.dispose(),Fe.dispose(),Ke.dispose(),Ke.removeEventListener("sessionstart",Vn),Ke.removeEventListener("sessionend",pr),wn.stop()},this.renderBufferDirect=function(x,I,Y,se,Z,X){I===null&&(I=W);let ne=Z.isMesh&&Z.matrixWorld.determinant()<0,ge=(function(We,yt,$t,He,Pe){yt.isScene!==!0&&(yt=W),K.resetTextureUnits();let jt=yt.fog,gr=He.isMeshStandardMaterial?yt.environment:null,mn=H===null?M.outputColorSpace:H.isXRRenderTarget===!0?H.texture.colorSpace:dn,Dt=(He.isMeshStandardMaterial?Me:de).get(He.envMap||gr),Ht=He.vertexColors===!0&&!!$t.attributes.color&&$t.attributes.color.itemSize===4,ji=!!$t.attributes.tangent&&(!!He.normalMap||He.anisotropy>0),Xn=!!$t.morphAttributes.position,ls=!!$t.morphAttributes.normal,hn=!!$t.morphAttributes.color,Si=ur;He.toneMapped&&(H!==null&&H.isXRRenderTarget!==!0||(Si=M.toneMapping));let vr=$t.morphAttributes.position||$t.morphAttributes.normal||$t.morphAttributes.color,cs=vr!==void 0?vr.length:0,ht=V.get(He),ra=v.state.lights;if(ie===!0&&(Ge===!0||We!==$)){let Nn=We===$&&He.id===N;be.setState(He,We,Nn)}let jn=!1;He.version===ht.__version?ht.needsLights&&ht.lightsStateVersion!==ra.state.version||ht.outputColorSpace!==mn||Pe.isBatchedMesh&&ht.batching===!1?jn=!0:Pe.isBatchedMesh||ht.batching!==!0?Pe.isBatchedMesh&&ht.batchingColor===!0&&Pe.colorTexture===null||Pe.isBatchedMesh&&ht.batchingColor===!1&&Pe.colorTexture!==null||Pe.isInstancedMesh&&ht.instancing===!1?jn=!0:Pe.isInstancedMesh||ht.instancing!==!0?Pe.isSkinnedMesh&&ht.skinning===!1?jn=!0:Pe.isSkinnedMesh||ht.skinning!==!0?Pe.isInstancedMesh&&ht.instancingColor===!0&&Pe.instanceColor===null||Pe.isInstancedMesh&&ht.instancingColor===!1&&Pe.instanceColor!==null||Pe.isInstancedMesh&&ht.instancingMorph===!0&&Pe.morphTexture===null||Pe.isInstancedMesh&&ht.instancingMorph===!1&&Pe.morphTexture!==null||ht.envMap!==Dt||He.fog===!0&&ht.fog!==jt?jn=!0:ht.numClippingPlanes===void 0||ht.numClippingPlanes===be.numPlanes&&ht.numIntersection===be.numIntersection?(ht.vertexAlphas!==Ht||ht.vertexTangents!==ji||ht.morphTargets!==Xn||ht.morphNormals!==ls||ht.morphColors!==hn||ht.toneMapping!==Si||ht.morphTargetsCount!==cs)&&(jn=!0):jn=!0:jn=!0:jn=!0:jn=!0:(jn=!0,ht.__version=He.version);let bi=ht.currentProgram;jn===!0&&(bi=Wn(He,yt,Pe));let hs=!1,Or=!1,sa=!1,It=bi.getUniforms(),Ti=ht.uniforms;if(L.useProgram(bi.program)&&(hs=!0,Or=!0,sa=!0),He.id!==N&&(N=He.id,Or=!0),hs||$!==We){L.buffers.depth.getReversed()&&We.reversedDepth!==!0&&(We._reversedDepth=!0,We.updateProjectionMatrix()),It.setValue(k,"projectionMatrix",We.projectionMatrix),It.setValue(k,"viewMatrix",We.matrixWorldInverse);let Nn=It.map.cameraPosition;Nn!==void 0&&Nn.setValue(k,w.setFromMatrixPosition(We.matrixWorld)),z.logarithmicDepthBuffer&&It.setValue(k,"logDepthBufFC",2/(Math.log(We.far+1)/Math.LN2)),(He.isMeshPhongMaterial||He.isMeshToonMaterial||He.isMeshLambertMaterial||He.isMeshBasicMaterial||He.isMeshStandardMaterial||He.isShaderMaterial)&&It.setValue(k,"isOrthographic",We.isOrthographicCamera===!0),$!==We&&($=We,Or=!0,sa=!0)}if(Pe.isSkinnedMesh){It.setOptional(k,Pe,"bindMatrix"),It.setOptional(k,Pe,"bindMatrixInverse");let Nn=Pe.skeleton;Nn&&(Nn.boneTexture===null&&Nn.computeBoneTexture(),It.setValue(k,"boneTexture",Nn.boneTexture,K))}Pe.isBatchedMesh&&(It.setOptional(k,Pe,"batchingTexture"),It.setValue(k,"batchingTexture",Pe._matricesTexture,K),It.setOptional(k,Pe,"batchingIdTexture"),It.setValue(k,"batchingIdTexture",Pe._indirectTexture,K),It.setOptional(k,Pe,"batchingColorTexture"),Pe._colorsTexture!==null&&It.setValue(k,"batchingColorTexture",Pe._colorsTexture,K));let aa=$t.morphAttributes;aa.position===void 0&&aa.normal===void 0&&aa.color===void 0||Xt.update(Pe,$t,bi),(Or||ht.receiveShadow!==Pe.receiveShadow)&&(ht.receiveShadow=Pe.receiveShadow,It.setValue(k,"receiveShadow",Pe.receiveShadow)),He.isMeshGouraudMaterial&&He.envMap!==null&&(Ti.envMap.value=Dt,Ti.flipEnvMap.value=Dt.isCubeTexture&&Dt.isRenderTargetTexture===!1?-1:1),He.isMeshStandardMaterial&&He.envMap===null&&yt.environment!==null&&(Ti.envMapIntensity.value=yt.environmentIntensity),Or&&(It.setValue(k,"toneMappingExposure",M.toneMappingExposure),ht.needsLights&&(gn=sa,(An=Ti).ambientLightColor.needsUpdate=gn,An.lightProbe.needsUpdate=gn,An.directionalLights.needsUpdate=gn,An.directionalLightShadows.needsUpdate=gn,An.pointLights.needsUpdate=gn,An.pointLightShadows.needsUpdate=gn,An.spotLights.needsUpdate=gn,An.spotLightShadows.needsUpdate=gn,An.rectAreaLights.needsUpdate=gn,An.hemisphereLights.needsUpdate=gn),jt&&He.fog===!0&&Qe.refreshFogUniforms(Ti,jt),Qe.refreshMaterialUniforms(Ti,He,re,fe,v.state.transmissionRenderTarget[We.id]),Js.upload(k,Dn(ht),Ti,K));var An,gn;if(He.isShaderMaterial&&He.uniformsNeedUpdate===!0&&(Js.upload(k,Dn(ht),Ti,K),He.uniformsNeedUpdate=!1),He.isSpriteMaterial&&It.setValue(k,"center",Pe.center),It.setValue(k,"modelViewMatrix",Pe.modelViewMatrix),It.setValue(k,"normalMatrix",Pe.normalMatrix),It.setValue(k,"modelMatrix",Pe.matrixWorld),He.isShaderMaterial||He.isRawShaderMaterial){let Nn=He.uniformsGroups;for(let oa=0,fo=Nn.length;oa<fo;oa++){let us=Nn[oa];ft.update(us,bi),ft.bind(us,bi)}}return bi})(x,I,Y,se,Z);L.setMaterial(se,ne);let ye=Y.index,Se=1;if(se.wireframe===!0){if(ye=Ee.getWireframeAttribute(Y),ye===void 0)return;Se=2}let _e=Y.drawRange,ke=Y.attributes.position,Ae=_e.start*Se,Ze=(_e.start+_e.count)*Se;X!==null&&(Ae=Math.max(Ae,X.start*Se),Ze=Math.min(Ze,(X.start+X.count)*Se)),ye!==null?(Ae=Math.max(Ae,0),Ze=Math.min(Ze,ye.count)):ke!=null&&(Ae=Math.max(Ae,0),Ze=Math.min(Ze,ke.count));let gt=Ze-Ae;if(gt<0||gt===1/0)return;let lt;Zt.setup(Z,se,ge,Y,ye);let je=Be;if(ye!==null&&(lt=me.get(ye),je=tt,je.setIndex(lt)),Z.isMesh)se.wireframe===!0?(L.setLineWidth(se.wireframeLinewidth*S()),je.setMode(k.LINES)):je.setMode(k.TRIANGLES);else if(Z.isLine){let We=se.linewidth;We===void 0&&(We=1),L.setLineWidth(We*S()),Z.isLineSegments?je.setMode(k.LINES):Z.isLineLoop?je.setMode(k.LINE_LOOP):je.setMode(k.LINE_STRIP)}else Z.isPoints?je.setMode(k.POINTS):Z.isSprite&&je.setMode(k.TRIANGLES);if(Z.isBatchedMesh)if(Z._multiDrawInstances!==null)Ls("THREE.WebGLRenderer: renderMultiDrawInstances has been deprecated and will be removed in r184. Append to renderMultiDraw arguments and use indirection."),je.renderMultiDrawInstances(Z._multiDrawStarts,Z._multiDrawCounts,Z._multiDrawCount,Z._multiDrawInstances);else if(C.get("WEBGL_multi_draw"))je.renderMultiDraw(Z._multiDrawStarts,Z._multiDrawCounts,Z._multiDrawCount);else{let We=Z._multiDrawStarts,yt=Z._multiDrawCounts,$t=Z._multiDrawCount,He=ye?me.get(ye).bytesPerElement:1,Pe=V.get(se).currentProgram.getUniforms();for(let jt=0;jt<$t;jt++)Pe.setValue(k,"_gl_DrawID",jt),je.render(We[jt]/He,yt[jt])}else if(Z.isInstancedMesh)je.renderInstances(Ae,gt,Z.count);else if(Y.isInstancedBufferGeometry){let We=Y._maxInstanceCount!==void 0?Y._maxInstanceCount:1/0,yt=Math.min(Y.instanceCount,We);je.renderInstances(Ae,gt,yt)}else je.render(Ae,gt)},this.compile=function(x,I,Y=null){Y===null&&(Y=x),v=rt.get(Y),v.init(I),y.push(v),Y.traverseVisible(function(Z){Z.isLight&&Z.layers.test(I.layers)&&(v.pushLight(Z),Z.castShadow&&v.pushShadow(Z))}),x!==Y&&x.traverseVisible(function(Z){Z.isLight&&Z.layers.test(I.layers)&&(v.pushLight(Z),Z.castShadow&&v.pushShadow(Z))}),v.setupLights();let se=new Set;return x.traverse(function(Z){if(!(Z.isMesh||Z.isPoints||Z.isLine||Z.isSprite))return;let X=Z.material;if(X)if(Array.isArray(X))for(let ne=0;ne<X.length;ne++){let ge=X[ne];Gn(ge,Y,Z),se.add(ge)}else Gn(X,Y,Z),se.add(X)}),v=y.pop(),se},this.compileAsync=function(x,I,Y=null){let se=this.compile(x,I,Y);return new Promise(Z=>{function X(){se.forEach(function(ne){V.get(ne).currentProgram.isReady()&&se.delete(ne)}),se.size!==0?setTimeout(X,10):Z(x)}C.get("KHR_parallel_shader_compile")!==null?X():setTimeout(X,10)})};let En=null;function Vn(){wn.stop()}function pr(){wn.start()}let wn=new Wf;function fr(x,I,Y,se){if(x.visible===!1)return;if(x.layers.test(I.layers)){if(x.isGroup)Y=x.renderOrder;else if(x.isLOD)x.autoUpdate===!0&&x.update(I);else if(x.isLight)v.pushLight(x),x.castShadow&&v.pushShadow(x);else if(x.isSprite){if(!x.frustumCulled||oe.intersectsSprite(x)){se&&T.setFromMatrixPosition(x.matrixWorld).applyMatrix4($e);let X=Ue.update(x),ne=x.material;ne.visible&&m.push(x,X,ne,Y,T.z,null)}}else if((x.isMesh||x.isLine||x.isPoints)&&(!x.frustumCulled||oe.intersectsObject(x))){let X=Ue.update(x),ne=x.material;if(se&&(x.boundingSphere!==void 0?(x.boundingSphere===null&&x.computeBoundingSphere(),T.copy(x.boundingSphere.center)):(X.boundingSphere===null&&X.computeBoundingSphere(),T.copy(X.boundingSphere.center)),T.applyMatrix4(x.matrixWorld).applyMatrix4($e)),Array.isArray(ne)){let ge=X.groups;for(let ye=0,Se=ge.length;ye<Se;ye++){let _e=ge[ye],ke=ne[_e.materialIndex];ke&&ke.visible&&m.push(x,X,ke,Y,T.z,_e)}}else ne.visible&&m.push(x,X,ne,Y,T.z,null)}}let Z=x.children;for(let X=0,ne=Z.length;X<ne;X++)fr(Z[X],I,Y,se)}function mr(x,I,Y,se){let Z=x.opaque,X=x.transmissive,ne=x.transparent;v.setupLightsView(Y),ie===!0&&be.setGlobalState(M.clippingPlanes,Y),se&&L.viewport(B.copy(se)),Z.length>0&&Mi(Z,I,Y),X.length>0&&Mi(X,I,Y),ne.length>0&&Mi(ne,I,Y),L.buffers.depth.setTest(!0),L.buffers.depth.setMask(!0),L.buffers.color.setMask(!0),L.setPolygonOffset(!1)}function Wi(x,I,Y,se){if((Y.isScene===!0?Y.overrideMaterial:null)!==null)return;v.state.transmissionRenderTarget[se.id]===void 0&&(v.state.transmissionRenderTarget[se.id]=new kn(1,1,{generateMipmaps:!0,type:C.has("EXT_color_buffer_half_float")||C.has("EXT_color_buffer_float")?Ys:Bi,minFilter:Fi,samples:4,stencilBuffer:s,resolveDepthBuffer:!1,resolveStencilBuffer:!1,colorSpace:dt.workingColorSpace}));let Z=v.state.transmissionRenderTarget[se.id],X=se.viewport||B;Z.setSize(X.z*M.transmissionResolutionScale,X.w*M.transmissionResolutionScale);let ne=M.getRenderTarget(),ge=M.getActiveCubeFace(),ye=M.getActiveMipmapLevel();M.setRenderTarget(Z),M.getClearColor(j),Q=M.getClearAlpha(),Q<1&&M.setClearColor(16777215,.5),M.clear(),F&&Xe.render(Y);let Se=M.toneMapping;M.toneMapping=ur;let _e=se.viewport;if(se.viewport!==void 0&&(se.viewport=void 0),v.setupLightsView(se),ie===!0&&be.setGlobalState(M.clippingPlanes,se),Mi(x,Y,se),K.updateMultisampleRenderTarget(Z),K.updateRenderTargetMipmap(Z),C.has("WEBGL_multisampled_render_to_texture")===!1){let ke=!1;for(let Ae=0,Ze=I.length;Ae<Ze;Ae++){let gt=I[Ae],lt=gt.object,je=gt.geometry,We=gt.material,yt=gt.group;if(We.side===Ot&&lt.layers.test(se.layers)){let $t=We.side;We.side=en,We.needsUpdate=!0,os(lt,Y,se,je,We,yt),We.side=$t,We.needsUpdate=!0,ke=!0}}ke===!0&&(K.updateMultisampleRenderTarget(Z),K.updateRenderTargetMipmap(Z))}M.setRenderTarget(ne,ge,ye),M.setClearColor(j,Q),_e!==void 0&&(se.viewport=_e),M.toneMapping=Se}function Mi(x,I,Y){let se=I.isScene===!0?I.overrideMaterial:null;for(let Z=0,X=x.length;Z<X;Z++){let ne=x[Z],ge=ne.object,ye=ne.geometry,Se=ne.group,_e=ne.material;_e.allowOverride===!0&&se!==null&&(_e=se),ge.layers.test(Y.layers)&&os(ge,I,Y,ye,_e,Se)}}function os(x,I,Y,se,Z,X){x.onBeforeRender(M,I,Y,se,Z,X),x.modelViewMatrix.multiplyMatrices(Y.matrixWorldInverse,x.matrixWorld),x.normalMatrix.getNormalMatrix(x.modelViewMatrix),Z.onBeforeRender(M,I,Y,se,x,X),Z.transparent===!0&&Z.side===Ot&&Z.forceSinglePass===!1?(Z.side=en,Z.needsUpdate=!0,M.renderBufferDirect(Y,I,se,Z,x,X),Z.side=Qn,Z.needsUpdate=!0,M.renderBufferDirect(Y,I,se,Z,x,X),Z.side=Ot):M.renderBufferDirect(Y,I,se,Z,x,X),x.onAfterRender(M,I,Y,se,Z,X)}function Wn(x,I,Y){I.isScene!==!0&&(I=W);let se=V.get(x),Z=v.state.lights,X=v.state.shadowsArray,ne=Z.state.version,ge=Fe.getParameters(x,Z.state,X,I,Y),ye=Fe.getProgramCacheKey(ge),Se=se.programs;se.environment=x.isMeshStandardMaterial?I.environment:null,se.fog=I.fog,se.envMap=(x.isMeshStandardMaterial?Me:de).get(x.envMap||se.environment),se.envMapRotation=se.environment!==null&&x.envMap===null?I.environmentRotation:x.envMapRotation,Se===void 0&&(x.addEventListener("dispose",Tn),Se=new Map,se.programs=Se);let _e=Se.get(ye);if(_e!==void 0){if(se.currentProgram===_e&&se.lightsStateVersion===ne)return Xi(x,ge),_e}else ge.uniforms=Fe.getUniforms(x),x.onBeforeCompile(ge,M),_e=Fe.acquireProgram(ge,ye),Se.set(ye,_e),se.uniforms=ge.uniforms;let ke=se.uniforms;return(x.isShaderMaterial||x.isRawShaderMaterial)&&x.clipping!==!0||(ke.clippingPlanes=be.uniform),Xi(x,ge),se.needsLights=(function(Ae){return Ae.isMeshLambertMaterial||Ae.isMeshToonMaterial||Ae.isMeshPhongMaterial||Ae.isMeshStandardMaterial||Ae.isShadowMaterial||Ae.isShaderMaterial&&Ae.lights===!0})(x),se.lightsStateVersion=ne,se.needsLights&&(ke.ambientLightColor.value=Z.state.ambient,ke.lightProbe.value=Z.state.probe,ke.directionalLights.value=Z.state.directional,ke.directionalLightShadows.value=Z.state.directionalShadow,ke.spotLights.value=Z.state.spot,ke.spotLightShadows.value=Z.state.spotShadow,ke.rectAreaLights.value=Z.state.rectArea,ke.ltc_1.value=Z.state.rectAreaLTC1,ke.ltc_2.value=Z.state.rectAreaLTC2,ke.pointLights.value=Z.state.point,ke.pointLightShadows.value=Z.state.pointShadow,ke.hemisphereLights.value=Z.state.hemi,ke.directionalShadowMap.value=Z.state.directionalShadowMap,ke.directionalShadowMatrix.value=Z.state.directionalShadowMatrix,ke.spotShadowMap.value=Z.state.spotShadowMap,ke.spotLightMatrix.value=Z.state.spotLightMatrix,ke.spotLightMap.value=Z.state.spotLightMap,ke.pointShadowMap.value=Z.state.pointShadowMap,ke.pointShadowMatrix.value=Z.state.pointShadowMatrix),se.currentProgram=_e,se.uniformsList=null,_e}function Dn(x){if(x.uniformsList===null){let I=x.currentProgram.getUniforms();x.uniformsList=Js.seqWithValue(I.seq,x.uniforms)}return x.uniformsList}function Xi(x,I){let Y=V.get(x);Y.outputColorSpace=I.outputColorSpace,Y.batching=I.batching,Y.batchingColor=I.batchingColor,Y.instancing=I.instancing,Y.instancingColor=I.instancingColor,Y.instancingMorph=I.instancingMorph,Y.skinning=I.skinning,Y.morphTargets=I.morphTargets,Y.morphNormals=I.morphNormals,Y.morphColors=I.morphColors,Y.morphTargetsCount=I.morphTargetsCount,Y.numClippingPlanes=I.numClippingPlanes,Y.numIntersection=I.numClipIntersection,Y.vertexAlphas=I.vertexAlphas,Y.vertexTangents=I.vertexTangents,Y.toneMapping=I.toneMapping}wn.setAnimationLoop(function(x){En&&En(x)}),typeof self!="undefined"&&wn.setContext(self),this.setAnimationLoop=function(x){En=x,Ke.setAnimationLoop(x),x===null?wn.stop():wn.start()},Ke.addEventListener("sessionstart",Vn),Ke.addEventListener("sessionend",pr),this.render=function(x,I){if(I!==void 0&&I.isCamera!==!0)return void console.error("THREE.WebGLRenderer.render: camera is not an instance of THREE.Camera.");if(E===!0)return;if(x.matrixWorldAutoUpdate===!0&&x.updateMatrixWorld(),I.parent===null&&I.matrixWorldAutoUpdate===!0&&I.updateMatrixWorld(),Ke.enabled===!0&&Ke.isPresenting===!0&&(Ke.cameraAutoUpdate===!0&&Ke.updateCamera(I),I=Ke.getCamera()),x.isScene===!0&&x.onBeforeRender(M,x,I,H),v=rt.get(x,y.length),v.init(I),y.push(v),$e.multiplyMatrices(I.projectionMatrix,I.matrixWorldInverse),oe.setFromProjectionMatrix($e,rr,I.reversedDepth),Ge=this.localClippingEnabled,ie=be.init(this.clippingPlanes,Ge),m=ct.get(x,_.length),m.init(),_.push(m),Ke.enabled===!0&&Ke.isPresenting===!0){let X=M.xr.getDepthSensingMesh();X!==null&&fr(X,I,-1/0,M.sortObjects)}fr(x,I,0,M.sortObjects),m.finish(),M.sortObjects===!0&&m.sort(xe,Ie),F=Ke.enabled===!1||Ke.isPresenting===!1||Ke.hasDepthSensing()===!1,F&&Xe.addToRenderList(m,x),this.info.render.frame++,ie===!0&&be.beginShadows();let Y=v.state.shadowsArray;Ve.render(Y,x,I),ie===!0&&be.endShadows(),this.info.autoReset===!0&&this.info.reset();let se=m.opaque,Z=m.transmissive;if(v.setupLights(),I.isArrayCamera){let X=I.cameras;if(Z.length>0)for(let ne=0,ge=X.length;ne<ge;ne++)Wi(se,Z,x,X[ne]);F&&Xe.render(x);for(let ne=0,ge=X.length;ne<ge;ne++){let ye=X[ne];mr(m,x,ye,ye.viewport)}}else Z.length>0&&Wi(se,Z,x,I),F&&Xe.render(x),mr(m,x,I);H!==null&&O===0&&(K.updateMultisampleRenderTarget(H),K.updateRenderTargetMipmap(H)),x.isScene===!0&&x.onAfterRender(M,x,I),Zt.resetDefaultState(),N=-1,$=null,y.pop(),y.length>0?(v=y[y.length-1],ie===!0&&be.setGlobalState(M.clippingPlanes,v.state.camera)):v=null,_.pop(),m=_.length>0?_[_.length-1]:null},this.getActiveCubeFace=function(){return R},this.getActiveMipmapLevel=function(){return O},this.getRenderTarget=function(){return H},this.setRenderTargetTextures=function(x,I,Y){let se=V.get(x);se.__autoAllocateDepthBuffer=x.resolveDepthBuffer===!1,se.__autoAllocateDepthBuffer===!1&&(se.__useRenderToTexture=!1),V.get(x.texture).__webglTexture=I,V.get(x.depthTexture).__webglTexture=se.__autoAllocateDepthBuffer?void 0:Y,se.__hasExternalTextures=!0},this.setRenderTargetFramebuffer=function(x,I){let Y=V.get(x);Y.__webglFramebuffer=I,Y.__useDefaultFramebuffer=I===void 0};let P=k.createFramebuffer();this.setRenderTarget=function(x,I=0,Y=0){H=x,R=I,O=Y;let se=!0,Z=null,X=!1,ne=!1;if(x){let ge=V.get(x);if(ge.__useDefaultFramebuffer!==void 0)L.bindFramebuffer(k.FRAMEBUFFER,null),se=!1;else if(ge.__webglFramebuffer===void 0)K.setupRenderTarget(x);else if(ge.__hasExternalTextures)K.rebindTextures(x,V.get(x.texture).__webglTexture,V.get(x.depthTexture).__webglTexture);else if(x.depthBuffer){let _e=x.depthTexture;if(ge.__boundDepthTexture!==_e){if(_e!==null&&V.has(_e)&&(x.width!==_e.image.width||x.height!==_e.image.height))throw new Error("WebGLRenderTarget: Attached DepthTexture is initialized to the incorrect size.");K.setupDepthRenderbuffer(x)}}let ye=x.texture;(ye.isData3DTexture||ye.isDataArrayTexture||ye.isCompressedArrayTexture)&&(ne=!0);let Se=V.get(x).__webglFramebuffer;x.isWebGLCubeRenderTarget?(Z=Array.isArray(Se[I])?Se[I][Y]:Se[I],X=!0):Z=x.samples>0&&K.useMultisampledRTT(x)===!1?V.get(x).__webglMultisampledFramebuffer:Array.isArray(Se)?Se[Y]:Se,B.copy(x.viewport),U.copy(x.scissor),te=x.scissorTest}else B.copy(Re).multiplyScalar(re).floor(),U.copy(De).multiplyScalar(re).floor(),te=he;if(Y!==0&&(Z=P),L.bindFramebuffer(k.FRAMEBUFFER,Z)&&se&&L.drawBuffers(x,Z),L.viewport(B),L.scissor(U),L.setScissorTest(te),X){let ge=V.get(x.texture);k.framebufferTexture2D(k.FRAMEBUFFER,k.COLOR_ATTACHMENT0,k.TEXTURE_CUBE_MAP_POSITIVE_X+I,ge.__webglTexture,Y)}else if(ne){let ge=I;for(let ye=0;ye<x.textures.length;ye++){let Se=V.get(x.textures[ye]);k.framebufferTextureLayer(k.FRAMEBUFFER,k.COLOR_ATTACHMENT0+ye,Se.__webglTexture,Y,ge)}}else if(x!==null&&Y!==0){let ge=V.get(x.texture);k.framebufferTexture2D(k.FRAMEBUFFER,k.COLOR_ATTACHMENT0,k.TEXTURE_2D,ge.__webglTexture,Y)}N=-1},this.readRenderTargetPixels=function(x,I,Y,se,Z,X,ne,ge=0){if(!x||!x.isWebGLRenderTarget)return void console.error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");let ye=V.get(x).__webglFramebuffer;if(x.isWebGLCubeRenderTarget&&ne!==void 0&&(ye=ye[ne]),ye){L.bindFramebuffer(k.FRAMEBUFFER,ye);try{let Se=x.textures[ge],_e=Se.format,ke=Se.type;if(!z.textureFormatReadable(_e))return void console.error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not in RGBA or implementation defined format.");if(!z.textureTypeReadable(ke))return void console.error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not in UnsignedByteType or implementation defined type.");I>=0&&I<=x.width-se&&Y>=0&&Y<=x.height-Z&&(x.textures.length>1&&k.readBuffer(k.COLOR_ATTACHMENT0+ge),k.readPixels(I,Y,se,Z,Je.convert(_e),Je.convert(ke),X))}finally{let Se=H!==null?V.get(H).__webglFramebuffer:null;L.bindFramebuffer(k.FRAMEBUFFER,Se)}}},this.readRenderTargetPixelsAsync=async function(x,I,Y,se,Z,X,ne,ge=0){if(!x||!x.isWebGLRenderTarget)throw new Error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");let ye=V.get(x).__webglFramebuffer;if(x.isWebGLCubeRenderTarget&&ne!==void 0&&(ye=ye[ne]),ye){if(I>=0&&I<=x.width-se&&Y>=0&&Y<=x.height-Z){L.bindFramebuffer(k.FRAMEBUFFER,ye);let Se=x.textures[ge],_e=Se.format,ke=Se.type;if(!z.textureFormatReadable(_e))throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in RGBA or implementation defined format.");if(!z.textureTypeReadable(ke))throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in UnsignedByteType or implementation defined type.");let Ae=k.createBuffer();k.bindBuffer(k.PIXEL_PACK_BUFFER,Ae),k.bufferData(k.PIXEL_PACK_BUFFER,X.byteLength,k.STREAM_READ),x.textures.length>1&&k.readBuffer(k.COLOR_ATTACHMENT0+ge),k.readPixels(I,Y,se,Z,Je.convert(_e),Je.convert(ke),0);let Ze=H!==null?V.get(H).__webglFramebuffer:null;L.bindFramebuffer(k.FRAMEBUFFER,Ze);let gt=k.fenceSync(k.SYNC_GPU_COMMANDS_COMPLETE,0);return k.flush(),await pf(k,gt,4),k.bindBuffer(k.PIXEL_PACK_BUFFER,Ae),k.getBufferSubData(k.PIXEL_PACK_BUFFER,0,X),k.deleteBuffer(Ae),k.deleteSync(gt),X}throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: requested read bounds are out of range.")}},this.copyFramebufferToTexture=function(x,I=null,Y=0){let se=Math.pow(2,-Y),Z=Math.floor(x.image.width*se),X=Math.floor(x.image.height*se),ne=I!==null?I.x:0,ge=I!==null?I.y:0;K.setTexture2D(x,0),k.copyTexSubImage2D(k.TEXTURE_2D,Y,0,0,ne,ge,Z,X),L.unbindTexture()};let q=k.createFramebuffer(),ce=k.createFramebuffer();this.copyTextureToTexture=function(x,I,Y=null,se=null,Z=0,X=null){let ne,ge,ye,Se,_e,ke,Ae,Ze,gt;X===null&&(Z!==0?(Ls("WebGLRenderer: copyTextureToTexture function signature has changed to support src and dst mipmap levels."),X=Z,Z=0):X=0);let lt=x.isCompressedTexture?x.mipmaps[X]:x.image;if(Y!==null)ne=Y.max.x-Y.min.x,ge=Y.max.y-Y.min.y,ye=Y.isBox3?Y.max.z-Y.min.z:1,Se=Y.min.x,_e=Y.min.y,ke=Y.isBox3?Y.min.z:0;else{let Ht=Math.pow(2,-Z);ne=Math.floor(lt.width*Ht),ge=Math.floor(lt.height*Ht),ye=x.isDataArrayTexture?lt.depth:x.isData3DTexture?Math.floor(lt.depth*Ht):1,Se=0,_e=0,ke=0}se!==null?(Ae=se.x,Ze=se.y,gt=se.z):(Ae=0,Ze=0,gt=0);let je=Je.convert(I.format),We=Je.convert(I.type),yt;I.isData3DTexture?(K.setTexture3D(I,0),yt=k.TEXTURE_3D):I.isDataArrayTexture||I.isCompressedArrayTexture?(K.setTexture2DArray(I,0),yt=k.TEXTURE_2D_ARRAY):(K.setTexture2D(I,0),yt=k.TEXTURE_2D),k.pixelStorei(k.UNPACK_FLIP_Y_WEBGL,I.flipY),k.pixelStorei(k.UNPACK_PREMULTIPLY_ALPHA_WEBGL,I.premultiplyAlpha),k.pixelStorei(k.UNPACK_ALIGNMENT,I.unpackAlignment);let $t=k.getParameter(k.UNPACK_ROW_LENGTH),He=k.getParameter(k.UNPACK_IMAGE_HEIGHT),Pe=k.getParameter(k.UNPACK_SKIP_PIXELS),jt=k.getParameter(k.UNPACK_SKIP_ROWS),gr=k.getParameter(k.UNPACK_SKIP_IMAGES);k.pixelStorei(k.UNPACK_ROW_LENGTH,lt.width),k.pixelStorei(k.UNPACK_IMAGE_HEIGHT,lt.height),k.pixelStorei(k.UNPACK_SKIP_PIXELS,Se),k.pixelStorei(k.UNPACK_SKIP_ROWS,_e),k.pixelStorei(k.UNPACK_SKIP_IMAGES,ke);let mn=x.isDataArrayTexture||x.isData3DTexture,Dt=I.isDataArrayTexture||I.isData3DTexture;if(x.isDepthTexture){let Ht=V.get(x),ji=V.get(I),Xn=V.get(Ht.__renderTarget),ls=V.get(ji.__renderTarget);L.bindFramebuffer(k.READ_FRAMEBUFFER,Xn.__webglFramebuffer),L.bindFramebuffer(k.DRAW_FRAMEBUFFER,ls.__webglFramebuffer);for(let hn=0;hn<ye;hn++)mn&&(k.framebufferTextureLayer(k.READ_FRAMEBUFFER,k.COLOR_ATTACHMENT0,V.get(x).__webglTexture,Z,ke+hn),k.framebufferTextureLayer(k.DRAW_FRAMEBUFFER,k.COLOR_ATTACHMENT0,V.get(I).__webglTexture,X,gt+hn)),k.blitFramebuffer(Se,_e,ne,ge,Ae,Ze,ne,ge,k.DEPTH_BUFFER_BIT,k.NEAREST);L.bindFramebuffer(k.READ_FRAMEBUFFER,null),L.bindFramebuffer(k.DRAW_FRAMEBUFFER,null)}else if(Z!==0||x.isRenderTargetTexture||V.has(x)){let Ht=V.get(x),ji=V.get(I);L.bindFramebuffer(k.READ_FRAMEBUFFER,q),L.bindFramebuffer(k.DRAW_FRAMEBUFFER,ce);for(let Xn=0;Xn<ye;Xn++)mn?k.framebufferTextureLayer(k.READ_FRAMEBUFFER,k.COLOR_ATTACHMENT0,Ht.__webglTexture,Z,ke+Xn):k.framebufferTexture2D(k.READ_FRAMEBUFFER,k.COLOR_ATTACHMENT0,k.TEXTURE_2D,Ht.__webglTexture,Z),Dt?k.framebufferTextureLayer(k.DRAW_FRAMEBUFFER,k.COLOR_ATTACHMENT0,ji.__webglTexture,X,gt+Xn):k.framebufferTexture2D(k.DRAW_FRAMEBUFFER,k.COLOR_ATTACHMENT0,k.TEXTURE_2D,ji.__webglTexture,X),Z!==0?k.blitFramebuffer(Se,_e,ne,ge,Ae,Ze,ne,ge,k.COLOR_BUFFER_BIT,k.NEAREST):Dt?k.copyTexSubImage3D(yt,X,Ae,Ze,gt+Xn,Se,_e,ne,ge):k.copyTexSubImage2D(yt,X,Ae,Ze,Se,_e,ne,ge);L.bindFramebuffer(k.READ_FRAMEBUFFER,null),L.bindFramebuffer(k.DRAW_FRAMEBUFFER,null)}else Dt?x.isDataTexture||x.isData3DTexture?k.texSubImage3D(yt,X,Ae,Ze,gt,ne,ge,ye,je,We,lt.data):I.isCompressedArrayTexture?k.compressedTexSubImage3D(yt,X,Ae,Ze,gt,ne,ge,ye,je,lt.data):k.texSubImage3D(yt,X,Ae,Ze,gt,ne,ge,ye,je,We,lt):x.isDataTexture?k.texSubImage2D(k.TEXTURE_2D,X,Ae,Ze,ne,ge,je,We,lt.data):x.isCompressedTexture?k.compressedTexSubImage2D(k.TEXTURE_2D,X,Ae,Ze,lt.width,lt.height,je,lt.data):k.texSubImage2D(k.TEXTURE_2D,X,Ae,Ze,ne,ge,je,We,lt);k.pixelStorei(k.UNPACK_ROW_LENGTH,$t),k.pixelStorei(k.UNPACK_IMAGE_HEIGHT,He),k.pixelStorei(k.UNPACK_SKIP_PIXELS,Pe),k.pixelStorei(k.UNPACK_SKIP_ROWS,jt),k.pixelStorei(k.UNPACK_SKIP_IMAGES,gr),X===0&&I.generateMipmaps&&k.generateMipmap(yt),L.unbindTexture()},this.initRenderTarget=function(x){V.get(x).__webglFramebuffer===void 0&&K.setupRenderTarget(x)},this.initTexture=function(x){x.isCubeTexture?K.setTextureCube(x,0):x.isData3DTexture?K.setTexture3D(x,0):x.isDataArrayTexture||x.isCompressedArrayTexture?K.setTexture2DArray(x,0):K.setTexture2D(x,0),L.unbindTexture()},this.resetState=function(){R=0,O=0,H=null,L.reset(),Zt.reset()},typeof __THREE_DEVTOOLS__!="undefined"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}get coordinateSystem(){return rr}get outputColorSpace(){return this._outputColorSpace}set outputColorSpace(e){this._outputColorSpace=e;let t=this.getContext();t.drawingBufferColorSpace=dt._getDrawingBufferColorSpace(e),t.unpackColorSpace=dt._getUnpackColorSpace()}};function Ct(r){let e=r>>>0;return function(){e|=0,e=e+1831565813|0;let t=Math.imul(e^e>>>15,1|e);return t=t+Math.imul(t^t>>>7,61|t)^t,((t^t>>>14)>>>0)/4294967296}}var Dr=[{key:"golden-hour",label:"Golden Hour",accent:"#fbbf24",accent2:"#fdba74",bg0:"#050816",bg1:"#221a44",beam:"255,214,150",confetti:["#fbbf24","#fdba74","#fff3d6","#ffd700","#a7bedd"]},{key:"nord-sky",label:"Nord Sky",accent:"#38bdf8",accent2:"#7dd3fc",bg0:"#030712",bg1:"#12234a",beam:"150,210,255",confetti:["#38bdf8","#7dd3fc","#e8f7ff","#ffd700","#ffffff"]},{key:"forest-signal",label:"Forest Signal",accent:"#4ade80",accent2:"#86efac",bg0:"#03110b",bg1:"#0a2e20",beam:"150,240,190",confetti:["#4ade80","#86efac","#eafff2","#ffd700","#baf7d0"]},{key:"rose-pulse",label:"Rose Pulse",accent:"#fb7185",accent2:"#fda4af",bg0:"#0d0710",bg1:"#341423",beam:"255,165,185",confetti:["#fb7185","#fda4af","#fff0f2","#ffd700","#ffc2cb"]},{key:"cobalt-stage",label:"Cobalt Stage",accent:"#818cf8",accent2:"#93c5fd",bg0:"#050816",bg1:"#1b2150",beam:"165,175,255",confetti:["#818cf8","#93c5fd","#eef1ff","#ffd700","#c7d2fe"]},{key:"graphite-lime",label:"Graphite Lime",accent:"#a3e635",accent2:"#d9f99d",bg0:"#080a08",bg1:"#1d240f",beam:"205,240,140",confetti:["#a3e635","#d9f99d","#f8ffe8","#ffd700","#e2f8b0"]}];function ta(r){let e=document.documentElement.style;e.setProperty("--accent",r.accent),e.setProperty("--accent-2",r.accent2),e.setProperty("--bg0",r.bg0),e.setProperty("--bg1",r.bg1)}function Kf(r){return r.beam.split(",").map(e=>parseInt(e,10)/255)}function Ru(r){let e=parseInt(r.slice(1),16);return[(e>>16&255)/255,(e>>8&255)/255,(e&255)/255]}function sc(){let r=null,e=!1,t=!1,n=0,i=0,s=()=>(r||(r=new(window.AudioContext||window.webkitAudioContext)),r),a=()=>{try{s().resume()}catch(c){}};function o(c,h,u,d,p=0){let f=s(),g=f.currentTime+p,m=f.createOscillator(),v=f.createGain();m.type=h,m.frequency.value=c,v.gain.setValueAtTime(0,g),v.gain.linearRampToValueAtTime(u,g+.004),v.gain.exponentialRampToValueAtTime(1e-4,g+d),m.connect(v).connect(f.destination),m.start(g),m.stop(g+d+.05)}function l(c,h,u,d=0){let p=s(),f=p.currentTime+d,g=p.createBiquadFilter();g.type="lowpass",g.Q.value=.8,g.frequency.setValueAtTime(c*5,f),g.frequency.exponentialRampToValueAtTime(c*2.1,f+u);let m=p.createGain();m.gain.setValueAtTime(0,f),m.gain.linearRampToValueAtTime(h,f+.012),m.gain.exponentialRampToValueAtTime(h*.45,f+u*.45),m.gain.exponentialRampToValueAtTime(1e-4,f+u),g.connect(m).connect(p.destination);for(let v of[1,1.006]){let _=p.createOscillator();_.type="sawtooth",_.frequency.value=c*v,_.connect(g),_.start(f),_.stop(f+u+.05)}}return{setCoins(c){e=!!c,e&&a()},setFanfare(c){t=!!c,t&&a()},unlock(){(e||t)&&a()},clink(){if(!e)return;let c=performance.now();if(c-n<45)return;n=c;let h=1700+Math.random()*1600;o(h,"sine",.045,.09),o(h*2.756,"sine",.018,.05)},blip(){e&&(o(660,"triangle",.06,.25),o(990,"triangle",.045,.3,.06))},pour(c=1.2){if(!e)return;let h=s(),u=h.currentTime,d=Math.min(3,Math.max(.4,c)),p=Math.ceil(h.sampleRate*d),f=h.createBuffer(1,p,h.sampleRate),g=f.getChannelData(0);for(let y=0;y<p;y++)g[y]=Math.random()*2-1;let m=h.createBufferSource();m.buffer=f;let v=h.createBiquadFilter();v.type="bandpass",v.Q.value=1.1,v.frequency.setValueAtTime(1400,u),v.frequency.exponentialRampToValueAtTime(480,u+d);let _=h.createGain();_.gain.setValueAtTime(0,u),_.gain.linearRampToValueAtTime(.05,u+.08),_.gain.setValueAtTime(.05,u+d*.7),_.gain.exponentialRampToValueAtTime(1e-4,u+d),m.connect(v).connect(_).connect(h.destination),m.start(u),m.stop(u+d+.05)},chime(){e&&[523.25,659.25,783.99,1046.5].forEach((c,h)=>o(c,"triangle",.07,.7,h*.09))},tada(){if(!t)return;let c=performance.now();c-i<1300||(i=c,a(),l(392,.075,.16),l(523.25,.075,.16,.17),l(659.25,.08,.85,.34),l(783.99,.065,.85,.34),l(1046.5,.05,.85,.34),o(2093,"sine",.04,.6,.4))}}}var Zf={key:"abstract",label:"Abstract glow",dome:["#26232e","#55525f","#8a8896","#cfc6b8"],hemi:[9147332,1972272,.65],keyL:[16773600,1.5],rimL:[9417983,.8],beamInt:.14,beamColor:"theme",dustColor:"theme",poolColor:"theme",bg:"theme",glassEnv:1,spillR:r=>r.R+.34,archY:-.02,archPedestal:!0,build(r,e){let t=e.R+.42,n=new Ce(new Rt(t-.1,t,.1,40),new qe({color:1314854,roughness:.95,metalness:0,envMapIntensity:.18}));n.position.y=-.07,r.add(n)}};function ac(r,e){let t=document.createElement("canvas");return t.width=r,t.height=e,[t,t.getContext("2d")]}function oc(r){let e=new ar(r);return e.colorSpace=Nt,e.anisotropy=4,e}function Wt(r,e,t){let[n,i]=ac(r,e);return t(i,r,e),oc(n)}var sn=26,yi=17,iv=new b(0,1,0),Cu=`
  varying vec2 vUv; varying vec3 vN; varying vec3 vV;
  void main() {
    vUv = uv;
    vec4 wp = modelMatrix * vec4(position, 1.0);
    vN = normalize(mat3(modelMatrix) * normal);
    vV = normalize(cameraPosition - wp.xyz);
    gl_Position = projectionMatrix * viewMatrix * wp;
  }`,Iu=`
  varying vec2 vUv; varying vec3 vN; varying vec3 vV;
  uniform float uInt; uniform vec3 uColor;
  void main() {
    float axis = pow(abs(dot(normalize(vN), normalize(vV))), 1.3);
    float grad = pow(vUv.y, 1.7);
    gl_FragColor = vec4(uColor, uInt * grad * axis);
  }`;function zi(r,e,t,n={}){let i=Ct(n.seed||3),s=n.planks||9;r.fillStyle=n.base||"#3f2a18",r.fillRect(0,0,e,t);for(let a=0;a<s;a++){let o=(i()-.5)*(n.light||24);r.fillStyle=o>0?`rgba(255,214,160,${o/255})`:`rgba(0,0,0,${-o/255})`;let l=n.horizontal?0:e/s*a,c=n.horizontal?t/s*a:0;r.fillRect(l,c,n.horizontal?e:e/s+1,n.horizontal?t/s+1:t),r.strokeStyle="rgba(16,8,3,0.3)",r.lineWidth=1;for(let h=0;h<3;h++){let u=i();r.beginPath();for(let d=0;d<=6;d++){let p=d/6,f=n.horizontal?e*p:l+e/s*u+Math.sin(p*6+u*9)*2,g=n.horizontal?c+t/s*u+Math.sin(p*6+u*9)*2:t*p;d?r.lineTo(f,g):r.moveTo(f,g)}r.stroke()}}r.fillStyle="rgba(0,0,0,0.5)";for(let a=1;a<s;a++)n.horizontal?r.fillRect(0,t/s*a-1,e,2):r.fillRect(e/s*a-1,0,2,t)}function Hi(r,e,t,n,i){let s=Wt(2048,512,n);s.wrapS=Fn,s.repeat.x=-1;let a=new Rt(r,r,t-e,48,1,!0,i?Math.PI-i/2:0,i||Math.PI*2),o=new Ce(a,new qe({map:s,roughness:.95,metalness:0,envMapIntensity:.2,side:Ot}));return o.position.y=(e+t)/2,o}function Gi(r,e,t,n={}){let i=new Ce(new vi(r,48),new qe({map:Wt(1024,1024,t),roughness:n.rough!==void 0?n.rough:.9,metalness:0,envMapIntensity:n.env!==void 0?n.env:.25}));return i.rotation.x=-Math.PI/2,i.position.y=e,i}function lc(r,e,t){let n=new Ce(new vi(r,32),new Lt({color:t}));return n.rotation.x=Math.PI/2,n.position.y=e,n}function co(r,e,t){return new Ce(new _i(r,10,8),new Lt({color:new we(e).multiplyScalar(t)}))}function Pu(r,e,t){let n=new Ce(new Mn(r*2,r*2),new Lt({map:Wt(128,128,i=>{let s=i.createRadialGradient(64,64,4,64,64,62);s.addColorStop(0,`rgba(${e},${t})`),s.addColorStop(1,`rgba(${e},0)`),i.fillStyle=s,i.fillRect(0,0,128,128)}),transparent:!0,depthWrite:!1,blending:ei}));return n.rotation.x=-Math.PI/2,n}function Lu(r,e,t,n){let i=new b().subVectors(e,r),s=new Ce(new Rt(t,t,i.length(),8),n);return s.position.copy(r).add(e).multiplyScalar(.5),s.quaternion.setFromUnitVectors(iv,i.normalize()),s}function $f(r,e){let t=Math.max(1.35,e.R+.3),n=3.55,i=new Ce(new Rt(t,t*.94,.16,36),new qe({map:Wt(256,256,(o,l,c)=>zi(o,l,c,{base:"#38200e",planks:6,seed:11})),roughness:.7,envMapIntensity:.3}));i.position.y=-.1,r.add(i);let s=new qe({color:3021840,roughness:.8});for(let o=0;o<4;o++){let l=o/4*Math.PI*2+Math.PI/4;r.add(Lu(new b(Math.cos(l)*t*.55,-.14,Math.sin(l)*t*.55),new b(Math.cos(l)*t*.92,-.1-n,Math.sin(l)*t*.92),.07,s))}let a=new Ce(new or(t*.8,.028,8,32),new qe({color:10517045,metalness:.8,roughness:.4}));return a.rotation.x=Math.PI/2,a.position.y=-.1-n*.62,r.add(a),-.1-n}function ho(r,e,t,n,i={}){let s=new Gt,a=new Ce(new Rt(.09,.55,.5,20,1,!0),new qe({color:i.shade||2046508,roughness:.5,metalness:.3,side:Ot})),o=co(.14,16761722,i.glow!==void 0?i.glow:2.6);o.position.y=-.16;let l=(i.toCeil!==void 0?i.toCeil:yi)-t-.25,c=new Ce(new Rt(.018,.018,l,6),new qe({color:854536,roughness:.9}));c.position.y=l/2+.25,s.add(a,o,c),s.position.set(e,t,n),r.add(s)}function cc(r,e,t,n,i,s){let a=new Zn(new _i(.085,8,6),new Lt({color:new we(16765066).multiplyScalar(s||2.4)}),i),o=new Ne,l=new b;for(let c=0;c<i;c++){let h=(c+.5)/i;l.lerpVectors(e,t,h),l.y-=Math.sin(h*Math.PI)*n,o.setPosition(l),a.setMatrixAt(c,o)}r.add(a)}function dr(r,e,t,n,i){let s=new qe({color:1839110,roughness:.9}),a=2.6,o=i||1.5,l=new Ce(new Rt(o,o*.96,.12,20),s);l.position.set(e,n+a,t);let c=new Ce(new Rt(.1,.16,a,8),s);c.position.set(e,n+a/2,t),r.add(l,c);let h=co(.09,16757854,2.2);h.position.set(e,n+a+.2,t),r.add(h);let u=Pu(1,"255,180,94",.5);u.position.set(e,n+a+.08,t),r.add(u)}function Du(r,e,t,n,i){let s=new b(0,i.topY*.5,0),a=s.clone().sub(e),o=a.length(),l=new Ce(new Rt(.24,1.6,o,24,1,!0),new zt({transparent:!0,depthWrite:!1,blending:ei,side:Ot,uniforms:{uInt:{value:n},uColor:{value:new b(t[0],t[1],t[2])}},vertexShader:Cu,fragmentShader:Iu}));l.quaternion.setFromUnitVectors(new b(0,-1,0),a.clone().normalize()),l.position.copy(e).add(s).multiplyScalar(.5),l.frustumCulled=!1,r.add(l);let c=co(.22,new we(t[0],t[1],t[2]).getHex(),2.4);c.position.copy(e),r.add(c)}function rv(r,e,t){let n=Ct(31),i=r.createLinearGradient(0,0,0,t);i.addColorStop(0,"#040a07"),i.addColorStop(.55,"#0d2018"),i.addColorStop(1,"#1a3d30"),r.fillStyle=i,r.fillRect(0,0,e,t);let s=t*.71;for(let p=0;p<7;p++){let f=e*(.02+p*.145+n()*.03),g=r.createRadialGradient(f,s-68,6,f,s-68,120);g.addColorStop(0,"rgba(255,190,105,0.55)"),g.addColorStop(1,"rgba(255,190,105,0)"),r.fillStyle=g,r.fillRect(f-120,s-188,240,240),r.fillStyle="#ffdba0",r.fillRect(f-3,s-74,6,12)}for(let p=0;p<6;p++){let f=e*(.09+p*.15)+n()*40,g=54+n()*46,m=60+n()*36,v=s-118-n()*46;r.fillStyle="#8a6a2c",r.fillRect(f-4,v-4,g+8,m+8),r.fillStyle=`rgb(${30+n()*30|0},${26+n()*20|0},${20+n()*16|0})`,r.fillRect(f,v,g,m)}let a=e*.5,o=e*.17,l=s-175,c=r.createRadialGradient(a,s-70,20,a,s-70,o);c.addColorStop(0,"rgba(255,176,84,0.6)"),c.addColorStop(1,"rgba(255,176,84,0)"),r.fillStyle=c,r.fillRect(a-o,s-70-o,o*2,o*2),r.fillStyle="#241408",r.fillRect(a-o*.72,l,o*1.44,s-l);for(let p of[s-18,s-95]){r.fillStyle="#3a2410",r.fillRect(a-o*.66,p,o*1.32,8);let f=a-o*.6;for(;f<a+o*.58;){let g=34+n()*24,m=9+n()*6;r.fillStyle=["#1a3a20","#4a2408","#28160a","#183048"][n()*4|0],r.fillRect(f,p-g,m,g),r.fillRect(f+m*.32,p-g-8,m*.36,9),r.fillStyle="rgba(255,210,130,0.85)",r.fillRect(f+1.5,p-g+4,2.5,g*.55),f+=m+5+n()*7}}let h=e*.77,u=s-168;r.strokeStyle="#a8842f",r.lineWidth=6,r.strokeRect(h,u,130,96),r.fillStyle="#101c14",r.fillRect(h+3,u+3,124,90),r.fillStyle="#c9a44a",r.textAlign="center",r.textBaseline="middle",r.font="700 26px Georgia, serif",r.fillText("LIVE",h+65,u+34),r.fillText("TIPS",h+65,u+66),r.fillStyle="#2c1b0d",r.fillRect(0,s,e,t-s);for(let p=0;p<e;p+=13)r.fillStyle=`rgba(255,205,150,${.02+n()*.05})`,r.fillRect(p,s,11,t-s),r.fillStyle="rgba(0,0,0,0.45)",r.fillRect(p+11,s,2,t-s);r.fillStyle="#54351a",r.fillRect(0,s,e,6),r.fillStyle="rgba(0,0,0,0.5)",r.fillRect(0,s+6,e,4);let d=r.createLinearGradient(0,t-40,0,t);d.addColorStop(0,"rgba(0,0,0,0)"),d.addColorStop(1,"rgba(0,0,0,0.5)"),r.fillStyle=d,r.fillRect(0,t-40,e,40)}var Jf={key:"pub",label:"Irish pub",dome:["#170e07","#3c2513","#77491e","#dfa04b"],hemi:[16763274,2757640,.62],keyL:[16768174,1.35],rimL:[16751181,.6],beamInt:.11,beamColor:[1,.73,.38],dustColor:[1,.73,.38],poolColor:"255,196,120",bg:["#241206","#120a04","#070402"],glassEnv:.7,spillR:r=>Math.max(1.35,r.R+.3)-.08,archY:-3.65,build(r,e){let t=$f(r,e);r.add(Gi(sn+.6,t-.01,(n,i,s)=>zi(n,i,s,{base:"#221507",planks:22,horizontal:!0,light:20,seed:21}))),r.add(Hi(sn,t,yi,rv)),r.add(lc(sn,yi,722436)),ho(r,0,e.topY+1.95,0,{glow:3}),ho(r,-3.4,3.1,-4.6,{glow:2.2}),ho(r,3.8,2.9,-5.2,{glow:2.2}),ho(r,-4.6,3.3,3.6,{glow:2.2}),dr(r,-7.5,-10.5,t,1.7),dr(r,6.8,-12,t,1.7),dr(r,12,-4.5,t,1.6),dr(r,-12.5,3.5,t,1.6)}};function sv(r,e,t){r.fillStyle="#5a1020",r.fillRect(0,0,e,t);for(let i=0;i<e;i++){let s=.5+.5*Math.sin(i*.085+Math.sin(i*.011)*2.2);r.fillStyle=`rgb(${34+s*148|0},${4+s*26|0},${12+s*34|0})`,r.fillRect(i,0,1,t)}for(let[i,s,a]of[[.2,.66,.2],[.5,.6,.26],[.82,.68,.2]]){let o=r.createRadialGradient(e*i,t*s,20,e*i,t*s,300);o.addColorStop(0,`rgba(255,178,150,${a})`),o.addColorStop(1,"rgba(255,178,150,0)"),r.fillStyle=o,r.fillRect(e*i-300,t*s-300,600,600)}r.fillStyle="rgba(0,0,0,0.4)",r.fillRect(0,0,e,t*.11),r.fillStyle="#c9a44a",r.fillRect(0,t*.11,e,4);let n=r.createLinearGradient(0,t*.82,0,t);n.addColorStop(0,"rgba(0,0,0,0)"),n.addColorStop(1,"rgba(0,0,0,0.6)"),r.fillStyle=n,r.fillRect(0,t*.82,e,t*.18)}function av(r,e,t){r.fillStyle="#111013",r.fillRect(0,0,e,t),r.fillStyle="#1b191e",r.fillRect(10,10,e-20,t-20),r.strokeStyle="#43464d",r.lineWidth=4,r.strokeRect(5,5,e-10,t-10),r.strokeStyle="rgba(0,0,0,0.7)",r.lineWidth=2,r.strokeRect(11,11,e-22,t-22),r.fillStyle="#565a62",r.fillRect(e/2-20,t/2-26,40,52),r.fillStyle="#2d3036",r.fillRect(e/2-10,t/2-15,20,30)}var Qf={key:"concert",label:"Concert stage",dome:["#140a0e","#371420","#6d2331","#e6b160"],hemi:[14192808,2099732,.55],keyL:[16769732,1.45],rimL:[16734860,.9],beamInt:.17,beamColor:"theme",dustColor:"theme",poolColor:"theme",bg:["#1c060d","#0d0308","#040104"],glassEnv:1,spillR:r=>Math.max(2.6,r.R*2+.7)/2-.12,archY:-1.92,build(r,e){let t=Math.max(2.6,e.R*2+.7),n=1.9,i=new Ce(new cn(t,n,t),new qe({map:Wt(256,256,av),roughness:.55,metalness:.25,envMapIntensity:.5}));i.position.y=-.02-n/2,r.add(i);let s=-.02-n;r.add(Gi(sn+.6,s-.01,(c,h,u)=>zi(c,h,u,{base:"#0e0a08",planks:20,horizontal:!0,light:9,seed:43}),{rough:.5,env:.22})),r.add(Hi(sn,s,yi,sv));let a=26,o=new Zn(new _i(.2,8,6),new Lt({color:new we(16760430).multiplyScalar(2.6)}),a),l=new Ne;for(let c=0;c<a;c++){let h=c/a*Math.PI*2;l.setPosition(Math.cos(h)*8.5,5+Math.sin(h*3)*.4,Math.sin(h)*8.5),o.setMatrixAt(c,l)}r.add(o),Du(r,new b(-5.5,7.4,-2.8),[1,.55,.2],.17,e),Du(r,new b(5.5,7.4,-2.4),[.85,.25,.55],.17,e)}};function ov(r){let e=r.createLinearGradient(0,0,0,512);e.addColorStop(0,"#04060d"),e.addColorStop(.55,"#0a1120"),e.addColorStop(1,"#18243c"),r.fillStyle=e,r.fillRect(0,0,512,512);let t=Ct(77);r.fillStyle="#fff";for(let i=0;i<110;i++){let s=t()*512,a=t()*300,o=t();r.globalAlpha=.12+o*.5,r.fillRect(s,a,o>.85?2:1,o>.85?2:1)}r.globalAlpha=1;let n=r.createRadialGradient(392,86,4,392,86,60);n.addColorStop(0,"rgba(234,240,255,0.95)"),n.addColorStop(.16,"rgba(215,226,255,0.85)"),n.addColorStop(.2,"rgba(190,205,240,0.25)"),n.addColorStop(1,"rgba(190,205,240,0)"),r.fillStyle=n,r.fillRect(0,0,512,512)}function lv(r,e,t){let n=Ct(41);r.fillStyle="#221c19",r.fillRect(0,0,e,t);let i=46,s=20;for(let o=0;o*s<t;o++)for(let l=-1;l*i<e;l++){let c=l*i+(o%2?i/2:0),h=n();r.fillStyle=`rgb(${52+h*26|0},${34+h*16|0},${27+h*10|0})`,r.fillRect(c+1,o*s+1,i-2,s-2)}let a=r.createLinearGradient(0,t,0,t-160);a.addColorStop(0,"rgba(0,0,0,0.7)"),a.addColorStop(1,"rgba(0,0,0,0)"),r.fillStyle=a,r.fillRect(0,t-160,e,160),a=r.createLinearGradient(0,0,0,140),a.addColorStop(0,"rgba(0,0,0,0.75)"),a.addColorStop(1,"rgba(0,0,0,0)"),r.fillStyle=a,r.fillRect(0,0,e,140);for(let[o,l,c]of[[.3,.34,1],[.6,.28,.85],[.74,.42,.7]]){let h=e*o,u=t*l,d=46*c,p=60*c,f=r.createRadialGradient(h+d/2,u+p/2,5,h+d/2,u+p/2,120*c);f.addColorStop(0,"rgba(255,190,110,0.4)"),f.addColorStop(1,"rgba(255,190,110,0)"),r.fillStyle=f,r.fillRect(h-120,u-120,d+240,p+240),r.fillStyle="#ffca82",r.fillRect(h,u,d,p),r.fillStyle="rgba(60,30,10,0.8)",r.fillRect(h+d/2-2,u,4,p),r.fillRect(h,u+p/2-2,d,4)}r.textAlign="center",r.textBaseline="middle";for(let[o,l,c]of[[.42,"LIVE",-.05],[.55,"GIG",.07],[.68,"SHOW",-.08]])r.save(),r.translate(e*o,t*.72),r.rotate(c),r.fillStyle="#cfc4ae",r.fillRect(-34,-46,68,92),r.fillStyle="#2a2118",r.font="800 24px Georgia, serif",r.fillText(l,0,-14),r.font="700 13px Georgia, serif",r.fillText("TONIGHT",0,16),r.restore()}function cv(r,e,t){let n=Ct(29);r.fillStyle="#0b0d11",r.fillRect(0,0,e,t);let i=38;for(let a=0;a*i<t+i;a++)for(let o=-1;o*i<e+i;o++){let l=o*i+(a%2?i/2:0)+(n()-.5)*5,c=a*i+(n()-.5)*5,h=n();r.fillStyle=`rgb(${22+h*14|0},${24+h*14|0},${30+h*16|0})`,r.beginPath(),r.roundRect(l+2,c+2,i-4,i-4,10),r.fill(),r.fillStyle=`rgba(180,200,235,${.02+h*.035})`,r.beginPath(),r.roundRect(l+5,c+4,i-10,7,4),r.fill()}let s=r.createRadialGradient(512,512,120,512,512,512);s.addColorStop(0,"rgba(0,0,0,0)"),s.addColorStop(1,"rgba(0,0,0,0.65)"),r.fillStyle=s,r.fillRect(0,0,e,t)}var em={key:"street",label:"Night street",dome:["#0a0d15","#1b2434","#3c4d69","#96abd0"],hemi:[10335464,1119263,.55],keyL:[13490687,1.3],rimL:[16761722,.75],beamInt:.07,beamColor:[.62,.74,1],dustColor:[.62,.74,1],poolColor:"170,195,255",bg:ov,glassEnv:1,spillR:r=>Math.max(2.7,r.R*2+.6)/2-.12,archY:-2.52,build(r,e){let t=Math.max(2.7,e.R*2+.6),n=2.5,i=new Ce(new cn(t,n,t),new qe({map:Wt(256,256,(m,v,_)=>{zi(m,v,_,{base:"#5a4023",planks:5,light:34,seed:17}),m.strokeStyle="rgba(30,18,8,0.8)",m.lineWidth=10,m.strokeRect(8,8,v-16,_-16),m.fillStyle="rgba(20,12,5,0.55)",m.font="700 44px Georgia, serif",m.textAlign="center",m.textBaseline="middle",m.fillText("TIPS",v/2,_/2)}),roughness:.85,envMapIntensity:.25}));i.position.y=-.02-n/2,r.add(i);let s=-.02-n;r.add(Gi(sn+.6,s-.01,cv,{rough:.72,env:.3})),r.add(Hi(sn,s,yi,lv,Math.PI*1.34));let a=new qe({color:1316380,roughness:.6,metalness:.5}),o=-4,l=-3.1,c=9.6,h=new Ce(new Rt(.09,.13,c,10),a);h.position.set(o,s+c/2,l),r.add(h);let u=new b(-o,0,-l).normalize(),d=new b(o,s+c,l).addScaledVector(u,1.7);r.add(Lu(new b(o,s+c,l),d.clone(),.055,a));let p=new Ce(new Rt(.16,.5,.35,12,1,!0),new qe({color:1316380,roughness:.5,metalness:.5,side:Ot}));p.position.copy(d),r.add(p);let f=co(.2,16767394,3);f.position.copy(d).y-=.14,r.add(f);let g=Pu(2.8,"255,205,130",.34);g.position.set(d.x,s+.02,d.z),r.add(g)}};function hv(r,e,t){let n=Ct(83),i=l=>t-(l+.065)/10.065*t,s=e/(Math.PI*2*sn)/(t/10.065);r.fillStyle="#93a294",r.fillRect(0,0,e,t);let a=15;for(let l=0;l<t;l+=a)for(let c=0;c<e;c+=a){let h=(n()-.5)*26;r.fillStyle=h>0?`rgba(255,255,250,${h/255})`:`rgba(30,40,32,${-h/255})`,r.fillRect(c,l,a-1,a-1)}r.fillStyle="rgba(20,26,20,0.35)";for(let l=a-1;l<t;l+=a)r.fillRect(0,l,e,1);for(let l=a-1;l<e;l+=a)r.fillRect(l,0,1,t);let o=r.createLinearGradient(0,0,0,t*.45);o.addColorStop(0,"rgba(8,11,9,0.75)"),o.addColorStop(1,"rgba(8,11,9,0)"),r.fillStyle=o,r.fillRect(0,0,e,t*.45),o=r.createLinearGradient(0,t,0,t-90),o.addColorStop(0,"rgba(28,24,14,0.5)"),o.addColorStop(1,"rgba(28,24,14,0)"),r.fillStyle=o,r.fillRect(0,t-90,e,90);for(let l=0;l<46;l++){let c=n()*e,h=3+n()*12,u=n()*t*.5;r.fillStyle=`rgba(24,30,24,${.03+n()*.06})`,r.fillRect(c,u,h,t-u)}r.fillStyle="#2c3f33",r.fillRect(0,i(1.95),e,i(1.5)-i(1.95)),r.fillStyle="rgba(255,255,255,0.1)",r.fillRect(0,i(1.95),e,2);for(let l of[.1,.42,.78]){r.save(),r.translate(e*l,t),r.scale(s,1);let c=145,h=i(3.2)-t;r.fillStyle="#0a0d0b",r.beginPath(),r.moveTo(-c/2,0),r.lineTo(-c/2,h+c/2),r.arc(0,h+c/2,c/2,Math.PI,0),r.lineTo(c/2,0),r.fill(),r.strokeStyle="rgba(200,215,200,0.22)",r.lineWidth=5,r.stroke(),r.restore()}r.textAlign="center",r.textBaseline="middle";for(let[l,c]of[[.24,"EXIT  \u2192"],[.64,"\u2190  TRAINS"]]){let h=e*l,u=i(2.35);r.fillStyle="#16337a",r.fillRect(h-92,u-22,184,44),r.strokeStyle="#e8edf4",r.lineWidth=2.5,r.strokeRect(h-87,u-17,174,34),r.fillStyle="#f2f5fa",r.font="700 23px Arial, sans-serif",r.fillText(c,h,u+1)}r.save(),r.translate(e*.52,i(2.5)),r.scale(s,1),r.fillStyle="#1d4ea3",r.beginPath(),r.arc(0,0,58,0,7),r.fill(),r.strokeStyle="#eef2f8",r.lineWidth=6,r.beginPath(),r.arc(0,0,50,0,7),r.stroke(),r.fillStyle="#f4f7fb",r.font="800 64px Georgia, serif",r.fillText("M",0,4),r.restore();for(let[l,c,h]of[[.33,"LIVE",-.06],[.71,"GIG",.05],[.88,"SALE",-.04]])r.save(),r.translate(e*l,i(1.25)),r.scale(s,1),r.rotate(h),r.fillStyle="#cfc8b6",r.fillRect(-34,-46,68,92),r.fillStyle="#2a2420",r.font="800 21px Georgia, serif",r.fillText(c,0,-14),r.font="700 12px Georgia, serif",r.fillText("TONIGHT",0,14),r.restore()}function uv(r,e,t){let n=Ct(89);r.fillStyle="#26292c",r.fillRect(0,0,e,t);let i=60;for(let a=0;a<t;a+=i)for(let o=0;o<e;o+=i){let l=(n()-.5)*16;r.fillStyle=l>0?`rgba(210,220,226,${l/255})`:`rgba(4,6,8,${-l/255})`,r.fillRect(o+1,a+1,i-2,i-2)}for(let a=0;a<14;a++)r.fillStyle=`rgba(12,14,12,${.04+n()*.05})`,r.beginPath(),r.ellipse(n()*e,n()*t,24+n()*90,16+n()*60,n()*3,0,7),r.fill();let s=r.createRadialGradient(512,512,60,512,512,520);s.addColorStop(0,"rgba(255,255,255,0.04)"),s.addColorStop(.6,"rgba(255,255,255,0)"),s.addColorStop(1,"rgba(0,0,0,0.55)"),r.fillStyle=s,r.fillRect(0,0,e,t)}function dv(r,e,t){let n=Ct(97);r.fillStyle="#1c201d",r.fillRect(0,0,e,t);for(let i=0;i<30;i++)r.fillStyle=`rgba(0,0,0,${.05+n()*.08})`,r.beginPath(),r.ellipse(n()*e,n()*t,30+n()*80,20+n()*50,n()*3,0,7),r.fill();for(let i of[86,200,314,428]){let s=r.createLinearGradient(0,i-34,0,i+34);s.addColorStop(0,"rgba(210,235,220,0)"),s.addColorStop(.5,"rgba(210,235,220,0.22)"),s.addColorStop(1,"rgba(210,235,220,0)"),r.fillStyle=s,r.fillRect(0,i-34,e,68),r.fillStyle="#dfe8e2",r.fillRect(0,i-6,e,12)}}function pv(r,e,t){let n=Ct(101);r.fillStyle="#8b998c",r.fillRect(0,0,e,t);let i=26;for(let a=0;a<t;a+=i)for(let o=0;o<e;o+=i){let l=(n()-.5)*24;r.fillStyle=l>0?`rgba(255,255,250,${l/255})`:`rgba(30,40,32,${-l/255})`,r.fillRect(o,a,i-1,i-1)}r.fillStyle="rgba(20,26,20,0.35)";for(let a=i-1;a<t;a+=i)r.fillRect(0,a,e,1);for(let a=i-1;a<e;a+=i)r.fillRect(a,0,1,t);r.fillStyle="#23262a",r.fillRect(0,t-40,e,40);let s=r.createLinearGradient(0,0,0,60);s.addColorStop(0,"rgba(10,14,11,0.5)"),s.addColorStop(1,"rgba(10,14,11,0)"),r.fillStyle=s,r.fillRect(0,0,e,60);for(let a=0;a<10;a++){let o=n()*e;r.fillStyle=`rgba(24,30,24,${.04+n()*.05})`,r.fillRect(o,n()*t*.4,4+n()*8,t)}}function fv(r,e,t){let n=Ct(103);r.fillStyle="#6e5330",r.fillRect(0,0,e,t);for(let i=0;i<24;i++)r.fillStyle=`rgba(${n()>.5?"40,26,10":"190,165,120"},${.03+n()*.04})`,r.beginPath(),r.ellipse(n()*e,n()*t,12+n()*40,8+n()*24,n()*3,0,7),r.fill();r.strokeStyle="rgba(46,30,12,0.55)",r.lineWidth=3,r.beginPath(),r.moveTo(0,t*.52),r.lineTo(e,t*.5),r.stroke(),r.fillStyle="rgba(200,188,160,0.3)",r.fillRect(e*.62,0,26,t),r.strokeStyle="rgba(46,30,12,0.65)",r.lineWidth=8,r.strokeRect(2,2,e-4,t-4)}var tm={key:"metro",label:"Metro underpass",dome:["#101211","#242a26","#47524b","#9fb3a7"],hemi:[13625564,1316634,.5],keyL:[15269874,1.05],rimL:[9414911,.55],beamInt:.09,beamColor:[.72,.85,.78],dustColor:[.72,.85,.78],poolColor:"190,215,200",bg:["#202622","#121613","#070908"],glassEnv:1,spillR:r=>Math.max(2.7,r.R*2+.8)*.41-.05,archY:-.065,build(r,e){let i=Math.max(2.7,e.R*2+.8),s=new Ce(new cn(i,.045,i*.82),new qe({map:Wt(256,192,fv),roughness:.94,envMapIntensity:.1}));s.position.y=-.0425,s.rotation.y=.16,r.add(s),r.add(Gi(sn+.6,-.065,uv,{rough:.55,env:.35})),r.add(Hi(sn,-.065,10,hv));let a=new Ce(new vi(sn,40),new Lt({map:Wt(512,512,dv),side:Ot}));a.rotation.x=Math.PI/2,a.position.y=10,r.add(a);let o=new qe({map:Wt(256,512,pv),roughness:.6,envMapIntensity:.3});for(let[l,c]of[[-7,-7.5],[7.5,-8],[-9.5,3.5],[8.5,6]]){let h=new Ce(new cn(1.35,10.065,1.35),o);h.position.set(l,(10+-.065)/2,c),r.add(h)}for(let[l,c,h,u]of[[0,6.9,-4.2,.4],[-5,6.7,-.5,1.25],[4.6,7.1,2.8,-.5]]){let d=new Gt,p=new Ce(new cn(2.6,.09,.24),new qe({color:2764332,roughness:.7})),f=new Ce(new cn(2.4,.055,.1),new Lt({color:new we(15007721).multiplyScalar(2.3)}));f.position.y=-.06,d.add(p,f),d.position.set(l,c,h),d.rotation.y=u,r.add(d)}}};function mv(r,e,t){let n=Ct(53),i=r.createLinearGradient(0,0,0,t);i.addColorStop(0,"#150c06"),i.addColorStop(.55,"#2e1e10"),i.addColorStop(1,"#402c18"),r.fillStyle=i,r.fillRect(0,0,e,t);for(let l=0;l<60;l++)r.fillStyle=`rgba(${n()>.5?"255,220,180":"0,0,0"},${.02+n()*.04})`,r.beginPath(),r.ellipse(n()*e,n()*t,30+n()*90,20+n()*60,n()*3,0,7),r.fill();let s=t*.75;for(let l=0;l<6;l++){let c=e*(.06+l*.16+n()*.03),h=r.createRadialGradient(c,s-60,8,c,s-60,150);h.addColorStop(0,"rgba(255,196,120,0.5)"),h.addColorStop(1,"rgba(255,196,120,0)"),r.fillStyle=h,r.fillRect(c-150,s-210,300,300),r.fillStyle="#ffe2b0",r.fillRect(c-3,s-66,6,12)}let a=e*.5-110,o=s-205;r.fillStyle="#4a3018",r.fillRect(a-10,o-10,240,180),r.fillStyle="#141a14",r.fillRect(a,o,220,160),r.fillStyle="rgba(226,238,226,0.85)",r.font="700 34px Georgia, serif",r.textAlign="center",r.textBaseline="middle",r.fillText("MENU",a+110,o+36),r.strokeStyle="rgba(226,238,226,0.5)",r.lineWidth=3;for(let l=0;l<4;l++)r.beginPath(),r.moveTo(a+26,o+70+l*22),r.lineTo(a+194-n()*40,o+70+l*22),r.stroke();for(let l of[.2,.78]){let c=e*l-130,h=s-130;r.fillStyle="#5a3a1c",r.fillRect(c,h,260,9);for(let u=0;u<4;u++){let d=c+20+u*62,p=.7+n()*.5;r.fillStyle="#7a4a22",r.fillRect(d,h-22*p,26*p,22*p),r.fillStyle="#2e5424",r.beginPath(),r.arc(d+13*p,h-30*p,16*p,0,7),r.fill(),r.beginPath(),r.arc(d+4*p,h-24*p,10*p,0,7),r.fill(),r.beginPath(),r.arc(d+23*p,h-24*p,10*p,0,7),r.fill()}}}var nm={key:"cafe",label:"Cozy caf\xE9",dome:["#1b120a","#40301c","#775833","#e7c184"],hemi:[16767400,2890254,.78],keyL:[16769981,1.3],rimL:[16756832,.5],beamInt:0,beamColor:[1,.8,.5],dustColor:[1,.8,.5],poolColor:"255,200,130",bg:["#211308","#140b04","#080401"],glassEnv:.7,spillR:r=>Math.max(2,r.R+.55)-.12,archY:-3.32,build(r,e){let t=Math.max(2,e.R+.55),n=3.3,i=new Ce(new Rt(t,t*.97,.14,40),new qe({map:Wt(512,512,(c,h,u)=>zi(c,h,u,{base:"#5a3a1c",planks:8,light:26,seed:71})),roughness:.55,envMapIntensity:.45}));i.position.y=-.09,r.add(i);let s=new qe({color:1841689,roughness:.5,metalness:.6}),a=new Ce(new Rt(.14,.14,n-.3,12),s);a.position.y=-.16-(n-.3)/2,r.add(a);let o=-.02-n,l=new Ce(new Rt(1,1.15,.12,24),s);l.position.y=o+.06,r.add(l),r.add(Gi(sn+.6,o-.01,(c,h,u)=>zi(c,h,u,{base:"#2c1c0e",planks:13,horizontal:!0,light:22,seed:77}))),r.add(Hi(sn,o,yi,mv)),r.add(lc(sn,yi,1182213)),cc(r,new b(-6.5,5.2,-3.8),new b(7,4.6,-3),1.6,30),cc(r,new b(-5.5,4.2,-5.6),new b(6.5,5,-5.2),1.4,26),cc(r,new b(-7,4.4,2.8),new b(7.5,5.2,1.6),1.8,32),dr(r,-6.5,-9.5,o,1.5),dr(r,7.2,-10.5,o,1.5),dr(r,11.5,-2.5,o,1.4)}};var hc=[Zf,Jf,Qf,em,tm,nm];var ss=.21/25.75;var uc=[{key:"caviar",kind:"jar",label:"Caviar jar \u2014 95 ml",liters:.095,bodyD:71,bodyH:52,neckD:56,target:20},{key:"tin",kind:"mug",label:"Tin can \u2014 0.3 L",liters:.3,bodyD:78,bodyH:84,fill:.92,target:50},{key:"mug",kind:"mug",label:"Beer mug \u2014 0.5 L",liters:.5,bodyD:82,bodyH:98,fill:.97,target:100,handle:!0},{key:"jar05",kind:"jar",label:"Jar \u2014 0.5 L",liters:.5,bodyD:86,bodyH:130,neckD:66,target:125},{key:"jar1",kind:"jar",label:"Jar \u2014 1 L",liters:1,bodyD:106,bodyH:166,neckD:76,target:250},{key:"jar2",kind:"jar",label:"Jar \u2014 2 L",liters:2,bodyD:122,bodyH:214,neckD:82,target:500},{key:"stage",kind:"stage",label:"Stage jar \u2014 stylized 2 L",target:500},{key:"jar3",kind:"jar",label:"Jar \u2014 3 L",liters:3,bodyD:153,bodyH:242,neckD:84,target:1e3},{key:"jar5",kind:"jar",label:"Pickle jar \u2014 5 L",liters:5,bodyD:170,bodyH:290,neckD:110,target:1500},{key:"bucket",kind:"bucket",label:"Bucket \u2014 10 L",liters:10,bodyD:260,bodyH:230,botD:220,fill:.96,target:3e3},{key:"bowl",kind:"sphere",label:"Fishbowl \u2014 20 L",liters:20,bodyD:340,bodyH:330,neckD:180,fill:.64,target:6e3},{key:"pint",kind:"glass",fillMode:"liquid",label:"Beer glass \u2014 pint",liters:.57,bodyD:88,bodyH:150,botD:60,fill:.86,target:10,model:"pint"},{key:"pint-proc",kind:"glass",fillMode:"liquid",label:"Beer glass \u2014 pint (procedural)",liters:.57,bodyD:88,bodyH:150,botD:60,fill:.86,target:10}],im="stage";function Nu(r){if(r.kind==="stage")return{key:r.key,kind:"jar",stage:!0,liters:2,target:r.target,R:.84*.84,wall:.06*.84,coinH:.032,layerStep:.052,density:.66,wallTop:2.55*.84,shoulderEnd:2.9*.84,neckR:.554*.84,topY:3.28*.84,fillBottom:.16*.84,fillTop:2.88*.84,mouthR:.49*.84,centerY:1.66*.84,camSpan:3.95*.84+.35,rIn(a){if(a<=2.55*.84)return .78*.84;if(a>=2.9*.84)return .505*.84;let o=(a-2.55*.84)/(.35*.84),l=o*o*(3-2*o);return(.78+(.505-.78)*l)*.84}};let e=r.bodyD/2*ss,t=r.bodyH*ss,n=Math.max(.02,Math.min(.04,e*.07)),i={key:r.key,kind:r.kind,liters:r.liters,target:r.target,handle:r.handle,R:e,H:t,wall:n,coinH:.018,layerStep:.018*1.42,density:.86,fillBottom:n+.05};if(r.kind==="jar"){let s=r.neckD/2*ss,a=Math.max(.06,Math.min(t*.18,(e-s)*1.2+.04)),o=Math.max(.05,Math.min(15*ss,t*.2));i.wallTop=t-a-o,i.shoulderEnd=i.wallTop+a,i.neckR=s,i.topY=t,i.fillTop=Math.max(i.wallTop*.9,i.shoulderEnd-a*.35),i.mouthR=s-n*.8,i.rIn=l=>{let c=e-n,h=s-n*.8;if(l<=i.wallTop)return c;if(l>=i.shoulderEnd)return h;let u=(l-i.wallTop)/(i.shoulderEnd-i.wallTop),d=u*u*(3-2*u);return c+(h-c)*d}}else if(r.kind==="mug")i.topY=t,i.fillTop=t*(r.fill||.88),i.mouthR=e-n,i.rIn=()=>e-n;else if(r.kind==="bucket"){let s=r.botD/2*ss;i.rBot=s,i.topY=t,i.fillTop=t*(r.fill||.9),i.mouthR=e-n,i.rIn=a=>s+(e-s)*Math.min(1,Math.max(0,a/t))-n}else if(r.kind==="glass"){let s=r.botD/2*ss;i.rBot=s,i.topY=t,i.fillTop=t*(r.fill||.84),i.mouthR=e-n,i.rIn=a=>s+(e-s)*Math.min(1,Math.max(0,a/t))-n}else{let s=r.neckD/2*ss,a=e*.92;i.cy=a,i.mouthR=s,i.topY=a+Math.sqrt(Math.max(.01,e*e-s*s)),i.fillTop=a+e*(r.fill||.5),i.rIn=o=>Math.sqrt(Math.max(4e-4,e*e-(o-a)*(o-a)))-n}return r.fillMode==="liquid"&&(i.fillMode="liquid",i.model=r.model,i.fillBottom=n+.012,rm(i)),i.centerY=i.topY*.5,i.camSpan=i.topY+1.1,i}function rm(r){let t=new Float64Array(65);for(let n=1;n<=64;n++){let i=r.fillBottom+(r.fillTop-r.fillBottom)*((n-.5)/64),s=r.rIn(i);t[n]=t[n-1]+s*s}r.levelFromPct=n=>{let i=Math.min(100,Math.max(0,n))/100*t[64],s=1;for(;s<64&&t[s]<i;)s++;let a=t[s]-t[s-1]||1,o=(s-1+(i-t[s-1])/a)/64;return r.fillBottom+(r.fillTop-r.fillBottom)*o},r.liquidCone={y0:r.fillBottom,y1:r.fillTop,r0:r.rIn(r.fillBottom),r1:r.rIn(r.fillTop)}}function sm(r,e){if(!e||!e.rs||!e.rs.length)return;let t=e.rs,n=r.topY;r.rIn=i=>{let s=Math.min(.999,Math.max(0,i/n))*t.length,a=Math.min(t.length-1,Math.floor(s)),o=Math.min(t.length-1,a+1),l=s-a;return Math.max(.02,(t[a]+(t[o]-t[a])*l)*n-.004)},r.mouthR=r.rIn(r.fillTop),rm(r)}function Uu(r){let e=[],t=(n,i)=>e.push(new ue(Math.max(.001,n),i));if(r.kind==="jar"){let{R:n,wallTop:i,shoulderEnd:s,neckR:a,topY:o}=r,l=Math.min(.05,(o-s)*.45);t(.001,0),t(n*.8,0),t(n*.95,n*.06),t(n,n*.2),t(n,i),t(n*.96,i+(s-i)*.4),t((n+a)*.5,i+(s-i)*.8),t(a*1.02,s),t(a,s+.01),t(a,o-l),t(a*1.09,o-l*.6),t(a*1.09,o-l*.15),t(a,o),t(a*.88,o)}else if(r.kind==="mug"){let{R:n,topY:i}=r;t(.001,0),t(n*.85,0),t(n,n*.15),t(n,i-.02),t(n*1.04,i-.01),t(n*1.04,i),t(n*.9,i)}else if(r.kind==="bucket"){let{R:n,rBot:i,topY:s}=r;t(.001,0),t(i*.9,0),t(i,.04),t(n,s-.03),t(n*1.06,s-.015),t(n*1.06,s),t(n*.93,s)}else if(r.kind==="glass"){let{R:n,rBot:i,topY:s}=r;t(.001,0),t(i*.94,0),t(i*1.04,.02),t(i,.055),t(n,s-.02),t(n*1.015,s-.008),t(n*1.015,s),t(n*.95,s)}else{let{R:n,cy:i,mouthR:s,topY:a}=r,o=Math.asin(Math.max(-1,(0-i)/n)),l=Math.asin(Math.min(1,(a-i)/n));t(.001,0);for(let c=0;c<=22;c++){let h=o+(l-o)*(c/22);t(Math.cos(h)*n,i+Math.sin(h)*n)}t(s*.9,a)}return e}function Ou(r){return r*(r+1)/2}function Fu(r){let e=1;for(;Ou(e)<r;)e++;let t=[],n=r;for(let i=0;i<e&&n>0;i++){let s=Math.min(n,e-i);t.push(s),n-=s}return t}function am(r,{dx:e,dy:t,y0:n,z:i}){let s=Fu(r),a=[];for(let o=0;o<s.length;o++){let l=s[o],c=-((l-1)*e)/2;for(let h=0;h<l;h++)a.push({x:c+h*e,y:n+o*t,z:i,row:o})}return a}var om=[{key:"lager",body:{top:12876298,deep:5911042,opacity:.96,glow:.34},foam:{color:16183005,h:.09,pore:1,settleT:1.2},bubbles:{n:140,speed:[.16,.34],size:[.008,.02],alpha:.5}},{key:"stout",body:{top:2821382,deep:525058,opacity:.995,glow:.1},foam:{color:15326148,h:.16,pore:2.2,settleT:3},bubbles:{n:26,speed:[.05,.11],size:[.006,.013],alpha:.25}}],lm="lager";function uo(r){return om.find(e=>e.key===r)||om[0]}function gv(r,e){return(t,n,i)=>{let s=Ct(400+Math.round(e*10)),a=new we(r);t.fillStyle=`rgb(${a.r*255|0},${a.g*255|0},${a.b*255|0})`,t.fillRect(0,0,n,i);let o=Math.round(260*e);for(let l=0;l<o;l++){let c=s()*n,h=s()*i,u=(.6+s()*1.6)/Math.sqrt(e);t.fillStyle=s()<.75?`rgba(120,95,60,${.08+s()*.1})`:`rgba(255,255,255,${.1+s()*.12})`,t.beginPath(),t.arc(c,h,u,0,7),t.fill()}}}function cm(r,e,t,{reduced:n=!1,liquidGeo:i=null,foamGeo:s=null}={}){let a=new Gt,o=r.fillBottom,l=r.fillTop,c={uLiquidY:{value:o},uDeep:{value:new we(e.body.deep)},uTop:{value:new we(e.body.top)},uBandY0:{value:o},uBandY1:{value:l},uGlow:{value:e.body.glow}},h=[new ue(.001,Math.max(.015,o-.01))];for(let B=0;B<=24;B++){let U=o+(l-o)*(B/24);h.push(new ue(Math.max(.005,r.rIn(U)-.008),U))}h.push(new ue(.001,l));let u=new qe({color:16777215,transparent:!0,opacity:e.body.opacity,roughness:.55,metalness:0,depthWrite:!1,envMapIntensity:.1*t});u.onBeforeCompile=B=>{Object.assign(B.uniforms,c),B.vertexShader=B.vertexShader.replace("#include <common>",`#include <common>
varying float vWy;`).replace("#include <begin_vertex>",`#include <begin_vertex>
vWy = position.y;`),B.fragmentShader=B.fragmentShader.replace("#include <common>",`#include <common>
varying float vWy;
uniform float uLiquidY;
uniform vec3 uDeep;
uniform vec3 uTop;
uniform float uBandY0;
uniform float uBandY1;
uniform float uGlow;`).replace("#include <color_fragment>",`#include <color_fragment>
if (vWy > uLiquidY) discard;
vec3 liquidTint = mix(uDeep, uTop, smoothstep(uBandY0, uBandY1, vWy));
diffuseColor.rgb *= liquidTint;`).replace("#include <emissivemap_fragment>",`#include <emissivemap_fragment>
totalEmissiveRadiance += liquidTint * uGlow;`)},u.customProgramCacheKey=()=>"liquid-body";let d=new Ce(i||new Jn(h,48),u);d.renderOrder=2,a.add(d);let p=new qe({color:new we(e.body.top).lerp(new we(16777215),.06),transparent:!0,opacity:Math.min(.97,e.body.opacity+.02),roughness:.3,metalness:0,depthWrite:!1,envMapIntensity:.25*t,emissive:new we(e.body.top),emissiveIntensity:.12}),f=new Ce(new vi(1,48),p);f.rotation.x=-Math.PI/2,f.renderOrder=3,a.add(f);let g=Math.max(.06,r.topY*e.foam.h),m,v=null,_=0,y=1;if(s){s.computeBoundingBox(),_=s.boundingBox.max.y,y=Math.max(.02,r.rIn(Math.min(l,_-g))),v={value:_-g};let B=new qe({color:e.foam.color,roughness:.92,metalness:0,envMapIntensity:.25*t});B.onBeforeCompile=U=>{U.uniforms.uFoamCut=v,U.vertexShader=U.vertexShader.replace("#include <common>",`#include <common>
varying vec3 vLp;`).replace("#include <begin_vertex>",`#include <begin_vertex>
vLp = position;`),U.fragmentShader=U.fragmentShader.replace("#include <common>",`#include <common>
varying vec3 vLp;
uniform float uFoamCut;`).replace("#include <color_fragment>",`#include <color_fragment>
if (vLp.y < uFoamCut) discard;
float foamN = fract(sin(dot(floor(vLp.xz * 160.0) + floor(vLp.y * 160.0), vec2(12.9898, 78.233))) * 43758.5453);
diffuseColor.rgb *= 0.93 + 0.11 * foamN;`)},B.customProgramCacheKey=()=>"liquid-foam-cut",m=new Ce(s,B)}else{let B=[],U=(j,Q)=>B.push(new ue(Math.max(.001,j),Q));U(.96,0),U(1.005,g*.3),U(.985,g*.62),U(.82,g*.86),U(.5,g*.975),U(.001,g);let te=Wt(128,128,gv(e.foam.color,e.foam.pore));te.wrapS=te.wrapT=Fn,te.repeat.set(8,3),m=new Ce(new Jn(B,40),new qe({color:e.foam.color,roughness:.92,metalness:0,map:te,bumpMap:te,bumpScale:.9,envMapIntensity:.25*t}))}m.visible=!1,a.add(m);let M=null,E=null;if(!n&&e.bubbles.n>0){let B=e.bubbles.n,U=Ct(700+B),te=new Float32Array(B*3),j=new Float32Array(B),Q=new Float32Array(B),J=new Float32Array(B),fe=new Float32Array(B),[re,xe]=e.bubbles.size;for(let De=0;De<B;De++)j[De]=U(),Q[De]=Math.sqrt(U()),J[De]=U()*Math.PI*2,fe[De]=re+U()*(xe-re);let Ie=new pt;Ie.setAttribute("position",new nt(te,3)),Ie.setAttribute("aSeed",new nt(j,1)),Ie.setAttribute("aRad",new nt(Q,1)),Ie.setAttribute("aTheta",new nt(J,1)),Ie.setAttribute("aSize",new nt(fe,1));let Re=new we(e.foam.color);E=new zt({transparent:!0,depthWrite:!1,blending:ei,uniforms:{uTime:{value:0},uScale:{value:600},uLiquidY:c.uLiquidY,uExcite:{value:0},uCone:{value:new mt(r.liquidCone.y0,r.liquidCone.y1,r.liquidCone.r0,r.liquidCone.r1)},uSpeed:{value:new ue(e.bubbles.speed[0],e.bubbles.speed[1])},uAlpha:{value:e.bubbles.alpha},uColor:{value:new b(Re.r*1.1,Re.g*1.05,Re.b)}},vertexShader:`
        attribute float aSeed; attribute float aRad; attribute float aTheta; attribute float aSize;
        uniform float uTime; uniform float uScale; uniform float uLiquidY; uniform float uExcite;
        uniform vec4 uCone; uniform vec2 uSpeed; uniform float uAlpha;
        varying float vA;
        void main() {
          float span = max(0.03, uLiquidY - uCone.x);
          float rate = mix(uSpeed.x, uSpeed.y, aSeed) * (1.0 + 1.8 * uExcite);
          float y = uCone.x + mod(aSeed * 9.7 * span + uTime * rate, span);
          float k = clamp((y - uCone.x) / max(0.001, uCone.y - uCone.x), 0.0, 1.0);
          float r = aRad * max(0.0, mix(uCone.z, uCone.w, k) - 0.025);
          float th = aTheta + sin(uTime * (0.5 + aSeed * 0.7) + aSeed * 40.0) * 0.14;
          vec3 p = vec3(cos(th) * r, y, sin(th) * r);
          float fadeIn = smoothstep(uCone.x, uCone.x + 0.05, y);
          float pop = 1.0 - smoothstep(uLiquidY - 0.045, uLiquidY - 0.006, y);
          vA = uAlpha * (0.5 + 0.5 * aSeed) * fadeIn * pop * (1.0 + 0.9 * uExcite);
          vec4 mv = modelViewMatrix * vec4(p, 1.0);
          gl_PointSize = aSize * (1.0 + 0.22 * k) * uScale / max(0.1, -mv.z);
          gl_Position = projectionMatrix * mv;
        }`,fragmentShader:`
        varying float vA; uniform vec3 uColor;
        void main() {
          vec2 q = gl_PointCoord * 2.0 - 1.0;
          float r = length(q);
          if (r > 1.0) discard;
          float rim = smoothstep(0.4, 0.92, r) * (1.0 - smoothstep(0.92, 1.0, r));
          float core = (1.0 - r) * 0.22;
          gl_FragColor = vec4(uColor, vA * (rim * 0.85 + core));
        }`}),M=new ai(Ie,E),M.frustumCulled=!1,M.renderOrder=4,a.add(M)}let R=0,O=0,H=o,N=0;function $(){let B=Math.max(.01,r.rIn(H)-.008);f.position.y=H+.004,f.scale.setScalar(B);let U=Math.min(1.25,(.3+N/30)*(1+.45*O));if(v){let te=g*U;m.position.y=H+te-_;let j=(B+.006)/y;m.scale.set(j,1,j),v.value=_-te-.012}else m.position.y=H,m.scale.set(B+.002,U,B+.002);m.visible=N>2}return{group:a,setLevel(B){N=B,H=r.levelFromPct(B),c.uLiquidY.value=H,$()},setExcite(B){R=Math.max(R,B),O=Math.max(O,B),E&&(E.uniforms.uExcite.value=R),$()},update(B,U){E&&(E.uniforms.uTime.value=U,R>0&&(R=Math.max(0,R-B/1.4),E.uniforms.uExcite.value=R)),O>0&&(O=Math.max(0,O-B/e.foam.settleT),$())},get pointMaterials(){return E?[E]:[]}}}function Bu(r,e=!1){let t=r[0].index!==null,n=new Set(Object.keys(r[0].attributes)),i=new Set(Object.keys(r[0].morphAttributes)),s={},a={},o=r[0].morphTargetsRelative,l=new pt,c=0;for(let h=0;h<r.length;++h){let u=r[h],d=0;if(t!==(u.index!==null))return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+h+". All geometries must have compatible attributes; make sure index attribute exists among all geometries, or in none of them."),null;for(let p in u.attributes){if(!n.has(p))return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+h+'. All geometries must have compatible attributes; make sure "'+p+'" attribute exists among all geometries, or in none of them.'),null;s[p]===void 0&&(s[p]=[]),s[p].push(u.attributes[p]),d++}if(d!==n.size)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+h+". Make sure all geometries have the same number of attributes."),null;if(o!==u.morphTargetsRelative)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+h+". .morphTargetsRelative must be consistent throughout all geometries."),null;for(let p in u.morphAttributes){if(!i.has(p))return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+h+".  .morphAttributes must be consistent throughout all geometries."),null;a[p]===void 0&&(a[p]=[]),a[p].push(u.morphAttributes[p])}if(e){let p;if(t)p=u.index.count;else if(u.attributes.position!==void 0)p=u.attributes.position.count;else return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+h+". The geometry must have either an index or a position attribute"),null;l.addGroup(c,p,h),c+=p}}if(t){let h=0,u=[];for(let d=0;d<r.length;++d){let p=r[d].index;for(let f=0;f<p.count;++f)u.push(p.getX(f)+h);h+=r[d].attributes.position.count}l.setIndex(u)}for(let h in s){let u=hm(s[h]);if(!u)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed while trying to merge the "+h+" attribute."),null;l.setAttribute(h,u)}for(let h in a){let u=a[h][0].length;if(u===0)break;l.morphAttributes=l.morphAttributes||{},l.morphAttributes[h]=[];for(let d=0;d<u;++d){let p=[];for(let g=0;g<a[h].length;++g)p.push(a[h][g][d]);let f=hm(p);if(!f)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed while trying to merge the "+h+" morphAttribute."),null;l.morphAttributes[h].push(f)}}return l}function hm(r){let e,t,n,i=-1,s=0;for(let c=0;c<r.length;++c){let h=r[c];if(e===void 0&&(e=h.array.constructor),e!==h.array.constructor)return console.error("THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.array must be of consistent array types across matching attributes."),null;if(t===void 0&&(t=h.itemSize),t!==h.itemSize)return console.error("THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.itemSize must be consistent across matching attributes."),null;if(n===void 0&&(n=h.normalized),n!==h.normalized)return console.error("THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.normalized must be consistent across matching attributes."),null;if(i===-1&&(i=h.gpuType),i!==h.gpuType)return console.error("THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.gpuType must be consistent across matching attributes."),null;s+=h.count*t}let a=new e(s),o=new nt(a,t,n),l=0;for(let c=0;c<r.length;++c){let h=r[c];if(h.isInterleavedBufferAttribute){let u=l/t;for(let d=0,p=h.count;d<p;d++)for(let f=0;f<t;f++){let g=h.getComponent(d,f);o.setComponent(d+u,f,g)}}else a.set(h.array,l);l+=h.count*t}return i!==void 0&&(o.gpuType=i),o}function ku(r,e){if(e===ru)return console.warn("THREE.BufferGeometryUtils.toTrianglesDrawMode(): Geometry already defined as triangles."),r;if(e===Zs||e===ao){let t=r.getIndex();if(t===null){let a=[],o=r.getAttribute("position");if(o!==void 0){for(let l=0;l<o.count;l++)a.push(l);r.setIndex(a),t=r.getIndex()}else return console.error("THREE.BufferGeometryUtils.toTrianglesDrawMode(): Undefined position attribute. Processing not possible."),r}let n=t.count-2,i=[];if(e===Zs)for(let a=1;a<=n;a++)i.push(t.getX(0)),i.push(t.getX(a)),i.push(t.getX(a+1));else for(let a=0;a<n;a++)a%2===0?(i.push(t.getX(a)),i.push(t.getX(a+1)),i.push(t.getX(a+2))):(i.push(t.getX(a+2)),i.push(t.getX(a+1)),i.push(t.getX(a)));i.length/3!==n&&console.error("THREE.BufferGeometryUtils.toTrianglesDrawMode(): Unable to generate correct amount of triangles.");let s=r.clone();return s.setIndex(i),s.clearGroups(),s}else return console.error("THREE.BufferGeometryUtils.toTrianglesDrawMode(): Unknown draw mode:",e),r}var dc=class extends Ni{constructor(e){super(e),this.dracoLoader=null,this.ktx2Loader=null,this.meshoptDecoder=null,this.pluginCallbacks=[],this.register(function(t){return new ju(t)}),this.register(function(t){return new qu(t)}),this.register(function(t){return new nd(t)}),this.register(function(t){return new id(t)}),this.register(function(t){return new rd(t)}),this.register(function(t){return new Ku(t)}),this.register(function(t){return new Zu(t)}),this.register(function(t){return new $u(t)}),this.register(function(t){return new Ju(t)}),this.register(function(t){return new Xu(t)}),this.register(function(t){return new Qu(t)}),this.register(function(t){return new Yu(t)}),this.register(function(t){return new td(t)}),this.register(function(t){return new ed(t)}),this.register(function(t){return new Vu(t)}),this.register(function(t){return new sd(t)}),this.register(function(t){return new ad(t)})}load(e,t,n,i){let s=this,a;if(this.resourcePath!=="")a=this.resourcePath;else if(this.path!==""){let c=hr.extractUrlBase(e);a=hr.resolveURL(c,this.path)}else a=hr.extractUrlBase(e);this.manager.itemStart(e);let o=function(c){i?i(c):console.error(c),s.manager.itemError(e),s.manager.itemEnd(e)},l=new Vs(this.manager);l.setPath(this.path),l.setResponseType("arraybuffer"),l.setRequestHeader(this.requestHeader),l.setWithCredentials(this.withCredentials),l.load(e,function(c){try{s.parse(c,a,function(h){t(h),s.manager.itemEnd(e)},o)}catch(h){o(h)}},n,o)}setDRACOLoader(e){return this.dracoLoader=e,this}setKTX2Loader(e){return this.ktx2Loader=e,this}setMeshoptDecoder(e){return this.meshoptDecoder=e,this}register(e){return this.pluginCallbacks.indexOf(e)===-1&&this.pluginCallbacks.push(e),this}unregister(e){return this.pluginCallbacks.indexOf(e)!==-1&&this.pluginCallbacks.splice(this.pluginCallbacks.indexOf(e),1),this}parse(e,t,n,i){let s,a={},o={},l=new TextDecoder;if(typeof e=="string")s=JSON.parse(e);else if(e instanceof ArrayBuffer)if(l.decode(new Uint8Array(e,0,4))===mm){try{a[ut.KHR_BINARY_GLTF]=new od(e)}catch(u){i&&i(u);return}s=JSON.parse(a[ut.KHR_BINARY_GLTF].content)}else s=JSON.parse(l.decode(e));else s=e;if(s.asset===void 0||s.asset.version[0]<2){i&&i(new Error("THREE.GLTFLoader: Unsupported asset. glTF versions >=2.0 are supported."));return}let c=new fd(s,{path:t||this.resourcePath||"",crossOrigin:this.crossOrigin,requestHeader:this.requestHeader,manager:this.manager,ktx2Loader:this.ktx2Loader,meshoptDecoder:this.meshoptDecoder});c.fileLoader.setRequestHeader(this.requestHeader);for(let h=0;h<this.pluginCallbacks.length;h++){let u=this.pluginCallbacks[h](c);u.name||console.error("THREE.GLTFLoader: Invalid plugin found: missing name"),o[u.name]=u,a[u.name]=!0}if(s.extensionsUsed)for(let h=0;h<s.extensionsUsed.length;++h){let u=s.extensionsUsed[h],d=s.extensionsRequired||[];switch(u){case ut.KHR_MATERIALS_UNLIT:a[u]=new Wu;break;case ut.KHR_DRACO_MESH_COMPRESSION:a[u]=new ld(s,this.dracoLoader);break;case ut.KHR_TEXTURE_TRANSFORM:a[u]=new cd;break;case ut.KHR_MESH_QUANTIZATION:a[u]=new hd;break;default:d.indexOf(u)>=0&&o[u]===void 0&&console.warn('THREE.GLTFLoader: Unknown extension "'+u+'".')}}c.setExtensions(a),c.setPlugins(o),c.parse(n,i)}parseAsync(e,t){let n=this;return new Promise(function(i,s){n.parse(e,t,i,s)})}};function vv(){let r={};return{get:function(e){return r[e]},add:function(e,t){r[e]=t},remove:function(e){delete r[e]},removeAll:function(){r={}}}}var ut={KHR_BINARY_GLTF:"KHR_binary_glTF",KHR_DRACO_MESH_COMPRESSION:"KHR_draco_mesh_compression",KHR_LIGHTS_PUNCTUAL:"KHR_lights_punctual",KHR_MATERIALS_CLEARCOAT:"KHR_materials_clearcoat",KHR_MATERIALS_DISPERSION:"KHR_materials_dispersion",KHR_MATERIALS_IOR:"KHR_materials_ior",KHR_MATERIALS_SHEEN:"KHR_materials_sheen",KHR_MATERIALS_SPECULAR:"KHR_materials_specular",KHR_MATERIALS_TRANSMISSION:"KHR_materials_transmission",KHR_MATERIALS_IRIDESCENCE:"KHR_materials_iridescence",KHR_MATERIALS_ANISOTROPY:"KHR_materials_anisotropy",KHR_MATERIALS_UNLIT:"KHR_materials_unlit",KHR_MATERIALS_VOLUME:"KHR_materials_volume",KHR_TEXTURE_BASISU:"KHR_texture_basisu",KHR_TEXTURE_TRANSFORM:"KHR_texture_transform",KHR_MESH_QUANTIZATION:"KHR_mesh_quantization",KHR_MATERIALS_EMISSIVE_STRENGTH:"KHR_materials_emissive_strength",EXT_MATERIALS_BUMP:"EXT_materials_bump",EXT_TEXTURE_WEBP:"EXT_texture_webp",EXT_TEXTURE_AVIF:"EXT_texture_avif",EXT_MESHOPT_COMPRESSION:"EXT_meshopt_compression",EXT_MESH_GPU_INSTANCING:"EXT_mesh_gpu_instancing"},Vu=class{constructor(e){this.parser=e,this.name=ut.KHR_LIGHTS_PUNCTUAL,this.cache={refs:{},uses:{}}}_markDefs(){let e=this.parser,t=this.parser.json.nodes||[];for(let n=0,i=t.length;n<i;n++){let s=t[n];s.extensions&&s.extensions[this.name]&&s.extensions[this.name].light!==void 0&&e._addNodeRef(this.cache,s.extensions[this.name].light)}}_loadLight(e){let t=this.parser,n="light:"+e,i=t.cache.get(n);if(i)return i;let s=t.json,l=((s.extensions&&s.extensions[this.name]||{}).lights||[])[e],c,h=new we(16777215);l.color!==void 0&&h.setRGB(l.color[0],l.color[1],l.color[2],dn);let u=l.range!==void 0?l.range:0;switch(l.type){case"directional":c=new Lr(h),c.target.position.set(0,0,-1),c.add(c.target);break;case"point":c=new eo(h),c.distance=u;break;case"spot":c=new Qa(h),c.distance=u,l.spot=l.spot||{},l.spot.innerConeAngle=l.spot.innerConeAngle!==void 0?l.spot.innerConeAngle:0,l.spot.outerConeAngle=l.spot.outerConeAngle!==void 0?l.spot.outerConeAngle:Math.PI/4,c.angle=l.spot.outerConeAngle,c.penumbra=1-l.spot.innerConeAngle/l.spot.outerConeAngle,c.target.position.set(0,0,-1),c.add(c.target);break;default:throw new Error("THREE.GLTFLoader: Unexpected light type: "+l.type)}return c.position.set(0,0,0),Vi(c,l),l.intensity!==void 0&&(c.intensity=l.intensity),c.name=t.createUniqueName(l.name||"light_"+e),i=Promise.resolve(c),t.cache.add(n,i),i}getDependency(e,t){if(e==="light")return this._loadLight(t)}createNodeAttachment(e){let t=this,n=this.parser,s=n.json.nodes[e],o=(s.extensions&&s.extensions[this.name]||{}).light;return o===void 0?null:this._loadLight(o).then(function(l){return n._getNodeRef(t.cache,o,l)})}},Wu=class{constructor(){this.name=ut.KHR_MATERIALS_UNLIT}getMaterialType(){return Lt}extendParams(e,t,n){let i=[];e.color=new we(1,1,1),e.opacity=1;let s=t.pbrMetallicRoughness;if(s){if(Array.isArray(s.baseColorFactor)){let a=s.baseColorFactor;e.color.setRGB(a[0],a[1],a[2],dn),e.opacity=a[3]}s.baseColorTexture!==void 0&&i.push(n.assignTexture(e,"map",s.baseColorTexture,Nt))}return Promise.all(i)}},Xu=class{constructor(e){this.parser=e,this.name=ut.KHR_MATERIALS_EMISSIVE_STRENGTH}extendMaterialParams(e,t){let i=this.parser.json.materials[e];if(!i.extensions||!i.extensions[this.name])return Promise.resolve();let s=i.extensions[this.name].emissiveStrength;return s!==void 0&&(t.emissiveIntensity=s),Promise.resolve()}},ju=class{constructor(e){this.parser=e,this.name=ut.KHR_MATERIALS_CLEARCOAT}getMaterialType(e){let n=this.parser.json.materials[e];return!n.extensions||!n.extensions[this.name]?null:Hn}extendMaterialParams(e,t){let n=this.parser,i=n.json.materials[e];if(!i.extensions||!i.extensions[this.name])return Promise.resolve();let s=[],a=i.extensions[this.name];if(a.clearcoatFactor!==void 0&&(t.clearcoat=a.clearcoatFactor),a.clearcoatTexture!==void 0&&s.push(n.assignTexture(t,"clearcoatMap",a.clearcoatTexture)),a.clearcoatRoughnessFactor!==void 0&&(t.clearcoatRoughness=a.clearcoatRoughnessFactor),a.clearcoatRoughnessTexture!==void 0&&s.push(n.assignTexture(t,"clearcoatRoughnessMap",a.clearcoatRoughnessTexture)),a.clearcoatNormalTexture!==void 0&&(s.push(n.assignTexture(t,"clearcoatNormalMap",a.clearcoatNormalTexture)),a.clearcoatNormalTexture.scale!==void 0)){let o=a.clearcoatNormalTexture.scale;t.clearcoatNormalScale=new ue(o,o)}return Promise.all(s)}},qu=class{constructor(e){this.parser=e,this.name=ut.KHR_MATERIALS_DISPERSION}getMaterialType(e){let n=this.parser.json.materials[e];return!n.extensions||!n.extensions[this.name]?null:Hn}extendMaterialParams(e,t){let i=this.parser.json.materials[e];if(!i.extensions||!i.extensions[this.name])return Promise.resolve();let s=i.extensions[this.name];return t.dispersion=s.dispersion!==void 0?s.dispersion:0,Promise.resolve()}},Yu=class{constructor(e){this.parser=e,this.name=ut.KHR_MATERIALS_IRIDESCENCE}getMaterialType(e){let n=this.parser.json.materials[e];return!n.extensions||!n.extensions[this.name]?null:Hn}extendMaterialParams(e,t){let n=this.parser,i=n.json.materials[e];if(!i.extensions||!i.extensions[this.name])return Promise.resolve();let s=[],a=i.extensions[this.name];return a.iridescenceFactor!==void 0&&(t.iridescence=a.iridescenceFactor),a.iridescenceTexture!==void 0&&s.push(n.assignTexture(t,"iridescenceMap",a.iridescenceTexture)),a.iridescenceIor!==void 0&&(t.iridescenceIOR=a.iridescenceIor),t.iridescenceThicknessRange===void 0&&(t.iridescenceThicknessRange=[100,400]),a.iridescenceThicknessMinimum!==void 0&&(t.iridescenceThicknessRange[0]=a.iridescenceThicknessMinimum),a.iridescenceThicknessMaximum!==void 0&&(t.iridescenceThicknessRange[1]=a.iridescenceThicknessMaximum),a.iridescenceThicknessTexture!==void 0&&s.push(n.assignTexture(t,"iridescenceThicknessMap",a.iridescenceThicknessTexture)),Promise.all(s)}},Ku=class{constructor(e){this.parser=e,this.name=ut.KHR_MATERIALS_SHEEN}getMaterialType(e){let n=this.parser.json.materials[e];return!n.extensions||!n.extensions[this.name]?null:Hn}extendMaterialParams(e,t){let n=this.parser,i=n.json.materials[e];if(!i.extensions||!i.extensions[this.name])return Promise.resolve();let s=[];t.sheenColor=new we(0,0,0),t.sheenRoughness=0,t.sheen=1;let a=i.extensions[this.name];if(a.sheenColorFactor!==void 0){let o=a.sheenColorFactor;t.sheenColor.setRGB(o[0],o[1],o[2],dn)}return a.sheenRoughnessFactor!==void 0&&(t.sheenRoughness=a.sheenRoughnessFactor),a.sheenColorTexture!==void 0&&s.push(n.assignTexture(t,"sheenColorMap",a.sheenColorTexture,Nt)),a.sheenRoughnessTexture!==void 0&&s.push(n.assignTexture(t,"sheenRoughnessMap",a.sheenRoughnessTexture)),Promise.all(s)}},Zu=class{constructor(e){this.parser=e,this.name=ut.KHR_MATERIALS_TRANSMISSION}getMaterialType(e){let n=this.parser.json.materials[e];return!n.extensions||!n.extensions[this.name]?null:Hn}extendMaterialParams(e,t){let n=this.parser,i=n.json.materials[e];if(!i.extensions||!i.extensions[this.name])return Promise.resolve();let s=[],a=i.extensions[this.name];return a.transmissionFactor!==void 0&&(t.transmission=a.transmissionFactor),a.transmissionTexture!==void 0&&s.push(n.assignTexture(t,"transmissionMap",a.transmissionTexture)),Promise.all(s)}},$u=class{constructor(e){this.parser=e,this.name=ut.KHR_MATERIALS_VOLUME}getMaterialType(e){let n=this.parser.json.materials[e];return!n.extensions||!n.extensions[this.name]?null:Hn}extendMaterialParams(e,t){let n=this.parser,i=n.json.materials[e];if(!i.extensions||!i.extensions[this.name])return Promise.resolve();let s=[],a=i.extensions[this.name];t.thickness=a.thicknessFactor!==void 0?a.thicknessFactor:0,a.thicknessTexture!==void 0&&s.push(n.assignTexture(t,"thicknessMap",a.thicknessTexture)),t.attenuationDistance=a.attenuationDistance||1/0;let o=a.attenuationColor||[1,1,1];return t.attenuationColor=new we().setRGB(o[0],o[1],o[2],dn),Promise.all(s)}},Ju=class{constructor(e){this.parser=e,this.name=ut.KHR_MATERIALS_IOR}getMaterialType(e){let n=this.parser.json.materials[e];return!n.extensions||!n.extensions[this.name]?null:Hn}extendMaterialParams(e,t){let i=this.parser.json.materials[e];if(!i.extensions||!i.extensions[this.name])return Promise.resolve();let s=i.extensions[this.name];return t.ior=s.ior!==void 0?s.ior:1.5,Promise.resolve()}},Qu=class{constructor(e){this.parser=e,this.name=ut.KHR_MATERIALS_SPECULAR}getMaterialType(e){let n=this.parser.json.materials[e];return!n.extensions||!n.extensions[this.name]?null:Hn}extendMaterialParams(e,t){let n=this.parser,i=n.json.materials[e];if(!i.extensions||!i.extensions[this.name])return Promise.resolve();let s=[],a=i.extensions[this.name];t.specularIntensity=a.specularFactor!==void 0?a.specularFactor:1,a.specularTexture!==void 0&&s.push(n.assignTexture(t,"specularIntensityMap",a.specularTexture));let o=a.specularColorFactor||[1,1,1];return t.specularColor=new we().setRGB(o[0],o[1],o[2],dn),a.specularColorTexture!==void 0&&s.push(n.assignTexture(t,"specularColorMap",a.specularColorTexture,Nt)),Promise.all(s)}},ed=class{constructor(e){this.parser=e,this.name=ut.EXT_MATERIALS_BUMP}getMaterialType(e){let n=this.parser.json.materials[e];return!n.extensions||!n.extensions[this.name]?null:Hn}extendMaterialParams(e,t){let n=this.parser,i=n.json.materials[e];if(!i.extensions||!i.extensions[this.name])return Promise.resolve();let s=[],a=i.extensions[this.name];return t.bumpScale=a.bumpFactor!==void 0?a.bumpFactor:1,a.bumpTexture!==void 0&&s.push(n.assignTexture(t,"bumpMap",a.bumpTexture)),Promise.all(s)}},td=class{constructor(e){this.parser=e,this.name=ut.KHR_MATERIALS_ANISOTROPY}getMaterialType(e){let n=this.parser.json.materials[e];return!n.extensions||!n.extensions[this.name]?null:Hn}extendMaterialParams(e,t){let n=this.parser,i=n.json.materials[e];if(!i.extensions||!i.extensions[this.name])return Promise.resolve();let s=[],a=i.extensions[this.name];return a.anisotropyStrength!==void 0&&(t.anisotropy=a.anisotropyStrength),a.anisotropyRotation!==void 0&&(t.anisotropyRotation=a.anisotropyRotation),a.anisotropyTexture!==void 0&&s.push(n.assignTexture(t,"anisotropyMap",a.anisotropyTexture)),Promise.all(s)}},nd=class{constructor(e){this.parser=e,this.name=ut.KHR_TEXTURE_BASISU}loadTexture(e){let t=this.parser,n=t.json,i=n.textures[e];if(!i.extensions||!i.extensions[this.name])return null;let s=i.extensions[this.name],a=t.options.ktx2Loader;if(!a){if(n.extensionsRequired&&n.extensionsRequired.indexOf(this.name)>=0)throw new Error("THREE.GLTFLoader: setKTX2Loader must be called before loading KTX2 textures");return null}return t.loadTextureImage(e,s.source,a)}},id=class{constructor(e){this.parser=e,this.name=ut.EXT_TEXTURE_WEBP}loadTexture(e){let t=this.name,n=this.parser,i=n.json,s=i.textures[e];if(!s.extensions||!s.extensions[t])return null;let a=s.extensions[t],o=i.images[a.source],l=n.textureLoader;if(o.uri){let c=n.options.manager.getHandler(o.uri);c!==null&&(l=c)}return n.loadTextureImage(e,a.source,l)}},rd=class{constructor(e){this.parser=e,this.name=ut.EXT_TEXTURE_AVIF}loadTexture(e){let t=this.name,n=this.parser,i=n.json,s=i.textures[e];if(!s.extensions||!s.extensions[t])return null;let a=s.extensions[t],o=i.images[a.source],l=n.textureLoader;if(o.uri){let c=n.options.manager.getHandler(o.uri);c!==null&&(l=c)}return n.loadTextureImage(e,a.source,l)}},sd=class{constructor(e){this.name=ut.EXT_MESHOPT_COMPRESSION,this.parser=e}loadBufferView(e){let t=this.parser.json,n=t.bufferViews[e];if(n.extensions&&n.extensions[this.name]){let i=n.extensions[this.name],s=this.parser.getDependency("buffer",i.buffer),a=this.parser.options.meshoptDecoder;if(!a||!a.supported){if(t.extensionsRequired&&t.extensionsRequired.indexOf(this.name)>=0)throw new Error("THREE.GLTFLoader: setMeshoptDecoder must be called before loading compressed files");return null}return s.then(function(o){let l=i.byteOffset||0,c=i.byteLength||0,h=i.count,u=i.byteStride,d=new Uint8Array(o,l,c);return a.decodeGltfBufferAsync?a.decodeGltfBufferAsync(h,u,d,i.mode,i.filter).then(function(p){return p.buffer}):a.ready.then(function(){let p=new ArrayBuffer(h*u);return a.decodeGltfBuffer(new Uint8Array(p),h,u,d,i.mode,i.filter),p})})}else return null}},ad=class{constructor(e){this.name=ut.EXT_MESH_GPU_INSTANCING,this.parser=e}createNodeMesh(e){let t=this.parser.json,n=t.nodes[e];if(!n.extensions||!n.extensions[this.name]||n.mesh===void 0)return null;let i=t.meshes[n.mesh];for(let c of i.primitives)if(c.mode!==ci.TRIANGLES&&c.mode!==ci.TRIANGLE_STRIP&&c.mode!==ci.TRIANGLE_FAN&&c.mode!==void 0)return null;let a=n.extensions[this.name].attributes,o=[],l={};for(let c in a)o.push(this.parser.getDependency("accessor",a[c]).then(h=>(l[c]=h,l[c])));return o.length<1?null:(o.push(this.parser.createNodeMesh(e)),Promise.all(o).then(c=>{let h=c.pop(),u=h.isGroup?h.children:[h],d=c[0].count,p=[];for(let f of u){let g=new Ne,m=new b,v=new kt,_=new b(1,1,1),y=new Zn(f.geometry,f.material,d);for(let M=0;M<d;M++)l.TRANSLATION&&m.fromBufferAttribute(l.TRANSLATION,M),l.ROTATION&&v.fromBufferAttribute(l.ROTATION,M),l.SCALE&&_.fromBufferAttribute(l.SCALE,M),y.setMatrixAt(M,g.compose(m,v,_));for(let M in l)if(M==="_COLOR_0"){let E=l[M];y.instanceColor=new Cr(E.array,E.itemSize,E.normalized)}else M!=="TRANSLATION"&&M!=="ROTATION"&&M!=="SCALE"&&f.geometry.setAttribute(M,l[M]);Ut.prototype.copy.call(y,f),this.parser.assignFinalMaterial(y),p.push(y)}return h.isGroup?(h.clear(),h.add(...p),h):p[0]}))}},mm="glTF",po=12,um={JSON:1313821514,BIN:5130562},od=class{constructor(e){this.name=ut.KHR_BINARY_GLTF,this.content=null,this.body=null;let t=new DataView(e,0,po),n=new TextDecoder;if(this.header={magic:n.decode(new Uint8Array(e.slice(0,4))),version:t.getUint32(4,!0),length:t.getUint32(8,!0)},this.header.magic!==mm)throw new Error("THREE.GLTFLoader: Unsupported glTF-Binary header.");if(this.header.version<2)throw new Error("THREE.GLTFLoader: Legacy binary file detected.");let i=this.header.length-po,s=new DataView(e,po),a=0;for(;a<i;){let o=s.getUint32(a,!0);a+=4;let l=s.getUint32(a,!0);if(a+=4,l===um.JSON){let c=new Uint8Array(e,po+a,o);this.content=n.decode(c)}else if(l===um.BIN){let c=po+a;this.body=e.slice(c,c+o)}a+=o}if(this.content===null)throw new Error("THREE.GLTFLoader: JSON content not found.")}},ld=class{constructor(e,t){if(!t)throw new Error("THREE.GLTFLoader: No DRACOLoader instance provided.");this.name=ut.KHR_DRACO_MESH_COMPRESSION,this.json=e,this.dracoLoader=t,this.dracoLoader.preload()}decodePrimitive(e,t){let n=this.json,i=this.dracoLoader,s=e.extensions[this.name].bufferView,a=e.extensions[this.name].attributes,o={},l={},c={};for(let h in a){let u=dd[h]||h.toLowerCase();o[u]=a[h]}for(let h in e.attributes){let u=dd[h]||h.toLowerCase();if(a[h]!==void 0){let d=n.accessors[e.attributes[h]],p=na[d.componentType];c[u]=p.name,l[u]=d.normalized===!0}}return t.getDependency("bufferView",s).then(function(h){return new Promise(function(u,d){i.decodeDracoFile(h,function(p){for(let f in p.attributes){let g=p.attributes[f],m=l[f];m!==void 0&&(g.normalized=m)}u(p)},o,c,dn,d)})})}},cd=class{constructor(){this.name=ut.KHR_TEXTURE_TRANSFORM}extendTexture(e,t){return(t.texCoord===void 0||t.texCoord===e.channel)&&t.offset===void 0&&t.rotation===void 0&&t.scale===void 0||(e=e.clone(),t.texCoord!==void 0&&(e.channel=t.texCoord),t.offset!==void 0&&e.offset.fromArray(t.offset),t.rotation!==void 0&&(e.rotation=t.rotation),t.scale!==void 0&&e.repeat.fromArray(t.scale),e.needsUpdate=!0),e}},hd=class{constructor(){this.name=ut.KHR_MESH_QUANTIZATION}},pc=class extends lr{constructor(e,t,n,i){super(e,t,n,i)}copySampleValue_(e){let t=this.resultBuffer,n=this.sampleValues,i=this.valueSize,s=e*i*3+i;for(let a=0;a!==i;a++)t[a]=n[s+a];return t}interpolate_(e,t,n,i){let s=this.resultBuffer,a=this.sampleValues,o=this.valueSize,l=o*2,c=o*3,h=i-t,u=(n-t)/h,d=u*u,p=d*u,f=e*c,g=f-c,m=-2*p+3*d,v=p-d,_=1-m,y=v-d+u;for(let M=0;M!==o;M++){let E=a[g+M+o],R=a[g+M+l]*h,O=a[f+M+o],H=a[f+M]*h;s[M]=_*E+y*R+m*O+v*H}return s}},_v=new kt,ud=class extends pc{interpolate_(e,t,n,i){let s=super.interpolate_(e,t,n,i);return _v.fromArray(s).normalize().toArray(s),s}},ci={FLOAT:5126,FLOAT_MAT3:35675,FLOAT_MAT4:35676,FLOAT_VEC2:35664,FLOAT_VEC3:35665,FLOAT_VEC4:35666,LINEAR:9729,REPEAT:10497,SAMPLER_2D:35678,POINTS:0,LINES:1,LINE_LOOP:2,LINE_STRIP:3,TRIANGLES:4,TRIANGLE_STRIP:5,TRIANGLE_FAN:6,UNSIGNED_BYTE:5121,UNSIGNED_SHORT:5123},na={5120:Int8Array,5121:Uint8Array,5122:Int16Array,5123:Uint16Array,5125:Uint32Array,5126:Float32Array},dm={9728:Kn,9729:Bn,9984:Wl,9985:js,9986:Jr,9987:Fi},pm={33071:Ar,33648:Is,10497:Fn},zu={SCALAR:1,VEC2:2,VEC3:3,VEC4:4,MAT2:4,MAT3:9,MAT4:16},dd={POSITION:"position",NORMAL:"normal",TANGENT:"tangent",TEXCOORD_0:"uv",TEXCOORD_1:"uv1",TEXCOORD_2:"uv2",TEXCOORD_3:"uv3",COLOR_0:"color",WEIGHTS_0:"skinWeight",JOINTS_0:"skinIndex"},Nr={scale:"scale",translation:"position",rotation:"quaternion",weights:"morphTargetInfluences"},yv={CUBICSPLINE:void 0,LINEAR:Wr,STEP:Vr},Hu={OPAQUE:"OPAQUE",MASK:"MASK",BLEND:"BLEND"};function xv(r){return r.DefaultMaterial===void 0&&(r.DefaultMaterial=new qe({color:16777215,emissive:0,metalness:1,roughness:1,transparent:!1,depthTest:!0,side:Qn})),r.DefaultMaterial}function as(r,e,t){for(let n in t.extensions)r[n]===void 0&&(e.userData.gltfExtensions=e.userData.gltfExtensions||{},e.userData.gltfExtensions[n]=t.extensions[n])}function Vi(r,e){e.extras!==void 0&&(typeof e.extras=="object"?Object.assign(r.userData,e.extras):console.warn("THREE.GLTFLoader: Ignoring primitive type .extras, "+e.extras))}function Mv(r,e,t){let n=!1,i=!1,s=!1;for(let c=0,h=e.length;c<h;c++){let u=e[c];if(u.POSITION!==void 0&&(n=!0),u.NORMAL!==void 0&&(i=!0),u.COLOR_0!==void 0&&(s=!0),n&&i&&s)break}if(!n&&!i&&!s)return Promise.resolve(r);let a=[],o=[],l=[];for(let c=0,h=e.length;c<h;c++){let u=e[c];if(n){let d=u.POSITION!==void 0?t.getDependency("accessor",u.POSITION):r.attributes.position;a.push(d)}if(i){let d=u.NORMAL!==void 0?t.getDependency("accessor",u.NORMAL):r.attributes.normal;o.push(d)}if(s){let d=u.COLOR_0!==void 0?t.getDependency("accessor",u.COLOR_0):r.attributes.color;l.push(d)}}return Promise.all([Promise.all(a),Promise.all(o),Promise.all(l)]).then(function(c){let h=c[0],u=c[1],d=c[2];return n&&(r.morphAttributes.position=h),i&&(r.morphAttributes.normal=u),s&&(r.morphAttributes.color=d),r.morphTargetsRelative=!0,r})}function Sv(r,e){if(r.updateMorphTargets(),e.weights!==void 0)for(let t=0,n=e.weights.length;t<n;t++)r.morphTargetInfluences[t]=e.weights[t];if(e.extras&&Array.isArray(e.extras.targetNames)){let t=e.extras.targetNames;if(r.morphTargetInfluences.length===t.length){r.morphTargetDictionary={};for(let n=0,i=t.length;n<i;n++)r.morphTargetDictionary[t[n]]=n}else console.warn("THREE.GLTFLoader: Invalid extras.targetNames length. Ignoring names.")}}function bv(r){let e,t=r.extensions&&r.extensions[ut.KHR_DRACO_MESH_COMPRESSION];if(t?e="draco:"+t.bufferView+":"+t.indices+":"+Gu(t.attributes):e=r.indices+":"+Gu(r.attributes)+":"+r.mode,r.targets!==void 0)for(let n=0,i=r.targets.length;n<i;n++)e+=":"+Gu(r.targets[n]);return e}function Gu(r){let e="",t=Object.keys(r).sort();for(let n=0,i=t.length;n<i;n++)e+=t[n]+":"+r[t[n]]+";";return e}function pd(r){switch(r){case Int8Array:return 1/127;case Uint8Array:return 1/255;case Int16Array:return 1/32767;case Uint16Array:return 1/65535;default:throw new Error("THREE.GLTFLoader: Unsupported normalized accessor component type.")}}function Tv(r){return r.search(/\.jpe?g($|\?)/i)>0||r.search(/^data\:image\/jpeg/)===0?"image/jpeg":r.search(/\.webp($|\?)/i)>0||r.search(/^data\:image\/webp/)===0?"image/webp":r.search(/\.ktx2($|\?)/i)>0||r.search(/^data\:image\/ktx2/)===0?"image/ktx2":"image/png"}var Ev=new Ne,fd=class{constructor(e={},t={}){this.json=e,this.extensions={},this.plugins={},this.options=t,this.cache=new vv,this.associations=new Map,this.primitiveCache={},this.nodeCache={},this.meshCache={refs:{},uses:{}},this.cameraCache={refs:{},uses:{}},this.lightCache={refs:{},uses:{}},this.sourceCache={},this.textureCache={},this.nodeNamesUsed={};let n=!1,i=-1,s=!1,a=-1;if(typeof navigator!="undefined"){let o=navigator.userAgent;n=/^((?!chrome|android).)*safari/i.test(o)===!0;let l=o.match(/Version\/(\d+)/);i=n&&l?parseInt(l[1],10):-1,s=o.indexOf("Firefox")>-1,a=s?o.match(/Firefox\/([0-9]+)\./)[1]:-1}typeof createImageBitmap=="undefined"||n&&i<17||s&&a<98?this.textureLoader=new Za(this.options.manager):this.textureLoader=new to(this.options.manager),this.textureLoader.setCrossOrigin(this.options.crossOrigin),this.textureLoader.setRequestHeader(this.options.requestHeader),this.fileLoader=new Vs(this.options.manager),this.fileLoader.setResponseType("arraybuffer"),this.options.crossOrigin==="use-credentials"&&this.fileLoader.setWithCredentials(!0)}setExtensions(e){this.extensions=e}setPlugins(e){this.plugins=e}parse(e,t){let n=this,i=this.json,s=this.extensions;this.cache.removeAll(),this.nodeCache={},this._invokeAll(function(a){return a._markDefs&&a._markDefs()}),Promise.all(this._invokeAll(function(a){return a.beforeRoot&&a.beforeRoot()})).then(function(){return Promise.all([n.getDependencies("scene"),n.getDependencies("animation"),n.getDependencies("camera")])}).then(function(a){let o={scene:a[0][i.scene||0],scenes:a[0],animations:a[1],cameras:a[2],asset:i.asset,parser:n,userData:{}};return as(s,o,i),Vi(o,i),Promise.all(n._invokeAll(function(l){return l.afterRoot&&l.afterRoot(o)})).then(function(){for(let l of o.scenes)l.updateMatrixWorld();e(o)})}).catch(t)}_markDefs(){let e=this.json.nodes||[],t=this.json.skins||[],n=this.json.meshes||[];for(let i=0,s=t.length;i<s;i++){let a=t[i].joints;for(let o=0,l=a.length;o<l;o++)e[a[o]].isBone=!0}for(let i=0,s=e.length;i<s;i++){let a=e[i];a.mesh!==void 0&&(this._addNodeRef(this.meshCache,a.mesh),a.skin!==void 0&&(n[a.mesh].isSkinnedMesh=!0)),a.camera!==void 0&&this._addNodeRef(this.cameraCache,a.camera)}}_addNodeRef(e,t){t!==void 0&&(e.refs[t]===void 0&&(e.refs[t]=e.uses[t]=0),e.refs[t]++)}_getNodeRef(e,t,n){if(e.refs[t]<=1)return n;let i=n.clone(),s=(a,o)=>{let l=this.associations.get(a);l!=null&&this.associations.set(o,l);for(let[c,h]of a.children.entries())s(h,o.children[c])};return s(n,i),i.name+="_instance_"+e.uses[t]++,i}_invokeOne(e){let t=Object.values(this.plugins);t.push(this);for(let n=0;n<t.length;n++){let i=e(t[n]);if(i)return i}return null}_invokeAll(e){let t=Object.values(this.plugins);t.unshift(this);let n=[];for(let i=0;i<t.length;i++){let s=e(t[i]);s&&n.push(s)}return n}getDependency(e,t){let n=e+":"+t,i=this.cache.get(n);if(!i){switch(e){case"scene":i=this.loadScene(t);break;case"node":i=this._invokeOne(function(s){return s.loadNode&&s.loadNode(t)});break;case"mesh":i=this._invokeOne(function(s){return s.loadMesh&&s.loadMesh(t)});break;case"accessor":i=this.loadAccessor(t);break;case"bufferView":i=this._invokeOne(function(s){return s.loadBufferView&&s.loadBufferView(t)});break;case"buffer":i=this.loadBuffer(t);break;case"material":i=this._invokeOne(function(s){return s.loadMaterial&&s.loadMaterial(t)});break;case"texture":i=this._invokeOne(function(s){return s.loadTexture&&s.loadTexture(t)});break;case"skin":i=this.loadSkin(t);break;case"animation":i=this._invokeOne(function(s){return s.loadAnimation&&s.loadAnimation(t)});break;case"camera":i=this.loadCamera(t);break;default:if(i=this._invokeOne(function(s){return s!=this&&s.getDependency&&s.getDependency(e,t)}),!i)throw new Error("Unknown type: "+e);break}this.cache.add(n,i)}return i}getDependencies(e){let t=this.cache.get(e);if(!t){let n=this,i=this.json[e+(e==="mesh"?"es":"s")]||[];t=Promise.all(i.map(function(s,a){return n.getDependency(e,a)})),this.cache.add(e,t)}return t}loadBuffer(e){let t=this.json.buffers[e],n=this.fileLoader;if(t.type&&t.type!=="arraybuffer")throw new Error("THREE.GLTFLoader: "+t.type+" buffer type is not supported.");if(t.uri===void 0&&e===0)return Promise.resolve(this.extensions[ut.KHR_BINARY_GLTF].body);let i=this.options;return new Promise(function(s,a){n.load(hr.resolveURL(t.uri,i.path),s,void 0,function(){a(new Error('THREE.GLTFLoader: Failed to load buffer "'+t.uri+'".'))})})}loadBufferView(e){let t=this.json.bufferViews[e];return this.getDependency("buffer",t.buffer).then(function(n){let i=t.byteLength||0,s=t.byteOffset||0;return n.slice(s,s+i)})}loadAccessor(e){let t=this,n=this.json,i=this.json.accessors[e];if(i.bufferView===void 0&&i.sparse===void 0){let a=zu[i.type],o=na[i.componentType],l=i.normalized===!0,c=new o(i.count*a);return Promise.resolve(new nt(c,a,l))}let s=[];return i.bufferView!==void 0?s.push(this.getDependency("bufferView",i.bufferView)):s.push(null),i.sparse!==void 0&&(s.push(this.getDependency("bufferView",i.sparse.indices.bufferView)),s.push(this.getDependency("bufferView",i.sparse.values.bufferView))),Promise.all(s).then(function(a){let o=a[0],l=zu[i.type],c=na[i.componentType],h=c.BYTES_PER_ELEMENT,u=h*l,d=i.byteOffset||0,p=i.bufferView!==void 0?n.bufferViews[i.bufferView].byteStride:void 0,f=i.normalized===!0,g,m;if(p&&p!==u){let v=Math.floor(d/p),_="InterleavedBuffer:"+i.bufferView+":"+i.componentType+":"+v+":"+i.count,y=t.cache.get(_);y||(g=new c(o,v*p,i.count*p/h),y=new Os(g,p/h),t.cache.add(_,y)),m=new Fs(y,l,d%p/h,f)}else o===null?g=new c(i.count*l):g=new c(o,d,i.count*l),m=new nt(g,l,f);if(i.sparse!==void 0){let v=zu.SCALAR,_=na[i.sparse.indices.componentType],y=i.sparse.indices.byteOffset||0,M=i.sparse.values.byteOffset||0,E=new _(a[1],y,i.sparse.count*v),R=new c(a[2],M,i.sparse.count*l);o!==null&&(m=new nt(m.array.slice(),m.itemSize,m.normalized)),m.normalized=!1;for(let O=0,H=E.length;O<H;O++){let N=E[O];if(m.setX(N,R[O*l]),l>=2&&m.setY(N,R[O*l+1]),l>=3&&m.setZ(N,R[O*l+2]),l>=4&&m.setW(N,R[O*l+3]),l>=5)throw new Error("THREE.GLTFLoader: Unsupported itemSize in sparse BufferAttribute.")}m.normalized=f}return m})}loadTexture(e){let t=this.json,n=this.options,s=t.textures[e].source,a=t.images[s],o=this.textureLoader;if(a.uri){let l=n.manager.getHandler(a.uri);l!==null&&(o=l)}return this.loadTextureImage(e,s,o)}loadTextureImage(e,t,n){let i=this,s=this.json,a=s.textures[e],o=s.images[t],l=(o.uri||o.bufferView)+":"+a.sampler;if(this.textureCache[l])return this.textureCache[l];let c=this.loadImageSource(t,n).then(function(h){h.flipY=!1,h.name=a.name||o.name||"",h.name===""&&typeof o.uri=="string"&&o.uri.startsWith("data:image/")===!1&&(h.name=o.uri);let d=(s.samplers||{})[a.sampler]||{};return h.magFilter=dm[d.magFilter]||Bn,h.minFilter=dm[d.minFilter]||Fi,h.wrapS=pm[d.wrapS]||Fn,h.wrapT=pm[d.wrapT]||Fn,h.generateMipmaps=!h.isCompressedTexture&&h.minFilter!==Kn&&h.minFilter!==Bn,i.associations.set(h,{textures:e}),h}).catch(function(){return null});return this.textureCache[l]=c,c}loadImageSource(e,t){let n=this,i=this.json,s=this.options;if(this.sourceCache[e]!==void 0)return this.sourceCache[e].then(u=>u.clone());let a=i.images[e],o=self.URL||self.webkitURL,l=a.uri||"",c=!1;if(a.bufferView!==void 0)l=n.getDependency("bufferView",a.bufferView).then(function(u){c=!0;let d=new Blob([u],{type:a.mimeType});return l=o.createObjectURL(d),l});else if(a.uri===void 0)throw new Error("THREE.GLTFLoader: Image "+e+" is missing URI and bufferView");let h=Promise.resolve(l).then(function(u){return new Promise(function(d,p){let f=d;t.isImageBitmapLoader===!0&&(f=function(g){let m=new Qt(g);m.needsUpdate=!0,d(m)}),t.load(hr.resolveURL(u,s.path),f,void 0,p)})}).then(function(u){return c===!0&&o.revokeObjectURL(l),Vi(u,a),u.userData.mimeType=a.mimeType||Tv(a.uri),u}).catch(function(u){throw console.error("THREE.GLTFLoader: Couldn't load texture",l),u});return this.sourceCache[e]=h,h}assignTexture(e,t,n,i){let s=this;return this.getDependency("texture",n.index).then(function(a){if(!a)return null;if(n.texCoord!==void 0&&n.texCoord>0&&(a=a.clone(),a.channel=n.texCoord),s.extensions[ut.KHR_TEXTURE_TRANSFORM]){let o=n.extensions!==void 0?n.extensions[ut.KHR_TEXTURE_TRANSFORM]:void 0;if(o){let l=s.associations.get(a);a=s.extensions[ut.KHR_TEXTURE_TRANSFORM].extendTexture(a,o),s.associations.set(a,l)}}return i!==void 0&&(a.colorSpace=i),e[t]=a,a})}assignFinalMaterial(e){let t=e.geometry,n=e.material,i=t.attributes.tangent===void 0,s=t.attributes.color!==void 0,a=t.attributes.normal===void 0;if(e.isPoints){let o="PointsMaterial:"+n.uuid,l=this.cache.get(o);l||(l=new zs,zn.prototype.copy.call(l,n),l.color.copy(n.color),l.map=n.map,l.sizeAttenuation=!1,this.cache.add(o,l)),n=l}else if(e.isLine){let o="LineBasicMaterial:"+n.uuid,l=this.cache.get(o);l||(l=new ks,zn.prototype.copy.call(l,n),l.color.copy(n.color),l.map=n.map,this.cache.add(o,l)),n=l}if(i||s||a){let o="ClonedMaterial:"+n.uuid+":";i&&(o+="derivative-tangents:"),s&&(o+="vertex-colors:"),a&&(o+="flat-shading:");let l=this.cache.get(o);l||(l=n.clone(),s&&(l.vertexColors=!0),a&&(l.flatShading=!0),i&&(l.normalScale&&(l.normalScale.y*=-1),l.clearcoatNormalScale&&(l.clearcoatNormalScale.y*=-1)),this.cache.add(o,l),this.associations.set(l,this.associations.get(n))),n=l}e.material=n}getMaterialType(){return qe}loadMaterial(e){let t=this,n=this.json,i=this.extensions,s=n.materials[e],a,o={},l=s.extensions||{},c=[];if(l[ut.KHR_MATERIALS_UNLIT]){let u=i[ut.KHR_MATERIALS_UNLIT];a=u.getMaterialType(),c.push(u.extendParams(o,s,t))}else{let u=s.pbrMetallicRoughness||{};if(o.color=new we(1,1,1),o.opacity=1,Array.isArray(u.baseColorFactor)){let d=u.baseColorFactor;o.color.setRGB(d[0],d[1],d[2],dn),o.opacity=d[3]}u.baseColorTexture!==void 0&&c.push(t.assignTexture(o,"map",u.baseColorTexture,Nt)),o.metalness=u.metallicFactor!==void 0?u.metallicFactor:1,o.roughness=u.roughnessFactor!==void 0?u.roughnessFactor:1,u.metallicRoughnessTexture!==void 0&&(c.push(t.assignTexture(o,"metalnessMap",u.metallicRoughnessTexture)),c.push(t.assignTexture(o,"roughnessMap",u.metallicRoughnessTexture))),a=this._invokeOne(function(d){return d.getMaterialType&&d.getMaterialType(e)}),c.push(Promise.all(this._invokeAll(function(d){return d.extendMaterialParams&&d.extendMaterialParams(e,o)})))}s.doubleSided===!0&&(o.side=Ot);let h=s.alphaMode||Hu.OPAQUE;if(h===Hu.BLEND?(o.transparent=!0,o.depthWrite=!1):(o.transparent=!1,h===Hu.MASK&&(o.alphaTest=s.alphaCutoff!==void 0?s.alphaCutoff:.5)),s.normalTexture!==void 0&&a!==Lt&&(c.push(t.assignTexture(o,"normalMap",s.normalTexture)),o.normalScale=new ue(1,1),s.normalTexture.scale!==void 0)){let u=s.normalTexture.scale;o.normalScale.set(u,u)}if(s.occlusionTexture!==void 0&&a!==Lt&&(c.push(t.assignTexture(o,"aoMap",s.occlusionTexture)),s.occlusionTexture.strength!==void 0&&(o.aoMapIntensity=s.occlusionTexture.strength)),s.emissiveFactor!==void 0&&a!==Lt){let u=s.emissiveFactor;o.emissive=new we().setRGB(u[0],u[1],u[2],dn)}return s.emissiveTexture!==void 0&&a!==Lt&&c.push(t.assignTexture(o,"emissiveMap",s.emissiveTexture,Nt)),Promise.all(c).then(function(){let u=new a(o);return s.name&&(u.name=s.name),Vi(u,s),t.associations.set(u,{materials:e}),s.extensions&&as(i,u,s),u})}createUniqueName(e){let t=At.sanitizeNodeName(e||"");return t in this.nodeNamesUsed?t+"_"+ ++this.nodeNamesUsed[t]:(this.nodeNamesUsed[t]=0,t)}loadGeometries(e){let t=this,n=this.extensions,i=this.primitiveCache;function s(o){return n[ut.KHR_DRACO_MESH_COMPRESSION].decodePrimitive(o,t).then(function(l){return fm(l,o,t)})}let a=[];for(let o=0,l=e.length;o<l;o++){let c=e[o],h=bv(c),u=i[h];if(u)a.push(u.promise);else{let d;c.extensions&&c.extensions[ut.KHR_DRACO_MESH_COMPRESSION]?d=s(c):d=fm(new pt,c,t),i[h]={primitive:c,promise:d},a.push(d)}}return Promise.all(a)}loadMesh(e){let t=this,n=this.json,i=this.extensions,s=n.meshes[e],a=s.primitives,o=[];for(let l=0,c=a.length;l<c;l++){let h=a[l].material===void 0?xv(this.cache):this.getDependency("material",a[l].material);o.push(h)}return o.push(t.loadGeometries(a)),Promise.all(o).then(function(l){let c=l.slice(0,l.length-1),h=l[l.length-1],u=[];for(let p=0,f=h.length;p<f;p++){let g=h[p],m=a[p],v,_=c[p];if(m.mode===ci.TRIANGLES||m.mode===ci.TRIANGLE_STRIP||m.mode===ci.TRIANGLE_FAN||m.mode===void 0)v=s.isSkinnedMesh===!0?new Pa(g,_):new Ce(g,_),v.isSkinnedMesh===!0&&v.normalizeSkinWeights(),m.mode===ci.TRIANGLE_STRIP?v.geometry=ku(v.geometry,ao):m.mode===ci.TRIANGLE_FAN&&(v.geometry=ku(v.geometry,Zs));else if(m.mode===ci.LINES)v=new Na(g,_);else if(m.mode===ci.LINE_STRIP)v=new qr(g,_);else if(m.mode===ci.LINE_LOOP)v=new Ua(g,_);else if(m.mode===ci.POINTS)v=new ai(g,_);else throw new Error("THREE.GLTFLoader: Primitive mode unsupported: "+m.mode);Object.keys(v.geometry.morphAttributes).length>0&&Sv(v,s),v.name=t.createUniqueName(s.name||"mesh_"+e),Vi(v,s),m.extensions&&as(i,v,m),t.assignFinalMaterial(v),u.push(v)}for(let p=0,f=u.length;p<f;p++)t.associations.set(u[p],{meshes:e,primitives:p});if(u.length===1)return s.extensions&&as(i,u[0],s),u[0];let d=new Gt;s.extensions&&as(i,d,s),t.associations.set(d,{meshes:e});for(let p=0,f=u.length;p<f;p++)d.add(u[p]);return d})}loadCamera(e){let t,n=this.json.cameras[e],i=n[n.type];if(!i){console.warn("THREE.GLTFLoader: Missing camera parameters.");return}return n.type==="perspective"?t=new Kt(tn.radToDeg(i.yfov),i.aspectRatio||1,i.znear||1,i.zfar||2e6):n.type==="orthographic"&&(t=new cr(-i.xmag,i.xmag,i.ymag,-i.ymag,i.znear,i.zfar)),n.name&&(t.name=this.createUniqueName(n.name)),Vi(t,n),Promise.resolve(t)}loadSkin(e){let t=this.json.skins[e],n=[];for(let i=0,s=t.joints.length;i<s;i++)n.push(this._loadNodeShallow(t.joints[i]));return t.inverseBindMatrices!==void 0?n.push(this.getDependency("accessor",t.inverseBindMatrices)):n.push(null),Promise.all(n).then(function(i){let s=i.pop(),a=i,o=[],l=[];for(let c=0,h=a.length;c<h;c++){let u=a[c];if(u){o.push(u);let d=new Ne;s!==null&&d.fromArray(s.array,c*16),l.push(d)}else console.warn('THREE.GLTFLoader: Joint "%s" could not be found.',t.joints[c])}return new Da(o,l)})}loadAnimation(e){let t=this.json,n=this,i=t.animations[e],s=i.name?i.name:"animation_"+e,a=[],o=[],l=[],c=[],h=[];for(let u=0,d=i.channels.length;u<d;u++){let p=i.channels[u],f=i.samplers[p.sampler],g=p.target,m=g.node,v=i.parameters!==void 0?i.parameters[f.input]:f.input,_=i.parameters!==void 0?i.parameters[f.output]:f.output;g.node!==void 0&&(a.push(this.getDependency("node",m)),o.push(this.getDependency("accessor",v)),l.push(this.getDependency("accessor",_)),c.push(f),h.push(g))}return Promise.all([Promise.all(a),Promise.all(o),Promise.all(l),Promise.all(c),Promise.all(h)]).then(function(u){let d=u[0],p=u[1],f=u[2],g=u[3],m=u[4],v=[];for(let y=0,M=d.length;y<M;y++){let E=d[y],R=p[y],O=f[y],H=g[y],N=m[y];if(E===void 0)continue;E.updateMatrix&&E.updateMatrix();let $=n._createAnimationTracks(E,R,O,H,N);if($)for(let B=0;B<$.length;B++)v.push($[B])}let _=new Ka(s,void 0,v);return Vi(_,i),_})}createNodeMesh(e){let t=this.json,n=this,i=t.nodes[e];return i.mesh===void 0?null:n.getDependency("mesh",i.mesh).then(function(s){let a=n._getNodeRef(n.meshCache,i.mesh,s);return i.weights!==void 0&&a.traverse(function(o){if(o.isMesh)for(let l=0,c=i.weights.length;l<c;l++)o.morphTargetInfluences[l]=i.weights[l]}),a})}loadNode(e){let t=this.json,n=this,i=t.nodes[e],s=n._loadNodeShallow(e),a=[],o=i.children||[];for(let c=0,h=o.length;c<h;c++)a.push(n.getDependency("node",o[c]));let l=i.skin===void 0?Promise.resolve(null):n.getDependency("skin",i.skin);return Promise.all([s,Promise.all(a),l]).then(function(c){let h=c[0],u=c[1],d=c[2];d!==null&&h.traverse(function(p){p.isSkinnedMesh&&p.bind(d,Ev)});for(let p=0,f=u.length;p<f;p++)h.add(u[p]);return h})}_loadNodeShallow(e){let t=this.json,n=this.extensions,i=this;if(this.nodeCache[e]!==void 0)return this.nodeCache[e];let s=t.nodes[e],a=s.name?i.createUniqueName(s.name):"",o=[],l=i._invokeOne(function(c){return c.createNodeMesh&&c.createNodeMesh(e)});return l&&o.push(l),s.camera!==void 0&&o.push(i.getDependency("camera",s.camera).then(function(c){return i._getNodeRef(i.cameraCache,s.camera,c)})),i._invokeAll(function(c){return c.createNodeAttachment&&c.createNodeAttachment(e)}).forEach(function(c){o.push(c)}),this.nodeCache[e]=Promise.all(o).then(function(c){let h;if(s.isBone===!0?h=new Bs:c.length>1?h=new Gt:c.length===1?h=c[0]:h=new Ut,h!==c[0])for(let u=0,d=c.length;u<d;u++)h.add(c[u]);if(s.name&&(h.userData.name=s.name,h.name=a),Vi(h,s),s.extensions&&as(n,h,s),s.matrix!==void 0){let u=new Ne;u.fromArray(s.matrix),h.applyMatrix4(u)}else s.translation!==void 0&&h.position.fromArray(s.translation),s.rotation!==void 0&&h.quaternion.fromArray(s.rotation),s.scale!==void 0&&h.scale.fromArray(s.scale);if(!i.associations.has(h))i.associations.set(h,{});else if(s.mesh!==void 0&&i.meshCache.refs[s.mesh]>1){let u=i.associations.get(h);i.associations.set(h,{...u})}return i.associations.get(h).nodes=e,h}),this.nodeCache[e]}loadScene(e){let t=this.extensions,n=this.json.scenes[e],i=this,s=new Gt;n.name&&(s.name=i.createUniqueName(n.name)),Vi(s,n),n.extensions&&as(t,s,n);let a=n.nodes||[],o=[];for(let l=0,c=a.length;l<c;l++)o.push(i.getDependency("node",a[l]));return Promise.all(o).then(function(l){for(let h=0,u=l.length;h<u;h++)s.add(l[h]);let c=h=>{let u=new Map;for(let[d,p]of i.associations)(d instanceof zn||d instanceof Qt)&&u.set(d,p);return h.traverse(d=>{let p=i.associations.get(d);p!=null&&u.set(d,p)}),u};return i.associations=c(s),s})}_createAnimationTracks(e,t,n,i,s){let a=[],o=e.name?e.name:e.uuid,l=[];Nr[s.path]===Nr.weights?e.traverse(function(d){d.morphTargetInfluences&&l.push(d.name?d.name:d.uuid)}):l.push(o);let c;switch(Nr[s.path]){case Nr.weights:c=Pi;break;case Nr.rotation:c=Li;break;case Nr.translation:case Nr.scale:c=Di;break;default:switch(n.itemSize){case 1:c=Pi;break;case 2:case 3:default:c=Di;break}break}let h=i.interpolation!==void 0?yv[i.interpolation]:Wr,u=this._getArrayFromAccessor(n);for(let d=0,p=l.length;d<p;d++){let f=new c(l[d]+"."+Nr[s.path],t.array,u,h);i.interpolation==="CUBICSPLINE"&&this._createCubicSplineTrackInterpolant(f),a.push(f)}return a}_getArrayFromAccessor(e){let t=e.array;if(e.normalized){let n=pd(t.constructor),i=new Float32Array(t.length);for(let s=0,a=t.length;s<a;s++)i[s]=t[s]*n;t=i}return t}_createCubicSplineTrackInterpolant(e){e.createInterpolant=function(n){let i=this instanceof Li?ud:pc;return new i(this.times,this.values,this.getValueSize()/3,n)},e.createInterpolant.isInterpolantFactoryMethodGLTFCubicSpline=!0}};function wv(r,e,t){let n=e.attributes,i=new Pn;if(n.POSITION!==void 0){let o=t.json.accessors[n.POSITION],l=o.min,c=o.max;if(l!==void 0&&c!==void 0){if(i.set(new b(l[0],l[1],l[2]),new b(c[0],c[1],c[2])),o.normalized){let h=pd(na[o.componentType]);i.min.multiplyScalar(h),i.max.multiplyScalar(h)}}else{console.warn("THREE.GLTFLoader: Missing min/max properties for accessor POSITION.");return}}else return;let s=e.targets;if(s!==void 0){let o=new b,l=new b;for(let c=0,h=s.length;c<h;c++){let u=s[c];if(u.POSITION!==void 0){let d=t.json.accessors[u.POSITION],p=d.min,f=d.max;if(p!==void 0&&f!==void 0){if(l.setX(Math.max(Math.abs(p[0]),Math.abs(f[0]))),l.setY(Math.max(Math.abs(p[1]),Math.abs(f[1]))),l.setZ(Math.max(Math.abs(p[2]),Math.abs(f[2]))),d.normalized){let g=pd(na[d.componentType]);l.multiplyScalar(g)}o.max(l)}else console.warn("THREE.GLTFLoader: Missing min/max properties for accessor POSITION.")}}i.expandByVector(o)}r.boundingBox=i;let a=new Ln;i.getCenter(a.center),a.radius=i.min.distanceTo(i.max)/2,r.boundingSphere=a}function fm(r,e,t){let n=e.attributes,i=[];function s(a,o){return t.getDependency("accessor",a).then(function(l){r.setAttribute(o,l)})}for(let a in n){let o=dd[a]||a.toLowerCase();o in r.attributes||i.push(s(n[a],o))}if(e.indices!==void 0&&!r.index){let a=t.getDependency("accessor",e.indices).then(function(o){r.setIndex(o)});i.push(a)}return dt.workingColorSpace!==dn&&"COLOR_0"in n&&console.warn(`THREE.GLTFLoader: Converting vertex colors from "srgb-linear" to "${dt.workingColorSpace}" not supported.`),Vi(r,e),wv(r,e,t),Promise.all(i).then(function(){return e.targets!==void 0?Mv(r,e.targets,t):r})}var gm=Cd("Z2xURgIAAAAYowAAdAsAAEpTT057ImFzc2V0Ijp7ImdlbmVyYXRvciI6Iktocm9ub3MgZ2xURiBCbGVuZGVyIEkvTyB2NS4yLjM5IiwidmVyc2lvbiI6IjIuMCJ9LCJzY2VuZSI6MCwic2NlbmVzIjpbeyJuYW1lIjoiU2NlbmUiLCJub2RlcyI6WzAsMSwyXX1dLCJub2RlcyI6W3sibWVzaCI6MCwibmFtZSI6Ikluc2lkZSIsInJvdGF0aW9uIjpbMCwwLC0wLjcwNzEwNjgyODY4OTU3NTIsMC43MDcxMDY4Mjg2ODk1NzUyXX0seyJtZXNoIjoxLCJuYW1lIjoiSW5zaWRlIHJvdW5kZWQiLCJyb3RhdGlvbiI6WzAsMCwtMC43MDcxMDY4Mjg2ODk1NzUyLDAuNzA3MTA2ODI4Njg5NTc1Ml19LHsibWVzaCI6MiwibmFtZSI6Ik91dHNpZGUiLCJyb3RhdGlvbiI6WzAsMCwtMC43MDcxMDY4Mjg2ODk1NzUyLDAuNzA3MTA2ODI4Njg5NTc1Ml19XSwibWF0ZXJpYWxzIjpbeyJkb3VibGVTaWRlZCI6dHJ1ZSwibmFtZSI6Ik1hdGVyaWFsLjAwMSJ9LHsiZG91YmxlU2lkZWQiOnRydWUsIm5hbWUiOiJNYXRlcmlhbC4wMDIifV0sIm1lc2hlcyI6W3sibmFtZSI6IkJcdTAwZTl6aWVyQ3VydmUuMDA3IiwicHJpbWl0aXZlcyI6W3siYXR0cmlidXRlcyI6eyJQT1NJVElPTiI6MCwiTk9STUFMIjoxLCJURVhDT09SRF8wIjoyfSwiaW5kaWNlcyI6MywibWF0ZXJpYWwiOjB9XX0seyJuYW1lIjoiQlx1MDBlOXppZXJDdXJ2ZS4wMDgiLCJwcmltaXRpdmVzIjpbeyJhdHRyaWJ1dGVzIjp7IlBPU0lUSU9OIjo0LCJOT1JNQUwiOjUsIlRFWENPT1JEXzAiOjZ9LCJpbmRpY2VzIjo3LCJtYXRlcmlhbCI6MX1dfSx7Im5hbWUiOiJCXHUwMGU5emllckN1cnZlLjAwNSIsInByaW1pdGl2ZXMiOlt7ImF0dHJpYnV0ZXMiOnsiUE9TSVRJT04iOjgsIk5PUk1BTCI6OSwiVEVYQ09PUkRfMCI6MTB9LCJpbmRpY2VzIjoxMSwibWF0ZXJpYWwiOjB9XX1dLCJhY2Nlc3NvcnMiOlt7ImJ1ZmZlclZpZXciOjAsImNvbXBvbmVudFR5cGUiOjUxMjYsImNvdW50IjoyMjgsIm1heCI6Wy0wLjAxMDQ1NDE0NzEyMjgwMDM1LDAuMDM2NTQ1NjUyODk2MTY1ODUsMC4wMzY1NDU2NTI4OTYxNjU4NV0sIm1pbiI6Wy0wLjE2MDk5OTk5ODQ1MDI3OTI0LC0wLjAzNjU0NTY1Mjg5NjE2NTg1LC0wLjAzNjU0NTY1Mjg5NjE2NTg1XSwidHlwZSI6IlZFQzMifSx7ImJ1ZmZlclZpZXciOjEsImNvbXBvbmVudFR5cGUiOjUxMjYsImNvdW50IjoyMjgsInR5cGUiOiJWRUMzIn0seyJidWZmZXJWaWV3IjoyLCJjb21wb25lbnRUeXBlIjo1MTI2LCJjb3VudCI6MjI4LCJ0eXBlIjoiVkVDMiJ9LHsiYnVmZmVyVmlldyI6MywiY29tcG9uZW50VHlwZSI6NTEyMywiY291bnQiOjEyOTAsInR5cGUiOiJTQ0FMQVIifSx7ImJ1ZmZlclZpZXciOjQsImNvbXBvbmVudFR5cGUiOjUxMjYsImNvdW50IjoxOTUsIm1heCI6Wy0wLjAxMDQ1NDE0NzEyMjgwMDM1LDAuMDM2NTQ1NjUyODk2MTY1ODUsMC4wMzY1NDU2NTI4OTYxNjU4NV0sIm1pbiI6Wy0wLjE1OTk5MzU3NDAyMzI0Njc3LC0wLjAzNjU0NTY1Mjg5NjE2NTg1LC0wLjAzNjU0NTY1Mjg5NjE2NTg1XSwidHlwZSI6IlZFQzMifSx7ImJ1ZmZlclZpZXciOjUsImNvbXBvbmVudFR5cGUiOjUxMjYsImNvdW50IjoxOTUsInR5cGUiOiJWRUMzIn0seyJidWZmZXJWaWV3Ijo2LCJjb21wb25lbnRUeXBlIjo1MTI2LCJjb3VudCI6MTk1LCJ0eXBlIjoiVkVDMiJ9LHsiYnVmZmVyVmlldyI6NywiY29tcG9uZW50VHlwZSI6NTEyMywiY291bnQiOjEwOTgsInR5cGUiOiJTQ0FMQVIifSx7ImJ1ZmZlclZpZXciOjgsImNvbXBvbmVudFR5cGUiOjUxMjYsImNvdW50Ijo0NzIsIm1heCI6WzEuMDkwNDI2MDgyNzYxNTUzZS0xMCwwLjAzOTA5NTc2MzExNzA3NDk2NiwwLjAzOTA5NTc2MzExNzA3NDk2Nl0sIm1pbiI6Wy0wLjE2MDk5ODA5MTEwMTY0NjQyLC0wLjAzOTA5NTc2MzExNzA3NDk2NiwtMC4wMzkwOTU3NjMxMTcwNzQ5NjZdLCJ0eXBlIjoiVkVDMyJ9LHsiYnVmZmVyVmlldyI6OSwiY29tcG9uZW50VHlwZSI6NTEyNiwiY291bnQiOjQ3MiwidHlwZSI6IlZFQzMifSx7ImJ1ZmZlclZpZXciOjEwLCJjb21wb25lbnRUeXBlIjo1MTI2LCJjb3VudCI6NDcyLCJ0eXBlIjoiVkVDMiJ9LHsiYnVmZmVyVmlldyI6MTEsImNvbXBvbmVudFR5cGUiOjUxMjMsImNvdW50IjoyNjg4LCJ0eXBlIjoiU0NBTEFSIn1dLCJidWZmZXJWaWV3cyI6W3siYnVmZmVyIjowLCJieXRlTGVuZ3RoIjoyNzM2LCJieXRlT2Zmc2V0IjowLCJ0YXJnZXQiOjM0OTYyfSx7ImJ1ZmZlciI6MCwiYnl0ZUxlbmd0aCI6MjczNiwiYnl0ZU9mZnNldCI6MjczNiwidGFyZ2V0IjozNDk2Mn0seyJidWZmZXIiOjAsImJ5dGVMZW5ndGgiOjE4MjQsImJ5dGVPZmZzZXQiOjU0NzIsInRhcmdldCI6MzQ5NjJ9LHsiYnVmZmVyIjowLCJieXRlTGVuZ3RoIjoyNTgwLCJieXRlT2Zmc2V0Ijo3Mjk2LCJ0YXJnZXQiOjM0OTYzfSx7ImJ1ZmZlciI6MCwiYnl0ZUxlbmd0aCI6MjM0MCwiYnl0ZU9mZnNldCI6OTg3NiwidGFyZ2V0IjozNDk2Mn0seyJidWZmZXIiOjAsImJ5dGVMZW5ndGgiOjIzNDAsImJ5dGVPZmZzZXQiOjEyMjE2LCJ0YXJnZXQiOjM0OTYyfSx7ImJ1ZmZlciI6MCwiYnl0ZUxlbmd0aCI6MTU2MCwiYnl0ZU9mZnNldCI6MTQ1NTYsInRhcmdldCI6MzQ5NjJ9LHsiYnVmZmVyIjowLCJieXRlTGVuZ3RoIjoyMTk2LCJieXRlT2Zmc2V0IjoxNjExNiwidGFyZ2V0IjozNDk2M30seyJidWZmZXIiOjAsImJ5dGVMZW5ndGgiOjU2NjQsImJ5dGVPZmZzZXQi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bABkAGwAZQBrAHIAcwBrAHMAbAByAAUABwByAAcAcwAGABEAEgAGABIACAARABgAGQARABkAEgAYAB8AIAAYACAAGQAfACYAJwAfACcAIAAmAC0ALgAmAC4AJwAtADQANQAtADUALgA0ADsAPAA0ADwANQA7AEIAQwA7AEMAPABCAEkASgBCAEoAQwBJAFAAUQBJAFEASgBQAFcAWABQAFgAUQBXAF4AXwBXAF8AWABeAGUAZgBeAGYAXwBlAGwAbQBlAG0AZgBsAHMAdABsAHQAbQBzAAcACQBzAAkAdAAIABIAEwAIABMACgASABkAGgASABoAEwAZACAAIQAZACEAGgAgACcAKAAgACgAIQAnAC4ALwAnAC8AKAAuADUANgAuADYALwA1ADwAPQA1AD0ANgA8AEMARAA8AEQAPQBDAEoASwBDAEsARABKAFEAUgBKAFIASwBRAFgAWQBRAFkAUgBYAF8AYABYAGAAWQBfAGYAZwBfAGcAYABmAG0AbgBmAG4AZwBtAHQAdQBtAHUAbgB0AAkACwB0AAsAdQAKABMAFAAKABQADAATABoAGwATABsAFAAaACEAIgAaACIAGwAhACgAKQAhACkAIgAoAC8AMAAoADAAKQAvADYANwAvADcAMAA2AD0APgA2AD4ANwA9AEQARQA9AEUAPgBEAEsATABEAEwARQBLAFIAUwBLAFMATABSAFkAWgBSAFoAUwBZAGAAYQBZAGEAWgBgAGcAaABgAGgAYQBnAG4AbwBnAG8AaABuAHUAdgBuAHYAbwB1AAsADQB1AA0AdgB9AH4AegB9AHoAeAB+AHwAdwB+AHcAewCAAIEAfgCAAH4AfQCBAH8AfACBAHwAfgCDAIQAgQCDAIEAgACEAIIAfwCEAH8AgQCGAIcAhACGAIQAgwCHAIUAggCHAIIAhACJAIoAhwCJAIcAhgCKAIgAhQCKAIUAhwCMAI0AigCMAIoAiQCNAIsAiACNAIgAigCPAJAAjQCPAI0AjACQAI4AiwCQAIsAjQCSAJMAkACSAJAAjwCTAJEAjgCTAI4AkACVAJYAkwCVAJMAkgCWAJQAkQCWAJEAkwCYAJkAlgCYAJYAlQCZAJcAlACZAJQAlgCbAJwAmQCbAJkAmACcAJoAlwCcAJcAmQCeAJ8AnACeAJwAmwCfAJ0AmgCfAJoAnAChAKIAnwChAJ8AngCiAKAAnQCiAJ0AnwCkAKUAogCkAKIAoQClAKMAoAClAKAAogCnAKgApQCnAKUApACoAKYAowCoAKMApQB5AHsAqAB5AKgApwB7AHcApgB7AKYAqAB2AA0AeQB2AHkApwAMABQAfQAMAH0AeAB8AH8AggB8AIIArQAUABsAgAAUAIAAfQAbACIAgwAbAIMAgAAiACkAhgAiAIYAgwApADAAiQApAIkAhgAwADcAjAAwAIwAiQA3AD4AjwA3AI8AjAA+AEUAkgA+AJIAjwBFAEwAlQBFAJUAkgBMAFMAmABMAJgAlQBTAFoAmwBTAJsAmABaAGEAngBaAJ4AmwBhAGgAoQBhAKEAngBoAG8ApABoAKQAoQBvAHYApwBvAKcApACRAJQArwCRAK8AqwCdAKAAsQCdALEAsACFAIgArgCFAK4ArACCAIUArACCAKwArQCgAKMApgCgAKYAsQCaAJ0AsACaALAArwCIAIsAjgCIAI4ArgCtAKoAdwCtAHcAfACsAKkAqgCsAKoArQCOAJEAqwCOAKsArgCuAKsAqQCuAKkArACUAJcAmgCUAJoArwCwAKkAqwCwAKsArwCxAKoAqQCxAKkAsACmAHcAqgCmAKoAsQCzAAEAcACzAHAAtQC5AA4AAAC5AAAAsgC0AEYAPwC0AD8AtwDCAE0ARgDCAEYAtAC1AHAAaQC1AGkAuAC2ABUADgC2AA4AuQC8ABwAFQC8ABUAtgC3AD8AOAC3ADgAugC4AGkAYgC4AGIAuwC6ADgAMQC6ADEAvQC7AGIAWwC7AFsAvgDBACMAHADBABwAvAC9ADEAKgC9ACoAvwC+AFsAVAC+AFQAwAC/ACoAIwC/ACMAwQDAAFQATQDAAE0AwgDDAMUAxgDDAMYAxADEAMYAvQDEAL0AvwDHAMkAygDHAMoAyADIAMoAvADIALwAtgDLAM0AzgDLAM4AzADMAM4AtQDMALUAuADPANEA0gDPANIA0ADQANIAvgDQAL4AwADRANMA1ADRANQA0gDSANQAuwDSALsAvgDVAM8A0ADVANAA1gDWANAAwADWAMAAwgDXAMcAyADXAMgA2ADYAMgAtgDYALYAuQDZANcA2ADZANgA2gDaANgAuQDaALkAsgDNANkA2gDNANoAzgDOANsAswDOALMAtQDcANUA1gDcANYA3QDdANYAwgDdAMIAtADeANwA3QDeAN0A3wDfAN0AtADfALQAtwDgAMMAxADgAMQA4QDhAMQAvwDhAL8AwQDiAN4A3wDiAN8A4wDjAN8AtwDjALcAugDTAMsAzADTAMwA1ADUAMwAuADUALgAuwDFAOIA4wDFAOMAxgDGAOMAugDGALoAvQDJAOAA4QDJAOEAygDKAOEAwQDKAMEAvADFAMMA4ADgAMkAxwDHANcA2QDZAM0AywDLANMA0QDRAM8A1QDVANwA3gDeAOIAxQDFAOAAxwDHANkAywDLANEA1QDVAN4AxQDFAMcAywDLANUAxQClywm+mUoWsdcuFL2lywm+mUoWsdcuFL23pfe9fhiLseWwFb23pfe9fhiLseWwFb3hptm9QFizsTejE73hptm9QFizsTejE720I569iEewsd/xA720I569iEewsd/xA71vjnK9eA67sRAl87xvjnK9eA67sRAl87zykgy9Yg3BsVSm4bzykgy9Yg3BsVSm4bwOv6G8yr/hMEQF4LwOv6G8yr/hMEQF4Lylywm+JNRiPDnnCL23pfe9EyNlPONLCr3hptm9Zf5hPDpmCL20I5696fhJPF/N87xvjnK9Shg6PPGi4Lzykgy9arQsPCJ50LwOv6G8PXUrPND3zrylywm+94/RPPmP0by3pfe967HTPO+x07zhptm9f8rQPIPK0Ly0I569Hpm6PCKZurxvjnK95u2rPOntq7zykgy99Y6fPPiOn7wOv6G8D2iePA1onrylywm+OecIPSfUYry3pfe95EsKPRkjZbzhptm9OGYIPW7+Yby0I569W83zPPP4SbxvjnK976LgPFQYOrzykgy9IHnQPHS0LLwOv6G80PfOPDh1K7ylywm+1y4UPWo6Bq+3pfe95bAVPdUtDbHhptm9N6MTPaSzYbG0I5693/EDPayZe7FvjnK9ECXzPB3rg7Hykgy9VKbhPHclirEOv6G8RAXgPHowWDGlywm+OecIPSbUYjy3pfe940sKPRYjZTzhptm9OmYIPWj+YTy0I569X83zPOv4STxvjnK98aLgPEwYOjzykgy9IXnQPGy0LDwOv6G8z/fOPD91Kzylywm++Y/RPPeP0Ty3pfe977HTPOux0zzhptm9g8rQPH/K0Dy0I569Ipm6PB6ZujxvjnK96e2rPObtqzzykgy9+I6fPPWOnzwOv6G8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ZgBeAGYAXwBlAGwAbQBlAG0AZgBsAHMAdABsAHQAbQBzAAcACQBzAAkAdAAIABIAEwAIABMACgASABkAGgASABoAEwAZACAAIQAZACEAGgAgACcAKAAgACgAIQAnAC4ALwAnAC8AKAAuADUANgAuADYALwA1ADwAPQA1AD0ANgA8AEMARAA8AEQAPQBDAEoASwBDAEsARABKAFEAUgBKAFIASwBRAFgAWQBRAFkAUgBYAF8AYABYAGAAWQBfAGYAZwBfAGcAYABmAG0AbgBmAG4AZwBtAHQAdQBtAHUAbgB0AAkACwB0AAsAdQAKABMAFAAKABQADAATABoAGwATABsAFAAaACEAIgAaACIAGwAhACgAKQAhACkAIgAoAC8AMAAoADAAKQAvADYANwAvADcAMAA2AD0APgA2AD4ANwA9AEQARQA9AEUAPgBEAEsATABEAEwARQBLAFIAUwBLAFMATABSAFkAWgBSAFoAUwBZAGAAYQBZAGEAWgBgAGcAaABgAGgAYQBnAG4AbwBnAG8AaABuAHUAdgBuAHYAbwB1AAsADQB1AA0AdgB9AH4AegB9AHoAeAB+AHwAdwB+AHcAewCAAIEAfgCAAH4AfQCBAH8AfACBAHwAfgCDAIQAgQCDAIEAgACEAIIAfwCEAH8AgQCGAIcAhACGAIQAgwCHAIUAggCHAIIAhACJAIoAhwCJAIcAhgCKAIgAhQCKAIUAhwCMAI0AigCMAIoAiQCNAIsAiACNAIgAigCPAJAAjQCPAI0AjACQAI4AiwCQAIsAjQCSAJMAkACSAJAAjwCTAJEAjgCTAI4AkACVAJYAkwCVAJMAkgCWAJQAkQCWAJEAkwCYAJkAlgCYAJYAlQCZAJcAlACZAJQAlgCbAJwAmQCbAJkAmACcAJoAlwCcAJcAmQCeAJ8AnACeAJwAmwCfAJ0AmgCfAJoAnAChAKIAnwChAJ8AngCiAKAAnQCiAJ0AnwCkAKUAogCkAKIAoQClAKMAoAClAKAAogCnAKgApQCnAKUApACoAKYAowCoAKMApQB5AHsAqAB5AKgApwB7AHcApgB7AKYAqAB2AA0AeQB2AHkApwAMABQAfQAMAH0AeAB8AH8AggB8AIIArQAUABsAgAAUAIAAfQAbACIAgwAbAIMAgAAiACkAhgAiAIYAgwApADAAiQApAIkAhgAwADcAjAAwAIwAiQA3AD4AjwA3AI8AjAA+AEUAkgA+AJIAjwBFAEwAlQBFAJUAkgBMAFMAmABMAJgAlQBTAFoAmwBTAJsAmABaAGEAngBaAJ4AmwBhAGgAoQBhAKEAngBoAG8ApABoAKQAoQBvAHYApwBvAKcApACRAJQArwCRAK8AqwCdAKAAsQCdALEAsACFAIgArgCFAK4ArACCAIUArACCAKwArQCgAKMApgCgAKYAsQCaAJ0AsACaALAArwCIAIsAjgCIAI4ArgCtAKoAdwCtAHcAfACsAKkAqgCsAKoArQCOAJEAqwCOAKsArgCuAKsAqQCuAKkArACUAJcAmgCUAJoArwCwAKkAqwCwAKsArwCxAKoAqQCxAKkAsACmAHcAqgCmAKoAsQCzAAEAcACzAHAAtQC5AA4AAAC5AAAAsgC0AEYAPwC0AD8AtwDCAE0ARgDCAEYAtAC1AHAAaQC1AGkAuAC2ABUADgC2AA4AuQC8ABwAFQC8ABUAtgC3AD8AOAC3ADgAugC4AGkAYgC4AGIAuwC6ADgAMQC6ADEAvQC7AGIAWwC7AFsAvgDBACMAHADBABwAvAC9ADEAKgC9ACoAvwC+AFsAVAC+AFQAwAC/ACoAIwC/ACMAwQDAAFQATQDAAE0AwgC9AL8AwQDBALwAtgC2ALkAsgCyALUAuAC4ALsAvgC+AMAAwgDCALQAtwC3ALoAvQC9AMEAtgC2ALIAuAC4AL4AwgDCALcAvQC9ALYAuAC4AMIAvQClywm+mUoWsdcuFL2lywm+mUoWsdcuFL23pfe9fhiLseWwFb23pfe9fhiLseWwFb3hptm9QFizsTejE73hptm9QFizsTejE720I569iEewsd/xA720I569iEewsd/xA71vjnK9eA67sRAl87xvjnK9eA67sRAl87zykgy9Yg3BsVSm4bzykgy9Yg3BsVSm4bwOv6G8yr/hMEQF4LwOv6G8yr/hMEQF4Lylywm+JNRiPDnnCL23pfe9EyNlPONLCr3hptm9Zf5hPDpmCL20I5696fhJPF/N87xvjnK9Shg6PPGi4Lzykgy9arQsPCJ50LwOv6G8PXUrPND3zrylywm+94/RPPmP0by3pfe967HTPO+x07zhptm9f8rQPIPK0Ly0I569Hpm6PCKZurxvjnK95u2rPOntq7zykgy99Y6fPPiOn7wOv6G8D2iePA1onrylywm+OecIPSfUYry3pfe95EsKPRkjZbzhptm9OGYIPW7+Yby0I569W83zPPP4SbxvjnK976LgPFQYOrzykgy9IHnQPHS0LLwOv6G80PfOPDh1K7ylywm+1y4UPWo6Bq+3pfe95bAVPdUtDbHhptm9N6MTPaSzYbG0I5693/EDPayZe7FvjnK9ECXzPB3rg7Hykgy9VKbhPHclirEOv6G8RAXgPHowWDGlywm+OecIPSbUYjy3pfe940sKPRYjZTzhptm9OmYIPWj+YTy0I569X83zPOv4STxvjnK98aLgPEwYOjzykgy9IXnQPGy0LDwOv6G8z/fOPD91Kzylywm++Y/RPPeP0Ty3pfe977HTPOux0zzhptm9g8rQPH/K0Dy0I569Ipm6PB6ZujxvjnK96e2rPObtqzzykgy9+I6fPPWOnzwOv6G8DWiePA9onjylywm+INRiPDrnCD23pfe9EyNlPORLCj3hptm9aP5hPDlmCD20I5697vhJPF3N8zxvjnK9UBg6PPGi4Dzykgy9cLQsPCJ50DwOv6G8M3UrPNL3zjylywm+a3GasNcuFD23pfe9aUUtMOWwFT3hptm9/9TlMDejEz20I569SaQWMd/xAz1vjnK9SfY3MRAl8zzykgy9IfxZMVSm4TwOv6G8EhuIsUQF4Dylywm+I9RivDnnCD23pfe9ESNlvORLCj3hptm9ZP5hvDpmCD20I5696PhJvF/N8zxvjnK9SRg6vPGi4Dzykgy9aLQsvCJ50DwOv6G8PHUrvND3zjylywm++Y/RvPeP0Ty3pfe97rHTvO2x0zzhptm9gcrQvIHK0Dy0I569IJm6vCCZujxvjnK96O2rvOftqzzykgy99o6fvPeOnzwOv6G8EWievAtonjylywm+O+cIvRrUYjy3pfe95UsKvQ4jZTzhptm9OmYIvWH+YTy0I569X83zvOj4STxvjnK98qLgvEsYOjzykgy9I3nQvGy0LDwOv6G80vfOvC91Kzylywm+1y4UvQWAAjG3pfe95bAVvcuxiDHhptm9N6MTvQMNsjG0I5693/EDvSe3sTFvjnK9ECXzvP+ctDHykgy9VKbhvPWhujEOv6G8RAXgvHr38LClywm+OOcIvSnUYry3pfe94ksKvRkjZbzhptm9OWYIvWv+Yby0I569X83zvO34SbxvjnK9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XgBdAF0AXgBlAF0AZQBkAGQAZQBsAGQAbABrAGsAbABzAGsAcwByAHIAcwAHAHIABwAFAAYACAASAAYAEgARABEAEgAZABEAGQAYABgAGQAgABgAIAAfAB8AIAAnAB8AJwAmACYAJwAuACYALgAtAC0ALgA1AC0ANQA0ADQANQA8ADQAPAA7ADsAPABDADsAQwBCAEIAQwBKAEIASgBJAEkASgBRAEkAUQBQAFAAUQBYAFAAWABXAFcAWABfAFcAXwBeAF4AXwBmAF4AZgBlAGUAZgBtAGUAbQBsAGwAbQB0AGwAdABzAHMAdAAJAHMACQAHAAgACgATAAgAEwASABIAEwAaABIAGgAZABkAGgAhABkAIQAgACAAIQAoACAAKAAnACcAKAAvACcALwAuAC4ALwA2AC4ANgA1ADUANgA9ADUAPQA8ADwAPQBEADwARABDAEMARABLAEMASwBKAEoASwBSAEoAUgBRAFEAUgBZAFEAWQBYAFgAWQBgAFgAYABfAF8AYABnAF8AZwBmAGYAZwBuAGYAbgBtAG0AbgB1AG0AdQB0AHQAdQALAHQACwAJAAoADAAUAAoAFAATABMAFAAbABMAGwAaABoAGwAiABoAIgAhACEAIgApACEAKQAoACgAKQAwACgAMAAvAC8AMAA3AC8ANwA2ADYANwA+ADYAPgA9AD0APgBFAD0ARQBEAEQARQBMAEQATABLAEsATABTAEsAUwBSAFIAUwBaAFIAWgBZAFkAWgBhAFkAYQBgAGAAYQBoAGAAaABnAGcAaABvAGcAbwBuAG4AbwB2AG4AdgB1AHUAdgANAHUADQALAHcAiACJAHcAiQB5AIgAkQCSAIgAkgCJAJEAmgCbAJEAmwCSAJoAowCkAJoApACbAKMArACtAKMArQCkAKwAtQC2AKwAtgCtALUAvgC/ALUAvwC2AL4AxwDIAL4AyAC/AMcA0ADRAMcA0QDIANAA2QDaANAA2gDRANkA4gDjANkA4wDaAOIA6wDsAOIA7ADjAOsA9AD1AOsA9QDsAPQA/QD+APQA/gD1AP0ABgEHAf0ABwH+AAYBeAB6AAYBegAHAXkAiQCKAHkAigB7AIkAkgCTAIkAkwCKAJIAmwCcAJIAnACTAJsApAClAJsApQCcAKQArQCuAKQArgClAK0AtgC3AK0AtwCuALYAvwDAALYAwAC3AL8AyADJAL8AyQDAAMgA0QDSAMgA0gDJANEA2gDbANEA2wDSANoA4wDkANoA5ADbAOMA7ADtAOMA7QDkAOwA9QD2AOwA9gDtAPUA/gD/APUA/wD2AP4ABwEIAf4ACAH/AAcBegB8AAcBfAAIAXsAigCLAHsAiwB9AIoAkwCUAIoAlACLAJMAnACdAJMAnQCUAJwApQCmAJwApgCdAKUArgCvAKUArwCmAK4AtwC4AK4AuACvALcAwADBALcAwQC4AMAAyQDKAMAAygDBAMkA0gDTAMkA0wDKANIA2wDcANIA3ADTANsA5ADlANsA5QDcAOQA7QDuAOQA7gDlAO0A9gD3AO0A9wDuAPYA/wAAAfYAAAH3AP8ACAEJAf8ACQEAAQgBfAB+AAgBfgAJAX0AiwCMAH0AjAB/AIsAlACVAIsAlQCMAJQAnQCeAJQAngCVAJ0ApgCnAJ0ApwCeAKYArwCwAKYAsACnAK8AuAC5AK8AuQCwALgAwQDCALgAwgC5AMEAygDLAMEAywDCAMoA0wDUAMoA1ADLANMA3ADdANMA3QDUANwA5QDmANwA5gDdAOUA7gDvAOUA7wDmAO4A9wD4AO4A+ADvAPcAAAEBAfcAAQH4AAABCQEKAQABCgEBAQkBfgCAAAkBgAAKAX8AjACNAH8AjQCBAIwAlQCWAIwAlgCNAJUAngCfAJUAnwCWAJ4ApwCoAJ4AqACfAKcAsACxAKcAsQCoALAAuQC6ALAAugCxALkAwgDDALkAwwC6AMIAywDMAMIAzADDAMsA1ADVAMsA1QDMANQA3QDeANQA3gDVAN0A5gDnAN0A5wDeAOYA7wDwAOYA8ADnAO8A+AD5AO8A+QDwAPgAAQECAfgAAgH5AAEBCgELAQEBCwECAQoBgACCAAoBggALAYEAjQCOAIEAjgCDAI0AlgCXAI0AlwCOAJYAnwCgAJYAoACXAJ8AqACpAJ8AqQCgAKgAsQCyAKgAsgCpALEAugC7ALEAuwCyALoAwwDEALoAxAC7AMMAzADNAMMAzQDEAMwA1QDWAMwA1gDNANUA3gDfANUA3wDWAN4A5wDoAN4A6ADfAOcA8ADxAOcA8QDoAPAA+QD6APAA+gDxAPkAAgEDAfkAAwH6AAIBCwEMAQIBDAEDAQsBggCEAAsBhAAMAYMAjgCPAIMAjwCFAI4AlwCYAI4AmACPAJcAoAChAJcAoQCYAKAAqQCqAKAAqgChAKkAsgCzAKkAswCqALIAuwC8ALIAvACzALsAxADFALsAxQC8AMQAzQDOAMQAzgDFAM0A1gDXAM0A1wDOANYA3wDgANYA4ADXAN8A6ADpAN8A6QDgAOgA8QDyAOgA8gDpAPEA+gD7APEA+wDyAPoAAwEEAfoABAH7AAMBDAENAQMBDQEEAQwBhACGAAwBhgANAZAAmQCiAJAAogAVAc8A2AATAc8AEwESAfMA/AAXAfMAFwEQAasAtAAUAasAFAERAdgA4QDqANgA6gATAQ4BhwAWAQ4BFgEXAREBDwEWAREBFgEVAcYAzwASAcYAEgEUARMBEAEPARMBDwESAeoA8wAQAeoAEAETARIBDwERARIBEQEUAbQAvQDGALQAxgAUARYBhwCQABYBkAAVAfwABQEOAfwADgEXAaIAqwARAaIAEQEVARYBDwEQARYBEAEXAR4BGQEbAR4BGwEfAR8BHAEYAR8BGAEdASEBHgEfASEBHwEiASIBHwEdASIBHQEgASQBIQEiASQBIgElASUBIgEgASUBIAEjAScBJAElAScBJQEoASgBJQEjASgBIwEmASoBJwEoASoBKAErASsBKAEmASsBJgEpAS0BKgErAS0BKwEuAS4BKwEpAS4BKQEsATABLQEuATABLgExATEBLgEsATEBLAEvATMBMAExATMBMQE0ATQBMQEvATQBLwEyATYBMwE0ATYBNAE3ATcBNAEyATcBMgE1ATkBNgE3ATkBNwE6AToBNwE1AToBNQE4ATwBOQE6ATwBOgE9AT0BOgE4AT0BOAE7AT8BPAE9AT8BPQFAAUABPQE7AUABOwE+AUIBPwFAAUIBQAFDAUMBQAE+AUMBPgFBAUUBQgFDAUUBQwFGAUYBQwFBAUYBQQFEAUgBRQFGAUgBRgFJAUkBRgFEAUkBRAFHARoBSAFJARoBSQEcARwBSQFHARwBRwEYAXYASAEaAXYAGgENAAwAGQEeAQwAHgEUAB0BTgEjAR0BIwEgARQAHgEhARQAIQEbABsAIQEkARsAJAEiACIAJAEnASIAJwEpACkAJwEqASkAKgEwADAAKgEtATAALQE3ADcALQEwATcAMAE+AD4AMAEzAT4AMwFFAEUAMwE2AUUANgFMAEwANgE5AUwAOQFTAFMAOQE8AVMAPAFaAFoAPAE/AVoAPwFhAGEAPwFCAWEAQgFoAGgAQgFFAWgARQFvAG8ARQFIAW8ASAF2ADIBTAFQATIBUAE1AT4BUQFSAT4BUgFBASYBTQFPASYBTwEpASMBTgFNASMBTQEmAUEBUgFHAUEBRwFEATsBUAFRATsBUQE+ASkBTwEvASkBLwEsAU4BHQEYAU4BGAFLAU0BTgFLAU0BSwFKAS8BTwFMAS8BTAEyAU8BTQFKAU8BSgFMATUBUAE7ATUBOwE4AVEBUAFMAVEBTAFKAVIBUQFKAVIBSgFLAUcBUgFLAUcBSwEYAVQBVQFWAVQBVgFTAVgBVAFTAVgBUwFXAVoBWAFXAVoBVwFZAVwBWgFZAVwBWQFbAV4BXAFbAV4BWwFdAWABXgFdAWABXQFfAWIBYAFfAWIBXwFhAWQBYgFhAWQBYQFjAWYBZAFjAWYBYwFlAWgBZgFlAWgBZQFnAWoBaAFnAWoBZwFpAWwBagFpAWwBaQFrAW4BbAFrAW4BawFtAXABbgFtAXABbQFvAXIBcAFvAXIBbwFxAVUBcgFxAVUBcQFWAXQBdgF3AXQBdwFzAXkBdAFzAXkBcwF4AXsBeQF4AXsBeAF6AX0BewF6AX0BegF8AX8BfQF8AX8BfAF+AYEBfwF+AYEBfgGAAYMBgQGAAYMBgAGCAYUBgwGCAYUBggGEAYcBhQGEAYcBhAGGAYkBhwGGAYkBhgGIAYsBiQGIAYsBiAGKAY0BiwGKAY0BigGMAY8BjQGMAY8BjAGOAZEBjwGOAZEBjgGQAZMBkQGQAZMBkAGSAXYBkwGSAXYBkgF3AVQBWAF4AVQBeAFzAVUBVAFzAVUBcwF3AXIBVQF3AXIBdwGSAVgBWgF6AVgBegF4AVoBXAF8AVoBfAF6AVwBXgF+AVwBfgF8AV4BYAGAAV4BgAF+AWABYgGCAWABggGAAWIBZAGEAWIBhAGCAWQBZgGGAWQBhgGEAWYBaAGIAWYBiAGGAWgBagGKAWgBigGIAWoBbAGMAWoBjAGKAWwBbgGOAWwBjgGMAW4BcAGQAW4BkAGOAXABcgGSAXABkgGQAYgAdwB1AYgAdQF0AZEAiAB0AZEAdAF5AXgABgGTAXgAkwF2AZoAkQB5AZoAeQF7AaMAmgB7AaMAewF9AawAowB9AawAfQF/AbUArAB/AbUAfwGBAb4AtQCBAb4AgQGDAccAvgCDAccAgwGFAdAAxwCFAdAAhQGHAdkA0ACHAdkAhwGJAeIA2QCJAeIAiQGLAesA4gCLAesAiwGNAfQA6wCNAfQAjQGPAf0A9ACPAf0AjwGRAQYB/QCRAQYBkQGTAZUBlgGYAZUBmAGUAZsBlQGUAZsBlAGaAZ0BmwGaAZ0BmgGcAZ8BnQGcAZ8BnAGeAaEBnwGeAaEBngGgAaMBoQGgAaMBoAGiAaUBowGiAaUBogGkAacBpQGkAacBpAGmAakBpwGmAakBpgGoAasBqQGoAasBqAGqAa0BqwGqAa0BqgGsAa8BrQGsAa8BrAGuAbEBrwGuAbEBrgGwAbMBsQGwAbMBsAGyAbUBswGyAbUBsgG0AZcBtQG0AZcBtAGZAYcAlwGVAYcAlQGQAIUAjwCUAYUAlAGYAZAAlQGbAZAAmwGZAI8AmACaAY8AmgGUAQ0BhgCZAQ0BmQG0AQ4BtQGXAQ4BlwGHAJkAmwGdAZkAnQGiAJgAoQCcAZgAnAGaAaIAnQGfAaIAnwGrAKEAqgCeAaEAngGcAasAnwGhAasAoQG0AKoAswCgAaoAoAGeAbQAoQGjAbQAowG9ALMAvACiAbMAogGgAb0AowGlAb0ApQHGALwAxQCkAbwApAGiAcYApQGnAcYApwHPAMUAzgCmAcUApgGkAc8ApwGpAc8AqQHYAM4A1wCoAc4AqAGmAdgAqQGrAdgAqwHhANcA4ACqAdcAqgGoAeEAqwGtAeEArQHqAOAA6QCsAeAArAGqAeoArQGvAeoArwHzAOkA8gCuAekArgGsAfMArwGxAfMAsQH8APIA+wCwAfIAsAGuAfwAsQGzAfwAswEFAfsABAGyAfsAsgGwAQUBswG1AQUBtQEOAQQBDQG0AQQBtAGyAc0B0AHRAc0B0QHMAcsBvgG/AcsBvwHKAcMBvAG9AcMBvQHCAdMBzgHPAdMBzwHSAc4ByAHJAc4ByQHPAdcB0wHSAdcB0gHWAb4BxAHFAb4BxQG/AcQBtgG4AcQBuAHFAbwBuQG3AbwBtwG9AbsB1wHWAbsB1gG6AcEBuwG6AcEBugHAAdAB1AHVAdAB1QHRAcABxgHHAcABxwHBAcgBwwHCAcgBwgHJAcYBzQHMAcYBzAHHAdQBywHKAdQBygHVAVMBVgG2AVMBtgHEAbkBvAFwALkBcAABAMUBuAEAAMUBAAAOAFYBcQG9AVYBvQG3AWcBZQG6AWcBugHWAbsBwQE/ALsBPwBGANcBuwFGANcBRgBNAGUBYwHAAWUBwAG6AXEBbwHCAXEBwgG9AbwBwwFpALwBaQBwAFkBVwG+AVkBvgHLAb8BxQEOAL8BDgAVAMoBvwEVAMoBFQAcAFcBUwHEAVcBxAG+AcEBxwE4AMEBOAA/AGMBYQHGAWMBxgHAAcMByAFiAMMBYgBpAG8BbQHJAW8ByQHCAccBzAExAMcBMQA4AGEBXwHNAWEBzQHGAW0BawHPAW0BzwHJAcgBzgFbAMgBWwBiAFsBWQHLAVsBywHUAdUBygEcANUBHAAjAF8BXQHQAV8B0AHNAcwB0QEqAMwBKgAxAGsBaQHSAWsB0gHPAc4B0wFUAM4BVABbANEB1QEjANEBIwAqAF0BWwHUAV0B1AHQAdMB1wFNANMBTQBUAGkBZwHWAWkB1gHSAQ==");var ym={pint:gm},xm=new Map,Mm=new Map;function Rv(r){let e=ym[r];return e?new Promise(t=>{let n=e.buffer.slice(e.byteOffset,e.byteOffset+e.byteLength);new dc().parse(n,"",i=>{try{t(Pv(i.scene,r))}catch(s){console.warn(`model '${r}': normalize failed \u2014 keeping procedural glass`,s),t(null)}},i=>{console.warn(`model '${r}': parse failed \u2014 keeping procedural glass`,i),t(null)})}):Promise.resolve(null)}var Cv=/inside[\s_.-]*round/i,Iv=/\binside\b|liquid|beer|fill|drink/i;function Pv(r,e){r.updateWorldMatrix(!0,!0);let t=[],n=[],i=[];if(r.traverse(p=>{if(!p.isMesh||!p.geometry)return;let f=p.geometry.index?p.geometry.toNonIndexed():p.geometry.clone();f.applyMatrix4(p.matrixWorld);for(let m of Object.keys(f.attributes))m!=="position"&&m!=="normal"&&f.deleteAttribute(m);let g=`${p.name} ${p.parent&&p.parent.name||""}`;Cv.test(g)?i.push(f):Iv.test(g)?n.push(f):t.push(f)}),!t.length)return console.warn(`model '${e}': no meshes inside \u2014 keeping procedural glass`),null;let s=t.length===1?t[0]:Bu(t,!1);if(!s)return console.warn(`model '${e}': merge failed \u2014 keeping procedural glass`),null;s.attributes.normal||s.computeVertexNormals();let a=p=>{if(!p.length)return null;let f=p.length===1?p[0]:Bu(p,!1);return f&&!f.attributes.normal&&f.computeVertexNormals(),f},o=a(n),l=a(i);s.computeBoundingBox();let c=new b;s.boundingBox.getSize(c),c.y<Math.max(c.x,c.z)*.8&&(console.warn(`model '${e}': lying on its side (bbox ${c.x.toFixed(2)}\xD7${c.y.toFixed(2)}\xD7${c.z.toFixed(2)}) \u2014 auto-standing it up; re-export with rotation applied`),s.applyMatrix4(new Ne().makeRotationZ(c.x>=c.z?Math.PI/2:0)),c.z>c.x&&s.applyMatrix4(new Ne().makeRotationX(-Math.PI/2)),s.computeBoundingBox(),s.boundingBox.getSize(c));let h=new b;s.boundingBox.getCenter(h);let u=s.boundingBox.min.y,d=s.boundingBox.max.y-u||1;return s.translate(-h.x,-u,-h.z),s.computeBoundingBox(),o?(o.translate(-h.x,-u,-h.z),o.userData.keepForever=!0,s.userData.liquidGeo=o,s.userData.innerProfile=vm(o,{solid:!0,height:d})):s.userData.innerProfile=vm(s,{height:d}),l&&(l.translate(-h.x,-u,-h.z),l.userData.keepForever=!0,s.userData.fullGeo=l),s.userData.keepForever=!0,s}function vm(r,{solid:e=!1,height:t}){let n=r.attributes.position;r.computeBoundingBox();let i=t||r.boundingBox.max.y-r.boundingBox.min.y||1,s=e?r.boundingBox.min.y:0,a=28,o=new Float64Array(a),l=new Float64Array(a).fill(1/0),c=new Float64Array(n.count),h=new Int32Array(n.count);for(let f=0;f<n.count;f++){let g=n.getX(f),m=n.getY(f),v=n.getZ(f),_=Math.hypot(g,v),y=Math.min(a-1,Math.max(0,Math.floor((m-s)/i*a)));c[f]=_,h[f]=y,_>o[y]&&(o[y]=_)}if(!e)for(let f=0;f<n.count;f++){let g=h[f];c[f]>=o[g]*.55&&c[f]<l[g]&&(l[g]=c[f])}let u=e?o:l,d=new Array(a),p=0;for(let f=0;f<a;f++)Number.isFinite(u[f])&&u[f]>0&&(p=u[f]),d[f]=p;for(let f=a-1;f>=0;f--)d[f]===0&&(d[f]=d[f+1]||0);return{bins:a,rs:d.map(f=>f/i)}}for(let r of Object.keys(ym)){let e=Rv(r);xm.set(r,e),e.then(t=>Mm.set(r,t))}var _m=new Map;function md(r,e){let t=Mm.get(r);if(!t)return null;let n=`${r}@${e.toFixed(3)}`,i=_m.get(n);if(!i){i=t.clone();let s=t.boundingBox.max.y-t.boundingBox.min.y||1,a=e/s;i.scale(a,a,a),i.computeBoundingBox(),i.userData={...t.userData,keepForever:!0};for(let o of["liquidGeo","fullGeo"]){if(!t.userData[o])continue;let l=t.userData[o].clone();l.scale(a,a,a),l.computeBoundingBox(),l.userData={keepForever:!0},i.userData[o]=l}_m.set(n,i)}return i}function Sm(r){return xm.get(r)||Promise.resolve(null)}var Lv=[15778398,16174188,14856012],Dv=[13732432,12876866,14523492],Nv=[16777215,15856113,15329769],fc=[16777215,16184042,15724527],mc={b5:{n:"5",bg:"#bcc0c5",dk:"#565b61",band:"#dfe2e6"},b10:{n:"10",bg:"#d89b94",dk:"#8a4a44",band:"#eecfcb"},b20:{n:"20",bg:"#92aed6",dk:"#40608c",band:"#d3e0f0"},b50:{n:"50",bg:"#e0a95e",dk:"#8f6222",band:"#f2ddb4"}};function gd(r,e){let[t,n]=ac(128,128),i=n.createRadialGradient(50,46,10,64,64,86);if(e?(i.addColorStop(0,"#eef0f3"),i.addColorStop(.72,"#d6dade"),i.addColorStop(1,"#a9afb7")):(i.addColorStop(0,"#ffffff"),i.addColorStop(.72,"#efefef"),i.addColorStop(1,"#c8c8c8")),n.fillStyle=i,n.fillRect(0,0,128,128),e){let s=n.createRadialGradient(56,54,6,64,64,40);s.addColorStop(0,"#f4d98c"),s.addColorStop(.8,"#e2b04f"),s.addColorStop(1,"#bb8d33"),n.fillStyle=s,n.beginPath(),n.arc(64,64,38,0,7),n.fill(),n.strokeStyle="rgba(96,82,48,0.5)",n.lineWidth=2,n.beginPath(),n.arc(64,64,38,0,7),n.stroke()}n.strokeStyle="rgba(84,84,88,0.5)",n.lineWidth=4,n.beginPath(),n.arc(64,64,58,0,7),n.stroke(),n.fillStyle="rgba(88,88,92,0.5)";for(let s=0;s<12;s++){let a=s/12*Math.PI*2;n.beginPath(),n.arc(64+Math.cos(a)*49,64+Math.sin(a)*49,2.6,0,7),n.fill()}return n.font="800 46px Georgia, serif",n.textAlign="center",n.textBaseline="middle",n.fillStyle="rgba(255,255,255,0.5)",n.fillText(r,65.5,67.5),n.fillStyle=e?"rgba(80,60,22,0.72)":"rgba(70,70,72,0.6)",n.fillText(r,64,66),oc(t)}function gc(r){let[e,t]=ac(256,128);return t.fillStyle=r.bg,t.fillRect(0,0,256,128),t.fillStyle=r.band,t.fillRect(150,8,62,112),t.strokeStyle=r.dk,t.globalAlpha=.55,t.lineWidth=3,t.strokeRect(7,7,242,114),t.globalAlpha=.35,t.lineWidth=1.5,t.strokeRect(13,13,230,102),t.globalAlpha=.5,t.lineWidth=4,t.beginPath(),t.moveTo(42,102),t.lineTo(42,62),t.arc(70,62,28,Math.PI,0),t.lineTo(98,102),t.stroke(),t.globalAlpha=.3,t.lineWidth=2.5,t.beginPath(),t.moveTo(52,102),t.lineTo(52,64),t.arc(70,64,18,Math.PI,0),t.lineTo(88,102),t.stroke(),t.globalAlpha=1,t.fillStyle=r.dk,t.textAlign="center",t.textBaseline="middle",t.font="900 46px Georgia, serif",t.fillText(r.n,222,94),t.font="900 26px Georgia, serif",t.fillText(r.n,28,27),oc(e)}function Uv(r){let e=new Mn(r.billW,r.billH,12,5),t=e.attributes.position;for(let n=0;n<t.count;n++){let i=t.getX(n),s=t.getY(n),a=Math.sin(i*91.7+s*57.3)*43758.5453,o=.02*Math.sin(i*12)+.016*Math.sin(s*16+i*6)+(a-Math.floor(a)-.5)*.014;t.setZ(n,o)}return e.computeVertexNormals(),e}function bm(r){return{BUCKETS:[{key:"gold",kind:"coin",value:.5,map:gd("50",!1),side:14606046,tints:Lv,scale:[.88,.97]},{key:"copper",kind:"coin",value:.05,map:gd("5",!1),side:14606046,tints:Dv,scale:[.78,.86]},{key:"bi",kind:"coin",value:2,map:gd("2",!0),side:14080734,tints:Nv,scale:[.98,1.06]},{key:"b5",kind:"bill",value:5,map:gc(mc.b5),tints:fc},{key:"b10",kind:"bill",value:10,map:gc(mc.b10),tints:fc},{key:"b20",kind:"bill",value:20,map:gc(mc.b20),tints:fc},{key:"b50",kind:"bill",value:50,map:gc(mc.b50),tints:fc}],billGeo:Uv(r)}}function Tm(r){let e={ready:!1};function t(){let a=(o,l)=>new zt({depthTest:!1,depthWrite:!1,blending:Oi,uniforms:l,vertexShader:"varying vec2 vUv; void main() { vUv = uv; gl_Position = vec4(position.xy, 0.0, 1.0); }",fragmentShader:o});e.rtScene=new kn(2,2,{samples:4}),e.rtA=new kn(2,2),e.rtB=new kn(2,2),e.bright=a(`varying vec2 vUv; uniform sampler2D tex;
      void main() {
        vec3 c = texture2D(tex, vUv).rgb;
        float l = dot(c, vec3(0.299, 0.587, 0.114));
        gl_FragColor = vec4(c * smoothstep(0.68, 0.98, l), 1.0);
      }`,{tex:{value:null}}),e.blur=a(`varying vec2 vUv; uniform sampler2D tex; uniform vec2 uDir;
      void main() {
        vec3 s = texture2D(tex, vUv).rgb * 0.227027;
        vec2 o1 = uDir * 1.3846, o2 = uDir * 3.2308;
        s += (texture2D(tex, vUv + o1).rgb + texture2D(tex, vUv - o1).rgb) * 0.316216;
        s += (texture2D(tex, vUv + o2).rgb + texture2D(tex, vUv - o2).rgb) * 0.070270;
        gl_FragColor = vec4(s, 1.0);
      }`,{tex:{value:null},uDir:{value:new ue}}),e.comp=a(`varying vec2 vUv;
      uniform sampler2D tScene; uniform sampler2D tBloom; uniform float uStr;
      void main() {
        vec3 c = texture2D(tScene, vUv).rgb + texture2D(tBloom, vUv).rgb * uStr;
        gl_FragColor = vec4(pow(c, vec3(0.4545)), 1.0);
      }`,{tScene:{value:null},tBloom:{value:null},uStr:{value:.45}}),e.quad=new Ce(new Mn(2,2),e.bright),e.scene=new Rr,e.scene.add(e.quad),e.cam=new cr(-1,1,1,-1,0,1),e.ready=!0}function n(){if(!e.ready)return;let a=r.getDrawingBufferSize(new ue);e.rtScene.setSize(a.x,a.y),e.rtA.setSize(Math.max(2,a.x>>1),Math.max(2,a.y>>1)),e.rtB.setSize(Math.max(2,a.x>>1),Math.max(2,a.y>>1))}function i(a,o){e.quad.material=a,r.setRenderTarget(o),r.render(e.scene,e.cam)}function s(a,o){e.ready||(t(),n()),r.setRenderTarget(e.rtScene),r.render(a,o),e.bright.uniforms.tex.value=e.rtScene.texture,i(e.bright,e.rtA);let l=1/e.rtA.width,c=1/e.rtA.height;for(let h=1;h<=2;h++)e.blur.uniforms.tex.value=e.rtA.texture,e.blur.uniforms.uDir.value.set(l*h,0),i(e.blur,e.rtB),e.blur.uniforms.tex.value=e.rtB.texture,e.blur.uniforms.uDir.value.set(0,c*h),i(e.blur,e.rtA);e.comp.uniforms.tScene.value=e.rtScene.texture,e.comp.uniforms.tBloom.value=e.rtA.texture,i(e.comp,null)}return{render:s,resize:n}}var Ur={coinR:.105,billW:.5,billH:.26,billRatio:.1,gravity:14,dprMax:1.75};function Em(r){let{host:e,emit:t}=r,n=r.config||{},i=!!r.reduced,s=Ct(20260703),a=Dr.find(A=>A.key===n.theme)||Dr[0];ta(a);let o=a.confetti.map(Ru),l=sc();l.setCoins(!!n.sound),l.setFanfare(!!n.tipSound);let c=uc.find(A=>A.key===n.vessel)||uc.find(A=>A.key===im),h=Nu(c),u=hc.find(A=>A.key===n.scene)||hc[0],d=!!n.notes,p=uo(n.drink||lm).key,f={top:0,bottom:0,...n.insets||{}},g=null,m=0,v=0,_=null,y=Math.max(0,Math.floor(r.state&&r.state.bankedJars||0)),M=0,E=-1;function R(A=h){return A.fillMode==="liquid"?100:200}function O(A){return tn.clamp(+A||0,0,1)*R()}function H(A){a=A,ta(A),$(),o=A.confetti.map(Ru)}function N(A){return A==="theme"?Kf(a):A}function $(){let A=N(u.beamColor);if(Ve&&Ve.uniforms.uColor.value.set(A[0],A[1],A[2]),tt){let D=N(u.dustColor);tt.uniforms.uColor.value.set(D[0],D[1],D[2])}Ue&&Qe(),re()}let B=new ic({antialias:!0,alpha:!0,powerPreference:"high-performance"});B.setPixelRatio(Math.min(devicePixelRatio||1,Ur.dprMax)),B.toneMapping=Hl,B.toneMappingExposure=1.06,e.appendChild(B.domElement);let U=new Rr,te=new Kt(36,1,.1,50),j=new b(0,1.55,0);function Q(A){let D=new Rr,G=document.createElement("canvas");G.width=4,G.height=256;let ae=G.getContext("2d"),pe=ae.createLinearGradient(0,256,0,0);pe.addColorStop(0,A[0]),pe.addColorStop(.45,A[1]),pe.addColorStop(.8,A[2]),pe.addColorStop(1,A[3]),ae.fillStyle=pe,ae.fillRect(0,0,4,256);let le=new ar(G);le.colorSpace=Nt,D.add(new Ce(new _i(20,16,12),new Lt({map:le,side:en})));let Le=(et,xt,Et,Jt,qt,an,wt)=>{let Pt=new Ce(new Mn(Et,Jt),new Lt({color:new we(et).multiplyScalar(xt),side:Ot}));Pt.position.set(qt,an,wt),Pt.lookAt(0,0,0),D.add(Pt)};Le(16773853,12,7,4,0,8,0),Le(16775406,7,4,1.4,2.5,4,6),Le(13623551,4,3,7,-8,2,2),Le(16765160,3.5,3,7,8,1,-2),Le(3355460,1.5,14,14,0,-6,0);let ve=new Qs(B),ze=ve.fromScene(D,0).texture;return ve.dispose(),ze}U.environment=Q(u.dome);let J=null,fe=null;function re(){J||(J=document.createElement("canvas"),J.width=J.height=512,fe=new ar(J),fe.colorSpace=Nt);let A=J.getContext("2d");if(typeof u.bg=="function")u.bg(A);else{let D=u.bg==="theme"?[a.bg1,"#14101f",a.bg0]:u.bg,G=A.createRadialGradient(256,118,30,256,180,520);G.addColorStop(0,D[0]),G.addColorStop(.52,D[1]),G.addColorStop(1,D[2]),A.fillStyle=G,A.fillRect(0,0,512,512)}fe.needsUpdate=!0,U.background=fe}re();let xe=new $a(u.hemi[0],u.hemi[1],u.hemi[2]);U.add(xe);let Ie=new Lr(u.keyL[0],u.keyL[1]);Ie.position.set(3,6,2.5),U.add(Ie);let Re=new Lr(u.rimL[0],u.rimL[1]);Re.position.set(-3,3.5,-4),U.add(Re);function De(){U.environment&&U.environment.dispose(),U.environment=Q(u.dome),xe.color.setHex(u.hemi[0]),xe.groundColor.setHex(u.hemi[1]),xe.intensity=u.hemi[2],Ie.color.setHex(u.keyL[0]),Ie.intensity=u.keyL[1],Re.color.setHex(u.rimL[0]),Re.intensity=u.rimL[1],$()}function he(A,D,G=!1){let ae=new Ce(A,new qe({color:12573160,roughness:.06,metalness:0,transparent:!0,opacity:G?.028:.055,side:en,depthWrite:!1,envMapIntensity:(G?.3:.5)*D}));ae.renderOrder=1;let pe=new Ce(A,new qe({color:14479096,roughness:.05,metalness:0,transparent:!0,opacity:G?.045:.09,side:Qn,depthWrite:!1,envMapIntensity:(G?.9:1.55)*D}));return pe.renderOrder=5,[ae,pe]}let oe=[];function ie(){for(let ae of oe)U.remove(ae),ae.geometry.userData.keepForever||ae.geometry.dispose(),ae.material.dispose();g&&(ct(g.group),g=null);let A=u.glassEnv,D=h.model?md(h.model,h.topY):null,G=D||new Jn(Uu(h),48);if(oe=he(G,A,!!D),U.add(...oe),h.handle){let ae=Ge(A);oe.push(...ae),U.add(...ae)}if(h.model&&!D){let ae=h.key;Sm(h.model).then(()=>{c.key===ae&&(ie(),de())})}h.fillMode==="liquid"&&(D&&sm(h,D.userData.innerProfile),g=cm(h,uo(p),A,{reduced:i,liquidGeo:D&&D.userData.liquidGeo,foamGeo:D&&D.userData.fullGeo}),g.setLevel(m),U.add(g.group))}function Ge(A){let D=h.topY*.3,G=2.8,ae=new or(D,.042,12,32,G),pe=(ve,ze,et,xt)=>{let Et=new Ce(ae,new qe({color:ze,roughness:.05,metalness:0,transparent:!0,opacity:et,side:ve,depthWrite:!1,envMapIntensity:xt*A}));return Et.position.set(h.R-D*Math.cos(G/2)-.02,h.topY*.5,0),Et.rotation.z=-G/2,Et},le=pe(en,12573160,.07,.5);le.renderOrder=1;let Le=pe(Qn,14479096,.16,1.55);return Le.renderOrder=5,[le,Le]}function $e(A,D,G){let ae=Ct(9);A.fillStyle="#4a350f",A.fillRect(0,0,D,G);let pe=["#b98c33","#a87e2e","#93702a","#9c6432","#a9adb3","#c29b3f"];for(let le=0;le<150;le++){let Le=ae()*D,ve=ae()*G,ze=10+ae()*10;A.fillStyle=pe[ae()*pe.length|0],A.beginPath(),A.arc(Le,ve,ze,0,7),A.fill(),A.strokeStyle="rgba(40,24,4,0.7)",A.lineWidth=2.5,A.stroke(),A.fillStyle="rgba(255,236,190,0.16)",A.beginPath(),A.arc(Le-ze*.3,ve-ze*.3,ze*.4,0,7),A.fill()}}function w(){let A=u.glassEnv,D=(wt,Pt,Ft,on)=>({geo:wt,mat:Pt,local:Ft,renderOrder:on}),G=new Ne,ae=h.model?md(h.model,h.topY):null,pe=ae||new Jn(Uu(h),32),le=!!ae,Le=new qe({color:12573160,roughness:.06,metalness:0,transparent:!0,opacity:le?.028:.055,side:en,depthWrite:!1,envMapIntensity:(le?.3:.5)*A}),ve=new qe({color:14479096,roughness:.05,metalness:0,transparent:!0,opacity:le?.045:.09,side:Qn,depthWrite:!1,envMapIntensity:(le?.9:1.55)*A}),ze,et,xt=null,Et=null;if(h.fillMode==="liquid"){let wt=uo(p),Pt=ae&&ae.userData.fullGeo;if(Pt)ze=Pt;else{let vt=[new ue(.001,.03)];for(let Vt=0;Vt<=16;Vt++){let Cn=.03+(h.fillTop-.03)*(Vt/16);vt.push(new ue(Math.max(.01,h.rIn(Cn)-.01),Cn))}vt.push(new ue(.001,h.fillTop)),ze=new Jn(vt,24)}et=new qe({color:new we(wt.body.deep).lerp(new we(wt.body.top),.55),roughness:.55,metalness:0,envMapIntensity:.35*A,emissive:new we(wt.body.top),emissiveIntensity:.12});let Ft=Pt?Pt.boundingBox.max.y-h.topY*.015:h.fillTop,on=Math.max(.05,h.topY*wt.foam.h*.8),Rn=Math.max(.02,h.rIn(Math.min(Ft,h.fillTop))-.008),Ei=[],bt=(vt,Vt)=>Ei.push(new ue(Math.max(.001,vt),Vt));bt(Rn*.96,Ft),bt(Rn,Ft+on*.3),bt(Rn*.85,Ft+on*.8),bt(Rn*.5,Ft+on*.97),bt(.001,Ft+on),xt=new Jn(Ei,24),Et=new qe({color:wt.foam.color,roughness:.92,metalness:0,envMapIntensity:.2*A})}else{let wt=[new ue(.001,.03)];for(let on=0;on<=12;on++){let Rn=.03+(h.fillTop-.03)*(on/12);wt.push(new ue(Math.max(.01,h.rIn(Rn)-.012),Rn))}let Pt=Math.max(.02,h.rIn(h.fillTop)-.012);wt.push(new ue(Pt*.66,h.fillTop+Pt*.08)),wt.push(new ue(.001,h.fillTop+Pt*.12));let Ft=Wt(256,256,$e);Ft.wrapS=Ft.wrapT=Fn,Ft.repeat.set(3,Math.max(1,Math.round(h.fillTop*1.2))),ze=new Jn(wt,24),et=new qe({map:Ft,color:13608274,roughness:.5,metalness:.42,envMapIntensity:.45})}let Jt=new Lt({map:Wt(64,64,wt=>{let Pt=wt.createRadialGradient(32,32,4,32,32,31);Pt.addColorStop(0,"rgba(0,0,10,0.5)"),Pt.addColorStop(1,"rgba(0,0,10,0)"),wt.fillStyle=Pt,wt.fillRect(0,0,64,64)}),transparent:!0,depthWrite:!1}),qt=new Ne().makeRotationX(-Math.PI/2).setPosition(0,.015,0),an=[D(new Mn(h.R*2.9,h.R*2.9),Jt,qt,0),D(ze,et,G,0),D(pe,Le,G,1),D(pe,ve,G,5)];if(xt&&an.push(D(xt,Et,G,0)),h.handle){let wt=h.topY*.3,Pt=2.8,Ft=new or(wt,.042,12,32,Pt),on=new Ne().makeRotationZ(-Pt/2).setPosition(h.R-wt*Math.cos(Pt/2)-.02,h.topY*.5,0),Rn=new qe({color:12573160,roughness:.05,metalness:0,transparent:!0,opacity:.07,side:en,depthWrite:!1,envMapIntensity:.5*A}),Ei=new qe({color:14479096,roughness:.05,metalness:0,transparent:!0,opacity:.16,side:Qn,depthWrite:!1,envMapIntensity:1.55*A});an.push(D(Ft,Rn,on,1),D(Ft,Ei,on,5))}return an}function T(A=.85){let D=new Gt;K=K||w();for(let G of K){let ae=new Ce(G.geo,G.mat);ae.renderOrder=G.renderOrder,ae.matrixAutoUpdate=!1,ae.matrix.copy(G.local),D.add(ae)}return D.scale.setScalar(A),D}let W=Ou(8),F=.85,S=-.02;function C(){let A=u.archY!==void 0?u.archY:-.02;return Math.max(.4,S-A+.06)}function z(A){let D=Fu(Math.max(1,A)).length;return am(A,{dx:h.R*2*F+.22,dy:h.topY*F*.98,y0:S,z:-(Math.max(7,h.R*2+5.2)+D*.4)})}function L(A){return F*Math.pow(.96,A.row)}let ee=null,V=null,K=null;function de(A){ee&&ct(ee),V=null,ee=new Gt,K=null;let D=Math.min(W,y);if(D>0){K=w();let G=z(D),ae=new Ne,pe=new kt,le=new pn,Le=new b,ve=new b;for(let ze of K){let et=new Zn(ze.geo,ze.mat,D);et.renderOrder=ze.renderOrder,et.frustumCulled=!1;for(let xt=0;xt<D;xt++){if(xt===A)ae.makeScale(0,0,0);else{let Et=G[xt],Jt=L(Et);pe.setFromEuler(le.set(0,xt*1.7%(Math.PI*2),0)),ae.compose(Le.set(Et.x,Et.y,Et.z),pe,ve.set(Jt,Jt,Jt)),ae.multiply(ze.local)}et.setMatrixAt(xt,ae)}et.instanceMatrix.needsUpdate=!0,ee.add(et)}ee.add(me(G))}U.add(ee)}function Me(A,D,G){let ae=Ct(31);A.fillStyle="#5d4226",A.fillRect(0,0,D,G);let pe=5;for(let le=0;le<pe;le++){let Le=le/pe*G;A.fillStyle=`rgba(${70+ae()*26|0},${48+ae()*18|0},${26+ae()*10|0},0.55)`,A.fillRect(0,Le+1,D,G/pe-2),A.strokeStyle="rgba(24,14,6,0.8)",A.lineWidth=2,A.strokeRect(-2,Le,D+4,G/pe),A.strokeStyle="rgba(30,18,8,0.25)",A.lineWidth=1;for(let ve=0;ve<7;ve++){let ze=Le+3+ae()*(G/pe-6);A.beginPath(),A.moveTo(0,ze),A.bezierCurveTo(D*.3,ze+(ae()-.5)*4,D*.7,ze+(ae()-.5)*4,D,ze),A.stroke()}}}function me(A){let D=1/0,G=-1/0,ae=0,pe=0;for(let an of A)an.row===0&&(D=Math.min(D,an.x),G=Math.max(G,an.x),ae=an.y,pe=an.z);let le=new Gt,Le=G-D+h.R*2.7,ve=h.R*2.9,ze=(D+G)/2,et=.14,xt=Wt(256,128,Me),Et=new Ce(new cn(Le,et,ve),new qe({map:xt,color:12163704,roughness:.9,metalness:0,envMapIntensity:.22}));Et.position.set(ze,ae-et/2,pe),le.add(Et);let Jt=u.archY!==void 0?u.archY:-.02,qt=ae-et-Jt;if(qt>.25){let an=new qe({color:4863264,roughness:.85,metalness:0,envMapIntensity:.18}),wt=new Rt(.07,.09,qt,10),Pt=Math.max(.16,Le/2-.3),Ft=Math.max(.14,ve/2-.24);for(let[on,Rn]of[[-1,-1],[1,-1],[-1,1],[1,1]]){let Ei=new Ce(wt,an);Ei.position.set(ze+on*Pt,Jt+qt/2,pe+Rn*Ft),le.add(Ei)}}return le}let Ee=null,Ue=null,Fe=null;function Qe(){let A=u.poolColor==="theme"?a.beam:u.poolColor,D=Ee.getContext("2d");if(D.clearRect(0,0,256,256),u.beamInt>0){let ae=D.createRadialGradient(128,128,10,128,128,126);ae.addColorStop(0,`rgba(${A},0.30)`),ae.addColorStop(.55,`rgba(${A},0.10)`),ae.addColorStop(1,`rgba(${A},0)`),D.fillStyle=ae,D.fillRect(0,0,256,256)}let G=D.createRadialGradient(128,128,8,128,128,52);G.addColorStop(0,"rgba(0,0,12,0.55)"),G.addColorStop(1,"rgba(0,0,12,0)"),D.fillStyle=G,D.fillRect(0,0,256,256),Ue.needsUpdate=!0}function ct(A){U.remove(A),A.traverse(D=>{if(D.isInstancedMesh&&D.dispose(),D.geometry&&!D.geometry.userData.keepForever&&D.geometry.dispose(),D.material)for(let G of Array.isArray(D.material)?D.material:[D.material])G.map&&G.map.dispose(),G.bumpMap&&G.bumpMap!==G.map&&G.bumpMap.dispose(),G.dispose()})}let rt=null;function be(){rt&&ct(rt),rt=new Gt,u.build(rt,h),U.add(rt),de(),Fe||(Ee=document.createElement("canvas"),Ee.width=Ee.height=256,Ue=new ar(Ee),Qe(),Fe=new Ce(new Mn(3.4,3.4),new Lt({map:Ue,transparent:!0,depthWrite:!1})),Fe.rotation.x=-Math.PI/2,Fe.position.y=.012,U.add(Fe)),Fe.scale.setScalar(Math.max(.55,(h.R+1)/1.85)),Xe&&(Xe.visible=u.beamInt>0),Je&&(Je.visible=u.beamInt>0)}let Ve=null,Xe=null;function Xt(){let A=h.topY+2.1,D=new Rt(Math.max(.3,h.mouthR+.25),tn.clamp(h.R*2.4,1.5,3.2),A,40,1,!0);Xe?(Xe.geometry.dispose(),Xe.geometry=D):(Xe=new Ce(D,Ve),Xe.frustumCulled=!1,U.add(Xe)),Xe.position.y=A/2+.05,Xe.visible=u.beamInt>0}function Be(){let A=N(u.beamColor);Ve=new zt({transparent:!0,depthWrite:!1,blending:ei,side:Ot,uniforms:{uInt:{value:u.beamInt},uColor:{value:new b(A[0],A[1],A[2])}},vertexShader:Cu,fragmentShader:Iu})}Be();let tt=null,Je=null;function Zt(){let D=new Float32Array(330),G=new Float32Array(110),ae=new Float32Array(110);for(let Le=0;Le<110;Le++){let ve=Math.sqrt(s())*2,ze=s()*Math.PI*2;D[Le*3]=Math.cos(ze)*ve,D[Le*3+1]=s()*4.6,D[Le*3+2]=Math.sin(ze)*ve,G[Le]=s(),ae[Le]=.02+s()*.035}let pe=new pt;pe.setAttribute("position",new nt(D,3)),pe.setAttribute("aSeed",new nt(G,1)),pe.setAttribute("aSize",new nt(ae,1));let le=N(u.dustColor);tt=new zt({transparent:!0,depthWrite:!1,blending:ei,uniforms:{uTime:{value:0},uScale:{value:600},uColor:{value:new b(le[0],le[1],le[2])}},vertexShader:`
        attribute float aSeed; attribute float aSize;
        uniform float uTime; uniform float uScale;
        varying float vA;
        void main() {
          vec3 p = position;
          p.y = mod(p.y - uTime * (0.05 + aSeed * 0.1), 4.6);
          p.x += sin(uTime * 0.25 + aSeed * 40.0) * 0.1;
          float hFade = smoothstep(0.0, 0.5, p.y) * (1.0 - smoothstep(3.6, 4.6, p.y));
          float rFade = 1.0 - smoothstep(1.1, 2.1, length(p.xz));
          vA = (0.22 + aSeed * 0.3) * hFade * rFade;
          vec4 mv = modelViewMatrix * vec4(p, 1.0);
          gl_PointSize = aSize * uScale / max(0.1, -mv.z);
          gl_Position = projectionMatrix * mv;
        }`,fragmentShader:`
        varying float vA; uniform vec3 uColor;
        void main() {
          float r = length(gl_PointCoord * 2.0 - 1.0);
          gl_FragColor = vec4(uColor, vA * pow(max(0.0, 1.0 - r), 2.0));
        }`}),Je=new ai(pe,tt),Je.frustumCulled=!1,U.add(Je)}i||Zt();let{BUCKETS:ft,billGeo:k}=bm(Ur);function Tt(){let A=[],D=new pn,G=new kt,ae=new kt,pe=new kt;pe.setFromEuler(new pn(-Math.PI/2,0,0));let le=Ct(9e3+[...h.key].reduce((bt,vt)=>bt+vt.charCodeAt(0),0)+(d?7:0)),Le=d&&h.rIn(h.fillBottom+.05)>.32?Ur.billRatio:0,ve=Ur.coinR,ze=h.fillBottom;for(;ze<=h.fillTop;){let bt=h.rIn(ze),vt=Math.max(.02,bt-.02-ve),Vt=bt/ve,Cn=h.stage?.35:tn.clamp((Vt-2.2)*.2,.03,.24),yr=[];if(h.stage){let _n=Math.max(3,Math.floor(vt*vt/(ve*ve)*h.density)),un=le()*Math.PI*2;for(let ii=0;ii<_n;ii++)yr.push({rad:vt*Math.sqrt((ii+.5)/_n)*(.94+le()*.1),th:ii*2.399963+un+(le()-.5)*.6})}else{let _n=[];for(let un=vt;un>ve*.55;un-=ve*2.02)_n.push(un);(!_n.length||_n[_n.length-1]>=ve*2)&&_n.push(0),_n.reverse();for(let un of _n){let ii=un<ve*1.02?1:Math.max(1,Math.floor(Math.PI/Math.asin(Math.min(1,ve/un)))),xr=le()*Math.PI*2;for(let di=0;di<ii;di++)yr.push({rad:Math.min(vt,un*(1+(le()-.5)*.05)),th:xr+(di+(le()-.5)*.14)/ii*Math.PI*2})}}for(let _n of yr){let un=_n.rad,ii=_n.th,xr=new kt,di=le()<Le;di&&(un=Math.min(un,Math.max(.03,h.rIn(ze)-.04-.27)));let Fr=h.stage?.03:h.coinH,Hm=new b(Math.cos(ii)*un,ze+(le()-.5)*Fr,Math.sin(ii)*un);di?(G.setFromEuler(D.set(0,le()*Math.PI*2,0)),ae.setFromEuler(D.set((le()-.5)*.5,0,(le()-.5)*.5)),xr.multiplyQuaternions(G,ae).multiply(pe)):xr.setFromEuler(D.set((le()-.5)*2*Cn,le()*Math.PI*2,(le()-.5)*2*Cn));let yo;if(di){let fs=le();yo=fs<.35?3:fs<.65?4:fs<.85?5:6}else{let fs=le();yo=fs<.2?1:fs<.75?0:2}let ua=ft[yo];A.push({kind:ua.kind,bucket:yo,pos:Hm,quat:xr,tint:Math.floor(le()*ua.tints.length),s:di?.93+le()*.14:ua.scale[0]+le()*(ua.scale[1]-ua.scale[0]),slot:0})}let ha=h.stage?1:(1.16+Cn)/1.42;ze+=h.layerStep*ha*(.94+le()*.12)}let et=[];if(h.kind==="jar"&&h.mouthR>.17){let bt=Math.min(h.topY-.1,h.fillTop+.16);for(let vt=A.length-1;vt>=Math.floor(A.length*.86)&&et.length<6;vt--){let Vt=A[vt];if(Vt.kind!=="bill")continue;et.push(vt);let Cn=le()*Math.PI*2,yr=le()*Math.min(.14,h.mouthR*.35);Vt.pos.set(Math.cos(Cn)*yr,bt+le()*.16,Math.sin(Cn)*yr),G.setFromEuler(D.set(0,le()*Math.PI*2,0)),ae.setFromEuler(D.set((le()-.5)*.35,0,Math.PI/2+(le()-.5)*.3)),Vt.quat.copy(G).multiply(ae)}}if(h.target&&!Le){let bt=0;for(let vt of A)bt+=ft[vt.bucket].value;for(;A.length>1&&bt-ft[A[A.length-1].bucket].value>=h.target;)bt-=ft[A.pop().bucket].value;for(let vt=A.length-1;vt>=0&&bt-h.target>=.5;vt--){let Vt=A[vt];if(Vt.kind!=="coin")continue;let Cn=ft[Vt.bucket].value;Cn===2&&bt-h.target>=1.5?(Vt.bucket=0,bt-=1.5):Cn===.5&&(Vt.bucket=1,bt-=.45)}}let xt=A.length,Et=0;for(let bt of A)Et+=ft[bt.bucket].value;let qt=(h.kind==="bucket"?h.rBot:h.R)+ve+.06,an=Math.max(u.spillR?u.spillR(h):h.R+.34,qt+.23),wt=-.02+h.coinH*.5+.004,Pt=wt+Math.max(.28,Math.min(.9,h.topY*.3)),Ft=wt,on=0;for(;on<Et&&Ft<Pt;){let bt=Math.max(qt+.09,an-(Ft-wt)*.7),vt=.05+Math.min(.1,(bt-qt)*.1);for(let Vt=qt;Vt<=bt+.001;Vt+=ve*2.02){let Cn=Math.max(1,Math.floor(Math.PI/Math.asin(Math.min(1,ve/Math.max(Vt,ve*1.02))))),yr=le()*Math.PI*2;for(let ha=0;ha<Cn;ha++){let _n=yr+(ha+(le()-.5)*.14)/Cn*Math.PI*2,un=Vt+(le()-.5)*.02,ii=new kt().setFromEuler(D.set((le()-.5)*2*vt,le()*Math.PI*2,(le()-.5)*2*vt)),xr=le(),di=xr<.2?1:xr<.75?0:2,Fr=ft[di];A.push({kind:"coin",bucket:di,out:!0,pos:new b(Math.cos(_n)*un,Ft+(le()-.5)*h.coinH*.6,Math.sin(_n)*un),quat:ii,tint:Math.floor(le()*Fr.tints.length),s:Fr.scale[0]+le()*(Fr.scale[1]-Fr.scale[0]),slot:0}),on+=Fr.value}}Ft+=h.layerStep*.86*(.94+le()*.12)}let Rn=ft.map(()=>0),Ei=ft.map(()=>[0]);for(let bt of A){bt.slot=Rn[bt.bucket]++;for(let vt=0;vt<ft.length;vt++)Ei[vt].push(Rn[vt])}return{items:A,bucketCounts:Rn,prefs:Ei,poked:et,nIn:xt}}let st={items:[],bucketCounts:[],prefs:[],poked:[],nIn:0},Ke=[],_t=[],fn=null;function bn(){for(let G of _t){U.remove(G);let ae=Array.isArray(G.material)?G.material:[G.material];for(let pe of ae)pe.dispose();G.dispose()}if(fn&&fn.dispose(),h.fillMode==="liquid"){fn=null,st={items:[],bucketCounts:ft.map(()=>0),prefs:ft.map(()=>[0]),poked:[],nIn:0},Ke=st.items,_t=[];return}fn=new Rt(Ur.coinR,Ur.coinR,h.coinH,16),st=Tt(),Ke=st.items,_t=ft.map((G,ae)=>{let pe=Math.max(1,st.bucketCounts[ae]),le;if(G.kind==="coin"){let Le=new qe({map:G.map,metalness:.82,roughness:.34,envMapIntensity:1.25}),ve=new qe({color:G.side,metalness:.85,roughness:.36,envMapIntensity:1.2});le=new Zn(fn,[ve,Le,Le],pe)}else le=new Zn(k,new qe({map:G.map,metalness:0,roughness:.8,side:Ot,envMapIntensity:.4}),pe);return le.instanceMatrix.setUsage(au),le.frustumCulled=!1,U.add(le),le});let A=new we,D=new Ne;for(let G of Ke){let ae=_t[G.bucket];A.setHex(ft[G.bucket].tints[G.tint]),ae.setColorAt(G.slot,A),D.compose(G.pos,G.quat,new b(G.s,G.s,G.s)),ae.setMatrixAt(G.slot,D)}for(let G of _t)G.instanceColor&&(G.instanceColor.needsUpdate=!0),G.count=0}let Tn=96,Gn=new pt,En=new Float32Array(Tn*3),Vn=new Float32Array(Tn),pr=new Float32Array(Tn);Gn.setAttribute("position",new nt(En,3)),Gn.setAttribute("aLife",new nt(Vn,1)),Gn.setAttribute("aSize",new nt(pr,1));let wn=new zt({transparent:!0,depthWrite:!1,blending:ei,uniforms:{uScale:{value:600}},vertexShader:`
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
      }`}),fr=new ai(Gn,wn);fr.frustumCulled=!1,U.add(fr);let mr=0,Wi=0;function Mi(A,D){let G=mr;mr=(mr+1)%Tn,En[G*3]=A.x,En[G*3+1]=A.y+.05,En[G*3+2]=A.z,Vn[G]=1,pr[G]=D!==void 0?D:.06+s()*.06,Wi++,Gn.attributes.position.needsUpdate=!0}function os(A){if(Wi){Wi=0;for(let D=0;D<Tn;D++)Vn[D]>0&&(Vn[D]=Math.max(0,Vn[D]-A*2.6),Vn[D]>0&&Wi++);Gn.attributes.aLife.needsUpdate=!0}}let Wn=10,Dn=new pt,Xi=new Float32Array(Wn*3),P=new Float32Array(Wn),q=new Float32Array(Wn),ce=new Float32Array(Wn);Dn.setAttribute("position",new nt(Xi,3)),Dn.setAttribute("aLife",new nt(P,1)),Dn.setAttribute("aSize",new nt(q,1)),Dn.setAttribute("aRot",new nt(ce,1));let x=new zt({transparent:!0,depthWrite:!1,blending:ei,uniforms:{uScale:{value:600}},vertexShader:`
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
      }`}),I=new ai(Dn,x);I.frustumCulled=!1,U.add(I);let Y=0,se=0,Z=new b;function X(A,D){let G=Y;Y=(Y+1)%Wn,Z.copy(te.position).sub(A).normalize().multiplyScalar(.09),Xi[G*3]=A.x+Z.x,Xi[G*3+1]=A.y+.03+Z.y,Xi[G*3+2]=A.z+Z.z,P[G]=1,q[G]=D!==void 0?D:.26+s()*.2,ce[G]=s()*Math.PI,se++,Dn.attributes.position.needsUpdate=!0,Dn.attributes.aRot.needsUpdate=!0,Dn.attributes.aSize.needsUpdate=!0}function ne(A){if(se){se=0;for(let D=0;D<Wn;D++)P[D]>0&&(P[D]=Math.max(0,P[D]-A*1.15),P[D]>0&&se++);Dn.attributes.aLife.needsUpdate=!0}}let ge=160,ye=new pt,Se=new Float32Array(ge*3),_e=new Float32Array(ge),ke=new Float32Array(ge),Ae=new Float32Array(ge*3),Ze=new Float32Array(ge*3);ye.setAttribute("position",new nt(Se,3)),ye.setAttribute("aLife",new nt(_e,1)),ye.setAttribute("aSize",new nt(ke,1)),ye.setAttribute("aCol",new nt(Ae,3));let gt=new zt({transparent:!0,depthWrite:!1,blending:Zr,uniforms:{uScale:{value:600}},vertexShader:`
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
      }`}),lt=new ai(ye,gt);lt.frustumCulled=!1,U.add(lt);let je=0,We=0;function yt(A,D=1){for(let G=0;G<A;G++){let ae=We;We=(We+1)%ge,Se[ae*3]=(s()-.5)*.6,Se[ae*3+1]=h.topY+.15+s()*.2,Se[ae*3+2]=(s()-.5)*.6,Ze[ae*3]=(s()-.5)*3.6,Ze[ae*3+1]=2+s()*2.6,Ze[ae*3+2]=(s()-.5)*3.6,_e[ae]=1,ke[ae]=(.1+s()*.12)*D;let pe=o[G%o.length];Ae[ae*3]=pe[0],Ae[ae*3+1]=pe[1],Ae[ae*3+2]=pe[2]}je=Math.min(ge,je+A),ye.attributes.aCol.needsUpdate=!0}function $t(A){if(!je)return;je=0;let D=1-1.1*A;for(let G=0;G<ge;G++)_e[G]<=0||(_e[G]=Math.max(0,_e[G]-A*.22),_e[G]>0&&je++,Ze[G*3+1]-=2.4*A,Ze[G*3]*=D,Ze[G*3+1]*=D,Ze[G*3+2]*=D,Se[G*3]+=Ze[G*3]*A+Math.sin((1-_e[G])*9+G)*A*.35,Se[G*3+1]+=Ze[G*3+1]*A,Se[G*3+2]+=Ze[G*3+2]*A);ye.attributes.position.needsUpdate=!0,ye.attributes.aLife.needsUpdate=!0}let He=0,Pe=0,jt=0,gr=.03,mn=[],Dt=[],Ht=new Set,ji=new Ne,Xn=new b,ls=new b,hn=new kt;function Si(A,D,G,ae,pe,le){Xn.set(D,G,ae),ls.setScalar(Math.max(1e-4,le)),ji.compose(Xn,pe,ls),_t[A.bucket].setMatrixAt(A.slot,ji)}function vr(A){let D=Ke[A];Si(D,D.pos.x,D.pos.y,D.pos.z,D.quat,D.s)}function cs(){for(let A=0;A<_t.length;A++)_t[A].count=st.prefs[A][He]}function ht(){return new kt().setFromEuler(new pn(s()*Math.PI*2,s()*Math.PI*2,s()*Math.PI*2))}let ra=0;function jn(A){let D=Ke[A],G;if(D.out){let le=Math.atan2(D.pos.z,D.pos.x)+(s()-.5)*.5,Le=h.R+.24+s()*.15;G=new b(Math.cos(le)*Le,h.topY+.25+s()*.35,Math.sin(le)*Le)}else{let le=Math.max(.03,h.mouthR*.42),Le=ra*2.39996,ve=Math.sqrt((ra%9+.5)/9)*le;ra++,G=new b(Math.cos(Le)*ve,h.topY+.2+s()*.32,Math.sin(Le)*ve)}let ae=Math.sqrt(2*Math.max(.15,G.y-D.pos.y)/Ur.gravity),pe=new b(s()-.5,s()-.5,s()-.5).normalize();mn.push({i:A,t:0,dur:ae,from:G,q0:ht(),axis:pe,w:4+s()*7,sparked:!1}),Si(D,G.x,G.y,G.z,hn.copy(D.quat),D.s*.9)}function bi(A){A=tn.clamp(A,0,200);let D=st.nIn,G=Ke.length-D;return A<=100||!G?Math.round(D*Math.min(A,100)/100):D+Math.round(G*(A-100)/100)}function hs(A){let D=st.nIn,G=Ke.length-D;return A<=D||!G?D?A/D*100:0:100+(A-D)/G*100}function Or(){y++;let A=Math.min(y,W)-1;de(A);let G=z(Math.min(W,y))[A],ae=T(L(G));ee.add(ae),V={jar:ae,from:new b(0,0,0),to:new b(G.x,G.y,G.z),t:0,dur:i?.001:1.35},Pe=0,He=0,mn.length=0,Dt.length=0,Ht.clear(),jt=0,cs();for(let pe of _t)pe.instanceMatrix.needsUpdate=!0;if(_=null,m=0,v=0,g&&g.setLevel(0),_r.clear(),ps=!1,hi=!1,l.blip(),t({type:"event",kind:"rolloverDone",jarPct:0}),M=Math.max(0,M-1),M>0)gn(R());else if(E>=0){let pe=E;E=-1,An(pe)}}function sa(A){Pe=Math.max(0,Math.min(Ke.length,A));for(let D=Dt.length-1;D>=0;D--)Dt[D].i<Pe&&(vr(Dt[D].i),Dt.splice(D,1));for(let D of Array.from(Ht))D<Pe&&(Ht.delete(D),vr(D));for(let D of _t)D.instanceMatrix.needsUpdate=!0;if(Pe>He){let D=Pe-He,G=tn.clamp(2.2+(h.liters||2)*.55,4.4,9),ae=tn.clamp(.4+D*.028,.7,G);gr=Math.max(.0015,ae/D),jt=gr}else if(Pe<He){let D=new Set(mn.map(le=>le.i)),G=new Set(Dt.map(le=>le.i)),ae=Math.min(.022,1.4/Math.max(1,He-Pe)),pe=0;for(let le=He-1;le>=Pe;le--)D.has(le)||G.has(le)||Ht.has(le)||(Dt.push({i:le,t:-pe}),pe+=ae)}}let It=A=>A<=0?0:A>=1?1:A*A*(3-2*A),Ti=.26;function aa(A){A=tn.clamp(A,0,100),v=A;let D=Math.abs(A-m);if(D<.01){_=null;return}let G=i?.3:tn.clamp(.6+D*.03,.7,3);_={from:m,to:A,t:0,dur:G},A>m&&(g&&g.setExcite(1),l.pour(G))}function An(A){h.fillMode==="liquid"?aa(A):sa(bi(A))}function gn(A){if(h.fillMode!=="liquid"){Dm(A);return}A=tn.clamp(Math.round(A||0),0,100),_=null,m=A,v=A,g&&g.setLevel(A),ps=!1,hi=A>=100,ui=hi&&M>0?vn+2.5:-1,_r.clear();for(let D of Ec)A>=D&&_r.add(D)}let Nn=()=>h.fillMode==="liquid"?m:hs(Ed());function oa(A){let D=!1;if(He<Pe){for(jt+=A;jt>=gr&&He<Pe;)jt-=gr,jn(He++);cs(),D=!0}else jt=0;for(let ae=mn.length-1;ae>=0;ae--){let pe=mn[ae],le=Ke[pe.i];if(pe.t+=A,D=!0,pe.t<pe.dur){let Le=pe.t/pe.dur,ve=Math.max(le.pos.y,pe.from.y-.5*Ur.gravity*pe.t*pe.t),ze=It(Math.min(1,Le/.85)),et=pe.from.x+(le.pos.x-pe.from.x)*ze,xt=pe.from.z+(le.pos.z-pe.from.z)*ze;if(!le.out){let Et=le.kind==="coin"?.115:.27,Jt=Math.hypot(et,xt),qt=Math.max(.02,h.rIn(ve)-.03-Et);if(Jt>qt){let an=qt/Jt;et*=an,xt*=an}}hn.setFromAxisAngle(pe.axis,pe.w*pe.t).premultiply(pe.q0),hn.slerp(le.quat,It((Le-.5)/.45)),Si(le,et,ve,xt,hn,le.s)}else{pe.sparked||(pe.sparked=!0,Mi(le.pos),l.clink());let Le=pe.t-pe.dur;if(Le<Ti){let ve=le.pos.y+.04*Math.exp(-Le*10)*Math.abs(Math.sin(Le*24));Si(le,le.pos.x,ve,le.pos.z,le.quat,le.s)}else vr(pe.i),mn.splice(ae,1),pe.i>=Pe&&Dt.push({i:pe.i,t:0})}}for(let ae=Dt.length-1;ae>=0;ae--){let pe=Dt[ae];if(pe.t+=A,pe.t<0)continue;D=!0;let le=Ke[pe.i],Le=Math.min(1,pe.t/.38),ve=le.pos.y+Le*Le*(h.topY*.3+.35),ze=le.pos.x,et=le.pos.z;if(!le.out){let xt=(le.kind==="coin"?.115:.27)*(1-Le),Et=Math.hypot(ze,et),Jt=Math.max(.02,h.rIn(Math.min(h.topY-.05,ve))-.02-xt);if(Et>Jt){let qt=Jt/Et;ze*=qt,et*=qt}}Si(le,ze,ve,et,le.quat,le.s*(1-Le)),Le>=1&&(Dt.splice(ae,1),Ht.add(pe.i))}let G=!1;for(;He>0&&Ht.has(He-1);)Ht.delete(He-1),He--,G=!0;if(G&&(cs(),D=!0),D)for(let ae of _t)ae.instanceMatrix.needsUpdate=!0;return D}let fo=0,us=1.22,la=1,mo=8,vc=-10,go=1,qi=new Map,ca=0,ds=B.domElement;ds.addEventListener("pointerdown",A=>{if(ds.setPointerCapture(A.pointerId),qi.set(A.pointerId,{x:A.clientX,y:A.clientY}),qi.size===2){let[D,G]=[...qi.values()];ca=Math.hypot(D.x-G.x,D.y-G.y)}l.unlock()}),ds.addEventListener("pointermove",A=>{let D=qi.get(A.pointerId);if(D&&(vc=vn,qi.size===1&&(fo-=(A.clientX-D.x)*.005,us=tn.clamp(us-(A.clientY-D.y)*.004,.92,1.42)),D.x=A.clientX,D.y=A.clientY,qi.size===2)){let[G,ae]=[...qi.values()],pe=Math.hypot(G.x-ae.x,G.y-ae.y);ca>0&&(la=tn.clamp(la*ca/pe,.5,1.5)),ca=pe}});let yd=A=>{qi.delete(A.pointerId),ca=0};ds.addEventListener("pointerup",yd),ds.addEventListener("pointercancel",yd),ds.addEventListener("wheel",A=>{A.preventDefault(),vc=vn,la=tn.clamp(la*(1+A.deltaY*.0012),.5,1.5)},{passive:!1});function Pm(A){let D=A-vc>3&&qi.size===0;go+=((D&&!i?1:0)-go)*.02;let G=i?1:It(Math.min(1,A/1.7)),ae=fo-.7*(1-G)+Math.sin(A*.3)*.055*go,pe=us+Math.sin(A*.21)*.012*go,le=mo*la*(1+.45*(1-G));te.position.set(j.x+le*Math.sin(pe)*Math.sin(ae),j.y+le*Math.cos(pe),j.z+le*Math.sin(pe)*Math.cos(ae)),te.lookAt(j),Ie.position.set(Math.sin(ae+.55)*4,5.5,Math.cos(ae+.55)*4),Re.position.set(Math.sin(ae+Math.PI-.5)*4,3.5,Math.cos(ae+Math.PI-.5)*4)}function xd(A){return A!=="low"}let _c=n.quality||"high",yc=xd(_c),Md=Tm(B);function Lm(){if(!yc){B.setRenderTarget(null),B.render(U,te);return}Md.render(U,te)}function vo(){let A=e.clientWidth,D=e.clientHeight;if(!A||!D)return;B.setSize(A,D),te.aspect=A/D,te.fov=A<D*.75?42:36,te.updateProjectionMatrix();let G=D*B.getPixelRatio()*.5/Math.tan(te.fov*Math.PI/360);if(wn.uniforms.uScale.value=G,x.uniforms.uScale.value=G,gt.uniforms.uScale.value=G,tt&&(tt.uniforms.uScale.value=G),g)for(let qt of g.pointMaterials)qt.uniforms.uScale.value=G;let ae=f.top+6,pe=f.bottom+24,le=Math.max(.3,(D-ae-pe)/D),Le=Math.min(14,h.camSpan/le);mo=Le/(2*Math.tan(te.fov*Math.PI/360));let ve=(ae+(D-ae-pe)/2)/D;j.y=h.centerY+(ve-.5)*Le;let ze=h.R*2.1+.4,et=Math.tan(te.fov*Math.PI/360)*te.aspect*mo;et<ze&&(mo*=ze/et);let xt=f.right||0,Et=f.left||0,Jt=(Et+(A-Et-xt)/2)/A;te.projectionMatrix.elements[8]=2*(.5-Jt),Md.resize()}addEventListener("resize",vo);let vn=0,xc=performance.now(),Mc=1/60,Sc=0,Sd=.5,Un=null,bc=0,bd=6,ps=!1,hi=!1,Tc=-1,ui=-1,Ec=[25,50,75,125,150,175],_r=new Set,Td=new pn;function Ed(){let A=0;for(let D of Dt)D.t>=0&&A++;return Math.max(0,He-mn.length-A-Ht.size)}let wd=()=>{let A=performance.now(),D=Math.min(.05,(A-xc)/1e3);if(xc=A,vn+=D,oa(D),os(D),ne(D),$t(D),tt&&(tt.uniforms.uTime.value=vn),g){if(_){_.t+=D;let ve=Math.min(1,_.t/_.dur);m=_.from+(_.to-_.from)*It(ve),g.setLevel(m),ve>=1&&(_=null)}g.update(D,vn)}let G=Ed(),ae=Nn(),pe=Math.max(0,Math.min(1,(ae-75)/25)),le=Tc>vn?.14*Math.min(1,(Tc-vn)/2):0;if(Ve.uniforms.uInt.value=u.beamInt+pe*.08+le,Sc+=D,Sc>Sd&&!i&&(Sc=0,Sd=(.25+s()*.6)*(1-.62*pe),G>8)){let ve=G-st.nIn,ze=ve>5&&s()<.35?st.nIn+Math.floor(s()*ve):Math.floor(s()*G);s()<.6?X(Ke[ze].pos):Mi(Ke[ze].pos,.045+s()*.05)}if(!i)for(let ve of st.poked){if(ve>=He||Ht.has(ve))continue;let ze=!1;for(let xt of mn)if(xt.i===ve){ze=!0;break}if(!ze){for(let xt of Dt)if(xt.i===ve){ze=!0;break}}if(ze)continue;let et=Ke[ve];hn.setFromEuler(Td.set(Math.sin(vn*1.1+ve)*.05,0,Math.sin(vn*.8+ve*2.1)*.06)),hn.multiply(et.quat),Si(et,et.pos.x,et.pos.y,et.pos.z,hn,et.s),_t[et.bucket].instanceMatrix.needsUpdate=!0}let Le=mn.length===0&&Dt.length===0;if(!i&&Le&&G>st.nIn+8&&(bc+=D,!Un&&bc>bd)){bc=0,bd=3+s()*5;let ve=G-st.nIn;Un={i:st.nIn+Math.min(ve-1,Math.floor(ve*(.55+s()*.45))),t:0,dur:.5,ax:s()-.5,az:s()-.5}}if(Un){let ve=Ke[Un.i];if(!Le||Un.i>=Math.min(Pe,He))vr(Un.i),_t[ve.bucket].instanceMatrix.needsUpdate=!0,Un=null;else{Un.t+=D;let ze=Math.min(1,Un.t/Un.dur),et=Math.sin(Math.PI*ze);hn.setFromEuler(Td.set(Un.ax*.34*et,0,Un.az*.34*et)),hn.multiply(ve.quat),Si(ve,ve.pos.x,ve.pos.y+et*.016,ve.pos.z,hn,ve.s),_t[ve.bucket].instanceMatrix.needsUpdate=!0,ze>=1&&(vr(Un.i),X(ve.pos,.24),s()<.4&&l.clink(),Un=null)}}for(let ve of Ec)ae>=ve&&ae<(ve<100?99.9:199.9)&&!_r.has(ve)?(_r.add(ve),i||yt(45,.7),l.blip(),t({type:"event",kind:"milestone",jarPct:ve/R()})):ae<ve-8&&_r.delete(ve);if(h.fillMode==="liquid"?m>=99.9&&!_&&M>0&&!hi?(hi=!0,i||yt(ge),l.chime(),t({type:"event",kind:"vesselFull",jarPct:1}),ui=vn+(i?1:2.3)):m<95&&(hi=!1,M===0&&(ui=-1)):(G>=st.nIn&&st.nIn>0&&!ps?(ps=!0,i||yt(ge),l.chime()):G<st.nIn*.95&&(ps=!1),G===Ke.length&&Ke.length>st.nIn&&M>0&&!hi?(hi=!0,i||yt(ge),l.chime(),t({type:"event",kind:"vesselFull",jarPct:1}),ui=vn+(i?1:2.3)):ae<190&&(hi=!1,M===0&&(ui=-1))),ui>0&&vn>=ui&&(ui=-1,Or()),V){V.t+=D;let ve=Math.min(1,V.t/V.dur),ze=It(ve);V.jar.position.lerpVectors(V.from,V.to,ze),V.jar.position.y+=Math.sin(Math.PI*ze)*(1.1+h.topY*.18),V.jar.rotation.y=ze*2.2,ve>=1&&(Mi(Xn.set(V.to.x,V.to.y+h.topY*.7,V.to.z),.09),V=null,l.clink(),de())}Pm(vn),Lm(),Mc+=(D-Mc)*.05};function Dm(A){A=tn.clamp(Math.round(A||0),0,200),Pe=bi(A),He=Pe,cs();for(let D of _t)D.instanceMatrix.needsUpdate=!0;ps=Pe>=st.nIn&&Pe>0,hi=Pe===Ke.length&&Ke.length>st.nIn,ui=hi&&M>0?vn+2.5:-1,_r.clear();for(let D of Ec)A>=D&&_r.add(D)}function Ad(){if(M>0){y+=M,M=0;let A=E>=0?E:0;return E=-1,ui=-1,A}return null}function Rd(){return h.fillMode==="liquid"?Math.round(v):Ke.length?Math.round(hs(Pe)):0}function wc(A,D={}){let G=uc.find(Le=>Le.key===A);if(!G)return;let ae=Ad(),le=(D.pct!==void 0?D.pct:ae!==null?ae:Rd())/R();if(c=G,h=Nu(G),mn.length=0,Dt.length=0,Ht.clear(),He=0,Pe=0,jt=0,ie(),be(),Xt(),Je){let Le=Math.max(.5,h.R/.84);Je.scale.set(Le,Math.max(.45,(h.topY+1.3)/4.8),Le)}bn(),vo(),gn(le*R())}function Nm(A){let D=hc.find(pe=>pe.key===A);if(!D)return;let G=Ad(),ae=G!==null?G:Rd();u=D,mn.length=0,Dt.length=0,Ht.clear(),He=0,Pe=0,jt=0,ie(),be(),bn(),De(),gn(ae)}let _o=!1;function Um(A){l.tada(),i||yt((+A.deltaPct||0)>=.1?70:30,.7);let D=O(A.jarPctAfter),G=Math.max(0,Math.floor(A.rollovers||0));G>0?(M+=G,E=D,An(R())):M>0?E=D:An(D)}function Om(A,D){M=0,E=-1,ui=-1,y=Math.max(0,Math.floor(A.bankedJars||0)),de();let G=O(A.jarPct);D?gn(G):An(G)}function Fm(A){if(A.insets&&(f={top:0,bottom:0,...A.insets},vo()),A.theme!==void 0){let D=Dr.find(G=>G.key===A.theme);D&&H(D)}if(A.sound!==void 0&&l.setCoins(!!A.sound),A.tipSound!==void 0&&l.setFanfare(!!A.tipSound),A.quality!==void 0&&(_c=A.quality,yc=xd(_c)),A.notes!==void 0&&!!A.notes!==d&&(d=!!A.notes,wc(c.key)),A.drink!==void 0){let D=uo(A.drink).key;D!==p&&(p=D,h.fillMode==="liquid"&&(ie(),de(),g&&g.setLevel(m),vo()))}A.vessel!==void 0&&A.vessel!==c.key&&wc(A.vessel),A.scene!==void 0&&A.scene!==u.key&&Nm(A.scene)}function Bm(A){A=!!A,A!==_o&&(_o=A,_o?B.setAnimationLoop(null):(xc=performance.now(),B.setAnimationLoop(wd)))}function km(){i||yt(ge),l.chime(),Tc=vn+2}let zm=O(r.state&&r.state.jarPct);return wc(c.key,{pct:zm}),B.setAnimationLoop(wd),r.ready(),{applyTip:Um,syncState:Om,setConfig:Fm,setPaused:Bm,celebrate:km,jarPct:()=>h.fillMode==="liquid"?tn.clamp(v/100,0,1):tn.clamp(hs(Pe)/R(),0,1),perf:()=>({fps:_o?0:Math.round(1/Mc),quality:yc?"high":"low"})}}var Oe={jarW:.54,wall:.022,bodyTop:.78,shoulderEnd:.88,neckTop:.965,coinR:.036,fillTop:.82,billRatio:.12,edgeRatio:.08,gravity:20,dprMax:2},vd={copper:{base:"#c07a45",dark:"#8a4f24",lite:"#e6a670",ink:"rgba(74,40,14,0.8)"},gold:{base:"#d9a94e",dark:"#997026",lite:"#f2d183",ink:"rgba(90,62,16,0.8)"},silver:{base:"#cdd2d7",dark:"#868f98",lite:"#f0f3f6",ink:"rgba(62,70,78,0.8)"}},Fv=[{numeral:"5",ring:"copper",center:null,scale:.82},{numeral:"50",ring:"gold",center:null,scale:.94},{numeral:"1",ring:"gold",center:"silver",scale:.92},{numeral:"2",ring:"silver",center:"gold",scale:1}],Bv=["copper","gold","silver"],wm=[{n:"5",bg:"#bcc0c5",dk:"#565b61",band:"#dfe2e6"},{n:"10",bg:"#d89b94",dk:"#8a4a44",band:"#eecfcb"},{n:"20",bg:"#92aed6",dk:"#40608c",band:"#d3e0f0"},{n:"50",bg:"#e0a95e",dk:"#8f6222",band:"#f2ddb4"}];function Am(r){let{host:e,emit:t}=r,n=r.config||{},i=!!r.reduced,s=Ct(20260703),a=Dr.find(P=>P.key===n.theme)||Dr[0];ta(a);let o=sc();o.setCoins(!!n.sound),o.setFanfare(!!n.tipSound);let l=n.notes===void 0?!0:!!n.notes,c={top:0,bottom:0,...n.insets||{}},h=Math.max(0,Math.floor(r.state&&r.state.bankedJars||0)),u=[],d=0,p=-1,f=-1,g=Oe.jarW/2-Oe.wall,m=g*.66,v=.055;function _(P){let q=Oe.wall;if(P<q+v){let I=(q+v-P)/v;return g-v*(1-Math.sqrt(Math.max(0,1-I*I)))}if(P<=Oe.bodyTop)return g;if(P>=Oe.shoulderEnd)return m;let ce=(P-Oe.bodyTop)/(Oe.shoulderEnd-Oe.bodyTop),x=ce*ce*(3-2*ce);return g+(m-g)*x}function y(){let P=[],q=Oe.coinR,ce=l?Oe.billRatio:0,x=Ct(20260703+(l?0:5)),I=Oe.wall+q*1.05,Y=0;for(;I<Oe.fillTop;){let ne=_(I+q*.4)-q*1.05,ge=q*1.58,ye=Math.max(1,Math.floor(ne*2/ge)+1),Se=Y%2*q*.8-q*.4;for(let _e=0;_e<ye;_e++){let Ae=(_e%2===1?1:-1)*Math.ceil(_e/2)*ge+Se+(x()-.5)*q*.45;Ae=Math.max(-ne,Math.min(ne,Ae));let Ze=I+(x()-.5)*q*.35,gt=x(),lt=gt<ce?"bill":gt<ce+Oe.edgeRatio?"edge":"coin";if(lt==="bill"){let We=Math.max(0,ne-q*1.5);Ae=Math.max(-We,Math.min(We,Ae))}let je;if(lt==="bill"){let We=x();je=We<.35?0:We<.65?1:We<.85?2:3}else if(lt==="edge"){let We=x();je=We<.25?0:We<.7?1:2}else{let We=x();je=We<.15?0:We<.45?1:We<.72?3:2}P.push({type:lt,v:je,x:Ae,y:Ze,rot:lt==="coin"?x()*Math.PI*2:lt==="edge"?(x()-.5)*.7:(x()-.5)*.55,s:.94+x()*.12})}I+=q*1.28*(.95+x()*.1),Y++}if(l)for(let ne=0;ne<4;ne++)P.push({type:"billup",x:(x()-.5)*m*1.1,y:Oe.neckTop-.065+x()*.04,rot:(x()-.5)*.35,v:Math.floor(x()*wm.length),s:.95+x()*.1});let se=P.length,Z=Oe.jarW/2+.012,X=.46;for(let ne=0;ne<12;ne++){let ge=Oe.coinR*.62+ne*Oe.coinR*1.12,ye=Z+Oe.coinR*.7+(ne>0?Oe.coinR*.12:0),Se=Z+X-ne*Oe.coinR*1.5;if(Se-ye<Oe.coinR*1.2)break;let _e=Oe.coinR*1.55,ke=Math.max(1,Math.floor((Se-ye)/_e));for(let Ae=0;Ae<ke;Ae++)for(let Ze of[-1,1]){let gt=ge+(x()-.5)*Oe.coinR*.3,lt=ye+Ae*_e+(x()-.5)*Oe.coinR*.4;if(l&&x()<.22&&Se-ye>Oe.coinR*2.2){lt=Math.max(ye+Oe.coinR*1.6,Math.min(Se-Oe.coinR*.4,lt));let je=x();P.push({type:"bill",out:!0,x:Ze*lt,y:gt,v:je<.35?0:je<.65?1:je<.85?2:3,rot:Ze*(.06+x()*.24),s:.94+x()*.12})}else{let je=x();P.push({type:"coin",out:!0,x:Ze*lt,y:gt,v:je<.15?0:je<.45?1:je<.72?3:2,rot:x()*Math.PI*2,s:.94+x()*.12})}}}return{items:P,nIn:se}}let M=y(),E=M.items;function R(P){P=Math.min(200,Math.max(0,P));let q=M.nIn,ce=E.length-q;return P<=100||!ce?Math.round(q*Math.min(P,100)/100):q+Math.round(ce*(P-100)/100)}function O(P){let q=M.nIn,ce=E.length-q;return P<=q||!ce?q?P/q*100:0:100+(P-q)/ce*100}let H=document.createElement("canvas");e.appendChild(H),H.addEventListener("pointerdown",()=>o.unlock());let N=H.getContext("2d"),$=document.createElement("canvas"),B=document.createElement("canvas"),U=document.createElement("canvas"),te=document.createElement("canvas"),j=0,Q=0,J=1,fe=0,re=0,xe=0,Ie=null,Re=null,De=null,he=P=>re+P*fe,oe=P=>xe-P*fe,ie=P=>P*fe;function Ge(P,q,ce,x,I,Y){P.beginPath(),P.moveTo(q+Y,ce),P.arcTo(q+x,ce,q+x,ce+I,Y),P.arcTo(q+x,ce+I,q,ce+I,Y),P.arcTo(q,ce+I,q,ce,Y),P.arcTo(q,ce,q+x,ce,Y),P.closePath()}function $e(P,q,ce){let x=document.createElement("canvas");x.width=Math.max(2,Math.ceil(P*J)),x.height=Math.max(2,Math.ceil(q*J));let I=x.getContext("2d");return I.scale(J,J),ce(I,P,q),{c:x,w:P,h:q}}function w(){let P=ie(Oe.coinR),q=Fv.map(Z=>{let X=P*Z.scale;return $e(X*2+4,X*2+4,(ne,ge,ye)=>{let Se=ge/2,_e=ye/2,ke=vd[Z.ring],Ae=ne.createRadialGradient(Se-X*.25,_e-X*.3,X*.1,Se,_e,X*1.02);Ae.addColorStop(0,ke.lite),Ae.addColorStop(.38,ke.base),Ae.addColorStop(.85,ke.base),Ae.addColorStop(1,ke.dark),ne.fillStyle=Ae,ne.beginPath(),ne.arc(Se,_e,X,0,7),ne.fill(),ne.strokeStyle=ke.dark,ne.globalAlpha=.55,ne.lineWidth=Math.max(1,X*.06),ne.beginPath(),ne.arc(Se,_e,X*.95,0,7),ne.stroke(),ne.globalAlpha=1;let Ze=ke.ink;if(Z.center){let je=vd[Z.center];Ae=ne.createRadialGradient(Se-X*.14,_e-X*.18,X*.05,Se,_e,X*.6),Ae.addColorStop(0,je.lite),Ae.addColorStop(.4,je.base),Ae.addColorStop(.85,je.base),Ae.addColorStop(1,je.dark),ne.fillStyle=Ae,ne.beginPath(),ne.arc(Se,_e,X*.56,0,7),ne.fill(),ne.strokeStyle=je.dark,ne.globalAlpha=.5,ne.lineWidth=Math.max(1,X*.045),ne.beginPath(),ne.arc(Se,_e,X*.56,0,7),ne.stroke(),ne.globalAlpha=1,Ze=je.ink}ne.fillStyle=ke.dark,ne.globalAlpha=.45;for(let je=0;je<12;je++){let We=je/12*Math.PI*2;ne.beginPath(),ne.arc(Se+Math.cos(We)*X*.77,_e+Math.sin(We)*X*.77,X*.05,0,7),ne.fill()}ne.globalAlpha=1;let gt=X*(Z.numeral.length>1?.62:.88);ne.font=`800 ${gt}px Georgia, serif`,ne.textAlign="center",ne.textBaseline="middle",ne.fillStyle="rgba(255,255,255,0.4)",ne.fillText(Z.numeral,Se+X*.03,_e+X*.085),ne.fillStyle=Ze,ne.fillText(Z.numeral,Se,_e+X*.04);let lt=ne.createLinearGradient(Se-X,_e-X,Se+X*.6,_e+X*.6);lt.addColorStop(0,"rgba(255,255,255,0.2)"),lt.addColorStop(.45,"rgba(255,255,255,0)"),ne.fillStyle=lt,ne.beginPath(),ne.arc(Se,_e,X*.98,0,7),ne.fill()})}),ce=Bv.map(Z=>{let X=vd[Z];return $e(P*2+4,P*.7+4,(ne,ge,ye)=>{let Se=P*1.9,_e=P*.34,ke=(ge-Se)/2,Ae=(ye-_e)/2,Ze=ne.createLinearGradient(0,Ae,0,Ae+_e);Ze.addColorStop(0,X.lite),Ze.addColorStop(.45,X.base),Ze.addColorStop(1,X.dark),ne.fillStyle=Ze,Ge(ne,ke,Ae,Se,_e,_e*.35),ne.fill(),ne.strokeStyle="rgba(0,0,0,0.28)",ne.lineWidth=Math.max(1,_e*.06),ne.strokeRect(ke+_e*.2,Ae+_e*.18,Se-_e*.4,_e*.64)})}),x=P*4.6,I=P*2.4,Y=wm.map(Z=>$e(x+4,I+4,X=>{X.fillStyle=Z.bg,Ge(X,2,2,x,I,P*.16),X.fill(),X.fillStyle=Z.band,X.fillRect(2+x*.6,2+I*.06,x*.22,I*.88),X.strokeStyle=Z.dk,X.globalAlpha=.55,X.lineWidth=Math.max(1,P*.05),Ge(X,2+x*.03,2+I*.06,x*.94,I*.88,P*.12),X.stroke(),X.globalAlpha=.5,X.lineWidth=Math.max(1,P*.07),X.beginPath(),X.moveTo(2+x*.16,2+I*.8),X.lineTo(2+x*.16,2+I*.46),X.arc(2+x*.27,2+I*.46,x*.11,Math.PI,0),X.lineTo(2+x*.38,2+I*.8),X.stroke(),X.globalAlpha=1,X.fillStyle=Z.dk,X.textAlign="center",X.textBaseline="middle",X.font=`900 ${Math.max(8,I*.4)}px Georgia, serif`,X.fillText(Z.n,2+x*.88,2+I*.7),X.font=`900 ${Math.max(6,I*.2)}px Georgia, serif`,X.fillText(Z.n,2+x*.1,2+I*.18),X.fillStyle="rgba(0,0,0,0.07)",X.beginPath(),X.moveTo(2+x*.48,2),X.lineTo(2+x*.55,2),X.lineTo(2+x*.5,2+I),X.lineTo(2+x*.44,2+I),X.closePath(),X.fill()})),se=$e(P*3,P*3,(Z,X,ne)=>{let ge=Z.createRadialGradient(X/2,ne/2,P*.2,X/2,ne/2,P*1.45);ge.addColorStop(0,"rgba(26,17,10,0.5)"),ge.addColorStop(1,"rgba(26,17,10,0)"),Z.fillStyle=ge,Z.fillRect(0,0,X,ne)});return{coin:q,edge:ce,bill:Y,halo:se}}function T(P){return P.type==="coin"?De.coin[P.v]:P.type==="edge"?De.edge[P.v]:De.bill[P.v]}function W(P,q,ce,x,I,Y,se,Z){let X=T(q);P.save(),P.globalAlpha=Z,P.translate(ce,x),P.rotate(q.type==="billup"?I+Math.PI/2:I),P.scale(Y*q.s,se*q.s),P.drawImage(X.c,-X.w/2,-X.h/2,X.w,X.h),P.restore()}function F(P){let q=new Path2D,ce=oe(Oe.wall),x=ie(v),I=P?0:oe(Oe.neckTop);return q.moveTo(he(-m),I),q.lineTo(he(-m),oe(Oe.shoulderEnd)),q.quadraticCurveTo(he(-g*.98),oe((Oe.bodyTop+Oe.shoulderEnd)/2),he(-g),oe(Oe.bodyTop)),q.lineTo(he(-g),ce-x),q.quadraticCurveTo(he(-g),ce,he(-g)+x,ce),q.lineTo(he(g)-x,ce),q.quadraticCurveTo(he(g),ce,he(g),ce-x),q.lineTo(he(g),oe(Oe.bodyTop)),q.quadraticCurveTo(he(g*.98),oe((Oe.bodyTop+Oe.shoulderEnd)/2),he(m),oe(Oe.shoulderEnd)),q.lineTo(he(m),I),q.closePath(),q}function S(P){let q=ie(Oe.wall),ce=xe,x=ie(v+Oe.wall),I=ie(g)+q,Y=ie(m)+q,se=ie(.012);P.beginPath(),P.moveTo(re-Y-se,oe(1)),P.lineTo(re-Y,oe(Oe.neckTop)),P.lineTo(re-Y,oe(Oe.shoulderEnd)),P.quadraticCurveTo(re-I*.99,oe((Oe.bodyTop+Oe.shoulderEnd)/2),re-I,oe(Oe.bodyTop)),P.lineTo(re-I,ce-x),P.quadraticCurveTo(re-I,ce,re-I+x,ce),P.lineTo(re+I-x,ce),P.quadraticCurveTo(re+I,ce,re+I,ce-x),P.lineTo(re+I,oe(Oe.bodyTop)),P.quadraticCurveTo(re+I*.99,oe((Oe.bodyTop+Oe.shoulderEnd)/2),re+Y,oe(Oe.shoulderEnd)),P.lineTo(re+Y,oe(Oe.neckTop)),P.lineTo(re+Y+se,oe(1))}function C(){let P=U.getContext("2d");P.setTransform(J,0,0,J,0,0),P.clearRect(0,0,j,Q);let q=P.createLinearGradient(0,0,0,xe);q.addColorStop(0,`rgba(${a.beam},0.13)`),q.addColorStop(.75,`rgba(${a.beam},0.05)`),q.addColorStop(1,`rgba(${a.beam},0)`),P.fillStyle=q,P.beginPath(),P.moveTo(re-ie(m)*1.6,0),P.lineTo(re+ie(m)*1.6,0),P.lineTo(re+ie(g)*1.8,xe+ie(.03)),P.lineTo(re-ie(g)*1.8,xe+ie(.03)),P.closePath(),P.fill(),P.save(),P.translate(re,xe+ie(.012)),P.scale(1,.18);let ce=P.createRadialGradient(0,0,ie(.05),0,0,ie(.56));ce.addColorStop(0,`rgba(${a.beam},0.22)`),ce.addColorStop(1,`rgba(${a.beam},0)`),P.fillStyle=ce,P.beginPath(),P.arc(0,0,ie(.56),0,7),P.fill(),P.restore(),P.save(),P.translate(re,xe+ie(.012)),P.scale(1,.16);let x=P.createRadialGradient(0,0,ie(.02),0,0,ie(.36));x.addColorStop(0,"rgba(0,0,0,0.45)"),x.addColorStop(1,"rgba(0,0,0,0)"),P.fillStyle=x,P.beginPath(),P.arc(0,0,ie(.36),0,7),P.fill(),P.restore(),P.save(),P.clip(Re);let I=P.createLinearGradient(0,oe(1),0,xe);I.addColorStop(0,"rgba(175,205,240,0.12)"),I.addColorStop(.7,"rgba(150,180,220,0.06)"),I.addColorStop(1,"rgba(120,150,200,0.10)"),P.fillStyle=I,P.fillRect(0,0,j,Q);let Y=P.createLinearGradient(0,oe(Oe.wall+.06),0,oe(Oe.wall));Y.addColorStop(0,"rgba(10,15,40,0)"),Y.addColorStop(1,"rgba(10,15,40,0.30)"),P.fillStyle=Y,P.fillRect(0,oe(Oe.wall+.06),j,ie(.06)),P.restore()}function z(){let P=te.getContext("2d");P.setTransform(J,0,0,J,0,0),P.clearRect(0,0,j,Q),S(P),P.strokeStyle="rgba(205,232,255,0.55)",P.lineWidth=Math.max(1.5,ie(.007)),P.stroke(),P.strokeStyle="rgba(255,255,255,0.10)",P.lineWidth=Math.max(1,ie(.004)),P.stroke(Re);let q=P.createLinearGradient(0,oe(.7),0,oe(.08));q.addColorStop(0,"rgba(255,255,255,0.16)"),q.addColorStop(1,"rgba(255,255,255,0.02)"),P.fillStyle=q,Ge(P,he(-g*.72),oe(.7),ie(.055),ie(.62),ie(.027)),P.fill(),q=P.createLinearGradient(0,oe(.62),0,oe(.16)),q.addColorStop(0,"rgba(255,255,255,0.09)"),q.addColorStop(1,"rgba(255,255,255,0.01)"),P.fillStyle=q,Ge(P,he(g*.66),oe(.62),ie(.028),ie(.46),ie(.014)),P.fill(),P.strokeStyle="rgba(255,255,255,0.14)",P.lineWidth=ie(.016),P.beginPath(),P.moveTo(he(-g*.9),oe(Oe.bodyTop+.01)),P.quadraticCurveTo(he(-g*.8),oe(Oe.shoulderEnd-.005),he(-m*1.15),oe(Oe.shoulderEnd+.015)),P.stroke();let ce=ie(Oe.wall);P.fillStyle="rgba(255,255,255,0.07)",P.strokeStyle="rgba(215,240,255,0.6)",P.lineWidth=Math.max(1,ie(.005)),Ge(P,re-ie(m)-ce*1.5,oe(1),(ie(m)+ce*1.5)*2,ie(.03),ie(.008)),P.fill(),P.stroke(),P.strokeStyle="rgba(215,240,255,0.35)",P.beginPath(),P.ellipse(re,oe(.995),ie(m)*.92,ie(.012),0,0,Math.PI,!1),P.stroke();let x=P.createRadialGradient(j/2,Q*.42,Math.min(j,Q)*.35,j/2,Q*.5,Math.max(j,Q)*.75);x.addColorStop(0,"rgba(4,6,20,0)"),x.addColorStop(1,"rgba(2,3,12,0.42)"),P.fillStyle=x,P.fillRect(0,0,j,Q)}let L=new Set,ee=0,V=[],K=[],de=[],Me=[],me=0,Ee=.03;function Ue(P){let q=E[P],ce=(q.out?B:$).getContext("2d");ce.setTransform(J,0,0,J,0,0);let x=T(q),I=he(q.x),Y=oe(q.y);ce.drawImage(De.halo.c,I-x.w*.72,Y-x.h*.72,x.w*1.44,x.h*1.44),W(ce,q,I,Y,q.rot,1,1,1)}function Fe(){if(De){for(let P of[$,B]){let q=P.getContext("2d");q.setTransform(J,0,0,J,0,0),q.clearRect(0,0,j,Q)}[...L].sort((P,q)=>P-q).forEach(Ue)}}function Qe(P){ee=Math.max(0,Math.min(E.length,P)),V.length=0;let q=[...L].filter(x=>x>=ee).sort((x,I)=>I-x);if(q.length){for(let x=0;x<q.length;x++)de.push({i:q[x],t:-x*.02}),L.delete(q[x]);Fe()}let ce=new Set(K.map(x=>x.i));for(let x=0;x<ee;x++)!L.has(x)&&!ce.has(x)&&V.push(x);if(V.length){let x=Math.min(4.2,Math.max(.7,.4+V.length*.055));Ee=Math.max(.02,x/V.length),me=Ee}En()}function ct(){let P=V.shift(),q=E[P],ce=!!q.out,x=(ce?1.04:1.1)+s()*.12,I=Math.max(.02,m-Oe.coinR*1.2);K.push({i:P,t:0,dur:Math.sqrt(2*Math.max(.15,x-q.y)/Oe.gravity),fromX:ce?q.x+(s()-.5)*.05:(s()-.5)*2*I,fromY:x,spin:(s()-.5)*(ce?7:9),rot0:s()*Math.PI*2})}function rt(){let P=ie(.06),q=re-ie(Oe.jarW/2)-P,ce=oe(1.03)-P,x=(ie(Oe.jarW/2)+P)*2,I=xe+ie(.02)-ce,Y=document.createElement("canvas");Y.width=Math.max(2,Math.ceil(x*J)),Y.height=Math.max(2,Math.ceil(I*J));let se=Y.getContext("2d");return se.drawImage($,q*J,ce*J,x*J,I*J,0,0,Y.width,Y.height),se.drawImage(te,q*J,ce*J,x*J,I*J,0,0,Y.width,Y.height),{c:Y,w:x,h:I}}function be(){if(!De)return;let P=Math.min(4,h);if(u.length!==P&&(u.length=0,P>0)){let q=$.getContext("2d");q.setTransform(J,0,0,J,0,0),q.clearRect(0,0,j,Q);for(let x=0;x<M.nIn;x++)Ue(x);let ce=rt();for(let x=0;x<P;x++){let I=h-P+x;u.push({...ce,k:I%4,t:1})}Fe()}}function Ve(){let P=rt();if(h++,u.length>=4&&u.shift(),u.push({...P,k:(h-1)%4,t:0}),ee=0,V.length=0,K.length=0,de.length=0,L.clear(),Fe(),bn.clear(),Ke=!1,_t=!1,o.blip(),t({type:"event",kind:"rolloverDone",jarPct:0}),d=Math.max(0,d-1),d>0)wn(200);else if(p>=0){let q=p;p=-1,Qe(R(q))}En()}function Xe(P=90){if(i)return;let q=a.confetti;for(let ce=0;ce<P;ce++){let x=-Math.PI/2+(s()-.5)*1.6,I=ie(.55)*(.5+s());Me.push({x:he((s()-.5)*m*1.6),y:oe(Oe.neckTop)+(s()-.5)*ie(.04),vx:Math.cos(x)*I,vy:Math.sin(x)*I,life:1.5+s()*.5,decay:.32,gravMul:.4,rot:s()*Math.PI,spin:(s()-.5)*10,size:ie(.009)+s()*ie(.011),color:q[ce%q.length]})}En()}function Xt(P,q,ce=4){if(!i)for(let x=0;x<ce&&Me.length<240;x++){let I=-Math.PI/2+(s()-.5)*2.2,Y=ie(.25)*(.4+s()*.8);Me.push({x:P,y:q,vx:Math.cos(I)*Y,vy:Math.sin(I)*Y,life:1,rot:s()*Math.PI,size:ie(.008)+s()*ie(.008)})}}let Be=.24;function tt(P){let q=!1;if(V.length){for(me+=P;me>=Ee&&V.length;)me-=Ee,ct();q=!0}for(let x=K.length-1;x>=0;x--){let I=K[x];if(I.t+=P,q=!0,I.t>=I.dur+Be)if(K.splice(x,1),I.i>=ee)de.push({i:I.i,t:0});else{L.add(I.i),Ue(I.i),o.clink();let Y=E[I.i],se=Math.max(0,Math.min(1,(O(L.size)-75)/25));Xt(he(Y.x),oe(Y.y),4+Math.round(se*4))}}for(let x=de.length-1;x>=0;x--)de[x].t+=P,q=!0,de[x].t>.45&&de.splice(x,1);for(let x of u)x.t<.9&&(x.t+=P,q=!0);let ce=ie(2.2);for(let x=Me.length-1;x>=0;x--){let I=Me[x];if(I.life-=P*(I.decay!==void 0?I.decay:2.4),q=!0,I.life<=0){Me.splice(x,1);continue}I.vy+=ce*(I.gravMul!==void 0?I.gravMul:1)*P,I.x+=I.vx*P,I.y+=I.vy*P,I.rot+=P*(I.spin!==void 0?I.spin:6)}return q}function Je(P){for(let q of K){let ce=E[q.i];if(!!ce.out!==P)continue;let x,I,Y,se=1,Z=1;if(q.t<q.dur){let X=Math.min(1,q.t/q.dur),ne=X*X*(3-2*X);if(x=q.fromX+(ce.x-q.fromX)*Math.min(1,ne/.9),I=Math.max(ce.y,q.fromY-.5*Oe.gravity*q.t*q.t),!P){let ge=ce.type==="bill"||ce.type==="billup"?.088:.038,ye=_(Math.min(.97,I))-ge-.004;ye>0&&(x=Math.max(-ye,Math.min(ye,x)))}Y=q.rot0+q.spin*q.t+(ce.rot-q.rot0-q.spin*q.dur)*(X>.6?(X-.6)/.4:0)}else{let X=q.t-q.dur;x=ce.x,I=ce.y+.028*Math.exp(-X*9)*Math.abs(Math.sin(X*22)),Y=ce.rot;let ne=.2*Math.exp(-X*13);se=1+ne,Z=1-ne}W(N,ce,he(x),oe(I),Y,se,Z,1)}for(let q of de){let ce=E[q.i];if(!!ce.out!==P)continue;if(q.t<0){W(N,ce,he(ce.x),oe(ce.y),ce.rot,1,1,1);continue}let x=q.t/.45;W(N,ce,he(ce.x),oe(ce.y+x*x*.5),ce.rot+x,1,1,1-x)}}function Zt(){if(De){N.setTransform(J,0,0,J,0,0),N.clearRect(0,0,j,Q),N.drawImage(U,0,0,j,Q);for(let P of u){let q=i?1:Math.min(1,P.t/.9),ce=q*q*(3-2*q),x=[{dxr:.42,row:0},{dxr:.56,row:0},{dxr:.7,row:0},{dxr:.56,row:1}][P.k%4],I=.34,Y=re+fe*x.dxr,se=xe-fe*(.38+x.row*I*.92),Z=re+(Y-re)*ce,X=xe+(se-xe)*ce,ne=1+(I-1)*ce,ge=P.w*ne,ye=P.h*ne;N.save(),N.globalAlpha=.94,N.fillStyle="rgba(0,0,0,0.32)",N.beginPath(),N.ellipse(Z,X,ge*.42,ye*.045,0,0,7),N.fill(),N.drawImage(P.c,Z-ge/2,X-ye,ge,ye),N.restore()}N.save(),N.clip(Ie),N.drawImage($,0,0,j,Q),Je(!1),N.restore(),N.drawImage(B,0,0,j,Q),Je(!0);for(let P of Me){if(N.save(),N.globalAlpha=Math.max(0,Math.min(1,P.life)),N.translate(P.x,P.y),N.rotate(P.rot),P.color)N.fillStyle=P.color,N.fillRect(-P.size,-P.size*.6,P.size*2,P.size*1.2);else{N.fillStyle="#ffe9a8";let q=P.size*(1.6-P.life*.6);N.fillRect(-q,-q/3,q*2,q/1.5),N.fillRect(-q/3,-q,q/1.5,q*2)}N.restore()}N.drawImage(te,0,0,j,Q)}}let ft=0,k=0,Tt=!1,st=1/60,Ke=!1,_t=!1,fn=[25,50,75,125,150,175],bn=new Set,Tn=!1;function Gn(P){if(ft=0,Tt)return;let q=Math.min(.05,(P-k)/1e3)||.016;k=P,st+=(q-st)*.05;let ce=tt(q);Zt();let x=O(L.size);for(let I of fn)x>=I&&x<(I<100?99.9:199.9)&&!bn.has(I)?(bn.add(I),Xe(28),o.blip(),t({type:"event",kind:"milestone",jarPct:I/200})):x<I-8&&bn.delete(I);L.size>=M.nIn&&M.nIn>0&&K.length===0&&!Ke?(Ke=!0,Xe(),o.chime()):L.size<M.nIn*.95&&(Ke=!1),L.size===E.length&&E.length>M.nIn&&K.length===0&&d>0&&!_t?(_t=!0,Xe(),o.chime(),t({type:"event",kind:"vesselFull",jarPct:1}),f=P+(i?1e3:2300)):x<190&&(_t=!1,d===0&&(f=-1)),f>0&&P>=f&&(f=-1,Ve()),Tn||(Tn=!0,r.ready()),ft=ce||f>0?requestAnimationFrame(Gn):0}function En(){!ft&&!Tt&&(k=performance.now(),ft=requestAnimationFrame(Gn))}function Vn(){if(j=e.clientWidth,Q=e.clientHeight,!j||!Q)return;J=Math.min(devicePixelRatio||1,Oe.dprMax);for(let I of[H,$,B,U,te])I.width=Math.ceil(j*J),I.height=Math.ceil(Q*J);H.style.width=j+"px",H.style.height=Q+"px";let P=c.top+8,q=c.bottom+26,ce=Math.max(160,Q-P-q);fe=Math.min(ce*.96,j*1.55),re=((c.left||0)+(j-(c.right||0)))/2,xe=Q-q-ce*.02,Ie=F(!0),Re=F(!1),De=w(),C(),z(),Fe();let x=u.length;u.length=0,(x||h>0)&&be(),Zt()}let pr=0;addEventListener("resize",()=>{clearTimeout(pr),pr=setTimeout(Vn,120)});function wn(P){P=Math.min(200,Math.max(0,Math.round(P||0))),ee=R(P),V.length=0,K.length=0,de.length=0,L.clear();for(let q=0;q<ee;q++)L.add(q);Fe(),Ke=ee>=M.nIn&&ee>0,_t=ee===E.length&&E.length>M.nIn,f=_t&&d>0?performance.now()+2500:-1,bn.clear();for(let q of fn)P>=q&&bn.add(q);Zt(),f>0&&En()}function fr(){if(d>0){h+=d,d=0;let P=p>=0?p:0;return p=-1,f=-1,P}return null}function mr(){return Math.round(O(ee))}function Wi(P){o.tada(),Xe((+P.deltaPct||0)>=.1?44:18);let q=Math.min(1,Math.max(0,+P.jarPctAfter||0))*200,ce=Math.max(0,Math.floor(P.rollovers||0));ce>0?(d+=ce,p=q,Qe(E.length)):d>0?p=q:Qe(R(q))}function Mi(P,q){d=0,p=-1,f=-1,h=Math.max(0,Math.floor(P.bankedJars||0)),be();let ce=Math.min(1,Math.max(0,+P.jarPct||0))*200;q?wn(ce):Qe(R(ce))}function os(P){if(P.insets&&(c={top:0,bottom:0,...P.insets},Vn()),P.theme!==void 0){let q=Dr.find(ce=>ce.key===P.theme);q&&(a=q,ta(q),fe>0&&(C(),z(),Zt()))}if(P.sound!==void 0&&o.setCoins(!!P.sound),P.tipSound!==void 0&&o.setFanfare(!!P.tipSound),P.notes!==void 0&&!!P.notes!==l){l=!!P.notes;let q=fr(),ce=q!==null?q:mr();M=y(),E=M.items,wn(ce),be()}}function Wn(P){P=!!P,P!==Tt&&(Tt=P,Tt?ft&&(cancelAnimationFrame(ft),ft=0):(En(),Zt()))}function Dn(){Xe(),o.chime(),En()}let Xi=Math.min(1,Math.max(0,r.state&&r.state.jarPct||0))*200;return Vn(),be(),wn(Xi),Tn||(Tn=!0,r.ready()),{applyTip:Wi,syncState:Mi,setConfig:os,setPaused:Wn,celebrate:Dn,jarPct:()=>Math.min(1,Math.max(0,O(ee)/200)),perf:()=>({fps:Tt?0:ft?Math.round(1/st):60,quality:ft?"2d":"idle"})}}var xi=Id(),ni=null,ia=[],Rm=!1,Cm=!1;function _d(){ni&&ni.setPaused(Rm||Cm)}var zv=()=>.01+Math.random()*.035;function Hv(){if(!ni)return;let r=ni.jarPct(),e=zv(),t=r+e,n=0;t>=1&&(n=1,t-=1),ni.applyTip({deltaPct:e,jarPctAfter:t,rollovers:n})}function Im(r){switch(r.type){case"init":{if(ni)return;let e=r.config||{},t=r.state||{},n=!!e.reducedMotion||matchMedia&&matchMedia("(prefers-reduced-motion: reduce)").matches,i={host:document.getElementById("stage"),config:e,state:t,reduced:n,emit:xi.emit,ready:()=>{xi.markReady();let s=ia;ia=[];for(let a of s)Im(a)}};ni=(r.renderer==="2d"?Am:Em)(i),_d();break}case"tip":if(!xi.isReady){ia.push(r);break}ni.applyTip(r);break;case"syncState":if(!xi.isReady){ia.push(r);break}ni.syncState(r.state||{},!!r.instant);break;case"setConfig":if(!xi.isReady){ia.push(r);break}ni.setConfig(r.config||{});break;case"setPaused":Rm=!!r.paused,_d();break;case"celebrate":if(!xi.isReady){ia.push(r);break}ni.celebrate(r);break;case"demoPulse":xi.isReady&&Hv();break;default:break}}xi.onMessage=Im;document.addEventListener("visibilitychange",()=>{Cm=document.hidden,_d()});setInterval(()=>{ni&&xi.isReady&&xi.emit({type:"perf",...ni.perf()})},5e3);xi.emit({type:"hello",protocol:2});})();
