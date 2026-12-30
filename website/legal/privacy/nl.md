---
title: Privacybeleid
description: live.tips plaatst zelf geen cookies, heeft geen advertenties en geen tracking over websites heen, alleen eenvoudige bezoekstatistieken zonder cookies, en werkt helemaal zonder account. Kies je er toch voor om in te loggen, dan staat hier precies wat er wordt bewaard, waar, door wie, en hoe lang.
updated: 2026-12-30
updated_label: Laatst bijgewerkt op 30 december 2026
---

live.tips is een open-source fooienpot voor artiesten. Hij wordt beheerd door **Nikita Rabykin**, een
individuele ontwikkelaar in Finland, geen bedrijf. Als iets hieronder voor jou van belang is, schrijf dan naar
**[contact@live.tips](mailto:contact@live.tips)** — op dat adres zit een mens.

Dit beleid is eerlijk over de saaie delen. We zeggen liever "we bewaren je naam zolang je de band
houdt" dan te beweren dat we niets bewaren en er dan naast te zitten.

## De korte versie

- **Een account is optioneel.** De app werkt helemaal zonder account, en dat is nog steeds de
  standaard. Wil je je bands en je geschiedenis op een tweede apparaat, dan kun je inloggen — en
  dan wordt een deel ervan op een server bewaard, en meer ervan dan voorheen. Wat wat is, staat
  hieronder.
- **Wij plaatsen geen cookies.** Cloudflare, dat de site beschermt, kan een strikt noodzakelijke
  beveiligingscookie plaatsen. De eigen betaalpagina's van Stripe gebruiken de cookies van Stripe.
- **Eenvoudige bezoekstatistieken, en verder niets.** We gebruiken Cloudflare Web Analytics om
  ongeveer te zien hoeveel mensen de site bezoeken. Het plaatst geen cookies en volgt je niet naar
  andere sites. Er zijn geen advertenties.
- **Als je inlogt, kunnen we je e-mailadres zien.** Met Inloggen met Apple kun je het verbergen. We
  gebruiken het alleen om je over de dienst zelf te schrijven, nooit voor marketing.
- **We raken je geld nooit aan.** Fooien gaan rechtstreeks van de fan naar het eigen
  Stripe-, Revolut-, MobilePay- of Monzo-account van de artiest. Er is nooit een live.tips-saldo.
- **Zonder account en met alleen Stripe bereiken je sleutel en je fooien nooit een
  live.tips-server.** Log je in, dan lopen je fooien via ons, zodat we ze op je andere
  apparaten kunnen zetten. Dat is de eerlijke prijs van inloggen, en het staat hieronder
  volledig uiteengezet.
- **Een Stripe-sleutel die je in de huidige app koppelt, blijft op je apparaten,** ingelogd of
  niet. Onze server kan hem niet lezen. Sleutels die ingelogde artiesten in een eerdere versie
  hebben gekoppeld, staan nog op onze server, versleuteld, tot de artiest overstapt of wij ze
  verwijderen. Zie *Stripe-sleutels die we nog bewaren*.
- **Pushmeldingen zijn nieuw, optioneel, en alleen voor ingelogde accounts.** Er wordt niets gepusht
  naar een apparaat dat ze nooit heeft aangezet, en een apparaat zonder account krijgt er nooit een.
- De servers die we draaien staan op Firebase van Google. Ze bestaan als een artiest Revolut,
  MobilePay of Monzo aanzet — of als hij inlogt. Het inloggen zelf (Firebase Authentication) wordt
  verwerkt in de **Verenigde Staten**.

## Wie waarvoor verantwoordelijk is

- **Wij zijn de verwerkingsverantwoordelijke** (degene die beslist waarom en hoe gegevens worden
  gebruikt) voor accounts en apparaten, voor beveiliging en misbruikbestrijding, voor
  bezoekstatistieken en voor e-mails over de dienst.
- **De artiest is de verwerkingsverantwoordelijke voor de fooien van zijn fans**: de namen,
  berichten, bedragen en verzoeknummers. Hetzelfde geldt voor de andere betalingen die Stripe
  ons meldt vanuit het account van de artiest. Wij verwerken beide voor de artiest, als zijn
  verwerker, onder onze [Verwerkersovereenkomst](/nl/dpa/). Ben je een fan, of heb je de
  artiest voor iets anders betaald, dan is het de artiest die verantwoording aflegt over jouw
  gegevens. Je kunt contact opnemen met de artiest of met ons; wat de artiest aangaat geven we
  door, en we helpen hem met het antwoord.

## Deze website

De site is statisch en wordt gehost op **GitHub Pages**. Als host ontvangt GitHub het IP-adres
en de browser-user-agent van iedereen die een pagina laadt — dat is gewone
webserverlogging, het gebeurt voordat onze code draait, en we kunnen het niet uitzetten.
GitHub verwerkt dat onder zijn eigen
[privacyverklaring](https://docs.github.com/en/site-policy/privacy-policies/github-privacy-statement).
Wij lezen die logs niet en GitHub laat ze ons niet zien.

De site wordt geleverd via **Cloudflare**, dat daardoor ook het IP-adres en de browser-user-agent
van elk verzoek ziet, en kwaadaardig verkeer eruit filtert. Om mensen van bots te onderscheiden kan
Cloudflare een kleine controle in je browser uitvoeren en een **strikt noodzakelijke
beveiligingscookie** plaatsen (zoals `cf_clearance` of `__cf_bm`). Wij kunnen daar niets over jou uit
aflezen.

Naast de eigen scripts van Cloudflare voor beveiliging en snelheid laden deze pagina's **één ding van
iemand anders**: het kleine script van
Cloudflare Web Analytics dat hieronder wordt beschreven. Lettertypen, iconen en afbeeldingen worden
door live.tips zelf geserveerd. Er is geen Google Analytics, geen tag manager, geen
advertentiepixel, geen ingesloten widget.

### Bezoekstatistieken

We gebruiken **Cloudflare Web Analytics** omdat we willen weten of iemand dit project überhaupt
gebruikt. Het draait op deze website en in de **browserversie** van de app, die vanaf hetzelfde
adres wordt geserveerd. Het vertelt ons, in totalen: hoeveel bezoeken er waren, welke pagina's zijn
geopend, van welke site een bezoek kwam, het land, het type browser, systeem en apparaat, en hoe
snel de pagina's laadden. Op de fooienpagina's die fans openen op `tip.live.tips` zit het niet.

Het plaatst geen cookies, bewaart niets in je browser en volgt je niet over andere websites heen. We
koppelen deze statistieken niet aan je account, en ze bevatten nooit je fooien, je Stripe-sleutel of
iets wat je typt. Word je liever niet meegeteld, dan houdt een contentblocker die
`cloudflareinsights.com` blokkeert het tegen, en blijft alles gewoon werken.

Deze websitepagina's bewaren **twee waarden in de `localStorage` van je browser**, allebei door jou
ingesteld, allebei alleen leesbaar vanaf dit adres, en geen van beide wordt ooit ergens naartoe
gestuurd (de browserversie van de app bewaart meer; zie *Modus één*):

| Sleutel | Wat die onthoudt |
| --- | --- |
| `lt-landing-theme` | of je licht, donker of automatische kleuren hebt gekozen |
| `lt-langbar-dismissed` | dat je de banner "ook beschikbaar in jouw taal" hebt gesloten |

Je browseropslag wissen verwijdert ze. Het zijn geen cookies, ze worden niet gedeeld,
en ze identificeren niemand.

## De app heeft twee modi, en het verschil is het hele verhaal

Alles hieronder draait om één vraag: **ben je ingelogd?**

### Modus één — geen account. Nog steeds de standaard, nog steeds onveranderd.

De app draait **op het eigen apparaat van de artiest**, en alles wat hij weet, staat daar:

- De **beperkte Stripe-sleutel** wordt bewaard in de sleutelhanger van het apparaat (iOS/macOS Keychain,
  Android Keystore) en wordt uitsluitend naar `api.stripe.com` gestuurd. **In de browserversie is er
  geen sleutelhanger:** de sleutel wordt bewaard in de eigen opslag van die browser, en dat is zwakkere
  bescherming. Gebruik de browserversie alleen op een apparaat dat je vertrouwt, en kies liever een
  geïnstalleerde app waar dat kan.
- **Fooiengeschiedenis, sessiegeschiedenis, het doel, de lijst met verzoeknummers en de
  app-instellingen** worden bewaard in de lokale opslag van het apparaat. Daaronder vallen de namen
  en berichten die fans aan hun fooien hangen.
- **Verwijder je profielen in de app voordat je de app verwijdert.** Op Apple-apparaten kan de sleutel
  na het verwijderen van de app in de sleutelhanger blijven staan, en op Android kan je eigen
  Google-back-up de gegevens van de app bevatten. Je kunt de sleutel ook op elk moment intrekken in
  Stripe. Er is geen cloudback-up aan onze kant.

**Met alleen Stripe ontvangen wij hier nooit iets van.** Zet je Revolut, MobilePay of Monzo aan, dan
wordt er een fooienpagina aangemaakt op onze server, zie *Het relay*. De app zelf wordt geleverd zonder
analytics-SDK, zonder crash
reporter en zonder advertentiecode — helemaal geen, ook geen uitgeschakelde. De enige toevoeging zit
in de **browserversie**, waar de pagina die de app laadt de bezoekstatistieken bevat die onder *Deze
website* zijn beschreven. (Pushmeldingen bestaan wel, maar zijn een functie voor ingelogde accounts
en staan uit tot je ze aanzet — zie *Modus twee*. Een apparaat zonder account krijgt er nooit een.)

Drie verduidelijkingen, zodat dit precies waar blijft:

- De app haalt eens per dag **wisselkoersen** op bij openbare koers-API's
  (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`). Dat zijn gewone
  verzoeken om een openbare lijst met koersen. Ze bevatten geen informatie over jou, de artiest
  of enige fooi — maar, zoals elk webverzoek, onthullen ze wel je IP-adres aan die
  diensten.
- Als je de **browserversie** van de app gebruikt, downloadt je browser die van onze statische host,
  en gelden de bezoekstatistieken (zie *Deze website* hierboven).
- De app bevat de **Firebase**-software van Google, die samen met de app start, ook als je nooit
  inlogt. De browserversie laadt die software, en de engine die de app tekent, van de servers van
  Google (`gstatic.com`), dus Google ziet je IP-adres. Die software krijgt geen fooien en geen
  Stripe-sleutel.

### Modus twee — je bent ingelogd. Dan verlaten sommige gegevens het apparaat, met opzet.

Inloggen is een bewuste handeling. Niets logt jou in voor jou, en niets aan de app houdt op met
werken als je het nooit doet. Je logt in omdat je een tweede apparaat wilt: de telefoon in je zak
en de tablet op het podium die dezelfde avond, dezelfde bands en dezelfde geschiedenis tonen.

Dat kan alleen als een server ze bewaart. **Dus dat doet hij, en dat is de eerlijke prijs van het
tweede apparaat.**

De server is **Firebase**, en dat is Google. Er zijn drie manieren om een account te hebben:

- **Inloggen met Apple** of **Inloggen met Google** — Firebase Auth ontvangt wat de aanbieder
  doorgeeft: een gebruikers-id (uid) en meestal een e-mailadres en een naam. (Bij Apple mag je je
  e-mailadres verbergen; Apple geeft ons dan in plaats daarvan een relay-adres, en het geeft je naam
  alleen de allereerste keer dat je inlogt door.)
- **Een gastaccount** — een anoniem account zonder e-mailadres en zonder naam. Het
  synchroniseert en het kan worden ingetrokken, maar er is niets om het mee terug te halen als
  je je apparaat kwijtraakt. Het is een uid en niets meer. Kaartfooien werken anders voor een
  gast, zie *Je Stripe-sleutel als je inlogt*, en een gastaccount krijgt geen pushmeldingen.

**Wij kunnen dat e-mailadres en die naam zien.** Ze staan in onze Firebase-console, in de lijst met
accounts. We gebruiken ze om je account te laten werken en om je, zelden, over de dienst zelf te
schrijven: over een probleem dat jou raakt, een belangrijke wijziging, of de vraag of de dienst moet
blijven bestaan. We sturen geen marketing of nieuwsbrieven, en we geven het adres aan niemand,
behalve aan de bedrijven die het bericht voor ons bezorgen (zie *Wie verwerkt wat*). Wil je zulke
e-mails niet, laat het dan weten in een antwoord en we stoppen ermee.

Zodra je bent ingelogd, krijgt het account zijn eigen privéhoekje in Googles **Cloud
Firestore**-database, op `users/<your uid>/`. De beveiligingsregels geven dat hoekje aan die uid
**en aan niemand anders** — geen enkel ander account kan het lezen, ook niet door URL's te raden.
Daarin staat:

| Wat | Waarom het er staat |
| --- | --- |
| Je **bands** — namen, het land waar je wordt uitbetaald, instellingen voor de fooienpot en de betaalmethoden, postertekst, doelen, en je **lijst met verzoeknummers** | zodat een band bestaat op elk apparaat waarop je inlogt |
| De **status van de Stripe-koppeling van elke band** — test of live, het soort en de laatste vier tekens van de sleutel (`rk_live_…wxyz`), wanneer je hebt gekoppeld, onze id voor de koppeling, Stripes id voor de webhook, en wanneer Stripe ons voor het eerst bereikte | zodat elk apparaat kan tonen of kaartfooien zijn gekoppeld |
| Een **lijst van opgeslagen kaartfooien** — Stripes id van elke fooi, waar die in je geschiedenis staat en wanneer we die hebben opgeslagen, zonder namen en zonder berichten | zodat een fooi die twee keer wordt gemeld, één keer wordt opgeslagen |
| **App-instellingen**, inclusief je meldingsvoorkeuren | zodat een apparaat dat je toevoegt al is ingesteld |
| **Sessieregistraties en fooiengeschiedenis** — inclusief **de namen en de berichten die fans aan hun fooien hangen**, en elk **nummer dat een fan aanvroeg** | omdat die geschiedenis precies is wat je op dat andere apparaat wilde zien |
| De **live sessie** die op dit moment loopt | zodat een tweede scherm kan aanhaken bij de set van vanavond |
| Je **apparaten** — de naam die elk zichzelf geeft ("Nikita's iPhone"), het platform en het model, de interfacetaal, of het een apparaat van een locatie is, voor welke bands het een Stripe-sleutel heeft en de laatste vier tekens van die sleutel, of het een code kan scannen, de id van de laatste overdracht van een sleutel ernaartoe, wanneer het voor het eerst en het laatst is gezien, en (als je meldingen hebt aangezet) een **pushtoken** | zodat Instellingen → Beveiliging ze kan opsommen, zodat de app je kan vertellen waar je sleutel is, zodat de app de sleutel naar een ander apparaat kan overzetten, zodat een melding het juiste apparaat in de juiste taal bereikt, en zodat jij er een kunt intrekken |
| Een klein **profieldocument** — de accountnaam die je koos, welke aanbieder je gebruikte, welke versie van de voorwaarden je hebt aanvaard, in welke taal en wanneer, en wanneer de app je voor het eerst een wijziging ervan liet zien | zodat de accountwisselaar het kan labelen, en zodat we weten welke voorwaarden voor jou gelden |
| De **inlogmethoden die je hebt gehouden** toen je ze voor het laatst koos in "Sign out everywhere else" — de id die Google of Apple aan je account gaf, en sinds wanneer die geldt | zodat alleen deze je account kunnen openen |
| Een **belfeed** — een begrensde lijst van recente fooien en verzoeknummers die binnenkwamen terwijl er geen set liep | zodat je kunt bijlezen wat je hebt gemist |

En nu het belangrijke deel, ronduit: **zonder account en met alleen Stripe bereiken de naam en
het bericht van een fan nooit onze server. Met een account worden ze bewaard op Googles servers
onder de uid van de artiest, als onderdeel van de eigen gesynchroniseerde geschiedenis van die
artiest**, en — zoals de volgende secties uitleggen — **is het nu meestal onze server die ze
daar wegschrijft.** Geen enkel ander account kan ze lezen, en er wordt niets uit afgeleid. Als
beheerder hebben we technische toegang tot de database, en we gebruiken die alleen om de dienst
te laten draaien, te beveiligen en te repareren. De namen en berichten worden na **24 maanden**
verwijderd; de bedragen blijven zolang de band bestaat.

Uitloggen zet het apparaat terug in de lokale modus. Het verwijdert de gegevens van het account
niet — zie *Dingen verwijderen*, hieronder.

#### Je Stripe-sleutel als je inlogt

**Een sleutel die je in de huidige app koppelt, blijft op je apparaten.** De app slaat hem op
op het apparaat waar je hem plakt en gebruikt hem alleen om met Stripe te praten. Onze server
kan hem niet lezen en niet gebruiken. De sleutel gaat alleen via onze server als je hem naar
een ander apparaat overzet, en dan is hij versleuteld en kunnen wij hem niet openen. Dit geldt
met een account, als gast en zonder account.

- **In een geïnstalleerde app** zit de sleutel in de sleutelbos van het apparaat.
- **In een browser staat de sleutel van een ingelogde artiest nu ook in de eigen opslag van die
  browser.** Dat is zwakkere bescherming dan een sleutelbos: een schadelijk script op onze
  pagina zou hem kunnen lezen. Gebruik de browserversie alleen op een apparaat dat je
  vertrouwt, en kies liever een geïnstalleerde app waar dat kan.
- **Een ander apparaat krijgt de sleutel alleen als jij hem daar zet,** door hem te plakken of
  door hem over te zetten, zie hieronder. Een apparaat zonder de sleutel draait nog steeds sets
  en toont je fooien.
- **Een apparaat van een locatie krijgt nooit een sleutel.**

#### Wat we bewaren in plaats van de sleutel

Als je bent ingelogd met Apple of Google, stelt de app een **webhook** in op je Stripe-account,
zodat kaartfooien al je apparaten bereiken. Dat is een adres op onze server waaraan Stripe
betalingen meldt. Voor elke band bewaren we:

- het **ondertekeningsgeheim** van de webhook. Het bewijst dat een melding echt van Stripe
  komt. Het geeft geen toegang tot je Stripe-account. We slaan het versleuteld op (een
  AES-256-sleutel per geheim, die zelf door Google Cloud KMS wordt ingepakt);
- de **id's** van je account, de band, de webhook en de webhook die erdoor is vervangen, en of
  die in test- of livemodus staat;
- de id's van je **fooienlink** en je **verzoeknummerlinks**, eerdere inbegrepen, met de titels
  van de nummers, zodat we een fooi kunnen herkennen;
- een willekeurig **kenmerk** dat laat zien welke van je bands één Stripe-account delen, zodat
  een betaling via een kaartlezer één keer wordt geteld;
- **wanneer** je hebt gekoppeld, wanneer Stripe ons voor het eerst bereikte, en hoe ver we zijn
  met het opsommen van je oudere fooien.

Geen enkel account kan deze registratie lezen, zelfs het jouwe niet. De delen die je app nodig
heeft, staan in de tabel hierboven. De registratie verdwijnt als je Stripe loskoppelt, de band
verwijdert of het account verwijdert.

**Een gastaccount heeft geen webhook, en zodra de sleutel van een gast alleen nog op zijn
apparaat staat, houden we voor hem geen registratie van dit soort bij.** Kaartfooien komen
alleen binnen terwijl de app openstaat op het apparaat dat de sleutel heeft. Dat apparaat
vraagt het zelf aan Stripe en slaat de fooien op in het account van de gast. Hetzelfde geldt
voor een ingelogde artiest wiens sleutel geen webhooks toestaat, tot hij een nieuwe aanmaakt.

#### Wat Stripe ons meldt, ook als het geen fooi is

Een webhook kan niet tot fooien worden beperkt. **Stripe meldt ons elke voltooide afrekening en
elke geslaagde betaling op je Stripe-account,** ook die welke niets met live.tips te maken
hebben. Zo'n melding kan bevatten wat Stripe over de betaler weet, zoals een naam, een
e-mailadres, een bedrag en de laatste cijfers van een kaart.

Onze server leest elke melding om te bepalen of het een fooi is. **Een fooi** is een betaling
via een van je live.tips-links, of een betaling op een kaartlezer. Betalingen via een
kaartlezer bevatten niets waaraan je een fooi van een verkoop kunt onderscheiden, dus **telt
elk daarvan als fooi**, zonder naam. Als de app voor het eerst eerdere fooien ophaalt, kijkt ze
hooguit terug tot twee dagen voordat je de band aanmaakte, dus ook verkopen via een kaartlezer
van voordat je Stripe koppelde, kunnen als fooien verschijnen. Verkoop je met een kaartlezer
ook dingen, gebruik daar dan een apart Stripe-account voor.

**Van al het andere slaan we niets op:** geen naam, geen bedrag, geen kopie van de melding, en
geen logregel met de inhoud ervan.

Terwijl je koppelt, meldt Stripe ook een wijziging van je betaallink. De app brengt die
wijziging aan om de koppeling te testen, en de melding bevat niets over een betaler.

#### De sleutel naar een ander apparaat overzetten

Je kunt de sleutel overzetten tussen twee apparaten die op je account zijn ingelogd. Het ene
toont een code, het andere scant die. **De sleutel gaat versleuteld via onze server, en wij
kunnen hem niet openen:** wat hem opent, zit alleen in de code op het scherm, en dat bereikt
ons nooit. Zolang het overzetten openstaat, bewaren we ook de id's van de band en van het
apparaat dat erom vroeg. De versleutelde sleutel kan vijf minuten lang worden opgehaald, en
alleen vanuit jouw account. De registratie wordt verwijderd zodra het andere apparaat de
sleutel heeft, en anders binnen ongeveer 15 minuten.

#### Stripe-sleutels die we nog bewaren

Eerdere versies van de app verhuisden de sleutel van een ingelogde artiest of van een gast
naar onze server. Heb je Stripe op die manier gekoppeld, dan geldt dit tot je overstapt, en
uiterlijk tot 15 januari 2027:

- **De sleutel staat nog op onze server,** op dezelfde manier versleuteld als het
  ondertekeningsgeheim. Geen enkel account kan hem teruglezen, zelfs het jouwe niet. Onze
  server kan hem ontsleutelen.
- **We gebruiken hem alleen om Stripe voor jou te bereiken:** om je fooienlinks en
  verzoeknummerlinks aan te maken en te wijzigen, om je fooien te lezen, en om een webhook te
  beheren waar de sleutel er een toestaat. Je app bereikt Stripe hiervoor via onze server.
- **Bij de sleutel bewaren we** de id's van je account en de band, en je fooienlink en
  verzoeknummerlinks met de titels van de nummers. Als de sleutel een webhook toestond, bewaren
  we ook de id en het ondertekeningsgeheim daarvan.
- **Als we je fooien lezen, komt onze server ook de andere betalingen op je Stripe-account
  tegen.** We slaan daar niets van op.
- **Onze server neemt geen nieuwe sleutels aan.** Een eerdere versie van de app kan geen sleutel
  meer koppelen. Laad de pagina opnieuw of werk de app bij om Stripe te koppelen; de nieuwe
  sleutel blijft dan op je apparaat.

**Hoe het eindigt.** De app zal je vragen in Stripe een nieuwe sleutel aan te maken, die dan
op je apparaat blijft. **De laatste dag hiervoor is 14 januari 2027**, voor iedereen
dezelfde dag. **Zodra je nieuwe sleutel is gekoppeld, verwijderen we onze kopie van de
oude.** Verwijder de oude sleutel ook in Stripe; de app laat je zien welke het is.

**Als je niet op tijd overstapt, verwijderen we de opgeslagen sleutel op 15 januari 2027.**
Tot hij is verwijderd, blijft de sleutel versleuteld, en gebruiken we hem alleen zoals
hierboven beschreven. Fans kunnen je nog steeds betalen, maar kaartfooien komen mogelijk
niet meer in de app binnen tot je een nieuwe sleutel koppelt. We bewaren de registratie van
de fooienlinks van de band, zonder de sleutel, zodat je links nog worden herkend als je
terugkomt.

#### Wat inloggen verandert

Zonder eufemisme gezegd: **voor een ingelogd account staat er een live.tips-server in het pad
tussen Stripe en je geschiedenis.** We raken het geld nog steeds nooit aan — een kaartfooi
wordt aangemaakt op je Stripe-account, komt terecht in je Stripe-saldo en wordt uitbetaald
volgens je Stripe-schema. Wat inloggen verandert is het *gegevens*pad, niet het *geld*pad. Log
je nooit in, dan geldt niets hiervan en praat de app nog steeds rechtstreeks met
`api.stripe.com` en met niemand anders.

#### Een apparaat toevoegen met een QR-code

Om een apparaat toe te voegen toon je een QR-code op een apparaat dat al is ingelogd. De code
is willekeurig, **eenmalig te gebruiken, en verloopt na twee minuten**, en het nieuwe apparaat
krijgt niets tot je op het oude op *bevestigen* tikt. Zolang die handdruk openstaat bewaren we
de code, de naam die het nieuwe apparaat zichzelf gaf, en het platform — en de registratie
wordt verwijderd zodra hij verloopt. Een gefotografeerde QR-code is waardeloos zonder jouw
bevestigende tik. Een apparaat toevoegen geeft het nooit je Stripe-sleutel.

## Verzoeknummers

Een band kan **verzoeknummers** aanzetten: fans kiezen dan een nummer uit de lijst van de artiest en
betalen, optioneel, om het hoger in de wachtrij te zetten. Een verzoek is gewoon een fooi die ook
meedraagt **welk nummer** werd aangevraagd — dus dezelfde naam en hetzelfde bericht die een fan aan
een fooi kan hangen, gelden hier ook, en het wordt opgeslagen en bewaard precies zoals elke andere
fooi (hieronder). De openbare wachtrij die een fan ziet, toont alleen **totalen per nummer** —
hoeveel een nummer heeft opgehaald en waar het staat — en draagt **geen fannamen**. Zonder account
leven de hele lijst met verzoeknummers en de geschiedenis ervan alleen op het apparaat.

## Pushmeldingen

Als je bent ingelogd, kan de app je een **pushmelding** sturen — maar alleen als je het aanzet, per
apparaat, en alleen nadat het besturingssysteem van je apparaat toestemming geeft. Het bestaat voor
één ding: een fooi of een verzoeknummer dat binnenkomt **terwijl je geen set draait**, zodat je
hoort van de fooi die je anders zou zijn misgelopen. Een fooi die binnenkomt terwijl je podium live
is, stuurt niets — je kijkt er al naar.

Er is één uitzondering. Als onze server je Stripe-sleutel nog bewaart, sturen we je ook
**één** herinnering, vóór de laatste dag waarop je een nieuwe sleutel kunt aanmaken die op
je apparaat blijft. Die gaat naar elk apparaat waarop je meldingen hebt aangezet. We noteren
in je account wanneer we de herinnering hebben gestuurd, zodat je die niet twee keer krijgt.
De notitie wordt samen met je account verwijderd.

- Om een push af te leveren heeft Googles **Firebase Cloud Messaging (FCM)** een **pushtoken** voor
  het apparaat nodig. Op Apple-apparaten gaat het bericht ook via Apple. We bewaren het token, en de
  interfacetaal van het apparaat, op de eigen
  registratie van het apparaat onder je account, en het wordt verwijderd op het moment dat je
  meldingen uitzet, het apparaat intrekt, of uitlogt. Dode tokens worden automatisch opgeruimd.
- De melding zelf zegt wat er binnenkwam — een bedrag, en de naam van een fan of een nummertitel als
  die is achtergelaten. Dezelfde korte lijst wordt bewaard in de **belfeed** van je account,
  begrensd op de honderd meest recente items, zodat je kunt terugscrollen door wat er binnenkwam
  terwijl je weg was.
- Op het web vereist het afleveren van een push een kleine **service worker** in de root van de site
  en de Firebase-messaging-SDK, die je browser de eerste keer bij Google ophaalt (`gstatic.com`).
  Web-push wordt daarna gedragen door de eigen pushdienst van je browser (voor Chrome is dat die van
  Google). Er wordt bij ons geen pushtoken bewaard tenzij je meldingen hebt aangezet.
- **Een gastaccount en een apparaat zonder account krijgen geen pushes**, want een push heeft een
  account nodig waaraan we kunnen afleveren en een token dat je ervoor koos te geven.

## Waar dit alles fysiek staat

Cloud Firestore, onze Cloud Functions en de Cloud KMS-sleutel die de geheimen hierboven
beschermt, worden gehost in de **Europese Unie** — de database in Googles `eur3`-multiregio, de
functions en de sleutelring in `europe-west1`.

**Firebase Authentication draait in de Verenigde Staten.** Als je inlogt, worden je gebruikers-id en,
tenzij je gast bent, je e-mailadres en naam daar verwerkt. Firebase Cloud Messaging, dat pushmeldingen
bezorgt, kan gegevens verwerken overal waar Google faciliteiten heeft. Resend, dat onze e-mail
bezorgt, bewaart zijn gegevens in de Verenigde Staten. Cloudflare en GitHub werken met servers over de
hele wereld.

Deze doorgiften berusten op het **EU-US Data Privacy Framework** waar het bedrijf gecertificeerd is, en
anders op de **standaardcontractbepalingen** van de Europese Commissie in de
gegevensverwerkingsvoorwaarden van dat bedrijf. Schrijf ons als je wilt weten waar je ze kunt lezen.

Google treedt op als onze verwerker onder de
[privacy- en beveiligingsvoorwaarden van Firebase](https://firebase.google.com/support/privacy) en
zijn eigen [privacybeleid](https://policies.google.com/privacy). Zoals elke grote aanbieder kan
Google infrastructuur buiten de EU inschakelen voor ondersteuning en beveiliging; dat wordt door
die voorwaarden geregeld, niet door ons. Pushmeldingen reizen, zodra ze zijn overhandigd aan
Firebase Cloud Messaging en de pushdienst van je browser of telefoon, over de infrastructuur van die
bedrijven om je apparaat te bereiken.

## Stripe

Als een fan met kaart betaalt, staat hij op de afrekenpagina van **Stripe**, niet op de onze. Stripe
verzamelt en verwerkt zijn betaalgegevens als zelfstandige verwerkingsverantwoordelijke onder het
[privacybeleid van Stripe](https://stripe.com/privacy). Wij zien nooit kaartnummers.

De app behandelt ook betalingen die via een kaartlezer op hetzelfde Stripe-account binnenkomen als
fooien, dus die betalingen verschijnen, zonder naam, in de geschiedenis van de artiest.

Hoe je fooien je bereiken, hangt af van de modus:

- **Zonder account** leest de app van de artiest zijn eigen fooien uit Stripe met de eigen beperkte
  sleutel van de artiest — rechtstreeks van het apparaat naar `api.stripe.com`. **Er staat geen
  live.tips-server in dat pad.**
- **Als je bent ingelogd met Apple of Google**, meldt Stripe betalingen aan onze server, en
  slaan wij de fooien op in de eigen Firestore-geschiedenis van die artiest. Een apparaat dat
  de sleutel heeft, leest ook zelf fooien uit Stripe, tijdens een set en om eerdere in te
  halen, en stuurt ze naar onze server, die elke fooi één keer opslaat. **In deze modus staat
  er een live.tips-server in het pad** — voor de fooigegevens, nooit voor het geld. De naam en
  het bericht van een fan, als hij die achterliet, reizen met de fooi mee naar de eigen
  geschiedenis van die artiest en stoppen daar. Bij elke fooi bewaren we Stripes referentie van
  de betaling.
- **Als gast** leest het apparaat de fooien rechtstreeks uit Stripe en slaat het ze op in de
  eigen Firestore-geschiedenis van de gast.
- **Zolang we nog een eerdere sleutel bewaren**, leest de app fooien uit Stripe via onze
  server.

## Het relay — alleen als Revolut, MobilePay of Monzo aanstaan

Opzetten met alleen Stripe en zonder account raken dit nooit aan.

Revolut, MobilePay en Monzo bieden een app geen enkele manier om te bevestigen dat een betaling heeft plaatsgevonden,
dus die fooien lopen via een klein open-source relay dat we draaien op **Firebase** — Cloud
Functions en Firestore in `europe-west1`, met de fooienpagina voor de fan geserveerd vanaf
**`tip.live.tips/t/<id>`**. Het raakt nooit geld aan. Om je apparaat de pagina te laten beheren, maakt
de app in Firebase Authentication een **anoniem gebruikers-id** aan, zonder naam en zonder
e-mailadres. Hier staat alles wat het relay verwerkt.

### Wat de artiest opslaat

Het aanmaken van een fooienpagina slaat de **weergavenaam van de artiest, zijn openbare bericht, zijn
valuta en de betaalgegevens die hij heeft gekozen om te publiceren** op (zijn Stripe-betaallink,
Revolut-gebruikersnaam, MobilePay Box ID, Monzo-gebruikersnaam), en, als verzoeknummers aanstaan,
**zijn openbare nummerlijst en de prijzen per nummer**. Dat is allemaal informatie die de artiest
sowieso bewust aan fans publiceert.

- **Bewaartermijn: een fooienpagina zonder account erachter wordt automatisch verwijderd na 90
  dagen inactiviteit.** Een fooienpagina die bij een ingelogd account hoort, leeft zolang de band
  waar hij bij hoort.
- De artiest kan het **onmiddellijk** verwijderen vanuit de app, op elk moment.
- Er wordt hier nooit een e-mailadres, wachtwoord, wettelijke naam of bankgegeven verzameld.
- Het geheim van de pagina wordt **alleen als hash** bewaard. We zouden je het geheim niet kunnen
  vertellen als je erom vroeg; we kunnen er alleen een controleren.

### Wat een fan verstuurt

Het fooienformulier vraagt om een **bedrag**, en optioneel om een **naam** en een **bericht** — en,
voor een verzoeknummer, welk nummer. Dat is het hele formulier. Geen e-mail, geen telefoonnummer,
geen account. Je kunt een fooi geven zonder naam of bericht; er gebeurt niets als je ze weglaat. Beide
kunnen op een scherm voor publiek worden getoond, dus schrijf alsjeblieft niets gevoeligs over jezelf
of iemand anders.

Waar die door de fan geschreven tekst heen gaat, en hoe lang, hangt ervan af of de artiest is
ingelogd:

- **Als er geen account achter de fooienpagina zit**, wordt de fooi weggeschreven naar een
  **afleverwachtrij** — één enkel document dat bestaat om aan het scherm van de artiest te worden
  overhandigd. Zodra het scherm de fooi toont, **verwijdert het apparaat van de artiest dat
  document.** Het verwijderen *is* de ontvangstbevestiging. Is het scherm van de artiest offline —
  telefoon vergrendeld, geen bereik — dan **wacht de fooi ongeveer één uur in die wachtrij**, zodat
  hij niet zomaar verloren gaat, en gaat hij eroverheen op het moment dat het scherm weer verbinding
  maakt. Als niemand opnieuw verbinding maakt, wordt hij **ongezien verwijderd**, volgens een vast
  schema opgeruimd. Voor een artiest zonder account is **die wachtrij de enige plek waar door fans
  geschreven tekst op onze server wordt opgeslagen, en die wordt binnen ongeveer 70 minuten geleegd.**
  Er is één uitzondering: verplaatst de artiest de pagina in die tijd naar een account, dan
  gaan de wachtende fooien naar de geschiedenis van dat account. Daar worden namen en
  berichten na 24 maanden verwijderd.
  Om dubbel tikken te herkennen bewaren we ook een eenrichtingsvingerafdruk van een fooi tot de
  volgende fooi binnenkomt of de pagina wordt verwijderd.
- **Hoort de fooienpagina bij een ingelogd account**, dan is er geen wachtrij. Onze server schrijft
  de fooi **rechtstreeks weg in de eigen geschiedenis van die artiest** onder zijn uid — in de
  sessie van vanavond als er een set loopt, of anders in het eigen archief van de band. Daar blijft
  hij **zolang de band bestaat**, behalve dat **je naam en bericht na 24 maanden worden verwijderd**.
  Kaartfooien worden in dezelfde geschiedenis bewaard. De betaaldienstverlener van de artiest houdt
  zijn eigen registratie bij.
- Je naam en bericht worden ook geplaatst in de **betaalomschrijving** die opent in Revolut,
  MobilePay of Monzo — zo weet de artiest wie er een fooi gaf. Die bedrijven
  verwerken het vervolgens onder hun eigen privacybeleid.
- Het relay houdt **geen fooienboek over artiesten heen** bij. Het kan jou, ons of wie dan ook geen
  lijst tonen van wie aan wie een fooi gaf, over verschillende artiesten heen.

### IP-adressen en misbruikbestrijding

Een open formulier waar iedereen naartoe kan posten heeft enige bescherming tegen bots nodig, dus:

- Je IP-adres wordt naar **Cloudflare Turnstile** gestuurd — een antibotcontrole die op de
  fooienpagina draait — om te verifiëren dat je geen bot bent. Turnstile is een product van
  Cloudflare en wordt gebruikt in plaats van een CAPTCHA die je profileert. Het relay zelf draait op
  Firebase. Zie het [privacybeleid van Cloudflare](https://www.cloudflare.com/privacypolicy/).
- Je IP wordt ook gebruikt om verzoeken te **beperken in aantal** (rate limiting) — een fooi
  plaatsen, een fooienpagina aanmaken, een code voor het toevoegen van een apparaat inwisselen.
  Wat we daarvoor bewaren is een **gezouten cryptografische hash van het IP-adres**, nooit het
  IP-adres zelf, ongeveer **drie uur** lang, en daarna wordt die verwijderd. Het zout is een
  servergeheim: zonder dat weigert de code überhaupt iets op te slaan, in plaats van een hash te
  bewaren die omkeerbaar zou zijn.
- **De operationele logs van Google** leggen de technische details van verzoeken aan het relay vast
  — URL, timing, status — voor een beperkte tijd. Onze code logt geen namen, geen berichten,
  geen geheimen en geen headers; een paar regels bevatten het interne id van een account of een
  apparaat. Google treedt op als onze verwerker.

### Tellers

Het relay telt **hoeveel fooien** een bepaalde fooienpagina heeft doorgegeven, zodat we misbruik kunnen opmerken en
weten of het ding überhaupt wordt gebruikt. Het is een getal. Het bevat geen fangegevens.

## Wie verwerkt wat

| Wie | Wat ze krijgen | Waarom |
| --- | --- | --- |
| **Google (Firebase)** | Accounts, de gesynchroniseerde gegevens van een ingelogde artiest, het versleutelde ondertekeningsgeheim, een Stripe-sleutel die we nog bewaren (versleuteld), een sleutel onderweg tussen twee apparaten (versleuteld, en wij kunnen hem niet openen), de meldingen die Stripe ons stuurt, het relay, pushtokens en aflevering, serverlogs | Het optionele account, het optionele relay, en pushmeldingen |
| **Google Cloud KMS** | De sleutels die een ondertekeningsgeheim of een Stripe-sleutel die we nog bewaren, inpakken (nooit het geheim in leesbare vorm) | Ze onleesbaar houden in rust |
| **Apple** | Je inlog, als je Inloggen met Apple gebruikt, en pushmeldingen op Apple-apparaten | Inloggen en push |
| **Wisselkoersdiensten** (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`) | Het IP-adres van het apparaat dat de koersen van de dag opvraagt | Bedragen in één valuta tonen |
| **Stripe** | De betaalgegevens van de fan, als zelfstandige verwerkingsverantwoordelijke; de verzoeken die de app met de sleutel van de artiest doet, rechtstreeks vanaf het apparaat; en, zolang we nog een eerdere sleutel bewaren, de verzoeken die onze server daarmee doet | Fooien met kaart |
| **Cloudflare** | Het IP-adres en de user-agent van iedereen die deze website laadt; de hierboven beschreven bezoekstatistieken; en het IP-adres van de fan, voor de Turnstile-controle op de fooienpagina. En onze DNS. | De website leveren en beschermen, bezoeken tellen, bots weghouden bij het fooienformulier |
| **Resend** | Het e-mailadres, de naam en de tekst van een bericht dat we aan een ingelogde gebruiker sturen | E-mail versturen vanuit live.tips |
| **GitHub** | Het IP-adres en de user-agent van iedereen die deze website laadt | Het hosten van de website |
| **De pushdienst van je browser / telefoon** (bijv. die van Google voor Chrome) | Een pushtoken en de inhoud van de melding, als je meldingen hebt aangezet | Pushmeldingen afleveren |
| **Revolut / MobilePay / Monzo** | Wat de fan ook doet in hun eigen app, betaalomschrijving inbegrepen | Die betaalmethoden |

We verkopen niets aan niemand, en er staat verder niemand op die lijst.

## Rechtsgrondslag, als je die nodig hebt (AVG)

- Een account draaien waar je om hebt gevraagd, je eigen gegevens naar je eigen apparaten
  synchroniseren, je Stripe-account koppelen, een versleutelde sleutel tussen je apparaten
  doorgeven, een eerdere Stripe-sleutel bewaren tot je overstapt, het relay draaien voor een
  artiest die het heeft aangezet, en een push sturen die je hebt aangezet: **uitvoering van een
  overeenkomst** met de artiest, artikel 6, lid 1, onder b.
- Voor de fooien van fans, en voor de andere betalingen die we op het Stripe-account van een
  artiest zien, beslist de artiest en handelen wij voor de artiest. De rechtsgrondslag is
  daarom die van de artiest: normaal gesproken het **gerechtvaardigd belang**, artikel 6, lid
  1, onder f, om de fooien die hij ontvangt te zien en vast te leggen en om ze tussen zijn
  betalingen te vinden. Naam en bericht zijn optioneel, en je kunt bezwaar maken. Van
  betalingen die geen fooien zijn, slaan we niets op.
- Rate limiting, Turnstile, quota op gehashte IP-adressen en het intrekken van apparaten:
  **gerechtvaardigd belang**, artikel 6, lid 1, onder f, om te voorkomen dat een gratis, open dienst
  wordt gesloopt door bots en fraude, en om de accounts van artiesten veilig te houden.
- Serverlogs: **gerechtvaardigd belang** bij het uitvoeren en beveiligen van de dienst.
- Bezoekstatistieken, en af en toe een e-mail over de dienst zelf: **gerechtvaardigd belang** om te
  weten of het project wordt gebruikt en om de gebruikers te vertellen wat hen raakt. Je kunt tegen
  allebei op elk moment bezwaar maken.

Je bent niet verplicht ons gegevens te geven. Zonder account kunnen we simpelweg geen
synchronisatie bieden, en zonder een Stripe-sleutel op een van je apparaten kan de app geen
kaartfooien koppelen. We nemen geen geautomatiseerde besluiten over jou die rechtsgevolgen
hebben of je op vergelijkbare wijze aanmerkelijk treffen.

## Dingen verwijderen

Dit telt zwaarder dan welke belofte we er ook over zouden kunnen doen, dus hier staat precies wat
er vandaag bestaat.

- **Je Stripe-sleutel**: uitloggen verwijdert hem van dat apparaat. Stripe loskoppelen in de
  app verwijdert hem van het apparaat waarop je dat doet; je andere apparaten houden hun kopie
  tot je die daar verwijdert of uitlogt. Alleen de sleutel in Stripe verwijderen maakt er
  overal een einde aan.
- **De webhook**: als je Stripe loskoppelt, een band verwijdert of je account verwijdert op een
  apparaat dat de sleutel heeft, haalt de app de webhook weg uit je Stripe-account. Zolang we
  nog een eerdere sleutel bewaren, doet onze server dit in plaats daarvan. Zonder sleutel kan
  geen van beide dat, en de app vertelt je wat er in Stripe overblijft en door jou moet worden
  verwijderd. Onze kant verwijderen we hoe dan ook, en we weigeren alles wat Stripe nog stuurt.
- **Geen account**: verwijder je profielen in de app en verwijder daarna de app. Had je een
  fooienpagina, verwijder die dan eerst; anders wordt die na 90 dagen inactiviteit verwijderd.
- **Een band**: een band verwijderen in de app wist de cloudgegevens van die band — zijn
  instellingen, zijn ondertekeningsgeheim, een Stripe-sleutel die we nog bewaren, zijn sessies,
  zijn fooiengeschiedenis, zijn fooienpagina en zijn items in de belfeed — samen met de kopie
  op het apparaat. Dit is kort nadat je hem verwijdert afgerond.
- **Een fooienpagina**: verwijder of vernieuw hem in de app en hij wordt meteen van het relay
  geveegd, inclusief eventuele wachtende fooien.
- **Pushmeldingen**: zet ze uit op een apparaat en het pushtoken ervan wordt verwijderd. De belfeed
  wordt gewist met de band of het account.
- **Een apparaat**: Instellingen → Beveiliging somt je apparaten op. Je kunt er een intrekken,
  of overal elders uitloggen. Overal elders uitloggen beëindigt de andere sessies; een
  afzonderlijk ingetrokken apparaat wordt uitgelogd zodra het weer online is, en zijn
  Stripe-sleutel wordt dan verwijderd. Een gestolen apparaat kan de sleutel houden, dus
  verwijder die sleutel ook in Stripe.
- **Je hele account**: de app verwijdert het, via de inloginstellingen van je account, samen
  met elke band, fooienpagina, geschiedenis en elk apparaat eronder, de ondertekeningsgeheimen
  en elke Stripe-sleutel die we nog bewaren. Je andere apparaten verlaten het account daarna
  vanzelf en verwijderen de Stripe-sleutels ervan: een apparaat waarop de app open is, kort
  daarna; een apparaat waarop de app gesloten is of dat offline is, zodra je de app daar weer
  opent met verbinding. Kom je de app niet in, schrijf dan naar
  **[contact@live.tips](mailto:contact@live.tips)** en we doen het met de hand.
- **Wat nog even blijft**: technische registraties die nodig zijn om de verwijdering af te
  ronden, om te voorkomen dat je andere apparaten in een verwijderd account schrijven, en om
  herhaalde berichten van Stripe te negeren, een paar dagen lang, en eventuele databaseback-ups
  tot ze verlopen. Producten, prijzen, verzoeknummerlinks en betalingen in het eigen
  Stripe-account van de artiest zijn van de artiest en blijven daar; de artiest kan de links in
  Stripe uitzetten.
- **Ongebruikte accounts**: we verwijderen een account niet automatisch alleen omdat het niet wordt gebruikt.
  Verwijder het zelf, of vraag het ons.

## Als er iets misgaat

Als persoonsgegevens die wij bewaren zo worden blootgesteld dat mensen daardoor risico lopen, melden we
dat binnen 72 uur nadat we ervan hebben gehoord bij de Finse gegevensbeschermingsautoriteit, en
informeren we de betrokken mensen en artiesten zonder onredelijke vertraging.

## Jouw rechten

Je kunt ons vragen om:

- je **een kopie** te geven van wat we over jou bewaren, of het te **corrigeren**;
- het te **verwijderen**;
- het gebruik ervan te **beperken** zolang een kwestie wordt uitgezocht;
- de gegevens die je ons hebt gegeven in een gangbaar formaat over te dragen, zodat je ze **ergens
  anders naartoe kunt meenemen**;
- te stoppen, waar we ons op gerechtvaardigd belang beroepen: je hebt het **recht om bezwaar te
  maken**.

Schrijf naar **[contact@live.tips](mailto:contact@live.tips)**. Het is gratis, en we antwoorden **binnen
één maand**. We kunnen je vragen om iets waaruit blijkt dat de gegevens van jou zijn.

Je kunt ook een klacht indienen bij de gegevensbeschermingsautoriteit van de plaats waar je woont. In
Finland is dat het **Bureau van de Ombudsman voor gegevensbescherming** (Office of the Data Protection
Ombudsman), [tietosuoja.fi](https://tietosuoja.fi/en/), P.O. Box 800, 00531 Helsinki,
tietosuoja@om.fi.

In de praktijk heb je het meeste al zelf in handen: een artiest kan een fooienpagina of een band
op elk moment uit de app verwijderen, niet-afgeleverde fooien van fans op een pagina zonder account
worden binnen ongeveer een uur gewist,
tenzij de pagina eerst naar een account wordt verplaatst, en gebruik je alleen Stripe en log je nooit in, dan hebben wij
je fooien nooit gehad.

## Kinderen

live.tips is niet gericht op kinderen. Een fooienpagina staat open voor iedereen, dus als een kind een
naam of een bericht heeft achtergelaten, schrijf ons dan en we helpen het te verwijderen.

## Wijzigingen

We werken deze pagina bij wanneer de software verandert. Is een wijziging voor jou van belang, dan
meldt de app dat wanneer je hem opent, waar mogelijk voordat de wijziging ingaat. We sturen daarover
geen afzonderlijke e-mails, tenzij de wet ons daartoe verplicht. Omdat het hele project open
source is, staat **elke eerdere versie van dit beleid in de openbare git-geschiedenis** — je kunt
precies nagaan wat er wanneer is veranderd.

## Taal

Dit beleid wordt voor het gemak gepubliceerd in elke taal die de site ondersteunt. Als een
vertaling en de Engelse versie van elkaar afwijken, is **de Engelse versie het origineel**, maar het
verschil wordt nooit gebruikt om jouw rechten te beperken.
