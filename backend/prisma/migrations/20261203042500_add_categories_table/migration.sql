-- CreateTable
CREATE TABLE "categories" (
    "id" UUID NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "categories_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "categories_name_key" ON "categories"("name");

-- Backfill existing distinct category names (safe when tables are empty on a fresh DB)
INSERT INTO "categories" ("id", "name")
SELECT gen_random_uuid(), src."name"
FROM (
    SELECT DISTINCT "category" AS "name" FROM "skills"
    UNION
    SELECT DISTINCT "category" AS "name" FROM "job_listings"
    UNION
    SELECT DISTINCT "category" AS "name" FROM "preparation_guides"
) AS src
ON CONFLICT ("name") DO NOTHING;

-- Add nullable category_id columns first so existing rows can be backfilled
ALTER TABLE "skills" ADD COLUMN "category_id" UUID;
ALTER TABLE "job_listings" ADD COLUMN "category_id" UUID;
ALTER TABLE "preparation_guides" ADD COLUMN "category_id" UUID;

-- Backfill category_id foreign keys from matching category names
UPDATE "skills" s
SET "category_id" = c."id"
FROM "categories" c
WHERE c."name" = s."category";

UPDATE "job_listings" j
SET "category_id" = c."id"
FROM "categories" c
WHERE c."name" = j."category";

UPDATE "preparation_guides" g
SET "category_id" = c."id"
FROM "categories" c
WHERE c."name" = g."category";

-- Enforce NOT NULL and drop legacy free-text category columns
ALTER TABLE "skills" ALTER COLUMN "category_id" SET NOT NULL;
ALTER TABLE "skills" DROP COLUMN "category";

ALTER TABLE "job_listings" ALTER COLUMN "category_id" SET NOT NULL;
ALTER TABLE "job_listings" DROP COLUMN "category";

ALTER TABLE "preparation_guides" ALTER COLUMN "category_id" SET NOT NULL;
ALTER TABLE "preparation_guides" DROP COLUMN "category";

-- AddForeignKey
ALTER TABLE "skills" ADD CONSTRAINT "skills_category_id_fkey" FOREIGN KEY ("category_id") REFERENCES "categories"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "job_listings" ADD CONSTRAINT "job_listings_category_id_fkey" FOREIGN KEY ("category_id") REFERENCES "categories"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "preparation_guides" ADD CONSTRAINT "preparation_guides_category_id_fkey" FOREIGN KEY ("category_id") REFERENCES "categories"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
