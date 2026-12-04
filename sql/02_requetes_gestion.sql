USE africa_business;

-- 1. Les cinq produits ayant le plus grand volume vendu
SELECT p.id_produit, p.reference, p.libelle, SUM(lv.quantite) AS quantite_vendue
FROM produit p JOIN ligne_vente lv ON lv.id_produit=p.id_produit
JOIN vente v ON v.id_vente=lv.id_vente AND v.statut='VALIDEE'
GROUP BY p.id_produit, p.reference, p.libelle
ORDER BY quantite_vendue DESC LIMIT 5;

-- 2. Clients ayant effectué moins de trois achats (aucune vente comprise)
SELECT c.id_client, c.nom, c.prenom, COUNT(v.id_vente) AS nombre_achats
FROM client c LEFT JOIN vente v ON v.id_client=c.id_client AND v.statut='VALIDEE'
GROUP BY c.id_client, c.nom, c.prenom
HAVING COUNT(v.id_vente)<3 ORDER BY nombre_achats, c.nom;

-- 3. Montant total des ventes par commercial
SELECT e.id_employe, e.nom, e.prenom,
       COALESCE(SUM(lv.quantite*lv.prix_unitaire),0) AS montant_total
FROM employe e JOIN vente v ON v.id_commercial=e.id_employe
JOIN ligne_vente lv ON lv.id_vente=v.id_vente
WHERE v.statut='VALIDEE'
GROUP BY e.id_employe, e.nom, e.prenom ORDER BY montant_total DESC;

-- 4. Fournisseurs actifs
SELECT id_fournisseur, raison_sociale, telephone, email, adresse
FROM fournisseur WHERE actif=TRUE ORDER BY raison_sociale;

-- 5. Produits qui n'ont jamais figuré dans une vente validée
SELECT p.id_produit, p.reference, p.libelle, p.quantite_stock
FROM produit p WHERE NOT EXISTS (
  SELECT 1 FROM ligne_vente lv JOIN vente v ON v.id_vente=lv.id_vente
  WHERE lv.id_produit=p.id_produit AND v.statut='VALIDEE'
) ORDER BY p.libelle;

-- 6. Factures impayées ou partiellement payées
SELECT f.id_facture, f.numero_facture, f.date_facture,
       COALESCE(t.total_facture,0) AS montant_facture,
       COALESCE(p.paye,0) AS montant_paye,
       COALESCE(t.total_facture,0)-COALESCE(p.paye,0) AS solde_restant,
       CASE WHEN COALESCE(p.paye,0)=0 THEN 'IMPAYEE' ELSE 'PARTIELLE' END AS etat_paiement
FROM facture f
JOIN vente v ON v.id_vente=f.id_vente
LEFT JOIN (SELECT id_vente, SUM(quantite*prix_unitaire) total_facture
           FROM ligne_vente GROUP BY id_vente) t ON t.id_vente=v.id_vente
LEFT JOIN (SELECT id_facture, SUM(montant) paye FROM paiement GROUP BY id_facture) p
           ON p.id_facture=f.id_facture
WHERE f.statut='EMISE' AND COALESCE(p.paye,0)<COALESCE(t.total_facture,0)
ORDER BY f.date_facture;

-- 7. Montant cumulé des paiements reçus
SELECT COALESCE(SUM(montant),0) AS total_paiements_recus FROM paiement;

-- 8. Ventes comprises entre deux dates; remplacer les paramètres ci-dessous
SET @date_debut = '2026-01-01 00:00:00';
SET @date_fin   = '2026-12-31 23:59:59';
SELECT v.numero_vente, v.date_vente, c.nom AS client, c.prenom,
       e.nom AS commercial, e.prenom AS prenom_commercial,
       SUM(lv.quantite*lv.prix_unitaire) AS montant_vente
FROM vente v JOIN client c ON c.id_client=v.id_client
JOIN employe e ON e.id_employe=v.id_commercial
JOIN ligne_vente lv ON lv.id_vente=v.id_vente
WHERE v.statut='VALIDEE' AND v.date_vente BETWEEN @date_debut AND @date_fin
GROUP BY v.id_vente, v.numero_vente, v.date_vente, c.nom, c.prenom, e.nom, e.prenom
ORDER BY v.date_vente;

-- 9. Meilleur client au montant total d'achats
SELECT c.id_client, c.nom, c.prenom, SUM(lv.quantite*lv.prix_unitaire) AS montant_achats
FROM client c JOIN vente v ON v.id_client=c.id_client
JOIN ligne_vente lv ON lv.id_vente=v.id_vente
WHERE v.statut='VALIDEE'
GROUP BY c.id_client, c.nom, c.prenom
ORDER BY montant_achats DESC LIMIT 1;

-- 10. Chiffre d'affaires par commercial; seul le statut VALIDEE est comptabilisé
SELECT e.id_employe, e.nom, e.prenom,
       COALESCE(SUM(CASE WHEN v.statut='VALIDEE' THEN lv.quantite*lv.prix_unitaire ELSE 0 END),0) AS chiffre_affaires
FROM employe e LEFT JOIN vente v ON v.id_commercial=e.id_employe
LEFT JOIN ligne_vente lv ON lv.id_vente=v.id_vente
GROUP BY e.id_employe, e.nom, e.prenom ORDER BY chiffre_affaires DESC;
