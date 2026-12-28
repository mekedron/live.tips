---
title: Cómo live.tips gestiona el dinero (no lo hace)
description: No hay saldo de live.tips, ni calendario de pagos, ni comisión. Aquí está la arquitectura que vuelve esas tres afirmaciones aburridas en lugar de valientes.
slug: como-live-tips-gestiona-dinero
---

Cualquier bote de propinas puede poner «0 % de comisión» en su página de inicio. La
pregunta interesante es qué tendría que hacer el software para *empezar* a llevarse
una parte, y cuánto de ello podrías ver.

Para live.tips la respuesta es: habría que reconstruirlo. Eso no es una promesa sobre
nuestras intenciones, es una descripción de adónde va el dinero.

## El dinero nunca pasa por nosotros

Cuando un fan toca un importe con tarjeta, el pago se crea contra **tu** cuenta de
Stripe, se asienta en **tu** saldo de Stripe y se abona según **tu** calendario de
Stripe. La única comisión es la tarifa de procesamiento estándar de la propia Stripe,
que Stripe te cobra directamente, exactamente como lo haría si hubieras integrado Stripe
tú mismo.

No hay ningún saldo de nuestro lado porque el dinero nunca llega a nosotros. No podríamos
quedarnos con un porcentaje sin construir primero aquello que retiene el dinero — y no
existe tal cosa.

Eso es cierto tanto si inicias sesión como si no. Lo que cambia al iniciar sesión es el
camino de los *datos*, no el del dinero, y las dos secciones siguientes son honestas
sobre cómo exactamente.

## Tus claves, y dónde viven

La configuración pide una clave de API de Stripe *restringida*, no una clave secreta de
producción — esas las rechazamos de plano. Restringida significa que la clave solo puede hacer
unas pocas cosas: crear el enlace de propina de paga-lo-que-quieras, leer los pagos de tu
cuenta y, si inicias sesión con Apple o Google, configurar los avisos que Stripe nos envía. No
puede leer tu saldo, iniciar transferencias, emitir reembolsos ni mover dinero. *Sí* puede leer
los registros de pago, y esos incluyen lo que Stripe sabe del pagador, como un nombre o una
dirección de correo. Si se filtrara mañana, alguien podría crear enlaces de propina en tu
cuenta y leer esos registros hasta que revocaras la clave. Eso merece protegerse.

**La clave que conectas se queda en tus propios dispositivos, con sesión iniciada o sin ella.**
Se aloja en el llavero del propio dispositivo, y la app la usa solo para hablar con
`api.stripe.com` por TLS. En la versión de navegador no hay llavero: la clave está en el
almacenamiento de ese mismo navegador, que ofrece una protección más débil, así que úsala solo
en un dispositivo en el que confíes. Mientras uses solo Stripe y ninguna cuenta, ningún
servidor de live.tips ve tu clave ni tus propinas. La app sí consulta tipos de cambio públicos
y carga el software Firebase de Google, y a ninguno de los dos se le entrega una clave ni una
propina.

**Cuando inicias sesión, la clave sigue contigo.** La tablet del escenario la recibe solo si tú
la pones ahí: la pegas, o escaneas un código y la clave viaja cifrada entre tus dos
dispositivos. Por el camino pasa por nuestro servidor, y no podemos abrirla. Si inicias sesión
con Apple o Google, lo que recibimos de Stripe es, en su lugar, un *secreto de firma*.
Demuestra que el aviso de un pago vino realmente de Stripe, y no abre nada en tu cuenta. Lo
conservamos cifrado. Dígase el resto con claridad: iniciar sesión pone un servidor de live.tips
en el camino entre Stripe y tu historial de propinas. Nunca el dinero — los datos.

**Las versiones anteriores lo hacían de otra manera.** Trasladaban a nuestro servidor la clave
de un artista con sesión iniciada. Si conectaste Stripe de esa manera, la clave sigue ahí,
cifrada (una clave AES-256 por secreto, envuelta a su vez por Google Cloud KMS), y nuestras
funciones la usan solo para hablar con Stripe en tu nombre. Desaparece cuando conectas una
clave nueva en la app actual. La app te lo pedirá, y te mostrará el día después del cual
borramos las claves que queden.

## Los servidores, y lo que no pueden hacer

Son dos, y ambos son mínimos.

**El relé** existe porque Revolut, MobilePay y Monzo no se pueden manejar desde un navegador
como sí se puede con Stripe. Se usa aunque no tengas cuenta. Activarlos enciende un puñado de funciones de Firebase que
sirven tu página de propinas en `tip.live.tips`. Almacena el perfil público de tu página
de propinas — el nombre visible y los identificadores de pago que elegiste publicar — y,
para una página sin ninguna cuenta detrás, no guarda historial de propinas: una propina
espera solo hasta que el dispositivo que tienes en el escenario la muestra, y lo que nadie
vino a buscar se barre en unos 70 minutos. No ve dinero y se autoelimina tras 90 días de inactividad. Si
solo usas Stripe y nunca inicias sesión, el relé nunca ve una propina.

**El lado de Stripe** existe solo en cuanto inicias sesión con Apple o Google. Stripe comunica
los pagos de tu cuenta a una dirección nuestra, para que tus propinas lleguen a todos tus
dispositivos, también las que caen entre una sesión y otra. Eso incluye pagos que no son
propinas: leemos esos avisos para distinguirlos y no guardamos nada de ellos. Los pagos en un
lector de tarjetas cuentan todos como propinas. Es una copia de un evento, no una copia del
dinero. No puede mover ni un céntimo. (Una cuenta de invitado no tiene esa dirección: su
dispositivo pregunta él mismo a Stripe y guarda las propinas en la cuenta.)

Ninguno de los dos servidores puede llevarse una parte, porque ninguno está ni cerca del
dinero. Lo máximo que cualquiera de ellos puede hacer es fallar — y una configuración que
solo usa Stripe y sin cuenta no depende de ninguno.

## La cuenta que no tienes que crear

La app sigue arrancando en un perfil local del dispositivo, que es lo que siempre fue:
tu bote, tu clave y tu historial de propinas viven en el dispositivo. (Si activas Revolut,
MobilePay o Monzo, el relé de arriba guarda también tu página de propinas.) No hay nada a lo que
registrarse.

Iniciar sesión —con Apple, con Google o como invitado— ya es posible, y existe por una sola
razón: un segundo dispositivo. Si la tablet del escenario y el móvil de tu bolsillo han de
mostrar la misma noche, algo tiene que situarse entre ellos, y ese algo es Firestore, la base
de datos de Google. Tus grupos, tus ajustes y tu historial de propinas — nombres y mensajes de
los fans incluidos — viven ahí. La clave de Stripe que conectas, no. Ningún otro usuario puede
leer tu rincón. Nosotros, como operador, técnicamente sí podemos, y usamos ese acceso solo para
operar, proteger y reparar el servicio. Los nombres y los mensajes se eliminan a los 24 meses.
El inicio de sesión en sí, Firebase Authentication, se trata en los Estados Unidos.

Eso es un cambio real en la historia de la privacidad y merece decirse con claridad en vez de
descubrirse: sin cuenta y solo con Stripe, ningún servidor de live.tips ve una propina; con
cuenta, el nuestro las guarda. La [Política de privacidad](/es/privacy/) tiene la lista completa.
Es el precio del segundo dispositivo, y está en tu mano pagarlo o rechazarlo. Lo que nunca toca es
el dinero: una cuenta mueve tus datos, no tu saldo, y sigue sin haber comisión.

## Por qué no deberías creernos sin más

Todo lo anterior es comprobable. El código está bajo licencia MIT y es público, y el
sitio es una compilación estática que GitHub Actions despliega en GitHub Pages: ninguna
infraestructura oculta, nada compilado tras una puerta. Abre la pestaña de red durante
una propina de demostración y lee las peticiones.

Esa es la verdadera promesa del producto. No que debas confiar en nosotros, sino que puedes
comprobarlo.
