---
title: Polityka prywatności
description: live.tips nie ustawia własnych plików cookie, nie ma reklam ani śledzenia między stronami, a jedynie podstawowe statystyki odwiedzin bez plików cookie, i działa całkowicie bez konta. Jeśli zdecydujesz się zalogować, oto dokładnie co jest przechowywane, gdzie, przez kogo i jak długo.
updated: 2026-12-23
updated_label: Ostatnia aktualizacja 23 grudnia 2026
---

live.tips to otwartoźródłowy słoik na napiwki dla artystów. Prowadzi go **Nikita Rabykin**,
niezależny programista z Finlandii, a nie firma. Jeśli cokolwiek poniżej ma dla Ciebie
znaczenie, napisz na **[contact@live.tips](mailto:contact@live.tips)** — pod tym adresem
odbiera człowiek.

Ta polityka jest szczera także w nudnych miejscach. Wolimy powiedzieć „przechowujemy Twoje
imię tak długo, jak długo trzymasz zespół" niż twierdzić, że nie przechowujemy nic, i się
mylić.

## W skrócie

- **Konto jest opcjonalne.** Aplikacja działa całkowicie bez konta i tak jest nadal
  domyślnie. Jeśli chcesz mieć swoje zespoły i swoją historię na drugim urządzeniu, możesz
  się zalogować — i wtedy część tego jest przechowywana na serwerze, i więcej niż wcześniej.
  Co jest czym, opisujemy niżej.
- **Nie ustawiamy plików cookie.** Cloudflare, które chroni stronę, może ustawić ściśle
  niezbędny plik cookie związany z bezpieczeństwem. Własne strony płatności Stripe używają
  plików cookie Stripe.
- **Podstawowe statystyki odwiedzin i nic więcej.** Korzystamy z Cloudflare Web Analytics,
  żeby widzieć, ile mniej więcej osób nas odwiedza. Nie ustawia plików cookie i nie śledzi
  Cię na innych stronach. Reklam nie ma.
- **Jeśli się zalogujesz, możemy zobaczyć Twój adres e-mail.** Przy logowaniu przez Apple
  możesz go ukryć. Używamy go tylko po to, żeby pisać do Ciebie o samej usłudze, nigdy w
  celach marketingowych.
- **Nigdy nie dotykamy Twoich pieniędzy.** Napiwki trafiają prosto od fana na własne konto
  artysty w Stripe, Revolut, MobilePay lub Monzo. Nigdy nie ma żadnego salda live.tips.
- **Bez konta i tylko ze Stripe Twój klucz i Twoje napiwki nigdy nie trafiają na serwer
  live.tips.** Jeśli się zalogujesz, to się zmienia: Twój klucz Stripe przenosi się na nasz
  serwer, a Twoje napiwki przechodzą przez nas, żebyśmy mogli umieścić je na Twoich
  pozostałych urządzeniach. To uczciwa cena zalogowania się i jest w całości opisana niżej.
- **Powiadomienia push są nowe, opcjonalne i tylko dla zalogowanych kont.** Nic nie jest
  wysyłane do urządzenia, które nigdy ich nie włączyło, a do urządzenia bez konta nie jest
  wysyłane w ogóle żadne.
- Serwery, które prowadzimy, działają na Firebase od Google. Istnieją, gdy artysta włączy
  Revolut, MobilePay lub Monzo — albo gdy się zaloguje. Samo logowanie (Firebase
  Authentication) jest przetwarzane w **Stanach Zjednoczonych**.

## Kto za co odpowiada

- **My jesteśmy administratorem** (tym, kto decyduje, po co i jak używa się danych) w
  zakresie kont i urządzeń, bezpieczeństwa i ochrony przed nadużyciami, statystyk odwiedzin
  oraz e-maili o usłudze.
- **Artysta jest administratorem danych o napiwkach swoich fanów**: imion, wiadomości, kwot i
  próśb o piosenki. Przetwarzamy je dla artysty, jako jego podmiot przetwarzający, na
  podstawie naszej [Umowy powierzenia przetwarzania danych](/pl/dpa/). Jeśli jesteś fanem,
  możesz zwrócić się do artysty albo do nas; to, co dotyczy artysty, przekazujemy jemu i
  pomagamy mu odpowiedzieć.

## Ta strona

Strona jest statyczna i hostowana na **GitHub Pages**. Jako host GitHub otrzymuje adres IP
i user-agent przeglądarki każdego, kto wczytuje stronę — to zwykłe logowanie serwera WWW,
dzieje się zanim uruchomi się jakikolwiek nasz kod i nie możemy tego wyłączyć. GitHub
przetwarza te dane na podstawie własnego
[oświadczenia o prywatności](https://docs.github.com/en/site-policy/privacy-policies/github-privacy-statement).
Nie czytamy tych logów, a GitHub nam ich nie pokazuje.

Strona jest dostarczana przez **Cloudflare**, które w związku z tym również widzi adres IP i
user-agent przeglądarki przy każdym żądaniu oraz odfiltrowuje złośliwy ruch. Żeby odróżnić
ludzi od botów, Cloudflare może uruchomić w Twojej przeglądarce niewielki test i ustawić
**ściśle niezbędny plik cookie związany z bezpieczeństwem** (na przykład `cf_clearance` lub
`__cf_bm`). Nie możemy odczytać z niego niczego o Tobie.

Poza własnymi skryptami Cloudflare, które służą bezpieczeństwu i szybkości, te strony
wczytują **z zewnątrz tylko jedną rzecz**: niewielki skrypt Cloudflare Web Analytics opisany
niżej. Czcionki, ikony i obrazy są serwowane z samego live.tips. Nie ma tu Google Analytics,
menedżera tagów, piksela reklamowego ani osadzonego widżetu.

### Statystyki odwiedzin

Korzystamy z **Cloudflare Web Analytics**, bo chcemy wiedzieć, czy ktokolwiek w ogóle używa
tego projektu. Działa na tej stronie i w **przeglądarkowej wersji** aplikacji, która jest
serwowana spod tego samego adresu. Pokazuje nam, w postaci zbiorczych liczb: ile było
odwiedzin, które strony otwierano, z jakiej strony ktoś przyszedł, kraj, rodzaj
przeglądarki, systemu i urządzenia oraz jak szybko wczytywały się strony. Na stronach
napiwków, które fani otwierają pod adresem `tip.live.tips`, tego skryptu nie ma.

Nie ustawia plików cookie, niczego nie zapisuje w Twojej przeglądarce i nie śledzi Cię na
innych stronach. Nie łączymy tych statystyk z Twoim kontem i nigdy nie obejmują one Twoich
napiwków, Twojego klucza Stripe ani niczego, co wpisujesz. Jeśli wolisz nie być liczony,
wystarczy bloker treści, który blokuje `cloudflareinsights.com`, a wszystko inne będzie
działać dalej.

Te strony internetowe przechowują **dwie wartości w `localStorage` Twojej przeglądarki** —
obie ustawione przez Ciebie, obie możliwe do odczytania wyłącznie spod tego adresu i żadna z
nich nigdy nigdzie nie jest wysyłana (przeglądarkowa wersja aplikacji przechowuje więcej;
patrz *Tryb pierwszy*):

| Klucz | Co zapamiętuje |
| --- | --- |
| `lt-landing-theme` | czy wybrałeś kolory jasne, ciemne czy automatyczne |
| `lt-langbar-dismissed` | że zamknąłeś baner „dostępne również w Twoim języku” |

Wyczyszczenie pamięci przeglądarki je usuwa. Nie są plikami cookie, nie są nikomu
udostępniane i nikogo nie identyfikują.

## Aplikacja ma dwa tryby i to właśnie ta różnica jest całą historią

Wszystko poniżej zależy od jednego pytania: **czy się zalogowałeś?**

### Tryb pierwszy — bez konta. Nadal domyślny, nadal niezmieniony.

Aplikacja działa **na własnym urządzeniu artysty** i wszystko, co wie, mieszka właśnie tam:

- **Ograniczony klucz Stripe** jest przechowywany w pęku kluczy urządzenia (Keychain w
  iOS/macOS, Keystore w Androidzie) i jest wysyłany wyłącznie do `api.stripe.com`. **W wersji
  przeglądarkowej nie ma pęku kluczy:** klucz jest przechowywany we własnej pamięci tej
  przeglądarki, a to słabsza ochrona. Używaj wersji przeglądarkowej tylko na urządzeniu,
  któremu ufasz, a tam, gdzie możesz, wybieraj zainstalowaną aplikację.
- **Historia napiwków, historia sesji, cel, lista próśb o piosenki i ustawienia aplikacji**
  są przechowywane w lokalnej pamięci urządzenia. Obejmuje to imiona i wiadomości, które
  fani dołączają do swoich napiwków.
- **Usuń swoje profile w aplikacji, zanim ją odinstalujesz.** Na urządzeniach Apple klucz
  może pozostać w pęku kluczy po odinstalowaniu, a na Androidzie Twoja własna kopia zapasowa
  Google może obejmować dane aplikacji. Możesz też w każdej chwili unieważnić klucz w Stripe.
  Po naszej stronie nie ma kopii zapasowej w chmurze.

**Jeśli używasz tylko Stripe, nigdy nic z tego nie otrzymujemy.** Jeśli włączysz Revolut,
MobilePay lub Monzo, na naszym serwerze powstaje strona napiwków, patrz *Przekaźnik*. Sama
aplikacja nie zawiera żadnego SDK analitycznego, raportowania awarii ani kodu reklamowego —
żadnych, nawet wyłączonych. Jedyny dodatek dotyczy **przeglądarkowej wersji**: strona, która
wczytuje aplikację, zawiera statystyki odwiedzin opisane w części *Ta strona*. (Powiadomienia
push istnieją, ale to funkcja dla zalogowanych i są wyłączone, dopóki ich nie włączysz —
patrz *Tryb drugi*. Do urządzenia bez konta nie jest wysyłane żadne.)

Trzy doprecyzowania, żeby pozostało to dokładnie prawdą:

- Aplikacja pobiera **kursy walut** raz dziennie z publicznych API kursowych
  (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`). To zwykłe zapytania o
  publiczną listę kursów. Nie niosą żadnych informacji o Tobie, o artyście ani o żadnym
  napiwku — ale, jak każde zapytanie sieciowe, ujawniają tym usługom Twój adres IP.
- Jeśli korzystasz z **przeglądarkowej wersji** aplikacji, Twoja przeglądarka pobiera ją z
  naszego statycznego hosta i obejmują ją statystyki odwiedzin (patrz *Ta strona* powyżej).
- Aplikacja zawiera oprogramowanie **Firebase** od Google, które uruchamia się razem z nią,
  nawet jeśli nigdy się nie zalogujesz. Wersja przeglądarkowa wczytuje to oprogramowanie oraz
  silnik, który rysuje aplikację, z serwerów Google (`gstatic.com`), więc Google widzi Twój
  adres IP. Nie dostaje żadnych napiwków ani klucza Stripe.

### Tryb drugi — zalogowałeś się. Wtedy część danych świadomie opuszcza urządzenie.

Zalogowanie się to świadoma decyzja. Nic nie loguje Cię za Ciebie i nic w aplikacji nie
przestaje działać, jeśli nigdy tego nie zrobisz. Logujesz się, bo chcesz mieć drugie
urządzenie: telefon w kieszeni i tablet na scenie pokazujące ten sam wieczór, te same
zespoły, tę samą historię.

To działa tylko wtedy, gdy trzyma je serwer. **Więc je trzyma, i to jest uczciwa cena
drugiego urządzenia.**

Serwerem jest **Firebase**, czyli Google. Konto można mieć na trzy sposoby:

- **Zaloguj się przez Apple** lub **Zaloguj się przez Google** — Firebase Auth otrzymuje to,
  co przekaże dostawca: identyfikator użytkownika (uid) oraz, zwykle, adres e-mail i imię.
  (W przypadku Apple możesz ukryć swój e-mail; Apple daje nam wtedy adres pośredniczący, a
  Twoje imię przekazuje tylko przy pierwszym logowaniu.)
- **Konto gościa** — anonimowe konto bez e-maila i bez imienia. Synchronizuje dane i można
  je unieważnić, ale nie ma niczego, czym dałoby się je odzyskać, jeśli stracisz urządzenie.
  To uid i nic więcej. Twój klucz Stripe jest przechowywany tak samo jak w przypadku każdego
  innego konta, ale konto gościa nie dostaje powiadomień push.

**Możemy zobaczyć ten adres e-mail i imię.** Są widoczne w naszej konsoli Firebase, na
liście kont. Używamy ich do prowadzenia Twojego konta i, rzadko, żeby napisać do Ciebie o
samej usłudze: o problemie, który Cię dotyczy, o ważnej zmianie albo z pytaniem, czy usługa
powinna dalej istnieć. Nie wysyłamy reklam ani newsletterów i nie przekazujemy adresu nikomu
poza firmami, które dostarczają dla nas samą wiadomość (patrz *Kto co przetwarza*). Jeśli
nie chcesz takich e-maili, napisz to w odpowiedzi, a przestaniemy.

Po zalogowaniu konto dostaje swój własny prywatny kąt w bazie **Cloud Firestore** od Google,
pod adresem `users/<your uid>/`. Reguły bezpieczeństwa przyznają ten kąt temu uid **i nikomu
innemu** — żadne inne konto nie może go odczytać, także przez zgadywanie adresów URL. W
środku znajdują się:

| Co | Dlaczego tam jest |
| --- | --- |
| Twoje **zespoły** — nazwy, ustawienia słoika na napiwki i metod płatności, treść plakatu, cele oraz Twoja **lista próśb o piosenki** | żeby zespół istniał na każdym urządzeniu, na którym się zalogujesz |
| **Ustawienia aplikacji**, w tym Twoje preferencje powiadomień | żeby urządzenie, które dodasz, było już skonfigurowane |
| **Zapisy sesji i historia napiwków** — w tym **imiona i wiadomości, które fani dołączają do swoich napiwków**, oraz każda **piosenka, o którą poprosił fan** | bo właśnie tę historię chciałeś zobaczyć na drugim urządzeniu |
| **Sesja na żywo**, która trwa właśnie teraz | żeby drugi ekran mógł dołączyć do dzisiejszego koncertu |
| Twoje **urządzenia** — nazwa, którą każde sobie nadaje („iPhone Nikity”), jego platforma i model, jego język interfejsu, kiedy zostało zobaczone pierwszy i ostatni raz oraz (jeśli włączyłeś powiadomienia) **token push** | żeby Ustawienia → Bezpieczeństwo mogły je wypisać, żeby powiadomienie trafiło do właściwego urządzenia we właściwym języku i żebyś mógł któreś unieważnić |
| Niewielki **dokument profilu** — wybrana nazwa konta, użyty dostawca logowania, zaakceptowana wersja warunków, język i czas ich akceptacji oraz to, kiedy aplikacja po raz pierwszy pokazała Ci ich zmianę | żeby przełącznik kont mógł je podpisać i żebyśmy mogli ustalić, które warunki Cię obowiązują |
| **Kanał dzwonka** — ograniczona lista ostatnich napiwków i próśb o piosenki, które przyszły, gdy nie trwał żaden koncert | żebyś mógł nadrobić to, co Cię ominęło |

A teraz rzecz najważniejsza, wprost: **bez konta i tylko ze Stripe imię i wiadomość fana
nigdy nie trafiają na nasz serwer. Z kontem są przechowywane na serwerach Google pod uid
artysty, jako część jego własnej zsynchronizowanej historii**, i — jak wyjaśniają dwa kolejne
rozdziały — **to teraz nasz serwer je tam zapisuje.** Żadne inne konto nie może ich odczytać
i nic się z nich nie wyprowadza. Jako operator mamy techniczny dostęp do bazy danych i
używamy go wyłącznie do prowadzenia, zabezpieczania i naprawiania usługi. Imiona i wiadomości
są usuwane po **24 miesiącach**; kwoty zostają tak długo, jak istnieje zespół.

Wylogowanie przywraca urządzenie do trybu lokalnego. Nie usuwa danych konta — patrz
*Usuwanie rzeczy* poniżej.

#### Twój klucz Stripe, gdy się logujesz, przenosi się na nasz serwer

To największa zmiana i ta, którą najbardziej warto przeczytać.

**Bez konta Twój ograniczony klucz Stripe nigdy nie opuszcza urządzenia.** To Tryb pierwszy
i pozostaje niezmieniony.

**Kiedy się logujesz, klucz jednak je opuszcza — do nas.** Klucz jest szyfrowany (klucz
AES-256 osobny dla każdego sekretu, sam opakowany przez Google Cloud KMS) i przechowywany na
naszym serwerze, gdzie **żadne konto nie może go odczytać z powrotem, nawet Twoje**. Nasze
Cloud Functions mogą go odszyfrować: właśnie tak rozmawiają ze Stripe w Twoim imieniu i
tylko do tego go używają. Nigdy więcej nie jest przekazywany urządzeniu.

Ponieważ klucz mieszka teraz u nas, **Twoja aplikacja łączy się ze Stripe przez nasz
serwer**, korzystając z wąskiej, ustalonej listy operacji: utworzenia Twojego linku do
napiwków, wygenerowania linku prośby o piosenkę i odczytania Twoich własnych napiwków.
Podczas koncertu napiwki przechodzą przez nasz serwer w drodze na Twój ekran i są zapisywane
w historii Twojego konta (patrz niżej). Jeśli Twój klucz ma także uprawnienie Stripe do
webhooków, o które nie prosimy, rejestrujemy webhook na Twoim koncie Stripe, a Stripe
informuje nas wtedy o każdym napiwku bezpośrednio, także między koncertami.

Więc, powiedziawszy to bez eufemizmów: **dla zalogowanego konta na drodze między Stripe a
Twoją historią stoi teraz serwer live.tips.** Nadal nigdy nie dotykamy pieniędzy — napiwek
kartą jest tworzony na Twoim koncie Stripe, trafia na Twoje saldo Stripe i jest wypłacany
według Twojego harmonogramu Stripe, dokładnie tak jak wcześniej. Zmieniła się droga *danych*,
a nie droga *pieniędzy*. Jeśli nigdy się nie zalogujesz, nic z tego Cię nie dotyczy, a
aplikacja nadal rozmawia prosto z `api.stripe.com` i z nikim więcej.

#### Dodawanie urządzenia kodem QR

Żeby dodać urządzenie, pokazujesz kod QR z urządzenia, które jest już zalogowane. Kod jest
losowy, **jednorazowy i wygasa po dwóch minutach**, a nowe urządzenie nie dostaje niczego,
dopóki nie naciśniesz *potwierdź* na starym. Dopóki ta wymiana jest otwarta, przechowujemy
kod, nazwę, jaką nadało sobie nowe urządzenie, i jego platformę — a zapis jest usuwany, gdy
kod wygasa. Sfotografowany kod QR jest bezużyteczny bez Twojego potwierdzenia.

## Prośby o piosenki

Zespół może włączyć **prośby o piosenki**: fani wybierają wtedy piosenkę z listy artysty i,
opcjonalnie, płacą, żeby przesunąć ją wyżej w kolejce. Prośba to po prostu napiwek, który
dodatkowo niesie informację, **o którą piosenkę** poproszono — więc to samo imię i wiadomość,
jakie fan może dołączyć do napiwku, obowiązują i tutaj, a jest przechowywana i zachowywana
dokładnie tak jak każdy inny napiwek (poniżej). Publiczna kolejka, którą widzi fan, pokazuje
wyłącznie **sumy dla poszczególnych piosenek** — ile dana piosenka uzbierała i gdzie się
plasuje — i nie niesie **żadnych imion fanów**. Bez konta cała lista próśb o piosenki i jej
historia mieszkają wyłącznie na urządzeniu.

## Powiadomienia push

Kiedy jesteś zalogowany, aplikacja może wysłać Ci **powiadomienie push** — ale tylko jeśli je
włączysz, osobno na każdym urządzeniu, i dopiero po tym, jak system operacyjny Twojego
urządzenia udzieli na to zgody. Istnieje w jednym celu: napiwek albo prośba o piosenkę, które
przychodzą, **gdy nie prowadzisz koncertu**, żebyś usłyszał o napiwku, który inaczej by Cię
ominął. Napiwek, który przychodzi, gdy Twoja scena jest na żywo, nie wysyła niczego — już go
oglądasz.

- Żeby dostarczyć push, **Firebase Cloud Messaging (FCM)** od Google potrzebuje **tokenu
  push** dla urządzenia. Na urządzeniach Apple wiadomość przechodzi także przez Apple.
  Przechowujemy ten token oraz język interfejsu urządzenia we własnym zapisie tego urządzenia
  pod Twoim kontem, i jest on usuwany w chwili, gdy wyłączysz powiadomienia, unieważnisz
  urządzenie albo się wylogujesz. Martwe tokeny są usuwane automatycznie.
- Samo powiadomienie mówi, co przyszło — kwotę oraz imię fana lub tytuł piosenki, jeśli je
  zostawił. Ta sama krótka lista jest przechowywana w **kanale dzwonka** Twojego konta,
  ograniczonym do stu najnowszych wpisów, żebyś mógł przewinąć wstecz to, co przyszło, gdy Cię
  nie było.
- W sieci dostarczenie push wymaga niewielkiego **service workera** w katalogu głównym strony
  oraz SDK wiadomości Firebase, które Twoja przeglądarka pobiera z Google (`gstatic.com`) za
  pierwszym razem. Push w sieci jest następnie przenoszony przez własną usługę push Twojej
  przeglądarki (dla Chrome jest to usługa Google). Dopóki nie włączysz powiadomień, nie
  przechowujemy żadnego tokenu push.
- **Konto gościa i urządzenie bez konta nie dostają żadnych pushy**, bo push wymaga konta, do
  którego możemy dostarczyć, i tokenu, który zdecydowałeś się dać.

## Gdzie to wszystko fizycznie mieszka

Cloud Firestore, nasze Cloud Functions oraz klucz Cloud KMS, który opakowuje Twój sekret
Stripe, są hostowane w **Unii Europejskiej** — baza danych w multiregionie `eur3` od Google,
funkcje i pęk kluczy w `europe-west1`.

**Firebase Authentication działa w Stanach Zjednoczonych.** Jeśli się zalogujesz,
przetwarzane są tam Twój identyfikator użytkownika oraz, o ile nie jesteś gościem, Twój adres
e-mail i imię. Firebase Cloud Messaging, które przenosi powiadomienia push, może przetwarzać
dane wszędzie tam, gdzie Google ma swoje obiekty. Resend, który przenosi naszą pocztę,
przechowuje swoje dane w Stanach Zjednoczonych. Cloudflare i GitHub działają za pośrednictwem
serwerów na całym świecie.

Te przekazania danych opierają się na **Ramach ochrony danych UE–USA (EU–US Data Privacy
Framework)**, jeśli firma ma odpowiednią certyfikację, a w pozostałych przypadkach na
**standardowych klauzulach umownych** Komisji Europejskiej zawartych w warunkach
przetwarzania danych tej firmy. Napisz do nas, jeśli chcesz wiedzieć, gdzie je przeczytać.

Google działa jako nasz podmiot przetwarzający na podstawie [warunków prywatności i
bezpieczeństwa Firebase](https://firebase.google.com/support/privacy) oraz własnej [polityki
prywatności](https://policies.google.com/privacy). Jak każdy duży dostawca, Google może
angażować infrastrukturę poza UE na potrzeby wsparcia i bezpieczeństwa; regulują to tamte
warunki, nie my. Powiadomienia push, gdy trafią już do Firebase Cloud Messaging oraz usługi
push Twojej przeglądarki lub telefonu, wędrują przez infrastrukturę tych firm, żeby dotrzeć
do Twojego urządzenia.

## Stripe

Kiedy fan płaci kartą, znajduje się na stronie płatności **Stripe**, nie naszej. Stripe
zbiera i przetwarza jego dane płatnicze jako niezależny administrator danych na podstawie
[Polityki prywatności Stripe](https://stripe.com/privacy). Nigdy nie widzimy numerów kart.

Płatności z terminala kartowego przyjęte na tym samym koncie Stripe aplikacja także traktuje
jako napiwki, więc takie płatności, bez imienia, pojawiają się w historii artysty.

To, jak docierają do Ciebie napiwki, zależy od trybu:

- **Bez konta** aplikacja artysty odczytuje jego własne napiwki ze Stripe za pomocą jego
  własnego ograniczonego klucza — prosto z urządzenia do `api.stripe.com`. **Na tej drodze
  nie ma żadnego serwera live.tips.**
- **Po zalogowaniu** klucz mieszka na naszym serwerze (zaszyfrowany, jak wyżej), a aplikacja
  odczytuje napiwki przez ten serwer. Jeśli klucz pozwala na webhooki, Stripe dodatkowo
  zgłasza nam każdy napiwek bezpośrednio. Napiwki są przechowywane we własnej historii tego
  artysty w Firestore. **W tym trybie na tej drodze stoi serwer live.tips** — dla danych
  napiwku, nigdy dla pieniędzy. Imię i wiadomość fana, jeśli je zostawił, wędrują z
  napiwkiem do własnej historii tego artysty i tam się zatrzymują.

## Przekaźnik — tylko jeśli włączone są Revolut, MobilePay lub Monzo

Konfiguracje oparte wyłącznie na Stripe i bez konta nigdy go nie dotykają.

Revolut, MobilePay i Monzo nie dają aplikacji żadnej możliwości potwierdzenia, że płatność
się odbyła, więc te napiwki są przekazywane przez niewielki otwartoźródłowy przekaźnik, który
prowadzimy na **Firebase** — Cloud Functions i Firestore w `europe-west1`, ze stroną napiwków
dla fana serwowaną z **`tip.live.tips/t/<id>`**. Nigdy nie dotyka pieniędzy. Żeby Twoje
urządzenie mogło zarządzać stroną, aplikacja tworzy w Firebase Authentication **anonimowy
identyfikator użytkownika**, bez imienia i bez e-maila. Oto wszystko, czym się zajmuje.

### Co przechowuje artysta

Utworzenie strony napiwków zapisuje **nazwę wyświetlaną artysty, jego publiczną wiadomość,
jego walutę oraz identyfikatory płatnicze, które postanowił opublikować** (jego link
płatności Stripe, nazwę użytkownika Revolut, identyfikator MobilePay Box ID, nazwę
użytkownika Monzo) oraz, jeśli włączone są prośby o piosenki, **jego publiczną listę piosenek
i ceny za poszczególne piosenki**. To wszystko są informacje, które artysta i tak celowo
publikuje dla fanów.

- **Okres przechowywania: strona napiwków, za którą nie stoi żadne konto, jest usuwana
  automatycznie po 90 dniach braku aktywności.** Strona napiwków należąca do zalogowanego
  konta żyje tak długo, jak zespół, do którego należy.
- Artysta może ją usunąć **natychmiast** z poziomu aplikacji, w dowolnym momencie.
- Nie zbieramy tu żadnego adresu e-mail, hasła, imienia i nazwiska ani danych bankowych.
- Sekret strony jest przechowywany **wyłącznie jako skrót**. Nie moglibyśmy Ci go zdradzić,
  nawet gdybyś o to poprosił; możemy tylko sprawdzić podany.

### Co wysyła fan

Formularz napiwku prosi o **kwotę**, a opcjonalnie o **imię** i **wiadomość** — a w przypadku
prośby o piosenkę także o to, którą piosenkę. To cały formularz. Bez e-maila, bez numeru
telefonu, bez konta. Możesz dać napiwek bez imienia i bez wiadomości; jeśli je pominiesz, nic
się nie stanie. Jedno i drugie może zostać pokazane na ekranie przed publicznością, więc
prosimy, nie pisz niczego wrażliwego o sobie ani o nikim innym.

Dokąd trafia ten napisany przez fana tekst i na jak długo, zależy od tego, czy artysta jest
zalogowany:

- **Jeśli za stroną napiwków nie stoi żadne konto**, napiwek jest zapisywany do **kolejki
  dostarczania** — pojedynczego dokumentu, który istnieje po to, by trafić na ekran artysty.
  Gdy ekran pokaże napiwek, **urządzenie artysty usuwa ten dokument.** Usunięcie *jest*
  potwierdzeniem odbioru. Jeśli ekran artysty jest offline — telefon zablokowany, brak
  zasięgu — napiwek **czeka w tej kolejce około godziny**, żeby po prostu nie przepadł, i
  trafia na ekran w chwili, gdy ten ponownie się połączy. Jeśli nikt się nie połączy, napiwek
  jest **usuwany, nieprzeczytany**, zamiatany zgodnie z harmonogramem. Dla artysty bez konta
  **ta kolejka jest jedynym miejscem, w którym tekst napisany przez fana jest przechowywany
  na naszym serwerze, i jest czyszczona w ciągu około 70 minut.** Żeby wychwycić podwójne
  kliknięcia, przechowujemy też jednokierunkowy odcisk napiwku do czasu, aż przyjdzie
  następny napiwek albo strona zostanie usunięta.
- **Jeśli strona napiwków należy do zalogowanego konta**, nie ma żadnej kolejki. Nasz serwer
  zapisuje napiwek **prosto we własnej historii tego artysty** pod jego uid — do dzisiejszej
  sesji, jeśli trwa koncert, albo do archiwum samego zespołu, jeśli nie. Zostaje tam **tak
  długo, jak istnieje zespół**, z jednym wyjątkiem: **Twoje imię i wiadomość są usuwane po 24
  miesiącach**. W tej samej historii zapisywane są napiwki kartą. Dostawca płatności artysty
  prowadzi własne zapisy.
- Twoje imię i wiadomość trafiają również do **tytułu płatności**, który otwiera się w
  Revolut, MobilePay lub Monzo — właśnie w ten sposób artysta wie, kto dał napiwek. Te firmy
  przetwarzają je następnie na podstawie własnych polityk prywatności.
- Przekaźnik nie prowadzi **żadnej międzyartystowskiej księgi napiwków**. Nie może pokazać
  Tobie, nam ani nikomu innemu listy tego, kto komu dał napiwek u różnych artystów.

### Adresy IP i ochrona przed nadużyciami

Otwarty formularz, do którego każdy może wysyłać dane, potrzebuje pewnej ochrony przed
botami, dlatego:

- Twój adres IP jest wysyłany do **Cloudflare Turnstile** — testu antybotowego działającego
  na stronie napiwków — aby potwierdzić, że nie jesteś botem. Turnstile to produkt
  Cloudflare, używany zamiast CAPTCHA, która by Cię profilowała. Sam przekaźnik działa na
  Firebase. Zobacz
  [Politykę prywatności Cloudflare](https://www.cloudflare.com/privacypolicy/).
- Twój adres IP służy też do **ograniczania liczby żądań** — wysłania napiwku, utworzenia
  strony napiwków, zrealizowania kodu dodania urządzenia. To, co w tym celu przechowujemy, to
  **solony kryptograficzny skrót adresu IP**, nigdy sam adres IP, przez około **trzy
  godziny**, a potem jest usuwany. Sól jest sekretem serwera: bez niej kod w ogóle odmawia
  zapisania czegokolwiek, zamiast trzymać skrót, który dałoby się odwrócić.
- **Operacyjne logi Google** rejestrują techniczne szczegóły żądań do przekaźnika — adres
  URL, czas, status — przez ograniczony czas. Nasz kod nie zapisuje żadnych imion, żadnych
  wiadomości, żadnych sekretów ani żadnych nagłówków; kilka wpisów zawiera wewnętrzny
  identyfikator konta lub urządzenia. Google działa jako nasz podmiot przetwarzający.

### Liczniki

Przekaźnik zlicza, **ile napiwków** przekazała dana strona napiwków, żebyśmy mogli wykrywać
nadużycia i wiedzieć, czy to w ogóle jest używane. To liczba. Nie zawiera żadnych danych
fanów.

## Kto co przetwarza

| Kto | Co otrzymuje | Po co |
| --- | --- | --- |
| **Google (Firebase)** | Konta, zsynchronizowane dane zalogowanego artysty, zaszyfrowany klucz Stripe, przekaźnik, tokeny push i ich dostarczanie, logi serwera | Opcjonalne konto, opcjonalny przekaźnik i powiadomienia push |
| **Google Cloud KMS** | Klucz, który opakowuje sekret Stripe zalogowanego artysty (nigdy sam sekret w postaci jawnej) | Utrzymanie przechowywanego klucza Stripe nieczytelnym w spoczynku |
| **Apple** | Twoje logowanie, jeśli używasz logowania przez Apple, oraz powiadomienia push na urządzeniach Apple | Logowanie i push |
| **Serwisy kursów walut** (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`) | Adres IP urządzenia, które pyta o kursy na dany dzień | Pokazywanie kwot w jednej walucie |
| **Stripe** | Dane płatnicze fana, jako niezależny administrator danych; oraz, dla zalogowanego artysty, żądania, które nasz serwer wykonuje z użyciem jego klucza, i ewentualne zdarzenia napiwków wysyłane do naszego webhooka | Napiwki kartą |
| **Cloudflare** | Adres IP i user-agent każdego, kto wczytuje tę stronę; statystyki odwiedzin opisane wyżej; oraz adres IP fana, na potrzeby testu Turnstile na stronie napiwków. I nasz DNS. | Dostarczanie i ochrona strony, liczenie odwiedzin, trzymanie botów z dala od formularza napiwku |
| **Resend** | Adres e-mail, imię i treść wiadomości, którą wysyłamy do zalogowanego użytkownika | Wysyłanie e-maili od live.tips |
| **GitHub** | Adres IP i user-agent każdego, kto wczytuje tę stronę | Hosting strony |
| **Usługa push Twojej przeglądarki / telefonu** (np. Google dla Chrome) | Token push i treść powiadomienia, jeśli włączyłeś powiadomienia | Dostarczanie powiadomień push |
| **Revolut / MobilePay / Monzo** | Wszystko, co fan robi w ich własnej aplikacji, wraz z tytułem płatności | Te metody płatności |

Nikomu niczego nie sprzedajemy i nie ma nikogo więcej na tej liście.

## Podstawa prawna, jeśli jej potrzebujesz (RODO)

- Prowadzenie konta, o które poprosiłeś, synchronizowanie Twoich własnych danych na Twoje
  własne urządzenia, przechowywanie Twojego klucza Stripe, prowadzenie przekaźnika dla
  artysty, który go włączył, oraz wysłanie powiadomienia push, które włączyłeś: **wykonanie
  umowy** z artystą, art. 6 ust. 1 lit. b).
- Pokazanie napiwku fana na ekranie artysty i przechowywanie go w historii artysty: **prawnie
  uzasadniony interes**, art. 6 ust. 1 lit. f). Jest to interes artysty polegający na tym, by
  widzieć i ewidencjonować otrzymywane napiwki. Imię i wiadomość są opcjonalne i możesz
  wnieść sprzeciw.
- Ograniczanie liczby żądań, Turnstile, limity oparte na skrócie adresu IP i unieważnianie
  urządzeń: **prawnie uzasadniony interes**, art. 6 ust. 1 lit. f), polegający na ochronie
  darmowej, otwartej usługi przed zniszczeniem przez boty i oszustwa oraz na utrzymaniu
  bezpieczeństwa kont artystów.
- Logi serwera: **prawnie uzasadniony interes** polegający na prowadzeniu i zabezpieczaniu
  usługi.
- Statystyki odwiedzin i sporadyczne e-maile o samej usłudze: **prawnie uzasadniony interes**
  polegający na tym, żeby wiedzieć, czy projekt jest używany, i informować jego użytkowników
  o tym, co ich dotyczy. Wobec jednego i drugiego możesz w każdej chwili wnieść sprzeciw.

Nie masz obowiązku podawać nam żadnych danych. Bez konta po prostu nie możemy zaoferować
synchronizacji, a bez Twojego klucza Stripe nie możemy pokazywać napiwków kartą. Nie
podejmujemy wobec Ciebie zautomatyzowanych decyzji, które wywołują skutki prawne lub w
podobny sposób istotnie na Ciebie wpływają.

## Usuwanie rzeczy

To liczy się bardziej niż jakakolwiek obietnica, którą moglibyśmy złożyć, więc oto dokładnie
to, co istnieje dzisiaj.

- **Bez konta**: usuń swoje profile w aplikacji, a potem ją odinstaluj. Jeśli miałeś stronę
  napiwków, najpierw ją usuń; w przeciwnym razie zostanie usunięta po 90 dniach braku
  aktywności.
- **Zespół**: usunięcie zespołu w aplikacji kasuje dane tego zespołu w chmurze — jego
  ustawienia, jego klucze, jego sesje, jego historię napiwków, jego stronę napiwków i jego
  wpisy w kanale dzwonka — wraz z kopią na urządzeniu. Kończy się to wkrótce po usunięciu
  zespołu.
- **Strona napiwków**: usuń ją lub wygeneruj na nowo w aplikacji, a zostanie natychmiast
  wymazana z przekaźnika, razem z wszystkimi oczekującymi napiwkami.
- **Powiadomienia push**: wyłącz je na urządzeniu, a jego token push zostaje usunięty. Kanał
  dzwonka czyści się wraz z zespołem lub kontem.
- **Urządzenie**: Ustawienia → Bezpieczeństwo wypisują Twoje urządzenia. Możesz któreś
  unieważnić albo wylogować się wszędzie indziej. Wylogowanie się wszędzie indziej kończy
  pozostałe sesje; pojedyncze unieważnione urządzenie zostaje wylogowane, gdy następnym razem
  będzie online.
- **Całe Twoje konto**: aplikacja usuwa je w ustawieniach logowania Twojego konta, razem ze
  wszystkimi zespołami, stronami napiwków, historią i urządzeniami, które się pod nim
  znajdują, kluczem Stripe, który przechowujemy, i każdym webhookiem, który dodaliśmy. Jeśli
  nie możesz dostać się do aplikacji, napisz na
  **[contact@live.tips](mailto:contact@live.tips)**, a zrobimy to ręcznie.
- **Co zostaje na pewien czas**: zapisy techniczne potrzebne do dokończenia usuwania i do
  ignorowania powtórzonych komunikatów od Stripe — przez kilka dni, oraz ewentualne kopie
  zapasowe bazy danych — do czasu ich wygaśnięcia. Produkty, ceny, linki próśb o piosenki i
  płatności na własnym koncie Stripe artysty należą do artysty i tam zostają; artysta może
  wyłączyć te linki w Stripe.
- **Nieużywane konta**: nie usuwamy konta automatycznie z tego powodu, że nikt go nie używa.
  Usuń je sam albo poproś nas o to.

## Jeśli coś pójdzie nie tak

Jeśli dane osobowe, które przechowujemy, zostaną ujawnione w sposób narażający ludzi na
ryzyko, zgłosimy to fińskiemu organowi ochrony danych w ciągu 72 godzin od chwili, gdy się o
tym dowiemy, i bez zbędnej zwłoki powiadomimy osoby i artystów, których to dotyczy.

## Twoje prawa

Możesz zażądać od nas, żebyśmy:

- dali Ci **kopię** tego, co o Tobie przechowujemy, albo to **sprostowali**;
- **usunęli** to;
- **ograniczyli** korzystanie z tych danych na czas wyjaśniania spornej kwestii;
- przekazali Ci dane, które nam podałeś, w powszechnie używanym formacie, żebyś mógł
  **przenieść je gdzie indziej**;
- zaprzestali przetwarzania tam, gdzie opieramy się na prawnie uzasadnionym interesie: masz
  **prawo do sprzeciwu**.

Napisz na **[contact@live.tips](mailto:contact@live.tips)**. Jest to bezpłatne, a odpowiadamy
**w ciągu miesiąca**. Możemy poprosić o coś, co pokaże, że dane są Twoje.

Możesz też złożyć skargę do organu ochrony danych w miejscu, w którym mieszkasz. W Finlandii
jest to **Biuro Rzecznika Ochrony Danych**, [tietosuoja.fi](https://tietosuoja.fi/en/), P.O.
Box 800, 00531 Helsinki, tietosuoja@om.fi.

W praktyce większość tego i tak jest w Twoich rękach: artysta może w każdej chwili usunąć
stronę napiwków lub zespół z poziomu aplikacji, niedostarczone napiwki fanów na stronie bez
konta są usuwane w ciągu około godziny, a jeśli używasz tylko Stripe i nigdy się nie
zalogujesz, nigdy w ogóle nie mieliśmy Twoich napiwków.

## Dzieci

live.tips nie jest skierowane do dzieci. Strona napiwków jest otwarta dla każdego, więc jeśli
dziecko zostawiło imię lub wiadomość, napisz do nas, a pomożemy je usunąć.

## Zmiany

Będziemy aktualizować tę stronę, gdy zmieni się oprogramowanie. Jeśli zmiana ma dla Ciebie
znaczenie, aplikacja poinformuje Cię o niej, gdy ją otworzysz, w miarę możliwości zanim zmiana
wejdzie w życie. Nie wysyłamy o tym osobnych e-maili, chyba że wymaga tego prawo. Ponieważ cały
projekt jest otwartoźródłowy, **każda dawna wersja tej polityki znajduje się w publicznej
historii git** — możesz dokładnie porównać, co i kiedy się zmieniło.

## Język

Ta polityka jest publikowana we wszystkich językach obsługiwanych przez stronę, dla wygody.
Jeśli tłumaczenie i wersja angielska są ze sobą sprzeczne, **oryginałem jest wersja
angielska**, ale różnica ta nigdy nie jest wykorzystywana do ograniczenia Twoich praw.
