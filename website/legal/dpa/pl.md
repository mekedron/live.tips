---
title: Umowa powierzenia przetwarzania danych
description: Gdy fan zostawia artyście imię lub wiadomość, o celu decyduje artysta, a live.tips przetwarza te dane dla niego. Ta umowa określa, co wolno nam robić z tymi danymi, a czego nie, zgodnie z wymogami art. 28 RODO.
updated: 2026-12-30
updated_label: Ostatnia aktualizacja 30 grudnia 2026
---

Ta umowa jest częścią [Warunków korzystania](/pl/terms/). Obowiązuje między **Tobą, artystą**
(administratorem), a **Nikitą Rabykinem**, operatorem live.tips (podmiotem przetwarzającym),
zawsze, gdy dane osobowe Twoich fanów przechodzą przez serwer live.tips. W tej umowie „Twoi
fani” oznaczają także inne osoby, które płacą przez Twoje konto Stripe. Akceptujesz ją razem z
warunkami, w sposób opisany w warunkach. Jeśli używasz tylko Stripe i nie masz konta, nic nie
przechodzi przez nasz serwer i ta umowa nie ma czego obejmować.

## Co przetwarzamy dla Ciebie

| | |
| --- | --- |
| **Cel** | Pokazywanie napiwków i próśb o piosenki na Twoim ekranie, powiadamianie Cię i prowadzenie historii Twoich napiwków |
| **Co z nimi robimy** | Odbieramy, przechowujemy, wyświetlamy, wysyłamy na Twoje urządzenia, usuwamy |
| **Czyje dane** | Twoich fanów i innych osób, które płacą przez Twoje konto Stripe |
| **Jakie dane** | Imię lub pseudonim, wiadomość, kwota, waluta, czas, metoda płatności, numer referencyjny płatności w Stripe, piosenka, o którą poproszono |
| **Płatności, które nie są napiwkami** | Jeśli logujesz się przez Apple lub Google i podłączasz Stripe w aktualnej wersji aplikacji, Stripe zgłasza nam każdą zakończoną sesję płatności (checkout) i każdą udaną płatność na Twoim koncie, wraz z tym, co wie o płacącym. Dopóki nadal przechowujemy klucz Stripe z wcześniejszej wersji aplikacji, nasz serwer także natrafia na te płatności, gdy odczytuje Twoje napiwki, a jeśli ten klucz pozwalał na webhook, zgłasza nam je także Stripe. Odczytujemy je tylko po to, żeby znaleźć Twoje napiwki, i nie zapisujemy niczego z pozostałych. Każda płatność z terminala kartowego liczy się jako napiwek |
| **Jak długo** | Dopóki korzystasz z usługi. Imiona i wiadomości są usuwane po 24 miesiącach. Na stronie napiwków bez konta niedostarczone napiwki są usuwane w ciągu około 70 minut, chyba że strona zostanie wcześniej przeniesiona na konto |

Nie prosimy fanów o dane wrażliwe. Fan może mimo to napisać w wiadomości coś wrażliwego, więc
nie zachęcaj do tego.

## Za co odpowiadasz Ty

Dbasz o to, żeby wolno Ci było zbierać te dane i żeby Twoi fani zostali o tym poinformowani.
Najważniejsze informacje przekazuje im za Ciebie strona napiwków. Osoby, które płacą Ci za coś
innego, nie widzą tej strony, więc informujesz je sam. Strona płatności Stripe wyświetla się w
ramach Twojego własnego konta Stripe. Na pytania fanów o ich dane odpowiadasz Ty, a my
pomagamy.

## Do czego się zobowiązujemy

1. **Twoje polecenia.** Przetwarzamy te dane wyłącznie po to, żeby świadczyć usługę w sposób
   opisany w warunkach, w Polityce prywatności i w Twoich ustawieniach w aplikacji, oraz na inne
   Twoje udokumentowane polecenia, także wtedy, gdy dane trafiają poza UE. Jeśli prawo wymaga
   czegoś innego, najpierw Cię o tym informujemy, chyba że to prawo tego zabrania. Jeśli
   uważamy, że polecenie narusza przepisy o ochronie danych, mówimy Ci o tym.
2. **Poufność.** Każdy, kto ma dostęp do danych, jest zobowiązany do zachowania ich w poufności.
   Dziś jest to jedna osoba, operator.
3. **Bezpieczeństwo.** Dane są szyfrowane podczas przesyłania i w spoczynku. Konta są
   rozdzielone regułami dostępu. Klucz Stripe, który podłączasz w aktualnej wersji aplikacji,
   zostaje na Twoich urządzeniach, a nasz serwer nie może go odczytać. Sekrety podpisujące
   Twoich webhooków oraz klucze Stripe z wcześniejszych wersji aplikacji, które nadal
   przechowujemy, są szyfrowane po raz drugi kluczem przechowywanym w Google Cloud KMS. Kod
   jest publiczny.
4. **Prawa Twoich fanów.** Pomagamy Ci odpowiadać na żądania wglądu w dane, ich sprostowania,
   usunięcia, ograniczenia lub przeniesienia albo zaprzestania ich używania.
5. **Incydenty bezpieczeństwa.** Jeśli dowiemy się o naruszeniu, które dotyczy danych Twoich
   fanów, powiadomimy Cię bez zbędnej zwłoki i przekażemy to, co wiemy. Pomagamy też w Twoich
   obowiązkach dotyczących bezpieczeństwa, zgłaszania naruszeń, oceny skutków i konsultacji z
   organem nadzorczym, w zakresie, na jaki pozwala nasza rola.
6. **Usuwanie.** Gdy usuwasz zespół lub swoje konto, usuwamy ich dane. Jeśli najpierw chcesz
   dostać kopię, poproś nas o nią przed usunięciem. Kopie zapasowe wygasają według własnego
   harmonogramu.
7. **Wykazanie zgodności.** Dajemy Ci informacje potrzebne do sprawdzenia, czy przestrzegamy tej
   umowy. W pierwszej kolejności są to dokumentacja i kod źródłowy. Jeśli to nie wystarczy,
   możesz przeprowadzić audyt zdalnie, samodzielnie lub przez wyznaczonego przez siebie
   audytora, raz w roku, po powiadomieniu nas z 30-dniowym wyprzedzeniem i na własny koszt. Po
   naruszeniu lub na żądanie organu publicznego te ograniczenia nie obowiązują.

## Inne firmy, z których korzystamy

Udzielasz nam ogólnej zgody na korzystanie z innych podmiotów przetwarzających. Dziś dane Twoich
fanów przetwarzają:

| Firma | Do czego | Gdzie |
| --- | --- | --- |
| **Google** (Firebase, Google Cloud) | Baza danych, funkcje serwerowe, klucze szyfrujące, powiadomienia push | UE; powiadomienia push na całym świecie |
| **Cloudflare** | Test antybotowy na stronie napiwków | Cały świat |

Każdą z nich wiążą warunki ochrony danych zapewniające ten sam poziom ochrony, a my nadal
odpowiadamy przed Tobą za to, co robią. Przekazywanie danych poza UE opiera się na Ramach
ochrony danych UE–USA (EU–US Data Privacy Framework) albo na standardowych klauzulach umownych.

O nowej firmie lub zmianie firmy informujemy na tej stronie i w aplikacji **co najmniej 14 dni
przed** rozpoczęciem przez nią pracy. Jeśli się sprzeciwiasz,
powiedz nam o tym albo przed tym terminem przestań korzystać z usługi hostowanej i usuń swoje
dane.

Stripe, Revolut, MobilePay, Monzo oraz firmy, które obsługują Twój telefon lub przeglądarkę,
działają na własnych warunkach, a nie na nasze zlecenie.

## Pozostałe postanowienia

Ta umowa obowiązuje tak długo, jak długo przechowujemy dane Twoich fanów. Stosuje się do niej
części [Warunków korzystania](/pl/terms/) dotyczące odpowiedzialności i prawa właściwego. Nie
ograniczają one niczyich praw wynikających z przepisów o ochronie danych. Jeśli ta umowa i
warunki są ze sobą sprzeczne w kwestii danych osobowych, pierwszeństwo ma ta umowa.

Pytania: **[contact@live.tips](mailto:contact@live.tips)**.
