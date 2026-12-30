---
title: Politique de confidentialité
description: live.tips ne dépose aucun cookie qui lui soit propre, n’a ni publicité ni traçage d’un site à l’autre, seulement des statistiques de visite élémentaires et sans cookies, et fonctionne sans aucun compte. Si vous choisissez de vous connecter, voici exactement ce qui est stocké, où, par qui, et pendant combien de temps.
updated: 2026-12-30
updated_label: Dernière mise à jour le 30 décembre 2026
---

live.tips est un pot à pourboires open source pour artistes. Il est géré par **Nikita
Rabykin**, un développeur indépendant en Finlande, et non par une société. Si quoi que ce
soit ci-dessous vous importe, écrivez à **[contact@live.tips](mailto:contact@live.tips)**
— cette adresse aboutit à une vraie personne.

Cette politique est honnête, y compris sur les parties ennuyeuses. Nous préférons dire
« nous conservons votre nom aussi longtemps que vous conservez le groupe » plutôt que de
prétendre ne rien conserver et avoir tort.

## La version courte

- **Le compte est facultatif.** L’app fonctionne sans aucun compte, et c’est toujours le
  comportement par défaut. Si vous voulez retrouver vos groupes et votre historique sur un
  deuxième appareil, vous pouvez vous connecter — et une partie de tout cela est alors
  stockée sur un serveur, et davantage qu’auparavant. Ce qui relève de l’un et ce qui
  relève de l’autre est détaillé ci-dessous.
- **Nous ne déposons aucun cookie.** Cloudflare, qui protège le site, peut déposer un
  cookie de sécurité strictement nécessaire. Les pages de paiement de Stripe utilisent les
  cookies de Stripe.
- **Des statistiques de visite élémentaires, et rien de plus.** Nous utilisons Cloudflare
  Web Analytics pour voir à peu près combien de personnes nous rendent visite. Il ne
  dépose aucun cookie et ne vous suit pas sur d’autres sites. Il n’y a pas de publicité.
- **Si vous vous connectez, nous pouvons voir votre adresse e-mail.** Avec Se connecter
  avec Apple, vous pouvez la masquer. Nous ne l’utilisons que pour vous écrire au sujet du
  service lui-même, jamais à des fins de marketing.
- **Nous ne touchons jamais à votre argent.** Les pourboires vont directement du fan
  vers le compte Stripe, Revolut, MobilePay ou Monzo de l’artiste. Il n’y a jamais de
  solde live.tips.
- **Sans compte et avec Stripe seul, votre clé et vos pourboires n’atteignent jamais un serveur
  live.tips.** Si vous vous connectez, vos pourboires passent par nous, pour que nous puissions
  les afficher sur vos autres appareils. C’est le coût honnête de la connexion, et il est
  exposé en entier ci-dessous.
- **Une clé Stripe que vous connectez dans l’app actuelle reste sur vos appareils,** que vous
  soyez connecté ou non. Notre serveur ne peut pas la lire. Les clés que des artistes connectés
  à leur compte ont ajoutées dans une version antérieure se trouvent encore sur notre serveur,
  chiffrées, jusqu’à ce que l’artiste fasse la transition ou que nous les supprimions. Voir
  *Les clés Stripe que nous détenons encore*.
- **Les notifications push sont nouvelles, facultatives, et réservées aux comptes
  connectés.** Rien n’est poussé vers un appareil qui ne les a jamais activées, et un
  appareil sans compte n’en reçoit jamais aucune.
- Les serveurs que nous exploitons sont chez Firebase, chez Google. Ils n’existent que si
  un artiste active Revolut, MobilePay ou Monzo — ou s’il se connecte. La connexion
  elle-même (Firebase Authentication) est traitée aux **États-Unis**.

## Qui est responsable de quoi

- **Nous sommes le responsable du traitement** (celui qui décide pourquoi et comment les
  données sont utilisées) pour les comptes et les appareils, pour la sécurité et la lutte
  contre les abus, pour les statistiques de visite et pour les e-mails au sujet du
  service.
- **L’artiste est le responsable du traitement pour les pourboires de ses fans** : les noms,
  les messages, les montants et les demandes de chansons. Il en va de même pour les autres
  paiements que Stripe nous signale depuis le compte de l’artiste. Nous traitons les uns et les
  autres pour l’artiste, en tant que son sous-traitant, au titre de notre [Accord sur le
  traitement des données](/fr/dpa/). Si vous êtes un fan, ou si vous avez payé l’artiste pour
  autre chose, c’est l’artiste qui répond de vos données. Vous pouvez contacter l’artiste ou
  nous ; nous transmettons à l’artiste ce qui le concerne et nous l’aidons à répondre.

## Ce site

Le site est statique et hébergé sur **GitHub Pages**. En tant qu’hébergeur, GitHub
reçoit l’adresse IP et le user-agent du navigateur de toute personne qui charge une page
— c’est de la journalisation de serveur web ordinaire, cela se produit avant que le
moindre bout de notre code ne s’exécute, et nous ne pouvons pas la désactiver. GitHub
traite ces données au titre de sa propre
[déclaration de confidentialité](https://docs.github.com/en/site-policy/privacy-policies/github-privacy-statement).
Nous ne lisons pas ces journaux et GitHub ne nous les montre pas.

Le site est distribué par **Cloudflare**, qui voit donc lui aussi l’adresse IP et le
user-agent du navigateur de chaque requête, et filtre le trafic malveillant. Pour
distinguer les personnes des bots, Cloudflare peut exécuter une petite vérification dans
votre navigateur et déposer un **cookie de sécurité strictement nécessaire** (comme
`cf_clearance` ou `__cf_bm`). Nous ne pouvons rien y lire à votre sujet.

En dehors des scripts de Cloudflare lui-même pour la sécurité et la rapidité, ces pages ne
chargent **qu’une seule chose depuis un tiers** : le petit script Cloudflare Web Analytics
décrit ci-dessous. Les polices, icônes et images sont servies par live.tips lui-même. Il
n’y a pas de Google Analytics, pas de tag manager, pas de pixel publicitaire, aucun widget
intégré.

### Statistiques de visite

Nous utilisons **Cloudflare Web Analytics** parce que nous voulons savoir si qui que ce
soit se sert de ce projet. Il fonctionne sur ce site et dans la **version navigateur** de
l’app, qui est servie depuis la même adresse. Il nous indique, sous forme de totaux :
combien de visites il y a eu, quelles pages ont été ouvertes, de quel site venait une
visite, le pays, le type de navigateur, de système et d’appareil, et la vitesse de
chargement des pages. Les pages de pourboires que les fans ouvrent sur `tip.live.tips` ne
l’intègrent pas.

Il ne dépose aucun cookie, ne stocke rien dans votre navigateur et ne vous suit pas sur
d’autres sites web. Nous ne relions pas ces statistiques à votre compte, et elles ne
contiennent jamais vos pourboires, votre clé Stripe ni quoi que ce soit que vous
saisissez. Si vous préférez que votre visite ne soit pas comptée, un bloqueur de contenu
qui bloque `cloudflareinsights.com` l’arrête, et tout continue de fonctionner.

Ces pages du site stockent **deux valeurs dans le `localStorage` de votre navigateur**,
toutes deux définies par vous, toutes deux lisibles uniquement depuis cette adresse, et
aucune n’est jamais envoyée où que ce soit (la version navigateur de l’app en stocke
davantage ; voir *Mode un*) :

| Clé | Ce qu’elle retient |
| --- | --- |
| `lt-landing-theme` | si vous avez choisi les couleurs claires, sombres ou automatiques |
| `lt-langbar-dismissed` | que vous avez fermé la bannière « aussi disponible dans votre langue » |

Vider le stockage de votre navigateur les supprime. Ce ne sont pas des cookies, elles ne
sont partagées avec personne, et elles n’identifient personne.

## L’app a deux modes, et la différence, c’est toute l’histoire

Tout ce qui suit dépend d’une seule question : **vous êtes-vous connecté ?**

### Mode un — sans compte. Toujours le comportement par défaut, toujours inchangé.

L’app s’exécute **sur l’appareil de l’artiste**, et tout ce qu’elle sait vit là-bas :

- La **clé restreinte Stripe** est stockée dans le trousseau de l’appareil (Keychain
  iOS/macOS, Keystore Android) et n’est jamais transmise qu’à `api.stripe.com`. **Dans la
  version navigateur, il n’y a pas de trousseau :** la clé est conservée dans le stockage
  propre à ce navigateur, ce qui la protège moins bien. N’utilisez la version navigateur
  que sur un appareil auquel vous faites confiance, et préférez une app installée quand
  vous le pouvez.
- **L’historique des pourboires, l’historique des sessions, l’objectif, la liste de
  demandes de chansons et les réglages de l’app** sont stockés dans le stockage local de
  l’appareil. Cela inclut les noms et les messages que les fans joignent à leurs
  pourboires.
- **Supprimez vos profils dans l’app avant de la désinstaller.** Sur les appareils Apple,
  la clé peut rester dans le trousseau après une désinstallation, et sur Android, votre
  propre sauvegarde Google peut inclure les données de l’app. Vous pouvez aussi révoquer
  la clé dans Stripe à tout moment. Il n’y a pas de sauvegarde dans le cloud de notre
  côté.

**Avec Stripe seul, nous ne recevons jamais rien de tout cela.** Si vous activez Revolut,
MobilePay ou Monzo, une page de pourboires est créée sur notre serveur, voir *Le relais*.
L’app elle-même est livrée sans SDK d’analytics, sans rapporteur de plantages et sans code
publicitaire — aucun, pas même désactivé. Le seul ajout se trouve dans la **version
navigateur**, où la page qui charge l’app intègre les statistiques de visite décrites sous
*Ce site*. (Les notifications push existent, mais c’est une fonctionnalité réservée aux
comptes connectés et désactivée tant que vous ne l’activez pas — voir *Mode deux*. Un
appareil sans compte n’en reçoit jamais aucune.)

Trois précisions, pour que tout cela reste exactement vrai :

- L’app récupère les **taux de change** une fois par jour auprès d’API publiques de taux
  (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`). Ce sont de simples
  requêtes pour une liste publique de taux. Elles ne transportent aucune information sur
  vous, sur l’artiste ou sur un pourboire — mais, comme toute requête web, elles révèlent
  bien votre adresse IP à ces services.
- Si vous utilisez la **version navigateur** de l’app, votre navigateur la télécharge
  depuis notre hébergeur statique, et les statistiques de visite s’appliquent (voir *Ce
  site* ci-dessus).
- L’app contient le logiciel **Firebase** de Google, qui démarre avec l’app même si vous
  ne vous connectez jamais. La version navigateur charge ce logiciel, ainsi que le moteur
  qui dessine l’app, depuis les serveurs de Google (`gstatic.com`) ; Google voit donc
  votre adresse IP. Il ne reçoit aucun pourboire ni aucune clé Stripe.

### Mode deux — vous vous êtes connecté. Des données quittent alors l’appareil, délibérément.

Se connecter est un acte délibéré. Rien ne vous connecte à votre place, et rien dans
l’app ne cesse de fonctionner si vous ne le faites jamais. Vous vous connectez parce que
vous voulez un deuxième appareil : le téléphone dans votre poche et la tablette sur scène
montrant la même soirée, les mêmes groupes, le même historique.

Cela ne marche que si un serveur les détient. **Il les détient donc, et c’est le coût
honnête du deuxième appareil.**

Le serveur, c’est **Firebase**, c’est-à-dire Google. Il y a trois façons d’avoir un
compte :

- **Se connecter avec Apple** ou **se connecter avec Google** — Firebase Auth reçoit ce
  que le fournisseur transmet : un identifiant d’utilisateur (uid) et, généralement, une
  adresse e-mail et un nom. (Avec Apple, vous pouvez masquer votre e-mail ; Apple nous
  donne alors une adresse relais à la place, et il ne transmet votre nom que la toute
  première fois où vous vous connectez.)
- **Un compte invité** — un compte anonyme sans e-mail et sans nom. Il se synchronise et il
  peut être révoqué, mais il n’y a rien pour le récupérer si vous perdez l’appareil. C’est un
  uid, et rien de plus. Les pourboires par carte fonctionnent différemment pour un invité, voir
  *Votre clé Stripe quand vous vous connectez*, et un compte invité ne reçoit aucune
  notification push.

**Nous pouvons voir cette adresse e-mail et ce nom.** Ils apparaissent dans notre console
Firebase, dans la liste des comptes. Nous les utilisons pour faire fonctionner votre
compte et, rarement, pour vous écrire au sujet du service lui-même : un problème qui vous
concerne, un changement important, ou une question sur la poursuite éventuelle du service.
Nous n’envoyons ni marketing ni newsletters, et nous ne donnons l’adresse à personne, sauf
aux sociétés qui acheminent le message pour nous (voir *Qui traite quoi*). Si vous ne
voulez pas de ces e-mails, dites-le en réponse et nous arrêterons.

Une fois connecté, le compte reçoit son propre coin privé dans la base de données **Cloud
Firestore** de Google, à l’adresse `users/<your uid>/`. Les règles de sécurité accordent
ce coin à cet uid **et à personne d’autre** — aucun autre compte ne peut le lire, y
compris en devinant des URL. À l’intérieur :

| Quoi | Pourquoi c’est là |
| --- | --- |
| Vos **groupes** — noms, le pays où vous recevez vos paiements, réglages du pot à pourboires et des moyens de paiement, texte de l’affiche, objectifs, et votre **liste de demandes de chansons** | pour qu’un groupe existe sur chaque appareil où vous vous connectez |
| L’**état de la connexion Stripe de chaque groupe** — test ou live, le type et les quatre derniers caractères de la clé (`rk_live_…wxyz`), la date à laquelle vous l’avez connectée, notre identifiant de la connexion, l’identifiant du webhook chez Stripe, et la date à laquelle Stripe nous a joints pour la première fois | pour que chaque appareil puisse indiquer si les pourboires par carte sont connectés |
| Une **liste des pourboires par carte enregistrés** — l’identifiant Stripe de chaque pourboire, sa place dans votre historique et la date à laquelle nous l’avons enregistré, sans aucun nom ni aucun message | pour qu’un pourboire signalé deux fois ne soit enregistré qu’une fois |
| **Les réglages de l’app**, y compris vos préférences de notifications | pour qu’un appareil que vous ajoutez soit déjà configuré |
| **Les enregistrements de sessions et l’historique des pourboires** — y compris **les noms et les messages que les fans joignent à leurs pourboires**, et **toute chanson qu’un fan a demandée** | parce que cet historique est exactement ce que vous avez demandé à voir sur l’autre appareil |
| La **session en direct** en cours en ce moment | pour qu’un deuxième écran puisse rejoindre le set de ce soir |
| Vos **appareils** — le nom que chacun se donne (« l’iPhone de Nikita »), sa plateforme et son modèle, sa langue d’interface, s’il s’agit d’un appareil partagé de la salle, pour quels groupes il détient une clé Stripe et les quatre derniers caractères de cette clé, s’il peut scanner un code, l’identifiant du dernier transfert de clé vers lui, la date de première et de dernière apparition, et (si vous avez activé les notifications) un **jeton push** | pour que Réglages → Sécurité puisse les lister, que l’app puisse vous dire où se trouve votre clé, qu’elle puisse transférer la clé vers un autre appareil, qu’une notification atteigne le bon appareil dans la bonne langue, et que vous puissiez en révoquer un |
| Un petit **document de profil** — le nom de compte que vous avez choisi, le fournisseur utilisé, la version des conditions que vous avez acceptée, dans quelle langue et quand, et la date à laquelle l’app vous a montré pour la première fois une modification de ces conditions | pour que le sélecteur de compte puisse l’étiqueter, et pour que nous sachions quelles conditions s’appliquent à vous |
| Les **moyens de connexion que vous avez conservés** la dernière fois que vous les avez choisis dans « Sign out everywhere else » — l’identifiant que Google ou Apple a donné à votre compte, et depuis quand il est valable | pour que seuls ceux-ci puissent ouvrir votre compte |
| Un **fil de notifications** — une liste plafonnée des pourboires et demandes de chansons récents arrivés alors qu’aucun set n’était en cours | pour que vous puissiez rattraper ce que vous avez manqué |

Et maintenant l’essentiel, dit clairement : **sans compte et avec Stripe seul, le nom et le
message d’un fan n’atteignent jamais notre serveur. Avec un compte, ils sont stockés sur les
serveurs de Google, sous l’uid de l’artiste, dans le cadre de l’historique synchronisé de cet
artiste**, et — comme l’expliquent les sections suivantes — **c’est désormais le plus souvent
notre serveur qui les y écrit.** Aucun autre compte ne peut les lire, et rien n’en est déduit.
En tant qu’exploitant, nous avons un accès technique à la base de données, et nous ne
l’utilisons que pour faire fonctionner, sécuriser et réparer le service. Les noms et les
messages sont supprimés après **24 mois** ; les montants restent aussi longtemps que le groupe.

Se déconnecter remet l’appareil en mode local. Cela ne supprime pas les données du compte
— voir *Supprimer des choses*, ci-dessous.

#### Votre clé Stripe quand vous vous connectez

**Une clé que vous connectez dans l’app actuelle reste sur vos appareils.** L’app l’enregistre
sur l’appareil où vous la collez et ne l’utilise que pour dialoguer avec Stripe. Notre serveur
ne peut ni la lire ni l’utiliser. La clé ne passe par notre serveur que si vous la transférez
vers un autre appareil, et elle est alors chiffrée et nous ne pouvons pas l’ouvrir. Cela vaut
avec un compte, en tant qu’invité et sans compte.

- **Dans une app installée**, la clé se trouve dans le trousseau de l’appareil.
- **Dans un navigateur, la clé d’un artiste connecté se trouve désormais, elle aussi, dans le
  stockage propre à ce navigateur.** Cette protection est plus faible que celle d’un trousseau
  : un script malveillant sur notre page pourrait la lire. N’utilisez la version navigateur que
  sur un appareil auquel vous faites confiance, et préférez une app installée quand vous le
  pouvez.
- **Un autre appareil n’obtient la clé que si vous l’y mettez,** en la collant ou en la
  transférant, voir ci-dessous. Un appareil sans la clé peut quand même lancer des sets et
  afficher vos pourboires.
- **Un appareil partagé de la salle ne reçoit jamais de clé.**

#### Ce que nous conservons à la place de la clé

Si vous êtes connecté avec Apple ou Google, l’app met en place un **webhook** dans votre compte
Stripe, pour que les pourboires par carte atteignent tous vos appareils. C’est une adresse sur
notre serveur à laquelle Stripe signale les paiements. Pour chaque groupe, nous conservons :

- le **secret de signature** du webhook. Il prouve qu’un signalement provient bien de Stripe.
  Il ne donne aucun accès à votre compte Stripe. Nous le stockons chiffré (une clé AES-256
  propre à chaque secret, elle-même enveloppée par Google Cloud KMS) ;
- les **identifiants** de votre compte, du groupe, du webhook et du webhook qu’il a remplacé,
  ainsi que le mode, test ou live ;
- les identifiants de votre **lien de pourboire** et de vos **liens de demande de chanson**, y
  compris les anciens, avec les titres des chansons, pour que nous puissions reconnaître un
  pourboire ;
- une **marque** aléatoire qui montre lesquels de vos groupes partagent un même compte Stripe,
  pour qu’un paiement par terminal de carte ne soit compté qu’une fois ;
- **quand** vous avez connecté Stripe, quand Stripe nous a joints pour la première fois, et où
  nous en sommes dans le relevé de vos pourboires plus anciens.

Aucun compte ne peut lire cet enregistrement, pas même le vôtre. Les éléments dont votre app a
besoin figurent dans le tableau ci-dessus. L’enregistrement disparaît quand vous déconnectez
Stripe, supprimez le groupe ou supprimez le compte.

**Un compte invité n’a pas de webhook, et dès que la clé d’un invité ne se trouve plus que sur
son appareil, nous ne conservons aucun enregistrement de ce type pour elle.** Les pourboires
par carte n’arrivent que pendant que l’app est ouverte sur l’appareil qui détient la clé. Cet
appareil interroge lui-même Stripe et enregistre les pourboires dans le compte de l’invité. Il
en va de même pour un artiste connecté dont la clé n’autorise pas les webhooks, jusqu’à ce
qu’il en crée une nouvelle.

#### Ce que Stripe nous signale, même quand ce n’est pas un pourboire

Un webhook ne peut pas être limité aux pourboires. **Stripe nous signale chaque passage en
caisse terminé et chaque paiement réussi sur votre compte Stripe,** y compris ceux qui n’ont
rien à voir avec live.tips. Un tel signalement peut contenir ce que Stripe sait du payeur,
comme un nom, une adresse e-mail, un montant et les derniers chiffres d’une carte.

Notre serveur lit chaque signalement pour déterminer s’il s’agit d’un pourboire. **Un
pourboire** est un paiement effectué par l’un de vos liens live.tips, ou un paiement sur un
terminal de carte. Les paiements par terminal de carte ne comportent rien qui distingue un
pourboire d’une vente ; **chacun d’eux compte donc comme un pourboire**, sans nom. Lorsque
l’app récupère pour la première fois les pourboires antérieurs, elle remonte au plus à deux
jours avant la création du groupe ; des ventes par terminal de carte antérieures à votre
connexion de Stripe peuvent donc aussi apparaître comme des pourboires. Si vous vendez aussi
des choses avec un terminal de carte, utilisez pour cela un compte Stripe distinct.

**De tout le reste, nous ne stockons rien :** aucun nom, aucun montant, aucune copie du
signalement et aucune entrée de journal reprenant son contenu.

Pendant que vous connectez Stripe, Stripe nous signale aussi une modification de votre lien de
paiement. L’app effectue cette modification pour tester la connexion, et le signalement ne
contient rien sur un payeur.

#### Transférer la clé vers un autre appareil

Vous pouvez transférer la clé entre deux appareils connectés à votre compte. L’un affiche un
code, l’autre le scanne. **La clé passe par notre serveur chiffrée, et nous ne pouvons pas
l’ouvrir :** ce qui l’ouvre se trouve uniquement dans le code affiché à l’écran, et cela ne
nous parvient jamais. Tant que le transfert est ouvert, nous conservons aussi les identifiants
du groupe et de l’appareil qui a fait la demande. La clé chiffrée peut être récupérée pendant
cinq minutes, et uniquement depuis votre compte. L’enregistrement est supprimé quand l’autre
appareil a la clé, sinon dans un délai d’environ 15 minutes.

#### Les clés Stripe que nous détenons encore

Les versions antérieures de l’app envoyaient la clé d’un artiste connecté ou d’un invité sur
notre serveur. Si vous avez connecté Stripe de cette façon, ce qui suit s’applique jusqu’à
ce que vous fassiez la transition, et au plus tard jusqu’au 15 janvier 2027 :

- **La clé se trouve encore sur notre serveur,** chiffrée de la même façon que le secret de
  signature. Aucun compte ne peut la relire, pas même le vôtre. Notre serveur peut la
  déchiffrer.
- **Nous ne l’utilisons que pour accéder à Stripe pour vous :** pour créer et modifier vos
  liens de pourboire et vos liens de demande de chanson, pour lire vos pourboires, et pour
  gérer un webhook lorsque la clé le permet. Pour cela, votre app atteint Stripe en passant par
  notre serveur.
- **Avec la clé, nous conservons** les identifiants de votre compte et du groupe, ainsi que
  votre lien de pourboire et vos liens de demande de chanson avec les titres des chansons. Si
  la clé autorisait un webhook, nous conservons aussi son identifiant et son secret de
  signature.
- **Quand nous lisons vos pourboires, notre serveur rencontre aussi les autres paiements de
  votre compte Stripe.** Nous n’en stockons rien.
- **Notre serveur n’accepte plus de nouvelles clés.** Une version antérieure de l’app ne peut
  plus en connecter. Rechargez la page ou mettez l’app à jour pour connecter Stripe ; la
  nouvelle clé reste alors sur votre appareil.

**Comment cela prend fin.** L’app vous demandera de créer une nouvelle clé dans Stripe, qui
reste ensuite sur votre appareil. **Le dernier jour pour cela est le 14 janvier 2027**, le
même jour pour tout le monde. **Dès que votre nouvelle clé est connectée, nous supprimons
notre copie de l’ancienne.** Supprimez aussi l’ancienne clé dans Stripe ; l’app vous montre
laquelle c’est.

**Si vous ne faites pas la transition à temps, nous supprimons la clé stockée le 15 janvier
2027.** Jusqu’à sa suppression, la clé reste chiffrée, et nous ne l’utilisons que comme
décrit ci-dessus. Les fans peuvent toujours vous payer, mais il se peut que les pourboires
par carte n’arrivent plus dans l’app jusqu’à ce que vous connectiez une nouvelle clé. Nous
conservons l’enregistrement des liens de pourboire du groupe, sans la clé, pour que vos
liens soient toujours reconnus quand vous revenez.

#### Ce que change la connexion

Dit sans euphémisme : **pour un compte connecté, il y a un serveur live.tips sur le chemin
entre Stripe et votre historique.** Nous ne touchons toujours jamais à l’argent — un pourboire
par carte est créé sur votre compte Stripe, arrive sur votre solde Stripe et est versé selon
votre calendrier Stripe. Ce que change la connexion, c’est le chemin des *données*, pas celui
de l’*argent*. Si vous ne vous connectez jamais, rien de tout cela ne s’applique et l’app parle
toujours directement à `api.stripe.com` et à personne d’autre.

#### Ajouter un appareil avec un QR code

Pour ajouter un appareil, vous affichez un QR code depuis un appareil déjà connecté. Le code
est aléatoire, **à usage unique, et expire au bout de deux minutes**, et le nouvel appareil
n’obtient rien tant que vous n’avez pas appuyé sur *confirmer* sur l’ancien. Pendant que cette
poignée de main est ouverte, nous conservons le code, le nom que le nouvel appareil s’est donné
et sa plateforme — et l’enregistrement est supprimé à l’expiration. Un QR code photographié ne
sert à rien sans votre appui de confirmation. Ajouter un appareil ne lui donne jamais votre clé
Stripe.

## Demandes de chansons

Un groupe peut activer les **demandes de chansons** : les fans choisissent alors une
chanson dans la liste de l’artiste et, en option, paient pour la faire remonter dans la
file. Une demande n’est qu’un pourboire qui indique en plus **quelle chanson** a été
demandée — le même nom et le même message qu’un fan peut joindre à un pourboire
s’appliquent donc ici aussi, et elle est stockée et conservée exactement comme n’importe
quel autre pourboire (ci-dessous). La file publique que voit un fan n’affiche que **les
totaux par chanson** — combien une chanson a rapporté et où elle se situe — et ne porte
**aucun nom de fan**. Sans compte, toute la liste de demandes de chansons et son
historique ne vivent que sur l’appareil.

## Notifications push

Quand vous êtes connecté, l’app peut vous envoyer une **notification push** — mais
seulement si vous l’activez, par appareil, et seulement après que le système
d’exploitation de votre appareil en a accordé l’autorisation. Elle n’existe que pour une
chose : un pourboire ou une demande de chanson qui arrive **alors que vous n’êtes pas en
train de faire un set**, afin que vous soyez au courant du pourboire que vous auriez
sinon manqué. Un pourboire qui arrive pendant que votre scène est en direct n’envoie rien
— vous êtes déjà en train de le regarder.

Il y a une exception. Si notre serveur détient encore votre clé Stripe, nous vous envoyons
aussi **un seul** rappel, avant le dernier jour pour créer une nouvelle clé qui reste sur
votre appareil. Il est envoyé à chaque appareil sur lequel vous avez activé les
notifications. Nous notons dans votre compte quand nous l’avons envoyé, afin que vous ne le
receviez pas deux fois. Cette note est supprimée avec votre compte.

- Pour délivrer une push, le **Firebase Cloud Messaging (FCM)** de Google a besoin d’un
  **jeton push** pour l’appareil. Sur les appareils Apple, le message passe aussi par
  Apple. Nous stockons le jeton, ainsi que la langue d’interface de l’appareil, sur
  l’enregistrement propre à cet appareil sous votre compte, et il est supprimé dès
  l’instant où vous désactivez les notifications, révoquez l’appareil ou vous déconnectez.
  Les jetons morts sont élagués automatiquement.
- La notification elle-même indique ce qui est arrivé — un montant, et le nom d’un fan ou
  le titre d’une chanson s’il en a laissé un. La même courte liste est conservée dans le
  **fil de notifications** de votre compte, plafonné aux cent entrées les plus récentes,
  pour que vous puissiez faire défiler ce qui est arrivé pendant votre absence.
- Sur le web, délivrer une push nécessite un petit **service worker** à la racine du site
  et le SDK de messagerie Firebase, que votre navigateur récupère auprès de Google
  (`gstatic.com`) la première fois. La push web est ensuite acheminée par le propre
  service push de votre navigateur (pour Chrome, c’est celui de Google). Aucun jeton push
  n’est stocké chez nous tant que vous n’avez pas activé les notifications.
- **Un compte invité et un appareil sans compte ne reçoivent aucune push**, car une push
  nécessite un compte auquel nous puissions délivrer et un jeton que vous avez choisi de
  donner.

## Où tout cela vit physiquement

Cloud Firestore, nos Cloud Functions et la clé Cloud KMS qui protège les secrets mentionnés
ci-dessus sont hébergés dans l’**Union européenne** — la base de données dans la multirégion
`eur3` de Google, les fonctions et le trousseau de clés dans `europe-west1`.

**Firebase Authentication s’exécute aux États-Unis.** Si vous vous connectez, votre
identifiant d’utilisateur et, sauf si vous êtes un invité, votre adresse e-mail et votre
nom y sont traités. Firebase Cloud Messaging, qui achemine les notifications push, peut
traiter des données partout où Google dispose d’installations. Resend, qui achemine nos
e-mails, stocke ses données aux États-Unis. Cloudflare et GitHub fonctionnent au moyen de
serveurs répartis dans le monde entier.

Ces transferts reposent sur le **cadre de protection des données UE–États-Unis** (Data
Privacy Framework) lorsque l’entreprise est certifiée et, sinon, sur les **clauses
contractuelles types** de la Commission européenne figurant dans les conditions de
traitement des données de cette entreprise. Écrivez-nous si vous voulez savoir où les
lire.

Google agit comme notre sous-traitant au titre des [conditions de confidentialité et de
sécurité de Firebase](https://firebase.google.com/support/privacy) et de sa propre
[politique de confidentialité](https://policies.google.com/privacy). Comme tout grand
fournisseur, Google peut faire intervenir des infrastructures hors de l’UE pour le support
et la sécurité ; cela est régi par ces conditions, pas par nous. Les notifications push,
une fois remises au Firebase Cloud Messaging et au service push de votre navigateur ou de
votre téléphone, transitent par l’infrastructure de ces sociétés pour atteindre votre
appareil.

## Stripe

Quand un fan paie par carte, il se trouve sur la page de paiement de **Stripe**, pas sur
la nôtre. Stripe collecte et traite ses données de paiement en tant que responsable du
traitement indépendant, au titre de la [politique de confidentialité de
Stripe](https://stripe.com/privacy). Nous ne voyons jamais de numéros de carte.

L’app considère aussi comme des pourboires les paiements par terminal de carte encaissés
sur le même compte Stripe ; ces paiements, sans nom, apparaissent donc dans l’historique
de l’artiste.

La façon dont vos pourboires vous parviennent dépend du mode :

- **Sans compte**, l’app de l’artiste lit ses propres pourboires depuis Stripe à l’aide
  de la clé restreinte de l’artiste — directement de l’appareil vers `api.stripe.com`.
  **Il n’y a aucun serveur live.tips sur ce chemin.**
- **Quand vous êtes connecté avec Apple ou Google**, Stripe signale les paiements à notre
  serveur, et nous enregistrons les pourboires dans l’historique Firestore propre à cet
  artiste. Un appareil qui détient la clé lit aussi lui-même les pourboires depuis Stripe,
  pendant un set et pour rattraper les précédents, et les envoie à notre serveur, qui stocke
  chaque pourboire une seule fois. **Dans ce mode, il y a un serveur live.tips sur le chemin**
  — pour les données du pourboire, jamais pour l’argent. Le nom et le message d’un fan, s’il en
  a laissé, voyagent avec le pourboire jusque dans l’historique propre à cet artiste et
  s’arrêtent là. Avec chaque pourboire, nous conservons la référence du paiement chez Stripe.
- **En tant qu’invité**, l’appareil lit les pourboires directement depuis Stripe et les
  enregistre dans l’historique Firestore propre à l’invité.
- **Tant que nous détenons encore une clé antérieure**, l’app lit les pourboires depuis Stripe
  en passant par notre serveur.

## Le relais — uniquement si Revolut, MobilePay ou Monzo sont activés

Les configurations Stripe seules sans compte n’y touchent jamais.

Revolut, MobilePay et Monzo n’offrent aucun moyen pour une app de confirmer qu’un paiement
a bien eu lieu ; ces pourboires transitent donc par un petit relais open source que nous
exploitons sur **Firebase** — des Cloud Functions et Firestore dans `europe-west1`, avec
la page de pourboires du fan servie depuis **`tip.live.tips/t/<id>`**. Il ne touche jamais
à l’argent. Pour permettre à votre appareil de gérer la page, l’app crée un **identifiant
d’utilisateur anonyme** dans Firebase Authentication, sans nom et sans e-mail. Voici tout
ce que le relais traite.

### Ce que l’artiste stocke

Créer une page de pourboires stocke le **nom d’affichage de l’artiste, son message
public, sa devise et les identifiants de paiement qu’il a choisi de publier** (son lien
de paiement Stripe, son nom d’utilisateur Revolut, son Box ID MobilePay, son nom
d’utilisateur Monzo), et, si les demandes de chansons sont activées, **sa liste publique
de chansons et ses prix par chanson**. Tout cela est de l’information que l’artiste publie
de toute façon délibérément à l’intention des fans.

- **Conservation : une page de pourboires sans compte derrière elle est supprimée
  automatiquement après 90 jours d’inactivité.** Une page de pourboires qui appartient à
  un compte connecté vit aussi longtemps que le groupe auquel elle appartient.
- L’artiste peut la supprimer **immédiatement** depuis l’app, à tout moment.
- Aucune adresse e-mail, aucun mot de passe, aucun nom légal, aucune coordonnée bancaire
  n’est collecté ici.
- Le secret de la page n’est stocké **que sous forme de hachage**. Nous ne pourrions pas
  vous dire ce secret si vous le demandiez ; nous pouvons seulement en vérifier un.

### Ce qu’un fan envoie

Le formulaire de pourboire demande un **montant**, et, en option, un **nom** et un
**message** — et, pour une demande de chanson, quelle chanson. C’est tout le formulaire.
Pas d’e-mail, pas de numéro de téléphone, pas de compte. Vous pouvez laisser un pourboire
sans nom ni message ; il ne se passe rien si vous les omettez. Les deux peuvent être
affichés sur un écran devant un public ; merci donc de ne rien écrire de sensible sur
vous-même ou sur quelqu’un d’autre.

Où va ce texte écrit par un fan, et pour combien de temps, dépend de si l’artiste est
connecté :

- **Si la page de pourboires n’a aucun compte derrière elle**, le pourboire est écrit dans
  une **file d’attente de livraison** — un unique document qui n’existe que pour être
  remis à l’écran de l’artiste. Quand l’écran affiche le pourboire, **l’appareil de
  l’artiste supprime ce document.** La suppression *est* l’accusé de réception. Si l’écran
  de l’artiste est hors ligne — téléphone verrouillé, pas de réseau — le pourboire
  **attend dans cette file pendant environ une heure**, afin de ne pas être simplement
  perdu, et passe dès que l’écran se reconnecte. Si personne ne se reconnecte, il est
  **supprimé sans avoir été vu**, balayé selon une planification. Pour un artiste sans
  compte, **cette file est le seul endroit où du texte écrit par un fan est stocké sur
  notre serveur, et elle est vidée en 70 minutes environ.**
  Il y a une exception : si l’artiste transfère la page vers un compte pendant ce délai, les
  pourboires en attente passent dans l’historique de ce compte. Les noms et les messages y
  sont supprimés après 24 mois.
  Pour repérer les doubles
  appuis, nous conservons aussi une empreinte à sens unique d’un pourboire jusqu’à
  l’arrivée du pourboire suivant ou jusqu’à la suppression de la page.
- **Si la page de pourboires appartient à un compte connecté**, il n’y a pas de file.
  Notre serveur écrit le pourboire **directement dans l’historique propre à cet artiste**
  sous son uid — dans la session de ce soir si un set est en cours, ou dans les archives
  propres au groupe sinon. Il y reste **aussi longtemps que le groupe**, sauf que **votre
  nom et votre message sont supprimés après 24 mois**. Les pourboires par carte sont
  conservés dans ce même historique. Le prestataire de paiement de l’artiste conserve ses
  propres enregistrements.
- Votre nom et votre message sont également placés dans la **note de paiement** qui
  s’ouvre dans Revolut, MobilePay ou Monzo — c’est ainsi que l’artiste sait qui a laissé
  un pourboire. Ces sociétés les traitent ensuite au titre de leurs propres politiques de
  confidentialité.
- Le relais ne conserve **aucun registre de pourboires inter-artistes**. Il ne peut
  montrer, ni à vous, ni à nous, ni à personne d’autre, une liste de qui a laissé un
  pourboire à qui, tous artistes confondus.

### Adresses IP et lutte contre les abus

Un formulaire ouvert auquel n’importe qui peut envoyer des données a besoin d’une
protection contre les bots, donc :

- Votre adresse IP est envoyée à **Cloudflare Turnstile** — une vérification anti-bot qui
  s’exécute sur la page de pourboires — pour vérifier que vous n’êtes pas un bot.
  Turnstile est un produit Cloudflare, utilisé à la place d’un CAPTCHA qui vous
  profilerait. Le relais lui-même tourne sur Firebase. Voir la
  [politique de confidentialité de Cloudflare](https://www.cloudflare.com/privacypolicy/).
- Votre IP sert aussi à **limiter le débit** des requêtes — envoyer un pourboire, créer
  une page de pourboires, utiliser un code d’ajout d’appareil. Ce que nous stockons pour
  cela, c’est un **hachage cryptographique salé de l’IP**, jamais l’IP elle-même, pendant
  environ **trois heures**, puis il est supprimé. Le sel est un secret du serveur : sans
  lui, le code refuse de stocker quoi que ce soit, plutôt que de garder un hachage qui
  pourrait être inversé.
- Les **journaux d’exploitation de Google** enregistrent les détails techniques des
  requêtes adressées au relais — URL, horodatage, statut — pendant une durée limitée.
  Notre code ne journalise aucun nom, aucun message, aucun secret et aucun en-tête ;
  quelques entrées contiennent l’identifiant interne d’un compte ou d’un appareil. Google
  agit comme notre sous-traitant.

### Compteurs

Le relais compte **combien de pourboires** une page de pourboires donnée a relayés, afin
que nous puissions repérer les abus et savoir si la chose sert à quelque chose. C’est un
nombre. Il ne contient aucune donnée de fan.

## Qui traite quoi

| Qui | Ce qu’ils reçoivent | Pourquoi |
| --- | --- | --- |
| **Google (Firebase)** | Les comptes, les données synchronisées d’un artiste connecté, le secret de signature chiffré, une clé Stripe que nous détenons encore (chiffrée), une clé en transit entre deux appareils (chiffrée, et que nous ne pouvons pas ouvrir), les signalements que Stripe nous envoie, le relais, les jetons push et leur livraison, les journaux serveur | Le compte facultatif, le relais facultatif et les notifications push |
| **Google Cloud KMS** | Les clés qui enveloppent un secret de signature ou une clé Stripe que nous détenons encore (jamais le secret en clair) | Les garder illisibles au repos |
| **Apple** | Votre connexion, si vous utilisez Se connecter avec Apple, et les notifications push sur les appareils Apple | La connexion et les notifications push |
| **Services de taux de change** (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`) | L’adresse IP de l’appareil qui demande les taux du jour | Afficher les montants dans une seule devise |
| **Stripe** | Les données de paiement du fan, en tant que responsable du traitement indépendant ; les requêtes que l’app effectue avec la clé de l’artiste, directement depuis l’appareil ; et, tant que nous détenons encore une clé antérieure, les requêtes que notre serveur effectue avec elle | Les pourboires par carte |
| **Cloudflare** | L’IP et le user-agent de toute personne qui charge ce site ; les statistiques de visite décrites ci-dessus ; et l’IP du fan, pour la vérification Turnstile sur la page de pourboires. Et notre DNS. | Distribuer et protéger le site, compter les visites, tenir les bots à l’écart du formulaire de pourboire |
| **Resend** | L’adresse e-mail, le nom et le texte d’un message que nous envoyons à un utilisateur connecté | L’envoi d’e-mails depuis live.tips |
| **GitHub** | L’IP et le user-agent de toute personne qui charge ce site | L’hébergement du site |
| **Votre navigateur / le service push de votre téléphone** (p. ex. celui de Google pour Chrome) | Un jeton push et le contenu de la notification, si vous avez activé les notifications | Délivrer les notifications push |
| **Revolut / MobilePay / Monzo** | Tout ce que le fan fait dans leur propre app, note de paiement incluse | Ces moyens de paiement |

Nous ne vendons rien à personne, et il n’y a personne d’autre sur cette liste.

## Base légale, si vous en avez besoin (RGPD)

- Faire fonctionner un compte que vous avez demandé, synchroniser vos propres données vers vos
  propres appareils, connecter votre compte Stripe, faire passer une clé chiffrée entre vos
  appareils, conserver une clé Stripe antérieure jusqu’à ce que vous fassiez la transition,
  faire fonctionner le relais pour un artiste qui l’a activé et envoyer une push que vous avez
  activée : **exécution d’un contrat** avec l’artiste, article 6, paragraphe 1, point b).
- Pour les pourboires des fans, et pour les autres paiements que nous voyons sur le compte
  Stripe d’un artiste, c’est l’artiste qui décide et nous agissons pour l’artiste. La base
  légale est donc celle de l’artiste : normalement l’**intérêt légitime**, article 6,
  paragraphe 1, point f), à voir et à enregistrer les pourboires qu’il reçoit et à les
  retrouver parmi ses paiements. Le nom et le message sont facultatifs, et vous pouvez vous
  opposer à ce traitement. Des paiements qui ne sont pas des pourboires, nous ne stockons rien.
- Limitation de débit, Turnstile, quotas fondés sur l’IP hachée et révocation
  d’appareils : **intérêt légitime**, article 6, paragraphe 1, point f), à empêcher qu’un
  service gratuit et ouvert ne soit détruit par les bots et la fraude, et à garder les
  comptes des artistes en sécurité.
- Journaux de serveur : **intérêt légitime** à exploiter et sécuriser le service.
- Statistiques de visite et e-mails occasionnels au sujet du service lui-même : **intérêt
  légitime** à savoir si le projet est utilisé et à informer ses utilisateurs de ce qui
  les concerne. Vous pouvez vous opposer à l’un comme à l’autre à tout moment.

Vous n’êtes pas obligé de nous fournir des données. Sans compte, nous ne pouvons simplement pas
proposer la synchronisation, et sans clé Stripe sur l’un de vos appareils, l’app ne peut pas
connecter les pourboires par carte. Nous ne prenons à votre sujet, par des moyens automatisés,
aucune décision produisant des effets juridiques ou des effets significatifs similaires.

## Supprimer des choses

Cela compte plus que n’importe quelle promesse que nous pourrions faire à ce sujet, alors
voici exactement ce qui existe aujourd’hui.

- **Votre clé Stripe** : vous déconnecter de votre compte la supprime de cet appareil.
  Déconnecter Stripe dans l’app la supprime de l’appareil sur lequel vous le faites ; vos
  autres appareils gardent leur copie jusqu’à ce que vous l’y supprimiez ou que vous vous y
  déconnectiez. Seule la suppression de la clé dans Stripe y met fin partout.
- **Le webhook** : quand vous déconnectez Stripe, supprimez un groupe ou supprimez votre compte
  sur un appareil qui détient la clé, l’app retire le webhook de votre compte Stripe. Tant que
  nous détenons encore une clé antérieure, c’est notre serveur qui le fait à sa place. Sans
  clé, ni l’une ni l’autre ne le peut, et l’app vous indique ce qu’il vous reste à supprimer
  dans Stripe. Dans tous les cas, nous supprimons ce qui se trouve de notre côté et refusons
  tout ce que Stripe envoie encore.
- **Sans compte** : supprimez vos profils dans l’app, puis désinstallez-la. Si vous aviez
  une page de pourboires, supprimez-la d’abord ; sinon, elle est supprimée après 90 jours
  d’inactivité.
- **Un groupe** : supprimer un groupe dans l’app efface les données cloud de ce groupe — ses
  réglages, son secret de signature, une clé Stripe que nous détenons encore, ses sessions, son
  historique de pourboires, sa page de pourboires et ses entrées dans le fil de notifications —
  en même temps que la copie sur l’appareil. L’opération se termine peu après la suppression du
  groupe.
- **Une page de pourboires** : supprimez-la ou régénérez-la dans l’app et elle est effacée
  du relais aussitôt, pourboires en attente compris.
- **Les notifications push** : désactivez-les sur un appareil et son jeton push est
  supprimé. Le fil de notifications se vide avec le groupe ou le compte.
- **Un appareil** : Réglages → Sécurité liste vos appareils. Vous pouvez en révoquer un, ou
  vous déconnecter partout ailleurs. Se déconnecter partout ailleurs met fin aux autres
  sessions ; un appareil révoqué individuellement est déconnecté la prochaine fois qu’il est en
  ligne, et sa clé Stripe est supprimée à ce moment-là. Un appareil volé peut garder la clé ;
  supprimez donc aussi cette clé dans Stripe.
- **Votre compte entier** : l’app le supprime, depuis les réglages de connexion de votre
  compte, avec tous les groupes, pages de pourboires, historiques et appareils qu’il contient,
  les secrets de signature et toute clé Stripe que nous détenons encore. Vos autres appareils
  quittent ensuite le compte d’eux-mêmes et suppriment les clés Stripe de ce compte : un
  appareil où l’app est ouverte, peu après ; un appareil où elle est fermée ou qui est hors
  ligne, la prochaine fois que vous y ouvrez l’app avec une connexion. Si vous ne pouvez pas
  accéder à l’app, écrivez à **[contact@live.tips](mailto:contact@live.tips)** et nous le
  ferons à la main.
- **Ce qui reste un certain temps** : les enregistrements techniques nécessaires pour terminer
  la suppression, pour empêcher vos autres appareils d’écrire dans un compte supprimé et pour
  ignorer les messages répétés de Stripe, pendant quelques jours, et les éventuelles
  sauvegardes de la base de données jusqu’à leur expiration. Les produits, les prix, les liens
  de demande de chanson et les paiements présents dans le compte Stripe de l’artiste
  appartiennent à l’artiste et y restent ; l’artiste peut désactiver les liens dans Stripe.
- **Comptes inutilisés** : nous ne supprimons pas automatiquement un compte parce qu’il
  n’est pas utilisé. Supprimez-le vous-même, ou demandez-nous de le faire.

## En cas de problème

Si des données à caractère personnel que nous détenons sont exposées d’une manière qui
fait courir un risque à des personnes, nous le notifions à l’autorité finlandaise de
protection des données dans les 72 heures après en avoir pris connaissance, et nous en
informons les personnes et les artistes concernés dans les meilleurs délais.

## Vos droits

Vous pouvez nous demander :

- de vous donner **une copie** de ce que nous détenons à votre sujet, ou de le
  **rectifier** ;
- de l’**effacer** ;
- d’en **limiter** l’utilisation pendant qu’une question est en cours de règlement ;
- de vous remettre, dans un format courant, les données que vous nous avez fournies, afin
  que vous puissiez **les transférer ailleurs** ;
- d’arrêter, lorsque nous nous fondons sur l’intérêt légitime : vous avez un **droit
  d’opposition**.

Écrivez à **[contact@live.tips](mailto:contact@live.tips)**. C’est gratuit, et nous
répondons **dans un délai d’un mois**. Nous pouvons vous demander un élément qui montre
que les données sont bien les vôtres.

Vous pouvez aussi introduire une réclamation auprès de l’autorité de protection des
données du lieu où vous vivez. En Finlande, il s’agit du **Bureau du médiateur à la
protection des données**, [tietosuoja.fi](https://tietosuoja.fi/en/), P.O. Box 800, 00531
Helsinki, tietosuoja@om.fi.

En pratique, l’essentiel est déjà entre vos mains : un artiste peut supprimer une page de
pourboires ou un groupe depuis l’app à tout moment, les pourboires de fans non livrés sur
une page sans compte sont effacés en une heure environ,
sauf si la page est d’abord transférée vers un compte, et si vous n’utilisez que Stripe
et ne vous connectez jamais, nous n’avons jamais eu vos pourboires.

## Enfants

live.tips ne s’adresse pas aux enfants. Une page de pourboires est ouverte à tous ; si un
enfant a laissé un nom ou un message, écrivez-nous donc et nous aiderons à le supprimer.

## Modifications

Nous mettrons cette page à jour quand le logiciel changera. Si une modification est
importante pour vous, l’app vous le dit quand vous l’ouvrez, avant que la modification ne
prenne effet lorsque nous le pouvons. Nous n’envoyons pas d’e-mails individuels à ce
sujet, sauf si la loi nous y oblige. Comme tout le projet est open
source, **chaque version passée de cette politique se trouve dans l’historique git
public** — vous pouvez comparer exactement ce qui a changé et quand.

## Langue

Cette politique est publiée dans toutes les langues prises en charge par le site, par
commodité. En cas de divergence entre une traduction et la version anglaise, **la version
anglaise est l’original**, mais la divergence n’est jamais utilisée pour réduire vos
droits.
