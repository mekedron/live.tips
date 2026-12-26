---
title: Cum se ocupă live.tips de bani (nu se ocupă)
description: Nu există niciun sold live.tips, niciun calendar de plăți, niciun comision. Iată arhitectura care face ca aceste trei afirmații să fie plictisitoare în loc de curajoase.
slug: cum-se-ocupa-live-tips-de-bani
---

Orice borcan de bacșiș poate scrie „0% comision" pe pagina lui de prezentare.
Întrebarea interesantă e ce ar trebui să facă software-ul ca să *înceapă* să-și
ia o parte și cât din asta ai putea vedea.

În cazul live.tips, răspunsul e: ar trebui reconstruit. Asta nu e o promisiune
despre intențiile noastre, e o descriere a locului unde ajung banii.

## Banii nu trec niciodată prin noi

Când un fan atinge o sumă pe card, plata este creată în contul **tău** Stripe, se
decontează în soldul **tău** Stripe și este plătită după calendarul **tău**
Stripe. Singurul comision este comisionul standard de procesare al Stripe însuși,
pe care Stripe ți-l percepe direct, exact cum ar face-o dacă ai fi integrat tu
însuți Stripe.

De partea noastră nu există niciun sold, pentru că la noi nu ajung niciodată bani.
Nu am putea lua un procent fără să construim mai întâi lucrul care ține banii —
iar un asemenea lucru nu există.

Asta e valabil fie că te autentifici, fie că nu. Ceea ce schimbă autentificarea
este traseul *datelor*, nu traseul banilor, iar următoarele două secțiuni sunt
oneste în privința felului exact în care.

## Cheile tale, și unde stau ele

Configurarea cere o cheie API Stripe *restricționată*, nu o cheie secretă reală — pe acelea le
refuzăm din capul locului. Restricționată înseamnă că cheia poate face doar câteva lucruri: să
creeze linkul de bacșiș plătește-cât-vrei, să citească plățile din contul tău și, dacă te
autentifici cu Apple sau Google, să configureze înștiințările pe care ni le trimite Stripe. Nu
poate să-ți citească soldul, să declanșeze plăți, să emită rambursări sau să mute bani. *Poate*
să citească înregistrările plăților, iar acestea includ ce știe Stripe despre plătitor, cum ar
fi un nume sau o adresă de e-mail. Dacă s-ar scurge mâine, cineva ar putea crea linkuri de
bacșiș în contul tău și ar putea citi acele înregistrări până când revoci cheia. Merită
protejată.

**Cheia pe care o conectezi rămâne pe propriile tale dispozitive, fie că ești autentificat, fie
că nu.** Stă în seiful de chei al dispozitivului însuși, iar aplicația o folosește doar ca să
comunice cu `api.stripe.com`, prin TLS. În versiunea de browser nu există seif de chei: cheia
stă în spațiul de stocare propriu al acelui browser, care oferă o protecție mai slabă, așa că
folosește-o doar pe un dispozitiv în care ai încredere. Cât timp folosești doar Stripe și
niciun cont, niciun server live.tips nu-ți vede cheia sau bacșișurile. Aplicația preia totuși
cursuri de schimb publice și încarcă software-ul Firebase al Google, iar niciunul nu primește
vreo cheie sau vreun bacșiș.

**Când te autentifici, cheia rămâne tot la tine.** Tableta de pe scenă o primește doar dacă o
pui tu acolo: o lipești sau scanezi un cod, iar cheia călătorește criptată între cele două
dispozitive ale tale. Pe drum trece prin serverul nostru, iar noi nu o putem deschide. Dacă te
autentifici cu Apple sau Google, primim în schimb de la Stripe un *secret de semnare*. El
dovedește că înștiințarea despre o plată a venit cu adevărat de la Stripe și nu deschide nimic
în contul tău. Îl păstrăm criptat. Restul, spus pe șleau: autentificarea pune un server
live.tips pe traseul dintre Stripe și istoricul tău de bacșișuri. Niciodată banii — datele.

**Versiunile anterioare făceau altfel.** Ele mutau cheia unui artist autentificat pe serverul
nostru. Dacă ai conectat Stripe în acel fel, cheia este încă acolo, criptată (o cheie AES-256
per-secret, la rândul ei împachetată de Google Cloud KMS), iar funcțiile noastre o folosesc
doar ca să vorbească cu Stripe în numele tău. Ea dispare când conectezi o cheie nouă în
aplicația actuală. Aplicația îți va cere asta și îți va arăta ziua după care ștergem cheile
rămase.

## Serverele, și ce nu pot face

Sunt două, și amândouă sunt minimale.

**Releul** există pentru că Revolut, MobilePay și Monzo nu pot fi controlate
dintr-un browser așa cum poate fi Stripe. Este folosit chiar dacă nu ai cont.
Activarea lor pornește o mână de funcții Firebase care servesc pagina ta de bacșiș
la `tip.live.tips`. Stochează profilul public al paginii tale de bacșiș — numele
afișat și identificatorii de plată pe care ai ales să-i publici — și, pentru o
pagină în spatele căreia nu stă niciun cont, nu păstrează niciun istoric al
bacșișurilor: un bacșiș așteaptă doar până când îl afișează dispozitivul tău de pe
scenă, iar tot ce n-a mai venit nimeni să ridice este măturat în aproximativ 70 de
minute. Nu vede niciun ban și se autoșterge după 90 de zile de inactivitate. Dacă
folosești doar Stripe și nu te autentifici niciodată, releul nu vede niciodată un
bacșiș.

**Partea de Stripe** există doar odată ce te autentifici cu Apple sau Google. Stripe anunță
plățile din contul tău la o adresă de-a noastră, ca bacșișurile tale, inclusiv cele dintre
concerte, să ajungă pe toate dispozitivele tale. Asta include și plăți care nu sunt bacșișuri:
citim acele înștiințări ca să le deosebim și nu stocăm nimic din ele. Plățile la un cititor de
carduri se consideră toate bacșișuri. Este o copie a unui eveniment, nu o copie a banilor. Nu
poate muta niciun bănuț. (Un cont de invitat nu are o astfel de adresă: dispozitivul lui
întreabă el însuși Stripe și salvează bacșișurile în cont.)

Niciunul dintre servere nu poate lua o parte, pentru că niciunul nu se află nici
măcar în apropierea banilor. Cel mult, oricare dintre ele poate să cedeze — iar o
configurație doar-Stripe, fără cont, nu depinde de niciunul.

## Contul pe care nu ești obligat să ți-l faci

Aplicația tot pornește într-un profil care trăiește doar pe dispozitiv, exact cum
a fost dintotdeauna: borcanul tău de bacșiș, cheia ta și istoricul tău de
bacșișuri stau pe dispozitiv. (Activează Revolut, MobilePay sau Monzo, și releul
de mai sus îți ține și el pagina de bacșiș.) Nu ai la ce să te înscrii.

Autentificarea — cu Apple, cu Google sau ca invitat — este acum posibilă și există dintr-un
singur motiv: un al doilea dispozitiv. Dacă tableta de pe scenă și telefonul din buzunarul tău
trebuie să arate aceeași seară, ceva trebuie să stea între ele, iar acel ceva este Firestore,
baza de date a Google. Trupele tale, setările și istoricul bacșișurilor — inclusiv numele și
mesajele fanilor — stau acolo. Cheia Stripe pe care o conectezi nu stă acolo. Niciun alt
utilizator nu poate citi colțul tău din ea. Noi, ca administrator al serviciului, tehnic putem
și folosim acel acces doar ca să rulăm, să securizăm și să reparăm serviciul. Numele și
mesajele sunt eliminate după 24 de luni. Autentificarea în sine, Firebase Authentication, este
prelucrată în Statele Unite.

Asta e o schimbare reală în povestea confidențialității și merită spusă pe față,
nu descoperită: fără cont și doar cu Stripe, niciun server live.tips nu vede vreun
bacșiș; cu cont, al nostru le stochează. [Politica de
confidențialitate](/ro/privacy/) conține lista completă. E prețul celui de-al
doilea dispozitiv și rămâne la tine să-l plătești sau să-l refuzi. Ce nu atinge
niciodată sunt banii — un cont îți mută datele, nu soldul, și tot nu luăm niciun
comision.

## De ce n-ar trebui să ne crezi pe cuvânt

Tot ce e mai sus se poate verifica. Codul sursă este licențiat MIT și public, iar
site-ul este o compilare statică publicată de GitHub Actions pe GitHub Pages —
nicio infrastructură ascunsă, nimic compilat în spatele unei uși. Deschide fila de
rețea în timpul unui bacșiș demonstrativ și citește cererile.

Asta e adevărata afirmație despre produs. Nu că ar trebui să ai încredere în noi,
ci că poți verifica.
