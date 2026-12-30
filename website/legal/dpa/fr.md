---
title: Accord sur le traitement des données
description: Quand un fan laisse un nom ou un message à un artiste, c’est l’artiste qui décide pourquoi, et live.tips traite ces données pour lui. Cet accord indique ce que nous pouvons faire et ne pouvons pas faire avec ces données, comme l’exige l’article 28 du RGPD.
updated: 2026-12-30
updated_label: Dernière mise à jour le 30 décembre 2026
---

Cet accord fait partie des [Conditions d’utilisation](/fr/terms/). Il s’applique entre **vous,
l’artiste** (le responsable du traitement) et **Nikita Rabykin**, l’exploitant de live.tips (le
sous-traitant), chaque fois que les données à caractère personnel de vos fans passent par un
serveur live.tips. Dans cet accord, « vos fans » désigne aussi les autres personnes qui paient
par l’intermédiaire de votre compte Stripe. Vous l’acceptez en même temps que les conditions,
de la manière que les conditions décrivent. Si vous n’utilisez que Stripe et aucun compte, rien
ne passe par notre serveur et cet accord n’a rien à couvrir.

## Ce que nous traitons pour vous

| | |
| --- | --- |
| **Finalité** | Afficher les pourboires et les demandes de chansons sur votre écran, vous avertir et conserver votre historique de pourboires |
| **Ce que nous en faisons** | Réception, stockage, affichage, envoi vers vos appareils, suppression |
| **Personnes concernées** | Vos fans, et les autres personnes qui paient par l’intermédiaire de votre compte Stripe |
| **Données concernées** | Nom ou pseudonyme, message, montant, devise, heure, moyen de paiement, référence du paiement chez Stripe, chanson demandée |
| **Paiements qui ne sont pas des pourboires** | Si vous vous connectez avec Apple ou Google et connectez Stripe dans l’app actuelle, Stripe nous signale chaque passage en caisse terminé et chaque paiement réussi sur votre compte, avec ce qu’il sait du payeur. Tant que nous détenons encore une clé Stripe provenant d’une version antérieure de l’app, notre serveur rencontre aussi ces paiements quand il lit vos pourboires, et si cette clé autorisait un webhook, Stripe nous les signale également. Nous ne les lisons que pour trouver vos pourboires et ne stockons rien des autres. Chaque paiement par terminal de carte compte comme un pourboire |
| **Durée** | Tant que vous utilisez le service. Les noms et les messages sont supprimés après 24 mois. Sur une page de pourboires sans compte, les pourboires non livrés sont effacés en 70 minutes environ, sauf si la page est d’abord transférée vers un compte |

Nous ne demandons pas de données sensibles aux fans. Un fan peut malgré tout écrire
quelque chose de sensible dans un message ; ne l’y invitez donc pas.

## Ce dont vous êtes responsable

Vous vous assurez que vous avez le droit de collecter ces données et que vos fans en sont
informés. La page de pourboires leur indique l’essentiel pour vous. Les personnes qui vous
paient pour autre chose ne voient pas cette page ; vous les informez donc vous-même. La page de
paiement de Stripe est affichée sous votre propre compte Stripe. Vous répondez aux questions de
vos fans sur leurs données, et nous vous aidons.

## Ce à quoi nous nous engageons

1. **Vos instructions.** Nous ne traitons ces données que pour fournir le service tel que
   décrit dans les conditions, la politique de confidentialité et vos réglages dans l’app,
   et selon vos autres instructions documentées, y compris lorsque des données sortent de
   l’UE. Si une loi exige autre chose, nous vous en informons au préalable, sauf si cette
   loi l’interdit. Si nous pensons qu’une instruction enfreint le droit de la protection
   des données, nous vous le disons.
2. **Confidentialité.** Toute personne qui peut accéder aux données est tenue de les
   garder confidentielles. Aujourd’hui, il s’agit d’une seule personne, l’exploitant.
3. **Sécurité.** Les données sont chiffrées en transit et au repos. Les comptes sont séparés
   par des règles d’accès. Une clé Stripe que vous connectez dans l’app actuelle reste sur vos
   appareils, et notre serveur ne peut pas la lire. Les secrets de signature de vos webhooks,
   et les clés Stripe provenant de versions antérieures de l’app que nous détenons encore, sont
   chiffrés une seconde fois avec une clé conservée dans Google Cloud KMS. Le code est public.
4. **Les droits de vos fans.** Nous vous aidons à répondre aux demandes d’accès, de
   rectification, d’effacement, de limitation ou de portabilité des données, ou aux
   demandes de cesser de les utiliser.
5. **Incidents de sécurité.** Si nous apprenons qu’une violation touche les données de vos
   fans, nous vous en informons dans les meilleurs délais, avec ce que nous savons. Nous
   vous aidons aussi à remplir vos obligations en matière de sécurité, de notification des
   violations, d’analyses d’impact et de consultation de l’autorité, dans la mesure où
   notre rôle le permet.
6. **Suppression.** Lorsque vous supprimez un groupe ou votre compte, nous supprimons ses
   données. Si vous voulez d’abord une copie, demandez-la-nous avant la suppression. Les
   sauvegardes expirent selon leur propre calendrier.
7. **Preuve.** Nous vous fournissons les informations dont vous avez besoin pour vérifier
   que nous respectons cet accord. La documentation et le code source viennent en premier.
   Si cela ne suffit pas, vous pouvez réaliser un audit à distance, vous-même ou par
   l’intermédiaire d’un auditeur que vous désignez, une fois par an, avec un préavis de 30
   jours et à vos frais. Après une violation, ou lorsqu’une autorité le demande, ces
   limites ne s’appliquent pas.

## Les autres entreprises auxquelles nous faisons appel

Vous nous donnez une autorisation générale de recourir à d’autres sous-traitants. Voici
ceux qui traitent les données de vos fans aujourd’hui :

| Entreprise | Pour quoi faire | Où |
| --- | --- | --- |
| **Google** (Firebase, Google Cloud) | Base de données, fonctions serveur, clés de chiffrement, notifications push | UE ; notifications push dans le monde entier |
| **Cloudflare** | Vérification anti-bot sur la page de pourboires | Monde entier |

Chacune est liée par des conditions de protection des données qui offrent le même niveau
de protection, et nous restons responsables envers vous de ce qu’elles font. Les
transferts hors de l’UE reposent sur le cadre de protection des données UE–États-Unis
(Data Privacy Framework) ou sur des clauses contractuelles types.

Nous annonçons toute nouvelle entreprise ou tout remplacement sur cette page et dans
l’app, **au moins 14 jours avant** qu’elle ne commence. Si vous vous y opposez,
dites-le-nous, ou cessez d’utiliser le service hébergé et supprimez vos données avant
cette date.

Stripe, Revolut, MobilePay, Monzo et les entreprises qui font fonctionner votre téléphone
ou votre navigateur agissent selon leurs propres conditions, et non pour nous.

## Le reste

Cet accord dure aussi longtemps que nous détenons les données de vos fans. Les sections
des [Conditions d’utilisation](/fr/terms/) sur la responsabilité et sur le droit
applicable s’y appliquent. Elles ne limitent les droits de personne au titre du droit de
la protection des données. Si cet accord et les conditions se contredisent au sujet des
données à caractère personnel, cet accord prévaut.

Des questions : **[contact@live.tips](mailto:contact@live.tips)**.
