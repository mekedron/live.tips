// The words of the one reminder push (remind-key-move.mjs), in the languages of
// src/push-strings.ts. The title is the card's in the app.

const TEXTS = {
  en: ["Move your Stripe key", (d) => `Open live.tips by ${d} and move your Stripe key to this device. After that, card tips may stop arriving in the app.`],
  de: ["Stripe-Schlüssel umziehen", (d) => `Öffne live.tips bis zum ${d} und zieh deinen Stripe-Schlüssel auf dieses Gerät um. Danach kommen Kartentrinkgelder möglicherweise nicht mehr in der App an.`],
  fr: ["Déplacez votre clé Stripe", (d) => `Ouvrez live.tips au plus tard le ${d} et déplacez votre clé Stripe sur cet appareil. Ensuite, les pourboires par carte pourraient ne plus arriver dans l'app.`],
  es: ["Mueve tu clave de Stripe", (d) => `Abre live.tips a más tardar el ${d} y mueve tu clave de Stripe a este dispositivo. Después, es posible que las propinas con tarjeta dejen de llegar a la app.`],
  it: ["Sposta la tua chiave Stripe", (d) => `Apri live.tips entro il giorno ${d} e sposta la tua chiave Stripe su questo dispositivo. Dopo, le mance con carta potrebbero non arrivare più nell'app.`],
  pt: ["Move a tua chave do Stripe", (d) => `Abre o live.tips até ${d} e move a tua chave do Stripe para este dispositivo. Depois disso, as gorjetas por cartão podem deixar de chegar à app.`],
  nl: ["Verplaats je Stripe-sleutel", (d) => `Open live.tips uiterlijk op ${d} en verplaats je Stripe-sleutel naar dit apparaat. Daarna komen fooien per kaart mogelijk niet meer in de app aan.`],
  pl: ["Przenieś swój klucz Stripe", (d) => `Otwórz live.tips najpóźniej ${d} i przenieś swój klucz Stripe na to urządzenie. Później napiwki kartą mogą przestać docierać do aplikacji.`],
  uk: ["Перенесіть свій ключ Stripe", (d) => `Відкрийте live.tips не пізніше ${d} і перенесіть свій ключ Stripe на цей пристрій. Після цього чайові карткою можуть перестати надходити в застосунок.`],
  cs: ["Přesuňte svůj Stripe klíč", (d) => `Otevřete live.tips nejpozději ${d} a přesuňte svůj Stripe klíč do tohoto zařízení. Potom může spropitné placené kartou přestat do aplikace chodit.`],
  hu: ["Helyezd át a Stripe-kulcsodat", (d) => `Nyisd meg a live.tips appot, és helyezd át a Stripe-kulcsodat erre az eszközre. Utolsó nap: ${d} Ezután előfordulhat, hogy a kártyás borravalók nem érkeznek meg az appba.`],
  ro: ["Mută-ți cheia Stripe", (d) => `Deschide live.tips cel târziu pe ${d} și mută-ți cheia Stripe pe acest dispozitiv. După aceea, bacșișurile cu cardul ar putea să nu mai ajungă în aplicație.`],
  el: ["Μεταφέρετε το κλειδί Stripe", (d) => `Ανοίξτε το live.tips το αργότερο στις ${d} και μεταφέρετε το κλειδί Stripe σε αυτήν τη συσκευή. Μετά, τα φιλοδωρήματα με κάρτα ενδέχεται να μη φτάνουν πια στην εφαρμογή.`],
  tr: ["Stripe anahtarınızı taşıyın", (d) => `${d} tarihine kadar live.tips'i açıp Stripe anahtarınızı bu cihaza taşıyın. Sonrasında kartla verilen bahşişler uygulamaya ulaşmayabilir.`],
  sv: ["Flytta din Stripe-nyckel", (d) => `Öppna live.tips senast den ${d} och flytta din Stripe-nyckel till den här enheten. Efter det kan dricks med kort sluta komma in i appen.`],
  da: ["Flyt din Stripe-nøgle", (d) => `Åbn live.tips senest den ${d}, og flyt din Stripe-nøgle til denne enhed. Derefter kan drikkepenge med kort holde op med at nå frem til appen.`],
  no: ["Flytt Stripe-nøkkelen din", (d) => `Åpne live.tips senest ${d} og flytt Stripe-nøkkelen din til denne enheten. Etter det kan driks med kort slutte å komme inn i appen.`],
  fi: ["Siirrä Stripe-avaimesi", (d) => `Avaa live.tips viimeistään ${d} ja siirrä Stripe-avaimesi tälle laitteelle. Sen jälkeen korttitipit eivät ehkä enää saavu sovellukseen.`],
  is: ["Færðu Stripe-lykilinn þinn", (d) => `Opnaðu live.tips í síðasta lagi ${d} og færðu Stripe-lykilinn þinn í þetta tæki. Eftir það gæti þjórfé með korti hætt að berast í appið.`],
  ru: ["Перенесите свой ключ Stripe", (d) => `Откройте live.tips не позднее ${d} и перенесите свой ключ Stripe на это устройство. После этого чаевые картой могут перестать приходить в приложение.`],
};
export const LANGUAGES = Object.keys(TEXTS);

/** Title and body in the device's language; like pushStrings, "de-AT" is
 * German and anything unknown English. [lastDay] is midnight UTC. */
export function reminder(locale, lastDay) {
  const code = [locale, locale.split(/[-_]/)[0].toLowerCase()].find((c) => Object.hasOwn(TEXTS, c)) ?? "en";
  const [title, body] = TEXTS[code];
  // "nb" is what the date data calls Norwegian.
  const date = new Intl.DateTimeFormat(code === "no" ? "nb" : code, { dateStyle: "long", timeZone: "UTC" }).format(lastDay);
  return { title, body: body(date) };
}
