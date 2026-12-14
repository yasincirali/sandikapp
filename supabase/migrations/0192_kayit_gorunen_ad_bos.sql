-- 0192 — E-postalı kayıt boş görünen adla düşmesin (2026-12-14)
--
-- ## Neden
-- #424 (2026-11-27, "Kayıtta kullanıcı adını sonradan iste") kayıt formundan
-- ad alanını kaldırdı; istemci o günden beri `signUp(data: {display_name: ''})`
-- gönderiyor. `handle_new_user()` COALESCE ile yalnız NULL'u yakalıyordu, boş
-- metin olduğu gibi `profiles.display_name`'e gidiyor ve
-- `profiles_display_name_length_check` (1–60) tetikleyiciyi düşürüyordu.
-- Tetikleyici auth.users INSERT'i ile aynı işlemde olduğundan GoTrue 500
-- döndü, kullanıcı satırı da geri alındı: 26 Kasım'dan bu yana hiçbir
-- e-postalı kayıt tamamlanmadı (Google/Apple etkilenmedi, metadata'da ad yok).
--
-- ## Ne değişti
-- Ad önce kırpılır, boşsa NULL sayılır; sonra eski sıra (e-postanın @ öncesi),
-- o da yoksa 'Kullanıcı'. Sonuç 60 karaktere kısaltılır (e-posta yerel kısmı
-- 64'e kadar çıkabilir). `email` NULL gelirse (telefonla kayıt vb.) NOT NULL
-- yüzünden yine düşerdi; '' yazılır. Kullanıcı adı kapısı (#424) adı sonra
-- `profiles_kullanici_adi_bi` ile `username`'den yazar; bu sıra değişmedi.
--
-- ## Uyumluluk
-- Yalnız sunucu fonksiyonu değişir; mağazadaki her build (boş ad gönderen 1.x
-- dahil) bu migration'la kayıt olabilir. İstemci tarafındaki düzeltme ayrıca
-- boş adı hiç göndermez; ikisi birbirine bağımlı değil.

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  ad text;
begin
  ad := coalesce(
    nullif(btrim(new.raw_user_meta_data->>'display_name'), ''),
    nullif(btrim(split_part(coalesce(new.email, ''), '@', 1)), ''),
    'Kullanıcı'
  );
  insert into public.profiles (id, email, display_name)
  values (new.id, coalesce(new.email, ''), left(ad, 60))
  on conflict (id) do nothing;
  return new;
end;
$$;
