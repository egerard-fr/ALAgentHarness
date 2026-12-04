---
title: Interdictions de vente par catégorie client et catégorie article
status: draft
depends-on: []
source: conversation du 2026-12-04
---

# Interdictions de vente par catégorie client et catégorie article

## Context

Certaines familles de produits ne doivent pas être vendues à certaines catégories de clients. Le paramétrage repose sur une catégorie affectée au client et sur les catégories articles existantes. Une matrice d'interdictions empêche la sélection des articles concernés dans les devis, commandes et factures directes. Quatre FactBoxes rendent les interdictions visibles depuis les fiches et les listes de catégories.

## Decisions

- D1 - Créer un référentiel de catégories clients, avec un code obligatoire et unique et une description. Un client possède au maximum une catégorie, facultative ; aucune affectation rétroactive (decided : le besoin demande une catégorie par client, sans migration).
- D2 - Stocker uniquement les couples interdits, avec une clé primaire composée du code catégorie client et du code catégorie article. Pas de doublon, de couple incomplet, de règle d'autorisation, de priorité ou de date de validité (decided : matrice simple correspondant au besoin).
- D3 - Contrôler les devis, commandes et factures directes. Exclure commandes cadre, avoirs, retours et documents validés (asked : réponse « Devis commandes factures »).
- D4 - Contrôler lors de la validation du numéro d'article, lors d'un changement effectif du donneur d'ordre et avant le lancement du document. Ne pas ajouter de contrôle spécifique avant expédition ou comptabilisation (asked : réponse « Saisie changement client lancement »).
- D5 - Lors du changement de donneur d'ordre, contrôler les lignes conservées/recréées avec le nouveau client, y compris si l'en-tête n'est pas encore enregistré. Une erreur annule la transaction ; ne jamais supprimer ou remplacer silencieusement les lignes pour contourner l'interdiction (decided : préserver le document et les validations standard).
- D6 - Une interdiction concerne uniquement la catégorie article exacte, jamais ses parents, enfants ou descendants (asked : réponse « Categorie exacte »).
- D7 - Utiliser le client donneur d'ordre courant de l'en-tête, pas le client facturé. Lire la catégorie courante du client et celle de la fiche article, sans les figer dans le document ni utiliser une catégorie de ligne potentiellement obsolète (decided : le besoin porte sur les catégories du client et de l'article).
- D8 - Sans catégorie client, sans catégorie article ou sans couple interdit, autoriser la vente sous réserve des autres contrôles existants. Une référence client/article invalide reste une erreur standard, pas une absence d'interdiction. Ignorer les lignes non article et les numéros d'article vides (decided : aucune règle ne correspond à ces cas).
- D9 - Les modifications des catégories et de la matrice ne parcourent ni ne modifient les documents existants. Elles prennent effet au prochain contrôle D4. Une commande déjà lancée peut donc rester expédiable/comptabilisable après l'ajout d'une interdiction ; une facture comptabilisée sans lancement explicite ne bénéficie pas d'un nouveau contrôle spécifique à la comptabilisation (decided : conséquence explicite du périmètre choisi).
- D10 - Les quatre FactBoxes sont en lecture seule et proposent une action ouvrant la même liste de gestion, filtrée sur la catégorie du contexte. Une modification concerne tous les clients/articles de cette catégorie, jamais uniquement la fiche ouverte. Le code correspondant au contexte est imposé à la création et non modifiable dans la liste filtrée (asked : réponse « Factboxes consultation actions » ; decided : éviter les saisies hors contexte).
- D11 - Sur la fiche article et la liste des catégories articles, afficher les catégories clients interdites, code et description. Sur la fiche client et la liste des catégories clients, afficher les catégories articles interdites, code et description. Les données proviennent directement de la matrice ; pas de copie par article/client (decided : une seule source).
- D12 - Si la catégorie de la fiche est vide, la FactBox doit être vide et l'action de gestion contextuelle indisponible. Ne jamais afficher toute la matrice faute de filtre. Le changement de fiche ou de catégorie actualise le contexte ; le retour de la liste de gestion actualise la FactBox (decided : filtrage sûr).
- D13 - Prévoir une liste des catégories clients accessible par recherche et depuis le champ de la fiche client. La liste globale des interdictions est également accessible par recherche ; pas d'API, d'impression, de champ supplémentaire sur les documents ni de déploiement d'autorisations aux utilisateurs dans cette demande (decided : administration minimale).
- D14 - Interdire la suppression d'une catégorie client affectée à un client ou utilisée par une interdiction. Interdire la suppression d'une catégorie article utilisée par une interdiction, en complément des contrôles standard. Les renommages de codes conservent les relations par les mécanismes standard, sans désactiver la validation des relations (decided : éviter les références orphelines).
- D15 - Réutiliser les extensions existantes « SPP Customer », « SPP Customer Card » et « SPP Item Category » ; isoler les nouveaux objets applicatifs sous `app/src/Sales/CategoryRestriction`, namespace `SPP.Sales.CategoryRestriction`. Les tests sont sous `test/src/Sales/CategoryRestriction` (decided : organisation par fonctionnalité et absence de doublons d'extensions).
- D16 - Tous les nouveaux objets et champs d'extension respectent l'affixe `SPP` de `app/AppSourceCop.json`. Les identifiants sont `<To assign>`, à réserver seulement à l'implémentation. Aucun identifiant n'est réservé dans cette spécification (decided : règles de nommage et de réservation).
- D17 - Contrôle métier centralisé dans une codeunit, appelé depuis les points d'extension de table/document ; jamais exclusivement depuis les pages. Gardes en mémoire sur type de document, type de ligne et numéro vide avant lecture en base ; charger uniquement les champs nécessaires et rechercher le couple par clé (decided : BCQuality, articles `pages-must-not-contain-business-logic` et `guard-event-subscribers-before-db-call`, avec exemples lus).
- D18 - Captions, ToolTips et Labels en anglais avec traduction française dans `Comment`, selon les usages observés. Conserver les paramètres et fournir une erreur explicite identifiant article, client et catégories. Aucun `Commit`, contournement des validations standard, `IsHandled` forcé ou abandon silencieux du contrôle en cas de droits insuffisants (decided : cohérence de l'application et atomicité).
- D19 - Prévoir un jeu de permissions de lecture/exécution pour la vente et un jeu de maintenance de la matrice et des catégories clients. Le premier ne permet pas de modifier le paramétrage ; le second ne donne pas de nouveaux droits généraux de modification des clients ou articles. Les affectations restent administratives (decided : séparer consultation et paramétrage).
- D20 - Vérifier le placement des champs, FactBoxes et actions par compilation et examen des objets/symboles ; pas de TestPage sur le cloud test runner. Les tests de données et de comportement sont des tests codeunit exécutés sur le sandbox SaaS. Les tests de validation/lancement utilisent les véritables points d'entrée standard, pas seulement la méthode métier (decided : vérifier le branchement sans fragiliser le runner).
- D21 - Aucun dossier `rules/` trouvé dans le dépôt, le plugin du harness ou le répertoire partagé inspecté ; aucune règle d'entreprise issue de ces dossiers à appliquer. Les instructions AL partagées et BCQuality restent applicables (decided : énumération effectuée, sans reprendre les règles d'une autre spécification).
- D22 - Pas de dépendance fonctionnelle identifiée avec les spécifications existantes. Ne pas modifier le manifeste, les autres spécifications ou les tests en cours de modification pour ce cadrage (decided : périmètre isolé).
- D23 - Cibler BC 29. Lors de l'implémentation, porter la version minimale `application` du manifeste à `29.0.0.0` si ce changement n'est pas déjà effectué ; ne modifier `platform` ou `runtime` que si nécessaire. Le développeur approuve le contenu sous réserve de vérification technique ; cette approbation conditionnelle ne lève pas O1 et le statut reste `draft` (asked : confirmation BC29 et « Approuver apres verification technique »).

## Acceptance criteria

- AC1 - Une catégorie client créée avec code et description peut être affectée à un client et relue sans changement ; l'affectation d'un code inexistant est refusée.
- AC2 - Une nouvelle interdiction contient deux catégories existantes et non vides ; un doublon ou un code absent/inconnu est refusé.
- AC3 - Pour chacun des types devis, commande et facture, valider le numéro d'un article appartenant à un couple interdit pour le donneur d'ordre échoue avec l'erreur identifiant l'article, le client et les deux catégories.
- AC4 - Pour chacun des types du périmètre, un article est accepté lorsque seul le client facturé appartient à la catégorie interdite et que le donneur d'ordre n'y appartient pas ; la situation inverse est refusée.
- AC5 - Pour chacun des types du périmètre, un article est accepté dans chacun des cas indépendants : catégorie client vide, catégorie article vide, couple non interdit.
- AC6 - Une interdiction sur une catégorie article ne bloque ni un article de sa sous-catégorie ni un article de sa catégorie parente.
- AC7 - Les lignes non article et les lignes au numéro vide ne déclenchent pas le contrôle d'interdiction.
- AC8 - Le changement effectif de donneur d'ordre vers un client interdit pour une ligne existante échoue et laisse inchangés l'en-tête et les lignes persistés ; vérifier les trois types du périmètre avec les confirmations standard nécessaires.
- AC9 - Le changement effectif de donneur d'ordre vers un client sans interdiction aboutit selon le comportement standard et conserve des lignes cohérentes.
- AC10 - Après ajout d'une interdiction ou changement de catégorie client/article rendant une ligne existante interdite, lancer le document échoue et son statut ne passe pas à lancé ; vérifier séparément ces trois origines de changement et les types du périmètre pris en charge par le lancement standard.
- AC11 - Le lancement d'un document du périmètre dont aucune ligne n'est interdite aboutit selon les règles standard.
- AC12 - Une interdiction correspondante n'ajoute pas de refus à la validation d'un article sur un avoir, un retour ou une commande cadre.
- AC13 - La vue de données « catégories clients interdites », filtrée par la catégorie d'un article, retourne exactement les couples de cette catégorie et leurs descriptions, sans autres catégories ni héritage.
- AC14 - La vue de données « catégories articles interdites », filtrée par la catégorie d'un client, retourne exactement les couples de cette catégorie et leurs descriptions.
- AC15 - Les deux vues avec contexte vide ne retournent aucune ligne, même si d'autres interdictions existent ; un changement de contexte remplace le filtre précédent.
- AC16 - L'ajout puis la suppression d'une interdiction dans un contexte de catégorie alimente puis vide la vue correspondante ; une tentative de création sur une autre catégorie que celle imposée par le contexte est refusée.
- AC17 - La suppression d'une catégorie client affectée ou utilisée dans la matrice est refusée ; après suppression des références, elle est autorisée.
- AC18 - La suppression d'une catégorie article utilisée dans la matrice est refusée ; après suppression de l'interdiction et en l'absence de blocage standard, elle est autorisée.
- AC19 - Le renommage d'une catégorie client puis d'une catégorie article conserve leurs affectations et interdictions, et le refus de vente reste effectif sur les nouveaux codes.
- AC20 - Avec le jeu de permissions de consultation et les droits standard de vente nécessaires, le contrôle peut lire les règles et refuser une vente interdite, mais l'insertion, la modification et la suppression du paramétrage sont refusées ; avec le jeu de maintenance elles sont autorisées.
- AC21 - Modifier la catégorie d'un client/article ou la matrice ne réécrit pas les documents existants ni leur statut ; les nouvelles valeurs sont prises en compte lors du prochain contrôle.

## Objects

Les objets standard cités ci-dessous sont référencés dans le code local. Leur vérification dans les symboles BC 29 reste ouverte ; aucun nouvel objet standard n'est affirmé sur la seule base de sa dénomination.

| Type | ID | Name | Purpose |
|------|----|------|---------|
| table | `<To assign>` | SPP Customer Category | Référentiel des catégories clients ; contrôle de suppression. |
| table | `<To assign>` | SPP Category Restriction | Couples interdits ; descriptions par FlowFields ; validations de cohérence. |
| tableextension existante | existant | SPP Customer | Ajouter la catégorie client à Customer. |
| tableextension existante | existant | SPP Item Category | Protéger la suppression d'une catégorie article utilisée dans la matrice. |
| page | `<To assign>` | SPP Customer Categories | Liste modifiable du référentiel ; FactBox des catégories articles interdites. |
| page | `<To assign>` | SPP Category Restrictions | Liste globale ou filtrée de maintenance de la matrice. |
| page | `<To assign>` | SPP Forbidden Cust. FactBox | ListPart en lecture seule, catégories clients interdites pour une catégorie article. |
| page | `<To assign>` | SPP Forbidden Item FactBox | ListPart en lecture seule, catégories articles interdites pour une catégorie client. |
| pageextension existante | existant | SPP Customer Card | Champ catégorie dans Général ; FactBox filtrée et accès à la gestion. |
| pageextension | `<To assign>` | SPP Cat. Restr. Item Card | FactBox des catégories clients interdites sur Item Card. |
| pageextension | `<To assign>` | SPP Cat. Restr. Item Cats | Même FactBox sur Item Categories. |
| codeunit | `<To assign>` | SPP Category Restriction Mgt. | Contrôle d'une ligne/document et abonnements aux événements confirmés. |
| permissionset | `<To assign>` | SPP CAT RESTR READ | Lecture des nouvelles tables et exécution des nouveaux objets utiles aux ventes. |
| permissionset | `<To assign>` | SPP CAT RESTR SETUP | Inclut la consultation et ajoute la maintenance du paramétrage. |
| codeunit de test | `<To assign>` | SPP Category Restrict. Tests | Tests codeunit AC1 à AC21. |

New fields:

| Table | ID | Field | Type | Notes |
|-------|----|-------|------|-------|
| SPP Customer Category | `<To assign>` | Code | Code[20] | Clé primaire, obligatoire. |
| SPP Customer Category | `<To assign>` | Description | Text[100] | Description de la catégorie. |
| Customer via SPP Customer | `<To assign>` | SPP Customer Category Code | Code[20] | Facultatif ; relation validée vers SPP Customer Category.Code. |
| SPP Category Restriction | `<To assign>` | Customer Category Code | Code[20] | Première composante de clé ; relation validée vers SPP Customer Category.Code. |
| SPP Category Restriction | `<To assign>` | Item Category Code | Code[20] | Seconde composante de clé ; relation validée vers Item Category.Code. |
| SPP Category Restriction | `<To assign>` | Customer Category Description | Text[100] | FlowField de consultation, non modifiable. |
| SPP Category Restriction | `<To assign>` | Item Category Description | Text[100] | FlowField de consultation, non modifiable. |

Prévoir une clé secondaire commençant par `Item Category Code` pour la consultation et le contrôle de suppression côté article. Les données persistées sont `CustomerContent`.

## Events and extension points

**Cible confirmée : BC 29. Vérification des symboles et du comportement encore bloquée :** `al_symbolsearch` ne retourne aucun symbole local, y compris avec la portée dépendances, et sa recherche dans l'environnement échoue avec `Cannot read properties of undefined (reading 'length')`. Les paquets Microsoft locaux sont en BC 29 ; leur ouverture en lecture par `ZipArchive` ne fournit aucune entrée exploitable. La résolution du corpus W1 29.0 par BC Code Atlas échoue côté serveur avec `upstream_unavailable` / `No space left on device` ; aucun nouveau chargement distant n'a été demandé. Aucun corps de procédure de la base applicative n'a été vérifié.

BC Observatory confirme l'existence de l'événement de lancement et sa signature dans son catalogue couvrant BC 29 :

`Release Sales Document/OnBeforeReleaseSalesDoc(var SalesHeader: Record "Sales Header"; PreviewMode: Boolean; var IsHandled: Boolean; var SkipCheckReleaseRestrictions: Boolean; SkipWhseRequestOperations: Boolean)`.

Source : [BC Observatory — Release Sales Document, événements](https://waldo1001.github.io/waldo.BCObservatory/objects/codeunit/414/#events-published), données du 2026-12-04. Cette vérification de signature ne prouve pas l'ordre des traitements ni la couverture des types de document.

Les autres chemins et le comportement des points d'entrée restent à vérifier dans la cible BC 29 :

| Chemin candidat | Usage | Preuve locale / vérification restante |
|-----------------|-------|--------------------------------------|
| `Microsoft.Sales.Document.Sales Line/No./OnAfterValidateEvent` | Contrôler l'article validé à partir du donneur d'ordre courant. | Sales Line et son champ No. utilisés dans le dépôt ; événement système et moment d'exécution à confirmer dans la version cible. |
| `Microsoft.Sales.Document.Sales Header/Sell-to Customer No./OnAfterValidateEvent` | Contrôler les lignes après changement de donneur d'ordre. | Abonnement existant dans `../../app/src/Sales/Commission/SalesCommissionMgmt.Codeunit.al`. Vérifier l'ordre de recréation des lignes et l'en-tête courant. |
| `Microsoft.Sales.Document.Release Sales Document/OnBeforeReleaseSalesDoc` | Contrôler le document avant lancement sans contourner le standard. | Signature confirmée par BC Observatory et abonnements locaux dans `../../app/src/_Tabac/Codeunit/SalesOrderSubscriber.Codeunit.al` et `../../app/src/Codeunit/ShippingCostsMgmt.Codeunit.al`. Vérifier le corps du traitement et la couverture devis/factures en BC 29. |
| `Microsoft.Inventory.Item.Item Category/Code` | Relation de la matrice. | Utilisé par `../../app/src/Sales/Commission/Table/SalespersonCommission.Table.al`. |
| `Microsoft.Inventory.Item.Item/Item Category Code` | Catégorie article courante. | Utilisé par les traitements de catégories du dépôt ; vérifier type et longueur dans les symboles. |
| `Microsoft.Sales.Customer.Customer/No.` et nouvelle extension | Lire la catégorie du donneur d'ordre. | Customer étendu par `../../app/src/Sales/Table/Customer.TableExt.al`. |
| `Microsoft.Sales.Customer.Customer Card` | Champ et FactBox côté client. | Page étendue par `../../app/src/Sales/Page/CustomerCard.PageExt.al`. |
| `Microsoft.Inventory.Item.Item Card` | FactBox côté article. | Page étendue dans `../../app/src/Inventory/Page/ItemAddItemCard.PageExt.al`. |
| `Microsoft.Inventory.Item.Item Categories` | FactBox sur la liste des catégories articles. | Page étendue par `../../app/src/Sales/Commission/Page/CommItemCategories.PageExt.al`. |

La suppression des catégories clients et les validations de la matrice relèvent des nouvelles tables. La protection de suppression d'Item Category doit être portée par l'extension de table existante ; vérifier le trigger d'extension disponible, sans inventer un événement d'intégration.

## User-facing text

Les textes ci-dessous sont le contrat fonctionnel ; les textes anglais sont les Labels et le français leur `Comment`. Les descriptions/ToolTips des champs explicitent la portée « toute la catégorie ».

| Label | Text | Comment (placeholders) |
|-------|------|------------------------|
| ItemCategoryForbiddenErr | Item %1 cannot be sold to customer %2: item category %3 is forbidden for customer category %4. | %1 = article ; %2 = donneur d'ordre ; %3 = catégorie article ; %4 = catégorie client. fr-FR=L'article %1 ne peut pas être vendu au client %2 : la catégorie article %3 est interdite à la catégorie client %4. |
| CustomerCategoryInUseErr | Customer category %1 cannot be deleted because it is assigned to a customer or used in a sales restriction. | %1 = code catégorie client. fr-FR=La catégorie client %1 ne peut pas être supprimée car elle est affectée à un client ou utilisée dans une interdiction de vente. |
| ItemCategoryInUseErr | Item category %1 cannot be deleted because it is used in a sales restriction. | %1 = code catégorie article. fr-FR=La catégorie article %1 ne peut pas être supprimée car elle est utilisée dans une interdiction de vente. |
| CategoryContextMismatchErr | The restriction must use category %1 from the current context. | %1 = code catégorie imposé. fr-FR=L'interdiction doit utiliser la catégorie %1 du contexte courant. |

Les champs requis et références invalides utilisent les erreurs standard de validation, sans nouveaux messages les masquant.

| Caption / action | English | Français |
|------------------|---------|----------|
| Liste catégories clients | Customer Categories | Catégories clients |
| Champ client | Customer Category Code | Code catégorie client |
| Liste de gestion | Sales Category Restrictions | Interdictions de vente par catégorie |
| FactBox côté article | Forbidden Customer Categories | Catégories clients interdites |
| FactBox côté client | Forbidden Item Categories | Catégories articles interdites |
| Action des FactBoxes | Manage Restrictions | Gérer les interdictions |
| Code | Code | Code |
| Description | Description | Description |
| Catégorie client dans la matrice | Customer Category Code | Code catégorie client |
| Catégorie article dans la matrice | Item Category Code | Code catégorie article |
| Description client | Customer Category Description | Description catégorie client |
| Description article | Item Category Description | Description catégorie article |

## Tests

Chaque ligne représente exactement un test associé à un seul critère. Les variantes d'un critère sont des scénarios du même test, avec données indépendantes. Les tests de refus vérifient le message et l'absence de modifications persistées.

| Test | Covers | Given / When / Then |
|------|--------|---------------------|
| CustomerCategoryAssignment | AC1 | Créer, affecter, relire ; refuser une référence inconnue. |
| RestrictionPairValidation | AC2 | Enregistrer un couple valide ; refuser doublon et références vides/inconnues. |
| ForbiddenItemValidation | AC3 | Valider No. sur chacun des trois types ; vérifier l'erreur contextualisée. |
| SellToNotBillToControlsSale | AC4 | Faire varier les deux clients indépendamment ; contrôler uniquement le donneur d'ordre. |
| UnmatchedCategoriesAllowed | AC5 | Vérifier les trois absences de correspondance sur chacun des trois types. |
| ItemCategoryHasNoInheritance | AC6 | Interdire une catégorie ; accepter sa parente et son enfant. |
| NonItemAndEmptyLinesIgnored | AC7 | Vérifier les lignes hors type article et numéro vide. |
| ForbiddenSellToChangeRollsBack | AC8 | Changer le client via la validation standard ; vérifier refus et transaction inchangée. |
| AllowedSellToChangeSucceeds | AC9 | Changer le client vers une catégorie autorisée via le standard. |
| ReleaseUsesCurrentCategories | AC10 | Faire varier règle/catégorie client/catégorie article ; lancer via le standard et vérifier refus. |
| AllowedDocumentReleaseSucceeds | AC11 | Lancer un document autorisé avec les prérequis standard. |
| ExcludedDocumentTypesUnchanged | AC12 | Valider l'article interdit sur les trois types exclus sans refus ajouté. |
| ForbiddenCustomerViewFiltered | AC13 | Vérifier les données du ListPart côté article, sans TestPage. |
| ForbiddenItemViewFiltered | AC14 | Vérifier les données du ListPart côté client, sans TestPage. |
| EmptyAndChangedContextFiltered | AC15 | Appliquer les filtres réels des vues avec contexte vide puis changé. |
| ContextualRestrictionMaintenance | AC16 | Ajouter/supprimer une règle ; vérifier les vues et la protection du contexte. |
| UsedCustomerCategoryDeleteFails | AC17 | Vérifier affectation client, règle puis suppression après retrait des références. |
| UsedItemCategoryDeleteFails | AC18 | Vérifier le blocage par règle, puis suppression d'une catégorie de test libre. |
| CategoryRenamePreservesRules | AC19 | Renommer les deux codes ; relire les relations et vérifier le refus de vente. |
| RestrictionPermissionSeparation | AC20 | Sous permissions de test restreintes, vérifier lecture/contrôle puis refus et autorisation de maintenance. |
| SetupChangesDoNotRewriteDocs | AC21 | Modifier les trois sources ; comparer documents/statuts puis déclencher le contrôle courant. |

## Reserved IDs

| Type | ID | Name | App |
|------|----|------|-----|

## Open questions

- O1 - Rétablir l'accès aux symboles/sources BC 29 et terminer la vérification des chemins, champs et du moment des événements, en particulier le changement de donneur d'ordre après recréation des lignes et le lancement des devis/factures. La version cible est désormais décidée (D23) et la signature du point de lancement est confirmée, mais pas les parcours nécessaires. Ce point bloque l'approbation technique et l'implémentation ; aucun événement de remplacement n'est autorisé sur supposition. Après levée d'O1 sans changement fonctionnel, l'accord conditionnel du développeur permet de passer le document et son index à `approved` ; toute modification du contrat nécessite une nouvelle validation.
