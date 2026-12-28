---
title: Hogyan bánik a live.tips a pénzzel (sehogy)
description: Nincs live.tips-egyenleg, nincs kifizetési ütemterv, nincs jutalék. Íme az architektúra, amely ezt a három állítást unalmassá teszi bátor helyett.
slug: hogyan-banik-a-live-tips-a-penzzel
---

Bármelyik borravalós persely kiírhatja a nyitóoldalára, hogy „0% jutalék". Az
érdekesebb kérdés az, hogy mit kellene tennie a szoftvernek ahhoz, hogy
*elkezdjen* részt lecsípni, és mennyit látnál ebből.

A live.tips esetében a válasz: újra kellene építeni. Ez nem ígéret a
szándékainkról, hanem annak leírása, hogy hová megy a pénz.

## A pénz sosem megy át rajtunk

Amikor egy rajongó rákoppint egy kártyás összegre, a fizetés a **te**
Stripe-fiókodban jön létre, a **te** Stripe-egyenlegedre kerül, és a **te**
Stripe-ütemterved szerint fizetik ki. Az egyetlen díj a Stripe saját, szokásos
feldolgozási díja, amelyet a Stripe közvetlenül tőled von le, pontosan úgy,
ahogyan akkor tenné, ha magad integráltad volna a Stripe-ot.

A mi oldalunkon nincs egyenleg, mert soha semmilyen pénz nem jut el hozzánk. Nem tudnánk
százalékot lecsípni anélkül, hogy előbb megépítenénk azt, ami a pénzt tartja — és
ilyen nincs.

Ez akkor is igaz, ha bejelentkezel, akkor is, ha nem. Amit a bejelentkezés
megváltoztat, az az *adat* útvonala, nem a pénzé, és a következő két szakasz
őszinte azzal kapcsolatban, hogy pontosan hogyan.

## A kulcsaid, és hol élnek

A beállítás egy *korlátozott* Stripe API-kulcsot kér, nem éles titkos kulcsot — azokat eleve
elutasítjuk. A korlátozott azt jelenti, hogy a kulcs csak néhány dolgot tud: létrehozni a
fizess-amennyit-akarsz borravalós linket, kiolvasni a fiókodban lévő fizetéseket, és ha az
Apple-lel vagy a Google-lel jelentkezel be, beállítani a Stripe nekünk küldött jelentéseit. Nem
tudja elolvasni az egyenlegedet, nem indíthat kifizetést, nem állíthat ki visszatérítést, és
nem mozgathat pénzt. A fizetési adatokat viszont *ki tudja* olvasni, és ezekben benne van az,
amit a Stripe a fizető félről tud, például egy név vagy egy e-mail-cím. Ha holnap kiszivárogna,
valaki borravalós linkeket hozhatna létre a fiókodban, és olvashatná ezeket az adatokat, amíg
vissza nem vonod a kulcsot. Ezt érdemes védeni.

**Az általad csatlakoztatott kulcs a saját eszközeiden marad, akár be vagy jelentkezve, akár
nem.** Az eszköz saját kulcstárában ül, és az app csak arra használja, hogy TLS-en keresztül az
`api.stripe.com` címmel kommunikáljon. A böngészős változatban nincs kulcstár: a kulcs az adott
böngésző saját tárhelyén van, ami gyengébb védelem, ezért csak olyan eszközön használd,
amelyben megbízol. Amíg csak a Stripe-ot használod, fiók nélkül, egyetlen live.tips-szerver sem
látja a kulcsodat vagy a borravalóidat. Az app lekéri a nyilvános árfolyamokat, és betölti a
Google Firebase szoftverét, de egyik sem kap kulcsot vagy borravalót.

**Amikor bejelentkezel, a kulcs akkor is nálad marad.** A színpadon lévő tablet csak akkor
kapja meg, ha te ráteszed: beilleszted, vagy beolvasol egy kódot, és a kulcs titkosítva utazik
a két eszközöd között. Útközben áthalad a szerverünkön, és nem tudjuk megnyitni. Ha az
Apple-lel vagy a Google-lel jelentkezel be, a kulcs helyett egy *aláírási titkot* kapunk a
Stripe-tól. Ez bizonyítja, hogy egy fizetésről szóló jelentés valóban a Stripe-tól jött, és
semmit nem nyit meg a fiókodban. Titkosítva őrizzük. A többit mondjuk ki kereken: a
bejelentkezés egy live.tips-szervert állít a Stripe és a borravaló-előzményeid útvonalába. Soha
nem a pénzébe — az adatéba.

**A korábbi verziók ezt másképp csinálták.** Egy bejelentkezett előadó kulcsát a szerverünkre
vitték. Ha így csatlakoztattad a Stripe-ot, a kulcs még mindig ott van, titkosítva (egy
titkonkénti AES-256 kulccsal, amelyet magát a Google Cloud KMS zár le), és a függvényeink csak
arra használják, hogy a nevedben a Stripe-pal beszéljenek. Akkor tűnik el, amikor az app
jelenlegi verziójában új kulcsot csatlakoztatsz. Az app meg fog kérni erre, és megmutatja azt a
napot, amely után töröljük a megmaradt kulcsokat.

## A szerverek, és amit nem tehetnek

Kettő van, és mindkettő minimális.

**A továbbító** azért létezik, mert a Revolut, a MobilePay és a Monzo nem vezérelhető
böngészőből úgy, ahogy a Stripe. Akkor is használatban van, ha nincs fiókod. A
bekapcsolásuk elindít egy maroknyi
Firebase-függvényt, amelyek a `tip.live.tips` címen szolgálják ki a borravalós
oldaladat. Tárolja a borravalós oldalad nyilvános profilját — a megjelenített
nevet és az általad közzétenni választott fizetési azonosítókat —, és egy olyan
oldal esetében, amely mögött nincs fiók, semmilyen borravaló-előzményt nem őriz:
egy borravaló csak addig vár, amíg a színpadi eszközöd meg nem jeleníti, és amiért
senki nem jött vissza, azt körülbelül 70 percen belül elsöpörjük. Nem lát pénzt, és
90 nap inaktivitás után magától törlődik. Ha csak a Stripe-ot használod, és soha nem
jelentkezel be, a továbbító soha egyetlen borravalót sem lát.

**A Stripe-hoz tartozó rész** csak akkor létezik, ha az Apple-lel vagy a Google-lel jelentkezel
be. A Stripe a fiókod fizetéseit egy nálunk lévő címre jelenti, így a borravalóid minden
eszközödre eljutnak, a fellépések között érkezők is. Ebben benne vannak azok a fizetések is,
amelyek nem borravalók: azért olvassuk el ezeket a jelentéseket, hogy megkülönböztessük őket,
és semmit nem tárolunk belőlük. A kártyaolvasós fizetések mind borravalónak számítanak. Ez egy
esemény másolata, nem a pénzé. Egyetlen centet sem tud mozgatni. (Egy vendégfióknak nincs ilyen
címe: az eszköze maga kérdezi le a Stripe-ot, és a borravalókat a fiókba menti.)

Egyik szerver sem tud részt lecsípni, mert egyik sincs a pénz közelében sem. A
legtöbb, amit bármelyik tehet, az az, hogy meghibásodik — és egy csak Stripe-ot
használó, fiók nélküli beállítás egyikre sem támaszkodik.

## A fiók, amelyet nem kötelező létrehoznod

Az app továbbra is egy eszközhelyi profillal indul, ugyanúgy, ahogy mindig is: a
borravalós perselyed, a kulcsod és a borravaló-előzményeid az eszközön élnek. (Ha
bekapcsolod a Revolutot, a MobilePayt vagy a Monzót, a fenti továbbító a borravalós
oldaladat is tárolja.) Nincs mire regisztrálni.

A bejelentkezés — Apple-lel, Google-lel vagy vendégként — most már lehetséges, és egyetlen
okból létezik: a második eszköz miatt. Ha a színpadon lévő tabletnek és a zsebedben lévő
telefonnak ugyanazt az estét kell mutatnia, valaminek ülnie kell kettejük között, és ez a
valami a Firestore, a Google adatbázisa. A zenekaraid, a beállításaid és a
borravaló-előzményeid — a rajongók neveivel és üzeneteivel együtt — ott élnek. Az általad
csatlakoztatott Stripe-kulcs nem. Más felhasználó nem tudja elolvasni a te sarkodat.
Üzemeltetőként mi technikailag igen, és ezt a hozzáférést csak a szolgáltatás működtetésére,
védelmére és javítására használjuk. A neveket és az üzeneteket 24 hónap után eltávolítjuk.
Magát a bejelentkezést, a Firebase Authenticationt, az Egyesült Államokban dolgozzák fel.

Ez valódi változás az adatvédelmi történetben, és megérdemli, hogy kimondjuk, ahelyett
hogy magadtól fedeznéd fel: fiók nélkül és csak a Stripe-pal egyetlen live.tips-szerver
sem lát borravalót; fiókkal a miénk tárolja őket. A teljes lista az
[adatvédelmi tájékoztatóban](/hu/privacy/) van. Ez a második eszköz ára, és rajtad áll,
hogy megfizeted-e vagy visszautasítod. Amihez sosem nyúl, az a pénz: a fiók az adataidat
mozgatja, nem az egyenlegedet, és jutalék továbbra sincs.

## Miért ne hidd el nekünk csak úgy

A fentiek mind ellenőrizhetők. A forráskód MIT-licenc alatt áll és nyilvános, az
oldal pedig egy statikus build, amelyet a GitHub Actions telepít a GitHub
Pagesre — semmi rejtett infrastruktúra, semmi ajtó mögött lefordítva. Nyisd meg a
hálózati fület egy demó borravaló közben, és olvasd el a kéréseket.

Ez az igazi terméküzenet. Nem az, hogy bíznod kellene bennünk, hanem hogy
ellenőrizheted.
