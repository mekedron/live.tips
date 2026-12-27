---
title: Wie live.tips mit Geld umgeht (gar nicht)
description: Es gibt kein live.tips-Guthaben, keinen Auszahlungsplan und keinen Anteil. Hier ist die Architektur, die diese drei Aussagen langweilig statt mutig macht.
slug: wie-live-tips-mit-geld-umgeht
---

Jede Trinkgeld-Kasse kann „0 % Gebühr" auf ihre Landingpage schreiben. Die
interessante Frage ist, was die Software tun müsste, um *anzufangen*, einen Anteil
zu nehmen – und wie viel davon du sehen könntest.

Bei live.tips lautet die Antwort: Sie müsste neu gebaut werden. Das ist kein
Versprechen über unsere Absichten, sondern eine Beschreibung dessen, wohin das
Geld geht.

## Geld läuft nie über uns

Wenn ein Fan auf einen Kartenbetrag tippt, wird die Zahlung auf **deinem**
Stripe-Konto angelegt, landet in **deinem** Stripe-Guthaben und wird nach **deinem**
Stripe-Zeitplan ausgezahlt. Die einzige Gebühr ist Stripes eigene
Standard-Bearbeitungsgebühr, die Stripe dir direkt berechnet – genau so, wie es
wäre, wenn du Stripe selbst eingebunden hättest.

Auf unserer Seite gibt es kein Guthaben, weil uns nie Geld erreicht. Wir
könnten keinen Prozentsatz abschöpfen, ohne zuerst das zu bauen, was das Geld hält –
und so etwas gibt es nicht.

Das gilt, ob du dich anmeldest oder nicht. Was die Anmeldung ändert, ist der
*Daten*pfad, nicht der *Geld*pfad, und die nächsten beiden Abschnitte sind ehrlich
darüber, wie genau.

## Deine Schlüssel, und wo sie liegen

Die Einrichtung verlangt einen *eingeschränkten* Stripe-API-Schlüssel, keinen Live-Secret-Key –
die lehnen wir rundweg ab. Eingeschränkt heißt, der Schlüssel kann nur wenige Dinge: den
Zahl-was-du-willst-Trinkgeld-Link erstellen, die Zahlungen in deinem Konto lesen und, wenn du
dich mit Apple oder Google anmeldest, Stripes Meldungen an uns einrichten. Er kann dein
Guthaben nicht lesen, keine Auszahlungen auslösen, keine Rückerstattungen veranlassen und kein
Geld bewegen. Er *kann* Zahlungsdaten lesen, und dazu gehört, was Stripe über den Zahler weiß,
etwa ein Name oder eine E-Mail-Adresse. Würde er morgen durchsickern, könnte jemand
Trinkgeld-Links in deinem Konto anlegen und diese Daten lesen, bis du den Schlüssel widerrufst.
Das ist es wert, geschützt zu werden.

**Der Schlüssel, den du verbindest, bleibt auf deinen eigenen Geräten, ob angemeldet oder
nicht.** Er sitzt im eigenen Schlüsselbund des Geräts, und die App nutzt ihn nur, um über TLS
mit `api.stripe.com` zu sprechen. In der Browser-Version gibt es keinen Schlüsselbund: Der
Schlüssel liegt im eigenen Speicher dieses Browsers, und der schützt schwächer, also nutze sie
nur auf einem Gerät, dem du vertraust. Solange du nur Stripe und kein Konto nutzt, sieht kein
live.tips-Server deinen Schlüssel oder deine Trinkgelder. Die App ruft allerdings öffentliche
Wechselkurse ab und lädt Googles Firebase-Software, und keines von beiden bekommt einen
Schlüssel oder ein Trinkgeld.

**Wenn du dich anmeldest, bleibt der Schlüssel trotzdem bei dir.** Das Tablet auf der Bühne
bekommt ihn nur, wenn du ihn dorthin bringst: Du fügst ihn ein, oder du scannst einen Code, und
der Schlüssel reist verschlüsselt zwischen deinen beiden Geräten. Unterwegs läuft er über
unseren Server, und wir können ihn nicht öffnen. Wenn du dich mit Apple oder Google anmeldest,
bekommen wir stattdessen ein *Signaturgeheimnis* von Stripe. Es beweist, dass die Meldung einer
Zahlung wirklich von Stripe kam, und es öffnet nichts in deinem Konto. Wir bewahren es
verschlüsselt auf. Sag den Rest klar: Die Anmeldung setzt einen live.tips-Server in den Pfad
zwischen Stripe und deiner Trinkgeld-Historie. Nie das Geld – die Daten.

**Frühere Versionen haben es anders gemacht.** Sie haben den Schlüssel eines angemeldeten
Künstlers auf unseren Server verschoben. Wenn du Stripe auf diese Weise verbunden hast, liegt
der Schlüssel noch dort, verschlüsselt (ein eigener AES-256-Schlüssel je Geheimnis, der
seinerseits von Google Cloud KMS umschlossen wird), und unsere Funktionen nutzen ihn nur, um in
deinem Namen mit Stripe zu sprechen. Er verschwindet, wenn du in der aktuellen App einen neuen
Schlüssel verbindest. Die App wird dich darum bitten, und sie wird den Tag anzeigen, nach dem
wir die Schlüssel löschen, die übrig sind.

## Die Server, und was sie nicht können

Es sind zwei, und beide sind minimal.

**Das Relay** existiert, weil sich Revolut, MobilePay und Monzo nicht so aus einem Browser
steuern lassen wie Stripe. Es wird auch dann genutzt, wenn du kein Konto hast. Aktivierst
du diese Methoden, schaltet das eine Handvoll
Firebase-Funktionen ein, die deine Trinkgeld-Seite unter `tip.live.tips` ausliefern.
Es speichert dein öffentliches Trinkgeld-Seiten-Profil – den Anzeigenamen und die
Zahlungs-Handles, die du veröffentlichen wolltest – und führt für eine Seite ohne
Konto dahinter keine Trinkgeld-Historie: Ein Trinkgeld wartet nur, bis dein
Bühnengerät es anzeigt, und was niemand abgeholt hat, wird innerhalb von etwa 70 Minuten
weggeräumt. Es sieht kein Geld und löscht sich nach 90 Tagen Inaktivität selbst. Wenn du
nur Stripe nutzt und dich nie anmeldest, sieht das Relay nie ein Trinkgeld.

**Der Stripe-Teil** existiert erst, sobald du dich mit Apple oder Google anmeldest. Stripe
meldet die Zahlungen auf deinem Konto an eine Adresse von uns, sodass deine Trinkgelder alle
deine Geräte erreichen, auch die zwischen den Sets. Dazu gehören auch Zahlungen, die keine
Trinkgelder sind: Wir lesen diese Meldungen, um sie auseinanderzuhalten, und speichern von
solchen Zahlungen nichts. Zahlungen an einem Kartenlesegerät zählen alle als Trinkgelder. Es
ist eine Kopie eines Ereignisses, keine Kopie des Geldes. Dieser Teil kann keinen Cent bewegen.
(Ein Gastkonto hat keine solche Adresse: Sein Gerät fragt Stripe selbst ab und speichert die
Trinkgelder im Konto.)

Keiner der beiden Server kann einen Anteil nehmen, weil keiner auch nur in die Nähe
des Geldes kommt. Das Höchste, was einer von beiden tun kann, ist auszufallen – und
eine reine Stripe-Konfiguration ohne Konto hängt von keinem ab.

## Das Konto, das du nicht anlegen musst

Die App startet weiterhin in ein gerätelokales Profil – genau das, was sie immer
war: deine Trinkgeld-Kasse, dein Schlüssel und deine Trinkgeld-Historie liegen auf
dem Gerät. (Schaltest du Revolut, MobilePay oder Monzo ein, hält das Relay von oben auch
deine Trinkgeld-Seite.) Es gibt nichts, wofür man sich anmelden müsste.

Sich anzumelden – mit Apple, mit Google oder als Gast – ist jetzt möglich, und es gibt das aus
genau einem Grund: ein zweites Gerät. Wenn das Tablet auf der Bühne und das Telefon in deiner
Tasche denselben Abend zeigen sollen, muss etwas dazwischen sitzen, und dieses Etwas ist
Firestore, Googles Datenbank. Deine Bands, Einstellungen und deine Trinkgeld-Historie – Namen
und Nachrichten der Fans eingeschlossen – liegen dort. Der Stripe-Schlüssel, den du verbindest,
liegt dort nicht. Kein anderer Nutzer kann deine Ecke davon lesen. Als Betreiber können wir es
technisch, und wir nutzen diesen Zugriff nur, um den Dienst zu betreiben, zu sichern und zu
reparieren. Namen und Nachrichten werden nach 24 Monaten entfernt. Die Anmeldung selbst,
Firebase Authentication, wird in den Vereinigten Staaten verarbeitet.

Das ist eine echte Änderung an der Datenschutz-Geschichte, und sie gehört klar gesagt statt
entdeckt: Ohne Konto und nur mit Stripe sieht kein live.tips-Server ein Trinkgeld; mit Konto
speichert unserer sie. Die vollständige Liste steht in der
[Datenschutzerklärung](/de/privacy/). Das ist der Preis für das zweite Gerät, und es liegt
bei dir, ihn zu zahlen oder abzulehnen. Was es nie anrührt, ist das Geld – ein Konto
verschiebt deine Daten, nicht dein Guthaben, und einen Anteil gibt es weiterhin nicht.

## Warum du uns nicht einfach glauben solltest

All das lässt sich überprüfen. Der Code ist MIT-lizenziert und öffentlich, und die
Seite ist ein statischer Build, den GitHub Actions auf GitHub Pages ausliefert –
keine versteckte Infrastruktur, nichts, das hinter einer Tür kompiliert wird.
Öffne den Netzwerk-Tab während eines Demo-Trinkgelds und lies die Requests.

Das ist das eigentliche Produktversprechen. Nicht, dass du uns vertrauen sollst,
sondern dass du es nachprüfen kannst.
