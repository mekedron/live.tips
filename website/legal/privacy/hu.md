---
title: Adatvédelmi tájékoztató
description: A live.tips nem helyez el saját sütiket, nincsenek benne hirdetések és webhelyeken átívelő nyomkövetés, csak alapvető, sütimentes látogatottsági statisztika, és fiók nélkül is működik. Ha úgy döntesz, hogy bejelentkezel, itt pontosan leírjuk, mi tárolódik, hol, ki által és mennyi ideig.
updated: 2026-12-30
updated_label: Utoljára frissítve 2026. december 30-án
---

A live.tips egy nyílt forráskódú borravalós persely előadóknak. **Nikita Rabykin**
üzemelteti, egy Finnországban élő magánszemély fejlesztő, nem cég. Ha az alábbiakból bármi fontos neked,
írj a **[contact@live.tips](mailto:contact@live.tips)** címre — ott egy ember olvassa.

Ez a tájékoztató őszinte az unalmas részekkel kapcsolatban is. Inkább mondjuk azt, hogy
„a nevedet addig őrizzük meg, ameddig megtartod a zenekart", mint hogy azt állítsuk, semmit
sem tárolunk, és tévedjünk.

## A rövid változat

- **A fiók opcionális.** Az alkalmazás fiók nélkül is működik, és továbbra is ez az
  alapbeállítás. Ha a zenekaraidat és az előzményeidet egy második készüléken is látni
  akarod, bejelentkezhetsz — és akkor ezek egy része egy szerveren tárolódik, méghozzá több,
  mint korábban. Hogy melyik melyik, azt alább leírjuk.
- **Mi nem helyezünk el sütiket.** A Cloudflare, amely az oldalt védi, elhelyezhet egy feltétlenül
  szükséges biztonsági sütit. A Stripe saját fizetési oldalai a Stripe sütijeit használják.
- **Alapvető látogatottsági statisztika, és semmi több.** A Cloudflare Web Analytics szolgáltatást
  használjuk, hogy lássuk, nagyjából hányan látogatnak ide. Nem helyez el sütiket, és nem követ
  téged más webhelyekre. Hirdetések nincsenek.
- **Ha bejelentkezel, láthatjuk az e-mail-címedet.** Az Apple-lel való bejelentkezéskor
  elrejtheted. Csak arra használjuk, hogy magáról a szolgáltatásról írjunk neked, marketingre soha.
- **A pénzedhez soha nem nyúlunk.** A borravaló egyenesen a rajongótól az előadó saját
  Stripe-, Revolut-, MobilePay- vagy Monzo-fiókjába megy. Nincs live.tips-egyenleg, soha.
- **Ha nincs fiókod, és csak a Stripe-ot használod, a kulcsod és a borravalóid soha nem jutnak
  el live.tips-szerverre.** Ha bejelentkezel, a borravalóid rajtunk keresztül mennek, hogy
  rátehessük őket a többi készülékedre. Ez a bejelentkezés őszinte ára, és alább teljes
  egészében leírjuk.
- **Az a Stripe-kulcs, amelyet az alkalmazás jelenlegi verziójában csatlakoztatsz, a
  készülékeiden marad,** akár be vagy jelentkezve, akár nem. A szerverünk nem tudja elolvasni.
  Azok a kulcsok, amelyeket bejelentkezett előadók egy korábbi verzióban csatlakoztattak,
  titkosítva még mindig a szerverünkön vannak, amíg az előadó át nem áll új kulcsra, vagy mi
  nem töröljük őket. Lásd: *Stripe-kulcsok, amelyek még nálunk vannak*.
- **A push-értesítések újak, opcionálisak, és csak bejelentkezett fiókoknak szólnak.** Semmit
  nem küldünk push formájában olyan készülékre, amely soha nem kapcsolta be őket, egy fiók
  nélküli készülék pedig egyáltalán soha nem kap ilyet.
- Az általunk üzemeltetett szerverek a Google Firebase platformján futnak. Akkor van rájuk
  szükség, ha egy előadó bekapcsolja a Revolutot, a MobilePayt vagy a Monzót — vagy ha
  bejelentkezik. Magát a bejelentkezést (Firebase Authentication) az **Egyesült Államokban**
  dolgozzák fel.

## Ki miért felel

- **Mi vagyunk az adatkezelő** (vagyis az, aki eldönti, miért és hogyan használják fel az adatokat) a
  fiókok és a készülékek, a biztonság és a visszaélések elleni védelem, a látogatottsági
  statisztika, valamint a szolgáltatásról szóló e-mailek esetében.
- **A rajongók borravalói esetében az előadó az adatkezelő**: a nevek, az üzenetek, az összegek
  és a dalkérések tekintetében. Ugyanez érvényes azokra az egyéb fizetésekre, amelyeket a
  Stripe az előadó fiókjából jelent nekünk. Mindkettőt az előadó nevében, adatfeldolgozójaként
  kezeljük, az [Adatfeldolgozási megállapodásunk](/hu/dpa/) szerint. Ha rajongó vagy, vagy
  másért fizettél az előadónak, az adataidért az előadó felel. Fordulhatsz az előadóhoz vagy
  hozzánk; ami az előadót érinti, azt továbbítjuk neki, és segítünk neki válaszolni.

## Ez a weboldal

Az oldal statikus, és a **GitHub Pages** szolgáltatáson fut. Tárhelyszolgáltatóként a GitHub
megkapja mindenki IP-címét és böngészőjének user-agent adatát, aki betölt egy oldalt — ez a
szokásos webszerver-naplózás, még azelőtt történik, hogy bármelyik kódunk lefutna, és nem
tudjuk kikapcsolni. A GitHub a saját
[adatvédelmi nyilatkozata](https://docs.github.com/en/site-policy/privacy-policies/github-privacy-statement)
alapján kezeli ezeket. Mi nem olvassuk ezeket a naplókat, és a GitHub nem is mutatja meg őket nekünk.

Az oldal a **Cloudflare** hálózatán keresztül jut el hozzád, amely ezért szintén látja minden kérés
IP-címét és a böngésző user-agent adatát, és kiszűri a rosszindulatú forgalmat. Hogy az embereket
megkülönböztesse a botoktól, a Cloudflare lefuttathat egy kis ellenőrzést a böngésződben, és
elhelyezhet egy **feltétlenül szükséges biztonsági sütit** (például `cf_clearance` vagy `__cf_bm`).
Mi ebből semmit nem tudunk kiolvasni rólad.

A Cloudflare saját biztonsági és gyorsító szkriptjein túl ezek az oldalak **egyetlen dolgot töltenek be mástól**: a Cloudflare Web
Analytics alább leírt kis szkriptjét. A betűtípusok, az ikonok és a képek magáról a live.tips-ről
érkeznek. Nincs Google Analytics, nincs tag manager, nincs hirdetési pixel, nincs beágyazott
widget.

### Látogatottsági statisztika

Azért használjuk a **Cloudflare Web Analytics** szolgáltatást, mert tudni szeretnénk, használja-e
egyáltalán valaki ezt a projektet. Ezen a weboldalon és az alkalmazás **böngészős változatában**
fut, amelyet ugyanarról a címről szolgálunk ki. Összesített számokban megmutatja: hány látogatás
volt, mely oldalakat nyitották meg, melyik webhelyről érkezett egy látogatás, az országot, a
böngésző, a rendszer és a készülék típusát, valamint azt, milyen gyorsan töltődtek be az oldalak. A
borravalóoldalakon, amelyeket a rajongók a `tip.live.tips` címen nyitnak meg, nincs jelen.

Nem helyez el sütiket, semmit nem tárol a böngésződben, és nem követ téged más webhelyeken. Ezt a
statisztikát nem kapcsoljuk össze a fiókoddal, és soha nem tartalmazza a borravalóidat, a
Stripe-kulcsodat vagy bármit, amit beírsz. Ha nem szeretnéd, hogy beleszámoljunk, egy olyan
tartalomblokkoló, amely letiltja a `cloudflareinsights.com` címet, leállítja, és minden más működik
tovább.

Ezek a weboldalak **két értéket tárolnak a böngésződ `localStorage` tárhelyén**, mindkettőt te állítod be,
mindkettő csak erről a címről olvasható, és egyiket sem küldjük soha sehova (az alkalmazás böngészős
változata többet tárol; lásd *Első mód*):

| Kulcs | Mire emlékszik |
| --- | --- |
| `lt-landing-theme` | hogy világos, sötét vagy automatikus színeket választottál |
| `lt-langbar-dismissed` | hogy bezártad az „elérhető a te nyelveden is" sávot |

A böngésző tárhelyének törlésével ezek is eltűnnek. Nem sütik, nem osztjuk meg őket, és senkit
sem azonosítanak.

## Az alkalmazásnak két üzemmódja van, és a különbség maga a lényeg

Minden, ami következik, egyetlen kérdésen múlik: **bejelentkeztél-e?**

### Első mód — nincs fiók. Továbbra is ez az alapértelmezett, továbbra is változatlan.

Az alkalmazás **az előadó saját készülékén fut**, és minden, amit tud, ott él:

- A **Stripe korlátozott kulcsa** a készülék kulcstárában tárolódik (iOS/macOS Keychain,
  Android Keystore), és kizárólag az `api.stripe.com` címre küldjük el. **A böngészős változatban
  nincs kulcstár:** a kulcs az adott böngésző saját tárhelyén van, ami gyengébb védelem. A böngészős
  változatot csak olyan készüléken használd, amelyben megbízol, és ahol lehet, válaszd inkább a
  telepített alkalmazást.
- A **borravalók előzményei, a munkamenetek előzményei, a cél, a dalkéréslista és az alkalmazás
  beállításai** a készülék helyi tárhelyén tárolódnak. Ide tartoznak azok a nevek és üzenetek is,
  amelyeket a rajongók a borravalójukhoz csatolnak.
- **Mielőtt eltávolítod az alkalmazást, távolítsd el benne a profiljaidat.** Apple-készülékeken a
  kulcs az eltávolítás után is a kulcstárban maradhat, Androidon pedig a saját Google biztonsági
  mentésed tartalmazhatja az alkalmazás adatait. A kulcsot bármikor vissza is vonhatod a Stripe-ban. A
  mi oldalunkon nincs felhőalapú biztonsági mentés.

**Ha csak a Stripe-ot használod, ebből mi soha semmit nem kapunk meg.** Ha bekapcsolod a Revolutot, a
MobilePayt vagy a Monzót, a szerverünkön létrejön egy borravalóoldal, lásd *A továbbító*. Maga az alkalmazás analitikai SDK, összeomlásjelentő és
hirdetési kód nélkül készül — egyáltalán nincs benne ilyen, még kikapcsolva sem. Az egyetlen
kiegészítés a **böngészős változatban** van, ahol az alkalmazást betöltő oldal tartalmazza az *Ez a
weboldal* részben leírt látogatottsági statisztikát. (A push-értesítések léteznek, de
bejelentkezéshez kötött funkció, és ki vannak kapcsolva, amíg be nem kapcsolod őket — lásd *Második
mód*. Egy fiók nélküli készülék soha nem kap ilyet.)

Három pontosítás, hogy ez pontosan igaz maradjon:

- Az alkalmazás naponta egyszer lekéri a **devizaárfolyamokat** nyilvános árfolyam-API-król
  (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`). Ezek egyszerű kérések egy
  nyilvános árfolyamlistáért. Nem hordoznak semmilyen információt rólad, az előadóról vagy
  bármelyik borravalóról — de mint minden webes kérés, felfedik az IP-címedet ezeknek a
  szolgáltatásoknak.
- Ha az alkalmazás **böngészős változatát** használod, a böngésződ a mi statikus tárhelyünkről
  tölti le, és a látogatottsági statisztika erre is vonatkozik (lásd fentebb: *Ez a weboldal*).
- Az alkalmazás tartalmazza a Google **Firebase** szoftverét, amely az alkalmazással együtt akkor is
  elindul, ha soha nem jelentkezel be. A böngészős változat ezt a szoftvert és az alkalmazást
  megrajzoló motort a Google szervereiről (`gstatic.com`) tölti be, így a Google látja az
  IP-címedet. Borravalót és Stripe-kulcsot nem kap.

### Második mód — bejelentkeztél. Ekkor egyes adatok szándékosan elhagyják a készüléket.

A bejelentkezés tudatos döntés. Semmi nem jelentkeztet be helyetted, és az alkalmazásból semmi
nem szűnik meg működni, ha soha nem teszed meg. Azért jelentkezel be, mert egy második
készüléket szeretnél: a zsebedben lévő telefont és a színpadon lévő táblagépet, amelyek ugyanazt
az estét, ugyanazokat a zenekarokat, ugyanazokat az előzményeket mutatják.

Ez csak akkor működik, ha egy szerver őrzi őket. **Így hát őrzi is, és ez a második készülék
őszinte ára.**

A szerver a **Firebase**, vagyis a Google. Háromféleképpen lehet fiókod:

- **Bejelentkezés Apple-lel** vagy **bejelentkezés Google-lel** — a Firebase Auth megkapja
  azt, amit a szolgáltató átad: egy felhasználói azonosítót (uid), és általában egy e-mail-címet
  és egy nevet. (Az Apple-nél elrejtheted az e-mail-címedet; ilyenkor az Apple egy továbbító
  címet ad nekünk helyette, a nevedet pedig csak a legelső bejelentkezéskor adja át.)
- **Vendégfiók** — névtelen fiók e-mail-cím és név nélkül. Szinkronizál, és vissza lehet vonni,
  de semmi sincs, amivel visszaszerezhető lenne, ha elveszíted a készüléket. Ez egy uid, és
  semmi több. A kártyás borravaló egy vendégnél másképp működik, lásd: *A Stripe-kulcsod,
  amikor bejelentkezel*, és egy vendégfiók nem kap push-értesítéseket.

**Ezt az e-mail-címet és nevet láthatjuk.** Megjelennek a Firebase-konzolunkban, a fiókok
listájában. A fiókod működtetésére használjuk őket, és ritkán arra, hogy magáról a szolgáltatásról
írjunk neked: egy téged érintő problémáról, egy fontos változásról, vagy azzal a kérdéssel, hogy
folytatódjon-e a szolgáltatás. Nem küldünk marketinget vagy hírlevelet, és a címet senkinek nem
adjuk át, kivéve azokat a cégeket, amelyek az üzenetet kézbesítik nekünk (lásd *Ki mit dolgoz
fel*). Ha nem kérsz ilyen e-maileket, írd meg válaszban, és abbahagyjuk.

Amint bejelentkeztél, a fiók saját, privát sarkot kap a Google **Cloud Firestore**
adatbázisában, a `users/<your uid>/` útvonalon. A biztonsági szabályok ezt a sarkot ehhez az
uid-hez rendelik, **és senki máshoz** — semmilyen másik fiók nem tudja elolvasni, URL-kitalálást
is beleértve. Ami benne van:

| Mi | Miért van ott |
| --- | --- |
| A **zenekaraid** — nevek, az ország, ahol a pénzt kapod, a borravalós persely és a fizetési módok beállításai, a plakát szövege, célok és a **dalkéréslistád** | hogy egy zenekar minden készüléken létezzen, amelyen bejelentkezel |
| Az **egyes zenekarok Stripe-kapcsolatának állapota** — teszt vagy éles, a kulcs fajtája és utolsó négy karaktere (`rk_live_…wxyz`), mikor csatlakoztattad, a kapcsolat nálunk használt azonosítója, a webhook Stripe-azonosítója, és hogy a Stripe mikor ért el minket először | hogy minden készülék meg tudja mutatni, csatlakoztatva van-e a kártyás borravaló |
| A **tárolt kártyás borravalók listája** — az egyes borravalók Stripe-azonosítója, az, hogy hol vannak az előzményeidben, és mikor tároltuk el őket, nevek és üzenetek nélkül | hogy a kétszer jelentett borravalót csak egyszer tároljuk |
| **Az alkalmazás beállításai**, beleértve az értesítési beállításaidat | hogy egy újonnan hozzáadott készülék már be legyen állítva |
| **Munkamenet-bejegyzések és borravalóelőzmények** — beleértve **azokat a neveket és üzeneteket, amelyeket a rajongók a borravalójukhoz csatolnak**, és bármely **dalt, amelyet egy rajongó kért** | mert pontosan ezt az előzményt akartad látni a másik készüléken |
| Az éppen futó **élő munkamenet** | hogy egy második képernyő is csatlakozhasson a ma esti fellépéshez |
| A **készülékeid** — a név, amit mindegyik ad magának („Nikita iPhone-ja"), a platformja és a modellje, a felület nyelve, hogy helyszíni közös készülék-e, mely zenekarokhoz van rajta Stripe-kulcs, és annak a kulcsnak az utolsó négy karaktere, be tud-e olvasni egy kódot, a rá történt legutóbbi kulcsátvitel azonosítója, mikor láttuk először és utoljára, és (ha bekapcsoltad az értesítéseket) egy **push token** | hogy a Beállítások → Biztonság fel tudja sorolni őket, hogy az alkalmazás meg tudja mondani neked, hol van a kulcsod, hogy át tudja vinni a kulcsot egy másik készülékre, hogy egy értesítés a megfelelő nyelven a megfelelő készülékre érkezzen, és vissza tudj vonni egyet |
| Egy kis **profildokumentum** — a választott fióknév, az, hogy melyik szolgáltatót használtad, a feltételek melyik változatát fogadtad el, milyen nyelven és mikor, valamint hogy az alkalmazás mikor mutatta meg neked először a feltételek változását | hogy a fiókváltó fel tudja címkézni, és hogy tudjuk, mely feltételek vonatkoznak rád |
| A **megtartott bejelentkezési módok**, amelyeket legutóbb itt választottál ki: „Sign out everywhere else” — az azonosító, amelyet a Google vagy az Apple adott a fiókodnak, és hogy mióta érvényes | hogy csak ezek nyithassák meg a fiókodat |
| Egy **értesítési lista** — a közelmúltbeli borravalók és dalkérések felső korláttal ellátott listája, amelyek akkor érkeztek, amikor nem futott fellépés | hogy utólag át tudd nézni, mi maradt le |

És most a lényeg, kertelés nélkül: **fiók nélkül, kizárólag Stripe használatával a rajongó neve
és üzenete soha nem jut el a szerverünkre. Fiókkal viszont a Google szerverein tárolódnak, az
előadó uid-je alatt, az adott előadó saját szinkronizált előzményeinek részeként**, és — ahogy
a következő szakaszok elmagyarázzák — **immár többnyire a mi szerverünk az, ami odaírja őket.**
Semmilyen másik fiók nem tudja elolvasni őket, és semmit nem vezetünk le belőlük.
Üzemeltetőként technikai hozzáférésünk van az adatbázishoz, és ezt csak a szolgáltatás
működtetésére, védelmére és javítására használjuk. A neveket és az üzeneteket **24 hónap** után
eltávolítjuk; az összegek addig maradnak, ameddig a zenekar.

A kijelentkezés visszateszi a készüléket a helyi üzemmódba. A fiók adatait nem törli — lásd
*Dolgok törlése* alább.

#### A Stripe-kulcsod, amikor bejelentkezel

**Az a kulcs, amelyet az alkalmazás jelenlegi verziójában csatlakoztatsz, a készülékeiden
marad.** Az alkalmazás azon a készüléken menti el, amelyen beilleszted, és csak arra használja,
hogy a Stripe-pal kommunikáljon. A szerverünk nem tudja elolvasni és nem tudja használni. A
kulcs csak akkor halad át a szerverünkön, ha átviszed egy másik készülékre, és akkor titkosítva
van, és nem tudjuk megnyitni. Ez fiókkal, vendégként és fiók nélkül is így van.

- **Telepített alkalmazásban** a kulcs a készülék kulcstárában van.
- **Böngészőben immár a bejelentkezett előadó kulcsa is az adott böngésző saját tárhelyén
  van.** Ez gyengébb védelem, mint a kulcstár: egy kártékony szkript az oldalunkon ki tudná
  olvasni. A böngészős változatot csak olyan készüléken használd, amelyben megbízol, és ahol
  lehet, válaszd inkább a telepített alkalmazást.
- **Egy másik készülék csak akkor kapja meg a kulcsot, ha te ráteszed,** beillesztéssel vagy
  átvitellel, lásd alább. Egy kulcs nélküli készülék is futtatja a fellépéseket, és mutatja a
  borravalóidat.
- **Egy helyszíni közös készülék soha nem kap kulcsot.**

#### Mit őrzünk a kulcs helyett

Ha az Apple-lel vagy a Google-lel vagy bejelentkezve, az alkalmazás beállít egy **webhookot** a
Stripe-fiókodban, hogy a kártyás borravalók minden készülékedre eljussanak. Ez egy cím a
szerverünkön, amelyre a Stripe a fizetéseket jelenti. Minden zenekarhoz a következőket őrizzük:

- a webhook **aláírási titkát**. Ez bizonyítja, hogy egy jelentés valóban a Stripe-tól jön. Nem
  ad hozzáférést a Stripe-fiókodhoz. Titkosítva tároljuk (egy titkonkénti AES-256 kulccsal,
  amelyet magát a Google Cloud KMS zár le);
- a fiókod, a zenekar, a webhook és az általa leváltott webhook **azonosítóit**, valamint azt,
  hogy teszt- vagy éles módban van-e;
- a **borravalós linked** és a **dalkérési linkjeid** azonosítóit, a korábbiakat is beleértve,
  a dalok címével együtt, hogy felismerjünk egy borravalót;
- egy véletlenszerű **jelölést**, amely megmutatja, hogy mely zenekaraid használják ugyanazt a
  Stripe-fiókot, hogy egy kártyaolvasós fizetést egyszer számoljunk;
- azt, hogy **mikor** csatlakoztál, mikor ért el minket először a Stripe, és meddig jutottunk a
  régebbi borravalóid listázásában.

Ezt a bejegyzést egyetlen fiók sem tudja elolvasni, még a tiéd sem. Azok a részek, amelyekre az
alkalmazásodnak szüksége van, a fenti táblázatban vannak. A bejegyzés törlődik, amikor
leválasztod a Stripe-ot, eltávolítod a zenekart vagy törlöd a fiókot.

**Egy vendégfióknak nincs webhookja, és amint egy vendég kulcsa már csak a saját készülékén
van, nem őrzünk hozzá ilyen bejegyzést.** A kártyás borravalók csak addig érkeznek meg, amíg az
alkalmazás nyitva van azon a készüléken, amelyen a kulcs van. Ez a készülék maga kérdezi le a
Stripe-ot, és a borravalókat a vendég fiókjába menti. Ugyanez érvényes arra a bejelentkezett
előadóra, akinek a kulcsa nem engedélyezi a webhookokat, amíg létre nem hoz egy újat.

#### Mit jelent nekünk a Stripe, akkor is, ha nem borravaló

Egy webhookot nem lehet a borravalókra korlátozni. **A Stripe minden befejezett fizetési
folyamatot és minden sikeres fizetést jelent nekünk a Stripe-fiókodból,** azokat is, amelyeknek
semmi közük a live.tips-hez. Egy ilyen jelentés tartalmazhatja azt, amit a Stripe a fizető
félről tud, például egy nevet, egy e-mail-címet, egy összeget és egy kártya utolsó számjegyeit.

A szerverünk minden jelentést elolvas, hogy megállapítsa, borravaló-e. **Borravaló** az a
fizetés, amely valamelyik live.tips-linkeden keresztül érkezik, vagy amely kártyaolvasón
történik. A kártyaolvasós fizetésekben semmi sincs, ami a borravalót megkülönböztetné egy
eladástól, ezért **mindegyikük borravalónak számít**, név nélkül. Amikor az alkalmazás először
lekéri a korábbi borravalókat, legfeljebb a zenekar létrehozását két nappal megelőző időpontig
tekint vissza, így a Stripe csatlakoztatása előtti kártyaolvasós eladások is megjelenhetnek
borravalóként. Ha árulsz is valamit kártyaolvasóval, használj arra külön Stripe-fiókot.

**Minden másból semmit nem tárolunk:** se nevet, se összeget, se másolatot a jelentésről, se
olyan naplóbejegyzést, amely a tartalmát őrizné.

Csatlakoztatás közben a Stripe a fizetési linked egy módosítását is jelenti. Ezt a módosítást
az alkalmazás végzi, hogy ellenőrizze a kapcsolatot, és a jelentés semmit nem tartalmaz fizető
félről.

#### A kulcs átvitele egy másik készülékre

A kulcsot átviheted két olyan készülék között, amely be van jelentkezve a fiókodba. Az egyik
megjelenít egy kódot, a másik beolvassa. **A kulcs titkosítva halad át a szerverünkön, és nem
tudjuk megnyitni:** ami megnyitja, az csak a képernyőn lévő kódban van, és soha nem jut el
hozzánk. Amíg az átvitel nyitva van, a zenekar és a kérő készülék azonosítóját is tároljuk. A
titkosított kulcs öt percig kérhető le, és csak a te fiókodból. A bejegyzés törlődik, amikor a
másik készülék megkapta a kulcsot, egyébként körülbelül 15 percen belül.

#### Stripe-kulcsok, amelyek még nálunk vannak

Az alkalmazás korábbi verziói egy bejelentkezett előadó vagy egy vendég kulcsát a
szerverünkre vitték. Ha így csatlakoztattad a Stripe-ot, a következők érvényesek, amíg át
nem állsz új kulcsra, de legkésőbb 2027. január 15-ig:

- **A kulcs még a szerverünkön van,** ugyanúgy titkosítva, mint az aláírási titok. Egyetlen
  fiók sem tudja visszaolvasni, még a tiéd sem. A szerverünk vissza tudja fejteni.
- **Csak arra használjuk, hogy a nevedben elérjük a Stripe-ot:** a borravalós linkjeid és a
  dalkérési linkjeid létrehozására és módosítására, a borravalóid kiolvasására, és egy webhook
  kezelésére, ha a kulcs megengedi. Az alkalmazásod ehhez a szerverünkön keresztül éri el a
  Stripe-ot.
- **A kulccsal együtt őrizzük** a fiókod és a zenekar azonosítóit, valamint a borravalós
  linkedet és a dalkérési linkjeidet a dalok címével. Ha a kulcs engedélyezett webhookot, annak
  azonosítóját és aláírási titkát is őrizzük.
- **Amikor kiolvassuk a borravalóidat, a szerverünk a Stripe-fiókod többi fizetésével is
  találkozik.** Ezekből semmit nem tárolunk.
- **A szerverünk nem fogad új kulcsokat.** Az alkalmazás egy korábbi verziója már nem tud
  kulcsot csatlakoztatni. A Stripe csatlakoztatásához töltsd be újra az oldalt, vagy frissítsd
  az alkalmazást; az új kulcs ekkor a készülékeden marad.

**Hogyan ér véget.** Az alkalmazás meg fog kérni, hogy hozz létre egy új kulcsot a
Stripe-ban, amely azután a készülékeden marad. **Az utolsó nap erre 2027. január 14.**,
mindenkinek ugyanaz a nap. **Amint az új kulcsod csatlakoztatva van, töröljük a régiről
nálunk lévő másolatot.** Töröld a régi kulcsot a Stripe-ban is; az alkalmazás megmutatja,
melyik az.

**Ha nem állsz át időben, 2027. január 15-én töröljük a tárolt kulcsot.** Amíg nem töröltük,
a kulcs titkosítva marad, és csak a fent leírt módon használjuk. A rajongók továbbra is
tudnak fizetni neked, de előfordulhat, hogy a kártyás borravalók nem érkeznek meg többé az
alkalmazásba, amíg nem csatlakoztatsz egy új kulcsot. A zenekar borravalós linkjeinek
nyilvántartását a kulcs nélkül megőrizzük, hogy a linkjeidet akkor is felismerjük, amikor
visszatérsz.

#### Mit változtat a bejelentkezés

Eufemizmus nélkül kimondva: **egy bejelentkezett fiók esetében van egy live.tips-szerver a
Stripe és az előzményeid közötti útvonalban.** A pénzhez továbbra sem nyúlunk soha — egy
kártyás borravaló a te Stripe-fiókodban jön létre, a te Stripe-egyenlegedre kerül, és a te
Stripe-ütemterved szerint fizetik ki. Amit a bejelentkezés megváltoztat, az az *adat* útvonala,
nem a *pénzé*. Ha soha nem jelentkezel be, ebből semmi nem vonatkozik rád, és az alkalmazás
továbbra is egyenesen az `api.stripe.com` címmel és senki mással nem kommunikál.

#### Készülék hozzáadása QR-kóddal

Készülék hozzáadásához egy már bejelentkezett készüléken jeleníted meg a QR-kódot. A kód
véletlenszerű, **egyszer használható, és két perc alatt lejár**, az új készülék pedig semmit
nem kap, amíg a régin rá nem koppintasz a *megerősítés* gombra. Amíg ez a kézfogás nyitva van,
tároljuk a kódot, az új készülék által magának adott nevet és a platformját — és a bejegyzés
törlődik, amikor lejár. Egy lefényképezett QR-kód semmit sem ér a megerősítő koppintásod
nélkül. Egy készülék hozzáadásával az soha nem kapja meg a Stripe-kulcsodat.

## Dalkérések

Egy zenekar bekapcsolhatja a **dalkéréseket**: a rajongók ekkor kiválasztanak egy dalt az előadó
listájáról, és opcionálisan fizethetnek azért, hogy feljebb tolják a sorban. A kérés csupán egy
borravaló, amely azt is hordozza, hogy **melyik dalt** kérték — így ugyanaz a név és üzenet,
amelyet egy rajongó a borravalóhoz csatolhat, itt is érvényes, és pontosan úgy tárolódik és
őrződik meg, mint bármely más borravaló (lásd lentebb). A nyilvános sor, amelyet egy rajongó lát,
csak a **dalonkénti összegeket** mutatja — mennyit hozott egy dal, és hol áll —, és **nem
tartalmaz rajongói neveket**. Fiók nélkül az egész dalkéréslista és annak előzményei kizárólag a
készüléken élnek.

## Push-értesítések

Amikor be vagy jelentkezve, az alkalmazás küldhet neked **push-értesítést** — de csak akkor, ha
készülékenként bekapcsolod, és csak azután, hogy a készüléked operációs rendszere engedélyt ad
rá. Egyetlen dologért létezik: egy borravaló vagy egy dalkérés, amely akkor érkezik, **amikor nem
futtatsz fellépést**, hogy értesülj arról a borravalóról, amely különben lemaradt volna. Egy
borravaló, amely akkor érkezik, amikor a színpadod élőben van, semmit nem küld — hiszen már úgyis
nézed.

Van egy kivétel. Ha a szerverünk még őrzi a Stripe-kulcsodat, küldünk neked **egy**
emlékeztetőt is, még az utolsó nap előtt, ameddig létrehozhatsz egy új kulcsot, amely a
készülékeden marad. Minden olyan készülékre megérkezik, amelyen bekapcsoltad az
értesítéseket. A fiókodban feljegyezzük, mikor küldtük el, hogy ne kapd meg kétszer. A
feljegyzést a fiókoddal együtt töröljük.

- A push kézbesítéséhez a Google **Firebase Cloud Messaging (FCM)** szolgáltatásának egy **push
  tokenre** van szüksége a készülékhez. Apple-készülékeken az üzenet az Apple-ön is áthalad. A tokent és a készülék felületének nyelvét a készülék
  saját bejegyzésén tároljuk a fiókod alatt, és abban a pillanatban töröljük, amint kikapcsolod az
  értesítéseket, visszavonod a készüléket, vagy kijelentkezel. Az elhalt tokeneket automatikusan
  kigyomláljuk.
- Maga az értesítés megmondja, mi érkezett — egy összeget, és egy rajongó nevét vagy egy dal
  címét, ha hagyott ilyet. Ugyanez a rövid lista megmarad a fiókod **értesítési listájában**,
  legfeljebb a legutóbbi száz bejegyzésre korlátozva, hogy visszagörgethesd, mi érkezett, amíg
  távol voltál.
- A weben egy push kézbesítéséhez egy kis **service worker** kell az oldal gyökerében, valamint a
  Firebase üzenetküldő SDK-ja, amelyet a böngésződ első alkalommal a Google-től (`gstatic.com`)
  tölt le. A webes pusht ezután a böngésződ saját push-szolgáltatása szállítja (a Chrome esetében
  ez a Google-é). Push tokent nem tárolunk nálunk, hacsak be nem kapcsoltad az értesítéseket.
- **Egy vendégfiók és egy fiók nélküli készülék nem kap pusht**, mert egy pushhoz olyan fiók
  kell, amelynek kézbesíthetünk, és egy token, amelyet te döntöttél úgy, hogy megadsz.

## Hol él mindez fizikailag

A Cloud Firestore, a Cloud Functions függvényeink és az a Cloud KMS-kulcs, amely a fenti
titkokat védi, az **Európai Unióban** található — az adatbázis a Google `eur3` több régióra
kiterjedő zónájában, a függvények és a kulcstartó az `europe-west1` régióban.

**A Firebase Authentication az Egyesült Államokban fut.** Ha bejelentkezel, ott dolgozzák fel a
felhasználói azonosítódat és — hacsak nem vendég vagy — az e-mail-címedet és a nevedet. A
push-értesítéseket szállító Firebase Cloud Messaging bárhol feldolgozhat adatokat, ahol a Google-nek
létesítményei vannak. Az e-mailjeinket kézbesítő Resend az Egyesült Államokban tárolja az adatait. A
Cloudflare és a GitHub a világ különböző pontjain lévő szervereken keresztül működik.

Ezek az adattovábbítások az **EU–USA adatvédelmi kereten** (EU–US Data Privacy Framework) alapulnak,
ha az adott cég tanúsított, egyébként pedig az Európai Bizottság **általános szerződési feltételein**,
amelyek az adott cég adatfeldolgozási feltételeiben szerepelnek. Írj nekünk, ha tudni szeretnéd, hol
olvashatók.

A Google adatfeldolgozónkként jár el a
[Firebase adatvédelmi és biztonsági feltételei](https://firebase.google.com/support/privacy)
és a saját [adatvédelmi tájékoztatója](https://policies.google.com/privacy) alapján. Mint minden
nagy szolgáltató, a Google is bevonhat az EU-n kívüli infrastruktúrát támogatási és biztonsági
célból; ezt azok a feltételek szabályozzák, nem mi. A push-értesítések, amint átadtuk őket a
Firebase Cloud Messagingnek és a böngésződ vagy telefonod push-szolgáltatásának, ezeknek a
cégeknek az infrastruktúráján utaznak, hogy elérjék a készülékedet.

## Stripe

Amikor egy rajongó kártyával fizet, a **Stripe** fizetési oldalán van, nem a miénken. A Stripe
önálló adatkezelőként gyűjti és kezeli a fizetési adatokat a
[Stripe adatvédelmi tájékoztatója](https://stripe.com/privacy) alapján. Mi soha nem látunk
kártyaszámot.

Az alkalmazás az ugyanazon a Stripe-fiókon kártyaolvasóval fogadott fizetéseket is borravalónak
tekinti, így ezek a fizetések, név nélkül, megjelennek az előadó előzményeiben.

Hogy a borravalóid hogyan jutnak el hozzád, az az üzemmódtól függ:

- **Fiók nélkül** az előadó alkalmazása az előadó saját korlátozott kulcsával olvassa ki a saját
  borravalóit a Stripe-ból — egyenesen a készülékről az `api.stripe.com` címre. **Ebben az
  útvonalban nincs live.tips-szerver.**
- **Ha az Apple-lel vagy a Google-lel vagy bejelentkezve**, a Stripe a szerverünknek jelenti a
  fizetéseket, mi pedig az adott előadó saját Firestore-előzményeibe mentjük a borravalókat. Az
  a készülék, amelyen a kulcs van, maga is kiolvassa a borravalókat a Stripe-ból, fellépés
  közben és a korábbiak pótlására, és elküldi őket a szerverünknek, amely minden borravalót
  egyszer tárol. **Ebben az üzemmódban van egy live.tips-szerver az útvonalban** — a borravaló
  adataiért, soha nem a pénzért. A rajongó neve és üzenete, ha hagyott ilyet, a borravalóval
  együtt utazik az adott előadó saját előzményeibe, és ott meg is áll. Minden borravalóval
  együtt megőrizzük a fizetés Stripe-hivatkozását.
- **Vendégként** a készülék egyenesen a Stripe-ból olvassa ki a borravalókat, és a vendég saját
  Firestore-előzményeibe menti őket.
- **Amíg egy korábbi kulcs még nálunk van**, az alkalmazás a szerverünkön keresztül olvassa ki
  a borravalókat a Stripe-ból.

## A továbbító — csak ha a Revolut, a MobilePay vagy a Monzo be van kapcsolva

A csak Stripe-ot használó, fiók nélküli beállítások ehhez soha nem érnek hozzá.

A Revolut, a MobilePay és a Monzo semmilyen módot nem kínál arra, hogy egy alkalmazás
megerősítse a fizetés megtörténtét, ezért ezek a borravalók egy kis, nyílt forráskódú
továbbítón haladnak át, amelyet a **Firebase**-en üzemeltetünk — Cloud Functions és Firestore
az `europe-west1` régióban, a rajongó borravalóoldalát pedig a **`tip.live.tips/t/<id>`** címről
szolgáljuk ki. Pénzhez soha nem nyúl. Hogy a készüléked kezelni tudja az oldalt, az alkalmazás egy
**névtelen felhasználói azonosítót** hoz létre a Firebase Authenticationben, név és e-mail-cím
nélkül. Íme minden, amit a továbbító kezel.

### Mit tárol az előadó

Egy borravalóoldal létrehozása eltárolja az előadó **megjelenítendő nevét, nyilvános üzenetét,
pénznemét és azokat a fizetési azonosítókat, amelyeket közzé kíván tenni** (a Stripe fizetési
linkjét, a Revolut-felhasználónevét, a MobilePay Box ID-ját, a Monzo-felhasználónevét), és ha a
dalkérések be vannak kapcsolva, **a nyilvános dallistáját és annak dalonkénti árait**. Mindez
olyan információ, amelyet az előadó amúgy is szándékosan tesz közzé a rajongók felé.

- **Megőrzés: az a borravalóoldal, amely mögött nincs fiók, 90 nap inaktivitás után
  automatikusan törlődik.** Az a borravalóoldal, amely egy bejelentkezett fiókhoz tartozik,
  addig él, amíg az a zenekar, amelyhez tartozik.
- Az előadó **azonnal** törölheti az alkalmazásból, bármikor.
- Itt nem gyűjtünk e-mail-címet, jelszót, hivatalos nevet vagy bankszámlaadatot.
- Az oldal titkát **kizárólag hash formájában** tároljuk. Nem tudnánk megmondani neked a titkot,
  ha kérnéd; csak ellenőrizni tudunk egyet.

### Mit küld egy rajongó

A borravalóűrlap **összeget** kér, valamint opcionálisan egy **nevet** és egy **üzenetet** — egy
dalkérés esetében pedig azt, hogy melyik dalt. Ennyi az egész űrlap. Nincs e-mail, nincs
telefonszám, nincs fiók. Név és üzenet nélkül is adhatsz borravalót; semmi nem történik, ha
kihagyod őket. Mindkettő megjelenhet egy képernyőn, közönség előtt, ezért kérjük, ne írj semmi
érzékenyet magadról vagy bárki másról.

Hogy a rajongó által írt szöveg hová kerül, és mennyi ideig, az attól függ, be van-e jelentkezve
az előadó:

- **Ha a borravalóoldal mögött nincs fiók**, a borravaló egy **kézbesítési sorba** kerül —
  egyetlen dokumentum, amely csak azért létezik, hogy átadjuk az előadó képernyőjének. Amikor a
  képernyő megjeleníti a borravalót, **az előadó készüléke törli ezt a dokumentumot.** A törlés
  *maga* a visszaigazolás. Ha az előadó képernyője offline — lezárt telefon, nincs térerő —, a
  borravaló **körülbelül egy órán át vár ebben a sorban**, hogy ne vesszen el egyszerűen, és abban
  a pillanatban átmegy, amint a képernyő újra csatlakozik. Ha senki nem csatlakozik újra,
  **megtekintés nélkül törlődik**, ütemezetten kisöpörve. Egy fiók nélküli előadónál **ez a sor
  az egyetlen hely, ahol rajongó által írt szöveget tárolunk a szerverünkön, és körülbelül 70 percen
  belül kiürül.**
  Egy kivétel van: ha az előadó ez idő alatt fiókba helyezi át az oldalt, a várakozó
  borravalók átkerülnek annak a fióknak az előzményeibe. Ott a neveket és az üzeneteket 24
  hónap után eltávolítjuk.
  A dupla koppintások felismeréséhez egy borravaló egyirányú ujjlenyomatát is
  megőrizzük, amíg a következő borravaló meg nem érkezik, vagy az oldalt nem törlik.
- **Ha a borravalóoldal egy bejelentkezett fiókhoz tartozik**, nincs sor. A szerverünk a
  borravalót **egyenesen az adott előadó saját előzményeibe** írja az uid-je alatt — a ma esti
  munkamenetbe, ha éppen fut fellépés, vagy a zenekar saját archívumába, ha nem. Ott **addig
  marad, ameddig a zenekar**, azzal a kivétellel, hogy **a nevedet és az üzenetedet 24 hónap után
  eltávolítjuk**. A kártyás borravalók is ugyanebbe az előzménybe kerülnek. Az előadó fizetési
  szolgáltatója saját nyilvántartást vezet.
- A neved és az üzeneted bekerül abba a **fizetési megjegyzésbe** is, amely a Revolutban, a
  MobilePayben vagy a Monzóban megnyílik — így tudja meg az előadó, ki adott borravalót. Ezek a
  cégek ezt követően a saját adatvédelmi tájékoztatóik szerint kezelik.
- A továbbító **semmilyen előadókon átívelő borravalóelőzményt nem őriz**. Nem tud sem neked, sem
  nekünk, sem senki másnak listát mutatni arról, ki kinek adott borravalót az előadók között.

### IP-címek és visszaélés elleni védelem

Egy nyílt űrlapnak, amelyre bárki küldhet adatot, szüksége van némi védelemre a botok ellen, ezért:

- Az IP-címedet elküldjük a **Cloudflare Turnstile** szolgáltatásnak — ez egy botellenes
  ellenőrzés, amely a borravalóoldalon fut —, hogy igazolja: nem vagy bot. A Turnstile a
  Cloudflare terméke, és olyan CAPTCHA helyett használjuk, amely profilt építene rólad. Maga a
  továbbító a Firebase-en fut. Lásd a
  [Cloudflare adatvédelmi tájékoztatóját](https://www.cloudflare.com/privacypolicy/).
- Az IP-címedet a kérések **korlátozására** is használjuk — borravaló küldése, borravalóoldal
  létrehozása, készülék-hozzáadási kód beváltása. Amit ehhez tárolunk, az az **IP sózott
  kriptográfiai hash-e**, soha nem maga az IP, körülbelül **három órán át**, majd töröljük. A só egy
  szerveroldali titok: nélküle a kód inkább semmit nem tárol, mint hogy olyan hash-t őrizzen meg,
  amely visszafejthető lenne.
- A **Google üzemeltetési naplói** korlátozott ideig rögzítik a továbbító felé irányuló kérések
  technikai részleteit — URL, időzítés, státusz. A kódunk nem naplóz neveket, üzeneteket, titkokat és
  fejléceket; néhány bejegyzés tartalmazza egy fiók vagy egy készülék belső azonosítóját. A Google
  adatfeldolgozónkként jár el.

### Számlálók

A továbbító megszámolja, **hány borravalót** továbbított egy adott borravalóoldal, hogy
észrevehessük a visszaéléseket, és megtudjuk, használja-e egyáltalán valaki a dolgot. Ez egy szám.
Semmilyen rajongói adatot nem tartalmaz.

## Ki mit dolgoz fel

| Ki | Mit kap meg | Miért |
| --- | --- | --- |
| **Google (Firebase)** | A fiókok, egy bejelentkezett előadó szinkronizált adatai, a titkosított aláírási titok, egy még nálunk lévő Stripe-kulcs (titkosítva), egy két készülék között úton lévő kulcs (titkosítva, és nem tudjuk megnyitni), a Stripe által nekünk küldött jelentések, a továbbító, a push tokenek és a kézbesítés, a szervernaplók | Az opcionális fiók, az opcionális továbbító és a push-értesítések |
| **Google Cloud KMS** | Azok a kulcsok, amelyek egy aláírási titkot vagy egy még nálunk lévő Stripe-kulcsot zárnak le (soha nem magát a titkot nyílt formában) | Hogy ezek nyugalmi állapotban olvashatatlanok maradjanak |
| **Apple** | A bejelentkezésed, ha az Apple-lel való bejelentkezést használod, és a push-értesítések az Apple-készülékeken | Bejelentkezés és push |
| **Árfolyam-szolgáltatások** (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`) | Az aznapi árfolyamokat lekérő készülék IP-címe | Az összegek megjelenítése egyetlen pénznemben |
| **Stripe** | A rajongó fizetési adatai, önálló adatkezelőként; az alkalmazás által az előadó kulcsával, egyenesen a készülékről indított kérések; és amíg egy korábbi kulcs még nálunk van, a szerverünk által azzal indított kérések | Kártyás borravalók |
| **Cloudflare** | Bárki IP-címe és user-agentje, aki betölti ezt a weboldalt; a fent leírt látogatottsági statisztika; és a rajongó IP-címe, a borravalóoldalon futó Turnstile-ellenőrzéshez. És a DNS-ünk. | A weboldal kézbesítése és védelme, a látogatások számlálása, és hogy a botok távol maradjanak a borravalóűrlaptól |
| **Resend** | Egy bejelentkezett felhasználónak küldött üzenetünk szövege, valamint a felhasználó e-mail-címe és neve | E-mailek küldése a live.tips nevében |
| **GitHub** | Bárki IP-címe és user-agentje, aki betölti ezt a weboldalt | A weboldal tárhelye |
| **A böngésződ / telefonod push-szolgáltatása** (pl. a Chrome esetében a Google-é) | Egy push token és az értesítés tartalma, ha bekapcsoltad az értesítéseket | A push-értesítések kézbesítése |
| **Revolut / MobilePay / Monzo** | Bármit, amit a rajongó a saját alkalmazásukban tesz, a fizetési megjegyzéssel együtt | Ezek a fizetési módok |

Senkinek nem adunk el semmit, és nincs más ezen a listán.

## Jogalap, ha kell (GDPR)

- Az általad kért fiók működtetése, a saját adataid szinkronizálása a saját készülékeidre, a
  Stripe-fiókod csatlakoztatása, egy titkosított kulcs továbbítása a készülékeid között, egy
  korábbi Stripe-kulcs őrzése, amíg át nem állsz egy új kulcsra, a továbbító üzemeltetése egy
  olyan előadó számára, aki bekapcsolta, és egy általad bekapcsolt push elküldése: az előadóval
  kötött **szerződés teljesítése**, a 6. cikk (1) bekezdésének b) pontja.
- A rajongók borravalóiról és az előadó Stripe-fiókjában látott többi fizetésről az előadó
  dönt, és mi az előadó nevében járunk el. A jogalap ezért az előadóé: rendszerint **jogos
  érdek**, a 6. cikk (1) bekezdésének f) pontja, amely ahhoz fűződik, hogy lássa és
  nyilvántartsa a kapott borravalókat, és megtalálja őket a fizetései között. A név és az
  üzenet opcionális, és tiltakozhatsz. Azokból a fizetésekből, amelyek nem borravalók, semmit
  nem tárolunk.
- Kérésszám-korlátozás, Turnstile, hashelt IP-alapú kvóták és készülékek visszavonása: **jogos
  érdek**, a 6. cikk (1) bekezdésének f) pontja, abban, hogy egy ingyenes, nyílt szolgáltatást ne
  tegyenek tönkre botok és csalások, és hogy az előadók fiókjai biztonságban maradjanak.
- Szervernaplók: **jogos érdek** a szolgáltatás üzemeltetésében és biztonságában.
- Látogatottsági statisztika és alkalmankénti e-mailek magáról a szolgáltatásról: **jogos érdek**
  abban, hogy tudjuk, használják-e a projektet, és hogy szóljunk a felhasználóinak arról, ami
  érinti őket. Bármelyik ellen bármikor tiltakozhatsz.

Nem vagy köteles semmilyen adatot megadni nekünk. Fiók nélkül egyszerűen nem tudunk
szinkronizálást kínálni, és ha egyik készülékeden sincs Stripe-kulcs, az alkalmazás nem tudja
csatlakoztatni a kártyás borravalókat. Nem hozunk rólad automatizált módon olyan döntést, amely
joghatással vagy hasonlóan jelentős hatással járna.

## Dolgok törlése

Ez többet számít bármilyen ígéretnél, amit tehetnénk róla, ezért itt pontosan az áll, ami ma
létezik.

- **A Stripe-kulcsod**: a kijelentkezés törli az adott készülékről. Ha az alkalmazásban
  leválasztod a Stripe-ot, az arról a készülékről törli, amelyen ezt teszed; a többi készüléked
  megtartja a saját másolatát, amíg ott el nem távolítod, vagy ki nem jelentkezel. Csak a kulcs
  törlése a Stripe-ban szünteti meg mindenhol.
- **A webhook**: amikor egy olyan készüléken választod le a Stripe-ot, távolítasz el egy
  zenekart vagy törlöd a fiókodat, amelyen a kulcs van, az alkalmazás eltávolítja a webhookot a
  Stripe-fiókodból. Amíg egy korábbi kulcs még nálunk van, ezt helyette a szerverünk végzi el.
  Kulcs nélkül egyikük sem tudja, és az alkalmazás megmondja, mi maradt a Stripe-ban, amit
  neked kell törölnöd. A nálunk lévő részt minden esetben töröljük, és elutasítunk mindent,
  amit a Stripe még küld.
- **Nincs fiók**: távolítsd el a profiljaidat az alkalmazásban, majd távolítsd el magát az
  alkalmazást. Ha volt borravalóoldalad, előbb azt töröld; különben 90 nap inaktivitás után törlődik.
- **Egy zenekar**: ha eltávolítasz egy zenekart az alkalmazásban, azzal törlődnek az adott
  zenekar felhőbeli adatai — a beállításai, az aláírási titka, egy még nálunk lévő
  Stripe-kulcs, a munkamenetei, a borravalóelőzményei, a borravalóoldala és az értesítési
  listában lévő bejegyzései — a készüléken lévő másolattal együtt. Ez röviddel azután fejeződik
  be, hogy eltávolítottad.
- **Egy borravalóoldal**: töröld vagy generáld újra az alkalmazásban, és azonnal letörlődik a
  továbbítóról, a függőben lévő borravalókkal együtt.
- **Push-értesítések**: kapcsold ki őket egy készüléken, és a push tokenje törlődik. Az értesítési
  lista a zenekarral vagy a fiókkal együtt ürül ki.
- **Egy készülék**: a Beállítások → Biztonság felsorolja a készülékeidet. Visszavonhatsz egyet,
  vagy kijelentkezhetsz mindenhol máshol. A mindenhol máshol való kijelentkezés megszünteti a
  többi munkamenetet; egyetlen visszavont készülék akkor jelentkezik ki, amikor legközelebb
  online lesz, és a Stripe-kulcsa is akkor törlődik róla. Egy ellopott készüléken megmaradhat a
  kulcs, ezért azt a kulcsot a Stripe-ban is töröld.
- **A teljes fiókod**: az alkalmazás törli, a fiókod bejelentkezési beállításaiban, az alatta
  lévő összes zenekarral, borravalóoldallal, előzménnyel és készülékkel, az aláírási titkokkal
  és minden még nálunk lévő Stripe-kulccsal együtt. A többi készüléked ezután magától kilép a
  fiókból, és törli a fiók Stripe-kulcsait: amelyiken az alkalmazás nyitva van, az röviddel
  ezután, amelyiken be van zárva vagy amelyik offline, az akkor, amikor legközelebb
  internetkapcsolat mellett megnyitod rajta az alkalmazást. Ha nem tudsz bejutni az
  alkalmazásba, írj a **[contact@live.tips](mailto:contact@live.tips)** címre, és kézzel
  elvégezzük.
- **Ami egy ideig megmarad**: a törlés befejezéséhez, annak megakadályozásához, hogy a többi
  készüléked egy törölt fiókba írjon, és a Stripe ismételt üzeneteinek figyelmen kívül
  hagyásához szükséges technikai bejegyzések néhány napig, az esetleges adatbázis-mentések
  pedig a lejáratukig. Az előadó saját Stripe-fiókjában lévő termékek, árak, dalkérési linkek
  és fizetések az előadóéi, és ott maradnak; a linkeket az előadó a Stripe-ban kikapcsolhatja.
- **Nem használt fiókok**: nem törlünk automatikusan egy fiókot azért, mert nem használják. Töröld
  te magad, vagy kérj meg minket rá.

## Ha valami baj történik

Ha az általunk tárolt személyes adatok olyan módon kerülnek nyilvánosságra, hogy az embereket
veszélyeztet, a tudomásszerzéstől számított 72 órán belül bejelentjük a finn adatvédelmi hatóságnak,
és indokolatlan késedelem nélkül tájékoztatjuk az érintett embereket és előadókat.

## A jogaid

Kérheted tőlünk, hogy:

- adjunk **másolatot** arról, amit rólad tárolunk, vagy **helyesbítsük** azt;
- **töröljük** azt;
- **korlátozzuk** a felhasználását, amíg egy kérdés tisztázódik;
- adjuk át az általad megadott adatokat elterjedt formátumban, hogy **máshová vihesd** őket;
- hagyjuk abba, ha jogos érdekre hivatkozunk: **jogod van tiltakozni**.

Írj a **[contact@live.tips](mailto:contact@live.tips)** címre. Ingyenes, és **egy hónapon belül**
válaszolunk. Kérhetünk valamit, ami igazolja, hogy az adatok a tieid.

Panasszal is élhetsz a lakóhelyed szerinti adatvédelmi hatóságnál. Finnországban ez az
**Adatvédelmi Ombudsman Hivatala** (Office of the Data Protection Ombudsman),
[tietosuoja.fi](https://tietosuoja.fi/en/), P.O. Box 800, 00531 Helsinki, tietosuoja@om.fi.

A gyakorlatban ennek nagy része már most is a te kezedben van: az előadó bármikor törölhet egy
borravalóoldalt vagy egy zenekart az alkalmazásból, a fiók nélküli oldalak kézbesítetlen rajongói
borravalóit körülbelül egy órán belül töröljük,
kivéve, ha az oldal előbb fiókba kerül, és ha csak a Stripe-ot használod, és soha nem
jelentkezel be, a borravalóid soha nem is voltak nálunk.

## Gyermekek

A live.tips nem gyermekeknek szól. Egy borravalóoldal bárki számára nyitva áll, ezért ha egy gyermek
nevet vagy üzenetet hagyott, írj nekünk, és segítünk eltávolítani.

## Változások

Frissítjük ezt az oldalt, ahogy a szoftver változik. Ha egy változás számodra fontos, az alkalmazás
megnyitásakor szól róla, amikor csak lehet, még a változás hatálybalépése előtt. Erről nem küldünk
egyéni e-maileket, kivéve, ha a jog erre kötelez minket. Mivel az egész projekt nyílt forráskódú,
**e tájékoztató minden korábbi változata megtalálható a nyilvános git-előzményekben** — pontosan
összevetheted, mi és mikor változott.

## Nyelv

Ezt a tájékoztatót az oldal által támogatott minden nyelven közzétesszük, a kényelmed érdekében.
Ha egy fordítás és az angol változat eltér egymástól, **az angol változat az eredeti**, de az eltérést
soha nem használjuk fel a jogaid szűkítésére.
