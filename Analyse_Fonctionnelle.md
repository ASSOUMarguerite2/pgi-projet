# Analyse fonctionnelle et dossier de conception

## AFRICA BUSINESS SARL

**Cours :** Génie logiciel  
**Enseignant :** Dr CAPO-CHICHI Gilbert  
**Objet :** conception d’un dispositif intégré de gestion commerciale, de stock et de comptabilité  
**Version :** 1.0 — 4 décembre 2026

> **Traçabilité des consignes.** Le sujet demande une analyse fonctionnelle (acteurs, interactions, besoins et rapports), les diagrammes de cas d’utilisation, de classes, de séquence, d’activité, de composants et de déploiement, puis MCD, MLD, MPD, SQL, dix états de gestion et des opérations d’administration/sécurité. Le présent dossier suit ces points. La numérotation « cinq types » du livrable UML est incohérente avec les six diagrammes listés dans l’énoncé; les six sont donc fournis. Les schémas de données sont présentés séparément.

## 1. Synthèse

AFRICA BUSINESS SARL vend du matériel informatique et des fournitures bureautiques. La gestion au cahier et dans des fichiers Excel entraîne des pertes d’information, des doublons, une visibilité tardive sur les stocks et les recettes, ainsi que la production manuelle des factures. Le système cible centralise les référentiels et les opérations, conserve la traçabilité et fournit des états fiables à la direction.

Le périmètre fonctionnel couvre les clients, les employés et comptes, les produits, les ventes et leurs lignes, la facturation, les paiements, les fournisseurs, les commandes fournisseurs et les mouvements de stock. Les diagrammes explicitent les responsabilités et les flux. Le schéma SQL fourni cible MySQL 8.0+ avec InnoDB.

## 2. Analyse de l’existant et justification

### 2.1 Problèmes et conséquences

| Problème constaté | Court terme | Moyen terme | Long terme |
|---|---|---|---|
| Données clients dispersées ou perdues | Recherche et ressaisie | Historique client incomplet | Perte de fidélité et décisions commerciales faussées |
| Stock suivi manuellement | Écart entre stock réel et théorique | Ruptures ou surstock | Ventes perdues, immobilisation de trésorerie |
| Ventes irrégulièrement enregistrées | Oubli d’opérations | Recettes difficiles à rapprocher | Comptes peu fiables et risque de fraude |
| Factures manuelles | Erreurs de calcul et retards | Réclamations et suivi d’impayés difficile | Litiges et perte de conformité documentaire |
| Recettes non consolidées | Totaux journaliers incertains | Pilotage mensuel tardif | Décisions stratégiques sans données solides |
| Plusieurs employés saisissent la même information | Doublons | Incohérences entre services | Référentiel non maîtrisé et responsabilité difficile à établir |

L’entreprise a sollicité l’informatisation pour disposer d’une source de données partagée, réduire les erreurs de saisie, suivre les produits disponibles, enregistrer et facturer les ventes, suivre règlements et commandes, connaître recettes et chiffre d’affaires à jour, et attribuer les opérations à des utilisateurs autorisés.

### 2.2 Objectifs mesurables proposés

- Toute vente validée est rattachée à un client, un commercial et à une ou plusieurs lignes de produits.
- Le stock disponible est contrôlé avant validation et mis à jour de façon atomique avec la vente.
- Chaque vente validée reçoit une facture identifiable; plusieurs paiements peuvent régler une facture.
- Les rapports demandés peuvent être recalculés à partir des opérations enregistrées.
- Chaque utilisateur dispose d’un compte nominatif et de droits correspondant à sa fonction.
- Les sauvegardes peuvent être restaurées dans une base d’essai séparée.

Ces critères constituent des objectifs de conception; ils devront être validés lors de la recette avec les utilisateurs.

## 3. Périmètre, utilisateurs et responsabilités

| Acteur | Responsabilités | Données/opérations principales |
|---|---|---|
| Direction générale | Supervision et pilotage | Consultation des ventes, recettes, stocks, impayés et indicateurs par période |
| Commercial | Relation client et vente | Enregistrement/consultation clients, préparation et validation des ventes |
| Achats | Approvisionnement | Gestion des fournisseurs et commandes, suivi de leur état |
| Magasinier | Produits et stock | Consultation du stock, réception, ajustement autorisé et traçabilité des mouvements |
| Comptable | Factures et paiements | Suivi des factures, enregistrement des règlements et consultation des recettes |
| RH | Dossier du personnel | Création et mise à jour des employés et fonctions |
| Administrateur technique | Exploitation technique et sécurité | Comptes/roles MySQL, sauvegardes, restauration, maintenance; ne modifie pas les opérations commerciales sans rôle distinct |
| Client (acteur externe) | Achat | Fournit ses informations et choisit les produits; n’accède pas directement au système interne dans le périmètre actuel |
| Fournisseur (acteur externe) | Fourniture de marchandises | Reçoit les commandes et livre les produits; pas d’accès direct au SI prévu |

Les personnes physiques sont des acteurs. Les services Commercial, Achats, Magasin, Comptabilité, RH et Direction sont des unités organisationnelles qui portent les responsabilités indiquées.

## 4. Besoins fonctionnels et règles métier

### 4.1 Fonctionnalités attendues

| Code | Fonctionnalité | Acteur principal |
|---|---|---|
| F01 | Se connecter et se déconnecter; contrôler le rôle | Tous les utilisateurs |
| F02 | Créer, rechercher, consulter et mettre à jour un client | Commercial |
| F03 | Consulter et gérer les produits, prix et seuils d’alerte | Magasin, direction |
| F04 | Préparer une vente, choisir client/produits/quantités et vérifier la disponibilité | Commercial, service de vente |
| F05 | Valider ou abandonner une vente et conserver son historique | Commercial |
| F06 | Décrémenter le stock et journaliser les sorties | Système, magasin |
| F07 | Émettre une facture liée à une vente validée | Service de facturation |
| F08 | Enregistrer un paiement total ou partiel et suivre le solde | Comptabilité |
| F09 | Gérer fournisseurs, commandes et réceptions | Achats, magasin |
| F10 | Administrer les employés et leur compte applicatif | RH, administrateur |
| F11 | Produire les dix états de gestion spécifiés | Direction, comptabilité, commercial |
| F12 | Administrer les comptes de base, privilèges et sauvegardes | Administrateur technique |

### 4.2 Règles de gestion

1. Un client peut avoir zéro ou plusieurs ventes; une vente concerne un seul client.
2. Une vente est saisie par un seul commercial; un employé commercial peut saisir plusieurs ventes.
3. Une vente contient une ou plusieurs lignes, chacune pour un produit et une quantité strictement positive. Un même produit apparaît au plus une fois dans une vente (clé composée dans le modèle SQL).
4. Le prix unitaire de vente est conservé dans la ligne au moment de la vente, afin que les changements futurs de tarif ne changent pas l’historique.
5. Une vente validée doit disposer d’un stock suffisant. La validation, la sortie de stock, le mouvement de stock et la création de facture doivent être exécutées dans une transaction atomique.
6. Une facture correspond à une vente; plusieurs paiements peuvent être enregistrés pour cette facture. Un paiement partiel laisse un solde dû.
7. Une commande fournisseur contient des lignes de produits et peut être réceptionnée en plusieurs fois. La quantité reçue ne dépasse pas la quantité commandée.
8. Toute entrée, sortie ou correction physique du stock produit un mouvement attribué à un employé et daté.
9. Une vente annulée n’est pas comptée dans le chiffre d’affaires. La procédure d’annulation et la remise en stock doivent être tracées.
10. Le sujet ne précise pas la TVA, les remises, les retours, les unités, ni les règles d’arrondi. Le modèle conserve des montants décimaux et utilise le prix de ligne; ces politiques doivent être confirmées avant le développement final.

### 4.3 Besoins non fonctionnels

- **Intégrité :** clés étrangères, contrôles de quantité et transaction de vente.
- **Sécurité :** comptes nominatifs, moindre privilège, secrets hachés dans l’application, journaux d’opération et sauvegardes protégées.
- **Disponibilité :** stratégie de sauvegarde périodique et procédure de restauration testée.
- **Traçabilité :** dates d’opération, identifiant d’employé, statut et historique des mouvements.
- **Évolutivité :** séparation interface, services métier et persistance; tables normalisées.
- **Ergonomie :** erreurs de stock explicites, recherche rapide et affichage des soldes lisibles.

## 5. Modélisation UML

Les trois cartes Lucid sont organisées par thèmes et comportent chacune trois pages (un diagramme par page). Les liens sont regroupés dans `LIENS_DIAGRAMMES.md`.

### 5.1 Cas d’utilisation

Les cas principaux sont : s’authentifier; gérer clients; gérer produits et stock; enregistrer une vente; vérifier le stock; émettre une facture; enregistrer un paiement; gérer fournisseurs et commandes; réceptionner les marchandises; consulter les rapports; gérer employés; administrer la base et restaurer une sauvegarde.

**Relation vente / facture :** « Enregistrer une vente » inclut le contrôle du stock lors de la validation; une vente validée déclenche la génération d’une facture. La génération est modélisée comme `<<include>>` si toute vente validée doit produire systématiquement une facture, conformément à l’énoncé (« donne lieu à une facture »). Si l’émission pouvait être différée ou facultative, `<<extend>>` serait plus approprié. L’hypothèse retenue ici est l’émission obligatoire à la validation.

### 5.2 Classes et responsabilités

| Classe | Attributs principaux | Méthodes principales |
|---|---|---|
| Employe | id, matricule, nom, prénom, adresse, téléphone, fonction | activer(), modifierProfil() |
| Utilisateur | id, identifiant, hashMotDePasse, rôle, actif | authentifier(), autoriser(action) |
| Client | id, nom, prénom, téléphone, courriel, adresse | rechercher(), mettreAJour() |
| Produit | id, référence, libellé, prixAchat, prixVente, quantité, seuil | vérifierDisponibilité(q), ajusterStock(q) |
| Fournisseur | id, raisonSociale, coordonnées, actif | mettreAJour() |
| Vente | id, numéro, date, statut, client, commercial | ajouterLigne(), calculerTotal(), valider(), annuler() |
| LigneVente | vente, produit, quantité, prixUnitaire | sousTotal() |
| Facture | id, numéro, date, échéance, statut, vente | calculerSolde(), marquerPayée() |
| Paiement | id, date, montant, mode, référence | enregistrer(), validerMontant() |
| CommandeFournisseur | id, numéro, date, statut, fournisseur, acheteur | ajouterLigne(), réceptionner() |
| LigneCommande | commande, produit, quantitéCommandée, quantitéReçue, prixAchat | enregistrerRéception() |
| MouvementStock | id, date, type, quantité, motif, produit, employé | enregistrer() |

**Associations et multiplicités :** Client 1—0..* Vente; Employé 1—0..* Vente (rôle commercial); Vente 1—1..* LigneVente; Produit 1—0..* LigneVente; Vente 1—1 Facture; Facture 1—0..* Paiement; Fournisseur 1—0..* CommandeFournisseur; CommandeFournisseur 1—1..* LigneCommande; Produit 1—0..* LigneCommande; Produit 1—0..* MouvementStock; Employé 1—0..* MouvementStock; Employé 1—0..1 Utilisateur. La vente compose ses lignes; la commande compose ses lignes. Les lignes n’ont pas de sens autonome sans leur agrégat parent.

### 5.3 Séquence de la vente décrite

Le client demande trois ordinateurs et des souris. Le commercial s’authentifie, recherche le client, sélectionne les références et quantités. L’interface transmet au service de vente qui contrôle session/autorisation via le gestionnaire de compte, puis demande à la base le client, produits et stocks. Si les quantités sont suffisantes, le commercial valide. Le service ouvre une transaction, verrouille les lignes de stock concernées, revérifie les quantités, enregistre vente et lignes, décrémente le stock, écrit les mouvements, puis appelle le service de facturation. La facture est enregistrée avant validation de la transaction; l’interface présente numéro et total. En cas de stock insuffisant ou d’échec, la transaction est annulée et l’interface affiche l’erreur, sans vente partielle.

### 5.4 Activité d’approvisionnement, de paiement et de commande

Le flux d’approvisionnement commence par le besoin de réassort, la vérification des seuils, la préparation/validation d’une commande fournisseur, son envoi, la réception totale ou partielle, le contrôle des quantités et la mise à jour du stock avec mouvement d’entrée. Les écarts sont signalés et la commande reste partielle si des articles manquent.

Pour un paiement, le comptable retrouve une facture émise, saisit montant/mode/référence, vérifie que le montant est positif et qu’il ne dépasse pas le solde selon la politique retenue, enregistre le paiement, recalcule le solde puis marque la facture payée ou partiellement payée. Le sujet exige également la gestion d’une commande fournisseur; ce flux apparaît dans la troisième page de la carte UML correspondante.

### 5.5 Composants et déploiement

Composants demandés : interface utilisateur; module de gestion des clients; module de gestion des ventes; module de gestion des stocks; module de facturation; module de comptabilité; base de données. Le diagramme relie interface et modules métier, puis les modules au dépôt MySQL. Les équipements minimaux proposés sont : postes clients (PC, navigateur, réseau local); serveur applicatif; serveur MySQL ou instance dédiée avec stockage redondant; commutateur/routeur et pare-feu; alimentation secourue; support de sauvegarde chiffré distinct; postes/imprimante pour éditer les factures si nécessaire. Une petite structure peut héberger application et base sur une même machine de serveur au démarrage, mais leur séparation améliore l’isolement et la maintenance. L’énoncé ne fournit pas de volumétrie ni d’exigences de disponibilité pour dimensionner précisément le matériel.

## 6. Conception des données

### 6.1 MCD (conceptuel)

Entités : EMPLOYE, UTILISATEUR, CLIENT, FOURNISSEUR, PRODUIT, VENTE, LIGNE_VENTE, FACTURE, PAIEMENT, COMMANDE_FOURNISSEUR, LIGNE_COMMANDE, MOUVEMENT_STOCK. Les associations Vente–Produit et Commande–Produit sont plusieurs-à-plusieurs et sont résolues par les entités associatives LigneVente et LigneCommande, qui portent quantités et prix historiques.

### 6.2 MLD (relationnel)

- EMPLOYE(**id_employe**, matricule UQ, nom, prenom, adresse, telephone, fonction, actif)
- UTILISATEUR(**id_utilisateur**, id_employe FK/UQ, nom_connexion UQ, mot_de_passe_hash, role_app, actif)
- CLIENT(**id_client**, nom, prenom, telephone, email, adresse)
- FOURNISSEUR(**id_fournisseur**, raison_sociale, telephone, email, adresse, actif)
- PRODUIT(**id_produit**, reference UQ, libelle, description, prix_achat, prix_vente, quantite_stock, seuil_alerte, actif)
- VENTE(**id_vente**, numero_vente UQ, id_client FK, id_commercial FK, date_vente, statut)
- LIGNE_VENTE(**id_vente** FK, **id_produit** FK, quantite, prix_unitaire), PK(id_vente,id_produit)
- FACTURE(**id_facture**, numero_facture UQ, id_vente FK/UQ, date_facture, echeance, statut)
- PAIEMENT(**id_paiement**, id_facture FK, date_paiement, montant, mode_paiement, reference_paiement, id_comptable FK)
- COMMANDE_FOURNISSEUR(**id_commande**, numero_commande UQ, id_fournisseur FK, id_acheteur FK, date_commande, statut)
- LIGNE_COMMANDE(**id_commande** FK, **id_produit** FK, quantite_commandee, quantite_recue, prix_achat_unitaire), PK(id_commande,id_produit)
- MOUVEMENT_STOCK(**id_mouvement**, id_produit FK, id_employe FK, date_mouvement, type_mouvement, quantite, motif, id_vente FK nullable, id_commande FK nullable)

### 6.3 MPD et choix techniques

Le MPD est livré dans `sql/01_schema.sql`: MySQL 8.0+, InnoDB, UTF-8 `utf8mb4`, clés numériques auto-incrémentées, montants `DECIMAL(14,2)`, quantités entières, clés étrangères et index sur les dates de vente/mouvement et l’identifiant commercial. Les tables de lignes utilisent des clés primaires composées. La quantité disponible est conservée dans Produit pour consultation rapide et complétée par un journal de mouvements pour audit.

La validation d’une vente doit appliquer dans une transaction : verrouillage des produits (`SELECT ... FOR UPDATE`), vérification des quantités, insertion de vente/lignes, décrément des stocks, insertion des mouvements et facture, puis `COMMIT`; toute erreur entraîne `ROLLBACK`. L’application doit empêcher la double soumission d’une même vente (numéro unique/idempotence). Une réception suit la logique symétrique pour incrémenter stock et mouvement.

## 7. États de gestion et interprétation

Les dix requêtes demandées se trouvent dans `sql/02_requetes_gestion.sql`: top 5 produits par quantité vendue; clients avec moins de trois ventes validées; montant des ventes par commercial; liste des fournisseurs; produits jamais vendus; factures impayées/partiellement réglées; total des paiements; ventes entre dates; meilleur client en montant d’achat; chiffre d’affaires par commercial. Le calcul d’une vente/facture est `SUM(quantité × prix_unitaire)`. Les ventes annulées ou brouillons sont exclues. Les dates sont inclusives avec `BETWEEN`; pour inclure toute la journée finale sans heure connue, adapter la borne à une borne exclusive du jour suivant.

## 8. Administration, sécurité et continuité

- Créer un compte MySQL nominatif par acteur ou par agent; associer des rôles de privilèges selon le besoin. Ne pas utiliser le compte administrateur dans l’application.
- Limiter les droits : commercial sur clients et ventes; achats sur fournisseurs/commandes; magasin sur stock et réceptions; comptabilité sur paiements et factures; RH sur employés; direction en lecture des indicateurs; administrateur pour l’exploitation uniquement.
- Conserver un hash de mot de passe produit par une fonction dédiée de l’application (Argon2id ou bcrypt); ne jamais stocker ni versionner de mot de passe en clair. Le SQL d’exemple utilise des espaces réservés.
- Utiliser TLS si les connexions quittent une machine de confiance; protéger les fichiers de sauvegarde par permissions et chiffrement; journaliser les connexions et changements sensibles.
- Programmer des sauvegardes complètes régulières, avec politique de rétention définie et copies hors du serveur. Le script fournit les commandes `mysqldump` et la restauration sous `africa_business_test`. Vérifier après restauration les tables, contraintes, volumes et quelques totaux.
- Le principe de séparation des tâches est souhaitable : l’auteur d’une vente ne valide pas seul les ajustements d’inventaire sensibles, et l’administration technique est attribuée séparément.

`sql/03_administration.sql` contient les rôles et commandes d’exemple. Les privilèges précis doivent être vérifiés sur la version de MySQL et ajustés au fonctionnement retenu (par exemple, l’interface peut appeler des procédures stockées dédiées plutôt que recevoir des privilèges directs d’écriture).

## 9. Limites et décisions à faire valider

Le sujet ne précise pas les noms des membres du groupe, les coordonnées réelles, la TVA, les remises, les retours, la devise, le numéro légal de facture, les moyens de paiement autorisés, l’inventaire d’ouverture, les seuils par défaut, les règles d’annulation ni le volume d’utilisateurs. Aucun élément fictif n’est présenté comme une donnée de l’entreprise. Les valeurs et politiques correspondantes sont à confirmer avec le Dr CAPO-CHICHI Gilbert et les responsables d’AFRICA BUSINESS SARL avant développement.

## 10. Livrables associés

- Rapport présent : analyse fonctionnelle et conception raisonnée.
- `sql/01_schema.sql` : création MySQL commentée.
- `sql/02_requetes_gestion.sql` : dix requêtes de gestion demandées.
- `sql/03_administration.sql` : rôles, moindre privilège, sauvegarde et restauration d’essai.
- `LIENS_DIAGRAMMES.md` : trois liens Lucid, chacun ouvrant une carte à trois pages.
