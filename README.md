# AFRICA BUSINESS SARL — Analyse fonctionnelle et base de données

Projet de **Génie logiciel** (ING2, Génie Mathématique et Modélisation, ENSGMM-UNSTIM, année 2026–2027).
**Étudiante :** ASSOU Marguérite · **Enseignant :** CAPO-CHICHI Gilbert

Ce dépôt contient les scripts SQL du projet : création de la base MySQL, jeu d'essai, dix requêtes de gestion, comptes et privilèges, sauvegarde et restauration. Le raisonnement complet (analyse, UML, MCD/MLD/MPD, maquettes) est dans le rapport PDF **Analyse_Fonctionnelle_ASSOU_Marguerite.pdf**, dont les annexes A.1 à A.5 reprennent ces scripts et leurs résultats.

## 1. Contexte

AFRICA BUSINESS SARL vend du matériel informatique et des outils bureautiques. Elle gère aujourd'hui ses activités avec un cahier et des fichiers Excel, ce qui entraîne des pertes d'information, un stock mal suivi, des factures manuelles et l'absence de situation financière à jour. Le projet conçoit un dispositif de gestion intégré, de l'analyse des besoins jusqu'à la création et l'administration de la base de données.

## 2. Contenu

```
africa_business/
├── README.md                          ce fichier
└── sql/
    ├── 01_schema.sql                  création de la base et des 14 tables
    ├── 02_donnees_essai.sql           jeu d'essai fictif
    ├── 03_requetes_gestion.sql        les 10 requêtes de gestion
    ├── 04_administration.sql          rôles, comptes, privilèges
    └── 05_sauvegarde_restauration.sh  sauvegarde puis restauration dans une base de test
```

## 3. Prérequis

- MySQL **8.0 ou plus** (moteur InnoDB, jeu de caractères utf8mb4). Les scripts ont aussi été exécutés sur MariaDB 10.11 (voir section 8).
- Un compte MySQL pouvant créer des bases, des rôles et des comptes (par exemple `root`).
- Pour le script de sauvegarde : `mysqldump` et un shell Bash.

## 4. Installation pas à pas

Depuis le dossier `sql/`, dans cet ordre :

```bash
mysql -u root -p < 01_schema.sql              # crée la base africa_business et ses tables
mysql -u root -p < 02_donnees_essai.sql       # charge le jeu d'essai (facultatif)
mysql -u root -p < 03_requetes_gestion.sql    # exécute les 10 requêtes
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS africa_business_test CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
mysql -u root -p < 04_administration.sql      # crée les rôles et les comptes
./05_sauvegarde_restauration.sh u_admin1      # sauvegarde puis restauration d'essai
```

Attention : `01_schema.sql` commence par `DROP DATABASE IF EXISTS africa_business`. Ne l'exécutez pas sur une base contenant des données à conserver.

## 5. Modèle de données (14 tables)

| Table | Rôle |
|---|---|
| `service` | Les six services de l'entreprise (données de référence) |
| `categorie` | Catégories de produits |
| `employe` | Personnel, fonction et service d'appartenance |
| `utilisateur` | Compte applicatif lié à un employé (mot de passe haché, rôle) |
| `client`, `fournisseur` | Tiers |
| `produit` | Catalogue, prix, stock, seuil d'alerte, catégorie |
| `vente`, `ligne_vente` | Ventes et leurs lignes (clé primaire composée) |
| `facture`, `paiement` | Une facture par vente ; plusieurs paiements possibles |
| `commande_fournisseur`, `ligne_commande` | Approvisionnement et réceptions partielles |
| `mouvement_stock` | Journal de toutes les entrées et sorties de stock |

Choix principaux : clés numériques auto-incrémentées, montants en `DECIMAL(14,2)`, contraintes `CHECK` sur les quantités et les montants, prix unitaire conservé dans chaque ligne de vente, quantité reçue limitée à la quantité commandée.

La vente doit s'exécuter dans une **transaction** : verrouillage des produits (`SELECT … FOR UPDATE`), insertion de la vente et des lignes, décrément du stock avec mouvements, création de la facture, puis `COMMIT` ; toute erreur déclenche un `ROLLBACK`.

## 6. Les dix requêtes de gestion

| N° | État | Remarque |
|---|---|---|
| Q1 | Cinq produits les plus vendus | Ventes validées, `LIMIT 5` |
| Q2 | Clients avec moins de 3 achats | `LEFT JOIN` pour inclure les clients sans achat |
| Q3 | Montant total des ventes par commercial | **Montant facturé** : somme de quantité × prix des ventes validées |
| Q4 | Fournisseurs de l'entreprise | Liste complète avec l'indicateur « actif » |
| Q5 | Produits jamais vendus | `NOT EXISTS` sur les ventes validées |
| Q6 | Factures impayées ou partielles | Solde = total de la vente − paiements reçus |
| Q7 | Total des paiements reçus | Somme de `paiement.montant` |
| Q8 | Ventes entre deux dates | Début inclus, jour suivant la fin exclu, pour couvrir toute la journée finale |
| Q9 | Meilleur client | Plus grand montant total d'achats |
| Q10 | Chiffre d'affaires par commercial | **Chiffre d'affaires encaissé** : somme des paiements reçus sur ses ventes |

Q3 et Q10 mesurent deux choses différentes : ce qui a été vendu (Q3) et ce qui a été réellement encaissé (Q10).

## 7. Administration et sécurité

Sept rôles avec le principe du moindre privilège : `r_commercial`, `r_achats`, `r_magasin`, `r_comptable`, `r_rh`, `r_direction` (lecture seule) et `r_admin_tech` (lecture pour la sauvegarde, tous droits sur la base de test, aucune écriture métier).

`04_administration.sql` crée quatre comptes de démonstration : `u_commercial1`, `u_comptable1`, `u_direction1`, `u_admin1`, tous avec le mot de passe provisoire `Chang3_Moi!2026` **expiré à la première connexion**. Remplacez-le avant tout usage autre que l'essai, et créez les comptes achats, magasin et RH sur le même modèle. Les mots de passe applicatifs doivent être stockés hachés (Argon2id ou bcrypt), jamais en clair.

Sauvegarde : `mysqldump --single-transaction --routines --triggers`. Restauration : dans la base séparée `africa_business_test`, jamais directement sur la production.

## 8. Tests réalisés

Les scripts ont été exécutés sur **MariaDB 10.11** (compatible MySQL 8) avec le jeu d'essai fictif :

- les dix requêtes retournent des résultats cohérents ; sur le jeu d'essai, l'écart entre Q3 et Q10 pour « Agent A » est de 520 000 FCFA, soit le solde encore dû sur une facture ;
- un comptable ne peut pas modifier `produit`, un commercial ne peut pas lire `paiement`, l'administrateur technique ne peut écrire dans aucune table métier (erreur 1142 dans les trois cas) ;
- après restauration, la base de test contient le même nombre de ventes (8) et le même total de paiements (2 313 000 FCFA) que la production.

Une différence de syntaxe : la commande `SET DEFAULT ROLE … TO …` (MySQL 8) s'écrit `FOR` sur MariaDB. Les scripts n'ont pas été testés sur MySQL 8 lui-même.

## 9. Hypothèses retenues

L'énoncé ne fixe pas plusieurs paramètres. Le rapport propose des valeurs, **à faire valider par l'enseignant et l'entreprise** : devise FCFA, prix TTC avec TVA de 18 %, remises jusqu'à 10 % sans validation, numérotation `VTE-/FAC-/CMD-AAAA-NNNNN`, moyens de paiement (espèces, virement, chèque, Mobile Money), seuil d'alerte par défaut de 5 unités, sauvegarde quotidienne conservée 30 jours. La volumétrie (10 à 15 utilisateurs, 50 à 150 ventes par jour, environ 2 000 références) est une hypothèse de dimensionnement. Le taux de TVA, les remises et la numérotation ne sont pas encore codés dans les scripts : ils relèvent de l'application.

## 10. Diagrammes UML (Lucid)

Accès en consultation et commentaires, sans modification, après connexion à un compte Lucid :

- Carte UML 1 (cas d'utilisation, classes, séquence) : https://lucid.app/lucidchart/cd0ffdd9-8ca9-4ac3-99ac-7dfed0243bf4/edit?invitationId=inv_f0236177-b32d-4e4a-bb02-cf462b9d537d
- Carte UML 2 (activités, composants, déploiement) : https://lucid.app/lucidchart/83cf2861-1d20-4061-9dd6-fe5e6e721a73/edit?invitationId=inv_50a2a705-1ad5-4dff-bfdb-0ca06f5d0707
- Carte Données (MCD, MLD, MPD) : https://lucid.app/lucidchart/fd96de25-9401-4792-8a26-93d8fff32cc6/edit?invitationId=inv_201b421a-87c8-467c-9979-068cd06eb380

La carte de classes de Lucid ne contient que le noyau ventes et facturation ; le rapport présente le diagramme complet à quatorze classes.

## 11. Limites

- Aucune application web n'est livrée : le rapport contient les maquettes des écrans, pas leur code.
- Les données du jeu d'essai sont fictives et ne reprennent aucune donnée de l'entreprise.
- Les identifiants légaux de l'entreprise (numéros fiscaux, adresse, logo) sont à renseigner par l'entreprise.