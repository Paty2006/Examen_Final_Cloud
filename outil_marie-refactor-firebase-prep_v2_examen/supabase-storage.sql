-- =====================================================================================
-- Billet 31 - Politiques de stockage Supabase (l'equivalent, chez Supabase, de storage.rules)
-- A executer dans : Supabase Dashboard > SQL Editor > Run
-- =====================================================================================
--
-- CE FICHIER EST A ECRIRE. Rien n'est fourni : a vous de produire le SQL, par le moyen que
-- vous voulez, puis de l'executer dans SQL Editor.
--
-- Prerequis cote console : Authentication > Sign In / Providers > Third-Party Auth
--                          > Add provider > Firebase, avec l'ID de votre projet Firebase.
--
-- Ce que le code de l'application attend de ce script :
--
--   1. Un bucket nomme exactement "profile-photos" (voir PROFILE_PHOTOS_BUCKET dans
--      src/supabase/config.ts), PRIVE : aucune URL publique ne doit fonctionner, puisque
--      l'affichage passe par une URL signee (createSignedUrl).
--   2. Une limite de 2 Mo par fichier et les images seulement, pour rester coherent avec
--      la validation de src/services/profile-photo.ts (MAX_BYTES, ALLOWED_TYPES).
--   3. Des politiques qui isolent les utilisateurs les uns des autres : chacun ne peut lire,
--      ajouter, remplacer et effacer que les fichiers de SON dossier. Le chemin utilise par
--      l'application est "<uid>/avatar" (voir cheminPhoto dans profile-photo.ts), donc le
--      premier segment du chemin est l'UID de l'utilisateur.
--   4. L'UID en question est celui du jeton Firebase verifie par Third-Party Auth : les
--      politiques doivent le lire dans le jeton, et refuser un jeton qui ne vient pas de
--      VOTRE projet Firebase.
--
-- Verification : une fois connecte dans l'application, le televersement d'une photo doit
-- reussir, et la photo doit s'afficher. Un echec "new row violates row-level security
-- policy" signifie que les politiques ne reconnaissent pas l'utilisateur.


-- Votre script a partir d'ici :

-- 1 et 2. Bucket PRIVE, 2 Mo maximum, images seulement (relancable sans erreur).
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'profile-photos',
  'profile-photos',
  false,
  2097152, -- 2 Mo = 2 * 1024 * 1024 octets (MAX_BYTES dans profile-photo.ts)
  array['image/png', 'image/jpeg', 'image/webp', 'image/gif']
)
on conflict (id) do update
  set public             = false,
      file_size_limit    = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- 3 et 4. Politiques : chacun ne touche qu'a "<son uid>/...".
--   * iss / aud : le jeton doit venir de VOTRE projet Firebase (outil-marie-examen).
--   * sub       : l'UID Firebase. On n'utilise PAS auth.uid(), qui convertit en uuid et
--                 echouerait sur un UID Firebase (ce n'est pas un uuid).
--   * "to anon, authenticated" : un jeton Firebase ne contient pas de claim "role" par
--     defaut ; les verifications iss/aud/sub restent obligatoires dans tous les cas.

drop policy if exists "profile_photos_select_own" on storage.objects;
drop policy if exists "profile_photos_insert_own" on storage.objects;
drop policy if exists "profile_photos_update_own" on storage.objects;
drop policy if exists "profile_photos_delete_own" on storage.objects;

-- Lire (necessaire aussi pour createSignedUrl et pour l'upsert)
create policy "profile_photos_select_own"
on storage.objects for select
to anon, authenticated
using (
  bucket_id = 'profile-photos'
  and (select auth.jwt() ->> 'iss') = 'https://securetoken.google.com/outil-marie-examen'
  and (select auth.jwt() ->> 'aud') = 'outil-marie-examen'
  and (storage.foldername(name))[1] = (select auth.jwt() ->> 'sub')
);

-- Ajouter
create policy "profile_photos_insert_own"
on storage.objects for insert
to anon, authenticated
with check (
  bucket_id = 'profile-photos'
  and (select auth.jwt() ->> 'iss') = 'https://securetoken.google.com/outil-marie-examen'
  and (select auth.jwt() ->> 'aud') = 'outil-marie-examen'
  and (storage.foldername(name))[1] = (select auth.jwt() ->> 'sub')
);

-- Remplacer (upsert)
create policy "profile_photos_update_own"
on storage.objects for update
to anon, authenticated
using (
  bucket_id = 'profile-photos'
  and (select auth.jwt() ->> 'iss') = 'https://securetoken.google.com/outil-marie-examen'
  and (select auth.jwt() ->> 'aud') = 'outil-marie-examen'
  and (storage.foldername(name))[1] = (select auth.jwt() ->> 'sub')
)
with check (
  bucket_id = 'profile-photos'
  and (select auth.jwt() ->> 'iss') = 'https://securetoken.google.com/outil-marie-examen'
  and (select auth.jwt() ->> 'aud') = 'outil-marie-examen'
  and (storage.foldername(name))[1] = (select auth.jwt() ->> 'sub')
);

-- Effacer
create policy "profile_photos_delete_own"
on storage.objects for delete
to anon, authenticated
using (
  bucket_id = 'profile-photos'
  and (select auth.jwt() ->> 'iss') = 'https://securetoken.google.com/outil-marie-examen'
  and (select auth.jwt() ->> 'aud') = 'outil-marie-examen'
  and (storage.foldername(name))[1] = (select auth.jwt() ->> 'sub')
);
