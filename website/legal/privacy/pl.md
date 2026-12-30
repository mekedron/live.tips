---
title: Polityka prywatności
description: live.tips nie ustawia własnych plików cookie, nie ma reklam ani śledzenia między stronami, a jedynie podstawowe statystyki odwiedzin bez plików cookie, i działa całkowicie bez konta. Jeśli zdecydujesz się zalogować, oto dokładnie co jest przechowywane, gdzie, przez kogo i jak długo.
updated: 2026-12-30
updated_label: Ostatnia aktualizacja 30 grudnia 2026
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
  live.tips.** Jeśli się zalogujesz, Twoje napiwki przechodzą przez nas, żebyśmy mogli umieścić
  je na Twoich pozostałych urządzeniach. To uczciwa cena zalogowania się i jest w całości
  opisana niżej.
- **Klucz Stripe, który podłączasz w aktualnej wersji aplikacji, zostaje na Twoich
  urządzeniach,** niezależnie od tego, czy jesteś zalogowany. Nasz serwer nie może go odczytać.
  Klucze, które zalogowani artyści podłączyli we wcześniejszej wersji, nadal są na naszym
  serwerze, zaszyfrowane, dopóki artysta nie przejdzie na nowy klucz albo dopóki ich nie
  usuniemy. Patrz *Klucze Stripe, które nadal przechowujemy*.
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
  próśb o piosenki. To samo dotyczy pozostałych płatności, które Stripe zgłasza nam z konta
  artysty. Jedne i drugie przetwarzamy dla artysty, jako jego podmiot przetwarzający, na
  podstawie naszej [Umowy powierzenia przetwarzania danych](/pl/dpa/). Jeśli jesteś fanem albo
  zapłaciłeś artyście za coś innego, to artysta odpowiada za Twoje dane. Możesz zwrócić się do
  artysty albo do nas; to, co dotyczy artysty, przekazujemy jemu i pomagamy mu odpowiedzieć.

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
- **Konto gościa** — anonimowe konto bez e-maila i bez imienia. Synchronizuje dane i można je
  unieważnić, ale nie ma niczego, czym dałoby się je odzyskać, jeśli stracisz urządzenie. To
  uid i nic więcej. Napiwki kartą działają u gościa inaczej, patrz *Twój klucz Stripe, gdy się
  logujesz*, a konto gościa nie dostaje powiadomień push.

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
| Twoje **zespoły** — nazwy, kraj, w którym otrzymujesz pieniądze, ustawienia słoika na napiwki i metod płatności, treść plakatu, cele oraz Twoja **lista próśb o piosenki** | żeby zespół istniał na każdym urządzeniu, na którym się zalogujesz |
| **Stan połączenia każdego zespołu ze Stripe** — testowe czy produkcyjne, rodzaj i cztery ostatnie znaki klucza (`rk_live_…wxyz`), kiedy je podłączyłeś, nasz identyfikator połączenia, identyfikator webhooka w Stripe i kiedy Stripe odezwał się do nas po raz pierwszy | żeby każde urządzenie mogło pokazać, czy napiwki kartą są podłączone |
| **Lista zapisanych napiwków kartą** — identyfikator każdego napiwku w Stripe, miejsce, w którym znajduje się on w Twojej historii, i kiedy go zapisaliśmy, bez imion i bez wiadomości | żeby napiwek zgłoszony dwa razy został zapisany raz |
| **Ustawienia aplikacji**, w tym Twoje preferencje powiadomień | żeby urządzenie, które dodasz, było już skonfigurowane |
| **Zapisy sesji i historia napiwków** — w tym **imiona i wiadomości, które fani dołączają do swoich napiwków**, oraz każda **piosenka, o którą poprosił fan** | bo właśnie tę historię chciałeś zobaczyć na drugim urządzeniu |
| **Sesja na żywo**, która trwa właśnie teraz | żeby drugi ekran mógł dołączyć do dzisiejszego koncertu |
| Twoje **urządzenia** — nazwa, którą każde sobie nadaje („iPhone Nikity”), jego platforma i model, jego język interfejsu, czy jest wspólnym urządzeniem lokalu, dla których zespołów przechowuje klucz Stripe i cztery ostatnie znaki tego klucza, czy potrafi zeskanować kod, identyfikator ostatniego przeniesienia klucza na nie, kiedy zostało zobaczone pierwszy i ostatni raz oraz (jeśli włączyłeś powiadomienia) **token push** | żeby Ustawienia → Bezpieczeństwo mogły je wypisać, żeby aplikacja mogła Ci powiedzieć, gdzie jest Twój klucz, żeby mogła przenieść klucz na inne urządzenie, żeby powiadomienie trafiło do właściwego urządzenia we właściwym języku i żebyś mógł któreś unieważnić |
| Niewielki **dokument profilu** — wybrana nazwa konta, użyty dostawca logowania, zaakceptowana wersja warunków, język i czas ich akceptacji oraz to, kiedy aplikacja po raz pierwszy pokazała Ci ich zmianę | żeby przełącznik kont mógł je podpisać i żebyśmy mogli ustalić, które warunki Cię obowiązują |
| **Zachowane sposoby logowania** z ostatniego wyboru w „Sign out everywhere else” — identyfikator, który Google lub Apple nadał Twojemu kontu, oraz to, od kiedy obowiązuje | żeby tylko one mogły otworzyć Twoje konto |
| **Kanał dzwonka** — ograniczona lista ostatnich napiwków i próśb o piosenki, które przyszły, gdy nie trwał żaden koncert | żebyś mógł nadrobić to, co Cię ominęło |

A teraz rzecz najważniejsza, wprost: **bez konta i tylko ze Stripe imię i wiadomość fana nigdy
nie trafiają na nasz serwer. Z kontem są przechowywane na serwerach Google pod uid artysty,
jako część jego własnej zsynchronizowanej historii**, i — jak wyjaśniają kolejne części —
**teraz to przeważnie nasz serwer je tam zapisuje.** Żadne inne konto nie może ich odczytać i
nic się z nich nie wyprowadza. Jako operator mamy techniczny dostęp do bazy danych i używamy go
wyłącznie do prowadzenia, zabezpieczania i naprawiania usługi. Imiona i wiadomości są usuwane
po **24 miesiącach**; kwoty zostają tak długo, jak istnieje zespół.

Wylogowanie przywraca urządzenie do trybu lokalnego. Nie usuwa danych konta — patrz
*Usuwanie rzeczy* poniżej.

#### Twój klucz Stripe, gdy się logujesz

**Klucz, który podłączasz w aktualnej wersji aplikacji, zostaje na Twoich urządzeniach.**
Aplikacja zapisuje go na urządzeniu, na którym go wklejasz, i używa go tylko do rozmowy ze
Stripe. Nasz serwer nie może go odczytać ani używać. Klucz przechodzi przez nasz serwer tylko
wtedy, gdy przenosisz go na inne urządzenie, a wtedy jest zaszyfrowany i nie możemy go
otworzyć. Tak jest z kontem, jako gość i bez konta.

- **W zainstalowanej aplikacji** klucz jest w pęku kluczy urządzenia.
- **W przeglądarce klucz zalogowanego artysty też jest teraz we własnej pamięci tej
  przeglądarki.** To słabsza ochrona niż pęk kluczy: szkodliwy skrypt na naszej stronie mógłby
  go odczytać. Używaj wersji przeglądarkowej tylko na urządzeniu, któremu ufasz, a tam, gdzie
  możesz, wybieraj zainstalowaną aplikację.
- **Inne urządzenie dostaje klucz tylko wtedy, gdy sam go tam umieścisz,** wklejając go albo
  przenosząc, patrz niżej. Urządzenie bez klucza nadal prowadzi koncerty i pokazuje Twoje
  napiwki.
- **Wspólne urządzenie lokalu nigdy nie dostaje klucza.**

#### Co przechowujemy zamiast klucza

Jeśli jesteś zalogowany przez Apple lub Google, aplikacja konfiguruje **webhook** na Twoim
koncie Stripe, żeby napiwki kartą docierały na wszystkie Twoje urządzenia. To adres na naszym
serwerze, na który Stripe zgłasza płatności. Dla każdego zespołu przechowujemy:

- **sekret podpisujący** webhooka. Dowodzi on, że zgłoszenie naprawdę pochodzi od Stripe. Nie
  daje dostępu do Twojego konta Stripe. Przechowujemy go w postaci zaszyfrowanej (klucz AES-256
  osobny dla każdego sekretu, sam opakowany przez Google Cloud KMS);
- **identyfikatory** Twojego konta, zespołu, webhooka i webhooka, który on zastąpił, oraz
  informację, czy działa w trybie testowym, czy produkcyjnym;
- identyfikatory Twojego **linku do napiwków** i Twoich **linków próśb o piosenki**, także
  wcześniejszych, wraz z tytułami piosenek, żebyśmy mogli rozpoznać napiwek;
- losowy **znacznik**, który pokazuje, które z Twoich zespołów korzystają z jednego konta
  Stripe, żeby płatność z terminala kartowego została policzona raz;
- **kiedy** podłączyłeś Stripe, kiedy Stripe odezwał się do nas po raz pierwszy i jak daleko
  doszliśmy w spisywaniu Twoich starszych napiwków.

Żadne konto nie może odczytać tego zapisu, nawet Twoje. Części, których potrzebuje Twoja
aplikacja, są w tabeli powyżej. Zapis znika, gdy odłączysz Stripe, usuniesz zespół albo
usuniesz konto.

**Konto gościa nie ma webhooka, a gdy klucz gościa jest już tylko na jego urządzeniu, nie
przechowujemy dla niego takiego zapisu.** Napiwki kartą przychodzą tylko wtedy, gdy aplikacja
jest otwarta na urządzeniu, które przechowuje klucz. To urządzenie samo pyta Stripe i zapisuje
napiwki na koncie gościa. To samo dotyczy zalogowanego artysty, którego klucz nie pozwala na
webhooki, dopóki nie utworzy nowego.

#### Co Stripe nam zgłasza, także wtedy, gdy to nie jest napiwek

Webhooka nie da się ograniczyć do napiwków. **Stripe zgłasza nam każdą zakończoną sesję
płatności (checkout) i każdą udaną płatność na Twoim koncie Stripe,** także te, które nie mają
nic wspólnego z live.tips. Takie zgłoszenie może zawierać to, co Stripe wie o płacącym, na
przykład imię i nazwisko, adres e-mail, kwotę i ostatnie cyfry karty.

Nasz serwer odczytuje każde zgłoszenie, żeby stwierdzić, czy to napiwek. **Napiwek** to
płatność przez jeden z Twoich linków live.tips albo płatność na terminalu kartowym. Płatności z
terminala kartowego nie niosą niczego, co odróżniałoby napiwek od sprzedaży, więc **każda z
nich liczy się jako napiwek**, bez imienia. Gdy aplikacja po raz pierwszy nadrabia wcześniejsze
napiwki, sięga wstecz najwyżej do dwóch dni przed utworzeniem przez Ciebie zespołu, więc jako
napiwki mogą pojawić się także sprzedaże z terminala kartowego sprzed podłączenia Stripe. Jeśli
na terminalu kartowym także coś sprzedajesz, używaj do tego osobnego konta Stripe.

**Z całej reszty nie zapisujemy niczego:** ani imienia i nazwiska, ani kwoty, ani kopii
zgłoszenia, ani wpisu w logach z jego treścią.

Podczas podłączania Stripe zgłasza nam też zmianę Twojego linku płatniczego. Aplikacja
wprowadza tę zmianę, żeby sprawdzić połączenie, a zgłoszenie nie zawiera niczego o płacącym.

#### Przenoszenie klucza na inne urządzenie

Możesz przenieść klucz między dwoma urządzeniami, które są zalogowane na Twoje konto. Jedno
pokazuje kod, drugie go skanuje. **Klucz przechodzi przez nasz serwer zaszyfrowany i nie możemy
go otworzyć:** to, co go otwiera, jest tylko w kodzie na ekranie i nigdy do nas nie trafia.
Dopóki przenoszenie trwa, przechowujemy też identyfikatory zespołu i urządzenia, które o klucz
poprosiło. Zaszyfrowany klucz można pobrać przez pięć minut i tylko z Twojego konta. Zapis jest
usuwany, gdy drugie urządzenie ma już klucz, a w przeciwnym razie w ciągu około 15 minut.

#### Klucze Stripe, które nadal przechowujemy

Wcześniejsze wersje aplikacji przenosiły klucz zalogowanego artysty lub gościa na nasz
serwer. Jeśli podłączyłeś Stripe w ten sposób, to dopóki nie przejdziesz na nowy klucz, a
najdłużej do 15 stycznia 2027, obowiązuje to, co następuje:

- **Klucz nadal jest na naszym serwerze,** zaszyfrowany tak samo jak sekret podpisujący. Żadne
  konto nie może go odczytać z powrotem, nawet Twoje. Nasz serwer może go odszyfrować.
- **Używamy go tylko po to, żeby łączyć się dla Ciebie ze Stripe:** żeby tworzyć i zmieniać
  Twoje linki do napiwków i linki próśb o piosenki, odczytywać Twoje napiwki oraz zarządzać
  webhookiem, jeśli klucz na niego pozwala. Twoja aplikacja łączy się w tym celu ze Stripe
  przez nasz serwer.
- **Razem z kluczem przechowujemy** identyfikatory Twojego konta i zespołu oraz Twój link do
  napiwków i linki próśb o piosenki wraz z tytułami piosenek. Jeśli klucz pozwalał na webhook,
  przechowujemy też jego identyfikator i sekret podpisujący.
- **Kiedy odczytujemy Twoje napiwki, nasz serwer natrafia też na pozostałe płatności na Twoim
  koncie Stripe.** Niczego z nich nie zapisujemy.
- **Nasz serwer nie przyjmuje nowych kluczy.** Wcześniejsza wersja aplikacji nie może już
  podłączyć klucza. Odśwież stronę lub zaktualizuj aplikację, aby podłączyć Stripe; nowy klucz
  pozostaje wtedy na Twoim urządzeniu.

**Jak to się kończy.** Aplikacja poprosi Cię o utworzenie w Stripe nowego klucza, który
pozostanie potem na Twoim urządzeniu. **Ostatni dzień na to to 14 stycznia 2027**, ten sam
dzień dla wszystkich. **Gdy tylko Twój nowy klucz zostanie podłączony, usuwamy naszą kopię
starego.** Usuń stary klucz także w Stripe; aplikacja pokaże Ci, który to klucz.

**Jeśli nie przejdziesz na nowy klucz na czas, 15 stycznia 2027 usuniemy przechowywany
klucz.** Dopóki klucz nie zostanie usunięty, pozostaje zaszyfrowany i używamy go tylko tak,
jak opisano wyżej. Fani nadal mogą Ci płacić, ale napiwki kartą mogą przestać przychodzić do
aplikacji, dopóki nie podłączysz nowego klucza. Zachowujemy zapis linków do napiwków
zespołu, bez klucza, żeby Twoje linki były nadal rozpoznawane, gdy wrócisz.

#### Co zmienia zalogowanie się

Powiedzmy to bez eufemizmów: **dla zalogowanego konta na drodze między Stripe a Twoją historią
stoi serwer live.tips.** Nadal nigdy nie dotykamy pieniędzy — napiwek kartą jest tworzony na
Twoim koncie Stripe, trafia na Twoje saldo Stripe i jest wypłacany według Twojego harmonogramu
Stripe. Zalogowanie się zmienia drogę *danych*, a nie drogę *pieniędzy*. Jeśli nigdy się nie
zalogujesz, nic z tego Cię nie dotyczy, a aplikacja nadal rozmawia prosto z `api.stripe.com` i
z nikim więcej.

#### Dodawanie urządzenia kodem QR

Żeby dodać urządzenie, pokazujesz kod QR z urządzenia, które jest już zalogowane. Kod jest
losowy, **jednorazowy i wygasa po dwóch minutach**, a nowe urządzenie nie dostaje niczego,
dopóki nie naciśniesz *potwierdź* na starym. Dopóki ta wymiana jest otwarta, przechowujemy kod,
nazwę, jaką nadało sobie nowe urządzenie, i jego platformę — a zapis jest usuwany, gdy wygasa.
Sfotografowany kod QR jest bezużyteczny bez Twojego potwierdzenia. Dodanie urządzenia nigdy nie
daje mu Twojego klucza Stripe.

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

Jest jeden wyjątek. Jeśli nasz serwer nadal przechowuje Twój klucz Stripe, wyślemy Ci też
**jedno** przypomnienie, przed ostatnim dniem na utworzenie nowego klucza, który zostaje na
Twoim urządzeniu. Trafi ono na każde urządzenie, na którym włączyłeś powiadomienia.
Zapisujemy na Twoim koncie, kiedy je wysłaliśmy, żebyś nie dostał go dwa razy. Ten zapis
jest usuwany razem z Twoim kontem.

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

Cloud Firestore, nasze Cloud Functions oraz klucz Cloud KMS, który chroni opisane wyżej
sekrety, są hostowane w **Unii Europejskiej** — baza danych w multiregionie `eur3` od Google,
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
- **Po zalogowaniu przez Apple lub Google** Stripe zgłasza płatności na nasz serwer, a my
  zapisujemy napiwki we własnej historii tego artysty w Firestore. Urządzenie, które
  przechowuje klucz, także samo odczytuje napiwki ze Stripe, podczas koncertu i żeby uzupełnić
  wcześniejsze, i wysyła je na nasz serwer, który zapisuje każdy napiwek raz. **W tym trybie na
  tej drodze stoi serwer live.tips** — dla danych napiwku, nigdy dla pieniędzy. Imię i
  wiadomość fana, jeśli je zostawił, wędrują z napiwkiem do własnej historii tego artysty i tam
  się zatrzymują. Przy każdym napiwku przechowujemy numer referencyjny płatności w Stripe.
- **Jako gość**: urządzenie odczytuje napiwki prosto ze Stripe i zapisuje je we własnej
  historii gościa w Firestore.
- **Dopóki nadal przechowujemy wcześniejszy klucz**, aplikacja odczytuje napiwki ze Stripe
  przez nasz serwer.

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
  na naszym serwerze, i jest czyszczona w ciągu około 70 minut.**
  Jest jeden wyjątek: jeśli w tym czasie artysta przeniesie stronę na konto, oczekujące
  napiwki trafią do historii tego konta. Imiona i wiadomości są tam usuwane po 24 miesiącach.
  Żeby wychwycić podwójne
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
| **Google (Firebase)** | Konta, zsynchronizowane dane zalogowanego artysty, zaszyfrowany sekret podpisujący, klucz Stripe, który nadal przechowujemy (zaszyfrowany), klucz w drodze między dwoma urządzeniami (zaszyfrowany, nie możemy go otworzyć), zgłoszenia, które wysyła nam Stripe, przekaźnik, tokeny push i ich dostarczanie, logi serwera | Opcjonalne konto, opcjonalny przekaźnik i powiadomienia push |
| **Google Cloud KMS** | Klucze, które opakowują sekret podpisujący lub klucz Stripe, który nadal przechowujemy (nigdy sam sekret w postaci jawnej) | Utrzymanie ich nieczytelnymi w spoczynku |
| **Apple** | Twoje logowanie, jeśli używasz logowania przez Apple, oraz powiadomienia push na urządzeniach Apple | Logowanie i push |
| **Serwisy kursów walut** (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`) | Adres IP urządzenia, które pyta o kursy na dany dzień | Pokazywanie kwot w jednej walucie |
| **Stripe** | Dane płatnicze fana, jako niezależny administrator danych; żądania, które aplikacja wykonuje z użyciem klucza artysty, prosto z urządzenia; oraz, dopóki nadal przechowujemy wcześniejszy klucz, żądania, które wykonuje z jego użyciem nasz serwer | Napiwki kartą |
| **Cloudflare** | Adres IP i user-agent każdego, kto wczytuje tę stronę; statystyki odwiedzin opisane wyżej; oraz adres IP fana, na potrzeby testu Turnstile na stronie napiwków. I nasz DNS. | Dostarczanie i ochrona strony, liczenie odwiedzin, trzymanie botów z dala od formularza napiwku |
| **Resend** | Adres e-mail, imię i treść wiadomości, którą wysyłamy do zalogowanego użytkownika | Wysyłanie e-maili od live.tips |
| **GitHub** | Adres IP i user-agent każdego, kto wczytuje tę stronę | Hosting strony |
| **Usługa push Twojej przeglądarki / telefonu** (np. Google dla Chrome) | Token push i treść powiadomienia, jeśli włączyłeś powiadomienia | Dostarczanie powiadomień push |
| **Revolut / MobilePay / Monzo** | Wszystko, co fan robi w ich własnej aplikacji, wraz z tytułem płatności | Te metody płatności |

Nikomu niczego nie sprzedajemy i nie ma nikogo więcej na tej liście.

## Podstawa prawna, jeśli jej potrzebujesz (RODO)

- Prowadzenie konta, o które poprosiłeś, synchronizowanie Twoich własnych danych na Twoje
  własne urządzenia, podłączenie Twojego konta Stripe, przekazywanie zaszyfrowanego klucza
  między Twoimi urządzeniami, przechowywanie wcześniejszego klucza Stripe, dopóki nie
  przejdziesz na nowy, prowadzenie przekaźnika dla artysty, który go włączył, oraz wysłanie
  powiadomienia push, które włączyłeś: **wykonanie umowy** z artystą, art. 6 ust. 1 lit. b).
- W przypadku napiwków fanów i pozostałych płatności, które widzimy na koncie Stripe artysty,
  decyduje artysta, a my działamy dla artysty. Podstawa prawna jest więc podstawą artysty:
  zwykle **prawnie uzasadniony interes**, art. 6 ust. 1 lit. f), polegający na tym, by widzieć
  i ewidencjonować otrzymywane napiwki oraz odnajdywać je wśród swoich płatności. Imię i
  wiadomość są opcjonalne i możesz wnieść sprzeciw. Z płatności, które nie są napiwkami, nie
  zapisujemy niczego.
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
synchronizacji, a bez klucza Stripe na jednym z Twoich urządzeń aplikacja nie może podłączyć
napiwków kartą. Nie podejmujemy wobec Ciebie zautomatyzowanych decyzji, które wywołują skutki
prawne lub w podobny sposób istotnie na Ciebie wpływają.

## Usuwanie rzeczy

To liczy się bardziej niż jakakolwiek obietnica, którą moglibyśmy złożyć, więc oto dokładnie
to, co istnieje dzisiaj.

- **Twój klucz Stripe**: wylogowanie się usuwa go z tego urządzenia. Odłączenie Stripe w
  aplikacji usuwa go z urządzenia, na którym to robisz; Twoje pozostałe urządzenia zachowują
  swoją kopię, dopóki jej tam nie usuniesz albo się nie wylogujesz. Tylko usunięcie klucza w
  Stripe kończy jego działanie wszędzie.
- **Webhook**: gdy odłączasz Stripe, usuwasz zespół albo usuwasz konto na urządzeniu, które
  przechowuje klucz, aplikacja usuwa webhook z Twojego konta Stripe. Dopóki nadal przechowujemy
  wcześniejszy klucz, zamiast niej robi to nasz serwer. Bez klucza nie może tego zrobić ani
  aplikacja, ani serwer, a aplikacja mówi Ci, co zostało w Stripe do usunięcia przez Ciebie.
  Tak czy inaczej usuwamy to, co jest po naszej stronie, i odrzucamy wszystko, co Stripe
  jeszcze wyśle.
- **Bez konta**: usuń swoje profile w aplikacji, a potem ją odinstaluj. Jeśli miałeś stronę
  napiwków, najpierw ją usuń; w przeciwnym razie zostanie usunięta po 90 dniach braku
  aktywności.
- **Zespół**: usunięcie zespołu w aplikacji kasuje dane tego zespołu w chmurze — jego
  ustawienia, jego sekret podpisujący, klucz Stripe, który nadal przechowujemy, jego sesje,
  jego historię napiwków, jego stronę napiwków i jego wpisy w kanale dzwonka — wraz z kopią na
  urządzeniu. Kończy się to wkrótce po usunięciu zespołu.
- **Strona napiwków**: usuń ją lub wygeneruj na nowo w aplikacji, a zostanie natychmiast
  wymazana z przekaźnika, razem z wszystkimi oczekującymi napiwkami.
- **Powiadomienia push**: wyłącz je na urządzeniu, a jego token push zostaje usunięty. Kanał
  dzwonka czyści się wraz z zespołem lub kontem.
- **Urządzenie**: Ustawienia → Bezpieczeństwo wypisują Twoje urządzenia. Możesz któreś
  unieważnić albo wylogować się wszędzie indziej. Wylogowanie się wszędzie indziej kończy
  pozostałe sesje; pojedyncze unieważnione urządzenie zostaje wylogowane, gdy następnym razem
  będzie online, i wtedy usuwany jest jego klucz Stripe. Skradzione urządzenie może zachować
  klucz, więc usuń ten klucz także w Stripe.
- **Całe Twoje konto**: aplikacja usuwa je w ustawieniach logowania Twojego konta, razem ze
  wszystkimi zespołami, stronami napiwków, historią i urządzeniami, które się pod nim znajdują,
  sekretami podpisującymi i każdym kluczem Stripe, który nadal przechowujemy. Twoje pozostałe
  urządzenia same opuszczają potem konto i usuwają jego klucze Stripe: urządzenie z otwartą
  aplikacją wkrótce potem, a urządzenie z zamkniętą aplikacją lub offline wtedy, gdy następnym
  razem otworzysz na nim aplikację, mając połączenie. Jeśli nie możesz dostać się do aplikacji,
  napisz na **[contact@live.tips](mailto:contact@live.tips)**, a zrobimy to ręcznie.
- **Co zostaje na pewien czas**: zapisy techniczne potrzebne do dokończenia usuwania, do tego,
  żeby Twoje pozostałe urządzenia nie zapisywały niczego na usuniętym koncie, i do ignorowania
  powtórzonych komunikatów od Stripe — przez kilka dni, oraz ewentualne kopie zapasowe bazy
  danych — do czasu ich wygaśnięcia. Produkty, ceny, linki próśb o piosenki i płatności na
  własnym koncie Stripe artysty należą do artysty i tam zostają; artysta może wyłączyć te linki
  w Stripe.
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
konta są usuwane w ciągu około godziny,
chyba że strona zostanie wcześniej przeniesiona na konto, a jeśli używasz tylko Stripe i nigdy się nie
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
