---
title: Persónuverndarstefna
description: live.tips setur engar eigin vafrakökur, er án auglýsinga og án rakningar milli vefsvæða, með aðeins einfalda heimsóknatölfræði án vafrakaka, og virkar alveg án aðgangs. Ef þú kýst að skrá þig inn, þá er hér nákvæmlega hvað er geymt, hvar, af hverjum og hversu lengi.
updated: 2026-12-30
updated_label: Síðast uppfært 30. desember 2026
---

live.tips er þjórfékrukka fyrir listafólk, byggð á opnum hugbúnaði. Hún er rekin af
**Nikita Rabykin**, einstökum forritara í Finnlandi, ekki fyrirtæki. Ef eitthvað hér að neðan skiptir
þig máli, skrifaðu þá á **[contact@live.tips](mailto:contact@live.tips)** — þar er
manneskja á hinum endanum.

Þessi stefna er hreinskilin um leiðinlegu atriðin. Við segjum frekar „við geymum nafnið
þitt svo lengi sem þú heldur hljómsveitinni“ en að halda því fram að við geymum ekkert og
hafa rangt fyrir okkur.

## Stutta útgáfan

- **Aðgangur er valfrjáls.** Appið virkar alveg án aðgangs, og það er enn sjálfgefið. Ef
  þú vilt fá hljómsveitirnar þínar og söguna þína í annað tæki geturðu skráð þig inn — og
  þá er sumt af þessu geymt á þjóni, og meira af því en áður. Hvað er hvað er útlistað hér
  að neðan.
- **Við setjum engar vafrakökur.** Cloudflare, sem ver vefsíðuna, kann að setja stranglega nauðsynlega
  öryggisköku. Greiðslusíður Stripe nota vafrakökur Stripe.
- **Einföld heimsóknatölfræði, og ekkert umfram það.** Við notum Cloudflare Web Analytics
  til að sjá nokkurn veginn hversu margir koma í heimsókn. Það setur engar vafrakökur og
  eltir þig ekki yfir á önnur vefsvæði. Það eru engar auglýsingar.
- **Ef þú skráir þig inn sjáum við netfangið þitt.** Með innskráningu með Apple geturðu
  falið það. Við notum það aðeins til að skrifa þér um þjónustuna sjálfa, aldrei í
  markaðsskyni.
- **Við snertum peningana þína aldrei.** Þjórfé fer beint frá aðdáandanum inn á Stripe-,
  Revolut-, MobilePay- eða Monzo-reikning listamannsins sjálfs. Við erum ekki á þeirri leið.
- **Án aðgangs og með Stripe eingöngu berast lykillinn þinn og þjórféð þitt aldrei til
  live.tips-þjóns.** Ef þú skráir þig inn fer þjórféð þitt í gegnum okkur, svo við getum sett
  það í hin tækin þín. Það er heiðarlegi kostnaðurinn við að skrá sig inn, og hann er
  útlistaður að fullu hér að neðan.
- **Stripe-lykill sem þú tengir í núverandi útgáfu appsins verður áfram í tækjunum þínum,**
  hvort sem þú ert innskráð(ur) eða ekki. Þjónninn okkar getur ekki lesið hann. Lyklar sem
  innskráðir listamenn tengdu í eldri útgáfu eru enn á þjóninum okkar, dulkóðaðir, þar til
  listamaðurinn skiptir yfir eða við eyðum þeim. Sjá *Stripe-lyklar sem við geymum enn*.
- **Ýtitilkynningar eru nýjar, valfrjálsar og aðeins fyrir innskráða aðganga.** Ekkert er
  ýtt í tæki sem kveikti aldrei á þeim, og tæki án aðgangs fær aldrei neina.
- Þjónarnir sem við rekum eru á Firebase hjá Google. Þeir eru til ef listamaður kveikir á
  Revolut, MobilePay eða Monzo — eða ef hann skráir sig inn. Innskráningin sjálf (Firebase
  Authentication) er unnin í **Bandaríkjunum**.

## Hver ber ábyrgð á hverju

- **Við erum ábyrgðaraðili** (sá sem ákveður hvers vegna og hvernig gögn eru notuð) vegna aðganga og
  tækja, vegna öryggis og varna gegn misnotkun, vegna heimsóknatölfræði og vegna tölvupósts um þjónustuna.
- **Listamaðurinn er ábyrgðaraðili vegna þjórfjár frá aðdáendum sínum**: nafnanna,
  skilaboðanna, upphæðanna og lagabeiðnanna. Hið sama gildir um aðrar greiðslur sem Stripe
  tilkynnir okkur um af reikningi listamannsins. Við meðhöndlum hvort tveggja fyrir
  listamanninn, sem vinnsluaðili hans, samkvæmt [vinnslusamningnum](/is/dpa/) okkar. Ef þú ert
  aðdáandi, eða greiddir listamanninum fyrir eitthvað annað, er það listamaðurinn sem svarar
  fyrir gögnin þín. Þú getur haft samband við listamanninn eða okkur; við komum því áleiðis sem
  varðar listamanninn og hjálpum honum að svara.

## Þessi vefsíða

Vefsíðan er kyrrstæð og hýst á **GitHub Pages**. Sem hýsingaraðili fær GitHub IP-tölu og
vafraauðkenni (user-agent) allra sem hlaða síðu — þetta er venjuleg skráning vefþjóns,
hún gerist áður en nokkur kóði frá okkur keyrir, og við getum ekki slökkt á henni. GitHub
vinnur þessi gögn samkvæmt eigin
[persónuverndaryfirlýsingu](https://docs.github.com/en/site-policy/privacy-policies/github-privacy-statement).
Við lesum ekki þessar skrár og GitHub sýnir okkur þær ekki.

Vefsíðan er afhent í gegnum **Cloudflare**, sem sér því einnig IP-tölu og vafraauðkenni
hverrar beiðni og síar burt skaðlega umferð. Til að greina fólk frá vélmennum kann Cloudflare að keyra
litla athugun í vafranum þínum og setja **stranglega nauðsynlega öryggisköku** (til dæmis
`cf_clearance` eða `__cf_bm`). Við getum ekki lesið neitt um þig úr henni.

Fyrir utan skriftur Cloudflare sjálfs fyrir öryggi og hraða hlaða þessar síður **einum hlut frá
öðrum**: litlu Cloudflare Web Analytics-skriftunni sem lýst er hér að neðan. Letur, tákn og myndir eru afhent frá
live.tips sjálfu. Það er ekkert Google Analytics, enginn tag manager, enginn
auglýsingapixill, engin ígrædd viðbót.

### Heimsóknatölfræði

Við notum **Cloudflare Web Analytics** af því að við viljum vita hvort einhver notar þetta
verkefni yfirhöfuð. Það keyrir á þessari vefsíðu og í **vafraútgáfu** appsins, sem er
afhent frá sama veffangi. Það segir okkur, í heildartölum: hversu margar heimsóknirnar
voru, hvaða síður voru opnaðar, frá hvaða vefsvæði heimsókn kom, landið, tegund vafra,
stýrikerfis og tækis, og hversu hratt síðurnar hlóðust. Það er ekki á þjórfjársíðunum sem
aðdáendur opna á `tip.live.tips`.

Það setur engar vafrakökur, geymir ekkert í vafranum þínum og rekur ekki ferðir þínar um
önnur vefsvæði. Við tengjum þessa tölfræði ekki við aðganginn þinn, og hún inniheldur
aldrei þjórféð þitt, Stripe-lykilinn þinn eða neitt sem þú skrifar. Ef þú vilt síður vera
talin(n) með stöðvar efnisvörn sem lokar á `cloudflareinsights.com` þetta, og allt heldur
áfram að virka.

Þessar vefsíður geyma **tvö gildi í `localStorage` vafrans þíns**, bæði sett af þér, bæði læsileg
aðeins frá þessu veffangi, og hvorugt er nokkurn tímann sent neitt (vafraútgáfa appsins geymir meira;
sjá *Fyrsta hátt*):

| Lykill | Hvað hann man |
| --- | --- |
| `lt-landing-theme` | hvort þú valdir ljósa, dökka eða sjálfvirka liti |
| `lt-langbar-dismissed` | að þú lokaðir borðanum „einnig í boði á þínu tungumáli“ |

Að hreinsa vafrageymsluna eyðir þeim. Þau eru ekki vafrakökur, þeim er ekki deilt, og þau
auðkenna engan.

## Appið hefur tvo hætti, og munurinn á þeim er öll sagan

Allt hér að neðan veltur á einni spurningu: **hefur þú skráð þig inn?**

### Fyrsti háttur — enginn aðgangur. Enn sjálfgefið, enn óbreytt.

Appið keyrir **á tæki listamannsins sjálfs**, og allt sem það veit býr þar:

- **Takmarkaði Stripe-lykillinn** er geymdur í lyklakippu tækisins (iOS/macOS Keychain,
  Android Keystore) og er aðeins sendur til `api.stripe.com`. **Í vafraútgáfunni er engin
  lyklakippa:** lykillinn er geymdur í geymslu þess vafra, sem er veikari vörn. Notaðu vafraútgáfuna
  aðeins í tæki sem þú treystir, og veldu frekar uppsett app þar sem þú getur.
- **Þjórfésaga, lotusaga, markmiðið, lagabeiðnalistinn og stillingar appsins** eru geymd í
  staðbundinni geymslu tækisins. Þetta felur í sér nöfnin og skilaboðin sem aðdáendur láta
  fylgja þjórfénu sínu.
- **Fjarlægðu prófílana þína í appinu áður en þú fjarlægir appið sjálft.** Í Apple-tækjum getur lykillinn
  orðið eftir í lyklakippunni þótt appið sé fjarlægt, og á Android getur þitt eigið Google-öryggisafrit
  innihaldið gögn appsins. Þú getur líka afturkallað lykilinn í Stripe hvenær sem er. Það er ekkert
  skýjaafrit hjá okkur.

**Með Stripe eingöngu fáum við aldrei neitt af þessu.** Ef þú kveikir á Revolut, MobilePay eða Monzo er
þjórfjársíða búin til á þjóninum okkar, sjá *Milliliðinn*. Appinu sjálfu fylgir ekkert greiningar-SDK, enginn
hrunskýrslugjafi og enginn auglýsingakóði — ekkert af því, ekki einu sinni óvirkt. Eina
viðbótin er í **vafraútgáfunni**, þar sem síðan sem hleður appinu ber heimsóknatölfræðina
sem lýst er undir *Þessi vefsíða*. (Ýtitilkynningar eru til, en þær eru eiginleiki fyrir
innskráða og eru óvirkar þar til þú kveikir á þeim — sjá *Annan hátt*. Tæki án aðgangs fær
aldrei neina.)

Þrjár skýringar, svo þetta standist nákvæmlega:

- Appið sækir **gjaldmiðlagengi** einu sinni á dag frá opinberum gengis-API-um
  (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`). Þetta eru einfaldar
  beiðnir um opinberan lista yfir gengi. Þær bera engar upplýsingar um þig, listamanninn
  eða nokkurt þjórfé — en, eins og hver önnur vefbeiðni, afhjúpa þær IP-tölu þína
  gagnvart þessum þjónustum.
- Ef þú notar **vafraútgáfu** appsins hleður vafrinn þinn því niður frá kyrrstæðu
  hýsingunni okkar, og heimsóknatölfræðin á þá við (sjá *Þessi vefsíða* hér að ofan).
- Appið inniheldur **Firebase**-hugbúnað Google, sem fer í gang með appinu jafnvel þótt þú skráir þig
  aldrei inn. Vafraútgáfan sækir þann hugbúnað, og vélina sem teiknar appið, frá þjónum Google
  (`gstatic.com`), svo Google sér IP-tölu þína. Google fær ekkert þjórfé og engan Stripe-lykil.

### Annar háttur — þú skráðir þig inn. Þá fara sum gögn úr tækinu, af ásettu ráði.

Að skrá sig inn er meðvituð ákvörðun. Ekkert skráir þig inn fyrir þig, og ekkert í appinu
hættir að virka þótt þú gerir það aldrei. Þú skráir þig inn af því að þú vilt annað tæki:
símann í vasanum og spjaldtölvuna á sviðinu sem sýna sama kvöldið, sömu hljómsveitirnar,
sömu söguna.

Það gengur aðeins upp ef þjónn geymir þær. **Þess vegna gerir hann það, og það er
heiðarlegi kostnaðurinn við annað tækið.**

Þjónninn er **Firebase**, sem er Google. Það eru þrjár leiðir til að eiga aðgang:

- **Innskráning með Apple** eða **innskráning með Google** — Firebase Auth fær það sem
  þjónustuveitandinn afhendir: notandaauðkenni (uid) og, að jafnaði, netfang og nafn. (Hjá
  Apple máttu fela netfangið þitt; Apple gefur okkur þá endurvarpsnetfang í staðinn, og það
  afhendir nafnið þitt aðeins allra fyrsta skiptið sem þú skráir þig inn.)
- **Gestaaðgangur** — nafnlaus aðgangur án netfangs og án nafns. Hann samstillir og hægt er að
  afturkalla hann, en það er ekkert til að endurheimta hann með ef þú týnir tækinu. Hann er uid
  og ekkert annað. Kortaþjórfé virkar öðruvísi hjá gesti, sjá *Stripe-lykillinn þinn þegar þú
  skráir þig inn*, og gestaaðgangur fær engar ýtitilkynningar.

**Við getum séð þetta netfang og nafn.** Þau birtast í Firebase-stjórnborðinu okkar, á
listanum yfir aðganga. Við notum þau til að reka aðganginn þinn og, sjaldan, til að skrifa
þér um þjónustuna sjálfa: vandamál sem snertir þig, mikilvæga breytingu eða spurningu um
hvort þjónustan eigi að halda áfram. Við sendum hvorki markaðsefni né fréttabréf, og við
látum engan fá netfangið nema fyrirtækin sem flytja skilaboðin fyrir okkur (sjá *Hver
vinnur hvað*). Ef þú vilt ekki slíka tölvupósta skaltu segja það í svari og við hættum.

Þegar þú ert innskráð(ur) fær aðgangurinn sitt eigið einkahorn í **Cloud Firestore**
gagnagrunni Google, á `users/<your uid>/`. Öryggisreglurnar veita þessu uid það horn **og
engum öðrum** — enginn annar aðgangur getur lesið það, ekki heldur með því að giska á
vefslóðir. Þar inni er:

| Hvað | Af hverju það er þarna |
| --- | --- |
| **Hljómsveitirnar þínar** — nöfn, landið þar sem þú færð greitt, stillingar þjórfékrukkunnar og greiðsluleiða, orðalag plakatsins, markmið og **lagabeiðnalistinn þinn** | svo hljómsveit sé til í hverju því tæki sem þú skráir þig inn í |
| **Staða Stripe-tengingar hverrar hljómsveitar** — prufuhamur eða raunhamur, tegund lykilsins og síðustu fjórir stafir hans (`rk_live_…wxyz`), hvenær þú tengdir, auðkenni okkar fyrir tenginguna, auðkenni Stripe fyrir vefkrókinn, og hvenær Stripe náði fyrst til okkar | svo hvert tæki geti sýnt hvort kortaþjórfé er tengt |
| **Listi yfir geymt kortaþjórfé** — auðkenni Stripe fyrir hvert þjórfé, hvar í sögunni þinni það er og hvenær við geymdum það, án nafna og án skilaboða | svo þjórfé sem tilkynnt er tvisvar sé geymt einu sinni |
| **Stillingar appsins**, þar með taldar tilkynningastillingarnar þínar | svo tæki sem þú bætir við sé þegar uppsett |
| **Lotuskrár og þjórfésaga** — þar með talin **nöfnin og skilaboðin sem aðdáendur láta fylgja þjórfénu sínu**, og hvaða **lag aðdáandi bað um** | því þessi saga er nákvæmlega það sem þú baðst um að sjá í hinu tækinu |
| **Lifandi lotan** sem er í gangi núna | svo annar skjár geti tengst settinu í kvöld |
| **Tækin þín** — nafnið sem hvert þeirra gefur sér („iPhone Nikita“), stýrikerfi og gerð, tungumál viðmótsins, hvort það er sameiginlegt tæki staðarins, fyrir hvaða hljómsveitir það geymir Stripe-lykil og síðustu fjórir stafir þess lykils, hvort það getur skannað kóða, auðkenni síðasta flutnings lykils yfir á það, hvenær það sást fyrst og síðast, og (ef þú kveiktir á tilkynningum) **ýtitóki** | svo Stillingar → Öryggi geti talið þau upp, svo appið geti sagt þér hvar lykillinn þinn er, svo það geti flutt lykilinn yfir á annað tæki, svo tilkynning berist í rétt tæki á réttu tungumáli, og svo þú getir afturkallað eitt |
| Lítið **prófílskjal** — aðgangsnafnið sem þú valdir, hvaða þjónustuveitanda þú notaðir, hvaða útgáfu skilmálanna þú samþykktir, á hvaða tungumáli og hvenær, og hvenær appið sýndi þér fyrst breytingu á þeim | svo aðgangsvalið geti merkt hann, og svo við vitum hvaða skilmálar gilda um þig |
| **Innskráningarleiðirnar sem þú hélst** síðast þegar þú valdir þær í „Sign out everywhere else“ — auðkennið sem Google eða Apple gaf aðganginum þínum og frá hvaða tíma það gildir | svo aðeins þær geti opnað aðganginn þinn |
| **Bjölluveita** — takmarkaður listi yfir nýleg þjórfé og lagabeiðnir sem bárust meðan ekkert sett var í gangi | svo þú getir náð í það sem þú misstir af |

Og svo það mikilvæga, umbúðalaust: **án aðgangs og með Stripe eingöngu berast nafn og skilaboð
aðdáanda aldrei á þjóninn okkar. Með aðgangi eru þau geymd á þjónum Google undir uid
listamannsins, sem hluti af hans eigin samstilltu sögu** — og, eins og næstu kaflar útskýra,
**er það nú að mestu þjónninn okkar sem skrifar þau þangað.** Enginn annar aðgangur getur lesið
þau, og ekkert er leitt af þeim. Sem rekstraraðili höfum við tæknilegan aðgang að
gagnagrunninum, og við notum hann aðeins til að reka, tryggja og lagfæra þjónustuna. Nöfnin og
skilaboðin eru fjarlægð eftir **24 mánuði**; upphæðirnar haldast svo lengi sem hljómsveitin er
til.

Að skrá sig út setur tækið aftur í staðbundna háttinn. Það eyðir ekki gögnum aðgangsins —
sjá *Að eyða hlutum* hér að neðan.

#### Stripe-lykillinn þinn þegar þú skráir þig inn

**Lykill sem þú tengir í núverandi útgáfu appsins verður áfram í tækjunum þínum.** Appið vistar
hann í tækinu þar sem þú límir hann inn og notar hann aðeins til að tala við Stripe. Þjónninn
okkar getur hvorki lesið hann né notað hann. Lykillinn fer aðeins í gegnum þjóninn okkar ef þú
færir hann yfir í annað tæki, og þá er hann dulkóðaður og við getum ekki opnað hann. Þetta
gildir með aðgangi, sem gestur og án aðgangs.

- **Í uppsettu appi** er lykillinn í lyklakippu tækisins.
- **Í vafra er lykill innskráðs listamanns nú líka í geymslu þess vafra.** Það er veikari vörn
  en lyklakippa: skaðleg skrifta á síðunni okkar gæti lesið hann. Notaðu vafraútgáfuna aðeins í
  tæki sem þú treystir, og veldu frekar uppsett app þar sem þú getur.
- **Annað tæki fær lykilinn aðeins ef þú setur hann þangað,** með því að líma hann inn eða með
  því að færa hann, sjá hér að neðan. Tæki án lykilsins keyrir samt sett og sýnir þjórféð þitt.
- **Sameiginlegt tæki staðarins fær aldrei lykil.**

#### Það sem við geymum í stað lykilsins

Ef þú ert innskráð(ur) með Apple eða Google setur appið upp **vefkrók** (webhook) á
Stripe-reikningnum þínum, svo kortaþjórfé berist í öll tækin þín. Það er vistfang á þjóninum
okkar sem Stripe tilkynnir greiðslur til. Fyrir hverja hljómsveit geymum við:

- **staðfestingarleyndarmál** vefkróksins (signing secret). Það sannar að tilkynning komi
  raunverulega frá Stripe. Það veitir engan aðgang að Stripe-reikningnum þínum. Við geymum það
  dulkóðað (AES-256-lykill fyrir hvert leyndarmál, sem er sjálfur pakkaður inn af Google Cloud
  KMS);
- **auðkenni** aðgangsins þíns, hljómsveitarinnar, vefkróksins og vefkróksins sem hann kom í
  staðinn fyrir, og hvort hann er í prufuham eða raunham;
- auðkenni **þjórféhlekksins** þíns og **lagabeiðnahlekkjanna** þinna, þar með talinna eldri
  hlekkja, með lagaheitunum, svo við getum þekkt þjórfé;
- tilviljanakennt **merki** sem sýnir hverjar af hljómsveitunum þínum deila einum og sama
  Stripe-reikningnum, svo greiðsla um kortalesara sé talin einu sinni;
- **hvenær** þú tengdir, hvenær Stripe náði fyrst til okkar, og hversu langt við erum komin í
  að telja upp eldra þjórféð þitt.

Enginn aðgangur getur lesið þessa færslu, ekki einu sinni þinn eigin. Þeir hlutar sem appið
þitt þarf eru í töflunni hér að ofan. Færslan hverfur þegar þú aftengir Stripe, fjarlægir
hljómsveitina eða eyðir aðganginum.

**Gestaaðgangur hefur engan vefkrók, og þegar lykill gests er aðeins í tæki hans geymum við
enga slíka færslu fyrir hann.** Kortaþjórfé berst aðeins meðan appið er opið í tækinu sem
geymir lykilinn. Það tæki spyr Stripe sjálft og vistar þjórféð í aðgangi gestsins. Hið sama
gildir um innskráðan listamann með lykil sem leyfir ekki vefkróka, þar til hann býr til nýjan.

#### Það sem Stripe tilkynnir okkur, líka þegar það er ekki þjórfé

Ekki er hægt að takmarka vefkrók við þjórfé. **Stripe tilkynnir okkur um öll kaup sem lokið er
á greiðslusíðu og allar greiðslur sem takast á Stripe-reikningnum þínum,** líka þær sem koma
live.tips ekkert við. Slík tilkynning getur innihaldið það sem Stripe veit um greiðandann, svo
sem nafn, netfang, upphæð og síðustu tölustafi korts.

Þjónninn okkar les hverja tilkynningu til að greina hvort um þjórfé er að ræða. **Þjórfé** er
greiðsla í gegnum einn af live.tips-hlekkjunum þínum, eða greiðsla á kortalesara. Greiðslur um
kortalesara bera ekkert með sér sem greinir þjórfé frá sölu, svo **hver einasta þeirra telst
þjórfé**, án nafns. Þegar appið sækir eldra þjórfé í fyrsta sinn leitar það í mesta lagi aftur
til tveggja daga áður en þú bjóst hljómsveitina til, svo sala um kortalesara frá því áður en þú
tengdir Stripe getur líka birst sem þjórfé. Ef þú selur líka hluti með kortalesara skaltu nota
sérstakan Stripe-reikning fyrir það.

**Af öllu öðru geymum við ekkert:** ekkert nafn, enga upphæð, ekkert afrit af tilkynningunni og
enga skráningu í þjónsskrá með innihaldi hennar.

Meðan þú ert að tengja tilkynnir Stripe líka um breytingu á greiðsluhlekknum þínum. Appið gerir
þá breytingu til að prófa tenginguna, og tilkynningin inniheldur ekkert um neinn greiðanda.

#### Að færa lykilinn yfir í annað tæki

Þú getur fært lykilinn milli tveggja tækja sem eru skráð inn á aðganginn þinn. Annað sýnir
kóða, hitt skannar hann. **Lykillinn fer dulkóðaður í gegnum þjóninn okkar, og við getum ekki
opnað hann:** það sem opnar hann er aðeins í kóðanum á skjánum, og það berst aldrei til okkar.
Meðan flutningurinn er opinn geymum við líka auðkenni hljómsveitarinnar og tækisins sem bað um
lykilinn. Hægt er að sækja dulkóðaða lykilinn í fimm mínútur, og aðeins úr aðganginum þínum.
Færslunni er eytt þegar hitt tækið er komið með lykilinn, annars innan um það bil 15 mínútna.

#### Stripe-lyklar sem við geymum enn

Eldri útgáfur appsins færðu lykil innskráðs listamanns eða gests yfir á þjóninn okkar. Ef þú
tengdir Stripe þannig gildir þetta þar til þú skiptir yfir, í síðasta lagi til 15. janúar
2027:

- **Lykillinn er enn á þjóninum okkar,** dulkóðaður á sama hátt og staðfestingarleyndarmálið.
  Enginn aðgangur getur lesið hann til baka, ekki einu sinni þinn eigin. Þjónninn okkar getur
  afkóðað hann.
- **Við notum hann aðeins til að ná í Stripe fyrir þig:** til að búa til og breyta
  þjórféhlekkjunum þínum og lagabeiðnahlekkjunum þínum, til að lesa þjórféð þitt, og til að
  stýra vefkróki þar sem lykillinn leyfir hann. Appið þitt nær í Stripe í gegnum þjóninn okkar
  til þessa.
- **Með lyklinum geymum við** auðkenni aðgangsins þíns og hljómsveitarinnar, og þjórféhlekkinn
  þinn og lagabeiðnahlekkina þína með lagaheitunum. Ef lykillinn leyfði vefkrók geymum við líka
  auðkenni hans og staðfestingarleyndarmál.
- **Þegar við lesum þjórféð þitt rekst þjónninn okkar líka á hinar greiðslurnar á
  Stripe-reikningnum þínum.** Við geymum ekkert af þeim.
- **Þjónninn okkar tekur ekki við nýjum lyklum.** Eldri útgáfa appsins getur ekki lengur tengt
  lykil. Endurhladdu síðuna eða uppfærðu appið til að tengja Stripe; nýi lykillinn er þá áfram í
  tækinu þínu.

**Hvernig þessu lýkur.** Appið mun biðja þig um að búa til nýjan lykil í Stripe, sem verður
síðan áfram í tækinu þínu. **Síðasti dagurinn fyrir þetta er 14. janúar 2027**, sami dagur
fyrir alla. **Um leið og nýi lykillinn þinn er tengdur eyðum við afriti okkar af þeim
gamla.** Eyddu gamla lyklinum líka í Stripe; appið sýnir þér hver hann er.

**Ef þú skiptir ekki yfir í tæka tíð eyðum við geymda lyklinum þann 15. janúar 2027.** Þar
til honum er eytt er lykillinn áfram dulkóðaður, og við notum hann aðeins eins og lýst er
hér að ofan. Aðdáendur geta enn greitt þér, en kortaþjórfé kann að hætta að berast í appið
þar til þú tengir nýjan lykil. Við höldum færslu hljómsveitarinnar um þjórféhlekki, án
lykilsins, svo hlekkirnir þínir þekkist enn þegar þú kemur aftur.

#### Hverju innskráning breytir

Sagt án fegrunar: **fyrir innskráðan aðgang er live.tips-þjónn á leiðinni milli Stripe og
sögunnar þinnar.** Við snertum enn aldrei peningana — kortaþjórfé er stofnað á
Stripe-reikningnum þínum, sest inn á Stripe-innistæðuna þína og er greitt út samkvæmt
Stripe-áætluninni þinni. Það sem innskráning breytir er *gagna*leiðin, ekki *peninga*leiðin. Ef
þú skráir þig aldrei inn á ekkert af þessu við og appið talar enn beint við `api.stripe.com` og
engan annan.

#### Að bæta við tæki með QR-kóða

Til að bæta við tæki sýnir þú QR-kóða úr tæki sem er þegar innskráð. Kóðinn er
tilviljanakenndur, **einnota, og rennur út eftir tvær mínútur**, og nýja tækið fær ekkert fyrr
en þú ýtir á *staðfesta* í því gamla. Meðan þetta handaband stendur yfir geymum við kóðann,
nafnið sem nýja tækið gaf sér og stýrikerfi þess — og færslunni er eytt þegar hún rennur út.
Ljósmyndaður QR-kóði er einskis virði án staðfestingar þinnar. Að bæta við tæki gefur því
aldrei Stripe-lykilinn þinn.

## Lagabeiðnir

Hljómsveit getur kveikt á **lagabeiðnum**: aðdáendur velja þá lag af lista listamannsins
og, valfrjálst, borga til að ýta því ofar í röðina. Beiðni er einfaldlega þjórfé sem ber
líka **hvaða lag** var beðið um — svo sama nafn og skilaboð sem aðdáandi kann að láta fylgja
þjórfé eiga við hér líka, og hún er geymd og varðveitt nákvæmlega eins og hvert annað þjórfé
(hér að neðan). Opinbera röðin sem aðdáandi sér sýnir aðeins **heildartölur á hvert lag** —
hversu mikið lag hefur dregið að sér og hvar það situr — og ber **engin nöfn aðdáenda**. Án
aðgangs búa allur lagabeiðnalistinn og saga hans aðeins í tækinu.

## Ýtitilkynningar

Þegar þú ert innskráð(ur) getur appið sent þér **ýtitilkynningu** — en aðeins ef þú kveikir
á henni, í hverju tæki, og aðeins eftir að stýrikerfi tækisins veitir leyfi. Hún er til
fyrir eitt: þjórfé eða lagabeiðni sem berst **meðan þú ert ekki með sett í gangi**, svo þú
fréttir af þjórfénu sem þú hefðir annars misst af. Þjórfé sem berst meðan sviðið þitt er í
beinni sendir ekkert — þú ert þegar að fylgjast með því.

Á þessu er ein undantekning. Ef þjónninn okkar geymir enn Stripe-lykilinn þinn sendum við
þér líka **eina** áminningu, fyrir síðasta daginn til að búa til nýjan lykil sem verður
áfram í tækinu þínu. Hún fer í hvert tæki þar sem þú kveiktir á tilkynningum. Við skráum hjá
aðgangnum þínum hvenær við sendum hana, svo þú fáir hana ekki tvisvar. Þeirri skráningu er
eytt með aðgangnum þínum.

- Til að afhenda ýtitilkynningu þarf **Firebase Cloud Messaging (FCM)** hjá Google
  **ýtitóka** fyrir tækið. Í Apple-tækjum fara skilaboðin einnig í gegnum Apple. Við geymum tókann, og
  tungumál viðmóts tækisins, á færslu tækisins sjálfs undir aðgangnum þínum, og honum er eytt um leið og
  þú slekkur á tilkynningum, afturkallar tækið eða skráir þig út. Dauðir tókar eru grisjaðir sjálfkrafa.
- Tilkynningin sjálf segir hvað barst — upphæð, og nafn aðdáanda eða titil lags ef hann
  skildi eitthvað eftir. Sami stutti listinn er geymdur í **bjölluveitu** aðgangsins þíns,
  takmarkaður við nýjustu hundrað færslurnar, svo þú getir flett til baka gegnum það sem
  barst meðan þú varst í burtu.
- Á vefnum þarf til að afhenda ýtitilkynningu litla **þjónustuvinnu (service worker)** í
  rót síðunnar og Firebase-skilaboða-SDK, sem vafrinn þinn sækir frá Google (`gstatic.com`)
  í fyrsta sinn. Ýtitilkynning á vef er svo borin af ýtiþjónustu vafrans þíns sjálfs (fyrir
  Chrome er það þjónusta Google). Enginn ýtitóki er geymdur hjá okkur nema þú
  hafir kveikt á tilkynningum.
- **Gestaaðgangur og tæki án aðgangs fá engar ýtitilkynningar**, því ýtitilkynning þarf
  aðgang sem við getum afhent á og tóka sem þú kaust að gefa.

## Hvar allt þetta býr í raun og veru

Cloud Firestore, Cloud Functions-föllin okkar og Cloud KMS-lykillinn sem ver leyndarmálin hér
að ofan eru hýst í **Evrópusambandinu** — gagnagrunnurinn í `eur3` fjölsvæðinu hjá Google,
föllin og lyklahringurinn í `europe-west1`.

**Firebase Authentication keyrir í Bandaríkjunum.** Ef þú skráir þig inn er notandaauðkennið þitt unnið
þar og, nema þú sért gestur, netfangið þitt og nafnið þitt. Firebase Cloud Messaging, sem flytur
ýtitilkynningar, kann að vinna gögn hvar sem Google er með aðstöðu. Resend, sem flytur tölvupóstinn
okkar, geymir gögn sín í Bandaríkjunum. Cloudflare og GitHub starfa um þjóna víða um heim.

Þessi flutningur byggist á **persónuverndarramma ESB og Bandaríkjanna (EU–US Data Privacy Framework)** þar
sem fyrirtækið er vottað, en annars á **stöðluðum samningsákvæðum** framkvæmdastjórnar Evrópusambandsins í
gagnavinnsluskilmálum þess fyrirtækis. Skrifaðu okkur ef þú vilt vita hvar hægt er að lesa þau.

Google kemur
fram sem vinnsluaðili okkar samkvæmt
[persónuverndar- og öryggisskilmálum Firebase](https://firebase.google.com/support/privacy)
og eigin [persónuverndarstefnu](https://policies.google.com/privacy). Eins og allir stórir
þjónustuveitendur kann Google að nýta innviði utan ESB vegna stuðnings og öryggis; það fer
eftir þeim skilmálum, ekki okkur. Ýtitilkynningar, þegar þær hafa verið afhentar Firebase
Cloud Messaging og ýtiþjónustu vafrans þíns eða símans, ferðast yfir innviði þeirra
fyrirtækja til að ná til tækisins þíns.

## Stripe

Þegar aðdáandi borgar með korti er hann á greiðslusíðu **Stripe**, ekki okkar. Stripe
safnar og vinnur greiðslugögn hans sem sjálfstæður ábyrgðaraðili samkvæmt
[persónuverndarstefnu Stripe](https://stripe.com/privacy). Við sjáum aldrei kortanúmer.

Appið lítur einnig á greiðslur um kortalesara á sama Stripe-reikningi sem þjórfé, svo þær greiðslur
birtast, án nafns, í sögu listamannsins.

Hvernig þjórféð þitt berst þér fer eftir hættinum:

- **Án aðgangs** les app listamannsins hans eigið þjórfé frá Stripe með takmarkaða lyklinum
  hans sjálfs — beint úr tækinu til `api.stripe.com`. **Það er enginn live.tips-þjónn á
  þeirri leið.**
- **Þegar þú ert innskráð(ur) með Apple eða Google** tilkynnir Stripe þjóninum okkar um
  greiðslur, og við vistum þjórféð í eigin Firestore-sögu listamannsins. Tæki sem geymir
  lykilinn les líka þjórfé frá Stripe sjálft, meðan á setti stendur og til að ná í eldra
  þjórfé, og sendir það á þjóninn okkar, sem geymir hvert þjórfé einu sinni. **Í þessum hætti
  er live.tips-þjónn á leiðinni** — fyrir þjórfégögnin, aldrei fyrir peningana. Nafn og
  skilaboð aðdáanda, ef hann skildi eitthvað eftir, ferðast með þjórfénu inn í eigin sögu
  listamannsins og stöðvast þar. Með hverju þjórfé geymum við tilvísun Stripe í greiðsluna.
- **Sem gestur** les tækið þjórféð beint frá Stripe og vistar það í eigin Firestore-sögu
  gestsins.
- **Meðan við geymum enn eldri lykil** les appið þjórfé frá Stripe í gegnum þjóninn okkar.

## Milliliðurinn — aðeins ef kveikt er á Revolut, MobilePay eða Monzo

Uppsetningar sem nota eingöngu Stripe og eru án aðgangs snerta þetta aldrei.

Revolut, MobilePay og Monzo bjóða enga leið fyrir app til að staðfesta að greiðsla hafi
átt sér stað, svo það þjórfé er leitt í gegnum lítinn millilið með opnum kóða sem við
rekum á **Firebase** — Cloud Functions og Firestore í `europe-west1`, og þjórfjársíða
aðdáandans afhent frá **`tip.live.tips/t/<id>`**. Hann snertir aldrei peninga. Til að
tækið þitt geti stýrt síðunni býr appið til **nafnlaust notandaauðkenni** í Firebase Authentication, án
nafns og án netfangs. Hér er allt sem hann meðhöndlar.

### Hvað listamaðurinn geymir

Þegar þjórfjársíða er búin til geymir hún **birtingarnafn listamannsins, opinber skilaboð
hans, gjaldmiðil hans og þau greiðsluauðkenni sem hann kaus að birta** (Stripe-þjórféhlekk
hans, Revolut-notandanafn, MobilePay Box ID, Monzo-notandanafn), og, ef kveikt er á
lagabeiðnum, **opinbera lagalistann hans og verðið á hvert lag**. Þetta eru allt
upplýsingar sem listamaðurinn er hvort eð er vísvitandi að birta aðdáendum.

- **Varðveisla: þjórfjársíðu sem enginn aðgangur stendur að baki er eytt sjálfkrafa eftir
  90 daga án virkni.** Þjórfjársíða sem tilheyrir innskráðum aðgangi lifir jafn lengi og
  hljómsveitin sem hún tilheyrir.
- Listamaðurinn getur eytt þessu **samstundis** úr appinu, hvenær sem er.
- Ekkert netfang, ekkert lykilorð, ekkert lögheiti og engar bankaupplýsingar eru teknar
  hér.
- Leyndarmál síðunnar er **aðeins geymt sem tætigildi (hash)**. Við gætum ekki sagt þér
  leyndarmálið þótt þú spyrðir; við getum aðeins athugað hvort eitt sé rétt.

### Hvað aðdáandi sendir

Þjórfjárformið biður um **upphæð**, og valfrjálst **nafn** og **skilaboð** — og, fyrir
lagabeiðni, **hvaða lag**. Það er allt formið. Ekkert netfang, ekkert símanúmer, enginn
aðgangur. Þú getur gefið þjórfé án nafns og án skilaboða; ekkert gerist þótt þú sleppir þeim. Hvort
tveggja kann að birtast á skjá frammi fyrir áhorfendum, svo vinsamlegast skrifaðu ekkert viðkvæmt um þig
eða aðra.

Hvert sá texti sem aðdáandinn skrifar fer, og hversu lengi, fer eftir því hvort
listamaðurinn er innskráður:

- **Ef enginn aðgangur stendur að baki þjórfjársíðunni** er þjórféð skrifað í
  **afhendingarröð** — eitt stakt skjal sem er til þess eins að vera afhent skjá
  listamannsins. Þegar skjárinn sýnir þjórféð **eyðir tæki listamannsins því skjali.**
  Eyðingin *er* kvittunin. Ef skjár listamannsins er ótengdur — sími læstur, ekkert samband
  — **bíður þjórféð í þeirri röð í um eina klukkustund**, svo það glatist ekki
  einfaldlega, og fer yfir um leið og skjárinn tengist aftur. Ef enginn tengist aftur er því
  **eytt ólesnu**, sópað burt samkvæmt áætlun. Fyrir listamann án aðgangs er **sú röð eini
  staðurinn þar sem texti frá aðdáanda er geymdur á þjóninum okkar, og hún er hreinsuð innan um 70
  mínútna.**
  Ein undantekning er á þessu: ef listamaðurinn flytur síðuna inn á aðgang á þeim tíma flyst
  þjórféð sem bíður í sögu þess aðgangs. Þar eru nöfn og skilaboð fjarlægð eftir 24 mánuði.
  Til að greina tvísmelli geymum við líka einstefnufingrafar af þjórfé þar til næsta þjórfé
  berst eða síðunni er eytt.
- **Ef þjórfjársíðan tilheyrir innskráðum aðgangi** er engin röð. Þjónninn okkar skrifar
  þjórféð **beint inn í hans eigin sögu listamannsins** undir hans uid — inn í lotu
  kvöldsins ef sett er í gangi, eða inn í eigið safn hljómsveitarinnar ef ekki. Þar situr
  það **svo lengi sem hljómsveitin er til**, nema hvað **nafnið þitt og skilaboðin eru fjarlægð eftir 24
  mánuði**. Þjórfé með korti er geymt í sömu sögu. Greiðsluþjónusta listamannsins heldur sínar eigin
  skrár.
- Nafn þitt og skilaboð eru einnig sett inn í **greiðsluskýringuna** sem opnast í Revolut,
  MobilePay eða Monzo — þannig veit listamaðurinn hver gaf þjórfé. Þau fyrirtæki vinna það
  síðan samkvæmt eigin persónuverndarstefnum.
- Milliliðurinn geymir **enga þjórfésögu þvert á listamenn**. Hann getur ekki sýnt þér,
  okkur eða nokkrum öðrum lista yfir hver gaf hverjum þjórfé.

### IP-tölur og varnir gegn misnotkun

Opið form sem hver sem er getur sent í þarf einhverja vörn gegn vélmennum, þess vegna:

- IP-tala þín er send til **Cloudflare Turnstile** — vélmennavarnar sem keyrir á
  þjórfjársíðunni — til að staðfesta að þú sért ekki vélmenni. Turnstile er vara frá
  Cloudflare og er notuð í stað CAPTCHA sem greinir þig. Milliliðurinn sjálfur keyrir á
  Firebase. Sjá
  [persónuverndarstefnu Cloudflare](https://www.cloudflare.com/privacypolicy/).
- IP-talan þín er einnig notuð til að **takmarka tíðni** beiðna — að senda þjórfé, að búa
  til þjórfjársíðu, að leysa inn kóða til að bæta við tæki. Það sem við geymum í þeim
  tilgangi er **saltað dulkóðunarlegt tætigildi (hash) af IP-tölunni**, aldrei IP-talan
  sjálf, í um **þrjár klukkustundir**, og því er svo eytt. Saltið er leyndarmál þjónsins:
  án þess neitar kóðinn að geyma nokkuð yfirhöfuð, frekar en að geyma tætigildi sem hægt
  væri að snúa við.
- **Rekstrarskrár Google** skrá tæknileg atriði beiðna til milliliðarins — vefslóð,
  tímasetningu, stöðu — í takmarkaðan tíma. Kóðinn okkar skráir engin nöfn, engin skilaboð, engin
  leyndarmál og enga hausa; örfáar færslur bera innra auðkenni aðgangs eða tækis. Google kemur fram sem
  vinnsluaðili okkar.

### Teljarar

Milliliðurinn telur **hversu mörg þjórfé** tiltekin þjórfjársíða hefur miðlað, svo við
getum komið auga á misnotkun og vitað hvort þetta er yfirhöfuð notað. Þetta er tala. Hún
inniheldur engin gögn um aðdáendur.

## Hver vinnur hvað

| Hver | Hvað þeir fá | Af hverju |
| --- | --- | --- |
| **Google (Firebase)** | Aðgangar, samstillt gögn innskráðs listamanns, dulkóðaða staðfestingarleyndarmálið, Stripe-lykill sem við geymum enn (dulkóðaður), lykill á leið milli tveggja tækja (dulkóðaður, og við getum ekki opnað hann), tilkynningarnar sem Stripe sendir okkur, milliliðurinn, ýtitókar og afhending, þjónsskrár | Valfrjálsi aðgangurinn, valfrjálsi milliliðurinn og ýtitilkynningar |
| **Google Cloud KMS** | Lyklarnir sem pakka inn staðfestingarleyndarmáli eða Stripe-lykli sem við geymum enn (aldrei leyndarmálið á berum stöfum) | Að halda þeim ólæsilegum í hvíld |
| **Apple** | Innskráningin þín, ef þú notar innskráningu með Apple, og ýtitilkynningar í Apple-tækjum | Innskráning og ýtitilkynningar |
| **Gengisþjónustur** (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`) | IP-tala tækisins sem biður um gengi dagsins | Að sýna upphæðir í einum gjaldmiðli |
| **Stripe** | Greiðslugögn aðdáandans, sem sjálfstæður ábyrgðaraðili; beiðnirnar sem appið gerir með lykli listamannsins, beint úr tækinu; og, meðan við geymum enn eldri lykil, beiðnirnar sem þjónninn okkar gerir með honum | Þjórfé með korti |
| **Cloudflare** | IP-tala og vafraauðkenni allra sem hlaða þessari vefsíðu; heimsóknatölfræðin sem lýst er hér að ofan; og IP-tala aðdáandans, vegna Turnstile-athugunar á þjórfjársíðunni. Og DNS-inn okkar. | Að afhenda og verja vefsíðuna, telja heimsóknir og halda vélmennum frá þjórfjárforminu |
| **Resend** | Netfang, nafn og texti skilaboða sem við sendum innskráðum notanda | Að senda tölvupóst frá live.tips |
| **GitHub** | IP-tala og vafraauðkenni allra sem hlaða þessari vefsíðu | Hýsing vefsíðunnar |
| **Ýtiþjónusta vafrans þíns / símans** (t.d. Google fyrir Chrome) | Ýtitóki og innihald tilkynningarinnar, ef þú kveiktir á tilkynningum | Að afhenda ýtitilkynningar |
| **Revolut / MobilePay / Monzo** | Allt sem aðdáandinn gerir í þeirra eigin appi, greiðsluskýringin meðtalin | Þessar greiðsluleiðir |

Við seljum engum neitt, og það er enginn annar á þeim lista.

## Lagagrundvöllur, ef þú þarft slíkan (GDPR)

- Að reka aðgang sem þú baðst um, að samstilla þín eigin gögn í þín eigin tæki, að tengja
  Stripe-reikninginn þinn, að koma dulkóðuðum lykli á milli tækjanna þinna, að geyma eldri
  Stripe-lykil þar til þú skiptir yfir, að reka milliliðinn fyrir listamann sem kveikti á
  honum, og að senda ýtitilkynningu sem þú kveiktir á: **framkvæmd samnings** við listamanninn,
  b-liður 1. mgr. 6. gr.
- Um þjórfé aðdáenda, og um aðrar greiðslur sem við sjáum á Stripe-reikningi listamanns, tekur
  listamaðurinn ákvarðanirnar og við komum fram fyrir hann. Lagagrundvöllurinn er því
  listamannsins: að jafnaði **lögmætir hagsmunir**, f-liður 1. mgr. 6. gr., af því að sjá og
  skrá þjórféð sem hann fær og af því að finna það meðal greiðslna sinna. Nafn og skilaboð eru
  valfrjáls, og þú getur andmælt. Af greiðslum sem eru ekki þjórfé geymum við ekkert.
- Tíðnitakmarkanir, Turnstile, kvótar byggðir á tættum IP-tölum og afturköllun tækja:
  **lögmætir hagsmunir**, f-liður 1. mgr. 6. gr., af því að verja ókeypis og opna þjónustu fyrir eyðileggingu af
  völdum vélmenna og svika, og af því að halda aðgöngum listafólks öruggum.
- Þjónsskrár: **lögmætir hagsmunir** af því að reka og tryggja öryggi þjónustunnar.
- Heimsóknatölfræði og stöku tölvupóstar um þjónustuna sjálfa: **lögmætir hagsmunir** af
  því að vita hvort verkefnið er notað og að segja notendum þess frá því sem snertir þá. Þú
  getur andmælt hvoru sem er, hvenær sem er.

Þér er ekki skylt að veita okkur nein gögn. Án aðgangs getum við einfaldlega ekki boðið
samstillingu, og án Stripe-lykils í einhverju tækja þinna getur appið ekki tengt kortaþjórfé.
Við tökum engar sjálfvirkar ákvarðanir um þig sem hafa réttaráhrif eða snerta þig á
sambærilegan hátt að verulegu leyti.

## Að eyða hlutum

Þetta skiptir meira máli en nokkurt loforð sem við gætum gefið um það, svo hér er nákvæmlega
það sem er til í dag.

- **Stripe-lykillinn þinn**: útskráning eyðir honum úr því tæki. Að aftengja Stripe í appinu
  eyðir honum úr tækinu sem þú gerir það í; hin tækin þín halda sínu afriti þar til þú
  fjarlægir það þar eða skráir þig út. Aðeins það að eyða lyklinum í Stripe bindur enda á hann
  alls staðar.
- **Vefkrókurinn**: þegar þú aftengir Stripe, fjarlægir hljómsveit eða eyðir aðganginum þínum í
  tæki sem geymir lykilinn fjarlægir appið vefkrókinn af Stripe-reikningnum þínum. Meðan við
  geymum enn eldri lykil gerir þjónninn okkar þetta í staðinn. Án lykils getur hvorugt þeirra
  það, og appið segir þér hvað er eftir í Stripe sem þú þarft að eyða. Við eyðum okkar hlið í
  öllum tilvikum, og vísum frá öllu sem Stripe sendir enn.
- **Enginn aðgangur**: fjarlægðu prófílana þína í appinu og fjarlægðu síðan appið. Ef þú varst með
  þjórfjársíðu skaltu eyða henni fyrst; annars er henni eytt eftir 90 daga án virkni.
- **Hljómsveit**: að fjarlægja hljómsveit í appinu eyðir skýjagögnum þeirrar hljómsveitar —
  stillingum hennar, staðfestingarleyndarmáli hennar, Stripe-lykli sem við geymum enn, lotum,
  þjórfésögu, þjórfjársíðu og færslum hennar í bjölluveitunni — ásamt afritinu í tækinu. Þessu
  lýkur skömmu eftir að þú fjarlægir hana.
- **Þjórfjársíða**: eyddu henni eða endurgerðu hana í appinu og henni er samstundis eytt
  hjá milliliðnum, ásamt öllu þjórfé sem bíður afhendingar.
- **Ýtitilkynningar**: slökktu á þeim í tæki og ýtitóka þess er eytt. Bjölluveitan hreinsast
  með hljómsveitinni eða aðgangnum.
- **Tæki**: Stillingar → Öryggi telja upp tækin þín. Þú getur afturkallað eitt, eða skráð þig
  út alls staðar annars staðar. Það að skrá sig út alls staðar annars staðar bindur enda á
  hinar loturnar; stakt afturkallað tæki er skráð út næst þegar það tengist netinu, og
  Stripe-lykli þess er þá eytt. Stolið tæki kann að halda lyklinum, svo eyddu þeim lykli líka í
  Stripe.
- **Allur aðgangurinn þinn**: appið eyðir honum, úr innskráningarstillingum aðgangsins þíns,
  ásamt öllum hljómsveitum, þjórfjársíðum, sögu og tækjum undir honum,
  staðfestingarleyndarmálunum og hverjum þeim Stripe-lykli sem við geymum enn. Hin tækin þín
  fara þá sjálfkrafa út af aðganginum og eyða Stripe-lyklum hans: tæki þar sem appið er opið,
  skömmu síðar; tæki þar sem það er lokað eða sem er án nettengingar, þegar þú opnar appið þar
  næst með nettengingu. Ef þú kemst ekki inn í appið skaltu skrifa á
  **[contact@live.tips](mailto:contact@live.tips)** og við gerum það í höndunum.
- **Það sem verður eftir um tíma**: tæknilegar færslur sem þarf til að ljúka eyðingunni, til að
  koma í veg fyrir að hin tækin þín skrifi í aðgang sem hefur verið eytt og til að hunsa
  endurtekin skilaboð frá Stripe, í nokkra daga, og öryggisafrit af gagnagrunninum, ef einhver
  eru, þar til þau renna út. Vörur, verð, lagabeiðnahlekkir og greiðslur á Stripe-reikningi
  listamannsins sjálfs tilheyra listamanninum og verða þar áfram; listamaðurinn getur slökkt á
  hlekkjunum í Stripe.
- **Ónotaðir aðgangar**: við eyðum ekki aðgangi sjálfkrafa vegna þess að hann er ekki notaður. Eyddu honum
  sjálf(ur), eða biddu okkur um það.

## Ef eitthvað fer úrskeiðis

Ef persónuupplýsingar sem við geymum verða berskjaldaðar á þann hátt að fólki stafi hætta af tilkynnum
við það finnska persónuverndaryfirvaldinu innan 72 klukkustunda frá því að við verðum þess vör, og við
látum þá einstaklinga og listamenn sem málið varðar vita án ótilhlýðilegrar tafar.

## Réttindi þín

Þú getur beðið okkur um að:

- láta þig fá **afrit** af því sem við geymum um þig, eða **leiðrétta** það;
- **eyða** því;
- **takmarka** hvernig við notum það meðan leyst er úr álitamáli;
- afhenda gögnin sem þú lést okkur fá á algengu sniði, svo þú getir **flutt þau annað**;
- hætta, þar sem við byggjum á lögmætum hagsmunum: þú hefur **andmælarétt**.

Skrifaðu á **[contact@live.tips](mailto:contact@live.tips)**. Það er ókeypis, og við svörum **innan eins
mánaðar**. Við kunnum að biðja um eitthvað sem sýnir að gögnin séu þín.

Þú getur líka kvartað til persónuverndaryfirvalda þar sem þú býrð. Í Finnlandi er það **embætti
umboðsmanns persónuverndar** (Office of the Data Protection Ombudsman),
[tietosuoja.fi](https://tietosuoja.fi/en/), P.O. Box 800, 00531 Helsinki, tietosuoja@om.fi.

Í reynd er flest af þessu þegar í þínum höndum: listamaður getur eytt þjórfjársíðu eða hljómsveit úr
appinu hvenær sem er, óafhent þjórfé frá aðdáendum á síðu án aðgangs er hreinsað burt innan um
klukkustundar,
nema síðan sé fyrst flutt inn á aðgang, og ef þú notar eingöngu Stripe og skráir þig aldrei inn höfum við aldrei haft þjórféð þitt
yfirhöfuð.

## Börn

live.tips beinist ekki að börnum. Þjórfjársíða er opin öllum, svo ef barn hefur skilið eftir nafn eða
skilaboð skaltu skrifa okkur og við hjálpum til við að fjarlægja það.

## Breytingar

Við uppfærum þessa síðu þegar hugbúnaðurinn breytist. Ef breyting skiptir þig máli lætur appið þig
vita þegar þú opnar það, og áður en breytingin tekur gildi þegar við getum. Við sendum ekki sérstaka
tölvupósta um það, nema lög krefjist þess af okkur. Þar sem allt verkefnið er opinn
hugbúnaður er **hver einasta fyrri útgáfa þessarar stefnu í opinberri git-sögu** — þú
getur borið nákvæmlega saman hvað breyttist og hvenær.

## Tungumál

Þessi stefna er birt á öllum tungumálum sem vefsíðan styður, til hægðarauka. Ef þýðing og
enska útgáfan stangast á, **er enska útgáfan frumtextinn**, en munurinn er aldrei notaður til að skerða
réttindi þín.
