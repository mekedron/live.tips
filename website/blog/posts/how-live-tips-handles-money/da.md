---
title: Sådan håndterer live.tips penge (det gør det ikke)
description: Der er ingen live.tips-saldo, ingen udbetalingsplan og ingen andel. Her er arkitekturen, der gør de tre påstande kedelige i stedet for modige.
slug: sadan-handterer-live-tips-penge
---

Enhver drikkepengekrukke kan skrive „0 % gebyr" på sin landingsside. Det
interessante spørgsmål er, hvad softwaren skulle gøre for at *begynde* at tage en
andel, og hvor meget af det du ville kunne se.

For live.tips er svaret: den skulle bygges om. Det er ikke et løfte om vores
hensigter, det er en beskrivelse af, hvor pengene går hen.

## Penge passerer aldrig gennem os

Når et fan trykker på et kortbeløb, oprettes betalingen på **din** Stripe-konto,
lander i **din** Stripe-saldo og udbetales efter **din** Stripe-plan. Det eneste
gebyr er Stripes eget standardgebyr for behandling, som Stripe opkræver dig direkte,
præcis som hvis du selv havde integreret Stripe.

Der er ingen saldo hos os, fordi der aldrig når penge frem til os. Vi kunne ikke
skumme en procentdel af uden først at bygge det, der holder pengene – og det findes
ikke.

Det gælder, uanset om du logger ind eller ej. Det, som det at logge ind ændrer, er
*data*-vejen, ikke penge-vejen, og de næste to afsnit er ærlige om præcis hvordan.

## Dine nøgler, og hvor de bor

Opsætningen beder om en *begrænset* Stripe-API-nøgle, ikke en live secret key – dem afviser vi
blankt. Begrænset betyder, at nøglen kun kan nogle få ting: oprette
betal-hvad-du-vil-drikkepengelinket, læse betalingerne på din konto og, hvis du logger ind med
Apple eller Google, sætte Stripes meldinger til os op. Den kan ikke læse din saldo, udløse
udbetalinger, foretage refusioner eller flytte penge. Den *kan* læse betalingsdata, og de
omfatter det, Stripe ved om betaleren, såsom et navn eller en e-mailadresse. Hvis den lækkede i
morgen, kunne nogen oprette drikkepengelinks på din konto og læse de data, indtil du
tilbagekaldte nøglen. Det er værd at beskytte.

**Den nøgle, du forbinder, bliver på dine egne enheder, uanset om du er logget ind eller ej.**
Den sidder i enhedens egen nøglering, og appen bruger den kun til at tale med `api.stripe.com`
over TLS. I browserversionen er der ingen nøglering: nøglen ligger i den browsers egen lagring,
som er en svagere beskyttelse, så brug den kun på en enhed, du stoler på. Så længe du kun
bruger Stripe og ingen konto, ser ingen live.tips-server din nøgle eller dine drikkepenge.
Appen henter ganske vist offentlige valutakurser og indlæser Googles Firebase-software, og
ingen af dem får en nøgle eller drikkepenge.

**Når du logger ind, bliver nøglen stadig hos dig.** Tabletten på scenen får den kun, hvis du
lægger den der: du indsætter den, eller du scanner en kode, og nøglen rejser krypteret mellem
dine to enheder. Den passerer gennem vores server undervejs, og vi kan ikke åbne den. Logger du
ind med Apple eller Google, får vi i stedet en *signeringshemmelighed* fra Stripe. Den beviser,
at en melding om en betaling virkelig kom fra Stripe, og den åbner intet på din konto. Vi
opbevarer den krypteret. Sig resten ligeud: at logge ind sætter en live.tips-server i vejen
mellem Stripe og din drikkepengehistorik. Aldrig pengene – dataene.

**Tidligere versioner gjorde det anderledes.** De flyttede en indlogget kunstners nøgle til
vores server. Har du forbundet Stripe på den måde, ligger nøglen der stadig, krypteret (en
AES-256-nøgle pr. hemmelighed, som selv er pakket ind af Google Cloud KMS), og vores funktioner
bruger den kun til at tale med Stripe på dine vegne. Den forsvinder, når du forbinder en ny
nøgle i den nuværende app. Appen vil bede dig om det, og den vil vise den dag, hvorefter vi
sletter de nøgler, der er tilbage.

## Serverne, og hvad de ikke kan

Der er to, og begge er minimale.

**Relæet** findes, fordi Revolut, MobilePay og Monzo ikke kan styres fra en browser på
samme måde som Stripe. Det bruges, også selvom du ikke har en konto. At slå de
metoder til aktiverer en håndfuld Firebase-funktioner, der
serverer din drikkepengeside på `tip.live.tips`. Det gemmer din offentlige
drikkepengesideprofil – visningsnavnet og de betalings-handles, du valgte at
offentliggøre – og fører, for en side uden en konto bag sig, ingen
drikkepengehistorik: drikkepenge venter kun, indtil din sceneenhed viser dem, og
alt, som ingen kom tilbage efter, fejes væk inden for cirka 70 minutter. Det ser ingen
penge og sletter sig selv efter 90 dages inaktivitet. Bruger du kun Stripe og logger
aldrig ind, ser relæet aldrig drikkepenge.

**Stripe-delen** findes først, når du logger ind med Apple eller Google. Stripe melder
betalingerne på din konto til en adresse hos os, så dine drikkepenge når alle dine enheder,
også dem mellem sæt. Det omfatter betalinger, der ikke er drikkepenge: vi læser de meldinger
for at skelne dem fra hinanden og gemmer intet af sådanne betalinger. Betalinger på en
kortlæser tæller alle som drikkepenge. Det er en kopi af en hændelse, ikke en kopi af pengene.
Denne del kan ikke flytte en øre. (En gæstekonto har ingen sådan adresse: dens enhed spørger
selv Stripe og gemmer drikkepengene på kontoen.)

Ingen af de to servere kan tage en andel, fordi ingen af dem er i nærheden af
pengene. Det mest, nogen af dem kan gøre, er at fejle – og en opsætning med kun
Stripe og uden konto er afhængig af ingen af dem.

## Kontoen, du ikke behøver at oprette

Appen starter stadig op i en enhedslokal profil, hvilket er, hvad den altid har
været: din drikkepengekrukke, din nøgle og din drikkepengehistorik lever på enheden.
(Slår du Revolut, MobilePay eller Monzo til, holder relæet ovenfor også din
drikkepengeside.) Der er ikke noget at melde sig til.

At logge ind – med Apple, med Google eller som gæst – er nu muligt, og det findes af én grund:
en enhed nummer to. Hvis tabletten på scenen og telefonen i din lomme skal vise den samme
aften, må noget sidde mellem dem, og det noget er Firestore, Googles database. Dine bands,
indstillinger og drikkepengehistorik – fans' navne og hilsner inklusive – bor der. Det gør den
Stripe-nøgle, du forbinder, ikke. Ingen anden bruger kan læse dit hjørne af den. Som operatør
kan vi teknisk set, og vi bruger kun den adgang til at drive, sikre og reparere tjenesten.
Navne og hilsner fjernes efter 24 måneder. Selve indlogningen, Firebase Authentication,
behandles i USA.

Det er en reel ændring af privatlivsfortællingen, og den fortjener at blive sagt lige ud
frem for at blive opdaget: uden en konto og med kun Stripe ser ingen live.tips-server
drikkepenge; med en konto gemmer vores dem. Hele listen står i
[Privatlivspolitikken](/da/privacy/). Det er
prisen for enhed nummer to, og det er dig, der vælger at betale den eller lade være.
Det, den aldrig rører, er pengene – en konto flytter dine data, ikke din saldo, og
der er stadig ingen andel.

## Hvorfor du ikke bare skal tage os på ordet

Alt ovenstående kan efterprøves. Kodebasen er MIT-licenseret og offentlig, og siden
er et statisk build, som GitHub Actions udruller til GitHub Pages – ingen skjult
infrastruktur, intet der kompileres bag en dør. Åbn netværksfanen under en
demodrikkepenge og læs forespørgslerne.

Det er det egentlige produktløfte. Ikke at du skal stole på os, men at du kan
efterprøve det.
