---
title: Hvernig live.tips meðhöndlar peninga (það gerir það ekki)
description: Það er engin live.tips-innistæða, engin útborgunaráætlun og engin þóknun. Hér er arkitektúrinn sem gerir þessar þrjár fullyrðingar leiðinlegar frekar en djarfar.
slug: hvernig-live-tips-medhondlar-peninga
---

Hvaða þjórfékrukka sem er getur sett „0% þóknun“ á lendingarsíðuna sína. Áhugaverða
spurningin er hvað hugbúnaðurinn þyrfti að gera til að *byrja* að taka þóknun, og
hversu mikið af því þú fengir að sjá.

Hvað live.tips varðar er svarið: það þyrfti að endurbyggja það. Það er ekki loforð um
fyrirætlanir okkar, heldur lýsing á því hvert peningarnir fara.

## Peningar fara aldrei í gegnum okkur

Þegar aðdáandi ýtir á kortaupphæð er greiðslan stofnuð á **þínum** Stripe-reikningi,
sest inn á **þína** Stripe-innistæðu og er greidd út samkvæmt **þinni** Stripe-áætlun.
Eina þóknunin er venjulegt vinnslugjald Stripe sjálfs, sem Stripe rukkar þig beint,
nákvæmlega eins og ef þú hefðir samþætt Stripe á eigin spýtur.

Það er engin innistæða okkar megin því engir peningar berast nokkurn tíma til okkar. Við
gætum ekki hirt prósentu án þess að byggja fyrst það sem heldur á peningunum — og ekkert
slíkt er til.

Þetta á við hvort sem þú skráir þig inn eða ekki. Það sem innskráning breytir er
*gagna*leiðin, ekki *peninga*leiðin, og næstu tveir kaflar eru heiðarlegir um nákvæmlega
hvernig.

## Lyklarnir þínir, og hvar þeir búa

Uppsetningin biður um *takmarkaðan* Stripe API-lykil, ekki virkan leynilykil — slíkum höfnum
við umsvifalaust. Takmarkaður þýðir að lykillinn getur aðeins gert fáeina hluti: búið til
borgaðu-það-sem-þú-vilt-þjórfétengil, lesið greiðslurnar á reikningnum þínum og, ef þú skráir
þig inn með Apple eða Google, sett upp tilkynningar Stripe til okkar. Hann getur ekki lesið
innistæðuna þína, ræst útborganir, gefið út endurgreiðslur eða fært peninga. Hann *getur* lesið
greiðslufærslur, og í þeim er það sem Stripe veit um greiðandann, svo sem nafn eða netfang. Ef
hann læki á morgun gæti einhver búið til þjórfétengla á reikningnum þínum og lesið þær færslur
þar til þú afturkallaðir lykilinn. Það er þess virði að vernda.

**Lykillinn sem þú tengir verður áfram í þínum eigin tækjum, hvort sem þú ert innskráð(ur) eða
ekki.** Hann situr í lyklakippu tækisins sjálfs, og appið notar hann aðeins til að tala við
`api.stripe.com` um TLS. Í vafraútgáfunni er engin lyklakippa: lykillinn situr í geymslu þess
vafra, sem er veikari vörn, svo notaðu hana aðeins í tæki sem þú treystir. Svo lengi sem þú
notar eingöngu Stripe og engan aðgang sér enginn live.tips-þjónn lykilinn þinn eða þjórféð
þitt. Appið sækir reyndar opinbert gjaldmiðlagengi og hleður Firebase-hugbúnaði Google, en
hvorugt fær lykil eða þjórfé.

**Þegar þú skráir þig inn verður lykillinn samt áfram hjá þér.** Spjaldtölvan á sviðinu fær
hann aðeins ef þú setur hann þangað: þú límir hann inn, eða þú skannar kóða og lykillinn
ferðast dulkóðaður milli tækjanna þinna tveggja. Hann fer í gegnum þjóninn okkar á leiðinni, og
við getum ekki opnað hann. Ef þú skráir þig inn með Apple eða Google fáum við í staðinn
*staðfestingarleyndarmál* frá Stripe. Það sannar að tilkynning um greiðslu hafi raunverulega
komið frá Stripe, og það opnar ekkert á reikningnum þínum. Við geymum það dulkóðað. Afgangurinn
sagður umbúðalaust: innskráning setur live.tips-þjón á leiðina milli Stripe og þjórfjársögunnar
þinnar. Aldrei peningana — gögnin.

**Eldri útgáfur gerðu þetta öðruvísi.** Þær færðu lykil innskráðs listamanns yfir á þjóninn
okkar. Ef þú tengdir Stripe þannig er lykillinn þar enn, dulkóðaður (AES-256-lykill fyrir hvert
leyndarmál, sem er sjálfur pakkaður inn af Google Cloud KMS), og föllin okkar nota hann aðeins
til að tala við Stripe fyrir þína hönd. Hann hverfur þegar þú tengir nýjan lykil í núverandi
útgáfu appsins. Appið mun biðja þig um það, og það mun sýna síðasta daginn; eftir hann eyðum
við þeim lyklum sem eftir eru.

## Þjónarnir, og hvað þeir geta ekki gert

Þeir eru tveir, og báðir eru í lágmarki.

**Milliliðurinn** er til af því að ekki er hægt að stýra Revolut, MobilePay og Monzo úr
vafra eins og Stripe. Hann er notaður jafnvel þótt þú sért ekki með aðgang. Að kveikja á
þeim ræsir handfylli af Firebase-föllum sem þjóna þjórfésíðunni þinni á `tip.live.tips`.
Hann geymir opinbera þjórfésíðusniðið þitt — birtingarnafnið og greiðsluauðkennin sem þú
kaust að birta — og, fyrir síðu sem enginn aðgangur stendur að baki, heldur hann enga
þjórfjársögu: þjórfé bíður aðeins þar til sviðstækið þitt sýnir það, og öllu sem enginn
kom aftur eftir er sópað burt innan um 70 mínútna. Hann sér enga peninga og eyðir sjálfum
sér eftir 90 daga aðgerðaleysi. Ef þú notar aðeins Stripe og skráir þig aldrei inn sér
milliliðurinn aldrei þjórfé.

**Stripe-hliðin** er aðeins til þegar þú hefur skráð þig inn með Apple eða Google. Stripe
tilkynnir greiðslurnar á reikningnum þínum á vistfang hjá okkur, svo þjórféð þitt berist í öll
tækin þín, líka það sem kemur á milli setta. Þar með taldar eru greiðslur sem eru ekki þjórfé:
við lesum þær tilkynningar til að greina þær að og geymum ekkert af þeim. Greiðslur á
kortalesara teljast allar þjórfé. Þetta er afrit af viðburði, ekki afrit af peningunum. Það
getur ekki fært einn eyri. (Gestaaðgangur hefur ekkert slíkt vistfang: tæki hans spyr Stripe
sjálft og vistar þjórféð í aðganginum.)

Hvorugur þjónninn getur tekið þóknun, því hvorugur er neins staðar nálægt peningunum. Það
mesta sem hvor um sig getur gert er að bila — og uppsetning sem notar eingöngu Stripe og
engan aðgang reiðir sig á hvorugan.

## Reikningurinn sem þú þarft ekki að stofna

Forritið ræsist enn í tækisbundið snið, alveg eins og það hefur alltaf gert:
þjórfékrukkan þín, lykillinn þinn og þjórfjársagan þín lifa í tækinu. (Kveiktu á Revolut,
MobilePay eða Monzo og milliliðurinn hér að ofan geymir þjórfésíðuna þína líka.) Það er
ekkert að skrá sig fyrir.

Að skrá sig inn — með Apple, með Google eða sem gestur — er nú mögulegt, og það er til af einni
ástæðu: annað tæki. Ef spjaldtölvan á sviðinu og síminn í vasanum þínum eiga að sýna sama
kvöldið verður eitthvað að sitja á milli þeirra, og það eitthvað er Firestore, gagnagrunnur
Google. Hljómsveitirnar þínar, stillingarnar og þjórfjársagan — þar með talin nöfn og skilaboð
aðdáenda — búa þar. Stripe-lykillinn sem þú tengir gerir það ekki. Enginn annar notandi getur
lesið þitt horn af honum. Sem rekstraraðili getum við það tæknilega séð, og við notum þann
aðgang aðeins til að reka, tryggja og lagfæra þjónustuna. Nöfn og skilaboð eru fjarlægð eftir
24 mánuði. Innskráningin sjálf, Firebase Authentication, er unnin í Bandaríkjunum.

Það er raunveruleg breyting á persónuverndarsögunni og hún á skilið að vera sögð
umbúðalaust frekar en að uppgötvast: án aðgangs og með Stripe eingöngu sér enginn
live.tips-þjónn þjórfé; með aðgangi geymir þjónninn okkar það.
[Persónuverndarstefnan](/is/privacy/) er með listann í heild. Það er verðið fyrir annað
tækið, og það er þitt að greiða það eða hafna því. Það sem það snertir aldrei eru
peningarnir — aðgangur færir gögnin þín, ekki innistæðuna þína, og enn er engin þóknun
tekin.

## Af hverju þú ættir ekki að taka orð okkar trúanleg

Allt ofangreint er hægt að sannreyna. Kóðagrunnurinn er MIT-leyfður og opinn, og
vefurinn er kyrrstæð bygging sem GitHub Actions dreifir á GitHub Pages — engin falin
grunnvirki, ekkert vélþýtt á bak við luktar dyr. Opnaðu netflipann meðan á
sýnigreiðslu stendur og lestu beiðnirnar.

Það er hin raunverulega vörufullyrðing. Ekki að þú eigir að treysta okkur, heldur að þú
getir athugað málið.
