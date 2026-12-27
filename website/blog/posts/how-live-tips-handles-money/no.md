---
title: Slik håndterer live.tips penger (det gjør det ikke)
description: Det finnes ingen live.tips-saldo, ingen utbetalingsplan og ingen andel. Her er arkitekturen som gjør de tre påstandene kjedelige i stedet for modige.
slug: slik-handterer-live-tips-penger
---

Enhver tipskrukke kan skrive «0 % gebyr» på landingssiden sin. Det interessante
spørsmålet er hva programvaren måtte gjøre for å *begynne* å ta en andel, og hvor
mye av det du ville kunne se.

For live.tips er svaret: den måtte bygges om. Det er ikke et løfte om intensjonene
våre, det er en beskrivelse av hvor pengene går.

## Penger går aldri gjennom oss

Når et fan trykker på et kortbeløp, opprettes betalingen mot **din** Stripe-konto,
havner i **din** Stripe-saldo og utbetales etter **din** Stripe-plan. Det eneste
gebyret er Stripes eget standard behandlingsgebyr, som Stripe belaster deg direkte,
akkurat som om du hadde integrert Stripe selv.

Det finnes ingen saldo hos oss, fordi ingen penger noen gang når oss. Vi kunne ikke
skumme av en prosentandel uten først å bygge det som holder pengene – og noe slikt
finnes ikke.

Det gjelder enten du logger inn eller ikke. Det å logge inn endrer *data*veien,
ikke pengeveien, og de neste to delene er ærlige om nøyaktig hvordan.

## Nøklene dine, og hvor de ligger

Oppsettet ber om en *begrenset* Stripe-API-nøkkel, ikke en live secret key – dem avviser vi
blankt. Begrenset betyr at nøkkelen bare kan gjøre noen få ting: opprette
betal-hva-du-vil-tipslenken, lese betalingene i kontoen din og, hvis du logger inn med Apple
eller Google, sette opp Stripes rapporter til oss. Den kan ikke lese saldoen din, utløse
utbetalinger, foreta refusjoner eller flytte penger. Den *kan* lese betalingsopplysninger, og
de omfatter det Stripe vet om betaleren, for eksempel et navn eller en e-postadresse. Hvis den
lekket i morgen, kunne noen lage tipslenker i kontoen din og lese de opplysningene til du
tilbakekalte nøkkelen. Det er verdt å beskytte.

**Nøkkelen du kobler til, blir på dine egne enheter, enten du er innlogget eller ikke.** Den
ligger i enhetens egen nøkkelring, og appen bruker den bare til å snakke med `api.stripe.com`
over TLS. I nettleserversjonen finnes det ingen nøkkelring: nøkkelen ligger i den nettleserens
egen lagring, som er svakere beskyttelse, så bruk den bare på en enhet du stoler på. Så lenge
du bare bruker Stripe og ingen konto, ser ingen live.tips-server nøkkelen din eller tipsene
dine. Appen henter riktignok offentlige valutakurser og laster Googles Firebase-programvare,
men ingen av dem får en nøkkel eller et tips.

**Når du logger inn, blir nøkkelen fortsatt hos deg.** Nettbrettet på scenen får den bare hvis
du legger den der: du limer den inn, eller du skanner en kode og nøkkelen reiser kryptert
mellom de to enhetene dine. Den går gjennom serveren vår på veien, og vi kan ikke åpne den.
Logger du inn med Apple eller Google, får vi i stedet en *signeringshemmelighet* fra Stripe.
Den beviser at en rapport om en betaling virkelig kom fra Stripe, og den åpner ingenting i
kontoen din. Vi oppbevarer den kryptert. Resten sagt rett ut: å logge inn setter en
live.tips-server i veien mellom Stripe og tipshistorikken din. Aldri pengene – dataene.

**Tidligere versjoner gjorde det annerledes.** De flyttet nøkkelen til en innlogget artist til
serveren vår. Hvis du koblet til Stripe på den måten, ligger nøkkelen fortsatt der, kryptert
(en AES-256-nøkkel per hemmelighet, som selv er pakket inn av Google Cloud KMS), og funksjonene
våre bruker den bare til å snakke med Stripe på dine vegne. Den forsvinner når du kobler til en
ny nøkkel i den nåværende appen. Appen kommer til å be deg om det, og den kommer til å vise den
siste dagen; etter den sletter vi nøklene som er igjen.

## Serverne, og hva de ikke kan gjøre

Det er to av dem, og begge er minimale.

**Reléet** finnes fordi Revolut, MobilePay og Monzo ikke kan styres fra en nettleser
slik Stripe kan. Det brukes selv om du ikke har noen konto. Å slå dem på aktiverer en
håndfull Firebase-funksjoner som serverer tipssiden din på `tip.live.tips`. Det lagrer
den offentlige tipsside-profilen din – visningsnavnet og betalings-håndtakene du valgte
å publisere – og, for en side uten konto bak seg, fører det ingen tipshistorikk: et tips
venter bare til scene-enheten din viser det, og alt ingen kom tilbake etter, feies bort
innen omtrent 70 minutter. Det ser ingen penger og sletter seg selv etter 90 dager uten
aktivitet. Bruker du bare Stripe og aldri logger inn, ser reléet aldri et tips.

**Stripe-delen** finnes bare når du først har logget inn med Apple eller Google. Stripe
rapporterer betalingene på kontoen din til en adresse hos oss, slik at tipsene dine når alle
enhetene dine, også de som kommer mellom sett. Det omfatter betalinger som ikke er tips: vi
leser de rapportene for å skille dem fra hverandre og lagrer ingenting av dem. Betalinger på en
kortleser teller alle som tips. Det er en kopi av en hendelse, ikke en kopi av pengene. Den kan
ikke flytte en eneste krone. (En gjestekonto har ingen slik adresse: enheten dens spør Stripe
selv og lagrer tipsene i kontoen.)

Ingen av serverne kan ta en andel, fordi ingen av dem er i nærheten av pengene. Det
meste hver av dem kan gjøre, er å svikte – og et oppsett med bare Stripe og uten
konto er avhengig av ingen av dem.

## Kontoen du ikke trenger å opprette

Appen starter fortsatt opp i en profil som bare finnes på enheten, slik den alltid
har vært: tipskrukka di, nøkkelen din og tipshistorikken din ligger på enheten. (Slår du
på Revolut, MobilePay eller Monzo, holder reléet ovenfor også tipssiden din.) Det er
ingenting å registrere seg for.

Å logge inn – med Apple, med Google eller som gjest – er nå mulig, og det finnes av én grunn:
en enhet nummer to. Skal nettbrettet på scenen og telefonen i lomma vise den samme kvelden, må
noe sitte mellom dem, og det noe er Firestore, Googles database. Bandene, innstillingene og
tipshistorikken din – inkludert navnene og hilsenene fra fansen – ligger der. Stripe-nøkkelen
du kobler til, gjør det ikke. Ingen annen bruker kan lese din krok av den. Som driftsansvarlig
kan vi det rent teknisk, og vi bruker den tilgangen bare til å drive, sikre og reparere
tjenesten. Navn og hilsener fjernes etter 24 måneder. Selve innloggingen, Firebase
Authentication, behandles i USA.

Det er en reell endring i personvernhistorien, og den fortjener å bli sagt rett ut
heller enn å bli oppdaget: uten konto og med bare Stripe ser ingen live.tips-server et
tips; med en konto lagrer vår server dem. [Personvernerklæringen](/no/privacy/) har hele
listen. Det er prisen for enhet nummer to, og det er din å betale eller avslå. Det den
aldri rører, er pengene – en konto flytter dataene dine, ikke saldoen din, og det tas
fortsatt ingen andel.

## Hvorfor du ikke bør ta oss på ordet

Alt det ovenstående kan etterprøves. Kodebasen er MIT-lisensiert og offentlig, og
nettstedet er et statisk bygg som GitHub Actions ruller ut til GitHub Pages – ingen
skjult infrastruktur, ingenting som kompileres bak en dør. Åpne nettverksfanen
under et demotips og les forespørslene.

Det er det egentlige produktløftet. Ikke at du skal stole på oss, men at du kan
sjekke.
