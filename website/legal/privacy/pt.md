---
title: Política de Privacidade
description: O live.tips não instala cookies próprios, não tem publicidade nem rastreio entre sites, apenas estatísticas de visitas básicas e sem cookies, e funciona sem conta nenhuma. Se optar por iniciar sessão, aqui fica exatamente o que é guardado, onde, por quem e durante quanto tempo.
updated: 2026-12-30
updated_label: Última atualização em 30 de dezembro de 2026
---

O live.tips é um frasco de gorjetas open source para artistas. É gerido por **Nikita Rabykin**,
um programador individual na Finlândia, não uma empresa. Se alguma coisa aqui em baixo lhe
interessar, escreva para **[contact@live.tips](mailto:contact@live.tips)** — esse endereço chega a
uma pessoa.

Esta política é honesta quanto às partes aborrecidas. Preferimos dizer «guardamos o seu
nome durante o tempo que mantiver a banda» a afirmar que não guardamos nada e estar errados.

## A versão curta

- **A conta é opcional.** A app funciona sem conta nenhuma, e isso continua a ser a
  predefinição. Se quiser as suas bandas e o seu histórico num segundo dispositivo, pode
  iniciar sessão — e então parte disso fica guardado num servidor, e mais do que antes. O
  que é o quê está explicado em baixo.
- **Nós não instalamos cookies.** A Cloudflare, que protege o site, pode instalar um cookie de
  segurança estritamente necessário. As páginas de pagamento da própria Stripe usam os cookies
  da Stripe.
- **Estatísticas de visitas básicas, e mais nada.** Usamos o Cloudflare Web Analytics para
  ver, aproximadamente, quantas pessoas nos visitam. Não instala cookies e não o segue para
  outros sites. Não há publicidade.
- **Se iniciar sessão, podemos ver o seu endereço de e-mail.** Com Iniciar sessão com a Apple
  pode escondê-lo. Só o usamos para lhe escrever sobre o próprio serviço, nunca para
  marketing.
- **Nunca tocamos no seu dinheiro.** As gorjetas vão diretamente do fã para a conta
  Stripe, Revolut, MobilePay ou Monzo do próprio artista. Nunca há qualquer saldo live.tips.
- **Sem conta e apenas com Stripe, a sua chave e as suas gorjetas nunca chegam a um servidor
  live.tips.** Se iniciar sessão, as suas gorjetas passam por nós, para que as possamos colocar
  nos seus outros dispositivos. Esse é o custo honesto de iniciar sessão, e está exposto por
  completo em baixo.
- **Uma chave Stripe que liga na app atual fica nos seus dispositivos,** com ou sem sessão
  iniciada. O nosso servidor não a consegue ler. As chaves que artistas com sessão iniciada
  ligaram numa versão anterior continuam no nosso servidor, cifradas, até o artista fazer a
  mudança ou nós as apagarmos. Ver *Chaves Stripe que ainda guardamos*.
- **As notificações push são novas, opcionais e apenas para contas com sessão iniciada.**
  Nada é enviado para um dispositivo que nunca as ativou, e um dispositivo sem conta nunca
  recebe nenhuma.
- Os servidores que mantemos estão na Firebase, da Google. Só existem se um artista ativar
  o Revolut, o MobilePay ou o Monzo — ou se iniciar sessão. O próprio início de sessão (Firebase
  Authentication) é tratado nos **Estados Unidos**.

## Quem é responsável pelo quê

- **Nós somos o responsável pelo tratamento** (quem decide porquê e como os dados são usados) no
  que toca às contas e aos dispositivos, à segurança e ao combate ao abuso, às estatísticas de
  visitas e aos e-mails sobre o serviço.
- **O artista é o responsável pelo tratamento das gorjetas dos seus fãs**: os nomes, as
  mensagens, os valores e os pedidos de música. O mesmo se aplica aos outros pagamentos da
  conta do artista que a Stripe nos comunica. Tratamos ambos por conta do artista, como seu
  subcontratante, ao abrigo do nosso [Acordo de Tratamento de Dados](/pt/dpa/). Se é fã, ou
  pagou ao artista por outra coisa, é o artista quem responde pelos seus dados. Pode contactar
  o artista ou contactar-nos a nós; transmitimos ao artista o que lhe diz respeito e ajudamo-lo
  a responder.

## Este site

O site é estático e está alojado no **GitHub Pages**. Enquanto alojamento, o GitHub recebe
o endereço IP e o user-agent do navegador de todas as pessoas que carregam uma página —
isto é o registo comum de um servidor web, acontece antes de qualquer código nosso correr
e não o podemos desligar. O GitHub trata esses dados ao abrigo da sua própria
[declaração de privacidade](https://docs.github.com/en/site-policy/privacy-policies/github-privacy-statement).
Não lemos esses registos e o GitHub não nos os mostra.

O site é entregue através da **Cloudflare**, que por isso também vê o endereço IP e o
user-agent do navegador de cada pedido, e filtra o tráfego malicioso. Para distinguir pessoas de
bots, a Cloudflare pode executar uma pequena verificação no seu navegador e instalar um **cookie de
segurança estritamente necessário** (como `cf_clearance` ou `__cf_bm`). Nós não conseguimos ler nada
sobre si a partir dele.

Para além dos scripts da própria Cloudflare para segurança e velocidade, estas páginas carregam
**uma única coisa de terceiros**: o pequeno script do Cloudflare Web Analytics descrito em baixo. As fontes, os ícones e as
imagens são servidos pelo próprio live.tips. Não há Google Analytics, não há gestor de
etiquetas, não há píxel publicitário, não há widget incorporado.

### Estatísticas de visitas

Usamos o **Cloudflare Web Analytics** porque queremos saber se alguém usa sequer este projeto.
Corre neste site e na **versão para navegador** da app, que é servida a partir do mesmo
endereço. Diz-nos, em totais: quantas visitas houve, que páginas foram abertas, de que site
veio uma visita, o país, o tipo de navegador, de sistema e de dispositivo, e a rapidez com que
as páginas carregaram. As páginas de gorjetas que os fãs abrem em `tip.live.tips` não o
incluem.

Não instala cookies, não guarda nada no seu navegador e não o rastreia noutros sites. Não
associamos estas estatísticas à sua conta, e elas nunca incluem as suas gorjetas, a sua chave
Stripe nem nada do que escreva. Se preferir que a sua visita não seja contada, um bloqueador
de conteúdos que bloqueie `cloudflareinsights.com` impede-o, e tudo continua a funcionar.

Estas páginas do site guardam **dois valores no `localStorage` do seu navegador**, ambos definidos
por si, ambos legíveis apenas a partir deste endereço, e nenhum deles é alguma vez enviado seja para
onde for (a versão para navegador da app guarda mais; ver *Modo um*):

| Chave | O que memoriza |
| --- | --- |
| `lt-landing-theme` | se escolheu cores claras, escuras ou automáticas |
| `lt-langbar-dismissed` | que fechou o banner «também disponível no seu idioma» |

Limpar o armazenamento do navegador apaga-os. Não são cookies, não são partilhados e não
identificam ninguém.

## A app tem dois modos, e a diferença entre eles é toda a história

Tudo o que se segue depende de uma pergunta: **iniciou sessão?**

### Modo um — sem conta. Continua a ser a predefinição, continua igual.

A app corre **no dispositivo do próprio artista**, e tudo o que sabe vive aí:

- A **chave restrita do Stripe** é guardada no porta-chaves do dispositivo (Keychain do
  iOS/macOS, Keystore do Android) e só é enviada para `api.stripe.com`. **Na versão para navegador
  não há porta-chaves:** a chave é guardada no armazenamento do próprio navegador, que oferece uma
  proteção mais fraca. Use a versão para navegador apenas num dispositivo em que confie, e prefira
  uma app instalada sempre que puder.
- O **histórico de gorjetas, o histórico de sessões, a meta, a lista de pedidos de música e
  as definições da app** são guardados no armazenamento local do dispositivo. Isto inclui os
  nomes e as mensagens que os fãs juntam às suas gorjetas.
- **Remova os seus perfis na app antes de a desinstalar.** Nos dispositivos Apple, a chave pode
  permanecer no porta-chaves depois da desinstalação, e no Android a sua própria cópia de segurança
  da Google pode incluir os dados da app. Também pode revogar a chave no Stripe a qualquer momento.
  Não há cópia de segurança na nuvem do nosso lado.

**Apenas com Stripe, nunca recebemos nada disto.** Se ativar o Revolut, o MobilePay ou o Monzo, é
criada uma página de gorjetas no nosso servidor, ver *O relé*. A app em si não traz nenhum SDK de análise, nenhum relator de
falhas e nenhum código publicitário — nenhum, nem sequer desativados. O único acréscimo está
na **versão para navegador**, em que a página que carrega a app inclui as estatísticas de
visitas descritas em *Este site*. (As notificações push existem, mas são uma funcionalidade de
sessão iniciada e estão desligadas até que as ative — ver *Modo dois*. Um dispositivo sem
conta nunca recebe nenhuma.)

Três esclarecimentos, para que isto continue exatamente verdadeiro:

- A app procura as **taxas de câmbio** uma vez por dia em APIs públicas de taxas
  (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`). São simples pedidos de
  uma lista pública de taxas. Não transportam qualquer informação sobre si, sobre o artista
  ou sobre qualquer gorjeta — mas, como qualquer pedido web, revelam o seu endereço IP a
  esses serviços.
- Se usar a **versão para navegador** da app, o seu navegador transfere-a do nosso alojamento
  estático, e aplicam-se as estatísticas de visitas (ver *Este site*, acima).
- A app inclui o software **Firebase** da Google, que arranca com a app mesmo que nunca inicie
  sessão. A versão para navegador carrega esse software, e o motor que desenha a app, a partir dos
  servidores da Google (`gstatic.com`), pelo que a Google vê o seu endereço IP. Não lhe são entregues
  quaisquer gorjetas nem qualquer chave Stripe.

### Modo dois — iniciou sessão. Então alguns dados saem do dispositivo, de propósito.

Iniciar sessão é um ato deliberado. Nada inicia sessão por si, e nada na app deixa de
funcionar se nunca o fizer. Inicia sessão porque quer um segundo dispositivo: o telemóvel no
bolso e o tablet em palco a mostrarem a mesma noite, as mesmas bandas, o mesmo histórico.

Isso só funciona se um servidor os guardar. **Por isso guarda, e esse é o custo honesto do
segundo dispositivo.**

O servidor é a **Firebase**, que é a Google. Há três formas de ter uma conta:

- **Iniciar sessão com a Apple** ou **Iniciar sessão com a Google** — o Firebase Auth recebe
  aquilo que o fornecedor entregar: um id de utilizador (uid) e, normalmente, um endereço de
  e-mail e um nome. (Com a Apple pode esconder o seu e-mail; a Apple dá-nos então um endereço
  de reencaminhamento em vez dele, e entrega o seu nome apenas na primeiríssima vez que inicia
  sessão.)
- **Uma conta de convidado** — uma conta anónima sem e-mail e sem nome. Sincroniza e pode ser
  revogada, mas não há nada com que a recuperar se perder o dispositivo. É um uid e mais nada.
  As gorjetas por cartão funcionam de outra forma para um convidado, ver *A sua chave Stripe
  quando inicia sessão*, e uma conta de convidado não recebe notificações push.

**Podemos ver esse endereço de e-mail e esse nome.** Aparecem na nossa consola da Firebase, na
lista de contas. Usamo-los para gerir a sua conta e, raramente, para lhe escrever sobre o
próprio serviço: um problema que o afeta, uma alteração importante ou uma pergunta sobre se o
serviço deve continuar. Não enviamos marketing nem newsletters, e não damos o endereço a
ninguém, exceto às empresas que transportam a mensagem por nós (ver *Quem trata o quê*). Se
não quiser receber esses e-mails, diga-o numa resposta e deixaremos de os enviar.

Assim que inicia sessão, a conta ganha o seu próprio canto privado na base de dados **Cloud
Firestore** da Google, em `users/<your uid>/`. As regras de segurança atribuem esse canto a
esse uid **e a mais ninguém** — nenhuma outra conta o consegue ler, adivinhação de URLs
incluída. Lá dentro:

| O quê | Porque está lá |
| --- | --- |
| As suas **bandas** — nomes, o país onde recebe os pagamentos, definições do frasco de gorjetas e dos métodos de pagamento, texto do cartaz, metas, e a sua **lista de pedidos de música** | para que uma banda exista em todos os dispositivos em que iniciar sessão |
| O **estado da ligação à Stripe de cada banda** — modo de teste ou real, o tipo e os quatro últimos caracteres da chave (`rk_live_…wxyz`), quando fez a ligação, o nosso id da ligação, o id da Stripe para o webhook e quando a Stripe nos contactou pela primeira vez | para que todos os dispositivos possam mostrar se as gorjetas por cartão estão ligadas |
| Uma **lista das gorjetas por cartão guardadas** — o id da Stripe de cada gorjeta, em que ponto do seu histórico está e quando a guardámos, sem nomes e sem mensagens | para que uma gorjeta comunicada duas vezes seja guardada uma só vez |
| As **definições da app**, incluindo as suas preferências de notificações | para que um dispositivo que acrescente já esteja configurado |
| Os **registos de sessões e o histórico de gorjetas** — incluindo **os nomes e as mensagens que os fãs juntam às suas gorjetas**, e qualquer **música que um fã tenha pedido** | porque esse histórico é exatamente aquilo que pediu para ver no outro dispositivo |
| A **sessão ao vivo** que está a decorrer neste momento | para que um segundo ecrã possa juntar-se ao concerto de hoje |
| Os seus **dispositivos** — o nome que cada um se dá a si próprio («iPhone do Nikita»), a sua plataforma e modelo, o seu idioma de interface, se é um dispositivo partilhado do local, para que bandas tem uma chave Stripe e os quatro últimos caracteres dessa chave, se consegue ler um código, o id da última transferência de uma chave para ele, quando foi visto pela primeira e pela última vez, e (se ativou as notificações) um **token push** | para que Definições → Segurança os possa listar, para que a app lhe possa dizer onde está a sua chave, para que possa transferir a chave para outro dispositivo, para que uma notificação chegue ao dispositivo certo no idioma certo, e para que possa revogar um |
| Um pequeno **documento de perfil** — o nome de conta que escolheu, qual o fornecedor que usou, que versão dos termos aceitou, em que idioma e quando, e quando a app lhe mostrou pela primeira vez uma alteração a esses termos | para que o seletor de contas o possa identificar, e para que possamos saber que termos se aplicam a si |
| As **formas de início de sessão que manteve** da última vez que as escolheu em “Sign out everywhere else” — o id que a Google ou a Apple deu à sua conta e desde quando é válido | para que só estas possam abrir a sua conta |
| Um **feed do sino** — uma lista limitada das gorjetas e pedidos de música recentes que chegaram enquanto não estava a decorrer nenhum concerto | para que possa pôr-se a par do que perdeu |

Agora a parte importante, sem rodeios: **sem conta e só com a Stripe, o nome e a mensagem de um
fã nunca chegam ao nosso servidor. Com conta, ficam guardados nos servidores da Google sob o
uid do artista, como parte do histórico sincronizado desse mesmo artista** e — como explicam as
secções seguintes — **é agora sobretudo o nosso servidor que os escreve lá.** Nenhuma outra
conta os consegue ler, e nada é deduzido a partir deles. Enquanto operador, temos acesso
técnico à base de dados, e usamo-lo apenas para operar, proteger e reparar o serviço. Os nomes
e as mensagens são removidos ao fim de **24 meses**; os valores ficam durante o tempo que a
banda existir.

Terminar a sessão devolve o dispositivo ao modo local. Não apaga os dados da conta — ver
*Apagar coisas*, mais abaixo.

#### A sua chave Stripe quando inicia sessão

**Uma chave que liga na app atual fica nos seus dispositivos.** A app guarda-a no dispositivo
onde a cola e usa-a apenas para falar com a Stripe. O nosso servidor não a consegue ler nem
usar. A chave só passa pelo nosso servidor se a transferir para outro dispositivo, e nesse caso
vai cifrada e não a conseguimos abrir. Isto vale com conta, como convidado e sem conta.

- **Numa app instalada**, a chave está no porta-chaves do dispositivo.
- **Num navegador, a chave de um artista com sessão iniciada está agora também no armazenamento
  desse próprio navegador.** Essa proteção é mais fraca do que a de um porta-chaves: um script
  nocivo na nossa página poderia lê-la. Use a versão para navegador apenas num dispositivo em
  que confie, e prefira uma app instalada sempre que puder.
- **Outro dispositivo só recebe a chave se a puser lá,** colando-a ou transferindo-a, ver em
  baixo. Um dispositivo sem a chave continua a poder fazer concertos e mostra as suas gorjetas.
- **Um dispositivo partilhado do local nunca recebe uma chave.**

#### O que guardamos em vez da chave

Se tiver sessão iniciada com a Apple ou a Google, a app configura um **webhook** na sua conta
Stripe, para que as gorjetas por cartão cheguem a todos os seus dispositivos. Trata-se de um
endereço no nosso servidor ao qual a Stripe comunica os pagamentos. Para cada banda guardamos:

- o **segredo de assinatura** do webhook. Prova que um aviso vem mesmo da Stripe. Não dá
  qualquer acesso à sua conta Stripe. Guardamo-lo cifrado (uma chave AES-256 por segredo, ela
  própria envolvida pela Google Cloud KMS);
- os **ids** da sua conta, da banda, do webhook e do webhook que este substituiu, e se está em
  modo de teste ou real;
- os ids do seu **link de gorjetas** e dos seus **links de pedido de música**, incluindo os
  anteriores, com os títulos das músicas, para que possamos reconhecer uma gorjeta;
- uma **marca** aleatória que mostra quais das suas bandas partilham uma mesma conta Stripe,
  para que um pagamento num leitor de cartões seja contado uma só vez;
- **quando** fez a ligação, quando a Stripe nos contactou pela primeira vez e até onde já
  chegámos a listar as suas gorjetas mais antigas.

Nenhuma conta consegue ler este registo, nem sequer a sua. As partes de que a sua app precisa
estão na tabela acima. O registo desaparece quando desliga a Stripe, remove a banda ou apaga a
conta.

**Uma conta de convidado não tem webhook e, assim que a chave de um convidado esteja apenas no
dispositivo dele, não guardamos nenhum registo destes para ela.** As gorjetas por cartão só
chegam enquanto a app estiver aberta no dispositivo que tem a chave. É esse dispositivo que
pergunta à Stripe e guarda as gorjetas na conta do convidado. O mesmo se aplica a um artista
com sessão iniciada cuja chave não permita webhooks, até que crie uma nova.

#### O que a Stripe nos comunica, também quando não é uma gorjeta

Um webhook não pode ser limitado às gorjetas. **A Stripe comunica-nos cada checkout concluído e
cada pagamento bem-sucedido na sua conta Stripe,** também os que não têm nada que ver com o
live.tips. Um aviso destes pode conter o que a Stripe sabe sobre o pagador, como um nome, um
endereço de e-mail, um valor e os últimos dígitos de um cartão.

O nosso servidor lê cada aviso para perceber se é uma gorjeta. **Uma gorjeta** é um pagamento
através de um dos seus links live.tips, ou um pagamento num leitor de cartões. Os pagamentos
num leitor de cartões não trazem nada que distinga uma gorjeta de uma venda, por isso **cada um
deles conta como gorjeta**, sem nome. Quando a app vai buscar pela primeira vez as gorjetas
anteriores, recua no máximo até dois dias antes de você ter criado a banda, por isso as vendas
num leitor de cartões anteriores à ligação da Stripe também podem aparecer como gorjetas. Se
também vende coisas com um leitor de cartões, use uma conta Stripe separada para isso.

**De tudo o resto não guardamos nada:** nem nome, nem valor, nem cópia do aviso, nem qualquer
entrada de registo com o seu conteúdo.

Enquanto faz a ligação, a Stripe comunica-nos também uma alteração ao seu link de pagamento. A
app faz essa alteração para testar a ligação, e o aviso não contém nada sobre qualquer pagador.

#### Transferir a chave para outro dispositivo

Pode transferir a chave entre dois dispositivos com sessão iniciada na sua conta. Um mostra um
código, o outro lê-o. **A chave passa pelo nosso servidor cifrada, e não a conseguimos abrir:**
aquilo que a abre está apenas no código que aparece no ecrã, e isso nunca chega até nós.
Enquanto a transferência está aberta, guardamos também os ids da banda e do dispositivo que a
pediu. A chave cifrada pode ser obtida durante cinco minutos, e apenas a partir da sua conta. O
registo é apagado quando o outro dispositivo tem a chave; caso contrário, no prazo de cerca de
15 minutos.

#### Chaves Stripe que ainda guardamos

As versões anteriores da app passavam para o nosso servidor a chave de um artista com sessão
iniciada ou de um convidado. Se ligou a Stripe dessa forma, isto aplica-se até fazer a
mudança, e no máximo até 15 de janeiro de 2027:

- **A chave continua no nosso servidor,** cifrada da mesma forma que o segredo de assinatura.
  Nenhuma conta a consegue voltar a ler, nem sequer a sua. O nosso servidor consegue
  decifrá-la.
- **Usamo-la apenas para aceder à Stripe por si:** para criar e alterar os seus links de
  gorjetas e links de pedido de música, para ler as suas gorjetas e para gerir um webhook
  quando a chave o permite. Para isto, a sua app chega à Stripe através do nosso servidor.
- **Com a chave guardamos** os ids da sua conta e da banda, e o seu link de gorjetas e links de
  pedido de música com os títulos das músicas. Se a chave permitia um webhook, guardamos também
  o id e o segredo de assinatura desse webhook.
- **Quando lemos as suas gorjetas, o nosso servidor encontra também os outros pagamentos da sua
  conta Stripe.** Não guardamos nada deles.
- **O nosso servidor não aceita chaves novas.** Uma versão anterior da app já não consegue ligar
  nenhuma. Recarregue a página ou atualize a app para ligar o Stripe; a chave nova fica então no
  seu dispositivo.

**Como termina.** A app vai pedir-lhe que crie uma chave nova na Stripe, que passa então a
ficar no seu dispositivo. **O último dia para isso é 14 de janeiro de 2027**, o mesmo dia
para todos. **Assim que a sua chave nova estiver ligada, apagamos a nossa cópia da antiga.**
Apague também a chave antiga na Stripe; a app mostra-lhe qual é.

**Se não fizer a mudança a tempo, apagamos a chave guardada a 15 de janeiro de 2027.** Até
ser apagada, a chave continua cifrada, e usamo-la apenas como descrito acima. Os fãs
continuam a poder pagar-lhe, mas as gorjetas por cartão podem deixar de chegar à app até
ligar uma chave nova. Conservamos o registo dos links de gorjetas da banda, sem a chave,
para que os seus links continuem a ser reconhecidos quando voltar.

#### O que muda ao iniciar sessão

Dito sem eufemismos: **para uma conta com sessão iniciada há um servidor live.tips no caminho
entre a Stripe e o seu histórico.** Continuamos a nunca tocar no dinheiro — uma gorjeta por
cartão é criada na sua conta Stripe, é liquidada no seu saldo Stripe e é paga segundo o seu
calendário Stripe. O que muda ao iniciar sessão é o caminho dos *dados*, não o caminho do
*dinheiro*. Se nunca iniciar sessão, nada disto se aplica e a app continua a comunicar
diretamente com `api.stripe.com` e com mais ninguém.

#### Acrescentar um dispositivo por código QR

Para acrescentar um dispositivo, mostra um código QR a partir de um dispositivo onde já tem
sessão iniciada. O código é aleatório, **de uso único, e expira em dois minutos**, e o
dispositivo novo não recebe nada até que toque em *confirmar* no antigo. Enquanto esse aperto
de mão está aberto, guardamos o código, o nome que o dispositivo novo se deu a si próprio e a
sua plataforma — e o registo é apagado quando expira. Um código QR fotografado não serve de
nada sem o seu toque de confirmação. Acrescentar um dispositivo nunca lhe dá a sua chave
Stripe.

## Pedidos de música

Uma banda pode ativar os **pedidos de música**: os fãs escolhem então uma música da lista do
artista e, opcionalmente, pagam para a fazer subir na fila. Um pedido é apenas uma gorjeta
que também transporta **qual a música** que foi pedida — por isso o mesmo nome e mensagem que
um fã pode juntar a uma gorjeta aplicam-se também aqui, e é guardado e conservado exatamente
como qualquer outra gorjeta (em baixo). A fila pública que um fã vê mostra apenas **os totais
por música** — quanto uma música angariou e em que posição está — e não transporta **nenhum
nome de fã**. Sem conta, toda a lista de pedidos de música e o seu histórico vivem apenas no
dispositivo.

## Notificações push

Quando tem sessão iniciada, a app pode enviar-lhe uma **notificação push** — mas apenas se a
ativar, por dispositivo, e apenas depois de o sistema operativo do seu dispositivo conceder
permissão. Existe para uma só coisa: uma gorjeta ou um pedido de música que chega **enquanto
não está a decorrer um concerto**, para que fique a saber da gorjeta que de outra forma teria
perdido. Uma gorjeta que chega enquanto o seu palco está ao vivo não envia nada — já a está a
ver.

Há uma exceção. Se o nosso servidor ainda guardar a sua chave Stripe, enviamos-lhe também
**um** lembrete, antes do último dia para criar uma chave nova que fica no seu dispositivo.
Chega a cada dispositivo em que ativou as notificações. Anotamos na sua conta quando o
enviámos, para que não o receba duas vezes. A anotação é apagada com a sua conta.

- Para entregar uma notificação push, o **Firebase Cloud Messaging (FCM)** da Google precisa
  de um **token push** do dispositivo. Nos dispositivos Apple, a mensagem passa também pela Apple.
  Guardamos o token, e o idioma de interface do
  dispositivo, no registo do próprio dispositivo sob a sua conta, e é apagado no momento em
  que desativa as notificações, revoga o dispositivo ou termina a sessão. Os tokens mortos
  são removidos automaticamente.
- A própria notificação diz o que chegou — um valor, e o nome de um fã ou o título de uma
  música, se o deixaram. A mesma lista curta é mantida no **feed do sino** da sua conta,
  limitada às cem entradas mais recentes, para que possa percorrer o que chegou enquanto
  estava ausente.
- Na web, entregar uma notificação push exige um pequeno **service worker** na raiz do site e
  o SDK de mensagens da Firebase, que o seu navegador transfere da Google (`gstatic.com`) da
  primeira vez. A notificação push web é depois transportada pelo próprio serviço de push do
  seu navegador (no caso do Chrome, é o da Google). Não guardamos nenhum token push a não ser que
  tenha ativado as notificações.
- **Uma conta de convidado e um dispositivo sem conta não recebem notificações**, porque uma
  notificação push precisa de uma conta a que possamos entregar e de um token que escolheu
  dar.

## Onde tudo isto vive fisicamente

A Cloud Firestore, as nossas Cloud Functions e a chave da Cloud KMS que protege os segredos
acima referidos estão alojadas na **União Europeia** — a base de dados na multirregião `eur3`
da Google, as funções e o key ring em `europe-west1`.

**O Firebase Authentication funciona nos Estados Unidos.** Se iniciar sessão, o seu id de utilizador
e, a não ser que seja convidado, o seu endereço de e-mail e o seu nome são tratados aí. O Firebase
Cloud Messaging, que transporta as notificações push, pode tratar dados em qualquer lugar onde a
Google tenha instalações. A Resend, que transporta o nosso e-mail, guarda os seus dados nos Estados
Unidos. A Cloudflare e o GitHub funcionam através de servidores em todo o mundo.

Estas transferências assentam no **Quadro de Privacidade de Dados UE-EUA** quando a empresa está
certificada e, nos restantes casos, nas **cláusulas contratuais-tipo** da Comissão Europeia incluídas
nos termos de tratamento de dados dessa empresa. Escreva-nos se quiser saber onde as pode ler.

A Google atua como nosso subcontratante ao abrigo dos
[termos de privacidade e segurança da Firebase](https://firebase.google.com/support/privacy)
e da sua própria [política de privacidade](https://policies.google.com/privacy). Como
qualquer grande fornecedor, a Google pode envolver infraestrutura fora da UE para suporte e
segurança; isso é regido por esses termos, não por nós. As notificações push, uma vez
entregues ao Firebase Cloud Messaging e ao serviço de push do seu navegador ou telemóvel,
viajam pela infraestrutura dessas empresas até chegarem ao seu dispositivo.

## Stripe

Quando um fã paga com cartão, está na página de pagamento da **Stripe**, não na nossa. A
Stripe recolhe e trata os dados de pagamento como responsável pelo tratamento independente,
ao abrigo da [Política de Privacidade da Stripe](https://stripe.com/privacy). Nunca vemos
números de cartão.

A app também trata como gorjetas os pagamentos feitos num leitor de cartões na mesma conta Stripe,
pelo que esses pagamentos, sem nome, aparecem no histórico do artista.

A forma como as suas gorjetas lhe chegam depende do modo:

- **Sem conta**, a app do artista lê as suas próprias gorjetas no Stripe usando a chave
  restrita do próprio artista — diretamente do dispositivo para `api.stripe.com`. **Não há
  nenhum servidor live.tips nesse caminho.**
- **Com sessão iniciada com a Apple ou a Google**, a Stripe comunica os pagamentos ao nosso
  servidor, e nós guardamos as gorjetas no histórico Firestore do próprio artista. Um
  dispositivo que tenha a chave também lê ele próprio as gorjetas na Stripe, durante um
  concerto e para recuperar as anteriores, e envia-as para o nosso servidor, que guarda cada
  gorjeta uma só vez. **Neste modo há um servidor live.tips no caminho** — para os dados da
  gorjeta, nunca para o dinheiro. O nome e a mensagem de um fã, se tiver deixado algum, viajam
  com a gorjeta para o histórico do próprio artista e param aí. Com cada gorjeta guardamos a
  referência do pagamento atribuída pela Stripe.
- **Como convidado**, o dispositivo lê as gorjetas diretamente na Stripe e guarda-as no
  histórico Firestore do próprio convidado.
- **Enquanto ainda guardarmos uma chave anterior**, a app lê as gorjetas na Stripe através do
  nosso servidor.

## O relé — apenas se o Revolut, o MobilePay ou o Monzo estiverem ativados

As configurações apenas com Stripe e sem conta nunca tocam nisto.

O Revolut, o MobilePay e o Monzo não oferecem qualquer forma de uma app confirmar que um
pagamento aconteceu, por isso essas gorjetas passam por um pequeno relé open source que
mantemos na **Firebase** — Cloud Functions e Firestore em `europe-west1`, com a página de
gorjetas do fã servida a partir de **`tip.live.tips/t/<id>`**. Nunca toca no dinheiro. Para
que o seu dispositivo possa gerir a página, a app cria um **id de utilizador anónimo** no Firebase
Authentication, sem nome e sem e-mail. Aqui está tudo o que o relé trata.

### O que o artista guarda

Criar uma página de gorjetas guarda o **nome público do artista, a sua mensagem pública, a
sua moeda e os identificadores de pagamento que escolheu publicar** (o seu link de pagamento
Stripe, o nome de utilizador Revolut, o Box ID do MobilePay, o nome de utilizador Monzo) e,
se os pedidos de música estiverem ativados, **a sua lista pública de músicas e os respetivos
preços por música**. Tudo isto é informação que o artista está deliberadamente a publicar
para os fãs, de qualquer forma.

- **Conservação: uma página de gorjetas sem conta por trás é apagada automaticamente após 90
  dias de inatividade.** Uma página de gorjetas que pertence a uma conta com sessão iniciada
  vive tanto tempo quanto a banda a que pertence.
- O artista pode apagá-la **imediatamente** a partir da app, a qualquer momento.
- Não é recolhido aqui qualquer endereço de e-mail, palavra-passe, nome legal ou dados
  bancários.
- O segredo da página é guardado **apenas como hash**. Não lhe conseguiríamos dizer o segredo
  se nos perguntasse; só conseguimos verificar um.

### O que um fã envia

O formulário de gorjeta pede um **valor** e, opcionalmente, um **nome** e uma **mensagem** —
e, para um pedido de música, qual a música. É esse o formulário todo. Sem e-mail, sem número
de telefone, sem conta. Pode dar gorjeta sem nome nem mensagem; não acontece nada se os omitir. Ambos
podem ser mostrados num ecrã perante o público, por isso, por favor, não escreva nada sensível sobre
si nem sobre mais ninguém.

Para onde vai esse texto escrito pelo fã, e durante quanto tempo, depende de o artista ter ou
não sessão iniciada:

- **Se a página de gorjetas não tiver conta por trás**, a gorjeta é escrita numa **fila de
  entrega** — um único documento que existe para ser entregue ao ecrã do artista. Quando o
  ecrã mostra a gorjeta, **o dispositivo do artista apaga esse documento.** A eliminação *é* a
  confirmação de receção. Se o ecrã do artista estiver offline — telemóvel bloqueado, sem
  rede — a gorjeta **espera nessa fila durante cerca de uma hora**, para não se perder
  pura e simplesmente, e passa no momento em que o ecrã se voltar a ligar. Se ninguém se
  voltar a ligar, é **apagada sem ser vista**, varrida de acordo com um horário. Para um
  artista sem conta, **essa fila é o único sítio onde texto escrito por um fã é guardado no nosso
  servidor, e é limpa no prazo de cerca de 70 minutos.**
  Há uma exceção: se, nesse período, o artista mover a página para uma conta, as gorjetas em
  espera passam para o histórico dessa conta. Aí, os nomes e as mensagens são removidos ao fim
  de 24 meses.
  Para detetar toques duplos, guardamos também
  uma impressão digital unidirecional de uma gorjeta até chegar a gorjeta seguinte ou a página ser
  apagada.
- **Se a página de gorjetas pertencer a uma conta com sessão iniciada**, não há fila. O nosso
  servidor escreve a gorjeta **diretamente no histórico do próprio artista** sob o seu uid —
  na sessão de hoje se estiver a decorrer um concerto, ou no arquivo da própria banda se não.
  Aí fica **durante o tempo que a banda existir**, exceto que **o seu nome e a sua mensagem são
  removidos ao fim de 24 meses**. As gorjetas com cartão ficam guardadas nesse mesmo histórico. O
  prestador de serviços de pagamento do artista mantém os seus próprios registos.
- O seu nome e a sua mensagem também são colocados na **nota de pagamento** que abre no
  Revolut, no MobilePay ou no Monzo — é assim que o artista sabe quem deu a gorjeta. Essas
  empresas tratam depois esses dados ao abrigo das suas próprias políticas de privacidade.
- O relé não guarda **nenhum registo de gorjetas entre artistas**. Não pode mostrar-lhe a si,
  a nós nem a mais ninguém uma lista de quem deu gorjeta a quem entre artistas.

### Endereços IP e combate ao abuso

Um formulário aberto para o qual qualquer pessoa pode submeter precisa de alguma proteção
contra bots, por isso:

- O seu endereço IP é enviado para a **Cloudflare Turnstile** — uma verificação anti-bot que
  corre na página de gorjetas — para confirmar que não é um bot. A Turnstile é um produto da
  Cloudflare e é usada em vez de um CAPTCHA que o traça. O relé em si corre na Firebase.
  Consulte a
  [Política de Privacidade da Cloudflare](https://www.cloudflare.com/privacypolicy/).
- O seu IP é também usado para **limitar o número de pedidos** — enviar uma gorjeta, criar
  uma página de gorjetas, usar um código para acrescentar um dispositivo. O que guardamos
  para isso é um **hash criptográfico do IP com sal**, nunca o IP em si, durante cerca de
  **três horas**, e depois é apagado. O sal é um segredo do servidor: sem ele, o código
  recusa-se a guardar seja o que for, em vez de manter um hash que pudesse ser revertido.
- Os **registos operacionais da Google** guardam os detalhes técnicos dos pedidos ao relé —
  URL, tempos, estado — durante um período limitado. O nosso código não regista nenhum nome,
  nenhuma mensagem, nenhum segredo e nenhum cabeçalho; algumas entradas contêm o id interno de uma
  conta ou de um dispositivo. A Google atua como nosso subcontratante.

### Contadores

O relé conta **quantas gorjetas** uma dada página de gorjetas retransmitiu, para podermos
detetar abusos e saber se a coisa é sequer usada. É um número. Não contém dados de fãs.

## Quem trata o quê

| Quem | O que recebe | Porquê |
| --- | --- | --- |
| **Google (Firebase)** | As contas, os dados sincronizados de um artista com sessão iniciada, o segredo de assinatura cifrado, uma chave Stripe que ainda guardamos (cifrada), uma chave a caminho entre dois dispositivos (cifrada, e não a conseguimos abrir), os avisos que a Stripe nos envia, o relé, os tokens push e a sua entrega, os registos do servidor | A conta opcional, o relé opcional e as notificações push |
| **Google Cloud KMS** | As chaves que envolvem um segredo de assinatura ou uma chave Stripe que ainda guardamos (nunca o segredo em claro) | Mantê-los ilegíveis em repouso |
| **Apple** | O seu início de sessão, se usar Iniciar sessão com a Apple, e as notificações push nos dispositivos Apple | Início de sessão e push |
| **Serviços de taxas de câmbio** (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`) | O endereço IP do dispositivo que pede as taxas do dia | Mostrar os valores numa única moeda |
| **Stripe** | Os dados de pagamento do fã, como responsável pelo tratamento independente; os pedidos que a app faz com a chave do artista, diretamente a partir do dispositivo; e, enquanto ainda guardarmos uma chave anterior, os pedidos que o nosso servidor faz com ela | Gorjetas por cartão |
| **Cloudflare** | O IP e o user-agent de quem carrega este site; as estatísticas de visitas descritas acima; e o IP do fã, para a verificação Turnstile na página de gorjetas. E o nosso DNS. | Entregar e proteger o site, contar as visitas, manter os bots longe do formulário de gorjeta |
| **Resend** | O endereço de e-mail, o nome e o texto de uma mensagem que enviamos a um utilizador com sessão iniciada | Enviar e-mail a partir do live.tips |
| **GitHub** | O IP e o user-agent de quem carrega este site | Alojar o site |
| **O seu navegador / serviço de push do telemóvel** (por exemplo, o da Google no caso do Chrome) | Um token push e o conteúdo da notificação, se ativou as notificações | Entregar as notificações push |
| **Revolut / MobilePay / Monzo** | O que quer que o fã faça na app deles, nota de pagamento incluída | Esses métodos de pagamento |

Não vendemos nada a ninguém, e não há mais ninguém nessa lista.

## Fundamento jurídico, se precisar de um (RGPD)

- Manter uma conta que pediu, sincronizar os seus próprios dados para os seus próprios
  dispositivos, ligar a sua conta Stripe, passar uma chave cifrada entre os seus dispositivos,
  guardar uma chave Stripe anterior até fazer a mudança, manter o relé a funcionar para um
  artista que o ativou e enviar uma notificação push que ativou: **execução de um contrato**
  com o artista, artigo 6.º, n.º 1, alínea b).
- Quanto às gorjetas dos fãs, e aos outros pagamentos que vemos na conta Stripe de um artista,
  é o artista que decide e nós agimos por conta do artista. O fundamento jurídico é, por isso,
  o do artista: normalmente o **interesse legítimo**, artigo 6.º, n.º 1, alínea f), em ver e
  registar as gorjetas que recebe e em encontrá-las entre os seus pagamentos. O nome e a
  mensagem são opcionais, e pode opor-se. Dos pagamentos que não são gorjetas não guardamos
  nada.
- Limitação de pedidos, Turnstile, quotas por IP com hash e revogação de dispositivos:
  **interesse legítimo**, artigo 6.º, n.º 1, alínea f), em impedir que um serviço gratuito e aberto seja destruído por bots
  e fraude, e em manter as contas dos artistas seguras.
- Registos do servidor: **interesse legítimo** em operar e proteger o serviço.
- Estatísticas de visitas e e-mails ocasionais sobre o próprio serviço: **interesse legítimo**
  em saber se o projeto é usado e em informar os seus utilizadores do que os afeta. Pode
  opor-se a qualquer uma destas coisas a qualquer momento.

Não é obrigado a dar-nos quaisquer dados. Sem uma conta, simplesmente não podemos oferecer
sincronização e, sem uma chave Stripe num dos seus dispositivos, a app não consegue ligar as
gorjetas por cartão. Não tomamos decisões sobre si por meios automatizados que produzam efeitos
jurídicos ou o afetem significativamente de forma similar.

## Apagar coisas

Isto conta mais do que qualquer promessa que pudéssemos fazer a respeito, por isso aqui fica
exatamente o que existe hoje.

- **A sua chave Stripe**: terminar a sessão apaga-a desse dispositivo. Desligar a Stripe na app
  apaga-a do dispositivo em que o faz; os seus outros dispositivos mantêm a cópia deles até a
  remover lá ou terminar a sessão. Só apagar a chave na Stripe acaba com ela em todo o lado.
- **O webhook**: quando desliga a Stripe, remove uma banda ou apaga a sua conta num dispositivo
  que tem a chave, a app remove o webhook da sua conta Stripe. Enquanto ainda guardarmos uma
  chave anterior, é o nosso servidor que o faz em vez da app. Sem uma chave, nenhum dos dois o
  consegue fazer, e a app diz-lhe o que resta na Stripe para apagar. Em qualquer dos casos,
  apagamos o nosso lado e recusamos tudo o que a Stripe ainda envie.
- **Sem conta**: remova os seus perfis na app e depois desinstale-a. Se tinha uma página de
  gorjetas, apague-a primeiro; caso contrário, é apagada após 90 dias de inatividade.
- **Uma banda**: remover uma banda na app apaga os dados dessa banda na nuvem — as suas
  definições, o seu segredo de assinatura, uma chave Stripe que ainda guardemos, as suas
  sessões, o seu histórico de gorjetas, a sua página de gorjetas e as suas entradas no feed do
  sino — juntamente com a cópia que está no dispositivo. Isto fica concluído pouco depois de a
  remover.
- **Uma página de gorjetas**: apague-a ou volte a gerá-la na app e é limpa do relé de
  imediato, incluindo quaisquer gorjetas pendentes.
- **Notificações push**: desative-as num dispositivo e o seu token push é apagado. O feed do
  sino é limpo com a banda ou com a conta.
- **Um dispositivo**: Definições → Segurança lista os seus dispositivos. Pode revogar um, ou
  terminar a sessão em todos os outros. Terminar a sessão em todos os outros encerra as outras
  sessões; num único dispositivo revogado, a sessão é terminada da próxima vez que ele estiver
  online, e é nesse momento que a chave Stripe que ele tem é apagada. Um dispositivo roubado
  pode manter a chave, por isso apague também essa chave na Stripe.
- **A sua conta inteira**: a app apaga-a, a partir das definições de início de sessão da sua
  conta, juntamente com todas as bandas, páginas de gorjetas, históricos e dispositivos que lhe
  pertencem, os segredos de assinatura e qualquer chave Stripe que ainda guardemos. Os seus
  outros dispositivos saem então da conta por si próprios e apagam as chaves Stripe dessa
  conta: um que tenha a app aberta, pouco depois; um fechado ou offline, da próxima vez que
  nele abrir a app com ligação à internet. Se não conseguir entrar na app, escreva para
  **[contact@live.tips](mailto:contact@live.tips)** e fá-lo-emos à mão.
- **O que fica durante algum tempo**: os registos técnicos necessários para concluir a
  eliminação, para impedir que os seus outros dispositivos escrevam numa conta eliminada e para
  ignorar mensagens repetidas da Stripe, durante alguns dias, e eventuais cópias de segurança
  da base de dados, até expirarem. Os produtos, os preços, os links de pedido de música e os
  pagamentos que estão na conta Stripe do próprio artista pertencem ao artista e ficam lá; o
  artista pode desativar os links no Stripe.
- **Contas não usadas**: não apagamos uma conta automaticamente por não ser usada. Apague-a você
  mesmo, ou peça-nos que o façamos.

## Se algo correr mal

Se dados pessoais que guardamos ficarem expostos de uma forma que ponha pessoas em risco,
comunicamo-lo à autoridade finlandesa de proteção de dados no prazo de 72 horas após termos
conhecimento do facto, e informamos as pessoas e os artistas em causa sem demora injustificada.

## Os seus direitos

Pode pedir-nos que:

- lhe demos **uma cópia** do que temos sobre si, ou que o **corrijamos**;
- o **apaguemos**;
- **limitemos** a forma como o usamos enquanto uma questão está a ser resolvida;
- lhe entreguemos os dados que nos deu num formato comum, para que os possa **levar para outro
  lado**;
- paremos, quando nos baseamos no interesse legítimo: tem o **direito de oposição**.

Escreva para **[contact@live.tips](mailto:contact@live.tips)**. É gratuito, e respondemos **no prazo
de um mês**. Podemos pedir-lhe algo que mostre que os dados são seus.

Também pode apresentar queixa à autoridade de proteção de dados do lugar onde vive. Na Finlândia, é o
**Gabinete do Provedor da Proteção de Dados**, [tietosuoja.fi](https://tietosuoja.fi/en/),
P.O. Box 800, 00531 Helsinki, tietosuoja@om.fi.

Na prática, a maior parte disso já está nas suas mãos: um artista pode apagar uma página de
gorjetas ou uma banda na app a qualquer momento, as gorjetas de fãs não entregues numa página sem
conta são eliminadas no prazo de cerca de uma hora,
a não ser que antes a página seja movida para uma conta, e, se usar apenas o Stripe e nunca iniciar sessão,
nunca chegámos a ter as suas gorjetas.

## Crianças

O live.tips não se dirige a crianças. Uma página de gorjetas está aberta a qualquer pessoa, por isso, se
uma criança tiver deixado um nome ou uma mensagem, escreva-nos e ajudaremos a removê-lo.

## Alterações

Atualizaremos esta página quando o software mudar. Se uma alteração for importante para si, a app
avisa-o quando a abrir, antes de a alteração produzir efeitos, sempre que nos for possível. Não enviamos
e-mails individuais sobre isso, a não ser que a lei nos obrigue. Como todo o projeto é open source,
**todas as versões anteriores desta política estão no histórico público do git** — pode ver
exatamente o que mudou e quando.

## Idioma

Esta política é publicada em todos os idiomas que o site suporta, por conveniência. Se uma
tradução e a versão em inglês divergirem, **a versão em inglês é a original**, mas a diferença nunca é
usada para reduzir os seus direitos.
