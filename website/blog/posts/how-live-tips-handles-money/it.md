---
title: Come live.tips gestisce il denaro (non lo fa)
description: Non c'è nessun saldo live.tips, nessun calendario di pagamento e nessuna trattenuta. Ecco l'architettura che rende queste tre affermazioni noiose anziché coraggiose.
slug: come-live-tips-gestisce-denaro
---

Qualsiasi barattolo delle mance può scrivere «0% di commissioni» sulla propria pagina
iniziale. La domanda interessante è cosa dovrebbe fare il software per *iniziare* a
prendersi una parte, e quanto ne potresti vedere.

Per live.tips la risposta è: andrebbe ricostruito. Non è una promessa sulle nostre
intenzioni, è una descrizione di dove va il denaro.

## Il denaro non passa mai da noi

Quando un fan tocca un importo con carta, il pagamento viene creato sul **tuo** account
Stripe, si deposita sul **tuo** saldo Stripe e viene versato secondo il **tuo** calendario
Stripe. L'unica commissione è la normale tariffa di elaborazione di Stripe stessa, che
Stripe ti addebita direttamente, esattamente come farebbe se avessi integrato Stripe da
solo.

Dalla nostra parte non c'è alcun saldo perché nessun denaro arriva mai a noi. Non potremmo
trattenere una percentuale senza costruire prima ciò che detiene il denaro — e una cosa
del genere non esiste.

Questo vale che tu effettui l'accesso oppure no. Ciò che l'accesso cambia è il percorso
dei *dati*, non quello del denaro, e le prossime due sezioni sono oneste su come,
esattamente.

## Le tue chiavi, e dove vivono

La configurazione chiede una chiave API Stripe *con permessi limitati*, non una chiave segreta
di produzione: quelle le rifiutiamo senza esitazioni. Con permessi limitati significa che la
chiave sa fare solo poche cose: creare il link delle mance a offerta libera, leggere i
pagamenti nel tuo account e, se accedi con Apple o Google, configurare le segnalazioni di
Stripe verso di noi. Non può leggere il tuo saldo, avviare versamenti, emettere rimborsi né
spostare denaro. *Può* leggere le registrazioni dei pagamenti, e queste comprendono ciò che
Stripe sa di chi paga, come un nome o un indirizzo email. Se trapelasse domani, qualcuno
potrebbe creare link delle mance nel tuo account e leggere quelle registrazioni finché non
revochi la chiave. Vale la pena proteggerla.

**La chiave che colleghi resta sui tuoi dispositivi, che tu abbia effettuato l'accesso o no.**
Sta nel portachiavi del dispositivo stesso, e l'app la usa solo per dialogare con
`api.stripe.com` tramite TLS. Nella versione browser non c'è alcun portachiavi: la chiave sta
nell'archiviazione propria di quel browser, che offre una protezione più debole, quindi usala
solo su un dispositivo di cui ti fidi. Finché usi solo Stripe e nessun account, nessun server
live.tips vede la tua chiave o le tue mance. L'app scarica però i tassi di cambio pubblici e
carica il software Firebase di Google, e a nessuno dei due viene data una chiave o una mancia.

**Quando effettui l'accesso, la chiave resta comunque con te.** Il tablet sul palco la riceve
solo se ce la metti tu: la incolli, oppure scansioni un codice e la chiave viaggia cifrata tra
i tuoi due dispositivi. Lungo il percorso passa dal nostro server, e noi non possiamo aprirla.
Se accedi con Apple o Google, riceviamo invece da Stripe un *segreto di firma*. Dimostra che la
segnalazione di un pagamento proviene davvero da Stripe, e non apre nulla nel tuo account. Lo
conserviamo cifrato. Il resto, detto chiaramente: accedere mette un server live.tips nel
percorso tra Stripe e il tuo storico delle mance. Mai il denaro — i dati.

**Le versioni precedenti facevano diversamente.** Spostavano sul nostro server la chiave di un
artista che aveva effettuato l'accesso. Se hai collegato Stripe in quel modo, la chiave è
ancora lì, cifrata (una chiave AES-256 per singolo segreto, a sua volta cifrata da Google Cloud
KMS), e le nostre funzioni la usano solo per dialogare con Stripe per tuo conto. Sparisce
quando colleghi una nuova chiave nell'app attuale. L'app te lo chiederà, e mostrerà il giorno
dopo il quale cancelliamo le chiavi rimaste.

## I server, e cosa non possono fare

Sono due, ed entrambi sono minimi.

**Il relay** esiste perché Revolut, MobilePay e Monzo non si possono pilotare da un
browser come si fa con Stripe. Viene usato anche se non hai un account. Attivarli accende
una manciata di funzioni Firebase che servono la tua pagina delle mance su
`tip.live.tips`. Conserva il profilo pubblico della tua pagina delle mance — il nome
visualizzato e gli identificativi di pagamento che hai scelto di pubblicare — e, per una
pagina senza un account dietro, non tiene alcuno storico delle mance: una mancia resta in
attesa soltanto finché il tuo dispositivo sul palco non la mostra, e tutto ciò che nessuno
è tornato a prendere viene spazzato via entro circa 70 minuti. Non vede denaro e si
autoelimina dopo 90 giorni di inattività. Se usi solo Stripe e non effettui mai l'accesso,
il relay non vede mai una mancia.

**Il lato Stripe** esiste soltanto una volta che accedi con Apple o Google. Stripe segnala i
pagamenti sul tuo account a un nostro indirizzo, così le tue mance raggiungono tutti i tuoi
dispositivi, anche quelle tra un set e l'altro. Questo comprende pagamenti che non sono mance:
leggiamo quelle segnalazioni per distinguerli e di essi non conserviamo nulla. I pagamenti su
un lettore di carte contano tutti come mance. È una copia di un evento, non una copia del
denaro. Non può spostare un centesimo. (Un account ospite non ha un indirizzo di questo tipo: è
il suo dispositivo a interrogare Stripe e a salvare le mance nell'account.)

Nessuno dei due server può prendersi una parte, perché nessuno dei due è vicino al denaro.
Il massimo che ciascuno può fare è guastarsi — e una configurazione solo-Stripe e senza
account non dipende da nessuno dei due.

## L'account che non sei obbligato a creare

L'app si avvia ancora su un profilo locale al dispositivo, esattamente com'è sempre stato:
il tuo barattolo delle mance, la tua chiave e il tuo storico delle mance vivono sul
dispositivo. (Attiva Revolut, MobilePay o Monzo, e anche il relay di cui sopra conserva la
tua pagina delle mance.) Non c'è niente a cui iscriversi.

Accedere — con Apple, con Google o come ospite — ora è possibile, ed esiste per un motivo
soltanto: un secondo dispositivo. Se il tablet sul palco e il telefono che hai in tasca devono
mostrare la stessa serata, qualcosa deve pur stare in mezzo, e quel qualcosa è Firestore, il
database di Google. Le tue band, le tue impostazioni e lo storico delle mance — nomi e messaggi
dei fan compresi — vivono lì. La chiave Stripe che colleghi, no. Nessun altro utente può
leggere il tuo angolo. Noi, in quanto gestori, tecnicamente possiamo, e usiamo quell'accesso
solo per far funzionare, mettere in sicurezza e riparare il servizio. I nomi e i messaggi
vengono rimossi dopo 24 mesi. L'accesso in sé, Firebase Authentication, viene trattato negli
Stati Uniti.

È un cambiamento reale nella storia della privacy e merita di essere detto chiaramente
anziché scoperto per caso: senza account e con il solo Stripe, nessun server live.tips
vede una mancia; con un account, il nostro le conserva. L'[Informativa sulla
privacy](/it/privacy/) contiene l'elenco completo. È il prezzo del secondo dispositivo, e
sta a te pagarlo o rifiutarlo. Ciò che non tocca mai è il denaro: un account sposta i tuoi
dati, non il tuo saldo, e non c'è comunque nessuna trattenuta.

## Perché non dovresti crederci sulla parola

Tutto quanto sopra è verificabile. Il codice è rilasciato con licenza MIT ed è pubblico, e
il sito è una build statica che GitHub Actions pubblica su GitHub Pages: nessuna
infrastruttura nascosta, niente compilato dietro una porta. Apri la scheda di rete durante
una mancia di prova e leggi le richieste.

È questa la vera promessa del prodotto. Non che dovresti fidarti di noi, ma che puoi
controllare.
