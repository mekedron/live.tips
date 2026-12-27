---
title: Como a live.tips lida com o dinheiro (não lida)
description: Não há saldo na live.tips, não há calendário de pagamentos, não há comissão. Aqui está a arquitetura que torna estas três afirmações enfadonhas em vez de corajosas.
slug: como-a-live-tips-lida-com-o-dinheiro
---

Qualquer mealheiro de gorjetas pode escrever «0% de comissão» na sua página
inicial. A pergunta interessante é o que o software teria de fazer para
*começar* a ficar com uma fatia, e quanto disso conseguirias ver.

No caso da live.tips, a resposta é: teria de ser reconstruído. Isto não é uma
promessa sobre as nossas intenções, é uma descrição de para onde vai o dinheiro.

## O dinheiro nunca passa por nós

Quando um fã toca num valor de cartão, o pagamento é criado na **tua** conta
Stripe, é liquidado no **teu** saldo Stripe e é pago segundo o **teu** calendário
Stripe. A única taxa é a taxa de processamento padrão da própria Stripe, que a
Stripe te cobra diretamente, tal como faria se tivesses integrado a Stripe por ti
próprio.

Não há saldo do nosso lado porque nenhum dinheiro chega até nós. Não conseguiríamos
tirar uma percentagem sem primeiro construir a coisa que retém o dinheiro — e não
existe tal coisa.

Isto é verdade quer inicies sessão, quer não. O que iniciar sessão muda é o
caminho dos *dados*, não o caminho do dinheiro, e as duas secções seguintes são
honestas sobre exatamente como.

## As tuas chaves, e onde vivem

A configuração pede uma chave de API *restrita* da Stripe, não uma chave secreta real — essas
recusamos por completo. Restrita significa que a chave só pode fazer algumas coisas: criar o
link de gorjeta paga-o-que-quiseres, ler os pagamentos da tua conta e, se iniciares sessão com
a Apple ou a Google, configurar os avisos que a Stripe nos envia. Não consegue ler o teu saldo,
despoletar transferências, emitir reembolsos nem mover dinheiro. *Consegue* ler os registos de
pagamento, e esses incluem o que a Stripe sabe sobre o pagador, como um nome ou um endereço de
e-mail. Se vazasse amanhã, alguém poderia criar links de gorjeta na tua conta e ler esses
registos até revogares a chave. Isso merece ser protegido.

**A chave que ligas fica nos teus próprios dispositivos, com ou sem sessão iniciada.** Fica no
porta-chaves do próprio dispositivo, e a app usa-a apenas para falar com `api.stripe.com`
através de TLS. Na versão para navegador não há porta-chaves: a chave fica no armazenamento
desse próprio navegador, que oferece uma proteção mais fraca, por isso usa-a apenas num
dispositivo em que confies. Enquanto usares apenas a Stripe e nenhuma conta, nenhum servidor
live.tips vê a tua chave nem as tuas gorjetas. A app vai buscar taxas de câmbio públicas e
carrega o software Firebase da Google, e a nenhum deles é entregue uma chave ou uma gorjeta.

**Quando inicias sessão, a chave continua contigo.** O tablet no palco só a recebe se a puseres
lá: colas-la, ou lês um código e a chave viaja cifrada entre os teus dois dispositivos. Pelo
caminho passa pelo nosso servidor, e não a conseguimos abrir. Se iniciares sessão com a Apple
ou a Google, o que recebemos da Stripe é, em vez dela, um *segredo de assinatura*. Prova que o
aviso de um pagamento veio mesmo da Stripe, e não abre nada na tua conta. Guardamo-lo cifrado.
O resto, dito às claras: iniciar sessão coloca um servidor live.tips no caminho entre a Stripe
e o teu histórico de gorjetas. Nunca o dinheiro — os dados.

**As versões anteriores faziam-no de outra forma.** Passavam a chave de um artista com sessão
iniciada para o nosso servidor. Se ligaste a Stripe dessa forma, a chave continua lá, cifrada
(uma chave AES-256 por segredo, ela própria envolvida pela Google Cloud KMS), e as nossas
funções usam-na apenas para falar com a Stripe em teu nome. Desaparece quando ligas uma chave
nova na app atual. A app vai pedir-te que o faças, e vai mostrar o dia depois do qual apagamos
as chaves que restarem.

## Os servidores, e o que não conseguem fazer

São dois, e ambos são mínimos.

**O relé** existe porque a Revolut, a MobilePay e o Monzo não podem ser conduzidos a partir
de um navegador da forma como a Stripe pode. É usado mesmo que não tenhas conta. Ativá-los liga um punhado de funções
Firebase que servem a tua página de gorjetas em `tip.live.tips`. Guarda o perfil
público da tua página de gorjetas — o nome de apresentação e os identificadores de
pagamento que escolheste publicar — e, para uma página sem conta por trás, não
mantém histórico de gorjetas: uma gorjeta espera apenas até o teu dispositivo de
palco a mostrar, e tudo aquilo por que ninguém voltou é varrido em cerca de 70 minutos. Não vê dinheiro e
autoelimina-se após 90 dias de inatividade. Se usares apenas a Stripe e nunca iniciares sessão, o relé
nunca vê uma gorjeta.

**O lado da Stripe** só existe a partir do momento em que inicias sessão com a Apple ou a
Google. A Stripe comunica os pagamentos da tua conta a um endereço nosso, para que as tuas
gorjetas cheguem a todos os teus dispositivos, também as que caem entre concertos. Isso inclui
pagamentos que não são gorjetas: lemos esses avisos para os distinguir e não guardamos nada
deles. Os pagamentos num leitor de cartões contam todos como gorjetas. É uma cópia de um
evento, não uma cópia do dinheiro. Não consegue mover um cêntimo. (Uma conta de convidado não
tem esse endereço: é o dispositivo dela que pergunta à Stripe e guarda as gorjetas na conta.)

Nenhum dos servidores consegue ficar com uma fatia, porque nenhum está sequer perto
do dinheiro. O máximo que qualquer deles pode fazer é falhar — e uma configuração
apenas com Stripe e sem conta não depende de nenhum.

## A conta que não tens de criar

A app continua a arrancar num perfil que vive apenas no dispositivo, tal como
sempre foi: o teu mealheiro, a tua chave e o teu histórico de gorjetas estão no
dispositivo. (Se ativares a Revolut, a MobilePay ou o Monzo, o relé acima guarda também a
tua página de gorjetas.) Não há nada para subscrever.

Iniciar sessão — com a Apple, com a Google ou como convidado — é agora possível, e existe por
uma única razão: um segundo dispositivo. Se o tablet no palco e o telemóvel no teu bolso têm de
mostrar a mesma noite, algo tem de ficar entre eles, e esse algo é o Firestore, a base de dados
da Google. As tuas bandas, definições e histórico de gorjetas — nomes e mensagens dos fãs
incluídos — vivem lá. A chave Stripe que ligas, não. Nenhum outro utilizador consegue ler o teu
canto. Nós, enquanto operador, tecnicamente conseguimos, e usamos esse acesso apenas para
operar, proteger e reparar o serviço. Os nomes e as mensagens são removidos ao fim de 24 meses.
O próprio início de sessão, o Firebase Authentication, é tratado nos Estados Unidos.

É uma mudança real na história da privacidade e merece ser dita às claras em vez de
descoberta: sem conta e apenas com Stripe, nenhum servidor live.tips vê uma gorjeta; com
conta, o nosso guarda-as. A [Política de Privacidade](/pt/privacy/) tem a lista completa. É
o preço do segundo dispositivo, e cabe-te a ti pagá-lo ou recusá-lo. Aquilo em que nunca
toca é o dinheiro — uma conta move os teus dados, não o teu saldo, e continua a não haver
comissão.

## Porque não deves acreditar na nossa palavra

Tudo o que está acima é verificável. O código-fonte tem licença MIT e é público,
e o site é uma compilação estática publicada pelo GitHub Actions no GitHub Pages
— sem infraestrutura escondida, nada compilado atrás de uma porta. Abre o
separador de rede durante uma gorjeta de demonstração e lê os pedidos.

É essa a verdadeira afirmação do produto. Não que devas confiar em nós, mas que podes
verificar.
