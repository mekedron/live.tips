---
title: Zásady ochrany osobních údajů
description: live.tips nenastavuje žádné vlastní cookies, nemá žádné reklamy a žádné sledování napříč weby, jen základní statistiky návštěvnosti bez cookies, a funguje i úplně bez účtu. Pokud se rozhodnete přihlásit, tady je přesně to, co se ukládá, kde, kým a jak dlouho.
updated: 2026-12-30
updated_label: Naposledy aktualizováno 30. prosince 2026
---

live.tips je open-source kasička na spropitné pro umělce. Provozuje ji **Nikita Rabykin**,
samostatný vývojář ve Finsku, nikoli firma. Pokud vám na čemkoli níže záleží, napište na
**[contact@live.tips](mailto:contact@live.tips)** — na té adrese je skutečný člověk.

Tyto zásady jsou upřímné i v těch nudných částech. Raději řekneme „vaše jméno uchováváme
tak dlouho, dokud máte kapelu“, než abychom tvrdili, že neuchováváme nic, a lhali.

## Krátká verze

- **Účet je volitelný.** Aplikace funguje úplně bez účtu a tak to je pořád výchozí. Pokud
  chcete mít své kapely a svou historii i na druhém zařízení, můžete se přihlásit — a pak
  se část z toho ukládá na server, a víc než dřív. Co přesně je co, je popsáno níže.
- **Žádné cookies nenastavujeme.** Cloudflare, které web chrání, může nastavit nezbytně
  nutné bezpečnostní cookie. Vlastní platební stránky Stripe používají cookies Stripe.
- **Základní statistiky návštěvnosti a nic víc.** Používáme Cloudflare Web Analytics,
  abychom viděli, kolik lidí k nám zhruba chodí. Nenastavuje žádné cookies a nesleduje vás
  na jiných webech. Reklamy tu nejsou.
- **Když se přihlásíte, můžeme vidět vaši e-mailovou adresu.** Při přihlášení přes Apple
  ji můžete skrýt. Používáme ji jen k tomu, abychom vám psali o službě samotné, nikdy k
  marketingu.
- **Vašich peněz se nikdy nedotkneme.** Spropitné jde přímo od fanouška na umělcův
  vlastní účet u Stripe, Revolutu, MobilePay nebo Monza. Žádný zůstatek live.tips nikdy
  neexistuje.
- **Bez účtu a jen se Stripe se váš klíč ani vaše spropitné nikdy nedostanou na server
  live.tips.** Pokud se přihlásíte, vaše spropitné prochází přes nás, abychom ho mohli dostat
  na vaše další zařízení. To je poctivá cena za přihlášení a je níže popsána v plném znění.
- **Klíč ke Stripe, který připojíte v aktuální verzi aplikace, zůstává na vašich zařízeních,**
  ať jste přihlášení, nebo ne. Náš server ho nemůže přečíst. Klíče, které přihlášení umělci
  připojili v dřívější verzi, jsou stále na našem serveru, zašifrované, dokud umělec nepřejde
  na nový klíč nebo dokud je nesmažeme. Viz *Klíče ke Stripe, které stále uchováváme*.
- **Push notifikace jsou nové, volitelné a jen pro přihlášené účty.** Na zařízení, které si
  je nikdy nezapnulo, se nic neposílá, a zařízení bez účtu nedostane žádnou vůbec.
- Servery, které provozujeme, běží na Firebase od Googlu. Existují pro případ, že si umělec
  zapne Revolut, MobilePay nebo Monzo — nebo že se přihlásí. Samotné přihlášení (Firebase
  Authentication) se zpracovává ve **Spojených státech**.

## Kdo za co odpovídá

- **My jsme správcem** (tím, kdo rozhoduje, proč a jak se údaje používají) u účtů a
  zařízení, u zabezpečení a ochrany před zneužitím, u statistik návštěvnosti a u e-mailů o
  službě.
- **Umělec je správcem údajů o spropitném svých fanoušků**: jmen, vzkazů, částek a žádostí o
  písničky. Totéž platí pro ostatní platby, které nám Stripe hlásí z umělcova účtu. Obojí
  zpracováváme pro umělce, jako jeho zpracovatel, podle naší [Smlouvy o zpracování osobních
  údajů](/cs/dpa/). Pokud jste fanoušek nebo jste umělci zaplatili za něco jiného, za vaše
  údaje odpovídá umělec. Můžete se obrátit na umělce nebo na nás; to, co se týká umělce, mu
  předáme a pomůžeme mu odpovědět.

## Tento web

Web je statický a hostovaný na **GitHub Pages**. Jako hostitel dostává GitHub IP adresu a
user-agent prohlížeče každého, kdo si načte stránku — jde o běžné logování webového
serveru, děje se dřív, než se spustí jakýkoli náš kód, a nemůžeme ho vypnout. GitHub tato
data zpracovává podle vlastního
[prohlášení o ochraně soukromí](https://docs.github.com/en/site-policy/privacy-policies/github-privacy-statement).
My do těchto logů nenahlížíme a GitHub nám je neukazuje.

Web se doručuje přes **Cloudflare**, které proto také vidí IP adresu a user-agent prohlížeče
u každého požadavku a odfiltrovává škodlivý provoz. Aby Cloudflare rozeznalo lidi od botů,
může ve vašem prohlížeči spustit malou kontrolu a nastavit **nezbytně nutné bezpečnostní
cookie** (například `cf_clearance` nebo `__cf_bm`). Nic o vás z něj vyčíst nemůžeme.

Kromě vlastních skriptů Cloudflare pro bezpečnost a rychlost načítají tyto stránky **od
někoho dalšího jedinou věc**: malý skript Cloudflare Web Analytics popsaný níže. Písma,
ikony i obrázky se servírují přímo z live.tips. Není tu žádná Google Analytics, žádný tag
manager, žádný reklamní pixel, žádný vložený widget.

### Statistiky návštěvnosti

Používáme **Cloudflare Web Analytics**, protože chceme vědět, jestli tenhle projekt vůbec
někdo používá. Běží na tomto webu a v **prohlížečové verzi** aplikace, která se servíruje
ze stejné adresy. V souhrnných číslech nám říká: kolik bylo návštěv, které stránky se
otevíraly, z jakého webu návštěva přišla, zemi, typ prohlížeče, systému a zařízení a jak
rychle se stránky načítaly. Stránky pro spropitné, které fanoušci otevírají na
`tip.live.tips`, tento skript neobsahují.

Nenastavuje žádné cookies, nic neukládá ve vašem prohlížeči a nesleduje vás na jiných
webech. Tyto statistiky nespojujeme s vaším účtem a nikdy neobsahují vaše spropitné, váš
klíč ke Stripe ani nic, co píšete. Pokud nechcete být započítáni, zastaví je blokátor
obsahu, který blokuje `cloudflareinsights.com`, a všechno bude fungovat dál.

Tyto webové stránky ukládají **dvě hodnoty do `localStorage` vašeho prohlížeče**, obě
nastavujete vy, obě jsou čitelné jen z této adresy a ani jedna se nikam neodesílá
(prohlížečová verze aplikace ukládá víc; viz *Režim jedna*):

| Klíč | Co si pamatuje |
| --- | --- |
| `lt-landing-theme` | zda jste zvolili světlé, tmavé nebo automatické barvy |
| `lt-langbar-dismissed` | že jste zavřeli banner „také dostupné ve vašem jazyce“ |

Vymazáním úložiště prohlížeče je smažete. Nejsou to cookies, nikam se nesdílejí a
neidentifikují nikoho.

## Aplikace má dva režimy a v tom rozdílu je celý příběh

Všechno níže se točí kolem jediné otázky: **přihlásili jste se?**

### Režim jedna — bez účtu. Pořád výchozí, pořád beze změny.

Aplikace běží **na umělcově vlastním zařízení** a všechno, co ví, žije tam:

- **Omezený klíč ke Stripe** je uložený v klíčence zařízení (iOS/macOS Keychain, Android
  Keystore) a odesílá se výhradně na `api.stripe.com`. **V prohlížečové verzi žádná klíčenka
  není:** klíč se uchovává ve vlastním úložišti daného prohlížeče, a to je slabší ochrana.
  Prohlížečovou verzi používejte jen na zařízení, kterému důvěřujete, a kde to jde, dejte
  přednost nainstalované aplikaci.
- **Historie spropitného, historie vystoupení, cíl, seznam žádostí o písničky a nastavení
  aplikace** se ukládají do lokálního úložiště zařízení. To zahrnuje jména a vzkazy, které
  fanoušci ke svému spropitnému připojí.
- **Než aplikaci odinstalujete, odstraňte v ní své profily.** Na zařízeních Apple může klíč
  po odinstalování zůstat v klíčence a na Androidu může vaše vlastní záloha Google obsahovat
  data aplikace. Klíč také můžete kdykoli zrušit ve Stripe. Na naší straně žádná záloha v
  cloudu není.

**Pokud používáte jen Stripe, nic z toho nikdy nedostaneme.** Pokud zapnete Revolut,
MobilePay nebo Monzo, vytvoří se na našem serveru stránka pro spropitné, viz *Relé*. Samotná
aplikace se dodává bez analytického SDK, bez hlášení pádů a bez reklamního kódu — vůbec
žádného, ani vypnutého. Jediný doplněk je v **prohlížečové verzi**, kde stránka, která
aplikaci načítá, obsahuje statistiky návštěvnosti popsané v části *Tento web*. (Push
notifikace existují, ale jsou funkcí pro přihlášené a jsou vypnuté, dokud si je nezapnete —
viz *Režim dva*. Na zařízení bez účtu se žádná nikdy neposílá.)

Tři upřesnění, aby to zůstalo přesně pravdivé:

- Aplikace si jednou denně stahuje **směnné kurzy** z veřejných kurzovních API
  (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`). Jde o prosté
  požadavky na veřejný seznam kurzů. Nenesou žádnou informaci o vás, o umělci ani o
  jakémkoli spropitném — ale stejně jako každý webový požadavek prozradí těmto službám
  vaši IP adresu.
- Pokud používáte **prohlížečovou verzi** aplikace, váš prohlížeč si ji stáhne z našeho
  statického hostingu a vztahují se na ni statistiky návštěvnosti (viz *Tento web* výše).
- Aplikace obsahuje software **Firebase** od Googlu, který se spouští spolu s ní, i když se
  nikdy nepřihlásíte. Prohlížečová verze načítá tento software a engine, který aplikaci
  vykresluje, ze serverů Googlu (`gstatic.com`), takže Google vidí vaši IP adresu. Žádné
  spropitné ani klíč ke Stripe nedostane.

### Režim dva — přihlásili jste se. Pak část dat ze zařízení odchází, záměrně.

Přihlášení je vědomý krok. Nikdo vás nepřihlásí za vás a nic v aplikaci nepřestane
fungovat, když se nepřihlásíte nikdy. Přihlásíte se, protože chcete druhé zařízení: telefon
v kapse a tablet na pódiu, které ukazují stejný večer, stejné kapely, stejnou historii.

To funguje jen tehdy, když je někde drží server. **Takže je drží, a to je poctivá cena za
druhé zařízení.**

Tím serverem je **Firebase**, což je Google. Účet můžete mít třemi způsoby:

- **Přihlášení přes Apple** nebo **přihlášení přes Google** — Firebase Auth dostane to, co
  mu poskytovatel předá: uživatelské id (uid) a obvykle e-mailovou adresu a jméno. (U Apple
  můžete svůj e-mail skrýt; Apple nám pak místo něj dá přeposílací adresu a vaše jméno předá
  jen úplně poprvé, když se přihlásíte.)
- **Účet hosta** — anonymní účet bez e-mailu a bez jména. Synchronizuje a lze ho odvolat, ale
  pokud přijdete o zařízení, není čím ho obnovit. Je to uid a nic víc. Spropitné kartou funguje
  u hosta jinak, viz *Váš klíč ke Stripe, když se přihlásíte*, a účet hosta nedostává žádné
  push notifikace.

**Tuto e-mailovou adresu a jméno můžeme vidět.** Zobrazují se v naší konzoli Firebase, v
seznamu účtů. Používáme je k provozu vašeho účtu a výjimečně k tomu, abychom vám napsali o
službě samotné: o problému, který se vás týká, o důležité změně nebo s otázkou, jestli má
služba pokračovat. Neposíláme žádný marketing ani newslettery a adresu nedáváme nikomu
kromě firem, které pro nás zprávu doručují (viz *Kdo co zpracovává*). Pokud takové e-maily
nechcete, napište nám to v odpovědi a přestaneme.

Jakmile jste přihlášení, dostane účet svůj vlastní soukromý kout v databázi Google **Cloud
Firestore**, na `users/<your uid>/`. Bezpečnostní pravidla přidělují tento kout tomu uid **a
nikomu jinému** — žádný jiný účet ho nepřečte, hádání URL v to počítaje. Uvnitř je:

| Co | Proč to tam je |
| --- | --- |
| Vaše **kapely** — jména, země, ve které dostáváte výplaty, nastavení kasičky a platebních metod, text plakátu, cíle a váš **seznam žádostí o písničky** | aby kapela existovala na každém zařízení, kam se přihlásíte |
| **Stav připojení každé kapely ke Stripe** — testovací, nebo ostré, druh a poslední čtyři znaky klíče (`rk_live_…wxyz`), kdy jste ho připojili, naše id připojení, id webhooku ve Stripe a kdy se nám Stripe poprvé ozval | aby každé zařízení mohlo ukázat, zda je spropitné kartou připojené |
| **Seznam uložených spropitných kartou** — id každého spropitného ve Stripe, kde ve vaší historii je a kdy jsme ho uložili, bez jmen a bez vzkazů | aby se spropitné, které je nahlášeno dvakrát, uložilo jednou |
| **Nastavení aplikace**, včetně vašich předvoleb oznámení | aby zařízení, které přidáte, bylo rovnou nastavené |
| **Záznamy o vystoupeních a historie spropitného** — včetně **jmen a vzkazů, které fanoušci ke svému spropitnému připojí**, a **jakékoli písničky, o kterou fanoušek požádal** | protože přesně tuhle historii jste chtěli vidět na druhém zařízení |
| **Živé vystoupení**, které právě běží | aby se druhá obrazovka mohla připojit k dnešnímu setu |
| Vaše **zařízení** — jméno, které si každé z nich dá („Nikitův iPhone“), jeho platforma a model, jazyk jeho rozhraní, zda jde o sdílené zařízení podniku, pro které kapely drží klíč ke Stripe a poslední čtyři znaky toho klíče, zda umí naskenovat kód, id posledního přesunu klíče na něj, kdy bylo poprvé a naposledy vidět, a (pokud jste zapnuli oznámení) **push token** | aby je Nastavení → Zabezpečení mohlo vypsat, aby vám aplikace mohla říct, kde váš klíč je, aby mohla klíč přesunout na jiné zařízení, aby oznámení dorazilo na správné zařízení ve správném jazyce a abyste některé mohli odvolat |
| Malý **dokument profilu** — jméno účtu, které jste si zvolili, přes kterého poskytovatele jste se přihlásili, kterou verzi podmínek jste přijali, v jakém jazyce a kdy, a kdy vám aplikace poprvé ukázala jejich změnu | aby ho přepínač účtů uměl označit a abychom mohli určit, které podmínky pro vás platí |
| **Způsoby přihlášení, které jste si nechali,** když jste je naposledy vybírali v „Sign out everywhere else“ — id, které vašemu účtu dal Google nebo Apple, a od kdy to platí | aby váš účet mohly otevřít jen ony |
| **Kanál u zvonku** — omezený seznam nedávného spropitného a žádostí o písničky, které dorazily, když neběžel žádný set | abyste dohnali, co vám uteklo |

A teď to podstatné, natvrdo: **bez účtu a jen se Stripem se jméno a vzkaz fanouška nikdy
nedostanou na náš server. S účtem se ukládají na servery Googlu pod umělcovo uid, jako součást
umělcovy vlastní synchronizované historie**, a — jak vysvětlují další sekce — **teď je tam
většinou zapisuje náš server.** Žádný jiný účet je nepřečte a nic se z nich nedovozuje. Jako
provozovatel máme k databázi technický přístup a používáme ho jen k provozu, zabezpečení a
opravám služby. Jména a vzkazy se odstraňují po **24 měsících**; částky zůstávají tak dlouho
jako kapela.

Odhlášením se zařízení vrátí do lokálního režimu. Data účtu to nesmaže — viz *Mazání věcí*
níže.

#### Váš klíč ke Stripe, když se přihlásíte

**Klíč, který připojíte v aktuální verzi aplikace, zůstává na vašich zařízeních.** Aplikace ho
uloží na zařízení, na kterém ho vložíte, a používá ho jen ke komunikaci se Stripe. Náš server
ho nemůže přečíst ani použít. Klíč prochází naším serverem jen tehdy, když ho přesouváte na
jiné zařízení, a tehdy je zašifrovaný a my ho nemůžeme otevřít. To platí s účtem, jako host i
bez účtu.

- **V nainstalované aplikaci** je klíč v klíčence zařízení.
- **V prohlížeči je teď ve vlastním úložišti daného prohlížeče i klíč přihlášeného umělce.** To
  je slabší ochrana než klíčenka: škodlivý skript na naší stránce by ho mohl přečíst.
  Prohlížečovou verzi používejte jen na zařízení, kterému důvěřujete, a kde to jde, dejte
  přednost nainstalované aplikaci.
- **Jiné zařízení dostane klíč, jen když ho tam sami dáte,** vložením nebo přesunem, viz níže.
  Zařízení bez klíče dál vede sety a ukazuje vaše spropitné.
- **Sdílené zařízení podniku klíč nikdy nedostane.**

#### Co uchováváme místo klíče

Pokud jste přihlášení přes Apple nebo Google, aplikace nastaví na vašem účtu Stripe
**webhook**, aby se spropitné kartou dostalo na všechna vaše zařízení. Je to adresa na našem
serveru, na kterou Stripe hlásí platby. Pro každou kapelu uchováváme:

- **podpisové tajemství** webhooku. Dokazuje, že hlášení opravdu pochází od Stripe. Nedává
  žádný přístup k vašemu účtu Stripe. Ukládáme ho zašifrované (klíčem AES-256 zvlášť pro každé
  tajemství, který je sám obalený přes Google Cloud KMS);
- **id** vašeho účtu, kapely, webhooku a webhooku, který nahradil, a zda je v testovacím, nebo
  ostrém režimu;
- id vašeho **odkazu na spropitné** a vašich **odkazů pro žádosti o písničky**, včetně
  dřívějších, s názvy písniček, abychom spropitné poznali;
- náhodnou **značku**, která ukazuje, které z vašich kapel sdílejí jeden účet Stripe, aby se
  platba z platebního terminálu započítala jednou;
- **kdy** jste Stripe připojili, kdy se nám Stripe poprvé ozval a jak daleko jsme se dostali
  při vypisování vašeho staršího spropitného.

Tento záznam nepřečte žádný účet, ani ten váš. Části, které vaše aplikace potřebuje, jsou v
tabulce výše. Záznam zmizí, když odpojíte Stripe, odstraníte kapelu nebo smažete účet.

**Účet hosta nemá žádný webhook, a jakmile je klíč hosta jen na jeho zařízení, žádný takový
záznam pro něj neuchováváme.** Spropitné kartou dorazí jen tehdy, když je aplikace otevřená na
zařízení, které klíč drží. To zařízení se Stripe ptá samo a spropitné ukládá do účtu hosta.
Totéž platí pro přihlášeného umělce, jehož klíč webhooky nepovoluje, dokud si nevytvoří nový.

#### Co nám Stripe hlásí, i když to není spropitné

Webhook nelze omezit na spropitné. **Stripe nám hlásí každý dokončený checkout a každou
úspěšnou platbu na vašem účtu Stripe,** i ty, které nemají s live.tips nic společného. Takové
hlášení může obsahovat to, co Stripe ví o plátci, například jméno, e-mailovou adresu, částku a
poslední číslice karty.

Náš server každé hlášení přečte, aby poznal, zda jde o spropitné. **Spropitné** je platba přes
některý z vašich odkazů live.tips nebo platba na platebním terminálu. Platby z platebního
terminálu nenesou nic, podle čeho by se dalo odlišit spropitné od prodeje, takže **každá z nich
se počítá jako spropitné**, bez jména. Když aplikace poprvé dohání dřívější spropitné, dívá se
zpět nejvýše na dva dny před tím, než jste kapelu vytvořili, takže se jako spropitné mohou
objevit i prodeje přes platební terminál z doby předtím, než jste připojili Stripe. Pokud přes
platební terminál také něco prodáváte, používejte na to samostatný účet Stripe.

**Ze všeho ostatního neukládáme nic:** žádné jméno, žádnou částku, žádnou kopii hlášení ani
žádný záznam v logu s jeho obsahem.

Během připojování nám Stripe hlásí také změnu vašeho platebního odkazu. Tuto změnu dělá
aplikace, aby připojení otestovala, a hlášení neobsahuje nic o plátci.

#### Přesun klíče na jiné zařízení

Klíč můžete přesunout mezi dvěma zařízeními, která jsou přihlášená k vašemu účtu. Jedno ukáže
kód, druhé ho naskenuje. **Klíč prochází naším serverem zašifrovaný a my ho nemůžeme otevřít:**
to, co ho otevírá, je jen v kódu na obrazovce a k nám se to nikdy nedostane. Dokud přesun
probíhá, držíme také id kapely a zařízení, které o klíč požádalo. Zašifrovaný klíč lze
vyzvednout po dobu pěti minut, a to jen z vašeho účtu. Záznam se smaže, jakmile druhé zařízení
klíč má, jinak přibližně do 15 minut.

#### Klíče ke Stripe, které stále uchováváme

Dřívější verze aplikace přesouvaly klíč přihlášeného umělce nebo hosta na náš server. Pokud
jste Stripe připojili takto, platí do doby, než přejdete na nový klíč, nejdéle však
do 15. ledna 2027, toto:

- **Klíč je stále na našem serveru,** zašifrovaný stejně jako podpisové tajemství. Žádný účet
  ho nepřečte zpět, ani ten váš. Náš server ho dešifrovat může.
- **Používáme ho jen k tomu, abychom se za vás dostali ke Stripe:** k vytváření a změnám vašich
  odkazů na spropitné a odkazů pro žádosti o písničky, ke čtení vašeho spropitného a ke správě
  webhooku tam, kde ho klíč povoluje. Vaše aplikace se k tomu ke Stripe dostává přes náš
  server.
- **Spolu s klíčem uchováváme** id vašeho účtu a kapely a váš odkaz na spropitné a odkazy pro
  žádosti o písničky s názvy písniček. Pokud klíč povoloval webhook, uchováváme také jeho id a
  podpisové tajemství.
- **Když čteme vaše spropitné, narazí náš server i na ostatní platby na vašem účtu Stripe.**
  Nic z nich neukládáme.
- **Náš server už nové klíče nepřijímá.** Dřívější verze aplikace už žádný klíč připojit nemůže.
  Chcete-li připojit Stripe, načtěte stránku znovu nebo aktualizujte aplikaci; nový klíč pak
  zůstane na vašem zařízení.

**Jak to skončí.** Aplikace vás požádá, abyste si ve Stripe vytvořili nový klíč, který pak
zůstane na vašem zařízení. **Poslední den na to je 14. ledna 2027**, stejný den pro všechny.
**Jakmile je váš nový klíč připojený, naši kopii toho starého smažeme.** Starý klíč smažte i
ve Stripe; aplikace vám ukáže, který to je.

**Pokud na nový klíč nepřejdete včas, uložený klíč 15. ledna 2027 smažeme.** Dokud klíč není
smazaný, zůstává zašifrovaný a používáme ho jen tak, jak je popsáno výše. Fanoušci vám mohou
dál platit, ale spropitné kartou už do aplikace nemusí docházet, dokud nepřipojíte nový
klíč. Záznam o odkazech na spropitné dané kapely si ponecháme, bez klíče, aby se vaše odkazy
po vašem návratu stále poznaly.

#### Co přihlášení mění

Řečeno bez příkras: **u přihlášeného účtu stojí v cestě mezi Stripe a vaší historií server
live.tips.** Peněz se pořád nikdy nedotýkáme — spropitné kartou se vytvoří na vašem účtu
Stripe, připíše se na váš zůstatek Stripe a vyplatí se podle vašeho kalendáře Stripe. Co
přihlášení mění, je cesta *dat*, ne cesta *peněz*. Pokud se nepřihlásíte nikdy, nic z toho
neplatí a aplikace pořád komunikuje přímo s `api.stripe.com` a s nikým jiným.

#### Přidání zařízení pomocí QR kódu

Zařízení přidáte tak, že ukážete QR kód ze zařízení, které už je přihlášené. Kód je náhodný,
**jednorázový a vyprší za dvě minuty**, a nové zařízení nedostane nic, dokud na tom starém
neklepnete na *potvrdit*. Dokud je tenhle handshake otevřený, držíme kód, jméno, které si nové
zařízení dalo, a jeho platformu — a záznam se po vypršení smaže. Vyfotografovaný QR kód je bez
vašeho potvrzujícího klepnutí k ničemu. Přidání zařízení mu nikdy nedá váš klíč ke Stripe.

## Žádosti o písničky

Kapela může zapnout **žádosti o písničky**: fanoušci si pak vyberou písničku z umělcova
seznamu a volitelně zaplatí, aby ji posunuli výš ve frontě. Žádost je prostě spropitné,
které navíc nese **to, o kterou písničku šlo** — takže i tady platí totéž jméno a vzkaz,
které fanoušek ke spropitnému může připojit, a ukládá se a uchovává přesně jako každé jiné
spropitné (níže). Veřejná fronta, kterou fanoušek vidí, ukazuje jen **součty za jednotlivé
písničky** — kolik daná písnička vybrala a na kterém místě je — a **nenese žádná jména
fanoušků**. Bez účtu žije celý seznam žádostí o písničky i jeho historie jen na zařízení.

## Push notifikace

Když jste přihlášení, aplikace vám může poslat **push notifikaci** — ale jen když si ji
zapnete, na každém zařízení zvlášť, a teprve poté, co operační systém vašeho zařízení udělí
povolení. Existuje pro jedinou věc: spropitné nebo žádost o písničku, které dorazí, **když
zrovna neběží žádný set**, abyste se dozvěděli o spropitném, které byste jinak minuli.
Spropitné, které přijde, když je vaše pódium živé, neposílá nic — už se na něj stejně
díváte.

Je tu jedna výjimka. Pokud náš server stále uchovává váš klíč ke Stripe, pošleme vám také
**jednu** připomínku, a to před posledním dnem, kdy si můžete vytvořit nový klíč, který
zůstane na vašem zařízení. Přijde na každé zařízení, na kterém jste zapnuli oznámení. K
vašemu účtu si poznamenáme, kdy jsme ji poslali, abyste ji nedostali dvakrát. Tato poznámka
se smaže spolu s vaším účtem.

- Aby se push doručila, potřebuje **Firebase Cloud Messaging (FCM)** od Googlu pro zařízení
  **push token**. Na zařízeních Apple prochází zpráva také přes Apple. Ten token a jazyk
  rozhraní zařízení ukládáme na vlastním záznamu daného zařízení pod vaším účtem a smaže se
  ve chvíli, kdy oznámení vypnete, zařízení odvoláte nebo se odhlásíte. Mrtvé tokeny se
  prořezávají automaticky.
- Samotné oznámení říká, co dorazilo — částku a jméno fanouška nebo název písničky, pokud
  je nechal. Tentýž krátký seznam se uchovává v **kanálu u zvonku** vašeho účtu, omezeném na
  posledních sto položek, abyste si mohli zpětně projít, co přišlo, když jste byli pryč.
- Na webu vyžaduje doručení push malý **service worker** v kořeni webu a messaging SDK od
  Firebase, které si váš prohlížeč poprvé stáhne od Googlu (`gstatic.com`). Web push pak
  nese vlastní push služba vašeho prohlížeče (u Chromu je to ta od Googlu). Dokud si
  oznámení nezapnete, žádný push token u nás uložený není.
- **Účet hosta a zařízení bez účtu žádné push nedostanou**, protože push potřebuje účet,
  kterému můžeme doručovat, a token, který jste se rozhodli dát.

## Kde tohle všechno fyzicky žije

Cloud Firestore, naše Cloud Functions i klíč Cloud KMS, který chrání výše uvedená tajemství,
jsou hostované v **Evropské unii** — databáze v multiregionu Googlu `eur3`, funkce a key ring v
`europe-west1`.

**Firebase Authentication běží ve Spojených státech.** Pokud se přihlásíte, zpracovává se
tam vaše uživatelské id, a pokud nejste host, i vaše e-mailová adresa a jméno. Firebase
Cloud Messaging, které přenáší push notifikace, může zpracovávat údaje kdekoli, kde má
Google svá zařízení. Resend, který přenáší naši poštu, ukládá svá data ve Spojených státech.
Cloudflare a GitHub pracují přes servery po celém světě.

Tato předání se opírají o **Rámec EU–USA pro ochranu osobních údajů (EU–US Data Privacy
Framework)**, pokud je v něm daná firma certifikovaná, a jinak o **standardní smluvní
doložky** Evropské komise v podmínkách zpracování údajů dané firmy. Napište nám, pokud
chcete vědět, kde si je přečíst.

Google vystupuje jako náš zpracovatel podle [podmínek ochrany soukromí a bezpečnosti
Firebase](https://firebase.google.com/support/privacy) a vlastních [zásad ochrany osobních
údajů](https://policies.google.com/privacy). Jako každý velký poskytovatel může Google pro
podporu a bezpečnost zapojit i infrastrukturu mimo EU; to se řídí těmi podmínkami, ne námi.
Push notifikace, jakmile jsou předány Firebase Cloud Messaging a push službě vašeho
prohlížeče nebo telefonu, putují k vašemu zařízení po infrastruktuře těchto firem.

## Stripe

Když fanoušek platí kartou, je na platební stránce **Stripe**, ne na naší. Stripe sbírá a
zpracovává jeho platební údaje jako samostatný správce podle [zásad ochrany osobních údajů
Stripe](https://stripe.com/privacy). Čísla karet nikdy nevidíme.

Platby z platebního terminálu přijaté na témže účtu Stripe aplikace také považuje za
spropitné, takže se tyto platby, bez jména, objeví v umělcově historii.

Jak se vaše spropitné dostane k vám, závisí na režimu:

- **Bez účtu** načítá umělcova aplikace jeho vlastní spropitné ze Stripe pomocí umělcova
  vlastního omezeného klíče — přímo ze zařízení na `api.stripe.com`. **V té cestě není žádný
  server live.tips.**
- **Když je umělec přihlášený přes Apple nebo Google**, hlásí Stripe platby našemu serveru a my
  ukládáme spropitné do umělcovy vlastní historie ve Firestore. Zařízení, které klíč drží, čte
  spropitné ze Stripe také samo, během setu i kvůli doplnění dřívějšího, a posílá ho našemu
  serveru, který každé spropitné uloží jednou. **V tomto režimu v té cestě server live.tips
  stojí** — pro data o spropitném, nikdy pro peníze. Jméno a vzkaz fanouška, pokud je zanechal,
  putují se spropitným do umělcovy vlastní historie a tam končí. U každého spropitného
  uchováváme referenci platby ze Stripe.
- **Jako host**: zařízení čte spropitné přímo ze Stripe a ukládá ho do vlastní historie hosta
  ve Firestore.
- **Dokud stále uchováváme dřívější klíč**, čte aplikace spropitné ze Stripe přes náš server.

## Relé — jen když jsou zapnuté Revolut, MobilePay nebo Monzo

Nastavení jen se Stripe a bez účtu se ho vůbec netýká.

Revolut, MobilePay ani Monzo nenabízejí aplikaci žádný způsob, jak potvrdit, že platba
proběhla, takže se tato spropitná směrují přes malé open-source relé, které provozujeme na
**Firebase** — Cloud Functions a Firestore v `europe-west1`, se stránkou pro spropitné pro
fanoušky na **`tip.live.tips/t/<id>`**. Peněz se nikdy nedotkne. Aby vaše zařízení mohlo
stránku spravovat, vytvoří aplikace ve Firebase Authentication **anonymní uživatelské id**,
bez jména a bez e-mailu. Tady je všechno, co zpracovává.

### Co ukládá umělec

Vytvořením stránky pro spropitné se uloží umělcovo **zobrazované jméno, jeho veřejný
vzkaz, jeho měna, platební identifikátory, které se rozhodl zveřejnit** (jeho platební
odkaz Stripe, uživatelské jméno Revolut, MobilePay Box ID, uživatelské jméno Monzo), a
pokud jsou zapnuté žádosti o písničky, **jeho veřejný seznam písniček a ceny za jednotlivé
písničky**. To všechno jsou informace, které umělec fanouškům tak jako tak záměrně
zveřejňuje.

- **Uchování: stránka pro spropitné, za kterou nestojí žádný účet, se automaticky maže po
  90 dnech nečinnosti.** Stránka pro spropitné, která patří přihlášenému účtu, žije tak
  dlouho jako kapela, ke které patří.
- Umělec ji může kdykoli **okamžitě** smazat z aplikace.
- Nesbírá se tu žádná e-mailová adresa, žádné heslo, žádné občanské jméno, žádné bankovní
  údaje.
- Tajný kód stránky se ukládá **jen jako hash**. Kdybyste se nás na něj zeptali, nedokázali
  bychom vám ho říct; umíme ho jen ověřit.

### Co posílá fanoušek

Formulář pro spropitné se ptá na **částku** a volitelně na **jméno** a **vzkaz** — a u
žádosti o písničku na to, o kterou písničku jde. To je celý formulář. Žádný e-mail, žádné
telefonní číslo, žádný účet. Spropitné můžete poslat bez jména i bez vzkazu; když je
vynecháte, nic se nestane. Obojí se může zobrazit na obrazovce před publikem, takže prosíme,
nepište nic citlivého o sobě ani o nikom jiném.

Kam ten text napsaný fanouškem putuje a na jak dlouho, závisí na tom, jestli je umělec
přihlášený:

- **Pokud za stránkou pro spropitné nestojí žádný účet**, zapíše se spropitné do
  **doručovací fronty** — jediného dokumentu, který existuje proto, aby byl předán na
  umělcovu obrazovku. Když obrazovka spropitné zobrazí, **umělcovo zařízení ten dokument
  smaže.** To smazání *je* to potvrzení. Pokud je umělcova obrazovka offline — zamčený
  telefon, žádný signál — spropitné **čeká v té frontě přibližně jednu hodinu**, aby se
  prostě neztratilo, a přejde ve chvíli, kdy se obrazovka znovu připojí. Pokud se nikdo
  nepřipojí, je **smazáno, aniž by ho kdo viděl**, vymetené podle rozvrhu. U umělce bez účtu
  je **ta fronta jediné místo, kde se text napsaný fanouškem ukládá na našem serveru, a
  vymaže se přibližně do 70 minut.**
  Je tu jedna výjimka: pokud umělec stránku během této doby přesune do účtu, čekající
  spropitné se přesune do historie toho účtu. Jména a vzkazy se tam odstraňují po 24 měsících.
  Abychom poznali dvojí klepnutí, uchováváme také
  jednosměrný otisk spropitného, dokud nepřijde další spropitné nebo dokud se stránka
  nesmaže.
- **Pokud stránka pro spropitné patří přihlášenému účtu**, žádná fronta není. Náš server
  zapíše spropitné **rovnou do umělcovy vlastní historie** pod jeho uid — do dnešního
  vystoupení, pokud běží set, nebo do vlastního archivu kapely, pokud neběží. Tam zůstává
  **tak dlouho jako kapela**, s jedinou výjimkou: **vaše jméno a vzkaz se odstraní po 24
  měsících**. Do téže historie se ukládá i spropitné kartou. Umělcův poskytovatel platebních
  služeb si vede vlastní záznamy.
- Vaše jméno a vzkaz se také vkládají do **poznámky k platbě**, která se otevře v
  Revolutu, MobilePay nebo Monzu — tak umělec pozná, kdo poslal spropitné. Tyto firmy je
  pak zpracovávají podle vlastních zásad ochrany osobních údajů.
- Relé neuchovává **žádnou účetní knihu spropitného napříč umělci**. Nemůže vám, nám ani
  nikomu jinému ukázat seznam toho, kdo komu napříč umělci poslal spropitné.

### IP adresy a ochrana před zneužitím

Otevřený formulář, do kterého může kdokoli odesílat, potřebuje nějakou ochranu před boty,
takže:

- Vaše IP adresa se odesílá do **Cloudflare Turnstile** — kontroly proti botům, která běží
  na stránce pro spropitné —, aby se ověřilo, že nejste bot. Turnstile je produkt
  Cloudflare a používá se místo CAPTCHA, která by vás profilovala. Samotné relé běží na
  Firebase. Viz
  [zásady ochrany osobních údajů Cloudflare](https://www.cloudflare.com/privacypolicy/).
- Vaše IP se používá i k **omezování četnosti požadavků** — odeslání spropitného, vytvoření
  stránky pro spropitné, uplatnění kódu pro přidání zařízení. K tomu si ukládáme **solený
  kryptografický hash IP adresy**, nikdy samotnou IP, zhruba na **tři hodiny**, a pak se
  smaže. Sůl je serverové tajemství: bez ní kód raději neuloží vůbec nic, než aby uchovával
  hash, který by šlo zpětně rozluštit.
- **Provozní logy Googlu** zaznamenávají technické podrobnosti požadavků na relé — URL,
  časování, stav — po omezenou dobu. Náš kód nezaznamenává žádná jména, žádné vzkazy, žádná
  tajemství a žádné hlavičky; několik záznamů obsahuje interní id účtu nebo zařízení. Google
  vystupuje jako náš zpracovatel.

### Počítadla

Relé počítá, **kolik spropitných** daná stránka pro spropitné přeposlala, abychom mohli
odhalit zneužití a věděli, jestli se to vůbec používá. Je to číslo. Neobsahuje žádná data
o fanoušcích.

## Kdo co zpracovává

| Kdo | Co dostane | Proč |
| --- | --- | --- |
| **Google (Firebase)** | Účty, synchronizovaná data přihlášeného umělce, zašifrované podpisové tajemství, klíč ke Stripe, který stále uchováváme (zašifrovaný), klíč na cestě mezi dvěma zařízeními (zašifrovaný, a my ho nemůžeme otevřít), hlášení, která nám Stripe posílá, relé, push tokeny a doručování, serverové logy | Volitelný účet, volitelné relé a push notifikace |
| **Google Cloud KMS** | Klíče, které obalují podpisové tajemství nebo klíč ke Stripe, který stále uchováváme (nikdy samotné tajemství v čitelné podobě) | Aby byly v klidu nečitelné |
| **Apple** | Vaše přihlášení, pokud používáte přihlášení přes Apple, a push notifikace na zařízeních Apple | Přihlášení a push |
| **Služby směnných kurzů** (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`) | IP adresu zařízení, které se ptá na kurzy pro daný den | Zobrazení částek v jedné měně |
| **Stripe** | Platební údaje fanouška, jako samostatný správce; požadavky, které aplikace posílá s umělcovým klíčem, přímo ze zařízení; a dokud stále uchováváme dřívější klíč, požadavky, které s ním posílá náš server | Spropitné kartou |
| **Cloudflare** | IP adresu a user-agent každého, kdo si načte tento web; statistiky návštěvnosti popsané výše; a IP adresu fanouška, kvůli kontrole Turnstile na stránce pro spropitné. A naše DNS. | Doručování a ochrana webu, počítání návštěv, držení botů dál od formuláře pro spropitné |
| **Resend** | E-mailovou adresu, jméno a text zprávy, kterou posíláme přihlášenému uživateli | Odesílání e-mailů z live.tips |
| **GitHub** | IP adresu a user-agent každého, kdo si načte tento web | Hosting webu |
| **Push služba vašeho prohlížeče / telefonu** (např. ta od Googlu u Chromu) | Push token a obsah oznámení, pokud jste zapnuli oznámení | Doručování push notifikací |
| **Revolut / MobilePay / Monzo** | Cokoli fanoušek udělá v jejich vlastní aplikaci, včetně poznámky k platbě | Tyto platební metody |

Nikomu nic neprodáváme a na tom seznamu nikdo další není.

## Právní základ, kdybyste ho potřebovali (GDPR)

- Provozování účtu, o který jste požádali, synchronizace vašich vlastních dat na vaše vlastní
  zařízení, připojení vašeho účtu Stripe, předávání zašifrovaného klíče mezi vašimi zařízeními,
  uchovávání dřívějšího klíče ke Stripe, dokud nepřejdete na nový, provozování relé pro umělce,
  který si ho zapnul, a odeslání push, kterou jste si zapnuli: **plnění smlouvy** s umělcem,
  čl. 6 odst. 1 písm. b).
- U spropitného fanoušků a u ostatních plateb, které vidíme na umělcově účtu Stripe, rozhoduje
  umělec a my jednáme pro umělce. Právní základ je proto umělcův: obvykle **oprávněný zájem**,
  čl. 6 odst. 1 písm. f), na tom, aby viděl a evidoval spropitné, které dostává, a aby ho našel
  mezi svými platbami. Jméno a vzkaz jsou nepovinné a můžete vznést námitku. Z plateb, které
  nejsou spropitné, neukládáme nic.
- Omezování četnosti požadavků, Turnstile, kvóty podle hashované IP a odvolávání zařízení:
  **oprávněný zájem**, čl. 6 odst. 1 písm. f), na tom, aby bezplatnou, otevřenou službu
  nezničili boti a podvodníci, a na tom, aby účty umělců zůstaly bezpečné.
- Serverové logy: **oprávněný zájem** na provozu a zabezpečení služby.
- Statistiky návštěvnosti a občasné e-maily o službě samotné: **oprávněný zájem** na tom
  vědět, jestli se projekt používá, a dávat jeho uživatelům vědět o tom, co se jich týká.
  Proti obojímu můžete kdykoli vznést námitku.

Nemáte povinnost nám jakékoli údaje poskytnout. Bez účtu zkrátka nemůžeme nabídnout
synchronizaci a bez klíče ke Stripe na některém z vašich zařízení nemůže aplikace připojit
spropitné kartou. Nečiníme o vás automatizovaná rozhodnutí, která mají právní nebo obdobně
významné účinky.

## Mazání věcí

Na tomhle záleží víc než na jakémkoli slibu, který bychom o tom mohli dát, takže tady je
přesně to, co dnes existuje.

- **Váš klíč ke Stripe**: odhlášení ho z daného zařízení smaže. Odpojení Stripe v aplikaci ho
  smaže ze zařízení, na kterém to uděláte; vaše ostatní zařízení si svou kopii ponechají, dokud
  ji tam neodstraníte nebo se neodhlásíte. Všude ho ukončí jen smazání klíče ve Stripe.
- **Webhook**: když odpojíte Stripe, odstraníte kapelu nebo smažete účet na zařízení, které
  klíč drží, aplikace webhook z vašeho účtu Stripe odstraní. Dokud stále uchováváme dřívější
  klíč, udělá to místo ní náš server. Bez klíče to nemůže udělat ani aplikace, ani server a
  aplikace vám řekne, co ve Stripe zbývá, abyste to smazali. Svou stranu smažeme tak či tak a
  odmítneme cokoli, co Stripe ještě pošle.
- **Bez účtu**: odstraňte v aplikaci své profily a pak ji odinstalujte. Pokud jste měli
  stránku pro spropitné, smažte nejdřív ji; jinak se smaže po 90 dnech nečinnosti.
- **Kapela**: odstraněním kapely v aplikaci se smažou její cloudová data — její nastavení, její
  podpisové tajemství, klíč ke Stripe, který stále uchováváme, její vystoupení, její historie
  spropitného, její stránka pro spropitné a její položky v kanálu u zvonku — spolu s kopií na
  zařízení. Dokončí se to krátce poté, co ji odstraníte.
- **Stránka pro spropitné**: smažte ji nebo ji vygenerujte znovu v aplikaci a je z relé
  okamžitě smetená, včetně jakýchkoli čekajících spropitných.
- **Push notifikace**: vypněte je na zařízení a jeho push token se smaže. Kanál u zvonku se
  vymaže spolu s kapelou nebo účtem.
- **Zařízení**: Nastavení → Zabezpečení vypisuje vaše zařízení. Můžete některé odvolat nebo se
  odhlásit všude jinde. Odhlášení všude jinde ukončí ostatní relace; jednotlivé odvolané
  zařízení se odhlásí, až bude příště online, a tehdy se smaže i jeho klíč ke Stripe. Ukradené
  zařízení si může klíč ponechat, takže ten klíč smažte i ve Stripe.
- **Celý váš účet**: aplikace ho smaže v nastavení přihlášení vašeho účtu, spolu s každou
  kapelou, stránkou pro spropitné, historií a zařízením pod ním, podpisovými tajemstvími a
  každým klíčem ke Stripe, který stále uchováváme. Vaše ostatní zařízení potom účet sama opustí
  a smažou jeho klíče ke Stripe: zařízení s otevřenou aplikací krátce poté, zařízení se
  zavřenou aplikací nebo offline tehdy, až na něm aplikaci příště otevřete s připojením. Pokud
  se do aplikace nemůžete dostat, napište na **[contact@live.tips](mailto:contact@live.tips)**
  a my to uděláme ručně.
- **Co na čas zůstává**: technické záznamy potřebné k dokončení smazání, k tomu, aby vaše
  ostatní zařízení nezapisovala do smazaného účtu, a k ignorování opakovaných zpráv od Stripe,
  po dobu několika dní, a případné zálohy databáze, dokud nevyprší. Produkty, ceny, odkazy pro
  žádosti o písničky a platby na umělcově vlastním účtu Stripe patří umělci a zůstávají tam;
  umělec může odkazy ve Stripe vypnout.
- **Nepoužívané účty**: účet nemažeme automaticky proto, že se nepoužívá. Smažte ho sami,
  nebo nás o to požádejte.

## Když se něco pokazí

Pokud dojde k vyzrazení osobních údajů, které uchováváme, způsobem, který ohrožuje lidi,
ohlásíme to finskému úřadu pro ochranu osobních údajů do 72 hodin od chvíle, kdy se o tom
dozvíme, a bez zbytečného odkladu to sdělíme dotčeným lidem a umělcům.

## Vaše práva

Můžete nás požádat, abychom:

- vám dali **kopii** toho, co o vás uchováváme, nebo to **opravili**;
- to **smazali**;
- **omezili** používání těchto údajů po dobu, kdy se řeší sporná otázka;
- vám předali údaje, které jste nám poskytli, v běžném formátu, abyste je mohli **přenést
  jinam**;
- přestali tam, kde se opíráme o oprávněný zájem: máte **právo vznést námitku**.

Pište na **[contact@live.tips](mailto:contact@live.tips)**. Je to zdarma a odpovídáme **do
jednoho měsíce**. Můžeme požádat o něco, co ukáže, že údaje jsou vaše.

Stížnost můžete podat také u úřadu pro ochranu osobních údajů tam, kde žijete. Ve Finsku je
to **Úřad zmocněnce pro ochranu údajů**, [tietosuoja.fi](https://tietosuoja.fi/en/), P.O.
Box 800, 00531 Helsinki, tietosuoja@om.fi.

V praxi je většina z toho už teď ve vašich rukou: umělec může stránku pro spropitné nebo
kapelu kdykoli smazat z aplikace, nedoručené spropitné od fanoušků na stránce bez účtu se
vymaže přibližně do hodiny,
pokud se stránka předtím nepřesune do účtu, a pokud používáte jen Stripe a nikdy se nepřihlásíte, vaše
spropitné jsme nikdy vůbec neměli.

## Děti

live.tips není určen dětem. Stránka pro spropitné je otevřená komukoli, takže pokud na ní
dítě zanechalo jméno nebo vzkaz, napište nám a my je pomůžeme odstranit.

## Změny

Tuto stránku budeme aktualizovat, jak se bude měnit software. Pokud je pro vás změna důležitá,
aplikace vám o ní řekne, když ji otevřete, a to pokud možno dříve, než změna začne platit.
Jednotlivé e-maily o tom neposíláme, ledaže to vyžaduje zákon. Protože je celý projekt open
source, **každá minulá verze těchto zásad je ve veřejné historii gitu** — můžete si přesně
porovnat, co se změnilo a kdy.

## Jazyk

Tyto zásady vydáváme ve všech jazycích, které web podporuje, pro vaše pohodlí. Pokud se
překlad a anglická verze rozcházejí, **originálem je anglická verze**, ale tento rozdíl se
nikdy nepoužije k omezení vašich práv.
