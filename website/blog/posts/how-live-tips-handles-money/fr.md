---
title: Comment live.tips gère l'argent (il ne le gère pas)
description: Il n'y a pas de solde live.tips, pas de calendrier de versement et aucune commission. Voici l'architecture qui rend ces trois affirmations ennuyeuses plutôt que courageuses.
slug: comment-live-tips-gere-argent
---

N'importe quelle cagnotte à pourboires peut afficher « 0 % de commission » sur sa
page d'accueil. La question intéressante, c'est ce que le logiciel devrait faire pour
*commencer* à prélever une part, et quelle proportion tu pourrais en voir.

Pour live.tips, la réponse est : il faudrait le reconstruire. Ce n'est pas une
promesse sur nos intentions, c'est une description de l'endroit où va l'argent.

## L'argent ne passe jamais par nous

Quand un fan touche un montant par carte, le paiement est créé sur **ton** compte
Stripe, arrive sur **ton** solde Stripe et est versé selon **ton** calendrier Stripe. La
seule commission est le frais de traitement standard de Stripe lui-même, que Stripe te
facture directement, exactement comme il le ferait si tu avais intégré Stripe toi-même.

Il n'y a pas de solde de notre côté parce qu'aucun argent ne nous parvient jamais. Nous
ne pourrions pas prélever un pourcentage sans d'abord construire la chose qui détient
l'argent — et cette chose n'existe pas.

C'est vrai que tu te connectes ou non. Ce que la connexion change, c'est le chemin des
*données*, pas celui de l'argent, et les deux sections suivantes sont honnêtes sur la
façon exacte dont cela se passe.

## Tes clés, et où elles vivent

La configuration demande une clé d'API Stripe *restreinte*, pas une clé secrète de production —
celles-là, nous les refusons d'emblée. Restreinte signifie que la clé ne sait faire que
quelques choses : créer le lien de pourboire à prix libre, lire les paiements de ton compte et,
si tu te connectes avec Apple ou Google, mettre en place les signalements que Stripe nous
envoie. Elle ne peut pas lire ton solde, déclencher des versements, émettre des remboursements
ni déplacer de l'argent. Elle *peut* lire les enregistrements de paiement, et ceux-ci
comprennent ce que Stripe sait du payeur, comme un nom ou une adresse e-mail. Si elle fuitait
demain, quelqu'un pourrait créer des liens de pourboire dans ton compte et lire ces
enregistrements jusqu'à ce que tu révoques la clé. Cela mérite d'être protégé.

**La clé que tu connectes reste sur tes propres appareils, que tu sois connecté ou non.** Elle
réside dans le trousseau de l'appareil lui-même, et l'application ne l'utilise que pour
dialoguer avec `api.stripe.com`, en TLS. Dans la version navigateur, il n'y a pas de trousseau
: la clé se trouve dans le stockage propre à ce navigateur, ce qui la protège moins bien ; ne
l'utilise donc que sur un appareil auquel tu fais confiance. Tant que tu n'utilises que Stripe
et aucun compte, aucun serveur live.tips ne voit ta clé ni tes pourboires. L'application
récupère bien des taux de change publics et charge le logiciel Firebase de Google, et aucun des
deux ne reçoit de clé ni de pourboire.

**Quand tu te connectes, la clé reste toujours chez toi.** La tablette sur scène ne l'obtient
que si tu l'y mets : tu la colles, ou tu scannes un code et la clé voyage chiffrée entre tes
deux appareils. Elle passe par notre serveur en chemin, et nous ne pouvons pas l'ouvrir. Si tu
te connectes avec Apple ou Google, nous recevons à la place un *secret de signature* de la part
de Stripe. Il prouve que le signalement d'un paiement provient bien de Stripe, et il n'ouvre
rien dans ton compte. Nous le conservons chiffré. Disons le reste franchement : se connecter
place un serveur live.tips sur le chemin entre Stripe et ton historique de pourboires. Jamais
l'argent — les données.

**Les versions antérieures faisaient autrement.** Elles envoyaient la clé d'un artiste connecté
sur notre serveur. Si tu as connecté Stripe de cette façon, la clé s'y trouve encore, chiffrée
(une clé AES-256 propre à chaque secret, elle-même enveloppée par Google Cloud KMS), et nos
fonctions ne l'utilisent que pour dialoguer avec Stripe en ton nom. Elle disparaît quand tu
connectes une nouvelle clé dans l'application actuelle. L'application te le demandera, et elle
affichera le jour après lequel nous supprimons les clés qui restent.

## Les serveurs, et ce qu'ils ne peuvent pas faire

Il y en a deux, et tous deux sont minimaux.

**Le relais** existe parce que Revolut, MobilePay et Monzo ne peuvent pas être pilotés
depuis un navigateur comme Stripe. Il est utilisé même si tu n'as pas de compte. Les
activer met en marche une poignée de fonctions Firebase qui servent ta page de pourboires
à `tip.live.tips`. Il stocke le profil public de ta page de pourboires — le nom affiché
et les identifiants de paiement que tu as choisi de publier — et, pour une page sans
compte derrière elle, ne conserve aucun historique de pourboires : un pourboire n'attend
que le temps que ton appareil de scène l'affiche, et tout ce que personne n'est venu
récupérer est balayé en 70 minutes environ. Il ne voit aucun argent et s'autodétruit
après 90 jours d'inactivité. Si tu n'utilises que Stripe et ne te connectes jamais, le
relais ne voit jamais un pourboire.

**Le côté Stripe** n'existe qu'une fois que tu te connectes avec Apple ou Google. Stripe
signale les paiements de ton compte à une adresse à nous, pour que tes pourboires, y compris
ceux qui tombent entre les sets, atteignent tous tes appareils. Cela inclut des paiements qui
ne sont pas des pourboires : nous lisons ces signalements pour les distinguer et n'en stockons
rien. Les paiements sur un terminal de carte comptent tous comme des pourboires. C'est une
copie d'un événement, pas une copie de l'argent. Elle ne peut pas déplacer un centime. (Un
compte invité n'a pas d'adresse de ce type : son appareil interroge lui-même Stripe et
enregistre les pourboires dans le compte.)

Aucun des deux serveurs ne peut prélever une part, parce qu'aucun n'est où que ce soit
près de l'argent. Le maximum que l'un ou l'autre puisse faire, c'est tomber en panne — et
une configuration Stripe seule, sans compte, ne dépend d'aucun des deux.

## Le compte que tu n'es pas obligé de créer

L'application démarre toujours sur un profil local à l'appareil, ce qu'elle a toujours
été : ta cagnotte, ta clé et ton historique de pourboires vivent sur l'appareil. (Active
Revolut, MobilePay ou Monzo, et le relais ci-dessus détient aussi ta page de pourboires.)
Il n'y a rien à créer.

Se connecter — avec Apple, avec Google ou en tant qu'invité — est désormais possible, et cela
n'existe que pour une seule raison : un deuxième appareil. Si la tablette sur scène et le
téléphone dans ta poche doivent afficher la même soirée, il faut bien que quelque chose se
place entre les deux, et ce quelque chose est Firestore, la base de données de Google. Tes
groupes, tes réglages et ton historique de pourboires — noms et messages des fans compris —
vivent là. La clé Stripe que tu connectes, non. Aucun autre utilisateur ne peut lire ton coin
de cette base. En tant qu'exploitant, nous le pouvons techniquement, et nous n'utilisons cet
accès que pour faire fonctionner, sécuriser et réparer le service. Les noms et les messages
sont supprimés après 24 mois. La connexion elle-même, Firebase Authentication, est traitée aux
États-Unis.

C'est un vrai changement dans l'histoire de la confidentialité, et cela mérite d'être dit
franchement plutôt que découvert : sans compte et avec Stripe seul, aucun serveur
live.tips ne voit un pourboire ; avec un compte, le nôtre les stocke. La [politique de
confidentialité](/fr/privacy/) contient la liste complète. C'est le prix du deuxième
appareil, et c'est à toi de le payer ou de le refuser. Ce à quoi cela ne touche jamais,
c'est l'argent — un compte déplace tes données, pas ton solde, et il n'y a toujours
aucune commission.

## Pourquoi tu ne devrais pas nous croire sur parole

Tout ce qui précède est vérifiable. Le code source est sous licence MIT et public, et le
site est un build statique déployé par GitHub Actions sur GitHub Pages — aucune
infrastructure cachée, rien de compilé derrière une porte. Ouvre l'onglet réseau pendant
un pourboire de démonstration et lis les requêtes.

Voilà la véritable promesse du produit. Non pas que tu doives nous faire confiance, mais
que tu peux vérifier.
