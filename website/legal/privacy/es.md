---
title: Política de privacidad
description: live.tips no instala cookies propias, no tiene anuncios ni rastreo entre sitios, solo unas estadísticas de visitas básicas y sin cookies, y funciona sin ninguna cuenta. Si eliges iniciar sesión, aquí tienes exactamente qué se guarda, dónde, quién lo guarda y durante cuánto tiempo.
updated: 2026-12-23
updated_label: Última actualización 23 de diciembre de 2026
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
  live.tips.** Si inicias sesión, eso cambia: tu clave de Stripe se traslada a nuestro servidor y tus propinas pasan por nosotros, para que podamos ponerlas en tus otros dispositivos. Ese es el precio
  honesto de iniciar sesión, y se explica por completo más abajo.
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
- **El artista es el responsable del tratamiento de las propinas de sus fans**: los nombres, los
  mensajes, los importes y las peticiones de canciones. Nosotros los tratamos por cuenta del
  artista, como su encargado del tratamiento, conforme a nuestro
  [Acuerdo de tratamiento de datos](/es/dpa/). Si eres fan, puedes dirigirte al artista o a
  nosotros; le trasladamos lo que le concierne y le ayudamos a responder.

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
  nada más. Tu clave de Stripe se guarda igual que en cualquier otra cuenta, pero una cuenta de
  invitado no recibe notificaciones push.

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
| Tus **bandas** — nombres, ajustes del bote de propinas y de los métodos de pago, texto del cartel, metas y tu **lista de peticiones de canciones** | para que una banda exista en todos los dispositivos en los que inicies sesión |
| Los **ajustes de la app**, incluidas tus preferencias de notificación | para que un dispositivo que añadas ya esté configurado |
| **Registros de sesiones e historial de propinas** — incluidos **los nombres y los mensajes que los fans adjuntan a sus propinas**, y cualquier **canción que un fan haya pedido** | porque ese historial es exactamente lo que pediste ver en el otro dispositivo |
| La **sesión en directo** que se está ejecutando ahora mismo | para que una segunda pantalla pueda unirse al concierto de esta noche |
| Tus **dispositivos** — el nombre que cada uno se da a sí mismo («iPhone de Nikita»), su plataforma y su modelo, su idioma de interfaz, cuándo se vio por primera y última vez y (si activaste las notificaciones) un **token push** | para que Ajustes → Seguridad pueda listarlos, para que una notificación llegue al dispositivo correcto en el idioma correcto, y para que puedas revocar uno |
| Un pequeño **documento de perfil** — el nombre de cuenta que elegiste, qué proveedor usaste, qué versión de las condiciones aceptaste, en qué idioma y cuándo, y cuándo te mostró la app por primera vez un cambio en ellas | para que el selector de cuentas pueda etiquetarla, y para que podamos saber qué condiciones se te aplican |
| Un **buzón de avisos** — una lista limitada de propinas y peticiones de canciones recientes que llegaron mientras no había ninguna sesión en marcha | para que puedas ponerte al día de lo que te perdiste |

Y ahora lo importante, sin rodeos: **sin cuenta y solo con Stripe, el nombre y el mensaje de un
fan nunca llegan a nuestro servidor. Con cuenta, se guardan en los servidores de Google bajo el
uid del artista, como parte del historial sincronizado de ese mismo artista**, y — como explican
las dos secciones siguientes — **ahora es nuestro servidor el que los escribe ahí.** Ninguna otra
cuenta puede leerlos, y de ellos no se deriva nada. Como operador tenemos acceso técnico a la base
de datos, y lo usamos solo para operar, proteger y reparar el servicio. Los nombres y los mensajes
se eliminan a los **24 meses**; los importes permanecen mientras la banda exista.

Cerrar sesión devuelve el dispositivo al modo local. No borra los datos de la cuenta — véase
*Cómo se borra cada cosa*, más abajo.

#### Tu clave de Stripe, al iniciar sesión, se traslada a nuestro servidor

Este es el cambio más grande, y el que más vale la pena leer.

**Sin cuenta, tu clave restringida de Stripe nunca sale de tu dispositivo.** Ese es el Modo
uno, y no ha cambiado.

**Al iniciar sesión, sí sale — hacia nosotros.** La clave se cifra (una clave AES-256 por
secreto, envuelta a su vez por Google Cloud KMS) y se guarda en nuestro servidor, donde
**ninguna cuenta puede volver a leerla, ni siquiera la tuya**. Nuestras Cloud Functions pueden
descifrarla: así es como hablan con Stripe en tu nombre, y es lo único para lo que la usan. No
se vuelve a entregar nunca a un dispositivo.

Como la clave vive ahora con nosotros, **tu app llega a Stripe a través de nuestro servidor**,
mediante una lista estrecha y fija de operaciones: crear tu enlace de propina, generar un
enlace de petición de canción y leer tus propias propinas. Durante una sesión, las propinas
pasan por nuestro servidor de camino a tu pantalla y se guardan en el historial de tu cuenta
(véase más abajo). Si además tu clave tiene el permiso de webhooks de Stripe, que nosotros no
pedimos, registramos un webhook en tu cuenta de Stripe, y entonces Stripe nos avisa
directamente de cada propina, también entre una sesión y otra.

Así que, dicho sin eufemismos: **para una cuenta con sesión iniciada ahora hay un servidor de
live.tips en el camino entre Stripe y tu historial.** Seguimos sin tocar nunca el dinero — una
propina con tarjeta se crea contra tu cuenta de Stripe, se asienta en tu saldo de Stripe y se
abona según tu calendario de Stripe, exactamente como antes. Lo que cambió es el camino de los
*datos*, no el del *dinero*. Si nunca inicias sesión, nada de esto se aplica y la app sigue
hablando directamente con `api.stripe.com` y con nadie más.

#### Añadir un dispositivo con un código QR

Para añadir un dispositivo muestras un código QR desde un dispositivo en el que ya has iniciado
sesión. El código es aleatorio, **de un solo uso, y caduca a los dos minutos**, y el nuevo
dispositivo no recibe nada hasta que tocas *confirmar* en el antiguo. Mientras ese apretón de
manos está abierto, conservamos el código, el nombre que el nuevo dispositivo se dio a sí mismo
y su plataforma — y el registro se borra cuando caduca. Un código QR fotografiado no sirve de
nada sin tu toque de confirmación.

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

Cloud Firestore, nuestras Cloud Functions y la clave de Cloud KMS que envuelve tu secreto de Stripe
están alojadas en la **Unión Europea** — la base de datos en la multirregión `eur3` de Google, las
funciones y el anillo de claves en `europe-west1`.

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
- **Con sesión iniciada**, la clave vive en nuestro servidor (cifrada, como se ha explicado), y
  la app lee las propinas a través de ese servidor. Si la clave permite webhooks, Stripe
  también nos informa directamente de cada propina. Las propinas se conservan en el propio
  historial de Firestore de ese artista. **En este modo sí hay un servidor de live.tips en el
  camino** — para los datos de la propina, nunca para el dinero. El nombre y el mensaje de un
  fan, si dejó alguno, viajan con la propina hasta el propio historial de ese artista y ahí se
  detienen.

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
  servidor, y se vacía en unos 70 minutos.** Para detectar los toques dobles conservamos además una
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
| **Google (Firebase)** | Las cuentas, los datos sincronizados de un artista con sesión iniciada, la clave de Stripe cifrada, el relé, los tokens push y su entrega, los registros del servidor | La cuenta opcional, el relé opcional y las notificaciones push |
| **Google Cloud KMS** | La clave que envuelve el secreto de Stripe de un artista con sesión iniciada (nunca el secreto en claro) | Mantener ilegible en reposo la clave de Stripe guardada |
| **Apple** | Tu inicio de sesión, si usas Iniciar sesión con Apple, y las notificaciones push en los dispositivos Apple | Inicio de sesión y push |
| **Servicios de tipos de cambio** (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`) | La dirección IP del dispositivo que pide los tipos del día | Mostrar los importes en una sola moneda |
| **Stripe** | Los datos de pago del fan, como responsable independiente; y, para un artista con sesión iniciada, las peticiones que nuestro servidor hace con su clave y los eventos de propina que se envíen a nuestro webhook | Las propinas con tarjeta |
| **Cloudflare** | La IP y el user-agent de quien cargue este sitio web; las estadísticas de visitas descritas más arriba; y la IP del fan, para la comprobación de Turnstile en la página de propinas. Y nuestro DNS. | Entregar y proteger el sitio web, contar las visitas, mantener a los bots fuera del formulario de propinas |
| **Resend** | La dirección de correo, el nombre y el texto de un mensaje que enviamos a un usuario con sesión iniciada | Enviar correo desde live.tips |
| **GitHub** | La IP y el user-agent de quien cargue este sitio web | Alojar el sitio web |
| **El servicio de push de tu navegador / teléfono** (p. ej., el de Google para Chrome) | Un token push y el contenido de la notificación, si activaste las notificaciones | Entregar las notificaciones push |
| **Revolut / MobilePay / Monzo** | Lo que el fan haga en su propia app, incluida la nota de pago | Esos métodos de pago |

No vendemos nada a nadie, y no hay nadie más en esa lista.

## Base jurídica, por si la necesitas (RGPD)

- Gestionar una cuenta que has pedido, sincronizar tus propios datos en tus propios
  dispositivos, custodiar tu clave de Stripe, ejecutar el relé para un artista que lo activó y
  enviar una push que activaste: **ejecución de un contrato** con el artista, artículo 6, apartado
  1, letra b).
- Mostrar la propina de un fan en la pantalla del artista y conservarla en el historial del
  artista: **interés legítimo**, artículo 6, apartado 1, letra f). El interés es el del artista, en
  ver y registrar las propinas que recibe. El nombre y el mensaje son opcionales, y puedes
  oponerte.
- Limitación de frecuencia, Turnstile, cuotas por IP con hash y revocación de dispositivos:
  **interés legítimo**, artículo 6, apartado 1, letra f), en evitar que un servicio abierto y
  gratuito sea destruido por bots y fraude, y en mantener seguras las cuentas de los artistas.
- Registros del servidor: **interés legítimo** en operar y proteger el servicio.
- Estadísticas de visitas y correos ocasionales sobre el propio servicio: **interés legítimo**
  en saber si el proyecto se usa y en contar a sus usuarios lo que les afecta. Puedes oponerte
  a cualquiera de las dos cosas en cualquier momento.

No tienes ninguna obligación de darnos datos. Sin una cuenta, sencillamente no podemos ofrecerte
sincronización, y sin tu clave de Stripe no podemos mostrar propinas con tarjeta. No tomamos
decisiones sobre ti por medios automatizados que produzcan efectos jurídicos o te afecten
significativamente de modo similar.

## Cómo se borra cada cosa

Esto importa más que cualquier promesa que pudiéramos hacer al respecto, así que aquí está
exactamente lo que existe hoy.

- **Sin cuenta**: elimina tus perfiles en la app y luego desinstálala. Si tenías una página de
  propinas, bórrala primero; de lo contrario, se borra tras 90 días de inactividad.
- **Una banda**: eliminar una banda en la app borra los datos de esa banda en la nube — sus
  ajustes, sus claves, sus sesiones, su historial de propinas, su página de propinas y sus entradas
  en el buzón de avisos — junto con la copia del dispositivo. Esto termina poco después de que la
  elimines.
- **Una página de propinas**: bórrala o regenérala en la app y queda eliminada del relé al
  instante, incluidas las propinas pendientes.
- **Las notificaciones push**: apágalas en un dispositivo y su token push se borra. El buzón de
  avisos se vacía junto con la banda o la cuenta.
- **Un dispositivo**: Ajustes → Seguridad lista tus dispositivos. Puedes revocar uno, o cerrar
  sesión en todos los demás. Cerrar sesión en todos los demás termina las otras sesiones; un único
  dispositivo revocado queda con la sesión cerrada la próxima vez que se conecta.
- **Tu cuenta entera**: la app la borra, desde los ajustes de inicio de sesión de tu cuenta,
  junto con todas las bandas, páginas de propinas, historiales y dispositivos que contiene, la
  clave de Stripe que guardamos y cualquier webhook que hayamos añadido. Si no puedes entrar en
  la app, escribe a **[contact@live.tips](mailto:contact@live.tips)** y lo haremos a mano.
- **Lo que queda durante un tiempo**: los registros técnicos necesarios para terminar el borrado y
  para ignorar mensajes repetidos de Stripe, durante unos días, y las copias de seguridad de la base
  de datos que pueda haber, hasta que caduquen. Los productos, los precios, los enlaces de petición
  de canción y los pagos que hay en la cuenta de Stripe del propio artista pertenecen al artista y
  permanecen ahí; el artista puede desactivar los enlaces en Stripe.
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
sin cuenta se eliminan en alrededor de una hora y, si solo usas Stripe y nunca inicias sesión, nunca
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
