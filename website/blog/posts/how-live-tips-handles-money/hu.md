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

A beállítás egy *korlátozott* Stripe API-kulcsot kér, nem éles titkos kulcsot —
azokat eleve elutasítjuk. A korlátozott azt jelenti, hogy a kulcs két dolgot tud:
létrehozni a fizess-amennyit-akarsz borravalós linket, és kiolvasni a fiókodban lévő
fizetéseket. Nem tudja elolvasni az egyenlegedet, nem indíthat kifizetést, nem
állíthat ki visszatérítést, és nem mozgathat pénzt. A fizetési adatokat viszont *ki
tudja* olvasni, és ezekben benne van az, amit a Stripe a fizető félről tud, például egy
név vagy egy e-mail-cím. Ha holnap kiszivárogna, valaki borravalós linkeket hozhatna
létre a fiókodban, és olvashatná ezeket az adatokat, amíg vissza nem vonod a kulcsot.
Ezt érdemes védeni.

**Fiók nélkül ez a kulcs soha nem jut el hozzánk.** Az eszköz saját
kulcstárában ül, és kizárólag az `api.stripe.com` címre küldjük el, TLS-en
keresztül. A böngészős változatban nincs kulcstár: a kulcs az adott böngésző saját
tárhelyén van, ami gyengébb védelem, ezért csak olyan eszközön használd, amelyben
megbízol. Amíg csak a Stripe-ot használod, egyetlen live.tips-szerver sem látja a
kulcsodat vagy a borravalóidat. Az app lekéri a nyilvános árfolyamokat, és betölti a
Google Firebase szoftverét, de egyik sem kap kulcsot vagy borravalót.

**Amikor bejelentkezel, a kulcs hozzánk kerül** — mert egy kulcs, amely csak
egyetlen telefonon létezik, nem tudja kiszolgálni a színpadon lévő tabletet is.
Titkosítjuk (egy titkonkénti AES-256 kulccsal, amelyet magát a Google Cloud KMS
zár le), és oda tesszük, ahol egyetlen fiók sem tudja visszaolvasni, még a tiéd sem,
és ahol az adatbázisba pillantva csak titkosított szöveg látszik. A függvényeink
vissza tudják fejteni, mert ezzel beszélnek a nevedben a Stripe-pal. Semmi másra nem
használják, és soha többé nem adjuk át egyetlen eszköznek sem. Mondjuk ki kereken: a
bejelentkezés egy live.tips-szervert állít a Stripe és a borravaló-előzményeid
útvonalába. Soha nem a pénzébe — az adatéba.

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

**A Stripe-hoz tartozó rész** csak akkor létezik, ha bejelentkezel. Mivel a kulcsod
immár nálunk él, az appod néhány függvényünket kéri meg, hogy hozzák létre a
borravalós linkedet és olvassák ki a borravalóidat, egy rögzített műveletlista
alapján. Ha a kulcsod engedélyezi a webhookokat, a Stripe közvetlenül is jelent
nekünk minden borravalót, így a fellépések között érkezők is megjönnek. Ez egy
esemény másolata, nem a pénzé. Egyetlen centet sem tud mozgatni, és mindig csak azt
az egyetlen fiókot szolgálja, amelyhez tartozik.

Egyik szerver sem tud részt lecsípni, mert egyik sincs a pénz közelében sem. A
legtöbb, amit bármelyik tehet, az az, hogy meghibásodik — és egy csak Stripe-ot
használó, fiók nélküli beállítás egyikre sem támaszkodik.

## A fiók, amelyet nem kötelező létrehoznod

Az app továbbra is egy eszközhelyi profillal indul, ugyanúgy, ahogy mindig is: a
borravalós perselyed, a kulcsod és a borravaló-előzményeid az eszközön élnek. (Ha
bekapcsolod a Revolutot, a MobilePayt vagy a Monzót, a fenti továbbító a borravalós
oldaladat is tárolja.) Nincs mire regisztrálni.

A bejelentkezés — Apple-lel, Google-lel vagy vendégként — most már lehetséges, és
egyetlen okból létezik: a második eszköz miatt. Ha a színpadon lévő tabletnek és a
zsebedben lévő telefonnak ugyanazt az estét kell mutatnia, valaminek ülnie kell
kettejük között, és ez a valami a Firestore, a Google adatbázisa. A zenekaraid, a
beállításaid és a borravaló-előzményeid — a rajongók neveivel és üzeneteivel együtt —
ott élnek, és ott van a Stripe-kulcsod is, a fentiek szerint titkosítva. Más
felhasználó nem tudja elolvasni a te sarkodat. Üzemeltetőként mi technikailag igen, és
ezt a hozzáférést csak a szolgáltatás működtetésére, védelmére és javítására
használjuk. A neveket és az üzeneteket 24 hónap után eltávolítjuk. Magát a
bejelentkezést, a Firebase Authenticationt, az Egyesült Államokban dolgozzák fel.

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
