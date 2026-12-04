-- Exemple pour MySQL 8.0 : remplacer les noms @'localhost' et secret par les comptes
-- et secrets gérés dans l'environnement. Ne pas mettre de mots de passe dans Git.
CREATE ROLE IF NOT EXISTS 'role_commercial';
CREATE ROLE IF NOT EXISTS 'role_achats';
CREATE ROLE IF NOT EXISTS 'role_magasin';
CREATE ROLE IF NOT EXISTS 'role_comptabilite';
CREATE ROLE IF NOT EXISTS 'role_direction';
CREATE ROLE IF NOT EXISTS 'role_rh';

GRANT SELECT, INSERT, UPDATE ON africa_business.client TO 'role_commercial';
GRANT SELECT ON africa_business.produit TO 'role_commercial';
GRANT SELECT, INSERT ON africa_business.vente TO 'role_commercial';
GRANT SELECT, INSERT ON africa_business.ligne_vente TO 'role_commercial';
GRANT SELECT ON africa_business.facture TO 'role_commercial';

GRANT SELECT ON africa_business.produit TO 'role_achats';
GRANT SELECT ON africa_business.fournisseur TO 'role_achats';
GRANT INSERT, UPDATE, SELECT ON africa_business.commande_fournisseur TO 'role_achats';
GRANT INSERT, UPDATE, SELECT ON africa_business.ligne_commande TO 'role_achats';

GRANT SELECT ON africa_business.produit TO 'role_magasin';
GRANT UPDATE (quantite_stock) ON africa_business.produit TO 'role_magasin';
GRANT SELECT, INSERT ON africa_business.mouvement_stock TO 'role_magasin';
GRANT SELECT ON africa_business.commande_fournisseur TO 'role_magasin';
GRANT SELECT, UPDATE ON africa_business.ligne_commande TO 'role_magasin';

GRANT SELECT ON africa_business.facture TO 'role_comptabilite';
GRANT SELECT, INSERT ON africa_business.paiement TO 'role_comptabilite';
GRANT SELECT ON africa_business.vente TO 'role_comptabilite';
GRANT SELECT ON africa_business.ligne_vente TO 'role_comptabilite';

GRANT SELECT ON africa_business.client TO 'role_direction';
GRANT SELECT ON africa_business.produit TO 'role_direction';
GRANT SELECT ON africa_business.vente TO 'role_direction';
GRANT SELECT ON africa_business.ligne_vente TO 'role_direction';
GRANT SELECT ON africa_business.facture TO 'role_direction';
GRANT SELECT ON africa_business.paiement TO 'role_direction';
GRANT SELECT ON africa_business.fournisseur TO 'role_direction';
GRANT SELECT ON africa_business.commande_fournisseur TO 'role_direction';
GRANT SELECT ON africa_business.ligne_commande TO 'role_direction';
GRANT SELECT ON africa_business.mouvement_stock TO 'role_direction';
GRANT SELECT, INSERT, UPDATE ON africa_business.employe TO 'role_rh';
GRANT SELECT ON africa_business.utilisateur TO 'role_rh';

-- Créer un compte nominatif et lui attribuer un seul rôle adapté à ses tâches.
-- Exemple (à adapter; secrets personnels saisis hors du dépôt):
-- CREATE USER 'agent_commercial'@'localhost' IDENTIFIED BY 'REMPLACER_HORS_GIT';
-- GRANT 'role_commercial' TO 'agent_commercial'@'localhost';
-- SET DEFAULT ROLE 'role_commercial' TO 'agent_commercial'@'localhost';

-- Sauvegarde complète depuis un terminal, avec mot de passe demandé de façon interactive:
-- mysqldump --user=admin --password --single-transaction --routines --triggers africa_business > africa_business.sql
-- Restauration dans une base d'essai distincte:
-- CREATE DATABASE africa_business_test CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
-- mysql --user=admin --password africa_business_test < africa_business.sql
-- Vérifier les tables, les comptages et les requêtes de contrôle avant de considérer le test réussi.

