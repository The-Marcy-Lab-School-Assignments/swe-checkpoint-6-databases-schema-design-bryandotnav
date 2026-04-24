-- schema.sql
-- Checkpoint: Schema Design
--
-- Scenario: A cooking platform where chefs publish recipes.
--   - Chefs have a name, hometown, and specialty cuisine.
--   - Each chef can author many recipes.
--   - Each recipe has a title, description, and cook time in minutes.
--   - Recipes use ingredients. An ingredient has a name and a unit (e.g. 'cups', 'grams').
--   - A single recipe uses many ingredients, and the same ingredient can appear
--     in many different recipes. The association also stores the quantity used.
--
-- Your task:
--   Part 1 — Design the schema. Write DROP, CREATE, and INSERT statements below.
--   Part 2 — Write SQL queries to answer the 5 questions at the bottom of this file.
--
-- Run your file to verify it works without errors:
--   Mac:     psql -f schema.sql
--   Windows: sudo -u postgres psql -f schema.sql
--
-- Run it a second time to confirm it still works cleanly.

-- ============================================================
-- Step 1: Create the database and connect to it
-- ============================================================

DROP DATABASE IF EXISTS cooking_db;
CREATE DATABASE cooking_db;
\c cooking_db

-- ============================================================
-- Step 2: Drop tables in reverse dependency order
-- (most dependent first, so foreign key constraints aren't violated)
-- ============================================================
/* three tables, chefs, recipes and ingredients */
DROP TABLE IF EXISTS ingredients;
DROP TABLE IF EXISTS recipes;
DROP TABLE IF EXISTS chefs;


-- ============================================================
-- Step 3: Create tables in dependency order
-- (parent tables first, then tables that reference them)
--
-- Requirements:
--   [ ] Every table has a SERIAL PRIMARY KEY named after the table (e.g. chef_id)
--   [ ] All columns have appropriate data types
--   [ ] Foreign key columns use REFERENCES other_table(other_table_id)
--   [ ] The association table has UNIQUE (col1, col2) on its two foreign key columns
--   [ ] At least two columns across the schema have NOT NULL constraints
-- ============================================================

CREATE TABLE chefs(
    chef_id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    hometown TEXT NOT NULL,
    specialty_cuisine TEXT NOT NULL
);

CREATE TABLE recipes(
    recipe_id SERIAL PRIMARY KEY,
    title TEXT NOT NULL,
    recipe_description TEXT NOT NULL,
    cook_time INT,
    chef_id INT NOT NULL REFERENCES chefs(chef_id)
);

CREATE TABLE ingredients(
    ingredient_id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    unit TEXT NOT NULL
);

CREATE TABLE recipe_ingredients(
    recipe_ingredient_id SERIAL PRIMARY KEY,
    quantity INT NOT NULL,
    recipe_id INT NOT NULL REFERENCES recipes(recipe_id),
    ingredient_id INT NOT NULL REFERENCES ingredients(ingredient_id),
    UNIQUE(recipe_id, ingredient_id)
);


-- ============================================================
-- Step 4: Seed each table with at least 3 rows of realistic data
-- ============================================================
-- CHEFS --
INSERT INTO chefs (name, hometown, specialty_cuisine) VALUES
('Bryan Navarro', 'Santo Domingo, Republica Domingo', 'Domincan'),
('Luis Herrera', 'Bogotá, Colombia', 'Colombian'),
('Yara Baptista', 'Salvador, Brazil', 'Brazilian'),
('Marcus Antoine', 'Port-au-Prince, Haiti', 'Haitian');

-- recipes --
INSERT INTO recipes (title, recipe_description, cook_time, chef_id) VALUES
('Sancocho', 'Dominican meat and root vegetable soup', 75, 1),
('Mangú', 'Mashed green plantains with sauteed onions', 30, 1),
('Bandeja Paisa', 'Colombian dish with beans, rice, chorizo, and egg', 60, 2),
('Ajiaco', 'Bogota style chicken and potato soup', 90, 2),
('Moqueca', 'Brazilian coconut fish stew with dendê oil', 45, 3),
('Griot', 'Haitian crispy fried pork with pikliz slaw', 120, 4);

-- ingredients --
INSERT INTO ingredients (name, unit) VALUES
('chicken thighs',   'pounds'),
('yuca',             'cups'), 
('plantains',        'whole'),
('white onion',      'whole'),
('garlic',           'cloves'),
('olive oil',        'tablespoons'),
('red kidney beans', 'cups'),
('chorizo',          'ounces'),
('white rice',       'cups'),
('eggs',             'whole'),
('tilapia fillets',  'pounds'),
('coconut milk',     'cups'),
('dendê oil',        'tablespoons'),
('tomatoes',         'whole'),
('pork shoulder',    'pounds'),
('scotch bonnet',    'whole'),
('lime juice',       'tablespoons'),
('papa criolla',     'cups'),
('cilantro',         'tablespoons');
-- recipe ingredients --
INSERT INTO recipe_ingredients (recipe_id, ingredient_id, quantity) VALUES
  -- Sancocho
  (1, 1,  2),   -- 2 pounds of chicken thighs
  (1, 2,  2),   -- 2 cups of yuca
  (1, 3,  2),   -- 2 plantains
  (1, 4,  1),   -- 1 onion
  (1, 5,  4),   -- 4 cloves garlic
  (1, 19, 2),   -- 2 tablespoons of cilantro
  -- Mangu
  (2, 3,  3),   -- 3 plantains
  (2, 4,  1),   -- 1 onion
  (2, 6,  3),   -- 3 tablespoon of olive oil
  -- Bandeja Paisa
  (3, 7,  1.5), -- 1.5 cups of red kidney beans
  (3, 8,  6),   -- 6 ounce of chorizo
  (3, 9,  2),   -- 2 cups of whit rice
  (3, 10, 2),   -- 2 eggs
  -- Ajiaco
  (4, 1,  1.5), -- 1.5 pound chicken thighs
  (4, 18, 3),   -- 3 cups of papa criolla
  (4, 19, 3),   -- 3 tablespon cilantro
  (4, 5,  3),   -- 3 cloves garlic
  -- Moqueca
  (5, 11, 1.5), -- 1.5 pounds tilapia
  (5, 12, 1),   -- 1 cup of coconut milk
  (5, 13, 2),   -- 2 tablespoon dendê oil
  (5, 14, 3),   -- 3 tomatoes
  (5, 4,  1),   -- 1 onion
  -- Griot
  (6, 15, 3),   -- 3 pounds pork shoulder
  (6, 16, 2),   -- 2 scotch bonnets
  (6, 17, 3),   -- 3 tablesppoon lime juice
  (6, 5,  5);   -- 5 cloves garlic


-- ============================================================
-- Step 5: Write queries to answer each question below
-- ============================================================

-- Question 1:
-- What recipes has the chef named 'Marcus Samuelsson' authored?
-- Show the recipe title and cook time in minutes.
SELECT recipes.title, recipes.cook_time
FROM recipes
JOIN chefs ON recipes.chef_id = chefs.chef_id
WHERE chefs.name = 'Carmen Valdez';

-- Question 2:
-- What ingredients does the recipe titled 'Jollof Rice' use?
-- Show the ingredient name, unit, and quantity.
SELECT ingredients.name, ingredients.unit, recipe_ingredients.quantity
FROM ingredients
JOIN recipe_ingredients ON ingredients.ingredient_id = recipe_ingredients.ingredient_id
JOIN recipes ON recipe_ingredients.recipe_id = recipes.recipe_id
WHERE recipes.title = 'Moqueca';

-- Question 3:
-- How many recipes has each chef authored?
-- Show the chef's name and their recipe count.
-- Order by recipe count from highest to lowest.
SELECT chefs.name, COUNT(recipes.recipe_id) AS recipe_count
FROM chefs
JOIN recipes ON chefs.chef_id = recipes.chef_id
GROUP BY chefs.name
ORDER BY recipe_count DESC;

-- Question 4:
-- Which ingredients are used in more than 3 recipes?
-- Show the ingredient name and the number of recipes it appears in.
SELECT ingredients.name, COUNT(recipe_ingredients.recipe_id) AS recipe_count
FROM ingredients
JOIN recipe_ingredients ON ingredients.ingredient_id = recipe_ingredients.ingredient_id
GROUP BY ingredients.name
HAVING COUNT(recipe_ingredients.recipe_id) > 3;