---
title: Smlouva o zpracování osobních údajů
description: Když fanoušek zanechá umělci jméno nebo vzkaz, o tom, proč, rozhoduje umělec a live.tips tyto údaje zpracovává pro něj. Tato smlouva stanoví, co s nimi smíme a nesmíme dělat, jak to vyžaduje článek 28 GDPR.
updated: 2026-12-30
updated_label: Naposledy aktualizováno 30. prosince 2026
---

Tato smlouva je součástí [Podmínek použití](/cs/terms/). Platí mezi **vámi, umělcem**
(správcem), a **Nikitou Rabykinem**, provozovatelem live.tips (zpracovatelem), vždy, když
osobní údaje vašich fanoušků procházejí serverem live.tips. V této smlouvě „vaši fanoušci“
znamenají i ostatní lidi, kteří platí přes váš účet Stripe. Přijímáte ji spolu s podmínkami,
způsoby, které podmínky popisují. Pokud používáte jen Stripe a žádný účet, naším serverem nic
neprochází a tato smlouva nemá co upravovat.

## Co pro vás zpracováváme

| | |
| --- | --- |
| **Účel** | Zobrazovat spropitné a žádosti o písničky na vaší obrazovce, upozorňovat vás a vést historii vašeho spropitného |
| **Co s nimi děláme** | Přijímáme, ukládáme, zobrazujeme, posíláme na vaše zařízení, mažeme |
| **Čí údaje** | Vašich fanoušků a ostatních lidí, kteří platí přes váš účet Stripe |
| **Které údaje** | Jméno nebo přezdívka, vzkaz, částka, měna, čas, platební metoda, reference platby ze Stripe, požadovaná písnička |
| **Platby, které nejsou spropitné** | Pokud se přihlásíte přes Apple nebo Google a připojíte Stripe v aktuální verzi aplikace, Stripe nám hlásí každý dokončený checkout a každou úspěšnou platbu na vašem účtu spolu s tím, co ví o plátci. Dokud stále uchováváme klíč ke Stripe z dřívější verze aplikace, naráží na tyto platby i náš server, když čte vaše spropitné, a pokud ten klíč umožňoval webhook, hlásí nám je také Stripe. Čteme je jen proto, abychom našli vaše spropitné, a z ostatních neukládáme nic. Každá platba z platebního terminálu se počítá jako spropitné |
| **Jak dlouho** | Dokud službu používáte. Jména a vzkazy se odstraňují po 24 měsících. Na stránce pro spropitné bez účtu se nedoručené spropitné vymaže přibližně do 70 minut, pokud se stránka předtím nepřesune do účtu |

Fanoušků se na citlivé údaje neptáme. Fanoušek přesto může do vzkazu něco citlivého napsat,
takže ho k tomu nevybízejte.

## Za co odpovídáte vy

Zajišťujete, že tyto údaje smíte shromažďovat a že o tom vaši fanoušci vědí. To podstatné jim
za vás sděluje stránka pro spropitné. Lidé, kteří vám platí za něco jiného, tuto stránku
nevidí, takže je informujete sami. Platební stránka Stripe se zobrazuje pod vaším vlastním
účtem Stripe. Na dotazy fanoušků k jejich údajům odpovídáte vy a my vám pomáháme.

## K čemu se zavazujeme my

1. **Vaše pokyny.** Tyto údaje zpracováváme jen proto, abychom poskytovali službu tak, jak ji
   popisují podmínky, Zásady ochrany osobních údajů a vaše nastavení v aplikaci, a podle vašich
   dalších doložených pokynů, a to i když údaje odcházejí mimo EU. Pokud zákon vyžaduje něco
   jiného, nejdřív vám to sdělíme, ledaže to tento zákon zakazuje. Pokud se domníváme, že pokyn
   porušuje předpisy o ochraně osobních údajů, řekneme vám to.
2. **Mlčenlivost.** Každý, kdo má k údajům přístup, je vázán povinností zachovat jejich
   důvěrnost. Dnes je to jeden člověk, provozovatel.
3. **Zabezpečení.** Údaje jsou šifrované při přenosu i v klidu. Účty jsou oddělené přístupovými
   pravidly. Klíč ke Stripe, který připojíte v aktuální verzi aplikace, zůstává na vašich
   zařízeních a náš server ho nemůže přečíst. Podpisová tajemství vašich webhooků a klíče ke
   Stripe z dřívějších verzí aplikace, které stále uchováváme, jsou šifrované podruhé klíčem
   uloženým v Google Cloud KMS. Kód je veřejný.
4. **Práva vašich fanoušků.** Pomáháme vám odpovídat na žádosti o zobrazení, opravu, smazání,
   omezení nebo přenesení údajů nebo o ukončení jejich používání.
5. **Bezpečnostní incidenty.** Pokud se dozvíme o porušení zabezpečení, které se týká údajů
   vašich fanoušků, sdělíme vám to bez zbytečného odkladu, spolu s tím, co víme. Pomáháme také s
   vašimi povinnostmi v oblasti zabezpečení, ohlašování porušení, posouzení vlivu a konzultací s
   dozorovým úřadem, nakolik to naše role umožňuje.
6. **Smazání.** Když smažete kapelu nebo svůj účet, smažeme jejich údaje. Pokud chcete nejdřív
   kopii, požádejte nás o ni před smazáním. Zálohy vyprší podle vlastního harmonogramu.
7. **Doložení.** Poskytneme vám informace, které potřebujete k ověření, že tuto smlouvu
   dodržujeme. Na prvním místě je dokumentace a zdrojový kód. Pokud to nestačí, můžete provést
   audit na dálku, sami nebo prostřednictvím auditora, kterého určíte, jednou ročně, s oznámením
   30 dní předem a na vlastní náklady. Po porušení zabezpečení nebo na žádost orgánu veřejné
   moci tato omezení neplatí.

## Další firmy, které využíváme

Dáváte nám obecné povolení zapojit další zpracovatele. Údaje vašich fanoušků dnes zpracovávají:

| Firma | K čemu | Kde |
| --- | --- | --- |
| **Google** (Firebase, Google Cloud) | Databáze, serverové funkce, šifrovací klíče, push notifikace | EU; push notifikace po celém světě |
| **Cloudflare** | Kontrola proti botům na stránce pro spropitné | Po celém světě |

Každá z nich je vázána podmínkami ochrany údajů, které poskytují stejnou úroveň ochrany, a my
vám za to, co dělají, nadále odpovídáme. Předávání mimo EU se opírá o Rámec EU–USA pro ochranu
osobních údajů (EU–US Data Privacy Framework) nebo o standardní smluvní doložky.

Novou firmu nebo náhradu firmy oznamujeme na této stránce a v aplikaci **alespoň 14 dní
předtím**, než začne pracovat. Pokud máte námitky, sdělte nám je, nebo
do té doby přestaňte hostovanou službu používat a smažte svá data.

Stripe, Revolut, MobilePay, Monzo a firmy, které provozují váš telefon nebo prohlížeč, jednají
podle vlastních podmínek, ne pro nás.

## Zbytek

Tato smlouva trvá, dokud uchováváme údaje vašich fanoušků. Vztahují se na ni části [Podmínek
použití](/cs/terms/) o odpovědnosti a rozhodném právu. Ty neomezují ničí práva podle předpisů o
ochraně osobních údajů. Pokud se tato smlouva a podmínky v otázce osobních údajů rozcházejí, má
přednost tato smlouva.

Dotazy: **[contact@live.tips](mailto:contact@live.tips)**.
