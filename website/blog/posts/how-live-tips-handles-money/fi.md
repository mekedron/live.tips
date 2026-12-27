---
title: Näin live.tips käsittelee rahaa (ei käsittele)
description: live.tips-saldoa ei ole, maksuaikataulua ei ole eikä osuutta oteta. Tässä on arkkitehtuuri, joka tekee näistä kolmesta väitteestä tylsiä eikä uljaita.
slug: nain-live-tips-kasittelee-rahaa
---

Mikä tahansa tippipurkki voi laittaa aloitussivulleen ”0 % kuluja”. Mielenkiintoinen
kysymys on, mitä ohjelmiston pitäisi tehdä *alkaakseen* ottaa osuutta, ja kuinka
paljon siitä pystyisit näkemään.

live.tipsin kohdalla vastaus on: se pitäisi rakentaa uudelleen. Se ei ole lupaus
aikeistamme, vaan kuvaus siitä, minne raha menee.

## Raha ei koskaan kulje meidän kauttamme

Kun fani napauttaa korttisummaa, maksu luodaan **sinun** Stripe-tiliäsi vasten, se
tilittyy **sinun** Stripe-saldoosi ja maksetaan ulos **sinun** Stripe-aikataulusi
mukaan. Ainoa kulu on Stripen oma vakiokäsittelymaksu, jonka Stripe veloittaa sinulta
suoraan, aivan kuten se tekisi, jos olisit integroinut Stripen itse.

Meidän puolellamme ei ole saldoa, koska raha ei koskaan päädy meille. Emme voisi
napata prosenttiosuutta rakentamatta ensin sitä, mikä pitää rahaa hallussaan — eikä
sellaista ole.

Tämä pätee riippumatta siitä, kirjaudutko sisään vai et. Sisäänkirjautuminen muuttaa
*tietopolkua*, ei rahapolkua, ja seuraavat kaksi lukua ovat rehellisiä siitä, miten
tarkalleen.

## Avaimesi, ja missä ne sijaitsevat

Käyttöönotto pyytää *rajoitettua* Stripe-API-avainta, ei live-salaisuusavainta — sellaiset me
torjumme suoralta kädeltä. Rajoitettu tarkoittaa, että avain osaa vain muutaman asian: luoda
maksa-mitä-haluat-tippilinkin, lukea tilisi maksut ja, jos kirjaudut Applella tai Googlella,
ottaa käyttöön Stripen raportit meille. Se ei voi lukea saldoasi, käynnistää maksatuksia, tehdä
hyvityksiä eikä siirtää rahaa. Se *voi* lukea maksutietoja, ja niihin kuuluu se, mitä Stripe
tietää maksajasta, kuten nimi tai sähköpostiosoite. Jos avain vuotaisi huomenna, joku voisi
luoda tilillesi tippilinkkejä ja lukea noita tietoja, kunnes perut avaimen. Sitä kannattaa
suojella.

**Yhdistämäsi avain pysyy omilla laitteillasi, olitpa kirjautunut sisään tai et.** Se sijaitsee
laitteen omassa avainnipussa, ja sovellus käyttää sitä vain puhuakseen osoitteeseen
`api.stripe.com` TLS-yhteydellä. Selainversiossa avainnippua ei ole: avain on kyseisen selaimen
omassa tallennustilassa, joka suojaa heikommin, joten käytä sitä vain laitteella, johon luotat.
Niin kauan kuin käytät vain Stripeä etkä tiliä, yksikään live.tips-palvelin ei näe avaintasi
eikä tippejäsi. Sovellus hakee kyllä julkiset valuuttakurssit ja lataa Googlen
Firebase-ohjelmiston, eikä kummallekaan anneta avainta tai tippiä.

**Kun kirjaudut sisään, avain pysyy silti sinulla.** Lavalla oleva tabletti saa sen vain, jos
sinä viet sen sinne: liität sen, tai skannaat koodin ja avain kulkee kahden laitteesi välillä
salattuna. Matkalla se kulkee palvelimemme kautta, emmekä voi avata sitä. Jos kirjaudut
Applella tai Googlella, saamme Stripeltä avaimen sijasta *allekirjoitussalaisuuden*. Se
todistaa, että raportti maksusta todella tuli Stripeltä, eikä se avaa tililläsi mitään.
Säilytämme sen salattuna. Sanotaan loput suoraan: sisäänkirjautuminen asettaa
live.tips-palvelimen Stripen ja tippihistoriasi väliin. Ei koskaan rahaan — tietoon.

**Aiemmat versiot tekivät tämän toisin.** Ne siirsivät kirjautuneen artistin avaimen
palvelimellemme. Jos yhdistit Stripen sillä tavalla, avain on edelleen siellä salattuna
(salaisuuskohtaisella AES-256-avaimella, joka on itsessään Google Cloud KMS:n kietoma), ja
funktiomme käyttävät sitä vain puhuakseen Stripen kanssa puolestasi. Se poistuu, kun yhdistät
uuden avaimen sovelluksen nykyisessä versiossa. Sovellus pyytää sinua tekemään niin ja näyttää
päivän, jonka jälkeen poistamme jäljellä olevat avaimet.

## Palvelimet, ja mitä ne eivät voi tehdä

Niitä on kaksi, ja molemmat ovat minimaalisia.

**Välitin** on olemassa, koska Revolutia, MobilePayta ja Monzoa ei voi ohjata selaimesta
samalla tavalla kuin Stripeä. Se on käytössä, vaikka sinulla ei olisi tiliä. Niiden
käyttöönotto kytkee päälle kourallisen Firebase-funktioita,
jotka tarjoilevat tippisivusi osoitteessa `tip.live.tips`. Se tallentaa julkisen
tippisivusi profiilin — näyttönimen ja ne maksutunnisteet, jotka valitsit julkaista — eikä
pidä tippihistoriaa sivun osalta, jonka takana ei ole tiliä: tippi odottaa vain siihen
asti, kunnes lavalaitteesi näyttää sen, ja se, mitä kukaan ei tullut hakemaan, pyyhitään
pois noin 70 minuutin kuluessa. Se ei näe rahaa ja poistaa itsensä 90 päivän
käyttämättömyyden jälkeen. Jos käytät vain Stripeä etkä koskaan kirjaudu sisään, välitin
ei koskaan näe yhtäkään tippiä.

**Stripe-puoli** on olemassa vasta, kun kirjaudut Applella tai Googlella. Stripe raportoi
tilisi maksuista meidän osoitteeseemme, joten tippisi tavoittavat kaikki laitteesi, myös
settien välillä tulevat. Mukana ovat myös maksut, jotka eivät ole tippejä: luemme raportit
erottaaksemme ne emmekä tallenna tällaisista maksuista mitään. Kaikki korttipäätteellä tehdyt
maksut lasketaan tipeiksi. Se on kopio tapahtumasta, ei kopio rahasta. Se ei voi siirtää
senttiäkään. (Vierastilillä ei ole tällaista osoitetta: sen laite kysyy tippejä Stripeltä itse
ja tallentaa ne tilille.)

Kumpikaan palvelin ei voi ottaa osuutta, koska kumpikaan ei ole lähelläkään rahaa.
Eniten, mitä kumpikaan voi tehdä, on epäonnistua — eikä pelkkää Stripeä käyttävä,
tilitön kokoonpano ole riippuvainen kummastakaan.

## Tili, jota sinun ei ole pakko tehdä

Sovellus käynnistyy edelleen laitekohtaiseen profiiliin, aivan kuten ennenkin:
tippipurkkisi, avaimesi ja tippihistoriasi elävät laitteellasi. (Jos kytket päälle
Revolutin, MobilePayn tai Monzon, myös yllä kuvattu välitin säilyttää tippisivuasi.)
Mihinkään ei tarvitse rekisteröityä.

Sisäänkirjautuminen — Applella, Googlella tai vieraana — on nyt mahdollista, ja se on olemassa
yhdestä syystä: toista laitetta varten. Jos lavalla olevan tabletin ja taskussasi olevan
puhelimen pitää näyttää sama ilta, jonkin täytyy istua niiden välissä, ja se jokin on
Firestore, Googlen tietokanta. Bändisi, asetuksesi ja tippihistoriasi — fanien nimet ja viestit
mukaan lukien — elävät siellä. Yhdistämäsi Stripe-avain ei ole siellä. Kukaan muu käyttäjä ei
voi lukea sinun nurkkaasi. Me palvelun ylläpitäjänä teknisesti voimme, ja käytämme tuota pääsyä
vain palvelun ylläpitämiseen, suojaamiseen ja korjaamiseen. Nimet ja viestit poistetaan 24
kuukauden kuluttua. Itse sisäänkirjautuminen, Firebase Authentication, käsitellään
Yhdysvalloissa.

Se on todellinen muutos yksityisyystarinaan, ja se ansaitsee tulla sanotuksi suoraan sen
sijaan, että sen löytäisi itse: ilman tiliä ja pelkällä Stripellä yksikään
live.tips-palvelin ei näe yhtäkään tippiä; tilin kanssa meidän palvelimemme tallentaa ne.
Täydellinen luettelo on [tietosuojaselosteessa](/fi/privacy/). Se on toisen laitteen hinta,
ja sinä päätät, maksatko sen vai et. Mihin se ei koskaan koske, on raha
— tili siirtää tietosi, ei saldoasi, eikä osuutta oteta edelleenkään.

## Miksi et saisi uskoa pelkkää sanaamme

Kaikki yllä oleva on tarkistettavissa. Koodikanta on MIT-lisensoitu ja julkinen, ja
sivusto on staattinen käännös, jonka GitHub Actions julkaisee GitHub Pagesiin — ei
piilotettua infrastruktuuria, ei mitään suljetun oven takana käännettyä. Avaa
verkkovälilehti demotipin aikana ja lue pyynnöt.

Se on varsinainen tuotelupaus. Ei se, että sinun pitäisi luottaa meihin, vaan että voit
tarkistaa.
