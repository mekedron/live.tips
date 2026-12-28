// The words of the one reminder push (remind-key-move.mjs), in the languages of
// src/push-strings.ts. The title is the card's in the app.

const TEXTS = {
  en: ["Connect Stripe again", (d) => `Open live.tips by ${d} and connect Stripe again. After that, card tips may stop arriving in the app.`],
  de: ["Verbinde Stripe neu", (d) => `Öffne live.tips bis zum ${d} und verbinde Stripe neu. Danach kommen Kartentrinkgelder möglicherweise nicht mehr in der App an.`],
  fr: ["Reconnectez Stripe", (d) => `Ouvrez live.tips au plus tard le ${d} et reconnectez Stripe. Ensuite, les pourboires par carte pourraient ne plus arriver dans l'app.`],
  es: ["Vuelve a conectar Stripe", (d) => `Abre live.tips a más tardar el ${d} y vuelve a conectar Stripe. Después, es posible que las propinas con tarjeta dejen de llegar a la app.`],
  it: ["Ricollega Stripe", (d) => `Apri live.tips entro il giorno ${d} e ricollega Stripe. Dopo, le mance con carta potrebbero non arrivare più nell'app.`],
  pt: ["Liga o Stripe de novo", (d) => `Abre o live.tips até ${d} e liga o Stripe de novo. Depois disso, as gorjetas por cartão podem deixar de chegar à app.`],
  nl: ["Koppel Stripe opnieuw", (d) => `Open live.tips uiterlijk op ${d} en koppel Stripe opnieuw. Daarna komen fooien per kaart mogelijk niet meer in de app aan.`],
  pl: ["Podłącz Stripe ponownie", (d) => `Otwórz live.tips najpóźniej ${d} i podłącz Stripe ponownie. Później napiwki kartą mogą przestać docierać do aplikacji.`],
  uk: ["Підключіть Stripe знову", (d) => `Відкрийте live.tips не пізніше ${d} і підключіть Stripe знову. Після цього чайові карткою можуть перестати надходити в застосунок.`],
  cs: ["Připoj Stripe znovu", (d) => `Otevři live.tips nejpozději ${d} a připoj Stripe znovu. Potom může spropitné placené kartou přestat do aplikace chodit.`],
  hu: ["Csatlakoztasd újra a Stripe-ot", (d) => `Nyisd meg a live.tips appot, és csatlakoztasd újra a Stripe-ot. Utolsó nap: ${d} Ezután előfordulhat, hogy a kártyás borravalók nem érkeznek meg az appba.`],
  ro: ["Conectează Stripe din nou", (d) => `Deschide live.tips cel târziu pe ${d} și conectează Stripe din nou. După aceea, bacșișurile cu cardul ar putea să nu mai ajungă în aplicație.`],
  el: ["Σύνδεσε ξανά το Stripe", (d) => `Άνοιξε το live.tips το αργότερο στις ${d} και σύνδεσε ξανά το Stripe. Μετά, τα φιλοδωρήματα με κάρτα ενδέχεται να μη φτάνουν πια στην εφαρμογή.`],
  tr: ["Stripe'ı yeniden bağla", (d) => `${d} tarihine kadar live.tips'i aç ve Stripe'ı yeniden bağla. Sonrasında kartla verilen bahşişler uygulamaya ulaşmayabilir.`],
  sv: ["Koppla Stripe igen", (d) => `Öppna live.tips senast den ${d} och koppla Stripe igen. Efter det kan dricks med kort sluta komma in i appen.`],
  da: ["Forbind Stripe igen", (d) => `Åbn live.tips senest den ${d}, og forbind Stripe igen. Derefter kan drikkepenge med kort holde op med at nå frem til appen.`],
  no: ["Koble til Stripe på nytt", (d) => `Åpne live.tips senest ${d} og koble til Stripe på nytt. Etter det kan driks med kort slutte å komme inn i appen.`],
  fi: ["Yhdistä Stripe uudelleen", (d) => `Avaa live.tips viimeistään ${d} ja yhdistä Stripe uudelleen. Sen jälkeen korttitipit eivät ehkä enää saavu sovellukseen.`],
  is: ["Tengdu Stripe aftur", (d) => `Opnaðu live.tips í síðasta lagi ${d} og tengdu Stripe aftur. Eftir það gæti þjórfé með korti hætt að berast í appið.`],
  ru: ["Подключите Stripe снова", (d) => `Откройте live.tips не позднее ${d} и подключите Stripe снова. После этого чаевые картой могут перестать приходить в приложение.`],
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
