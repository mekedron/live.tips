---
title: Privatlivspolitik
description: live.tips sætter ingen egne cookies, har ingen reklamer og ingen sporing på tværs af websites, kun enkel besøgsstatistik uden cookies, og virker helt uden konto. Vælger du at logge ind, står her præcis, hvad der gemmes, hvor, af hvem og hvor længe.
updated: 2026-12-30
updated_label: Sidst opdateret 30. december 2026
---

live.tips er en open source-drikkepengekrukke til optrædende kunstnere. Den drives af
**Nikita Rabykin**, en enkelt udvikler i Finland, ikke et selskab. Hvis noget herunder betyder noget
for dig, så skriv til **[contact@live.tips](mailto:contact@live.tips)** — den adresse når
frem til et menneske.

Denne politik er ærlig om de kedelige dele. Vi siger hellere “vi gemmer dit navn, så længe
du beholder bandet” end at påstå, at vi ikke gemmer noget, og tage fejl.

## Den korte version

- **En konto er valgfri.** Appen virker helt uden konto, og det er stadig standarden. Vil
  du have dine bands og din historik på en enhed nummer to, kan du logge ind — og så bliver
  noget af det gemt på en server, og mere af det end før. Hvad der er hvad, står herunder.
- **Vi sætter ingen cookies.** Cloudflare, som beskytter siden, kan sætte en strengt nødvendig
  sikkerhedscookie. Stripes egne betalingssider bruger Stripes cookies.
- **Enkel besøgsstatistik og ikke andet.** Vi bruger Cloudflare Web Analytics til at se,
  omtrent hvor mange der besøger siden. Det sætter ingen cookies og følger dig ikke til
  andre websites. Der er ingen reklamer.
- **Logger du ind, kan vi se din e-mailadresse.** Med Log ind med Apple kan du skjule den.
  Vi bruger den kun til at skrive til dig om selve tjenesten, aldrig til markedsføring.
- **Vi rører aldrig dine penge.** Drikkepenge går direkte fra fanen til kunstnerens egen
  Stripe-, Revolut-, MobilePay- eller Monzo-konto. Der findes ingen live.tips-saldo,
  nogensinde.
- **Uden en konto og med kun Stripe når din nøgle og dine drikkepenge aldrig en
  live.tips-server.** Logger du ind, går dine drikkepenge via os, så vi kan lægge dem på dine
  andre enheder. Det er den ærlige pris for at logge ind, og den står i sin helhed herunder.
- **En Stripe-nøgle, du forbinder i den nuværende app, bliver på dine enheder,** uanset om du
  er logget ind eller ej. Vores server kan ikke læse den. Nøgler, som indloggede kunstnere
  forbandt i en tidligere version, ligger stadig på vores server, krypteret, indtil kunstneren
  skifter over, eller vi sletter dem. Se *Stripe-nøgler, vi stadig opbevarer*.
- **Push-notifikationer er nye, valgfrie og kun for konti, man er logget ind på.** Intet
  pushes til en enhed, der aldrig har slået dem til, og en enhed uden konto får aldrig én
  overhovedet.
- De servere, vi driver, kører på Googles Firebase. De findes, hvis en kunstner slår
  Revolut, MobilePay eller Monzo til — eller hvis de logger ind. Selve indlogningen (Firebase
  Authentication) behandles i **USA**.

## Hvem har ansvaret for hvad

- **Vi er dataansvarlige** (dem, der bestemmer, hvorfor og hvordan data bruges) for konti og
  enheder, for sikkerhed og misbrugsbeskyttelse, for besøgsstatistik og for e-mails om
  tjenesten.
- **Kunstneren er dataansvarlig for sine fans' drikkepenge**: navnene, hilsnerne, beløbene og
  sangønskerne. Det samme gælder de andre betalinger, som Stripe melder til os fra kunstnerens
  konto. Vi behandler begge dele for kunstneren, som kunstnerens databehandler, efter vores
  [Databehandleraftale](/da/dpa/). Er du fan, eller har du betalt kunstneren for noget andet,
  er det kunstneren, der står til ansvar for dine data. Du kan kontakte kunstneren eller os; vi
  giver det videre, der vedrører kunstneren, og hjælper vedkommende med at svare.

## Dette website

Siden er statisk og hostet på **GitHub Pages**. Som host modtager GitHub IP-adressen og
browserens user-agent for alle, der indlæser en side — det er ganske almindelig
webserverlogning, det sker, før noget af vores kode kører, og vi kan ikke slå det fra.
GitHub behandler det under sin egen
[privatlivserklæring](https://docs.github.com/en/site-policy/privacy-policies/github-privacy-statement).
Vi læser ikke de logfiler, og GitHub viser os dem ikke.

Siden leveres gennem **Cloudflare**, som derfor også ser IP-adressen og browserens
user-agent for hver forespørgsel og filtrerer ondsindet trafik fra. For at skelne mennesker fra
bots kan Cloudflare køre et lille tjek i din browser og sætte en **strengt nødvendig
sikkerhedscookie** (såsom `cf_clearance` eller `__cf_bm`). Vi kan ikke læse noget om dig ud af
den.

Ud over Cloudflares egne scripts til sikkerhed og hastighed indlæser disse sider **én ting fra
nogen anden**: det lille script til
Cloudflare Web Analytics, der beskrives nedenfor. Skrifttyper, ikoner og billeder leveres
fra live.tips selv. Der er ingen Google Analytics, ingen tag manager, ingen reklamepixel,
ingen indlejret widget.

### Besøgsstatistik

Vi bruger **Cloudflare Web Analytics**, fordi vi gerne vil vide, om nogen overhovedet bruger
dette projekt. Det kører på dette website og i **browserversionen** af appen, som leveres
fra den samme adresse. Det fortæller os, i totaler: hvor mange besøg der var, hvilke sider
der blev åbnet, hvilket website et besøg kom fra, landet, typen af browser, system og enhed,
og hvor hurtigt siderne blev indlæst. De drikkepengesider, som fans åbner på
`tip.live.tips`, har det ikke.

Det sætter ingen cookies, gemmer intet i din browser og sporer dig ikke på tværs af andre
websites. Vi forbinder ikke denne statistik med din konto, og den indeholder aldrig dine
drikkepenge, din Stripe-nøgle eller noget, du skriver. Vil du helst ikke tælles med, stopper
en indholdsblokering, der blokerer `cloudflareinsights.com`, det, og alt bliver ved med at
virke.

Disse websider gemmer **to værdier i din browsers `localStorage`**, begge sat af dig, begge kun
læsbare fra denne adresse, og ingen af dem sendes nogensinde nogen steder hen (browserversionen
af appen gemmer mere; se *Tilstand ét*):

| Nøgle | Hvad den husker |
| --- | --- |
| `lt-landing-theme` | om du valgte lyse, mørke eller automatiske farver |
| `lt-langbar-dismissed` | at du lukkede banneret “findes også på dit sprog” |

Rydder du din browserlagring, slettes de. De er ikke cookies, de deles ikke, og de
identificerer ingen.

## Appen har to tilstande, og forskellen er hele historien

Alt herunder afhænger af ét spørgsmål: **har du logget ind?**

### Tilstand ét — ingen konto. Stadig standarden, stadig uændret.

Appen kører **på kunstnerens egen enhed**, og alt, hvad den ved, bor der:

- Den **begrænsede Stripe-nøgle** gemmes i enhedens nøglering (iOS/macOS Keychain,
  Android Keystore) og sendes kun nogensinde til `api.stripe.com`. **I browserversionen er der
  ingen nøglering:** nøglen opbevares i den browsers egen lagring, som er en svagere beskyttelse.
  Brug kun browserversionen på en enhed, du stoler på, og foretræk en installeret app, hvor du
  kan.
- **Drikkepengehistorik, sessionshistorik, målet, listen over sangønsker og appens
  indstillinger** gemmes i lokal lagring på enheden. Det inkluderer de navne og hilsner,
  som fans knytter til deres drikkepenge.
- **Fjern dine profiler i appen, før du afinstallerer den.** På Apple-enheder kan nøglen blive i
  nøgleringen efter en afinstallation, og på Android kan din egen Google-backup indeholde appens
  data. Du kan også tilbagekalde nøglen i Stripe når som helst. Der er ingen cloud-backup hos os.

**Med kun Stripe modtager vi aldrig noget af dette.** Slår du Revolut, MobilePay eller Monzo til,
oprettes der en drikkepengeside på vores server, se *Relæet*. Selve appen leveres uden
analyse-SDK, uden
crash-rapportering og uden reklamekode — ingen, heller ikke deaktiverede. Den eneste
tilføjelse er i **browserversionen**, hvor den side, der indlæser appen, har den
besøgsstatistik, der beskrives under *Dette website*. (Push-notifikationer findes, men de er
en funktion for indloggede og slået fra, indtil du selv slår dem til — se *Tilstand to*. En
enhed uden konto får aldrig én.)

Tre præciseringer, så dette forbliver præcis sandt:

- Appen henter **valutakurser** én gang om dagen fra offentlige kurs-API'er
  (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`). Det er helt almindelige
  forespørgsler efter en offentlig liste over kurser. De bærer ingen oplysninger om dig,
  kunstneren eller nogen drikkepenge — men ligesom enhver webforespørgsel afslører de din
  IP-adresse over for de tjenester.
- Bruger du **browserversionen** af appen, henter din browser den fra vores statiske host,
  og besøgsstatistikken gælder (se *Dette website* ovenfor).
- Appen indeholder Googles **Firebase**-software, som starter sammen med appen, også selvom du
  aldrig logger ind. Browserversionen indlæser den software og den motor, der tegner appen, fra
  Googles servere (`gstatic.com`), så Google ser din IP-adresse. Softwaren får ingen drikkepenge og
  ingen Stripe-nøgle.

### Tilstand to — du har logget ind. Så forlader nogle data enheden, med vilje.

At logge ind er en bevidst handling. Ingenting logger dig ind for dig, og intet i appen
holder op med at virke, hvis du aldrig gør det. Du logger ind, fordi du vil have en enhed
nummer to: telefonen i lommen og tabletten på scenen, der viser den samme aften, de samme
bands, den samme historik.

Det virker kun, hvis en server holder dem. **Det gør den så, og det er den ærlige pris for
enheden nummer to.**

Serveren er **Firebase**, som er Google. Der er tre måder at have en konto på:

- **Log ind med Apple** eller **log ind med Google** — Firebase Auth modtager, hvad end
  udbyderen udleverer: et bruger-id (uid) og som regel en e-mailadresse og et navn. (Hos
  Apple kan du skjule din e-mail; Apple giver os så en videresendelsesadresse i stedet og
  udleverer kun dit navn allerførste gang, du logger ind.)
- **En gæstekonto** — en anonym konto uden e-mail og uden navn. Den synkroniserer, og den kan
  tilbagekaldes, men der er intet at gendanne den med, hvis du mister enheden. Den er et uid og
  ikke andet. Kortdrikkepenge fungerer anderledes for en gæst, se *Din Stripe-nøgle, når du
  logger ind*, og en gæstekonto får ingen push-notifikationer.

**Vi kan se den e-mailadresse og det navn.** De står i vores Firebase-konsol, på listen over
konti. Vi bruger dem til at drive din konto og, sjældent, til at skrive til dig om selve
tjenesten: et problem, der berører dig, en vigtig ændring eller et spørgsmål om, hvorvidt
tjenesten skal fortsætte. Vi sender hverken markedsføring eller nyhedsbreve, og vi giver
ikke adressen til andre end de selskaber, der bringer beskeden ud for os (se *Hvem behandler
hvad*). Vil du ikke have den slags e-mails, så sig det i et svar, og vi holder op.

Når du først er logget ind, får kontoen sit eget private hjørne af Googles
**Cloud Firestore**-database, på `users/<your uid>/`. Sikkerhedsreglerne giver det hjørne
til det uid **og til ingen anden** — ingen anden konto kan læse det, heller ikke ved at
gætte URL'er. Indeni:

| Hvad | Hvorfor det er der |
| --- | --- |
| Dine **bands** — navne, landet du får betaling i, indstillinger for drikkepengekrukke og betalingsmetoder, plakattekst, mål og din **liste over sangønsker** | så et band findes på hver enhed, du logger ind på |
| **Tilstanden for hvert bands Stripe-forbindelse** — test eller live, typen og de sidste fire tegn af nøglen (`rk_live_…wxyz`), hvornår du forbandt, vores id for forbindelsen, Stripes id for webhooken, og hvornår Stripe første gang nåede os | så hver enhed kan vise, om kortdrikkepenge er forbundet |
| En **liste over gemte kortdrikkepenge** — Stripes id for hver drikkepengebetaling, hvor i din historik den er, og hvornår vi gemte den, uden navne og uden hilsner | så drikkepenge, der meldes to gange, gemmes én gang |
| **Appens indstillinger**, herunder dine notifikationspræferencer | så en enhed, du tilføjer, allerede er sat op |
| **Sessionsregistreringer og drikkepengehistorik** — herunder **de navne og hilsner, fans knytter til deres drikkepenge**, og enhver **sang, en fan har ønsket** | fordi netop den historik er det, du bad om at kunne se på den anden enhed |
| Den **live-session**, der kører lige nu | så en skærm nummer to kan slutte sig til aftenens sæt |
| Dine **enheder** — det navn, hver enkelt giver sig selv (“Nikitas iPhone”), dens platform og model, dens brugerfladesprog, om den er et spillesteds enhed, hvilke bands den har en Stripe-nøgle til og de sidste fire tegn af den nøgle, om den kan scanne en kode, id'et for den seneste overførsel af en nøgle til den, hvornår den blev set første og sidste gang, og (hvis du slog notifikationer til) et **push-token** | så Indstillinger → Sikkerhed kan liste dem, så appen kan fortælle dig, hvor din nøgle er, så den kan overføre nøglen til en anden enhed, så en notifikation når den rette enhed på det rette sprog, og så du kan tilbagekalde en |
| Et lille **profildokument** — det kontonavn, du valgte, hvilken udbyder du brugte, hvilken version af vilkårene du accepterede, på hvilket sprog og hvornår, og hvornår appen første gang viste dig en ændring af dem | så kontovælgeren kan sætte navn på den, og så vi kan se, hvilke vilkår der gælder for dig |
| De **loginmetoder, du beholdt,** sidste gang du valgte dem i “Sign out everywhere else” — det id, Google eller Apple gav din konto, og hvornår det begyndte at gælde | så kun de kan åbne din konto |
| Et **klokke-feed** — en begrænset liste over nylige drikkepenge og sangønsker, der ankom, mens intet sæt kørte | så du kan indhente det, du gik glip af |

Og så det vigtige, ligeud: **uden en konto og kun med Stripe når en fans navn og hilsen aldrig
vores server. Med en konto gemmes de på Googles servere under kunstnerens uid, som en del af
den kunstners egen synkroniserede historik**, og — som de næste afsnit forklarer — **er det nu
for det meste vores server, der skriver dem dertil.** Ingen anden konto kan læse dem, og der
udledes intet af dem. Som operatør har vi teknisk adgang til databasen, og vi bruger den kun
til at drive, sikre og reparere tjenesten. Navnene og hilsnerne fjernes efter **24 måneder**;
beløbene bliver, så længe bandet gør.

Logger du ud, går enheden tilbage til den lokale tilstand. Det sletter ikke kontoens data —
se *At slette ting* nedenfor.

#### Din Stripe-nøgle, når du logger ind

**En nøgle, du forbinder i den nuværende app, bliver på dine enheder.** Appen gemmer den på den
enhed, hvor du indsætter den, og bruger den kun til at tale med Stripe. Vores server kan ikke
læse den og ikke bruge den. Nøglen passerer kun gennem vores server, hvis du overfører den til
en anden enhed, og så er den krypteret, og vi kan ikke åbne den. Det gælder med en konto, som
gæst og uden en konto.

- **I en installeret app** ligger nøglen i enhedens nøglering.
- **I en browser ligger en indlogget kunstners nøgle nu også i den browsers egen lagring.** Det
  er en svagere beskyttelse end en nøglering: et skadeligt script på vores side kunne læse den.
  Brug kun browserversionen på en enhed, du stoler på, og vælg hellere en installeret app, hvor
  du kan.
- **En anden enhed får kun nøglen, hvis du lægger den der,** ved at indsætte den eller ved at
  overføre den, se nedenfor. En enhed uden nøglen kører stadig sæt og viser dine drikkepenge.
- **Et spillesteds enhed får aldrig en nøgle.**

#### Hvad vi opbevarer i stedet for nøglen

Er du logget ind med Apple eller Google, sætter appen en **webhook** op på din Stripe-konto, så
kortdrikkepenge når alle dine enheder. Det er en adresse på vores server, som Stripe melder
betalinger til. For hvert band opbevarer vi:

- webhookens **signeringshemmelighed**. Den beviser, at en melding virkelig kommer fra Stripe.
  Den giver ingen adgang til din Stripe-konto. Vi gemmer den krypteret (en AES-256-nøgle pr.
  hemmelighed, som selv er pakket ind af Google Cloud KMS);
- **id'erne** for din konto, bandet, webhooken og den webhook, den erstattede, og om den er i
  test- eller live-tilstand;
- id'erne for dit **drikkepengelink** og dine **sangønske-links**, tidligere inklusive, med
  sangtitlerne, så vi kan genkende drikkepenge;
- et tilfældigt **mærke**, der viser, hvilke af dine bands der deler én Stripe-konto, så en
  betaling på en kortlæser tælles én gang;
- **hvornår** du forbandt, hvornår Stripe første gang nåede os, og hvor langt vi er nået med at
  liste dine ældre drikkepenge.

Ingen konto kan læse denne post, ikke engang din. De dele, din app har brug for, står i
tabellen ovenfor. Posten forsvinder, når du afbryder Stripe, fjerner bandet eller sletter
kontoen.

**En gæstekonto har ingen webhook, og når en gæsts nøgle først kun ligger på gæstens enhed,
opbevarer vi ingen sådan post for gæsten.** Kortdrikkepenge kommer kun ind, mens appen er åben
på den enhed, der har nøglen. Den enhed spørger selv Stripe og gemmer drikkepengene på gæstens
konto. Det samme gælder en indlogget kunstner, hvis nøgle ikke tillader webhooks, indtil
vedkommende opretter en ny.

#### Hvad Stripe melder til os, også når det ikke er drikkepenge

En webhook kan ikke begrænses til drikkepenge. **Stripe melder hvert gennemført betalingsforløb
og hver vellykket betaling på din Stripe-konto til os,** også dem, der intet har med live.tips
at gøre. En sådan melding kan indeholde det, Stripe ved om betaleren, såsom et navn, en
e-mailadresse, et beløb og de sidste cifre på et kort.

Vores server læser hver melding for at afgøre, om det er drikkepenge. **Drikkepenge** er en
betaling gennem et af dine live.tips-links eller en betaling på en kortlæser. Betalinger på en
kortlæser indeholder intet, der skelner drikkepenge fra et salg, så **hver eneste af dem tæller
som drikkepenge**, uden navn. Når appen første gang henter tidligere drikkepenge, ser den højst
tilbage til to dage, før du oprettede bandet, så salg på en kortlæser fra tiden, før du
forbandt Stripe, kan også dukke op som drikkepenge. Sælger du også ting med en kortlæser, så
brug en separat Stripe-konto til det.

**Af alt andet gemmer vi intet:** intet navn, intet beløb, ingen kopi af meldingen og ingen
logpost med dens indhold.

Mens du forbinder, melder Stripe også en ændring af dit betalingslink. Appen foretager den
ændring for at teste forbindelsen, og meldingen indeholder intet om en betaler.

#### At overføre nøglen til en anden enhed

Du kan overføre nøglen mellem to enheder, der er logget ind på din konto. Den ene viser en
kode, den anden scanner den. **Nøglen passerer krypteret gennem vores server, og vi kan ikke
åbne den:** det, der åbner den, findes kun i koden på skærmen, og det når aldrig os. Så længe
overførslen står åben, gemmer vi også id'erne for bandet og for den enhed, der bad om nøglen.
Den krypterede nøgle kan hentes i fem minutter, og kun fra din konto. Posten slettes, når den
anden enhed har nøglen, og ellers inden for cirka 15 minutter.

#### Stripe-nøgler, vi stadig opbevarer

Tidligere versioner af appen flyttede en indlogget kunstners eller en gæsts nøgle til vores
server. Har du forbundet Stripe på den måde, gælder dette, indtil du skifter over, dog
længst til den 15. januar 2027:

- **Nøglen ligger stadig på vores server,** krypteret på samme måde som
  signeringshemmeligheden. Ingen konto kan læse den tilbage, ikke engang din. Vores server kan
  dekryptere den.
- **Vi bruger den kun til at nå Stripe for dig:** til at oprette og ændre dine drikkepengelinks
  og sangønske-links, til at læse dine drikkepenge og til at administrere en webhook, hvor
  nøglen tillader en. Din app når Stripe gennem vores server til dette.
- **Sammen med nøglen opbevarer vi** id'erne for din konto og bandet samt dit drikkepengelink
  og dine sangønske-links med sangtitlerne. Hvis nøglen tillod en webhook, opbevarer vi også
  dens id og signeringshemmelighed.
- **Når vi læser dine drikkepenge, støder vores server også på de andre betalinger på din
  Stripe-konto.** Vi gemmer intet af dem.
- **Vores server tager ikke imod nye nøgler.** En tidligere version af appen kan ikke længere
  forbinde en nøgle. Genindlæs siden, eller opdater appen for at forbinde Stripe; den nye nøgle
  bliver så på din enhed.

**Hvordan det slutter.** Appen vil bede dig om at oprette en ny nøgle i Stripe, som så
bliver på din enhed. **Den sidste dag for dette er den 14. januar 2027**, samme dag for
alle. **Så snart din nye nøgle er forbundet, sletter vi vores kopi af den gamle.** Slet også
den gamle nøgle i Stripe; appen viser dig, hvilken det er.

**Skifter du ikke over i tide, sletter vi den gemte nøgle den 15. januar 2027.** Indtil den
er slettet, forbliver nøglen krypteret, og vi bruger den kun som beskrevet ovenfor. Fans kan
stadig betale dig, men kortdrikkepenge kommer måske ikke længere ind i appen, før du
forbinder en ny nøgle. Vi beholder bandets post over drikkepengelinks, uden nøglen, så dine
links stadig genkendes, når du kommer tilbage.

#### Hvad det ændrer at logge ind

Sagt uden eufemisme: **for en konto, man er logget ind på, står der en live.tips-server i vejen
mellem Stripe og din historik.** Vi rører stadig aldrig pengene — et kort-tip oprettes på din
Stripe-konto, lander i din Stripe-saldo og udbetales efter din Stripe-plan. Det, der ændrer
sig, når du logger ind, er *data*-vejen, ikke *penge*-vejen. Logger du aldrig ind, gælder intet
af dette, og appen taler stadig direkte med `api.stripe.com` og ikke med nogen anden.

#### At tilføje en enhed med en QR-kode

For at tilføje en enhed viser du en QR-kode fra en enhed, der allerede er logget ind. Koden er
tilfældig, **kan kun bruges én gang og udløber om to minutter**, og den nye enhed får intet,
før du trykker *bekræft* på den gamle. Så længe det håndtryk står åbent, gemmer vi koden, det
navn den nye enhed gav sig selv, og dens platform — og posten slettes, når den udløber. En
fotograferet QR-kode er værdiløs uden dit bekræftende tryk. At tilføje en enhed giver den
aldrig din Stripe-nøgle.

## Sangønsker

Et band kan slå **sangønsker** til: fans vælger så en sang fra kunstnerens liste og betaler
eventuelt for at skubbe den op i køen. Et ønske er blot drikkepenge, der også bærer,
**hvilken sang** der blev bedt om — så det samme navn og den samme hilsen, en fan kan knytte
til drikkepenge, gælder også her, og de gemmes og opbevares præcis som alle andre drikkepenge
(nedenfor). Den offentlige kø, en fan ser, viser kun **totaler pr. sang** — hvor meget en
sang har trukket, og hvor den ligger — og bærer **ingen fan-navne**. Uden en konto lever
hele listen over sangønsker og dens historik kun på enheden.

## Push-notifikationer

Når du er logget ind, kan appen sende dig en **push-notifikation** — men kun hvis du slår
det til, pr. enhed, og kun efter at din enheds styresystem har givet tilladelse. Den findes
af én grund: drikkepenge eller et sangønske, der lander, **mens du ikke kører et sæt**, så
du hører om de drikkepenge, du ellers ville have gået glip af. Drikkepenge, der ankommer,
mens din scene er live, sender intet — du ser jo allerede på dem.

Der er én undtagelse. Hvis vores server stadig har din Stripe-nøgle, sender vi dig også
**én** påmindelse før den sidste dag for at oprette en ny nøgle, der bliver på din enhed.
Den går til hver enhed, hvor du har slået notifikationer til. Vi noterer på din konto,
hvornår vi sendte den, så du ikke får den to gange. Notatet slettes sammen med din konto.

- For at levere en push har Googles **Firebase Cloud Messaging (FCM)** brug for et
  **push-token** til enheden. På Apple-enheder går beskeden også gennem Apple. Vi gemmer tokenet
  og enhedens brugerfladesprog på enhedens
  egen post under din konto, og det slettes i det øjeblik, du slår notifikationer fra,
  tilbagekalder enheden eller logger ud. Døde tokens luges væk automatisk.
- Selve notifikationen fortæller, hvad der ankom — et beløb og en fans navn eller en
  sangtitel, hvis vedkommende efterlod ét. Den samme korte liste opbevares i din kontos
  **klokke-feed**, begrænset til de seneste hundrede poster, så du kan rulle tilbage gennem
  det, der kom ind, mens du var væk.
- På nettet kræver levering af en push en lille **service worker** i sidens rod og
  Firebase-messaging-SDK'et, som din browser henter fra Google (`gstatic.com`) første gang.
  Web-push bæres derefter af din browsers egen push-tjeneste (for Chrome er det Googles).
  Der gemmes intet push-token hos os, medmindre du slog notifikationer til.
- **En gæstekonto og en enhed uden konto får ingen push-notifikationer**, fordi en push
  kræver en konto, vi kan levere til, og et token, du valgte at give.

## Hvor alt dette fysisk bor

Cloud Firestore, vores Cloud Functions og den Cloud KMS-nøgle, der beskytter hemmelighederne
ovenfor, hostes i **Den Europæiske Union** — databasen i Googles `eur3`-multiregion,
funktionerne og nøgleringen i `europe-west1`.

**Firebase Authentication kører i USA.** Logger du ind, behandles dit bruger-id og, medmindre du
er gæst, din e-mailadresse og dit navn der. Firebase Cloud Messaging, som bringer
push-notifikationer ud, kan behandle data overalt, hvor Google har faciliteter. Resend, som
bringer vores e-mail ud, gemmer sine data i USA. Cloudflare og GitHub arbejder gennem servere
over hele verden.

Disse overførsler bygger på **EU-US Data Privacy Framework**, hvor selskabet er certificeret, og
ellers på Europa-Kommissionens **standardkontraktbestemmelser** i det pågældende selskabs vilkår
for databehandling. Skriv til os, hvis du vil vide, hvor du kan læse dem.

Google fungerer som vores
databehandler under
[Firebases privatlivs- og sikkerhedsvilkår](https://firebase.google.com/support/privacy) og
sin egen [privatlivspolitik](https://policies.google.com/privacy). Som enhver stor udbyder
kan Google inddrage infrastruktur uden for EU til support og sikkerhed; det er reguleret af
de vilkår, ikke af os. Push-notifikationer rejser, når de først er overdraget til Firebase
Cloud Messaging og din browsers eller telefons push-tjeneste, over de selskabers
infrastruktur for at nå din enhed.

## Stripe

Når en fan betaler med kort, er vedkommende på **Stripes** betalingsside, ikke vores.
Stripe indsamler og behandler deres betalingsdata som selvstændig dataansvarlig under
[Stripes privatlivspolitik](https://stripe.com/privacy). Vi ser aldrig kortnumre.

Appen behandler også betalinger, der tages med en kortlæser på den samme Stripe-konto, som
drikkepenge, så de betalinger vises, uden navn, i kunstnerens historik.

Hvordan dine drikkepenge når frem til dig afhænger af tilstanden:

- **Uden en konto** læser kunstnerens app deres egne drikkepenge fra Stripe med kunstnerens
  egen begrænsede nøgle — direkte fra enheden til `api.stripe.com`. **Der er ingen
  live.tips-server i den vej.**
- **Når du er logget ind med Apple eller Google**, melder Stripe betalinger til vores server,
  og vi gemmer drikkepengene i den kunstners egen Firestore-historik. En enhed, der har nøglen,
  læser også selv drikkepenge fra Stripe, under et sæt og for at indhente tidligere, og sender
  dem til vores server, som gemmer hver drikkepengebetaling én gang. **I denne tilstand er der
  en live.tips-server i vejen** — for drikkepengedataene, aldrig for pengene. En fans navn og
  hilsen, hvis der er efterladt nogen, rejser med drikkepengene ind i den kunstners egen
  historik og stopper der. Sammen med hver drikkepengebetaling opbevarer vi Stripes reference
  for betalingen.
- **Som gæst** læser enheden drikkepengene direkte fra Stripe og gemmer dem i gæstens egen
  Firestore-historik.
- **Så længe vi stadig opbevarer en tidligere nøgle**, læser appen drikkepenge fra Stripe
  gennem vores server.

## Relæet — kun hvis Revolut, MobilePay eller Monzo er slået til

Opsætninger med kun Stripe og uden konto rører aldrig dette.

Revolut, MobilePay og Monzo tilbyder ingen måde, hvorpå en app kan bekræfte, at en
betaling er sket, så de drikkepenge sendes gennem et lille open source-relæ, som vi driver
på **Firebase** — Cloud Functions og Firestore i `europe-west1`, med fanens drikkepengeside
serveret fra **`tip.live.tips/t/<id>`**. Det rører aldrig penge. For at lade din enhed styre
siden opretter appen et **anonymt bruger-id** i Firebase Authentication, uden navn og uden
e-mail. Her er alt, hvad relæet håndterer.

### Hvad kunstneren gemmer

At oprette en drikkepengeside gemmer kunstnerens **visningsnavn, deres offentlige hilsen,
deres valuta og de betalingsoplysninger, de har valgt at offentliggøre** (deres
Stripe-betalingslink, Revolut-brugernavn, MobilePay Box-ID, Monzo-brugernavn) og, hvis
sangønsker er slået til, **deres offentlige sangliste og priserne pr. sang**. Det hele er
oplysninger, som kunstneren alligevel bevidst offentliggør over for sine fans.

- **Opbevaring: en drikkepengeside uden en konto bag sig slettes automatisk efter 90 dages
  inaktivitet.** En drikkepengeside, der hører til en konto, man er logget ind på, lever
  lige så længe som det band, den hører til.
- Kunstneren kan slette den **med det samme** fra appen, når som helst.
- Der indsamles aldrig e-mailadresse, adgangskode, juridisk navn eller bankoplysninger her.
- Sidens hemmelighed gemmes **kun som et hash**. Vi kunne ikke fortælle dig hemmeligheden,
  hvis du spurgte; vi kan kun tjekke en.

### Hvad en fan sender

Drikkepengeformularen beder om et **beløb** og valgfrit et **navn** og en **hilsen** — og,
for et sangønske, hvilken sang. Det er hele formularen. Ingen e-mail, intet telefonnummer,
ingen konto. Du kan give drikkepenge uden et navn eller en hilsen; der sker ikke noget, hvis du
udelader dem. Begge dele kan blive vist på en skærm foran et publikum, så skriv venligst ikke
noget følsomt om dig selv eller andre.

Hvor den fan-skrevne tekst havner, og hvor længe, afhænger af, om kunstneren er logget ind:

- **Har drikkepengesiden ingen konto bag sig**, skrives drikkepengene til en **leveringskø**
  — et enkelt dokument, der findes for at blive overleveret til kunstnerens skærm. Når
  skærmen viser drikkepengene, **sletter kunstnerens enhed det dokument.** Sletningen *er*
  kvitteringen. Er kunstnerens skærm offline — telefonen låst, intet signal — **venter
  drikkepengene i den kø i omkring en time**, så de ikke bare går tabt, og går over i det
  øjeblik, skærmen forbinder igen. Forbinder ingen igen, **slettes de uset**, fejet væk
  efter en fast plan. For en kunstner uden konto er **den kø det eneste sted, fan-skrevet
  tekst gemmes på vores server, og den ryddes inden for cirka 70 minutter.**
  Der er én undtagelse: Flytter kunstneren siden ind i en konto i det tidsrum, flytter de
  ventende drikkepenge med ind i den kontos historik. Der fjernes navne og hilsner efter 24
  måneder.
  For at opdage
  dobbelttryk gemmer vi også et envejsfingeraftryk af drikkepengene, indtil de næste drikkepenge
  ankommer, eller siden slettes.
- **Hører drikkepengesiden til en konto, man er logget ind på**, er der ingen kø. Vores
  server skriver drikkepengene **direkte ind i den kunstners egen historik** under deres uid
  — ind i aftenens session, hvis et sæt kører, eller ind i bandets eget arkiv, hvis ikke.
  Der bliver de, **så længe bandet gør**, bortset fra at **dit navn og din hilsen fjernes efter
  24 måneder**. Drikkepenge med kort gemmes i den samme historik. Kunstnerens betalingsudbyder
  fører sine egne registreringer.
- Dit navn og din hilsen placeres også i den **betalingsnote**, der åbner i Revolut,
  MobilePay eller Monzo — det er sådan, kunstneren ved, hvem der gav drikkepenge. De
  selskaber behandler det derefter under deres egne privatlivspolitikker.
- Relæet fører **ingen drikkepengehistorik på tværs af kunstnere**. Det kan ikke vise dig,
  os eller nogen anden en liste over, hvem der har givet drikkepenge til hvem på tværs af
  kunstnere.

### IP-adresser og misbrugsbeskyttelse

En åben formular, som hvem som helst kan sende til, kræver en vis beskyttelse mod bots, så:

- Din IP-adresse sendes til **Cloudflare Turnstile** — et anti-bot-tjek, der kører på
  drikkepengesiden — for at verificere, at du ikke er en bot. Turnstile er Cloudflares
  produkt og bruges i stedet for en CAPTCHA, der profilerer dig. Selve relæet kører på
  Firebase. Se [Cloudflares privatlivspolitik](https://www.cloudflare.com/privacypolicy/).
- Din IP bruges også til at **rate-limite** forespørgsler — at sende drikkepenge, at oprette
  en drikkepengeside, at indløse en kode til at tilføje en enhed. Det, vi gemmer til det, er
  et **saltet kryptografisk hash af IP-adressen**, aldrig selve IP-adressen, i cirka **tre
  timer**, og så slettes det. Saltet er en serverhemmelighed: uden det nægter koden at gemme
  noget som helst i stedet for at beholde et hash, der kunne vendes om.
- **Googles driftslogfiler** registrerer de tekniske detaljer om forespørgsler til relæet —
  URL, tidspunkt, status — i en begrænset periode. Vores kode logger ingen navne, ingen
  hilsner, ingen hemmeligheder og ingen headere; nogle få poster bærer en kontos eller en enheds
  interne id. Google fungerer som vores databehandler.

### Tællere

Relæet tæller, **hvor mange drikkepenge** en given drikkepengeside har videresendt, så vi
kan opdage misbrug og vide, om tingen overhovedet bliver brugt. Det er et tal. Det
indeholder ingen fan-data.

## Hvem behandler hvad

| Hvem | Hvad de får | Hvorfor |
| --- | --- | --- |
| **Google (Firebase)** | Konti, en indlogget kunstners synkroniserede data, den krypterede signeringshemmelighed, en Stripe-nøgle, vi stadig opbevarer (krypteret), en nøgle på vej mellem to enheder (krypteret, og vi kan ikke åbne den), de meldinger, Stripe sender os, relæet, push-tokens og levering, serverlogfiler | Den valgfrie konto, det valgfrie relæ og push-notifikationer |
| **Google Cloud KMS** | Nøglerne, der pakker en signeringshemmelighed eller en Stripe-nøgle, vi stadig opbevarer, ind (aldrig hemmeligheden i klartekst) | At holde dem ulæselige i hvile |
| **Apple** | Dit login, hvis du bruger Log ind med Apple, og push-notifikationer på Apple-enheder | Login og push |
| **Valutakurstjenester** (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`) | IP-adressen på den enhed, der beder om dagens kurser | At vise beløb i én valuta |
| **Stripe** | Fanens betalingsdata, som selvstændig dataansvarlig; de forespørgsler, appen foretager med kunstnerens nøgle, direkte fra enheden; og, så længe vi stadig opbevarer en tidligere nøgle, de forespørgsler, vores server foretager med den | Drikkepenge med kort |
| **Cloudflare** | IP-adressen og user-agenten på alle, der indlæser dette website; besøgsstatistikken beskrevet ovenfor; og fanens IP-adresse, til Turnstile-tjekket på drikkepengesiden. Og vores DNS. | At levere og beskytte websitet, tælle besøg og holde bots væk fra drikkepengeformularen |
| **Resend** | E-mailadressen, navnet og teksten i en besked, vi sender til en indlogget bruger | At sende e-mail fra live.tips |
| **GitHub** | IP-adressen og user-agenten på alle, der indlæser dette website | Hosting af websitet |
| **Din browsers / telefons push-tjeneste** (f.eks. Googles for Chrome) | Et push-token og notifikationens indhold, hvis du slog notifikationer til | Levering af push-notifikationer |
| **Revolut / MobilePay / Monzo** | Hvad end fanen gør i deres egen app, betalingsnoten inklusive | Disse betalingsmetoder |

Vi sælger intet til nogen, og der er ingen andre på den liste.

## Retsgrundlag, hvis du har brug for et (GDPR)

- At drive en konto, du har bedt om, at synkronisere dine egne data til dine egne enheder, at
  forbinde din Stripe-konto, at sende en krypteret nøgle videre mellem dine enheder, at
  opbevare en tidligere Stripe-nøgle, indtil du skifter over, at drive relæet for en kunstner,
  der har slået det til, og at sende en push, du har slået til: **opfyldelse af en kontrakt**
  med kunstneren, artikel 6, stk. 1, litra b.
- For fans' drikkepenge og for de andre betalinger, vi ser på en kunstners Stripe-konto, er det
  kunstneren, der bestemmer, og vi handler for kunstneren. Retsgrundlaget er derfor
  kunstnerens: normalt **legitim interesse**, artikel 6, stk. 1, litra f, i at se og registrere
  de drikkepenge, vedkommende modtager, og i at finde dem blandt sine betalinger. Navn og
  hilsen er valgfrie, og du kan gøre indsigelse. Af betalinger, der ikke er drikkepenge, gemmer
  vi intet.
- Rate limiting, Turnstile, kvoter baseret på hashede IP-adresser og tilbagekaldelse af
  enheder: **legitim interesse**, artikel 6, stk. 1, litra f, i at forhindre, at en gratis, åben
  tjeneste ødelægges af bots og svindel, og i at holde kunstneres konti sikre.
- Serverlogfiler: **legitim interesse** i at drive og sikre tjenesten.
- Besøgsstatistik og lejlighedsvise e-mails om selve tjenesten: **legitim interesse** i at
  vide, om projektet bliver brugt, og i at fortælle dets brugere, hvad der berører dem. Du
  kan til enhver tid gøre indsigelse mod begge dele.

Du har ikke pligt til at give os nogen data. Uden en konto kan vi ganske enkelt ikke tilbyde
synkronisering, og uden en Stripe-nøgle på en af dine enheder kan appen ikke forbinde
kortdrikkepenge. Vi træffer ingen automatiske afgørelser om dig, der har retsvirkning eller på
tilsvarende vis påvirker dig betydeligt.

## At slette ting

Dette betyder mere end noget løfte, vi kunne give om det, så her er præcis, hvad der findes
i dag.

- **Din Stripe-nøgle**: at logge ud sletter den fra den enhed. At afbryde Stripe i appen
  sletter den fra den enhed, du gør det på; dine andre enheder beholder deres kopi, indtil du
  fjerner den der eller logger ud. Kun hvis du sletter nøglen i Stripe, er det slut med den
  overalt.
- **Webhooken**: når du afbryder Stripe, fjerner et band eller sletter din konto på en enhed,
  der har nøglen, fjerner appen webhooken fra din Stripe-konto. Så længe vi stadig opbevarer en
  tidligere nøgle, gør vores server det i stedet. Uden en nøgle kan ingen af dem gøre det, og
  appen fortæller dig, hvad der er tilbage i Stripe, som du skal slette. Vi sletter vores side
  under alle omstændigheder og afviser alt, hvad Stripe stadig sender.
- **Ingen konto**: fjern dine profiler i appen, og afinstaller den derefter. Havde du en
  drikkepengeside, så slet den først; ellers slettes den efter 90 dages inaktivitet.
- **Et band**: fjerner du et band i appen, slettes det bands cloud-data — dets indstillinger,
  dets signeringshemmelighed, en Stripe-nøgle, vi stadig opbevarer, dets sessioner, dets
  drikkepengehistorik, dets drikkepengeside og dets poster i klokke-feedet — sammen med kopien
  på enheden. Det er færdigt kort efter, at du har fjernet det.
- **En drikkepengeside**: slet den, eller generér den igen i appen, og den bliver
  øjeblikkeligt visket ud af relæet, eventuelle ventende drikkepenge inklusive.
- **Push-notifikationer**: slå dem fra på en enhed, og dens push-token slettes. Klokke-feedet
  ryddes sammen med bandet eller kontoen.
- **En enhed**: Indstillinger → Sikkerhed lister dine enheder. Du kan tilbagekalde en eller
  logge ud alle andre steder. At logge ud alle andre steder afslutter de andre sessioner; en
  enkelt tilbagekaldt enhed logges ud, næste gang den er online, og dens Stripe-nøgle slettes
  da. En stjålet enhed kan beholde nøglen, så slet også den nøgle i Stripe.
- **Hele din konto**: appen sletter den, fra din kontos login-indstillinger, sammen med alle
  bands, drikkepengesider, historikker og enheder under den, signeringshemmelighederne og
  enhver Stripe-nøgle, vi stadig opbevarer. Dine andre enheder forlader derefter kontoen af sig
  selv og sletter dens Stripe-nøgler: en enhed, hvor appen er åben, kort efter, og en enhed,
  hvor den er lukket, eller som er offline, næste gang du åbner appen dér med forbindelse. Kan
  du ikke komme ind i appen, så skriv til **[contact@live.tips](mailto:contact@live.tips)**, så
  gør vi det i hånden.
- **Hvad der bliver et stykke tid**: tekniske registreringer, der er nødvendige for at gøre
  sletningen færdig, for at forhindre dine andre enheder i at skrive til en slettet konto og
  for at ignorere gentagne beskeder fra Stripe, i nogle få dage, og eventuelle databasebackups,
  indtil de udløber. Produkter, priser, sangønske-links og betalinger på kunstnerens egen
  Stripe-konto tilhører kunstneren og bliver der; kunstneren kan slå linkene fra i Stripe.
- **Ubrugte konti**: vi sletter ikke en konto automatisk, blot fordi den ikke bruges. Slet den selv,
  eller bed os om det.

## Hvis noget går galt

Hvis personoplysninger, vi opbevarer, bliver eksponeret på en måde, der udsætter mennesker for
risiko, anmelder vi det til den finske databeskyttelsesmyndighed inden for 72 timer, efter at vi har
fået kendskab til det, og vi underretter de berørte personer og kunstnere uden unødig forsinkelse.

## Dine rettigheder

Du kan bede os om at:

- give dig **en kopi** af det, vi har om dig, eller **rette** det;
- **slette** det;
- **begrænse**, hvordan vi bruger det, mens et spørgsmål afklares;
- udlevere de data, du har givet os, i et almindeligt format, så du kan **flytte dem et andet
  sted hen**;
- holde op, hvor vi støtter os på legitim interesse: du har **ret til at gøre indsigelse**.

Skriv til **[contact@live.tips](mailto:contact@live.tips)**. Det er gratis, og vi svarer **inden for
en måned**. Vi kan bede om noget, der viser, at dataene er dine.

Du kan også klage til databeskyttelsesmyndigheden der, hvor du bor. I Finland er det
**Databeskyttelsesombudsmandens kontor** (Office of the Data Protection Ombudsman),
[tietosuoja.fi](https://tietosuoja.fi/en/), P.O. Box 800, 00531 Helsinki, tietosuoja@om.fi.

I praksis er det meste allerede i dine egne hænder: en kunstner kan slette en
drikkepengeside eller et band fra appen når som helst, ikke-leverede drikkepenge fra fans på en
side uden konto ryddes inden for cirka en time,
medmindre siden forinden flyttes ind i en konto, og bruger du kun Stripe og logger aldrig ind, har
vi slet aldrig haft dine drikkepenge.

## Børn

live.tips er ikke rettet mod børn. En drikkepengeside er åben for alle, så hvis et barn har
efterladt et navn eller en hilsen, så skriv til os, og vi hjælper med at fjerne det.

## Ændringer

Vi opdaterer denne side, når softwaren ændrer sig. Hvis en ændring har betydning for dig, fortæller
appen dig det, når du åbner den, og før ændringen træder i kraft, når vi kan. Vi sender ikke
individuelle e-mails om det, medmindre loven kræver det af os. Fordi hele projektet er open source,
ligger **hver eneste tidligere version af denne politik i den offentlige git-historik** — du
kan se præcis, hvad der ændrede sig, og hvornår.

## Sprog

Denne politik udgives på alle de sprog, siden understøtter, som en service. Hvis en
oversættelse og den engelske version er uenige, er **den engelske version originalen**, men
forskellen bruges aldrig til at begrænse dine rettigheder.
