---
title: Informativa sulla privacy
description: live.tips non imposta cookie propri, non ha pubblicità e non traccia nessuno da un sito all'altro, ha solo statistiche di visita essenziali e senza cookie, e funziona senza alcun account. Se scegli di accedere, ecco esattamente cosa viene conservato, dove, da chi e per quanto tempo.
updated: 2026-12-23
updated_label: Ultimo aggiornamento 23 dicembre 2026
---

live.tips è un barattolo delle mance open source per artisti. È gestito da **Nikita Rabykin**,
uno sviluppatore individuale in Finlandia, non una società. Se qualcosa di quanto segue ti
interessa, scrivi a **[contact@live.tips](mailto:contact@live.tips)** — a quell'indirizzo
risponde una persona.

Questa informativa è onesta anche nelle parti noiose. Preferiamo dire «conserviamo il tuo nome
finché conservi la band» piuttosto che sostenere di non conservare nulla e sbagliarci.

## La versione breve

- **L'account è facoltativo.** L'app funziona senza alcun account, e questa è tuttora
  l'impostazione predefinita. Se vuoi le tue band e il tuo storico su un secondo dispositivo,
  puoi accedere — e allora una parte di tutto ciò viene conservata su un server, e più di prima.
  Cosa e come è spiegato qui sotto.
- **Noi non impostiamo cookie.** Cloudflare, che protegge il sito, può impostare un cookie di
  sicurezza strettamente necessario. Le pagine di pagamento di Stripe usano i cookie di Stripe.
- **Statistiche di visita essenziali, e nient'altro.** Usiamo Cloudflare Web Analytics per vedere
  all'incirca quante persone ci visitano. Non imposta cookie e non ti segue su altri siti. Non c'è
  pubblicità.
- **Se effettui l'accesso, possiamo vedere il tuo indirizzo email.** Con Accedi con Apple puoi
  nasconderlo. Lo usiamo solo per scriverti a proposito del servizio stesso, mai per marketing.
- **Non tocchiamo mai il tuo denaro.** Le mance vanno dritte dal fan all'account Stripe,
  Revolut, MobilePay o Monzo dell'artista. Non esiste alcun saldo live.tips, mai.
- **Senza account e con il solo Stripe, la tua chiave e le tue mance non raggiungono mai un
  server live.tips.** Se effettui l'accesso, questo cambia: la tua chiave Stripe si sposta sul
  nostro server e le tue mance passano da noi, così da poterle mettere sui tuoi altri
  dispositivi. È questo il costo onesto dell'accesso, ed è spiegato per intero qui sotto.
- **Le notifiche push sono una novità, facoltative e solo per gli account con accesso effettuato.**
  Nulla viene inviato a un dispositivo che non le ha mai attivate, e a un dispositivo senza account
  non ne viene inviata nessuna.
- I server che gestiamo sono sul Firebase di Google. Esistono se un artista attiva Revolut,
  MobilePay o Monzo — oppure se effettua l'accesso. L'accesso in sé (Firebase Authentication)
  viene trattato negli **Stati Uniti**.

## Chi è responsabile di cosa

- **Noi siamo il titolare del trattamento** (chi decide perché e come vengono usati i dati) per
  gli account e i dispositivi, per la sicurezza e le misure anti-abuso, per le statistiche di
  visita e per le email a proposito del servizio.
- **L'artista è il titolare del trattamento per le mance dei suoi fan**: i nomi, i messaggi, gli
  importi e le richieste di brani. Noi li trattiamo per l'artista, come suo responsabile del
  trattamento, in base al nostro [Accordo sul trattamento dei dati](/it/dpa/). Se sei un fan,
  puoi contattare l'artista o noi; noi inoltriamo all'artista ciò che lo riguarda e lo aiutiamo a
  rispondere.

## Questo sito

Il sito è statico ed è ospitato su **GitHub Pages**. In quanto host, GitHub riceve l'indirizzo IP
e lo user-agent del browser di chiunque carichi una pagina — è la normale registrazione dei log
di un server web, avviene prima che il nostro codice entri in funzione e non possiamo disattivarla.
GitHub li tratta secondo la propria
[informativa sulla privacy](https://docs.github.com/en/site-policy/privacy-policies/github-privacy-statement).
Noi non leggiamo quei log e GitHub non ce li mostra.

Il sito viene distribuito tramite **Cloudflare**, che quindi vede anch'esso l'indirizzo IP e lo
user-agent del browser di ogni richiesta, e filtra il traffico malevolo. Per distinguere le
persone dai bot, Cloudflare può eseguire un piccolo controllo nel tuo browser e impostare un
**cookie di sicurezza strettamente necessario** (come `cf_clearance` o `__cf_bm`). Noi non
possiamo leggervi nulla su di te.

Al di là degli script di Cloudflare stessa per la sicurezza e la velocità, queste pagine caricano
**una sola cosa da terzi**: il piccolo script di Cloudflare Web Analytics descritto qui sotto.
Font, icone e immagini sono serviti da live.tips stesso. Non c'è Google Analytics, non c'è un tag
manager, non c'è alcun pixel pubblicitario, non c'è alcun widget incorporato.

### Statistiche di visita

Usiamo **Cloudflare Web Analytics** perché vogliamo sapere se qualcuno usa davvero questo progetto.
Funziona su questo sito e nella **versione browser** dell'app, che viene servita dallo stesso
indirizzo. Ci dice, in totali: quante visite ci sono state, quali pagine sono state aperte, da quale
sito è arrivata una visita, il paese, il tipo di browser, di sistema e di dispositivo, e quanto
velocemente si sono caricate le pagine. Le pagine delle mance che i fan aprono su `tip.live.tips`
non lo contengono.

Non imposta cookie, non memorizza nulla nel tuo browser e non ti traccia su altri siti web. Non
colleghiamo queste statistiche al tuo account, e non includono mai le tue mance, la tua chiave
Stripe o qualsiasi cosa tu digiti. Se preferisci che la tua visita non venga conteggiata, un blocco
dei contenuti che blocchi `cloudflareinsights.com` lo ferma, e tutto continua a funzionare.

Queste pagine del sito memorizzano **due valori nel `localStorage` del tuo browser**, entrambi
impostati da te, entrambi leggibili solo da questo indirizzo e nessuno dei due inviato mai da
nessuna parte (la versione browser dell'app memorizza di più; vedi *Modalità uno*):

| Chiave | Cosa ricorda |
| --- | --- |
| `lt-landing-theme` | se hai scelto colori chiari, scuri o automatici |
| `lt-langbar-dismissed` | che hai chiuso il banner «disponibile anche nella tua lingua» |

Svuotare l'archiviazione del browser li cancella. Non sono cookie, non vengono condivisi
e non identificano nessuno.

## L'app ha due modalità, e la differenza è tutta la storia

Tutto ciò che segue dipende da una sola domanda: **hai effettuato l'accesso?**

### Modalità uno — nessun account. Ancora quella predefinita, ancora invariata.

L'app gira **sul dispositivo dell'artista**, e tutto ciò che sa vive lì:

- La **chiave Stripe con permessi limitati** è salvata nel portachiavi del dispositivo (Keychain
  di iOS/macOS, Keystore di Android) e viene inviata soltanto a `api.stripe.com`. **Nella
  versione browser non c'è alcun portachiavi:** la chiave è conservata nell'archiviazione propria
  di quel browser, che offre una protezione più debole. Usa la versione browser solo su un
  dispositivo di cui ti fidi e, quando puoi, preferisci un'app installata.
- **Storico delle mance, storico delle sessioni, l'obiettivo, l'elenco delle richieste di brani e
  le impostazioni dell'app** sono salvati nell'archiviazione locale del dispositivo. Questo include
  i nomi e i messaggi che i fan allegano alle loro mance.
- **Rimuovi i tuoi profili nell'app prima di disinstallarla.** Sui dispositivi Apple la chiave
  può restare nel portachiavi dopo la disinstallazione, e su Android il tuo backup Google può
  includere i dati dell'app. Puoi anche revocare la chiave in Stripe in qualsiasi momento. Non
  c'è alcun backup nel cloud dalla nostra parte.

**Con il solo Stripe, noi non riceviamo mai nulla di tutto ciò.** Se attivi Revolut, MobilePay o
Monzo, viene creata una pagina delle mance sul nostro server, vedi *Il relay*. L'app in sé non
contiene alcun SDK di analytics, alcuno strumento di segnalazione dei crash e alcun codice
pubblicitario — nessuno, nemmeno disattivato. L'unica aggiunta è nella **versione browser**, dove
la pagina che carica l'app contiene le statistiche di visita descritte in *Questo sito*. (Le
notifiche push esistono, ma sono una funzione riservata a chi ha effettuato l'accesso e sono
disattivate finché non le attivi — vedi *Modalità due*. A un dispositivo senza account non ne
viene mai inviata nessuna.)

Tre precisazioni, perché tutto questo resti esattamente vero:

- L'app scarica i **tassi di cambio delle valute** una volta al giorno da API pubbliche
  (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`). Sono semplici richieste
  di un elenco pubblico di tassi. Non trasportano alcuna informazione su di te, sull'artista
  o su qualsiasi mancia — ma, come qualsiasi richiesta web, rivelano il tuo indirizzo IP
  a quei servizi.
- Se usi la **versione browser** dell'app, il tuo browser la scarica dal nostro host statico, e
  valgono le statistiche di visita (vedi *Questo sito* qui sopra).
- L'app include il software **Firebase** di Google, che si avvia insieme all'app anche se non
  effettui mai l'accesso. La versione browser carica quel software, e il motore che disegna
  l'app, dai server di Google (`gstatic.com`), quindi Google vede il tuo indirizzo IP. Non riceve
  alcuna mancia né alcuna chiave Stripe.

### Modalità due — hai effettuato l'accesso. Allora alcuni dati lasciano il dispositivo, di proposito.

Accedere è un atto deliberato. Nulla ti fa accedere al posto tuo, e nulla dell'app smette di
funzionare se non lo fai mai. Accedi perché vuoi un secondo dispositivo: il telefono in tasca
e il tablet sul palco che mostrano la stessa serata, le stesse band, lo stesso storico.

Questo funziona solo se un server li conserva. **E infatti li conserva, ed è questo il prezzo
onesto del secondo dispositivo.**

Il server è **Firebase**, cioè Google. Ci sono tre modi per avere un account:

- **Accedi con Apple** o **Accedi con Google** — Firebase Auth riceve ciò che il provider gli
  passa: un identificativo utente (uid) e, di solito, un indirizzo email e un nome. (Con Apple
  puoi nascondere la tua email; in quel caso Apple ci dà un indirizzo relay al suo posto, e ci
  passa il tuo nome soltanto la primissima volta che effettui l'accesso.)
- **Un account ospite** — un account anonimo, senza email e senza nome. Si sincronizza e può essere
  revocato, ma se perdi il dispositivo non c'è nulla con cui recuperarlo. È un uid e niente più. La
  tua chiave Stripe viene conservata allo stesso modo che per qualsiasi altro account, ma un account
  ospite non riceve notifiche push.

**Possiamo vedere quell'indirizzo email e quel nome.** Compaiono nella nostra console Firebase,
nell'elenco degli account. Li usiamo per far funzionare il tuo account e, raramente, per scriverti a
proposito del servizio stesso: un problema che ti riguarda, un cambiamento importante o una domanda
sul fatto che il servizio debba continuare o meno. Non inviamo marketing né newsletter, e non diamo
l'indirizzo a nessuno tranne che alle società che recapitano il messaggio per noi (vedi *Chi tratta
cosa*). Se non vuoi ricevere queste email, dillo in una risposta e smetteremo.

Una volta effettuato l'accesso, l'account riceve un proprio angolo privato del database **Cloud
Firestore** di Google, all'indirizzo `users/<your uid>/`. Le regole di sicurezza concedono
quell'angolo a quell'uid **e a nessun altro** — nessun altro account può leggerlo, nemmeno
provando a indovinare gli URL. Al suo interno:

| Cosa | Perché si trova lì |
| --- | --- |
| Le tue **band** — nomi, impostazioni del barattolo delle mance e dei metodi di pagamento, testo del poster, obiettivi e il tuo **elenco delle richieste di brani** | perché una band esista su ogni dispositivo da cui accedi |
| **Impostazioni dell'app**, incluse le tue preferenze di notifica | perché un dispositivo che aggiungi sia già configurato |
| **Registri delle sessioni e storico delle mance** — inclusi **i nomi e i messaggi che i fan allegano alle loro mance** e qualsiasi **brano richiesto da un fan** | perché quello storico è esattamente ciò che hai chiesto di vedere sull'altro dispositivo |
| La **sessione dal vivo** in corso in questo momento | perché un secondo schermo possa unirsi al set di stasera |
| I tuoi **dispositivi** — il nome che ciascuno si dà («iPhone di Nikita»), la sua piattaforma e il modello, la sua lingua dell'interfaccia, quando è stato visto la prima e l'ultima volta e (se hai attivato le notifiche) un **token push** | perché Impostazioni → Sicurezza possa elencarli, perché una notifica raggiunga il dispositivo giusto nella lingua giusta e perché tu possa revocarne uno |
| Un piccolo **documento di profilo** — il nome dell'account che hai scelto, il provider che hai usato, quale versione dei termini hai accettato, in quale lingua e quando, e quando l'app ti ha mostrato per la prima volta una loro modifica | perché il selettore degli account possa etichettarlo e perché noi possiamo sapere quali termini si applicano a te |
| Un **feed della campanella** — un elenco limitato di mance e richieste di brani recenti arrivate mentre non era in corso alcun set | perché tu possa recuperare ciò che ti sei perso |

E ora la parte importante, detta chiaramente: **senza account e con il solo Stripe, il nome e il
messaggio di un fan non raggiungono mai il nostro server. Con un account, vengono conservati sui
server di Google sotto l'uid dell'artista, come parte dello storico sincronizzato di
quell'artista**, ed — come spiegano le prossime due sezioni — **è ora il nostro server a
scriverli lì.** Nessun altro account può leggerli e da essi non viene ricavato nulla. In quanto
gestori abbiamo accesso tecnico al database, e lo usiamo solo per far funzionare, mettere in
sicurezza e riparare il servizio. I nomi e i messaggi vengono rimossi dopo **24 mesi**; gli
importi restano finché resta la band.

Uscire dall'account riporta il dispositivo alla modalità locale. Non cancella i dati dell'account
— vedi *Cancellare le cose*, qui sotto.

#### La tua chiave Stripe, quando effettui l'accesso, si sposta sul nostro server

Questo è il cambiamento più grande, e quello che vale di più la pena leggere.

**Senza account, la tua chiave Stripe con permessi limitati non lascia mai il tuo dispositivo.**
È la Modalità uno, ed è invariata.

**Quando effettui l'accesso, invece lo lascia — verso di noi.** La chiave viene cifrata (una chiave
AES-256 per singolo segreto, a sua volta protetta da Google Cloud KMS) e conservata sul nostro
server, dove **nessun account può rileggerla, nemmeno il tuo**. Le nostre Cloud Functions possono
decifrarla: è così che dialogano con Stripe per tuo conto, ed è l'unica cosa per cui la usano. Non
viene mai più consegnata a un dispositivo.

Poiché la chiave ora vive da noi, **la tua app raggiunge Stripe attraverso il nostro server**,
usando un elenco ristretto e fisso di operazioni: creare il tuo link delle mance, generare un link
per le richieste di brani e leggere le tue stesse mance. Durante un set, le mance passano dal nostro
server prima di arrivare sul tuo schermo e vengono salvate nello storico del tuo account (vedi
sotto). Se la tua chiave ha anche il permesso di Stripe per i webhook, che noi non chiediamo,
registriamo un webhook sul tuo account Stripe, e Stripe ci comunica allora ogni mancia direttamente,
anche tra un set e l'altro.

Quindi, detto senza eufemismi: **per un account con accesso effettuato c'è ora un server live.tips
nel percorso tra Stripe e il tuo storico.** Continuiamo a non toccare mai il denaro — una mancia con
carta viene creata sul tuo account Stripe, si deposita sul tuo saldo Stripe e viene versata secondo
il tuo calendario Stripe, esattamente come prima. Ciò che è cambiato è il percorso dei *dati*, non
quello del *denaro*. Se non effettui mai l'accesso, nulla di tutto ciò ti riguarda e l'app parla
ancora direttamente con `api.stripe.com` e con nessun altro.

#### Aggiungere un dispositivo con un QR code

Per aggiungere un dispositivo mostri un QR code da un dispositivo che ha già effettuato l'accesso.
Il codice è casuale, **usabile una volta sola e scade in due minuti**, e il nuovo dispositivo non
riceve nulla finché non tocchi *conferma* su quello vecchio. Mentre quella stretta di mano è
aperta conserviamo il codice, il nome che il nuovo dispositivo si è dato e la sua piattaforma —
e il record viene cancellato alla scadenza. Un QR code fotografato non serve a nulla senza il
tuo tocco di conferma.

## Richieste di brani

Una band può attivare le **richieste di brani**: i fan scelgono allora un brano dall'elenco
dell'artista e, facoltativamente, pagano per farlo salire nella coda. Una richiesta è semplicemente
una mancia che porta con sé anche **quale brano** è stato chiesto — quindi qui valgono anche lo
stesso nome e messaggio che un fan può allegare a una mancia, ed è memorizzata e conservata
esattamente come qualsiasi altra mancia (vedi sotto). La coda pubblica che un fan vede mostra
soltanto i **totali per brano** — quanto ha raccolto un brano e dov'è collocato — e non riporta
**alcun nome di fan**. Senza account, l'intero elenco delle richieste di brani e il suo storico
vivono soltanto sul dispositivo.

## Notifiche push

Quando hai effettuato l'accesso, l'app può inviarti una **notifica push** — ma solo se la attivi,
dispositivo per dispositivo, e solo dopo che il sistema operativo del tuo dispositivo concede il
permesso. Esiste per una cosa sola: una mancia o una richiesta di brano che arriva **mentre non
stai conducendo un set**, così da venire a sapere della mancia che altrimenti ti saresti perso.
Una mancia che arriva mentre il tuo palco è dal vivo non invia nulla — la stai già guardando.

- Per consegnare una push, il **Firebase Cloud Messaging (FCM)** di Google ha bisogno di un
  **token push** per il dispositivo. Sui dispositivi Apple il messaggio passa anche da Apple.
  Conserviamo il token, e la lingua dell'interfaccia del dispositivo, nel record del dispositivo
  stesso sotto il tuo account, e viene cancellato nel momento in cui disattivi le notifiche,
  revochi il dispositivo o esci dall'account. I token morti vengono rimossi automaticamente.
- La notifica in sé dice cosa è arrivato — un importo, e il nome di un fan o il titolo di un brano
  se ne hanno lasciato uno. Lo stesso breve elenco è conservato nel **feed della campanella** del
  tuo account, limitato alle cento voci più recenti, così da poter scorrere all'indietro tra ciò
  che è arrivato mentre eri via.
- Sul web, consegnare una push richiede un piccolo **service worker** alla radice del sito e
  l'SDK di messaggistica Firebase, che il tuo browser scarica da Google (`gstatic.com`) la prima
  volta. La push web viene poi trasportata dal servizio push del tuo browser stesso (per Chrome,
  quello di Google). Nessun token push viene conservato da noi a meno che tu non abbia attivato
  le notifiche.
- **Un account ospite e un dispositivo senza account non ricevono alcuna push**, perché una push ha
  bisogno di un account a cui possiamo consegnarla e di un token che hai scelto di dare.

## Dove vive fisicamente tutto questo

Cloud Firestore, le nostre Cloud Functions e la chiave Cloud KMS che protegge il tuo segreto
Stripe sono ospitati nell'**Unione europea** — il database nella multiregione `eur3` di Google,
le funzioni e il key ring in `europe-west1`.

**Firebase Authentication gira negli Stati Uniti.** Se effettui l'accesso, il tuo identificativo
utente e, a meno che tu non sia un ospite, il tuo indirizzo email e il tuo nome vengono trattati
lì. Firebase Cloud Messaging, che trasporta le notifiche push, può trattare i dati ovunque Google
abbia delle strutture. Resend, che trasporta le nostre email, conserva i suoi dati negli Stati
Uniti. Cloudflare e GitHub operano attraverso server in tutto il mondo.

Questi trasferimenti si basano sul **quadro UE-USA per la protezione dei dati** (Data Privacy
Framework) quando la società è certificata e, negli altri casi, sulle **clausole contrattuali
tipo** della Commissione europea contenute nei termini sul trattamento dei dati di quella
società. Scrivici se vuoi sapere dove leggerli.

Google agisce come nostro responsabile del trattamento ai sensi dei [termini su privacy e
sicurezza di Firebase](https://firebase.google.com/support/privacy) e della propria [privacy
policy](https://policies.google.com/privacy). Come qualsiasi grande fornitore, Google può
coinvolgere infrastrutture fuori dall'UE per assistenza e sicurezza; questo è disciplinato da
quei termini, non da noi. Le notifiche push, una volta consegnate a Firebase Cloud Messaging e al
servizio push del tuo browser o telefono, viaggiano sull'infrastruttura di quelle società per
raggiungere il tuo dispositivo.

## Stripe

Quando un fan paga con carta, si trova sulla pagina di pagamento di **Stripe**, non sulla nostra.
Stripe raccoglie e tratta i suoi dati di pagamento come titolare autonomo, ai sensi della
[Privacy Policy di Stripe](https://stripe.com/privacy). Noi non vediamo mai i numeri delle carte.

L'app considera mance anche i pagamenti con lettore di carte incassati sullo stesso account
Stripe; quei pagamenti, senza nome, compaiono quindi nello storico dell'artista.

Come le tue mance ti raggiungono dipende dalla modalità:

- **Senza account**, l'app dell'artista legge le sue mance da Stripe usando la chiave con permessi
  limitati dell'artista stesso — direttamente dal dispositivo a `api.stripe.com`. **Non c'è alcun
  server live.tips su quel percorso.**
- **Con l'accesso effettuato**, la chiave vive sul nostro server (cifrata, come sopra), e l'app
  legge le mance attraverso quel server. Se la chiave consente i webhook, anche Stripe ci segnala
  direttamente ogni mancia. Le mance sono conservate nello storico Firestore di quell'artista
  stesso. **In questa modalità c'è un server live.tips nel percorso** — per i dati della mancia, mai
  per il denaro. Il nome e il messaggio di un fan, se ne ha lasciati, viaggiano con la mancia nello
  storico di quell'artista stesso e si fermano lì.

## Il relay — solo se Revolut, MobilePay o Monzo sono attivi

Le configurazioni solo-Stripe senza account non lo toccano mai.

Revolut, MobilePay e Monzo non offrono ad un'app alcun modo di confermare che un pagamento sia
avvenuto, perciò quelle mance passano attraverso un piccolo relay open source che gestiamo su
**Firebase** — Cloud Functions e Firestore in `europe-west1`, con la pagina delle mance per il
fan servita da **`tip.live.tips/t/<id>`**. Non tocca mai il denaro. Per permettere al tuo
dispositivo di gestire la pagina, l'app crea un **identificativo utente anonimo** in Firebase
Authentication, senza nome e senza email. Ecco tutto ciò che il relay gestisce.

### Cosa memorizza l'artista

La creazione di una pagina delle mance memorizza il **nome pubblico dell'artista, il suo messaggio
pubblico, la sua valuta e gli identificativi di pagamento che ha scelto di pubblicare** (il suo link
di pagamento Stripe, il nome utente Revolut, il Box ID di MobilePay, il nome utente Monzo) e, se le
richieste di brani sono attive, **il suo elenco pubblico di brani e i relativi prezzi per brano**.
Si tratta comunque tutto di informazioni che l'artista sta deliberatamente pubblicando per i fan.

- **Conservazione: una pagina delle mance senza un account dietro viene cancellata
  automaticamente dopo 90 giorni di inattività.** Una pagina delle mance che appartiene a un
  account con accesso effettuato vive quanto la band a cui appartiene.
- L'artista può cancellarla **immediatamente** dall'app, in qualsiasi momento.
- Non vengono mai raccolti qui indirizzi email, password, nomi legali o dati bancari.
- Il segreto della pagina è memorizzato **solo come hash**. Non potremmo dirti il segreto
  nemmeno se ce lo chiedessi; possiamo soltanto verificarne uno.

### Cosa invia un fan

Il modulo della mancia chiede un **importo** e, facoltativamente, un **nome** e un **messaggio**
— e, per una richiesta di brano, quale brano. Il modulo è tutto qui. Nessuna email, nessun numero
di telefono, nessun account. Puoi lasciare una mancia senza nome e senza messaggio; se li ometti
non succede nulla. Entrambi possono essere mostrati su uno schermo davanti a un pubblico, quindi
ti preghiamo di non scrivere nulla di sensibile su di te o su chiunque altro.

Dove va quel testo scritto dal fan, e per quanto tempo, dipende dal fatto che l'artista abbia
effettuato l'accesso:

- **Se dietro la pagina delle mance non c'è alcun account**, la mancia viene scritta in una
  **coda di consegna** — un singolo documento che esiste per essere consegnato allo schermo
  dell'artista. Quando lo schermo mostra la mancia, **il dispositivo dell'artista cancella quel
  documento.** La cancellazione *è* la conferma di ricezione. Se lo schermo dell'artista è
  offline — telefono bloccato, niente segnale — la mancia **resta in quella coda per circa
  un'ora**, così da non andare semplicemente perduta, e passa nel momento in cui lo schermo si
  riconnette. Se nessuno si riconnette, viene **cancellata senza essere vista**, ripulita a
  intervalli programmati. Per un artista senza account, **quella coda è l'unico posto in cui un
  testo scritto da un fan viene memorizzato sul nostro server, e viene svuotata entro circa 70
  minuti.** Per individuare i doppi tocchi conserviamo anche un'impronta unidirezionale di una
  mancia finché non arriva la mancia successiva o la pagina non viene cancellata.
- **Se la pagina delle mance appartiene a un account con accesso effettuato**, non c'è alcuna
  coda. Il nostro server scrive la mancia **direttamente nello storico di quell'artista stesso**
  sotto il suo uid — nella sessione di stasera se è in corso un set, oppure nell'archivio della
  band se non lo è. Lì resta **finché resta la band**, salvo che **il tuo nome e il tuo messaggio
  vengono rimossi dopo 24 mesi**. Le mance con carta sono conservate nello stesso storico. Il
  fornitore di servizi di pagamento dell'artista conserva le proprie registrazioni.
- Il tuo nome e il tuo messaggio vengono inoltre inseriti nella **causale del pagamento** che si apre
  in Revolut, MobilePay o Monzo — è così che l'artista sa chi ha lasciato la mancia. Quelle società
  li trattano poi secondo le proprie informative sulla privacy.
- Il relay non conserva **alcuno storico delle mance tra artisti diversi**. Non può mostrare a te,
  a noi o a chiunque altro un elenco di chi ha lasciato una mancia a chi tra artisti diversi.

### Indirizzi IP e misure anti-abuso

Un modulo aperto, a cui chiunque può inviare dati, ha bisogno di una qualche protezione dai bot,
perciò:

- Il tuo indirizzo IP viene inviato a **Cloudflare Turnstile** — un controllo anti-bot che gira
  sulla pagina delle mance — per verificare che tu non sia un bot. Turnstile è un prodotto di
  Cloudflare ed è usato al posto di un CAPTCHA che ti profila. Il relay in sé gira su Firebase. Vedi
  la [Privacy Policy di Cloudflare](https://www.cloudflare.com/privacypolicy/).
- Il tuo IP viene usato anche per **limitare la frequenza** delle richieste — inviare una mancia,
  creare una pagina delle mance, riscattare un codice di aggiunta dispositivo. Ciò che
  memorizziamo per questo è un **hash crittografico dell'IP con sale**, mai l'IP stesso, per
  circa **tre ore**, e poi viene eliminato. Il sale è un segreto del server: senza di esso il
  codice si rifiuta di memorizzare alcunché, piuttosto che conservare un hash reversibile.
- I **log operativi di Google** registrano i dettagli tecnici delle richieste al relay — URL,
  tempi, stato — per un tempo limitato. Il nostro codice non registra alcun nome, alcun
  messaggio, alcun segreto e alcun header; alcune voci contengono l'identificativo interno di un
  account o di un dispositivo. Google agisce come nostro responsabile del trattamento.

### Contatori

Il relay conta **quante mance** ha inoltrato una determinata pagina delle mance, così da poter
individuare gli abusi e sapere se la cosa viene usata o no. È un numero. Non contiene alcun dato
dei fan.

## Chi tratta cosa

| Chi | Cosa riceve | Perché |
| --- | --- | --- |
| **Google (Firebase)** | Gli account, i dati sincronizzati di un artista che ha effettuato l'accesso, la chiave Stripe cifrata, il relay, i token push e la loro consegna, i log del server | L'account facoltativo, il relay facoltativo e le notifiche push |
| **Google Cloud KMS** | La chiave che protegge il segreto Stripe di un artista che ha effettuato l'accesso (mai il segreto in chiaro) | Mantenere illeggibile a riposo la chiave Stripe conservata |
| **Apple** | Il tuo accesso, se usi Accedi con Apple, e le notifiche push sui dispositivi Apple | Accesso e notifiche push |
| **Servizi per i tassi di cambio** (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`) | L'indirizzo IP del dispositivo che chiede i tassi del giorno | Mostrare gli importi in un'unica valuta |
| **Stripe** | I dati di pagamento del fan, come titolare autonomo; e, per un artista che ha effettuato l'accesso, le richieste che il nostro server effettua con la sua chiave e gli eventuali eventi delle mance inviati al nostro webhook | Le mance con carta |
| **Cloudflare** | L'IP e lo user-agent di chiunque carichi questo sito; le statistiche di visita descritte sopra; e l'IP del fan, per il controllo Turnstile sulla pagina delle mance. E il nostro DNS. | Distribuire e proteggere il sito, contare le visite, tenere i bot lontani dal modulo delle mance |
| **Resend** | L'indirizzo email, il nome e il testo di un messaggio che inviamo a un utente che ha effettuato l'accesso | L'invio di email da live.tips |
| **GitHub** | L'IP e lo user-agent di chiunque carichi questo sito | L'hosting del sito |
| **Il servizio push del tuo browser / telefono** (per es. quello di Google per Chrome) | Un token push e il contenuto della notifica, se hai attivato le notifiche | Consegnare le notifiche push |
| **Revolut / MobilePay / Monzo** | Tutto ciò che il fan fa nella loro app, causale del pagamento compresa | Quei metodi di pagamento |

Non vendiamo nulla a nessuno, e su quell'elenco non c'è nessun altro.

## Base giuridica, se ti serve (GDPR)

- Far funzionare un account che hai richiesto, sincronizzare i tuoi dati sui tuoi dispositivi,
  custodire la tua chiave Stripe, far funzionare il relay per un artista che lo ha attivato e
  inviare una push che hai attivato: **esecuzione di un contratto** con l'artista, articolo 6,
  paragrafo 1, lettera b).
- Mostrare la mancia di un fan sullo schermo dell'artista e conservarla nello storico
  dell'artista: **legittimo interesse**, articolo 6, paragrafo 1, lettera f). L'interesse è
  quello dell'artista a vedere e registrare le mance che riceve. Nome e messaggio sono
  facoltativi, e puoi opporti.
- Limitazione della frequenza, Turnstile, quote basate su IP sottoposto ad hash e revoca dei
  dispositivi: **legittimo interesse**, articolo 6, paragrafo 1, lettera f), a impedire che un
  servizio gratuito e aperto venga distrutto da bot e frodi, e a mantenere sicuri gli account
  degli artisti.
- Log del server: **legittimo interesse** a gestire e mettere in sicurezza il servizio.
- Statistiche di visita ed email occasionali a proposito del servizio stesso: **legittimo
  interesse** a sapere se il progetto viene usato e a comunicare ai suoi utenti ciò che li riguarda.
  Puoi opporti a entrambe le cose, o a una sola, in qualsiasi momento.

Non sei obbligato a fornirci alcun dato. Senza un account semplicemente non possiamo offrire la
sincronizzazione, e senza la tua chiave Stripe non possiamo mostrare le mance con carta. Non
prendiamo nei tuoi confronti decisioni con mezzi automatizzati che producano effetti giuridici o
effetti analogamente significativi.

## Cancellare le cose

Questo conta più di qualsiasi promessa potremmo fare al riguardo, quindi ecco esattamente cosa
esiste oggi.

- **Nessun account**: rimuovi i tuoi profili nell'app, poi disinstallala. Se avevi una pagina
  delle mance, cancellala prima; altrimenti viene cancellata dopo 90 giorni di inattività.
- **Una band**: rimuovere una band nell'app cancella i dati cloud di quella band — le sue
  impostazioni, le sue chiavi, le sue sessioni, il suo storico delle mance, la sua pagina delle
  mance e le sue voci nel feed della campanella — insieme alla copia sul dispositivo.
  L'operazione si conclude poco dopo la rimozione.
- **Una pagina delle mance**: cancellala o rigenerala nell'app e viene spazzata via dal relay
  all'istante, comprese le eventuali mance in attesa.
- **Le notifiche push**: disattivale su un dispositivo e il suo token push viene cancellato. Il
  feed della campanella si svuota insieme alla band o all'account.
- **Un dispositivo**: Impostazioni → Sicurezza elenca i tuoi dispositivi. Puoi revocarne uno, o
  uscire da ogni altro dispositivo. Uscire da ogni altro dispositivo termina le altre sessioni;
  un singolo dispositivo revocato viene disconnesso la prossima volta che è online.
- **L'intero account**: l'app lo cancella, dalle impostazioni di accesso del tuo account, insieme a
  ogni band, pagina delle mance, storico e dispositivo che vi sta sotto, alla chiave Stripe che
  conserviamo e a qualsiasi webhook che abbiamo aggiunto. Se non riesci a entrare nell'app, scrivi a
  **[contact@live.tips](mailto:contact@live.tips)** e lo faremo a mano.
- **Cosa resta per un po'**: le registrazioni tecniche necessarie a completare la cancellazione e
  a ignorare i messaggi ripetuti di Stripe, per qualche giorno, e gli eventuali backup del
  database fino alla loro scadenza. I prodotti, i prezzi, i link per le richieste di brani e i
  pagamenti nell'account Stripe dell'artista appartengono all'artista e restano lì; l'artista può
  disattivare i link in Stripe.
- **Account inutilizzati**: non cancelliamo automaticamente un account perché non viene usato.
  Cancellalo tu stesso, oppure chiedi a noi di farlo.

## Se qualcosa va storto

Se dati personali in nostro possesso vengono esposti in un modo che mette a rischio delle
persone, lo notifichiamo all'autorità finlandese per la protezione dei dati entro 72 ore da
quando ne veniamo a conoscenza, e informiamo le persone e gli artisti interessati senza
ingiustificato ritardo.

## I tuoi diritti

Puoi chiederci di:

- darti **una copia** di ciò che conserviamo su di te, o **rettificarlo**;
- **cancellarlo**;
- **limitarne** l'uso mentre una questione è in corso di definizione;
- consegnarti in un formato comune i dati che ci hai fornito, così da poterli **trasferire
  altrove**;
- smettere, quando ci basiamo sul legittimo interesse: hai il **diritto di opposizione**.

Scrivi a **[contact@live.tips](mailto:contact@live.tips)**. È gratuito, e rispondiamo **entro un
mese**. Possiamo chiederti qualcosa che dimostri che i dati sono tuoi.

Puoi anche presentare un reclamo all'autorità per la protezione dei dati del luogo in cui vivi.
In Finlandia è l'**Ufficio del Garante per la protezione dei dati**,
[tietosuoja.fi](https://tietosuoja.fi/en/), P.O. Box 800, 00531 Helsinki, tietosuoja@om.fi.

In pratica, la maggior parte di tutto ciò è già nelle tue mani: un artista può cancellare in
qualsiasi momento una pagina delle mance o una band dall'app, le mance dei fan non consegnate su
una pagina senza account vengono eliminate entro circa un'ora e, se usi solo Stripe e non
effettui mai l'accesso, noi non abbiamo mai avuto le tue mance.

## Minori

live.tips non è rivolto ai minori. Una pagina delle mance è aperta a chiunque, quindi se un
minore ha lasciato un nome o un messaggio, scrivici e aiuteremo a rimuoverlo.

## Modifiche

Aggiorneremo questa pagina quando il software cambia. Se una modifica è importante per te, l'app
te lo dice quando la apri, prima che la modifica abbia effetto, ove possibile. Non inviamo email
individuali al riguardo, a meno che la legge non ce lo imponga. Poiché l'intero progetto è open source,
**ogni versione passata di questa informativa si trova nella cronologia git pubblica** — puoi
confrontare esattamente cosa è cambiato e quando.

## Lingua

Questa informativa è pubblicata in tutte le lingue supportate dal sito, per comodità. Se una
traduzione e la versione inglese non concordano, **la versione inglese è l'originale**, ma la
differenza non viene mai usata per ridurre i tuoi diritti.
