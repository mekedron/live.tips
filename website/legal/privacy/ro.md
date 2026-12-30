---
title: Politica de confidențialitate
description: live.tips nu setează cookie-uri proprii, nu are reclame și nu te urmărește de la un site la altul, ci are doar statistici de vizitare de bază, fără cookie-uri, și funcționează fără niciun cont. Dacă alegi să te autentifici, iată exact ce se stochează, unde, de către cine și pentru cât timp.
updated: 2026-12-30
updated_label: Ultima actualizare 30 decembrie 2026
---

live.tips este un borcan de bacșiș open-source pentru artiști. Este administrat de **Nikita Rabykin**,
un dezvoltator individual din Finlanda, nu o companie. Dacă ceva de mai jos contează pentru tine,
scrie la **[contact@live.tips](mailto:contact@live.tips)** — la acea adresă răspunde un om.

Această politică este sinceră inclusiv în privința părților plictisitoare. Preferăm să spunem „îți
păstrăm numele atâta timp cât păstrezi trupa” decât să pretindem că nu păstrăm nimic și să greșim.

## Pe scurt

- **Contul este opțional.** Aplicația funcționează fără niciun cont, iar asta rămâne varianta
  implicită. Dacă vrei să ai trupele și istoricul tău pe un al doilea dispozitiv, te poți
  autentifica — și atunci o parte din ele se stochează pe un server, iar mai mult decât înainte.
  Care anume, scrie mai jos.
- **Noi nu setăm cookie-uri.** Cloudflare, care protejează site-ul, poate seta un cookie de securitate
  strict necesar. Paginile de plată ale Stripe folosesc cookie-urile Stripe.
- **Statistici de vizitare de bază, și nimic mai mult.** Folosim Cloudflare Web Analytics ca să vedem cu
  aproximație câți oameni ne vizitează. Nu setează cookie-uri și nu te urmărește pe alte site-uri. Nu
  există reclame.
- **Dacă te autentifici, îți putem vedea adresa de e-mail.** Cu Autentificare cu Apple o poți ascunde. O
  folosim doar ca să îți scriem despre serviciul în sine, niciodată pentru marketing.
- **Nu-ți atingem niciodată banii.** Bacșișurile ajung direct de la fan în contul propriu de
  Stripe, Revolut, MobilePay sau Monzo al artistului. Nu există niciodată vreun sold live.tips.
- **Fără cont și doar cu Stripe, cheia ta și bacșișurile tale nu ajung niciodată la un server
  live.tips.** Dacă te autentifici, bacșișurile tale trec prin noi, ca să le putem pune pe
  celelalte dispozitive ale tale. Acesta este prețul onest al autentificării și este descris în
  întregime mai jos.
- **O cheie Stripe pe care o conectezi în aplicația actuală rămâne pe dispozitivele tale,** fie
  că ești autentificat, fie că nu. Serverul nostru nu o poate citi. Cheile pe care artiștii
  autentificați le-au conectat într-o versiune anterioară sunt încă pe serverul nostru,
  criptate, până când artistul face trecerea sau noi le ștergem. Vezi *Cheile Stripe pe care
  încă le păstrăm*.
- **Notificările push sunt noi, opționale și doar pentru conturile autentificate.** Nimic nu este
  trimis către un dispozitiv care nu le-a activat niciodată, iar unui dispozitiv fără cont nu i se
  trimite niciodată vreuna.
- Serverele pe care le rulăm sunt pe Firebase-ul Google. Ele există dacă un artist activează Revolut,
  MobilePay sau Monzo — sau dacă se autentifică. Autentificarea în sine (Firebase Authentication) este
  prelucrată în **Statele Unite**.

## Cine răspunde pentru ce

- **Noi suntem operatorul** (cel care decide de ce și cum sunt folosite datele) pentru conturi și
  dispozitive, pentru securitate și protecția împotriva abuzurilor, pentru statisticile de vizitare și
  pentru e-mailurile despre serviciu.
- **Artistul este operatorul pentru bacșișurile fanilor săi**: numele, mesajele, sumele și
  cererile de melodii. Același lucru este valabil pentru celelalte plăți despre care Stripe ne
  anunță din contul artistului. Noi le prelucrăm și pe unele, și pe celelalte pentru artist, ca
  persoană împuternicită de el, conform [Acordului de prelucrare a datelor](/ro/dpa/). Dacă
  ești fan sau l-ai plătit pe artist pentru altceva, artistul este cel care răspunde pentru
  datele tale. Poți contacta artistul sau pe noi; noi îi transmitem artistului ce îl privește
  și îl ajutăm să răspundă.

## Acest site

Site-ul este static și găzduit pe **GitHub Pages**. În calitate de gazdă, GitHub primește adresa IP
și user-agentul de browser al oricui încarcă o pagină — este o simplă înregistrare de server web,
se întâmplă înainte să ruleze vreun cod al nostru și nu o putem opri.
GitHub le prelucrează conform propriei
[declarații de confidențialitate](https://docs.github.com/en/site-policy/privacy-policies/github-privacy-statement).
Noi nu citim acele jurnale, iar GitHub nu ni le arată.

Site-ul este livrat prin **Cloudflare**, care vede, prin urmare, și el adresa IP și user-agentul de
browser ale fiecărei cereri și filtrează traficul rău intenționat. Ca să deosebească oamenii de boți,
Cloudflare poate rula o mică verificare în browserul tău și poate seta un **cookie de securitate
strict necesar** (cum ar fi `cf_clearance` sau `__cf_bm`). Noi nu putem citi din el nimic despre tine.

Dincolo de scripturile proprii ale Cloudflare pentru securitate și viteză, aceste pagini încarcă **un
singur lucru de la altcineva**: micul script Cloudflare Web Analytics descris mai jos. Fonturile,
pictogramele și imaginile sunt servite chiar de live.tips. Nu există Google Analytics, nici tag
manager, nici pixel publicitar, nici widget încorporat.

### Statistici de vizitare

Folosim **Cloudflare Web Analytics** pentru că vrem să știm dacă folosește cineva măcar acest proiect.
Rulează pe acest site și în **versiunea de browser** a aplicației, care este servită de la aceeași
adresă. Ne spune, sub formă de totaluri: câte vizite au fost, ce pagini au fost deschise, de pe ce site
a venit o vizită, țara, tipul de browser, de sistem și de dispozitiv și cât de repede s-au încărcat
paginile. Paginile de bacșiș pe care fanii le deschid la `tip.live.tips` nu îl conțin.

Nu setează cookie-uri, nu stochează nimic în browserul tău și nu te urmărește pe alte site-uri web. Nu
legăm aceste statistici de contul tău, iar ele nu includ niciodată bacșișurile tale, cheia ta Stripe sau
ceva din ce tastezi. Dacă preferi ca vizita ta să nu fie numărată, un program de blocare a conținutului
care blochează `cloudflareinsights.com` îl oprește, iar totul funcționează în continuare.

Aceste pagini ale site-ului stochează **două valori în `localStorage`-ul browserului tău**, ambele
setate de tine, ambele lizibile doar de la această adresă și niciuna trimisă vreodată undeva
(versiunea de browser a aplicației stochează mai mult; vezi *Modul unu*):

| Cheie | Ce reține |
| --- | --- |
| `lt-landing-theme` | dacă ai ales culori deschise, întunecate sau automate |
| `lt-langbar-dismissed` | că ai închis bannerul „disponibil și în limba ta” |

Ștergerea datelor din browser le elimină. Nu sunt cookie-uri, nu sunt partajate și nu identifică pe nimeni.

## Aplicația are două moduri, iar diferența dintre ele este toată povestea

Tot ce urmează depinde de o singură întrebare: **te-ai autentificat?**

### Modul unu — fără cont. Rămâne varianta implicită, rămâne neschimbat.

Aplicația rulează **pe dispozitivul artistului**, iar tot ce știe se află acolo:

- **Cheia restricționată Stripe** este păstrată în seiful de chei al dispozitivului (Keychain pe
  iOS/macOS, Keystore pe Android) și este trimisă exclusiv către `api.stripe.com`. **În versiunea de
  browser nu există seif de chei:** cheia este păstrată în spațiul de stocare propriu al acelui
  browser, care oferă o protecție mai slabă. Folosește versiunea de browser doar pe un dispozitiv în
  care ai încredere și, când poți, preferă o aplicație instalată.
- **Istoricul bacșișurilor, istoricul sesiunilor, obiectivul, lista de cereri de melodii și setările
  aplicației** sunt stocate în memoria locală a dispozitivului. Aici intră și numele și mesajele pe
  care fanii le atașează bacșișurilor.
- **Elimină-ți profilurile din aplicație înainte să o dezinstalezi.** Pe dispozitivele Apple, cheia
  poate rămâne în seiful de chei după dezinstalare, iar pe Android propria ta copie de rezervă Google
  poate include datele aplicației. De asemenea, poți revoca oricând cheia în Stripe. Nu există copie
  de rezervă în cloud la noi.

**Doar cu Stripe, noi nu primim niciodată nimic din toate acestea.** Dacă activezi Revolut, MobilePay
sau Monzo, se creează o pagină de bacșiș pe serverul nostru, vezi *Releul*. Aplicația în sine este
livrată fără SDK de analitică, fără raportare a erorilor și fără cod publicitar — niciunul, nici măcar
dezactivat. Singurul adaos este în **versiunea de browser**, unde pagina care încarcă aplicația
conține statisticile de vizitare descrise la *Acest site*. (Notificările push există, dar sunt o
funcție pentru conturi autentificate și sunt oprite până când le pornești — vezi *Modul doi*. Unui
dispozitiv fără cont nu i se trimite niciodată vreuna.)

Trei precizări, ca toate acestea să rămână exact adevărate:

- Aplicația preia **cursurile de schimb valutar** o dată pe zi de la API-uri publice de cursuri
  (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`). Sunt simple cereri pentru o listă
  publică de cursuri. Nu transportă nicio informație despre tine, despre artist sau despre vreun bacșiș
  — dar, ca orice cerere web, îți dezvăluie adresa IP acelor servicii.
- Dacă folosești **versiunea de browser** a aplicației, browserul tău o descarcă de pe gazda noastră
  statică, iar statisticile de vizitare se aplică (vezi *Acest site* mai sus).
- Aplicația include software-ul **Firebase** al Google, care pornește odată cu aplicația chiar dacă nu
  te autentifici niciodată. Versiunea de browser încarcă acel software, precum și motorul care
  desenează aplicația, de pe serverele Google (`gstatic.com`), așa că Google îți vede adresa IP. Nu
  primește niciun bacșiș și nicio cheie Stripe.

### Modul doi — te-ai autentificat. Atunci o parte din date părăsesc dispozitivul, în mod intenționat.

Autentificarea este un act deliberat. Nimic nu te autentifică în locul tău și nimic din aplicație nu
încetează să funcționeze dacă nu o faci niciodată. Te autentifici pentru că vrei un al doilea
dispozitiv: telefonul din buzunar și tableta de pe scenă arătând aceeași seară, aceleași trupe,
același istoric.

Asta funcționează doar dacă le ține un server. **Așa că le ține, iar acesta este prețul onest al celui
de-al doilea dispozitiv.**

Serverul este **Firebase**, care înseamnă Google. Există trei feluri de a avea un cont:

- **Autentificare cu Apple** sau **Autentificare cu Google** — Firebase Auth primește tot ce îi predă
  furnizorul: un id de utilizator (uid) și, de obicei, o adresă de e-mail și un nume. (La Apple poți
  să îți ascunzi adresa de e-mail; Apple ne dă atunci o adresă de redirecționare în locul ei și ne
  predă numele tău doar chiar prima oară când te autentifici.)
- **Un cont de invitat** — un cont anonim, fără e-mail și fără nume. Se sincronizează și poate
  fi revocat, dar nu există nimic cu care să îl recuperezi dacă pierzi dispozitivul. Este un
  uid și nimic mai mult. Bacșișurile cu cardul funcționează diferit pentru un invitat, vezi
  *Cheia ta Stripe când te autentifici*, iar un cont de invitat nu primește notificări push.

**Putem vedea acea adresă de e-mail și acel nume.** Ele apar în consola noastră Firebase, în lista de
conturi. Le folosim ca să îți administrăm contul și, rareori, ca să îți scriem despre serviciul în sine:
o problemă care te afectează, o schimbare importantă sau întrebarea dacă serviciul ar trebui să
continue. Nu trimitem marketing sau newslettere și nu dăm adresa nimănui, cu excepția companiilor care
transportă mesajul pentru noi (vezi *Cine ce prelucrează*). Dacă nu vrei astfel de e-mailuri, spune-ne
într-un răspuns și ne oprim.

Odată autentificat, contul primește propriul lui colț privat în baza de date **Cloud Firestore** a
Google, la `users/<your uid>/`. Regulile de securitate acordă acel colț acelui uid **și nimănui
altcuiva** — niciun alt cont nu îl poate citi, nici măcar ghicind adrese URL. Înăuntru:

| Ce | De ce se află acolo |
| --- | --- |
| **Trupele** tale — nume, țara în care primești banii, setările borcanului de bacșiș și ale metodelor de plată, textul afișului, obiectivele și **lista ta de cereri de melodii** | ca o trupă să existe pe fiecare dispozitiv pe care te autentifici |
| **Starea conexiunii Stripe a fiecărei trupe** — test sau live, tipul și ultimele patru caractere ale cheii (`rk_live_…wxyz`), când ai conectat-o, id-ul nostru pentru conexiune, id-ul Stripe al webhookului și când a ajuns Stripe prima oară la noi | ca fiecare dispozitiv să poată arăta dacă bacșișurile cu cardul sunt conectate |
| O **listă a bacșișurilor cu cardul stocate** — id-ul Stripe al fiecărui bacșiș, unde se află în istoricul tău și când l-am stocat, fără nume și fără mesaje | ca un bacșiș anunțat de două ori să fie stocat o singură dată |
| **Setările aplicației**, inclusiv preferințele tale de notificare | ca un dispozitiv pe care îl adaugi să fie deja configurat |
| **Înregistrările sesiunilor și istoricul bacșișurilor** — inclusiv **numele și mesajele pe care fanii le atașează bacșișurilor** și orice **melodie cerută de un fan** | pentru că exact acel istoric ai cerut să îl vezi pe celălalt dispozitiv |
| **Sesiunea live** care se desfășoară chiar acum | ca un al doilea ecran să se poată alătura concertului din seara asta |
| **Dispozitivele** tale — numele pe care fiecare și-l dă („iPhone-ul lui Nikita”), platforma și modelul lui, limba interfeței lui, dacă este un dispozitiv partajat al localului, pentru ce trupe ține o cheie Stripe și ultimele patru caractere ale acelei chei, dacă poate scana un cod, id-ul ultimului transfer al unei chei pe el, când a fost văzut prima și ultima oară și (dacă ai activat notificările) un **token de push** | ca Setări → Securitate să le poată lista, ca aplicația să îți poată spune unde se află cheia ta, ca să poată transfera cheia pe alt dispozitiv, ca o notificare să ajungă la dispozitivul potrivit în limba potrivită și ca tu să poți revoca unul |
| Un mic **document de profil** — numele de cont pe care l-ai ales, furnizorul pe care l-ai folosit, ce versiune a termenilor ai acceptat, în ce limbă și când, precum și când ți-a arătat aplicația prima dată o modificare a lor | ca selectorul de conturi să îl poată eticheta și ca noi să putem ști ce termeni ți se aplică |
| **Modurile de conectare pe care le-ai păstrat** ultima dată când le-ai ales în „Sign out everywhere else” — id-ul pe care Google sau Apple l-a dat contului tău și de când este valabil | ca numai acestea să îți poată deschide contul |
| Un **flux de clopoțel** — o listă plafonată cu bacșișurile și cererile de melodii recente care au sosit cât timp nu rula niciun concert | ca să poți recupera ce ai ratat |

Iar acum partea importantă, pe șleau: **fără cont și doar cu Stripe, numele și mesajul unui fan
nu ajung niciodată pe serverul nostru. Cu cont, ele se stochează pe serverele Google, sub
uid-ul artistului, ca parte din istoricul propriu sincronizat al acelui artist**, iar — după
cum explică secțiunile următoare — **acum cel mai adesea serverul nostru este cel care le scrie
acolo.** Niciun alt cont nu le poate citi și nu deducem nimic din ele. În calitate de
administrator al serviciului avem acces tehnic la baza de date și îl folosim doar ca să rulăm,
să securizăm și să reparăm serviciul. Numele și mesajele sunt eliminate după **24 de luni**;
sumele rămân atâta timp cât trăiește trupa.

Deconectarea readuce dispozitivul în modul local. Nu șterge datele contului — vezi *Ștergerea
lucrurilor*, mai jos.

#### Cheia ta Stripe când te autentifici

**O cheie pe care o conectezi în aplicația actuală rămâne pe dispozitivele tale.** Aplicația o
salvează pe dispozitivul pe care o lipești și o folosește doar ca să comunice cu Stripe.
Serverul nostru nu o poate citi și nu o poate folosi. Cheia trece prin serverul nostru doar
dacă o transferi pe un alt dispozitiv, iar atunci este criptată și noi nu o putem deschide.
Acest lucru este valabil cu cont, ca invitat și fără cont.

- **Într-o aplicație instalată**, cheia stă în seiful de chei al dispozitivului.
- **Într-un browser, și cheia unui artist autentificat stă acum în spațiul de stocare propriu
  al acelui browser.** Este o protecție mai slabă decât un seif de chei: un script dăunător de
  pe pagina noastră ar putea să o citească. Folosește versiunea de browser doar pe un
  dispozitiv în care ai încredere și preferă o aplicație instalată când poți.
- **Un alt dispozitiv primește cheia doar dacă o pui tu acolo,** lipind-o sau transferând-o,
  vezi mai jos. Un dispozitiv fără cheie poate totuși să ruleze concerte și să îți arate
  bacșișurile.
- **Un dispozitiv partajat al localului nu primește niciodată o cheie.**

#### Ce păstrăm în locul cheii

Dacă ești autentificat cu Apple sau Google, aplicația configurează un **webhook** în contul tău
Stripe, ca bacșișurile cu cardul să ajungă pe toate dispozitivele tale. Acesta este o adresă de
pe serverul nostru la care Stripe anunță plățile. Pentru fiecare trupă păstrăm:

- **secretul de semnare** al webhookului. El dovedește că o înștiințare vine cu adevărat de la
  Stripe. Nu oferă niciun acces la contul tău Stripe. Îl stocăm criptat (o cheie AES-256
  per-secret, la rândul ei împachetată de Google Cloud KMS);
- **id-urile** contului tău, trupei, webhookului și webhookului pe care l-a înlocuit, precum și
  dacă este în modul test sau live;
- id-urile **linkului tău de bacșiș** și ale **linkurilor tale de cerere de melodie**, inclusiv
  ale celor anterioare, cu titlurile melodiilor, ca să putem recunoaște un bacșiș;
- un **marcaj** aleatoriu care arată care dintre trupele tale folosesc același cont Stripe, ca
  o plată la cititorul de carduri să fie numărată o singură dată;
- **când** ai conectat Stripe, când a ajuns Stripe prima oară la noi și cât de departe am ajuns
  cu listarea bacșișurilor tale mai vechi.

Niciun cont nu poate citi această înregistrare, nici măcar al tău. Părțile de care are nevoie
aplicația ta sunt în tabelul de mai sus. Înregistrarea dispare când deconectezi Stripe, elimini
trupa sau ștergi contul.

**Un cont de invitat nu are webhook și, odată ce cheia unui invitat se află doar pe
dispozitivul lui, nu păstrăm nicio astfel de înregistrare pentru ea.** Bacșișurile cu cardul
sosesc doar cât timp aplicația este deschisă pe dispozitivul care ține cheia. Acel dispozitiv
întreabă el însuși Stripe și salvează bacșișurile în contul invitatului. Același lucru este
valabil pentru un artist autentificat a cărui cheie nu permite webhookuri, până când își
creează una nouă.

#### Despre ce ne anunță Stripe, și atunci când nu este un bacșiș

Un webhook nu poate fi limitat la bacșișuri. **Stripe ne anunță despre fiecare checkout
finalizat și despre fiecare plată reușită din contul tău Stripe,** inclusiv despre cele care nu
au nicio legătură cu live.tips. O astfel de înștiințare poate conține ce știe Stripe despre
plătitor, cum ar fi un nume, o adresă de e-mail, o sumă și ultimele cifre ale unui card.

Serverul nostru citește fiecare înștiințare ca să afle dacă este vorba de un bacșiș. **Un
bacșiș** este o plată făcută printr-unul dintre linkurile tale live.tips sau o plată la un
cititor de carduri. Plățile la cititorul de carduri nu conțin nimic care să deosebească un
bacșiș de o vânzare, așa că **fiecare dintre ele se consideră bacșiș**, fără nume. Când
aplicația recuperează pentru prima dată bacșișurile mai vechi, se uită înapoi cel mult până la
două zile înainte să fi creat trupa, așa că și vânzările la cititorul de carduri dinainte să fi
conectat Stripe pot apărea ca bacșișuri. Dacă vinzi și lucruri cu un cititor de carduri,
folosește pentru asta un cont Stripe separat.

**Din tot restul nu stocăm nimic:** niciun nume, nicio sumă, nicio copie a înștiințării și
nicio intrare în jurnal cu conținutul ei.

În timp ce conectezi Stripe, Stripe ne anunță și despre o modificare a linkului tău de plată.
Aplicația face acea modificare ca să testeze conexiunea, iar înștiințarea nu conține nimic
despre un plătitor.

#### Transferarea cheii pe un alt dispozitiv

Poți transfera cheia între două dispozitive autentificate în contul tău. Unul arată un cod,
celălalt îl scanează. **Cheia trece prin serverul nostru criptată, iar noi nu o putem
deschide:** ceea ce o deschide se află doar în codul de pe ecran, iar acesta nu ajunge
niciodată la noi. Cât timp transferul este deschis, păstrăm și id-urile trupei și ale
dispozitivului care a făcut cererea. Cheia criptată poate fi preluată timp de cinci minute și
doar din contul tău. Înregistrarea se șterge când celălalt dispozitiv are cheia, iar altfel în
aproximativ 15 minute.

#### Cheile Stripe pe care încă le păstrăm

Versiunile anterioare ale aplicației mutau pe serverul nostru cheia unui artist autentificat
sau a unui invitat. Dacă ai conectat Stripe în acel fel, cele de mai jos se aplică până când
faci trecerea, cel târziu până la 15 ianuarie 2027:

- **Cheia se află încă pe serverul nostru,** criptată la fel ca secretul de semnare. Niciun
  cont nu o poate citi înapoi, nici măcar al tău. Serverul nostru o poate decripta.
- **O folosim doar ca să ajungem la Stripe pentru tine:** ca să creăm și să modificăm linkurile
  tale de bacșiș și linkurile tale de cerere de melodie, ca să îți citim bacșișurile și ca să
  administrăm un webhook acolo unde cheia permite unul. Pentru asta, aplicația ta ajunge la
  Stripe prin serverul nostru.
- **Împreună cu cheia păstrăm** id-urile contului tău și ale trupei, precum și linkul tău de
  bacșiș și linkurile tale de cerere de melodie, cu titlurile melodiilor. Dacă cheia permitea
  un webhook, păstrăm și id-ul și secretul de semnare ale acestuia.
- **Când îți citim bacșișurile, serverul nostru dă și peste celelalte plăți din contul tău
  Stripe.** Din ele nu stocăm nimic.
- **Serverul nostru nu acceptă chei noi.** O versiune anterioară a aplicației nu mai poate
  conecta nicio cheie. Reîncarcă pagina sau actualizează aplicația ca să conectezi Stripe; cheia
  nouă rămâne atunci pe dispozitivul tău.

**Cum se încheie.** Aplicația îți va cere să creezi o cheie nouă în Stripe, care apoi rămâne
pe dispozitivul tău. **Ultima zi pentru asta este 14 ianuarie 2027**, aceeași zi pentru
toți. **De îndată ce noua ta cheie este conectată, ștergem copia noastră a celei vechi.**
Șterge cheia veche și din Stripe; aplicația îți arată care este.

**Dacă nu faci trecerea la timp, ștergem cheia stocată pe 15 ianuarie 2027.** Până când este
ștearsă, cheia rămâne criptată și o folosim doar așa cum este descris mai sus. Fanii te pot
plăti în continuare, dar este posibil ca bacșișurile cu cardul să nu mai sosească în
aplicație până când conectezi o cheie nouă. Păstrăm înregistrarea linkurilor de bacșiș ale
trupei, fără cheie, ca linkurile tale să fie recunoscute în continuare când revii.

#### Ce schimbă autentificarea

Spus fără eufemisme: **pentru un cont autentificat, există un server live.tips pe traseul
dintre Stripe și istoricul tău.** Tot nu atingem niciodată banii — un bacșiș cu cardul este
creat în contul tău Stripe, se decontează în soldul tău Stripe și este plătit după calendarul
tău Stripe. Ceea ce schimbă autentificarea este traseul *datelor*, nu traseul *banilor*. Dacă
nu te autentifici niciodată, nimic din toate acestea nu se aplică, iar aplicația comunică în
continuare direct cu `api.stripe.com` și cu nimeni altcineva.

#### Adăugarea unui dispozitiv prin cod QR

Ca să adaugi un dispozitiv, afișezi un cod QR de pe un dispozitiv deja autentificat. Codul este
aleatoriu, **de unică folosință și expiră în două minute**, iar dispozitivul nou nu primește
nimic până când nu apeși *confirmă* pe cel vechi. Cât timp acel schimb este deschis, păstrăm
codul, numele pe care și l-a dat dispozitivul nou și platforma lui — iar înregistrarea se
șterge când codul expiră. Un cod QR fotografiat nu ajută la nimic fără apăsarea ta de
confirmare. Adăugarea unui dispozitiv nu îi dă niciodată cheia ta Stripe.

## Cererile de melodii

O trupă poate activa **cererile de melodii**: fanii aleg atunci o melodie din lista artistului și,
opțional, plătesc ca să o urce în coadă. O cerere este doar un bacșiș care poartă în plus **ce melodie**
a fost cerută — așa că aceleași nume și mesaj pe care un fan le poate atașa unui bacșiș se aplică și
aici, iar ea este stocată și păstrată exact ca orice alt bacșiș (mai jos). Coada publică pe care o vede
un fan arată doar **totalurile pe melodie** — cât a strâns o melodie și pe ce loc se află — și nu poartă
**niciun nume de fan**. Fără cont, întreaga listă de cereri de melodii și istoricul ei trăiesc doar pe
dispozitiv.

## Notificările push

Când ești autentificat, aplicația îți poate trimite o **notificare push** — dar numai dacă o activezi,
per dispozitiv, și numai după ce sistemul de operare al dispozitivului tău acordă permisiunea. Există
pentru un singur lucru: un bacșiș sau o cerere de melodie care sosește **cât timp nu rulezi niciun
concert**, ca să afli de bacșișul pe care altfel l-ai fi ratat. Un bacșiș care sosește cât timp scena
ta este live nu trimite nimic — deja îl urmărești.

Există o singură excepție. Dacă serverul nostru încă păstrează cheia ta Stripe, îți trimitem
și **un** memento, înainte de ultima zi în care poți crea o cheie nouă, care rămâne pe
dispozitivul tău. Ajunge pe fiecare dispozitiv pe care ai activat notificările. Notăm în
contul tău când l-am trimis, ca să nu îl primești de două ori. Nota este ștearsă odată cu
contul tău.

- Ca să livreze un push, **Firebase Cloud Messaging (FCM)** al Google are nevoie de un **token de
  push** pentru dispozitiv. Pe dispozitivele Apple, mesajul trece și prin Apple. Stocăm tokenul, și
  limba interfeței dispozitivului, în înregistrarea proprie a dispozitivului din contul tău, iar el
  este șters în clipa în care oprești notificările, revoci dispozitivul sau te deconectezi. Tokenii
  morți sunt eliminați automat.
- Notificarea în sine spune ce a sosit — o sumă și numele unui fan sau titlul unei melodii, dacă a
  lăsat vreunul. Aceeași listă scurtă este păstrată în **fluxul de clopoțel** al contului tău, plafonat
  la cele mai recente o sută de intrări, ca să poți derula înapoi prin ce a venit cât timp ai fost plecat.
- Pe web, livrarea unui push necesită un mic **service worker** la rădăcina site-ului și SDK-ul de
  mesagerie Firebase, pe care browserul tău îl preia de la Google (`gstatic.com`) prima oară. Push-ul
  web este apoi transportat de propriul serviciu de push al browserului tău (pentru Chrome, cel al
  Google). La noi nu se stochează niciun token de push decât dacă ai activat notificările.
- **Un cont de invitat și un dispozitiv fără cont nu primesc niciun push**, pentru că un push are nevoie
  de un cont către care să putem livra și de un token pe care ai ales să-l dai.

## Unde stau fizic toate acestea

Cloud Firestore, Cloud Functions ale noastre și cheia Cloud KMS care protejează secretele de
mai sus sunt găzduite în **Uniunea Europeană** — baza de date în multiregiunea `eur3` a Google,
funcțiile și inelul de chei în `europe-west1`.

**Firebase Authentication rulează în Statele Unite.** Dacă te autentifici, id-ul tău de utilizator și,
dacă nu ești invitat, adresa ta de e-mail și numele tău sunt prelucrate acolo. Firebase Cloud
Messaging, care transportă notificările push, poate prelucra date oriunde are Google facilități.
Resend, care ne transportă e-mailurile, își stochează datele în Statele Unite. Cloudflare și GitHub
funcționează prin servere din întreaga lume.

Aceste transferuri se bazează pe **Cadrul UE–SUA privind confidențialitatea datelor** (Data Privacy
Framework) acolo unde compania este certificată și, în celelalte cazuri, pe **clauzele contractuale
standard** ale Comisiei Europene din termenii de prelucrare a datelor ai acelei companii. Scrie-ne
dacă vrei să știi unde le poți citi.

Google acționează ca persoană împuternicită de noi, conform [termenilor de confidențialitate și
securitate Firebase](https://firebase.google.com/support/privacy) și propriei sale [politici de
confidențialitate](https://policies.google.com/privacy). Ca orice furnizor mare, Google poate implica
infrastructură din afara UE pentru suport și securitate; asta este guvernată de acei termeni, nu de
noi. Notificările push, odată predate către Firebase Cloud Messaging și către serviciul de push al
browserului sau telefonului tău, călătoresc peste infrastructura acelor companii ca să ajungă la
dispozitivul tău.

## Stripe

Când un fan plătește cu cardul, se află pe pagina de checkout a **Stripe**, nu pe a noastră. Stripe
colectează și prelucrează datele lui de plată în calitate de operator independent, conform
[Politicii de confidențialitate Stripe](https://stripe.com/privacy). Noi nu vedem niciodată numere de
card.

Aplicația tratează drept bacșișuri și plățile făcute la un cititor de carduri pe același cont Stripe,
așa că acele plăți, fără nume, apar în istoricul artistului.

Cum ajung bacșișurile la tine depinde de mod:

- **Fără cont**, aplicația artistului își citește propriile bacșișuri din Stripe folosind cheia
  restricționată a artistului — direct de pe dispozitiv către `api.stripe.com`. **Pe acel traseu nu
  există niciun server live.tips.**
- **Când ești autentificat cu Apple sau Google**, Stripe anunță serverul nostru despre plăți,
  iar noi salvăm bacșișurile în istoricul propriu din Firestore al acelui artist. Un dispozitiv
  care ține cheia citește și el însuși bacșișurile din Stripe, în timpul unui concert și ca să
  le recupereze pe cele anterioare, și le trimite serverului nostru, care stochează fiecare
  bacșiș o singură dată. **În acest mod există un server live.tips pe traseu** — pentru datele
  bacșișului, niciodată pentru bani. Numele și mesajul unui fan, dacă a lăsat vreunul,
  călătoresc cu bacșișul în istoricul propriu al acelui artist și se opresc acolo. Împreună cu
  fiecare bacșiș păstrăm referința Stripe a plății.
- **Ca invitat**, dispozitivul citește bacșișurile direct din Stripe și le salvează în
  istoricul propriu din Firestore al invitatului.
- **Cât timp încă păstrăm o cheie anterioară**, aplicația citește bacșișurile din Stripe prin
  serverul nostru.

## Releul — doar dacă Revolut, MobilePay sau Monzo sunt activate

Configurațiile doar-Stripe fără cont nu ating niciodată acest lucru.

Revolut, MobilePay și Monzo nu oferă nicio modalitate prin care o aplicație să confirme că o plată a
avut loc, așa că acele bacșișuri sunt rutate printr-un mic releu open-source pe care îl rulăm pe
**Firebase** — Cloud Functions și Firestore în `europe-west1`, cu pagina de bacșiș a fanului servită
de la **`tip.live.tips/t/<id>`**. El nu atinge niciodată banii. Pentru ca dispozitivul tău să poată
administra pagina, aplicația creează un **id de utilizator anonim** în Firebase Authentication, fără
nume și fără e-mail. Iată tot ce prelucrează releul.

### Ce stochează artistul

Crearea unei pagini de bacșiș stochează **numele afișat al artistului, mesajul lui public, moneda lui
și identificatorii de plată pe care a ales să îi publice** (linkul lui de plată Stripe, numele de
utilizator Revolut, Box ID-ul MobilePay, numele de utilizator Monzo) și, dacă cererile de melodii sunt
activate, **lista lui publică de melodii și prețurile pe fiecare melodie**. Toate sunt informații pe
care artistul le publică oricum, în mod deliberat, către fani.

- **Retenție: o pagină de bacșiș în spatele căreia nu stă niciun cont este ștearsă automat după 90 de
  zile de inactivitate.** O pagină de bacșiș care aparține unui cont autentificat trăiește atâta timp
  cât trăiește trupa căreia îi aparține.
- Artistul o poate șterge **imediat** din aplicație, oricând.
- Aici nu se colectează nicio adresă de e-mail, nicio parolă, niciun nume legal și niciun fel de date
  bancare.
- Secretul paginii este stocat **doar ca hash**. Nu ți-am putea spune secretul nici dacă ne-ai cere-o;
  putem doar să verificăm unul.

### Ce trimite un fan

Formularul de bacșiș cere o **sumă** și, opțional, un **nume** și un **mesaj** — iar, pentru o cerere
de melodie, ce melodie. Acesta este tot formularul. Fără e-mail, fără număr de telefon, fără cont.
Poți lăsa bacșiș fără nume și fără mesaj; nu se întâmplă nimic dacă le omiți. Ambele pot fi afișate pe
un ecran în fața unui public, așa că te rugăm să nu scrii nimic sensibil despre tine sau despre
altcineva.

Unde ajunge acel text scris de fan, și pentru cât timp, depinde de dacă artistul este autentificat:

- **Dacă în spatele paginii de bacșiș nu stă niciun cont**, bacșișul este scris într-o **coadă de
  livrare** — un singur document care există pentru a fi predat ecranului artistului. Când ecranul
  afișează bacșișul, **dispozitivul artistului șterge acel document.** Ștergerea *este* confirmarea de
  primire. Dacă ecranul artistului este offline — telefon blocat, fără semnal — bacșișul **așteaptă în
  acea coadă aproximativ o oră**, ca să nu se piardă pur și simplu, și trece dincolo în clipa în care
  ecranul se reconectează. Dacă nu se reconectează nimeni, este **șters fără să fie văzut**, măturat
  după un orar. Pentru un artist fără cont, **acea coadă este singurul loc în care textul scris de un
  fan este stocat pe serverul nostru, iar ea este golită în aproximativ 70 de minute.**
  Există o excepție: dacă în acest timp artistul mută pagina într-un cont, bacșișurile în
  așteptare trec în istoricul acelui cont. Acolo, numele și mesajele sunt eliminate după 24 de
  luni.
  Ca să depistăm
  atingerile duble, păstrăm și o amprentă unidirecțională a unui bacșiș până când sosește următorul
  bacșiș sau până când pagina este ștearsă.
- **Dacă pagina de bacșiș aparține unui cont autentificat**, nu există nicio coadă. Serverul nostru
  scrie bacșișul **direct în istoricul propriu al acelui artist** sub uid-ul lui — în sesiunea din
  seara asta dacă rulează un concert, sau în arhiva proprie a trupei dacă nu. Acolo rămâne **atâta
  timp cât trăiește trupa**, cu excepția faptului că **numele și mesajul tău sunt eliminate după 24 de
  luni**. În același istoric se păstrează și bacșișurile cu cardul. Furnizorul de plăți al artistului
  își păstrează propriile înregistrări.
- Numele și mesajul tău sunt puse și în **nota de plată** care se deschide în Revolut, MobilePay sau
  Monzo — așa află artistul cine i-a lăsat bacșiș. Acele companii le prelucrează apoi conform propriilor
  politici de confidențialitate.
- Releul nu păstrează **niciun registru al bacșișurilor între artiști**. Nu îți poate arăta nici ție,
  nici nouă, nici altcuiva o listă cu cine cui i-a lăsat bacșiș între artiști.

### Adresele IP și protecția împotriva abuzurilor

Un formular deschis, în care poate posta oricine, are nevoie de ceva protecție împotriva boților, așa că:

- Adresa ta IP este trimisă către **Cloudflare Turnstile** — o verificare anti-bot care rulează pe
  pagina de bacșiș — pentru a verifica faptul că nu ești un bot. Turnstile este un produs Cloudflare și
  este folosit în locul unui CAPTCHA care te profilează. Releul propriu-zis rulează pe Firebase. Vezi
  [Politica de confidențialitate Cloudflare](https://www.cloudflare.com/privacypolicy/).
- Adresa ta IP este folosită și pentru a **limita rata** cererilor — trimiterea unui bacșiș, crearea
  unei pagini de bacșiș, folosirea unui cod de adăugare a unui dispozitiv. Ceea ce stocăm pentru asta
  este un **hash criptografic cu sare al IP-ului**, niciodată IP-ul în sine, timp de aproximativ
  **trei ore**, apoi este șters. Sarea este un secret de server: fără ea, codul refuză să stocheze
  absolut nimic, în loc să păstreze un hash care ar putea fi inversat.
- **Jurnalele operaționale ale Google** înregistrează detaliile tehnice ale cererilor către releu —
  URL, timp, stare — pentru o perioadă limitată. Codul nostru nu înregistrează niciun nume, niciun
  mesaj, niciun secret și niciun antet; câteva intrări conțin id-ul intern al unui cont sau al unui
  dispozitiv. Google acționează ca persoană împuternicită de noi.

### Contoare

Releul numără **câte bacșișuri** a transmis o anumită pagină de bacșiș, ca să putem depista abuzurile și
să știm dacă lucrul acesta este folosit măcar. Este un număr. Nu conține date despre fani.

## Cine ce prelucrează

| Cine | Ce primește | De ce |
| --- | --- | --- |
| **Google (Firebase)** | Conturile, datele sincronizate ale unui artist autentificat, secretul de semnare criptat, o cheie Stripe pe care încă o păstrăm (criptată), o cheie aflată pe drum între două dispozitive (criptată, iar noi nu o putem deschide), înștiințările pe care ni le trimite Stripe, releul, tokenii de push și livrarea lor, jurnalele de server | Contul opțional, releul opțional și notificările push |
| **Google Cloud KMS** | Cheile care împachetează un secret de semnare sau o cheie Stripe pe care încă o păstrăm (niciodată secretul în clar) | Menținerea lor ilizibile în repaus |
| **Apple** | Autentificarea ta, dacă folosești Autentificare cu Apple, și notificările push pe dispozitivele Apple | Autentificarea și notificările push |
| **Servicii de curs valutar** (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`) | Adresa IP a dispozitivului care cere cursurile zilei | Afișarea sumelor într-o singură monedă |
| **Stripe** | Datele de plată ale fanului, în calitate de operator independent; cererile pe care aplicația le face cu cheia artistului, direct de pe dispozitiv; și, cât timp încă păstrăm o cheie anterioară, cererile pe care serverul nostru le face cu ea | Bacșișurile cu cardul |
| **Cloudflare** | IP-ul și user-agentul oricui încarcă acest site; statisticile de vizitare descrise mai sus; și IP-ul fanului, pentru verificarea Turnstile de pe pagina de bacșiș. Și DNS-ul nostru. | Livrarea și protejarea site-ului, numărarea vizitelor, ținerea boților departe de formularul de bacșiș |
| **Resend** | Adresa de e-mail, numele și textul unui mesaj pe care îl trimitem unui utilizator autentificat | Trimiterea de e-mailuri de la live.tips |
| **GitHub** | IP-ul și user-agentul oricui încarcă acest site | Găzduirea site-ului |
| **Serviciul de push al browserului / telefonului tău** (de ex. cel al Google pentru Chrome) | Un token de push și conținutul notificării, dacă ai activat notificările | Livrarea notificărilor push |
| **Revolut / MobilePay / Monzo** | Orice face fanul în propria lor aplicație, inclusiv nota de plată | Acele metode de plată |

Nu vindem nimic nimănui, iar pe acea listă nu mai există nimeni altcineva.

## Temeiul legal, dacă ai nevoie de unul (GDPR)

- Menținerea unui cont pe care l-ai cerut, sincronizarea propriilor tale date pe propriile tale
  dispozitive, conectarea contului tău Stripe, trecerea unei chei criptate între dispozitivele
  tale, păstrarea unei chei Stripe anterioare până când faci trecerea, rularea releului pentru
  un artist care l-a activat și trimiterea unui push pe care l-ai activat: **executarea unui
  contract** cu artistul, articolul 6 alineatul (1) litera (b).
- Pentru bacșișurile fanilor și pentru celelalte plăți pe care le vedem în contul Stripe al
  unui artist, artistul decide, iar noi acționăm pentru artist. Temeiul legal este așadar al
  artistului: în mod normal **interesul legitim**, articolul 6 alineatul (1) litera (f), de a
  vedea și de a înregistra bacșișurile pe care le primește și de a le găsi printre plățile
  sale. Numele și mesajul sunt opționale, iar tu te poți opune. Din plățile care nu sunt
  bacșișuri nu stocăm nimic.
- Limitarea ratei, Turnstile, cotele bazate pe IP-uri hashuite și revocarea dispozitivelor:
  **interesul legitim**, articolul 6 alineatul (1) litera (f), de a împiedica distrugerea de către
  boți și fraudă a unui serviciu gratuit și deschis, și de a păstra conturile artiștilor în siguranță.
- Jurnalele de server: **interesul legitim** de a opera și securiza serviciul.
- Statisticile de vizitare și e-mailurile ocazionale despre serviciul în sine: **interesul legitim** de
  a ști dacă proiectul este folosit și de a le spune utilizatorilor lui ce îi afectează. Te poți opune
  oricăreia dintre ele, oricând.

Nu ești obligat să ne dai date. Fără cont pur și simplu nu putem oferi sincronizarea, iar fără
o cheie Stripe pe unul dintre dispozitivele tale aplicația nu poate conecta bacșișurile cu
cardul. Nu luăm în privința ta, prin mijloace automatizate, decizii care produc efecte juridice
sau efecte similare semnificative.

## Ștergerea lucrurilor

Asta contează mai mult decât orice promisiune pe care am putea-o face în legătură cu ea, așa că iată
exact ce există astăzi.

- **Cheia ta Stripe**: deconectarea din cont o șterge de pe acel dispozitiv. Deconectarea
  Stripe în aplicație o șterge de pe dispozitivul pe care faci asta; celelalte dispozitive ale
  tale își păstrează copia până când o elimini de acolo sau te deconectezi din cont. Doar
  ștergerea cheii în Stripe îi pune capăt peste tot.
- **Webhookul**: când deconectezi Stripe, elimini o trupă sau îți ștergi contul pe un
  dispozitiv care ține cheia, aplicația elimină webhookul din contul tău Stripe. Cât timp încă
  păstrăm o cheie anterioară, serverul nostru face asta în locul ei. Fără o cheie nu o poate
  face niciunul dintre ele, iar aplicația îți spune ce a rămas în Stripe de șters de către
  tine. În orice caz ștergem ce se află la noi și respingem tot ce mai trimite Stripe.
- **Fără cont**: elimină-ți profilurile din aplicație, apoi dezinstaleaz-o. Dacă ai avut o pagină de
  bacșiș, șterge-o mai întâi; altfel, este ștearsă după 90 de zile de inactivitate.
- **O trupă**: eliminarea unei trupe din aplicație șterge datele din cloud ale acelei trupe —
  setările, secretul de semnare, o cheie Stripe pe care încă o păstrăm, sesiunile, istoricul ei
  de bacșișuri, pagina ei de bacșiș și intrările ei din fluxul de clopoțel — împreună cu copia
  de pe dispozitiv. Ștergerea se încheie la scurt timp după ce o elimini.
- **O pagină de bacșiș**: șterge-o sau regenereaz-o din aplicație și este ștearsă din releu pe loc,
  inclusiv orice bacșișuri în așteptare.
- **Notificările push**: oprește-le pe un dispozitiv și tokenul lui de push este șters. Fluxul de
  clopoțel se golește odată cu trupa sau cu contul.
- **Un dispozitiv**: Setări → Securitate îți listează dispozitivele. Poți revoca unul sau te
  poți deconecta peste tot în altă parte. Deconectarea peste tot în altă parte încheie
  celelalte sesiuni; un singur dispozitiv revocat este deconectat data viitoare când este
  online, iar cheia lui Stripe este ștearsă atunci. Un dispozitiv furat poate păstra cheia, așa
  că șterge acea cheie și din Stripe.
- **Întregul tău cont**: aplicația îl șterge, din setările de autentificare ale contului tău,
  împreună cu fiecare trupă, pagină de bacșiș, istoric și dispozitiv care ține de el, cu
  secretele de semnare și cu orice cheie Stripe pe care încă o păstrăm. Celelalte dispozitive
  ale tale părăsesc apoi singure contul și îi șterg cheile Stripe: cel pe care aplicația este
  deschisă, la scurt timp după aceea, iar cel pe care este închisă sau care este offline, când
  deschizi data viitoare aplicația pe el cu o conexiune la internet. Dacă nu poți intra în
  aplicație, scrie la **[contact@live.tips](mailto:contact@live.tips)** și o vom face noi, de
  mână.
- **Ce rămâne o vreme**: înregistrările tehnice necesare pentru a finaliza ștergerea, pentru a
  împiedica celelalte dispozitive ale tale să scrie într-un cont șters și pentru a ignora
  mesajele repetate de la Stripe, timp de câteva zile, și eventualele copii de rezervă ale
  bazei de date până când expiră. Produsele, prețurile, linkurile de cereri de melodii și
  plățile din propriul cont Stripe al artistului îi aparțin artistului și rămân acolo; artistul
  poate dezactiva linkurile în Stripe.
- **Conturile nefolosite**: nu ștergem automat un cont pentru că nu este folosit. Șterge-l tu sau
  cere-ne nouă să o facem.

## Dacă ceva merge prost

Dacă date cu caracter personal pe care le deținem sunt expuse într-un mod care pune oameni în pericol,
raportăm acest lucru autorității finlandeze pentru protecția datelor în termen de 72 de ore de la data
la care am aflat și îi informăm pe oamenii și pe artiștii vizați fără întârzieri nejustificate.

## Drepturile tale

Ne poți cere:

- să îți dăm **o copie** a datelor pe care le deținem despre tine sau să le **rectificăm**;
- să le **ștergem**;
- să **restricționăm** modul în care le folosim cât timp se lămurește o chestiune;
- să îți predăm datele pe care ni le-ai dat, într-un format uzual, ca să le poți **muta în altă
  parte**;
- să ne oprim, acolo unde ne bazăm pe interesul legitim: ai **dreptul de a te opune**.

Scrie la **[contact@live.tips](mailto:contact@live.tips)**. Este gratuit și răspundem **în termen de o
lună**. Îți putem cere ceva care să arate că datele sunt ale tale.

De asemenea, poți depune o plângere la autoritatea de protecție a datelor de acolo unde locuiești. În
Finlanda, aceasta este **Biroul Ombudsmanului pentru protecția datelor**,
[tietosuoja.fi](https://tietosuoja.fi/en/), P.O. Box 800, 00531 Helsinki, tietosuoja@om.fi.

În practică, cea mai mare parte este deja în mâinile tale: un artist își poate șterge oricând din
aplicație o pagină de bacșiș sau o trupă, bacșișurile nelivrate ale fanilor de pe o pagină fără cont
sunt șterse în aproximativ o oră,
dacă pagina nu este mutată înainte într-un cont, iar dacă folosești doar Stripe și nu te autentifici niciodată, noi
nu am avut niciodată bacșișurile tale.

## Copii

live.tips nu se adresează copiilor. O pagină de bacșiș este deschisă oricui, așa că, dacă un copil a
lăsat un nume sau un mesaj, scrie-ne și vom ajuta la eliminarea lui.

## Modificări

Vom actualiza această pagină atunci când software-ul se schimbă. Dacă o modificare contează pentru
tine, aplicația te anunță când o deschizi, înainte ca modificarea să intre în vigoare, atunci când
putem. Nu trimitem e-mailuri individuale despre asta, cu excepția cazului în care legea ne obligă.
Pentru că întregul proiect este open source, **fiecare versiune anterioară a acestei politici se află
în istoricul git public** — poți vedea exact ce s-a schimbat și când.

## Limbă

Această politică este publicată în fiecare limbă acceptată de site, pentru comoditate. Dacă o
traducere și versiunea în engleză nu concordă, **versiunea în engleză este originalul**, dar diferența
nu este folosită niciodată pentru a-ți reduce drepturile.
