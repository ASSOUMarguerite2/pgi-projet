-- Base de données du dispositif de gestion d’AFRICA BUSINESS SARL
CREATE DATABASE IF NOT EXISTS africa_business
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE africa_business;

-- Référentiel des employés et utilisateurs du système
CREATE TABLE employe (
  id_employe BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  matricule VARCHAR(30) NOT NULL UNIQUE,
  nom VARCHAR(80) NOT NULL,
  prenom VARCHAR(120) NOT NULL,
  adresse VARCHAR(255),
  telephone VARCHAR(30),
  fonction VARCHAR(80) NOT NULL,
  actif BOOLEAN NOT NULL DEFAULT TRUE,
  cree_le TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE utilisateur (
  id_utilisateur BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_employe BIGINT UNSIGNED NOT NULL UNIQUE,
  nom_connexion VARCHAR(80) NOT NULL UNIQUE,
  mot_de_passe_hash VARCHAR(255) NOT NULL,
  role_app ENUM('DIRECTION','COMMERCIAL','ACHATS','MAGASIN','COMPTABILITE','RH','ADMIN') NOT NULL,
  actif BOOLEAN NOT NULL DEFAULT TRUE,
  derniere_connexion DATETIME,
  CONSTRAINT fk_utilisateur_employe FOREIGN KEY (id_employe) REFERENCES employe(id_employe)
) ENGINE=InnoDB;

CREATE TABLE client (
  id_client BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(120) NOT NULL,
  prenom VARCHAR(120),
  telephone VARCHAR(30),
  email VARCHAR(160),
  adresse VARCHAR(255),
  cree_le TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE fournisseur (
  id_fournisseur BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  raison_sociale VARCHAR(160) NOT NULL,
  telephone VARCHAR(30),
  email VARCHAR(160),
  adresse VARCHAR(255),
  actif BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE produit (
  id_produit BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  reference VARCHAR(50) NOT NULL UNIQUE,
  libelle VARCHAR(160) NOT NULL,
  description TEXT,
  prix_achat DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  prix_vente DECIMAL(14,2) NOT NULL,
  quantite_stock INT UNSIGNED NOT NULL DEFAULT 0,
  seuil_alerte INT UNSIGNED NOT NULL DEFAULT 0,
  actif BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT chk_produit_prix CHECK (prix_achat >= 0 AND prix_vente >= 0)
) ENGINE=InnoDB;

-- Une vente est initiée par un commercial pour un client
CREATE TABLE vente (
  id_vente BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  numero_vente VARCHAR(40) NOT NULL UNIQUE,
  id_client BIGINT UNSIGNED NOT NULL,
  id_commercial BIGINT UNSIGNED NOT NULL,
  date_vente DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  statut ENUM('BROUILLON','VALIDEE','ANNULEE') NOT NULL DEFAULT 'BROUILLON',
  CONSTRAINT fk_vente_client FOREIGN KEY (id_client) REFERENCES client(id_client),
  CONSTRAINT fk_vente_commercial FOREIGN KEY (id_commercial) REFERENCES employe(id_employe),
  INDEX idx_vente_date (date_vente), INDEX idx_vente_commercial (id_commercial)
) ENGINE=InnoDB;

-- Détail associatif entre ventes et produits; le prix unitaire est figé à la vente
CREATE TABLE ligne_vente (
  id_vente BIGINT UNSIGNED NOT NULL,
  id_produit BIGINT UNSIGNED NOT NULL,
  quantite INT UNSIGNED NOT NULL,
  prix_unitaire DECIMAL(14,2) NOT NULL,
  PRIMARY KEY (id_vente, id_produit),
  CONSTRAINT fk_ligne_vente_vente FOREIGN KEY (id_vente) REFERENCES vente(id_vente),
  CONSTRAINT fk_ligne_vente_produit FOREIGN KEY (id_produit) REFERENCES produit(id_produit),
  CONSTRAINT chk_ligne_vente_quantite CHECK (quantite > 0)
) ENGINE=InnoDB;

-- Une facture est émise pour une vente; les règlements peuvent être partiels
CREATE TABLE facture (
  id_facture BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  numero_facture VARCHAR(40) NOT NULL UNIQUE,
  id_vente BIGINT UNSIGNED NOT NULL UNIQUE,
  date_facture DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  echeance DATE,
  statut ENUM('EMISE','PAYEE','ANNULEE') NOT NULL DEFAULT 'EMISE',
  CONSTRAINT fk_facture_vente FOREIGN KEY (id_vente) REFERENCES vente(id_vente)
) ENGINE=InnoDB;

CREATE TABLE paiement (
  id_paiement BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_facture BIGINT UNSIGNED NOT NULL,
  date_paiement DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  montant DECIMAL(14,2) NOT NULL,
  mode_paiement ENUM('ESPECES','MOBILE_MONEY','VIREMENT','CHEQUE','AUTRE') NOT NULL,
  reference_paiement VARCHAR(100),
  id_comptable BIGINT UNSIGNED NOT NULL,
  CONSTRAINT fk_paiement_facture FOREIGN KEY (id_facture) REFERENCES facture(id_facture),
  CONSTRAINT fk_paiement_comptable FOREIGN KEY (id_comptable) REFERENCES employe(id_employe),
  CONSTRAINT chk_paiement_montant CHECK (montant > 0)
) ENGINE=InnoDB;

CREATE TABLE commande_fournisseur (
  id_commande BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  numero_commande VARCHAR(40) NOT NULL UNIQUE,
  id_fournisseur BIGINT UNSIGNED NOT NULL,
  id_acheteur BIGINT UNSIGNED NOT NULL,
  date_commande DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  statut ENUM('BROUILLON','ENVOYEE','PARTIELLE','RECUE','ANNULEE') NOT NULL DEFAULT 'BROUILLON',
  CONSTRAINT fk_commande_fournisseur FOREIGN KEY (id_fournisseur) REFERENCES fournisseur(id_fournisseur),
  CONSTRAINT fk_commande_acheteur FOREIGN KEY (id_acheteur) REFERENCES employe(id_employe)
) ENGINE=InnoDB;

CREATE TABLE ligne_commande (
  id_commande BIGINT UNSIGNED NOT NULL,
  id_produit BIGINT UNSIGNED NOT NULL,
  quantite_commandee INT UNSIGNED NOT NULL,
  quantite_recue INT UNSIGNED NOT NULL DEFAULT 0,
  prix_achat_unitaire DECIMAL(14,2) NOT NULL,
  PRIMARY KEY (id_commande, id_produit),
  CONSTRAINT fk_ligne_commande_commande FOREIGN KEY (id_commande) REFERENCES commande_fournisseur(id_commande),
  CONSTRAINT fk_ligne_commande_produit FOREIGN KEY (id_produit) REFERENCES produit(id_produit),
  CONSTRAINT chk_ligne_commande_qte CHECK (quantite_commandee > 0 AND quantite_recue <= quantite_commandee)
) ENGINE=InnoDB;

-- Journal des entrées et sorties de stock pour conserver la traçabilité
CREATE TABLE mouvement_stock (
  id_mouvement BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_produit BIGINT UNSIGNED NOT NULL,
  id_employe BIGINT UNSIGNED NOT NULL,
  date_mouvement DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  type_mouvement ENUM('ENTREE','SORTIE','AJUSTEMENT') NOT NULL,
  quantite INT UNSIGNED NOT NULL,
  motif VARCHAR(160) NOT NULL,
  id_vente BIGINT UNSIGNED,
  id_commande BIGINT UNSIGNED,
  CONSTRAINT fk_mouvement_produit FOREIGN KEY (id_produit) REFERENCES produit(id_produit),
  CONSTRAINT fk_mouvement_employe FOREIGN KEY (id_employe) REFERENCES employe(id_employe),
  CONSTRAINT fk_mouvement_vente FOREIGN KEY (id_vente) REFERENCES vente(id_vente),
  CONSTRAINT fk_mouvement_commande FOREIGN KEY (id_commande) REFERENCES commande_fournisseur(id_commande),
  CONSTRAINT chk_mouvement_quantite CHECK (quantite > 0),
  INDEX idx_mouvement_date (date_mouvement)
) ENGINE=InnoDB;
