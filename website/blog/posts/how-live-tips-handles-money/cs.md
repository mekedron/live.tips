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

Nastavení si vyžádá *omezený* API klíč Stripe, ne živý tajný klíč — ty odmítáme
rovnou. Omezený znamená, že klíč umí dvě věci: vytvořit odkaz na spropitné „zaplať,
kolik chceš" a číst platby ve tvém účtu. Nemůže číst tvůj zůstatek, spouštět výplaty,
vystavovat refundace ani přesouvat peníze. *Může* ale číst záznamy o platbách a v
nich je i to, co Stripe ví o plátci, třeba jméno nebo e-mailová adresa. Kdyby zítra
unikl, mohl by někdo ve tvém účtu vytvářet odkazy na spropitné a číst tyto záznamy,
dokud klíč nezrušíš. To stojí za ochranu.

**Bez účtu se k nám ten klíč nikdy nedostane.** Sedí v klíčence tvého vlastního
zařízení a odesílá se výhradně na `api.stripe.com` přes TLS. V prohlížečové verzi
žádná klíčenka není: klíč leží ve vlastním úložišti daného prohlížeče, a to je slabší
ochrana, takže ji používej jen na zařízení, kterému důvěřuješ. Dokud používáš jen
Stripe, nevidí žádný server live.tips tvůj klíč ani tvoje spropitné. Aplikace sice
stahuje veřejné směnné kurzy a načítá software Firebase od Googlu, ale ani jedno
nedostane klíč ani spropitné.

**Když se přihlásíš, klíč se přesune k nám** — protože klíč, který existuje jen na
jednom telefonu, nemůže obsloužit i tablet na pódiu. Zašifrujeme ho (klíčem AES-256
zvlášť pro každé tajemství, který je sám obalený přes Google Cloud KMS) a uložíme
tam, kde ho žádný účet nepřečte zpět, ani ten tvůj, a kde pohled do databáze ukáže
jen šifrovaný text. Naše funkce ho dešifrovat mohou, protože s ním komunikují se
Stripe tvým jménem. K ničemu jinému ho nepoužívají a do zařízení se už nikdy nepředá.
Řekněme to na rovinu: přihlášení staví server live.tips do cesty mezi Stripe a tvou
historii spropitného. Nikdy ne peníze — data.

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

**Část kolem Stripe** existuje, teprve když se přihlásíš. Protože tvůj klíč teď žije
u nás, tvoje aplikace žádá malou sadu našich funkcí, aby vytvořily tvůj odkaz na
spropitné a načetly tvoje spropitné, podle pevného seznamu operací. Pokud tvůj klíč
povoluje webhooky, Stripe nám navíc hlásí každé spropitné přímo, takže dorazí i to,
které přišlo mezi sety. Je to kopie události, ne kopie peněz. Nemůže pohnout ani
centem a slouží jen tomu jednomu účtu, kterému patří.

Ani jeden server si nemůže vzít podíl, protože ani jeden není nikde blízko penězům.
Nejvíc, co který z nich dokáže, je selhat — a nastavení jen se Stripe a bez účtu
nezávisí ani na jednom.

## Účet, který si nemusíš zakládat

Aplikace se pořád spouští do profilu uloženého v zařízení, což je přesně to, čím
vždycky byla: tvoje kasička, tvůj klíč a tvoje historie spropitného žijí v zařízení.
(Když zapneš Revolut, MobilePay nebo Monzo, drží výše popsaný přenašeč i tvou stránku
se spropitným.) Není se kam registrovat.

Přihlásit se — přes Apple, přes Google nebo jako host — teď jde a existuje to z
jediného důvodu: druhé zařízení. Má-li tablet na pódiu a telefon v tvojí kapse
ukazovat tentýž večer, něco mezi nimi stát musí, a tím něčím je Firestore, databáze
Googlu. Žijí tam tvoje kapely, nastavení a historie spropitného — včetně jmen a
vzkazů fanoušků — a také tvůj klíč ke Stripe, zašifrovaný jak výše. Žádný jiný
uživatel tvůj kout nepřečte. My jako provozovatel technicky můžeme a ten přístup
používáme jen k provozu, zabezpečení a opravám služby. Jména a vzkazy se odstraňují
po 24 měsících. Samotné přihlášení, Firebase Authentication, se zpracovává ve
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
