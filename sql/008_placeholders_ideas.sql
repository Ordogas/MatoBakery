-- Applied 2026-12-14.
-- Placeholders, ideas and product sections (Bakery Planner, Recipes rework).
-- 1. A product can be a placeholder: something on the calendar that's still to be decided.
-- 2. Ideas (recipes with status 'idea') get tags and can be saved for a placeholder.
-- 3. The order of product sections is kept in bk_settings → 'sections'.
-- Existing products that had a filling/topping picked per day become placeholders. Special-order products
-- (Celebration cake, Catering) keep their order details as before. No rows are deleted.

alter table bk_products add column if not exists is_placeholder boolean not null default false;
alter table bk_recipes add column if not exists tags text[] not null default '{}';
alter table bk_recipes add column if not exists for_product uuid references bk_products(id) on delete set null;

update bk_products set is_placeholder = true
  where choice_label is not null and not orderable and kind in ('regular', 'seasonal');

insert into bk_settings (key, value)
  select 'sections', coalesce(jsonb_agg(category order by first_pos), '[]'::jsonb)
  from (select category, min(position) first_pos from bk_products where category is not null group by category) s
  where not exists (select 1 from bk_settings where key = 'sections');
