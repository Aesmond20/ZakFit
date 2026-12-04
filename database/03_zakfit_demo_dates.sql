-- =============================================================================
-- ZakFit — Recalage des dates de démo (base zakfit UNIQUEMENT)
--
-- Les données fictives (02_zakfit_seed.sql) sont calées sur le lundi
-- 23/11/2026, le « jour J » de la maquette. Ce script décale toutes leurs
-- dates pour que ce jour J devienne aujourd'hui : le tableau de bord, les
-- repas du jour et l'historique ressemblent alors à la maquette.
-- Les écarts entre les jours et les heures des repas sont conservés.
--
-- À lancer après 02_zakfit_seed.sql (et le jour de la démo) :
--   mysql -u root < 03_zakfit_demo_dates.sql
-- Le relancer le même jour ne change rien (décalage calculé sur le dernier
-- repas d'Ambre).
--
-- Ne JAMAIS le lancer sur zakfit_test : les tests de l'API attendent les
-- dates d'origine (ex. summary/day?date=2026-11-23).
-- =============================================================================

USE zakfit;

-- Nombre de jours entre le dernier repas d'Ambre (son « aujourd'hui ») et la date du jour
SET @shift = (
    SELECT DATEDIFF(CURDATE(), DATE(MAX(eaten_at)))
    FROM meals
    WHERE user_id = UNHEX(REPLACE('a5e20000-0000-4000-8000-000000000001', '-', ''))
);

-- Repas de tous les comptes (les lignes meal_foods suivent leur repas)
UPDATE meals
SET eaten_at   = eaten_at   + INTERVAL @shift DAY,
    created_at = created_at + INTERVAL @shift DAY,
    updated_at = updated_at + INTERVAL @shift DAY;

-- Séances de tous les comptes
UPDATE activities
SET performed_at = performed_at + INTERVAL @shift DAY,
    created_at   = created_at   + INTERVAL @shift DAY,
    updated_at   = updated_at   + INTERVAL @shift DAY;

-- Pesées d'Ambre (V2)
UPDATE weight_entries
SET measured_on = measured_on + INTERVAL @shift DAY,
    created_at  = created_at  + INTERVAL @shift DAY;

-- Vérification : jours décalés et nouvelle date du dernier repas d'Ambre
SELECT @shift AS jours_decales,
       DATE(MAX(eaten_at)) AS dernier_repas_ambre
FROM meals
WHERE user_id = UNHEX(REPLACE('a5e20000-0000-4000-8000-000000000001', '-', ''));
