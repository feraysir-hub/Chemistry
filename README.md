# Chemistry

HKDSE Preparation

Play the game: https://feraysir-hub.github.io/Chemistry/

## Enable the shared leaderboard

1. Create a Supabase project at https://supabase.com/dashboard.
2. In the project's SQL Editor, run `supabase/schema.sql`.
3. In `supabase-config.js`, set `url` to the project's URL and `anonKey` to its publishable (or legacy anon) key.
4. Commit the changes to `main`. GitHub Pages will deploy the shared leaderboard.

The leaderboard is public. Without sign-in, players can change names or submit scores under another name. Each browser gets its own player ID, so one person's scores will not automatically follow them to another phone. Use only the publishable/anon key, never a service-role key.
