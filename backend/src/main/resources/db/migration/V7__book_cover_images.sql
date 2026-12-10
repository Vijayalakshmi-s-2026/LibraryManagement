-- Optional cover artwork for a title. Kept separate from ISBN lookups so seed data
-- and admins can point at any stock or placeholder image URL.
ALTER TABLE books
    ADD COLUMN cover_image_url VARCHAR(500) NULL AFTER replacement_cost;
