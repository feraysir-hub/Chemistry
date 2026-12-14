create table if not exists public.chemistry_scores (
  player_id uuid not null,
  module_id text not null,
  player_name text not null,
  score integer not null,
  accuracy integer not null,
  updated_at timestamptz not null default now(),
  primary key (player_id, module_id),
  constraint chemistry_scores_module_id_check check (
    module_id in (
      'stage_01_hydrated_ions',
      'stage_02_flame_and_ion_tests',
      'stage_03_cations_anions',
      'stage_04_redox_agents_a',
      'stage_05_redox_agents_b',
      'stage_06_catalysis_and_industrial',
      'stage_07_reducing_power_order',
      'stage_08_oxidation_number',
      'stage_09_functional_groups',
      'stage_10_metal_oxygen_reaction',
      'stage_11_organic_pathways',
      'stage_12_electronegativity',
      'stage_13_reactivity_series',
      'stage_14_sheng_wan_nu_hen_tong',
      'stage_15_periodic_states',
      'stage_16_molecular_shapes',
      'stage_17_thermoplastics',
      'stage_18_solubility_rules'
    )
  ),
  constraint chemistry_scores_player_name_check check (
    char_length(trim(player_name)) between 1 and 18
  ),
  constraint chemistry_scores_score_check check (score between 0 and 100000),
  constraint chemistry_scores_accuracy_check check (accuracy between 0 and 100)
);

alter table public.chemistry_scores enable row level security;

drop policy if exists "Anyone can read chemistry scores" on public.chemistry_scores;
create policy "Anyone can read chemistry scores"
  on public.chemistry_scores
  for select
  to anon
  using (true);

grant select on public.chemistry_scores to anon;
grant usage on schema public to anon;

create or replace function public.submit_chemistry_score(
  p_player_id uuid,
  p_module_id text,
  p_player_name text,
  p_score integer,
  p_accuracy integer
)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if p_module_id not in (
    'stage_01_hydrated_ions',
    'stage_02_flame_and_ion_tests',
    'stage_03_cations_anions',
    'stage_04_redox_agents_a',
    'stage_05_redox_agents_b',
    'stage_06_catalysis_and_industrial',
    'stage_07_reducing_power_order',
    'stage_08_oxidation_number',
    'stage_09_functional_groups',
    'stage_10_metal_oxygen_reaction',
    'stage_11_organic_pathways',
    'stage_12_electronegativity',
    'stage_13_reactivity_series',
    'stage_14_sheng_wan_nu_hen_tong',
    'stage_15_periodic_states',
    'stage_16_molecular_shapes',
    'stage_17_thermoplastics',
    'stage_18_solubility_rules'
  ) then
    raise exception 'Invalid chemistry module';
  end if;

  if p_player_id is null
    or p_player_name is null
    or char_length(trim(p_player_name)) not between 1 and 18
    or p_score is null
    or p_score not between 0 and 100000
    or p_accuracy is null
    or p_accuracy not between 0 and 100
  then
    raise exception 'Invalid chemistry score';
  end if;

  insert into public.chemistry_scores (
    player_id,
    module_id,
    player_name,
    score,
    accuracy
  )
  values (
    p_player_id,
    p_module_id,
    trim(p_player_name),
    p_score,
    p_accuracy
  )
  on conflict (player_id, module_id)
  do update set
    player_name = excluded.player_name,
    score = greatest(chemistry_scores.score, excluded.score),
    accuracy = case
      when excluded.score > chemistry_scores.score then excluded.accuracy
      else chemistry_scores.accuracy
    end,
    updated_at = now();
end;
$$;

revoke all on function public.submit_chemistry_score(uuid, text, text, integer, integer) from public;
grant execute on function public.submit_chemistry_score(uuid, text, text, integer, integer) to anon;

create table if not exists public.chemistry_progress (
  id uuid primary key references auth.users(id) on delete cascade,
  player_name text not null,
  total_score integer not null default 0,
  mistakes jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now(),
  constraint chemistry_progress_player_name_check check (
    char_length(trim(player_name)) between 1 and 18
  ),
  constraint chemistry_progress_total_score_check check (
    total_score between 0 and 100000000
  )
);

alter table public.chemistry_progress enable row level security;

drop policy if exists "Users can read own chemistry progress" on public.chemistry_progress;
create policy "Users can read own chemistry progress"
  on public.chemistry_progress
  for select
  to authenticated
  using (auth.uid() = id);

drop policy if exists "Users can insert own chemistry progress" on public.chemistry_progress;
create policy "Users can insert own chemistry progress"
  on public.chemistry_progress
  for insert
  to authenticated
  with check (auth.uid() = id);

drop policy if exists "Users can update own chemistry progress" on public.chemistry_progress;
create policy "Users can update own chemistry progress"
  on public.chemistry_progress
  for update
  to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

grant select, insert, update on public.chemistry_progress to authenticated;
