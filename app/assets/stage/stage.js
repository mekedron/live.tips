(()=>{function Hh(){let i=!1,e=n=>{let r=JSON.stringify({v:2,...n});window.LiveTips&&window.LiveTips.postMessage?window.LiveTips.postMessage(r):window.parent!==window?window.parent.postMessage({liveTipsStage:r},window.location.origin):console.log("[stage\u2192host]",r)},t={emit:e,onMessage:null,markReady(){i||(i=!0,e({type:"ready"}))},get isReady(){return i}};return window.__stage={dispatch(n){let r=null;try{r=typeof n=="string"?JSON.parse(n):n}catch(a){e({type:"error",message:"unparseable message: "+a,fatal:!1});return}if(!r||typeof r.type!="string"){e({type:"error",message:"message without type",fatal:!1});return}try{t.onMessage&&t.onMessage(r)}catch(a){e({type:"error",message:`handling '${r.type}': ${a&&a.stack||a}`,fatal:!1})}}},addEventListener("error",n=>{e({type:"error",message:String(n.message||n),fatal:!i})}),addEventListener("unhandledrejection",n=>{let r=n.reason;e({type:"error",message:"rejection: "+String(r&&r.message||r),fatal:!1})}),t}/**
 * @license
 * Copyright 2010-2025 Three.js Authors
 * SPDX-License-Identifier: MIT
 */var _u=0,dc=1,yu=2;var pc=1,xu=2,li=3,Wn=0,zt=1,Pt=2,ci=0,Er=1,Xn=2,fc=3,mc=4,Mu=5,ca=100,Su=101,bu=102,Tu=103,Eu=104,wu=200,Au=201,Ru=202,Cu=203,Iu=204,Pu=205,Lu=206,Du=207,Uu=208,Nu=209,Fu=210,Ou=211,Bu=212,ku=213,zu=214,Oo=0,Bo=1,ko=2,os=3,zo=4,Ho=5,Go=6,Vo=7,Hu=0,Gu=1,Vu=2,Di=0,Wu=1,Xu=2,ju=3,Wo=4,qu=5,Yu=6,Zu=7;var gc=300,ha=301,wr=302,Xo=303,jo=304,ls=306,$i=1e3,ea=1001,Zs=1002,si=1003,Ju=1004;var cs=1005;var oi=1006,qo=1007;var Ar=1008;var hi=1009,vc=1010,_c=1011,ua=1012,Yo=1013,Rr=1014,jn=1015,da=1016,Zo=1017,Jo=1018,pa=1020,yc=35902,xc=35899,Ku=1021,$u=1022,qn=1023,hs=1026,us=1027,Ko=1028,$o=1029,Qu=1030,Mc=1031;var Sc=1033,Qo=33776,el=33777,tl=33778,nl=33779,bc=35840,Tc=35841,Ec=35842,wc=35843,Ac=36196,Rc=37492,Cc=37496,Ic=37808,Pc=37809,Lc=37810,Dc=37811,Uc=37812,Nc=37813,Fc=37814,Oc=37815,Bc=37816,kc=37817,zc=37818,Hc=37819,Gc=37820,Vc=37821,Wc=36492,Xc=36494,jc=36495,qc=36283,Yc=36284,Zc=36285,Jc=36286;var Fa=2300,Js=2301,Ys=2302,ec=2400,tc=2401,nc=2402;var ed=3201;var td=0,nd=1,Cr="",Xt="srgb",xr="srgb-linear",Oa="linear",ft="srgb";var yr=7680;var id=512,rd=513,ad=514,Kc=515,sd=516,od=517,ld=518,cd=519,ic=35044,$c=35048;var Qc="300 es",Ai=2e3,Ba=2001;var Ri=class{addEventListener(e,t){this._listeners===void 0&&(this._listeners={});let n=this._listeners;n[e]===void 0&&(n[e]=[]),n[e].indexOf(t)===-1&&n[e].push(t)}hasEventListener(e,t){let n=this._listeners;return n!==void 0&&n[e]!==void 0&&n[e].indexOf(t)!==-1}removeEventListener(e,t){let n=this._listeners;if(n===void 0)return;let r=n[e];if(r!==void 0){let a=r.indexOf(t);a!==-1&&r.splice(a,1)}}dispatchEvent(e){let t=this._listeners;if(t===void 0)return;let n=t[e.type];if(n!==void 0){e.target=this;let r=n.slice(0);for(let a=0,s=r.length;a<s;a++)r[a].call(this,e);e.target=null}}},rn=["00","01","02","03","04","05","06","07","08","09","0a","0b","0c","0d","0e","0f","10","11","12","13","14","15","16","17","18","19","1a","1b","1c","1d","1e","1f","20","21","22","23","24","25","26","27","28","29","2a","2b","2c","2d","2e","2f","30","31","32","33","34","35","36","37","38","39","3a","3b","3c","3d","3e","3f","40","41","42","43","44","45","46","47","48","49","4a","4b","4c","4d","4e","4f","50","51","52","53","54","55","56","57","58","59","5a","5b","5c","5d","5e","5f","60","61","62","63","64","65","66","67","68","69","6a","6b","6c","6d","6e","6f","70","71","72","73","74","75","76","77","78","79","7a","7b","7c","7d","7e","7f","80","81","82","83","84","85","86","87","88","89","8a","8b","8c","8d","8e","8f","90","91","92","93","94","95","96","97","98","99","9a","9b","9c","9d","9e","9f","a0","a1","a2","a3","a4","a5","a6","a7","a8","a9","aa","ab","ac","ad","ae","af","b0","b1","b2","b3","b4","b5","b6","b7","b8","b9","ba","bb","bc","bd","be","bf","c0","c1","c2","c3","c4","c5","c6","c7","c8","c9","ca","cb","cc","cd","ce","cf","d0","d1","d2","d3","d4","d5","d6","d7","d8","d9","da","db","dc","dd","de","df","e0","e1","e2","e3","e4","e5","e6","e7","e8","e9","ea","eb","ec","ed","ee","ef","f0","f1","f2","f3","f4","f5","f6","f7","f8","f9","fa","fb","fc","fd","fe","ff"],Gh=1234567,$r=Math.PI/180,ta=180/Math.PI;function Ir(){let i=4294967295*Math.random()|0,e=4294967295*Math.random()|0,t=4294967295*Math.random()|0,n=4294967295*Math.random()|0;return(rn[255&i]+rn[i>>8&255]+rn[i>>16&255]+rn[i>>24&255]+"-"+rn[255&e]+rn[e>>8&255]+"-"+rn[e>>16&15|64]+rn[e>>24&255]+"-"+rn[63&t|128]+rn[t>>8&255]+"-"+rn[t>>16&255]+rn[t>>24&255]+rn[255&n]+rn[n>>8&255]+rn[n>>16&255]+rn[n>>24&255]).toLowerCase()}function it(i,e,t){return Math.max(e,Math.min(t,i))}function rc(i,e){return(i%e+e)%e}function Da(i,e,t){return(1-t)*i+t*e}function Kr(i,e){switch(e.constructor){case Float32Array:return i;case Uint32Array:return i/4294967295;case Uint16Array:return i/65535;case Uint8Array:return i/255;case Int32Array:return Math.max(i/2147483647,-1);case Int16Array:return Math.max(i/32767,-1);case Int8Array:return Math.max(i/127,-1);default:throw new Error("Invalid component type.")}}function dn(i,e){switch(e.constructor){case Float32Array:return i;case Uint32Array:return Math.round(4294967295*i);case Uint16Array:return Math.round(65535*i);case Uint8Array:return Math.round(255*i);case Int32Array:return Math.round(2147483647*i);case Int16Array:return Math.round(32767*i);case Int8Array:return Math.round(127*i);default:throw new Error("Invalid component type.")}}var In={DEG2RAD:$r,RAD2DEG:ta,generateUUID:Ir,clamp:it,euclideanModulo:rc,mapLinear:function(i,e,t,n,r){return n+(i-e)*(r-n)/(t-e)},inverseLerp:function(i,e,t){return i!==e?(t-i)/(e-i):0},lerp:Da,damp:function(i,e,t,n){return Da(i,e,1-Math.exp(-t*n))},pingpong:function(i,e=1){return e-Math.abs(rc(i,2*e)-e)},smoothstep:function(i,e,t){return i<=e?0:i>=t?1:(i=(i-e)/(t-e))*i*(3-2*i)},smootherstep:function(i,e,t){return i<=e?0:i>=t?1:(i=(i-e)/(t-e))*i*i*(i*(6*i-15)+10)},randInt:function(i,e){return i+Math.floor(Math.random()*(e-i+1))},randFloat:function(i,e){return i+Math.random()*(e-i)},randFloatSpread:function(i){return i*(.5-Math.random())},seededRandom:function(i){i!==void 0&&(Gh=i);let e=Gh+=1831565813;return e=Math.imul(e^e>>>15,1|e),e^=e+Math.imul(e^e>>>7,61|e),((e^e>>>14)>>>0)/4294967296},degToRad:function(i){return i*$r},radToDeg:function(i){return i*ta},isPowerOfTwo:function(i){return!(i&i-1)&&i!==0},ceilPowerOfTwo:function(i){return Math.pow(2,Math.ceil(Math.log(i)/Math.LN2))},floorPowerOfTwo:function(i){return Math.pow(2,Math.floor(Math.log(i)/Math.LN2))},setQuaternionFromProperEuler:function(i,e,t,n,r){let a=Math.cos,s=Math.sin,o=a(t/2),c=s(t/2),l=a((e+n)/2),h=s((e+n)/2),u=a((e-n)/2),d=s((e-n)/2),p=a((n-e)/2),m=s((n-e)/2);switch(r){case"XYX":i.set(o*h,c*u,c*d,o*l);break;case"YZY":i.set(c*d,o*h,c*u,o*l);break;case"ZXZ":i.set(c*u,c*d,o*h,o*l);break;case"XZX":i.set(o*h,c*m,c*p,o*l);break;case"YXY":i.set(c*p,o*h,c*m,o*l);break;case"ZYZ":i.set(c*m,c*p,o*h,o*l);break;default:console.warn("THREE.MathUtils: .setQuaternionFromProperEuler() encountered an unknown order: "+r)}},normalize:dn,denormalize:Kr},pe=class i{constructor(e=0,t=0){i.prototype.isVector2=!0,this.x=e,this.y=t}get width(){return this.x}set width(e){this.x=e}get height(){return this.y}set height(e){this.y=e}set(e,t){return this.x=e,this.y=t,this}setScalar(e){return this.x=e,this.y=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;default:throw new Error("index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;default:throw new Error("index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y)}copy(e){return this.x=e.x,this.y=e.y,this}add(e){return this.x+=e.x,this.y+=e.y,this}addScalar(e){return this.x+=e,this.y+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this}subScalar(e){return this.x-=e,this.y-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this}multiply(e){return this.x*=e.x,this.y*=e.y,this}multiplyScalar(e){return this.x*=e,this.y*=e,this}divide(e){return this.x/=e.x,this.y/=e.y,this}divideScalar(e){return this.multiplyScalar(1/e)}applyMatrix3(e){let t=this.x,n=this.y,r=e.elements;return this.x=r[0]*t+r[3]*n+r[6],this.y=r[1]*t+r[4]*n+r[7],this}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this}clamp(e,t){return this.x=it(this.x,e.x,t.x),this.y=it(this.y,e.y,t.y),this}clampScalar(e,t){return this.x=it(this.x,e,t),this.y=it(this.y,e,t),this}clampLength(e,t){let n=this.length();return this.divideScalar(n||1).multiplyScalar(it(n,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this}negate(){return this.x=-this.x,this.y=-this.y,this}dot(e){return this.x*e.x+this.y*e.y}cross(e){return this.x*e.y-this.y*e.x}lengthSq(){return this.x*this.x+this.y*this.y}length(){return Math.sqrt(this.x*this.x+this.y*this.y)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)}normalize(){return this.divideScalar(this.length()||1)}angle(){return Math.atan2(-this.y,-this.x)+Math.PI}angleTo(e){let t=Math.sqrt(this.lengthSq()*e.lengthSq());if(t===0)return Math.PI/2;let n=this.dot(e)/t;return Math.acos(it(n,-1,1))}distanceTo(e){return Math.sqrt(this.distanceToSquared(e))}distanceToSquared(e){let t=this.x-e.x,n=this.y-e.y;return t*t+n*n}manhattanDistanceTo(e){return Math.abs(this.x-e.x)+Math.abs(this.y-e.y)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this}lerpVectors(e,t,n){return this.x=e.x+(t.x-e.x)*n,this.y=e.y+(t.y-e.y)*n,this}equals(e){return e.x===this.x&&e.y===this.y}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this}rotateAround(e,t){let n=Math.cos(t),r=Math.sin(t),a=this.x-e.x,s=this.y-e.y;return this.x=a*n-s*r+e.x,this.y=a*r+s*n+e.y,this}random(){return this.x=Math.random(),this.y=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y}},Nt=class{constructor(e=0,t=0,n=0,r=1){this.isQuaternion=!0,this._x=e,this._y=t,this._z=n,this._w=r}static slerpFlat(e,t,n,r,a,s,o){let c=n[r+0],l=n[r+1],h=n[r+2],u=n[r+3],d=a[s+0],p=a[s+1],m=a[s+2],v=a[s+3];if(o===0)return e[t+0]=c,e[t+1]=l,e[t+2]=h,void(e[t+3]=u);if(o===1)return e[t+0]=d,e[t+1]=p,e[t+2]=m,void(e[t+3]=v);if(u!==v||c!==d||l!==p||h!==m){let f=1-o,g=c*d+l*p+h*m+u*v,y=g>=0?1:-1,x=1-g*g;if(x>Number.EPSILON){let R=Math.sqrt(x),C=Math.atan2(R,g*y);f=Math.sin(f*C)/R,o=Math.sin(o*C)/R}let S=o*y;if(c=c*f+d*S,l=l*f+p*S,h=h*f+m*S,u=u*f+v*S,f===1-o){let R=1/Math.sqrt(c*c+l*l+h*h+u*u);c*=R,l*=R,h*=R,u*=R}}e[t]=c,e[t+1]=l,e[t+2]=h,e[t+3]=u}static multiplyQuaternionsFlat(e,t,n,r,a,s){let o=n[r],c=n[r+1],l=n[r+2],h=n[r+3],u=a[s],d=a[s+1],p=a[s+2],m=a[s+3];return e[t]=o*m+h*u+c*p-l*d,e[t+1]=c*m+h*d+l*u-o*p,e[t+2]=l*m+h*p+o*d-c*u,e[t+3]=h*m-o*u-c*d-l*p,e}get x(){return this._x}set x(e){this._x=e,this._onChangeCallback()}get y(){return this._y}set y(e){this._y=e,this._onChangeCallback()}get z(){return this._z}set z(e){this._z=e,this._onChangeCallback()}get w(){return this._w}set w(e){this._w=e,this._onChangeCallback()}set(e,t,n,r){return this._x=e,this._y=t,this._z=n,this._w=r,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._w)}copy(e){return this._x=e.x,this._y=e.y,this._z=e.z,this._w=e.w,this._onChangeCallback(),this}setFromEuler(e,t=!0){let n=e._x,r=e._y,a=e._z,s=e._order,o=Math.cos,c=Math.sin,l=o(n/2),h=o(r/2),u=o(a/2),d=c(n/2),p=c(r/2),m=c(a/2);switch(s){case"XYZ":this._x=d*h*u+l*p*m,this._y=l*p*u-d*h*m,this._z=l*h*m+d*p*u,this._w=l*h*u-d*p*m;break;case"YXZ":this._x=d*h*u+l*p*m,this._y=l*p*u-d*h*m,this._z=l*h*m-d*p*u,this._w=l*h*u+d*p*m;break;case"ZXY":this._x=d*h*u-l*p*m,this._y=l*p*u+d*h*m,this._z=l*h*m+d*p*u,this._w=l*h*u-d*p*m;break;case"ZYX":this._x=d*h*u-l*p*m,this._y=l*p*u+d*h*m,this._z=l*h*m-d*p*u,this._w=l*h*u+d*p*m;break;case"YZX":this._x=d*h*u+l*p*m,this._y=l*p*u+d*h*m,this._z=l*h*m-d*p*u,this._w=l*h*u-d*p*m;break;case"XZY":this._x=d*h*u-l*p*m,this._y=l*p*u-d*h*m,this._z=l*h*m+d*p*u,this._w=l*h*u+d*p*m;break;default:console.warn("THREE.Quaternion: .setFromEuler() encountered an unknown order: "+s)}return t===!0&&this._onChangeCallback(),this}setFromAxisAngle(e,t){let n=t/2,r=Math.sin(n);return this._x=e.x*r,this._y=e.y*r,this._z=e.z*r,this._w=Math.cos(n),this._onChangeCallback(),this}setFromRotationMatrix(e){let t=e.elements,n=t[0],r=t[4],a=t[8],s=t[1],o=t[5],c=t[9],l=t[2],h=t[6],u=t[10],d=n+o+u;if(d>0){let p=.5/Math.sqrt(d+1);this._w=.25/p,this._x=(h-c)*p,this._y=(a-l)*p,this._z=(s-r)*p}else if(n>o&&n>u){let p=2*Math.sqrt(1+n-o-u);this._w=(h-c)/p,this._x=.25*p,this._y=(r+s)/p,this._z=(a+l)/p}else if(o>u){let p=2*Math.sqrt(1+o-n-u);this._w=(a-l)/p,this._x=(r+s)/p,this._y=.25*p,this._z=(c+h)/p}else{let p=2*Math.sqrt(1+u-n-o);this._w=(s-r)/p,this._x=(a+l)/p,this._y=(c+h)/p,this._z=.25*p}return this._onChangeCallback(),this}setFromUnitVectors(e,t){let n=e.dot(t)+1;return n<1e-8?(n=0,Math.abs(e.x)>Math.abs(e.z)?(this._x=-e.y,this._y=e.x,this._z=0,this._w=n):(this._x=0,this._y=-e.z,this._z=e.y,this._w=n)):(this._x=e.y*t.z-e.z*t.y,this._y=e.z*t.x-e.x*t.z,this._z=e.x*t.y-e.y*t.x,this._w=n),this.normalize()}angleTo(e){return 2*Math.acos(Math.abs(it(this.dot(e),-1,1)))}rotateTowards(e,t){let n=this.angleTo(e);if(n===0)return this;let r=Math.min(1,t/n);return this.slerp(e,r),this}identity(){return this.set(0,0,0,1)}invert(){return this.conjugate()}conjugate(){return this._x*=-1,this._y*=-1,this._z*=-1,this._onChangeCallback(),this}dot(e){return this._x*e._x+this._y*e._y+this._z*e._z+this._w*e._w}lengthSq(){return this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w}length(){return Math.sqrt(this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w)}normalize(){let e=this.length();return e===0?(this._x=0,this._y=0,this._z=0,this._w=1):(e=1/e,this._x=this._x*e,this._y=this._y*e,this._z=this._z*e,this._w=this._w*e),this._onChangeCallback(),this}multiply(e){return this.multiplyQuaternions(this,e)}premultiply(e){return this.multiplyQuaternions(e,this)}multiplyQuaternions(e,t){let n=e._x,r=e._y,a=e._z,s=e._w,o=t._x,c=t._y,l=t._z,h=t._w;return this._x=n*h+s*o+r*l-a*c,this._y=r*h+s*c+a*o-n*l,this._z=a*h+s*l+n*c-r*o,this._w=s*h-n*o-r*c-a*l,this._onChangeCallback(),this}slerp(e,t){if(t===0)return this;if(t===1)return this.copy(e);let n=this._x,r=this._y,a=this._z,s=this._w,o=s*e._w+n*e._x+r*e._y+a*e._z;if(o<0?(this._w=-e._w,this._x=-e._x,this._y=-e._y,this._z=-e._z,o=-o):this.copy(e),o>=1)return this._w=s,this._x=n,this._y=r,this._z=a,this;let c=1-o*o;if(c<=Number.EPSILON){let p=1-t;return this._w=p*s+t*this._w,this._x=p*n+t*this._x,this._y=p*r+t*this._y,this._z=p*a+t*this._z,this.normalize(),this}let l=Math.sqrt(c),h=Math.atan2(l,o),u=Math.sin((1-t)*h)/l,d=Math.sin(t*h)/l;return this._w=s*u+this._w*d,this._x=n*u+this._x*d,this._y=r*u+this._y*d,this._z=a*u+this._z*d,this._onChangeCallback(),this}slerpQuaternions(e,t,n){return this.copy(e).slerp(t,n)}random(){let e=2*Math.PI*Math.random(),t=2*Math.PI*Math.random(),n=Math.random(),r=Math.sqrt(1-n),a=Math.sqrt(n);return this.set(r*Math.sin(e),r*Math.cos(e),a*Math.sin(t),a*Math.cos(t))}equals(e){return e._x===this._x&&e._y===this._y&&e._z===this._z&&e._w===this._w}fromArray(e,t=0){return this._x=e[t],this._y=e[t+1],this._z=e[t+2],this._w=e[t+3],this._onChangeCallback(),this}toArray(e=[],t=0){return e[t]=this._x,e[t+1]=this._y,e[t+2]=this._z,e[t+3]=this._w,e}fromBufferAttribute(e,t){return this._x=e.getX(t),this._y=e.getY(t),this._z=e.getZ(t),this._w=e.getW(t),this._onChangeCallback(),this}toJSON(){return this.toArray()}_onChange(e){return this._onChangeCallback=e,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._w}},E=class i{constructor(e=0,t=0,n=0){i.prototype.isVector3=!0,this.x=e,this.y=t,this.z=n}set(e,t,n){return n===void 0&&(n=this.z),this.x=e,this.y=t,this.z=n,this}setScalar(e){return this.x=e,this.y=e,this.z=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setZ(e){return this.z=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;case 2:this.z=t;break;default:throw new Error("index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;case 2:return this.z;default:throw new Error("index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y,this.z)}copy(e){return this.x=e.x,this.y=e.y,this.z=e.z,this}add(e){return this.x+=e.x,this.y+=e.y,this.z+=e.z,this}addScalar(e){return this.x+=e,this.y+=e,this.z+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this.z=e.z+t.z,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this.z+=e.z*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this.z-=e.z,this}subScalar(e){return this.x-=e,this.y-=e,this.z-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this.z=e.z-t.z,this}multiply(e){return this.x*=e.x,this.y*=e.y,this.z*=e.z,this}multiplyScalar(e){return this.x*=e,this.y*=e,this.z*=e,this}multiplyVectors(e,t){return this.x=e.x*t.x,this.y=e.y*t.y,this.z=e.z*t.z,this}applyEuler(e){return this.applyQuaternion(Vh.setFromEuler(e))}applyAxisAngle(e,t){return this.applyQuaternion(Vh.setFromAxisAngle(e,t))}applyMatrix3(e){let t=this.x,n=this.y,r=this.z,a=e.elements;return this.x=a[0]*t+a[3]*n+a[6]*r,this.y=a[1]*t+a[4]*n+a[7]*r,this.z=a[2]*t+a[5]*n+a[8]*r,this}applyNormalMatrix(e){return this.applyMatrix3(e).normalize()}applyMatrix4(e){let t=this.x,n=this.y,r=this.z,a=e.elements,s=1/(a[3]*t+a[7]*n+a[11]*r+a[15]);return this.x=(a[0]*t+a[4]*n+a[8]*r+a[12])*s,this.y=(a[1]*t+a[5]*n+a[9]*r+a[13])*s,this.z=(a[2]*t+a[6]*n+a[10]*r+a[14])*s,this}applyQuaternion(e){let t=this.x,n=this.y,r=this.z,a=e.x,s=e.y,o=e.z,c=e.w,l=2*(s*r-o*n),h=2*(o*t-a*r),u=2*(a*n-s*t);return this.x=t+c*l+s*u-o*h,this.y=n+c*h+o*l-a*u,this.z=r+c*u+a*h-s*l,this}project(e){return this.applyMatrix4(e.matrixWorldInverse).applyMatrix4(e.projectionMatrix)}unproject(e){return this.applyMatrix4(e.projectionMatrixInverse).applyMatrix4(e.matrixWorld)}transformDirection(e){let t=this.x,n=this.y,r=this.z,a=e.elements;return this.x=a[0]*t+a[4]*n+a[8]*r,this.y=a[1]*t+a[5]*n+a[9]*r,this.z=a[2]*t+a[6]*n+a[10]*r,this.normalize()}divide(e){return this.x/=e.x,this.y/=e.y,this.z/=e.z,this}divideScalar(e){return this.multiplyScalar(1/e)}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this.z=Math.min(this.z,e.z),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this.z=Math.max(this.z,e.z),this}clamp(e,t){return this.x=it(this.x,e.x,t.x),this.y=it(this.y,e.y,t.y),this.z=it(this.z,e.z,t.z),this}clampScalar(e,t){return this.x=it(this.x,e,t),this.y=it(this.y,e,t),this.z=it(this.z,e,t),this}clampLength(e,t){let n=this.length();return this.divideScalar(n||1).multiplyScalar(it(n,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this}dot(e){return this.x*e.x+this.y*e.y+this.z*e.z}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)}normalize(){return this.divideScalar(this.length()||1)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this.z+=(e.z-this.z)*t,this}lerpVectors(e,t,n){return this.x=e.x+(t.x-e.x)*n,this.y=e.y+(t.y-e.y)*n,this.z=e.z+(t.z-e.z)*n,this}cross(e){return this.crossVectors(this,e)}crossVectors(e,t){let n=e.x,r=e.y,a=e.z,s=t.x,o=t.y,c=t.z;return this.x=r*c-a*o,this.y=a*s-n*c,this.z=n*o-r*s,this}projectOnVector(e){let t=e.lengthSq();if(t===0)return this.set(0,0,0);let n=e.dot(this)/t;return this.copy(e).multiplyScalar(n)}projectOnPlane(e){return Al.copy(this).projectOnVector(e),this.sub(Al)}reflect(e){return this.sub(Al.copy(e).multiplyScalar(2*this.dot(e)))}angleTo(e){let t=Math.sqrt(this.lengthSq()*e.lengthSq());if(t===0)return Math.PI/2;let n=this.dot(e)/t;return Math.acos(it(n,-1,1))}distanceTo(e){return Math.sqrt(this.distanceToSquared(e))}distanceToSquared(e){let t=this.x-e.x,n=this.y-e.y,r=this.z-e.z;return t*t+n*n+r*r}manhattanDistanceTo(e){return Math.abs(this.x-e.x)+Math.abs(this.y-e.y)+Math.abs(this.z-e.z)}setFromSpherical(e){return this.setFromSphericalCoords(e.radius,e.phi,e.theta)}setFromSphericalCoords(e,t,n){let r=Math.sin(t)*e;return this.x=r*Math.sin(n),this.y=Math.cos(t)*e,this.z=r*Math.cos(n),this}setFromCylindrical(e){return this.setFromCylindricalCoords(e.radius,e.theta,e.y)}setFromCylindricalCoords(e,t,n){return this.x=e*Math.sin(t),this.y=n,this.z=e*Math.cos(t),this}setFromMatrixPosition(e){let t=e.elements;return this.x=t[12],this.y=t[13],this.z=t[14],this}setFromMatrixScale(e){let t=this.setFromMatrixColumn(e,0).length(),n=this.setFromMatrixColumn(e,1).length(),r=this.setFromMatrixColumn(e,2).length();return this.x=t,this.y=n,this.z=r,this}setFromMatrixColumn(e,t){return this.fromArray(e.elements,4*t)}setFromMatrix3Column(e,t){return this.fromArray(e.elements,3*t)}setFromEuler(e){return this.x=e._x,this.y=e._y,this.z=e._z,this}setFromColor(e){return this.x=e.r,this.y=e.g,this.z=e.b,this}equals(e){return e.x===this.x&&e.y===this.y&&e.z===this.z}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this.z=e[t+2],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e[t+2]=this.z,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this.z=e.getZ(t),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this}randomDirection(){let e=Math.random()*Math.PI*2,t=2*Math.random()-1,n=Math.sqrt(1-t*t);return this.x=n*Math.cos(e),this.y=t,this.z=n*Math.sin(e),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z}},Al=new E,Vh=new Nt,et=class i{constructor(e,t,n,r,a,s,o,c,l){i.prototype.isMatrix3=!0,this.elements=[1,0,0,0,1,0,0,0,1],e!==void 0&&this.set(e,t,n,r,a,s,o,c,l)}set(e,t,n,r,a,s,o,c,l){let h=this.elements;return h[0]=e,h[1]=r,h[2]=o,h[3]=t,h[4]=a,h[5]=c,h[6]=n,h[7]=s,h[8]=l,this}identity(){return this.set(1,0,0,0,1,0,0,0,1),this}copy(e){let t=this.elements,n=e.elements;return t[0]=n[0],t[1]=n[1],t[2]=n[2],t[3]=n[3],t[4]=n[4],t[5]=n[5],t[6]=n[6],t[7]=n[7],t[8]=n[8],this}extractBasis(e,t,n){return e.setFromMatrix3Column(this,0),t.setFromMatrix3Column(this,1),n.setFromMatrix3Column(this,2),this}setFromMatrix4(e){let t=e.elements;return this.set(t[0],t[4],t[8],t[1],t[5],t[9],t[2],t[6],t[10]),this}multiply(e){return this.multiplyMatrices(this,e)}premultiply(e){return this.multiplyMatrices(e,this)}multiplyMatrices(e,t){let n=e.elements,r=t.elements,a=this.elements,s=n[0],o=n[3],c=n[6],l=n[1],h=n[4],u=n[7],d=n[2],p=n[5],m=n[8],v=r[0],f=r[3],g=r[6],y=r[1],x=r[4],S=r[7],R=r[2],C=r[5],U=r[8];return a[0]=s*v+o*y+c*R,a[3]=s*f+o*x+c*C,a[6]=s*g+o*S+c*U,a[1]=l*v+h*y+u*R,a[4]=l*f+h*x+u*C,a[7]=l*g+h*S+u*U,a[2]=d*v+p*y+m*R,a[5]=d*f+p*x+m*C,a[8]=d*g+p*S+m*U,this}multiplyScalar(e){let t=this.elements;return t[0]*=e,t[3]*=e,t[6]*=e,t[1]*=e,t[4]*=e,t[7]*=e,t[2]*=e,t[5]*=e,t[8]*=e,this}determinant(){let e=this.elements,t=e[0],n=e[1],r=e[2],a=e[3],s=e[4],o=e[5],c=e[6],l=e[7],h=e[8];return t*s*h-t*o*l-n*a*h+n*o*c+r*a*l-r*s*c}invert(){let e=this.elements,t=e[0],n=e[1],r=e[2],a=e[3],s=e[4],o=e[5],c=e[6],l=e[7],h=e[8],u=h*s-o*l,d=o*c-h*a,p=l*a-s*c,m=t*u+n*d+r*p;if(m===0)return this.set(0,0,0,0,0,0,0,0,0);let v=1/m;return e[0]=u*v,e[1]=(r*l-h*n)*v,e[2]=(o*n-r*s)*v,e[3]=d*v,e[4]=(h*t-r*c)*v,e[5]=(r*a-o*t)*v,e[6]=p*v,e[7]=(n*c-l*t)*v,e[8]=(s*t-n*a)*v,this}transpose(){let e,t=this.elements;return e=t[1],t[1]=t[3],t[3]=e,e=t[2],t[2]=t[6],t[6]=e,e=t[5],t[5]=t[7],t[7]=e,this}getNormalMatrix(e){return this.setFromMatrix4(e).invert().transpose()}transposeIntoArray(e){let t=this.elements;return e[0]=t[0],e[1]=t[3],e[2]=t[6],e[3]=t[1],e[4]=t[4],e[5]=t[7],e[6]=t[2],e[7]=t[5],e[8]=t[8],this}setUvTransform(e,t,n,r,a,s,o){let c=Math.cos(a),l=Math.sin(a);return this.set(n*c,n*l,-n*(c*s+l*o)+s+e,-r*l,r*c,-r*(-l*s+c*o)+o+t,0,0,1),this}scale(e,t){return this.premultiply(Rl.makeScale(e,t)),this}rotate(e){return this.premultiply(Rl.makeRotation(-e)),this}translate(e,t){return this.premultiply(Rl.makeTranslation(e,t)),this}makeTranslation(e,t){return e.isVector2?this.set(1,0,e.x,0,1,e.y,0,0,1):this.set(1,0,e,0,1,t,0,0,1),this}makeRotation(e){let t=Math.cos(e),n=Math.sin(e);return this.set(t,-n,0,n,t,0,0,0,1),this}makeScale(e,t){return this.set(e,0,0,0,t,0,0,0,1),this}equals(e){let t=this.elements,n=e.elements;for(let r=0;r<9;r++)if(t[r]!==n[r])return!1;return!0}fromArray(e,t=0){for(let n=0;n<9;n++)this.elements[n]=e[n+t];return this}toArray(e=[],t=0){let n=this.elements;return e[t]=n[0],e[t+1]=n[1],e[t+2]=n[2],e[t+3]=n[3],e[t+4]=n[4],e[t+5]=n[5],e[t+6]=n[6],e[t+7]=n[7],e[t+8]=n[8],e}clone(){return new this.constructor().fromArray(this.elements)}},Rl=new et;function eh(i){for(let e=i.length-1;e>=0;--e)if(i[e]>=65535)return!0;return!1}function ka(i){return document.createElementNS("http://www.w3.org/1999/xhtml",i)}function hd(){let i=ka("canvas");return i.style.display="block",i}var Wh={};function na(i){i in Wh||(Wh[i]=!0,console.warn(i))}function ud(i,e,t){return new Promise(function(n,r){setTimeout(function a(){switch(i.clientWaitSync(e,i.SYNC_FLUSH_COMMANDS_BIT,0)){case i.WAIT_FAILED:r();break;case i.TIMEOUT_EXPIRED:setTimeout(a,t);break;default:n()}},t)})}var Xh=new et().set(.4123908,.3575843,.1804808,.212639,.7151687,.0721923,.0193308,.1191948,.9505322),jh=new et().set(3.2409699,-1.5373832,-.4986108,-.9692436,1.8759675,.0415551,.0556301,-.203977,1.0569715);function xp(){let i={enabled:!0,workingColorSpace:xr,spaces:{},convert:function(r,a,s){return this.enabled!==!1&&a!==s&&a&&s&&(this.spaces[a].transfer===ft&&(r.r=wi(r.r),r.g=wi(r.g),r.b=wi(r.b)),this.spaces[a].primaries!==this.spaces[s].primaries&&(r.applyMatrix3(this.spaces[a].toXYZ),r.applyMatrix3(this.spaces[s].fromXYZ)),this.spaces[s].transfer===ft&&(r.r=Qr(r.r),r.g=Qr(r.g),r.b=Qr(r.b))),r},workingToColorSpace:function(r,a){return this.convert(r,this.workingColorSpace,a)},colorSpaceToWorking:function(r,a){return this.convert(r,a,this.workingColorSpace)},getPrimaries:function(r){return this.spaces[r].primaries},getTransfer:function(r){return r===""?Oa:this.spaces[r].transfer},getToneMappingMode:function(r){return this.spaces[r].outputColorSpaceConfig.toneMappingMode||"standard"},getLuminanceCoefficients:function(r,a=this.workingColorSpace){return r.fromArray(this.spaces[a].luminanceCoefficients)},define:function(r){Object.assign(this.spaces,r)},_getMatrix:function(r,a,s){return r.copy(this.spaces[a].toXYZ).multiply(this.spaces[s].fromXYZ)},_getDrawingBufferColorSpace:function(r){return this.spaces[r].outputColorSpaceConfig.drawingBufferColorSpace},_getUnpackColorSpace:function(r=this.workingColorSpace){return this.spaces[r].workingColorSpaceConfig.unpackColorSpace},fromWorkingColorSpace:function(r,a){return na("THREE.ColorManagement: .fromWorkingColorSpace() has been renamed to .workingToColorSpace()."),i.workingToColorSpace(r,a)},toWorkingColorSpace:function(r,a){return na("THREE.ColorManagement: .toWorkingColorSpace() has been renamed to .colorSpaceToWorking()."),i.colorSpaceToWorking(r,a)}},e=[.64,.33,.3,.6,.15,.06],t=[.2126,.7152,.0722],n=[.3127,.329];return i.define({[xr]:{primaries:e,whitePoint:n,transfer:Oa,toXYZ:Xh,fromXYZ:jh,luminanceCoefficients:t,workingColorSpaceConfig:{unpackColorSpace:Xt},outputColorSpaceConfig:{drawingBufferColorSpace:Xt}},[Xt]:{primaries:e,whitePoint:n,transfer:ft,toXYZ:Xh,fromXYZ:jh,luminanceCoefficients:t,outputColorSpaceConfig:{drawingBufferColorSpace:Xt}}}),i}var ht=xp();function wi(i){return i<.04045?.0773993808*i:Math.pow(.9478672986*i+.0521327014,2.4)}function Qr(i){return i<.0031308?12.92*i:1.055*Math.pow(i,.41666)-.055}var kr,Ks=class{static getDataURL(e,t="image/png"){if(/^data:/i.test(e.src)||typeof HTMLCanvasElement=="undefined")return e.src;let n;if(e instanceof HTMLCanvasElement)n=e;else{kr===void 0&&(kr=ka("canvas")),kr.width=e.width,kr.height=e.height;let r=kr.getContext("2d");e instanceof ImageData?r.putImageData(e,0,0):r.drawImage(e,0,0,e.width,e.height),n=kr}return n.toDataURL(t)}static sRGBToLinear(e){if(typeof HTMLImageElement!="undefined"&&e instanceof HTMLImageElement||typeof HTMLCanvasElement!="undefined"&&e instanceof HTMLCanvasElement||typeof ImageBitmap!="undefined"&&e instanceof ImageBitmap){let t=ka("canvas");t.width=e.width,t.height=e.height;let n=t.getContext("2d");n.drawImage(e,0,0,e.width,e.height);let r=n.getImageData(0,0,e.width,e.height),a=r.data;for(let s=0;s<a.length;s++)a[s]=255*wi(a[s]/255);return n.putImageData(r,0,0),t}if(e.data){let t=e.data.slice(0);for(let n=0;n<t.length;n++)t instanceof Uint8Array||t instanceof Uint8ClampedArray?t[n]=Math.floor(255*wi(t[n]/255)):t[n]=wi(t[n]);return{data:t,width:e.width,height:e.height}}return console.warn("THREE.ImageUtils.sRGBToLinear(): Unsupported image type. No color space conversion applied."),e}},Mp=0,ia=class{constructor(e=null){this.isSource=!0,Object.defineProperty(this,"id",{value:Mp++}),this.uuid=Ir(),this.data=e,this.dataReady=!0,this.version=0}getSize(e){let t=this.data;return typeof HTMLVideoElement!="undefined"&&t instanceof HTMLVideoElement?e.set(t.videoWidth,t.videoHeight,0):t instanceof VideoFrame?e.set(t.displayHeight,t.displayWidth,0):t!==null?e.set(t.width,t.height,t.depth||0):e.set(0,0,0),e}set needsUpdate(e){e===!0&&this.version++}toJSON(e){let t=e===void 0||typeof e=="string";if(!t&&e.images[this.uuid]!==void 0)return e.images[this.uuid];let n={uuid:this.uuid,url:""},r=this.data;if(r!==null){let a;if(Array.isArray(r)){a=[];for(let s=0,o=r.length;s<o;s++)r[s].isDataTexture?a.push(Cl(r[s].image)):a.push(Cl(r[s]))}else a=Cl(r);n.url=a}return t||(e.images[this.uuid]=n),n}};function Cl(i){return typeof HTMLImageElement!="undefined"&&i instanceof HTMLImageElement||typeof HTMLCanvasElement!="undefined"&&i instanceof HTMLCanvasElement||typeof ImageBitmap!="undefined"&&i instanceof ImageBitmap?Ks.getDataURL(i):i.data?{data:Array.from(i.data),width:i.width,height:i.height,type:i.data.constructor.name}:(console.warn("THREE.Texture: Unable to serialize Texture."),{})}var Sp=0,Il=new E,fn=class i extends Ri{constructor(e=i.DEFAULT_IMAGE,t=i.DEFAULT_MAPPING,n=1001,r=1001,a=1006,s=1008,o=1023,c=1009,l=i.DEFAULT_ANISOTROPY,h=""){super(),this.isTexture=!0,Object.defineProperty(this,"id",{value:Sp++}),this.uuid=Ir(),this.name="",this.source=new ia(e),this.mipmaps=[],this.mapping=t,this.channel=0,this.wrapS=n,this.wrapT=r,this.magFilter=a,this.minFilter=s,this.anisotropy=l,this.format=o,this.internalFormat=null,this.type=c,this.offset=new pe(0,0),this.repeat=new pe(1,1),this.center=new pe(0,0),this.rotation=0,this.matrixAutoUpdate=!0,this.matrix=new et,this.generateMipmaps=!0,this.premultiplyAlpha=!1,this.flipY=!0,this.unpackAlignment=4,this.colorSpace=h,this.userData={},this.updateRanges=[],this.version=0,this.onUpdate=null,this.renderTarget=null,this.isRenderTargetTexture=!1,this.isArrayTexture=!!(e&&e.depth&&e.depth>1),this.pmremVersion=0}get width(){return this.source.getSize(Il).x}get height(){return this.source.getSize(Il).y}get depth(){return this.source.getSize(Il).z}get image(){return this.source.data}set image(e=null){this.source.data=e}updateMatrix(){this.matrix.setUvTransform(this.offset.x,this.offset.y,this.repeat.x,this.repeat.y,this.rotation,this.center.x,this.center.y)}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}clone(){return new this.constructor().copy(this)}copy(e){return this.name=e.name,this.source=e.source,this.mipmaps=e.mipmaps.slice(0),this.mapping=e.mapping,this.channel=e.channel,this.wrapS=e.wrapS,this.wrapT=e.wrapT,this.magFilter=e.magFilter,this.minFilter=e.minFilter,this.anisotropy=e.anisotropy,this.format=e.format,this.internalFormat=e.internalFormat,this.type=e.type,this.offset.copy(e.offset),this.repeat.copy(e.repeat),this.center.copy(e.center),this.rotation=e.rotation,this.matrixAutoUpdate=e.matrixAutoUpdate,this.matrix.copy(e.matrix),this.generateMipmaps=e.generateMipmaps,this.premultiplyAlpha=e.premultiplyAlpha,this.flipY=e.flipY,this.unpackAlignment=e.unpackAlignment,this.colorSpace=e.colorSpace,this.renderTarget=e.renderTarget,this.isRenderTargetTexture=e.isRenderTargetTexture,this.isArrayTexture=e.isArrayTexture,this.userData=JSON.parse(JSON.stringify(e.userData)),this.needsUpdate=!0,this}setValues(e){for(let t in e){let n=e[t];if(n===void 0){console.warn(`THREE.Texture.setValues(): parameter '${t}' has value of undefined.`);continue}let r=this[t];r!==void 0?r&&n&&r.isVector2&&n.isVector2||r&&n&&r.isVector3&&n.isVector3||r&&n&&r.isMatrix3&&n.isMatrix3?r.copy(n):this[t]=n:console.warn(`THREE.Texture.setValues(): property '${t}' does not exist.`)}}toJSON(e){let t=e===void 0||typeof e=="string";if(!t&&e.textures[this.uuid]!==void 0)return e.textures[this.uuid];let n={metadata:{version:4.7,type:"Texture",generator:"Texture.toJSON"},uuid:this.uuid,name:this.name,image:this.source.toJSON(e).uuid,mapping:this.mapping,channel:this.channel,repeat:[this.repeat.x,this.repeat.y],offset:[this.offset.x,this.offset.y],center:[this.center.x,this.center.y],rotation:this.rotation,wrap:[this.wrapS,this.wrapT],format:this.format,internalFormat:this.internalFormat,type:this.type,colorSpace:this.colorSpace,minFilter:this.minFilter,magFilter:this.magFilter,anisotropy:this.anisotropy,flipY:this.flipY,generateMipmaps:this.generateMipmaps,premultiplyAlpha:this.premultiplyAlpha,unpackAlignment:this.unpackAlignment};return Object.keys(this.userData).length>0&&(n.userData=this.userData),t||(e.textures[this.uuid]=n),n}dispose(){this.dispatchEvent({type:"dispose"})}transformUv(e){if(this.mapping!==gc)return e;if(e.applyMatrix3(this.matrix),e.x<0||e.x>1)switch(this.wrapS){case $i:e.x=e.x-Math.floor(e.x);break;case ea:e.x=e.x<0?0:1;break;case Zs:Math.abs(Math.floor(e.x)%2)===1?e.x=Math.ceil(e.x)-e.x:e.x=e.x-Math.floor(e.x)}if(e.y<0||e.y>1)switch(this.wrapT){case $i:e.y=e.y-Math.floor(e.y);break;case ea:e.y=e.y<0?0:1;break;case Zs:Math.abs(Math.floor(e.y)%2)===1?e.y=Math.ceil(e.y)-e.y:e.y=e.y-Math.floor(e.y)}return this.flipY&&(e.y=1-e.y),e}set needsUpdate(e){e===!0&&(this.version++,this.source.needsUpdate=!0)}set needsPMREMUpdate(e){e===!0&&this.pmremVersion++}};fn.DEFAULT_IMAGE=null,fn.DEFAULT_MAPPING=gc,fn.DEFAULT_ANISOTROPY=1;var Tt=class i{constructor(e=0,t=0,n=0,r=1){i.prototype.isVector4=!0,this.x=e,this.y=t,this.z=n,this.w=r}get width(){return this.z}set width(e){this.z=e}get height(){return this.w}set height(e){this.w=e}set(e,t,n,r){return this.x=e,this.y=t,this.z=n,this.w=r,this}setScalar(e){return this.x=e,this.y=e,this.z=e,this.w=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setZ(e){return this.z=e,this}setW(e){return this.w=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;case 2:this.z=t;break;case 3:this.w=t;break;default:throw new Error("index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;case 2:return this.z;case 3:return this.w;default:throw new Error("index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y,this.z,this.w)}copy(e){return this.x=e.x,this.y=e.y,this.z=e.z,this.w=e.w!==void 0?e.w:1,this}add(e){return this.x+=e.x,this.y+=e.y,this.z+=e.z,this.w+=e.w,this}addScalar(e){return this.x+=e,this.y+=e,this.z+=e,this.w+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this.z=e.z+t.z,this.w=e.w+t.w,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this.z+=e.z*t,this.w+=e.w*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this.z-=e.z,this.w-=e.w,this}subScalar(e){return this.x-=e,this.y-=e,this.z-=e,this.w-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this.z=e.z-t.z,this.w=e.w-t.w,this}multiply(e){return this.x*=e.x,this.y*=e.y,this.z*=e.z,this.w*=e.w,this}multiplyScalar(e){return this.x*=e,this.y*=e,this.z*=e,this.w*=e,this}applyMatrix4(e){let t=this.x,n=this.y,r=this.z,a=this.w,s=e.elements;return this.x=s[0]*t+s[4]*n+s[8]*r+s[12]*a,this.y=s[1]*t+s[5]*n+s[9]*r+s[13]*a,this.z=s[2]*t+s[6]*n+s[10]*r+s[14]*a,this.w=s[3]*t+s[7]*n+s[11]*r+s[15]*a,this}divide(e){return this.x/=e.x,this.y/=e.y,this.z/=e.z,this.w/=e.w,this}divideScalar(e){return this.multiplyScalar(1/e)}setAxisAngleFromQuaternion(e){this.w=2*Math.acos(e.w);let t=Math.sqrt(1-e.w*e.w);return t<1e-4?(this.x=1,this.y=0,this.z=0):(this.x=e.x/t,this.y=e.y/t,this.z=e.z/t),this}setAxisAngleFromRotationMatrix(e){let t,n,r,a,c=e.elements,l=c[0],h=c[4],u=c[8],d=c[1],p=c[5],m=c[9],v=c[2],f=c[6],g=c[10];if(Math.abs(h-d)<.01&&Math.abs(u-v)<.01&&Math.abs(m-f)<.01){if(Math.abs(h+d)<.1&&Math.abs(u+v)<.1&&Math.abs(m+f)<.1&&Math.abs(l+p+g-3)<.1)return this.set(1,0,0,0),this;t=Math.PI;let x=(l+1)/2,S=(p+1)/2,R=(g+1)/2,C=(h+d)/4,U=(u+v)/4,k=(m+f)/4;return x>S&&x>R?x<.01?(n=0,r=.707106781,a=.707106781):(n=Math.sqrt(x),r=C/n,a=U/n):S>R?S<.01?(n=.707106781,r=0,a=.707106781):(r=Math.sqrt(S),n=C/r,a=k/r):R<.01?(n=.707106781,r=.707106781,a=0):(a=Math.sqrt(R),n=U/a,r=k/a),this.set(n,r,a,t),this}let y=Math.sqrt((f-m)*(f-m)+(u-v)*(u-v)+(d-h)*(d-h));return Math.abs(y)<.001&&(y=1),this.x=(f-m)/y,this.y=(u-v)/y,this.z=(d-h)/y,this.w=Math.acos((l+p+g-1)/2),this}setFromMatrixPosition(e){let t=e.elements;return this.x=t[12],this.y=t[13],this.z=t[14],this.w=t[15],this}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this.z=Math.min(this.z,e.z),this.w=Math.min(this.w,e.w),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this.z=Math.max(this.z,e.z),this.w=Math.max(this.w,e.w),this}clamp(e,t){return this.x=it(this.x,e.x,t.x),this.y=it(this.y,e.y,t.y),this.z=it(this.z,e.z,t.z),this.w=it(this.w,e.w,t.w),this}clampScalar(e,t){return this.x=it(this.x,e,t),this.y=it(this.y,e,t),this.z=it(this.z,e,t),this.w=it(this.w,e,t),this}clampLength(e,t){let n=this.length();return this.divideScalar(n||1).multiplyScalar(it(n,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this.w=Math.floor(this.w),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this.w=Math.ceil(this.w),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this.w=Math.round(this.w),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this.w=Math.trunc(this.w),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this.w=-this.w,this}dot(e){return this.x*e.x+this.y*e.y+this.z*e.z+this.w*e.w}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)+Math.abs(this.w)}normalize(){return this.divideScalar(this.length()||1)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this.z+=(e.z-this.z)*t,this.w+=(e.w-this.w)*t,this}lerpVectors(e,t,n){return this.x=e.x+(t.x-e.x)*n,this.y=e.y+(t.y-e.y)*n,this.z=e.z+(t.z-e.z)*n,this.w=e.w+(t.w-e.w)*n,this}equals(e){return e.x===this.x&&e.y===this.y&&e.z===this.z&&e.w===this.w}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this.z=e[t+2],this.w=e[t+3],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e[t+2]=this.z,e[t+3]=this.w,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this.z=e.getZ(t),this.w=e.getW(t),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this.w=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z,yield this.w}},$s=class extends Ri{constructor(e=1,t=1,n={}){super(),n=Object.assign({generateMipmaps:!1,internalFormat:null,minFilter:oi,depthBuffer:!0,stencilBuffer:!1,resolveDepthBuffer:!0,resolveStencilBuffer:!0,depthTexture:null,samples:0,count:1,depth:1,multiview:!1},n),this.isRenderTarget=!0,this.width=e,this.height=t,this.depth=n.depth,this.scissor=new Tt(0,0,e,t),this.scissorTest=!1,this.viewport=new Tt(0,0,e,t);let r={width:e,height:t,depth:n.depth},a=new fn(r);this.textures=[];let s=n.count;for(let o=0;o<s;o++)this.textures[o]=a.clone(),this.textures[o].isRenderTargetTexture=!0,this.textures[o].renderTarget=this;this._setTextureOptions(n),this.depthBuffer=n.depthBuffer,this.stencilBuffer=n.stencilBuffer,this.resolveDepthBuffer=n.resolveDepthBuffer,this.resolveStencilBuffer=n.resolveStencilBuffer,this._depthTexture=null,this.depthTexture=n.depthTexture,this.samples=n.samples,this.multiview=n.multiview}_setTextureOptions(e={}){let t={minFilter:oi,generateMipmaps:!1,flipY:!1,internalFormat:null};e.mapping!==void 0&&(t.mapping=e.mapping),e.wrapS!==void 0&&(t.wrapS=e.wrapS),e.wrapT!==void 0&&(t.wrapT=e.wrapT),e.wrapR!==void 0&&(t.wrapR=e.wrapR),e.magFilter!==void 0&&(t.magFilter=e.magFilter),e.minFilter!==void 0&&(t.minFilter=e.minFilter),e.format!==void 0&&(t.format=e.format),e.type!==void 0&&(t.type=e.type),e.anisotropy!==void 0&&(t.anisotropy=e.anisotropy),e.colorSpace!==void 0&&(t.colorSpace=e.colorSpace),e.flipY!==void 0&&(t.flipY=e.flipY),e.generateMipmaps!==void 0&&(t.generateMipmaps=e.generateMipmaps),e.internalFormat!==void 0&&(t.internalFormat=e.internalFormat);for(let n=0;n<this.textures.length;n++)this.textures[n].setValues(t)}get texture(){return this.textures[0]}set texture(e){this.textures[0]=e}set depthTexture(e){this._depthTexture!==null&&(this._depthTexture.renderTarget=null),e!==null&&(e.renderTarget=this),this._depthTexture=e}get depthTexture(){return this._depthTexture}setSize(e,t,n=1){if(this.width!==e||this.height!==t||this.depth!==n){this.width=e,this.height=t,this.depth=n;for(let r=0,a=this.textures.length;r<a;r++)this.textures[r].image.width=e,this.textures[r].image.height=t,this.textures[r].image.depth=n,this.textures[r].isArrayTexture=this.textures[r].image.depth>1;this.dispose()}this.viewport.set(0,0,e,t),this.scissor.set(0,0,e,t)}clone(){return new this.constructor().copy(this)}copy(e){this.width=e.width,this.height=e.height,this.depth=e.depth,this.scissor.copy(e.scissor),this.scissorTest=e.scissorTest,this.viewport.copy(e.viewport),this.textures.length=0;for(let t=0,n=e.textures.length;t<n;t++){this.textures[t]=e.textures[t].clone(),this.textures[t].isRenderTargetTexture=!0,this.textures[t].renderTarget=this;let r=Object.assign({},e.textures[t].image);this.textures[t].source=new ia(r)}return this.depthBuffer=e.depthBuffer,this.stencilBuffer=e.stencilBuffer,this.resolveDepthBuffer=e.resolveDepthBuffer,this.resolveStencilBuffer=e.resolveStencilBuffer,e.depthTexture!==null&&(this.depthTexture=e.depthTexture.clone()),this.samples=e.samples,this}dispose(){this.dispatchEvent({type:"dispose"})}},xn=class extends $s{constructor(e=1,t=1,n={}){super(e,t,n),this.isWebGLRenderTarget=!0}},za=class extends fn{constructor(e=null,t=1,n=1,r=1){super(null),this.isDataArrayTexture=!0,this.image={data:e,width:t,height:n,depth:r},this.magFilter=si,this.minFilter=si,this.wrapR=ea,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1,this.layerUpdates=new Set}addLayerUpdate(e){this.layerUpdates.add(e)}clearLayerUpdates(){this.layerUpdates.clear()}};var Qs=class extends fn{constructor(e=null,t=1,n=1,r=1){super(null),this.isData3DTexture=!0,this.image={data:e,width:t,height:n,depth:r},this.magFilter=si,this.minFilter=si,this.wrapR=ea,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}};var Nn=class{constructor(e=new E(1/0,1/0,1/0),t=new E(-1/0,-1/0,-1/0)){this.isBox3=!0,this.min=e,this.max=t}set(e,t){return this.min.copy(e),this.max.copy(t),this}setFromArray(e){this.makeEmpty();for(let t=0,n=e.length;t<n;t+=3)this.expandByPoint(kn.fromArray(e,t));return this}setFromBufferAttribute(e){this.makeEmpty();for(let t=0,n=e.count;t<n;t++)this.expandByPoint(kn.fromBufferAttribute(e,t));return this}setFromPoints(e){this.makeEmpty();for(let t=0,n=e.length;t<n;t++)this.expandByPoint(e[t]);return this}setFromCenterAndSize(e,t){let n=kn.copy(t).multiplyScalar(.5);return this.min.copy(e).sub(n),this.max.copy(e).add(n),this}setFromObject(e,t=!1){return this.makeEmpty(),this.expandByObject(e,t)}clone(){return new this.constructor().copy(this)}copy(e){return this.min.copy(e.min),this.max.copy(e.max),this}makeEmpty(){return this.min.x=this.min.y=this.min.z=1/0,this.max.x=this.max.y=this.max.z=-1/0,this}isEmpty(){return this.max.x<this.min.x||this.max.y<this.min.y||this.max.z<this.min.z}getCenter(e){return this.isEmpty()?e.set(0,0,0):e.addVectors(this.min,this.max).multiplyScalar(.5)}getSize(e){return this.isEmpty()?e.set(0,0,0):e.subVectors(this.max,this.min)}expandByPoint(e){return this.min.min(e),this.max.max(e),this}expandByVector(e){return this.min.sub(e),this.max.add(e),this}expandByScalar(e){return this.min.addScalar(-e),this.max.addScalar(e),this}expandByObject(e,t=!1){e.updateWorldMatrix(!1,!1);let n=e.geometry;if(n!==void 0){let a=n.getAttribute("position");if(t===!0&&a!==void 0&&e.isInstancedMesh!==!0)for(let s=0,o=a.count;s<o;s++)e.isMesh===!0?e.getVertexPosition(s,kn):kn.fromBufferAttribute(a,s),kn.applyMatrix4(e.matrixWorld),this.expandByPoint(kn);else e.boundingBox!==void 0?(e.boundingBox===null&&e.computeBoundingBox(),Ms.copy(e.boundingBox)):(n.boundingBox===null&&n.computeBoundingBox(),Ms.copy(n.boundingBox)),Ms.applyMatrix4(e.matrixWorld),this.union(Ms)}let r=e.children;for(let a=0,s=r.length;a<s;a++)this.expandByObject(r[a],t);return this}containsPoint(e){return e.x>=this.min.x&&e.x<=this.max.x&&e.y>=this.min.y&&e.y<=this.max.y&&e.z>=this.min.z&&e.z<=this.max.z}containsBox(e){return this.min.x<=e.min.x&&e.max.x<=this.max.x&&this.min.y<=e.min.y&&e.max.y<=this.max.y&&this.min.z<=e.min.z&&e.max.z<=this.max.z}getParameter(e,t){return t.set((e.x-this.min.x)/(this.max.x-this.min.x),(e.y-this.min.y)/(this.max.y-this.min.y),(e.z-this.min.z)/(this.max.z-this.min.z))}intersectsBox(e){return e.max.x>=this.min.x&&e.min.x<=this.max.x&&e.max.y>=this.min.y&&e.min.y<=this.max.y&&e.max.z>=this.min.z&&e.min.z<=this.max.z}intersectsSphere(e){return this.clampPoint(e.center,kn),kn.distanceToSquared(e.center)<=e.radius*e.radius}intersectsPlane(e){let t,n;return e.normal.x>0?(t=e.normal.x*this.min.x,n=e.normal.x*this.max.x):(t=e.normal.x*this.max.x,n=e.normal.x*this.min.x),e.normal.y>0?(t+=e.normal.y*this.min.y,n+=e.normal.y*this.max.y):(t+=e.normal.y*this.max.y,n+=e.normal.y*this.min.y),e.normal.z>0?(t+=e.normal.z*this.min.z,n+=e.normal.z*this.max.z):(t+=e.normal.z*this.max.z,n+=e.normal.z*this.min.z),t<=-e.constant&&n>=-e.constant}intersectsTriangle(e){if(this.isEmpty())return!1;this.getCenter(wa),Ss.subVectors(this.max,wa),zr.subVectors(e.a,wa),Hr.subVectors(e.b,wa),Gr.subVectors(e.c,wa),Wi.subVectors(Hr,zr),Xi.subVectors(Gr,Hr),mr.subVectors(zr,Gr);let t=[0,-Wi.z,Wi.y,0,-Xi.z,Xi.y,0,-mr.z,mr.y,Wi.z,0,-Wi.x,Xi.z,0,-Xi.x,mr.z,0,-mr.x,-Wi.y,Wi.x,0,-Xi.y,Xi.x,0,-mr.y,mr.x,0];return!!Pl(t,zr,Hr,Gr,Ss)&&(t=[1,0,0,0,1,0,0,0,1],!!Pl(t,zr,Hr,Gr,Ss)&&(bs.crossVectors(Wi,Xi),t=[bs.x,bs.y,bs.z],Pl(t,zr,Hr,Gr,Ss)))}clampPoint(e,t){return t.copy(e).clamp(this.min,this.max)}distanceToPoint(e){return this.clampPoint(e,kn).distanceTo(e)}getBoundingSphere(e){return this.isEmpty()?e.makeEmpty():(this.getCenter(e.center),e.radius=.5*this.getSize(kn).length()),e}intersect(e){return this.min.max(e.min),this.max.min(e.max),this.isEmpty()&&this.makeEmpty(),this}union(e){return this.min.min(e.min),this.max.max(e.max),this}applyMatrix4(e){return this.isEmpty()||(xi[0].set(this.min.x,this.min.y,this.min.z).applyMatrix4(e),xi[1].set(this.min.x,this.min.y,this.max.z).applyMatrix4(e),xi[2].set(this.min.x,this.max.y,this.min.z).applyMatrix4(e),xi[3].set(this.min.x,this.max.y,this.max.z).applyMatrix4(e),xi[4].set(this.max.x,this.min.y,this.min.z).applyMatrix4(e),xi[5].set(this.max.x,this.min.y,this.max.z).applyMatrix4(e),xi[6].set(this.max.x,this.max.y,this.min.z).applyMatrix4(e),xi[7].set(this.max.x,this.max.y,this.max.z).applyMatrix4(e),this.setFromPoints(xi)),this}translate(e){return this.min.add(e),this.max.add(e),this}equals(e){return e.min.equals(this.min)&&e.max.equals(this.max)}toJSON(){return{min:this.min.toArray(),max:this.max.toArray()}}fromJSON(e){return this.min.fromArray(e.min),this.max.fromArray(e.max),this}},xi=[new E,new E,new E,new E,new E,new E,new E,new E],kn=new E,Ms=new Nn,zr=new E,Hr=new E,Gr=new E,Wi=new E,Xi=new E,mr=new E,wa=new E,Ss=new E,bs=new E,gr=new E;function Pl(i,e,t,n,r){for(let a=0,s=i.length-3;a<=s;a+=3){gr.fromArray(i,a);let o=r.x*Math.abs(gr.x)+r.y*Math.abs(gr.y)+r.z*Math.abs(gr.z),c=e.dot(gr),l=t.dot(gr),h=n.dot(gr);if(Math.max(-Math.max(c,l,h),Math.min(c,l,h))>o)return!1}return!0}var bp=new Nn,Aa=new E,Ll=new E,Fn=class{constructor(e=new E,t=-1){this.isSphere=!0,this.center=e,this.radius=t}set(e,t){return this.center.copy(e),this.radius=t,this}setFromPoints(e,t){let n=this.center;t!==void 0?n.copy(t):bp.setFromPoints(e).getCenter(n);let r=0;for(let a=0,s=e.length;a<s;a++)r=Math.max(r,n.distanceToSquared(e[a]));return this.radius=Math.sqrt(r),this}copy(e){return this.center.copy(e.center),this.radius=e.radius,this}isEmpty(){return this.radius<0}makeEmpty(){return this.center.set(0,0,0),this.radius=-1,this}containsPoint(e){return e.distanceToSquared(this.center)<=this.radius*this.radius}distanceToPoint(e){return e.distanceTo(this.center)-this.radius}intersectsSphere(e){let t=this.radius+e.radius;return e.center.distanceToSquared(this.center)<=t*t}intersectsBox(e){return e.intersectsSphere(this)}intersectsPlane(e){return Math.abs(e.distanceToPoint(this.center))<=this.radius}clampPoint(e,t){let n=this.center.distanceToSquared(e);return t.copy(e),n>this.radius*this.radius&&(t.sub(this.center).normalize(),t.multiplyScalar(this.radius).add(this.center)),t}getBoundingBox(e){return this.isEmpty()?(e.makeEmpty(),e):(e.set(this.center,this.center),e.expandByScalar(this.radius),e)}applyMatrix4(e){return this.center.applyMatrix4(e),this.radius=this.radius*e.getMaxScaleOnAxis(),this}translate(e){return this.center.add(e),this}expandByPoint(e){if(this.isEmpty())return this.center.copy(e),this.radius=0,this;Aa.subVectors(e,this.center);let t=Aa.lengthSq();if(t>this.radius*this.radius){let n=Math.sqrt(t),r=.5*(n-this.radius);this.center.addScaledVector(Aa,r/n),this.radius+=r}return this}union(e){return e.isEmpty()?this:this.isEmpty()?(this.copy(e),this):(this.center.equals(e.center)===!0?this.radius=Math.max(this.radius,e.radius):(Ll.subVectors(e.center,this.center).setLength(e.radius),this.expandByPoint(Aa.copy(e.center).add(Ll)),this.expandByPoint(Aa.copy(e.center).sub(Ll))),this)}equals(e){return e.center.equals(this.center)&&e.radius===this.radius}clone(){return new this.constructor().copy(this)}toJSON(){return{radius:this.radius,center:this.center.toArray()}}fromJSON(e){return this.radius=e.radius,this.center.fromArray(e.center),this}},Mi=new E,Dl=new E,Ts=new E,ji=new E,Ul=new E,Es=new E,Nl=new E,Mr=class{constructor(e=new E,t=new E(0,0,-1)){this.origin=e,this.direction=t}set(e,t){return this.origin.copy(e),this.direction.copy(t),this}copy(e){return this.origin.copy(e.origin),this.direction.copy(e.direction),this}at(e,t){return t.copy(this.origin).addScaledVector(this.direction,e)}lookAt(e){return this.direction.copy(e).sub(this.origin).normalize(),this}recast(e){return this.origin.copy(this.at(e,Mi)),this}closestPointToPoint(e,t){t.subVectors(e,this.origin);let n=t.dot(this.direction);return n<0?t.copy(this.origin):t.copy(this.origin).addScaledVector(this.direction,n)}distanceToPoint(e){return Math.sqrt(this.distanceSqToPoint(e))}distanceSqToPoint(e){let t=Mi.subVectors(e,this.origin).dot(this.direction);return t<0?this.origin.distanceToSquared(e):(Mi.copy(this.origin).addScaledVector(this.direction,t),Mi.distanceToSquared(e))}distanceSqToSegment(e,t,n,r){Dl.copy(e).add(t).multiplyScalar(.5),Ts.copy(t).sub(e).normalize(),ji.copy(this.origin).sub(Dl);let a=.5*e.distanceTo(t),s=-this.direction.dot(Ts),o=ji.dot(this.direction),c=-ji.dot(Ts),l=ji.lengthSq(),h=Math.abs(1-s*s),u,d,p,m;if(h>0)if(u=s*c-o,d=s*o-c,m=a*h,u>=0)if(d>=-m)if(d<=m){let v=1/h;u*=v,d*=v,p=u*(u+s*d+2*o)+d*(s*u+d+2*c)+l}else d=a,u=Math.max(0,-(s*d+o)),p=-u*u+d*(d+2*c)+l;else d=-a,u=Math.max(0,-(s*d+o)),p=-u*u+d*(d+2*c)+l;else d<=-m?(u=Math.max(0,-(-s*a+o)),d=u>0?-a:Math.min(Math.max(-a,-c),a),p=-u*u+d*(d+2*c)+l):d<=m?(u=0,d=Math.min(Math.max(-a,-c),a),p=d*(d+2*c)+l):(u=Math.max(0,-(s*a+o)),d=u>0?a:Math.min(Math.max(-a,-c),a),p=-u*u+d*(d+2*c)+l);else d=s>0?-a:a,u=Math.max(0,-(s*d+o)),p=-u*u+d*(d+2*c)+l;return n&&n.copy(this.origin).addScaledVector(this.direction,u),r&&r.copy(Dl).addScaledVector(Ts,d),p}intersectSphere(e,t){Mi.subVectors(e.center,this.origin);let n=Mi.dot(this.direction),r=Mi.dot(Mi)-n*n,a=e.radius*e.radius;if(r>a)return null;let s=Math.sqrt(a-r),o=n-s,c=n+s;return c<0?null:o<0?this.at(c,t):this.at(o,t)}intersectsSphere(e){return!(e.radius<0)&&this.distanceSqToPoint(e.center)<=e.radius*e.radius}distanceToPlane(e){let t=e.normal.dot(this.direction);if(t===0)return e.distanceToPoint(this.origin)===0?0:null;let n=-(this.origin.dot(e.normal)+e.constant)/t;return n>=0?n:null}intersectPlane(e,t){let n=this.distanceToPlane(e);return n===null?null:this.at(n,t)}intersectsPlane(e){let t=e.distanceToPoint(this.origin);return t===0?!0:e.normal.dot(this.direction)*t<0}intersectBox(e,t){let n,r,a,s,o,c,l=1/this.direction.x,h=1/this.direction.y,u=1/this.direction.z,d=this.origin;return l>=0?(n=(e.min.x-d.x)*l,r=(e.max.x-d.x)*l):(n=(e.max.x-d.x)*l,r=(e.min.x-d.x)*l),h>=0?(a=(e.min.y-d.y)*h,s=(e.max.y-d.y)*h):(a=(e.max.y-d.y)*h,s=(e.min.y-d.y)*h),n>s||a>r?null:((a>n||isNaN(n))&&(n=a),(s<r||isNaN(r))&&(r=s),u>=0?(o=(e.min.z-d.z)*u,c=(e.max.z-d.z)*u):(o=(e.max.z-d.z)*u,c=(e.min.z-d.z)*u),n>c||o>r?null:((o>n||n!=n)&&(n=o),(c<r||r!=r)&&(r=c),r<0?null:this.at(n>=0?n:r,t)))}intersectsBox(e){return this.intersectBox(e,Mi)!==null}intersectTriangle(e,t,n,r,a){Ul.subVectors(t,e),Es.subVectors(n,e),Nl.crossVectors(Ul,Es);let s,o=this.direction.dot(Nl);if(o>0){if(r)return null;s=1}else{if(!(o<0))return null;s=-1,o=-o}ji.subVectors(this.origin,e);let c=s*this.direction.dot(Es.crossVectors(ji,Es));if(c<0)return null;let l=s*this.direction.dot(Ul.cross(ji));if(l<0||c+l>o)return null;let h=-s*ji.dot(Nl);return h<0?null:this.at(h/o,a)}applyMatrix4(e){return this.origin.applyMatrix4(e),this.direction.transformDirection(e),this}equals(e){return e.origin.equals(this.origin)&&e.direction.equals(this.direction)}clone(){return new this.constructor().copy(this)}},We=class i{constructor(e,t,n,r,a,s,o,c,l,h,u,d,p,m,v,f){i.prototype.isMatrix4=!0,this.elements=[1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1],e!==void 0&&this.set(e,t,n,r,a,s,o,c,l,h,u,d,p,m,v,f)}set(e,t,n,r,a,s,o,c,l,h,u,d,p,m,v,f){let g=this.elements;return g[0]=e,g[4]=t,g[8]=n,g[12]=r,g[1]=a,g[5]=s,g[9]=o,g[13]=c,g[2]=l,g[6]=h,g[10]=u,g[14]=d,g[3]=p,g[7]=m,g[11]=v,g[15]=f,this}identity(){return this.set(1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1),this}clone(){return new i().fromArray(this.elements)}copy(e){let t=this.elements,n=e.elements;return t[0]=n[0],t[1]=n[1],t[2]=n[2],t[3]=n[3],t[4]=n[4],t[5]=n[5],t[6]=n[6],t[7]=n[7],t[8]=n[8],t[9]=n[9],t[10]=n[10],t[11]=n[11],t[12]=n[12],t[13]=n[13],t[14]=n[14],t[15]=n[15],this}copyPosition(e){let t=this.elements,n=e.elements;return t[12]=n[12],t[13]=n[13],t[14]=n[14],this}setFromMatrix3(e){let t=e.elements;return this.set(t[0],t[3],t[6],0,t[1],t[4],t[7],0,t[2],t[5],t[8],0,0,0,0,1),this}extractBasis(e,t,n){return e.setFromMatrixColumn(this,0),t.setFromMatrixColumn(this,1),n.setFromMatrixColumn(this,2),this}makeBasis(e,t,n){return this.set(e.x,t.x,n.x,0,e.y,t.y,n.y,0,e.z,t.z,n.z,0,0,0,0,1),this}extractRotation(e){let t=this.elements,n=e.elements,r=1/Vr.setFromMatrixColumn(e,0).length(),a=1/Vr.setFromMatrixColumn(e,1).length(),s=1/Vr.setFromMatrixColumn(e,2).length();return t[0]=n[0]*r,t[1]=n[1]*r,t[2]=n[2]*r,t[3]=0,t[4]=n[4]*a,t[5]=n[5]*a,t[6]=n[6]*a,t[7]=0,t[8]=n[8]*s,t[9]=n[9]*s,t[10]=n[10]*s,t[11]=0,t[12]=0,t[13]=0,t[14]=0,t[15]=1,this}makeRotationFromEuler(e){let t=this.elements,n=e.x,r=e.y,a=e.z,s=Math.cos(n),o=Math.sin(n),c=Math.cos(r),l=Math.sin(r),h=Math.cos(a),u=Math.sin(a);if(e.order==="XYZ"){let d=s*h,p=s*u,m=o*h,v=o*u;t[0]=c*h,t[4]=-c*u,t[8]=l,t[1]=p+m*l,t[5]=d-v*l,t[9]=-o*c,t[2]=v-d*l,t[6]=m+p*l,t[10]=s*c}else if(e.order==="YXZ"){let d=c*h,p=c*u,m=l*h,v=l*u;t[0]=d+v*o,t[4]=m*o-p,t[8]=s*l,t[1]=s*u,t[5]=s*h,t[9]=-o,t[2]=p*o-m,t[6]=v+d*o,t[10]=s*c}else if(e.order==="ZXY"){let d=c*h,p=c*u,m=l*h,v=l*u;t[0]=d-v*o,t[4]=-s*u,t[8]=m+p*o,t[1]=p+m*o,t[5]=s*h,t[9]=v-d*o,t[2]=-s*l,t[6]=o,t[10]=s*c}else if(e.order==="ZYX"){let d=s*h,p=s*u,m=o*h,v=o*u;t[0]=c*h,t[4]=m*l-p,t[8]=d*l+v,t[1]=c*u,t[5]=v*l+d,t[9]=p*l-m,t[2]=-l,t[6]=o*c,t[10]=s*c}else if(e.order==="YZX"){let d=s*c,p=s*l,m=o*c,v=o*l;t[0]=c*h,t[4]=v-d*u,t[8]=m*u+p,t[1]=u,t[5]=s*h,t[9]=-o*h,t[2]=-l*h,t[6]=p*u+m,t[10]=d-v*u}else if(e.order==="XZY"){let d=s*c,p=s*l,m=o*c,v=o*l;t[0]=c*h,t[4]=-u,t[8]=l*h,t[1]=d*u+v,t[5]=s*h,t[9]=p*u-m,t[2]=m*u-p,t[6]=o*h,t[10]=v*u+d}return t[3]=0,t[7]=0,t[11]=0,t[12]=0,t[13]=0,t[14]=0,t[15]=1,this}makeRotationFromQuaternion(e){return this.compose(Tp,e,Ep)}lookAt(e,t,n){let r=this.elements;return wn.subVectors(e,t),wn.lengthSq()===0&&(wn.z=1),wn.normalize(),qi.crossVectors(n,wn),qi.lengthSq()===0&&(Math.abs(n.z)===1?wn.x+=1e-4:wn.z+=1e-4,wn.normalize(),qi.crossVectors(n,wn)),qi.normalize(),ws.crossVectors(wn,qi),r[0]=qi.x,r[4]=ws.x,r[8]=wn.x,r[1]=qi.y,r[5]=ws.y,r[9]=wn.y,r[2]=qi.z,r[6]=ws.z,r[10]=wn.z,this}multiply(e){return this.multiplyMatrices(this,e)}premultiply(e){return this.multiplyMatrices(e,this)}multiplyMatrices(e,t){let n=e.elements,r=t.elements,a=this.elements,s=n[0],o=n[4],c=n[8],l=n[12],h=n[1],u=n[5],d=n[9],p=n[13],m=n[2],v=n[6],f=n[10],g=n[14],y=n[3],x=n[7],S=n[11],R=n[15],C=r[0],U=r[4],k=r[8],D=r[12],J=r[1],K=r[5],V=r[9],ae=r[13],X=r[2],Q=r[6],$=r[10],me=r[14],ie=r[3],Te=r[7],ze=r[11],Ne=r[15];return a[0]=s*C+o*J+c*X+l*ie,a[4]=s*U+o*K+c*Q+l*Te,a[8]=s*k+o*V+c*$+l*ze,a[12]=s*D+o*ae+c*me+l*Ne,a[1]=h*C+u*J+d*X+p*ie,a[5]=h*U+u*K+d*Q+p*Te,a[9]=h*k+u*V+d*$+p*ze,a[13]=h*D+u*ae+d*me+p*Ne,a[2]=m*C+v*J+f*X+g*ie,a[6]=m*U+v*K+f*Q+g*Te,a[10]=m*k+v*V+f*$+g*ze,a[14]=m*D+v*ae+f*me+g*Ne,a[3]=y*C+x*J+S*X+R*ie,a[7]=y*U+x*K+S*Q+R*Te,a[11]=y*k+x*V+S*$+R*ze,a[15]=y*D+x*ae+S*me+R*Ne,this}multiplyScalar(e){let t=this.elements;return t[0]*=e,t[4]*=e,t[8]*=e,t[12]*=e,t[1]*=e,t[5]*=e,t[9]*=e,t[13]*=e,t[2]*=e,t[6]*=e,t[10]*=e,t[14]*=e,t[3]*=e,t[7]*=e,t[11]*=e,t[15]*=e,this}determinant(){let e=this.elements,t=e[0],n=e[4],r=e[8],a=e[12],s=e[1],o=e[5],c=e[9],l=e[13],h=e[2],u=e[6],d=e[10],p=e[14];return e[3]*(+a*c*u-r*l*u-a*o*d+n*l*d+r*o*p-n*c*p)+e[7]*(+t*c*p-t*l*d+a*s*d-r*s*p+r*l*h-a*c*h)+e[11]*(+t*l*u-t*o*p-a*s*u+n*s*p+a*o*h-n*l*h)+e[15]*(-r*o*h-t*c*u+t*o*d+r*s*u-n*s*d+n*c*h)}transpose(){let e=this.elements,t;return t=e[1],e[1]=e[4],e[4]=t,t=e[2],e[2]=e[8],e[8]=t,t=e[6],e[6]=e[9],e[9]=t,t=e[3],e[3]=e[12],e[12]=t,t=e[7],e[7]=e[13],e[13]=t,t=e[11],e[11]=e[14],e[14]=t,this}setPosition(e,t,n){let r=this.elements;return e.isVector3?(r[12]=e.x,r[13]=e.y,r[14]=e.z):(r[12]=e,r[13]=t,r[14]=n),this}invert(){let e=this.elements,t=e[0],n=e[1],r=e[2],a=e[3],s=e[4],o=e[5],c=e[6],l=e[7],h=e[8],u=e[9],d=e[10],p=e[11],m=e[12],v=e[13],f=e[14],g=e[15],y=u*f*l-v*d*l+v*c*p-o*f*p-u*c*g+o*d*g,x=m*d*l-h*f*l-m*c*p+s*f*p+h*c*g-s*d*g,S=h*v*l-m*u*l+m*o*p-s*v*p-h*o*g+s*u*g,R=m*u*c-h*v*c-m*o*d+s*v*d+h*o*f-s*u*f,C=t*y+n*x+r*S+a*R;if(C===0)return this.set(0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0);let U=1/C;return e[0]=y*U,e[1]=(v*d*a-u*f*a-v*r*p+n*f*p+u*r*g-n*d*g)*U,e[2]=(o*f*a-v*c*a+v*r*l-n*f*l-o*r*g+n*c*g)*U,e[3]=(u*c*a-o*d*a-u*r*l+n*d*l+o*r*p-n*c*p)*U,e[4]=x*U,e[5]=(h*f*a-m*d*a+m*r*p-t*f*p-h*r*g+t*d*g)*U,e[6]=(m*c*a-s*f*a-m*r*l+t*f*l+s*r*g-t*c*g)*U,e[7]=(s*d*a-h*c*a+h*r*l-t*d*l-s*r*p+t*c*p)*U,e[8]=S*U,e[9]=(m*u*a-h*v*a-m*n*p+t*v*p+h*n*g-t*u*g)*U,e[10]=(s*v*a-m*o*a+m*n*l-t*v*l-s*n*g+t*o*g)*U,e[11]=(h*o*a-s*u*a-h*n*l+t*u*l+s*n*p-t*o*p)*U,e[12]=R*U,e[13]=(h*v*r-m*u*r+m*n*d-t*v*d-h*n*f+t*u*f)*U,e[14]=(m*o*r-s*v*r-m*n*c+t*v*c+s*n*f-t*o*f)*U,e[15]=(s*u*r-h*o*r+h*n*c-t*u*c-s*n*d+t*o*d)*U,this}scale(e){let t=this.elements,n=e.x,r=e.y,a=e.z;return t[0]*=n,t[4]*=r,t[8]*=a,t[1]*=n,t[5]*=r,t[9]*=a,t[2]*=n,t[6]*=r,t[10]*=a,t[3]*=n,t[7]*=r,t[11]*=a,this}getMaxScaleOnAxis(){let e=this.elements,t=e[0]*e[0]+e[1]*e[1]+e[2]*e[2],n=e[4]*e[4]+e[5]*e[5]+e[6]*e[6],r=e[8]*e[8]+e[9]*e[9]+e[10]*e[10];return Math.sqrt(Math.max(t,n,r))}makeTranslation(e,t,n){return e.isVector3?this.set(1,0,0,e.x,0,1,0,e.y,0,0,1,e.z,0,0,0,1):this.set(1,0,0,e,0,1,0,t,0,0,1,n,0,0,0,1),this}makeRotationX(e){let t=Math.cos(e),n=Math.sin(e);return this.set(1,0,0,0,0,t,-n,0,0,n,t,0,0,0,0,1),this}makeRotationY(e){let t=Math.cos(e),n=Math.sin(e);return this.set(t,0,n,0,0,1,0,0,-n,0,t,0,0,0,0,1),this}makeRotationZ(e){let t=Math.cos(e),n=Math.sin(e);return this.set(t,-n,0,0,n,t,0,0,0,0,1,0,0,0,0,1),this}makeRotationAxis(e,t){let n=Math.cos(t),r=Math.sin(t),a=1-n,s=e.x,o=e.y,c=e.z,l=a*s,h=a*o;return this.set(l*s+n,l*o-r*c,l*c+r*o,0,l*o+r*c,h*o+n,h*c-r*s,0,l*c-r*o,h*c+r*s,a*c*c+n,0,0,0,0,1),this}makeScale(e,t,n){return this.set(e,0,0,0,0,t,0,0,0,0,n,0,0,0,0,1),this}makeShear(e,t,n,r,a,s){return this.set(1,n,a,0,e,1,s,0,t,r,1,0,0,0,0,1),this}compose(e,t,n){let r=this.elements,a=t._x,s=t._y,o=t._z,c=t._w,l=a+a,h=s+s,u=o+o,d=a*l,p=a*h,m=a*u,v=s*h,f=s*u,g=o*u,y=c*l,x=c*h,S=c*u,R=n.x,C=n.y,U=n.z;return r[0]=(1-(v+g))*R,r[1]=(p+S)*R,r[2]=(m-x)*R,r[3]=0,r[4]=(p-S)*C,r[5]=(1-(d+g))*C,r[6]=(f+y)*C,r[7]=0,r[8]=(m+x)*U,r[9]=(f-y)*U,r[10]=(1-(d+v))*U,r[11]=0,r[12]=e.x,r[13]=e.y,r[14]=e.z,r[15]=1,this}decompose(e,t,n){let r=this.elements,a=Vr.set(r[0],r[1],r[2]).length(),s=Vr.set(r[4],r[5],r[6]).length(),o=Vr.set(r[8],r[9],r[10]).length();this.determinant()<0&&(a=-a),e.x=r[12],e.y=r[13],e.z=r[14],zn.copy(this);let c=1/a,l=1/s,h=1/o;return zn.elements[0]*=c,zn.elements[1]*=c,zn.elements[2]*=c,zn.elements[4]*=l,zn.elements[5]*=l,zn.elements[6]*=l,zn.elements[8]*=h,zn.elements[9]*=h,zn.elements[10]*=h,t.setFromRotationMatrix(zn),n.x=a,n.y=s,n.z=o,this}makePerspective(e,t,n,r,a,s,o=2e3,c=!1){let l=this.elements,h=2*a/(t-e),u=2*a/(n-r),d=(t+e)/(t-e),p=(n+r)/(n-r),m,v;if(c)m=a/(s-a),v=s*a/(s-a);else if(o===Ai)m=-(s+a)/(s-a),v=-2*s*a/(s-a);else{if(o!==Ba)throw new Error("THREE.Matrix4.makePerspective(): Invalid coordinate system: "+o);m=-s/(s-a),v=-s*a/(s-a)}return l[0]=h,l[4]=0,l[8]=d,l[12]=0,l[1]=0,l[5]=u,l[9]=p,l[13]=0,l[2]=0,l[6]=0,l[10]=m,l[14]=v,l[3]=0,l[7]=0,l[11]=-1,l[15]=0,this}makeOrthographic(e,t,n,r,a,s,o=2e3,c=!1){let l=this.elements,h=2/(t-e),u=2/(n-r),d=-(t+e)/(t-e),p=-(n+r)/(n-r),m,v;if(c)m=1/(s-a),v=s/(s-a);else if(o===Ai)m=-2/(s-a),v=-(s+a)/(s-a);else{if(o!==Ba)throw new Error("THREE.Matrix4.makeOrthographic(): Invalid coordinate system: "+o);m=-1/(s-a),v=-a/(s-a)}return l[0]=h,l[4]=0,l[8]=0,l[12]=d,l[1]=0,l[5]=u,l[9]=0,l[13]=p,l[2]=0,l[6]=0,l[10]=m,l[14]=v,l[3]=0,l[7]=0,l[11]=0,l[15]=1,this}equals(e){let t=this.elements,n=e.elements;for(let r=0;r<16;r++)if(t[r]!==n[r])return!1;return!0}fromArray(e,t=0){for(let n=0;n<16;n++)this.elements[n]=e[n+t];return this}toArray(e=[],t=0){let n=this.elements;return e[t]=n[0],e[t+1]=n[1],e[t+2]=n[2],e[t+3]=n[3],e[t+4]=n[4],e[t+5]=n[5],e[t+6]=n[6],e[t+7]=n[7],e[t+8]=n[8],e[t+9]=n[9],e[t+10]=n[10],e[t+11]=n[11],e[t+12]=n[12],e[t+13]=n[13],e[t+14]=n[14],e[t+15]=n[15],e}},Vr=new E,zn=new We,Tp=new E(0,0,0),Ep=new E(1,1,1),qi=new E,ws=new E,wn=new E,qh=new We,Yh=new Nt,en=class i{constructor(e=0,t=0,n=0,r=i.DEFAULT_ORDER){this.isEuler=!0,this._x=e,this._y=t,this._z=n,this._order=r}get x(){return this._x}set x(e){this._x=e,this._onChangeCallback()}get y(){return this._y}set y(e){this._y=e,this._onChangeCallback()}get z(){return this._z}set z(e){this._z=e,this._onChangeCallback()}get order(){return this._order}set order(e){this._order=e,this._onChangeCallback()}set(e,t,n,r=this._order){return this._x=e,this._y=t,this._z=n,this._order=r,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._order)}copy(e){return this._x=e._x,this._y=e._y,this._z=e._z,this._order=e._order,this._onChangeCallback(),this}setFromRotationMatrix(e,t=this._order,n=!0){let r=e.elements,a=r[0],s=r[4],o=r[8],c=r[1],l=r[5],h=r[9],u=r[2],d=r[6],p=r[10];switch(t){case"XYZ":this._y=Math.asin(it(o,-1,1)),Math.abs(o)<.9999999?(this._x=Math.atan2(-h,p),this._z=Math.atan2(-s,a)):(this._x=Math.atan2(d,l),this._z=0);break;case"YXZ":this._x=Math.asin(-it(h,-1,1)),Math.abs(h)<.9999999?(this._y=Math.atan2(o,p),this._z=Math.atan2(c,l)):(this._y=Math.atan2(-u,a),this._z=0);break;case"ZXY":this._x=Math.asin(it(d,-1,1)),Math.abs(d)<.9999999?(this._y=Math.atan2(-u,p),this._z=Math.atan2(-s,l)):(this._y=0,this._z=Math.atan2(c,a));break;case"ZYX":this._y=Math.asin(-it(u,-1,1)),Math.abs(u)<.9999999?(this._x=Math.atan2(d,p),this._z=Math.atan2(c,a)):(this._x=0,this._z=Math.atan2(-s,l));break;case"YZX":this._z=Math.asin(it(c,-1,1)),Math.abs(c)<.9999999?(this._x=Math.atan2(-h,l),this._y=Math.atan2(-u,a)):(this._x=0,this._y=Math.atan2(o,p));break;case"XZY":this._z=Math.asin(-it(s,-1,1)),Math.abs(s)<.9999999?(this._x=Math.atan2(d,l),this._y=Math.atan2(o,a)):(this._x=Math.atan2(-h,p),this._y=0);break;default:console.warn("THREE.Euler: .setFromRotationMatrix() encountered an unknown order: "+t)}return this._order=t,n===!0&&this._onChangeCallback(),this}setFromQuaternion(e,t,n){return qh.makeRotationFromQuaternion(e),this.setFromRotationMatrix(qh,t,n)}setFromVector3(e,t=this._order){return this.set(e.x,e.y,e.z,t)}reorder(e){return Yh.setFromEuler(this),this.setFromQuaternion(Yh,e)}equals(e){return e._x===this._x&&e._y===this._y&&e._z===this._z&&e._order===this._order}fromArray(e){return this._x=e[0],this._y=e[1],this._z=e[2],e[3]!==void 0&&(this._order=e[3]),this._onChangeCallback(),this}toArray(e=[],t=0){return e[t]=this._x,e[t+1]=this._y,e[t+2]=this._z,e[t+3]=this._order,e}_onChange(e){return this._onChangeCallback=e,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._order}};en.DEFAULT_ORDER="XYZ";var Ha=class{constructor(){this.mask=1}set(e){this.mask=1<<e>>>0}enable(e){this.mask|=1<<e}enableAll(){this.mask=-1}toggle(e){this.mask^=1<<e}disable(e){this.mask&=~(1<<e)}disableAll(){this.mask=0}test(e){return(this.mask&e.mask)!==0}isEnabled(e){return!!(this.mask&1<<e)}},wp=0,Zh=new E,Wr=new Nt,Si=new We,As=new E,Ra=new E,Ap=new E,Rp=new Nt,Jh=new E(1,0,0),Kh=new E(0,1,0),$h=new E(0,0,1),Qh={type:"added"},Cp={type:"removed"},Xr={type:"childadded",child:null},Fl={type:"childremoved",child:null},Qt=class i extends Ri{constructor(){super(),this.isObject3D=!0,Object.defineProperty(this,"id",{value:wp++}),this.uuid=Ir(),this.name="",this.type="Object3D",this.parent=null,this.children=[],this.up=i.DEFAULT_UP.clone();let e=new E,t=new en,n=new Nt,r=new E(1,1,1);t._onChange(function(){n.setFromEuler(t,!1)}),n._onChange(function(){t.setFromQuaternion(n,void 0,!1)}),Object.defineProperties(this,{position:{configurable:!0,enumerable:!0,value:e},rotation:{configurable:!0,enumerable:!0,value:t},quaternion:{configurable:!0,enumerable:!0,value:n},scale:{configurable:!0,enumerable:!0,value:r},modelViewMatrix:{value:new We},normalMatrix:{value:new et}}),this.matrix=new We,this.matrixWorld=new We,this.matrixAutoUpdate=i.DEFAULT_MATRIX_AUTO_UPDATE,this.matrixWorldAutoUpdate=i.DEFAULT_MATRIX_WORLD_AUTO_UPDATE,this.matrixWorldNeedsUpdate=!1,this.layers=new Ha,this.visible=!0,this.castShadow=!1,this.receiveShadow=!1,this.frustumCulled=!0,this.renderOrder=0,this.animations=[],this.customDepthMaterial=void 0,this.customDistanceMaterial=void 0,this.userData={}}onBeforeShadow(){}onAfterShadow(){}onBeforeRender(){}onAfterRender(){}applyMatrix4(e){this.matrixAutoUpdate&&this.updateMatrix(),this.matrix.premultiply(e),this.matrix.decompose(this.position,this.quaternion,this.scale)}applyQuaternion(e){return this.quaternion.premultiply(e),this}setRotationFromAxisAngle(e,t){this.quaternion.setFromAxisAngle(e,t)}setRotationFromEuler(e){this.quaternion.setFromEuler(e,!0)}setRotationFromMatrix(e){this.quaternion.setFromRotationMatrix(e)}setRotationFromQuaternion(e){this.quaternion.copy(e)}rotateOnAxis(e,t){return Wr.setFromAxisAngle(e,t),this.quaternion.multiply(Wr),this}rotateOnWorldAxis(e,t){return Wr.setFromAxisAngle(e,t),this.quaternion.premultiply(Wr),this}rotateX(e){return this.rotateOnAxis(Jh,e)}rotateY(e){return this.rotateOnAxis(Kh,e)}rotateZ(e){return this.rotateOnAxis($h,e)}translateOnAxis(e,t){return Zh.copy(e).applyQuaternion(this.quaternion),this.position.add(Zh.multiplyScalar(t)),this}translateX(e){return this.translateOnAxis(Jh,e)}translateY(e){return this.translateOnAxis(Kh,e)}translateZ(e){return this.translateOnAxis($h,e)}localToWorld(e){return this.updateWorldMatrix(!0,!1),e.applyMatrix4(this.matrixWorld)}worldToLocal(e){return this.updateWorldMatrix(!0,!1),e.applyMatrix4(Si.copy(this.matrixWorld).invert())}lookAt(e,t,n){e.isVector3?As.copy(e):As.set(e,t,n);let r=this.parent;this.updateWorldMatrix(!0,!1),Ra.setFromMatrixPosition(this.matrixWorld),this.isCamera||this.isLight?Si.lookAt(Ra,As,this.up):Si.lookAt(As,Ra,this.up),this.quaternion.setFromRotationMatrix(Si),r&&(Si.extractRotation(r.matrixWorld),Wr.setFromRotationMatrix(Si),this.quaternion.premultiply(Wr.invert()))}add(e){if(arguments.length>1){for(let t=0;t<arguments.length;t++)this.add(arguments[t]);return this}return e===this?(console.error("THREE.Object3D.add: object can't be added as a child of itself.",e),this):(e&&e.isObject3D?(e.removeFromParent(),e.parent=this,this.children.push(e),e.dispatchEvent(Qh),Xr.child=e,this.dispatchEvent(Xr),Xr.child=null):console.error("THREE.Object3D.add: object not an instance of THREE.Object3D.",e),this)}remove(e){if(arguments.length>1){for(let n=0;n<arguments.length;n++)this.remove(arguments[n]);return this}let t=this.children.indexOf(e);return t!==-1&&(e.parent=null,this.children.splice(t,1),e.dispatchEvent(Cp),Fl.child=e,this.dispatchEvent(Fl),Fl.child=null),this}removeFromParent(){let e=this.parent;return e!==null&&e.remove(this),this}clear(){return this.remove(...this.children)}attach(e){return this.updateWorldMatrix(!0,!1),Si.copy(this.matrixWorld).invert(),e.parent!==null&&(e.parent.updateWorldMatrix(!0,!1),Si.multiply(e.parent.matrixWorld)),e.applyMatrix4(Si),e.removeFromParent(),e.parent=this,this.children.push(e),e.updateWorldMatrix(!1,!0),e.dispatchEvent(Qh),Xr.child=e,this.dispatchEvent(Xr),Xr.child=null,this}getObjectById(e){return this.getObjectByProperty("id",e)}getObjectByName(e){return this.getObjectByProperty("name",e)}getObjectByProperty(e,t){if(this[e]===t)return this;for(let n=0,r=this.children.length;n<r;n++){let a=this.children[n].getObjectByProperty(e,t);if(a!==void 0)return a}}getObjectsByProperty(e,t,n=[]){this[e]===t&&n.push(this);let r=this.children;for(let a=0,s=r.length;a<s;a++)r[a].getObjectsByProperty(e,t,n);return n}getWorldPosition(e){return this.updateWorldMatrix(!0,!1),e.setFromMatrixPosition(this.matrixWorld)}getWorldQuaternion(e){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(Ra,e,Ap),e}getWorldScale(e){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(Ra,Rp,e),e}getWorldDirection(e){this.updateWorldMatrix(!0,!1);let t=this.matrixWorld.elements;return e.set(t[8],t[9],t[10]).normalize()}raycast(){}traverse(e){e(this);let t=this.children;for(let n=0,r=t.length;n<r;n++)t[n].traverse(e)}traverseVisible(e){if(this.visible===!1)return;e(this);let t=this.children;for(let n=0,r=t.length;n<r;n++)t[n].traverseVisible(e)}traverseAncestors(e){let t=this.parent;t!==null&&(e(t),t.traverseAncestors(e))}updateMatrix(){this.matrix.compose(this.position,this.quaternion,this.scale),this.matrixWorldNeedsUpdate=!0}updateMatrixWorld(e){this.matrixAutoUpdate&&this.updateMatrix(),(this.matrixWorldNeedsUpdate||e)&&(this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),this.matrixWorldNeedsUpdate=!1,e=!0);let t=this.children;for(let n=0,r=t.length;n<r;n++)t[n].updateMatrixWorld(e)}updateWorldMatrix(e,t){let n=this.parent;if(e===!0&&n!==null&&n.updateWorldMatrix(!0,!1),this.matrixAutoUpdate&&this.updateMatrix(),this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),t===!0){let r=this.children;for(let a=0,s=r.length;a<s;a++)r[a].updateWorldMatrix(!1,!0)}}toJSON(e){let t=e===void 0||typeof e=="string",n={};t&&(e={geometries:{},materials:{},textures:{},images:{},shapes:{},skeletons:{},animations:{},nodes:{}},n.metadata={version:4.7,type:"Object",generator:"Object3D.toJSON"});let r={};function a(o,c){return o[c.uuid]===void 0&&(o[c.uuid]=c.toJSON(e)),c.uuid}if(r.uuid=this.uuid,r.type=this.type,this.name!==""&&(r.name=this.name),this.castShadow===!0&&(r.castShadow=!0),this.receiveShadow===!0&&(r.receiveShadow=!0),this.visible===!1&&(r.visible=!1),this.frustumCulled===!1&&(r.frustumCulled=!1),this.renderOrder!==0&&(r.renderOrder=this.renderOrder),Object.keys(this.userData).length>0&&(r.userData=this.userData),r.layers=this.layers.mask,r.matrix=this.matrix.toArray(),r.up=this.up.toArray(),this.matrixAutoUpdate===!1&&(r.matrixAutoUpdate=!1),this.isInstancedMesh&&(r.type="InstancedMesh",r.count=this.count,r.instanceMatrix=this.instanceMatrix.toJSON(),this.instanceColor!==null&&(r.instanceColor=this.instanceColor.toJSON())),this.isBatchedMesh&&(r.type="BatchedMesh",r.perObjectFrustumCulled=this.perObjectFrustumCulled,r.sortObjects=this.sortObjects,r.drawRanges=this._drawRanges,r.reservedRanges=this._reservedRanges,r.geometryInfo=this._geometryInfo.map(o=>({...o,boundingBox:o.boundingBox?o.boundingBox.toJSON():void 0,boundingSphere:o.boundingSphere?o.boundingSphere.toJSON():void 0})),r.instanceInfo=this._instanceInfo.map(o=>({...o})),r.availableInstanceIds=this._availableInstanceIds.slice(),r.availableGeometryIds=this._availableGeometryIds.slice(),r.nextIndexStart=this._nextIndexStart,r.nextVertexStart=this._nextVertexStart,r.geometryCount=this._geometryCount,r.maxInstanceCount=this._maxInstanceCount,r.maxVertexCount=this._maxVertexCount,r.maxIndexCount=this._maxIndexCount,r.geometryInitialized=this._geometryInitialized,r.matricesTexture=this._matricesTexture.toJSON(e),r.indirectTexture=this._indirectTexture.toJSON(e),this._colorsTexture!==null&&(r.colorsTexture=this._colorsTexture.toJSON(e)),this.boundingSphere!==null&&(r.boundingSphere=this.boundingSphere.toJSON()),this.boundingBox!==null&&(r.boundingBox=this.boundingBox.toJSON())),this.isScene)this.background&&(this.background.isColor?r.background=this.background.toJSON():this.background.isTexture&&(r.background=this.background.toJSON(e).uuid)),this.environment&&this.environment.isTexture&&this.environment.isRenderTargetTexture!==!0&&(r.environment=this.environment.toJSON(e).uuid);else if(this.isMesh||this.isLine||this.isPoints){r.geometry=a(e.geometries,this.geometry);let o=this.geometry.parameters;if(o!==void 0&&o.shapes!==void 0){let c=o.shapes;if(Array.isArray(c))for(let l=0,h=c.length;l<h;l++){let u=c[l];a(e.shapes,u)}else a(e.shapes,c)}}if(this.isSkinnedMesh&&(r.bindMode=this.bindMode,r.bindMatrix=this.bindMatrix.toArray(),this.skeleton!==void 0&&(a(e.skeletons,this.skeleton),r.skeleton=this.skeleton.uuid)),this.material!==void 0)if(Array.isArray(this.material)){let o=[];for(let c=0,l=this.material.length;c<l;c++)o.push(a(e.materials,this.material[c]));r.material=o}else r.material=a(e.materials,this.material);if(this.children.length>0){r.children=[];for(let o=0;o<this.children.length;o++)r.children.push(this.children[o].toJSON(e).object)}if(this.animations.length>0){r.animations=[];for(let o=0;o<this.animations.length;o++){let c=this.animations[o];r.animations.push(a(e.animations,c))}}if(t){let o=s(e.geometries),c=s(e.materials),l=s(e.textures),h=s(e.images),u=s(e.shapes),d=s(e.skeletons),p=s(e.animations),m=s(e.nodes);o.length>0&&(n.geometries=o),c.length>0&&(n.materials=c),l.length>0&&(n.textures=l),h.length>0&&(n.images=h),u.length>0&&(n.shapes=u),d.length>0&&(n.skeletons=d),p.length>0&&(n.animations=p),m.length>0&&(n.nodes=m)}return n.object=r,n;function s(o){let c=[];for(let l in o){let h=o[l];delete h.metadata,c.push(h)}return c}}clone(e){return new this.constructor().copy(this,e)}copy(e,t=!0){if(this.name=e.name,this.up.copy(e.up),this.position.copy(e.position),this.rotation.order=e.rotation.order,this.quaternion.copy(e.quaternion),this.scale.copy(e.scale),this.matrix.copy(e.matrix),this.matrixWorld.copy(e.matrixWorld),this.matrixAutoUpdate=e.matrixAutoUpdate,this.matrixWorldAutoUpdate=e.matrixWorldAutoUpdate,this.matrixWorldNeedsUpdate=e.matrixWorldNeedsUpdate,this.layers.mask=e.layers.mask,this.visible=e.visible,this.castShadow=e.castShadow,this.receiveShadow=e.receiveShadow,this.frustumCulled=e.frustumCulled,this.renderOrder=e.renderOrder,this.animations=e.animations.slice(),this.userData=JSON.parse(JSON.stringify(e.userData)),t===!0)for(let n=0;n<e.children.length;n++){let r=e.children[n];this.add(r.clone())}return this}};Qt.DEFAULT_UP=new E(0,1,0),Qt.DEFAULT_MATRIX_AUTO_UPDATE=!0,Qt.DEFAULT_MATRIX_WORLD_AUTO_UPDATE=!0;var Hn=new E,bi=new E,Ol=new E,Ti=new E,jr=new E,qr=new E,eu=new E,Bl=new E,kl=new E,zl=new E,Hl=new Tt,Gl=new Tt,Vl=new Tt,Ei=class i{constructor(e=new E,t=new E,n=new E){this.a=e,this.b=t,this.c=n}static getNormal(e,t,n,r){r.subVectors(n,t),Hn.subVectors(e,t),r.cross(Hn);let a=r.lengthSq();return a>0?r.multiplyScalar(1/Math.sqrt(a)):r.set(0,0,0)}static getBarycoord(e,t,n,r,a){Hn.subVectors(r,t),bi.subVectors(n,t),Ol.subVectors(e,t);let s=Hn.dot(Hn),o=Hn.dot(bi),c=Hn.dot(Ol),l=bi.dot(bi),h=bi.dot(Ol),u=s*l-o*o;if(u===0)return a.set(0,0,0),null;let d=1/u,p=(l*c-o*h)*d,m=(s*h-o*c)*d;return a.set(1-p-m,m,p)}static containsPoint(e,t,n,r){return this.getBarycoord(e,t,n,r,Ti)!==null&&Ti.x>=0&&Ti.y>=0&&Ti.x+Ti.y<=1}static getInterpolation(e,t,n,r,a,s,o,c){return this.getBarycoord(e,t,n,r,Ti)===null?(c.x=0,c.y=0,"z"in c&&(c.z=0),"w"in c&&(c.w=0),null):(c.setScalar(0),c.addScaledVector(a,Ti.x),c.addScaledVector(s,Ti.y),c.addScaledVector(o,Ti.z),c)}static getInterpolatedAttribute(e,t,n,r,a,s){return Hl.setScalar(0),Gl.setScalar(0),Vl.setScalar(0),Hl.fromBufferAttribute(e,t),Gl.fromBufferAttribute(e,n),Vl.fromBufferAttribute(e,r),s.setScalar(0),s.addScaledVector(Hl,a.x),s.addScaledVector(Gl,a.y),s.addScaledVector(Vl,a.z),s}static isFrontFacing(e,t,n,r){return Hn.subVectors(n,t),bi.subVectors(e,t),Hn.cross(bi).dot(r)<0}set(e,t,n){return this.a.copy(e),this.b.copy(t),this.c.copy(n),this}setFromPointsAndIndices(e,t,n,r){return this.a.copy(e[t]),this.b.copy(e[n]),this.c.copy(e[r]),this}setFromAttributeAndIndices(e,t,n,r){return this.a.fromBufferAttribute(e,t),this.b.fromBufferAttribute(e,n),this.c.fromBufferAttribute(e,r),this}clone(){return new this.constructor().copy(this)}copy(e){return this.a.copy(e.a),this.b.copy(e.b),this.c.copy(e.c),this}getArea(){return Hn.subVectors(this.c,this.b),bi.subVectors(this.a,this.b),.5*Hn.cross(bi).length()}getMidpoint(e){return e.addVectors(this.a,this.b).add(this.c).multiplyScalar(1/3)}getNormal(e){return i.getNormal(this.a,this.b,this.c,e)}getPlane(e){return e.setFromCoplanarPoints(this.a,this.b,this.c)}getBarycoord(e,t){return i.getBarycoord(e,this.a,this.b,this.c,t)}getInterpolation(e,t,n,r,a){return i.getInterpolation(e,this.a,this.b,this.c,t,n,r,a)}containsPoint(e){return i.containsPoint(e,this.a,this.b,this.c)}isFrontFacing(e){return i.isFrontFacing(this.a,this.b,this.c,e)}intersectsBox(e){return e.intersectsTriangle(this)}closestPointToPoint(e,t){let n=this.a,r=this.b,a=this.c,s,o;jr.subVectors(r,n),qr.subVectors(a,n),Bl.subVectors(e,n);let c=jr.dot(Bl),l=qr.dot(Bl);if(c<=0&&l<=0)return t.copy(n);kl.subVectors(e,r);let h=jr.dot(kl),u=qr.dot(kl);if(h>=0&&u<=h)return t.copy(r);let d=c*u-h*l;if(d<=0&&c>=0&&h<=0)return s=c/(c-h),t.copy(n).addScaledVector(jr,s);zl.subVectors(e,a);let p=jr.dot(zl),m=qr.dot(zl);if(m>=0&&p<=m)return t.copy(a);let v=p*l-c*m;if(v<=0&&l>=0&&m<=0)return o=l/(l-m),t.copy(n).addScaledVector(qr,o);let f=h*m-p*u;if(f<=0&&u-h>=0&&p-m>=0)return eu.subVectors(a,r),o=(u-h)/(u-h+(p-m)),t.copy(r).addScaledVector(eu,o);let g=1/(f+v+d);return s=v*g,o=d*g,t.copy(n).addScaledVector(jr,s).addScaledVector(qr,o)}equals(e){return e.a.equals(this.a)&&e.b.equals(this.b)&&e.c.equals(this.c)}},dd={aliceblue:15792383,antiquewhite:16444375,aqua:65535,aquamarine:8388564,azure:15794175,beige:16119260,bisque:16770244,black:0,blanchedalmond:16772045,blue:255,blueviolet:9055202,brown:10824234,burlywood:14596231,cadetblue:6266528,chartreuse:8388352,chocolate:13789470,coral:16744272,cornflowerblue:6591981,cornsilk:16775388,crimson:14423100,cyan:65535,darkblue:139,darkcyan:35723,darkgoldenrod:12092939,darkgray:11119017,darkgreen:25600,darkgrey:11119017,darkkhaki:12433259,darkmagenta:9109643,darkolivegreen:5597999,darkorange:16747520,darkorchid:10040012,darkred:9109504,darksalmon:15308410,darkseagreen:9419919,darkslateblue:4734347,darkslategray:3100495,darkslategrey:3100495,darkturquoise:52945,darkviolet:9699539,deeppink:16716947,deepskyblue:49151,dimgray:6908265,dimgrey:6908265,dodgerblue:2003199,firebrick:11674146,floralwhite:16775920,forestgreen:2263842,fuchsia:16711935,gainsboro:14474460,ghostwhite:16316671,gold:16766720,goldenrod:14329120,gray:8421504,green:32768,greenyellow:11403055,grey:8421504,honeydew:15794160,hotpink:16738740,indianred:13458524,indigo:4915330,ivory:16777200,khaki:15787660,lavender:15132410,lavenderblush:16773365,lawngreen:8190976,lemonchiffon:16775885,lightblue:11393254,lightcoral:15761536,lightcyan:14745599,lightgoldenrodyellow:16448210,lightgray:13882323,lightgreen:9498256,lightgrey:13882323,lightpink:16758465,lightsalmon:16752762,lightseagreen:2142890,lightskyblue:8900346,lightslategray:7833753,lightslategrey:7833753,lightsteelblue:11584734,lightyellow:16777184,lime:65280,limegreen:3329330,linen:16445670,magenta:16711935,maroon:8388608,mediumaquamarine:6737322,mediumblue:205,mediumorchid:12211667,mediumpurple:9662683,mediumseagreen:3978097,mediumslateblue:8087790,mediumspringgreen:64154,mediumturquoise:4772300,mediumvioletred:13047173,midnightblue:1644912,mintcream:16121850,mistyrose:16770273,moccasin:16770229,navajowhite:16768685,navy:128,oldlace:16643558,olive:8421376,olivedrab:7048739,orange:16753920,orangered:16729344,orchid:14315734,palegoldenrod:15657130,palegreen:10025880,paleturquoise:11529966,palevioletred:14381203,papayawhip:16773077,peachpuff:16767673,peru:13468991,pink:16761035,plum:14524637,powderblue:11591910,purple:8388736,rebeccapurple:6697881,red:16711680,rosybrown:12357519,royalblue:4286945,saddlebrown:9127187,salmon:16416882,sandybrown:16032864,seagreen:3050327,seashell:16774638,sienna:10506797,silver:12632256,skyblue:8900331,slateblue:6970061,slategray:7372944,slategrey:7372944,snow:16775930,springgreen:65407,steelblue:4620980,tan:13808780,teal:32896,thistle:14204888,tomato:16737095,turquoise:4251856,violet:15631086,wheat:16113331,white:16777215,whitesmoke:16119285,yellow:16776960,yellowgreen:10145074},Yi={h:0,s:0,l:0},Rs={h:0,s:0,l:0};function Wl(i,e,t){return t<0&&(t+=1),t>1&&(t-=1),t<1/6?i+6*(e-i)*t:t<.5?e:t<2/3?i+6*(e-i)*(2/3-t):i}var Xe=class{constructor(e,t,n){return this.isColor=!0,this.r=1,this.g=1,this.b=1,this.set(e,t,n)}set(e,t,n){if(t===void 0&&n===void 0){let r=e;r&&r.isColor?this.copy(r):typeof r=="number"?this.setHex(r):typeof r=="string"&&this.setStyle(r)}else this.setRGB(e,t,n);return this}setScalar(e){return this.r=e,this.g=e,this.b=e,this}setHex(e,t=Xt){return e=Math.floor(e),this.r=(e>>16&255)/255,this.g=(e>>8&255)/255,this.b=(255&e)/255,ht.colorSpaceToWorking(this,t),this}setRGB(e,t,n,r=ht.workingColorSpace){return this.r=e,this.g=t,this.b=n,ht.colorSpaceToWorking(this,r),this}setHSL(e,t,n,r=ht.workingColorSpace){if(e=rc(e,1),t=it(t,0,1),n=it(n,0,1),t===0)this.r=this.g=this.b=n;else{let a=n<=.5?n*(1+t):n+t-n*t,s=2*n-a;this.r=Wl(s,a,e+1/3),this.g=Wl(s,a,e),this.b=Wl(s,a,e-1/3)}return ht.colorSpaceToWorking(this,r),this}setStyle(e,t=Xt){function n(a){a!==void 0&&parseFloat(a)<1&&console.warn("THREE.Color: Alpha component of "+e+" will be ignored.")}let r;if(r=/^(\w+)\(([^\)]*)\)/.exec(e)){let a,s=r[1],o=r[2];switch(s){case"rgb":case"rgba":if(a=/^\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*(?:,\s*(\d*\.?\d+)\s*)?$/.exec(o))return n(a[4]),this.setRGB(Math.min(255,parseInt(a[1],10))/255,Math.min(255,parseInt(a[2],10))/255,Math.min(255,parseInt(a[3],10))/255,t);if(a=/^\s*(\d+)\%\s*,\s*(\d+)\%\s*,\s*(\d+)\%\s*(?:,\s*(\d*\.?\d+)\s*)?$/.exec(o))return n(a[4]),this.setRGB(Math.min(100,parseInt(a[1],10))/100,Math.min(100,parseInt(a[2],10))/100,Math.min(100,parseInt(a[3],10))/100,t);break;case"hsl":case"hsla":if(a=/^\s*(\d*\.?\d+)\s*,\s*(\d*\.?\d+)\%\s*,\s*(\d*\.?\d+)\%\s*(?:,\s*(\d*\.?\d+)\s*)?$/.exec(o))return n(a[4]),this.setHSL(parseFloat(a[1])/360,parseFloat(a[2])/100,parseFloat(a[3])/100,t);break;default:console.warn("THREE.Color: Unknown color model "+e)}}else if(r=/^\#([A-Fa-f\d]+)$/.exec(e)){let a=r[1],s=a.length;if(s===3)return this.setRGB(parseInt(a.charAt(0),16)/15,parseInt(a.charAt(1),16)/15,parseInt(a.charAt(2),16)/15,t);if(s===6)return this.setHex(parseInt(a,16),t);console.warn("THREE.Color: Invalid hex color "+e)}else if(e&&e.length>0)return this.setColorName(e,t);return this}setColorName(e,t=Xt){let n=dd[e.toLowerCase()];return n!==void 0?this.setHex(n,t):console.warn("THREE.Color: Unknown color "+e),this}clone(){return new this.constructor(this.r,this.g,this.b)}copy(e){return this.r=e.r,this.g=e.g,this.b=e.b,this}copySRGBToLinear(e){return this.r=wi(e.r),this.g=wi(e.g),this.b=wi(e.b),this}copyLinearToSRGB(e){return this.r=Qr(e.r),this.g=Qr(e.g),this.b=Qr(e.b),this}convertSRGBToLinear(){return this.copySRGBToLinear(this),this}convertLinearToSRGB(){return this.copyLinearToSRGB(this),this}getHex(e=Xt){return ht.workingToColorSpace(an.copy(this),e),65536*Math.round(it(255*an.r,0,255))+256*Math.round(it(255*an.g,0,255))+Math.round(it(255*an.b,0,255))}getHexString(e=Xt){return("000000"+this.getHex(e).toString(16)).slice(-6)}getHSL(e,t=ht.workingColorSpace){ht.workingToColorSpace(an.copy(this),t);let n=an.r,r=an.g,a=an.b,s=Math.max(n,r,a),o=Math.min(n,r,a),c,l,h=(o+s)/2;if(o===s)c=0,l=0;else{let u=s-o;switch(l=h<=.5?u/(s+o):u/(2-s-o),s){case n:c=(r-a)/u+(r<a?6:0);break;case r:c=(a-n)/u+2;break;case a:c=(n-r)/u+4}c/=6}return e.h=c,e.s=l,e.l=h,e}getRGB(e,t=ht.workingColorSpace){return ht.workingToColorSpace(an.copy(this),t),e.r=an.r,e.g=an.g,e.b=an.b,e}getStyle(e=Xt){ht.workingToColorSpace(an.copy(this),e);let t=an.r,n=an.g,r=an.b;return e!==Xt?`color(${e} ${t.toFixed(3)} ${n.toFixed(3)} ${r.toFixed(3)})`:`rgb(${Math.round(255*t)},${Math.round(255*n)},${Math.round(255*r)})`}offsetHSL(e,t,n){return this.getHSL(Yi),this.setHSL(Yi.h+e,Yi.s+t,Yi.l+n)}add(e){return this.r+=e.r,this.g+=e.g,this.b+=e.b,this}addColors(e,t){return this.r=e.r+t.r,this.g=e.g+t.g,this.b=e.b+t.b,this}addScalar(e){return this.r+=e,this.g+=e,this.b+=e,this}sub(e){return this.r=Math.max(0,this.r-e.r),this.g=Math.max(0,this.g-e.g),this.b=Math.max(0,this.b-e.b),this}multiply(e){return this.r*=e.r,this.g*=e.g,this.b*=e.b,this}multiplyScalar(e){return this.r*=e,this.g*=e,this.b*=e,this}lerp(e,t){return this.r+=(e.r-this.r)*t,this.g+=(e.g-this.g)*t,this.b+=(e.b-this.b)*t,this}lerpColors(e,t,n){return this.r=e.r+(t.r-e.r)*n,this.g=e.g+(t.g-e.g)*n,this.b=e.b+(t.b-e.b)*n,this}lerpHSL(e,t){this.getHSL(Yi),e.getHSL(Rs);let n=Da(Yi.h,Rs.h,t),r=Da(Yi.s,Rs.s,t),a=Da(Yi.l,Rs.l,t);return this.setHSL(n,r,a),this}setFromVector3(e){return this.r=e.x,this.g=e.y,this.b=e.z,this}applyMatrix3(e){let t=this.r,n=this.g,r=this.b,a=e.elements;return this.r=a[0]*t+a[3]*n+a[6]*r,this.g=a[1]*t+a[4]*n+a[7]*r,this.b=a[2]*t+a[5]*n+a[8]*r,this}equals(e){return e.r===this.r&&e.g===this.g&&e.b===this.b}fromArray(e,t=0){return this.r=e[t],this.g=e[t+1],this.b=e[t+2],this}toArray(e=[],t=0){return e[t]=this.r,e[t+1]=this.g,e[t+2]=this.b,e}fromBufferAttribute(e,t){return this.r=e.getX(t),this.g=e.getY(t),this.b=e.getZ(t),this}toJSON(){return this.getHex()}*[Symbol.iterator](){yield this.r,yield this.g,yield this.b}},an=new Xe;Xe.NAMES=dd;var Ip=0,Ci=class extends Ri{constructor(){super(),this.isMaterial=!0,Object.defineProperty(this,"id",{value:Ip++}),this.uuid=Ir(),this.name="",this.type="Material",this.blending=1,this.side=0,this.vertexColors=!1,this.opacity=1,this.transparent=!1,this.alphaHash=!1,this.blendSrc=204,this.blendDst=205,this.blendEquation=100,this.blendSrcAlpha=null,this.blendDstAlpha=null,this.blendEquationAlpha=null,this.blendColor=new Xe(0,0,0),this.blendAlpha=0,this.depthFunc=3,this.depthTest=!0,this.depthWrite=!0,this.stencilWriteMask=255,this.stencilFunc=519,this.stencilRef=0,this.stencilFuncMask=255,this.stencilFail=yr,this.stencilZFail=yr,this.stencilZPass=yr,this.stencilWrite=!1,this.clippingPlanes=null,this.clipIntersection=!1,this.clipShadows=!1,this.shadowSide=null,this.colorWrite=!0,this.precision=null,this.polygonOffset=!1,this.polygonOffsetFactor=0,this.polygonOffsetUnits=0,this.dithering=!1,this.alphaToCoverage=!1,this.premultipliedAlpha=!1,this.forceSinglePass=!1,this.allowOverride=!0,this.visible=!0,this.toneMapped=!0,this.userData={},this.version=0,this._alphaTest=0}get alphaTest(){return this._alphaTest}set alphaTest(e){this._alphaTest>0!=e>0&&this.version++,this._alphaTest=e}onBeforeRender(){}onBeforeCompile(){}customProgramCacheKey(){return this.onBeforeCompile.toString()}setValues(e){if(e!==void 0)for(let t in e){let n=e[t];if(n===void 0){console.warn(`THREE.Material: parameter '${t}' has value of undefined.`);continue}let r=this[t];r!==void 0?r&&r.isColor?r.set(n):r&&r.isVector3&&n&&n.isVector3?r.copy(n):this[t]=n:console.warn(`THREE.Material: '${t}' is not a property of THREE.${this.type}.`)}}toJSON(e){let t=e===void 0||typeof e=="string";t&&(e={textures:{},images:{}});let n={metadata:{version:4.7,type:"Material",generator:"Material.toJSON"}};function r(a){let s=[];for(let o in a){let c=a[o];delete c.metadata,s.push(c)}return s}if(n.uuid=this.uuid,n.type=this.type,this.name!==""&&(n.name=this.name),this.color&&this.color.isColor&&(n.color=this.color.getHex()),this.roughness!==void 0&&(n.roughness=this.roughness),this.metalness!==void 0&&(n.metalness=this.metalness),this.sheen!==void 0&&(n.sheen=this.sheen),this.sheenColor&&this.sheenColor.isColor&&(n.sheenColor=this.sheenColor.getHex()),this.sheenRoughness!==void 0&&(n.sheenRoughness=this.sheenRoughness),this.emissive&&this.emissive.isColor&&(n.emissive=this.emissive.getHex()),this.emissiveIntensity!==void 0&&this.emissiveIntensity!==1&&(n.emissiveIntensity=this.emissiveIntensity),this.specular&&this.specular.isColor&&(n.specular=this.specular.getHex()),this.specularIntensity!==void 0&&(n.specularIntensity=this.specularIntensity),this.specularColor&&this.specularColor.isColor&&(n.specularColor=this.specularColor.getHex()),this.shininess!==void 0&&(n.shininess=this.shininess),this.clearcoat!==void 0&&(n.clearcoat=this.clearcoat),this.clearcoatRoughness!==void 0&&(n.clearcoatRoughness=this.clearcoatRoughness),this.clearcoatMap&&this.clearcoatMap.isTexture&&(n.clearcoatMap=this.clearcoatMap.toJSON(e).uuid),this.clearcoatRoughnessMap&&this.clearcoatRoughnessMap.isTexture&&(n.clearcoatRoughnessMap=this.clearcoatRoughnessMap.toJSON(e).uuid),this.clearcoatNormalMap&&this.clearcoatNormalMap.isTexture&&(n.clearcoatNormalMap=this.clearcoatNormalMap.toJSON(e).uuid,n.clearcoatNormalScale=this.clearcoatNormalScale.toArray()),this.sheenColorMap&&this.sheenColorMap.isTexture&&(n.sheenColorMap=this.sheenColorMap.toJSON(e).uuid),this.sheenRoughnessMap&&this.sheenRoughnessMap.isTexture&&(n.sheenRoughnessMap=this.sheenRoughnessMap.toJSON(e).uuid),this.dispersion!==void 0&&(n.dispersion=this.dispersion),this.iridescence!==void 0&&(n.iridescence=this.iridescence),this.iridescenceIOR!==void 0&&(n.iridescenceIOR=this.iridescenceIOR),this.iridescenceThicknessRange!==void 0&&(n.iridescenceThicknessRange=this.iridescenceThicknessRange),this.iridescenceMap&&this.iridescenceMap.isTexture&&(n.iridescenceMap=this.iridescenceMap.toJSON(e).uuid),this.iridescenceThicknessMap&&this.iridescenceThicknessMap.isTexture&&(n.iridescenceThicknessMap=this.iridescenceThicknessMap.toJSON(e).uuid),this.anisotropy!==void 0&&(n.anisotropy=this.anisotropy),this.anisotropyRotation!==void 0&&(n.anisotropyRotation=this.anisotropyRotation),this.anisotropyMap&&this.anisotropyMap.isTexture&&(n.anisotropyMap=this.anisotropyMap.toJSON(e).uuid),this.map&&this.map.isTexture&&(n.map=this.map.toJSON(e).uuid),this.matcap&&this.matcap.isTexture&&(n.matcap=this.matcap.toJSON(e).uuid),this.alphaMap&&this.alphaMap.isTexture&&(n.alphaMap=this.alphaMap.toJSON(e).uuid),this.lightMap&&this.lightMap.isTexture&&(n.lightMap=this.lightMap.toJSON(e).uuid,n.lightMapIntensity=this.lightMapIntensity),this.aoMap&&this.aoMap.isTexture&&(n.aoMap=this.aoMap.toJSON(e).uuid,n.aoMapIntensity=this.aoMapIntensity),this.bumpMap&&this.bumpMap.isTexture&&(n.bumpMap=this.bumpMap.toJSON(e).uuid,n.bumpScale=this.bumpScale),this.normalMap&&this.normalMap.isTexture&&(n.normalMap=this.normalMap.toJSON(e).uuid,n.normalMapType=this.normalMapType,n.normalScale=this.normalScale.toArray()),this.displacementMap&&this.displacementMap.isTexture&&(n.displacementMap=this.displacementMap.toJSON(e).uuid,n.displacementScale=this.displacementScale,n.displacementBias=this.displacementBias),this.roughnessMap&&this.roughnessMap.isTexture&&(n.roughnessMap=this.roughnessMap.toJSON(e).uuid),this.metalnessMap&&this.metalnessMap.isTexture&&(n.metalnessMap=this.metalnessMap.toJSON(e).uuid),this.emissiveMap&&this.emissiveMap.isTexture&&(n.emissiveMap=this.emissiveMap.toJSON(e).uuid),this.specularMap&&this.specularMap.isTexture&&(n.specularMap=this.specularMap.toJSON(e).uuid),this.specularIntensityMap&&this.specularIntensityMap.isTexture&&(n.specularIntensityMap=this.specularIntensityMap.toJSON(e).uuid),this.specularColorMap&&this.specularColorMap.isTexture&&(n.specularColorMap=this.specularColorMap.toJSON(e).uuid),this.envMap&&this.envMap.isTexture&&(n.envMap=this.envMap.toJSON(e).uuid,this.combine!==void 0&&(n.combine=this.combine)),this.envMapRotation!==void 0&&(n.envMapRotation=this.envMapRotation.toArray()),this.envMapIntensity!==void 0&&(n.envMapIntensity=this.envMapIntensity),this.reflectivity!==void 0&&(n.reflectivity=this.reflectivity),this.refractionRatio!==void 0&&(n.refractionRatio=this.refractionRatio),this.gradientMap&&this.gradientMap.isTexture&&(n.gradientMap=this.gradientMap.toJSON(e).uuid),this.transmission!==void 0&&(n.transmission=this.transmission),this.transmissionMap&&this.transmissionMap.isTexture&&(n.transmissionMap=this.transmissionMap.toJSON(e).uuid),this.thickness!==void 0&&(n.thickness=this.thickness),this.thicknessMap&&this.thicknessMap.isTexture&&(n.thicknessMap=this.thicknessMap.toJSON(e).uuid),this.attenuationDistance!==void 0&&this.attenuationDistance!==1/0&&(n.attenuationDistance=this.attenuationDistance),this.attenuationColor!==void 0&&(n.attenuationColor=this.attenuationColor.getHex()),this.size!==void 0&&(n.size=this.size),this.shadowSide!==null&&(n.shadowSide=this.shadowSide),this.sizeAttenuation!==void 0&&(n.sizeAttenuation=this.sizeAttenuation),this.blending!==1&&(n.blending=this.blending),this.side!==0&&(n.side=this.side),this.vertexColors===!0&&(n.vertexColors=!0),this.opacity<1&&(n.opacity=this.opacity),this.transparent===!0&&(n.transparent=!0),this.blendSrc!==204&&(n.blendSrc=this.blendSrc),this.blendDst!==205&&(n.blendDst=this.blendDst),this.blendEquation!==100&&(n.blendEquation=this.blendEquation),this.blendSrcAlpha!==null&&(n.blendSrcAlpha=this.blendSrcAlpha),this.blendDstAlpha!==null&&(n.blendDstAlpha=this.blendDstAlpha),this.blendEquationAlpha!==null&&(n.blendEquationAlpha=this.blendEquationAlpha),this.blendColor&&this.blendColor.isColor&&(n.blendColor=this.blendColor.getHex()),this.blendAlpha!==0&&(n.blendAlpha=this.blendAlpha),this.depthFunc!==3&&(n.depthFunc=this.depthFunc),this.depthTest===!1&&(n.depthTest=this.depthTest),this.depthWrite===!1&&(n.depthWrite=this.depthWrite),this.colorWrite===!1&&(n.colorWrite=this.colorWrite),this.stencilWriteMask!==255&&(n.stencilWriteMask=this.stencilWriteMask),this.stencilFunc!==519&&(n.stencilFunc=this.stencilFunc),this.stencilRef!==0&&(n.stencilRef=this.stencilRef),this.stencilFuncMask!==255&&(n.stencilFuncMask=this.stencilFuncMask),this.stencilFail!==yr&&(n.stencilFail=this.stencilFail),this.stencilZFail!==yr&&(n.stencilZFail=this.stencilZFail),this.stencilZPass!==yr&&(n.stencilZPass=this.stencilZPass),this.stencilWrite===!0&&(n.stencilWrite=this.stencilWrite),this.rotation!==void 0&&this.rotation!==0&&(n.rotation=this.rotation),this.polygonOffset===!0&&(n.polygonOffset=!0),this.polygonOffsetFactor!==0&&(n.polygonOffsetFactor=this.polygonOffsetFactor),this.polygonOffsetUnits!==0&&(n.polygonOffsetUnits=this.polygonOffsetUnits),this.linewidth!==void 0&&this.linewidth!==1&&(n.linewidth=this.linewidth),this.dashSize!==void 0&&(n.dashSize=this.dashSize),this.gapSize!==void 0&&(n.gapSize=this.gapSize),this.scale!==void 0&&(n.scale=this.scale),this.dithering===!0&&(n.dithering=!0),this.alphaTest>0&&(n.alphaTest=this.alphaTest),this.alphaHash===!0&&(n.alphaHash=!0),this.alphaToCoverage===!0&&(n.alphaToCoverage=!0),this.premultipliedAlpha===!0&&(n.premultipliedAlpha=!0),this.forceSinglePass===!0&&(n.forceSinglePass=!0),this.wireframe===!0&&(n.wireframe=!0),this.wireframeLinewidth>1&&(n.wireframeLinewidth=this.wireframeLinewidth),this.wireframeLinecap!=="round"&&(n.wireframeLinecap=this.wireframeLinecap),this.wireframeLinejoin!=="round"&&(n.wireframeLinejoin=this.wireframeLinejoin),this.flatShading===!0&&(n.flatShading=!0),this.visible===!1&&(n.visible=!1),this.toneMapped===!1&&(n.toneMapped=!1),this.fog===!1&&(n.fog=!1),Object.keys(this.userData).length>0&&(n.userData=this.userData),t){let a=r(e.textures),s=r(e.images);a.length>0&&(n.textures=a),s.length>0&&(n.images=s)}return n}clone(){return new this.constructor().copy(this)}copy(e){this.name=e.name,this.blending=e.blending,this.side=e.side,this.vertexColors=e.vertexColors,this.opacity=e.opacity,this.transparent=e.transparent,this.blendSrc=e.blendSrc,this.blendDst=e.blendDst,this.blendEquation=e.blendEquation,this.blendSrcAlpha=e.blendSrcAlpha,this.blendDstAlpha=e.blendDstAlpha,this.blendEquationAlpha=e.blendEquationAlpha,this.blendColor.copy(e.blendColor),this.blendAlpha=e.blendAlpha,this.depthFunc=e.depthFunc,this.depthTest=e.depthTest,this.depthWrite=e.depthWrite,this.stencilWriteMask=e.stencilWriteMask,this.stencilFunc=e.stencilFunc,this.stencilRef=e.stencilRef,this.stencilFuncMask=e.stencilFuncMask,this.stencilFail=e.stencilFail,this.stencilZFail=e.stencilZFail,this.stencilZPass=e.stencilZPass,this.stencilWrite=e.stencilWrite;let t=e.clippingPlanes,n=null;if(t!==null){let r=t.length;n=new Array(r);for(let a=0;a!==r;++a)n[a]=t[a].clone()}return this.clippingPlanes=n,this.clipIntersection=e.clipIntersection,this.clipShadows=e.clipShadows,this.shadowSide=e.shadowSide,this.colorWrite=e.colorWrite,this.precision=e.precision,this.polygonOffset=e.polygonOffset,this.polygonOffsetFactor=e.polygonOffsetFactor,this.polygonOffsetUnits=e.polygonOffsetUnits,this.dithering=e.dithering,this.alphaTest=e.alphaTest,this.alphaHash=e.alphaHash,this.alphaToCoverage=e.alphaToCoverage,this.premultipliedAlpha=e.premultipliedAlpha,this.forceSinglePass=e.forceSinglePass,this.visible=e.visible,this.toneMapped=e.toneMapped,this.userData=JSON.parse(JSON.stringify(e.userData)),this}dispose(){this.dispatchEvent({type:"dispose"})}set needsUpdate(e){e===!0&&this.version++}},Ft=class extends Ci{constructor(e){super(),this.isMeshBasicMaterial=!0,this.type="MeshBasicMaterial",this.color=new Xe(16777215),this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.specularMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new en,this.combine=0,this.reflectivity=1,this.refractionRatio=.98,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.specularMap=e.specularMap,this.alphaMap=e.alphaMap,this.envMap=e.envMap,this.envMapRotation.copy(e.envMapRotation),this.combine=e.combine,this.reflectivity=e.reflectivity,this.refractionRatio=e.refractionRatio,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.fog=e.fog,this}},n0=Pp();function Pp(){let i=new ArrayBuffer(4),e=new Float32Array(i),t=new Uint32Array(i),n=new Uint32Array(512),r=new Uint32Array(512);for(let c=0;c<256;++c){let l=c-127;l<-27?(n[c]=0,n[256|c]=32768,r[c]=24,r[256|c]=24):l<-14?(n[c]=1024>>-l-14,n[256|c]=1024>>-l-14|32768,r[c]=-l-1,r[256|c]=-l-1):l<=15?(n[c]=l+15<<10,n[256|c]=l+15<<10|32768,r[c]=13,r[256|c]=13):l<128?(n[c]=31744,n[256|c]=64512,r[c]=24,r[256|c]=24):(n[c]=31744,n[256|c]=64512,r[c]=13,r[256|c]=13)}let a=new Uint32Array(2048),s=new Uint32Array(64),o=new Uint32Array(64);for(let c=1;c<1024;++c){let l=c<<13,h=0;for(;!(8388608&l);)l<<=1,h-=8388608;l&=-8388609,h+=947912704,a[c]=l|h}for(let c=1024;c<2048;++c)a[c]=939524096+(c-1024<<13);for(let c=1;c<31;++c)s[c]=c<<23;s[31]=1199570944,s[32]=2147483648;for(let c=33;c<63;++c)s[c]=2147483648+(c-32<<23);s[63]=3347054592;for(let c=1;c<64;++c)c!==32&&(o[c]=1024);return{floatView:e,uint32View:t,baseTable:n,shiftTable:r,mantissaTable:a,exponentTable:s,offsetTable:o}}var Ut=new E,Cs=new pe,Lp=0,mt=class{constructor(e,t,n=!1){if(Array.isArray(e))throw new TypeError("THREE.BufferAttribute: array should be a Typed Array.");this.isBufferAttribute=!0,Object.defineProperty(this,"id",{value:Lp++}),this.name="",this.array=e,this.itemSize=t,this.count=e!==void 0?e.length/t:0,this.normalized=n,this.usage=ic,this.updateRanges=[],this.gpuType=jn,this.version=0}onUploadCallback(){}set needsUpdate(e){e===!0&&this.version++}setUsage(e){return this.usage=e,this}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}copy(e){return this.name=e.name,this.array=new e.array.constructor(e.array),this.itemSize=e.itemSize,this.count=e.count,this.normalized=e.normalized,this.usage=e.usage,this.gpuType=e.gpuType,this}copyAt(e,t,n){e*=this.itemSize,n*=t.itemSize;for(let r=0,a=this.itemSize;r<a;r++)this.array[e+r]=t.array[n+r];return this}copyArray(e){return this.array.set(e),this}applyMatrix3(e){if(this.itemSize===2)for(let t=0,n=this.count;t<n;t++)Cs.fromBufferAttribute(this,t),Cs.applyMatrix3(e),this.setXY(t,Cs.x,Cs.y);else if(this.itemSize===3)for(let t=0,n=this.count;t<n;t++)Ut.fromBufferAttribute(this,t),Ut.applyMatrix3(e),this.setXYZ(t,Ut.x,Ut.y,Ut.z);return this}applyMatrix4(e){for(let t=0,n=this.count;t<n;t++)Ut.fromBufferAttribute(this,t),Ut.applyMatrix4(e),this.setXYZ(t,Ut.x,Ut.y,Ut.z);return this}applyNormalMatrix(e){for(let t=0,n=this.count;t<n;t++)Ut.fromBufferAttribute(this,t),Ut.applyNormalMatrix(e),this.setXYZ(t,Ut.x,Ut.y,Ut.z);return this}transformDirection(e){for(let t=0,n=this.count;t<n;t++)Ut.fromBufferAttribute(this,t),Ut.transformDirection(e),this.setXYZ(t,Ut.x,Ut.y,Ut.z);return this}set(e,t=0){return this.array.set(e,t),this}getComponent(e,t){let n=this.array[e*this.itemSize+t];return this.normalized&&(n=Kr(n,this.array)),n}setComponent(e,t,n){return this.normalized&&(n=dn(n,this.array)),this.array[e*this.itemSize+t]=n,this}getX(e){let t=this.array[e*this.itemSize];return this.normalized&&(t=Kr(t,this.array)),t}setX(e,t){return this.normalized&&(t=dn(t,this.array)),this.array[e*this.itemSize]=t,this}getY(e){let t=this.array[e*this.itemSize+1];return this.normalized&&(t=Kr(t,this.array)),t}setY(e,t){return this.normalized&&(t=dn(t,this.array)),this.array[e*this.itemSize+1]=t,this}getZ(e){let t=this.array[e*this.itemSize+2];return this.normalized&&(t=Kr(t,this.array)),t}setZ(e,t){return this.normalized&&(t=dn(t,this.array)),this.array[e*this.itemSize+2]=t,this}getW(e){let t=this.array[e*this.itemSize+3];return this.normalized&&(t=Kr(t,this.array)),t}setW(e,t){return this.normalized&&(t=dn(t,this.array)),this.array[e*this.itemSize+3]=t,this}setXY(e,t,n){return e*=this.itemSize,this.normalized&&(t=dn(t,this.array),n=dn(n,this.array)),this.array[e+0]=t,this.array[e+1]=n,this}setXYZ(e,t,n,r){return e*=this.itemSize,this.normalized&&(t=dn(t,this.array),n=dn(n,this.array),r=dn(r,this.array)),this.array[e+0]=t,this.array[e+1]=n,this.array[e+2]=r,this}setXYZW(e,t,n,r,a){return e*=this.itemSize,this.normalized&&(t=dn(t,this.array),n=dn(n,this.array),r=dn(r,this.array),a=dn(a,this.array)),this.array[e+0]=t,this.array[e+1]=n,this.array[e+2]=r,this.array[e+3]=a,this}onUpload(e){return this.onUploadCallback=e,this}clone(){return new this.constructor(this.array,this.itemSize).copy(this)}toJSON(){let e={itemSize:this.itemSize,type:this.array.constructor.name,array:Array.from(this.array),normalized:this.normalized};return this.name!==""&&(e.name=this.name),this.usage!==ic&&(e.usage=this.usage),e}};var Ga=class extends mt{constructor(e,t,n){super(new Uint16Array(e),t,n)}};var Va=class extends mt{constructor(e,t,n){super(new Uint32Array(e),t,n)}};var Ke=class extends mt{constructor(e,t,n){super(new Float32Array(e),t,n)}},Dp=0,Un=new We,Xl=new Qt,Yr=new E,An=new Nn,Ca=new Nn,Wt=new E,gt=class i extends Ri{constructor(){super(),this.isBufferGeometry=!0,Object.defineProperty(this,"id",{value:Dp++}),this.uuid=Ir(),this.name="",this.type="BufferGeometry",this.index=null,this.indirect=null,this.attributes={},this.morphAttributes={},this.morphTargetsRelative=!1,this.groups=[],this.boundingBox=null,this.boundingSphere=null,this.drawRange={start:0,count:1/0},this.userData={}}getIndex(){return this.index}setIndex(e){return Array.isArray(e)?this.index=new(eh(e)?Va:Ga)(e,1):this.index=e,this}setIndirect(e){return this.indirect=e,this}getIndirect(){return this.indirect}getAttribute(e){return this.attributes[e]}setAttribute(e,t){return this.attributes[e]=t,this}deleteAttribute(e){return delete this.attributes[e],this}hasAttribute(e){return this.attributes[e]!==void 0}addGroup(e,t,n=0){this.groups.push({start:e,count:t,materialIndex:n})}clearGroups(){this.groups=[]}setDrawRange(e,t){this.drawRange.start=e,this.drawRange.count=t}applyMatrix4(e){let t=this.attributes.position;t!==void 0&&(t.applyMatrix4(e),t.needsUpdate=!0);let n=this.attributes.normal;if(n!==void 0){let a=new et().getNormalMatrix(e);n.applyNormalMatrix(a),n.needsUpdate=!0}let r=this.attributes.tangent;return r!==void 0&&(r.transformDirection(e),r.needsUpdate=!0),this.boundingBox!==null&&this.computeBoundingBox(),this.boundingSphere!==null&&this.computeBoundingSphere(),this}applyQuaternion(e){return Un.makeRotationFromQuaternion(e),this.applyMatrix4(Un),this}rotateX(e){return Un.makeRotationX(e),this.applyMatrix4(Un),this}rotateY(e){return Un.makeRotationY(e),this.applyMatrix4(Un),this}rotateZ(e){return Un.makeRotationZ(e),this.applyMatrix4(Un),this}translate(e,t,n){return Un.makeTranslation(e,t,n),this.applyMatrix4(Un),this}scale(e,t,n){return Un.makeScale(e,t,n),this.applyMatrix4(Un),this}lookAt(e){return Xl.lookAt(e),Xl.updateMatrix(),this.applyMatrix4(Xl.matrix),this}center(){return this.computeBoundingBox(),this.boundingBox.getCenter(Yr).negate(),this.translate(Yr.x,Yr.y,Yr.z),this}setFromPoints(e){let t=this.getAttribute("position");if(t===void 0){let n=[];for(let r=0,a=e.length;r<a;r++){let s=e[r];n.push(s.x,s.y,s.z||0)}this.setAttribute("position",new Ke(n,3))}else{let n=Math.min(e.length,t.count);for(let r=0;r<n;r++){let a=e[r];t.setXYZ(r,a.x,a.y,a.z||0)}e.length>t.count&&console.warn("THREE.BufferGeometry: Buffer size too small for points data. Use .dispose() and create a new geometry."),t.needsUpdate=!0}return this}computeBoundingBox(){this.boundingBox===null&&(this.boundingBox=new Nn);let e=this.attributes.position,t=this.morphAttributes.position;if(e&&e.isGLBufferAttribute)return console.error("THREE.BufferGeometry.computeBoundingBox(): GLBufferAttribute requires a manual bounding box.",this),void this.boundingBox.set(new E(-1/0,-1/0,-1/0),new E(1/0,1/0,1/0));if(e!==void 0){if(this.boundingBox.setFromBufferAttribute(e),t)for(let n=0,r=t.length;n<r;n++){let a=t[n];An.setFromBufferAttribute(a),this.morphTargetsRelative?(Wt.addVectors(this.boundingBox.min,An.min),this.boundingBox.expandByPoint(Wt),Wt.addVectors(this.boundingBox.max,An.max),this.boundingBox.expandByPoint(Wt)):(this.boundingBox.expandByPoint(An.min),this.boundingBox.expandByPoint(An.max))}}else this.boundingBox.makeEmpty();(isNaN(this.boundingBox.min.x)||isNaN(this.boundingBox.min.y)||isNaN(this.boundingBox.min.z))&&console.error('THREE.BufferGeometry.computeBoundingBox(): Computed min/max have NaN values. The "position" attribute is likely to have NaN values.',this)}computeBoundingSphere(){this.boundingSphere===null&&(this.boundingSphere=new Fn);let e=this.attributes.position,t=this.morphAttributes.position;if(e&&e.isGLBufferAttribute)return console.error("THREE.BufferGeometry.computeBoundingSphere(): GLBufferAttribute requires a manual bounding sphere.",this),void this.boundingSphere.set(new E,1/0);if(e){let n=this.boundingSphere.center;if(An.setFromBufferAttribute(e),t)for(let a=0,s=t.length;a<s;a++){let o=t[a];Ca.setFromBufferAttribute(o),this.morphTargetsRelative?(Wt.addVectors(An.min,Ca.min),An.expandByPoint(Wt),Wt.addVectors(An.max,Ca.max),An.expandByPoint(Wt)):(An.expandByPoint(Ca.min),An.expandByPoint(Ca.max))}An.getCenter(n);let r=0;for(let a=0,s=e.count;a<s;a++)Wt.fromBufferAttribute(e,a),r=Math.max(r,n.distanceToSquared(Wt));if(t)for(let a=0,s=t.length;a<s;a++){let o=t[a],c=this.morphTargetsRelative;for(let l=0,h=o.count;l<h;l++)Wt.fromBufferAttribute(o,l),c&&(Yr.fromBufferAttribute(e,l),Wt.add(Yr)),r=Math.max(r,n.distanceToSquared(Wt))}this.boundingSphere.radius=Math.sqrt(r),isNaN(this.boundingSphere.radius)&&console.error('THREE.BufferGeometry.computeBoundingSphere(): Computed radius is NaN. The "position" attribute is likely to have NaN values.',this)}}computeTangents(){let e=this.index,t=this.attributes;if(e===null||t.position===void 0||t.normal===void 0||t.uv===void 0)return void console.error("THREE.BufferGeometry: .computeTangents() failed. Missing required attributes (index, position, normal or uv)");let n=t.position,r=t.normal,a=t.uv;this.hasAttribute("tangent")===!1&&this.setAttribute("tangent",new mt(new Float32Array(4*n.count),4));let s=this.getAttribute("tangent"),o=[],c=[];for(let k=0;k<n.count;k++)o[k]=new E,c[k]=new E;let l=new E,h=new E,u=new E,d=new pe,p=new pe,m=new pe,v=new E,f=new E;function g(k,D,J){l.fromBufferAttribute(n,k),h.fromBufferAttribute(n,D),u.fromBufferAttribute(n,J),d.fromBufferAttribute(a,k),p.fromBufferAttribute(a,D),m.fromBufferAttribute(a,J),h.sub(l),u.sub(l),p.sub(d),m.sub(d);let K=1/(p.x*m.y-m.x*p.y);isFinite(K)&&(v.copy(h).multiplyScalar(m.y).addScaledVector(u,-p.y).multiplyScalar(K),f.copy(u).multiplyScalar(p.x).addScaledVector(h,-m.x).multiplyScalar(K),o[k].add(v),o[D].add(v),o[J].add(v),c[k].add(f),c[D].add(f),c[J].add(f))}let y=this.groups;y.length===0&&(y=[{start:0,count:e.count}]);for(let k=0,D=y.length;k<D;++k){let J=y[k],K=J.start;for(let V=K,ae=K+J.count;V<ae;V+=3)g(e.getX(V+0),e.getX(V+1),e.getX(V+2))}let x=new E,S=new E,R=new E,C=new E;function U(k){R.fromBufferAttribute(r,k),C.copy(R);let D=o[k];x.copy(D),x.sub(R.multiplyScalar(R.dot(D))).normalize(),S.crossVectors(C,D);let J=S.dot(c[k])<0?-1:1;s.setXYZW(k,x.x,x.y,x.z,J)}for(let k=0,D=y.length;k<D;++k){let J=y[k],K=J.start;for(let V=K,ae=K+J.count;V<ae;V+=3)U(e.getX(V+0)),U(e.getX(V+1)),U(e.getX(V+2))}}computeVertexNormals(){let e=this.index,t=this.getAttribute("position");if(t!==void 0){let n=this.getAttribute("normal");if(n===void 0)n=new mt(new Float32Array(3*t.count),3),this.setAttribute("normal",n);else for(let d=0,p=n.count;d<p;d++)n.setXYZ(d,0,0,0);let r=new E,a=new E,s=new E,o=new E,c=new E,l=new E,h=new E,u=new E;if(e)for(let d=0,p=e.count;d<p;d+=3){let m=e.getX(d+0),v=e.getX(d+1),f=e.getX(d+2);r.fromBufferAttribute(t,m),a.fromBufferAttribute(t,v),s.fromBufferAttribute(t,f),h.subVectors(s,a),u.subVectors(r,a),h.cross(u),o.fromBufferAttribute(n,m),c.fromBufferAttribute(n,v),l.fromBufferAttribute(n,f),o.add(h),c.add(h),l.add(h),n.setXYZ(m,o.x,o.y,o.z),n.setXYZ(v,c.x,c.y,c.z),n.setXYZ(f,l.x,l.y,l.z)}else for(let d=0,p=t.count;d<p;d+=3)r.fromBufferAttribute(t,d+0),a.fromBufferAttribute(t,d+1),s.fromBufferAttribute(t,d+2),h.subVectors(s,a),u.subVectors(r,a),h.cross(u),n.setXYZ(d+0,h.x,h.y,h.z),n.setXYZ(d+1,h.x,h.y,h.z),n.setXYZ(d+2,h.x,h.y,h.z);this.normalizeNormals(),n.needsUpdate=!0}}normalizeNormals(){let e=this.attributes.normal;for(let t=0,n=e.count;t<n;t++)Wt.fromBufferAttribute(e,t),Wt.normalize(),e.setXYZ(t,Wt.x,Wt.y,Wt.z)}toNonIndexed(){function e(o,c){let l=o.array,h=o.itemSize,u=o.normalized,d=new l.constructor(c.length*h),p=0,m=0;for(let v=0,f=c.length;v<f;v++){p=o.isInterleavedBufferAttribute?c[v]*o.data.stride+o.offset:c[v]*h;for(let g=0;g<h;g++)d[m++]=l[p++]}return new mt(d,h,u)}if(this.index===null)return console.warn("THREE.BufferGeometry.toNonIndexed(): BufferGeometry is already non-indexed."),this;let t=new i,n=this.index.array,r=this.attributes;for(let o in r){let c=e(r[o],n);t.setAttribute(o,c)}let a=this.morphAttributes;for(let o in a){let c=[],l=a[o];for(let h=0,u=l.length;h<u;h++){let d=e(l[h],n);c.push(d)}t.morphAttributes[o]=c}t.morphTargetsRelative=this.morphTargetsRelative;let s=this.groups;for(let o=0,c=s.length;o<c;o++){let l=s[o];t.addGroup(l.start,l.count,l.materialIndex)}return t}toJSON(){let e={metadata:{version:4.7,type:"BufferGeometry",generator:"BufferGeometry.toJSON"}};if(e.uuid=this.uuid,e.type=this.type,this.name!==""&&(e.name=this.name),Object.keys(this.userData).length>0&&(e.userData=this.userData),this.parameters!==void 0){let c=this.parameters;for(let l in c)c[l]!==void 0&&(e[l]=c[l]);return e}e.data={attributes:{}};let t=this.index;t!==null&&(e.data.index={type:t.array.constructor.name,array:Array.prototype.slice.call(t.array)});let n=this.attributes;for(let c in n){let l=n[c];e.data.attributes[c]=l.toJSON(e.data)}let r={},a=!1;for(let c in this.morphAttributes){let l=this.morphAttributes[c],h=[];for(let u=0,d=l.length;u<d;u++){let p=l[u];h.push(p.toJSON(e.data))}h.length>0&&(r[c]=h,a=!0)}a&&(e.data.morphAttributes=r,e.data.morphTargetsRelative=this.morphTargetsRelative);let s=this.groups;s.length>0&&(e.data.groups=JSON.parse(JSON.stringify(s)));let o=this.boundingSphere;return o!==null&&(e.data.boundingSphere=o.toJSON()),e}clone(){return new this.constructor().copy(this)}copy(e){this.index=null,this.attributes={},this.morphAttributes={},this.groups=[],this.boundingBox=null,this.boundingSphere=null;let t={};this.name=e.name;let n=e.index;n!==null&&this.setIndex(n.clone());let r=e.attributes;for(let l in r){let h=r[l];this.setAttribute(l,h.clone(t))}let a=e.morphAttributes;for(let l in a){let h=[],u=a[l];for(let d=0,p=u.length;d<p;d++)h.push(u[d].clone(t));this.morphAttributes[l]=h}this.morphTargetsRelative=e.morphTargetsRelative;let s=e.groups;for(let l=0,h=s.length;l<h;l++){let u=s[l];this.addGroup(u.start,u.count,u.materialIndex)}let o=e.boundingBox;o!==null&&(this.boundingBox=o.clone());let c=e.boundingSphere;return c!==null&&(this.boundingSphere=c.clone()),this.drawRange.start=e.drawRange.start,this.drawRange.count=e.drawRange.count,this.userData=e.userData,this}dispose(){this.dispatchEvent({type:"dispose"})}},tu=new We,vr=new Mr,Is=new Fn,nu=new E,Ps=new E,Ls=new E,Ds=new E,jl=new E,Us=new E,iu=new E,Ns=new E,ke=class extends Qt{constructor(e=new gt,t=new Ft){super(),this.isMesh=!0,this.type="Mesh",this.geometry=e,this.material=t,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.count=1,this.updateMorphTargets()}copy(e,t){return super.copy(e,t),e.morphTargetInfluences!==void 0&&(this.morphTargetInfluences=e.morphTargetInfluences.slice()),e.morphTargetDictionary!==void 0&&(this.morphTargetDictionary=Object.assign({},e.morphTargetDictionary)),this.material=Array.isArray(e.material)?e.material.slice():e.material,this.geometry=e.geometry,this}updateMorphTargets(){let e=this.geometry.morphAttributes,t=Object.keys(e);if(t.length>0){let n=e[t[0]];if(n!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let r=0,a=n.length;r<a;r++){let s=n[r].name||String(r);this.morphTargetInfluences.push(0),this.morphTargetDictionary[s]=r}}}}getVertexPosition(e,t){let n=this.geometry,r=n.attributes.position,a=n.morphAttributes.position,s=n.morphTargetsRelative;t.fromBufferAttribute(r,e);let o=this.morphTargetInfluences;if(a&&o){Us.set(0,0,0);for(let c=0,l=a.length;c<l;c++){let h=o[c],u=a[c];h!==0&&(jl.fromBufferAttribute(u,e),s?Us.addScaledVector(jl,h):Us.addScaledVector(jl.sub(t),h))}t.add(Us)}return t}raycast(e,t){let n=this.geometry,r=this.material,a=this.matrixWorld;if(r!==void 0){if(n.boundingSphere===null&&n.computeBoundingSphere(),Is.copy(n.boundingSphere),Is.applyMatrix4(a),vr.copy(e.ray).recast(e.near),Is.containsPoint(vr.origin)===!1&&(vr.intersectSphere(Is,nu)===null||vr.origin.distanceToSquared(nu)>(e.far-e.near)**2))return;tu.copy(a).invert(),vr.copy(e.ray).applyMatrix4(tu),n.boundingBox!==null&&vr.intersectsBox(n.boundingBox)===!1||this._computeIntersections(e,t,vr)}}_computeIntersections(e,t,n){let r,a=this.geometry,s=this.material,o=a.index,c=a.attributes.position,l=a.attributes.uv,h=a.attributes.uv1,u=a.attributes.normal,d=a.groups,p=a.drawRange;if(o!==null)if(Array.isArray(s))for(let m=0,v=d.length;m<v;m++){let f=d[m],g=s[f.materialIndex];for(let y=Math.max(f.start,p.start),x=Math.min(o.count,Math.min(f.start+f.count,p.start+p.count));y<x;y+=3)r=Fs(this,g,e,n,l,h,u,o.getX(y),o.getX(y+1),o.getX(y+2)),r&&(r.faceIndex=Math.floor(y/3),r.face.materialIndex=f.materialIndex,t.push(r))}else for(let m=Math.max(0,p.start),v=Math.min(o.count,p.start+p.count);m<v;m+=3)r=Fs(this,s,e,n,l,h,u,o.getX(m),o.getX(m+1),o.getX(m+2)),r&&(r.faceIndex=Math.floor(m/3),t.push(r));else if(c!==void 0)if(Array.isArray(s))for(let m=0,v=d.length;m<v;m++){let f=d[m],g=s[f.materialIndex];for(let y=Math.max(f.start,p.start),x=Math.min(c.count,Math.min(f.start+f.count,p.start+p.count));y<x;y+=3)r=Fs(this,g,e,n,l,h,u,y,y+1,y+2),r&&(r.faceIndex=Math.floor(y/3),r.face.materialIndex=f.materialIndex,t.push(r))}else for(let m=Math.max(0,p.start),v=Math.min(c.count,p.start+p.count);m<v;m+=3)r=Fs(this,s,e,n,l,h,u,m,m+1,m+2),r&&(r.faceIndex=Math.floor(m/3),t.push(r))}};function Fs(i,e,t,n,r,a,s,o,c,l){i.getVertexPosition(o,Ps),i.getVertexPosition(c,Ls),i.getVertexPosition(l,Ds);let h=(function(u,d,p,m,v,f,g,y){let x;if(x=d.side===1?m.intersectTriangle(g,f,v,!0,y):m.intersectTriangle(v,f,g,d.side===0,y),x===null)return null;Ns.copy(y),Ns.applyMatrix4(u.matrixWorld);let S=p.ray.origin.distanceTo(Ns);return S<p.near||S>p.far?null:{distance:S,point:Ns.clone(),object:u}})(i,e,t,n,Ps,Ls,Ds,iu);if(h){let u=new E;Ei.getBarycoord(iu,Ps,Ls,Ds,u),r&&(h.uv=Ei.getInterpolatedAttribute(r,o,c,l,u,new pe)),a&&(h.uv1=Ei.getInterpolatedAttribute(a,o,c,l,u,new pe)),s&&(h.normal=Ei.getInterpolatedAttribute(s,o,c,l,u,new E),h.normal.dot(n.direction)>0&&h.normal.multiplyScalar(-1));let d={a:o,b:c,c:l,normal:new E,materialIndex:0};Ei.getNormal(Ps,Ls,Ds,d.normal),h.face=d,h.barycoord=u}return h}var jt=class i extends gt{constructor(e=1,t=1,n=1,r=1,a=1,s=1){super(),this.type="BoxGeometry",this.parameters={width:e,height:t,depth:n,widthSegments:r,heightSegments:a,depthSegments:s};let o=this;r=Math.floor(r),a=Math.floor(a),s=Math.floor(s);let c=[],l=[],h=[],u=[],d=0,p=0;function m(v,f,g,y,x,S,R,C,U,k,D){let J=S/U,K=R/k,V=S/2,ae=R/2,X=C/2,Q=U+1,$=k+1,me=0,ie=0,Te=new E;for(let ze=0;ze<$;ze++){let Ne=ze*K-ae;for(let Oe=0;Oe<Q;Oe++){let le=Oe*J-V;Te[v]=le*y,Te[f]=Ne*x,Te[g]=X,l.push(Te.x,Te.y,Te.z),Te[v]=0,Te[f]=0,Te[g]=C>0?1:-1,h.push(Te.x,Te.y,Te.z),u.push(Oe/U),u.push(1-ze/k),me+=1}}for(let ze=0;ze<k;ze++)for(let Ne=0;Ne<U;Ne++){let Oe=d+Ne+Q*ze,le=d+Ne+Q*(ze+1),se=d+(Ne+1)+Q*(ze+1),ne=d+(Ne+1)+Q*ze;c.push(Oe,le,ne),c.push(le,se,ne),ie+=6}o.addGroup(p,ie,D),p+=ie,d+=me}m("z","y","x",-1,-1,n,t,e,s,a,0),m("z","y","x",1,-1,n,t,-e,s,a,1),m("x","z","y",1,1,e,n,t,r,s,2),m("x","z","y",1,-1,e,n,-t,r,s,3),m("x","y","z",1,-1,e,t,n,r,a,4),m("x","y","z",-1,-1,e,t,-n,r,a,5),this.setIndex(c),this.setAttribute("position",new Ke(l,3)),this.setAttribute("normal",new Ke(h,3)),this.setAttribute("uv",new Ke(u,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.width,e.height,e.depth,e.widthSegments,e.heightSegments,e.depthSegments)}};function Pr(i){let e={};for(let t in i){e[t]={};for(let n in i[t]){let r=i[t][n];r&&(r.isColor||r.isMatrix3||r.isMatrix4||r.isVector2||r.isVector3||r.isVector4||r.isTexture||r.isQuaternion)?r.isRenderTargetTexture?(console.warn("UniformsUtils: Textures of render targets cannot be cloned via cloneUniforms() or mergeUniforms()."),e[t][n]=null):e[t][n]=r.clone():Array.isArray(r)?e[t][n]=r.slice():e[t][n]=r}}return e}function ln(i){let e={};for(let t=0;t<i.length;t++){let n=Pr(i[t]);for(let r in n)e[r]=n[r]}return e}function th(i){let e=i.getRenderTarget();return e===null?i.outputColorSpace:e.isXRRenderTarget===!0?e.texture.colorSpace:ht.workingColorSpace}var pd={clone:Pr,merge:ln},Dt=class extends Ci{constructor(e){super(),this.isShaderMaterial=!0,this.type="ShaderMaterial",this.defines={},this.uniforms={},this.uniformsGroups=[],this.vertexShader=`void main() {
	gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
}`,this.fragmentShader=`void main() {
	gl_FragColor = vec4( 1.0, 0.0, 0.0, 1.0 );
}`,this.linewidth=1,this.wireframe=!1,this.wireframeLinewidth=1,this.fog=!1,this.lights=!1,this.clipping=!1,this.forceSinglePass=!0,this.extensions={clipCullDistance:!1,multiDraw:!1},this.defaultAttributeValues={color:[1,1,1],uv:[0,0],uv1:[0,0]},this.index0AttributeName=void 0,this.uniformsNeedUpdate=!1,this.glslVersion=null,e!==void 0&&this.setValues(e)}copy(e){return super.copy(e),this.fragmentShader=e.fragmentShader,this.vertexShader=e.vertexShader,this.uniforms=Pr(e.uniforms),this.uniformsGroups=(function(t){let n=[];for(let r=0;r<t.length;r++)n.push(t[r].clone());return n})(e.uniformsGroups),this.defines=Object.assign({},e.defines),this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.fog=e.fog,this.lights=e.lights,this.clipping=e.clipping,this.extensions=Object.assign({},e.extensions),this.glslVersion=e.glslVersion,this}toJSON(e){let t=super.toJSON(e);t.glslVersion=this.glslVersion,t.uniforms={};for(let r in this.uniforms){let a=this.uniforms[r].value;a&&a.isTexture?t.uniforms[r]={type:"t",value:a.toJSON(e).uuid}:a&&a.isColor?t.uniforms[r]={type:"c",value:a.getHex()}:a&&a.isVector2?t.uniforms[r]={type:"v2",value:a.toArray()}:a&&a.isVector3?t.uniforms[r]={type:"v3",value:a.toArray()}:a&&a.isVector4?t.uniforms[r]={type:"v4",value:a.toArray()}:a&&a.isMatrix3?t.uniforms[r]={type:"m3",value:a.toArray()}:a&&a.isMatrix4?t.uniforms[r]={type:"m4",value:a.toArray()}:t.uniforms[r]={value:a}}Object.keys(this.defines).length>0&&(t.defines=this.defines),t.vertexShader=this.vertexShader,t.fragmentShader=this.fragmentShader,t.lights=this.lights,t.clipping=this.clipping;let n={};for(let r in this.extensions)this.extensions[r]===!0&&(n[r]=!0);return Object.keys(n).length>0&&(t.extensions=n),t}},ra=class extends Qt{constructor(){super(),this.isCamera=!0,this.type="Camera",this.matrixWorldInverse=new We,this.projectionMatrix=new We,this.projectionMatrixInverse=new We,this.coordinateSystem=Ai,this._reversedDepth=!1}get reversedDepth(){return this._reversedDepth}copy(e,t){return super.copy(e,t),this.matrixWorldInverse.copy(e.matrixWorldInverse),this.projectionMatrix.copy(e.projectionMatrix),this.projectionMatrixInverse.copy(e.projectionMatrixInverse),this.coordinateSystem=e.coordinateSystem,this}getWorldDirection(e){return super.getWorldDirection(e).negate()}updateMatrixWorld(e){super.updateMatrixWorld(e),this.matrixWorldInverse.copy(this.matrixWorld).invert()}updateWorldMatrix(e,t){super.updateWorldMatrix(e,t),this.matrixWorldInverse.copy(this.matrixWorld).invert()}clone(){return new this.constructor().copy(this)}},Zi=new E,ru=new pe,au=new pe,sn=class extends ra{constructor(e=50,t=1,n=.1,r=2e3){super(),this.isPerspectiveCamera=!0,this.type="PerspectiveCamera",this.fov=e,this.zoom=1,this.near=n,this.far=r,this.focus=10,this.aspect=t,this.view=null,this.filmGauge=35,this.filmOffset=0,this.updateProjectionMatrix()}copy(e,t){return super.copy(e,t),this.fov=e.fov,this.zoom=e.zoom,this.near=e.near,this.far=e.far,this.focus=e.focus,this.aspect=e.aspect,this.view=e.view===null?null:Object.assign({},e.view),this.filmGauge=e.filmGauge,this.filmOffset=e.filmOffset,this}setFocalLength(e){let t=.5*this.getFilmHeight()/e;this.fov=2*ta*Math.atan(t),this.updateProjectionMatrix()}getFocalLength(){let e=Math.tan(.5*$r*this.fov);return .5*this.getFilmHeight()/e}getEffectiveFOV(){return 2*ta*Math.atan(Math.tan(.5*$r*this.fov)/this.zoom)}getFilmWidth(){return this.filmGauge*Math.min(this.aspect,1)}getFilmHeight(){return this.filmGauge/Math.max(this.aspect,1)}getViewBounds(e,t,n){Zi.set(-1,-1,.5).applyMatrix4(this.projectionMatrixInverse),t.set(Zi.x,Zi.y).multiplyScalar(-e/Zi.z),Zi.set(1,1,.5).applyMatrix4(this.projectionMatrixInverse),n.set(Zi.x,Zi.y).multiplyScalar(-e/Zi.z)}getViewSize(e,t){return this.getViewBounds(e,ru,au),t.subVectors(au,ru)}setViewOffset(e,t,n,r,a,s){this.aspect=e/t,this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=e,this.view.fullHeight=t,this.view.offsetX=n,this.view.offsetY=r,this.view.width=a,this.view.height=s,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){let e=this.near,t=e*Math.tan(.5*$r*this.fov)/this.zoom,n=2*t,r=this.aspect*n,a=-.5*r,s=this.view;if(this.view!==null&&this.view.enabled){let c=s.fullWidth,l=s.fullHeight;a+=s.offsetX*r/c,t-=s.offsetY*n/l,r*=s.width/c,n*=s.height/l}let o=this.filmOffset;o!==0&&(a+=e*o/this.getFilmWidth()),this.projectionMatrix.makePerspective(a,a+r,t,t-n,e,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(e){let t=super.toJSON(e);return t.object.fov=this.fov,t.object.zoom=this.zoom,t.object.near=this.near,t.object.far=this.far,t.object.focus=this.focus,t.object.aspect=this.aspect,this.view!==null&&(t.object.view=Object.assign({},this.view)),t.object.filmGauge=this.filmGauge,t.object.filmOffset=this.filmOffset,t}},Zr=-90,eo=class extends Qt{constructor(e,t,n){super(),this.type="CubeCamera",this.renderTarget=n,this.coordinateSystem=null,this.activeMipmapLevel=0;let r=new sn(Zr,1,e,t);r.layers=this.layers,this.add(r);let a=new sn(Zr,1,e,t);a.layers=this.layers,this.add(a);let s=new sn(Zr,1,e,t);s.layers=this.layers,this.add(s);let o=new sn(Zr,1,e,t);o.layers=this.layers,this.add(o);let c=new sn(Zr,1,e,t);c.layers=this.layers,this.add(c);let l=new sn(Zr,1,e,t);l.layers=this.layers,this.add(l)}updateCoordinateSystem(){let e=this.coordinateSystem,t=this.children.concat(),[n,r,a,s,o,c]=t;for(let l of t)this.remove(l);if(e===Ai)n.up.set(0,1,0),n.lookAt(1,0,0),r.up.set(0,1,0),r.lookAt(-1,0,0),a.up.set(0,0,-1),a.lookAt(0,1,0),s.up.set(0,0,1),s.lookAt(0,-1,0),o.up.set(0,1,0),o.lookAt(0,0,1),c.up.set(0,1,0),c.lookAt(0,0,-1);else{if(e!==Ba)throw new Error("THREE.CubeCamera.updateCoordinateSystem(): Invalid coordinate system: "+e);n.up.set(0,-1,0),n.lookAt(-1,0,0),r.up.set(0,-1,0),r.lookAt(1,0,0),a.up.set(0,0,1),a.lookAt(0,1,0),s.up.set(0,0,-1),s.lookAt(0,-1,0),o.up.set(0,-1,0),o.lookAt(0,0,1),c.up.set(0,-1,0),c.lookAt(0,0,-1)}for(let l of t)this.add(l),l.updateMatrixWorld()}update(e,t){this.parent===null&&this.updateMatrixWorld();let{renderTarget:n,activeMipmapLevel:r}=this;this.coordinateSystem!==e.coordinateSystem&&(this.coordinateSystem=e.coordinateSystem,this.updateCoordinateSystem());let[a,s,o,c,l,h]=this.children,u=e.getRenderTarget(),d=e.getActiveCubeFace(),p=e.getActiveMipmapLevel(),m=e.xr.enabled;e.xr.enabled=!1;let v=n.texture.generateMipmaps;n.texture.generateMipmaps=!1,e.setRenderTarget(n,0,r),e.render(t,a),e.setRenderTarget(n,1,r),e.render(t,s),e.setRenderTarget(n,2,r),e.render(t,o),e.setRenderTarget(n,3,r),e.render(t,c),e.setRenderTarget(n,4,r),e.render(t,l),n.texture.generateMipmaps=v,e.setRenderTarget(n,5,r),e.render(t,h),e.setRenderTarget(u,d,p),e.xr.enabled=m,n.texture.needsPMREMUpdate=!0}},Wa=class extends fn{constructor(e=[],t=301,n,r,a,s,o,c,l,h){super(e,t,n,r,a,s,o,c,l,h),this.isCubeTexture=!0,this.flipY=!1}get images(){return this.image}set images(e){this.image=e}},to=class extends xn{constructor(e=1,t={}){super(e,e,t),this.isWebGLCubeRenderTarget=!0;let n={width:e,height:e,depth:1},r=[n,n,n,n,n,n];this.texture=new Wa(r),this._setTextureOptions(t),this.texture.isRenderTargetTexture=!0}fromEquirectangularTexture(e,t){this.texture.type=t.type,this.texture.colorSpace=t.colorSpace,this.texture.generateMipmaps=t.generateMipmaps,this.texture.minFilter=t.minFilter,this.texture.magFilter=t.magFilter;let n={uniforms:{tEquirect:{value:null}},vertexShader:`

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
			`},r=new jt(5,5,5),a=new Dt({name:"CubemapFromEquirect",uniforms:Pr(n.uniforms),vertexShader:n.vertexShader,fragmentShader:n.fragmentShader,side:1,blending:0});a.uniforms.tEquirect.value=t;let s=new ke(r,a),o=t.minFilter;return t.minFilter===Ar&&(t.minFilter=oi),new eo(1,10,this).update(e,s),t.minFilter=o,s.geometry.dispose(),s.material.dispose(),this}clear(e,t=!0,n=!0,r=!0){let a=e.getRenderTarget();for(let s=0;s<6;s++)e.setRenderTarget(this,s),e.clear(t,n,r);e.setRenderTarget(a)}},pn=class extends Qt{constructor(){super(),this.isGroup=!0,this.type="Group"}},Up={type:"move"},aa=class{constructor(){this._targetRay=null,this._grip=null,this._hand=null}getHandSpace(){return this._hand===null&&(this._hand=new pn,this._hand.matrixAutoUpdate=!1,this._hand.visible=!1,this._hand.joints={},this._hand.inputState={pinching:!1}),this._hand}getTargetRaySpace(){return this._targetRay===null&&(this._targetRay=new pn,this._targetRay.matrixAutoUpdate=!1,this._targetRay.visible=!1,this._targetRay.hasLinearVelocity=!1,this._targetRay.linearVelocity=new E,this._targetRay.hasAngularVelocity=!1,this._targetRay.angularVelocity=new E),this._targetRay}getGripSpace(){return this._grip===null&&(this._grip=new pn,this._grip.matrixAutoUpdate=!1,this._grip.visible=!1,this._grip.hasLinearVelocity=!1,this._grip.linearVelocity=new E,this._grip.hasAngularVelocity=!1,this._grip.angularVelocity=new E),this._grip}dispatchEvent(e){return this._targetRay!==null&&this._targetRay.dispatchEvent(e),this._grip!==null&&this._grip.dispatchEvent(e),this._hand!==null&&this._hand.dispatchEvent(e),this}connect(e){if(e&&e.hand){let t=this._hand;if(t)for(let n of e.hand.values())this._getHandJoint(t,n)}return this.dispatchEvent({type:"connected",data:e}),this}disconnect(e){return this.dispatchEvent({type:"disconnected",data:e}),this._targetRay!==null&&(this._targetRay.visible=!1),this._grip!==null&&(this._grip.visible=!1),this._hand!==null&&(this._hand.visible=!1),this}update(e,t,n){let r=null,a=null,s=null,o=this._targetRay,c=this._grip,l=this._hand;if(e&&t.session.visibilityState!=="visible-blurred"){if(l&&e.hand){s=!0;for(let v of e.hand.values()){let f=t.getJointPose(v,n),g=this._getHandJoint(l,v);f!==null&&(g.matrix.fromArray(f.transform.matrix),g.matrix.decompose(g.position,g.rotation,g.scale),g.matrixWorldNeedsUpdate=!0,g.jointRadius=f.radius),g.visible=f!==null}let h=l.joints["index-finger-tip"],u=l.joints["thumb-tip"],d=h.position.distanceTo(u.position),p=.02,m=.005;l.inputState.pinching&&d>p+m?(l.inputState.pinching=!1,this.dispatchEvent({type:"pinchend",handedness:e.handedness,target:this})):!l.inputState.pinching&&d<=p-m&&(l.inputState.pinching=!0,this.dispatchEvent({type:"pinchstart",handedness:e.handedness,target:this}))}else c!==null&&e.gripSpace&&(a=t.getPose(e.gripSpace,n),a!==null&&(c.matrix.fromArray(a.transform.matrix),c.matrix.decompose(c.position,c.rotation,c.scale),c.matrixWorldNeedsUpdate=!0,a.linearVelocity?(c.hasLinearVelocity=!0,c.linearVelocity.copy(a.linearVelocity)):c.hasLinearVelocity=!1,a.angularVelocity?(c.hasAngularVelocity=!0,c.angularVelocity.copy(a.angularVelocity)):c.hasAngularVelocity=!1));o!==null&&(r=t.getPose(e.targetRaySpace,n),r===null&&a!==null&&(r=a),r!==null&&(o.matrix.fromArray(r.transform.matrix),o.matrix.decompose(o.position,o.rotation,o.scale),o.matrixWorldNeedsUpdate=!0,r.linearVelocity?(o.hasLinearVelocity=!0,o.linearVelocity.copy(r.linearVelocity)):o.hasLinearVelocity=!1,r.angularVelocity?(o.hasAngularVelocity=!0,o.angularVelocity.copy(r.angularVelocity)):o.hasAngularVelocity=!1,this.dispatchEvent(Up)))}return o!==null&&(o.visible=r!==null),c!==null&&(c.visible=a!==null),l!==null&&(l.visible=s!==null),this}_getHandJoint(e,t){if(e.joints[t.jointName]===void 0){let n=new pn;n.matrixAutoUpdate=!1,n.visible=!1,e.joints[t.jointName]=n,e.add(n)}return e.joints[t.jointName]}};var Qi=class extends Qt{constructor(){super(),this.isScene=!0,this.type="Scene",this.background=null,this.environment=null,this.fog=null,this.backgroundBlurriness=0,this.backgroundIntensity=1,this.backgroundRotation=new en,this.environmentIntensity=1,this.environmentRotation=new en,this.overrideMaterial=null,typeof __THREE_DEVTOOLS__!="undefined"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}copy(e,t){return super.copy(e,t),e.background!==null&&(this.background=e.background.clone()),e.environment!==null&&(this.environment=e.environment.clone()),e.fog!==null&&(this.fog=e.fog.clone()),this.backgroundBlurriness=e.backgroundBlurriness,this.backgroundIntensity=e.backgroundIntensity,this.backgroundRotation.copy(e.backgroundRotation),this.environmentIntensity=e.environmentIntensity,this.environmentRotation.copy(e.environmentRotation),e.overrideMaterial!==null&&(this.overrideMaterial=e.overrideMaterial.clone()),this.matrixAutoUpdate=e.matrixAutoUpdate,this}toJSON(e){let t=super.toJSON(e);return this.fog!==null&&(t.object.fog=this.fog.toJSON()),this.backgroundBlurriness>0&&(t.object.backgroundBlurriness=this.backgroundBlurriness),this.backgroundIntensity!==1&&(t.object.backgroundIntensity=this.backgroundIntensity),t.object.backgroundRotation=this.backgroundRotation.toArray(),this.environmentIntensity!==1&&(t.object.environmentIntensity=this.environmentIntensity),t.object.environmentRotation=this.environmentRotation.toArray(),t}};var i0=new E;var r0=new E,a0=new E,s0=new E,o0=new pe,l0=new pe,c0=new We,h0=new E,u0=new E,d0=new E,p0=new pe,f0=new pe,m0=new pe;var g0=new E,v0=new E;var _0=new E,y0=new Tt,x0=new Tt,M0=new E,S0=new We,b0=new E,T0=new Fn,E0=new We,w0=new Mr;var no=class extends fn{constructor(e=null,t=1,n=1,r,a,s,o,c,l=1003,h=1003,u,d){super(null,s,o,c,l,h,r,a,u,d),this.isDataTexture=!0,this.image={data:e,width:t,height:n},this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}},A0=new We,R0=new We;var Xa=class extends mt{constructor(e,t,n,r=1){super(e,t,n),this.isInstancedBufferAttribute=!0,this.meshPerAttribute=r}copy(e){return super.copy(e),this.meshPerAttribute=e.meshPerAttribute,this}toJSON(){let e=super.toJSON();return e.meshPerAttribute=this.meshPerAttribute,e.isInstancedBufferAttribute=!0,e}},Jr=new We,su=new We,Os=[],ou=new Nn,Np=new We,Ia=new ke,Pa=new Fn,Gn=class extends ke{constructor(e,t,n){super(e,t),this.isInstancedMesh=!0,this.instanceMatrix=new Xa(new Float32Array(16*n),16),this.instanceColor=null,this.morphTexture=null,this.count=n,this.boundingBox=null,this.boundingSphere=null;for(let r=0;r<n;r++)this.setMatrixAt(r,Np)}computeBoundingBox(){let e=this.geometry,t=this.count;this.boundingBox===null&&(this.boundingBox=new Nn),e.boundingBox===null&&e.computeBoundingBox(),this.boundingBox.makeEmpty();for(let n=0;n<t;n++)this.getMatrixAt(n,Jr),ou.copy(e.boundingBox).applyMatrix4(Jr),this.boundingBox.union(ou)}computeBoundingSphere(){let e=this.geometry,t=this.count;this.boundingSphere===null&&(this.boundingSphere=new Fn),e.boundingSphere===null&&e.computeBoundingSphere(),this.boundingSphere.makeEmpty();for(let n=0;n<t;n++)this.getMatrixAt(n,Jr),Pa.copy(e.boundingSphere).applyMatrix4(Jr),this.boundingSphere.union(Pa)}copy(e,t){return super.copy(e,t),this.instanceMatrix.copy(e.instanceMatrix),e.morphTexture!==null&&(this.morphTexture=e.morphTexture.clone()),e.instanceColor!==null&&(this.instanceColor=e.instanceColor.clone()),this.count=e.count,e.boundingBox!==null&&(this.boundingBox=e.boundingBox.clone()),e.boundingSphere!==null&&(this.boundingSphere=e.boundingSphere.clone()),this}getColorAt(e,t){t.fromArray(this.instanceColor.array,3*e)}getMatrixAt(e,t){t.fromArray(this.instanceMatrix.array,16*e)}getMorphAt(e,t){let n=t.morphTargetInfluences,r=this.morphTexture.source.data.data,a=e*(n.length+1)+1;for(let s=0;s<n.length;s++)n[s]=r[a+s]}raycast(e,t){let n=this.matrixWorld,r=this.count;if(Ia.geometry=this.geometry,Ia.material=this.material,Ia.material!==void 0&&(this.boundingSphere===null&&this.computeBoundingSphere(),Pa.copy(this.boundingSphere),Pa.applyMatrix4(n),e.ray.intersectsSphere(Pa)!==!1))for(let a=0;a<r;a++){this.getMatrixAt(a,Jr),su.multiplyMatrices(n,Jr),Ia.matrixWorld=su,Ia.raycast(e,Os);for(let s=0,o=Os.length;s<o;s++){let c=Os[s];c.instanceId=a,c.object=this,t.push(c)}Os.length=0}}setColorAt(e,t){this.instanceColor===null&&(this.instanceColor=new Xa(new Float32Array(3*this.instanceMatrix.count).fill(1),3)),t.toArray(this.instanceColor.array,3*e)}setMatrixAt(e,t){t.toArray(this.instanceMatrix.array,16*e)}setMorphAt(e,t){let n=t.morphTargetInfluences,r=n.length+1;this.morphTexture===null&&(this.morphTexture=new no(new Float32Array(r*this.count),r,this.count,Ko,jn));let a=this.morphTexture.source.data.data,s=0;for(let l=0;l<n.length;l++)s+=n[l];let o=this.geometry.morphTargetsRelative?1:1-s,c=r*e;a[c]=o,a.set(n,c+1)}updateMorphTargets(){}dispose(){this.dispatchEvent({type:"dispose"}),this.morphTexture!==null&&(this.morphTexture.dispose(),this.morphTexture=null)}},ql=new E,Fp=new E,Op=new et,ri=class{constructor(e=new E(1,0,0),t=0){this.isPlane=!0,this.normal=e,this.constant=t}set(e,t){return this.normal.copy(e),this.constant=t,this}setComponents(e,t,n,r){return this.normal.set(e,t,n),this.constant=r,this}setFromNormalAndCoplanarPoint(e,t){return this.normal.copy(e),this.constant=-t.dot(this.normal),this}setFromCoplanarPoints(e,t,n){let r=ql.subVectors(n,t).cross(Fp.subVectors(e,t)).normalize();return this.setFromNormalAndCoplanarPoint(r,e),this}copy(e){return this.normal.copy(e.normal),this.constant=e.constant,this}normalize(){let e=1/this.normal.length();return this.normal.multiplyScalar(e),this.constant*=e,this}negate(){return this.constant*=-1,this.normal.negate(),this}distanceToPoint(e){return this.normal.dot(e)+this.constant}distanceToSphere(e){return this.distanceToPoint(e.center)-e.radius}projectPoint(e,t){return t.copy(e).addScaledVector(this.normal,-this.distanceToPoint(e))}intersectLine(e,t){let n=e.delta(ql),r=this.normal.dot(n);if(r===0)return this.distanceToPoint(e.start)===0?t.copy(e.start):null;let a=-(e.start.dot(this.normal)+this.constant)/r;return a<0||a>1?null:t.copy(e.start).addScaledVector(n,a)}intersectsLine(e){let t=this.distanceToPoint(e.start),n=this.distanceToPoint(e.end);return t<0&&n>0||n<0&&t>0}intersectsBox(e){return e.intersectsPlane(this)}intersectsSphere(e){return e.intersectsPlane(this)}coplanarPoint(e){return e.copy(this.normal).multiplyScalar(-this.constant)}applyMatrix4(e,t){let n=t||Op.getNormalMatrix(e),r=this.coplanarPoint(ql).applyMatrix4(e),a=this.normal.applyMatrix3(n).normalize();return this.constant=-r.dot(a),this}translate(e){return this.constant-=e.dot(this.normal),this}equals(e){return e.normal.equals(this.normal)&&e.constant===this.constant}clone(){return new this.constructor().copy(this)}},_r=new Fn,Bp=new pe(.5,.5),Bs=new E,er=class{constructor(e=new ri,t=new ri,n=new ri,r=new ri,a=new ri,s=new ri){this.planes=[e,t,n,r,a,s]}set(e,t,n,r,a,s){let o=this.planes;return o[0].copy(e),o[1].copy(t),o[2].copy(n),o[3].copy(r),o[4].copy(a),o[5].copy(s),this}copy(e){let t=this.planes;for(let n=0;n<6;n++)t[n].copy(e.planes[n]);return this}setFromProjectionMatrix(e,t=2e3,n=!1){let r=this.planes,a=e.elements,s=a[0],o=a[1],c=a[2],l=a[3],h=a[4],u=a[5],d=a[6],p=a[7],m=a[8],v=a[9],f=a[10],g=a[11],y=a[12],x=a[13],S=a[14],R=a[15];if(r[0].setComponents(l-s,p-h,g-m,R-y).normalize(),r[1].setComponents(l+s,p+h,g+m,R+y).normalize(),r[2].setComponents(l+o,p+u,g+v,R+x).normalize(),r[3].setComponents(l-o,p-u,g-v,R-x).normalize(),n)r[4].setComponents(c,d,f,S).normalize(),r[5].setComponents(l-c,p-d,g-f,R-S).normalize();else if(r[4].setComponents(l-c,p-d,g-f,R-S).normalize(),t===Ai)r[5].setComponents(l+c,p+d,g+f,R+S).normalize();else{if(t!==Ba)throw new Error("THREE.Frustum.setFromProjectionMatrix(): Invalid coordinate system: "+t);r[5].setComponents(c,d,f,S).normalize()}return this}intersectsObject(e){if(e.boundingSphere!==void 0)e.boundingSphere===null&&e.computeBoundingSphere(),_r.copy(e.boundingSphere).applyMatrix4(e.matrixWorld);else{let t=e.geometry;t.boundingSphere===null&&t.computeBoundingSphere(),_r.copy(t.boundingSphere).applyMatrix4(e.matrixWorld)}return this.intersectsSphere(_r)}intersectsSprite(e){_r.center.set(0,0,0);let t=Bp.distanceTo(e.center);return _r.radius=.7071067811865476+t,_r.applyMatrix4(e.matrixWorld),this.intersectsSphere(_r)}intersectsSphere(e){let t=this.planes,n=e.center,r=-e.radius;for(let a=0;a<6;a++)if(t[a].distanceToPoint(n)<r)return!1;return!0}intersectsBox(e){let t=this.planes;for(let n=0;n<6;n++){let r=t[n];if(Bs.x=r.normal.x>0?e.max.x:e.min.x,Bs.y=r.normal.y>0?e.max.y:e.min.y,Bs.z=r.normal.z>0?e.max.z:e.min.z,r.distanceToPoint(Bs)<0)return!1}return!0}containsPoint(e){let t=this.planes;for(let n=0;n<6;n++)if(t[n].distanceToPoint(e)<0)return!1;return!0}clone(){return new this.constructor().copy(this)}},ni=new We,ii=new er,io=class i{constructor(){this.coordinateSystem=Ai}intersectsObject(e,t){if(!t.isArrayCamera||t.cameras.length===0)return!1;for(let n=0;n<t.cameras.length;n++){let r=t.cameras[n];if(ni.multiplyMatrices(r.projectionMatrix,r.matrixWorldInverse),ii.setFromProjectionMatrix(ni,r.coordinateSystem,r.reversedDepth),ii.intersectsObject(e))return!0}return!1}intersectsSprite(e,t){if(!t||!t.cameras||t.cameras.length===0)return!1;for(let n=0;n<t.cameras.length;n++){let r=t.cameras[n];if(ni.multiplyMatrices(r.projectionMatrix,r.matrixWorldInverse),ii.setFromProjectionMatrix(ni,r.coordinateSystem,r.reversedDepth),ii.intersectsSprite(e))return!0}return!1}intersectsSphere(e,t){if(!t||!t.cameras||t.cameras.length===0)return!1;for(let n=0;n<t.cameras.length;n++){let r=t.cameras[n];if(ni.multiplyMatrices(r.projectionMatrix,r.matrixWorldInverse),ii.setFromProjectionMatrix(ni,r.coordinateSystem,r.reversedDepth),ii.intersectsSphere(e))return!0}return!1}intersectsBox(e,t){if(!t||!t.cameras||t.cameras.length===0)return!1;for(let n=0;n<t.cameras.length;n++){let r=t.cameras[n];if(ni.multiplyMatrices(r.projectionMatrix,r.matrixWorldInverse),ii.setFromProjectionMatrix(ni,r.coordinateSystem,r.reversedDepth),ii.intersectsBox(e))return!0}return!1}containsPoint(e,t){if(!t||!t.cameras||t.cameras.length===0)return!1;for(let n=0;n<t.cameras.length;n++){let r=t.cameras[n];if(ni.multiplyMatrices(r.projectionMatrix,r.matrixWorldInverse),ii.setFromProjectionMatrix(ni,r.coordinateSystem,r.reversedDepth),ii.containsPoint(e))return!0}return!1}clone(){return new i}};var ac=class{constructor(){this.index=0,this.pool=[],this.list=[]}push(e,t,n,r){let a=this.pool,s=this.list;this.index>=a.length&&a.push({start:-1,count:-1,z:-1,index:-1});let o=a[this.index];s.push(o),this.index++,o.start=e,o.count=t,o.z=n,o.index=r}reset(){this.list.length=0,this.index=0}},C0=new We,I0=new Xe(1,1,1),P0=new er,L0=new io,D0=new Nn,U0=new Fn,N0=new E,F0=new E,O0=new E,B0=new ac,k0=new ke;var z0=new E,H0=new E,G0=new We,V0=new Mr,W0=new Fn,X0=new E,j0=new E;var q0=new E,Y0=new E;var ro=class extends Ci{constructor(e){super(),this.isPointsMaterial=!0,this.type="PointsMaterial",this.color=new Xe(16777215),this.map=null,this.alphaMap=null,this.size=1,this.sizeAttenuation=!0,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.alphaMap=e.alphaMap,this.size=e.size,this.sizeAttenuation=e.sizeAttenuation,this.fog=e.fog,this}},lu=new We,sc=new Mr,ks=new Fn,zs=new E,tr=class extends Qt{constructor(e=new gt,t=new ro){super(),this.isPoints=!0,this.type="Points",this.geometry=e,this.material=t,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.updateMorphTargets()}copy(e,t){return super.copy(e,t),this.material=Array.isArray(e.material)?e.material.slice():e.material,this.geometry=e.geometry,this}raycast(e,t){let n=this.geometry,r=this.matrixWorld,a=e.params.Points.threshold,s=n.drawRange;if(n.boundingSphere===null&&n.computeBoundingSphere(),ks.copy(n.boundingSphere),ks.applyMatrix4(r),ks.radius+=a,e.ray.intersectsSphere(ks)===!1)return;lu.copy(r).invert(),sc.copy(e.ray).applyMatrix4(lu);let o=a/((this.scale.x+this.scale.y+this.scale.z)/3),c=o*o,l=n.index,h=n.attributes.position;if(l!==null)for(let u=Math.max(0,s.start),d=Math.min(l.count,s.start+s.count);u<d;u++){let p=l.getX(u);zs.fromBufferAttribute(h,p),cu(zs,p,c,r,e,t,this)}else for(let u=Math.max(0,s.start),d=Math.min(h.count,s.start+s.count);u<d;u++)zs.fromBufferAttribute(h,u),cu(zs,u,c,r,e,t,this)}updateMorphTargets(){let e=this.geometry.morphAttributes,t=Object.keys(e);if(t.length>0){let n=e[t[0]];if(n!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let r=0,a=n.length;r<a;r++){let s=n[r].name||String(r);this.morphTargetInfluences.push(0),this.morphTargetDictionary[s]=r}}}}};function cu(i,e,t,n,r,a,s){let o=sc.distanceSqToPoint(i);if(o<t){let c=new E;sc.closestPointToPoint(i,c),c.applyMatrix4(n);let l=r.ray.origin.distanceTo(c);if(l<r.near||l>r.far)return;a.push({distance:l,distanceToRay:Math.sqrt(o),point:c,index:e,face:null,faceIndex:null,barycoord:null,object:s})}}var Ii=class extends fn{constructor(e,t,n,r,a,s,o,c,l){super(e,t,n,r,a,s,o,c,l),this.isCanvasTexture=!0,this.needsUpdate=!0}},ja=class extends fn{constructor(e,t,n=1014,r,a,s,o=1003,c=1003,l,h=1026,u=1){if(h!==hs&&h!==1027)throw new Error("DepthTexture format must be either THREE.DepthFormat or THREE.DepthStencilFormat");super({width:e,height:t,depth:u},r,a,s,o,c,h,n,l),this.isDepthTexture=!0,this.flipY=!1,this.generateMipmaps=!1,this.compareFunction=null}copy(e){return super.copy(e),this.source=new ia(Object.assign({},e.image)),this.compareFunction=e.compareFunction,this}toJSON(e){let t=super.toJSON(e);return this.compareFunction!==null&&(t.compareFunction=this.compareFunction),t}},qa=class extends fn{constructor(e=null){super(),this.sourceTexture=e,this.isExternalTexture=!0}copy(e){return super.copy(e),this.sourceTexture=e.sourceTexture,this}},ao=class i extends gt{constructor(e=1,t=1,n=4,r=8,a=1){super(),this.type="CapsuleGeometry",this.parameters={radius:e,height:t,capSegments:n,radialSegments:r,heightSegments:a},t=Math.max(0,t),n=Math.max(1,Math.floor(n)),r=Math.max(3,Math.floor(r)),a=Math.max(1,Math.floor(a));let s=[],o=[],c=[],l=[],h=t/2,u=Math.PI/2*e,d=t,p=2*u+d,m=2*n+a,v=r+1,f=new E,g=new E;for(let y=0;y<=m;y++){let x=0,S=0,R=0,C=0;if(y<=n){let D=y/n,J=D*Math.PI/2;S=-h-e*Math.cos(J),R=e*Math.sin(J),C=-e*Math.cos(J),x=D*u}else if(y<=n+a){let D=(y-n)/a;S=D*t-h,R=e,C=0,x=u+D*d}else{let D=(y-n-a)/n,J=D*Math.PI/2;S=h+e*Math.sin(J),R=e*Math.cos(J),C=e*Math.sin(J),x=u+d+D*u}let U=Math.max(0,Math.min(1,x/p)),k=0;y===0?k=.5/r:y===m&&(k=-.5/r);for(let D=0;D<=r;D++){let J=D/r,K=J*Math.PI*2,V=Math.sin(K),ae=Math.cos(K);g.x=-R*ae,g.y=S,g.z=R*V,o.push(g.x,g.y,g.z),f.set(-R*ae,C,R*V),f.normalize(),c.push(f.x,f.y,f.z),l.push(J+k,U)}if(y>0){let D=(y-1)*v;for(let J=0;J<r;J++){let K=D+J,V=D+J+1,ae=y*v+J,X=y*v+J+1;s.push(K,V,ae),s.push(V,X,ae)}}}this.setIndex(s),this.setAttribute("position",new Ke(o,3)),this.setAttribute("normal",new Ke(c,3)),this.setAttribute("uv",new Ke(l,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radius,e.height,e.capSegments,e.radialSegments,e.heightSegments)}},Pi=class i extends gt{constructor(e=1,t=32,n=0,r=2*Math.PI){super(),this.type="CircleGeometry",this.parameters={radius:e,segments:t,thetaStart:n,thetaLength:r},t=Math.max(3,t);let a=[],s=[],o=[],c=[],l=new E,h=new pe;s.push(0,0,0),o.push(0,0,1),c.push(.5,.5);for(let u=0,d=3;u<=t;u++,d+=3){let p=n+u/t*r;l.x=e*Math.cos(p),l.y=e*Math.sin(p),s.push(l.x,l.y,l.z),o.push(0,0,1),h.x=(s[d]/e+1)/2,h.y=(s[d+1]/e+1)/2,c.push(h.x,h.y)}for(let u=1;u<=t;u++)a.push(u,u+1,0);this.setIndex(a),this.setAttribute("position",new Ke(s,3)),this.setAttribute("normal",new Ke(o,3)),this.setAttribute("uv",new Ke(c,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radius,e.segments,e.thetaStart,e.thetaLength)}},Mt=class i extends gt{constructor(e=1,t=1,n=1,r=32,a=1,s=!1,o=0,c=2*Math.PI){super(),this.type="CylinderGeometry",this.parameters={radiusTop:e,radiusBottom:t,height:n,radialSegments:r,heightSegments:a,openEnded:s,thetaStart:o,thetaLength:c};let l=this;r=Math.floor(r),a=Math.floor(a);let h=[],u=[],d=[],p=[],m=0,v=[],f=n/2,g=0;function y(x){let S=m,R=new pe,C=new E,U=0,k=x===!0?e:t,D=x===!0?1:-1;for(let K=1;K<=r;K++)u.push(0,f*D,0),d.push(0,D,0),p.push(.5,.5),m++;let J=m;for(let K=0;K<=r;K++){let V=K/r*c+o,ae=Math.cos(V),X=Math.sin(V);C.x=k*X,C.y=f*D,C.z=k*ae,u.push(C.x,C.y,C.z),d.push(0,D,0),R.x=.5*ae+.5,R.y=.5*X*D+.5,p.push(R.x,R.y),m++}for(let K=0;K<r;K++){let V=S+K,ae=J+K;x===!0?h.push(ae,ae+1,V):h.push(ae+1,ae,V),U+=3}l.addGroup(g,U,x===!0?1:2),g+=U}(function(){let x=new E,S=new E,R=0,C=(t-e)/n;for(let U=0;U<=a;U++){let k=[],D=U/a,J=D*(t-e)+e;for(let K=0;K<=r;K++){let V=K/r,ae=V*c+o,X=Math.sin(ae),Q=Math.cos(ae);S.x=J*X,S.y=-D*n+f,S.z=J*Q,u.push(S.x,S.y,S.z),x.set(X,C,Q).normalize(),d.push(x.x,x.y,x.z),p.push(V,1-D),k.push(m++)}v.push(k)}for(let U=0;U<r;U++)for(let k=0;k<a;k++){let D=v[k][U],J=v[k+1][U],K=v[k+1][U+1],V=v[k][U+1];(e>0||k!==0)&&(h.push(D,J,V),R+=3),(t>0||k!==a-1)&&(h.push(J,K,V),R+=3)}l.addGroup(g,R,0),g+=R})(),s===!1&&(e>0&&y(!0),t>0&&y(!1)),this.setIndex(h),this.setAttribute("position",new Ke(u,3)),this.setAttribute("normal",new Ke(d,3)),this.setAttribute("uv",new Ke(p,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radiusTop,e.radiusBottom,e.height,e.radialSegments,e.heightSegments,e.openEnded,e.thetaStart,e.thetaLength)}},so=class i extends Mt{constructor(e=1,t=1,n=32,r=1,a=!1,s=0,o=2*Math.PI){super(0,e,t,n,r,a,s,o),this.type="ConeGeometry",this.parameters={radius:e,height:t,radialSegments:n,heightSegments:r,openEnded:a,thetaStart:s,thetaLength:o}}static fromJSON(e){return new i(e.radius,e.height,e.radialSegments,e.heightSegments,e.openEnded,e.thetaStart,e.thetaLength)}},nr=class i extends gt{constructor(e=[],t=[],n=1,r=0){super(),this.type="PolyhedronGeometry",this.parameters={vertices:e,indices:t,radius:n,detail:r};let a=[],s=[];function o(p,m,v,f){let g=f+1,y=[];for(let x=0;x<=g;x++){y[x]=[];let S=p.clone().lerp(v,x/g),R=m.clone().lerp(v,x/g),C=g-x;for(let U=0;U<=C;U++)y[x][U]=U===0&&x===g?S:S.clone().lerp(R,U/C)}for(let x=0;x<g;x++)for(let S=0;S<2*(g-x)-1;S++){let R=Math.floor(S/2);S%2==0?(c(y[x][R+1]),c(y[x+1][R]),c(y[x][R])):(c(y[x][R+1]),c(y[x+1][R+1]),c(y[x+1][R]))}}function c(p){a.push(p.x,p.y,p.z)}function l(p,m){let v=3*p;m.x=e[v+0],m.y=e[v+1],m.z=e[v+2]}function h(p,m,v,f){f<0&&p.x===1&&(s[m]=p.x-1),v.x===0&&v.z===0&&(s[m]=f/2/Math.PI+.5)}function u(p){return Math.atan2(p.z,-p.x)}function d(p){return Math.atan2(-p.y,Math.sqrt(p.x*p.x+p.z*p.z))}(function(p){let m=new E,v=new E,f=new E;for(let g=0;g<t.length;g+=3)l(t[g+0],m),l(t[g+1],v),l(t[g+2],f),o(m,v,f,p)})(r),(function(p){let m=new E;for(let v=0;v<a.length;v+=3)m.x=a[v+0],m.y=a[v+1],m.z=a[v+2],m.normalize().multiplyScalar(p),a[v+0]=m.x,a[v+1]=m.y,a[v+2]=m.z})(n),(function(){let p=new E;for(let m=0;m<a.length;m+=3){p.x=a[m+0],p.y=a[m+1],p.z=a[m+2];let v=u(p)/2/Math.PI+.5,f=d(p)/Math.PI+.5;s.push(v,1-f)}(function(){let m=new E,v=new E,f=new E,g=new E,y=new pe,x=new pe,S=new pe;for(let R=0,C=0;R<a.length;R+=9,C+=6){m.set(a[R+0],a[R+1],a[R+2]),v.set(a[R+3],a[R+4],a[R+5]),f.set(a[R+6],a[R+7],a[R+8]),y.set(s[C+0],s[C+1]),x.set(s[C+2],s[C+3]),S.set(s[C+4],s[C+5]),g.copy(m).add(v).add(f).divideScalar(3);let U=u(g);h(y,C+0,m,U),h(x,C+2,v,U),h(S,C+4,f,U)}})(),(function(){for(let m=0;m<s.length;m+=6){let v=s[m+0],f=s[m+2],g=s[m+4],y=Math.max(v,f,g),x=Math.min(v,f,g);y>.9&&x<.1&&(v<.2&&(s[m+0]+=1),f<.2&&(s[m+2]+=1),g<.2&&(s[m+4]+=1))}})()})(),this.setAttribute("position",new Ke(a,3)),this.setAttribute("normal",new Ke(a.slice(),3)),this.setAttribute("uv",new Ke(s,2)),r===0?this.computeVertexNormals():this.normalizeNormals()}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.vertices,e.indices,e.radius,e.details)}},oo=class i extends nr{constructor(e=1,t=0){let n=(1+Math.sqrt(5))/2,r=1/n;super([-1,-1,-1,-1,-1,1,-1,1,-1,-1,1,1,1,-1,-1,1,-1,1,1,1,-1,1,1,1,0,-r,-n,0,-r,n,0,r,-n,0,r,n,-r,-n,0,-r,n,0,r,-n,0,r,n,0,-n,0,-r,n,0,-r,-n,0,r,n,0,r],[3,11,7,3,7,15,3,15,13,7,19,17,7,17,6,7,6,15,17,4,8,17,8,10,17,10,6,8,0,16,8,16,2,8,2,10,0,12,1,0,1,18,0,18,16,6,10,2,6,2,13,6,13,15,2,16,18,2,18,3,2,3,13,18,1,9,18,9,11,18,11,3,4,14,12,4,12,0,4,0,8,11,9,5,11,5,19,11,19,7,19,5,14,19,14,4,19,4,17,1,12,14,1,14,5,1,5,9],e,t),this.type="DodecahedronGeometry",this.parameters={radius:e,detail:t}}static fromJSON(e){return new i(e.radius,e.detail)}},Hs=new E,Gs=new E,Yl=new E,Vs=new Ei,lo=class extends gt{constructor(e=null,t=1){if(super(),this.type="EdgesGeometry",this.parameters={geometry:e,thresholdAngle:t},e!==null){let r=Math.pow(10,4),a=Math.cos($r*t),s=e.getIndex(),o=e.getAttribute("position"),c=s?s.count:o.count,l=[0,0,0],h=["a","b","c"],u=new Array(3),d={},p=[];for(let m=0;m<c;m+=3){s?(l[0]=s.getX(m),l[1]=s.getX(m+1),l[2]=s.getX(m+2)):(l[0]=m,l[1]=m+1,l[2]=m+2);let{a:v,b:f,c:g}=Vs;if(v.fromBufferAttribute(o,l[0]),f.fromBufferAttribute(o,l[1]),g.fromBufferAttribute(o,l[2]),Vs.getNormal(Yl),u[0]=`${Math.round(v.x*r)},${Math.round(v.y*r)},${Math.round(v.z*r)}`,u[1]=`${Math.round(f.x*r)},${Math.round(f.y*r)},${Math.round(f.z*r)}`,u[2]=`${Math.round(g.x*r)},${Math.round(g.y*r)},${Math.round(g.z*r)}`,u[0]!==u[1]&&u[1]!==u[2]&&u[2]!==u[0])for(let y=0;y<3;y++){let x=(y+1)%3,S=u[y],R=u[x],C=Vs[h[y]],U=Vs[h[x]],k=`${S}_${R}`,D=`${R}_${S}`;D in d&&d[D]?(Yl.dot(d[D].normal)<=a&&(p.push(C.x,C.y,C.z),p.push(U.x,U.y,U.z)),d[D]=null):k in d||(d[k]={index0:l[y],index1:l[x],normal:Yl.clone()})}}for(let m in d)if(d[m]){let{index0:v,index1:f}=d[m];Hs.fromBufferAttribute(o,v),Gs.fromBufferAttribute(o,f),p.push(Hs.x,Hs.y,Hs.z),p.push(Gs.x,Gs.y,Gs.z)}this.setAttribute("position",new Ke(p,3))}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}},Cn=class{constructor(){this.type="Curve",this.arcLengthDivisions=200,this.needsUpdate=!1,this.cacheArcLengths=null}getPoint(){console.warn("THREE.Curve: .getPoint() not implemented.")}getPointAt(e,t){let n=this.getUtoTmapping(e);return this.getPoint(n,t)}getPoints(e=5){let t=[];for(let n=0;n<=e;n++)t.push(this.getPoint(n/e));return t}getSpacedPoints(e=5){let t=[];for(let n=0;n<=e;n++)t.push(this.getPointAt(n/e));return t}getLength(){let e=this.getLengths();return e[e.length-1]}getLengths(e=this.arcLengthDivisions){if(this.cacheArcLengths&&this.cacheArcLengths.length===e+1&&!this.needsUpdate)return this.cacheArcLengths;this.needsUpdate=!1;let t=[],n,r=this.getPoint(0),a=0;t.push(0);for(let s=1;s<=e;s++)n=this.getPoint(s/e),a+=n.distanceTo(r),t.push(a),r=n;return this.cacheArcLengths=t,t}updateArcLengths(){this.needsUpdate=!0,this.getLengths()}getUtoTmapping(e,t=null){let n=this.getLengths(),r=0,a=n.length,s;s=t||e*n[a-1];let o,c=0,l=a-1;for(;c<=l;)if(r=Math.floor(c+(l-c)/2),o=n[r]-s,o<0)c=r+1;else{if(!(o>0)){l=r;break}l=r-1}if(r=l,n[r]===s)return r/(a-1);let h=n[r];return(r+(s-h)/(n[r+1]-h))/(a-1)}getTangent(e,t){let r=e-1e-4,a=e+1e-4;r<0&&(r=0),a>1&&(a=1);let s=this.getPoint(r),o=this.getPoint(a),c=t||(s.isVector2?new pe:new E);return c.copy(o).sub(s).normalize(),c}getTangentAt(e,t){let n=this.getUtoTmapping(e);return this.getTangent(n,t)}computeFrenetFrames(e,t=!1){let n=new E,r=[],a=[],s=[],o=new E,c=new We;for(let p=0;p<=e;p++){let m=p/e;r[p]=this.getTangentAt(m,new E)}a[0]=new E,s[0]=new E;let l=Number.MAX_VALUE,h=Math.abs(r[0].x),u=Math.abs(r[0].y),d=Math.abs(r[0].z);h<=l&&(l=h,n.set(1,0,0)),u<=l&&(l=u,n.set(0,1,0)),d<=l&&n.set(0,0,1),o.crossVectors(r[0],n).normalize(),a[0].crossVectors(r[0],o),s[0].crossVectors(r[0],a[0]);for(let p=1;p<=e;p++){if(a[p]=a[p-1].clone(),s[p]=s[p-1].clone(),o.crossVectors(r[p-1],r[p]),o.length()>Number.EPSILON){o.normalize();let m=Math.acos(it(r[p-1].dot(r[p]),-1,1));a[p].applyMatrix4(c.makeRotationAxis(o,m))}s[p].crossVectors(r[p],a[p])}if(t===!0){let p=Math.acos(it(a[0].dot(a[e]),-1,1));p/=e,r[0].dot(o.crossVectors(a[0],a[e]))>0&&(p=-p);for(let m=1;m<=e;m++)a[m].applyMatrix4(c.makeRotationAxis(r[m],p*m)),s[m].crossVectors(r[m],a[m])}return{tangents:r,normals:a,binormals:s}}clone(){return new this.constructor().copy(this)}copy(e){return this.arcLengthDivisions=e.arcLengthDivisions,this}toJSON(){let e={metadata:{version:4.7,type:"Curve",generator:"Curve.toJSON"}};return e.arcLengthDivisions=this.arcLengthDivisions,e.type=this.type,e}fromJSON(e){return this.arcLengthDivisions=e.arcLengthDivisions,this}},sa=class extends Cn{constructor(e=0,t=0,n=1,r=1,a=0,s=2*Math.PI,o=!1,c=0){super(),this.isEllipseCurve=!0,this.type="EllipseCurve",this.aX=e,this.aY=t,this.xRadius=n,this.yRadius=r,this.aStartAngle=a,this.aEndAngle=s,this.aClockwise=o,this.aRotation=c}getPoint(e,t=new pe){let n=t,r=2*Math.PI,a=this.aEndAngle-this.aStartAngle,s=Math.abs(a)<Number.EPSILON;for(;a<0;)a+=r;for(;a>r;)a-=r;a<Number.EPSILON&&(a=s?0:r),this.aClockwise!==!0||s||(a===r?a=-r:a-=r);let o=this.aStartAngle+e*a,c=this.aX+this.xRadius*Math.cos(o),l=this.aY+this.yRadius*Math.sin(o);if(this.aRotation!==0){let h=Math.cos(this.aRotation),u=Math.sin(this.aRotation),d=c-this.aX,p=l-this.aY;c=d*h-p*u+this.aX,l=d*u+p*h+this.aY}return n.set(c,l)}copy(e){return super.copy(e),this.aX=e.aX,this.aY=e.aY,this.xRadius=e.xRadius,this.yRadius=e.yRadius,this.aStartAngle=e.aStartAngle,this.aEndAngle=e.aEndAngle,this.aClockwise=e.aClockwise,this.aRotation=e.aRotation,this}toJSON(){let e=super.toJSON();return e.aX=this.aX,e.aY=this.aY,e.xRadius=this.xRadius,e.yRadius=this.yRadius,e.aStartAngle=this.aStartAngle,e.aEndAngle=this.aEndAngle,e.aClockwise=this.aClockwise,e.aRotation=this.aRotation,e}fromJSON(e){return super.fromJSON(e),this.aX=e.aX,this.aY=e.aY,this.xRadius=e.xRadius,this.yRadius=e.yRadius,this.aStartAngle=e.aStartAngle,this.aEndAngle=e.aEndAngle,this.aClockwise=e.aClockwise,this.aRotation=e.aRotation,this}},co=class extends sa{constructor(e,t,n,r,a,s){super(e,t,n,n,r,a,s),this.isArcCurve=!0,this.type="ArcCurve"}};function nh(){let i=0,e=0,t=0,n=0;function r(a,s,o,c){i=a,e=o,t=-3*a+3*s-2*o-c,n=2*a-2*s+o+c}return{initCatmullRom:function(a,s,o,c,l){r(s,o,l*(o-a),l*(c-s))},initNonuniformCatmullRom:function(a,s,o,c,l,h,u){let d=(s-a)/l-(o-a)/(l+h)+(o-s)/h,p=(o-s)/h-(c-s)/(h+u)+(c-o)/u;d*=h,p*=h,r(s,o,d,p)},calc:function(a){let s=a*a;return i+e*a+t*s+n*(s*a)}}}var Ws=new E,Zl=new nh,Jl=new nh,Kl=new nh,ho=class extends Cn{constructor(e=[],t=!1,n="centripetal",r=.5){super(),this.isCatmullRomCurve3=!0,this.type="CatmullRomCurve3",this.points=e,this.closed=t,this.curveType=n,this.tension=r}getPoint(e,t=new E){let n=t,r=this.points,a=r.length,s=(a-(this.closed?0:1))*e,o,c,l=Math.floor(s),h=s-l;this.closed?l+=l>0?0:(Math.floor(Math.abs(l)/a)+1)*a:h===0&&l===a-1&&(l=a-2,h=1),this.closed||l>0?o=r[(l-1)%a]:(Ws.subVectors(r[0],r[1]).add(r[0]),o=Ws);let u=r[l%a],d=r[(l+1)%a];if(this.closed||l+2<a?c=r[(l+2)%a]:(Ws.subVectors(r[a-1],r[a-2]).add(r[a-1]),c=Ws),this.curveType==="centripetal"||this.curveType==="chordal"){let p=this.curveType==="chordal"?.5:.25,m=Math.pow(o.distanceToSquared(u),p),v=Math.pow(u.distanceToSquared(d),p),f=Math.pow(d.distanceToSquared(c),p);v<1e-4&&(v=1),m<1e-4&&(m=v),f<1e-4&&(f=v),Zl.initNonuniformCatmullRom(o.x,u.x,d.x,c.x,m,v,f),Jl.initNonuniformCatmullRom(o.y,u.y,d.y,c.y,m,v,f),Kl.initNonuniformCatmullRom(o.z,u.z,d.z,c.z,m,v,f)}else this.curveType==="catmullrom"&&(Zl.initCatmullRom(o.x,u.x,d.x,c.x,this.tension),Jl.initCatmullRom(o.y,u.y,d.y,c.y,this.tension),Kl.initCatmullRom(o.z,u.z,d.z,c.z,this.tension));return n.set(Zl.calc(h),Jl.calc(h),Kl.calc(h)),n}copy(e){super.copy(e),this.points=[];for(let t=0,n=e.points.length;t<n;t++){let r=e.points[t];this.points.push(r.clone())}return this.closed=e.closed,this.curveType=e.curveType,this.tension=e.tension,this}toJSON(){let e=super.toJSON();e.points=[];for(let t=0,n=this.points.length;t<n;t++){let r=this.points[t];e.points.push(r.toArray())}return e.closed=this.closed,e.curveType=this.curveType,e.tension=this.tension,e}fromJSON(e){super.fromJSON(e),this.points=[];for(let t=0,n=e.points.length;t<n;t++){let r=e.points[t];this.points.push(new E().fromArray(r))}return this.closed=e.closed,this.curveType=e.curveType,this.tension=e.tension,this}};function hu(i,e,t,n,r){let a=.5*(n-e),s=.5*(r-t),o=i*i;return(2*t-2*n+a+s)*(i*o)+(-3*t+3*n-2*a-s)*o+a*i+t}function Ua(i,e,t,n){return(function(r,a){let s=1-r;return s*s*a})(i,e)+(function(r,a){return 2*(1-r)*r*a})(i,t)+(function(r,a){return r*r*a})(i,n)}function Na(i,e,t,n,r){return(function(a,s){let o=1-a;return o*o*o*s})(i,e)+(function(a,s){let o=1-a;return 3*o*o*a*s})(i,t)+(function(a,s){return 3*(1-a)*a*a*s})(i,n)+(function(a,s){return a*a*a*s})(i,r)}var Ya=class extends Cn{constructor(e=new pe,t=new pe,n=new pe,r=new pe){super(),this.isCubicBezierCurve=!0,this.type="CubicBezierCurve",this.v0=e,this.v1=t,this.v2=n,this.v3=r}getPoint(e,t=new pe){let n=t,r=this.v0,a=this.v1,s=this.v2,o=this.v3;return n.set(Na(e,r.x,a.x,s.x,o.x),Na(e,r.y,a.y,s.y,o.y)),n}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this.v3.copy(e.v3),this}toJSON(){let e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e.v3=this.v3.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this.v3.fromArray(e.v3),this}},uo=class extends Cn{constructor(e=new E,t=new E,n=new E,r=new E){super(),this.isCubicBezierCurve3=!0,this.type="CubicBezierCurve3",this.v0=e,this.v1=t,this.v2=n,this.v3=r}getPoint(e,t=new E){let n=t,r=this.v0,a=this.v1,s=this.v2,o=this.v3;return n.set(Na(e,r.x,a.x,s.x,o.x),Na(e,r.y,a.y,s.y,o.y),Na(e,r.z,a.z,s.z,o.z)),n}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this.v3.copy(e.v3),this}toJSON(){let e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e.v3=this.v3.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this.v3.fromArray(e.v3),this}},Za=class extends Cn{constructor(e=new pe,t=new pe){super(),this.isLineCurve=!0,this.type="LineCurve",this.v1=e,this.v2=t}getPoint(e,t=new pe){let n=t;return e===1?n.copy(this.v2):(n.copy(this.v2).sub(this.v1),n.multiplyScalar(e).add(this.v1)),n}getPointAt(e,t){return this.getPoint(e,t)}getTangent(e,t=new pe){return t.subVectors(this.v2,this.v1).normalize()}getTangentAt(e,t){return this.getTangent(e,t)}copy(e){return super.copy(e),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){let e=super.toJSON();return e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}},po=class extends Cn{constructor(e=new E,t=new E){super(),this.isLineCurve3=!0,this.type="LineCurve3",this.v1=e,this.v2=t}getPoint(e,t=new E){let n=t;return e===1?n.copy(this.v2):(n.copy(this.v2).sub(this.v1),n.multiplyScalar(e).add(this.v1)),n}getPointAt(e,t){return this.getPoint(e,t)}getTangent(e,t=new E){return t.subVectors(this.v2,this.v1).normalize()}getTangentAt(e,t){return this.getTangent(e,t)}copy(e){return super.copy(e),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){let e=super.toJSON();return e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}},Ja=class extends Cn{constructor(e=new pe,t=new pe,n=new pe){super(),this.isQuadraticBezierCurve=!0,this.type="QuadraticBezierCurve",this.v0=e,this.v1=t,this.v2=n}getPoint(e,t=new pe){let n=t,r=this.v0,a=this.v1,s=this.v2;return n.set(Ua(e,r.x,a.x,s.x),Ua(e,r.y,a.y,s.y)),n}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){let e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}},Ka=class extends Cn{constructor(e=new E,t=new E,n=new E){super(),this.isQuadraticBezierCurve3=!0,this.type="QuadraticBezierCurve3",this.v0=e,this.v1=t,this.v2=n}getPoint(e,t=new E){let n=t,r=this.v0,a=this.v1,s=this.v2;return n.set(Ua(e,r.x,a.x,s.x),Ua(e,r.y,a.y,s.y),Ua(e,r.z,a.z,s.z)),n}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){let e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}},$a=class extends Cn{constructor(e=[]){super(),this.isSplineCurve=!0,this.type="SplineCurve",this.points=e}getPoint(e,t=new pe){let n=t,r=this.points,a=(r.length-1)*e,s=Math.floor(a),o=a-s,c=r[s===0?s:s-1],l=r[s],h=r[s>r.length-2?r.length-1:s+1],u=r[s>r.length-3?r.length-1:s+2];return n.set(hu(o,c.x,l.x,h.x,u.x),hu(o,c.y,l.y,h.y,u.y)),n}copy(e){super.copy(e),this.points=[];for(let t=0,n=e.points.length;t<n;t++){let r=e.points[t];this.points.push(r.clone())}return this}toJSON(){let e=super.toJSON();e.points=[];for(let t=0,n=this.points.length;t<n;t++){let r=this.points[t];e.points.push(r.toArray())}return e}fromJSON(e){super.fromJSON(e),this.points=[];for(let t=0,n=e.points.length;t<n;t++){let r=e.points[t];this.points.push(new pe().fromArray(r))}return this}},fo=Object.freeze({__proto__:null,ArcCurve:co,CatmullRomCurve3:ho,CubicBezierCurve:Ya,CubicBezierCurve3:uo,EllipseCurve:sa,LineCurve:Za,LineCurve3:po,QuadraticBezierCurve:Ja,QuadraticBezierCurve3:Ka,SplineCurve:$a}),mo=class extends Cn{constructor(){super(),this.type="CurvePath",this.curves=[],this.autoClose=!1}add(e){this.curves.push(e)}closePath(){let e=this.curves[0].getPoint(0),t=this.curves[this.curves.length-1].getPoint(1);if(!e.equals(t)){let n=e.isVector2===!0?"LineCurve":"LineCurve3";this.curves.push(new fo[n](t,e))}return this}getPoint(e,t){let n=e*this.getLength(),r=this.getCurveLengths(),a=0;for(;a<r.length;){if(r[a]>=n){let s=r[a]-n,o=this.curves[a],c=o.getLength(),l=c===0?0:1-s/c;return o.getPointAt(l,t)}a++}return null}getLength(){let e=this.getCurveLengths();return e[e.length-1]}updateArcLengths(){this.needsUpdate=!0,this.cacheLengths=null,this.getCurveLengths()}getCurveLengths(){if(this.cacheLengths&&this.cacheLengths.length===this.curves.length)return this.cacheLengths;let e=[],t=0;for(let n=0,r=this.curves.length;n<r;n++)t+=this.curves[n].getLength(),e.push(t);return this.cacheLengths=e,e}getSpacedPoints(e=40){let t=[];for(let n=0;n<=e;n++)t.push(this.getPoint(n/e));return this.autoClose&&t.push(t[0]),t}getPoints(e=12){let t=[],n;for(let r=0,a=this.curves;r<a.length;r++){let s=a[r],o=s.isEllipseCurve?2*e:s.isLineCurve||s.isLineCurve3?1:s.isSplineCurve?e*s.points.length:e,c=s.getPoints(o);for(let l=0;l<c.length;l++){let h=c[l];n&&n.equals(h)||(t.push(h),n=h)}}return this.autoClose&&t.length>1&&!t[t.length-1].equals(t[0])&&t.push(t[0]),t}copy(e){super.copy(e),this.curves=[];for(let t=0,n=e.curves.length;t<n;t++){let r=e.curves[t];this.curves.push(r.clone())}return this.autoClose=e.autoClose,this}toJSON(){let e=super.toJSON();e.autoClose=this.autoClose,e.curves=[];for(let t=0,n=this.curves.length;t<n;t++){let r=this.curves[t];e.curves.push(r.toJSON())}return e}fromJSON(e){super.fromJSON(e),this.autoClose=e.autoClose,this.curves=[];for(let t=0,n=e.curves.length;t<n;t++){let r=e.curves[t];this.curves.push(new fo[r.type]().fromJSON(r))}return this}},Qa=class extends mo{constructor(e){super(),this.type="Path",this.currentPoint=new pe,e&&this.setFromPoints(e)}setFromPoints(e){this.moveTo(e[0].x,e[0].y);for(let t=1,n=e.length;t<n;t++)this.lineTo(e[t].x,e[t].y);return this}moveTo(e,t){return this.currentPoint.set(e,t),this}lineTo(e,t){let n=new Za(this.currentPoint.clone(),new pe(e,t));return this.curves.push(n),this.currentPoint.set(e,t),this}quadraticCurveTo(e,t,n,r){let a=new Ja(this.currentPoint.clone(),new pe(e,t),new pe(n,r));return this.curves.push(a),this.currentPoint.set(n,r),this}bezierCurveTo(e,t,n,r,a,s){let o=new Ya(this.currentPoint.clone(),new pe(e,t),new pe(n,r),new pe(a,s));return this.curves.push(o),this.currentPoint.set(a,s),this}splineThru(e){let t=[this.currentPoint.clone()].concat(e),n=new $a(t);return this.curves.push(n),this.currentPoint.copy(e[e.length-1]),this}arc(e,t,n,r,a,s){let o=this.currentPoint.x,c=this.currentPoint.y;return this.absarc(e+o,t+c,n,r,a,s),this}absarc(e,t,n,r,a,s){return this.absellipse(e,t,n,n,r,a,s),this}ellipse(e,t,n,r,a,s,o,c){let l=this.currentPoint.x,h=this.currentPoint.y;return this.absellipse(e+l,t+h,n,r,a,s,o,c),this}absellipse(e,t,n,r,a,s,o,c){let l=new sa(e,t,n,r,a,s,o,c);if(this.curves.length>0){let u=l.getPoint(0);u.equals(this.currentPoint)||this.lineTo(u.x,u.y)}this.curves.push(l);let h=l.getPoint(1);return this.currentPoint.copy(h),this}copy(e){return super.copy(e),this.currentPoint.copy(e.currentPoint),this}toJSON(){let e=super.toJSON();return e.currentPoint=this.currentPoint.toArray(),e}fromJSON(e){return super.fromJSON(e),this.currentPoint.fromArray(e.currentPoint),this}},es=class extends Qa{constructor(e){super(e),this.uuid=Ir(),this.type="Shape",this.holes=[]}getPointsHoles(e){let t=[];for(let n=0,r=this.holes.length;n<r;n++)t[n]=this.holes[n].getPoints(e);return t}extractPoints(e){return{shape:this.getPoints(e),holes:this.getPointsHoles(e)}}copy(e){super.copy(e),this.holes=[];for(let t=0,n=e.holes.length;t<n;t++){let r=e.holes[t];this.holes.push(r.clone())}return this}toJSON(){let e=super.toJSON();e.uuid=this.uuid,e.holes=[];for(let t=0,n=this.holes.length;t<n;t++){let r=this.holes[t];e.holes.push(r.toJSON())}return e}fromJSON(e){super.fromJSON(e),this.uuid=e.uuid,this.holes=[];for(let t=0,n=e.holes.length;t<n;t++){let r=e.holes[t];this.holes.push(new Qa().fromJSON(r))}return this}};function kp(i,e,t=2){let n=e&&e.length,r=n?e[0]*t:i.length,a=uu(i,0,r,t,!0),s=[];if(!a||a.next===a.prev)return s;let o,c,l;if(n&&(a=(function(h,u,d,p){let m=[];for(let v=0,f=u.length;v<f;v++){let g=uu(h,u[v]*p,v<f-1?u[v+1]*p:h.length,p,!1);g===g.next&&(g.steiner=!0),m.push(qp(g))}m.sort(Wp);for(let v=0;v<m.length;v++)d=Xp(m[v],d);return d})(i,e,a,t)),i.length>80*t){o=1/0,c=1/0;let h=-1/0,u=-1/0;for(let d=t;d<r;d+=t){let p=i[d],m=i[d+1];p<o&&(o=p),m<c&&(c=m),p>h&&(h=p),m>u&&(u=m)}l=Math.max(h-o,u-c),l=l!==0?32767/l:0}return ts(a,s,t,o,c,l,0),s}function uu(i,e,t,n,r){let a;if(r===(function(s,o,c,l){let h=0;for(let u=o,d=c-l;u<c;u+=l)h+=(s[d]-s[u])*(s[u+1]+s[d+1]),d=u;return h})(i,e,t,n)>0)for(let s=e;s<t;s+=n)a=du(s/n|0,i[s],i[s+1],a);else for(let s=t-n;s>=e;s-=n)a=du(s/n|0,i[s],i[s+1],a);return a&&oa(a,a.next)&&(is(a),a=a.next),a}function Sr(i,e){if(!i)return i;e||(e=i);let t,n=i;do if(t=!1,n.steiner||!oa(n,n.next)&&Rt(n.prev,n,n.next)!==0)n=n.next;else{if(is(n),n=e=n.prev,n===n.next)break;t=!0}while(t||n!==e);return e}function ts(i,e,t,n,r,a,s){if(!i)return;!s&&a&&(function(c,l,h,u){let d=c;do d.z===0&&(d.z=oc(d.x,d.y,l,h,u)),d.prevZ=d.prev,d.nextZ=d.next,d=d.next;while(d!==c);d.prevZ.nextZ=null,d.prevZ=null,(function(p){let m,v=1;do{let f,g=p;p=null;let y=null;for(m=0;g;){m++;let x=g,S=0;for(let C=0;C<v&&(S++,x=x.nextZ,x);C++);let R=v;for(;S>0||R>0&&x;)S!==0&&(R===0||!x||g.z<=x.z)?(f=g,g=g.nextZ,S--):(f=x,x=x.nextZ,R--),y?y.nextZ=f:p=f,f.prevZ=y,y=f;g=x}y.nextZ=null,v*=2}while(m>1)})(d)})(i,n,r,a);let o=i;for(;i.prev!==i.next;){let c=i.prev,l=i.next;if(a?Hp(i,n,r,a):zp(i))e.push(c.i,i.i,l.i),is(i),i=l.next,o=l.next;else if((i=l)===o){s?s===1?ts(i=Gp(Sr(i),e),e,t,n,r,a,2):s===2&&Vp(i,e,t,n,r,a):ts(Sr(i),e,t,n,r,a,1);break}}}function zp(i){let e=i.prev,t=i,n=i.next;if(Rt(e,t,n)>=0)return!1;let r=e.x,a=t.x,s=n.x,o=e.y,c=t.y,l=n.y,h=Math.min(r,a,s),u=Math.min(o,c,l),d=Math.max(r,a,s),p=Math.max(o,c,l),m=n.next;for(;m!==e;){if(m.x>=h&&m.x<=d&&m.y>=u&&m.y<=p&&La(r,o,a,c,s,l,m.x,m.y)&&Rt(m.prev,m,m.next)>=0)return!1;m=m.next}return!0}function Hp(i,e,t,n){let r=i.prev,a=i,s=i.next;if(Rt(r,a,s)>=0)return!1;let o=r.x,c=a.x,l=s.x,h=r.y,u=a.y,d=s.y,p=Math.min(o,c,l),m=Math.min(h,u,d),v=Math.max(o,c,l),f=Math.max(h,u,d),g=oc(p,m,e,t,n),y=oc(v,f,e,t,n),x=i.prevZ,S=i.nextZ;for(;x&&x.z>=g&&S&&S.z<=y;){if(x.x>=p&&x.x<=v&&x.y>=m&&x.y<=f&&x!==r&&x!==s&&La(o,h,c,u,l,d,x.x,x.y)&&Rt(x.prev,x,x.next)>=0||(x=x.prevZ,S.x>=p&&S.x<=v&&S.y>=m&&S.y<=f&&S!==r&&S!==s&&La(o,h,c,u,l,d,S.x,S.y)&&Rt(S.prev,S,S.next)>=0))return!1;S=S.nextZ}for(;x&&x.z>=g;){if(x.x>=p&&x.x<=v&&x.y>=m&&x.y<=f&&x!==r&&x!==s&&La(o,h,c,u,l,d,x.x,x.y)&&Rt(x.prev,x,x.next)>=0)return!1;x=x.prevZ}for(;S&&S.z<=y;){if(S.x>=p&&S.x<=v&&S.y>=m&&S.y<=f&&S!==r&&S!==s&&La(o,h,c,u,l,d,S.x,S.y)&&Rt(S.prev,S,S.next)>=0)return!1;S=S.nextZ}return!0}function Gp(i,e){let t=i;do{let n=t.prev,r=t.next.next;!oa(n,r)&&md(n,t,t.next,r)&&ns(n,r)&&ns(r,n)&&(e.push(n.i,t.i,r.i),is(t),is(t.next),t=i=r),t=t.next}while(t!==i);return Sr(t)}function Vp(i,e,t,n,r,a){let s=i;do{let o=s.next.next;for(;o!==s.prev;){if(s.i!==o.i&&Yp(s,o)){let c=gd(s,o);return s=Sr(s,s.next),c=Sr(c,c.next),ts(s,e,t,n,r,a,0),void ts(c,e,t,n,r,a,0)}o=o.next}s=s.next}while(s!==i)}function Wp(i,e){let t=i.x-e.x;return t===0&&(t=i.y-e.y,t===0)&&(t=(i.next.y-i.y)/(i.next.x-i.x)-(e.next.y-e.y)/(e.next.x-e.x)),t}function Xp(i,e){let t=(function(r,a){let s=a,o=r.x,c=r.y,l,h=-1/0;if(oa(r,s))return s;do{if(oa(r,s.next))return s.next;if(c<=s.y&&c>=s.next.y&&s.next.y!==s.y){let v=s.x+(c-s.y)*(s.next.x-s.x)/(s.next.y-s.y);if(v<=o&&v>h&&(h=v,l=s.x<s.next.x?s:s.next,v===o))return l}s=s.next}while(s!==a);if(!l)return null;let u=l,d=l.x,p=l.y,m=1/0;s=l;do{if(o>=s.x&&s.x>=d&&o!==s.x&&fd(c<p?o:h,c,d,p,c<p?h:o,c,s.x,s.y)){let v=Math.abs(c-s.y)/(o-s.x);ns(s,r)&&(v<m||v===m&&(s.x>l.x||s.x===l.x&&jp(l,s)))&&(l=s,m=v)}s=s.next}while(s!==u);return l})(i,e);if(!t)return e;let n=gd(t,i);return Sr(n,n.next),Sr(t,t.next)}function jp(i,e){return Rt(i.prev,i,e.prev)<0&&Rt(e.next,i,i.next)<0}function oc(i,e,t,n,r){return(i=1431655765&((i=858993459&((i=252645135&((i=16711935&((i=(i-t)*r|0)|i<<8))|i<<4))|i<<2))|i<<1))|(e=1431655765&((e=858993459&((e=252645135&((e=16711935&((e=(e-n)*r|0)|e<<8))|e<<4))|e<<2))|e<<1))<<1}function qp(i){let e=i,t=i;do(e.x<t.x||e.x===t.x&&e.y<t.y)&&(t=e),e=e.next;while(e!==i);return t}function fd(i,e,t,n,r,a,s,o){return(r-s)*(e-o)>=(i-s)*(a-o)&&(i-s)*(n-o)>=(t-s)*(e-o)&&(t-s)*(a-o)>=(r-s)*(n-o)}function La(i,e,t,n,r,a,s,o){return!(i===s&&e===o)&&fd(i,e,t,n,r,a,s,o)}function Yp(i,e){return i.next.i!==e.i&&i.prev.i!==e.i&&!(function(t,n){let r=t;do{if(r.i!==t.i&&r.next.i!==t.i&&r.i!==n.i&&r.next.i!==n.i&&md(r,r.next,t,n))return!0;r=r.next}while(r!==t);return!1})(i,e)&&(ns(i,e)&&ns(e,i)&&(function(t,n){let r=t,a=!1,s=(t.x+n.x)/2,o=(t.y+n.y)/2;do r.y>o!=r.next.y>o&&r.next.y!==r.y&&s<(r.next.x-r.x)*(o-r.y)/(r.next.y-r.y)+r.x&&(a=!a),r=r.next;while(r!==t);return a})(i,e)&&(Rt(i.prev,i,e.prev)||Rt(i,e.prev,e))||oa(i,e)&&Rt(i.prev,i,i.next)>0&&Rt(e.prev,e,e.next)>0)}function Rt(i,e,t){return(e.y-i.y)*(t.x-e.x)-(e.x-i.x)*(t.y-e.y)}function oa(i,e){return i.x===e.x&&i.y===e.y}function md(i,e,t,n){let r=js(Rt(i,e,t)),a=js(Rt(i,e,n)),s=js(Rt(t,n,i)),o=js(Rt(t,n,e));return r!==a&&s!==o||!(r!==0||!Xs(i,t,e))||!(a!==0||!Xs(i,n,e))||!(s!==0||!Xs(t,i,n))||!(o!==0||!Xs(t,e,n))}function Xs(i,e,t){return e.x<=Math.max(i.x,t.x)&&e.x>=Math.min(i.x,t.x)&&e.y<=Math.max(i.y,t.y)&&e.y>=Math.min(i.y,t.y)}function js(i){return i>0?1:i<0?-1:0}function ns(i,e){return Rt(i.prev,i,i.next)<0?Rt(i,e,i.next)>=0&&Rt(i,i.prev,e)>=0:Rt(i,e,i.prev)<0||Rt(i,i.next,e)<0}function gd(i,e){let t=lc(i.i,i.x,i.y),n=lc(e.i,e.x,e.y),r=i.next,a=e.prev;return i.next=e,e.prev=i,t.next=r,r.prev=t,n.next=t,t.prev=n,a.next=n,n.prev=a,n}function du(i,e,t,n){let r=lc(i,e,t);return n?(r.next=n.next,r.prev=n,n.next.prev=r,n.next=r):(r.prev=r,r.next=r),r}function is(i){i.next.prev=i.prev,i.prev.next=i.next,i.prevZ&&(i.prevZ.nextZ=i.nextZ),i.nextZ&&(i.nextZ.prevZ=i.prevZ)}function lc(i,e,t){return{i,x:e,y:t,prev:null,next:null,z:0,prevZ:null,nextZ:null,steiner:!1}}var cc=class{static triangulate(e,t,n=2){return kp(e,t,n)}},ai=class i{static area(e){let t=e.length,n=0;for(let r=t-1,a=0;a<t;r=a++)n+=e[r].x*e[a].y-e[a].x*e[r].y;return .5*n}static isClockWise(e){return i.area(e)<0}static triangulateShape(e,t){let n=[],r=[],a=[];pu(e),fu(n,e);let s=e.length;t.forEach(pu);for(let c=0;c<t.length;c++)r.push(s),s+=t[c].length,fu(n,t[c]);let o=cc.triangulate(n,r);for(let c=0;c<o.length;c+=3)a.push(o.slice(c,c+3));return a}};function pu(i){let e=i.length;e>2&&i[e-1].equals(i[0])&&i.pop()}function fu(i,e){for(let t=0;t<e.length;t++)i.push(e[t].x),i.push(e[t].y)}var go=class i extends gt{constructor(e=new es([new pe(.5,.5),new pe(-.5,.5),new pe(-.5,-.5),new pe(.5,-.5)]),t={}){super(),this.type="ExtrudeGeometry",this.parameters={shapes:e,options:t},e=Array.isArray(e)?e:[e];let n=this,r=[],a=[];for(let o=0,c=e.length;o<c;o++)s(e[o]);function s(o){let c=[],l=t.curveSegments!==void 0?t.curveSegments:12,h=t.steps!==void 0?t.steps:1,u=t.depth!==void 0?t.depth:1,d=t.bevelEnabled===void 0||t.bevelEnabled,p=t.bevelThickness!==void 0?t.bevelThickness:.2,m=t.bevelSize!==void 0?t.bevelSize:p-.1,v=t.bevelOffset!==void 0?t.bevelOffset:0,f=t.bevelSegments!==void 0?t.bevelSegments:3,g=t.extrudePath,y=t.UVGenerator!==void 0?t.UVGenerator:Zp,x,S,R,C,U,k=!1;g&&(x=g.getSpacedPoints(h),k=!0,d=!1,S=g.computeFrenetFrames(h,!1),R=new E,C=new E,U=new E),d||(f=0,p=0,m=0,v=0);let D=o.extractPoints(l),J=D.shape,K=D.holes;if(!ai.isClockWise(J)){J=J.reverse();for(let N=0,M=K.length;N<M;N++){let w=K[N];ai.isClockWise(w)&&(K[N]=w.reverse())}}function V(N){let M=10000000000000001e-36,w=N[0];for(let B=1;B<=N.length;B++){let P=B%N.length,te=N[P],j=te.x-w.x,Z=te.y-w.y,de=j*j+Z*Z,_e=Math.max(Math.abs(te.x),Math.abs(te.y),Math.abs(w.x),Math.abs(w.y));de<=M*_e*_e?(N.splice(P,1),B--):w=te}}V(J),K.forEach(V);let ae=K.length,X=J;for(let N=0;N<ae;N++){let M=K[N];J=J.concat(M)}function Q(N,M,w){return M||console.error("THREE.ExtrudeGeometry: vec does not exist"),N.clone().addScaledVector(M,w)}let $=J.length;function me(N,M,w){let B,P,te,j=N.x-M.x,Z=N.y-M.y,de=w.x-N.x,_e=w.y-N.y,ue=j*j+Z*Z,Re=j*_e-Z*de;if(Math.abs(Re)>Number.EPSILON){let Fe=Math.sqrt(ue),Ie=Math.sqrt(de*de+_e*_e),qe=M.x-Z/Fe,lt=M.y+j/Fe,Ye=((w.x-_e/Ie-qe)*_e-(w.y+de/Ie-lt)*de)/(j*_e-Z*de);B=qe+j*Ye-N.x,P=lt+Z*Ye-N.y;let Ae=B*B+P*P;if(Ae<=2)return new pe(B,P);te=Math.sqrt(Ae/2)}else{let Fe=!1;j>Number.EPSILON?de>Number.EPSILON&&(Fe=!0):j<-Number.EPSILON?de<-Number.EPSILON&&(Fe=!0):Math.sign(Z)===Math.sign(_e)&&(Fe=!0),Fe?(B=-Z,P=j,te=Math.sqrt(ue)):(B=j,P=Z,te=Math.sqrt(ue/2))}return new pe(B/te,P/te)}let ie=[];for(let N=0,M=X.length,w=M-1,B=N+1;N<M;N++,w++,B++)w===M&&(w=0),B===M&&(B=0),ie[N]=me(X[N],X[w],X[B]);let Te=[],ze,Ne,Oe=ie.concat();for(let N=0,M=ae;N<M;N++){let w=K[N];ze=[];for(let B=0,P=w.length,te=P-1,j=B+1;B<P;B++,te++,j++)te===P&&(te=0),j===P&&(j=0),ze[B]=me(w[B],w[te],w[j]);Te.push(ze),Oe=Oe.concat(ze)}if(f===0)Ne=ai.triangulateShape(X,K);else{let N=[],M=[];for(let w=0;w<f;w++){let B=w/f,P=p*Math.cos(B*Math.PI/2),te=m*Math.sin(B*Math.PI/2)+v;for(let j=0,Z=X.length;j<Z;j++){let de=Q(X[j],ie[j],te);Be(de.x,de.y,-P),B===0&&N.push(de)}for(let j=0,Z=ae;j<Z;j++){let de=K[j];ze=Te[j];let _e=[];for(let ue=0,Re=de.length;ue<Re;ue++){let Fe=Q(de[ue],ze[ue],te);Be(Fe.x,Fe.y,-P),B===0&&_e.push(Fe)}B===0&&M.push(_e)}}Ne=ai.triangulateShape(N,M)}let le=Ne.length,se=m+v;for(let N=0;N<$;N++){let M=d?Q(J[N],Oe[N],se):J[N];k?(C.copy(S.normals[0]).multiplyScalar(M.x),R.copy(S.binormals[0]).multiplyScalar(M.y),U.copy(x[0]).add(C).add(R),Be(U.x,U.y,U.z)):Be(M.x,M.y,0)}for(let N=1;N<=h;N++)for(let M=0;M<$;M++){let w=d?Q(J[M],Oe[M],se):J[M];k?(C.copy(S.normals[N]).multiplyScalar(w.x),R.copy(S.binormals[N]).multiplyScalar(w.y),U.copy(x[N]).add(C).add(R),Be(U.x,U.y,U.z)):Be(w.x,w.y,u/h*N)}for(let N=f-1;N>=0;N--){let M=N/f,w=p*Math.cos(M*Math.PI/2),B=m*Math.sin(M*Math.PI/2)+v;for(let P=0,te=X.length;P<te;P++){let j=Q(X[P],ie[P],B);Be(j.x,j.y,u+w)}for(let P=0,te=K.length;P<te;P++){let j=K[P];ze=Te[P];for(let Z=0,de=j.length;Z<de;Z++){let _e=Q(j[Z],ze[Z],B);k?Be(_e.x,_e.y+x[h-1].y,x[h-1].x+w):Be(_e.x,_e.y,u+w)}}}function ne(N,M){let w=N.length;for(;--w>=0;){let B=w,P=w-1;P<0&&(P=N.length-1);for(let te=0,j=h+2*f;te<j;te++){let Z=$*te,de=$*(te+1);T(M+B+Z,M+P+Z,M+P+de,M+B+de)}}}function Be(N,M,w){c.push(N),c.push(M),c.push(w)}function je(N,M,w){b(N),b(M),b(w);let B=r.length/3,P=y.generateTopUV(n,r,B-3,B-2,B-1);z(P[0]),z(P[1]),z(P[2])}function T(N,M,w,B){b(N),b(M),b(B),b(M),b(w),b(B);let P=r.length/3,te=y.generateSideWallUV(n,r,P-6,P-3,P-2,P-1);z(te[0]),z(te[1]),z(te[3]),z(te[1]),z(te[2]),z(te[3])}function b(N){r.push(c[3*N+0]),r.push(c[3*N+1]),r.push(c[3*N+2])}function z(N){a.push(N.x),a.push(N.y)}(function(){let N=r.length/3;if(d){let M=0,w=$*M;for(let B=0;B<le;B++){let P=Ne[B];je(P[2]+w,P[1]+w,P[0]+w)}M=h+2*f,w=$*M;for(let B=0;B<le;B++){let P=Ne[B];je(P[0]+w,P[1]+w,P[2]+w)}}else{for(let M=0;M<le;M++){let w=Ne[M];je(w[2],w[1],w[0])}for(let M=0;M<le;M++){let w=Ne[M];je(w[0]+$*h,w[1]+$*h,w[2]+$*h)}}n.addGroup(N,r.length/3-N,0)})(),(function(){let N=r.length/3,M=0;ne(X,M),M+=X.length;for(let w=0,B=K.length;w<B;w++){let P=K[w];ne(P,M),M+=P.length}n.addGroup(N,r.length/3-N,1)})()}this.setAttribute("position",new Ke(r,3)),this.setAttribute("uv",new Ke(a,2)),this.computeVertexNormals()}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}toJSON(){let e=super.toJSON();return(function(t,n,r){if(r.shapes=[],Array.isArray(t))for(let a=0,s=t.length;a<s;a++){let o=t[a];r.shapes.push(o.uuid)}else r.shapes.push(t.uuid);return r.options=Object.assign({},n),n.extrudePath!==void 0&&(r.options.extrudePath=n.extrudePath.toJSON()),r})(this.parameters.shapes,this.parameters.options,e)}static fromJSON(e,t){let n=[];for(let a=0,s=e.shapes.length;a<s;a++){let o=t[e.shapes[a]];n.push(o)}let r=e.options.extrudePath;return r!==void 0&&(e.options.extrudePath=new fo[r.type]().fromJSON(r)),new i(n,e.options)}},Zp={generateTopUV:function(i,e,t,n,r){let a=e[3*t],s=e[3*t+1],o=e[3*n],c=e[3*n+1],l=e[3*r],h=e[3*r+1];return[new pe(a,s),new pe(o,c),new pe(l,h)]},generateSideWallUV:function(i,e,t,n,r,a){let s=e[3*t],o=e[3*t+1],c=e[3*t+2],l=e[3*n],h=e[3*n+1],u=e[3*n+2],d=e[3*r],p=e[3*r+1],m=e[3*r+2],v=e[3*a],f=e[3*a+1],g=e[3*a+2];return Math.abs(o-h)<Math.abs(s-l)?[new pe(s,1-c),new pe(l,1-u),new pe(d,1-m),new pe(v,1-g)]:[new pe(o,1-c),new pe(h,1-u),new pe(p,1-m),new pe(f,1-g)]}},vo=class i extends nr{constructor(e=1,t=0){let n=(1+Math.sqrt(5))/2;super([-1,n,0,1,n,0,-1,-n,0,1,-n,0,0,-1,n,0,1,n,0,-1,-n,0,1,-n,n,0,-1,n,0,1,-n,0,-1,-n,0,1],[0,11,5,0,5,1,0,1,7,0,7,10,0,10,11,1,5,9,5,11,4,11,10,2,10,7,6,7,1,8,3,9,4,3,4,2,3,2,6,3,6,8,3,8,9,4,9,5,2,4,11,6,2,10,8,6,7,9,8,1],e,t),this.type="IcosahedronGeometry",this.parameters={radius:e,detail:t}}static fromJSON(e){return new i(e.radius,e.detail)}},ir=class i extends gt{constructor(e=[new pe(0,-.5),new pe(.5,0),new pe(0,.5)],t=12,n=0,r=2*Math.PI){super(),this.type="LatheGeometry",this.parameters={points:e,segments:t,phiStart:n,phiLength:r},t=Math.floor(t),r=it(r,0,2*Math.PI);let a=[],s=[],o=[],c=[],l=[],h=1/t,u=new E,d=new pe,p=new E,m=new E,v=new E,f=0,g=0;for(let y=0;y<=e.length-1;y++)switch(y){case 0:f=e[y+1].x-e[y].x,g=e[y+1].y-e[y].y,p.x=1*g,p.y=-f,p.z=0*g,v.copy(p),p.normalize(),c.push(p.x,p.y,p.z);break;case e.length-1:c.push(v.x,v.y,v.z);break;default:f=e[y+1].x-e[y].x,g=e[y+1].y-e[y].y,p.x=1*g,p.y=-f,p.z=0*g,m.copy(p),p.x+=v.x,p.y+=v.y,p.z+=v.z,p.normalize(),c.push(p.x,p.y,p.z),v.copy(m)}for(let y=0;y<=t;y++){let x=n+y*h*r,S=Math.sin(x),R=Math.cos(x);for(let C=0;C<=e.length-1;C++){u.x=e[C].x*S,u.y=e[C].y,u.z=e[C].x*R,s.push(u.x,u.y,u.z),d.x=y/t,d.y=C/(e.length-1),o.push(d.x,d.y);let U=c[3*C+0]*S,k=c[3*C+1],D=c[3*C+0]*R;l.push(U,k,D)}}for(let y=0;y<t;y++)for(let x=0;x<e.length-1;x++){let S=x+y*e.length,R=S,C=S+e.length,U=S+e.length+1,k=S+1;a.push(R,C,k),a.push(U,k,C)}this.setIndex(a),this.setAttribute("position",new Ke(s,3)),this.setAttribute("uv",new Ke(o,2)),this.setAttribute("normal",new Ke(l,3))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.points,e.segments,e.phiStart,e.phiLength)}},_o=class i extends nr{constructor(e=1,t=0){super([1,0,0,-1,0,0,0,1,0,0,-1,0,0,0,1,0,0,-1],[0,2,4,0,4,3,0,3,5,0,5,2,1,2,5,1,5,3,1,3,4,1,4,2],e,t),this.type="OctahedronGeometry",this.parameters={radius:e,detail:t}}static fromJSON(e){return new i(e.radius,e.detail)}},on=class i extends gt{constructor(e=1,t=1,n=1,r=1){super(),this.type="PlaneGeometry",this.parameters={width:e,height:t,widthSegments:n,heightSegments:r};let a=e/2,s=t/2,o=Math.floor(n),c=Math.floor(r),l=o+1,h=c+1,u=e/o,d=t/c,p=[],m=[],v=[],f=[];for(let g=0;g<h;g++){let y=g*d-s;for(let x=0;x<l;x++){let S=x*u-a;m.push(S,-y,0),v.push(0,0,1),f.push(x/o),f.push(1-g/c)}}for(let g=0;g<c;g++)for(let y=0;y<o;y++){let x=y+l*g,S=y+l*(g+1),R=y+1+l*(g+1),C=y+1+l*g;p.push(x,S,C),p.push(S,R,C)}this.setIndex(p),this.setAttribute("position",new Ke(m,3)),this.setAttribute("normal",new Ke(v,3)),this.setAttribute("uv",new Ke(f,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.width,e.height,e.widthSegments,e.heightSegments)}},yo=class i extends gt{constructor(e=.5,t=1,n=32,r=1,a=0,s=2*Math.PI){super(),this.type="RingGeometry",this.parameters={innerRadius:e,outerRadius:t,thetaSegments:n,phiSegments:r,thetaStart:a,thetaLength:s},n=Math.max(3,n);let o=[],c=[],l=[],h=[],u=e,d=(t-e)/(r=Math.max(1,r)),p=new E,m=new pe;for(let v=0;v<=r;v++){for(let f=0;f<=n;f++){let g=a+f/n*s;p.x=u*Math.cos(g),p.y=u*Math.sin(g),c.push(p.x,p.y,p.z),l.push(0,0,1),m.x=(p.x/t+1)/2,m.y=(p.y/t+1)/2,h.push(m.x,m.y)}u+=d}for(let v=0;v<r;v++){let f=v*(n+1);for(let g=0;g<n;g++){let y=g+f,x=y,S=y+n+1,R=y+n+2,C=y+1;o.push(x,S,C),o.push(S,R,C)}}this.setIndex(o),this.setAttribute("position",new Ke(c,3)),this.setAttribute("normal",new Ke(l,3)),this.setAttribute("uv",new Ke(h,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.innerRadius,e.outerRadius,e.thetaSegments,e.phiSegments,e.thetaStart,e.thetaLength)}},xo=class i extends gt{constructor(e=new es([new pe(0,.5),new pe(-.5,-.5),new pe(.5,-.5)]),t=12){super(),this.type="ShapeGeometry",this.parameters={shapes:e,curveSegments:t};let n=[],r=[],a=[],s=[],o=0,c=0;if(Array.isArray(e)===!1)l(e);else for(let h=0;h<e.length;h++)l(e[h]),this.addGroup(o,c,h),o+=c,c=0;function l(h){let u=r.length/3,d=h.extractPoints(t),p=d.shape,m=d.holes;ai.isClockWise(p)===!1&&(p=p.reverse());for(let f=0,g=m.length;f<g;f++){let y=m[f];ai.isClockWise(y)===!0&&(m[f]=y.reverse())}let v=ai.triangulateShape(p,m);for(let f=0,g=m.length;f<g;f++){let y=m[f];p=p.concat(y)}for(let f=0,g=p.length;f<g;f++){let y=p[f];r.push(y.x,y.y,0),a.push(0,0,1),s.push(y.x,y.y)}for(let f=0,g=v.length;f<g;f++){let y=v[f],x=y[0]+u,S=y[1]+u,R=y[2]+u;n.push(x,S,R),c+=3}}this.setIndex(n),this.setAttribute("position",new Ke(r,3)),this.setAttribute("normal",new Ke(a,3)),this.setAttribute("uv",new Ke(s,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}toJSON(){let e=super.toJSON();return(function(t,n){if(n.shapes=[],Array.isArray(t))for(let r=0,a=t.length;r<a;r++){let s=t[r];n.shapes.push(s.uuid)}else n.shapes.push(t.uuid);return n})(this.parameters.shapes,e)}static fromJSON(e,t){let n=[];for(let r=0,a=e.shapes.length;r<a;r++){let s=t[e.shapes[r]];n.push(s)}return new i(n,e.curveSegments)}},Vn=class i extends gt{constructor(e=1,t=32,n=16,r=0,a=2*Math.PI,s=0,o=Math.PI){super(),this.type="SphereGeometry",this.parameters={radius:e,widthSegments:t,heightSegments:n,phiStart:r,phiLength:a,thetaStart:s,thetaLength:o},t=Math.max(3,Math.floor(t)),n=Math.max(2,Math.floor(n));let c=Math.min(s+o,Math.PI),l=0,h=[],u=new E,d=new E,p=[],m=[],v=[],f=[];for(let g=0;g<=n;g++){let y=[],x=g/n,S=0;g===0&&s===0?S=.5/t:g===n&&c===Math.PI&&(S=-.5/t);for(let R=0;R<=t;R++){let C=R/t;u.x=-e*Math.cos(r+C*a)*Math.sin(s+x*o),u.y=e*Math.cos(s+x*o),u.z=e*Math.sin(r+C*a)*Math.sin(s+x*o),m.push(u.x,u.y,u.z),d.copy(u).normalize(),v.push(d.x,d.y,d.z),f.push(C+S,1-x),y.push(l++)}h.push(y)}for(let g=0;g<n;g++)for(let y=0;y<t;y++){let x=h[g][y+1],S=h[g][y],R=h[g+1][y],C=h[g+1][y+1];(g!==0||s>0)&&p.push(x,S,C),(g!==n-1||c<Math.PI)&&p.push(S,R,C)}this.setIndex(p),this.setAttribute("position",new Ke(m,3)),this.setAttribute("normal",new Ke(v,3)),this.setAttribute("uv",new Ke(f,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radius,e.widthSegments,e.heightSegments,e.phiStart,e.phiLength,e.thetaStart,e.thetaLength)}},Mo=class i extends nr{constructor(e=1,t=0){super([1,1,1,-1,-1,1,-1,1,-1,1,-1,-1],[2,1,0,0,3,2,1,3,0,2,3,1],e,t),this.type="TetrahedronGeometry",this.parameters={radius:e,detail:t}}static fromJSON(e){return new i(e.radius,e.detail)}},Li=class i extends gt{constructor(e=1,t=.4,n=12,r=48,a=2*Math.PI){super(),this.type="TorusGeometry",this.parameters={radius:e,tube:t,radialSegments:n,tubularSegments:r,arc:a},n=Math.floor(n),r=Math.floor(r);let s=[],o=[],c=[],l=[],h=new E,u=new E,d=new E;for(let p=0;p<=n;p++)for(let m=0;m<=r;m++){let v=m/r*a,f=p/n*Math.PI*2;u.x=(e+t*Math.cos(f))*Math.cos(v),u.y=(e+t*Math.cos(f))*Math.sin(v),u.z=t*Math.sin(f),o.push(u.x,u.y,u.z),h.x=e*Math.cos(v),h.y=e*Math.sin(v),d.subVectors(u,h).normalize(),c.push(d.x,d.y,d.z),l.push(m/r),l.push(p/n)}for(let p=1;p<=n;p++)for(let m=1;m<=r;m++){let v=(r+1)*p+m-1,f=(r+1)*(p-1)+m-1,g=(r+1)*(p-1)+m,y=(r+1)*p+m;s.push(v,f,y),s.push(f,g,y)}this.setIndex(s),this.setAttribute("position",new Ke(o,3)),this.setAttribute("normal",new Ke(c,3)),this.setAttribute("uv",new Ke(l,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radius,e.tube,e.radialSegments,e.tubularSegments,e.arc)}},So=class i extends gt{constructor(e=1,t=.4,n=64,r=8,a=2,s=3){super(),this.type="TorusKnotGeometry",this.parameters={radius:e,tube:t,tubularSegments:n,radialSegments:r,p:a,q:s},n=Math.floor(n),r=Math.floor(r);let o=[],c=[],l=[],h=[],u=new E,d=new E,p=new E,m=new E,v=new E,f=new E,g=new E;for(let x=0;x<=n;++x){let S=x/n*a*Math.PI*2;y(S,a,s,e,p),y(S+.01,a,s,e,m),f.subVectors(m,p),g.addVectors(m,p),v.crossVectors(f,g),g.crossVectors(v,f),v.normalize(),g.normalize();for(let R=0;R<=r;++R){let C=R/r*Math.PI*2,U=-t*Math.cos(C),k=t*Math.sin(C);u.x=p.x+(U*g.x+k*v.x),u.y=p.y+(U*g.y+k*v.y),u.z=p.z+(U*g.z+k*v.z),c.push(u.x,u.y,u.z),d.subVectors(u,p).normalize(),l.push(d.x,d.y,d.z),h.push(x/n),h.push(R/r)}}for(let x=1;x<=n;x++)for(let S=1;S<=r;S++){let R=(r+1)*(x-1)+(S-1),C=(r+1)*x+(S-1),U=(r+1)*x+S,k=(r+1)*(x-1)+S;o.push(R,C,k),o.push(C,U,k)}function y(x,S,R,C,U){let k=Math.cos(x),D=Math.sin(x),J=R/S*x,K=Math.cos(J);U.x=C*(2+K)*.5*k,U.y=C*(2+K)*D*.5,U.z=C*Math.sin(J)*.5}this.setIndex(o),this.setAttribute("position",new Ke(c,3)),this.setAttribute("normal",new Ke(l,3)),this.setAttribute("uv",new Ke(h,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radius,e.tube,e.tubularSegments,e.radialSegments,e.p,e.q)}},bo=class i extends gt{constructor(e=new Ka(new E(-1,-1,0),new E(-1,1,0),new E(1,1,0)),t=64,n=1,r=8,a=!1){super(),this.type="TubeGeometry",this.parameters={path:e,tubularSegments:t,radius:n,radialSegments:r,closed:a};let s=e.computeFrenetFrames(t,a);this.tangents=s.tangents,this.normals=s.normals,this.binormals=s.binormals;let o=new E,c=new E,l=new pe,h=new E,u=[],d=[],p=[],m=[];function v(f){h=e.getPointAt(f/t,h);let g=s.normals[f],y=s.binormals[f];for(let x=0;x<=r;x++){let S=x/r*Math.PI*2,R=Math.sin(S),C=-Math.cos(S);c.x=C*g.x+R*y.x,c.y=C*g.y+R*y.y,c.z=C*g.z+R*y.z,c.normalize(),d.push(c.x,c.y,c.z),o.x=h.x+n*c.x,o.y=h.y+n*c.y,o.z=h.z+n*c.z,u.push(o.x,o.y,o.z)}}(function(){for(let f=0;f<t;f++)v(f);v(a===!1?t:0),(function(){for(let f=0;f<=t;f++)for(let g=0;g<=r;g++)l.x=f/t,l.y=g/r,p.push(l.x,l.y)})(),(function(){for(let f=1;f<=t;f++)for(let g=1;g<=r;g++){let y=(r+1)*(f-1)+(g-1),x=(r+1)*f+(g-1),S=(r+1)*f+g,R=(r+1)*(f-1)+g;m.push(y,x,R),m.push(x,S,R)}})()})(),this.setIndex(m),this.setAttribute("position",new Ke(u,3)),this.setAttribute("normal",new Ke(d,3)),this.setAttribute("uv",new Ke(p,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}toJSON(){let e=super.toJSON();return e.path=this.parameters.path.toJSON(),e}static fromJSON(e){return new i(new fo[e.path.type]().fromJSON(e.path),e.tubularSegments,e.radius,e.radialSegments,e.closed)}},To=class extends gt{constructor(e=null){if(super(),this.type="WireframeGeometry",this.parameters={geometry:e},e!==null){let t=[],n=new Set,r=new E,a=new E;if(e.index!==null){let s=e.attributes.position,o=e.index,c=e.groups;c.length===0&&(c=[{start:0,count:o.count,materialIndex:0}]);for(let l=0,h=c.length;l<h;++l){let u=c[l],d=u.start;for(let p=d,m=d+u.count;p<m;p+=3)for(let v=0;v<3;v++){let f=o.getX(p+v),g=o.getX(p+(v+1)%3);r.fromBufferAttribute(s,f),a.fromBufferAttribute(s,g),mu(r,a,n)===!0&&(t.push(r.x,r.y,r.z),t.push(a.x,a.y,a.z))}}}else{let s=e.attributes.position;for(let o=0,c=s.count/3;o<c;o++)for(let l=0;l<3;l++){let h=3*o+l,u=3*o+(l+1)%3;r.fromBufferAttribute(s,h),a.fromBufferAttribute(s,u),mu(r,a,n)===!0&&(t.push(r.x,r.y,r.z),t.push(a.x,a.y,a.z))}}this.setAttribute("position",new Ke(t,3))}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}};function mu(i,e,t){let n=`${i.x},${i.y},${i.z}-${e.x},${e.y},${e.z}`,r=`${e.x},${e.y},${e.z}-${i.x},${i.y},${i.z}`;return t.has(n)!==!0&&t.has(r)!==!0&&(t.add(n),t.add(r),!0)}var Z0=Object.freeze({__proto__:null,BoxGeometry:jt,CapsuleGeometry:ao,CircleGeometry:Pi,ConeGeometry:so,CylinderGeometry:Mt,DodecahedronGeometry:oo,EdgesGeometry:lo,ExtrudeGeometry:go,IcosahedronGeometry:vo,LatheGeometry:ir,OctahedronGeometry:_o,PlaneGeometry:on,PolyhedronGeometry:nr,RingGeometry:yo,ShapeGeometry:xo,SphereGeometry:Vn,TetrahedronGeometry:Mo,TorusGeometry:Li,TorusKnotGeometry:So,TubeGeometry:bo,WireframeGeometry:To});var tt=class extends Ci{constructor(e){super(),this.isMeshStandardMaterial=!0,this.type="MeshStandardMaterial",this.defines={STANDARD:""},this.color=new Xe(16777215),this.roughness=1,this.metalness=0,this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.emissive=new Xe(0),this.emissiveIntensity=1,this.emissiveMap=null,this.bumpMap=null,this.bumpScale=1,this.normalMap=null,this.normalMapType=0,this.normalScale=new pe(1,1),this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.roughnessMap=null,this.metalnessMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new en,this.envMapIntensity=1,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.flatShading=!1,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.defines={STANDARD:""},this.color.copy(e.color),this.roughness=e.roughness,this.metalness=e.metalness,this.map=e.map,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.emissive.copy(e.emissive),this.emissiveMap=e.emissiveMap,this.emissiveIntensity=e.emissiveIntensity,this.bumpMap=e.bumpMap,this.bumpScale=e.bumpScale,this.normalMap=e.normalMap,this.normalMapType=e.normalMapType,this.normalScale.copy(e.normalScale),this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.roughnessMap=e.roughnessMap,this.metalnessMap=e.metalnessMap,this.alphaMap=e.alphaMap,this.envMap=e.envMap,this.envMapRotation.copy(e.envMapRotation),this.envMapIntensity=e.envMapIntensity,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.flatShading=e.flatShading,this.fog=e.fog,this}};var Eo=class extends Ci{constructor(e){super(),this.isMeshDepthMaterial=!0,this.type="MeshDepthMaterial",this.depthPacking=3200,this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.wireframe=!1,this.wireframeLinewidth=1,this.setValues(e)}copy(e){return super.copy(e),this.depthPacking=e.depthPacking,this.map=e.map,this.alphaMap=e.alphaMap,this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this}},wo=class extends Ci{constructor(e){super(),this.isMeshDistanceMaterial=!0,this.type="MeshDistanceMaterial",this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.setValues(e)}copy(e){return super.copy(e),this.map=e.map,this.alphaMap=e.alphaMap,this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this}};function qs(i,e){return i&&i.constructor!==e?typeof e.BYTES_PER_ELEMENT=="number"?new e(i):Array.prototype.slice.call(i):i}function Jp(i){return ArrayBuffer.isView(i)&&!(i instanceof DataView)}var br=class{constructor(e,t,n,r){this.parameterPositions=e,this._cachedIndex=0,this.resultBuffer=r!==void 0?r:new t.constructor(n),this.sampleValues=t,this.valueSize=n,this.settings=null,this.DefaultSettings_={}}evaluate(e){let t=this.parameterPositions,n=this._cachedIndex,r=t[n],a=t[n-1];n:{e:{let s;t:{i:if(!(e<r)){for(let o=n+2;;){if(r===void 0){if(e<a)break i;return n=t.length,this._cachedIndex=n,this.copySampleValue_(n-1)}if(n===o)break;if(a=r,r=t[++n],e<r)break e}s=t.length;break t}if(!(e>=a)){let o=t[1];e<o&&(n=2,a=o);for(let c=n-2;;){if(a===void 0)return this._cachedIndex=0,this.copySampleValue_(0);if(n===c)break;if(r=a,a=t[--n-1],e>=a)break e}s=n,n=0;break t}break n}for(;n<s;){let o=n+s>>>1;e<t[o]?s=o:n=o+1}if(r=t[n],a=t[n-1],a===void 0)return this._cachedIndex=0,this.copySampleValue_(0);if(r===void 0)return n=t.length,this._cachedIndex=n,this.copySampleValue_(n-1)}this._cachedIndex=n,this.intervalChanged_(n,a,r)}return this.interpolate_(n,a,e,r)}getSettings_(){return this.settings||this.DefaultSettings_}copySampleValue_(e){let t=this.resultBuffer,n=this.sampleValues,r=this.valueSize,a=e*r;for(let s=0;s!==r;++s)t[s]=n[a+s];return t}interpolate_(){throw new Error("call to abstract method")}intervalChanged_(){}},Ao=class extends br{constructor(e,t,n,r){super(e,t,n,r),this._weightPrev=-0,this._offsetPrev=-0,this._weightNext=-0,this._offsetNext=-0,this.DefaultSettings_={endingStart:ec,endingEnd:ec}}intervalChanged_(e,t,n){let r=this.parameterPositions,a=e-2,s=e+1,o=r[a],c=r[s];if(o===void 0)switch(this.getSettings_().endingStart){case tc:a=e,o=2*t-n;break;case nc:a=r.length-2,o=t+r[a]-r[a+1];break;default:a=e,o=n}if(c===void 0)switch(this.getSettings_().endingEnd){case tc:s=e,c=2*n-t;break;case nc:s=1,c=n+r[1]-r[0];break;default:s=e-1,c=t}let l=.5*(n-t),h=this.valueSize;this._weightPrev=l/(t-o),this._weightNext=l/(c-n),this._offsetPrev=a*h,this._offsetNext=s*h}interpolate_(e,t,n,r){let a=this.resultBuffer,s=this.sampleValues,o=this.valueSize,c=e*o,l=c-o,h=this._offsetPrev,u=this._offsetNext,d=this._weightPrev,p=this._weightNext,m=(n-t)/(r-t),v=m*m,f=v*m,g=-d*f+2*d*v-d*m,y=(1+d)*f+(-1.5-2*d)*v+(-.5+d)*m+1,x=(-1-p)*f+(1.5+p)*v+.5*m,S=p*f-p*v;for(let R=0;R!==o;++R)a[R]=g*s[h+R]+y*s[l+R]+x*s[c+R]+S*s[u+R];return a}},Ro=class extends br{constructor(e,t,n,r){super(e,t,n,r)}interpolate_(e,t,n,r){let a=this.resultBuffer,s=this.sampleValues,o=this.valueSize,c=e*o,l=c-o,h=(n-t)/(r-t),u=1-h;for(let d=0;d!==o;++d)a[d]=s[l+d]*u+s[c+d]*h;return a}},Co=class extends br{constructor(e,t,n,r){super(e,t,n,r)}interpolate_(e){return this.copySampleValue_(e-1)}},Rn=class{constructor(e,t,n,r){if(e===void 0)throw new Error("THREE.KeyframeTrack: track name is undefined");if(t===void 0||t.length===0)throw new Error("THREE.KeyframeTrack: no keyframes in track named "+e);this.name=e,this.times=qs(t,this.TimeBufferType),this.values=qs(n,this.ValueBufferType),this.setInterpolation(r||this.DefaultInterpolation)}static toJSON(e){let t=e.constructor,n;if(t.toJSON!==this.toJSON)n=t.toJSON(e);else{n={name:e.name,times:qs(e.times,Array),values:qs(e.values,Array)};let r=e.getInterpolation();r!==e.DefaultInterpolation&&(n.interpolation=r)}return n.type=e.ValueTypeName,n}InterpolantFactoryMethodDiscrete(e){return new Co(this.times,this.values,this.getValueSize(),e)}InterpolantFactoryMethodLinear(e){return new Ro(this.times,this.values,this.getValueSize(),e)}InterpolantFactoryMethodSmooth(e){return new Ao(this.times,this.values,this.getValueSize(),e)}setInterpolation(e){let t;switch(e){case Fa:t=this.InterpolantFactoryMethodDiscrete;break;case Js:t=this.InterpolantFactoryMethodLinear;break;case Ys:t=this.InterpolantFactoryMethodSmooth}if(t===void 0){let n="unsupported interpolation for "+this.ValueTypeName+" keyframe track named "+this.name;if(this.createInterpolant===void 0){if(e===this.DefaultInterpolation)throw new Error(n);this.setInterpolation(this.DefaultInterpolation)}return console.warn("THREE.KeyframeTrack:",n),this}return this.createInterpolant=t,this}getInterpolation(){switch(this.createInterpolant){case this.InterpolantFactoryMethodDiscrete:return Fa;case this.InterpolantFactoryMethodLinear:return Js;case this.InterpolantFactoryMethodSmooth:return Ys}}getValueSize(){return this.values.length/this.times.length}shift(e){if(e!==0){let t=this.times;for(let n=0,r=t.length;n!==r;++n)t[n]+=e}return this}scale(e){if(e!==1){let t=this.times;for(let n=0,r=t.length;n!==r;++n)t[n]*=e}return this}trim(e,t){let n=this.times,r=n.length,a=0,s=r-1;for(;a!==r&&n[a]<e;)++a;for(;s!==-1&&n[s]>t;)--s;if(++s,a!==0||s!==r){a>=s&&(s=Math.max(s,1),a=s-1);let o=this.getValueSize();this.times=n.slice(a,s),this.values=this.values.slice(a*o,s*o)}return this}validate(){let e=!0,t=this.getValueSize();t-Math.floor(t)!==0&&(console.error("THREE.KeyframeTrack: Invalid value size in track.",this),e=!1);let n=this.times,r=this.values,a=n.length;a===0&&(console.error("THREE.KeyframeTrack: Track is empty.",this),e=!1);let s=null;for(let o=0;o!==a;o++){let c=n[o];if(typeof c=="number"&&isNaN(c)){console.error("THREE.KeyframeTrack: Time is not a valid number.",this,o,c),e=!1;break}if(s!==null&&s>c){console.error("THREE.KeyframeTrack: Out of order keys.",this,o,c,s),e=!1;break}s=c}if(r!==void 0&&Jp(r))for(let o=0,c=r.length;o!==c;++o){let l=r[o];if(isNaN(l)){console.error("THREE.KeyframeTrack: Value is not a valid number.",this,o,l),e=!1;break}}return e}optimize(){let e=this.times.slice(),t=this.values.slice(),n=this.getValueSize(),r=this.getInterpolation()===Ys,a=e.length-1,s=1;for(let o=1;o<a;++o){let c=!1,l=e[o];if(l!==e[o+1]&&(o!==1||l!==e[0]))if(r)c=!0;else{let h=o*n,u=h-n,d=h+n;for(let p=0;p!==n;++p){let m=t[h+p];if(m!==t[u+p]||m!==t[d+p]){c=!0;break}}}if(c){if(o!==s){e[s]=e[o];let h=o*n,u=s*n;for(let d=0;d!==n;++d)t[u+d]=t[h+d]}++s}}if(a>0){e[s]=e[a];for(let o=a*n,c=s*n,l=0;l!==n;++l)t[c+l]=t[o+l];++s}return s!==e.length?(this.times=e.slice(0,s),this.values=t.slice(0,s*n)):(this.times=e,this.values=t),this}clone(){let e=this.times.slice(),t=this.values.slice(),n=new this.constructor(this.name,e,t);return n.createInterpolant=this.createInterpolant,n}};Rn.prototype.ValueTypeName="",Rn.prototype.TimeBufferType=Float32Array,Rn.prototype.ValueBufferType=Float32Array,Rn.prototype.DefaultInterpolation=Js;var Ji=class extends Rn{constructor(e,t,n){super(e,t,n)}};Ji.prototype.ValueTypeName="bool",Ji.prototype.ValueBufferType=Array,Ji.prototype.DefaultInterpolation=Fa,Ji.prototype.InterpolantFactoryMethodLinear=void 0,Ji.prototype.InterpolantFactoryMethodSmooth=void 0;var Io=class extends Rn{constructor(e,t,n,r){super(e,t,n,r)}};Io.prototype.ValueTypeName="color";var Po=class extends Rn{constructor(e,t,n,r){super(e,t,n,r)}};Po.prototype.ValueTypeName="number";var Lo=class extends br{constructor(e,t,n,r){super(e,t,n,r)}interpolate_(e,t,n,r){let a=this.resultBuffer,s=this.sampleValues,o=this.valueSize,c=(n-t)/(r-t),l=e*o;for(let h=l+o;l!==h;l+=4)Nt.slerpFlat(a,0,s,l-o,s,l,c);return a}},rs=class extends Rn{constructor(e,t,n,r){super(e,t,n,r)}InterpolantFactoryMethodLinear(e){return new Lo(this.times,this.values,this.getValueSize(),e)}};rs.prototype.ValueTypeName="quaternion",rs.prototype.InterpolantFactoryMethodSmooth=void 0;var Ki=class extends Rn{constructor(e,t,n){super(e,t,n)}};Ki.prototype.ValueTypeName="string",Ki.prototype.ValueBufferType=Array,Ki.prototype.DefaultInterpolation=Fa,Ki.prototype.InterpolantFactoryMethodLinear=void 0,Ki.prototype.InterpolantFactoryMethodSmooth=void 0;var Do=class extends Rn{constructor(e,t,n,r){super(e,t,n,r)}};Do.prototype.ValueTypeName="vector";var Uo=class{constructor(e,t,n){let r=this,a,s=!1,o=0,c=0,l=[];this.onStart=void 0,this.onLoad=e,this.onProgress=t,this.onError=n,this.abortController=new AbortController,this.itemStart=function(h){c++,s===!1&&r.onStart!==void 0&&r.onStart(h,o,c),s=!0},this.itemEnd=function(h){o++,r.onProgress!==void 0&&r.onProgress(h,o,c),o===c&&(s=!1,r.onLoad!==void 0&&r.onLoad())},this.itemError=function(h){r.onError!==void 0&&r.onError(h)},this.resolveURL=function(h){return a?a(h):h},this.setURLModifier=function(h){return a=h,this},this.addHandler=function(h,u){return l.push(h,u),this},this.removeHandler=function(h){let u=l.indexOf(h);return u!==-1&&l.splice(u,2),this},this.getHandler=function(h){for(let u=0,d=l.length;u<d;u+=2){let p=l[u],m=l[u+1];if(p.global&&(p.lastIndex=0),p.test(h))return m}return null},this.abort=function(){return this.abortController.abort(),this.abortController=new AbortController,this}}},vd=new Uo,No=class{constructor(e){this.manager=e!==void 0?e:vd,this.crossOrigin="anonymous",this.withCredentials=!1,this.path="",this.resourcePath="",this.requestHeader={}}load(){}loadAsync(e,t){let n=this;return new Promise(function(r,a){n.load(e,r,t,a)})}parse(){}setCrossOrigin(e){return this.crossOrigin=e,this}setWithCredentials(e){return this.withCredentials=e,this}setPath(e){return this.path=e,this}setResourcePath(e){return this.resourcePath=e,this}setRequestHeader(e){return this.requestHeader=e,this}abort(){return this}};No.DEFAULT_MATERIAL_NAME="__DEFAULT";var as=class extends Qt{constructor(e,t=1){super(),this.isLight=!0,this.type="Light",this.color=new Xe(e),this.intensity=t}dispose(){}copy(e,t){return super.copy(e,t),this.color.copy(e.color),this.intensity=e.intensity,this}toJSON(e){let t=super.toJSON(e);return t.object.color=this.color.getHex(),t.object.intensity=this.intensity,this.groundColor!==void 0&&(t.object.groundColor=this.groundColor.getHex()),this.distance!==void 0&&(t.object.distance=this.distance),this.angle!==void 0&&(t.object.angle=this.angle),this.decay!==void 0&&(t.object.decay=this.decay),this.penumbra!==void 0&&(t.object.penumbra=this.penumbra),this.shadow!==void 0&&(t.object.shadow=this.shadow.toJSON()),this.target!==void 0&&(t.object.target=this.target.uuid),t}},ss=class extends as{constructor(e,t,n){super(e,n),this.isHemisphereLight=!0,this.type="HemisphereLight",this.position.copy(Qt.DEFAULT_UP),this.updateMatrix(),this.groundColor=new Xe(t)}copy(e,t){return super.copy(e,t),this.groundColor.copy(e.groundColor),this}},$l=new We,gu=new E,vu=new E,hc=class{constructor(e){this.camera=e,this.intensity=1,this.bias=0,this.normalBias=0,this.radius=1,this.blurSamples=8,this.mapSize=new pe(512,512),this.mapType=hi,this.map=null,this.mapPass=null,this.matrix=new We,this.autoUpdate=!0,this.needsUpdate=!1,this._frustum=new er,this._frameExtents=new pe(1,1),this._viewportCount=1,this._viewports=[new Tt(0,0,1,1)]}getViewportCount(){return this._viewportCount}getFrustum(){return this._frustum}updateMatrices(e){let t=this.camera,n=this.matrix;gu.setFromMatrixPosition(e.matrixWorld),t.position.copy(gu),vu.setFromMatrixPosition(e.target.matrixWorld),t.lookAt(vu),t.updateMatrixWorld(),$l.multiplyMatrices(t.projectionMatrix,t.matrixWorldInverse),this._frustum.setFromProjectionMatrix($l,t.coordinateSystem,t.reversedDepth),t.reversedDepth?n.set(.5,0,0,.5,0,.5,0,.5,0,0,1,0,0,0,0,1):n.set(.5,0,0,.5,0,.5,0,.5,0,0,.5,.5,0,0,0,1),n.multiply($l)}getViewport(e){return this._viewports[e]}getFrameExtents(){return this._frameExtents}dispose(){this.map&&this.map.dispose(),this.mapPass&&this.mapPass.dispose()}copy(e){return this.camera=e.camera.clone(),this.intensity=e.intensity,this.bias=e.bias,this.radius=e.radius,this.autoUpdate=e.autoUpdate,this.needsUpdate=e.needsUpdate,this.normalBias=e.normalBias,this.blurSamples=e.blurSamples,this.mapSize.copy(e.mapSize),this}clone(){return new this.constructor().copy(this)}toJSON(){let e={};return this.intensity!==1&&(e.intensity=this.intensity),this.bias!==0&&(e.bias=this.bias),this.normalBias!==0&&(e.normalBias=this.normalBias),this.radius!==1&&(e.radius=this.radius),this.mapSize.x===512&&this.mapSize.y===512||(e.mapSize=this.mapSize.toArray()),e.camera=this.camera.toJSON(!1).object,delete e.camera.matrix,e}};var J0=new We,K0=new E,$0=new E;var Tr=class extends ra{constructor(e=-1,t=1,n=1,r=-1,a=.1,s=2e3){super(),this.isOrthographicCamera=!0,this.type="OrthographicCamera",this.zoom=1,this.view=null,this.left=e,this.right=t,this.top=n,this.bottom=r,this.near=a,this.far=s,this.updateProjectionMatrix()}copy(e,t){return super.copy(e,t),this.left=e.left,this.right=e.right,this.top=e.top,this.bottom=e.bottom,this.near=e.near,this.far=e.far,this.zoom=e.zoom,this.view=e.view===null?null:Object.assign({},e.view),this}setViewOffset(e,t,n,r,a,s){this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=e,this.view.fullHeight=t,this.view.offsetX=n,this.view.offsetY=r,this.view.width=a,this.view.height=s,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){let e=(this.right-this.left)/(2*this.zoom),t=(this.top-this.bottom)/(2*this.zoom),n=(this.right+this.left)/2,r=(this.top+this.bottom)/2,a=n-e,s=n+e,o=r+t,c=r-t;if(this.view!==null&&this.view.enabled){let l=(this.right-this.left)/this.view.fullWidth/this.zoom,h=(this.top-this.bottom)/this.view.fullHeight/this.zoom;a+=l*this.view.offsetX,s=a+l*this.view.width,o-=h*this.view.offsetY,c=o-h*this.view.height}this.projectionMatrix.makeOrthographic(a,s,o,c,this.near,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(e){let t=super.toJSON(e);return t.object.zoom=this.zoom,t.object.left=this.left,t.object.right=this.right,t.object.top=this.top,t.object.bottom=this.bottom,t.object.near=this.near,t.object.far=this.far,this.view!==null&&(t.object.view=Object.assign({},this.view)),t}},uc=class extends hc{constructor(){super(new Tr(-5,5,5,-5,.5,500)),this.isDirectionalLightShadow=!0}},la=class extends as{constructor(e,t){super(e,t),this.isDirectionalLight=!0,this.type="DirectionalLight",this.position.copy(Qt.DEFAULT_UP),this.updateMatrix(),this.target=new Qt,this.shadow=new uc}dispose(){this.shadow.dispose()}copy(e){return super.copy(e),this.target=e.target.clone(),this.shadow=e.shadow.clone(),this}};var Q0=new We,eg=new We,tg=new We;var Fo=class extends sn{constructor(e=[]){super(),this.isArrayCamera=!0,this.isMultiViewCamera=!1,this.cameras=e}};var ng=new E,ig=new Nt,rg=new E,ag=new E,sg=new E;var og=new E,lg=new Nt,cg=new E,hg=new E;var ih="\\[\\]\\.:\\/",Kp=new RegExp("["+ih+"]","g"),Ql="[^"+ih+"]",$p="[^"+ih.replace("\\.","")+"]",Qp=new RegExp("^"+/((?:WC+[\/:])*)/.source.replace("WC",Ql)+/(WCOD+)?/.source.replace("WCOD",$p)+/(?:\.(WC+)(?:\[(.+)\])?)?/.source.replace("WC",Ql)+/\.(WC+)(?:\[(.+)\])?/.source.replace("WC",Ql)+"$"),ef=["material","materials","bones","map"],bt=class i{constructor(e,t,n){this.path=t,this.parsedPath=n||i.parseTrackName(t),this.node=i.findNode(e,this.parsedPath.nodeName),this.rootNode=e,this.getValue=this._getValue_unbound,this.setValue=this._setValue_unbound}static create(e,t,n){return e&&e.isAnimationObjectGroup?new i.Composite(e,t,n):new i(e,t,n)}static sanitizeNodeName(e){return e.replace(/\s/g,"_").replace(Kp,"")}static parseTrackName(e){let t=Qp.exec(e);if(t===null)throw new Error("PropertyBinding: Cannot parse trackName: "+e);let n={nodeName:t[2],objectName:t[3],objectIndex:t[4],propertyName:t[5],propertyIndex:t[6]},r=n.nodeName&&n.nodeName.lastIndexOf(".");if(r!==void 0&&r!==-1){let a=n.nodeName.substring(r+1);ef.indexOf(a)!==-1&&(n.nodeName=n.nodeName.substring(0,r),n.objectName=a)}if(n.propertyName===null||n.propertyName.length===0)throw new Error("PropertyBinding: can not parse propertyName from trackName: "+e);return n}static findNode(e,t){if(t===void 0||t===""||t==="."||t===-1||t===e.name||t===e.uuid)return e;if(e.skeleton){let n=e.skeleton.getBoneByName(t);if(n!==void 0)return n}if(e.children){let n=function(a){for(let s=0;s<a.length;s++){let o=a[s];if(o.name===t||o.uuid===t)return o;let c=n(o.children);if(c)return c}return null},r=n(e.children);if(r)return r}return null}_getValue_unavailable(){}_setValue_unavailable(){}_getValue_direct(e,t){e[t]=this.targetObject[this.propertyName]}_getValue_array(e,t){let n=this.resolvedProperty;for(let r=0,a=n.length;r!==a;++r)e[t++]=n[r]}_getValue_arrayElement(e,t){e[t]=this.resolvedProperty[this.propertyIndex]}_getValue_toArray(e,t){this.resolvedProperty.toArray(e,t)}_setValue_direct(e,t){this.targetObject[this.propertyName]=e[t]}_setValue_direct_setNeedsUpdate(e,t){this.targetObject[this.propertyName]=e[t],this.targetObject.needsUpdate=!0}_setValue_direct_setMatrixWorldNeedsUpdate(e,t){this.targetObject[this.propertyName]=e[t],this.targetObject.matrixWorldNeedsUpdate=!0}_setValue_array(e,t){let n=this.resolvedProperty;for(let r=0,a=n.length;r!==a;++r)n[r]=e[t++]}_setValue_array_setNeedsUpdate(e,t){let n=this.resolvedProperty;for(let r=0,a=n.length;r!==a;++r)n[r]=e[t++];this.targetObject.needsUpdate=!0}_setValue_array_setMatrixWorldNeedsUpdate(e,t){let n=this.resolvedProperty;for(let r=0,a=n.length;r!==a;++r)n[r]=e[t++];this.targetObject.matrixWorldNeedsUpdate=!0}_setValue_arrayElement(e,t){this.resolvedProperty[this.propertyIndex]=e[t]}_setValue_arrayElement_setNeedsUpdate(e,t){this.resolvedProperty[this.propertyIndex]=e[t],this.targetObject.needsUpdate=!0}_setValue_arrayElement_setMatrixWorldNeedsUpdate(e,t){this.resolvedProperty[this.propertyIndex]=e[t],this.targetObject.matrixWorldNeedsUpdate=!0}_setValue_fromArray(e,t){this.resolvedProperty.fromArray(e,t)}_setValue_fromArray_setNeedsUpdate(e,t){this.resolvedProperty.fromArray(e,t),this.targetObject.needsUpdate=!0}_setValue_fromArray_setMatrixWorldNeedsUpdate(e,t){this.resolvedProperty.fromArray(e,t),this.targetObject.matrixWorldNeedsUpdate=!0}_getValue_unbound(e,t){this.bind(),this.getValue(e,t)}_setValue_unbound(e,t){this.bind(),this.setValue(e,t)}bind(){let e=this.node,t=this.parsedPath,n=t.objectName,r=t.propertyName,a=t.propertyIndex;if(e||(e=i.findNode(this.rootNode,t.nodeName),this.node=e),this.getValue=this._getValue_unavailable,this.setValue=this._setValue_unavailable,!e)return void console.warn("THREE.PropertyBinding: No target node found for track: "+this.path+".");if(n){let l=t.objectIndex;switch(n){case"materials":if(!e.material)return void console.error("THREE.PropertyBinding: Can not bind to material as node does not have a material.",this);if(!e.material.materials)return void console.error("THREE.PropertyBinding: Can not bind to material.materials as node.material does not have a materials array.",this);e=e.material.materials;break;case"bones":if(!e.skeleton)return void console.error("THREE.PropertyBinding: Can not bind to bones as node does not have a skeleton.",this);e=e.skeleton.bones;for(let h=0;h<e.length;h++)if(e[h].name===l){l=h;break}break;case"map":if("map"in e){e=e.map;break}if(!e.material)return void console.error("THREE.PropertyBinding: Can not bind to material as node does not have a material.",this);if(!e.material.map)return void console.error("THREE.PropertyBinding: Can not bind to material.map as node.material does not have a map.",this);e=e.material.map;break;default:if(e[n]===void 0)return void console.error("THREE.PropertyBinding: Can not bind to objectName of node undefined.",this);e=e[n]}if(l!==void 0){if(e[l]===void 0)return void console.error("THREE.PropertyBinding: Trying to bind to objectIndex of objectName, but is undefined.",this,e);e=e[l]}}let s=e[r];if(s===void 0){let l=t.nodeName;return void console.error("THREE.PropertyBinding: Trying to update property for track: "+l+"."+r+" but it wasn't found.",e)}let o=this.Versioning.None;this.targetObject=e,e.isMaterial===!0?o=this.Versioning.NeedsUpdate:e.isObject3D===!0&&(o=this.Versioning.MatrixWorldNeedsUpdate);let c=this.BindingType.Direct;if(a!==void 0){if(r==="morphTargetInfluences"){if(!e.geometry)return void console.error("THREE.PropertyBinding: Can not bind to morphTargetInfluences because node does not have a geometry.",this);if(!e.geometry.morphAttributes)return void console.error("THREE.PropertyBinding: Can not bind to morphTargetInfluences because node does not have a geometry.morphAttributes.",this);e.morphTargetDictionary[a]!==void 0&&(a=e.morphTargetDictionary[a])}c=this.BindingType.ArrayElement,this.resolvedProperty=s,this.propertyIndex=a}else s.fromArray!==void 0&&s.toArray!==void 0?(c=this.BindingType.HasFromToArray,this.resolvedProperty=s):Array.isArray(s)?(c=this.BindingType.EntireArray,this.resolvedProperty=s):this.propertyName=r;this.getValue=this.GetterByBindingType[c],this.setValue=this.SetterByBindingTypeAndVersioning[c][o]}unbind(){this.node=null,this.getValue=this._getValue_unbound,this.setValue=this._setValue_unbound}};bt.Composite=class{constructor(i,e,t){let n=t||bt.parseTrackName(e);this._targetGroup=i,this._bindings=i.subscribe_(e,n)}getValue(i,e){this.bind();let t=this._targetGroup.nCachedObjects_,n=this._bindings[t];n!==void 0&&n.getValue(i,e)}setValue(i,e){let t=this._bindings;for(let n=this._targetGroup.nCachedObjects_,r=t.length;n!==r;++n)t[n].setValue(i,e)}bind(){let i=this._bindings;for(let e=this._targetGroup.nCachedObjects_,t=i.length;e!==t;++e)i[e].bind()}unbind(){let i=this._bindings;for(let e=this._targetGroup.nCachedObjects_,t=i.length;e!==t;++e)i[e].unbind()}},bt.prototype.BindingType={Direct:0,EntireArray:1,ArrayElement:2,HasFromToArray:3},bt.prototype.Versioning={None:0,NeedsUpdate:1,MatrixWorldNeedsUpdate:2},bt.prototype.GetterByBindingType=[bt.prototype._getValue_direct,bt.prototype._getValue_array,bt.prototype._getValue_arrayElement,bt.prototype._getValue_toArray],bt.prototype.SetterByBindingTypeAndVersioning=[[bt.prototype._setValue_direct,bt.prototype._setValue_direct_setNeedsUpdate,bt.prototype._setValue_direct_setMatrixWorldNeedsUpdate],[bt.prototype._setValue_array,bt.prototype._setValue_array_setNeedsUpdate,bt.prototype._setValue_array_setMatrixWorldNeedsUpdate],[bt.prototype._setValue_arrayElement,bt.prototype._setValue_arrayElement_setNeedsUpdate,bt.prototype._setValue_arrayElement_setMatrixWorldNeedsUpdate],[bt.prototype._setValue_fromArray,bt.prototype._setValue_fromArray_setNeedsUpdate,bt.prototype._setValue_fromArray_setMatrixWorldNeedsUpdate]];var ug=new Float32Array(1);var dg=new We;var pg=new pe;var fg=new E,mg=new E,gg=new E,vg=new E,_g=new E,yg=new E,xg=new E;var Mg=new E;var Sg=new E,bg=new We,Tg=new We;var Eg=new E,wg=new Xe,Ag=new Xe;var Rg=new E,Cg=new E,Ig=new E;var Pg=new E,Lg=new ra;var Dg=new Nn;var Ug=new E;function rh(i,e,t,n){let r=(function(a){switch(a){case hi:case vc:return{byteLength:1,components:1};case ua:case _c:case da:return{byteLength:2,components:1};case Zo:case Jo:return{byteLength:2,components:4};case Rr:case Yo:case jn:return{byteLength:4,components:1};case yc:case xc:return{byteLength:4,components:3}}throw new Error(`Unknown texture type ${a}.`)})(n);switch(t){case 1021:return i*e;case Ko:case $o:return i*e/r.components*r.byteLength;case 1030:case 1031:return i*e*2/r.components*r.byteLength;case 1022:return i*e*3/r.components*r.byteLength;case qn:case 1033:return i*e*4/r.components*r.byteLength;case 33776:case 33777:return Math.floor((i+3)/4)*Math.floor((e+3)/4)*8;case 33778:case 33779:return Math.floor((i+3)/4)*Math.floor((e+3)/4)*16;case 35841:case 35843:return Math.max(i,16)*Math.max(e,8)/4;case 35840:case 35842:return Math.max(i,8)*Math.max(e,8)/2;case 36196:case 37492:return Math.floor((i+3)/4)*Math.floor((e+3)/4)*8;case 37496:case 37808:return Math.floor((i+3)/4)*Math.floor((e+3)/4)*16;case 37809:return Math.floor((i+4)/5)*Math.floor((e+3)/4)*16;case 37810:return Math.floor((i+4)/5)*Math.floor((e+4)/5)*16;case 37811:return Math.floor((i+5)/6)*Math.floor((e+4)/5)*16;case 37812:return Math.floor((i+5)/6)*Math.floor((e+5)/6)*16;case 37813:return Math.floor((i+7)/8)*Math.floor((e+4)/5)*16;case 37814:return Math.floor((i+7)/8)*Math.floor((e+5)/6)*16;case 37815:return Math.floor((i+7)/8)*Math.floor((e+7)/8)*16;case 37816:return Math.floor((i+9)/10)*Math.floor((e+4)/5)*16;case 37817:return Math.floor((i+9)/10)*Math.floor((e+5)/6)*16;case 37818:return Math.floor((i+9)/10)*Math.floor((e+7)/8)*16;case 37819:return Math.floor((i+9)/10)*Math.floor((e+9)/10)*16;case 37820:return Math.floor((i+11)/12)*Math.floor((e+9)/10)*16;case 37821:return Math.floor((i+11)/12)*Math.floor((e+11)/12)*16;case 36492:case 36494:case 36495:return Math.ceil(i/4)*Math.ceil(e/4)*16;case 36283:case 36284:return Math.ceil(i/4)*Math.ceil(e/4)*8;case 36285:case 36286:return Math.ceil(i/4)*Math.ceil(e/4)*16}throw new Error(`Unable to determine texture byte length for ${t} format.`)}typeof __THREE_DEVTOOLS__!="undefined"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("register",{detail:{revision:"180"}})),typeof window!="undefined"&&(window.__THREE__?console.warn("WARNING: Multiple instances of Three.js being imported."):window.__THREE__="180");/**
 * @license
 * Copyright 2010-2025 Three.js Authors
 * SPDX-License-Identifier: MIT
 */function Hd(){let i=null,e=!1,t=null,n=null;function r(a,s){t(a,s),n=i.requestAnimationFrame(r)}return{start:function(){e!==!0&&t!==null&&(n=i.requestAnimationFrame(r),e=!0)},stop:function(){i.cancelAnimationFrame(n),e=!1},setAnimationLoop:function(a){t=a},setContext:function(a){i=a}}}function nf(i){let e=new WeakMap;return{get:function(t){return t.isInterleavedBufferAttribute&&(t=t.data),e.get(t)},remove:function(t){t.isInterleavedBufferAttribute&&(t=t.data);let n=e.get(t);n&&(i.deleteBuffer(n.buffer),e.delete(t))},update:function(t,n){if(t.isInterleavedBufferAttribute&&(t=t.data),t.isGLBufferAttribute){let a=e.get(t);return void((!a||a.version<t.version)&&e.set(t,{buffer:t.buffer,type:t.type,bytesPerElement:t.elementSize,version:t.version}))}let r=e.get(t);if(r===void 0)e.set(t,(function(a,s){let o=a.array,c=a.usage,l=o.byteLength,h=i.createBuffer(),u;if(i.bindBuffer(s,h),i.bufferData(s,o,c),a.onUploadCallback(),o instanceof Float32Array)u=i.FLOAT;else if(typeof Float16Array!="undefined"&&o instanceof Float16Array)u=i.HALF_FLOAT;else if(o instanceof Uint16Array)u=a.isFloat16BufferAttribute?i.HALF_FLOAT:i.UNSIGNED_SHORT;else if(o instanceof Int16Array)u=i.SHORT;else if(o instanceof Uint32Array)u=i.UNSIGNED_INT;else if(o instanceof Int32Array)u=i.INT;else if(o instanceof Int8Array)u=i.BYTE;else if(o instanceof Uint8Array)u=i.UNSIGNED_BYTE;else{if(!(o instanceof Uint8ClampedArray))throw new Error("THREE.WebGLAttributes: Unsupported buffer data format: "+o);u=i.UNSIGNED_BYTE}return{buffer:h,type:u,bytesPerElement:o.BYTES_PER_ELEMENT,version:a.version,size:l}})(t,n));else if(r.version<t.version){if(r.size!==t.array.byteLength)throw new Error("THREE.WebGLAttributes: The size of the buffer attribute's array buffer does not match the original size. Resizing buffer attributes is not supported.");(function(a,s,o){let c=s.array,l=s.updateRanges;if(i.bindBuffer(o,a),l.length===0)i.bufferSubData(o,0,c);else{l.sort((u,d)=>u.start-d.start);let h=0;for(let u=1;u<l.length;u++){let d=l[h],p=l[u];p.start<=d.start+d.count+1?d.count=Math.max(d.count,p.start+p.count-d.start):(++h,l[h]=p)}l.length=h+1;for(let u=0,d=l.length;u<d;u++){let p=l[u];i.bufferSubData(o,p.start*c.BYTES_PER_ELEMENT,c,p.start,p.count)}s.clearUpdateRanges()}s.onUploadCallback()})(r.buffer,t,n),r.version=t.version}}}}var nt={alphahash_fragment:`#ifdef USE_ALPHAHASH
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
}`},we={common:{diffuse:{value:new Xe(16777215)},opacity:{value:1},map:{value:null},mapTransform:{value:new et},alphaMap:{value:null},alphaMapTransform:{value:new et},alphaTest:{value:0}},specularmap:{specularMap:{value:null},specularMapTransform:{value:new et}},envmap:{envMap:{value:null},envMapRotation:{value:new et},flipEnvMap:{value:-1},reflectivity:{value:1},ior:{value:1.5},refractionRatio:{value:.98}},aomap:{aoMap:{value:null},aoMapIntensity:{value:1},aoMapTransform:{value:new et}},lightmap:{lightMap:{value:null},lightMapIntensity:{value:1},lightMapTransform:{value:new et}},bumpmap:{bumpMap:{value:null},bumpMapTransform:{value:new et},bumpScale:{value:1}},normalmap:{normalMap:{value:null},normalMapTransform:{value:new et},normalScale:{value:new pe(1,1)}},displacementmap:{displacementMap:{value:null},displacementMapTransform:{value:new et},displacementScale:{value:1},displacementBias:{value:0}},emissivemap:{emissiveMap:{value:null},emissiveMapTransform:{value:new et}},metalnessmap:{metalnessMap:{value:null},metalnessMapTransform:{value:new et}},roughnessmap:{roughnessMap:{value:null},roughnessMapTransform:{value:new et}},gradientmap:{gradientMap:{value:null}},fog:{fogDensity:{value:25e-5},fogNear:{value:1},fogFar:{value:2e3},fogColor:{value:new Xe(16777215)}},lights:{ambientLightColor:{value:[]},lightProbe:{value:[]},directionalLights:{value:[],properties:{direction:{},color:{}}},directionalLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},directionalShadowMap:{value:[]},directionalShadowMatrix:{value:[]},spotLights:{value:[],properties:{color:{},position:{},direction:{},distance:{},coneCos:{},penumbraCos:{},decay:{}}},spotLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},spotLightMap:{value:[]},spotShadowMap:{value:[]},spotLightMatrix:{value:[]},pointLights:{value:[],properties:{color:{},position:{},decay:{},distance:{}}},pointLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{},shadowCameraNear:{},shadowCameraFar:{}}},pointShadowMap:{value:[]},pointShadowMatrix:{value:[]},hemisphereLights:{value:[],properties:{direction:{},skyColor:{},groundColor:{}}},rectAreaLights:{value:[],properties:{color:{},position:{},width:{},height:{}}},ltc_1:{value:null},ltc_2:{value:null}},points:{diffuse:{value:new Xe(16777215)},opacity:{value:1},size:{value:1},scale:{value:1},map:{value:null},alphaMap:{value:null},alphaMapTransform:{value:new et},alphaTest:{value:0},uvTransform:{value:new et}},sprite:{diffuse:{value:new Xe(16777215)},opacity:{value:1},center:{value:new pe(.5,.5)},rotation:{value:0},map:{value:null},mapTransform:{value:new et},alphaMap:{value:null},alphaMapTransform:{value:new et},alphaTest:{value:0}}},ui={basic:{uniforms:ln([we.common,we.specularmap,we.envmap,we.aomap,we.lightmap,we.fog]),vertexShader:nt.meshbasic_vert,fragmentShader:nt.meshbasic_frag},lambert:{uniforms:ln([we.common,we.specularmap,we.envmap,we.aomap,we.lightmap,we.emissivemap,we.bumpmap,we.normalmap,we.displacementmap,we.fog,we.lights,{emissive:{value:new Xe(0)}}]),vertexShader:nt.meshlambert_vert,fragmentShader:nt.meshlambert_frag},phong:{uniforms:ln([we.common,we.specularmap,we.envmap,we.aomap,we.lightmap,we.emissivemap,we.bumpmap,we.normalmap,we.displacementmap,we.fog,we.lights,{emissive:{value:new Xe(0)},specular:{value:new Xe(1118481)},shininess:{value:30}}]),vertexShader:nt.meshphong_vert,fragmentShader:nt.meshphong_frag},standard:{uniforms:ln([we.common,we.envmap,we.aomap,we.lightmap,we.emissivemap,we.bumpmap,we.normalmap,we.displacementmap,we.roughnessmap,we.metalnessmap,we.fog,we.lights,{emissive:{value:new Xe(0)},roughness:{value:1},metalness:{value:0},envMapIntensity:{value:1}}]),vertexShader:nt.meshphysical_vert,fragmentShader:nt.meshphysical_frag},toon:{uniforms:ln([we.common,we.aomap,we.lightmap,we.emissivemap,we.bumpmap,we.normalmap,we.displacementmap,we.gradientmap,we.fog,we.lights,{emissive:{value:new Xe(0)}}]),vertexShader:nt.meshtoon_vert,fragmentShader:nt.meshtoon_frag},matcap:{uniforms:ln([we.common,we.bumpmap,we.normalmap,we.displacementmap,we.fog,{matcap:{value:null}}]),vertexShader:nt.meshmatcap_vert,fragmentShader:nt.meshmatcap_frag},points:{uniforms:ln([we.points,we.fog]),vertexShader:nt.points_vert,fragmentShader:nt.points_frag},dashed:{uniforms:ln([we.common,we.fog,{scale:{value:1},dashSize:{value:1},totalSize:{value:2}}]),vertexShader:nt.linedashed_vert,fragmentShader:nt.linedashed_frag},depth:{uniforms:ln([we.common,we.displacementmap]),vertexShader:nt.depth_vert,fragmentShader:nt.depth_frag},normal:{uniforms:ln([we.common,we.bumpmap,we.normalmap,we.displacementmap,{opacity:{value:1}}]),vertexShader:nt.meshnormal_vert,fragmentShader:nt.meshnormal_frag},sprite:{uniforms:ln([we.sprite,we.fog]),vertexShader:nt.sprite_vert,fragmentShader:nt.sprite_frag},background:{uniforms:{uvTransform:{value:new et},t2D:{value:null},backgroundIntensity:{value:1}},vertexShader:nt.background_vert,fragmentShader:nt.background_frag},backgroundCube:{uniforms:{envMap:{value:null},flipEnvMap:{value:-1},backgroundBlurriness:{value:0},backgroundIntensity:{value:1},backgroundRotation:{value:new et}},vertexShader:nt.backgroundCube_vert,fragmentShader:nt.backgroundCube_frag},cube:{uniforms:{tCube:{value:null},tFlip:{value:-1},opacity:{value:1}},vertexShader:nt.cube_vert,fragmentShader:nt.cube_frag},equirect:{uniforms:{tEquirect:{value:null}},vertexShader:nt.equirect_vert,fragmentShader:nt.equirect_frag},distanceRGBA:{uniforms:ln([we.common,we.displacementmap,{referencePosition:{value:new E},nearDistance:{value:1},farDistance:{value:1e3}}]),vertexShader:nt.distanceRGBA_vert,fragmentShader:nt.distanceRGBA_frag},shadow:{uniforms:ln([we.lights,we.fog,{color:{value:new Xe(0)},opacity:{value:1}}]),vertexShader:nt.shadow_vert,fragmentShader:nt.shadow_frag}};ui.physical={uniforms:ln([ui.standard.uniforms,{clearcoat:{value:0},clearcoatMap:{value:null},clearcoatMapTransform:{value:new et},clearcoatNormalMap:{value:null},clearcoatNormalMapTransform:{value:new et},clearcoatNormalScale:{value:new pe(1,1)},clearcoatRoughness:{value:0},clearcoatRoughnessMap:{value:null},clearcoatRoughnessMapTransform:{value:new et},dispersion:{value:0},iridescence:{value:0},iridescenceMap:{value:null},iridescenceMapTransform:{value:new et},iridescenceIOR:{value:1.3},iridescenceThicknessMinimum:{value:100},iridescenceThicknessMaximum:{value:400},iridescenceThicknessMap:{value:null},iridescenceThicknessMapTransform:{value:new et},sheen:{value:0},sheenColor:{value:new Xe(0)},sheenColorMap:{value:null},sheenColorMapTransform:{value:new et},sheenRoughness:{value:1},sheenRoughnessMap:{value:null},sheenRoughnessMapTransform:{value:new et},transmission:{value:0},transmissionMap:{value:null},transmissionMapTransform:{value:new et},transmissionSamplerSize:{value:new pe},transmissionSamplerMap:{value:null},thickness:{value:0},thicknessMap:{value:null},thicknessMapTransform:{value:new et},attenuationDistance:{value:0},attenuationColor:{value:new Xe(0)},specularColor:{value:new Xe(1,1,1)},specularColorMap:{value:null},specularColorMapTransform:{value:new et},specularIntensity:{value:1},specularIntensityMap:{value:null},specularIntensityMapTransform:{value:new et},anisotropyVector:{value:new pe},anisotropyMap:{value:null},anisotropyMapTransform:{value:new et}}]),vertexShader:nt.meshphysical_vert,fragmentShader:nt.meshphysical_frag};var il={r:0,b:0,g:0},Lr=new en,rf=new We;function af(i,e,t,n,r,a,s){let o=new Xe(0),c,l,h=a===!0?0:1,u=null,d=0,p=null;function m(f){let g=f.isScene===!0?f.background:null;return g&&g.isTexture&&(g=(f.backgroundBlurriness>0?t:e).get(g)),g}function v(f,g){f.getRGB(il,th(i)),n.buffers.color.setClear(il.r,il.g,il.b,g,s)}return{getClearColor:function(){return o},setClearColor:function(f,g=1){o.set(f),h=g,v(o,h)},getClearAlpha:function(){return h},setClearAlpha:function(f){h=f,v(o,h)},render:function(f){let g=!1,y=m(f);y===null?v(o,h):y&&y.isColor&&(v(y,1),g=!0);let x=i.xr.getEnvironmentBlendMode();x==="additive"?n.buffers.color.setClear(0,0,0,1,s):x==="alpha-blend"&&n.buffers.color.setClear(0,0,0,0,s),(i.autoClear||g)&&(n.buffers.depth.setTest(!0),n.buffers.depth.setMask(!0),n.buffers.color.setMask(!0),i.clear(i.autoClearColor,i.autoClearDepth,i.autoClearStencil))},addToRenderList:function(f,g){let y=m(g);y&&(y.isCubeTexture||y.mapping===ls)?(l===void 0&&(l=new ke(new jt(1,1,1),new Dt({name:"BackgroundCubeMaterial",uniforms:Pr(ui.backgroundCube.uniforms),vertexShader:ui.backgroundCube.vertexShader,fragmentShader:ui.backgroundCube.fragmentShader,side:zt,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),l.geometry.deleteAttribute("normal"),l.geometry.deleteAttribute("uv"),l.onBeforeRender=function(x,S,R){this.matrixWorld.copyPosition(R.matrixWorld)},Object.defineProperty(l.material,"envMap",{get:function(){return this.uniforms.envMap.value}}),r.update(l)),Lr.copy(g.backgroundRotation),Lr.x*=-1,Lr.y*=-1,Lr.z*=-1,y.isCubeTexture&&y.isRenderTargetTexture===!1&&(Lr.y*=-1,Lr.z*=-1),l.material.uniforms.envMap.value=y,l.material.uniforms.flipEnvMap.value=y.isCubeTexture&&y.isRenderTargetTexture===!1?-1:1,l.material.uniforms.backgroundBlurriness.value=g.backgroundBlurriness,l.material.uniforms.backgroundIntensity.value=g.backgroundIntensity,l.material.uniforms.backgroundRotation.value.setFromMatrix4(rf.makeRotationFromEuler(Lr)),l.material.toneMapped=ht.getTransfer(y.colorSpace)!==ft,u===y&&d===y.version&&p===i.toneMapping||(l.material.needsUpdate=!0,u=y,d=y.version,p=i.toneMapping),l.layers.enableAll(),f.unshift(l,l.geometry,l.material,0,0,null)):y&&y.isTexture&&(c===void 0&&(c=new ke(new on(2,2),new Dt({name:"BackgroundMaterial",uniforms:Pr(ui.background.uniforms),vertexShader:ui.background.vertexShader,fragmentShader:ui.background.fragmentShader,side:Wn,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),c.geometry.deleteAttribute("normal"),Object.defineProperty(c.material,"map",{get:function(){return this.uniforms.t2D.value}}),r.update(c)),c.material.uniforms.t2D.value=y,c.material.uniforms.backgroundIntensity.value=g.backgroundIntensity,c.material.toneMapped=ht.getTransfer(y.colorSpace)!==ft,y.matrixAutoUpdate===!0&&y.updateMatrix(),c.material.uniforms.uvTransform.value.copy(y.matrix),u===y&&d===y.version&&p===i.toneMapping||(c.material.needsUpdate=!0,u=y,d=y.version,p=i.toneMapping),c.layers.enableAll(),f.unshift(c,c.geometry,c.material,0,0,null))},dispose:function(){l!==void 0&&(l.geometry.dispose(),l.material.dispose(),l=void 0),c!==void 0&&(c.geometry.dispose(),c.material.dispose(),c=void 0)}}}function sf(i,e){let t=i.getParameter(i.MAX_VERTEX_ATTRIBS),n={},r=l(null),a=r,s=!1;function o(g){return i.bindVertexArray(g)}function c(g){return i.deleteVertexArray(g)}function l(g){let y=[],x=[],S=[];for(let R=0;R<t;R++)y[R]=0,x[R]=0,S[R]=0;return{geometry:null,program:null,wireframe:!1,newAttributes:y,enabledAttributes:x,attributeDivisors:S,object:g,attributes:{},index:null}}function h(){let g=a.newAttributes;for(let y=0,x=g.length;y<x;y++)g[y]=0}function u(g){d(g,0)}function d(g,y){let x=a.newAttributes,S=a.enabledAttributes,R=a.attributeDivisors;x[g]=1,S[g]===0&&(i.enableVertexAttribArray(g),S[g]=1),R[g]!==y&&(i.vertexAttribDivisor(g,y),R[g]=y)}function p(){let g=a.newAttributes,y=a.enabledAttributes;for(let x=0,S=y.length;x<S;x++)y[x]!==g[x]&&(i.disableVertexAttribArray(x),y[x]=0)}function m(g,y,x,S,R,C,U){U===!0?i.vertexAttribIPointer(g,y,x,R,C):i.vertexAttribPointer(g,y,x,S,R,C)}function v(){f(),s=!0,a!==r&&(a=r,o(a.object))}function f(){r.geometry=null,r.program=null,r.wireframe=!1}return{setup:function(g,y,x,S,R){let C=!1,U=(function(k,D,J){let K=J.wireframe===!0,V=n[k.id];V===void 0&&(V={},n[k.id]=V);let ae=V[D.id];ae===void 0&&(ae={},V[D.id]=ae);let X=ae[K];return X===void 0&&(X=l(i.createVertexArray()),ae[K]=X),X})(S,x,y);a!==U&&(a=U,o(a.object)),C=(function(k,D,J,K){let V=a.attributes,ae=D.attributes,X=0,Q=J.getAttributes();for(let $ in Q)if(Q[$].location>=0){let me=V[$],ie=ae[$];if(ie===void 0&&($==="instanceMatrix"&&k.instanceMatrix&&(ie=k.instanceMatrix),$==="instanceColor"&&k.instanceColor&&(ie=k.instanceColor)),me===void 0||me.attribute!==ie||ie&&me.data!==ie.data)return!0;X++}return a.attributesNum!==X||a.index!==K})(g,S,x,R),C&&(function(k,D,J,K){let V={},ae=D.attributes,X=0,Q=J.getAttributes();for(let $ in Q)if(Q[$].location>=0){let me=ae[$];me===void 0&&($==="instanceMatrix"&&k.instanceMatrix&&(me=k.instanceMatrix),$==="instanceColor"&&k.instanceColor&&(me=k.instanceColor));let ie={};ie.attribute=me,me&&me.data&&(ie.data=me.data),V[$]=ie,X++}a.attributes=V,a.attributesNum=X,a.index=K})(g,S,x,R),R!==null&&e.update(R,i.ELEMENT_ARRAY_BUFFER),(C||s)&&(s=!1,(function(k,D,J,K){h();let V=K.attributes,ae=J.getAttributes(),X=D.defaultAttributeValues;for(let Q in ae){let $=ae[Q];if($.location>=0){let me=V[Q];if(me===void 0&&(Q==="instanceMatrix"&&k.instanceMatrix&&(me=k.instanceMatrix),Q==="instanceColor"&&k.instanceColor&&(me=k.instanceColor)),me!==void 0){let ie=me.normalized,Te=me.itemSize,ze=e.get(me);if(ze===void 0)continue;let Ne=ze.buffer,Oe=ze.type,le=ze.bytesPerElement,se=Oe===i.INT||Oe===i.UNSIGNED_INT||me.gpuType===Yo;if(me.isInterleavedBufferAttribute){let ne=me.data,Be=ne.stride,je=me.offset;if(ne.isInstancedInterleavedBuffer){for(let T=0;T<$.locationSize;T++)d($.location+T,ne.meshPerAttribute);k.isInstancedMesh!==!0&&K._maxInstanceCount===void 0&&(K._maxInstanceCount=ne.meshPerAttribute*ne.count)}else for(let T=0;T<$.locationSize;T++)u($.location+T);i.bindBuffer(i.ARRAY_BUFFER,Ne);for(let T=0;T<$.locationSize;T++)m($.location+T,Te/$.locationSize,Oe,ie,Be*le,(je+Te/$.locationSize*T)*le,se)}else{if(me.isInstancedBufferAttribute){for(let ne=0;ne<$.locationSize;ne++)d($.location+ne,me.meshPerAttribute);k.isInstancedMesh!==!0&&K._maxInstanceCount===void 0&&(K._maxInstanceCount=me.meshPerAttribute*me.count)}else for(let ne=0;ne<$.locationSize;ne++)u($.location+ne);i.bindBuffer(i.ARRAY_BUFFER,Ne);for(let ne=0;ne<$.locationSize;ne++)m($.location+ne,Te/$.locationSize,Oe,ie,Te*le,Te/$.locationSize*ne*le,se)}}else if(X!==void 0){let ie=X[Q];if(ie!==void 0)switch(ie.length){case 2:i.vertexAttrib2fv($.location,ie);break;case 3:i.vertexAttrib3fv($.location,ie);break;case 4:i.vertexAttrib4fv($.location,ie);break;default:i.vertexAttrib1fv($.location,ie)}}}}p()})(g,y,x,S),R!==null&&i.bindBuffer(i.ELEMENT_ARRAY_BUFFER,e.get(R).buffer))},reset:v,resetDefaultState:f,dispose:function(){v();for(let g in n){let y=n[g];for(let x in y){let S=y[x];for(let R in S)c(S[R].object),delete S[R];delete y[x]}delete n[g]}},releaseStatesOfGeometry:function(g){if(n[g.id]===void 0)return;let y=n[g.id];for(let x in y){let S=y[x];for(let R in S)c(S[R].object),delete S[R];delete y[x]}delete n[g.id]},releaseStatesOfProgram:function(g){for(let y in n){let x=n[y];if(x[g.id]===void 0)continue;let S=x[g.id];for(let R in S)c(S[R].object),delete S[R];delete x[g.id]}},initAttributes:h,enableAttribute:u,disableUnusedAttributes:p}}function of(i,e,t){let n;function r(a,s,o){o!==0&&(i.drawArraysInstanced(n,a,s,o),t.update(s,n,o))}this.setMode=function(a){n=a},this.render=function(a,s){i.drawArrays(n,a,s),t.update(s,n,1)},this.renderInstances=r,this.renderMultiDraw=function(a,s,o){if(o===0)return;e.get("WEBGL_multi_draw").multiDrawArraysWEBGL(n,a,0,s,0,o);let c=0;for(let l=0;l<o;l++)c+=s[l];t.update(c,n,1)},this.renderMultiDrawInstances=function(a,s,o,c){if(o===0)return;let l=e.get("WEBGL_multi_draw");if(l===null)for(let h=0;h<a.length;h++)r(a[h],s[h],c[h]);else{l.multiDrawArraysInstancedWEBGL(n,a,0,s,0,c,0,o);let h=0;for(let u=0;u<o;u++)h+=s[u]*c[u];t.update(h,n,1)}}}function lf(i,e,t,n){let r;function a(d){if(d==="highp"){if(i.getShaderPrecisionFormat(i.VERTEX_SHADER,i.HIGH_FLOAT).precision>0&&i.getShaderPrecisionFormat(i.FRAGMENT_SHADER,i.HIGH_FLOAT).precision>0)return"highp";d="mediump"}return d==="mediump"&&i.getShaderPrecisionFormat(i.VERTEX_SHADER,i.MEDIUM_FLOAT).precision>0&&i.getShaderPrecisionFormat(i.FRAGMENT_SHADER,i.MEDIUM_FLOAT).precision>0?"mediump":"lowp"}let s=t.precision!==void 0?t.precision:"highp",o=a(s);o!==s&&(console.warn("THREE.WebGLRenderer:",s,"not supported, using",o,"instead."),s=o);let c=t.logarithmicDepthBuffer===!0,l=t.reversedDepthBuffer===!0&&e.has("EXT_clip_control"),h=i.getParameter(i.MAX_TEXTURE_IMAGE_UNITS),u=i.getParameter(i.MAX_VERTEX_TEXTURE_IMAGE_UNITS);return{isWebGL2:!0,getMaxAnisotropy:function(){if(r!==void 0)return r;if(e.has("EXT_texture_filter_anisotropic")===!0){let d=e.get("EXT_texture_filter_anisotropic");r=i.getParameter(d.MAX_TEXTURE_MAX_ANISOTROPY_EXT)}else r=0;return r},getMaxPrecision:a,textureFormatReadable:function(d){return d===qn||n.convert(d)===i.getParameter(i.IMPLEMENTATION_COLOR_READ_FORMAT)},textureTypeReadable:function(d){let p=d===da&&(e.has("EXT_color_buffer_half_float")||e.has("EXT_color_buffer_float"));return!(d!==hi&&n.convert(d)!==i.getParameter(i.IMPLEMENTATION_COLOR_READ_TYPE)&&d!==jn&&!p)},precision:s,logarithmicDepthBuffer:c,reversedDepthBuffer:l,maxTextures:h,maxVertexTextures:u,maxTextureSize:i.getParameter(i.MAX_TEXTURE_SIZE),maxCubemapSize:i.getParameter(i.MAX_CUBE_MAP_TEXTURE_SIZE),maxAttributes:i.getParameter(i.MAX_VERTEX_ATTRIBS),maxVertexUniforms:i.getParameter(i.MAX_VERTEX_UNIFORM_VECTORS),maxVaryings:i.getParameter(i.MAX_VARYING_VECTORS),maxFragmentUniforms:i.getParameter(i.MAX_FRAGMENT_UNIFORM_VECTORS),vertexTextures:u>0,maxSamples:i.getParameter(i.MAX_SAMPLES)}}function cf(i){let e=this,t=null,n=0,r=!1,a=!1,s=new ri,o=new et,c={value:null,needsUpdate:!1};function l(h,u,d,p){let m=h!==null?h.length:0,v=null;if(m!==0){if(v=c.value,p!==!0||v===null){let f=d+4*m,g=u.matrixWorldInverse;o.getNormalMatrix(g),(v===null||v.length<f)&&(v=new Float32Array(f));for(let y=0,x=d;y!==m;++y,x+=4)s.copy(h[y]).applyMatrix4(g,o),s.normal.toArray(v,x),v[x+3]=s.constant}c.value=v,c.needsUpdate=!0}return e.numPlanes=m,e.numIntersection=0,v}this.uniform=c,this.numPlanes=0,this.numIntersection=0,this.init=function(h,u){let d=h.length!==0||u||n!==0||r;return r=u,n=h.length,d},this.beginShadows=function(){a=!0,l(null)},this.endShadows=function(){a=!1},this.setGlobalState=function(h,u){t=l(h,u,0)},this.setState=function(h,u,d){let p=h.clippingPlanes,m=h.clipIntersection,v=h.clipShadows,f=i.get(h);if(!r||p===null||p.length===0||a&&!v)a?l(null):(function(){c.value!==t&&(c.value=t,c.needsUpdate=n>0),e.numPlanes=n,e.numIntersection=0})();else{let g=a?0:n,y=4*g,x=f.clippingState||null;c.value=x,x=l(p,u,y,d);for(let S=0;S!==y;++S)x[S]=t[S];f.clippingState=x,this.numIntersection=m?this.numPlanes:0,this.numPlanes+=g}}}function hf(i){let e=new WeakMap;function t(r,a){return a===Xo?r.mapping=ha:a===jo&&(r.mapping=wr),r}function n(r){let a=r.target;a.removeEventListener("dispose",n);let s=e.get(a);s!==void 0&&(e.delete(a),s.dispose())}return{get:function(r){if(r&&r.isTexture){let a=r.mapping;if(a===Xo||a===jo){if(e.has(r))return t(e.get(r).texture,r.mapping);{let s=r.image;if(s&&s.height>0){let o=new to(s.height);return o.fromEquirectangularTexture(i,r),e.set(r,o),r.addEventListener("dispose",n),t(o.texture,r.mapping)}return null}}}return r},dispose:function(){e=new WeakMap}}}var _d=[.125,.215,.35,.446,.526,.582],ds=20,ah=new Tr,yd=new Xe,sh=null,oh=0,lh=0,ch=!1,Ur=(1+Math.sqrt(5))/2,fa=1/Ur,xd=[new E(-Ur,fa,0),new E(Ur,fa,0),new E(-fa,0,Ur),new E(fa,0,Ur),new E(0,Ur,-fa),new E(0,Ur,fa),new E(-1,1,-1),new E(1,1,-1),new E(-1,1,1),new E(1,1,1)],uf=new E,ga=class{constructor(e){this._renderer=e,this._pingPongRenderTarget=null,this._lodMax=0,this._cubeSize=0,this._lodPlanes=[],this._sizeLods=[],this._sigmas=[],this._blurMaterial=null,this._cubemapMaterial=null,this._equirectMaterial=null,this._compileMaterial(this._blurMaterial)}fromScene(e,t=0,n=.1,r=100,a={}){let{size:s=256,position:o=uf}=a;sh=this._renderer.getRenderTarget(),oh=this._renderer.getActiveCubeFace(),lh=this._renderer.getActiveMipmapLevel(),ch=this._renderer.xr.enabled,this._renderer.xr.enabled=!1,this._setSize(s);let c=this._allocateTargets();return c.depthBuffer=!0,this._sceneToCubeUV(e,n,r,c,o),t>0&&this._blur(c,0,0,t),this._applyPMREM(c),this._cleanup(c),c}fromEquirectangular(e,t=null){return this._fromTexture(e,t)}fromCubemap(e,t=null){return this._fromTexture(e,t)}compileCubemapShader(){this._cubemapMaterial===null&&(this._cubemapMaterial=bd(),this._compileMaterial(this._cubemapMaterial))}compileEquirectangularShader(){this._equirectMaterial===null&&(this._equirectMaterial=Sd(),this._compileMaterial(this._equirectMaterial))}dispose(){this._dispose(),this._cubemapMaterial!==null&&this._cubemapMaterial.dispose(),this._equirectMaterial!==null&&this._equirectMaterial.dispose()}_setSize(e){this._lodMax=Math.floor(Math.log2(e)),this._cubeSize=Math.pow(2,this._lodMax)}_dispose(){this._blurMaterial!==null&&this._blurMaterial.dispose(),this._pingPongRenderTarget!==null&&this._pingPongRenderTarget.dispose();for(let e=0;e<this._lodPlanes.length;e++)this._lodPlanes[e].dispose()}_cleanup(e){this._renderer.setRenderTarget(sh,oh,lh),this._renderer.xr.enabled=ch,e.scissorTest=!1,rl(e,0,0,e.width,e.height)}_fromTexture(e,t){e.mapping===ha||e.mapping===wr?this._setSize(e.image.length===0?16:e.image[0].width||e.image[0].image.width):this._setSize(e.image.width/4),sh=this._renderer.getRenderTarget(),oh=this._renderer.getActiveCubeFace(),lh=this._renderer.getActiveMipmapLevel(),ch=this._renderer.xr.enabled,this._renderer.xr.enabled=!1;let n=t||this._allocateTargets();return this._textureToCubeUV(e,n),this._applyPMREM(n),this._cleanup(n),n}_allocateTargets(){let e=3*Math.max(this._cubeSize,112),t=4*this._cubeSize,n={magFilter:oi,minFilter:oi,generateMipmaps:!1,type:da,format:qn,colorSpace:xr,depthBuffer:!1},r=Md(e,t,n);if(this._pingPongRenderTarget===null||this._pingPongRenderTarget.width!==e||this._pingPongRenderTarget.height!==t){this._pingPongRenderTarget!==null&&this._dispose(),this._pingPongRenderTarget=Md(e,t,n);let{_lodMax:a}=this;({sizeLods:this._sizeLods,lodPlanes:this._lodPlanes,sigmas:this._sigmas}=(function(s){let o=[],c=[],l=[],h=s,u=s-4+1+_d.length;for(let d=0;d<u;d++){let p=Math.pow(2,h);c.push(p);let m=1/p;d>s-4?m=_d[d-s+4-1]:d===0&&(m=0),l.push(m);let v=1/(p-2),f=-v,g=1+v,y=[f,f,g,f,g,g,f,f,g,g,f,g],x=6,S=6,R=3,C=2,U=1,k=new Float32Array(R*S*x),D=new Float32Array(C*S*x),J=new Float32Array(U*S*x);for(let V=0;V<x;V++){let ae=V%3*2/3-1,X=V>2?0:-1,Q=[ae,X,0,ae+2/3,X,0,ae+2/3,X+1,0,ae,X,0,ae+2/3,X+1,0,ae,X+1,0];k.set(Q,R*S*V),D.set(y,C*S*V);let $=[V,V,V,V,V,V];J.set($,U*S*V)}let K=new gt;K.setAttribute("position",new mt(k,R)),K.setAttribute("uv",new mt(D,C)),K.setAttribute("faceIndex",new mt(J,U)),o.push(K),h>4&&h--}return{lodPlanes:o,sizeLods:c,sigmas:l}})(a)),this._blurMaterial=(function(s,o,c){let l=new Float32Array(ds),h=new E(0,1,0);return new Dt({name:"SphericalGaussianBlur",defines:{n:ds,CUBEUV_TEXEL_WIDTH:1/o,CUBEUV_TEXEL_HEIGHT:1/c,CUBEUV_MAX_MIP:`${s}.0`},uniforms:{envMap:{value:null},samples:{value:1},weights:{value:l},latitudinal:{value:!1},dTheta:{value:0},mipInt:{value:0},poleAxis:{value:h}},vertexShader:yh(),fragmentShader:`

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
		`,blending:ci,depthTest:!1,depthWrite:!1})})(a,e,t)}return r}_compileMaterial(e){let t=new ke(this._lodPlanes[0],e);this._renderer.compile(t,ah)}_sceneToCubeUV(e,t,n,r,a){let s=new sn(90,1,t,n),o=[1,-1,1,1,1,1],c=[1,1,1,-1,-1,-1],l=this._renderer,h=l.autoClear,u=l.toneMapping;l.getClearColor(yd),l.toneMapping=Di,l.autoClear=!1,l.state.buffers.depth.getReversed()&&(l.setRenderTarget(r),l.clearDepth(),l.setRenderTarget(null));let d=new Ft({name:"PMREM.Background",side:zt,depthWrite:!1,depthTest:!1}),p=new ke(new jt,d),m=!1,v=e.background;v?v.isColor&&(d.color.copy(v),e.background=null,m=!0):(d.color.copy(yd),m=!0);for(let f=0;f<6;f++){let g=f%3;g===0?(s.up.set(0,o[f],0),s.position.set(a.x,a.y,a.z),s.lookAt(a.x+c[f],a.y,a.z)):g===1?(s.up.set(0,0,o[f]),s.position.set(a.x,a.y,a.z),s.lookAt(a.x,a.y+c[f],a.z)):(s.up.set(0,o[f],0),s.position.set(a.x,a.y,a.z),s.lookAt(a.x,a.y,a.z+c[f]));let y=this._cubeSize;rl(r,g*y,f>2?y:0,y,y),l.setRenderTarget(r),m&&l.render(p,s),l.render(e,s)}p.geometry.dispose(),p.material.dispose(),l.toneMapping=u,l.autoClear=h,e.background=v}_textureToCubeUV(e,t){let n=this._renderer,r=e.mapping===ha||e.mapping===wr;r?(this._cubemapMaterial===null&&(this._cubemapMaterial=bd()),this._cubemapMaterial.uniforms.flipEnvMap.value=e.isRenderTargetTexture===!1?-1:1):this._equirectMaterial===null&&(this._equirectMaterial=Sd());let a=r?this._cubemapMaterial:this._equirectMaterial,s=new ke(this._lodPlanes[0],a);a.uniforms.envMap.value=e;let o=this._cubeSize;rl(t,0,0,3*o,2*o),n.setRenderTarget(t),n.render(s,ah)}_applyPMREM(e){let t=this._renderer,n=t.autoClear;t.autoClear=!1;let r=this._lodPlanes.length;for(let a=1;a<r;a++){let s=Math.sqrt(this._sigmas[a]*this._sigmas[a]-this._sigmas[a-1]*this._sigmas[a-1]),o=xd[(r-a-1)%xd.length];this._blur(e,a-1,a,s,o)}t.autoClear=n}_blur(e,t,n,r,a){let s=this._pingPongRenderTarget;this._halfBlur(e,s,t,n,r,"latitudinal",a),this._halfBlur(s,e,n,n,r,"longitudinal",a)}_halfBlur(e,t,n,r,a,s,o){let c=this._renderer,l=this._blurMaterial;s!=="latitudinal"&&s!=="longitudinal"&&console.error("blur direction must be either latitudinal or longitudinal!");let h=new ke(this._lodPlanes[r],l),u=l.uniforms,d=this._sizeLods[n]-1,p=isFinite(a)?Math.PI/(2*d):2*Math.PI/39,m=a/p,v=isFinite(a)?1+Math.floor(3*m):ds;v>ds&&console.warn(`sigmaRadians, ${a}, is too large and will clip, as it requested ${v} samples when the maximum is set to 20`);let f=[],g=0;for(let S=0;S<ds;++S){let R=S/m,C=Math.exp(-R*R/2);f.push(C),S===0?g+=C:S<v&&(g+=2*C)}for(let S=0;S<f.length;S++)f[S]=f[S]/g;u.envMap.value=e.texture,u.samples.value=v,u.weights.value=f,u.latitudinal.value=s==="latitudinal",o&&(u.poleAxis.value=o);let{_lodMax:y}=this;u.dTheta.value=p,u.mipInt.value=y-n;let x=this._sizeLods[r];rl(t,3*x*(r>y-4?r-y+4:0),4*(this._cubeSize-x),3*x,2*x),c.setRenderTarget(t),c.render(h,ah)}};function Md(i,e,t){let n=new xn(i,e,t);return n.texture.mapping=ls,n.texture.name="PMREM.cubeUv",n.scissorTest=!0,n}function rl(i,e,t,n,r){i.viewport.set(e,t,n,r),i.scissor.set(e,t,n,r)}function Sd(){return new Dt({name:"EquirectangularToCubeUV",uniforms:{envMap:{value:null}},vertexShader:yh(),fragmentShader:`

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
		`,blending:ci,depthTest:!1,depthWrite:!1})}function bd(){return new Dt({name:"CubemapToCubeUV",uniforms:{envMap:{value:null},flipEnvMap:{value:-1}},vertexShader:yh(),fragmentShader:`

			precision mediump float;
			precision mediump int;

			uniform float flipEnvMap;

			varying vec3 vOutputDirection;

			uniform samplerCube envMap;

			void main() {

				gl_FragColor = textureCube( envMap, vec3( flipEnvMap * vOutputDirection.x, vOutputDirection.yz ) );

			}
		`,blending:ci,depthTest:!1,depthWrite:!1})}function yh(){return`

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
	`}function df(i){let e=new WeakMap,t=null;function n(r){let a=r.target;a.removeEventListener("dispose",n);let s=e.get(a);s!==void 0&&(e.delete(a),s.dispose())}return{get:function(r){if(r&&r.isTexture){let a=r.mapping,s=a===Xo||a===jo,o=a===ha||a===wr;if(s||o){let c=e.get(r),l=c!==void 0?c.texture.pmremVersion:0;if(r.isRenderTargetTexture&&r.pmremVersion!==l)return t===null&&(t=new ga(i)),c=s?t.fromEquirectangular(r,c):t.fromCubemap(r,c),c.texture.pmremVersion=r.pmremVersion,e.set(r,c),c.texture;if(c!==void 0)return c.texture;{let h=r.image;return s&&h&&h.height>0||o&&h&&(function(u){let d=0,p=6;for(let m=0;m<p;m++)u[m]!==void 0&&d++;return d===p})(h)?(t===null&&(t=new ga(i)),c=s?t.fromEquirectangular(r):t.fromCubemap(r),c.texture.pmremVersion=r.pmremVersion,e.set(r,c),r.addEventListener("dispose",n),c.texture):null}}}return r},dispose:function(){e=new WeakMap,t!==null&&(t.dispose(),t=null)}}}function pf(i){let e={};function t(n){if(e[n]!==void 0)return e[n];let r;switch(n){case"WEBGL_depth_texture":r=i.getExtension("WEBGL_depth_texture")||i.getExtension("MOZ_WEBGL_depth_texture")||i.getExtension("WEBKIT_WEBGL_depth_texture");break;case"EXT_texture_filter_anisotropic":r=i.getExtension("EXT_texture_filter_anisotropic")||i.getExtension("MOZ_EXT_texture_filter_anisotropic")||i.getExtension("WEBKIT_EXT_texture_filter_anisotropic");break;case"WEBGL_compressed_texture_s3tc":r=i.getExtension("WEBGL_compressed_texture_s3tc")||i.getExtension("MOZ_WEBGL_compressed_texture_s3tc")||i.getExtension("WEBKIT_WEBGL_compressed_texture_s3tc");break;case"WEBGL_compressed_texture_pvrtc":r=i.getExtension("WEBGL_compressed_texture_pvrtc")||i.getExtension("WEBKIT_WEBGL_compressed_texture_pvrtc");break;default:r=i.getExtension(n)}return e[n]=r,r}return{has:function(n){return t(n)!==null},init:function(){t("EXT_color_buffer_float"),t("WEBGL_clip_cull_distance"),t("OES_texture_float_linear"),t("EXT_color_buffer_half_float"),t("WEBGL_multisampled_render_to_texture"),t("WEBGL_render_shared_exponent")},get:function(n){let r=t(n);return r===null&&na("THREE.WebGLRenderer: "+n+" extension not supported."),r}}}function ff(i,e,t,n){let r={},a=new WeakMap;function s(c){let l=c.target;l.index!==null&&e.remove(l.index);for(let u in l.attributes)e.remove(l.attributes[u]);l.removeEventListener("dispose",s),delete r[l.id];let h=a.get(l);h&&(e.remove(h),a.delete(l)),n.releaseStatesOfGeometry(l),l.isInstancedBufferGeometry===!0&&delete l._maxInstanceCount,t.memory.geometries--}function o(c){let l=[],h=c.index,u=c.attributes.position,d=0;if(h!==null){let v=h.array;d=h.version;for(let f=0,g=v.length;f<g;f+=3){let y=v[f+0],x=v[f+1],S=v[f+2];l.push(y,x,x,S,S,y)}}else{if(u===void 0)return;{let v=u.array;d=u.version;for(let f=0,g=v.length/3-1;f<g;f+=3){let y=f+0,x=f+1,S=f+2;l.push(y,x,x,S,S,y)}}}let p=new(eh(l)?Va:Ga)(l,1);p.version=d;let m=a.get(c);m&&e.remove(m),a.set(c,p)}return{get:function(c,l){return r[l.id]===!0||(l.addEventListener("dispose",s),r[l.id]=!0,t.memory.geometries++),l},update:function(c){let l=c.attributes;for(let h in l)e.update(l[h],i.ARRAY_BUFFER)},getWireframeAttribute:function(c){let l=a.get(c);if(l){let h=c.index;h!==null&&l.version<h.version&&o(c)}else o(c);return a.get(c)}}}function mf(i,e,t){let n,r,a;function s(o,c,l){l!==0&&(i.drawElementsInstanced(n,c,r,o*a,l),t.update(c,n,l))}this.setMode=function(o){n=o},this.setIndex=function(o){r=o.type,a=o.bytesPerElement},this.render=function(o,c){i.drawElements(n,c,r,o*a),t.update(c,n,1)},this.renderInstances=s,this.renderMultiDraw=function(o,c,l){if(l===0)return;e.get("WEBGL_multi_draw").multiDrawElementsWEBGL(n,c,0,r,o,0,l);let h=0;for(let u=0;u<l;u++)h+=c[u];t.update(h,n,1)},this.renderMultiDrawInstances=function(o,c,l,h){if(l===0)return;let u=e.get("WEBGL_multi_draw");if(u===null)for(let d=0;d<o.length;d++)s(o[d]/a,c[d],h[d]);else{u.multiDrawElementsInstancedWEBGL(n,c,0,r,o,0,h,0,l);let d=0;for(let p=0;p<l;p++)d+=c[p]*h[p];t.update(d,n,1)}}}function gf(i){let e={frame:0,calls:0,triangles:0,points:0,lines:0};return{memory:{geometries:0,textures:0},render:e,programs:null,autoReset:!0,reset:function(){e.calls=0,e.triangles=0,e.points=0,e.lines=0},update:function(t,n,r){switch(e.calls++,n){case i.TRIANGLES:e.triangles+=r*(t/3);break;case i.LINES:e.lines+=r*(t/2);break;case i.LINE_STRIP:e.lines+=r*(t-1);break;case i.LINE_LOOP:e.lines+=r*t;break;case i.POINTS:e.points+=r*t;break;default:console.error("THREE.WebGLInfo: Unknown draw mode:",n)}}}}function vf(i,e,t){let n=new WeakMap,r=new Tt;return{update:function(a,s,o){let c=a.morphTargetInfluences,l=s.morphAttributes.position||s.morphAttributes.normal||s.morphAttributes.color,h=l!==void 0?l.length:0,u=n.get(s);if(u===void 0||u.count!==h){let k=function(){C.dispose(),n.delete(s),s.removeEventListener("dispose",k)};u!==void 0&&u.texture.dispose();let d=s.morphAttributes.position!==void 0,p=s.morphAttributes.normal!==void 0,m=s.morphAttributes.color!==void 0,v=s.morphAttributes.position||[],f=s.morphAttributes.normal||[],g=s.morphAttributes.color||[],y=0;d===!0&&(y=1),p===!0&&(y=2),m===!0&&(y=3);let x=s.attributes.position.count*y,S=1;x>e.maxTextureSize&&(S=Math.ceil(x/e.maxTextureSize),x=e.maxTextureSize);let R=new Float32Array(x*S*4*h),C=new za(R,x,S,h);C.type=jn,C.needsUpdate=!0;let U=4*y;for(let D=0;D<h;D++){let J=v[D],K=f[D],V=g[D],ae=x*S*4*D;for(let X=0;X<J.count;X++){let Q=X*U;d===!0&&(r.fromBufferAttribute(J,X),R[ae+Q+0]=r.x,R[ae+Q+1]=r.y,R[ae+Q+2]=r.z,R[ae+Q+3]=0),p===!0&&(r.fromBufferAttribute(K,X),R[ae+Q+4]=r.x,R[ae+Q+5]=r.y,R[ae+Q+6]=r.z,R[ae+Q+7]=0),m===!0&&(r.fromBufferAttribute(V,X),R[ae+Q+8]=r.x,R[ae+Q+9]=r.y,R[ae+Q+10]=r.z,R[ae+Q+11]=V.itemSize===4?r.w:1)}}u={count:h,texture:C,size:new pe(x,S)},n.set(s,u),s.addEventListener("dispose",k)}if(a.isInstancedMesh===!0&&a.morphTexture!==null)o.getUniforms().setValue(i,"morphTexture",a.morphTexture,t);else{let d=0;for(let m=0;m<c.length;m++)d+=c[m];let p=s.morphTargetsRelative?1:1-d;o.getUniforms().setValue(i,"morphTargetBaseInfluence",p),o.getUniforms().setValue(i,"morphTargetInfluences",c)}o.getUniforms().setValue(i,"morphTargetsTexture",u.texture,t),o.getUniforms().setValue(i,"morphTargetsTextureSize",u.size)}}}function _f(i,e,t,n){let r=new WeakMap;function a(s){let o=s.target;o.removeEventListener("dispose",a),t.remove(o.instanceMatrix),o.instanceColor!==null&&t.remove(o.instanceColor)}return{update:function(s){let o=n.render.frame,c=s.geometry,l=e.get(s,c);if(r.get(l)!==o&&(e.update(l),r.set(l,o)),s.isInstancedMesh&&(s.hasEventListener("dispose",a)===!1&&s.addEventListener("dispose",a),r.get(s)!==o&&(t.update(s.instanceMatrix,i.ARRAY_BUFFER),s.instanceColor!==null&&t.update(s.instanceColor,i.ARRAY_BUFFER),r.set(s,o))),s.isSkinnedMesh){let h=s.skeleton;r.get(h)!==o&&(h.update(),r.set(h,o))}return l},dispose:function(){r=new WeakMap}}}var Gd=new fn,Td=new ja(1,1),Vd=new za,Wd=new Qs,Xd=new Wa,Ed=[],wd=[],Ad=new Float32Array(16),Rd=new Float32Array(9),Cd=new Float32Array(4);function va(i,e,t){let n=i[0];if(n<=0||n>0)return i;let r=e*t,a=Ed[r];if(a===void 0&&(a=new Float32Array(r),Ed[r]=a),e!==0){n.toArray(a,0);for(let s=1,o=0;s!==e;++s)o+=t,i[s].toArray(a,o)}return a}function Ht(i,e){if(i.length!==e.length)return!1;for(let t=0,n=i.length;t<n;t++)if(i[t]!==e[t])return!1;return!0}function Gt(i,e){for(let t=0,n=e.length;t<n;t++)i[t]=e[t]}function ol(i,e){let t=wd[e];t===void 0&&(t=new Int32Array(e),wd[e]=t);for(let n=0;n!==e;++n)t[n]=i.allocateTextureUnit();return t}function yf(i,e){let t=this.cache;t[0]!==e&&(i.uniform1f(this.addr,e),t[0]=e)}function xf(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y||(i.uniform2f(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(Ht(t,e))return;i.uniform2fv(this.addr,e),Gt(t,e)}}function Mf(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z||(i.uniform3f(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else if(e.r!==void 0)t[0]===e.r&&t[1]===e.g&&t[2]===e.b||(i.uniform3f(this.addr,e.r,e.g,e.b),t[0]=e.r,t[1]=e.g,t[2]=e.b);else{if(Ht(t,e))return;i.uniform3fv(this.addr,e),Gt(t,e)}}function Sf(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z&&t[3]===e.w||(i.uniform4f(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(Ht(t,e))return;i.uniform4fv(this.addr,e),Gt(t,e)}}function bf(i,e){let t=this.cache,n=e.elements;if(n===void 0){if(Ht(t,e))return;i.uniformMatrix2fv(this.addr,!1,e),Gt(t,e)}else{if(Ht(t,n))return;Cd.set(n),i.uniformMatrix2fv(this.addr,!1,Cd),Gt(t,n)}}function Tf(i,e){let t=this.cache,n=e.elements;if(n===void 0){if(Ht(t,e))return;i.uniformMatrix3fv(this.addr,!1,e),Gt(t,e)}else{if(Ht(t,n))return;Rd.set(n),i.uniformMatrix3fv(this.addr,!1,Rd),Gt(t,n)}}function Ef(i,e){let t=this.cache,n=e.elements;if(n===void 0){if(Ht(t,e))return;i.uniformMatrix4fv(this.addr,!1,e),Gt(t,e)}else{if(Ht(t,n))return;Ad.set(n),i.uniformMatrix4fv(this.addr,!1,Ad),Gt(t,n)}}function wf(i,e){let t=this.cache;t[0]!==e&&(i.uniform1i(this.addr,e),t[0]=e)}function Af(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y||(i.uniform2i(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(Ht(t,e))return;i.uniform2iv(this.addr,e),Gt(t,e)}}function Rf(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z||(i.uniform3i(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else{if(Ht(t,e))return;i.uniform3iv(this.addr,e),Gt(t,e)}}function Cf(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z&&t[3]===e.w||(i.uniform4i(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(Ht(t,e))return;i.uniform4iv(this.addr,e),Gt(t,e)}}function If(i,e){let t=this.cache;t[0]!==e&&(i.uniform1ui(this.addr,e),t[0]=e)}function Pf(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y||(i.uniform2ui(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(Ht(t,e))return;i.uniform2uiv(this.addr,e),Gt(t,e)}}function Lf(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z||(i.uniform3ui(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else{if(Ht(t,e))return;i.uniform3uiv(this.addr,e),Gt(t,e)}}function Df(i,e){let t=this.cache;if(e.x!==void 0)t[0]===e.x&&t[1]===e.y&&t[2]===e.z&&t[3]===e.w||(i.uniform4ui(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(Ht(t,e))return;i.uniform4uiv(this.addr,e),Gt(t,e)}}function Uf(i,e,t){let n=this.cache,r=t.allocateTextureUnit(),a;n[0]!==r&&(i.uniform1i(this.addr,r),n[0]=r),this.type===i.SAMPLER_2D_SHADOW?(Td.compareFunction=Kc,a=Td):a=Gd,t.setTexture2D(e||a,r)}function Nf(i,e,t){let n=this.cache,r=t.allocateTextureUnit();n[0]!==r&&(i.uniform1i(this.addr,r),n[0]=r),t.setTexture3D(e||Wd,r)}function Ff(i,e,t){let n=this.cache,r=t.allocateTextureUnit();n[0]!==r&&(i.uniform1i(this.addr,r),n[0]=r),t.setTextureCube(e||Xd,r)}function Of(i,e,t){let n=this.cache,r=t.allocateTextureUnit();n[0]!==r&&(i.uniform1i(this.addr,r),n[0]=r),t.setTexture2DArray(e||Vd,r)}function Bf(i,e){i.uniform1fv(this.addr,e)}function kf(i,e){let t=va(e,this.size,2);i.uniform2fv(this.addr,t)}function zf(i,e){let t=va(e,this.size,3);i.uniform3fv(this.addr,t)}function Hf(i,e){let t=va(e,this.size,4);i.uniform4fv(this.addr,t)}function Gf(i,e){let t=va(e,this.size,4);i.uniformMatrix2fv(this.addr,!1,t)}function Vf(i,e){let t=va(e,this.size,9);i.uniformMatrix3fv(this.addr,!1,t)}function Wf(i,e){let t=va(e,this.size,16);i.uniformMatrix4fv(this.addr,!1,t)}function Xf(i,e){i.uniform1iv(this.addr,e)}function jf(i,e){i.uniform2iv(this.addr,e)}function qf(i,e){i.uniform3iv(this.addr,e)}function Yf(i,e){i.uniform4iv(this.addr,e)}function Zf(i,e){i.uniform1uiv(this.addr,e)}function Jf(i,e){i.uniform2uiv(this.addr,e)}function Kf(i,e){i.uniform3uiv(this.addr,e)}function $f(i,e){i.uniform4uiv(this.addr,e)}function Qf(i,e,t){let n=this.cache,r=e.length,a=ol(t,r);Ht(n,a)||(i.uniform1iv(this.addr,a),Gt(n,a));for(let s=0;s!==r;++s)t.setTexture2D(e[s]||Gd,a[s])}function em(i,e,t){let n=this.cache,r=e.length,a=ol(t,r);Ht(n,a)||(i.uniform1iv(this.addr,a),Gt(n,a));for(let s=0;s!==r;++s)t.setTexture3D(e[s]||Wd,a[s])}function tm(i,e,t){let n=this.cache,r=e.length,a=ol(t,r);Ht(n,a)||(i.uniform1iv(this.addr,a),Gt(n,a));for(let s=0;s!==r;++s)t.setTextureCube(e[s]||Xd,a[s])}function nm(i,e,t){let n=this.cache,r=e.length,a=ol(t,r);Ht(n,a)||(i.uniform1iv(this.addr,a),Gt(n,a));for(let s=0;s!==r;++s)t.setTexture2DArray(e[s]||Vd,a[s])}var uh=class{constructor(e,t,n){this.id=e,this.addr=n,this.cache=[],this.type=t.type,this.setValue=(function(r){switch(r){case 5126:return yf;case 35664:return xf;case 35665:return Mf;case 35666:return Sf;case 35674:return bf;case 35675:return Tf;case 35676:return Ef;case 5124:case 35670:return wf;case 35667:case 35671:return Af;case 35668:case 35672:return Rf;case 35669:case 35673:return Cf;case 5125:return If;case 36294:return Pf;case 36295:return Lf;case 36296:return Df;case 35678:case 36198:case 36298:case 36306:case 35682:return Uf;case 35679:case 36299:case 36307:return Nf;case 35680:case 36300:case 36308:case 36293:return Ff;case 36289:case 36303:case 36311:case 36292:return Of}})(t.type)}},dh=class{constructor(e,t,n){this.id=e,this.addr=n,this.cache=[],this.type=t.type,this.size=t.size,this.setValue=(function(r){switch(r){case 5126:return Bf;case 35664:return kf;case 35665:return zf;case 35666:return Hf;case 35674:return Gf;case 35675:return Vf;case 35676:return Wf;case 5124:case 35670:return Xf;case 35667:case 35671:return jf;case 35668:case 35672:return qf;case 35669:case 35673:return Yf;case 5125:return Zf;case 36294:return Jf;case 36295:return Kf;case 36296:return $f;case 35678:case 36198:case 36298:case 36306:case 35682:return Qf;case 35679:case 36299:case 36307:return em;case 35680:case 36300:case 36308:case 36293:return tm;case 36289:case 36303:case 36311:case 36292:return nm}})(t.type)}},ph=class{constructor(e){this.id=e,this.seq=[],this.map={}}setValue(e,t,n){let r=this.seq;for(let a=0,s=r.length;a!==s;++a){let o=r[a];o.setValue(e,t[o.id],n)}}},hh=/(\w+)(\])?(\[|\.)?/g;function Id(i,e){i.seq.push(e),i.map[e.id]=e}function im(i,e,t){let n=i.name,r=n.length;for(hh.lastIndex=0;;){let a=hh.exec(n),s=hh.lastIndex,o=a[1],c=a[2]==="]",l=a[3];if(c&&(o|=0),l===void 0||l==="["&&s+2===r){Id(t,l===void 0?new uh(o,i,e):new dh(o,i,e));break}{let h=t.map[o];h===void 0&&(h=new ph(o),Id(t,h)),t=h}}}var ma=class{constructor(e,t){this.seq=[],this.map={};let n=e.getProgramParameter(t,e.ACTIVE_UNIFORMS);for(let r=0;r<n;++r){let a=e.getActiveUniform(t,r);im(a,e.getUniformLocation(t,a.name),this)}}setValue(e,t,n,r){let a=this.map[t];a!==void 0&&a.setValue(e,n,r)}setOptional(e,t,n){let r=t[n];r!==void 0&&this.setValue(e,n,r)}static upload(e,t,n,r){for(let a=0,s=t.length;a!==s;++a){let o=t[a],c=n[o.id];c.needsUpdate!==!1&&o.setValue(e,c.value,r)}}static seqWithValue(e,t){let n=[];for(let r=0,a=e.length;r!==a;++r){let s=e[r];s.id in t&&n.push(s)}return n}};function Pd(i,e,t){let n=i.createShader(e);return i.shaderSource(n,t),i.compileShader(n),n}var rm=0,Ld=new et;function Dd(i,e,t){let n=i.getShaderParameter(e,i.COMPILE_STATUS),r=(i.getShaderInfoLog(e)||"").trim();if(n&&r==="")return"";let a=/ERROR: 0:(\d+)/.exec(r);if(a){let s=parseInt(a[1]);return t.toUpperCase()+`

`+r+`

`+(function(o,c){let l=o.split(`
`),h=[],u=Math.max(c-6,0),d=Math.min(c+6,l.length);for(let p=u;p<d;p++){let m=p+1;h.push(`${m===c?">":" "} ${m}: ${l[p]}`)}return h.join(`
`)})(i.getShaderSource(e),s)}return r}function am(i,e){let t=(function(n){ht._getMatrix(Ld,ht.workingColorSpace,n);let r=`mat3( ${Ld.elements.map(a=>a.toFixed(4))} )`;switch(ht.getTransfer(n)){case Oa:return[r,"LinearTransferOETF"];case ft:return[r,"sRGBTransferOETF"];default:return console.warn("THREE.WebGLProgram: Unsupported color space: ",n),[r,"LinearTransferOETF"]}})(e);return[`vec4 ${i}( vec4 value ) {`,`	return ${t[1]}( vec4( value.rgb * ${t[0]}, value.a ) );`,"}"].join(`
`)}function sm(i,e){let t;switch(e){case Wu:t="Linear";break;case Xu:t="Reinhard";break;case ju:t="Cineon";break;case Wo:t="ACESFilmic";break;case Yu:t="AgX";break;case Zu:t="Neutral";break;case qu:t="Custom";break;default:console.warn("THREE.WebGLProgram: Unsupported toneMapping:",e),t="Linear"}return"vec3 "+i+"( vec3 color ) { return "+t+"ToneMapping( color ); }"}var al=new E;function om(){return ht.getLuminanceCoefficients(al),["float luminance( const in vec3 rgb ) {",`	const vec3 weights = vec3( ${al.x.toFixed(4)}, ${al.y.toFixed(4)}, ${al.z.toFixed(4)} );`,"	return dot( weights, rgb );","}"].join(`
`)}function ps(i){return i!==""}function Ud(i,e){let t=e.numSpotLightShadows+e.numSpotLightMaps-e.numSpotLightShadowsWithMaps;return i.replace(/NUM_DIR_LIGHTS/g,e.numDirLights).replace(/NUM_SPOT_LIGHTS/g,e.numSpotLights).replace(/NUM_SPOT_LIGHT_MAPS/g,e.numSpotLightMaps).replace(/NUM_SPOT_LIGHT_COORDS/g,t).replace(/NUM_RECT_AREA_LIGHTS/g,e.numRectAreaLights).replace(/NUM_POINT_LIGHTS/g,e.numPointLights).replace(/NUM_HEMI_LIGHTS/g,e.numHemiLights).replace(/NUM_DIR_LIGHT_SHADOWS/g,e.numDirLightShadows).replace(/NUM_SPOT_LIGHT_SHADOWS_WITH_MAPS/g,e.numSpotLightShadowsWithMaps).replace(/NUM_SPOT_LIGHT_SHADOWS/g,e.numSpotLightShadows).replace(/NUM_POINT_LIGHT_SHADOWS/g,e.numPointLightShadows)}function Nd(i,e){return i.replace(/NUM_CLIPPING_PLANES/g,e.numClippingPlanes).replace(/UNION_CLIPPING_PLANES/g,e.numClippingPlanes-e.numClipIntersection)}var lm=/^[ \t]*#include +<([\w\d./]+)>/gm;function fh(i){return i.replace(lm,hm)}var cm=new Map;function hm(i,e){let t=nt[e];if(t===void 0){let n=cm.get(e);if(n===void 0)throw new Error("Can not resolve #include <"+e+">");t=nt[n],console.warn('THREE.WebGLRenderer: Shader chunk "%s" has been deprecated. Use "%s" instead.',e,n)}return fh(t)}var um=/#pragma unroll_loop_start\s+for\s*\(\s*int\s+i\s*=\s*(\d+)\s*;\s*i\s*<\s*(\d+)\s*;\s*i\s*\+\+\s*\)\s*{([\s\S]+?)}\s+#pragma unroll_loop_end/g;function Fd(i){return i.replace(um,dm)}function dm(i,e,t,n){let r="";for(let a=parseInt(e);a<parseInt(t);a++)r+=n.replace(/\[\s*i\s*\]/g,"[ "+a+" ]").replace(/UNROLLED_LOOP_INDEX/g,a);return r}function Od(i){let e=`precision ${i.precision} float;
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
#define LOW_PRECISION`),e}function pm(i,e,t,n){let r=i.getContext(),a=t.defines,s=t.vertexShader,o=t.fragmentShader,c=(function(K){let V="SHADOWMAP_TYPE_BASIC";return K.shadowMapType===pc?V="SHADOWMAP_TYPE_PCF":K.shadowMapType===xu?V="SHADOWMAP_TYPE_PCF_SOFT":K.shadowMapType===li&&(V="SHADOWMAP_TYPE_VSM"),V})(t),l=(function(K){let V="ENVMAP_TYPE_CUBE";if(K.envMap)switch(K.envMapMode){case ha:case wr:V="ENVMAP_TYPE_CUBE";break;case ls:V="ENVMAP_TYPE_CUBE_UV"}return V})(t),h=(function(K){let V="ENVMAP_MODE_REFLECTION";return K.envMap&&K.envMapMode===wr&&(V="ENVMAP_MODE_REFRACTION"),V})(t),u=(function(K){let V="ENVMAP_BLENDING_NONE";if(K.envMap)switch(K.combine){case Hu:V="ENVMAP_BLENDING_MULTIPLY";break;case Gu:V="ENVMAP_BLENDING_MIX";break;case Vu:V="ENVMAP_BLENDING_ADD"}return V})(t),d=(function(K){let V=K.envMapCubeUVHeight;if(V===null)return null;let ae=Math.log2(V)-2,X=1/V;return{texelWidth:1/(3*Math.max(Math.pow(2,ae),112)),texelHeight:X,maxMip:ae}})(t),p=(function(K){return[K.extensionClipCullDistance?"#extension GL_ANGLE_clip_cull_distance : require":"",K.extensionMultiDraw?"#extension GL_ANGLE_multi_draw : require":""].filter(ps).join(`
`)})(t),m=(function(K){let V=[];for(let ae in K){let X=K[ae];X!==!1&&V.push("#define "+ae+" "+X)}return V.join(`
`)})(a),v=r.createProgram(),f,g,y=t.glslVersion?"#version "+t.glslVersion+`
`:"";t.isRawShaderMaterial?(f=["#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,m].filter(ps).join(`
`),f.length>0&&(f+=`
`),g=["#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,m].filter(ps).join(`
`),g.length>0&&(g+=`
`)):(f=[Od(t),"#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,m,t.extensionClipCullDistance?"#define USE_CLIP_DISTANCE":"",t.batching?"#define USE_BATCHING":"",t.batchingColor?"#define USE_BATCHING_COLOR":"",t.instancing?"#define USE_INSTANCING":"",t.instancingColor?"#define USE_INSTANCING_COLOR":"",t.instancingMorph?"#define USE_INSTANCING_MORPH":"",t.useFog&&t.fog?"#define USE_FOG":"",t.useFog&&t.fogExp2?"#define FOG_EXP2":"",t.map?"#define USE_MAP":"",t.envMap?"#define USE_ENVMAP":"",t.envMap?"#define "+h:"",t.lightMap?"#define USE_LIGHTMAP":"",t.aoMap?"#define USE_AOMAP":"",t.bumpMap?"#define USE_BUMPMAP":"",t.normalMap?"#define USE_NORMALMAP":"",t.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",t.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",t.displacementMap?"#define USE_DISPLACEMENTMAP":"",t.emissiveMap?"#define USE_EMISSIVEMAP":"",t.anisotropy?"#define USE_ANISOTROPY":"",t.anisotropyMap?"#define USE_ANISOTROPYMAP":"",t.clearcoatMap?"#define USE_CLEARCOATMAP":"",t.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",t.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",t.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",t.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",t.specularMap?"#define USE_SPECULARMAP":"",t.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",t.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",t.roughnessMap?"#define USE_ROUGHNESSMAP":"",t.metalnessMap?"#define USE_METALNESSMAP":"",t.alphaMap?"#define USE_ALPHAMAP":"",t.alphaHash?"#define USE_ALPHAHASH":"",t.transmission?"#define USE_TRANSMISSION":"",t.transmissionMap?"#define USE_TRANSMISSIONMAP":"",t.thicknessMap?"#define USE_THICKNESSMAP":"",t.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",t.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",t.mapUv?"#define MAP_UV "+t.mapUv:"",t.alphaMapUv?"#define ALPHAMAP_UV "+t.alphaMapUv:"",t.lightMapUv?"#define LIGHTMAP_UV "+t.lightMapUv:"",t.aoMapUv?"#define AOMAP_UV "+t.aoMapUv:"",t.emissiveMapUv?"#define EMISSIVEMAP_UV "+t.emissiveMapUv:"",t.bumpMapUv?"#define BUMPMAP_UV "+t.bumpMapUv:"",t.normalMapUv?"#define NORMALMAP_UV "+t.normalMapUv:"",t.displacementMapUv?"#define DISPLACEMENTMAP_UV "+t.displacementMapUv:"",t.metalnessMapUv?"#define METALNESSMAP_UV "+t.metalnessMapUv:"",t.roughnessMapUv?"#define ROUGHNESSMAP_UV "+t.roughnessMapUv:"",t.anisotropyMapUv?"#define ANISOTROPYMAP_UV "+t.anisotropyMapUv:"",t.clearcoatMapUv?"#define CLEARCOATMAP_UV "+t.clearcoatMapUv:"",t.clearcoatNormalMapUv?"#define CLEARCOAT_NORMALMAP_UV "+t.clearcoatNormalMapUv:"",t.clearcoatRoughnessMapUv?"#define CLEARCOAT_ROUGHNESSMAP_UV "+t.clearcoatRoughnessMapUv:"",t.iridescenceMapUv?"#define IRIDESCENCEMAP_UV "+t.iridescenceMapUv:"",t.iridescenceThicknessMapUv?"#define IRIDESCENCE_THICKNESSMAP_UV "+t.iridescenceThicknessMapUv:"",t.sheenColorMapUv?"#define SHEEN_COLORMAP_UV "+t.sheenColorMapUv:"",t.sheenRoughnessMapUv?"#define SHEEN_ROUGHNESSMAP_UV "+t.sheenRoughnessMapUv:"",t.specularMapUv?"#define SPECULARMAP_UV "+t.specularMapUv:"",t.specularColorMapUv?"#define SPECULAR_COLORMAP_UV "+t.specularColorMapUv:"",t.specularIntensityMapUv?"#define SPECULAR_INTENSITYMAP_UV "+t.specularIntensityMapUv:"",t.transmissionMapUv?"#define TRANSMISSIONMAP_UV "+t.transmissionMapUv:"",t.thicknessMapUv?"#define THICKNESSMAP_UV "+t.thicknessMapUv:"",t.vertexTangents&&t.flatShading===!1?"#define USE_TANGENT":"",t.vertexColors?"#define USE_COLOR":"",t.vertexAlphas?"#define USE_COLOR_ALPHA":"",t.vertexUv1s?"#define USE_UV1":"",t.vertexUv2s?"#define USE_UV2":"",t.vertexUv3s?"#define USE_UV3":"",t.pointsUvs?"#define USE_POINTS_UV":"",t.flatShading?"#define FLAT_SHADED":"",t.skinning?"#define USE_SKINNING":"",t.morphTargets?"#define USE_MORPHTARGETS":"",t.morphNormals&&t.flatShading===!1?"#define USE_MORPHNORMALS":"",t.morphColors?"#define USE_MORPHCOLORS":"",t.morphTargetsCount>0?"#define MORPHTARGETS_TEXTURE_STRIDE "+t.morphTextureStride:"",t.morphTargetsCount>0?"#define MORPHTARGETS_COUNT "+t.morphTargetsCount:"",t.doubleSided?"#define DOUBLE_SIDED":"",t.flipSided?"#define FLIP_SIDED":"",t.shadowMapEnabled?"#define USE_SHADOWMAP":"",t.shadowMapEnabled?"#define "+c:"",t.sizeAttenuation?"#define USE_SIZEATTENUATION":"",t.numLightProbes>0?"#define USE_LIGHT_PROBES":"",t.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",t.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 modelMatrix;","uniform mat4 modelViewMatrix;","uniform mat4 projectionMatrix;","uniform mat4 viewMatrix;","uniform mat3 normalMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;","#ifdef USE_INSTANCING","	attribute mat4 instanceMatrix;","#endif","#ifdef USE_INSTANCING_COLOR","	attribute vec3 instanceColor;","#endif","#ifdef USE_INSTANCING_MORPH","	uniform sampler2D morphTexture;","#endif","attribute vec3 position;","attribute vec3 normal;","attribute vec2 uv;","#ifdef USE_UV1","	attribute vec2 uv1;","#endif","#ifdef USE_UV2","	attribute vec2 uv2;","#endif","#ifdef USE_UV3","	attribute vec2 uv3;","#endif","#ifdef USE_TANGENT","	attribute vec4 tangent;","#endif","#if defined( USE_COLOR_ALPHA )","	attribute vec4 color;","#elif defined( USE_COLOR )","	attribute vec3 color;","#endif","#ifdef USE_SKINNING","	attribute vec4 skinIndex;","	attribute vec4 skinWeight;","#endif",`
`].filter(ps).join(`
`),g=[Od(t),"#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,m,t.useFog&&t.fog?"#define USE_FOG":"",t.useFog&&t.fogExp2?"#define FOG_EXP2":"",t.alphaToCoverage?"#define ALPHA_TO_COVERAGE":"",t.map?"#define USE_MAP":"",t.matcap?"#define USE_MATCAP":"",t.envMap?"#define USE_ENVMAP":"",t.envMap?"#define "+l:"",t.envMap?"#define "+h:"",t.envMap?"#define "+u:"",d?"#define CUBEUV_TEXEL_WIDTH "+d.texelWidth:"",d?"#define CUBEUV_TEXEL_HEIGHT "+d.texelHeight:"",d?"#define CUBEUV_MAX_MIP "+d.maxMip+".0":"",t.lightMap?"#define USE_LIGHTMAP":"",t.aoMap?"#define USE_AOMAP":"",t.bumpMap?"#define USE_BUMPMAP":"",t.normalMap?"#define USE_NORMALMAP":"",t.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",t.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",t.emissiveMap?"#define USE_EMISSIVEMAP":"",t.anisotropy?"#define USE_ANISOTROPY":"",t.anisotropyMap?"#define USE_ANISOTROPYMAP":"",t.clearcoat?"#define USE_CLEARCOAT":"",t.clearcoatMap?"#define USE_CLEARCOATMAP":"",t.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",t.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",t.dispersion?"#define USE_DISPERSION":"",t.iridescence?"#define USE_IRIDESCENCE":"",t.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",t.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",t.specularMap?"#define USE_SPECULARMAP":"",t.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",t.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",t.roughnessMap?"#define USE_ROUGHNESSMAP":"",t.metalnessMap?"#define USE_METALNESSMAP":"",t.alphaMap?"#define USE_ALPHAMAP":"",t.alphaTest?"#define USE_ALPHATEST":"",t.alphaHash?"#define USE_ALPHAHASH":"",t.sheen?"#define USE_SHEEN":"",t.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",t.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",t.transmission?"#define USE_TRANSMISSION":"",t.transmissionMap?"#define USE_TRANSMISSIONMAP":"",t.thicknessMap?"#define USE_THICKNESSMAP":"",t.vertexTangents&&t.flatShading===!1?"#define USE_TANGENT":"",t.vertexColors||t.instancingColor||t.batchingColor?"#define USE_COLOR":"",t.vertexAlphas?"#define USE_COLOR_ALPHA":"",t.vertexUv1s?"#define USE_UV1":"",t.vertexUv2s?"#define USE_UV2":"",t.vertexUv3s?"#define USE_UV3":"",t.pointsUvs?"#define USE_POINTS_UV":"",t.gradientMap?"#define USE_GRADIENTMAP":"",t.flatShading?"#define FLAT_SHADED":"",t.doubleSided?"#define DOUBLE_SIDED":"",t.flipSided?"#define FLIP_SIDED":"",t.shadowMapEnabled?"#define USE_SHADOWMAP":"",t.shadowMapEnabled?"#define "+c:"",t.premultipliedAlpha?"#define PREMULTIPLIED_ALPHA":"",t.numLightProbes>0?"#define USE_LIGHT_PROBES":"",t.decodeVideoTexture?"#define DECODE_VIDEO_TEXTURE":"",t.decodeVideoTextureEmissive?"#define DECODE_VIDEO_TEXTURE_EMISSIVE":"",t.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",t.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 viewMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;",t.toneMapping!==Di?"#define TONE_MAPPING":"",t.toneMapping!==Di?nt.tonemapping_pars_fragment:"",t.toneMapping!==Di?sm("toneMapping",t.toneMapping):"",t.dithering?"#define DITHERING":"",t.opaque?"#define OPAQUE":"",nt.colorspace_pars_fragment,am("linearToOutputTexel",t.outputColorSpace),om(),t.useDepthPacking?"#define DEPTH_PACKING "+t.depthPacking:"",`
`].filter(ps).join(`
`)),s=fh(s),s=Ud(s,t),s=Nd(s,t),o=fh(o),o=Ud(o,t),o=Nd(o,t),s=Fd(s),o=Fd(o),t.isRawShaderMaterial!==!0&&(y=`#version 300 es
`,f=[p,"#define attribute in","#define varying out","#define texture2D texture"].join(`
`)+`
`+f,g=["#define varying in",t.glslVersion===Qc?"":"layout(location = 0) out highp vec4 pc_fragColor;",t.glslVersion===Qc?"":"#define gl_FragColor pc_fragColor","#define gl_FragDepthEXT gl_FragDepth","#define texture2D texture","#define textureCube texture","#define texture2DProj textureProj","#define texture2DLodEXT textureLod","#define texture2DProjLodEXT textureProjLod","#define textureCubeLodEXT textureLod","#define texture2DGradEXT textureGrad","#define texture2DProjGradEXT textureProjGrad","#define textureCubeGradEXT textureGrad"].join(`
`)+`
`+g);let x=y+f+s,S=y+g+o,R=Pd(r,r.VERTEX_SHADER,x),C=Pd(r,r.FRAGMENT_SHADER,S);function U(K){if(i.debug.checkShaderErrors){let V=r.getProgramInfoLog(v)||"",ae=r.getShaderInfoLog(R)||"",X=r.getShaderInfoLog(C)||"",Q=V.trim(),$=ae.trim(),me=X.trim(),ie=!0,Te=!0;if(r.getProgramParameter(v,r.LINK_STATUS)===!1)if(ie=!1,typeof i.debug.onShaderError=="function")i.debug.onShaderError(r,v,R,C);else{let ze=Dd(r,R,"vertex"),Ne=Dd(r,C,"fragment");console.error("THREE.WebGLProgram: Shader Error "+r.getError()+" - VALIDATE_STATUS "+r.getProgramParameter(v,r.VALIDATE_STATUS)+`

Material Name: `+K.name+`
Material Type: `+K.type+`

Program Info Log: `+Q+`
`+ze+`
`+Ne)}else Q!==""?console.warn("THREE.WebGLProgram: Program Info Log:",Q):$!==""&&me!==""||(Te=!1);Te&&(K.diagnostics={runnable:ie,programLog:Q,vertexShader:{log:$,prefix:f},fragmentShader:{log:me,prefix:g}})}r.deleteShader(R),r.deleteShader(C),k=new ma(r,v),D=(function(V,ae){let X={},Q=V.getProgramParameter(ae,V.ACTIVE_ATTRIBUTES);for(let $=0;$<Q;$++){let me=V.getActiveAttrib(ae,$),ie=me.name,Te=1;me.type===V.FLOAT_MAT2&&(Te=2),me.type===V.FLOAT_MAT3&&(Te=3),me.type===V.FLOAT_MAT4&&(Te=4),X[ie]={type:me.type,location:V.getAttribLocation(ae,ie),locationSize:Te}}return X})(r,v)}let k,D;r.attachShader(v,R),r.attachShader(v,C),t.index0AttributeName!==void 0?r.bindAttribLocation(v,0,t.index0AttributeName):t.morphTargets===!0&&r.bindAttribLocation(v,0,"position"),r.linkProgram(v),this.getUniforms=function(){return k===void 0&&U(this),k},this.getAttributes=function(){return D===void 0&&U(this),D};let J=t.rendererExtensionParallelShaderCompile===!1;return this.isReady=function(){return J===!1&&(J=r.getProgramParameter(v,37297)),J},this.destroy=function(){n.releaseStatesOfProgram(this),r.deleteProgram(v),this.program=void 0},this.type=t.shaderType,this.name=t.shaderName,this.id=rm++,this.cacheKey=e,this.usedTimes=1,this.program=v,this.vertexShader=R,this.fragmentShader=C,this}var fm=0,mh=class{constructor(){this.shaderCache=new Map,this.materialCache=new Map}update(e){let t=e.vertexShader,n=e.fragmentShader,r=this._getShaderStage(t),a=this._getShaderStage(n),s=this._getShaderCacheForMaterial(e);return s.has(r)===!1&&(s.add(r),r.usedTimes++),s.has(a)===!1&&(s.add(a),a.usedTimes++),this}remove(e){let t=this.materialCache.get(e);for(let n of t)n.usedTimes--,n.usedTimes===0&&this.shaderCache.delete(n.code);return this.materialCache.delete(e),this}getVertexShaderID(e){return this._getShaderStage(e.vertexShader).id}getFragmentShaderID(e){return this._getShaderStage(e.fragmentShader).id}dispose(){this.shaderCache.clear(),this.materialCache.clear()}_getShaderCacheForMaterial(e){let t=this.materialCache,n=t.get(e);return n===void 0&&(n=new Set,t.set(e,n)),n}_getShaderStage(e){let t=this.shaderCache,n=t.get(e);return n===void 0&&(n=new gh(e),t.set(e,n)),n}},gh=class{constructor(e){this.id=fm++,this.code=e,this.usedTimes=0}};function mm(i,e,t,n,r,a,s){let o=new Ha,c=new mh,l=new Set,h=[],u=r.logarithmicDepthBuffer,d=r.vertexTextures,p=r.precision,m={MeshDepthMaterial:"depth",MeshDistanceMaterial:"distanceRGBA",MeshNormalMaterial:"normal",MeshBasicMaterial:"basic",MeshLambertMaterial:"lambert",MeshPhongMaterial:"phong",MeshToonMaterial:"toon",MeshStandardMaterial:"physical",MeshPhysicalMaterial:"physical",MeshMatcapMaterial:"matcap",LineBasicMaterial:"basic",LineDashedMaterial:"dashed",PointsMaterial:"points",ShadowMaterial:"shadow",SpriteMaterial:"sprite"};function v(f){return l.add(f),f===0?"uv":`uv${f}`}return{getParameters:function(f,g,y,x,S){let R=x.fog,C=S.geometry,U=f.isMeshStandardMaterial?x.environment:null,k=(f.isMeshStandardMaterial?t:e).get(f.envMap||U),D=k&&k.mapping===ls?k.image.height:null,J=m[f.type];f.precision!==null&&(p=r.getMaxPrecision(f.precision),p!==f.precision&&console.warn("THREE.WebGLProgram.getParameters:",f.precision,"not supported, using",p,"instead."));let K=C.morphAttributes.position||C.morphAttributes.normal||C.morphAttributes.color,V=K!==void 0?K.length:0,ae,X,Q,$,me=0;if(C.morphAttributes.position!==void 0&&(me=1),C.morphAttributes.normal!==void 0&&(me=2),C.morphAttributes.color!==void 0&&(me=3),J){let wt=ui[J];ae=wt.vertexShader,X=wt.fragmentShader}else ae=f.vertexShader,X=f.fragmentShader,c.update(f),Q=c.getVertexShaderID(f),$=c.getFragmentShaderID(f);let ie=i.getRenderTarget(),Te=i.state.buffers.depth.getReversed(),ze=S.isInstancedMesh===!0,Ne=S.isBatchedMesh===!0,Oe=!!f.map,le=!!f.matcap,se=!!k,ne=!!f.aoMap,Be=!!f.lightMap,je=!!f.bumpMap,T=!!f.normalMap,b=!!f.displacementMap,z=!!f.emissiveMap,N=!!f.metalnessMap,M=!!f.roughnessMap,w=f.anisotropy>0,B=f.clearcoat>0,P=f.dispersion>0,te=f.iridescence>0,j=f.sheen>0,Z=f.transmission>0,de=w&&!!f.anisotropyMap,_e=B&&!!f.clearcoatMap,ue=B&&!!f.clearcoatNormalMap,Re=B&&!!f.clearcoatRoughnessMap,Fe=te&&!!f.iridescenceMap,Ie=te&&!!f.iridescenceThicknessMap,qe=j&&!!f.sheenColorMap,lt=j&&!!f.sheenRoughnessMap,Ye=!!f.specularMap,Ae=!!f.specularColorMap,Ge=!!f.specularIntensityMap,Ue=Z&&!!f.transmissionMap,rt=Z&&!!f.thicknessMap,Ee=!!f.gradientMap,at=!!f.alphaMap,$e=f.alphaTest>0,Et=!!f.alphaHash,vt=!!f.extensions,O=Di;f.toneMapped&&(ie!==null&&ie.isXRRenderTarget!==!0||(O=i.toneMapping));let ut={shaderID:J,shaderType:f.type,shaderName:f.name,vertexShader:ae,fragmentShader:X,defines:f.defines,customVertexShaderID:Q,customFragmentShaderID:$,isRawShaderMaterial:f.isRawShaderMaterial===!0,glslVersion:f.glslVersion,precision:p,batching:Ne,batchingColor:Ne&&S._colorsTexture!==null,instancing:ze,instancingColor:ze&&S.instanceColor!==null,instancingMorph:ze&&S.morphTexture!==null,supportsVertexTextures:d,outputColorSpace:ie===null?i.outputColorSpace:ie.isXRRenderTarget===!0?ie.texture.colorSpace:xr,alphaToCoverage:!!f.alphaToCoverage,map:Oe,matcap:le,envMap:se,envMapMode:se&&k.mapping,envMapCubeUVHeight:D,aoMap:ne,lightMap:Be,bumpMap:je,normalMap:T,displacementMap:d&&b,emissiveMap:z,normalMapObjectSpace:T&&f.normalMapType===nd,normalMapTangentSpace:T&&f.normalMapType===td,metalnessMap:N,roughnessMap:M,anisotropy:w,anisotropyMap:de,clearcoat:B,clearcoatMap:_e,clearcoatNormalMap:ue,clearcoatRoughnessMap:Re,dispersion:P,iridescence:te,iridescenceMap:Fe,iridescenceThicknessMap:Ie,sheen:j,sheenColorMap:qe,sheenRoughnessMap:lt,specularMap:Ye,specularColorMap:Ae,specularIntensityMap:Ge,transmission:Z,transmissionMap:Ue,thicknessMap:rt,gradientMap:Ee,opaque:f.transparent===!1&&f.blending===Er&&f.alphaToCoverage===!1,alphaMap:at,alphaTest:$e,alphaHash:Et,combine:f.combine,mapUv:Oe&&v(f.map.channel),aoMapUv:ne&&v(f.aoMap.channel),lightMapUv:Be&&v(f.lightMap.channel),bumpMapUv:je&&v(f.bumpMap.channel),normalMapUv:T&&v(f.normalMap.channel),displacementMapUv:b&&v(f.displacementMap.channel),emissiveMapUv:z&&v(f.emissiveMap.channel),metalnessMapUv:N&&v(f.metalnessMap.channel),roughnessMapUv:M&&v(f.roughnessMap.channel),anisotropyMapUv:de&&v(f.anisotropyMap.channel),clearcoatMapUv:_e&&v(f.clearcoatMap.channel),clearcoatNormalMapUv:ue&&v(f.clearcoatNormalMap.channel),clearcoatRoughnessMapUv:Re&&v(f.clearcoatRoughnessMap.channel),iridescenceMapUv:Fe&&v(f.iridescenceMap.channel),iridescenceThicknessMapUv:Ie&&v(f.iridescenceThicknessMap.channel),sheenColorMapUv:qe&&v(f.sheenColorMap.channel),sheenRoughnessMapUv:lt&&v(f.sheenRoughnessMap.channel),specularMapUv:Ye&&v(f.specularMap.channel),specularColorMapUv:Ae&&v(f.specularColorMap.channel),specularIntensityMapUv:Ge&&v(f.specularIntensityMap.channel),transmissionMapUv:Ue&&v(f.transmissionMap.channel),thicknessMapUv:rt&&v(f.thicknessMap.channel),alphaMapUv:at&&v(f.alphaMap.channel),vertexTangents:!!C.attributes.tangent&&(T||w),vertexColors:f.vertexColors,vertexAlphas:f.vertexColors===!0&&!!C.attributes.color&&C.attributes.color.itemSize===4,pointsUvs:S.isPoints===!0&&!!C.attributes.uv&&(Oe||at),fog:!!R,useFog:f.fog===!0,fogExp2:!!R&&R.isFogExp2,flatShading:f.flatShading===!0&&f.wireframe===!1,sizeAttenuation:f.sizeAttenuation===!0,logarithmicDepthBuffer:u,reversedDepthBuffer:Te,skinning:S.isSkinnedMesh===!0,morphTargets:C.morphAttributes.position!==void 0,morphNormals:C.morphAttributes.normal!==void 0,morphColors:C.morphAttributes.color!==void 0,morphTargetsCount:V,morphTextureStride:me,numDirLights:g.directional.length,numPointLights:g.point.length,numSpotLights:g.spot.length,numSpotLightMaps:g.spotLightMap.length,numRectAreaLights:g.rectArea.length,numHemiLights:g.hemi.length,numDirLightShadows:g.directionalShadowMap.length,numPointLightShadows:g.pointShadowMap.length,numSpotLightShadows:g.spotShadowMap.length,numSpotLightShadowsWithMaps:g.numSpotLightShadowsWithMaps,numLightProbes:g.numLightProbes,numClippingPlanes:s.numPlanes,numClipIntersection:s.numIntersection,dithering:f.dithering,shadowMapEnabled:i.shadowMap.enabled&&y.length>0,shadowMapType:i.shadowMap.type,toneMapping:O,decodeVideoTexture:Oe&&f.map.isVideoTexture===!0&&ht.getTransfer(f.map.colorSpace)===ft,decodeVideoTextureEmissive:z&&f.emissiveMap.isVideoTexture===!0&&ht.getTransfer(f.emissiveMap.colorSpace)===ft,premultipliedAlpha:f.premultipliedAlpha,doubleSided:f.side===Pt,flipSided:f.side===zt,useDepthPacking:f.depthPacking>=0,depthPacking:f.depthPacking||0,index0AttributeName:f.index0AttributeName,extensionClipCullDistance:vt&&f.extensions.clipCullDistance===!0&&n.has("WEBGL_clip_cull_distance"),extensionMultiDraw:(vt&&f.extensions.multiDraw===!0||Ne)&&n.has("WEBGL_multi_draw"),rendererExtensionParallelShaderCompile:n.has("KHR_parallel_shader_compile"),customProgramCacheKey:f.customProgramCacheKey()};return ut.vertexUv1s=l.has(1),ut.vertexUv2s=l.has(2),ut.vertexUv3s=l.has(3),l.clear(),ut},getProgramCacheKey:function(f){let g=[];if(f.shaderID?g.push(f.shaderID):(g.push(f.customVertexShaderID),g.push(f.customFragmentShaderID)),f.defines!==void 0)for(let y in f.defines)g.push(y),g.push(f.defines[y]);return f.isRawShaderMaterial===!1&&((function(y,x){y.push(x.precision),y.push(x.outputColorSpace),y.push(x.envMapMode),y.push(x.envMapCubeUVHeight),y.push(x.mapUv),y.push(x.alphaMapUv),y.push(x.lightMapUv),y.push(x.aoMapUv),y.push(x.bumpMapUv),y.push(x.normalMapUv),y.push(x.displacementMapUv),y.push(x.emissiveMapUv),y.push(x.metalnessMapUv),y.push(x.roughnessMapUv),y.push(x.anisotropyMapUv),y.push(x.clearcoatMapUv),y.push(x.clearcoatNormalMapUv),y.push(x.clearcoatRoughnessMapUv),y.push(x.iridescenceMapUv),y.push(x.iridescenceThicknessMapUv),y.push(x.sheenColorMapUv),y.push(x.sheenRoughnessMapUv),y.push(x.specularMapUv),y.push(x.specularColorMapUv),y.push(x.specularIntensityMapUv),y.push(x.transmissionMapUv),y.push(x.thicknessMapUv),y.push(x.combine),y.push(x.fogExp2),y.push(x.sizeAttenuation),y.push(x.morphTargetsCount),y.push(x.morphAttributeCount),y.push(x.numDirLights),y.push(x.numPointLights),y.push(x.numSpotLights),y.push(x.numSpotLightMaps),y.push(x.numHemiLights),y.push(x.numRectAreaLights),y.push(x.numDirLightShadows),y.push(x.numPointLightShadows),y.push(x.numSpotLightShadows),y.push(x.numSpotLightShadowsWithMaps),y.push(x.numLightProbes),y.push(x.shadowMapType),y.push(x.toneMapping),y.push(x.numClippingPlanes),y.push(x.numClipIntersection),y.push(x.depthPacking)})(g,f),(function(y,x){o.disableAll(),x.supportsVertexTextures&&o.enable(0),x.instancing&&o.enable(1),x.instancingColor&&o.enable(2),x.instancingMorph&&o.enable(3),x.matcap&&o.enable(4),x.envMap&&o.enable(5),x.normalMapObjectSpace&&o.enable(6),x.normalMapTangentSpace&&o.enable(7),x.clearcoat&&o.enable(8),x.iridescence&&o.enable(9),x.alphaTest&&o.enable(10),x.vertexColors&&o.enable(11),x.vertexAlphas&&o.enable(12),x.vertexUv1s&&o.enable(13),x.vertexUv2s&&o.enable(14),x.vertexUv3s&&o.enable(15),x.vertexTangents&&o.enable(16),x.anisotropy&&o.enable(17),x.alphaHash&&o.enable(18),x.batching&&o.enable(19),x.dispersion&&o.enable(20),x.batchingColor&&o.enable(21),x.gradientMap&&o.enable(22),y.push(o.mask),o.disableAll(),x.fog&&o.enable(0),x.useFog&&o.enable(1),x.flatShading&&o.enable(2),x.logarithmicDepthBuffer&&o.enable(3),x.reversedDepthBuffer&&o.enable(4),x.skinning&&o.enable(5),x.morphTargets&&o.enable(6),x.morphNormals&&o.enable(7),x.morphColors&&o.enable(8),x.premultipliedAlpha&&o.enable(9),x.shadowMapEnabled&&o.enable(10),x.doubleSided&&o.enable(11),x.flipSided&&o.enable(12),x.useDepthPacking&&o.enable(13),x.dithering&&o.enable(14),x.transmission&&o.enable(15),x.sheen&&o.enable(16),x.opaque&&o.enable(17),x.pointsUvs&&o.enable(18),x.decodeVideoTexture&&o.enable(19),x.decodeVideoTextureEmissive&&o.enable(20),x.alphaToCoverage&&o.enable(21),y.push(o.mask)})(g,f),g.push(i.outputColorSpace)),g.push(f.customProgramCacheKey),g.join()},getUniforms:function(f){let g=m[f.type],y;if(g){let x=ui[g];y=pd.clone(x.uniforms)}else y=f.uniforms;return y},acquireProgram:function(f,g){let y;for(let x=0,S=h.length;x<S;x++){let R=h[x];if(R.cacheKey===g){y=R,++y.usedTimes;break}}return y===void 0&&(y=new pm(i,g,f,a),h.push(y)),y},releaseProgram:function(f){if(--f.usedTimes===0){let g=h.indexOf(f);h[g]=h[h.length-1],h.pop(),f.destroy()}},releaseShaderCache:function(f){c.remove(f)},programs:h,dispose:function(){c.dispose()}}}function gm(){let i=new WeakMap;return{has:function(e){return i.has(e)},get:function(e){let t=i.get(e);return t===void 0&&(t={},i.set(e,t)),t},remove:function(e){i.delete(e)},update:function(e,t,n){i.get(e)[t]=n},dispose:function(){i=new WeakMap}}}function vm(i,e){return i.groupOrder!==e.groupOrder?i.groupOrder-e.groupOrder:i.renderOrder!==e.renderOrder?i.renderOrder-e.renderOrder:i.material.id!==e.material.id?i.material.id-e.material.id:i.z!==e.z?i.z-e.z:i.id-e.id}function Bd(i,e){return i.groupOrder!==e.groupOrder?i.groupOrder-e.groupOrder:i.renderOrder!==e.renderOrder?i.renderOrder-e.renderOrder:i.z!==e.z?e.z-i.z:i.id-e.id}function kd(){let i=[],e=0,t=[],n=[],r=[];function a(s,o,c,l,h,u){let d=i[e];return d===void 0?(d={id:s.id,object:s,geometry:o,material:c,groupOrder:l,renderOrder:s.renderOrder,z:h,group:u},i[e]=d):(d.id=s.id,d.object=s,d.geometry=o,d.material=c,d.groupOrder=l,d.renderOrder=s.renderOrder,d.z=h,d.group=u),e++,d}return{opaque:t,transmissive:n,transparent:r,init:function(){e=0,t.length=0,n.length=0,r.length=0},push:function(s,o,c,l,h,u){let d=a(s,o,c,l,h,u);c.transmission>0?n.push(d):c.transparent===!0?r.push(d):t.push(d)},unshift:function(s,o,c,l,h,u){let d=a(s,o,c,l,h,u);c.transmission>0?n.unshift(d):c.transparent===!0?r.unshift(d):t.unshift(d)},finish:function(){for(let s=e,o=i.length;s<o;s++){let c=i[s];if(c.id===null)break;c.id=null,c.object=null,c.geometry=null,c.material=null,c.group=null}},sort:function(s,o){t.length>1&&t.sort(s||vm),n.length>1&&n.sort(o||Bd),r.length>1&&r.sort(o||Bd)}}}function _m(){let i=new WeakMap;return{get:function(e,t){let n=i.get(e),r;return n===void 0?(r=new kd,i.set(e,[r])):t>=n.length?(r=new kd,n.push(r)):r=n[t],r},dispose:function(){i=new WeakMap}}}function ym(){let i={};return{get:function(e){if(i[e.id]!==void 0)return i[e.id];let t;switch(e.type){case"DirectionalLight":t={direction:new E,color:new Xe};break;case"SpotLight":t={position:new E,direction:new E,color:new Xe,distance:0,coneCos:0,penumbraCos:0,decay:0};break;case"PointLight":t={position:new E,color:new Xe,distance:0,decay:0};break;case"HemisphereLight":t={direction:new E,skyColor:new Xe,groundColor:new Xe};break;case"RectAreaLight":t={color:new Xe,position:new E,halfWidth:new E,halfHeight:new E}}return i[e.id]=t,t}}}var xm=0;function Mm(i,e){return(e.castShadow?2:0)-(i.castShadow?2:0)+(e.map?1:0)-(i.map?1:0)}function Sm(i){let e=new ym,t=(function(){let o={};return{get:function(c){if(o[c.id]!==void 0)return o[c.id];let l;switch(c.type){case"DirectionalLight":case"SpotLight":l={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new pe};break;case"PointLight":l={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new pe,shadowCameraNear:1,shadowCameraFar:1e3}}return o[c.id]=l,l}}})(),n={version:0,hash:{directionalLength:-1,pointLength:-1,spotLength:-1,rectAreaLength:-1,hemiLength:-1,numDirectionalShadows:-1,numPointShadows:-1,numSpotShadows:-1,numSpotMaps:-1,numLightProbes:-1},ambient:[0,0,0],probe:[],directional:[],directionalShadow:[],directionalShadowMap:[],directionalShadowMatrix:[],spot:[],spotLightMap:[],spotShadow:[],spotShadowMap:[],spotLightMatrix:[],rectArea:[],rectAreaLTC1:null,rectAreaLTC2:null,point:[],pointShadow:[],pointShadowMap:[],pointShadowMatrix:[],hemi:[],numSpotLightShadowsWithMaps:0,numLightProbes:0};for(let o=0;o<9;o++)n.probe.push(new E);let r=new E,a=new We,s=new We;return{setup:function(o){let c=0,l=0,h=0;for(let U=0;U<9;U++)n.probe[U].set(0,0,0);let u=0,d=0,p=0,m=0,v=0,f=0,g=0,y=0,x=0,S=0,R=0;o.sort(Mm);for(let U=0,k=o.length;U<k;U++){let D=o[U],J=D.color,K=D.intensity,V=D.distance,ae=D.shadow&&D.shadow.map?D.shadow.map.texture:null;if(D.isAmbientLight)c+=J.r*K,l+=J.g*K,h+=J.b*K;else if(D.isLightProbe){for(let X=0;X<9;X++)n.probe[X].addScaledVector(D.sh.coefficients[X],K);R++}else if(D.isDirectionalLight){let X=e.get(D);if(X.color.copy(D.color).multiplyScalar(D.intensity),D.castShadow){let Q=D.shadow,$=t.get(D);$.shadowIntensity=Q.intensity,$.shadowBias=Q.bias,$.shadowNormalBias=Q.normalBias,$.shadowRadius=Q.radius,$.shadowMapSize=Q.mapSize,n.directionalShadow[u]=$,n.directionalShadowMap[u]=ae,n.directionalShadowMatrix[u]=D.shadow.matrix,f++}n.directional[u]=X,u++}else if(D.isSpotLight){let X=e.get(D);X.position.setFromMatrixPosition(D.matrixWorld),X.color.copy(J).multiplyScalar(K),X.distance=V,X.coneCos=Math.cos(D.angle),X.penumbraCos=Math.cos(D.angle*(1-D.penumbra)),X.decay=D.decay,n.spot[p]=X;let Q=D.shadow;if(D.map&&(n.spotLightMap[x]=D.map,x++,Q.updateMatrices(D),D.castShadow&&S++),n.spotLightMatrix[p]=Q.matrix,D.castShadow){let $=t.get(D);$.shadowIntensity=Q.intensity,$.shadowBias=Q.bias,$.shadowNormalBias=Q.normalBias,$.shadowRadius=Q.radius,$.shadowMapSize=Q.mapSize,n.spotShadow[p]=$,n.spotShadowMap[p]=ae,y++}p++}else if(D.isRectAreaLight){let X=e.get(D);X.color.copy(J).multiplyScalar(K),X.halfWidth.set(.5*D.width,0,0),X.halfHeight.set(0,.5*D.height,0),n.rectArea[m]=X,m++}else if(D.isPointLight){let X=e.get(D);if(X.color.copy(D.color).multiplyScalar(D.intensity),X.distance=D.distance,X.decay=D.decay,D.castShadow){let Q=D.shadow,$=t.get(D);$.shadowIntensity=Q.intensity,$.shadowBias=Q.bias,$.shadowNormalBias=Q.normalBias,$.shadowRadius=Q.radius,$.shadowMapSize=Q.mapSize,$.shadowCameraNear=Q.camera.near,$.shadowCameraFar=Q.camera.far,n.pointShadow[d]=$,n.pointShadowMap[d]=ae,n.pointShadowMatrix[d]=D.shadow.matrix,g++}n.point[d]=X,d++}else if(D.isHemisphereLight){let X=e.get(D);X.skyColor.copy(D.color).multiplyScalar(K),X.groundColor.copy(D.groundColor).multiplyScalar(K),n.hemi[v]=X,v++}}m>0&&(i.has("OES_texture_float_linear")===!0?(n.rectAreaLTC1=we.LTC_FLOAT_1,n.rectAreaLTC2=we.LTC_FLOAT_2):(n.rectAreaLTC1=we.LTC_HALF_1,n.rectAreaLTC2=we.LTC_HALF_2)),n.ambient[0]=c,n.ambient[1]=l,n.ambient[2]=h;let C=n.hash;C.directionalLength===u&&C.pointLength===d&&C.spotLength===p&&C.rectAreaLength===m&&C.hemiLength===v&&C.numDirectionalShadows===f&&C.numPointShadows===g&&C.numSpotShadows===y&&C.numSpotMaps===x&&C.numLightProbes===R||(n.directional.length=u,n.spot.length=p,n.rectArea.length=m,n.point.length=d,n.hemi.length=v,n.directionalShadow.length=f,n.directionalShadowMap.length=f,n.pointShadow.length=g,n.pointShadowMap.length=g,n.spotShadow.length=y,n.spotShadowMap.length=y,n.directionalShadowMatrix.length=f,n.pointShadowMatrix.length=g,n.spotLightMatrix.length=y+x-S,n.spotLightMap.length=x,n.numSpotLightShadowsWithMaps=S,n.numLightProbes=R,C.directionalLength=u,C.pointLength=d,C.spotLength=p,C.rectAreaLength=m,C.hemiLength=v,C.numDirectionalShadows=f,C.numPointShadows=g,C.numSpotShadows=y,C.numSpotMaps=x,C.numLightProbes=R,n.version=xm++)},setupView:function(o,c){let l=0,h=0,u=0,d=0,p=0,m=c.matrixWorldInverse;for(let v=0,f=o.length;v<f;v++){let g=o[v];if(g.isDirectionalLight){let y=n.directional[l];y.direction.setFromMatrixPosition(g.matrixWorld),r.setFromMatrixPosition(g.target.matrixWorld),y.direction.sub(r),y.direction.transformDirection(m),l++}else if(g.isSpotLight){let y=n.spot[u];y.position.setFromMatrixPosition(g.matrixWorld),y.position.applyMatrix4(m),y.direction.setFromMatrixPosition(g.matrixWorld),r.setFromMatrixPosition(g.target.matrixWorld),y.direction.sub(r),y.direction.transformDirection(m),u++}else if(g.isRectAreaLight){let y=n.rectArea[d];y.position.setFromMatrixPosition(g.matrixWorld),y.position.applyMatrix4(m),s.identity(),a.copy(g.matrixWorld),a.premultiply(m),s.extractRotation(a),y.halfWidth.set(.5*g.width,0,0),y.halfHeight.set(0,.5*g.height,0),y.halfWidth.applyMatrix4(s),y.halfHeight.applyMatrix4(s),d++}else if(g.isPointLight){let y=n.point[h];y.position.setFromMatrixPosition(g.matrixWorld),y.position.applyMatrix4(m),h++}else if(g.isHemisphereLight){let y=n.hemi[p];y.direction.setFromMatrixPosition(g.matrixWorld),y.direction.transformDirection(m),p++}}},state:n}}function zd(i){let e=new Sm(i),t=[],n=[],r={lightsArray:t,shadowsArray:n,camera:null,lights:e,transmissionRenderTarget:{}};return{init:function(a){r.camera=a,t.length=0,n.length=0},state:r,setupLights:function(){e.setup(t)},setupLightsView:function(a){e.setupView(t,a)},pushLight:function(a){t.push(a)},pushShadow:function(a){n.push(a)}}}function bm(i){let e=new WeakMap;return{get:function(t,n=0){let r=e.get(t),a;return r===void 0?(a=new zd(i),e.set(t,[a])):n>=r.length?(a=new zd(i),r.push(a)):a=r[n],a},dispose:function(){e=new WeakMap}}}function Tm(i,e,t){let n=new er,r=new pe,a=new pe,s=new Tt,o=new Eo({depthPacking:ed}),c=new wo,l={},h=t.maxTextureSize,u={[Wn]:zt,[zt]:Wn,[Pt]:Pt},d=new Dt({defines:{VSM_SAMPLES:8},uniforms:{shadow_pass:{value:null},resolution:{value:new pe},radius:{value:4}},vertexShader:`void main() {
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
}`}),p=d.clone();p.defines.HORIZONTAL_PASS=1;let m=new gt;m.setAttribute("position",new mt(new Float32Array([-1,-1,.5,3,-1,.5,-1,3,.5]),3));let v=new ke(m,d),f=this;this.enabled=!1,this.autoUpdate=!0,this.needsUpdate=!1,this.type=pc;let g=this.type;function y(C,U){let k=e.update(v);d.defines.VSM_SAMPLES!==C.blurSamples&&(d.defines.VSM_SAMPLES=C.blurSamples,p.defines.VSM_SAMPLES=C.blurSamples,d.needsUpdate=!0,p.needsUpdate=!0),C.mapPass===null&&(C.mapPass=new xn(r.x,r.y)),d.uniforms.shadow_pass.value=C.map.texture,d.uniforms.resolution.value=C.mapSize,d.uniforms.radius.value=C.radius,i.setRenderTarget(C.mapPass),i.clear(),i.renderBufferDirect(U,null,k,d,v,null),p.uniforms.shadow_pass.value=C.mapPass.texture,p.uniforms.resolution.value=C.mapSize,p.uniforms.radius.value=C.radius,i.setRenderTarget(C.map),i.clear(),i.renderBufferDirect(U,null,k,p,v,null)}function x(C,U,k,D){let J=null,K=k.isPointLight===!0?C.customDistanceMaterial:C.customDepthMaterial;if(K!==void 0)J=K;else if(J=k.isPointLight===!0?c:o,i.localClippingEnabled&&U.clipShadows===!0&&Array.isArray(U.clippingPlanes)&&U.clippingPlanes.length!==0||U.displacementMap&&U.displacementScale!==0||U.alphaMap&&U.alphaTest>0||U.map&&U.alphaTest>0||U.alphaToCoverage===!0){let V=J.uuid,ae=U.uuid,X=l[V];X===void 0&&(X={},l[V]=X);let Q=X[ae];Q===void 0&&(Q=J.clone(),X[ae]=Q,U.addEventListener("dispose",R)),J=Q}return J.visible=U.visible,J.wireframe=U.wireframe,J.side=D===li?U.shadowSide!==null?U.shadowSide:U.side:U.shadowSide!==null?U.shadowSide:u[U.side],J.alphaMap=U.alphaMap,J.alphaTest=U.alphaToCoverage===!0?.5:U.alphaTest,J.map=U.map,J.clipShadows=U.clipShadows,J.clippingPlanes=U.clippingPlanes,J.clipIntersection=U.clipIntersection,J.displacementMap=U.displacementMap,J.displacementScale=U.displacementScale,J.displacementBias=U.displacementBias,J.wireframeLinewidth=U.wireframeLinewidth,J.linewidth=U.linewidth,k.isPointLight===!0&&J.isMeshDistanceMaterial===!0&&(i.properties.get(J).light=k),J}function S(C,U,k,D,J){if(C.visible===!1)return;if(C.layers.test(U.layers)&&(C.isMesh||C.isLine||C.isPoints)&&(C.castShadow||C.receiveShadow&&J===li)&&(!C.frustumCulled||n.intersectsObject(C))){C.modelViewMatrix.multiplyMatrices(k.matrixWorldInverse,C.matrixWorld);let V=e.update(C),ae=C.material;if(Array.isArray(ae)){let X=V.groups;for(let Q=0,$=X.length;Q<$;Q++){let me=X[Q],ie=ae[me.materialIndex];if(ie&&ie.visible){let Te=x(C,ie,D,J);C.onBeforeShadow(i,C,U,k,V,Te,me),i.renderBufferDirect(k,null,V,Te,C,me),C.onAfterShadow(i,C,U,k,V,Te,me)}}}else if(ae.visible){let X=x(C,ae,D,J);C.onBeforeShadow(i,C,U,k,V,X,null),i.renderBufferDirect(k,null,V,X,C,null),C.onAfterShadow(i,C,U,k,V,X,null)}}let K=C.children;for(let V=0,ae=K.length;V<ae;V++)S(K[V],U,k,D,J)}function R(C){C.target.removeEventListener("dispose",R);for(let U in l){let k=l[U],D=C.target.uuid;D in k&&(k[D].dispose(),delete k[D])}}this.render=function(C,U,k){if(f.enabled===!1||f.autoUpdate===!1&&f.needsUpdate===!1||C.length===0)return;let D=i.getRenderTarget(),J=i.getActiveCubeFace(),K=i.getActiveMipmapLevel(),V=i.state;V.setBlending(ci),V.buffers.depth.getReversed()===!0?V.buffers.color.setClear(0,0,0,0):V.buffers.color.setClear(1,1,1,1),V.buffers.depth.setTest(!0),V.setScissorTest(!1);let ae=g!==li&&this.type===li,X=g===li&&this.type!==li;for(let Q=0,$=C.length;Q<$;Q++){let me=C[Q],ie=me.shadow;if(ie===void 0){console.warn("THREE.WebGLShadowMap:",me,"has no shadow.");continue}if(ie.autoUpdate===!1&&ie.needsUpdate===!1)continue;r.copy(ie.mapSize);let Te=ie.getFrameExtents();if(r.multiply(Te),a.copy(ie.mapSize),(r.x>h||r.y>h)&&(r.x>h&&(a.x=Math.floor(h/Te.x),r.x=a.x*Te.x,ie.mapSize.x=a.x),r.y>h&&(a.y=Math.floor(h/Te.y),r.y=a.y*Te.y,ie.mapSize.y=a.y)),ie.map===null||ae===!0||X===!0){let Ne=this.type!==li?{minFilter:si,magFilter:si}:{};ie.map!==null&&ie.map.dispose(),ie.map=new xn(r.x,r.y,Ne),ie.map.texture.name=me.name+".shadowMap",ie.camera.updateProjectionMatrix()}i.setRenderTarget(ie.map),i.clear();let ze=ie.getViewportCount();for(let Ne=0;Ne<ze;Ne++){let Oe=ie.getViewport(Ne);s.set(a.x*Oe.x,a.y*Oe.y,a.x*Oe.z,a.y*Oe.w),V.viewport(s),ie.updateMatrices(me,Ne),n=ie.getFrustum(),S(U,k,ie.camera,me,this.type)}ie.isPointLightShadow!==!0&&this.type===li&&y(ie,k),ie.needsUpdate=!1}g=this.type,f.needsUpdate=!1,i.setRenderTarget(D,J,K)}}var Em={[Oo]:Bo,[ko]:Go,[zo]:Vo,[os]:Ho,[Bo]:Oo,[Go]:ko,[Vo]:zo,[Ho]:os};function wm(i,e){let t=new function(){let M=!1,w=new Tt,B=null,P=new Tt(0,0,0,0);return{setMask:function(te){B===te||M||(i.colorMask(te,te,te,te),B=te)},setLocked:function(te){M=te},setClear:function(te,j,Z,de,_e){_e===!0&&(te*=de,j*=de,Z*=de),w.set(te,j,Z,de),P.equals(w)===!1&&(i.clearColor(te,j,Z,de),P.copy(w))},reset:function(){M=!1,B=null,P.set(-1,0,0,0)}}},n=new function(){let M=!1,w=!1,B=null,P=null,te=null;return{setReversed:function(j){if(w!==j){let Z=e.get("EXT_clip_control");j?Z.clipControlEXT(Z.LOWER_LEFT_EXT,Z.ZERO_TO_ONE_EXT):Z.clipControlEXT(Z.LOWER_LEFT_EXT,Z.NEGATIVE_ONE_TO_ONE_EXT),w=j;let de=te;te=null,this.setClear(de)}},getReversed:function(){return w},setTest:function(j){j?se(i.DEPTH_TEST):ne(i.DEPTH_TEST)},setMask:function(j){B===j||M||(i.depthMask(j),B=j)},setFunc:function(j){if(w&&(j=Em[j]),P!==j){switch(j){case Oo:i.depthFunc(i.NEVER);break;case Bo:i.depthFunc(i.ALWAYS);break;case ko:i.depthFunc(i.LESS);break;case os:i.depthFunc(i.LEQUAL);break;case zo:i.depthFunc(i.EQUAL);break;case Ho:i.depthFunc(i.GEQUAL);break;case Go:i.depthFunc(i.GREATER);break;case Vo:i.depthFunc(i.NOTEQUAL);break;default:i.depthFunc(i.LEQUAL)}P=j}},setLocked:function(j){M=j},setClear:function(j){te!==j&&(w&&(j=1-j),i.clearDepth(j),te=j)},reset:function(){M=!1,B=null,P=null,te=null,w=!1}}},r=new function(){let M=!1,w=null,B=null,P=null,te=null,j=null,Z=null,de=null,_e=null;return{setTest:function(ue){M||(ue?se(i.STENCIL_TEST):ne(i.STENCIL_TEST))},setMask:function(ue){w===ue||M||(i.stencilMask(ue),w=ue)},setFunc:function(ue,Re,Fe){B===ue&&P===Re&&te===Fe||(i.stencilFunc(ue,Re,Fe),B=ue,P=Re,te=Fe)},setOp:function(ue,Re,Fe){j===ue&&Z===Re&&de===Fe||(i.stencilOp(ue,Re,Fe),j=ue,Z=Re,de=Fe)},setLocked:function(ue){M=ue},setClear:function(ue){_e!==ue&&(i.clearStencil(ue),_e=ue)},reset:function(){M=!1,w=null,B=null,P=null,te=null,j=null,Z=null,de=null,_e=null}}},a=new WeakMap,s=new WeakMap,o={},c={},l=new WeakMap,h=[],u=null,d=!1,p=null,m=null,v=null,f=null,g=null,y=null,x=null,S=new Xe(0,0,0),R=0,C=!1,U=null,k=null,D=null,J=null,K=null,V=i.getParameter(i.MAX_COMBINED_TEXTURE_IMAGE_UNITS),ae=!1,X=0,Q=i.getParameter(i.VERSION);Q.indexOf("WebGL")!==-1?(X=parseFloat(/^WebGL (\d)/.exec(Q)[1]),ae=X>=1):Q.indexOf("OpenGL ES")!==-1&&(X=parseFloat(/^OpenGL ES (\d)/.exec(Q)[1]),ae=X>=2);let $=null,me={},ie=i.getParameter(i.SCISSOR_BOX),Te=i.getParameter(i.VIEWPORT),ze=new Tt().fromArray(ie),Ne=new Tt().fromArray(Te);function Oe(M,w,B,P){let te=new Uint8Array(4),j=i.createTexture();i.bindTexture(M,j),i.texParameteri(M,i.TEXTURE_MIN_FILTER,i.NEAREST),i.texParameteri(M,i.TEXTURE_MAG_FILTER,i.NEAREST);for(let Z=0;Z<B;Z++)M===i.TEXTURE_3D||M===i.TEXTURE_2D_ARRAY?i.texImage3D(w,0,i.RGBA,1,1,P,0,i.RGBA,i.UNSIGNED_BYTE,te):i.texImage2D(w+Z,0,i.RGBA,1,1,0,i.RGBA,i.UNSIGNED_BYTE,te);return j}let le={};function se(M){o[M]!==!0&&(i.enable(M),o[M]=!0)}function ne(M){o[M]!==!1&&(i.disable(M),o[M]=!1)}le[i.TEXTURE_2D]=Oe(i.TEXTURE_2D,i.TEXTURE_2D,1),le[i.TEXTURE_CUBE_MAP]=Oe(i.TEXTURE_CUBE_MAP,i.TEXTURE_CUBE_MAP_POSITIVE_X,6),le[i.TEXTURE_2D_ARRAY]=Oe(i.TEXTURE_2D_ARRAY,i.TEXTURE_2D_ARRAY,1,1),le[i.TEXTURE_3D]=Oe(i.TEXTURE_3D,i.TEXTURE_3D,1,1),t.setClear(0,0,0,1),n.setClear(1),r.setClear(0),se(i.DEPTH_TEST),n.setFunc(os),b(!1),z(dc),se(i.CULL_FACE),T(ci);let Be={[ca]:i.FUNC_ADD,[Su]:i.FUNC_SUBTRACT,[bu]:i.FUNC_REVERSE_SUBTRACT};Be[Tu]=i.MIN,Be[Eu]=i.MAX;let je={[wu]:i.ZERO,[Au]:i.ONE,[Ru]:i.SRC_COLOR,[Iu]:i.SRC_ALPHA,[Fu]:i.SRC_ALPHA_SATURATE,[Uu]:i.DST_COLOR,[Lu]:i.DST_ALPHA,[Cu]:i.ONE_MINUS_SRC_COLOR,[Pu]:i.ONE_MINUS_SRC_ALPHA,[Nu]:i.ONE_MINUS_DST_COLOR,[Du]:i.ONE_MINUS_DST_ALPHA,[Ou]:i.CONSTANT_COLOR,[Bu]:i.ONE_MINUS_CONSTANT_COLOR,[ku]:i.CONSTANT_ALPHA,[zu]:i.ONE_MINUS_CONSTANT_ALPHA};function T(M,w,B,P,te,j,Z,de,_e,ue){if(M!==ci){if(d===!1&&(se(i.BLEND),d=!0),M===Mu)te=te||w,j=j||B,Z=Z||P,w===m&&te===g||(i.blendEquationSeparate(Be[w],Be[te]),m=w,g=te),B===v&&P===f&&j===y&&Z===x||(i.blendFuncSeparate(je[B],je[P],je[j],je[Z]),v=B,f=P,y=j,x=Z),de.equals(S)!==!1&&_e===R||(i.blendColor(de.r,de.g,de.b,_e),S.copy(de),R=_e),p=M,C=!1;else if(M!==p||ue!==C){if(m===ca&&g===ca||(i.blendEquation(i.FUNC_ADD),m=ca,g=ca),ue)switch(M){case Er:i.blendFuncSeparate(i.ONE,i.ONE_MINUS_SRC_ALPHA,i.ONE,i.ONE_MINUS_SRC_ALPHA);break;case Xn:i.blendFunc(i.ONE,i.ONE);break;case fc:i.blendFuncSeparate(i.ZERO,i.ONE_MINUS_SRC_COLOR,i.ZERO,i.ONE);break;case mc:i.blendFuncSeparate(i.DST_COLOR,i.ONE_MINUS_SRC_ALPHA,i.ZERO,i.ONE);break;default:console.error("THREE.WebGLState: Invalid blending: ",M)}else switch(M){case Er:i.blendFuncSeparate(i.SRC_ALPHA,i.ONE_MINUS_SRC_ALPHA,i.ONE,i.ONE_MINUS_SRC_ALPHA);break;case Xn:i.blendFuncSeparate(i.SRC_ALPHA,i.ONE,i.ONE,i.ONE);break;case fc:console.error("THREE.WebGLState: SubtractiveBlending requires material.premultipliedAlpha = true");break;case mc:console.error("THREE.WebGLState: MultiplyBlending requires material.premultipliedAlpha = true");break;default:console.error("THREE.WebGLState: Invalid blending: ",M)}v=null,f=null,y=null,x=null,S.set(0,0,0),R=0,p=M,C=ue}}else d===!0&&(ne(i.BLEND),d=!1)}function b(M){U!==M&&(M?i.frontFace(i.CW):i.frontFace(i.CCW),U=M)}function z(M){M!==_u?(se(i.CULL_FACE),M!==k&&(M===dc?i.cullFace(i.BACK):M===yu?i.cullFace(i.FRONT):i.cullFace(i.FRONT_AND_BACK))):ne(i.CULL_FACE),k=M}function N(M,w,B){M?(se(i.POLYGON_OFFSET_FILL),J===w&&K===B||(i.polygonOffset(w,B),J=w,K=B)):ne(i.POLYGON_OFFSET_FILL)}return{buffers:{color:t,depth:n,stencil:r},enable:se,disable:ne,bindFramebuffer:function(M,w){return c[M]!==w&&(i.bindFramebuffer(M,w),c[M]=w,M===i.DRAW_FRAMEBUFFER&&(c[i.FRAMEBUFFER]=w),M===i.FRAMEBUFFER&&(c[i.DRAW_FRAMEBUFFER]=w),!0)},drawBuffers:function(M,w){let B=h,P=!1;if(M){B=l.get(w),B===void 0&&(B=[],l.set(w,B));let te=M.textures;if(B.length!==te.length||B[0]!==i.COLOR_ATTACHMENT0){for(let j=0,Z=te.length;j<Z;j++)B[j]=i.COLOR_ATTACHMENT0+j;B.length=te.length,P=!0}}else B[0]!==i.BACK&&(B[0]=i.BACK,P=!0);P&&i.drawBuffers(B)},useProgram:function(M){return u!==M&&(i.useProgram(M),u=M,!0)},setBlending:T,setMaterial:function(M,w){M.side===Pt?ne(i.CULL_FACE):se(i.CULL_FACE);let B=M.side===zt;w&&(B=!B),b(B),M.blending===Er&&M.transparent===!1?T(ci):T(M.blending,M.blendEquation,M.blendSrc,M.blendDst,M.blendEquationAlpha,M.blendSrcAlpha,M.blendDstAlpha,M.blendColor,M.blendAlpha,M.premultipliedAlpha),n.setFunc(M.depthFunc),n.setTest(M.depthTest),n.setMask(M.depthWrite),t.setMask(M.colorWrite);let P=M.stencilWrite;r.setTest(P),P&&(r.setMask(M.stencilWriteMask),r.setFunc(M.stencilFunc,M.stencilRef,M.stencilFuncMask),r.setOp(M.stencilFail,M.stencilZFail,M.stencilZPass)),N(M.polygonOffset,M.polygonOffsetFactor,M.polygonOffsetUnits),M.alphaToCoverage===!0?se(i.SAMPLE_ALPHA_TO_COVERAGE):ne(i.SAMPLE_ALPHA_TO_COVERAGE)},setFlipSided:b,setCullFace:z,setLineWidth:function(M){M!==D&&(ae&&i.lineWidth(M),D=M)},setPolygonOffset:N,setScissorTest:function(M){M?se(i.SCISSOR_TEST):ne(i.SCISSOR_TEST)},activeTexture:function(M){M===void 0&&(M=i.TEXTURE0+V-1),$!==M&&(i.activeTexture(M),$=M)},bindTexture:function(M,w,B){B===void 0&&(B=$===null?i.TEXTURE0+V-1:$);let P=me[B];P===void 0&&(P={type:void 0,texture:void 0},me[B]=P),P.type===M&&P.texture===w||($!==B&&(i.activeTexture(B),$=B),i.bindTexture(M,w||le[M]),P.type=M,P.texture=w)},unbindTexture:function(){let M=me[$];M!==void 0&&M.type!==void 0&&(i.bindTexture(M.type,null),M.type=void 0,M.texture=void 0)},compressedTexImage2D:function(){try{i.compressedTexImage2D(...arguments)}catch(M){console.error("THREE.WebGLState:",M)}},compressedTexImage3D:function(){try{i.compressedTexImage3D(...arguments)}catch(M){console.error("THREE.WebGLState:",M)}},texImage2D:function(){try{i.texImage2D(...arguments)}catch(M){console.error("THREE.WebGLState:",M)}},texImage3D:function(){try{i.texImage3D(...arguments)}catch(M){console.error("THREE.WebGLState:",M)}},updateUBOMapping:function(M,w){let B=s.get(w);B===void 0&&(B=new WeakMap,s.set(w,B));let P=B.get(M);P===void 0&&(P=i.getUniformBlockIndex(w,M.name),B.set(M,P))},uniformBlockBinding:function(M,w){let B=s.get(w).get(M);a.get(w)!==B&&(i.uniformBlockBinding(w,B,M.__bindingPointIndex),a.set(w,B))},texStorage2D:function(){try{i.texStorage2D(...arguments)}catch(M){console.error("THREE.WebGLState:",M)}},texStorage3D:function(){try{i.texStorage3D(...arguments)}catch(M){console.error("THREE.WebGLState:",M)}},texSubImage2D:function(){try{i.texSubImage2D(...arguments)}catch(M){console.error("THREE.WebGLState:",M)}},texSubImage3D:function(){try{i.texSubImage3D(...arguments)}catch(M){console.error("THREE.WebGLState:",M)}},compressedTexSubImage2D:function(){try{i.compressedTexSubImage2D(...arguments)}catch(M){console.error("THREE.WebGLState:",M)}},compressedTexSubImage3D:function(){try{i.compressedTexSubImage3D(...arguments)}catch(M){console.error("THREE.WebGLState:",M)}},scissor:function(M){ze.equals(M)===!1&&(i.scissor(M.x,M.y,M.z,M.w),ze.copy(M))},viewport:function(M){Ne.equals(M)===!1&&(i.viewport(M.x,M.y,M.z,M.w),Ne.copy(M))},reset:function(){i.disable(i.BLEND),i.disable(i.CULL_FACE),i.disable(i.DEPTH_TEST),i.disable(i.POLYGON_OFFSET_FILL),i.disable(i.SCISSOR_TEST),i.disable(i.STENCIL_TEST),i.disable(i.SAMPLE_ALPHA_TO_COVERAGE),i.blendEquation(i.FUNC_ADD),i.blendFunc(i.ONE,i.ZERO),i.blendFuncSeparate(i.ONE,i.ZERO,i.ONE,i.ZERO),i.blendColor(0,0,0,0),i.colorMask(!0,!0,!0,!0),i.clearColor(0,0,0,0),i.depthMask(!0),i.depthFunc(i.LESS),n.setReversed(!1),i.clearDepth(1),i.stencilMask(4294967295),i.stencilFunc(i.ALWAYS,0,4294967295),i.stencilOp(i.KEEP,i.KEEP,i.KEEP),i.clearStencil(0),i.cullFace(i.BACK),i.frontFace(i.CCW),i.polygonOffset(0,0),i.activeTexture(i.TEXTURE0),i.bindFramebuffer(i.FRAMEBUFFER,null),i.bindFramebuffer(i.DRAW_FRAMEBUFFER,null),i.bindFramebuffer(i.READ_FRAMEBUFFER,null),i.useProgram(null),i.lineWidth(1),i.scissor(0,0,i.canvas.width,i.canvas.height),i.viewport(0,0,i.canvas.width,i.canvas.height),o={},$=null,me={},c={},l=new WeakMap,h=[],u=null,d=!1,p=null,m=null,v=null,f=null,g=null,y=null,x=null,S=new Xe(0,0,0),R=0,C=!1,U=null,k=null,D=null,J=null,K=null,ze.set(0,0,i.canvas.width,i.canvas.height),Ne.set(0,0,i.canvas.width,i.canvas.height),t.reset(),n.reset(),r.reset()}}}function Am(i,e,t,n,r,a,s){let o=e.has("WEBGL_multisampled_render_to_texture")?e.get("WEBGL_multisampled_render_to_texture"):null,c=typeof navigator!="undefined"&&/OculusBrowser/g.test(navigator.userAgent),l=new pe,h=new WeakMap,u,d=new WeakMap,p=!1;try{p=typeof OffscreenCanvas!="undefined"&&new OffscreenCanvas(1,1).getContext("2d")!==null}catch(T){}function m(T,b){return p?new OffscreenCanvas(T,b):ka("canvas")}function v(T,b,z){let N=1,M=je(T);if((M.width>z||M.height>z)&&(N=z/Math.max(M.width,M.height)),N<1){if(typeof HTMLImageElement!="undefined"&&T instanceof HTMLImageElement||typeof HTMLCanvasElement!="undefined"&&T instanceof HTMLCanvasElement||typeof ImageBitmap!="undefined"&&T instanceof ImageBitmap||typeof VideoFrame!="undefined"&&T instanceof VideoFrame){let w=Math.floor(N*M.width),B=Math.floor(N*M.height);u===void 0&&(u=m(w,B));let P=b?m(w,B):u;return P.width=w,P.height=B,P.getContext("2d").drawImage(T,0,0,w,B),console.warn("THREE.WebGLRenderer: Texture has been resized from ("+M.width+"x"+M.height+") to ("+w+"x"+B+")."),P}return"data"in T&&console.warn("THREE.WebGLRenderer: Image in DataTexture is too big ("+M.width+"x"+M.height+")."),T}return T}function f(T){return T.generateMipmaps}function g(T){i.generateMipmap(T)}function y(T){return T.isWebGLCubeRenderTarget?i.TEXTURE_CUBE_MAP:T.isWebGL3DRenderTarget?i.TEXTURE_3D:T.isWebGLArrayRenderTarget||T.isCompressedArrayTexture?i.TEXTURE_2D_ARRAY:i.TEXTURE_2D}function x(T,b,z,N,M=!1){if(T!==null){if(i[T]!==void 0)return i[T];console.warn("THREE.WebGLRenderer: Attempt to use non-existing WebGL internal format '"+T+"'")}let w=b;if(b===i.RED&&(z===i.FLOAT&&(w=i.R32F),z===i.HALF_FLOAT&&(w=i.R16F),z===i.UNSIGNED_BYTE&&(w=i.R8)),b===i.RED_INTEGER&&(z===i.UNSIGNED_BYTE&&(w=i.R8UI),z===i.UNSIGNED_SHORT&&(w=i.R16UI),z===i.UNSIGNED_INT&&(w=i.R32UI),z===i.BYTE&&(w=i.R8I),z===i.SHORT&&(w=i.R16I),z===i.INT&&(w=i.R32I)),b===i.RG&&(z===i.FLOAT&&(w=i.RG32F),z===i.HALF_FLOAT&&(w=i.RG16F),z===i.UNSIGNED_BYTE&&(w=i.RG8)),b===i.RG_INTEGER&&(z===i.UNSIGNED_BYTE&&(w=i.RG8UI),z===i.UNSIGNED_SHORT&&(w=i.RG16UI),z===i.UNSIGNED_INT&&(w=i.RG32UI),z===i.BYTE&&(w=i.RG8I),z===i.SHORT&&(w=i.RG16I),z===i.INT&&(w=i.RG32I)),b===i.RGB_INTEGER&&(z===i.UNSIGNED_BYTE&&(w=i.RGB8UI),z===i.UNSIGNED_SHORT&&(w=i.RGB16UI),z===i.UNSIGNED_INT&&(w=i.RGB32UI),z===i.BYTE&&(w=i.RGB8I),z===i.SHORT&&(w=i.RGB16I),z===i.INT&&(w=i.RGB32I)),b===i.RGBA_INTEGER&&(z===i.UNSIGNED_BYTE&&(w=i.RGBA8UI),z===i.UNSIGNED_SHORT&&(w=i.RGBA16UI),z===i.UNSIGNED_INT&&(w=i.RGBA32UI),z===i.BYTE&&(w=i.RGBA8I),z===i.SHORT&&(w=i.RGBA16I),z===i.INT&&(w=i.RGBA32I)),b===i.RGB&&(z===i.UNSIGNED_INT_5_9_9_9_REV&&(w=i.RGB9_E5),z===i.UNSIGNED_INT_10F_11F_11F_REV&&(w=i.R11F_G11F_B10F)),b===i.RGBA){let B=M?Oa:ht.getTransfer(N);z===i.FLOAT&&(w=i.RGBA32F),z===i.HALF_FLOAT&&(w=i.RGBA16F),z===i.UNSIGNED_BYTE&&(w=B===ft?i.SRGB8_ALPHA8:i.RGBA8),z===i.UNSIGNED_SHORT_4_4_4_4&&(w=i.RGBA4),z===i.UNSIGNED_SHORT_5_5_5_1&&(w=i.RGB5_A1)}return w!==i.R16F&&w!==i.R32F&&w!==i.RG16F&&w!==i.RG32F&&w!==i.RGBA16F&&w!==i.RGBA32F||e.get("EXT_color_buffer_float"),w}function S(T,b){let z;return T?b===null||b===Rr||b===pa?z=i.DEPTH24_STENCIL8:b===jn?z=i.DEPTH32F_STENCIL8:b===ua&&(z=i.DEPTH24_STENCIL8,console.warn("DepthTexture: 16 bit depth attachment is not supported with stencil. Using 24-bit attachment.")):b===null||b===Rr||b===pa?z=i.DEPTH_COMPONENT24:b===jn?z=i.DEPTH_COMPONENT32F:b===ua&&(z=i.DEPTH_COMPONENT16),z}function R(T,b){return f(T)===!0||T.isFramebufferTexture&&T.minFilter!==si&&T.minFilter!==oi?Math.log2(Math.max(b.width,b.height))+1:T.mipmaps!==void 0&&T.mipmaps.length>0?T.mipmaps.length:T.isCompressedTexture&&Array.isArray(T.image)?b.mipmaps.length:1}function C(T){let b=T.target;b.removeEventListener("dispose",C),(function(z){let N=n.get(z);if(N.__webglInit===void 0)return;let M=z.source,w=d.get(M);if(w){let B=w[N.__cacheKey];B.usedTimes--,B.usedTimes===0&&k(z),Object.keys(w).length===0&&d.delete(M)}n.remove(z)})(b),b.isVideoTexture&&h.delete(b)}function U(T){let b=T.target;b.removeEventListener("dispose",U),(function(z){let N=n.get(z);if(z.depthTexture&&(z.depthTexture.dispose(),n.remove(z.depthTexture)),z.isWebGLCubeRenderTarget)for(let w=0;w<6;w++){if(Array.isArray(N.__webglFramebuffer[w]))for(let B=0;B<N.__webglFramebuffer[w].length;B++)i.deleteFramebuffer(N.__webglFramebuffer[w][B]);else i.deleteFramebuffer(N.__webglFramebuffer[w]);N.__webglDepthbuffer&&i.deleteRenderbuffer(N.__webglDepthbuffer[w])}else{if(Array.isArray(N.__webglFramebuffer))for(let w=0;w<N.__webglFramebuffer.length;w++)i.deleteFramebuffer(N.__webglFramebuffer[w]);else i.deleteFramebuffer(N.__webglFramebuffer);if(N.__webglDepthbuffer&&i.deleteRenderbuffer(N.__webglDepthbuffer),N.__webglMultisampledFramebuffer&&i.deleteFramebuffer(N.__webglMultisampledFramebuffer),N.__webglColorRenderbuffer)for(let w=0;w<N.__webglColorRenderbuffer.length;w++)N.__webglColorRenderbuffer[w]&&i.deleteRenderbuffer(N.__webglColorRenderbuffer[w]);N.__webglDepthRenderbuffer&&i.deleteRenderbuffer(N.__webglDepthRenderbuffer)}let M=z.textures;for(let w=0,B=M.length;w<B;w++){let P=n.get(M[w]);P.__webglTexture&&(i.deleteTexture(P.__webglTexture),s.memory.textures--),n.remove(M[w])}n.remove(z)})(b)}function k(T){let b=n.get(T);i.deleteTexture(b.__webglTexture);let z=T.source;delete d.get(z)[b.__cacheKey],s.memory.textures--}let D=0;function J(T,b){let z=n.get(T);if(T.isVideoTexture&&(function(N){let M=s.render.frame;h.get(N)!==M&&(h.set(N,M),N.update())})(T),T.isRenderTargetTexture===!1&&T.isExternalTexture!==!0&&T.version>0&&z.__version!==T.version){let N=T.image;if(N===null)console.warn("THREE.WebGLRenderer: Texture marked for update but no image data found.");else{if(N.complete!==!1)return void me(z,T,b);console.warn("THREE.WebGLRenderer: Texture marked for update but image is incomplete")}}else T.isExternalTexture&&(z.__webglTexture=T.sourceTexture?T.sourceTexture:null);t.bindTexture(i.TEXTURE_2D,z.__webglTexture,i.TEXTURE0+b)}let K={[$i]:i.REPEAT,[ea]:i.CLAMP_TO_EDGE,[Zs]:i.MIRRORED_REPEAT},V={[si]:i.NEAREST,[Ju]:i.NEAREST_MIPMAP_NEAREST,[cs]:i.NEAREST_MIPMAP_LINEAR,[oi]:i.LINEAR,[qo]:i.LINEAR_MIPMAP_NEAREST,[Ar]:i.LINEAR_MIPMAP_LINEAR},ae={[id]:i.NEVER,[cd]:i.ALWAYS,[rd]:i.LESS,[Kc]:i.LEQUAL,[ad]:i.EQUAL,[ld]:i.GEQUAL,[sd]:i.GREATER,[od]:i.NOTEQUAL};function X(T,b){if(b.type!==jn||e.has("OES_texture_float_linear")!==!1||b.magFilter!==oi&&b.magFilter!==qo&&b.magFilter!==cs&&b.magFilter!==Ar&&b.minFilter!==oi&&b.minFilter!==qo&&b.minFilter!==cs&&b.minFilter!==Ar||console.warn("THREE.WebGLRenderer: Unable to use linear filtering with floating point textures. OES_texture_float_linear not supported on this device."),i.texParameteri(T,i.TEXTURE_WRAP_S,K[b.wrapS]),i.texParameteri(T,i.TEXTURE_WRAP_T,K[b.wrapT]),T!==i.TEXTURE_3D&&T!==i.TEXTURE_2D_ARRAY||i.texParameteri(T,i.TEXTURE_WRAP_R,K[b.wrapR]),i.texParameteri(T,i.TEXTURE_MAG_FILTER,V[b.magFilter]),i.texParameteri(T,i.TEXTURE_MIN_FILTER,V[b.minFilter]),b.compareFunction&&(i.texParameteri(T,i.TEXTURE_COMPARE_MODE,i.COMPARE_REF_TO_TEXTURE),i.texParameteri(T,i.TEXTURE_COMPARE_FUNC,ae[b.compareFunction])),e.has("EXT_texture_filter_anisotropic")===!0){if(b.magFilter===si||b.minFilter!==cs&&b.minFilter!==Ar||b.type===jn&&e.has("OES_texture_float_linear")===!1)return;if(b.anisotropy>1||n.get(b).__currentAnisotropy){let z=e.get("EXT_texture_filter_anisotropic");i.texParameterf(T,z.TEXTURE_MAX_ANISOTROPY_EXT,Math.min(b.anisotropy,r.getMaxAnisotropy())),n.get(b).__currentAnisotropy=b.anisotropy}}}function Q(T,b){let z=!1;T.__webglInit===void 0&&(T.__webglInit=!0,b.addEventListener("dispose",C));let N=b.source,M=d.get(N);M===void 0&&(M={},d.set(N,M));let w=(function(B){let P=[];return P.push(B.wrapS),P.push(B.wrapT),P.push(B.wrapR||0),P.push(B.magFilter),P.push(B.minFilter),P.push(B.anisotropy),P.push(B.internalFormat),P.push(B.format),P.push(B.type),P.push(B.generateMipmaps),P.push(B.premultiplyAlpha),P.push(B.flipY),P.push(B.unpackAlignment),P.push(B.colorSpace),P.join()})(b);if(w!==T.__cacheKey){M[w]===void 0&&(M[w]={texture:i.createTexture(),usedTimes:0},s.memory.textures++,z=!0),M[w].usedTimes++;let B=M[T.__cacheKey];B!==void 0&&(M[T.__cacheKey].usedTimes--,B.usedTimes===0&&k(b)),T.__cacheKey=w,T.__webglTexture=M[w].texture}return z}function $(T,b,z){return Math.floor(Math.floor(T/z)/b)}function me(T,b,z){let N=i.TEXTURE_2D;(b.isDataArrayTexture||b.isCompressedArrayTexture)&&(N=i.TEXTURE_2D_ARRAY),b.isData3DTexture&&(N=i.TEXTURE_3D);let M=Q(T,b),w=b.source;t.bindTexture(N,T.__webglTexture,i.TEXTURE0+z);let B=n.get(w);if(w.version!==B.__version||M===!0){t.activeTexture(i.TEXTURE0+z);let P=ht.getPrimaries(ht.workingColorSpace),te=b.colorSpace===Cr?null:ht.getPrimaries(b.colorSpace),j=b.colorSpace===Cr||P===te?i.NONE:i.BROWSER_DEFAULT_WEBGL;i.pixelStorei(i.UNPACK_FLIP_Y_WEBGL,b.flipY),i.pixelStorei(i.UNPACK_PREMULTIPLY_ALPHA_WEBGL,b.premultiplyAlpha),i.pixelStorei(i.UNPACK_ALIGNMENT,b.unpackAlignment),i.pixelStorei(i.UNPACK_COLORSPACE_CONVERSION_WEBGL,j);let Z=v(b.image,!1,r.maxTextureSize);Z=Be(b,Z);let de=a.convert(b.format,b.colorSpace),_e=a.convert(b.type),ue,Re=x(b.internalFormat,de,_e,b.colorSpace,b.isVideoTexture);X(N,b);let Fe=b.mipmaps,Ie=b.isVideoTexture!==!0,qe=B.__version===void 0||M===!0,lt=w.dataReady,Ye=R(b,Z);if(b.isDepthTexture)Re=S(b.format===us,b.type),qe&&(Ie?t.texStorage2D(i.TEXTURE_2D,1,Re,Z.width,Z.height):t.texImage2D(i.TEXTURE_2D,0,Re,Z.width,Z.height,0,de,_e,null));else if(b.isDataTexture)if(Fe.length>0){Ie&&qe&&t.texStorage2D(i.TEXTURE_2D,Ye,Re,Fe[0].width,Fe[0].height);for(let Ae=0,Ge=Fe.length;Ae<Ge;Ae++)ue=Fe[Ae],Ie?lt&&t.texSubImage2D(i.TEXTURE_2D,Ae,0,0,ue.width,ue.height,de,_e,ue.data):t.texImage2D(i.TEXTURE_2D,Ae,Re,ue.width,ue.height,0,de,_e,ue.data);b.generateMipmaps=!1}else Ie?(qe&&t.texStorage2D(i.TEXTURE_2D,Ye,Re,Z.width,Z.height),lt&&(function(Ae,Ge,Ue,rt){let Ee=Ae.updateRanges;if(Ee.length===0)t.texSubImage2D(i.TEXTURE_2D,0,0,0,Ge.width,Ge.height,Ue,rt,Ge.data);else{Ee.sort((O,ut)=>O.start-ut.start);let at=0;for(let O=1;O<Ee.length;O++){let ut=Ee[at],wt=Ee[O],dt=ut.start+ut.count,Yt=$(wt.start,Ge.width,4),mn=$(ut.start,Ge.width,4);wt.start<=dt+1&&Yt===mn&&$(wt.start+wt.count-1,Ge.width,4)===Yt?ut.count=Math.max(ut.count,wt.start+wt.count-ut.start):(++at,Ee[at]=wt)}Ee.length=at+1;let $e=i.getParameter(i.UNPACK_ROW_LENGTH),Et=i.getParameter(i.UNPACK_SKIP_PIXELS),vt=i.getParameter(i.UNPACK_SKIP_ROWS);i.pixelStorei(i.UNPACK_ROW_LENGTH,Ge.width);for(let O=0,ut=Ee.length;O<ut;O++){let wt=Ee[O],dt=Math.floor(wt.start/4),Yt=Math.ceil(wt.count/4),mn=dt%Ge.width,Zt=Math.floor(dt/Ge.width),Mn=Yt;i.pixelStorei(i.UNPACK_SKIP_PIXELS,mn),i.pixelStorei(i.UNPACK_SKIP_ROWS,Zt),t.texSubImage2D(i.TEXTURE_2D,0,mn,Zt,Mn,1,Ue,rt,Ge.data)}Ae.clearUpdateRanges(),i.pixelStorei(i.UNPACK_ROW_LENGTH,$e),i.pixelStorei(i.UNPACK_SKIP_PIXELS,Et),i.pixelStorei(i.UNPACK_SKIP_ROWS,vt)}})(b,Z,de,_e)):t.texImage2D(i.TEXTURE_2D,0,Re,Z.width,Z.height,0,de,_e,Z.data);else if(b.isCompressedTexture)if(b.isCompressedArrayTexture){Ie&&qe&&t.texStorage3D(i.TEXTURE_2D_ARRAY,Ye,Re,Fe[0].width,Fe[0].height,Z.depth);for(let Ae=0,Ge=Fe.length;Ae<Ge;Ae++)if(ue=Fe[Ae],b.format!==qn)if(de!==null)if(Ie){if(lt)if(b.layerUpdates.size>0){let Ue=rh(ue.width,ue.height,b.format,b.type);for(let rt of b.layerUpdates){let Ee=ue.data.subarray(rt*Ue/ue.data.BYTES_PER_ELEMENT,(rt+1)*Ue/ue.data.BYTES_PER_ELEMENT);t.compressedTexSubImage3D(i.TEXTURE_2D_ARRAY,Ae,0,0,rt,ue.width,ue.height,1,de,Ee)}b.clearLayerUpdates()}else t.compressedTexSubImage3D(i.TEXTURE_2D_ARRAY,Ae,0,0,0,ue.width,ue.height,Z.depth,de,ue.data)}else t.compressedTexImage3D(i.TEXTURE_2D_ARRAY,Ae,Re,ue.width,ue.height,Z.depth,0,ue.data,0,0);else console.warn("THREE.WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()");else Ie?lt&&t.texSubImage3D(i.TEXTURE_2D_ARRAY,Ae,0,0,0,ue.width,ue.height,Z.depth,de,_e,ue.data):t.texImage3D(i.TEXTURE_2D_ARRAY,Ae,Re,ue.width,ue.height,Z.depth,0,de,_e,ue.data)}else{Ie&&qe&&t.texStorage2D(i.TEXTURE_2D,Ye,Re,Fe[0].width,Fe[0].height);for(let Ae=0,Ge=Fe.length;Ae<Ge;Ae++)ue=Fe[Ae],b.format!==qn?de!==null?Ie?lt&&t.compressedTexSubImage2D(i.TEXTURE_2D,Ae,0,0,ue.width,ue.height,de,ue.data):t.compressedTexImage2D(i.TEXTURE_2D,Ae,Re,ue.width,ue.height,0,ue.data):console.warn("THREE.WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()"):Ie?lt&&t.texSubImage2D(i.TEXTURE_2D,Ae,0,0,ue.width,ue.height,de,_e,ue.data):t.texImage2D(i.TEXTURE_2D,Ae,Re,ue.width,ue.height,0,de,_e,ue.data)}else if(b.isDataArrayTexture)if(Ie){if(qe&&t.texStorage3D(i.TEXTURE_2D_ARRAY,Ye,Re,Z.width,Z.height,Z.depth),lt)if(b.layerUpdates.size>0){let Ae=rh(Z.width,Z.height,b.format,b.type);for(let Ge of b.layerUpdates){let Ue=Z.data.subarray(Ge*Ae/Z.data.BYTES_PER_ELEMENT,(Ge+1)*Ae/Z.data.BYTES_PER_ELEMENT);t.texSubImage3D(i.TEXTURE_2D_ARRAY,0,0,0,Ge,Z.width,Z.height,1,de,_e,Ue)}b.clearLayerUpdates()}else t.texSubImage3D(i.TEXTURE_2D_ARRAY,0,0,0,0,Z.width,Z.height,Z.depth,de,_e,Z.data)}else t.texImage3D(i.TEXTURE_2D_ARRAY,0,Re,Z.width,Z.height,Z.depth,0,de,_e,Z.data);else if(b.isData3DTexture)Ie?(qe&&t.texStorage3D(i.TEXTURE_3D,Ye,Re,Z.width,Z.height,Z.depth),lt&&t.texSubImage3D(i.TEXTURE_3D,0,0,0,0,Z.width,Z.height,Z.depth,de,_e,Z.data)):t.texImage3D(i.TEXTURE_3D,0,Re,Z.width,Z.height,Z.depth,0,de,_e,Z.data);else if(b.isFramebufferTexture){if(qe)if(Ie)t.texStorage2D(i.TEXTURE_2D,Ye,Re,Z.width,Z.height);else{let Ae=Z.width,Ge=Z.height;for(let Ue=0;Ue<Ye;Ue++)t.texImage2D(i.TEXTURE_2D,Ue,Re,Ae,Ge,0,de,_e,null),Ae>>=1,Ge>>=1}}else if(Fe.length>0){if(Ie&&qe){let Ae=je(Fe[0]);t.texStorage2D(i.TEXTURE_2D,Ye,Re,Ae.width,Ae.height)}for(let Ae=0,Ge=Fe.length;Ae<Ge;Ae++)ue=Fe[Ae],Ie?lt&&t.texSubImage2D(i.TEXTURE_2D,Ae,0,0,de,_e,ue):t.texImage2D(i.TEXTURE_2D,Ae,Re,de,_e,ue);b.generateMipmaps=!1}else if(Ie){if(qe){let Ae=je(Z);t.texStorage2D(i.TEXTURE_2D,Ye,Re,Ae.width,Ae.height)}lt&&t.texSubImage2D(i.TEXTURE_2D,0,0,0,de,_e,Z)}else t.texImage2D(i.TEXTURE_2D,0,Re,de,_e,Z);f(b)&&g(N),B.__version=w.version,b.onUpdate&&b.onUpdate(b)}T.__version=b.version}function ie(T,b,z,N,M,w){let B=a.convert(z.format,z.colorSpace),P=a.convert(z.type),te=x(z.internalFormat,B,P,z.colorSpace),j=n.get(b),Z=n.get(z);if(Z.__renderTarget=b,!j.__hasExternalTextures){let de=Math.max(1,b.width>>w),_e=Math.max(1,b.height>>w);M===i.TEXTURE_3D||M===i.TEXTURE_2D_ARRAY?t.texImage3D(M,w,te,de,_e,b.depth,0,B,P,null):t.texImage2D(M,w,te,de,_e,0,B,P,null)}t.bindFramebuffer(i.FRAMEBUFFER,T),ne(b)?o.framebufferTexture2DMultisampleEXT(i.FRAMEBUFFER,N,M,Z.__webglTexture,0,se(b)):(M===i.TEXTURE_2D||M>=i.TEXTURE_CUBE_MAP_POSITIVE_X&&M<=i.TEXTURE_CUBE_MAP_NEGATIVE_Z)&&i.framebufferTexture2D(i.FRAMEBUFFER,N,M,Z.__webglTexture,w),t.bindFramebuffer(i.FRAMEBUFFER,null)}function Te(T,b,z){if(i.bindRenderbuffer(i.RENDERBUFFER,T),b.depthBuffer){let N=b.depthTexture,M=N&&N.isDepthTexture?N.type:null,w=S(b.stencilBuffer,M),B=b.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT,P=se(b);ne(b)?o.renderbufferStorageMultisampleEXT(i.RENDERBUFFER,P,w,b.width,b.height):z?i.renderbufferStorageMultisample(i.RENDERBUFFER,P,w,b.width,b.height):i.renderbufferStorage(i.RENDERBUFFER,w,b.width,b.height),i.framebufferRenderbuffer(i.FRAMEBUFFER,B,i.RENDERBUFFER,T)}else{let N=b.textures;for(let M=0;M<N.length;M++){let w=N[M],B=a.convert(w.format,w.colorSpace),P=a.convert(w.type),te=x(w.internalFormat,B,P,w.colorSpace),j=se(b);z&&ne(b)===!1?i.renderbufferStorageMultisample(i.RENDERBUFFER,j,te,b.width,b.height):ne(b)?o.renderbufferStorageMultisampleEXT(i.RENDERBUFFER,j,te,b.width,b.height):i.renderbufferStorage(i.RENDERBUFFER,te,b.width,b.height)}}i.bindRenderbuffer(i.RENDERBUFFER,null)}function ze(T,b){if(b&&b.isWebGLCubeRenderTarget)throw new Error("Depth Texture with cube render targets is not supported");if(t.bindFramebuffer(i.FRAMEBUFFER,T),!b.depthTexture||!b.depthTexture.isDepthTexture)throw new Error("renderTarget.depthTexture must be an instance of THREE.DepthTexture");let z=n.get(b.depthTexture);z.__renderTarget=b,z.__webglTexture&&b.depthTexture.image.width===b.width&&b.depthTexture.image.height===b.height||(b.depthTexture.image.width=b.width,b.depthTexture.image.height=b.height,b.depthTexture.needsUpdate=!0),J(b.depthTexture,0);let N=z.__webglTexture,M=se(b);if(b.depthTexture.format===hs)ne(b)?o.framebufferTexture2DMultisampleEXT(i.FRAMEBUFFER,i.DEPTH_ATTACHMENT,i.TEXTURE_2D,N,0,M):i.framebufferTexture2D(i.FRAMEBUFFER,i.DEPTH_ATTACHMENT,i.TEXTURE_2D,N,0);else{if(b.depthTexture.format!==us)throw new Error("Unknown depthTexture format");ne(b)?o.framebufferTexture2DMultisampleEXT(i.FRAMEBUFFER,i.DEPTH_STENCIL_ATTACHMENT,i.TEXTURE_2D,N,0,M):i.framebufferTexture2D(i.FRAMEBUFFER,i.DEPTH_STENCIL_ATTACHMENT,i.TEXTURE_2D,N,0)}}function Ne(T){let b=n.get(T),z=T.isWebGLCubeRenderTarget===!0;if(b.__boundDepthTexture!==T.depthTexture){let N=T.depthTexture;if(b.__depthDisposeCallback&&b.__depthDisposeCallback(),N){let M=()=>{delete b.__boundDepthTexture,delete b.__depthDisposeCallback,N.removeEventListener("dispose",M)};N.addEventListener("dispose",M),b.__depthDisposeCallback=M}b.__boundDepthTexture=N}if(T.depthTexture&&!b.__autoAllocateDepthBuffer){if(z)throw new Error("target.depthTexture not supported in Cube render targets");let N=T.texture.mipmaps;N&&N.length>0?ze(b.__webglFramebuffer[0],T):ze(b.__webglFramebuffer,T)}else if(z){b.__webglDepthbuffer=[];for(let N=0;N<6;N++)if(t.bindFramebuffer(i.FRAMEBUFFER,b.__webglFramebuffer[N]),b.__webglDepthbuffer[N]===void 0)b.__webglDepthbuffer[N]=i.createRenderbuffer(),Te(b.__webglDepthbuffer[N],T,!1);else{let M=T.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT,w=b.__webglDepthbuffer[N];i.bindRenderbuffer(i.RENDERBUFFER,w),i.framebufferRenderbuffer(i.FRAMEBUFFER,M,i.RENDERBUFFER,w)}}else{let N=T.texture.mipmaps;if(N&&N.length>0?t.bindFramebuffer(i.FRAMEBUFFER,b.__webglFramebuffer[0]):t.bindFramebuffer(i.FRAMEBUFFER,b.__webglFramebuffer),b.__webglDepthbuffer===void 0)b.__webglDepthbuffer=i.createRenderbuffer(),Te(b.__webglDepthbuffer,T,!1);else{let M=T.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT,w=b.__webglDepthbuffer;i.bindRenderbuffer(i.RENDERBUFFER,w),i.framebufferRenderbuffer(i.FRAMEBUFFER,M,i.RENDERBUFFER,w)}}t.bindFramebuffer(i.FRAMEBUFFER,null)}let Oe=[],le=[];function se(T){return Math.min(r.maxSamples,T.samples)}function ne(T){let b=n.get(T);return T.samples>0&&e.has("WEBGL_multisampled_render_to_texture")===!0&&b.__useRenderToTexture!==!1}function Be(T,b){let z=T.colorSpace,N=T.format,M=T.type;return T.isCompressedTexture===!0||T.isVideoTexture===!0||z!==xr&&z!==Cr&&(ht.getTransfer(z)===ft?N===qn&&M===hi||console.warn("THREE.WebGLTextures: sRGB encoded textures have to use RGBAFormat and UnsignedByteType."):console.error("THREE.WebGLTextures: Unsupported texture color space:",z)),b}function je(T){return typeof HTMLImageElement!="undefined"&&T instanceof HTMLImageElement?(l.width=T.naturalWidth||T.width,l.height=T.naturalHeight||T.height):typeof VideoFrame!="undefined"&&T instanceof VideoFrame?(l.width=T.displayWidth,l.height=T.displayHeight):(l.width=T.width,l.height=T.height),l}this.allocateTextureUnit=function(){let T=D;return T>=r.maxTextures&&console.warn("THREE.WebGLTextures: Trying to use "+T+" texture units while this GPU supports only "+r.maxTextures),D+=1,T},this.resetTextureUnits=function(){D=0},this.setTexture2D=J,this.setTexture2DArray=function(T,b){let z=n.get(T);T.isRenderTargetTexture===!1&&T.version>0&&z.__version!==T.version?me(z,T,b):t.bindTexture(i.TEXTURE_2D_ARRAY,z.__webglTexture,i.TEXTURE0+b)},this.setTexture3D=function(T,b){let z=n.get(T);T.isRenderTargetTexture===!1&&T.version>0&&z.__version!==T.version?me(z,T,b):t.bindTexture(i.TEXTURE_3D,z.__webglTexture,i.TEXTURE0+b)},this.setTextureCube=function(T,b){let z=n.get(T);T.version>0&&z.__version!==T.version?(function(N,M,w){if(M.image.length!==6)return;let B=Q(N,M),P=M.source;t.bindTexture(i.TEXTURE_CUBE_MAP,N.__webglTexture,i.TEXTURE0+w);let te=n.get(P);if(P.version!==te.__version||B===!0){t.activeTexture(i.TEXTURE0+w);let j=ht.getPrimaries(ht.workingColorSpace),Z=M.colorSpace===Cr?null:ht.getPrimaries(M.colorSpace),de=M.colorSpace===Cr||j===Z?i.NONE:i.BROWSER_DEFAULT_WEBGL;i.pixelStorei(i.UNPACK_FLIP_Y_WEBGL,M.flipY),i.pixelStorei(i.UNPACK_PREMULTIPLY_ALPHA_WEBGL,M.premultiplyAlpha),i.pixelStorei(i.UNPACK_ALIGNMENT,M.unpackAlignment),i.pixelStorei(i.UNPACK_COLORSPACE_CONVERSION_WEBGL,de);let _e=M.isCompressedTexture||M.image[0].isCompressedTexture,ue=M.image[0]&&M.image[0].isDataTexture,Re=[];for(let Ee=0;Ee<6;Ee++)Re[Ee]=_e||ue?ue?M.image[Ee].image:M.image[Ee]:v(M.image[Ee],!0,r.maxCubemapSize),Re[Ee]=Be(M,Re[Ee]);let Fe=Re[0],Ie=a.convert(M.format,M.colorSpace),qe=a.convert(M.type),lt=x(M.internalFormat,Ie,qe,M.colorSpace),Ye=M.isVideoTexture!==!0,Ae=te.__version===void 0||B===!0,Ge=P.dataReady,Ue,rt=R(M,Fe);if(X(i.TEXTURE_CUBE_MAP,M),_e){Ye&&Ae&&t.texStorage2D(i.TEXTURE_CUBE_MAP,rt,lt,Fe.width,Fe.height);for(let Ee=0;Ee<6;Ee++){Ue=Re[Ee].mipmaps;for(let at=0;at<Ue.length;at++){let $e=Ue[at];M.format!==qn?Ie!==null?Ye?Ge&&t.compressedTexSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ee,at,0,0,$e.width,$e.height,Ie,$e.data):t.compressedTexImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ee,at,lt,$e.width,$e.height,0,$e.data):console.warn("THREE.WebGLRenderer: Attempt to load unsupported compressed texture format in .setTextureCube()"):Ye?Ge&&t.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ee,at,0,0,$e.width,$e.height,Ie,qe,$e.data):t.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ee,at,lt,$e.width,$e.height,0,Ie,qe,$e.data)}}}else{if(Ue=M.mipmaps,Ye&&Ae){Ue.length>0&&rt++;let Ee=je(Re[0]);t.texStorage2D(i.TEXTURE_CUBE_MAP,rt,lt,Ee.width,Ee.height)}for(let Ee=0;Ee<6;Ee++)if(ue){Ye?Ge&&t.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ee,0,0,0,Re[Ee].width,Re[Ee].height,Ie,qe,Re[Ee].data):t.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ee,0,lt,Re[Ee].width,Re[Ee].height,0,Ie,qe,Re[Ee].data);for(let at=0;at<Ue.length;at++){let $e=Ue[at].image[Ee].image;Ye?Ge&&t.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ee,at+1,0,0,$e.width,$e.height,Ie,qe,$e.data):t.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ee,at+1,lt,$e.width,$e.height,0,Ie,qe,$e.data)}}else{Ye?Ge&&t.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ee,0,0,0,Ie,qe,Re[Ee]):t.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ee,0,lt,Ie,qe,Re[Ee]);for(let at=0;at<Ue.length;at++){let $e=Ue[at];Ye?Ge&&t.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ee,at+1,0,0,Ie,qe,$e.image[Ee]):t.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+Ee,at+1,lt,Ie,qe,$e.image[Ee])}}}f(M)&&g(i.TEXTURE_CUBE_MAP),te.__version=P.version,M.onUpdate&&M.onUpdate(M)}N.__version=M.version})(z,T,b):t.bindTexture(i.TEXTURE_CUBE_MAP,z.__webglTexture,i.TEXTURE0+b)},this.rebindTextures=function(T,b,z){let N=n.get(T);b!==void 0&&ie(N.__webglFramebuffer,T,T.texture,i.COLOR_ATTACHMENT0,i.TEXTURE_2D,0),z!==void 0&&Ne(T)},this.setupRenderTarget=function(T){let b=T.texture,z=n.get(T),N=n.get(b);T.addEventListener("dispose",U);let M=T.textures,w=T.isWebGLCubeRenderTarget===!0,B=M.length>1;if(B||(N.__webglTexture===void 0&&(N.__webglTexture=i.createTexture()),N.__version=b.version,s.memory.textures++),w){z.__webglFramebuffer=[];for(let P=0;P<6;P++)if(b.mipmaps&&b.mipmaps.length>0){z.__webglFramebuffer[P]=[];for(let te=0;te<b.mipmaps.length;te++)z.__webglFramebuffer[P][te]=i.createFramebuffer()}else z.__webglFramebuffer[P]=i.createFramebuffer()}else{if(b.mipmaps&&b.mipmaps.length>0){z.__webglFramebuffer=[];for(let P=0;P<b.mipmaps.length;P++)z.__webglFramebuffer[P]=i.createFramebuffer()}else z.__webglFramebuffer=i.createFramebuffer();if(B)for(let P=0,te=M.length;P<te;P++){let j=n.get(M[P]);j.__webglTexture===void 0&&(j.__webglTexture=i.createTexture(),s.memory.textures++)}if(T.samples>0&&ne(T)===!1){z.__webglMultisampledFramebuffer=i.createFramebuffer(),z.__webglColorRenderbuffer=[],t.bindFramebuffer(i.FRAMEBUFFER,z.__webglMultisampledFramebuffer);for(let P=0;P<M.length;P++){let te=M[P];z.__webglColorRenderbuffer[P]=i.createRenderbuffer(),i.bindRenderbuffer(i.RENDERBUFFER,z.__webglColorRenderbuffer[P]);let j=a.convert(te.format,te.colorSpace),Z=a.convert(te.type),de=x(te.internalFormat,j,Z,te.colorSpace,T.isXRRenderTarget===!0),_e=se(T);i.renderbufferStorageMultisample(i.RENDERBUFFER,_e,de,T.width,T.height),i.framebufferRenderbuffer(i.FRAMEBUFFER,i.COLOR_ATTACHMENT0+P,i.RENDERBUFFER,z.__webglColorRenderbuffer[P])}i.bindRenderbuffer(i.RENDERBUFFER,null),T.depthBuffer&&(z.__webglDepthRenderbuffer=i.createRenderbuffer(),Te(z.__webglDepthRenderbuffer,T,!0)),t.bindFramebuffer(i.FRAMEBUFFER,null)}}if(w){t.bindTexture(i.TEXTURE_CUBE_MAP,N.__webglTexture),X(i.TEXTURE_CUBE_MAP,b);for(let P=0;P<6;P++)if(b.mipmaps&&b.mipmaps.length>0)for(let te=0;te<b.mipmaps.length;te++)ie(z.__webglFramebuffer[P][te],T,b,i.COLOR_ATTACHMENT0,i.TEXTURE_CUBE_MAP_POSITIVE_X+P,te);else ie(z.__webglFramebuffer[P],T,b,i.COLOR_ATTACHMENT0,i.TEXTURE_CUBE_MAP_POSITIVE_X+P,0);f(b)&&g(i.TEXTURE_CUBE_MAP),t.unbindTexture()}else if(B){for(let P=0,te=M.length;P<te;P++){let j=M[P],Z=n.get(j),de=i.TEXTURE_2D;(T.isWebGL3DRenderTarget||T.isWebGLArrayRenderTarget)&&(de=T.isWebGL3DRenderTarget?i.TEXTURE_3D:i.TEXTURE_2D_ARRAY),t.bindTexture(de,Z.__webglTexture),X(de,j),ie(z.__webglFramebuffer,T,j,i.COLOR_ATTACHMENT0+P,de,0),f(j)&&g(de)}t.unbindTexture()}else{let P=i.TEXTURE_2D;if((T.isWebGL3DRenderTarget||T.isWebGLArrayRenderTarget)&&(P=T.isWebGL3DRenderTarget?i.TEXTURE_3D:i.TEXTURE_2D_ARRAY),t.bindTexture(P,N.__webglTexture),X(P,b),b.mipmaps&&b.mipmaps.length>0)for(let te=0;te<b.mipmaps.length;te++)ie(z.__webglFramebuffer[te],T,b,i.COLOR_ATTACHMENT0,P,te);else ie(z.__webglFramebuffer,T,b,i.COLOR_ATTACHMENT0,P,0);f(b)&&g(P),t.unbindTexture()}T.depthBuffer&&Ne(T)},this.updateRenderTargetMipmap=function(T){let b=T.textures;for(let z=0,N=b.length;z<N;z++){let M=b[z];if(f(M)){let w=y(T),B=n.get(M).__webglTexture;t.bindTexture(w,B),g(w),t.unbindTexture()}}},this.updateMultisampleRenderTarget=function(T){if(T.samples>0){if(ne(T)===!1){let b=T.textures,z=T.width,N=T.height,M=i.COLOR_BUFFER_BIT,w=T.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT,B=n.get(T),P=b.length>1;if(P)for(let j=0;j<b.length;j++)t.bindFramebuffer(i.FRAMEBUFFER,B.__webglMultisampledFramebuffer),i.framebufferRenderbuffer(i.FRAMEBUFFER,i.COLOR_ATTACHMENT0+j,i.RENDERBUFFER,null),t.bindFramebuffer(i.FRAMEBUFFER,B.__webglFramebuffer),i.framebufferTexture2D(i.DRAW_FRAMEBUFFER,i.COLOR_ATTACHMENT0+j,i.TEXTURE_2D,null,0);t.bindFramebuffer(i.READ_FRAMEBUFFER,B.__webglMultisampledFramebuffer);let te=T.texture.mipmaps;te&&te.length>0?t.bindFramebuffer(i.DRAW_FRAMEBUFFER,B.__webglFramebuffer[0]):t.bindFramebuffer(i.DRAW_FRAMEBUFFER,B.__webglFramebuffer);for(let j=0;j<b.length;j++){if(T.resolveDepthBuffer&&(T.depthBuffer&&(M|=i.DEPTH_BUFFER_BIT),T.stencilBuffer&&T.resolveStencilBuffer&&(M|=i.STENCIL_BUFFER_BIT)),P){i.framebufferRenderbuffer(i.READ_FRAMEBUFFER,i.COLOR_ATTACHMENT0,i.RENDERBUFFER,B.__webglColorRenderbuffer[j]);let Z=n.get(b[j]).__webglTexture;i.framebufferTexture2D(i.DRAW_FRAMEBUFFER,i.COLOR_ATTACHMENT0,i.TEXTURE_2D,Z,0)}i.blitFramebuffer(0,0,z,N,0,0,z,N,M,i.NEAREST),c===!0&&(Oe.length=0,le.length=0,Oe.push(i.COLOR_ATTACHMENT0+j),T.depthBuffer&&T.resolveDepthBuffer===!1&&(Oe.push(w),le.push(w),i.invalidateFramebuffer(i.DRAW_FRAMEBUFFER,le)),i.invalidateFramebuffer(i.READ_FRAMEBUFFER,Oe))}if(t.bindFramebuffer(i.READ_FRAMEBUFFER,null),t.bindFramebuffer(i.DRAW_FRAMEBUFFER,null),P)for(let j=0;j<b.length;j++){t.bindFramebuffer(i.FRAMEBUFFER,B.__webglMultisampledFramebuffer),i.framebufferRenderbuffer(i.FRAMEBUFFER,i.COLOR_ATTACHMENT0+j,i.RENDERBUFFER,B.__webglColorRenderbuffer[j]);let Z=n.get(b[j]).__webglTexture;t.bindFramebuffer(i.FRAMEBUFFER,B.__webglFramebuffer),i.framebufferTexture2D(i.DRAW_FRAMEBUFFER,i.COLOR_ATTACHMENT0+j,i.TEXTURE_2D,Z,0)}t.bindFramebuffer(i.DRAW_FRAMEBUFFER,B.__webglMultisampledFramebuffer)}else if(T.depthBuffer&&T.resolveDepthBuffer===!1&&c){let b=T.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT;i.invalidateFramebuffer(i.DRAW_FRAMEBUFFER,[b])}}},this.setupDepthRenderbuffer=Ne,this.setupFrameBufferTexture=ie,this.useMultisampledRTT=ne}function Rm(i,e){return{convert:function(t,n=Cr){let r,a=ht.getTransfer(n);if(t===hi)return i.UNSIGNED_BYTE;if(t===Zo)return i.UNSIGNED_SHORT_4_4_4_4;if(t===Jo)return i.UNSIGNED_SHORT_5_5_5_1;if(t===yc)return i.UNSIGNED_INT_5_9_9_9_REV;if(t===xc)return i.UNSIGNED_INT_10F_11F_11F_REV;if(t===vc)return i.BYTE;if(t===_c)return i.SHORT;if(t===ua)return i.UNSIGNED_SHORT;if(t===Yo)return i.INT;if(t===Rr)return i.UNSIGNED_INT;if(t===jn)return i.FLOAT;if(t===da)return i.HALF_FLOAT;if(t===Ku)return i.ALPHA;if(t===$u)return i.RGB;if(t===qn)return i.RGBA;if(t===hs)return i.DEPTH_COMPONENT;if(t===us)return i.DEPTH_STENCIL;if(t===Ko)return i.RED;if(t===$o)return i.RED_INTEGER;if(t===Qu)return i.RG;if(t===Mc)return i.RG_INTEGER;if(t===Sc)return i.RGBA_INTEGER;if(t===Qo||t===el||t===tl||t===nl)if(a===ft){if(r=e.get("WEBGL_compressed_texture_s3tc_srgb"),r===null)return null;if(t===Qo)return r.COMPRESSED_SRGB_S3TC_DXT1_EXT;if(t===el)return r.COMPRESSED_SRGB_ALPHA_S3TC_DXT1_EXT;if(t===tl)return r.COMPRESSED_SRGB_ALPHA_S3TC_DXT3_EXT;if(t===nl)return r.COMPRESSED_SRGB_ALPHA_S3TC_DXT5_EXT}else{if(r=e.get("WEBGL_compressed_texture_s3tc"),r===null)return null;if(t===Qo)return r.COMPRESSED_RGB_S3TC_DXT1_EXT;if(t===el)return r.COMPRESSED_RGBA_S3TC_DXT1_EXT;if(t===tl)return r.COMPRESSED_RGBA_S3TC_DXT3_EXT;if(t===nl)return r.COMPRESSED_RGBA_S3TC_DXT5_EXT}if(t===bc||t===Tc||t===Ec||t===wc){if(r=e.get("WEBGL_compressed_texture_pvrtc"),r===null)return null;if(t===bc)return r.COMPRESSED_RGB_PVRTC_4BPPV1_IMG;if(t===Tc)return r.COMPRESSED_RGB_PVRTC_2BPPV1_IMG;if(t===Ec)return r.COMPRESSED_RGBA_PVRTC_4BPPV1_IMG;if(t===wc)return r.COMPRESSED_RGBA_PVRTC_2BPPV1_IMG}if(t===Ac||t===Rc||t===Cc){if(r=e.get("WEBGL_compressed_texture_etc"),r===null)return null;if(t===Ac||t===Rc)return a===ft?r.COMPRESSED_SRGB8_ETC2:r.COMPRESSED_RGB8_ETC2;if(t===Cc)return a===ft?r.COMPRESSED_SRGB8_ALPHA8_ETC2_EAC:r.COMPRESSED_RGBA8_ETC2_EAC}if(t===Ic||t===Pc||t===Lc||t===Dc||t===Uc||t===Nc||t===Fc||t===Oc||t===Bc||t===kc||t===zc||t===Hc||t===Gc||t===Vc){if(r=e.get("WEBGL_compressed_texture_astc"),r===null)return null;if(t===Ic)return a===ft?r.COMPRESSED_SRGB8_ALPHA8_ASTC_4x4_KHR:r.COMPRESSED_RGBA_ASTC_4x4_KHR;if(t===Pc)return a===ft?r.COMPRESSED_SRGB8_ALPHA8_ASTC_5x4_KHR:r.COMPRESSED_RGBA_ASTC_5x4_KHR;if(t===Lc)return a===ft?r.COMPRESSED_SRGB8_ALPHA8_ASTC_5x5_KHR:r.COMPRESSED_RGBA_ASTC_5x5_KHR;if(t===Dc)return a===ft?r.COMPRESSED_SRGB8_ALPHA8_ASTC_6x5_KHR:r.COMPRESSED_RGBA_ASTC_6x5_KHR;if(t===Uc)return a===ft?r.COMPRESSED_SRGB8_ALPHA8_ASTC_6x6_KHR:r.COMPRESSED_RGBA_ASTC_6x6_KHR;if(t===Nc)return a===ft?r.COMPRESSED_SRGB8_ALPHA8_ASTC_8x5_KHR:r.COMPRESSED_RGBA_ASTC_8x5_KHR;if(t===Fc)return a===ft?r.COMPRESSED_SRGB8_ALPHA8_ASTC_8x6_KHR:r.COMPRESSED_RGBA_ASTC_8x6_KHR;if(t===Oc)return a===ft?r.COMPRESSED_SRGB8_ALPHA8_ASTC_8x8_KHR:r.COMPRESSED_RGBA_ASTC_8x8_KHR;if(t===Bc)return a===ft?r.COMPRESSED_SRGB8_ALPHA8_ASTC_10x5_KHR:r.COMPRESSED_RGBA_ASTC_10x5_KHR;if(t===kc)return a===ft?r.COMPRESSED_SRGB8_ALPHA8_ASTC_10x6_KHR:r.COMPRESSED_RGBA_ASTC_10x6_KHR;if(t===zc)return a===ft?r.COMPRESSED_SRGB8_ALPHA8_ASTC_10x8_KHR:r.COMPRESSED_RGBA_ASTC_10x8_KHR;if(t===Hc)return a===ft?r.COMPRESSED_SRGB8_ALPHA8_ASTC_10x10_KHR:r.COMPRESSED_RGBA_ASTC_10x10_KHR;if(t===Gc)return a===ft?r.COMPRESSED_SRGB8_ALPHA8_ASTC_12x10_KHR:r.COMPRESSED_RGBA_ASTC_12x10_KHR;if(t===Vc)return a===ft?r.COMPRESSED_SRGB8_ALPHA8_ASTC_12x12_KHR:r.COMPRESSED_RGBA_ASTC_12x12_KHR}if(t===Wc||t===Xc||t===jc){if(r=e.get("EXT_texture_compression_bptc"),r===null)return null;if(t===Wc)return a===ft?r.COMPRESSED_SRGB_ALPHA_BPTC_UNORM_EXT:r.COMPRESSED_RGBA_BPTC_UNORM_EXT;if(t===Xc)return r.COMPRESSED_RGB_BPTC_SIGNED_FLOAT_EXT;if(t===jc)return r.COMPRESSED_RGB_BPTC_UNSIGNED_FLOAT_EXT}if(t===qc||t===Yc||t===Zc||t===Jc){if(r=e.get("EXT_texture_compression_rgtc"),r===null)return null;if(t===qc)return r.COMPRESSED_RED_RGTC1_EXT;if(t===Yc)return r.COMPRESSED_SIGNED_RED_RGTC1_EXT;if(t===Zc)return r.COMPRESSED_RED_GREEN_RGTC2_EXT;if(t===Jc)return r.COMPRESSED_SIGNED_RED_GREEN_RGTC2_EXT}return t===pa?i.UNSIGNED_INT_24_8:i[t]!==void 0?i[t]:null}}}var vh=class{constructor(){this.texture=null,this.mesh=null,this.depthNear=0,this.depthFar=0}init(e,t){if(this.texture===null){let n=new qa(e.texture);e.depthNear===t.depthNear&&e.depthFar===t.depthFar||(this.depthNear=e.depthNear,this.depthFar=e.depthFar),this.texture=n}}getMesh(e){if(this.texture!==null&&this.mesh===null){let t=e.cameras[0].viewport,n=new Dt({vertexShader:`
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

}`,uniforms:{depthColor:{value:this.texture},depthWidth:{value:t.z},depthHeight:{value:t.w}}});this.mesh=new ke(new on(20,20),n)}return this.mesh}reset(){this.texture=null,this.mesh=null}getDepthTexture(){return this.texture}},_h=class extends Ri{constructor(e,t){super();let n=this,r=null,a=1,s=null,o="local-floor",c=1,l=null,h=null,u=null,d=null,p=null,m=null,v=typeof XRWebGLBinding!="undefined",f=new vh,g={},y=t.getContextAttributes(),x=null,S=null,R=[],C=[],U=new pe,k=null,D=new sn;D.viewport=new Tt;let J=new sn;J.viewport=new Tt;let K=[D,J],V=new Fo,ae=null,X=null;function Q(le){let se=C.indexOf(le.inputSource);if(se===-1)return;let ne=R[se];ne!==void 0&&(ne.update(le.inputSource,le.frame,l||s),ne.dispatchEvent({type:le.type,data:le.inputSource}))}function $(){r.removeEventListener("select",Q),r.removeEventListener("selectstart",Q),r.removeEventListener("selectend",Q),r.removeEventListener("squeeze",Q),r.removeEventListener("squeezestart",Q),r.removeEventListener("squeezeend",Q),r.removeEventListener("end",$),r.removeEventListener("inputsourceschange",me);for(let le=0;le<R.length;le++){let se=C[le];se!==null&&(C[le]=null,R[le].disconnect(se))}ae=null,X=null,f.reset();for(let le in g)delete g[le];e.setRenderTarget(x),p=null,d=null,u=null,r=null,S=null,Oe.stop(),n.isPresenting=!1,e.setPixelRatio(k),e.setSize(U.width,U.height,!1),n.dispatchEvent({type:"sessionend"})}function me(le){for(let se=0;se<le.removed.length;se++){let ne=le.removed[se],Be=C.indexOf(ne);Be>=0&&(C[Be]=null,R[Be].disconnect(ne))}for(let se=0;se<le.added.length;se++){let ne=le.added[se],Be=C.indexOf(ne);if(Be===-1){for(let T=0;T<R.length;T++){if(T>=C.length){C.push(ne),Be=T;break}if(C[T]===null){C[T]=ne,Be=T;break}}if(Be===-1)break}let je=R[Be];je&&je.connect(ne)}}this.cameraAutoUpdate=!0,this.enabled=!1,this.isPresenting=!1,this.getController=function(le){let se=R[le];return se===void 0&&(se=new aa,R[le]=se),se.getTargetRaySpace()},this.getControllerGrip=function(le){let se=R[le];return se===void 0&&(se=new aa,R[le]=se),se.getGripSpace()},this.getHand=function(le){let se=R[le];return se===void 0&&(se=new aa,R[le]=se),se.getHandSpace()},this.setFramebufferScaleFactor=function(le){a=le,n.isPresenting===!0&&console.warn("THREE.WebXRManager: Cannot change framebuffer scale while presenting.")},this.setReferenceSpaceType=function(le){o=le,n.isPresenting===!0&&console.warn("THREE.WebXRManager: Cannot change reference space type while presenting.")},this.getReferenceSpace=function(){return l||s},this.setReferenceSpace=function(le){l=le},this.getBaseLayer=function(){return d!==null?d:p},this.getBinding=function(){return u===null&&v&&(u=new XRWebGLBinding(r,t)),u},this.getFrame=function(){return m},this.getSession=function(){return r},this.setSession=async function(le){if(r=le,r!==null){if(x=e.getRenderTarget(),r.addEventListener("select",Q),r.addEventListener("selectstart",Q),r.addEventListener("selectend",Q),r.addEventListener("squeeze",Q),r.addEventListener("squeezestart",Q),r.addEventListener("squeezeend",Q),r.addEventListener("end",$),r.addEventListener("inputsourceschange",me),y.xrCompatible!==!0&&await t.makeXRCompatible(),k=e.getPixelRatio(),e.getSize(U),v&&"createProjectionLayer"in XRWebGLBinding.prototype){let se=null,ne=null,Be=null;y.depth&&(Be=y.stencil?t.DEPTH24_STENCIL8:t.DEPTH_COMPONENT24,se=y.stencil?us:hs,ne=y.stencil?pa:Rr);let je={colorFormat:t.RGBA8,depthFormat:Be,scaleFactor:a};u=this.getBinding(),d=u.createProjectionLayer(je),r.updateRenderState({layers:[d]}),e.setPixelRatio(1),e.setSize(d.textureWidth,d.textureHeight,!1),S=new xn(d.textureWidth,d.textureHeight,{format:qn,type:hi,depthTexture:new ja(d.textureWidth,d.textureHeight,ne,void 0,void 0,void 0,void 0,void 0,void 0,se),stencilBuffer:y.stencil,colorSpace:e.outputColorSpace,samples:y.antialias?4:0,resolveDepthBuffer:d.ignoreDepthValues===!1,resolveStencilBuffer:d.ignoreDepthValues===!1})}else{let se={antialias:y.antialias,alpha:!0,depth:y.depth,stencil:y.stencil,framebufferScaleFactor:a};p=new XRWebGLLayer(r,t,se),r.updateRenderState({baseLayer:p}),e.setPixelRatio(1),e.setSize(p.framebufferWidth,p.framebufferHeight,!1),S=new xn(p.framebufferWidth,p.framebufferHeight,{format:qn,type:hi,colorSpace:e.outputColorSpace,stencilBuffer:y.stencil,resolveDepthBuffer:p.ignoreDepthValues===!1,resolveStencilBuffer:p.ignoreDepthValues===!1})}S.isXRRenderTarget=!0,this.setFoveation(c),l=null,s=await r.requestReferenceSpace(o),Oe.setContext(r),Oe.start(),n.isPresenting=!0,n.dispatchEvent({type:"sessionstart"})}},this.getEnvironmentBlendMode=function(){if(r!==null)return r.environmentBlendMode},this.getDepthTexture=function(){return f.getDepthTexture()};let ie=new E,Te=new E;function ze(le,se){se===null?le.matrixWorld.copy(le.matrix):le.matrixWorld.multiplyMatrices(se.matrixWorld,le.matrix),le.matrixWorldInverse.copy(le.matrixWorld).invert()}this.updateCamera=function(le){if(r===null)return;let se=le.near,ne=le.far;f.texture!==null&&(f.depthNear>0&&(se=f.depthNear),f.depthFar>0&&(ne=f.depthFar)),V.near=J.near=D.near=se,V.far=J.far=D.far=ne,ae===V.near&&X===V.far||(r.updateRenderState({depthNear:V.near,depthFar:V.far}),ae=V.near,X=V.far),V.layers.mask=6|le.layers.mask,D.layers.mask=3&V.layers.mask,J.layers.mask=5&V.layers.mask;let Be=le.parent,je=V.cameras;ze(V,Be);for(let T=0;T<je.length;T++)ze(je[T],Be);je.length===2?(function(T,b,z){ie.setFromMatrixPosition(b.matrixWorld),Te.setFromMatrixPosition(z.matrixWorld);let N=ie.distanceTo(Te),M=b.projectionMatrix.elements,w=z.projectionMatrix.elements,B=M[14]/(M[10]-1),P=M[14]/(M[10]+1),te=(M[9]+1)/M[5],j=(M[9]-1)/M[5],Z=(M[8]-1)/M[0],de=(w[8]+1)/w[0],_e=B*Z,ue=B*de,Re=N/(-Z+de),Fe=Re*-Z;if(b.matrixWorld.decompose(T.position,T.quaternion,T.scale),T.translateX(Fe),T.translateZ(Re),T.matrixWorld.compose(T.position,T.quaternion,T.scale),T.matrixWorldInverse.copy(T.matrixWorld).invert(),M[10]===-1)T.projectionMatrix.copy(b.projectionMatrix),T.projectionMatrixInverse.copy(b.projectionMatrixInverse);else{let Ie=B+Re,qe=P+Re,lt=_e-Fe,Ye=ue+(N-Fe),Ae=te*P/qe*Ie,Ge=j*P/qe*Ie;T.projectionMatrix.makePerspective(lt,Ye,Ae,Ge,Ie,qe),T.projectionMatrixInverse.copy(T.projectionMatrix).invert()}})(V,D,J):V.projectionMatrix.copy(D.projectionMatrix),(function(T,b,z){z===null?T.matrix.copy(b.matrixWorld):(T.matrix.copy(z.matrixWorld),T.matrix.invert(),T.matrix.multiply(b.matrixWorld)),T.matrix.decompose(T.position,T.quaternion,T.scale),T.updateMatrixWorld(!0),T.projectionMatrix.copy(b.projectionMatrix),T.projectionMatrixInverse.copy(b.projectionMatrixInverse),T.isPerspectiveCamera&&(T.fov=2*ta*Math.atan(1/T.projectionMatrix.elements[5]),T.zoom=1)})(le,V,Be)},this.getCamera=function(){return V},this.getFoveation=function(){if(d!==null||p!==null)return c},this.setFoveation=function(le){c=le,d!==null&&(d.fixedFoveation=le),p!==null&&p.fixedFoveation!==void 0&&(p.fixedFoveation=le)},this.hasDepthSensing=function(){return f.texture!==null},this.getDepthSensingMesh=function(){return f.getMesh(V)},this.getCameraTexture=function(le){return g[le]};let Ne=null,Oe=new Hd;Oe.setAnimationLoop(function(le,se){if(h=se.getViewerPose(l||s),m=se,h!==null){let ne=h.views;p!==null&&(e.setRenderTargetFramebuffer(S,p.framebuffer),e.setRenderTarget(S));let Be=!1;ne.length!==V.cameras.length&&(V.cameras.length=0,Be=!0);for(let T=0;T<ne.length;T++){let b=ne[T],z=null;if(p!==null)z=p.getViewport(b);else{let M=u.getViewSubImage(d,b);z=M.viewport,T===0&&(e.setRenderTargetTextures(S,M.colorTexture,M.depthStencilTexture),e.setRenderTarget(S))}let N=K[T];N===void 0&&(N=new sn,N.layers.enable(T),N.viewport=new Tt,K[T]=N),N.matrix.fromArray(b.transform.matrix),N.matrix.decompose(N.position,N.quaternion,N.scale),N.projectionMatrix.fromArray(b.projectionMatrix),N.projectionMatrixInverse.copy(N.projectionMatrix).invert(),N.viewport.set(z.x,z.y,z.width,z.height),T===0&&(V.matrix.copy(N.matrix),V.matrix.decompose(V.position,V.quaternion,V.scale)),Be===!0&&V.cameras.push(N)}let je=r.enabledFeatures;if(je&&je.includes("depth-sensing")&&r.depthUsage=="gpu-optimized"&&v){u=n.getBinding();let T=u.getDepthInformation(ne[0]);T&&T.isValid&&T.texture&&f.init(T,r.renderState)}if(je&&je.includes("camera-access")&&v){e.state.unbindTexture(),u=n.getBinding();for(let T=0;T<ne.length;T++){let b=ne[T].camera;if(b){let z=g[b];z||(z=new qa,g[b]=z);let N=u.getCameraImage(b);z.sourceTexture=N}}}}for(let ne=0;ne<R.length;ne++){let Be=C[ne],je=R[ne];Be!==null&&je!==void 0&&je.update(Be,se,l||s)}Ne&&Ne(le,se),se.detectedPlanes&&n.dispatchEvent({type:"planesdetected",data:se}),m=null}),this.setAnimationLoop=function(le){Ne=le},this.dispose=function(){}}},Dr=new en,Cm=new We;function Im(i,e){function t(r,a){r.matrixAutoUpdate===!0&&r.updateMatrix(),a.value.copy(r.matrix)}function n(r,a){r.opacity.value=a.opacity,a.color&&r.diffuse.value.copy(a.color),a.emissive&&r.emissive.value.copy(a.emissive).multiplyScalar(a.emissiveIntensity),a.map&&(r.map.value=a.map,t(a.map,r.mapTransform)),a.alphaMap&&(r.alphaMap.value=a.alphaMap,t(a.alphaMap,r.alphaMapTransform)),a.bumpMap&&(r.bumpMap.value=a.bumpMap,t(a.bumpMap,r.bumpMapTransform),r.bumpScale.value=a.bumpScale,a.side===zt&&(r.bumpScale.value*=-1)),a.normalMap&&(r.normalMap.value=a.normalMap,t(a.normalMap,r.normalMapTransform),r.normalScale.value.copy(a.normalScale),a.side===zt&&r.normalScale.value.negate()),a.displacementMap&&(r.displacementMap.value=a.displacementMap,t(a.displacementMap,r.displacementMapTransform),r.displacementScale.value=a.displacementScale,r.displacementBias.value=a.displacementBias),a.emissiveMap&&(r.emissiveMap.value=a.emissiveMap,t(a.emissiveMap,r.emissiveMapTransform)),a.specularMap&&(r.specularMap.value=a.specularMap,t(a.specularMap,r.specularMapTransform)),a.alphaTest>0&&(r.alphaTest.value=a.alphaTest);let s=e.get(a),o=s.envMap,c=s.envMapRotation;o&&(r.envMap.value=o,Dr.copy(c),Dr.x*=-1,Dr.y*=-1,Dr.z*=-1,o.isCubeTexture&&o.isRenderTargetTexture===!1&&(Dr.y*=-1,Dr.z*=-1),r.envMapRotation.value.setFromMatrix4(Cm.makeRotationFromEuler(Dr)),r.flipEnvMap.value=o.isCubeTexture&&o.isRenderTargetTexture===!1?-1:1,r.reflectivity.value=a.reflectivity,r.ior.value=a.ior,r.refractionRatio.value=a.refractionRatio),a.lightMap&&(r.lightMap.value=a.lightMap,r.lightMapIntensity.value=a.lightMapIntensity,t(a.lightMap,r.lightMapTransform)),a.aoMap&&(r.aoMap.value=a.aoMap,r.aoMapIntensity.value=a.aoMapIntensity,t(a.aoMap,r.aoMapTransform))}return{refreshFogUniforms:function(r,a){a.color.getRGB(r.fogColor.value,th(i)),a.isFog?(r.fogNear.value=a.near,r.fogFar.value=a.far):a.isFogExp2&&(r.fogDensity.value=a.density)},refreshMaterialUniforms:function(r,a,s,o,c){a.isMeshBasicMaterial||a.isMeshLambertMaterial?n(r,a):a.isMeshToonMaterial?(n(r,a),(function(l,h){h.gradientMap&&(l.gradientMap.value=h.gradientMap)})(r,a)):a.isMeshPhongMaterial?(n(r,a),(function(l,h){l.specular.value.copy(h.specular),l.shininess.value=Math.max(h.shininess,1e-4)})(r,a)):a.isMeshStandardMaterial?(n(r,a),(function(l,h){l.metalness.value=h.metalness,h.metalnessMap&&(l.metalnessMap.value=h.metalnessMap,t(h.metalnessMap,l.metalnessMapTransform)),l.roughness.value=h.roughness,h.roughnessMap&&(l.roughnessMap.value=h.roughnessMap,t(h.roughnessMap,l.roughnessMapTransform)),h.envMap&&(l.envMapIntensity.value=h.envMapIntensity)})(r,a),a.isMeshPhysicalMaterial&&(function(l,h,u){l.ior.value=h.ior,h.sheen>0&&(l.sheenColor.value.copy(h.sheenColor).multiplyScalar(h.sheen),l.sheenRoughness.value=h.sheenRoughness,h.sheenColorMap&&(l.sheenColorMap.value=h.sheenColorMap,t(h.sheenColorMap,l.sheenColorMapTransform)),h.sheenRoughnessMap&&(l.sheenRoughnessMap.value=h.sheenRoughnessMap,t(h.sheenRoughnessMap,l.sheenRoughnessMapTransform))),h.clearcoat>0&&(l.clearcoat.value=h.clearcoat,l.clearcoatRoughness.value=h.clearcoatRoughness,h.clearcoatMap&&(l.clearcoatMap.value=h.clearcoatMap,t(h.clearcoatMap,l.clearcoatMapTransform)),h.clearcoatRoughnessMap&&(l.clearcoatRoughnessMap.value=h.clearcoatRoughnessMap,t(h.clearcoatRoughnessMap,l.clearcoatRoughnessMapTransform)),h.clearcoatNormalMap&&(l.clearcoatNormalMap.value=h.clearcoatNormalMap,t(h.clearcoatNormalMap,l.clearcoatNormalMapTransform),l.clearcoatNormalScale.value.copy(h.clearcoatNormalScale),h.side===zt&&l.clearcoatNormalScale.value.negate())),h.dispersion>0&&(l.dispersion.value=h.dispersion),h.iridescence>0&&(l.iridescence.value=h.iridescence,l.iridescenceIOR.value=h.iridescenceIOR,l.iridescenceThicknessMinimum.value=h.iridescenceThicknessRange[0],l.iridescenceThicknessMaximum.value=h.iridescenceThicknessRange[1],h.iridescenceMap&&(l.iridescenceMap.value=h.iridescenceMap,t(h.iridescenceMap,l.iridescenceMapTransform)),h.iridescenceThicknessMap&&(l.iridescenceThicknessMap.value=h.iridescenceThicknessMap,t(h.iridescenceThicknessMap,l.iridescenceThicknessMapTransform))),h.transmission>0&&(l.transmission.value=h.transmission,l.transmissionSamplerMap.value=u.texture,l.transmissionSamplerSize.value.set(u.width,u.height),h.transmissionMap&&(l.transmissionMap.value=h.transmissionMap,t(h.transmissionMap,l.transmissionMapTransform)),l.thickness.value=h.thickness,h.thicknessMap&&(l.thicknessMap.value=h.thicknessMap,t(h.thicknessMap,l.thicknessMapTransform)),l.attenuationDistance.value=h.attenuationDistance,l.attenuationColor.value.copy(h.attenuationColor)),h.anisotropy>0&&(l.anisotropyVector.value.set(h.anisotropy*Math.cos(h.anisotropyRotation),h.anisotropy*Math.sin(h.anisotropyRotation)),h.anisotropyMap&&(l.anisotropyMap.value=h.anisotropyMap,t(h.anisotropyMap,l.anisotropyMapTransform))),l.specularIntensity.value=h.specularIntensity,l.specularColor.value.copy(h.specularColor),h.specularColorMap&&(l.specularColorMap.value=h.specularColorMap,t(h.specularColorMap,l.specularColorMapTransform)),h.specularIntensityMap&&(l.specularIntensityMap.value=h.specularIntensityMap,t(h.specularIntensityMap,l.specularIntensityMapTransform))})(r,a,c)):a.isMeshMatcapMaterial?(n(r,a),(function(l,h){h.matcap&&(l.matcap.value=h.matcap)})(r,a)):a.isMeshDepthMaterial?n(r,a):a.isMeshDistanceMaterial?(n(r,a),(function(l,h){let u=e.get(h).light;l.referencePosition.value.setFromMatrixPosition(u.matrixWorld),l.nearDistance.value=u.shadow.camera.near,l.farDistance.value=u.shadow.camera.far})(r,a)):a.isMeshNormalMaterial?n(r,a):a.isLineBasicMaterial?((function(l,h){l.diffuse.value.copy(h.color),l.opacity.value=h.opacity,h.map&&(l.map.value=h.map,t(h.map,l.mapTransform))})(r,a),a.isLineDashedMaterial&&(function(l,h){l.dashSize.value=h.dashSize,l.totalSize.value=h.dashSize+h.gapSize,l.scale.value=h.scale})(r,a)):a.isPointsMaterial?(function(l,h,u,d){l.diffuse.value.copy(h.color),l.opacity.value=h.opacity,l.size.value=h.size*u,l.scale.value=.5*d,h.map&&(l.map.value=h.map,t(h.map,l.uvTransform)),h.alphaMap&&(l.alphaMap.value=h.alphaMap,t(h.alphaMap,l.alphaMapTransform)),h.alphaTest>0&&(l.alphaTest.value=h.alphaTest)})(r,a,s,o):a.isSpriteMaterial?(function(l,h){l.diffuse.value.copy(h.color),l.opacity.value=h.opacity,l.rotation.value=h.rotation,h.map&&(l.map.value=h.map,t(h.map,l.mapTransform)),h.alphaMap&&(l.alphaMap.value=h.alphaMap,t(h.alphaMap,l.alphaMapTransform)),h.alphaTest>0&&(l.alphaTest.value=h.alphaTest)})(r,a):a.isShadowMaterial?(r.color.value.copy(a.color),r.opacity.value=a.opacity):a.isShaderMaterial&&(a.uniformsNeedUpdate=!1)}}}function Pm(i,e,t,n){let r={},a={},s=[],o=i.getParameter(i.MAX_UNIFORM_BUFFER_BINDINGS);function c(u,d,p,m){let v=u.value,f=d+"_"+p;if(m[f]===void 0)return m[f]=typeof v=="number"||typeof v=="boolean"?v:v.clone(),!0;{let g=m[f];if(typeof v=="number"||typeof v=="boolean"){if(g!==v)return m[f]=v,!0}else if(g.equals(v)===!1)return g.copy(v),!0}return!1}function l(u){let d={boundary:0,storage:0};return typeof u=="number"||typeof u=="boolean"?(d.boundary=4,d.storage=4):u.isVector2?(d.boundary=8,d.storage=8):u.isVector3||u.isColor?(d.boundary=16,d.storage=12):u.isVector4?(d.boundary=16,d.storage=16):u.isMatrix3?(d.boundary=48,d.storage=48):u.isMatrix4?(d.boundary=64,d.storage=64):u.isTexture?console.warn("THREE.WebGLRenderer: Texture samplers can not be part of an uniforms group."):console.warn("THREE.WebGLRenderer: Unsupported uniform value type.",u),d}function h(u){let d=u.target;d.removeEventListener("dispose",h);let p=s.indexOf(d.__bindingPointIndex);s.splice(p,1),i.deleteBuffer(r[d.id]),delete r[d.id],delete a[d.id]}return{bind:function(u,d){let p=d.program;n.uniformBlockBinding(u,p)},update:function(u,d){let p=r[u.id];p===void 0&&((function(f){let g=f.uniforms,y=0,x=16;for(let R=0,C=g.length;R<C;R++){let U=Array.isArray(g[R])?g[R]:[g[R]];for(let k=0,D=U.length;k<D;k++){let J=U[k],K=Array.isArray(J.value)?J.value:[J.value];for(let V=0,ae=K.length;V<ae;V++){let X=l(K[V]),Q=y%x,$=Q%X.boundary,me=Q+$;y+=$,me!==0&&x-me<X.storage&&(y+=x-me),J.__data=new Float32Array(X.storage/Float32Array.BYTES_PER_ELEMENT),J.__offset=y,y+=X.storage}}}let S=y%x;S>0&&(y+=x-S),f.__size=y,f.__cache={}})(u),p=(function(f){let g=(function(){for(let R=0;R<o;R++)if(s.indexOf(R)===-1)return s.push(R),R;return console.error("THREE.WebGLRenderer: Maximum number of simultaneously usable uniforms groups reached."),0})();f.__bindingPointIndex=g;let y=i.createBuffer(),x=f.__size,S=f.usage;return i.bindBuffer(i.UNIFORM_BUFFER,y),i.bufferData(i.UNIFORM_BUFFER,x,S),i.bindBuffer(i.UNIFORM_BUFFER,null),i.bindBufferBase(i.UNIFORM_BUFFER,g,y),y})(u),r[u.id]=p,u.addEventListener("dispose",h));let m=d.program;n.updateUBOMapping(u,m);let v=e.render.frame;a[u.id]!==v&&((function(f){let g=r[f.id],y=f.uniforms,x=f.__cache;i.bindBuffer(i.UNIFORM_BUFFER,g);for(let S=0,R=y.length;S<R;S++){let C=Array.isArray(y[S])?y[S]:[y[S]];for(let U=0,k=C.length;U<k;U++){let D=C[U];if(c(D,S,U,x)===!0){let J=D.__offset,K=Array.isArray(D.value)?D.value:[D.value],V=0;for(let ae=0;ae<K.length;ae++){let X=K[ae],Q=l(X);typeof X=="number"||typeof X=="boolean"?(D.__data[0]=X,i.bufferSubData(i.UNIFORM_BUFFER,J+V,D.__data)):X.isMatrix3?(D.__data[0]=X.elements[0],D.__data[1]=X.elements[1],D.__data[2]=X.elements[2],D.__data[3]=0,D.__data[4]=X.elements[3],D.__data[5]=X.elements[4],D.__data[6]=X.elements[5],D.__data[7]=0,D.__data[8]=X.elements[6],D.__data[9]=X.elements[7],D.__data[10]=X.elements[8],D.__data[11]=0):(X.toArray(D.__data,V),V+=Q.storage/Float32Array.BYTES_PER_ELEMENT)}i.bufferSubData(i.UNIFORM_BUFFER,J,D.__data)}}}i.bindBuffer(i.UNIFORM_BUFFER,null)})(u),a[u.id]=v)},dispose:function(){for(let u in r)i.deleteBuffer(r[u]);s=[],r={},a={}}}}var sl=class{constructor(e={}){let{canvas:t=hd(),context:n=null,depth:r=!0,stencil:a=!1,alpha:s=!1,antialias:o=!1,premultipliedAlpha:c=!0,preserveDrawingBuffer:l=!1,powerPreference:h="default",failIfMajorPerformanceCaveat:u=!1,reversedDepthBuffer:d=!1}=e,p;if(this.isWebGLRenderer=!0,n!==null){if(typeof WebGLRenderingContext!="undefined"&&n instanceof WebGLRenderingContext)throw new Error("THREE.WebGLRenderer: WebGL 1 is not supported since r163.");p=n.getContextAttributes().alpha}else p=s;let m=new Uint32Array(4),v=new Int32Array(4),f=null,g=null,y=[],x=[];this.domElement=t,this.debug={checkShaderErrors:!0,onShaderError:null},this.autoClear=!0,this.autoClearColor=!0,this.autoClearDepth=!0,this.autoClearStencil=!0,this.sortObjects=!0,this.clippingPlanes=[],this.localClippingEnabled=!1,this.toneMapping=Di,this.toneMappingExposure=1,this.transmissionResolutionScale=1;let S=this,R=!1;this._outputColorSpace=Xt;let C=0,U=0,k=null,D=-1,J=null,K=new Tt,V=new Tt,ae=null,X=new Xe(0),Q=0,$=t.width,me=t.height,ie=1,Te=null,ze=null,Ne=new Tt(0,0,$,me),Oe=new Tt(0,0,$,me),le=!1,se=new er,ne=!1,Be=!1,je=new We,T=new E,b=new Tt,z={background:null,fog:null,environment:null,overrideMaterial:null,isScene:!0},N=!1;function M(){return k===null?ie:1}let w,B,P,te,j,Z,de,_e,ue,Re,Fe,Ie,qe,lt,Ye,Ae,Ge,Ue,rt,Ee,at,$e,Et,vt,O=n;function ut(_,A){return t.getContext(_,A)}try{let _={alpha:!0,depth:r,stencil:a,antialias:o,premultipliedAlpha:c,preserveDrawingBuffer:l,powerPreference:h,failIfMajorPerformanceCaveat:u};if("setAttribute"in t&&t.setAttribute("data-engine",`three.js r${"180"}`),t.addEventListener("webglcontextlost",Yt,!1),t.addEventListener("webglcontextrestored",mn,!1),t.addEventListener("webglcontextcreationerror",Zt,!1),O===null){let A="webgl2";if(O=ut(A,_),O===null)throw ut(A)?new Error("Error creating WebGL context with your selected attributes."):new Error("Error creating WebGL context.")}}catch(_){throw console.error("THREE.WebGLRenderer: "+_.message),_}function wt(){w=new pf(O),w.init(),$e=new Rm(O,w),B=new lf(O,w,e,$e),P=new wm(O,w),B.reversedDepthBuffer&&d&&P.buffers.depth.setReversed(!0),te=new gf(O),j=new gm,Z=new Am(O,w,P,j,B,$e,te),de=new hf(S),_e=new df(S),ue=new nf(O),Et=new sf(O,ue),Re=new ff(O,ue,te,Et),Fe=new _f(O,Re,ue,te),rt=new vf(O,B,Z),Ae=new cf(j),Ie=new mm(S,de,_e,w,B,Et,Ae),qe=new Im(S,j),lt=new _m,Ye=new bm(w),Ue=new af(S,de,_e,P,Fe,p,c),Ge=new Tm(S,Fe,B),vt=new Pm(O,te,B,P),Ee=new of(O,w,te),at=new mf(O,w,te),te.programs=Ie.programs,S.capabilities=B,S.extensions=w,S.properties=j,S.renderLists=lt,S.shadowMap=Ge,S.state=P,S.info=te}wt();let dt=new _h(S,O);function Yt(_){_.preventDefault(),console.log("THREE.WebGLRenderer: Context Lost."),R=!0}function mn(){console.log("THREE.WebGLRenderer: Context Restored."),R=!1;let _=te.autoReset,A=Ge.enabled,q=Ge.autoUpdate,re=Ge.needsUpdate,Y=Ge.type;wt(),te.autoReset=_,Ge.enabled=A,Ge.autoUpdate=q,Ge.needsUpdate=re,Ge.type=Y}function Zt(_){console.error("THREE.WebGLRenderer: A WebGL context could not be created. Reason: ",_.statusMessage)}function Mn(_){let A=_.target;A.removeEventListener("dispose",Mn),(function(q){(function(re){let Y=j.get(re).programs;Y!==void 0&&(Y.forEach(function(G){Ie.releaseProgram(G)}),re.isShaderMaterial&&Ie.releaseShaderCache(re))})(q),j.remove(q)})(A)}function Ni(_,A,q){_.transparent===!0&&_.side===Pt&&_.forceSinglePass===!1?(_.side=zt,_.needsUpdate=!0,On(_,A,q),_.side=Wn,_.needsUpdate=!0,On(_,A,q),_.side=Pt):On(_,A,q)}this.xr=dt,this.getContext=function(){return O},this.getContextAttributes=function(){return O.getContextAttributes()},this.forceContextLoss=function(){let _=w.get("WEBGL_lose_context");_&&_.loseContext()},this.forceContextRestore=function(){let _=w.get("WEBGL_lose_context");_&&_.restoreContext()},this.getPixelRatio=function(){return ie},this.setPixelRatio=function(_){_!==void 0&&(ie=_,this.setSize($,me,!1))},this.getSize=function(_){return _.set($,me)},this.setSize=function(_,A,q=!0){dt.isPresenting?console.warn("THREE.WebGLRenderer: Can't change size while VR device is presenting."):($=_,me=A,t.width=Math.floor(_*ie),t.height=Math.floor(A*ie),q===!0&&(t.style.width=_+"px",t.style.height=A+"px"),this.setViewport(0,0,_,A))},this.getDrawingBufferSize=function(_){return _.set($*ie,me*ie).floor()},this.setDrawingBufferSize=function(_,A,q){$=_,me=A,ie=q,t.width=Math.floor(_*q),t.height=Math.floor(A*q),this.setViewport(0,0,_,A)},this.getCurrentViewport=function(_){return _.copy(K)},this.getViewport=function(_){return _.copy(Ne)},this.setViewport=function(_,A,q,re){_.isVector4?Ne.set(_.x,_.y,_.z,_.w):Ne.set(_,A,q,re),P.viewport(K.copy(Ne).multiplyScalar(ie).round())},this.getScissor=function(_){return _.copy(Oe)},this.setScissor=function(_,A,q,re){_.isVector4?Oe.set(_.x,_.y,_.z,_.w):Oe.set(_,A,q,re),P.scissor(V.copy(Oe).multiplyScalar(ie).round())},this.getScissorTest=function(){return le},this.setScissorTest=function(_){P.setScissorTest(le=_)},this.setOpaqueSort=function(_){Te=_},this.setTransparentSort=function(_){ze=_},this.getClearColor=function(_){return _.copy(Ue.getClearColor())},this.setClearColor=function(){Ue.setClearColor(...arguments)},this.getClearAlpha=function(){return Ue.getClearAlpha()},this.setClearAlpha=function(){Ue.setClearAlpha(...arguments)},this.clear=function(_=!0,A=!0,q=!0){let re=0;if(_){let Y=!1;if(k!==null){let G=k.texture.format;Y=G===Sc||G===Mc||G===$o}if(Y){let G=k.texture.type,ee=G===hi||G===Rr||G===ua||G===pa||G===Zo||G===Jo,ve=Ue.getClearColor(),Se=Ue.getClearAlpha(),be=ve.r,Me=ve.g,ye=ve.b;ee?(m[0]=be,m[1]=Me,m[2]=ye,m[3]=Se,O.clearBufferuiv(O.COLOR,0,m)):(v[0]=be,v[1]=Me,v[2]=ye,v[3]=Se,O.clearBufferiv(O.COLOR,0,v))}else re|=O.COLOR_BUFFER_BIT}A&&(re|=O.DEPTH_BUFFER_BIT),q&&(re|=O.STENCIL_BUFFER_BIT,this.state.buffers.stencil.setMask(4294967295)),O.clear(re)},this.clearColor=function(){this.clear(!0,!1,!1)},this.clearDepth=function(){this.clear(!1,!0,!1)},this.clearStencil=function(){this.clear(!1,!1,!0)},this.dispose=function(){t.removeEventListener("webglcontextlost",Yt,!1),t.removeEventListener("webglcontextrestored",mn,!1),t.removeEventListener("webglcontextcreationerror",Zt,!1),Ue.dispose(),lt.dispose(),Ye.dispose(),j.dispose(),de.dispose(),_e.dispose(),Fe.dispose(),Et.dispose(),vt.dispose(),Ie.dispose(),dt.dispose(),dt.removeEventListener("sessionstart",tn),dt.removeEventListener("sessionend",Kn),Ot.stop()},this.renderBufferDirect=function(_,A,q,re,Y,G){A===null&&(A=z);let ee=Y.isMesh&&Y.matrixWorld.determinant()<0,ve=(function(Le,_t,Lt,Qe,He){_t.isScene!==!0&&(_t=z),Z.resetTextureUnits();let Bt=_t.fog,vi=Qe.isMeshStandardMaterial?_t.environment:null,_i=k===null?S.outputColorSpace:k.isXRRenderTarget===!0?k.texture.colorSpace:xr,$n=(Qe.isMeshStandardMaterial?_e:de).get(Qe.envMap||vi),gn=Qe.vertexColors===!0&&!!Lt.attributes.color&&Lt.attributes.color.itemSize===4,Bi=!!Lt.attributes.tangent&&(!!Qe.normalMap||Qe.anisotropy>0),vn=!!Lt.morphAttributes.position,cr=!!Lt.morphAttributes.normal,ki=!!Lt.morphAttributes.color,hr=Di;Qe.toneMapped&&(k!==null&&k.isXRRenderTarget!==!0||(hr=S.toneMapping));let ur=Lt.morphAttributes.position||Lt.morphAttributes.normal||Lt.morphAttributes.color,_l=ur!==void 0?ur.length:0,st=j.get(Qe),gs=g.state.lights;if(ne===!0&&(Be===!0||Le!==J)){let hn=Le===J&&Qe.id===D;Ae.setState(Qe,Le,hn)}let cn=!1;Qe.version===st.__version?st.needsLights&&st.lightsStateVersion!==gs.state.version||st.outputColorSpace!==_i||He.isBatchedMesh&&st.batching===!1?cn=!0:He.isBatchedMesh||st.batching!==!0?He.isBatchedMesh&&st.batchingColor===!0&&He.colorTexture===null||He.isBatchedMesh&&st.batchingColor===!1&&He.colorTexture!==null||He.isInstancedMesh&&st.instancing===!1?cn=!0:He.isInstancedMesh||st.instancing!==!0?He.isSkinnedMesh&&st.skinning===!1?cn=!0:He.isSkinnedMesh||st.skinning!==!0?He.isInstancedMesh&&st.instancingColor===!0&&He.instanceColor===null||He.isInstancedMesh&&st.instancingColor===!1&&He.instanceColor!==null||He.isInstancedMesh&&st.instancingMorph===!0&&He.morphTexture===null||He.isInstancedMesh&&st.instancingMorph===!1&&He.morphTexture!==null||st.envMap!==$n||Qe.fog===!0&&st.fog!==Bt?cn=!0:st.numClippingPlanes===void 0||st.numClippingPlanes===Ae.numPlanes&&st.numIntersection===Ae.numIntersection?(st.vertexAlphas!==gn||st.vertexTangents!==Bi||st.morphTargets!==vn||st.morphNormals!==cr||st.morphColors!==ki||st.toneMapping!==hr||st.morphTargetsCount!==_l)&&(cn=!0):cn=!0:cn=!0:cn=!0:cn=!0:(cn=!0,st.__version=Qe.version);let Sn=st.currentProgram;cn===!0&&(Sn=On(Qe,_t,He));let dr=!1,yi=!1,zi=!1,pt=Sn.getUniforms(),_n=st.uniforms;if(P.useProgram(Sn.program)&&(dr=!0,yi=!0,zi=!0),Qe.id!==D&&(D=Qe.id,yi=!0),dr||J!==Le){P.buffers.depth.getReversed()&&Le.reversedDepth!==!0&&(Le._reversedDepth=!0,Le.updateProjectionMatrix()),pt.setValue(O,"projectionMatrix",Le.projectionMatrix),pt.setValue(O,"viewMatrix",Le.matrixWorldInverse);let hn=pt.map.cameraPosition;hn!==void 0&&hn.setValue(O,T.setFromMatrixPosition(Le.matrixWorld)),B.logarithmicDepthBuffer&&pt.setValue(O,"logDepthBufFC",2/(Math.log(Le.far+1)/Math.LN2)),(Qe.isMeshPhongMaterial||Qe.isMeshToonMaterial||Qe.isMeshLambertMaterial||Qe.isMeshBasicMaterial||Qe.isMeshStandardMaterial||Qe.isShaderMaterial)&&pt.setValue(O,"isOrthographic",Le.isOrthographicCamera===!0),J!==Le&&(J=Le,yi=!0,zi=!0)}if(He.isSkinnedMesh){pt.setOptional(O,He,"bindMatrix"),pt.setOptional(O,He,"bindMatrixInverse");let hn=He.skeleton;hn&&(hn.boneTexture===null&&hn.computeBoneTexture(),pt.setValue(O,"boneTexture",hn.boneTexture,Z))}He.isBatchedMesh&&(pt.setOptional(O,He,"batchingTexture"),pt.setValue(O,"batchingTexture",He._matricesTexture,Z),pt.setOptional(O,He,"batchingIdTexture"),pt.setValue(O,"batchingIdTexture",He._indirectTexture,Z),pt.setOptional(O,He,"batchingColorTexture"),He._colorsTexture!==null&&pt.setValue(O,"batchingColorTexture",He._colorsTexture,Z));let Qn=Lt.morphAttributes;Qn.position===void 0&&Qn.normal===void 0&&Qn.color===void 0||rt.update(He,Lt,Sn),(yi||st.receiveShadow!==He.receiveShadow)&&(st.receiveShadow=He.receiveShadow,pt.setValue(O,"receiveShadow",He.receiveShadow)),Qe.isMeshGouraudMaterial&&Qe.envMap!==null&&(_n.envMap.value=$n,_n.flipEnvMap.value=$n.isCubeTexture&&$n.isRenderTargetTexture===!1?-1:1),Qe.isMeshStandardMaterial&&Qe.envMap===null&&_t.environment!==null&&(_n.envMapIntensity.value=_t.environmentIntensity),yi&&(pt.setValue(O,"toneMappingExposure",S.toneMappingExposure),st.needsLights&&(Tn=zi,(bn=_n).ambientLightColor.needsUpdate=Tn,bn.lightProbe.needsUpdate=Tn,bn.directionalLights.needsUpdate=Tn,bn.directionalLightShadows.needsUpdate=Tn,bn.pointLights.needsUpdate=Tn,bn.pointLightShadows.needsUpdate=Tn,bn.spotLights.needsUpdate=Tn,bn.spotLightShadows.needsUpdate=Tn,bn.rectAreaLights.needsUpdate=Tn,bn.hemisphereLights.needsUpdate=Tn),Bt&&Qe.fog===!0&&qe.refreshFogUniforms(_n,Bt),qe.refreshMaterialUniforms(_n,Qe,ie,me,g.state.transmissionRenderTarget[Le.id]),ma.upload(O,gi(st),_n,Z));var bn,Tn;if(Qe.isShaderMaterial&&Qe.uniformsNeedUpdate===!0&&(ma.upload(O,gi(st),_n,Z),Qe.uniformsNeedUpdate=!1),Qe.isSpriteMaterial&&pt.setValue(O,"center",He.center),pt.setValue(O,"modelViewMatrix",He.modelViewMatrix),pt.setValue(O,"normalMatrix",He.normalMatrix),pt.setValue(O,"modelMatrix",He.matrixWorld),Qe.isShaderMaterial||Qe.isRawShaderMaterial){let hn=Qe.uniformsGroups;for(let pr=0,Ma=hn.length;pr<Ma;pr++){let Sa=hn[pr];vt.update(Sa,Sn),vt.bind(Sa,Sn)}}return Sn})(_,A,q,re,Y);P.setMaterial(re,ee);let Se=q.index,be=1;if(re.wireframe===!0){if(Se=Re.getWireframeAttribute(q),Se===void 0)return;be=2}let Me=q.drawRange,ye=q.attributes.position,ge=Me.start*be,Je=(Me.start+Me.count)*be;G!==null&&(ge=Math.max(ge,G.start*be),Je=Math.min(Je,(G.start+G.count)*be)),Se!==null?(ge=Math.max(ge,0),Je=Math.min(Je,Se.count)):ye!=null&&(ge=Math.max(ge,0),Je=Math.min(Je,ye.count));let ct=Je-ge;if(ct<0||ct===1/0)return;let Ze;Et.setup(Y,re,ve,q,Se);let Pe=Ee;if(Se!==null&&(Ze=ue.get(Se),Pe=at,Pe.setIndex(Ze)),Y.isMesh)re.wireframe===!0?(P.setLineWidth(re.wireframeLinewidth*M()),Pe.setMode(O.LINES)):Pe.setMode(O.TRIANGLES);else if(Y.isLine){let Le=re.linewidth;Le===void 0&&(Le=1),P.setLineWidth(Le*M()),Y.isLineSegments?Pe.setMode(O.LINES):Y.isLineLoop?Pe.setMode(O.LINE_LOOP):Pe.setMode(O.LINE_STRIP)}else Y.isPoints?Pe.setMode(O.POINTS):Y.isSprite&&Pe.setMode(O.TRIANGLES);if(Y.isBatchedMesh)if(Y._multiDrawInstances!==null)na("THREE.WebGLRenderer: renderMultiDrawInstances has been deprecated and will be removed in r184. Append to renderMultiDraw arguments and use indirection."),Pe.renderMultiDrawInstances(Y._multiDrawStarts,Y._multiDrawCounts,Y._multiDrawCount,Y._multiDrawInstances);else if(w.get("WEBGL_multi_draw"))Pe.renderMultiDraw(Y._multiDrawStarts,Y._multiDrawCounts,Y._multiDrawCount);else{let Le=Y._multiDrawStarts,_t=Y._multiDrawCounts,Lt=Y._multiDrawCount,Qe=Se?ue.get(Se).bytesPerElement:1,He=j.get(re).currentProgram.getUniforms();for(let Bt=0;Bt<Lt;Bt++)He.setValue(O,"_gl_DrawID",Bt),Pe.render(Le[Bt]/Qe,_t[Bt])}else if(Y.isInstancedMesh)Pe.renderInstances(ge,ct,Y.count);else if(q.isInstancedBufferGeometry){let Le=q._maxInstanceCount!==void 0?q._maxInstanceCount:1/0,_t=Math.min(q.instanceCount,Le);Pe.renderInstances(ge,ct,_t)}else Pe.render(ge,ct)},this.compile=function(_,A,q=null){q===null&&(q=_),g=Ye.get(q),g.init(A),x.push(g),q.traverseVisible(function(Y){Y.isLight&&Y.layers.test(A.layers)&&(g.pushLight(Y),Y.castShadow&&g.pushShadow(Y))}),_!==q&&_.traverseVisible(function(Y){Y.isLight&&Y.layers.test(A.layers)&&(g.pushLight(Y),Y.castShadow&&g.pushShadow(Y))}),g.setupLights();let re=new Set;return _.traverse(function(Y){if(!(Y.isMesh||Y.isPoints||Y.isLine||Y.isSprite))return;let G=Y.material;if(G)if(Array.isArray(G))for(let ee=0;ee<G.length;ee++){let ve=G[ee];Ni(ve,q,Y),re.add(ve)}else Ni(G,q,Y),re.add(G)}),g=x.pop(),re},this.compileAsync=function(_,A,q=null){let re=this.compile(_,A,q);return new Promise(Y=>{function G(){re.forEach(function(ee){j.get(ee).currentProgram.isReady()&&re.delete(ee)}),re.size!==0?setTimeout(G,10):Y(_)}w.get("KHR_parallel_shader_compile")!==null?G():setTimeout(G,10)})};let Jt=null;function tn(){Ot.stop()}function Kn(){Ot.start()}let Ot=new Hd;function Fi(_,A,q,re){if(_.visible===!1)return;if(_.layers.test(A.layers)){if(_.isGroup)q=_.renderOrder;else if(_.isLOD)_.autoUpdate===!0&&_.update(A);else if(_.isLight)g.pushLight(_),_.castShadow&&g.pushShadow(_);else if(_.isSprite){if(!_.frustumCulled||se.intersectsSprite(_)){re&&b.setFromMatrixPosition(_.matrixWorld).applyMatrix4(je);let G=Fe.update(_),ee=_.material;ee.visible&&f.push(_,G,ee,q,b.z,null)}}else if((_.isMesh||_.isLine||_.isPoints)&&(!_.frustumCulled||se.intersectsObject(_))){let G=Fe.update(_),ee=_.material;if(re&&(_.boundingSphere!==void 0?(_.boundingSphere===null&&_.computeBoundingSphere(),b.copy(_.boundingSphere.center)):(G.boundingSphere===null&&G.computeBoundingSphere(),b.copy(G.boundingSphere.center)),b.applyMatrix4(_.matrixWorld).applyMatrix4(je)),Array.isArray(ee)){let ve=G.groups;for(let Se=0,be=ve.length;Se<be;Se++){let Me=ve[Se],ye=ee[Me.materialIndex];ye&&ye.visible&&f.push(_,G,ye,q,b.z,Me)}}else ee.visible&&f.push(_,G,ee,q,b.z,null)}}let Y=_.children;for(let G=0,ee=Y.length;G<ee;G++)Fi(Y[G],A,q,re)}function sr(_,A,q,re){let Y=_.opaque,G=_.transmissive,ee=_.transparent;g.setupLightsView(q),ne===!0&&Ae.setGlobalState(S.clippingPlanes,q),re&&P.viewport(K.copy(re)),Y.length>0&&mi(Y,A,q),G.length>0&&mi(G,A,q),ee.length>0&&mi(ee,A,q),P.buffers.depth.setTest(!0),P.buffers.depth.setMask(!0),P.buffers.color.setMask(!0),P.setPolygonOffset(!1)}function or(_,A,q,re){if((q.isScene===!0?q.overrideMaterial:null)!==null)return;g.state.transmissionRenderTarget[re.id]===void 0&&(g.state.transmissionRenderTarget[re.id]=new xn(1,1,{generateMipmaps:!0,type:w.has("EXT_color_buffer_half_float")||w.has("EXT_color_buffer_float")?da:hi,minFilter:Ar,samples:4,stencilBuffer:a,resolveDepthBuffer:!1,resolveStencilBuffer:!1,colorSpace:ht.workingColorSpace}));let Y=g.state.transmissionRenderTarget[re.id],G=re.viewport||K;Y.setSize(G.z*S.transmissionResolutionScale,G.w*S.transmissionResolutionScale);let ee=S.getRenderTarget(),ve=S.getActiveCubeFace(),Se=S.getActiveMipmapLevel();S.setRenderTarget(Y),S.getClearColor(X),Q=S.getClearAlpha(),Q<1&&S.setClearColor(16777215,.5),S.clear(),N&&Ue.render(q);let be=S.toneMapping;S.toneMapping=Di;let Me=re.viewport;if(re.viewport!==void 0&&(re.viewport=void 0),g.setupLightsView(re),ne===!0&&Ae.setGlobalState(S.clippingPlanes,re),mi(_,q,re),Z.updateMultisampleRenderTarget(Y),Z.updateRenderTargetMipmap(Y),w.has("WEBGL_multisampled_render_to_texture")===!1){let ye=!1;for(let ge=0,Je=A.length;ge<Je;ge++){let ct=A[ge],Ze=ct.object,Pe=ct.geometry,Le=ct.material,_t=ct.group;if(Le.side===Pt&&Ze.layers.test(re.layers)){let Lt=Le.side;Le.side=zt,Le.needsUpdate=!0,Oi(Ze,q,re,Pe,Le,_t),Le.side=Lt,Le.needsUpdate=!0,ye=!0}}ye===!0&&(Z.updateMultisampleRenderTarget(Y),Z.updateRenderTargetMipmap(Y))}S.setRenderTarget(ee,ve,Se),S.setClearColor(X,Q),Me!==void 0&&(re.viewport=Me),S.toneMapping=be}function mi(_,A,q){let re=A.isScene===!0?A.overrideMaterial:null;for(let Y=0,G=_.length;Y<G;Y++){let ee=_[Y],ve=ee.object,Se=ee.geometry,be=ee.group,Me=ee.material;Me.allowOverride===!0&&re!==null&&(Me=re),ve.layers.test(q.layers)&&Oi(ve,A,q,Se,Me,be)}}function Oi(_,A,q,re,Y,G){_.onBeforeRender(S,A,q,re,Y,G),_.modelViewMatrix.multiplyMatrices(q.matrixWorldInverse,_.matrixWorld),_.normalMatrix.getNormalMatrix(_.modelViewMatrix),Y.onBeforeRender(S,A,q,re,_,G),Y.transparent===!0&&Y.side===Pt&&Y.forceSinglePass===!1?(Y.side=zt,Y.needsUpdate=!0,S.renderBufferDirect(q,A,re,Y,_,G),Y.side=Wn,Y.needsUpdate=!0,S.renderBufferDirect(q,A,re,Y,_,G),Y.side=Pt):S.renderBufferDirect(q,A,re,Y,_,G),_.onAfterRender(S,A,q,re,Y,G)}function On(_,A,q){A.isScene!==!0&&(A=z);let re=j.get(_),Y=g.state.lights,G=g.state.shadowsArray,ee=Y.state.version,ve=Ie.getParameters(_,Y.state,G,A,q),Se=Ie.getProgramCacheKey(ve),be=re.programs;re.environment=_.isMeshStandardMaterial?A.environment:null,re.fog=A.fog,re.envMap=(_.isMeshStandardMaterial?_e:de).get(_.envMap||re.environment),re.envMapRotation=re.environment!==null&&_.envMap===null?A.environmentRotation:_.envMapRotation,be===void 0&&(_.addEventListener("dispose",Mn),be=new Map,re.programs=be);let Me=be.get(Se);if(Me!==void 0){if(re.currentProgram===Me&&re.lightsStateVersion===ee)return lr(_,ve),Me}else ve.uniforms=Ie.getUniforms(_),_.onBeforeCompile(ve,S),Me=Ie.acquireProgram(ve,Se),be.set(Se,Me),re.uniforms=ve.uniforms;let ye=re.uniforms;return(_.isShaderMaterial||_.isRawShaderMaterial)&&_.clipping!==!0||(ye.clippingPlanes=Ae.uniform),lr(_,ve),re.needsLights=(function(ge){return ge.isMeshLambertMaterial||ge.isMeshToonMaterial||ge.isMeshPhongMaterial||ge.isMeshStandardMaterial||ge.isShadowMaterial||ge.isShaderMaterial&&ge.lights===!0})(_),re.lightsStateVersion=ee,re.needsLights&&(ye.ambientLightColor.value=Y.state.ambient,ye.lightProbe.value=Y.state.probe,ye.directionalLights.value=Y.state.directional,ye.directionalLightShadows.value=Y.state.directionalShadow,ye.spotLights.value=Y.state.spot,ye.spotLightShadows.value=Y.state.spotShadow,ye.rectAreaLights.value=Y.state.rectArea,ye.ltc_1.value=Y.state.rectAreaLTC1,ye.ltc_2.value=Y.state.rectAreaLTC2,ye.pointLights.value=Y.state.point,ye.pointLightShadows.value=Y.state.pointShadow,ye.hemisphereLights.value=Y.state.hemi,ye.directionalShadowMap.value=Y.state.directionalShadowMap,ye.directionalShadowMatrix.value=Y.state.directionalShadowMatrix,ye.spotShadowMap.value=Y.state.spotShadowMap,ye.spotLightMatrix.value=Y.state.spotLightMatrix,ye.spotLightMap.value=Y.state.spotLightMap,ye.pointShadowMap.value=Y.state.pointShadowMap,ye.pointShadowMatrix.value=Y.state.pointShadowMatrix),re.currentProgram=Me,re.uniformsList=null,Me}function gi(_){if(_.uniformsList===null){let A=_.currentProgram.getUniforms();_.uniformsList=ma.seqWithValue(A.seq,_.uniforms)}return _.uniformsList}function lr(_,A){let q=j.get(_);q.outputColorSpace=A.outputColorSpace,q.batching=A.batching,q.batchingColor=A.batchingColor,q.instancing=A.instancing,q.instancingColor=A.instancingColor,q.instancingMorph=A.instancingMorph,q.skinning=A.skinning,q.morphTargets=A.morphTargets,q.morphNormals=A.morphNormals,q.morphColors=A.morphColors,q.morphTargetsCount=A.morphTargetsCount,q.numClippingPlanes=A.numClippingPlanes,q.numIntersection=A.numClipIntersection,q.vertexAlphas=A.vertexAlphas,q.vertexTangents=A.vertexTangents,q.toneMapping=A.toneMapping}Ot.setAnimationLoop(function(_){Jt&&Jt(_)}),typeof self!="undefined"&&Ot.setContext(self),this.setAnimationLoop=function(_){Jt=_,dt.setAnimationLoop(_),_===null?Ot.stop():Ot.start()},dt.addEventListener("sessionstart",tn),dt.addEventListener("sessionend",Kn),this.render=function(_,A){if(A!==void 0&&A.isCamera!==!0)return void console.error("THREE.WebGLRenderer.render: camera is not an instance of THREE.Camera.");if(R===!0)return;if(_.matrixWorldAutoUpdate===!0&&_.updateMatrixWorld(),A.parent===null&&A.matrixWorldAutoUpdate===!0&&A.updateMatrixWorld(),dt.enabled===!0&&dt.isPresenting===!0&&(dt.cameraAutoUpdate===!0&&dt.updateCamera(A),A=dt.getCamera()),_.isScene===!0&&_.onBeforeRender(S,_,A,k),g=Ye.get(_,x.length),g.init(A),x.push(g),je.multiplyMatrices(A.projectionMatrix,A.matrixWorldInverse),se.setFromProjectionMatrix(je,Ai,A.reversedDepth),Be=this.localClippingEnabled,ne=Ae.init(this.clippingPlanes,Be),f=lt.get(_,y.length),f.init(),y.push(f),dt.enabled===!0&&dt.isPresenting===!0){let G=S.xr.getDepthSensingMesh();G!==null&&Fi(G,A,-1/0,S.sortObjects)}Fi(_,A,0,S.sortObjects),f.finish(),S.sortObjects===!0&&f.sort(Te,ze),N=dt.enabled===!1||dt.isPresenting===!1||dt.hasDepthSensing()===!1,N&&Ue.addToRenderList(f,_),this.info.render.frame++,ne===!0&&Ae.beginShadows();let q=g.state.shadowsArray;Ge.render(q,_,A),ne===!0&&Ae.endShadows(),this.info.autoReset===!0&&this.info.reset();let re=f.opaque,Y=f.transmissive;if(g.setupLights(),A.isArrayCamera){let G=A.cameras;if(Y.length>0)for(let ee=0,ve=G.length;ee<ve;ee++)or(re,Y,_,G[ee]);N&&Ue.render(_);for(let ee=0,ve=G.length;ee<ve;ee++){let Se=G[ee];sr(f,_,Se,Se.viewport)}}else Y.length>0&&or(re,Y,_,A),N&&Ue.render(_),sr(f,_,A);k!==null&&U===0&&(Z.updateMultisampleRenderTarget(k),Z.updateRenderTargetMipmap(k)),_.isScene===!0&&_.onAfterRender(S,_,A),Et.resetDefaultState(),D=-1,J=null,x.pop(),x.length>0?(g=x[x.length-1],ne===!0&&Ae.setGlobalState(S.clippingPlanes,g.state.camera)):g=null,y.pop(),f=y.length>0?y[y.length-1]:null},this.getActiveCubeFace=function(){return C},this.getActiveMipmapLevel=function(){return U},this.getRenderTarget=function(){return k},this.setRenderTargetTextures=function(_,A,q){let re=j.get(_);re.__autoAllocateDepthBuffer=_.resolveDepthBuffer===!1,re.__autoAllocateDepthBuffer===!1&&(re.__useRenderToTexture=!1),j.get(_.texture).__webglTexture=A,j.get(_.depthTexture).__webglTexture=re.__autoAllocateDepthBuffer?void 0:q,re.__hasExternalTextures=!0},this.setRenderTargetFramebuffer=function(_,A){let q=j.get(_);q.__webglFramebuffer=A,q.__useDefaultFramebuffer=A===void 0};let I=O.createFramebuffer();this.setRenderTarget=function(_,A=0,q=0){k=_,C=A,U=q;let re=!0,Y=null,G=!1,ee=!1;if(_){let ve=j.get(_);if(ve.__useDefaultFramebuffer!==void 0)P.bindFramebuffer(O.FRAMEBUFFER,null),re=!1;else if(ve.__webglFramebuffer===void 0)Z.setupRenderTarget(_);else if(ve.__hasExternalTextures)Z.rebindTextures(_,j.get(_.texture).__webglTexture,j.get(_.depthTexture).__webglTexture);else if(_.depthBuffer){let Me=_.depthTexture;if(ve.__boundDepthTexture!==Me){if(Me!==null&&j.has(Me)&&(_.width!==Me.image.width||_.height!==Me.image.height))throw new Error("WebGLRenderTarget: Attached DepthTexture is initialized to the incorrect size.");Z.setupDepthRenderbuffer(_)}}let Se=_.texture;(Se.isData3DTexture||Se.isDataArrayTexture||Se.isCompressedArrayTexture)&&(ee=!0);let be=j.get(_).__webglFramebuffer;_.isWebGLCubeRenderTarget?(Y=Array.isArray(be[A])?be[A][q]:be[A],G=!0):Y=_.samples>0&&Z.useMultisampledRTT(_)===!1?j.get(_).__webglMultisampledFramebuffer:Array.isArray(be)?be[q]:be,K.copy(_.viewport),V.copy(_.scissor),ae=_.scissorTest}else K.copy(Ne).multiplyScalar(ie).floor(),V.copy(Oe).multiplyScalar(ie).floor(),ae=le;if(q!==0&&(Y=I),P.bindFramebuffer(O.FRAMEBUFFER,Y)&&re&&P.drawBuffers(_,Y),P.viewport(K),P.scissor(V),P.setScissorTest(ae),G){let ve=j.get(_.texture);O.framebufferTexture2D(O.FRAMEBUFFER,O.COLOR_ATTACHMENT0,O.TEXTURE_CUBE_MAP_POSITIVE_X+A,ve.__webglTexture,q)}else if(ee){let ve=A;for(let Se=0;Se<_.textures.length;Se++){let be=j.get(_.textures[Se]);O.framebufferTextureLayer(O.FRAMEBUFFER,O.COLOR_ATTACHMENT0+Se,be.__webglTexture,q,ve)}}else if(_!==null&&q!==0){let ve=j.get(_.texture);O.framebufferTexture2D(O.FRAMEBUFFER,O.COLOR_ATTACHMENT0,O.TEXTURE_2D,ve.__webglTexture,q)}D=-1},this.readRenderTargetPixels=function(_,A,q,re,Y,G,ee,ve=0){if(!_||!_.isWebGLRenderTarget)return void console.error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");let Se=j.get(_).__webglFramebuffer;if(_.isWebGLCubeRenderTarget&&ee!==void 0&&(Se=Se[ee]),Se){P.bindFramebuffer(O.FRAMEBUFFER,Se);try{let be=_.textures[ve],Me=be.format,ye=be.type;if(!B.textureFormatReadable(Me))return void console.error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not in RGBA or implementation defined format.");if(!B.textureTypeReadable(ye))return void console.error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not in UnsignedByteType or implementation defined type.");A>=0&&A<=_.width-re&&q>=0&&q<=_.height-Y&&(_.textures.length>1&&O.readBuffer(O.COLOR_ATTACHMENT0+ve),O.readPixels(A,q,re,Y,$e.convert(Me),$e.convert(ye),G))}finally{let be=k!==null?j.get(k).__webglFramebuffer:null;P.bindFramebuffer(O.FRAMEBUFFER,be)}}},this.readRenderTargetPixelsAsync=async function(_,A,q,re,Y,G,ee,ve=0){if(!_||!_.isWebGLRenderTarget)throw new Error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");let Se=j.get(_).__webglFramebuffer;if(_.isWebGLCubeRenderTarget&&ee!==void 0&&(Se=Se[ee]),Se){if(A>=0&&A<=_.width-re&&q>=0&&q<=_.height-Y){P.bindFramebuffer(O.FRAMEBUFFER,Se);let be=_.textures[ve],Me=be.format,ye=be.type;if(!B.textureFormatReadable(Me))throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in RGBA or implementation defined format.");if(!B.textureTypeReadable(ye))throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in UnsignedByteType or implementation defined type.");let ge=O.createBuffer();O.bindBuffer(O.PIXEL_PACK_BUFFER,ge),O.bufferData(O.PIXEL_PACK_BUFFER,G.byteLength,O.STREAM_READ),_.textures.length>1&&O.readBuffer(O.COLOR_ATTACHMENT0+ve),O.readPixels(A,q,re,Y,$e.convert(Me),$e.convert(ye),0);let Je=k!==null?j.get(k).__webglFramebuffer:null;P.bindFramebuffer(O.FRAMEBUFFER,Je);let ct=O.fenceSync(O.SYNC_GPU_COMMANDS_COMPLETE,0);return O.flush(),await ud(O,ct,4),O.bindBuffer(O.PIXEL_PACK_BUFFER,ge),O.getBufferSubData(O.PIXEL_PACK_BUFFER,0,G),O.deleteBuffer(ge),O.deleteSync(ct),G}throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: requested read bounds are out of range.")}},this.copyFramebufferToTexture=function(_,A=null,q=0){let re=Math.pow(2,-q),Y=Math.floor(_.image.width*re),G=Math.floor(_.image.height*re),ee=A!==null?A.x:0,ve=A!==null?A.y:0;Z.setTexture2D(_,0),O.copyTexSubImage2D(O.TEXTURE_2D,q,0,0,ee,ve,Y,G),P.unbindTexture()};let H=O.createFramebuffer(),oe=O.createFramebuffer();this.copyTextureToTexture=function(_,A,q=null,re=null,Y=0,G=null){let ee,ve,Se,be,Me,ye,ge,Je,ct;G===null&&(Y!==0?(na("WebGLRenderer: copyTextureToTexture function signature has changed to support src and dst mipmap levels."),G=Y,Y=0):G=0);let Ze=_.isCompressedTexture?_.mipmaps[G]:_.image;if(q!==null)ee=q.max.x-q.min.x,ve=q.max.y-q.min.y,Se=q.isBox3?q.max.z-q.min.z:1,be=q.min.x,Me=q.min.y,ye=q.isBox3?q.min.z:0;else{let gn=Math.pow(2,-Y);ee=Math.floor(Ze.width*gn),ve=Math.floor(Ze.height*gn),Se=_.isDataArrayTexture?Ze.depth:_.isData3DTexture?Math.floor(Ze.depth*gn):1,be=0,Me=0,ye=0}re!==null?(ge=re.x,Je=re.y,ct=re.z):(ge=0,Je=0,ct=0);let Pe=$e.convert(A.format),Le=$e.convert(A.type),_t;A.isData3DTexture?(Z.setTexture3D(A,0),_t=O.TEXTURE_3D):A.isDataArrayTexture||A.isCompressedArrayTexture?(Z.setTexture2DArray(A,0),_t=O.TEXTURE_2D_ARRAY):(Z.setTexture2D(A,0),_t=O.TEXTURE_2D),O.pixelStorei(O.UNPACK_FLIP_Y_WEBGL,A.flipY),O.pixelStorei(O.UNPACK_PREMULTIPLY_ALPHA_WEBGL,A.premultiplyAlpha),O.pixelStorei(O.UNPACK_ALIGNMENT,A.unpackAlignment);let Lt=O.getParameter(O.UNPACK_ROW_LENGTH),Qe=O.getParameter(O.UNPACK_IMAGE_HEIGHT),He=O.getParameter(O.UNPACK_SKIP_PIXELS),Bt=O.getParameter(O.UNPACK_SKIP_ROWS),vi=O.getParameter(O.UNPACK_SKIP_IMAGES);O.pixelStorei(O.UNPACK_ROW_LENGTH,Ze.width),O.pixelStorei(O.UNPACK_IMAGE_HEIGHT,Ze.height),O.pixelStorei(O.UNPACK_SKIP_PIXELS,be),O.pixelStorei(O.UNPACK_SKIP_ROWS,Me),O.pixelStorei(O.UNPACK_SKIP_IMAGES,ye);let _i=_.isDataArrayTexture||_.isData3DTexture,$n=A.isDataArrayTexture||A.isData3DTexture;if(_.isDepthTexture){let gn=j.get(_),Bi=j.get(A),vn=j.get(gn.__renderTarget),cr=j.get(Bi.__renderTarget);P.bindFramebuffer(O.READ_FRAMEBUFFER,vn.__webglFramebuffer),P.bindFramebuffer(O.DRAW_FRAMEBUFFER,cr.__webglFramebuffer);for(let ki=0;ki<Se;ki++)_i&&(O.framebufferTextureLayer(O.READ_FRAMEBUFFER,O.COLOR_ATTACHMENT0,j.get(_).__webglTexture,Y,ye+ki),O.framebufferTextureLayer(O.DRAW_FRAMEBUFFER,O.COLOR_ATTACHMENT0,j.get(A).__webglTexture,G,ct+ki)),O.blitFramebuffer(be,Me,ee,ve,ge,Je,ee,ve,O.DEPTH_BUFFER_BIT,O.NEAREST);P.bindFramebuffer(O.READ_FRAMEBUFFER,null),P.bindFramebuffer(O.DRAW_FRAMEBUFFER,null)}else if(Y!==0||_.isRenderTargetTexture||j.has(_)){let gn=j.get(_),Bi=j.get(A);P.bindFramebuffer(O.READ_FRAMEBUFFER,H),P.bindFramebuffer(O.DRAW_FRAMEBUFFER,oe);for(let vn=0;vn<Se;vn++)_i?O.framebufferTextureLayer(O.READ_FRAMEBUFFER,O.COLOR_ATTACHMENT0,gn.__webglTexture,Y,ye+vn):O.framebufferTexture2D(O.READ_FRAMEBUFFER,O.COLOR_ATTACHMENT0,O.TEXTURE_2D,gn.__webglTexture,Y),$n?O.framebufferTextureLayer(O.DRAW_FRAMEBUFFER,O.COLOR_ATTACHMENT0,Bi.__webglTexture,G,ct+vn):O.framebufferTexture2D(O.DRAW_FRAMEBUFFER,O.COLOR_ATTACHMENT0,O.TEXTURE_2D,Bi.__webglTexture,G),Y!==0?O.blitFramebuffer(be,Me,ee,ve,ge,Je,ee,ve,O.COLOR_BUFFER_BIT,O.NEAREST):$n?O.copyTexSubImage3D(_t,G,ge,Je,ct+vn,be,Me,ee,ve):O.copyTexSubImage2D(_t,G,ge,Je,be,Me,ee,ve);P.bindFramebuffer(O.READ_FRAMEBUFFER,null),P.bindFramebuffer(O.DRAW_FRAMEBUFFER,null)}else $n?_.isDataTexture||_.isData3DTexture?O.texSubImage3D(_t,G,ge,Je,ct,ee,ve,Se,Pe,Le,Ze.data):A.isCompressedArrayTexture?O.compressedTexSubImage3D(_t,G,ge,Je,ct,ee,ve,Se,Pe,Ze.data):O.texSubImage3D(_t,G,ge,Je,ct,ee,ve,Se,Pe,Le,Ze):_.isDataTexture?O.texSubImage2D(O.TEXTURE_2D,G,ge,Je,ee,ve,Pe,Le,Ze.data):_.isCompressedTexture?O.compressedTexSubImage2D(O.TEXTURE_2D,G,ge,Je,Ze.width,Ze.height,Pe,Ze.data):O.texSubImage2D(O.TEXTURE_2D,G,ge,Je,ee,ve,Pe,Le,Ze);O.pixelStorei(O.UNPACK_ROW_LENGTH,Lt),O.pixelStorei(O.UNPACK_IMAGE_HEIGHT,Qe),O.pixelStorei(O.UNPACK_SKIP_PIXELS,He),O.pixelStorei(O.UNPACK_SKIP_ROWS,Bt),O.pixelStorei(O.UNPACK_SKIP_IMAGES,vi),G===0&&A.generateMipmaps&&O.generateMipmap(_t),P.unbindTexture()},this.initRenderTarget=function(_){j.get(_).__webglFramebuffer===void 0&&Z.setupRenderTarget(_)},this.initTexture=function(_){_.isCubeTexture?Z.setTextureCube(_,0):_.isData3DTexture?Z.setTexture3D(_,0):_.isDataArrayTexture||_.isCompressedArrayTexture?Z.setTexture2DArray(_,0):Z.setTexture2D(_,0),P.unbindTexture()},this.resetState=function(){C=0,U=0,k=null,P.reset(),Et.reset()},typeof __THREE_DEVTOOLS__!="undefined"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}get coordinateSystem(){return Ai}get outputColorSpace(){return this._outputColorSpace}set outputColorSpace(e){this._outputColorSpace=e;let t=this.getContext();t.drawingBufferColorSpace=ht._getDrawingBufferColorSpace(e),t.unpackColorSpace=ht._getUnpackColorSpace()}};function Ct(i){let e=i>>>0;return function(){e|=0,e=e+1831565813|0;let t=Math.imul(e^e>>>15,1|e);return t=t+Math.imul(t^t>>>7,61|t)^t,((t^t>>>14)>>>0)/4294967296}}var rr=[{key:"golden-hour",label:"Golden Hour",accent:"#fbbf24",accent2:"#fdba74",bg0:"#050816",bg1:"#221a44",beam:"255,214,150",confetti:["#fbbf24","#fdba74","#fff3d6","#ffd700","#a7bedd"]},{key:"nord-sky",label:"Nord Sky",accent:"#38bdf8",accent2:"#7dd3fc",bg0:"#030712",bg1:"#12234a",beam:"150,210,255",confetti:["#38bdf8","#7dd3fc","#e8f7ff","#ffd700","#ffffff"]},{key:"forest-signal",label:"Forest Signal",accent:"#4ade80",accent2:"#86efac",bg0:"#03110b",bg1:"#0a2e20",beam:"150,240,190",confetti:["#4ade80","#86efac","#eafff2","#ffd700","#baf7d0"]},{key:"rose-pulse",label:"Rose Pulse",accent:"#fb7185",accent2:"#fda4af",bg0:"#0d0710",bg1:"#341423",beam:"255,165,185",confetti:["#fb7185","#fda4af","#fff0f2","#ffd700","#ffc2cb"]},{key:"cobalt-stage",label:"Cobalt Stage",accent:"#818cf8",accent2:"#93c5fd",bg0:"#050816",bg1:"#1b2150",beam:"165,175,255",confetti:["#818cf8","#93c5fd","#eef1ff","#ffd700","#c7d2fe"]},{key:"graphite-lime",label:"Graphite Lime",accent:"#a3e635",accent2:"#d9f99d",bg0:"#080a08",bg1:"#1d240f",beam:"205,240,140",confetti:["#a3e635","#d9f99d","#f8ffe8","#ffd700","#e2f8b0"]}];function _a(i){let e=document.documentElement.style;e.setProperty("--accent",i.accent),e.setProperty("--accent-2",i.accent2),e.setProperty("--bg0",i.bg0),e.setProperty("--bg1",i.bg1)}function jd(i){return i.beam.split(",").map(e=>parseInt(e,10)/255)}function xh(i){let e=parseInt(i.slice(1),16);return[(e>>16&255)/255,(e>>8&255)/255,(e&255)/255]}function ll(){let i=null,e=!1,t=!1,n=0,r=0,a=()=>(i||(i=new(window.AudioContext||window.webkitAudioContext)),i),s=()=>{try{a().resume()}catch(l){}};function o(l,h,u,d,p=0){let m=a(),v=m.currentTime+p,f=m.createOscillator(),g=m.createGain();f.type=h,f.frequency.value=l,g.gain.setValueAtTime(0,v),g.gain.linearRampToValueAtTime(u,v+.004),g.gain.exponentialRampToValueAtTime(1e-4,v+d),f.connect(g).connect(m.destination),f.start(v),f.stop(v+d+.05)}function c(l,h,u,d=0){let p=a(),m=p.currentTime+d,v=p.createBiquadFilter();v.type="lowpass",v.Q.value=.8,v.frequency.setValueAtTime(l*5,m),v.frequency.exponentialRampToValueAtTime(l*2.1,m+u);let f=p.createGain();f.gain.setValueAtTime(0,m),f.gain.linearRampToValueAtTime(h,m+.012),f.gain.exponentialRampToValueAtTime(h*.45,m+u*.45),f.gain.exponentialRampToValueAtTime(1e-4,m+u),v.connect(f).connect(p.destination);for(let g of[1,1.006]){let y=p.createOscillator();y.type="sawtooth",y.frequency.value=l*g,y.connect(v),y.start(m),y.stop(m+u+.05)}}return{setCoins(l){e=!!l,e&&s()},setFanfare(l){t=!!l,t&&s()},unlock(){(e||t)&&s()},clink(){if(!e)return;let l=performance.now();if(l-n<45)return;n=l;let h=1700+Math.random()*1600;o(h,"sine",.045,.09),o(h*2.756,"sine",.018,.05)},blip(){e&&(o(660,"triangle",.06,.25),o(990,"triangle",.045,.3,.06))},chime(){e&&[523.25,659.25,783.99,1046.5].forEach((l,h)=>o(l,"triangle",.07,.7,h*.09))},tada(){if(!t)return;let l=performance.now();l-r<1300||(r=l,s(),c(392,.075,.16),c(523.25,.075,.16,.17),c(659.25,.08,.85,.34),c(783.99,.065,.85,.34),c(1046.5,.05,.85,.34),o(2093,"sine",.04,.6,.4))}}}var qd={key:"abstract",label:"Abstract glow",dome:["#26232e","#55525f","#8a8896","#cfc6b8"],hemi:[9147332,1972272,.65],keyL:[16773600,1.5],rimL:[9417983,.8],beamInt:.14,beamColor:"theme",dustColor:"theme",poolColor:"theme",bg:"theme",glassEnv:1,spillR:i=>i.R+.34,archY:-.02,archPedestal:!0,build(i,e){let t=e.R+.42,n=new ke(new Mt(t-.1,t,.1,40),new tt({color:1314854,roughness:.95,metalness:0,envMapIntensity:.18}));n.position.y=-.07,i.add(n)}};function cl(i,e){let t=document.createElement("canvas");return t.width=i,t.height=e,[t,t.getContext("2d")]}function hl(i){let e=new Ii(i);return e.colorSpace=Xt,e.anisotropy=4,e}function qt(i,e,t){let[n,r]=cl(i,e);return t(r,i,e),hl(n)}var Vt=26,Zn=17,Lm=new E(0,1,0),Mh=`
  varying vec2 vUv; varying vec3 vN; varying vec3 vV;
  void main() {
    vUv = uv;
    vec4 wp = modelMatrix * vec4(position, 1.0);
    vN = normalize(mat3(modelMatrix) * normal);
    vV = normalize(cameraPosition - wp.xyz);
    gl_Position = projectionMatrix * viewMatrix * wp;
  }`,Sh=`
  varying vec2 vUv; varying vec3 vN; varying vec3 vV;
  uniform float uInt; uniform vec3 uColor;
  void main() {
    float axis = pow(abs(dot(normalize(vN), normalize(vV))), 1.3);
    float grad = pow(vUv.y, 1.7);
    gl_FragColor = vec4(uColor, uInt * grad * axis);
  }`;function di(i,e,t,n={}){let r=Ct(n.seed||3),a=n.planks||9;i.fillStyle=n.base||"#3f2a18",i.fillRect(0,0,e,t);for(let s=0;s<a;s++){let o=(r()-.5)*(n.light||24);i.fillStyle=o>0?`rgba(255,214,160,${o/255})`:`rgba(0,0,0,${-o/255})`;let c=n.horizontal?0:e/a*s,l=n.horizontal?t/a*s:0;i.fillRect(c,l,n.horizontal?e:e/a+1,n.horizontal?t/a+1:t),i.strokeStyle="rgba(16,8,3,0.3)",i.lineWidth=1;for(let h=0;h<3;h++){let u=r();i.beginPath();for(let d=0;d<=6;d++){let p=d/6,m=n.horizontal?e*p:c+e/a*u+Math.sin(p*6+u*9)*2,v=n.horizontal?l+t/a*u+Math.sin(p*6+u*9)*2:t*p;d?i.lineTo(m,v):i.moveTo(m,v)}i.stroke()}}i.fillStyle="rgba(0,0,0,0.5)";for(let s=1;s<a;s++)n.horizontal?i.fillRect(0,t/a*s-1,e,2):i.fillRect(e/a*s-1,0,2,t)}function pi(i,e,t,n,r){let a=qt(2048,512,n);a.wrapS=$i,a.repeat.x=-1;let s=new Mt(i,i,t-e,48,1,!0,r?Math.PI-r/2:0,r||Math.PI*2),o=new ke(s,new tt({map:a,roughness:.95,metalness:0,envMapIntensity:.2,side:Pt}));return o.position.y=(e+t)/2,o}function fi(i,e,t,n={}){let r=new ke(new Pi(i,48),new tt({map:qt(1024,1024,t),roughness:n.rough!==void 0?n.rough:.9,metalness:0,envMapIntensity:n.env!==void 0?n.env:.25}));return r.rotation.x=-Math.PI/2,r.position.y=e,r}function ul(i,e,t){let n=new ke(new Pi(i,32),new Ft({color:t}));return n.rotation.x=Math.PI/2,n.position.y=e,n}function fs(i,e,t){return new ke(new Vn(i,10,8),new Ft({color:new Xe(e).multiplyScalar(t)}))}function bh(i,e,t){let n=new ke(new on(i*2,i*2),new Ft({map:qt(128,128,r=>{let a=r.createRadialGradient(64,64,4,64,64,62);a.addColorStop(0,`rgba(${e},${t})`),a.addColorStop(1,`rgba(${e},0)`),r.fillStyle=a,r.fillRect(0,0,128,128)}),transparent:!0,depthWrite:!1,blending:Xn}));return n.rotation.x=-Math.PI/2,n}function Th(i,e,t,n){let r=new E().subVectors(e,i),a=new ke(new Mt(t,t,r.length(),8),n);return a.position.copy(i).add(e).multiplyScalar(.5),a.quaternion.setFromUnitVectors(Lm,r.normalize()),a}function Yd(i,e){let t=Math.max(1.35,e.R+.3),n=3.55,r=new ke(new Mt(t,t*.94,.16,36),new tt({map:qt(256,256,(o,c,l)=>di(o,c,l,{base:"#38200e",planks:6,seed:11})),roughness:.7,envMapIntensity:.3}));r.position.y=-.1,i.add(r);let a=new tt({color:3021840,roughness:.8});for(let o=0;o<4;o++){let c=o/4*Math.PI*2+Math.PI/4;i.add(Th(new E(Math.cos(c)*t*.55,-.14,Math.sin(c)*t*.55),new E(Math.cos(c)*t*.92,-.1-n,Math.sin(c)*t*.92),.07,a))}let s=new ke(new Li(t*.8,.028,8,32),new tt({color:10517045,metalness:.8,roughness:.4}));return s.rotation.x=Math.PI/2,s.position.y=-.1-n*.62,i.add(s),-.1-n}function ms(i,e,t,n,r={}){let a=new pn,s=new ke(new Mt(.09,.55,.5,20,1,!0),new tt({color:r.shade||2046508,roughness:.5,metalness:.3,side:Pt})),o=fs(.14,16761722,r.glow!==void 0?r.glow:2.6);o.position.y=-.16;let c=(r.toCeil!==void 0?r.toCeil:Zn)-t-.25,l=new ke(new Mt(.018,.018,c,6),new tt({color:854536,roughness:.9}));l.position.y=c/2+.25,a.add(s,o,l),a.position.set(e,t,n),i.add(a)}function dl(i,e,t,n,r,a){let s=new Gn(new Vn(.085,8,6),new Ft({color:new Xe(16765066).multiplyScalar(a||2.4)}),r),o=new We,c=new E;for(let l=0;l<r;l++){let h=(l+.5)/r;c.lerpVectors(e,t,h),c.y-=Math.sin(h*Math.PI)*n,o.setPosition(c),s.setMatrixAt(l,o)}i.add(s)}function Ui(i,e,t,n,r){let a=new tt({color:1839110,roughness:.9}),s=2.6,o=r||1.5,c=new ke(new Mt(o,o*.96,.12,20),a);c.position.set(e,n+s,t);let l=new ke(new Mt(.1,.16,s,8),a);l.position.set(e,n+s/2,t),i.add(c,l);let h=fs(.09,16757854,2.2);h.position.set(e,n+s+.2,t),i.add(h);let u=bh(1,"255,180,94",.5);u.position.set(e,n+s+.08,t),i.add(u)}function Eh(i,e,t,n,r){let a=new E(0,r.topY*.5,0),s=a.clone().sub(e),o=s.length(),c=new ke(new Mt(.24,1.6,o,24,1,!0),new Dt({transparent:!0,depthWrite:!1,blending:Xn,side:Pt,uniforms:{uInt:{value:n},uColor:{value:new E(t[0],t[1],t[2])}},vertexShader:Mh,fragmentShader:Sh}));c.quaternion.setFromUnitVectors(new E(0,-1,0),s.clone().normalize()),c.position.copy(e).add(a).multiplyScalar(.5),c.frustumCulled=!1,i.add(c);let l=fs(.22,new Xe(t[0],t[1],t[2]).getHex(),2.4);l.position.copy(e),i.add(l)}function Dm(i,e,t){let n=Ct(31),r=i.createLinearGradient(0,0,0,t);r.addColorStop(0,"#040a07"),r.addColorStop(.55,"#0d2018"),r.addColorStop(1,"#1a3d30"),i.fillStyle=r,i.fillRect(0,0,e,t);let a=t*.71;for(let p=0;p<7;p++){let m=e*(.02+p*.145+n()*.03),v=i.createRadialGradient(m,a-68,6,m,a-68,120);v.addColorStop(0,"rgba(255,190,105,0.55)"),v.addColorStop(1,"rgba(255,190,105,0)"),i.fillStyle=v,i.fillRect(m-120,a-188,240,240),i.fillStyle="#ffdba0",i.fillRect(m-3,a-74,6,12)}for(let p=0;p<6;p++){let m=e*(.09+p*.15)+n()*40,v=54+n()*46,f=60+n()*36,g=a-118-n()*46;i.fillStyle="#8a6a2c",i.fillRect(m-4,g-4,v+8,f+8),i.fillStyle=`rgb(${30+n()*30|0},${26+n()*20|0},${20+n()*16|0})`,i.fillRect(m,g,v,f)}let s=e*.5,o=e*.17,c=a-175,l=i.createRadialGradient(s,a-70,20,s,a-70,o);l.addColorStop(0,"rgba(255,176,84,0.6)"),l.addColorStop(1,"rgba(255,176,84,0)"),i.fillStyle=l,i.fillRect(s-o,a-70-o,o*2,o*2),i.fillStyle="#241408",i.fillRect(s-o*.72,c,o*1.44,a-c);for(let p of[a-18,a-95]){i.fillStyle="#3a2410",i.fillRect(s-o*.66,p,o*1.32,8);let m=s-o*.6;for(;m<s+o*.58;){let v=34+n()*24,f=9+n()*6;i.fillStyle=["#1a3a20","#4a2408","#28160a","#183048"][n()*4|0],i.fillRect(m,p-v,f,v),i.fillRect(m+f*.32,p-v-8,f*.36,9),i.fillStyle="rgba(255,210,130,0.85)",i.fillRect(m+1.5,p-v+4,2.5,v*.55),m+=f+5+n()*7}}let h=e*.77,u=a-168;i.strokeStyle="#a8842f",i.lineWidth=6,i.strokeRect(h,u,130,96),i.fillStyle="#101c14",i.fillRect(h+3,u+3,124,90),i.fillStyle="#c9a44a",i.textAlign="center",i.textBaseline="middle",i.font="700 26px Georgia, serif",i.fillText("LIVE",h+65,u+34),i.fillText("TIPS",h+65,u+66),i.fillStyle="#2c1b0d",i.fillRect(0,a,e,t-a);for(let p=0;p<e;p+=13)i.fillStyle=`rgba(255,205,150,${.02+n()*.05})`,i.fillRect(p,a,11,t-a),i.fillStyle="rgba(0,0,0,0.45)",i.fillRect(p+11,a,2,t-a);i.fillStyle="#54351a",i.fillRect(0,a,e,6),i.fillStyle="rgba(0,0,0,0.5)",i.fillRect(0,a+6,e,4);let d=i.createLinearGradient(0,t-40,0,t);d.addColorStop(0,"rgba(0,0,0,0)"),d.addColorStop(1,"rgba(0,0,0,0.5)"),i.fillStyle=d,i.fillRect(0,t-40,e,40)}var Zd={key:"pub",label:"Irish pub",dome:["#170e07","#3c2513","#77491e","#dfa04b"],hemi:[16763274,2757640,.62],keyL:[16768174,1.35],rimL:[16751181,.6],beamInt:.11,beamColor:[1,.73,.38],dustColor:[1,.73,.38],poolColor:"255,196,120",bg:["#241206","#120a04","#070402"],glassEnv:.7,spillR:i=>Math.max(1.35,i.R+.3)-.08,archY:-3.65,build(i,e){let t=Yd(i,e);i.add(fi(Vt+.6,t-.01,(n,r,a)=>di(n,r,a,{base:"#221507",planks:22,horizontal:!0,light:20,seed:21}))),i.add(pi(Vt,t,Zn,Dm)),i.add(ul(Vt,Zn,722436)),ms(i,0,e.topY+1.95,0,{glow:3}),ms(i,-3.4,3.1,-4.6,{glow:2.2}),ms(i,3.8,2.9,-5.2,{glow:2.2}),ms(i,-4.6,3.3,3.6,{glow:2.2}),Ui(i,-7.5,-10.5,t,1.7),Ui(i,6.8,-12,t,1.7),Ui(i,12,-4.5,t,1.6),Ui(i,-12.5,3.5,t,1.6)}};function Um(i,e,t){i.fillStyle="#5a1020",i.fillRect(0,0,e,t);for(let r=0;r<e;r++){let a=.5+.5*Math.sin(r*.085+Math.sin(r*.011)*2.2);i.fillStyle=`rgb(${34+a*148|0},${4+a*26|0},${12+a*34|0})`,i.fillRect(r,0,1,t)}for(let[r,a,s]of[[.2,.66,.2],[.5,.6,.26],[.82,.68,.2]]){let o=i.createRadialGradient(e*r,t*a,20,e*r,t*a,300);o.addColorStop(0,`rgba(255,178,150,${s})`),o.addColorStop(1,"rgba(255,178,150,0)"),i.fillStyle=o,i.fillRect(e*r-300,t*a-300,600,600)}i.fillStyle="rgba(0,0,0,0.4)",i.fillRect(0,0,e,t*.11),i.fillStyle="#c9a44a",i.fillRect(0,t*.11,e,4);let n=i.createLinearGradient(0,t*.82,0,t);n.addColorStop(0,"rgba(0,0,0,0)"),n.addColorStop(1,"rgba(0,0,0,0.6)"),i.fillStyle=n,i.fillRect(0,t*.82,e,t*.18)}function Nm(i,e,t){i.fillStyle="#111013",i.fillRect(0,0,e,t),i.fillStyle="#1b191e",i.fillRect(10,10,e-20,t-20),i.strokeStyle="#43464d",i.lineWidth=4,i.strokeRect(5,5,e-10,t-10),i.strokeStyle="rgba(0,0,0,0.7)",i.lineWidth=2,i.strokeRect(11,11,e-22,t-22),i.fillStyle="#565a62",i.fillRect(e/2-20,t/2-26,40,52),i.fillStyle="#2d3036",i.fillRect(e/2-10,t/2-15,20,30)}var Jd={key:"concert",label:"Concert stage",dome:["#140a0e","#371420","#6d2331","#e6b160"],hemi:[14192808,2099732,.55],keyL:[16769732,1.45],rimL:[16734860,.9],beamInt:.17,beamColor:"theme",dustColor:"theme",poolColor:"theme",bg:["#1c060d","#0d0308","#040104"],glassEnv:1,spillR:i=>Math.max(2.6,i.R*2+.7)/2-.12,archY:-1.92,build(i,e){let t=Math.max(2.6,e.R*2+.7),n=1.9,r=new ke(new jt(t,n,t),new tt({map:qt(256,256,Nm),roughness:.55,metalness:.25,envMapIntensity:.5}));r.position.y=-.02-n/2,i.add(r);let a=-.02-n;i.add(fi(Vt+.6,a-.01,(l,h,u)=>di(l,h,u,{base:"#0e0a08",planks:20,horizontal:!0,light:9,seed:43}),{rough:.5,env:.22})),i.add(pi(Vt,a,Zn,Um));let s=26,o=new Gn(new Vn(.2,8,6),new Ft({color:new Xe(16760430).multiplyScalar(2.6)}),s),c=new We;for(let l=0;l<s;l++){let h=l/s*Math.PI*2;c.setPosition(Math.cos(h)*8.5,5+Math.sin(h*3)*.4,Math.sin(h)*8.5),o.setMatrixAt(l,c)}i.add(o),Eh(i,new E(-5.5,7.4,-2.8),[1,.55,.2],.17,e),Eh(i,new E(5.5,7.4,-2.4),[.85,.25,.55],.17,e)}};function Fm(i){let e=i.createLinearGradient(0,0,0,512);e.addColorStop(0,"#04060d"),e.addColorStop(.55,"#0a1120"),e.addColorStop(1,"#18243c"),i.fillStyle=e,i.fillRect(0,0,512,512);let t=Ct(77);i.fillStyle="#fff";for(let r=0;r<110;r++){let a=t()*512,s=t()*300,o=t();i.globalAlpha=.12+o*.5,i.fillRect(a,s,o>.85?2:1,o>.85?2:1)}i.globalAlpha=1;let n=i.createRadialGradient(392,86,4,392,86,60);n.addColorStop(0,"rgba(234,240,255,0.95)"),n.addColorStop(.16,"rgba(215,226,255,0.85)"),n.addColorStop(.2,"rgba(190,205,240,0.25)"),n.addColorStop(1,"rgba(190,205,240,0)"),i.fillStyle=n,i.fillRect(0,0,512,512)}function Om(i,e,t){let n=Ct(41);i.fillStyle="#221c19",i.fillRect(0,0,e,t);let r=46,a=20;for(let o=0;o*a<t;o++)for(let c=-1;c*r<e;c++){let l=c*r+(o%2?r/2:0),h=n();i.fillStyle=`rgb(${52+h*26|0},${34+h*16|0},${27+h*10|0})`,i.fillRect(l+1,o*a+1,r-2,a-2)}let s=i.createLinearGradient(0,t,0,t-160);s.addColorStop(0,"rgba(0,0,0,0.7)"),s.addColorStop(1,"rgba(0,0,0,0)"),i.fillStyle=s,i.fillRect(0,t-160,e,160),s=i.createLinearGradient(0,0,0,140),s.addColorStop(0,"rgba(0,0,0,0.75)"),s.addColorStop(1,"rgba(0,0,0,0)"),i.fillStyle=s,i.fillRect(0,0,e,140);for(let[o,c,l]of[[.3,.34,1],[.6,.28,.85],[.74,.42,.7]]){let h=e*o,u=t*c,d=46*l,p=60*l,m=i.createRadialGradient(h+d/2,u+p/2,5,h+d/2,u+p/2,120*l);m.addColorStop(0,"rgba(255,190,110,0.4)"),m.addColorStop(1,"rgba(255,190,110,0)"),i.fillStyle=m,i.fillRect(h-120,u-120,d+240,p+240),i.fillStyle="#ffca82",i.fillRect(h,u,d,p),i.fillStyle="rgba(60,30,10,0.8)",i.fillRect(h+d/2-2,u,4,p),i.fillRect(h,u+p/2-2,d,4)}i.textAlign="center",i.textBaseline="middle";for(let[o,c,l]of[[.42,"LIVE",-.05],[.55,"GIG",.07],[.68,"SHOW",-.08]])i.save(),i.translate(e*o,t*.72),i.rotate(l),i.fillStyle="#cfc4ae",i.fillRect(-34,-46,68,92),i.fillStyle="#2a2118",i.font="800 24px Georgia, serif",i.fillText(c,0,-14),i.font="700 13px Georgia, serif",i.fillText("TONIGHT",0,16),i.restore()}function Bm(i,e,t){let n=Ct(29);i.fillStyle="#0b0d11",i.fillRect(0,0,e,t);let r=38;for(let s=0;s*r<t+r;s++)for(let o=-1;o*r<e+r;o++){let c=o*r+(s%2?r/2:0)+(n()-.5)*5,l=s*r+(n()-.5)*5,h=n();i.fillStyle=`rgb(${22+h*14|0},${24+h*14|0},${30+h*16|0})`,i.beginPath(),i.roundRect(c+2,l+2,r-4,r-4,10),i.fill(),i.fillStyle=`rgba(180,200,235,${.02+h*.035})`,i.beginPath(),i.roundRect(c+5,l+4,r-10,7,4),i.fill()}let a=i.createRadialGradient(512,512,120,512,512,512);a.addColorStop(0,"rgba(0,0,0,0)"),a.addColorStop(1,"rgba(0,0,0,0.65)"),i.fillStyle=a,i.fillRect(0,0,e,t)}var Kd={key:"street",label:"Night street",dome:["#0a0d15","#1b2434","#3c4d69","#96abd0"],hemi:[10335464,1119263,.55],keyL:[13490687,1.3],rimL:[16761722,.75],beamInt:.07,beamColor:[.62,.74,1],dustColor:[.62,.74,1],poolColor:"170,195,255",bg:Fm,glassEnv:1,spillR:i=>Math.max(2.7,i.R*2+.6)/2-.12,archY:-2.52,build(i,e){let t=Math.max(2.7,e.R*2+.6),n=2.5,r=new ke(new jt(t,n,t),new tt({map:qt(256,256,(f,g,y)=>{di(f,g,y,{base:"#5a4023",planks:5,light:34,seed:17}),f.strokeStyle="rgba(30,18,8,0.8)",f.lineWidth=10,f.strokeRect(8,8,g-16,y-16),f.fillStyle="rgba(20,12,5,0.55)",f.font="700 44px Georgia, serif",f.textAlign="center",f.textBaseline="middle",f.fillText("TIPS",g/2,y/2)}),roughness:.85,envMapIntensity:.25}));r.position.y=-.02-n/2,i.add(r);let a=-.02-n;i.add(fi(Vt+.6,a-.01,Bm,{rough:.72,env:.3})),i.add(pi(Vt,a,Zn,Om,Math.PI*1.34));let s=new tt({color:1316380,roughness:.6,metalness:.5}),o=-4,c=-3.1,l=9.6,h=new ke(new Mt(.09,.13,l,10),s);h.position.set(o,a+l/2,c),i.add(h);let u=new E(-o,0,-c).normalize(),d=new E(o,a+l,c).addScaledVector(u,1.7);i.add(Th(new E(o,a+l,c),d.clone(),.055,s));let p=new ke(new Mt(.16,.5,.35,12,1,!0),new tt({color:1316380,roughness:.5,metalness:.5,side:Pt}));p.position.copy(d),i.add(p);let m=fs(.2,16767394,3);m.position.copy(d).y-=.14,i.add(m);let v=bh(2.8,"255,205,130",.34);v.position.set(d.x,a+.02,d.z),i.add(v)}};function km(i,e,t){let n=Ct(83),r=c=>t-(c+.065)/10.065*t,a=e/(Math.PI*2*Vt)/(t/10.065);i.fillStyle="#93a294",i.fillRect(0,0,e,t);let s=15;for(let c=0;c<t;c+=s)for(let l=0;l<e;l+=s){let h=(n()-.5)*26;i.fillStyle=h>0?`rgba(255,255,250,${h/255})`:`rgba(30,40,32,${-h/255})`,i.fillRect(l,c,s-1,s-1)}i.fillStyle="rgba(20,26,20,0.35)";for(let c=s-1;c<t;c+=s)i.fillRect(0,c,e,1);for(let c=s-1;c<e;c+=s)i.fillRect(c,0,1,t);let o=i.createLinearGradient(0,0,0,t*.45);o.addColorStop(0,"rgba(8,11,9,0.75)"),o.addColorStop(1,"rgba(8,11,9,0)"),i.fillStyle=o,i.fillRect(0,0,e,t*.45),o=i.createLinearGradient(0,t,0,t-90),o.addColorStop(0,"rgba(28,24,14,0.5)"),o.addColorStop(1,"rgba(28,24,14,0)"),i.fillStyle=o,i.fillRect(0,t-90,e,90);for(let c=0;c<46;c++){let l=n()*e,h=3+n()*12,u=n()*t*.5;i.fillStyle=`rgba(24,30,24,${.03+n()*.06})`,i.fillRect(l,u,h,t-u)}i.fillStyle="#2c3f33",i.fillRect(0,r(1.95),e,r(1.5)-r(1.95)),i.fillStyle="rgba(255,255,255,0.1)",i.fillRect(0,r(1.95),e,2);for(let c of[.1,.42,.78]){i.save(),i.translate(e*c,t),i.scale(a,1);let l=145,h=r(3.2)-t;i.fillStyle="#0a0d0b",i.beginPath(),i.moveTo(-l/2,0),i.lineTo(-l/2,h+l/2),i.arc(0,h+l/2,l/2,Math.PI,0),i.lineTo(l/2,0),i.fill(),i.strokeStyle="rgba(200,215,200,0.22)",i.lineWidth=5,i.stroke(),i.restore()}i.textAlign="center",i.textBaseline="middle";for(let[c,l]of[[.24,"EXIT  \u2192"],[.64,"\u2190  TRAINS"]]){let h=e*c,u=r(2.35);i.fillStyle="#16337a",i.fillRect(h-92,u-22,184,44),i.strokeStyle="#e8edf4",i.lineWidth=2.5,i.strokeRect(h-87,u-17,174,34),i.fillStyle="#f2f5fa",i.font="700 23px Arial, sans-serif",i.fillText(l,h,u+1)}i.save(),i.translate(e*.52,r(2.5)),i.scale(a,1),i.fillStyle="#1d4ea3",i.beginPath(),i.arc(0,0,58,0,7),i.fill(),i.strokeStyle="#eef2f8",i.lineWidth=6,i.beginPath(),i.arc(0,0,50,0,7),i.stroke(),i.fillStyle="#f4f7fb",i.font="800 64px Georgia, serif",i.fillText("M",0,4),i.restore();for(let[c,l,h]of[[.33,"LIVE",-.06],[.71,"GIG",.05],[.88,"SALE",-.04]])i.save(),i.translate(e*c,r(1.25)),i.scale(a,1),i.rotate(h),i.fillStyle="#cfc8b6",i.fillRect(-34,-46,68,92),i.fillStyle="#2a2420",i.font="800 21px Georgia, serif",i.fillText(l,0,-14),i.font="700 12px Georgia, serif",i.fillText("TONIGHT",0,14),i.restore()}function zm(i,e,t){let n=Ct(89);i.fillStyle="#26292c",i.fillRect(0,0,e,t);let r=60;for(let s=0;s<t;s+=r)for(let o=0;o<e;o+=r){let c=(n()-.5)*16;i.fillStyle=c>0?`rgba(210,220,226,${c/255})`:`rgba(4,6,8,${-c/255})`,i.fillRect(o+1,s+1,r-2,r-2)}for(let s=0;s<14;s++)i.fillStyle=`rgba(12,14,12,${.04+n()*.05})`,i.beginPath(),i.ellipse(n()*e,n()*t,24+n()*90,16+n()*60,n()*3,0,7),i.fill();let a=i.createRadialGradient(512,512,60,512,512,520);a.addColorStop(0,"rgba(255,255,255,0.04)"),a.addColorStop(.6,"rgba(255,255,255,0)"),a.addColorStop(1,"rgba(0,0,0,0.55)"),i.fillStyle=a,i.fillRect(0,0,e,t)}function Hm(i,e,t){let n=Ct(97);i.fillStyle="#1c201d",i.fillRect(0,0,e,t);for(let r=0;r<30;r++)i.fillStyle=`rgba(0,0,0,${.05+n()*.08})`,i.beginPath(),i.ellipse(n()*e,n()*t,30+n()*80,20+n()*50,n()*3,0,7),i.fill();for(let r of[86,200,314,428]){let a=i.createLinearGradient(0,r-34,0,r+34);a.addColorStop(0,"rgba(210,235,220,0)"),a.addColorStop(.5,"rgba(210,235,220,0.22)"),a.addColorStop(1,"rgba(210,235,220,0)"),i.fillStyle=a,i.fillRect(0,r-34,e,68),i.fillStyle="#dfe8e2",i.fillRect(0,r-6,e,12)}}function Gm(i,e,t){let n=Ct(101);i.fillStyle="#8b998c",i.fillRect(0,0,e,t);let r=26;for(let s=0;s<t;s+=r)for(let o=0;o<e;o+=r){let c=(n()-.5)*24;i.fillStyle=c>0?`rgba(255,255,250,${c/255})`:`rgba(30,40,32,${-c/255})`,i.fillRect(o,s,r-1,r-1)}i.fillStyle="rgba(20,26,20,0.35)";for(let s=r-1;s<t;s+=r)i.fillRect(0,s,e,1);for(let s=r-1;s<e;s+=r)i.fillRect(s,0,1,t);i.fillStyle="#23262a",i.fillRect(0,t-40,e,40);let a=i.createLinearGradient(0,0,0,60);a.addColorStop(0,"rgba(10,14,11,0.5)"),a.addColorStop(1,"rgba(10,14,11,0)"),i.fillStyle=a,i.fillRect(0,0,e,60);for(let s=0;s<10;s++){let o=n()*e;i.fillStyle=`rgba(24,30,24,${.04+n()*.05})`,i.fillRect(o,n()*t*.4,4+n()*8,t)}}function Vm(i,e,t){let n=Ct(103);i.fillStyle="#6e5330",i.fillRect(0,0,e,t);for(let r=0;r<24;r++)i.fillStyle=`rgba(${n()>.5?"40,26,10":"190,165,120"},${.03+n()*.04})`,i.beginPath(),i.ellipse(n()*e,n()*t,12+n()*40,8+n()*24,n()*3,0,7),i.fill();i.strokeStyle="rgba(46,30,12,0.55)",i.lineWidth=3,i.beginPath(),i.moveTo(0,t*.52),i.lineTo(e,t*.5),i.stroke(),i.fillStyle="rgba(200,188,160,0.3)",i.fillRect(e*.62,0,26,t),i.strokeStyle="rgba(46,30,12,0.65)",i.lineWidth=8,i.strokeRect(2,2,e-4,t-4)}var $d={key:"metro",label:"Metro underpass",dome:["#101211","#242a26","#47524b","#9fb3a7"],hemi:[13625564,1316634,.5],keyL:[15269874,1.05],rimL:[9414911,.55],beamInt:.09,beamColor:[.72,.85,.78],dustColor:[.72,.85,.78],poolColor:"190,215,200",bg:["#202622","#121613","#070908"],glassEnv:1,spillR:i=>Math.max(2.7,i.R*2+.8)*.41-.05,archY:-.065,build(i,e){let r=Math.max(2.7,e.R*2+.8),a=new ke(new jt(r,.045,r*.82),new tt({map:qt(256,192,Vm),roughness:.94,envMapIntensity:.1}));a.position.y=-.0425,a.rotation.y=.16,i.add(a),i.add(fi(Vt+.6,-.065,zm,{rough:.55,env:.35})),i.add(pi(Vt,-.065,10,km));let s=new ke(new Pi(Vt,40),new Ft({map:qt(512,512,Hm),side:Pt}));s.rotation.x=Math.PI/2,s.position.y=10,i.add(s);let o=new tt({map:qt(256,512,Gm),roughness:.6,envMapIntensity:.3});for(let[c,l]of[[-7,-7.5],[7.5,-8],[-9.5,3.5],[8.5,6]]){let h=new ke(new jt(1.35,10.065,1.35),o);h.position.set(c,(10+-.065)/2,l),i.add(h)}for(let[c,l,h,u]of[[0,6.9,-4.2,.4],[-5,6.7,-.5,1.25],[4.6,7.1,2.8,-.5]]){let d=new pn,p=new ke(new jt(2.6,.09,.24),new tt({color:2764332,roughness:.7})),m=new ke(new jt(2.4,.055,.1),new Ft({color:new Xe(15007721).multiplyScalar(2.3)}));m.position.y=-.06,d.add(p,m),d.position.set(c,l,h),d.rotation.y=u,i.add(d)}}};function Wm(i,e,t){let n=Ct(53),r=i.createLinearGradient(0,0,0,t);r.addColorStop(0,"#150c06"),r.addColorStop(.55,"#2e1e10"),r.addColorStop(1,"#402c18"),i.fillStyle=r,i.fillRect(0,0,e,t);for(let c=0;c<60;c++)i.fillStyle=`rgba(${n()>.5?"255,220,180":"0,0,0"},${.02+n()*.04})`,i.beginPath(),i.ellipse(n()*e,n()*t,30+n()*90,20+n()*60,n()*3,0,7),i.fill();let a=t*.75;for(let c=0;c<6;c++){let l=e*(.06+c*.16+n()*.03),h=i.createRadialGradient(l,a-60,8,l,a-60,150);h.addColorStop(0,"rgba(255,196,120,0.5)"),h.addColorStop(1,"rgba(255,196,120,0)"),i.fillStyle=h,i.fillRect(l-150,a-210,300,300),i.fillStyle="#ffe2b0",i.fillRect(l-3,a-66,6,12)}let s=e*.5-110,o=a-205;i.fillStyle="#4a3018",i.fillRect(s-10,o-10,240,180),i.fillStyle="#141a14",i.fillRect(s,o,220,160),i.fillStyle="rgba(226,238,226,0.85)",i.font="700 34px Georgia, serif",i.textAlign="center",i.textBaseline="middle",i.fillText("MENU",s+110,o+36),i.strokeStyle="rgba(226,238,226,0.5)",i.lineWidth=3;for(let c=0;c<4;c++)i.beginPath(),i.moveTo(s+26,o+70+c*22),i.lineTo(s+194-n()*40,o+70+c*22),i.stroke();for(let c of[.2,.78]){let l=e*c-130,h=a-130;i.fillStyle="#5a3a1c",i.fillRect(l,h,260,9);for(let u=0;u<4;u++){let d=l+20+u*62,p=.7+n()*.5;i.fillStyle="#7a4a22",i.fillRect(d,h-22*p,26*p,22*p),i.fillStyle="#2e5424",i.beginPath(),i.arc(d+13*p,h-30*p,16*p,0,7),i.fill(),i.beginPath(),i.arc(d+4*p,h-24*p,10*p,0,7),i.fill(),i.beginPath(),i.arc(d+23*p,h-24*p,10*p,0,7),i.fill()}}}var Qd={key:"cafe",label:"Cozy caf\xE9",dome:["#1b120a","#40301c","#775833","#e7c184"],hemi:[16767400,2890254,.78],keyL:[16769981,1.3],rimL:[16756832,.5],beamInt:0,beamColor:[1,.8,.5],dustColor:[1,.8,.5],poolColor:"255,200,130",bg:["#211308","#140b04","#080401"],glassEnv:.7,spillR:i=>Math.max(2,i.R+.55)-.12,archY:-3.32,build(i,e){let t=Math.max(2,e.R+.55),n=3.3,r=new ke(new Mt(t,t*.97,.14,40),new tt({map:qt(512,512,(l,h,u)=>di(l,h,u,{base:"#5a3a1c",planks:8,light:26,seed:71})),roughness:.55,envMapIntensity:.45}));r.position.y=-.09,i.add(r);let a=new tt({color:1841689,roughness:.5,metalness:.6}),s=new ke(new Mt(.14,.14,n-.3,12),a);s.position.y=-.16-(n-.3)/2,i.add(s);let o=-.02-n,c=new ke(new Mt(1,1.15,.12,24),a);c.position.y=o+.06,i.add(c),i.add(fi(Vt+.6,o-.01,(l,h,u)=>di(l,h,u,{base:"#2c1c0e",planks:13,horizontal:!0,light:22,seed:77}))),i.add(pi(Vt,o,Zn,Wm)),i.add(ul(Vt,Zn,1182213)),dl(i,new E(-6.5,5.2,-3.8),new E(7,4.6,-3),1.6,30),dl(i,new E(-5.5,4.2,-5.6),new E(6.5,5,-5.2),1.4,26),dl(i,new E(-7,4.4,2.8),new E(7.5,5.2,1.6),1.8,32),Ui(i,-6.5,-9.5,o,1.5),Ui(i,7.2,-10.5,o,1.5),Ui(i,11.5,-2.5,o,1.4)}};var pl=[qd,Zd,Jd,Kd,$d,Qd];var ya=.21/25.75;var fl=[{key:"caviar",kind:"jar",label:"Caviar jar \u2014 95 ml",liters:.095,bodyD:71,bodyH:52,neckD:56,target:20},{key:"tin",kind:"mug",label:"Tin can \u2014 0.3 L",liters:.3,bodyD:78,bodyH:84,fill:.92,target:50},{key:"mug",kind:"mug",label:"Beer mug \u2014 0.5 L",liters:.5,bodyD:82,bodyH:98,fill:.97,target:100,handle:!0},{key:"jar05",kind:"jar",label:"Jar \u2014 0.5 L",liters:.5,bodyD:86,bodyH:130,neckD:66,target:125},{key:"jar1",kind:"jar",label:"Jar \u2014 1 L",liters:1,bodyD:106,bodyH:166,neckD:76,target:250},{key:"jar2",kind:"jar",label:"Jar \u2014 2 L",liters:2,bodyD:122,bodyH:214,neckD:82,target:500},{key:"stage",kind:"stage",label:"Stage jar \u2014 stylized 2 L",target:500},{key:"jar3",kind:"jar",label:"Jar \u2014 3 L",liters:3,bodyD:153,bodyH:242,neckD:84,target:1e3},{key:"jar5",kind:"jar",label:"Pickle jar \u2014 5 L",liters:5,bodyD:170,bodyH:290,neckD:110,target:1500},{key:"bucket",kind:"bucket",label:"Bucket \u2014 10 L",liters:10,bodyD:260,bodyH:230,botD:220,fill:.96,target:3e3},{key:"bowl",kind:"sphere",label:"Fishbowl \u2014 20 L",liters:20,bodyD:340,bodyH:330,neckD:180,fill:.64,target:6e3}],ep="stage";function wh(i){if(i.kind==="stage")return{key:i.key,kind:"jar",stage:!0,liters:2,target:i.target,R:.84*.84,wall:.06*.84,coinH:.032,layerStep:.052,density:.66,wallTop:2.55*.84,shoulderEnd:2.9*.84,neckR:.554*.84,topY:3.28*.84,fillBottom:.16*.84,fillTop:2.88*.84,mouthR:.49*.84,centerY:1.66*.84,camSpan:3.95*.84+.35,rIn(s){if(s<=2.55*.84)return .78*.84;if(s>=2.9*.84)return .505*.84;let o=(s-2.55*.84)/(.35*.84),c=o*o*(3-2*o);return(.78+(.505-.78)*c)*.84}};let e=i.bodyD/2*ya,t=i.bodyH*ya,n=Math.max(.02,Math.min(.04,e*.07)),r={key:i.key,kind:i.kind,liters:i.liters,target:i.target,handle:i.handle,R:e,H:t,wall:n,coinH:.018,layerStep:.018*1.42,density:.86,fillBottom:n+.05};if(i.kind==="jar"){let a=i.neckD/2*ya,s=Math.max(.06,Math.min(t*.18,(e-a)*1.2+.04)),o=Math.max(.05,Math.min(15*ya,t*.2));r.wallTop=t-s-o,r.shoulderEnd=r.wallTop+s,r.neckR=a,r.topY=t,r.fillTop=Math.max(r.wallTop*.9,r.shoulderEnd-s*.35),r.mouthR=a-n*.8,r.rIn=c=>{let l=e-n,h=a-n*.8;if(c<=r.wallTop)return l;if(c>=r.shoulderEnd)return h;let u=(c-r.wallTop)/(r.shoulderEnd-r.wallTop),d=u*u*(3-2*u);return l+(h-l)*d}}else if(i.kind==="mug")r.topY=t,r.fillTop=t*(i.fill||.88),r.mouthR=e-n,r.rIn=()=>e-n;else if(i.kind==="bucket"){let a=i.botD/2*ya;r.rBot=a,r.topY=t,r.fillTop=t*(i.fill||.9),r.mouthR=e-n,r.rIn=s=>a+(e-a)*Math.min(1,Math.max(0,s/t))-n}else{let a=i.neckD/2*ya,s=e*.92;r.cy=s,r.mouthR=a,r.topY=s+Math.sqrt(Math.max(.01,e*e-a*a)),r.fillTop=s+e*(i.fill||.5),r.rIn=o=>Math.sqrt(Math.max(4e-4,e*e-(o-s)*(o-s)))-n}return r.centerY=r.topY*.5,r.camSpan=r.topY+1.1,r}function Ah(i){let e=[],t=(n,r)=>e.push(new pe(Math.max(.001,n),r));if(i.kind==="jar"){let{R:n,wallTop:r,shoulderEnd:a,neckR:s,topY:o}=i,c=Math.min(.05,(o-a)*.45);t(.001,0),t(n*.8,0),t(n*.95,n*.06),t(n,n*.2),t(n,r),t(n*.96,r+(a-r)*.4),t((n+s)*.5,r+(a-r)*.8),t(s*1.02,a),t(s,a+.01),t(s,o-c),t(s*1.09,o-c*.6),t(s*1.09,o-c*.15),t(s,o),t(s*.88,o)}else if(i.kind==="mug"){let{R:n,topY:r}=i;t(.001,0),t(n*.85,0),t(n,n*.15),t(n,r-.02),t(n*1.04,r-.01),t(n*1.04,r),t(n*.9,r)}else if(i.kind==="bucket"){let{R:n,rBot:r,topY:a}=i;t(.001,0),t(r*.9,0),t(r,.04),t(n,a-.03),t(n*1.06,a-.015),t(n*1.06,a),t(n*.93,a)}else{let{R:n,cy:r,mouthR:a,topY:s}=i,o=Math.asin(Math.max(-1,(0-r)/n)),c=Math.asin(Math.min(1,(s-r)/n));t(.001,0);for(let l=0;l<=22;l++){let h=o+(c-o)*(l/22);t(Math.cos(h)*n,r+Math.sin(h)*n)}t(a*.9,s)}return e}function Rh(i){return i*(i+1)/2}function Ch(i){let e=1;for(;Rh(e)<i;)e++;let t=[],n=i;for(let r=0;r<e&&n>0;r++){let a=Math.min(n,e-r);t.push(a),n-=a}return t}function tp(i,{dx:e,dy:t,y0:n,z:r}){let a=Ch(i),s=[];for(let o=0;o<a.length;o++){let c=a[o],l=-((c-1)*e)/2;for(let h=0;h<c;h++)s.push({x:l+h*e,y:n+o*t,z:r,row:o})}return s}var Xm=[15778398,16174188,14856012],jm=[13732432,12876866,14523492],qm=[16777215,15856113,15329769],ml=[16777215,16184042,15724527],gl={b5:{n:"5",bg:"#bcc0c5",dk:"#565b61",band:"#dfe2e6"},b10:{n:"10",bg:"#d89b94",dk:"#8a4a44",band:"#eecfcb"},b20:{n:"20",bg:"#92aed6",dk:"#40608c",band:"#d3e0f0"},b50:{n:"50",bg:"#e0a95e",dk:"#8f6222",band:"#f2ddb4"}};function Ih(i,e){let[t,n]=cl(128,128),r=n.createRadialGradient(50,46,10,64,64,86);if(e?(r.addColorStop(0,"#eef0f3"),r.addColorStop(.72,"#d6dade"),r.addColorStop(1,"#a9afb7")):(r.addColorStop(0,"#ffffff"),r.addColorStop(.72,"#efefef"),r.addColorStop(1,"#c8c8c8")),n.fillStyle=r,n.fillRect(0,0,128,128),e){let a=n.createRadialGradient(56,54,6,64,64,40);a.addColorStop(0,"#f4d98c"),a.addColorStop(.8,"#e2b04f"),a.addColorStop(1,"#bb8d33"),n.fillStyle=a,n.beginPath(),n.arc(64,64,38,0,7),n.fill(),n.strokeStyle="rgba(96,82,48,0.5)",n.lineWidth=2,n.beginPath(),n.arc(64,64,38,0,7),n.stroke()}n.strokeStyle="rgba(84,84,88,0.5)",n.lineWidth=4,n.beginPath(),n.arc(64,64,58,0,7),n.stroke(),n.fillStyle="rgba(88,88,92,0.5)";for(let a=0;a<12;a++){let s=a/12*Math.PI*2;n.beginPath(),n.arc(64+Math.cos(s)*49,64+Math.sin(s)*49,2.6,0,7),n.fill()}return n.font="800 46px Georgia, serif",n.textAlign="center",n.textBaseline="middle",n.fillStyle="rgba(255,255,255,0.5)",n.fillText(i,65.5,67.5),n.fillStyle=e?"rgba(80,60,22,0.72)":"rgba(70,70,72,0.6)",n.fillText(i,64,66),hl(t)}function vl(i){let[e,t]=cl(256,128);return t.fillStyle=i.bg,t.fillRect(0,0,256,128),t.fillStyle=i.band,t.fillRect(150,8,62,112),t.strokeStyle=i.dk,t.globalAlpha=.55,t.lineWidth=3,t.strokeRect(7,7,242,114),t.globalAlpha=.35,t.lineWidth=1.5,t.strokeRect(13,13,230,102),t.globalAlpha=.5,t.lineWidth=4,t.beginPath(),t.moveTo(42,102),t.lineTo(42,62),t.arc(70,62,28,Math.PI,0),t.lineTo(98,102),t.stroke(),t.globalAlpha=.3,t.lineWidth=2.5,t.beginPath(),t.moveTo(52,102),t.lineTo(52,64),t.arc(70,64,18,Math.PI,0),t.lineTo(88,102),t.stroke(),t.globalAlpha=1,t.fillStyle=i.dk,t.textAlign="center",t.textBaseline="middle",t.font="900 46px Georgia, serif",t.fillText(i.n,222,94),t.font="900 26px Georgia, serif",t.fillText(i.n,28,27),hl(e)}function Ym(i){let e=new on(i.billW,i.billH,12,5),t=e.attributes.position;for(let n=0;n<t.count;n++){let r=t.getX(n),a=t.getY(n),s=Math.sin(r*91.7+a*57.3)*43758.5453,o=.02*Math.sin(r*12)+.016*Math.sin(a*16+r*6)+(s-Math.floor(s)-.5)*.014;t.setZ(n,o)}return e.computeVertexNormals(),e}function np(i){return{BUCKETS:[{key:"gold",kind:"coin",value:.5,map:Ih("50",!1),side:14606046,tints:Xm,scale:[.88,.97]},{key:"copper",kind:"coin",value:.05,map:Ih("5",!1),side:14606046,tints:jm,scale:[.78,.86]},{key:"bi",kind:"coin",value:2,map:Ih("2",!0),side:14080734,tints:qm,scale:[.98,1.06]},{key:"b5",kind:"bill",value:5,map:vl(gl.b5),tints:ml},{key:"b10",kind:"bill",value:10,map:vl(gl.b10),tints:ml},{key:"b20",kind:"bill",value:20,map:vl(gl.b20),tints:ml},{key:"b50",kind:"bill",value:50,map:vl(gl.b50),tints:ml}],billGeo:Ym(i)}}function ip(i){let e={ready:!1};function t(){let s=(o,c)=>new Dt({depthTest:!1,depthWrite:!1,blending:ci,uniforms:c,vertexShader:"varying vec2 vUv; void main() { vUv = uv; gl_Position = vec4(position.xy, 0.0, 1.0); }",fragmentShader:o});e.rtScene=new xn(2,2,{samples:4}),e.rtA=new xn(2,2),e.rtB=new xn(2,2),e.bright=s(`varying vec2 vUv; uniform sampler2D tex;
      void main() {
        vec3 c = texture2D(tex, vUv).rgb;
        float l = dot(c, vec3(0.299, 0.587, 0.114));
        gl_FragColor = vec4(c * smoothstep(0.68, 0.98, l), 1.0);
      }`,{tex:{value:null}}),e.blur=s(`varying vec2 vUv; uniform sampler2D tex; uniform vec2 uDir;
      void main() {
        vec3 s = texture2D(tex, vUv).rgb * 0.227027;
        vec2 o1 = uDir * 1.3846, o2 = uDir * 3.2308;
        s += (texture2D(tex, vUv + o1).rgb + texture2D(tex, vUv - o1).rgb) * 0.316216;
        s += (texture2D(tex, vUv + o2).rgb + texture2D(tex, vUv - o2).rgb) * 0.070270;
        gl_FragColor = vec4(s, 1.0);
      }`,{tex:{value:null},uDir:{value:new pe}}),e.comp=s(`varying vec2 vUv;
      uniform sampler2D tScene; uniform sampler2D tBloom; uniform float uStr;
      void main() {
        vec3 c = texture2D(tScene, vUv).rgb + texture2D(tBloom, vUv).rgb * uStr;
        gl_FragColor = vec4(pow(c, vec3(0.4545)), 1.0);
      }`,{tScene:{value:null},tBloom:{value:null},uStr:{value:.45}}),e.quad=new ke(new on(2,2),e.bright),e.scene=new Qi,e.scene.add(e.quad),e.cam=new Tr(-1,1,1,-1,0,1),e.ready=!0}function n(){if(!e.ready)return;let s=i.getDrawingBufferSize(new pe);e.rtScene.setSize(s.x,s.y),e.rtA.setSize(Math.max(2,s.x>>1),Math.max(2,s.y>>1)),e.rtB.setSize(Math.max(2,s.x>>1),Math.max(2,s.y>>1))}function r(s,o){e.quad.material=s,i.setRenderTarget(o),i.render(e.scene,e.cam)}function a(s,o){e.ready||(t(),n()),i.setRenderTarget(e.rtScene),i.render(s,o),e.bright.uniforms.tex.value=e.rtScene.texture,r(e.bright,e.rtA);let c=1/e.rtA.width,l=1/e.rtA.height;for(let h=1;h<=2;h++)e.blur.uniforms.tex.value=e.rtA.texture,e.blur.uniforms.uDir.value.set(c*h,0),r(e.blur,e.rtB),e.blur.uniforms.tex.value=e.rtB.texture,e.blur.uniforms.uDir.value.set(0,l*h),r(e.blur,e.rtA);e.comp.uniforms.tScene.value=e.rtScene.texture,e.comp.uniforms.tBloom.value=e.rtA.texture,r(e.comp,null)}return{render:a,resize:n}}var ar={coinR:.105,billW:.5,billH:.26,billRatio:.1,gravity:14,dprMax:1.75};function rp(i){let{host:e,emit:t}=i,n=i.config||{},r=!!i.reduced,a=Ct(20260703),s=rr.find(L=>L.key===n.theme)||rr[0];_a(s);let o=s.confetti.map(xh),c=ll();c.setCoins(!!n.sound),c.setFanfare(!!n.tipSound);let l=fl.find(L=>L.key===n.vessel)||fl.find(L=>L.key===ep),h=wh(l),u=pl.find(L=>L.key===n.scene)||pl[0],d=!!n.notes,p={top:0,bottom:0,...n.insets||{}},m=Math.max(0,Math.floor(i.state&&i.state.bankedJars||0)),v=0,f=-1;function g(L=h){return L.fillMode==="liquid"?100:200}function y(L){return In.clamp(+L||0,0,1)*g()}function x(L){s=L,_a(L),R(),o=L.confetti.map(xh)}function S(L){return L==="theme"?jd(s):L}function R(){let L=S(u.beamColor);if(_e&&_e.uniforms.uColor.value.set(L[0],L[1],L[2]),Ie){let F=S(u.dustColor);Ie.uniforms.uColor.value.set(F[0],F[1],F[2])}B&&te(),ae()}let C=new sl({antialias:!0,alpha:!0,powerPreference:"high-performance"});C.setPixelRatio(Math.min(devicePixelRatio||1,ar.dprMax)),C.toneMapping=Wo,C.toneMappingExposure=1.06,e.appendChild(C.domElement);let U=new Qi,k=new sn(36,1,.1,50),D=new E(0,1.55,0);function J(L){let F=new Qi,W=document.createElement("canvas");W.width=4,W.height=256;let he=W.getContext("2d"),fe=he.createLinearGradient(0,256,0,0);fe.addColorStop(0,L[0]),fe.addColorStop(.45,L[1]),fe.addColorStop(.8,L[2]),fe.addColorStop(1,L[3]),he.fillStyle=fe,he.fillRect(0,0,4,256);let ce=new Ii(W);ce.colorSpace=Xt,F.add(new ke(new Vn(20,16,12),new Ft({map:ce,side:zt})));let Ce=(ot,yt,At,Kt,St,kt,ei)=>{let ti=new ke(new on(At,Kt),new Ft({color:new Xe(ot).multiplyScalar(yt),side:Pt}));ti.position.set(St,kt,ei),ti.lookAt(0,0,0),F.add(ti)};Ce(16773853,12,7,4,0,8,0),Ce(16775406,7,4,1.4,2.5,4,6),Ce(13623551,4,3,7,-8,2,2),Ce(16765160,3.5,3,7,8,1,-2),Ce(3355460,1.5,14,14,0,-6,0);let xe=new ga(C),Ve=xe.fromScene(F,0).texture;return xe.dispose(),Ve}U.environment=J(u.dome);let K=null,V=null;function ae(){K||(K=document.createElement("canvas"),K.width=K.height=512,V=new Ii(K),V.colorSpace=Xt);let L=K.getContext("2d");if(typeof u.bg=="function")u.bg(L);else{let F=u.bg==="theme"?[s.bg1,"#14101f",s.bg0]:u.bg,W=L.createRadialGradient(256,118,30,256,180,520);W.addColorStop(0,F[0]),W.addColorStop(.52,F[1]),W.addColorStop(1,F[2]),L.fillStyle=W,L.fillRect(0,0,512,512)}V.needsUpdate=!0,U.background=V}ae();let X=new ss(u.hemi[0],u.hemi[1],u.hemi[2]);U.add(X);let Q=new la(u.keyL[0],u.keyL[1]);Q.position.set(3,6,2.5),U.add(Q);let $=new la(u.rimL[0],u.rimL[1]);$.position.set(-3,3.5,-4),U.add($);function me(){U.environment&&U.environment.dispose(),U.environment=J(u.dome),X.color.setHex(u.hemi[0]),X.groundColor.setHex(u.hemi[1]),X.intensity=u.hemi[2],Q.color.setHex(u.keyL[0]),Q.intensity=u.keyL[1],$.color.setHex(u.rimL[0]),$.intensity=u.rimL[1],R()}let ie=[];function Te(){for(let fe of ie)U.remove(fe),fe.geometry.dispose(),fe.material.dispose();let L=u.glassEnv,F=new ir(Ah(h),48),W=new ke(F,new tt({color:12573160,roughness:.06,metalness:0,transparent:!0,opacity:.055,side:zt,depthWrite:!1,envMapIntensity:.5*L}));W.renderOrder=1;let he=new ke(F,new tt({color:14479096,roughness:.05,metalness:0,transparent:!0,opacity:.09,side:Wn,depthWrite:!1,envMapIntensity:1.55*L}));if(he.renderOrder=2,ie=[W,he],U.add(W,he),h.handle){let fe=ze(L);ie.push(...fe),U.add(...fe)}}function ze(L){let F=h.topY*.3,W=2.8,he=new Li(F,.042,12,32,W),fe=(xe,Ve,ot,yt)=>{let At=new ke(he,new tt({color:Ve,roughness:.05,metalness:0,transparent:!0,opacity:ot,side:xe,depthWrite:!1,envMapIntensity:yt*L}));return At.position.set(h.R-F*Math.cos(W/2)-.02,h.topY*.5,0),At.rotation.z=-W/2,At},ce=fe(zt,12573160,.07,.5);ce.renderOrder=1;let Ce=fe(Wn,14479096,.16,1.55);return Ce.renderOrder=2,[ce,Ce]}function Ne(L,F,W){let he=Ct(9);L.fillStyle="#4a350f",L.fillRect(0,0,F,W);let fe=["#b98c33","#a87e2e","#93702a","#9c6432","#a9adb3","#c29b3f"];for(let ce=0;ce<150;ce++){let Ce=he()*F,xe=he()*W,Ve=10+he()*10;L.fillStyle=fe[he()*fe.length|0],L.beginPath(),L.arc(Ce,xe,Ve,0,7),L.fill(),L.strokeStyle="rgba(40,24,4,0.7)",L.lineWidth=2.5,L.stroke(),L.fillStyle="rgba(255,236,190,0.16)",L.beginPath(),L.arc(Ce-Ve*.3,xe-Ve*.3,Ve*.4,0,7),L.fill()}}function Oe(){let L=u.glassEnv,F=(St,kt,ei,ti)=>({geo:St,mat:kt,local:ei,renderOrder:ti}),W=new We,he=new ir(Ah(h),32),fe=new tt({color:12573160,roughness:.06,metalness:0,transparent:!0,opacity:.055,side:zt,depthWrite:!1,envMapIntensity:.5*L}),ce=new tt({color:14479096,roughness:.05,metalness:0,transparent:!0,opacity:.09,side:Wn,depthWrite:!1,envMapIntensity:1.55*L}),Ce=[new pe(.001,.03)];for(let St=0;St<=12;St++){let kt=.03+(h.fillTop-.03)*(St/12);Ce.push(new pe(Math.max(.01,h.rIn(kt)-.012),kt))}let xe=Math.max(.02,h.rIn(h.fillTop)-.012);Ce.push(new pe(xe*.66,h.fillTop+xe*.08)),Ce.push(new pe(.001,h.fillTop+xe*.12));let Ve=qt(256,256,Ne);Ve.wrapS=Ve.wrapT=$i,Ve.repeat.set(3,Math.max(1,Math.round(h.fillTop*1.2)));let ot=new tt({map:Ve,color:13608274,roughness:.5,metalness:.42,envMapIntensity:.45}),yt=new Ft({map:qt(64,64,St=>{let kt=St.createRadialGradient(32,32,4,32,32,31);kt.addColorStop(0,"rgba(0,0,10,0.5)"),kt.addColorStop(1,"rgba(0,0,10,0)"),St.fillStyle=kt,St.fillRect(0,0,64,64)}),transparent:!0,depthWrite:!1}),At=new We().makeRotationX(-Math.PI/2).setPosition(0,.015,0),Kt=[F(new on(h.R*2.9,h.R*2.9),yt,At,0),F(new ir(Ce,24),ot,W,0),F(he,fe,W,1),F(he,ce,W,2)];if(h.handle){let St=h.topY*.3,kt=2.8,ei=new Li(St,.042,12,32,kt),ti=new We().makeRotationZ(-kt/2).setPosition(h.R-St*Math.cos(kt/2)-.02,h.topY*.5,0),Or=new tt({color:12573160,roughness:.05,metalness:0,transparent:!0,opacity:.07,side:zt,depthWrite:!1,envMapIntensity:.5*L}),ys=new tt({color:14479096,roughness:.05,metalness:0,transparent:!0,opacity:.16,side:Wn,depthWrite:!1,envMapIntensity:1.55*L});Kt.push(F(ei,Or,ti,1),F(ei,ys,ti,2))}return Kt}function le(L=.85){let F=new pn;z=z||Oe();for(let W of z){let he=new ke(W.geo,W.mat);he.renderOrder=W.renderOrder,he.matrixAutoUpdate=!1,he.matrix.copy(W.local),F.add(he)}return F.scale.setScalar(L),F}let se=Rh(8),ne=.85;function Be(L){let F=Ch(Math.max(1,L)).length;return tp(L,{dx:h.R*2*ne+.22,dy:h.topY*ne*.98,y0:u.archY!==void 0?u.archY:-.02,z:-(Math.max(7,h.R*2+5.2)+F*.4)})}function je(L){return ne*Math.pow(.96,L.row)}let T=null,b=null,z=null;function N(L){T&&j(T),b=null,T=new pn,z=null;let F=Math.min(se,m);if(F>0){z=Oe();let W=Be(F),he=new We,fe=new Nt,ce=new en,Ce=new E,xe=new E;for(let Ve of z){let ot=new Gn(Ve.geo,Ve.mat,F);ot.renderOrder=Ve.renderOrder,ot.frustumCulled=!1;for(let yt=0;yt<F;yt++){if(yt===L)he.makeScale(0,0,0);else{let At=W[yt],Kt=je(At);fe.setFromEuler(ce.set(0,yt*1.7%(Math.PI*2),0)),he.compose(Ce.set(At.x,At.y,At.z),fe,xe.set(Kt,Kt,Kt)),he.multiply(Ve.local)}ot.setMatrixAt(yt,he)}ot.instanceMatrix.needsUpdate=!0,T.add(ot)}u.archPedestal&&T.add(M(W))}U.add(T)}function M(L){let F=1/0,W=-1/0,he=0,fe=0;for(let Ce of L)Ce.row===0&&(F=Math.min(F,Ce.x),W=Math.max(W,Ce.x),he=Ce.y,fe=Ce.z);let ce=new ke(new jt(W-F+h.R*2.6,.09,h.R*2.6),new tt({color:1314854,roughness:.95,metalness:0,envMapIntensity:.18}));return ce.position.set((F+W)/2,he-.065,fe),ce}let w=null,B=null,P=null;function te(){let L=u.poolColor==="theme"?s.beam:u.poolColor,F=w.getContext("2d");if(F.clearRect(0,0,256,256),u.beamInt>0){let he=F.createRadialGradient(128,128,10,128,128,126);he.addColorStop(0,`rgba(${L},0.30)`),he.addColorStop(.55,`rgba(${L},0.10)`),he.addColorStop(1,`rgba(${L},0)`),F.fillStyle=he,F.fillRect(0,0,256,256)}let W=F.createRadialGradient(128,128,8,128,128,52);W.addColorStop(0,"rgba(0,0,12,0.55)"),W.addColorStop(1,"rgba(0,0,12,0)"),F.fillStyle=W,F.fillRect(0,0,256,256),B.needsUpdate=!0}function j(L){U.remove(L),L.traverse(F=>{if(F.isInstancedMesh&&F.dispose(),F.geometry&&F.geometry.dispose(),F.material)for(let W of Array.isArray(F.material)?F.material:[F.material])W.map&&W.map.dispose(),W.dispose()})}let Z=null;function de(){Z&&j(Z),Z=new pn,u.build(Z,h),U.add(Z),N(),P||(w=document.createElement("canvas"),w.width=w.height=256,B=new Ii(w),te(),P=new ke(new on(3.4,3.4),new Ft({map:B,transparent:!0,depthWrite:!1})),P.rotation.x=-Math.PI/2,P.position.y=.012,U.add(P)),P.scale.setScalar(Math.max(.55,(h.R+1)/1.85)),ue&&(ue.visible=u.beamInt>0),qe&&(qe.visible=u.beamInt>0)}let _e=null,ue=null;function Re(){let L=h.topY+2.1,F=new Mt(Math.max(.3,h.mouthR+.25),In.clamp(h.R*2.4,1.5,3.2),L,40,1,!0);ue?(ue.geometry.dispose(),ue.geometry=F):(ue=new ke(F,_e),ue.frustumCulled=!1,U.add(ue)),ue.position.y=L/2+.05,ue.visible=u.beamInt>0}function Fe(){let L=S(u.beamColor);_e=new Dt({transparent:!0,depthWrite:!1,blending:Xn,side:Pt,uniforms:{uInt:{value:u.beamInt},uColor:{value:new E(L[0],L[1],L[2])}},vertexShader:Mh,fragmentShader:Sh})}Fe();let Ie=null,qe=null;function lt(){let F=new Float32Array(330),W=new Float32Array(110),he=new Float32Array(110);for(let Ce=0;Ce<110;Ce++){let xe=Math.sqrt(a())*2,Ve=a()*Math.PI*2;F[Ce*3]=Math.cos(Ve)*xe,F[Ce*3+1]=a()*4.6,F[Ce*3+2]=Math.sin(Ve)*xe,W[Ce]=a(),he[Ce]=.02+a()*.035}let fe=new gt;fe.setAttribute("position",new mt(F,3)),fe.setAttribute("aSeed",new mt(W,1)),fe.setAttribute("aSize",new mt(he,1));let ce=S(u.dustColor);Ie=new Dt({transparent:!0,depthWrite:!1,blending:Xn,uniforms:{uTime:{value:0},uScale:{value:600},uColor:{value:new E(ce[0],ce[1],ce[2])}},vertexShader:`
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
        }`}),qe=new tr(fe,Ie),qe.frustumCulled=!1,U.add(qe)}r||lt();let{BUCKETS:Ye,billGeo:Ae}=np(ar);function Ge(){let L=[],F=new en,W=new Nt,he=new Nt,fe=new Nt;fe.setFromEuler(new en(-Math.PI/2,0,0));let ce=Ct(9e3+[...h.key].reduce((It,xt)=>It+xt.charCodeAt(0),0)+(d?7:0)),Ce=d&&h.rIn(h.fillBottom+.05)>.32?ar.billRatio:0,xe=ar.coinR,Ve=h.fillBottom;for(;Ve<=h.fillTop;){let It=h.rIn(Ve),xt=Math.max(.02,It-.02-xe),un=It/xe,Ln=h.stage?.35:In.clamp((un-2.2)*.2,.03,.24),Gi=[];if(h.stage){let nn=Math.max(3,Math.floor(xt*xt/(xe*xe)*h.density)),$t=ce()*Math.PI*2;for(let Dn=0;Dn<nn;Dn++)Gi.push({rad:xt*Math.sqrt((Dn+.5)/nn)*(.94+ce()*.1),th:Dn*2.399963+$t+(ce()-.5)*.6})}else{let nn=[];for(let $t=xt;$t>xe*.55;$t-=xe*2.02)nn.push($t);(!nn.length||nn[nn.length-1]>=xe*2)&&nn.push(0),nn.reverse();for(let $t of nn){let Dn=$t<xe*1.02?1:Math.max(1,Math.floor(Math.PI/Math.asin(Math.min(1,xe/$t)))),Vi=ce()*Math.PI*2;for(let Bn=0;Bn<Dn;Bn++)Gi.push({rad:Math.min(xt,$t*(1+(ce()-.5)*.05)),th:Vi+(Bn+(ce()-.5)*.14)/Dn*Math.PI*2})}}for(let nn of Gi){let $t=nn.rad,Dn=nn.th,Vi=new Nt,Bn=ce()<Ce;Bn&&($t=Math.min($t,Math.max(.03,h.rIn(Ve)-.04-.27)));let fr=h.stage?.03:h.coinH,yp=new E(Math.cos(Dn)*$t,Ve+(ce()-.5)*fr,Math.sin(Dn)*$t);Bn?(W.setFromEuler(F.set(0,ce()*Math.PI*2,0)),he.setFromEuler(F.set((ce()-.5)*.5,0,(ce()-.5)*.5)),Vi.multiplyQuaternions(W,he).multiply(fe)):Vi.setFromEuler(F.set((ce()-.5)*2*Ln,ce()*Math.PI*2,(ce()-.5)*2*Ln));let xs;if(Bn){let Br=ce();xs=Br<.35?3:Br<.65?4:Br<.85?5:6}else{let Br=ce();xs=Br<.2?1:Br<.75?0:2}let Ea=Ye[xs];L.push({kind:Ea.kind,bucket:xs,pos:yp,quat:Vi,tint:Math.floor(ce()*Ea.tints.length),s:Bn?.93+ce()*.14:Ea.scale[0]+ce()*(Ea.scale[1]-Ea.scale[0]),slot:0})}let Ta=h.stage?1:(1.16+Ln)/1.42;Ve+=h.layerStep*Ta*(.94+ce()*.12)}let ot=[];if(h.kind==="jar"&&h.mouthR>.17){let It=Math.min(h.topY-.1,h.fillTop+.16);for(let xt=L.length-1;xt>=Math.floor(L.length*.86)&&ot.length<6;xt--){let un=L[xt];if(un.kind!=="bill")continue;ot.push(xt);let Ln=ce()*Math.PI*2,Gi=ce()*Math.min(.14,h.mouthR*.35);un.pos.set(Math.cos(Ln)*Gi,It+ce()*.16,Math.sin(Ln)*Gi),W.setFromEuler(F.set(0,ce()*Math.PI*2,0)),he.setFromEuler(F.set((ce()-.5)*.35,0,Math.PI/2+(ce()-.5)*.3)),un.quat.copy(W).multiply(he)}}if(h.target&&!Ce){let It=0;for(let xt of L)It+=Ye[xt.bucket].value;for(;L.length>1&&It-Ye[L[L.length-1].bucket].value>=h.target;)It-=Ye[L.pop().bucket].value;for(let xt=L.length-1;xt>=0&&It-h.target>=.5;xt--){let un=L[xt];if(un.kind!=="coin")continue;let Ln=Ye[un.bucket].value;Ln===2&&It-h.target>=1.5?(un.bucket=0,It-=1.5):Ln===.5&&(un.bucket=1,It-=.45)}}let yt=L.length,At=0;for(let It of L)At+=Ye[It.bucket].value;let St=(h.kind==="bucket"?h.rBot:h.R)+xe+.06,kt=Math.max(u.spillR?u.spillR(h):h.R+.34,St+.23),ei=-.02+h.coinH*.5+.004,ti=ei+Math.max(.28,Math.min(.9,h.topY*.3)),Or=ei,ys=0;for(;ys<At&&Or<ti;){let It=Math.max(St+.09,kt-(Or-ei)*.7),xt=.05+Math.min(.1,(It-St)*.1);for(let un=St;un<=It+.001;un+=xe*2.02){let Ln=Math.max(1,Math.floor(Math.PI/Math.asin(Math.min(1,xe/Math.max(un,xe*1.02))))),Gi=ce()*Math.PI*2;for(let Ta=0;Ta<Ln;Ta++){let nn=Gi+(Ta+(ce()-.5)*.14)/Ln*Math.PI*2,$t=un+(ce()-.5)*.02,Dn=new Nt().setFromEuler(F.set((ce()-.5)*2*xt,ce()*Math.PI*2,(ce()-.5)*2*xt)),Vi=ce(),Bn=Vi<.2?1:Vi<.75?0:2,fr=Ye[Bn];L.push({kind:"coin",bucket:Bn,out:!0,pos:new E(Math.cos(nn)*$t,Or+(ce()-.5)*h.coinH*.6,Math.sin(nn)*$t),quat:Dn,tint:Math.floor(ce()*fr.tints.length),s:fr.scale[0]+ce()*(fr.scale[1]-fr.scale[0]),slot:0}),ys+=fr.value}}Or+=h.layerStep*.86*(.94+ce()*.12)}let wl=Ye.map(()=>0),zh=Ye.map(()=>[0]);for(let It of L){It.slot=wl[It.bucket]++;for(let xt=0;xt<Ye.length;xt++)zh[xt].push(wl[xt])}return{items:L,bucketCounts:wl,prefs:zh,poked:ot,nIn:yt}}let Ue={items:[],bucketCounts:[],prefs:[],poked:[],nIn:0},rt=[],Ee=[],at=null;function $e(){for(let W of Ee){U.remove(W);let he=Array.isArray(W.material)?W.material:[W.material];for(let fe of he)fe.dispose();W.dispose()}at&&at.dispose(),at=new Mt(ar.coinR,ar.coinR,h.coinH,16),Ue=Ge(),rt=Ue.items,Ee=Ye.map((W,he)=>{let fe=Math.max(1,Ue.bucketCounts[he]),ce;if(W.kind==="coin"){let Ce=new tt({map:W.map,metalness:.82,roughness:.34,envMapIntensity:1.25}),xe=new tt({color:W.side,metalness:.85,roughness:.36,envMapIntensity:1.2});ce=new Gn(at,[xe,Ce,Ce],fe)}else ce=new Gn(Ae,new tt({map:W.map,metalness:0,roughness:.8,side:Pt,envMapIntensity:.4}),fe);return ce.instanceMatrix.setUsage($c),ce.frustumCulled=!1,U.add(ce),ce});let L=new Xe,F=new We;for(let W of rt){let he=Ee[W.bucket];L.setHex(Ye[W.bucket].tints[W.tint]),he.setColorAt(W.slot,L),F.compose(W.pos,W.quat,new E(W.s,W.s,W.s)),he.setMatrixAt(W.slot,F)}for(let W of Ee)W.instanceColor&&(W.instanceColor.needsUpdate=!0),W.count=0}let Et=96,vt=new gt,O=new Float32Array(Et*3),ut=new Float32Array(Et),wt=new Float32Array(Et);vt.setAttribute("position",new mt(O,3)),vt.setAttribute("aLife",new mt(ut,1)),vt.setAttribute("aSize",new mt(wt,1));let dt=new Dt({transparent:!0,depthWrite:!1,blending:Xn,uniforms:{uScale:{value:600}},vertexShader:`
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
      }`}),Yt=new tr(vt,dt);Yt.frustumCulled=!1,U.add(Yt);let mn=0,Zt=0;function Mn(L,F){let W=mn;mn=(mn+1)%Et,O[W*3]=L.x,O[W*3+1]=L.y+.05,O[W*3+2]=L.z,ut[W]=1,wt[W]=F!==void 0?F:.06+a()*.06,Zt++,vt.attributes.position.needsUpdate=!0}function Ni(L){if(Zt){Zt=0;for(let F=0;F<Et;F++)ut[F]>0&&(ut[F]=Math.max(0,ut[F]-L*2.6),ut[F]>0&&Zt++);vt.attributes.aLife.needsUpdate=!0}}let Jt=10,tn=new gt,Kn=new Float32Array(Jt*3),Ot=new Float32Array(Jt),Fi=new Float32Array(Jt),sr=new Float32Array(Jt);tn.setAttribute("position",new mt(Kn,3)),tn.setAttribute("aLife",new mt(Ot,1)),tn.setAttribute("aSize",new mt(Fi,1)),tn.setAttribute("aRot",new mt(sr,1));let or=new Dt({transparent:!0,depthWrite:!1,blending:Xn,uniforms:{uScale:{value:600}},vertexShader:`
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
      }`}),mi=new tr(tn,or);mi.frustumCulled=!1,U.add(mi);let Oi=0,On=0,gi=new E;function lr(L,F){let W=Oi;Oi=(Oi+1)%Jt,gi.copy(k.position).sub(L).normalize().multiplyScalar(.09),Kn[W*3]=L.x+gi.x,Kn[W*3+1]=L.y+.03+gi.y,Kn[W*3+2]=L.z+gi.z,Ot[W]=1,Fi[W]=F!==void 0?F:.26+a()*.2,sr[W]=a()*Math.PI,On++,tn.attributes.position.needsUpdate=!0,tn.attributes.aRot.needsUpdate=!0,tn.attributes.aSize.needsUpdate=!0}function I(L){if(On){On=0;for(let F=0;F<Jt;F++)Ot[F]>0&&(Ot[F]=Math.max(0,Ot[F]-L*1.15),Ot[F]>0&&On++);tn.attributes.aLife.needsUpdate=!0}}let H=160,oe=new gt,_=new Float32Array(H*3),A=new Float32Array(H),q=new Float32Array(H),re=new Float32Array(H*3),Y=new Float32Array(H*3);oe.setAttribute("position",new mt(_,3)),oe.setAttribute("aLife",new mt(A,1)),oe.setAttribute("aSize",new mt(q,1)),oe.setAttribute("aCol",new mt(re,3));let G=new Dt({transparent:!0,depthWrite:!1,blending:Er,uniforms:{uScale:{value:600}},vertexShader:`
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
      }`}),ee=new tr(oe,G);ee.frustumCulled=!1,U.add(ee);let ve=0,Se=0;function be(L,F=1){for(let W=0;W<L;W++){let he=Se;Se=(Se+1)%H,_[he*3]=(a()-.5)*.6,_[he*3+1]=h.topY+.15+a()*.2,_[he*3+2]=(a()-.5)*.6,Y[he*3]=(a()-.5)*3.6,Y[he*3+1]=2+a()*2.6,Y[he*3+2]=(a()-.5)*3.6,A[he]=1,q[he]=(.1+a()*.12)*F;let fe=o[W%o.length];re[he*3]=fe[0],re[he*3+1]=fe[1],re[he*3+2]=fe[2]}ve=Math.min(H,ve+L),oe.attributes.aCol.needsUpdate=!0}function Me(L){if(!ve)return;ve=0;let F=1-1.1*L;for(let W=0;W<H;W++)A[W]<=0||(A[W]=Math.max(0,A[W]-L*.22),A[W]>0&&ve++,Y[W*3+1]-=2.4*L,Y[W*3]*=F,Y[W*3+1]*=F,Y[W*3+2]*=F,_[W*3]+=Y[W*3]*L+Math.sin((1-A[W])*9+W)*L*.35,_[W*3+1]+=Y[W*3+1]*L,_[W*3+2]+=Y[W*3+2]*L);oe.attributes.position.needsUpdate=!0,oe.attributes.aLife.needsUpdate=!0}let ye=0,ge=0,Je=0,ct=.03,Ze=[],Pe=[],Le=new Set,_t=new We,Lt=new E,Qe=new E,He=new Nt;function Bt(L,F,W,he,fe,ce){Lt.set(F,W,he),Qe.setScalar(Math.max(1e-4,ce)),_t.compose(Lt,fe,Qe),Ee[L.bucket].setMatrixAt(L.slot,_t)}function vi(L){let F=rt[L];Bt(F,F.pos.x,F.pos.y,F.pos.z,F.quat,F.s)}function _i(){for(let L=0;L<Ee.length;L++)Ee[L].count=Ue.prefs[L][ye]}function $n(){return new Nt().setFromEuler(new en(a()*Math.PI*2,a()*Math.PI*2,a()*Math.PI*2))}let gn=0;function Bi(L){let F=rt[L],W;if(F.out){let ce=Math.atan2(F.pos.z,F.pos.x)+(a()-.5)*.5,Ce=h.R+.24+a()*.15;W=new E(Math.cos(ce)*Ce,h.topY+.25+a()*.35,Math.sin(ce)*Ce)}else{let ce=Math.max(.03,h.mouthR*.42),Ce=gn*2.39996,xe=Math.sqrt((gn%9+.5)/9)*ce;gn++,W=new E(Math.cos(Ce)*xe,h.topY+.2+a()*.32,Math.sin(Ce)*xe)}let he=Math.sqrt(2*Math.max(.15,W.y-F.pos.y)/ar.gravity),fe=new E(a()-.5,a()-.5,a()-.5).normalize();Ze.push({i:L,t:0,dur:he,from:W,q0:$n(),axis:fe,w:4+a()*7,sparked:!1}),Bt(F,W.x,W.y,W.z,He.copy(F.quat),F.s*.9)}function vn(L){L=In.clamp(L,0,200);let F=Ue.nIn,W=rt.length-F;return L<=100||!W?Math.round(F*Math.min(L,100)/100):F+Math.round(W*(L-100)/100)}function cr(L){let F=Ue.nIn,W=rt.length-F;return L<=F||!W?F?L/F*100:0:100+(L-F)/W*100}function ki(){m++;let L=Math.min(m,se)-1;N(L);let W=Be(Math.min(se,m))[L],he=le(je(W));T.add(he),b={jar:he,from:new E(0,0,0),to:new E(W.x,W.y,W.z),t:0,dur:r?.001:1.35},ge=0,ye=0,Ze.length=0,Pe.length=0,Le.clear(),Je=0,_i();for(let fe of Ee)fe.instanceMatrix.needsUpdate=!0;if(Fr.clear(),ba=!1,Nr=!1,c.blip(),t({type:"event",kind:"rolloverDone",jarPct:0}),v=Math.max(0,v-1),v>0)vs(200);else if(f>=0){let fe=f;f=-1,hr(vn(fe))}}function hr(L){ge=Math.max(0,Math.min(rt.length,L));for(let F=Pe.length-1;F>=0;F--)Pe[F].i<ge&&(vi(Pe[F].i),Pe.splice(F,1));for(let F of Array.from(Le))F<ge&&(Le.delete(F),vi(F));for(let F of Ee)F.instanceMatrix.needsUpdate=!0;if(ge>ye){let F=ge-ye,W=In.clamp(2.2+(h.liters||2)*.55,4.4,9),he=In.clamp(.4+F*.028,.7,W);ct=Math.max(.0015,he/F),Je=ct}else if(ge<ye){let F=new Set(Ze.map(ce=>ce.i)),W=new Set(Pe.map(ce=>ce.i)),he=Math.min(.022,1.4/Math.max(1,ye-ge)),fe=0;for(let ce=ye-1;ce>=ge;ce--)F.has(ce)||W.has(ce)||Le.has(ce)||(Pe.push({i:ce,t:-fe}),fe+=he)}}let ur=L=>L<=0?0:L>=1?1:L*L*(3-2*L),_l=.26;function st(L){let F=!1;if(ye<ge){for(Je+=L;Je>=ct&&ye<ge;)Je-=ct,Bi(ye++);_i(),F=!0}else Je=0;for(let he=Ze.length-1;he>=0;he--){let fe=Ze[he],ce=rt[fe.i];if(fe.t+=L,F=!0,fe.t<fe.dur){let Ce=fe.t/fe.dur,xe=Math.max(ce.pos.y,fe.from.y-.5*ar.gravity*fe.t*fe.t),Ve=ur(Math.min(1,Ce/.85)),ot=fe.from.x+(ce.pos.x-fe.from.x)*Ve,yt=fe.from.z+(ce.pos.z-fe.from.z)*Ve;if(!ce.out){let At=ce.kind==="coin"?.115:.27,Kt=Math.hypot(ot,yt),St=Math.max(.02,h.rIn(xe)-.03-At);if(Kt>St){let kt=St/Kt;ot*=kt,yt*=kt}}He.setFromAxisAngle(fe.axis,fe.w*fe.t).premultiply(fe.q0),He.slerp(ce.quat,ur((Ce-.5)/.45)),Bt(ce,ot,xe,yt,He,ce.s)}else{fe.sparked||(fe.sparked=!0,Mn(ce.pos),c.clink());let Ce=fe.t-fe.dur;if(Ce<_l){let xe=ce.pos.y+.04*Math.exp(-Ce*10)*Math.abs(Math.sin(Ce*24));Bt(ce,ce.pos.x,xe,ce.pos.z,ce.quat,ce.s)}else vi(fe.i),Ze.splice(he,1),fe.i>=ge&&Pe.push({i:fe.i,t:0})}}for(let he=Pe.length-1;he>=0;he--){let fe=Pe[he];if(fe.t+=L,fe.t<0)continue;F=!0;let ce=rt[fe.i],Ce=Math.min(1,fe.t/.38),xe=ce.pos.y+Ce*Ce*(h.topY*.3+.35),Ve=ce.pos.x,ot=ce.pos.z;if(!ce.out){let yt=(ce.kind==="coin"?.115:.27)*(1-Ce),At=Math.hypot(Ve,ot),Kt=Math.max(.02,h.rIn(Math.min(h.topY-.05,xe))-.02-yt);if(At>Kt){let St=Kt/At;Ve*=St,ot*=St}}Bt(ce,Ve,xe,ot,ce.quat,ce.s*(1-Ce)),Ce>=1&&(Pe.splice(he,1),Le.add(fe.i))}let W=!1;for(;ye>0&&Le.has(ye-1);)Le.delete(ye-1),ye--,W=!0;if(W&&(_i(),F=!0),F)for(let he of Ee)he.instanceMatrix.needsUpdate=!0;return F}let gs=0,cn=1.22,Sn=1,dr=8,yi=-10,zi=1,pt=new Map,_n=0,Qn=C.domElement;Qn.addEventListener("pointerdown",L=>{if(Qn.setPointerCapture(L.pointerId),pt.set(L.pointerId,{x:L.clientX,y:L.clientY}),pt.size===2){let[F,W]=[...pt.values()];_n=Math.hypot(F.x-W.x,F.y-W.y)}c.unlock()}),Qn.addEventListener("pointermove",L=>{let F=pt.get(L.pointerId);if(F&&(yi=En,pt.size===1&&(gs-=(L.clientX-F.x)*.005,cn=In.clamp(cn-(L.clientY-F.y)*.004,.92,1.42)),F.x=L.clientX,F.y=L.clientY,pt.size===2)){let[W,he]=[...pt.values()],fe=Math.hypot(W.x-he.x,W.y-he.y);_n>0&&(Sn=In.clamp(Sn*_n/fe,.5,1.5)),_n=fe}});let bn=L=>{pt.delete(L.pointerId),_n=0};Qn.addEventListener("pointerup",bn),Qn.addEventListener("pointercancel",bn),Qn.addEventListener("wheel",L=>{L.preventDefault(),yi=En,Sn=In.clamp(Sn*(1+L.deltaY*.0012),.5,1.5)},{passive:!1});function Tn(L){let F=L-yi>3&&pt.size===0;zi+=((F&&!r?1:0)-zi)*.02;let W=r?1:ur(Math.min(1,L/1.7)),he=gs-.7*(1-W)+Math.sin(L*.3)*.055*zi,fe=cn+Math.sin(L*.21)*.012*zi,ce=dr*Sn*(1+.45*(1-W));k.position.set(D.x+ce*Math.sin(fe)*Math.sin(he),D.y+ce*Math.cos(fe),D.z+ce*Math.sin(fe)*Math.cos(he)),k.lookAt(D),Q.position.set(Math.sin(he+.55)*4,5.5,Math.cos(he+.55)*4),$.position.set(Math.sin(he+Math.PI-.5)*4,3.5,Math.cos(he+Math.PI-.5)*4)}function hn(L){return L!=="low"}let pr=n.quality||"high",Ma=hn(pr),Sa=ip(C);function hp(){if(!Ma){C.setRenderTarget(null),C.render(U,k);return}Sa.render(U,k)}function yl(){let L=e.clientWidth,F=e.clientHeight;if(!L||!F)return;C.setSize(L,F),k.aspect=L/F,k.fov=L<F*.75?42:36,k.updateProjectionMatrix();let W=F*C.getPixelRatio()*.5/Math.tan(k.fov*Math.PI/360);dt.uniforms.uScale.value=W,or.uniforms.uScale.value=W,G.uniforms.uScale.value=W,Ie&&(Ie.uniforms.uScale.value=W);let he=p.top+6,fe=p.bottom+24,ce=Math.max(.3,(F-he-fe)/F),Ce=Math.min(14,h.camSpan/ce);dr=Ce/(2*Math.tan(k.fov*Math.PI/360));let xe=(he+(F-he-fe)/2)/F;D.y=h.centerY+(xe-.5)*Ce;let Ve=h.R*2.1+.4,ot=Math.tan(k.fov*Math.PI/360)*k.aspect*dr;ot<Ve&&(dr*=Ve/ot);let yt=p.right||0,At=p.left||0,Kt=(At+(L-At-yt)/2)/L;k.projectionMatrix.elements[8]=2*(.5-Kt),Sa.resize()}addEventListener("resize",yl);let En=0,xl=performance.now(),Ml=1/60,Sl=0,Dh=.5,yn=null,bl=0,Uh=6,ba=!1,Nr=!1,Tl=-1,Hi=-1,Nh=[25,50,75,125,150,175],Fr=new Set,Fh=new en;function up(){let L=0;for(let F of Pe)F.t>=0&&L++;return Math.max(0,ye-Ze.length-L-Le.size)}let Oh=()=>{let L=performance.now(),F=Math.min(.05,(L-xl)/1e3);xl=L,En+=F,st(F),Ni(F),I(F),Me(F),Ie&&(Ie.uniforms.uTime.value=En);let W=up(),he=cr(W),fe=Math.max(0,Math.min(1,(he-75)/25)),ce=Tl>En?.14*Math.min(1,(Tl-En)/2):0;if(_e.uniforms.uInt.value=u.beamInt+fe*.08+ce,Sl+=F,Sl>Dh&&!r&&(Sl=0,Dh=(.25+a()*.6)*(1-.62*fe),W>8)){let xe=W-Ue.nIn,Ve=xe>5&&a()<.35?Ue.nIn+Math.floor(a()*xe):Math.floor(a()*W);a()<.6?lr(rt[Ve].pos):Mn(rt[Ve].pos,.045+a()*.05)}if(!r)for(let xe of Ue.poked){if(xe>=ye||Le.has(xe))continue;let Ve=!1;for(let yt of Ze)if(yt.i===xe){Ve=!0;break}if(!Ve){for(let yt of Pe)if(yt.i===xe){Ve=!0;break}}if(Ve)continue;let ot=rt[xe];He.setFromEuler(Fh.set(Math.sin(En*1.1+xe)*.05,0,Math.sin(En*.8+xe*2.1)*.06)),He.multiply(ot.quat),Bt(ot,ot.pos.x,ot.pos.y,ot.pos.z,He,ot.s),Ee[ot.bucket].instanceMatrix.needsUpdate=!0}let Ce=Ze.length===0&&Pe.length===0;if(!r&&Ce&&W>Ue.nIn+8&&(bl+=F,!yn&&bl>Uh)){bl=0,Uh=3+a()*5;let xe=W-Ue.nIn;yn={i:Ue.nIn+Math.min(xe-1,Math.floor(xe*(.55+a()*.45))),t:0,dur:.5,ax:a()-.5,az:a()-.5}}if(yn){let xe=rt[yn.i];if(!Ce||yn.i>=Math.min(ge,ye))vi(yn.i),Ee[xe.bucket].instanceMatrix.needsUpdate=!0,yn=null;else{yn.t+=F;let Ve=Math.min(1,yn.t/yn.dur),ot=Math.sin(Math.PI*Ve);He.setFromEuler(Fh.set(yn.ax*.34*ot,0,yn.az*.34*ot)),He.multiply(xe.quat),Bt(xe,xe.pos.x,xe.pos.y+ot*.016,xe.pos.z,He,xe.s),Ee[xe.bucket].instanceMatrix.needsUpdate=!0,Ve>=1&&(vi(yn.i),lr(xe.pos,.24),a()<.4&&c.clink(),yn=null)}}for(let xe of Nh)he>=xe&&he<(xe<100?99.9:199.9)&&!Fr.has(xe)?(Fr.add(xe),r||be(45,.7),c.blip(),t({type:"event",kind:"milestone",jarPct:xe/g()})):he<xe-8&&Fr.delete(xe);if(W>=Ue.nIn&&Ue.nIn>0&&!ba?(ba=!0,r||be(H),c.chime()):W<Ue.nIn*.95&&(ba=!1),W===rt.length&&rt.length>Ue.nIn&&v>0&&!Nr?(Nr=!0,r||be(H),c.chime(),t({type:"event",kind:"vesselFull",jarPct:1}),Hi=En+(r?1:2.3)):he<190&&(Nr=!1,v===0&&(Hi=-1)),Hi>0&&En>=Hi&&(Hi=-1,ki()),b){b.t+=F;let xe=Math.min(1,b.t/b.dur),Ve=ur(xe);b.jar.position.lerpVectors(b.from,b.to,Ve),b.jar.position.y+=Math.sin(Math.PI*Ve)*(1.1+h.topY*.18),b.jar.rotation.y=Ve*2.2,xe>=1&&(Mn(Lt.set(b.to.x,b.to.y+h.topY*.7,b.to.z),.09),b=null,c.clink(),N())}Tn(En),hp(),Ml+=(F-Ml)*.05};function vs(L){L=In.clamp(Math.round(L||0),0,200),ge=vn(L),ye=ge,_i();for(let F of Ee)F.instanceMatrix.needsUpdate=!0;ba=ge>=Ue.nIn&&ge>0,Nr=ge===rt.length&&rt.length>Ue.nIn,Hi=Nr&&v>0?En+2.5:-1,Fr.clear();for(let F of Nh)L>=F&&Fr.add(F)}function Bh(){if(v>0){m+=v,v=0;let L=f>=0?f:0;return f=-1,Hi=-1,L}return null}function kh(){return rt.length?Math.round(cr(ge)):0}function El(L,F={}){let W=fl.find(Ce=>Ce.key===L);if(!W)return;let he=Bh(),ce=(F.pct!==void 0?F.pct:he!==null?he:kh())/g();if(l=W,h=wh(W),Ze.length=0,Pe.length=0,Le.clear(),ye=0,ge=0,Je=0,Te(),de(),Re(),qe){let Ce=Math.max(.5,h.R/.84);qe.scale.set(Ce,Math.max(.45,(h.topY+1.3)/4.8),Ce)}$e(),yl(),vs(ce*g())}function dp(L){let F=pl.find(fe=>fe.key===L);if(!F)return;let W=Bh(),he=W!==null?W:kh();u=F,Ze.length=0,Pe.length=0,Le.clear(),ye=0,ge=0,Je=0,Te(),de(),$e(),me(),vs(he)}let _s=!1;function pp(L){c.tada(),r||be((+L.deltaPct||0)>=.1?70:30,.7);let F=y(L.jarPctAfter),W=Math.max(0,Math.floor(L.rollovers||0));W>0?(v+=W,f=F,hr(rt.length)):v>0?f=F:hr(vn(F))}function fp(L,F){v=0,f=-1,Hi=-1,m=Math.max(0,Math.floor(L.bankedJars||0)),N();let W=y(L.jarPct);F?vs(W):hr(vn(W))}function mp(L){if(L.insets&&(p={top:0,bottom:0,...L.insets},yl()),L.theme!==void 0){let F=rr.find(W=>W.key===L.theme);F&&x(F)}L.sound!==void 0&&c.setCoins(!!L.sound),L.tipSound!==void 0&&c.setFanfare(!!L.tipSound),L.quality!==void 0&&(pr=L.quality,Ma=hn(pr)),L.notes!==void 0&&!!L.notes!==d&&(d=!!L.notes,El(l.key)),L.vessel!==void 0&&L.vessel!==l.key&&El(L.vessel),L.scene!==void 0&&L.scene!==u.key&&dp(L.scene)}function gp(L){L=!!L,L!==_s&&(_s=L,_s?C.setAnimationLoop(null):(xl=performance.now(),C.setAnimationLoop(Oh)))}function vp(){r||be(H),c.chime(),Tl=En+2}let _p=y(i.state&&i.state.jarPct);return El(l.key,{pct:_p}),C.setAnimationLoop(Oh),i.ready(),{applyTip:pp,syncState:fp,setConfig:mp,setPaused:gp,celebrate:vp,jarPct:()=>In.clamp(cr(ge)/g(),0,1),perf:()=>({fps:_s?0:Math.round(1/Ml),quality:Ma?"high":"low"})}}var De={jarW:.54,wall:.022,bodyTop:.78,shoulderEnd:.88,neckTop:.965,coinR:.036,fillTop:.82,billRatio:.12,edgeRatio:.08,gravity:20,dprMax:2},Ph={copper:{base:"#c07a45",dark:"#8a4f24",lite:"#e6a670",ink:"rgba(74,40,14,0.8)"},gold:{base:"#d9a94e",dark:"#997026",lite:"#f2d183",ink:"rgba(90,62,16,0.8)"},silver:{base:"#cdd2d7",dark:"#868f98",lite:"#f0f3f6",ink:"rgba(62,70,78,0.8)"}},Jm=[{numeral:"5",ring:"copper",center:null,scale:.82},{numeral:"50",ring:"gold",center:null,scale:.94},{numeral:"1",ring:"gold",center:"silver",scale:.92},{numeral:"2",ring:"silver",center:"gold",scale:1}],Km=["copper","gold","silver"],ap=[{n:"5",bg:"#bcc0c5",dk:"#565b61",band:"#dfe2e6"},{n:"10",bg:"#d89b94",dk:"#8a4a44",band:"#eecfcb"},{n:"20",bg:"#92aed6",dk:"#40608c",band:"#d3e0f0"},{n:"50",bg:"#e0a95e",dk:"#8f6222",band:"#f2ddb4"}];function sp(i){let{host:e,emit:t}=i,n=i.config||{},r=!!i.reduced,a=Ct(20260703),s=rr.find(I=>I.key===n.theme)||rr[0];_a(s);let o=ll();o.setCoins(!!n.sound),o.setFanfare(!!n.tipSound);let c=n.notes===void 0?!0:!!n.notes,l={top:0,bottom:0,...n.insets||{}},h=Math.max(0,Math.floor(i.state&&i.state.bankedJars||0)),u=[],d=0,p=-1,m=-1,v=De.jarW/2-De.wall,f=v*.66,g=.055;function y(I){let H=De.wall;if(I<H+g){let A=(H+g-I)/g;return v-g*(1-Math.sqrt(Math.max(0,1-A*A)))}if(I<=De.bodyTop)return v;if(I>=De.shoulderEnd)return f;let oe=(I-De.bodyTop)/(De.shoulderEnd-De.bodyTop),_=oe*oe*(3-2*oe);return v+(f-v)*_}function x(){let I=[],H=De.coinR,oe=c?De.billRatio:0,_=Ct(20260703+(c?0:5)),A=De.wall+H*1.05,q=0;for(;A<De.fillTop;){let ee=y(A+H*.4)-H*1.05,ve=H*1.58,Se=Math.max(1,Math.floor(ee*2/ve)+1),be=q%2*H*.8-H*.4;for(let Me=0;Me<Se;Me++){let ge=(Me%2===1?1:-1)*Math.ceil(Me/2)*ve+be+(_()-.5)*H*.45;ge=Math.max(-ee,Math.min(ee,ge));let Je=A+(_()-.5)*H*.35,ct=_(),Ze=ct<oe?"bill":ct<oe+De.edgeRatio?"edge":"coin";if(Ze==="bill"){let Le=Math.max(0,ee-H*1.5);ge=Math.max(-Le,Math.min(Le,ge))}let Pe;if(Ze==="bill"){let Le=_();Pe=Le<.35?0:Le<.65?1:Le<.85?2:3}else if(Ze==="edge"){let Le=_();Pe=Le<.25?0:Le<.7?1:2}else{let Le=_();Pe=Le<.15?0:Le<.45?1:Le<.72?3:2}I.push({type:Ze,v:Pe,x:ge,y:Je,rot:Ze==="coin"?_()*Math.PI*2:Ze==="edge"?(_()-.5)*.7:(_()-.5)*.55,s:.94+_()*.12})}A+=H*1.28*(.95+_()*.1),q++}if(c)for(let ee=0;ee<4;ee++)I.push({type:"billup",x:(_()-.5)*f*1.1,y:De.neckTop-.065+_()*.04,rot:(_()-.5)*.35,v:Math.floor(_()*ap.length),s:.95+_()*.1});let re=I.length,Y=De.jarW/2+.012,G=.46;for(let ee=0;ee<12;ee++){let ve=De.coinR*.62+ee*De.coinR*1.12,Se=Y+De.coinR*.7+(ee>0?De.coinR*.12:0),be=Y+G-ee*De.coinR*1.5;if(be-Se<De.coinR*1.2)break;let Me=De.coinR*1.55,ye=Math.max(1,Math.floor((be-Se)/Me));for(let ge=0;ge<ye;ge++)for(let Je of[-1,1]){let ct=ve+(_()-.5)*De.coinR*.3,Ze=Se+ge*Me+(_()-.5)*De.coinR*.4;if(c&&_()<.22&&be-Se>De.coinR*2.2){Ze=Math.max(Se+De.coinR*1.6,Math.min(be-De.coinR*.4,Ze));let Pe=_();I.push({type:"bill",out:!0,x:Je*Ze,y:ct,v:Pe<.35?0:Pe<.65?1:Pe<.85?2:3,rot:Je*(.06+_()*.24),s:.94+_()*.12})}else{let Pe=_();I.push({type:"coin",out:!0,x:Je*Ze,y:ct,v:Pe<.15?0:Pe<.45?1:Pe<.72?3:2,rot:_()*Math.PI*2,s:.94+_()*.12})}}}return{items:I,nIn:re}}let S=x(),R=S.items;function C(I){I=Math.min(200,Math.max(0,I));let H=S.nIn,oe=R.length-H;return I<=100||!oe?Math.round(H*Math.min(I,100)/100):H+Math.round(oe*(I-100)/100)}function U(I){let H=S.nIn,oe=R.length-H;return I<=H||!oe?H?I/H*100:0:100+(I-H)/oe*100}let k=document.createElement("canvas");e.appendChild(k),k.addEventListener("pointerdown",()=>o.unlock());let D=k.getContext("2d"),J=document.createElement("canvas"),K=document.createElement("canvas"),V=document.createElement("canvas"),ae=document.createElement("canvas"),X=0,Q=0,$=1,me=0,ie=0,Te=0,ze=null,Ne=null,Oe=null,le=I=>ie+I*me,se=I=>Te-I*me,ne=I=>I*me;function Be(I,H,oe,_,A,q){I.beginPath(),I.moveTo(H+q,oe),I.arcTo(H+_,oe,H+_,oe+A,q),I.arcTo(H+_,oe+A,H,oe+A,q),I.arcTo(H,oe+A,H,oe,q),I.arcTo(H,oe,H+_,oe,q),I.closePath()}function je(I,H,oe){let _=document.createElement("canvas");_.width=Math.max(2,Math.ceil(I*$)),_.height=Math.max(2,Math.ceil(H*$));let A=_.getContext("2d");return A.scale($,$),oe(A,I,H),{c:_,w:I,h:H}}function T(){let I=ne(De.coinR),H=Jm.map(Y=>{let G=I*Y.scale;return je(G*2+4,G*2+4,(ee,ve,Se)=>{let be=ve/2,Me=Se/2,ye=Ph[Y.ring],ge=ee.createRadialGradient(be-G*.25,Me-G*.3,G*.1,be,Me,G*1.02);ge.addColorStop(0,ye.lite),ge.addColorStop(.38,ye.base),ge.addColorStop(.85,ye.base),ge.addColorStop(1,ye.dark),ee.fillStyle=ge,ee.beginPath(),ee.arc(be,Me,G,0,7),ee.fill(),ee.strokeStyle=ye.dark,ee.globalAlpha=.55,ee.lineWidth=Math.max(1,G*.06),ee.beginPath(),ee.arc(be,Me,G*.95,0,7),ee.stroke(),ee.globalAlpha=1;let Je=ye.ink;if(Y.center){let Pe=Ph[Y.center];ge=ee.createRadialGradient(be-G*.14,Me-G*.18,G*.05,be,Me,G*.6),ge.addColorStop(0,Pe.lite),ge.addColorStop(.4,Pe.base),ge.addColorStop(.85,Pe.base),ge.addColorStop(1,Pe.dark),ee.fillStyle=ge,ee.beginPath(),ee.arc(be,Me,G*.56,0,7),ee.fill(),ee.strokeStyle=Pe.dark,ee.globalAlpha=.5,ee.lineWidth=Math.max(1,G*.045),ee.beginPath(),ee.arc(be,Me,G*.56,0,7),ee.stroke(),ee.globalAlpha=1,Je=Pe.ink}ee.fillStyle=ye.dark,ee.globalAlpha=.45;for(let Pe=0;Pe<12;Pe++){let Le=Pe/12*Math.PI*2;ee.beginPath(),ee.arc(be+Math.cos(Le)*G*.77,Me+Math.sin(Le)*G*.77,G*.05,0,7),ee.fill()}ee.globalAlpha=1;let ct=G*(Y.numeral.length>1?.62:.88);ee.font=`800 ${ct}px Georgia, serif`,ee.textAlign="center",ee.textBaseline="middle",ee.fillStyle="rgba(255,255,255,0.4)",ee.fillText(Y.numeral,be+G*.03,Me+G*.085),ee.fillStyle=Je,ee.fillText(Y.numeral,be,Me+G*.04);let Ze=ee.createLinearGradient(be-G,Me-G,be+G*.6,Me+G*.6);Ze.addColorStop(0,"rgba(255,255,255,0.2)"),Ze.addColorStop(.45,"rgba(255,255,255,0)"),ee.fillStyle=Ze,ee.beginPath(),ee.arc(be,Me,G*.98,0,7),ee.fill()})}),oe=Km.map(Y=>{let G=Ph[Y];return je(I*2+4,I*.7+4,(ee,ve,Se)=>{let be=I*1.9,Me=I*.34,ye=(ve-be)/2,ge=(Se-Me)/2,Je=ee.createLinearGradient(0,ge,0,ge+Me);Je.addColorStop(0,G.lite),Je.addColorStop(.45,G.base),Je.addColorStop(1,G.dark),ee.fillStyle=Je,Be(ee,ye,ge,be,Me,Me*.35),ee.fill(),ee.strokeStyle="rgba(0,0,0,0.28)",ee.lineWidth=Math.max(1,Me*.06),ee.strokeRect(ye+Me*.2,ge+Me*.18,be-Me*.4,Me*.64)})}),_=I*4.6,A=I*2.4,q=ap.map(Y=>je(_+4,A+4,G=>{G.fillStyle=Y.bg,Be(G,2,2,_,A,I*.16),G.fill(),G.fillStyle=Y.band,G.fillRect(2+_*.6,2+A*.06,_*.22,A*.88),G.strokeStyle=Y.dk,G.globalAlpha=.55,G.lineWidth=Math.max(1,I*.05),Be(G,2+_*.03,2+A*.06,_*.94,A*.88,I*.12),G.stroke(),G.globalAlpha=.5,G.lineWidth=Math.max(1,I*.07),G.beginPath(),G.moveTo(2+_*.16,2+A*.8),G.lineTo(2+_*.16,2+A*.46),G.arc(2+_*.27,2+A*.46,_*.11,Math.PI,0),G.lineTo(2+_*.38,2+A*.8),G.stroke(),G.globalAlpha=1,G.fillStyle=Y.dk,G.textAlign="center",G.textBaseline="middle",G.font=`900 ${Math.max(8,A*.4)}px Georgia, serif`,G.fillText(Y.n,2+_*.88,2+A*.7),G.font=`900 ${Math.max(6,A*.2)}px Georgia, serif`,G.fillText(Y.n,2+_*.1,2+A*.18),G.fillStyle="rgba(0,0,0,0.07)",G.beginPath(),G.moveTo(2+_*.48,2),G.lineTo(2+_*.55,2),G.lineTo(2+_*.5,2+A),G.lineTo(2+_*.44,2+A),G.closePath(),G.fill()})),re=je(I*3,I*3,(Y,G,ee)=>{let ve=Y.createRadialGradient(G/2,ee/2,I*.2,G/2,ee/2,I*1.45);ve.addColorStop(0,"rgba(26,17,10,0.5)"),ve.addColorStop(1,"rgba(26,17,10,0)"),Y.fillStyle=ve,Y.fillRect(0,0,G,ee)});return{coin:H,edge:oe,bill:q,halo:re}}function b(I){return I.type==="coin"?Oe.coin[I.v]:I.type==="edge"?Oe.edge[I.v]:Oe.bill[I.v]}function z(I,H,oe,_,A,q,re,Y){let G=b(H);I.save(),I.globalAlpha=Y,I.translate(oe,_),I.rotate(H.type==="billup"?A+Math.PI/2:A),I.scale(q*H.s,re*H.s),I.drawImage(G.c,-G.w/2,-G.h/2,G.w,G.h),I.restore()}function N(I){let H=new Path2D,oe=se(De.wall),_=ne(g),A=I?0:se(De.neckTop);return H.moveTo(le(-f),A),H.lineTo(le(-f),se(De.shoulderEnd)),H.quadraticCurveTo(le(-v*.98),se((De.bodyTop+De.shoulderEnd)/2),le(-v),se(De.bodyTop)),H.lineTo(le(-v),oe-_),H.quadraticCurveTo(le(-v),oe,le(-v)+_,oe),H.lineTo(le(v)-_,oe),H.quadraticCurveTo(le(v),oe,le(v),oe-_),H.lineTo(le(v),se(De.bodyTop)),H.quadraticCurveTo(le(v*.98),se((De.bodyTop+De.shoulderEnd)/2),le(f),se(De.shoulderEnd)),H.lineTo(le(f),A),H.closePath(),H}function M(I){let H=ne(De.wall),oe=Te,_=ne(g+De.wall),A=ne(v)+H,q=ne(f)+H,re=ne(.012);I.beginPath(),I.moveTo(ie-q-re,se(1)),I.lineTo(ie-q,se(De.neckTop)),I.lineTo(ie-q,se(De.shoulderEnd)),I.quadraticCurveTo(ie-A*.99,se((De.bodyTop+De.shoulderEnd)/2),ie-A,se(De.bodyTop)),I.lineTo(ie-A,oe-_),I.quadraticCurveTo(ie-A,oe,ie-A+_,oe),I.lineTo(ie+A-_,oe),I.quadraticCurveTo(ie+A,oe,ie+A,oe-_),I.lineTo(ie+A,se(De.bodyTop)),I.quadraticCurveTo(ie+A*.99,se((De.bodyTop+De.shoulderEnd)/2),ie+q,se(De.shoulderEnd)),I.lineTo(ie+q,se(De.neckTop)),I.lineTo(ie+q+re,se(1))}function w(){let I=V.getContext("2d");I.setTransform($,0,0,$,0,0),I.clearRect(0,0,X,Q);let H=I.createLinearGradient(0,0,0,Te);H.addColorStop(0,`rgba(${s.beam},0.13)`),H.addColorStop(.75,`rgba(${s.beam},0.05)`),H.addColorStop(1,`rgba(${s.beam},0)`),I.fillStyle=H,I.beginPath(),I.moveTo(ie-ne(f)*1.6,0),I.lineTo(ie+ne(f)*1.6,0),I.lineTo(ie+ne(v)*1.8,Te+ne(.03)),I.lineTo(ie-ne(v)*1.8,Te+ne(.03)),I.closePath(),I.fill(),I.save(),I.translate(ie,Te+ne(.012)),I.scale(1,.18);let oe=I.createRadialGradient(0,0,ne(.05),0,0,ne(.56));oe.addColorStop(0,`rgba(${s.beam},0.22)`),oe.addColorStop(1,`rgba(${s.beam},0)`),I.fillStyle=oe,I.beginPath(),I.arc(0,0,ne(.56),0,7),I.fill(),I.restore(),I.save(),I.translate(ie,Te+ne(.012)),I.scale(1,.16);let _=I.createRadialGradient(0,0,ne(.02),0,0,ne(.36));_.addColorStop(0,"rgba(0,0,0,0.45)"),_.addColorStop(1,"rgba(0,0,0,0)"),I.fillStyle=_,I.beginPath(),I.arc(0,0,ne(.36),0,7),I.fill(),I.restore(),I.save(),I.clip(Ne);let A=I.createLinearGradient(0,se(1),0,Te);A.addColorStop(0,"rgba(175,205,240,0.12)"),A.addColorStop(.7,"rgba(150,180,220,0.06)"),A.addColorStop(1,"rgba(120,150,200,0.10)"),I.fillStyle=A,I.fillRect(0,0,X,Q);let q=I.createLinearGradient(0,se(De.wall+.06),0,se(De.wall));q.addColorStop(0,"rgba(10,15,40,0)"),q.addColorStop(1,"rgba(10,15,40,0.30)"),I.fillStyle=q,I.fillRect(0,se(De.wall+.06),X,ne(.06)),I.restore()}function B(){let I=ae.getContext("2d");I.setTransform($,0,0,$,0,0),I.clearRect(0,0,X,Q),M(I),I.strokeStyle="rgba(205,232,255,0.55)",I.lineWidth=Math.max(1.5,ne(.007)),I.stroke(),I.strokeStyle="rgba(255,255,255,0.10)",I.lineWidth=Math.max(1,ne(.004)),I.stroke(Ne);let H=I.createLinearGradient(0,se(.7),0,se(.08));H.addColorStop(0,"rgba(255,255,255,0.16)"),H.addColorStop(1,"rgba(255,255,255,0.02)"),I.fillStyle=H,Be(I,le(-v*.72),se(.7),ne(.055),ne(.62),ne(.027)),I.fill(),H=I.createLinearGradient(0,se(.62),0,se(.16)),H.addColorStop(0,"rgba(255,255,255,0.09)"),H.addColorStop(1,"rgba(255,255,255,0.01)"),I.fillStyle=H,Be(I,le(v*.66),se(.62),ne(.028),ne(.46),ne(.014)),I.fill(),I.strokeStyle="rgba(255,255,255,0.14)",I.lineWidth=ne(.016),I.beginPath(),I.moveTo(le(-v*.9),se(De.bodyTop+.01)),I.quadraticCurveTo(le(-v*.8),se(De.shoulderEnd-.005),le(-f*1.15),se(De.shoulderEnd+.015)),I.stroke();let oe=ne(De.wall);I.fillStyle="rgba(255,255,255,0.07)",I.strokeStyle="rgba(215,240,255,0.6)",I.lineWidth=Math.max(1,ne(.005)),Be(I,ie-ne(f)-oe*1.5,se(1),(ne(f)+oe*1.5)*2,ne(.03),ne(.008)),I.fill(),I.stroke(),I.strokeStyle="rgba(215,240,255,0.35)",I.beginPath(),I.ellipse(ie,se(.995),ne(f)*.92,ne(.012),0,0,Math.PI,!1),I.stroke();let _=I.createRadialGradient(X/2,Q*.42,Math.min(X,Q)*.35,X/2,Q*.5,Math.max(X,Q)*.75);_.addColorStop(0,"rgba(4,6,20,0)"),_.addColorStop(1,"rgba(2,3,12,0.42)"),I.fillStyle=_,I.fillRect(0,0,X,Q)}let P=new Set,te=0,j=[],Z=[],de=[],_e=[],ue=0,Re=.03;function Fe(I){let H=R[I],oe=(H.out?K:J).getContext("2d");oe.setTransform($,0,0,$,0,0);let _=b(H),A=le(H.x),q=se(H.y);oe.drawImage(Oe.halo.c,A-_.w*.72,q-_.h*.72,_.w*1.44,_.h*1.44),z(oe,H,A,q,H.rot,1,1,1)}function Ie(){if(Oe){for(let I of[J,K]){let H=I.getContext("2d");H.setTransform($,0,0,$,0,0),H.clearRect(0,0,X,Q)}[...P].sort((I,H)=>I-H).forEach(Fe)}}function qe(I){te=Math.max(0,Math.min(R.length,I)),j.length=0;let H=[...P].filter(_=>_>=te).sort((_,A)=>A-_);if(H.length){for(let _=0;_<H.length;_++)de.push({i:H[_],t:-_*.02}),P.delete(H[_]);Ie()}let oe=new Set(Z.map(_=>_.i));for(let _=0;_<te;_++)!P.has(_)&&!oe.has(_)&&j.push(_);if(j.length){let _=Math.min(4.2,Math.max(.7,.4+j.length*.055));Re=Math.max(.02,_/j.length),ue=Re}Jt()}function lt(){let I=j.shift(),H=R[I],oe=!!H.out,_=(oe?1.04:1.1)+a()*.12,A=Math.max(.02,f-De.coinR*1.2);Z.push({i:I,t:0,dur:Math.sqrt(2*Math.max(.15,_-H.y)/De.gravity),fromX:oe?H.x+(a()-.5)*.05:(a()-.5)*2*A,fromY:_,spin:(a()-.5)*(oe?7:9),rot0:a()*Math.PI*2})}function Ye(){let I=ne(.06),H=ie-ne(De.jarW/2)-I,oe=se(1.03)-I,_=(ne(De.jarW/2)+I)*2,A=Te+ne(.02)-oe,q=document.createElement("canvas");q.width=Math.max(2,Math.ceil(_*$)),q.height=Math.max(2,Math.ceil(A*$));let re=q.getContext("2d");return re.drawImage(J,H*$,oe*$,_*$,A*$,0,0,q.width,q.height),re.drawImage(ae,H*$,oe*$,_*$,A*$,0,0,q.width,q.height),{c:q,w:_,h:A}}function Ae(){if(!Oe)return;let I=Math.min(4,h);if(u.length!==I&&(u.length=0,I>0)){let H=J.getContext("2d");H.setTransform($,0,0,$,0,0),H.clearRect(0,0,X,Q);for(let _=0;_<S.nIn;_++)Fe(_);let oe=Ye();for(let _=0;_<I;_++){let A=h-I+_;u.push({...oe,k:A%4,t:1})}Ie()}}function Ge(){let I=Ye();if(h++,u.length>=4&&u.shift(),u.push({...I,k:(h-1)%4,t:0}),te=0,j.length=0,Z.length=0,de.length=0,P.clear(),Ie(),Zt.clear(),dt=!1,Yt=!1,o.blip(),t({type:"event",kind:"rolloverDone",jarPct:0}),d=Math.max(0,d-1),d>0)Ot(200);else if(p>=0){let H=p;p=-1,qe(C(H))}Jt()}function Ue(I=90){if(r)return;let H=s.confetti;for(let oe=0;oe<I;oe++){let _=-Math.PI/2+(a()-.5)*1.6,A=ne(.55)*(.5+a());_e.push({x:le((a()-.5)*f*1.6),y:se(De.neckTop)+(a()-.5)*ne(.04),vx:Math.cos(_)*A,vy:Math.sin(_)*A,life:1.5+a()*.5,decay:.32,gravMul:.4,rot:a()*Math.PI,spin:(a()-.5)*10,size:ne(.009)+a()*ne(.011),color:H[oe%H.length]})}Jt()}function rt(I,H,oe=4){if(!r)for(let _=0;_<oe&&_e.length<240;_++){let A=-Math.PI/2+(a()-.5)*2.2,q=ne(.25)*(.4+a()*.8);_e.push({x:I,y:H,vx:Math.cos(A)*q,vy:Math.sin(A)*q,life:1,rot:a()*Math.PI,size:ne(.008)+a()*ne(.008)})}}let Ee=.24;function at(I){let H=!1;if(j.length){for(ue+=I;ue>=Re&&j.length;)ue-=Re,lt();H=!0}for(let _=Z.length-1;_>=0;_--){let A=Z[_];if(A.t+=I,H=!0,A.t>=A.dur+Ee)if(Z.splice(_,1),A.i>=te)de.push({i:A.i,t:0});else{P.add(A.i),Fe(A.i),o.clink();let q=R[A.i],re=Math.max(0,Math.min(1,(U(P.size)-75)/25));rt(le(q.x),se(q.y),4+Math.round(re*4))}}for(let _=de.length-1;_>=0;_--)de[_].t+=I,H=!0,de[_].t>.45&&de.splice(_,1);for(let _ of u)_.t<.9&&(_.t+=I,H=!0);let oe=ne(2.2);for(let _=_e.length-1;_>=0;_--){let A=_e[_];if(A.life-=I*(A.decay!==void 0?A.decay:2.4),H=!0,A.life<=0){_e.splice(_,1);continue}A.vy+=oe*(A.gravMul!==void 0?A.gravMul:1)*I,A.x+=A.vx*I,A.y+=A.vy*I,A.rot+=I*(A.spin!==void 0?A.spin:6)}return H}function $e(I){for(let H of Z){let oe=R[H.i];if(!!oe.out!==I)continue;let _,A,q,re=1,Y=1;if(H.t<H.dur){let G=Math.min(1,H.t/H.dur),ee=G*G*(3-2*G);if(_=H.fromX+(oe.x-H.fromX)*Math.min(1,ee/.9),A=Math.max(oe.y,H.fromY-.5*De.gravity*H.t*H.t),!I){let ve=oe.type==="bill"||oe.type==="billup"?.088:.038,Se=y(Math.min(.97,A))-ve-.004;Se>0&&(_=Math.max(-Se,Math.min(Se,_)))}q=H.rot0+H.spin*H.t+(oe.rot-H.rot0-H.spin*H.dur)*(G>.6?(G-.6)/.4:0)}else{let G=H.t-H.dur;_=oe.x,A=oe.y+.028*Math.exp(-G*9)*Math.abs(Math.sin(G*22)),q=oe.rot;let ee=.2*Math.exp(-G*13);re=1+ee,Y=1-ee}z(D,oe,le(_),se(A),q,re,Y,1)}for(let H of de){let oe=R[H.i];if(!!oe.out!==I)continue;if(H.t<0){z(D,oe,le(oe.x),se(oe.y),oe.rot,1,1,1);continue}let _=H.t/.45;z(D,oe,le(oe.x),se(oe.y+_*_*.5),oe.rot+_,1,1,1-_)}}function Et(){if(Oe){D.setTransform($,0,0,$,0,0),D.clearRect(0,0,X,Q),D.drawImage(V,0,0,X,Q);for(let I of u){let H=r?1:Math.min(1,I.t/.9),oe=H*H*(3-2*H),_=[{dxr:.42,row:0},{dxr:.56,row:0},{dxr:.7,row:0},{dxr:.56,row:1}][I.k%4],A=.34,q=ie+me*_.dxr,re=Te-me*(.38+_.row*A*.92),Y=ie+(q-ie)*oe,G=Te+(re-Te)*oe,ee=1+(A-1)*oe,ve=I.w*ee,Se=I.h*ee;D.save(),D.globalAlpha=.94,D.fillStyle="rgba(0,0,0,0.32)",D.beginPath(),D.ellipse(Y,G,ve*.42,Se*.045,0,0,7),D.fill(),D.drawImage(I.c,Y-ve/2,G-Se,ve,Se),D.restore()}D.save(),D.clip(ze),D.drawImage(J,0,0,X,Q),$e(!1),D.restore(),D.drawImage(K,0,0,X,Q),$e(!0);for(let I of _e){if(D.save(),D.globalAlpha=Math.max(0,Math.min(1,I.life)),D.translate(I.x,I.y),D.rotate(I.rot),I.color)D.fillStyle=I.color,D.fillRect(-I.size,-I.size*.6,I.size*2,I.size*1.2);else{D.fillStyle="#ffe9a8";let H=I.size*(1.6-I.life*.6);D.fillRect(-H,-H/3,H*2,H/1.5),D.fillRect(-H/3,-H,H/1.5,H*2)}D.restore()}D.drawImage(ae,0,0,X,Q)}}let vt=0,O=0,ut=!1,wt=1/60,dt=!1,Yt=!1,mn=[25,50,75,125,150,175],Zt=new Set,Mn=!1;function Ni(I){if(vt=0,ut)return;let H=Math.min(.05,(I-O)/1e3)||.016;O=I,wt+=(H-wt)*.05;let oe=at(H);Et();let _=U(P.size);for(let A of mn)_>=A&&_<(A<100?99.9:199.9)&&!Zt.has(A)?(Zt.add(A),Ue(28),o.blip(),t({type:"event",kind:"milestone",jarPct:A/200})):_<A-8&&Zt.delete(A);P.size>=S.nIn&&S.nIn>0&&Z.length===0&&!dt?(dt=!0,Ue(),o.chime()):P.size<S.nIn*.95&&(dt=!1),P.size===R.length&&R.length>S.nIn&&Z.length===0&&d>0&&!Yt?(Yt=!0,Ue(),o.chime(),t({type:"event",kind:"vesselFull",jarPct:1}),m=I+(r?1e3:2300)):_<190&&(Yt=!1,d===0&&(m=-1)),m>0&&I>=m&&(m=-1,Ge()),Mn||(Mn=!0,i.ready()),vt=oe||m>0?requestAnimationFrame(Ni):0}function Jt(){!vt&&!ut&&(O=performance.now(),vt=requestAnimationFrame(Ni))}function tn(){if(X=e.clientWidth,Q=e.clientHeight,!X||!Q)return;$=Math.min(devicePixelRatio||1,De.dprMax);for(let A of[k,J,K,V,ae])A.width=Math.ceil(X*$),A.height=Math.ceil(Q*$);k.style.width=X+"px",k.style.height=Q+"px";let I=l.top+8,H=l.bottom+26,oe=Math.max(160,Q-I-H);me=Math.min(oe*.96,X*1.55),ie=((l.left||0)+(X-(l.right||0)))/2,Te=Q-H-oe*.02,ze=N(!0),Ne=N(!1),Oe=T(),w(),B(),Ie();let _=u.length;u.length=0,(_||h>0)&&Ae(),Et()}let Kn=0;addEventListener("resize",()=>{clearTimeout(Kn),Kn=setTimeout(tn,120)});function Ot(I){I=Math.min(200,Math.max(0,Math.round(I||0))),te=C(I),j.length=0,Z.length=0,de.length=0,P.clear();for(let H=0;H<te;H++)P.add(H);Ie(),dt=te>=S.nIn&&te>0,Yt=te===R.length&&R.length>S.nIn,m=Yt&&d>0?performance.now()+2500:-1,Zt.clear();for(let H of mn)I>=H&&Zt.add(H);Et(),m>0&&Jt()}function Fi(){if(d>0){h+=d,d=0;let I=p>=0?p:0;return p=-1,m=-1,I}return null}function sr(){return Math.round(U(te))}function or(I){o.tada(),Ue((+I.deltaPct||0)>=.1?44:18);let H=Math.min(1,Math.max(0,+I.jarPctAfter||0))*200,oe=Math.max(0,Math.floor(I.rollovers||0));oe>0?(d+=oe,p=H,qe(R.length)):d>0?p=H:qe(C(H))}function mi(I,H){d=0,p=-1,m=-1,h=Math.max(0,Math.floor(I.bankedJars||0)),Ae();let oe=Math.min(1,Math.max(0,+I.jarPct||0))*200;H?Ot(oe):qe(C(oe))}function Oi(I){if(I.insets&&(l={top:0,bottom:0,...I.insets},tn()),I.theme!==void 0){let H=rr.find(oe=>oe.key===I.theme);H&&(s=H,_a(H),me>0&&(w(),B(),Et()))}if(I.sound!==void 0&&o.setCoins(!!I.sound),I.tipSound!==void 0&&o.setFanfare(!!I.tipSound),I.notes!==void 0&&!!I.notes!==c){c=!!I.notes;let H=Fi(),oe=H!==null?H:sr();S=x(),R=S.items,Ot(oe),Ae()}}function On(I){I=!!I,I!==ut&&(ut=I,ut?vt&&(cancelAnimationFrame(vt),vt=0):(Jt(),Et()))}function gi(){Ue(),o.chime(),Jt()}let lr=Math.min(1,Math.max(0,i.state&&i.state.jarPct||0))*200;return tn(),Ae(),Ot(lr),Mn||(Mn=!0,i.ready()),{applyTip:or,syncState:mi,setConfig:Oi,setPaused:On,celebrate:gi,jarPct:()=>Math.min(1,Math.max(0,U(te)/200)),perf:()=>({fps:ut?0:vt?Math.round(1/wt):60,quality:vt?"2d":"idle"})}}var Jn=Hh(),Pn=null,xa=[],op=!1,lp=!1;function Lh(){Pn&&Pn.setPaused(op||lp)}var Qm=()=>.01+Math.random()*.035;function e0(){if(!Pn)return;let i=Pn.jarPct(),e=Qm(),t=i+e,n=0;t>=1&&(n=1,t-=1),Pn.applyTip({deltaPct:e,jarPctAfter:t,rollovers:n})}function cp(i){switch(i.type){case"init":{if(Pn)return;let e=i.config||{},t=i.state||{},n=!!e.reducedMotion||matchMedia&&matchMedia("(prefers-reduced-motion: reduce)").matches,r={host:document.getElementById("stage"),config:e,state:t,reduced:n,emit:Jn.emit,ready:()=>{Jn.markReady();let a=xa;xa=[];for(let s of a)cp(s)}};Pn=(i.renderer==="2d"?sp:rp)(r),Lh();break}case"tip":if(!Jn.isReady){xa.push(i);break}Pn.applyTip(i);break;case"syncState":if(!Jn.isReady){xa.push(i);break}Pn.syncState(i.state||{},!!i.instant);break;case"setConfig":if(!Jn.isReady){xa.push(i);break}Pn.setConfig(i.config||{});break;case"setPaused":op=!!i.paused,Lh();break;case"celebrate":if(!Jn.isReady){xa.push(i);break}Pn.celebrate(i);break;case"demoPulse":Jn.isReady&&e0();break;default:break}}Jn.onMessage=cp;document.addEventListener("visibilitychange",()=>{lp=document.hidden,Lh()});setInterval(()=>{Pn&&Jn.isReady&&Jn.emit({type:"perf",...Pn.perf()})},5e3);Jn.emit({type:"hello",protocol:2});})();
