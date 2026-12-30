---
title: Datenschutzerklärung
description: live.tips setzt keine eigenen Cookies, hat keine Werbung und kein websiteübergreifendes Tracking, nur eine einfache Besuchsstatistik ohne Cookies, und funktioniert ganz ohne Konto. Wenn du dich anmeldest, steht hier genau, was gespeichert wird, wo, von wem und wie lange.
updated: 2026-12-30
updated_label: Zuletzt aktualisiert am 30. Dezember 2026
---

live.tips ist ein quelloffenes Trinkgeldglas für Künstlerinnen und Künstler. Betrieben wird
es von **Nikita Rabykin**, einem einzelnen Entwickler in Finnland, nicht von einem Unternehmen. Wenn
dich etwas von dem Folgenden bewegt, schreib an
**[contact@live.tips](mailto:contact@live.tips)** — unter dieser Adresse sitzt ein Mensch.

Diese Erklärung ist auch dort ehrlich, wo es langweilig wird. Uns ist es lieber zu sagen
„wir behalten deinen Namen, solange du die Band behältst", als zu behaupten, wir behielten
gar nichts, und damit falsch zu liegen.

## Die Kurzfassung

- **Ein Konto ist optional.** Die App funktioniert ganz ohne Konto, und das ist weiterhin
  der Normalfall. Wenn du deine Bands und deine Historie auf einem zweiten Gerät haben
  willst, kannst du dich anmelden — und dann liegt ein Teil davon auf einem Server, und mehr
  davon als früher. Was wovon, steht weiter unten.
- **Wir setzen keine Cookies.** Cloudflare, das die Seite schützt, kann ein unbedingt
  erforderliches Sicherheits-Cookie setzen. Stripes eigene Zahlungsseiten verwenden die Cookies
  von Stripe.
- **Eine einfache Besuchsstatistik, mehr nicht.** Wir nutzen Cloudflare Web Analytics, um
  ungefähr zu sehen, wie viele Menschen die Seite besuchen. Es setzt keine Cookies und folgt
  dir nicht auf andere Websites. Werbung gibt es keine.
- **Wenn du dich anmeldest, können wir deine E-Mail-Adresse sehen.** Mit „Anmelden mit Apple"
  kannst du sie verbergen. Wir nutzen sie nur, um dir etwas zum Dienst selbst zu schreiben,
  niemals für Marketing.
- **Wir fassen dein Geld nie an.** Trinkgeld geht direkt vom Fan auf das eigene Stripe-,
  Revolut-, MobilePay- oder Monzo-Konto des Künstlers. Es gibt kein live.tips-Guthaben,
  niemals.
- **Ohne Konto und nur mit Stripe erreichen dein Schlüssel und deine Trinkgelder nie einen
  live.tips-Server.** Meldest du dich an, laufen deine Trinkgelder über uns, damit wir sie auf
  deine anderen Geräte bringen können. Das ist der ehrliche Preis der Anmeldung, und weiter
  unten steht er in voller Länge.
- **Ein Stripe-Schlüssel, den du in der aktuellen App verbindest, bleibt auf deinen Geräten,**
  ob angemeldet oder nicht. Unser Server kann ihn nicht lesen. Schlüssel, die angemeldete
  Künstler in einer früheren Version verbunden haben, liegen weiterhin auf unserem Server,
  verschlüsselt, bis der Künstler umstellt oder wir sie löschen. Siehe *Stripe-Schlüssel, die
  wir noch verwahren*.
- **Push-Benachrichtigungen sind neu, optional und nur für angemeldete Konten.** An ein
  Gerät, das sie nie eingeschaltet hat, wird nichts gepusht, und an ein Gerät ohne Konto wird
  überhaupt keine gesendet.
- Die Server, die wir betreiben, laufen auf Googles Firebase. Sie existieren für den Fall,
  dass ein Künstler Revolut, MobilePay oder Monzo einschaltet — oder dass er sich anmeldet. Die
  Anmeldung selbst (Firebase Authentication) wird in den **Vereinigten Staaten** verarbeitet.

## Wer wofür verantwortlich ist

- **Wir sind der Verantwortliche** (derjenige, der entscheidet, warum und wie Daten verwendet
  werden) für Konten und Geräte, für Sicherheit und Missbrauchsschutz, für die Besuchsstatistik
  und für E-Mails zum Dienst.
- **Der Künstler ist der Verantwortliche für die Trinkgelder seiner Fans**: die Namen,
  Nachrichten, Beträge und Songwünsche. Dasselbe gilt für die anderen Zahlungen, die Stripe uns
  aus dem Konto des Künstlers meldet. Wir verarbeiten beides für den Künstler, als sein
  Auftragsverarbeiter, nach unserem [Auftragsverarbeitungsvertrag](/de/dpa/). Wenn du Fan bist
  oder den Künstler für etwas anderes bezahlt hast, ist es der Künstler, der für deine Daten
  einsteht. Du kannst dich an den Künstler oder an uns wenden; was den Künstler betrifft,
  leiten wir weiter, und wir helfen ihm bei der Antwort.

## Diese Website

Die Seite ist statisch und wird auf **GitHub Pages** gehostet. Als Hoster erhält GitHub die
IP-Adresse und den Browser-User-Agent aller, die eine Seite laden — das ist ganz gewöhnliches
Webserver-Logging, es passiert, bevor irgendein Code von uns läuft, und wir können es nicht
abschalten. GitHub verarbeitet diese Daten nach seiner eigenen
[Datenschutzerklärung](https://docs.github.com/en/site-policy/privacy-policies/github-privacy-statement).
Wir lesen diese Logs nicht, und GitHub zeigt sie uns auch nicht.

Ausgeliefert wird die Seite über **Cloudflare**, das deshalb ebenfalls die IP-Adresse und den
Browser-User-Agent jeder Anfrage sieht und bösartigen Datenverkehr herausfiltert. Um Menschen von
Bots zu unterscheiden, kann Cloudflare eine kleine Prüfung in deinem Browser ausführen und ein
**unbedingt erforderliches Sicherheits-Cookie** setzen (etwa `cf_clearance` oder `__cf_bm`). Wir
können daraus nichts über dich ablesen.

Abgesehen von Cloudflares eigenen Skripten für Sicherheit und Geschwindigkeit laden diese Seiten
**genau eine Sache von jemand anderem**:
das kleine Skript von Cloudflare Web Analytics, das weiter unten beschrieben ist. Schriften,
Icons und Bilder kommen von live.tips selbst. Es gibt kein Google Analytics, keinen
Tag-Manager, kein Werbe-Pixel, kein eingebettetes Widget.

### Besuchsstatistik

Wir nutzen **Cloudflare Web Analytics**, weil wir wissen wollen, ob dieses Projekt überhaupt
jemand nutzt. Es läuft auf dieser Website und in der **Browser-Version** der App, die unter
derselben Adresse ausgeliefert wird. Es sagt uns, in Summen: wie viele Besuche es gab, welche
Seiten geöffnet wurden, von welcher Website ein Besuch kam, das Land, die Art von Browser,
System und Gerät und wie schnell die Seiten geladen haben. Auf den Trinkgeldseiten, die Fans
unter `tip.live.tips` öffnen, ist es nicht eingebaut.

Es setzt keine Cookies, speichert nichts in deinem Browser und verfolgt dich nicht über andere
Websites hinweg. Wir verknüpfen diese Statistik nicht mit deinem Konto, und sie enthält
niemals deine Trinkgelder, deinen Stripe-Schlüssel oder irgendetwas, das du eintippst. Wenn du
lieber nicht mitgezählt werden möchtest, stoppt ein Inhaltsblocker, der
`cloudflareinsights.com` blockiert, die Zählung, und alles funktioniert weiterhin.

Die Seiten dieser Website speichern **zwei Werte im `localStorage` deines Browsers**, beide von dir
gesetzt, beide nur von dieser Adresse aus lesbar, und keiner wird jemals irgendwohin gesendet (die
Browser-Version der App speichert mehr; siehe *Modus eins*):

| Schlüssel | Was er sich merkt |
| --- | --- |
| `lt-landing-theme` | ob du helle, dunkle oder automatische Farben gewählt hast |
| `lt-langbar-dismissed` | dass du das Banner „auch in deiner Sprache verfügbar" geschlossen hast |

Wenn du den Browserspeicher leerst, sind sie weg. Sie sind keine Cookies, sie werden nicht
geteilt, und sie identifizieren niemanden.

## Die App hat zwei Modi, und dieser Unterschied ist die ganze Geschichte

Alles Weitere hängt an einer einzigen Frage: **Hast du dich angemeldet?**

### Modus eins — kein Konto. Weiterhin der Normalfall, weiterhin unverändert.

Die App läuft **auf dem eigenen Gerät des Künstlers**, und alles, was sie weiß, liegt dort:

- Der **eingeschränkte Stripe-Schlüssel** wird im Schlüsselbund des Geräts gespeichert
  (iOS/macOS Keychain, Android Keystore) und ausschließlich an `api.stripe.com` gesendet. **In der
  Browser-Version gibt es keinen Schlüsselbund:** Der Schlüssel liegt im eigenen Speicher dieses
  Browsers, und der schützt schwächer. Nutze die Browser-Version nur auf einem Gerät, dem du
  vertraust, und nimm lieber eine installierte App, wo du kannst.
- **Trinkgeld-Historie, Session-Historie, das Ziel, die Songwunsch-Liste und die
  App-Einstellungen** werden im lokalen Gerätespeicher abgelegt. Dazu gehören die Namen und
  Nachrichten, die Fans ihrem Trinkgeld beilegen.
- **Entferne deine Profile in der App, bevor du sie deinstallierst.** Auf Apple-Geräten kann der
  Schlüssel nach einer Deinstallation im Schlüsselbund bleiben, und unter Android kann dein eigenes
  Google-Backup die Daten der App enthalten. Du kannst den Schlüssel außerdem jederzeit in Stripe
  widerrufen. Bei uns gibt es kein Cloud-Backup.

**Nur mit Stripe bekommen wir nichts davon jemals zu sehen.** Wenn du Revolut, MobilePay oder Monzo
einschaltest, wird auf unserem Server eine Trinkgeldseite angelegt, siehe *Das Relay*. Die App selbst
wird ohne Analyse-SDK, ohne
Crash-Reporter und ohne Werbecode ausgeliefert — gar keinen, auch keinen deaktivierten. Die
einzige Ergänzung betrifft die **Browser-Version**: Dort enthält die Seite, die die App lädt,
die unter *Diese Website* beschriebene Besuchsstatistik. (Push-Benachrichtigungen gibt es
zwar, aber sie sind eine Funktion für Angemeldete und bleiben aus, bis du sie einschaltest —
siehe *Modus zwei*. An ein Gerät ohne Konto wird nie eine gesendet.)

Drei Klarstellungen, damit das hier exakt stimmt:

- Die App holt einmal täglich **Währungskurse** von öffentlichen Kurs-APIs
  (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`). Das sind schlichte
  Anfragen nach einer öffentlichen Kursliste. Sie enthalten keine Information über dich, den
  Künstler oder irgendein Trinkgeld — aber wie jede Webanfrage geben sie deine IP-Adresse an
  diese Dienste preis.
- Wenn du die **Browser-Version** der App nutzt, lädt dein Browser sie von unserem statischen
  Hoster herunter, und die Besuchsstatistik gilt auch dort (siehe *Diese Website* oben).
- Die App enthält Googles Software **Firebase**, die mit der App startet, auch wenn du dich nie
  anmeldest. Die Browser-Version lädt diese Software und die Engine, die die App zeichnet, von
  Googles Servern (`gstatic.com`), daher sieht Google deine IP-Adresse. Trinkgelder oder
  den Stripe-Schlüssel erhält sie nicht.

### Modus zwei — du hast dich angemeldet. Dann verlassen manche Daten das Gerät, mit Absicht.

Sich anzumelden ist eine bewusste Handlung. Niemand meldet dich nebenbei an, und nichts an
der App hört auf zu funktionieren, wenn du es nie tust. Du meldest dich an, weil du ein
zweites Gerät willst: das Telefon in der Tasche und das Tablet auf der Bühne, die denselben
Abend zeigen, dieselben Bands, dieselbe Historie.

Das geht nur, wenn ein Server sie hält. **Also hält er sie, und das ist der ehrliche Preis
für das zweite Gerät.**

Dieser Server ist **Firebase**, und das ist Google. Es gibt drei Wege zu einem Konto:

- **Anmelden mit Apple** oder **Anmelden mit Google** — Firebase Auth erhält, was der
  Anbieter herausgibt: eine Benutzer-ID (uid) und meistens eine E-Mail-Adresse und einen
  Namen. (Bei Apple kannst du deine E-Mail verbergen; Apple gibt uns dann stattdessen eine
  Weiterleitungsadresse und übergibt deinen Namen nur bei der allerersten Anmeldung.)
- **Ein Gastkonto** — ein anonymes Konto ohne E-Mail und ohne Namen. Es synchronisiert und es
  lässt sich widerrufen, aber wenn du das Gerät verlierst, gibt es nichts, womit man es
  wiederherstellen könnte. Es ist eine uid und sonst nichts. Kartentrinkgelder funktionieren
  für einen Gast anders, siehe *Dein Stripe-Schlüssel, wenn du dich anmeldest*, und ein
  Gastkonto bekommt keine Push-Benachrichtigungen.

**Wir können diese E-Mail-Adresse und diesen Namen sehen.** Sie stehen in unserer
Firebase-Konsole, in der Liste der Konten. Wir nutzen sie, um dein Konto zu betreiben und um
dir, selten, etwas zum Dienst selbst zu schreiben: zu einem Problem, das dich betrifft, zu
einer wichtigen Änderung oder zu der Frage, ob es den Dienst weiter geben soll. Wir
verschicken weder Marketing noch Newsletter, und wir geben die Adresse an niemanden weiter
außer an die Unternehmen, die die Nachricht für uns befördern (siehe *Wer was verarbeitet*).
Wenn du solche E-Mails nicht möchtest, antworte einfach mit einem kurzen Hinweis, und wir
hören damit auf.

Sobald du angemeldet bist, bekommt das Konto seine eigene private Ecke in Googles Datenbank
**Cloud Firestore**, unter `users/<your uid>/`. Die Sicherheitsregeln geben diese Ecke
dieser uid **und sonst niemandem** — kein anderes Konto kann sie lesen, auch nicht durch
Raten von URLs. Darin liegen:

| Was | Warum es dort liegt |
| --- | --- |
| Deine **Bands** — Namen, das Land, in dem du bezahlt wirst, Einstellungen für Trinkgeldglas und Zahlungsmethoden, Plakattext, Ziele und deine **Songwunsch-Liste** | damit eine Band auf jedem Gerät existiert, an dem du dich anmeldest |
| Der **Zustand der Stripe-Verbindung jeder Band** — Test- oder Live-Modus, die Art und die letzten vier Zeichen des Schlüssels (`rk_live_…wxyz`), wann du verbunden hast, unsere ID für die Verbindung, Stripes ID für den Webhook und wann Stripe uns zum ersten Mal erreicht hat | damit jedes Gerät anzeigen kann, ob Kartentrinkgelder verbunden sind |
| Eine **Liste der gespeicherten Kartentrinkgelder** — Stripes ID jedes Trinkgelds, wo in deiner Historie es steht und wann wir es gespeichert haben, ohne Namen und ohne Nachrichten | damit ein Trinkgeld, das zweimal gemeldet wird, nur einmal gespeichert wird |
| **App-Einstellungen**, einschließlich deiner Benachrichtigungseinstellungen | damit ein Gerät, das du hinzufügst, schon eingerichtet ist |
| **Session-Aufzeichnungen und Trinkgeld-Historie** — einschließlich **der Namen und Nachrichten, die Fans ihrem Trinkgeld beilegen**, und **jedes Songs, den ein Fan gewünscht hat** | weil genau diese Historie das ist, was du auf dem anderen Gerät sehen wolltest |
| Die **Live-Session**, die gerade läuft | damit ein zweiter Bildschirm zum heutigen Set dazustoßen kann |
| Deine **Geräte** — der Name, den jedes sich selbst gibt („Nikitas iPhone"), Plattform und Modell, seine Oberflächensprache, ob es ein Gerät des Veranstaltungsorts ist, für welche Bands es einen Stripe-Schlüssel hat und die letzten vier Zeichen dieses Schlüssels, ob es einen Code scannen kann, die ID der letzten Übertragung eines Schlüssels auf dieses Gerät, wann es zuerst und zuletzt gesehen wurde, und (falls du Benachrichtigungen eingeschaltet hast) ein **Push-Token** | damit Einstellungen → Sicherheit sie auflisten kann, damit die App dir sagen kann, wo dein Schlüssel ist, damit sie den Schlüssel auf ein anderes Gerät übertragen kann, damit eine Benachrichtigung das richtige Gerät in der richtigen Sprache erreicht und damit du eines widerrufen kannst |
| Ein kleines **Profildokument** — der Kontoname, den du gewählt hast, über welchen Anbieter du dich angemeldet hast, welche Fassung der Bedingungen du akzeptiert hast, in welcher Sprache und wann, und wann die App dir erstmals eine Änderung daran angezeigt hat | damit der Kontowechsler es beschriften kann und damit wir wissen, welche Bedingungen für dich gelten |
| Die **Anmeldearten, die du behalten hast,** als du sie zuletzt in „Sign out everywhere else“ ausgewählt hast — die ID, die Google oder Apple deinem Konto gegeben hat, und seit wann sie gilt | damit nur diese dein Konto öffnen können |
| Ein **Glocken-Feed** — eine begrenzte Liste jüngster Trinkgelder und Songwünsche, die eingingen, während kein Set lief | damit du nachholen kannst, was du verpasst hast |

Und jetzt das Wichtige, ganz nüchtern: **Ohne Konto und nur mit Stripe erreichen Name und
Nachricht eines Fans niemals unseren Server. Mit Konto liegen sie auf Googles Servern unter der
uid des Künstlers, als Teil der eigenen synchronisierten Historie dieses Künstlers**, und — wie
die nächsten Abschnitte erklären — **schreibt sie jetzt meistens unser Server dorthin.** Kein
anderes Konto kann sie lesen, und es wird nichts daraus abgeleitet. Als Betreiber haben wir
technischen Zugriff auf die Datenbank, und wir nutzen ihn nur, um den Dienst zu betreiben, zu
sichern und zu reparieren. Die Namen und Nachrichten werden nach **24 Monaten** entfernt; die
Beträge bleiben, solange die Band besteht.

Meldest du dich ab, kehrt das Gerät in den lokalen Modus zurück. Die Daten des Kontos werden
dadurch nicht gelöscht — siehe *Dinge löschen* weiter unten.

#### Dein Stripe-Schlüssel, wenn du dich anmeldest

**Ein Schlüssel, den du in der aktuellen App verbindest, bleibt auf deinen Geräten.** Die App
speichert ihn auf dem Gerät, auf dem du ihn einfügst, und nutzt ihn nur, um mit Stripe zu
sprechen. Unser Server kann ihn weder lesen noch verwenden. Der Schlüssel läuft nur dann über
unseren Server, wenn du ihn auf ein anderes Gerät überträgst, und dann ist er verschlüsselt und
wir können ihn nicht öffnen. Das gilt mit Konto, als Gast und ohne Konto.

- **In einer installierten App** liegt der Schlüssel im Schlüsselbund des Geräts.
- **In einem Browser liegt der Schlüssel eines angemeldeten Künstlers jetzt ebenfalls im
  eigenen Speicher dieses Browsers.** Das schützt schwächer als ein Schlüsselbund: Ein
  schädliches Skript auf unserer Seite könnte ihn lesen. Nutze die Browser-Version nur auf
  einem Gerät, dem du vertraust, und nimm lieber eine installierte App, wo du kannst.
- **Ein anderes Gerät bekommt den Schlüssel nur, wenn du ihn dorthin bringst,** indem du ihn
  einfügst oder überträgst, siehe unten. Auch ein Gerät ohne den Schlüssel führt Sets durch und
  zeigt deine Trinkgelder.
- **Ein Gerät des Veranstaltungsorts bekommt nie einen Schlüssel.**

#### Was wir anstelle des Schlüssels aufbewahren

Wenn du mit Apple oder Google angemeldet bist, richtet die App einen **Webhook** in deinem
Stripe-Konto ein, damit Kartentrinkgelder alle deine Geräte erreichen. Das ist eine Adresse auf
unserem Server, an die Stripe Zahlungen meldet. Für jede Band bewahren wir auf:

- das **Signaturgeheimnis** des Webhooks. Es beweist, dass eine Meldung wirklich von Stripe
  kommt. Es gewährt keinen Zugriff auf dein Stripe-Konto. Wir speichern es verschlüsselt (ein
  eigener AES-256-Schlüssel je Geheimnis, der seinerseits von Google Cloud KMS umschlossen
  wird);
- die **IDs** deines Kontos, der Band, des Webhooks und des Webhooks, den er ersetzt hat, und
  ob er im Test- oder im Live-Modus ist;
- die IDs deines **Trinkgeld-Links** und deiner **Songwunsch-Links**, frühere eingeschlossen,
  mit den Songtiteln, damit wir ein Trinkgeld erkennen können;
- eine zufällige **Kennung**, die zeigt, welche deiner Bands sich ein Stripe-Konto teilen,
  damit eine Zahlung am Kartenlesegerät nur einmal gezählt wird;
- **wann** du verbunden hast, wann Stripe uns zum ersten Mal erreicht hat und wie weit wir beim
  Auflisten deiner älteren Trinkgelder gekommen sind.

Kein Konto kann diesen Eintrag lesen, nicht einmal deines. Die Teile, die deine App braucht,
stehen in der Tabelle oben. Der Eintrag verschwindet, wenn du Stripe trennst, die Band
entfernst oder das Konto löschst.

**Ein Gastkonto hat keinen Webhook, und sobald der Schlüssel eines Gasts nur noch auf dessen
Gerät liegt, führen wir für ihn keinen solchen Eintrag.** Kartentrinkgelder kommen nur an,
während die App auf dem Gerät geöffnet ist, das den Schlüssel hat. Dieses Gerät fragt Stripe
selbst ab und speichert die Trinkgelder im Konto des Gasts. Dasselbe gilt für einen
angemeldeten Künstler, dessen Schlüssel keine Webhooks zulässt, bis er einen neuen erstellt.

#### Was Stripe uns meldet, auch wenn es kein Trinkgeld ist

Ein Webhook lässt sich nicht auf Trinkgelder beschränken. **Stripe meldet uns jeden
abgeschlossenen Bezahlvorgang und jede erfolgreiche Zahlung auf deinem Stripe-Konto,** auch
solche, die nichts mit live.tips zu tun haben. Eine solche Meldung kann enthalten, was Stripe
über den Zahler weiß, etwa einen Namen, eine E-Mail-Adresse, einen Betrag und die letzten
Ziffern einer Karte.

Unser Server liest jede Meldung, um festzustellen, ob es ein Trinkgeld ist. **Ein Trinkgeld**
ist eine Zahlung über einen deiner live.tips-Links oder eine Zahlung an einem Kartenlesegerät.
Zahlungen am Kartenlesegerät enthalten nichts, was ein Trinkgeld von einem Verkauf
unterscheidet, deshalb **zählt jede einzelne davon als Trinkgeld**, ohne Namen. Wenn die App
zum ersten Mal frühere Trinkgelder nachholt, schaut sie höchstens bis zwei Tage vor dem
Zeitpunkt zurück, an dem du die Band erstellt hast. Deshalb können auch Verkäufe am
Kartenlesegerät aus der Zeit, bevor du Stripe verbunden hast, als Trinkgelder erscheinen. Wenn
du mit einem Kartenlesegerät auch Dinge verkaufst, nutze dafür ein eigenes Stripe-Konto.

**Von allem anderen speichern wir nichts:** keinen Namen, keinen Betrag, keine Kopie der
Meldung und keinen Log-Eintrag mit ihrem Inhalt.

Während du verbindest, meldet Stripe auch eine Änderung an deinem Zahlungslink. Die App nimmt
diese Änderung vor, um die Verbindung zu testen, und die Meldung enthält nichts über einen
Zahler.

#### Den Schlüssel auf ein anderes Gerät übertragen

Du kannst den Schlüssel zwischen zwei Geräten übertragen, die in deinem Konto angemeldet sind.
Das eine zeigt einen Code, das andere scannt ihn. **Der Schlüssel läuft verschlüsselt über
unseren Server, und wir können ihn nicht öffnen:** Was ihn öffnet, steckt nur in dem Code auf
dem Bildschirm, und das erreicht uns nie. Solange die Übertragung offen ist, halten wir
außerdem die IDs der Band und des Geräts, das angefragt hat. Der verschlüsselte Schlüssel kann
fünf Minuten lang abgerufen werden, und nur von deinem Konto aus. Der Eintrag wird gelöscht,
wenn das andere Gerät den Schlüssel hat, andernfalls innerhalb von etwa 15 Minuten.

#### Stripe-Schlüssel, die wir noch verwahren

Frühere Versionen der App haben den Schlüssel eines angemeldeten Künstlers oder eines Gasts
auf unseren Server verschoben. Wenn du Stripe auf diese Weise verbunden hast, gilt
Folgendes, bis du umstellst, längstens bis zum 15. Januar 2027:

- **Der Schlüssel liegt weiterhin auf unserem Server,** auf dieselbe Weise verschlüsselt wie
  das Signaturgeheimnis. Kein Konto kann ihn zurücklesen, nicht einmal deines. Unser Server
  kann ihn entschlüsseln.
- **Wir nutzen ihn nur, um für dich Stripe zu erreichen:** um deine Trinkgeld-Links und
  Songwunsch-Links zu erstellen und zu ändern, um deine Trinkgelder zu lesen und um einen
  Webhook zu verwalten, wo der Schlüssel einen zulässt. Deine App erreicht Stripe dafür über
  unseren Server.
- **Zusammen mit dem Schlüssel bewahren wir** die IDs deines Kontos und der Band auf sowie
  deinen Trinkgeld-Link und deine Songwunsch-Links mit den Songtiteln. Wenn der Schlüssel einen
  Webhook zuließ, bewahren wir auch dessen ID und Signaturgeheimnis auf.
- **Wenn wir deine Trinkgelder lesen, stößt unser Server auch auf die anderen Zahlungen auf
  deinem Stripe-Konto.** Wir speichern nichts davon.
- **Unser Server nimmt keine neuen Schlüssel an.** Eine frühere Version der App kann keinen
  Schlüssel mehr verbinden. Lade die Seite neu oder aktualisiere die App, um Stripe zu
  verbinden; der neue Schlüssel bleibt dann auf deinem Gerät.

**Wie das endet.** Die App wird dich bitten, in Stripe einen neuen Schlüssel zu erstellen,
der dann auf deinem Gerät bleibt. **Der letzte Tag dafür ist der 14. Januar 2027**, für alle
derselbe Tag. **Sobald dein neuer Schlüssel verbunden ist, löschen wir unsere Kopie des
alten.** Lösche den alten Schlüssel auch in Stripe; die App zeigt dir, welcher es ist.

**Wenn du nicht rechtzeitig umstellst, löschen wir den gespeicherten Schlüssel am 15. Januar
2027.** Bis er gelöscht ist, bleibt der Schlüssel verschlüsselt, und wir nutzen ihn nur wie
oben beschrieben. Fans können dich weiterhin bezahlen, aber Kartentrinkgelder kommen
möglicherweise nicht mehr in der App an, bis du einen neuen Schlüssel verbindest. Wir
behalten die Aufzeichnung der Trinkgeld-Links der Band, ohne den Schlüssel, damit deine
Links noch erkannt werden, wenn du zurückkommst.

#### Was sich durch die Anmeldung ändert

Ohne Beschönigung gesagt: **Bei einem angemeldeten Konto steht ein live.tips-Server im Pfad
zwischen Stripe und deiner Historie.** Wir fassen das Geld weiterhin nie an — ein
Kartentrinkgeld wird auf deinem Stripe-Konto angelegt, landet in deinem Stripe-Guthaben und
wird nach deinem Stripe-Zeitplan ausgezahlt. Was die Anmeldung ändert, ist der *Daten*pfad,
nicht der *Geld*pfad. Meldest du dich nie an, trifft nichts davon zu, und die App spricht
weiterhin direkt mit `api.stripe.com` und mit sonst niemandem.

#### Ein Gerät per QR-Code hinzufügen

Um ein Gerät hinzuzufügen, zeigst du einen QR-Code von einem Gerät, das bereits angemeldet ist.
Der Code ist zufällig, **nur einmal verwendbar und läuft nach zwei Minuten ab**, und das neue
Gerät bekommt nichts, bevor du auf dem alten auf *bestätigen* tippst. Solange dieser Handshake
offen ist, halten wir den Code, den Namen, den das neue Gerät sich gegeben hat, und seine
Plattform — und der Eintrag wird gelöscht, wenn er abläuft. Ein abfotografierter QR-Code ist
ohne deinen bestätigenden Tipp wertlos. Beim Hinzufügen eines Geräts bekommt es nie deinen
Stripe-Schlüssel.

## Songwünsche

Eine Band kann **Songwünsche** einschalten: Fans wählen dann einen Song aus der Liste des
Künstlers und zahlen optional, um ihn in der Warteschlange nach oben zu schieben. Ein Wunsch
ist einfach ein Trinkgeld, das zusätzlich trägt, **welcher Song** gewünscht wurde — also
gelten derselbe Name und dieselbe Nachricht, die ein Fan einem Trinkgeld beilegen kann, auch
hier, und er wird genau wie jedes andere Trinkgeld gespeichert und aufbewahrt (siehe unten).
Die öffentliche Warteschlange, die ein Fan sieht, zeigt nur **Summen je Song** — wie viel ein
Song eingebracht hat und wo er steht — und enthält **keine Fan-Namen**. Ohne Konto liegen die
gesamte Songwunsch-Liste und ihre Historie nur auf dem Gerät.

## Push-Benachrichtigungen

Wenn du angemeldet bist, kann die App dir eine **Push-Benachrichtigung** senden — aber nur,
wenn du sie pro Gerät einschaltest, und erst, nachdem das Betriebssystem deines Geräts die
Erlaubnis erteilt hat. Sie existiert für eine einzige Sache: ein Trinkgeld oder einen
Songwunsch, der eintrifft, **während du gerade kein Set spielst**, damit du von dem Trinkgeld
erfährst, das du sonst verpasst hättest. Ein Trinkgeld, das eintrifft, während deine Bühne
live ist, sendet nichts — du siehst es ohnehin schon.

Es gibt eine Ausnahme. Wenn unser Server deinen Stripe-Schlüssel noch verwahrt, senden wir
dir außerdem **eine** Erinnerung, und zwar vor dem letzten Tag, an dem du einen neuen
Schlüssel erstellen kannst, der auf deinem Gerät bleibt. Sie geht an jedes Gerät, auf dem du
Benachrichtigungen eingeschaltet hast. Wir vermerken in deinem Konto, wann wir sie gesendet
haben, damit du sie nicht zweimal bekommst. Der Vermerk wird mit deinem Konto gelöscht.

- Um eine Push-Nachricht zuzustellen, braucht Googles **Firebase Cloud Messaging (FCM)** ein
  **Push-Token** für das Gerät. Auf Apple-Geräten läuft die Nachricht zusätzlich über Apple. Wir
  speichern das Token und die Oberflächensprache des
  Geräts im geräteeigenen Datensatz unter deinem Konto, und es wird in dem Moment gelöscht, in
  dem du Benachrichtigungen ausschaltest, das Gerät widerrufst oder dich abmeldest. Tote
  Tokens werden automatisch entfernt.
- Die Benachrichtigung selbst sagt, was eingetroffen ist — ein Betrag und, falls hinterlassen,
  der Name eines Fans oder ein Songtitel. Dieselbe kurze Liste wird im **Glocken-Feed** deines
  Kontos vorgehalten, begrenzt auf die jüngsten hundert Einträge, damit du zurückscrollen
  kannst durch das, was hereinkam, während du weg warst.
- Im Web erfordert das Zustellen einer Push-Nachricht einen kleinen **Service Worker** im
  Wurzelverzeichnis der Seite und das Firebase-Messaging-SDK, das dein Browser beim ersten Mal
  von Google (`gstatic.com`) holt. Web-Push wird dann vom eigenen Push-Dienst deines Browsers
  befördert (bei Chrome ist das Googles). Bei uns wird kein Push-Token gespeichert, solange du
  Benachrichtigungen nicht eingeschaltet hast.
- **Ein Gastkonto und ein Gerät ohne Konto bekommen keine Push-Nachrichten**, denn eine
  Push-Nachricht braucht ein Konto, an das wir zustellen können, und ein Token, das du zu geben
  gewählt hast.

## Wo das alles physisch liegt

Cloud Firestore, unsere Cloud Functions und der Cloud-KMS-Schlüssel, der die oben genannten
Geheimnisse schützt, werden in der **Europäischen Union** gehostet — die Datenbank in Googles
Multiregion `eur3`, die Funktionen und der Schlüsselbund (Key Ring) in `europe-west1`.

**Firebase Authentication läuft in den Vereinigten Staaten.** Wenn du dich anmeldest, werden deine
Benutzer-ID und, sofern du kein Gast bist, deine E-Mail-Adresse und dein Name dort verarbeitet.
Firebase Cloud Messaging, das Push-Benachrichtigungen befördert, kann Daten überall dort
verarbeiten, wo Google Einrichtungen hat. Resend, das unsere E-Mails befördert, speichert seine
Daten in den Vereinigten Staaten. Cloudflare und GitHub arbeiten mit Servern auf der ganzen Welt.

Diese Übermittlungen stützen sich auf das **EU-US Data Privacy Framework**, soweit das Unternehmen
zertifiziert ist, und im Übrigen auf die **Standardvertragsklauseln** der Europäischen Kommission
in den Datenverarbeitungsbedingungen des jeweiligen Unternehmens. Schreib uns, wenn du wissen
willst, wo du sie nachlesen kannst.

Google handelt als unser Auftragsverarbeiter nach den
[Firebase-Datenschutz- und Sicherheitsbedingungen](https://firebase.google.com/support/privacy)
und seiner eigenen [Datenschutzerklärung](https://policies.google.com/privacy). Wie jeder
große Anbieter kann Google für Support und Sicherheit auch Infrastruktur außerhalb der EU
einbeziehen; das regeln jene Bedingungen, nicht wir. Push-Benachrichtigungen reisen, sobald
sie an Firebase Cloud Messaging und den Push-Dienst deines Browsers oder Telefons übergeben
sind, über die Infrastruktur jener Unternehmen, um dein Gerät zu erreichen.

## Stripe

Wenn ein Fan mit Karte zahlt, befindet er sich auf der Checkout-Seite von **Stripe**, nicht
auf unserer. Stripe erhebt und verarbeitet seine Zahlungsdaten als eigenständiger
Verantwortlicher nach der
[Stripe-Datenschutzerklärung](https://stripe.com/privacy). Wir sehen niemals Kartennummern.

Die App behandelt auch Zahlungen, die über ein Kartenlesegerät auf demselben Stripe-Konto
eingehen, als Trinkgelder. Deshalb erscheinen diese Zahlungen, ohne Namen, in der Historie des
Künstlers.

Wie deine Trinkgelder dich erreichen, hängt vom Modus ab:

- **Ohne Konto** liest die App des Künstlers seine eigenen Trinkgelder mit dem eigenen
  eingeschränkten Schlüssel des Künstlers aus Stripe aus — direkt vom Gerät an
  `api.stripe.com`. **Auf diesem Weg gibt es keinen live.tips-Server.**
- **Wenn du mit Apple oder Google angemeldet bist**, meldet Stripe Zahlungen an unseren Server,
  und wir speichern die Trinkgelder in der eigenen Firestore-Historie dieses Künstlers. Ein
  Gerät, das den Schlüssel hat, liest Trinkgelder außerdem selbst aus Stripe, während eines
  Sets und um frühere nachzuholen, und sendet sie an unseren Server, der jedes Trinkgeld nur
  einmal speichert. **In diesem Modus steht ein live.tips-Server im Pfad** — für die
  Trinkgeld-Daten, nie für das Geld. Name und Nachricht eines Fans, falls hinterlassen, wandern
  mit dem Trinkgeld in die eigene Historie dieses Künstlers und enden dort. Zu jedem Trinkgeld
  bewahren wir Stripes Referenz der Zahlung auf.
- **Als Gast** liest das Gerät die Trinkgelder direkt aus Stripe und speichert sie in der
  eigenen Firestore-Historie des Gasts.
- **Solange wir noch einen früheren Schlüssel verwahren**, liest die App Trinkgelder über
  unseren Server aus Stripe.

## Das Relay — nur, wenn Revolut, MobilePay oder Monzo eingeschaltet sind

Reine Stripe-Konfigurationen ohne Konto berühren das nie.

Revolut, MobilePay und Monzo bieten einer App keine Möglichkeit zu bestätigen, dass eine
Zahlung stattgefunden hat. Deshalb laufen solche Trinkgelder über ein kleines quelloffenes
Relay, das wir auf **Firebase** betreiben — Cloud Functions und Firestore in `europe-west1`,
mit der Trinkgeldseite für den Fan unter **`tip.live.tips/t/<id>`**. Es fasst niemals Geld
an. Damit dein Gerät die Seite verwalten kann, legt die App in Firebase Authentication eine
**anonyme Benutzer-ID** an, ohne Namen und ohne E-Mail. Hier ist alles, womit das Relay umgeht.

### Was der Künstler speichert

Beim Anlegen einer Trinkgeldseite werden der **Anzeigename des Künstlers, seine öffentliche
Nachricht, seine Währung und die Zahlungskennungen, die er veröffentlichen möchte**,
gespeichert (sein Stripe-Zahlungslink, Revolut-Benutzername, MobilePay-Box-ID,
Monzo-Benutzername) und, falls Songwünsche eingeschaltet sind, **seine öffentliche Songliste
und deren Preise je Song**. All das sind Informationen, die der Künstler ohnehin bewusst
gegenüber den Fans veröffentlicht.

- **Speicherdauer: Eine Trinkgeldseite ohne Konto dahinter wird nach 90 Tagen Inaktivität
  automatisch gelöscht.** Eine Trinkgeldseite, die zu einem angemeldeten Konto gehört, lebt
  so lange wie die Band, zu der sie gehört.
- Der Künstler kann sie jederzeit **sofort** aus der App löschen.
- Es werden hier niemals E-Mail-Adresse, Passwort, bürgerlicher Name oder Bankdaten erhoben.
- Das Geheimnis der Seite wird **nur als Hash** gespeichert. Wir könnten dir das Geheimnis
  nicht nennen, wenn du danach fragtest; wir können eines nur prüfen.

### Was ein Fan sendet

Das Trinkgeldformular fragt nach einem **Betrag** und optional nach einem **Namen** und einer
**Nachricht** — und, bei einem Songwunsch, nach welchem Song. Das ist das ganze Formular.
Keine E-Mail, keine Telefonnummer, kein Konto. Du kannst Trinkgeld ohne Namen und ohne Nachricht
geben; es passiert nichts, wenn du sie weglässt. Beides kann auf einem Bildschirm vor Publikum
gezeigt werden, also schreib bitte nichts Sensibles über dich oder andere.

Wohin dieser von Fans geschriebene Text geht und wie lange, hängt davon ab, ob der Künstler
angemeldet ist:

- **Hat die Trinkgeldseite kein Konto dahinter**, wird das Trinkgeld in eine
  **Zustellwarteschlange** geschrieben — ein einzelnes Dokument, das nur dafür existiert, an
  den Bildschirm des Künstlers übergeben zu werden. Zeigt der Bildschirm das Trinkgeld an,
  **löscht das Gerät des Künstlers dieses Dokument.** Das Löschen *ist* die Bestätigung. Ist
  der Bildschirm des Künstlers offline — Handy gesperrt, kein Empfang —, **wartet das
  Trinkgeld etwa eine Stunde in dieser Warteschlange**, damit es nicht einfach verloren
  geht, und geht in dem Moment hinüber, in dem der Bildschirm wieder verbunden ist. Verbindet
  sich niemand mehr, wird es **ungesehen gelöscht**, planmäßig weggeräumt. Für einen Künstler
  ohne Konto ist **diese Warteschlange der einzige Ort, an dem von Fans geschriebener Text auf
  unserem Server gespeichert wird, und sie wird innerhalb von etwa 70 Minuten geleert.**
  Es gibt eine Ausnahme: Zieht der Künstler die Seite in dieser Zeit in ein Konto um, kommen
  die wartenden Trinkgelder in den Verlauf dieses Kontos. Dort werden Namen und Nachrichten
  nach 24 Monaten entfernt.
  Um
  doppeltes Tippen zu erkennen, behalten wir außerdem einen Einweg-Fingerabdruck eines Trinkgelds,
  bis das nächste Trinkgeld eintrifft oder die Seite gelöscht wird.
- **Gehört die Trinkgeldseite zu einem angemeldeten Konto**, gibt es keine Warteschlange.
  Unser Server schreibt das Trinkgeld **direkt in die eigene Historie dieses Künstlers** unter
  seiner uid — in die heutige Session, wenn ein Set läuft, oder sonst in das eigene Archiv der
  Band. Dort bleibt es, **solange die Band besteht**, mit der Ausnahme, dass **dein Name und deine
  Nachricht nach 24 Monaten entfernt werden**. In derselben Historie werden auch
  Kartentrinkgelder gespeichert. Der Zahlungsanbieter des Künstlers führt seine eigenen
  Aufzeichnungen.
- Dein Name und deine Nachricht werden außerdem in den **Zahlungsverwendungszweck**
  eingesetzt, der sich in Revolut, MobilePay oder Monzo öffnet — so weiß der Künstler, wer
  Trinkgeld gegeben hat. Diese Unternehmen verarbeiten die Angaben dann nach ihren eigenen
  Datenschutzerklärungen.
- Das Relay führt **kein künstlerübergreifendes Trinkgeld-Kassenbuch**. Es kann weder dir noch
  uns noch sonst jemandem eine Liste darüber zeigen, wer wem über verschiedene Künstler hinweg
  Trinkgeld gegeben hat.

### IP-Adressen und Missbrauchsschutz

Ein offenes Formular, an das jeder etwas senden kann, braucht einen gewissen Schutz vor Bots,
daher:

- Deine IP-Adresse wird an **Cloudflare Turnstile** gesendet — eine Bot-Prüfung, die auf der
  Trinkgeldseite läuft —, um zu prüfen, dass du kein Bot bist. Turnstile ist ein Produkt von
  Cloudflare und wird anstelle eines CAPTCHAs eingesetzt, das dich profiliert. Das Relay
  selbst läuft auf Firebase. Siehe die
  [Cloudflare-Datenschutzerklärung](https://www.cloudflare.com/privacypolicy/).
- Deine IP wird außerdem zur **Ratenbegrenzung** von Anfragen verwendet — ein Trinkgeld
  senden, eine Trinkgeldseite anlegen, einen Code zum Hinzufügen eines Geräts einlösen. Was
  wir dafür speichern, ist ein **gesalzener kryptografischer Hash der IP-Adresse**, niemals
  die IP-Adresse selbst, für etwa **drei Stunden**, und dann wird er gelöscht. Das Salt ist
  ein Servergeheimnis: ohne es weigert sich der Code, überhaupt irgendetwas zu speichern,
  statt einen Hash aufzubewahren, der sich umkehren ließe.
- **Die Betriebslogs von Google** halten die technischen Details der Anfragen an das Relay
  fest — URL, Zeitpunkt, Status — für eine begrenzte Zeit. Unser Code protokolliert keine
  Namen, keine Nachrichten, keine Geheimnisse und keine Header; einige wenige Einträge enthalten
  die interne ID eines Kontos oder eines Geräts. Google handelt als unser Auftragsverarbeiter.

### Zähler

Das Relay zählt, **wie viele Trinkgelder** eine bestimmte Trinkgeldseite weitergeleitet hat,
damit wir Missbrauch erkennen und wissen, ob die Sache überhaupt genutzt wird. Es ist eine
Zahl. Sie enthält keine Daten von Fans.

## Wer was verarbeitet

| Wer | Was sie bekommen | Wofür |
| --- | --- | --- |
| **Google (Firebase)** | Konten, die synchronisierten Daten eines angemeldeten Künstlers, das verschlüsselte Signaturgeheimnis, einen Stripe-Schlüssel, den wir noch verwahren (verschlüsselt), einen Schlüssel auf dem Weg zwischen zwei Geräten (verschlüsselt, und wir können ihn nicht öffnen), die Meldungen, die Stripe uns sendet, das Relay, Push-Tokens und deren Zustellung, Server-Logs | Das optionale Konto, das optionale Relay und Push-Benachrichtigungen |
| **Google Cloud KMS** | Die Schlüssel, die ein Signaturgeheimnis oder einen Stripe-Schlüssel, den wir noch verwahren, umschließen (nie das Geheimnis im Klartext) | Sie im Ruhezustand unlesbar halten |
| **Apple** | Deine Anmeldung, wenn du „Anmelden mit Apple" nutzt, und Push-Benachrichtigungen auf Apple-Geräten | Anmeldung und Push |
| **Wechselkursdienste** (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`) | Die IP-Adresse des Geräts, das die Tageskurse abfragt | Beträge in einer Währung anzeigen |
| **Stripe** | Die Zahlungsdaten des Fans, als eigenständiger Verantwortlicher; die Anfragen, die die App mit dem Schlüssel des Künstlers stellt, direkt vom Gerät; und, solange wir noch einen früheren Schlüssel verwahren, die Anfragen, die unser Server damit stellt | Trinkgelder per Karte |
| **Cloudflare** | Die IP und den User-Agent aller, die diese Website laden; die oben beschriebene Besuchsstatistik; und die IP des Fans, für die Turnstile-Prüfung auf der Trinkgeldseite. Und unser DNS. | Die Website ausliefern und schützen, Besuche zählen, Bots vom Trinkgeldformular fernhalten |
| **Resend** | Die E-Mail-Adresse, den Namen und den Text einer Nachricht, die wir an einen angemeldeten Nutzer senden | E-Mails von live.tips versenden |
| **GitHub** | Die IP und den User-Agent aller, die diese Website laden | Hosting der Website |
| **Dein Browser / der Push-Dienst deines Telefons** (z. B. Googles bei Chrome) | Ein Push-Token und den Inhalt der Benachrichtigung, falls du Benachrichtigungen eingeschaltet hast | Push-Benachrichtigungen zustellen |
| **Revolut / MobilePay / Monzo** | Was auch immer der Fan in ihrer eigenen App tut, den Zahlungsverwendungszweck eingeschlossen | Diese Zahlungsmethoden |

Wir verkaufen nichts an niemanden, und sonst steht niemand auf dieser Liste.

## Rechtsgrundlage, falls du eine brauchst (DSGVO)

- Betrieb eines Kontos, um das du gebeten hast, Synchronisation deiner eigenen Daten auf deine
  eigenen Geräte, Verbinden deines Stripe-Kontos, Weitergabe eines verschlüsselten Schlüssels
  zwischen deinen Geräten, Verwahrung eines früheren Stripe-Schlüssels, bis du umstellst,
  Betrieb des Relays für einen Künstler, der es eingeschaltet hat, und Senden einer
  Push-Nachricht, die du eingeschaltet hast: **Erfüllung eines Vertrags** mit dem Künstler,
  Artikel 6 Absatz 1 Buchstabe b.
- Bei den Trinkgeldern der Fans und bei den anderen Zahlungen, die wir auf dem Stripe-Konto
  eines Künstlers sehen, entscheidet der Künstler, und wir handeln für den Künstler. Die
  Rechtsgrundlage ist deshalb die des Künstlers: normalerweise das **berechtigte Interesse**,
  Artikel 6 Absatz 1 Buchstabe f, die Trinkgelder, die er erhält, zu sehen und festzuhalten und
  sie unter seinen Zahlungen zu finden. Name und Nachricht sind freiwillig, und du kannst
  widersprechen. Von Zahlungen, die keine Trinkgelder sind, speichern wir nichts.
- Ratenbegrenzung, Turnstile, Kontingente über gehashte IP-Adressen und Geräte-Widerruf:
  **berechtigtes Interesse**, Artikel 6 Absatz 1 Buchstabe f, daran, einen kostenlosen, offenen
  Dienst nicht von Bots und Betrug zerstören zu lassen und die Konten der Künstler sicher zu halten.
- Server-Logs: **berechtigtes Interesse** am Betrieb und an der Absicherung des Dienstes.
- Besuchsstatistik und gelegentliche E-Mails zum Dienst selbst: **berechtigtes Interesse**
  daran, zu wissen, ob das Projekt genutzt wird, und seinen Nutzern mitzuteilen, was sie
  betrifft. Du kannst beidem jederzeit widersprechen.

Du bist nicht verpflichtet, uns irgendwelche Daten zu geben. Ohne Konto können wir schlicht
keine Synchronisation anbieten, und ohne einen Stripe-Schlüssel auf einem deiner Geräte kann
die App keine Kartentrinkgelder verbinden. Wir treffen keine automatisierten Entscheidungen
über dich, die rechtliche Wirkung haben oder dich in ähnlicher Weise erheblich beeinträchtigen.

## Dinge löschen

Das zählt mehr als jedes Versprechen, das wir dazu geben könnten, also hier genau, was es
heute gibt.

- **Dein Stripe-Schlüssel**: Beim Abmelden wird er von diesem Gerät gelöscht. Trennst du Stripe
  in der App, wird er von dem Gerät gelöscht, auf dem du es tust; deine anderen Geräte behalten
  ihre Kopie, bis du sie dort entfernst oder dich abmeldest. Nur wenn du den Schlüssel in
  Stripe löschst, endet er überall.
- **Der Webhook**: Wenn du auf einem Gerät, das den Schlüssel hat, Stripe trennst, eine Band
  entfernst oder dein Konto löschst, entfernt die App den Webhook aus deinem Stripe-Konto.
  Solange wir noch einen früheren Schlüssel verwahren, tut das stattdessen unser Server. Ohne
  Schlüssel kann es keiner von beiden, und die App sagt dir, was in Stripe übrig ist und von
  dir gelöscht werden muss. Unsere Seite löschen wir so oder so, und wir weisen alles ab, was
  Stripe noch sendet.
- **Kein Konto**: Entferne deine Profile in der App und deinstalliere sie dann. Wenn du eine
  Trinkgeldseite hattest, lösche sie zuerst; sonst wird sie nach 90 Tagen Inaktivität gelöscht.
- **Eine Band**: Entfernst du eine Band in der App, werden ihre Cloud-Daten gelöscht — ihre
  Einstellungen, ihr Signaturgeheimnis, ein Stripe-Schlüssel, den wir noch verwahren, ihre
  Sessions, ihre Trinkgeld-Historie, ihre Trinkgeldseite und ihre Einträge im Glocken-Feed —
  zusammen mit der Kopie auf dem Gerät. Abgeschlossen ist das kurz, nachdem du sie entfernt
  hast.
- **Eine Trinkgeldseite**: Lösche sie in der App oder erzeuge sie neu, und sie ist sofort aus
  dem Relay getilgt, samt aller noch ausstehenden Trinkgelder.
- **Push-Benachrichtigungen**: Schalte sie auf einem Gerät aus, und sein Push-Token wird
  gelöscht. Der Glocken-Feed wird mit der Band oder dem Konto geleert.
- **Ein Gerät**: Einstellungen → Sicherheit listet deine Geräte auf. Du kannst eines widerrufen
  oder dich überall sonst abmelden. Das Abmelden überall sonst beendet die anderen Sitzungen;
  ein einzelnes widerrufenes Gerät wird abgemeldet, wenn es das nächste Mal online ist, und
  sein Stripe-Schlüssel wird dann gelöscht. Ein gestohlenes Gerät behält den Schlüssel
  möglicherweise, lösche diesen Schlüssel also auch in Stripe.
- **Dein ganzes Konto**: Die App löscht es, in den Anmeldeeinstellungen deines Kontos, zusammen
  mit jeder Band, jeder Trinkgeldseite, jeder Historie und jedem Gerät darunter, den
  Signaturgeheimnissen und jedem Stripe-Schlüssel, den wir noch verwahren. Deine anderen Geräte
  verlassen das Konto dann von selbst und löschen dessen Stripe-Schlüssel: ein geöffnetes kurz
  danach, ein geschlossenes oder eines ohne Verbindung, wenn du die App dort das nächste Mal
  mit Verbindung öffnest. Wenn du nicht in die App kommst, schreib an
  **[contact@live.tips](mailto:contact@live.tips)**, und wir erledigen es von Hand.
- **Was eine Zeit lang bleibt**: technische Aufzeichnungen, die nötig sind, um die Löschung
  abzuschließen, um deine anderen Geräte daran zu hindern, in ein gelöschtes Konto zu
  schreiben, und um wiederholte Meldungen von Stripe zu ignorieren, für einige Tage, und
  etwaige Datenbank-Backups, bis sie ablaufen. Produkte, Preise, Songwunsch-Links und Zahlungen
  im eigenen Stripe-Konto des Künstlers gehören dem Künstler und bleiben dort; der Künstler
  kann die Links in Stripe abschalten.
- **Ungenutzte Konten**: Wir löschen ein Konto nicht automatisch, nur weil es nicht genutzt wird.
  Lösche es selbst oder bitte uns darum.

## Wenn etwas schiefgeht

Wenn personenbezogene Daten, die wir halten, so offengelegt werden, dass Menschen dadurch gefährdet
sind, melden wir das der finnischen Datenschutzbehörde innerhalb von 72 Stunden, nachdem wir davon
erfahren haben, und wir informieren die betroffenen Menschen und Künstler unverzüglich.

## Deine Rechte

Du kannst von uns verlangen, dass wir:

- dir **eine Kopie** dessen geben, was wir über dich gespeichert haben, oder es **berichtigen**;
- es **löschen**;
- die Verwendung **einschränken**, solange eine Frage geklärt wird;
- die Daten, die du uns gegeben hast, in einem gängigen Format herausgeben, damit du sie
  **anderswohin mitnehmen** kannst;
- aufhören, wo wir uns auf ein berechtigtes Interesse stützen: Du hast ein **Widerspruchsrecht**.

Schreib an **[contact@live.tips](mailto:contact@live.tips)**. Es ist kostenlos, und wir antworten
**innerhalb eines Monats**. Wir können dich um etwas bitten, das zeigt, dass die Daten deine sind.

Du kannst dich auch bei der Datenschutzbehörde beschweren, die dort zuständig ist, wo du lebst. In
Finnland ist das das **Büro des Datenschutzbeauftragten** (Office of the Data Protection Ombudsman),
[tietosuoja.fi](https://tietosuoja.fi/en/), P.O. Box 800, 00531 Helsinki, tietosuoja@om.fi.

In der Praxis liegt das meiste davon ohnehin schon in deiner Hand: Ein Künstler kann eine
Trinkgeldseite oder eine Band jederzeit aus der App löschen, nicht zugestellte Trinkgelder von
Fans auf einer Seite ohne Konto werden innerhalb von etwa einer Stunde gelöscht,
sofern die Seite nicht vorher in ein Konto umzieht, und wenn du nur
Stripe nutzt und dich nie anmeldest, hatten wir deine Trinkgelder überhaupt nie.

## Kinder

live.tips richtet sich nicht an Kinder. Eine Trinkgeldseite steht jedem offen. Wenn also ein Kind
einen Namen oder eine Nachricht hinterlassen hat, schreib uns, und wir helfen, sie zu entfernen.

## Änderungen

Wir aktualisieren diese Seite, wenn sich die Software ändert. Wenn eine Änderung für dich wichtig
ist, sagt dir die App das beim Öffnen, und zwar bevor die Änderung wirksam wird, soweit uns das
möglich ist. Wir verschicken dazu keine einzelnen E-Mails, es sei denn, das Gesetz verpflichtet uns
dazu. Da das gesamte Projekt Open
Source ist, **steht jede frühere Fassung dieser Erklärung in der öffentlichen Git-Historie** —
du kannst genau nachlesen, was sich wann geändert hat.

## Sprache

Diese Erklärung wird der Bequemlichkeit halber in allen Sprachen veröffentlicht, die die Seite
unterstützt. Wenn eine Übersetzung und die englische Fassung voneinander abweichen, **ist die
englische Fassung das Original**, aber die Abweichung wird nie dazu benutzt, deine Rechte
einzuschränken.
