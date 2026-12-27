---
title: Jak live.tips obchodzi się z pieniędzmi (nijak)
description: Nie ma salda live.tips, nie ma harmonogramu wypłat, nie ma prowizji. Oto architektura, dzięki której te trzy stwierdzenia są nudne, a nie odważne.
slug: jak-live-tips-obchodzi-sie-z-pieniedzmi
---

Każdy słoik na napiwki może umieścić na swojej stronie „0% prowizji". Ciekawsze
pytanie brzmi: co oprogramowanie musiałoby zrobić, żeby *zacząć* pobierać swoją
część, i ile z tego dałoby się zobaczyć.

W przypadku live.tips odpowiedź brzmi: musiałoby zostać zbudowane od nowa. To nie
jest obietnica dotycząca naszych zamiarów, to opis tego, dokąd trafiają pieniądze.

## Pieniądze nigdy przez nas nie przechodzą

Kiedy fan dotyka kwoty na karcie, płatność jest tworzona na **twoim** koncie
Stripe, trafia na **twoje** saldo Stripe i jest wypłacana według **twojego**
harmonogramu Stripe. Jedyną opłatą jest standardowa opłata za przetwarzanie samego
Stripe, którą Stripe pobiera od ciebie bezpośrednio, dokładnie tak, jak zrobiłby
to, gdybyś sam zintegrował Stripe.

Po naszej stronie nie ma żadnego salda, bo pieniądze nigdy do nas nie trafiają. Nie
moglibyśmy zgarnąć procentu, nie budując najpierw tego, co przechowuje pieniądze —
a czegoś takiego nie ma.

Jest tak niezależnie od tego, czy się zalogujesz. Zalogowanie zmienia drogę
*danych*, a nie drogę pieniędzy, i dwa kolejne rozdziały są szczere co do tego, jak
dokładnie.

## Twoje klucze i gdzie mieszkają

Konfiguracja prosi o *ograniczony* klucz API Stripe, a nie o prawdziwy klucz tajny — te
odrzucamy z góry. Ograniczony oznacza, że klucz może robić tylko kilka rzeczy: utworzyć link do
napiwków „zapłać, ile chcesz”, odczytywać płatności na twoim koncie i, jeśli logujesz się przez
Apple lub Google, skonfigurować zgłoszenia, które Stripe nam wysyła. Nie może odczytać twojego
salda, uruchomić wypłat, wystawić zwrotów ani przenieść pieniędzy. *Może* natomiast odczytywać
zapisy płatności, a w nich jest to, co Stripe wie o płacącym, na przykład imię i nazwisko albo
adres e-mail. Gdyby jutro wyciekł, ktoś mógłby tworzyć linki do napiwków na twoim koncie i
czytać te zapisy, dopóki nie unieważnisz klucza. To warto chronić.

**Klucz, który podłączasz, zostaje na twoich własnych urządzeniach, niezależnie od tego, czy
jesteś zalogowany.** Leży w pęku kluczy samego urządzenia, a aplikacja używa go tylko do
rozmowy z `api.stripe.com` przez TLS. W wersji przeglądarkowej nie ma pęku kluczy: klucz leży
we własnej pamięci tej przeglądarki, a to słabsza ochrona, więc używaj jej tylko na urządzeniu,
któremu ufasz. Dopóki używasz tylko Stripe i nie masz konta, żaden serwer live.tips nie widzi
twojego klucza ani twoich napiwków. Aplikacja pobiera wprawdzie publiczne kursy walut i
wczytuje oprogramowanie Firebase od Google, ale ani jedno, ani drugie nie dostaje klucza ani
napiwku.

**Kiedy się logujesz, klucz nadal zostaje u ciebie.** Tablet na scenie dostaje go tylko wtedy,
gdy sam go tam umieścisz: wklejasz go albo skanujesz kod, a klucz wędruje między twoimi dwoma
urządzeniami zaszyfrowany. Po drodze przechodzi przez nasz serwer, a my nie możemy go otworzyć.
Jeśli logujesz się przez Apple lub Google, zamiast klucza dostajemy od Stripe *sekret
podpisujący*. Dowodzi on, że zgłoszenie płatności naprawdę przyszło od Stripe, i nie otwiera
niczego na twoim koncie. Przechowujemy go w postaci zaszyfrowanej. Resztę powiedzmy wprost:
zalogowanie umieszcza serwer live.tips na drodze między Stripe a twoją historią napiwków. Nigdy
pieniądze — dane.

**Wcześniejsze wersje robiły to inaczej.** Przenosiły klucz zalogowanego artysty na nasz
serwer. Jeśli podłączyłeś Stripe w ten sposób, klucz nadal tam jest, zaszyfrowany (klucz
AES-256 osobny dla każdego sekretu, sam opakowany przez Google Cloud KMS), a nasze funkcje
używają go tylko do rozmowy ze Stripe w twoim imieniu. Znika, gdy podłączysz nowy klucz w
aktualnej wersji aplikacji. Aplikacja poprosi cię o to i pokaże dzień, po którym usuwamy
klucze, które pozostały.

## Serwery i czego nie potrafią

Są dwa i oba są minimalne.

**Przekaźnik** istnieje, bo Revolutem, MobilePay i Monzo nie da się sterować z
przeglądarki tak jak Stripe. Jest używany, nawet jeśli nie masz konta. Ich
włączenie uruchamia garstkę funkcji Firebase serwujących twoją stronę napiwków pod
adresem `tip.live.tips`. Przechowuje publiczny profil twojej strony napiwków —
wyświetlaną nazwę i identyfikatory płatności, które zdecydowałeś się opublikować —
a w przypadku strony, za którą nie stoi żadne konto, nie prowadzi żadnej historii
napiwków: napiwek czeka tylko do chwili, aż pokaże go twoje sceniczne urządzenie, a
to, po co nikt nie wrócił, zostaje sprzątnięte w ciągu około 70 minut. Nie widzi
pieniędzy i samoczynnie usuwa się po 90 dniach bezczynności. Jeśli używasz tylko
Stripe i nigdy się nie logujesz, przekaźnik nigdy nie widzi napiwku.

**Część związana ze Stripe** istnieje dopiero wtedy, gdy zalogujesz się przez Apple lub Google.
Stripe zgłasza płatności na twoim koncie na nasz adres, więc twoje napiwki docierają na
wszystkie twoje urządzenia, także te, które przyszły między koncertami. Obejmuje to też
płatności, które nie są napiwkami: odczytujemy te zgłoszenia, żeby je odróżnić, i niczego z
nich nie zapisujemy. Płatności na terminalu kartowym wszystkie liczą się jako napiwki. To kopia
zdarzenia, a nie kopia pieniędzy. Nie może ruszyć ani centa. (Konto gościa nie ma takiego
adresu: jego urządzenie samo pyta Stripe i zapisuje napiwki na koncie.)

Żaden z serwerów nie może pobrać prowizji, bo żaden nie znajduje się nigdzie w
pobliżu pieniędzy. Najwięcej, co któryś może zrobić, to zawieść — a konfiguracja
oparta wyłącznie na Stripe, bez konta, nie zależy od żadnego z nich.

## Konto, którego nie musisz zakładać

Aplikacja nadal startuje w profilu żyjącym wyłącznie na urządzeniu, tak jak było
zawsze: twój słoik na napiwki, twój klucz i twoja historia napiwków są na
urządzeniu. (Jeśli włączysz Revolut, MobilePay lub Monzo, opisany wyżej przekaźnik
przechowuje także twoją stronę napiwków.) Nie ma się do czego zapisywać.

Zalogowanie się — przez Apple, przez Google albo jako gość — jest teraz możliwe i istnieje z
jednego powodu: drugie urządzenie. Jeśli tablet na scenie i telefon w twojej kieszeni mają
pokazywać ten sam wieczór, coś musi znaleźć się między nimi, a tym czymś jest Firestore, baza
danych Google. Mieszkają tam twoje zespoły, ustawienia i historia napiwków — łącznie z imionami
i wiadomościami fanów. Klucz Stripe, który podłączasz, tam nie mieszka. Żaden inny użytkownik
nie może odczytać twojego kąta. My jako operator technicznie możemy i korzystamy z tego dostępu
wyłącznie do prowadzenia, zabezpieczania i naprawiania usługi. Imiona i wiadomości są usuwane
po 24 miesiącach. Samo logowanie, Firebase Authentication, jest przetwarzane w Stanach
Zjednoczonych.

To realna zmiana w opowieści o prywatności i zasługuje na to, by powiedzieć ją
wprost, a nie zostawić do odkrycia: bez konta i tylko ze Stripe żaden serwer
live.tips nie widzi napiwku; z kontem nasz serwer je przechowuje. Pełną listę
zawiera [Polityka prywatności](/pl/privacy/). To cena drugiego urządzenia i tylko
od ciebie zależy, czy ją zapłacisz, czy odmówisz. Czego to nigdy nie dotyka, to
pieniądze — konto przenosi twoje dane, a nie twoje saldo, i nadal nie pobieramy
żadnej prowizji.

## Dlaczego nie powinieneś wierzyć nam na słowo

Wszystko powyższe da się sprawdzić. Kod źródłowy jest na licencji MIT i jest
publiczny, a strona to statyczna kompilacja wdrażana przez GitHub Actions na GitHub
Pages — żadnej ukrytej infrastruktury, nic skompilowanego za zamkniętymi drzwiami.
Otwórz zakładkę sieci podczas demonstracyjnego napiwku i przeczytaj żądania.

To jest właśnie prawdziwe twierdzenie o produkcie. Nie to, że masz nam ufać, ale że
możesz to sprawdzić.
