---
title: Brugsvilkår
description: live.tips er gratis open source-software. Vi er ikke en betalingsudbyder, vi holder aldrig dine penge, og vi lover intet om drikkepenge, vi ikke kan se. Detaljerne, i almindelige ord.
updated: 2026-12-30
updated_label: Sidst opdateret 30. december 2026
---

Disse vilkår dækker live.tips-appen, dette website, den valgfrie live.tips-**konto** og det
valgfrie relæ bag drikkepengesiderne på `tip.live.tips`. live.tips drives af **Nikita
Rabykin**, en enkelt udvikler — ikke et selskab, ikke et team — og udgives som fri og open
source-software under
[MIT-licensen](https://github.com/mekedron/live.tips/blob/main/LICENSE).

Du accepterer disse vilkår, når du opretter en konto eller en drikkepengeside, eller når du
forbinder en Stripe-nøgle til din konto, og appen ved siden af knappen siger, at du accepterer
dem ved at fortsætte. Accepterer du dem ikke, så gør ikke noget af dette. Reglerne for fans,
begrænsningerne af vores ansvar og reglerne om indhold gælder for alle, der bruger den hostede
tjeneste.

Optræder du med live.tips, skal du være **mindst 18 år** eller have samtykke fra din forælder
eller værge.

live.tips er et **uafhængigt projekt**. Det er ikke tilknyttet, godkendt af eller sponsoreret af
Stripe, Revolut, Vipps MobilePay, Monzo, Apple, Google eller Cloudflare. Deres navne og
varemærker tilhører deres ejere og bruges her kun til at identificere deres tjenester.

## Hvad live.tips er

live.tips er **software, du selv kører**. Den forvandler din egen Stripe- (eller Revolut-,
MobilePay-, Monzo-) konto til en live-drikkepengekrukke med en QR-kode og en skærm, der
fyldes op, efterhånden som fans giver drikkepenge.

## Hvad live.tips ikke er

**Vi er ikke en betalingstjeneste, en bank, en deponeringsordning eller en part i dine
transaktioner.** Vi holder, dirigerer eller rører aldrig nogens penge. Drikkepenge rejser
direkte fra fanen til kunstnerens egen betalingskonto. Der er ingen live.tips-saldo i
midten, fordi der slet ikke findes nogen live.tips-saldo.

Konkret betyder det:

- Vi tager **ingen kommission** og opkræver **intet gebyr**. Der er ikke noget at betale os.
- Vi **kan ikke refundere drikkepenge**, fordi vi aldrig har haft dem. Refusioner tilhører
  kunstneren og deres betalingsudbyder.
- Vi **kan ikke fryse, tilbageføre eller genskabe** nogen betaling. Er en kunstner logget ind,
  kan vores server læse og gemme **registreringer** af vedkommendes drikkepenge, men aldrig selve
  pengene.
- Dit forhold vedrørende selve pengene er med **Stripe, Revolut, MobilePay eller Monzo**
  under deres vilkår — ikke med os.

## Drikkepenge er betaling for en optræden

Drikkepenge, der indsamles gennem live.tips, er **frivillige betalinger til en kunstner for
deres liveoptræden**. De er **ikke velgørende donationer**, og live.tips er ikke en
indsamlingsplatform. Kunstnere skal beskrive deres virksomhed over for deres
betalingsudbyder i overensstemmelse hermed — Stripe behandler i særdeleshed optræden og
indsamling som to forskellige ting, og kun den ene af dem er dig.

## Konti

En konto er **valgfri**, og der er stadig ikke noget, du skal melde dig til. Appen virker
helt uden konto — det er standarden, alt bliver på din enhed, og ingen live.tips-server er
involveret, så længe du kun bruger Stripe.

Vil du have dine bands, indstillinger og din historik på mere end én enhed, kan du logge ind
med **Apple**, med **Google** eller som anonym **gæst**. En konto er et sted at opbevare
*dine egne* data, på **Firebase** (Google). Ingen anden bruger kan læse dem. Som operatør har vi
teknisk adgang til de systemer, der gemmer dem, og bruger den kun til at drive tjenesten. Hvad den
indeholder — og hvad det at logge ind ændrer ved dit privatliv — står i Privatlivspolitikken,
som er værd at læse, før du logger ind.

Har du en konto:

- **Den er din at passe på.** Enhver, der kan logge ind som dig, kan se alt i den. Hold din
  login-metode sikker, og brug **Indstillinger → Sikkerhed** til at gennemgå dine enheder,
  tilbagekalde en eller logge ud alle andre steder.
- **En gæstekonto kan ikke gendannes.** Den har ingen e-mail og ingen adgangskode. Mister du
  alle enheder, der er logget ind på den, er dens data væk — det er prisen for at logge ind
  uden at give os noget. Brug Apple eller Google, hvis det betyder noget for dig.
- **Du er ansvarlig for, hvad der er i den** — dine bandnavne, dine offentlige hilsner og alt
  andet, du lægger derind.
- **At tilføje en enhed kræver din bekræftelse** på en enhed, der allerede er logget ind.
  Bekræft ikke en enhed, du ikke selv har bedt om, og lad ikke nogen fotografere QR-koden for
  så alligevel at trykke bekræft.
- **Push-notifikationer er valgfrie.** En konto, man er logget ind på, kan slå
  push-notifikationer til, pr. enhed, for at høre om drikkepenge og sangønsker, der ankommer,
  mens intet sæt kører. De er slået fra, indtil du slår dem til, og kan slås fra igen når som
  helst; en gæstekonto og en enhed uden konto får ingen.
- **Vi kan suspendere eller slette en konto** — se *At sætte punktum* nedenfor.

## Hvis du er kunstner

Du er ansvarlig for:

- **Din egen betalingskonto** — at holde den i god stand, følge din udbyders regler og bruge en
  kontotype, som de regler tillader til optræden. **Private Revolut- og Monzo-konti og MobilePay
  Box er til privat brug, ikke til erhverv.** Optræder du for at tjene penge, så brug et
  erhvervsprodukt, eller tag imod betalingen gennem Stripe. Din udbyder kan begrænse en konto, der
  overtræder dens vilkår.
- **Din skat.** Drikkepenge kan være skattepligtig indkomst, og det er dit ansvar at finde ud af og
  oplyse, hvad du skylder. Vi udsteder ingen skattedokumenter og indberetter i øjeblikket ikke
  drikkepenge til skattemyndigheder. Bruger du live.tips uden konto og kun med Stripe, modtager vi
  aldrig dine drikkepengebeløb. Logger du ind, gemmer vores server din drikkepengehistorik, beløb
  inklusive. Vi videregiver kun data til en myndighed, hvor loven kræver det.
- **Dit eget regnskab.** live.tips er ikke et regnskabssystem. Det er din betalingsudbyders
  registreringer, der gælder; gem din egen kopi af alt, du har brug for.
- **Refusioner, tvister og tilbageførsler**, som du håndterer i dit eget
  betalingsdashboard.
- **Loven der, hvor du optræder** — tilladelser til gadeoptræden, spillestedets regler og
  alt andet lokalt. I nogle lande kræver det en tilladelse at samle penge ind uden at give noget
  til gengæld.
- **Det, du offentliggør.** Dit kunstnernavn og din hilsen vises på en offentlig
  drikkepengeside; hold dem lovlige og dine egne.
- **Din Stripe-nøgle.** Det er en begrænset nøgle, du selv har oprettet. **En nøgle, du
  forbinder i den nuværende app, bor kun på dine egne enheder**, med eller uden en konto. Vores
  server kan ikke læse den, heller ikke når du overfører den mellem dine enheder. Appen bruger
  den til at oprette og administrere dine drikkepengelinks og til at læse dine
  drikkepengeregistreringer. Logger du ind med Apple eller Google, bruger appen den også til at
  registrere en webhook, og du bemyndiger os til at modtage de betalingsmeldinger, Stripe så
  sender, til at opbevare webhookens signeringshemmelighed og til at gemme drikkepengene. Giv
  kun de tilladelser, appen angiver. Efter Stripes vilkår er du fortsat ansvarlig for din
  Stripe-konto: behandl en enhed, der holder nøglen, som du ville behandle kontanter, overfør
  kun nøglen til en enhed, der er din, og slet nøglen i dit Stripe-dashboard, hvis en enhed
  forsvinder. Vi har ingen kopi, som vi kan åbne, og kan ikke give dig en mistet nøgle tilbage.
- **En Stripe-nøgle fra en tidligere version af appen.** Hvis du forbandt Stripe, mens du
  var logget ind i en tidligere version af appen, opbevarer vores server den nøgle,
  krypteret, længst til den 15. januar 2027 og bruger den kun til at nå din Stripe-konto for
  dig, som du har bemyndiget os til. Det slutter tidligere, når du forbinder en ny nøgle i
  den nuværende app: så sletter vi vores kopi. Appen vil bede dig om at gøre det. **Den
  sidste dag for dette er den 14. januar 2027**, samme dag for alle, også hvis du åbner
  appen senere. **Den 15. januar 2027 sletter vi de nøgler, der er tilbage**, og
  kortdrikkepenge kommer måske ikke længere ind i appen, før du forbinder en ny nøgle. Dine
  penge berøres ikke.
- **Hvis en hemmelighed bliver eksponeret.** Får vi kendskab til, at en Stripe-nøgle eller en
  signeringshemmelighed, vi opbevarer, kan være blevet eksponeret, fortæller vi dig det uden
  unødig forsinkelse.
- **Dine bands og de fan-hilsner, du sætter på skærmen.** Et navn og en hilsen vises for et
  lokale fuldt af mennesker, og det, du viser der, er dit ansvar. live.tips tjekker det ikke, før
  det vises.
- **Dine fans' personoplysninger.** Når fans efterlader et navn eller en hilsen, bestemmer du,
  hvorfor det indsamles og vises, og vi behandler det for dig. [Databehandleraftalen](/da/dpa/) er
  en del af disse vilkår og gælder, hver gang dine fans' data passerer gennem vores server.

## Hvis du er fan

- At give drikkepenge er **frivilligt**, og når de først er sendt, er drikkepenge som
  udgangspunkt **endelige** — en live-skilling er ikke et køb med returret.
- Er noget gået galt med en betaling, så tag det op med **kunstneren** eller med den
  betalingsudbyder, der behandlede den. Vi har muligvis en registrering af drikkepengene for
  kunstneren, men vi holder aldrig pengene og har ingen magt over betalingen.
- Hold venligst det navn og den hilsen, du vedhæfter, lovlig og anstændig. De vises på en
  skærm, på en scene, foran et lokale fuldt af mennesker.
- **Et sangønske er drikkepenge, ikke en ordre.** Har kunstneren slået sangønsker til, kan
  du give drikkepenge til en sang — men pengene er frivillige drikkepenge som alle andre, og
  at betale, eller at betale mest, **garanterer ikke**, at sangen bliver spillet. Det er
  kunstnerens afgørelse.

## Uverificerede drikkepenge — læs lige den her

Revolut, MobilePay og Monzo giver en app **ingen måde at bekræfte, at en betaling rent
faktisk er sket**. Drikkepenge sendt via de metoder dukker op på kunstnerens skærm **i det
øjeblik, fanen sender formularen** — uanset om vedkommende derefter gennemfører betalingen
eller ej.

live.tips markerer disse drikkepenge som **uverificerede**, og det betyder præcis det:
*nogen sagde, at de betalte.* De er en sceneeffekt, ikke en kvittering.

**Behandl aldrig uverificerede drikkepenge som bevis for betaling.** Kunstnere skal afstemme
mod deres egen Revolut-, MobilePay- eller Monzo-app. Drikkepenge via Stripe er de eneste,
live.tips rent faktisk kan bekræfte, og det er derfor, Stripe er den anbefalede metode.

## Relæet og drikkepengesiderne

Drikkepengesider bor på `tip.live.tips` og serveres af et lille relæ, vi driver på Firebase.
Det tilbydes **gratis, som en venlig gestus, uden nogen form for garanti**. Det er
best effort: det kan blive rate-limitet, det kan være utilgængeligt, og drikkepenge kan blive
forsinket eller gå tabt. Hvor længe drikkepenge gemmes, afhænger af, om kunstneren er logget
ind: for en **drikkepengeside uden en konto bag sig** gemmer relæet med vilje intet, der ville
lade nogen genskabe drikkepenge bagefter — leverede drikkepenge slettes i det øjeblik,
kunstnerens skærm viser dem, og ikke-leverede ryddes inden for cirka 70 minutter.
Der er én undtagelse: Flytter kunstneren siden ind i en konto i det tidsrum, flytter de
ventende drikkepenge med ind i den kontos historik. Der fjernes navne og hilsner efter 24
måneder.
For en
**konto, man er logget ind på**, skrives drikkepengene ind i den kunstners egen historik og
gemmes, så længe bandet består, bortset fra at navne og hilsner fjernes efter 24 måneder.
Privatlivspolitikken redegør for begge tilfælde i sin helhed.

- En drikkepengeside **uden en konto bag sig slettes efter 90 dages inaktivitet**.
- Vi kan **rate-limite, blokere eller slette en drikkepengeside** af de grunde og på den måde, der
  er beskrevet i *Indhold, anmeldelser og begrænsninger* nedenfor.
- Vi kan **ændre relæet eller lukke det helt ned**. Skulle vi nogensinde gøre det, vil
  opsætninger med kun Stripe og uden konto blive ved med at virke, fordi de aldrig var afhængige
  af os.

Du må ikke bruge relæet, en drikkepengeside eller en konto til at udgive dig for at være en
anden, til at begå svindel, til at offentliggøre ulovligt eller krænkende indhold, til at
samle penge ind til velgørenhed, en sag eller en kampagne, til at omgå rate-limits eller
anti-bot-tjekket eller til at angribe tjenesten.

## Indhold, anmeldelser og begrænsninger

**Anmeld noget.** Hvis en drikkepengeside eller noget andet, vi hoster, ser ulovligt ud eller
overtræder disse vilkår, så brug **Report this page** (“Anmeld denne side”) på selve siden, eller
skriv til **[contact@live.tips](mailto:contact@live.tips)**. Fortæl os sidens adresse, hvad der er
galt og hvorfor, dit navn og din e-mail, og bekræft, at din anmeldelse er korrekt, så vidt du ved.
Vi bekræfter, at vi har modtaget den, og fortæller dig, hvad vi har besluttet.

**Hvad vi må gøre.** Vi må begrænse eller fjerne en side, indhold eller en konto, der er ulovlig,
overtræder disse vilkår eller bringer tjenesten eller andre mennesker i fare. Et menneske
afgør det fra sag til sag. De eneste automatiske værktøjer er tekniske: rate-limits og
anti-bot-tjekket.

**Hvad du får fra os.** Hvor vi har dine kontaktoplysninger, fortæller vi dig, hvad vi gjorde,
hvorfor, og hvordan du kan anfægte det, senest når begrænsningen begynder. Svar på den besked, eller
skriv til den samme adresse, og vi ser på beslutningen igen. Du kan altid gå til domstolene.

**Kontaktpunkt.** [contact@live.tips](mailto:contact@live.tips) er også kontaktpunktet for brugere
og for myndigheder efter EU's forordning om digitale tjenester (Digital Services Act). Du kan skrive
på engelsk eller finsk. Operatøren er Nikita Rabykin, Finland.

## At sætte punktum

- **Du** kan stoppe når som helst: log ud, fjern et band, slet en drikkepengeside, eller
  afinstaller appen. Privatlivspolitikken siger præcis, hvad hver af de handlinger
  sletter. Du kan også slette hele kontoen i appen, eller skrive til
  **[contact@live.tips](mailto:contact@live.tips)**, så gør vi det.
- **Vi** kan suspendere, tilbagekalde eller slette en konto, en drikkepengeside eller adgang
  til tjenesten, hvor den bruges til noget af det ovennævnte, eller hvor det at lade den køre
  ville udsætte tjenesten eller andre mennesker for risiko. *Indhold, anmeldelser og
  begrænsninger* beskriver hvordan.
- Bliver den hostede tjeneste nogensinde lukket ned, siger vi det på dette website. Der er
  intet af værdi låst inde i den: pengene er allerede på din egen betalingskonto, appen er
  open source, og en opsætning med kun Stripe og uden konto havde aldrig brug for os.

## Ingen garanti

live.tips leveres **“som den er”, uden nogen form for garanti**, udtrykkelig eller
underforstået, herunder enhver garanti for salgbarhed, egnethed til et bestemt formål eller
ikke-krænkelse. Det er standardpositionen i MIT, og den er ment bogstaveligt.

Vi lover ikke, at softwaren er fri for fejl, at appen viser hver eneste skilling, at din
konto synkroniserer, at relæet er tilgængeligt under dit sæt, eller at nogen
tredjepartstjeneste opfører sig ordentligt.

## Ansvar

live.tips er gratis. **I det omfang loven tillader det, er vi ikke ansvarlige** for tab eller
skade, der opstår som følge af din brug af live.tips. Det omfatter mistede,
forsinkede, duplikerede eller ikke-leverede drikkepenge; drikkepenge vist som uverificerede,
som aldrig blev betalt; data, der ikke blev synkroniseret, eller som fulgte med en konto, du
ikke kunne gendanne; tabt indtægt; en enhed, der svigtede på scenen; handlinger, nedbrud
eller beslutninger fra Stripe, Revolut, MobilePay, Monzo, Google, Apple, Cloudflare eller
GitHub; og alt, du har mistet, fordi du stolede på et tal på en skærm.

Er vi alligevel ansvarlige, er vores samlede ansvar over for dig begrænset til **100 EUR**.

Ingen af de to begrænsninger gælder for:

- **forsæt eller grov uagtsomhed** eller svig;
- **dødsfald eller personskade**;
- dine rettigheder efter **databeskyttelsesretten**;
- **ufravigeligt produktansvar** eller noget andet, der ikke lovligt kan begrænses.

Er du **forbruger**, beholder du alle **ufravigelige rettigheder, din lokale lovgivning
giver dig**. Intet heri tager dem fra dig.

## Softwaren er din

live.tips er MIT-licenseret. Du må **læse, forke, ændre, selv hoste og selv køre den** —
inklusive relæet. Kan du ikke lide, hvordan vi driver tjenesten, er det ærlige svar, som
open source giver dig: kør din egen. Kildekoden ligger på
[github.com/mekedron/live.tips](https://github.com/mekedron/live.tips).

Intet i disse vilkår begrænser de rettigheder, MIT-licensen giver dig over selve koden;
disse vilkår regulerer den **hostede tjeneste** — dette website, kontiene og det relæ, vi
driver.

## Ændringer

Vi kan ændre disse vilkår, når loven, sikkerheden eller selve tjenesten kræver det, eller for at
rette og præcisere dem. **Vi fortæller dig det i appen**: når du åbner den, står der i en meddelelse,
hvad der er ændret, og fra hvornår. Vi sender ikke individuelle e-mails om ændringer, medmindre
loven kræver en anden form for meddelelse.

En ændring gælder for dig **én måned efter, at appen første gang viser dig meddelelsen**, eller når
du accepterer ændringen, hvis det sker før. Indtil da gælder den version, du havde i forvejen. Den
kan kun gælde tidligere, hvis loven eller en akut sikkerhedsrisiko kræver det. At lukke meddelelsen
er ikke en accept. Er du ikke enig, så hold op med at bruge tjenesten og slet din konto; det er
gratis, og du kan gøre det når som helst.

To slags ændringer gælder **kun, hvis du accepterer dem**: en ændring, der er væsentligt til ugunst
for dig, og en ændring af [Databehandleraftalen](/da/dpa/), bortset fra listen over de selskaber,
vi bruger, som følger sin egen regel dér.

Denne version gælder straks for alle, der begynder at bruge tjenesten eller accepterer den. Hver
eneste tidligere version ligger i den offentlige git-historik, så du kan se præcis, hvad der ændrede
sig, og hvornår.

## Lovvalg og tvister

Finsk ret gælder for disse vilkår, og tvister afgøres ved de finske domstole. Er du
**forbruger**, beholder du den ufravigelige beskyttelse i det land, hvor du bor, og enhver ret,
du har til at anlægge eller forsvare en sag ved landets domstole.

Viser et af disse vilkår sig at være ugyldigt, forbliver resten i kraft.

## Kontakt

**[contact@live.tips](mailto:contact@live.tips)** — et rigtigt menneske læser den.

## Sprog

Disse vilkår udgives på alle de sprog, siden understøtter, som en service. Hvis en
oversættelse og den engelske version er uenige, er **den engelske version originalen**. Er du
forbruger og har støttet dig på en oversættelse, bruges forskellen ikke imod dig.
