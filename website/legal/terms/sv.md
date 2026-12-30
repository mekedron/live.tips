---
title: Användarvillkor
description: live.tips är fri programvara med öppen källkod. Vi är inte en betaltjänst, vi håller aldrig dina pengar, och vi lovar inget om dricks vi inte kan se. Detaljerna, i klarspråk.
updated: 2026-12-30
updated_label: Senast uppdaterad 30 december 2026
---

Dessa villkor omfattar live.tips-appen, den här webbplatsen, det valfria live.tips-**kontot**
och det valfria reläet bakom drickssidorna på `tip.live.tips`. live.tips drivs av **Nikita
Rabykin**, en enskild utvecklare — inte ett företag, inte ett team — och släpps som fri
programvara med öppen källkod under
[MIT-licensen](https://github.com/mekedron/live.tips/blob/main/LICENSE).

Du accepterar dessa villkor när du skapar ett konto eller en drickssida, eller när du kopplar
en Stripe-nyckel till ditt konto och appen säger bredvid knappen att du accepterar dem genom
att fortsätta. Om du inte accepterar dem ska du inte göra något av detta. Reglerna för fans,
begränsningarna av vårt ansvar och reglerna om innehåll gäller alla som använder den hostade
tjänsten.

Om du uppträder med live.tips måste du vara **minst 18 år**, eller ha samtycke från din förälder eller
vårdnadshavare.

live.tips är ett **oberoende projekt**. Det är inte anslutet till, godkänt av eller sponsrat av Stripe,
Revolut, Vipps MobilePay, Monzo, Apple, Google eller Cloudflare. Deras namn och varumärken tillhör sina
ägare och används här bara för att identifiera deras tjänster.

## Vad live.tips är

live.tips är **programvara du kör själv**. Den förvandlar ditt eget Stripe-konto (eller Revolut,
MobilePay, Monzo) till en live-dricksburk med en QR-kod och en skärm som fylls
medan fansen ger dricks.

## Vad live.tips inte är

**Vi är inte en betaltjänst, en bank, en depositionstjänst eller en part i dina transaktioner.** Vi
håller, dirigerar eller rör aldrig någons pengar. En dricks färdas direkt från fanset till
artistens eget betalkonto. Det finns inget live.tips-saldo i mitten, för det finns inget
live.tips-saldo alls.

Konkret betyder det:

- Vi tar **ingen provision** och tar ut **ingen avgift**. Det finns inget att betala oss.
- Vi **kan inte återbetala en dricks**, för vi har aldrig haft den. Återbetalningar hör till artisten och
  dennes betaltjänstleverantör.
- Vi **kan inte frysa, återkalla eller återskapa** någon betalning. Om en artist är inloggad kan vår
  server läsa och lagra **uppgifter** om artistens dricksar, men aldrig själva pengarna.
- Din relation för själva pengarna är med **Stripe, Revolut, MobilePay eller Monzo**,
  enligt deras villkor — inte med oss.

## Dricks är betalning för en föreställning

Dricks som samlas in genom live.tips är **frivilliga betalningar till en artist för dennes
liveframträdande**. Det är **inte välgörenhetsgåvor**, och live.tips är inte en
insamlingsplattform. Artister måste beskriva sin verksamhet för sin betaltjänstleverantör därefter —
Stripe, i synnerhet, behandlar framträdanden och insamlingar som olika saker, och bara
det ena av dem är du.

## Konton

Ett konto är **valfritt**, och det finns fortfarande ingenting du måste registrera dig för. Appen
fungerar helt utan konto — det är standardläget, allt stannar på din enhet, och ingen
live.tips-server är inblandad så länge du bara använder Stripe.

Vill du ha dina band, inställningar och din historik på mer än en enhet kan du logga in med
**Apple**, med **Google**, eller som anonym **gäst**. Ett konto är en plats att förvara *dina egna*
data på, hos **Firebase** (Google). Ingen annan användare kan läsa dem. Som driftansvariga har vi
teknisk åtkomst till systemen som lagrar dem, och använder den bara för att driva tjänsten. Vad det
innehåller — och vad inloggningen ändrar för din integritet — framgår av Integritetspolicyn, som är
värd att läsa innan du loggar in.

Om du har ett konto:

- **Det är ditt att sköta om.** Var och en som kan logga in som du ser allt i det. Håll din
  inloggningsmetod säker, och använd **Inställningar → Säkerhet** för att granska dina enheter,
  återkalla en, eller logga ut överallt annars.
- **Ett gästkonto kan inte återställas.** Det har ingen e-post och inget lösenord. Tappa varje
  enhet som är inloggad på det och dess data är borta — det är bytet mot att logga in utan att ge
  oss något. Använd Apple eller Google om det spelar roll för dig.
- **Du ansvarar för vad som finns i det** — dina bandnamn, dina publika hälsningar, och allt annat
  du lägger där.
- **Att lägga till en enhet kräver din bekräftelse** på en enhet som redan är inloggad. Bekräfta
  inte en enhet du inte bett om, och låt inte någon fotografera QR-koden och tryck sedan bekräfta
  ändå.
- **Pushnotiser är valfria.** Ett inloggat konto kan slå på pushnotiser, per enhet, för att höra
  om dricks och låtönskningar som kommer in medan inget set pågår. De är avstängda tills du slår
  på dem och kan stängas av igen när som helst; ett gästkonto och en enhet utan konto får inga.
- **Vi kan stänga av eller radera ett konto** — se *Att avsluta det*, nedan.

## Om du är artist

Du ansvarar för:

- **Ditt eget betalkonto** — att hålla det i gott skick, att följa din leverantörs regler och att
  använda en kontotyp som de reglerna tillåter för framträdanden. **Personliga Revolut- och
  Monzo-konton och MobilePay Box är för privat bruk, inte för näringsverksamhet.** Om du uppträder i
  inkomstsyfte, använd en företagsprodukt eller ta emot betalningen genom Stripe. Din leverantör kan
  begränsa ett konto som bryter mot dess villkor.
- **Din skatt.** Dricks kan vara skattepliktig inkomst, och det är ditt ansvar att ta reda på
  vad du är skyldig att betala och att deklarera det. Vi utfärdar inga skatteunderlag och rapporterar för närvarande inte dricks
  till skattemyndigheter. Om du använder live.tips utan konto och bara med Stripe får vi aldrig dina
  dricksbelopp. Om du loggar in lagrar vår server din drickshistorik, beloppen inräknade. Vi lämnar ut
  uppgifter till en myndighet bara där lagen kräver det.
- **Din egen dokumentation.** live.tips är inget bokföringssystem. Det är din betaltjänstleverantörs
  uppgifter som gäller; spara en egen kopia av allt du behöver.
- **Återbetalningar, tvister och chargebacks**, som du hanterar i din egen betalpanel.
- **Lagen där du uppträder** — gatumusiktillstånd, lokalens regler och allt annat lokalt. I
  vissa länder krävs tillstånd för att samla in pengar utan att ge något i gengäld.
- **Vad du publicerar.** Ditt artistnamn och din hälsning visas på en publik drickssida; håll dem
  lagliga och dina egna.
- **Din Stripe-nyckel.** Det är en begränsad nyckel du själv skapat. **En nyckel som du kopplar
  i den nuvarande appen bor bara på dina egna enheter**, med eller utan konto. Vår server kan
  inte läsa den, inte ens när du flyttar den mellan dina enheter. Appen använder den för att
  skapa och hantera dina drickslänkar och för att läsa dina dricksuppgifter. Om du loggar in
  med Apple eller Google använder appen den också för att registrera en webhook, och du ger oss
  tillstånd att ta emot de betalningsrapporter som Stripe då skickar, att spara webhookens
  signeringshemlighet och att lagra dricksarna. Ge bara de behörigheter appen listar. Enligt
  Stripes villkor är du fortsatt ansvarig för ditt Stripe-konto: behandla en enhet som håller
  nyckeln som du skulle behandla kontanter, flytta nyckeln bara till en enhet som är din, och
  radera nyckeln i din Stripe-panel om en enhet försvinner. Vi har ingen kopia som vi kan
  öppna, och kan inte ge dig tillbaka en förlorad nyckel.
- **En Stripe-nyckel från en tidigare version av appen.** Om du kopplade Stripe medan du var
  inloggad i en tidigare version av appen sparar vår server den nyckeln, krypterad, längst
  till den 15 januari 2027 och använder den bara för att nå ditt Stripe-konto åt dig, så som
  du gav tillstånd till. Detta upphör tidigare när du kopplar en ny nyckel i den nuvarande
  appen: då raderar vi vår kopia. Appen kommer att be dig göra det. **Sista dagen för detta
  är den 14 januari 2027**, samma dag för alla, även om du öppnar appen senare. **Den 15
  januari 2027 raderar vi de nycklar som är kvar**, och kortdricks kan sluta komma in i
  appen tills du kopplar en ny nyckel. Dina pengar påverkas inte.
- **Om en hemlighet exponeras.** Om vi får veta att en Stripe-nyckel eller en
  signeringshemlighet vi förvarar kan ha exponerats berättar vi det för dig utan onödigt
  dröjsmål.
- **Dina band, och fanhälsningarna du sätter upp på skärmen.** Ett namn och en hälsning visas för
  ett rum fullt av människor, och vad du visar där är ditt ansvar. live.tips kontrollerar det inte
  innan det visas.
- **Dina fans personuppgifter.** När fans lämnar ett namn eller en hälsning bestämmer du varför det
  samlas in och visas, och vi hanterar det åt dig.
  [Personuppgiftsbiträdesavtalet](/sv/dpa/) är en del av dessa villkor och gäller alltid när dina fans
  uppgifter passerar genom vår server.

## Om du är fan

- Att ge dricks är **frivilligt** och, när den väl skickats, är en dricks i regel **slutgiltig** — en livedricks är
  inte ett köp med ångerrätt.
- Om något gick fel med en betalning, ta upp det med **artisten** eller med den
  betaltjänstleverantör som behandlade den. Vi kan ha en uppgift om dricksen för artistens
  räkning, men vi håller aldrig pengarna och har ingen makt över betalningen.
- Håll namnet och hälsningen du bifogar lagliga och hyfsade. De visas på en
  skärm, på scenen, framför ett rum fullt av människor.
- **En låtönskning är en dricks, inte en beställning.** Om artisten har slagit på låtönskningar
  kan du ge dricks till en låt — men pengarna är en frivillig dricks som vilken annan som helst,
  och att betala, eller att betala mest, **garanterar inte** att låten spelas. Det är artistens
  beslut.

## Overifierad dricks — läs den här

Revolut, MobilePay och Monzo ger en app **inget sätt att bekräfta att en betalning faktiskt
skett**. En dricks som skickas via de metoderna dyker upp på artistens skärm **i samma ögonblick som
fanset skickar formuläret** — vare sig de sedan genomför betalningen eller inte.

live.tips märker sådan dricks som **overifierad**, och det betyder exakt det: *någon sa
att de betalat.* Det är en scenaffekt, inte ett kvitto.

**Behandla aldrig en overifierad dricks som betalningsbevis.** Artister måste stämma av mot
sin egen Revolut-, MobilePay- eller Monzo-app. Dricks via Stripe är den enda live.tips faktiskt
kan bekräfta, och det är därför Stripe är den rekommenderade metoden.

## Reläet och drickssidorna

Drickssidor ligger på `tip.live.tips` och serveras av ett litet relä vi kör på Firebase. Det
erbjuds **kostnadsfritt, som en gentjänst, utan någon som helst garanti**. Det är best-effort:
det kan bli hastighetsbegränsat, det kan vara otillgängligt, och dricks kan bli försenad eller
gå förlorad. Hur länge en dricks behålls beror på om artisten är inloggad: för en **drickssida
utan konto bakom sig** behåller reläet med avsikt inget som skulle låta någon återskapa en dricks
efteråt — en levererad raderas i samma ögonblick som artistens skärm visar den, och en ej
levererad rensas inom cirka 70 minuter.
Det finns ett undantag: om artisten flyttar in sidan i ett konto under den tiden flyttas den
väntande dricksen till det kontots historik. Där tas namn och hälsningar bort efter 24
månader.
För ett **inloggat konto** skrivs dricksen in i den
artistens egen historik och behålls så länge som bandet, förutom att namn och hälsningar tas bort
efter 24 månader. Integritetspolicyn redogör för båda fallen i sin helhet.

- En drickssida **utan konto bakom sig raderas efter 90 dagars inaktivitet**.
- Vi kan **hastighetsbegränsa, blockera eller radera en drickssida** av de skäl och på det sätt som anges
  i *Innehåll, anmälningar och begränsningar*, nedan.
- Vi kan **ändra reläet eller stänga ned det helt**. Om vi någonsin gör det kommer uppsättningar med enbart Stripe
  och utan konto att fortsätta fungera, eftersom de aldrig var beroende av oss.

Du får inte använda reläet, en drickssida eller ett konto för att utge dig för att vara någon annan,
för att begå bedrägeri, för att publicera olagligt eller kränkande innehåll, för att samla in pengar
till välgörenhet, en sak eller en kampanj, för att kringgå hastighetsbegränsningarna eller
bottkontrollen, eller för att angripa tjänsten.

## Innehåll, anmälningar och begränsningar

**Anmäl något.** Om en drickssida eller något annat vi hostar ser olagligt ut eller bryter mot dessa
villkor, använd **Report this page** på själva sidan eller skriv till
**[contact@live.tips](mailto:contact@live.tips)**. Ange sidans adress, vad som är fel och varför, ditt
namn och din e-postadress, och bekräfta att din anmälan är korrekt såvitt du vet. Vi bekräftar att vi
tagit emot den och berättar vad vi beslutat.

**Vad vi får göra.** Vi får begränsa eller ta bort en sida, innehåll eller ett konto som är olagligt,
bryter mot dessa villkor eller äventyrar tjänsten eller andra människor. En människa beslutar, från fall
till fall. De enda automatiska verktygen är tekniska: hastighetsbegränsningar och bottkontrollen.

**Vad du får från oss.** Där vi har dina kontaktuppgifter berättar vi vad vi gjort, varför och hur du kan
bestrida det, senast när begränsningen börjar gälla. Svara på det meddelandet, eller skriv till samma
adress, så prövar vi beslutet på nytt. Du kan alltid vända dig till domstol.

**Kontaktpunkt.** [contact@live.tips](mailto:contact@live.tips) är också kontaktpunkten för användare och
för myndigheter enligt EU:s förordning om digitala tjänster (DSA). Du kan skriva på engelska eller finska.
Tjänsten drivs av Nikita Rabykin, Finland.

## Att avsluta det

- **Du** kan sluta när som helst: logga ut, ta bort ett band, radera en drickssida, eller
  avinstallera appen. Integritetspolicyn säger exakt vad var och en av dem raderar. Du kan
  också radera hela kontot i appen, eller skriva till
  **[contact@live.tips](mailto:contact@live.tips)** så gör vi det.
- **Vi** kan stänga av, återkalla eller radera ett konto, en drickssida, eller åtkomsten till
  tjänsten där den används till något av det som räknats upp ovan, eller där det skulle utsätta
  tjänsten eller andra människor för risk att låta den fortsätta. Hur det går till står i *Innehåll,
  anmälningar och begränsningar*.
- Om den hostade tjänsten någonsin läggs ned kommer vi att säga det på den här webbplatsen.
  Inget av värde är inlåst i den: pengarna finns redan på ditt eget betalkonto, appen är öppen
  källkod, och en uppsättning med enbart Stripe och utan konto behövde aldrig oss alls.

## Ingen garanti

live.tips tillhandahålls **”i befintligt skick”, utan garanti av något slag**, uttrycklig eller underförstådd,
inklusive garanti om säljbarhet, lämplighet för ett visst ändamål eller
frånvaro av intrång. Detta är standardpositionen i MIT, och den är menad bokstavligt.

Vi lovar inte att programvaran är fri från buggar, att appen visar varje dricks,
att ditt konto synkar, att reläet går att nå under ditt set, eller att någon tredjepartstjänst
uppför sig.

## Ansvar

live.tips är kostnadsfritt. **I den utsträckning lagen tillåter ansvarar vi inte** för förlust eller
skada som uppstår ur din användning av det. Det inkluderar utebliven, försenad, dubblerad eller ej
levererad dricks; dricks som visas som overifierad men aldrig betalades; data som inte gick att synka,
eller som försvann med ett konto du inte kunde återställa; förlorad inkomst; en enhet som slutade
fungera på scenen; handlingar, avbrott eller beslut hos Stripe, Revolut, MobilePay, Monzo, Google, Apple,
Cloudflare eller GitHub; och allt du förlorade för att du förlitade dig på en siffra på en skärm.

Om vi ändå är ansvariga är vårt sammanlagda ansvar gentemot dig begränsat till **100 euro**.

Ingen av dessa två begränsningar gäller för:

- **uppsåt eller grov vårdslöshet**, eller bedrägeri;
- **dödsfall eller personskada**;
- dina rättigheter enligt **dataskyddslagstiftningen**;
- **tvingande produktansvar**, eller något annat som inte lagligen kan begränsas.

Om du är **konsument** behåller du varje **tvingande rättighet som din lokala lag ger dig**. Inget här
tar bort dem.

## Programvaran är din

live.tips är MIT-licensierad. Du får **läsa, forka, ändra, självhosta och köra den själv**
— inklusive reläet. Om du inte gillar hur vi driver tjänsten är det ärliga svar som
öppen källkod ger dig: kör din egen. Källkoden finns på
[github.com/mekedron/live.tips](https://github.com/mekedron/live.tips).

Inget i dessa villkor begränsar de rättigheter MIT-licensen ger dig över själva koden;
dessa villkor styr den **hostade tjänsten** — den här webbplatsen, kontona och reläet vi kör.

## Ändringar

Vi kan ändra dessa villkor när lagen, säkerheten eller själva tjänsten kräver det, eller för att rätta och
förtydliga dem. **Vi berättar det för dig i appen**: när du öppnar den visas ett meddelande om vad som
har ändrats och från när. Vi skickar inga enskilda e-postmeddelanden om ändringar, om inte lagen kräver
en annan form av meddelande.

En ändring gäller för dig **en månad efter att appen första gången visar dig meddelandet**, eller när du
accepterar ändringen, om det sker tidigare. Till dess gäller den version du hade innan. Den kan gälla
tidigare bara om lagen eller en brådskande säkerhetsrisk kräver det. Att stänga meddelandet innebär inte
att du accepterar. Om du inte går med på ändringen, sluta använda tjänsten och radera ditt konto; det är
gratis, och du kan göra det när som helst.

Två slags ändringar gäller **bara om du accepterar dem**: en ändring som är väsentligt till din nackdel,
och en ändring av [Personuppgiftsbiträdesavtalet](/sv/dpa/), med undantag för listan över företag vi
anlitar, som följer sin egen regel där.

Den här versionen gäller genast för den som börjar använda tjänsten eller accepterar den. Varje tidigare
version finns i den publika git-historiken, så du kan se exakt vad som ändrades och när.

## Lag och tvister

Finsk lag tillämpas på dessa villkor, och tvister avgörs av finsk domstol. Om du är **konsument**
behåller du det tvingande skyddet i det land där du bor, och varje rätt du har att väcka eller bemöta
talan i det landets domstolar.

Om något av dessa villkor visar sig vara ogiltigt förblir de övriga i kraft.

## Kontakt

**[contact@live.tips](mailto:contact@live.tips)** — en riktig människa läser den.

## Språk

Dessa villkor publiceras på alla språk webbplatsen stöder, som en service. Om en
översättning och den engelska versionen inte stämmer överens är **den engelska versionen originalet**.
Om du är konsument och har förlitat dig på en översättning används skillnaden inte mot dig.
