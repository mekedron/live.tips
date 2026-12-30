---
title: Informativa sulla privacy
description: live.tips non imposta cookie propri, non ha pubblicità e non traccia nessuno da un sito all'altro, ha solo statistiche di visita essenziali e senza cookie, e funziona senza alcun account. Se scegli di accedere, ecco esattamente cosa viene conservato, dove, da chi e per quanto tempo.
updated: 2026-12-30
updated_label: Ultimo aggiornamento 30 dicembre 2026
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
  server live.tips.** Se effettui l'accesso, le tue mance passano da noi, così da poterle
  mettere sui tuoi altri dispositivi. È questo il costo onesto dell'accesso, ed è spiegato per
  intero qui sotto.
- **Una chiave Stripe che colleghi nell'app attuale resta sui tuoi dispositivi,** che tu abbia
  effettuato l'accesso o no. Il nostro server non può leggerla. Le chiavi che artisti con
  accesso effettuato hanno collegato in una versione precedente sono ancora sul nostro server,
  cifrate, finché l'artista non effettua il passaggio o noi non le cancelliamo. Vedi *Le chiavi
  Stripe che conserviamo ancora*.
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
- **L'artista è il titolare del trattamento per le mance dei suoi fan**: i nomi, i messaggi,
  gli importi e le richieste di brani. Lo stesso vale per gli altri pagamenti che Stripe ci
  segnala dall'account dell'artista. Noi trattiamo le une e gli altri per l'artista, come suo
  responsabile del trattamento, in base al nostro [Accordo sul trattamento dei dati](/it/dpa/).
  Se sei un fan, o hai pagato l'artista per qualcos'altro, è l'artista a rispondere dei tuoi
  dati. Puoi contattare l'artista o noi; noi inoltriamo all'artista ciò che lo riguarda e lo
  aiutiamo a rispondere.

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
- **Un account ospite** — un account anonimo, senza email e senza nome. Si sincronizza e può
  essere revocato, ma se perdi il dispositivo non c'è nulla con cui recuperarlo. È un uid e
  niente più. Per un ospite le mance con carta funzionano in modo diverso, vedi *La tua chiave
  Stripe quando effettui l'accesso*, e un account ospite non riceve notifiche push.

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
| Le tue **band** — nomi, il paese in cui ricevi i pagamenti, impostazioni del barattolo delle mance e dei metodi di pagamento, testo del poster, obiettivi e il tuo **elenco delle richieste di brani** | perché una band esista su ogni dispositivo da cui accedi |
| Lo **stato del collegamento Stripe di ogni band** — test o live, il tipo e gli ultimi quattro caratteri della chiave (`rk_live_…wxyz`), quando hai effettuato il collegamento, il nostro id del collegamento, l'id di Stripe per il webhook e quando Stripe ci ha raggiunto per la prima volta | perché ogni dispositivo possa mostrare se le mance con carta sono collegate |
| Un **elenco delle mance con carta salvate** — l'id di Stripe di ogni mancia, il punto del tuo storico in cui si trova e quando l'abbiamo salvata, senza nomi e senza messaggi | perché una mancia segnalata due volte venga salvata una volta sola |
| **Impostazioni dell'app**, incluse le tue preferenze di notifica | perché un dispositivo che aggiungi sia già configurato |
| **Registri delle sessioni e storico delle mance** — inclusi **i nomi e i messaggi che i fan allegano alle loro mance** e qualsiasi **brano richiesto da un fan** | perché quello storico è esattamente ciò che hai chiesto di vedere sull'altro dispositivo |
| La **sessione dal vivo** in corso in questo momento | perché un secondo schermo possa unirsi al set di stasera |
| I tuoi **dispositivi** — il nome che ciascuno si dà («iPhone di Nikita»), la sua piattaforma e il modello, la sua lingua dell'interfaccia, se è un dispositivo condiviso del locale, per quali band contiene una chiave Stripe e gli ultimi quattro caratteri di quella chiave, se può scansionare un codice, l'id dell'ultimo trasferimento di una chiave su di esso, quando è stato visto la prima e l'ultima volta e (se hai attivato le notifiche) un **token push** | perché Impostazioni → Sicurezza possa elencarli, perché l'app possa dirti dove si trova la tua chiave, perché possa trasferire la chiave su un altro dispositivo, perché una notifica raggiunga il dispositivo giusto nella lingua giusta e perché tu possa revocarne uno |
| Un piccolo **documento di profilo** — il nome dell'account che hai scelto, il provider che hai usato, quale versione dei termini hai accettato, in quale lingua e quando, e quando l'app ti ha mostrato per la prima volta una loro modifica | perché il selettore degli account possa etichettarlo e perché noi possiamo sapere quali termini si applicano a te |
| I **modi di accedere che hai tenuto** l'ultima volta che li hai scelti in "Sign out everywhere else" — l'id che Google o Apple ha dato al tuo account e da quando vale | perché solo questi possano aprire il tuo account |
| Un **feed della campanella** — un elenco limitato di mance e richieste di brani recenti arrivate mentre non era in corso alcun set | perché tu possa recuperare ciò che ti sei perso |

E ora la parte importante, detta chiaramente: **senza account e con il solo Stripe, il nome e
il messaggio di un fan non raggiungono mai il nostro server. Con un account, vengono conservati
sui server di Google sotto l'uid dell'artista, come parte dello storico sincronizzato di
quell'artista**, e — come spiegano le prossime sezioni — **ora è per lo più il nostro server a
scriverli lì.** Nessun altro account può leggerli e da essi non viene ricavato nulla. In quanto
gestori abbiamo accesso tecnico al database, e lo usiamo solo per far funzionare, mettere in
sicurezza e riparare il servizio. I nomi e i messaggi vengono rimossi dopo **24 mesi**; gli
importi restano finché resta la band.

Uscire dall'account riporta il dispositivo alla modalità locale. Non cancella i dati dell'account
— vedi *Cancellare le cose*, qui sotto.

#### La tua chiave Stripe quando effettui l'accesso

**Una chiave che colleghi nell'app attuale resta sui tuoi dispositivi.** L'app la salva sul
dispositivo in cui la incolli e la usa solo per dialogare con Stripe. Il nostro server non può
leggerla né usarla. La chiave passa dal nostro server solo se la trasferisci su un altro
dispositivo, e in quel caso è cifrata e noi non possiamo aprirla. Questo vale con un account,
come ospite e senza account.

- **In un'app installata** la chiave sta nel portachiavi del dispositivo.
- **In un browser, anche la chiave di un artista che ha effettuato l'accesso sta ora
  nell'archiviazione propria di quel browser.** È una protezione più debole di un portachiavi:
  uno script dannoso sulla nostra pagina potrebbe leggerla. Usa la versione browser solo su un
  dispositivo di cui ti fidi, e preferisci un'app installata quando puoi.
- **Un altro dispositivo riceve la chiave solo se ce la metti tu,** incollandola o
  trasferendola, vedi sotto. Un dispositivo senza la chiave può comunque gestire i set e
  mostrare le tue mance.
- **Un dispositivo condiviso del locale non riceve mai una chiave.**

#### Cosa conserviamo al posto della chiave

Se hai effettuato l'accesso con Apple o Google, l'app configura un **webhook** nel tuo account
Stripe, così che le mance con carta raggiungano tutti i tuoi dispositivi. È un indirizzo sul
nostro server a cui Stripe segnala i pagamenti. Per ogni band conserviamo:

- il **segreto di firma** del webhook. Dimostra che una segnalazione proviene davvero da
  Stripe. Non dà alcun accesso al tuo account Stripe. Lo conserviamo cifrato (una chiave
  AES-256 per singolo segreto, a sua volta cifrata da Google Cloud KMS);
- gli **id** del tuo account, della band, del webhook e del webhook che ha sostituito, e se è
  in modalità test o live;
- gli id del tuo **link delle mance** e dei tuoi **link per le richieste di brani**, compresi
  quelli precedenti, con i titoli dei brani, così da poter riconoscere una mancia;
- un **contrassegno** casuale che mostra quali delle tue band condividono uno stesso account
  Stripe, così che un pagamento con lettore di carte venga contato una volta sola;
- **quando** hai effettuato il collegamento, quando Stripe ci ha raggiunto per la prima volta e
  a che punto siamo nell'elencare le tue mance più vecchie.

Nessun account può leggere questo record, nemmeno il tuo. Le parti che servono alla tua app
sono nella tabella qui sopra. Il record viene eliminato quando scolleghi Stripe, rimuovi la
band o cancelli l'account.

**Un account ospite non ha alcun webhook e, una volta che la chiave di un ospite è soltanto sul
suo dispositivo, non conserviamo per essa alcun record di questo tipo.** Le mance con carta
arrivano solo mentre l'app è aperta sul dispositivo che contiene la chiave. È quel dispositivo
a interrogare Stripe e a salvare le mance nell'account dell'ospite. Lo stesso vale per un
artista che ha effettuato l'accesso e la cui chiave non consente i webhook, finché non ne crea
una nuova.

#### Cosa ci segnala Stripe, anche quando non è una mancia

Un webhook non può essere limitato alle mance. **Stripe ci segnala ogni checkout completato e
ogni pagamento riuscito sul tuo account Stripe,** anche quelli che non hanno nulla a che fare
con live.tips. Una segnalazione di questo tipo può contenere ciò che Stripe sa di chi paga,
come un nome, un indirizzo email, un importo e le ultime cifre di una carta.

Il nostro server legge ogni segnalazione per capire se si tratta di una mancia. **Una mancia**
è un pagamento tramite uno dei tuoi link live.tips, oppure un pagamento su un lettore di carte.
I pagamenti con lettore di carte non contengono nulla che distingua una mancia da una vendita,
quindi **ognuno di essi conta come mancia**, senza nome. Quando l'app recupera per la prima
volta le mance precedenti, risale al massimo a due giorni prima che tu creassi la band, quindi
anche le vendite con lettore di carte di prima che collegassi Stripe possono comparire come
mance. Se con un lettore di carte vendi anche delle cose, usa per questo un account Stripe
separato.

**Di tutto il resto non conserviamo nulla:** nessun nome, nessun importo, nessuna copia della
segnalazione e nessuna voce di log con il suo contenuto.

Mentre effettui il collegamento, Stripe ci segnala anche una modifica al tuo link di pagamento.
L'app fa quella modifica per verificare il collegamento, e la segnalazione non contiene nulla
su chi paga.

#### Trasferire la chiave su un altro dispositivo

Puoi trasferire la chiave tra due dispositivi che hanno effettuato l'accesso al tuo account.
Uno mostra un codice, l'altro lo scansiona. **La chiave passa dal nostro server cifrata, e noi
non possiamo aprirla:** ciò che la apre si trova solo nel codice sullo schermo, e quello non ci
raggiunge mai. Mentre il trasferimento è aperto conserviamo anche gli id della band e del
dispositivo che ha fatto la richiesta. La chiave cifrata può essere recuperata per cinque
minuti, e solo dal tuo account. Il record viene cancellato quando l'altro dispositivo ha la
chiave, altrimenti entro circa 15 minuti.

#### Le chiavi Stripe che conserviamo ancora

Le versioni precedenti dell'app spostavano sul nostro server la chiave di un artista che
aveva effettuato l'accesso o di un ospite. Se hai collegato Stripe in quel modo, finché non
effettui il passaggio, e al massimo fino al 15 gennaio 2027, vale quanto segue:

- **La chiave è ancora sul nostro server,** cifrata allo stesso modo del segreto di firma.
  Nessun account può rileggerla, nemmeno il tuo. Il nostro server può decifrarla.
- **La usiamo solo per raggiungere Stripe per te:** per creare e modificare i tuoi link delle
  mance e i tuoi link per le richieste di brani, per leggere le tue mance e per gestire un
  webhook se la chiave lo consente. Per farlo la tua app raggiunge Stripe attraverso il nostro
  server.
- **Insieme alla chiave conserviamo** gli id del tuo account e della band, e il tuo link delle
  mance e i tuoi link per le richieste di brani con i titoli dei brani. Se la chiave consentiva
  un webhook, conserviamo anche il suo id e il suo segreto di firma.
- **Quando leggiamo le tue mance, il nostro server incontra anche gli altri pagamenti sul tuo
  account Stripe.** Di quelli non conserviamo nulla.
- **Il nostro server non accetta nuove chiavi.** Una versione precedente dell'app non può più
  collegarne una. Ricarica la pagina o aggiorna l'app per collegare Stripe; la nuova chiave
  resta allora sul tuo dispositivo.

**Come finisce.** L'app ti chiederà di creare una nuova chiave in Stripe, che poi resta sul
tuo dispositivo. **L'ultimo giorno utile è il 14 gennaio 2027**, lo stesso giorno per tutti.
**Non appena la tua nuova chiave è collegata, cancelliamo la nostra copia di quella
vecchia.** Cancella la vecchia chiave anche in Stripe; l'app ti mostra qual è.

**Se non effettui il passaggio in tempo, cancelliamo la chiave conservata il 15 gennaio
2027.** Finché non viene cancellata, la chiave resta cifrata e la usiamo solo come descritto
sopra. I fan possono ancora pagarti, ma le mance con carta potrebbero non arrivare più
nell'app finché non colleghi una nuova chiave. Conserviamo il record dei link delle mance
della band, senza la chiave, così che i tuoi link vengano ancora riconosciuti quando torni.

#### Cosa cambia con l'accesso

Detto senza eufemismi: **per un account con accesso effettuato c'è un server live.tips nel
percorso tra Stripe e il tuo storico.** Continuiamo a non toccare mai il denaro — una mancia
con carta viene creata sul tuo account Stripe, si deposita sul tuo saldo Stripe e viene versata
secondo il tuo calendario Stripe. Ciò che cambia con l'accesso è il percorso dei *dati*, non
quello del *denaro*. Se non effettui mai l'accesso, nulla di tutto ciò ti riguarda e l'app
parla ancora direttamente con `api.stripe.com` e con nessun altro.

#### Aggiungere un dispositivo con un QR code

Per aggiungere un dispositivo mostri un QR code da un dispositivo che ha già effettuato
l'accesso. Il codice è casuale, **usabile una volta sola e scade in due minuti**, e il nuovo
dispositivo non riceve nulla finché non tocchi *conferma* su quello vecchio. Mentre quella
stretta di mano è aperta conserviamo il codice, il nome che il nuovo dispositivo si è dato e la
sua piattaforma — e il record viene cancellato alla scadenza. Un QR code fotografato non serve
a nulla senza il tuo tocco di conferma. Aggiungere un dispositivo non gli dà mai la tua chiave
Stripe.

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

C'è un'eccezione. Se il nostro server conserva ancora la tua chiave Stripe, ti inviamo anche
**un** promemoria, prima dell'ultimo giorno utile per creare una nuova chiave che resta sul
tuo dispositivo. Arriva su ogni dispositivo su cui hai attivato le notifiche. Annotiamo nel
tuo account quando lo abbiamo inviato, così non lo ricevi due volte. L'annotazione viene
cancellata insieme al tuo account.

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

Cloud Firestore, le nostre Cloud Functions e la chiave Cloud KMS che protegge i segreti
indicati sopra sono ospitati nell'**Unione europea** — il database nella multiregione `eur3` di
Google, le funzioni e il key ring in `europe-west1`.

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
- **Con l'accesso effettuato con Apple o Google**, Stripe segnala i pagamenti al nostro server,
  e noi salviamo le mance nello storico Firestore di quell'artista stesso. Un dispositivo che
  contiene la chiave legge anche direttamente le mance da Stripe, durante un set e per
  recuperare quelle precedenti, e le invia al nostro server, che salva ogni mancia una volta
  sola. **In questa modalità c'è un server live.tips nel percorso** — per i dati della mancia,
  mai per il denaro. Il nome e il messaggio di un fan, se ne ha lasciati, viaggiano con la
  mancia nello storico di quell'artista stesso e si fermano lì. Con ogni mancia conserviamo il
  riferimento del pagamento di Stripe.
- **Come ospite**, il dispositivo legge le mance direttamente da Stripe e le salva nello
  storico Firestore dell'ospite stesso.
- **Finché conserviamo ancora una chiave precedente**, l'app legge le mance da Stripe
  attraverso il nostro server.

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
  minuti.**
  C'è un'eccezione: se in quel lasso di tempo l'artista sposta la pagina in un account, le
  mance in attesa passano nello storico di quell'account. Lì i nomi e i messaggi vengono
  rimossi dopo 24 mesi.
  Per individuare i doppi tocchi conserviamo anche un'impronta unidirezionale di una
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
| **Google (Firebase)** | Gli account, i dati sincronizzati di un artista che ha effettuato l'accesso, il segreto di firma cifrato, una chiave Stripe che conserviamo ancora (cifrata), una chiave in transito tra due dispositivi (cifrata, e che noi non possiamo aprire), le segnalazioni che Stripe ci invia, il relay, i token push e la loro consegna, i log del server | L'account facoltativo, il relay facoltativo e le notifiche push |
| **Google Cloud KMS** | Le chiavi che cifrano un segreto di firma o una chiave Stripe che conserviamo ancora (mai il segreto in chiaro) | Mantenerli illeggibili a riposo |
| **Apple** | Il tuo accesso, se usi Accedi con Apple, e le notifiche push sui dispositivi Apple | Accesso e notifiche push |
| **Servizi per i tassi di cambio** (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`) | L'indirizzo IP del dispositivo che chiede i tassi del giorno | Mostrare gli importi in un'unica valuta |
| **Stripe** | I dati di pagamento del fan, come titolare autonomo; le richieste che l'app effettua con la chiave dell'artista, direttamente dal dispositivo; e, finché conserviamo ancora una chiave precedente, le richieste che il nostro server effettua con essa | Le mance con carta |
| **Cloudflare** | L'IP e lo user-agent di chiunque carichi questo sito; le statistiche di visita descritte sopra; e l'IP del fan, per il controllo Turnstile sulla pagina delle mance. E il nostro DNS. | Distribuire e proteggere il sito, contare le visite, tenere i bot lontani dal modulo delle mance |
| **Resend** | L'indirizzo email, il nome e il testo di un messaggio che inviamo a un utente che ha effettuato l'accesso | L'invio di email da live.tips |
| **GitHub** | L'IP e lo user-agent di chiunque carichi questo sito | L'hosting del sito |
| **Il servizio push del tuo browser / telefono** (per es. quello di Google per Chrome) | Un token push e il contenuto della notifica, se hai attivato le notifiche | Consegnare le notifiche push |
| **Revolut / MobilePay / Monzo** | Tutto ciò che il fan fa nella loro app, causale del pagamento compresa | Quei metodi di pagamento |

Non vendiamo nulla a nessuno, e su quell'elenco non c'è nessun altro.

## Base giuridica, se ti serve (GDPR)

- Far funzionare un account che hai richiesto, sincronizzare i tuoi dati sui tuoi dispositivi,
  collegare il tuo account Stripe, far passare una chiave cifrata tra i tuoi dispositivi,
  custodire una chiave Stripe precedente finché non effettui il passaggio, far funzionare il
  relay per un artista che lo ha attivato e inviare una push che hai attivato: **esecuzione di
  un contratto** con l'artista, articolo 6, paragrafo 1, lettera b).
- Per le mance dei fan, e per gli altri pagamenti che vediamo sull'account Stripe di un
  artista, è l'artista a decidere e noi agiamo per l'artista. La base giuridica è quindi quella
  dell'artista: normalmente il **legittimo interesse**, articolo 6, paragrafo 1, lettera f), a
  vedere e registrare le mance che riceve e a trovarle tra i suoi pagamenti. Nome e messaggio
  sono facoltativi, e puoi opporti. Dei pagamenti che non sono mance non conserviamo nulla.
- Limitazione della frequenza, Turnstile, quote basate su IP sottoposto ad hash e revoca dei
  dispositivi: **legittimo interesse**, articolo 6, paragrafo 1, lettera f), a impedire che un
  servizio gratuito e aperto venga distrutto da bot e frodi, e a mantenere sicuri gli account
  degli artisti.
- Log del server: **legittimo interesse** a gestire e mettere in sicurezza il servizio.
- Statistiche di visita ed email occasionali a proposito del servizio stesso: **legittimo
  interesse** a sapere se il progetto viene usato e a comunicare ai suoi utenti ciò che li riguarda.
  Puoi opporti a entrambe le cose, o a una sola, in qualsiasi momento.

Non sei obbligato a fornirci alcun dato. Senza un account semplicemente non possiamo offrire la
sincronizzazione, e senza una chiave Stripe su uno dei tuoi dispositivi l'app non può collegare
le mance con carta. Non prendiamo nei tuoi confronti decisioni con mezzi automatizzati che
producano effetti giuridici o effetti analogamente significativi.

## Cancellare le cose

Questo conta più di qualsiasi promessa potremmo fare al riguardo, quindi ecco esattamente cosa
esiste oggi.

- **La tua chiave Stripe**: uscire dall'account la cancella da quel dispositivo. Scollegare
  Stripe nell'app la cancella dal dispositivo su cui lo fai; i tuoi altri dispositivi tengono
  la loro copia finché non la rimuovi lì o non esci dall'account. Solo cancellare la chiave in
  Stripe la elimina ovunque.
- **Il webhook**: quando scolleghi Stripe, rimuovi una band o cancelli il tuo account su un
  dispositivo che contiene la chiave, l'app rimuove il webhook dal tuo account Stripe. Finché
  conserviamo ancora una chiave precedente, lo fa invece il nostro server. Senza una chiave non
  può farlo nessuno dei due, e l'app ti dice che cosa resta in Stripe da cancellare da parte
  tua. In ogni caso cancelliamo ciò che sta dalla nostra parte e respingiamo tutto ciò che
  Stripe invia ancora.
- **Nessun account**: rimuovi i tuoi profili nell'app, poi disinstallala. Se avevi una pagina
  delle mance, cancellala prima; altrimenti viene cancellata dopo 90 giorni di inattività.
- **Una band**: rimuovere una band nell'app cancella i dati cloud di quella band — le sue
  impostazioni, il suo segreto di firma, una chiave Stripe che conserviamo ancora, le sue
  sessioni, il suo storico delle mance, la sua pagina delle mance e le sue voci nel feed della
  campanella — insieme alla copia sul dispositivo. L'operazione si conclude poco dopo la
  rimozione.
- **Una pagina delle mance**: cancellala o rigenerala nell'app e viene spazzata via dal relay
  all'istante, comprese le eventuali mance in attesa.
- **Le notifiche push**: disattivale su un dispositivo e il suo token push viene cancellato. Il
  feed della campanella si svuota insieme alla band o all'account.
- **Un dispositivo**: Impostazioni → Sicurezza elenca i tuoi dispositivi. Puoi revocarne uno, o
  uscire da ogni altro dispositivo. Uscire da ogni altro dispositivo termina le altre sessioni;
  un singolo dispositivo revocato viene disconnesso la prossima volta che è online, e in quel
  momento la sua chiave Stripe viene cancellata. Un dispositivo rubato può tenere la chiave,
  quindi cancella quella chiave anche in Stripe.
- **L'intero account**: l'app lo cancella, dalle impostazioni di accesso del tuo account,
  insieme a ogni band, pagina delle mance, storico e dispositivo che vi sta sotto, ai segreti
  di firma e a qualsiasi chiave Stripe che conserviamo ancora. Gli altri tuoi dispositivi
  escono poi dall'account da soli e ne cancellano le chiavi Stripe: uno con l'app aperta, poco
  dopo; uno chiuso o offline, la prossima volta che vi apri l'app con una connessione. Se non
  riesci a entrare nell'app, scrivi a **[contact@live.tips](mailto:contact@live.tips)** e lo
  faremo a mano.
- **Cosa resta per un po'**: le registrazioni tecniche necessarie a completare la
  cancellazione, a impedire che gli altri tuoi dispositivi scrivano in un account cancellato e
  a ignorare i messaggi ripetuti di Stripe, per qualche giorno, e gli eventuali backup del
  database fino alla loro scadenza. I prodotti, i prezzi, i link per le richieste di brani e i
  pagamenti nell'account Stripe dell'artista appartengono all'artista e restano lì; l'artista
  può disattivare i link in Stripe.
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
una pagina senza account vengono eliminate entro circa un'ora,
a meno che la pagina non venga prima spostata in un account, e, se usi solo Stripe e non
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
