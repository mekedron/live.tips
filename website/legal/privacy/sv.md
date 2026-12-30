---
title: Integritetspolicy
description: live.tips sätter inga egna kakor, har inga annonser och ingen spårning mellan webbplatser, bara enkel besöksstatistik utan kakor, och fungerar helt utan konto. Om du väljer att logga in — här är exakt vad som lagras, var, av vem och hur länge.
updated: 2026-12-30
updated_label: Senast uppdaterad 30 december 2026
---

live.tips är en dricksburk med öppen källkod för artister. Den drivs av **Nikita Rabykin**, en
enskild utvecklare i Finland, inte ett företag. Om något nedan spelar roll för dig, skriv till
**[contact@live.tips](mailto:contact@live.tips)** — den adressen når en människa.

Den här policyn är ärlig även om de tråkiga delarna. Vi säger hellre ”vi sparar ditt
namn så länge du behåller bandet” än påstår att vi inte sparar något och har fel.

## Den korta versionen

- **Ett konto är valfritt.** Appen fungerar helt utan konto, och det är fortfarande
  standardläget. Vill du ha dina band och din historik på en andra enhet kan du logga in — och
  då lagras en del av det på en server, och mer av det än förr. Vad som är vad framgår nedan.
- **Vi sätter inga kakor.** Cloudflare, som skyddar webbplatsen, kan sätta en strikt nödvändig
  säkerhetskaka. Stripes egna betalsidor använder Stripes kakor.
- **Enkel besöksstatistik, och inget mer.** Vi använder Cloudflare Web Analytics för att se
  ungefär hur många som besöker webbplatsen. Det sätter inga kakor och följer dig inte till andra
  webbplatser. Det finns inga annonser.
- **Om du loggar in kan vi se din e-postadress.** Med Logga in med Apple kan du dölja den. Vi
  använder den bara för att skriva till dig om själva tjänsten, aldrig för marknadsföring.
- **Vi rör aldrig dina pengar.** Dricksen går direkt från fansen till artistens eget
  konto hos Stripe, Revolut, MobilePay eller Monzo. Vi finns inte i den vägen.
- **Utan konto och med enbart Stripe når din nyckel och dina dricksar aldrig någon
  live.tips-server.** Loggar du in går dina dricksar via oss, så att vi kan lägga dem på dina
  andra enheter. Det är den ärliga kostnaden för att logga in, och den redovisas i sin helhet
  nedan.
- **En Stripe-nyckel som du kopplar i den nuvarande appen stannar på dina enheter,** vare sig
  du är inloggad eller inte. Vår server kan inte läsa den. Nycklar som inloggade artister
  kopplade i en tidigare version finns fortfarande på vår server, krypterade, tills artisten
  går över eller vi raderar dem. Se *Stripe-nycklar vi fortfarande har*.
- **Pushnotiser är nya, valfria och bara för inloggade konton.** Ingenting pushas till en enhet
  som aldrig slagit på dem, och en enhet utan konto får aldrig någon alls.
- Servrarna vi kör ligger på Googles **Firebase**. De finns där ifall en artist slår på Revolut,
  MobilePay eller Monzo — eller loggar in. Själva inloggningen (Firebase Authentication) behandlas
  i **USA**.

## Vem som ansvarar för vad

- **Vi är personuppgiftsansvariga** (den som bestämmer varför och hur uppgifter används) för konton
  och enheter, för säkerhet och missbruksskydd, för besöksstatistik och för mejl om tjänsten.
- **Artisten är personuppgiftsansvarig för sina fans dricksar**: namnen, hälsningarna, beloppen
  och låtönskningarna. Detsamma gäller de andra betalningar som Stripe rapporterar till oss
  från artistens konto. Båda delarna hanterar vi åt artisten, som artistens
  personuppgiftsbiträde, enligt vårt [Personuppgiftsbiträdesavtal](/sv/dpa/). Är du ett fan,
  eller har du betalat artisten för något annat, är det artisten som svarar för dina uppgifter.
  Du kan kontakta artisten eller oss; vi för vidare det som gäller artisten och hjälper
  artisten att svara.

## Den här webbplatsen

Webbplatsen är statisk och ligger hos **GitHub Pages**. Som värd tar GitHub emot
IP-adressen och webbläsarens user-agent från alla som laddar en sida — det är vanlig
webbserverloggning, det sker innan någon av våra rader kod körs, och vi kan inte stänga av det.
GitHub behandlar detta enligt sitt eget
[integritetsmeddelande](https://docs.github.com/en/site-policy/privacy-policies/github-privacy-statement).
Vi läser inte de loggarna och GitHub visar dem inte för oss.

Webbplatsen levereras genom **Cloudflare**, som därför också ser IP-adressen och webbläsarens
user-agent för varje förfrågan, och filtrerar bort skadlig trafik. För att skilja människor från
bottar kan Cloudflare köra en liten kontroll i din webbläsare och sätta en **strikt nödvändig
säkerhetskaka** (till exempel `cf_clearance` eller `__cf_bm`). Vi kan inte läsa ut något om dig ur den.

Utöver Cloudflares egna skript för säkerhet och hastighet laddar de här sidorna **en enda sak från
någon annan**: det lilla skriptet för Cloudflare Web Analytics som beskrivs nedan. Typsnitt, ikoner och bilder levereras från live.tips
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

De här webbsidorna sparar **två värden i webbläsarens `localStorage`**, båda satta av dig, båda
läsbara endast från den här adressen, och ingetdera skickas någonsin någonstans (webbläsarversionen
av appen sparar mer; se *Läge ett*):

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
  Android Keystore) och skickas aldrig någon annanstans än till `api.stripe.com`. **I
  webbläsarversionen finns ingen nyckelring:** nyckeln sparas i den webbläsarens egen lagring, vilket
  är ett svagare skydd. Använd webbläsarversionen bara på en enhet du litar på, och välj hellre en
  installerad app där du kan.
- **Drickshistorik, sessionshistorik, målet, låtönskningslistan och appens inställningar** sparas
  i lokal lagring på enheten. Det inkluderar namnen och hälsningarna som fansen bifogar sin dricks.
- **Ta bort dina profiler i appen innan du avinstallerar den.** På Apple-enheter kan nyckeln ligga
  kvar i nyckelringen efter en avinstallation, och på Android kan din egen Google-säkerhetskopia
  innehålla appens data. Du kan också återkalla nyckeln i Stripe när som helst. Det finns ingen
  molnbackup hos oss.

**Med enbart Stripe tar vi aldrig emot något av detta.** Slår du på Revolut, MobilePay eller Monzo
skapas en drickssida på vår server, se *Reläet*. Själva appen levereras utan analys-SDK, utan
kraschrapportering och utan annonskod — ingen alls, inte ens avstängd. Det enda tillägget finns i
**webbläsarversionen**, där sidan som laddar appen bär den besöksstatistik som beskrivs under *Den
här webbplatsen*. (Pushnotiser finns, men de är en funktion för inloggade och avstängda tills du
slår på dem — se *Läge två*. En enhet utan konto får aldrig någon.)

Tre förtydliganden, så att det här förblir exakt sant:

- Appen hämtar **växelkurser** en gång om dagen från publika kurs-API:er
  (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`). Det är enkla
  förfrågningar om en offentlig lista över kurser. De bär ingen information om dig, artisten
  eller någon dricks — men, som varje webbförfrågan, avslöjar de din IP-adress för de
  tjänsterna.
- Om du använder **webbläsarversionen** av appen laddar din webbläsare ned den från vår statiska
  värd, och besöksstatistiken gäller (se *Den här webbplatsen* ovan).
- Appen innehåller Googles programvara **Firebase**, som startar med appen även om du aldrig loggar
  in. Webbläsarversionen laddar den programvaran, och motorn som ritar upp appen, från Googles servrar
  (`gstatic.com`), så Google ser din IP-adress. Google får inga dricksar och ingen Stripe-nyckel.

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
  återkallas, men det finns inget att återställa det med om du tappar enheten. Det är ett uid
  och inget mer. Kortdricks fungerar annorlunda för en gäst, se *Din Stripe-nyckel när du
  loggar in*, och ett gästkonto får inga pushnotiser.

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
| Dina **band** — namn, landet där du får betalt, inställningar för dricksburk och betalsätt, affischtext, mål, och din **låtönskningslista** | så att ett band finns på varje enhet du loggar in på |
| **Läget för varje bands Stripe-koppling** — test eller live, nyckelns typ och dess fyra sista tecken (`rk_live_…wxyz`), när du kopplade, vårt id för kopplingen, Stripes id för webhooken, och när Stripe först nådde oss | så att varje enhet kan visa om kortdricks är kopplat |
| En **lista över lagrade kortdricksar** — Stripes id för varje dricks, var i din historik den finns och när vi lagrade den, utan namn och utan hälsningar | så att en dricks som rapporteras två gånger lagras en gång |
| **Appinställningar**, inklusive dina notisinställningar | så att en enhet du lägger till redan är konfigurerad |
| **Sessionsposter och drickshistorik** — inklusive **namnen och hälsningarna som fansen bifogar sin dricks**, och varje **låt ett fan önskat** | eftersom den historiken är precis vad du bad om att få se på den andra enheten |
| Den **livesession** som pågår just nu | så att en andra skärm kan haka på kvällens set |
| Dina **enheter** — namnet var och en ger sig själv (”Nikitas iPhone”), dess plattform och modell, dess gränssnittsspråk, om den är en delad enhet för spelstället, för vilka band den håller en Stripe-nyckel och den nyckelns fyra sista tecken, om den kan skanna en kod, id:t för den senaste flytten av en nyckel till den, när den sågs första och senaste gången, och (om du slog på notiser) en **push-token** | så att Inställningar → Säkerhet kan lista dem, så att appen kan tala om för dig var din nyckel finns, så att den kan flytta nyckeln till en annan enhet, så att en notis når rätt enhet på rätt språk, och så att du kan återkalla en |
| Ett litet **profildokument** — kontonamnet du valde, vilken leverantör du använde, vilken version av villkoren du accepterade, på vilket språk och när, och när appen första gången visade dig en ändring av dem | så att kontoväxlaren kan sätta en etikett på det, och så att vi vet vilka villkor som gäller för dig |
| De **inloggningssätt du behöll** senast du valde dem i ”Sign out everywhere else” — det id som Google eller Apple gav ditt konto, och sedan när det gäller | så att bara de kan öppna ditt konto |
| Ett **klockflöde** — en begränsad lista över nyliga dricksar och låtönskningar som kom in medan inget set pågick | så att du kan ta igen det du missade |

Och nu det viktiga, rakt ut: **utan konto och med bara Stripe når ett fans namn och hälsning
aldrig vår server. Med konto lagras de på Googles servrar under artistens uid, som en del av
den artistens egen synkade historik**, och — som de följande avsnitten förklarar — **är det nu
för det mesta vår server som skriver dit dem.** Inget annat konto kan läsa dem, och ingenting
härleds ur dem. Som driftansvariga har vi teknisk åtkomst till databasen, och vi använder den
bara för att driva, säkra och reparera tjänsten. Namnen och hälsningarna tas bort efter **24
månader**; beloppen finns kvar så länge bandet gör det.

Att logga ut sätter tillbaka enheten i det lokala läget. Det raderar inte kontots data — se
*Att radera saker* nedan.

#### Din Stripe-nyckel när du loggar in

**En nyckel som du kopplar i den nuvarande appen stannar på dina enheter.** Appen sparar den på
enheten där du klistrar in den och använder den bara för att prata med Stripe. Vår server kan
inte läsa den eller använda den. Nyckeln passerar genom vår server bara om du flyttar den till
en annan enhet, och då är den krypterad och vi kan inte öppna den. Detta gäller med konto, som
gäst och utan konto.

- **I en installerad app** ligger nyckeln i enhetens nyckelring.
- **I en webbläsare ligger en inloggad artists nyckel nu också i den webbläsarens egen
  lagring.** Det är ett svagare skydd än en nyckelring: ett skadligt skript på vår sida skulle
  kunna läsa den. Använd webbläsarversionen bara på en enhet du litar på, och välj hellre en
  installerad app där du kan.
- **En annan enhet får nyckeln bara om du lägger den där,** genom att klistra in den eller
  genom att flytta den, se nedan. En enhet utan nyckeln kör ändå set och visar dina dricksar.
- **En delad enhet för spelstället får aldrig någon nyckel.**

#### Vad vi har i stället för nyckeln

Om du är inloggad med Apple eller Google sätter appen upp en **webhook** i ditt Stripe-konto,
så att kortdricks når alla dina enheter. Det är en adress på vår server dit Stripe rapporterar
betalningar. För varje band sparar vi:

- webhookens **signeringshemlighet**. Den bevisar att en rapport verkligen kommer från Stripe.
  Den ger ingen åtkomst till ditt Stripe-konto. Vi lagrar den krypterad (en AES-256-nyckel per
  hemlighet, som i sin tur omsluts av Google Cloud KMS);
- **id:n** för ditt konto, bandet, webhooken och den webhook som den ersatte, och om den är i
  testläge eller liveläge;
- id:n för din **drickslänk** och dina **länkar för låtönskningar**, tidigare länkar inräknade,
  med låttitlarna, så att vi kan känna igen en dricks;
- ett slumpmässigt **märke** som visar vilka av dina band som delar ett och samma Stripe-konto,
  så att en kortläsarbetalning räknas en gång;
- **när** du kopplade, när Stripe först nådde oss, och hur långt vi har kommit med att lista
  dina äldre dricksar.

Inget konto kan läsa den här posten, inte ens ditt. De delar som din app behöver finns i
tabellen ovan. Posten försvinner när du kopplar från Stripe, tar bort bandet eller raderar
kontot.

**Ett gästkonto har ingen webhook, och när en gästs nyckel väl bara finns på gästens enhet har
vi ingen sådan post för den.** Kortdricks kommer in bara medan appen är öppen på enheten som
håller nyckeln. Den enheten frågar Stripe själv och sparar dricksarna i gästens konto. Detsamma
gäller en inloggad artist vars nyckel inte tillåter webhooks, tills artisten skapar en ny.

#### Vad Stripe rapporterar till oss, även när det inte är dricks

En webhook kan inte begränsas till dricks. **Stripe rapporterar varje slutfört köp i kassan och
varje lyckad betalning på ditt Stripe-konto till oss,** även sådana som inte har något med
live.tips att göra. En sådan rapport kan innehålla det Stripe vet om betalaren, till exempel
ett namn, en e-postadress, ett belopp och de sista siffrorna på ett kort.

Vår server läser varje rapport för att avgöra om det är en dricks. **En dricks** är en
betalning genom någon av dina live.tips-länkar, eller en betalning på en kortläsare.
Kortläsarbetalningar bär inget som skiljer dricks från försäljning, så **varenda en av dem
räknas som dricks**, utan namn. När appen för första gången hämtar in tidigare dricks ser den
tillbaka som längst till två dagar innan du skapade bandet, så kortläsarförsäljning från tiden
innan du kopplade Stripe kan också dyka upp som dricks. Om du också säljer saker med en
kortläsare, använd ett separat Stripe-konto för det.

**Av allt annat lagrar vi ingenting:** inget namn, inget belopp, ingen kopia av rapporten och
ingen loggpost med dess innehåll.

Medan du kopplar rapporterar Stripe också en ändring av din betalningslänk. Appen gör den
ändringen för att testa kopplingen, och rapporten innehåller ingenting om någon betalare.

#### Att flytta nyckeln till en annan enhet

Du kan flytta nyckeln mellan två enheter som är inloggade på ditt konto. Den ena visar en kod,
den andra skannar den. **Nyckeln passerar genom vår server krypterad, och vi kan inte öppna
den:** det som öppnar den finns bara i koden på skärmen, och det når aldrig oss. Medan flytten
är öppen håller vi också id:n för bandet och för enheten som bad om nyckeln. Den krypterade
nyckeln kan hämtas i fem minuter, och bara från ditt konto. Posten raderas när den andra
enheten har nyckeln, annars inom ungefär 15 minuter.

#### Stripe-nycklar vi fortfarande har

Tidigare versioner av appen flyttade en inloggad artists eller en gästs nyckel till vår
server. Om du kopplade Stripe på det sättet gäller detta tills du går över, längst till den
15 januari 2027:

- **Nyckeln finns fortfarande på vår server,** krypterad på samma sätt som
  signeringshemligheten. Inget konto kan läsa tillbaka den, inte ens ditt. Vår server kan
  dekryptera den.
- **Vi använder den bara för att nå Stripe åt dig:** för att skapa och ändra dina drickslänkar
  och länkar för låtönskningar, för att läsa dina dricksar, och för att hantera en webhook där
  nyckeln tillåter en. Din app når Stripe genom vår server för detta.
- **Tillsammans med nyckeln sparar vi** id:n för ditt konto och bandet, och din drickslänk och
  dina länkar för låtönskningar med låttitlarna. Om nyckeln tillät en webhook sparar vi också
  dess id och signeringshemlighet.
- **När vi läser dina dricksar stöter vår server också på de andra betalningarna på ditt
  Stripe-konto.** Vi lagrar ingenting av dem.
- **Vår server tar inte emot nya nycklar.** En tidigare version av appen kan inte längre koppla
  en nyckel. Ladda om sidan eller uppdatera appen för att koppla Stripe; den nya nyckeln stannar
  då på din enhet.

**Hur det upphör.** Appen kommer att be dig skapa en ny nyckel i Stripe, som sedan stannar
på din enhet. **Sista dagen för detta är den 14 januari 2027**, samma dag för alla. **Så
snart din nya nyckel är kopplad raderar vi vår kopia av den gamla.** Radera den gamla
nyckeln i Stripe också; appen visar dig vilken det är.

**Om du inte går över i tid raderar vi den lagrade nyckeln den 15 januari 2027.** Tills den
är raderad förblir nyckeln krypterad, och vi använder den bara så som beskrivs ovan. Fans
kan fortfarande betala dig, men kortdricks kanske inte längre kommer in i appen förrän du
kopplar en ny nyckel. Vi behåller bandets post över drickslänkar, utan nyckeln, så att dina
länkar fortfarande känns igen när du kommer tillbaka.

#### Vad inloggningen ändrar

Sagt utan omskrivning: **för ett inloggat konto finns det en live.tips-server i vägen mellan
Stripe och din historik.** Vi rör fortfarande aldrig pengarna — en kortdricks skapas mot ditt
Stripe-konto, hamnar i ditt Stripe-saldo och betalas ut enligt ditt Stripe-schema. Det som
ändras när du loggar in är *data*vägen, inte *penga*vägen. Loggar du aldrig in gäller inget av
detta, och appen pratar fortfarande direkt med `api.stripe.com` och med ingen annan.

#### Att lägga till en enhet med QR-kod

För att lägga till en enhet visar du en QR-kod från en enhet som redan är inloggad. Koden är
slumpmässig, **kan bara användas en gång, och går ut efter två minuter**, och den nya enheten
får ingenting förrän du trycker *bekräfta* på den gamla. Medan den handskakningen är öppen
håller vi koden, namnet den nya enheten gav sig själv, och dess plattform — och posten raderas
när koden går ut. En fotograferad QR-kod är värdelös utan din bekräftande tryckning. Att lägga
till en enhet ger den aldrig din Stripe-nyckel.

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

Det finns ett undantag. Om vår server fortfarande har din Stripe-nyckel skickar vi dig också
**en** påminnelse, före den sista dagen för att skapa en ny nyckel som stannar på din enhet.
Den går till varje enhet där du har slagit på notiser. Vi noterar på ditt konto när vi
skickade den, så att du inte får den två gånger. Noteringen raderas tillsammans med ditt
konto.

- För att leverera en push behöver Googles **Firebase Cloud Messaging (FCM)** en **push-token**
  för enheten. På Apple-enheter går meddelandet också genom Apple. Vi lagrar denna token, och enhetens
  gränssnittsspråk, på enhetens egen post under ditt konto, och den raderas i samma ögonblick som du
  stänger av notiser, återkallar enheten eller loggar ut. Döda tokens rensas automatiskt.
- Notisen själv säger vad som kom in — ett belopp, och ett fans namn eller en låttitel om de
  lämnade något. Samma korta lista behålls i ditt kontos **klockflöde**, begränsat till de hundra
  senaste posterna, så att du kan bläddra tillbaka genom det som kom in medan du var borta.
- På webben kräver leverans av en push en liten **service worker** vid webbplatsens rot och
  Firebases meddelande-SDK, som din webbläsare hämtar från Google (`gstatic.com`) första gången.
  Webbpush bärs sedan av din webbläsares egen push-tjänst (för Chrome är det Googles). Ingen
  push-token lagras hos oss om du inte slog på notiser.
- **Ett gästkonto och en enhet utan konto får inga pushar**, eftersom en push kräver ett konto vi
  kan leverera till och en token du valt att ge.

## Var allt detta fysiskt finns

Cloud Firestore, våra Cloud Functions och Cloud KMS-nyckeln som skyddar hemligheterna ovan
finns i **Europeiska unionen** — databasen i Googles multiregion `eur3`, funktionerna och
nyckelringen i `europe-west1`.

**Firebase Authentication körs i USA.** Om du loggar in behandlas ditt användar-id där och, om du inte
är gäst, din e-postadress och ditt namn. Firebase Cloud Messaging, som förmedlar pushnotiser, kan
behandla data överallt där Google har anläggningar. Resend, som förmedlar vår e-post, lagrar sina data
i USA. Cloudflare och GitHub arbetar genom servrar runt om i världen.

De här överföringarna stöder sig på **ramverket för dataskydd mellan EU och USA (EU–US Data Privacy
Framework)** där företaget är certifierat, och annars på Europeiska kommissionens
**standardavtalsklausuler** i det företagets villkor för databehandling. Skriv till oss om du vill veta
var du kan läsa dem.

Google agerar som vårt personuppgiftsbiträde enligt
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

Även kortläsarbetalningar som tas emot på samma Stripe-konto räknas som dricks i appen, så de
betalningarna syns, utan namn, i artistens historik.

Hur dina dricksar når dig beror på läget:

- **Utan konto** läser artistens app sin egen dricks från Stripe med artistens egen begränsade
  nyckel — rakt från enheten till `api.stripe.com`. **Det finns ingen live.tips-server i den
  vägen.**
- **När du är inloggad med Apple eller Google** rapporterar Stripe betalningar till vår server,
  och vi sparar dricksarna i den artistens egen Firestore-historik. En enhet som håller nyckeln
  läser också dricksar från Stripe själv, under ett set och för att komma ikapp med tidigare
  dricksar, och skickar dem till vår server, som lagrar varje dricks en gång. **I det här läget
  finns det en live.tips-server i vägen** — för dricksdatan, aldrig för pengarna. Ett fans namn
  och hälsning, om de lämnade någon, färdas med dricksen in i den artistens egen historik och
  stannar där. Med varje dricks sparar vi Stripes referens för betalningen.
- **Som gäst** läser enheten dricksarna direkt från Stripe och sparar dem i gästens egen
  Firestore-historik.
- **Medan vi fortfarande har en tidigare nyckel** läser appen dricksar från Stripe genom vår
  server.

## Reläet — bara om Revolut, MobilePay eller Monzo är påslagna

Uppsättningar med enbart Stripe och utan konto rör aldrig detta.

Revolut, MobilePay och Monzo erbjuder inget sätt för en app att bekräfta att en betalning skett,
så den dricksen dirigeras genom ett litet relä med öppen källkod som vi kör på **Firebase** —
Cloud Functions och Firestore i `europe-west1`, med fansens drickssida serverad från
**`tip.live.tips/t/<id>`**. Det rör aldrig pengar. För att din enhet ska kunna
hantera sidan skapar appen ett **anonymt användar-id** i Firebase Authentication, utan namn och utan
e-post. Här är allt det hanterar.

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
konto. Du kan ge dricks utan namn och utan hälsning; inget händer om du utelämnar dem. Båda kan visas
på en skärm inför publik, så skriv inget känsligt om dig själv eller någon annan.

Vart den fanskrivna texten tar vägen, och hur länge, beror på om artisten är inloggad:

- **Om drickssidan inte har något konto bakom sig** skrivs dricksen till en **leveranskö** — ett
  enda dokument som finns till för att lämnas över till artistens skärm. När skärmen visar dricksen
  **raderar artistens enhet det dokumentet.** Raderingen *är* kvittensen. Om artistens skärm är
  offline — låst telefon, ingen täckning — **väntar dricksen i den kön i ungefär en timme**, så att
  den inte helt enkelt går förlorad, och lämnas över i samma ögonblick som skärmen återansluter. Om
  ingen återansluter **raderas den osedd**, sopad bort på schema. För en artist utan konto **är den
  kön det enda ställe där fanskriven text lagras på vår server, och den töms inom ungefär 70
  minuter.**
  Det finns ett undantag: om artisten flyttar in sidan i ett konto under den tiden flyttas den
  väntande dricksen till det kontots historik. Där tas namn och hälsningar bort efter 24
  månader.
  För att upptäcka dubbeltryck behåller vi också ett envägsfingeravtryck av en dricks tills
  nästa dricks kommer in eller sidan raderas.
- **Om drickssidan tillhör ett inloggat konto** finns ingen kö. Vår server skriver dricksen **rakt
  in i den artistens egen historik** under deras uid — in i kvällens session om ett set pågår, eller
  in i bandets eget arkiv om inte. Där stannar den **så länge som bandet gör det**, förutom att **ditt
  namn och din hälsning tas bort efter 24 månader**. Kortdricks sparas i samma historik. Artistens
  betaltjänstleverantör för sina egna register.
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
  **tre timmar**, och sedan raderas den. Saltet är en serverhemlighet: utan det vägrar koden att
  lagra något alls, snarare än att behålla en hash som skulle kunna vändas tillbaka.
- **Googles driftloggar** registrerar de tekniska detaljerna kring förfrågningar till reläet
  — URL, tidpunkt, status — under en begränsad tid. Vår kod loggar inga namn, inga hälsningar, inga
  hemligheter och inga headers; några få poster innehåller ett kontos eller en enhets interna id. Google
  agerar som vårt personuppgiftsbiträde.

### Räknare

Reläet räknar **hur många dricksar** en viss drickssida har vidarebefordrat, så att vi kan upptäcka missbruk och
veta om saken används över huvud taget. Det är en siffra. Den innehåller inga fandata.

## Vem behandlar vad

| Vem | Vad de får | Varför |
| --- | --- | --- |
| **Google (Firebase)** | Konton, en inloggad artists synkade data, den krypterade signeringshemligheten, en Stripe-nyckel vi fortfarande har (krypterad), en nyckel på väg mellan två enheter (krypterad, och vi kan inte öppna den), rapporterna Stripe skickar oss, reläet, push-tokens och leverans, serverloggar | Det valfria kontot, det valfria reläet och pushnotiser |
| **Google Cloud KMS** | Nycklarna som omsluter en signeringshemlighet eller en Stripe-nyckel vi fortfarande har (aldrig hemligheten i klartext) | Att hålla dem oläsbara i vila |
| **Apple** | Din inloggning, om du använder Logga in med Apple, och pushnotiser på Apple-enheter | Inloggning och push |
| **Växelkurstjänster** (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`) | IP-adressen för enheten som frågar efter dagens kurser | Att visa belopp i en och samma valuta |
| **Stripe** | Fansens betalningsuppgifter, som självständig personuppgiftsansvarig; förfrågningarna appen gör med artistens nyckel, direkt från enheten; och, medan vi fortfarande har en tidigare nyckel, förfrågningarna vår server gör med den | Kortdricks |
| **Cloudflare** | IP-adress och user-agent för alla som laddar den här webbplatsen; besöksstatistiken som beskrivs ovan; och fansens IP, för Turnstile-kontrollen på drickssidan. Och vår DNS. | Att leverera och skydda webbplatsen, räkna besök och hålla bottar borta från dricksformuläret |
| **Resend** | E-postadressen, namnet och texten i ett meddelande vi skickar till en inloggad användare | Att skicka e-post från live.tips |
| **GitHub** | IP-adress och user-agent för alla som laddar den här webbplatsen | Att hosta webbplatsen |
| **Din webbläsares / telefons push-tjänst** (t.ex. Googles för Chrome) | En push-token och notisinnehållet, om du slog på notiser | Att leverera pushnotiser |
| **Revolut / MobilePay / Monzo** | Vad fanset än gör i deras egen app, betalningsnoten inkluderad | De betalsätten |

Vi säljer ingenting till någon, och det finns ingen annan på den listan.

## Rättslig grund, om du behöver en (GDPR)

- Att köra ett konto du bett om, att synka dina egna data till dina egna enheter, att koppla
  ditt Stripe-konto, att föra en krypterad nyckel mellan dina enheter, att hålla en tidigare
  Stripe-nyckel tills du går över, att köra reläet för en artist som slagit på det, och att
  skicka en push du slagit på: **fullgörande av ett avtal** med artisten, artikel 6.1 b.
- För fansens dricksar, och för de andra betalningar vi ser på en artists Stripe-konto, är det
  artisten som bestämmer och vi som agerar åt artisten. Den rättsliga grunden är därför
  artistens: normalt **berättigat intresse**, artikel 6.1 f, av att se och dokumentera de
  dricksar artisten får och av att hitta dem bland sina betalningar. Namn och hälsning är
  valfria, och du kan invända. Av betalningar som inte är dricks lagrar vi ingenting.
- Rate limiting, Turnstile, kvoter baserade på hashade IP-adresser och återkallande av enheter:
  **berättigat intresse**, artikel 6.1 f, av att hålla en gratis, öppen tjänst från att förstöras av bottar och
  bedrägeri, och av att hålla artisters konton säkra.
- Serverloggar: **berättigat intresse** av att driva och säkra tjänsten.
- Besöksstatistik, och enstaka mejl om själva tjänsten: **berättigat intresse** av att veta om
  projektet används och av att berätta för dess användare vad som påverkar dem. Du kan när som
  helst invända mot båda.

Du är inte skyldig att ge oss några uppgifter. Utan konto kan vi helt enkelt inte erbjuda
synkning, och utan en Stripe-nyckel på någon av dina enheter kan appen inte koppla kortdricks.
Vi fattar inga automatiserade beslut om dig som har rättsliga följder eller på liknande sätt i
betydande grad påverkar dig.

## Att radera saker

Det här spelar större roll än något löfte vi skulle kunna ge om det, så här är exakt vad som finns
i dag.

- **Din Stripe-nyckel**: att logga ut raderar den från den enheten. Att koppla från Stripe i
  appen raderar den från enheten du gör det på; dina andra enheter behåller sin kopia tills du
  tar bort den där eller loggar ut. Bara att radera nyckeln i Stripe gör slut på den överallt.
- **Webhooken**: när du kopplar från Stripe, tar bort ett band eller raderar ditt konto på en
  enhet som håller nyckeln tar appen bort webhooken från ditt Stripe-konto. Medan vi
  fortfarande har en tidigare nyckel gör vår server detta i stället. Utan nyckel kan ingen av
  dem göra det, och appen talar om vad som finns kvar i Stripe för dig att radera. Vi raderar
  vår sida i vilket fall som helst, och avvisar allt som Stripe ändå skickar.
- **Inget konto**: ta bort dina profiler i appen och avinstallera den sedan. Om du hade en drickssida,
  radera den först; annars raderas den efter 90 dagars inaktivitet.
- **Ett band**: att ta bort ett band i appen raderar det bandets molndata — dess inställningar,
  dess signeringshemlighet, en Stripe-nyckel vi fortfarande har, dess sessioner, dess
  drickshistorik, dess drickssida och dess poster i klockflödet — tillsammans med kopian på
  enheten. Detta slutförs kort efter att du tagit bort det.
- **En drickssida**: radera eller återskapa den i appen så torkas den bort från reläet på en gång,
  inklusive eventuell väntande dricks.
- **Pushnotiser**: stäng av dem på en enhet så raderas dess push-token. Klockflödet töms med bandet
  eller kontot.
- **En enhet**: Inställningar → Säkerhet listar dina enheter. Du kan återkalla en, eller logga
  ut överallt annars. Att logga ut överallt annars avslutar de andra sessionerna; en enskild
  återkallad enhet loggas ut nästa gång den är online, och dess Stripe-nyckel raderas då. En
  stulen enhet kan ha kvar nyckeln, så radera den nyckeln i Stripe också.
- **Hela ditt konto**: appen raderar det, från ditt kontos inloggningsinställningar,
  tillsammans med varje band, drickssida, historik och enhet under det, signeringshemligheterna
  och eventuell Stripe-nyckel vi fortfarande har. Dina andra enheter lämnar sedan kontot av sig
  själva och raderar dess Stripe-nycklar: en enhet där appen är öppen, kort därefter; en där
  den är stängd eller som är offline, när du nästa gång öppnar appen där med uppkoppling. Om du
  inte kommer in i appen, skriv till **[contact@live.tips](mailto:contact@live.tips)** så gör
  vi det för hand.
- **Vad som finns kvar ett tag**: tekniska uppgifter som behövs för att slutföra raderingen,
  för att hindra dina andra enheter från att skriva till ett raderat konto och för att ignorera
  upprepade meddelanden från Stripe, i några dagar, och eventuella säkerhetskopior av databasen
  tills de löper ut. Produkter, priser, länkar för låtönskningar och betalningar i artistens
  eget Stripe-konto tillhör artisten och finns kvar där; artisten kan stänga av länkarna i
  Stripe.
- **Oanvända konton**: vi raderar inte ett konto automatiskt för att det inte används. Radera det själv,
  eller be oss göra det.

## Om något går fel

Om personuppgifter vi förvarar exponeras på ett sätt som innebär en risk för människor anmäler vi det
till den finska dataskyddsmyndigheten inom 72 timmar från att vi fått kännedom om det, och vi informerar
de människor och artister som berörs utan onödigt dröjsmål.

## Dina rättigheter

Du kan be oss att:

- ge dig **en kopia** av det vi har om dig, eller **rätta** det;
- **radera** det;
- **begränsa** hur vi använder det medan en fråga utreds;
- lämna ut de uppgifter du gett oss i ett vanligt format, så att du kan **flytta dem någon annanstans**;
- sluta, där vi stöder oss på berättigat intresse: du har **rätt att göra invändningar**.

Skriv till **[contact@live.tips](mailto:contact@live.tips)**. Det är gratis, och vi svarar **inom en
månad**. Vi kan be om något som visar att uppgifterna är dina.

Du kan också klaga hos dataskyddsmyndigheten där du bor. I Finland är det **Dataombudsmannens byrå**,
[tietosuoja.fi](https://tietosuoja.fi/en/), PB 800, 00531 Helsingfors, tietosuoja@om.fi.

I praktiken ligger det mesta redan i dina händer: en artist kan när som helst radera en drickssida eller
ett band från appen, ej levererad fandricks på en sida utan konto rensas bort inom ungefär en timme,
om sidan inte först flyttas in i ett konto, och
om du bara använder Stripe och aldrig loggar in har vi aldrig haft dina dricksar över huvud taget.

## Barn

live.tips riktar sig inte till barn. En drickssida är öppen för alla, så om ett barn har lämnat ett namn
eller en hälsning, skriv till oss så hjälper vi till att ta bort det.

## Ändringar

Vi uppdaterar den här sidan när programvaran ändras. Om en ändring har betydelse för dig berättar
appen det när du öppnar den, och innan ändringen träder i kraft när vi kan. Vi skickar inga enskilda
e-postmeddelanden om det, om inte lagen kräver det av oss. Eftersom hela projektet är öppen
källkod finns **varje tidigare version av den här policyn i den publika git-historiken** — du kan
se exakt vad som ändrades och när.

## Språk

Den här policyn publiceras på alla språk webbplatsen stöder, som en service. Om en
översättning och den engelska versionen inte stämmer överens är **den engelska versionen originalet**,
men skillnaden används aldrig för att inskränka dina rättigheter.
