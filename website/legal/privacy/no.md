---
title: Personvernerklæring
description: live.tips setter ingen egne informasjonskapsler, har ingen annonser og ingen sporing på tvers av nettsteder, bare enkel besøksstatistikk uten informasjonskapsler, og virker helt uten konto. Velger du å logge inn, står det her nøyaktig hva som lagres, hvor, av hvem, og hvor lenge.
updated: 2026-12-30
updated_label: Sist oppdatert 30. desember 2026
---

live.tips er en tipskrukke med åpen kildekode for artister. Den drives av **Nikita Rabykin**,
en enkeltutvikler i Finland, ikke et selskap. Hvis noe av det som står nedenfor betyr noe for deg, skriv
til **[contact@live.tips](mailto:contact@live.tips)** — den adressen når fram til et menneske.

Denne erklæringen er ærlig om de kjedelige delene. Vi sier heller «vi beholder navnet ditt så
lenge du beholder bandet» enn å påstå at vi ikke beholder noe og ta feil.

## Kortversjonen

- **En konto er valgfri.** Appen virker helt uten konto, og det er fortsatt standarden. Vil du ha
  bandene og historikken din på en enhet nummer to, kan du logge inn — og da lagres noe av det på
  en tjener, og mer av det enn før. Hva som er hva, står nedenfor.
- **Vi setter ingen informasjonskapsler.** Cloudflare, som beskytter nettstedet, kan sette en strengt
  nødvendig informasjonskapsel for sikkerhet. Stripes egne betalingssider bruker Stripes informasjonskapsler.
- **Enkel besøksstatistikk, og ikke noe mer.** Vi bruker Cloudflare Web Analytics for å se omtrent
  hvor mange som besøker nettstedet. Det setter ingen informasjonskapsler og følger deg ikke til
  andre nettsteder. Det finnes ingen annonser.
- **Logger du inn, kan vi se e-postadressen din.** Med Logg inn med Apple kan du skjule den. Vi
  bruker den bare til å skrive til deg om selve tjenesten, aldri til markedsføring.
- **Vi rører aldri pengene dine.** Tips går rett fra fansen til artistens egen
  Stripe-, Revolut-, MobilePay- eller Monzo-konto. Det finnes aldri noen live.tips-saldo.
- **Uten konto og med bare Stripe når nøkkelen din og tipsene dine aldri en live.tips-server.**
  Logger du inn, går tipsene dine via oss, slik at vi kan legge dem på de andre enhetene dine.
  Det er den ærlige prisen for å logge inn, og den står i sin helhet nedenfor.
- **En Stripe-nøkkel du kobler til i den nåværende appen, blir på enhetene dine,** enten du er
  innlogget eller ikke. Serveren vår kan ikke lese den. Nøkler som innloggede artister koblet
  til i en tidligere versjon, ligger fortsatt på serveren vår, kryptert, til artisten går over
  eller vi sletter dem. Se *Stripe-nøkler vi fortsatt har*.
- **Push-varsler er nye, valgfrie og bare for innloggede kontoer.** Ingenting pushes til en enhet
  som aldri slo dem på, og en enhet uten konto får aldri ett i det hele tatt.
- Serverne vi driver, ligger på Googles Firebase. De finnes hvis en artist slår på Revolut,
  MobilePay eller Monzo — eller hvis vedkommende logger inn. Selve innloggingen (Firebase
  Authentication) behandles i **USA**.

## Hvem som er ansvarlig for hva

- **Vi er behandlingsansvarlig** (den som bestemmer hvorfor og hvordan opplysninger brukes) for kontoer
  og enheter, for sikkerhet og misbruksvern, for besøksstatistikk og for e-poster om tjenesten.
- **Artisten er behandlingsansvarlig for tipsene fra fansen sin**: navnene, hilsenene, beløpene
  og sangønskene. Det samme gjelder de andre betalingene som Stripe rapporterer til oss fra
  artistens konto. Begge deler håndterer vi for artisten, som artistens databehandler, etter
  vår [databehandleravtale](/no/dpa/). Er du fan, eller har du betalt artisten for noe annet,
  er det artisten som svarer for opplysningene dine. Du kan kontakte artisten eller oss; vi gir
  videre det som gjelder artisten, og hjelper artisten med å svare.

## Dette nettstedet

Nettstedet er statisk og driftes på **GitHub Pages**. Som vert mottar GitHub IP-adressen og
nettleserens user-agent til alle som laster en side — dette er helt vanlig loggføring på
vevtjeneren, det skjer før noe av koden vår kjører, og vi kan ikke slå det av.
GitHub behandler det under sin egen
[personvernerklæring](https://docs.github.com/en/site-policy/privacy-policies/github-privacy-statement).
Vi leser ikke de loggene, og GitHub viser dem ikke til oss.

Nettstedet leveres gjennom **Cloudflare**, som derfor også ser IP-adressen og nettleserens
user-agent for hver forespørsel, og filtrerer bort ondsinnet trafikk. For å skille mennesker fra
bot-er kan Cloudflare kjøre en liten sjekk i nettleseren din og sette en **strengt nødvendig
informasjonskapsel for sikkerhet** (for eksempel `cf_clearance` eller `__cf_bm`). Vi kan ikke lese noe om deg ut av den.

Utover Cloudflares egne skript for sikkerhet og hastighet laster disse sidene **én ting fra noen
andre**: det lille skriptet til Cloudflare Web Analytics som er beskrevet nedenfor. Skrifter, ikoner og bilder serveres fra live.tips selv.
Det finnes ingen Google Analytics, ingen tag manager, ingen annonsepiksel, ingen innebygd widget.

### Besøksstatistikk

Vi bruker **Cloudflare Web Analytics** fordi vi vil vite om noen i det hele tatt bruker dette
prosjektet. Det kjører på dette nettstedet og i **nettleserversjonen** av appen, som serveres fra
den samme adressen. Det forteller oss, i totaler: hvor mange besøk det var, hvilke sider som ble
åpnet, hvilket nettsted et besøk kom fra, landet, typen nettleser, system og enhet, og hvor raskt
sidene lastet. Tipssidene som fansen åpner på `tip.live.tips`, har det ikke.

Det setter ingen informasjonskapsler, lagrer ingenting i nettleseren din og sporer deg ikke på
tvers av andre nettsteder. Vi kobler ikke denne statistikken til kontoen din, og den inneholder
aldri tipsene dine, Stripe-nøkkelen din eller noe du skriver inn. Vil du helst ikke telles med,
stopper en innholdsblokkerer som blokkerer `cloudflareinsights.com`, det, og alt fortsetter å
virke.

Disse nettsidene lagrer **to verdier i nettleserens `localStorage`**, begge satt av deg, begge lesbare
bare fra denne adressen, og ingen av dem sendes noe sted (nettleserversjonen av appen lagrer mer; se
*Modus én*):

| Nøkkel | Hva den husker |
| --- | --- |
| `lt-landing-theme` | om du valgte lyse, mørke eller automatiske farger |
| `lt-langbar-dismissed` | at du lukket banneret «også tilgjengelig på ditt språk» |

Tømmer du nettleserlagringen, slettes de. De er ikke informasjonskapsler, de deles ikke, og de
identifiserer ingen.

## Appen har to modus, og forskjellen er hele historien

Alt nedenfor avhenger av ett spørsmål: **har du logget inn?**

### Modus én — ingen konto. Fortsatt standarden, fortsatt uendret.

Appen kjører **på artistens egen enhet**, og alt den vet, ligger der:

- Den **begrensede Stripe-nøkkelen** lagres i enhetens nøkkelring (iOS-/macOS-nøkkelring,
  Android Keystore) og sendes bare til `api.stripe.com`. **I nettleserversjonen finnes det ingen
  nøkkelring:** nøkkelen ligger i den nettleserens egen lagring, som er svakere beskyttelse. Bruk
  nettleserversjonen bare på en enhet du stoler på, og velg heller en installert app der du kan.
- **Tipshistorikk, økthistorikk, målet, listen over sangønsker og appinnstillinger** lagres i
  lokal enhetslagring. Dette omfatter navnene og hilsenene fansen legger ved tipsene sine.
- **Fjern profilene dine i appen før du avinstallerer den.** På Apple-enheter kan nøkkelen bli liggende
  i nøkkelringen etter en avinstallering, og på Android kan din egen Google-sikkerhetskopi inneholde
  appens data. Du kan også tilbakekalle nøkkelen i Stripe når som helst. Det finnes ingen
  skysikkerhetskopi hos oss.

**Med bare Stripe mottar vi aldri noe av dette.** Slår du på Revolut, MobilePay eller Monzo, opprettes
det en tipsside på serveren vår, se *Reléet*. Selve appen leveres uten analyse-SDK, uten krasjrapportering og
uten annonsekode — ingen, ikke engang deaktiverte. Det eneste tillegget er i
**nettleserversjonen**, der siden som laster appen, har besøksstatistikken som er beskrevet under
*Dette nettstedet*. (Push-varsler finnes, men de er en funksjon for innloggede og er av til du
slår dem på — se *Modus to*. En enhet uten konto får aldri ett.)

Tre presiseringer, slik at dette forblir helt sant:

- Appen henter **valutakurser** én gang om dagen fra offentlige kurs-API-er
  (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`). Dette er helt vanlige
  forespørsler om en offentlig liste med kurser. De inneholder ingen informasjon om deg, om
  artisten eller om noe tips — men, som enhver vevforespørsel, avslører de IP-adressen din for
  disse tjenestene.
- Bruker du **nettleserversjonen** av appen, laster nettleseren den ned fra vår statiske vert, og
  besøksstatistikken gjelder (se *Dette nettstedet* ovenfor).
- Appen inneholder Googles **Firebase**-programvare, som starter sammen med appen selv om du aldri
  logger inn. Nettleserversjonen laster den programvaren, og motoren som tegner opp appen, fra Googles
  tjenere (`gstatic.com`), så Google ser IP-adressen din. Google får ingen tips og ingen Stripe-nøkkel.

### Modus to — du har logget inn. Da forlater noen data enheten, med vilje.

Å logge inn er en bevisst handling. Ingenting logger deg inn for deg, og ingenting i appen slutter
å virke om du aldri gjør det. Du logger inn fordi du vil ha en enhet nummer to: telefonen i lomma
og nettbrettet på scenen som viser den samme kvelden, de samme bandene, den samme historikken.

Det virker bare hvis en tjener holder på dem. **Så det gjør den, og det er den ærlige prisen for
enhet nummer to.**

Tjeneren er **Firebase**, altså Google. Det finnes tre måter å ha en konto på:

- **Logg inn med Apple** eller **Logg inn med Google** — Firebase Auth mottar det leverandøren gir
  fra seg: en bruker-id (uid) og, som regel, en e-postadresse og et navn. (Med Apple kan du skjule
  e-postadressen din; Apple gir oss da en relé-adresse i stedet, og gir fra seg navnet ditt bare
  aller første gang du logger inn.)
- **En gjestekonto** — en anonym konto uten e-post og uten navn. Den synkroniserer og den kan
  tilbakekalles, men det finnes ingenting å gjenopprette den med om du mister enheten. Den er
  en uid og ikke noe mer. Korttips virker annerledes for en gjest, se *Stripe-nøkkelen din når
  du logger inn*, og en gjestekonto får ingen push-varsler.

**Vi kan se den e-postadressen og det navnet.** De vises i Firebase-konsollen vår, i listen over
kontoer. Vi bruker dem til å drive kontoen din og, sjelden, til å skrive til deg om selve
tjenesten: et problem som berører deg, en viktig endring, eller et spørsmål om hvorvidt tjenesten
skal fortsette. Vi sender verken markedsføring eller nyhetsbrev, og vi gir ikke adressen til andre
enn selskapene som formidler meldingen for oss (se *Hvem behandler hva*). Vil du ikke ha slike
e-poster, si det i et svar, så slutter vi.

Når du først har logget inn, får kontoen sin egen private krok av Googles **Cloud
Firestore**-database, på `users/<your uid>/`. Sikkerhetsreglene gir den kroken til den uid-en **og
til ingen andre** — ingen annen konto kan lese den, heller ikke ved å gjette URL-er. Inni den:

| Hva | Hvorfor det ligger der |
| --- | --- |
| **Bandene** dine — navn, landet du får betalt i, innstillinger for tipskrukke og betalingsmåter, plakattekst, mål og **listen din over sangønsker** | slik at et band finnes på hver enhet du logger inn på |
| **Tilstanden til hvert bands Stripe-tilkobling** — test eller live, hva slags nøkkel det er og de fire siste tegnene i den (`rk_live_…wxyz`), når du koblet til, vår id for tilkoblingen, Stripes id for webhooken, og når Stripe først nådde oss | slik at hver enhet kan vise om korttips er koblet til |
| En **liste over lagrede korttips** — Stripes id for hvert tips, hvor i historikken din det er, og når vi lagret det, uten navn og uten hilsener | slik at et tips som rapporteres to ganger, lagres én gang |
| **Appinnstillinger**, inkludert varselpreferansene dine | slik at en enhet du legger til, allerede er satt opp |
| **Øktregistreringer og tipshistorikk** — inkludert **navnene og hilsenene fansen legger ved tipsene sine**, og **enhver sang en fan har ønsket seg** | fordi den historikken er nøyaktig det du ba om å få se på den andre enheten |
| Den **liveøkten** som kjører akkurat nå | slik at en skjerm nummer to kan bli med på kveldens sett |
| **Enhetene** dine — navnet hver av dem gir seg selv («Nikitas iPhone»), plattformen og modellen, grensesnittspråket, om den er en delt enhet for spillestedet, hvilke band den holder en Stripe-nøkkel for, og de fire siste tegnene i den nøkkelen, om den kan skanne en kode, id-en til den siste flyttingen av en nøkkel til den, når den ble sett første og siste gang, og (hvis du slo på varsler) en **push-token** | slik at Innstillinger → Sikkerhet kan liste dem opp, slik at appen kan fortelle deg hvor nøkkelen din er, slik at den kan flytte nøkkelen til en annen enhet, slik at et varsel når riktig enhet på riktig språk, og slik at du kan tilbakekalle én |
| Et lite **profildokument** — kontonavnet du valgte, hvilken leverandør du brukte, hvilken versjon av vilkårene du godtok, på hvilket språk og når, og når appen første gang viste deg en endring av dem | slik at kontovelgeren kan sette navn på den, og slik at vi kan se hvilke vilkår som gjelder for deg |
| **Innloggingsmetodene du beholdt** sist du valgte dem i «Sign out everywhere else» — id-en Google eller Apple ga kontoen din, og når den begynte å gjelde | slik at bare disse kan åpne kontoen din |
| En **klokkefeed** — en avgrenset liste over nylige tips og sangønsker som kom mens ingen sett kjørte | slik at du kan ta igjen det du gikk glipp av |

Og så det viktige, rett fram: **uten konto og med bare Stripe når en fans navn og hilsen aldri
serveren vår. Med konto lagres de på Googles tjenere under artistens uid, som en del av
artistens egen synkroniserte historikk**, og — som de neste seksjonene forklarer — **er det nå
for det meste serveren vår som skriver dem dit.** Ingen annen konto kan lese dem, og ingenting
utledes av dem. Som driftsansvarlig har vi teknisk tilgang til databasen, og vi bruker den bare
til å drive, sikre og reparere tjenesten. Navnene og hilsenene fjernes etter **24 måneder**;
beløpene blir liggende så lenge bandet gjør det.

Logger du ut, går enheten tilbake til lokal modus. Det sletter ikke kontoens data — se *Å slette
ting*, nedenfor.

#### Stripe-nøkkelen din når du logger inn

**En nøkkel du kobler til i den nåværende appen, blir på enhetene dine.** Appen lagrer den på
enheten der du limer den inn, og bruker den bare til å snakke med Stripe. Serveren vår kan ikke
lese den eller bruke den. Nøkkelen går gjennom serveren vår bare hvis du flytter den til en
annen enhet, og da er den kryptert og vi kan ikke åpne den. Dette gjelder med konto, som gjest
og uten konto.

- **I en installert app** ligger nøkkelen i enhetens nøkkelring.
- **I en nettleser ligger nøkkelen til en innlogget artist nå også i den nettleserens egen
  lagring.** Det er svakere beskyttelse enn en nøkkelring: et skadelig skript på siden vår
  kunne lese den. Bruk nettleserversjonen bare på en enhet du stoler på, og velg heller en
  installert app der du kan.
- **En annen enhet får nøkkelen bare hvis du legger den der,** ved å lime den inn eller ved å
  flytte den, se nedenfor. En enhet uten nøkkelen kjører likevel sett og viser tipsene dine.
- **En delt enhet for spillestedet får aldri en nøkkel.**

#### Det vi har i stedet for nøkkelen

Hvis du er innlogget med Apple eller Google, setter appen opp en **webhook** i Stripe-kontoen
din, slik at korttips når alle enhetene dine. Det er en adresse på serveren vår som Stripe
rapporterer betalinger til. For hvert band oppbevarer vi:

- webhookens **signeringshemmelighet**. Den beviser at en rapport virkelig kommer fra Stripe.
  Den gir ingen tilgang til Stripe-kontoen din. Vi lagrer den kryptert (en AES-256-nøkkel per
  hemmelighet, som selv er pakket inn av Google Cloud KMS);
- **id-ene** til kontoen din, bandet, webhooken og webhooken den erstattet, og om den er i
  testmodus eller livemodus;
- id-ene til **tipslenken** din og **lenkene dine for sangønsker**, tidligere lenker inkludert,
  med sangtitlene, slik at vi kan kjenne igjen et tips;
- et tilfeldig **merke** som viser hvilke av bandene dine som deler én og samme Stripe-konto,
  slik at en kortleserbetaling telles én gang;
- **når** du koblet til, når Stripe først nådde oss, og hvor langt vi har kommet med å liste
  opp de eldre tipsene dine.

Ingen konto kan lese denne oppføringen, ikke engang din. De delene appen din trenger, står i
tabellen ovenfor. Oppføringen forsvinner når du kobler fra Stripe, fjerner bandet eller sletter
kontoen.

**En gjestekonto har ingen webhook, og når nøkkelen til en gjest først bare ligger på gjestens
enhet, har vi ingen slik oppføring for den.** Korttips kommer inn bare mens appen er åpen på
enheten som holder nøkkelen. Den enheten spør Stripe selv og lagrer tipsene i gjestens konto.
Det samme gjelder en innlogget artist med en nøkkel som ikke tillater webhooker, til artisten
lager en ny.

#### Det Stripe rapporterer til oss, også når det ikke er tips

En webhook kan ikke begrenses til tips. **Stripe rapporterer hvert fullført kjøp på
betalingssiden og hver vellykket betaling på Stripe-kontoen din til oss,** også de som ikke har
noe med live.tips å gjøre. En slik rapport kan inneholde det Stripe vet om betaleren, for
eksempel et navn, en e-postadresse, et beløp og de siste sifrene på et kort.

Serveren vår leser hver rapport for å avgjøre om det er et tips. **Et tips** er en betaling
gjennom en av live.tips-lenkene dine, eller en betaling på en kortleser. Kortleserbetalinger
har ikke noe ved seg som skiller et tips fra et salg, så **hver eneste av dem teller som
tips**, uten navn. Når appen for første gang henter inn tidligere tips, ser den høyst tilbake
til to dager før du opprettet bandet, så kortlesersalg fra før du koblet til Stripe, kan også
dukke opp som tips. Hvis du også selger ting med en kortleser, bruk en egen Stripe-konto til
det.

**Av alt annet lagrer vi ingenting:** ikke noe navn, ikke noe beløp, ingen kopi av rapporten og
ingen loggoppføring med innholdet i den.

Mens du kobler til, rapporterer Stripe også en endring av betalingslenken din. Appen gjør den
endringen for å teste tilkoblingen, og rapporten inneholder ingenting om noen som betaler.

#### Å flytte nøkkelen til en annen enhet

Du kan flytte nøkkelen mellom to enheter som er innlogget på kontoen din. Den ene viser en
kode, den andre skanner den. **Nøkkelen går gjennom serveren vår kryptert, og vi kan ikke åpne
den:** det som åpner den, finnes bare i koden på skjermen, og det når aldri oss. Så lenge
flyttingen står åpen, holder vi også på id-ene til bandet og til enheten som ba om nøkkelen.
Den krypterte nøkkelen kan hentes i fem minutter, og bare fra kontoen din. Oppføringen slettes
når den andre enheten har nøkkelen, ellers innen omtrent 15 minutter.

#### Stripe-nøkler vi fortsatt har

Tidligere versjoner av appen flyttet nøkkelen til en innlogget artist eller en gjest til
serveren vår. Hvis du koblet til Stripe på den måten, gjelder dette til du går over, og
senest til 15. januar 2027:

- **Nøkkelen ligger fortsatt på serveren vår,** kryptert på samme måte som
  signeringshemmeligheten. Ingen konto kan lese den tilbake, ikke engang din. Serveren vår kan
  dekryptere den.
- **Vi bruker den bare til å nå Stripe for deg:** til å opprette og endre tipslenkene dine og
  lenkene dine for sangønsker, til å lese tipsene dine, og til å administrere en webhook der
  nøkkelen tillater en. Appen din når Stripe gjennom serveren vår for dette.
- **Sammen med nøkkelen oppbevarer vi** id-ene til kontoen din og bandet, og tipslenken din og
  lenkene dine for sangønsker med sangtitlene. Hvis nøkkelen tillot en webhook, oppbevarer vi
  også webhookens id og signeringshemmelighet.
- **Når vi leser tipsene dine, kommer serveren vår også over de andre betalingene på
  Stripe-kontoen din.** Vi lagrer ingenting av dem.
- **Serveren vår tar ikke imot nye nøkler.** En tidligere versjon av appen kan ikke lenger koble
  til en nøkkel. Last inn siden på nytt eller oppdater appen for å koble til Stripe; den nye
  nøkkelen blir da på enheten din.

**Slik tar det slutt.** Appen kommer til å be deg om å lage en ny nøkkel i Stripe, som
deretter blir på enheten din. **Siste dag for dette er 14. januar 2027**, den samme dagen
for alle. **Så snart den nye nøkkelen din er koblet til, sletter vi vår kopi av den gamle.**
Slett den gamle nøkkelen i Stripe også; appen viser deg hvilken det er.

**Hvis du ikke går over i tide, sletter vi den lagrede nøkkelen den 15. januar 2027.** Til
den er slettet, forblir nøkkelen kryptert, og vi bruker den bare slik det er beskrevet
ovenfor. Fansen kan fortsatt betale deg, men det kan hende at korttips ikke lenger kommer
inn i appen før du kobler til en ny nøkkel. Vi beholder bandets oppføring over tipslenker,
uten nøkkelen, slik at lenkene dine fortsatt gjenkjennes når du kommer tilbake.

#### Hva innloggingen endrer

Sagt uten omskrivning: **for en innlogget konto finnes det en live.tips-server i veien mellom
Stripe og historikken din.** Vi rører fortsatt aldri pengene — et korttips opprettes mot
Stripe-kontoen din, havner i Stripe-saldoen din og utbetales etter Stripe-planen din. Det som
endres når du logger inn, er *data*veien, ikke *penge*veien. Logger du aldri inn, gjelder
ingenting av dette, og appen snakker fremdeles rett med `api.stripe.com` og med ingen andre.

#### Å legge til en enhet med QR-kode

For å legge til en enhet viser du en QR-kode fra en enhet som allerede er innlogget. Koden er
tilfeldig, **kan bare brukes én gang, og utløper etter to minutter**, og den nye enheten får
ingenting før du trykker *bekreft* på den gamle. Så lenge det håndtrykket står åpent, holder vi
på koden, navnet den nye enheten ga seg selv, og plattformen dens — og oppføringen slettes når
den utløper. En avfotografert QR-kode er verdiløs uten det bekreftende trykket ditt. Å legge
til en enhet gir den aldri Stripe-nøkkelen din.

## Sangønsker

Et band kan slå på **sangønsker**: fansen velger da en sang fra artistens liste og betaler, om de
vil, for å skyve den oppover i køen. Et ønske er bare et tips som i tillegg bærer **hvilken sang**
det ble spurt om — så det samme navnet og den samme hilsenen en fan kan legge ved et tips, gjelder
også her, og det lagres og beholdes akkurat som ethvert annet tips (nedenfor). Den offentlige køen
en fan ser, viser bare **totaler per sang** — hvor mye en sang har trukket inn og hvor den ligger
— og bærer **ingen fansnavn**. Uten konto lever hele listen over sangønsker og historikken dens
bare på enheten.

## Push-varsler

Når du er innlogget, kan appen sende deg et **push-varsel** — men bare hvis du slår det på, per
enhet, og bare etter at operativsystemet på enheten din gir tillatelse. Det finnes til én ting: et
tips eller et sangønske som lander **mens du ikke kjører et sett**, slik at du hører om tipset du
ellers ville gått glipp av. Et tips som kommer mens scenen din er live, sender ingenting — du
følger allerede med på det.

Det finnes ett unntak. Hvis serveren vår fortsatt har Stripe-nøkkelen din, sender vi deg
også **én** påminnelse, før den siste dagen for å lage en ny nøkkel som blir på enheten din.
Den går til hver enhet der du har slått på varsler. Vi noterer på kontoen din når vi sendte
den, slik at du ikke får den to ganger. Notatet slettes sammen med kontoen din.

- For å levere et push-varsel trenger Googles **Firebase Cloud Messaging (FCM)** en **push-token**
  for enheten. På Apple-enheter går meldingen også gjennom Apple. Vi lagrer tokenen, og enhetens
  grensesnittspråk, på enhetens egen oppføring under kontoen din, og den slettes i det øyeblikket du
  slår av varsler, tilbakekaller enheten eller logger ut. Døde token-er ryddes vekk automatisk.
- Selve varselet sier hva som kom inn — et beløp, og en fans navn eller en sangtittel om de la
  igjen noe. Den samme korte listen holdes i kontoens **klokkefeed**, avgrenset til de siste hundre
  oppføringene, slik at du kan bla tilbake gjennom det som kom inn mens du var borte.
- På nett krever levering av et push-varsel en liten **service worker** i nettstedsroten og
  Firebase-meldings-SDK-en, som nettleseren din henter fra Google (`gstatic.com`) første gang.
  Web-push bæres deretter av nettleserens egen push-tjeneste (for Chrome er det Googles). Ingen
  push-token lagres hos oss med mindre du slo på varsler.
- **En gjestekonto og en enhet uten konto får ingen push-varsler**, fordi et push-varsel trenger
  en konto vi kan levere til og en token du valgte å gi.

## Hvor alt dette fysisk ligger

Cloud Firestore, våre Cloud Functions og Cloud KMS-nøkkelen som beskytter hemmelighetene
ovenfor, driftes i **Den europeiske union** — databasen i Googles `eur3`-multiregion,
funksjonene og nøkkelringen i `europe-west1`.

**Firebase Authentication kjører i USA.** Logger du inn, behandles bruker-id-en din der, og, med mindre
du er gjest, e-postadressen og navnet ditt. Firebase Cloud Messaging, som formidler push-varsler, kan
behandle data overalt der Google har anlegg. Resend, som formidler e-posten vår, lagrer dataene sine i
USA. Cloudflare og GitHub arbeider gjennom tjenere over hele verden.

Disse overføringene bygger på **personvernrammeverket mellom EU og USA (EU–US Data Privacy Framework)**
der selskapet er sertifisert, og ellers på Europakommisjonens **standard personvernbestemmelser** (SCC) i
det selskapets databehandlingsvilkår. Skriv til oss hvis du vil vite hvor du kan lese dem.

Google opptrer som vår
databehandler under
[Firebases personvern- og sikkerhetsvilkår](https://firebase.google.com/support/privacy) og sin
egen [personvernerklæring](https://policies.google.com/privacy). Som enhver stor leverandør kan
Google trekke inn infrastruktur utenfor EU til støtte og sikkerhet; det styres av de vilkårene,
ikke av oss. Push-varsler reiser, når de først er overlevert til Firebase Cloud Messaging og
nettleserens eller telefonens push-tjeneste, over disse selskapenes infrastruktur for å nå enheten
din.

## Stripe

Når en fan betaler med kort, er vedkommende på **Stripes** betalingsside, ikke vår. Stripe samler
inn og behandler betalingsopplysningene som selvstendig behandlingsansvarlig under
[Stripes personvernerklæring](https://stripe.com/privacy). Vi ser aldri kortnumre.

Appen regner også kortleserbetalinger som tas imot på den samme Stripe-kontoen, som tips, så de
betalingene vises, uten navn, i artistens historikk.

Hvordan tipsene når fram til deg avhenger av modusen:

- **Uten konto** leser artistens app sine egne tips fra Stripe med artistens egen begrensede nøkkel
  — rett fra enheten til `api.stripe.com`. **Det finnes ingen live.tips-server i den veien.**
- **Når du er innlogget med Apple eller Google**, rapporterer Stripe betalinger til serveren
  vår, og vi lagrer tipsene i den artistens egen Firestore-historikk. En enhet som holder
  nøkkelen, leser også tips fra Stripe selv, under et sett og for å ta igjen tidligere tips, og
  sender dem til serveren vår, som lagrer hvert tips én gang. **I denne modusen finnes det en
  live.tips-server i veien** — for tipsdataene, aldri for pengene. Navnet og hilsenen til en
  fan, hvis de la igjen noe, reiser med tipset inn i den artistens egen historikk og stopper
  der. Sammen med hvert tips oppbevarer vi Stripes referanse for betalingen.
- **Som gjest** leser enheten tipsene rett fra Stripe og lagrer dem i gjestens egen
  Firestore-historikk.
- **Mens vi fortsatt har en tidligere nøkkel**, leser appen tips fra Stripe gjennom serveren
  vår.

## Reléet — bare hvis Revolut, MobilePay eller Monzo er slått på

Oppsett med bare Stripe og uten konto berører aldri dette.

Revolut, MobilePay og Monzo gir ingen mulighet for en app til å bekrefte at en betaling faktisk
skjedde, så de tipsene rutes gjennom et lite relé med åpen kildekode som vi driver på
**Firebase** — Cloud Functions og Firestore i `europe-west1`, med fansens tipsside servert fra
**`tip.live.tips/t/<id>`**. Det rører aldri penger. For at enheten din skal kunne administrere
siden, oppretter appen en **anonym bruker-id** i Firebase Authentication, uten navn og uten e-post. Her
er alt det håndterer.

### Hva artisten lagrer

Å opprette en tipsside lagrer artistens **visningsnavn, den offentlige hilsenen, valutaen og de
betalingsidentitetene vedkommende valgte å publisere** (Stripe-betalingslenken, Revolut-brukernavnet,
MobilePay Box ID, Monzo-brukernavnet), og, hvis sangønsker er på, **den offentlige sanglisten og
prisene per sang**. Alt sammen er informasjon artisten uansett bevisst publiserer til fansen.

- **Lagringstid: en tipsside uten konto bak seg slettes automatisk etter 90 dager uten aktivitet.**
  En tipsside som hører til en innlogget konto, lever så lenge bandet den hører til.
- Artisten kan slette den **umiddelbart** fra appen, når som helst.
- Ingen e-postadresse, intet passord, intet juridisk navn og ingen bankopplysninger samles inn her.
- Sidens hemmelighet lagres **bare som en hash**. Vi kunne ikke fortalt deg hemmeligheten om du ba
  om den; vi kan bare sjekke én.

### Hva en fan sender

Tipsskjemaet spør om et **beløp**, og valgfritt et **navn** og en **hilsen** — og, for et sangønske,
hvilken sang. Det er hele skjemaet. Ingen e-post, intet telefonnummer, ingen konto. Du kan gi tips
uten navn og uten hilsen; ingenting skjer om du utelater dem. Begge kan bli vist på en skjerm foran et
publikum, så ikke skriv noe sensitivt om deg selv eller noen andre.

Hvor den fanskrevne teksten går, og hvor lenge, avhenger av om artisten er innlogget:

- **Hvis tipssiden ikke har noen konto bak seg**, skrives tipset til en **leveringskø** — ett
  enkelt dokument som finnes for å bli overlevert til artistens skjerm. Når skjermen viser tipset,
  **sletter artistens enhet det dokumentet.** Slettingen *er* kvitteringen. Hvis artistens skjerm
  er frakoblet — telefonen låst, ingen dekning — **venter tipset i den køen i omtrent én time**,
  slik at det ikke bare går tapt, og går over i det øyeblikket skjermen kobler seg til igjen. Hvis
  ingen kobler seg til, **slettes det usett**, ryddet vekk etter en fast plan. For en artist uten
  konto er **den køen det eneste stedet fanskrevet tekst lagres på tjeneren vår, og den tømmes innen
  omtrent 70 minutter.**
  Det finnes ett unntak: Flytter artisten siden inn i en konto i løpet av den tiden, flyttes
  tipsene som venter, til historikken til den kontoen. Der fjernes navn og hilsener etter 24
  måneder.
  For å oppdage dobbelttrykk beholder vi også et enveis fingeravtrykk av et tips
  til neste tips kommer, eller til siden slettes.
- **Hvis tipssiden hører til en innlogget konto**, finnes det ingen kø. Serveren vår skriver tipset
  **rett inn i den artistens egen historikk** under uid-en deres — inn i kveldens økt hvis et sett
  kjører, eller inn i bandets eget arkiv hvis ikke. Der blir det liggende **så lenge bandet gjør
  det**, bortsett fra at **navnet og hilsenen din fjernes etter 24 måneder**. Korttips lagres i den samme
  historikken. Artistens betalingsleverandør fører sine egne registre.
- Navnet og hilsenen din legges også inn i **betalingsmeldingen** som åpnes i Revolut, MobilePay
  eller Monzo — det er slik artisten vet hvem som ga tips. Disse selskapene behandler den så
  under sine egne personvernerklæringer.
- Reléet beholder **ingen tipshovedbok på tvers av artister**. Det kan ikke vise deg, oss eller
  noen andre en liste over hvem som ga tips til hvem på tvers av artister.

### IP-adresser og misbruksvern

Et åpent skjema som hvem som helst kan sende til, trenger et visst vern mot bot-er, derfor:

- IP-adressen din sendes til **Cloudflare Turnstile** — en bot-sjekk som kjører på tipssiden — for
  å bekrefte at du ikke er en bot. Turnstile er Cloudflares produkt og brukes i stedet for en
  CAPTCHA som profilerer deg. Selve reléet kjører på Firebase. Se [Cloudflares
  personvernerklæring](https://www.cloudflare.com/privacypolicy/).
- IP-adressen din brukes også til å **frekvensbegrense** forespørsler — å sende et tips, å opprette
  en tipsside, å løse inn en kode for å legge til en enhet. Det vi lagrer for det, er en **saltet
  kryptografisk hash av IP-adressen**, aldri IP-adressen selv, i omtrent **tre timer**, og så
  slettes den. Saltet er en tjenerhemmelighet: uten det nekter koden å lagre noe som helst,
  framfor å beholde en hash som kunne vært reversert.
- **Googles driftslogger** registrerer de tekniske detaljene om forespørsler til reléet — URL,
  tidspunkt, status — i en begrenset periode. Koden vår logger ingen navn, ingen hilsener, ingen
  hemmeligheter og ingen headere; noen få oppføringer inneholder den interne id-en til en konto eller en
  enhet. Google opptrer som vår databehandler.

### Tellere

Reléet teller **hvor mange tips** en gitt tipsside har formidlet, slik at vi kan oppdage misbruk
og vite om greia i det hele tatt brukes. Det er et tall. Det inneholder ingen fansdata.

## Hvem behandler hva

| Hvem | Hva de får | Hvorfor |
| --- | --- | --- |
| **Google (Firebase)** | Kontoene, en innlogget artists synkroniserte data, den krypterte signeringshemmeligheten, en Stripe-nøkkel vi fortsatt har (kryptert), en nøkkel på vei mellom to enheter (kryptert, og vi kan ikke åpne den), rapportene Stripe sender oss, reléet, push-token-er og levering, tjenerlogger | Den valgfrie kontoen, det valgfrie reléet og push-varsler |
| **Google Cloud KMS** | Nøklene som pakker inn en signeringshemmelighet eller en Stripe-nøkkel vi fortsatt har (aldri hemmeligheten i klartekst) | Å holde dem uleselige i ro |
| **Apple** | Innloggingen din, hvis du bruker Logg inn med Apple, og push-varsler på Apple-enheter | Innlogging og push |
| **Valutakurstjenester** (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`) | IP-adressen til enheten som spør om dagens kurser | Å vise beløp i én valuta |
| **Stripe** | Fansens betalingsopplysninger, som selvstendig behandlingsansvarlig; forespørslene appen gjør med artistens nøkkel, rett fra enheten; og, mens vi fortsatt har en tidligere nøkkel, forespørslene serveren vår gjør med den | Korttips |
| **Cloudflare** | IP-adressen og user-agenten til alle som laster dette nettstedet; besøksstatistikken beskrevet ovenfor; og fansens IP-adresse, til Turnstile-sjekken på tipssiden. Og DNS-en vår. | Å levere og beskytte nettstedet, telle besøk og holde bot-er unna tipsskjemaet |
| **Resend** | E-postadressen, navnet og teksten i en melding vi sender til en innlogget bruker | Å sende e-post fra live.tips |
| **GitHub** | IP-adressen og user-agenten til alle som laster dette nettstedet | Drift av nettstedet |
| **Nettleseren din / telefonens push-tjeneste** (f.eks. Googles for Chrome) | En push-token og varselinnholdet, hvis du slo på varsler | Å levere push-varsler |
| **Revolut / MobilePay / Monzo** | Det fansen gjør i deres egen app, betalingsmeldingen inkludert | Disse betalingsmåtene |

Vi selger ingenting til noen, og det står ingen andre på den lista.

## Behandlingsgrunnlag, hvis du trenger et (GDPR)

- Å drive en konto du har bedt om, å synkronisere dine egne data til dine egne enheter, å koble
  til Stripe-kontoen din, å føre en kryptert nøkkel mellom enhetene dine, å holde på en
  tidligere Stripe-nøkkel til du går over, å drive reléet for en artist som har slått det på,
  og å sende et push-varsel du slo på: **oppfyllelse av en avtale** med artisten, artikkel 6
  nr. 1 bokstav b.
- For tipsene fra fansen, og for de andre betalingene vi ser på en artists Stripe-konto, er det
  artisten som bestemmer, og vi som handler for artisten. Behandlingsgrunnlaget er derfor
  artistens: normalt **berettiget interesse**, artikkel 6 nr. 1 bokstav f, i å se og registrere
  tipsene artisten mottar, og i å finne dem blant betalingene sine. Navn og hilsen er valgfrie,
  og du kan protestere. Av betalinger som ikke er tips, lagrer vi ingenting.
- Frekvensbegrensning, Turnstile, kvoter basert på hashet IP og tilbakekalling av enheter:
  **berettiget interesse**, artikkel 6 nr. 1 bokstav f, i å hindre at en gratis, åpen tjeneste ødelegges av bot-er og svindel,
  og i å holde artistenes kontoer sikre.
- Tjenerlogger: **berettiget interesse** i å drifte og sikre tjenesten.
- Besøksstatistikk, og sporadiske e-poster om selve tjenesten: **berettiget interesse** i å vite
  om prosjektet brukes, og i å fortelle brukerne hva som berører dem. Du kan når som helst
  protestere mot begge deler.

Du er ikke forpliktet til å gi oss noen opplysninger. Uten konto kan vi rett og slett ikke
tilby synkronisering, og uten en Stripe-nøkkel på en av enhetene dine kan appen ikke koble til
korttips. Vi tar ingen automatiserte avgjørelser om deg som har rettsvirkning eller på
tilsvarende måte påvirker deg i betydelig grad.

## Å slette ting

Dette betyr mer enn noe løfte vi kunne gitt om det, så her er nøyaktig hva som finnes i dag.

- **Stripe-nøkkelen din**: å logge ut sletter den fra den enheten. Å koble fra Stripe i appen
  sletter den fra enheten du gjør det på; de andre enhetene dine beholder kopien sin til du
  fjerner den der eller logger ut. Bare det å slette nøkkelen i Stripe gjør slutt på den
  overalt.
- **Webhooken**: når du kobler fra Stripe, fjerner et band eller sletter kontoen din på en
  enhet som holder nøkkelen, fjerner appen webhooken fra Stripe-kontoen din. Mens vi fortsatt
  har en tidligere nøkkel, gjør serveren vår dette i stedet. Uten en nøkkel kan ingen av dem
  gjøre det, og appen forteller deg hva som er igjen i Stripe som du må slette. Vi sletter vår
  side uansett, og avviser alt Stripe fortsatt sender.
- **Ingen konto**: fjern profilene dine i appen, og avinstaller den deretter. Hadde du en tipsside, slett
  den først; ellers slettes den etter 90 dager uten aktivitet.
- **Et band**: å fjerne et band i appen sletter bandets skydata — innstillingene,
  signeringshemmeligheten, en Stripe-nøkkel vi fortsatt har, øktene, tipshistorikken, tipssiden
  og oppføringene i klokkefeeden — sammen med kopien på enheten. Dette fullføres kort tid etter
  at du fjerner det.
- **En tipsside**: slett eller lag den på nytt i appen, og den viskes ut fra reléet med det samme,
  ventende tips inkludert.
- **Push-varsler**: slå dem av på en enhet, og enhetens push-token slettes. Klokkefeeden tømmes
  sammen med bandet eller kontoen.
- **En enhet**: Innstillinger → Sikkerhet lister opp enhetene dine. Du kan tilbakekalle én,
  eller logge ut alle andre steder. Å logge ut alle andre steder avslutter de andre øktene; en
  enkelt tilbakekalt enhet logges ut neste gang den er på nett, og Stripe-nøkkelen på den
  slettes da. En stjålet enhet kan fortsatt ha nøkkelen, så slett den nøkkelen i Stripe også.
- **Hele kontoen din**: appen sletter den, fra kontoens innloggingsinnstillinger, sammen med
  alle band, tipssider, historikk og enheter under den, signeringshemmelighetene og enhver
  Stripe-nøkkel vi fortsatt har. De andre enhetene dine forlater deretter kontoen av seg selv
  og sletter Stripe-nøklene dens: en enhet der appen er åpen, kort tid etter, og en enhet der
  den er lukket, eller som er uten nett, neste gang du åpner appen der med tilkobling. Kommer
  du ikke inn i appen, skriv til **[contact@live.tips](mailto:contact@live.tips)**, så gjør vi
  det for hånd.
- **Det som blir værende en stund**: tekniske opplysninger som trengs for å fullføre
  slettingen, for å hindre de andre enhetene dine i å skrive til en slettet konto og for å
  ignorere gjentatte meldinger fra Stripe, i noen få dager, og eventuelle sikkerhetskopier av
  databasen til de utløper. Produkter, priser, lenker for sangønsker og betalinger i artistens
  egen Stripe-konto tilhører artisten og blir værende der; artisten kan slå av lenkene i
  Stripe.
- **Ubrukte kontoer**: vi sletter ikke en konto automatisk fordi den ikke er i bruk. Slett den selv,
  eller be oss om å gjøre det.

## Hvis noe går galt

Hvis personopplysninger vi oppbevarer, blir eksponert på en måte som utgjør en risiko for mennesker,
melder vi det til den finske datatilsynsmyndigheten innen 72 timer etter at vi fikk kjennskap til det, og
vi varsler de berørte personene og artistene uten ugrunnet opphold.

## Rettighetene dine

Du kan be oss om å:

- gi deg **en kopi** av det vi har om deg, eller **rette** det;
- **slette** det;
- **begrense** hvordan vi bruker det mens et spørsmål avklares;
- utlevere opplysningene du ga oss, i et vanlig format, slik at du kan **flytte dem et annet sted**;
- slutte, der vi bygger på berettiget interesse: du har **rett til å protestere**.

Skriv til **[contact@live.tips](mailto:contact@live.tips)**. Det er gratis, og vi svarer **innen én
måned**. Vi kan be om noe som viser at opplysningene er dine.

Du kan også klage til datatilsynsmyndigheten der du bor. I Finland er det **Dataombudsmannens byrå**
(Office of the Data Protection Ombudsman), [tietosuoja.fi](https://tietosuoja.fi/en/),
P.O. Box 800, 00531 Helsinki, tietosuoja@om.fi.

I praksis er det meste av det allerede i dine egne hender: en artist kan slette en tipsside eller et band
fra appen når som helst, uleverte tips fra fans på en side uten konto ryddes bort innen omtrent en time,
med mindre siden først flyttes inn i en konto,
og bruker du bare Stripe og aldri logger inn, har vi aldri hatt tipsene dine i det hele tatt.

## Barn

live.tips retter seg ikke mot barn. En tipsside er åpen for alle, så hvis et barn har lagt igjen et navn
eller en hilsen, skriv til oss, så hjelper vi med å fjerne det.

## Endringer

Vi oppdaterer denne siden når programvaren endres. Hvis en endring har betydning for deg, sier appen fra
når du åpner den, og før endringen trer i kraft når vi kan. Vi sender ikke individuelle e-poster om det,
med mindre loven krever det av oss. Siden hele prosjektet er åpen kildekode,
ligger **hver eneste tidligere versjon av denne erklæringen i den offentlige git-historikken** —
du kan se nøyaktig hva som ble endret, og når.

## Språk

Denne erklæringen publiseres på alle språk nettstedet støtter, som en tjeneste. Hvis en
oversettelse og den engelske versjonen er uenige, er **den engelske versjonen originalen**, men
forskjellen brukes aldri til å innskrenke rettighetene dine.
