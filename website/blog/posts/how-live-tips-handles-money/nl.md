---
title: Hoe live.tips met geld omgaat (dat doet het niet)
description: Er is geen live.tips-saldo, geen uitbetalingsschema en geen commissie. Dit is de architectuur die die drie beweringen saai maakt in plaats van dapper.
slug: hoe-live-tips-met-geld-omgaat
---

Elke fooienpot kan „0% commissie" op zijn landingspagina zetten. De interessante
vraag is wat de software zou moeten doen om te *beginnen* met een deel af te romen,
en hoeveel je daarvan zou kunnen zien.

Bij live.tips is het antwoord: het zou opnieuw gebouwd moeten worden. Dat is geen
belofte over onze bedoelingen, het is een beschrijving van waar het geld heen gaat.

## Geld komt nooit langs ons

Wanneer een fan op een kaartbedrag tikt, wordt de betaling aangemaakt op **jouw**
Stripe-account, komt terecht in **jouw** Stripe-saldo en wordt uitbetaald volgens
**jouw** Stripe-schema. De enige kosten zijn Stripes eigen standaard
verwerkingskosten, die Stripe je rechtstreeks in rekening brengt, precies zoals het
zou gebeuren als je Stripe zelf had geïntegreerd.

Aan onze kant is er geen saldo, omdat er nooit geld bij ons aankomt. We zouden geen
percentage kunnen afromen zonder eerst datgene te bouwen wat het geld vasthoudt — en
dat bestaat niet.

Dat geldt of je nu inlogt of niet. Wat inloggen verandert is het *gegevens*pad, niet
het geldpad, en de volgende twee secties zijn eerlijk over precies hoe.

## Je sleutels, en waar ze wonen

Bij het instellen wordt om een *beperkte* Stripe-API-sleutel gevraagd, niet om een
live secret key – die weigeren we ronduit. Beperkt betekent dat de sleutel twee
dingen kan: de betaal-wat-je-wilt-fooienlink aanmaken en de betalingen in je account
lezen. Hij kan je saldo niet lezen, geen uitbetalingen starten, geen
terugbetalingen doen en geen geld verplaatsen. Hij *kan* wel betaalgegevens lezen, en
daarin staat wat Stripe over de betaler weet, zoals een naam of een e-mailadres. Als hij
morgen zou uitlekken, zou iemand fooienlinks in je account kunnen aanmaken en die gegevens
kunnen lezen tot je de sleutel intrekt. Dat is het beschermen waard.

**Zonder account bereikt die sleutel ons nooit.** Hij zit in de sleutelbos
van je eigen apparaat en wordt uitsluitend via TLS naar `api.stripe.com` gestuurd.
In de browserversie is er geen sleutelbos: de sleutel staat in de eigen opslag van die
browser, en dat is zwakkere bescherming, dus gebruik die alleen op een apparaat dat je
vertrouwt. Zolang je alleen Stripe gebruikt, ziet geen live.tips-server je sleutel of je
fooien. De app haalt wel openbare wisselkoersen op en laadt de Firebase-software van
Google, en geen van beide krijgt een sleutel of een fooi.

**Als je inlogt, verhuist de sleutel naar ons** – want een sleutel die alleen op één
telefoon bestaat, kan de tablet op het podium niet ook bedienen. We versleutelen hem
(een AES-256-sleutel per geheim, die zelf door Google Cloud KMS wordt ingepakt) en
bewaren hem op een plek waar geen enkel account hem kan teruglezen, zelfs het jouwe
niet, en waar een blik op de database alleen versleutelde tekst laat zien. Onze
functions kunnen hem ontsleutelen, omdat ze hem gebruiken om namens jou met Stripe te
praten. Dat is het enige waarvoor ze hem gebruiken, en hij wordt nooit meer aan een
apparaat gegeven. Zeg het ronduit: inloggen zet een live.tips-server in het pad
tussen Stripe en je fooiengeschiedenis. Nooit het geld — de gegevens.

## De servers, en wat ze niet kunnen

Er zijn er twee, en beide zijn minimaal.

**De relay** bestaat omdat Revolut, MobilePay en Monzo zich niet vanuit een browser laten
aansturen zoals Stripe dat kan. Hij wordt ook gebruikt als je geen account hebt. Die methoden
inschakelen zet een handvol Firebase-functies aan
die je fooienpagina op `tip.live.tips` serveren. Hij bewaart je openbare
fooienpaginaprofiel – de weergavenaam en de betaal-handles die je hebt gekozen om te
publiceren – en houdt, voor een pagina zonder account erachter, geen
fooiengeschiedenis bij: een fooi wacht alleen tot je podiumapparaat hem toont, en
alles waar niemand voor terugkwam, wordt binnen ongeveer 70 minuten opgeruimd. Hij ziet geen
geld en verwijdert zichzelf na 90 dagen inactiviteit. Als je alleen Stripe gebruikt en nooit
inlogt, ziet de relay nooit een fooi.

**De Stripe-kant** bestaat pas zodra je inlogt. Omdat je sleutel nu bij ons woont,
vraagt je app een klein stel functies van ons om je fooienlink aan te maken en je
fooien te lezen, uit een vaste lijst met bewerkingen. Als je sleutel webhooks
toestaat, meldt Stripe elke fooi ook rechtstreeks aan ons, zodat ook de fooien tussen
sets door binnenkomen. Het is een kopie van een gebeurtenis, niet een kopie van het
geld. Deze kant kan geen cent verplaatsen, en bedient alleen ooit het ene account
waar hij bij hoort.

Geen van beide servers kan een deel afromen, want geen van beide komt ook maar in de
buurt van het geld. Het meeste wat een van beide kan doen is falen — en een opzet met
alleen Stripe en zonder account is van geen van beide afhankelijk.

## Het account dat je niet hoeft aan te maken

De app start nog steeds op in een profiel dat alleen op je apparaat leeft, precies
zoals het altijd was: je fooienpot, je sleutel en je fooiengeschiedenis staan op
het apparaat. (Zet je Revolut, MobilePay of Monzo aan, dan bewaart de relay van hierboven
ook je fooienpagina.) Er is nergens iets om je voor aan te melden.

Inloggen – met Apple, met Google of als gast – kan nu wel, en dat bestaat om één
reden: een tweede apparaat. Als de tablet op het podium en de telefoon in je zak
dezelfde avond moeten tonen, moet er iets tussen zitten, en dat iets is Firestore, de
database van Google. Je bands, instellingen en fooiengeschiedenis – namen en berichten van
fans inbegrepen – wonen daar, en je Stripe-sleutel ook, versleuteld zoals hierboven. Geen
enkele andere gebruiker kan jouw hoekje ervan lezen. Als beheerder kunnen wij dat technisch
wel, en we gebruiken die toegang alleen om de dienst te laten draaien, te beveiligen en te
repareren. Namen en berichten worden na 24 maanden verwijderd. Het inloggen zelf, Firebase
Authentication, wordt verwerkt in de Verenigde Staten.

Dat is een echte verandering in het privacyverhaal, en die verdient het om ronduit
gezegd te worden in plaats van ontdekt: zonder account en met alleen Stripe ziet geen
live.tips-server een fooi; met een account bewaart de onze ze. De volledige lijst staat in
het [Privacybeleid](/nl/privacy/). Dat is de prijs van het tweede apparaat, en
het is aan jou om die te betalen of te weigeren. Wat het nooit raakt, is het geld –
een account verplaatst je gegevens, niet je saldo, en er wordt nog altijd geen deel
afgeroomd.

## Waarom je ons niet zomaar op ons woord moet geloven

Dit alles is te controleren. De codebase is MIT-gelicentieerd en openbaar, en de
site is een statische build die GitHub Actions naar GitHub Pages uitrolt – geen
verborgen infrastructuur, niets dat achter een deur gecompileerd wordt. Open het
netwerktabblad tijdens een demofooi en lees de requests.

Dat is de eigenlijke productbelofte. Niet dat je ons moet vertrouwen, maar dat je het
kunt controleren.
