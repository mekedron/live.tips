---
title: Privacybeleid
description: live.tips plaatst zelf geen cookies, heeft geen advertenties en geen tracking over websites heen, alleen eenvoudige bezoekstatistieken zonder cookies, en werkt helemaal zonder account. Kies je er toch voor om in te loggen, dan staat hier precies wat er wordt bewaard, waar, door wie, en hoe lang.
updated: 2026-12-23
updated_label: Laatst bijgewerkt op 23 december 2026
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
  live.tips-server.** Log je in,
  dan verandert dat: je Stripe-sleutel verhuist naar onze server en je fooien lopen via ons,
  zodat we ze op je andere apparaten kunnen zetten. Dat is de eerlijke prijs van inloggen, en het
  staat hieronder volledig uiteengezet.
- **Pushmeldingen zijn nieuw, optioneel, en alleen voor ingelogde accounts.** Er wordt niets gepusht
  naar een apparaat dat ze nooit heeft aangezet, en een apparaat zonder account krijgt er nooit een.
- De servers die we draaien staan op Firebase van Google. Ze bestaan als een artiest Revolut,
  MobilePay of Monzo aanzet — of als hij inlogt. Het inloggen zelf (Firebase Authentication) wordt
  verwerkt in de **Verenigde Staten**.

## Wie waarvoor verantwoordelijk is

- **Wij zijn de verwerkingsverantwoordelijke** (degene die beslist waarom en hoe gegevens worden
  gebruikt) voor accounts en apparaten, voor beveiliging en misbruikbestrijding, voor
  bezoekstatistieken en voor e-mails over de dienst.
- **De artiest is de verwerkingsverantwoordelijke voor de fooien van zijn fans**: de namen, berichten,
  bedragen en verzoeknummers. Wij verwerken die voor de artiest, als zijn verwerker, onder onze
  [Verwerkersovereenkomst](/nl/dpa/). Ben je een fan, dan kun je contact opnemen met de artiest of met
  ons; wat de artiest aangaat geven we door, en we helpen hem met het antwoord.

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
- **Een gastaccount** — een anoniem account zonder e-mailadres en zonder naam. Het synchroniseert en
  het kan worden ingetrokken, maar er is niets om het mee terug te halen als je je apparaat
  kwijtraakt. Het is een uid en niets meer. Je Stripe-sleutel wordt op dezelfde manier bewaard als
  bij elk ander account, maar een gastaccount krijgt geen pushmeldingen.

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
| Je **bands** — namen, instellingen voor de fooienpot en de betaalmethoden, postertekst, doelen, en je **lijst met verzoeknummers** | zodat een band bestaat op elk apparaat waarop je inlogt |
| **App-instellingen**, inclusief je meldingsvoorkeuren | zodat een apparaat dat je toevoegt al is ingesteld |
| **Sessieregistraties en fooiengeschiedenis** — inclusief **de namen en de berichten die fans aan hun fooien hangen**, en elk **nummer dat een fan aanvroeg** | omdat die geschiedenis precies is wat je op dat andere apparaat wilde zien |
| De **live sessie** die op dit moment loopt | zodat een tweede scherm kan aanhaken bij de set van vanavond |
| Je **apparaten** — de naam die elk zichzelf geeft ("Nikita's iPhone"), het platform en het model, de interfacetaal, wanneer het voor het eerst en het laatst is gezien, en (als je meldingen hebt aangezet) een **pushtoken** | zodat Instellingen → Beveiliging ze kan opsommen, zodat een melding het juiste apparaat in de juiste taal bereikt, en jij er een kunt intrekken |
| Een klein **profieldocument** — de accountnaam die je koos, welke aanbieder je gebruikte, welke versie van de voorwaarden je hebt aanvaard, in welke taal en wanneer, en wanneer de app je voor het eerst een wijziging ervan liet zien | zodat de accountwisselaar het kan labelen, en zodat we weten welke voorwaarden voor jou gelden |
| Een **belfeed** — een begrensde lijst van recente fooien en verzoeknummers die binnenkwamen terwijl er geen set liep | zodat je kunt bijlezen wat je hebt gemist |

En nu het belangrijke deel, ronduit: **zonder account en met alleen Stripe bereiken de naam en het
bericht van een fan nooit onze server. Met een account worden ze bewaard op Googles servers onder
de uid van de artiest, als onderdeel van de eigen gesynchroniseerde geschiedenis van die artiest**,
en — zoals de volgende twee secties uitleggen — **is het nu onze server die ze daar wegschrijft.**
Geen enkel ander account kan ze lezen, en er wordt niets uit afgeleid. Als beheerder hebben we
technische toegang tot de database, en we gebruiken die alleen om de dienst te laten draaien, te
beveiligen en te repareren. De namen en berichten worden na **24 maanden** verwijderd; de bedragen
blijven zolang de band bestaat.

Uitloggen zet het apparaat terug in de lokale modus. Het verwijdert de gegevens van het account
niet — zie *Dingen verwijderen*, hieronder.

#### Je Stripe-sleutel verhuist naar onze server als je inlogt

Dit is de grootste verandering, en de meest lezenswaardige.

**Zonder account verlaat je beperkte Stripe-sleutel nooit je apparaat.** Dat is Modus één, en die
is onveranderd.

**Als je inlogt, verlaat hij het apparaat wél — naar ons.** De sleutel wordt versleuteld (een
AES-256-sleutel per geheim, die zelf door Google Cloud KMS wordt ingepakt) en bewaard op onze
server, waar **geen enkel account hem kan teruglezen, zelfs het jouwe niet**. Onze Cloud Functions
kunnen hem ontsleutelen: zo praten ze namens jou met Stripe, en dat is het enige waarvoor ze hem
gebruiken. Hij wordt nooit meer aan een apparaat gegeven.

Omdat de sleutel nu bij ons woont, **bereikt je app Stripe via onze server**, met een smalle, vaste
lijst met bewerkingen: het aanmaken van je fooienlink, het aanmaken van een verzoeknummerlink, en
het lezen van je eigen fooien. Tijdens een set gaan fooien via onze server op weg naar je scherm en
worden ze bewaard in de geschiedenis van je account (zie hieronder). Heeft je sleutel ook de
webhookmachtiging van Stripe, waar wij niet om vragen, dan registreren we een webhook op je
Stripe-account, en meldt Stripe ons elke fooi rechtstreeks, ook tussen sets door.

Dus, zonder eufemisme gezegd: **voor een ingelogd account staat er nu een live.tips-server in het
pad tussen Stripe en je geschiedenis.** We raken het geld nog steeds nooit aan — een kaartfooi wordt
aangemaakt op je Stripe-account, komt terecht in je Stripe-saldo en wordt uitbetaald volgens je
Stripe-schema, precies zoals voorheen. Wat veranderde is het *gegevens*pad, niet het *geld*pad. Log
je nooit in, dan geldt niets hiervan en praat de app nog steeds rechtstreeks met `api.stripe.com` en
met niemand anders.

#### Een apparaat toevoegen met een QR-code

Om een apparaat toe te voegen toon je een QR-code op een apparaat dat al is ingelogd. De code is
willekeurig, **eenmalig te gebruiken, en verloopt na twee minuten**, en het nieuwe apparaat krijgt
niets tot je op het oude op *bevestigen* tikt. Zolang die handdruk openstaat bewaren we de code,
de naam die het nieuwe apparaat zichzelf gaf, en het platform — en de registratie wordt verwijderd
zodra hij verloopt. Een gefotografeerde QR-code is waardeloos zonder jouw bevestigende tik.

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

Cloud Firestore, onze Cloud Functions en de Cloud KMS-sleutel die je Stripe-geheim inpakt, worden
gehost in de **Europese Unie** — de database in Googles `eur3`-multiregio, de functions en de
sleutelring in `europe-west1`.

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
- **Als je bent ingelogd**, woont de sleutel op onze server (versleuteld, zoals hierboven), en leest
  de app de fooien via die server. Als de sleutel webhooks toestaat, meldt Stripe elke fooi ook
  rechtstreeks aan ons. De fooien worden bewaard in de eigen Firestore-geschiedenis van die artiest.
  **In deze modus staat er wél een live.tips-server in het pad** — voor de fooigegevens, nooit voor
  het geld. De naam en het bericht van een fan, als hij die achterliet, reizen met de fooi mee naar
  de eigen geschiedenis van die artiest en stoppen daar.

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
| **Google (Firebase)** | Accounts, de gesynchroniseerde gegevens van een ingelogde artiest, de versleutelde Stripe-sleutel, het relay, pushtokens en aflevering, serverlogs | Het optionele account, het optionele relay, en pushmeldingen |
| **Google Cloud KMS** | De sleutel die het Stripe-geheim van een ingelogde artiest inpakt (nooit het geheim in leesbare vorm) | Het opgeslagen Stripe-geheim onleesbaar houden in rust |
| **Apple** | Je inlog, als je Inloggen met Apple gebruikt, en pushmeldingen op Apple-apparaten | Inloggen en push |
| **Wisselkoersdiensten** (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`) | Het IP-adres van het apparaat dat de koersen van de dag opvraagt | Bedragen in één valuta tonen |
| **Stripe** | De betaalgegevens van de fan, als zelfstandige verwerkingsverantwoordelijke; en, voor een ingelogde artiest, de verzoeken die onze server met zijn sleutel doet en eventuele fooigebeurtenissen die naar onze webhook worden gestuurd | Fooien met kaart |
| **Cloudflare** | Het IP-adres en de user-agent van iedereen die deze website laadt; de hierboven beschreven bezoekstatistieken; en het IP-adres van de fan, voor de Turnstile-controle op de fooienpagina. En onze DNS. | De website leveren en beschermen, bezoeken tellen, bots weghouden bij het fooienformulier |
| **Resend** | Het e-mailadres, de naam en de tekst van een bericht dat we aan een ingelogde gebruiker sturen | E-mail versturen vanuit live.tips |
| **GitHub** | Het IP-adres en de user-agent van iedereen die deze website laadt | Het hosten van de website |
| **De pushdienst van je browser / telefoon** (bijv. die van Google voor Chrome) | Een pushtoken en de inhoud van de melding, als je meldingen hebt aangezet | Pushmeldingen afleveren |
| **Revolut / MobilePay / Monzo** | Wat de fan ook doet in hun eigen app, betaalomschrijving inbegrepen | Die betaalmethoden |

We verkopen niets aan niemand, en er staat verder niemand op die lijst.

## Rechtsgrondslag, als je die nodig hebt (AVG)

- Een account draaien waar je om hebt gevraagd, je eigen gegevens naar je eigen apparaten
  synchroniseren, je Stripe-sleutel bewaren, het relay draaien voor een artiest die het heeft
  aangezet, en een push sturen die je hebt aangezet: **uitvoering van een overeenkomst** met de
  artiest, artikel 6, lid 1, onder b.
- De fooi van een fan op het scherm van de artiest tonen en in de geschiedenis van de artiest bewaren:
  **gerechtvaardigd belang**, artikel 6, lid 1, onder f. Het is het belang van de artiest om de fooien
  die hij ontvangt te zien en vast te leggen. Naam en bericht zijn optioneel, en je kunt bezwaar maken.
- Rate limiting, Turnstile, quota op gehashte IP-adressen en het intrekken van apparaten:
  **gerechtvaardigd belang**, artikel 6, lid 1, onder f, om te voorkomen dat een gratis, open dienst
  wordt gesloopt door bots en fraude, en om de accounts van artiesten veilig te houden.
- Serverlogs: **gerechtvaardigd belang** bij het uitvoeren en beveiligen van de dienst.
- Bezoekstatistieken, en af en toe een e-mail over de dienst zelf: **gerechtvaardigd belang** om te
  weten of het project wordt gebruikt en om de gebruikers te vertellen wat hen raakt. Je kunt tegen
  allebei op elk moment bezwaar maken.

Je bent niet verplicht ons gegevens te geven. Zonder account kunnen we simpelweg geen synchronisatie
bieden, en zonder je Stripe-sleutel kunnen we geen kaartfooien tonen. We nemen geen geautomatiseerde
besluiten over jou die rechtsgevolgen hebben of je op vergelijkbare wijze aanmerkelijk treffen.

## Dingen verwijderen

Dit telt zwaarder dan welke belofte we er ook over zouden kunnen doen, dus hier staat precies wat
er vandaag bestaat.

- **Geen account**: verwijder je profielen in de app en verwijder daarna de app. Had je een
  fooienpagina, verwijder die dan eerst; anders wordt die na 90 dagen inactiviteit verwijderd.
- **Een band**: een band verwijderen in de app wist de cloudgegevens van die band — zijn
  instellingen, zijn sleutels, zijn sessies, zijn fooiengeschiedenis, zijn fooienpagina en zijn items
  in de belfeed — samen met de kopie op het apparaat. Dit is kort nadat je hem verwijdert afgerond.
- **Een fooienpagina**: verwijder of vernieuw hem in de app en hij wordt meteen van het relay
  geveegd, inclusief eventuele wachtende fooien.
- **Pushmeldingen**: zet ze uit op een apparaat en het pushtoken ervan wordt verwijderd. De belfeed
  wordt gewist met de band of het account.
- **Een apparaat**: Instellingen → Beveiliging somt je apparaten op. Je kunt er een intrekken, of
  overal elders uitloggen. Overal elders uitloggen beëindigt de andere sessies; een afzonderlijk
  ingetrokken apparaat wordt uitgelogd zodra het weer online is.
- **Je hele account**: de app verwijdert het, via de inloginstellingen van je account, samen met
  elke band, fooienpagina, geschiedenis en elk apparaat eronder, de Stripe-sleutel die we bewaren en
  elke webhook die we hebben toegevoegd. Kom je de app niet in, schrijf dan naar
  **[contact@live.tips](mailto:contact@live.tips)** en we doen het met de hand.
- **Wat nog even blijft**: technische registraties die nodig zijn om de verwijdering af te ronden en om
  herhaalde berichten van Stripe te negeren, een paar dagen lang, en eventuele databaseback-ups tot ze
  verlopen. Producten, prijzen, verzoeknummerlinks en betalingen in het eigen Stripe-account van de
  artiest zijn van de artiest en blijven daar; de artiest kan de links in Stripe uitzetten.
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
worden binnen ongeveer een uur gewist, en gebruik je alleen Stripe en log je nooit in, dan hebben wij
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
