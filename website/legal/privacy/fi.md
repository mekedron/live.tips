---
title: Tietosuojaseloste
description: live.tips ei aseta omia evästeitä, siinä ei ole mainoksia eikä sivustojen välistä seurantaa, ainoastaan evästeettömiä peruskävijätilastoja, ja se toimii täysin ilman tiliä. Jos päätät kirjautua sisään, tässä on tarkalleen se, mitä tallennetaan, minne, kenen toimesta ja kuinka kauan.
updated: 2026-12-30
updated_label: Päivitetty viimeksi 30. joulukuuta 2026
---

live.tips on avoimen lähdekoodin tippipurkki esiintyjille. Sitä ylläpitää **Nikita Rabykin**,
yksityinen kehittäjä Suomessa, ei yritys. Jos jokin alla olevista asioista askarruttaa sinua, kirjoita
osoitteeseen **[contact@live.tips](mailto:contact@live.tips)** — se tavoittaa oikean ihmisen.

Tämä seloste on rehellinen myös tylsien osien kohdalla. Sanomme mieluummin ”säilytämme
nimesi niin kauan kuin pidät bändisi” kuin väitämme, ettemme säilytä mitään, ja olemme väärässä.

## Lyhyt versio

- **Tili on valinnainen.** Sovellus toimii täysin ilman tiliä, ja se on edelleen oletus. Jos
  haluat bändisi ja historiasi toiselle laitteelle, voit kirjautua sisään — ja silloin osa
  siitä tallentuu palvelimelle, ja enemmän kuin ennen. Mikä on mitäkin, kerrotaan alla.
- **Me emme aseta evästeitä.** Sivustoa suojaava Cloudflare voi asettaa ehdottoman välttämättömän
  turvallisuusevästeen. Stripen omilla maksusivuilla käytetään Stripen evästeitä.
- **Kävijöiden perustilastot, eikä mitään muuta.** Käytämme Cloudflare Web Analyticsia
  nähdäksemme suunnilleen, kuinka moni sivustolla käy. Se ei aseta evästeitä eikä seuraa sinua
  muille sivustoille. Mainoksia ei ole.
- **Jos kirjaudut sisään, näemme sähköpostiosoitteesi.** Applella kirjautuessasi voit
  piilottaa sen. Käytämme sitä vain kirjoittaaksemme sinulle itse palvelusta, emme koskaan
  markkinointiin.
- **Emme koskaan koske rahoihisi.** Tipit kulkevat suoraan fanilta artistin omalle
  Stripe-, Revolut-, MobilePay- tai Monzo-tilille. Mitään live.tips-saldoa ei ole, ei koskaan.
- **Kun sinulla ei ole tiliä ja käytät vain Stripeä, avaimesi ja tippisi eivät koskaan päädy
  live.tips-palvelimelle.** Jos kirjaudut sisään, tippisi kulkevat kauttamme, jotta voimme
  tuoda ne muille laitteillesi. Se on sisäänkirjautumisen rehellinen hinta, ja se kuvataan
  kokonaisuudessaan alla.
- **Stripe-avain, jonka yhdistät sovelluksen nykyisessä versiossa, pysyy laitteillasi,** olitpa
  kirjautunut sisään tai et. Palvelimemme ei voi lukea sitä. Avaimet, jotka kirjautuneet
  artistit yhdistivät aiemmassa versiossa, ovat edelleen palvelimellamme salattuina, kunnes
  artisti siirtyy uuteen avaimeen tai me poistamme ne. Katso *Stripe-avaimet, jotka ovat vielä
  hallussamme*.
- **Push-ilmoitukset ovat uusia, valinnaisia ja vain kirjautuneille tileille.** Mitään ei
  työnnetä laitteelle, joka ei ole niitä koskaan kytkenyt päälle, eikä tilittömälle laitteelle
  lähetetä sellaista lainkaan.
- Palvelimet, joita ylläpidämme, ovat Googlen Firebasessa. Ne ovat olemassa, jos artisti
  kytkee päälle Revolutin, MobilePayn tai Monzon — tai jos hän kirjautuu sisään. Itse
  sisäänkirjautuminen (Firebase Authentication) käsitellään **Yhdysvalloissa**.

## Kuka vastaa mistäkin

- **Me olemme rekisterinpitäjä** (eli se, joka päättää, miksi ja miten tietoja käytetään), kun
  kyse on tileistä ja laitteista, tietoturvasta ja väärinkäytösten torjunnasta, kävijätilastoista
  sekä palvelua koskevista sähköposteista.
- **Artisti on faniensa tippien rekisterinpitäjä**: nimien, viestien, summien ja
  biisitoiveiden. Sama koskee muita maksuja, joista Stripe raportoi meille artistin tililtä.
  Käsittelemme molempia artistin puolesta, hänen henkilötietojen käsittelijänään,
  [henkilötietojen käsittelysopimuksemme](/fi/dpa/) mukaisesti. Jos olet fani tai maksoit
  artistille jostain muusta, tiedoistasi vastaa artisti. Voit ottaa yhteyttä artistiin tai
  meihin; välitämme eteenpäin sen, mikä koskee artistia, ja autamme häntä vastaamaan.

## Tämä sivusto

Sivusto on staattinen ja sitä isännöi **GitHub Pages**. Isäntänä GitHub vastaanottaa
jokaisen sivunlataajan IP-osoitteen ja selaimen user-agentin — tämä on tavanomaista
verkkopalvelimen lokitusta, se tapahtuu ennen kuin yksikään meidän koodirivimme suoritetaan,
emmekä voi kytkeä sitä pois. GitHub käsittelee näitä tietoja oman
[tietosuojalausuntonsa](https://docs.github.com/en/site-policy/privacy-policies/github-privacy-statement)
mukaisesti. Me emme lue noita lokeja, eikä GitHub näytä niitä meille.

Sivusto toimitetaan **Cloudflaren** kautta, joten myös Cloudflare näkee jokaisen pyynnön
IP-osoitteen ja selaimen user-agentin ja suodattaa pois haitallisen liikenteen. Erottaakseen
ihmiset boteista Cloudflare voi suorittaa selaimessasi pienen tarkistuksen ja asettaa **ehdottoman
välttämättömän turvallisuusevästeen** (esimerkiksi `cf_clearance` tai `__cf_bm`). Me emme voi lukea
siitä mitään sinua koskevaa.

Cloudflaren omien tietoturva- ja nopeusskriptien lisäksi nämä sivut lataavat **yhden asian joltakulta muulta**: alla kuvatun pienen
Cloudflare Web Analytics -skriptin. Fontit, ikonit ja kuvat tarjoillaan live.tips-sivustolta
itseltään. Täällä ei ole Google Analyticsia, ei tag manageria, ei mainospikseliä, ei upotettua
widgetiä.

### Kävijätilastot

Käytämme **Cloudflare Web Analyticsia**, koska haluamme tietää, käyttääkö tätä projektia
ylipäätään kukaan. Se toimii tällä sivustolla ja sovelluksen **selainversiossa**, joka
tarjoillaan samasta osoitteesta. Se kertoo meille kokonaismäärinä, kuinka monta käyntiä oli,
mitä sivuja avattiin, miltä sivustolta käynnille tultiin, maan, selaimen, järjestelmän ja
laitteen tyypin sekä sen, kuinka nopeasti sivut latautuivat. Tippisivuilla, jotka fanit
avaavat osoitteessa `tip.live.tips`, sitä ei ole.

Se ei aseta evästeitä, ei tallenna mitään selaimeesi eikä seuraa sinua muilla
verkkosivustoilla. Emme yhdistä näitä tilastoja tiliisi, eivätkä ne koskaan sisällä tippejäsi,
Stripe-avaintasi tai mitään, mitä kirjoitat. Jos et halua tulla lasketuksi, sisällönesto, joka
estää osoitteen `cloudflareinsights.com`, pysäyttää sen, ja kaikki toimii edelleen.

Nämä verkkosivut tallentavat **kaksi arvoa selaimesi `localStorage`-muistiin**. Molemmat asetat sinä,
molemmat ovat luettavissa vain tästä osoitteesta, eikä kumpaakaan lähetetä koskaan minnekään
(sovelluksen selainversio tallentaa enemmän; katso *Tila yksi*):

| Avain | Mitä se muistaa |
| --- | --- |
| `lt-landing-theme` | valitsitko vaaleat, tummat vai automaattiset värit |
| `lt-langbar-dismissed` | että suljit ”saatavilla myös omalla kielelläsi” -bannerin |

Selaimen tallennustilan tyhjentäminen poistaa ne. Ne eivät ole evästeitä, niitä ei jaeta,
eivätkä ne yksilöi ketään.

## Sovelluksella on kaksi tilaa, ja koko juttu on niiden erossa

Kaikki alla oleva riippuu yhdestä kysymyksestä: **oletko kirjautunut sisään?**

### Tila yksi — ei tiliä. Edelleen oletus, edelleen ennallaan.

Sovellus toimii **artistin omalla laitteella**, ja kaikki, minkä se tietää, sijaitsee siellä:

- **Stripen rajoitettu avain** tallennetaan laitteen avainnippuun (iOS-/macOS-Keychain,
  Android Keystore) ja se lähetetään ainoastaan osoitteeseen `api.stripe.com`. **Selainversiossa
  avainnippua ei ole:** avain säilytetään kyseisen selaimen omassa tallennustilassa, joka suojaa sitä
  heikommin. Käytä selainversiota vain laitteella, johon luotat, ja valitse asennettu sovellus aina
  kun voit.
- **Tippihistoria, sessiohistoria, tavoite, biisitoivelista ja sovelluksen asetukset**
  tallennetaan laitteen paikalliseen tallennustilaan. Tähän sisältyvät nimet ja viestit,
  jotka fanit liittävät tippeihinsä.
- **Poista profiilisi sovelluksessa ennen kuin poistat sovelluksen.** Applen laitteilla avain voi
  jäädä avainnippuun sovelluksen poistamisen jälkeen, ja Androidilla oma Google-varmuuskopiosi voi
  sisältää sovelluksen tietoja. Voit myös perua avaimen Stripessä milloin tahansa. Meidän
  puolellamme ei ole pilvivarmuuskopiota.

**Kun käytössä on vain Stripe, emme koskaan vastaanota mitään tästä.** Jos kytket päälle Revolutin,
MobilePayn tai Monzon, palvelimellemme luodaan tippisivu, katso *Välitin*. Itse sovelluksessa ei ole analytiikan SDK:ta, ei
kaatumisraportointia eikä mainoskoodia — ei lainkaan, ei edes pois kytkettyinä. Ainoa lisä on
**selainversiossa**, jossa sovelluksen lataava sivu sisältää kohdassa *Tämä sivusto* kuvatut
kävijätilastot. (Push-ilmoitukset ovat olemassa, mutta ne ovat kirjautuneiden ominaisuus ja
pois päältä, kunnes kytket ne — katso *Tila kaksi*. Tilittömälle laitteelle ei lähetetä
sellaista koskaan.)

Kolme täsmennystä, jotta tämä pysyy täsmälleen totena:

- Sovellus hakee **valuuttakurssit** kerran päivässä julkisista kurssirajapinnoista
  (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`). Nämä ovat tavallisia
  pyyntöjä julkisesta kurssilistasta. Ne eivät sisällä tietoa sinusta, artistista tai
  yhdestäkään tipistä — mutta kuten mikä tahansa verkkopyyntö, ne paljastavat IP-osoitteesi
  näille palveluille.
- Jos käytät sovelluksen **selainversiota**, selaimesi lataa sen staattiselta isännältämme, ja
  kävijätilastot koskevat sitäkin (katso *Tämä sivusto* yllä).
- Sovellus sisältää Googlen **Firebase**-ohjelmiston, joka käynnistyy sovelluksen mukana, vaikka et
  koskaan kirjautuisi sisään. Selainversio lataa tämän ohjelmiston ja sovelluksen piirtävän moottorin
  Googlen palvelimilta (`gstatic.com`), joten Google näkee IP-osoitteesi. Sille ei anneta tippejä
  eikä Stripe-avainta.

### Tila kaksi — kirjauduit sisään. Silloin osa tiedoista lähtee laitteelta, tarkoituksella.

Sisäänkirjautuminen on tietoinen teko. Mikään ei kirjaa sinua sisään puolestasi, eikä mikään
sovelluksessa lakkaa toimimasta, vaikket koskaan kirjautuisi. Kirjaudut sisään, koska haluat
toisen laitteen: taskussa oleva puhelin ja lavalla oleva tabletti näyttävät saman illan, samat
bändit, saman historian.

Se onnistuu vain, jos palvelin säilyttää ne. **Niinpä se säilyttää, ja se on toisen laitteen
rehellinen hinta.**

Palvelin on **Firebase**, eli Google. Tilin voi hankkia kolmella tavalla:

- **Kirjaudu Applella** tai **kirjaudu Googlella** — Firebase Auth vastaanottaa sen, minkä
  palveluntarjoaja luovuttaa: käyttäjätunnisteen (uid) ja yleensä sähköpostiosoitteen sekä
  nimen. (Applella voit piilottaa sähköpostisi; silloin Apple antaa meille sen sijaan
  välitysosoitteen, ja se luovuttaa nimesi vain aivan ensimmäisellä sisäänkirjautumiskerralla.)
- **Vierastili** — anonyymi tili ilman sähköpostia ja ilman nimeä. Se synkronoi ja sen voi
  perua, mutta sitä ei voi palauttaa millään, jos laite katoaa. Se on uid eikä mitään muuta.
  Korttitipit toimivat vieraalla eri tavalla, katso *Stripe-avaimesi, kun kirjaudut sisään*,
  eikä vierastili saa push-ilmoituksia.

**Näemme tuon sähköpostiosoitteen ja nimen.** Ne näkyvät Firebase-konsolissamme tilien
luettelossa. Käytämme niitä tilisi ylläpitämiseen ja harvoin siihen, että kirjoitamme sinulle
itse palvelusta: ongelmasta, joka koskee sinua, tärkeästä muutoksesta tai kysymyksestä,
pitäisikö palvelun jatkua. Emme lähetä markkinointia emmekä uutiskirjeitä, emmekä anna
osoitetta kenellekään muulle kuin yhtiöille, jotka välittävät viestin puolestamme (katso *Kuka
käsittelee mitäkin*). Jos et halua tällaisia sähköposteja, kerro se vastauksessasi, niin
lopetamme.

Kun olet kirjautunut sisään, tili saa oman yksityisen nurkkansa Googlen **Cloud
Firestore** -tietokannasta, polusta `users/<your uid>/`. Tietoturvasäännöt myöntävät sen nurkan
tälle uid:lle **eikä kenellekään muulle** — mikään toinen tili ei voi lukea sitä, ei myöskään
URL-osoitteita arvaamalla. Sen sisällä on:

| Mitä | Miksi se on siellä |
| --- | --- |
| **Bändisi** — nimet, maa, jossa saat maksusi, tippipurkin ja maksutapojen asetukset, julisteen tekstit, tavoitteet ja **biisitoivelistasi** | jotta bändi on olemassa jokaisella laitteella, jolle kirjaudut |
| **Kunkin bändin Stripe-yhteyden tila** — testi- vai live-tila, avaimen laji ja sen neljä viimeistä merkkiä (`rk_live_…wxyz`), milloin yhdistit sen, meidän tunnisteemme yhteydelle, Stripen tunniste webhookille ja milloin Stripe otti meihin ensimmäisen kerran yhteyttä | jotta jokainen laite voi näyttää, onko korttitipit yhdistetty |
| **Luettelo tallennetuista korttitipeistä** — Stripen tunniste kullekin tipille, missä kohdassa historiaasi tippi on ja milloin tallensimme sen, ilman nimiä ja ilman viestejä | jotta kahdesti raportoitu tippi tallennetaan vain kerran |
| **Sovelluksen asetukset**, ilmoitusasetuksesi mukaan lukien | jotta lisäämäsi laite on jo valmiiksi konfiguroitu |
| **Sessiotietueet ja tippihistoria** — mukaan lukien **nimet ja viestit, jotka fanit liittävät tippeihinsä**, ja mahdollinen **fanin toivoma biisi** | koska juuri tuota historiaa pyysit näkyviin toiselle laitteelle |
| Parhaillaan käynnissä oleva **live-sessio** | jotta toinen ruutu voi liittyä tämän illan settiin |
| **Laitteesi** — nimi, jonka kukin niistä itselleen antaa (”Nikitan iPhone”), sen alusta ja malli, sen käyttöliittymän kieli, onko se keikkapaikan yhteiskäyttölaite, minkä bändien Stripe-avain sillä on ja kyseisen avaimen neljä viimeistä merkkiä, pystyykö se skannaamaan koodin, viimeisimmän sille tehdyn avaimen siirron tunniste, milloin se nähtiin ensimmäisen ja viimeisen kerran, ja (jos kytkit ilmoitukset päälle) **push-token** | jotta Asetukset → Turvallisuus voi listata ne, jotta sovellus voi kertoa sinulle, missä avaimesi on, jotta se voi siirtää avaimen toiselle laitteelle, jotta ilmoitus tavoittaa oikean laitteen oikealla kielellä ja jotta voit perua jonkin niistä |
| Pieni **profiilidokumentti** — valitsemasi tilinimi, käyttämäsi palveluntarjoaja, minkä version ehdoista hyväksyit, millä kielellä ja milloin, sekä milloin sovellus näytti sinulle ensimmäisen kerran niiden muutoksen | jotta tilinvaihdin osaa nimetä sen ja jotta tiedämme, mitkä ehdot koskevat sinua |
| **Kirjautumistavat, jotka säilytit,** kun viimeksi valitsit ne kohdassa ”Sign out everywhere else” — tunniste, jonka Google tai Apple antoi tilillesi, ja mistä lähtien se on voimassa | jotta vain ne voivat avata tilisi |
| **Ilmoitussyöte** — rajattu lista viimeaikaisista tipeistä ja biisitoiveista, jotka saapuivat, kun mikään setti ei ollut käynnissä | jotta voit katsoa jälkikäteen, mitä jäi näkemättä |

Ja nyt se tärkeä osa, suoraan sanottuna: **ilman tiliä ja pelkällä Stripellä fanin nimi ja
viesti eivät koskaan päädy palvelimellemme. Tilin kanssa ne tallennetaan Googlen palvelimille
artistin uid:n alle, osana kyseisen artistin omaa synkronoitua historiaa**, ja — kuten
seuraavat luvut selittävät — **ne sinne kirjoittaa nyt enimmäkseen meidän palvelimemme.**
Mikään toinen tili ei voi lukea niitä, eikä niistä johdeta mitään. Palvelun ylläpitäjänä meillä
on tekninen pääsy tietokantaan, ja käytämme sitä vain palvelun ylläpitämiseen, suojaamiseen ja
korjaamiseen. Nimet ja viestit poistetaan **24 kuukauden** kuluttua; summat pysyvät tallessa
niin kauan kuin bändikin.

Uloskirjautuminen palauttaa laitteen paikalliseen tilaan. Se ei poista tilin tietoja — katso
*Asioiden poistaminen* alta.

#### Stripe-avaimesi, kun kirjaudut sisään

**Avain, jonka yhdistät sovelluksen nykyisessä versiossa, pysyy laitteillasi.** Sovellus
tallentaa sen laitteelle, jolla liität sen, ja käyttää sitä vain Stripen kanssa puhumiseen.
Palvelimemme ei voi lukea eikä käyttää sitä. Avain kulkee palvelimemme kautta vain, jos siirrät
sen toiselle laitteelle, ja silloin se on salattu emmekä voi avata sitä. Tämä pätee tilin
kanssa, vieraana ja ilman tiliä.

- **Asennetussa sovelluksessa** avain on laitteen avainnipussa.
- **Selaimessa myös kirjautuneen artistin avain on nyt kyseisen selaimen omassa
  tallennustilassa.** Se suojaa heikommin kuin avainnippu: sivullamme oleva haitallinen skripti
  voisi lukea avaimen. Käytä selainversiota vain laitteella, johon luotat, ja suosi asennettua
  sovellusta aina kun voit.
- **Toinen laite saa avaimen vain, jos sinä viet sen sinne,** liittämällä tai siirtämällä sen,
  katso alta. Laite, jolla avainta ei ole, pyörittää silti settejä ja näyttää tippisi.
- **Keikkapaikan yhteiskäyttölaite ei koskaan saa avainta.**

#### Mitä säilytämme avaimen sijasta

Jos olet kirjautunut Applella tai Googlella, sovellus luo Stripe-tilillesi **webhookin**, jotta
korttitipit tavoittavat kaikki laitteesi. Se on osoite palvelimellamme, johon Stripe raportoi
maksuista. Säilytämme kustakin bändistä:

- webhookin **allekirjoitussalaisuuden**. Se todistaa, että raportti todella tulee Stripeltä.
  Se ei anna pääsyä Stripe-tilillesi. Säilytämme sen salattuna (salaisuuskohtaisella
  AES-256-avaimella, joka on itsessään Google Cloud KMS:n kietoma);
- tilisi, bändin, webhookin ja sen korvaaman webhookin **tunnisteet** sekä tiedon siitä, onko
  se testi- vai live-tilassa;
- **tippilinkkisi** ja **biisitoivelinkkiesi** tunnisteet, myös aiempien, sekä biisien nimet,
  jotta tunnistamme tipin;
- satunnaisen **merkin**, joka näyttää, mitkä bändeistäsi käyttävät samaa Stripe-tiliä, jotta
  korttipäätteellä tehty maksu lasketaan kerran;
- **milloin** yhdistit, milloin Stripe otti meihin ensimmäisen kerran yhteyttä ja kuinka
  pitkällä olemme vanhempien tippiesi luetteloinnissa.

Yksikään tili ei voi lukea tätä tietuetta, ei edes omasi. Ne osat, joita sovelluksesi
tarvitsee, ovat yllä olevassa taulukossa. Tietue poistuu, kun katkaiset Stripen, poistat bändin
tai poistat tilin.

**Vierastilillä ei ole webhookia, ja kun vieraan avain on enää vain hänen laitteellaan, emme
säilytä siitä tällaista tietuetta.** Korttitippejä saapuu vain, kun sovellus on auki
laitteella, jolla avain on. Tuo laite kysyy tippejä Stripeltä itse ja tallentaa ne vieraan
tilille. Sama koskee kirjautunutta artistia, jonka avain ei salli webhookeja, kunnes hän luo
uuden.

#### Mitä Stripe raportoi meille, myös silloin kun kyse ei ole tipistä

Webhookia ei voi rajata tippeihin. **Stripe raportoi meille jokaisesta loppuun viedystä
kassatapahtumasta ja jokaisesta onnistuneesta maksusta Stripe-tililläsi,** myös niistä, joilla
ei ole mitään tekemistä live.tipsin kanssa. Tällainen raportti voi sisältää sen, mitä Stripe
tietää maksajasta, kuten nimen, sähköpostiosoitteen, summan ja kortin viimeiset numerot.

Palvelimemme lukee jokaisen raportin selvittääkseen, onko kyse tipistä. **Tippi** on maksu
jonkin live.tips-linkkisi kautta tai maksu korttipäätteellä. Korttipäätemaksuissa ei ole
mitään, mikä erottaisi tipin myynnistä, joten **jokainen niistä lasketaan tipiksi**, ilman
nimeä. Kun sovellus ensimmäisen kerran hakee aiemmin maksetut tipit, se katsoo taaksepäin
enintään hetkeen, joka oli kaksi päivää ennen bändin luomista, joten myös korttipäätemyynti
ajalta ennen Stripen yhdistämistä voi näkyä tippeinä. Jos myös myyt jotain korttipäätteellä,
käytä siihen erillistä Stripe-tiliä.

**Kaikesta muusta emme tallenna mitään:** emme nimeä, emme summaa, emme kopiota raportista
emmekä lokimerkintää sen sisällöstä.

Kun yhdistät Stripen, Stripe raportoi myös muutoksesta maksulinkkiisi. Sovellus tekee tuon
muutoksen testatakseen yhteyden, eikä raportissa ole mitään maksajasta.

#### Avaimen siirtäminen toiselle laitteelle

Voit siirtää avaimen kahden sellaisen laitteen välillä, jotka ovat kirjautuneina tilillesi.
Toinen näyttää koodin, toinen skannaa sen. **Avain kulkee palvelimemme kautta salattuna, emmekä
voi avata sitä:** se, millä avain avataan, on vain näytöllä olevassa koodissa, eikä se koskaan
päädy meille. Siirron ollessa auki säilytämme myös bändin ja avainta pyytäneen laitteen
tunnisteet. Salatun avaimen voi noutaa viiden minuutin ajan ja vain sinun tililtäsi. Tietue
poistetaan, kun toinen laite on saanut avaimen, muussa tapauksessa noin 15 minuutin kuluessa.

#### Stripe-avaimet, jotka ovat vielä hallussamme

Sovelluksen aiemmat versiot siirsivät kirjautuneen artistin tai vieraan avaimen
palvelimellemme. Jos yhdistit Stripen sillä tavalla, tämä pätee, kunnes siirryt uuteen
avaimeen, enintään 15. tammikuuta 2027 asti:

- **Avain on edelleen palvelimellamme,** salattuna samalla tavalla kuin allekirjoitussalaisuus.
  Yksikään tili ei voi lukea sitä takaisin, ei edes omasi. Palvelimemme pystyy purkamaan sen
  salauksen.
- **Käytämme sitä vain tavoittaaksemme Stripen puolestasi:** tippilinkkiesi ja
  biisitoivelinkkiesi luomiseen ja muuttamiseen, tippiesi lukemiseen ja webhookin hallintaan,
  jos avain sallii sellaisen. Sovelluksesi tavoittaa Stripen tätä varten palvelimemme kautta.
- **Avaimen mukana säilytämme** tilisi ja bändin tunnisteet sekä tippilinkkisi ja
  biisitoivelinkkisi biisien nimineen. Jos avain salli webhookin, säilytämme myös sen
  tunnisteen ja allekirjoitussalaisuuden.
- **Kun luemme tippejäsi, palvelimemme kohtaa myös muut Stripe-tilisi maksut.** Emme tallenna
  niistä mitään.
- **Palvelimemme ei ota vastaan uusia avaimia.** Sovelluksen aiempi versio ei voi enää yhdistää
  avainta. Lataa sivu uudelleen tai päivitä sovellus, jotta voit yhdistää Stripen; uusi avain
  pysyy silloin laitteellasi.

**Miten tämä päättyy.** Sovellus pyytää sinua luomaan Stripessä uuden avaimen, joka sitten
pysyy laitteellasi. **Viimeinen päivä tälle on 14. tammikuuta 2027**, sama päivä kaikille.
**Heti kun uusi avaimesi on yhdistetty, poistamme oman kopiomme vanhasta.** Poista vanha
avain myös Stripessä; sovellus näyttää sinulle, mikä se on.

**Jos et siirry uuteen avaimeen ajoissa, poistamme tallennetun avaimen 15. tammikuuta
2027.** Kunnes avain on poistettu, se pysyy salattuna, ja käytämme sitä vain yllä kuvatulla
tavalla. Fanit voivat edelleen maksaa sinulle, mutta korttitippejä ei ehkä enää saavu
sovellukseen, ennen kuin yhdistät uuden avaimen. Säilytämme bändin tietueen tippilinkeistä,
ilman avainta, jotta linkkisi tunnistetaan edelleen, kun palaat.

#### Mitä sisäänkirjautuminen muuttaa

Ilman kaunistelua: **kirjautuneella tilillä Stripen ja historiasi välisellä polulla on
live.tips-palvelin.** Emme silti koskaan koske rahaan — korttitippi luodaan Stripe-tiliäsi
vasten, se tilittyy Stripe-saldoosi ja maksetaan ulos Stripe-aikataulusi mukaan.
Sisäänkirjautuminen muuttaa *tietopolkua*, ei *rahapolkua*. Jos et koskaan kirjaudu sisään,
mikään tästä ei koske sinua, ja sovellus puhuu edelleen suoraan osoitteeseen `api.stripe.com`
eikä kenellekään muulle.

#### Laitteen lisääminen QR-koodilla

Laitteen lisäämiseksi näytät QR-koodin laitteelta, joka on jo kirjautuneena. Koodi on
satunnainen, **kertakäyttöinen ja vanhenee kahdessa minuutissa**, eikä uusi laite saa mitään
ennen kuin napautat *vahvista* vanhalla. Niin kauan kuin tämä kättely on auki, säilytämme
koodin, uuden laitteen itselleen antaman nimen ja sen alustan — ja tietue poistetaan, kun koodi
vanhenee. Valokuvattu QR-koodi on hyödytön ilman sinun vahvistusnapautustasi. Laitteen
lisääminen ei koskaan anna sille Stripe-avaintasi.

## Biisitoiveet

Bändi voi kytkeä päälle **biisitoiveet**: fanit valitsevat tällöin biisin artistin listalta ja
voivat halutessaan maksaa nostaakseen sen jonossa ylöspäin. Toive on vain tippi, joka kantaa
mukanaan myös **sen, mitä biisiä** toivottiin — joten sama nimi ja viesti, jotka fani voi liittää
tippiin, koskevat tässäkin, ja se tallennetaan ja säilytetään täsmälleen kuten mikä tahansa muu
tippi (alla). Julkinen jono, jonka fani näkee, näyttää vain **biisikohtaiset summat** — kuinka
paljon biisi on kerännyt ja missä se on — eikä siinä ole **fanien nimiä**. Ilman tiliä koko
biisitoivelista ja sen historia elävät vain laitteella.

## Push-ilmoitukset

Kun olet kirjautunut sisään, sovellus voi lähettää sinulle **push-ilmoituksen** — mutta vain jos
kytket sen päälle laitekohtaisesti ja vasta sen jälkeen, kun laitteesi käyttöjärjestelmä on
myöntänyt luvan. Se on olemassa yhtä asiaa varten: tippi tai biisitoive, joka saapuu **silloin,
kun et pidä settiä**, jotta kuulet tipistä, joka muuten jäisi sinulta huomaamatta. Tippi, joka
saapuu lavasi ollessa live, ei lähetä mitään — katsot sitä jo muutenkin.

Tähän on yksi poikkeus. Jos Stripe-avaimesi on vielä palvelimellamme, lähetämme sinulle myös
**yhden** muistutuksen ennen viimeistä päivää, jona voit luoda uuden, laitteellasi pysyvän
avaimen. Se lähetetään jokaiselle laitteelle, jolla olet kytkenyt ilmoitukset päälle.
Merkitsemme tiliisi, milloin lähetimme sen, jotta et saa sitä kahdesti. Merkintä poistetaan
tilisi mukana.

- Push-ilmoituksen toimittaakseen Googlen **Firebase Cloud Messaging (FCM)** tarvitsee laitteelle
  **push-tokenin**. Applen laitteilla viesti kulkee myös Applen kautta. Säilytämme tokenin ja laitteen käyttöliittymän kielen laitteen omassa
  tietueessa tilisi alla, ja se poistetaan sillä hetkellä, kun kytket ilmoitukset pois, peruutat
  laitteen tai kirjaudut ulos. Kuolleet tokenit karsitaan automaattisesti.
- Itse ilmoitus kertoo, mitä saapui — summan sekä fanin nimen tai biisin nimen, jos hän jätti
  sellaisen. Sama lyhyt lista säilytetään tilisi **ilmoitussyötteessä**, joka on rajattu sataan
  viimeisimpään merkintään, jotta voit selata jälkikäteen, mitä saapui poissa ollessasi.
- Verkossa push-ilmoituksen toimittaminen vaatii pienen **service workerin** sivuston juuressa
  sekä Firebase-viestintä-SDK:n, jonka selaimesi hakee ensimmäisellä kerralla Googlelta
  (`gstatic.com`). Web-push kulkee tämän jälkeen selaimesi oman push-palvelun kautta (Chromella
  se on Googlen). Meille ei tallenneta push-tokenia, ellet ole kytkenyt ilmoituksia päälle.
- **Vierastili ja tilitön laite eivät saa push-ilmoituksia**, koska push tarvitsee tilin, jolle
  toimittaa, ja tokenin, jonka valitsit antaa.

## Missä kaikki tämä fyysisesti sijaitsee

Cloud Firestore, Cloud Functions -funktiomme ja Cloud KMS -avain, joka suojaa yllä mainittuja
salaisuuksia, sijaitsevat **Euroopan unionissa** — tietokanta Googlen `eur3`-monialueella,
funktiot ja avainnippu (key ring) alueella `europe-west1`.

**Firebase Authentication toimii Yhdysvalloissa.** Jos kirjaudut sisään, siellä käsitellään
käyttäjätunnisteesi ja, ellet ole vieras, sähköpostiosoitteesi ja nimesi. Push-ilmoitukset
välittävä Firebase Cloud Messaging voi käsitellä tietoja missä tahansa, missä Googlella on
toimitiloja. Sähköpostimme välittävä Resend säilyttää tietonsa Yhdysvalloissa. Cloudflare ja GitHub
toimivat eri puolilla maailmaa olevien palvelimien kautta.

Nämä siirrot perustuvat **EU:n ja Yhdysvaltojen väliseen tietosuojakehykseen** (EU–US Data Privacy
Framework), jos yhtiö on sertifioitu sen mukaisesti, ja muutoin Euroopan komission
**vakiosopimuslausekkeisiin**, jotka sisältyvät kyseisen yhtiön tietojenkäsittelyehtoihin. Kirjoita
meille, jos haluat tietää, missä niihin voi tutustua.

Google toimii henkilötietojen käsittelijänämme
[Firebasen tietosuoja- ja tietoturvaehtojen](https://firebase.google.com/support/privacy) ja
oman [tietosuojaselosteensa](https://policies.google.com/privacy) mukaisesti. Kuten mikä tahansa
suuri palveluntarjoaja, Google voi käyttää EU:n ulkopuolista infrastruktuuria tukeen ja
tietoturvaan; sitä säätelevät nuo ehdot, emme me. Push-ilmoitukset kulkevat, kun ne on luovutettu
Firebase Cloud Messagingille ja selaimesi tai puhelimesi push-palvelulle, näiden yhtiöiden
infrastruktuurin kautta laitteellesi.

## Stripe

Kun fani maksaa kortilla, hän on **Stripen** kassasivulla, ei meidän. Stripe kerää ja
käsittelee hänen maksutietonsa itsenäisenä rekisterinpitäjänä
[Stripen tietosuojaselosteen](https://stripe.com/privacy) mukaisesti. Me emme koskaan näe
korttinumeroita.

Sovellus käsittelee tippeinä myös samalla Stripe-tilillä vastaanotetut korttipäätemaksut, joten nekin
näkyvät artistin historiassa, ilman nimeä.

Se, miten tippisi tavoittavat sinut, riippuu tilasta:

- **Ilman tiliä** artistin sovellus lukee hänen omat tippinsä Stripestä artistin omalla
  rajoitetulla avaimella — suoraan laitteelta osoitteeseen `api.stripe.com`. **Siinä polussa ei
  ole live.tips-palvelinta.**
- **Kun olet kirjautunut Applella tai Googlella**, Stripe raportoi maksuista palvelimellemme,
  ja tallennamme tipit kyseisen artistin omaan Firestore-historiaan. Laite, jolla avain on,
  lukee tippejä myös itse Stripestä, setin aikana ja aiempien tippien noutamiseksi, ja lähettää
  ne palvelimellemme, joka tallentaa jokaisen tipin kerran. **Tässä tilassa polussa on
  live.tips-palvelin** — tippitiedon osalta, ei koskaan rahan. Fanin nimi ja viesti, jos hän
  jätti sellaisen, kulkevat tipin mukana kyseisen artistin omaan historiaan ja pysähtyvät
  siihen. Säilytämme jokaisen tipin mukana Stripen maksuviitteen.
- **Vieraana** laite lukee tipit suoraan Stripestä ja tallentaa ne vieraan omaan
  Firestore-historiaan.
- **Niin kauan kuin aiempi avain on vielä hallussamme**, sovellus lukee tipit Stripestä
  palvelimemme kautta.

## Välitin — vain jos Revolut, MobilePay tai Monzo on kytketty päälle

Pelkkää Stripeä ilman tiliä käyttävät kokoonpanot eivät koskaan koske tähän.

Revolut, MobilePay ja Monzo eivät tarjoa sovellukselle mitään tapaa vahvistaa, että maksu
tapahtui, joten nuo tipit reititetään pienen avoimen lähdekoodin välittimen kautta, jota
ylläpidämme **Firebasessa** — Cloud Functions ja Firestore alueella `europe-west1`, ja fanin
tippisivu tarjoillaan osoitteesta **`tip.live.tips/t/<id>`**. Se ei koskaan koske rahaan. Jotta
laitteesi voi hallita sivua, sovellus luo Firebase Authenticationiin **anonyymin
käyttäjätunnisteen**, jossa ei ole nimeä eikä sähköpostia. Tässä on kaikki, mitä välitin käsittelee.

### Mitä artisti tallentaa

Tippisivun luominen tallentaa artistin **näyttönimen, hänen julkisen viestinsä, hänen
valuuttansa ja ne maksutunnisteet, jotka hän valitsi julkaista** (hänen Stripe-maksulinkkinsä,
Revolut-käyttäjänimensä, MobilePay Box ID:nsä, Monzo-käyttäjänimensä) ja, jos biisitoiveet ovat
päällä, **hänen julkisen biisilistansa ja sen biisikohtaiset hinnat**. Kaikki tämä on tietoa,
jonka artisti joka tapauksessa tarkoituksella julkaisee faneille.

- **Säilytysaika: tippisivu, jonka takana ei ole tiliä, poistetaan automaattisesti 90 päivän
  käyttämättömyyden jälkeen.** Kirjautuneelle tilille kuuluva tippisivu elää yhtä kauan kuin
  bändi, jolle se kuuluu.
- Artisti voi poistaa sen **välittömästi** sovelluksesta, milloin tahansa.
- Täällä ei kerätä sähköpostiosoitetta, salasanaa, virallista nimeä eikä pankkitietoja.
- Sivun salaisuus säilytetään **vain tiivisteenä**. Emme voisi kertoa sinulle salaisuutta,
  vaikka kysyisit; voimme ainoastaan tarkistaa yhden.

### Mitä fani lähettää

Tippilomake kysyy **summan** ja valinnaisesti **nimen** ja **viestin** — ja biisitoiveen
kohdalla, mikä biisi. Siinä on koko lomake. Ei sähköpostia, ei puhelinnumeroa, ei tiliä. Voit
tipata ilman nimeä ja viestiä; mitään ei tapahdu, jos jätät ne pois. Molemmat voidaan näyttää
näytöllä yleisön edessä, joten älä kirjoita mitään arkaluonteista itsestäsi tai kenestäkään muusta.

Se, minne tuo fanin kirjoittama teksti menee ja kuinka pitkäksi aikaa, riippuu siitä, onko
artisti kirjautunut sisään:

- **Jos tippisivun takana ei ole tiliä**, tippi kirjoitetaan **toimitusjonoon** — yhteen
  dokumenttiin, joka on olemassa vain luovutettavaksi artistin näytölle. Kun näyttö näyttää
  tipin, **artistin laite poistaa tuon dokumentin.** Poisto *on* kuittaus. Jos artistin näyttö
  on poissa verkosta — puhelin lukossa, ei kenttää — tippi **odottaa siinä jonossa noin
  yhden tunnin**, jottei se yksinkertaisesti katoa, ja menee perille sillä hetkellä, kun näyttö
  palaa yhteyteen. Jos kukaan ei palaa yhteyteen, se **poistetaan kenenkään näkemättä**,
  ajastetusti pyyhkäistynä. Tilittömän artistin kohdalla **tuo jono on ainoa paikka, jossa fanin
  kirjoittamaa tekstiä säilytetään palvelimellamme, ja se tyhjennetään noin 70 minuutin
  kuluessa.**
  Tästä on yksi poikkeus: jos artisti siirtää sivun tilille tuona aikana, odottavat tipit
  siirtyvät sen tilin historiaan. Siellä nimet ja viestit poistetaan 24 kuukauden kuluttua.
  Tuplanapautusten tunnistamiseksi säilytämme lisäksi tipistä yksisuuntaisen
  sormenjäljen, kunnes seuraava tippi saapuu tai sivu poistetaan.
- **Jos tippisivu kuuluu kirjautuneelle tilille**, jonoa ei ole. Palvelimemme kirjoittaa tipin
  **suoraan kyseisen artistin omaan historiaan** hänen uid:nsä alle — tämän illan sessioon, jos
  setti on käynnissä, tai bändin omaan arkistoon, jos ei. Siellä se pysyy **niin kauan kuin
  bändikin**, paitsi että **nimesi ja viestisi poistetaan 24 kuukauden kuluttua**. Korttitipit
  tallentuvat samaan historiaan. Artistin maksupalveluntarjoaja pitää omaa kirjanpitoaan.
- Nimesi ja viestisi sijoitetaan myös **maksuviestiin**, joka avautuu Revolutissa,
  MobilePayssa tai Monzossa — juuri siten artisti tietää, kuka tippasi. Nuo yhtiöt käsittelevät
  sen sitten omien tietosuojaselosteidensa mukaisesti.
- Välitin ei pidä **mitään artistien välistä tippikirjanpitoa**. Se ei voi näyttää sinulle,
  meille eikä kenellekään muulle listaa siitä, kuka tippasi kenelle eri artistien kesken.

### IP-osoitteet ja väärinkäytösten torjunta

Avoin lomake, johon kuka tahansa voi lähettää, tarvitsee jonkinlaisen suojan botteja vastaan,
joten:

- IP-osoitteesi lähetetään **Cloudflare Turnstilelle** — tippisivulla ajettavaan
  bottitarkistukseen — sen varmistamiseksi, ettet ole botti. Turnstile on Cloudflaren tuote,
  ja sitä käytetään sellaisen CAPTCHAn sijaan, joka profiloisi sinut. Välitin itse toimii
  Firebasessa. Katso
  [Cloudflaren tietosuojaseloste](https://www.cloudflare.com/privacypolicy/).
- IP-osoitettasi käytetään myös pyyntöjen **rajoittamiseen** (rate limit) — tipin lähettämiseen,
  tippisivun luomiseen, laitteenlisäyskoodin lunastamiseen. Sitä varten säilytämme
  **suolatun kryptografisen tiivisteen IP-osoitteesta**, emme koskaan itse IP-osoitetta, noin
  **kolmen tunnin** ajan, ja sen jälkeen se poistetaan. Suola on palvelimen salaisuus: ilman
  sitä koodi kieltäytyy tallentamasta yhtään mitään sen sijaan, että säilyttäisi tiivisteen,
  joka voitaisiin purkaa.
- **Googlen operatiiviset lokit** tallentavat välittimeen tulevien pyyntöjen tekniset
  tiedot — URL-osoitteen, ajoituksen, statuksen — rajoitetun ajan. Koodimme ei lokita nimiä,
  viestejä, salaisuuksia eikä otsakkeita; muutamassa merkinnässä on tilin tai laitteen sisäinen
  tunniste. Google toimii
  henkilötietojen käsittelijänämme.

### Laskurit

Välitin laskee, **kuinka monta tippiä** tietty tippisivu on välittänyt, jotta voimme
havaita väärinkäytökset ja tietää, käytetäänkö tätä ylipäätään. Se on luku. Se ei sisällä
mitään fanien tietoja.

## Kuka käsittelee mitäkin

| Kuka | Mitä hän saa | Miksi |
| --- | --- | --- |
| **Google (Firebase)** | Tilit, kirjautuneen artistin synkronoidut tiedot, salatun allekirjoitussalaisuuden, Stripe-avaimen, joka on vielä hallussamme (salattuna), avaimen, joka on matkalla kahden laitteen välillä (salattuna, emmekä voi avata sitä), Stripen meille lähettämät raportit, välittimen, push-tokenit ja niiden toimituksen, palvelinlokit | Valinnainen tili, valinnainen välitin ja push-ilmoitukset |
| **Google Cloud KMS** | Avaimet, jotka kietovat allekirjoitussalaisuuden tai Stripe-avaimen, joka on vielä hallussamme (ei koskaan salaisuutta selkokielisenä) | Niiden pitäminen lukukelvottomina levossa |
| **Apple** | Kirjautumisesi, jos käytät Applella kirjautumista, sekä push-ilmoitukset Applen laitteilla | Kirjautuminen ja push-ilmoitukset |
| **Valuuttakurssipalvelut** (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`) | Päivän kursseja pyytävän laitteen IP-osoitteen | Summien näyttäminen yhdessä valuutassa |
| **Stripe** | Fanin maksutiedot itsenäisenä rekisterinpitäjänä; pyynnöt, jotka sovellus tekee artistin avaimella suoraan laitteelta; ja niin kauan kuin aiempi avain on vielä hallussamme, pyynnöt, jotka palvelimemme tekee sillä | Korttitipit |
| **Cloudflare** | Jokaisen tämän sivuston lataajan IP-osoitteen ja user-agentin; yllä kuvatut kävijätilastot; ja fanin IP-osoitteen tippisivun Turnstile-tarkistusta varten. Ja DNS:mme. | Sivuston toimittaminen ja suojaaminen, käyntien laskeminen, bottien pitäminen poissa tippilomakkeelta |
| **Resend** | Kirjautuneelle käyttäjälle lähettämämme viestin sähköpostiosoitteen, nimen ja tekstin | Sähköpostin lähettäminen live.tipsiltä |
| **GitHub** | Tämän sivuston lataajan IP-osoitteen ja user-agentin | Sivuston isännöinti |
| **Selaimesi / puhelimesi push-palvelu** (esim. Googlen Chromella) | Push-tokenin ja ilmoituksen sisällön, jos kytkit ilmoitukset päälle | Push-ilmoitusten toimittaminen |
| **Revolut / MobilePay / Monzo** | Kaiken sen, mitä fani tekee heidän omassa sovelluksessaan, maksuviesti mukaan lukien | Nuo maksutavat |

Emme myy mitään kenellekään, eikä tuolla listalla ole ketään muuta.

## Käsittelyn oikeusperuste, jos sellaista tarvitset (GDPR)

- Pyytämäsi tilin ylläpitäminen, omien tietojesi synkronointi omille laitteillesi,
  Stripe-tilisi yhdistäminen, salatun avaimen välittäminen laitteidesi välillä, aiemman
  Stripe-avaimen säilyttäminen, kunnes siirryt uuteen, välittimen ylläpitäminen artistille,
  joka kytki sen päälle, ja kytkemäsi push-ilmoituksen lähettäminen: artistin kanssa tehdyn
  **sopimuksen täytäntöönpano**, 6 artiklan 1 kohdan b alakohta.
- Fanien tippien ja muiden artistin Stripe-tilillä näkemiemme maksujen osalta päätökset tekee
  artisti, ja me toimimme artistin puolesta. Oikeusperuste on siksi artistin: tavallisesti
  **oikeutettu etu**, 6 artiklan 1 kohdan f alakohta, nähdä saamansa tipit, pitää niistä kirjaa
  ja löytää ne maksujensa joukosta. Nimi ja viesti ovat valinnaisia, ja voit vastustaa
  käsittelyä. Maksuista, jotka eivät ole tippejä, emme tallenna mitään.
- Pyyntörajoitukset, Turnstile, tiivistettyihin IP-osoitteisiin perustuvat kiintiöt ja
  laitteiden peruuttaminen: **oikeutettu etu**, 6 artiklan 1 kohdan f alakohta, estää botteja ja
  petoksia tuhoamasta ilmaista, avointa palvelua ja pitää artistien tilit turvassa.
- Palvelinlokit: **oikeutettu etu** palvelun ylläpitämisessä ja suojaamisessa.
- Kävijätilastot ja satunnaiset itse palvelua koskevat sähköpostit: **oikeutettu etu** tietää,
  käytetäänkö projektia, ja kertoa sen käyttäjille heitä koskevista asioista. Voit vastustaa
  kumpaa tahansa milloin tahansa.

Sinulla ei ole velvollisuutta antaa meille mitään tietoja. Ilman tiliä emme vain voi tarjota
synkronointia, ja ilman Stripe-avainta jollakin laitteistasi sovellus ei voi yhdistää
korttitippejä. Emme tee sinua koskevia automaattisia päätöksiä, joilla on oikeusvaikutuksia tai
muita vastaavalla tavalla merkittäviä vaikutuksia.

## Asioiden poistaminen

Tämä merkitsee enemmän kuin mikään lupaus, jonka voisimme siitä antaa, joten tässä on
tarkalleen se, mitä tänään on olemassa.

- **Stripe-avaimesi**: uloskirjautuminen poistaa sen kyseiseltä laitteelta. Stripen
  katkaiseminen sovelluksessa poistaa sen laitteelta, jolla teet sen; muut laitteesi
  säilyttävät kopionsa, kunnes poistat sen niiltä tai kirjaudut niillä ulos. Vain avaimen
  poistaminen Stripessä lopettaa sen kaikkialla.
- **Webhook**: kun katkaiset Stripen, poistat bändin tai poistat tilisi laitteella, jolla avain
  on, sovellus poistaa webhookin Stripe-tililtäsi. Niin kauan kuin aiempi avain on vielä
  hallussamme, palvelimemme tekee tämän sovelluksen sijasta. Ilman avainta kumpikaan ei voi
  tehdä sitä, ja sovellus kertoo, mitä Stripeen jää sinun poistettavaksesi. Omalta puoleltamme
  poistamme tiedot joka tapauksessa ja torjumme kaiken, mitä Stripe vielä lähettää.
- **Ei tiliä**: poista profiilisi sovelluksessa ja poista sitten sovellus. Jos sinulla oli
  tippisivu, poista se ensin; muuten se poistetaan 90 päivän käyttämättömyyden jälkeen.
- **Bändi**: bändin poistaminen sovelluksessa poistaa sen bändin pilvitiedot — sen asetukset,
  sen allekirjoitussalaisuuden, Stripe-avaimen, joka on vielä hallussamme, sen sessiot, sen
  tippihistorian, sen tippisivun ja sen merkinnät ilmoitussyötteestä — samoin kuin laitteella
  olevan kopion. Tämä valmistuu pian sen jälkeen, kun olet poistanut bändin.
- **Tippisivu**: poista se tai luo se uudelleen sovelluksessa, ja se pyyhitään välittimestä
  heti, kaikki odottavat tipit mukaan lukien.
- **Push-ilmoitukset**: kytke ne pois laitteella, ja sen push-token poistetaan. Ilmoitussyöte
  tyhjenee bändin tai tilin mukana.
- **Laite**: Asetukset → Turvallisuus listaa laitteesi. Voit perua yhden tai kirjautua ulos
  kaikkialta muualta. Kaikkialta muualta uloskirjautuminen päättää muut istunnot; yksittäinen
  peruttu laite kirjataan ulos, kun se on seuraavan kerran verkossa, ja sen Stripe-avain
  poistetaan silloin. Avain voi jäädä varastetulle laitteelle, joten poista kyseinen avain myös
  Stripessä.
- **Koko tilisi**: sovellus poistaa sen tilisi kirjautumisasetuksista, ja samalla poistuvat
  kaikki sen alla olevat bändit, tippisivut, historia ja laitteet, allekirjoitussalaisuudet ja
  mahdollinen Stripe-avain, joka on vielä hallussamme. Muut laitteesi poistuvat sen jälkeen
  tililtä itsestään ja poistavat sen Stripe-avaimet: laite, jolla sovellus on auki, pian sen
  jälkeen, ja suljettu tai verkosta poissa oleva laite silloin, kun seuraavan kerran avaat
  sovelluksen sillä verkkoyhteyden ollessa päällä. Jos et pääse sovellukseen, kirjoita
  osoitteeseen **[contact@live.tips](mailto:contact@live.tips)**, niin teemme sen käsin.
- **Mitä jää joksikin aikaa**: tekniset tiedot, joita tarvitaan poiston loppuun viemiseen, sen
  estämiseen, että muut laitteesi kirjoittaisivat poistettuun tiliin, ja Stripen toistuvien
  viestien ohittamiseen, muutaman päivän ajaksi, sekä mahdolliset tietokannan varmuuskopiot,
  kunnes ne vanhenevat. Artistin omalla Stripe-tilillä olevat tuotteet, hinnat,
  biisitoivelinkit ja maksut kuuluvat artistille ja jäävät sinne; artisti voi kytkeä linkit
  pois päältä Stripessä.
- **Käyttämättömät tilit**: emme poista tiliä automaattisesti siksi, ettei sitä käytetä. Poista se
  itse tai pyydä meitä poistamaan se.

## Jos jokin menee pieleen

Jos hallussamme olevia henkilötietoja paljastuu tavalla, joka aiheuttaa ihmisille riskin, ilmoitamme
siitä Suomen tietosuojaviranomaiselle 72 tunnin kuluessa siitä, kun olemme saaneet asian tietoomme,
ja kerromme siitä asianomaisille ihmisille ja artisteille ilman aiheetonta viivytystä.

## Oikeutesi

Voit pyytää meitä:

- antamaan sinulle **kopion** siitä, mitä säilytämme sinusta, tai **oikaisemaan** sen;
- **poistamaan** sen;
- **rajoittamaan** sen käyttöä siksi aikaa, kun jotakin kysymystä selvitetään;
- luovuttamaan meille antamasi tiedot yleisesti käytetyssä muodossa, jotta voit **siirtää ne muualle**;
- lopettamaan käsittelyn, kun se perustuu oikeutettuun etuun: sinulla on **vastustamisoikeus**.

Kirjoita osoitteeseen **[contact@live.tips](mailto:contact@live.tips)**. Se on maksutonta, ja
vastaamme **kuukauden kuluessa**. Voimme pyytää jotakin, mikä osoittaa, että tiedot ovat sinun.

Voit myös tehdä valituksen asuinpaikkasi tietosuojaviranomaiselle. Suomessa se on
**tietosuojavaltuutetun toimisto**, [tietosuoja.fi](https://tietosuoja.fi/en/),
PL 800, 00531 Helsinki, tietosuoja@om.fi.

Käytännössä suurin osa tästä on jo omissa käsissäsi: artisti voi poistaa tippisivun tai bändin
sovelluksesta milloin tahansa, toimittamatta jääneet fanien tipit tilittömällä sivulla poistetaan
noin tunnin kuluessa,
ellei sivua sitä ennen siirretä tilille, ja jos käytät vain Stripeä etkä koskaan kirjaudu sisään, tippisi eivät ole
koskaan olleetkaan meillä.

## Lapset

live.tips ei ole suunnattu lapsille. Tippisivu on avoinna kenelle tahansa, joten jos lapsi on
jättänyt nimen tai viestin, kirjoita meille, niin autamme poistamaan sen.

## Muutokset

Päivitämme tämän sivun, kun ohjelmisto muuttuu. Jos muutos on sinulle merkityksellinen, sovellus
kertoo siitä, kun avaat sen, ja mahdollisuuksien mukaan ennen kuin muutos tulee voimaan. Emme lähetä
siitä erillisiä sähköposteja, ellei laki sitä edellytä. Koska koko projekti on avointa lähdekoodia,
**tämän selosteen jokainen aiempi versio on julkisessa git-historiassa** — voit katsoa
tarkalleen, mikä muuttui ja milloin.

## Kieli

Tämä seloste julkaistaan kaikilla sivuston tukemilla kielillä helpottaaksemme lukemista. Jos
käännös ja englanninkielinen versio ovat ristiriidassa, **englanninkielinen versio on
alkuperäinen**, mutta eroa ei koskaan käytetä oikeuksiesi kaventamiseen.
