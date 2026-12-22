---
title: Integritetspolicy
description: live.tips har inga kakor, inga annonser och ingen spårning mellan webbplatser, bara enkel besöksstatistik utan kakor, och fungerar helt utan konto. Om du väljer att logga in — här är exakt vad som lagras, var, av vem och hur länge.
updated: 2026-12-22
updated_label: Senast uppdaterad 22 december 2026
---

live.tips är en dricksburk med öppen källkod för artister. Den drivs av **Nikita Rabykin**, en
enskild utvecklare, inte ett företag. Om något nedan spelar roll för dig, skriv till
**[contact@live.tips](mailto:contact@live.tips)** — den adressen når en människa.

Den här policyn är ärlig även om de tråkiga delarna. Vi säger hellre ”vi sparar ditt
namn så länge du behåller bandet” än påstår att vi inte sparar något och har fel.

## Den korta versionen

- **Ett konto är valfritt.** Appen fungerar helt utan konto, och det är fortfarande
  standardläget. Vill du ha dina band och din historik på en andra enhet kan du logga in — och
  då lagras en del av det på en server, och mer av det än förr. Vad som är vad framgår nedan.
- **Inga kakor.** Inte en enda, någonstans.
- **Enkel besöksstatistik, och inget mer.** Vi använder Cloudflare Web Analytics för att se
  ungefär hur många som besöker webbplatsen. Det sätter inga kakor och följer dig inte till andra
  webbplatser. Det finns inga annonser.
- **Om du loggar in kan vi se din e-postadress.** Med Logga in med Apple kan du dölja den. Vi
  använder den bara för att skriva till dig om själva tjänsten, aldrig för marknadsföring.
- **Vi rör aldrig dina pengar.** Dricksen går direkt från fansen till artistens eget
  konto hos Stripe, Revolut, MobilePay eller Monzo. Vi finns inte i den vägen.
- **Utan konto pratar appen bara med Stripe** — inte med någon live.tips-server. Loggar du in
  ändras det: din Stripe-nyckel flyttas till vår server och dina dricksar går via oss, så att vi kan lägga dem på dina andra enheter. Det är den ärliga kostnaden för att logga
  in, och den redovisas i sin helhet nedan.
- **Pushnotiser är nya, valfria och bara för inloggade konton.** Ingenting pushas till en enhet
  som aldrig slagit på dem, och en enhet utan konto får aldrig någon alls.
- Servrarna vi kör ligger på Googles **Firebase**. De finns där ifall en artist slår på Revolut,
  MobilePay eller Monzo — eller loggar in.

## Den här webbplatsen

Webbplatsen är statisk och ligger hos **GitHub Pages**. Som värd tar GitHub emot
IP-adressen och webbläsarens user-agent från alla som laddar en sida — det är vanlig
webbserverloggning, det sker innan någon av våra rader kod körs, och vi kan inte stänga av det.
GitHub behandlar detta enligt sitt eget
[integritetsmeddelande](https://docs.github.com/en/site-policy/privacy-policies/github-privacy-statement).
Vi läser inte de loggarna och GitHub visar dem inte för oss.

Webbplatsen levereras genom **Cloudflare**, som därför också ser IP-adressen och webbläsarens
user-agent för varje förfrågan, och filtrerar bort skadlig trafik.

Utöver det laddar sidorna du läser **en enda sak från någon annan**: det lilla skriptet för
Cloudflare Web Analytics som beskrivs nedan. Typsnitt, ikoner och bilder levereras från live.tips
självt. Det finns ingen Google Analytics, ingen tag manager, ingen annonspixel, ingen inbäddad
widget.

### Besöksstatistik

Vi använder **Cloudflare Web Analytics** eftersom vi vill veta om någon över huvud taget använder
det här projektet. Det körs på den här webbplatsen och i **webbläsarversionen** av appen, som
levereras från samma adress. Det berättar för oss, i totalsummor: hur många besök det var, vilka
sidor som öppnades, vilken webbplats ett besök kom från, landet, typen av webbläsare, system och
enhet, och hur snabbt sidorna laddades. Drickssidorna som fansen öppnar på `tip.live.tips` har det
inte.

Det sätter inga kakor, sparar ingenting i din webbläsare och spårar dig inte över andra
webbplatser. Vi kopplar inte den här statistiken till ditt konto, och den innehåller aldrig dina
dricksar, din Stripe-nyckel eller något du skriver in. Vill du hellre inte räknas med stoppas den
av en innehållsblockerare som blockerar `cloudflareinsights.com`, och allt fortsätter att fungera.

Webbplatsen sparar **två värden i webbläsarens `localStorage`**, båda satta av dig, båda
läsbara endast av den här webbplatsen, och ingetdera skickas någonsin någonstans:

| Nyckel | Vad den kommer ihåg |
| --- | --- |
| `lt-landing-theme` | om du valde ljusa, mörka eller automatiska färger |
| `lt-langbar-dismissed` | att du stängde bannern ”finns också på ditt språk” |

Att rensa webbläsarens lagring raderar dem. De är inte kakor, de delas inte, och de
identifierar ingen.

## Appen har två lägen, och skillnaden mellan dem är hela historien

Allt nedan hänger på en enda fråga: **har du loggat in?**

### Läge ett — inget konto. Fortfarande standard, fortfarande oförändrat.

Appen körs **på artistens egen enhet**, och allt den vet finns där:

- Den **begränsade Stripe-nyckeln** sparas i enhetens nyckelring (iOS/macOS Keychain,
  Android Keystore) och skickas aldrig någon annanstans än till `api.stripe.com`.
- **Drickshistorik, sessionshistorik, målet, låtönskningslistan och appens inställningar** sparas
  i lokal lagring på enheten. Det inkluderar namnen och hälsningarna som fansen bifogar sin dricks.
- Att avinstallera appen raderar alltihop. Det finns ingen molnbackup hos oss, för
  i det här läget finns det inget moln hos oss.

**Vi tar aldrig emot något av detta.** Själva appen levereras utan analys-SDK, utan
kraschrapportering och utan annonskod — ingen alls, inte ens avstängd. Det enda tillägget finns i
**webbläsarversionen**, där sidan som laddar appen bär den besöksstatistik som beskrivs under *Den
här webbplatsen*. (Pushnotiser finns, men de är en funktion för inloggade och avstängda tills du
slår på dem — se *Läge två*. En enhet utan konto får aldrig någon.)

Två förtydliganden, så att det här förblir exakt sant:

- Appen hämtar **växelkurser** en gång om dagen från publika kurs-API:er
  (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`). Det är enkla
  förfrågningar om en offentlig lista över kurser. De bär ingen information om dig, artisten
  eller någon dricks — men, som varje webbförfrågan, avslöjar de din IP-adress för de
  tjänsterna.
- Om du använder **webbläsarversionen** av appen laddar din webbläsare ned den från vår statiska
  värd, och besöksstatistiken gäller (se *Den här webbplatsen* ovan).

### Läge två — du loggade in. Då lämnar en del data enheten, med avsikt.

Att logga in är en medveten handling. Ingenting loggar in dig åt dig, och ingenting i appen
slutar fungera om du aldrig gör det. Du loggar in för att du vill ha en andra enhet: telefonen
i fickan och plattan på scen som visar samma kväll, samma band, samma historik.

Det fungerar bara om en server håller dem. **Så det gör den, och det är den ärliga kostnaden
för den andra enheten.**

Servern är **Firebase**, alltså Google. Det finns tre sätt att ha ett konto:

- **Logga in med Apple** eller **logga in med Google** — Firebase Auth tar emot vad
  leverantören lämnar över: ett användar-id (uid) och, oftast, en e-postadress och ett namn.
  (Med Apple kan du dölja din e-post; Apple ger oss då en reläadress i stället, och lämnar över
  ditt namn bara allra första gången du loggar in.)
- **Ett gästkonto** — ett anonymt konto utan e-post och utan namn. Det synkar och det kan
  återkallas, men det finns inget att återställa det med om du tappar enheten. Det är ett uid och
  inget mer. Din Stripe-nyckel lagras på samma sätt som för vilket annat konto som helst, men ett
  gästkonto får inga pushnotiser.

**Vi kan se den e-postadressen och det namnet.** De syns i vår Firebase-konsol, i listan över
konton. Vi använder dem för att driva ditt konto och, sällan, för att skriva till dig om själva
tjänsten: ett problem som påverkar dig, en viktig förändring, eller en fråga om huruvida tjänsten
ska finnas kvar. Vi skickar ingen marknadsföring och inga nyhetsbrev, och vi lämnar inte adressen
till någon utom de företag som förmedlar meddelandet åt oss (se *Vem behandlar vad*). Vill du inte
ha sådana mejl, säg det i ett svar så slutar vi.

När du väl är inloggad får kontot sitt eget privata hörn i Googles databas **Cloud
Firestore**, på `users/<your uid>/`. Säkerhetsreglerna ger det hörnet till det uid:et **och
till ingen annan** — inget annat konto kan läsa det, inte heller genom att gissa URL:er.
Därinne:

| Vad | Varför det finns där |
| --- | --- |
| Dina **band** — namn, inställningar för dricksburk och betalsätt, affischtext, mål, och din **låtönskningslista** | så att ett band finns på varje enhet du loggar in på |
| **Appinställningar**, inklusive dina notisinställningar | så att en enhet du lägger till redan är konfigurerad |
| **Sessionsposter och drickshistorik** — inklusive **namnen och hälsningarna som fansen bifogar sin dricks**, och varje **låt ett fan önskat** | eftersom den historiken är precis vad du bad om att få se på den andra enheten |
| Den **livesession** som pågår just nu | så att en andra skärm kan haka på kvällens set |
| Dina **enheter** — namnet var och en ger sig själv (”Nikitas iPhone”), dess plattform och modell, dess gränssnittsspråk, när den sågs första och senaste gången, och (om du slog på notiser) en **push-token** | så att Inställningar → Säkerhet kan lista dem, så att en notis når rätt enhet på rätt språk, och du kan återkalla en |
| Ett litet **profildokument** — kontonamnet du valde, och vilken leverantör du använde | så att kontoväxlaren kan sätta en etikett på det |
| Ett **klockflöde** — en begränsad lista över nyliga dricksar och låtönskningar som kom in medan inget set pågick | så att du kan ta igen det du missade |

Och nu det viktiga, rakt ut: **utan konto lämnar ett fans namn och hälsning aldrig artistens
enhet. Med konto lagras de på Googles servrar under artistens uid, som en del av den artistens
egen synkade historik**, och — som de två nästa avsnitten förklarar — **är det nu vår server som
skriver dit dem.** Inget annat konto kan läsa dem, vi tittar inte på dem, och ingenting härleds
ur dem — men de finns där, och de stannar där så länge bandet gör det, och det bör du veta innan
du loggar in.

Att logga ut sätter tillbaka enheten i det lokala läget. Det raderar inte kontots data — se
*Att radera saker* nedan.

#### Din Stripe-nyckel flyttas till vår server när du loggar in

Detta är den största förändringen, och den mest värd att läsa.

**Utan konto lämnar din begränsade Stripe-nyckel aldrig din enhet.** Det är Läge ett, och det är
oförändrat.

**Loggar du in lämnar den — till oss.** Nyckeln krypteras (en AES-256-nyckel per hemlighet, som i
sin tur omsluts av Google Cloud KMS) och lagras på vår server, där **inget konto kan läsa tillbaka
den, inte ens ditt**. Våra Cloud Functions kan dekryptera den: det är så de pratar med Stripe å
dina vägnar, och det enda de använder den till. Den lämnas aldrig till en enhet igen.

Eftersom nyckeln nu bor hos oss **når din app Stripe genom vår server**, med en smal, fast lista
av operationer: att skapa din drickslänk, att skapa en länk för låtönskning, och att läsa dina
egna dricksar. Under ett set passerar dricksarna vår server på väg till din skärm och sparas i
ditt kontos historik (se nedan). Om din nyckel också har Stripes webhook-behörighet, som vi inte
ber om, registrerar vi en webhook på ditt Stripe-konto, och då berättar Stripe för oss om varje
dricks direkt, även mellan set.

Så, sagt utan omskrivning: **för ett inloggat konto finns det nu en live.tips-server i vägen
mellan Stripe och din historik.** Vi rör fortfarande aldrig pengarna — en kortdricks skapas mot
ditt Stripe-konto, hamnar i ditt Stripe-saldo och betalas ut enligt ditt Stripe-schema, precis
som förr. Det som ändrades är *data*vägen, inte *penga*vägen. Loggar du aldrig in gäller inget av
detta, och appen pratar fortfarande direkt med `api.stripe.com` och med ingen annan.

#### Att lägga till en enhet med QR-kod

För att lägga till en enhet visar du en QR-kod från en enhet som redan är inloggad. Koden är
slumpmässig, **kan bara användas en gång, och går ut efter två minuter**, och den nya enheten
får ingenting förrän du trycker *bekräfta* på den gamla. Medan den handskakningen är öppen
håller vi koden, namnet den nya enheten gav sig själv, och dess plattform — och posten raderas
när koden går ut. En fotograferad QR-kod är värdelös utan din bekräftande tryckning.

## Låtönskningar

Ett band kan slå på **låtönskningar**: fansen väljer då en låt från artistens lista och, valfritt,
betalar för att putta upp den i kön. En önskning är bara en dricks som också bär med sig **vilken
låt** som efterfrågades — så samma namn och hälsning ett fan kan bifoga en dricks gäller även här,
och den lagras och behålls precis som vilken annan dricks som helst (nedan). Den publika kön ett
fan ser visar bara **summor per låt** — hur mycket en låt dragit in och var den ligger — och bär
**inga fannamn**. Utan konto finns hela låtönskningslistan och dess historik bara på enheten.

## Pushnotiser

När du är inloggad kan appen skicka dig en **pushnotis** — men bara om du slår på det, per enhet,
och bara efter att din enhets operativsystem gett tillstånd. Den finns för en enda sak: en dricks
eller en låtönskning som landar **medan du inte kör ett set**, så att du hör om dricksen du annars
hade missat. En dricks som kommer in medan din scen är live skickar ingenting — du tittar redan
på den.

- För att leverera en push behöver Googles **Firebase Cloud Messaging (FCM)** en **push-token**
  för enheten. Vi lagrar den token, och enhetens gränssnittsspråk, på enhetens egen post under
  ditt konto, och den raderas i samma ögonblick som du stänger av notiser, återkallar enheten
  eller loggar ut. Döda tokens rensas automatiskt.
- Notisen själv säger vad som kom in — ett belopp, och ett fans namn eller en låttitel om de
  lämnade något. Samma korta lista behålls i ditt kontos **klockflöde**, begränsat till de hundra
  senaste posterna, så att du kan bläddra tillbaka genom det som kom in medan du var borta.
- På webben kräver leverans av en push en liten **service worker** vid webbplatsens rot och
  Firebases meddelande-SDK, som din webbläsare hämtar från Google (`gstatic.com`) första gången.
  Webbpush bärs sedan av din webbläsares egen push-tjänst (för Chrome är det Googles). Inget av
  detta laddas om du inte slog på notiser.
- **Ett gästkonto och en enhet utan konto får inga pushar**, eftersom en push kräver ett konto vi
  kan leverera till och en token du valt att ge.

## Var allt detta fysiskt finns

Firebase Auth, Cloud Firestore, våra Cloud Functions och Cloud KMS-nyckeln som omsluter din
Stripe-hemlighet körs alla i **Europeiska unionen** — databasen i Googles multiregion `eur3`,
funktionerna och nyckelringen i `europe-west1`. Google agerar som vårt personuppgiftsbiträde enligt
[Firebases integritets- och säkerhetsvillkor](https://firebase.google.com/support/privacy) och
sin egen [integritetspolicy](https://policies.google.com/privacy). Som varje stor leverantör
kan Google involvera infrastruktur utanför EU för support och säkerhet; det styrs av de
villkoren, inte av oss. Pushnotiser, när de väl lämnats över till Firebase Cloud Messaging och din
webbläsares eller telefons push-tjänst, färdas över de företagens infrastruktur för att nå din
enhet.

## Stripe

När ett fan betalar med kort befinner de sig på **Stripes** kassasida, inte vår. Stripe
samlar in och behandlar deras betalningsuppgifter som självständig personuppgiftsansvarig enligt
[Stripes integritetspolicy](https://stripe.com/privacy). Vi ser aldrig kortnummer.

Hur dina dricksar når dig beror på läget:

- **Utan konto** läser artistens app sin egen dricks från Stripe med artistens egen begränsade
  nyckel — rakt från enheten till `api.stripe.com`. **Det finns ingen live.tips-server i den
  vägen.**
- **När du är inloggad** bor nyckeln på vår server (krypterad, enligt ovan), och appen läser
  dricksarna genom den servern. Om nyckeln tillåter webhooks rapporterar Stripe också varje dricks
  direkt till oss. Dricksarna sparas i den artistens egen Firestore-historik. **I det här läget
  finns det en live.tips-server i vägen** — för dricksdatan, aldrig för pengarna. Ett fans namn
  och hälsning, om de lämnade någon, färdas med dricksen in i den artistens egen historik och
  stannar där.

## Reläet — bara om Revolut, MobilePay eller Monzo är påslagna

Uppsättningar med enbart Stripe rör aldrig detta.

Revolut, MobilePay och Monzo erbjuder inget sätt för en app att bekräfta att en betalning skett,
så den dricksen dirigeras genom ett litet relä med öppen källkod som vi kör på **Firebase** —
Cloud Functions och Firestore i `europe-west1`, med fansens drickssida serverad från
**`tip.live.tips/t/<id>`**. Det rör aldrig pengar. Här är allt det hanterar.

### Vad artisten lagrar

Att skapa en drickssida lagrar artistens **visningsnamn, deras publika hälsning, deras
valuta och de betalningsidentifierare de valt att publicera** (deras Stripe-betallänk,
Revolut-användarnamn, MobilePay Box-ID, Monzo-användarnamn), och, om låtönskningar är påslagna,
**deras publika låtlista och dess pris per låt**. Allt det är information som artisten
ändå medvetet publicerar för sina fans.

- **Lagringstid: en drickssida utan konto bakom sig raderas automatiskt efter 90 dagars
  inaktivitet.** En drickssida som tillhör ett inloggat konto lever så länge som det band den
  hör till.
- Artisten kan radera den **omedelbart** från appen, när som helst.
- Ingen e-postadress, inget lösenord, inget juridiskt namn, inga bankuppgifter samlas in här.
- Sidans hemlighet lagras **bara som en hash**. Vi skulle inte kunna berätta hemligheten för dig
  om du bad om den; vi kan bara kontrollera en.

### Vad ett fan skickar

Dricksformuläret frågar efter ett **belopp**, och valfritt ett **namn** och en **hälsning** — och,
för en låtönskning, vilken låt. Det är hela formuläret. Ingen e-post, inget telefonnummer, inget
konto.

Vart den fanskrivna texten tar vägen, och hur länge, beror på om artisten är inloggad:

- **Om drickssidan inte har något konto bakom sig** skrivs dricksen till en **leveranskö** — ett
  enda dokument som finns till för att lämnas över till artistens skärm. När skärmen visar dricksen
  **raderar artistens enhet det dokumentet.** Raderingen *är* kvittensen. Om artistens skärm är
  offline — låst telefon, ingen täckning — **väntar dricksen i den kön i upp till en timme**, så att
  den inte helt enkelt går förlorad, och lämnas över i samma ögonblick som skärmen återansluter. Om
  ingen återansluter **raderas den osedd**, sopad bort på schema. För en artist utan konto **är den
  kön det enda ställe där fanskriven text någonsin lagras på vår server, och en timme är dess
  absoluta gräns.**
- **Om drickssidan tillhör ett inloggat konto** finns ingen kö. Vår server skriver dricksen **rakt
  in i den artistens egen historik** under deras uid — in i kvällens session om ett set pågår, eller
  in i bandets eget arkiv om inte. Där stannar den **så länge som bandet gör det**; det är artistens
  egen historik, och det är den de loggade in för. Kortdricks sparas i samma historik.
- Ditt namn och din hälsning placeras också i den **betalningsnot** som öppnas i Revolut,
  MobilePay eller Monzo — det är så artisten vet vem som gav dricks. Dessa företag
  behandlar den sedan enligt sina egna integritetspolicyer.
- Reläet håller **ingen dricksliggare över artister**. Det kan inte visa dig, oss eller någon annan
  en lista över vem som gav dricks till vem, över olika artister.

### IP-adresser och missbruksskydd

Ett öppet formulär som vem som helst kan skicka till behöver visst skydd mot bottar, så:

- Din IP-adress skickas till **Cloudflare Turnstile** — en bottkontroll som körs på drickssidan —
  för att verifiera att du inte är en bott. Turnstile är Cloudflares produkt och används i stället
  för en CAPTCHA som profilerar dig. Själva reläet körs på Firebase. Se [Cloudflares
  integritetspolicy](https://www.cloudflare.com/privacypolicy/).
- Din IP används också för att **begränsa antalet förfrågningar** (rate limiting) — att skicka en
  dricks, att skapa en drickssida, att lösa in en kod för att lägga till en enhet. Det vi sparar
  för det är en **saltad kryptografisk hash av IP-adressen**, aldrig IP-adressen själv, i ungefär
  **två timmar**, och sedan raderas den. Saltet är en serverhemlighet: utan det vägrar koden att
  lagra något alls, snarare än att behålla en hash som skulle kunna vändas tillbaka.
- **Googles driftloggar** registrerar de tekniska detaljerna kring förfrågningar till reläet
  — URL, tidpunkt, status — i några dagar. Vår kod loggar med avsikt inga namn, inga hälsningar,
  inga hemligheter och inga headers. Google agerar som vårt personuppgiftsbiträde.

### Räknare

Reläet räknar **hur många dricksar** en viss drickssida har vidarebefordrat, så att vi kan upptäcka missbruk och
veta om saken används över huvud taget. Det är en siffra. Den innehåller inga fandata.

## Vem behandlar vad

| Vem | Vad de får | Varför |
| --- | --- | --- |
| **Google (Firebase)** | Konton, en inloggad artists synkade data, den krypterade Stripe-nyckeln, reläet, push-tokens och leverans, serverloggar | Det valfria kontot, det valfria reläet och pushnotiser |
| **Google Cloud KMS** | Nyckeln som omsluter en inloggad artists Stripe-hemlighet (aldrig hemligheten i klartext) | Att hålla den lagrade Stripe-nyckeln oläsbar i vila |
| **Stripe** | Fansens betalningsuppgifter, som självständig personuppgiftsansvarig; och, för en inloggad artist, förfrågningarna vår server gör med artistens nyckel och eventuella drickshändelser skickade till vår webhook | Kortdricks |
| **Cloudflare** | IP-adress och user-agent för alla som laddar den här webbplatsen; besöksstatistiken som beskrivs ovan; och fansens IP, för Turnstile-kontrollen på drickssidan. Och vår DNS. | Att leverera och skydda webbplatsen, räkna besök och hålla bottar borta från dricksformuläret |
| **Resend** | E-postadressen, namnet och texten i ett meddelande vi skickar till en inloggad användare | Att skicka e-post från live.tips |
| **GitHub** | IP-adress och user-agent för alla som laddar den här webbplatsen | Att hosta webbplatsen |
| **Din webbläsares / telefons push-tjänst** (t.ex. Googles för Chrome) | En push-token och notisinnehållet, om du slog på notiser | Att leverera pushnotiser |
| **Revolut / MobilePay / Monzo** | Vad fanset än gör i deras egen app, betalningsnoten inkluderad | De betalsätten |

Vi säljer ingenting till någon, och det finns ingen annan på den listan.

## Rättslig grund, om du behöver en (GDPR)

- Att köra ett konto du bett om, att synka dina egna data till dina egna enheter, att hålla din
  Stripe-nyckel så att dina dricksar når din historik, att köra reläet för en artist som slagit på
  det, att leverera ett fans dricks till den skärm den var riktad mot, och att skicka en push du
  slagit på: **utförande av en tjänst du bett om**.
- Rate limiting, Turnstile, kvoter baserade på hashade IP-adresser och återkallande av enheter:
  **berättigat intresse** av att hålla en gratis, öppen tjänst från att förstöras av bottar och
  bedrägeri, och av att hålla artisters konton säkra.
- Serverloggar: **berättigat intresse** av att driva och säkra tjänsten.
- Besöksstatistik, och enstaka mejl om själva tjänsten: **berättigat intresse** av att veta om
  projektet används och av att berätta för dess användare vad som påverkar dem. Du kan när som
  helst invända mot båda.

## Att radera saker

Det här spelar större roll än något löfte vi skulle kunna ge om det, så här är exakt vad som finns
i dag.

- **Inget konto**: avinstallera appen. Det var alltihop, borta.
- **Ett band**: att ta bort ett band i appen raderar det bandets molndata — dess inställningar,
  dess nycklar, dess sessioner, dess drickshistorik — tillsammans med kopian på enheten.
- **En drickssida**: radera eller återskapa den i appen så torkas den bort från reläet på en gång,
  inklusive eventuell väntande dricks.
- **Pushnotiser**: stäng av dem på en enhet så raderas dess push-token. Klockflödet töms med bandet
  eller kontot.
- **En enhet**: Inställningar → Säkerhet listar dina enheter. Du kan återkalla en, eller logga ut
  överallt annars — vilket avslutar varje annan enhets session omedelbart, inte så småningom.
- **Hela ditt konto**: appen raderar det, från ditt kontos inloggningsinställningar, tillsammans
  med varje band, drickssida, historik och enhet under det, Stripe-nyckeln vi förvarar och
  eventuell webhook vi lagt till. Om du inte kommer in i appen, skriv till
  **[contact@live.tips](mailto:contact@live.tips)** så gör vi det för hand.

## Dina rättigheter

Du kan be oss ge dig en kopia av, rätta eller radera allt vi har om dig, och
du kan klaga hos din nationella dataskyddsmyndighet. Skriv till
**[contact@live.tips](mailto:contact@live.tips)**.

I praktiken ligger det mesta redan i dina händer: en artist kan radera en drickssida eller ett
band från appen direkt, ej levererad fandricks på en sida utan konto dunstar bort inom en timme,
och om du aldrig loggar in har inget av det någonsin funnits någon annanstans än på din egen enhet.

## Barn

live.tips riktar sig inte till barn och vi behandlar inte medvetet deras uppgifter.

## Ändringar

Vi uppdaterar den här sidan när programvaran ändras. Eftersom hela projektet är öppen
källkod finns **varje tidigare version av den här policyn i den publika git-historiken** — du kan
se exakt vad som ändrades och när.

## Språk

Den här policyn publiceras på alla språk webbplatsen stöder, som en service. Om en
översättning och den engelska versionen inte stämmer överens är **den engelska versionen den som
gäller**.
