---
title: Jak live.tips nakládá s penězi (nijak)
description: Neexistuje žádný zůstatek live.tips, žádný výplatní kalendář, žádná provize. Tady je architektura, díky které jsou ta tři tvrzení nudná místo odvážných.
slug: jak-live-tips-naklada-s-penezi
---

Jakákoli kasička na spropitné může na svou úvodní stránku napsat „0% poplatek".
Zajímavější otázka zní, co by software musel udělat, aby si *začal* brát podíl, a
kolik z toho bys viděl.

U live.tips je odpověď: musel by se přestavět od základu. To není slib o našich
úmyslech, je to popis toho, kam peníze putují.

## Peníze přes nás nikdy neprocházejí

Když fanoušek ťukne na částku u karty, platba se vytvoří na **tvém** účtu Stripe,
připíše se na **tvůj** zůstatek Stripe a vyplatí se podle **tvého** kalendáře Stripe.
Jediným poplatkem je standardní zpracovatelský poplatek samotného Stripe, který ti
Stripe účtuje přímo, přesně tak, jako by to udělal, kdyby sis Stripe integroval sám.

Na naší straně žádný zůstatek není, protože se k nám peníze nikdy nedostanou. Nemohli
bychom si strhnout procenta, aniž bychom nejdřív postavili to, co peníze drží — a nic
takového neexistuje.

To platí, ať už se přihlásíš, nebo ne. Co přihlášení mění, je cesta *dat*, ne cesta
*peněz*, a další dvě sekce jsou upřímné přesně v tom, jak.

## Tvé klíče a kde žijí

Nastavení si vyžádá *omezený* API klíč Stripe, ne živý tajný klíč — ty odmítáme rovnou. Omezený
znamená, že klíč umí jen pár věcí: vytvořit odkaz na spropitné „zaplať, kolik chceš“, číst
platby ve tvém účtu, a pokud se přihlásíš přes Apple nebo Google, nastavit hlášení, která nám
Stripe posílá. Nemůže číst tvůj zůstatek, spouštět výplaty, vystavovat refundace ani přesouvat
peníze. *Může* ale číst záznamy o platbách a v nich je i to, co Stripe ví o plátci, třeba jméno
nebo e-mailová adresa. Kdyby zítra unikl, mohl by někdo ve tvém účtu vytvářet odkazy na
spropitné a číst tyto záznamy, dokud klíč nezrušíš. To stojí za ochranu.

**Klíč, který připojíš, zůstává na tvých vlastních zařízeních, ať jsi přihlášený, nebo ne.**
Sedí v klíčence samotného zařízení a aplikace ho používá jen ke komunikaci s `api.stripe.com`
přes TLS. V prohlížečové verzi žádná klíčenka není: klíč leží ve vlastním úložišti daného
prohlížeče, a to je slabší ochrana, takže ji používej jen na zařízení, kterému důvěřuješ. Dokud
používáš jen Stripe a žádný účet, nevidí žádný server live.tips tvůj klíč ani tvoje spropitné.
Aplikace sice stahuje veřejné směnné kurzy a načítá software Firebase od Googlu, ale ani jedno
nedostane klíč ani spropitné.

**Když se přihlásíš, klíč zůstává dál u tebe.** Tablet na pódiu ho dostane, jen když ho tam sám
dáš: vložíš ho, nebo naskenuješ kód a klíč putuje mezi tvými dvěma zařízeními zašifrovaný.
Cestou prochází naším serverem a my ho nemůžeme otevřít. Pokud se přihlásíš přes Apple nebo
Google, dostaneme od Stripe místo klíče *podpisové tajemství*. Dokazuje, že hlášení o platbě
opravdu přišlo od Stripe, a ve tvém účtu neotevírá nic. Uchováváme ho zašifrované. Zbytek
řekněme na rovinu: přihlášení staví server live.tips do cesty mezi Stripe a tvou historii
spropitného. Nikdy ne peníze — data.

**Dřívější verze to dělaly jinak.** Přesouvaly klíč přihlášeného umělce na náš server. Pokud
jsi Stripe připojil takto, klíč tam stále je, zašifrovaný (klíčem AES-256 zvlášť pro každé
tajemství, který je sám obalený přes Google Cloud KMS), a naše funkce ho používají jen ke
komunikaci se Stripe tvým jménem. Zmizí, když v aktuální verzi aplikace připojíš nový klíč.
Aplikace tě o to požádá a ukáže den, po kterém klíče, které zbývají, smažeme.

## Servery a co nedokážou

Jsou dva a oba jsou minimální.

**Přenašeč** existuje, protože Revolut, MobilePay a Monzo nejde z prohlížeče řídit
tak jako Stripe. Používá se, i když nemáš účet. Jejich zapnutí spustí hrstku funkcí
Firebase, které obsluhují tvou stránku se spropitným na `tip.live.tips`. Ukládá
veřejný profil tvé stránky se spropitným — zobrazované jméno a platební
identifikátory, které ses rozhodl zveřejnit — a u stránky, za kterou nestojí žádný
účet, nevede žádnou historii spropitného: spropitné čeká jen do chvíle, než ho
zobrazí tvoje pódiové zařízení, a co si nikdo nevyzvedl, je zhruba do 70 minut
smeteno pryč. Nevidí žádné peníze a po 90 dnech nečinnosti se sám smaže. Pokud
používáš jen Stripe a nikdy se nepřihlásíš, přenašeč nikdy žádné spropitné nevidí.

**Část kolem Stripe** existuje, teprve když se přihlásíš přes Apple nebo Google. Stripe hlásí
platby na tvém účtu na naši adresu, takže se tvoje spropitné dostane na všechna tvá zařízení, i
to, které přišlo mezi sety. Zahrnuje to i platby, které spropitné nejsou: ta hlášení čteme,
abychom je odlišili, a nic z nich neukládáme. Platby na platebním terminálu se všechny počítají
jako spropitné. Je to kopie události, ne kopie peněz. Nemůže pohnout ani centem. (Účet hosta
žádnou takovou adresu nemá: jeho zařízení se Stripe ptá samo a spropitné ukládá do účtu.)

Ani jeden server si nemůže vzít podíl, protože ani jeden není nikde blízko penězům.
Nejvíc, co který z nich dokáže, je selhat — a nastavení jen se Stripe a bez účtu
nezávisí ani na jednom.

## Účet, který si nemusíš zakládat

Aplikace se pořád spouští do profilu uloženého v zařízení, což je přesně to, čím
vždycky byla: tvoje kasička, tvůj klíč a tvoje historie spropitného žijí v zařízení.
(Když zapneš Revolut, MobilePay nebo Monzo, drží výše popsaný přenašeč i tvou stránku
se spropitným.) Není se kam registrovat.

Přihlásit se — přes Apple, přes Google nebo jako host — teď jde a existuje to z jediného
důvodu: druhé zařízení. Má-li tablet na pódiu a telefon v tvojí kapse ukazovat tentýž večer,
něco mezi nimi stát musí, a tím něčím je Firestore, databáze Googlu. Žijí tam tvoje kapely,
nastavení a historie spropitného — včetně jmen a vzkazů fanoušků. Klíč ke Stripe, který
připojíš, tam nežije. Žádný jiný uživatel tvůj kout nepřečte. My jako provozovatel technicky
můžeme a ten přístup používáme jen k provozu, zabezpečení a opravám služby. Jména a vzkazy se
odstraňují po 24 měsících. Samotné přihlášení, Firebase Authentication, se zpracovává ve
Spojených státech.

To je skutečná změna v příběhu o soukromí a zaslouží si být řečena na rovinu, ne
objevena: bez účtu a jen se Stripe žádný server live.tips spropitné nevidí; s účtem
ho náš server ukládá. Úplný seznam najdeš v [Zásadách ochrany osobních
údajů](/cs/privacy/). To je cena za druhé zařízení a je jen na tobě, jestli ji
zaplatíš, nebo odmítneš. Čeho se to nikdy nedotkne, jsou peníze — účet přesouvá tvoje
data, ne tvůj zůstatek, a podíl si pořád nebereme.

## Proč bys nám neměl věřit na slovo

Všechno výše uvedené se dá ověřit. Zdrojový kód má licenci MIT a je veřejný a web je
statický build nasazovaný přes GitHub Actions na GitHub Pages — žádná skrytá
infrastruktura, nic zkompilovaného za zavřenými dveřmi. Otevři při ukázkovém
spropitném záložku sítě a přečti si požadavky.

To je to skutečné tvrzení o produktu. Ne že nám máš věřit, ale že si to můžeš ověřit.
