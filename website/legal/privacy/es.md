---
title: Política de privacidad
description: live.tips no instala cookies propias, no tiene anuncios ni rastreo entre sitios, solo unas estadísticas de visitas básicas y sin cookies, y funciona sin ninguna cuenta. Si eliges iniciar sesión, aquí tienes exactamente qué se guarda, dónde, quién lo guarda y durante cuánto tiempo.
updated: 2026-12-30
updated_label: Última actualización 30 de diciembre de 2026
---

live.tips es un bote de propinas de código abierto para artistas. Lo gestiona **Nikita
Rabykin**, un desarrollador individual en Finlandia, no una empresa. Si algo de lo que sigue te
importa, escribe a **[contact@live.tips](mailto:contact@live.tips)** — esa dirección llega a una
persona.

Esta política es honesta en las partes aburridas. Preferimos decir «guardamos tu nombre
mientras mantengas la banda» antes que afirmar que no guardamos nada y estar equivocados.

## La versión corta

- **La cuenta es opcional.** La app funciona sin ninguna cuenta, y eso sigue siendo lo
  predeterminado. Si quieres tus bandas y tu historial en un segundo dispositivo, puedes
  iniciar sesión — y entonces parte de ello se guarda en un servidor, y más de lo que antes
  se guardaba. Qué es qué, se explica más abajo.
- **Nosotros no instalamos cookies.** Cloudflare, que protege el sitio, puede instalar una cookie
  de seguridad estrictamente necesaria. Las páginas de pago de la propia Stripe usan las cookies
  de Stripe.
- **Estadísticas de visitas básicas, y nada más.** Usamos Cloudflare Web Analytics para ver más
  o menos cuánta gente nos visita. No instala cookies y no te sigue a otros sitios. No hay
  anuncios.
- **Si inicias sesión, podemos ver tu dirección de correo.** Con Iniciar sesión con Apple
  puedes ocultarla. Solo la usamos para escribirte sobre el propio servicio, nunca con fines de
  marketing.
- **Nunca tocamos tu dinero.** Las propinas van directamente del fan a la cuenta propia del
  artista en Stripe, Revolut, MobilePay o Monzo. Nunca hay ningún saldo de live.tips.
- **Sin cuenta y solo con Stripe, tu clave y tus propinas nunca llegan a un servidor de
  live.tips.** Si inicias sesión, tus propinas pasan por nosotros, para que podamos ponerlas en
  tus otros dispositivos. Ese es el precio honesto de iniciar sesión, y se explica por completo
  más abajo.
- **Una clave de Stripe que conectas en la app actual se queda en tus dispositivos,** con
  sesión iniciada o sin ella. Nuestro servidor no puede leerla. Las claves que artistas con
  sesión iniciada conectaron en una versión anterior siguen en nuestro servidor, cifradas,
  hasta que el artista haga el cambio o nosotros las borremos. Véase *Claves de Stripe que
  todavía conservamos*.
- **Las notificaciones push son nuevas, opcionales y solo para cuentas con sesión iniciada.**
  No se envía nada a un dispositivo que nunca las activó, y a un dispositivo sin cuenta nunca
  se le envía ninguna.
- Los servidores que ejecutamos están en Firebase, de Google. Existen si un artista activa
  Revolut, MobilePay o Monzo — o si inicia sesión. El inicio de sesión en sí (Firebase
  Authentication) se trata en los **Estados Unidos**.

## Quién es responsable de qué

- **Nosotros somos el responsable del tratamiento** (quien decide por qué y cómo se usan los
  datos) para las cuentas y los dispositivos, la seguridad y la prevención de abusos, las
  estadísticas de visitas y los correos sobre el servicio.
- **El artista es el responsable del tratamiento de las propinas de sus fans**: los nombres,
  los mensajes, los importes y las peticiones de canciones. Lo mismo vale para los demás pagos
  de la cuenta del artista que Stripe nos comunica. Tratamos ambas cosas por cuenta del
  artista, como su encargado del tratamiento, conforme a nuestro [Acuerdo de tratamiento de
  datos](/es/dpa/). Si eres fan, o pagaste al artista por otra cosa, es el artista quien
  responde de tus datos. Puedes dirigirte al artista o a nosotros; le trasladamos lo que le
  concierne y le ayudamos a responder.

## Este sitio web

El sitio es estático y está alojado en **GitHub Pages**. Como proveedor de alojamiento, GitHub
recibe la dirección IP y el user-agent del navegador de todo el que carga una página — esto es
registro ordinario de servidor web, ocurre antes de que se ejecute nada de nuestro código y no
podemos desactivarlo. GitHub lo trata bajo su propia
[declaración de privacidad](https://docs.github.com/en/site-policy/privacy-policies/github-privacy-statement).
Nosotros no leemos esos registros y GitHub no nos los muestra.

El sitio se entrega a través de **Cloudflare**, que por tanto también ve la dirección IP y el
user-agent del navegador de cada petición, y filtra el tráfico malicioso. Para distinguir a las
personas de los bots, Cloudflare puede ejecutar una pequeña comprobación en tu navegador e
instalar una **cookie de seguridad estrictamente necesaria** (como `cf_clearance` o `__cf_bm`).
Nosotros no podemos leer nada sobre ti a partir de ella.

Aparte de los scripts de la propia Cloudflare para seguridad y velocidad, estas páginas cargan
**una sola cosa de terceros**: el pequeño script de Cloudflare Web Analytics que se describe más
abajo. Las fuentes, los iconos y las
imágenes se sirven desde el propio live.tips. No hay Google Analytics, ni gestor de etiquetas,
ni píxel publicitario, ni widget incrustado.

### Estadísticas de visitas

Usamos **Cloudflare Web Analytics** porque queremos saber si alguien usa siquiera este
proyecto. Funciona en este sitio web y en la **versión de navegador** de la app, que se sirve
desde la misma dirección. Nos dice, en totales: cuántas visitas hubo, qué páginas se abrieron,
desde qué sitio llegó una visita, el país, el tipo de navegador, de sistema y de dispositivo, y
lo rápido que cargaron las páginas. Las páginas de propinas que los fans abren en
`tip.live.tips` no lo llevan.

No instala cookies, no guarda nada en tu navegador y no te rastrea por otros sitios web. No
vinculamos estas estadísticas a tu cuenta, y nunca incluyen tus propinas, tu clave de Stripe ni
nada de lo que escribas. Si prefieres que no se cuente tu visita, un bloqueador de contenido
que bloquee `cloudflareinsights.com` lo detiene, y todo sigue funcionando.

Estas páginas del sitio web guardan **dos valores en el `localStorage` de tu navegador**, ambos
establecidos por ti, ambos legibles solo desde esta dirección, y ninguno se envía nunca a ninguna
parte (la versión de navegador de la app guarda más; véase *Modo uno*):

| Clave | Qué recuerda |
| --- | --- |
| `lt-landing-theme` | si elegiste colores claros, oscuros o automáticos |
| `lt-langbar-dismissed` | que cerraste el aviso de «también disponible en tu idioma» |

Borrar el almacenamiento de tu navegador los elimina. No son cookies, no se comparten
y no identifican a nadie.

## La app tiene dos modos, y la diferencia entre ambos lo es todo

Todo lo que sigue depende de una pregunta: **¿has iniciado sesión?**

### Modo uno — sin cuenta. Sigue siendo lo predeterminado, sigue sin cambiar.

La app se ejecuta **en el propio dispositivo del artista**, y todo lo que sabe vive ahí:

- La **clave restringida de Stripe** se guarda en el llavero del dispositivo (Keychain de
  iOS/macOS, Keystore de Android) y solo se envía a `api.stripe.com`. **En la versión de
  navegador no hay llavero:** la clave se guarda en el almacenamiento del propio navegador, que
  ofrece una protección más débil. Usa la versión de navegador solo en un dispositivo en el que
  confíes, y opta por una app instalada siempre que puedas.
- El **historial de propinas, el historial de sesiones, la meta, la lista de peticiones de
  canciones y los ajustes de la app** se guardan en el almacenamiento local del dispositivo.
  Esto incluye los nombres y mensajes que los fans adjuntan a sus propinas.
- **Elimina tus perfiles en la app antes de desinstalarla.** En los dispositivos Apple, la clave
  puede permanecer en el llavero tras la desinstalación, y en Android tu propia copia de seguridad
  de Google puede incluir los datos de la app. También puedes revocar la clave en Stripe en
  cualquier momento. No hay copia de seguridad en la nube por nuestra parte.

**Solo con Stripe, nosotros nunca recibimos nada de esto.** Si activas Revolut, MobilePay o Monzo,
se crea una página de propinas en nuestro servidor, véase *El relé*. La app en sí se distribuye sin
SDK de analíticas, sin informador de fallos y sin código publicitario — ninguno, ni siquiera desactivados. El
único añadido está en la **versión de navegador**, donde la página que carga la app lleva las
estadísticas de visitas descritas en *Este sitio web*. (Las notificaciones push existen, pero
son una función para cuentas con sesión iniciada y están apagadas hasta que las activas — véase
*Modo dos*. A un dispositivo sin cuenta nunca se le envía ninguna.)

Tres aclaraciones, para que esto siga siendo exactamente cierto:

- La app descarga los **tipos de cambio de divisas** una vez al día desde APIs públicas de
  tipos (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`). Son simples
  peticiones de una lista pública de tipos. No llevan información sobre ti, sobre el artista
  ni sobre ninguna propina — pero, como cualquier petición web, sí revelan tu dirección IP a
  esos servicios.
- Si usas la **versión de navegador** de la app, tu navegador la descarga desde nuestro
  alojamiento estático, y se aplican las estadísticas de visitas (véase *Este sitio web*, más
  arriba).
- La app incluye el software **Firebase** de Google, que se inicia con la app aunque nunca inicies
  sesión. La versión de navegador carga ese software, y el motor que dibuja la app, desde los
  servidores de Google (`gstatic.com`), así que Google ve tu dirección IP. No se le entrega ninguna
  propina ni ninguna clave de Stripe.

### Modo dos — has iniciado sesión. Entonces algunos datos salen del dispositivo, a propósito.

Iniciar sesión es un acto deliberado. Nada te inicia sesión por ti, y nada de la app deja de
funcionar si no lo haces nunca. Inicias sesión porque quieres un segundo dispositivo: el móvil
en tu bolsillo y la tablet en el escenario mostrando la misma noche, las mismas bandas, el
mismo historial.

Eso solo funciona si un servidor los guarda. **Así que los guarda, y ese es el precio honesto
del segundo dispositivo.**

El servidor es **Firebase**, que es Google. Hay tres maneras de tener una cuenta:

- **Iniciar sesión con Apple** o **iniciar sesión con Google** — Firebase Auth recibe lo que
  el proveedor entregue: un identificador de usuario (uid) y, normalmente, una dirección de
  correo y un nombre. (Con Apple puedes ocultar tu correo; entonces Apple nos da una dirección
  de reenvío en su lugar, y solo entrega tu nombre la primerísima vez que inicias sesión.)
- **Una cuenta de invitado** — una cuenta anónima sin correo y sin nombre. Sincroniza y se
  puede revocar, pero no hay nada con lo que recuperarla si pierdes el dispositivo. Es un uid y
  nada más. Las propinas con tarjeta funcionan de otra manera para un invitado, véase *Tu clave
  de Stripe cuando inicias sesión*, y una cuenta de invitado no recibe notificaciones push.

**Podemos ver esa dirección de correo y ese nombre.** Aparecen en nuestra consola de Firebase,
en la lista de cuentas. Los usamos para gestionar tu cuenta y, rara vez, para escribirte sobre
el propio servicio: un problema que te afecta, un cambio importante o una pregunta sobre si el
servicio debería continuar. No enviamos marketing ni boletines, y no damos la dirección a nadie
salvo a las empresas que transportan el mensaje por nosotros (véase *Quién trata qué*). Si no
quieres recibir esos correos, dilo en una respuesta y dejaremos de enviarlos.

Una vez has iniciado sesión, la cuenta recibe su propio rincón privado en la base de datos
**Cloud Firestore** de Google, en `users/<your uid>/`. Las reglas de seguridad conceden ese
rincón a ese uid **y a nadie más** — ninguna otra cuenta puede leerlo, ni adivinando URLs.
Dentro de él:

| Qué | Por qué está ahí |
| --- | --- |
| Tus **bandas** — nombres, el país en el que cobras, ajustes del bote de propinas y de los métodos de pago, texto del cartel, metas y tu **lista de peticiones de canciones** | para que una banda exista en todos los dispositivos en los que inicies sesión |
| El **estado de la conexión con Stripe de cada banda** — modo de prueba o real, el tipo y los cuatro últimos caracteres de la clave (`rk_live_…wxyz`), cuándo la conectaste, nuestro identificador de la conexión, el identificador de Stripe del webhook y cuándo nos contactó Stripe por primera vez | para que todos los dispositivos puedan mostrar si las propinas con tarjeta están conectadas |
| Una **lista de propinas con tarjeta guardadas** — el identificador de Stripe de cada propina, en qué lugar de tu historial está y cuándo la guardamos, sin nombres y sin mensajes | para que una propina que se comunica dos veces se guarde una sola vez |
| Los **ajustes de la app**, incluidas tus preferencias de notificación | para que un dispositivo que añadas ya esté configurado |
| **Registros de sesiones e historial de propinas** — incluidos **los nombres y los mensajes que los fans adjuntan a sus propinas**, y cualquier **canción que un fan haya pedido** | porque ese historial es exactamente lo que pediste ver en el otro dispositivo |
| La **sesión en directo** que se está ejecutando ahora mismo | para que una segunda pantalla pueda unirse al concierto de esta noche |
| Tus **dispositivos** — el nombre que cada uno se da a sí mismo («iPhone de Nikita»), su plataforma y su modelo, su idioma de interfaz, si es un dispositivo compartido del local, para qué bandas tiene una clave de Stripe y los cuatro últimos caracteres de esa clave, si puede escanear un código, el identificador del último traslado de una clave a él, cuándo se vio por primera y última vez y (si activaste las notificaciones) un **token push** | para que Ajustes → Seguridad pueda listarlos, para que la app pueda decirte dónde está tu clave, para que pueda trasladar la clave a otro dispositivo, para que una notificación llegue al dispositivo correcto en el idioma correcto, y para que puedas revocar uno |
| Un pequeño **documento de perfil** — el nombre de cuenta que elegiste, qué proveedor usaste, qué versión de las condiciones aceptaste, en qué idioma y cuándo, y cuándo te mostró la app por primera vez un cambio en ellas | para que el selector de cuentas pueda etiquetarla, y para que podamos saber qué condiciones se te aplican |
| Las **formas de iniciar sesión que conservaste** la última vez que las elegiste en «Sign out everywhere else» — el id que Google o Apple dio a tu cuenta y desde cuándo vale | para que solo ellas puedan abrir tu cuenta |
| Un **buzón de avisos** — una lista limitada de propinas y peticiones de canciones recientes que llegaron mientras no había ninguna sesión en marcha | para que puedas ponerte al día de lo que te perdiste |

Y ahora lo importante, sin rodeos: **sin cuenta y solo con Stripe, el nombre y el mensaje de un
fan nunca llegan a nuestro servidor. Con cuenta, se guardan en los servidores de Google bajo el
uid del artista, como parte del historial sincronizado de ese mismo artista**, y — como
explican las secciones siguientes — **ahora es sobre todo nuestro servidor el que los escribe
ahí.** Ninguna otra cuenta puede leerlos, y de ellos no se deriva nada. Como operador tenemos
acceso técnico a la base de datos, y lo usamos solo para operar, proteger y reparar el
servicio. Los nombres y los mensajes se eliminan a los **24 meses**; los importes permanecen
mientras la banda exista.

Cerrar sesión devuelve el dispositivo al modo local. No borra los datos de la cuenta — véase
*Cómo se borra cada cosa*, más abajo.

#### Tu clave de Stripe cuando inicias sesión

**Una clave que conectas en la app actual se queda en tus dispositivos.** La app la guarda en
el dispositivo en el que la pegas y la usa solo para hablar con Stripe. Nuestro servidor no
puede leerla ni usarla. La clave pasa por nuestro servidor solo si la trasladas a otro
dispositivo, y entonces va cifrada y no podemos abrirla. Esto vale con una cuenta, como
invitado y sin cuenta.

- **En una app instalada**, la clave está en el llavero del dispositivo.
- **En un navegador, la clave de un artista con sesión iniciada está ahora también en el
  almacenamiento de ese mismo navegador.** Eso protege menos que un llavero: un script dañino
  en nuestra página podría leerla. Usa la versión de navegador solo en un dispositivo en el que
  confíes, y prefiere una app instalada siempre que puedas.
- **Otro dispositivo recibe la clave solo si tú la pones ahí,** pegándola o trasladándola,
  véase más abajo. Un dispositivo sin la clave sigue pudiendo llevar sesiones en directo y
  muestra tus propinas.
- **Un dispositivo compartido del local nunca recibe una clave.**

#### Qué conservamos en lugar de la clave

Si has iniciado sesión con Apple o Google, la app configura un **webhook** en tu cuenta de
Stripe, para que las propinas con tarjeta lleguen a todos tus dispositivos. Es una dirección en
nuestro servidor a la que Stripe comunica los pagos. Por cada banda conservamos:

- el **secreto de firma** del webhook. Demuestra que un aviso viene realmente de Stripe. No da
  ningún acceso a tu cuenta de Stripe. Lo guardamos cifrado (una clave AES-256 por secreto,
  envuelta a su vez por Google Cloud KMS);
- los **identificadores** de tu cuenta, de la banda, del webhook y del webhook al que
  sustituyó, y si está en modo de prueba o real;
- los identificadores de tu **enlace de propina** y de tus **enlaces de petición de canción**,
  incluidos los anteriores, con los títulos de las canciones, para que podamos reconocer una
  propina;
- una **marca** aleatoria que muestra cuáles de tus bandas comparten una misma cuenta de
  Stripe, para que un pago con lector de tarjetas se cuente una sola vez;
- **cuándo** la conectaste, cuándo nos contactó Stripe por primera vez y hasta dónde hemos
  llegado al listar tus propinas más antiguas.

Ninguna cuenta puede leer este registro, ni siquiera la tuya. Las partes que tu app necesita
están en la tabla de arriba. El registro desaparece cuando desconectas Stripe, eliminas la
banda o borras la cuenta.

**Una cuenta de invitado no tiene webhook, y una vez que la clave de un invitado está solo en
su dispositivo, no conservamos ningún registro de este tipo para ella.** Las propinas con
tarjeta llegan solo mientras la app está abierta en el dispositivo que tiene la clave. Ese
dispositivo pregunta él mismo a Stripe y guarda las propinas en la cuenta del invitado. Lo
mismo vale para un artista con sesión iniciada cuya clave no permite webhooks, hasta que cree
una nueva.

#### Qué nos comunica Stripe, también cuando no es una propina

Un webhook no se puede limitar a las propinas. **Stripe nos comunica cada proceso de pago
completado y cada pago realizado con éxito en tu cuenta de Stripe,** también los que no tienen
nada que ver con live.tips. Un aviso así puede contener lo que Stripe sabe del pagador, como un
nombre, una dirección de correo, un importe y las últimas cifras de una tarjeta.

Nuestro servidor lee cada aviso para saber si es una propina. **Una propina** es un pago a
través de uno de tus enlaces de live.tips, o un pago en un lector de tarjetas. Los pagos con
lector de tarjetas no llevan nada que distinga una propina de una venta, así que **cada uno de
ellos cuenta como propina**, sin nombre. Cuando la app se pone al día por primera vez con las
propinas anteriores, se remonta como máximo a dos días antes de que creases la banda, así que
las ventas con lector de tarjetas de antes de que conectases Stripe también pueden aparecer
como propinas. Si además vendes cosas con un lector de tarjetas, usa para eso una cuenta de
Stripe aparte.

**De todo lo demás no guardamos nada:** ni nombre, ni importe, ni copia del aviso, ni ninguna
entrada de registro con su contenido.

Mientras haces la conexión, Stripe también nos comunica un cambio en tu enlace de pago. La app
hace ese cambio para probar la conexión, y el aviso no contiene nada sobre ningún pagador.

#### Trasladar la clave a otro dispositivo

Puedes trasladar la clave entre dos dispositivos que tengan la sesión iniciada en tu cuenta.
Uno muestra un código, el otro lo escanea. **La clave pasa por nuestro servidor cifrada, y no
podemos abrirla:** lo que la abre está solo en el código de la pantalla, y eso nunca nos llega.
Mientras el traslado está abierto, conservamos también los identificadores de la banda y del
dispositivo que lo pidió. La clave cifrada se puede recoger durante cinco minutos, y solo desde
tu cuenta. El registro se borra cuando el otro dispositivo tiene la clave; de lo contrario, en
un plazo de unos 15 minutos.

#### Claves de Stripe que todavía conservamos

Las versiones anteriores de la app trasladaban a nuestro servidor la clave de un artista con
sesión iniciada o de un invitado. Si conectaste Stripe de esa manera, esto se aplica hasta
que hagas el cambio, y como máximo hasta el 15 de enero de 2027:

- **La clave sigue en nuestro servidor,** cifrada de la misma manera que el secreto de firma.
  Ninguna cuenta puede volver a leerla, ni siquiera la tuya. Nuestro servidor puede
  descifrarla.
- **La usamos solo para acceder a Stripe por ti:** para crear y modificar tus enlaces de
  propina y tus enlaces de petición de canción, para leer tus propinas y para gestionar un
  webhook cuando la clave lo permite. Para esto, tu app llega a Stripe a través de nuestro
  servidor.
- **Junto con la clave conservamos** los identificadores de tu cuenta y de la banda, y tu
  enlace de propina y tus enlaces de petición de canción con los títulos de las canciones. Si
  la clave permitía un webhook, conservamos también su identificador y su secreto de firma.
- **Cuando leemos tus propinas, nuestro servidor también se encuentra con los demás pagos de tu
  cuenta de Stripe.** No guardamos nada de ellos.
- **Nuestro servidor no acepta claves nuevas.** Una versión anterior de la app ya no puede
  conectar ninguna. Recarga la página o actualiza la app para conectar Stripe; la clave nueva se
  queda entonces en tu dispositivo.

**Cómo termina.** La app te pedirá que crees una clave nueva en Stripe, que a partir de
entonces se queda en tu dispositivo. **El último día para ello es el 14 de enero de 2027**,
el mismo día para todos. **En cuanto tu clave nueva está conectada, borramos nuestra copia
de la antigua.** Borra también la clave antigua en Stripe; la app te muestra cuál es.

**Si no haces el cambio a tiempo, borramos la clave guardada el 15 de enero de 2027.** Hasta
que se borre, la clave sigue cifrada, y la usamos solo como se describe arriba. Los fans
pueden seguir pagándote, pero es posible que las propinas con tarjeta dejen de llegar a la
app hasta que conectes una clave nueva. Conservamos el registro de enlaces de propina de la
banda, sin la clave, para que tus enlaces se sigan reconociendo cuando vuelvas.

#### Qué cambia al iniciar sesión

Dicho sin eufemismos: **para una cuenta con sesión iniciada hay un servidor de live.tips en el
camino entre Stripe y tu historial.** Seguimos sin tocar nunca el dinero — una propina con
tarjeta se crea contra tu cuenta de Stripe, se asienta en tu saldo de Stripe y se abona según
tu calendario de Stripe. Lo que cambia al iniciar sesión es el camino de los *datos*, no el del
*dinero*. Si nunca inicias sesión, nada de esto se aplica y la app sigue hablando directamente
con `api.stripe.com` y con nadie más.

#### Añadir un dispositivo con un código QR

Para añadir un dispositivo muestras un código QR desde un dispositivo en el que ya has iniciado
sesión. El código es aleatorio, **de un solo uso, y caduca a los dos minutos**, y el nuevo
dispositivo no recibe nada hasta que tocas *confirmar* en el antiguo. Mientras ese apretón de
manos está abierto, conservamos el código, el nombre que el nuevo dispositivo se dio a sí mismo
y su plataforma — y el registro se borra cuando caduca. Un código QR fotografiado no sirve de
nada sin tu toque de confirmación. Añadir un dispositivo nunca le da tu clave de Stripe.

## Peticiones de canciones

Una banda puede activar las **peticiones de canciones**: los fans eligen entonces una canción
de la lista del artista y, opcionalmente, pagan para subirla en la cola. Una petición no es más
que una propina que además lleva **qué canción** se pidió — así que el mismo nombre y mensaje
que un fan puede adjuntar a una propina se aplican también aquí, y se guarda y se conserva
exactamente igual que cualquier otra propina (más abajo). La cola pública que ve un fan muestra
solo **los totales por canción** — cuánto ha recaudado una canción y en qué puesto está — y no
lleva **ningún nombre de fan**. Sin cuenta, toda la lista de peticiones de canciones y su
historial viven solo en el dispositivo.

## Notificaciones push

Cuando has iniciado sesión, la app puede enviarte una **notificación push** — pero solo si la
activas, por dispositivo, y solo después de que el sistema operativo de tu dispositivo conceda
permiso. Existe para una sola cosa: una propina o una petición de canción que llega **mientras
no tienes una sesión en marcha**, para que te enteres de la propina que de otro modo te habrías
perdido. Una propina que llega mientras tu escenario está en directo no envía nada — ya la
estás viendo.

Hay una excepción. Si nuestro servidor todavía conserva tu clave de Stripe, te enviamos
además **un** recordatorio, antes del último día para crear una clave nueva que se queda en
tu dispositivo. Llega a cada dispositivo en el que activaste las notificaciones. Anotamos en
tu cuenta cuándo lo enviamos, para que no lo recibas dos veces. La anotación se borra con tu
cuenta.

- Para entregar una push, **Firebase Cloud Messaging (FCM)** de Google necesita un **token
  push** del dispositivo. En los dispositivos Apple, el mensaje pasa también por Apple. Guardamos el
  token, y el idioma de interfaz del dispositivo, en el
  propio registro del dispositivo bajo tu cuenta, y se borra en el momento en que apagas las
  notificaciones, revocas el dispositivo o cierras sesión. Los tokens muertos se depuran
  automáticamente.
- La notificación en sí dice qué llegó — un importe, y el nombre de un fan o el título de una
  canción si lo dejaron. La misma lista breve se conserva en el **buzón de avisos** de tu
  cuenta, limitado a las cien entradas más recientes, para que puedas desplazarte hacia atrás
  por lo que llegó mientras estabas ausente.
- En la web, entregar una push requiere un pequeño **service worker** en la raíz del sitio y el
  SDK de mensajería de Firebase, que tu navegador descarga de Google (`gstatic.com`) la primera
  vez. La push web la transporta luego el propio servicio de push de tu navegador (en el caso
  de Chrome, el de Google). No guardamos ningún token push a menos que hayas activado
  las notificaciones.
- **Una cuenta de invitado y un dispositivo sin cuenta no reciben ninguna push**, porque una
  push necesita una cuenta a la que podamos entregarla y un token que elegiste dar.

## Dónde vive todo esto, físicamente

Cloud Firestore, nuestras Cloud Functions y la clave de Cloud KMS que protege los secretos
mencionados arriba están alojadas en la **Unión Europea** — la base de datos en la multirregión
`eur3` de Google, las funciones y el anillo de claves en `europe-west1`.

**Firebase Authentication funciona en los Estados Unidos.** Si inicias sesión, tu identificador de
usuario y, salvo que seas invitado, tu dirección de correo y tu nombre se tratan allí. Firebase
Cloud Messaging, que transporta las notificaciones push, puede tratar datos en cualquier lugar donde
Google tenga instalaciones. Resend, que transporta nuestro correo, guarda sus datos en los Estados
Unidos. Cloudflare y GitHub funcionan a través de servidores de todo el mundo.

Estas transferencias se basan en el **Marco de Privacidad de Datos UE-EE. UU.** cuando la empresa
está certificada y, en los demás casos, en las **cláusulas contractuales tipo** de la Comisión
Europea incluidas en las condiciones de tratamiento de datos de esa empresa. Escríbenos si quieres
saber dónde leerlas.

Google actúa como nuestro encargado del tratamiento bajo los
[términos de privacidad y seguridad de Firebase](https://firebase.google.com/support/privacy) y
su propia [política de privacidad](https://policies.google.com/privacy). Como cualquier gran
proveedor, Google puede implicar infraestructura fuera de la UE para soporte y seguridad; eso
se rige por esos términos, no por nosotros. Las notificaciones push, una vez entregadas a
Firebase Cloud Messaging y al servicio de push de tu navegador o teléfono, viajan por la
infraestructura de esas empresas para llegar a tu dispositivo.

## Stripe

Cuando un fan paga con tarjeta, está en la página de pago de **Stripe**, no en la nuestra.
Stripe recoge y trata sus datos de pago como responsable independiente, bajo la
[Política de privacidad de Stripe](https://stripe.com/privacy). Nosotros nunca vemos números de
tarjeta.

La app también trata como propinas los pagos hechos con lector de tarjetas en la misma cuenta de
Stripe, así que esos pagos, sin nombre, aparecen en el historial del artista.

Cómo te llegan tus propinas depende del modo:

- **Sin cuenta**, la app del artista lee sus propias propinas de Stripe usando la clave
  restringida del propio artista — directamente del dispositivo a `api.stripe.com`. **No hay
  ningún servidor de live.tips en ese camino.**
- **Con sesión iniciada con Apple o Google**, Stripe comunica los pagos a nuestro servidor, y
  nosotros guardamos las propinas en el propio historial de Firestore de ese artista. Un
  dispositivo que tiene la clave también lee él mismo las propinas de Stripe, durante una
  sesión en directo y para ponerse al día con las anteriores, y las envía a nuestro servidor,
  que guarda cada propina una sola vez. **En este modo hay un servidor de live.tips en el
  camino** — para los datos de la propina, nunca para el dinero. El nombre y el mensaje de un
  fan, si dejó alguno, viajan con la propina hasta el propio historial de ese artista y ahí se
  detienen. Con cada propina conservamos la referencia del pago de Stripe.
- **Como invitado**, el dispositivo lee las propinas directamente de Stripe y las guarda en el
  propio historial de Firestore del invitado.
- **Mientras todavía conservemos una clave anterior**, la app lee las propinas de Stripe a
  través de nuestro servidor.

## El relé — solo si Revolut, MobilePay o Monzo están activados

Las configuraciones que solo usan Stripe y no tienen cuenta nunca lo tocan.

Revolut, MobilePay y Monzo no ofrecen ninguna forma de que una app confirme que un pago ha
ocurrido, así que esas propinas se encaminan a través de un pequeño relé de código abierto que
ejecutamos en **Firebase** — Cloud Functions y Firestore en `europe-west1`, con la página de
propinas del fan servida desde **`tip.live.tips/t/<id>`**. Nunca toca dinero. Para que tu
dispositivo pueda gestionar la página, la app crea un **identificador de usuario anónimo** en
Firebase Authentication, sin nombre y sin correo. Esto es todo lo que gestiona el relé.

### Qué guarda el artista

Crear una página de propinas guarda el **nombre público del artista, su mensaje público, su
moneda y los identificadores de pago que eligió publicar** (su enlace de pago de Stripe, su
usuario de Revolut, su Box ID de MobilePay, su usuario de Monzo) y, si las peticiones de
canciones están activadas, **su lista pública de canciones y sus precios por canción**. Todo
ello es información que el artista está publicando deliberadamente para los fans de todos modos.

- **Conservación: una página de propinas sin ninguna cuenta detrás se borra automáticamente
  tras 90 días de inactividad.** Una página de propinas que pertenece a una cuenta con sesión
  iniciada vive tanto como la banda a la que pertenece.
- El artista puede borrarla **de inmediato** desde la app, en cualquier momento.
- Aquí no se recoge dirección de correo electrónico, ni contraseña, ni nombre legal, ni datos
  bancarios.
- El secreto de la página se guarda **solo como hash**. No podríamos decirte el secreto ni
  aunque nos lo pidieras; solo podemos comprobar uno.

### Qué envía un fan

El formulario de propina pide un **importe** y, opcionalmente, un **nombre** y un **mensaje** —
y, en el caso de una petición de canción, qué canción. Ese es todo el formulario. Sin correo,
sin teléfono, sin cuenta. Puedes dejar propina sin nombre ni mensaje; no pasa nada si los omites.
Ambos pueden mostrarse en una pantalla ante el público, así que, por favor, no escribas nada
sensible sobre ti ni sobre nadie más.

Adónde va ese texto escrito por el fan, y durante cuánto tiempo, depende de si el artista ha
iniciado sesión:

- **Si la página de propinas no tiene ninguna cuenta detrás**, la propina se escribe en una
  **cola de entrega** — un único documento que existe para ser entregado a la pantalla del
  artista. Cuando la pantalla muestra la propina, **el dispositivo del artista borra ese
  documento.** El borrado *es* el acuse de recibo. Si la pantalla del artista está desconectada
  — móvil bloqueado, sin cobertura — la propina **espera en esa cola alrededor de una hora**, para que
  no se pierda sin más, y se entrega en cuanto la pantalla se reconecta. Si nadie se reconecta,
  se **borra sin haber sido vista**, barrida por una tarea programada. Para un artista sin
  cuenta, **esa cola es el único lugar donde se guarda texto escrito por un fan en nuestro
  servidor, y se vacía en unos 70 minutos.**
  Hay una excepción: si en ese tiempo el artista pasa la página a una cuenta, las propinas en
  espera pasan al historial de esa cuenta. Allí, los nombres y los mensajes se eliminan a los
  24 meses.
  Para detectar los toques dobles conservamos además una
  huella unidireccional de una propina hasta que llega la siguiente o se borra la página.
- **Si la página de propinas pertenece a una cuenta con sesión iniciada**, no hay cola. Nuestro
  servidor escribe la propina **directamente en el propio historial de ese artista** bajo su
  uid — en la sesión de esta noche si hay una en marcha, o en el archivo de la propia banda si
  no. Ahí permanece **mientras la banda exista**, salvo que **tu nombre y tu mensaje se eliminan a
  los 24 meses**. Las propinas con tarjeta se guardan en ese mismo historial. El proveedor de pagos
  del artista conserva sus propios registros.
- Tu nombre y tu mensaje también se colocan en la **nota de pago** que se abre en Revolut,
  MobilePay o Monzo — así es como el artista sabe quién dejó la propina. Esas empresas lo tratan
  después bajo sus propias políticas de privacidad.
- El relé no guarda **ningún libro de propinas entre artistas**. No puede mostrarte a ti, ni a
  nosotros, ni a nadie una lista de quién dio propina a quién entre distintos artistas.

### Direcciones IP y antiabuso

Un formulario abierto al que cualquiera puede enviar datos necesita algo de protección frente a
bots, así que:

- Tu dirección IP se envía a **Cloudflare Turnstile** — una comprobación antibot que se ejecuta
  en la página de propinas — para verificar que no eres un bot. Turnstile es un producto de
  Cloudflare y se usa en lugar de un CAPTCHA que te perfile. El relé en sí se ejecuta en
  Firebase. Véase la
  [Política de privacidad de Cloudflare](https://www.cloudflare.com/privacypolicy/).
- Tu IP se usa también para **limitar la frecuencia** de las peticiones — enviar una propina,
  crear una página de propinas, canjear un código para añadir un dispositivo. Lo que guardamos
  para eso es un **hash criptográfico de la IP con sal**, nunca la IP en sí, durante unas **tres
  horas**, y luego se borra. La sal es un secreto del servidor: sin ella, el código se niega a
  guardar absolutamente nada, en lugar de conservar un hash que pudiera revertirse.
- Los **registros operativos de Google** anotan los detalles técnicos de las peticiones al relé
  — URL, tiempos, estado — durante un tiempo limitado. Nuestro código no registra ningún nombre,
  ningún mensaje, ningún secreto y ninguna cabecera; unas pocas entradas llevan el identificador
  interno de una cuenta o de un dispositivo. Google actúa como nuestro encargado del tratamiento.

### Contadores

El relé cuenta **cuántas propinas** ha retransmitido una página de propinas dada, para que
podamos detectar abusos y saber si esto se usa siquiera. Es un número. No contiene ningún dato
de fans.

## Quién trata qué

| Quién | Qué recibe | Por qué |
| --- | --- | --- |
| **Google (Firebase)** | Las cuentas, los datos sincronizados de un artista con sesión iniciada, el secreto de firma cifrado, una clave de Stripe que todavía conservamos (cifrada), una clave de camino entre dos dispositivos (cifrada, y no podemos abrirla), los avisos que Stripe nos envía, el relé, los tokens push y su entrega, los registros del servidor | La cuenta opcional, el relé opcional y las notificaciones push |
| **Google Cloud KMS** | Las claves que envuelven un secreto de firma o una clave de Stripe que todavía conservamos (nunca el secreto en claro) | Mantenerlos ilegibles en reposo |
| **Apple** | Tu inicio de sesión, si usas Iniciar sesión con Apple, y las notificaciones push en los dispositivos Apple | Inicio de sesión y push |
| **Servicios de tipos de cambio** (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`) | La dirección IP del dispositivo que pide los tipos del día | Mostrar los importes en una sola moneda |
| **Stripe** | Los datos de pago del fan, como responsable independiente; las peticiones que la app hace con la clave del artista, directamente desde el dispositivo; y, mientras todavía conservemos una clave anterior, las peticiones que nuestro servidor hace con ella | Las propinas con tarjeta |
| **Cloudflare** | La IP y el user-agent de quien cargue este sitio web; las estadísticas de visitas descritas más arriba; y la IP del fan, para la comprobación de Turnstile en la página de propinas. Y nuestro DNS. | Entregar y proteger el sitio web, contar las visitas, mantener a los bots fuera del formulario de propinas |
| **Resend** | La dirección de correo, el nombre y el texto de un mensaje que enviamos a un usuario con sesión iniciada | Enviar correo desde live.tips |
| **GitHub** | La IP y el user-agent de quien cargue este sitio web | Alojar el sitio web |
| **El servicio de push de tu navegador / teléfono** (p. ej., el de Google para Chrome) | Un token push y el contenido de la notificación, si activaste las notificaciones | Entregar las notificaciones push |
| **Revolut / MobilePay / Monzo** | Lo que el fan haga en su propia app, incluida la nota de pago | Esos métodos de pago |

No vendemos nada a nadie, y no hay nadie más en esa lista.

## Base jurídica, por si la necesitas (RGPD)

- Gestionar una cuenta que has pedido, sincronizar tus propios datos en tus propios
  dispositivos, conectar tu cuenta de Stripe, pasar una clave cifrada entre tus dispositivos,
  conservar una clave de Stripe anterior hasta que hagas el cambio, ejecutar el relé para un
  artista que lo activó y enviar una push que activaste: **ejecución de un contrato** con el
  artista, artículo 6, apartado 1, letra b).
- En cuanto a las propinas de los fans, y a los demás pagos que vemos en la cuenta de Stripe de
  un artista, el artista decide y nosotros actuamos por cuenta del artista. La base jurídica
  es, por tanto, la del artista: normalmente el **interés legítimo**, artículo 6, apartado 1,
  letra f), en ver y registrar las propinas que recibe y en encontrarlas entre sus pagos. El
  nombre y el mensaje son opcionales, y puedes oponerte. De los pagos que no son propinas no
  guardamos nada.
- Limitación de frecuencia, Turnstile, cuotas por IP con hash y revocación de dispositivos:
  **interés legítimo**, artículo 6, apartado 1, letra f), en evitar que un servicio abierto y
  gratuito sea destruido por bots y fraude, y en mantener seguras las cuentas de los artistas.
- Registros del servidor: **interés legítimo** en operar y proteger el servicio.
- Estadísticas de visitas y correos ocasionales sobre el propio servicio: **interés legítimo**
  en saber si el proyecto se usa y en contar a sus usuarios lo que les afecta. Puedes oponerte
  a cualquiera de las dos cosas en cualquier momento.

No tienes ninguna obligación de darnos datos. Sin una cuenta, sencillamente no podemos
ofrecerte sincronización, y sin una clave de Stripe en uno de tus dispositivos la app no puede
conectar las propinas con tarjeta. No tomamos decisiones sobre ti por medios automatizados que
produzcan efectos jurídicos o te afecten significativamente de modo similar.

## Cómo se borra cada cosa

Esto importa más que cualquier promesa que pudiéramos hacer al respecto, así que aquí está
exactamente lo que existe hoy.

- **Tu clave de Stripe**: cerrar sesión la borra de ese dispositivo. Desconectar Stripe en la
  app la borra del dispositivo en el que lo haces; tus otros dispositivos conservan su copia
  hasta que la elimines ahí o cierres sesión. Solo borrar la clave en Stripe acaba con ella en
  todas partes.
- **El webhook**: cuando desconectas Stripe, eliminas una banda o borras tu cuenta en un
  dispositivo que tiene la clave, la app elimina el webhook de tu cuenta de Stripe. Mientras
  todavía conservemos una clave anterior, lo hace nuestro servidor en su lugar. Sin una clave,
  ninguno de los dos puede hacerlo, y la app te dice qué queda en Stripe para que lo borres tú.
  En cualquier caso borramos nuestra parte y rechazamos todo lo que Stripe siga enviando.
- **Sin cuenta**: elimina tus perfiles en la app y luego desinstálala. Si tenías una página de
  propinas, bórrala primero; de lo contrario, se borra tras 90 días de inactividad.
- **Una banda**: eliminar una banda en la app borra los datos de esa banda en la nube — sus
  ajustes, su secreto de firma, una clave de Stripe que todavía conservemos, sus sesiones, su
  historial de propinas, su página de propinas y sus entradas en el buzón de avisos — junto con
  la copia del dispositivo. Esto termina poco después de que la elimines.
- **Una página de propinas**: bórrala o regenérala en la app y queda eliminada del relé al
  instante, incluidas las propinas pendientes.
- **Las notificaciones push**: apágalas en un dispositivo y su token push se borra. El buzón de
  avisos se vacía junto con la banda o la cuenta.
- **Un dispositivo**: Ajustes → Seguridad lista tus dispositivos. Puedes revocar uno, o cerrar
  sesión en todos los demás. Cerrar sesión en todos los demás termina las otras sesiones; un
  único dispositivo revocado queda con la sesión cerrada la próxima vez que se conecta, y es
  entonces cuando se borra la clave de Stripe que tiene. Un dispositivo robado puede conservar
  la clave, así que borra también esa clave en Stripe.
- **Tu cuenta entera**: la app la borra, desde los ajustes de inicio de sesión de tu cuenta,
  junto con todas las bandas, páginas de propinas, historiales y dispositivos que contiene, los
  secretos de firma y cualquier clave de Stripe que todavía conservemos. Tus demás dispositivos
  salen entonces de la cuenta por sí solos y borran las claves de Stripe de esa cuenta: uno que
  tenga la app abierta, poco después; uno cerrado o sin conexión, la próxima vez que abras la
  app en él con conexión. Si no puedes entrar en la app, escribe a
  **[contact@live.tips](mailto:contact@live.tips)** y lo haremos a mano.
- **Lo que queda durante un tiempo**: los registros técnicos necesarios para terminar el
  borrado, para impedir que tus demás dispositivos escriban en una cuenta borrada y para
  ignorar mensajes repetidos de Stripe, durante unos días, y las copias de seguridad de la base
  de datos que pueda haber, hasta que caduquen. Los productos, los precios, los enlaces de
  petición de canción y los pagos que hay en la cuenta de Stripe del propio artista pertenecen
  al artista y permanecen ahí; el artista puede desactivar los enlaces en Stripe.
- **Cuentas sin usar**: no borramos una cuenta automáticamente porque no se use. Bórrala tú mismo o
  pídenos que lo hagamos.

## Si algo sale mal

Si datos personales que conservamos quedan expuestos de un modo que ponga en riesgo a las personas,
lo notificamos a la autoridad finlandesa de protección de datos en un plazo de 72 horas desde que
tengamos conocimiento de ello, y se lo comunicamos a las personas y a los artistas afectados sin
dilación indebida.

## Tus derechos

Puedes pedirnos que:

- te demos **una copia** de lo que tenemos sobre ti, o que lo **corrijamos**;
- lo **borremos**;
- **limitemos** el uso que hacemos de ello mientras se resuelve una cuestión;
- te entreguemos los datos que nos diste en un formato común, para que puedas **llevártelos a otro
  sitio**;
- dejemos de tratarlos, cuando nos basamos en el interés legítimo: tienes **derecho de oposición**.

Escribe a **[contact@live.tips](mailto:contact@live.tips)**. Es gratis, y respondemos **en el plazo
de un mes**. Podemos pedirte algo que demuestre que los datos son tuyos.

También puedes reclamar ante la autoridad de protección de datos del lugar donde vives. En Finlandia
es la **Oficina del Defensor de la Protección de Datos**,
[tietosuoja.fi](https://tietosuoja.fi/en/), P.O. Box 800, 00531 Helsinki, tietosuoja@om.fi.

En la práctica, casi todo está ya en tus manos: un artista puede borrar una página de propinas
o una banda desde la app en cualquier momento, las propinas de los fans no entregadas en una página
sin cuenta se eliminan en alrededor de una hora,
salvo que antes la página pase a una cuenta, y, si solo usas Stripe y nunca inicias sesión, nunca
llegamos a tener tus propinas.

## Menores

live.tips no está dirigido a menores. Una página de propinas está abierta a cualquiera, así que si un
menor ha dejado un nombre o un mensaje, escríbenos y ayudaremos a eliminarlo.

## Cambios

Actualizaremos esta página cuando cambie el software. Si un cambio es importante para ti, la app te lo
dice cuando la abres, antes de que el cambio surta efecto siempre que podamos. No enviamos correos
individuales sobre ello, salvo que la ley nos obligue. Como todo el proyecto es de código
abierto, **todas las versiones anteriores de esta política están en el historial público de
git** — puedes ver exactamente qué cambió y cuándo.

## Idioma

Esta política se publica en todos los idiomas que admite el sitio, por comodidad. Si una
traducción y la versión en inglés no coinciden, **la versión en inglés es la original**, pero la
diferencia nunca se usa para reducir tus derechos.
